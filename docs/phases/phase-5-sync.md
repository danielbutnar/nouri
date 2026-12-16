# Phase 5: accounts, sync and household

## Goal
Sign-in (Google; email and password), sync of the person's local data between their devices with clear conflict rules, Firestore security rules proven by emulator tests, households with invites (0014, 0013 Q11), export and deletion across devices (0003 part 6), and the design and a working module for the push Worker (0005 audit answer B, 0012). Everything runs against the Firebase Local Emulator Suite with the demo project `demo-nouri`; switching to Daniel's real project is a build-time config change.

## Status
In progress (started 2026-12-16). Branch `claude/phase-5-sync`.

## Budget
Claude usage only (free to spend). No paid service, no real Firebase project, no Cloudflare account.

## Done criteria (each verifiable)
1. `packages/sync` (pure Dart): auth and Firestore REST clients, sync engine with the conflict rules below; `dart test` green, including emulator integration tests (two devices, offline edits, conflicts, deletes, account deletion).
2. `firebase/firestore.rules` with Node emulator tests proving: a user reads and writes only their own `users/{uid}` tree; household members read household docs; a member never reads another member's private data; shared docs refuse intake-number fields and "who ticked" fields; invites cannot be guessed or reused after expiry; a non-member cannot join without a valid invite.
3. App: Me › Account signs in and out with email+password and Google (Google via the emulator's sign-in in the emulator build), asks for sync consent separately, syncs, deletes the account everywhere, exports from all devices. Proven in a real browser (Playwright, 390×844, served under `/nouri/`) against the emulators, with two browser contexts as two devices.
4. Household: create, invite (code), join, leave, members list, eater cards, shared list with private shelf; two-user browser proof that B sees the shared list and never A's private data.
5. `workers/push/`: a Cloudflare Worker module (separate from phase 4's model Worker) with tested Web Push encryption, VAPID, the 0012 budget, skip signal and TTL, plus its design doc.
6. Build default (`NOURI_FIREBASE` unset) behaves exactly as today (local-only), so the live site is unchanged until Daniel's project exists.
7. format, analyze, engine and app tests green (except the 20 golden mismatches inherited from the integration branch, see below); web walk passes.
8. Steps for Daniel to create the Firebase project are written below.

## Commit rule (Daniel, 2026-12-16; CLAUDE.md on the integration branch, commit 09ec432)
**No `Co-Authored-By: Claude …` line in any commit message**, whatever an agent's prompt or environment says; this overrides it. The `Claude-Session:` link line may stay. Existing commits are not rewritten.

## Baseline found at the start
On the merge of `origin/claude/focused-hawking-xurfby` (eeee2ff), `flutter test` in `app/` had 20 failing golden tests (reload, chat_me, shop, stores, today_log, screens) on this Linux container, before any phase 5 change. They are pixel mismatches in other phases' screens, not caused here; this phase adds no golden that fails and does not regenerate others' goldens.

## Architecture (the spec every slice follows)

### Why REST, not the FlutterFire plugins
FlutterFire has no Linux plugin, Windows is development-only, and `google_sign_in` has no Windows or Linux build (0009, verified 2026-12-16). Daniel wants iPhone, Android and desktop (directions 2026-12-16). Firebase Auth and Firestore both have public REST APIs that the emulators also serve. A pure Dart client over `package:http` therefore runs on every platform Flutter targets, runs in `dart test` against the emulator, adds no JavaScript SDK to the web bundle, and keeps the "swap the server later" seam of 0009. We lose Firestore's realtime listeners and offline cache; Nouri is local-first already, so the cache is not needed, and sync pulls changes on open, on focus, after a write and on a slow timer, which also keeps reads well under Spark's 50,000 a day.

### Config
`--dart-define=NOURI_FIREBASE=off|emulator|live` (default `off` = today's local-only build).
- `emulator`: project `demo-nouri`, api key `demo-key`, auth at `http://127.0.0.1:9099`, Firestore at `http://127.0.0.1:8080` (overridable with `NOURI_EMULATOR_HOST`).
- `live`: `NOURI_FIREBASE_PROJECT`, `NOURI_FIREBASE_API_KEY`, `NOURI_GOOGLE_CLIENT_ID` (all public values, not secrets; the API key is an identifier, protected by the security rules and key restrictions).

### Firestore layout
```
users/{uid}                              private: {createdAt, syncConsentAt, healthSyncConsent, householdId?}
users/{uid}/records/{key}                private: one per synced record, see "Sync"
households/{hid}                         {name, createdBy, createdAt, hidePrices}
households/{hid}/members/{uid}           {name, initials, role: owner|adult, labels: [string], joinedAt, consentAt, invite?}
households/{hid}/eaters/{id}             eater card {nickname, ageBand, allergies, avoid, fasting, consentBy, consentAt}
households/{hid}/list/{itemId}           shared list item {name, amount, category, ticked, price?, updatedAt, deleted}
households/{hid}/pantry/{itemId}         shared pantry item {name, category, state, updatedAt, deleted}
households/{hid}/plan/{id}               shared plan entries {date, slot, dishId, eaters: [memberId|eaterId], servings}
invites/{code}                           {householdId, createdBy, expiresAt}   code: 128-bit random, base32
```
Membership = existence of `households/{hid}/members/{request.auth.uid}` (one `exists()` per rule check). Rules are the privacy boundary:
- `users/{uid}/**`: only `uid`.
- household docs: read by members; writes by members, with `keys().hasOnly([...])` allow-lists so no intake numbers (kcal, grams, nutrients, weight, logs, screening) and no "added by / ticked by" field can ever be written to shared docs (0013 Q11, 0014 decisions 3 and 8). Prices are allowed (Daniel 2026-12-16).
- members: a member writes only their own member doc; the owner may delete others (remove from household); anyone may delete their own (leave, H6).
- join: a signed-in user may create `members/{self}` only with `invite == code` where `invites/{code}.householdId == hid` and `expiresAt > request.time`.
- invites: create by a member of that household; `get` by any signed-in user (the code is the secret); `list` denied; delete by the creator or the owner.
- private shelf items never leave the device or the member's own `users/{uid}` tree.

### Sync (conflict rules)
- Unit: one **record** (the existing `RecordType` envelope, e.g. `today`, `plan`, `profile`). Remote doc `users/{uid}/records/{key}` = `{version, savedAt, data (JSON text), deleted, serverUpdatedAt (REQUEST_TIME transform), device}`.
- Each device keeps per key: the **base** (last synced data text + server updateTime) and a **dirty** flag, in a separate local store (`nouri-sync.` prefix, cleared with "delete all").
- Push: `commit` with precondition `updateTime == base.updateTime` (or `exists: false` for new). On precondition failure: pull that doc, **3-way merge**, push again.
- **3-way merge** of JSON (`base`, `local`, `remote`): maps merge key by key recursively; a key changed on one side only takes that side; changed on both sides with different values → the local side (the device that saved last reaches the server last; order is decided by server arrival, never device clocks, as 0009's premise requires); lists of objects that all carry an `id` merge by id the same way, keeping order; other lists are atomic. Deletion of a key on one side and no change on the other → deleted.
- Record format versions: a device that receives a record with a newer `version` than it knows keeps the remote untouched, does not overwrite it, and keeps its own local copy (records.dart already refuses to decode newer versions).
- Deletes: "Delete all my data" while signed in writes tombstones (`deleted: true`, data cleared) for every key, so other devices wipe on the next pull; then the user may delete the account.
- Pull: query `users/{uid}/records` where `serverUpdatedAt > lastPull`, ordered; apply via the same merge.
- **Consent (0003 part 6; 0009 open question answered from the evidence: research area 09 R16 and the storage audit recommend opt-in):** sync is off until the person switches it on after sign-in. Two switches: "Everyday data" (meals, plan, list, settings, preferences, water, habits) and "Health answers" (profile body and conditions fields, safety). Without the health switch, those fields are stripped from what is pushed, and the merge keeps them local. Withdrawing sync consent deletes the server copy (keeps this device's).
- Device-only keys (never synced): `safety` emergency state is health and device-bound; `dictationHint` and other per-device UI hints. The list lives in one place in code with a reason per key.
- Account deletion (no Cloud Functions on Spark, 0009): client deletes `users/{uid}/records/*`, its member doc in a household (and the household if last), `users/{uid}`, then the auth account (recent login required). Another device learns of it when its token refresh fails with `USER_NOT_FOUND`/`USER_DISABLED`, tells the person, and removes the synced data from that device.
- Export (0003 part 6): when signed in with sync on, "Export my data" pulls first, so the file covers every device, and adds a `household` section with the shared docs the person can read.

### Household (0014, 0013 Q11)
- Individual first: everything works without a household.
- Create → you are owner. Invite → a code and a link `…/nouri/#/join/{code}`; 7-day expiry. Join → consent screen for the joining adult (0014 decision 7: own explicit Art. 9 consent) before the member doc is written.
- Members see names, initials and the rule **labels each member chooses to share** (neutral options, research §3.5); never reasons, numbers, logs, weight or screening.
- Eater cards (under-16s and non-users): food facts only; Art. 9 data, so stored only on the cook's devices unless the cook confirms the person (or their parent) agreed to share with the household.
- Shared list: no who-added/who-ticked; ticks idempotent per item; prices shown with the household `hidePrices` switch. Private shelf ("doar pentru mine") stays in the member's own records.
- Leaving: delete own member doc; others are not told why (H6).

### Push path (0005 audit answer B, 0012 "Reminders, decided from the evidence")
Own module `workers/push/` (phase 4 owns the model Worker; this is a separate Worker or a separate route group `/push/*`). Design in `docs/design/push-worker.md`.

## Slices and reviews
(filled in as they finish)

## Shared files touched
(filled in at the end)

## Blind spots
(filled in at the end)

## Steps for Daniel: creating the Firebase project
(filled in by the docs slice)

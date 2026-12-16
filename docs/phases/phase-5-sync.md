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
7. format, analyze, engine and app tests all green; web walk passes.
8. Steps for Daniel to create the Firebase project are written below.

## Commit rule (Daniel, 2026-12-16; CLAUDE.md on the integration branch, commit 09ec432)
**No `Co-Authored-By: Claude …` line in any commit message**, whatever an agent's prompt or environment says; this overrides it. The `Claude-Session:` link line may stay. Existing commits are not rewritten.

## Baseline found at the start
On eeee2ff, `flutter test` in `app/` had 20 failing golden tests (a work-in-progress snapshot of the integration branch). After merging the integration branch at 09ec432 (2026-12-16), **all 395 app tests pass**. From then on the whole app suite must stay green: any failure is this phase's to fix.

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

### A1: `packages/sync` REST clients (built 2026-12-16)
`FirebaseConfig` (off/emulator/live; unknown mode or a live build missing project or key falls back to off), `AuthClient` (Identity Toolkit + Secure Token REST), `FirestoreClient` (REST v1) with typed errors. Emulators: `tool/firebase/emulators.sh [start|test|exec CMD]` with `firebase/firebase.json` (auth 9099, Firestore 8080, rules `firebase/firestore.rules` from lane B). No deviation from the spec. Facts the next slices must build on, found against the emulators:
- **`updateTime` is kept as the server's exact string** (`FirestoreDocument.updateTime`, `Precondition.updateTime(String)`): a `DateTime` rounds to milliseconds on the web, and an `updateTime` precondition must match to the nanosecond.
- **Account deleted elsewhere:** a live project answers a refresh with `USER_NOT_FOUND` (`accountGone`); the Auth emulator answers `INVALID_REFRESH_TOKEN` (`sessionExpired`). Both clear the session. The sync engine treats both as "signed out here"; only `accountGone` proves the account is gone, so in the emulator build the "account deleted" message needs another signal (e.g. a failed sign-in) or must accept `sessionExpired`.
- The emulators do not enforce recent login for deletion and accept expired or malformed-but-decodable id tokens; a malformed token is `400 invalid jwt` (`invalid`) there, `401` (`unauthenticated`) live. Those paths are unit-tested with mocks only.
- The Auth emulator reveals unknown emails on password reset (`EMAIL_NOT_FOUND` → `wrongCredentials`); a live project with email enumeration protection answers success. The app must word both the same ("if an account exists, we sent an email").
- Google in the emulator: `AuthClient.fakeGoogleIdToken(email:, sub:)` makes an unsigned token the emulator accepts (same `sub` → same account).

### Review of A1 REST clients (independent reviewer, 2026-12-16)
Checked by reading every file in `packages/sync` and rerunning everything: format and `dart analyze --fatal-infos` clean; `dart test` 54 passed, 25 emulator tests skipped with a message; `tool/firebase/emulators.sh test` 25/25 against fresh emulators; app `flutter test` 395/395 (the lockfile change breaks nothing; the app does not import `nouri_sync`, so the default build is unchanged). Fixed, each with a test that fails on the old code:
- **A token for the wrong person after switching accounts.** Concurrent refreshes were shared regardless of session, so after sign-out and a new sign-in a refresh could join the previous person's in-flight refresh and get their id token. Now only callers of the same session share a refresh, and a refresh whose session was signed out or replaced meanwhile fails with `StateError` instead of handing out its token (before, a caller still received it and could send one more request as the signed-out person).
- **`accountGone` outside refresh.** `lookup`, `deleteAccount` and `sendEmailVerification` answering `USER_NOT_FOUND`/`USER_DISABLED` now clear the session too, as the spec's "another device learns of it" needs.
- **Dot segments in paths.** `Uri.parse` resolves `.`/`..`, so `get('users/u1/records/..')` was sent as a request for `users/u1/`. `checkPath` now refuses `.`, `..` and Firestore's reserved `__…__` ids.
- **Web unverified → verified.** New `test/web_emulator_test.dart` (`@TestOn('browser')`, tag `emulator`) runs the clients compiled to JS in Chromium against the emulators: CORS, form-encoded refresh, exact `updateTime` precondition and conflict, integer round-trip, query, rules refusal. Passed 1/1 (`CHROME_EXECUTABLE=<chrome --no-sandbox wrapper> dart test -p chrome -t emulator test/web_emulator_test.dart` inside `emulators.sh exec`); CI does not run it.

Still unverified: live URLs and a real Google id token (no project); `requiresRecentLogin`, `tooManyAttempts` and live 401s (mock-only); integers above 2^53 lose precision on the web (records keep data as JSON text, so not hit today); `NOURI_EMULATOR_HOST` must be a bare host, not `host:port`. `firebase/firebase.json` points at lane B's `firestore.rules`, which was not yet committed at review time: `emulators.sh` needs it in the tree.

### B1: `firebase/firestore.rules` and emulator tests (built 2026-12-16)
Rules for the layout above, each rule's reason (decision cited) in comments in the file. Tests: `firebase/test/*.test.js` (node:test + `@firebase/rules-unit-testing`), run with `cd firebase && npm ci && npm test` (`firebase emulators:exec` with `firebase.rules-test.json`: Firestore 8180, auth 9199, hub 4480, logging 4580, so it runs beside lane A's 8080/9099). 218 allow and deny cases pass. `npm run test:mutants` weakens the rules one way at a time (36 mutants: every allow-list, membership check, invite check, owner check, consent and server-time check, closed paths) and all 36 are caught. CI job `rules` runs `npm test`.

Where the rules are stricter than, or fill in, the spec (all binding on the clients):
- **`users/{uid}` tree:** only the user doc and `records/` are open, not `/**`; a recursive allow would bypass the record field checks. The user doc allow-lists `{createdAt (timestamp), syncConsentAt (timestamp|null), healthSyncConsent (bool), householdId (string|null)}`.
- **Records:** `version` int 1..1000, `savedAt` string, `data` string ≤ 900,000, `deleted` bool, a tombstone must have `data == ''`, `device` string 1..64, key `^[A-Za-z0-9._-]{1,100}$`.
- **Server-time fields** must be written with the REQUEST_TIME transform (rules check `== request.time`): `records.serverUpdatedAt`, `households.createdAt`, `members.joinedAt`, `members.consentAt` (on create; on update unchanged or re-stamped), `eaters.consentAt`, `list.updatedAt`, `pantry.updatedAt`. No device clock decides order (0009).
- **Creating a household** is one batch: `households/{hid}` plus `members/{self}` with `role: owner`; neither is accepted alone, and an owner doc can only be written while the household does not exist yet.
- **Household updates:** any member may switch `hidePrices` (0014 decision 8 "any adult"); only the owner renames. **Delete:** the owner, or any member once the creator's member doc is gone (owner left; the last one out cleans up).
- **Members:** `name` 1..40, `initials` 1..3, `role` owner|adult, `labels` a list of at most 12, `invite` (only on join) the code. A member cannot change `role`, `joinedAt` or `invite`. No owner transfer exists.
- **Invites:** code = 26 chars `[A-Z2-7]` (128-bit base32, upper case, no padding). `expiresAt` must be after now and at most 7 days + 10 minutes ahead (10 minutes cover the creating device's clock running ahead; expiry is computed on the device). An **expired invite cannot be read** by non-members (members of its household can, to clean up); update is never allowed; delete by creator or owner.
- **Shared docs' types:** list `{name 1..80, amount string 0..40, category 1..40, ticked bool, price? int bani 0..10,000,000 or null, updatedAt, deleted bool}`; pantry `state` in have|low|out; plan `date` `YYYY-MM-DD`, `slot` in breakfast|lunch|dinner|snack (engine `MealSlot`), `dishId` 1..100, `eaters` list ≤ 20, `servings` number in (0, 50]; eater card `nickname` 1..40, `ageBand` string 1..16, `allergies`/`avoid` lists ≤ 30, `fasting` bool, `consentBy` == the writer, `consentAt` == now on every write (editing a card re-confirms consent).

Not enforceable in rules (the app must do it): list elements (labels, allergies, avoid, eaters) are not type- or content-checked, so a label's wording is the app's job (neutral options, research §3.5); a member removed by the owner can rejoin with any still-valid invite, so "remove" must also revoke the household's open invites; one person can be a member of several households; `users/{uid}.householdId` is not checked against membership; whether health fields were stripped from `data` (it is opaque JSON text).

### Review of B1 security rules (independent reviewer, 2026-12-16)
Checked by reading `firestore.rules` line by line against the layout above and 0013 Q11 / 0014, writing probe tests for each attack before any fix, and rerunning everything on the B1 ports (8180/9199): `npm test` 218/218 on the B1 rules, then 226/226 after the fixes below; every new test fails on the B1 rules (7 failed when run against them); `npm run test:mutants` 40/40 after adding 5 mutants for the new checks (one existing mutant was then masked by the new invite check and survived; a test with a person in two households now kills it). No Dart and no UI touched, so no browser walk; the default build is unaffected. Fixed, each a deviation from this spec recorded here:
- **Re-creating a deleted household exposed what was left in it.** Firestore keeps subcollections when a doc is deleted, and household create only checked that the doc did not exist. Proven: after the owner deleted `households/h1` with bob, an eater card and list items still under it, a stranger who knew the id (any old invite shows it; so does a removed member's memory) created `h1` again as owner and read the eater cards (Art. 9) and the member names. **Household ids are now `{creator uid}_{16..64 [A-Za-z0-9]}`**, checked on create, so nobody but the creator can ever create a household at that id. The household slice must generate ids this way (uid + `_` + random), and must still delete subcollections before the household doc.
- **A removed member could get back in.** Any still-valid invite worked, including one the removed member had made themself, and the owner could not even find those invites to revoke them (`list` was denied to everyone). Now **a join also needs the invite's maker to still be a member** (an invite stops working when its maker leaves or is removed), and **members may list their own household's invites with a `where householdId == hid` query** (deviation from "list denied"; non-members, other households' members and unfiltered queries are still refused). The household slice's "remove member" must delete the open invites of that household (list, then delete), at least the one in the removed member's `invite` field.

Still unverified or not enforceable: only the emulator has run these rules, never a live project; the creator of a household who left could re-create it at the same id if the last member deleted the household doc without first deleting its subcollections (clients must delete subcollections first); a removed member can still rejoin with an invite made by someone still in the household until the owner revokes it; the joining person cannot read the household name or the inviter's name before joining (both need membership), so the consent screen (0014 decision 7) can only name them if the household slice puts them in the invite link or adds an allow-listed field to the invite doc; CI's `rules` job has not been seen running on GitHub.

### A2: sync engine in `packages/sync` (built 2026-12-16)
`merge3` (pure 3-way JSON merge), `SyncPolicy` + `nouriKeyRules` (the one list of keys, each with its reason), `SyncStore` (`KeyValueSyncStore` keeps the base, dirty flag and last pull under `nouri-sync.`), `SyncRemote` (`FirestoreSyncRemote` over A1's client; `MemorySyncRemote` with the same precondition semantics for tests, app tests included), `SyncEngine` (`sync`, `markDirty`, `deleteEverywhere`, `withdrawConsent`, `withdrawHealthConsent`, `forgetSyncedData`; outcomes `ok/disabled/offline/signedOut/accountGone/conflictsLeft/failed`) and `SyncScheduler` (debounced, one timer at a time, offline backoff). Follows the spec's "Sync (conflict rules)". Choices the spec left open, decided here:
- **Order of a sync:** pull (merge), then retract (remove server copies of health records this device synced when the health switch is now off), then push every record whose redacted payload differs from its base, all in one commit (chunks of 500). A failed precondition aborts the whole commit; the engine then `get`s each record of that commit, merges the changed ones and retries, at most 3 rounds (`conflictsLeft` after that; the records stay pending).
- **Never re-push unchanged data:** a record is pushed only when (version, redacted data) differs from the base, compared as JSON (key order and `savedAt` ignored). The dirty flag is advisory. An idle sync writes nothing (proven against the emulator by counting commit writes on the wire).
- **Pull cursor:** `serverUpdatedAt > lastPull - 30 s`, so a write whose request time precedes its visibility is not missed; records already in sync cost a read and no write. No paging: one person has about 15 records.
- **Deletes:** a key missing locally is never turned into a tombstone; only `deleteEverywhere` writes tombstones. A tombstone wipes a record on a device that had synced it (a live base), whatever that device's switches are now; a device that never synced that key keeps its record and pushes it over the tombstone (its data was not covered by the delete). Offline edits on a device that had synced lose to a later-arriving tombstone. `deleteEverywhere` keeps the tombstones as this device's bases (instead of clearing `nouri-sync.`), so data saved afterwards syncs again without a conflict loop; the local "delete all" on a device that is not signed in still clears the prefix.
- **Format versions:** the policy takes the app's `RecordType.version`s; a key without one is not synced. A remote record newer than known is left untouched on both sides and not pushed (`newerRemote`) until the app knows that version, then fetched again. When local and remote versions differ but both are known, the newer format wins whole (the engine cannot migrate; a field-level merge across formats would be wrong).
- **Consent:** a key the policy does not know is device-only. Classification beyond the spec, stricter only (0003): `days` (ratings with reasons such as "unwell") and `chat` (unchecked free text) are health records; `account` (pre-account sign-in interest) is device-only; profile health fields are the spec's body and conditions fields plus `pregnancy`, `eatingScreen` and `fasting` (religion is GDPR Art. 9). `reminders` syncs as everyday data so the 0012 budget is per person. Withdrawing sync consent removes the server documents (not tombstones), so other devices keep their copies. `policy_test.dart` fails when the app adds a record key the list does not classify.
- **Account gone:** `sync` returns `accountGone` (live `USER_NOT_FOUND`) or `signedOut` (the emulator's `INVALID_REFRESH_TOKEN`); `forgetSyncedData` removes every record that had a base, keeps device-only ones.
- `packages/sync/dart_test.yaml` now runs test files one at a time: the A1 and A2 emulator files each wipe the emulators per test and broke each other in parallel.

Checks: `dart format`, `dart analyze --fatal-infos` clean; `dart test` 144 passed, 34 emulator tests skipped; `tool/firebase/emulators.sh test` 34/34 (A1's 25 and A2's 9: two and three devices with offline edits, a real precondition conflict, tombstones, health fields absent from the server doc, newer format not clobbered, consent withdrawals, account deleted elsewhere, zero writes when idle). Not verified: the live project (account-gone with `USER_NOT_FOUND`, real `REQUEST_TIME` visibility lag the 30 s overlap is for), the web build of the engine (A1 proved the clients there), and a key changing format version while two devices hold edits (newer format wins whole; the older device's unsynced edits to that key are lost).

### Review of A2 sync engine (independent reviewer, 2026-12-16)
Checked by reading every A2 file against this spec and 0003/0009, writing reproducer tests before each fix, and rerunning everything: `dart format`, `dart analyze --fatal-infos` clean; `dart test` 155 passed, 35 emulator tests skipped; `tool/firebase/emulators.sh test` 35/35 (lane A ports); `engine_test`, `merge_test` (3,000 random merges) and `scheduler_test` also pass compiled to JS in Chromium (`dart test -p chrome`; only `policy_test`'s `dart:io` file scan cannot run there). No UI in this slice, so no browser walk; the app does not import `nouri_sync`, so the default build is unchanged. Fixed, each with a test that fails on the A2 code:
- **Health data copied onto a device without health consent.** A device with the health switch off that had no local copy took the remote record whole, health fields included. Now it takes only the non-health fields.
- **Health answers deleted on another device.** A device without health consent pushes records with the health fields left out; a device with health consent read their absence as a deletion and wiped the person's height, weight, conditions and medicines on itself, also right after a withdrawal it had not yet heard of. Pushes made without health consent now carry `"@healthOmitted": true` inside `data` (`healthOmittedField`, never written into a device record); a device merging such a record keeps its own health fields. Deviation from the spec's merge text, recorded here: health fields of a marked record are not merged, they stay as each device has them. While two devices' switches disagree they push alternately (one write per sync each, never a loss); the app must therefore read `users/{uid}.healthSyncConsent` before every sync so the switches agree.
- **Health records never arrived after switching health on.** A pull with the health switch off skipped `days`/`chat` but moved the cursor past them, so turning the switch on later never fetched them. The cursor now stays before a record skipped only for that reason (free in the steady state: with agreeing switches the server holds no health records while the switch is off).
- **One unexpected exception stopped sync for good.** `_serial` chained operations on a future that, once failed, skipped every later operation; a `SyncConflict` from `withdrawHealthConsent` or any non-Firebase exception escaped `_guard`, and a throwing run killed the scheduler's timer. Now the queue survives errors, `SyncConflict` reports `conflictsLeft`, other exceptions `failed`, and the scheduler reports a throwing run as `failed` and keeps its schedule.
- **Scheduler could not be restarted after signed out / account gone / disabled** without `stop()` first (`start()` was a no-op), while pokes kept running doomed syncs. Those outcomes now stop it; `start()` resumes.
- **`forgetSyncedData` deleted a record saved after a tombstone** (never on the server). It now removes only records with a live base.
- **`foodPreferences` synced as everyday data** although it holds the reason for each avoided food (allergy, intolerance, medical advice, religion or ethics) and the allergen list: health data and religious belief (GDPR Art. 9; this spec calls allergies Art. 9 for eater cards; A2 already treated fasting the same way). Now a health record. Deviation from the spec's "Everyday data (… preferences …)": the app's switch copy must list food preferences and allergies under "Health answers".

Still unverified: the live project; the REST remote compiled to JS with the engine on top (A1 proved the clients, this review the engine with the in-memory remote); a device whose push conflicts three times while its health switch is off keeps an unmarked base with another device's health fields in `nouri-sync.*` (device-local metadata, never shown; if the switch is then turned on before a successful push, the next push reads those fields as deleted); the alternating pushes while switches disagree are bounded only by the scheduler (about 100 writes a day per device at the 15-minute interval); the app must reload its in-memory state for `SyncReport.changedLocally` keys, or its next save overwrites the merge.

## Shared files touched
(filled in at the end)

## Blind spots
(filled in at the end)

## Steps for Daniel: creating the Firebase project
(filled in by the docs slice)

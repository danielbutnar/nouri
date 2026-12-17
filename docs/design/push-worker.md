# Push Worker: reminders on the iPhone web app

Phase 5 slice B2 (2026-12-16). Code: `workers/push/`. Decisions it serves: 0005 (audit answer B), 0009, 0012 "Reminders, decided from the evidence" (above all "Delivery" and sections 1–5), 0003 part 6 (privacy and deletion). Nothing is deployed and no Cloudflare account exists; the module runs in tests, and was run once locally in Cloudflare's own runtime (see "What was proven").

## 1. Why a Worker at all
- **Safari forbids silent pushes, and a web app cannot schedule local notifications** (Apple web push docs, opened 2026-12-16, as recorded in 0012 "Delivery"). Every push on the iPhone must show a notification, so the decision "is this reminder still wanted?" must be made *before* sending, on a server. A dinner prompt "only if the day is not counted" therefore needs a server that knows about the skip.
- **Firebase Spark has no server code** (no Cloud Functions, no Cloud Run; 0009 "Consequences"), and the project stays on Spark.
- Daniel chose **a free Cloudflare Worker** for this on 2026-12-16 (0005 audit answer B; research/decision-audit/README.md §5).
- Android keeps local reminders (0012 "Delivery"); the Worker is for the web app, iPhone first. A desktop browser that installs the web app can use it too.

## 2. Where it sits, and phase 4's model Worker
- Its own Worker, **`nouri-push`**, with its own D1 database. Phase 4 owns the model Worker (0005 item 1: "the API key never ships in the web app"). The two share **nothing but the Cloudflare account** they are deployed from: no code, no bindings, no secrets, no database. A bug or a leaked secret in one does not reach the other, and either can be deleted alone.
- All routes are under **`/push/*`**, so if the two are ever put behind one hostname, a route group (`example.workers.dev/push/*` to `nouri-push`) separates them without code changes.
- Shared account limits to keep in mind: Workers Free allows **5 cron triggers per account** (this Worker uses 1) and **100,000 requests a day per account**, shared by both Workers.

## 3. Cloudflare free tier (developers.cloudflare.com, opened 2026-12-16)
| Limit (Workers Free) | Value | Source page |
|---|---|---|
| Requests | 100,000 a day (resets 00:00 UTC) | workers/platform/limits |
| CPU time | 10 ms per invocation, HTTP and cron alike | workers/platform/limits |
| Cron triggers | 5 per account | workers/platform/limits |
| Subrequests | 50 per invocation | workers/platform/limits |
| Memory | 128 MB per isolate | workers/platform/limits |
| D1 rows read / written | 5 million / 100,000 a day; 5 GB stored | d1/platform/pricing |
| D1 when a daily limit is hit | queries fail until 00:00 UTC | d1/platform/pricing |
| KV reads / writes / deletes / lists | 100,000 / 1,000 / 1,000 / 1,000 a day; 1 GB | kv/platform/pricing |
| Cron | runs on UTC; `* * * * *` is the finest schedule shown | workers/configuration/cron-triggers |
| WebCrypto | ECDH, HKDF, AES-GCM, ECDSA P-256, RSASSA-PKCS1-v1_5 supported | workers/runtime-apis/web-crypto |

**Sizing.** The cron runs every minute: 1,440 invocations a day, well inside 100,000 requests. Each tick reads every person with a device (one row each) plus the last 8 days of the sent log and 2 days of skips: about 1,440 × (people + their recent rows) rows read a day, so **about 3,000 people before D1's 5 million reads a day** become a concern; Nouri has about 5. Writes per person per day: at most 3 sent rows, a few skips, one settings refresh, about 10, so D1's 100,000 writes a day cover thousands of people. If it ever grows, the next step is a `next_due` column so a tick reads only people due now.

**CPU (unverified).** The 10 ms CPU limit per cron invocation is the tightest limit. Sending one reminder costs one ECDH, one HKDF chain, one AES-GCM encryption, and an ES256 signature per push service origin per tick. The Worker caps sends per tick (`MAX_SENDS_PER_TICK`, default 10); what is not sent waits for the next tick inside its 30-minute window, highest priority first. Whether 10 sends fit in 10 ms on Cloudflare was **not measured** (no account); lower the cap if ticks are cut off.

**Subrequests (review round 3).** Each tick also counts its push POSTs and store (D1) calls against `SUBREQUEST_BUDGET` (40, under both the 50 subrequests and D1's 50 queries per invocation on Workers Free): a person is sent only when the most their send can cost (claim, a POST and a possible removal per device, a count, a release or delete: `3 + 2 × devices`) still fits; the others wait for the next tick inside their window (`deferred` in the tick summary). A store error after a claim releases the claim (unless a device already got the reminder), so it is tried again rather than lost for the day. Not measured on Cloudflare (no account).

## 4. Storage: D1, not KV
KV's free tier allows **1,000 writes a day** (and 1,000 deletes), so with about 10 writes per person a day it would stop at about 100 people, and its writes are eventually consistent (a skip might not be seen by the next tick). D1 allows **100,000 writes a day**, is a SQL database with transactions (`batch`), so "claim this reminder once" is one `INSERT OR IGNORE`, and deletion of a person is one transaction over four tables. **D1 chosen.** Schema: `workers/push/schema.sql`. The storage sits behind one interface (`src/store.js`) with a D1 implementation and an in-memory one for tests.

## 5. Data held, and nothing else
Per person, keyed by a **salted pseudonymous id** (`pid` = HMAC-SHA-256 of the Firebase uid with the secret `PSEUDONYM_SALT`; the uid itself is never stored):
| Data | Why |
|---|---|
| Push subscriptions: endpoint, `p256dh`, `auth` (at most 5 devices) | to send; personal data (0012 section 2) |
| Time zone | to send at the person's local time |
| Capture slots in force and their prompt times; budget 0–3 | 0012 sections 1–2 |
| User-scheduled reminders: which (review, plan, shop, cue), weekdays, time | 0012 sections 1, 4 (they outrank capture and share the budget) |
| Quiet hours; a pause date; per-slot pause dates; win-back on/off; "fewer days" on/off | 0012 sections 1, 3 |
| Skip signals: date and slot (`breakfast`, `lunch`, `dinner`, `capture` = the day is counted, `all` = "Not today") | 0012 section 2: "a salted id, the date and the slot" |
| Date of the last log the app reported (`lastLog`) and the local date of the first subscription (`since`) | silence: from day 3 without a log capture prompts stop and only the win-back ladder runs (0012 section 3) |
| Sent log: date and reminder key (`capture:dinner`, `winback:day3`, …) | once only, the daily budget and the weekly ceiling |
| Time of the last authenticated call (`seenAt`) | retention (below) |

**Not held, by construction:** no food, meal content, amounts, calories, weight, mood, medicines, safety state, screening results, gate status or reasons for a pause, and no name or email. Every route **refuses unknown fields** (400) instead of dropping them, so nothing else can reach storage even by mistake (tested). The app applies the rules that need health data before it sends settings (see section 8); the Worker only ever sees the outcome (a lower budget, a pause date), never the reason.

`lastLog` only ever moves forward: a settings refresh carrying an older date (a device that has not synced yet) keeps the stored one, so it cannot start the silence rules for someone who is logging. A browser subscribed again under another account moves to that account, and the previous person, if left with no device, is deleted as on unsubscribe.

`lastLog` and `since` go beyond the list the slice started from (subscription, salted id, time zone, slots and budget, quiet hours, pause, skip signals). Without them the Worker could not stop capture prompts after 3 days of silence and would keep prompting a person who has stopped using Nouri every day, which 0012 forbids. A date is the least that does this; a "last seen" time alone would count opening the app as logging.

**Retention and deletion.**
- `POST /push/unsubscribe {everything: true}` deletes every row for the person (people, subscriptions, skips, sent) in one transaction. **The app calls it before account deletion and before "Delete all my data" while syncing (everywhere)** while the ID token is still valid; account deletion has no server hook on Spark (0009), so the app's deletion order is the only trigger. Removing the last device (`{endpoint}`) deletes everything but the log of what was already sent (pseudonym, date, prompt key), which ages out with everyone's after `KEEP_DAYS` (35): switching reminders off and on again the same day, which the app does itself for a safety hold, must not reset the 0012 daily budget and weekly ceiling (review round 2: a budget of 1 sent the same dinner prompt twice). `{everything: true}` removes the log too.
- **Account deletion does not wait for the Worker (review round 4).** When `{everything: true}` cannot reach the Worker (an outage, a blocked `workers.dev` host) or fails, the account deletion goes ahead anyway: blocking it kept the account and its synced health data on Firebase for good, behind a message that blamed the connection. The person is told ("Nouri's reminder server couldn't be reached; it deletes what it holds for you by itself within two months"). The Worker's own retention is the backstop: no authenticated call for 60 days deletes the person (next bullet but one); each device drops its browser subscription when it learns the account is gone (sign-out), and the push service then answers "gone", which deletes the subscription sooner. Until then a device that has not opened Nouri since may still get a reminder. "Delete all my data" everywhere still waits for the Worker (the account stays, so it can be tried again).
- A push service answering **404 or 410** (subscription gone, RFC 8030 section 7.3) removes that subscription, and the person with it when it was their last.
- **No authenticated call for 60 days** deletes the person (daily at 03:17 UTC). The win-back ladder ends at day 30, so nothing is lost; this also cleans up after a deletion whose `unsubscribe` call never arrived.
- Sent and skip rows older than 35 days are deleted daily.
- Rotating `PSEUDONYM_SALT` orphans every row (they then expire after 60 days); do not rotate it without a migration.

## 6. Authentication
- The app sends `Authorization: Bearer <Firebase ID token>`. The Worker verifies it as Firebase documents for third-party JWT libraries (firebase.google.com/docs/auth/admin/verify-id-tokens, opened 2026-12-16): header `alg` = `RS256`, `kid` one of the keys at `https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com` (X.509 certificates; the Worker takes the public key out with a small DER reader), signature valid; `exp` in the future; `iat` and `auth_time` in the past (60 s skew); `aud` = the project id; `iss` = `https://securetoken.google.com/<project id>`; `sub` a non-empty uid (at most 128 characters).
- Certificates are cached for their `Cache-Control: max-age` (about 6 hours on 2026-12-16); an unknown `kid` refetches at most once a minute.
- **Emulator tokens** (unsigned, `alg: none`) pass only when `ALLOW_EMULATOR_TOKENS = "true"` **and** the project id starts with `demo-`, so a production deploy with the flag mistakenly on still refuses them. The claim checks still apply.
- A token is a bearer secret; it is never logged. Errors return `401 unauthenticated` without the reason.
- CORS allows only the origins in `ALLOWED_ORIGINS` (the GitHub Pages origin by default).

## 7. Routes (the contract the app will use)
All `POST`, JSON, at most 8 KB.
| Route | Body | Effect |
|---|---|---|
| `/push/subscribe` | `{subscription: PushSubscription.toJSON(), settings}` (`settings` optional after the first device) | stores the device and settings |
| `/push/settings` | `{settings}` | replaces the settings; also refreshes `seenAt` (send on app open, at most daily, and on any change) |
| `/push/skip` | `{date: 'YYYY-MM-DD', slot}` | records a skip for a date within a day of today; a meal slot or `capture` also moves `lastLog` forward to that date (one statement, so it cannot undo a settings update arriving at the same time) |
| `/push/unsubscribe` | `{endpoint}` or `{everything: true}` | removes one device, or everything |

`settings`: `{timeZone, budget: 0..3, slots: {breakfast?|lunch?|dinner?: {minute, pausedUntil?}}, scheduled: [{id: review|plan|shop|cue, weekdays: [1..7], minute}], quiet: {start, end}, pausedUntil, winBack, fewerDays, lastLog}`; minutes after local midnight, dates `YYYY-MM-DD`. Subscription endpoints must be `https` on a known push service (`fcm.googleapis.com`, `updates.push.services.mozilla.com`, `push.apple.com`, `notify.windows.com` and their subdomains; overridable with `PUSH_HOSTS`), so the Worker can never be made to POST to an arbitrary URL. The host list is from memory, **not re-checked against each browser's docs**.

## 8. When a reminder is sent (0012, mirrored from the engine)
The rules are pure functions in `src/schedule.js`, mirroring `packages/engine/lib/src/reminders.dart`. Every threshold is grade C (0012).

**Decided by the app** (it has the health data), sent as settings:
- the eating-disorder / compulsive-use / under-18 gate's cap of 1 capture prompt a day (0003 parts 4–5): the app sends `budget: 1` and one slot;
- start weeks (1 a day in weeks 1–2): the app sends the evening slot only; when they end it sends the chosen slots on the next open (if the person does not open the app, they stay at 1: Nouri never raises the number itself);
- a slot paused after 5 ignored prompts (7 or 14 days): `slots.<slot>.pausedUntil`;
- a pause the person chose: `pausedUntil`, with no reason;
- a level 2–3 safety event (the emergency hold) or a rise in eating-disorder flags (review round 1): the device in the hold **takes its own subscription off** (`/push/unsubscribe {endpoint}`, exactly what turning reminders off on that device sends) and sends nothing else until the hold ends, then subscribes again with the current settings; any settings it sends meanwhile (a tap on "Get reminders" during the hold) say `budget: 0` with no slots, exactly what a person who chose 0 a day sends. So the Worker cannot tell a hold from a choice (an earlier version sent "today + 31 days", recomputed daily, which it could), and another device's daily settings refresh cannot bring reminders back to the device in the hold (the Worker keeps one settings row per person, and the last device to refresh wins). The hold is device-bound, as on the native build (the `safety` record never syncs): the person's other devices keep their reminders.

**Applied by the Worker:**
- **Budget:** 0–3 non-safety pushes a day; 0 sends nothing. Candidates are ranked **user-scheduled > capture > win-back**, then by time; the first `budget` are kept, the rest **dropped, not queued**. A message already sent keeps its place, so a later skip frees no budget for another.
- **Ceilings:** at most `budget` a day and **7 × budget over the last 7 days (7 at budget 1, 21 at 3)**; this also holds when the budget is lowered mid-week.
- **Quiet hours** (22:00–07:00 by default, movable, may wrap midnight): a reminder inside them is dropped and takes no budget. A reminder late in its send window is not sent once the current minute is inside quiet hours (cron lag never pushes into the night).
- **Capture prompts are skipped once the day is counted** (skip `capture`) or the slot's meal logged (skip `breakfast|lunch|dinner`); "Not today" (skip `all`) stops every non-safety push for that calendar day.
- **Silence:** from day 3 without a log (counted from `lastLog`, or from `since` if none), capture and user-scheduled prompts stop; the win-back ladder runs at the dinner prompt time (day 3; the first eve of a Monday or a 1st on or after day 7; day 14; day 30), with its own off switch; after day 30 nothing.
- **"Fewer days"** step-down: capture prompts on Monday, Wednesday, Friday and Sunday only.
- **Send window and TTL:** a reminder goes out from its minute to 30 minutes later (cron lag, ticks over the CPU cap); the push carries **TTL 2 hours** (0012 section 2) and `Topic: nouri-reminder`, so a newer reminder replaces one still waiting at the push service. A failed send is retried on later ticks inside the window, then dropped. Each reminder is claimed in the sent log before sending, so overlapping ticks never send twice; a reminder reaches all of a person's devices and counts once.
- Safety messages (0003) are **not** sent by this Worker; they are in-app.

Not in this Worker yet: the step-down and step-up *offers*, ignored-prompt counting, and the "Not today" 4-in-14 offer. They need taps and logs, so they stay in the app's engine; the Worker obeys their results through settings.

## 9. What it says (0012 section 5)
Title always "Nouri". Bodies are the app's banner texts (`reminder_copy.dart`): capture "10-second check-in?"; win-back day 3 "Here's a 10-second way to log today.", landmark "Monday is a fresh start. Want to begin with one small log?" (or "The 1st"), day 14 "Want Nouri to ask less, or to pause for a while?", day 30 the last check-in; user-scheduled ones a neutral offer. **Never a meal name, a count, a food, a number or a banned word** (tested against a pattern). The encrypted payload is `{v, kind, key, date, slot?|step?|id?, title, body, tag}`: it names the moment so the app can open the right screen and offer "Same as usual / Photo / Later / Not today"; nothing about food or health.

## 10. Push protocol
- **RFC 8291** message encryption (`aes128gcm`, RFC 8188): a fresh P-256 key pair and 16-byte salt per message, ECDH with the subscriber's `p256dh`, HKDF with the `auth` secret, AES-128-GCM, one record (delimiter `0x02`, record size 4096), body at most 4096 bytes. Reproduces **RFC 8291 Appendix A byte for byte**, every intermediate value included.
- **RFC 8292 VAPID:** `Authorization: vapid t=<ES256 JWT>, k=<public key>`, JWT `{aud: push service origin, exp: now + 12 h, sub: VAPID_SUBJECT}`; the subject must be `mailto:` or `https:` (RFC 8292 section 2.1; Apple is reported to refuse others, not re-checked). The private key is only ever a Worker secret.
- Headers: `TTL: 7200`, `Content-Encoding: aes128gcm`, `Urgency: normal`, `Topic: nouri-reminder`.

## 11. The app side (built in phase 5 slice F4, 2026-12-17)
Built in `app/lib/platform/push/` (config, settings mapping, Worker client, browser bridge, controller), `app/lib/features/reminders/push_card.dart` and `app/web/push-sw.js` (its own scope `push-sw/`, only `push` and `notificationclick`, no fetch handler or cache, so it cannot collide with an offline worker at the root). Off unless the build sets both `NOURI_PUSH_URL` and `NOURI_VAPID_PUBLIC_KEY` and has sign-in. Proof: `tool/push_proof.mjs`; contract tests: `workers/push/test/app_contract.test.js`. Deviations are listed in docs/phases/phase-5-sync.md, "F4". What it had to do:
1. **Service worker** (`app/web/push-sw.js` or part of the app's own service worker): on `push`, `event.waitUntil(self.registration.showNotification(title, {body, tag, data}))` (Safari revokes the permission after silent pushes); on `notificationclick`, focus or open `…/nouri/#/today` with the slot. The JSON is trusted only for display; the app re-reads its own state.
2. **Subscribe** (Dart, `package:web`), only after sign-in, on a button tap (iOS requires a user gesture, and the app to be installed to the Home Screen, iOS 16.4+): `Notification.requestPermission()`, `registration.pushManager.subscribe({userVisibleOnly: true, applicationServerKey: VAPID_PUBLIC_KEY})`, then `POST /push/subscribe` with the Firebase ID token from `packages/sync`'s `AuthClient`. Build config: `--dart-define=NOURI_PUSH_URL=…` and `NOURI_VAPID_PUBLIC_KEY=…` (both public), off by default like `NOURI_FIREBASE`.
3. **Settings mapping** from the engine: `budget` = `ReminderSchedule.slotsOn(today).length` (gate and start weeks applied); `slots` = those slots with `settings.promptMinute(slot)` and each slot's `pausedUntil`; `pausedUntil` = `state.pausedUntil` (a hold never sends a date; see section 8); `quiet`, `winBack`, `fewerDays` as set; `lastLog` = the last date with a log. Send on every change and on app open (at most once a day).
4. **Skips:** when a day becomes counted, `capture`; when a slot's meal is logged, that slot; on "Not today", `all`. **"Later" (or any answer without a log) sends no skip**: a slot skip counts as a log and moves `lastLog`, so sending it for "Later" would hide a real silence (review of B2); the Worker sends each reminder once anyway. Offline: queue and send on reconnect (a redundant prompt is accepted, 0012).
5. **Deletion:** call `unsubscribe {everything: true}` first in "Delete all my data" while syncing and in account deletion; "Delete all my data on this phone" (not syncing) sends only `unsubscribe {endpoint}` for this device, best effort, and never waits for the Worker (review round 2: 0003 part 6, one-tap deletion on the device); `unsubscribe {endpoint}` when the person turns reminders off on this device; sign-out unsubscribes this device.
6. **Consent and notice:** the reminder switch screen names what goes to the Worker (the table in section 5) and where (Cloudflare); a privacy-notice line (0012 section 2, 0003 part 6). Reminders can be used without sync consent: the Worker gets no synced data.
7. **Show the device in Me › Reminders** ("Reminders on this iPhone: on"), and keep the in-app banner as the fallback when push is off.

## 12. Deploying later (for Daniel; nothing done now)
1. A Cloudflare account on Workers Free (no card; Daniel's approval needed as for any account).
2. `npx wrangler d1 create nouri-push --jurisdiction=eu`, put the id into `wrangler.toml`, then `npx wrangler d1 execute nouri-push --remote --file=schema.sql`.
3. `node scripts/vapid-keys.mjs`: the public key into `wrangler.toml` and the app build; `npx wrangler secret put VAPID_PRIVATE_KEY`; `npx wrangler secret put PSEUDONYM_SALT` (32+ random characters).
4. Set `PROJECT_ID`, `ALLOWED_ORIGINS`, `VAPID_SUBJECT` (a reachable contact) in `wrangler.toml`; keep `ALLOW_EMULATOR_TOKENS = "false"`.
5. `npx wrangler deploy`.

## 13. Open items
- **Region and processing terms (open, 0005 / 0012 "Still to do"):** D1 can be created with `--jurisdiction=eu` (developers.cloudflare.com/d1/configuration/data-location, opened 2026-12-16; it must be set at creation; whether the free plan allows it was not stated there). The Worker itself runs at whichever Cloudflare location receives the request or the cron. Cloudflare's data processing terms (DPA) and their fit for this data were **not read**. The push services themselves (Apple, Google, Mozilla, Microsoft) see the endpoint, timing and encrypted payload.
- The privacy-notice line and the consent copy (section 11.6).
- **Export does not include the Worker's copy (open, review round 4).** 0003 part 6 asks for an export of all the person's data. "Export my data" builds the file on the device from the records (and the household when there is one); the Worker's rows (subscriptions, time zone, reminder times, quiet hours and pauses, skip signals including "Not today", `lastLog`, `since`, the sent log, `seenAt`; section 5) are not in it, and the Worker has no read route (section 7: subscribe, settings, skip, unsubscribe only). The skip and sent logs exist only on the Worker. Most of the rest mirrors what the device's own reminders record already holds, which is in the export. To close it: an authenticated `POST /push/export` returning the person's rows (same token checks as the other routes, no new data), and a `reminderServer` section in the export when push is offered. Not built in phase 5: it adds a route to a Worker that is not deployed yet (section 12), and nobody's data is on it until Daniel deploys it.
- ~~0005 should record this design as the answer to "its design (timer, what it may read, consent)".~~ Done in F4 (0005, audit answer B).
- CPU per tick on Cloudflare (section 3) and real push services accepting the messages (section 14).

## 14. What was proven, and what was not
Proven (`cd workers/push && npm test`, Node 22, no dependencies): RFC 8291 Appendix A reproduced exactly (encrypt and decrypt, all intermediates; the RFC page itself was out of this session's network, the values are self-proving through the AES-GCM tag); round trips with generated subscriber keys, wrong keys and tampering refused; VAPID JWTs verify with the public key, audience per push origin; token checks (good token, wrong audience, issuer, expiry, iat, auth_time, subject, signature, kid, algorithm, `alg: none` with and without the dev flag and with a non-demo project, certificate caching), Google's real certificate file (fetched 2026-12-16) parses; scheduling (budget, priorities, ceilings by a 14-day minute-by-minute simulation at budgets 1–3, quiet hours, pauses, skips, silence and the win-back ladder, fewer days, DST); both stores against one contract (D1 through `node:sqlite` with the real `schema.sql`); the Worker end to end with real RS256 tokens and a fake push service that decrypts what it receives; auth rejection on every route; unknown fields refused; unsubscribe and account deletion leave no row. Mutation spot-checks: removing any of 13 checks (skip, TTL, unsigned-token guard, demo-only flag, signature, weekly ceiling, quiet hours, budget room, deletion tables, release on failure, audience, push host list, silence) fails at least one test. With the Auth emulator (`test/emulator.test.js`, optional), a real emulator token passes only with the dev flag.

Run once in Cloudflare's local runtime (`wrangler dev --local`, workerd + local D1, wrangler 4.175.0, outside the repo): routes, CORS, a refused unknown field, D1 writes, and a cron tick that encrypted and POSTed a reminder to `fcm.googleapis.com` for a made-up subscription; FCM answered "gone" and the Worker deleted the subscription and the person.

**Not proven:** a real browser subscription receiving and showing a reminder (Safari on iPhone above all; no device, no deployed Worker); CPU time on Cloudflare's free plan; real D1 (remote) behaviour beyond the local runtime; the push host list against current browser docs; the app side (section 11).

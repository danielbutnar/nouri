# 0009. Storage, privacy, accounts and sync

- **Status:** Accepted (2026-12-15): local-first, with Firebase for accounts and sync
- **Depends on:** 0001 (Flutter), 0003 (safety boundary)
- **Audit corrections (2026-12-16):** facts corrected and premises added from research/decision-audit/storage-sync.md (Firebase pages opened that day); log in research/decision-audit/applied.md. The choice (C, local-first) is unchanged; the audit found Firebase Spark still the best free fit.

## What we are deciding
Where personal data lives, how people sign in, and how data syncs between devices. Daniel wants a "real application": sign in with Google, Apple ID or email, like any other app, on a free server.

## What matters (criteria)
1. Free, with **no risk of surprise bills**.
2. Real accounts: Google, Apple, email.
3. Health data is private: EU region, minimal data on the server, GDPR.
4. Works offline; the phone is never blocked by the server.
5. Little upkeep, so time goes into Nouri itself.
6. No lock-in: the server can be swapped later.

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/storage-sync.md (P1–P22). No research file existed when this was accepted; the "to check before building" item below was first done by the audit.

| Premise | Source | Status |
|---|---|---|
| Spark has no billing account, so it cannot charge | firebase.google.com/docs/projects/billing/firebase-pricing-plans | verified (linking a billing account auto-upgrades to Blaze) |
| Spark projects don't pause | pricing-plans and pricing pages (no pause policy found) | secondary (verified by absence) |
| Health data (Firestore) can be kept in an EU location | firebase.google.com/docs/firestore/locations | verified (location permanent; London and Zürich are not EU) |
| All data stays in the EU | firebase.google.com/support/privacy | wrong: Firebase Authentication runs only in the US |
| Spark limits are generous (1 GiB, 50k reads, 20k writes a day; 3,000 daily sign-in users) | docs/firestore/quotas; docs/auth/limits | verified |
| Email sign-in works on Spark | docs/auth/limits | verified for email + password; email-link capped at 5 emails a day |
| Phone sign-in and multi-factor sign-in | docs/auth/limits; docs/auth/flutter/multi-factor | verified unavailable on Spark (Blaze or Identity Platform) |
| Sign in with Apple needs the Apple Developer Program | firebase.google.com/docs/auth/web/apple | verified |
| FlutterFire covers Nouri's platforms | pub.dev, 2026-12-16 | verified with gaps: no Linux; `google_sign_in` has no Windows or Linux |
| Local-first works on the iPhone web app | drift/sqlite3 web support (pub.dev); webkit.org blog 10218 and 14403 (opened 2026-12-16): home-screen apps exempt from the 7-day cap, evictable under storage pressure unless persistent | secondary (packages); eviction rules verified; test on the device |
| The server is a backup | docs/firestore/quotas (backups, PITR and restore not free) | wrong: no backups on Spark |
| Photos can sync later | Storage FAQ (Cloud Storage needs Blaze since Feb 2026) | wrong on Spark |
| Account deletion removes server data | support/privacy (Auth backups purged within 180 days); no Functions on Spark | secondary (client-driven deletion) |
| Supabase was rejected for a "daily limit" | none; third-party 2026 summaries (supabase.com blocked) | wrong reason: 2 active projects, and free projects pause after 7 days unused |
| Oracle free VPS needs a card | Oracle FAQ (engine-hosting/01-servers.md) | verified |
| Sync behind one interface allows a later swap | pub.dev (supabase_flutter, pocketbase, powersync) | secondary (sign-in is not behind it: users would re-register) |
| Last write wins per record, with timestamps | none | unresearched (needs delete markers and server timestamps, not device clocks) |
| Google is a processor for health data | firebase.google.com/terms; Cloud Data Processing Addendum | verified |

## Options
### A. Local only (SQLite on each device)
Private and simple, but no accounts and no sync. Fails criterion 2.
### B. Supabase (Postgres + auth)
Relational database with the same logins. Rejected for now: the free plan allows only two active projects (Daniel's are in use), and **free projects pause after 7 days of inactivity**, which is the stronger reason for a personal app that may sit unused for a week (third-party 2026 summaries; supabase.com blocked, secondary). *(Corrected 2026-12-16: the earlier reason, a "free daily limit already used up", is not described by any source.)* Appwrite Cloud's free plan also pauses after a week of inactivity (secondary).
### C. Firebase (Auth + Cloud Firestore), Spark (free) plan
The best Flutter support (FlutterFire), except on desktop: no Linux, and Windows for development only. Google and email sign-in built in, Apple sign-in available. The free plan has no billing account attached, so it **cannot** charge (linking one would silently upgrade the project to the paid Blaze plan). It doesn't pause. **Firestore data can be kept in an EU location; Firebase Authentication runs only in US data centres** (email, password hash, IP address, user agent), under the EU–US Data Privacy Framework (firebase.google.com/support/privacy; corrected 2026-12-16). Downside: Firestore isn't relational. That matters little here, because the knowledge, food and recipe data ship inside the app (0004, 0006), and the server only holds each person's profile and logs.
### D. Self-hosted PocketBase on a free VPS (e.g. Oracle Cloud, Frankfurt)
Full control and relational. But Oracle needs a card to verify, free servers can be reclaimed when idle, and we would run and patch the server ourselves (largely automatable, but not entirely).

## Decision
**C, kept local-first.** Chosen by Daniel on 2026-12-15, on Claude's recommendation.
- The app stores everything in a local database on the device and works fully offline.
- Firebase Auth handles sign-in: **Google and email from day one; Sign in with Apple once there is a paid Apple developer account** (Apple requires one for that capability). **Email means email + password** (with a verification email): on Spark, email-link (passwordless) sign-in is capped at **5 emails a day**, and phone/SMS sign-in and multi-factor sign-in need the paid plan (docs/auth/limits; added 2026-12-16). Sign-in data is processed in the US; no health data goes into sign-in fields.
- Cloud Firestore in an **EU location** syncs each user's own data. **Health data is in the EU; sign-in data is in the US.** Security rules let each user read and write only their own documents.
- Sync sits behind one interface in the code (a "sync repository"), so it can move to Supabase or PocketBase later without rewriting the app.
- The Firebase project stays on the **Spark plan with no billing account**, so it cannot incur charges.

## Consequences
- Daniel must create the Firebase project, in his Google account and in an EU location (Claude will give the steps), in the Firebase console, not through Google AI Studio's app builder (which creates a "Starter Tier" project with different terms and fixed regions). The Firestore location can never be changed; only one free database per project.
- *Audit question D (location) answered 2026-12-16: `europe-central2` (Warsaw), see the section at the end. On the free-plan check it asks for: "The first database you create (regardless of its ID) qualifies for the free quota", and location only changes paid rates (firebase.google.com/docs/firestore/pricing, opened by the audit 2026-12-16; storage-sync.md P4), so Warsaw is free on Spark.*
- ~~**Open after audit (2026-12-16):** should sync be an opt-in consent switch, with the app fully usable signed-out and local-only (research area 09 decision rule 16, "keep on device unless the user opts into sync", in "Rules Nouri could implement"; cited as "R16" until review round 4, a label that in that file means the no-deficit rule for minors; audit README, fix D)?~~ **Answered from the evidence (phase 5, 2026-12-17): yes, opt-in.** Area 09 decision rule 16 and its inputs row "Explicit consent per data category", and the storage audit (fix D), all point the same way, and 0003 part 6 asks for consent per kind. As built: the app is fully usable signed out; signing in syncs nothing; sync starts only after a separate consent sheet with everyday data and, since slice S5a (2026-12-17), one switch per health kind (body; conditions, medicines and eating answers; food, allergies and beliefs; day notes and chat), all off by default, stored on the account (`users/{uid}.syncConsentAt`, `healthKinds`, with `healthSyncConsent` kept true exactly when all four are on, for clients from before S5) and asked again on each new device; switching sync or a kind off deletes it from the account copy and keeps each device's. ~~The health switch must still be split per kind (or removed) before the first live build~~ split per kind, as built (docs/phases/phase-5-sync.md, "S5a consent per kind"; the migration shares nothing that was not shared before). Still open: sign-in setup for Android and iOS needs the app IDs and signing keys.
- Health data sits on Google's servers in the EU. That needs a privacy notice and a consent step (GDPR Art. 9), plus account deletion that removes the server data. End-to-end encryption was considered and **not chosen** (0003 part 6): the server can read data so that server-side processing is possible; data is encrypted in transit and at rest.
- Spark plan limits (Firestore 50,000 reads and 20,000 writes a day, 1 GiB stored; 3,000 daily sign-in users) are generous for a personal app. Sync is batched so normal use stays far below them. A sync loop could burn the daily writes in minutes; then Firestore shuts off until the daily reset (local-first keeps the app working).
- **No backups on Spark** (added 2026-12-16): Firestore backups, point-in-time recovery and restore need billing, and so does Cloud Storage, so **photos cannot sync on Spark**. The user's export file is the backup. The server holds a synced copy, so a mistaken "delete all" spreads to every device.
- **Account deletion is done by the app** (no Cloud Functions on Spark): delete the user's Firestore data, then the sign-in account (needs a recent login). Google removes sign-in data from its backups within 180 days.
- **Desktop sync is limited** (added 2026-12-16): no Firebase plugins for Linux, Windows only for development, and `google_sign_in` has no Windows or Linux build. Desktop syncs through the web build in a browser, through Firestore's REST API, or not at all (0001). *Phase 5 chose the REST API for every platform (below), so native desktop sync, Linux included, is now possible; only Google sign-in outside the web is not built yet.*
- Nothing runs server-side on Spark (no Cloud Functions, no Cloud Run), so anything that must happen on a server (e.g. sending iPhone notifications, 0012) needs a separate server: Daniel chose a free Cloudflare Worker for iPhone notifications on 2026-12-16 (audit question B, research/decision-audit/README.md §5); its design is in 0005.
- ~~Conflicts between devices: last write wins per record, with timestamps. Logs are append-mostly, which keeps conflicts rare.~~ Superseded by what phase 5 built (section "Built in phase 5" below): a 3-way merge per record, ordered by server arrival, never device clocks.
- To check before building: the current Spark plan limits and the Firestore locations offered, from Firebase's official pages. **Done 2026-12-16** (research/decision-audit/storage-sync.md).

## Firestore location (2026-12-16)
Daniel had no preference among the EU options and let Claude choose. **Choice: `europe-central2` (Warsaw).** It is the closest EU region to Romania (lowest delay) and inside the EU. London and Zurich are outside the EU. The location can never be changed after the database is created. Before creating it, check that the free plan (Spark) allows this region. If it doesn't, use `eur3` (Belgium/Netherlands, multi-region).

## Built in phase 5 (2026-12-16 to 2026-12-17)
Spec, slices, reviews and blind spots: [docs/phases/phase-5-sync.md](../phases/phase-5-sync.md). Nothing is live until Daniel's project exists (steps at the end of that file); the default build stays local-only.
- **REST clients, not FlutterFire.** `packages/sync` is pure Dart over the public Firebase Auth (Identity Toolkit, Secure Token) and Firestore v1 REST APIs. Why: FlutterFire has no Linux plugin and Windows is development-only, and `google_sign_in` has no Windows or Linux build (premises above), while Daniel wants iPhone, Android and desktop. The same code runs on every Flutter platform, in `dart test` against the emulators, and in the browser (proven compiled to JS), adds no JavaScript SDK, and keeps the sync seam swappable. Lost: realtime listeners and Firestore's offline cache; Nouri is local-first, so sync pulls on open, on focus, after a write and on a slow timer, well inside Spark's quotas. Google sign-in uses Google Identity Services on the web only for now.
- **Conflict rules as built.** The unit is one record (`users/{uid}/records/{key}`). Each device keeps the last synced copy (the base) and pushes with an `updateTime` precondition; on a conflict it pulls, merges three ways (base, local, remote) and retries. Maps merge key by key; a key changed on both sides takes the local side, the device whose write reaches the server last (order by server arrival via `REQUEST_TIME`, never device clocks); lists of objects with ids merge by id; lists both sides only added to keep every addition; named sets (shop ticks, profile conditions, medicines, limits, goals) merge as sets and water as a counter; one-day records (`today`, `chat`) take the later day whole; a newer record format is never overwritten. Health fields are stripped from pushes without health consent and marked, so a device never reads their absence as a deletion. The rules enforce sync and health consent on every record write.
- **Deletion as built** (no Cloud Functions on Spark, so the client does it): the push Worker's copy first, best effort; then the account document is marked (`syncConsentAt: null`, `deleting: true`), so the rules refuse any late write from another device; then records, the household membership (the last member out deletes the whole household), invites, the account document and the Firebase Auth account after a fresh sign-in. A step that fails undoes the mark and switches sync back on. Other devices learn from their next token refresh or account check, remove what they had synced, and sign out. "Delete all my data" while syncing writes tombstones, so every device wipes the record.

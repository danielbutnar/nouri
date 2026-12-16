# 0009. Storage, privacy, accounts and sync

- **Status:** Accepted (2026-12-15): local-first, with Firebase for accounts and sync
- **Depends on:** 0001 (Flutter), 0003 (safety boundary)

## What we are deciding
Where personal data lives, how people sign in, and how data syncs between devices. Daniel wants a "real application": sign in with Google, Apple ID or email, like any other app, on a free server.

## What matters (criteria)
1. Free, with **no risk of surprise bills**.
2. Real accounts: Google, Apple, email.
3. Health data is private: EU region, minimal data on the server, GDPR.
4. Works offline; the phone is never blocked by the server.
5. Little upkeep, so time goes into Nouri itself.
6. No lock-in: the server can be swapped later.

## Options
### A. Local only (SQLite on each device)
Private and simple, but no accounts and no sync. Fails criterion 2.
### B. Supabase (Postgres + auth)
Relational database with the same logins. Rejected for now: Daniel's free daily limit is already used up by another app, and the free plan allows only two active projects.
### C. Firebase (Auth + Cloud Firestore), Spark (free) plan
The best Flutter support (FlutterFire). Google and email sign-in built in, Apple sign-in available. The free plan has no billing account attached, so it **cannot** charge. It doesn't pause, and data can be kept in an EU region. Downside: Firestore isn't relational. That matters little here, because the knowledge, food and recipe data ship inside the app (0004, 0006), and the server only holds each person's profile and logs.
### D. Self-hosted PocketBase on a free VPS (e.g. Oracle Cloud, Frankfurt)
Full control and relational. But Oracle needs a card to verify, free servers can be reclaimed when idle, and we would run and patch the server ourselves (largely automatable, but not entirely).

## Decision
**C, kept local-first.** Chosen by Daniel on 2026-12-15, on Claude's recommendation.
- The app stores everything in a local database on the device and works fully offline.
- Firebase Auth handles sign-in: **Google and email from day one; Sign in with Apple once there is a paid Apple developer account** (Apple requires one for that capability).
- Cloud Firestore in an **EU location** syncs each user's own data. Security rules let each user read and write only their own documents.
- Sync sits behind one interface in the code (a "sync repository"), so it can move to Supabase or PocketBase later without rewriting the app.
- The Firebase project stays on the **Spark plan with no billing account**, so it cannot incur charges.

## Consequences
- Daniel must create the Firebase project, in his Google account and in an EU location (Claude will give the steps). Sign-in setup for Android and iOS needs the app IDs and signing keys.
- Health data sits on Google's servers in the EU. That needs a privacy notice and a consent step (GDPR Art. 9), plus account deletion that removes the server data. End-to-end encryption was considered and **not chosen** (0003 part 6): the server can read data so that server-side processing is possible; data is encrypted in transit and at rest.
- Spark plan limits (Firestore daily reads/writes, Auth) are generous for a personal app. Sync is batched so normal use stays far below them.
- Conflicts between devices: last write wins per record, with timestamps. Logs are append-mostly, which keeps conflicts rare.
- To check before building: the current Spark plan limits and the Firestore locations offered, from Firebase's official pages.

## Firestore location (2026-12-16)
Daniel had no preference among the EU options and let Claude choose. **Choice: `europe-central2` (Warsaw).** It is the closest EU region to Romania (lowest delay) and inside the EU. London and Zurich are outside the EU. The location can never be changed after the database is created. Before creating it, check that the free plan (Spark) allows this region. If it doesn't, use `eur3` (Belgium/Netherlands, multi-region).

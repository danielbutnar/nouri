# Decision audit: 0009 (Storage, accounts, sync: local-first + Firebase) and 0003 part 6 (Privacy)

Audit date: 2026-12-16. Auditor: Claude (adversarial pass). Scope: every premise in `docs/decisions/0009-storage-sync.md` and in `docs/decisions/0003-safety-boundary.md` Part 6. Each was checked against `research/` and, where research was missing, against primary pages opened today.

Status key: **VERIFIED** (primary source opened today, or in research marked [V]); **SECONDARY** (search snippet, third-party page, or a research file that is itself secondary); **UNRESEARCHED** (asserted in the decision, never investigated in `research/`); **CONTRADICTED** (a primary source says otherwise).

How pages were read: Firebase docs and terms were fetched with `curl -sL https://firebase.google.com/<path>.md.txt` (the official Markdown form; Firebase pages show "Last updated 2026-12-14 UTC" per research/verification/p-gemini-terms.md). Google Cloud terms came from `cloud.google.com/terms/...` (HTML converted to text). Versions came from the pub.dev API.

**Blocked hosts** (claims about them stay SECONDARY): docs.cloud.google.com, supabase.com, appwrite.io, pocketbase.io, turso.tech, instantdb.com. Allow them and re-check before acting on any of those alternatives.

**Headline finding.** Same failure mode as 0008. No file in `research/` investigates storage, sync, accounts or Firebase's database and auth terms. `grep -ri "firestore|spark|supabase|pocketbase"` over `research/` (outside this folder) finds Firebase only as a host for the *language model*, in `research/engine-hosting/` and `verification/p-ai-hosting.md`. The only privacy research is area 09 §3 (GDPR Art. 9 consent, local-first, "keep on device unless the user opts into sync", R16), which is SECONDARY (v6: EUR-Lex not opened). 0009 itself says "To check before building: the current Spark plan limits and the Firestore locations offered". That check was never done until now.

The main choice survives the check. Firebase on Spark really cannot bill, does not pause, and has an EU Firestore location. The free alternatives Daniel didn't weigh mostly **pause after 7 days of inactivity**. But five facts in or under the record are wrong or missing, and each changes what gets built:
1. **Firebase Authentication runs only in the US.** "Data kept in an EU region" is true for Firestore only.
2. **Email-link sign-in is capped at 5 emails a day on Spark**, and phone/SMS sign-in is Blaze-only.
3. **Spark has no Firestore backups or PITR, and no Cloud Storage at all** (since Oct 2024 / Feb 2026). The server is not a backup in the sense other decisions assume, and photos cannot sync.
4. **On Spark there is no server-side compute at all.** 0003 part 6's reason for "server can read" ("so that heavier processing can run on the server") has nothing to run on.
5. **Firebase AI Logic's Gemini Developer API has no location choice ("always global").** That conflicts with 0003 part 6's "any server-side model use must also be EU-compliant", read as EU processing.

---

## 0009. Storage, privacy, accounts and sync

### Premises

| # | Premise (as written or implied in 0009) | Source in repo | Status after this audit |
|---|---|---|---|
| P1 | Spark "has no billing account attached, so it **cannot** charge" | none (engine-hosting/README notes spend caps are not hard caps, which is about Blaze) | **VERIFIED.** firebase.google.com/docs/projects/billing/firebase-pricing-plans: Spark needs "No payment information"; "If you exceed the no-cost quota limit ... *your project's usage of that specific product will be shut off*". Caveat on the same page: "linking a Cloud Billing account to your project will auto-upgrade your project to the Blaze pricing plan". So a later click (e.g. enabling Storage, AI Logic paid tier, App Hosting) silently ends the guarantee. |
| P2 | Spark "doesn't pause" | none | **VERIFIED by absence / SECONDARY.** No inactivity-pause or deletion policy for Spark appears on the pricing-plans or pricing pages. A search found none either. The real exception: from **3 Feb 2026** Spark projects lost access to default `*.appspot.com` Storage buckets (firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024). This is the decisive advantage over Supabase and Appwrite free tiers, which *do* pause (see Investigations 8). |
| P3 | "Data can be kept in an EU region" | none | **VERIFIED for Firestore, CONTRADICTED for the account system.** Firestore offers `eur3` (Belgium + Netherlands read-write, Finland witness) and EU regions incl. `europe-west3` Frankfurt, `europe-central2` Warsaw, `europe-west10` Berlin (firebase.google.com/docs/firestore/locations). But firebase.google.com/support/privacy: "**The Firebase Authentication service is run only from US data centers. As a result, Firebase Authentication processes data exclusively in the United States.**" Auth holds "Passwords - Email addresses - Phone numbers - User agents - IP addresses". Also "Customer Data may be stored transiently or cached in any country" (Firebase Service Specific Terms §2.1). |
| P4 | Choosing an EU location is free on Spark | none | **VERIFIED.** The free quota attaches to the first database "regardless of its ID", with no location restriction: "The first database you create (regardless of its ID) qualifies for the free quota" (docs/firestore/pricing). Location only changes *paid* rates ("Pricing by location"). The location is permanent: "once you provision a database instance, you cannot change its location setting". Non-EU traps in the European list: `europe-west2` London, `europe-west6` Zürich. Only **one** free database per project; extra databases need Blaze. |
| P5 | Spark limits "are generous for a personal app" | none | **VERIFIED.** Firestore free quota: "Stored data 1 GiB; Document reads 50,000 per day; Document writes 20,000 per day; Document deletes 20,000 per day; Outbound data transfer 10 GiB per month"; "Quotas are applied daily and reset around midnight Pacific time" (docs/firestore/quotas). Auth on Spark: "Tier 1 Daily Active Users 3000 per day" (docs/auth/limits). Generous for 1–50 users. |
| P6 | Google and email sign-in "built in" from day one | none | **VERIFIED with a trap.** Social sign-in and email/password are no-cost (pricing-plans: "Authentication (most options)"). But docs/auth/limits, Spark column: "**Email link sign-in emails: 5 emails/day**" ("Please add a billing instrument to go beyond 5 email link sign-in emails"); "Password reset emails 150/day"; "Address verification emails 1000/day". So "email" must mean **email + password**, not passwordless magic links. |
| P7 | Phone sign-in (implicit: "like any other app") | none | **VERIFIED as unavailable on Spark.** docs/auth/limits: "Verification code SMS messages: Pay as you go (Blaze) plan only". 0009 doesn't promise phone sign-in, so no conflict. Record it. |
| P8 | Sign in with Apple needs a paid Apple developer account | none | **VERIFIED.** firebase.google.com/docs/auth/web/apple: "Sign In with Apple can only be configured by members of the Apple Developer Program". This holds for web and Android too (Services ID). |
| P9 | MFA (not in 0009, but expected for health data) | none | **VERIFIED as restricted.** docs/auth/flutter/multi-factor: "If you've upgraded to Firebase Authentication with Identity Platform, you can add SMS multi-factor authentication"; SMS sends need Blaze (P7). "Windows platform does not support multi-factor authentication." So **no practical MFA on Spark**. A gap for an Art. 9 data store; acceptable for the private build. |
| P10 | "Best Flutter support (FlutterFire)" across Nouri's platforms | none | **VERIFIED, with gaps.** pub.dev (2026-12-16): `cloud_firestore` 7.3.0, `firebase_auth` 7.2.0, `firebase_app_check` 0.5.3 support android, ios, windows, macos, web. **No Linux.** `google_sign_in` 7.2.0 (published 2025-09-17): android, ios, macos, web. **No Windows or Linux.** Already flagged in platform-verification.md (0001 conflict). |
| P11 | Local-first works on every target, including the iPhone web app (0010) | none | **SECONDARY, risk.** `drift` 2.36.0 and `sqlite3` 3.9.3 support web (pub.dev tags). Safari storage eviction for home-screen apps: **corrected 2026-12-16 (webkit.org, primary).** Home-screen apps "have their own counter of days of use" and WebKit does "not expect the first-party in such a web application to have its website data deleted" by the 7-day rule (blog 10218); they keep the same quota as Safari, and eviction under quota excess or storage pressure still applies unless `navigator.storage.persist()` is granted, which WebKit grants "based on heuristics like whether the website is opened as a Home Screen Web App" (blog 14403). See platform-verification.md V4. Firestore's own web cache is off by default: "For the web, offline persistence is disabled by default" and "supported only by the Chrome, Safari, and Firefox web browsers" (docs/firestore/manage-data/enable-offline). |
| P12 | The server is a backup (implied by "synced to a server for backup", 0003 p6; and platform-verification.md: "Firestore sync makes the server the backup") | none | **CONTRADICTED in part.** docs/firestore/quotas: features with **no free usage**: "TTL deletes, PITR data, **Backup data, Restore operations**, Clone operations ... You must enable billing". Firestore holds a *synced replica*. A sync bug or a mistaken "delete all" propagates with no point-in-time restore on Spark. |
| P13 | Files (photos) can sync later via Firebase | none | **CONTRADICTED.** "Cloud Storage for Firebase (even default buckets) now requires projects to be on the pay-as-you-go Blaze pricing plan" (Storage FAQ). The Firestore document max is "1 MiB". Meal or lab-report photos cannot be synced on Spark. 0012 puts receipt photos out of v1, so this matters later. |
| P14 | Account deletion "removes the server data" | none | **UNRESEARCHED → partly checked.** On Spark there are no Cloud Functions, so the "Delete User Data" extension and `onDelete` triggers are unavailable (Functions/Extensions need Blaze, pricing-plans). Deletion must be **client-driven**: delete Firestore docs, then `user.delete()` (needs a recent login). Auth data after deletion: "removed from live and backup systems within 180 days" (support/privacy). The privacy notice must state this. |
| P15 | Google acts as processor "under the Firebase data processing terms" (0003 p6) | none | **CONTRADICTED (wrong document).** firebase.google.com/terms (modified **4 Dec 2026**): Cloud Firestore, Firebase Authentication and App Check are under the **Google Cloud Platform Terms of Service** (which incorporate the Cloud Data Processing Addendum, last modified 15 Dec 2026). The Firebase Data Processing and Security Terms cover Hosting, Realtime Database, FCM, Remote Config etc. Both DPAs define Customer Personal Data as "including any special categories of personal data", so Google is a processor for health data in either case. The record should cite the right document. |
| P16 | Firebase terms fit a private student project | none | **UNRESEARCHED → checked, minor.** Accepting the Firebase Terms requires: "I agree that my use of any Firebase service is for purposes related to my trade, business, craft, or profession" (firebase.google.com/terms). The GCP ToS bars "High Risk Activities" ("use or failure of the Services would reasonably be expected to lead to death, personal injury"). Nouri's red flags run on-device (0003 p2, 0005), so Firestore is not safety-critical. Keep it that way. |
| P17 | Supabase rejected because "Daniel's free daily limit is already used up by another app" and "only two active projects" | none | **"Daily limit": CONTRADICTED / SECONDARY.** No source describes a Supabase daily limit. The free plan is **2 active projects**, 500 MB database, 50k MAU, and **projects pause after 7 days of inactivity** (third-party 2026 summaries; supabase.com blocked). The "two projects" part is right, and the inactivity pause is a stronger reason that the record omits. |
| P18 | PocketBase on Oracle: card needed, idle reclaim, self-patching | engine-hosting/01-servers.md (Oracle FAQ opened by checker 2026-12-15) | **VERIFIED (card)**: "We use your ... credit/debit card information for account setup and identity verification." Idle reclaim: SECONDARY (01-servers.md). |
| P19 | Sync behind one "sync repository" interface makes Supabase/PocketBase a later swap | none | Sound by construction. The supporting packages exist on all six platforms: `supabase_flutter` 2.18.5, `pocketbase` 0.26.0, `appwrite` 29.0.0, `powersync` 2.6.5 (pub.dev). **But Auth is not behind the interface**: swapping Firebase Auth means every user re-registers. Record this. |
| P20 | Last-write-wins per record, with timestamps | none | **UNRESEARCHED.** Workable for append-mostly logs. Needs (a) tombstones for deletes, or a delete on one device resurrects from another; (b) server timestamps or hybrid logical clocks, not device clocks. Device clocks drift and can be set by hand. |
| P21 | Firestore "isn't relational; matters little" | none | Sound. Knowledge, food and recipes ship in the app (0004, 0006, 0008). Per-user data fits `users/{uid}/...` subcollections. |
| P22 | App Check (not in 0009; needed by 0005 AI Logic and advisable for Firestore) works free on web | engine-hosting (AI Logic only) | **VERIFIED.** docs/app-check: "reCAPTCHA Enterprise is no-cost for 10,000 assessments each month, and has a cost beyond that"; "Play Integrity has a daily quota of 10,000 calls". On Spark only four reCAPTCHA score levels are available ("only the following four score levels are available: 0.1, 0.3, 0.7, and 0.9"). A Spark project cannot be charged, so overage means failure, not a bill. A 1-hour+ token TTL keeps a personal app far below 10k/month. |

### Investigations

1. **Auth location (P3).** Verbatim from firebase.google.com/support/privacy, section "Data storage and processing locations": "US-only services: The Firebase Authentication service is run only from US data centers." The transfer is lawful: Google LLC is certified under the EU–US Data Privacy Framework, per the same page: "we comply with the EU-U.S. and Swiss-U.S. Data Privacy Frameworks". But the record and privacy notice must not say "all data stays in the EU". Mitigation: the Auth record holds only email, a hashed password, IP and user agent, no health data. Never put health facts in `displayName`, custom claims or email-template text.

2. **Email sign-in mode (P6).** Spark sends 5 email-link sign-in emails a day, which is enough for Daniel alone and useless for a household. Use email + password, with verification email (1000/day) and password reset (150/day). Firebase's own sender domain is used unless a custom domain is set; deliverability to Romanian providers is untested.

3. **Backups (P12).** There is no Firestore backup on Spark. Firestore's managed export (`gcloud firestore export`) needs a Cloud Storage bucket, which needs Blaze (P13). Available options: (a) the app's own "export all my data" (0003 p6) doubles as a backup and can be scheduled to a file the user keeps; (b) Daniel runs a periodic client-side dump with the Admin SDK from his laptop (allowed; it consumes read quota); (c) soft-delete with tombstones, so a bad sync can be reversed for N days.

4. **Server-side processing on Spark (conflict with 0005 and 0003 p6).** Spark offers no Cloud Functions ("Access to Cloud Functions" is listed only under Blaze, pricing-plans), no Cloud Run ("Paid Google Cloud products ... (like Pub/Sub, Cloud Run ...) are not available for projects on the Spark pricing plan") and no App Hosting (Blaze, p-ai-hosting F13). So nothing *in this project* can read the data server-side. Any "server-side model over a person's logs" would have to be an external server (e.g. the Cloudflare Worker in engine-hosting/README) holding an Admin service-account key, which reads all users' health data. That is a bigger exposure than client-side calls, and it is not designed anywhere.

5. **Firebase AI Logic location (0005 conflict).** firebase.google.com/docs/projects/locations, table row "Firebase AI Logic": "For Gemini Developer API: **No location selection possible; always global.** For Agent Platform Gemini API (formerly Vertex AI): ... default region is `us-central1`." The Spark-compatible route (Developer API) cannot be EU-pinned. The EU-pinnable route (Agent Platform) "Always requires the pay-as-you-go Blaze pricing plan" (p-ai-hosting F2). So 0005's "for now" path (Firebase AI Logic + Gemini free tier on Spark) cannot meet 0003 part 6's "server-side model use must also be EU-compliant", if that means EU processing. Under GDPR, EU processing is not legally required: transfers under DPF/SCCs are lawful. But the record states EU hosting as a design criterion (0009 criterion 3). On top of this, the Gemini terms forbid use "to provide medical advice" and require Paid Services for EEA end users (p-gemini-terms.md). *Private-first:* none of this blocks Daniel's own use. All of it must go on the "before publishing" list.

6. **Flutter web sign-in on the iPhone (0010 conflict).** Firebase's redirect guidance says: "Starting June 24 2024, implementing one of the options will be required for redirect sign-in to work on Google Chrome M115+. This is already required on Firefox 109+ and Safari 16.1+" (docs/auth/web/redirect-best-practices). Option 1 is "If you host your app with Firebase Hosting on a custom domain or a subdomain of `web.app`" → set `authDomain` to that domain. For iOS **standalone (home-screen)** web apps, reports go back years: Google OAuth opens in Safari or hangs (firebase-js-sdk issue #77; Apple forums thread 649699). A 2024 vendor note claims it now works. SECONDARY (webkit.org opened 2026-12-16 has no post on standalone OAuth, keyboard or camera behaviour). Firebase Hosting is available on Spark (pricing page: Hosting "Storage 10 GB"). **So: host the web build on Firebase Hosting (`*.web.app`), set `authDomain` to it, and test Google sign-in from the home-screen app in the 0001/0010 spike.** Email + password avoids the OAuth hop entirely and is the fallback.

7. **Starter Tier trap (new in 2026).** firebase.google.com/terms (4 Dec 2026) lists "Cloud Firestore (as part of the Google Cloud Starter Tier offering)" and "Firebase Authentication (as part of the Google Cloud Starter Tier offering)" under separate **Starter Tier Additional Terms** (cloud.google.com/terms/starter-tier-additional-terms-of-service, last modified 11 May 2026). Those terms say: "Google may, by giving you thirty (30) days' notice (a) discontinue Starter Tier"; use "is for trade, business, craft or professional purposes only"; "You must be 18 years of age or older". Per a search summary of docs.cloud.google.com/docs/starter-tier (blocked): "You can't change the region of any resources". The Firebase AI Studio integration page: "If you're building a web app, then the Google AI Studio agent will try to provision a Starter Tier project". **So create the project in the Firebase console, never through Google AI Studio's app builder.** Otherwise the region and the terms differ.

8. **Alternatives Daniel didn't weigh (free tiers, Dec 2026).** All SECONDARY (vendor hosts blocked):
   - **Supabase free:** 2 active projects, 500 MB DB, 50k MAU, 5 GB egress, **pauses after 7 days inactive**. Region selectable (EU). PowerSync or a hand-rolled sync over drift would be needed for offline.
   - **Appwrite Cloud free:** 2 projects, 75k MAU, 2 GB storage, "Free projects are paused after 1 week of inactivity", and "user traffic does not prevent pausing" (agentdeals.dev). After 90 days paused the project is at risk (changelog 2026-06-29).
   - **PocketBase:** PocketHost is ~$5/month (7-day trial); "PocketBase Cloud" free tier of 50 MB (dev.to, unverified). Self-host on Oracle needs a card (P18).
   - **PowerSync** (`powersync` 2.6.5; all six platforms incl. Linux and web): a free "Starter" plan with soft limits (powersync.com/pricing, via search). It needs a Postgres/Mongo backend, so it is Supabase + PowerSync: two free tiers, one of which pauses.
   - **Turso:** offline sync in **public beta**, "not yet recommended for production"; no official Flutter SDK found.
   - **InstantDB:** only community Flutter packages (`flutter_instantdb`, `instantdb_flutter`); free-tier limits not found.
   - **Not considered at all: the user's own cloud drive as the sync target** (e.g. Google Drive `appDataFolder` with an encrypted SQLite/JSON snapshot). It costs €0, has no server to run, and data sits in the *user's* account, not under Daniel as controller. Natural E2EE. Cons: coarse snapshot sync, no multi-device merge without extra work, and no Apple path. UNRESEARCHED here (Drive API terms not opened). Worth one line as a fallback.
   - **Net:** no free alternative beats Firebase on "cannot bill + doesn't pause + EU database + maintained Flutter SDK". The 7-day pause on Supabase and Appwrite is decisive for a personal app that may sit unused for a week. **Firebase remains the best fit.** The rejection reasons in the record should be corrected (P17).

9. **Quota sanity check (P5).** Daniel alone: ~30–100 log writes/day, plus a few hundred reads on device start. That is <1% of 20k writes/50k reads. Risk: a sync loop bug (listener re-writing on each snapshot) can burn 20k writes in minutes. Then "your project's usage of that specific product will be shut off" until the reset. Local-first keeps the app working. Add a client-side write budget/circuit breaker.

### Missed options
- Google Drive `appDataFolder` encrypted-snapshot sync (above): privacy-superior and €0, but weaker sync.
- Supabase + PowerSync as the documented "swap target", with the 7-day pause named as its blocker.
- A **no-account local-only mode** as the default (Option A as a *mode*, not an option). Area 09 R16 says "keep on device unless the user opts into sync". 0003 p6 asks for separate consent switches. 0009 makes sync the default architecture without saying sync itself is opt-in.

### Conflicts
- **0009 vs 0005:** the "for now" model path (Firebase AI Logic, Gemini Developer API) is "always global" and runs under Gemini Unpaid terms. 0009 criterion 3 (EU region) and 0003 p6 (EU-compliant model use) are not met by it. On Spark there is no server compute for the "later" path either; that needs a separate server (Cloudflare) outside Firebase.
- **0009 vs 0001/0010:** no Firebase on Linux, and `google_sign_in` has no Windows/Linux. On the iPhone web app, Google sign-in needs the Firebase Hosting `authDomain` setup and a standalone-mode test.
- **0009 vs 0003 p6:** "Synced to a server for backup" overstates it (no backups or restore on Spark). "Firebase data processing terms" is the wrong document (P15). "Hosted in the EU" is false for Auth (P3).
- **0009 vs research area 09 R16:** sync should be an explicit opt-in consent switch.

### Verdict: **SOUND WITH FIXES**
Firebase Spark is still the best free option for the stated criteria. It is the only one checked that cannot bill, never pauses, gives an EU database and has maintained Flutter plugins. The record's facts need correcting, and several build rules follow from them.

Exact fixes:
1. Option C text: replace "data can be kept in an EU region" with "**Firestore** data at rest can be kept in an EU location; **Firebase Authentication runs only in US data centres** (email, password hash, IP, user agent), transferred under the EU–US Data Privacy Framework (firebase.google.com/support/privacy)."
2. Decision: name the location. Either "`eur3` (Belgium/Netherlands, witness Finland)" or "`europe-west3` (Frankfurt)" / "`europe-central2` (Warsaw, closest to Romania)". Add: "permanent; never `europe-west2` (London) or `europe-west6` (Zürich); one free database per project; create the project in the Firebase console, not via Google AI Studio (Starter Tier)."
3. Decision: "Email sign-in = **email + password** with verification. Email-link (passwordless) is capped at 5/day on Spark; phone/SMS and MFA need Blaze or Identity Platform." List MFA as a "before publishing" item.
4. Consequences: "Spark has **no Firestore backup/PITR and no Cloud Storage**. Backup = the app's export file plus soft-delete tombstones. Photos cannot sync on Spark."
5. Consequences: "Account deletion is client-driven (no Cloud Functions on Spark): delete `users/{uid}` data, then the Auth user (recent login). Google removes Auth data from backups within 180 days."
6. Sync design: tombstones for deletes; server timestamps (`FieldValue.serverTimestamp()`) or HLC, not device clocks; a per-day client write budget to stop a loop from exhausting the 20k-writes quota.
7. Sync is an **opt-in consent switch**. The app is fully usable signed-out and local-only (area 09 R16; 0003 p6).
8. Web: host on Firebase Hosting `*.web.app`, set `authDomain` accordingly, and add "Google sign-in from the iPhone home-screen app" and "email+password fallback" to the 0001/0010 spike.
9. Options B and D: replace "free daily limit is already used up" with "free plan allows 2 active projects (both in use) and pauses projects after 7 days of inactivity". Add the Appwrite pause and Drive-appdata as considered and rejected.
10. Add: "Never link a billing account (it auto-upgrades to Blaze). Never enable Cloud Storage, AI Logic paid tier or App Hosting in this project without a new decision." Also record the Firebase/Starter-Tier terms' "trade, business, craft or profession" and 18+ conditions.
11. Note that Auth is *not* behind the sync-repository interface: changing providers later means re-registering users (or a migration with password-hash export, which Firebase supports via the Admin/CLI `auth:export`; not verified here).

---

## 0003 Part 6. Privacy

### Premises

| # | Premise | Source in repo | Status after this audit |
|---|---|---|---|
| Q1 | Health data is a GDPR special category; explicit consent under Art. 9(2)(a) | areas/09 [61]; verification/v6 C1 | **SECONDARY** (v6: wording confirmed from snippets; EUR-Lex not opened). Not re-opened here. The legal point is uncontroversial. |
| Q2 | Separate consent switches per data kind | areas/09 R21, §3 | SECONDARY (design recommendation, not a legal requirement). Sound. |
| Q3 | Synced to a server for backup, hosted in the EU | none | **Partly CONTRADICTED**: no backups on Spark (P12); Auth in the US (P3). |
| Q4 | Server can read the data so that heavier processing (LLM over logs) can run on the server | none | **UNRESEARCHED; premise currently void.** Spark has no server compute (Investigation 4). The 0005 "now" path calls the model from the client, which needs no server read access. Server-side reading would require an external server holding an Admin key over all users' data. No such design exists. |
| Q5 | Encrypted in transit (TLS) and at rest (Firestore default) | none | **VERIFIED in substance.** The Cloud DPA security annex covers encryption. Firestore CMEK is allow-listed only ("Maximum number of ... CMEK databases per project: 0 ... behind an allowlist", docs/firestore/quotas). So Google-managed keys only: Google, as processor, can technically decrypt. |
| Q6 | Each user reaches only their own data (security rules) | none | Sound. Standard `request.auth.uid == userId` rules. Must ship with rules unit tests in CI (Firestore emulator), since rules are the *only* access control on Spark. Daniel as project owner can read every user's data in the console; the privacy notice should say so. |
| Q7 | One-tap deletion on device and server; export | none | Feasible client-side (P14). The 180-day Auth backup retention must be disclosed. |
| Q8 | Google is a processor under the "Firebase data processing terms" | none | **CONTRADICTED (document):** Firestore/Auth/App Check fall under the GCP ToS + Cloud Data Processing Addendum (P15). Processor role VERIFIED: "Google generally operates as a 'data processor'" (support/privacy). |
| Q9 | Any server-side model use must also be EU-compliant (decided in 0005) | engine-hosting, p-gemini-terms | **Conflict open:** the Gemini Developer API via AI Logic is "always global" (Investigation 5). EEA end users need Paid Services. "No medical advice" clause (p-gemini-terms). |
| Q10 | (implicit) GDPR applies to the private build | areas/09 line 214 ("household exemption ... my interpretation; not confirmed") | **UNRESEARCHED.** If Daniel is the only user, the Art. 2(2)(c) household exemption likely covers his own data. Consent screens are then for readiness, not legal necessity. Under private-first this is fine. Record "GDPR obligations bind from the first user other than Daniel (incl. family)". |

### Investigations
- **E2EE trade-off re-examined.** The stated benefit of readable server data (server-side processing) does not exist on Spark. The cost does: Google (processor) and the project owner can read all health data, with no MFA available on Spark (P9). A middle path not considered: **field-level client-side encryption** for the most sensitive categories (conditions, medicines, test results), with the key in the platform keystore and a recovery phrase. Logs and weights stay readable. That keeps server-side options open for low-sensitivity data. UNRESEARCHED for Flutter web (WebCrypto via `package:cryptography` is plausible, not checked). Not required for the private build. Must be re-decided before publication.
- **Starter Tier, Firebase and Gemini terms all require 18+.** Gemini: "users must be 18+" (p-gemini-terms). Starter Tier: "You must be 18 years of age or older". These bind the *developer*, not end users, except Gemini's end-user conditions. 0002 sets minimum age 16. If the Gemini route stays, 16–17-year-olds must be excluded from model features (pre-publication item; cross-ref the knowledge-engine audit).

### Missed options
- Field-level encryption for top-sensitivity categories (above).
- Local-only default with sync opt-in (see 0009 fix 7).

### Conflicts
- With 0005: EU-only model processing is not achievable on the Spark/AI Logic path; the Gemini "medical advice" and 18+ clauses apply.
- With 0002 (minimum age 16) vs Gemini 18+.
- Internal: "backup" and "EU hosting" claims vs Spark reality (Q3).

### Verdict: **SOUND WITH FIXES**
Consent, minimisation, export and deletion are correct and buildable on Spark. The factual claims around them need correcting, and the reason given for "server can read" has to be restated honestly.

Exact fixes:
1. Replace "hosted in the EU" with "database hosted in the EU (Firestore `<location>`); sign-in data (Firebase Auth) processed in the US under the EU–US Data Privacy Framework".
2. Replace "for backup" with "for sync between devices. Spark has no server-side backups; the export file is the backup".
3. Replace the rationale "so that heavier processing can run on the server" with "to keep server-side processing possible later. On Spark nothing runs server-side today; any future server reading user data needs its own decision (Admin-key exposure, EU location, consent)". Add "field-level encryption of conditions/medicines/results: revisit before publication".
4. Replace "Firebase data processing terms" with "Google Cloud Platform Terms + Cloud Data Processing Addendum (Firestore, Auth, App Check); Firebase Data Processing and Security Terms (Hosting, FCM)".
5. Add: "Sync is itself a consent switch" and "privacy notice states Auth deletion completes within 180 days and that the project owner can technically read synced data".
6. Add to "before publishing": MFA (needs Identity Platform/Blaze), DPIA (Art. 35), EU-processing model provider, Gemini age and medical-advice terms vs 0002's minimum age of 16, household exemption ends with the first other user.
7. Add: Firestore security rules ship with emulator unit tests in CI (0010).

---

## Sources (opened 2026-12-16 unless marked)
- https://firebase.google.com/docs/firestore/quotas (free quota table; "exactly one free database"; backups/PITR not free; CMEK allow-list)
- https://firebase.google.com/docs/firestore/pricing ("first database you create (regardless of its ID) qualifies for the free quota")
- https://firebase.google.com/docs/firestore/locations (eur3 composition; EU regions; "cannot change its location setting")
- https://firebase.google.com/docs/projects/locations (Firebase AI Logic "always global")
- https://firebase.google.com/docs/auth/limits (Spark: email-link 5/day, reset 150/day, SMS Blaze only, 3000 DAU)
- https://firebase.google.com/docs/auth/flutter/multi-factor (MFA needs Identity Platform; no Windows)
- https://firebase.google.com/docs/auth/web/apple ("only be configured by members of the Apple Developer Program")
- https://firebase.google.com/docs/auth/web/redirect-best-practices (Safari 16.1+/Chrome M115+ options; Firebase Hosting authDomain)
- https://firebase.google.com/docs/firestore/manage-data/enable-offline (web persistence off by default; Chrome/Safari/Firefox only)
- https://firebase.google.com/docs/app-check, /docs/app-check/web/recaptcha-enterprise-provider (10,000 free assessments/month; Spark score levels)
- https://firebase.google.com/docs/projects/billing/firebase-pricing-plans (Spark shut-off on exceed; billing link auto-upgrades; no Cloud Run on Spark)
- https://firebase.google.com/pricing (Auth, Firestore, Hosting rows)
- https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024 (Storage requires Blaze)
- https://firebase.google.com/support/privacy (Auth US-only; processor role; retention 180 days; DPF)
- https://firebase.google.com/terms (modified 4 Dec 2026; which terms cover Firestore/Auth; Starter Tier; business-purpose clause)
- https://firebase.google.com/terms/service-terms (§2.1 Data Location; §4.4–4.5)
- https://firebase.google.com/terms/data-processing-terms (modified 21 Aug 2024; special categories in scope)
- https://cloud.google.com/terms/data-processing-addendum (modified 15 Dec 2026; special categories in scope)
- https://cloud.google.com/terms (modified 4 Dec 2026; High Risk Activities)
- https://cloud.google.com/terms/starter-tier-additional-terms-of-service (modified 11 May 2026)
- https://firebase.google.com/docs/ai-assistance/ai-studio-integration (AI Studio provisions Starter Tier projects; location permanent)
- pub.dev API (2026-12-16): cloud_firestore 7.3.0, firebase_auth 7.2.0, firebase_app_check 0.5.3, google_sign_in 7.2.0, sign_in_with_apple 8.2.0, drift 2.36.0, sqlite3 3.9.3, powersync 2.6.5, supabase_flutter 2.18.5, pocketbase 0.26.0, appwrite 29.0.0
- SECONDARY (search only, hosts blocked): Supabase free tier (dev.to 2026, automationatlas.io, ssdnodes.com, checked 10 Sep 2026); Appwrite free plan and pausing (appwrite.io/pricing via search, changelog 2026-02-20 and 2026-06-29, agentdeals.dev); PowerSync pricing (powersync.com/pricing via search, toolradar.com); Turso offline sync beta (expo.dev blog); InstantDB Flutter packages (pub.dev docs); docs.cloud.google.com/docs/starter-tier (search summary); iOS standalone OAuth issues (github.com/firebase/firebase-js-sdk/issues/77, developer.apple.com/forums/thread/649699, progressier help article)
- Repo: research/engine-hosting/README.md, 01-servers.md (Oracle FAQ), research/verification/p-ai-hosting.md (F2, F13), p-gemini-terms.md (1a–1c, 18+, medical advice), research/areas/09-behaviour-safety-regulation.md §3 and R16, research/decision-audit/platform-verification.md (V4, Firebase platform tags)

## Primary check (2026-12-16)

Scope: WebKit storage and standalone-mode claims only (webkit-github pass). Read normally with curl.

- **7-day cap and home-screen carve-out** (https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/, 2020-03-24): Safari deletes "all of a website's script-writable storage after seven days of Safari use without user interaction on the site" (IndexedDB, LocalStorage, Media keys, SessionStorage, Service Worker registrations and cache). "Web applications added to the home screen are not part of Safari and thus have their own counter of days of use ... We do not expect the first-party in such a web application to have its website data deleted." **P11 CORRECTED:** the carve-out is documented, not undocumented.
- **Quota, eviction, persistence** (https://webkit.org/blog/14403/updates-to-storage-policy/, 2023-08-10): standalone Home Screen web app "has the same origin quota and overall quota as when it is opened in a browser app"; eviction "when exceeding the overall quota, when the system is under storage pressure, or when the site has not been interacted with by the user for some time"; origins in persistent mode are excluded; `persist()` granted on heuristics including Home Screen use. **CONFIRMED.** Practical rule unchanged: call `persist()`, keep Firestore as backup, run the 8-day idle test.
- **Google sign-in / keyboard / camera in standalone mode:** no webkit.org source found (Safari 18.4, 26.2, 27.0 release notes list no such fix); bugs.webkit.org and the Firebase/GitHub issue reports are not opened. **Still SECONDARY.**

## Review (2026-12-16): webkit-github primary check

Independent re-check; webkit.org blog 10218, 14403, 16574, 17640 and 18325 re-opened with curl on 2026-12-16 (all HTTP 200, no crawling).
- All quotes in "Primary check (2026-12-16)" and row P11 match the pages word for word; dates (2020-03-24, 2023-08-10) are right. The P11 correction (carve-out documented by WebKit) is right. The release-note posts contain no Home Screen fix for sign-in, keyboard or camera.
- Fixed: the list of storage hit by the 7-day cap left out "Media keys" (blog 10218 lists Indexed DB, LocalStorage, Media keys, SessionStorage, Service Worker registrations and cache).
- Verdict: **CONFIRMED with one minor correction.** Google sign-in, keyboard and camera in standalone mode stay SECONDARY.

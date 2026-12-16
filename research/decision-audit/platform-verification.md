# Decision audit: 0001 (Platform: Flutter) and 0010 (Verification; iPhone via web)

Audit date: 2026-12-16. Auditor: Claude (adversarial pass). Scope: every premise in `docs/decisions/0001-platform.md` and `docs/decisions/0010-verification.md`, checked against `research/` and, where research was missing, against primary sources opened today.

Status key: **VERIFIED** (primary source opened today or in research with [V]/[OPENED]), **SECONDARY** (search snippet, third-party page, or forum), **UNRESEARCHED** (asserted in the decision, never investigated anywhere in `research/`), **CONTRADICTED** (a primary source says otherwise).

**Headline finding.** Neither decision has a single research file behind it. `grep` over `research/` finds no investigation of Flutter vs alternatives, Flutter web on iOS, Safari PWA storage or push, GitHub Actions terms, Apple free provisioning, or Health Connect, Garmin and Strava access. The only related material is `research/areas/02-sport-performance.md` line 315 ("Strava / Garmin / Polar APIs | ... Partner APIs, terms vary (not verified here)") and line 335 ("Unverified: ... terms for Strava/Garmin/Polar APIs"). Every premise below was UNRESEARCHED before this audit. That is the same failure mode as 0008.

Hosts blocked in this session, so those claims stay SECONDARY: docs.github.com, webkit.org, www.strava.com, developer.garmin.com, drift.simonbinder.eu. They should be allowed and re-checked before building on them. (Update 2026-12-16: Strava's API Agreement and API Policy are now opened and quoted, see "Primary check (2026-12-16)" at the end. Garmin is still unopened. Update 2026-12-16: webkit.org and docs.github.com now opened; see the second "Primary check (2026-12-16)" section at the end.)

---

## 0001. Platform and framework: Flutter

### Premises

| # | Premise (as written in 0001) | Source in repo | Status after this audit |
|---|---|---|---|
| P1 | Flutter: one codebase for iOS, Android, web **and desktop (macOS, Windows, Linux)**; Expo does not cover desktop (the deciding reason) | none | **VERIFIED for Flutter** (docs.flutter.dev, Flutter 3.50, updated 2026-11-30). **SECONDARY for Expo:** no first-party desktop target in SDK 55/56; `@expo/electron-adapter` unmaintained; "Expo Desktop" community bridge at 0.0.1, "not ready for production" (search, 2026). The deciding reason holds. |
| P2 | "Running on Daniel's iPhone needs a Mac with Xcode" | none | **CONTRADICTED.** 0010 itself later states that GitHub macOS runners can build and sign with a paid account and TestFlight installs it, with no Mac. A free Apple ID can also sideload from Windows (Sideloadly/AltStore), which 0010 mentions. The 0001 text is out of date. |
| P3 | Free Apple ID: app expires after 7 days; avoiding that costs $99/year | none | **VERIFIED.** Apple: "You can register up to 10 App IDs, which expire after 7 days. You can register up to 3 devices, which expire after 7 days. You can install up to 3 apps per device. Provisioning profiles ... will expire 7 days from..." (developer.apple.com/support/compare-memberships). "The Apple Developer Program is 99 USD per membership year" (developer.apple.com/programs/whats-included). |
| P4 | Expo Go runs the app on an iPhone for free, without a Mac (criterion 1) | none | **Not re-checked in depth** (not decisive now: Daniel chose Flutter). Still broadly true; Expo Go only ships Expo's own modules, and HealthKit isn't one of them. |
| P5 | "Strong performance, very consistent rendering" | none | **UNRESEARCHED for web.** True for native targets. On iOS web it is the weakest target: see 0010 investigations (canvas rendering, Wasm off on Safari by default, no isolates, keyboard bugs). |
| P6 | Pure Dart engine can be tested without screens | none | Sound by construction (Dart packages run under `dart test`). No issue. |
| P7 | Claude can install the Flutter SDK in the container (storage.googleapis.com, pub.dev allowed) | none | **VERIFIED in part:** pub.dev API was reachable from this session today (`curl https://pub.dev/api/packages/...`). The SDK download itself wasn't tested here. |
| P8 | iOS builds can be checked in macOS CI; "free minutes are limited for private repos" | none | **VERIFIED** for public repos (see 0010 P-CI). Private-repo numbers **VERIFIED 2026-12-16** (docs.github.com): GitHub Free includes **$12 USD/month of compute** (not a minute count); macOS standard runner $0.062/min vs Linux $0.006/min, so $12 ≈ 2,000 Linux min or ≈ 193 macOS min. |
| P9 | "Testing it in a cloud container is weaker than for web technology" | none | Plausible, unresearched. Flutter web plus Linux desktop builds allow screenshot tests in a container. Not decisive. |

### Investigations

1. **Desktop as the deciding reason (P1).** Flutter's desktop support is stable. Expo has no maintained desktop target (search results: expo.dev/changelog/sdk-55, github.com/expo/expo-electron-adapter "no longer maintained", Expo Desktop 0.0.1 "not ready for production"). **The deciding reason is factually sound.**
2. **But desktop is weakened by 0009 (Firebase).** pub.dev platform tags, fetched 2026-12-16:
   - `firebase_core` 5.3.0, `firebase_auth` 7.2.0, `cloud_firestore` 7.3.0, `firebase_app_check` 0.5.3: android, ios, **windows**, macos, web. **No Linux.**
   - FlutterFire README and Firebase C++ docs (search, SECONDARY): desktop support "is intended for development purposes"; "production on Windows is not supported".
   - So the "desktop" benefit with sync works only on macOS (no Mac) and, unofficially, on Windows. **Linux desktop cannot use Firestore sync with the official plugins.**
3. **P2 is wrong in the record.** See 0010 investigation 6. Free sideloading from a PC is possible, and Apple's capability table shows the free tier includes **HealthKit** (details below).
4. **Is Flutter still the best stack, given the iPhone is now a web app?** Daniel's iPhone (the phone most likely to be used daily, an open question in 0001) gets Flutter's weakest target. A DOM-based web-first stack (for example TypeScript + React as a PWA, with Capacitor for native iOS/Android later and Tauri for desktop) would give better iOS-web text input, accessibility and bundle size, and Claude verifies TypeScript well. It would lose Flutter's single native UI layer and the Dart engine. Expo would give a real native iPhone app for free via Expo Go now, but no desktop. No option dominates. What tips it:
   - If Daniel's daily device is the **iPhone**, the web-first alternatives are stronger than this record admits.
   - If it is **Android or desktop**, Flutter is the best fit.
   - Nothing has been built (the Expo starter was discarded), so switching costs are lowest now.

   Hence the spike gate in the verdict.

### Missed options
- **Capacitor (web-first, with native shells) + Tauri (desktop):** never considered. It is the natural stack when the main iPhone path is a PWA. UNRESEARCHED for this project.
- **Kotlin Multiplatform / Compose Multiplatform** (iOS, Android, desktop, web in Wasm): not considered. Its iOS also needs a Mac or CI, and its web target is newer than Flutter's. Unlikely to win, but should be named.
- **Free sideload with HealthKit:** see 0010.

### Conflicts
- **0001 vs 0010:** 0001 says an iPhone build "needs a Mac with Xcode". 0010 says CI plus TestFlight works with no Mac. 0001 should be corrected to point to 0010.
- **0001 (desktop is the reason) vs 0009 (Firebase):** no official Linux Firebase support; Windows is development-only. The desktop build either has no sync, uses the web build in a desktop browser, or talks to Firestore over REST.
- **0001 criterion 1 ("free, runs on Daniel's iPhone")** is not met natively by Flutter. 0010 satisfies it only through Flutter web, which is not what criterion 2 ("native quality ... notifications, camera, haptics, speech") asked for.

### Verdict: **SOUND WITH FIXES**
The deciding reason (desktop) is true, and Flutter is a reasonable choice. The record contains one contradicted premise, and its central trade-off was never researched.

Exact fixes:
1. Replace "Running on Daniel's iPhone needs a Mac with Xcode" with: "Native iPhone needs either (a) $99/year plus GitHub macOS runners and TestFlight (no Mac), or (b) a free Apple ID plus sideloading from a PC, with a 7-day expiry, 3 devices, 10 App IDs per 7 days and 3 apps per device (Apple, compare-memberships). See 0010."
2. Add a consequence: "Firebase (0009) has no official Linux support, and Windows is development-only. The desktop build syncs only via the web build or Firestore REST." Alternatively, make the desktop target Windows + web-in-browser.
3. Add a **gate before any UI work:** a 3–5 day Flutter-web spike installed on Daniel's iPhone 14 Pro from the home screen. Test text entry with Romanian diacritics and the keyboard, offline cold start, a local database surviving 8+ days unused, the camera barcode scanner in standalone mode, a web push notification, and the first-load time. If it fails and the iPhone is Daniel's daily device, reopen 0001 with Capacitor/PWA (TypeScript) as the alternative. Record "what Daniel runs day to day" (still Open) before the spike.
4. Record the missed options (Capacitor + Tauri; Compose Multiplatform) with one line each on why they were not chosen.

### Sources (0001)
- https://docs.flutter.dev/platform-integration/web/faq (Flutter 3.50, updated 2026-11-30), opened 2026-12-16
- https://developer.apple.com/support/compare-memberships/ (provisioning limits), opened via curl 2026-12-16
- https://developer.apple.com/programs/whats-included/ ("99 USD per membership year"), opened via curl 2026-12-16
- pub.dev API `https://pub.dev/api/packages/<name>/score` for firebase_core, firebase_auth, cloud_firestore, firebase_app_check (platform tags), 2026-12-16
- SECONDARY: https://expo.dev/changelog/sdk-55 ; https://github.com/expo/expo-electron-adapter ; https://firebase.google.com/docs/cpp/learn-more ; https://github.com/firebase/flutterfire/discussions/5557 ; https://ubuntu.com/blog/what-flutterfires-announcement-means-for-desktop-developers

---

## 0010. Verification

### Premises

| # | Premise | Source in repo | Status |
|---|---|---|---|
| V1 | GitHub Actions is free because the repo is public, **including macOS runners** | none | **VERIFIED.** Repo `danielbutnar/nouri` is public (`gh api repos/danielbutnar/nouri` → `"visibility": "public"`). GitHub: "GitHub Actions will remain free for public repositories." "Standard GitHub-hosted or self-hosted runner usage on public repositories will remain free." (github.com/resources/insights/2026-pricing-changes-for-github-actions, dated 2025-12-15). Larger runners are billed even on public repos (SECONDARY), so CI must use standard labels (`macos-latest`, `ubuntu-latest`, `windows-latest`). |
| V2 | An unsigned iOS build on a macOS runner is possible | none | Standard Flutter capability (`flutter build ios --no-codesign`). Not opened today; low risk. |
| V3 | iPhone via Flutter web, installed from Safari, **"works offline"** | none | **CONTRADICTED as an automatic property.** Flutter docs: "Flutter no longer generates or manages a caching service worker by default (in newer versions, it writes a self-cleaning stub to remove legacy service workers). If your application requires offline support or advanced caching, you need to configure a service worker yourself using standard web tooling or third-party solutions such as Workbox." (docs.flutter.dev/platform-integration/web/faq, updated 2026-11-30). Offline is achievable, but it is engineering work, not a given. |
| V4 | The web app can hold offline storage reliably on iPhone | none | **VERIFIED (corrected 2026-12-16), residual risk.** WebKit (blog 10218, 2020-03-24) documents both the 7-day cap ("deleting all of a website's script-writable storage after seven days of Safari use without user interaction on the site": IndexedDB, LocalStorage, Media keys, SessionStorage, Service Worker registrations and cache) **and** the home-screen carve-out: "Web applications added to the home screen are not part of Safari and thus have their own counter of days of use. Their days of use will match actual use of the web application which resets the timer. We do not expect the first-party in such a web application to have its website data deleted." So the earlier "never documented" was wrong. WebKit storage policy (blog 14403, 2023-08-10, Safari 17): a standalone Home Screen web app "has the same origin quota and overall quota as when it is opened in a browser app"; eviction can still happen on quota excess, storage pressure, or inactivity (LRU per origin) unless storage is in persistent mode; `persist()` is granted "based on heuristics like whether the website is opened as a Home Screen Web App". Residual risk: storage-pressure eviction, and the field reports (WebKit bug 237350, SECONDARY). Call `navigator.storage.persist()` and keep Firestore as backup. |
| V5 | Limited notifications on the iPhone web app | none | **VERIFIED 2026-12-16 (webkit.org), and more limiting than stated.** Web push works only for web apps added to the Home Screen (iOS/iPadOS 16.4+); permission can be requested only "in response to direct user interaction — such as tapping on a 'subscribe' button" (blog 13878). **No silent push:** subscriptions must set `userVisibleOnly: true`, and "if an event handler doesn't show the user visible notification for any reason we revoke its push subscription" (blog 16535). Declarative Web Push (no service worker needed, no silent-push penalty) is available on iOS/iPadOS 18.4 for Home Screen web apps. No Apple Developer Program membership needed; allow `*.push.apple.com`. Still SECONDARY: "if the user taps 'Don't Allow', iOS doesn't ask again" (not stated on webkit.org). Sending a push needs a **server** (VAPID/FCM); a web app cannot schedule local notifications in Safari. |
| V6 | No Apple Health on the iPhone web version | none | **VERIFIED by construction** (HealthKit is a native framework; the `health` package 14.0.0 on pub.dev lists Android and iOS only). |
| V7 | "Health Connect (Android), Garmin and Strava (0002) still work there" | 02-sport line 315: "terms vary (not verified here)" | **CONTRADICTED for Health Connect on iPhone web;** Garmin is **SECONDARY with blockers**; Strava terms **VERIFIED 2026-12-16** (strava.com/legal; AI bar in Policy s. 5.3), Strava server need still SECONDARY. Health Connect is an on-device Android API: "Health Connect is compatible with Android SDK version 28 (Pie) and higher. The SDK allows client apps to determine whether the Health Connect API is on the user's Android-powered device" (developer.android.com). There is no web/REST access, so it works only in the native Android build. Garmin and Strava: see investigations. |
| V8 | Firebase App Check on web needs reCAPTCHA Enterprise; "check free terms" | none | **VERIFIED:** "reCAPTCHA Enterprise gives you up to 10,000 assessments per month at no cost" (firebase.google.com/docs/app-check/web/recaptcha-provider). On Spark, without billing, only score thresholds 0.1/0.3/0.5/0.7/0.9 are available (…/recaptcha-enterprise-provider). Google Cloud: projects without billing "will return an error after exceeding 10,000 assessments within a month" (SECONDARY, docs.cloud.google.com/recaptcha/docs/billing-information). Fine for one user. |
| V9 | Native iPhone later: $99/year; macOS runners sign it; TestFlight installs it, no Mac | none | **VERIFIED for the price** (Apple). The CI signing route is standard (fastlane/`xcodebuild` with an API key); not opened today. |
| V10 | Free sideloading (Sideloadly/AltStore, 7-day re-sign) "considered and not chosen" | none | **The trade-off is unrecorded.** Apple's capability table (developer.apple.com/help/account/reference/supported-capabilities-ios; columns ADP, ADEP, Apple Developer [free]) marks **HealthKit as available to the free "Apple Developer" tier**. Push notifications and Sign in with Apple are not available to it. So the rejected path would have given Apple Health and local notifications, the two main gaps of the web path. The rejection may still be right (weekly re-signing from a PC, 3-app limit), but the record should say why. |
| V11 | Personas' expected outputs come from research, not the engine | 0010 text | Process premise; sound. |
| V12 | Screenshots of every screen from automated runs | none | Feasible with Flutter integration/golden tests on Linux and web. Not researched; low risk. |

### Investigations

1. **GitHub Actions (V1), VERIFIED.** The 2026 pricing changes cut private-repo rates (macOS $0.062/min, VERIFIED docs.github.com 2026-12-16) and announced, then postponed, a self-hosted-runner fee. GitHub: "We're postponing the announced billing change for self-hosted GitHub Actions to take time to re-evaluate our approach." Public repos are unaffected. Private-repo terms now VERIFIED (docs.github.com, 2026-12-16): "Standard GitHub-hosted runners in public repositories" remain free; "Larger runners are billed for public repositories"; private repos draw from an included compute amount "expressed as a monetary amount, not a fixed number of minutes": GitHub Free $12 USD/month, Pro $18. macOS $0.062/min (≈ 10× Linux at $0.006), so ≈ 193 macOS minutes/month on Free; "If your account does not have a valid payment method on file, usage is blocked once you consume the included compute usage." Still not checked: macOS concurrency limits on Free. They matter only if the repo goes private (see Conflicts).
2. **Flutter web on Safari (V3, P5).** From the Flutter Wasm page (2026-11-30):
   - WebKit needs Safari 26.2+ for Wasm.
   - WebKit "Falls back to dart2js + CanvasKit by default (wasmAllowList.webkit: false)". Opting in needs `wasmAllowList: { webkit: true }`.
   - Multi-threaded rendering needs `crossOriginIsolated`, and Safari needs `Cross-Origin-Embedder-Policy: require-corp` (it doesn't support `credentialless`).
   - The FAQ adds: "Dart's concurrency support that uses isolates is not currently supported in Flutter web", and `Platform.isXYZ` throws on web.

   Consequences: the iPhone gets the JS + CanvasKit build by default. Any heavy engine work (plan generation, recipe scoring) runs on the UI thread unless moved to a Web Worker. The host must send custom headers.
3. **Storage (V4).**
   - drift 2.36.0 and sqlite3 3.9.3 support web (pub.dev tags).
   - sqlite-wasm OPFS needs Safari 16.4+. The default `opfs` VFS needs COOP/COEP headers (SharedArrayBuffer). `opfs-sahpool` avoids the headers but allows one connection, so a second tab fails. OPFS can't run on the main thread (sqlite.org/wasm/doc/trunk/persistence.md, SECONDARY via search).
   - Eviction on a home-screen app: WebKit says home-screen apps have their own days-of-use counter and are not expected to lose data to the 7-day rule (blog 10218), but storage-pressure/quota eviction still applies unless `persist()` is granted (blog 14403). Firestore sync (0009) makes the server the backup.
   - Mitigations: call `navigator.storage.persist()`, keep Firestore offline persistence on, and test an 8+ day idle period on the real device.
4. **Notifications (V5) vs 0012.** 0012 sets "at most 1 prompt a day, timed to the person's routine (e.g. dinner)" and welcome-back messages on days 3, 7, 14 and 30. On the iPhone web app these can **only** arrive by web push from a server: Safari has no scheduled local notifications. 0005 records that "Firebase Cloud Functions require the paid Blaze plan, which conflicts with 0009 (Spark plan)". So **nothing in the current design can send the daily prompt to the iPhone.** Options:
   - a free scheduled sender, for example a Cloudflare Worker cron with VAPID web push (the Cloudflare free plan was researched in engine-hosting for another purpose);
   - FCM HTTP v1 called from such a worker;
   - accept in-app-only prompts on iPhone and record it as a blind spot.

   Also: the WebKit push posts are now opened (2026-12-16) and confirm user-gesture permission and no silent push (a push that shows no notification revokes the subscription), which rules out using push for background sync. The Apple doc page still rendered only its title.
5. **Camera / barcode in standalone mode.** `mobile_scanner` 7.5.1 supports web. A WebKit bug report says a Flutter-web barcode scanner shows a black camera feed when launched from the home screen, though it works in Safari (search result, bugs.webkit.org; status not opened). There are also iOS 18 reports of the keyboard not appearing in installed PWAs (WebKit bug 279904 and others). SECONDARY, unresolved: webkit.org (2026-12-16) has no post on either; the Safari 18.4, 26.2 and 27.0 release-note posts list Home Screen Web App fixes (Wake Lock, audio on re-open) but nothing on keyboard or camera; bugs.webkit.org is not on the allowed list. Both belong in the spike.
6. **Apple free provisioning (V10).** VERIFIED from Apple (see 0001 P3 and V10). HealthKit is ticked for the free tier; Push notifications and Sign in with Apple are not.
7. **Health Connect / Garmin / Strava from a web app (V7).**
   - **Health Connect:** device-only Android API (VERIFIED). It does not work on the iPhone web app or on desktop.
   - **Google Health API** (new, launched March 2026; replaces the Fitbit Web API, which is turned off 2026-11-02 with HTTP 410): a cloud REST API covering Fitbit and Pixel devices, **not** Health Connect data. "All Google Health API scopes are categorized as Restricted, necessitating a privacy and security review for access." (developers.google.com/health/about, VERIFIED). Relevant only if Daniel uses a Fitbit or Pixel Watch.
   - **Garmin** (SECONDARY; developer.garmin.com blocked):
     - The Connect Developer Program is aimed at businesses ("Corporate Wellness, Population Health, and Patient Monitoring"). A "Personal" tier is listed with push-only delivery, limited users and no history.
     - Garmin forum posts say "review and approval of new API access requests has been temporarily paused".
     - Data is pushed to a **server endpoint**, which Nouri (Spark plan, no functions) doesn't have.
     - Realistic status: **blocked for now.**
   - **Strava** (terms VERIFIED 2026-12-16 from strava.com/legal; server point still SECONDARY):
     - OAuth token exchange needs the client secret, so a server is needed; a public web app can't hold the secret. (SECONDARY: developers.strava.com not allowed.)
     - The API Agreement and API Policy now in force are both "Effective Date: June 1, 2026" (VERIFIED). The November 2024 version is superseded. Policy s. 5.3 goes beyond training: "You may not use the Strava API Materials or Strava Data, directly or indirectly, in connection with the development, training, evaluation, or operation of any AI Application", including "ingestion into a context window or working memory" and any "data derived from ... Strava Data". The only carve-out is Strava's own MCP (s. 3.5), for a subscriber's personal use of their own data.
     - Nouri sends context to a language model (0005), so Strava data and anything derived from it must stay out of LLM prompts. This is now a plain prohibition, not a grey area; a written exception from Strava would be needed to do otherwise. Private-first doesn't remove this: it is a term of use, not a publication licence.
     - Also VERIFIED: Standard Tier apps (10 or 9,999 users) carry "a requirement that the developer or specified end users maintain an active Strava subscription" (s. 3.3); no processing for analytics, and "You may not combine Strava Data with other customer data for these or any other purposes" (s. 5.4); 7-day cache limit (s. 6.2); admission "at Strava's discretion and is not guaranteed" (s. 3.6).
8. **App Check (V8).** VERIFIED as above. Note the 10,000/month free cap is per organisation across all sites.
9. **EU status of home-screen web apps.** Apple planned to disable them in the EU in iOS 17.4, then reversed on 2024-03-01: Home Screen web apps "will continue to function as expected" (MacRumors/The Register, SECONDARY). iOS 26 makes "Open as Web App" the default when adding to the Home Screen (SECONDARY). No 2026 change found. Romania is in the EU, so this should be re-checked on each iOS major release.

### Missed options
- **Free sideload with HealthKit** (V10): it fills both iPhone gaps at €0, at the cost of weekly re-signing from a Windows PC. It should be weighed explicitly, not just "not chosen".
- **Where the web app is hosted:** not decided anywhere. It needs HTTPS and custom headers (COOP/COEP if Wasm threads or OPFS `opfs` VFS are used). GitHub Pages can't set custom headers; Firebase Hosting on Spark can (Spark limits not checked today, UNRESEARCHED). A publicly reachable URL is also arguably a "publication" (see Conflicts).
- **A scheduled push sender** (investigation 4).
- **Self-hosted runner on Daniel's Windows/Linux PC:** not needed while the repo is public. Noted for a private repo (the self-hosted fee is postponed).

### Conflicts
1. **0010 vs 0012 (daily prompt):** no server to send iPhone web push (investigation 4). This is a real functional gap for Daniel's primary phone path.
2. **0010 vs 0005/0009 (Spark plan, no functions):** Strava token exchange, Garmin push endpoints and web push sending all need a server. The design has none for Spark. 0005 leans towards a Cloudflare Worker "for later"; these needs bring it forward.
3. **0010 "public repo" vs 0002 "private-first":** 0002 says licence restrictions "that only apply on publication do not block the private build". A **public GitHub repository is distribution.** Any bundled data under non-commercial, research-only, share-alike or permission-required terms, and the research corpus itself, is already published there. Examples: FODMAP lists, ODbL Open Food Facts extracts, copied SmPC text, recipes; each is per 0006–0008. So the private-first exemption does not hold for anything committed to the repo. Making the repo private fixes that but ends free macOS minutes; private repos on GitHub Free get **$12 USD/month** of included compute, and macOS costs $0.062/min (≈ 10× Linux), i.e. ≈ 193 macOS minutes a month, after which usage is blocked without a payment method (VERIFIED, docs.github.com 2026-12-16; the old "10× minute multiplier" is now expressed as a per-minute price). An iOS build on every push would then be unaffordable, and the macOS job would have to run weekly or manually.
4. **0010 consequence "Health Connect ... still work there"** contradicts how Health Connect works (V7).
5. **0010 vs 0001/0009 desktop:** "Windows/Linux builds from CI" as native sync clients conflicts with FlutterFire having no Linux support and only development-grade Windows support.
6. **0005 on-device model tier on web:** `flutter_edge_ai` and `llamadart` both list web on pub.dev, so this is not a hard conflict. A 0.6–2.6 GB model in Safari storage on a home-screen app, under the quota and eviction rules above, is unrealistic, though. The on-device tier should be scoped to Android and desktop. UNRESEARCHED for Safari.

### Verdict: **SOUND WITH FIXES**
The verification strategy (personas from research, CI that blocks, blind spots named) is sound, and the CI cost premise is verified. The iPhone-web consequences, though, are partly contradicted (offline is not automatic; Health Connect does not work there) and partly unbacked (Garmin, the Strava server need; storage eviction, push and the Strava terms are now primary-verified, 2026-12-16). The decision also collides with 0012 (daily prompt), with 0005/0009 (no server), and with 0002 (public repo = publication).

Exact fixes:
1. Rewrite "works offline" as: "offline needs a custom service worker (Flutter no longer generates one; Flutter 3.50 docs), a drift/sqlite-wasm database (OPFS, Safari 16.4+), `navigator.storage.persist()`, and Firestore as the backup. WebKit exempts home-screen apps from the 7-day Safari counter (own days-of-use counter) but not from storage-pressure eviction: request persistence and test an 8-day idle period on the iPhone."
2. Replace "Health Connect (Android), Garmin and Strava still work there" with: "On iPhone web: no Apple Health and **no Health Connect** (Android on-device API only). Garmin: business-oriented programme, new approvals reportedly paused, push-to-server delivery; treat as blocked. Strava: needs a server for OAuth, needs a Strava subscription for a hobby-tier app, and its API Policy (effective 2026-06-01, s. 5.3) bars any 'ingestion into a context window' of Strava Data or derived data, so Strava data must not enter LLM prompts unless Strava confirms otherwise in writing. Re-open developer.garmin.com once the host is allowed."
3. Add: "Daily prompt (0012) on the iPhone web app needs a scheduled web-push sender (VAPID or FCM HTTP v1) on a free server, e.g. a Cloudflare Worker cron; until then, iPhone prompts are in-app only (blind spot)." Cross-reference 0005 part 2.
4. Decide and record the **web hosting** (Firebase Hosting on Spark is the obvious fit: custom headers, same project). Check its Spark limits from firebase.google.com. Put sign-in in front of all data (already in 0009) and decide whether a public URL counts as "publication" under 0002/0003.
5. Resolve the **public-repo vs private-first** conflict explicitly, in 0002 or a new record. Either (a) keep the repo public and commit only data whose licence allows public redistribution, keeping the rest in a private data repo or a CI secret fetched at build time; or (b) make the repo private and move the macOS job to manual or weekly. Option (a) keeps free macOS CI.
6. In the CI plan: use **standard** runner labels only (larger runners are billed even on public repos). Gate the Linux desktop build on not needing FlutterFire, or ship desktop sync via the web build.
7. Record why free sideloading was rejected, noting that it **would** provide HealthKit (Apple capability table, free tier) and local notifications, with its limits: 7-day expiry, 3 devices, 10 App IDs per 7 days, 3 apps per device.
8. Add the **iPhone spike** from 0001 fix 3 as the first item of "Done means proven". Its failures become named blind spots.
9. Flutter web settings to record: Wasm on Safari is opt-in (`wasmAllowList: { webkit: true }`, Safari 26.2+); isolates are unavailable on web, so heavy engine work goes to a Web Worker or stays light; COOP/COEP `require-corp` if threads or OPFS are used.

### Sources (0010)
Opened today (primary):
- https://github.com/resources/insights/2026-pricing-changes-for-github-actions: "GitHub Actions will remain free for public repositories." "Standard GitHub-hosted or self-hosted runner usage on public repositories will remain free." Postponement of self-hosted billing (page dated 2025-12-15).
- `gh api repos/danielbutnar/nouri` → visibility public (2026-12-16).
- https://docs.flutter.dev/platform-integration/web/wasm and https://docs.flutter.dev/platform-integration/web/faq (Flutter 3.50, updated 2026-11-30).
- https://developer.apple.com/help/account/reference/supported-capabilities-ios (HTML table: HealthKit ✓ in the "Apple Developer" column; Push notifications and Sign in with Apple ✗).
- https://developer.apple.com/support/compare-memberships/ ; https://developer.apple.com/programs/whats-included/
- https://developer.android.com/health-and-fitness/guides/health-connect
- https://developers.google.com/health/about (Google Health API; restricted scopes; Fitbit Web API off 2026-11-02)
- https://firebase.google.com/docs/app-check/web/recaptcha-provider ; https://firebase.google.com/docs/app-check/web/recaptcha-enterprise-provider
- pub.dev API (2026-12-16): health 14.0.0 (Android, iOS); mobile_scanner 7.5.1; drift 2.36.0; sqlite3 3.9.3; flutter_local_notifications 23.2.0; firebase_* (no Linux); flutter_edge_ai, llamadart (list web).

Secondary (search results; hosts blocked or not opened):
- https://webkit.org/?p=14403 and https://webkit.org/?p=16535 (now opened 2026-12-16; primary, see Primary check); https://bugs.webkit.org/show_bug.cgi?id=237350 ; https://developer.apple.com/forums/thread/710157 ; https://web.dev/i18n/es/storage-for-the-web/
- https://developer.apple.com/videos/play/wwdc2025/235 ; https://documentation.onesignal.com/docs/web-push-for-ios
- https://sqlite.org/wasm/doc/trunk/persistence.md ; https://powersync.com/blog/sqlite-persistence-on-the-web
- https://bugs.webkit.org/show_bug.cgi?id=279904 (PWA keyboard, iOS 18); https://github.com/flutter/flutter/issues/144170
- https://www.strava.com/legal/api and https://www.strava.com/legal/api_policy (both opened 2026-12-16; now primary, see Primary check) ; https://communityhub.strava.com/developers-api-7/ai-inference-with-strava-data-is-it-prohibited-under-the-new-api-agreement-13256 ; https://dcrainmaker.com/2024/11/stravas-changes-to-kill-off-apps.html
- https://developer.garmin.com/gc-developer-program/overview ; https://forums.garmin.com/developer/connect-iq/f/discussion/434542/
- https://docs.cloud.google.com/recaptcha/docs/billing-information
- https://www.macrumors.com/2024/03/01/apple-walks-back-decision-to-disable-eu-web-apps/ ; https://www.theregister.com/2024/03/02/apple_reverses_pwa_decision/
- https://cicdcost.com/github-actions-pricing (macOS private rate, third party; superseded by docs.github.com, opened 2026-12-16)

### Still to check (hosts blocked this session)
Allow docs.github.com, webkit.org, www.strava.com, developer.garmin.com and drift.simonbinder.eu, then re-open:
- ~~GitHub's billing docs (private-repo minutes, macOS multiplier)~~ done 2026-12-16; still open: macOS concurrency on Free;
- ~~WebKit's storage-policy and web-push posts~~ done 2026-12-16; still open: bugs.webkit.org 237350 / 279904 and the standalone camera bug (host not allowed);
- ~~the Strava API agreement (current effective date, AI clause)~~ done 2026-12-16; still open: developers.strava.com (OAuth/server, tier subscription details);
- the Garmin programme FAQ (personal tier, approval status) — developers.garmin.com unreachable on 2026-12-16; allow developer.garmin.com (singular).
- drift's web storage docs.

## Primary check (2026-12-16)

Scope: Strava and Garmin terms only (terms-integrations pass). Read normally with curl; no crawling.

- **Strava API Agreement** (https://www.strava.com/legal/api, opened 2026-12-16): "API Agreement (2026) / Effective Date: June 1, 2026". It incorporates the API Policy: "The Policy is incorporated by reference into, and forms part of, this Agreement." Contact route for unclear uses (s. 2.2): "If you are unsure if a certain use of the Strava API Materials is permitted ... please contact us at developers@strava.com". The Agreement text itself has no AI clause; it is in the Policy.
- **Strava API Policy** (https://www.strava.com/legal/api_policy, opened 2026-12-16), "Effective Date: June 1, 2026":
  - s. 5.3 "No AI/ML Training, Fine-Tuning, Grounding, Evaluation, Embedding, or Retrieval-Augmented Generation": "You may not use the Strava API Materials or Strava Data, directly or indirectly, in connection with the development, training, evaluation, or operation of any AI Application." It extends to "Any data derived from, aggregated from, anonymized from, or generated using Strava Data" and to "ingestion into a context window or working memory". Only exception: "This prohibition does not extend to use of the Strava MCP".
  - s. 3.5 Strava MCP: "the sole authorized first-party agent-mediated interface"; subscribers "may bring their own AI Application to interact with their own data through the Strava MCP", but it "may not be used to enable ... any commercial or third-party access ... outside the developer's own personal use."
  - s. 5.4: no processing "for the purposes of analytics, analyses, customer insight generation" and "You may not combine Strava Data with other customer data for these or any other purposes."
  - s. 5.5: no storage of Strava Data or derived data "in any Persistent Index"; s. 6.2: "You may not retain Strava Data in your cache for longer than seven (7) days."
  - s. 3.3 tiers: Standard Tier "limited to 10 registered Strava users (generally intended for hobbyists, side projects, and early development)"; "Standard Tier Applications are subject to subscription requirements ... including a requirement that the developer or specified end users maintain an active Strava subscription."
  - s. 3.6 approval: "Admission to the Strava Developer Program is at Strava's discretion and is not guaranteed. Strava does not commit to a fixed review-time service-level agreement".
  - s. 4.4: Garmin-sourced data shown via Strava needs "attribution to Garmin".
  - "AI Application" is not defined in either page as extracted (it is capitalised, so the definition is presumably in the Service Terms, not opened). A per-user LLM coach that reads Strava activities is, on the plain words, "operation of [an] AI Application" with "ingestion into a context window".
- **Server requirement (Strava):** neither legal page states it. The OAuth/client-secret point rests on developers.strava.com, which is a different host and was refused by the proxy (HTTP 403, not allowed). Stays SECONDARY. The Policy adds a related bar (s. 5.16): no "pass-through proxy" and no re-use of "API Tokens or authentication credentials across multiple servers, services, applications, or end users".
- **Garmin:** developers.garmin.com (as allowed) returned HTTP 502 "connect_unreachable" twice (30 s apart). The programme pages live on developer.garmin.com (singular), which is not on the allowed list. **Nothing opened; all Garmin claims stay SECONDARY.**

Result for V7 / item 7: Strava AI clause **CONFIRMED and wider than recorded** (operation and context-window use, not only training; effective date corrected to 2026-06-01). New constraint **added**: subscription requirement for Standard Tier. Strava server need and all Garmin points **still unopened**.

## Primary check (2026-12-16): WebKit and GitHub Actions

Scope: web push, storage eviction and standalone-mode issues for Home Screen web apps (webkit.org), and Actions billing (docs.github.com). Pages read normally with curl; no crawling.

- **Web push for Home Screen web apps** (https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/, 2023-02-16): iOS/iPadOS 16.4 adds "support for Web Push to Home Screen web apps". "A web app that has been added to the Home Screen can request permission to receive push notifications as long as that request is in response to direct user interaction". It requires a manifest with `display` `standalone` or `fullscreen`. Uses APNs; "You do not need to be a member of the Apple Developer Program to use it." **CONFIRMED.**
- **Silent push** (https://webkit.org/blog/12945/meet-web-push/, 2022-06-07; https://webkit.org/blog/16535/meet-declarative-web-push/, 2025-03-27): blog 12945: "requesting a push subscription requires an explicit user gesture"; "Violations of the userVisibleOnly promise will result in a push subscription being revoked." Blog 16535: "no silent push messages are allowed. Therefore we require push subscriptions to set the userVisibleOnly flag to true"; "if an event handler doesn't show the user visible notification for any reason we revoke its push subscription". Declarative Web Push: iOS/iPadOS 18.4 for Home Screen web apps, no service worker needed, exempt from the silent-push penalty. **CONFIRMED; added:** the revocation rule (push cannot be used for silent background sync). "Don't Allow is never asked again" is not on webkit.org: **still SECONDARY.**
- **7-day ITP cap and the home-screen carve-out** (https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/, 2020-03-24): cap deletes "all of a website's script-writable storage after seven days of Safari use without user interaction"; "Web applications added to the home screen are not part of Safari and thus have their own counter of days of use ... We do not expect the first-party in such a web application to have its website data deleted." **CORRECTED:** V4 said the carve-out was never clearly documented; it is documented by WebKit.
- **Storage policy** (https://webkit.org/blog/14403/updates-to-storage-policy/, 2023-08-10): standalone Home Screen web app "has the same origin quota and overall quota as when it is opened in a browser app"; eviction on quota excess, storage pressure, or inactivity per ITP, LRU per origin; excluded if storage "is in persistent mode"; `persist()` granted "based on heuristics like whether the website is opened as a Home Screen Web App". **CONFIRMED** (previously a search snippet).
- **Keyboard / camera in standalone mode:** no webkit.org post addresses either. Release-note posts list Home Screen Web App fixes only for Screen Wake Lock (Safari 18.4, blog 16574) and audio on re-open (Safari 26.2, blog 17640); the Safari 27.0 post (blog 18325, 2026-09-17) has no Home Screen Web App entry at all. bugs.webkit.org is not allowed. **Still unopened / SECONDARY.**
- **GitHub Actions billing** (https://docs.github.com/en/billing/concepts/product-billing/github-actions, redirected from …/about-billing-for-github-actions): free regardless of quota: "Standard GitHub-hosted runners in public repositories", self-hosted runners; "Larger runners are billed for public repositories." Private repos: included compute "expressed as a monetary amount, not a fixed number of minutes": GitHub Free $12, Pro $18, Team $18, Enterprise Cloud $300 per month. Rates: Linux 2-core $0.006, Windows $0.010, macOS 3/4-core $0.062 per minute. "If your account does not have a valid payment method on file, usage is blocked once you consume the included compute usage." **V1 CONFIRMED; P8 and Conflict 3 CORRECTED:** there is no longer a minute quota with a macOS multiplier; it is a dollar allowance, worth about 193 macOS minutes a month on Free (macOS ≈ 10.3× Linux). macOS concurrency on Free: **still unopened.**

## Review (2026-12-16): terms-integrations primary check

Independent re-check, pages re-opened with curl on 2026-12-16 (www.strava.com/legal/api and /legal/api_policy, both HTTP 200; no crawling).
- All Strava quotes in "Primary check (2026-12-16)" match the live pages word for word (ellipses drop only connecting words), and the section numbers (2.2, 3.3, 3.5, 3.6, 4.4, 5.3, 5.4, 5.5, 5.16, 6.2) are right. Both pages say "Effective Date: June 1, 2026". "AI Application" is indeed not defined in either page. The s. 5.3 carve-out reads in full "This prohibition does not extend to use of the Strava MCP, as discussed above in Section 3.5."
- Fixed in place: the s. 5.4 summary understated the bar. The page says "You may not combine Strava Data with other customer data for these or any other purposes", which covers any purpose, not only analytics.
- Server requirement and developer docs: both legal pages link "the Strava developer site" to developers.strava.com, which the proxy still refuses (HTTP 403). So the OAuth/client-secret point stays SECONDARY. Garmin: developers.garmin.com still returns HTTP 502 connect_unreachable (two tries, 30 s apart), and developer.garmin.com is refused (403). The Garmin claims (personal tier, paused approvals, server push endpoint) stay SECONDARY.
- Also fixed: the V7 table row still called Strava "SECONDARY"; it now says the terms are verified and only the server point is secondary.
- Verdict: **CONFIRMED with two minor corrections.** The Strava AI/ML bar, tiers, subscription requirement and approval status are primary-verified. The Strava server need and all Garmin points remain unopened.

## Review (2026-12-16): webkit-github primary check

Independent re-check; pages re-opened with curl on 2026-12-16, all HTTP 200: webkit.org blog 13878, 12945, 16535, 10218, 14403, 16574, 17640, 18325, and docs.github.com/en/billing/concepts/product-billing/github-actions (the old about-billing URL redirects there). No crawling.
- Every quoted string in "Primary check (2026-12-16): WebKit and GitHub Actions", V4, V5, P8, investigation 1 and Conflict 3 was found word for word (curly quotes normalised). Post dates match the pages' published times. GitHub figures match the page: $12 Free / $18 Pro / $18 Team / $300 Enterprise Cloud; Linux 2-core $0.006, Windows $0.010, macOS 3/4-core $0.062 per minute; standard runners in public repos and self-hosted runners "remain free independently". Arithmetic holds ($12 / $0.062 ≈ 193 macOS min; $12 / $0.006 = 2,000 Linux min; ratio ≈ 10.3). The page says nothing on macOS concurrency, so that stays unopened.
- Fixed: the silent-push quotes were credited jointly to blog 12945 and 16535, but "no silent push messages are allowed", the `userVisibleOnly` sentence and the revocation sentence are all in 16535 (Meet Declarative Web Push). Each quote is now credited to its own post, with 12945's own revocation line added. The "..." stood for "Therefore"; the sentence is now quoted in full.
- Fixed: the keyboard/camera bullet said the Safari 27.0 notes list Home Screen Web App fixes; they have none. Wake Lock is in 18.4 and audio-on-reopen in 26.2.
- Fixed: investigation 1 still called the $0.062 macOS rate SECONDARY; V4's list of affected storage left out "Media keys"; the 0010 verdict still listed storage eviction and push as unbacked.
- Verdict: **CONFIRMED with minor corrections.** Push rules, the 7-day carve-out, storage policy and Actions billing are primary-verified. The "Don't Allow" re-prompt rule, keyboard/camera standalone issues and macOS concurrency remain SECONDARY or unopened.

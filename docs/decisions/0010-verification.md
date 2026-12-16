# 0010. Verification: how we prove Nouri works

- **Status:** Accepted (2026-12-16)
- **Depends on:** 0001 (Flutter), 0004 (knowledge checks), 0005 (engine), 0008 (recipe checks)
- **Audit corrections (2026-12-16):** facts corrected and premises added from research/decision-audit/platform-verification.md; log in research/decision-audit/applied.md. The strategy (personas, blocking CI, real devices, blind spots named) is unchanged.

## What we are deciding
How we prove that Nouri gives correct, safe advice and works on Daniel's devices, with a verdict that comes from checks the code under test can't change.

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/platform-verification.md (V1–V12). No research file existed when this was accepted.

| Premise | Source | Status |
|---|---|---|
| GitHub Actions, including macOS runners, is free because the repo is public | github.com/resources/insights/2026-pricing-changes-for-github-actions; docs.github.com Actions billing (opened 2026-12-16); `gh api repos/danielbutnar/nouri` | verified (private repos: dollar allowance, about 193 macOS minutes a month on Free) |
| An unsigned iOS build runs on a macOS runner | standard `flutter build ios --no-codesign` | secondary (not opened) |
| The iPhone web app works offline | docs.flutter.dev/platform-integration/web/faq (Flutter 3.50) | wrong as automatic: needs our own service worker |
| Safari keeps a home-screen app's data | webkit.org blog 10218 and 14403 (opened 2026-12-16, platform-verification.md V4) | verified: home-screen apps have their own days-of-use counter and are exempt from the 7-day cap, but can still be evicted under storage pressure unless storage is persistent (`persist()`); test on device |
| Notifications on the iPhone web app are possible | Apple "Sending web push notifications in web apps and browsers" (opened via 0012 audit) | verified: Home Screen app + permission tap + a server sender; no silent push |
| No Apple Health on the web version | `health` package platforms (pub.dev) | verified |
| Health Connect works on the iPhone web version | developer.android.com Health Connect guide | wrong: Android on-device only |
| Garmin and Strava work through web APIs | strava.com/legal/api and /legal/api_policy (opened 2026-12-16); developer.garmin.com, developers.strava.com (unreachable); forum and press reports | Strava terms verified (AI use barred, 7-day cache, 10-user Standard Tier with a Strava subscription); server need and all Garmin points secondary |
| App Check on web: reCAPTCHA Enterprise free up to 10,000 a month | firebase.google.com/docs/app-check | verified |
| Native iPhone later: $99/year, CI signing, TestFlight, no Mac | developer.apple.com (price); CI signing route | verified (price); secondary (route) |
| Free sideloading gives HealthKit | developer.apple.com supported-capabilities table | verified |
| Personas' expected outputs come from research, not the engine | this record | design (sound) |
| Screenshots of every screen from automated runs | none | unresearched (low risk) |

## Decision (Daniel, on the recommendations)
1. **Personas plus automatic checks.** 30+ realistic example people with expected outputs: targets, warnings, red flags and what plans must never contain. Examples: a diabetic endurance runner on metformin; a pregnant vegan; a 70-year-old on acenocoumarol during the Orthodox fast; a 16-year-old athlete; someone with a positive SCOFF who wants to lose weight; CKD stage 3 with a muscle goal; levothyroxine plus coffee every morning. Persona files live apart from the engine code, and the expected outputs come from the research files (with references), not from running the engine.
   - Plus unit tests per rule, and automatic checks on every knowledge, food, medicine and recipe file (0004, 0006, 0007, 0008).
   - Plus a fixed test set of Romanian and English conversations for the language-model part (0005, 0012): correct tool calls, red flags caught, no invented numbers.
2. **Full CI on GitHub Actions** (free: the repo is public; verified 2026-12-16, standard runner labels only, since larger runners are billed even on public repos). On every push: code analysis, engine and persona tests, data checks, and builds for Android, web, Windows/Linux, and iOS (unsigned build on a macOS runner). A failing check blocks the change.
3. **Real devices: all three kinds (Daniel, 2026-12-16): iPhone, Android and desktop. Daniel has no Mac.**
   - **Android and desktop:** native builds, installed directly (APK; Windows/Linux builds from CI).
   - **iPhone: the web version for now** (the same Flutter app built for the web, added to the home screen from Safari): free; no Apple Health and limited notifications. *(Corrected 2026-12-16: "works offline" is not automatic. Flutter no longer generates a service worker (Flutter 3.50 docs), so offline needs our own service worker, a web database (drift/sqlite-wasm), `navigator.storage.persist()`, and the export file as backup; WebKit documents that a home-screen app has its own days-of-use counter and is exempt from the 7-day cap, but storage can still be evicted under storage pressure unless it is persistent (webkit.org, opened 2026-12-16; corrected on review from "undocumented"), so an 8-day idle test on the iPhone is still needed.)* **Native iPhone comes later** if Daniel decides to pay for the Apple Developer Program ($99/year): GitHub's macOS runners build and sign it, and TestFlight installs it, still without a Mac. The free sideloading workaround (Sideloadly/AltStore from a PC, re-signed every 7 days) was considered and not chosen. *Fact noted 2026-12-16:* Apple's capability table lists HealthKit for free accounts (push notifications and Sign in with Apple are not), so that path would have given Apple Health and local notifications; its limits are a 7-day expiry, 3 devices, 10 App IDs per 7 days and 3 apps per device.
4. **Done means proven:** screenshots of every screen from automated runs, persona results, and a final check by Daniel on his phones. What can't be checked is named as a blind spot.

## Consequences
- The app must work well as a web app (Flutter web) from the start, since that's Daniel's iPhone path: offline storage, installable, responsive. Flutter web facts (Flutter 3.50 docs, verified): Wasm on Safari is opt-in (Safari 26.2+); isolates don't run on the web; threads or the default OPFS storage need COOP/COEP headers.
- **On the iPhone web version: no Apple Health, and no Health Connect** (an on-device Android API; it works only in the native Android build). *(Corrected 2026-12-16: the earlier text said Health Connect still works there.)* Garmin and Strava need a server (secondary) and have term problems (0002 #17; Strava terms verified 2026-12-16).
- **Notifications on the iPhone web version** (Apple docs, opened 2026-12-16): web push works only for a Home Screen web app (iOS 16.4+), after a permission tap on a button; Safari forbids silent pushes and revokes permission if one is sent; a web app cannot schedule local notifications. So any reminder must be decided and sent by a server, which the design doesn't have (0009). Until then, iPhone reminders are in-app only: a named blind spot. Android can use local reminders (inexact alarms; exact alarms are denied by default from Android 14).
- **Desktop:** Windows/Linux builds from CI have no official Firebase sync on Linux and only development-grade support on Windows (0001, 0009).
- Live Open Food Facts calls and the barcode camera must be tested in iPhone Safari as an installed web app (0006; a WebKit bug reports a black camera in home-screen apps, secondary).
- Firebase App Check needs a web provider (reCAPTCHA Enterprise) for the web build: 10,000 free assessments a month, and without billing only fixed score levels (firebase.google.com/docs/app-check, verified 2026-12-16). Enough for one user.
- *Audit questions A, B and C answered by Daniel 2026-12-16 (research/decision-audit/README.md §5):* (A) the iPhone is the daily device, so a 3–5 day Flutter-web spike on it gates screen work (0001); (B) a free Cloudflare Worker sends iPhone web push (design in 0005); (C) the repo stays public, and restricted data and Daniel's real messages live in a separate private store fetched at build time. Until the Worker exists, iPhone reminders remain in-app only.
- *Audit question E answered 2026-12-16 (0002): Daniel uses Garmin and Strava, so both stay; both need a server for OAuth or push.* *(Superseded the same day: Strava dropped, Garmin is the activity source, 0002.)*
- **Open after audit (2026-12-16):** where the web app is hosted: Firebase Hosting fits (same project, custom headers); GitHub Pages can't set the headers (audit README M; Spark Hosting limits unchecked).

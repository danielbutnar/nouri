# 0001. Platform and framework

- **Status:** Accepted (2026-12-15): Flutter
- **Depends on:** none
- **Audit corrections (2026-12-16):** facts corrected and premises added from research/decision-audit/platform-verification.md; log in research/decision-audit/applied.md. The choice (Flutter) is unchanged.

## What we are deciding
What the native app is built with.

## What matters (criteria)
1. **Free, with no store publishing for now**: it must run on Daniel's own iPhone (and Android) without paying Apple's $99 a year.
2. Native quality: smooth, offline, with phone features (notifications, camera for barcodes or photos, haptics, speech).
3. One codebase for iOS, Android and, ideally, web.
4. A pure "engine" (see 0005) that can be tested without any screens.
5. Something Claude can build and verify well in a cloud container, and that Daniel can maintain.

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/platform-verification.md (0001 P1–P9). No research file existed when this was accepted.

| Premise | Source | Status |
|---|---|---|
| Flutter builds iOS, Android, web and desktop (macOS, Windows, Linux) from one codebase | docs.flutter.dev (Flutter 3.50, updated 2026-11-30) | verified |
| Expo has no maintained desktop target (the deciding reason) | expo.dev/changelog/sdk-55; github.com/expo/expo-electron-adapter ("no longer maintained") | secondary |
| A native iPhone build needs no Mac: paid account ($99/year) + GitHub macOS runner + TestFlight, or a free Apple ID + sideloading from a PC | developer.apple.com/support/compare-memberships; developer.apple.com/programs/whats-included | verified (prices, limits); CI signing route secondary (standard, not opened) |
| Free Apple ID: apps and devices expire after 7 days; 3 devices, 10 App IDs per 7 days, 3 apps per device | developer.apple.com/support/compare-memberships | verified |
| Flutter gives strong performance and consistent rendering | none for the web target | unresearched for iPhone web (Flutter's weakest target; see 0010) |
| A pure Dart engine can be tested without screens | standard Dart tooling (`dart test`) | secondary (by construction, no source opened) |
| The Flutter SDK can be installed and run in the cloud container | pub.dev API reachable 2026-12-16; SDK download not tested | secondary |
| Firebase plugins (core, auth, firestore, app_check) have no Linux support; Windows support is for development only | pub.dev platform tags, 2026-12-16 (Linux); FlutterFire README and Firebase C++ docs (Windows) | verified (Linux); secondary (Windows) |
| GitHub macOS runners are free for public repositories | github.com/resources/insights/2026-pricing-changes-for-github-actions; docs.github.com Actions billing (opened 2026-12-16) | verified (public: standard runners free; private repos get a dollar allowance, e.g. $12/month on Free, macOS $0.062/min, about 193 macOS minutes; platform-verification.md primary check) |
| Testing Flutter in a cloud container is weaker than for web technology | none | unresearched (not decisive) |

## Options
### A. Expo (React Native, TypeScript)
- For: **Expo Go runs the app on an iPhone straight from the App Store, with no Mac, no Xcode and no fee.** That meets criterion 1 for an unpublished app. Over-the-air updates and cloud builds (EAS) are free at a small scale. The same code also runs on the web. TypeScript is the language Claude writes and checks best. The engine can be a plain TypeScript package.
- Against: Expo Go only includes Expo's own native modules. Anything else needs a development build, which on iOS needs either a free Apple ID with 7-day re-signing from a Mac, or a paid account.
### B. Flutter (Dart)
- For: very consistent rendering and strong performance. One codebase covers iOS, Android, web and desktop. Dart is a clean language for a pure engine package.
- Against: **there's no free equivalent of Expo Go for iOS.** Without a paid account the app expires after 7 days. Testing it in a cloud container is weaker than for web technology (not researched). *(Corrected 2026-12-16: the original text said "running on an iPhone needs a Mac with Xcode". That is wrong: see Consequences.)*
### C. Native Swift + Kotlin
- Against: two codebases, and iOS needs a Mac. Rejected.

## Recommendation (Claude)
**A. Expo**, mainly because of criterion 1: it is the only option that puts a real native app on Daniel's iPhone for free without a Mac. If Daniel has a Mac, or prefers Flutter for another reason, B is viable, and the engine and knowledge decisions (0004, 0005) don't depend on this choice.

## Decision
**B. Flutter (Dart)**, chosen by Daniel on 2026-12-15. It overrides Claude's recommendation of Expo. The main reason: one codebase that also covers desktop (macOS, Windows, Linux) as well as iOS, Android and web, which Expo does not.

## Consequences
- The engine (0005) is a pure Dart package with no Flutter dependency, so it can be tested on its own.
- **Native iPhone does not need a Mac** (corrected 2026-12-16; the original text said it did). It needs either (a) the Apple Developer Program ($99 a year) plus GitHub macOS runners and TestFlight, or (b) a free Apple ID plus sideloading from a PC, with a 7-day expiry, 3 devices, 10 App IDs per 7 days and 3 apps per device (Apple, compare-memberships, verified). For now the iPhone runs the web build (0010). Android, web and desktop builds are free.
- **Desktop sync is limited** (added 2026-12-16). Firebase's Flutter plugins (0009) have no Linux support, and Windows support is for development only; `google_sign_in` has no Windows or Linux build (pub.dev, 2026-12-16). A desktop build either syncs through the web build in a browser, talks to Firestore over its REST API, or runs without sync.
- **The iPhone gets Flutter's weakest target**, the web build (0010): Wasm is off by default on Safari (opt-in, Safari 26.2+), isolates don't run on the web, and offline needs a hand-made service worker (Flutter 3.50 docs, verified).
- **Not considered when this was decided** (recorded 2026-12-16): a web-first stack (TypeScript web app, Capacitor for phones, Tauri for desktop) and Kotlin/Compose Multiplatform. Neither was researched.
- Claude can install the Flutter SDK in the cloud container (from storage.googleapis.com and pub.dev, which are both allowed) to build and test the engine, and to run the web and Linux builds for screenshots. iOS builds can only be checked on a Mac or in macOS CI (GitHub Actions has macOS runners; free minutes are limited for private repos).
- The parked Expo starter is discarded.
- *Audit question A answered by Daniel 2026-12-16 (research/decision-audit/README.md §5): the **iPhone is the daily device**, so a 3–5 day Flutter-web spike on Daniel's iPhone 14 Pro, installed from the Home Screen (diacritics typing, offline start, data surviving 8 days unused, barcode camera, one push, first-load time), is a **gate before building screens**. If it fails, 0001 is reopened.*

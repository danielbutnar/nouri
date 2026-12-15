# 0001. Platform and framework

- **Status:** Accepted (2026-12-15): Flutter
- **Depends on:** none

## What we are deciding
What the native app is built with.

## What matters (criteria)
1. **Free, with no store publishing for now**: it must run on Daniel's own iPhone (and Android) without paying Apple's $99 a year.
2. Native quality: smooth, offline, with phone features (notifications, camera for barcodes or photos, haptics, speech).
3. One codebase for iOS, Android and, ideally, web.
4. A pure "engine" (see 0005) that can be tested without any screens.
5. Something Claude can build and verify well in a cloud container, and that Daniel can maintain.

## Options
### A. Expo (React Native, TypeScript)
- For: **Expo Go runs the app on an iPhone straight from the App Store, with no Mac, no Xcode and no fee.** That meets criterion 1 for an unpublished app. Over-the-air updates and cloud builds (EAS) are free at a small scale. The same code also runs on the web. TypeScript is the language Claude writes and checks best. The engine can be a plain TypeScript package.
- Against: Expo Go only includes Expo's own native modules. Anything else needs a development build, which on iOS needs either a free Apple ID with 7-day re-signing from a Mac, or a paid account.
### B. Flutter (Dart)
- For: very consistent rendering and strong performance. One codebase covers iOS, Android, web and desktop. Dart is a clean language for a pure engine package.
- Against: **there's no free equivalent of Expo Go for iOS.** Running on an iPhone needs a Mac with Xcode, and without a paid account the app expires after 7 days. Testing it in a cloud container is weaker than for web technology.
### C. Native Swift + Kotlin
- Against: two codebases, and iOS needs a Mac. Rejected.

## Recommendation (Claude)
**A. Expo**, mainly because of criterion 1: it is the only option that puts a real native app on Daniel's iPhone for free without a Mac. If Daniel has a Mac, or prefers Flutter for another reason, B is viable, and the engine and knowledge decisions (0004, 0005) don't depend on this choice.

## Decision
**B. Flutter (Dart)**, chosen by Daniel on 2026-12-15. It overrides Claude's recommendation of Expo. The main reason: one codebase that also covers desktop (macOS, Windows, Linux) as well as iOS, Android and web, which Expo does not.

## Consequences
- The engine (0005) is a pure Dart package with no Flutter dependency, so it can be tested on its own.
- **Running on Daniel's iPhone needs a Mac with Xcode.** With a free Apple ID the installed app expires after 7 days and has to be reinstalled; avoiding that costs $99 a year (decide later). Android, web and desktop builds are free.
- Claude can install the Flutter SDK in the cloud container (from storage.googleapis.com and pub.dev, which are both allowed) to build and test the engine, and to run the web and Linux builds for screenshots. iOS builds can only be checked on a Mac or in macOS CI (GitHub Actions has macOS runners; free minutes are limited for private repos).
- The parked Expo starter is discarded.
- Open: what Daniel will run day to day (which phone or desktop), which sets the first build target.

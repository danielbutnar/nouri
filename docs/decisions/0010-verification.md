# 0010. Verification: how we prove Nouri works

- **Status:** Accepted (2026-12-16)
- **Depends on:** 0001 (Flutter), 0004 (knowledge checks), 0005 (engine), 0008 (recipe checks)

## What we are deciding
How we prove that Nouri gives correct, safe advice and works on Daniel's devices, with a verdict that comes from checks the code under test can't change.

## Decision (Daniel, on the recommendations)
1. **Personas plus automatic checks.** 30+ realistic example people with expected outputs: targets, warnings, red flags and what plans must never contain. Examples: a diabetic endurance runner on metformin; a pregnant vegan; a 70-year-old on acenocoumarol during the Orthodox fast; a 16-year-old athlete; someone with a positive SCOFF who wants to lose weight; CKD stage 3 with a muscle goal; levothyroxine plus coffee every morning. Persona files live apart from the engine code, and the expected outputs come from the research files (with references), not from running the engine.
   - Plus unit tests per rule, and automatic checks on every knowledge, food, medicine and recipe file (0004, 0006, 0007, 0008).
   - Plus a fixed test set of Romanian and English conversations for the language-model part (0005, 0012): correct tool calls, red flags caught, no invented numbers.
2. **Full CI on GitHub Actions** (free: the repo is public). On every push: code analysis, engine and persona tests, data checks, and builds for Android, web, Windows/Linux, and iOS (unsigned build on a macOS runner). A failing check blocks the change.
3. **Real devices: all three kinds (Daniel, 2026-12-16): iPhone, Android and desktop. Daniel has no Mac.**
   - **Android and desktop:** native builds, installed directly (APK; Windows/Linux builds from CI).
   - **iPhone: the web version for now** (the same Flutter app built for the web, added to the home screen from Safari): free; works offline; no Apple Health and limited notifications. **Native iPhone comes later** if Daniel decides to pay for the Apple Developer Program ($99/year): GitHub's macOS runners build and sign it, and TestFlight installs it, still without a Mac. The free sideloading workaround (Sideloadly/AltStore from a PC, re-signed every 7 days) was considered and not chosen.
4. **Done means proven:** screenshots of every screen from automated runs, persona results, and a final check by Daniel on his phones. What can't be checked is named as a blind spot.

## Consequences
- The app must work well as a web app (Flutter web) from the start, since that's Daniel's iPhone path: offline storage, installable, responsive.
- Apple Health is not available on the iPhone web version; Health Connect (Android), Garmin and Strava (0002) still work there (Garmin and Strava through their web APIs).
- Firebase App Check needs a web provider (reCAPTCHA Enterprise) for the web build; check the free terms when building.

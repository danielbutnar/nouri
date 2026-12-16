# Phase 7: Platforms (report)

Branch `claude/phase-7-platforms`. Direction: 0002 "Platforms" (Daniel, 2026-12-16). Nouri should run on iPhone, Android and desktop (Windows, macOS, Linux), free and unpublished.

## Goal and done criteria
| # | Criterion | Status |
|---|---|---|
| 1 | Web: phone layout unchanged; tablet and desktop get a proper layout in design A's style | Done. Goldens at 390x844, 768x1024 and 1440x900; browser check at 9 sizes |
| 2 | Native builds: Android APK, Windows, Linux, macOS (unsigned), built by a separate workflow and uploaded as artifacts | Done. All four build and start on GitHub's runners (run 49907566899) |
| 3 | Attach builds to a GitHub Release with the workflow's own token | Written, not yet run. It only runs on `main` and on `v*` tags (see blind spots) |
| 4 | Storage and notifications per platform, behind the existing interfaces; Health Connect as a stub | Done. Storage round-trip checked on Linux; notification logic covered by tests; Health Connect interface only |
| 5 | Format, analyze, engine and app tests, and the web walk all pass | Done on the merged tree: 445 app tests, 294 engine tests, walk of 76 steps with no console errors, CI green |

## What was built
### 1. Wide-screen frame (`app/lib/shell/responsive_frame.dart`)
Design A is a phone design, so each screen keeps its phone layout and only the frame around it changes with the window width.
- **Phone, under 600 px:** exactly as before. Bottom tab bar, raised paprika Add button.
- **Tablet, 600 to 1023 px:** a 96 px navigation rail on raised paper, with the paprika Add circle and then the four tabs. The screen sits in a centred column up to 600 px wide.
- **Desktop, 1024 px and wider:** a 248 px sidebar with the Newsreader "Nouri" wordmark, an "Add a meal" paprika pill and the four tabs with names. The selected tab has a filled pill and a paprika dot. The screen sits in a 640 px page column with rule-coloured edges.

How it behaves:
- Screens see the column as their whole window (MediaQuery size), so they lay out as on a phone of that width.
- Sheets and pushed pages stay inside the column.
- Setup, including the food pages it opens, and the emergency screen show no navigation (0003 part 2: there is nowhere else to go).
- Crossing a breakpoint keeps the page and its state (the content sits under a GlobalKey).
- Romanian labels ("Azi", "Listă", "Eu", "Adaugă o masă", "Navigare").
- Accessibility: the navigation is in the accessibility tree and reachable with Tab, and it scrolls in short windows. These were found and fixed by the independent review.
- A web-only crash is avoided. The browser can report a window focus change before the first layout, and Flutter then sorts focusable widgets by position. So the navigation appears from the second frame, and only once the first route is known.

### 2. Native reminder notifications (`app/lib/platform/notifications/`)
The engine still decides every reminder (`plannedFor`: budget, taper, quiet hours, pauses, "Not today", safety pause). Delivery only hands them to the device, as 0012 "Delivery" says: local inexact alarms on Android, plus the Android 13+ permission.
- **Android, macOS, Windows (and iOS once there is a native build):** `flutter_local_notifications` 23.2.0 schedules ahead (`zonedSchedule`, `inexactAllowWhileIdle`).
  - There is no exact-alarm permission.
  - `timeoutAfter` is 2 hours on Android, the push time-to-live in 0012. Other platforms withdraw the notification on the next sync after 2 hours.
- **Linux:** the plugin cannot schedule ahead, so a notification is shown by a timer while the app runs. A timer that fires more than 2 hours late shows nothing.
- **Web (iPhone):** unchanged, in-app banner only. The Reminders page now says how reminders arrive on the device it runs on (`deliveryNote`).
- **Horizon:** 31 days, so someone who stops opening the app still gets the welcome-back ladder and then silence.
  - Example on Linux: two dinner check-ins, then day 3, the landmark eve, day 14 and day 30, then nothing.
- **Lock-screen text** (0012 section 5, 0003 part 6): title "Nouri", body the banner's one steady line ("10-second check-in?"). No data.
- **Sync rules:**
  - A sync runs on every schedule change and on app start or resume. The device's pending list is the truth: everything not wanted is cancelled.
  - So a counted day, the emergency hold and "Delete all my data" all withdraw their notifications.
- **Counting what arrived while the app was closed:**
  - A notification that arrived while the app was closed is counted as shown at its time (`RemindersController.delivered`). This lets the engine's "ignored 5 in a row" pauses work as they do for the banner.
  - It is not counted if permission was refused, or if the day was counted or the hold started before it fired.
  - A tap on a notification answers the prompt and opens Today.
- **Permission:** asked once, at the first sync that has something to schedule (right after the person chooses reminders in setup). The answer is stored.
- **Stored record:** `notifications`, version 1 (scheduled reminders, askedPermission, allowed).

### 3. Storage per platform
No new code was needed. `LocalUserDataRepository` (shared_preferences) already covers every platform:
- localStorage on the web
- DataStore on Android
- NSUserDefaults on macOS and iOS
- a JSON file in AppData on Windows
- a JSON file at `~/.local/share/app.nouri.nouri/shared_preferences.json` on Linux

The Linux build was checked end to end in this container:
- Choose Română, quit, relaunch: it is still selected, and the file holds `nouri.settings`.
- With a stored profile, the app opens on Today with the sidebar and writes `nouri.reminders` and `nouri.notifications`.

### 4. Health Connect stub (`app/lib/platform/health/health_source.dart`)
- Contents: the `HealthSource` interface (availability, requestAccess, dailyTotals for steps and active energy), `NoHealthSource`, and `healthSourceProvider`.
- Nothing reads health data.
- The header says what a real implementation needs first: its own decision on which records and why, the 0003 gate, Google's permission declarations and privacy text, and how it fits 0009.

### 5. Native builds (`.github/workflows/native.yml`)
Triggered by a push to `main`, to this branch or to a `v*` tag, or by hand.

| Job | Output | Launch check |
|---|---|---|
| android | `nouri-android.apk` (31 MB). Release build signed with the debug key; no keystore in the repo. | `aapt` confirms `app.nouri.nouri`, label "Nouri", POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED and the scheduled-notification receiver |
| linux | `nouri-linux-x64.tar.gz` (17 MB) | Runs under Xvfb for 20 s; screenshot uploaded |
| windows | `nouri-windows-x64.zip` (19 MB), unsigned | `nouri.exe` still running after 20 s |
| macos | `nouri-macos.zip` (25 MB), unsigned `Nouri.app` | Binary still running after 20 s |

- The Android job installs the NDK first, with retries. The first run failed on a truncated NDK download on the runner.
- **Release job:** on `main` it replaces a `native-latest` pre-release; on `v*` tags it creates a release. It uses only `github.token` with `contents: write`. The aim is that Daniel can download the APK on his phone from the Releases page without signing in.
- Platform folders were generated with `flutter create --platforms=linux,windows,macos`.
- Window title is "Nouri" and the default window is 1280x860. The Android label is "Nouri".

## Checks and results
- `dart format --set-exit-if-changed app/lib app/test packages/engine`: 0 changed.
- `flutter analyze --fatal-infos`: no issues.
- Engine `dart test`: 294 pass.
- App `flutter test` on the merged tree: 445 pass.
  - New tests: `test/platform/reminder_delivery_test.dart` (delivery, ids, permission, delete-all, hold, TTL, Linux timers, failures), `test/shell/responsive_test.dart` (breakpoints, navigation, column width, setup and emergency without navigation, resize keeps state, keyboard, semantics, short windows) and `test/shell/responsive_golden_test.dart` (15 goldens: Today, Plan, Me, Recipe and Add at three sizes).
- Before the merge, 20 older goldens failed. They fail identically on the untouched base commit b12bc9b, and the integration branch's newer goldens fixed them. None were caused by this phase.
- `node tool/web_walk.mjs --base /nouri/ --no-demo`: 76 steps, no console errors.
- Browser check by the frame reviewer, at 390x844, 600x900, 768x1024, 1023x768, 1024x768, 1440x900, 2560x1440, 1024x600 and 844x390:
  - no console errors and no horizontal scroll
  - every nav item and Add work
  - Tab reaches the navigation
  - resizing keeps the page
  - Romanian labels
- CI on the merged branch: success. Native builds: all four succeed (run 49907566899).
- **Independent review:** one review agent per slice, frame and delivery. It found 13 real defects; all are fixed and each has a test.
  - Frame: navigation invisible to screen readers, unreachable by keyboard, overflowing short windows, shown on setup's food pages, label only in English.
  - Delivery: delete-all left notifications scheduled for up to 31 days, Linux timers were never cancelled, overlapping syncs after a rebuild, a refused permission or a stale prompt counted as ignored, taps were not counted as answers, no TTL off Android, one failed schedule stopped the rest.

## Shared files touched (for the merge)
- `app/lib/app.dart`: wraps MaterialApp's builder in `ResponsiveFrame`, starts delivery, and opens Today on a notification tap.
- `app/lib/shell/app_shell.dart`: the tab lists are public (`shellTabs`, `shellTabsRomanian`), and there is no bottom bar when the frame shows side navigation.
- `app/lib/main.dart`: overrides `reminderNotificationsProvider` with `platformNotifications()`.
- `app/pubspec.yaml` and `pubspec.lock`: adds `flutter_local_notifications ^23.2.0` and `timezone ^0.11.2`.
- `app/lib/features/reminders/`:
  - `reminders_state.dart`: new `delivered()` and an updated header comment
  - `reminder_copy.dart`: new `deliveryNote`
  - `reminders_screen.dart`: the note uses `deliveryNote`
- **New storage key:** `nouri.notifications`. It is included in export and in delete-all like every `nouri.` key.
- `app/test/support/pump.dart`: `pumpRoute` takes an optional `size`.
- `app/analysis_options.yaml`: also excludes `windows/**`, `macos/**` and `linux/**` (written by `flutter analyze`). `app/.metadata` lists the new platforms.
- Android: `build.gradle.kts` (compileSdk at least 37, desugaring, comment on debug-key signing) and `AndroidManifest.xml` (two permissions, the plugin's receivers, label "Nouri").
- `.github/workflows/native.yml` is new. `ci.yml` and `pages.yml` are untouched.
- Commits before the merge of `claude/focused-hawking-xurfby` carry a `Co-Authored-By` line that CLAUDE.md now forbids. That rule arrived with the merge. Rewriting the pushed history needs a force-push, which was refused, so please squash this branch when merging. Later commits leave the line out.

## Blind spots (not verified)
- **Real devices:** no Android phone or emulator, no Windows PC and no Mac were used.
  - Never seen running: the permission dialog, a notification arriving, Doze delaying an inexact alarm, a tap opening Today, reboot rescheduling, and time-zone or daylight-saving moves.
  - CI proves only that each build compiles and that its process is still alive after 20 seconds.
- **The Linux notification popup itself:** the container has no notification daemon. Scheduling and storage were checked, but a popup was not.
- **The release job:** it has never run. It runs only on `main` and on tags, and creating releases with `github.token` is unproven until the first merge to `main`.
- **Windows unpackaged toasts:** these need the app's AUMID registration, which the plugin does at runtime. Whether a toast missed while the PC was asleep shows on wake is unknown.
- **Android reboot replays missed alarms.** The plugin's boot receiver reschedules past-due one-shot alarms, which then fire at once, so a dinner prompt could appear at breakfast after an overnight power-off. Also, `timeoutAfter` counts from when the notification is posted, not from its scheduled time. Fixing either needs native code (see open questions).
- **Screen readers:** the accessibility tree was checked, but no real screen reader was used.

## Open questions and proposals (nothing here is Daniel's to decide unless marked)
1. **Android boot replay** (above): a small custom boot receiver, or a patch, that drops one-shot reminders more than 2 hours past due. This is engineering, not Daniel's call.
2. **Keyboard focus ring:** the focus indicator in `NouriTap` is a slightly darker fill, probably under WCAG 2.4.11's 3:1. It needs a visible focus ring app-wide (design-system owner).
3. **Cook screen in a short window (1024x600):** the "Next step" button covers the timer chip (cook screen owner).
4. **Notification permission:** re-check it on resume (`areNotificationsEnabled`/`checkPermissions`) so turning it on later in system settings is noticed. Show a line on Reminders when it is off.
5. **Android icon:** a monochrome notification icon. The colour launcher icon shows as a white blob in the status bar.
6. **Notification actions:** "Same as usual / Photo / Later / Not today" from 0012 section 5. They need the plugin's action receiver and an engine path for each action.
7. **Desktop design:** a fuller desktop pass, such as two panes (plan list next to recipe) or Today with the week beside it, would need its own design A study. This phase gives a sound frame, not new screen compositions.
8. **Sheets on desktop:** the dimmed barrier covers only the column, so the navigation stays usable while a sheet is open; using it closes the sheet. This was left on purpose.
9. **Daniel, only when he wants it:** a native iPhone app still waits on the Apple Developer decision (directions.md "Waiting on Daniel" #5). Nothing else in this phase needs him.

# Phase 7: Platforms (report)

Branch `claude/phase-7-platforms`. Direction: 0002 "Platforms" (Daniel, 2026-12-16). Nouri should run on iPhone, Android and desktop (Windows, macOS, Linux), free and unpublished.

## Goal and done criteria
| # | Criterion | Status |
|---|---|---|
| 1 | Web: phone layout unchanged; tablet and desktop get a proper layout in design A's style | Done. Goldens at 390x844, 768x1024 and 1440x900; browser check at 9 sizes |
| 2 | Native builds: Android APK, Windows, Linux, macOS (unsigned), built by a separate workflow and uploaded as artifacts | Done. All four build and start on GitHub's runners, including this round's `NouriBootReceiver`, status-bar icon, plugin-version guard and Windows runtime DLLs (run 49919404784 at 183509f; CI run 49919404947 green) |
| 3 | Attach builds to a GitHub Release with the workflow's own token | Written, not yet run. It only runs on `main` and on `v*` tags (see blind spots) |
| 4 | Storage and notifications per platform, behind the existing interfaces; Health Connect as a stub | Done. Storage round-trip checked on Linux; notification logic covered by tests; Health Connect interface only |
| 5 | Format, analyze, engine and app tests, and the web walk all pass | Done: 452 app tests, 294 engine tests, walk of 76 steps with no console errors at phone, tablet (810x1080) and desktop (1280x720) sizes |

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
  - After that, every sync (app start and resume) reads whether notifications are allowed now, without asking (`isAllowed`: `areNotificationsEnabled` on Android, `checkPermissions` on iOS and macOS; Windows and Linux report true). So turning them on or off later in the system settings is noticed.
  - When they are off, the Reminders page says so as a fact and an offer (reminders still show on Today) and has an "Open notification settings" button (`_DeliveryNote` in `reminders_screen.dart`, `deliveryNote(allowed:)` in `reminder_copy.dart`).
  - A reminder that came due while notifications were off is cancelled and dropped from the delivery list, so it is never counted as shown, at that sync or a later one (`reminder_delivery.dart` step 1; found by the last review, with a test).
- **Android status-bar icon:** `res/drawable/ic_stat_nouri.xml`, the Today bowl as a white silhouette, kept from resource shrinking by `res/raw/keep.xml`.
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
| android | `nouri-android.apk` (31 MB). Signed with Nouri's fixed release key once the repository secrets exist, else the debug key (see section 6); no keystore in the repo. | `aapt` confirms `app.nouri.nouri`, label "Nouri", POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, the scheduled-notification receiver and `NouriBootReceiver` (and that the plugin's own boot receiver is absent). A first step fails if `flutter_local_notifications` in `pubspec.lock` is not 23.2.0 |
| linux | `nouri-x86_64.AppImage` and `nouri-linux-x64.tar.gz` (17 MB) | Runs under Xvfb for 20 s; screenshot uploaded |
| windows | `nouri-windows-setup.exe` (19 MB) and `nouri-windows-x64.zip` (19 MB), unsigned. Carries `msvcp140.dll`, `vcruntime140.dll` and `vcruntime140_1.dll` (copied from the runner), so it runs on a PC without the VC++ redistributable | `nouri.exe` still running after 20 s |
| macos | `nouri-macos.dmg` and `nouri-macos.zip` (25 MB), `Nouri.app` ad-hoc signed (Flutter's default "-" identity), not notarised. Sandboxed; it needs no network entitlement because the app makes no network calls | Binary still running after 20 s |

- The Android job installs the NDK first, with retries. The first run failed on a truncated NDK download on the runner.
- **Release job:** on `main` it replaces a `native-latest` pre-release; on `v*` tags it creates a pre-release (a re-run uploads with `--clobber` instead of failing). It uses only `github.token` with `contents: write`. The aim is that Daniel can download the APK on his phone from the Releases page without signing in.
  - Runs on `main` and on tags are never cancelled part-way (`cancel-in-progress` is false there), because a cancel between deleting and recreating `native-latest` would leave no release. Other branches still cancel older runs.
  - The release notes say how to open each build: on macOS 15 and later right-click › Open no longer bypasses Gatekeeper, so they point to Privacy & Security › Open Anyway.
- **Runtime needs:** Linux needs GTK 3 and, for reminders, a running notification service (any common desktop has both). Since round 3 it is built on Ubuntu 22.04 and checked to need glibc 2.35 or older. Windows needs nothing extra. macOS needs 12.0 or later.
- **iOS project:** not built. `ios/Runner/AppDelegate.swift` sets the `UNUserNotificationCenter` delegate, as the plugin's iOS setup asks, so a future iPhone build hears taps and shows reminders while open.
- Platform folders were generated with `flutter create --platforms=linux,windows,macos`.
- Window title is "Nouri" and the default window is 1280x860. The Android label is "Nouri".

### 6. Round 3: one download per platform that works on the first try (2026-12-17)
Daniel's real test (Windows 11, Romanian locale): he double-clicked `nouri.exe` inside `nouri-windows-x64.zip` without extracting it, and Windows said "flutter_windows.dll was not found". The zip was complete; Windows simply cannot load the DLLs from inside a zip. Each platform now has one file that cannot fail that way. The zip and tar.gz stay as "advanced" downloads.

| Platform | First-try download | What CI checks on every run |
|---|---|---|
| Windows | `nouri-windows-setup.exe`. Inno Setup (`app/windows/installer/nouri.iss`), installs per user into `%LOCALAPPDATA%\Programs\Nouri` with no administrator prompt. Adds a Start-menu shortcut, an optional desktop shortcut, an uninstaller and Nouri's icon, and ends with "Launch Nouri" | Silent install; checks `nouri.exe`, `flutter_windows.dll`, `vcruntime140.dll`, `data\app.so` and the Start-menu shortcut. Starts the **installed** app and checks it is still running after 20 s, then a silent uninstall removes it. `dumpbin` reads every exe's and dll's imports, and any Visual C++ runtime DLL they need is bundled |
| Linux | `nouri-x86_64.AppImage` (`app/linux/packaging/`), built on Ubuntu 22.04 | The newest glibc symbol used must be 2.35 or older. appimagetool is pinned to 1.9.0 by sha256. The AppImage is started (through FUSE when the runner allows it) and must still be running after 20 s |
| macOS | `nouri-macos.dmg`, with an Applications link to drag onto | Mounted read-only; Nouri is started from the image and must still be running after 20 s. Creating and unmounting the image is retried, because the runners sometimes report "Resource busy" |
| Android | `nouri-android.apk`, already one file | `apksigner` certificate check. With the release key in the secrets, a different key fails the build (expected SHA-256 `82403a93…a4e9c7`) |

- **Zip (advanced):** files now sit in a `Nouri` folder with `CITESTE-MA - README.txt` (EN and RO): extract first, then More info › Run anyway.
- **One Windows identity:** `windows/runner/main.cpp` sets the AppUserModelID `App.Nouri.Nouri` whichever way Nouri is started, so it has one taskbar group and the same identity as its notifications. The Start shortcut also carries the toast activator, so clicking a reminder can start Nouri when it is closed.
- **Uninstall:** a running Nouri is closed and the notification registry keys are removed. The person's data under `%APPDATA%` is kept, so a reinstall still has it.
- **Android signing:**
  - The runner's debug key is new on every CI run. So until now no APK could update an earlier one: Android refuses, and uninstalling first deletes the data.
  - `build.gradle.kts` now signs with Nouri's fixed release key when `android/key.properties` exists. CI writes that file from two repository secrets, `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD`.
  - Without the secrets, CI falls back to the debug key: a warning on `main` and branches, an error on `v*` tags. The release text then says plainly that the APK cannot update an earlier one.
  - The build number is the workflow run number, so each APK is newer than the last.
  - The key was generated in this session (PKCS12, RSA 4096, alias `nouri`, CN=Nouri, valid 100 years). It is kept only in `android-signing-key/`, which is excluded from git. **It needs Daniel to add the two secrets** (steps in the round-3 hand-off to the orchestrator).
- **Release text** (`.github/release-notes.md`, filled in by the release job): for each platform, which file to download and the first-run steps, with a Romanian line.
  - It names the installer first and the zip as "advanced".
  - It covers the browser download warnings (Edge, Chrome), SmartScreen's Run anyway, Android's "install unknown apps" and Play Protect.
  - It explains the one-time uninstall when moving from a temporary-key APK to Nouri's own key.
  - It covers Gatekeeper on macOS 14 and on macOS 15+, and the Linux versions the AppImage runs on.
- **Icons:** Nouri's "N" icon on Android, macOS, Windows (`.ico`, 7 sizes) and Linux. These were Flutter's placeholders before. `tool/render_app_icons.mjs` renders them all, and the web icons came out byte-identical.
- **Independent review:** three reviewers, one each for Windows, Linux/macOS and Android/release. They found no blocker; every finding is fixed (commit 4ca63f7):
  - the glibc floor;
  - the one-time key switch;
  - browser warnings;
  - the macOS image flake;
  - the AppUserModelID;
  - uninstall clean-up;
  - finding ISCC;
  - checking the runtime DLLs;
  - the wording.

  The first CI run then caught a bug they missed: the certificate check read the label instead of the digest. It is fixed in 368d360.

- **Round 3 checks:** Native builds run 50021914941 at ebca2e9 is green on all four jobs; CI run 50021915045 is green. Evidence from the job logs:
  - **Windows:** the installer was built with the runner's own Inno Setup 6. It installed silently, the installed Nouri was still running after 20 s, and the uninstall removed it. Its imports are exactly the three runtime DLLs that ship.
  - **Linux:** needs glibc 2.34. appimagetool 1.9.0 passed its sha256 check. The AppImage was started directly through FUSE, the way a person starts it, and was still running after 20 s.
  - **macOS:** the dmg was created, mounted and Nouri started from it.
  - **Android:** the certificate was read correctly. It is the debug key for now, because the secrets are not set.
  - The release job runs only on `main` and tags. Its text was rendered locally from `.github/release-notes.md`; it has not run in CI yet.
- **Round 3 blind spots:**
  - No real Windows PC: SmartScreen, Edge's download warning and the Romanian Windows wording are from documentation and reviewers, not seen.
  - No phone: the install, Play Protect, and the "App not installed" refusal when the key changes.
  - No Mac: Gatekeeper's Open Anyway on the dmg.
  - The fixed key has signed nothing yet: it waits on the secrets.

### 7. Round 4: key custody, protected signing, pinned supply chain (2026-12-17)
**Key custody: option (b), Daniel makes the key on his own PC.**

Why (b):
- The key I generated in round 3 was made on cloud infrastructure and existed only in an ephemeral container. Handing it to Daniel would have meant copying secrets out of an app session.
- Windows 11's built-in PowerShell can make a suitable key with no Java or Android Studio. CI now proves this end to end (below).
- The round-3 key was shredded and never signed anything.

How it works:
- `tool/new-android-key.ps1` makes an RSA 4096 key with a self-signed certificate (CN=Nouri, 100 years), exported as AES-256 PKCS#12 into `%LOCALAPPDATA%\Nouri Android key`, which OneDrive does not sync.
- It walks Daniel through saving three values, one at a time on the clipboard. Each goes into his password manager and into the `android-release` environment:
  - the key, as the secret `ANDROID_KEYSTORE_BASE64`;
  - its password, as the secret `ANDROID_KEYSTORE_PASSWORD`;
  - the certificate fingerprint, as the variable `ANDROID_CERT_SHA256`.
- The key and the password are marked so Windows keeps them out of clipboard history and the cloud clipboard. The clipboard is cleared at the end, even when the script is stopped.
- It refuses to overwrite an existing key, and explains how to restart an unfinished run.

**End-to-end proof** (`.github/workflows/android-key-script.yml`):
- A Windows runner treats the script as a downloaded file (Mark of the Web) and runs it with Windows PowerShell 5.1, exactly as Daniel will.
- Java reads the key file. Its fingerprint equals the one the script printed, and the private key is gone from Windows.
- An Ubuntu runner then builds Nouri through the release build's own scripts (`tool/ci/android-signing-key.sh`, `tool/ci/android-check-signature.sh`). The APK's certificate equals the fingerprint the Windows script printed (run 50027162857).
- Windows gives the key a generated alias (for example `te-88217f3a-...`), not "nouri", so the alias is read from the file.

**Protected signing:**
- The Android job uses the `android-release` environment only on `main` and `v*` tags. Its deployment rule, which Daniel sets, admits only those refs.
- Other branches and manual runs of other refs get no environment, so no key: they build with the debug key.
- Once the fingerprint variable exists, a build on `main` without the key fails rather than publish a debug-signed APK. A `v*` tag always needs the key.
- The key file and `key.properties` are removed in an `always()` step.

**Supply chain:**
- All actions in `native.yml`, `android-key-script.yml`, `ci.yml` and `pages.yml` are pinned to commit SHAs, with the version in a comment. Checkouts keep no credentials.
- Dependabot (github-actions) targets the integration branch, grouped, with a 7-day cooldown. It reads its config from `main`, so it takes effect once promoted.
- The AppImage runtime is pinned to type2-runtime release `20251108` by sha256 (`--runtime-file`), and appimagetool to 1.9.0 by sha256.
- Inno Setup's version is read from its uninstall entry and logged, and must be 6.3 or newer. The Chocolatey fallback is pinned to 6.7.1, the version the runner image had (CI log).
- The release carries `SHA256SUMS.txt`. Its text says how to check a file and that this proves integrity, not origin.

**Also in this round:**
- The installer's version is `0.1.0.<run number>`.
- Uninstall removes the PushNotifications backup key.
- The Linux desktop entry is named after the app id (`app.nouri.nouri`). AppRun offers `--add-to-menu` / `--remove-from-menu`, with the Exec path escaped per the Desktop Entry spec (tested with spaces, diacritics and `& | % $ " \``).
- The Android RO line follows the actual signing state.
- Romanian Windows labels are hedged, since the formal „Rulați oricum” is unverified.

**Reviews:** two independent review rounds (security and first run, then three refute-first reviewers). Every finding is fixed, apart from those listed below.

**Round 4 checks:**
- Native builds run 50030955342 at 64c028a: green on all four jobs.
  - Windows: Inno Setup 6.7.1 from the runner image; installed, ran and uninstalled.
  - Linux: appimagetool and runtime both pass their sha256 checks. The AppImage started through FUSE, and the menu entry was added, validated and removed.
- CI run 50030955349: green.
- Android key script run 50030955365: green.
  - The script was run as a downloaded file (Zone.Identifier ZoneId=3) into `%LOCALAPPDATA%\Nouri Android key`.
  - A second run was refused.
  - Java's fingerprint equals the script's (6037e92a...f4cd), and the private key file is gone from `%APPDATA%\Microsoft\Crypto\Keys`.
  - Gradle signed Nouri with the Windows-made key; the result was `fixed`.
- Local tests (this session):
  - every branch of the signing script: no key on a branch / on main before and after setup / on a tag, key without fingerprint, wrong password (keytool's message shown), base64 pasted with line breaks;
  - the AppRun menu entry on awkward paths, checked with desktop-file-validate and decoded back to the exact path.

**Round 4 blind spots:**
- Not run on a real Windows 11 client: the interactive part of the key script (generated password, clipboard, Enter prompts), whether the clipboard-history exclusion actually works, and OneDrive or Smart App Control on Daniel's PC.
- The `android-release` environment does not exist yet, so the environment path on `main` (secrets, variable, deployment rule) is unproven until Daniel's first signed build.
- The actions run on Node 20 and are being forced onto Node 24 (a GitHub deprecation warning). Dependabot will propose the newer majors.

**A slow or missing platform no longer blocks the release.**
- What happened: run 50024870738 on `main` (56e3df5) published nothing. Its macOS job never got a runner and was cancelled after 15 minutes, and the release needed all four jobs. The next run (abf084a) published normally.
- The release job now runs unless the run itself was cancelled, provided at least one platform built.
- It downloads only the successful jobs' artifacts, one by one, so nothing from a failed job is published.
- For a platform that did not build, it carries over that platform's files from the previous `native-latest`. The notes say which build they come from (`{BUILD_NOTES}` in `.github/release-notes.md`), or that this build has none.
- A carried-over APK keeps the previous notes' signing statement.
- A `v*` tag still needs every platform.
- The logic is in `tool/ci/publish-native-release.sh`, tested here with a stand-in `gh` in five cases: macOS never ran, two platforms failed with one having nothing to carry over, a "successful" job missing a file, a tag with a failed platform, and all four succeeded.
- It runs for real only on `main`.

**native-latest lost and restored (2026-12-17):**
- What went wrong: the old publish step deleted `native-latest` and its tag, then re-created them. In run 50032821843 (3366ad1) GitHub refused the re-create with HTTP 403. The evidence fits the workflow token not being allowed to create a ref to a commit whose workflow files changed: 3366ad1 changed four, while abf084a, which published fine, changed none. That left no release.
- Fix (8c2bebd): CI never creates, moves or deletes a tag and never deletes a release.
  - It uploads with `--clobber`, then removes files this build doesn't have, then rewrites the notes.
  - A missing release is created only on an existing tag (`--verify-tag`).
- Half an Android setup (one secret without the other) now fails the build (925a156).
- Restored: Daniel re-created the release in the GitHub UI (tag on b9678c6), and the orchestrator re-ran the failed jobs of run 50036410017.
  - That re-run updated the release in place with the workflow token: 8 files, notes from commit b9678c6.
  - The orchestrator independently checked SHA256SUMS and the APK's v2 signature: certificate SHA-256 `b23a3b148fd47fdb1134c8932bb9cb8616c630090be69b334441a632e0a4e105`.
- **Daniel's key:** this is the first APK signed with his key, made on his PC with `tool/new-android-key.ps1` (alias `te-d0b97a58-…`). It matches his `ANDROID_CERT_SHA256`.
- Still to watch: the first update triggered by an ordinary push to `main`. It uses the same token and steps as the successful re-run.

### 8. Audit pre-pass items (2026-12-17; docs/audit/prepass.md section 6)

**A11Y-2: the emergency screen showed the sidebar on tablet and desktop (7abb9fd).**
- Cause: the frame read the router's base path, which is still the page underneath once `/emergency` is pushed on top of it.
- Fix: the frame reads the top route (`_topPath`, which knows about pushed routes) and hides navigation while the emergency hold stands (`emergencyHold`, from `emergencyHoldProvider` in `app.dart`). 0003 tightened: nothing on that screen leads away from it.
- Tests: `test/shell/responsive_test.dart`, at tablet and desktop: start on `/chat`, raise the hold, and expect the emergency screen with no sidebar or rail. Both fail without the fix.

**Desktop water count: the walk's fault, not the app's (7150444).**
- What failed: at desktop size the walk's "One more glass" clicks landed on the "Lunch added" toast (598x44 at y=570), which covered the button. The walk's check for a covered target only looked at other buttons.
- A probe in the browser stored 4 clicks as 4 glasses, and the count survived reloads.
- Fix in `tool/web_walk.mjs`: before a click it finds the topmost element at the target's centre; if that is not the target (or inside it), it waits up to 4 s for it to clear.
- Walks: phone, desktop, and phone with 4x CPU throttling, 86 steps each, no console errors.

**BC-9: "Later" and "Not today" on the notification (e126e06; review fixes f5163be and ba67d39).**
- Behaviour (0012 section 5, "Actions work from the notification"): a check-in notification has two buttons, the same words as the banner. "Later" counts as an answer and nothing else. "Not today" quiets the rest of that check-in's day and records a rest day, as the banner does. Pressed after midnight on a late check-in, that is the evening's day, not the new one (now written in 0012). Neither opens the app. A welcome-back message has no buttons. The notification text stays generic (0015 #7): the buttons add no numbers or food.
- Per platform:
  - Android: `AndroidNotificationAction`s handled in a background isolate (`nouriNotificationBackgroundAnswer`, `ActionBroadcastReceiver` in the manifest; the Native builds job checks the APK for it). This happens even while Nouri is open. A "Not today" withdraws the day's remaining notifications at once. The answer is written under its own key (`nouriAnswer.<time>.<action>`). If Nouri is running, a port tells it, and it syncs at once. Only syncs take answers from the store, one at a time, each with the time it was pressed.
  - iOS and macOS: a `capture` notification category with the two actions.
  - Windows: toast buttons whose launch arguments carry `<action>:<reminder>`.
  - Linux: actions on the notification while the app runs.
- In the app (`reminder_delivery.dart`): the answers left in the background are read first, then the notifications that arrived are recorded as shown, then every answer is applied at the time it was pressed, and only then are prompts past their 2 hours settled. A check-in withdrawn by an earlier "Not today" on its day is not counted as shown, so it cannot count as ignored.
- Engine: `answeredPrompt(reminder, at)` makes the prompt a button was pressed on count as answered even when the app hears of it after its 2 hours or after the banner settled it as ignored (Doze can post late; a press while closed is read only when Nouri opens). A due check-in not yet recorded as shown (Linux shows it while Nouri runs) is recorded at its time as answered. `notToday` takes the reminder for the same reason.
- Stored: the answers sit outside the `nouri.` records (the record store keeps a cache that cannot see another isolate's writes). They live until the next sync. "Delete all my data" removes them, and the answers held in memory too (`ReminderDelivery.forgetAnswers`). `nouri.notifications` gains `detailsVersion`, so check-ins scheduled before this update are set again once, with buttons.
- "Photo" and "Same as usual" are not built: each needs the app open with a picture or a stored usual meal, which is a later step for the reminders owner.
- Tests: 15 delivery tests in `test/platform/reminder_delivery_test.dart`, covering:
  - which notifications get buttons, and each platform's way of reporting a press;
  - "Later" and "Not today" pressed while Nouri runs and while it is closed;
  - the withdrawn check-in that is not counted;
  - an answer read after its prompt was settled;
  - the background handler's per-key store;
  - the one-time reschedule;
  - the port signal, delete-all with pending answers, and the quiet day.

  There are 4 engine tests as well. Removing each review fix makes its test fail (checked).
- An adversarial review of e126e06 found 2 high, 3 medium and 3 low issues. All are fixed in f5163be:
  - "Not today" while closed counted the withdrawn check-ins as ignored;
  - the banner's settle could lose a "Later";
  - Android presses reached a running app only at the next sync;
  - delete-all and the export missed the stored answers;
  - old check-ins had no buttons;
  - the 2-hour limit was applied to late answers;
  - concurrent presses could overwrite each other;
  - "Not today" after midnight: the day is now the check-in's (see above).
- A second review, of f5163be, found 3 low issues and 3 nits. Fixed in ba67d39:
  - the port and a sync could both take one answer;
  - a Linux answer to an unrecorded check-in did nothing;
  - delete-all kept answers held in memory;
  - the midnight day.

  Not fixed: answers stored under e126e06's old key are never read. That build was never on `main`, so no install has them.
- Not seen on a device: every button on every platform. Android's background isolate, the port and the per-key store are tested here with in-memory stand-ins only.

**A11Y-14: desktop and tablet Tab order, and the double stop on Today (7840888; review fixes f4f8fd6 and 8f030d1).**
- Decided: the navigation first (Add, then the four tabs), then the page, then round again. This is the reading order (WCAG 2.4.3), like a web page.
  - No "Skip to content": the navigation is five stops, and Shift+Tab reaches the page's end at once. The reasons are in `responsive_frame.dart`.
  - The navigation is one `FocusTraversalGroup`.
  - A newly opened page has focus on its route, not on a control. The first Tab from there goes to Add.
  - The exception: when the page was just chosen in the navigation by keyboard, Tab goes on into it.
- The double stop that opened `/chat`: it was not two focus nodes. The Tell Nouri bar floats over Today's list, and Flutter sorted it among the list's controls by its position on screen. Each Tab scrolls the list under the fixed bar, so the bar came round twice (bar, Water card, bar).
  - Fix: the list is its own traversal group (`_ListUnderBar` in `today_screen.dart`, a phase 3 file, a 23-line change). The bar is now one stop, after the list, also on the phone.
- An adversarial review found 2 medium and 1 low issue in the first commit. All are fixed:
  - Past a sheet's last control, Tab went to the sidebar behind the scrim. Sheets and dialogs now keep Tab and Shift+Tab in a closed loop.
  - A sheet opened by its address (a reload) left focus on the page under it. Tab now goes into the sheet.
  - After choosing a page in the sidebar by keyboard, Tab went back to Add. It now goes into the page, and a page then chosen by mouse starts at the top again.
- Tests: `responsive_test.dart` covers the order at desktop and tablet sizes, Shift+Tab, a sheet's loop, sheets opened by address, and keyboard versus mouse choice. `tell_nouri_focus_test.dart` checks one bar stop per round, on phone and desktop. Each fails without its fix (checked).
- Probe (Playwright, demo build, 1440x900, 25 Tabs on Today):
  - before: `/chat` came up at steps 7 and 9;
  - after: the sidebar, then the page, `/chat` once, then the sidebar again.
- Seen, left to their owners (they predate this phase):
  - On a second round, Tab skips controls at the top of a lazily built list that scrolled away, such as "Not today" on Today and the stores on Shop.
  - "Make a plan" can take focus under the floating bar (WCAG 2.4.11).
  - Owner: Today and Shop screens (phase 3).
- Not checked: a real screen reader, or a keyboard in a real browser beyond the Playwright probe.

### 9. Preview build at /nouri/preview/ (2026-12-17)

**Why.** Daniel wants to try the features still behind their flags. Publishing them conflicts with 0003 part 2.3 ("no approach ships before the safety rule it depends on"), which the family build enforces only by leaving the flags off. Phase 7 held the build and offered options. Daniel's typed decision was "Public preview link", recorded in docs/directions.md (2026-12-17) and in the note under 0003 part 2.3, with conditions.

**What it is.** `.github/workflows/pages.yml` builds a second web app at /nouri/preview/, beside the family app.
- Flags:
  - `NOURI_PREVIEW=true`;
  - `NOURI_CONDITIONS=depression,anxiety,autism,quittingSmoking,insomnia,chronicPainOrMeCfs,memoryProblems`;
  - no `NOURI_CUT_DOWN`.
- **Only what the engine already guards.** `inPreview` (engine `conditions/safety/readiness.dart`) allows an approach only if every safety rule it depends on is at least implemented in the engine. This is far weaker than `mayShip`, which the family build keeps.
  - **Left out today:**
    - alcohol: alcohol on insulin or a sulfonylurea (area 05 rule 7) is not written;
    - ADHD, binge eating and bipolar disorder: the binge-eating screen is not in the engine.
  - **Cut-down goals:** sweets, sweet drinks and fast food are also out (`cutDownInPreview`, same screen).
  - **Guarded:** a test checks that the list in `pages.yml` equals the engine's set.
- **Marked.** A thin banner on every screen ("Preview: features still being checked" / "Previzualizare: funcții încă în verificare").
  - It wraps the whole app, so it also covers setup, loading, failure and the emergency screen.
  - The screens below are given the size that is left, and screen readers hear the banner.
  - The page title and home-screen name are "Nouri preview".
  - `<meta name="robots" content="noindex, nofollow">` keeps it out of search engines (`tool/ci/mark-preview-web.sh`).
- **Its own storage.** Records are kept under `nouriPreview.`, which does not start with `nouri.`, so neither app reads, exports or deletes the other's records.
  - The export file is named `nouri-preview-export-<date>.json`.
  - No private price or recipe packs: Me hides the row and the loader refuses. The site's single localStorage quota (about 5 MB) is shared with the family app, and a pack can take 3.7M characters of it.
  - Flutter 3.50's service worker is a stub that removes itself, so it controls neither page.
- **Gates.** Every 0003 gate, the eating-disorder and binge gates, consent, self-report and the safety pause are unchanged. None reads a flag (checked by review).
- **The family build is unchanged.**
  - Its command is unchanged.
  - Its bundle holds no preview file or word (source map, grep).
  - With the storage change alone its main.dart.js was byte-identical. The banner's import only renumbers dart2js's minified names: a conditional import keyed on the define would avoid that, but Flutter's web build ignores defines for imports.
- **Guards.**
  - `packages/engine/test/workflows_test.dart` parses the YAML:
    - the family build step passes no define;
    - a preview flag appears only in the step that also has `NOURI_PREVIEW=true`, `--base-href /nouri/preview/` and its own `--output`;
    - no other workflow passes any preview flag;
    - the preview is marked and privacy-checked.
  - `app/test/features/conditions/conditions_build_test.dart`: the family step, the preview step, and the list against `inPreview`. Each guard fails when broken (checked).
- **Enforced at runtime too.** An independent check of Daniel's five conditions found the first guards only matched text: four edits to `pages.yml` passed them, namely a copy of the preview over the family output, a define spelled by a GitHub expression, one from a repository variable, and one from a define file. Two fixes:
  - **In the app.** The preview build cuts the flags down to what `inPreview` and `cutDownInPreview` allow, whatever the flags name (`conditionsForBuild`, `cutDownForBuild`). A local test build without `NOURI_PREVIEW` keeps every flagged approach.
  - **In the guards.**
    - The family command must be one exact string.
    - Build steps take no `${{ }}`, no variable, no define file and no `env`.
    - Only the preview's copy step writes into the family output.
    - The mark script must contain the noindex line.
    - Each of the four edits now fails the tests.
  - The preview also ignores bundled private packs.
- **Checks** (merged integration branch):
  - format, analyze, engine and app tests;
  - the family walk (`--no-demo`);
  - the preview walk (`--dir app/build/web/preview --base /nouri/preview/ --no-demo --key-prefix nouriPreview. --no-private-data`; without the private steps it still makes the plan 7 days long, as they do);
  - `check_private` on the preview alone and on both together;
  - a same-origin Playwright probe: banner only in the preview, separate records both ways, noindex, no Private data row in the preview, the Romanian banner, no console errors.
- **Reviews.**
  - Two adversarial reviews of the first version found: the 0003 conflict (now covered by Daniel's decision and the left-out list), the shared quota (now no packs) and the export name (fixed).
  - Option C, a manual Windows preview artifact, was built and reviewed but not chosen. It stays on a local branch, not pushed.
- **Not checked:** the deploy itself (it runs on `main` only), and the preview on a real iPhone home screen.

## Checks and results
- `dart format --set-exit-if-changed app/lib app/test packages/engine`: 0 changed.
- `flutter analyze --fatal-infos`: no issues.
- Engine `dart test`: 294 pass.
- App `flutter test` on the merged tree: 445 pass; 452 after the last review round (6 for the permission re-check, 1 for the off-while-due fix).
  - New tests: `test/platform/reminder_delivery_test.dart` (delivery, ids, permission, delete-all, hold, TTL, Linux timers, failures), `test/shell/responsive_test.dart` (breakpoints, navigation, column width, setup and emergency without navigation, resize keeps state, keyboard, semantics, short windows) and `test/shell/responsive_golden_test.dart` (15 goldens: Today, Plan, Me, Recipe and Add at three sizes).
- Before the merge, 20 older goldens failed. They fail identically on the untouched base commit b12bc9b, and the integration branch's newer goldens fixed them. None were caused by this phase.
- `node tool/web_walk.mjs --base /nouri/ --no-demo`: 76 steps, no console errors.
- **Completeness review (last round):** web build with `--base-href /nouri/`, served under `/nouri/`:
  - `web_walk.mjs --no-demo` at 390x844, at "Desktop Chrome" (1280x720) and at "iPad (gen 7)" (810x1080): 76 steps each, no console errors.
  - A Playwright load of `#/today`, `#/plan`, `#/me` and `#/me/reminders` at 390x844, 600x900, 768x1024, 1023x768, 1024x768, 1440x900, 2560x1440, 320x568 and 844x390 with no stored profile: every one lands on setup with no console error, no failed request and no horizontal scroll.
  - Format 0 changed, `flutter analyze --fatal-infos` clean, engine `dart analyze` clean, 452 app tests and 294 engine tests pass.
  - The Android, Windows, macOS and iOS changes of that round were not compiled here (no SDKs); `native.yml` was checked only as valid YAML.
- Browser check by the frame reviewer, at 390x844, 600x900, 768x1024, 1023x768, 1024x768, 1440x900, 2560x1440, 1024x600 and 844x390:
  - no console errors and no horizontal scroll
  - every nav item and Add work
  - Tab reaches the navigation
  - resizing keeps the page
  - Romanian labels
- CI on the merged branch: success. Native builds: all four succeed (run 49907566899, then run 49919404784 after the second round). The Android job confirms `NouriBootReceiver` in the APK manifest and plugin 23.2.0; the Windows zip carries `msvcp140.dll`, `vcruntime140.dll` and `vcruntime140_1.dll`, and `nouri.exe` was still running after 20 s.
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
  - `reminder_copy.dart`: new `deliveryNote`, with an `allowed` line for notifications that are off
  - `reminders_screen.dart`: the note uses `deliveryNote`, plus the "Open notification settings" button when they are off
- **New storage key:** `nouri.notifications`. It is included in export and in delete-all like every `nouri.` key.
- `app/test/support/pump.dart`: `pumpRoute` takes an optional `size`.
- `app/analysis_options.yaml`: also excludes `windows/**`, `macos/**` and `linux/**` (written by `flutter analyze`). `app/.metadata` lists the new platforms.
- Android: `build.gradle.kts` (compileSdk at least 37, desugaring, comment on debug-key signing), `AndroidManifest.xml` (two permissions, the plugin's scheduled-notification receiver, `NouriBootReceiver` in place of the plugin's boot receiver, label "Nouri") `app/src/main/java/com/dexterous/flutterlocalnotifications/NouriBootReceiver.java`, `res/drawable/ic_stat_nouri.xml` and `res/raw/keep.xml`.
- iOS: `ios/Runner/AppDelegate.swift` (notification delegate; not compiled).
- `.github/workflows/native.yml` is new. `ci.yml` and `pages.yml` are untouched.
- Audit pass (section 8):
  - `app/lib/features/today_log/today_screen.dart` (`_ListUnderBar`, A11Y-14)
  - `app/lib/features/chat_me/widgets/sheets.dart` (delete-all drops pending notification answers)
  - `app/lib/features/reminders/reminders_state.dart` (`answerAt`, `notTodayAt`, `delivered(settle:)`)
  - `packages/engine/lib/src/reminders.dart` (`answeredPrompt`, `notToday(reminder:)`)
  - `docs/decisions/0012-behaviour-change.md` (which day a notification's "Not today" quiets)
  - `app/android/app/src/main/AndroidManifest.xml` (`ActionBroadcastReceiver`)
- Commits before the merge of `claude/focused-hawking-xurfby` carry a `Co-Authored-By` line that CLAUDE.md now forbids. That rule arrived with the merge. Rewriting the pushed history needs a force-push, which was refused, so please squash this branch when merging. Later commits leave the line out.

## Blind spots (not verified)
- **Real devices:** no Android phone or emulator, no Windows PC and no Mac were used.
  - Never seen running: the permission dialog, a notification arriving, Doze delaying an inexact alarm, a tap opening Today, reboot rescheduling, and time-zone or daylight-saving moves.
  - CI proves only that each build compiles and that its process is still alive after 20 seconds.
- **The Linux notification popup itself:** the container has no notification daemon. Scheduling and storage were checked, but a popup was not.
- **This round's native changes compile but are unseen on devices:** Native builds run 49919404784 compiled `NouriBootReceiver.java`, the vector icon with `keep.xml`, and the Windows runtime DLL step. Still unproven: the receiver's behaviour after a real reboot, the icon in a real status bar, the zip on a clean PC, the `cancel-in-progress` expression on `main`, and the release job's `--clobber` fallback. The iOS `AppDelegate.swift` line has no build at all.
- **The Windows zip on a clean PC:** the runner already has the VC++ runtime, so the smoke test cannot show whether the copied DLLs are enough. Never tried on a PC without the redistributable.
- **macOS notifications from an ad-hoc signed app:** whether macOS shows the permission prompt and delivers notifications for an app that is not signed with a developer ID was not checked (no Mac).
- **The Android status-bar icon:** the Android CI job builds and inspects the APK but never launches it, so a missing icon (which makes `initialize` fail) would not be caught there.
- **The release job:** it has never run. It runs only on `main` and on tags, and creating releases with `github.token` is unproven until the first merge to `main`.
- **Windows unpackaged toasts:** these need the app's AUMID registration, which the plugin does at runtime. Whether a toast missed while the PC was asleep shows on wake is unknown.
- **Android reboot and update replay: handled by `NouriBootReceiver`, never run on a device.**
  - The problem: the plugin's `ScheduledNotificationBootReceiver` re-arms every cached one-shot alarm after a reboot or an app update, and Android fires past-due ones at once, so a dinner prompt could appear at breakfast after an overnight power-off.
  - The fix: `app/android/app/src/main/java/com/dexterous/flutterlocalnotifications/NouriBootReceiver.java` replaces the plugin's boot receiver in `AndroidManifest.xml` (same four actions, not exported). It drops from the plugin's cache every one-shot reminder more than 2 hours past due (0012's time-to-live), cancels any alarm still held for it, then calls the plugin's `rescheduleNotifications`. One past due by less than 2 hours is still delivered, straight away. An entry whose time cannot be read is kept, and if the cache cannot be read at all the plugin reschedules as before.
  - **It depends on plugin internals** (23.2.0): it sits in the plugin's Java package to call the package-private `removeNotificationFromCache` and `rescheduleNotifications`, and it reads the private `scheduled_notifications` cache (`scheduledDateTime` in `timeZoneName`, parsed as the plugin's `zonedScheduleNotification` does) with org.json, because Gson is not on the app's compile classpath. The Native builds workflow fails if the plugin version in `pubspec.lock` changes, so an upgrade forces a re-check.
  - Checked here: the class compiles with `javac` against stub Android classes, and a harness over a sample cache drops 13 h, 3 h (legacy epoch field) and 2 h 01 min late entries and keeps 90 min late, future, repeating, unparseable-time and unknown-zone entries. Not checked: the Gradle build (no Android SDK here; GitHub's Native builds job compiles it) and behaviour on a phone.
  - A dropped reminder still counts as "shown at its time" when the app next syncs (step 1 in `reminder_delivery.dart`), as it already did for a reminder the phone was off for. That only makes the "ignored in a row" pause come sooner, never later.
- **Android alarm that fires late while the phone runs (Doze, inexact batching): not handled.** The alarm's PendingIntent names the plugin's `ScheduledNotificationReceiver` class directly, and that receiver posts unconditionally. Skipping a late one needs a patched plugin (or a fork), not a manifest change. Inexact alarms are normally deferred by minutes, not hours, so this is a rare case. Also, `timeoutAfter` counts from when the notification is posted, not from its scheduled time, so a late post can stay up to 2 hours after it arrives unless the app syncs first.
- **Screen readers:** the accessibility tree was checked, but no real screen reader was used.

## Open questions and proposals (nothing here is Daniel's to decide unless marked)
1. **Android late delivery** (above): the reboot replay is handled by `NouriBootReceiver`. A reminder delayed more than 2 hours by Doze while the phone runs would still show; fixing it needs a patched `ScheduledNotificationReceiver`. When the plugin is upgraded, re-check `NouriBootReceiver` against the new source before changing the version guard in `native.yml`. This is engineering, not Daniel's call.
2. **Keyboard focus ring:** the focus indicator in `NouriTap` is a slightly darker fill, probably under WCAG 2.4.11's 3:1. It needs a visible focus ring app-wide (design-system owner).
3. **Cook screen in a short window (1024x600):** the "Next step" button covers the timer chip (cook screen owner).
4. **Notification permission re-check: done** (section 2). Not seen on a device.
5. **Android icon: done** (`ic_stat_nouri`). Not seen on a device.
6. **Notification actions:** "Later" and "Not today" are done (section 8). "Same as usual" and "Photo" from 0012 section 5 remain (reminders owner).
7. **Desktop design:** a fuller desktop pass, such as two panes (plan list next to recipe) or Today with the week beside it, would need its own design A study. This phase gives a sound frame, not new screen compositions.
8. **Sheets on desktop:** the dimmed barrier covers only the column, so the navigation stays usable while a sheet is open; using it closes the sheet. This was left on purpose.
9. **Linux glibc:** done in round 3. Built on `ubuntu-22.04`, and CI fails if the bundle needs a glibc newer than 2.35.
10. **"Call 112" on a desktop build (0003 owner):** the emergency button ignores `launchUrl`'s result. A desktop usually has no phone app for `tel:`, so the tap can do nothing with no message. The number stays visible on the button, but a line such as "Call 112 from any phone" when the link fails would be safer. This is the emergency screen's code, outside phase 7, so it is recorded, not changed.
11. **Romanian notification text:** the notification title and body, the channel name and the delivery notes are English only, like the rest of the reminder copy (localisation owner).
12. **An iOS compile check:** `flutter build ios --no-codesign` on the macOS runner is free and would catch iOS project errors before the Apple Developer decision. Not added, because the brief lists only Android, Windows, Linux and macOS (Native builds owner).
13. **Daniel, only when he wants it:** a native iPhone app still waits on the Apple Developer decision (directions.md "Waiting on Daniel" #5). Nothing else in this phase needs him.
14. **Done 2026-12-17.** ~~**Daniel (needs his GitHub account and PC; about 10 minutes):** create the `android-release` environment, run `tool/new-android-key.ps1`, and save its three values in his password manager and in the environment. The exact combined steps went to the orchestrator for "Waiting on Daniel". Until then every APK is debug-signed and cannot update the one before it.~~ His key signs every APK since run 50036410017.
15. **Data import:** Me › Export my data writes a backup, but nothing reads one back. The one-time key switch, or any reinstall on Android, loses the phone's data. An import is the fix (data and privacy owner, 0003 part 6).
16. **Android developer verification:** Google is rolling out a rule that sideloaded apps on certified Android phones must come from a verified developer, enforced in some countries from 2026 and everywhere from 2027 (from a reviewer's memory, not checked). It would need a free registration tied to this key's certificate, which is a Daniel account item. Check before 2027.
17. **Smart App Control:** Windows 11 PCs with Smart App Control on (clean installs) block unsigned programs with no "Run anyway". Daniel's PC is not in that state, but family PCs may be. The only fixes are code signing, which is paid, or turning Smart App Control off.
18. **Gradle wrapper checksum:** `gradle-wrapper.properties` has no `distributionSha256Sum`, so the Android release build downloads Gradle unverified. The checksum host (services.gradle.org) is blocked from this session. Add the published sha256 of gradle-9.5.0-all.zip (owner: native builds).
19. **Tag creation:** the environment admits any `v*` tag, so anyone who can push a tag could run a modified workflow with the key. Today only Daniel can push. Optional: a repository ruleset that limits `v*` tag creation to admins.
20. **Romanian SmartScreen labels:** check „Mai multe informații” and „Rulați oricum” against a Romanian Windows 11 screenshot (a free Microsoft evaluation VM with the ro-RO language pack would do).

# Combined audit checklist

A re-runnable checklist for the combined audit after phases 3–8 merge (Daniel, 2026-12-17: "After phases 3–8 are merged: one combined audit"). It was written by the audit pre-pass ([prepass.md](prepass.md)) from what it actually ran. Each item says what to check and the quickest way to check it. Tick it, or link the finding it produced.

Rules that apply to every item:
- A finding counts only when an independent stage reproduced it (CLAUDE.md "Proof"). Record unreproduced suspicions as blind spots, never as findings.
- Do not fix code that belongs to a running phase; record the finding with its owning area.
- Safety (0003) can be tightened, never loosened, by any fix.

## 0. Set-up (about 10 minutes)

- [ ] Flutter at the CI version (`.github/workflows/ci.yml`, currently 3.50.3). In a cloud container: `curl -sL https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_<ver>-stable.tar.xz | tar xJ -C /opt`, then `git config --global --add safe.directory /opt/flutter` and `flutter pub get` at the repo root.
- [ ] Three web builds, copied out of `app/build/web` after each one (each build overwrites it):
  - family: `flutter build web --release --no-web-resources-cdn` (what Pages ships, `.github/workflows/pages.yml`);
  - demo: add `--dart-define=NOURI_DEMO=true`;
  - conditions: add `--dart-define=NOURI_CONDITIONS=adhd,depression,alcohol,bingeEating,quittingSmoking` plus any wave-2 names.
- [ ] Any new compile-time flag a merged phase added: `grep -rn "fromEnvironment" app/lib` and build each one on and off.

## 1. Static checks

- [ ] `dart format --line-length 120 --set-exit-if-changed app/lib app/test packages/engine`
- [ ] `flutter analyze --fatal-infos` in `app/`; `dart analyze --fatal-infos` in `packages/engine/`
- [ ] `dart test` in `packages/engine/`; `flutter test` in `app/` (goldens included). Record the counts.
- [ ] No model ids in the repo: `git grep -nE "claude-(opus|sonnet|haiku|fable)|gpt-|gemini-[0-9]" -- ':!docs/directions.md'` (only allowed where a decision record quotes Daniel).
- [ ] No `Co-Authored-By` in new commits since the last audit: `git log <last-audit>..HEAD --format=%B | grep -i co-authored`.
- [ ] No personal data in requests to outside services: `git grep -n "fetch\|http\.\(get\|post\)\|Uri.parse(" app/lib server/` and read each call's payload.

## 2. Flow audit: every journey, both builds

Run the walk in both builds first; it already covers the main path with screenshots and fails on any console error:
- [ ] `node tool/web_walk.mjs --dir <demo build> --out-dir <dir>`
- [ ] `node tool/web_walk.mjs --dir <family build> --no-demo --out-dir <dir>`
- [ ] `node tool/web_check.mjs` (load check) and, with the Worker reachable, `tool/ai_walk.mjs` (phase 4).

Then the journeys the walk does not cover. Extend the walk where a check is stable. The pre-pass probes in `tool/audit/probes/` (README there) re-run each journey below in a few minutes, and each prints whether its finding in [prepass.md](prepass.md) is still open:

| Journey | Check | How |
|---|---|---|
| Setup | Every branch: Romanian and English, tu and dumneavoastră, under 16 (stops), 16–17, a positive SCOFF, eating-disorder history, numbers off, a medicine entered, a condition entered | Playwright through the semantics tree (copy `tool/web_walk.mjs` helpers); one run per branch |
| Setup | Back on every step keeps the answers; reload mid-setup keeps or restarts cleanly, never half-saved | reload after steps 3, 8 and 14 |
| Setup | Sign in at the start / save to an account at the end (phase 5) | both builds |
| Daily use | Every way to log: photo, usual, text, voice, "Not today"; each gives something back (0012) | walk + extra steps |
| Today and Me | Counted days, water, welcome back after a gap (fake the clock forward 3 and 14 days) | `page.clock` as the walk does |
| Plan and shopping | Plan length, swap, recipe, cook, list, stores, ticks, household prices and the hide switch, real food data (phase 3) and staples (3b) | walk + extra steps |
| Cutting down (phase 8) | Each habit goal from setup and from Me, its copy and its lapse flow | new steps |
| Emergency and safety | Every red-flag entry point in **each** build; 112 reachable from the family build; "I'm safe now"; no helpline other than 112 until 0003 part 2.2's phoning is recorded | `grep -rn "112\|helpline\|tel:" app/lib packages/engine/lib` + walk |
| Learn (phase 9) | The topic shelf shows only topics for what the person reported (0003, 0015: never inferred); study links open; RO and EN | new steps once the screens exist |
| Eating check-in (phase 4 round 3) | A typed signal opens the 4.4 check-in, numbers hide, and they come back only after the re-screen and one tap | demo build, typed chat |
| Conditions | Nothing condition-related in the family build; in the conditions build, consent gating, self-report only, every approach screen | build without the flag and search the semantics tree for condition words |
| Export | The downloaded JSON contains every stored key (compare with localStorage / IndexedDB dump) | walk download + `page.evaluate(() => ({...localStorage}))` |
| Delete all | Storage really empty afterwards and setup starts again | walk + storage dump after delete |
| Back-navigation | In-app Back and browser Back on every pushed screen; deep links to each route on a fresh profile | `page.goto(route)`, `page.goBack()` |

For each journey note: dead ends, broken back-navigation, lost state after reload, Romanian strings missing or in English, console errors.

## 3. Accessibility and layout

- [ ] Run `tool/audit/probes/a11y-layout/audit_walk.mjs` at 390×844, 320×568, 1440×900 and 2× text (`--width/--height`, `--audit out.json`); it is the walk with a per-step accessibility audit.
- [ ] The emergency screen after a **live** red flag (not a direct `/emergency` load) at 320×568, 360×640, 844×390, 1440×900 and 2× text: "I'm safe now" is reachable and no navigation is shown (pre-pass A11Y-1, A11Y-2).
- [ ] Labels: every control and meaningful image has a label in the semantics tree (`WALK_DEBUG=1` prints each screen's labels).
- [ ] Tap targets ≥ 48×48 logical px: measure `flt-semantics` node bounding boxes of tappable nodes on each screen; app tests with `meetsGuideline(androidTapTargetGuideline)` where they exist.
- [ ] Contrast: compute WCAG ratios for every text/background token pair in `app/lib/design/` (body ≥ 4.5:1, large text and UI ≥ 3:1), light and dark.
- [ ] Text scaling 200%: widget tests with `MediaQuery(textScaler: TextScaler.linear(2))` per screen, looking for overflow errors; on the web, check what the build does with browser zoom.
- [ ] Narrow 320×568 and wide 1440×900 (phase 7 desktop layout): screenshot every main screen; no overflow stripes, nothing unreachable.
- [ ] Keyboard only at desktop width: Tab order, visible focus, Enter/Space activate.
- [ ] Native platforms (phase 7): the native workflow's last run is green and native-latest has every asset; what was not run on a real device is a blind spot.

## 4. Behaviour-science audit

For every screen and every behaviour decision (list them from `app/lib/features/**` and `packages/engine/lib/src/**`):
- [ ] It cites its behaviour evidence (research/behaviour/ file + reference or solution id, or 0012 section), or says plainly that none exists (ground rule, docs/decisions/README.md).
- [ ] The cited evidence says what the code does: open the research file at the reference; check direction, population and grade; flag overstated grades.
- [ ] Copy in English **and** Romanian has no guilt, shame, streak threat, "missed", "failed", "cheat", "compensate", "burn it off", red-X language (`grep -rniE "streak|miss|fail|cheat|compens|burn|should have|ai ratat|ai uitat" app/lib packages/engine/lib`).
- [ ] 0003 holds: the numbers gate (under 18, positive SCOFF, eating-disorder history) hides numbers everywhere, including new phases' screens; no diagnosis or condition inferred; never change medicines; red flags route to the emergency screen; only 112 until helplines are phoned; condition approaches only with consent and self-report.
- [ ] Every promise in copy has code behind it: "In use now", "still runs", "until tomorrow", "this week", "Saved", "Heard you say". Follow each one to the state it claims (pre-pass B4, BPS-2, BPS-3, BC-5, FSD-2, FSD-3).
- [ ] The setup flow cannot be completed with a required safety answer missing (birth date, eating questions, pregnancy when asked), including through browser history and typed addresses (pre-pass FSD-1).
- [ ] The earlier audits' open items (docs/audits/behaviour-v2.md, docs/audit/prepass.md): re-check each still-open id; close or carry forward.

## 5. Report

- [ ] Findings with severity (must / should / could), evidence (file:line, script, screenshot), owning area and proposed fix, each verified by an independent stage.
- [ ] Blind spots named: what could not be run (real iPhone Safari and VoiceOver, real Android/desktop devices, the model's live answers, Romanian read by a native speaker).

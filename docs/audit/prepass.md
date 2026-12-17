# Audit pre-pass: merged work, 2026-12-17

- **Why:** Daniel, 2026-12-17, "More work in parallel": an audit pre-pass over what is already merged, so the combined audit after phases 3–8 is shorter (docs/directions.md).
- **What was audited:** the integration branch `claude/focused-hawking-xurfby` at 10809ed: phases 1–2, phase 4 rounds 1–2, phase 6 (conditions, behind `NOURI_CONDITIONS`) and phase 7 (platforms). The unmerged branches of phases 3, 3b, 4 round 3, 5, 6b, 8 and 9 were not audited.
- **How:** three release web builds (family, demo, conditions) served locally and driven through the accessibility tree with Playwright. There were five independent finders: flow A (setup, daily use, Today, Me), flow B (plan, shop, emergency, export and delete, conditions), accessibility and layout, and two behaviour-science passes (core screens; plan, safety, AI and conditions). **Every finding below was re-checked by a separate verifier** that re-read the code and re-ran its own reproduction, with "refuted" as the default when it could not reproduce. Each verifier also corrected severity and fix; the verifier's severity is used here. 57 raw findings went in; after merging duplicates, 49 are listed. None was refuted; 10 were corrected (marked *corrected*).
- **Measured against:** CLAUDE.md, docs/directions.md, 0002, 0003, 0011, 0012, 0013, 0015, research/behaviour/ (README, 01–05, gaps, conditions/), WCAG 2.2 AA, and the open items of [docs/audits/behaviour-v2.md](../audits/behaviour-v2.md).
- **Merged in afterwards:** before this report, the integration branch gained phase 4 round 3 (d63aeaf, 584e600, 1db0552) and phase 9 Learn content (2d2c65b). These were not audited. Line numbers below are as of 10809ed, so some in `router.dart`, `me_screen.dart`, `safety_state.dart` and `typed_chat_view.dart` have since moved. Findings in files they touched were re-checked by grep: BPS-2, BPS-4 and BPS-14 are still open (notes below). All checks in §4 were re-run on the merged tree.
- **Re-run it:** [checklist.md](checklist.md) is the checklist for the combined audit. The probe scripts named below are in [tool/audit/probes/](../../tool/audit/probes/README.md).

**Severity** (as in the v2 audit): **must** = breaks 0003 or an accepted decision, tells the person something untrue, loses data, a dead end, or an accessibility failure that blocks use. **should** = a clear gap against evidence, design or WCAG. **could** = polish.

**Owning area** says who fixes it. Several merged files are being changed right now by running phases: `router.dart` (3, 3b, 4, 5, 8, 9), `onboarding/profile_state.dart` and `steps/health_steps.dart` (3, 4, 5, 8, 9), `steps/goal_steps.dart` (5), `today_log/today_log_state.dart` and `today_screen.dart` (3, 3b, 8), `plan_recipe/plan_state.dart` and `cook_screen.dart` (3, 3b), `chat_me/emergency_screen.dart` and `safe_screen.dart` (8). Fixes there are listed rather than made here, so they are done once, after the merge, by the orchestrator or by the phase that owns the file.

---

## 1. Status in short

The baseline is green: format, both analyzers, the engine and app tests (3225 and 682 on the merged tree at 1db0552), and both walks (demo 86 steps, family 76, no console errors). The findings show three themes:

1. **Things the app says that are not true** (must): the setup reminders step says reminders cannot be sent; conditions screens say "In use now" for changes nothing applies; the depression approach promises a low-intake check that does not exist; the tu / dumneavoastră choice changes nothing.
2. **Safety and data paths with holes** (must): the under-16 block can be bypassed with the browser's back button; a weight-loss goal is offered without the binge-eating screen 0003 4.1 requires; on short phones and at 200% text the emergency screen cannot be left; on desktop the emergency screen shows a sidebar that does nothing; logs are stamped with fixed times, so a day can never count by usuals.
3. **Accessibility at scale** (must and should): 200% text breaks the main screens; there are no visible focus rings, missing headings, a switch announced twice, and fields named by their hints.

Fixed on this branch: **FSD-2** (the photo meal was lost if the app closed on the "Saved" screen).

---

## 2. Findings, must

### FSD-1. The under-16 block can be bypassed with the browser's back button; setup then completes with no birth date and numbers on. **Fixed on `claude/phase-5-sync` (slice S5b).**
- **Area:** phases-1-2 (onboarding). The fix touches `router.dart` and `goal_steps.dart`, which phases 5 and others are changing, so it lands after merge.
- **Evidence:** steps: enter 1/5/1990, go on to Sex, use in-app Back to the birth date, enter 1/5/2012. The screen "Nouri is for people 16 and over" appears and the profile is wiped. Pressing the browser back button 3–4 times returns to `#/setup/consent`; continuing reaches Done ("Numbers are on…") and Today. The stored `nouri.profile` has no `birthDate` and has a `completedOn`. Typing `#/setup/done` also skips every required step. Code: `about_steps.dart:163-169`, `router.dart:252-257` (any `/setup/*` opens while unfinished), `goal_steps.dart:309-311` (Done completes with no checks), `engine/profile/gates.dart:91,119-123` (a null age gives no numbers lock). Probe: `flow-setup-daily/s4.mjs family`.
- **Breaks:** 0002 #4 (minimum age 16) and 0003 part 5 (the under-18 numbers lock).
- **Fix:** `complete()` and Done send the person to the first unanswered required step (birth date missing or under 16, pregnancy when asked, eating questions, numbers). `_redirect` sends any later `/setup/*` back to the birth date while it is null. In `SafetyGates`, treat an unknown age like a minor (a tightening). The too-young screen replaces history. Add tests: `Profile.empty` with only `completedOn` never reaches Today, and a null age locks numbers.
- **Fixed (phase 5, S5b, 2026-12-17):** as proposed. `ProfileController.complete()` refuses without a birth date of 16 or over or a pregnancy answer where asked; "Start using Nouri" (`finishSetup`) opens the first unanswered required step (birth date, pregnancy, the eating questions unless answered or declined in this run, the numbers choice); `_redirect` sends every `/setup/*` after the birth date back to it while none is kept, and setup counts as done only with a birth date (`setupDoneProvider`); the too-young screen replaces its history entry (`Router.neglect`); `SafetyGates` adds `NumbersLock.ageUnknown` (numbers off, no deficit, one reminder). Tests: `packages/engine/test/profile_test.dart` (null age), `app/test/features/onboarding/setup_guard_test.dart` (only `completedOn`, typed `/setup/done`, Back after too-young, a full setup still ends), `tool/setup_guard_proof.mjs` (browser back ×4 and typed addresses in the default build). The probe `flow-setup-daily/s4.mjs family` now stops at `#/setup/birthDate` after each of the four browser backs. Details: docs/phases/phase-5-sync.md, "S5b account at setup".

### BC-1. A weight-loss goal is offered with no binge-eating screen, which 0003 part 4.1 says is always asked for weight goals
- **Area:** engine-shared (`packages/engine/lib/src/profile/gates.dart`), with copy in onboarding.
- **Evidence:** `gates.dart:123-133`: the deficit blocks are age, pregnancy, breastfeeding, body size and eating answers, and none is for the binge screen. `weightLossAllowed` (`:157`) is "no blocks", so `goal_steps.dart:39-42` offers "Lose body fat" to an adult with a negative SCOFF. 0003 line 73: "the eating-disorder history question and the binge-eating screen for weight goals are always asked". Probe: `behaviour-core/s2_gated.mjs`.
- **Fix:** add a deficit block (for example `bingeScreenMissing`) that withholds `loseWeight` until a binge-eating screen exists and has been answered. This tightens 0003, which is allowed. Choosing the screen itself (gaps S1) is a separate evidence decision. The reason text must not name a diagnosis. Engine test: a negative SCOFF plus "no" history still gives `weightLossAllowed == false` until the screen is answered.

### FSD-4 / BC-2. Every log gets a fixed time (snacks 13:40, the photo lunch 13:20), so usuals can never make a counted day (v2 A2 still open, now worse)
- **Area:** phases-1-2 (today_log). `today_log_state.dart` is being changed by phases 3 and 3b.
- **Evidence:** add a usual at 08:30 and another at 19:15. Both show "Snack · 13:40", the ring stays "0 of 7 days counted" under "A day counts when 2 meals are logged, any way…", and the stored occasions are `{'2026-12-16': 1}`. At 08:00 Today lists logs "at" 13:20 and 13:40. Code: `log_demo.dart:49-50,74-102` (every item is a const with `addTime`), `add_sheet.dart:50-56` (no re-stamp), `today_log_state.dart` `toMeal` (`LogDemo.lunchTime`), `reminders_state.dart:50-51` (occasions are a set of times). Probes: `flow-setup-daily/s9.mjs`, `s18.mjs`, `behaviour-core/s1_counted.mjs`.
- **Breaks:** 0012's counted day (≥2 eating occasions, any mode; 01 S1, 02 S1). The reminder rule "skipped when you have logged two meals" reads the same count.
- **Fix:** stamp each item and meal with the clock's `HH:mm` (`clockProvider`) when it is logged. Keep `LogDemo` times only for seeded demo days and goldens. Test: two usuals at 08:30 and 19:15 give "Second meal today, so today counts" and 1 of 7.

### BC-4. The setup Reminders step says "Nouri cannot send reminders yet", but reminders do arrive
- **Area:** phases-1-2 (`goal_steps.dart:247-252`, changed by phase 5 too).
- **Evidence:** the const note says "Nouri cannot send reminders yet: that needs a small server that is not built." But `reminder_banner.dart` shows due reminders on Today in every build, and `reminder_notifications.dart:179-190` delivers native notifications on Android, iOS, macOS and Windows. `reminder_copy.dart:75-90` `deliveryNote()` already has the true wording for each platform. Probe: `behaviour-core/s1_counted.mjs` (prints the step).
- **Fix:** use `deliveryNote(ref.watch(reminderNotificationsProvider))` on the setup step, as the Reminders page does. Add widget tests for the web and native wording.

### A11Y-1. The emergency screen does not scroll: on small phones, in landscape and at 200% text, "I'm safe now" is off screen, so the screen cannot be left
- **Area:** phases-1-2 (`chat_me/emergency_screen.dart:78-116`). Phase 8 is changing this file.
- **Evidence:** the screen is a `Column` with `Spacer` inside `Padding`, with no scroll view, and `PopScope(canPop: false)` blocks Back. At 360×640, after a live red flag and 6.5 s, only "Call 112" is in the tree; at 390×844, "I'm safe now" is there. The same happens at 320×568, 844×390 and 2× text. Probes: `a11y-layout/emerg.mjs`, `emerg2.mjs`.
- **Fix:** `LayoutBuilder` → `SingleChildScrollView` → `ConstrainedBox(minHeight)` → `IntrinsicHeight` (or `SliverFillRemaining(hasScrollBody: false)`). Keep the safe-button delay and the hold exactly as they are (0003 is not loosened). Widget tests at 360×640 and at text scale 2.0.

### A11Y-2. Tablet and desktop: after a live red flag, the emergency screen shows the sidebar or rail, and its controls do nothing
- **Area:** phase-7-platforms (`shell/responsive_frame.dart:183-187`).
- **Evidence:** at 1440×900, after a red flag typed in chat (demo build), the tree reads "Add a meal | Today | Plan | Shop | Me | Call 112". Clicking Shop or Today leaves the URL at `/emergency`. After a reload the navigation is gone. Cause: `app.dart:59-62` pushes `/emergency`, and the frame decides "standalone" from `currentConfiguration.uri`, which does not reflect pushed routes. `responsive_test.dart:153` only opens `/emergency` directly. Probes: `a11y-layout/emerg2.mjs`, `emerg3.mjs`.
- **Fix:** treat the page as standalone while `emergencyHoldProvider` is true, or read the top match's location. Add a responsive test that starts on `/chat`, raises the hold through the provider and expects no rail or sidebar.

### A11Y-4. At 200% text (WCAG 1.4.4), the main screens clip or break text
- **Area:** phases-1-2 (design widgets and plan/shop/today widgets).
- **Evidence:** with the root font at 32 px (Flutter web follows it), Plan's title breaks as "Yo/ur/pl/an", the day chips read "WE D / TH U" with the dates cut, the Shop till total is cut off, and quick-add names break mid-word. Code: `plan_recipe/widgets/day_strip.dart:36` (`height: 80`), `design/widgets/buttons.dart:96` (`maxLines: 1` in a fixed pill), `design/widgets/section_header.dart:72-75`. No `textScaler` handling exists anywhere in `lib/`. Probe: `a11y-layout/audit_walk.mjs` at 2×, and `screens.mjs`.
- **Fix:** use `minHeight`, not fixed heights (day chips, hero, chat header, totals bar). Let buttons and segments use 2 lines. Wrap a title's trailing control below it when it does not fit. Add widget tests at `TextScaler.linear(2)` for Today, Plan, Shop, Me and setup that fail on overflow.

### B4 / BPS-1. "How Nouri adapts to you" and the approach preview say "In use now" for changes that nothing applies
- **Area:** phase-6-conditions (wave 2 is running; findings only).
- **Evidence:** conditions build, ADHD reported, then Start. `/adapts` lists "Plans reach 1 to 3 days ahead · In use now", "Reminders are tied to events or alarms · In use now", "3 days out of 7 is enough… · In use now". The plan is still 7 days with three meals, and Today is unchanged. `approaches_state.dart:119-123` says that only `numbersShownProvider` and `reminderOfferCapProvider` consume the resolver, while `changeStatus` (`:220-263`) returns `inUse` from the engine state alone. Probes: `flowB/cond4.mjs`, `bps/probe3.mjs`.
- **Fix:** keep a list of the dimensions that have a consumer. Any other change shows "Not built yet", never "In use now". A test fails when a dimension shows `inUse` without a consumer. Do not switch a protective change off to fix the label.

### BPS-2. The depression approach promises "The low-intake check still runs", but no 0003 4.4 low-intake check exists
- **Area:** phase-6-conditions (`packages/engine/lib/src/conditions/approaches.dart:439-440`, EN and RO).
- **Evidence:** `readiness.dart:96-103` marks the check-in rule `appFlowBuilt: false`, and `check_in_triggers.dart:1-4` says the same. Nothing in `app/lib` checks intake, loss or fasting. The only check-in is a text-triggered chat notice in the demo build. A safety net is promised to a person with depression and is not there.
- **After the phase 4 round 3 merge:** `chat_me/eating_check_in_state.dart` now opens a 4.4 check-in from *typed* signals (purging, compensatory exercise and so on). Typing exists only in the demo build, and nothing checks low intake from the log, so the promise is still untrue in the family build. Re-checked by grep after the merge: `approaches.dart:439-440` is unchanged.
- **Fix:** drop the sentence, or gate it on readiness (show it only when the check-in flow is built). Point to the GP in plain copy meanwhile.

### BPS-5. The form of address (tu / dumneavoastră) changes nothing, and Romanian safety and conditions copy mixes both registers
- **Area:** phases-1-2 (`chat_me/me_state.dart` `Address`). The copy affected also lives in phase 4 (`typed_chat_view.dart`) and phase 6 (`conditions_copy.dart`).
- **Evidence:** `settings.address` is read only by the selector and its own example sentence (`me_screen.dart:172-183`, `about_steps.dart:45-55`). Conditions copy is always tu, while `red_flag_rules` headlines and the emergency screen are always dumneavoastră. The chat notice card mixes them on one card: "MERGI LA MEDIC CURÂND" and "Dacă se agravează, sună la 112" (tu) beside "Vă mulțumesc că mi-ați spus" (formal) (`typed_chat_view.dart:232,253`). 0011 #9 decides that the register is asked at setup and changeable. Probe: `bps/probe7.mjs`.
- **Fix:** either give the Romanian copy both forms, chosen by `settings.address` (safety copy and the chat notice first), or relabel the row honestly ("Applies when the Romanian text is reviewed") until then. Each card uses one register now.

### FSD-2. After a photo, the "Got it" screen said "Saved" and showed the meal "On today's card", but nothing was saved until "Back to Today" was tapped. **Fixed on this branch.**
- **Area:** phases-1-2 (`today_log/portion_screen.dart`, `learned_screen.dart`).
- **Evidence (before):** Photo → Take photo → That's right → Confirm. The Learned screen says "Saved: your bowl holds about 550 ml…" while `nouri.today` is null. Reopening the app shows an empty lunch and `bowlLearned` false. Probe: `flow-setup-daily/s12.mjs`.
- **Fix made:** Confirm on the Portion screen now saves the lunch and learns the bowl before the Learned screen opens. The "Lunch added…" line waits until the person leaves the Learned screen, so the toast does not cover "Not right? Change the size". A second Confirm after "Change the size" replaces the lunch and keeps the first observation line. New test: `today_log_test.dart` "the lunch is saved when the Learned screen says "Saved"". After the fix, the probe shows the lunch stored before leaving and still on Today after reopening. Both walks pass.

---

## 3. Findings, should and could

Columns: id · severity · area · finding · evidence · fix.

| Id | Sev. | Area | Finding | Evidence | Proposed fix |
|---|---|---|---|---|---|
| FSD-3 | should *corrected* | phases-1-2 | In the family build, Say it and Type it start pre-filled and match any substring of the demo phrase: typing "o" offers and logs a 2-egg omelette, and "măr" logs "Un iaurt și un măr". The cards are labelled "EXAMPLE ·" and Add is explicit, so it is not silent, but "Matched from your own recipes" and "Heard you say" are untrue. | `add_sheet.dart:24-28,62-66`; `log_demo.dart:80-102`; probes `flow-setup-daily/s7.mjs`, `s8.mjs` | Family build: empty fields, no match, the honest "can't read your own words yet" note. Demo: match a prefix of at least 3 characters. |
| BC-7 | should | phases-1-2 | In the family build a person cannot log their own food: only 3 example usuals or the example photo can be logged. | `add_sheet.dart:58-62,104-109`; `add_parts.dart:209-214` | "Add as typed": the text, the real time, no nutrients, marked "not analysed yet". Run the red-flag gate over the text before storing (TASK.md). |
| BC-3 | should *corrected* | phases-1-2 | A second photo log silently replaces the first lunch and still says "Lunch added". The photo is a labelled example. | `today_log_state.dart` `logLunch` and `confirm`; `chat_state.dart:180-184` | Pick the slot from the clock. If it is taken, add an entry or ask "Replace lunch?", never replace silently. |
| BC-8 | should | phases-1-2 | The photo's "Also on the tray" ticks change the preview ("On today's card") but are not kept: `LoggedMeal` has no sides. | `today_log_state.dart` `toMeal`; `learned_screen.dart` preview | Keep the sides on the meal (stored and shown), or remove the ticks until they are used. |
| BC-5 | should | phases-1-2 | Welcome back "really light this week" and the weekly review "A lighter week" cut reminders permanently. "Lighter" at 1 a day turns reminders off while saying "one fewer". | `day_parts.dart:236-246,424-441`; `reminders_state.dart:145-150` | Honest "from now on" copy, or store `lightUntil` and offer "Back to N a day?" at week end (nothing pre-chosen). |
| BC-9 | should *corrected* | phases-1-2 (banner), phase-7-platforms (native) | The reminder banner lacks the decided one-tap "Photo" / "Same as usual", and native notifications carry no actions (0012 lines 112, 147). | `reminder_banner.dart:93-103`; no actions in `platform/notifications/` | Banner: add "Photo" now, and "Same as usual" once real usuals exist. Native: "Not today" and "Later" actions first. Notification text stays generic (0015 #7). |
| FSD-7 | should | phases-1-2 | Changing the birth date in Your answers to an under-16 date keeps all stored health data, with no way to delete it from there. | `about_steps.dart:163-169,206-210` | On the too-young screen when editing: "Delete my data" (the delete-all path) or "I typed it wrong". Cite 0002 #4. |
| B1 | should | phases-1-2 | `#/safe` opens with no emergency and says "No reminders until tomorrow…" and "Your message and the time are kept…". "Tell someone" then records `toldHousehold` for no event. | `router.dart:216` (no guard); `safe_screen.dart:44-49,72-76`; probe `flowB/safe.mjs` | Guard on "the latest event is today and the hold is released". Router tests for both cases. |
| BPS-3 + B6 | should | phases-1-2 | After a 0003 2.1 emergency the Safe screen says "No reminders until tomorrow", but the pause has no end until it is turned off in Reminders (untrue in the protective direction). After a Romanian emergency, the Safe screen and the note for the household are English. | `safe_screen.dart:45-112`; `safety_state.dart:177-208,299`; probes `flowB/ro.mjs`, `bps/probe6.mjs` | Branch the copy on whether a 2.1 pause is set. Use the emergency event's language and register for the Safe screen, the tell sheet and `householdNote`, reviewed by a native speaker. |
| BPS-4 | should | phase-4-ai | (Still open after the round-3 merge: `_notice` at `typed_chat_state.dart:481` still stores only the headline.) The chat red-flag notice (level 2) shows only the headline: it drops the rule's own steps ("Talk to your GP or psychiatrist this week", 0003 table level 2) and does not say that reminders and goals are paused. | `typed_chat_state.dart:400-412`; `typed_chat_view.dart:222-262`; `red_flag_rules.dart:3243-3250` | Render `stepsEn`/`stepsRo` in the notice card. When `startsSafetyPause(rule)`, add "Reminders and goals are paused. Turn them back on in Reminders when you're OK." |
| B2 | should | phases-1-2 | Cook mode loses its step and scaled servings on reload: "STEP 3 OF 5 · 3 SERVINGS" becomes "STEP 1 OF 5 · 1 SERVING". | `recipe_state.dart:20,52` (autoDispose, memory only); probe `flowB/family4.mjs` | Put servings and step in the cook route's query or a small stored record; clamp both on read. |
| B3 / BPS-11 | should | phases-1-2 | "Apply to plan" (a new length) silently drops the person's swaps (v2 PL4 still open). | `plan_state.dart:104-107`; `plan_length_sheet.dart:66`; probe `flowB/pl4.mjs` | Keep the swaps whose date is still in range; warn or offer Undo for the rest. |
| B7 / BPS-7 | should | phases-1-2 + engine | The plan fills breakfast, lunch and dinner every day; 0013 Q2 decides one main meal (v2 PL1 still open). | `engine/plan.dart:16` `plannedSlots`; `demo_repository.dart:40-41` | Its own pass, as PL1: dinner by default, lunch and breakfasts opt-in, Q3 cooking sessions with leftovers. Shop totals, goldens and the walk change with it. |
| BPS-6 | should | phases-1-2 | Swap reasons claim pantry and price facts ("Uses the yogurt you have", "Rice at home", "Cheapest this week") that nothing backs and the Shop list contradicts. The swap sheet has no example note. | `swap_ideas.dart:13-25`; `swap_sheet.dart:107` | Reasons that claim nothing about home or price ("Quick: 30 min"), or derive them from real pantry state, and mark the sheet as examples. |
| FSD-5 + BPS-10 + A11Y-9 | should *corrected* | phases-1-2 | v2 M10 still open: choosing Română changes the tab bar and a few screens. Setup, Me, Safe, Reminders and the AI helper stay English; the language step mentions this only inside its "Why" text. Romanian dish names carry no language marking, so screen readers read them with an English voice. `<html lang>` stays en-US; that is right while the text is English, but it must follow the app's language once the screens are translated. | `about_steps.dart:20-57`; `me_screen.dart`; `reminders_screen.dart:39`; `app.dart:63-70` (no `locale`); probes `a11y-layout/lang.mjs`, `flow-setup-daily/s20.mjs` | Translate the safety path first (Safe, pause card, household note), with native review (0011), then Me and setup. Say plainly under the language switch what is still English. Set `MaterialApp.locale`, and mark dish names with a Romanian locale attribute. |
| FSD-6 | should | phases-1-2 | Chips and segmented controls expose their selection as `aria-current`, not as pressed, checked or selected (WCAG 4.1.2). | `design/widgets/tap.dart:54-60`; `chips.dart:44,76`; `segmented.dart:49` | Toggles: `Semantics(toggled:)`. Single choice: `checked:` with `inMutuallyExclusiveGroup: true`. One semantics test per widget. |
| B5 / BPS-9 | should | phases-1-2 | Every settings switch row (Me Numbers, Reminders, AI helper, conditions screens) is two nodes: a switch with the state that cannot be focused, plus a button with the same label and no state. Screen readers announce it twice and lose the state on focus. | `chat_me/widgets/settings_rows.dart:74-120`; probes `flowB/a11y2.mjs`, `bps/probe9.mjs` | `MergeSemantics` (or pass `toggled` into `NouriTap`'s semantics), so there is one focusable switch node. Widget test: one node with `hasToggledState` and `isFocusable`. |
| A11Y-3 | should *corrected* | phases-1-2 | The chat header is fixed at 65 px. At 200% text, "AI assistant, not a person" runs into "Need help now? Call 112". The AI badge and the 112 bar stay usable. | `chat_parts.dart:16-19` | `BoxConstraints(minHeight: 65)` plus padding; a test at text scale 2.0. |
| A11Y-5 | should *corrected* | phases-1-2 | Setup text fields are named by their hints ("DD", "MM", "YYYY", "175", "70", "Your first name"), not their visible labels; the label is a separate node (WCAG 2.5.3, 1.3.1). | `onboarding/widgets/setup_page.dart:369-382`; probe `a11y-layout/inputs.mjs` | Put the label (and unit) in the field's semantics; exclude the duplicate Text. Test with `find.bySemanticsLabel`. |
| A11Y-6 | should | phases-1-2 | Keyboard focus is barely visible on light controls (focused fill 1.26:1 against unfocused) and invisible on ink, paprika, selected and picture controls (WCAG 2.4.7). | `design/theme.dart:65`; `design/widgets/tap.dart:36-44`; probe `a11y-layout/kb3.mjs` | A 2 px focus outline in `NouriTap`, at least 3:1 against both the control and the page. Test: Tab paints the ring. |
| A11Y-7 | should | phases-1-2 | Today, Plan and Cook have no heading: the title is exposed as a `<header>` group because the header semantics also wrap the trailing control. | `design/widgets/section_header.dart:86`; probe `a11y-layout/hdr2.mjs` | `Semantics(header: true)` on the eyebrow and title only; a header on each cook step. Extend the a11y tests to expect a header per route. |
| A11Y-8 | should | phases-1-2 | Unticked boxes, the off switch and field borders are below 3:1 (outlineDraft 2.20:1, switchOff 1.70:1, outline 1.56:1 on surface) (WCAG 1.4.11). | `design/tokens.dart`; `shop_line.dart:181`; `setup_page.dart:306,362`; `toggle.dart:24`; `a11y-layout/contrast.py` | Use `outlineDraftStrong` (3.89:1) or darker; add the UI pairs to `contrast_test.dart` at 3:1. |
| A11Y-10 | should | phases-1-2 | At 320×568, the photo guess screen's floating Retake / That's right row has no backing, so the "Or was it" chips draw under the transparent Retake button at rest. | `guess_screen.dart:124-140` | An opaque paper backing with a top fade, as the other bottom bars have. |
| BPS-8 + BC-11 | should *corrected* | phases-1-2 | Ground rule (docs/decisions/README.md): most plan, shop, household, safe, swap and photo-flow screen files cite no behaviour evidence and do not say none exists. Some cite 0003 (safety) or 0013 (planning) only. | grep `research/behaviour\|0012\|0[1-5] S[0-9]\|none exists` is 0 in `plan_screen`, `swap_sheet`, `plan_length_sheet`, `shop_screen`, `household_screen`, `safe_screen`, `camera_screen`, `learned_screen`, `food_screens` | A header line per screen naming its evidence (the v2 audit's "Right here" lines: Shop 0013 Q4/Q6/Q8/Q11; swap 05 S6; Safe 0012 §1, 05 S3; photo flow 0011 #6, 02 S2/S6), or "none exists". Add a test that fails on a screen file without such a line. |
| FSD-8 | could | phases-1-2 | "Earlier today · Lunch · Add it if you like" shows at any hour, even 07:00 before lunch. | `today_screen.dart:103-110` | Show the empty slot for the slot that has passed or is current. |
| FSD-9 | could *corrected* | phase-6-conditions | Conditions build: after reporting a condition with an approach, the Done step says "Nothing changes because of it yet" (true, since Start is required) but does not point to the ready approach. | `goal_steps.dart:291-294` | "An approach for <condition> is ready: see what would change", linking to the preview; keep the explicit Start (0015). |
| BPS-13 | could | phase-6-conditions | One tap on an approach row switches it off and deletes its answers, with no Undo. | `adapts_screen.dart:120-131`; `approaches_state.dart:92-95` | Undo on the toast for a few seconds. |
| BPS-14 | could | phase-6-conditions + phase-4-ai | (Still there after the round-3 merge.) The 2,068-line conditions free-text red-flag matcher was meant to be replaced by phase 4's `checkRedFlags` at merge; it is still there, and readiness still says free text does not run in chat. | `conditions/safety/free_text.dart:1-6`; `readiness.dart:71-95` | Coordinate with phase 6b and phase 4 round 3: confirm that phase 4's tests cover `phase6_2_1.json`, delete the file, point readiness at `typedChatReleased`. |
| BC-6 | could *corrected* | phases-1-2 | The Reminders "why" says one reminder "raises logging in the hour after it (Bell 2023)". Bell 2023 measured app opens in an alcohol app (0012 lines 52, 77); 0012 line 106 paraphrases it loosely too. | `reminders_screen.dart:58`; `goal_steps.dart:223` | "…makes opening the app in the next hour more likely (Bell 2023, an alcohol app); it did not keep people using it longer." |
| BC-10 | could *corrected* | phases-1-2 | Under the eating-disorder or under-18 gate the ring still says "N of 7 days counted". That is what v2 T1 asked for, but the code comment claims "no completeness wording". | `week_cards.dart:19-27`; `day_parts.dart:265-269` | Fix the comment to cite v2 T1. Hiding the count under the gate would be a tightening to decide in a record, not an audit fix. |
| B8 | could | phases-1-2 | "Check at home" buttons are all read as "Need it" / "Have it", with no item name. | `shop/widgets/covered_section.dart:171-182` | Semantic labels "Need it: <item>" / "Have it: <item>". |
| BPS-12 | could | phases-1-2 | v2 PL2 still open: no mid-week "Firm up the rest?" offer. | no match for "firm up" in `app/lib` | A day-3 card, as PL2. |
| A11Y-11 | could | phases-1-2 | Plan draft-day chips are 42–43 px wide, under the project's own 44 px. | `day_strip.dart:25,91`; `dashed_border.dart:27` | Width = touch + 2 × stroke, or paint the dash as a foreground. |
| A11Y-12 | could *corrected* | phases-1-2 | The 44 px tap target is attributed to 0010, which says nothing about it; tests use only `iOSTapTargetGuideline` (Material is 48). | `design/tokens.dart:127` | Record the 44 px choice and its evidence in 0011, or move to 48 and add `androidTapTargetGuideline`. |
| A11Y-13 | could | phases-1-2 | Toasts take taps: after a language switch at 320×568 the toast covers the segment and swallows taps for about 2.6 s. | `design/widgets/toast.dart:86-104` | `IgnorePointer` around action-less toasts. |
| A11Y-14 | could *corrected* | phase-7-platforms | Desktop Tab order puts the page before the sidebar; two Tab stops on Today open `/chat` (the cause is not established). | `shell/responsive_frame.dart:159-164`; probe `a11y-layout/kbenter.mjs` | Decide the order on purpose (sidebar first, or a "skip to content"); investigate the double stop. |
| A11Y-15 | could | phases-1-2 | No dark theme; 0011 says to follow the system dark mode, and marks the dark palette as still to design. | `design/theme.dart`; `app.dart:65` | Tracked design work: `darkTheme` + `ThemeMode.system` once designed, with dark pairs in the contrast test. |

### v2 audit items re-checked
Fixed for the screens checked: T1–T8, A3, A4, P1, P2, M6, M9, X1, X3–X5. Still open: A1 (partly: removing an item works, but the person's own words never match → BC-7), A2 (→ FSD-4), M10 (→ FSD-5), PL1 (→ B7), PL2 (→ BPS-12), PL4 (→ B3).

### What checked out
- **Safety surface in the family build:** Tell Nouri shows "Need help now? Call 112" with no typing box, and it opens `tel:112`. `/ai`, `/emergency`, `/adapts` and the setup routes redirect correctly once setup is done. No helpline other than 112 ships (0003 2.2; grep for `0800|116 ?123|TelVerde|antisuicid`).
- **Demo-build red flags:** English and Romanian level-3 messages reach the emergency screen; "I'm safe now" appears after the delay; the screen survives reload and browser back.
- **Gated profile** (positive SCOFF plus history, and under 18): numbers locked with a reason, reminders capped at 1, no weight-loss goal, a GP note at Done.
- **Conditions build:** nothing condition-related shows in the family build; approaches need self-report, the consent and an explicit Start; withdrawing the consent removes them.
- **Export and delete:** the export JSON matched every stored key; after Delete, storage stayed empty (checked again after 3 s) and setup started again.
- **Console:** no console errors, page errors or failed requests in any run (390, 320, 1440, 2× text, all three builds). The only messages were WebGL "GPU stall" warnings.

---

## 4. Checks run on this branch (after the FSD-2 fix)

| Check | Result |
|---|---|
| `dart format --line-length 120 --set-exit-if-changed app/lib app/test packages/engine` | 0 changed |
| `flutter analyze --fatal-infos` (app) | No issues |
| `dart analyze --fatal-infos` (engine) | No issues |
| `dart test` (engine) | 2533 passed before the merge; 3225 after merging phase 4 round 3, its not-food fixes and phase 9 |
| `flutter test` (app) | 607 passed before the merge (606 + 1 new); 682 after the merge |
| `node tool/web_walk.mjs` demo build | 86 steps, no console errors (before the fix, after it, and on the merged tree) |
| `node tool/web_walk.mjs --no-demo` family build | 76 steps, no console errors (before the fix, after it, and on the merged tree) |
| FSD-2 probe (`flow-setup-daily/s12.mjs`) on the fixed family build | lunch stored before leaving; still on Today after reopening |

## 5. Blind spots

What this pre-pass could not check. None of it is claimed as verified.
- **Real devices:** no iPhone Safari or home-screen web app, no VoiceOver, TalkBack or NVDA, no Android or desktop native build was run. Labels and roles were read from Flutter's DOM semantics tree; native notification delivery and actions (BC-9) were read from code. iOS Dynamic Type and Safari page zoom do not change the root font size, so the 2× results are for desktop and Android browsers only.
- **Touch:** every run used mouse input at fixed viewports, not a touch-device profile. Tablet widths (600–1023) were probed only on the emergency screen and in landscape.
- **Romanian quality:** register consistency was checked; naturalness, diacritics and correctness need a native speaker (0011).
- **The model:** the AI helper is off in every build (`aiHealthDataCleared` false), and phase 4 round 3 is running, so the output filter and live answers were not tested adversarially.
- **Not driven at runtime (code only):** the weekly review and the 4-in-14 "Not today" offer; the habit if-then builder; the household editor; Take a break; the alcohol zero-alcohol gate and the quit-date stepper; the binge-eating and quitting-smoking previews; the consent-withdrawal outcomes "keep as an eating answer / let them go"; the shop "Ran out" chip (one inconclusive tap).
- **Evidence depth:** citations inside `approaches.dart` were spot-checked ([H18a], [H23], gaps P2, the adhd.md dose anchors), not all traced to their sources.
- **Left for the evidence to decide, not reported:** the low-period auto-end after 7 days without an answer in the conditions approaches (silence lifting a protection, 0003 2.3 "silence is not a signal"). It follows research/behaviour/conditions README §7.5 as written; the combined audit should look at it.
- **Unmerged work:** phases 3, 3b, 4 round 3, 5, 6b, 8 and 9 were not audited. Several findings above sit in files those phases are changing; re-run the probes after each merge.

---

## 6. Round 2: should and could fixes, and who owns the rest (2026-12-17)

The orchestrator merged this report as 7e87550 and routed the must items: FSD-1 to phase 5; BC-1 and BC-4 to phase 8; FSD-4, A11Y-1 and A11Y-4 to phase 3; B4/BPS-1 and BPS-2 to phase 6b; A11Y-2 to phase 7; BPS-4 to phase 4. BPS-5 comes back to this session after phases 3, 5 and 8 merge. Round 2 fixed the should and could items whose files **no running phase touches** (phases 3, 3b, 4, 5, 6b and 8, checked with `git diff` against the integration branch; the changed files overlap none of them). An independent reviewer then checked every fix (see "Review").

### Fixed in round 2

| Id | What changed | Test |
|---|---|---|
| FSD-3 | Family build: Say it, Barcode and Type it start empty, match nothing and say so ("Nouri can't read your own words yet…", "Nouri can't scan barcodes yet…"). The old note pointed to "the meals above", which are hidden while a mode is open; that pointer is gone. Demo build: only a start of the demo words of 3 or more letters matches ("o" matched an omelette). `add_sheet.dart`, `add_parts.dart` | `today_log_test.dart`: family-build test, demo-prefix test |
| BC-5 | "Lighter" never goes below one reminder a day: contact gets lighter and never stops (research/behaviour/README "big picture" point 10; 05 [30]). At one a day it says "Already the lightest". Welcome back and the weekly review say "until you change it in Me", not "this week", because nothing restores the count. `day_parts.dart` | `behaviour_flow_test.dart` |
| FSD-7 | Under 16 when editing the date: "Delete my data" opens the existing delete sheet; after deleting, setup starts again. The answers are still kept by default, because the date may be a typo. `about_steps.dart` | `onboarding_flow_test.dart` |
| FSD-5 (setup part) | Choosing Română in setup says plainly that only the tab bar is Romanian so far, and that tu / dumneavoastră will apply to the other screens as they arrive. The rest of M10 (Me, Safe, Reminders, `html lang`) stays open. `about_steps.dart` | `onboarding_flow_test.dart` |
| A11Y-3 | The chat header is 65 px minimum, not fixed, so it grows at large text. `chat_parts.dart` | `chat_header_test.dart` (fails without the fix) |
| A11Y-7 (Today, Plan, Shop, Me) | The screen title is a leaf heading node; the trailing control sits outside it. `section_header.dart`. The Cook step heading is in `cook_screen.dart` (phases 3 and 3b) and stays open. | `screen_header_test.dart` (fails without the fix) |
| A11Y-10 | The guess screen's Retake / That's right row sits on a paper bar with a fade above. `guess_screen.dart`; goldens `guess.png` and `guess_own_pick.png` updated (only the fade under the last chip changed) | `today_log_test.dart` at 320×568 |
| A11Y-11 | Draft-day chips draw their dashes over their own edge (`DashedBorder(insetChild: false)`), so they keep the 44 px target with no layout change. `dashed_border.dart`, `day_strip.dart` | `day_strip_test.dart` (fails without the fix: 42.86 px) |
| BC-10, BC-11, A11Y-12 | Behaviour evidence is cited in the camera, guess, portion and learned screens (0011 #6; 02 S4: accuracy B−, adherence C; 02 S2 rung 4, C; 02 S5, C; one line marked as a design inference), in the Add sheet and in food preferences. The gated week ring's comment now says what it does (v2 T1). The 44 px token no longer cites 0010; it says where the figure comes from (research/design/03 A1.3, A1.4), that the same file recommends 48 for the web (03 O7), and that the choice is open. | comments only |

### Not fixed here, by owner

Files in brackets are the reason it waits: a running phase is changing them.

| Owner | Findings |
|---|---|
| **Phase 3 / 3b** (`today_log_state`, `today_screen`, `plan_state`, `recipe_state`, `cook_screen`, `swap_*`, `covered_section`, `shop_line`, `plan_screen`, `shop_screen`) | BC-3 (a second photo replaces the lunch), BC-8 (tray sides not kept), FSD-8 (empty lunch card at any hour), B2 (cook mode loses step and servings on reload), B3 / BPS-11 (new plan length drops swaps), B7 / BPS-7 (plan fills three meals; 0013 Q2), BPS-6 (swap reasons claim pantry facts), BPS-12 (no "Firm up the rest?"), B8 ("Need it / Have it" without item names), A11Y-7 Cook step heading, BPS-8 citations for plan, swap, shop and stores screens |
| **Phase 5** (`tap.dart`, `chips.dart`, `setup_page.dart`, `toast.dart`, `goal_steps.dart`, `household_screen.dart`) | B5 / BPS-9 (switch rows: add `toggled` to `NouriTap` beside phase 5's new `checked`, then `SettingsTapRow` passes it; `MergeSemantics` does not reach through `NouriTap`'s container node, tried and reverted), FSD-6 (chip and segment state as `aria-current`: same place), A11Y-5 (setup fields named by their hints), A11Y-6 (no visible focus ring, `NouriTap`), A11Y-13 (toasts take taps: `IgnorePointer`), BC-6 setup line, BPS-8 citation for household |
| **Phase 8** (`safe_screen`, `safety_state`, `reminder_banner`, `reminders_screen`, `router`) | B1 (`/safe` opens with no emergency), BPS-3 + B6 (Safe screen "until tomorrow" and English after a Romanian emergency), BC-9 banner actions, BC-6 Reminders "why" (Bell 2023 measured app opens), BPS-8 citation for the Safe screen |
| **Phase 4** | BC-7 together with the today-log owner: "Add as typed" needs the red-flag check on free text first |
| **Phase 6b** | FSD-9 (Done step does not point to a ready approach), BPS-13 (no Undo when switching an approach off), BPS-14 with phase 4 (old free-text matcher) |
| **Phase 7** | BC-9 native notification actions, A11Y-14 (desktop Tab order; `responsive_frame.dart` is free, but it is phase 7's area and A11Y-2 is already routed there) |
| **This session, after phases 3, 5 and 8 merge** | BPS-5 (tu / dumneavoastră), the rest of FSD-5 / BPS-10 / A11Y-9 (Romanian for Me, Safe, Reminders; `MaterialApp.locale` in `app.dart`), A11Y-8 (UI boundaries below 3:1: the token change repaints `me_*`, setup and shop goldens that phases 3 and 5 rewrite) |
| **Design (no phase yet)** | A11Y-15 (dark theme: 0011 says the dark palette is still to be designed), recording the 44 px target in 0011 (A11Y-12) |

### Review

Two independent reviewers checked commit 84cd105, comparing builds with and without the fixes, and reverted each `lib/` change in a scratch worktree to confirm the tests fail without it. Results:
- **Fixed:** FSD-3, BC-5, FSD-7, A11Y-3, A11Y-10, A11Y-11, BC-10.
- **Partly, now corrected:**
  - FSD-5 note: it named the emergency screen, which the family build cannot reach, and said the register "applies" when it does not yet. Now: "Only the tab bar…", "will apply…".
  - BC-11 citations: the photo is rung 4 of the ladder, not a low-effort rung; 02 S4's B− is for accuracy and its adherence evidence is C; the learned-screen line is a design inference.
  - A11Y-12 comment: now names 03 O7's 48 px for the web.
  - BC-5: the chooser caption now says "from now on" too, and 05 [25] is cited for gradual reduction.
  - FSD-7: "Change the date" now comes first.
  - A11Y-7: a comment wrongly said the change fixes Cook.
- **Still open, by design:**
  - A11Y-7 Cook heading: phases 3 / 3b.
  - The A11Y-12 decision itself: design.
  - BPS-8's guard test (a test that fails on a screen file without an evidence line): it would fail today on screens owned by phases 3, 5 and 8. Add it after they merge.
- **Seen in passing, not caused by this change:**
  - At 320×568 and 2× text, the chat's "Add a meal on Today" button is clipped (A11Y-4 family, phase 3).
  - On the same Sunday, the Welcome back card and the weekly review can show together.
  - In the family build, the Barcode card has no way forward of its own (the mode buttons remain).
  - The gated weekly review card also shows "N of 7 days counted" with no comment.

Checks after the corrections: format clean, `flutter analyze --fatal-infos` clean, 697 app tests pass, and the web walk passes in both builds (demo 86 steps, family 76, no console errors). The engine was not changed.

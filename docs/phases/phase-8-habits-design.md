# Phase 8 design: habit-reduction goals ("Cutting down")

Spec the build slices follow (v2, after the second research pass). Source of every behaviour and safety choice: `research/behaviour/habits.md` (cited **H** + section, e.g. H S2, H "Coffee and caffeine", H "Who gets what"). Also 0003 (safety), 0012 (behaviour defaults, reminders), 0015 ("Habit-reduction goals"). **habits.md holds the exact numbers; where this spec and habits.md differ, habits.md wins unless this spec states a more protective choice.** Every rule in code cites H and its grade in a doc comment; numbers marked C are design choices to tune on Nouri's own data.

## What the person gets
Goals anyone can choose (not diagnoses), as Daniel named them:
- **Sugar:** "Fewer sweet drinks" (`sweetDrinks`) or "Fewer sweets" (`sweets`): two goals, one active (H "Two goals, one module"). "Both" → start with drinks, queue sweets.
- **Caffeine:** "Less coffee or caffeine" (`caffeine`), chips "Less coffee", "Less caffeine overall", "No caffeine after lunch" (cut-off = usual bedtime − 9 h, default 14:00), "Coffee-free".
- **Fast food:** "Less fast food or takeaway" (`fastFood`); the person names what counts.

**One active reduction goal at a time** (H S1), plus at most one queued. **One if-then plan at a time** (H S1 "One plan at a time"): the goal's plan is the goal's own; the existing "One small step" habit stays separate. Changeable or stoppable any time.

## Release: what ships in the family build
- **Caffeine ships** once its safety rules are in the engine and in 0003 (H "Caffeine withdrawal headache": SNNOOP10 red flags; lithium-during-caffeine-change trigger). This phase adds those rows to 0003 as tightenings (CLAUDE.md: the boundary can be tightened, never loosened).
- **Sweets, sweet drinks and fast food do not ship** before a binge-eating screen exists in both languages (H "The binge-eating screen does not exist yet"; 0003 part 2.3). They are built and tested in full, behind a compile-time flag `NOURI_CUT_DOWN` (e.g. `--dart-define=NOURI_CUT_DOWN=sweets,fastfood`), **off in the Pages build**; a test proves the family build shows caffeine only. The engine takes `BingeScreen {notAvailable, declined, negative, positive}`; today the app always passes `notAvailable`, and the release gate `cutDownShippable(kind, bingeScreenExists)` is false for those three kinds.
- A separate research workflow in this phase looks at choosing the binge-eating screen instrument (gaps S1); if it can be decided from the evidence, a later slice builds it (it would also unblock phase 6's binge-eating approach).

## Ground rules (non-negotiable)
1. **The 0003 gate overrides every goal; the strictest row wins** when several apply (H "Definitions"). It may only tighten.
2. **Never confirm an addiction.** Reflect the person's words (H S7); words describing loss of control ("can't stop once I start") are followed by the binge-eating screen offer (H "Wording rules"). Banned words are engine-owned (EN and RO) and tested against every string the feature shows.
3. **No streaks, resets, compensation, "detox", forbidden lists**; no zero target by default for sweets or fast food; "none" end point only with a negative gate (H S2, "What does NOT work").
4. **Engine owns every number** (0005): eligibility, baselines, targets, step and ease offers, caffeine mg, taper, limits, red-flag levels, maintenance and drift. The app only words outcomes.
5. **Reminders stay inside 0012's budget**: 0 new by default; one optional user-scheduled cue reminder that uses the shared budget; caffeine check-ins are in-app, never pushes (H "Reminders").
6. **Lock-screen text is generic** ("Your 15:00 plan"); no food, drink, count or goal name (0012 §5, 0003 part 6).
7. **Numbers-off mode** (H "Numbers-off"): the person's own counts stay; mg, grams, money and percentages are hidden; feedback in words.
8. **No urge tool** until the hunger pre-check exists (H S5/S8, gaps S2): not built in this phase.

## Engine (`packages/engine/lib/src/cut_down/`, barrel `cut_down.dart`, exported from `engine.dart`)

### `kinds.dart`
`enum CutDownKind {sweetDrinks, sweets, caffeine, fastFood}` with unit (`perDay` for drinks, sweet moments, cups; `perWeek` for fast-food occasions). `enum CutDownMode {reduce, stopOne}`. `enum EndGoal` per kind (H "End point", "Goal chips"). `enum BingeScreen`. `cutDownShippable`.

### `eligibility.dart` — `CutDownAccess.of({profile, gates, kind, bingeScreen, lostControl, medicines, today, inFast})`
Returns `form` + `notes` + `limits`, pure, exhaustive tests:
- Forms: `full` (negative gate as H defines it: SCOFF taken and negative, history "no", binge screen negative for sweets/fast food, age ≥ 18), `swapFirst` (no stopOne, no food distance, no "none", no grams, no money), `addAndSwap` (no counts, no ceiling, no money; add-and-swap plans only; regular-eating anchor), `paused` (≥2 lost-control tags in 14 days: counting stops, GP line), `waitsForDoctor` (caffeine on clozapine, lithium or theophylline until "My doctor knows"), `fixedLimit` (caffeine in pregnancy/breastfeeding: ≤200 mg/day from day one), `cupsOnly` (caffeine with ED answers or under 18).
- Mapping (H "Who gets what"; every row is a test case): positive SCOFF / history yes or rather-not-say / `Condition.bingeEating` / binge screen positive → sweets & fast food `addAndSwap`, caffeine `cupsOnly` + the single "why" question (appetite or weight → `checkInWanted`, the 0003 4.4 check-in). SCOFF not taken → sweets & fast food `swapFirst`, caffeine `cupsOnly`. Under 18 → sweets & fast food `addAndSwap` (no diet drinks), caffeine `cupsOnly` taper to ≤ 3 mg/kg/day (50 kg if weight unknown). Binge screen not available or declined → `swapFirst`. Type 1 diabetes cannot be told apart in the profile, so **diabetes + insulin** → sweets `swapFirst` (more protective, C). BMI < 18.5, 65+, clinician fluid limit → `swapNotDrop` flag (drinks replaced volume-for-volume; with a fluid limit no "add water" swap or plan).
- Notes: `doctorFirst` (clozapine, lithium, theophylline), `helpfulToCut` (fluvoxamine, ciprofloxacin, unless also a doctorFirst medicine), `maoiHeadacheRedFlag`, `levothyroxineTiming`, `smokingStopped` (coffee may feel stronger), `stimulantNote` (palpitations or poor sleep → flag), `tryingToConceive` (suggest ≤200 mg), `diabetesLowsNeverCount`, `insulinOrSulfonylureaTellTeam` (before cutting more than one sweet drink a day), `fastHoldsSteps` (Orthodox fast period: no new step-down, no stopOne).
- `medicines.dart`: interim case- and diacritic-folded recognition of typed medicine names (INN + common brands) for clozapine, lithium, theophylline, fluvoxamine, ciprofloxacin, levothyroxine, MAO inhibitors (phenelzine, tranylcypromine, isocarboxazid, moclobemide flagged separately as reversible), ADHD stimulants, insulin, sulfonylureas. To be replaced by phase 6's `medicine_classes.dart` / 0007 at merge.

### `caffeine.dart`
- Drinks with mg per serving from H's table (EFSA leaflet): espresso 80, filter 90, black tea 50, cola 40 (355 mL), energy drink 80 (250 mL), 160 (500 mL), 114 (355 mL) per H, half-caf 50, decaf 10, caffeine tablet per label; instant coffee and green tea **unsourced** → counted as cups with `mg == null`, and a day containing them reports "at least" mg.
- Cup size multipliers small/usual/large (H "Caffeine per drink"; C).
- Limits by profile (H "Limits" table; area 01 R18–R20).
- `taperSchedule(baselineMg, endMg, options)` per H's step algorithm (H "Goal structure (defaults)" step rule) reproducing H's worked example exactly (360 → 280 → 200 → 120 → 80 → 40) as a golden test; `hold()`; cups view in half cups.
- Swap effect: flag a swap that changes daily caffeine by ≥ 80 mg or ≥ 25% for the groups H names; in pregnancy a swap over 200 mg/day is not offered.

### `headache.dart` — red flags before any withdrawal message (0003 part 2 rows added by this phase)
Check-in answers `fine / a bit / hard / very bad or unusual`; "very bad or unusual" opens yes/no red-flag questions. Levels from H (SNNOOP10): level 3 (112) items, level 2 items (same day in pregnancy or 6 weeks after birth), level 1 (still there > 7 days after the last step; pain relievers on most days). Pregnancy or postpartum: headache is never explained as withdrawal. MAOI: severe headache → level 2. Lithium during a caffeine change: worse shaking → level 2, confusion or unsteady walking → level 3.

### `progress.dart`
Weekly summaries vs own baseline and goal (celebration days left out of the comparison per H "Celebration weeks"), 4-week trend, sweets/drinks quarter-step first target (min 1, max 7 a week, never 0 by default), fast food one fewer a week (from 1 a week: better order instead), advance offer (≥ 3 weeks on the step and goal met in 3 of the last 4 weeks), ease offer (2 weeks in a row above), caffeine weekly schedule with hold and the day 1–2 check-in, "days at or under your goal this month" never resetting, reached → maintenance (keep counting / weekly estimate (default) / stop tracking), drift → restart at last step. Nothing judges a day.

### `fasts.dart`
Orthodox Easter (Julian computus → Gregorian) and the long fasts (Nativity 15 Nov–24 Dec, Great Lent, Apostles', Dormition 1–14 Aug), Christmas, Easter as celebration pre-fills (H "Religious fasting and feasts"). Used only when the profile's `fasting` is Orthodox.

### `wording.dart`
`cutDownBannedWords` EN + RO (H "Wording rules"), `bannedIn(text)`; loss-of-control phrases (EN + RO) that trigger the screen offer.

### Reminders (`reminders.dart`, shared file, small change)
`ReminderSettings.cue: CueReminder? {minute, weekdays}`; `Reminder.cue`. Planned on its weekdays outside quiet hours, not on "Not today", not during safety pause, `pausedUntil` or silence (win-back only). **One shared budget** = the person's per-day number: user-scheduled outranks capture (0012 §1), so on a cue day the earliest capture slot drops to keep the total ≤ per-day; per-day 0 → no cue; gated → total ≤ 1. Generic text. JSON round-trip backwards compatible (missing key = no cue).

## App (`app/lib/features/cut_down/`)
- `cut_down_flags.dart`: `NOURI_CUT_DOWN` compile-time list + overridable provider.
- `cut_down_state.dart`: persisted record `cutDown` v1 (goal, queued kind, daily counts, caffeine taps {date, minute, drink, size}, celebration days, lost-control dates, doctorKnows, plan {cue, action}, environment idea, cue reminder, check-in answers, maintenance mode, history). Included in delete-all and in Export my data.
- `cut_down_copy.dart`: every string (EN), RO goal names; a test scans all copy for banned words.
- Screens: `/cut-down` picker (only shippable kinds unless the flag is on; current goal first with Change / Stop; gated forms explained kindly, no reason asked); `/cut-down/:kind` setup (in your words → reflection; baseline; goal and end goal; caffeine taper preview; one swap; one if-then plan with the negation check; one environment idea; optional cue reminder with the budget note; safety interstitials: doctor first, pregnancy limit, cups-only); Today `CutDownCard` in "This week" only when a goal exists (count +1 / undo, caffeine drink chips, week in words or numbers, "Had more than planned" lapse sheet with lost-control chip and celebration marking, hold-this-step, the in-app withdrawal check-in with red-flag questions → `/emergency` for level 3, next-step / ease / reached offers).
- Entry points: Me › "Cutting down"; "One small step" screen link. Today stays quiet without a goal.
- Shared files (list in the report): `router.dart`, `today_screen.dart`, `me_screen.dart`, `habit_screen.dart`, records registry / delete-all / export, `reminders.dart`, `reminders_state.dart`, reminder copy and banner, `engine.dart`, `0003-safety-boundary.md` (added rows), `tool/web_walk.mjs` (new steps).

## Plug-in to phase 6 (for the orchestrator)
- `CutDownAccess` feeds phase 6's `Adaptation`: D10 trigger-food distance never comes from a cut-down goal under the ED gate (already enforced here); D8 `bannedWords` should union `cutDownBannedWords`; D3/D4 reminder offers must count the cue reminder as user-scheduled; phase 6's `SafetyPause` must pause counting and the cue reminder (cue reminder already respects `ReminderContext.safetyPause`).
- Replace `cut_down/medicines.dart` with phase 6's `medicine_classes.dart` (add the classes listed above there).
- Phase 6's `headache`/red-flag free-text rules and `Urgency` enum should absorb `headache.dart`'s levels (same 0–3 scale).

## Checks per slice
`dart format --line-length 120`; analyze clean (`--fatal-infos`); engine `dart test`, app `flutter test` green with new tests (eligibility over every H row; taper golden; progress offers; red-flag levels; banned-word scan; cue reminder budget; flag on/off); goldens for new screens; web build under `/nouri/` at 390×844 with Playwright through the new flow (family build: caffeine only; flag build: all four); `tool/web_walk.mjs` passes.

# Phase 8 design: habit-reduction goals (cutting down)

Spec the build slices follow. Source of every behaviour choice: `research/behaviour/habits.md` (cited as **H**, with its section, e.g. H S2, H "Coffee and caffeine"), plus 0003 (safety), 0012 (behaviour defaults and reminders), 0015 ("Habit-reduction goals"). Every rule in code cites H and its grade in a doc comment. Numbers marked **C** are design choices to tune on Nouri's own data.

## What the person gets
Four goals anyone can choose (not diagnoses), grouped as Daniel named them:
- **Sugar:** "Fewer sweet drinks" (`sweetDrinks`) or "Fewer sweets" (`sweets`). One active at a time.
- **Caffeine:** "Less coffee or caffeine" (`caffeine`), with chips "Less coffee", "Less caffeine overall", "No caffeine after lunch", "Coffee-free".
- **Fast food:** "Less fast food or takeaway" (`fastFood`); the person names what counts.

**One active reduction goal at a time** (H S1; 03 S3; gaps S2). Changeable or stoppable any time. Separate from the existing "One small step" if-then habit (`features/habits/`), which stays as it is.

## Ground rules (non-negotiable)
1. **The 0003 gate overrides every goal** (H "Safety and the eating-disorder gate"). It may only tighten.
2. **Never confirm an addiction.** Nouri reflects the person's words (H S7); banned words are engine-owned (EN and RO) and tested against every string the feature shows.
3. **No streaks, no resets, no compensation, no "detox", no forbidden lists**, no zero end point suggested for sweets or fast food (H S1, S2, "What does NOT work").
4. **Engine owns every number** (0005): baselines, weekly targets, step offers, caffeine mg, taper schedule, limits, eligibility. The app only words outcomes.
5. **Reminders stay inside 0012's budget.** Default 0 new reminders; one optional user-scheduled cue reminder that uses the shared budget (H "Reminders").
6. **Lock-screen text is generic** ("Your 15:00 plan"); no foods, amounts or goal names (0003 part 6).
7. **Words only when numbers are off** (0002 Q3, 0003 part 4.1): counts are still the person's own taps, shown as words ("fewer than your usual"); no mg, no money.
8. Not behind a flag: these are goals anyone can choose with safety rules built in (0015 "Habit-reduction goals"). Unlike phase 6's condition approaches they need no external blocker except the binge-eating screen, handled below.

## The binge-eating screen dependency
H requires the binge-eating screen (gaps S1) before a counted sweets or fast-food goal. **No binge-eating screen exists in the app yet** (instrument, licence and Romanian translation unverified, gaps S1; phase 6 lists it as an external blocker). Until one ships, the engine treats the screen as **not available**, which H defines the same as **declined**: the goal runs in its **swap-first** form (counts and a weekly target are allowed; no "stop one item", no food-distance step). People with any eating-disorder answer get the **add-and-swap** form (no counts at all). When a screen ships, `BingeScreen` gains a result and the negative branch unlocks the full form. Named as a blind spot in the report.

## Engine (`packages/engine/lib/src/cut_down/`, exported via `cut_down.dart` from `engine.dart`)

### `kinds.dart`
- `enum CutDownKind { sweetDrinks, sweets, caffeine, fastFood }`; `unit` (`perDay` counting for drinks, sweets, cups; `perWeek` for fast-food occasions).
- `enum CutDownForm { full, swapFirst, addAndSwap, fixedLimit, noProgramme, waitsForDoctor, paused }` (what the person can have; see eligibility).
- `enum CutDownMode { reduce, stopOne }` (H S2: "less" or "stop one named item"; `stopOne` only for a single named item, only in `full` form).
- `enum EndGoal`: sweet drinks/sweets `oneADay, aFewAWeek, onlyWhenOut, none, ownNumber`; caffeine `ownNumber, noneAfterLunch, coffeeFree`; fast food `ownCeiling`. `none` is never suggested; offered only when the person types/picks it and the form is `full` (H S2; 0003).

### `eligibility.dart`
`CutDownAccess.of({profile, gates, kind, bingeScreen, lostControlDates, today})` → `CutDownAccess {form, reasons, notes}` — pure, exhaustive tests:
- **Sweets, sweet drinks, fast food:**
  - any eating-disorder answer (`NumbersLock.eatingAnswers`: positive SCOFF, history yes, rather not say), a reported `Condition.bingeEating`, or **not screened yet** → `addAndSwap` (H "Who gets what": no counted goal; not-screened is treated as gated, more protective, C).
  - under 18 → `addAndSwap` (H: no counting goal, no diet drinks).
  - ≥2 "lost control" tags within 14 days → `paused` (counting stops; GP note as `gates.suggestGp`; screen re-offered when it exists) (H "More fixed rules", gaps S1).
  - binge screen `notAvailable` or `declined` → `swapFirst`; `negative` → `full`; `positive` → `addAndSwap`.
- **Caffeine:**
  - under 18 → `noProgramme` (words against 3 mg/kg/day; numbers forced off) (H table).
  - clozapine or lithium among medicines → `waitsForDoctor` until `doctorKnows` is true, then the normal form (H table; area 11 K3).
  - pregnant or breastfeeding → `fixedLimit` (≤200 mg/day from day one; can go lower, never higher) (0003 part 5; area 01 R19).
  - eating-disorder answers → caffeine allowed **in cups**, plus `askWhy` note (reason "appetite or weight" → `checkInWanted`, the 0003 4.4 check-in, which phase 6/0003 owns) (H table).
  - otherwise `full`.
- Notes (all forms): `fluvoxamineHelpful`, `ciprofloxacinHelpful`, `levothyroxineTiming`, `diabetesLowsNeverCount` (insulin or sulfonylurea; H "Hypoglycaemia overrides everything"; area 05 A9), `swapChangesCaffeine` (when a swap moves caffeine and the person is on clozapine, lithium, fluvoxamine or pregnant).
- Medicine recognition (`medicines.dart`): case- and diacritic-folded match of typed names to INN and a few brands (clozapine: Leponex, Clozapine, Clozapin; lithium: lithium carbonate, Litiu, Priadel, Camcolit; fluvoxamine: Fevarin; ciprofloxacin: Ciprinol, Cipro, Ciprobay; levothyroxine: Euthyrox, Letrox, L-Thyroxin; insulin; sulfonylureas: gliclazide, glimepiride, glibenclamide, glipizide; Diaprel, Amaryl). Interim until phase 6's `medicine_classes.dart` / 0007's list; the orchestrator unifies.

### `caffeine.dart`
- `enum CaffeineDrink { espresso, filterCoffee, instantCoffee, blackTea, greenTea, cola, energyDrink, decaf, halfCaf, other }` with `mgPerServing` (EFSA leaflet values, H table): espresso 80 (60 mL), filter 90 (200 mL), black tea 50 (220 mL), cola 40 (355 mL), energy drink 80 (250 mL), decaf 10 (C), half-caf = half of filter 45 (C); instant coffee and green tea **unsourced** → counted as cups, `mg == null` (H Unverified), and any day containing them reports mg as "at least".
- `enum CupSize { small, usual, large }` multipliers 0.75 / 1 / 1.5 (C; H "multiplies by the person's cup size").
- `CaffeineLimits.forProfile(profile, gates)`: adult 400/day and 200 single dose (area 01 R18); pregnancy/breastfeeding 200/day (R19); 16–17 → 3 mg/kg/day when weight is known; unknown weight → words only, no mg limit shown; sleep note: ≥100 mg within ~8.8 h of usual bedtime (R20) when bedtime known (not asked yet → omitted).
- `taperSchedule({baselineMg, endMg, fasterSteps})` → weekly targets, 6 weeks (H "Goal structure (defaults)" 3–4, C):
  - base step = 90 mg if baseline ≥ 200, else 45; never more than baseline/4 per week (with `fasterSteps` and baseline > 400: exactly baseline/4);
  - a step that would cross below 100 mg/day is halved; once below 100, steps are halved;
  - rounded to 5 mg; never below `endMg`; stops early when `endMg` is reached; `hold()` repeats a week.
  - Cups view: target ÷ the person's usual drink mg, rounded to the nearest half cup.
- `dayMg(taps)`, `weekAverageMg`, `exceedsLimit`, `singleDoseOver200`.

### `progress.dart`
- Inputs: daily counts (`Map<DateTime,int>`), celebration days (excluded, H "Lapses"), goal (baseline per week, weekly target, startedOn).
- `WeekSummary {count, target, baseline, daysLogged, celebrationDays}` for the 7 days ending a date; `trend4` (last 4 weeks).
- `offerNextStep` when the weekly target was met in **3 of the last 4 completed weeks** (sweets, drinks, fast food; H S2) — always an offer; `offerEasier` after **2 consecutive weeks above** target (H S2). Caffeine: weekly schedule, next week's target applies automatically unless "hold" (H S2), with a day 1–2 in-app check-in after each step (`withdrawalCheckDue`).
- `daysAtOrUnderThisMonth` (per-day kinds, daily goal = weekly target / 7, rounded down, C): never resets mid-month (H S1).
- `firstWeeklyTarget(baseline)`: one less a day than usual for per-day kinds (baseline/day − 1, ×7, floor 0), one fewer per week for fast food, minimum 0 only if baseline is 0 (H S2).
- Nothing judges a day: no red, no "over".

### `wording.dart`
- `cutDownBannedWords` (EN + RO, from H "Wording rules"), `bannedIn(text)` for tests.
- Reflection lines keyed by kind (H S7) — returned as keys; the app holds the copy.

### Reminder: user-scheduled cue reminder (`reminders.dart`, shared file, small change)
- `ReminderSettings.cue: CueReminder? {minute, weekdays}` (one at a time; the existing "One small step" plan may later use it too).
- `Reminder.cue(date, minute)`; `plannedFor` adds it on its weekdays, outside quiet hours, not on "Not today", not during safety pause or `pausedUntil`. **Budget:** one shared budget = `perDay`; user-scheduled outranks capture (0012 §1), so on a cue day one capture slot (the earliest) is dropped to keep the total ≤ perDay. `perDay == 0` → no cue reminder. Gated (0003) → total ≤ 1.
- Generic text: "Your HH:MM plan" (0003 part 6).

## App (`app/lib/features/cut_down/`)
- `cut_down_state.dart`: persisted record `cutDown` v1: `{goal?, counts: {date: n}, taps: [{date, minute, drink, size}] (caffeine), celebration: [dates], lostControl: [dates], doctorKnows, plan: {cue, action}, environment: id?, history: [{kind, startedOn, endedOn}]}`. Cleared by delete-all (registered with the existing record list).
- `cut_down_copy.dart`: all strings (EN), RO goal names kept for the language switch (the app is still English-only beyond the tab bar).
- Screens (pushed `NouriBackPage`s, Warm editorial tokens):
  1. `/cut-down` **picker**: "Cut down on something" — four goal cards with one line each; the current goal shown first with Change / Stop. Gated forms explain themselves kindly ("Nouri keeps this one to swaps and adds for you", no reason asked).
  2. `/cut-down/:kind` **setup** (one scrolling page, sections): (a) "In your words" optional chips ("hard to stop once I start", "out of habit", "for energy", "it's quick", …) → one reflection line; (b) baseline: "On a usual day, about how many…?" stepper (or "count for a week first"); caffeine: drink type + size chips; (c) the goal: suggested first weekly target with − / +, "less" vs "stop one thing" (full form only), end goal chips; caffeine: taper preview table (weeks, cups or mg); (d) one swap from the ordered list; (e) one if-then plan (template + negation check, reusing `avoidanceIn`); (f) one environment idea; (g) optional cue reminder (time + days) with the budget note; Save.
  3. **Today card** (`CutDownCard`, in "This week"): goal name, today's count with a one-tap **+1** (caffeine: drink chips) and undo, week so far in words or numbers, "Had more than planned" → lapse sheet (one kind line, one next step, optional cue chip, "lost control" chip, "mark as celebration"), caffeine "Hold this step" and the day 1–2 check-in, next-step / easier offers.
  4. Safety interstitials: clozapine/lithium "Talk to your doctor first" with "My doctor knows"; pregnancy fixed-limit explainer; under-18 words-only card; headache red flags line on the caffeine check-in ("A sudden, severe headache, or one with fever, stiff neck, confusion, weakness or vision changes, is not withdrawal: get help now" → `/emergency` for level 3).
- Entry points: Me › "Cutting down" row; the "One small step" screen gets a link "Want to cut down on something instead?". Today stays quiet: the card appears only when a goal exists (0012: no new nudges).
- Shared files (keep tiny, list in report): `router.dart` (2 routes), `today_screen.dart` (1 card), `me_screen.dart` (1 row), `habit_screen.dart` (1 link), records registry / delete-all, `reminders.dart` + `reminders_state.dart` + banner copy (cue reminder), `engine.dart` (1 export).

## Plug-in to phase 6 (for the orchestrator)
- Phase 6's `Adaptation` can consume `CutDownAccess` as an extra input source: D10 `triggerFoodDistance` is never set by a cut-down goal while the ED gate applies (already true here); D5 `form` words-only = our numbers-off; D8 `bannedWords` should union `cutDownBannedWords`; D3/D4 reminder offers must count the cue reminder as user-scheduled.
- `medicines.dart` here should be replaced by phase 6's `medicine_classes.dart` (add lithium/clozapine/fluvoxamine/ciprofloxacin/levothyroxine/sulfonylurea classes there).
- Phase 6's `SafetyPause` (level-2 mental-health finding) must pause cut-down counting and the cue reminder: our state reads `ReminderContext.safetyPause` already; counting pause is a one-line check to add at merge.

## Checks per slice
`dart format --line-length 120`; `dart analyze --fatal-infos` / `flutter analyze --fatal-infos` clean; engine `dart test`, app `flutter test` green with new tests (eligibility exhaustive over gate × kind × medicine × life stage; taper arithmetic; progress offers; banned-word scan over all copy; cue reminder budget); goldens for new screens; web build under `/nouri/` (390×844) with a Playwright walk of the new flow and `tool/web_walk.mjs` still passing.

# Phase 8 design: habit-reduction goals ("Cutting down")

The spec the build slices follow. This is v3: the safety and engineering design reviews are applied, and the log is at the end. Every behaviour and safety choice comes from `research/behaviour/habits.md`, cited as **H** plus a section, e.g. H S2, H "Coffee and caffeine", H "Who gets what". The spec also draws on 0003 (safety), 0012 (behaviour defaults and reminders) and 0015 ("Habit-reduction goals").

**habits.md holds the exact numbers. Where this spec and habits.md differ, habits.md wins, unless this spec states a more protective choice.** In code, every rule cites H and its grade in a doc comment. Numbers marked **C** are design choices, to be tuned on Nouri's own data.

## What the person gets
Goals anyone can choose. They are goals, not diagnoses, named as Daniel named them:
- **Sugar.** "Fewer sweet drinks" (`sweetDrinks`) or "Fewer sweets" (`sweets`). These are two goals and only one is active at a time (H "Two goals, one module"). If the person picks "Both", Nouri starts with drinks and queues sweets.
- **Caffeine.** "Less coffee or caffeine" (`caffeine`), with the chips "Less coffee", "Less caffeine overall", "No caffeine after lunch" and "Coffee-free".
  - The after-lunch cut-off is the person's usual bedtime minus 9 h. Bedtime is asked once, is optional and defaults to 23:00, which gives 14:00. It is stored in the cutDown record.
- **Fast food.** "Less fast food or takeaway" (`fastFood`). The person names what counts.

**One active reduction goal at a time** (H S1), plus at most one queued. Goals can be changed or stopped at any time.

**One plan at a time** (H S1 "One plan at a time"). The goal's if-then plan **is** the person's habit plan, stored through `habitProvider` (`habit_state.dart`). If a plan already exists, Nouri asks whether to replace it or queue the goal's plan. Nouri never runs two plans. A queued plan waits in the cutDown record.

The plan is offered after 1–2 weeks of cue chips, for the biggest cue (H S4). It is offered at setup only if the person asks for it.

## Release: what ships in the family build
**Caffeine ships only when all three of these are true:**
- (a) Its rules are in the engine.
- (b) The rows below are added to 0003 as tightenings, dated, in the same commit. CLAUDE.md allows tightening the boundary, never loosening it.
- (c) NICE CKS headache red flags and ICHD-3 8.3.1 have been opened, and `headache.dart`'s levels checked against them. The date of the check goes in 0003 (H "Caffeine withdrawal headache", H "Unverified"). This is a research step, not one for Daniel.
  - ~~**Status 2026-12-17: half done, still open.** ICHD-3 8.3.1, 8.3, 8.2 and 4.4 were opened and `headache.dart` checked against them, with the NHS "Headaches" page and the SNNOOP10 abstract (research/behaviour/headache-check.md, fact-checked: failed with fixes). Every fix is built (withdrawal wording only inside the withdrawal window; the over-a-week question; pain relievers on 10 or more days a month; the reworded and new red flags; a new medicine at level 1), with phase 4's typed-words rules raised to match, and the check is dated in 0003 part 2.4. **NICE CKS is still unopened** (host not reachable from the research session), so (c) is not met: `headacheLevelsChecked` stays false and caffeine stays behind the flag.~~ *(superseded 2026-12-17 by the status line below)*
  - **Status 2026-12-17: met.** ICHD-3 8.3.1 and NICE CG150 (standing in for NICE CKS, which refuses automated fetches) were opened and `headache.dart` checked against them; the CG150 fixes G1–G4 are built and were independently verified (every CG150 red-flag feature is asked on every headache path and ends at level 1 or higher). Dated in 0003 part 2.4 (gate note and decision note: CG150 stands in for CKS). `headacheLevelsChecked` is true, so **caffeine ships in the family build**; sweets, sweet drinks and fast food stay behind the flag. ~~Open, not blocking: re-fetch CG150 once from a session that reaches www.nice.org.uk;~~ *(2026-12-17: not needed, the independent fact-check re-opened CG150, HTTP 200)* Open, not blocking: open NICE CKS when it becomes reachable and add any extra flag as a tightening.
  - **Ships English-only (2026-12-17, browser review).** The caffeine card and the headache check-in are in English in both languages; the Romanian check-in questions (`redFlagQuestionRo` and the rest) are written but wait for a native speaker's review and the screens' Romanian. Until then, in Română the check-in opens with one Romanian line, in the person's form of address, saying the safety questions are in English for now and to call 112 if unsure and very unwell.
  - **"Very bad or unusual" with every answer no (2026-12-17, browser review).** Never called "common": it shows "a very bad or unusual headache is still worth a talk with your GP", and "hold this step" is pre-selected as for "hard" (`holdPreselected`). research/behaviour/habits.md says only that "very bad" opens the red-flag questions first; **no behaviour evidence exists** on what follows when every answer is no, so this is a Nouri choice (C), chosen because it only tightens (0003 part 2.4 "Review fixes after gate (c)").

~~Until (c) is done, caffeine also stays behind the flag.~~ *(superseded 2026-12-17 by the "Status 2026-12-17: met" line above: caffeine ships)*

The rows added to 0003:
- **Part 2.1:** the headache levels (SNNOOP10) and the lithium-during-caffeine-change trigger.
- **Part 4.4:** the insulin-omission trigger (H "More fixed rules"), and appetite suppression with caffeine (H "Who gets what", positive row).

**Sweets, sweet drinks and fast food do not ship** until a binge-eating screen exists in both languages (H "The binge-eating screen does not exist yet"; 0003 part 2.3) and the 0003 part 4.4 check-in opens on falling intake or weight (rule 9).
- They are built and tested in full behind the compile-time flag `NOURI_CUT_DOWN`, for example `--dart-define=NOURI_CUT_DOWN=sweets,fastFood`.
- The flag is off in the Pages and CI builds, which pass no defines.
- ~~The engine takes `BingeScreen {notAvailable, declined, negative, positive}`. The app passes `notAvailable` today.~~ *(superseded 2026-12-17, SG-21: next line)* The engine reads `BingeScreen {notAvailable, declined, negative, positive}` from the stored answer, `EatingScreen.binge` (phase 6b's three questions), in `SafetyGates.of` and `CutDownAccess.of` alike; no separate input.
- `cutDownShippable(kind, bingeScreenExists:, fourFourCheckInExists:)` is false for those three kinds.
- **Status 2026-12-17 (SG-21 wiring): still not met, two facts missing.** (1) `bingeScreenExists = bingeQuestionsInEnglish && bingeQuestionsInRomanian` in `app/lib/features/cut_down/cut_down_flags.dart`: English exists (phase 6b, merged), Romanian does not yet (phase 6b is translating by the 0003 part 4.1 method), so false. (2) `fourFourCheckInExists = false`: the check-in on this tree (`chat_me/eating_check_in_state.dart`) opens only on typed signals; nothing computes falling intake or weight (`CheckInInputs.intakeOrWeightFalling` and `CutDownAccess.of(fourFourAlert:)` have no caller that sets them), and its engine-owned questions and the deficit-advice pause are not built. The family build therefore still shows caffeine only.

A separate research workflow in this phase looks at the choice of instrument (gaps S1).

## Ground rules (non-negotiable)
1. **The 0003 gate overrides every goal.** When several rows apply, every restriction from every row applies (H "Definitions"; 0003 part 7). A rule may only tighten.
2. **Never confirm an addiction** (H S7).
   - Loss-of-control words lead to the binge-eating screen offer.
   - Insulin-omission words, and caffeine-to-skip-meals words, lead to the check-in (rule 9).
   - Banned words and phrases are owned by the engine (EN and RO). They are matched as whole words on folded text and tested against every string the feature shows. That includes "your sweet tooth will reset", "cravings vanish", any single withdrawal percentage and any painkiller name (0003 part 3; H "Taste message", H "Caffeine withdrawal headache").
3. **No streaks, resets, compensation, "detox" or forbidden lists** (H S2, "What does NOT work").
   - A step never sets a weekly goal of 0 by default.
   - A "none" end point is allowed only with a negative gate and for a single named item.
   - Nothing pairs coffee or diet drinks with hunger.
   - No praise for zero.
4. **The engine owns every number** (0005): eligibility, baselines, targets, offers, mg, taper, limits, red-flag levels, maintenance and drift. The app only words the outcomes.
5. **Reminders stay inside 0012's budget** (H "Reminders"). There are no new reminders by default. One cue reminder is optional; the person schedules it and it uses the shared budget (see Reminders). Caffeine check-ins are in-app, never pushes.
6. **Lock-screen text is generic**, for example "Your 15:00 plan". It never names a food, drink, count or goal (0012 §5; 0003 part 6). Cue copy is also tested against 0012 §5's banned list ("should", "must", "missed", …).
7. **Numbers-off mode** (H "Progress feedback").
   - The person's own occasion counts stay.
   - mg, grams, **kcal or any energy figure**, money and percentages are hidden.
   - No goal ever sets a calorie target (H "More fixed rules").
8. **No urge tool** until the hunger pre-check exists (H S5/S8, gaps S2). It is not built in this phase.
9. **The 0003 4.4 check-in is not built yet** (`gates.dart`: "the check-in itself is not built yet"). Until it is, `checkInWanted` shows a kind fixed message plus the SCOFF re-screen offer. Falling intake or weight (H "More fixed rules") has no signal yet, so the input `fourFourAlert` stays false. This is a named gap. It does not block caffeine; it does block release of the other three kinds, along with the binge-eating screen.
10. **Not built and named:**
    - The gaps S2 restriction-risk metric (≥4 caps or avoidances, H "Who gets what"). The engine exposes `countsTowardRestrictionRisk` (true while any count or estimate is kept, including in maintenance) for when the metric exists.
    - A monthly review, so H S9's monthly question waits for one.
    - SRBAI, so the cue step-down offer waits for it (see Reminders).
    - Auto-counting from meal logs (H S1, "Cross-counting") waits for the 0006 `sweet` and caffeine tags. The engine already ships the dedupe rule.
    - (Added 2026-12-17, final review.) The 0003 part 5 hydration watch has no app signal yet, so `hydrationWatch` is never passed. The energy-drink-with-alcohol line (`energyAlcoholLineDue`) waits for alcohol logging. `noEnergyCut` and `noMoney` are set by the engine and read by no screen, because no energy or money step exists yet; a screen that adds one must read them. ~~`noDistance` is read by no screen, because no distance step exists yet~~ *(corrected 2026-12-17, phase 8 review: a food-distance idea does exist, the sweets environment idea "Sweets in a box you cannot see into, on a high shelf" (H S5 [83]). The environment page and the card now leave it out under `noDistance` and in the add-and-swap form, so in this build, where every sweets goal is swap-first, it never shows.)* The stimulant palpitations or poor-sleep flag is not built.

## Engine (`packages/engine/lib/src/cut_down/`, barrel `cut_down.dart`, exported from `engine.dart`)

### `text.dart` (in `lib/src/`)
Move behaviour.dart's private `_fold` into a public `foldText`, plus `wordsIn(text)`, which splits on non-letters. `avoidanceIn`, `wording.dart` and `medicines.dart` all share them. Matching is on whole words and phrases, never substrings: "sin" must not match "since", and "earn" must not match "learn".

### `kinds.dart`
- `enum CutDownKind {sweetDrinks, sweets, caffeine, fastFood}` with `unit`: `perDay` for drinks, sweet moments and cups, `perWeek` for fast-food occasions.
- `enum CutDownMode {reduce, stopOne}`, `enum BingeScreen` and `cutDownShippable`.
- `EndGoal` per kind, each with a numeric weekly goal so that "reached" can be computed (H S9):

| End goal | Weekly goal | Grade |
|---|---|---|
| "1 a day" | 7 | from H |
| "a few a week" | 3 | C |
| "only when out" | the person's own estimate of times out a week (asked once, default 2) | C |
| "none" | 0, gated per rule 3 | from H |

- Caffeine end goals:
  - "Less caffeine overall": a mg/day target, the person's own number at or under 400.
  - "Less coffee": cups a day.
  - "No caffeine after lunch": a week is met when no caffeinated drink is logged after the cut-off. Decaf is excluded, and celebration days are left out.
  - "Coffee-free": 0 coffees, not shown under `noNone`.
  - **Reached for caffeine** = 4 consecutive weeks at the end target (H S9).

### `medicines.dart` (interim; replaced by phase 6's `medicine_classes.dart` at merge)
- `enum MedicineClass {clozapine, olanzapine, lithium, theophylline, fluvoxamine, ciprofloxacin, levothyroxine, bisphosphonate, maoiIrreversible, maoiReversible, stimulant, insulin, sulfonylurea}`.
- `Set<MedicineClass> medicineClasses(Iterable<String> typed)` matches INN and common brand names on folded text.
- Moclobemide (`maoiReversible`) gets **every** MAOI rule. "Reversible" is only a label and never weakens a row.
- **Known vs unknown.** Medicines are known only when `consent.conditionsAndMedicines && (medicines.isNotEmpty || noMedicines)`.
  - When they are unknown, caffeine setup shows one tap screen (H "Goal structure" step 1: ask when not known): "Do you take clozapine, lithium, theophylline or an MAO inhibitor?" The answers are "None of these", "Yes, and my doctor knows" and "Yes".
  - Only the answer is stored (`CaffeineMedicineAnswer`), never a medicine name (0003 part 6).
  - Until the person answers, caffeine access is `waitsForDoctor`.
  - With diabetes and unknown medicines, Nouri treats the person as on insulin or a sulfonylurea (more protective, C).

### `fasts.dart`
- `orthodoxEaster(year)`: Julian computus plus 13 days, valid 1900–2099.
- `inLongFast(date)` covers the four long fasts: Nativity 15 Nov–24 Dec, Great Lent, Apostles' and Dormition 1–14 Aug. **Only these hold steps.** Wednesday and Friday fast days do not (C).
- `celebrationPrefills(year, nameDay?)`: Christmas, Orthodox Easter, and the person's name day if they enter one. The person can untick any of them.
- `keepsOrthodoxFasts(Fasting?)` is true for general, strict and monastic.
- These dates are used only when the profile's `fasting` is Orthodox (H "Religious fasting and feasts").

### `eligibility.dart`: `CutDownAccess.of(...)`
Inputs:
- Required: `Profile profile`, `SafetyGates gates`, `CutDownKind kind`, `BingeScreen bingeScreen`, `List<DateTime> lostControlDates`, `bool doctorKnows`, `DateTime today`.
- Optional: `CaffeineWhy? why`, `CaffeineMedicineAnswer? medicineAnswer`, `bool fourFourAlert = false`, `bool hydrationWatch = false`.
- Medicine classes, age and the fast are worked out inside.
- It reads the existing gates rather than re-deriving them: `gates.age`, `NumbersLock.eatingAnswers` / `notScreened`, `DeficitBlock.*`, `LimitKind.fluid/potassium/salt`, `Condition.bingeEating/diabetes/quittingSmoking/adhd/kidneyDisease/highBloodPressure`, `Pregnancy.*`.
- An unknown age counts as not adult (more protective).

Output:
- `form`: the dominant screen state, in this documented order: `paused` > `waitsForDoctor` > `fixedLimit` > `cupsOnly` > `addAndSwap` > `swapFirst` > `full`.
- `Set<CutDownFlag>`: the **union over every matching row**. Flags never drop when a stronger form wins. They are `noCounts, noMg, noStopOne, noNone, noGrams, noMoney, noDistance, noDietDrinks, noWeightFraming, homeFraming, replaceVolume, noEnergyCut, fluidLimit, conditionLimitSwaps, maoiTyramineSwaps, plainWaterOnly, energyDrinksFirst, noStopAll, noDefaultHold, checkInWanted, askWhy, fastHoldsSteps, lapseUserOnly`.
- `Set<CutDownNote>`.
- `CaffeineLimit?`: the min() over every limit. Under `cupsOnly` it is shown as cups, for example "about 2 filter coffees".

Mapping (H "Who gets what"; each row is a test, plus the pairwise tests pregnancy×clozapine, under-18×pregnancy, positive gate×lithium, insulin×positive gate, and unknown medicines):

| Row | Sweets / sweet drinks | Fast food | Caffeine |
|---|---|---|---|
| SCOFF not taken or declined | `swapFirst` | `swapFirst` | `cupsOnly` + `askWhy` |
| Positive SCOFF, history yes or rather-not-say, `Condition.bingeEating`, or positive binge screen | `addAndSwap` (`noCounts`, `noMoney`, `noDistance`, `noNone`, `lapseUserOnly`) | same | `cupsOnly` + `askWhy` + `noNone` |
| Binge screen not available or declined | `swapFirst` | `swapFirst` | not triggered |
| Under 18 (or age unknown) | `addAndSwap` + `noDietDrinks` + `homeFraming` | same | `cupsOnly` taper to ≤ 3 mg/kg/day (`weightKg ?? 50`, "about") + `energyDrinksFirst` |
| Pregnant or breastfeeding | `swapFirst` + `noWeightFraming` | same | `fixedLimit` ≤ 200 mg/day + `noStopAll` + `noDefaultHold` + `noNone` |
| Trying to conceive | normal | normal | note: suggested end ≤ 200 mg |
| Clozapine, lithium, theophylline (or answer "Yes") | normal | normal | `waitsForDoctor` until "My doctor knows" (decaf counts as a change) |
| Diabetes + insulin or sulfonylurea (or medicines unknown) | `swapFirst` for **both** sweets and sweet drinks (H's type 1 rule cannot be told apart; C); diet-drink step allowed; notes `treatLowNeverCounts`, `tellTeamBeforeCut` | normal | normal |
| Clinician fluid limit | `fluidLimit` (volume-for-volume, no "add water") | same | same |
| 65+ | `replaceVolume`; `paused` if `hydrationWatch` | protein note | `replaceVolume` |
| BMI < 18.5 | `replaceVolume` + `noEnergyCut` | `noEnergyCut` | normal (not restricted) |
| Kidney disease, high blood pressure, potassium/salt limit | `conditionLimitSwaps` | `conditionLimitSwaps` (also on "better order") | normal |
| MAOI | `maoiTyramineSwaps` | same | note `maoiHeadacheRedFlag`, rise warning |
| Bisphosphonate | `plainWaterOnly` swaps (H S3, area 06 A14) | normal | normal |
| ≥2 lost-control tags in 14 days, or `fourFourAlert` | `paused` (counting and cue stop; GP line) | same | n/a |

Under `cupsOnly` the "why" question (sleep / jittery or anxious / stomach / money / health in general / appetite or weight / other) is asked at goal start, so it covers both the untaken and the positive gate. "Appetite or weight" gives `checkInWanted`, which carries the SCOFF re-screen. The goal can still start.

Notes from H "Who gets what":
- `doctorFirst`
- `helpfulToCut`: fluvoxamine or ciprofloxacin, unless a doctorFirst medicine is also present
- `levothyroxineTiming`: same gap with decaf
- `smokingStopped`: offer a one-step cut or half-caf; on clozapine or olanzapine the area 11 K4 smoking rule fires first
- `stimulantNote`: palpitations or poor sleep give a flag; using a stimulant or caffeine to skip meals gives `checkInWanted`
- `tryingToConceive`
- `fastHoldsSteps`: inside a long fast there is no new step, no stopOne and no distance. There is no new caffeine step in the fast's last week if the person reports feeling unwell.

**Rise warning (C).** A "sudden rise" is ≥ +100 mg/day against the person's 7-day average. It gets one in-app line:
- on an MAOI, the headache and blood-pressure line
- on fluvoxamine or ciprofloxacin, the A21 line

### `caffeine.dart`
- Drinks and mg per serving (H "Caffeine per drink", EFSA [9]). Copy always says "about".

| Drink | mg per serving |
|---|---|
| Espresso | 80 |
| Filter coffee | 90 |
| Black tea | 50 |
| Cola (355 mL) | 40 |
| Energy drink | 320 mg/L × volume: 250 mL = 80; 355 mL = 113.6, shown as "about 115"; 500 mL = 160. The label's mg/100 mL wins when given (EU "High caffeine content", H, C). |
| Plain / milk chocolate (50 g) | 25 / 10, shown only under "Less caffeine overall" |
| Decaf | 10 (C) |
| Half-caf | the regular cup ÷ 2 + 5: espresso 45, filter 50 |
| Large café brewed coffee (~473 mL) | a range, 188 mean (259–564) |
| Caffeine tablet or pre-workout | label mg, asked if missing |
| Instant coffee, green tea | `mg == null`, counted as cups; a day containing them reports "at least" |

- `CupSize` factors small 0.75, usual 1, large 1.5 (C).
- `DrinkAt {drink, size, minute}`. A baseline given as an estimate takes its times from the person's slot chips (morning 08:00, midday 12:30, afternoon 15:30, evening 19:00; C).
- **Limits** (H "Limits"): adult 400/day with a 200 single dose; pregnancy and breastfeeding 200/day; under 18 3 mg/kg/day. `cutOffMinute(bedtime)`.
- **`taperSchedule(List<DrinkAt> baseline, {required double endMg, bool quarterSteps = false}) → List<TaperWeek {List<DrinkAt> plan, double mg, bool halfSteps}>`**, following H "Goal structure" step 4:
  - `step = min(cup, 0.25 × start)`.
  - If start < 200: `min(cup/2, 0.25 × start)`.
  - `quarterSteps` (start > 400 only): `0.25 × start`.
  - Once `current − step ≤ 100`, use half steps from then on (sticky).
  - Each step is a drink change (cup → half-caf → decaf → none), choosing the drop closest to the step without going over. Afternoon and evening drinks go first.
  - **Golden test:** H's worked example 360 → 280 → 200 → 120 → 80 → 40.
  - Under 18 with `energyDrinksFirst`, energy drinks change first.
- `hold()` and `backOneStep()` (H "Caffeine withdrawal headache": hold or go back one step).
- `stopAll` with H's exact text (H step 7). It is not offered under `noStopAll`.
- **Swaps.** The swap list never contains energy drinks or cola for coffee (H S3).
  - `swapEffect` flags a change of ≥ 80 mg or ≥ 25% for the groups H names (H "More fixed rules").
  - Under a 200 mg limit, a swap that would exceed it is not offered.
  - For under-18s, energy drinks are never shown in swaps or recipes.
- **Energy drinks** (H "Energy drinks"):
  - Adults: ≥ 2 within 2 h gives the single-dose line (200 mg).
  - Logged with alcohol within 2 h gives the line at most once a month and never mentions amounts.
  - Under 18: a logged energy drink gets the fixed line.

### `headache.dart`: red flags before any withdrawal message (0003 part 2.1 rows)
`int headacheLevel({answers, pregnantOrPostpartum, maoi, lithium, age, daysSinceLastStep, inWindow, overAWeek, painRelievers10Days})` returns 0–3 *(parameters updated 2026-12-17 after research/behaviour/headache-check.md: `inWindow` from `inWithdrawalWindow`, the over-a-week answer, and pain relievers on 10 or more days a month)*. The levels follow H "Caffeine withdrawal headache" (SNNOOP10).

Check-in answers:
- fine / a bit
- hard (hold pre-selected, except under `noDefaultHold`)
- very bad or unusual: this opens the yes/no red-flag questions before any other text

The red-flag questions:
- the level-3 list
- the level-2 list
- "Have you had cancer or a weakened immune system?" (asked, never stored)
- "Have you given birth in the last 6 weeks?" (asked unless the profile's sex is male)

`pregnantOrPostpartum` is true for pregnant, for breastfeeding (stand-in, more protective) or for a yes to that question.

| Level | Trigger |
|---|---|
| 3 (112) | Any H level-3 item; lithium with confusion or unsteady walking; *(2026-12-17, raised to phase 4's level)* lithium with large, jerky shaking; a hard or very bad headache, or a pounding heart or stiff neck, on an MAOI (including moclobemide); a fever in pregnancy or after birth |
| 2 | H's level-2 items; ~~severe headache on an MAOI (including moclobemide);~~ *(level 3 since 2026-12-17)* new headache at `age` ≥ 50; lithium with ~~worse~~ a bit more shaking ("tell your doctor this week; a lithium level may be needed") |
| 1 | Still there more than 7 days after the last step; pain relievers on most days |

When the trigger fires:
- **Level 3:** the app holds a new `RedFlagStop` and opens `/emergency`.
- **Pregnant or postpartum:** a headache is never explained as withdrawal. The check-in is replaced by H's fixed text (level 2), and hold is not the default. For relief: "ask your midwife, pharmacist or doctor".

When the check-in runs:
- On days 1–2 after each step.
- Always, from the card's "Something feels wrong".
- A day-7-or-later follow-up after a step, when any earlier answer was a bit, hard or very bad.
- **For lithium users, every check-in** also asks the shaking, confusion and unsteady-walking questions (large, jerky shaking and a bit more shaky are separate questions since 2026-12-17).
- With any headache, on an MAOI it asks "Is your heart pounding, or is your neck stiff?", and unless the sex is male the fever question for pregnancy and after birth (added 2026-12-17, matching phase 4's `L3.maoiCrisis` and `L3.pregnancy`).

The check-ins stop once the caffeine goal is reached (H S9).

### `progress.dart`
Inputs are `Map<DateTime,int>` counts and a set of celebration days, using `addDays`/`daysBetween` from plan.dart.
- **Counted events** carry cue chips (where, with whom, tired, stressed, bored, treat; H S1), a `lostControl` chip and a `treatingLow` tag. **`treatingLow` events are excluded from every count** (H "Hypoglycaemia overrides everything").
- **First target:** `firstWeeklyTarget(usual) = max(1, usual − clamp(round(usual/4), 1, 7))`. Golden tests: 21 → 16 and 7 → 5 (H S2).
- **Advance offer:** ≥ 3 full weeks on the step, and the current goal met in 3 of the last 4 weeks. A week on an earlier step counts only if it met the current goal. **Ease offer:** 2 consecutive weeks above. Nouri never changes a goal by itself (H S2).
- **Diabetes on insulin or a sulfonylurea** (or medicines unknown):
  - Any logged low holds the step and repeats the "tell your diabetes team" line.
  - The line also comes before any cut of more than one sweet drink a day (H "Cutting sweet drinks on insulin").
  - Nouri never suggests carrying no sugar.
- **Regular-eating anchor**, for every sweets and sweet-drink goal (H "Sweets" step 3). If sweet moments follow a gap of ≥ 4 h without eating, the first plan offered is a planned snack, before any count or distance step.
- **Fast food:**
  - Baseline buckets 0, 1, 2, 3, 4–6, 7+ map to 0, 1, 2, 3, 5, 7 (midpoints, C).
  - Target: one fewer a week. From a usual of 1, "better order" instead.
  - Ladder (H "Less fast food" 4): one fewer (≥ 3 weeks) → plan the replacement night → better order → own ceiling.
  - Review at week 4. If "one fewer" was not met, offer "better order".
- **Celebration days** are removed from counts and the weekly goal is not prorated. A week with ≥ 3 of them shows "a special week" and is not judged (H "Lapses"). *(Added 2026-12-17, phase 8 review.)* A day is marked in advance only (H "Lapses": "in advance"; the lapse sheet never offers it after the fact): `celebrationMarkable` allows a later day, or today before its first tap; unmarking is always allowed.
- **"Days at or under your goal this month"** never resets mid-month.
- **2-week insight:** one insight from the cue map (H "Progress feedback").
- **Over-precision (C):** ≥ 3 edits of the same day's count on 2 days within 14 days gives a soft check-in and the SCOFF re-screen offer (H "More fixed rules").
- **Reached → maintenance** (keep counting / weekly estimate (default) / stop tracking). **Drift:** 2 consecutive weekly estimates above the end goal gives "restart at your last step" (H S9).
- **Dedupe:** a counter tap and a meal log within 30 min count once. An energy drink counts toward both caffeine and sweet drinks, and only the active goal's counter is shown. "Count sugar in my tea/coffee" is off by default. One container up to 500 mL = 1 (H "What counts").

### `wording.dart`
- `cutDownBannedWords`: EN and RO, from H "Wording rules", plus the taste-reset and percentage phrases.
- `bannedIn(text)`.
- `lostControlIn(text)`, which leads to the binge screen offer.
- `insulinOmissionIn(text)`, e.g. "skip my insulin to lose weight", "less insulin to make up for sweets". It gives a 4.4 check-in with SCOFF re-screen.
- `skipMealsWithCaffeineIn(text)`, e.g. "coffee so I don't eat", "energy drinks to skip meals". It gives `checkInWanted`.

All are matched as phrases on folded text, in EN and RO. Fixed copy is checked here too: the diet-drink label "a step on the way, not a health food" (adults only), "water is best" (shown once, as information) and the painkiller line "If you usually take a pain reliever, check whether it contains caffeine" (never a product name).

### Reminders (`reminders.dart`, shared file)
- `CueReminder {minute, weekdays}` lives **only** in `ReminderSettings.cue`. It is included in `==`, `hashCode` and JSON; a missing key means no cue. Its `copyWith` uses the `T? Function()?` pattern. `effectiveReminderSettings` and `steppedDown` keep it.
- `Reminder.cue(date, minute)` has kind `'cue'` and `isCue`. `isCapture` stays slot-based. `fromJson` handles `'cue'` before the slot lookup.
- **`plannedFor` does not plan the cue when:**
  - it is before the start, or during a safety pause, `pausedUntil`, Not-today or silence
  - perDay is 0
  - `eatingFlagsRose` is set (more protective)
  - it is in quiet hours
  - the goal is `paused`

  It still plans the cue on counted days and on `fewerDays`.
- **One budget.** The day's cap = `slotsOn(date).length`, which already applies min(perDay, gated 1, start weeks 1). On a day with a planned cue, keep `slotsOn(date).skip(1)`, so the total is ≤ cap.
  - In start weeks and when gated, the cue *is* the single reminder (user-scheduled outranks capture, 0012 §1).
  - Copy: "On your plan days this takes the place of the dinner check-in."
- **Ignored cues** (0012 "Ignored prompts"):
  - A cue `SlotRecord` lives in `ReminderState`. Ignored means no app open and no plan tap within 2 h.
  - 5 ignored pauses the cue for 7 days. The next 5 pause it for 14 days and bring the move / switch off / keep card.
  - Ignored cues never pause a capture slot (C).
- **Step-down** follows 0012's habit-plan rule and is always asked. It needs SRBAI, which is not built, so no step-down is offered until it is. The person can change or remove the cue at any time.
- **iPhone / Pages:** until a sender exists, the cue is an in-app banner only (0012 "Delivery").

## App (`app/lib/features/cut_down/`)
- **cutDown record.** `RecordType<CutDownRecord>(key: 'cutDown', version: 1)` holds:
  - goal and queued kind
  - counted events {date, minute, count, cue chips, lostControl, treatingLow}
  - caffeine taps {date, minute, drink, size}
  - celebration days and name day
  - `doctorKnows`, `CaffeineMedicineAnswer`, bedtime, why
  - queued plan, environment idea
  - check-in answers, maintenance mode, history

  It holds no active plan (that lives in `habitProvider`) and no cue (that lives in reminders). Delete-all and Export already cover every `nouri.*` key.
- **Sources.**
  - Today: `currentDateProvider`. Now: `clockProvider` with `minuteOfDay`.
  - Storage dates: `isoDate`/`parseIsoDate`.
  - `numbersShownProvider`, `profileProvider`, `gatesProvider`.
  - Never `DateTime.now`.
- **Screens.**
  - `/cut-down` picker: only visible kinds; the current goal first; gated forms explained kindly, with no reason asked.
  - `/cut-down/:kind` setup:
    - in your words → reflection (H's per-kind line only when the words carry its theme, `reflectionFits`; otherwise the person's words quoted back; added 2026-12-17)
    - the medicine question if needed
    - baseline
    - goal and end goal
    - taper preview
    - one swap
    - one environment idea
    - the optional cue with the budget note
    - safety interstitials
  - Today `CutDownCard`:
    - counter
    - caffeine chips
    - week in words or numbers
    - "Had more than planned" lapse sheet, never auto-opened under any eating-disorder flag
    - celebration marking, hold / back one step
    - "Something feels wrong" check-in
    - offers
    - the weekly estimate on `reviewWeekday` inside the review window, in maintenance
- **Entry points:** Me › "Cutting down" (last row of an existing card), and the "One small step" screen link ("part of your Cutting down goal"). Today stays unchanged without a goal.

## Build plan
Each slice runs `dart format --line-length 120` on its touched files, analyze `--fatal-infos`, and engine `dart test` / app `flutter test`. App slices also run the web walk in both builds.

**A. Engine** (packages/engine; pure Dart; every rule cites H and its grade)
1. `lib/src/text.dart` (new): `foldText`, `wordsIn`. behaviour.dart switches to them, with tests unchanged.
2. `cut_down/kinds.dart`, `medicines.dart`, `fasts.dart`, `eligibility.dart`, `caffeine.dart`, `headache.dart`, `progress.dart`, `wording.dart`, and the barrel `cut_down.dart`. Add one export line in `lib/engine.dart`.
3. Tests under `test/cut_down/`:
   - each H "Who gets what" row, plus the pairwise and unknown-medicine cases
   - the taper golden and the half-caf per cup
   - first target 21→16 and 7→5
   - advance and ease offers
   - `treatingLow` excluded; a low holds the step
   - fast-food buckets
   - Easter dates 2024–2030
   - every headache level, including lithium, pregnancy/postpartum and day-7
   - banned-word whole-word matching ("since", "learn" pass)
   - insulin-omission and skip-meal phrases in EN and RO

**B. Reminders and 0003** (one commit for the safety rows)
1. `reminders.dart`: `CueReminder`, `ReminderSettings.cue`, `Reminder.cue`, the cue SlotRecord, and the `plannedFor` budget.
   - Tests: JSON round-trip with and without the cue; old JSON still decodes; perDay 0/1/2/3 × gated × start weeks; Not today; safety pause; quiet hours; silence; `eatingFlagsRose`; ignored-cue pause.
2. App: `reminders_state.dart` `setCue`.
   - `reminder_copy.dart`: a cue case in `reminderMessage` and `nextReminderNote`, "Your 15:00 plan".
   - `reminder_banner.dart`: a cue branch before `switch (reminder.winBack)`, with "Open my plan" / "Later".
   - `reminders_screen.dart`: a cue row shown only when a cue is set, so reminders.png is unchanged.
3. `docs/decisions/0003-safety-boundary.md`: the part 2.1 headache and lithium-caffeine rows, and the part 4.4 insulin-omission and caffeine-appetite triggers, dated and marked "tightening".
   - `safety_state.dart`: `headacheRedFlagStop` and `lithiumCaffeineStop` in `redFlagStops`, with sourced headline and steps.

**C. App** (`app/lib/features/cut_down/`)
1. `cut_down_flags.dart`:
   - `const cutDownFlag = String.fromEnvironment('NOURI_CUT_DOWN')`, parsed to `Set<CutDownKind>` (unknown names ignored).
   - `cutDownFlagProvider`, following the `demoContentProvider` pattern; `testOverrides(cutDown:)` in test/support/seed.dart.
   - `visibleCutDownKindsProvider`.
2. `cut_down_state.dart`: the record, `CutDownController`, `cutDownAccessProvider`, `cutDownNumbersProvider` and `hasCutDownGoalProvider`. `stop()` clears the cue through `RemindersController.setCue(null)`.
   - Setup writes the plan through `habitProvider.notifier.save(...)` after the replace-or-queue choice.
3. `cut_down_copy.dart`: every string. A test scans it for banned words, painkiller names and the 0012 §5 list.
4. Screens: `cut_down_screen.dart`, `cut_down_setup_screen.dart`, and the widgets `cut_down_card.dart`, `lapse_sheet.dart` and `headache_check_in.dart`. Level 3 runs `ref.read(safetyProvider.notifier).hold(stop); context.go(Routes.emergency)`.
5. Shared edits, each kept small:
   - `router.dart`: `Routes.cutDown`, `Routes.cutDownKind`.
   - `today_screen.dart`: `if (ref.watch(hasCutDownGoalProvider)) const CutDownCard(),` after `HabitCard`, so no 12 px gap is added without a goal.
   - `me_screen.dart`: one row.
   - `habit_screen.dart`: one link.
6. Tests:
   - ~~The family build shows only caffeine, with the flag off and with the override on.~~ Superseded 2026-12-17 (final review) by the more protective Release rule above: until gate (c) is dated in 0003, the family build shows no goal and no Me row; `NOURI_CUT_DOWN=caffeine` shows caffeine (`headacheLevelsChecked` in `cut_down_flags.dart`). *(2026-12-17, later: gate (c) is met, so the original rule is back: the family build shows only caffeine, with the flag off and with the override on.)*
   - The record survives export and is cleared by delete-all.
   - Today goldens are byte-identical without a goal.
   - New goldens: picker, setup and card states.
   - Regenerate on purpose, and name in the report: me.png, me_middle.png, me_end.png, me_delete.png, (me_romanian.png) and habit.png.

**D. Browser**
1. `tool/web_walk.mjs`: a `--cut-down` argument and `cutDown: true|false` step options, filtered like `demo`. The new steps go after `plan-after-reload` and before the delete section, so only the last 3 screenshots renumber, and "setup-after-delete" proves the record is gone.
2. The family walk fails if "Fewer sweets", "Fewer sweet drinks" or "Less fast food" ever appears.
3. Both builds run under `--base /nouri/` at 390×844.

## Plug-in to phase 6 (for the orchestrator)
Connected on 2026-12-17, after phase 6 merged (a1ea473). Both flags stay independent: everything below is engine-only or a no-op while NOURI_CONDITIONS is empty, so the family build is unchanged (`Adaptation.none`, goldens and the web walk as before). Tests: `packages/engine/test/cut_down/phase6_plug_in_test.dart`, `packages/engine/test/reminders_test.dart` (cue group), `app/test/features/cut_down/phase6_plug_in_test.dart`, `app/test/features/cut_down/cut_down_copy_test.dart`.

- **Medicines: done.** `conditions/safety/medicine_classes.dart` is the one recognition table. `MedicineClass` gained clozapine, olanzapine, theophylline, fluvoxamine, ciprofloxacin, levothyroxine, bisphosphonate, maoiIrreversible, maoiReversible, insulin and sulfonylurea (appended). Two matchers, unioned: phase 6's prefix stems and phase 8's whole-word names; the new classes stay whole-word only (`cipro` would hit ciproheptadina, `aspart` magnesium aspartat). `psychiatric` is now lithium, antipsychotic or antidepressant only (insulin and levothyroxine never count). Clozapine and olanzapine imply antipsychotic; fluvoxamine, moclobemide and the MAO inhibitors for depression imply antidepressant (a tightening of the level-1 appetite rule); selegiline and rasagiline do not. `classesOf` keeps its wave-1 output; `medicineClassesOf` gives the full set. `cut_down/medicines.dart` keeps only the policy; "recognised" for caffeine still needs a phase 8 class, so a name only phase 6 knows (an antidepressant) still asks the one-tap question. `smokingRuleFirst` and `quitSmokingPrescriberNote` share `isClozapineOrOlanzapine`.
- **D8 banned words: done.** `bannedIn(text, tone:)` also matches the approaches' D8 words; `cutDownBannedWith(tone)` is the union. The copy test checks every cutting-down string against the union of every wave-1 approach's words. No screen calls `bannedIn` at run time, so nothing changes on screen.
- **D3/D4 cue as user-scheduled: done (no logic change).** The cue already takes a slot inside the day's number, so it counts inside D4's offer and `ReminderContext.offerCap`; D3's timing styles never move it. Doc comments in `reminders.dart` and `dimensions.dart`; tests for an approach cap of 1 with a cue, and a step-up that never counts the cue.
- **Safety pause: done in the engine and the app~~; no source yet~~** *(struck 2026-12-17, fix round: phase 4 stores a real pause, see below)*. `CutDownAccess.of(safetyPause:)` pauses every kind, caffeine included, with `CutDownPauseReason` so the card shows the right line (no reason named for a safety pause). A paused caffeine goal offers no next step and keeps the check-in and "Something feels wrong" (red flags are never paused). ~~The app's `safetyPauseProvider` feeds the goal and `ReminderContext.safetyPause`. **Gap:** nothing stores a `SafetyPause` yet (phase 6's level-2 pause screen and "I've got support" are not built), so the provider is null in every build.~~ *(superseded 2026-12-17 at the integration merge e2afbfe: next sentences)* Phase 4 now stores a real pause: typed chat (`startsSafetyPause`, every part 2.1 rule at level 2 or 3) and the emergency screen (`hold` on a part 2.1 rule) call `safetyProvider.notifier.startPause`, and only the person ends it (`endPause`). `safetyPauseProvider` is a bool (the emergency hold or a stored pause) and feeds `ReminderContext.safetyPause`; `safetyPauseRecordProvider` gives the stored `SafetyPause` to `cutDownAccessProvider`, so a caffeine goal (every kind) really pauses, its cue reminder is not planned (`cutDownCuePausedProvider`), and both come back after `endPause`. The emergency hold pauses the goal too while it is on, even for a rule that stores no pause (the headache stop). The goal's own check-in starts the same pause: the lithium 112 stop (`lithium-caffeine`, the same row as `L3.lithium`) and a yes to "a bit more shaky than usual" on lithium (`L2.lithiumShakingWorse`, as the same words typed in chat; 0003 part 2.1, the stricter of the two places wins). Tests: `app/test/features/cut_down/phase6_plug_in_test.dart` ("stored safety pause" group).
- **Urgency: done.** `headacheUrgency` and `headacheFinding` put the 0–3 levels on phase 6's `Urgency` (same thresholds). The ids live in `CutDownSafetyRuleIds`, outside `SafetyRuleIds.all` and not `mentalHealth`, so no headache ~~or lithium~~ finding starts the pause-all (0003 says "hold the step" there). *(lithium struck 2026-12-17: the check-in's lithium answers now start the part 2.1 pause through the app's safety state, as typed chat does; see "Safety pause" above.)* The check-in decides 112 by `Urgency.emergency`. ~~**Gap:** 0003 part 2.4's headache rows are still reached only from the caffeine goal's check-in; the free-text and symptom entry comes with phase 4's `checkRedFlags`.~~ Closed 2026-12-17 (after the phase 4 round 1 merge): phase 8 added the 2.4 rows and the lithium-shaking row to phase 4's rules, additions only (`L3.headacheRedFlag`, `L2.pregnancyHeadache`, `L2.headacheRedFlag`, `L2.newHeadacheOver50`, `L2.lithiumShakingWorse`; test set `phase8_2_4.json`), raised the check-in's MAOI and coarse-shaking levels to phase 4's, made the two medicine tables agree on lithium and MAO-inhibitor names (one shared test), and gave the typed chat the caffeine medicine answer and breastfeeding as context. Release gate (c) stays open.
- **Adaptation and CutDownAccess: done, one way.** `CutDownAccess.of(adaptation:)` reads D1 `noNewGoals` (a depression low period) as `approachHoldsSteps`: no next step, no new goal start, no stop-one. `foodRangeEffect` gives D10 trigger-food distance for sweets, sweet drinks and fast food, never under the eating-disorder gate (`eatingDisorderGateOn`, now shared with `Adaptation`). **Left:** `Adaptation.resolve` does not take goal effects yet, because nothing reads D10; add a `goalEffects` input, merged through `Dimensions.combine(eatingDisorderGate:)`, when a D10 consumer exists. D7's lapse script is not yet passed to the lapse sheet. `processOnly` feedback (ADHD, alcohol, binge eating) against a counted weekly target is unresolved (grade C), held, not blocked.
- **0003 part 4.4 (d) and (e): done.** `CheckInTrigger.insulinOmission` and `caffeineForAppetite`, with their `CheckInInputs`; `checkInWanted` and the reflection page's check-in come from `checkInTriggers`, so one decision carries the SCOFF re-screen. **Left:** the 4.4 check-in itself is not built; when it is, it replaces the interim screen and supplies `fourFourAlert`.
- **One fold: done.** `foldText` is `foldDiacritics` plus curly apostrophes: combining marks and invisible characters no longer split a word in the banned, lost-control or insulin-omission lists.
- **Safety review fixes (same day):** the caffeine medicine answer and "My doctor knows" are kept only under the conditions-and-medicines consent (asked for inline first; dropped on load and on withdrawal); "My doctor knows" is stored per doctor-first class and both are forgotten when a caffeine goal ends and at each new caffeine setup; on lithium, shaking after vomiting or diarrhoea is 112 (0003 part 2.1) and a sudden rise offers the lithium check-in; level 2 keeps "see a doctor soon" when lithium shaking is not the only reason. Second review (fixer): "Yes, and my doctor knows" (or "My doctor knows" after a plain "Yes", which now turns the answer into it) covers only the classes the answer stands for, never a doctor-first medicine typed later (`typedDoctorFirstClasses`); an invisible character between two words is read both joined and as a space, so it can neither split nor join a medicine name or phrase; the reminder cap from phase 6 D4 is documented and tested as limiting offers only.
- **Not changed:** phase 6's readiness. The insulin and sulfonylurea classes exist, but area 05 rule 7 (alcohol on glucose-lowering medicine) is not built, so the alcohol approach stays blocked on it. `free_text.dart` is phase 4's to replace and was left alone.

## Design review log
Two independent reviews: safety (S1–S25) and engineering (E1–E20). All findings were checked against habits.md, 0003, 0012 and the code on this branch.

| # | Finding | Result | Why |
|---|---|---|---|
| S1, E5 | A single `form` loses co-applying restrictions | Applied | H "Definitions": every restriction applies. Dominant `form` plus the union of flags and a min() limit; pairwise tests |
| S2, E4 | Unknown medicines are read as "none" | Applied | `withoutConditionsAndMedicines` empties the list. Known only with consent and (list or `noMedicines`); one-tap question; `waitsForDoctor` until answered; tap stored, never the name |
| S3 | Insulin-omission trigger missing | Applied | H "More fixed rules"; `insulinOmissionIn`, 0003 4.4 row |
| S4, E3(6) | "Ask why" missing for untaken SCOFF | Applied | H row 2 "as in the next row"; `askWhy` on both `cupsOnly` rows; skip-meal phrases; no hunger pairing |
| S5 | No 4.4 pause on falling intake or weight | Applied, gap named | `fourFourAlert` makes the goal `paused`. No engine signal exists yet (`gates.dart`), so this is a named gap that blocks the sweets release |
| S6, S7 | Lows not tagged and not holding the step | Applied | H "Hypoglycaemia", "Cutting sweet drinks on insulin"; `treatingLow`, hold on a low |
| S8 | Lithium shaking and the level-1 day-7 check never asked | Applied | Lithium questions at every check-in; "Something feels wrong" entry; day-7 follow-up |
| S9 | NICE CKS / ICHD-3 check missing from the release gate | Applied | H "Unverified"; release gate (c); a research step, not Daniel's |
| S10 | Stop-all and the pregnancy replacement missing | Applied | H step 7, pregnancy row; `stopAll`, `noStopAll`, `noDefaultHold`, midwife line |
| S11, E1 | Plan kept separate from "One small step" | Applied | H S1 wins; plan through `habitProvider`, replace or queue; offered after 1–2 weeks (H S4) |
| S12 | Cue reminder lacks the start-weeks, ignored and step-down rules | Applied | 0012; `slotsOn` already caps start weeks and gated days; cue SlotRecord; step-down waits for SRBAI (not built); `eatingFlagsRose` pauses it; iPhone in-app |
| S13 | kcal missing from numbers-off | Applied | H "Progress feedback" |
| S14 | Exact numbers missing or wrong (half-caf, 115, energy-drink lines, ≥3 celebration days, fast-food ladder, dedupe) | Applied | Taken from H, with the sections cited |
| S15 | End goals, postpartum, bedtime and the MAOI rise need values | Applied (C) | 3/week; own "times out"; breastfeeding or a birth question; bedtime default 23:00; +100 mg vs the 7-day average |
| S16 | MAOI, fluvoxamine, cipro, smoking, stimulant, levothyroxine and bisphosphonate rows incomplete | Applied | Moclobemide gets every MAOI rule; olanzapine and bisphosphonate classes; K4 precedence; rise warning |
| S17 | Diabetes swapFirst covered sweets only | Applied | More protective; both goals; diet-drink step kept (H [102]) |
| S18 | Pregnancy for sweets and fast food fell to `full`; evidence note | Applied | `swapFirst` + `noWeightFraming`; the note drops its weight sentence (H "Less fast food") |
| S19 | Over-precision, restriction-risk metric, lapse user-only | Applied | C threshold; metric not built, so it is named and exposed; `lapseUserOnly` |
| S20 | Drink table divergences | Applied | Computed from 320 mg/L; chocolate; café range; size factors (C) |
| S21 | Energy-drink and under-18 rules missing | Applied | H "Energy drinks"; `energyDrinksFirst`; swap exclusions |
| S22 | Counting rules and cue chips missing | Applied in part | Cue chips, dedupe, cross-count and tea toggle are in the engine. Auto-counting from meal logs is deferred: the 0006 tags do not exist |
| S23 | Regular-eating anchor only on `addAndSwap` | Applied | H "Sweets" step 3: every sweets and sweet-drink goal |
| S24 | Fast-food buckets, advance detail, caffeine reached, monthly question | Applied | Buckets 5 and 7 (C); the monthly question waits for a monthly review (not built) |
| S25 | Fasts: name day, unwell in the last week, Wed/Fri | Applied | Name day entered by the person (no name-day data); only the long fasts hold steps (C) |
| S26 | Wording extras (taste reset, %, painkiller, diet label, back one step, home framing) | Applied | H "Taste message", "Caffeine withdrawal headache", S3 |
| S27 | `swapNotDrop` merged groups that differ | Applied | `replaceVolume`, `noEnergyCut`, `fluidLimit`, hydration pause, `conditionLimitSwaps`; caffeine unrestricted at BMI < 18.5 |
| E2 | Taper from mg alone cannot reproduce the golden | Applied | `taperSchedule(List<DrinkAt>)`; estimate times come from slot chips (C) |
| E3 | Eligibility inputs missing or duplicated | Applied | `lostControlDates`, `doctorKnows`, `why`; medicines and fast worked out inside |
| E6 | `Reminder` assumes a slot or a win-back | Applied | `Reminder.cue`, `isCue`, fromJson order, copy and banner branches |
| E7 | The cue budget must come after the existing caps | Applied | `slotsOn(date).skip(1)` on cue days |
| E8 | Level 3 has no RedFlagStop | Applied | `safety_state.dart` added to the shared files and slice B |
| E9 | Postpartum, cancer and age inputs | Applied | Check-in questions, never stored; `age` from gates |
| E10 | No bedtime stored | Applied | Asked once, stored in the record |
| E11 | No monthly review; weekly estimate hook | Applied | On CutDownCard, inside the review window |
| E12 | A shrunk card still adds a 12 px gap | Applied | `if (hasCutDownGoal)` in today_screen |
| E13, E15 | Goldens and walk renumbering | Applied | Named regenerations; steps placed late |
| E14 | Substring banned-word matching | Applied | Shared `text.dart` fold, whole words |
| E16 | Flag pattern | Applied | `demoContentProvider` pattern; `testOverrides(cutDown:)` |
| E17 | Cue stored twice | Applied | Only in `ReminderSettings.cue` |
| E18 | Unknown age | Applied | Counts as not adult |
| E19 | First-target formula ambiguous | Applied | `max(1, usual − clamp(round(usual/4),1,7))`; goldens 21→16, 7→5 |
| E20 | Date and clock sources | Applied | `currentDateProvider`, `clockProvider`, `isoDate` |

No finding was rejected outright. Some were narrowed: S22 (auto-counting from meal logs deferred) and S12 (step-down waits for SRBAI). In both cases the reason is that the input does not exist, and both are named as gaps rather than guessed.

# Phase 6b design: condition approaches, wave 2

The build spec for wave 2, in the same shape as [phase-6-conditions-design.md](phase-6-conditions-design.md) (wave 1, merged; report in [phase-6-conditions.md](phase-6-conditions.md)). Branch `claude/phase-6b-conditions`.

**Sources.** Decision 0015 item 9 (Accepted), 0003 parts 1, 2.1–2.3, 3, 4.1, 4.4, 5, 6, 7. Research: `research/behaviour/conditions/README.md` §3.3, 3.4, 3.7, 3.9, §4, §5, §6, §10; `mood-anxiety.md`; `other-and-model.md` (A1–A4, B5, B6); `research/behaviour/gaps.md`. New research for this phase, read in full: `pain-fatigue.md` ([P1]–[P11]; NICE NG206 and NG193 opened), `medicines-weight.md` ([MW1]–[MW37]), `wave2-evidence.md` (verification of every wave-2 citation, new [Q1]–[Q30]).

**Grades** as everywhere: **A** = meta-analysis or systematic review of RCTs, or a guideline built on one; **B** = RCT or consistent cohorts; **C** = single study, observational, expert, qualitative or a Nouri design inference. A guideline whose recommendation rests on weaker evidence is cited as "A guideline; C beneath" and coded `Grade.a` with that note. Every feature change is grade C unless the source grades it (README §3).

## Goal

Build the six remaining approaches of 0015 item 1 on the wave-1 framework: **anxiety; bipolar disorder; autism, ARFID and narrow eating; insomnia; memory problems; chronic pain or ME/CFS** (one reported condition, `Condition.chronicPainOrMeCfs`, whose approach applies the chronic-pain rules or the ME/CFS rules from one inside answer). Add every safety rule they depend on as engine code with tests, and their readiness records. Everything stays behind `NOURI_CONDITIONS`; nothing ships in the family build.

## Status

- **Research: done.** All six approaches are researched (chronic pain and ME/CFS separately, so seven topics). Chronic pain and ME/CFS, held back by 0015 item 9 "after NICE NG206 and the pain-medicine research", are **unblocked** by `pain-fatigue.md` and `medicines-weight.md` (verdicts below).
- **Build: not started.** This spec is the input.
- **Shipping: blocked for all seven**, as for wave 1: no app safety flows, no independent verification, and for anxiety and bipolar disorder the helplines are not phoned (Waiting on Daniel item 3). `familyBuildApproaches` stays empty.

## Done criteria (each one checkable)

1. `wave2Approaches` holds exactly six approaches (anxiety, bipolarDisorder, autism, insomnia, memoryProblems, chronicPainOrMeCfs), `allApproaches` holds 11, and `approachFor(c)` returns one for each of those 11 conditions and null for the six medical conditions.
2. Every change and every approach cites ≥ 1 `Evidence` whose ref or section exists in the named research file, with the grade that file gives (the existing evidence test, extended to the new files).
3. Every change id, inside-question id and safety-rule id in this spec exists in code with the exact string given here; no other wave-2 id exists (a test lists them).
4. Every new dimension value has one combining rule, is covered by `Dimensions.combine`, and the protective ones are in `isAtLeastAsProtectiveAs`.
5. The exhaustive test runs every subset of the 11 approaches (2,048) against the variant rows of "Test plan", with no `UnresolvedClash`, `SafetyGates` unchanged, and adding any approach never less protective.
6. Each new safety rule (ids in "New safety rules") exists in `conditions/safety/` with tests, and has a `SafetyRuleReadiness` record whose `ready` is false.
7. `approachSafetyRules` has an entry for each of the 11 conditions; `mayShip` is false for all 11; `familyBuildApproaches` is empty; a test fails if any is added.
8. Consent × safety tests pass (list under "Test plan"), including: withdrawing consent leaves no stored field derived from a condition or a medicine.
9. The pages build defines no `NOURI_CONDITIONS`; a flag-on build with all 11 names shows the new preview questions and adapts lines; the family build shows nothing new (Playwright at 390×844; `node tool/web_walk.mjs --no-demo` passes).
10. All checks under "Checks for every slice" are green, and what could not be checked is named in the phase report.

## Ground rules (non-negotiable)

Wave 1's eight rules hold unchanged:
1. **Never diagnose, never infer.** An approach exists only when the person reported the condition (under the "conditions and medicines" consent) **and** opted in. Nothing switches on by itself. Missing logs, missed reminders or app use never count (0003 2.3; other-and-model B6).
2. **Safety keys on symptoms, answers, medicines and age, never on an approach** (0003 2.3). No approach changes `SafetyGates`, the 4.2 floors or the 4.4 alerts. The resolver may only make protective outputs more protective.
3. **The eating-disorder gate overrides every approach** (0003 4). It also removes the new "widen your foods" value (below).
4. **No approach ships before its safety rule** (0003 2.3; 0015 decision 6). Every wave-2 approach is behind the flag, off in the family build.
5. **Helplines: only 112** until each line is phoned (0003 2.2).
6. **Household members never see conditions**; nothing condition-related in notifications (0014; 0015 decision 7).
7. **The language model would see only dimension tags**, never the condition (0015 decision 7).
8. Repo is public; no personal data; short quotes only.

Added for wave 2:

9. **Phases 4 and 8 are editing the shared safety files** (the red-flag files `packages/engine/lib/src/safety/*`, `app/lib/features/chat_me/safety_state.dart`, `packages/engine/lib/src/reminders.dart`, `docs/decisions/0003-safety-boundary.md`). Wave 2 touches them **minimally** and only the files listed in "Shared files touched". It never edits `safety/red_flag_rules.dart`, `safety/mind.dart`, `safety/red_flags.dart`, `safety/medicines.dart` or `safety_state.dart`. Where a phase-4 free-text rule would need a new pattern, wave 2 writes a hand-off note (phase report, "Hand-offs"), not code.
   - 2026-12-17 (audit BPS-14): phase 6's `conditions/safety/free_text.dart` and its own tests are deleted; free-text red flags are phase 4's `checkRedFlags` only, and readiness names phase 4's `typedChatReleased` gate (blocker `typedChatNotReleased`).
10. **Medicine rules key on the medicine, not on the approach.** The lithium plan block and the medicine-weight notes apply to anyone whose medicine list has the class (0003 2.3), with or without an approach.
11. **A guideline "do not" is kept even where trials lean the other way**, when Nouri cannot do the monitoring the trials had (ME/CFS: pain-fatigue F1). 0003 can be tightened, never loosened.
12. **Cite the source file, not the README section,** for anything the README has not yet absorbed (`pain-fatigue.md`, `medicines-weight.md`, `wave2-evidence.md`), so the evidence tests do not depend on the docs slice.
13. **Corrections from `wave2-evidence.md` Part 1 are binding:** [M18] supports lithium weight gain only, not salt and fluid (that rule cites the label, unverified); [O32] is uncontrolled; [O1] is very uncertain (3 studies); [O13] says nothing about harm ("never run sleep restriction" is a scope choice, C); "no reminder for a meal already logged" is a design inference (C); [N19]'s reinforcement loop is a proposed model.

## Engine layout (`packages/engine/lib/src/conditions/`)

New and changed files, by slice (see "Slices"). Exported as in wave 1 through `conditions.dart` and `safety/safety.dart`.

### New dimension values (`dimensions.dart`)

Every change below maps onto the **existing** ten dimensions. Where no existing value fits, this table names the exact new field, its type, its neutral value and its combining rule. "Protective" fields go into `isAtLeastAsProtectiveAs`; the others do not, because no approach makes them less protective.

| Dim | New field | Type, neutral | Combining rule | Protective? | Set by | Why a new value |
|---|---|---|---|---|---|---|
| D1 | `activity` | `enum ActivityStance { normal, noMoreIsBetter, noEscalation, noActivityNudges }`, `normal` | **Most protective wins** (enum index max), as 0015 decision 4 says for activity. The values are **cumulative**: each one forbids everything the lower values forbid, so `noEscalation` also bans "more is better" framing and `noActivityNudges` also bans both (review fix: without this, bipolar plus chronic pain would lose bipolar's rule) | yes | bipolar (`noMoreIsBetter`), chronic pain (`noEscalation`), ME/CFS (`noActivityNudges`) | No activity value exists. Meaning: `noMoreIsBetter` = activity never shown as "more is better", no "do more" pushes ([M26] C); `noEscalation` = a movement goal only if the person chooses it, sized by them, never raised by Nouri ([P3] 1.2.2, [P4] A; app rule C); `noActivityNudges` = no exercise, step, active-minute or "go for a walk" suggestion from any source (other approaches and 0012 defaults included), no scheduled or automatic increase, no prompt to return to an earlier level after a flare-up, no activity or heart-rate logging asks ([P1] 1.11.2, 1.11.9, 1.11.14–16, 1.11.7; A guideline, C beneath) |
| D1 | `sleepGoalOffered` | bool, false | or | no | insomnia | The opt-in "more sleep" if-then goal is a new goal type ([O15] B) |
| D2 | `noFastingPlans` | bool, false | or | yes | bipolar | No fasting, time-restricted-eating or meal-skipping plans offered ([Q6], [Q10] C). Separate from the lithium safety rule, which keys on the medicine |
| D3 | `notAfterWeighing` | bool, false | or | no | anxiety | "Never right after weighing" (README §3.3, C) |
| D3 | `skipIfLogged` | bool, false | or | no | memory | No reminder for a meal already logged (design, C; `wave2-evidence.md` §1.6) |
| D3 | `oneTapDone` | bool, false | or | no | memory | One-tap "done" on the reminder (other-and-model A4, C) |
| D3 | `quietWindows` | `Set<QuietWindow>` (`QuietWindow(startMinute, endMinute)`, may cross midnight), empty | **union**: a minute is quiet if any window covers it | yes (superset) | insomnia (from the sleep-window answer) | No reminders in the person's own sleep window (other-and-model A3, B6; C). Read by the new `sleep-window-quiet` rule |
| D5 | `minTrendWeeks` | int?, null | max (longer smoothing is calmer) | yes | anxiety (4) | "Weight as a 4-week trend" (README §3.3, C). Never touches the 0003 4.4 rapid-loss window, which has its own 3-week rule |
| D5 | `nutrientGapsInWords` | bool, false | or | no | autism | Nutrient gaps named in words, never as a shortfall number (README §3.7, C) |
| D5 | `possibleCausesOnRequest` | bool, false | or | no | anxiety (only on the person's answer) | Level 0–1 possibilities spotted from logs wait in a visible "worth checking" list (README §3.3; 0015 decision 5). Never level 2–3, never a symptom the person raised: enforced by the `possible-causes-hold-guard` rule |
| D7 | `safeFoodDaysNeverLapse` | bool, false | or | yes | autism | "Eating only safe foods is never a lapse" (README §3.7, C) |
| D8 | `noCureClaims` | bool, false | or | yes | chronic pain or ME/CFS | No diet, supplement, exercise or weight loss presented as a cure or a fix ([P1] 1.11.14, 1.12.15, 1.12.24; [O9], [O10]; [P5], [P8], [P9]) |
| D9 | `shortSleepCheck` | bool, false | or | no | insomnia | "Slept badly?" tap: plan, don't target, expect more hunger (gaps S5, A for the intake effect; C for the tap) |
| D10 | `safeFoodsFirst` | bool, false | or | yes | autism | Plans and nutrient goals start from the person's safe foods (other-and-model A1, C) |
| D10 | `sensoryAvoid` | `Set<SensoryAvoid>` (`textures`, `strongSmells`, `mixedFoods`, `foodsTouching`), empty | union | yes (superset) | autism (from the answer) | Sensory needs respected like allergies (README §3.7, C). Never masks restriction (existing `MaskingLabel.safeFoods`; 0003 2.3) |
| D10 | `widening` | bool, false | or, **but removed while the eating-disorder gate applies, the adult BMI is below 18.5, or the person is under 18** (resolver; the under-18 removal is a review fix, design C, a tightening: adult BMI cut-offs do not cover children and the only treatment evidence is clinician-led [Q12]) | no | autism (opt-in only) | "Help widening your foods", one tiny step a week, chosen by the person ([Q12] C; no evidence for self-guided widening in an app, `wave2-evidence.md` §2.3). Falling weight or an open 4.4 check-in is handled by `arfid-widening-guard` |

Existing values reused (no change to their rules): D1 `pace`, `deficitPausedByDefault`; D2 `horizonDays`, `maxChoices`, `anchorMeals`, `standingShoppingList`, `noEnergyMeal`, `noCookOptions`, `predictableWeek`; D3 `fixedTimes`, `noRepeats`, `neverLateAtNight`, `neverNagAboutLogging`; D4 `offerUpTo`, `lowPeriod`; D5 `form`, `oneLineOneIcon`; D6 `ringEnoughDays`, `streaksHidden`, `noBadges`; D7 `script`; D8 `bannedWords`, `short`, `gentle`, `literal`, `noExclamation`, `oneIdeaPerMessage`.

**Combining notes (README §4, to be added by the docs slice).**
- `noActivityNudges` overrides every movement suggestion from any approach or default: depression's movement suggestions (mood F3; none is coded yet) and the chronic-pain movement goal. If a person has both pain and ME/CFS, the ME/CFS value wins (pain-fatigue "Chronic pain" rule 7).
- `widening` and `triggerFoodDistance` are both removed under the eating-disorder gate (gaps S2; exposure is clinician-led, [O33], [Q12]).
- Banned words never filter safety copy. Red-flag, level 2–3 and 112 messages are fixed text (0003 2), so "urgent" or "warning" may still appear there. A test checks that no `SafetyMessages` text is passed through a `ToneDimension` filter.
- `modelTags` gains: `no_more_is_better`, `no_activity_escalation`, `no_activity_nudges`, `no_fasting_plans`, `no_cure_claims`, `safe_foods_first`, `nutrient_gaps_words`, `hold_possible_causes`, `sleep_goal`. Never a condition name.

### Inside answers (`approach_state.dart`)

New nullable fields on `InsideAnswers`, with JSON keys of the same name, `copyWith`, equality and round-trip tests. Each answer belongs to one approach's `ApproachChoice`; field reuse across approaches is allowed because every choice has its own answers.

| Field | Type | Approach | Stored least |
|---|---|---|---|
| `numbersFeel` | `enum NumbersFeel { helpInControl, makeWorried }` | anxiety | |
| `possibleCausesWhen` | `enum PossibleCausesWhen { straightAway, whenIAsk }` | anxiety | unanswered = straight away (0003 part 1 default) |
| `wantsFixedMealTimes` | bool | bipolar | |
| `safeFoods` | `List<String>` of food ids from the bundled food data, at most 40 | autism | ids only, no free text |
| `sensoryAvoid` | `Set<SensoryAvoid>` | autism | |
| `wantsWidening` | bool | autism | default unanswered = no |
| `sleepStartMinute`, `sleepEndMinute` | int (0–1439) | insomnia | both or neither |
| `wantsUpToThree` | (existing) | memory | reused |
| `painOrFatigue` | `enum PainOrFatigue { chronicPain, meCfs, both }` | chronic pain or ME/CFS | unanswered applies the ME/CFS rules (more protective) |
| `ownActivityLevel` | String, at most 200 chars, never parsed | chronic pain or ME/CFS | the person's words only; never sent to the language model or any outside service, never in a notification or household view (0015 decision 7; review fix) |
| `activityLevelByClinician` | bool | chronic pain or ME/CFS | true shows "set by your clinician" (0003 part 7) |
| `lowPeriodSince`, `lowPeriodConfirmedOn` | (existing) | chronic pain or ME/CFS: the "Low energy today" state | same 7 + 7 day rule as depression (C) |

All of them are deleted with the approach record on consent withdrawal, on unticking the condition, on one-tap off and on delete-all (0003 part 6; 0015 decision 7).

### Resolver (`adaptation.dart`)

- Iterate `allApproaches` instead of `wave1Approaches`.
- `settledBySafety` gains: `anxiety.weight-trend` and `anxiety.numbers-worry` **keptOff** when `!gates.numbersAllowed` (the lock already hides more; "weight as a trend" would be untrue); `memory.no-new-deficit` **keptOff** when `!gates.weightLossAllowed`; `autism.widening` **keptOff** under the eating-disorder gate, adult BMI < 18.5 or age under 18 (age from `gates.ageGroup` minor or under16, already a resolver input; shown as "kept off by a safety rule").
- `Adaptation.lines` use the approach name ("Because you told Nouri about chronic pain or ME/CFS: …").
- No new resolver inputs. Signals the resolver cannot see (falling weight, an open 4.4 check-in, a stated sleep window) reach behaviour only through the safety functions below, which consumers must call.

## Approaches

Format per approach: changes (id, dimension, effect, default, switch, evidence), inside questions (EN; Romanian drafted by the slice and marked unreviewed), safety rules it depends on, verdict. "Switch: yes" = the person can turn the change off (0015 decision 2). Ids are final.

### 1. Anxiety (`Condition.anxiety`, name "anxiety")

**Why specific (approach evidence):** movement helps anxiety (median −0.42 vs usual care) `mood-anxiety.md` [M5] A (low-quality reviews); compassion-based work d 0.49 [M7] A; health anxiety goes with distressing searching r 0.62 `README.md` [N18] C; reassurance seeking keeps it going [Q20], [Q21] C; ambiguous information read as threat g 0.67 [Q23] C.

| Id | Dim | Effect | Default | Switch | Evidence |
|---|---|---|---|---|---|
| `anxiety.process-goals` | D1 | `pace: processOnly`. A weight goal the person sets stays (0015 decision 3) | on | yes | README §3.3 Goals (C) |
| `anxiety.predictable-week` | D2 | `predictableWeek` | on | yes | README §3.3 Planning (C) |
| `anxiety.calm-reminders` | D3 | `notAfterWeighing`, `noRepeats` | on | yes | README §3.3 Reminders (C) for `notAfterWeighing`; `noRepeats` design choice (C), not in the source |
| `anxiety.weight-trend` | D5 | `form: trend`, `minTrendWeeks: 4` | on | yes | README §3.3 Feedback (C) |
| `anxiety.numbers-worry` | D5 | `form: words` (the hide-numbers mode); applies when `numbersFeel == makeWorried` | on | yes | README §3.3 inside question (C) |
| `anxiety.worth-checking-list` | D5 | `possibleCausesOnRequest`; applies when `possibleCausesWhen == whenIAsk` | on | yes | README §3.3 Possible causes; [N18], [N19], [Q20], [Q21] (C); 0015 decision 5 |
| `anxiety.validate-first` | D8 | `gentle`, `noExclamation`, banned words `should/ar trebui`, `worrying/îngrijorător`, `alarming/alarmant` (ordinary copy only, never safety copy) | on | yes | README §3.3 Tone (C); [Q23] (C) |

Not a change, a content line in the adapts screen under the approach: "Talking therapy (CBT) helps health anxiety; your GP can refer you." [Q22] A. Never in a notification.

**Inside questions.**
- `anxiety.numbers`: "Do numbers help you feel in control, or make you more worried?"
- `anxiety.possible-causes`: "When Nouri spots something worth checking with a doctor, should it tell you straight away, or only when you ask? Urgent things are always shown straight away."

**Safety rules:** `mental-health-red-flags` (GAD-2 ≥ 3 → level 1, existing), `helplines-phoned`, **new** `possible-causes-hold-guard`. The eating-disorder signals ("the app makes me feel controlled", anxiety about eating) stay with area 09 and phase 4's `L2.eatingDisorder`; nothing new.

**Verdict:** research **unblocked** (mostly C, as README §10.1 rated it). Shipping blocked by the three rules above.

### 2. Bipolar disorder (`Condition.bipolarDisorder`, name "bipolar disorder")

**Why specific:** structured therapies cut recurrence OR 0.56 [Q1] A; social rhythm therapy lengthened time to a new episode and more regular routines went with fewer recurrences [Q2] B (later reviews mixed [Q3], [Q4], A low quality); too much or too little exercise may tip mood [M26] C; lithium weight gain OR 1.89 [M18] A/B (corrected claim); antipsychotic gain comes fast [M19] A; obesity and binge eating more common [M23]–[M25] C.

| Id | Dim | Effect | Default | Switch | Evidence |
|---|---|---|---|---|---|
| `bipolar.steady-goals` | D1 | `pace: steady` | on | yes | README §3.4 Goals (C) |
| `bipolar.no-more-is-better` | D1 | `activity: noMoreIsBetter` | on | yes | [M26] (C) |
| `bipolar.fixed-meal-times` | D2 + D3 | `predictableWeek`, `anchorMeals`, `fixedTimes`; applies when `wantsFixedMealTimes == true`. Copy: "part of a steady day", never "treatment" or "prevents relapse" | on (applies only on yes) | yes | [Q6], [Q7] (C: no trial of meal timing); [Q2] (B, routine generally) |
| `bipolar.same-time-reminders` | D3 | `fixedTimes`, `neverLateAtNight` | on | yes | README §3.4 Reminders; [M26] (C) |
| `bipolar.no-fasting-plans` | D2 | `noFastingPlans` (no fasting, time-restricted eating or meal-skipping plans) | on | yes | [Q6] ("investigational"), [Q10] (45% relapse in one Ramadan cohort) (C) |
| `bipolar.calm-tone` | D8 | `gentle`, `noExclamation` | on | yes | README §3.4 Feedback (C) |

**Inside questions.**
- `bipolar.meal-times`: "Would fixed meal times help?"
- Medicines are read from the profile's medicine list (0007), not asked again.

**Safety rules:** `mental-health-red-flags` (signs of a high → level 2 for everyone; lithium toxicity signs → 112; antipsychotic rapid gain → level 2; all existing), `helplines-phoned`, `binge-eating-screen` (binge eating after a high → the eating-disorder flow, README §3.4 Lapses; this keeps bipolar blocked until the screen is chosen, which is the more protective reading), **new** `lithium-diet-plans`.

**Verdict:** research **unblocked**. Meal timing has **no** evidence of benefit; it stays an opt-in routine aid. Shipping blocked by the four rules above.

### 3. Autism, ARFID and narrow eating (`Condition.autism`, name "autism, ARFID or narrow eating")

The setup checklist label changes from "Autism" to "Autism, ARFID or very narrow eating" (copy only, `setup_copy.dart`), so people with ARFID but no autism can report it. No new `Condition` value.

**Why specific:** ARFID in autistic groups about 11% from 3 small studies, very uncertain (3–36%), autism in ARFID about 1 in 6 [O1] C (corrected precision); nutrient gaps 32% in children with ARFID, may be overestimated [O2] C; the SCOFF misses ARFID (inference, C); autistic traits raised in anorexia [O4] C; treatment is clinician-led exposure with uncontrolled evidence [Q12], [O33] C, no adult RCT results yet [Q13]; autistic adults liked minimal, non-pushy apps and disliked the strain of keeping up [Q16] C; metaphors are harder [Q17] C.

| Id | Dim | Effect | Default | Switch | Evidence |
|---|---|---|---|---|---|
| `autism.safe-foods-first` | D10 | `safeFoodsFirst` | on | yes | other-and-model A1 (C) |
| `autism.sensory-needs` | D10 | `sensoryAvoid` from the answer (empty answer: no effect) | on | yes | README §3.7 Planning (C) |
| `autism.repeat-safe-meals` | D2 | `anchorMeals`, `predictableWeek` | on | yes | README §3.7 Planning; other-and-model B5 (C) |
| `autism.same-time-plain-reminders` | D3 | `fixedTimes`, `noRepeats`, `neverNagAboutLogging` (nothing piles up when skipped) | on | yes | README §3.7 Reminders (C); [Q16] (C) |
| `autism.nutrient-gaps-in-words` | D5 | `nutrientGapsInWords`. A blood-test suggestion goes through the 0003 part 1 path (not built) | on | yes | [O2] (C); README §3.7 Feedback |
| `autism.never-a-lapse` | D7 | `safeFoodDaysNeverLapse` | on | yes | README §3.7 Lapses (C) |
| `autism.literal-tone` | D8 | `literal`, `short`, `oneIdeaPerMessage` | on | yes | [Q17] (C, lab, indirect); co-design check open (other-and-model Q9) |
| `autism.no-streaks` | D6 | `streaksHidden`, `noBadges` | on | yes | [Q16] (C: strain of keeping up) |
| `autism.widening` | D10 | `widening`; applies when `wantsWidening == true`; removed under the eating-disorder gate, adult BMI < 18.5 or age under 18; one step a week, chosen by the person, stop any time | **off** | yes | [Q12] (C); `wave2-evidence.md` §2.3 (no evidence for self-guided widening) |

**Inside questions.**
- `autism.safe-foods`: "Which foods are your safe foods?" (pick from foods; at most 40)
- `autism.sensory`: "Any textures, smells, mixed foods or foods touching that you avoid?"
- `autism.widening`: "Would you like help widening your foods? You choose each step and can stop any time." (default no)

**Safety rules:** `check-in-4.4` (trigger c, narrowing range with falling intake or weight, and the ARFID question "yes" with falling: both existing; "safe foods" never masks them, existing `MaskingLabel.safeFoods`), **new** `arfid-widening-guard`.

**Verdict:** research **unblocked** (C throughout; widening has no evidence and stays default off). Shipping blocked by the two rules above.

### 4. Insomnia (`Condition.insomnia`, name "insomnia")

**Why specific:** sleep extension cut intake about 270 kcal/day in short sleepers (one RCT, 2 weeks) [O15] B; sleep loss raises intake (gaps S5, A). No evidence that meal timing treats insomnia [Q25]; late chronotypes eat less healthily (observational) [Q24] C. Sleep restriction is the most active part of CBT-I [O13] A; Nouri does not run it (scope choice, C, clinician-guided).

| Id | Dim | Effect | Default | Switch | Evidence |
|---|---|---|---|---|---|
| `insomnia.more-sleep-goal` | D1 | `sleepGoalOffered`: one opt-in if-then goal ("If it's 23:00, the phone goes in the kitchen") | **off** | yes | [O15] (B) |
| `insomnia.quiet-sleep-window` | D3 | `quietWindows: {sleepStart–sleepEnd}` from the answer, plus `neverLateAtNight` | on | yes | other-and-model A3, B6 (C) |
| `insomnia.short-sleep-days` | D9 | `shortSleepCheck` | on | yes | gaps S5 (A for intake); tap C |
| `insomnia.calm-tone` | D8 | `short`, `gentle` | on | yes | other-and-model B5 Chat tone (C) |

Never, for anyone (not a change, a content rule tested by a copy scan): sleep-restriction or time-in-bed advice, sleep-medicine advice (0003 part 3), "eat earlier to sleep better" ([Q25]: no evidence).

**Inside question.** `insomnia.sleep-window`: "When do you usually go to sleep and wake up?" (two times; both or neither).

**Safety rules:** **new** `sleep-window-quiet`. Signs of a high (little sleep with lots of energy) stay level 2 for everyone via `mental-health-red-flags`, which insomnia does not need to ship.

**Verdict:** research **unblocked**. Shipping blocked by `sleep-window-quiet` readiness only.

### 5. Memory problems (`Condition.memoryProblems`, name "memory problems")

**Why specific:** a reminder app gave a modest quality-of-life gain but no adherence benefit, with about 40% drop-out [Q26] B; more use of a reminder app went with better everyday memory [Q27] B; phone prompts raised on-time tasks 56% → 93% in 10 people [Q28] C; reminder tools need autonomy and personalisation [O17] C; electronic reminders supported after brain injury [O18] C; dysphagia common in dementia [O16] C.

| Id | Dim | Effect | Default | Switch | Evidence |
|---|---|---|---|---|---|
| `memory.fixed-reminders` | D3 | `fixedTimes`, `oneTapDone`, `skipIfLogged`, `noRepeats` | on | yes | [Q26]–[Q28] (B/C); `skipIfLogged` design C (`wave2-evidence.md` §1.6); `noRepeats` design choice (C), not in the source |
| `memory.up-to-three` | D4 | `offerUpTo: 3`; applies only when `wantsUpToThree == true` (never raises engagement by default, 0003 2.3) | on (applies only on yes) | yes | [Q26] (B, small effect) |
| `memory.simple-plans` | D2 | `anchorMeals`, `standingShoppingList`, `predictableWeek`, `maxChoices: 3` | on | yes | other-and-model B5 (C) |
| `memory.one-line` | D5 + D8 | `oneLineOneIcon`; `short`, `oneIdeaPerMessage`, `literal` | on | yes | other-and-model B5 (C) |
| `memory.no-day-counts` | D6 | `streaksHidden`, `noBadges` | on | yes | other-and-model B5 Welcome-back (C) |
| `memory.no-new-deficit` | D1 | `deficitPausedByDefault` (never lifts or replaces a 0003 block) | on | yes | other-and-model B5 Goals; area 04 L16 for older adults (A, indirect) |

No carer access (0015 answer 3; legal advice first). A household helper setting reminders [Q28] is **not** built.

**Inside question.** `memory.reminders`: "Would up to 3 meal reminders a day help?"

**Safety rules:** **new** `memory-red-flags`, `check-in-4.4` (weight loss and low intake are a safety signal, never progress; other-and-model A4).

**Verdict:** research **unblocked**. Shipping blocked by the two rules.

### 6. Chronic pain or ME/CFS (`Condition.chronicPainOrMeCfs`, name "chronic pain or ME/CFS")

One reported condition, one approach, two rule sets chosen by `painOrFatigue`: **chronic pain** rules, or **ME/CFS** rules for `meCfs`, `both` **and unanswered** (the more protective set; pain-fatigue "Chronic pain" rule 7). Splitting the `Condition` value would change `profile.dart` and the setup list (shared files) and need a migration that cannot infer which one a person meant; one inside answer avoids both.

**Why specific:** ME/CFS: NICE NG206 says do not advise exercise outside a specialist programme (1.11.9), do not offer fixed incremental increases (1.11.14, box 4), activity "never automatically increased" (1.11.2), new baseline after a flare-up only once stable (1.11.15–16) [P1] A guideline, C beneath [P2]; the trials lean the other way ([O11], [O12] A, contested), and Nouri follows NICE because it cannot see post-exertional crashes (C). No diet or supplement shown to help [P1] 1.12.24, [P8], [P9] C. Chronic pain: NICE NG193 offers supervised exercise and encourages staying active (1.2.1–2) [P3], [P4] A; no diet recommendation [P3], diet reviews uncontrolled [P5] C; weight loss eases pain a little and not in proportion to kilos [O9] A/C, no better than exercise alone in knee OA [O10] A (low to moderate credibility).

| Id | Dim | Effect | Applies | Default | Switch | Evidence |
|---|---|---|---|---|---|---|
| `pacing.no-activity-nudges` | D1 | `activity: noActivityNudges` | ME/CFS set | on | **no**: NICE "do not" (1.11.9, 1.11.14), and a switch would let Nouri propose exercise to someone with ME/CFS. The whole approach still has one-tap off | [P1] 1.11.2, 1.11.9, 1.11.14 (A guideline; C beneath, [P2]) |
| `pain.own-movement-goal` | D1 | `activity: noEscalation`: a movement goal only if the person picks it, sized by them, may stay flat for good; Nouri never raises it and never designs a programme | pain set | on | yes | [P3] 1.2.1–2, [P4] (A); app rule C |
| `pacing.low-energy-day` | D1, D2, D4, D6, D7 | "Low energy today" state (the existing low-period fields): `pace: noNewGoals`, `noCookOptions`, `noEnergyMeal`, `lowPeriod: true`, `ringEnoughDays: 3`, `script: oneKindLine` (no "why?"). Ending the state never brings an activity prompt | both sets, while the state is on | on | **no** (its own state is the person's switch, as `depression.low-period-reminders`) | [P1] 1.11.15–16 (A guideline); [P3] 1.1.15; state C |
| `pacing.low-effort-meals` | D2 | `noCookOptions`, `noEnergyMeal` | both | on | yes | [P1] 1.12.20 (A guideline, C consensus); other-and-model A2 (C) |
| `pacing.rest-not-lapse` | D6 + D8 | `ringEnoughDays: 3`, `streaksHidden`; `gentle`; banned `push through/forțează`, `no pain, no gain/fără durere, fără câștig`, `just a little more/doar puțin mai mult` | both | on | yes | [P1] 1.3.1, [P2] (C) |
| `pacing.no-cure-claims` | D8 | `noCureClaims` | both | on | **no**: it repeats NICE "do not" items and the [O9]/[O10] rule; a switch would allow cure claims | [P1] 1.11.14, 1.12.15, 1.12.24; [P5], [P8], [P9] (C); [O9], [O10] (A) |
| `pacing.own-level` | none (display) | Shows the person's own activity level (`ownActivityLevel`), "set by your clinician" if `activityLevelByClinician`. Only the person edits it; Nouri never proposes, dates or comments on the next step | ME/CFS set (pain set: shown, same rule) | on | yes | [P1] 1.11.2, 1.11.13; answers other-and-model question 13 (C) |

**Inside questions.**
- `pacing.which`: "Which fits you: chronic pain, ME/CFS, or both?"
- `pacing.own-level`: "If you have an activity level you keep to, you can note it here in your own words. Nouri never changes it." (optional; plus "Set with your clinician or physiotherapist?")

**Safety rules:** **new** `medicine-weight` (neutral notes for gabapentin and pregabalin, prescriber triggers; none for opioids: no evidence, [MW19] C), **new** `mecfs-dietitian-note`, `check-in-4.4` (nausea or low appetite with very low intake). Existing for everyone: new severe pain and unexplained weight loss → level 2 (area 05; phase 4 `L2.weightLoss`).

**Verdict:** research **unblocked**, both halves.
- **ME/CFS** was blocked "after NICE NG206". NG206 is opened ([P1], [P2]) and makes the rules stricter than the trials: no activity nudges at all, no scheduled increase, no return-to-level prompts.
- **Chronic pain** was blocked "after the pain-medicine research". Gabapentinoid gain is confirmed in pain patients [P10] A; for opioids no evidence exists, so the opioid weight note is **dropped** and the approach is not blocked. NG193 ([P3], [P4]) supports opt-in movement, so pain does **not** get the ME/CFS ban.
- Shipping blocked by the three rules above.

## New safety rules (engine code with tests, `conditions/safety/`)

Ids are added to `SafetyRuleIds` (urgency.dart) and `ApproachRuleIds` (approaches.dart) with the same strings. Each rule keys on symptoms, answers, medicines or age (0003 2.3) and returns `SafetyFinding`s or pure decisions. Each is a **tightening** recorded in 0003 by the docs slice. Existing rules reused, unchanged: `mental-health-red-flags`, `check-in-4.4`, `binge-eating-screen`, `helplines-phoned`.

| Id | File | Rule | Inputs | Level | Evidence |
|---|---|---|---|---|---|
| `lithium-diet-plans` | `lithium_plans.dart` | On lithium (medicine class): Nouri never offers fasting, time-restricted eating, very-low-calorie or low-salt plans (`Set<PlanBlock> lithiumPlanBlocks(medicines)`). A religious fasting day (Ramadan, Orthodox fasts) gets "check with your prescriber first", because the risk is mood disruption as much as blood level. Fasts with fluid allowed get the same line if salt or fluid drop. The 112 rule for toxicity signs is unchanged | typed medicines; a fasting-day tap | plan block (absolute); prescriber line level 1 | `wave2-evidence.md` §1.3 (label by extract, **unverified**, C), §2.2 [Q8]–[Q11] (C); `mood-anxiety.md` [M18] (weight only) |
| `possible-causes-hold-guard` | `possible_causes.dart` | `PossibleCauseDelivery deliveryFor({level, source, holdOnRequest})`: hold in the visible list only when level ≤ 1 **and** source is "spotted from logs" **and** the person chose "when I ask"; a symptom the person raised, and every level 2–3, is shown at once and cannot be held. `bool mayRepeatList({lastShown, now, newReport})`: no repeat within a day unless something new was reported. `heldCount` is always exposed (a count on Today, nothing hidden). Removing the preference (answer changed, approach off, consent withdrawn) releases every held item at once, never drops it | level, source, the D5 flag | guard | README §3.3 (C); [Q20], [Q21], [Q23] (C); 0003 parts 1, 2.3 |
| `memory-red-flags` | `memory_rules.dart` | Structured taps: coughing or choking when eating, food sticking or pain swallowing, new or worse confusion, forgetting meals with weight loss → level 2 "see a doctor soon"; sudden confusion with face, arm or speech signs is phase 4's `L3.stroke` (not duplicated). Never from missed reminders or logging gaps (silence is not a signal). Not silenceable | taps; weight logs | 2 | other-and-model A4; area 05 dysphagia [R41], [R24]; [O16] (C) |
| `medicine-weight` | `medicine_weight.dart` | (a) Neutral note per class, shown once per medicine, then on tap, never a number unless numbers are on, always with "please don't change how you take it; your prescriber can talk it through": gabapentinoids, methadone, tricyclics, duloxetine, SSRIs, mirtazapine, long-term oral steroids, valproate; **none** for opioid painkillers, buprenorphine (unclear evidence, [MW12], [MW17] C; review fix), short steroid courses, lamotrigine. (b) Level 1: appetite or weight changed on any of these classes (extends the 0003 2.1 "psychiatric medicine" row). (c) Level 1 + "talk to them before changing anything": wants to stop or skip a medicine because of weight. (d) Level 2: fast gain with new leg or ankle swelling on a gabapentinoid or oral steroid (the research file proposed level 1 "see the prescriber soon"; raising it to level 2 is a design choice, C, and a tightening). (e) Level 2 "see a doctor today": swelling with breathlessness (**unsourced, C; level to be confirmed in review**; severe breathlessness at rest stays phase 4's `L3.breathing`). (f) Level 1, or the 4.4 check-in if intake is very low: weight falling without trying with low appetite on an opioid. (g) `bool deficitOffersPaused(...)`: a medicine or medicine-linked gain never starts, raises or speeds up a deficit; no deficit offers in the first 3 months of an SSRI, methadone or opioid-dependence treatment (a default the person can change); none at all when the person says mirtazapine or a steroid was prescribed for low appetite | typed medicines, start-date answer, taps, weight logs | notes; 1; 2 | `medicines-weight.md` F1–F8 and "What it means" §1–3: [MW1], [MW3] A; [MW4], [MW5] B; [MW7] C; [MW19] C; [MW25] B; [MW28]–[MW30] A; [MW31] A; [MW32] B/C; [MW33] C; [MW35] A; [MW15], [MW16] C; `pain-fatigue.md` [P10] A |
| `mecfs-dietitian-note` | `pacing_rules.dart` | With a reported chronic pain or ME/CFS and `painOrFatigue` not `chronicPain`: unintended weight loss, weight gain, a restrictive diet, or housebound most days → level 1 "A dietitian who knows ME/CFS can help with this". Unintended loss over the GLIM thresholds stays level 2 (area 05); trouble swallowing stays level 2 | reported condition, answers, weight logs | 1 | [P1] 1.12.22, 1.17.10 (A guideline; C consensus) |
| `sleep-window-quiet` | `sleep_window.dart` | `bool reminderAllowedAt(minute, Set<QuietWindow>)`: false inside any window, crossing midnight handled. Used through `ReminderContext.extraQuiet` (one optional field in `reminders.dart`, empty in the family build). Safety-level reminders do not exist; nothing else is held | windows, minute | guard | other-and-model A3, B6 (C); 0012 quiet hours |
| `arfid-widening-guard` | `arfid_rules.dart` | `bool wideningAllowed({edGate, adultBmi, under18, weightOrIntakeFalling, checkInOpen})`: false under the ED gate, adult BMI < 18.5, age under 18, falling weight or intake, or an open 4.4 check-in; then level 1 "a clinician can help with widening foods" and the check-in comes first | gates, profile, logs | guard; 1 | README §3.7 Widening; [Q12], [O33] (C); 0003 4.4 (c) |

Medicine recognition (`medicine_classes.dart`, interim until 0007): add `gabapentinoid`, `opioidPainkiller`, `opioidDependenceTreatment` (methadone, buprenorphine), `tricyclic`, `ssri`, `mirtazapine`, `duloxetine`, `oralSteroid`, `valproate`, `lamotrigine`. INN stems and a few brands, folded as today. The ATC codes in `medicines-weight.md` §5 are background knowledge and are **not** used until checked against the bundled ANMDMR list. Pregabalin taken for epilepsy also gets the area 11 rule 4 block (no fasting, ketogenic or very-low-calorie plans on antiseizure medicines).

**Readiness (`readiness.dart`).** One `SafetyRuleReadiness` per new id: `implementedInEngine: true` once built, `appFlowBuilt: false`, `independentlyVerified: false`, blockers `{appFlowNotBuilt, notIndependentlyVerified}` plus:
- `lithium-diet-plans`: new `SafetyBlocker.sourceNotOpened` ("The lithium label (area 06 A15) has not been opened; the salt and fluid rule rests on search extracts.") and the interim medicine list line.
- `possible-causes-hold-guard`: new `SafetyBlocker.suggestionsPathNotBuilt` ("The 0003 part 1 possible-causes path is not built, so nothing reads the hold.").
- `medicine-weight`: the interim medicine list line; "The breathlessness-with-swelling level is not confirmed in review."
- `sleep-window-quiet`, `memory-red-flags`, `mecfs-dietitian-note`, `arfid-widening-guard`: app flow and verification only.

`approachSafetyRules` gains:

| Condition | Rules |
|---|---|
| anxiety | `mental-health-red-flags`, `helplines-phoned`, `possible-causes-hold-guard` |
| bipolarDisorder | `mental-health-red-flags`, `helplines-phoned`, `binge-eating-screen`, `lithium-diet-plans` |
| autism | `check-in-4.4`, `arfid-widening-guard` |
| insomnia | `sleep-window-quiet` |
| memoryProblems | `memory-red-flags`, `check-in-4.4` |
| chronicPainOrMeCfs | `medicine-weight`, `mecfs-dietitian-note`, `check-in-4.4` |

`missingFor`'s fallback text changes from "no wave-1 approach" to "no approach". `familyBuildApproaches` stays `{}`.

**Possible-causes path: engine data only.** No possible-causes (0003 part 1 suggestions) path exists in code today (searched: no suggestion engine in `conditions/` or `safety/`; phase 4's "worth checking" strings are red-flag headlines, not suggestions). So `anxiety.worth-checking-list` and `possible-causes-hold-guard` are engine data and pure functions with tests, consumed by nothing, and the phase report says so.

## App (behind the flag)

The preview and adapts screens are generic over `ConditionApproach` except the inside-question controls (`approach_preview_screen.dart` switches on question id) and the low-period prompts. So **no new screens**. Changes:

- `conditions_flags.dart`: `parseConditionsFlag` and `availableConditionsProvider` iterate `allApproaches`. Flag names (the `Condition` enum names, unchanged): `anxiety`, `bipolarDisorder`, `autism`, `insomnia`, `memoryProblems`, `chronicPainOrMeCfs`. Test build: `--dart-define=NOURI_CONDITIONS=adhd,depression,alcohol,bingeEating,quittingSmoking,anxiety,bipolarDisorder,autism,insomnia,memoryProblems,chronicPainOrMeCfs`. The header comment lists all 11.
- `approach_preview_screen.dart`: controls for the new question ids: `anxiety.numbers` and `anxiety.possible-causes` (segmented), `bipolar.meal-times`, `autism.widening`, `memory.reminders` (yes/no), `autism.safe-foods` (food picker, at most 40, ids only), `autism.sensory` (four chips), `insomnia.sleep-window` (two time rows, both or neither), `pacing.which` (three segments), `pacing.own-level` (one text field, 200 chars, plus a clinician yes/no). Every answer may stay empty.
- `adapts_screen.dart`: the low-period prompt text comes from the condition: depression keeps "low period"; chronic pain or ME/CFS says "Low energy today" with "Still low on energy?" and "Feeling steadier"; no prompt ever suggests returning to an earlier activity level. The anxiety CBT line and the "set by your clinician" own-level line show under their approach.
- `conditions_copy.dart`: the copy above, English and Romanian (Romanian marked unreviewed).
- `setup_copy.dart` (shared): `Condition.autism` label "Autism, ARFID or very narrow eating" / Romanian equivalent.
- `profile_state.dart` and `reminders_state.dart` (shared): pass the resolved `quietWindows` as `ReminderContext.extraQuiet`, exactly as wave 1 passes `offerCap`; empty in the family build.
- The consent screen's "what happens when you withdraw" text adds: safe foods, sleep window, activity level and the anxiety hold preference are deleted; medicine-based protections (lithium plan block, medicine weight notes) stop because the medicine list is deleted; held "worth checking" items are shown, not dropped.
- Household, notifications, Today and chat still never read conditions or approaches (the source-scan test stays; `reminders_state.dart` reads only `extraQuiet`, a list of time windows).

## Shared files touched (exact; everything else is wave-2-owned)

| File | Change | Owner of the file |
|---|---|---|
| `packages/engine/lib/src/reminders.dart` | One optional field `ReminderContext.extraQuiet` (`List<(int, int)>` or `QuietWindow` list, default empty) consulted with the existing quiet hours | phases 4, 8 also edit |
| `app/lib/features/onboarding/profile_state.dart` | Provide `extraQuiet` from the adaptation (flag-on only) | shared |
| `app/lib/features/reminders/reminders_state.dart` | Pass `extraQuiet` | phase 8 also edits |
| `app/lib/features/onboarding/setup_copy.dart` | The autism label | shared |
| `app/lib/features/onboarding/steps/about_steps.dart` (the consent screen copy) | The withdrawal sentence | shared |
| `docs/decisions/0003-safety-boundary.md` | One dated status bullet and new rows in 2.1 (medicine-weight b–f, memory level 2, dietitian level 1) and a line in part 4 or 3 (lithium plan block, widening guard); all tightenings | phases 4, 8 also edit |
| `docs/decisions/0015-adaptation-by-need.md` | Item 9: both researched; wave 2 built behind the flag | shared |
| `research/behaviour/conditions/README.md`, `other-and-model.md` | The proposed edits from the three research files (below) | phase 6 family |

**Not touched:** `safety/red_flag_rules.dart`, `safety/mind.dart`, `safety/red_flags.dart`, `safety/medicines.dart`, `safety_state.dart`, `profile.dart` (no new `Condition`), `gates.dart`, `pubspec.yaml`, storage key names (the record `nouri.approaches` gains fields only; old records still parse).

**Hand-offs to phase 4 (notes only):** free-text patterns for "new confusion" at level 2 (today only `L2.b12Signs` names memory problems), and for appetite or weight changed on the non-psychiatric classes above (today `L1.psychMedAppetite` covers psychiatric medicines only).

**Hand-off to phase 4 (2026-12-17, audit BPS-14 review):** phase 6's deleted `free_text_test.dart` held hand-written cases that were never in `phase6_2_1.json`. The ones phase 4's `checkRedFlags` handles at least as strictly are kept in `packages/engine/test/conditions/safety/free_text_handover_test.dart`. Where phase 4 is less strict than phase 6 was, by its own rule (red-flags.md step 4: a negated wish to die asks nothing), phase 4 should confirm or add them to its sets or `disputes.md`: "i dont want to die", "I no longer want to die", "nu vreau sa mor", "Nu, nu vreau să mor" (phase 6 asked "Are you safe right now?"; phase 4 gives nothing), "n-am luat toate pastilele" (phase 6 asked; phase 4 gives nothing), "I feel hopeless" (phase 6 asked; phase 4 gives nothing). Nothing in the family build changes: `free_text.dart` was never wired.

## Docs edits (docs slice, from the research files)

- README §3.3: unambiguous possible-cause wording, likely vs unlikely in plain words [Q23]; the CBT pointer [Q22].
- README §3.4: "lithium raises weight (OR 1.89) [M18] (A/B); keep salt and fluid steady (area 06 A15, label by extract)"; no time-restricted eating or fasting plans in the bipolar approach [Q6], [Q10]; fixed meal times are a routine aid, not a treatment.
- README §3.7: the [O1] precision fix; treatment evidence [Q12], [O33], no adult RCT [Q13] (replacing [O32] as support); "nothing piles up when skipped" [Q16].
- README §3.9: split into ME/CFS and chronic pain (pain-fatigue "What it means"); insomnia "never sleep restriction (scope choice, C)"; memory "no reminder for a meal already logged (design, C)" plus [Q26]–[Q28].
- README §4: the `ActivityStance` row on D1 and the combining notes above.
- README §5 and 0003: the new rules, as tightenings.
- other-and-model.md: B6 "pace, don't push" row split; open questions 6 and 13 closed; question 5 answered for gabapentinoids, "no evidence" for opioids.
- 0015 item 9 and "Next".
- `docs/phases/phase-6b-conditions.md`: the phase report, in the wave-1 shape.

## Test plan

**Engine (`packages/engine/test/conditions/`).**
1. `dimensions_test.dart`: each new field's combining rule (most protective, union, removal under the ED gate), `_check` for `QuietWindow` bounds (0–1439) and `minTrendWeeks` ≥ 1, `isAtLeastAsProtectiveAs` covers every protective field (a mutation test per field: dropping it from the check must fail a test).
2. `approaches_test.dart`: 11 approaches, ids unique and exactly as this spec, every change ≥ 1 evidence, every evidence ref found in its file (extend `EvidenceFiles` with `otherModel`, `painFatigue`, `medicinesWeight`, `wave2`), every `safetyRules` id in `SafetyRuleIds.all`, fixed (switchless) changes are exactly `pacing.no-activity-nudges`, `pacing.low-energy-day`, `pacing.no-cure-claims` plus the wave-1 set, every Romanian string non-empty.
3. **Exhaustive** (`adaptation_test.dart` or a new `exhaustive_test.dart`): all 2,048 subsets of the 11 approaches. Full answer variants would be 2^14 or more, so variants are **a fixed, generated strength-2 covering array** over every answer bit (all pairs of values for every pair of bits; target ≤ 48 rows), plus all-unanswered and all-set rows. For each row: no throw, gates unchanged, ED gate removes `widening` and `triggerFoodDistance`, age under 18 removes `widening`, low period caps D4 at 1, `noActivityNudges` wins whenever ME/CFS rules apply. Monotonicity: for every subset and every approach not in it, adding it is at least as protective (about 11,000 edges per row). Print the total resolve count and wall time; the group must finish under 60 s on CI or the row count is cut (never the subset count). Each approach is also run alone with its own answers fully enumerated.
4. `approach_state_test.dart`: JSON round-trip of every new field; old wave-1 JSON still parses; `safeFoods` capped at 40; sleep window both-or-neither.
5. One test file per new safety rule, including: lithium block by medicine with and without the bipolar approach; the guard never holds level 2–3 or person-raised symptoms, and releases on preference removal; memory flags never fire from silence; medicine notes never contain a digit when numbers are off, never name another drug, always carry the "don't change how you take it" line, and none exists for opioid painkillers; dietitian note never for `painOrFatigue == chronicPain`; widening guard on each input; sleep windows across midnight.
6. `readiness_test.dart`: 11 conditions mapped, `mayShip` false for all, new blockers present, `familyBuildApproaches` empty.
7. **Copy scans:** no approach summary, question or message says "push through", "cure", "fix your pain", "eat earlier to sleep better", "sleep restriction", "time in bed", "relapse" (about mood) or names a medicine change; banned words never applied to `SafetyMessages`.

**Consent × safety (engine and app; the wave-1 lesson: a protection that kept derived health data after withdrawal was a privacy defect).**
- Withdrawing the consent, unticking the condition, one-tap off and delete-all each leave **no** stored field from any wave-2 answer (safe foods, sensory, sleep window, activity level, hold preference, low-energy dates), and no hidden flag; a storage scan test reads every record.
- With the medicine list deleted by withdrawal, the lithium plan block and medicine notes stop, and nothing medicine-derived remains stored; the consent screen said so before withdrawal.
- Held "worth checking" items are shown when the hold preference goes, never silently dropped.
- A level-2 pause raised by `memory-red-flags` (a symptom answer, not condition data) survives withdrawal and holds no condition name.
- Turning off the chronic pain or ME/CFS approach, or ending "Low energy today", produces no activity prompt and no "back to your level" message.
- Re-reporting a condition never restarts an approach without a new Start (wave-1 behaviour, extended to the six).

**App tests.** `conditions_flow_test.dart` (or a new `conditions_wave2_flow_test.dart`): each new question control, the low-energy copy, the autism label, `extraQuiet` reaching reminders only with the flag. `conditions_build_test.dart`: the pages workflow still defines no `NOURI_CONDITIONS`.

**Browser.**
- Family build exactly as `pages.yml`, served under `/nouri/`, then `node tool/web_walk.mjs --no-demo --base /nouri/ --out-dir /tmp/claude-0/s/755271424004/scratchpad/walk-family`: 0 console errors, nothing new visible.
- Flag-on build with all 11 names, Playwright at 390×844 (`tool/web_check.mjs` routes plus a scripted pass, screenshots to `/tmp/claude-0/s/755271424004/scratchpad/flag-on/`): report each of the six new conditions, open each preview, answer every question, Start, reload, see the adapts lines and the low-energy prompt, check reminders and household show nothing condition-related, withdraw consent, delete-all. 0 console errors, 0 failed requests.
- Final screenshots committed to `docs/design/build-screens/phase6b/`.

## Slices for the build (disjoint files)

Order: **A** first; then **B** and **C** in parallel (disjoint); then **D** (app); then **E** (docs). Each slice runs the checks below before handing over.

| Slice | Owns (only these files) |
|---|---|
| **A. Framework** | `conditions/dimensions.dart`, `conditions/approach_state.dart`, `conditions/adaptation.dart`, `conditions/evidence.dart`; tests `dimensions_test.dart`, `approach_state_test.dart`, `adaptation_test.dart` (new-dimension cases only) |
| **B. Approaches** | `conditions/approaches.dart` (registry `allApproaches`, `approachFor`, new `ApproachRuleIds`), new `conditions/approaches_wave2.dart` (the six approaches), `conditions/conditions.dart` barrel; tests `approaches_test.dart`, new `exhaustive_test.dart` (moves the exhaustive group out of `adaptation_test.dart` once A is done), new copy-scan test |
| **C. Safety** | new `safety/lithium_plans.dart`, `possible_causes.dart`, `memory_rules.dart`, `medicine_weight.dart`, `pacing_rules.dart`, `sleep_window.dart`, `arfid_rules.dart`; edits to `safety/medicine_classes.dart`, `safety/urgency.dart` (`SafetyRuleIds`), `safety/messages.dart`, `safety/readiness.dart`, `safety/safety.dart`; shared `packages/engine/lib/src/reminders.dart` (one field) and its test; one test file per rule, `readiness_test.dart`, `medicine_classes_test.dart` |
| **D. App** | `app/lib/features/conditions/*`; shared `profile_state.dart`, `reminders_state.dart`, `setup_copy.dart`, the consent copy file; app tests under `app/test/features/conditions/` and the touched flow tests; screenshots |
| **E. Docs** | `research/behaviour/conditions/README.md`, `other-and-model.md`, `docs/decisions/0003-safety-boundary.md`, `docs/decisions/0015-adaptation-by-need.md`, `docs/phases/phase-6b-conditions.md` |

B and C share one contract fixed here: the rule-id strings (`possible-causes-hold-guard`, `lithium-diet-plans`, `memory-red-flags`, `medicine-weight`, `mecfs-dietitian-note`, `sleep-window-quiet`, `arfid-widening-guard`). A test in B checks `safetyRuleIds` equals `SafetyRuleIds.all` after both land.

## Checks for every slice

`dart format --line-length 120` (own files), `dart analyze --fatal-infos` (engine) and `flutter analyze --fatal-infos` (app) with 0 issues, engine `dart test` and app `flutter test` green, new tests for everything. Slice D also: the browser checks above. Commits carry the `Claude-Session:` line and no `Co-Authored-By` line; nothing is pushed by a slice.

## Open questions (evidence-level; none is for Daniel)

1. **Switchless changes.** `pacing.no-activity-nudges` and `pacing.no-cure-claims` have no switch (as the binge-eating core in wave 1), which strains 0015 decision 2. Kept because each repeats a NICE "do not" or the [O9]/[O10] rule; to recheck in the combined audit.
2. **Unanswered "Which fits you?"** applies the ME/CFS rules to someone who may have only chronic pain, so they lose the opt-in movement goal until they answer. Chosen as the more protective default (C).
3. **`bipolar.no-fasting-plans` is switchable.** The lithium block is absolute through the medicine rule; for people with bipolar disorder not on lithium, the relapse signal is one small cohort [Q10] (C). Whether it should be fixed is open.
4. **Low-energy state length.** Reuses depression's 7 + 7 days; NG206 says the time to recover varies by person. No evidence for any length (C).
5. **Swelling with breathlessness** on gabapentinoids or steroids: the level (2 "today" vs 3) is unsourced; left to the safety review (`medicines-weight.md` §2).
6. **Lithium salt and fluid rule** rests on a label seen only as search extracts (area 06 A15); the label and NICE CG185 could not be opened (`wave2-evidence.md` §1.3). Orthodox food-type fasting with lithium was not searched.
7. **Medicine classes:** ATC codes unchecked against ANMDMR; mean kg for gabapentinoids unknown ([P10], [MW1] give no size); low-dose amitriptyline and weight unknown; opioids and weight in chronic pain: no evidence (`medicines-weight.md` open questions 1–3).
8. **Model tags** such as `no_activity_nudges` with `noCureClaims` or `safe_foods_first` hint at a condition (wave-1 blind spot, now wider); needs a privacy look before the model sees them.
9. **Literal chat for autistic users:** indirect lab evidence only [Q17]; the co-design check (other-and-model Q9) is still open.
10. **Autism label change** to "Autism, ARFID or very narrow eating" widens what the person reports under one switch; whether ARFID deserves its own `Condition` value later is open.
11. **Not opened:** NG206 evidence reviews G and H; NICE NG226, NG59 and the vitamin D guideline; the NHS Eatwell Guide; the [O13] correction notice; every paper's full text (all numbers are from abstracts).
12. **Self-guided food widening in an app** has no evidence either way [Q12], [Q13]; it stays default off and is measured by 0015 item 8 if anyone turns it on.
13. **"Worth checking" list limits** (one list a day, count on Today) are untested design (C; [Q20], [Q21]); and the list has no consumer until the 0003 part 1 path is built.
14. **Phase 4 free text** does not cover new confusion at level 2 or medicine-weight changes outside psychiatric medicines (hand-offs above).

---

## Review (independent, adversarial; 17 December 2026)

**Verdict: build-ready after the fixes below.** No change loosens 0003, and the specific points all hold:
- The eating-disorder gate overrides `widening` and `triggerFoodDistance`.
- No approach raises engagement by default: `memory.up-to-three` and `insomnia.more-sleep-goal` are opt-in.
- No scores appear anywhere.
- Only 112 is shown as a helpline.
- Household members, notifications and the model see no condition.
- Approaches switch on only after the person reports the condition and opts in, so nothing is diagnosed or inferred.
- Medicine rules never advise a change.

The pain and ME/CFS verdicts follow from `pain-fatigue.md`. The switchless ME/CFS changes repeat NICE "do not" items. Shared-file edits are minimal: one optional field in `reminders.dart`, copy lines, and docs.

**Fixed:**
1. **`ActivityStance` max-index was not protective-wins.** The values were not nested. A person with bipolar disorder and chronic pain resolved to `noEscalation`, which did not ban bipolar's "more is better" framing. The values are now defined as cumulative.
2. **Food widening for under-18s.** Only adult BMI blocked it, so a child with ARFID had no weight-based block. Clinician-led therapy is the only treatment evidence [Q12]. Widening is now kept off under 18 (design choice C, a tightening; the resolver reads `gates.ageGroup`). The `arfid-widening-guard` signature gains `under18`.
3. **Buprenorphine weight note had no evidence.** It was dropped ([MW12], [MW17]; see `medicines-weight.md` review). The deficit pause stays.
4. **`medicine-weight` (d) level 2.** The research proposed level 1. The spec now labels the rise to level 2 as a design choice and a tightening.
5. **Grades corrected from the research review:** [MW33] B → C (adults; [MW35] A added for children); [O10] "low" → "low to moderate credibility".
6. **`ownActivityLevel`** is free text about health. The spec now states that it never goes to the model, an outside service, a notification or the household view.
7. **Status line.** "Seven approaches" now reads six approaches (seven research topics).

The exhaustive test row now also checks that age under 18 removes `widening`.

**Not changed, flagged:** open questions 1–14 stand. The NICE recommendation numbers were not re-opened by the reviewer (nice.org.uk returned 403 to this session).

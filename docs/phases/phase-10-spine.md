# Phase 10: the spine

Branch `claude/phase-10-spine`, from the integration branch at c4b302f. Daniel's direction, 2026-12-17: "figure out the real eating habbits of one person then have behavioral science to reach that goal + conditions + the addictions" (docs/directions.md; 0012 "The spine"). Gap audit: docs/audit/spine-gaps.md (28 gaps, sections 4 and 5 followed here).

## TASK

**Goal.** One engine model that every feature reads, for one person's path:
1. an eating log kept over time (SG-1);
2. a baseline computed from it plus the optional "Where you are now" setup step (SG-2);
3. the person's goal (SG-11);
4. a single current step chosen from every source (the habit plan, phase 8 cut-down goals, 0015 condition goal-changes, the plan load), always under the 0003 gates (SG-10, SG-12, SG-16, SG-19 consumers);
5. hints the planner follows, such as cooking sessions one step above baseline (SG-23 input, SG-24, SG-11);
6. the weekly review that moves the step (SG-13, SG-14, SG-15).

Each part cites its behaviour evidence and grade, or says plainly that there is none.

**Status.** In progress. See "Progress" below.

**Budget.** Claude usage only. No paid service. No change to phase 3, 6b or 8 files beyond what a merge needs; those phases plug in through the interfaces in "Interfaces for the other phases".

**Done criteria** (each checked by something other than the code that does it):
1. `packages/engine/lib/src/pathway/` exists, is pure Dart (no Flutter import), and is exported from `engine.dart`.
2. Eating log: one row per occasion with date, minute, slot, food or dish, how it was logged, home / out / ready-made, drink kind, cues; a 28-day window (`spineWindowDays`) that pruning enforces; JSON round trip; a delete-all. Tests cover each.
3. Baseline: setup answers (frequencies only, never amounts) overridden by observed values only when logging covers enough days, observed values used as a floor otherwise; learned slot times need 4 or more logs and are offered, never applied silently; usuals need 3 of the last 14 days. Tests cover each threshold at and either side of its value.
4. Goal: why, an optional outcome hidden when numbers are off or the eating-disorder gate is on, and a weekly process goal one step above baseline, never above 6 of 7.
5. Gates: one merged view of 0003 `SafetyGates`, the safety pause, condition `Dimensions` and a pluggable phase 8 eligibility. A property test shows the merge only ever tightens: adding any protective input never makes a step allowed that was refused.
6. Ladder: up to 8 rungs (5 to 8 once a baseline is known; with nothing known, the four food-quality and cooking rungs with open goals, nothing invented) from baseline, goal, gates and extra candidates (cut-down, condition), ranked impact × ease; "regular meals" the only rung until it is climbed when a condition or the gate asks for it (gaps S1); no reduction or restriction rung under the eating-disorder gate or under 18; confidence below 7 gives a smaller step.
7. One active step and at most one queued, across every source. Starting a second asks "replace or queue". Holds (safety pause, low period, "no new goals") block any new step or stretch. History keeps each finished step.
8. Adherence: from ticks (a cut-down step uses phase 8's own weekly offers); SRBAI every 14 days; step-down (5 of 7 for 3 weeks and SRBAI ≥ 5 twice), add-a-second-change (≥ 70% for 2 weeks), make-easier (< 40% over 2 weeks): always offers, never automatic.
9. Plan hints: main slot(s), accepted meal times, cooking sessions (baseline ≤ 1 gives 2, else baseline + 1, never above 6, the person's own number wins), breakfasts, the fast-food replacement night, "eating out" copy dropped while a fast-food step is active, alcohol absent.
10. Weekly review: step progress against baseline (positive only, no denominator under the gate), lighter / same / stretch moving the step target and the plan load; stretch hidden when gates hold; reminders a separate choice.
11. Lapse and welcome-back act on the step (keep, previous rung or lower target, pause), with the script from the merged lapse dimension.
12. The pattern mirror ("What Nouri has noticed") at day 7, day 14, then every 28 days; under the gate no counts, no sweet or late-eating items.
13. App: the eating log fills from Today without editing phase 3's files, is in export and in delete-all; the "Where you are now" step, the observe-first expectation card, the noticed card and "Your path" in Me are behind `NOURI_SPINE`, off in the family build until finished.
14. Checks pass at each reported head: `dart format --line-length 120`, `flutter analyze --fatal-infos`, `dart analyze --fatal-infos`, engine and app tests, family and demo web walks, `check_private`. An independent adversarial review (a workflow agent that did not write the code) finds no open must-fix item.

**Blind spots (named, not verified):** the weekly review card on the path has no widget test on a Sunday evening (engine tests cover its rules); real iOS behaviour; whether the thresholds (all grade C) suit Nouri's five users; Romanian wording of the new screens is written in both forms of address and reviewed by an independent agent, not yet by a native speaker; the setup page frame (Continue, Skip, Save) is English app-wide; the "when / where" chips are in the engine but not yet on the setup step; the planner does not read `PlanHints` until phase 3 wires it (above); no binge screen exists on the integration branch, so `bingeScreenPositive` is always false there; **one change at a time holds in one direction only**: a running phase 8 cut-down goal hides "Pick one step", but phase 8's picker can still start a goal while a spine step runs (only reachable with `NOURI_SPINE` on; closed when phase 8 starts its goals through `Pathway.start`); the main-meal source is read from the main slot until phase 3's `MealSource` is merged.

## Progress

| Date | Head | What |
|---|---|---|
| 2026-12-17 | (start) | TASK written; engine design below. |
| 2026-12-17 | ab91682 | Engine draft: the eleven pathway files. |
| 2026-12-17 | (app) | App: eating log mirrored from Today (no change to phase 3's files), "Where you are now" step, observe and noticed cards, "Your path" in Me, all screens behind `NOURI_SPINE`. |
| 2026-12-17 | (this head) | Romanian copy for every spine screen in both forms of address (tu, dumneavoastră), one copy class; independent Romanian review applied (slot forms after „la”, every-day answers, gender-neutral cues, „de” from 20, idiom fixes); English twins of two of those bugs fixed too. |
| 2026-12-17 | c961b62 | Flagged UI round 2: the habit plan is the active step's plan (or the person's own if-then step), step card with ticks, "Make it easier" after a hard patch (lapse script), paused step card, weekly review moving the step or the cooking sessions with reminders as their own choice. Independent review: step card quiet under a safety pause, no inverted progress line for reductions, a cut-down plan never starts a second change, paused step keeps its plan, a stopped plan clears it. Integration's rewritten copy of d92c609 merged back (no integration-only edits). All checks pass. |
| 2026-12-17 | 9dca14e | Second review round (re-verifier plus 3 test writers): binge screen blocks weight loss, words-only goals stay open on start and resume, regular meals cannot be replaced under the gate, resume counts from the resume day, holds never end a running step. 889 engine tests, UTC, New York and Auckland. |
| 2026-12-17 | (this head) | Phase 8 merged into integration and plugged in (eligibility as the gate, binge screen, one change at a time). Third review (app layer plus engine re-verify): retention saved to the device, no amounts in labels, welcome text intact, no route to the flagged step in the family build, cooking goal cannot rise under a hold, the weekly-offers copy dropped in favour of phase 8's own. |
| 2026-12-17 | 2638df8 | Fixes from the first independent review (6 agents: 4 test writers, 2 adversarial reviewers; 717 tests written blind to the fixes): dates west of UTC, unknown age kept numbers on, pregnancy from the profile gates, binge screen input, reconcile on gate change, paused steps lost, regular meals first enforced, no stretch of a reduction under the gate, mirror quiet under the gate, phase 8 parity of the first reduction target, review moves cooking with no step. |

## Design

Pure Dart in `packages/engine/lib/src/pathway/`. The app reads it and never keeps a second copy of the path.

| File | Part | Evidence (grade) |
|---|---|---|
| `eating_log.dart` | EatingLog: one row per occasion, 28 days | 02 S1–S3 (C–B); 01:174 4-week window (C); 0015 criterion 5 (store the least) |
| `baseline.dart` | "Where you are now" answers; Baseline derived from answers and the log; usuals; learned times; cue map | 03 S8 (C for COM-B, B for tailoring); 02 S7 timing (C–B); 0013 Q12 (never silent) |
| `goal.dart` | PathGoal: why, outcome, this week's process goal | 03 S9 (A goal setting; B behaviour + outcome; C one step above baseline) |
| `gates.dart` | PathGates: 0003 + safety pause + merged Dimensions + phase 8 eligibility; tighten only | 0003 (safety, not behaviour evidence); 0015 adaptation |
| `ladder.dart` | StepCandidate, the ladder (impact × ease), rulers | 03 S3 (A low certainty for small changes; B sequential ≈ simultaneous; C retention), S7, S9; 03 S1 if-then (A for diet behaviour) |
| `pathway.dart` | Pathway: one active step, one queued, history, stage | 03:15, S3 (B/C); habits.md H S1 (C); 03 S12 identity (history) |
| `adherence.dart` | Adherence, SRBAI, the offers | 0012 §3; 03 S2 (B), 03:148, :439 (C) |
| `plan_hints.dart` | PlanHints for the planner and the shop | 0013 Q2, Q3 (C); 03 S6 (B); habits.md fast night (C) |
| `review.dart` | Spine review, lighter / same / stretch | 03 S9 review (A); 01 S2 (B) |
| `lapse.dart` | Lapse and welcome-back acting on the step | 01 S5; 04 S3/S4; 0012 win-back |
| `mirror.dart` | "What Nouri has noticed" | 01 S1 tailored feedback (A behaviour, B retention); 01 S11 (B/C) |

## Interfaces for the other phases

- **Phase 3 (planner, meal slots).** The engine `slotForMinute` and `PlanHints` are the inputs; `startLibraryPlan` already takes `meals`, `times` and `cookingSessionsPerWeek`, so the app passes `PlanHints` straight in. `EntrySource` covers phase 3's `MealSource` (usual, photo, cooking) and adds typed, recall, quick and chat. `EatingTag` is the 0006 tag set the planner's food tags map into (sweet, sweet drink, caffeine, takeaway, alcohol).
- **Phase 6b (conditions).** `PathGates.of` takes the merged `Dimensions`, the low-period flag and the binge screen through `SafetyGates`. Condition goal-changes enter the ladder as `StepCandidate`s with `StepSource.condition`.
- **Phase 8 (habit goals).** `EatingCue` mirrors `CueChip` name for name. Cut-down kinds enter the ladder through `cutDownCandidate(kind, usualPerWeek:, goals:)` (id `cutDown:<CutDownKind.name>`); `PathGates.of(cutDownAllowed:)` takes phase 8's eligibility and ANDs it with the spine's own floor (no reduction under the eating gate, unanswered eating questions, or under 18 or unknown age). A cut-down step moves by phase 8's own `advanceOffered` / `easeOffered` (merged on this branch); the spine keeps no copy of those rules. `Baseline.typicalDays(item)` gives **days a week** (0–7): it pre-fills phase 8's `usualPerWeek` only for the per-week fast-food kind; for per-day kinds (sweets, sweet drinks, caffeine) it is a lower bound and phase 8's count question still asks the number. `firstReductionTarget` matches phase 8's `firstWeeklyTarget`.

### What the other phases need to do to plug in (sent to the integration session)
1. **Phase 3 (planner):** `plan_state.dart` passes `planHintsProvider` (features/spine/spine_state.dart) into `startLibraryPlan`: `meals`, `times`, `cookingSessionsPerWeek`; free-slot wording from `PlanHints.freeSlots`; `alcoholAbsent` into `DietRules`; the "What to plan" card shows `PlanHints.why`. The spine does not edit `plan_state.dart`.
2. **Phase 6b (conditions):** fold the binge screen into `SafetyGates` (or pass `bingeScreenPositive` to `PathGates.of` in `pathGatesProvider`); add `AppliedEffect` values for what the path now consumes (goal pace and "no new goals" hold, regular eating first, lapse script, alcohol absent, deficit pause), with consumer tests, once `NOURI_SPINE` ships; condition goal-changes enter the ladder through `conditionCandidate(changeId, impact:, item:, restricts:)`.
3. **Phase 8 (habit goals):** pass the eligibility into `pathGatesProvider` (`cutDownAllowed`), add `cutDownCandidate`s to the ladder's `extra`, and start a cut-down goal through `Pathway.start` so "one active change" holds across sources (SG-16).

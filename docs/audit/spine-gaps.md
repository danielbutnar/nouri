# Spine gaps: the build against "learn how one person eats, then change it"

Audit date: 2026-12-17. Integration branch at 0535b39b (only docs changed since 191726d, so every code citation holds). Phase branches read only, never merged: `claude/phase-3-food-data` (head 7d3c56a), `claude/phase-6b-conditions`, `claude/phase-8-habits`, `claude/phase-5-sync`. Four lenses (observe, change, integrate, 14-day journey) were each checked against all branches before this synthesis.

Status words:
- **BUILT**: in code on the integration branch.
- **ON A PHASE BRANCH**: in code, unmerged. The branch is named.
- **DECIDED BUT UNBUILT**: in a decision record or directions only.
- **ABSENT**: nowhere.
- **WEAK**: built, but it does not serve the spine.
- **CONTRADICTS**: built in a way that works against the spine.

Not checked: the web walk and real iOS behaviour. Everything here comes from reading code and documents.

## 1. The spine in one paragraph

Daniel, 2026-12-17: "the idea was to figure out the real eating habbits of one person then have behavioral science to reach that goal + conditions + the addictions" (docs/directions.md:123). The direction and decision 0012 put it this way. Nouri first finds out how one person really eats: "their real meals, times, habits, cooking, drinks and cravings". That is the baseline. The person sets their own goal. Behaviour science then moves them one step at a time from that baseline toward the goal. Conditions (0015) and addictions or habit goals (sugar, caffeine, fast food, alcohol; phase 8, 0003 limits) shape the **same single path**. They are not separate features. Planning, recipes and shopping serve the path. Planning defaults (0013) are starting points that the baseline overrides as soon as it is known (docs/decisions/0012-behaviour-change.md:18-20).

## 2. What already serves the spine

Change mechanics (BUILT):
- One if-then plan at a time, written as "When I…, I will…". The engine flags avoidance wording (packages/engine/lib/src/behaviour.dart:185-217; app/lib/features/habits/habit_screen.dart:85-100).
- The habit card copy matches the evidence: "about two months… Missing a day doesn't reset anything" (app/lib/features/today_log/widgets/day_parts.dart:200).
- Engagement is forgiving. There is a 5-of-7 week ring instead of streaks, rest days, and no failure marks (behaviour.dart:28-57). Welcome-back never lists missed days (day_parts.dart:415-460). Reminders taper (packages/engine/lib/src/reminders.dart:78-83).
- "Enough, not everything" is built: 2 eating occasions count a day, and recall accepts "don't remember" (behaviour.dart:170-183).
- The lapse sheet normalises a slip and turns its situation into the cue of an if-then plan (day_parts.dart:341-405, :399). This links a lapse to a change.
- The weekly review engine and its lighter / same / stretch UI exist, ready to be pointed at a step (behaviour.dart:244-300; day_parts.dart:213-320).
- Reminder offers are always asked, never silent (reminders.dart:712-743). The same pattern can be reused for step offers.

Observation building blocks:
- There are several low-effort capture modes, and each confirms before saving (app/lib/features/today_log/add_sheet.dart).
- The engine meal reader returns a food, a slot hint and a portion hint (packages/engine/lib/src/ai/meal_reading.dart:15-53). The Worker parse is verified (docs/directions.md:25).
- ON A PHASE BRANCH (phase 3, 7d3c56a): every log is stamped with the real clock, placed on the matching slot, and never replaces a meal already there. It also adds `MealSource`. These are preconditions for observing real meal times.

Safety and conditions:
- Setup order protects the person. Age and consent come first, eating-safety questions come before goals and numbers, and binge eating switches protections on at once (app/lib/features/onboarding/setup_flow.dart:15-34; app/lib/features/onboarding/steps/health_steps.dart:86-95).
- The 0003 4.4 eating check-in is BUILT (app/lib/features/chat_me/eating_check_in_state.dart:29,76; typed signals open it at app/lib/features/ai/typed_chat_state.dart:428,451,493).
- The planner already enforces 0003 for every eater: pregnancy caffeine and alcohol, salt by age, the calorie floor, no deficit, coeliac disease and allergens (app/lib/features/plan_recipe/plan_state.dart:200-228).
- Conditions already merge goal pace and lapse script with most-protective-wins (packages/engine/lib/src/conditions/dimensions.dart:64-111, 416-431).
- ON A PHASE BRANCH (6b): `applied_effects.dart` honestly lists the 3 effects that are applied. The binge-eating questions are built in English, and a retake never relaxes a protection (binge_questions.dart; health_steps.dart:339-388).

Habit goals (ON A PHASE BRANCH, phase 8). This is the most spine-like code:
- It starts from a per-goal baseline (`usualPerWeek`) and tapers in steps of about a quarter.
- It offers the next step only after 3 weeks with 3 of 4 met.
- It has an ease offer, a fast-food ladder, cue chips and no streaks (packages/engine/lib/src/cut_down/progress.dart:1-17, 26, 77-88, 191, 309).
- One reduction goal is active, with at most one queued (app/lib/features/cut_down/cut_down_state.dart:672).
- One integrated eligibility gate covers SCOFF, eating-disorder history, binge eating, age under 18, pregnancy, low BMI and medicines (packages/engine/lib/src/cut_down/eligibility.dart).
- A depression low period holds new steps (cut_down_state.dart:1318-1321).

Honesty: the app says plainly what is not built (add_sheet.dart:133; guess_screen.dart:85; health_steps.dart:86-95).

## 3. The gaps

28 gaps after removing duplicates: 15 must, 10 should, 3 nit. The source finding ids from the lens reports are in brackets.

### Observe

**SG-1. No eating history is kept. Yesterday's meals are thrown away, so no baseline can ever be computed.** [OBS-1, OBS-13]
- Status: DECIDED BUT UNBUILT. Severity: must.
- Evidence:
  - The spine decides that Nouri observes real meals (docs/directions.md:123; 0012:20).
  - TodayController keeps the stored log only when `stored.date == date` (app/lib/features/today_log/today_log_state.dart:200-217). Phase 3 keeps the same rule (origin/claude/phase-3-food-data today_log_state.dart:290).
  - Only these survive a day: occasion counts (reminders.dart:416-417), legume and fish flags (behaviour.dart:62), and water as total ml for 14 days (app/lib/features/today_log/water_state.dart:17,23-24).
  - Each store keeps data for a different time: the log 1 day, water 14 days, day notes 60 days (day_notes_state.dart:100), occasions 60 days (reminders.dart:437).
- Behaviour basis: research/behaviour/03-habit-change-pathway.md:149; research/behaviour/02-low-burden-capture.md:16; the 4-week baseline window at research/behaviour/01-disengagement-attrition.md:174 and 03:438 (C).
- Fix:
  - Add an engine-owned rolling eating log with one row per occasion: date, clock minute, slot, food or dish id, source, home / out / ready-made, and drink kind.
  - Keep it 28 days, with one documented window that every store shares.
  - Include it in export and delete, and record the data-minimisation reasoning (0015 criterion 5).
  - Build on phase 3's clock stamp and `MealSource`.
- Owner: NEW (spine phase), after the phase 3 merge.

**SG-2. Setup never asks how the person eats now. There is no "Where you are now" step.** [OBS-2, CH-2, J2]
- Status: DECIDED BUT UNBUILT. Severity: must.
- Evidence:
  - Setup has 19 steps (setup_flow.dart:15-34). The "How you eat" step stores only diet type and fasting (packages/engine/lib/src/profile/profile.dart:36,40,249).
  - Nothing asks about breakfast, cooking, eating out, snacks, sugary drinks or coffee.
  - 0013 records the gap: "setup does not ask that baseline yet" (docs/decisions/0013-planning-shopping-pantry.md:76).
  - No phase branch adds a baseline step. Phase 8 asks a baseline for its own goal only (cut_down_state.dart:85,110 on that branch).
- Behaviour basis: 03 S8 (research/behaviour/03-habit-change-pathway.md:276-294; C for COM-B matching, B for tailoring); README stage 2 (research/behaviour/README.md:197-198); 01 S11 "max 90 seconds to the first log" (01:206).
- Fix:
  - Add an optional, skippable step of 3 minutes or less after the eating questions: 8 frequency picture tiles plus when and where chips, stored as an engine `Baseline`.
  - Ask frequencies only. Ask no amounts when the eating-disorder gate is positive (0003 4.1).
  - The planner, the main-meal slot, breakfasts and the phase 8 cut-down baselines all read it, so nothing is asked twice.
- Owner: NEW (spine phase): engine model plus onboarding.

**SG-3. The family build cannot record what the person actually ate.** [J9, OBS-8]
- Status: WEAK. Severity: must.
- Evidence:
  - Type, Say and Barcode match only when `_demo` is set (add_sheet.dart:128-140). Say shows a hint only (:150).
  - Typed chat is off (app/lib/features/ai/release.dart:14).
  - When chat is on, `TypedChatController.confirm` keeps only name, picture and time, makes every item an extra, and never calls LogFeedback (typed_chat_state.dart:573-587).
  - Constraint: the DPA and health-data question is open (docs/directions.md:25), and `aiHealthDataCleared=false` (TASK.md:315).
- Behaviour basis: 02 S2 capture ladder (C-B); 02 S5 free text and voice parsed by the LLM (C); 0011 #6 propose-confirm-learn.
- Fix:
  - Route Type and Say text through the meal reader to propose and confirm, then log foodId, slot and portion hint into SG-1. Do this only once the health-data gate allows it.
  - Until then, at least let the person pick or type a short line that is stored as a log row.
- Owner: phase 4 (AI), with today_log.

**SG-4. The "usuals" are mockup foods. There is no model of this person's usual meals.** [OBS-7, J11]
- Status: DECIDED BUT UNBUILT. Severity: should.
- Evidence:
  - `UsualsGrid(usuals: LogDemo.usuals)` (add_sheet.dart:118), documented as "until Nouri learns the person's own usuals" (widgets/add_parts.dart:99-101).
  - Recall's "The usual" only adds an occasion count (behaviour.dart:170-183).
  - One tap for a usual meal is decided (docs/decisions/0011-design.md:11,116,151).
  - Phase 8 declined "Same as usual" because "there are no real usuals" (origin/claude/phase-8-habits docs/phases/phase-8-habits.md:281).
- Behaviour basis: 02 S2 (C-B); 02 S3 short multi-pass recall (B/C).
- Fix:
  - Per slot, take items logged on at least 3 of the last 14 days (from SG-1). The person can pin or remove them.
  - "The usual" in recall and on the banner logs that item.
  - Hide the example grid in the family build until real usuals exist.
- Owner: today_log; NEW (spine phase).

**SG-5. A photo always logs the demo ciorbă. Usuals all carry 13:40, so a day of usuals counts as one occasion.** [OBS-6, J10]
- Status: ON A PHASE BRANCH (time and overwrite only). Severity: should.
- Evidence:
  - The photo calls `logLunch`, which replaces the lunch (today_log_state.dart:227,338) and stamps "13:20" (:380; log_demo.dart:49). The dish is `LogDemo.photoDishId` 'ciorba' (log_demo.dart:58).
  - Usuals use '13:40' (log_demo.dart:50,74-76), and occasions are counted by distinct times (app/lib/features/reminders/reminders_state.dart:48-51).
  - Phase 3's 7d3c56a fixes the time, the slot and the overwrite. The dish stays the demo dish.
- Behaviour basis: 02 S4 (B-/C); 02 S1, 0012 point 2 (C).
- Fix:
  - Merge 7d3c56a.
  - Until recognition ships, end the photo step with "what was it?" or log "photo, unrecognised", never the demo dish.
- Owner: phase 3 (merge), then phase 4 (recognition).

**SG-6. Nothing tells the person back "how you actually eat".** [OBS-4, J12]
- Status: ABSENT. Severity: must.
- Evidence:
  - After a log the feedback is one line: welcome-back, the day counts, or group days (behaviour.dart:76-169; app/lib/features/today_log/log_feedback.dart:17-23).
  - The weekly review holds counted days, rest days and best day only (behaviour.dart:244-298).
  - No decision commits to a pattern summary. 0012:143 covers only a maintenance weekly summary.
  - No branch adds one.
- Behaviour basis: 01 S1 tailored feedback (A for behaviour, B for retention); 01 S11 day-7 and day-14 mini-reviews (research/behaviour/01-disengagement-attrition.md:129, 200-210); README stage 2 "Explains patterns in plain words" (README.md:198).
- Fix:
  - Add an engine pattern summary from SG-1: meal times, skipped meals, home or out, drinks, sweet or late-snack moments.
  - Show a "What Nouri has noticed" card at day 7 and day 14, then monthly. The person can correct it.
  - The rule engine decides the content; templates or the LLM word it (0012 #8).
  - Under the gate, no wording about amounts or completeness.
- Owner: NEW (spine phase).

**SG-7. Meal times and how often the person cooks are hard-coded. They are never asked or learned.** [OBS-5, OBS-11, J8]
- Status: DECIDED BUT UNBUILT. Severity: should.
- Evidence:
  - `defaultMealMinutes` is 08:00 / 13:00 / 19:00 (packages/engine/lib/src/reminders.dart:119). The demo and log times come from app/lib/data/demo_repository.dart:38.
  - The library planner uses `defaultMealTimes` and `defaultCookingSessions` (packages/engine/lib/src/recipes/library.dart:705-708).
  - `LoggedMeal` has no home / out / ready-made field (today_log_state.dart:83-92). Phase 3's `MealSource` records how a meal was logged, not where it came from.
  - Phase 3's `slotAt` uses fixed cut-offs.
  - "times" and "cooking" are in the spine (directions.md:123).
- Behaviour basis: 02 S7 personalised timing (C-B); README stage 5; 0013 Q3 (C).
- Fix:
  - Ask cooking frequency in SG-2.
  - Learn the median time for each slot once it has 4 or more logs, and offer the change, never silently (0013 Q12).
  - Add a one-tap home / out / ready-made choice on main meals. "Done cooking" defaults to home.
  - Feed the results to the planner, `slotAt`, reminders and the phase 8 slot times.
- Owner: phase 3 (planner) with reminders; NEW (spine phase) for learning.

**SG-8. Cravings and cues are never captured as data.** [OBS-10]
- Status: DECIDED BUT UNBUILT. Severity: should.
- Evidence:
  - Lapse situations are "Not stored" (app/lib/features/today_log/day_notes_state.dart:21-23). The integration build has no craving entry.
  - Cue chips exist only on phase 8's counter (`CueChip`, origin/claude/phase-8-habits packages/engine/lib/src/cut_down/progress.dart:26).
  - "cravings" is in the spine (directions.md:123).
- Behaviour basis: 03 S8 2-week cue map (03-habit-change-pathway.md:290); 03 S11 (B, qualified); hunger-first gate (research/behaviour/gaps.md:65).
- Fix:
  - Add optional cue chips on any log, reusing `CueChip`, plus a judgement-free "craving" quick log.
  - The engine builds the cue map and gives the first insight at about 2 weeks.
  - Keep it private, and turn it off when the eating-disorder gate is positive.
- Owner: NEW (spine phase), after the phase 8 merge.

**SG-9. Week 1 prescribes instead of observing. Day 0 sells a planner, and the plan defaults are never overridden.** [OBS-3, J1, J5, J6]
- Status: CONTRADICTS (framing) and ABSENT (override). Severity: must.
- Evidence:
  - The welcome screen says "It plans meals and shopping around you" (app/lib/features/onboarding/steps/about_steps.dart:102-106).
  - Done goes straight to Today (goal_steps.dart:308-311), with no expectation line. The stale "examples" line is at :300.
  - The plan starts today (plan_state.dart:28), and Today leads with DinnerHero (today_screen.dart:92-107).
  - `startLibraryPlan` gets no baseline, log, times or slots (plan_state.dart:296-311). 0012:20 allows defaults only "as starting points that the baseline overrides".
- Behaviour basis: 01 S11 explicit expectation and value-first onboarding (01-disengagement-attrition.md:200-210; B/C); 03 S8 assess before proposing changes.
- Fix:
  - Change the welcome lead: "First Nouri learns how you eat (about 2 weeks, light logging), then you pick one step at a time."
  - Add on Done and on a Today card for days 1-14: "Two meals on most days is enough."
  - Put capture next to the plan, not under it. The plan is offered, not imposed.
  - At day 7-14, rebuild the plan defaults from the baseline and show why each default was chosen.
- Owner: onboarding and today_log; NEW (spine phase); the phase 3 planner for inputs.

### Goal and change

**SG-10. There is no single "current step" object. Habit, cut-down, conditions and plan each keep their own state.** [CH-1, CH-14]
- Status: ABSENT. Severity: must.
- Evidence:
  - The habit is app-only state (app/lib/features/habits/habit_state.dart:14-26,43-58). The engine has only the `HabitTick` enum (behaviour.dart:232).
  - Phase 8 keeps its own goal, step and offer state (progress.dart:1-17; cut_down_state.dart:82-135 on its branch).
  - Conditions keep their own (approaches_state.dart:223-245).
  - The planner reads none of these (plan_state.dart:266-275).
  - Habit history is lost when a plan is replaced (habit_state.dart:52-58), and day notes expire at 60 days.
- Behaviour basis: 03 S3 graded tasks with one active change (B/C); README.md:200 (one loop); 03-habit-change-pathway.md:141-149.
- Fix: add an engine `Pathway`, described in section 4. Today, the review, lapse, reminders, the planner and the AI context read only this object. Keep a compact history per step.
- Owner: NEW (spine phase).

**SG-11. The goal chosen in setup does not change the plan or the steps.** [CH-7, J3]
- Status: WEAK. Severity: must.
- Evidence:
  - Goals filter Learn topics (packages/engine/lib/src/learn/learn.dart:389,391,424) and set the weight-loss gate. The habit screen only echoes them ("You want: … For: …", habit_screen.dart:54-55,69-78).
  - The planner call passes no goals (plan_state.dart:296-311), so the engine `mainMealGoals` apply (library.dart:705-708).
  - There is no weekly process goal (03:327-330) and no "open goal" option (03:474).
- Behaviour basis: 03 S9 goal setting (A, d=0.34); behaviour plus outcome goals (B).
- Fix:
  - `Pathway.goal` holds the why, an optional outcome (hidden when numbers are off or the gate is on), and this week's process goal tied to the active step.
  - Ladder order and plan defaults read it. Say on the Done step what the goal changes.
- Owner: NEW (spine phase), with the phase 3 planner inputs.

**SG-12. There is no step ladder. Habit ideas are a fixed list, and "Stretch" opens a blank editor.** [CH-4, OBS-12, J13, J14]
- Status: ABSENT (a general ladder). Phase 8 has goal-specific ladders. Severity: must.
- Evidence:
  - Cue and action ideas are constants (habit_state.dart:72-83).
  - Stretch only calls `context.push(Routes.habit())` (day_parts.dart:251-252), though the copy promises "one small step more, in your plan" (:312).
  - Ladders exist only per goal on phase 8 (taper at progress.dart:77-88, fast food at :309).
  - There are no importance or confidence rulers (03:273).
  - "Plan whole days" depends on the ladder (0013:66).
  - Note: an early if-then plan is supported by evidence (01:210). The defect is the generic content, not the timing.
- Behaviour basis: 03 S3 (03:141-148; A low quality / B); 03 S7, S9; 03 S1 if-then (B); README.md:182.
- Fix:
  - An engine rule builds 5-8 rungs from baseline, goal, conditions and gates, ranked by impact × ease.
  - Phase 8's taper and fast-food steps become rungs.
  - Habit ideas and Stretch offer the next 2-3 rungs, with "not now". Cues come from logged moments.
  - Add the two rulers: confidence below 7 means a smaller step.
- Owner: NEW (spine phase), with the habits UI.

**SG-13. The weekly review answer is stored but never read. "Lighter" changes only reminders, and the review measures logging, not the change.** [CH-5, CH-11, J12 part, INT-9 part]
- Status: WEAK. Severity: should.
- Evidence:
  - `NextWeek` is written (day_notes_state.dart:92,211) and serialised (:147,160), and read nowhere else on any branch.
  - Lighter only lowers reminders (day_parts.dart:243-250).
  - The review counts logging days (behaviour.dart:244-296), and the positive notes cover legumes and fish only (behaviour.dart:62).
  - 0013:72 (the review moves cooking sessions) and 0013:142 ("Weeks with a plan") are unbuilt.
- Behaviour basis: 03 S9 weekly review (A, goal setting plus feedback); 03:333 "what got in the way / keep, adjust, make easier"; 03:438 target frequency against baseline; 01 S2 (B).
- Fix:
  - The review shows the active step's progress against baseline: positive, with no denominator under the gate.
  - Lighter / same / stretch moves the step, its target and the plan load.
  - Reminders become a separate choice.
- Owner: NEW (spine phase), with today_log.

**SG-14. Habit ticks are never read. There is no adherence feedback, no step-down, no "add a second change" and no automaticity check.** [CH-6]
- Status: WEAK. Severity: should.
- Evidence:
  - Ticks are written (day_notes_state.dart:198) and read only for today's chip (day_parts.dart:163).
  - The 0012:131 step-down rule (5 of 7 days for 3 weeks and SRBAI ≥5) is unbuilt, and SRBAI appears nowhere.
  - 03:148 (a second change at ≥70% for 2 weeks) and 03:439 (completion below 40% means "make it easier") are unbuilt.
  - `startedOn` survives a full replace (habit_state.dart:52-55).
- Behaviour basis: 0012 §3; 03 S2 (B), S3, S12.
- Fix:
  - Adherence comes from the ticks.
  - Add a 14-day SRBAI and offers to step down, make it easier, or move on, always asked.
  - Reset `startedOn` when the plan really changes.
- Owner: NEW (spine phase).

**SG-15. Welcome-back and "make it easier" change only reminders, never the step.** [CH-10]
- Status: WEAK. Severity: should.
- Evidence:
  - "Just dinners" only limits check-ins (day_parts.dart:415-460, :429).
  - After 4 "Not today" taps the easier offer returns steppedDown reminder settings (reminders.dart:715-724). The decided wording is 0012:154: "Want a lighter plan?", and at day 14 "simplify or pause".
  - Phase 8's `easeOffered` covers cut-down goals only (progress.dart:191).
- Behaviour basis: 01 S5 reward the return; 04 S3/S4 lapse, not relapse; 0012 win-back.
- Fix: these act on the `Pathway`: keep the step, drop to the previous rung or a lower target, or pause it. Reminders follow. Keep the shame-free wording.
- Owner: NEW (spine phase), with reminders.

### Integrate: conditions, habit goals, safety

**SG-16. Goals and changes live in four silos, and "one change at a time" is not enforced across them.** [INT-1, INT-2, CH-9]
- Status: CONTRADICTS. Severity: must.
- Evidence: there are four goal and change models.
  - The profile `Goal` (profile.dart:17-26).
  - Phase 8's `CutDownGoal`, entered from Me, the habit screen and its card (me_screen.dart:375, habit_screen.dart:131, cut_down_card.dart:97 on that branch). Today shows two separate cards (today_screen.dart:154-156 on phase 8).
  - Condition approach goal-changes, for example alcohol drink-less (approaches.dart:584-595).
  - The 0013 cooking stretch.
- Phase 8 can create a new stepping goal while an old habit plan stays active. Only the plan is queued (cut_down_setup_screen.dart:880-892), so the person has two concurrent changes.
- On integration, "one at a time" applies only inside the habit record (habit_state.dart:1-6).
- Spine: 0012:18-20; directions.md:123.
- Behaviour basis: 03:15 and S3 (one keystone change at a time, then stack); research/behaviour/habits.md:95-96 (C).
- Fix:
  - All of these become candidate steps in the one `Pathway` queue: one active change, at most one queued, across every source.
  - One review and one lapse entry point dispatch by step kind.
  - Starting a cut-down goal while a plan is active asks "replace or queue" for the whole goal.
- Owner: NEW (spine phase), with phase 8 and 6b folded in at merge.

**SG-17. Setup never offers sugar, caffeine, fast-food or alcohol goals. Cut-down is first reached from Me.** [J4]
- Status: ON A PHASE BRANCH. Severity: must.
- Evidence:
  - The setup Goals step offers health goals only (app/lib/features/onboarding/setup_copy.dart:91-97).
  - On phase 8 the first entry is the Me "Cutting down" row (me_screen.dart:365-376).
  - Caffeine ships unflagged (cut_down_flags.dart:9-15,41). Sweets, sweet drinks and fast food stay behind NOURI_CUT_DOWN and `bingeScreenExists=false` (:20,35).
- Behaviour basis: habits.md H S1 (one reduction goal at a time, C); 03 S9 (A).
- Fix: after the 6b and phase 8 merges, offer the cut-down kinds at the goal moment (setup, or after the baseline) through the same gates.
- Owner: phase 8 and 6b (merge order), then onboarding.

**SG-18. Observed eating does not feed the cut-down baselines, counts or habit ideas. The person captures the same thing twice.** [OBS-9, INT-6, J15]
- Status: DECIDED BUT UNBUILT. Severity: should.
- Evidence:
  - Phase 8 baselines are self-estimates ("A usual day", cut_down_copy.dart:252,255,306). Counts come from taps on the cut-down card.
  - Auto-counting "waits for the 0006 sweet and caffeine tags" (phase-8-habits-design.md:67-68,419).
  - No such tags exist on any branch.
  - Water has no drink kind (water_state.dart:23-27).
  - Cut-down never reads the plan or shopping state (a `git grep` on phase 8 finds nothing).
  - 03:89 decides "3 examples drawn from the person's own logs".
- Behaviour basis: habits.md H S1 cross-counting; 03 S8; 03 S6 home food environment (B).
- Fix:
  - Define the 0006 sweet, sweet-drink, caffeine and takeaway tags.
  - Count logs into the active goal with phase 8's 30-minute dedupe (design:255).
  - Pre-fill the baseline from SG-1 and SG-2; the person confirms.
  - Record a drink kind on the drink tap.
- Owner: phase 3 (tags), phase 8, NEW (spine phase).

**SG-19. Condition effects other than 3 are not applied. Goal pace, planning load, lapse script and food range never reach the plan, the habit or recipes.** [CH-8, INT-4, INT-9, J17]
- Status: WEAK. Severity: must.
- Evidence:
  - `adaptationProvider` has only display consumers (approaches_state.dart:122-126: "The rest … waits for the screens that use it"; me_screen.dart:128; profile_state.dart:100-123).
  - Phase 6b adds quiet windows only (applied_effects.dart:17-28 lists wordsOnlyFeedback, lowPeriodReminderCap and sleepQuietWindows).
  - `GoalPace` and `LapseScript` (dimensions.dart:64-111,416-431) are ignored by the HabitCard, Stretch and the LapseSheet (day_parts.dart:121-158,213-312,341-405).
  - Alcohol "not at all" promises "Alcohol never appears in recipes, plans, swaps or chat" (approaches.dart:597-601), but `alcoholAbsent` is not read by the planner, even though `isAlcoholLine` exists (packages/engine/lib/src/recipes/facts.dart:193).
  - A new habit plan can start during a depression low period: no habits file reads the adaptation or the safety pause.
  - Today: "No other condition changes your plan yet" (health_steps.dart:86-95). Approaches are behind NOURI_CONDITIONS, which is empty in the family build (conditions_flags.dart:20-21).
- Behaviour basis: 0015 adaptation (docs/decisions/0015-adaptation-by-need.md:56); [X10] grade B (approaches.dart:591-592); 0003 (tighten only).
- Fix:
  - The `Pathway` takes the merged Dimensions. Pace gates Stretch, new steps and plans. `regularEatingFirst` makes rung 1 "regular meals". Lapse uses `merged.lapse.script`. Holds block any new step.
  - Pass `alcoholAbsent` into DietRules.
  - Add each to `appliedEffects` with a consumer test.
- Owner: phase 6b, the phase 3 planner, NEW (spine phase).

**SG-20. Alcohol has no home on the path. It is not a cut-down kind, cannot be logged, and its approach is off.** [INT-5, J16]
- Status: DECIDED BUT UNBUILT. Severity: should.
- Evidence:
  - `CutDownKind` covers sweetDrinks, sweets, caffeine and fastFood only (phase 8 packages/engine/lib/src/cut_down/kinds.dart:34-45).
  - Alcohol is a wave-1 condition approach (approaches.dart:549-610), off in the family build, and waits for the alcohol rules (0015:61).
  - "energyAlcoholLineDue waits for alcohol logging" (phase-8-habits-design.md:68-69).
  - The setup label "Drinking less, or in recovery" (setup_copy.dart:46) changes nothing.
- Behaviour basis: 0015:20 (reduction goals no worse than abstinence, [X10], B); research/behaviour/conditions (alcohol).
- Fix:
  - Decide from [X10] whether "drink less" becomes a cut-down kind behind the 0003 alcohol red flags: pregnancy or trying to conceive means zero, under-18, glucose-lowering medicines.
  - Add alcohol capture so a baseline exists.
  - "In recovery" never gets a reduction target.
- Owner: phase 8 round 2, with phase 6 (alcohol rules).

**SG-21. Safety: weight loss is offered without the binge-eating screen, and the 6b screen is not wired to any gate.** [INT-7, INT-8]
- Status: ON A PHASE BRANCH (split across 6b and 8). Severity: must (safety, 0003).
- Evidence:
  - 0003 part 4.1 says the screen is "always asked" for weight goals (docs/decisions/0003-safety-boundary.md:74).
  - On integration, `DeficitBlock` has no binge-screen value (packages/engine/lib/src/profile/gates.dart:38-50), so `weightLossAllowed` (:157) can be true, and setup offers loseWeight (goal_steps.dart:41).
  - 6b builds the screen in English (binge_questions.dart:17-25,40,78; health_steps.dart:339-388,453-475), but its `SafetyGates.of` (gates.dart:89,109-111) never reads it.
  - Phase 8 adds a `bingeScreen` parameter, but every caller passes notAvailable. It hard-codes `bingeScreenExists = false` (cut_down_flags.dart:35) and never passes `fourFourCheckInExists` (:50), though that check-in is BUILT.
  - There is no Romanian text.
- Behaviour basis: 0003 part 4.1 is safety, not behaviour evidence; research/behaviour/conditions/binge-screen.md on 6b (grade C gate).
- Fix:
  - Merge 6b, then phase 8.
  - Feed `EatingScreen.binge` into `SafetyGates.of(bingeScreen:)` and `CutDownAccess`, and derive both flags from the real features.
  - Add Romanian text marked unvalidated.
  - Do this before anything else that offers a deficit or a sugar or fast-food goal.
- Owner: phase 6b (screen, Romanian) and phase 8 (consumer).

### Plan, recipes and shopping serving the path

**SG-22. Lunch can only replace dinner. The meal toggles are hidden in "Plan length" and absent in the demo. The "What to plan" card (0013 Q2) is unbuilt.** [CH-12, J7]
- Status: DECIDED BUT UNBUILT (card); WEAK (toggles). Severity: must. This is the iPhone finding.
- Evidence:
  - `PlanMeals.slots` is [lunch OR dinner, breakfast?] (plan_state.dart:120-134), the same on phase 3.
  - The chips exist only on real data, inside the "Plan length" sheet (plan_length_sheet.dart:33,53-70). It is reached from plan_screen.dart:116 and Me (me_screen.dart:279-283).
  - The engine sets `wholeDay` only when all 3 slots are present (library.dart:780), which can never happen.
  - The card and "Plan whole days" are decided at 0013:66-67, and already routed (TASK.md:314).
  - The demo build on Daniel's iPhone (GitHub Pages) is therefore dinner-only.
- Behaviour basis: 0013 Q2 (Mills 2017, C); research/behaviour/02 burden.
- Fix:
  - Build a visible "What to plan" card pre-filled from the baseline.
  - Allow lunch and dinner together, and show the chips in the demo.
  - Offer "Plan whole days" as a ladder rung, with consent.
- Owner: phase 3 (already routed).

**SG-23. The 0013 Q3 "one step above baseline" cooking stepper is unbuilt. The plan always uses 3 sessions.** [CH-3]
- Status: DECIDED BUT UNBUILT. Severity: must.
- Evidence:
  - The decision is at 0013:72. "Not built yet: the stepper (the app always passes the default) … setup does not ask that baseline yet" (0013:76).
  - No app file passes `cookingSessionsPerWeek` (library.dart:664,706; planner/model.dart:434 = 3).
  - Phase 3 does not change this.
- Behaviour basis: 03 S9 (A for goal setting; C for one step above baseline); 03 S3.
- Fix:
  - Sessions = min(baseline+1, 6), or 2 when the baseline is 0-1.
  - Show the stepper, and let the weekly review move it one step with consent.
- Owner: phase 3 (planner), with NEW (spine phase) for the baseline.

**SG-24. The fast-food goal conflicts with the plan's free "eating out" evenings, and the planned "fast night" is unbuilt.** [INT-3]
- Status: DECIDED BUT UNBUILT. Severity: must.
- Evidence:
  - Every main meal that is not a cooking session becomes a free slot (packages/engine/lib/src/planner/planner.dart:6-9; model.dart:498). Leftovers are off by default (planner.dart:41,781-783), so about 4 of 7 evenings are free.
  - The copy suggests "eating out" / "o masă în oraș" (app/lib/features/plan_recipe/plan_copy.dart:102,110,120,128).
  - Phase 8 research decides a planned "fast night" (habits.md:155,339 on that branch). The only code is a protein note (eligibility.dart:204,494).
  - `plan_state.dart:188-228` reads no cut-down state.
- Behaviour basis: habits.md:155-157,335-339; 0013 Q3; 03 S6 (B).
- Fix:
  - While a fast-food step is active, the free-slot copy drops "eating out". The usual takeaway night gets a meal of 20 minutes or less, or leftovers.
  - The "plan the replacement night" rung writes a locked slot.
  - Set the free-slot count from the baseline.
- Owner: phase 3 planner, with phase 8.

**SG-25. Sugar goals do not shape planned recipes, swaps or the shopping list.** [INT-10, J15 part]
- Status: ABSENT. Severity: nit.
- Evidence: the planner tiers have no "active goal" term (planner.dart:17-22). There are no sweet tags on any branch.
- Behaviour basis: habits.md "Sweets" step 3 (regular-eating anchor); gaps S2 (no restriction under the eating-disorder gate).
- Fix: once tags exist, the active step adds a soft planner tier or a planned snack, plus shop hints. Never a hard filter under the gate.
- Owner: phase 3 planner, with phase 8.

**SG-26. There is no cue reminder for the if-then plan on integration.** [CH-13]
- Status: ON A PHASE BRANCH. Severity: nit.
- Evidence: 0012:117 moment 3. Integration has capture slots only (reminders.dart:44). Phase 8 adds `CueReminder` (reminders.dart:160-192; reminders_state.dart:187-192 on that branch).
- Behaviour basis: 03 S1/S2 (B); 0012 §2.
- Fix: merge phase 8 and attach the reminder to the `Pathway` active step, not to cut-down only.
- Owner: phase 8 merge.

**SG-27. Reminders in weeks 1-2 send the person to an Add sheet that captures nothing real.** [J19]
- Status: WEAK. Severity: nit.
- Evidence: reminders taper over 14 days at default times (reminders.dart:78-83), and they lead to the Add sheet (SG-3).
- Behaviour basis: 01 S3 adaptive reminders (B).
- Fix: none in the reminder engine. Fixing SG-3 fixes this. Later, time reminders from learned meal times (SG-7).
- Owner: reminders, after SG-3.

**SG-28. Me has no "Your path" or "what Nouri knows about how you eat" view.** [J18]
- Status: ABSENT. Severity: should.
- Evidence: the Me groups have no baseline, goal or step (app/lib/features/chat_me/me_screen.dart:47-60). Phase 8 adds only a "Cutting down" row.
- Behaviour basis: 03 S10 (mastery), S12 (identity); 01 S1 mirror (A).
- Fix: add a "Your path" card: the baseline in one sentence, the goal, the current step and its weeks, earlier steps, and the next candidate. It is editable, with autonomy wording.
- Owner: NEW (spine phase).

## 4. Proposed spine design

One engine module, `packages/engine/lib/src/pathway/`, is pure Dart and owns the person's path. The app reads it and never keeps a second copy. Each part is listed with its evidence grade (from research/behaviour/) and the existing code it reuses.

| Part | What it holds | Evidence | Reuses |
|---|---|---|---|
| **EatingLog** | One row per eating occasion, for 28 days: minute, slot, food or dish id, source, home / out / ready-made, drink kind, optional cue chip. In export and delete. | 02 S1-S3 (C-B); 01:174 window (C) | Phase 3 clock stamp, `slotAt`, `place()`, `MealSource`; phase 8 `CueChip`, 30-minute dedupe |
| **Baseline** | Setup answers (SG-2 tiles, cooking evenings, when and where), later overridden by values derived from EatingLog: usuals, median slot times, home-cooked mains a week, sweet, caffeine and takeaway counts, cue map. | 03 S8 (C for COM-B, B for tailoring) | `OccasionCounts`; phase 8 `usualPerWeek` reads and writes it |
| **Goal** | The person's why, an optional outcome (hidden under the gate or when numbers are off), and this week's process goal. | 03 S9 (A goal setting; B behaviour plus outcome) | Profile `Goal` and `Why` enums |
| **Gates** | One merged view: 0003 `SafetyGates` (including the binge screen), the safety pause, merged condition `Dimensions` (pace, holds, lapse script, food range), and phase 8 eligibility. Gates only tighten. | 0003 (safety, not behaviour evidence); 0015 | gates.dart, dimensions.dart, phase 8 eligibility.dart, 6b `applied_effects` |
| **Candidates and ladder** | Steps from every source: habit if-then ideas, cut-down kinds (taper and fast-food rungs), approach goal-changes, plan-load steps (cooking +1, add lunch, plan whole days). Ranked by impact × ease toward the goal, filtered by Gates. Importance and confidence rulers: below 7 means a smaller rung. | 03 S3 (A low quality / B), S7, S9 | Phase 8 progress.dart ladders; habit_state ideas become the fallback |
| **ActiveStep and queue** | Exactly one active step (if-then plus target), at most one queued, across all kinds. Holds block new steps. | 03:15, S3 (B/C); habits.md H S1 (C) | `habitProvider` single plan; phase 8 one-goal rule |
| **Adherence and feedback** | From ticks or counted logs against baseline, positive only, words-only under the gate. 14-day SRBAI. Step-down, make easier or move on, always asked. | 01 S1 (A); 03 S2 (B), 03:148, :439; 0012:131 | `HabitTick`, `logObservation`, reminder offer pattern (reminders.dart:712-743), phase 8 `easeOffered` |
| **PlanHints** | What the plan and the shop read: main slot or slots, meal times, cooking sessions, breakfasts, fast-night slot, soft goal tier, alcohol-absent, shop default snacks. | 0013 Q2/Q3 (C); 03 S6 (B) | `startLibraryPlan` parameters that already exist (goals, times, `cookingSessionsPerWeek`); DietRules |
| **WeeklyReview** | Shows the step's progress, then lighter / same / stretch moves the step, its target and PlanHints. A pattern mirror at day 7, day 14, then monthly. | 03 S9 review (A); 01 S11 (B/C) | behaviour.dart `WeeklyReview`, `NextWeek`; day_parts review UI |
| **Lapse and welcome-back** | One entry point, which picks the script from Gates and acts on the step (previous rung, lower target, pause). | 01 S5; 04 S3/S4 | LapseSheet, WelcomeBackCard, phase 8 lapse sheet |
| **History** | A compact record per step (start, end, weeks met) so climbed steps can be shown. | 03 S12 identity | none |

Flow:
1. **Days 0-14, observe.** Setup asks the safety questions first, then the optional baseline tiles. The Done step sets the expectation. Today leads with capture. The plan is offered from defaults and labelled "a starting point". An early if-then plan stays allowed (01:210).
2. **Day 7-14, mirror and goal.** "What Nouri has noticed" appears, and the person corrects it. The goal is confirmed, and habit goals (sugar, caffeine, fast food, alcohol) are offered here through Gates.
3. **Pick one step.** The ladder offers 2-3 rungs from all sources, and the person picks one. PlanHints update, so the plan, recipes and shop follow the step.
4. **Weekly loop.** The review moves the step and plan load, with consent. A lapse or a gap eases the step, not only the reminders. At 70% or more for 2 weeks, or the step-down rule, the next rung is offered.

Under the eating-disorder gate, everything stays frequency-only, words-only and free of restriction. Gates can only tighten.

## 5. Suggested order of work

1. **Merge what exists. No new design needed.**
   - Phase 3 (7d3c56a: clock stamp, slot, no overwrite; fixes SG-5 time and J10).
   - 6b, then phase 8, with the binge-screen gate wiring (SG-21) done in the same merge. This is safety and comes first.
   - Phase 8 brings `CueReminder` (SG-26).
   - These follow the 2026-12-17 "everything on main as it is ready" direction.
2. **Phase 3's next pass (already routed):** the "What to plan" card, lunch and dinner together, chips in the demo (SG-22). Add the `cookingSessionsPerWeek` stepper (SG-23) and the 0006 sweet, caffeine and takeaway tags (SG-18). These fix what Daniel saw on his iPhone, and the tags unlock auto-counting.
3. **A new spine phase (recommended).** No existing phase owns the cross-cutting model. It starts now, engine-first, the way phase 9 started research-first:
   - a. EatingLog and a common retention window (SG-1).
   - b. Baseline and the "Where you are now" step (SG-2).
   - c. The expectation and observe-first framing (SG-9).
   - d. The pattern mirror (SG-6), usuals (SG-4), learned times and cooking (SG-7), cues (SG-8).
   - e. The `Pathway` with Gates, ladder, active step, review, adherence and lapse (SG-10 to SG-16, SG-19 consumers, SG-28).
   - f. PlanHints into the planner (SG-11, SG-24, SG-25).
   Engine work (a, b, e) can run in parallel now. Screens wait for the phase 3, 6b and 8 merges, so it does not collide with them.
4. **Phase 4:** real typed and voice capture once the DPA health-data gate allows it (SG-3). Until then, a structured "what was it?" pick or type. Then photo recognition.
5. **Phase 8 round 2, with phase 6 alcohol rules:** decide where alcohol lives (SG-20). Fold the cut-down kinds into `Pathway` step kinds (SG-16) and offer them at the goal moment (SG-17).
6. **Combined audit (already decided):** check SG-1 to SG-28 as part of the behaviour-science pass, then the regroup before phase 9 screens.

Recommendation: yes, a new phase is needed. The spine is a cross-cutting engine model (EatingLog, Baseline, Pathway, PlanHints) that every phase reads. Leaving it to the combined audit would make phases 3, 6b and 8 each keep building their own silo.

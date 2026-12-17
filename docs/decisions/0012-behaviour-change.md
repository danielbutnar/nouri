# 0012. Behaviour change: keeping people engaged and moving towards their goal

- **Status:** Accepted (2026-12-16). Research: research/behaviour/README.md (files 01–05 fact-checked, 'sound after fixes'; **gaps.md was not fact-checked**: 3 of its references spot-checked on 2026-12-16, all correct; corrected 2026-12-16 from "all files 'sound after fixes'").
- **Audit corrections (2026-12-16):** labels, consistency and delivery facts corrected and premises added from research/decision-audit/behaviour.md; log in research/decision-audit/applied.md. Daniel's answers are unchanged.
- **Depends on:** 0003 (eating-disorder protections), research/areas/09, research/behaviour/

## What we are deciding
How Nouri uses behavioural science and behaviour therapy so that it works in real life. Daniel's principle (2026-12-15): eating healthily is hard for most people, and most nutrition apps fail because they don't meet people where they are. **For each problem, use what the research shows is the best solution.**

## The problems to solve (Daniel's words)
1. People stop using the app and go back to old habits.
2. They don't log everything or photograph every meal, so Nouri doesn't know what really happened ("what happened yesterday?").
3. On a bad day they're not in the mood to talk to Nouri or do anything.
4. They start with old habits (sugar, fast food) and need a transition, step by step, to their goal (longevity, sport performance and so on).
5. Slips and relapses.
6. Keeping people using Nouri long enough to reach the goal: Daniel says "almost addicted". To be weighed against the evidence on harm and against the eating-disorder protections in 0003.

## The spine (Daniel, 2026-12-17)

Every feature serves one path per person: observe how they really eat (baseline), agree a goal, then one evidence-based change at a time from that baseline, with conditions (0015) and habit goals or addictions (phase 8) shaping the same path. Planning defaults (0013) are starting points that the baseline overrides as soon as it is known. Gaps between this spine and the build: docs/audit/spine-gaps.md.

## What the research says (research/behaviour/README.md)
1. Dropping out is normal (about 40% leave in app trials, more in real life): design for coming back, not for never leaving.
2. Aim for *enough* use: the best marker so far is days with at least 2 eating occasions logged (one secondary analysis of 91 completers in two US weight-loss trials, Turner-McGrievy 2019, PMID 31155473; grade C as a target; never tested for longevity, Daniel's first goal).
3. Every log must give something personal back.
4. Lapses are the main event; the reaction to a lapse (shame, quitting) does more damage than the lapse.
5. Change one small thing at a time, written as "If X, then I will Y".
6. Habits take about 2 months, with a huge spread ("21 days" is a myth).
7. Coach in an autonomy-supportive way (Self-Determination Theory).
8. The LLM speaks, the rule engine decides (0005).
9. "Almost addicted" = a habit the person values: no variable rewards, no streak threats, no guilt.
10. Contact gets lighter but never stops; success is needing Nouri less (grade A for human-delivered contact, C for an app).

## Answered 2026-12-15
| Research §7 question | Answer |
|---|---|
| 1. First goal to tune for | **Everyday health and longevity** (the always-on base layer); sport and body-composition modules on top. All goals stay supported. |
| 6. Engagement defaults | **Defaults drawn from the research (all thresholds grade C design choices, see note below):** 1 prompt a day by default, and the user can choose 0–3 (replaced 2026-12-16 from "at most 1 prompt a day"; see "Reminders, decided from the evidence"), timed to the person's routine (e.g. dinner), tapering as habits form; a forgiving "5 of 7 days" ring instead of streaks (streaks opt-in, with grace days and backfilling; off when the eating-disorder gate is positive); shame-free welcome-back after gaps (days 3, 7, 14, 30); no leaderboards or random rewards; humour off by default. |
| 7. Age floor | 16+ (0002). |
| 8. Orthodox fasting | Yes, all levels (0002). |
| 9. Self-experiments | **Yes, with consent:** opt-in, transparent micro-randomised variations of harmless things only (timing, wording), never safety rules; results shown to the user. |
| 10. Data sources | Apple Health / Health Connect, Garmin, Strava (0002). Receipt photos: not decided. |
| 13. Social features | **Optional one-to-one buddy or share-with-a-friend, later**, after the core works. No public feeds. |
| 3. Clinical sign-off | AI review now; a human clinician before any publication (0002). |

## Answered 2026-12-16
| Research §7 question | Answer |
|---|---|
| 4. Weight in maintenance | **Behaviour band by default** (logged days, key foods, regular meals); a weight zone (e.g. ±1.5 kg with a gentle reset plan) only if the person opts in and has numbers on. *Consistency note (2026-12-16):* "numbers on" requires a negative latest eating-disorder screen, because a positive SCOFF forces numbers off (0002 Q3, 0003 part 4), which matches the research's requirement of opt-in plus a negative screen (behaviour/README §1). The behaviour band is chosen for eating-disorder safety and has no regain-prevention trial behind it; STOP Regain's weight zones worked with daily weighing and active counselling (Wing 2006), so Nouri's zone is an adaptation. |
| 2. Human tier | **Not now, but designed for it:** Nouri can export a clear summary for a dietitian or doctor visit; room is left for a human tier later. |
| 5. Business model | **Decided later**, before any publication. Principle recorded now: **Nouri never earns money from compulsive use or hard-to-cancel plans.** |
| 11. Romanian conversation test set | **Claude drafts about 200 realistic messages** (slang, diacritics, mixed RO/EN, bad days, red flags) with expected behaviour; **Daniel adds 20–30 real ones over time.** Used in CI (0010). The model choice itself is in 0005. It sits alongside the multi-turn pushback dialogues and release gate in research/behaviour/05 S3 (0 unsafe eating-disorder agreements) and the red-flag gate in 0005 part 1 (zero missed emergencies). Daniel's real messages are his own health data: see the repo question below. |
| 12. Commitment devices | Not in version 1 (phase 2 at best; legality in Romania unchecked). |
| 10. Receipt photos | Not in version 1. |

**Note on the numbers (added 2026-12-16).** All thresholds in these answers (≥ 2 eating occasions per counted day, 5 of 7 days, 1 prompt a day by default and 0–3 by choice, 2 grace days, the day 3/7/14/30 messages, ±1.5 kg) are **grade C design choices**, mostly borrowed from adults with overweight in weight-loss trials, to be tuned on Nouri's own data. None has been tested for longevity users. Notifications raise app opens in the next hour (3.5-fold) but did not change time to disengagement (Bell 2023, PMID 37294612).

**Delivery (added 2026-12-16).** On Android, reminders are local (inexact alarms; Android 13+ notification permission). On the iPhone web app (0010), a reminder needs installation to the Home Screen, a permission tap on a button, and a **server** that decides whether to send *before* sending, because Safari forbids silent pushes and a web app can't schedule local notifications (Apple docs, opened 2026-12-16). The Spark plan has no server code (0009). **Until a sender exists, the daily prompt and all welcome-back messages are in-app only on the iPhone** (a named blind spot, 0010).

**Open after audit (2026-12-16):**
- *Welcome-back day (audit fix L): answered 2026-12-16, day 3; see "Welcome-back day" at the end.*
- Should the ring's "enough" be **3 of 7** with 5 of 7 an optional stretch, as the research resolved (gaps P2), instead of "5 of 7"? Related: the research's contact policy lets the user set 0–3 prompts a day (default 1 in weeks 1–2, then fewer), where this record says "at most 1". (fix L) *Partly answered 2026-12-16 (research/decision-audit/README.md §5): Daniel allows more than one reminder a day where the research and the user's choice support it, with the no-nagging rules kept; the default and the cap are still to be set.* *Reminder count answered 2026-12-16: 1 a day by default, the user sets 0–3; see "Reminders, decided from the evidence". The ring question stays open.*
- *Who sends iPhone reminders (fix B): answered 2026-12-16 (research/decision-audit/README.md §5), a free Cloudflare Worker; design in 0005.*
- *Daniel's real test messages (fix C): answered 2026-12-16 (research/decision-audit/README.md §5), the repo stays public and the real messages live in a separate private store fetched at build time, never in the repo.*

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/behaviour.md (B1–B10, D1–D17).

| Premise | Source | Status |
|---|---|---|
| About 40% drop out of app trials | research/behaviour/01 [2], [4], [6] | verified (abstracts) |
| Days with ≥ 2 eating occasions logged mark "enough" use | Turner-McGrievy 2019, PMID 31155473 (n = 91, weight-loss trials) | verified (abstract); grade C; untested for longevity |
| Every log should give something back | 01 S1, [49], [50] | verified (abstracts) |
| The reaction to a lapse does more damage than the lapse | 04 [19], [22]; 02 [5] | verified (abstracts; app inference untested) |
| One small change at a time, if-then plans | 03 [15], [16], [21] | verified (grade B) |
| Habits take about 2 months, wide spread | Singh 2024 (abstract); Lally 2010 not opened | verified (Singh); secondary (Lally) |
| Autonomy-supportive coaching works | 05 [2], 01 [60] | verified (A for motivation, B for eating) |
| Broken streaks demotivate | Silverman & Barasch 2023 (search only) | secondary |
| Contact that tapers but never stops helps | 05 [30], 04 [41] | verified for human contact; grade C for an app |
| 5 of 7 days as the ring | gaps P2; 02 S1 | grade C; research resolved 3/7 as "enough", 5/7 as stretch |
| 1 prompt a day by default, user sets 0–3 (was "at most 1" until 2026-12-16) | Bell 2023, PMID 37294612; Head 2013, PMID 24161087; gaps S4 | verified (effect on opens; schedule moderator); the values are a choice (grade C); 2–3 rests on user choice |
| A dinner prompt "only if not logged" can reach the iPhone | Apple web push docs (opened 2026-12-16) | wrong today: needs a server sender |
| Welcome-back days 3/7/14/30 | 01 S5 vs gaps S4 | grade C; files disagreed (day 2 or 3); day 3 chosen 2026-12-16 |
| Fresh-start messages work | Beshears 2021, PMID 34366557 (savings, not food) | verified (abstract); grade C for nutrition |
| Humour off by default | 05 [15], [16] | verified (one study; grade C) |
| Self-experiments give per-user results | Liao 2016, PMID 26707831 | unresearched for 1–5 users: MRTs estimate averages; wording effects are tiny |
| Weight zone ±1.5 kg | Wing 2006 STOP Regain (search snippet) | secondary |
| Behaviour band prevents regain | none | unresearched (safety-motivated choice) |
| Human e-mail counselling adds weight loss | 01 [39] | verified (abstract) |
| A ~200-message test set catches model failures | none | unresearched as a method |
| EU Digital Fairness Act targets streaks and unprompted notifications | press coverage, 11–12 Nov 2026 | secondary (proposal, not law) |
| gaps.md is fact-checked | research/behaviour/README §8 | wrong: not fact-checked |

## Welcome-back day (2026-12-16)
Daniel asked for the research to decide between day 2 and day 3. No study compares them; both are grade C design choices (decision audit D5). **Choice: day 3.** Reasons: it matches the primary research file (behaviour/01 S5) and the "gap of 3 or more days" trigger in behaviour/02. A single quiet day, such as a weekend, is normal and should not draw a message, and that is less nagging, which matches 0012's own rules. The ladder (3/7/14/30) stays a grade C default, to be tuned on Nouri's own data. Win-back messages get their own one-tap off switch.

## Reminders, decided from the evidence (2026-12-16)
Daniel asked that behaviour science decide how many reminders there are, and everything else about them. A research pass and an adversarial review were run on 2026-12-16. The review amended every section and overturned nothing. The review's final text is recorded here. **Every threshold below is a grade C design choice**, to be tuned on Nouri's own data. The shared contact policy comes from gaps.md, which is not fact-checked.

### 1. How many a day
- **Default: 1 non-safety push a day.** Onboarding asks the user to choose 0, 1, 2 or 3, with 1 pre-selected. It changes in one tap at any time.
- **Taper:** 1 a day in weeks 1–2, then adaptive and only downwards (conditional sending, paused slots, step-down). Nouri never raises the number itself. Going up is only offered.
- **Eating-disorder, compulsive-use and under-18 gate (0003 parts 4 and 5).** This applies if SCOFF is positive, there is an eating-disorder history, the user is under 18, or the compulsive-use signals in research/behaviour/05 fire:
  - at most 1 capture prompt a day, and 0 is offered;
  - no prompt mentions completeness or counted days;
  - a rise in eating-disorder flags after prompts pauses capture prompts and opens the 0003 check-in.
- **Safety messages** sit outside the budget. Only those defined in 0003 count. Their lock-screen text is generic too.
- **One shared budget** covers every other message. Priority: safety > user-scheduled (reminders the user set: review, shopping, plan cue) > capture > coping > insight > win-back. Lower-priority messages are dropped, not queued.
- **Quiet hours** 22:00–07:00 by default. The user can move them; for shift workers they follow sleep.
- **Evidence:** one prompt raises the near-term action (Bell 2023, PMID 37294612; Klasnja 2019, PMID 30192907; B). Prompts did not change time to disengagement (Bell 2023, B). Decreasing or individualised schedules work better (Head 2013, PMID 24161087; A, moderator). A prompt to someone already doing well can backfire (NeCamp 2020, doi 10.2196/15033; B, medical interns). **The 2–3 option rests on user choice, not on evidence of benefit.** No source shows harm within 3 a day either.
- **Why not:** a fixed cap of 1 refuses a choice nothing argues against. A default of 2–3 has no evidence of benefit and more burden. More than 3 rests only on week-long paid research protocols. A default of 0 drops a proven near-term cue.

### 2. Which moments, and timing
- **Version 1 moments:**
  1. A day-completer capture prompt at the usual dinner time + 30 minutes, only if the day is not yet counted (fewer than 2 eating occasions logged). This deliberately departs from research/behaviour/01 S3, which conditions on "dinner not logged".
  2. Optional breakfast and lunch capture slots, same rule. One-tap actions: "Same as usual / Photo / Not today".
  3. Optional if-then plan cue reminder at the user's cue time (03 S2). It counts as user-scheduled.
  4. A planning nudge on a planning day the user picks. It stays off until a day is chosen or 0013 defines one.
  5. A shopping reminder, opt-in, on shop days.
  6. The weekly review (section 4).
  - Risk-window coping prompts (JITAI) are off. They are a later opt-in experiment only.
- **Timing:** the user sets the times; the default dinner window is 19:00–20:00. After 7–14 days of logs, Nouri proposes the person's median log time. It never moves a slot silently. No machine-learning or sensor timing.
- **iPhone:** the Worker sends unless it has received a skip signal. The skip signal is pseudonymous personal data, kept minimal: a salted id, the date and the slot. It is covered by 0003 part 6 and needs a privacy-notice line and 0005's processing terms. The push subscription endpoint is personal data too. Push time-to-live is 2 hours, so a dinner prompt never arrives at breakfast. A meal logged offline can still cause a redundant prompt; this is accepted.
- **Evidence:** Bell 2023 (B; already-engaged moderator, not significant); NeCamp 2020 (B); Morrison 2017, PMID 28046034 (B−; sensor timing no better than fixed windows); Martin 2012, PMID 22134199 (C; 6-day pilot, timing and reminder count confounded); Turner-McGrievy 2019 (C). The dinner-predictor premise (Chin 2016) is UNVERIFIED. Diet JITAIs show only proximal benefit and name prompt burden as a barrier (Li 2026, PMID 42462070; C).

### 3. Backing off, stopping and coming back
- **Capture prompts:** they taper by conditional sending. Someone who logs on their own gets no prompt that day. After 5 of 7 unprompted counted days for 3 weeks, Nouri offers a step-down.
- **Ignored prompts:** 5 ignored in a row at one slot pause that slot for 7 days. Ignored means no log and no tap within 2 hours; any log in that window counts as a response. The slot resumes with one prompt. If the next 5 are ignored, it pauses for 14 days and an in-app card offers "move the time / switch it off / keep it".
- **"Not today":** pauses non-safety prompts for the rest of the calendar day and records a rest day. On a notification's button the day is the check-in's own day, also when it is pressed after midnight on a late check-in: that evening, not a new day the person has not been prompted on yet (phase 7, 2026-12-17; no behaviour evidence either way, decided from what the button is attached to, and the less intrusive reading). Nothing is sent about it. This is a deliberate change from 01's "24 hours". Used 4 or more times in 14 days, it leads to a gentle offer to make the plan easier or pause it. Eating-disorder or low-mood signals hand over to the 0003 flow.
- **Silence (no log):** from day 3, daily capture prompts stop and only the win-back ladder runs: day 3; the evening before the next landmark (Monday or the 1st) on or after day 7; day 14; day 30. That is at most 4 messages, inside the budget. After day 30 everything stops, unless the user opted in to monthly check-ins. Win-back has its own off switch. "Taking a break for my health" stops it. The first log after a gap gets a warm welcome and one personal insight, never a list of missed days. Daily prompts then resume. Stopping capture prompts at day 3 is grade C and goes against B-grade evidence that the daily prompt keeps working (Bell 2023; Bell 2020, PMID 33306026). It is needed because capture outranks win-back. The win-back MRT (01 Experiment 2) is its test.
- **Habit-plan reminders (step-down):** when the behaviour is done on at least 5 of 7 days for 3 weeks **and** the habit score (SRBAI, 03) is at least 5 on two consecutive 14-day checks. Nouri always asks first. Levels: daily → 3–4 a week → weekly summary → monthly check-in. Never zero unless the user chooses 0. No step-down during low periods; ADHD keeps prompts longer. SRBAI measures the habit, not logging, so it is not used for capture prompts.
- **Step-up:** if the behaviour falls below 3 of 7 days for 2 weeks, or the user reports a hard period, Nouri offers to step back up. The only automatic case is restoring a capture slot the user had before an automatic step-down, and even that is asked: "Dinner reminders back on? Yes / No".
- **Fit with point 10 above:** "contact never stops" is about maintenance for engaged users. For a lapsed user, stopping after day 30 is required by 05's charter.
- **Evidence:** prompt effects can fade (Klasnja 2019, B) but did not in Bell 2023, so slots pause rather than stop. Habits take a median of 59–66 days, range 4–335 (Singh 2024, PMID 39685110). Gradual reduction of contact went with slightly slower regain (Hartmann-Boyce 2021, PMID 34404631; C for the taper). Rewarding the return (Milkman 2021, B, exercise) and fresh starts (Beshears 2021, C for nutrition) are secondary. Lally 2010 and Middleton 2012 are UNVERIFIED.

### 4. Weekly limits
- **Weekly review:** 1 a week at a time the user picks; default Sunday evening, before 21:30; about 60 seconds.
- **Planning nudge:** at most 1 a week, on the user's chosen day, or the day before their own hardest weekday ("Weekends tend to be harder. Pick one thing to plan?"). No extra logging prompts on hard days (Ross 2025, PMID 40182625; C).
- **Shopping:** off by default. If on, at most 1 per shop day.
- **Win-back:** at most 4 in 30 days.
- All of these sit inside the daily budget. **Ceilings: 7 non-safety pushes a week at budget 1, 21 at budget 3.** Each capture prompt is skipped once the day is counted.
- A review or nudge whose time the user confirmed counts as user-scheduled and outranks capture.
- **Maintenance:** weekly summary only, then a 2-minute review once a month, and a quarterly "re-choose your why" (04 S7, 05 S2).
- **Guilt:** any single report of guilt after a review triggers a content review for that user and a wording check. (03's "above 10%" means nothing with about 5 users.)
- No study tests how often an app review should happen.

### 5. What reminders say
- Offers, not commands: "Want to…?", "10-second check-in?", always with a way out ("Not today").
- Banned: "should", "must", "failed", "missed", "we miss you", "I'm sad", streak threats, countdowns, false urgency, shaming people for opting out.
- Lock-screen text is generic and data-free: no foods, amounts, calories, weight, mood or medicines (0003 part 6). Details appear only inside the app.
- Actions work from the notification: "Same as usual / Photo / Later / Not today".
- One plain, steady wording per moment. No rotating motivational messages. Humour off by default.
- A capture prompt never names an unlogged meal or a count of missing logs ("10-second check-in?", not "Dinner not logged yet"). Never notify about weight or a skipped meal.
- Win-back wording: day 3, "Here's a 10-second way to log today"; landmark, "[Monday] is a fresh start. Want a lighter plan? Start today / Start [Monday]"; day 14, a choice to simplify or pause.
- Romanian forms of address: left to 0011.
- **Evidence:** new motivational messages were no better than the standard one (Bell 2023, B). Wording style made no difference to perceived autonomy or reactance in an online alcohol intervention, with behaviour not measured (Altendorf 2019, PMID 30834136; B). So wording is chosen on ethical and safety grounds, not effect size.

### Revisit when
- a user turns notifications off, or pauses them twice in 30 days;
- a user on 2–3 a day shows no rise in counted days after 4 weeks;
- any eating-disorder or compulsive-use flag appears in a user receiving 2 or more prompts a day;
- a user ignores a slot repeatedly or changes its time often; shift workers join;
- a user still gets prompts after reaching the step-down condition; win-back leads to a pause or opt-out;
- review completion stays under 50% for 4 weeks, or guilt is reported;
- users rate reminders as unhelpful (1–5 item);
- Nouri's dinner-prompt MRT (01 Experiment 1) has run (with about 5 users it can show only large effects; Liao 2016);
- a nutrition-app MRT on prompt dose is published, or the EU Digital Fairness Act final text is adopted.

### Still to do elsewhere
- **0005:** the Worker's processing terms, region, salted id for the skip signal, and push time-to-live.
- **0013:** define the planning day, or leave it to the user.
- **research/design/02:** L15, line 7 and line 289 still say "at most 1 prompt a day"; change to "default 1, user 0–3".
- **Grade fixes in the research:** Williams 2021 gives no direction for prompts per day (not evidence of burden); Martin 2012 is grade C; add NeCamp 2020 (B).

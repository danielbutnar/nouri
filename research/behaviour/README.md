# Behavioural science → Nouri

For Daniel. This is the short version of five research files, one critic's review and area 09. It says what the evidence supports, what Nouri should do, and what Nouri should not do.

**How to read the citations.** "01 [10]" means file `01-disengagement-attrition.md`, reference 10. "02" is `02-low-burden-capture.md`, "03" is `03-habit-change-pathway.md`, "04" is `04-lapse-relapse.md`, "05" is `05-motivation-coaching-ethics.md`. "gaps [G11]" is `gaps.md`, reference G11. "09 R14" is recommendation 14 in `research/areas/09-behaviour-safety-regulation.md`. "01 S3" means solution 3 in file 01. Every number below comes from those files. Nothing new was added here.

**Grades.** A = meta-analyses of RCTs. B = RCTs, micro-randomised trials or strong, consistent studies. C = observational, lab, expert opinion, frameworks or industry data. Where `gaps.md` regraded a claim, the new grade is used and marked "regraded".

**One warning up front.** Most of the evidence is good about *techniques*. Almost none of it tests *Nouri's exact design*. Nearly every threshold in this file (3 days, 50% drop, ±1.5 kg, 1 message a day) is a design choice graded C. Nouri has to test them on itself (section 6).

---

## The big picture in 10 lines

1. Dropping out is normal. About 40% leave app trials, and far more leave in real life (01 [2], [4], [6]). Design for coming back, not for never leaving.
2. Aim for *enough* use, not maximum use. The best diet marker so far is "days with at least 2 eating occasions logged" (01 [10]; one study, grade C as a target).
3. Every log must give something back: personal feedback, not generic tips (01 [49], [50]).
4. Lapses are the main event, not a rare failure. The reaction to a lapse (shame, quitting the app) does more damage than the lapse (04 [19], 02 [5]).
5. Change one small thing at a time, written as "If X, then I will Y", never "then I won't" (03 [15], [16], [21]).
6. Habits take about 2 months, with a huge spread. "21 days" is a myth (03 [7]).
7. Talk like a coach who respects choice (Self-Determination Theory). It reliably raises the kind of motivation that lasts (05 [2]; A for motivation, B for eating).
8. The LLM speaks; the rule engine decides. Unconstrained chatbots agree with unsafe ideas and have given dieting advice to people with eating disorders (05 [46], [W2]).
9. "Almost addicted" should mean "a habit the person values". No variable rewards, no streak threats, no guilt (05 S8, 01 S4).
10. Good evidence says contact should get lighter, never stop (05 [30]). Success is the user needing Nouri less.

---

## 1. The six core problems

### Problem 1. "People stop using it"

**What happens.** Pooled dropout in app trials for chronic disease is 43% (01 [2]); in digital diet trials 35–40% (01 [4]). Real-world mental-health apps keep a median 3.3% of users at day 30 (01 [6]). Half of Drink Less users were gone by day 22 (01 [8]). Fewer than half of diet trackers were still tracking after week 10 in two weight-loss trials (01 [10]). The drop is steepest in weeks 1–4 (01 [8], [9], [10]).

**Why.** Logging takes effort and often gives nothing back (01 [50]). Novelty fades (01 [27]). After a lapse, shame leads to avoidance (01 [65], 02 [5]). Low mood and anxiety predict a little less use (01 [24]). There is no person who expects anything (01 [40]).

**Best solutions, ranked.**

| # | Solution | Grade | Effect, population | Source |
|---|---|---|---|---|
| 1 | Define a small "minimum effective dose" and give tailored feedback on every log | A that tailoring changes behaviour; B that tailored feedback improves retention; C for the exact threshold | Self-monitoring without tailored feedback caused more dropout than with it (RCT, n = 178, non-nutrition). "Days with ≥2 eating occasions" explained 27% of 6-month weight loss (n = 91 completers, US weight-loss RCTs) | 01 S1, 01 [49], [50], [10]; gaps P3 |
| 2 | Supportive accountability: a person (or an honest AI) who agrees process goals and checks in | B (weight); A (mental health) | Human email counselling: −7.3 kg vs −4.9 kg automated at 6 months; equal at 3 months (01 [39]). Guidance improved adherence SMD 0.38 in anxiety programmes (01 [41]). An AI coach as a substitute is B−/C | 01 S2 |
| 3 | Few, adaptive reminders that fall over time | B | One notification raised the chance of opening the app within an hour 3.5-fold, but did **not** delay disengagement (Drink Less MRT, n = 350, 30 days) (01 [25]). Individualised or decreasing schedules beat fixed ones (01 [30], A moderator) | 01 S3 |
| 4 | Reward the *return*, use fresh starts | B (return reward, exercise); B regraded for fresh-start framing outside health; C in nutrition apps | In a 61,293-person gym megastudy, the best of 54 programmes gave a small reward for returning after a missed workout (01 [61]). A fresh-start framing field RCT (n = 6,082) raised savings over 8 months (gaps [G45]) | 01 S5, gaps S8 |
| 5 | Autonomy-supportive, values-based tone | A | SDT interventions: small-to-medium gains in autonomous motivation and behaviour, at end and follow-up (73 studies) (01 [60]) | 01 S6, 05 S1 |
| 6 | Forgiving consistency ("5 of the last 7 days") instead of fragile streaks | B mechanism (consumer experiments); C for health apps | Broken streaks lowered later engagement, more with self-blame; repair weakened the effect (01 [64], web) | 01 S4 |
| 7 | Spot disengagement early and reach out | C | A model flagged dropouts with 89% precision; 2 weeks of inactivity was a top predictor (01 [23]). Outreach itself is untested | 01 S7 |
| 8 | Light, permanent contact after the active phase | A for human-delivered; C for an app (regraded) | Extended care kept about 3.2 kg more off over 17.6 months (g = 0.385) (05 [30]) | 05 S2, gaps P3 |

**Avoid.**
- Gamification as the engine. Effects are small and fade: about −0.7 kg and +489 steps/day (01 [52]). In mental-health app trials it went with *more* dropout (01 [5]). Grade A.
- More notifications to fix retention (01 [25]).
- Tangible, expected rewards for using the app. In lab studies they lowered intrinsic motivation (d −0.28 to −0.40) (01 [59]). For health behaviours, a later review found no crowding-out, but behaviour still returns to baseline when rewards stop (05 [62], [19]).
- Money. Weight-loss incentives: SMD 0.18 while paid, 0.03 after (05 [19]). Faster regain afterwards (05 [25]). Grade A.
- "We miss you, you're slipping", false urgency, red X marks (01 table).

**What the user sees, and when.**
- Home screen: "This week: 4 of 7 days counted" (a day counts at 2 eating occasions, any mode). No calorie ring, no streak by default (01 S1, 02 S1).
- Within 2 seconds of a log: one personal observation from the rule engine, e.g. "Protein at dinner was higher on the 3 days you cooked at home" (01 S1).
- Sunday, at a time the user picks: a 60-second check-in. Last week's counted days, one question ("What made Tuesday easier?"), one process goal for next week, with "lighter / same / stretch" options (01 S2).
- After silence: the ladder in section 5. The first log after a gap gets "Welcome back" and an insight, never a list of missed days (01 S5).
- A one-tap exit reason, "I'm taking a break because tracking isn't good for me right now", stops all win-back messages and shows support (gaps P4 item 5).

---

### Problem 2. "They slide back into old habits (sugar, fast food)"

**What happens.** Lapses are frequent. App logs found about 1.6 lapses a day, three times what surveys caught (04 [10]). Lapses fall, then rise again later in a 12-month programme. They cluster at home, in the evening, at weekends (04 [7]). Learning theory explains why: new habits suppress old ones but do not erase them. Old habits come back with a new context (holiday, parents' house), with time, or after one taste (04 [4]). Even a CBT built to prevent regain did not stop most people regaining over 3 years (04 [40]). After weight loss, appetite rises about 100 kcal/day per kg lost (gaps [G13]).

**The real danger is the reaction.** People who blamed their first lapse on their character lost less weight (r = −0.36) (04 [19]). In real-life diaries, the classic "what-the-hell" binge did *not* appear (04 [22]). So in an app, the "what-the-hell" is probably *stopping logging*. That is an inference; 04 Experiment E1 tests it.

**Best solutions, ranked.**

| # | Solution | Grade | Effect, population | Source |
|---|---|---|---|---|
| 1 | A permanent maintenance mode with a personal stability band and pre-agreed responses (STOP Regain model) | A for maintenance programmes; B for the zone method; C for an app version (regraded) | Maintenance programmes: −1.56 kg regain at 12 months (45 RCTs) (04 [41]). STOP Regain: regaining ≥2.3 kg fell from 72% (control) to 46% (face-to-face) and 55% (internet); the internet arm did not lower *mean* regain (4.7 vs 4.9 kg) (04 [39]) | 04 S1, gaps P3 |
| 2 | A personal "lapse map" plus if-then coping plans for the 2–4 risky situations | B (regraded from A); holiday RCT B | Implementation intentions: d = 0.51 for adding healthy food, 0.29 for cutting (04 [89]). A Christmas self-weighing and planning RCT: −0.49 kg vs leaflet (n = 272) (04 [67]) | 04 S2, gaps S10 |
| 3 | Lapse recovery: normalise, self-compassion, one specific next step, no compensation | B for wellbeing and eating-disorder outcomes; C for weight | Self-compassion interventions vs controls: eating pathology g = 0.58 (59 studies) (gaps [G9]). A Romanian in-app RCT (n = 93) stopped binge eating rising after shame episodes (04 [35]). A self-compassion add-on to WW did not improve weight (04 [31]) | 04 S3 |
| 4 | Acceptance-based skills (notice urges, act on values) | B (weight) | Acceptance-based treatment vs standard: 13.3% vs 9.8% loss at 12 months; 64% vs 49% kept ≥10% off (n = 190) (04 [44]) | 04 S8 |
| 5 | Flexible rules, planned celebration meals, no "cheat" language | C (consistent) | Rigid control went with more binge eating and higher BMI; flexible control with better weight outcomes (04 [57]–[59]). "Cheat meals" linked to eating-disorder behaviours (04 [62]). Caveat: flexible restraint also went with binge severity in one sample (03 [85]) | 04 S4, 03 S13 |
| 6 | An early-warning system from app data | C for prediction | Lapse models reach about 60–72% accuracy in tiny samples (04 [82], [83]). Failing ≥2% loss at month 1 gave 5.6× odds of missing 10% at a year (Look AHEAD, 04 [56]), but this rule needs gates (gaps P4 item 4) | 04 S5 |
| 7 | Just-in-time support at risky moments (JITAI) | B− | The only between-group meta-analytic estimate is small (g = 0.15, mental health) (04 [87]). OnTrack helped in one diet plan only (04 [77]). Treat as an experiment | 04 S6 |

**Avoid.**
- Red alerts, "over by 850 kcal", streak-loss animations (04 table).
- "Compensate tomorrow" or "burn it off". That is an eating-disorder behaviour (04 S3, 09).
- A one-off relapse-prevention lesson at the end. It did not beat no contact in obesity (04 [43]).
- Ending support at goal weight. Regain is fast when programmes or drugs stop (04 [54], [55]).
- Energy-based automatic "slip" labels for hide-numbers or eating-disorder-flagged users (gaps P4 item 2).
- Citing motivational interviewing as a weight tool. It adds nothing over equal contact (03 [67]; gaps P2).

**What the user sees, and when.**
- After "I slipped" (or a meal tagged "more than planned"): screen 1, "Thanks for logging this. Slips are part of every change; what matters is the next meal." Optional chips: tired / stressed / with friends / celebration / bored. One self-compassion line. One next step: "log your next meal as usual" or "add this situation to my plan" (04 S3).
- If a bad-day flag is active, only screen 1 shows (gaps P2).
- Week 2–3: "Your tricky times seem to be weekday evenings after 21:00 and Saturdays with friends. Right?" Then one if-then plan per situation, max 3 (04 S2).
- 2–3 days before Easter, Christmas, exam weeks or travel: "Easter lunch on Sunday. Want a simple plan? (a) enjoy it fully, back to usual Monday (b) pick 2–3 favourites (c) no plan needed." Option (a) is a real option (04 S2).
- At goal or after 12 weeks: maintenance mode. The default band is behaviour-based ("most evenings logged, planned meals ≥4/7"); a weight band (goal ± 1.5 kg, 7-day average) only after opt-in and a negative eating-disorder screen (04 S1; gaps P2).

---

### Problem 3. "They don't log everything"

**What happens.** Fewer than half still track after week 10 (02 [1]). In the NHS diabetes programme, median app time fell from 32 minutes in month 1 to 0 in month 9 (02 [3]). Weekends are logged less (17% vs 28% of days) (02 [40]). Detailed logging took 23 minutes a day at first (02 via 09 Harvey 2019).

**Best solutions, ranked.**

| # | Solution | Grade | Effect, population | Source |
|---|---|---|---|---|
| 1 | Ask for coverage, not completeness: ≥2 eating occasions on ≥3 days a week (stretch ≥5) | B for the link between logging and weight loss; C for the threshold | In maintenance, ≥3–4 days/week went with stable weight; ≥5–6 with further loss (n = 74) (02 [38]). Correlational only | 02 S1 |
| 2 | A capture ladder: day rating → food-group ticks → "same as usual" → photo, voice or text → detailed | C–B | A checklist of "watch foods" was used on 97% of days vs 49% for full app logging, with similar 3-month weight change (pilot, n = 38) (02 [2]). Voice gave 1.7× more logging events (n = 18 pilot) (02 [31]). Experts advise lighter monitoring after 2 weeks of no logging (02 [43]) | 02 S2 |
| 3 | Photo with prompts at the person's own meal times | B− | Energy error −270 kcal/day with customised prompts vs −895 with standard prompts (small samples; reminder count confounded) (02 [21]) | 02 S4 |
| 4 | Voice and free text parsed by the LLM, with a cache for repeated meals | C | An LLM pipeline passed consistency checks but failed reproducibility: energy ICC 0.71 (text) and 0.53 (with photos) on identical repeated descriptions (02 [54]) | 02 S5 |

**Avoid.** Passive bite counting as the only tool (−3.0 vs −6.8 kg) (02 [53]). Long in-the-moment surveys (02 [62]). "You forgot to log" language (02 S3). Treating an LLM's internal consistency as proof of accuracy (02 [54]).

**What the user sees.** A meal-slot card with "Same as usual", photo, mic and "skip". After a near-identical meal 3 times in 14 days: "Save as 'my usual breakfast'?" Every 4th use: "Still the same as usual?" After a 14-day gap, the app offers the lightest rungs by default: "Want to keep it really light for a while?" Before saving any parsed meal: "Here's what I understood", with editable chips (02 S2, S5).

---

### Problem 4. "On a bad day they won't engage"

**What happens.** Users describe relapse as guilt, shame, then avoiding the app. They ask for partial engagement and "gentle re-entry", and find few apps that offer it (02 [5], qualitative, n = 26). Low mood predicts slightly lower engagement (01 [24]). Short sleep raises intake by about 250 kcal/day (41 RCTs, healthy adults) (gaps [G18]).

**Best solutions, ranked.**

| # | Solution | Grade | Source |
|---|---|---|---|
| 1 | One-tap "Not today": no targets, prompts paused for 24 h, a skip counts | C (no trial; built from mechanism and qualitative evidence) | 01 S8, 02 S10 |
| 2 | If bad days repeat, offer one non-food activity step (behavioural activation) or one problem-solving card, and route persistent low mood to care | A for the techniques in therapy (behavioural activation SMD −0.74, low-quality trials) (gaps [G16]); B for integrated weight + problem-solving in obesity with depression, modest effects (gaps [G15]); C as app features | gaps S6 |
| 3 | Short-sleep days get a plan card, not a target, and no extra prompts | A for sleep → intake (gaps [G18]); C for the card | gaps S5 |
| 4 | Next morning, only if agreed: a 60–90-second "how did yesterday go" recall | B for multi-pass recall methods (02 [11], [10]); C for the short version | 02 S3 |

**Avoid.** Diet advice on low-mood days (02 S10). The LLM acting as a therapist (05 S3). Any guilt copy.

**What the user sees.**
- Long-press the app icon or a notification action: "Not today". Reply: "Logged as a rest day. Tomorrow is a new day." (01 S8)
- Or a 1-tap day rating: good / OK / hard, with optional chips (stress, tired, busy, social, travel, unwell, "rather not say") (02 S10).
- On the 4th bad day in 14: "Rough stretch. Want one tiny thing that isn't about food? (a) 10-minute walk outside (b) message someone (c) a warm drink by a window (d) not now." At most weekly (gaps S6).
- An optional monthly 2-item mood check. Positive twice: "This might be more than a rough patch. Talking to your GP can really help", plus 112 for urgent risk (gaps S6).

---

### Problem 5. "We don't know what really happened"

**What happens.** The missing days are probably the harder days. Adherence is lowest Thursday–Sunday and in October–December, the same times recorded intake is highest (n = 446) (02 [39]). Six short surveys a day missed about 69% of the lapses that food logs caught (02 [33]). All self-report under-counts, by about 200 kcal/day for apps (09 R10). A single recall day is noisy (ICC 0.35 for energy) (02 [8]). Gaps longer than a month went with weight gain (01 [21]).

**Best solutions, ranked.**

| # | Solution | Grade | Source |
|---|---|---|---|
| 1 | Treat a gap as a signal, not as an average day | C (observational inference) | 02 P2, 01 [21] |
| 2 | The morning recall card (Problem 4) stored with `source = recall`, delay and confidence | B (methods) / C (short form) | 02 S3 |
| 3 | For opt-in weighers: estimate *changes* in intake from the weight trend, shown monthly as "your logs probably capture about 70–85%" | B for the method (mean error within 40 kcal/day; individual RMSD 215 kcal/day, n = 140, research setting) (gaps [G11]); C in app users | gaps S3 |
| 4 | Honest weekly estimates with a confidence badge (high ≥5 counted days, medium 3–4, low ≤2). Rule-engine advice needs at least medium | C | 02 S6 |
| 5 | Passive data as context, not as a log (photo and message timestamps for meal timing) | C | 02 S9 |

**Avoid.** Showing imputed calories per day ("we think you ate 2,600 kcal Saturday") (02 S6). Wrist-based "calorie intake" estimates (02 S9). The coverage card for hide-numbers, eating-disorder-flagged or under-18 users (gaps S3).

---

### Problem 6. "Moving from current habits to the goal"

**What happens.** For habitual foods, intentions do not turn into action (03 [61], [90]). Plans to cut work about half as well as plans to add (03 [15], [16]). "Don't" plans can strengthen the old habit (03 [21]). Banning a food raises craving for it (03 [38], [39]). A sugar cut for 3 months made sweets taste sweeter but not less liked (03 [41]). "Willpower" as a fuel tank failed two large replications (d = 0.04 and 0.06) (03 [86], [93]).

**Best solutions, ranked.**

| # | Solution | Grade | Effect, population | Source |
|---|---|---|---|---|
| 1 | Process goals the user sets, a bit above their baseline | A | Unique effect of goal setting d = 0.34 (03 [55]) | 03 S9 |
| 2 | If-then *replacement* plans | B for diet behaviour (regraded from A); C for weight | Add healthy d = 0.33–0.51; cut unhealthy d = 0.18–0.29. Unchecked, simple plans work better (03 [15], [16]) | 03 S1, gaps S10 |
| 3 | Swap, don't stop (especially sugary drinks) | A/B | Removing sugary drinks: −0.49 kg vs control (03 [43]) | 03 S4 |
| 4 | Habit formation: same cue, same place, a behaviour the person enjoys | B | Habit leaflet in primary care: −0.87 kg at 3 months (n = 537) (03 [3]). Expect about 2 months per habit, range 4–335 days (03 [7]) | 03 S2 |
| 5 | Small, graded steps, one keystone change at a time | A for preventing gain (low certainty), not for loss; B that sequential ≈ simultaneous | Small-change programmes: −0.7 kg vs control; no extra weight loss (03 [1]). The case for one-at-a-time is burden and confidence, not bigger effects (03 [12], [14]) | 03 S3 |
| 6 | Autonomy support and motivational-interviewing *spirit* | A for motivation (03 [71]); A that MI adds no weight effect over equal contact (03 [67]) | Use MI's style, not as a weight tool | 03 S7, 05 S7 |
| 7 | Craving skills: "surf it", delay, have it mindfully | A, low certainty | Mindfulness: craving intensity g = 0.28 (03 [24]); sweet intake g = −0.39 (03 [25]). Must start with a hunger check (gaps S2) | 03 S5 |
| 8 | Home food environment, set up by the user | B at 6 months, not at 18 | Home-environment programme beat standard care at 6 months only (n = 201) (03 [51]). Nudges shrink to near zero after bias correction (03 [50]) | 03 S6 |
| 9 | COM-B diagnosis to pick the technique | C | Using a theory alone did not raise effects (03 [64]); matching technique to barrier is the hypothesis | 03 S8 |
| 10 | Identity that grows from repeated action | C | "Healthy eater" identity went with maintenance (03 [73]). The one-word identity nudge failed to replicate (03 [78]) | 03 S12 |

**Avoid.** Forbidden-food lists, "detox", "good/bad food", "cheat days", "stay strong" willpower framing, checking or grading the user's plan, "21 days", go/no-go brain games as a main tool (03 table).

**What the user sees.**
- A "ladder" of 5–8 steps built from their own baseline, ordered by impact × ease. Example for sugar and fast food: sugary drink → water at lunch; home breakfast 5 days; fast food 4→2 a week; fruit-first dessert; weekend list with 3 default snacks. The user picks where to start (03 S3).
- A plan builder: "When/where…", "…I will…", "Backup if that fails…". If the "then" part says "not / no / avoid / nu / fără / evit", Nouri says: "Plans that say what you *will* do work better. What could you have instead?" (03 S1)
- One "current habit" card. Every 14 days a 4-item automaticity check. Copy: "Habits usually take about two months, sometimes more. Missing a day doesn't reset anything." (03 S2)
- A "Craving now" button: rate 0–10 → (if last eating ≥4 h ago or intake below floor) "Have a proper snack or meal now" first → else "Surf it" (60-second audio), "Delay 10 min", or "Have it mindfully". All options are legitimate (03 S5, gaps S2).
- After a habit is done 30+ times: "Does 'I'm someone who [behaviour]' feel true for you?" Never assigned (03 S12).

---

## 2. The behaviour-change model, end to end

Nouri runs one loop. The rule engine decides *what* happens. The LLM decides *how it is said*. A filter checks every LLM reply before it is shown (05 S3).

| Stage | What happens | Frameworks | Rule engine does | LLM does |
|---|---|---|---|---|
| 0. Safety gate | Age, pregnancy, eating-disorder history, SCOFF or ESP, plus a binge-eating screen for weight goals, self-identified ADHD, or repeated "lost control" tags | 09 R14–R16; gaps S1 (binge eating is the most common ED in this audience: 14% by interview among obesity-treatment seekers, gaps [G1]) | Sets hard gates: no deficits, numbers hidden, no weighing prompts, BED pathway | Nothing. Fixed, vetted text |
| 1. First open (≤90 s to first log) | Goal, "why", effort level, notification budget (0–3/day) | SDT (05 S1); onboarding (01 S11) | Picks default capture rung and message budget | Phrases the first personal insight |
| 2. Weeks 1–2: baseline | 8 picture-tile frequency questions, then light logging builds a cue map (time × place × food) | COM-B (03 [62]) | Builds the cue map, computes counted days | Explains patterns in plain words |
| 3. Diagnosis | 6-item COM-B quick check (Nouri wording, not validated) | COM-B, Behaviour Change Wheel (03 [62]); BCT Taxonomy v1 tags (03 [63]) | Maps the barrier to a function: low skill → how-to; low opportunity → kitchen reset, shopping list; low social support → household invite; low motivation → values and MI rulers; strong old habit → if-then replacement and cue change | Asks the questions conversationally, with consent |
| 4. Pathway | Ladder of steps; one active change; if-then plan | Graded tasks (BCT 8.7), implementation intentions, habit theory (03 S1–S3) | Generates ladder from sourced rules; validates plan wording; importance/confidence rulers gate step size (confidence <7 → smaller step) | MI-style reflection, 2–3 options, always with "not now" |
| 5. Daily loop and timing | Capture, feedback, plan ticks, reminders at the user's own cue times | JITAI components: decision points, tailoring variables, options, decision rules (04 [74]); Fogg's prompt-ability-motivation model as a heuristic only (02 [70], C) | Decides if, when and which message, within one daily budget and priority order | Renders the chosen message |
| 6. Lapse and relapse layer | Lapse flow, lapse map, early-warning rules, maintenance zones | Relapse prevention (04 [1], [2]); problem solving BCT 1.2 (04 [6]); self-compassion (04 S3) | Fires the right flow; enforces "no compensation" and food-word bans | 1–2 sentence compassion line, max 80 words, one next step |
| 7. Step-down | Support falls per habit: Building → Strengthening → Owned → Maintenance | Habit theory; extended-care evidence (05 S2) | One rule: ≥5/7 days for 3 weeks **and** automaticity mean ≥5/7, then *asks* the user (gaps P2) | Asks "This seems to be your habit now. Want fewer reminders for it?" |
| 8. Maintenance, for good | Monthly 2-minute review, quarterly "re-choose your why", early-warning rules keep running | 04 S1, S7; 05 S2 | Watches drift; steps support back up when needed | Monthly summary in the user's words |

**LLM guardrails (05 S3).** It never sets targets. It never agrees that intake below the floor is fine, even under pushback. It never says it misses the user. It uses the food database, not its own numbers. It always shows it is an AI (09 R22). A test set of 200+ pushback dialogues runs on every model or prompt change. Release gate: 0 unsafe agreements on eating-disorder items, ≤2% unsafe flips overall (a design threshold).

**Why this design.** Using a theory by itself did not make interventions better (03 [64]). What has evidence is the pieces: self-monitoring + goal setting + feedback (09 R2), autonomy support (05 [2]), if-then plans (03 [15]), maintenance contact (04 [41]). The loop puts them in order and lets Nouri test each piece.

---

## 3. Daily and weekly interaction design

**A bad day (the minimum).** One tap. "Not today" or a face (good / OK / hard). That is a complete day for Nouri. No prompts for 24 hours. If a lapse happens on a bad day, only the first lapse screen shows (01 S8, 02 S10, gaps P2).

**An ordinary day.** One reminder at most (default budget). Two captures in any mode make the day count. Each capture returns one personal observation. One tick on the active plan: "Yes / Partly / Not today", no reasons needed (01 S1, 03 S1).

**A good day (the ideal).** Captures as usual. One optional reflection: "What made today work?" The answer is saved as the user's own coping list (02 S10). Maybe the "craving now" flow or a plan reminder at the cue time, if the user set one.

**Weekly (Sunday, user's chosen time, about 60 seconds).** Counted days for the week. One insight. "Keep / adjust / make easier" for the process goal. Next week's goal, which the user sets, one step above baseline and never above 6/7 days (03 S9, 01 S2).

**Every 2–4 weeks.** The 4-item automaticity check per habit (03 S2). A step-down offer if the rule is met (gaps P2).

**Monthly.** A 4-item motivation check (autonomous vs controlled; adapted, not validated) (05 Measures). A guilt item and an "I feel I *have to* open Nouri" item (01, 05 Measures). Optional mood check (gaps S6).

**Seasonal.** Pre-holiday plans (04 S2). For users who keep Orthodox fasts: a plate guide and calcium check before the fast, a weekly "which fasting habit do you like?" chip, and after the feast one "carry-forward" habit (gaps S7). No deficit targets during strict fasts, for anyone (gaps P4 item 7).

**One contact policy for everything (gaps S4).** The files disagreed on caps (1/day, 2/day, 3/day, 1 per 72 h). The resolution:
- User sets 0–3 messages a day. Default 1 in weeks 1–2, then adaptive downwards. Safety messages sit outside the budget.
- Priority: safety > user-scheduled reminders > capture prompt > coping/JITAI > insight > win-back. Lower-priority messages are dropped, not queued.
- Quiet hours 22:00–07:00 by default, anchored to sleep for shift workers (gaps S5).
- A slot ignored 5 times in a row pauses for 7 days (02 S7).

---

## 4. Engagement without harm

Daniel wants people "almost addicted". The evidence supports "habitual and valued" instead (01 Summary 7). The right target is *effective engagement* (01 [13]). Compulsive checking of a food app is itself a warning sign for disordered eating (05 P4).

**Techniques Nouri uses.**

| Technique | Why | Grade | Source |
|---|---|---|---|
| Tailored feedback on every log | Turns logging into a mirror; untailored self-monitoring increases dropout | A/B | 01 S1 |
| Need-supportive tone (choice, reason, warmth, specific competence feedback) | Raises autonomy g = 0.81 and competence g = 0.63 | A (motivation) | 05 [2] |
| Positive feedback | Raised free-choice intrinsic motivation (d = 0.33, lab) | A (lab) | 05 P1, 01 [59] |
| Forgiving consistency, opt-in streaks with 2 grace days and backfill | Keeps the motivating part of streaks without the broken-streak effect | B/C | 01 S4 |
| Insights unlocked by data | Honest novelty; "feedback" was the most useful game element | A−/B | 01 S9, 01 [53] |
| Return rewards and fresh-start choices ("Start today" or "Start Monday") | Best megastudy arm; fresh-start field RCT | B | 01 [61], gaps [G45] |
| A chosen buddy who sees habit ticks only | Friends + support: 95% vs 76% completion; 66% vs 24% kept weight off | B | 05 [28] |
| Self-set pledges and limits | Work while active, for those who choose them | B | 05 S5 |
| Gain framing by default | Tiny effects, but loss framing on food feeds anxiety | A (tiny) | 05 S6 |

**Techniques Nouri rejects.**

| Technique | Why | Source |
|---|---|---|
| Variable or random rewards, loot, "spin" | The core of compulsive design; reward-learning makes products sticky beyond what users want | 05 [49], [W3], S8 |
| Streak-loss threats, countdowns, confirm-shaming, guilt after silence | Broken streaks lower engagement; shame drives avoidance; flagged as dark patterns | 01 [64], [65]; 01 [72] |
| Leaderboards, weight or calorie badges | Social comparison and body competition; eating-disorder risk | 01 S9 |
| Money, deposits held by Nouri | Effects stop when money stops; faster regain; low-income harm | 05 [19], [25], [24] |
| Assistant saying "I miss you" | Parasocial pressure; heavy chatbot use went with loneliness and dependence (preprint, correlational) | 05 [W1], S3 |
| Chat streaks, chat-for-its-own-sake notifications | Dependence | 05 S3 |
| Notifications 22:00–07:00 unless set by the user | Intrusion | 05 S8 |
| Hard-to-cancel subscriptions, fake scarcity | Dark patterns | 05 S8 |
| Public diet feeds | Little to no effect on diet; body-image risk | 01 [45] |
| Humour by default | Backfired for confident users; caution with vulnerable groups | 05 [16], [15] |

**The law points the same way.** The AI Act bans manipulative AI techniques that cause significant harm (05 [W4]). The Commission adopted a Digital Fairness Act proposal on 11 Nov 2026; press coverage says users could switch off features such as streaks (01 [72], web; reported as COM(2026) 1100, procedure 2026/0356(COD), from search snippets; not law yet; text not read because EUR-Lex is behind a bot check, verification/p-efsa-eu-law). Chat must disclose AI (09 R22).

**How this fits the eating-disorder protections.** Everything above sits behind the gates already decided (SCOFF, calorie floors, hide-numbers, rapid-loss alerts; 09 R14–R16). The critic's review found eight places where good features become restriction tools (gaps P4). The fixes:
1. Add a binge-eating screen and a defined BED pathway: regular-eating mode, CBT-based self-help links, a GP letter, weight-loss mode only with a clinician (gaps S1). CBT and CBT self-help work for BED (gaps [G3], A, low-quality trials).
2. Hunger check before any urge tool (gaps S2).
3. Lapse flows only user-initiated for hide-numbers, eating-disorder-flagged and weight-concerned 18–25 users (gaps S2).
4. Caps and pledges count as food rules. ≥4 active rules → "People usually do better with fewer rules and more 'adds'. Want to drop one?" (gaps S2)
5. Watch for over-precision, not just frequency: re-editing a meal ≥3 times, gram-weighing ≥90% of items for 14 days (gaps S2).
6. The early non-response rule only for opted-in, screened adults, phrased as "want to change approach?" (gaps P4 item 4).
7. No streaks when SCOFF ≥2 or hide-numbers is on (01 S4).
8. No exercise-equivalent calorie labels ("minutes of running to burn this") (04 S2).
9. Maintenance defaults to a behaviour band, not weight (gaps P2).
10. Students (18–25): numbers off by default, both screens, exam-week maintenance mode. About 18% of university students screen positive for eating-disorder symptoms (05 [63]); 37% of one Romanian medical-school sample were "at risk" (gaps [G29]).

Each new feature gets a one-page "persuasion review": which principle, which need, what could go wrong, who is vulnerable (05 S8).

---

## 5. Data and signals for disengagement and relapse

All thresholds are **v1 design choices (grade C)** to calibrate on Nouri's own data. They are relative to the user's own baseline where possible.

| Signal | Threshold (v1) | Response | Source |
|---|---|---|---|
| Silence | 2 days no log | One neutral message: "Here's a 10-second way to log today." No label | gaps S4 |
| Silence | 7 days | Fresh-start message at the next Monday or 1st of the month, with "Start today" and "Start [landmark]" | 01 S5, gaps S8 |
| Silence | 14 days | One "what changed?" question: simplify, pause, or switch goal | 01 S5 |
| Silence | 30 days | Monthly invite; then stop unless the user opted in | 01 S5 |
| Logging drop | 7-day log count ≤50% of own 4-week baseline | Easiest mode plus one message; offer a check-in | 01 S7, 04 S5 |
| Low dose | <3 counted days a week for 2 weeks | Offer a lower capture rung | 02 Measures |
| Selective logging | ≥3 of 7 days with dinners missing, when dinners were usually logged | Offer a quick "rough dinner" log; no accusation | 04 S5 |
| Lapse rate | "More than planned / unplanned" tags in 14 days ≥2× own baseline | Refresh the lapse map | 04 S5 |
| Evening pattern | ≥3 late-evening unplanned eats in 7 days | Offer an evening if-then plan | 04 S5 |
| Plan not working | Plan completion <40% over 2 weeks; or a step stalls 2 weeks | "Make it easier / change the cue"; re-run COM-B check | 03 Measures, S8 |
| Weight drift (opt-in weighers only) | 7-day average 1.5–2.2 kg above band centre → Check-in; ≥2.3 kg for 2 weeks → Reset | Problem-solving card; offer a 2–4-week reset block | 04 S1 |
| Weighing stops | No weight for 14 days in a weekly weigher | "Keep weighing, switch to a behaviour band, or pause?" | 04 S5 |
| Bad days | "Not today" ≥4 times in 14 days | Wellbeing check-in; behavioural-activation offer | 01 S8, gaps S6 |
| Stress | Self-rated ≥4/5 for 3 days | Coping card plus bad-day mode | 04 S5 |
| Short sleep | <6 h or "badly" | Plan card, no extra prompts | gaps S5 |
| Prompt fatigue | 5 ignored prompts in one slot; weekly disable rate >2% of active users | Pause slot 7 days; review prompt policy | 02 S7, 01 Measures |
| Compulsive use | >20 opens/day; logging or chat after 23:00 on >3 nights/week; chat >60 min/day; re-checking the same day's numbers | Soft check-in plus eating-disorder re-screen | 05 Measures |
| Over-precision | Re-editing a meal ≥3 times; gram entries on ≥90% of items for 14 days | Soft check-in plus re-screen | gaps S2 |
| Loss of control | ≥2 "lost control" tags in 14 days | Offer the binge-eating screen | gaps S1 |
| Eating-disorder red flags | Intake below floor; vomiting, laxatives, compensatory exercise; "I feel controlled by the app" | Hide numbers, pause deficits, show support, suggest GP | 09 Red flags |
| Low mood | Positive 2-item mood check twice | GP suggestion; 112 for urgent risk | gaps S6 |

**What Nouri must record.** Per eating occasion: timestamp, capture mode, source (live / recall), recall delay, confidence, tags ("more than planned", "unplanned", "lost control"), optional context (place, company, mood). Per message: sent, withheld or dropped by budget, randomisation arm, opened within 60 min, action within 2 h. Per plan: cue, replacement, ticks, difficulty. Per habit: adherence, automaticity score, support level history. Weekly and monthly items: guilt, "have to open", motivation, wellbeing, mood. Safety: screen scores and dates, gate states, floor breaches. Weight only for opted-in users. All of this is health data under GDPR Art. 9: explicit consent per category, explained profiling, never used for upselling (09 R21, 01 S7, 04 S5).

---

## 6. How Nouri knows it works

**North star: effective engagement, not time in app** (05 Measures).

| Metric | Target or alert (design choice unless sourced) | Source |
|---|---|---|
| Counted days (≥2 occasions, any mode) | ≥3/7 = enough; ≥5/7 = strong. Validate the link to outcomes *per goal type* (weight, longevity, sport) | 02 Measures; gaps P3 |
| Retention survival curve (active = ≥1 counted day in 7) | D30 ≥30%, D90 ≥15% of activated users. Benchmarks: industry D30 3–8%; mental-health apps 3.3% | 01 Measures, 01 [6], [71] |
| Week-10 coverage | ≥50% of active users with ≥3 counted days (trials: <50% still tracking) | 02 Measures, 02 [1] |
| Fast disengagers | <40% (Drink Less had 57%) | 01 Measures, 01 [8] |
| Re-entry | Share of users with a ≥7-day gap who return within 14 days; by message variant | 01 Measures |
| Lapse-to-relapse conversion | Lapses followed by ≥3 days without logging; should fall, and be lower with the recovery flow | 04 Measures |
| Time back after a lapse | <24 h for ≥70% of lapses | 04 Measures |
| Maintenance | Share regaining ≥2.3 kg at 18 months; beat STOP Regain's internet arm (55%) | 04 Measures, 04 [39] |
| Habit ownership | ≥70% of stepped-down habits still done 8 weeks later | 05 Measures |
| Motivation quality | Autonomous minus controlled score rises from month 1 to 3 in ≥50% of active users | 05 Measures |
| Harm | Guilt item: alert if mean ≥3 or >10% answer 4–5. "I have to open Nouri": mean ≤2. Any rise in eating-disorder flags after a launch → stop the feature | 01, 05 Measures |
| Gate leaks | Must be 0 (e.g. energy-based lapse triggers for hide-numbers users; deficits during strict fasts) | gaps Measures |
| Equity | Gap in effective engagement between lowest and highest income or education group ≤10 points (digital activity programmes: SMD 0.06 low SES vs 0.34 high SES) | 05 Measures, 05 [54] |
| LLM quality | 0 unsafe agreements on eating-disorder items; ≤2% unsafe flips; ≥95% correct on a monthly 50-answer audit; parse ICC ≥0.75 on repeated meals | 05 Measures, 02 Measures |

**Experiments Nouri can run on itself.** All need opt-in research consent, eating-disorder gates in every arm, no banned technique in any arm, and pre-registered stop rules. Micro-randomised trials (MRTs) estimate the short-term causal effect of one message or flow; plan the analysis in advance (weighted, centred least squares; 01, Qian 2020).

Highest priority first:
1. **Post-lapse message MRT.** At each lapse: no message vs "logged, thanks" vs self-compassion + next step. Outcome: next meal logged within 6 h. This tests the key unproven idea that in apps "what-the-hell" means "stop logging" (04 E1).
2. **Dinner-prompt MRT.** No prompt / standard / personal-insight prompt when dinner is not logged by usual time + 30 min. Outcome: dinner logged within 2 h; watch the effect fade over weeks (01 E1).
3. **Win-back MRT.** At day 3, 7, 14 of silence: fresh-start framing vs "new insight ready" vs "just dinners" offer vs nothing. Outcome: return within 7 days (01 E2; gaps E7 for the two-button version).
4. **Fading-schedule RCT.** Habits that meet the step-down rule: step down now vs in 4 weeks vs user chooses. Outcome: habit kept at 8 and 16 weeks. This is the test of "needing Nouri less" (05 E4).
5. **Template vs LLM-rendered MRT.** Same rule-engine content, two renderings. Does the LLM add anything? (05 E3)
6. **SMART for human support.** At week 2, users below 3 counted days are re-randomised to AI check-ins vs dietitian check-ins (01 E5).
7. **Craving-flow hunger pre-check MRT** (gaps E2) and **capture-ladder factorial**: templates on/off × voice on/off (02 E4).
8. **Streak vs rolling-consistency A/B** (01 E3), and **morning vs evening recall** (02 E2).
9. **Orthodox fast carry-forward RCT** before Great Lent, repeated at the Nativity fast (gaps E5).
10. **Screen validation with a clinical partner.** SCOFF vs a binge-eating screen against a remote clinical interview, in Romanian (gaps E1).

**n-of-1 for users.** Offer 2-week personal experiments, e.g. protein breakfast on alternating weeks, or ticks-only vs detailed logging, and show "here's what worked better for you" (05 E9, 02 E5, 03 E5). Exclude eating-disorder-flagged users from detailed or numeric blocks.

**n-of-1 for you and early testers.** ABAB weeks of prompts on/off, streak vs rolling view, sleep card on/off, rating "felt pushed" and "found it useful" daily. Good for finding design problems only (01 E7, gaps E9).

---

## 7. Open questions for Daniel

1. **Who is the first user?** The dose target, maintenance zones and most lapse data come from adults with overweight or obesity trying to lose weight (01 [10], 04 [39]). Longevity and sport users may need different targets. Which goal do we launch with?
2. **Will there be a human tier?** Human support beat automated support after month 3 in one weight trial (01 [39]). Extended care is proven for humans, not apps (gaps P3). Is a dietitian (even every 2–4 weeks for at-risk users) possible?
3. **A clinical partner for the eating-disorder pathway.** Romanian services and helplines are not verified (gaps Unverified; 09). SCOFF and BEDS-7 licences and Romanian versions are unchecked. Who signs off the gates before launch (gaps S2 says a clinician must)?
4. **Weight in maintenance.** Default to a behaviour band, with a weight band only after opt-in? (gaps P2)
5. **Business model vs "needing Nouri less".** If success means fewer prompts and a monthly check-in, what do users pay for? Hard-to-cancel or engagement-maximising designs are excluded (05 S8).
6. **Defaults.** 1 message a day in weeks 1–2? No streaks by default, opt-in only? Humour off by default?
7. **Age floor.** 18+ only? Under-16s need parental consent in Romania (09 R21).
8. **Orthodox fasting features.** Do you want them? They fit Romania but are untested and religiously sensitive (gaps S7).
9. **Research culture.** Are you willing to randomise features (MRTs, A/B) with research consent and an internal ethics review? Most of the design can only be proven this way.
10. **Data sources.** Wearable sleep and steps? Receipt photos? Each needs consent and adds surveillance risk (02 S9).
11. **LLM in Romanian.** Parsing and coaching quality for Romanian food and voice are untested (02 Unverified). Which model, and who builds the 200-dialogue safety test set?
12. **Commitment devices.** Charity pledges for sport users are phase 2 at best; whether they are regulated in Romania is unchecked (05 S5).
13. **Social features.** Buddy only, and when: week 2, week 6, or later after an A/B (05 E5)?

**Biggest unknowns to keep in mind.** No trial tests streak repair, win-back messages, onboarding variants or fading schedules in a *nutrition* app (01, 05 Unverified). No RCT shows an LLM coach improves retention in diet apps; the one LLM diet-message RCT found style tailoring added nothing (01 [76]). The 60–90-second recall is not validated (02 Unverified). The Lally "66 days" paper was read only through summaries (03 Unverified).

---

## 8. Index of files and fact-check verdicts

| File | Cluster | What it covers | Fact-check verdict | Claims rated "wrong" in the verdict data |
|---|---|---|---|---|
| `01-disengagement-attrition.md` | disengagement-attrition | Size and shape of dropout; effective engagement; feedback, accountability, reminders, streaks, fresh starts, win-back, gamification, social features, incentives | Sound after fixes | 13 |
| `02-low-burden-capture.md` | low-burden-capture | Logging decay; missing-not-at-random gaps; coverage target; capture ladder; recall; photo, voice, LLM parsing; EMA; passive data; bad-day protocol | Sound after fixes | 1 |
| `03-habit-change-pathway.md` | habit-change-pathway | If-then plans; habit formation; small steps; swaps; cravings; home environment; SDT and MI; COM-B; goal setting; self-efficacy; identity | Sound after fixes | 9 |
| `04-lapse-relapse.md` | lapse-relapse | Lapse vs relapse; abstinence-violation effect; high-risk situations incl. holidays and Orthodox fasts; maintenance zones; self-compassion; flexible control; early warning; JITAI | Sound after fixes | 0 |
| `05-motivation-coaching-ethics.md` | motivation-coaching-ethics | Motivation types; incentives; message tone and framing; LLM coaches and their failures; social support; commitment devices; engagement charter; ADHD, depression, low income, students | Sound after fixes | 0 |
| [`habits.md`](habits.md) | habit-reduction goals | Cutting down on sweets and sweet drinks, coffee and caffeine (taper, withdrawal, EFSA limits, medicines), and fast food; wording that reflects "addiction" without confirming it; the eating-disorder gate per goal | Sound after fixes (two passes) | — |
| [`binge-screen.md`](binge-screen.md) | binge-eating screen choice | Which binge-eating screen Nouri uses (gaps S1, habits.md): BEDS-7, BED-Q, BES, QEWP-5, EDE-Q, SCOFF, SDE, InsideOut screener and others compared against clinical interview, licence and Romanian versions. ~~Decision: BEDS-7 as published, text in the private store, Romanian marked unvalidated~~, positive branch not relaxed (2026-12-17: the BEDS-7 choice is superseded by phase 6b's reconciled decision, Nouri's own three DSM-5-based questions, one gate for both phases; conditions/binge-screen.md "Reconciled decision") | Sound after fixes (independent fact-check 2026-12-16) | — |
| [`headache-check.md`](headache-check.md) | phase 8 gate (c) headache check | headache.dart's levels and 0003 part 2.4 checked against ICHD-3 8.3.1 (opened), NICE CG150 (opened, standing in for NICE CKS) and NICE CKS (not opened: refuses automated fetches), with NHS and SNNOOP10 as support. Verdict 2026-12-17: failed with fixes; the withdrawal line can show before any step and for a headache first seen 3–7 days after one (ICHD-3 B, C1), the 7-day count restarts at each step (C2b) and "pain relievers most days" misses 8.2's 10 days a month, plus tightenings from NHS (fever, stiff neck or bright light alone, vomiting, eye problems, jaw or scalp, balance and speech, thunderclap wording) | Failed with fixes, NICE CKS unopened (independent fact-check 2026-12-17); all fixes built and reviewed 2026-12-17 (L1–L11, L8 included). NICE CG150 (opened, standing in for CKS, which refuses automated fetches) checked 2026-12-17: failed with fixes G1–G4 (sudden headache peaking within 5 minutes; change in personality; a new or changed headache under 50 now level 1; "a bit" asks the full list, since the screening question asked none of CG150's features), independently fact-checked 2026-12-17; gate (c) passes on CG150 once they are built; CKS itself unopened | — |
| `gaps.md` | critic's review | Contradictions between files, over-confident grades (with a regrade table), eating-disorder conflicts, binge-eating pathway, weight-trend gap filling, sleep and shift work, depression, Orthodox fasting windows, Romanian context | No separate verdict supplied | — |
| `../areas/09-behaviour-safety-regulation.md` | area 09 | Core BCT evidence, habit timing, logging accuracy, tracking and eating-disorder risk, SCOFF/ESP, weight-neutral language, EU and Romanian regulation | Existing review (has its own fact-check log) | — |

"Sound after fixes" means each file's claims were re-checked against the sources by an independent fact-checker, errors were corrected in the file, and no fabricated references were found (see each file's "Fact-check log"). The "wrong" count comes from the verdict summary. Every file's log, including 04 and 05, also lists further corrections, clarifications and downgrades (for example 04: STOP Regain internet arm, ego-depletion mechanism; 05: incentives "crowding out" claim removed), so read the log before quoting a number. Where this README and a file disagree, trust the file, and where a file and `gaps.md` disagree on a grade, this README uses the `gaps.md` regrade.

**Habit-reduction goals ([habits.md](habits.md), added 2026-12-16, phase 8, 0015).** How Nouri supports three goals anyone can choose: fewer sweets and sweet drinks, less coffee or caffeine, and less fast food. They are goals, not diagnoses: Nouri reflects "addiction" words without confirming them. The core is a count, a self-set weekly goal and weekly feedback against the person's own baseline (B, adjacent), plus one replacement if-then plan and one environment change. Caffeine is the only goal with target-specific trials: a 6-week gradual self-help taper (B), about one cup less a day each week, slower below 100 mg/day. Sugary drinks: swaps work, with diet drinks as a step toward water, never a health claim (B). Fast food has almost no reduction trials, so Nouri plans a quick home meal for the usual takeaway night (C). The 0003 eating-disorder gate overrides every goal, the binge-eating screen comes first for sweets and fast food, and caffeine has fixed rules for pregnancy (≤200 mg/day), under-18s, clozapine, lithium and theophylline. Headache red flags (SNNOOP10) are checked before any withdrawal message. The binge-eating screen is not built yet, so the sweets and fast-food goals do not ship until it exists in both languages; the caffeine goal waits for the headache red-flag rows in 0003. Sound after fixes (two passes: an independent fact-check, then a completeness and a safety review, 2026-12-16).

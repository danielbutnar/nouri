# People stop using the app (attrition, the "law of attrition")

Scope: why people quit health and nutrition apps, what the curve looks like, which kinds of engagement actually matter for outcomes, and which design levers (onboarding, prompts, human support, tailoring, social features, gamification, streaks, fresh starts, win-back) change retention. It also covers what backfires.

This file builds on `research/areas/09-behaviour-safety-regulation.md` (area 09), which already covers: BCT effectiveness (self-monitoring, goal setting and feedback as the core [09: Samdal 2017]), "log often, lose more" [09: Harvey 2019], habit formation time (Lally: median 66 days; missing one day did not matter [09: Lally 2010, Singh 2024]), app effect sizes (Cochrane 2024), and eating-disorder (ED) safety. None of that is repeated here; it is cited as "area 09" where needed.

Sources were retrieved in December 2026 through PubMed (abstracts, PMIDs, DOIs) and web search. Web pages could not be opened directly from this machine: academic.oup.com and businessofapps.com did not resolve. Claims that rest only on web-search snippets are marked **[web]** and repeated in "Unverified". Numbers in [brackets] point to the References list.

**Evidence grades.** A = meta-analyses of RCTs. B = RCTs, micro-randomised trials (MRTs) or strong, consistent studies. C = observational, mechanistic, expert opinion or industry data. Each grade also says which **domain** the evidence comes from, because much of the best engagement evidence comes from physical activity, mental health or alcohol apps, not nutrition apps.

---

## Summary for Nouri (one screen)

1. **Attrition is the default, not a failure.** About 40% of people drop out of app trials for chronic disease [2] and digital diet interventions [4], even with trial support. In the real world, median 30-day retention of popular mental-health apps was 3.3% [6], and health/fitness industry benchmarks are about 3–8% at day 30 [web, 71]. Half of Drink Less users had stopped within 22 days [8]. Fewer than half of diet trackers in two weight-loss RCTs were still tracking after week 10 [10].
2. **Aim for effective engagement, not maximum engagement** [13]. For diet, the best marker so far is "number of days with at least 2 eating occasions logged" (explained 27% of weight-loss variance at 6 months) [10]. Nouri should define a *minimum effective dose* and design to protect it, not to maximise screen time.
3. **What reliably helps retention:** feedback that is tailored to the person and updated over time [49, 50, 30]; some human contact or accountability [3, 5, 39, 41]; reminders, but adaptive ones whose frequency falls or is set by the user [30, 5, 25]; early, consistent logging habits in weeks 1–4 [12, 10]; and re-engagement that is fast (before 2–4 weeks of silence) and shame-free [21, 23, 61].
4. **Gamification gives small effects that shrink.** Against non-gamified apps it adds about −0.7 kg and +489 steps/day [52]. Physical activity effects are g = 0.42 overall (g = 0.23 vs active non-gamified controls) and g = 0.15 at follow-up about 14 weeks after the end [51] (the authors read this as persistence rather than pure novelty; either way it is small). In mental-health app trials, gamification was linked to *higher* attrition [5]. Use game elements only as thin "feedback" layers, never as the engine.
5. **Streaks cut both ways.** An intact streak motivates. A highlighted broken streak lowers later engagement relative to an intact one, more so when people blame themselves; letting people "repair" the streak weakens (attenuates) this effect [web, 64] (consumer-behaviour experiments, not health apps). Nouri should use *forgiving* consistency metrics (for example, "5 of the last 7 days") and repair mechanics, never loss-of-streak alarms.
6. **Fresh starts are real and usable.** Goal-directed behaviour rises after temporal landmarks: Mondays, new months, birthdays, semester starts [62, 63]. In a 61,293-person gym megastudy, the best of 54 interventions was a micro-reward for *returning after a missed workout* [61]. Win-back flows should name a fresh start, make the first step tiny, and avoid any "you failed" framing.
7. **Ethics guardrail.** The European Commission adopted its Digital Fairness Act proposal on 11 November 2026; press coverage says it would let users switch off addictive features such as streaks and autoplay, and the Commission's own examples of addictive features include push notifications [web, 72]. It is a proposal, not yet law, and the final text was not read here. Nouri's "almost addicted" goal should be read as "habitual and valued", with opt-in streaks, user-controlled notification budgets, and no loss-framing pressure. These rules matter even more for users with ED risk (see area 09).

---

## The problems, precisely

### 1. How big is attrition, and what does the curve look like?

| Setting | Finding | Source |
|---|---|---|
| eHealth trials in general | "Law of attrition": a large share of users stop before the end. This is a natural feature of self-help eHealth, so usage should be analysed like survival data (Kaplan-Meier, hazards) | Eysenbach 2005 [1] |
| App-based interventions for chronic disease (17 studies; meta-analysis) | Pooled dropout 43% (95% CI 29–57); observational 49%, RCTs 40%; I² > 99% | Meyerowitz-Katz 2020 [2] |
| Digital *dietary* interventions (21 studies, 2013–2023) | Mean attrition 35% (control), 38% (intervention), 40% (observational) | Wang 2024 [4] |
| Depression app RCTs (18 RCTs, n = 3,336) | Pooled dropout 26.2%, rising to 47.8% after adjusting for publication bias. Lower dropout with human feedback and in-app mood monitoring | Torous 2020 [3] |
| Depression/anxiety app RCTs (79 trials) | Uptake 92.4%, adherence 61.8%, post-test attrition 18.6%, follow-up attrition 28.4%. Attrition was lower in trials with **reminders, human contact and no gamification** | Liu 2026 [5] |
| Real-world mental health apps (93 apps, panel data) | Median daily open rate 4.0%. Median retention 3.9% at day 15 and **3.3% at day 30**. Trackers (6.1%) and peer support (8.9%) kept more users than breathing apps (0%) | Baumel 2019 [6] |
| Remote digital health studies (8 studies, >100,000 people) | Median retention across studies **5.5 days** (range 2–26). Longer with clinician referral (+40 days), payment (+22 days; 1 study only), having the condition (+7 days), older age (+4 days) | Pratap 2020 [7] |
| Alcohol app Drink Less (n = 19,233; UK; daily 11 am notification at the time) | 50% had disengaged (≥7 days of no use) by **day 22**. Three trajectories: engagers 24%, slow disengagers 19%, fast disengagers 57%. 85% of screen views were in self-monitoring and feedback | Bell 2020 [8] |
| MyFitnessPal given in primary care (RCT, n = 212) | No weight difference at 6 months (−0.30 kg). "Logins decreased sharply after the first month" | Laing 2014 [9] |
| Two mobile diet-tracking weight-loss RCTs (n = 124) | Self-monitoring declined quickly; **fewer than half still tracking after week 10** | Turner-McGrievy 2019 [10] |
| Web self-monitoring in behavioural weight control | Users monitored on 28% of weekdays and 17% of weekend days over 6 months, mostly early in the programme | Krukowski 2013 [12] |
| Health and fitness apps (industry) | Day-30 retention about 3–8% depending on vendor (UXCam ~5%, Braze 3.4–3.9%, Adjust 8%, AppsFlyer ~3%) | [web, 71], grade C |

**Shape.** Usage falls steeply in the first 1–4 weeks, then flattens into a small core of stable users [8, 9, 10]. Groups who go on to succeed show consistent logging early [12]. Missed data is not neutral: in a self-weighing dataset, breaks longer than one month were linked to weight *gain* [21]. So a gap in logging is an early warning sign, not just missing data.

### 2. Why people quit: mechanisms from the evidence

Organised with COM-B (Capability, Opportunity, Motivation). Szinay's systematic review of 41 studies [16] mapped 26 factors that influence uptake and engagement onto COM-B. Wang 2024 [4] found 15 themes for dietary-app attrition and built a "force–resource" model from them.

- **Burden is greater than perceived benefit (Capability/Motivation).** Self-monitoring is effortful, and if it produces no personal insight it feels pointless. In a partial-factorial trial (n = 178), self-assessment *without* tailored feedback caused more dropout than self-assessment *with* tailored feedback, and was no more engaging than generic information [50]. Szinay lists cognitive-load reduction, statistics on progress and perceived usefulness as engagement factors [16].
- **No perceived personal value from features.** In Drink Less, 85% of activity was in self-monitoring and feedback [8]. People use what gives them a mirror. Content-heavy features are mostly ignored.
- **Novelty decays (Motivation).** Prompt effects can shrink over time. In HeartSteps (n = 44, 6 weeks), the effect of a walking suggestion fell from +107% early in the study to a smaller effect later (+24% averaged over the study) [27]. In contrast, the Drink Less MRT found no significant decline of the notification effect over 30 days [25], so decay is not universal. Gamification effects are smaller at follow-up than during the intervention [51], and multi-year gamified education programmes were associated with negative effects [54].
- **Lapse → shame → avoidance (Motivation, reflective).** After a dietary lapse, a negative "abstinence-violation effect" lowers self-attitudes [66, 67]. In a very-low-calorie diet programme (41 of 76 patients reported a lapse), people who blamed their first lapse on their character lost less weight (r = −0.36); AVE did not distinguish dropouts from completers, but among the 14 dropouts those with high AVE left sooner [65]. Small, old study: grade C. Broken streaks lower later engagement, most when the person blames themself [web, 64]. This is the "bad day, I don't want to open the app" mechanism Daniel describes.
- **Mental health and low mood (Capability/Motivation).** In the WRAP trial (n = 1,267, WW programme), higher baseline depression predicted lower WW session attendance (1% lower rate per unit), and greater depression/anxiety and lower life satisfaction predicted lower attendance at study visits; the authors call the differences small. Each unit of anxiety lowered the odds of high engagement with WW digital tools by 4% [24].
- **Lack of human accountability (Social opportunity).** Trials with human feedback or contact lose fewer people [3, 5]. Supportive Accountability theory: people stick when someone trustworthy, kind and expert expects something of them, and the less intrinsically motivated they are, the more they need this [40].
- **Prompts that become noise (Physical opportunity).** Fixed daily prompts keep some users engaged but not others [8]. Interventions whose message frequency was individualised or decreased over time beat fixed-frequency ones [30].
- **Who drops out is hard to predict at baseline.** A review of 61 weight-loss studies found no consistent baseline predictors. Psychological, behavioural and process factors mattered more than demographics [22]. However, *in-app behaviour* predicts dropout well: a random-forest model flagged dropouts with 89% precision, and 2 weeks of inactivity was a top predictor [23].

### 3. Engagement vs "effective engagement", and dose–response

- **Definition.** Yardley et al. (expert consensus) argue for "effective engagement": enough engagement to reach the intended outcome, not simply more [13]. Perski's framework: engagement has a behavioural part (amount, frequency, duration, depth) and an experiential part (attention, interest, affect). It is shaped by the intervention, the context and the target behaviour, and it moderates whether the intervention reaches its mechanisms of action [14].
- **Engagement is associated with outcomes in weight management, but this is not proven causal.**
  - Digital self-monitoring was linked to weight loss in 74% of cases in a review of 39 studies. Few interventions reached ≥75% of days logged [18].
  - In a review of 24 studies on CVD-risk apps, most found that more engagement went with better weight (9/13) and BMI (3/4). No significant link was found for diet behaviours, blood pressure or lipids [19].
  - In 35,921 Noom users (retrospective), 77.9% lost weight. Frequency of logging dinner was the strongest predictor (OR 10.69), and frequent weighing lowered yo-yo risk (OR 0.59) [20].
  - In e-therapies, logins were the adherence measure most consistently tied to outcomes for physical-health interventions [17].
  - Caveat: people who are succeeding log more (reverse causation), and motivated people do both. The MRT and RCT evidence below is what shows causal effects on engagement. Causal effects of engagement on *weight* remain grade B–C.
- **Best diet-specific dose marker.** Across two 6-month RCTs, "days with ≥2 eating occasions tracked" explained the most variance in weight loss (R² = 0.27) of seven definitions tested [10]. With area 09's "people who lost ≥5% logged about 2.4 times/day vs 1.6" [09: Harvey 2019], this gives Nouri a concrete minimum effective dose (see Measures).
- **Medium matters.** A smartphone app outperformed website and paper diaries on retention (93% vs 55% vs 53% at 6 months) and days of recording (92 vs 35 vs 29) in a pilot RCT (n = 128, UK, overweight volunteers) [11]. Web-based interventions gave more weight loss than offline ones at <6 months, but not long-term; high attrition was flagged as the main issue [68].

---

## Solutions ranked by evidence

Ranking weighs (a) grade, (b) how close the evidence is to nutrition/weight apps, (c) risk of harm. Each entry ends with a concrete Nouri implementation.

### S1. Design around a "minimum effective dose" of logging, with tailored feedback on every log
**What.** Define the smallest logging pattern that predicts outcomes (≥2 eating occasions on most days [10]; dinner especially [20]). Make it the explicit target. Every log returns *personal* feedback, not generic content.
**How it works.** It reduces burden (Capability) and turns monitoring into a mirror (Motivation). This links self-monitoring of behaviour to feedback on behaviour: BCT 2.3 plus 2.2.
**Evidence.**
- Self-assessment without tailored feedback → more dropout (RCT, n = 178, bowel self-care) [50]. **B** (non-nutrition).
- Computer-tailored interventions (88 interventions, 1988–2009) improved smoking, activity, diet and mammography outcomes; effects decreased after the intervention ended, but *dynamically* tailored interventions (re-assessed over time) kept more efficacy over time than one-off tailoring [49]. **A** for behaviour outcomes (not an engagement outcome).
- Text-message meta-analysis (19 RCTs): overall d = 0.329. Tailoring and personalisation were significantly associated with bigger effects [30] (between-study moderator analysis, so observational in nature). **A−** (health promotion).
- New, caution: in a preregistered 2-week RCT in 587 adolescents (UK/Ireland), daily dietary messages raised plant-based lunch choice (44% → 59%), but LLM-based *linguistic* tailoring of the messages to each adolescent's style added no behavioural benefit over non-tailored messages (only higher ratings of relevance and liking) [76]. **B** (adolescents, short). Lesson: tailoring the *content* to the person's data is supported; LLM tailoring of *style* alone is not.
- Dose markers: [10] (B, secondary analysis of RCTs, weight loss), [20] (C, 35,921 users), [18] (C/B review).
**Overall grade: A** that tailored interventions change behaviour; **B** that tailored feedback improves *retention/engagement* (one partial-factorial trial [50], non-nutrition); **B** for the specific dose threshold (weight-loss populations, US).
**Works for / not.** The dose data come from adults with overweight/obesity trying to lose weight. For longevity or sport users the "dose" may differ; validate in Nouri's own data. People with ED risk: frequent logging may harm (area 09). Use the safety gate first.
**Ethical risks.** Pressure to log "perfectly"; perfectionism. Mitigate: the target is "most days, 2 meals", explicitly not "everything".
**Nouri implementation.**
- *Screen:* home shows "This week: 4 of 7 days with 2+ meals logged ✓", not calories or streak counts.
- *Logging:* one-tap "same as usual" breakfast; photo; voice; "rough log" (for example "big pasta lunch") accepted and counted as a log.
- *Feedback within 2 s of a log:* one personal observation ("Your protein at dinner has been higher on days you cooked at home: 3 of 3 this week"), produced by the rule engine plus LLM, with the rule source attached.
- *Data:* timestamps per eating occasion, log mode, feedback shown, next-day return.

### S2. Human (or human-like) supportive accountability, offered in a targeted way
**What.** A real person, or an assistant that behaves like a trustworthy coach, sets clear, agreed, process expectations ("log dinner 4 nights this week") and checks in.
**How it works.** Supportive Accountability: adherence rises when a trusted, benevolent, expert other expects specific behaviour and the relationship is reciprocal. It matters more for people with low intrinsic motivation [40].
**Evidence.**
- Internet weight loss RCT: human email counselling vs automated tailored feedback vs none. At 3 months automated ≈ human (−5.3 vs −6.1 kg vs −2.8 kg none). At 6 months human was better (−7.3 vs −4.9 vs −2.6 kg). Retention ~80% in all arms [39]. **B** (weight).
- Guided vs unguided internet interventions for anxiety: guidance improved adherence (SMD 0.38) and symptoms (SMD −0.39) [41]. **A** (mental health).
- Non-clinician guides were as effective as clinicians and better than no guide (g −0.17), but the adherence difference was not significant (OR 1.58, 95% CI 0.51–4.92) [42]. **A** (mental health).
- Human contact and human feedback were associated with lower attrition [3, 5]. **A/C** (moderator analyses). Clinician referral added 40 days of median retention [7]. **C**.
- Motivational interviewing delivered by phone or email for weight loss beat no-treatment controls in 6/11 comparisons but active comparators in only 1/7 [43]. **B** (weight).
- Chatbots: meta-analysis of 19 trials (mostly low quality). Fruit/vegetable intake SMD 0.59, steps SMD 0.28. Text-based and AI chatbots beat voice chatbots for fruit/vegetable intake [44]. **B** (low-quality trials; diet, activity).
**Overall grade: B** for weight-domain human support; **A** in mental health. An LLM coach is **B−/C**: plausible but not proven as a retention substitute for humans.
**Who it works for.** People with lower intrinsic motivation [40] and poorer mental health [24]. Effects of human support appear to grow after month 3 [39].
**Ethical risks.** An LLM pretending to be human is deceptive. Dependency. Over-promising. Always say "Nouri assistant (AI)". Offer human escalation.
**Nouri implementation.**
- *Weekly 60-second check-in* by the assistant (Sunday evening, user-chosen time): reviews last week's dose, asks one MI-style question ("What made Tuesday easier?"), and agrees one process goal for next week.
- *Optional human tier:* registered dietitian review every 2–4 weeks, triggered first for users flagged as at risk of disengaging (see S7) or with low wellbeing scores. Start with users who opt in.
- *Messages are process-focused and autonomy-supportive:* "You set 4 dinners; you did 3. Keep 4 or make it 3?" Never "You failed your goal."
- *Data:* goal set, goal met, check-in response, wellbeing item (1–5).

### S3. Adaptive reminders: fewer, timed, user-controlled, decreasing over time
**What.** Push notifications that prompt a specific action, at a moment the person tends to be receptive, with frequency individualised and falling as habits form.
**Evidence.**
- Prompts systematic review (14 studies, n = 8,774; meta-analysis of 9): engagement RR 1.27 (95% CI 1.01–1.60; I² = 71%), "borderline" and to be treated with caution. The finding that prompts promoting *new content*, and those sent *shortly after starting*, were more engaging comes from **one small study** in the review [28]. **B** (pooled estimate, low certainty); **C** for the "new content / early" details.
- Drink Less MRT (n = 350, 30 days, randomised daily at 8 pm): a notification raised the chance of opening the app in the next hour **3.5-fold** (95% CI 2.91–4.25). New motivational messages were no better than the standard one. The effect did not fade significantly over 30 days. **But time to disengagement did not differ across arms** [25]. **B** (alcohol). Lesson: notifications drive proximal opens, not necessarily sustained use.
- HeartSteps MRT: activity suggestions raised 30-min steps strongly at first (+66% any suggestion; walking suggestion +107%), but the effect decayed over the study [27]. **B** (activity).
- Timing/frequency trial (n = 77): daily and "intelligent" notifications were viewed and acted on more than occasional ones (d ≈ 0.44–0.50). Sensor-timed notifications were no better than fixed windows [29]. **B−** (stress, small).
- Individualised or *decreasing* message frequency beat fixed frequency [30]. **A** (moderator). SMS weight-loss interventions: −2.28 kg vs control (12 RCTs); no subgroup difference by frequency [31]. **A** (weight).
- Reminders were associated with lower attrition in mental-health app trials [5]. **A/C**.
- Receptivity varies by person (age, personality, device) and context (time of day, battery, phone use, activity, location) in a 6-week study of 189 people using a physical-activity chatbot; ML models detected receptivity with up to a 77% *increase* in F1 score over a biased random classifier (not an F1 of 77%) [32]. **C**.
**Overall grade: B** (strong proximal causal evidence from MRTs; weak evidence for long-term retention).
**Ethical risks.** Notification fatigue, intrusion, guilt; the Commission lists push notifications among examples of addictive features, and pre-proposal analyses argued such features should be off by default; whether the adopted DFA proposal (11 Nov 2026) requires default-off for notifications was not confirmed [web, 72]. Mitigate with opt-in, a visible notification budget, a one-tap "pause for a week", and no evening shaming.
**Nouri implementation.**
- *Default budget:* at most 1 prompt per day in weeks 1–2, then adaptive (decreasing). The user sets a hard cap (0–3/day) in onboarding.
- *Timing:* learn each user's usual meal-log times. Send a dinner prompt 20–40 minutes after their typical dinner start only if dinner is not yet logged (a dinner log was the strongest predictor of success in [20]).
- *Content rotation:* point to new, personal content ("Your week-2 pattern is ready") rather than "Don't forget to log" (hypothesis from one small study in [28]; note that in Drink Less new motivational messages were no better than the standard one [25], so test it).
- *Auto-taper:* if the user logs dinner unprompted on 5 of 7 days for 2 weeks, *reduce* that prompt (e.g. to every other day) and restore it automatically if unprompted logging drops. Do **not** treat 2 weeks as "habit formed": in Lally 2010 median time to automaticity was 66 days (range 18 to an extrapolated 254), and a 2024 review found medians of 59–66 days with individual ranges of 4–335 days (area 09; [09: Singh 2024]). Decreasing schedules are supported by [30]; the specific taper rule is a Nouri design choice to test (Experiment 1).
- *Data:* notification sent or withheld (randomised, see Experiments), open within 60 min, log within 2 h, disable/opt-out events.

### S4. Forgiving consistency metrics and streak repair instead of fragile streaks
**What.** Show consistency as rolling windows ("5 of last 7 days") or "longest run". If streaks are used, they are opt-in and come with repair, freeze or "grace day" mechanics.
**Evidence.**
- Seven studies: intact streaks highlighted via behavioural logs increased later engagement relative to highlighted broken streaks. The effect was amplified when people attributed the break to themselves and attenuated when they could "repair" the streak [web, 64]. **B** for the consumer-behaviour finding (abstract wording confirmed via web search; full paper and effect sizes not read; not health-specific); **C** for transfer to nutrition apps.
- Habit formation: in Lally 2010 (96 volunteers, 84 days), missing one opportunity did not materially affect habit formation, but very inconsistent performers did not form habits [09: Lally 2010]. A streak design that "breaks" on one miss is at odds with this. **C/B** (one observational study).
- Industry: Duolingo reports that a streak "wager" A/B test gave its largest gain in Day-7 retention (+14%; whether relative or absolute is not stated), and that letting a single lesson extend the streak (decoupling it from the daily goal) raised Day-14 retention by 3.3% [web, 70]. **C** (vendor-reported, language learning, not peer reviewed).
- AVE literature: lapses attributed to character predict worse outcomes [65, 66]. **C** (small observational / EMA studies).
**Overall grade: B** (mechanism) / **C** (health-app outcomes untested).
**Ethical risks.** Streaks are named in coverage of the EU DFA proposal as a feature users should be able to switch off [web, 72]; loss-aversion pressure; ED risk (rigid daily compliance). Streak wagers (stake something on keeping the streak) are a loss-framing technique; do not use them in a nutrition app.
**Nouri implementation.**
- *Default:* no streak counter. Show "consistency ring" = days with ≥2 meals logged in the rolling 7 days.
- *Optional streak* (Settings → "I like streaks"): automatic 2 grace days per week. A missed day is shown as "rest day", never as "streak lost". Backfilling counts, so people can repair the record.
- *Copy rule:* never show red X marks or "you broke your streak". After a miss: "Picking up where you left off counts. One meal is enough today."
- *ED gate:* streaks unavailable when SCOFF ≥2 or "hide numbers" mode is on.

### S5. Fresh-start and shame-free win-back flows
**What.** Use natural temporal landmarks (Monday, the 1st of the month, birthday, after holidays, start of a training block) to invite people back or reset goals. Reward the *return* itself, not the length of the record.
**Evidence.**
- Fresh start effect: three archival field studies showed Google searches for "diet", university gym visits and goal commitments all rise after temporal landmarks (start of week, month, year, semester; after birthdays) [web, 63]. Five lab experiments: emphasising a landmark as a new beginning raised *intentions* (not measured behaviour) to start pursuing goals, partly by distancing people from their "past, imperfect self" [62]. **C** (archival correlational + lab intentions; no failed replication found in a web search, but also no health-app RCT found). The same group's later work reports a "dark side": people may reduce effort in anticipation of an upcoming landmark (2020 working paper, not peer reviewed; see Unverified), so do not tell users to "wait until Monday".
- Megastudy, 61,293 gym members, 54 four-week programmes: 45% raised weekly visits by 9–27%. **The top programme gave micro-rewards for returning after a missed workout.** Only 8% of interventions had significant effects after the 4 weeks ended, and expert forecasts did not predict which would work [61]. **B** (exercise; very large field RCT).
- Gaps of >1 month were linked to weight regain [21]. 2 weeks of inactivity predicted dropout [23]. **C**.
- Prompts promoting new content re-engage better (one small study in [28]). **C**.
**Overall grade: B** for return-rewards (one very large field RCT, exercise); **C** for fresh-start framing and for nutrition win-back specifically.
**Ethical risks.** Low. Avoid false urgency ("last chance!"), guilt ("we miss you, you're slipping"), and many win-back messages in a row. EU DFA flags false urgency as a dark pattern [web, 72].
**Nouri implementation.**
- *Inactivity ladder* (no log or open): day 3 → one gentle, useful message ("Here's a 10-second way to log today"); day 7 → fresh-start message timed to the next Monday or 1st of the month ("New week tomorrow. Want a lighter plan: just dinners?"); day 14 → a "what changed?" one-question check-in offering to simplify, pause, or switch goal; day 30 → monthly fresh-start invite. After day 30, stop unless the user opted in to monthly check-ins.
- *Return reward:* the first log after a gap of ≥3 days gets a warm acknowledgement and a personal insight ("Welcome back. Your last two weeks of logs showed X"), never a summary of missed days.
- *Re-onboarding:* returning users can choose "start fresh" (archive old goals, new 2-week easy plan) or "continue".
- *Data:* days since last activity, landmark calendar, message variant, return within 7 days.

### S6. Autonomy-supportive, values-based framing (Self-Determination Theory)
**What.** Choices rather than orders; reasons tied to the user's own goals (longevity, performance); competence feedback; warmth.
**Evidence.** A meta-analysis of 73 SDT-informed health interventions found small-to-medium gains in autonomous motivation and health behaviour, both at the end of the intervention and at follow-up. Gains in need support and autonomous motivation (not controlled motivation) went with behaviour change [60]. **A** (health, multi-behaviour). Area 09 notes that autonomy-supportive style predicted *long-term* effect in eating/activity BCT trials [09: Samdal]. Positive feedback raised free-choice intrinsic motivation (d = 0.33) and self-reported interest (d = 0.31) [59]. **A** (128 lab experiments; not app-based).
**Ethical risks.** Low; this is the protective style.
**Nouri implementation.** At onboarding, the user picks their "why" (for example "energy for training", "be around for my kids") and up to 3 focus habits from a menu. Every weekly review links progress back to that why. The assistant always offers 2–3 options ("lighter week / same / stretch"). Language rule in the rule engine: no "must/should/failed"; use "you chose / option / try".

### S7. Predict disengagement and intervene early (proactive outreach)
**What.** Score each user's daily dropout risk from in-app behaviour; trigger S2 or S5 before silence sets in.
**Evidence.** Random forest with 11 predictors: 89% precision for dropouts. Top predictors were the provider, 2 weeks of inactivity and number of coach advices; engagement fell steeply before dropout [23]. Trajectory clustering finds fast and slow disengagers [8]. Early consistency separates people who later reach ≥5% loss [12]. **C** (lifestyle eHealth; prediction only, no RCT of the outreach).
**Overall grade: C** (promising; Nouri must test it, see Experiments).
**Ethical risks.** Profiling under GDPR (health data, Art. 9; area 09). Explain it in the privacy notice. Keep it on-device or server-side with consent. Never use risk scores to upsell.
**Nouri implementation.** Features: logs per day (7-day slope), days since last log, share of rough vs detailed logs, notification open rate trend, check-in skipped, self-rated mood. Rule v1 (before an ML model): risk = "high" if the 7-day log count fell ≥50% from the user's own 4-week baseline **or** 3+ days with no log. Action: switch to the easiest mode (S8), send one S5 message, offer a human or assistant check-in.

### S8. "Bad-day mode": lower the floor rather than lose the user
**What.** A one-tap state ("rough day") that cuts the app's demands to the minimum: no targets, one optional rough log, one kind line. This addresses Daniel's "on a bad day they're not in the mood to talk to the app".
**Evidence (indirect).** Low mood and anxiety predict (slightly) lower engagement [24]. Lapses trigger negative self-evaluation that predicts worse outcomes and earlier dropout [65, 66, 67]. Reducing cognitive load supports engagement [16]. Fresh-start framing uses distance from the "imperfect self" [62]. **C** (mechanistic plus observational; no trial of such a mode found).
**Ethical risks.** Low. Must not become a way to gather data for "re-engagement pressure". If the user reports distress, route to safety resources (area 09).
**Nouri implementation.** Home-screen long-press or notification action "Not today": pauses prompts for 24 h, accepts "skip" as a valid log, and shows a single message ("Logged as a rest day. Tomorrow is a new day."). If used 4+ times in 14 days → offer a gentle check-in on wellbeing and an option to change goals; if ED or depression signals appear → area 09 safety flow.

### S9. Behaviourally designed gamification, used lightly
**What.** Game elements (points, levels, badges, challenges, avatars, team play) wrapped around evidence-based BCTs (goals, feedback, social support, commitment). Not standalone gamification.
**Evidence.**
- Apps with vs without gamification (36 trials, n = 10,079): **trivial** step gain (+489/day, high certainty). Weight −0.70 kg and BMI −0.28 (moderate); body fat −1.92% and waist −1.16 cm (high/moderate) [52]. **A** (activity, weight).
- Physical activity (16 RCTs, n = 2,407): g = 0.42 overall, g = 0.23 vs active non-gamified controls. At follow-up (mean 14 weeks after the end) g = 0.15; the authors interpret this as an effect that persists, not only novelty [51]. **A**. Cardiovascular patients (only 6 RCTs): g = 0.32 short-term, 0.20 at about 2.5 months after the end. "Feedback" was the most important game element [53]. **A−/B** (few trials). Children: small MVPA gain (SMD 0.15) and small BMI effect (SMD 0.11), no effect on sedentary time or steps [75]; nutrition knowledge and fruit/vegetable intake up but no BMI z-score effect [74]. **A** (children; high performance-bias risk).
- Social gamification (BE FIT, families, n = 200): goal-days 0.53 vs 0.32, +953 steps; still higher at follow-up [46]. BE ACTIVE (n = 1,062, 12 months): gamification +538 steps; gamification + loss-framed money +868 steps, the only arm still significant at follow-up [55]. **B** (activity).
- **Weight:** LOSE IT RCT (196 adults with obesity in 98 two-person teams). Gamification with social incentives did *not* improve weight loss vs control at 12, 24 or 36 weeks; all arms, including control (tracking with a partner), lost weight [47]. **B**.
- Mental-health app trials: gamification features were associated with *higher* attrition [5]. **A/C**.
- Education meta-analysis: short gamified interventions had large effects; programmes spanning years were linked to negative effects (ES −0.20) [54]. **A** (non-health; signals a novelty decay).
**Overall grade: A** that effects are small and fade. Not a retention engine for nutrition.
**Ethical risks.** Extrinsic rewards can undermine intrinsic motivation: engagement-, completion- and performance-contingent rewards lowered free-choice intrinsic motivation (d −0.40, −0.36, −0.28), as did tangible and expected rewards overall [59] (lab experiments; the abstract notes its results differ from earlier meta-analyses of the same literature, which is contested). Leaderboards invite social comparison and body competition (ED risk). Variable-ratio "slot-machine" rewards are the core of addictive design. Badges for weight lost or calories cut are unsafe.
**Nouri implementation.** Only "feedback-type" game elements [53]: visual progress on the user's chosen habits, unlockable *insights* (personal analyses become available after enough data, which is honest and useful), and optional cooperative challenges with one friend or family member on *behaviours* (vegetables, cooking at home), never on weight or calories. No leaderboards, no random loot, no loss of points.

### S10. Social support features: optional, small-group, behaviour-focused
**Evidence.** Cochrane review (88 studies, 871,378 people): interactive social media interventions *may* increase physical activity and screening, but have **little to no effect on diet** or tobacco; they may give a small but important positive effect on weight loss (30 RCTs, body-function outcomes) [45]. **A** (adults; mostly low-certainty evidence). Peer-support apps had the highest real-world 30-day retention among mental-health apps (median 8.9%, n = 2 apps) [6]. **C**. Combined individual + team incentives worked; team-only incentives did not [48]. **B** (activity). Family-based social gamification raised activity [46]. **B**.
**Ethical risks.** Comparison, stigma, privacy, harmful diet content from peers (area 09: ED and social media). Moderation load.
**Nouri implementation.** Phase 2 only. "Buddy" pairing with a chosen person (partner, friend, teammate) who sees only shared habit check-ins, never numbers. No public feeds. Evaluate by A/B test before scaling.

### S11. Onboarding that sets up effective engagement in week 1
**What.** Fast, value-first onboarding: first personal insight within the first session, an explicit expectation ("2 meals a day, most days, for 4 weeks is enough"), a chosen prompt schedule, and implementation intentions (area 09).
**Evidence.** Steep early decline [8, 9, 10]. Early consistent logging marks later success [12]. Prompts sent soon after starting may work best (one small study in [28]). Smartphone logging beats web and paper on retention [11]. Users want app guidance, a positive tone and personalisation [16]. A smartphone app needs to reach users who are "ready to self-monitor" [9]. **B/C** overall (no RCT of onboarding variants in nutrition apps found).
**Ethical risks.** Long questionnaires before value. Excess data collection (GDPR minimisation). Over-promising results (EU claims rules; area 09).
**Nouri implementation.**
- Max 90 seconds to the first log. Ask goal, "why", prompt-time preference and the SCOFF gate (area 09). Defer everything else.
- First log → immediate personalised feedback (S1).
- Day 1 screen: "Your plan for 4 weeks: log 2 meals on most days. That's what predicts results in studies."
- Days 2–14: one new micro-insight unlocked every 2–3 days (novelty, as in [28]).
- Day 7 and day 14 mini-reviews (S2). Explicit "if–then" plan for the hardest meal.

### S12. Just-in-time adaptive support around lapse risk (advanced)
**Evidence.** JITAI meta-analyses report large pooled effects. Against non-JITAI controls g = 0.89 in [33] (33 heterogeneous studies; the authors report the effect was robust in sensitivity tests), and g = 0.77 pre–post in [34] (all 21 effect sizes from pre–post designs, 592 participants, so likely inflated). A more rigorous mental-health meta-analysis found only g = 0.15 [35]. Physical activity JITAI RCTs ranged from +371 to +1,327 steps/day with high heterogeneity [36]. Passive sensing was associated with better retention than active plus passive [34]. In OnTrack (n = 181, WW users), an ML lapse-prediction JITAI improved weight loss only within one WW plan (4.7% vs 2.6%), not the other [37]. **B** (small and mixed in weight).
**Nouri implementation.** Later phase: predict high-risk windows (for example the user's own late-evening snacking pattern, assessed from logs) and offer one coping prompt. Keep it as an MRT experiment until proven.

### S13. Financial or loss-framed incentives (mostly not for Nouri)
**Evidence.** Loss-framed incentives beat gain and lottery incentives for step goals (0.45 vs 0.30 of days for control) but effects vanished after incentives ended [57]. Gamification + loss-framed money had the most durable effect in BE ACTIVE [55]. With incentives, Veterans' step gains did not persist [56]. In ACTIVE REWARD (ischaemic heart disease patients), loss-framed incentives + personalised goals raised steps by +1,368 in the maintenance phase, and the effect was still +1,154 during an 8-week follow-up without incentives [58], so not every incentive effect vanishes immediately. Clinician referral and payment extend retention in remote studies [7]. **B** (activity).
**Why not for Nouri.** It is expensive, effects fade, there is crowding-out risk [59], and loss framing on food intake is a clear ED risk. A possible exception: *charity-pledge* commitment devices chosen by sport-performance users for training-nutrition behaviours, opt-in. Even this is untested; grade C.

---

## What does NOT work or backfires

| Practice | Evidence | Grade |
|---|---|---|
| Just giving people a food-logging app | MyFitnessPal in primary care: no weight effect; logins collapsed after month 1 [9] | B |
| Self-monitoring with no tailored feedback | More dropout than monitoring plus feedback; no more engaging than generic info [50] | B |
| Highlighting a broken streak; "streak lost" messaging | Broken streaks lower later engagement, worse with self-blame [web, 64]; character-based lapse attributions predict worse weight loss and earlier dropout [65] | B/C |
| Gamification as the core retention engine | Small effects that decay [51, 52, 54]; no weight effect in LOSE IT [47]; linked to higher attrition in mental-health app RCTs [5] | A/B |
| Tangible, expected, engagement-contingent rewards | Undermine intrinsic motivation (d −0.28 to −0.40) [59] | A (lab) |
| Fixed-frequency, never-changing prompts | Weaker than individualised or decreasing schedules [30]; the proximal effect of prompts shrank over time in HeartSteps [27] (though not significantly in Drink Less [25]); a fixed notification policy works for some users but not others [8] | A/B |
| More notifications to "fix" retention | MRT: big proximal effect, but no difference in time to disengagement [25] | B |
| Team-only incentives | No effect vs control [48] | B |
| Incentives without a plan for after they stop | Effects disappeared at follow-up in three trials [57, 56, 48] (one trial, ACTIVE REWARD, kept an effect over 8 weeks [58]) | B |
| Public social feeds for diet | Little to no effect on diet [45]; ED and body-image risks (area 09) | A |
| Guilt, false urgency, "we miss you, you're slipping" | Mechanism: AVE and shame [65, 66]; EU DFA flags false urgency and addictive design [web, 72] | C (regulatory risk real) |
| Maximising raw engagement | Not the target; effective engagement is [13, 14]; only 8% of megastudy interventions lasted beyond the programme [61] | C/B |

---

## Measures (how Nouri would know if it's working)

All thresholds below are **proposed internal targets** (grade C, Nouri's choice), anchored where possible to the published numbers cited.

**Primary: effective engagement**
- **Dose-days/week:** days with ≥2 eating occasions logged (photo, voice, quick or rough logs all count) [10]. Target ≥4/7 days averaged over weeks 1–8. Alert if a user drops below 2/7 for 2 consecutive weeks.
- **Dinner-log rate:** share of days with dinner logged [20]. Target ≥60%.

**Retention (survival, as [1] recommends)**
- Kaplan-Meier "active" curve (active = ≥1 dose-day in the 7-day window). Report D1, D7, D30, D90, D180.
- Benchmarks: industry health/fitness D30 ≈ 3–8% [web, 71]; real-world mental-health apps D30 3.3% [6]; Drink Less 50% disengaged by day 22 [8]; diet RCTs <50% still tracking after week 10 [10]. **Proposed Nouri targets:** D30 ≥ 30%, D90 ≥ 15% of activated users (users who logged on ≥2 days in week 1). Revisit after the first cohort.
- Trajectory mix: share of "engagers / slow / fast disengagers" (method from [8]). Target: fast disengagers <40% (Drink Less had 57%).

**Re-engagement**
- Reactivation rate: share of users inactive ≥7 days who return (≥1 dose-day) within 14 days. Track by message variant and by fresh-start timing.
- Median gap length. Flag gaps >28 days (gap length is linked to weight gain [21]).

**Prompt quality**
- Causal proximal effect of a prompt: P(log within 2 h | prompt) − P(log within 2 h | no prompt), estimated from micro-randomisation [25].
- Notification disable rate, "pause" usage, uninstall within 24 h of a prompt. Alert if weekly disable rate >2% of active users.

**Outcomes per engagement (is engagement doing anything?)**
- Within-user association of dose-days with goal outcome (weight trend for weight-loss users; diet-quality score for longevity users; protein/carb timing adherence for sport users). Expect a positive gradient [18, 19]. If none appears, the "dose" is wrong for that goal.

**Harm and ethics (guardrails, any breach pauses the feature)**
- Share of users reporting "the app makes me feel guilty/anxious" (monthly 1-item, 1–5). Alert if mean ≥3 or >10% answer 4–5.
- ED signals after a feature launch (area 09: SCOFF re-screen, rapid-loss alerts, very-low-intake flags). Any increase vs control → stop.
- Compulsive-use proxy: >10 app opens/day sustained for 7 days without more logs → offer "lighter mode".

---

## Experiments Nouri could run on itself

1. **Dinner-prompt micro-randomised trial (copy of the Drink Less design [25]).** For each user-day with dinner not yet logged by (usual dinner time + 30 min), randomise: 40% no prompt / 30% standard prompt / 30% personal-insight prompt. Proximal outcome: dinner logged within 2 h. Moderators: day in study, prior-day logging, rough-day flag. Run 6–8 weeks. Decide the prompt policy from the estimated effects (and their decay, as in [27]).
2. **Win-back message MRT.** At day 3, 7 and 14 of inactivity, randomise message type: (a) fresh-start framing tied to the next landmark [62, 63], (b) "new personal insight ready" [28], (c) simplification offer ("just dinners"), (d) nothing. Outcome: return within 7 days and dose-days in the following 14 days.
3. **Streak vs rolling consistency A/B (parallel randomisation at signup).** Arm 1: no streak, rolling 5-of-7 ring. Arm 2: opt-in streak with grace days and repair [web, 64]. Primary: dose-days in weeks 3–12. Secondary: guilt item, disable rate, ED flags. Exclude users who fail the ED gate.
4. **Return micro-reward test (megastudy idea [61]).** After a missed day, randomise whether the next log triggers an explicit "welcome back" acknowledgement plus an insight, or the standard view. Outcome: logging on the following 3 days.
5. **SMART for human support** (sequential multiple-assignment randomised trial). At week 2, non-responders (fewer than 3 dose-days/week) are re-randomised to assistant check-ins vs human dietitian check-ins. Responders continue as usual. Outcome at week 12: dose-days and goal outcome. A pilot SMART of an mHealth coaching intervention was feasible with about 46% non-responders [Zheng 2026, PMID 41485014; feasibility only].
6. **Notification-budget onboarding test.** Randomise the default cap shown at onboarding (1/day vs "let Nouri decide" vs 0). Outcome: D30 retention and opt-out.
7. **n-of-1 for the founder or early testers.** Alternate 1-week blocks (ABAB, 8 weeks) of prompts on vs off and of streak view vs rolling view. Record dose-days, a daily 1–5 "felt pushed" rating and a daily 1–5 "found it useful" rating. This is only useful for finding design problems; it is not generalisable.
8. **Disengagement-risk outreach RCT.** Users flagged by the S7 rule are randomised to outreach (S5 message + check-in offer) vs no outreach. Outcome: 30-day reactivation. This tests whether prediction plus outreach actually helps, which [23] did not test.

Methods note: MRTs estimate *proximal* causal effects. Linear mixed models with time-varying covariates need care because moderators can be affected by earlier treatment [Qian 2020, PMID 33132496]. Plan the analysis (for example weighted and centred least squares) before launch.

---

## Unverified

- **Silverman & Barasch 2023, J Consumer Research 49(6):1095–1117, DOI 10.1093/jcr/ucac029** [64]: existence, authors, venue and the abstract's wording (seven studies; effect amplified by self-attribution, attenuated by repair) were confirmed by web search at fact-check. The journal site (academic.oup.com) and university pages could not be opened. Effect sizes and study designs not checked.
- **Dai, Milkman & Riis 2014, Management Science 60(10):2563–2582, DOI 10.1287/mnsc.2014.1901** [63]: the abstract (three archival field studies: Google "diet" searches, gym visits, goal commitments) was confirmed via web search; the PDF itself was not opened. The 2015 Psychological Science follow-up [62] *was* retrieved via PubMed.
- **Fresh-start "dark side"**: Koo, Dai, Mai & Song 2020 SSRN working paper (people may reduce effort in anticipation of a temporal landmark), seen only as a web-search result; not peer reviewed, not read.
- **Industry retention benchmarks** [71]: re-checked by web search at fact-check: UXCam (median ~5% D30), Braze (Health & Fitness 3.9% iOS / 3.4% Android D30), Adjust (8% D30 and 27% D1 on its general page; its 2023 post reports 7% for 2022, up from 3% the year before), AppsFlyer (~3% D30, 2023, via Business of Apps). The "Airship 13.1% activation" figure was not re-found and should be ignored. Pages were not opened; definitions differ by vendor; treat as order-of-magnitude only.
- **Duolingo streak results** [70]: from Duolingo's own blog posts (re-found by web search). Vendor-reported, not peer reviewed; the blog does not say whether "+14% Day-7 retention" is relative or absolute. The "+0.38% DAU for two streak freezes" figure comes only from a LinkedIn post and was not re-found; do not use it.
- **EU Digital Fairness Act** [72]: a web search at fact-check found the Commission's news page (11 Nov 2026) stating that the DFA proposal was adopted, plus press coverage (users able to switch off streaks/autoplay; fines up to 6% of turnover). Search snippets give the number COM(2026) 1100 (procedure 2026/0356(COD)); it still needs Parliament and Council agreement. The proposal text was not read (EUR-Lex behind a bot check; verification/p-efsa-eu-law); default-off for push notifications is reported only in pre-proposal analyses. The earlier mention of an "Article 17" (one NGO source) is unverified. Not legal advice.
- Proposed Nouri targets (D30 ≥30%, dose-days ≥4/7, guilt alert thresholds) are design choices, not evidence-derived.
- No RCT was found that directly tests onboarding variants, streak repair or win-back messaging *in nutrition apps*. Those recommendations transfer evidence from activity, alcohol, mental health and consumer domains.
- An LLM-based coach as a substitute for human accountability: no RCT on retention or engagement in diet/activity apps was found (PubMed search for LLM/generative-AI RCTs on diet, activity or weight, Dec 2026: 8 hits, none on coaching retention; the closest is [76], which found no added behaviour benefit of LLM linguistic tailoring in adolescents). The chatbot meta-analysis [44] predates generative models (search up to Sept 2022).

---

## References

PubMed-retrieved items list PMID and DOI. Web items are marked [web].

1. Eysenbach G. The law of attrition. J Med Internet Res. 2005;7(1):e11. PMID 15829473. DOI 10.2196/jmir.7.1.e11
2. Meyerowitz-Katz G, et al. Rates of attrition and dropout in app-based interventions for chronic disease: SR and MA. J Med Internet Res. 2020. PMID 32990635. DOI 10.2196/20283
3. Torous J, et al. Dropout rates in clinical trials of smartphone apps for depressive symptoms: SR and MA. J Affect Disord. 2020. PMID 31969272. DOI 10.1016/j.jad.2019.11.167
4. Wang et al. Framework development for reducing attrition in digital dietary interventions: SR and thematic synthesis. J Med Internet Res. 2024. PMID 39190910. DOI 10.2196/58735
5. Liu C, Torous J, et al. Uptake, adherence, and attrition in clinical trials of depression and anxiety apps: SR and MA. JAMA Psychiatry. 2026;83(1):43–50. PMID 41259035. DOI 10.1001/jamapsychiatry.2025.3439
6. Baumel A, et al. Objective user engagement with mental health apps: systematic search and panel-based usage analysis. J Med Internet Res. 2019. PMID 31573916. DOI 10.2196/14567
7. Pratap A, et al. Indicators of retention in remote digital health studies: a cross-study evaluation of 100,000 participants. NPJ Digit Med. 2020. PMID 32128451. DOI 10.1038/s41746-020-0224-8
8. Bell L, et al. Engagement with a behavior change app for alcohol reduction: data visualization for longitudinal observational study. J Med Internet Res. 2020. PMID 33306026. DOI 10.2196/23369
9. Laing BY, et al. Effectiveness of a smartphone application for weight loss compared with usual care in overweight primary care patients: RCT. Ann Intern Med. 2014;161(10 Suppl):S5–12. PMID 25402403. DOI 10.7326/M13-3005
10. Turner-McGrievy GM, et al. Defining adherence to mobile dietary self-monitoring and assessing tracking over time. J Acad Nutr Diet. 2019;119(9):1516–24. PMID 31155473. DOI 10.1016/j.jand.2019.03.012
11. Carter MC, et al. Adherence to a smartphone application for weight loss compared to website and paper diary: pilot RCT. J Med Internet Res. 2013. PMID 23587561. DOI 10.2196/jmir.2283
12. Krukowski RA, et al. Patterns of success: online self-monitoring in a web-based behavioral weight control program. Health Psychol. 2013. PMID 22545978. DOI 10.1037/a0028135
13. Yardley L, et al. Understanding and promoting effective engagement with digital behavior change interventions. Am J Prev Med. 2016. PMID 27745683. DOI 10.1016/j.amepre.2016.06.015
14. Perski O, et al. Conceptualising engagement with digital behaviour change interventions: SR using critical interpretive synthesis. Transl Behav Med. 2017. PMID 27966189. DOI 10.1007/s13142-016-0453-1
15. Michie S, et al. Developing and evaluating digital interventions to promote behavior change in health and health care: recommendations from an international workshop. J Med Internet Res. 2017. PMID 28663162. DOI 10.2196/jmir.7126
16. Szinay D, et al. Influences on the uptake of and engagement with health and well-being smartphone apps: SR. J Med Internet Res. 2020. PMID 32348255. DOI 10.2196/17572
17. Donkin L, et al. A systematic review of the impact of adherence on the effectiveness of e-therapies. J Med Internet Res. 2011. PMID 21821503. DOI 10.2196/jmir.1772
18. Patel ML, et al. Self-monitoring via digital health in weight loss interventions: SR among adults with overweight or obesity. Obesity. 2021. PMID 33624440. DOI 10.1002/oby.23088
19. Spaulding EM, et al. User engagement with smartphone apps and cardiovascular disease risk factor outcomes: SR. JMIR Cardio. 2021. PMID 33533730. DOI 10.2196/18834
20. Chin SO, et al. Successful weight reduction and maintenance by using a smartphone application in those with overweight and obesity. Sci Rep. 2016. PMID 27819345. DOI 10.1038/srep34563
21. Helander EE, et al. Are breaks in daily self-weighing associated with weight gain? PLoS One. 2014. PMID 25397613. DOI 10.1371/journal.pone.0113164
22. Moroshko I, et al. Predictors of dropout in weight loss interventions: SR. Obes Rev. 2011. PMID 21815990. DOI 10.1111/j.1467-789X.2011.00915.x
23. Pedersen DH, et al. Predicting dropouts from an electronic health platform for lifestyle interventions. J Med Internet Res. 2019. PMID 31486409. DOI 10.2196/13617
24. Jones RA, et al. The impact of participant mental health on attendance and engagement in a trial of behavioural weight management programmes (WRAP). Int J Behav Nutr Phys Act. 2021. PMID 34743721. DOI 10.1186/s12966-021-01216-6
25. Bell L, et al. How notifications affect engagement with a behavior change app: results from a micro-randomized trial. JMIR Mhealth Uhealth. 2023. PMID 37294612. DOI 10.2196/38342
26. Bell L, et al. Notifications to improve engagement with an alcohol reduction app: protocol for a micro-randomized trial. JMIR Res Protoc. 2020. PMID 32763878. DOI 10.2196/18690
27. Klasnja P, et al. Efficacy of contextually tailored suggestions for physical activity: a micro-randomized optimization trial of HeartSteps. Ann Behav Med. 2019. PMID 30192907. DOI 10.1093/abm/kay067
28. Alkhaldi G, et al. The effectiveness of prompts to promote engagement with digital interventions: SR. J Med Internet Res. 2016. PMID 26747176. DOI 10.2196/jmir.4790
29. Morrison LG, et al. The effect of timing and frequency of push notifications on usage of a smartphone-based stress management intervention: exploratory trial. PLoS One. 2017. PMID 28046034. DOI 10.1371/journal.pone.0169162 (correction PMID 29787600)
30. Head KJ, Noar SM, et al. Efficacy of text messaging-based interventions for health promotion: a meta-analysis. Soc Sci Med. 2013;97:41–8. PMID 24161087. DOI 10.1016/j.socscimed.2013.08.003
31. Skinner R, et al. SR with MA of text message-delivered behaviour change interventions for weight loss and weight loss maintenance. Obes Rev. 2020. PMID 32043809. DOI 10.1111/obr.12999
32. Künzler F, et al. Exploring the state-of-receptivity for mHealth interventions. Proc ACM IMWUT. 2019. PMID 36159209. DOI 10.1145/3369805
33. Wang L, Miller LC. Just-in-the-moment adaptive interventions (JITAI): a meta-analytical review. Health Commun. 2020. PMID 31488002. DOI 10.1080/10410236.2019.1652388
34. Xu Z, et al. Using a complexity science approach to evaluate the effectiveness of JITAIs: a meta-analysis. Digit Health. 2023. PMID 37521518. DOI 10.1177/20552076231183543
35. von Lützow U, et al. Effectiveness of JITAIs for improving mental health and psychological well-being: SR and MA. BMJ Ment Health. 2025. PMID 41027677. DOI 10.1136/bmjment-2025-301641
36. Yang et al. Just-in-time adaptive interventions for physical activity: SR of public health impact and methodological quality. Front Public Health. 2026. PMID 42761105. DOI 10.3389/fpubh.2026.1934024
37. Forman EM, et al. Randomized controlled trial of OnTrack, a just-in-time adaptive intervention designed to enhance weight loss. Transl Behav Med. 2019. PMID 31602471. DOI 10.1093/tbm/ibz137
38. Forman EM, et al. OnTrack: development and feasibility of a smartphone app designed to predict and prevent dietary lapses. Transl Behav Med. 2019. PMID 29617911. DOI 10.1093/tbm/iby016
39. Tate DF, Jackvony EH, Wing RR. A randomized trial comparing human e-mail counseling, computer-automated tailored counseling, and no counseling in an Internet weight loss program. Arch Intern Med. 2006. PMID 16908795. DOI 10.1001/archinte.166.15.1620
40. Mohr DC, Cuijpers P, Lehman K. Supportive accountability: a model for providing human support to enhance adherence to eHealth interventions. J Med Internet Res. 2011. PMID 21393123. DOI 10.2196/jmir.1602
41. Domhardt M, et al. Internet- and mobile-based interventions for anxiety disorders: a meta-analytic review of intervention components. Depress Anxiety. 2019. PMID 30450811. DOI 10.1002/da.22860
42. Leung C, et al. The effects of nonclinician guidance on effectiveness and process outcomes in digital mental health interventions: SR and MA. J Med Internet Res. 2022. PMID 35511463. DOI 10.2196/36004
43. Patel ML, et al. Motivational interviewing in eHealth and telehealth interventions for weight loss: SR. Prev Med. 2019. PMID 31153917. DOI 10.1016/j.ypmed.2019.05.026
44. Singh B, et al. Systematic review and meta-analysis of the effectiveness of chatbots on lifestyle behaviours. NPJ Digit Med. 2023;6:118. PMID 37353578. DOI 10.1038/s41746-023-00856-1
45. Petkovic J, et al. Behavioural interventions delivered through interactive social media for health behaviour change, health outcomes, and health equity in the adult population. Cochrane Database Syst Rev. 2021. PMID 34057201. DOI 10.1002/14651858.CD012932.pub2
46. Patel MS, et al. Effect of a game-based intervention designed to enhance social incentives to increase physical activity among families: the BE FIT RCT. JAMA Intern Med. 2017. PMID 28973115. DOI 10.1001/jamainternmed.2017.3458
47. Kurtzman GW, et al. Social incentives and gamification to promote weight loss: the LOSE IT RCT. J Gen Intern Med. 2018. PMID 30003481. DOI 10.1007/s11606-018-4552-1
48. Patel MS, et al. Individual versus team-based financial incentives to increase physical activity: RCT. J Gen Intern Med. 2016. PMID 26976287. DOI 10.1007/s11606-016-3627-0
49. Krebs P, Prochaska JO, Rossi JS. A meta-analysis of computer-tailored interventions for health behavior change. Prev Med. 2010. PMID 20558196. DOI 10.1016/j.ypmed.2010.06.004
50. Morrison LG, et al. Optimizing engagement with Internet-based health behaviour change interventions: comparison of self-assessment with and without tailored feedback. Br J Health Psychol. 2014. PMID 24308806. DOI 10.1111/bjhp.12083
51. Mazeas A, et al. Evaluating the effectiveness of gamification on physical activity: SR and MA of RCTs. J Med Internet Res. 2022. PMID 34982715. DOI 10.2196/26779
52. Nishi SK, et al. Effect of digital health applications with or without gamification on physical activity and cardiometabolic risk factors: SR and MA of RCTs. EClinicalMedicine. 2024. PMID 39764571. DOI 10.1016/j.eclinm.2024.102798
53. Yu et al. Effectiveness of mHealth-based gamification interventions for improving physical activity in individuals with cardiovascular diseases: SR and MA of RCTs. JMIR Serious Games. 2025. PMID 39854099. DOI 10.2196/64410
54. Kim et al. Effects of gamification on behavioral change in education: a meta-analysis. Int J Environ Res Public Health. 2021. PMID 33805530. DOI 10.3390/ijerph18073550
55. Fanaroff AC, et al. Effect of gamification, financial incentives, or both to increase physical activity among patients at high risk of cardiovascular events: the BE ACTIVE RCT. Circulation. 2024. PMID 38583084. DOI 10.1161/CIRCULATIONAHA.124.069531
56. Agarwal AK, et al. Effect of gamification with and without financial incentives to increase physical activity among veterans with obesity or overweight: RCT. JAMA Netw Open. 2021. PMID 34241628. DOI 10.1001/jamanetworkopen.2021.16256
57. Patel MS, et al. Framing financial incentives to increase physical activity among overweight and obese adults: RCT. Ann Intern Med. 2016;164(6):385–94. PMID 26881417. DOI 10.7326/M15-1635
58. Chokshi NP, et al. Loss-framed financial incentives and personalized goal-setting to increase physical activity among ischemic heart disease patients using wearable devices: the ACTIVE REWARD RCT. J Am Heart Assoc. 2018. PMID 29899015. DOI 10.1161/JAHA.118.009173
59. Deci EL, Koestner R, Ryan RM. A meta-analytic review of experiments examining the effects of extrinsic rewards on intrinsic motivation. Psychol Bull. 1999;125(6):627–68. PMID 10589297. DOI 10.1037/0033-2909.125.6.627
60. Ntoumanis N, et al. A meta-analysis of self-determination theory-informed intervention studies in the health domain. Health Psychol Rev. 2021. PMID 31983293. DOI 10.1080/17437199.2020.1718529
61. Milkman KL, et al. Megastudies improve the impact of applied behavioural science. Nature. 2021. PMID 34880497. DOI 10.1038/s41586-021-04128-4
62. Dai H, Milkman KL, Riis J. Put your imperfections behind you: temporal landmarks spur goal initiation when they signal new beginnings. Psychol Sci. 2015;26(12):1927–36. PMID 26546079. DOI 10.1177/0956797615605818
63. [web] Dai H, Milkman KL, Riis J. The fresh start effect: temporal landmarks motivate aspirational behavior. Management Science. 2014;60(10):2563–82. DOI 10.1287/mnsc.2014.1901. PDF: https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf (described from web-search summary; not opened)
64. [web] Silverman J, Barasch A. On or off track: how (broken) streaks affect consumer decisions. J Consum Res. 2023;49(6):1095–1117. DOI 10.1093/jcr/ucac029. Summaries: https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions ; https://udel.edu/udaily/2024/march/power-of-streaks-motivation-jackie-silverman
65. Mooney JP, et al. The abstinence violation effect and very low calorie diet success. Addict Behav. 1992. PMID 1502966. DOI 10.1016/0306-4603(92)90038-w
66. Randle M, et al. A systematic review of ecological momentary assessment studies of appetite and affect in the experience of temptations and lapses during weight loss dieting. Obes Rev. 2023. PMID 37393517. DOI 10.1111/obr.13596
67. Carels RA, et al. Ecological momentary assessment of temptation and lapse in dieting. Eat Behav. 2001. PMID 15001025. DOI 10.1016/s1471-0153(01)00037-x
68. Beleigoli AM, et al. Web-based digital health interventions for weight loss and lifestyle habit changes in overweight and obese adults: SR and MA. J Med Internet Res. 2019. PMID 30622090. DOI 10.2196/jmir.9609
69. Vasiloglou MF, et al. Key features of engagement strategies in nutrition apps for adults: scoping review. JMIR Mhealth Uhealth. 2026. PMID 42119138. DOI 10.2196/82276 (59 studies; push notifications the most common strategy, 49%; only 31% defined engagement)
70. [web] Duolingo engineering/product blog: "How streaks keep Duolingo learners committed" (https://making.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals) and "Improving the streak" (https://blog.duolingo.com/improving-the-streak). Industry, accessed via web search Dec 2026.
71. [web] App retention benchmarks: UXCam (https://uxcam.com/blog/mobile-app-retention-benchmarks/), Braze (https://www.braze.com/resources/articles/mobile-app-retention), Adjust (https://www.adjust.com/blog/what-makes-a-good-retention-rate/), Business of Apps (https://businessofapps.com/data/health-fitness-app-benchmarks). Industry data via web-search summaries, Dec 2026.
72. [web] EU Digital Fairness Act: European Commission news, "Making your online experience fairer", 11 Nov 2026 (https://commission.europa.eu/news-and-media/news/making-your-online-experience-fairer-2026-11-11_en; seen via web search, not opened); ghacks.net coverage 11 Nov 2026 (https://www.ghacks.net/2026/11/11/eu-proposes-digital-fairness-act-to-ban-dark-patterns-and-let-users-turn-off-streaks-and-autoplay/); European Parliament Legislative Train (https://www.europarl.europa.eu/legislative-train/theme-protecting-our-democracy-upholding-our-values/file-digital-fairness-act); Osborne Clarke (https://www.osborneclarke.com/insights/digital-fairness-act-unpacked-addictive-design); EDRi (https://edri.org/our-work/the-eu-promises-digital-fairness-but-still-wants-users-to-do-the-work/); Pinsent Masons (https://www.pinsentmasons.com/out-law/analysis/digital-fairness-act-addictive-design-dark-patterns-crosshairs). Accessed via web search Dec 2026.
73. Winter N, et al. Engagement strategies to improve adherence and retention in web-based mindfulness programs: SR. J Med Internet Res. 2022. PMID 35019851. DOI 10.2196/30026 (reminders the most common strategy; facilitator-led components linked to higher retention; mean compliance 56%)
74. Suleiman-Martos N, et al. Gamification for the improvement of diet, nutritional habits, and body composition in children and adolescents: SR and MA. Nutrients. 2021. PMID 34371989. DOI 10.3390/nu13072478
75. Wang et al. Effectiveness of gamification interventions to improve physical activity and sedentary behavior in children and adolescents: SR and MA. JMIR Serious Games. 2025. PMID 40966596. DOI 10.2196/68151
76. Schlicht JA, van Woudenberg TJ, Blok DJ, Simoski B, Buijzen M. The effect of AI-based linguistically tailored health messages on plant-based lunch choices of adolescents: a randomised controlled trial. Appetite. 2027;228:108773 (epub Sept 2026). PMID 42692370. DOI 10.1016/j.appet.2026.108773 (added at fact-check)

Also cited inline (methods only): Qian T, et al. Linear mixed models with endogenous covariates (MRT analysis). Stat Sci. 2020. PMID 33132496. DOI 10.1214/19-sts720. Zheng et al. Feasibility of the "LvL UP" pilot SMART. Int J Behav Nutr Phys Act. 2026. PMID 41485014. DOI 10.1186/s12966-025-01869-7.

Cross-references to area 09: Samdal 2017 (PMID 28351367, DOI 10.1186/s12966-017-0494-y), Harvey 2019 (PMID 30801989, DOI 10.1002/oby.22382; note the 2.4 vs 1.6 figure is journal-page log-ins per day, not eating occasions), Singh 2024 (PMID 39685110, DOI 10.3390/healthcare12232488) were re-retrieved via PubMed at fact-check. Lally P, van Jaarsveld C, Potts H, Wardle J. How are habits formed: modelling habit formation in the real world. Eur J Soc Psychol. 2010;40(6):998–1009. DOI 10.1002/ejsp.674 (not in PubMed; details confirmed via UCL/BPS summaries found by web search). SCOFF and ED safety items not re-checked here.

---

## Fact-check log

Independent fact-check, 15 Dec 2026. Method: every PMID in the References (refs 1–62, 65–69, 73–75, Qian 2020, Zheng 2026, and area-09 items Samdal, Harvey, Singh) was re-retrieved with PubMed metadata (title, authors, year, journal, DOI, abstract) and each claim was checked against the abstract. Web items (refs 63, 64, 70, 71, 72, Lally 2010) were re-checked by web search; direct page fetches failed (colorado.edu and academic.oup.com do not resolve from this machine), so web items stay graded C or marked [web].

**Existence and identifiers.** All 75 numbered references plus Qian 2020 and Zheng 2026 exist. PMID, DOI, first author, year and journal matched in every case. No fabricated reference was found. DOI added for ref 63; full citation and DOI added for Lally 2010.

**Corrections made (claim did not match the source, or overclaimed):**
1. Künzler 2019 [32]: "F1 up to 77%" was wrong. The source reports up to a 77% *increase* in F1 over a biased random classifier. Fixed.
2. Alkhaldi 2016 [28]: "new content" and "sent shortly after starting" were presented as review findings. They come from one small included study. Fixed, and downgraded to C (the pooled RR 1.27 is now graded B, low certainty, not A−).
3. Auto-taper rule (S3): the claim that "habit has formed" after 2 weeks of 5/7 logging misused Lally 2010 (median 66 days, range 18–254) and Singh 2024 (medians 59–66 days, individual range 4–335). Rewritten as a reversible reduction, not "habit formed". This is the "21-days"-type overclaim the check looked for.
4. Streaks [64]: "repair removes most of the harm" overclaimed. The abstract says the effect is "attenuated". Fixed, and the summary now says these are consumer-behaviour experiments.
5. Gamification [51]: "effects fade after it stops" left out that the authors read the follow-up g = 0.15 as persistence. Added. Children meta-analysis [75]: the small BMI effect was added. CVD meta-analysis [53] (6 RCTs) downgraded to A−/B.
6. ACTIVE REWARD [58]: the file implied all incentive effects vanish after incentives end. This trial kept +1,154 steps over an 8-week follow-up. Added to S13 and the "does not work" table.
7. Deci 1999 [59]: the effect-size range was attached to the wrong reward categories. It now gives d for engagement-, completion- and performance-contingent rewards, and notes that the literature is contested.
8. EU DFA [72]: the file was out of date ("consultation and draft"). The Commission adopted the proposal on 11 Nov 2026 (Commission news page, via web search). Default-off for push notifications is not confirmed. Updated in Summary, S3, S4 and Unverified.
9. Duolingo [70]: "+14% (relative)" was not supported, because the source does not say whether it is relative or absolute. Fixed. The LinkedIn "+0.38% DAU" figure is flagged "do not use".
10. Industry benchmarks [71]: the "Airship 13.1%" figure could not be re-found and was removed from use. The Adjust 2022 figure (7%) was added.
11. Fresh start [62, 63]: downgraded from B/C to C. The evidence is archival correlations plus lab *intentions*, with no health-app RCT. No failed replication was found, but a "dark side" working paper (anticipatory slack) was noted. S5's overall grade is now split: B for return-rewards (megastudy), C for fresh-start framing.
12. Tailoring (S1): "Overall grade A for tailored feedback" conflated behaviour-change efficacy (Krebs [49]: A) with retention (one partial-factorial trial [50]: B). Split.
13. JITAI [33]: "inflated by weak designs" was the file's own judgement and contradicted the authors' sensitivity analyses for [33]. Reworded. The point now applies clearly only to [34], which is all pre–post.
14. Smaller precision fixes: Pratap payment effect came from 1 study; Drink Less notification time (11 am in [8], 8 pm in [25]); WRAP [24] effect sizes described as small, per the authors; Mooney [65] sample sizes and grade C; HeartSteps n = 44, plus the note that Drink Less showed no significant decay [25]; Carter [11] n = 128; LOSE IT control arm also lost weight; Petkovic [45] small weight-loss effect added; Harvey 2019 figure clarified as journal log-ins, not eating occasions; Lally "missed day" claim graded C/B (single observational study).

**Added evidence:** Schlicht et al. 2026/2027 [76]. In this RCT (n = 587 adolescents), LLM linguistic tailoring of dietary messages added no behaviour benefit over non-tailored messages. It is relevant to Nouri's LLM plans and was the only LLM diet RCT found in a targeted PubMed search.

**Popular-idea check:** The file does not use "21 days to form a habit", ego depletion or priming. Gamification is presented as small and decaying rather than hyped, and this still holds after the check. The megastudy [61] correctly notes that only 8% of interventions lasted past the programme and that experts could not forecast winners, which is the right caution about nudges.

**Not checked:** full texts (abstracts only, except where noted); effect sizes inside Silverman & Barasch [64] and Dai 2014 [63]; DFA legal text.

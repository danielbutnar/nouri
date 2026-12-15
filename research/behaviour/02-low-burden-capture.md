# Capturing what really happened with minimal effort (incomplete logging, recall, bad days)

Scope: why food logging decays, how incomplete logs mislead, which low-burden capture methods keep accuracy acceptable (simplified/food-group logging, "same as usual", templates, partial logging, photo, voice, free text parsed by an LLM, barcode), 24-hour recall methods (AMPM, ASA24, Intake24) and a daily "how did yesterday go" recall, ecological momentary assessment (EMA) design, passive sensing (wearables, purchase data), conversational agents, and what to ask on a bad day vs a good day.

Builds on `research/areas/09-behaviour-safety-regulation.md` (cited below as **[09]**). That file already covers: self-monitoring + goal setting + feedback as the core engine, logging frequency (Harvey 2019: ≥5% losers logged ~2.4×/day vs 1.6×/day), app energy under-reporting (≈ −200 kcal/day), AI-photo accuracy (energy MAPE ~36% best case), barcode preference, ED safeguards, habit timing (median 66 days), weight-neutral language. Those points are not repeated here except as one-line pointers.

All sources were retrieved in this session (PubMed MCP and web search, December 2026). Numbers in [brackets] point to the References list. Grades: **A** = meta-analysis of RCTs; **B** = RCTs or strong consistent studies; **C** = observational, mechanistic, pilot, expert opinion, industry data. Each solution states whether its evidence comes from **nutrition/weight apps** or **other domains** (physical activity, mental health, substance use).

---

## Summary (the five things that matter most)

1. **Logging always decays, and the gaps are not random.** In two 6-month mHealth weight-loss RCTs fewer than half of participants were still tracking after week 10 [1]. Adherence is lowest Thursday–Sunday and in October–December, the same periods with the highest *recorded* intake [39]. Missing days may therefore be "worse" days; intake on unlogged days is unobserved, so this is an inference, not a measurement, but treating them as average days risks hiding what happened.
2. **The target should be "enough", not "everything".** Tracking at least 2 eating occasions per day was the best of 7 adherence definitions (R² = 0.27 for 6-month weight loss) [1]. In maintenance, ≥3 days/week of self-monitoring was associated with no regain and ≥5–6 days/week with continued loss [38]. Both are correlational secondary analyses; no trial has randomised people to these thresholds. Nouri should define success as "≥2 eating occasions on ≥3–5 days/week", not "every meal, every day".
3. **Simpler capture keeps people logging.** Logging only "red-zone" foods via a checklist: diet tracked on a median of 97% of days vs 49% for full Fitbit-app logging, with similar 3-month weight change (−3.3 vs −3.4 kg, reported descriptively; the 38-person pilot was not powered for weight) [2]. Voice logging produced 1.7× more logging events than typed logging in a small pilot [31]. Experts recommend abbreviated monitoring after 2 weeks of no logging [43].
4. **A short structured daily recall can fill gaps.** Interviewer-led multiple-pass 24-hour recalls (USDA AMPM) under-report energy by ~11% overall and <3% in normal-weight adults vs doubly labelled water [11]; online self-administered versions (Intake24, ASA24) were within 2–5% of observed intake in a feeding study [10]. Individual single days are noisy (Intake24 single-recall ICC 0.35 for energy) [8], so Nouri should use recall to fill gaps and estimate weekly patterns, not to judge a single day.
5. **On a bad day, ask for less, not more, and never make the gap a failure.** People describe relapse as emotional disengagement with guilt and shame, followed by avoiding the app; they ask for flexible goals, neutral language and "gentle re-entry" [5]. Abstinence-violation effects follow lapses and harm self-attitudes [57, 58]. A one-tap "rough day" capture, then a next-morning 60-second recall, is the design that fits this evidence (grade C for the design; components graded below).

---

## The problems, precisely

### P1. Logging burden and decline over time

| What goes wrong | How often / how big | Population, duration | Source |
|---|---|---|---|
| Diet tracking collapses within weeks | <50% still tracking after week 10 by every adherence definition tested | n = 124 adults, BMI ~35, two 6-month US mHealth RCTs (calorie app, Bite Counter, photo app) | [1] |
| App use fades to almost nothing | Median app time 32 min in month 1 → 0 min in month 9; median 117 self-monitoring entries over 9 months (IQR 451) | n = 1,826, NHS Digital Diabetes Prevention Programme, England, routine practice | [3] |
| Only a minority track consistently | 25% were "consistent trackers" (≥6/7 days in ≥75% of weeks) in a 12-week MyFitnessPal programme | n = 100 US adults, BMI 25–45 | [27] |
| Weekends are under-logged | Self-monitoring on 28% of weekdays vs 17% of weekend days over 6 months | n = 161, online behavioural programme, 92% women | [40] |
| Adherence varies by day and season, opposite to intake | Lowest adherence and highest recorded intake Thursday–Sunday; lowest adherence and highest intake October–December | n = 446 adults with obesity, 16-week programme with staggered start dates | [39] |
| Self-efficacy for tracking falls | Self-efficacy for tracking diet decreased over 12 weeks; early gains in it correlated with engagement (r = 0.57) and weight change (r = −0.35) | n = 100 (GoalTracker) | [29] |
| Few digital programmes reach high adherence | "Few interventions had digital self-monitoring engagement rates ≥75% of days" across 39 RCTs (67 digital arms); digital > paper in 21/34 comparisons | Adults with overweight/obesity, RCTs 2009–2019, ≥12 weeks | [25] |
| App beats paper and website, but still declines | Smartphone app: mean 92 days of diet recording vs 35 (website) and 29 (paper diary) over 6 months; self-monitoring declined over time in all groups | n = 128 UK adults with overweight, pilot RCT | [4] |
| Attrition is structural, not a trial artefact | "Law of attrition": a substantial share of users stop using any eHealth app; report usage half-life and survival curves rather than hide it | Conceptual paper | [60] |

**Mechanisms (from the evidence):**
- *Effort.* Detailed web-based tracking took an average 23.2 min/day in month 1, falling to 14.6 min/day in month 6 (n = 142, 24-week programme) [09: Harvey 2019; PMID 30801989]. Simplified checklists cut effort and roughly double the share of days tracked [2].
- *Early success predicts persistence.* Early responders (≥2% loss at 1 month, 36% of users) logged more from week 4 onward and 57% reached ≥5% loss vs 11% of early non-responders [28]. Four-month weight loss almost fully mediated 12-month weight loss (94.8%) in a military app trial; app-use frequency, logged calories and self-weighing frequency at 8 weeks predicted 4-month loss [42].
- *Emotion and avoidance.* Relapse is experienced as guilt, shame, identity threat, then avoidance of the app or devices; triggers include stress, grief, caregiving, shift work, festivals, travel [5]. People with high weight-related information avoidance logged weight on fewer days (β = −6.0, SE 2.0), whereas sugary-drink-related information avoidance was associated with *more* sugary-drink diary days (β = +6.4); so avoidance does not uniformly suppress logging (n = 127, secondary analysis) [44].
- *Context.* Weekend and holiday eating is less structured and less logged [39, 40].

### P2. Incomplete logs hide what happened

- **Missing ≠ average (probably).** The weekdays and months with the lowest logging adherence are also those with the highest *recorded* intake [39]. Lapse days carried more calories than non-lapse days, and individual lapses held ~230 kcal more than non-lapse eating occasions [33] (note: a lapse was defined as exceeding a calorie target, so part of this difference is definitional). Together these suggest data are "missing not at random", so a person-level average of logged days may over-state how well the week went. No study retrieved measured intake on the unlogged days themselves. (Grade C, observational inference.)
- **Brief momentary surveys miss lapses.** Six EMA prompts a day captured ~0.5 lapses/day vs ~1.6/day from full app logging, i.e. EMA under-counted lapses by ~69%; only app-measured lapses predicted weight change [33].
- **All self-report under-counts.** [09] covers app under-reporting (≈ −200 kcal/day). Image-based methods under-report by −179 kcal/day overall and −448 kcal/day vs doubly labelled water (13 studies, n = 606) [23].
- **Under-reporting rises with body weight.** AMPM recalls under-reported energy by 11% overall, <3% in normal weight, most in obesity [11].
- **Single days are noisy.** Intake24: single-recall ICC 0.35 for energy, 0.52 for pairs of recalls [8]; ASA24 averaged over 4 recalls had lower validity than a food-frequency questionnaire, and "an average of 3 days of measurement will not be sufficient for some important nutrients" [7].

### P3. Recall fades and is biased

- Interviewer-led multiple-pass recall reduces bias: AMPM classified ~78% of men and 74% of women as acceptable energy reporters vs doubly labelled water (n = 524, aged 30–69) [11].
- Self-administered online recall performs similarly. Intake24 under-reported energy by 25% vs total energy expenditure (95% LoA −73% to +68%) for one recall, "to the same extent as seen with interviewer-led 24-h recalls and estimated weight food diaries" (n = 98 UK adults 40–65) [8].
- In a controlled feeding crossover (n = 152, Australia), mean energy error vs observed intake was 5.4% (ASA24), 1.7% (Intake24), 1.3% (mobile food record analysed by a trained analyst) and 15.0% (image-assisted interviewer recall); only Intake24 reproduced the spread of intakes [10]. Note: feeding-study meals are simpler than real life.

### P4. Bad days

- Mood is associated with dietary lapses; abstinence-violation effects are more strongly tied to lapses than temptations, and coping responses distinguish temptations that do not become lapses (EMA, n = 37 postmenopausal women with obesity) [58].
- A systematic review of 10 EMA dieting studies: appetite and affect change in the moments before a lapse; negative abstinence-violation effects follow lapses and harm self-attitudes; coping during temptations prevents lapses [57].
- Weight-loss maintainers kept paying attention to intake and pre-planned for lapses; regainers "used relaxed dietary monitoring" (qualitative, n = 26, 5-year follow-up of WRAP) [36].
- Users want "compassionate, context-aware support", "partial engagement", "temporal resets" and "gentle reentry pathways" but found few such tools in apps (qualitative, n = 26 app users with ≥1 relapse) [5].

---

## Solutions ranked by evidence

Ranking reflects strength of evidence for Nouri's goal (sustained, honest capture), not novelty.

### S1. Define adherence as "≥2 eating occasions on ≥3 days/week" (stretch: ≥5) and reward coverage, not completeness

**What.** Replace "log every meal" with a coverage target: a day "counts" if ≥2 eating occasions are captured in any mode (photo, voice, tap, recall). Weekly goal: ≥3 counted days, stretch ≥5.

**How it works.** Lowers the ability bar (Fogg: behaviour happens when motivation, ability and a prompt converge [70]) while keeping the part of self-monitoring that predicts outcomes.

**Evidence.** Nutrition/weight apps. Days with ≥2 eating occasions tracked was the best of 7 adherence definitions (R² = 0.27 with 6-month weight loss; n = 91 completers) [1]. In 9-month maintenance (n = 74), ≥1–2 days/week was associated with regain, ≥3–4 days/week with stable weight, ≥5–6 days/week with further loss [38]. Consistent near-daily tracking: 54% vs 15% reached ≥5% loss at 6 months [27]. Noom data (n = 35,921, retrospective, industry-linked, survivor bias likely): dinner-input frequency was the strongest predictor of weight loss (OR 10.69) [66]. An older systematic review (22 studies) found the self-monitoring–weight-loss association consistent but rated the level of evidence weak because of methodological limitations [75]. **Grade B for the association between self-monitoring frequency and weight loss** (consistent, but correlational: people who are succeeding may log more); **grade C for the specific "≥2 occasions / ≥3 days" threshold as a target**, which has not been randomised [38].

**Works for / not.** Adults with overweight/obesity in weight-loss or maintenance programmes. Unknown for sport-performance users who need macro precision (they may need S8 detailed mode).

**Ethical risks.** Low. Avoid streak resets and "you broke your streak" messaging (see Backfires). For ED-risk users (see [09] R14–R16) use habit ticks only, no calorie coverage.

**Nouri implementation.**
- Data: per day, count of captured eating occasions (any mode), mode used, timestamp.
- Home screen ring: "This week: 4 of 5 days captured" (not a calorie ring). A day turns green at 2 occasions.
- Copy: "Two meals is enough for me to learn your week." Never "incomplete".
- Rule: IF a user reaches ≥3 counted days/week for 4 consecutive weeks THEN offer (not impose) the stretch goal of 5.

### S2. Offer a capture ladder and default to the lowest rung that serves the goal (simplified logging, templates, "same as usual", partial logging)

**What.** Five rungs, user can move any day:
1. *Day rating* (1 tap: "How did eating go today? good / OK / hard" (face icons) plus optional "rough day").
2. *Ticks*: a short checklist of food groups or user-chosen "watch foods" (e.g. sugary drinks, fast food, vegetables, fruit, sweets). Equivalent to the "red-zone foods" checklist [2].
3. *Quick meals*: "Same as usual breakfast", saved templates, repeat yesterday's lunch, favourites.
4. *Free capture*: photo, voice note or a typed sentence, parsed by the LLM pipeline (S5), with one confirmation step.
5. *Detailed*: barcode + portion entry, for users who want numbers (sport, specific targets), opt-in and ED-screened per [09].

**How it works.** Reduces ability barriers; preserves self-monitoring of the behaviours that matter most (energy-dense, less routine foods, which experts rank as the best target for abbreviated monitoring) [43].

**Evidence.**
- Simplified (red-zone checklist) vs detailed (Fitbit app): median days tracked 97% vs 49%; retention 92% overall; weight −3.3 vs −3.4 kg at 3 months (descriptive only, not powered); simplified arm met 12/12 feasibility benchmarks vs 9/12 (n = 38 racial/ethnic minority adults, pilot RCT) [2]. Nutrition/weight app. **Grade C–B** (small pilot RCT, consistent direction).
- Ignite factorial pilot (2⁴ design, n = 32, 10 weeks): easier vs harder goals for calories, steps, eating window and Red Zone Foods; only a harder calorie goal produced more weight loss (−2.3 kg, 95% CI −4.1 to −0.6); no main effect of the Red Zone Foods goal difficulty [74]. Pilot; note the harder-calorie-goal finding must not be applied to ED-risk users ([09] R14–R16). **C**.
- Calorie monitoring vs red-food monitoring in parents (n = 72 RCT): parent engagement and days meeting the dietary goal were associated with better parent diets; parent–child dietary associations were not moderated by monitoring type [6] (the abstract does not report a head-to-head comparison of the two monitoring arms on adherence or weight). **C** for this question (secondary analysis).
- Delphi of experts: three promising abbreviated approaches (self-weighing only; tracking only less-routine, energy-dense foods; fewer full-tracking days per week); switch to abbreviated monitoring after 2 weeks of no monitoring in strugglers or after 5–10% loss in successful users [43]. **C** (expert opinion).
- A 2×2×2 factorial trial (Spark, n = 176) testing which of diet, step and weight tracking are "active ingredients" has been run; results not found in PubMed at time of search [30]. Unverified.
- Templates/"same as usual": no trial found that isolates them. **C** (design inference from burden evidence). See Unverified.

**Works for / not.** Rungs 1–3 suit people who quit detailed logging, low health literacy (consistent trackers had higher health literacy [27]), and busy weeks. Rung 5 needed where numbers matter. Rung 3 is less accurate for people whose meals vary a lot.

**Ethical risks.** Labelling foods "red" can moralise food; use user-chosen "watch foods" and neutral names ("foods I'm keeping an eye on") [09: R18]. "Same as usual" can hide drift; periodically confirm templates (see below).

**Nouri implementation.**
- Onboarding asks: "How much effort do you want to put into tracking?" ([09] already lists this input) and maps to a default rung.
- Templates auto-suggested when a user logs a near-identical meal ≥3 times in 14 days: "Save as 'my usual breakfast'?"
- "Same as usual" button on the meal-slot card; one long-press to edit portion ("bigger / smaller / same").
- Every 4th use of a template, ask one check question: "Still the same as usual?" (keeps templates honest).
- Auto-downshift rule (from [43]): IF no capture for 14 days THEN on return offer rung 1–2 by default: "Want to keep it really light for a while?"
- Up-shift offer only after 4 weeks at ≥3 counted days/week, and never for users flagged by ED screen.

### S3. A 60–90-second "how did yesterday go" structured recall (light multiple-pass)

**What.** A morning card that reconstructs yesterday in passes borrowed from AMPM/ASA24: (1) quick list ("What did you eat or drink yesterday? Say it any way you like"), (2) forgotten-foods probe (drinks, snacks, sweets, alcohol, bites while cooking), (3) time and occasion, (4) detail only where it matters (portion of energy-dense items, drinks), (5) final review. ASA24's recall passes, per NCI documentation, are: meal-based quick list, meal-gap review, detail pass, final review, forgotten-foods probe, "last chance", and a usual-intake question (seven steps) [71].

**How it works.** Multiple prompts retrieve forgotten items and reduce omission bias; it fits people who will not log in the moment.

**Evidence.**
- AMPM vs doubly labelled water: −11% energy overall, <3% in normal weight, worse in obesity (n = 524) [11]. **B** (large validation study).
- Online self-administered recalls: Intake24 −25% single recall vs TEE, correlation 0.31–0.47; reliability ICC 0.35 (single) to 0.52 (pairs) [8]; feeding-study error 1.7% (Intake24) and 5.4% (ASA24) [10]. Interviewer-administered Intake24 had a median completion time of 13 min (IQR 10–18) in 29,113 South Asia Biobank adults [72]; during development, completion time almost halved from prototype to final system (n = 80, aged 11–24) [9]. **B**.
- ASA24 averaged recalls were less valid than an FFQ for several nutrients; 3 days not enough for some nutrients [7]. **B**.
- Nouri's 60–90-second version is not validated. Shortening passes will likely increase omissions. **C** for the short form.

**Works for / not.** Good for people who don't log in real time and for filling yesterday's gap. Less accurate in higher-BMI users [11]. Recall gets worse with delay; ask about yesterday, not last week.

**Ethical risks.** Can feel like interrogation on bad days; keep it skippable and short; never show "you forgot to log" language.

**Nouri implementation.**
- Trigger: at the user's chosen morning time IF yesterday has <2 captured occasions (S1). Otherwise skip (no recall needed on good days).
- Screen: one big microphone/text box: "Quick catch-up on yesterday: what did you eat and drink?" LLM parses into occasions; shows a timeline with gaps highlighted softly ("Anything between lunch and dinner?").
- Forgotten-foods chips: "drinks", "something sweet", "snack", "alcohol", "nothing else". One tap each.
- Detail pass only for items with high energy uncertainty (drinks, desserts, fried foods), consistent with [09] R11.
- Data stored with `source = recall`, `delay_hours`, `confidence` so estimates can weight it lower than real-time capture.

### S4. Photo capture with personalised prompts, as a first draft

**What.** Photo before eating (optionally after, for leftovers), AI drafts the items, user confirms. [09] R11–R13 covers AI accuracy; this section adds prompt design and adherence.

**Evidence.**
- Remote Food Photography Method: with *customised* prompts at personal meal times, energy error vs doubly labelled water was −270 ± 748 kcal/day (n.s., n = 16) vs −895 ± 770 kcal/day with standard prompts (n = 24); in a second study −152 ± 694 kcal/day (n = 50 free-living adults, 6 days) [21]. The customised arm also received *more* reminders, so personalised timing and reminder number are confounded. Nutrition assessment, not an app trial. **B−** (small DLW validation).
- Meta-analysis of image-based methods (13 studies, n = 606): −179 kcal/day overall, −448 kcal/day vs DLW (I² 89–95%); meta-regression suggested more under-reporting with longer assessment vs weighed records [23]. **B** (meta-analysis of heterogeneous validation studies, not RCTs; grade A in this scheme is reserved for meta-analyses of RCTs).
- Images reveal unreported foods, but under-estimate when users don't capture all foods before eating [24]. **B/C**.
- Children (caregiver-photographed): −222 kcal/day (−15.6%) vs DLW [22]. **C**.
- Adherence: the analysis pooling DIET Mobile and SMART (arms: calorie app, Bite Counter, calorie app, photo meal app) found fewer than half of participants tracking after week 10 by every definition [1]; photo logging was one of the pooled arms, so there is no sign it prevents decline (arm-level data not in the abstract). **C**.

**Ethical risks.** Photos are health data (GDPR special category per [09]); keep on device by default. Photo-before-eating can be intrusive in social settings; allow "describe instead".

**Nouri implementation.** Prompt times learned from the user's own capture history (first 7 days) rather than fixed 8:00/13:00/19:00 [21]; allow a quiet "missed photo? describe it" fallback; show results as ranges [09: R10].

### S5. Free-text and voice capture parsed by an LLM, with determinism checks

**What.** "Tell me what you ate" by voice or text (also via messaging), parsed into foods and portions; recurring descriptions mapped to cached, user-confirmed entries.

**Evidence.**
- Voice vs typed logging (pilot, n = 18, 28 days): voice arm had 1.7× more logging events (P = .03) and 1.5× more active days (P = .04); dropouts 1 vs 5 [31]. Nutrition app. **C** (tiny pilot).
- Daily SMS self-monitoring of behavioural goals (n = 50 women, 6 months): 49% average response adherence; 85% texted ≥2 days/week; −2.41 kg vs control (95% CI −5.22 to 0.39, n.s.) [55]. **C/B**.
- LLM pipeline audit (13,073 WhatsApp meals, 513 adults, rural Colombia, 2026): passed conventional internal-consistency checks yet failed reproducibility; energy ICC for recurring identical descriptions 0.71 (text only) and 0.53 (with photographs), none reaching 0.75; vision-stage artefact strings in 1.44% of photo records [54]. **C** (single audit, no reference standard).
- Varying-literacy dialysis patients could use a voice/visual diet app but struggled with the barcode scanner (n = 18, 6 weeks, 2012 hardware) [32]. **C**.

**Works for / not.** Voice suits people on the move, low literacy, older adults; less good in public. LLM parsing quality is untested for Romanian dishes ([09] Unverified).

**Ethical risks.** Hallucinated foods or portions; over-trust in numbers. Voice recordings are sensitive; transcribe and discard audio by default.

**Nouri implementation.**
- Cache: identical or near-identical user strings ("cafea cu lapte și un covrig") map to the user's last confirmed parse; the LLM is called only for new strings. This turns an ICC problem [54] into a deterministic lookup.
- Acceptance test before release and monthly: re-parse a fixed set of recurring strings; require energy ICC ≥0.75 (the threshold used in [54]); inspect the intermediate text from photos.
- Always show "Here's what I understood" with editable chips before saving.

### S6. Statistical estimation for missing days (impute honestly, show uncertainty)

**What.** Estimate what likely happened on unlogged days instead of ignoring them or treating them as average.

**How it works.** The NCI method separates the probability that a food is eaten on a day from the amount on consumption days (two-part model), and borrows strength from covariates such as an FFQ or person characteristics [65]. For Nouri: per person, model P(occasion/food group eaten | weekday, month, context) × amount, using that person's logged days plus recall days, optionally with a prior shifted toward higher intake on unlogged days, because low-adherence periods coincide with higher recorded intake [33, 39]. The size of any such shift is unknown (unlogged intake is unobserved) and should be estimated cautiously, e.g. from that user's recall-filled days.

**Evidence.** Method validated for population usual-intake distributions, not individual app users [65]. Missing-not-at-random pattern: [39] (n = 446), [33] (n = 104). **C** for application to individuals.

**Ethical risks.** Imputed numbers can look like accusations ("we think you ate 2,600 kcal Saturday"). Do not show imputed calories per day. Use them only for weekly trend estimates, labelled "estimate, includes days you didn't log".

**Nouri implementation.**
- Weekly summary: "Based on 4 logged days and 2 quick check-ins, your week was probably similar to last week; weekends look harder." No per-day imputed numbers.
- Confidence badge per week: high (≥5 counted days), medium (3–4), low (≤2). Advice from the rule engine requires ≥ medium.
- Where the user tracks weight, trend weight can sanity-check intake estimates (method not retrieved; see Unverified).

### S7. Smart prompting: personalised timing, few items, and just-in-time support (EMA/JITAI)

**What.** Prompts at the user's real eating times; very short check-ins (1–3 items); risk-time support (e.g. Thursday evenings, December).

**Evidence.**
- EMA compliance, across 477 articles (N = 677,536): average 6 prompts/day for 7 days, 79% compliance; number of prompts did not predict compliance or dropout; financial incentives raised compliance [15]. Similar pooled compliance: 81.9% in adult health EMA (I² > 90%; median protocol 7 days; in non-clinical datasets compliance *was* associated with prompts per day and items per prompt) [14], 75% in substance users [12], 79% in borderline personality disorder [13]. Other domains; mostly ~1-week observational research protocols, often with paid participants. **B** for short-term research compliance (meta-analyses of observational studies, not RCTs), **C** for months-long consumer app use. In weight loss, financial incentives for dietary self-monitoring have only been tested in a feasibility pilot (n = 93 across 3 cohorts) [56].
- More items per survey lowered EMA adherence (17 vs 8 questions) but improved lapse-prediction accuracy; no outcome difference (n = 121 RCT) [62]. Weight app. **B**.
- OnTrack JITAI (EMA + machine learning lapse prediction): 4.7% vs 2.6% weight loss vs WW alone, only in the subgroup on the more structured WW plan, a subgroup created by an unplanned mid-trial programme change (n = 181, 10 weeks) [63]; lapses were not associated with weekly weight loss overall [61]. **C** (no overall effect; post hoc subgroup).
- HeartSteps micro-randomised trial (n = 44, 6 weeks, physical activity): any suggestion raised 30-min steps by 66% initially, but the effect "diminished over time" [59]. Other domain. **B**.
- JITAI meta-analyses: g = 0.89 vs non-JITAI comparators (k = 21 of 33 studies, mixed designs) [50]; g = 0.77, but all 21 effect sizes were pre-post with no control group (592 participants) [52]; mental health between-group g = 0.15 (23 studies) [49]; substance use: mixed, 2 RCTs, no meta-analysis [51]. The best-controlled estimate [49] is small; the large effects come from weaker designs. **B** for a small effect in mental health, **C** for diet/weight.
- Personalised (customised) photo prompts reduced energy under-reporting vs standard prompts [21]. **B**.

**Ethical risks.** Notification fatigue and intrusion; lapse prediction can feel like surveillance; dark-pattern risk if prompts are tuned for app opens rather than user benefit. Cap prompts; let users set quiet hours; optimise prompts on capture coverage and user-rated helpfulness, not session time.

**Nouri implementation.**
- Max 3 capture prompts/day, at learned meal times; 1-tap answer from the notification ("Lunch: same as usual / photo / skip").
- Risk-time rule: IF user's coverage is historically lowest on a weekday or season [39] THEN offer a planning nudge the day before ("Weekends tend to be harder. Want to pick one thing to keep an eye on?"), not extra logging prompts.
- Decay rule: prompts that are ignored 5 times in a row at a given slot are paused for 7 days (respects the decaying effect in [59]).

### S8. Conversational agent ("talk to Nouri") for capture and coaching

**What.** A chat/voice coach that collects intake in conversation and gives feedback.

**Evidence.**
- Meta-analysis of 19 trials (RCTs, non-randomised and pre-post): fruit and vegetable intake SMD 0.59 (95% CI 0.25–0.93); total physical activity SMD 0.28; 74% of trials low quality; text-based and AI chatbots outperformed voice chatbots for fruit and vegetable intake [17]. **B−/C** (meta-analysis, but 74% low-quality trials and mixed randomised/non-randomised/pre-post designs).
- Weight management: 8 studies (3 RCTs); only 3 showed weight loss (1.3–2.4 kg at 12–15 weeks); overall quality low [18]. AI chatbots for activity/diet/weight: 9 studies; diet and weight evidence limited [19]. Dietary behaviour CAs: 10 studies, gains in fruit/vegetables and Mediterranean adherence in some; "high attrition" [20]. Diabetes chatbots: blood glucose improved vs baseline (MD 0.30, 95% CI 0.04–0.55; pre-post, the abstract does not specify HbA1c), no weight effect; 1 RCT in 25 studies [16]. **B–C**.
- Engagement barriers in a GPT-3.5 nutrition chatbot in an RCT for high-risk pregnant women: low initial engagement; barriers were low perceived need, low tech self-efficacy and competing priorities [73]. **C**.
- Feedback in self-monitoring: physical activity interventions with feedback beat those without (d = 0.73); for diet and weight, not enough comparable trials; human vs algorithm feedback mixed [41]. **B** for PA, **C** for diet.
- Health-coach support linked to features raised engagement with those features in the NHS DDPP [3]. **C**.

**Ethical risks.** Hallucinated advice, false empathy, anthropomorphism increasing dependence; must disclose AI ([09] R22); must not give ED-risk users calorie targets; never guilt.

**Nouri implementation.** Chat is one capture channel among others, not the only one; it opens with one question, accepts "not today", logs what's said, and ends. Rule-engine outputs (sourced rules) are what the chat says about nutrition; the LLM phrases, does not decide.

### S9. Passive and semi-passive capture (wearables, timestamps, purchase data)

**Evidence.**
- Wearable eating detection: 40 in-field studies, mostly accelerometer-based, very heterogeneous metrics; not standardised [45]. Expert workshop: image, eating-action and biochemical sensing all face major validity and burden barriers [46]. Sensor-guided image review cut images needing review by 85–93% [47]. **C**.
- Bite Counter as the *only* self-monitoring tool: −3.0 kg vs −6.8 kg with a calorie app at 6 months (n = 81), although days tracked did not differ significantly (68 vs 91 days, P = 0.09) [53]. **B** (RCT) — passive counting alone was inferior.
- Timestamped photo logging revealed eating windows >14.75 h in half of adults and weekday/weekend "metabolic jetlag" [68]. **C** for capture value (meal timing is cheap to capture accurately).
- Purchase data: household purchases vs individual consumption differed most for meat, beans, roots and fruit; relative energy contribution matched consumption better than absolute weights (Brazil national survey) [64]. Receipt-text NLP can map items to food groups (construct validity only, ~190 million transactions) [48]. **C**.

**Ethical risks.** Surveillance creep; purchase data reveals household members' food and income; consent per source; never infer individual intake from household receipts without saying so.

**Nouri implementation.** Use passive data as context, not as the log: meal timing from photo/message timestamps; optional supermarket receipt photo → "this week's shopping" food-group profile, shown as household-level. No wrist-based "calorie intake" estimates.

### S10. Bad-day protocol: ask for less, protect re-entry

**What.** On a bad day the person should be asked for the minimum that keeps the thread (a day rating, optional one-word context) and offered support, not data entry. On a good day, ask for a bit more (one detail, one reflection).

**Evidence.** Qualitative and EMA studies (grade **C**): relapse experienced as emotional disengagement, guilt and avoidance; users want neutral language, partial engagement and gentle re-entry [5]; abstinence-violation effects follow lapses [57, 58]; coping responses distinguish temptations from lapses [58]; maintainers plan for lapses [36]; information avoidance reduces weight logging [44]; early self-efficacy for tracking drives engagement [29]. Supported indirectly by the simplified-logging results [2] and expert advice to downshift after gaps [43].

**What to ask on a bad day (detected by: user taps "rough day", low mood check-in, or ≥2 days with no capture):**
1. "Rough day? You don't need to log anything. Want to just tap how it went?" (good / OK / hard)
2. Optional: "Anything going on?" chips: stress, tired, busy, social event, travel, unwell, "rather not say".
3. Optional: "One thing that would help tomorrow?" (pick from 3 small actions, e.g. "pack a snack", "water bottle", "nothing, just rest").
4. Next morning, only if the user agreed: the 60-second recall (S3), framed as "fill in the picture, no judgement".

**What to ask on a good day:** capture as usual; one optional reflection ("What made today work?") stored for later reuse as the person's own coping list (relapse-prevention technique; source of the content is the user).

**After a gap (≥3 days):** "Welcome back. Want to start fresh from today?" — no backlog request, no streak-loss message; offer rung 1–2 for a week [43].

**Ethical risks.** Mood detection must not trigger diet advice; bad-day flow must route to safety content if ED red flags are present ([09] Red flags). No guilt copy, no loss-framing.

---

## What does NOT work or backfires

| Approach | Evidence | Grade |
|---|---|---|
| Passive bite counting as the sole self-monitoring tool | Less weight loss than a calorie app (−3.0 vs −6.8 kg, 6 months) [53] | B |
| Delaying diet tracking (weight first, diet added at week 4) to "ease in" | No weight benefit vs simultaneous or diet-only (−2.7 vs −2.8 vs −2.4 kg); diet tracked a median 1.9 days/week once begun vs 5.3 in simultaneous, but the authors report engagement did not differ significantly between arms [26]. So: no benefit shown, harm not shown | B for "no benefit" (one RCT, n = 105) |
| Long momentary surveys | 17-item EMA lowered adherence vs 8 items; no outcome gain [62] | B |
| Relying on EMA alone to measure lapses | Under-counted lapses by ~69% vs app logging [33] | C |
| Standard (non-personalised) photo prompts | −895 kcal/day error vs −270 with customised prompts (n = 24 vs 16; customised arm also got more reminders) [21] | B− |
| Image-assisted *interviewer* recall | 15% energy under-estimate vs 1–5% for other methods in feeding study [10] | B |
| Treating internal consistency as proof of LLM parsing quality | Pipeline passed consistency checks but energy ICC <0.75 on repeats [54] | C |
| Self-monitoring + remote feedback for weight-loss *maintenance* without more support | NULevel RCT (n = 288, 12 months): no weight difference (+1.8 kg both arms) despite more self-weighing [35] | B |
| Voice-only chatbots for diet change | Less effective than text/AI chatbots for fruit/veg intake (subgroup analysis) [17] | C |
| Single-day judgements from one recall | ICC 0.35 for energy [8]; 3 days insufficient for some nutrients [7] | B |
| Streak resets, "you missed a day" guilt | No direct trial retrieved; mechanism: abstinence-violation effect after lapses [57, 58], avoidance after guilt [5]; habit formation is not reset by a single missed day [09: Lally] | C |

---

## Measures (how Nouri knows it's working)

| Metric | Definition | Target / alert threshold | Basis |
|---|---|---|---|
| Counted days | Days with ≥2 captured eating occasions (any mode) | ≥3/week = OK; ≥5/week = strong; <3 for 2 weeks → offer downshift | [1, 38, 43] |
| Weekly coverage curve | % of active users with ≥3 counted days by week since signup | Week 10 ≥50% (beats the <50% seen in trials [1]); report usage half-life [60] | [1, 60] |
| Weekend gap ratio | Weekend counted-day rate ÷ weekday rate | ≥0.8; <0.6 → weekend-specific nudge | [39, 40] |
| Re-entry rate | % of users with a ≥3-day gap who capture again within 7 days | Track; aim upward release-to-release | [5, 43] |
| Recall time | Median seconds to complete "yesterday" card | ≤90 s; >180 s → simplify | [8, 72] |
| Recall uptake | % of eligible mornings with recall completed | Track; if <30% test timing | — |
| Mode mix | Share of captures by rung (tap/ticks/template/free/detailed) | No target; watch for detailed-only users dropping off | [2] |
| Parse reproducibility | ICC of energy for repeated identical strings | ≥0.75, else block release | [54] |
| Parse edit rate | % of parsed items the user edits | Track; spikes flag model/regression or new cuisine | — |
| Template staleness | % of "same as usual" confirmations answered "changed" | >30% → prompt template review | — |
| Early tracking self-efficacy | 1-item "How confident are you that you can keep tracking?" at days 3 and 30 | Falling score → offer lower rung | [29] |
| Prompt fatigue | Ignored prompts per slot | 5 in a row → pause slot 7 days | [59] |
| Bad-day flow use | % of rough-day taps followed by capture within 3 days | Track; should be ≥ baseline re-entry | [5] |
| Estimate confidence | Weeks rated high/medium/low coverage | Rule-engine advice only on ≥medium | [7, 8] |
| Outcome link | Correlation of counted days with the user's goal metric (weight trend, energy, performance) | Re-check quarterly | [1, 27] |
| Harm check | ED red flags ([09]) among users in detailed mode | Any → safety flow | [09] |

---

## Experiments Nouri could run on itself (n-of-1 / micro-randomised)

1. **Micro-randomised prompt timing (MRT).** At each meal slot, randomise: no prompt / fixed-time prompt / learned-time prompt. Proximal outcome: capture of that occasion within 2 h. Expect decay of effect over weeks [59]; estimate it. Ethics: cap total prompts at 3/day.
2. **Morning vs evening recall.** Randomise day-by-day whether the catch-up card appears at night (same-day) or next morning. Outcomes: completion, items reported, completion time. Tests recall-delay cost vs evening fatigue.
3. **Re-entry message MRT.** After a ≥3-day gap, randomise among (a) neutral "Welcome back", (b) "start fresh from today" + rung-1 default, (c) no message. Outcome: capture within 7 days. Supported by [5, 43].
4. **Capture-ladder factorial (optimisation-style, like Spark [30]).** New users randomised 2×2: templates on/off × voice capture on/off. Outcome: counted days at weeks 4 and 12.
5. **Simplified vs detailed n-of-1 for willing users.** Alternate 2-week blocks of ticks-only vs detailed logging (ABAB). Outcomes: counted days, self-rated burden, weight trend or performance metric. Personal report at the end: "Here's what worked better for you." Exclude ED-flagged users from detailed blocks.
6. **Risk-day planning nudge.** On each user's historically weakest weekday, randomise (day-level) a planning nudge the evening before vs none. Outcome: counted day the next day. Based on [39].
7. **Parse cache vs fresh LLM parse.** A/B (by user) for recurring strings; outcomes: edit rate, user-rated trust, ICC [54].
8. **Recall forgotten-food chips on/off.** Day-level randomisation; outcome: items added in the probe pass vs completion time [11, 71].

Analysis: MRTs use centred, weighted least squares as in HeartSteps [59]; report proximal effects and decay over time. Pre-register decision rules (what result ships the feature).

---

## Unverified

- No trial isolates **meal templates / "same as usual"** effects on adherence or accuracy. Design inference only.
- A **60–90-second** light recall is not validated; accuracy vs full ASA24/Intake24 (median ~13 min interviewer-led in [72]) unknown.
- Intake24 "under 20 minutes" average completion time (project web page, Cambridge Intake24 general info PDF) could not be re-opened by the fact-checker; removed from the evidence text.
- **Spark** factorial trial results (which self-monitoring components matter) not found [30].
- Energy-balance back-calculation of intake from weight trend (e.g. dynamic models) was not retrieved; using weight to sanity-check intake is unverified here.
- Goldberg cut-offs for flagging implausible reported energy were not retrieved.
- LLM parsing accuracy for **Romanian** foods and Romanian-language voice input: no study found.
- Voice-logging advantage rests on one 18-person pilot [31].
- Purchase-receipt capture in Romania (receipt formats, retailer data access) not researched.
- ASA24 step list comes from web-search snippets of NCI pages (epi.grants.cancer.gov methodology page and the 2022 overview PDF); not opened directly [71].
- "Habit formation is not reset by a single missed day" relies on Lally 2010 as summarised in [09]; [09]'s own fact-check could not re-open Lally 2010.
- Fogg Behavior Model [70] is a design framework (verified via Fogg/Stanford pages through web search); it has no RCT validation as a whole model and is used here only as a design heuristic (grade C).
- The bad-day protocol (S10) is a design synthesis from qualitative/EMA evidence, not a tested intervention.
- Long-term (>3 months) EMA compliance in consumer apps: meta-analyses cover mostly ~1-week studies [14, 15].

---

## References

1. Turner-McGrievy GM, et al. Defining adherence to mobile dietary self-monitoring and assessing tracking over time: tracking at least two eating occasions per day is best marker of adherence within two different mobile health randomized weight loss interventions. J Acad Nutr Diet. 2019;119(9):1516-1524. PMID 31155473. DOI 10.1016/j.jand.2019.03.012
2. Patel ML, et al. Detailed versus simplified dietary self-monitoring in a digital weight loss intervention among racial and ethnic minority adults: fully remote, randomized pilot study. JMIR Form Res. 2022;6(12):e42191. PMID 36512404. DOI 10.2196/42191
3. Hawkes RE, et al. Engagement with a nationally-implemented digital behaviour change intervention: usage patterns over the 9-month duration of the NHS Digital Diabetes Prevention Programme. Internet Interv. 2023;33:100647. PMID 37502122. DOI 10.1016/j.invent.2023.100647
4. Carter MC, et al. Adherence to a smartphone application for weight loss compared to website and paper diary: pilot randomized controlled trial. J Med Internet Res. 2013;15(4):e32. PMID 23587561. DOI 10.2196/jmir.2283
5. Alhajri AS, et al. Dietary and exercise relapse management in mobile health apps for weight and glycemic control: descriptive qualitative study. JMIR Mhealth Uhealth. 2026;14:e94792. PMID 43044106. DOI 10.2196/94792
6. Nezami BT, et al. Parent and child dietary changes in a 6-month mobile-delivered weight loss intervention with tailored messaging for parents. Front Public Health. 2022;10:972109. PMID 36225761. DOI 10.3389/fpubh.2022.972109
7. Yuan C, et al. Relative validity of nutrient intakes assessed by questionnaire, 24-hour recalls, and diet records as compared with urinary recovery and plasma concentration biomarkers: findings for women. Am J Epidemiol. 2018;187(5):1051-1063. PMID 29036411. DOI 10.1093/aje/kwx328
8. Foster E, et al. Validity and reliability of an online self-report 24-h dietary recall method (Intake24): a doubly labelled water study and repeated-measures analysis. J Nutr Sci. 2019;8:e29. PMID 31501691. DOI 10.1017/jns.2019.20 (corrigendum PMID 32042408, DOI 10.1017/jns.2019.38)
9. Simpson E, et al. Iterative development of an online dietary recall tool: INTAKE24. Nutrients. 2017;9(2):118. PMID 28208763. DOI 10.3390/nu9020118
10. Whitton C, et al. Accuracy of energy and nutrient intake estimation versus observed intake using 4 technology-assisted dietary assessment methods: a randomized crossover feeding study. Am J Clin Nutr. 2024;120(1):196-210. PMID 38710447. DOI 10.1016/j.ajcnut.2024.04.030
11. Moshfegh AJ, et al. The US Department of Agriculture Automated Multiple-Pass Method reduces bias in the collection of energy intakes. Am J Clin Nutr. 2008;88(2):324-332. PMID 18689367. DOI 10.1093/ajcn/88.2.324
12. Jones A, et al. Compliance with ecological momentary assessment protocols in substance users: a meta-analysis. Addiction. 2019;114(4):609-619. PMID 30461120. DOI 10.1111/add.14503
13. Davanzo A, et al. Study features and response compliance in ecological momentary assessment research in borderline personality disorder: systematic review and meta-analysis. J Med Internet Res. 2023;25:e44853. PMID 36920466. DOI 10.2196/44853
14. Williams MT, et al. Compliance with mobile ecological momentary assessment of self-reported health-related behaviors and psychological constructs in adults: systematic review and meta-analysis. J Med Internet Res. 2021;23(3):e17023. PMID 33656451. DOI 10.2196/17023
15. Wrzus C, Neubauer AB. Ecological momentary assessment: a meta-analysis on designs, samples, and compliance across research fields. Assessment. 2023;30(3):825-846. PMID 35016567. DOI 10.1177/10731911211067538
16. Wu Y, et al. Application of chatbots to help patients self-manage diabetes: systematic review and meta-analysis. J Med Internet Res. 2024;26:e60380. PMID 39626235. DOI 10.2196/60380
17. Singh B, et al. Systematic review and meta-analysis of the effectiveness of chatbots on lifestyle behaviours. NPJ Digit Med. 2023;6(1):118. PMID 37353578. DOI 10.1038/s41746-023-00856-1
18. Noh E, et al. Conversational agents for body weight management: systematic review. J Med Internet Res. 2023;25:e42238. PMID 37234029. DOI 10.2196/42238
19. Oh YJ, et al. A systematic review of artificial intelligence chatbots for promoting physical activity, healthy diet, and weight loss. Int J Behav Nutr Phys Act. 2021;18(1):160. PMID 34895247. DOI 10.1186/s12966-021-01224-6
20. Amil S, et al. Interactive conversational agents to improve dietary behaviors for health promotion: mixed systematic review. J Med Internet Res. 2025;27:e78220. PMID 41328816. DOI 10.2196/78220
21. Martin CK, et al. Validity of the Remote Food Photography Method (RFPM) for estimating energy and nutrient intake in near real-time. Obesity. 2012;20(4):891-899. PMID 22134199. DOI 10.1038/oby.2011.344
22. Nicklas T, et al. Validity of the Remote Food Photography Method against doubly labeled water among minority preschoolers. Obesity. 2017;25(9):1633-1638. PMID 28758370. DOI 10.1002/oby.21931
23. Ho DKN, et al. Validity of image-based dietary assessment methods: a systematic review and meta-analysis. Clin Nutr. 2020;39(10):2945-2959. PMID 32839035. DOI 10.1016/j.clnu.2020.08.002
24. Gemming L, et al. Image-assisted dietary assessment: a systematic review of the evidence. J Acad Nutr Diet. 2015;115(1):64-77. PMID 25441955. DOI 10.1016/j.jand.2014.09.015
25. Patel ML, et al. Self-monitoring via digital health in weight loss interventions: a systematic review among adults with overweight or obesity. Obesity. 2021;29(3):478-499. PMID 33624440. DOI 10.1002/oby.23088
26. Patel ML, et al. Comparing self-monitoring strategies for weight loss in a smartphone app: randomized controlled trial. JMIR Mhealth Uhealth. 2019;7(2):e12209. PMID 30816851. DOI 10.2196/12209
27. Patel ML, et al. Consistent self-monitoring in a commercial app-based intervention for weight loss: results from a randomized trial. J Behav Med. 2020;43(3):391-401. PMID 31396820. DOI 10.1007/s10865-019-00091-8
28. Patel ML, et al. Early weight loss in a standalone mHealth intervention predicting treatment success. Obes Sci Pract. 2019;5(3):231-237. PMID 31275596. DOI 10.1002/osp4.329
29. Cleare AE, et al. Yes I can! Exploring the impact of self-efficacy in a digital weight loss intervention. Ann Behav Med. 2025;59(1). PMID 39673768. DOI 10.1093/abm/kaae085
30. Patel ML, et al. Optimizing self-monitoring in a digital weight loss intervention (Spark): protocol for a factorial randomized trial. JMIR Res Protoc. 2025;14:e75629. PMID 40986860. DOI 10.2196/75629
31. Chikwetu L, et al. Automated diet capture using voice alerts and speech recognition on smartphones: pilot usability and acceptability study. JMIR Form Res. 2023;7:e46659. PMID 37191989. DOI 10.2196/46659
32. Connelly K, et al. An offline mobile nutrition monitoring intervention for varying-literacy patients receiving hemodialysis: a pilot study examining usage and usability. J Am Med Inform Assoc. 2012;19(5):705-712. PMID 22582206. DOI 10.1136/amiajnl-2011-000732
33. Crochiere RJ, et al. Dietary self-monitoring versus ecological momentary assessment in measuring and characterizing dietary lapses. Appetite. 2026;227:108715. PMID 42425416. DOI 10.1016/j.appet.2026.108715
34. Chew HSJ, et al. The potential of artificial intelligence in enhancing adult weight loss: a scoping review. Public Health Nutr. 2021;24(8):1993-2020. PMID 33592164. DOI 10.1017/S1368980021000598
35. Sniehotta FF, et al. Behavioural intervention for weight loss maintenance versus standard weight advice in adults with obesity: a randomised controlled trial in the UK (NULevel Trial). PLoS Med. 2019;16(5):e1002793. PMID 31063507. DOI 10.1371/journal.pmed.1002793
36. Lawlor ER, et al. Cognitive and behavioural strategies employed to overcome "lapses" and prevent "relapse" among weight-loss maintainers and regainers: a qualitative study. Clin Obes. 2020;10(5):e12395. PMID 32767708. DOI 10.1111/cob.12395
37. Chew HSJ, et al. Effectiveness of an artificial intelligence-assisted app for improving eating behaviors: mixed methods evaluation. J Med Internet Res. 2024;26:e46036. PMID 38713909 (correction PMID 38848558). DOI 10.2196/46036
38. Arroyo KM, et al. Identification of minimum thresholds for dietary self-monitoring to promote weight-loss maintenance. Obesity. 2024;32(4):655-659. PMID 38529540. DOI 10.1002/oby.23994
39. Ross KM, et al. Within-week and within-year patterns in self-monitoring of dietary intake in adults with obesity participating in a behavioral weight loss program. Health Psychol Behav Med. 2025;13(1):2485476. PMID 40182625. DOI 10.1080/21642850.2025.2485476
40. Krukowski RA, et al. Patterns of success: online self-monitoring in a web-based behavioral weight control program. Health Psychol. 2013;32(2):164-170. PMID 22545978. DOI 10.1037/a0028135
41. Krukowski RA, Denton AH, König LM. Impact of feedback generation and presentation on self-monitoring behaviors, dietary intake, physical activity, and weight: a systematic review and meta-analysis. Int J Behav Nutr Phys Act. 2024;21(1):3. PMID 38178230 (correction PMID 38395892). DOI 10.1186/s12966-023-01555-6
42. Farage G, et al. Assessing the contribution of self-monitoring through a commercial weight loss app: mediation and predictive modeling study. JMIR Mhealth Uhealth. 2021;9(7):e18741. PMID 34259635. DOI 10.2196/18741
43. Krukowski RA, et al. Expert opinions on reducing dietary self-monitoring burden and maintaining efficacy in weight loss programs: a Delphi study. Obes Sci Pract. 2022;8(4):401-410. PMID 35949285. DOI 10.1002/osp4.586
44. Day KR, et al. Weight- and sugar-sweetened beverage-related information avoidance: implications for self-monitoring in a behavioral intervention. J Nutr Educ Behav. 2026;58(8):803-809. PMID 41995645. DOI 10.1016/j.jneb.2026.03.004
45. Bell BM, et al. Automatic, wearable-based, in-field eating detection approaches for public health research: a scoping review. NPJ Digit Med. 2020;3:38. PMID 32195373. DOI 10.1038/s41746-020-0246-2
46. Alshurafa N, et al. Counting bites with bits: expert workshop addressing calorie and macronutrient intake monitoring. J Med Internet Res. 2019;21(12):e14904. PMID 31799938. DOI 10.2196/14904
47. Ghosh T, et al. I2N: image to nutrients, a sensor guided semi-automated tool for annotation of images for nutrition analysis of eating episodes. Front Nutr. 2023;10:1191962. PMID 37575335. DOI 10.3389/fnut.2023.1191962
48. Tran LT, et al. An innovative method for monitoring food quality and the healthfulness of consumers' grocery purchases. Nutrients. 2017;9(5):457. PMID 28475153. DOI 10.3390/nu9050457
49. von Lützow U, et al. Effectiveness of just-in-time adaptive interventions for improving mental health and psychological well-being: a systematic review and meta-analysis. BMJ Ment Health. 2025;28(1). PMID 41027677. DOI 10.1136/bmjment-2025-301641
50. Wang L, Miller LC. Just-in-the-moment adaptive interventions (JITAI): a meta-analytical review. Health Commun. 2020;35(12):1531-1544. PMID 31488002. DOI 10.1080/10410236.2019.1652388
51. Perski O, et al. Technology-mediated just-in-time adaptive interventions (JITAIs) to reduce harmful substance use: a systematic review. Addiction. 2022;117(5):1220-1241. PMID 34514668. DOI 10.1111/add.15687
52. Xu Z, Smit E. Using a complexity science approach to evaluate the effectiveness of just-in-time adaptive interventions: a meta-analysis. Digit Health. 2023;9:20552076231183543. PMID 37521518. DOI 10.1177/20552076231183543
53. Turner-McGrievy GM, et al. The Dietary Intervention to Enhance Tracking with Mobile Devices (DIET Mobile) study: a 6-month randomized weight loss trial. Obesity. 2017;25(8):1336-1342. PMID 28600833. DOI 10.1002/oby.21889 (erratum PMID 29178582)
54. López Torres JF, et al. Internal consistency does not validate an LLM-assisted nutrition pipeline: a reference-standard-free forensic reliability audit of 13,073 free-text meal records. Nutrients. 2026;18(19):3233. PMID 42884684. DOI 10.3390/nu18193233
55. Steinberg DM, et al. Daily text messaging for weight control among racial and ethnic minority women: randomized controlled pilot study. J Med Internet Res. 2013;15(11):e244. PMID 24246427. DOI 10.2196/jmir.2844
56. Voils CI, et al. A randomized feasibility pilot trial of a financial incentives intervention for dietary self-monitoring and weight loss in adults with obesity. Transl Behav Med. 2021;11(4):954-969. PMID 33245118. DOI 10.1093/tbm/ibaa102
57. Randle M, et al. A systematic review of ecological momentary assessment studies of appetite and affect in the experience of temptations and lapses during weight loss dieting. Obes Rev. 2023;24(9):e13596. PMID 37393517. DOI 10.1111/obr.13596
58. Carels RA, et al. An ecological momentary assessment of relapse crises in dieting. J Consult Clin Psychol. 2004;72(2):341-348. PMID 15065966. DOI 10.1037/0022-006X.72.2.341
59. Klasnja P, et al. Efficacy of contextually tailored suggestions for physical activity: a micro-randomized optimization trial of HeartSteps. Ann Behav Med. 2019;53(6):573-582. PMID 30192907. DOI 10.1093/abm/kay067
60. Eysenbach G. The law of attrition. J Med Internet Res. 2005;7(1):e11. PMID 15829473. DOI 10.2196/jmir.7.1.e11
61. Goldstein SP, et al. Examination of the relationship between lapses and weight loss in a smartphone-based just-in-time adaptive intervention. Transl Behav Med. 2021;11(4):993-1005. PMID 33902112. DOI 10.1093/tbm/ibaa097
62. Goldstein SP, et al. Refining an algorithm-powered just-in-time adaptive weight control intervention: a randomized controlled trial evaluating model performance and behavioral outcomes. Health Informatics J. 2020;26(4):2315-2331. PMID 32026745. DOI 10.1177/1460458220902330
63. Forman EM, et al. Randomized controlled trial of OnTrack, a just-in-time adaptive intervention designed to enhance weight loss. Transl Behav Med. 2019;9(6):989-1001. PMID 31602471. DOI 10.1093/tbm/ibz137
64. de Oliveira DCRS, et al. Comparison between household food purchase and individual food consumption in Brazil. Public Health Nutr. 2019;22(5):841-847. PMID 30522532. DOI 10.1017/S1368980018002987
65. Tooze JA, et al. A new statistical method for estimating the usual intake of episodically consumed foods with application to their distribution. J Am Diet Assoc. 2006;106(10):1575-1587. PMID 17000190. DOI 10.1016/j.jada.2006.07.003
66. Chin SO, et al. Successful weight reduction and maintenance by using a smartphone application in those with overweight and obesity. Sci Rep. 2016;6:34563. PMID 27819345. DOI 10.1038/srep34563 (industry-linked retrospective data, Noom)
67. Paxton AE, et al. Starting the Conversation: performance of a brief dietary assessment and intervention tool for health professionals. Am J Prev Med. 2011;40(1):67-71. PMID 21146770. DOI 10.1016/j.amepre.2010.10.009
68. Gill S, Panda S. A smartphone app reveals erratic diurnal eating patterns in humans that can be modulated for health benefits. Cell Metab. 2015;22(5):789-798. PMID 26411343. DOI 10.1016/j.cmet.2015.09.005
69. Stansbury ML, et al. Describing transitions in adherence to physical activity self-monitoring and goal attainment in an online behavioral weight loss program. J Med Internet Res. 2022;24(1):e30673. PMID 35089159. DOI 10.2196/30673
70. Fogg BJ. Fogg Behavior Model (B = MAP). https://behaviormodel.org/ and https://behaviordesign.stanford.edu/resources/fogg-behavior-model (via web search, Dec 2026; behaviormodel.org not reachable for direct fetch); original: Fogg BJ, "A Behavior Model for Persuasive Design", Persuasive 2009.
71. National Cancer Institute. ASA24 respondent methodology, https://epi.grants.cancer.gov/asa24/respondent/methodology.html ; ASA24 overview (2022), https://epi.grants.cancer.gov/asa24/resources/asa24-overview-2022.pdf (content via web-search snippets, Dec 2026; not fetched directly).
72. Bhagtani D, Amoutzopoulos B, Steer T, et al. The adaptation, implementation, and performance evaluation of Intake24, a digital 24-h dietary recall tool for South Asian populations: the South Asia Biobank. Curr Dev Nutr. 2025;9(2):104543. PMID 39991134. PMCID PMC11847516. DOI 10.1016/j.cdnut.2025.104543
73. Macias-Navarro L, et al. A bilingual AI-based chatbot for nutrition education in a Food Is Medicine intervention for high-risk pregnant women: design and development study. JMIR Form Res. 2026;10:e85292. PMID 42066287. DOI 10.2196/85292
74. Patel ML, et al. Optimizing goal difficulty in a digital weight loss intervention: the Ignite pilot randomized trial. Obes Sci Pract. 2026;12(4):e70175. PMID 42473633. DOI 10.1002/osp4.70175
75. Burke LE, Wang J, Sevick MA. Self-monitoring in weight loss: a systematic review of the literature. J Am Diet Assoc. 2011;111(1):92-102. PMID 21185970. DOI 10.1016/j.jada.2010.10.008

Additional sources retrieved and used for context only: Turner-McGrievy GM et al. 2020, Digit Health, PMID 33294209, DOI 10.1177/2055207620976755 (elaboration predicted weight loss in DIET Mobile); Miller NA et al. 2023, Contemp Clin Trials, PMID 37080355, DOI 10.1016/j.cct.2023.107201 (protocol: sharing self-monitoring data with coach/group/family, 24-month factorial RCT); Whitton C et al. 2021, JMIR Res Protoc, PMID 34924357, DOI 10.2196/32891 (protocol of [10]).

Notes on use of [34], [37], [67], [69]: [34] (AI for weight loss scoping review: 66 studies, only 6 reported weight, 2.4–4.7%) and [37] (single-group, 1-week run-in of an AI photo + chatbot app in Southeast Asia; frequent meal skipping reported) support the statement that AI capture is under-tested; [67] (8-item "Starting the Conversation" screener, valid and change-sensitive) is a candidate model for the rung-2 food-group ticks; [69] shows adherence states can deteriorate within the first 2 months, supporting early support.

---

## Fact-check log

Independent fact-check, 15 Dec 2026. Tools: PubMed MCP (metadata/abstracts for all 68 PubMed-indexed references, plus full text of PMC11847516); web search for NCI ASA24, Fogg model and Intake24 web pages (behaviormodel.org and the Intake24 project site could not be fetched directly).

**Existence and bibliographic match.** All PMIDs/DOIs for [1]–[69] and [73] exist and match the stated authors, title, journal and year. No fabricated references found. Fixes:
1. [72] was a bundle of web pages read through search snippets. Replaced by the peer-reviewed source actually holding the numbers: Bhagtani D et al., Curr Dev Nutr 2025, PMID 39991134 (full text re-opened). The Intake24 "under 20 minutes" claim from the project page could not be re-opened and was moved to Unverified.
2. Completed missing volume/page details for [25], [27]–[33], [34], [35], [36], [37] (and added its published correction), [41] (correction noted).
3. [4] (Carter 2013) and [56] (Voils 2021) were listed but never cited. Both are real and relevant; they are now cited in P1 and S7 with their verified numbers.

**Claims corrected or downgraded.**
4. Mechanisms: "detailed tracking takes 15–23 min/day early on" misread Harvey 2019. Corrected to 23.2 min/day in month 1 falling to 14.6 min/day in month 6 (PMID 30801989).
5. Summary/S2: Patel 2022 [2] weight change was "the same". Corrected to "similar, reported descriptively; pilot not powered for weight".
6. Summary/P2/S6: "unlogged days are higher-intake days" was stated as fact. [39] shows low-adherence *periods* coincide with higher *recorded* intake; [33] defines lapses as exceeding a calorie target, so part of the ~230 kcal difference is definitional. Intake on unlogged days was never measured. Reworded as an inference (grade C). The S6 imputation prior is now optional and its size unknown.
7. S1 grade: split. B for the association between logging frequency and weight loss (correlational; reverse causation possible). C for the specific "≥2 occasions / ≥3 days" target. Added Burke 2011 [75] (22 studies: the association is consistent but the evidence level is weak). Flagged [66] Noom as retrospective, industry-linked and prone to survivor bias.
8. S4 [23] image-based meta-analysis: downgraded from A to B. It pools heterogeneous validation studies (I² 89–95%), not RCTs. Under this file's scheme, A is reserved for meta-analyses of RCTs.
9. S4/Backfires [21] RFPM: added the arm sizes (16 vs 24). The customised arm also got more reminders, so timing and reminder count are confounded. Downgraded to B−.
10. S7 EMA compliance: downgraded from "A–B" to B. These are meta-analyses of observational research protocols, mostly 1 week long and often paid. Added that Williams 2021 [14] *did* find compliance linked to prompts/day and items/prompt in non-clinical datasets. The original text implied prompt load never mattered.
11. S7 JITAI: Xu & Smit [52] used only pre-post effect sizes with no control group. This is now stated, and the large g values are flagged as coming from weak designs. The best-controlled estimate (g = 0.15, mental health [49]) is small. Diet/weight JITAI evidence is grade C.
12. S7 OnTrack [63]: the benefit appeared only in a subgroup created by an unplanned mid-trial programme change, with no overall effect. Downgraded from B/C to C.
13. S8 [16] diabetes chatbots: "HbA1c improved" changed to "blood glucose vs baseline (MD 0.30)". The abstract does not say HbA1c, and the comparison is pre-post. [17] downgraded from B to B−/C (74% low-quality, mixed designs). The voice-vs-text subgroup row in Backfires was downgraded to C.
14. S9 [53]: "despite similar days tracked" now gives the actual figures (68 vs 91 days, P = 0.09, not significant).
15. Backfires [26] "delaying diet tracking": the authors report engagement did *not* differ significantly between arms. The 1.9 vs 5.3 days/week medians are descriptive. Reworded to "no benefit shown, harm not shown".
16. P1 [44] information avoidance: added the opposite finding. Sugary-drink-related avoidance was linked to *more* sugary-drink logging. The original reported only the weight result. The unit "percentage points" was dropped because it was not stated in the abstract.
17. S2 [6]: the paper did not compare adherence or weight between monitoring arms. It only found that parent–child associations were not moderated by arm. Reworded.
18. S3 ASA24 [71]: "up to nine steps" was not supported. NCI documentation lists seven recall steps: quick list, meal-gap review, detail pass, final review, forgotten foods, last chance, usual intake. The forgotten-foods pass directly supports Nouri's design.
19. S3 Intake24: added that the 13-min median was interviewer-administered (n = 29,113). The "halved completion time" figure [9] came from a development sample of 80 people aged 11–24.

**Key evidence added.** [74] Ignite factorial pilot (2026, n = 32). There was no main effect of Red Zone Foods goal difficulty, and a harder calorie goal gave more weight loss. It is flagged as not applicable to ED-risk users. [75] Burke 2011 systematic review.

**Spark trial [30].** Re-searched PubMed (Dec 2026). Results are still not published; data collection ended June 2025. Remains in Unverified.

**Popular-idea check.** The file does not use "21 days", ego depletion, priming or gamification claims. The habit pointer correctly uses the 66-day *median* via [09]. "A missed day doesn't reset habit formation" depends on Lally 2010, which [09]'s fact-checker could not re-open, so it was added to Unverified. Fogg B=MAP is cited only as a design heuristic. The model itself has no RCT validation; this is noted in Unverified.

**Checked and found correct** (number, population, design): [1] R² 0.27, n = 124/91, <half tracking after week 10; [3] 32→0 min, 117 entries (IQR 451), n = 1,826; [5] n = 26, the themes listed; [7] 3 days insufficient; [8] −25%, LoA −73 to +68%, ICC 0.35/0.52, r 0.31–0.47; [10] 5.4/1.7/1.3/15.0%, n = 152; [11] −11%, <3%, 78%/74%, n = 524; [12] 75.06%; [13] 79%; [15] 477 articles, N = 677,536, 79%, incentives; [17] SMD 0.59/0.28, 19 trials, 74% low quality; [18] 8 studies, 3 RCTs, 1.3–2.4 kg; [19] 9 studies; [20] 10 studies, high attrition; [22] −222 kcal (−15.6%); [24] unreported foods / capture-before-eating caveat; [25] 39 RCTs, 67 arms, 21/34; [27] 25%, 54 vs 15%; [28] 36%, 57 vs 11%; [29] r 0.57/−0.35, tracking self-efficacy fell; [31] 1.7×, 1.5×, dropouts 1 vs 5, n = 18; [33] 1.6 vs 0.5 lapses/day, ~69%, ~230 kcal, n = 104; [35] +1.8 kg both arms, n = 288; [36] n = 26, maintainers vs regainers; [38] n = 74, thresholds; [39] n = 446, Thu–Sun, Oct–Dec; [40] 28% vs 17%, n = 161; [41] d = 0.73; [42] 94.8% mediation; [43] the three strategies, 2-week and 5–10% triggers; [45] 40 studies; [47] 85–93%; [48] ~190 million transactions; [49] g = 0.15; [50] g = 0.89; [54] ICC 0.71/0.53, 1.44%, 13,073 meals, 513 adults; [55] 49%, 85%, −2.41 kg (CI −5.22 to 0.39); [57] 10 studies; [58] n = 37; [59] 66% initial effect, decaying, n = 44; [60] usage half-life; [61] null lapse–weight association; [62] 17 vs 8 items, n = 121; [64] meat/beans/roots/fruit, relative energy; [65] two-part model; [67] 8-item STC; [68] >14.75 h in half the cohort; [69] early transitions; [73] GPT-3.5 Turbo, barriers.

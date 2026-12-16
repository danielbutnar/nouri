# Behaviour change, tracking safety and EU regulation

Scope: what makes people stick to a way of eating, which behaviour change techniques (BCTs) work in apps, how fast habits form, what personalisation really adds, how accurate food logging is (manual, barcode, photo/AI), the disordered-eating risk of tracking and how to guard against it, weight-stigma-free language, and the EU rules (MDR, MDCG 2019-11, AI Act, GDPR, claims rules, EHDS, Romania) that decide whether Nouri is a lifestyle app or a medical device.

All sources were retrieved in this session (PubMed or web search, December 2026). Numbers in [brackets] point to the References list. Legal texts could not be opened directly (EUR-Lex and the Commission health site were blocked from this machine); legal points rely on secondary copies (legislation.gov.uk, law-firm and regulator summaries). Where that matters, it is flagged.

---

## Summary

- **Adherence beats diet type.** In a 1-year RCT of Atkins, Zone, Weight Watchers and Ornish, weight loss tracked self-reported adherence (r = 0.60) but not diet type (r = 0.07) [1]. In DIETFITS (n = 609), healthy low-fat vs healthy low-carb differed by only 0.7 kg at 12 months, and neither genotype nor insulin secretion predicted who did better [2]. A network meta-analysis of 121 RCTs (n = 21,942) found low-carb and low-fat diets gave similar weight loss at 6 months (4.6 vs 4.4 kg vs usual diet) and that effects largely faded by 12 months [69]. Nouri should optimise for "what this person will keep doing", not for the "best" diet.
- **Self-monitoring plus goal setting plus feedback is the core engine.** Meta-regression of 48 RCTs: goal setting and self-monitoring of behaviour predicted effect at short and long term; feedback on outcomes and autonomy-supportive style predicted long-term effect [9]. Frequency of logging matters more than time spent: people losing ≥5% logged ~2.4 times/day vs 1.6 [11]; daily time needed fell from 23 to 15 min/day over 6 months [11].
- **Apps help a little, not a lot.** Pooled app RCTs: about −1.4 kg vs control in adults with overweight/obesity [5]. Cochrane 2024: at 12 months apps "may result in little to no difference" in weight (MD −2.5 kg, 95% CI −6.8 to 1.7; low certainty) and probably little to no difference in BMI (moderate certainty); at 24 months, MD +0.7 kg (moderate certainty, 1 study) [4]. Apps are a support tool; long-term change needs habits.
- **Habits take about 2 months on average, with huge spread.** Lally 2010: median 66 days to reach automaticity, range 18–254 days; missing a single day did not matter [15] (66 days is a median, as the 2024 meta-analysis lists it [16]; the original file said "mean"). A 2024 meta-analysis: medians 59–66 days, means 106–154 days, individual range 4–335 days [16]. One small RCT (n = 75) of habit-based programmes ("Ten Top Tips") reported clinically useful weight-loss maintenance, but the 12-month follow-up had no control group [17].
- **Personalisation adds something, but mostly from diet-based tailoring, not genes.** Food4Me (7 EU countries, n = 1269 completers): personalised advice beat generic advice, but adding phenotype or genotype did not add more [19]. Communicating DNA-based risk does not change behaviour [25]. Glucose-response-based diets (Weizmann, ZOE) show modest metabolic gains in trials run by the developers [23, 24]; the cohort studies that built the algorithms [21, 22] show large between-person variation but are not outcome trials.
- **All self-report under-counts.** Dietary record apps under-estimate energy by ~200 kcal/day vs reference methods; when app and reference used the same food-composition table the gap was only −57 kcal/day (95% CI −116 to 2) [26]. Self-reported energy should not be treated as true intake [27]. Photo/AI estimation in 2025–2026 studies: energy MAPE ~36% for the best general models, with systematic under-estimation of large portions [31]; results vary widely by dataset [30, 33, 36]. AI is fine for low-burden, approximate logging; not for insulin dosing or precise clinical targets.
- **Tracking is double-edged.** In adults with obesity in a structured programme, a 12-month RCT found no rise in eating-disorder symptoms with MyFitnessPal or daily weighing [42]. But in young people and people with eating-disorder risk, calorie and fitness tracking is associated with more restraint, eating concern and disordered behaviours [39, 41], and ~73% of MyFitnessPal users with a diagnosed ED felt it contributed to their illness [40]. A 2023 meta-analysis of 49 behavioural weight-management trials in adults (n = 6337) found eating-disorder scores fell on average (g = −0.27), but 0–6.5% of participants in 4 studies developed new symptoms [73]. Nouri needs screening, opt-in numbers, and hard stops.
- **Screening is feasible in-app.** SCOFF (5 yes/no items, cut-off ≥2): pooled sensitivity 84–86%, specificity 80–83% in adults [53, 54]; weaker in men, binge-eating disorder and community samples [53]. ESP (4 items) is an alternative [52]. Caveat: the USPSTF (2022) found the evidence insufficient to judge benefits vs harms of screening people without symptoms (I statement) [70]; in-app screening is a safety gate, not a proven health intervention.
- **Regulation turns on intended purpose and on claims.** Lifestyle/well-being software is not a medical device (MDR Recital 19, as quoted in secondary sources) [57, 58]. Software that gives information "used to take decisions with diagnosis or therapeutic purposes" is at least class IIa under Rule 11 [57]. Advice tailored to a diagnosed disease or to a medication (for example a potassium target for CKD, vitamin K pattern for warfarin) is the most likely trigger. A personal, unpublished tool is not "placed on the market", but if published, these features need either removal, a general-information framing, or CE marking.
- **Health data = GDPR special category.** Processing needs explicit consent under Art. 9(2)(a) [61]. Romania's age of digital consent is 16 [65]. Local-first storage and data minimisation reduce risk. Food-claim law forbids saying a food prevents, treats or cures disease (Reg. 1169/2011 Art. 7(3)) and bans claims about rate or amount of weight loss (Reg. 1924/2006 Art. 12) [62, 63].

---

## Recommendations

| # | Recommendation | Value / range + unit | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| R1 | Let the user choose the eating pattern they can keep; present diet types as roughly equivalent for weight. | Weight difference between major diet types ≈ 0–1 kg at 12 mo (DIETFITS 0.7 kg, 95% CI −0.2 to 1.6) | Adults with overweight, no diabetes (DIETFITS 18–50 y, BMI 28–40) | A: network meta-analysis of 121 RCTs (moderate certainty) plus DIETFITS; Dansinger is small (n = 160, adults with BMI 27–42 and CV risk factors) | [1, 2, 69] |
| R2 | Build around self-monitoring + goal setting + feedback on behaviour + action planning. | These are the most frequently used BCTs in app RCTs [5] and goal setting + self-monitoring predicted effect in meta-regression [9]; ≥8 BCTs associated with better outcomes in subgroup analysis | Adults with overweight/obesity | B: meta-regression across RCTs is observational at the between-study level; BCT-count finding not replicated in [6] | [5, 9] |
| R3 | Aim for frequent, short logging touches rather than long sessions. | Successful (≥5% loss) users logged ~2.4×/day vs 1.6×/day; ~15–23 min/day total | Adults in 24-week online weight programme (BMI ~36, 91% women) | B: single cohort within trial, consistent with older review | [10, 11] |
| R4 | Offer implementation intentions ("If it is 13:00 at work, then I eat the salad I packed"). Prefer "add healthy foods" goals over "avoid" goals. | d ≈ 0.33–0.51 for adding healthy foods; d ≈ 0.18–0.29 for cutting unhealthy foods | Adults (general and student samples) | A/B: several meta-analyses; effect larger in non-students and with specific if-then plans. Note: one meta-analysis found a moderate effect for reducing fat intake (d = 0.49), so "avoid" plans are not useless [14] | [12, 13, 14] |
| R5 | Do not have the app "check" or grade the user's plan; self-set plans worked better. | Plan checking by instructor reduced efficacy (meta-regression) | Adults | C: meta-regression moderator, single analysis | [13] |
| R6 | Set habit expectations at ~2 months, not 21 days; tell users a missed day does not reset progress. | Median 66 days (range 18–254); meta-analysis medians 59–66 days, means 106–154 days | Adults forming a daily health behaviour | B: one landmark cohort + small meta-analysis with high risk of bias | [15, 16] |
| R7 | Use a habit-based "small rules" layer (consistent cue, same time/place, morning preferred, user-chosen habit). | Ten Top Tips: −3.3 kg at 12 wk vs −0.4 kg waitlist; further −2.4 kg (95% CI −5.1 to 0.4) to 12 mo; 65% (28/43, both habit arms) ≥5% loss at 12 mo | Adults 18–75 with BMI ≥25 (mean 34.5) | C/B: one small RCT (n = 75); 12-month data uncontrolled (waitlist not followed); pilot and habit meta-analysis supportive | [16, 17, 18] |
| R8 | Personalise advice from the person's own diet log, goals and conditions. Do not sell genotype-based diets. | Food4Me: PN vs generic: −0.65 g/day salt, −1.14 %E saturated fat, +1.27 HEI points; no extra gain from phenotype/genotype | Healthy-ish European adults 18–79 | B: one large multi-country RCT (6 months) + narrative systematic review of 11 RCTs (no pooled estimate); DNA-risk meta-analysis null but low-quality studies (downgraded from A) | [19, 20, 25] |
| R9 | Treat glucose-response personalisation (CGM, microbiome) as optional and experimental. | PPT diet vs Mediterranean: time >140 mg/dL −1.3 vs −0.3 h/day; HbA1c −0.16 vs −0.08% (prediabetes). ZOE PDP: TG −0.13 mmol/L, LDL no change | Adults with prediabetes (Israel); US adults 41–70 | B: RCTs exist but are developer-run, modest effects, short | [21–24] |
| R10 | Show energy estimates as ranges, not exact numbers, and label all logged intake "estimated". | Apps under-estimate energy ≈ −202 kcal/day (95% CI −319 to −85) vs reference; −57 kcal/day when the same food table is used | Adults using diet-record apps (studies 2013–2019) | A: meta-analysis of validation studies | [26, 27] |
| R11 | Use AI photo logging only as a low-burden first draft; ask the user to confirm items and portion; ask extra questions for large portions, drinks and mixed dishes. | Best general LLMs in one study: energy MAPE ~36% [31]; another (preprint) found MAPE 52–90% across models [36]; under-estimation grows with portion size; drinks MAPE 312% (preprint); carbs within ±10 g in only 57% of meals (preprint) | Adults, mixed meals | B: several 2025–26 validation studies, consistent direction, varied methods | [30, 31, 33, 36] |
| R12 | Never use photo-AI carbs for insulin dosing. | Only 57% of meals within ±10 g carbohydrate | People with type 1 diabetes or on insulin | B: validation study (preprint, not peer reviewed) + consistent peer-reviewed data | [31, 36] |
| R13 | Prefer barcode/package data where available; packaged foods estimate better than plated meals. | Packaged images R² higher than meals in LLM study; energy R² up to 0.60 | All users | C: one comparative study | [33] |
| R14 | Screen before enabling calorie/macro targets and deficits. Use SCOFF (≥2 = positive) or ESP. | SCOFF sens 0.84–0.86, spec 0.80–0.83 in adults | Adults; less accurate in men and binge-eating disorder | Test accuracy A (two meta-analyses incl. USPSTF evidence review); benefit of screening unproven (USPSTF I statement) and SCOFF best validated in young women with AN/BN, so the gate itself is C | [51–54, 70] |
| R15 | Numbers are opt-in. Default to a "food-quality / habits" view with calories hidden; allow a permanent "hide numbers" mode. | — | Everyone; mandatory for minors, positive screen, ED history | C: consensus/expert opinion plus association studies | [39–41, 48] |
| R16 | No calorie deficit, no weight-loss target, no daily weighing prompt for: minors, BMI <18.5, pregnancy/breastfeeding, positive ED screen, past or current ED. | Hard rule | As listed | C: product safety rule. Based on AAP 2016 clinical report, ED-risk consensus and prospective self-weighing data in young adults. Note AAP 2023 guideline does support supervised intensive treatment (incl. weight goals) for youth with obesity; this rule applies to an unsupervised consumer app only | [45, 48, 49, 71] |
| R17 | In adults with obesity who choose weight loss and screen negative, self-monitoring and weighing are acceptable. | No change in EDE-Q global score at 12 mo vs control | Adults BMI ≥27 in structured programme | B: one RCT n = 250 plus 2023 meta-analysis of 49 adult weight-management trials (ED scores fell, g = −0.27; 0–6.5% new symptoms in a subset) [73]; SNAP RCT in young adults BMI 21–30 used frequent self-weighing and reduced weight gain [72] | [42, 72, 73] |
| R18 | Use weight-neutral, non-moralising, person-first language ("higher weight", "your weight", not "obese", "good/bad food", "cheat"). | — | All users | C: international consensus statement (modified Delphi) [55] + survey of UK trainee health professionals (not patients) [56]. Preferred terms are contested: person-first "person with obesity" vs. weight-neutral "higher weight"; let the user choose | [55, 56] |
| R19 | Frame advice around health behaviours, not weight; favour flexibility over rigid plans. | Strategies rated most likely to raise ED risk: weight focus, prescriptive diets, calorie counting | Adults in weight programmes | C: Delphi-style consensus (n = 87) | [48, 49] |
| R20 | Stay a lifestyle/well-being product unless you are ready for MDR: no diagnosis, no dose calculation, no disease-specific therapeutic targets presented as treatment. | Rule 11: decision-support software ≥ class IIa | Any published version | Law is binding; its application to Nouri features is interpretation (C). Rule 11 wording confirmed in MDCG 2019-11 Rev.1 §4.2.1 (verification/p-efsa-eu-law) | [57, 58] |
| R21 | Process health data only with explicit, granular, revocable consent; store locally by default; minimise fields. | Age of digital consent in Romania: 16 y | All EU users | Law is binding; Romanian age 16 from secondary sources, not re-verified by fact-checker | [61, 65] |
| R22 | Disclose AI use in chat ("You are talking to an AI"). | AI Act Art. 50(1) applies from 2 Aug 2026; inform users from the start of the first interaction (Commission Art. 50 guidelines), unless AI use is obvious to a reasonably well-informed person (Art. 50(1) text via AI Act Service Desk; v6) | Any EU deployment | Law is binding (Art. 50 date from secondary sources, not re-verified by fact-checker) | [60] |
| R23 | Never word food advice as preventing, treating or curing disease, nor promise a rate or amount of weight loss. | — | All published text | Law binds food business operators; whether it binds an app is unsettled (C) | [62, 63] |

---

## What changes the advice (modifiers)

- **Age.**
  - Under 18: no deficits, no calorie numbers by default, focus on healthy lifestyle not weight (AAP 2016 clinical report) [49]. The AAP 2023 clinical practice guideline recommends clinician-led intensive treatment for children and adolescents with obesity [71]; that is professional care, which Nouri is not. Structured, professionally run paediatric obesity care lowered ED risk [47]; a consumer app is not that. Under 16 in Romania, consent-based processing for an online service offered directly to a child needs a parent (Art. 8(1) GDPR, which applies to Art. 6(1)(a) consent); applying the same rule to Art. 9(2)(a) health-data consent is a cautious inference [65, v6].
  - Young adults (18–25): highest ED onset risk. Frequent self-weighing in weight-concerned college students predicted onset of compensatory behaviours (OR 3.90) and more, not less, weight gain [45]. App use in emerging adults was linked to disordered weight-control behaviours [41]. Use stricter defaults here.
  - Younger users respond better to implementation-intention plans (effect falls with age) [13].
- **Sex.** ED prevalence: lifetime ~8.4% women vs 2.2% men [50]. SCOFF is less sensitive in men and in binge eating [53], so a negative SCOFF in a man is weaker reassurance. Implementation intentions for fat reduction worked better in men [14].
- **Life stage.** Pregnancy and breastfeeding: no deficits (see area 04 for nutrient needs). Not specifically studied here; grade C.
- **Weight status.** People with class III obesity are under-represented in validation studies and tend to under-report [28]; expect larger logging gaps. Weight-stigma harms engagement and health [55].
- **Conditions.** Diabetes on insulin: photo-AI carb estimates are not good enough for dosing [36]. Any diagnosed condition where Nouri would set a therapeutic target moves the product toward MDR Rule 11 [57, 58]. Current/past ED: tracking off.
- **Medications.** Food–drug advice tailored to a named medication is the clearest "therapeutic decision support" case under Rule 11 (interpretation; see Unverified).
- **Goals.** Weight loss: self-monitoring + weighing help (adults, screened) [10, 42]. Wellbeing/longevity: food-quality scores and habit streaks are enough; calories optional.
- **Region/culture.** Manual logging apps over-estimated Western and under-estimated Asian diets [29]; LLMs did poorly on Peruvian dishes [37]; regional food databases matter. Romanian dishes (sarmale, ciorbă, mămăligă) need local entries; untested.

---

## Conflicts and open debates

1. **Does tracking cause disordered eating?**
   - For harm: cross-sectional and qualitative data in college students and ED populations [39, 40, 41, 44]; prospective self-weighing data in weight-concerned young adults [45].
   - Against: RCT in adults with obesity, no change in EDE-Q at 12 months [42]; frequent weighing part of "healthy" weight control in young adults with BMI 21–30 [46]; within-person data in college women: tracking did not raise next-day concerns [43].
   - Also against: a 2023 meta-analysis of 49 adult behavioural weight-management trials found ED scores fell on average (g = −0.27), with new symptoms in 0–6.5% of participants in 4 studies [73].
   - Likely reconciliation: tracking is safe for most adults in a structured weight-loss context, and risky for people already vulnerable. Direction of causality unclear (vulnerable people may seek trackers) [41, 43].
2. **Do apps work?** Pooled meta-analyses show −1.4 to −2.6 kg [5, 8], while Cochrane finds little to no clinically meaningful 12-month effect [4]. The 2026 meta-analysis [8] lists 4 of 5 authors at Sidekick Health Germany GmbH (digital-therapeutics company; confirmed from PubMed affiliations), so possible conflict of interest; heterogeneity was high (I² = 79%).
3. **Personalised glucose-response diets.** Large inter-individual variation in post-meal responses is real [21, 22]. Clinical benefit beyond good generic advice is modest and trials were run by the companies or labs that own the algorithms [23, 24]. Food4Me found no extra value from phenotype/genotype [19].
4. **AI photo logging accuracy.** Some studies call LLM accuracy "comparable to self-report without the burden" [31]; others say not suitable for clinical use [30, 36, 37]. Custom pipelines with food name input and weighed references do much better (±10–20% for energy) [32] than plain photos.
5. **Self-report under-reporting.** Some argue self-reported energy is useless; Subar et al. argue it is still useful for food patterns, just not as true energy intake [27].
6. **Number of BCTs.** More BCTs predicted bigger effects in some analyses [5, 9], but not in another [6].
7. **Rule 11 reform.** A Commission proposal of 16 Dec 2025 (COM(2025) 1023; procedure 2025/0404(COD)) is reported to relax Rule 11 so more software defaults to class I. It was not adopted as of Dec 2026: the Council took note of a progress report on 16 June 2026, and Parliament aimed to vote its position end 2026/early 2027 (Council documents seen via search snippets; proposal text not opened) [59].
8. **AI Act timing.** Digital Omnibus = Regulation (EU) 2026/1744 (OJ 24 July 2026): Annex III high-risk to 2 Dec 2027, Annex I route to 2 Aug 2028; Art. 50(1) unchanged from 2 Aug 2026. Consistent across secondaries; OJ text not opened (v6) [60].
9. **Language about weight.** The consensus statement [55] calls for non-stigmatising language; the obesity-medicine literature usually uses person-first wording ("person with obesity"), while weight-neutral advocates prefer "higher weight" (this split is the fact-checker's background knowledge, not a retrieved source; see Unverified). The only retrieved survey is of UK trainee health professionals, not users [56]. Safe default: neutral terms ("your weight"), avoid "obese" as an adjective, let users choose.

---

## What Nouri must ask the user (inputs)

| Input | Essential / optional | Why |
|---|---|---|
| Age (or date of birth) | Essential | Minors: no deficits, parental consent <16 in Romania [49, 65]; age moderates BCT effects [13]. |
| Sex | Essential | ED base rates and screening accuracy differ [50, 53]. |
| Pregnancy / breastfeeding | Essential (if applicable) | No deficit rule (R16). |
| Height and current weight (can be hidden from view later) | Essential for energy targets; optional otherwise | BMI <18.5 blocks deficits (R16). |
| Main goal(s) and why they matter | Essential | Goal setting is a core BCT [9]; autonomy support predicts maintenance [9]. |
| History of eating disorder (current/past), and SCOFF 5 items (or ESP 4 items) | Essential before any calorie or weight feature | Screening and hard stops [51–54]. |
| Preference: show numbers or not; weigh-in frequency preference | Essential | Hide-numbers mode (R15). |
| Diagnosed conditions and medications | Optional; essential only if user wants condition-aware tips | Safety and MDR boundary; store locally [57, 61]. |
| Preferred eating pattern (incl. fasting, vegetarian, religious) | Essential | Adherence > diet type [1, 2]. |
| Daily routine anchors (meal times, work/study, cooking) | Optional | Habit cues and if-then plans [12, 15]. |
| How much effort they will put into logging (photo / quick / detailed / none) | Essential | Matches logging mode to burden [11, 26]. |
| Explicit consent per data category (health, conditions, photos, cloud sync) | Essential | GDPR Art. 9(2)(a) [61]. |

---

## What Nouri should track over time, and how often

| What | How often | Why / note |
|---|---|---|
| Food intake (any mode: photo, barcode, quick-add, "ticks" for habits) | Daily, multiple short touches | Logging frequency predicts success [11]. Show as estimates [26]. |
| Logging adherence (days logged / week) | Weekly summary | Adherence is the main driver [1]. |
| Habit check-ins (did the if-then plan happen?) | Daily tick, weekly review | Habit strength builds over ~2 months [15, 16]. |
| Self-rated automaticity (e.g. SRBAI 4 items) | Every 2–4 weeks | Measured in habit studies [16]; optional. |
| Weight (if user opts in and screen negative) | User-chosen; offer weekly by default; daily only for adults with obesity in weight-loss mode | Daily weighing safe in adults with obesity [42]; risky in weight-concerned young adults [45]. |
| ED screen (SCOFF/ESP) | At onboarding; repeat every 3 months if numbers are on, and on any red-flag trigger | Screening accuracy [53, 54]. |
| Red-flag behaviours (very low logged intake, fasting streaks, compensatory exercise, rapid weight loss) | Continuous, passive | Triggers safety flow (see Rules). |
| Wellbeing (energy, mood, satisfaction with app) | Weekly 1–2 items | Early sign of harm; autonomy support [9]. |
| Consent state and data stored | On change; yearly reminder | GDPR [61]. |

---

## Rules Nouri could implement

1. IF age < 18 THEN disable calorie targets, deficits, weight goals and default weigh-in prompts; show food-quality and habit features only [49]. IF age < 16 AND processing relies on consent THEN require parental consent [65].
2. IF BMI < 18.5 OR pregnant OR breastfeeding THEN no energy deficit and no weight-loss goal (R16) [49; grade C for pregnancy rule].
3. IF user reports current or past eating disorder THEN numbers hidden by default, no deficits, no weigh-in prompts, show support resources, and suggest discussing any diet change with their care team [40, 48].
4. IF SCOFF ≥ 2 (or ESP ≥ 2 abnormal answers; see note) THEN do not enable calorie/macro targets; show a gentle message suggesting a GP or eating-disorder service check; offer hide-numbers mode [51, 53, 54]. Note: Cotton 2003 found ESP ≤1 abnormal rules out (LR 0.0) and ≥3 rules in (LR 11) [52]; use ≥2 as "refer for check" as a cautious threshold (grade C).
5. IF user is male OR goal involves binge eating AND SCOFF is negative THEN do not treat this as full reassurance; keep the monitoring triggers active [53].
6. IF age 18–25 AND user reports weight/shape concern THEN default weigh-ins to weekly or off, not daily [45].
7. IF the user picks a goal THEN ask for one small if-then plan tied to an existing routine; let the user write it; do not grade it [12, 13].
8. IF a habit is missed once THEN say it does not reset progress; IF missed on most days in 2 weeks THEN suggest an easier version or a new cue [15].
9. ALWAYS display intake as an estimate; IF an AI photo estimate is used THEN show a range and ask the user to confirm foods and portion; IF the plate looks large or is a drink or mixed dish THEN ask one clarifying question [31, 36].
10. IF user uses insulin THEN state that photo carb estimates are not suitable for dose decisions [36].
11. IF diet-type choice is requested THEN present 2–3 patterns the user likes, not a single "best" diet [1, 2].
12. IF the user asks for genetic-based diet advice THEN explain that DNA-based risk feedback has not been shown to change behaviour or improve outcomes [19, 25].
13. IF text would claim a food prevents, treats or cures a disease, or promises a rate/amount of weight loss THEN block or rewrite [62, 63].
14. IF a feature would compute a dose, diagnose, or set a disease-specific therapeutic target for an individual (e.g. "your CKD potassium limit is X mg") THEN in a published build either (a) present it as general guideline information plus "agree your target with your doctor", or (b) treat the feature as medical device software (Rule 11) [57, 58].
15. IF user chats with the AI THEN show that it is an AI [60].
16. IF data are sensitive (conditions, meds, photos) THEN keep on device unless the user opts into sync; never use for ads [61].

---

## Red flags and safety limits

Nouri must stop optimising and say "please see a doctor" (or emergency services where marked) when:

- **Eating-disorder signals:** positive SCOFF/ESP; self-induced vomiting, laxative or diuretic misuse; repeated fasting beyond the user's stated religious/planned pattern; compensatory exercise; strong distress after eating; user says they feel controlled by the app [40, 51–54]. Action: hide numbers, pause deficit features, show local support resources (Romanian contacts and their verification status: areas/11 section M; no dedicated Romanian eating-disorder helpline was verified), suggest GP.
- **Medical-risk thresholds used in eating-disorder care (adults, RCPsych MEED 2022, via secondary sources; not re-verified by fact-checker) [67]:** BMI < 13, heart rate < 40 bpm, systolic BP < 90 mmHg, fainting or postural drop, temperature < 35.5 °C, refusing fluids. Nouri cannot measure most of these; if the user reports them, advise urgent medical care. BMI alone should not decide; risk can exist at normal BMI [67].
- **Refuse to advise:** diagnosis of any condition; medication dose changes; insulin dosing from photo carb estimates [36]; diets for under-18s with weight loss as the goal [49]; weight-loss plans for anyone with BMI < 18.5 or an active ED.
- **Limits on targets:** see areas 03 and 04 for numeric energy-deficit limits; this area adds only the "who must not receive a deficit" rule.

---

## Data sources Nouri could use

| Source | What | Licence / note |
|---|---|---|
| Open Food Facts | Barcode-based product data incl. EU/Romanian products | Database ODbL, contents DbCL, images CC BY-SA (photo only; not third-party trademark rights in packaging); attribution and share-alike; API limits 100 req/min for product reads, 10 req/min/IP for searches (HTTP 503 if exceeded) [68, v6] |
| BCT Taxonomy v1 (93 techniques, 16 groups) | Label app features by BCT for design and evaluation | Published taxonomy [3] |
| SCOFF (5 items), ESP (4 items) | In-app screening | Published in BMJ 1999 and JGIM 2003 [51, 52]; no reuse licence found (v6): ask BMJ permissions or the authors before public release (Unverified) |
| SRBAI (habit automaticity) | Optional habit-strength check | Used in habit meta-analysis [16] |
| Public benchmark image sets (Nutrition5k, SNAPMe) | Test any photo-logging pipeline before release | Used in validation studies [33, 34, 35]; licences not checked (Unverified) |
| EU Register of nutrition and health claims | Allowed wording for claims | EU Commission register [62] |
| EU EUDAMED / ANMDMR | Device registration if Nouri becomes MDSW | ANMDMR is Romania's competent authority [66] |

---

## Regulation detail (EU and Romania)

### 1. Is Nouri a medical device? (MDR 2017/745 + MDCG 2019-11)

- **Test = intended purpose.** Intended purpose comes from the label, instructions and promotional material. Software for "life-style and well-being purposes" is not a medical device (MDR Recital 19, quoted in secondary sources; EUR-Lex still not opened). MDCG 2019-11 Rev.1 §3.1 agrees: software for non-medical purposes such as "wellness or fitness apps, do not qualify as MDSW" [57, 58].
- **Rule 11 (Annex VIII)** (verbatim as quoted in MDCG 2019-11 Rev.1 §4.2.1, opened 16 Dec 2026, and in Keutzer & Simonsson 2020, PMID 32589154; EUR-Lex not opened): "Software intended to provide information which is used to take decisions with diagnosis or therapeutic purposes is classified as class IIa, except if such decisions have an impact that may cause: death or an irreversible deterioration of a person's state of health, in which case it is in class III; or a serious deterioration of a person's state of health or a surgical intervention, in which case it is classified as class IIb. Software intended to monitor physiological processes is classified as class IIa, except if it is intended for monitoring of vital physiological parameters, where the nature of variations of those parameters is such that it could result in immediate danger to the patient, in which case it is classified as class IIb. All other software is classified as class I." [57, 58, v6, p-efsa-eu-law]
- **MDCG 2019-11 Rev.1 (17 June 2025; still current Dec 2026)** keeps the five qualification decision steps (software? → Annex XVI/accessory/driving a device? → action on data beyond storage, archival, communication, simple search, lossless compression? → for the benefit of individual patients? → MDSW by definition?). Its change list adds a clear-intended-purpose section, new examples, a Rule 11(a) clarification and a new class I example. Rule 11(a) example: software "intended to prevent the risk of illnesses or pathologies by analysing physiological parameters (e.g. … arterial stiffness)" is class IIa. There is no "diet to reduce disease risk" example. The only diet mention is an MDSW "intended to alleviate certain eating disorder behaviours", which qualifies as a device. "Wellness or fitness apps, do not qualify as MDSW" (§3.1) [58; verification/p-efsa-eu-law].
- **Practical reading for Nouri (interpretation, grade C):**
  - Likely NOT a device: food logging, general healthy-eating advice, recipes, habit coaching, general sport nutrition, general reminders based on public guidelines, a "talk to your doctor" pointer.
  - Grey zone: general guideline information filtered by a condition the user tells Nouri (e.g. "people with hypertension are advised to keep salt below X"), if clearly informational.
  - Likely a device (class IIa or higher): individual therapeutic targets for a diagnosed disease, insulin/carb dosing support, medication-dose-dependent diet rules ("at your warfarin dose, eat X"), symptom-based diagnosis ("you may have coeliac disease"), interpreting lab results to recommend treatment.
- **Personal, unpublished build.** MDR duties attach to placing on the market or putting into service. A tool used only by its own developer is not placed on the market (interpretation; Unverified). Publishing it (app store, even free) is the trigger to re-check every feature above.
- **Romania.** ANMDMR is the competent authority for medical devices (Law 95/2006 Title XX; Law 134/2019); Romania had no notified body as of late 2024; serious incidents must be reported within 15 days [66].

### 2. EU AI Act (Reg. 2024/1689)

- An AI system that is itself a medical device needing third-party conformity assessment (MDCG 2025-6 / AIB 2025-1, Table 1: class IIa, IIb and III, plus class I devices that need a notified body, i.e. sterile, measuring or reusable surgical; self-certified class I is not high-risk; Art. 50 applies whatever the MDR class) is high-risk under Art. 6(1) [60]. A lifestyle nutrition chatbot is not in that route.
- Art. 50(1) transparency (tell people they are interacting with an AI) applies from 2 August 2026 and was not deferred by the Digital Omnibus [60].
- High-risk deadlines were deferred by the Digital Omnibus on AI, Regulation (EU) 2026/1744 (OJ 24 July 2026, in force 27 July 2026): Annex III high-risk obligations to 2 December 2027; Annex I product route (incl. MDR devices) to 2 August 2028. Art. 50 was not deferred, except that generative systems already on the market before 2 Aug 2026 have until 2 Dec 2026 for the Art. 50(2) machine-readable marking duty (new Art. 111(4)) [60, v6; consistent secondaries, OJ text not opened].

### 3. GDPR

- Health data are special-category; explicit consent for specified purposes is the usual legal basis for consumer health apps (Art. 9(2)(a)) [61]. Member States may add conditions for health data (Art. 9(4)) [61].
- Romania: age of digital consent 16 (GDPR Art. 8 default; Romania did not lower it, per White & Case and FRA). A draft "Digital Age of Majority" law (Senate adopted 6 Oct 2025) would require verified parental consent under 16; reported stuck in the Chamber of Deputies (Feb-Mar 2026) and not found promulgated (v6) [65].
- Design rules: local-first storage; separate consent toggles (conditions, meds, photos, sync, AI processing by a third-party model); easy export and delete; no secondary use; a DPIA before public launch (Art. 35, not retrieved; Unverified).

### 4. Food information and claims

- Reg. 1169/2011 Art. 7(3): food information must not attribute to any food the property of preventing, treating or curing a human disease; Art. 7(4) extends this to advertising [63].
- Reg. 1924/2006 Art. 12: forbids claims that health could be affected by not eating a food, claims about rate or amount of weight loss, and claims referring to recommendations of individual doctors or health professionals [62]. Health claims on foods must be authorised and listed in the EU Register [62].
- Whether these food-business rules bind an independent app that does not sell food is not settled (Unverified); following them anyway is a low-cost safety rule.

### 5. European Health Data Space (Reg. 2025/327)

- Wellness apps that claim interoperability with electronic health record systems must be labelled and registered in an EU database; phased application from 2027 onward [64]. Avoid claiming EHR interoperability unless ready to comply.

---

## Unverified

- Rule 11 class III branch and physiological-monitoring branch: retrieved verbatim from a peer-reviewed reproduction (PMID 32589154) in verification v6; EUR-Lex itself still not opened.
- Exact MDR Rule 11 and Recital 19 wording: taken from secondary sources, not from EUR-Lex, which was blocked again in verification v6. V6 found Rule 11 verbatim in a peer-reviewed reproduction (PMID 32589154) and identical Recital 19 wording in several secondaries.
- (Resolved in verification/p-efsa-eu-law) MDCG 2019-11 Rev.1 PDF opened: all five decision steps confirmed; the illness-prevention example concerns analysis of physiological parameters (class IIa); there is no diet-for-risk-reduction example.
- COM(2025) 1023 (Rule 11 amendment): exact proposed Rule 11 wording not read; status "not adopted as of Dec 2026" from search snippets of Council documents only (verification/p-efsa-eu-law).
- AI Act Digital Omnibus: Regulation (EU) 2026/1744 and its dates are consistent across secondaries and an EUR-Lex ELI record exists (v6), but the OJ text was not opened.
- That a personal app used only by its developer is outside MDR (not "placed on the market") and that GDPR's household exemption (Art. 2(2)(c)) covers it: my interpretation; not confirmed by a retrieved source.
- Whether Reg. 1924/2006 and 1169/2011 apply to an app that does not sell food: not confirmed.
- GDPR Art. 4(15), Art. 25 and Art. 35 (DPIA) wording: not retrieved.
- Romanian "Digital Age of Majority" law: Senate adopted 6 Oct 2025; reported stuck in the Chamber of Deputies (Feb-Mar 2026); not found promulgated (v6).
- MEED thresholds: from secondary summaries of the RCPsych report, not the report itself.
- Licences/reuse terms for SCOFF (v6: none found; ask BMJ or the authors), ESP, Nutrition5k, SNAPMe: not checked.
- Lally 2010 (not indexed in PubMed): fact-checker could not re-open it (web search budget exhausted, publisher site blocked). The 66-day figure is a median (consistent with [16]); "missing a day did not matter" and the 18–254 range rely on the original author's retrieval.
- All web-only references [57]–[68] could NOT be re-opened as primary pages (EUR-Lex and other official hosts blocked again in verification v6). V6 confirmed the core wording via verbatim secondaries: Rule 11 in full (PMID 32589154), Recital 19, AI Act Art. 50(1) (AI Act Service Desk), GDPR Art. 9(2)(a)/8(1), Reg. 1924/2006 Art. 12(a)-(b), Reg. 1169/2011 Art. 7(3), Romania age 16. They were first retrieved by the original author and could NOT be re-opened by the first fact-checker (sites unreachable, search budget exhausted). They are kept as the original author's retrievals. The core legal statements (Rule 11 classes, Reg. 1924/2006 Art. 12, Reg. 1169/2011 Art. 7(3)-(4), GDPR Art. 9(2)(a), AI Act Art. 50 from 2 Aug 2026) are consistent with the fact-checker's background knowledge, but that is not a retrieval. Re-verify on EUR-Lex before any public launch.
- "Romania had no notified body as of late 2024" [66]: not re-verified; check the NANDO database.
- EHDS "phased application from 2027 onward" for wellness-app labelling [64]: the exact date for wellness-app provisions was not confirmed; check Art. 105 of Reg. 2025/327.
- How well any photo-AI handles Romanian dishes: no study found.
- That the Rubino consensus [55] specifically recommends person-first language, and that weight-neutral groups prefer "higher weight": only the abstract of [55] was read; wording not confirmed.

---

## References

1. Dansinger ML, et al. Comparison of the Atkins, Ornish, Weight Watchers, and Zone diets for weight loss and heart disease risk reduction: a randomized trial. JAMA. 2005. PMID 15632335. DOI 10.1001/jama.293.1.43
2. Gardner CD, et al. Effect of low-fat vs low-carbohydrate diet on 12-month weight loss (DIETFITS). JAMA. 2018. PMID 29466592. DOI 10.1001/jama.2018.0245
3. Michie S, et al. The behavior change technique taxonomy (v1) of 93 hierarchically clustered techniques. Ann Behav Med. 2013. PMID 23512568. DOI 10.1007/s12160-013-9486-6
4. Metzendorf MI, et al. Mobile health (m-health) smartphone interventions for adolescents and adults with overweight or obesity. Cochrane Database Syst Rev. 2024. PMID 38375882. DOI 10.1002/14651858.CD013591.pub2
5. Li S, et al. Behavior change resources used in mobile app-based interventions … adults with overweight and obesity: SR and MA of RCTs. JMIR Mhealth Uhealth. 2025. PMID 40829125. DOI 10.2196/63313
6. Villinger K, et al. The effectiveness of app-based mobile interventions on nutrition behaviours and nutrition-related health outcomes: SR and MA. Obes Rev. 2019. PMID 31353783. DOI 10.1111/obr.12903
7. Ang SM, et al. Efficacy of interventions that incorporate mobile apps … in the Asian population: SR and MA. J Med Internet Res. 2021. PMID 34783674. DOI 10.2196/28185
8. Bodner E, et al. Effectiveness of mobile application-based multimodal behavioral interventions on weight loss in obesity: SR and MA. Obes Rev. 2026. PMID 42706809. DOI 10.1111/obr.70221
9. Samdal GB, et al. Effective behaviour change techniques for physical activity and healthy eating in overweight and obese adults; SR and meta-regression. Int J Behav Nutr Phys Act. 2017. PMID 28351367. DOI 10.1186/s12966-017-0494-y
10. Burke LE, Wang J, Sevick MA. Self-monitoring in weight loss: a systematic review of the literature. J Am Diet Assoc. 2011. PMID 21185970. DOI 10.1016/j.jada.2010.10.008
11. Harvey J, et al. Log often, lose more: electronic dietary self-monitoring for weight loss. Obesity. 2019. PMID 30801989. DOI 10.1002/oby.22382
12. Adriaanse MA, et al. Do implementation intentions help to eat a healthy diet? SR and MA. Appetite. 2011. PMID 21056605. DOI 10.1016/j.appet.2010.10.012
13. Carrero I, Vilà I, Redondo R. What makes implementation intention interventions effective for promoting healthy eating behaviours? A meta-regression. Appetite. 2019. PMID 31125588. DOI 10.1016/j.appet.2019.05.024
14. Vilà I, Carrero I, Redondo R. Reducing fat intake using implementation intentions: a meta-analytic review. Br J Health Psychol. 2017. PMID 28244173. DOI 10.1111/bjhp.12230
15. Lally P, van Jaarsveld CHM, Potts HWW, Wardle J. How are habits formed: modelling habit formation in the real world. Eur J Soc Psychol. 2010;40(6):998–1009. DOI 10.1002/ejsp.674 (retrieved via web search by the original author; UCL summary https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit; not in PubMed; not re-opened by fact-checker)
16. Singh B, et al. Time to form a habit: SR and MA of health behaviour habit formation and its determinants. Healthcare (Basel). 2024. PMID 39685110. DOI 10.3390/healthcare12232488
17. Cleo G, et al. Habit-based interventions for weight loss maintenance in adults with overweight and obesity: RCT. Int J Obes. 2019. PMID 29686382. DOI 10.1038/s41366-018-0067-4
18. Kliemann N, et al. Development of the Top Tips habit-based weight loss app … pilot. JMIR Mhealth Uhealth. 2019. PMID 31094352. DOI 10.2196/12326
19. Celis-Morales C, et al. Effect of personalized nutrition on health-related behaviour change: Food4Me European RCT. Int J Epidemiol. 2017. PMID 27524815. DOI 10.1093/ije/dyw186
20. Jinnette R, et al. Does personalized nutrition advice improve dietary intake in healthy adults? SR of RCTs. Adv Nutr. 2021. PMID 33313795. DOI 10.1093/advances/nmaa144
21. Zeevi D, et al. Personalized nutrition by prediction of glycemic responses. Cell. 2015. PMID 26590418. DOI 10.1016/j.cell.2015.11.001
22. Berry SE, et al. Human postprandial responses to food and potential for precision nutrition (PREDICT 1). Nat Med. 2020. PMID 32528151. DOI 10.1038/s41591-020-0934-0
23. Ben-Yacov O, et al. Personalized postprandial glucose response-targeting diet versus Mediterranean diet for glycemic control in prediabetes. Diabetes Care. 2021. PMID 34301736. DOI 10.2337/dc21-0162
24. Bermingham KM, et al. Effects of a personalized nutrition program on cardiometabolic health: RCT. Nat Med. 2024. PMID 38714898. DOI 10.1038/s41591-024-02951-6
25. Hollands GJ, et al. The impact of communicating genetic risks of disease on risk-reducing health behaviour: SR with MA. BMJ. 2016. PMID 26979548. DOI 10.1136/bmj.i1102
26. Zhang L, et al. A systematic review and meta-analysis of validation studies performed on dietary record apps. Adv Nutr. 2021. PMID 34019624. DOI 10.1093/advances/nmab058
27. Subar AF, et al. Addressing current criticism regarding the value of self-report dietary data. J Nutr. 2015. PMID 26468491. DOI 10.3945/jn.115.219634
28. Howes EM, et al. Representation of adults with class III obesity in studies assessing validity of self-reported energy intake using doubly labeled water: SR. Obes Rev. 2024. PMID 38348552. DOI 10.1111/obr.13713
29. Li X, et al. Evaluating the quality and comparative validity of manual food logging and AI-enabled food image recognition in apps for nutrition care. Nutrients. 2024. PMID 39125452. DOI 10.3390/nu16152573
30. O'Hara C, et al. An evaluation of ChatGPT for nutrient content estimation from meal photographs. Nutrients. 2025. PMID 40004936. DOI 10.3390/nu17040607
31. Fridolfsson J, et al. Performance evaluation of 3 large language models for nutritional content estimation from food images. Curr Dev Nutr. 2025. PMID 41081011. DOI 10.1016/j.cdnut.2025.107556
32. Chen et al. Customized multimodal Diabot-GPT-4o enhances accuracy of image-based dietary assessments … validation against weighed food records. Am J Clin Nutr. 2025. PMID 41138916. DOI 10.1016/j.ajcnut.2025.10.013
33. Nakagawa et al. Prompt engineering and model selection for LLM-based nutritional estimation from food images. Nutrients. 2026. PMID 42356404. DOI 10.3390/nu18122017
34. Rodríguez-Jiménez et al. Image-based dietary energy and macronutrients estimation with ChatGPT-5. Nutrients. 2025. PMID 41305663. DOI 10.3390/nu17223613
35. Mu et al. Benchmarking and improving foundation model dietary estimates from meal images. ACM BCB. 2025. PMID 42502812. DOI 10.1145/3765612.3767255
36. Gravellier et al. Image-based dietary assessment using multimodal large language models: performance, limitations, and clinical applicability in diabetes. medRxiv preprint (not peer reviewed). 2026. PMID 42996283. DOI 10.64898/2026.10.21.26365949
37. Carrillo-Larco RM, et al. Evaluating large language model accuracy in predicting Peruvian meal nutrition. J Nutr. 2026. PMID 42607839. DOI 10.1016/j.tjnut.2026.101786
38. Chotwanvirat P, et al. Advancements in using AI for dietary assessment based on food images: scoping review. J Med Internet Res. 2024. PMID 39546777. DOI 10.2196/51432
39. Simpson CC, Mazzeo SE. Calorie counting and fitness tracking technology: associations with eating disorder symptomatology. Eat Behav. 2017. PMID 28214452. DOI 10.1016/j.eatbeh.2017.02.002
40. Levinson CA, et al. My Fitness Pal calorie tracker usage in the eating disorders. Eat Behav. 2017. PMID 28843591. DOI 10.1016/j.eatbeh.2017.08.003
41. Hahn SL, et al. Using apps to self-monitor diet and physical activity is linked to greater use of disordered eating behaviors among emerging adults. Prev Med. 2022. PMID 35065981. DOI 10.1016/j.ypmed.2022.106967
42. Jospe MR, et al. Self-monitoring has no adverse effect on disordered eating in adults seeking treatment for obesity. Obes Sci Pract. 2018. PMID 29951219. DOI 10.1002/osp4.168
43. Berry et al. Exploring longitudinal relationships between fitness tracking and disordered eating outcomes in college-aged women. Int J Eat Disord. 2024. PMID 38469879. DOI 10.1002/eat.24192
44. McCaig D, et al. Engagement with MyFitnessPal in eating disorders: qualitative insights from online forums. Int J Eat Disord. 2020. PMID 31762064. DOI 10.1002/eat.23205
45. Rohde P, et al. Relation of self-weighing to future weight gain and onset of disordered eating symptoms. J Consult Clin Psychol. 2018. PMID 30035584. DOI 10.1037/ccp0000325
46. Wing RR, et al. Frequent self-weighing as part of a constellation of healthy weight control practices in young adults. Obesity. 2015. PMID 25865175. DOI 10.1002/oby.21064
47. Jebeile H, et al. Treatment of obesity, with a dietary component, and eating disorder risk in children and adolescents: SR with MA. Obes Rev. 2019. PMID 31131531. DOI 10.1111/obr.12866
48. Jebeile H, et al. Identifying factors which influence eating disorder risk during behavioral weight management: a consensus study. Nutrients. 2023. PMID 36904085. DOI 10.3390/nu15051085
49. Golden NH, et al. (AAP). Preventing obesity and eating disorders in adolescents. Pediatrics. 2016. PMID 27550979. DOI 10.1542/peds.2016-1649
50. Galmiche M, et al. Prevalence of eating disorders over the 2000–2018 period: a systematic literature review. Am J Clin Nutr. 2019. PMID 31051507. DOI 10.1093/ajcn/nqy342
51. Morgan JF, Reid F, Lacey JH. The SCOFF questionnaire: assessment of a new screening tool for eating disorders. BMJ. 1999. PMID 10582927. DOI 10.1136/bmj.319.7223.1467
52. Cotton MA, Ball C, Robinson P. Four simple questions can help screen for eating disorders (ESP). J Gen Intern Med. 2003. PMID 12534764. DOI 10.1046/j.1525-1497.2003.20374.x
53. Kutz AM, et al. Eating disorder screening: SR and MA of diagnostic test characteristics of the SCOFF. J Gen Intern Med. 2020. PMID 31705473. DOI 10.1007/s11606-019-05478-6
54. Feltner C, et al. Screening for eating disorders in adolescents and adults: evidence report and SR for the USPSTF. JAMA. 2022. PMID 35289875. DOI 10.1001/jama.2022.1807
55. Rubino F, et al. Joint international consensus statement for ending stigma of obesity. Nat Med. 2020. PMID 32127716. DOI 10.1038/s41591-020-0803-x
56. Swift JA, et al. Talking about obesity with clients: preferred terms and communication styles of U.K. pre-registration dieticians, doctors, and nurses. Patient Educ Couns. 2013. PMID 23369374. DOI 10.1016/j.pec.2012.12.008
57. Regulation (EU) 2017/745 (MDR), Annex VIII Rule 11 and Recital 19 — wording via secondary sources: Johner Institute, "MDR Rule 11" https://blog.johner-institute.com/regulatory-affairs/mdr-rule-11/ ; CMS, "Digital Health – the new regulation of medical software and apps" https://cms.law/en/gbr/legal-updates/digital-health-the-new-regulation-of-medical-software-and-apps (accessed 2026).
58. MDCG 2019-11 Rev.1, Qualification and classification of software (European Commission, June 2025). https://health.ec.europa.eu/latest-updates/update-mdcg-2019-11-rev1-qualification-and-classification-software-regulation-eu-2017745-and-2025-06-17_en ; original 2019 version https://ec.europa.eu/docsroom/documents/37581 ; summary https://openregulatory.com/mdcg/mdcg-2019-11 ; Emergo by UL summary https://www.emergobyul.com/news/european-revision-primary-software-guidance-mdcg-2019-11-revision-1-small-changes-meaningful
59. European Commission proposal COM(2025) 1023 (targeted MDR revision incl. Rule 11) — via Johner Institute and COCIR position paper https://www.cocir.org/wp-content/uploads/COCIR-Position-Paper-EU-MDR-Targeted-Revision-Classification-Rule-11_FINAL-.pdf (status unverified).
60. Regulation (EU) 2024/1689 (AI Act) and Digital Omnibus on AI: European Parliament Legislative Train https://www.europarl.europa.eu/legislative-train/package-digital-package/file-digital-omnibus-on-ai ; Taylor Wessing, "AI-enabled medical devices and IVDs confirmed as high risk" https://www.taylorwessing.com/en/international-life-sciences-newsletter/life-sciences-legal-lens-vol-2/update-ai-enabled-medical-devices-and-ivds-confirmed-as-high-risk ; Orrick 2026 https://www.orrick.com/zh-CN/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes
61. Regulation (EU) 2016/679 (GDPR) Art. 9 — text via https://gdpr-info.eu/art-9/ and https://www.legislation.gov.uk/eur/2016/679/article/9/adopted ; ICO guidance on special category conditions https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/lawful-basis/special-category-data/what-are-the-conditions-for-processing/ ; EDPB health topic https://www.edpb.europa.eu/topics/specific-domains/health-and-research_en
62. Regulation (EC) No 1924/2006 on nutrition and health claims, Art. 12 — https://legislation.gov.uk/eur/2006/1924/article/12/adopted ; EU Register of health claims https://food.ec.europa.eu/food-safety/labelling-and-nutrition/nutrition-and-health-claims/eu-register-health-claims_en
63. Regulation (EU) No 1169/2011 on food information to consumers, Art. 7(3)–(4) — https://www.legislation.gov.uk/eur/2011/1169/article/7 ; FSAI https://www.fsai.ie/Enforcement-and-Legislation/Legislation/Food-Legislation/Food-Information-FIC-(Labelling)/Health-and-Nutrition-Claims-on-Food
64. Regulation (EU) 2025/327 (European Health Data Space) — https://eur-lex.europa.eu/eli/reg/2025/327/oj ; Covington Inside Privacy, "EHDS implications for wellness applications" https://www.insideprivacy.com/digital-health/ehds-series-4-the-european-health-data-spaces-implications-for-wellness-applications-and-medical-devices/ ; Heuking 2025 https://www.heuking.de/en/news-events/newsletter-articles/detail/eu-regulation-on-the-european-health-data-space-ehds-published.html
65. Romania age of digital consent (16) — Bird & Bird https://childreninthedigitalworld.twobirds.com/home/romania ; White & Case https://www.whitecase.com/insight-our-thinking/gdpr-guide-national-implementation-romania ; CMS on draft Digital Age of Majority law https://cms.law/en/rou/legal-updates/romania-approves-draft-law-creating-stricter-rules-for-protecting-children-online
66. ANMDMR (Romania) medical devices: Law 95/2006 Title XX https://www.anm.ro/_/DM/LEGISLATIE/TITLUL%20XX%20LEGEA%2095_2006.pdf ; Law 134/2019 https://www.anm.ro/_/LEGI%20ORDONANTE/Legea%20134-2019.pdf ; Order 3876/2023 (vigilance) https://www.anm.ro/_/DM/LEGISLATIE/Ordin%203876-2023.pdf ; Wolf Theiss guide 2024 https://wolftheiss.com/app/uploads/2024/12/Medical_devices_in_CEE_SEE_guide_Romania.pdf
67. Royal College of Psychiatrists. Medical Emergencies in Eating Disorders (MEED), CR233, 2022 (updated 2023) — thresholds via secondary sources: https://keele-repository.worktribe.com/OutputFile/453778 ; HSE Ireland https://www.hse.ie/eng/about/who/cspd/ncps/emp/resources/eating-disorders-in-the-emergency-department.pdf
68. Open Food Facts licence and API — https://wiki.openfoodfacts.org/ODBL_License ; https://openfoodfacts.github.io/openfoodfacts-server/api/tutorials/license-be-on-the-legal-side ; https://support.openfoodfacts.org/help/en-gb/12-api-data-reuse/94-are-there-conditions-to-use-the-api
69. Ge L, et al. Comparison of dietary macronutrient patterns of 14 popular named dietary programmes for weight and cardiovascular risk factor reduction in adults: systematic review and network meta-analysis of randomised trials. BMJ. 2020;369:m696. PMID 32238384. DOI 10.1136/bmj.m696 (added by fact-checker)
70. US Preventive Services Task Force; Davidson KW, et al. Screening for eating disorders in adolescents and adults: USPSTF recommendation statement. JAMA. 2022;327(11):1061–1067. PMID 35289876. DOI 10.1001/jama.2022.1806 (added by fact-checker)
71. Hampl SE, et al. Clinical practice guideline for the evaluation and treatment of children and adolescents with obesity. Pediatrics. 2023;151(2). PMID 36622115. DOI 10.1542/peds.2022-060640 (added by fact-checker; abstract not available in PubMed, cited only for its existence and scope)
72. Wing RR, et al. Innovative self-regulation strategies to reduce weight gain in young adults: the SNAP randomized clinical trial. JAMA Intern Med. 2016;176(6):755–762. PMID 27136493. DOI 10.1001/jamainternmed.2016.1236 (added by fact-checker)
73. Jebeile H, et al. Eating disorder risk during behavioral weight management in adults with overweight or obesity: a systematic review with meta-analysis. Obes Rev. 2023;24(6):e13561. PMID 36919475. DOI 10.1111/obr.13561 (added by fact-checker)

---

## Fact-check log

Independent fact-check, 15 Dec 2026. Tools: PubMed MCP (metadata and abstracts for all 56 PubMed-indexed references). Web search budget was exhausted and the legal/regulator sites were unreachable, so the 12 web-only references (Lally 2010 and [57]–[68]) could not be re-opened.

**References checked (PubMed): 56 of 56 exist.** PMID, DOI, first author, year, journal and title match for all of [1]–[14] and [16]–[56]. No fabricated or mismatched PubMed reference was found. [36] is confirmed as a medRxiv preprint. [8] author affiliations confirmed (Sidekick Health).

**Web references [15], [57]–[68]: not re-verified** (kept, flagged in Unverified). No sign of fabrication; the core legal statements match the fact-checker's background knowledge, but that is not a retrieval.

**Corrections made**
1. Lally 2010: "mean 66 days" changed to "median 66 days" (Summary, R6). The 2024 meta-analysis [16] lists 59–66 days as medians.
2. Cochrane 2024 [4]: "moderate-certainty, mostly" was wrong for the main outcome. Weight at 12 months is low certainty (MD −2.5 kg, 95% CI −6.8 to 1.7); BMI at 12 months and weight at 24 months are moderate certainty. Summary reworded.
3. R2: "Most effective apps use these BCTs" changed. [5] reports these as the most *frequently used* BCTs, not the most effective. Grade A/B changed to B.
4. R7: added that the 12-month data in [17] had no control group (waitlist not followed), n = 75. Grade changed from B to C/B.
5. R8: grade A changed to B. It rests on one 6-month RCT plus a narrative systematic review with no pooled estimate.
6. R1: grade A kept, but now backed by a network meta-analysis of 121 RCTs [69] (added). Noted that Dansinger [1] is small (n = 160) and limited to adults with CV risk factors.
7. R10: added the −57 kcal/day result when app and reference used the same food table [26].
8. R11: added that the preprint [36] found MAPE 52–90%, which is worse than the ~36% in [31]. The single "~36%" figure was one-sided.
9. R4: added that [14] found a moderate effect for reducing fat (d = 0.49), so "avoid" plans are not useless.
10. R14: split the grade. Test accuracy is A. The screening gate itself is C: the USPSTF 2022 I statement [70] (added) says evidence is insufficient to screen people without symptoms, and SCOFF is best validated in young women with AN/BN [53].
11. R16: grade B/C changed to C (product safety rule). Added the AAP 2023 guideline [71], which supports clinician-led intensive treatment for youth with obesity. The rule is limited to an unsupervised app.
12. R17: added the 2023 adult meta-analysis [73] (49 trials, ED scores fell on average, 0–6.5% new symptoms in a subset) and the SNAP RCT [72].
13. R18: [56] is a survey of UK trainee health professionals, not users; population corrected. Added a conflict entry on person-first vs. "higher weight" wording.
14. R20–R23: "A (law)" relabelled. The law is binding, but its application to Nouri is interpretation (C). Food-claim rules may not bind an app.
15. Summary: clarified that [21, 22] are cohort/algorithm studies, not outcome trials. The habit-programme claim is now limited to a single small RCT.
16. Conflict 2: confirmed the Sidekick Health affiliation of [8] from PubMed and added I² = 79%.
17. Unverified section: added all web-only references, the Romanian notified-body claim, the EHDS wellness-app date, and the language-preference claim.

**Checked and found correct:** Dansinger r = 0.60/0.07; DIETFITS 0.7 kg (−0.2 to 1.6), n = 609; Samdal 48 studies and BCT predictors; Harvey 2.4 vs 1.6 logins/day, 23.2→14.6 min/day, 24-week programme, BMI 35.8, 90.8% female; Adriaanse d = 0.51/0.29; Carrero d = 0.33/0.18, age, plan-check and student moderators; Vilà men > women; Singh medians 59–66, means 106–154, range 4–335, high risk of bias; Food4Me salt −0.65 g, SFA −1.14 %E, HEI +1.27, n = 1269, 7 countries; Ben-Yacov time >140 and HbA1c values; ZOE TG −0.13 mmol/L, LDL ns, ages 41–70; Hollands null DNA-risk effect; Zhang −202 kcal/day; Fridolfsson MAPE 35.8% energy and portion-size bias; Gravellier 57% within ±10 g and 312% drinks MAPE; Nakagawa energy R² up to 0.60, packaged > meals; Chen ±10–20% energy; Li 2024 Western over-/Asian under-estimation; Levinson 73%; Jospe n = 250, BMI ≥27, no EDE-Q change; Rohde OR 3.90, college students with weight concerns, n = 762; Wing 2015 BMI 21–29.9, age 18–35; Galmiche 8.4%/2.2%; Cotton ESP LR values; Kutz 0.86/0.83; Feltner 84%/80% in adults; Michie 93 BCTs in 16 groups.

**Remaining gaps:** no study on Romanian dishes in photo AI; no EU-specific (EFSA/ESPEN) guidance on app-based tracking safety was retrieved; the NICE eating-disorder guideline (NG69) on screening tools was not retrieved (web unavailable).

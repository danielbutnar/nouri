# Nouri: from evidence to product

This is the synthesis of Nouri's evidence review. It turns eleven area files, one critic review and six verification files into design decisions.

Audience: Daniel. Plain English. Short sentences.

Date: 15 December 2026.

## How to read this file

- **Citations.** "01 [49]" means area file 01, reference 49 in that file's reference list. "05 [R5b]" means file 05, reference R5b. "03 R17" (no brackets) means recommendation R17 in file 03. "gaps §1.3" means section 1.3 of [gaps-and-crosscutting.md](gaps-and-crosscutting.md).
- **Nothing here is new evidence.** Every claim comes from an area file. Each area file names the original study, guideline or web page. Follow the citation to check it.
- **Grades.**
  - **A**: guideline from a recognised body, or consistent meta-analyses of RCTs.
  - **B**: some RCTs, or consistent strong cohorts.
  - **C**: observational, mechanistic, expert opinion, or a Nouri design choice.
- **"App choice"** means a number or rule Nouri picks. No source sets it. It is always grade C.
- **"Unverified"** means an area file could not open the primary source. Do not hard-code these until checked. Section 9 lists the biggest ones.
- **Nouri supports, never replaces, a doctor.** Within nutrition it can be specific. It never diagnoses, and never changes a medicine.

The area files:

| # | File | Topic |
|---|---|---|
| 01 | [01-longevity-everyday-health.md](areas/01-longevity-everyday-health.md) | Longevity, disease prevention, sleep, mood, focus |
| 02 | [02-sport-performance.md](areas/02-sport-performance.md) | Endurance, strength, concurrent training, REDs, sport supplements |
| 03 | [03-body-composition.md](areas/03-body-composition.md) | Energy needs, fat loss, muscle gain, GLP-1 users |
| 04 | [04-who-you-are.md](areas/04-who-you-are.md) | Age, sex, life stage, EFSA reference values |
| 05 | [05-clinical-conditions-symptoms.md](areas/05-clinical-conditions-symptoms.md) | Conditions, symptoms, red flags |
| 06 | [06-medications-supplements.md](areas/06-medications-supplements.md) | Food-drug interactions, medicine identity, supplements |
| 07 | [07-region-diet-choices.md](areas/07-region-diet-choices.md) | Romania/EU, Orthodox fasting, vegetarian and vegan diets |
| 08 | [08-hydration.md](areas/08-hydration.md) | Water intake, heat, exercise, fluid limits |
| 09 | [09-behaviour-safety-regulation.md](areas/09-behaviour-safety-regulation.md) | Adherence, tracking accuracy, eating-disorder safety, EU law |
| 10 | [10-pregnancy-diabetes-vegan-refeeding-stones.md](areas/10-pregnancy-diabetes-vegan-refeeding-stones.md) | Gestational diabetes, vegan pregnancy, refeeding risk, kidney-stone diet |
| 11 | [11-more-medicines-and-support.md](areas/11-more-medicines-and-support.md) | Isotretinoin, antiseizure drugs, corticosteroids, ADHD stimulants, antipsychotics, SSRIs, Romanian support contacts |
| — | [gaps-and-crosscutting.md](gaps-and-crosscutting.md) | Contradictions between files, stacked cases, missing pieces |
| — | [verification/](verification/) (v1-v6) | Re-checks of web-only sources behind hard rules (2026-12-15); see section 9.3 |

---

## 1. What the research says matters most

These are the highest-impact, best-evidenced levers across all goals. They are ordered roughly by how much they matter to a typical adult in Romania. Each one says who it applies to.

| # | Lever | What it means for Nouri | Grade and reason | Source |
|---|---|---|---|---|
| 1 | **Overall eating pattern beats single foods** | Use a Mediterranean-style or DASH-style pattern as the base for everyone. In Spanish RCTs it cut major cardiovascular events by about 28-31% (high-risk adults 55-80, PREDIMED) and 25-28% (mostly men with heart disease, CORDIOPREV). DASH lowers systolic blood pressure by about 5 mmHg in trials. | A: RCTs with hard outcomes plus umbrella reviews | 01 R1; 01 [1, 2, 4, 5] |
| 2 | **Salt below 5 g/day (sodium below 2 g)** | Top lever for Romanians. 45.1% of Romanian adults have hypertension; only 30.8% of treated patients are controlled (SEPHAR III). ESC 2024 and KDIGO 2024 also use under 2 g sodium. | A: WHO and ESC guidance; DASH-sodium RCT | 01 R2; 07 R1-R2; 07 [3]; 05 B1 |
| 3 | **Build the plate from plants: fibre, fruit and vegetables, whole grains, legumes** | Fibre at least 25 g/day (EFSA). Fruit and vegetables at least 400 g/day; benefit seen up to about 800 g. Fewer than 40% of Romanians eat fresh vegetables daily (search extract). | A for EFSA fibre and WHO 400 g; B for dose-response (cohorts) | 01 R4-R7; 04 V4; 07 R3, 07 [7] |
| 4 | **Adherence beats diet type** | Let the user pick the pattern they will keep. Low-fat and low-carb gave similar weight loss at 12 months (DIETFITS, 609 adults: 0.7 kg difference). A network meta-analysis of 121 RCTs agrees. | A: large RCT plus network meta-analysis | 09 R1; 09 [1, 2, 69]; 03 R20 |
| 5 | **Self-monitoring plus goal setting plus feedback** | This is the core behaviour engine. Frequent short logging touches beat long sessions (2.4 vs 1.6 logins/day in people who lost 5% or more). | B: meta-regression of 48 RCTs; one cohort within a trial | 09 R2-R3; 09 [9, 11] |
| 6 | **Limit sugary drinks and free sugars** | Free sugars below 10% of energy, ideally below 5% (WHO). Each daily sugary drink: T2D risk +27% (cohorts). Do not push "diet" drinks as the swap: they were also linked to T2D (+13%) and WHO 2023 advises against sweeteners for weight control. | A for the WHO limit; B for the drink dose-response | 01 R13-R14; 08 R9 |
| 7 | **Processed meat as little as possible; red meat moderate** | WCRF: red meat 350-500 g cooked per week, little or no processed meat. IARC: processed meat Group 1. Contested: NutriRECS rated the evidence low-certainty. Show the uncertainty. | B (contested) | 01 R9-R10; 01 [24, 25, 70] |
| 8 | **Alcohol: never recommend it** | No mortality benefit versus lifetime non-drinkers once bias is handled. WHO Europe: no safe level for cancer. Zero in pregnancy, liver disease and with interacting drugs. | A/B: WHO Europe, bias-adjusted meta-analysis, genetic studies | 01 R17; 01 [39-42, 69]; 04 L3 |
| 9 | **Enough protein, scaled to goal and age** | General adults: EFSA PRI 0.83 g/kg/day as a floor. Lifters: about 1.6 g/kg/day (range 1.4-2.2). Over 65: 1.0-1.2 g/kg/day, at least 1.2 if active. Kidney disease changes this (see section 2). | A that about 1.6 g/kg is a sound default for lifters (ISSN, IOC, meta-analyses); A/B for over-65 (PROT-AGE consensus) | 02 C1; 04 V2, V3; 01 R24; 03 R13, R15 |
| 10 | **In a deficit, lift weights and keep protein up** | Strongest lever for keeping muscle. Higher-protein diets kept 0.43 kg more fat-free mass. Adding resistance training protected fat-free mass and increased fat loss. | A: meta-analyses of RCTs | 03 R11, R17; 03 [22, 27] |
| 11 | **Energy needs come from the weight trend, not an equation** | Start with Mifflin-St Jeor. Then re-estimate from logged intake plus weight trend. Daily weights for more than 28 days narrow the estimate to about ±300 kcal/day. Logs under-report (apps about −200 kcal/day). | B: one validation study plus simulation; A for app under-reporting (meta-analysis) | 03 R1, R4, R5; 09 R10 |
| 12 | **Moderate deficit, slow loss, hard floors** | 500-750 kcal/day below needs (US guideline, adults with overweight/obesity). About 0.5-1% body weight per week. Never below about 1,200 kcal (women) / 1,500 kcal (men) without supervision. No deficits for under-18s, pregnancy, BMI under 18.5 or eating-disorder history. | A for the guideline deficit; B for %/week; C for exact floors (app choice) | 03 R7, R8, R36; 03 Summary 10; 09 R16 |
| 13 | **Carbohydrate scales with training load** | 5-7 g/kg/day for about 1 h/day moderate training; 6-10 for 1-3 h; 8-12 for 4-5 h. During exercise: 30-60 g/h for 1-2.5 h; up to 90 g/h beyond 2.5 h. Strength training at moderate volume needs no extra carbohydrate. | A (ACSM/AND/DC guideline) but bands are expert-derived | 02 A1, B1-B3, C10 |
| 14 | **Low energy availability is the main safety risk in active users** | Screen by symptoms (missed periods for more than 90 days, low libido in men, stress fractures, frequent illness), not by a calculated number. | A: IOC 2023 consensus and 2025 Female Athlete Triad update | 02 F1-F5; 02 [39, 45] |
| 15 | **Only a few supplements have good evidence** | Creatine (3-5 g/day) and caffeine (3-6 mg/kg) for performance. Folic acid before pregnancy. B12 for vegans. Iron only when deficient. Fish-oil capsules are not a general heart pill. | A for creatine and caffeine (ISSN, IOC); A for folic acid; A/B for vegan B12; A for fish-oil null results (VITAL, STRENGTH) | 02 G1-G2; 06 B1-B6 |
| 16 | **Folic acid 400 µg/day for anyone who could become pregnant** | Cut neural tube defects by about 69% (RR 0.31) in RCTs. The EU has no mandatory flour fortification. In one Romanian county, 69.6% of women took no folic acid before pregnancy. | A: Cochrane RCT meta-analysis; USPSTF grade A | 04 L1; 06 B1; 07 R9, 07 [19, 21] |
| 17 | **Vitamin B12 for vegans, and checks for metformin and PPI users** | Vegans: supplement or fortified food is non-negotiable. Metformin roughly doubles the odds of B12 deficiency (OR 2.45). PPIs for 2+ years: OR 1.65. | A/B: EFSA value plus meta-analyses | 07 R10; 06 A16-A17, B2 |
| 18 | **Iron: the biggest sex gap** | EFSA PRI 16 mg/day for premenopausal women, 11 mg/day for men and postmenopausal women. Supplements only after a blood test. | A: EFSA DRV | 04 V6, L21; 04 Rule 19 |
| 19 | **A short list of food-drug interactions really matters** | Vitamin K antagonists (keep greens steady), grapefruit with some CYP3A4 drugs, tyramine with MAOIs, potassium with spironolactone and similar drugs, timing rules for levothyroxine, bisphosphonates, some antibiotics and oral semaglutide, salt and fluid with lithium. | Mixed: A for grapefruit-simvastatin PK and several label rules; B/C for others (see section 5) | 06 Summary 1; 06 A1-A26 |
| 20 | **Caffeine: within EFSA limits and away from bedtime** | 400 mg/day (adults), 200 mg single dose, 200 mg/day in pregnancy and breastfeeding. Stop caffeine about 8-9 hours before bed. | A for EFSA limits; B for timing (meta-analysis of small lab studies) | 01 R18-R20; gaps §1.1 |
| 21 | **Hydration: modest default, all drinks count, never overdrink** | Drinks about 1.6 L (women) and 2.0 L (men), derived as 80% of the EFSA total-water AIs (EFSA estimates 20-30% of water comes from food, so 1.4-1.6 / 1.75-2.0 L). Coffee, tea and milk count. In sport, overdrinking (hyponatraemia) is the dangerous error; "drink to thirst" is the safe default. | A for EFSA values and sport consensus; B for "all drinks count" (two RCTs in men) | 08 R1, R7, R10-R11; gaps §1.6 |
| 22 | **Older adults need a different default** | More protein, drinks offered proactively (1.6 L women, 2.0 L men), no weight-loss diet unless obese with weight-related problems, and screening for appetite loss. | A/B: ESPEN geriatric guideline, PROT-AGE | 01 R24, R30; 04 L14-L16; 08 R5-R6 |
| 23 | **Screen for eating-disorder risk before showing numbers** | SCOFF (5 yes/no items, 2+ = positive): sensitivity 84-86%, specificity 80-83% in adults. Weaker in men. Numbers are opt-in. | A for test accuracy; C for the gate itself (USPSTF found screening benefit unproven) | 09 R14-R16; 05 F3 |
| 24 | **Red flags override every other rule** | Unintentional weight loss (more than 5% in 6 months or more than 10% beyond 6 months, GLIM), dysphagia, GI bleeding, chest pain, severe hypoglycaemia, missed periods in active women. | A for GLIM thresholds as clinical consensus; B as an app referral trigger | gaps §1.5; 05 red flags |

---

## 2. How goals combine

### 2.1 The model: a base layer plus goal modules plus safety caps

Daniel's goals are longevity, endurance, strength, body composition and everyday health. A person can hold several at once. The research suggests one model.

1. **Base layer (always on): everyday health and longevity.** Eating pattern, salt, fibre, plants, sugar, alcohol, caffeine, hydration and the reference values for the person's age, sex and life stage. Every goal sits on top of this. Area 01 says the pattern stays the same for fat loss and only an energy deficit is added (01 "Goals" modifiers).
2. **Goal modules (add or raise targets).** Each module changes a few numbers:
   - *Strength / muscle gain:* protein to about 1.6 g/kg, surplus 10-20%, gain 0.25-0.5% body weight per week (02 C1, C8; 03 R19).
   - *Endurance:* daily carbohydrate by training load, in-session fuel, sweat-rate hydration (02 A1, B1-B4; 08 R12).
   - *Body composition (fat loss):* deficit, rate cap, protein 1.2-1.6 g/kg (higher if lean and lifting), resistance training (03 R7-R12, R17).
   - *Concurrent:* both protein and carbohydrate modules, plus session spacing (02 E1-E6).
3. **Person modifiers.** Age, sex, life stage, diet pattern and region change the base values (04, 07).
4. **Safety caps (cannot be overridden by goals).** Conditions, medicines, clinician-set limits, eating-disorder status and red flags.

When modules disagree, area 05 gives a precedence order. Nouri should adopt it as written (05 "Safety design"):

1. Red flags.
2. Allergy and medication safety.
3. Clinician-entered targets.
4. Organ-failure conditions (CKD, heart failure, cirrhosis).
5. Metabolic conditions.
6. User goals (sport, body composition).
7. General healthy eating.

Grade C: this is an expert design rule, not a tested one. Its logic matches every conflict in the area files: safety first, then medicine, then goals.

Two more rules come from the critic review:
- **Stacked conditions take the strictest rule** (gaps §2).
- **Targets are ranges, not single numbers.** When two modules overlap, the target is the overlap. When they do not overlap, the higher-precedence module wins and Nouri says why. (App choice, C.)

### 2.2 Where goals conflict, and how Nouri resolves each

| Conflict | Evidence on each side | Nouri's resolution | Grade |
|---|---|---|---|
| **Protein in mid-life: longevity vs strength** | Against high protein: one NHANES analysis (ages 50-65) linked high protein to +75% overall mortality, weaker when protein was plant-based (01 [48]). For: a meta-analysis of 32 cohorts (715,128 people) found total protein linked to slightly *lower* mortality and plant protein lower still (01 [47]). Lifters gain more lean mass at about 1.6 g/kg (02 [18, 78]). | No protein restriction for healthy adults. Lifters get about 1.6 g/kg (range 1.4-2.2). Nudge toward plant protein for everyone. Default cap 2.0 g/kg for general users; up to 2.2 g/kg for resistance-trained users in a deficit; higher only if the user opts in (gaps §1.8; 01 Conflict 3; 02 Conflict 2). | B for the default; C for the cap (app choice) |
| **Protein: older adult vs kidney disease** | PROT-AGE raises protein after 65 except eGFR below 30 (01 R24). KDIGO 2024 suggests 0.8 g/kg in CKD G3-G5 (Rec 3.3.1.1, 2C) but also says "in older adults with underlying conditions such as frailty and sarcopenia, consider higher protein and calorie dietary targets" (PP 3.3.1.5). These clash at eGFR 30-59. | Anyone who reports CKD of any stage: no automatic raise above 0.8 g/kg (app safety choice, stricter than KDIGO); if older and frail or sarcopenic, prompt the user to ask their clinician for a higher target. Dialysis: no default at all (gaps §1.3; 05 Rule 15). | B/C (KDIGO 2C; practice point C; confirmed in the KDIGO 2024 PDF p. S157, verification/p-kidney-who.md) |
| **Protein in a deficit: athletes vs GLP-1/obesity advisory** | ISSN: 2.3-3.1 g/kg (2017) or 1.9-3.2 g/kg (2026) for lean trained people cutting (02 C2). GLP-1 advisory: avoid prolonged intake at or above 2 g/kg/day (03 Conflict 4). Different populations. | Lean, trained, healthy: higher range allowed. Obesity: compute on adjusted weight or fat-free mass (03 Rule 14). Never high protein with kidney disease. | B/C |
| **Fat loss vs endurance and strength performance** | Deficits risk low energy availability and muscle loss (02 F1-F7; 03 R8). | Loss capped at 1% body weight per week, 0.7% if lean and lifting. Protect carbohydrate around key sessions. Warn if carbohydrate falls below 3 g/kg, protein below 1.2 g/kg or fat below 0.5 g/kg in daily trainers (02 Rules 18, 22; 03 Rule 9). REDs symptoms stop the deficit (02 Rule 20). | B for rate; C for floors |
| **Endurance carbohydrate vs "limit sugars"** | In-session fuel of 30-90 g/h is mostly sugars (02 B2-B3). WHO free sugars below 10% (01 R13). | Count in-session sport fuel separately from everyday free-sugar nudges. Sugar nudges apply to daily eating, not to fuel during long sessions. | C (app choice; no source addresses this directly) |
| **Concurrent training interference** | On average no blunting of muscle size or maximal strength; explosive strength modestly blunted (SMD −0.28), mainly in the same session (02 E1-E2). | If strength or power is the priority, suggest 3+ hours between sessions or weights first. Do not tell users cardio "kills gains". | A for "no average interference"; C for sequencing |
| **Caffeine: performance vs sleep** | 3-6 mg/kg about 60 min before exercise helps (02 G1). Caffeine cuts sleep by about 45 min; stop about 8.8 h before bed (01 R20). 02 used an unverified 6 h figure. | One value for the whole app: "about 8-9 hours before bed" (gaps §1.1). Evening sessions get a sleep warning. | B |
| **Fasting / time-restricted eating for longevity vs muscle, age and safety** | IF and TRE work about as well as normal calorie restriction for weight; no proven longevity effect (01 R27; 03 R21). | Offer as a choice, never as superior. Block for pregnancy, BMI below 18.5, eating-disorder history, type 1 diabetes, insulin or sulfonylurea use without doctor approval (01 Rule 19). | A for "equal, not better"; C for the blocks |
| **Weight loss vs older age** | ESPEN: no weight-loss diet after 65 unless obese with weight-related problems, and then with exercise (01 R30). | Over-65s get no weight-loss plan unless BMI is in the obese range. Combined aerobic plus resistance training if they do diet (03 R18). | A |
| **Sport sodium vs salt limit** | Long or hot sessions: about 300-600 mg/h sodium (02 B8). Everyday salt below 5 g/day (01 R2). | Count sport sodium separately from the daily food salt target. For users with hypertension, heart or kidney disease, no sport-sodium advice without their doctor. | C (app choice) |
| **Hydration: "drink more" vs clinician fluid limits** | Kidney stones, cystitis and heat favour more fluid (08 R16-R17, R25). Heart failure, dialysis, SIAD and cirrhosis can need less (08 R21-R24). | A clinician-set fluid limit overrides everything. If a fluid-limiting condition is reported without a limit, set no target and ask the user to get one (08 Rules 1-2). | A/C |
| **Orthodox fasting vs protein, calcium and B12 targets** | Fast days remove meat, dairy and eggs; calcium falls (07 [25, 26]); protein quality per meal drops (02 modifiers). | Targets do not change on fast days. Calcium stays at the EFSA PRI of 950-1000 mg (gaps §1.7). Plan legumes, grains, tofu, tahini and fish on fish days (07 Rule 10). | A for DRVs; B for fasting data (small Greek studies) |
| **Body-composition tracking vs eating-disorder risk** | Tracking helps weight loss in screened adults with obesity (09 R17). It is linked to more disordered eating in young and at-risk people (09 [39-41]). | Screen first. Numbers opt-in. Weigh-ins weekly by default; daily only for adults with obesity in weight-loss mode (09 R15-R17). | B/C |
| **GLP-1 users: weight loss vs muscle and nutrient loss** | About a quarter to over a third of weight lost is lean mass; intake falls 16-39% (03 Summary 9). | GLP-1 mode: protein first (1.2-1.5 g/kg), resistance training 3x/week, micronutrient check below 1,200/1,800 kcal, prescriber contact if intake stays below 1,000 kcal (03 Rules 7, 21-22). | C (expert consensus) |

---

## 3. What Nouri must know about a person

### 3.1 Design principle

Asking too much up front hurts adherence. Asking too little makes advice unsafe. So Nouri should ask in three tiers. (Tiering is an app choice, C. It follows area 09's finding that logging burden and autonomy drive adherence, 09 [9, 11].)

- **Tier 0, core onboarding (about 2 minutes).** Needed for safe defaults for anyone.
- **Tier 1, just-in-time.** Asked the first time a goal or feature needs it.
- **Tier 2, optional deeper profile.** Improves precision. Never required.

Store all health data locally by default, with separate explicit consent per category (09 R21; GDPR Art. 9(2)(a) per 09 [61]).

### 3.2 Tier 0: core onboarding

| Field | Why | Rules it unlocks | Source |
|---|---|---|---|
| Date of birth | Age bands change calcium, protein, fluids and safety rules. Under 18 blocks deficits. Under 16 needs parental consent in Romania. | Protein over 65; calcium 18-24 vs 25+; no-deficit rule for minors; older-adult hydration | 04 inputs; 03 Rule 1; 09 Rule 1 |
| Sex at birth (asked inclusively; "use different reference" option) | EFSA values differ for iron, vitamins A and E, magnesium, B6, zinc, energy and water. | Iron 16 vs 11 mg; water target; RMR equation | 04 inputs; 04 modifiers |
| Height and weight | Protein and many sport targets are per kg. BMI under 18.5 blocks deficits. | All g/kg targets; BMI gate; weight-trend engine | 03 inputs; 02 inputs |
| Country and city | EU vs US reference values, vitamin D season, fortification, heat alerts, food database, brand names. | EFSA vs NAM water; vitamin D season prompts; folic acid counting in US; heatwave prompts | 07 inputs; 08 inputs; 06 inputs |
| Main goals (multi-select) | Selects goal modules. Goal setting is a core behaviour technique. | Section 2 modules | 09 [9]; 02 inputs |
| Pregnant, breastfeeding, trying to conceive, or could become pregnant | Changes energy, protein, folate, iodine, B12, choline, caffeine, alcohol, food safety. Blocks deficits and fasting plans. | Pregnancy rule pack; folic acid reminder; caffeine 200 mg cap | 04 Rules 2-11 |
| Eating pattern: omnivore, vegetarian, vegan, other; religious fasting (Orthodox level, Ramadan, other) | Diet pattern sets B12, iodine, iron, calcium and protein checks. Fasting changes allowed foods by date. | Vegan B12 and iodine rules; Orthodox calendar planning; VKA fasting warning | 07 inputs; gaps §2.2 |
| Food allergies (EU 14) and severity | Hard recipe filter; severe allergy means no "small amounts" logic. | Allergen filter | 05 inputs; 05 Rule 30 |
| Short conditions checklist (diabetes, hypertension, kidney disease, heart failure, liver disease, coeliac, eating disorder, other) | Routes to condition rule packs and switches on safety rules. | Condition packs in 05; salt substitute blocks; fluid-limit gate | 05 inputs |
| Medicines by name (mapped to active ingredient INN + WHO ATC code); "none" is one tap | Drives every interaction and timing rule. | Section 5.3 and 5.4 rules | 06 inputs; 06 Summary 11 |
| "Has a doctor set a fluid, protein, potassium or other diet limit?" | Clinician targets override app defaults. | Clinician-set fields | 08 Rule 1; 05 inputs |
| Eating-disorder history plus SCOFF (5 items) | Must come before any calorie, macro or weight feature. | Numbers on/off; deficit gate | 09 R14-R16; 05 F3 |
| Show numbers or not | Numbers are opt-in. | Hide-numbers mode | 09 R15 |
| Activity level (rough) and whether the person trains | Energy starting guess; sport modules. | PAL; sport rules | 03 inputs; 02 inputs |

### 3.3 Tier 1: asked just-in-time

| Field | Asked when | Why and rules it unlocks | Source |
|---|---|---|---|
| Training types, sessions per week, duration, intensity, session timing | Sport goal selected | Carbohydrate bands, in-session fuel, concurrent spacing, MET energy estimate | 02 inputs; 02 Rules 1-9, 23, 34 |
| Upcoming event date and duration | Endurance goal | Carbohydrate loading and race fuelling | 02 Rule 4 |
| Menstrual status (regular, irregular, absent, postmenopausal, hormonal contraception) | Female and (sport goal or deficit or iron features) | REDs red flag; iron target | 02 inputs; 04 inputs |
| Resistance training days and years | Body-composition or strength goal | Protein level, rate of loss, recomposition | 03 inputs |
| Waist circumference (with how-to) | Body-composition goal or cardiometabolic risk | Waist-to-height ratio | 03 R29 |
| Kidney disease stage or eGFR | Kidney disease ticked, or age 65+ with protein raise, or creatine request | Protein caps; salt substitute and creatine blocks | 05 C1; 06 Rule 29 |
| Insulin, sulfonylurea, SGLT2 inhibitor, GLP-1 detail and dose | Diabetes or weight medicine reported | Hypoglycaemia rules; ketogenic block; GLP-1 mode | 05 Rules 3-7; 03 Rule 21 |
| Timing of key medicines (levothyroxine, bisphosphonate, oral semaglutide, rivaroxaban, lithium, weekly methotrexate day) | Those medicines reported | Timing reminders | 06 inputs |
| Supplements and doses (incl. herbal products, teas) | Any supplement or interaction feature | Upper-limit stacking; supplement-drug rules | 06 inputs; 06 Rule 25 |
| Alcohol (drinks per week, binge days) | Liver disease, diabetes on insulin or sulfonylurea, metformin (SmPC: alcohol intoxication raises lactic acidosis risk, especially with fasting), VKA, metronidazole, MAOI, gout, pregnancy, or longevity goal | Alcohol rules | 01 inputs; 06 inputs |
| Usual bedtime and wake time | Caffeine or sleep features | Caffeine cut-off | 01 inputs |
| Kidney stones history | Hydration features | 2.5-3.0 L/day target | 08 Rule 6 |
| Pre-pregnancy weight, trimester or due date | Pregnant | Weight-gain range; trimester increments | 04 inputs |
| Smoking | Supplement features | Beta-carotene warning | 04 Rule 21 |

### 3.4 Tier 2: optional deeper profile

| Field | Why | Source |
|---|---|---|
| Lab values (HbA1c, eGFR, LDL, potassium, ferritin, B12, TSH, 25(OH)D, INR) | Context and trends. Never a diagnosis. Romania uses both mmol/L and mg/dL; store both. | 05 inputs; 05 modifiers; gaps §5 |
| Home blood pressure | Trend display | 05 inputs |
| Body-fat % and method | Fat-free-mass-based protein; wide error band | 03 R32 |
| Weight history | Maintenance risk and context | 03 inputs |
| Symptom diary (bloating, stool, reflux, headache, cramps, sleep, energy, mood) | Symptom-diet links; IBS reintroduction | 05 inputs |
| Type of salt at home (iodised, coarse "sare grunjoasă", sea salt) | Non-iodised salt undermines the iodine law | 07 inputs |
| Sun exposure, skin type, clothing cover | Vitamin D need | 07 inputs |
| Usual mineral water brand | Sodium counting | 08 inputs |
| Sweat test (pre/post session weight) | Personal sweat rate | 02 inputs; 08 R12 |
| Family history (dementia, early CVD, colorectal cancer) | Framing only | 01 inputs |
| Budget and preferred stores | Price-aware recipes | 07 inputs |
| Daily routine anchors (meal times, cooking) | If-then habit plans | 09 inputs |
| Gender identity and hormone therapy | Explain that reference values are set by sex; suggest clinician input for iron and bone | 04 modifiers |

---

## 4. What Nouri should track

### 4.1 Principles

- **Everything logged is an estimate.** Apps under-estimate energy by about 200 kcal/day against reference methods (09 [26]). Show ranges (09 R10).
- **Frequent short touches beat long sessions** (09 R3).
- **Use the lowest-burden method that is good enough for the decision.** Photo AI is fine for approximate logging. It is not fine for insulin dosing (best general models: energy error about 36%; carbohydrate within ±10 g in only 57% of meals in one preprint) (09 R11-R12).
- **Barcodes beat photos for packaged food** (09 R13).
- **Use 7-day averages.** Most targets (salt, fibre, protein, sugar) are judged on weekly averages, not single days (01 tracking table).

### 4.2 Daily

| What | Lowest-burden method | Why | Source |
|---|---|---|---|
| Meals | Photo as a first draft, then confirm items and portion; barcode for packaged food; ask one question for large plates, drinks and mixed dishes | Feeds food groups, fibre, salt, protein, sugar | 09 R11, R13; 09 Rule 9 |
| Drinks | One-tap presets (cup 150 mL, glass 250 mL, bottle 500 mL); caffeine, sugar, alcohol derived | Fluid, caffeine and sugar totals | 08 tracking table |
| Caffeine and time of last dose | Derived from drinks | 400/200 mg limits; sleep cut-off | 01 tracking; 08 R8 |
| Habit ticks ("did the if-then plan happen?") | One tap | Habits take a median of about 66 days | 09 R6 |
| Training session | Manual or synced (HealthKit, Health Connect, Strava/Garmin/Polar) | Carbohydrate band, energy estimate | 02 tracking; 02 data sources |
| Body weight (only if opted in) | Scale or manual | Adaptive energy estimate needs daily weights for 28+ days for ±300 kcal/day | 03 R4; 03 tracking |
| Medicine timing (optional) | Reminder tap | Levothyroxine, bisphosphonate, iron timing | 06 tracking |
| Fasting-day type (Orthodox users) | Calendar auto-fill | Adjust meal plans | 07 tracking |

### 4.3 Weekly

| What | Method | Why | Source |
|---|---|---|---|
| Food-group summary, fibre, salt, free sugar, saturated fat, protein g/kg | Computed 7-day averages | Base-layer rules | 01 tracking |
| Diet-quality score (AHEI-2010 or aMED for EU users) | Computed; show trend only | Validated against mortality in cohorts, but never validated from app logs | 01 diet-quality scores |
| Ultra-processed share | NOVA tag per food (Open Food Facts) | Label as approximate | 01 R15 |
| Weight trend and rate of change | Smoothed 7-14 day average | Rate caps; GLIM red flag | 03 tracking |
| Short check-in: energy, sleep, mood, soreness, illness, satisfaction with app | 1-2 items | REDs signals; early sign of harm | 02 tracking; 09 tracking |
| Logging adherence (days logged) | Automatic | Adherence is the main driver | 09 tracking |
| Alcohol | Weekly total | Longevity, liver, gout, diabetes rules | 01 tracking |
| Leafy greens servings (VKA users only) | Food log | Keep vitamin K steady | 06 tracking |
| Appetite score (65+) | 1-5 tap | Malnutrition risk | 04 tracking |

### 4.4 Every 2-4 weeks, monthly, or when available

| What | How often | Why | Source |
|---|---|---|---|
| Adaptive energy estimate (TDEE) | Update every 1-2 weeks; change targets at most every 2-4 weeks | Avoid over-reacting to noise | 03 tracking |
| Waist circumference | Every 4 weeks | Waist-to-height ratio; fat loss shows even when the scale stalls | 03 tracking |
| Strength (key lifts) | Every 2-4 weeks if lifting | Muscle retention proxy | 03 tracking |
| Home body-fat % | Monthly at most | Trend only; wide error | 03 R32 |
| Menstrual cycle | Each cycle (opt-in) | Early REDs signal | 02 tracking |
| Medication and supplement list | Monthly prompt and on any change | New interactions; upper-limit stacking | 06 tracking |
| SCOFF re-screen | Every 3 months if numbers are on (09); every 6 months otherwise (05); and on any red-flag trigger | Eating-disorder safety | 09 tracking; 05 tracking |
| Life-stage flags | Trimester auto-updates; re-ask every 3 months | Targets change | 04 tracking |
| Lab values | When the user has them | Context only | 05 tracking |
| Weather and heat alerts | Daily, automatic | Heatwave prompts | 08 tracking |

### 4.5 What not to track by default

- Daily weighing for young adults with weight or shape concern. It predicted compensatory behaviours (OR 3.90) in weight-concerned college students (09 [45]; 09 Rule 6).
- Calories for under-18s, positive screens or eating-disorder history (09 R16).
- Urine colour for over-65s. ESPEN says simple signs "shall NOT" be used (grade A) (08 R6).
- "Biological age". No agreed validation standard exists (01 Conflict 11).
- Streaks that reward drinking large volumes. Water-loading is a known eating-disorder behaviour (08 Summary; 08 Rule 22).

---

## 5. The rule engine

### 5.1 How every rule is stored

Each rule is a record with (05 "Safety design"):

- Source ID and year, evidence grade, population, exclusions.
- Which fields a clinician can override.
- A "last reviewed" date. ADA updates every January, so ADA rules need an annual review job. The 2027 Standards (Diabetes Care 2027;50 Suppl 1) are already published; ADA-based rules (A1–A11, F4) cite 2026 and should be re-checked against 2027.
- The phrase "supports, does not replace, your doctor" and a link to the source.
- A severity: **nudge** (gentle suggestion), **warn** (clear message), **block** (refuse and refer) (01 Rules).

Rules run in the precedence order from section 2.1.

Examples below are concrete. Unless marked, numbers are the area file's.

### 5.2 Targets

1. **Protein by age and goal.** IF age 65+ AND no CKD THEN protein at least 1.0 g/kg (1.2 if active; 1.2-1.5 if ill). IF CKD of any stage THEN no automatic raise above 0.8 g/kg (KDIGO 2024 Rec 3.3.1.1, 2C, for G3-G5; KDIGO 2022 Rec 3.1.1, 2C, for diabetes plus CKD at any non-dialysis stage; otherwise an app safety choice); the clinician sets it. IF CKD AND older AND frail or sarcopenic THEN say "ask your clinician whether you need a higher protein target" (KDIGO PP 3.3.1.5 says consider higher targets; no number). (04 Rule 12; gaps §1.3; verification/v1.) Grade A/B for older adults; B/C for the CKD rule.
2. **Fat-loss deficit.** IF goal is fat loss AND no hard stop THEN target = estimated TDEE − 500 kcal (range 500-750), never below 1,200 kcal (women) or 1,500 kcal (men) without supervision. IF target falls below 1,200 (women) or 1,800 (men) THEN add a micronutrient check. (03 Rules 5-7.) Grade A for the deficit; C for floors.
3. **Daily carbohydrate for endurance.** IF planned training today is about 1 h moderate THEN 5-7 g/kg; 1-3 h moderate-to-high THEN 6-10 g/kg; 4+ h THEN 8-12 g/kg. (02 Rules 1-3.) Grade A.
4. **Iron by sex and life stage.** IF female, 18+, not postmenopausal THEN 16 mg/day; IF pregnant or breastfeeding THEN 16 mg/day; IF age 12-17 THEN 11 mg/day (boys) or 13 mg/day (girls); ELSE 11 mg/day. (04 Rule 1; verification/v5.) Grade A.
5. **Pregnancy increments.** IF pregnant THEN energy +70 / +260 / +500 kcal/day by trimester; protein +1 / +9 / +28 g/day; folate 600 µg DFE; iodine 200 µg; B12 4.5 µg; choline 480 mg; DHA +100-200 mg. (04 Rules 3-4.) Grade A.

### 5.3 Food choices

1. **Salt.** IF 7-day average salt above 5 g/day THEN name the user's top 3 salt sources and suggest swaps. IF hypertension THEN put salt reduction above other goals. (01 Rule 1; 07 Rules 8-9.) Grade A.
2. **Fibre and plants.** IF 7-day fibre below 25 g/day THEN suggest one extra serving of legumes, whole grains or vegetables per day. IF fruit and vegetables below 400 g/day THEN nudge toward 400 g. (01 Rules 3-4.) Grade A.
3. **Processed and red meat.** IF processed meat on more than 2 days/week THEN suggest swaps to poultry, fish, eggs, legumes or nuts. IF cooked red meat above 500 g/week THEN nudge toward 350-500 g. (01 Rules 5-6.) Grade B (contested).
4. **Pregnancy food safety.** IF pregnant THEN exclude liver products, unpasteurised dairy, raw or undercooked meat, raw fish dishes and runny eggs from recipes; add "reheat until steaming" to leftovers. (04 Rules 7-8.) Grade A/B.
5. **Orthodox fast days.** IF strict fast day (no oil, wine, fish) THEN plan legumes + whole grains + nuts/seeds + a calcium source; IF fish allowed THEN suggest oily fish. Calcium target stays at the EFSA PRI. (07 Rule 10; gaps §1.7.) Grade B.

### 5.4 Interactions (food, drink and supplement with medicines)

All medicines are matched by INN and ATC code, not by brand (06 Summary 11).

1. **Vitamin K antagonists** (acenocoumarol, warfarin, phenprocoumon). Show "keep greens steady from week to week; avoid sudden big changes or very large amounts". Advise avoiding cranberry juice and supplements. IF the user also starts semaglutide THEN say "tell your anticoagulation clinic" (EMA PSUSA 2024: INR may fall). Block any vitamin K or K2 supplement and flag multivitamins with vitamin K. IF the user turns on an Orthodox or other fasting calendar THEN show once at the start and once at the end: "Big diet changes can change your INR. Tell your anticoagulation clinic." Do not apply this rule to DOACs. (06 Rules 1-2; gaps §2.2.) Romanian acenocoumarol labels (Trombostop, Sintrom RCP 4.5) also say patients should not drink alcohol: show "avoid alcohol; ask your anticoagulation clinic". Grade B for "avoid sudden changes or very large amounts" and for cranberry (Romanian Trombostop RCP 4.5, opened: cranberry juice "este interzis"; verification/p-medicines); C for the "keep steady" mechanism; B for the K2 block and the semaglutide note (EMA PSUSA, extract).
2. **Grapefruit.** IF the drug is on the grapefruit list (at least simvastatin, lovastatin, felodipine, ciclosporin; full list from a licensed database) AND the user logs grapefruit, pomelo or Seville orange THEN alert. Do not suggest spacing doses: the effect lasts more than 24 hours. (06 Rule 5; 06 A6.) Grade A.
3. **Potassium salt substitutes (merged rule).** Hard block for: CKD any stage, potassium-sparing diuretics, MRAs (spironolactone, eplerenone, finerenone), potassium supplements, trimethoprim, known high potassium, heart failure. ACE inhibitor or ARB without CKD: do not suggest; "ask your doctor first". Everyone else: may mention it after first cutting total salt. Pregnancy and children: do not suggest. WHO 2025 makes no recommendation for them (its conditional recommendation covers adults in the general population only), so this block is an app choice. Do not suggest it for family meals if anyone in the household is at risk of high potassium (WHO). WHO also limits the recommendation to settings where health systems can promptly detect and manage kidney disease (WHO healthy diet fact sheet 2026). (gaps §1.4; 01 R3; verification/v5 and p-kidney-who: WHO fact sheets opened, guideline PDF on iris.who.int still blocked.) Grade C for the merge.
4. **MAOIs and linezolid.** Turn on a tyramine filter: aged cheese, cured or fermented meats, tap beer, large amounts of soy sauce, spoiled leftovers. (06 Rule 6.) Grade B.
5. **SGLT2 inhibitors.** IF the user picks very low-carb or ketogenic AND takes an SGLT2 inhibitor THEN block: "Ask your doctor first. This combination can cause ketoacidosis." Also block "train low" plans. (05 Rule 3; gaps §2.1; 06 A27.) Grade B for the ketogenic block (US Jardiance label names "ketogenic diet"; ADA Standards S9 "should be avoided", snippet only; the full-text ADA/EASD/JBDS/AACE/DTS consensus 2024 names very-low-carbohydrate diets, prolonged fasting, dehydration and excessive alcohol as risk factors, and ADA/EASD 2026 advises pausing SGLT2 inhibitors during prolonged fasting or carbohydrate restriction; verification/p-diabetes.md). Grade A for warning on fasting, restricted food intake, severe dehydration and alcohol (EU SmPC 4.4 of Forxiga, Jardiance and Xigduo, opened in verification/p-medicines; the EU text does not name ketogenic diets).

### 5.5 Timing

1. **Levothyroxine.** Tablet on waking with water; food and coffee at least 30 min later (EU label: "at least half an hour before breakfast"; 30-60 min is US wording); calcium, iron, magnesium and antacids at least 4 h apart (UK SmPC: 4-5 h; the Romanian Euthyrox RCP says at least 2 h for aluminium, iron and calcium, so 4 h is the stricter Nouri choice); soy and coffee also kept apart (soy is in the Romanian Euthyrox RCP 4.5; no label wording on coffee, grade C). IF the user also takes oral semaglutide THEN say "ask your doctor whether your thyroid tests need checking" (Rybelsus SmPC 4.5: thyroxine exposure +33%). Consistency matters more than clock time; bedtime dosing is an option with the doctor's agreement. (06 Rule 9; 05 E3.) Grade B (UK SmPC search extracts, verification/v3; Romanian Euthyrox RCP opened, verification/p-medicines; gaps §1.9).
2. **Oral bisphosphonates.** Plain water only, upright, at least 30 min (alendronate, risedronate) or 60 min (ibandronate tablet) before any food, drink or medicine. Coffee or orange juice cut absorption about 60%. (06 Rule 10; 06 A14.) Grade A for the alendronate absorption data (Gertz 1995); B for the label timing (EU Bonviva and Fosavance SmPCs opened, verification/p-medicines: ibandronate needs a 6 h fast with no other oral medicines and plain low-calcium water; alendronate with a full glass, ≥200 ml, of plain water, not mineral water).
3. **Fluoroquinolones and tetracyclines.** For the course: flag dairy, calcium-fortified drinks and mineral supplements near the dose. Ciprofloxacin with milk or yoghurt: absorption down 30-36%. (06 Rule 11; 06 A13.) Grade B. The exact window per drug is unverified.
4. **Caffeine and sleep.** IF last caffeine is less than about 8-9 hours before usual bedtime AND the user reports poor sleep THEN suggest an earlier cut-off. (01 Rule 14; gaps §1.1.) Grade B.
5. **Medicine schedule clashes.** IF the user has two or more medicines with timing rules that may clash (for example levothyroxine plus a bisphosphonate) THEN do not build a timetable. Say "ask your pharmacist for a schedule". (gaps §2.5.) Grade C.

### 5.6 Hydration

1. **Clinician limit wins.** IF a clinician-set fluid limit exists THEN target = that limit; disable all "drink more" prompts, heat boosts and streaks. IF heart failure, dialysis, SIAD or cirrhosis with ascites is reported without a limit THEN set no target. (08 Rules 1-2.) Grade A/C.
2. **Default by region.** EU: drinks 1.6 L (women) / 2.0 L (men), shown as total water 2.0 / 2.5 L. US: NAM 2.2 / 3.0 L drinks. Pregnancy +0.3 L; breastfeeding +0.6-0.7 L. (08 Rules 3-4; gaps §1.6.) Grade A for EFSA total water (2.0 / 2.5 L, +300 / +700 mL; verification/v5). The drinks split is derived as 80% of total water, not an EFSA value: grade B.
3. **Older adults.** IF 65+ THEN spaced prompts with meals, floor of 1.6 L (women) / 2.0 L (men) unless rule 1 applies, and hide the urine-colour feature. (08 Rule 5.) Grade B.
4. **Exercise.** IF no sweat test THEN "drink when thirsty; do not drink so much that you gain weight". IF pre/post weights are logged THEN compute sweat rate; warn if the user gained weight. (08 Rules 10-11.) Grade A.
5. **Hard cap.** No suggestion above 1.0 L in any hour (Nouri cap) or about 11 L in a day. Heat prompts add "ask your pharmacist whether your doses need review" for diuretics, ACE inhibitors/ARBs, anticholinergics or antipsychotics. (08 Rules 9, 14.) Grade C.

### 5.7 Supplements

1. **Upper-limit stacking.** Sum food + fortified food + supplements. Warn above EFSA limits: vitamin D 100 µg, B6 12 mg, selenium 255 µg, supplemental magnesium 250 mg, preformed vitamin A 3,000 µg RE, calcium 2,500 mg, folic acid 1,000 µg; total iron above the 40 mg "safe level". (04 Rule 20; 06 Rule 25.) Grade A (magnesium value from a search summary).
2. **Folic acid.** IF the user could become pregnant AND no folic acid logged THEN remind: 400 µg/day before conception through about week 12. (07 Rule 5; 06 Rule 22.) Grade A for the dose; timing partly unverified.
3. **Vegan B12.** IF vegan AND no B12 supplement or fortified food logged for 3 days THEN flag "B12 needed". (07 Rule 3.) Grade A/B.
4. **Vitamin D.** Do not auto-suggest a dose. Show the EFSA AI (15 µg, 600 IU). From October to April in Romania, say "a winter supplement at this level is common in Romania; ask your GP or pharmacist." (gaps §1.10.) Grade C. This replaces 07 Rule 1, which auto-suggested 800-1000 IU.
5. **Creatine and adulteration.** Creatine 3-5 g/day; warn about 1-2 kg water weight; IF kidney disease THEN do not recommend. IF a product is "sexual enhancement", "fat burner" or "muscle building/pro-hormone" THEN show an adulteration warning. (02 Rule 26; 06 Rule 28.) Grade A for creatine efficacy; B for adulteration (FDA found 776 adulterated products).

### 5.8 Red flags (stop and refer)

1. **Unintentional weight loss.** IF the user did not try to lose weight AND lost more than 5% in 6 months or more than 10% over a longer time THEN stop any deficit and show "see your doctor". For over-65s, an earlier soft nudge at 5% in 3 months (app choice). (gaps §1.5.) Grade A for the GLIM thresholds; B as a trigger.
2. **Missed periods.** IF a training woman reports no period for more than 90 days (not pregnant, breastfeeding, menopausal or on an LNG-IUS) THEN pause deficit advice and show "see a doctor". (02 Rule 20; gaps §1.11.) Grade A.
3. **Hypoglycaemia.** IF on insulin or a sulfonylurea AND glucose below 70 mg/dL (3.9 mmol/L) THEN show the 15-15 rule. IF below 54 mg/dL (3.0 mmol/L) THEN treat as above with a stronger warning (Level 2). IF confusion, seizure, unconsciousness or needing help (Level 3, no glucose threshold) THEN urgent alert, "call 112 if unconscious". (05 Rules 5-6.) Grade A for the level definitions (ADA/EASD T1D consensus 2026 and ISPAD 2022, full texts); B for the dose, which is about 15 g (5–10 g on automated insulin delivery) per the ADA/EASD T1D consensus 2026 full text (verification/p-diabetes.md). ADA Standards 2027 Section 6 full text still not opened.
4. **Eating-disorder signals.** IF SCOFF 2+ OR purging, laxative misuse, compensatory exercise, or the user says they feel controlled by the app THEN hide numbers, pause deficits, show support resources, suggest a GP. (09 Rules 3-4; 09 red flags.) Grade C.
5. **Very low intake / refeeding risk.** IF any NICE CG32 single criterion (BMI <16; unintentional weight loss >15% in 3-6 months; little or no intake >10 days) OR two or more of (BMI <18.5; weight loss >10% in 3-6 months; little or no intake >5 days; alcohol misuse or insulin/chemotherapy/antacids/diuretics) OR any ASPEN 2020 significant-risk criterion is met, OR SCOFF is positive with any low-intake signal, THEN freeze energy targets, never generate a refeeding plan, and refer for blood tests. (10 Rules 12-17; NICE criteria via peer-reviewed reproductions [10 R10, R12].) Grade C (consensus criteria).

---

## 6. Safety and limits

### 6.1 Red flags: urgent (call 112 or go to emergency now)

- Chest pain or pressure, especially with breathlessness or sweating (05 red flags; general clinical consensus, not separately cited).
- Severe hypoglycaemia: confusion, seizure or unconsciousness (05 [R16]).
- Anaphylaxis signs after food (05 [R51]).
- Vomiting blood or black tarry stools (05 [R24][R30]).
- Possible ketoacidosis: vomiting with abdominal pain, deep breathing or drowsiness, especially on SGLT2 inhibitors even with normal glucose (05 [R44]).
- Hyponatraemia signs after exercise or heavy drinking: confusion, vomiting, severe headache, seizures, weight gain after a race. Never suggest more water (08 red flags; 02 red flags).
- Heat illness: confusion, collapse, very high body temperature (08 red flags).
- On an MAOI or linezolid: sudden severe headache, pounding heart, stiff neck after food (06 red flags).
- On an anticoagulant: black stools, vomiting blood, bleeding that will not stop, severe headache (06 red flags).
- On lithium: vomiting, diarrhoea, coarse tremor, confusion, unsteady walking (06 red flags).
- Heart failure: sudden breathlessness or rapid weight gain with swelling (05 red flags).
- Pregnancy: fever or flu-like illness (possible listeriosis), severe vomiting, any bleeding (04 red flags).

Note: 112 as the EU emergency number is itself listed as unverified in the critic review (gaps "Unverified"). Confirm before shipping.

### 6.2 Red flags: see a doctor soon

- Unintentional weight loss (GLIM thresholds, section 5.8). Cancer risk is highest in men 50+ and women 70+ (05 [R40]).
- Difficulty swallowing at any age; age 55+ with weight loss plus upper abdominal pain or reflux (05 [R41]).
- Blood in stool, change in bowel habit; new IBS-like symptoms with any alarm feature (05 red flags).
- Iron-deficiency anaemia in men or postmenopausal women. Diet alone is not acceptable; the cause must be found (05 E1).
- Tingling, numbness, memory change on metformin, PPIs or a vegan diet (possible B12 deficiency) (06 red flags; 07 red flags).
- Missed periods, stress fractures or other REDs signs in active people (02 red flags).
- Appetite loss or weight loss in older adults (04 red flags).
- Goitre or thyroid symptoms; do not self-dose iodine (07 red flags).
- Possible iron overload (men with family history of haemochromatosis) (04 red flags).
- Excessive thirst plus large urine volumes (08 red flags; link to diabetes listed as unverified).

### 6.3 Refusal cases (Nouri says no and redirects)

- Stop, start, swap or change the dose of any medicine (06 "Golden rule"; 05 refusals).
- Use food or supplements to replace anticoagulants, thyroid hormone, insulin, lithium, antiepileptics, HIV drugs or immunosuppressants (06 refusals).
- Set CKD potassium or phosphate limits, dialysis diets, heart-failure fluid limits, insulin doses or carb ratios. Display clinician values only (05 refusals).
- Insulin dosing from photo carbohydrate estimates (09 R12).
- Very-low-calorie diets below 800 kcal/day or total meal replacement in-app (03 Rule 8).
- Weight-loss plans for under-18s, BMI below 18.5, pregnancy, breastfeeding or an active eating disorder (03 Rules 1-4; 09 R16).
- Restrictive or "anti-cancer" diets or high-dose supplements during active cancer treatment (05 refusals).
- Rapid dehydration "weight cuts" (sauna, water loading) (02 hard limits).
- "Water fast" or "water flush" protocols (08 refusals).
- Products that are not EU food supplements (SARMs, DNP, prohormones) (06 refusals).
- Interpreting INR, potassium, lithium levels or TSH as a diagnosis or a dose instruction (06 refusals).
- Claims that a food prevents or cures cancer, dementia or depression (01 red flags; 09 R23).

### 6.4 Disordered-eating guardrails

The evidence is mixed. Tracking is safe for most screened adults with obesity in a structured programme. It is linked to harm in young and already-vulnerable people. Direction of cause is unclear (09 Conflict 1; 05 Conflict 11).

So Nouri should:

1. **Screen before numbers.** SCOFF (or ESP) before any calorie, macro or weight feature (09 R14).
2. **Numbers are opt-in.** Default view is food quality and habits; calories hidden; a permanent "hide numbers" mode (09 R15).
3. **Hard stops.** No deficit, no weight-loss target and no daily weigh-in prompt for: under-18s, BMI below 18.5, pregnancy or breastfeeding, positive screen, current or past eating disorder (09 R16).
4. **A negative screen is weaker reassurance in men and in binge eating.** Keep monitoring triggers on (09 Rule 5).
5. **Stricter defaults for ages 18-25 with weight or shape concern.** Weigh-ins weekly or off (09 Rule 6).
6. **Passive monitoring.** Very low logged intake, fasting beyond the user's stated religious pattern, compensatory exercise, rapid loss (09 tracking).
7. **Language.** Weight-neutral and non-moralising: no "good/bad food", no "cheat", avoid "obese" as an adjective; let the user choose terms (09 R18).
8. **Frame around behaviours, not weight** (09 R19).
9. **No water-intake streaks for at-risk users** (08 Rule 22).
10. **Do not let the app grade the user's own plan.** Self-set plans worked better (09 R5).

Missing piece: no Romanian eating-disorder helplines were verified (gaps §4.10).

### 6.5 Regulatory boundaries: personal vs published

This is interpretation of law from secondary sources. EUR-Lex still could not be opened; MDCG 2019-11 Rev.1 (qualification and Rule 11) and MDCG 2025-6 / AIB 2025-1 (MDR and AI Act) were opened in verification/p-efsa-eu-law. Grade C. Get legal review before publishing (09 "Regulation detail" and Unverified).

| Topic | Personal, unpublished build (Daniel only) | Published build (app store, even free) |
|---|---|---|
| **Medical device law (MDR Rule 11)** | A tool used only by its developer is likely not "placed on the market" (interpretation, unverified). | Software giving information used for diagnostic or therapeutic decisions is at least class IIa. Likely device features: individual therapeutic targets for a diagnosed disease, insulin or carb dosing support, medication-dose-dependent diet rules, symptom-based diagnosis, lab interpretation for treatment. Grey zone: general guideline information filtered by a condition the user reports. Options per feature: remove, reframe as general information plus "agree your target with your doctor", or CE-mark (09 Rule 14). |
| **GDPR** | Household exemption may apply (interpretation, unverified). | Health data are special-category. Explicit, granular, revocable consent per category. Local-first storage. Romania's digital consent age is 16 (GDPR default; a stricter "Digital Age of Majority" bill passed the Senate in October 2025 but was not found promulgated; still pending in the Chamber of Deputies (PL-x 356/2025) per Dec 2026 searches, v6 and p-efsa-eu-law). A DPIA before launch (09 R21; GDPR section). |
| **EU AI Act** | Not relevant for personal use. | Tell users they are talking to an AI (Art. 50(1), from 2 August 2026). A lifestyle chatbot is not high-risk unless it is itself a device that needs a notified body: class IIa, IIb, III, or class I sterile/measuring (MDCG 2025-6 Table 1; self-certified class I is not high-risk). Art. 50 applies whatever the MDR class (09 R22; verification/p-efsa-eu-law). Annex III health entries (public benefits, health/life insurance pricing, emergency triage) do not cover a consumer nutrition app (v6). |
| **Food claims law** | Not relevant. | Never say a food prevents, treats or cures disease; never promise a rate or amount of weight loss. Whether this binds an app that sells no food is unsettled; follow it anyway (09 R23). |
| **European Health Data Space** | Not relevant. | Do not claim interoperability with health records unless ready to comply (09 EHDS section). |
| **Romania** | — | ANMDMR is the competent authority for devices. Romania reportedly had no notified body as of late 2024 (unverified) (09 [66]). |

Practical advice from the evidence: build the personal version with the full condition-aware engine. Before any publication, run every rule through 09 Rule 14 and re-check the legal texts on EUR-Lex.

---

## 7. Data Nouri needs

Licences below are as reported by the area files. Several were not re-checked by fact-checkers. Confirm each licence before shipping.

### 7.1 Food composition

| Source | What | Licence (as reported) | Recommendation | Source |
|---|---|---|---|---|
| Open Food Facts | Barcode, ingredients, nutrients, Nutri-Score, NOVA, allergens; many Romanian products | Database ODbL (share-alike), contents DbCL, images CC BY-SA; API about 100 requests/min for product reads and 10/min per IP for searches (v6) | **Primary source for packaged food.** Plan for share-alike if Nouri adapts and redistributes the database. Crowd data: quality varies | 07 [55]; 09 [68] |
| ANSES CIQUAL (France) | About 3,000 generic foods | Free open access; source citation mandatory; licence name not found (Etalab unconfirmed, v6). Current version: Ciqual 2025 (published 19 Nov 2025) | **Primary source for generic EU foods** | 07 [57] |
| USDA FoodData Central | Full nutrient profiles incl. water and phylloquinone (vitamin K) | Public domain / CC0; API key, about 1,000 requests/hour per IP (confirmed, v6) | **Fallback for nutrients missing in CIQUAL** (e.g. vitamin K for VKA users). Beware: US grains are folic-acid fortified | 07 [56]; gaps §5 |
| EFSA EU food composition database | 16+ harmonised national databases | EFSA page (last reviewed 7 July 2026) describes it as developed (~28,000 foods) with a "Food composition data 2026" dashboard (verification/p-efsa-eu-law); download format, Romanian coverage and licence not checked | Check format and licence before use | 07 [62] |
| EuroFIR FoodEXplorer | About 40 national databases | Membership needed | Not first choice | 07 [61] |
| Frida (Denmark) | Danish table | Licence not confirmed | Check before use | 07 [60] |
| Romanian national table | — | No modern open table found | **Gap.** Build Romanian dishes (sarmale, mămăligă, ciorbă, zacuscă) from ingredients | 07 data sources |

Specialist data also needed (gaps §5; all unverified sources):
- Caffeine content of drinks and Romanian brands.
- Vitamin K (phylloquinone) per food.
- Potassium and phosphate additives (CKD users).
- Oxalate and purine content (stones, gout).
- Tyramine list (MAOI users).
- Mineral water composition (sodium, bicarbonate). Use producer labels; EU law allows a "low sodium" claim only below 20 mg/L (08 R29).
- FODMAP content: Monash data are proprietary and need a licence (05 data sources).

### 7.2 Recipes

No area file found a licensed recipe dataset. **Note (2026-12-16): no area actually searched for recipe sources, so this was a gap, not a finding. A dedicated search is in research/recipes/.** Recommended approach:
- Build Nouri's own recipe library from ingredient-level composition (CIQUAL/USDA), so every recipe carries full nutrients and allergen tags.
- Start with Romanian staples and fast-day (de post) versions, because no database covers them (07 data sources).
- Tag every recipe with: allergens (EU 14), fast-day type, pregnancy-safe flag, tyramine flag, potassium and vitamin K bands, gluten-free status.
- Grade C: this is a design recommendation, not a researched source.

### 7.3 Medicines

| Source | What | Access (as reported) | Recommendation | Source |
|---|---|---|---|---|
| WHO ATC/DDD Index | ATC codes for active substances; yearly update | Free lookup; yearly update each January; cite the WHO Collaborating Centre. Machine-readable file and commercial embedding terms not verified: ask whocc@fhi.no (v4) | **Core identity model:** INN + ATC + strength + form + country + local brand | 06 [75] |
| ANMDMR Nomenclator (Romania) | Every medicine authorised in Romania, with SmPC (RCP) and leaflet PDFs | Bulk xlsx download linked from anm.ro (http://nomenclator.anm.ro/files/nomenclator.xlsx; search at https://nomenclator.anm.ro/medicamente); columns, refresh frequency and reuse terms not yet read; no API found (v4, p-medicines). RCP and leaflet PDFs at anm.ro/_/_RCP/ and anm.ro/_/_PRO/. Centrally authorised products: use EMA "_ro" product information | **Romanian brand-to-INN mapping.** Ask ANMDMR about data access | 06 [79] |
| CNAS / Ministry of Health lists (HG 720/2008) | Reimbursed medicines by INN (DCI) with ATC | Public PDFs | Supplementary Romanian mapping | 06 [79] |
| EMA EPARs and SPOR/PMS | EU product data; SmPC sections 4.2 and 4.5 | Public; PMS API announced for 2026 (dates may move) | EU mapping and food-timing text | 06 [78, 81] |
| RxNorm / RxNav | US names and ingredients; RxClass links to ATC | Free APIs (20 requests/s per IP; getProprietaryInformation needs a UMLS licence; cache 12-24 h); full download needs a free UMLS licence (v4) | US users | 06 [76] |
| openFDA drug labels | US labels incl. interaction text | Free API key; 240 requests/min and 120,000/day per key; CC0 1.0 (open.fda.gov/license, v4) | US users | 06 [77] |
| Interaction knowledge | — | Licensed clinical database (cost not assessed) | **Do not build a full interaction database.** Use the curated short list in 06 table A, plus a licensed database for production | 06 data sources |

Note: ATC codes for the medicines in 06 were checked against the WHO ATC/DDD Index 2026 by search extract (verification/v4-smpc-b-atc.md); aliskiren is still open. Store ATC per product and refresh yearly.

### 7.4 Prices

| Source | What | Licence (as reported) | Recommendation | Source |
|---|---|---|---|---|
| Monitorul Prețurilor (Competition Council; data uploaded by partner retailers; GS1 role unconfirmed in v6) | Retail food prices from major chains, updated at least weekly | Public site and app; no open-data licence found | **Ask for permission or a data agreement** before reuse | 07 [64] |
| INS Romania CPI | Monthly food price indices | Public statistics | Use for trends, not item prices | 07 [63] |
| Retailer websites | Item prices | Scraping may breach site terms; the CJEU Ryanair ruling lets owners restrict use by contract | **Avoid scraping** without legal review | 07 [65] |

### 7.5 Other data

| Need | Source (as reported) | Status | Source |
|---|---|---|---|
| Orthodox fasting calendar | Romanian Patriarchate (basilica.ro); compute Easter yearly; Old Calendar users differ by 13 days | Not re-verified | 07 [27]; gaps §5 |
| Ramadan dates | Must be computed | Source unverified | gaps §5 |
| Weather and heat alerts | National meteorological administration or open weather APIs | Licence to check; Romanian heat-code thresholds not retrieved | 08 data sources |
| Exercise energy | 2024 Adult and Older Adult Compendium of Physical Activities (1,114 activities) | pacompendium.com: Adult, Older Adult and Wheelchair Compendia free to use incl. commercially; do not alter MET values; cite the Compendium (v6; no formal licence text found) | 02 [69] |
| Wearables | Apple HealthKit, Android Health Connect; Strava, Garmin, Polar APIs | Platform permissions; partner terms vary. Device calorie estimates are poor | 02 data sources; 02 I3 |
| Reference values | EFSA DRV Finder and opinions | Public; reuse terms not checked | 04 data sources |
| Screening tools | SCOFF, ESP, LEAF-Q, LEAM-Q | No reuse licence found for SCOFF (v6): ask BMJ or the authors before public release. Others not checked | 09 data sources; 02 data sources |
| Claims wording | EU Register of nutrition and health claims | Public | 09 data sources |
| Allergens and gluten-free | Reg. 1169/2011 Annex II; Reg. 828/2014 | EU law, free | 05 data sources |

---

## 8. Open questions for Daniel

These are decisions the research cannot make for you.

1. **Personal or published?** Is Nouri for you only, or will it go on an app store? This decides whether condition- and medicine-specific rules can stay as they are (section 6.5).
2. **How far into medicine?** For a published build: remove disease-specific targets, reframe them as general information, or pursue CE marking as a class IIa device?
3. **Numbers by default?** The evidence supports numbers opt-in. Do you agree that the default view is food quality and habits, with calories hidden?
4. **Minimum age.** Allow 16-17 year olds (growth-focused, no deficits), or adults only?
5. **Onboarding depth.** Is the Tier 0 list (section 3.2) short enough? Which items move to Tier 1?
6. **Default protein cap.** Accept 2.0 g/kg (2.2 g/kg for trained users in a deficit), with higher only by opt-in?
7. **Vitamin D stance.** The critic review says do not auto-suggest a dose. Romanian experts suggest 800-2000 IU in winter. Which line should Nouri take?
8. **Regions at launch.** Romania only, EU, or EU plus US? Each region needs reference values, brand mapping and food data.
9. **Religious calendars.** Support Orthodox fasting only, or also Old Calendar, Catholic and Ramadan? At which strictness levels (general, strict, monastic)?
10. **Language.** Romanian, English, or both? Weight terms ("higher weight" vs "person with obesity") need a choice or a user setting.
11. **Storage and AI.** Local-only, or cloud sync? Will a third-party AI model process photos or chat? Each needs its own consent.
12. **Paid data.** Budget for a licensed drug-interaction database, Monash FODMAP data, or a price-data agreement?
13. **Clinical review.** Will a clinician or dietitian review the rule packs before they go live? Who signs off on red-flag wording?
14. **Verification sprint.** A first sprint (2026-12-15, section 9.3) re-checked the section 9.2 items, but mostly through search-engine extracts and PubMed: the primary hosts (KDIGO, EAU, ADA journal pages, EMA, EMC, ANMDMR, WHO, EFSA, EUR-Lex) were blocked by this environment's network settings. Will you allow those hosts (or open the documents yourself) before hard rules are coded?
15. **Price-aware recipes.** Is cost a core feature (needs a data agreement) or a later extra?
16. **Newly covered groups.** Gestational diabetes, refeeding risk, vegan pregnancy and the kidney-stone diet are now in area 10; isotretinoin, antiseizure drugs, corticosteroids, ADHD stimulants, antipsychotics and SSRIs in area 11. The area 11 label sources (SmPCs) and all Romanian helpline details are still unopened. Give these users only general advice plus the area 10/11 safety warnings until the labels are opened and the helplines are called?
17. **Wearables.** Which integrations first (HealthKit, Health Connect, Garmin, Strava)? Device calories will be shown as rough ranges.

---

## 9. Index of area files and fact-check verdicts

### 9.1 Verdicts

All eleven areas were independently fact-checked (areas 10 and 11 were written and fact-checked on 2026-12-15). The last column also notes what the verification sprint (section 9.3) changed. Every PMID was re-fetched from PubMed. No fabricated PMID or DOI was found in any file. "Wrong refs" counts references that were real but cited for a claim they did not support, or that were mislabelled; all were fixed in the files.

| Area | File | Verdict | Wrong refs | What the fact-check changed (summary) |
|---|---|---|---|---|
| longevity-everyday-health | [01](areas/01-longevity-everyday-health.md) | Sound after fixes | 1 | Replaced a biological-age reference that said the opposite of the claim. Corrected CORDIOPREV effect, whole-grain and legume wording, saturated-fat grade split. Added UPDATE trial, WHO 2025 salt-substitute and WHO 2023 sweetener guidelines. Sprint (v5): Romanian salt-intake source re-attributed (EU Salt Reduction Framework data; SEPHAR about 11.5 g/day); WHO 2025 salt-substitute scope corrected (no recommendation for pregnancy or children). Primary pass (p-kidney-who): WHO fact sheets add the kidney-disease health-system condition for salt substitutes; guideline PDF still blocked. |
| sport-performance | [02](areas/02-sport-performance.md) | Sound after fixes | 0 | Protein plateau uncertainty added (95% CI 1.03-2.20, not significant). Added ISSN 2026 weight-loss stand. Several grades downgraded (older per-meal protein, exercise order, gut training, wearables, cycle tailoring). Sprint (v6): Compendium usage terms found (free incl. commercial; do not alter METs; cite). |
| body-composition | [03](areas/03-body-composition.md) | Sound after fixes | 0 | Several GLP-1 consensus numbers and the "30% deficit" option moved to Unverified. Floors labelled as app choices. |
| who-you-are | [04](areas/04-who-you-are.md) | Sound after fixes | 5 | EFSA iron, folate, vitamin A and vitamin D values re-cited from UL opinions to the correct DRV opinions; alcohol claim re-cited. LifeCycle ranges corrected. UL rule rewritten (ULs apply to total intake). Endocrine Society 2024 added. Sprint (v5): EFSA iron for 12-17 y (11/13 mg) and pregnancy/lactation (16 mg) and iodine 15-17 y (130 µg) filled; HG 568/2002 status resolved. Primary pass (p-efsa-eu-law): all EFSA DRV values verified in the EFSA 2017 summary report. |
| clinical-conditions-symptoms | [05](areas/05-clinical-conditions-symptoms.md) | Sound after fixes | 0 | KDIGO 2024, ADA hypoglycaemia and BSG numbers marked as from web summaries. SODIUM-HF achieved intake noted. Sprint (v1, v2): KDIGO numbers confirmed by extract, VLPD filled, grades B/C; hypoglycaemia Level 3 has no glucose threshold, so Rule 6 rewritten; Riddell numbers via ISPAD 2022; SGLT2i F4 raised to B; ADA 2027 now published. Primary pass (p-kidney-who, p-diabetes): KDIGO numbers verified in the PDF; hypoglycaemia dose corrected to about 15 g; DKA thresholds verified. |
| medications-supplements | [06](areas/06-medications-supplements.md) | Sound after fixes | 2 | Journal and author metadata fixed for two references. Grapefruit, iron-dosing and vitamin K populations corrected. STRENGTH trial added. Several SmPC-based grades downgraded. Sprint (v3, v4): ibandronate 60 min; levothyroxine ≥4 h from minerals; VKA cranberry "avoid"; semaglutide-acenocoumarol note; Rybelsus ≥8 h fast; tirzepatide A→B; new A27/Rule 31 for SGLT2i; metformin-alcohol; ATC codes verified; data-access rows rewritten. Primary pass (p-medicines): Romanian and EU labels opened; Mounjaro pill advice C in the EU; Euthyrox ≥2 h; semaglutide + levothyroxine added. |
| region-diet-choices | [07](areas/07-region-diet-choices.md) | Sound after fixes | 0 | Folic acid timing, infant vitamin D and Orthodox fast-day counts corrected. Endocrine Society grade lowered. Potassium salt-substitute evidence added. Many web-only figures flagged. Sprint (v5, v6): iodised salt 30 mg/kg (25-40 tolerance), repeal bills not adopted; SEPHAR intake; CIQUAL licence name not found. Primary pass (p-efsa-eu-law): EFSA vitamin D AI and EPA+DHA verified; EU food composition database now developed. |
| hydration | [08](areas/08-hydration.md) | Sound after fixes | 2 | ESPEN source relabelled (was a review, not the guideline); EFSA table source identified. Boston Marathon risk factors and several grades corrected. Sprint (v1): EAU urine target >2.5 L/24 h; ADPKD threshold eGFR ≥30 (not 25), grade lowered to C. Primary pass (p-kidney-who, p-efsa-eu-law): EAU and KDIGO ADPKD verified ("at least 2-3 L", wider contraindications); EFSA P95 4.0 L verified. |
| behaviour-safety-regulation | [09](areas/09-behaviour-safety-regulation.md) | Sound after fixes | 0 | Lally habit figure corrected to a median. Cochrane certainty corrected. USPSTF 2022 screening statement and a 2023 meta-analysis on tracking added. Legal sources not re-opened. Sprint (v6): Rule 11 full text (verbatim secondary), MDCG date, Digital Omnibus 2026/1744 dates, Art. 8 scope, Romanian age-16 status, OFF search limit. Primary pass (p-efsa-eu-law): MDCG 2019-11 Rev.1 and MDCG 2025-6 opened; no MDCG diet example; EUR-Lex still blocked. |
| pregnancy-diabetes-vegan-refeeding-stones | [10](areas/10-pregnancy-diabetes-vegan-refeeding-stones.md) | Sound after fixes; several primaries unopened | 0 | 43 items re-checked: 33 confirmed, 10 corrected, 10 primaries could not be opened. Grades lowered: ES/ESE pregnancy glucose targets B→C; post-GDM diabetes risk A→B; vegan B12 supplement numbers B→C; normal-calcium rule A/B→B (absorptive-hypercalciuria exception added). Oxalate list extended. NICE NG3/CG32, ADA 2026 S15, FIGO, EAU, AUA 2026, DGE, BDA, ASPEN full text not opened. Primary pass: EAU 2026 opened (NaCl 4-5 g, no numeric BMI, limit excess oxalate for all); ADA 2027 S15 still unopened. |
| more-medicines-and-support | [11](areas/11-more-medicines-and-support.md) | Sound for PubMed sources; label and helpline sources unopened | 0 | All 26 PubMed references exist and match: 21 confirmed, 5 corrected (zonisamide, not topiramate, for stone risk with keto; "high-dose" folic acid = ≥1 mg/day; valproate weight-gain wording; ACR 2017 grade A/B→B). 17 web-only sources (SmPCs, EMA, all Romanian helplines) CANNOT OPEN; they must not drive hard rules. 7 ATC codes confirmed via ChEMBL (secondary). Primary pass (p-medicines): Romanian Sotret, Leponex, Concerta, Depakine, carbamazepine RCPs and EU Zyprexa opened; G1, J2, K3 raised to B. |
| (critic review) | [gaps-and-crosscutting.md](gaps-and-crosscutting.md) | — | — | Resolves 12 cross-file contradictions, adds stacked cases, the GLIM weight-loss red flag and VKA-fasting evidence. |

### 9.2 Biggest unverified items to check before coding hard rules

Status after the primary-source pass of 2026-12-15/16 (verification/p-kidney-who.md, p-diabetes.md, p-medicines.md, p-efsa-eu-law.md, p-ai-hosting.md), which followed the verification sprint of 2026-12-15 (section 9.3). "VERIFIED (primary)" means the official document itself was opened and quoted. "By extract" means the claim still rests on search-engine extracts or a peer-reviewed reproduction. Primary-pass totals: 97 confirmed, 47 corrected, 38 still cannot open (16 of these are AI/hosting facts, not health rules).

1. **KDIGO 2024 CKD protein, sodium and potassium (05 C1, C2; gaps §1.3).** VERIFIED (primary, KDIGO 2024 PDF p. S157; p-kidney-who). Rec 3.3.1.1 0.8 g/kg in G3-G5 (2C); PP 3.3.1.1 avoid >1.3 g/kg; Rec 3.3.2.1 sodium <2 g/day (2C); very-low-protein diet 0.3-0.4 g/kg plus EAA/ketoanalogues only under supervision; no numeric potassium limit. PP 3.3.1.5 (consider more protein in frail or sarcopenic older adults), so Nouri's "no raise in any CKD" stays labelled an app safety choice. Added: PP 3.3.2.1 (no sodium restriction in sodium-wasting nephropathy) and KDIGO's caveat that the sodium target "may not apply" with malnutrition or extremely hot climates. KDIGO 2022 diabetes-CKD 0.8 g/kg and dialysis 1.0-1.2 g/kg also verified (p. S24). KDIGO 2024 has no CKD fluid-volume recommendation.
2. **Hypoglycaemia and diabetes exercise numbers (05 A9, A11).** VERIFIED (primary full texts; p-diabetes). Levels: Level 1 <70 mg/dL, Level 2 <54 mg/dL, Level 3 with no glucose threshold (ADA/EASD T1D consensus 2026 and ISPAD 2022). CORRECTED dose: about 15 g (5-10 g on automated insulin delivery), repeated every 15 min until >70 mg/dL, then a ~20 g snack only if insulin is still active or exercise caused the low (was 15-20 g). DKA thresholds and SGLT2i DKA risk factors (very-low-carb, prolonged fasting, dehydration, excess alcohol; about a third euglycaemic) verified in the 2024 hyperglycaemic-crises consensus. AID-exercise numbers (7-10 mmol/L, 10-20 g pre-exercise, ketone check >15 mmol/L) verified in EASD/ISPAD 2025. Newer versions now cited: ADA Standards 2027, ADA/EASD T1D 2026, ADA/EASD T2D 2026. STILL CANNOT OPEN: ADA Standards 2027 Sections 5, 6, 9 and 15 (Cloudflare block, no PMC copy; the S9 ketogenic "should be avoided" stays snippet-only), Riddell 2017, ADA 2016 physical-activity statement, Moser 2020, ADA HCP hypoglycaemia PDFs.
3. **SmPCs (06, 11).** Mostly VERIFIED (primary; p-medicines). Opened in full: Romanian Trombostop (rev. Feb 2023) and Sintrom 4 mg (rev. Nov 2025) RCPs (cranberry juice "interzis"; no alcohol; vitamin E named with opposite directions; glucosamine), Euthyrox RCP, Verospiron RCP, EU Rybelsus/Wegovy tablets, Xarelto (15/20 mg with food), Forxiga/Jardiance/Xigduo 4.4 (no ketogenic wording in the EU text), Bonviva, Fosavance, Zyprexa, Mounjaro; Romanian Sotret, Leponex, Concerta, Depakine and carbamazepine RCPs. CORRECTED: EU Mounjaro SmPC 4.5 says "No dose adjustment of oral contraceptives is required", so the 4-week barrier advice is UK/Australian only (06 A23 now C in the EU); Euthyrox says ≥2 h from Fe/Ca/Al (Nouri keeps 4 h); new levothyroxine + oral semaglutide note (thyroxine exposure +33%); isotretinoin pancreatitis threshold >800 mg/dL (9 mmol/L) and lipid checks at baseline, 1 month, then every 3 months; clozapine levels fall almost 50% without caffeine (K3 to B). STILL CANNOT OPEN: Romanian lithium label; any Trombostop text newer than Feb 2023; which acenocoumarol products are actually marketed; EMA procedural-steps PDFs; the UK Zaponex e-cigarette wording.
4. **EAU stone fluid targets and KDIGO ADPKD (08 R16, R19).** VERIFIED (primary; p-kidney-who). EAU 2026: intake 2.5-3.0 L/day, urine >2.5 L/24 h (Strong; water reduces recurrence, LE 1a), cystine >3 L; NaCl 4-5 g/day; "retain a normal BMI level" with no numeric range (the 18-25 figure was removed); all stone formers should limit or avoid excessive oxalate-rich foods (unrated), with strict oxalate restriction (Weak) only in hyperoxaluria. CORRECTED ADPKD: "at least 2-3 L" of water a day if eGFR ≥30 (2D); eGFR ≥25 is the tolvaptan start threshold, not a water threshold; contraindications include any regular diuretic, SSRIs, tricyclics, heart failure, chronic liver disease, nephrotic syndrome, oedema, chronic hyponatraemia, ultra-low-sodium or ultra-low-protein diets and voiding problems; there is one long-term trial (PREVENT-ADPKD), not two.
5. **WHO 2025 salt-substitute guideline (gaps §1.4).** PARTLY VERIFIED (primary WHO fact sheets; p-kidney-who). The "suggests" wording, "people not at risk of hyperkalaemia" and the new condition "settings where health systems have the capacity to detect promptly and manage potential cases of kidney disease" are confirmed. STILL CANNOT OPEN: the guideline PDF on iris.who.int, so the scope (adults in the general population; no recommendation for pregnancy and children; kidney impairment excluded; family-meal caveat) stays extract-based.
6. **EU legal texts (09).** PARTLY VERIFIED (p-efsa-eu-law). Opened: MDCG 2019-11 Rev.1 (still current; all five qualification steps; Rule 11 verbatim "All other software is classified as class I"; there is no "diet to reduce disease risk" example: its prevention example analyses physiological parameters, class IIa) and MDCG 2025-6 / AIB 2025-1 (self-certified class I MDSW is not AI Act high-risk; class I with a notified body is; Art. 50 applies whatever the class). Rule 11 reform COM(2025) 1023 not adopted as of Dec 2026 (snippets only). STILL CANNOT OPEN (EUR-Lex bot check): MDR Recital 19, AI Act Art. 50(1), Digital Omnibus Reg. (EU) 2026/1744, GDPR Art. 8 and 9, Reg. 1924/2006 Art. 12, Reg. 1169/2011 Art. 7, the Digital Fairness Act proposal (reported as COM(2026) 1100), Romanian Law 190/2018 and the Digital Age of Majority bill (PL-x 356/2025, still pending). v6 secondary-verbatim texts stand.
7. **ATC codes and ANMDMR access (06).** ATC VERIFIED by extract for 52 substances (v4; aliskiren still open; 7 more in area 11 via ChEMBL). ANMDMR Nomenclator: CORRECTED, an xlsx download exists (http://nomenclator.anm.ro/files/nomenclator.xlsx; p-medicines); site policy is routine updates at least monthly with earlier RCP versions kept. STILL UNVERIFIED: the xlsx columns, refresh frequency and reuse terms (host not reachable); WHO ATC commercial terms; EMA API terms.
8. **Romanian iodised-salt law and salt intake (04, 07).** CORRECTED (v5): HG 568/2002 appears in force; 30 mg iodine/kg salt, tolerance 25-40; 2022 and 2026 repeal bills not adopted. Salt intake about 11.5 g/day (SEPHAR 2016, secondary; grade C). Still needs the legislatie.just.ro text and the SEPHAR paper (not in the primary pass).
9. **Data licences (07, 09).** PARTLY VERIFIED (v4, v6): Open Food Facts, USDA FDC (CC0), openFDA (CC0), RxNorm limits confirmed. The EFSA EU food composition database is now developed (~28,000 foods, ≥16 national databases; p-efsa-eu-law), but its download format, Romanian coverage and licence are unchecked. NOT FOUND: CIQUAL licence name (citation mandatory; Ciqual 2025 is current), SCOFF reuse terms, Monitorul Prețurilor terms and GS1 role.
10. **Groups not researched before.** Area 11 labels for isotretinoin, valproate, carbamazepine, methylphenidate, olanzapine and clozapine now opened (item 3). STILL UNVERIFIED: NICE NG3 (draft update reported June 2026), NICE CG32 text, ADA 2027 Section 15 (supersedes 2026), FIGO 2015, AUA 2026, DGE 2024, BDA 2017, ASPEN 2020 full text; every Romanian helpline (must be called and checked by a person).
11. **EFSA values (01, 04, 07, 08).** VERIFIED (primary, EFSA 2017 DRV summary report, doi 10.2903/sp.efsa.2017.e15121; p-efsa-eu-law): energy and protein increments, calcium 1000/950/1150 mg, choline, fibre 25 g, iodine (130 µg at 15-17 y from the EFSA table), iron 11/13/16/16 mg, folate, water AIs and the male P95 of 4.0 L total water (which anchors Nouri's 4 L sedentary cap), vitamin D AI 15 µg (UL 100 µg is 2023, not 2024) with EFSA's statement that with skin synthesis "the requirement for dietary vitamin D is lower or may even be zero" (basis for winter messaging without a dose), EPA+DHA 250 mg. Caffeine 400/200 mg confirmed on EFSA pages; the opinion PDF is STILL CANNOT OPEN. The 1.6/2.0 L "drinks" figures remain a derivation (80% of total water), not EFSA AIs.
12. **AI engine and hosting (engine-hosting/).** See engine-hosting/README.md "How sure are we". Main changes: Mistral has no free API any more; Hetzner GEX44 is withdrawn (GEX45 €214/month); Cloudflare Regional Services is Enterprise-only. STILL CANNOT OPEN: Gemini API terms, pricing and rate-limit pages (ai.google.dev now redirects to aistudio.google.com), including the EEA "Paid Services only" clause.

### 9.3 Verification sprint (2026-12-15)

Six checkers re-opened the web-only sources behind hard rules ([verification/](verification/) v1-v6), and areas 10 and 11 were fact-checked. The corrections each checker listed have been applied to the area files, this README and the gaps file.

- **Totals.** v1-v6: 46 items confirmed, 28 corrected, 15 could not be opened. Areas 10 and 11: 54 confirmed, 15 corrected, 27 sources could not be opened.
- **Access.** No primary guideline, SmPC or legal page could be opened (KDIGO, EAU, ADA journal pages, EMA, EMC, ANMDMR, AEMPS, WHO, EFSA, EUR-Lex, NICE, WHO ATC were all blocked by the network settings). Confirmations rest on search-engine extracts, PubMed abstracts, PMC full texts (ISPAD 2022, Keutzer 2020, Gandy 2015 and others) and verbatim secondaries. Label-based grades are capped at B unless several labels agree.
- **What changed (most important first).**
  1. Hypoglycaemia: Level 3 (severe) has no glucose threshold; <54 mg/dL is Level 2 and is still treated orally if alert; the 112 alert is for confusion, seizure or unconsciousness (05 A9, Rule 6; section 5.8).
  2. ADPKD fluid: 2-3 L/day only if eGFR ≥30 (was 25); grade C; SSRIs and tricyclics added (08 R19, Rule 8).
  3. Kidney stones: urine target >2.5 L/24 h (was 2.0-2.5 L); EAU diet measures added (08 R16, Rule 6; gaps §4.9).
  4. Ibandronate tablet: 60 min fast and upright (was 30 min) (06 A14, Rule 10; section 5.5).
  5. Levothyroxine: ≥4 h from calcium, iron and antacids (UK SmPC 4-5 h; was 3-4 h); "at least half an hour" before breakfast (06 A12, Summary 5; section 5.5).
  6. VKAs: avoid cranberry (was "warn"); "avoid sudden diet changes" wording; acenocoumarol + semaglutide INR note; Trombostop excerpt says no alcohol (06 A1, A4; section 5.4).
  7. SGLT2 inhibitors: ketogenic block raised to B; fasting, dehydration and alcohol warnings at A (EU SmPC extract); new 06 A27/Rule 31 (05 F4, Rule 3; section 5.4).
  8. Oral semaglutide: ≥8 h fast added; new EU strengths 1.5/4/9 mg; also Wegovy tablets (06 A24, Rule 12). Tirzepatide-pill rule A→B (06 A23); after the primary pass, C in the EU (EU SmPC 4.5 needs no pill adjustment; 4-week advice is UK/Australian).
  9. EFSA iron: 11 mg (boys 12-17), 13 mg (girls 12-17), 16 mg in pregnancy and lactation (04 Rule 1; section 5.2).
  10. Iodised salt: 30 mg/kg (25-40 tolerance), law still in force (04, 07).
  11. KDIGO: Nouri's "no protein raise in any CKD" is now labelled an app choice, stricter than KDIGO PP 3.3.1.5; VLPD numbers added; CKD sodium graded B/C (05 C1-C2; section 2.2, 5.2).
  12. WHO 2025 salt substitutes: no recommendation (not "excluded") for pregnancy and children (01 R3; section 5.4).
  13. Metformin: alcohol intoxication raises lactic-acidosis risk (SmPC) added to the alcohol trigger; B12 monitoring "considered", no interval (06; section 3.3).
  14. Legal: MDR Rule 11 full text; Digital Omnibus = Reg. (EU) 2026/1744 (Annex III high-risk to 2 Dec 2027, Annex I to 2 Aug 2028; Art. 50 not deferred) (09).
  15. Area 10 and 11 grade changes listed in section 9.1.
- **Still blocking hard rules.** (a) KDIGO 2024 CKD, KDIGO 2022 diabetes-CKD, KDIGO 2025 ADPKD and EAU 2026 urolithiasis have now been opened (verification/p-kidney-who.md); the WHO 2025 salt-substitute PDF is on iris.who.int, which is still blocked. EMA, anm.ro, EFSA and WHO fact-sheet pages were also opened in the primary-source pass (section 9.4). Still blocked: iris.who.int, diabetesjournals.org (Cloudflare challenge), medicines.org.uk, nomenclator.anm.ro, atcddd.fhi.no, nice.org.uk, legislatie.just.ro, and EUR-Lex and the EFSA Journal (bot challenges even when allowed); have a person read them. (b) Resolved: the hypoglycaemia dose is about 15 g (5-10 g on automated insulin delivery), from the ADA/EASD T1D consensus 2026 full text (verification/p-diabetes.md); the ADA Standards 2027 Section 6 text is still unopened. (c) Resolved: Trombostop RCP 14886 and the EU Mounjaro 4.5 text were opened (verification/p-medicines.md). (d) Every Romanian helpline in area 11 must be called and checked before it appears in a red-flag flow. (e) ANMDMR has an xlsx download (verification/p-medicines.md), but its columns and reuse terms are unread, so Romanian brand-to-INN mapping is not yet confirmed. (f) NICE NG3 may change (draft update reported June 2026).

### 9.4 Primary-source pass (2026-12-15)

Run 2026-12-15/16 after the network allowed kdigo.org, uroweb.org, who.int, EUR-Lex, EFSA, EMA, anm.ro, PubMed/PMC, Firebase, Cloudflare, Hetzner, Mistral and Hugging Face. Five checkers (verification/p-kidney-who.md, p-diabetes.md, p-medicines.md, p-efsa-eu-law.md, p-ai-hosting.md) opened the primary document behind each claim that rested on a snippet, summary or "not opened" note: 97 confirmed, 47 corrected, 38 still cannot open. All their "Corrections to apply" have been applied to the area files, gaps file, behaviour/01, engine-hosting files, verification v1-v4 and this README; section 9.2 shows the new status. Most important value changes: hypoglycaemia dose about 15 g (not 15-20 g); ADPKD "at least 2-3 L" with a wider contraindication list and eGFR ≥25 recognised as the tolvaptan threshold; EU Mounjaro label needs no pill adjustment (4-week barrier advice is UK/Australian, grade C in the EU); Romanian Euthyrox ≥2 h from minerals (Nouri keeps 4 h); WHO salt substitutes need a health system able to detect kidney disease; EAU gives no numeric BMI and tells all stone formers to limit excess oxalate; Mistral has no free API (no €0 fallback); Hetzner GEX44 withdrawn (GEX45 €214/month).

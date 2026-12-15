# Gaps and cross-cutting issues (critic review of areas 01-09)

Reviewer role: completeness and consistency check. Reviewed as a clinical dietitian, sports scientist and clinical pharmacist.
Date: 2026-12-15.
Scope: all nine files in `research/areas/`, read in full.

## How to read this file

- "Retrieved here" means this critic opened the source in this session.
- "Cited by area file" means another file cites it. This critic did not re-open it.
- Grades: A = guideline or strong systematic evidence. B = good studies or consensus with some data. C = extrapolation, expert opinion or app design choice.
- Limit of this review: the web search budget ran out during this session. Only PubMed could be used. Guideline web pages (KDIGO, EAU, ADA, SmPCs, WHO, Romanian law) could not be checked. They are listed under "Unverified".
- Nothing here is a diagnosis. Red flags mean "stop advice and refer to a clinician".

---

## 1. Contradictions between files and how to resolve them

### 1.1 Caffeine cut-off before bed (01 vs 02)
- 01 says stop caffeine about 8.8 hours before bed. It cites Gardiner et al. (PMID 36870101, cited by area file).
- 02 rule 25 says 6 hours. 02 marks this as unverified.
- Resolution: use 01. One sourced value for the whole app. Sport users get the same rule. Grade B (meta-analysis of small lab studies). Show it as "about 8-9 hours", not "8.8 hours". The decimal suggests false precision.

### 1.2 Gestational weight gain ranges (03 vs 04)
- 03 uses the IOM 2009 ranges, cited through Goldstein et al., JAMA 2017 (PMID 28586887, cited by area file).
- 04 uses the LifeCycle consortium ranges (PMID 31063572, cited by area file). 04 calls the IOM ranges "not retrieved".
- Resolution: one source for both files. Use IOM 2009 as the default display, because it is the official range most EU clinicians still use. Show LifeCycle only as a note. Do not show weight-gain targets at all without a pregnancy flag and a "your midwife or doctor sets your target" line. Grade B.
- Fix needed in 04: remove "not retrieved" for IOM. 03 has it.

### 1.3 Protein and kidney disease (01/04 vs 03/05)
- 01 and 04 follow PROT-AGE: raise protein for older adults except when eGFR is below 30.
- 03 rule 17 and 05 say any CKD, or CKD G3-G5, means 0.8 g/kg. 05 marks the KDIGO 2024 numbers as unverified (web summaries only).
- These conflict for an older adult with eGFR 30-59 (CKD G3).
- Resolution until KDIGO is opened: the app must not raise protein above 0.8 g/kg in anyone who reports CKD of any stage. The target is set by their clinician. This is the conservative choice. Grade C (the source text was not opened).
- Unresolved: KDIGO 2024 full text must be read. It may allow more protein in some older people with CKD G3 who are at risk of malnutrition.

### 1.4 Salt substitutes (potassium-enriched salt) with blood-pressure drugs (01, 05, 06, 07)
- 01 excludes "other potassium-raising medication".
- 05 rule 10 excludes all ACE inhibitors, ARBs and MRAs.
- 06 rule 7 excludes ACE inhibitors and ARBs only when CKD is present.
- 07 R19 excludes ACE inhibitors and ARBs.
- Resolution (one rule for all files):
  - Hard block (never suggest): CKD any stage, potassium-sparing diuretics, MRAs (spironolactone, eplerenone, finerenone), potassium supplements, trimethoprim, known high potassium, heart failure.
  - ACE inhibitor or ARB without CKD: do not suggest. Say "ask your doctor first".
  - Everyone else: may mention it.
- Grade C for the merged rule (conservative merge, not a single source).
- Note: 06 lists the WHO 2025 salt-substitute guideline as unverified, but 01 cites it. One file must hold the verified citation; the others should point to it.

### 1.5 Unintentional weight-loss red flag (01, 04, 05)
- 01: more than 5% in 6 months (unverified).
- 04 rule 15: 5% or more in 3 months for older adults (unverified).
- 05: more than 5% in 6-12 months (unverified).
- Resolution: use the GLIM criteria. Retrieved here.
  - GLIM 2019 consensus: Cederholm et al., Clin Nutr 2019. PMID 30181091. DOI 10.1016/j.clnu.2018.08.002. Retrieved here (metadata).
  - Same consensus in JPEN: PMID 30175461. Retrieved here (metadata).
  - GLIM 5-year update: Jensen et al., JPEN 2025. PMID 40223699. PMC12053077. DOI 10.1002/jpen.2756. Full text retrieved here.
  - The update states the weight-loss criterion is "more than 5% within the past 6 months, or more than 10% beyond 6 months". It states there is "no indication to change this recommendation".
  - The update's severity table: 5-10% in 6 months or 10-20% beyond 6 months is moderate; more than 10% in 6 months or more than 20% beyond 6 months is severe.
  - Low BMI cut-offs in GLIM: below 20 if under 70 years, below 22 if 70 or older.
- App rule: if a user did not try to lose weight, and has lost more than 5% in 6 months or more than 10% over a longer time, stop any calorie deficit. Show "see your doctor". Same rule for all ages.
- Population: adults. GLIM is a clinical diagnostic framework. The app only uses it as a referral trigger, not to diagnose malnutrition.
- Grade A for the thresholds as a clinical consensus (validated in many systematic reviews, per the update). Grade B for using them as a consumer-app referral trigger.
- The "5% in 3 months" in 04 is stricter. It can stay as an earlier soft nudge for over-65s, but label it as an app choice (grade C).

### 1.6 Drinks target vs total water (01 vs 08)
- 01 rule 17 compares logged drinks with the total-water AI (2.0 L women, 2.5 L men). That is an error. Total water includes water in food.
- 08 rule 3 uses the EFSA drinks-only figures of about 1.6 L women and 2.0 L men (cited by area file 08).
- Resolution: use 08. Fix 01 rule 17. Also 01's "food gives 20-30% of water" is unverified in 01; 08 should be the single source.

### 1.7 Calcium during Orthodox fasting (07 vs 04)
- 07 rule 11 uses 700 mg calcium (unverified).
- 04 uses EFSA PRI 950 mg (age 25+) and 1,000 mg (18-24) (cited by area file 04).
- Resolution: use the EFSA PRI from 04. Fasting days do not change the target. Grade A (official DRV).

### 1.8 Protein ceiling (03 vs 02)
- 03 caps protein at 2.0 g/kg by default.
- 02 allows 1.6 (1.4-2.2) g/kg for athletes and 1.9-3.2 g/kg in an energy deficit for trained users (ISSN 2026, PMID 42867412, cited by area file 02).
- Resolution by population:
  - General users: up to 2.0 g/kg.
  - Self-reported resistance-trained users in a deficit: up to 2.2 g/kg by default. Higher only if the user opts in.
  - Any CKD, eGFR under 60, or unknown kidney status after age 70: no raise (see 1.3).
- Grade B for athletes. Grade C for the default cap (app choice).

### 1.9 Levothyroxine timing (05 vs 06)
- 06 states take 30-60 minutes before food, and separate from calcium or iron by about 4 hours.
- 05 marks the same gaps as unverified.
- Both rest on SmPC summaries that were not opened. Keep one statement in 06. Mark it unverified until the SmPC is opened. Grade should be B at most until then.

### 1.10 Vitamin D for Romanians in winter (07 vs 04)
- 07 rule 1 auto-suggests 800-1000 IU vitamin D from October to April. 07 R6 grades this B on expert consensus.
- 04 cites the Endocrine Society 2024 guideline (PMID 38828931, cited by area file 04). That guideline suggests against empiric doses above the intake reference for healthy adults under 75, outside named groups.
- Resolution: do not auto-suggest a dose. Show the EFSA AI (15 µg, 600 IU, cited by area file 04) as the intake target. Say "a winter supplement at this level is common in Romania; ask your GP or pharmacist". Grade for the auto-suggest should drop to C.

### 1.11 Amenorrhoea threshold (04 vs 02)
- 04 rule 23 says 3 months, unverified.
- 02 verifies "more than 90 days" via the 2025 Female Athlete Triad update (PMID 41474492, cited by area file 02).
- Resolution: 04 should cite 02. No conflict in value.

### 1.12 Fibre and protein DRVs marked unverified in one file but verified in another
- 03 marks the EFSA fibre AI (25 g/day) unverified. 01 and 04 have it.
- 01 marks EFSA protein PRI (0.83 g/kg) unverified. 04 has it.
- Resolution: keep one DRV table (04). Other files point to it.

---

## 2. Stacked cases not covered

These are users with two or more conditions at once. No single file handles them. The app must detect the combination and apply the strictest rule.

### 2.1 Endurance athlete with type 2 diabetes on metformin (or type 1 on insulin)
- Covered: 02 defers diabetes to 05. 05 covers diabetes but not training.
- Missing:
  - Metformin alone has low hypoglycaemia risk. Insulin and sulfonylureas need dose and carbohydrate changes around exercise. The app must not give carbohydrate-periodisation advice ("train low") to users on insulin or sulfonylureas.
  - SGLT2 inhibitors plus low-carb diet, long exercise, heat or dehydration can cause euglycaemic DKA. Low-carb or "train low" plans must be blocked for SGLT2i users. Hydration warnings in heat should mention it.
  - GLP-1 RA users who train: low appetite plus high training can cause low energy availability.
- Grade C for these app rules. The numeric exercise-glucose targets (for example the Riddell 2017 consensus) were not retrieved. See "Unverified".
- Rule: any glucose-lowering drug other than metformin alone means sport-fuelling advice is general only, with "your diabetes team sets carb and insulin changes".

### 2.2 Older adult on warfarin or acenocoumarol during an Orthodox fast
- Romania mainly uses acenocoumarol (a VKA). 06 has a "keep vitamin K intake steady" rule. 07 covers Orthodox fasting. Neither links the two.
- Orthodox fasts change diet for weeks (Lent about 7 weeks, Nativity fast about 6 weeks). Fasting days are plant-based. Leafy greens may rise. Meal timing and alcohol may change. Feast days at the end bring a sudden diet shift.
- No studies of VKAs during Orthodox fasting were found. Ramadan data are the nearest evidence. Retrieved here:
  - Rabea et al., 2022, meta-analysis. PMID 35179616. DOI 10.1007/s00228-022-03281-7. 5 studies, 446 patients. No significant INR change during Ramadan (mean difference 0.08). Supratherapeutic INR was more likely after Ramadan than before (RR 1.69).
  - Sridharan et al., 2021. PMID 32926452. DOI 10.1111/jcpt.13254. 183 patients. Lower time in therapeutic range during Ramadan. More supratherapeutic INRs after Ramadan, especially in older patients.
  - Alwhaibi et al., 2021. PMID 34482618. DOI 10.1111/ijcp.14796. 101 patients. No significant effect on INR.
  - Awiwi et al., 2017. PMID 28127212. DOI 10.1016/j.jsha.2016.06.004. 18 patients. Tendency to supratherapeutic INR after Ramadan.
- App rule: if a user is on a VKA and turns on a fasting calendar, show once at the start and once at the end: "Big diet changes can change your INR. Tell your anticoagulation clinic before a long fast and ask if you need an extra INR check, especially when the fast ends." Keep greens steady across fast and non-fast days.
- Population: adults on VKA. Grade C (extrapolated from Ramadan, a different fasting pattern; small, mixed studies).
- DOACs (apixaban, rivaroxaban, dabigatran) are not affected by vitamin K. The app should not apply the VKA rule to them. This drug-class split is missing in 06.

### 2.3 Pregnant vegan
- 04 covers pregnancy. 07 covers vegan diets. No file combines them.
- Nutrients at risk together: B12, iodine, iron, DHA, choline, calcium, protein, vitamin D, zinc.
- Romania has a history of iodine deficiency. Vegans who use non-iodised salt or sea salt get little iodine. Iodine needs rise in pregnancy.
- App rule: pregnant + vegan must show "please see your doctor or a dietitian early; you will likely need B12, iodine and possibly DHA (algal), iron and vitamin D supplements chosen with them". No doses from the app beyond the EFSA DRV table in 04.
- Grade C (combination rule). Individual DRVs: see 04.
- Missing source: a pregnancy-vegan position paper was not retrieved. See "Unverified".

### 2.4 Gestational diabetes
- Not covered in any file.
- App rule until researched: if the user reports gestational diabetes, disable calorie targets, carb targets and weight-loss features. Show "your diabetes and pregnancy team sets your plan". Grade C.

### 2.5 Medication schedule stacking
- A common older-adult case: levothyroxine + bisphosphonate + calcium + iron + PPI.
- Each has its own timing rule in 06. No file resolves clashes (for example, both levothyroxine and alendronate want an empty stomach in the morning).
- App rule: do not build a timetable. Flag "you have medicines with timing rules that may clash; ask your pharmacist for a schedule". Grade C.

### 2.6 Other combinations to flag
- Older adult + CKD + diuretic + hot weather: hydration advice from 08 conflicts with fluid limits. 08 already says HF, dialysis and cirrhosis are clinician-set. Add "any diuretic" to the clinician-set list in heat-wave tips. Grade C.
- Ramadan or Orthodox fasting + diabetes on insulin or sulfonylurea: 07 mentions IDF-DAR. It should hard-link to 05's hypo rules. Grade C.
- Athlete + low energy availability + vegan: REDs risk adds to nutrient risk. Grade C.
- GLP-1 RA + older age: muscle loss risk. 03 has a protein note. Add a resistance-exercise prompt and the GLIM weight-loss trigger (1.5). Grade C.

---

## 3. Weak evidence presented too confidently

| File | Item | Problem | Suggested grade |
|---|---|---|---|
| 07 | R6 vitamin D winter dose | Expert consensus only. Conflicts with Endocrine Society 2024. | C |
| 05 | A9 hypoglycaemia levels | Graded A but the ADA source was not opened. | B until opened |
| 05 | C1 KDIGO protein | Taken from web summaries. | C until opened |
| 06 | A11, A14, A15, A23, A24 | Graded A from SmPC search summaries, not opened SmPCs. | B until opened |
| 06 | Vitamin K "more than 50% swing" threshold | Unverified number used as a trigger. | C |
| 06 | Creatine and eGFR under 60 | Unverified. | C |
| 08 | R16 EAU kidney-stone fluid targets | Graded A but EAU guideline not opened. | B until opened |
| 01 | R20 caffeine 8.8 h | Real source, but the decimal oversells precision. Small lab studies. | B, show as range |
| 02 | A1 training-load energy bands | Expert-derived bands graded A. | B |
| 04 | V15 DHA in pregnancy | Taken from secondary text. | B |
| 09 | Legal items from web | Web legal sources not opened. | Unverified |

---

## 4. Missing red flags and safety limits

1. Refeeding risk. No file covers it. Users with very low intake for many days, or recovering from an eating disorder, should not get a fast increase in calories from the app. Rule: if intake has been very low for more than about 5 days, or SCOFF is positive, do not raise targets; refer. The NICE refeeding criteria were not retrieved. Grade C.
2. Supplement liver injury. Green tea extract and some "fat burner" and bodybuilding products are linked to liver injury. Not in 06. Rule: warn against concentrated green tea extract and "fat burners"; red flag for yellow skin or eyes, dark urine. Source not retrieved. Unverified.
3. Isotretinoin + vitamin A supplements. Not in 06. Rule: block vitamin A supplement suggestions for isotretinoin users. Source not retrieved. Unverified.
4. Enzyme-inducing antiepileptics and vitamin D. Not in 06. Rule: "ask your doctor about vitamin D". Unverified.
5. Long-term corticosteroids. Bone, glucose and appetite effects. Not covered. Unverified.
6. ADHD stimulants. Appetite loss in young adults (Daniel's own peer group). Not covered. Rule: watch for low intake. Unverified.
7. Antipsychotic weight gain. Not covered. Rule: no restrictive targets without the prescriber's input. Unverified.
8. Alcohol and drug interactions. Only partly covered (metronidazole, sedatives, metformin, VKA). No single list. Unverified.
9. Kidney stones beyond fluid. 08 covers fluid. No file covers oxalate, calcium, sodium and animal protein advice. Unverified.
10. Romanian crisis and eating-disorder contacts. 09 has hard stops but no local numbers. 112 is the EU emergency number. Local helplines were not verified. Unverified.
11. Pregnancy plus fasting. Orthodox and Ramadan fasting in pregnancy is not linked to pregnancy rules. Rule: pregnancy turns off fasting-day calorie cuts. Grade C.
12. Under-18 users. 09 sets GDPR age 16. Nutrition rules for 16-17 year olds (growth, no deficits) are not stated. Rule: no calorie deficit under 18. Grade C.

---

## 5. Missing data sources

The app needs data, not only rules. None of these were set up in the area files.

- Romanian food composition data. No national table was found by any area file. Use EU sources (EFSA, national tables of nearby countries) plus labels. Unverified which tables are open-licence.
- Vitamin K (phylloquinone) food content, for the VKA rule. USDA FoodData Central lists phylloquinone. Not retrieved here. Unverified.
- Caffeine content of drinks and Romanian brands. Needed for the caffeine rule. Unverified.
- Potassium and phosphate food additives. Needed for CKD users. Unverified.
- Oxalate and purine content. Needed for stones and gout. Unverified.
- Tyramine list for MAOI users. Unverified.
- Mineral water composition (sodium, calcium, magnesium). Romania has many mineral waters. Unverified.
- Orthodox fasting calendar (date of Easter changes yearly). Must be computed, not hard-coded. Unverified source.
- Ramadan dates. Same.
- Weather and heat index for hydration tips. Unverified source.
- Lab unit conversion (mmol/L vs mg/dL, eGFR units). Romania uses both. Needed if users enter lab values.
- EU drug names: Romanian brand names map to active substances. Needed for the medication rules. The EMA product list is a candidate. Unverified.

---

## 6. Gaps filled in this review (retrieved here)

| Topic | Source | Population | Grade and reason |
|---|---|---|---|
| Weight-loss and low-BMI red flag | GLIM 2019 (PMID 30181091, DOI 10.1016/j.clnu.2018.08.002; PMID 30175461) and 5-year update (PMID 40223699, DOI 10.1002/jpen.2756) | Adults | A: international consensus, validated in many systematic reviews. B when used as an app referral trigger. |
| VKA during long religious fasts | Rabea 2022 (PMID 35179616), Sridharan 2021 (PMID 32926452), Alwhaibi 2021 (PMID 34482618), Awiwi 2017 (PMID 28127212) | Adults on warfarin; extrapolated to acenocoumarol and Orthodox fasting | C: Ramadan only, small and mixed studies, different drug and fast. |

---

## 7. Unresolved items

1. KDIGO 2024 CKD protein targets (needed for 1.3). Full text not opened.
2. ADA hypoglycaemia levels and exercise guidance for diabetes (Riddell 2017 consensus). Not opened.
3. SmPCs for levothyroxine, bisphosphonates, VKAs, metformin, SGLT2i. Not opened.
4. EAU urolithiasis guideline numbers. Not opened.
5. WHO 2025 salt-substitute guideline. Single verified citation needed across 01/05/06/07.
6. NICE refeeding criteria. Not opened.
7. Pregnancy in vegans: position statements on B12, iodine, DHA. Not opened.
8. Gestational diabetes nutrition guidance. Not researched.
9. Isotretinoin, antiepileptic, corticosteroid, stimulant, antipsychotic nutrition notes. Not researched.
10. Romanian food table, helplines, drug brand mapping. Not researched.
11. Romanian and EU legal items in 09 (MDR Rule 11 text, GDPR age, AI Act Art. 50). Web sources not opened in this review.
12. Whether Orthodox fasting changes INR at all. No data found. Ramadan data used as proxy.

## Unverified

Everything in this list is stated without a source opened in this session. Do not ship these as facts.

- Riddell 2017 exercise-diabetes numbers.
- SGLT2 inhibitor euglycaemic DKA risk with low-carb diets and exercise (well known clinically, but not retrieved here).
- Metformin alone has low hypoglycaemia risk (not retrieved here).
- DOACs are not affected by dietary vitamin K (not retrieved here).
- Lent about 7 weeks, Nativity fast about 6 weeks (not retrieved here).
- Romanian iodine deficiency history (not retrieved here).
- Green tea extract liver injury, isotretinoin-vitamin A, antiepileptics-vitamin D, steroid, stimulant and antipsychotic effects (not retrieved here).
- USDA FoodData Central phylloquinone data (not retrieved here).
- 112 as the EU emergency number (not retrieved here).
- All other items in sections 4 and 5 marked "Unverified".

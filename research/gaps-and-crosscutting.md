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
- 03 rule 17 and 05 say any CKD, or CKD G3-G5, means 0.8 g/kg. The KDIGO 2024 numbers (Rec 3.3.1.1: 0.8 g/kg in G3-G5, 2C; PP 3.3.1.1: avoid >1.3 g/kg) are confirmed against the primary KDIGO PDF, p. S157 (verification/p-kidney-who.md).
- These conflict for an older adult with eGFR 30-59 (CKD G3).
- Resolution: the app must not raise protein above 0.8 g/kg in anyone who reports CKD of any stage. The target is set by their clinician. This is an app safety choice, stricter than KDIGO (see next point). Grade B/C (KDIGO 2C for G3-G5; the extension to all stages is an app choice, C).
- Partly resolved (verification/v1-kidney-stones.md): KDIGO 2024 PP 3.3.1.5 says to consider higher protein and calorie targets in older adults with frailty or sarcopenia (no number given). Nouri should send these users to their clinician and not raise protein itself.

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
- Note: 01 [81] holds the WHO 2025 citation; 06 should point to it. Verification/v5 and p-kidney-who (WHO guideline PDF on iris.who.int still blocked; the WHO fact sheets confirm the "suggests" wording and add the condition that health systems can detect and manage kidney disease): the conditional recommendation covers adults in the general population; WHO makes no recommendation for pregnant women or children (it does not recommend against) and excludes kidney impairment and other conditions that limit potassium excretion; do not use salt substitutes for family meals if a household member is at risk of high potassium. Nouri's pregnancy and child block is an app choice (C).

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
- 08 rule 3 uses drinks-only figures of about 1.6 L women and 2.0 L men (cited by area file 08). Verification/v5: these are not EFSA AIs but a derivation (80% of the EFSA total-water AIs, Gandy 2015 table footnote); with EFSA's 20-30% from food, drinks are about 1.4-1.6 L (women) and 1.75-2.0 L (men).
- Resolution: use 08. Fix 01 rule 17. Also 01's "food gives 20-30% of water" is now confirmed as EFSA's estimate (verification/v5); 08 should be the single source.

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
- v3 check (search excerpts of UK eMC SmPCs; full text still not opened): EU label says before breakfast / "at least half an hour before breakfast"; calcium, iron, antacids separated by 4-5 h. Primary pass (verification/p-medicines.md): the Romanian Euthyrox RCP 4.5 says at least 2 h before aluminium, iron and calcium products and 4-5 h for cholestyramine/colestipol; soy is listed. Nouri keeps the stricter 4 h. Keep one statement in 06 using these. Grade B.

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
  - SGLT2 inhibitors plus very low-carb/ketogenic eating, prolonged fasting, dehydration, excess alcohol or large insulin reductions can cause (often euglycaemic) DKA (hyperglycaemic-crises consensus 2024 and ADA/EASD 2026, full texts; ADA Standards 2027 Section 9 by snippet). Long exercise and heat are not named by ADA; they count through dehydration (grade C). Low-carb or "train low" plans must be blocked for SGLT2i users. Hydration warnings in heat should mention it.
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
- Sources now in 10 section B: Academy 2016 (abstract, PMID 27886704) says appropriate in pregnancy and lactation; Meulenbroeks 2024 vegan-specific systematic review (PMID 39408296; 6 small studies) found lower protein, B12, vitamin D, calcium and iodine intake and lower birth weight in some studies, with B12 supplements normalising maternal and cord B12. DGE 2024 (no clear recommendation for or against in pregnancy and breastfeeding) and BDA 2017 remain web-search-only.

### 2.4 Gestational diabetes
- Not covered in any file.
- App rule (now sourced in 10 section A): if the user reports gestational diabetes, disable calorie deficits, Nouri-set carb targets, fasting and weight-loss features; never suggest carbohydrate below 175 g/day (IOM RDA); display only clinician-entered glucose targets; never interpret home glucose readings as a GDM diagnosis (IADPSG: capillary and venous values "are not interchangeable"). Show "your diabetes and pregnancy team sets your plan". Grade B/C.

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
| 05 | A9 hypoglycaemia levels | Level definitions verified in the ISPAD 2022 and ADA/EASD T1D consensus 2026 full texts; Level 3 has no glucose threshold, so 05 Rule 6 was rewritten. Dose CORRECTED to about 15 g (5–10 g on automated insulin delivery), repeated every 15 min until >70 mg/dL (ADA/EASD T1D 2026, PMID 42747450; verification/p-diabetes.md); ADA Standards 2027 Section 6 still not opened. | A for levels; B for dose |
| 05 | C1 KDIGO protein | Confirmed in the primary KDIGO 2024 PDF, p. S157 (verification/p-kidney-who.md). | B/C (KDIGO 2C; practice points C) |
| 06 | A11, A14, A15, A23, A24 | Re-checked by search extracts of EMC/EMA SmPCs (verification/v3, v4). Primary pass (verification/p-medicines.md): Verospiron (A11), Bonviva and Fosavance (A14), Rybelsus (A24) and Mounjaro (A23) opened in full; A23 lowered to C in the EU because the EU SmPC 4.5 needs no pill adjustment; A15 lithium Romanian label still not found. A14 ibandronate corrected to 60 min. v4 kept A for A11, A15 and A24 because extracts from several labels agree; v3 caps label-only items at B. | B until a primary SmPC is opened (A where several label extracts agree) |
| 06 | Vitamin K "more than 50% swing" threshold | Unverified number used as a trigger. | C |
| 06 | Creatine and eGFR under 60 | Unverified. | C |
| 08 | R16 EAU kidney-stone fluid targets | Intake 2.5-3.0 L and urine >2.5 L/24 h (Strong) confirmed on uroweb.org, EAU 2026 edition (verification/p-kidney-who.md); water reduces recurrence, LE 1a. | A for effect; B for exact numbers |
| 01 | R20 caffeine 8.8 h | Real source, but the decimal oversells precision. Small lab studies. | B, show as range |
| 02 | A1 training-load energy bands | Expert-derived bands graded A. | B |
| 04 | V15 DHA in pregnancy | Taken from secondary text. | B |
| 09 | Legal items from web | Core wording confirmed via verbatim secondaries (verification/v6: Rule 11 in full, Recital 19, AI Act Art. 50(1), GDPR Art. 8/9, claims articles); EUR-Lex not opened. Primary pass (verification/p-efsa-eu-law.md): MDCG 2019-11 Rev.1 opened, Rule 11 confirmed verbatim, no MDCG diet example exists; MDCG 2025-6 settles AI Act high-risk scope. | B (secondary verbatim; MDCG primary) |

---

## 4. Missing red flags and safety limits

1. Refeeding risk. Now covered in 10 (section C, Rules 12-17). NICE CG32 high risk = one or more of BMI <16, unintentional weight loss >15% in 3-6 months, little or no intake >10 days, low K/PO4/Mg before feeding; or two or more of BMI <18.5, weight loss >10% in 3-6 months, little or no intake >5 days, alcohol misuse or insulin/chemotherapy/antacids/diuretics (via Mehanna 2009, PMID 19284691, and Ponzo 2021, PMID 33074463; NICE text itself not opened). ASPEN 2020 adds eating disorders and hyperemesis as higher-risk comorbidities. App: freeze targets and refer; never generate a refeeding plan. Grade C.
2. Supplement liver injury. Green tea extract and some "fat burner" and bodybuilding products are linked to liver injury. Not in 06. Rule: warn against concentrated green tea extract and "fat burners"; red flag for yellow skin or eyes, dark urine. Source not retrieved. Unverified.
3. Isotretinoin + vitamin A supplements. Now researched in 11 section G. Rule: block vitamin A supplement suggestions for isotretinoin users. Grade B: the Romanian Sotret RCP 4.5 (rev. Sept 2024, opened in verification/p-medicines.md) says patients must not use vitamin A concomitantly.
4. Enzyme-inducing antiepileptics and vitamin D. Now researched in 11 section H (carbamazepine: 25OHD about 4 ng/mL lower, meta-analysis of 12 studies). Rule: "ask your doctor about vitamin D". Grade B.
5. Long-term corticosteroids. Bone, glucose and appetite effects. Now researched in 11 section I (ACR 2017 calcium and vitamin D doses still unverified; SmPC not opened).
6. ADHD stimulants. Appetite loss in young adults (Daniel's own peer group). Now researched in 11 section J. Rule: watch for low intake. Height, weight and appetite "at least 6 monthly" confirmed from the CHMP 2009 wording and the Romanian Concerta RCP (verification/p-medicines.md).
7. Antipsychotic weight gain. Now researched in 11 section K (Pillinger 2020 network meta-analysis: olanzapine and clozapine worst). Rule: no restrictive targets without the prescriber's input. Grade A for the ranking; labels not opened.
8. Alcohol and drug interactions. Only partly covered (metronidazole, sedatives, metformin, VKA, SGLT2 inhibitors). Verification/v3: the metformin SmPC says "Alcohol intoxication is associated with an increased risk of lactic acidosis, particularly in case of fasting, malnutrition or hepatic impairment"; a Trombostop RCP excerpt says no alcohol at all (not opened). EU SGLT2 SmPC 4.4 names alcohol abuse (v4). No single list yet.
9. Kidney stones beyond fluid. Now covered in 10 section D: normal calcium 1,000-1,200 mg/day unless a urologist has diagnosed absorptive hypercalciuria (Borghi 2002 RCT RR 0.49, men only, combined diet; grade B), salt 4-6 g/day, avoid animal protein >1 g/kg/day, limit oxalate-rich foods, no vitamin C supplements ≥1 g/day (men HR 1.19). EAU general measures (2026 edition, opened; verification/p-kidney-who.md) agree: balanced diet rich in vegetables and fibre; normal calcium 1-1.2 g/day (do not restrict); NaCl 4-5 g/day (stricter than 10's 4-6 g); animal protein 0.8-1.0 g/kg/day; "retain a normal BMI level" (no number); avoid excessive vitamin supplements. Oxalate: EAU §4.2.2 tells all stone formers to limit or avoid excessive oxalate-rich foods (unrated); strict oxalate restriction is rated Weak and is for hyperoxaluria only. So 10 Rule 21's "limit oxalate-rich foods" matches EAU if it says "limit excess", not "avoid". Citrate is a prescription treatment, not an app rule. AUA 2026 primary text not opened.
10. Romanian crisis and eating-disorder contacts. Now listed in 11 section M. 112 is the EU emergency number (consistent search summaries). No Romanian helpline was opened at source, and no dedicated eating-disorder helpline was verified; a person must call and check each one before release.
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

1. KDIGO 2024 CKD protein targets (needed for 1.3). Resolved: confirmed in the full KDIGO PDF (verification/p-kidney-who.md).
2. ADA hypoglycaemia levels and exercise guidance for diabetes. Levels and exercise framework verified via ISPAD 2022 full texts (verification/v2); levels, the ~15 g dose and the AID-exercise numbers (7–10 mmol/L target, 10–20 g pre-exercise, ketone check >15 mmol/L) verified in the ADA/EASD T1D 2026 and EASD/ISPAD 2025 full texts (verification/p-diabetes.md). ADA Standards 2027 Sections 5, 6, 9 and 15 and Riddell 2017 full texts still not opened.
3. SmPCs for levothyroxine, bisphosphonates, VKAs, metformin, SGLT2i. Resolved for most: Romanian Euthyrox, Trombostop (RCP 14886, rev. Feb 2023) and Sintrom RCPs and EU Bonviva, Fosavance, Xigduo/Forxiga/Jardiance and Mounjaro SmPCs opened in full (verification/p-medicines.md). Still open: any Trombostop text newer than Feb 2023; the Romanian lithium label.
4. EAU urolithiasis guideline numbers. Resolved: confirmed on uroweb.org, 2026 edition (verification/p-kidney-who.md); urine target >2.5 L/24 h (Strong); no numeric BMI range; full EAU update due 2028.
5. WHO 2025 salt-substitute guideline. Wording and hyperkalaemia and health-system conditions confirmed on WHO fact sheets (verification/p-kidney-who.md); population scope (adults; no recommendation for pregnancy and children; kidney impairment excluded) still extract-only because the PDF on iris.who.int is blocked; 01 [81] is the single citation.
6. NICE refeeding criteria. NICE page itself not opened; criteria confirmed via two peer-reviewed reproductions (10 R10, R12).
7. Pregnancy in vegans: Academy 2016 and a 2024 systematic review now in 10 section B; DGE 2024 and BDA 2017 still web-summary only.
8. Gestational diabetes nutrition guidance. Now in 10 section A; NICE NG3 (draft update reported June 2026), ADA Standards Section 15 (2027 edition now supersedes 2026; diabetesjournals.org blocked) and FIGO 2015 not opened.
9. Isotretinoin, antiepileptic, corticosteroid, stimulant, antipsychotic nutrition notes. Now in 11 (PubMed sources verified; Romanian Sotret, Depakine, carbamazepine, Concerta and Leponex RCPs and the EU Zyprexa SmPC opened in verification/p-medicines.md; corticosteroid labels not opened).
10. Romanian food table, helplines, drug brand mapping. Helplines listed in 11 section M (not verified at source). ANMDMR offers no bulk export or API that could be found (verification/v4). Romanian food table not researched.
11. Romanian and EU legal items in 09 (MDR Rule 11 text, GDPR age, AI Act Art. 50). Confirmed via verbatim secondaries (verification/v6); Rule 11 also confirmed verbatim in MDCG 2019-11 Rev.1 (verification/p-efsa-eu-law.md); EUR-Lex still not opened (bot challenge).
12. Whether Orthodox fasting changes INR at all. No data found. Ramadan data used as proxy.

## Unverified

Everything in this list is stated without a source opened in this session. Do not ship these as facts.

- Riddell 2017 exercise-diabetes numbers (framework now confirmed via ISPAD 2022, verification/v2; Riddell itself not opened).
- SGLT2 inhibitor euglycaemic DKA risk: now sourced for low-carb/ketogenic eating, fasting, dehydration and alcohol (hyperglycaemic-crises consensus 2024 and ADA/EASD 2026, full texts; ADA Standards 2027 Section 9 by snippet; EU SmPC 4.4 opened, verification/p-medicines.md, though the EU text does not name ketogenic diets; US label by extract; verification/v2, v4, p-diabetes). Exercise and heat are not named by ADA.
- (Resolved) Metformin alone has low hypoglycaemia risk: ADA/EASD T2D consensus 2026 Table 1 (hypoglycaemia "No" for metformin; "Yes" for sulfonylureas and insulin), PMID 42825923, full text. Exercise dose changes for insulin/SU remain grade C (not stated verbatim).
- DOACs are not affected by dietary vitamin K (not retrieved here).
- Lent about 7 weeks, Nativity fast about 6 weeks (not retrieved here).
- Romanian iodine deficiency history (not retrieved here).
- Green tea extract liver injury (not retrieved). Isotretinoin, antiepileptic, steroid, stimulant and antipsychotic effects: now in 11 (most labels opened in verification/p-medicines.md; corticosteroid labels not).
- USDA FoodData Central phylloquinone data (not retrieved here).
- 112 as the EU emergency number (consistent search summaries in 11 [M40]; not opened at source).
- All other items in sections 4 and 5 marked "Unverified".

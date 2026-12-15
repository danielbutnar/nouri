# Known conditions, symptoms and red flags

Scope: medical nutrition therapy (MNT) for common conditions, nutrition support for common symptoms, and the red flags that must send a user to a doctor. Primary user: adult in Romania (EU). European guidance is used first. US guidance is noted where it differs.

How to read this file:
- Every number has a source in brackets, for example [R12]. Numbered references are at the end.
- Evidence grades: **A** = guideline or consistent meta-analyses of RCTs. **B** = some RCTs or consistent strong cohorts. **C** = observational, mechanistic or expert opinion.
- Many guideline statements are graded "strong" by the guideline body but rest on low-quality evidence. Where that happens, the grade here follows the evidence, and the reason line says so.
- Some guideline full texts (KDIGO 2024, ESC 2024 hypertension, ESC/EAS lipids, ESPEN IBD, Riddell 2017) could not be opened in this session. Their numbers come from the guideline abstract, an official ESC/KDIGO summary found by web search, or a peer-reviewed summary. This is stated next to each one. Anything not confirmed is listed under "Unverified".

---

## Summary (what matters most for Nouri)

1. **Nouri should be a "condition-aware coach", not a prescriber.** For many conditions, the key numbers must be set by the user's clinician, and Nouri only displays and tracks them. This applies to the CKD protein, potassium and phosphorus limits, insulin and carb ratios in type 1 diabetes, fluid limits in heart failure, and any diet tied to a drug dose. Where guidelines give population defaults with good evidence, Nouri can apply them by default: sodium <2 g/day in hypertension and CKD, and ≥5% / 7–10% / ≥10% weight loss in MASLD [R4][R8][R10][R11].
2. **Sodium is the most reusable condition rule.** ESC 2024 (hypertension) and KDIGO 2024 (CKD) both set **<2 g sodium/day (about 5 g salt)** [R4][R5][R10]. ADA uses <2,300 mg/day [R2]. Heart failure is the exception. SODIUM-HF (n=806) found that a <1,500 mg/day target did not reduce clinical events [R12]. ESC and the HFA now advise only **≤5 g salt/day** in HF, with fluid limits of 1.5–2 L/day for selected patients only [R13].
3. **Weight loss is the main lever in metabolic conditions, and dose-response targets exist.** In prediabetes, the DPP lifestyle arm (goal ≥7% weight loss and 150 min/week activity) cut diabetes incidence by 58% [R3]. In type 2 diabetes, DiRECT gave 46% remission at 1 year and 36% at 2 years, and remission tracked weight lost (86% remission with ≥15 kg) [R14][R15]. In MASLD, guidelines target ≥5% weight loss for liver fat, 7–10% for inflammation and ≥10% for fibrosis [R10].
4. **There is no single "diabetes diet" or "PCOS diet".** ADA consensus says there is "no ideal mix" of macronutrients [R2]. The 2023 PCOS guideline found "no evidence to support any 1 type of diet composition over another" [R27]. Nouri should personalise eating patterns (Mediterranean, DASH, lower-carb, plant-based) to preference, not push one diet.
5. **Some diet–drug combinations are dangerous and need hard-coded safety rules.** Examples: SGLT2 inhibitors with ketogenic or very low-carb diets (euglycaemic ketoacidosis) [R44]. Insulin or sulfonylureas with alcohol or exercise (delayed hypoglycaemia) [R2][R18]. Potassium-enriched salt in moderate-to-advanced CKD [R5]. Levothyroxine taken with coffee, soy, calcium or iron [R31][R32].
6. **Diet helps many gut symptoms, but only after red flags are excluded.** Low-FODMAP has the strongest evidence for IBS [R21][R22][R23]. Soluble fibre (psyllium) above 10 g/day helps constipation [R37]. Most people with lactose malabsorption tolerate 12–15 g lactose, about one cup of milk [R38]. Each of these needs a "check red flags first" gate.
7. **Red flags must override any nutrition advice.** Examples: unintentional weight loss, dysphagia, GI bleeding, persistent vomiting, iron-deficiency anaemia without a clear cause in men or post-menopausal women, chest pain, and signs of hypo- or hyperglycaemia. These are triggers for "see a doctor", and some are urgent [R20][R30][R40][R41].
8. **Tracking can harm a minority.** Diet-app use is linked with disordered-eating symptoms in young women [R47], and the PCOS guideline asks clinicians to screen for disordered eating "regardless of weight" [R27]. Nouri needs a screening gate (for example SCOFF [R48]) and softer modes. It must never offer calorie targets when an eating disorder is suspected.
9. **Several supplements people expect to help do not.** Magnesium does not prevent nocturnal leg cramps in older adults (Cochrane) [R39]. Vitamin C does not lower urate meaningfully in gout [R7]. WCRF advises survivors against supplements unless a professional recommends them [R45]. Selenium lowers thyroid antibodies in Hashimoto's, but its effect on TSH is small [R33].

---

## Recommendations

Format: Recommendation | Value / range | Applies to | Grade + reason | Sources

### A. Diabetes and prediabetes

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| A1 | Intensive lifestyle programme for prediabetes: weight loss plus activity | ≥7% body weight loss; ≥150 min/week activity (DPP goals). This cut incidence by 58% vs placebo (metformin: 31%) over 2.8 years | Adults with prediabetes (DPP: mean BMI 34, age 51) | **A**: large RCT, replicated in Finnish DPS and Da Qing; cited in ADA consensus | [R3][R2] |
| A2 | No single ideal macronutrient split; individualise the eating pattern | Average intake in people with diabetes is about 45% carbohydrate, 36–40% fat and 16–18% protein. This is descriptive, not a target | Adults with T1D, T2D or prediabetes | **A**: ADA consensus based on a systematic review | [R2][R1] |
| A3 | Low or very low-carbohydrate eating is a valid option in T2D when glucose targets are not met or the goal is fewer drugs | Low-carb = 26–45% of energy from carbohydrate; very low-carb = 20–50 g non-fibre carbohydrate per day | Adults with T2D. **Not** with SGLT2 inhibitors unless the clinician agrees (see F4) | **A/B**: meta-analyses show lower A1C; long-term data weaker | [R2] |
| A4 | Fibre at least at population level, from whole foods first | ≥14 g fibre per 1,000 kcal (US DGA level used by ADA) | Diabetes and prediabetes | **B**: cohort data on mortality; modest A1C effect in RCTs | [R2] |
| A5 | Sodium | <2,300 mg/day (ADA). ESC/KDIGO <2 g/day applies if hypertension or CKD | Diabetes | **B**: BP benefit; ADA warns against going much lower | [R2][R4][R5] |
| A6 | Alcohol in moderation, with education on delayed hypoglycaemia | ≤1 drink/day for women, ≤2 for men (ADA consensus). Glucose check after drinking if on insulin or secretagogue | Adults with diabetes who drink | **C**: expert consensus, mechanistic | [R2] |
| A7 | Weight loss for T2D remission where suitable | Total diet replacement 825–853 kcal/day for 12–20 weeks, then food reintroduction and maintenance support. Remission 46% at 12 months, 36% at 24 months | T2D <6 years, BMI 27–45, not on insulin, **clinician-supervised (drugs withdrawn)** | **A/B**: cluster RCT; UK-only population | [R14][R15] |
| A8 | Greater weight loss gives greater benefit; no threshold | ≥5% or ≥7% gives benefit; ≥15% gives better outcomes | T2D with overweight | **A** | [R2] |
| A9 | Hypoglycaemia treatment, "15–15 rule" | Level 1: <70 mg/dL (3.9 mmol/L). Level 2: <54 mg/dL (3.0 mmol/L). Level 3: needs assistance. Treat with 15–20 g glucose and recheck after 15 min. Repeat if still low, then eat a meal or snack | Anyone on insulin or a sulfonylurea | **A**: ADA Standards; based on physiology and consensus | [R16][R17] |
| A10 | Carbohydrate counting for insulin dosing (T1D) | Meta-analysis of 9 paediatric studies: A1C −0.55% (95% CI −0.81 to −0.28), high heterogeneity | T1D on flexible insulin. **Ratios set by the clinician** | **B**: heterogeneous; adult data from other sources not retrieved | [R19] |
| A11 | Exercise in T1D: plan carbohydrate and insulin adjustment around exercise, use CGM where available | Specific glucose start ranges and g/h: see Unverified. EASD/ISPAD 2020 position statement gives CGM-based guidance | T1D | **C**: consensus | [R18][R17b] |

### B. Cardiovascular

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| B1 | Reduce sodium | <2 g sodium/day (about 5 g salt) | Adults with elevated BP or hypertension | **A**: ESC 2024; DASH-Sodium RCT | [R4][R4b][R6] |
| B2 | DASH-type diet combined with low sodium | DASH + low sodium lowered systolic BP by 11.5 mmHg in people with hypertension and 7.1 mmHg without, vs a high-sodium control diet | Adults with or without hypertension | **A**: landmark RCT | [R6] |
| B3 | Increase potassium, mainly from fruit and vegetables, or use potassium-enriched salt (75% NaCl / 25% KCl) | Food first. SSaSS: stroke rate ratio 0.86, MACE 0.87, death 0.88, with no excess serious hyperkalaemia | Hypertension **without moderate-to-advanced CKD**. SSaSS population: age ≥60 with high BP or prior stroke, rural China | **A/B**: one very large RCT; ESC 2024 supports; CKD exclusion is critical | [R4b][R5b][R9] |
| B4 | Limit alcohol | ESC prevention: ≤100 g alcohol/week. ESC 2024 HTN summary: ≤1 drink/day women, ≤2 men (refined limits) | Adults | **B** | [R4b][R42] |
| B5 | Aerobic plus resistance or isometric exercise | 150 min/week aerobic is associated with about −7 mmHg systolic (meta-analysis cited in ESC 2024 review) | Hypertension | **A** | [R4b] |
| B6 | Avoid sugar-sweetened drinks | Qualitative | Hypertension | **B** | [R4b] |
| B7 | CV prevention diet (relevant to dyslipidaemia) | Saturated fat <10% of energy; salt <5 g/day; fish 1–2×/week; red meat ≤350–500 g/week; limit processed meat | Adults, CV prevention | **A/B**: ESC 2021 prevention (values from ESC web summaries; full text not opened) | [R42] |
| B8 | Dyslipidaemia: lifestyle per ESC/EAS 2019 and 2025 focused update | Specific food targets not opened in this session (see Unverified) | Adults with dyslipidaemia | **A** for diet pattern (guideline) | [R43][R43b] |
| B9 | Heart failure: avoid high salt, do not push very low sodium | Salt ≤5 g/day. Fluid 1.5–2 L/day only in selected or advanced patients. SODIUM-HF: <1,500 mg/day target gave HR 0.89 (0.63–1.26) for the primary outcome, not significant | Chronic HF, NYHA II–III | **A** for "no benefit from strict sodium restriction" (RCT plus consensus) | [R12][R13][R13b] |

### C. Kidney, liver, gout

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| C1 | Protein in CKD | 0.8 g/kg/day in CKD G3–G5 (KDIGO 2C). Avoid >1.3 g/kg/day if at risk of progression (practice point). Very low-protein 0.3–0.4 g/kg plus ketoanalogues only under specialist care | Adults with CKD G3–G5, not on dialysis | **B/C**: KDIGO grade 2C | [R5][R5b] |
| C2 | Sodium in CKD | <2 g/day (<90 mmol/day; <5 g salt) | CKD | **B**: KDIGO 2C | [R5b] |
| C3 | Potassium in CKD: no blanket restriction. Review diet only if hyperkalaemia. Favour plant foods; limit non-plant and additive potassium | Clinician-set if K+ is high | CKD | **C**: evidence for food restriction is lacking; paradigm is shifting | [R5b][R35] |
| C4 | Protein in diabetic kidney disease: do not go below 0.8 g/kg/day | 0.8 g/kg/day | Diabetes with non-dialysis CKD | **B** | [R2] |
| C5 | MASLD weight loss | ≥5% to reduce liver fat; 7–10% for inflammation; ≥10% for fibrosis (sustained). Cohort: ≥10% loss gave 90% NASH resolution and 45% fibrosis regression | Adults with MASLD and overweight | **A**: EASL-EASD-EASO 2024, LoE 2, strong | [R10][R11] |
| C6 | MASLD diet quality | Mediterranean-like pattern, limit ultra-processed food, avoid sugar-sweetened drinks | Adults with MASLD | **A/B**: LoE 2, strong | [R10] |
| C7 | MASLD and alcohol | Discourage alcohol. Stop completely in advanced fibrosis or cirrhosis | MASLD / SLD | **B/C**: LoE 3, strong | [R10] |
| C8 | MASLD and coffee | Associated with less liver damage in observational studies. Nouri may mention it but not prescribe | MASLD | **C**: LoE 4 | [R10] |
| C9 | Gout lifestyle (all conditional) | Limit alcohol (low certainty), purines (low), high-fructose corn syrup (very low). Weight loss if overweight (very low). **Against** vitamin C supplements | Adults with gout | **C**: ACR 2020, low or very low certainty. Diet is an adjunct to urate-lowering therapy | [R7] |
| C10 | Gout urate target is clinician territory | Serum urate <6 mg/dL (360 µmol/L); <5 mg/dL if severe | Adults with gout on ULT | **A**: EULAR and ACR | [R7][R8] |

### D. Gut

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| D1 | GERD: weight loss if overweight | — | Adults with GERD and BMI ≥25 | **A/B**: ACG strong, moderate evidence | [R24] |
| D2 | GERD: no meals within 2–3 h of bedtime; raise head of bed for night symptoms; avoid tobacco; avoid personal trigger foods | 2–3 h | Adults with GERD | **C**: ACG conditional, low evidence | [R24] |
| D3 | IBS first-line: general diet advice plus soluble fibre (ispaghula/psyllium) started low | 3–4 g/day, increased slowly. Avoid wheat bran | Adults with IBS | **A/B**: BSG strong, moderate (from abstract/summary) | [R22][R22b] |
| D4 | IBS: low-FODMAP diet, time-limited, ideally dietitian-led, then reintroduce | NMA (13 RCTs): RR of no improvement 0.67 vs habitual diet. 2025 NMA (28 RCTs): RR 0.51. A starch- and sucrose-reduced diet ranked higher on 2 trials | Adults with IBS, coeliac disease excluded | **A**: ACG recommends; consistent NMAs; most trials in secondary care | [R21][R22][R23][R23b] |
| D5 | IBS: gluten-free diet not recommended | — | IBS without coeliac disease | **C**: BSG weak | [R22b] |
| D6 | Coeliac disease: lifelong strict gluten-free diet; test **before** removing gluten | EU "gluten-free" = ≤20 mg/kg gluten; "very low gluten" = ≤100 mg/kg | Diagnosed coeliac disease | **A**: ESsCD 2019/2025; EU law | [R25][R25b][R26] |
| D7 | IBD: no single diet is recommended for remission. Treat iron deficiency; screen for malnutrition | — | IBD | **B/C**: ESPEN 2023 (abstract only) | [R28] |
| D8 | Lactose intolerance: most people tolerate a moderate dose; no need for total avoidance | 12–15 g lactose (about 1 cup of milk) | Adults with lactose malabsorption | **B**: systematic review, moderate quality | [R38] |
| D9 | Chronic constipation: fibre supplement, preferably psyllium | >10 g/day for ≥4 weeks. Responders 66% vs 41% (RR 1.48). Flatulence increases | Adults with chronic constipation | **A/B**: meta-analysis of 16 RCTs, heterogeneous | [R37] |

### E. Blood, thyroid, bone, hormones, cancer, migraine, allergy

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| E1 | Iron-deficiency anaemia: diet alone is not treatment. The cause must be investigated (GI cause in about one third of men and post-menopausal women) | Oral iron 50–100 mg elemental once daily, fasting (BSG). Alternate-day dosing raises fractional absorption (21.8% vs 16.3%) | Adults with confirmed IDA, **after medical review** | **A** (BSG guideline); **B** for alternate-day dosing (small RCTs in iron-depleted women) | [R30][R36] |
| E2 | B12 deficiency: oral treatment is an option | 1,000–2,000 µg/day oral gave serum B12 similar to IM (low-quality evidence) | Adults with confirmed deficiency; route decided by clinician (not for severe neurological cases; see Unverified) | **B/C**: Cochrane, 3 small RCTs | [R34] |
| E3 | Levothyroxine: separate from food, coffee, soy, calcium and iron | Take on an empty stomach, or at bedtime, consistently. Morning and bedtime are equally effective | Adults on levothyroxine | **B**: systematic review of 63 studies; small RCTs | [R31][R32][R46] |
| E4 | Selenium in Hashimoto's: not routine | TPOAb SMD −0.96; TSH SMD −0.21 (not on hormone therapy). No proven clinical benefit | Hashimoto's | **B/C**: meta-analysis, high heterogeneity for antibodies; surrogate outcomes only | [R33] |
| E5 | Osteoporosis / post-menopausal bone health | Protein 1.0–1.2 g/kg/day with 20–25 g per main meal; vitamin D 800 IU/day (25OHD >50 nmol/L); calcium 1,000 mg/day; exercise 3–5×/week | Post-menopausal women | **B/C**: ESCEO consensus; calcium RCTs show only a +0.6–1.8% BMD gain | [R29][R29b][R29c] |
| E6 | PCOS: healthy lifestyle for all; no specific diet type is superior; if weight loss is the goal, use a tailored energy deficit; watch for weight stigma and disordered eating | Energy deficit 30% or 500–750 kcal/day appears in summaries (see Unverified) | Women with PCOS | **A** for lifestyle; **B/C** for diet type (low-quality evidence) | [R27][R27b] |
| E7 | Cancer survivors: follow WCRF cancer-prevention recommendations "if you can", with professional input; no supplements unless advised | — | Adults after cancer diagnosis (not during active treatment without oncology input) | **C**: WCRF; CUP Global evidence "limited" | [R45][R45b][R45c] |
| E8 | Migraine: identify personal triggers (alcohol and caffeine are most commonly reported); no diet is proven | — | Adults with migraine | **C**: systematic review of mostly low-quality studies | [R49] |
| E9 | Migraine: CoQ10 may reduce frequency and duration, but not severity | Meta-analysis of 6 RCTs (n=371) | Adults with migraine; discuss with doctor | **B/C** | [R50] |
| E10 | Food allergy (IgE-mediated): strict avoidance of confirmed allergens, dietitian support, written plan and adrenaline auto-injector prescribed by a doctor | EU labels must show 14 allergen groups (Reg. 1169/2011 Annex II) | Diagnosed food allergy | **A**: EAACI 2023/2025 | [R51][R52][R53] |

### F. Symptoms and cross-cutting safety

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| F1 | Night-time leg cramps: do not recommend magnesium | No effect: −0.18 cramps/week (−0.84 to 0.49) | Older adults with idiopathic cramps | **A**: Cochrane, moderate–high certainty | [R39] |
| F2 | Bloating in IBS: low-FODMAP is the only diet superior to habitual diet for bloating | RR 0.55 | IBS | **A/B** | [R23b] |
| F3 | Screen for disordered eating before offering calorie or weight targets | SCOFF ≥2 "yes" answers = positive screen (100% sensitivity in the original study; 84.6% in primary care) | All users, especially young women, PCOS, T1D | **B/C** | [R48][R47][R27] |
| F4 | SGLT2 inhibitor plus ketogenic/very low-carb diet = euglycaemic DKA risk | Block very low-carb plans unless the clinician confirms | People on gliflozins | **C**: case reports, mechanism; regulatory warnings not retrieved | [R44] |

---

## What changes the advice (modifiers)

- **CKD stage (eGFR category G1–G5, albuminuria A1–A3).** This changes protein (0.8 g/kg in G3–G5; ceiling 1.3 g/kg), the potassium approach, and whether potassium-enriched salt is safe [R5][R5b]. Dialysis changes protein needs entirely (higher; KDOQI 2020 [R5c]), so Nouri must not apply non-dialysis rules.
- **Medications.**
  - Insulin or sulfonylureas: hypoglycaemia rules, plus alcohol and exercise warnings [R2][R16].
  - SGLT2 inhibitors: no ketogenic diet without the clinician [R44].
  - Metformin: B12 watch (meta-analysis not opened; see Unverified).
  - Levothyroxine: timing apart from coffee, soy, calcium and iron [R31][R32].
  - RAS inhibitors, potassium-sparing diuretics or CKD: no potassium salt substitutes [R5b].
  - PPIs: may contribute to iron deficiency [R30].
  - Diuretics in HF: fluid advice only from the clinician [R13].
- **Sex and life stage.**
  - Pre-menopausal women with IDA: menstrual loss is common, and GI investigation is less often needed after coeliac screening [R30].
  - Men and post-menopausal women with IDA: GI investigation is needed [R30].
  - Post-menopausal women: bone and protein targets [R29b].
  - Pregnancy: excluded from this file and handled by the life-stage area. Nouri should switch off weight-loss rules.
- **Age.**
  - Unexplained weight loss carries the greatest cancer link in men ≥50 and women ≥70 [R40].
  - Upper GI symptoms with weight loss at ≥55 trigger a suspected-cancer referral (NICE) [R41].
  - The ADA sets separate standards for older adults [R1].
- **Body weight / BMI.** Weight-loss rules (MASLD, T2D, GERD, gout, PCOS) apply only when the person is overweight. In PCOS and MASLD, weight-neutral advice still applies [R10][R27].
- **Disease activity.** Active IBD, a gout flare, decompensated HF and advanced cirrhosis all move the user from "lifestyle coaching" to "follow your care team" [R10][R13][R28].
- **Goals.** A sports goal in T1D needs exercise-specific glucose planning [R18]. A muscle-gain goal (high protein) conflicts with CKD protein ceilings [R5b]. CKD must win.
- **Region.** EU labelling (14 allergens; gluten-free ≤20 mg/kg) differs from US labelling (the US list is shorter; not retrieved) [R52][R26]. Sodium targets differ: ESC/KDIGO <2 g vs ADA <2.3 g [R2][R4]. Lab units differ: mmol/L in Romania/EU vs mg/dL in the US for glucose and urate. Nouri must store both.

---

## Conflicts and open debates

1. **Sodium in heart failure.** The traditional advice is strict restriction. SODIUM-HF found no event reduction at <1,500 mg/day [R12]. The ESC/HFA 2024 consensus downgraded advice to ≤5 g salt/day and fluid restriction only in selected patients [R13]. The AHA/ACC/HFSA 2022 guideline is the US counterpart [R13b]; its exact sodium wording was not retrieved. **Nouri:** never push <1.5 g/day sodium in HF; defer to the cardiologist.
2. **How low sodium should go in diabetes.** ADA warns that some cohort data show higher mortality at the lowest intakes and advises caution below 2,300 mg/day [R2]. ESC 2024 sets <2 g/day for hypertension [R4]. The gap is small (300 mg). **Nouri:** use <2 g when hypertension or CKD is present, otherwise <2.3 g.
3. **Potassium in CKD.** Old practice was restriction. Newer views say evidence for dietary restriction is lacking. KDIGO 2024 favours plant-based diets, with critics noting this is a practice point without high-quality data [R5b][R35]. **Nouri:** no blanket potassium limits; show clinician-set limits only.
4. **Protein in CKD.** KDIGO suggests 0.8 g/kg (weak, 2C) [R5b]. ADA says going below 0.8 g/kg in diabetic kidney disease gives no benefit and risks malnutrition [R2]. Muscle-gain and sport goals (1.6+ g/kg; see area 02/03) conflict. CKD must override.
5. **Best IBS diet.** Low-FODMAP has the most evidence [R21][R22]. The 2025 NMA ranked a starch- and sucrose-reduced diet first for global symptoms, but on only 2 trials [R23b]. BSG puts low-FODMAP second-line, after traditional advice and soluble fibre [R22b]. ACG simply "recommends a limited trial" [R21]. This is a UK vs US difference in sequencing.
6. **Selenium in Hashimoto's.** It lowers antibodies, with a small TSH effect only in untreated patients and no proven symptom benefit [R33]. Many patient sites promote it. **Nouri:** neutral and informational; mention selenium toxicity risk at high doses (UL not retrieved here; see area on supplements).
7. **Alcohol.** ADA's 2019 consensus allows ≤1/≤2 drinks and cites lower T2D incidence with moderate drinking [R2]. EASL-EASD-EASO 2024 says emerging evidence "does not support a protective effect" in people with cardiometabolic risk [R10]. ESC prevention caps at 100 g/week [R42]. **Nouri:** never recommend starting alcohol for health.
8. **Levothyroxine timing.** The classic advice is fasting morning dosing. A systematic review found bedtime equally effective [R31]. Small trials agree [R46]. **Nouri:** consistency matters more than clock time; let the user pick, with the doctor's agreement.
9. **Very low-carb diets in T2D.** ADA accepts them as viable [R2]. The risks are SGLT2 inhibitors (euglycaemic DKA) [R44] and hypoglycaemia on insulin or sulfonylureas unless doses are adjusted. Long-term adherence data are weaker.
10. **Calcium supplements.** BMD gains are small (0.7–1.8%) and do not grow over time [R29c]. ESCEO still advises 1,000 mg/day total intake [R29b]. **Nouri:** food first; supplements only on medical advice.

---

## What Nouri must ask the user (inputs)

**Essential** (needed to switch on safety rules):

| Input | Why |
|---|---|
| Diagnosed conditions (checklist: T1D, T2D, prediabetes, hypertension, high cholesterol, HF, CKD with stage if known, MASLD/fatty liver, gout, GERD, IBS, IBD, coeliac, lactose intolerance, food allergy, anaemia, B12 deficiency, hypothyroid/Hashimoto's, osteoporosis, PCOS, cancer history, migraine, eating disorder history) | Routes the user to condition rule packs. Each pack has clinician-set fields |
| Medications by active ingredient (insulin, sulfonylureas, SGLT2 inhibitors, GLP-1 RAs, metformin, levothyroxine, diuretics, ACE inhibitors/ARBs/MRAs, warfarin, PPIs, iron, urate-lowering drugs) | Drug–diet safety rules [R2][R5b][R31][R44] |
| Allergens (EU 14) and severity (has adrenaline auto-injector? anaphylaxis history?) | Hard filter on recipes; severe allergy means no "small amounts" logic [R51][R52] |
| Pregnancy / breastfeeding / trying to conceive | Switches off weight-loss and some supplement rules |
| History of an eating disorder; SCOFF screen (5 yes/no questions) | Gates calorie tracking and weight targets [R48][R27] |
| Age, sex, weight, height | Protein g/kg, weight-loss % targets, red-flag age thresholds [R40][R41] |
| Clinician-set targets, if any: CKD protein g/kg, potassium/phosphate limits, fluid limit (HF), carb-to-insulin ratio (T1D), glucose targets | Nouri must display these, not invent them |

**Optional** (improves personalisation):

| Input | Why |
|---|---|
| Recent lab values: HbA1c, eGFR, ACR, K+, LDL-C, triglycerides, urate, ferritin, Hb, B12, TSH, ALT/FIB-4, 25(OH)D | Context and trend display; never diagnosis |
| Home BP readings | ESC recommends home BP monitoring; Nouri can show trends [R4b] |
| CGM/glucose meter data (T1D/T2D) | Exercise and meal feedback [R17b] |
| Symptom diary (bloating, stool form, reflux, headaches, cramps, sleep, energy) | Symptom-diet correlation, IBS reintroduction phases |
| Alcohol intake (units/week) | MASLD, gout, HTN, diabetes rules [R7][R10] |
| Cultural or religious fasting (e.g. Orthodox fasts) | Hypoglycaemia risk when fasting on insulin or sulfonylureas; dairy-free fasting days vs calcium/protein |

---

## What Nouri should track over time, and how often

| Item | Frequency | Condition | Why / source |
|---|---|---|---|
| Body weight | Weekly (not daily if disordered-eating risk). HF: daily **only if the cardiologist asks** | T2D, MASLD, PCOS, gout, GERD; HF | % weight loss targets [R10][R14]. Unintended loss is a red flag [R40] |
| % weight change from baseline | Computed monthly | All | Trigger for MASLD 5/7–10/10% milestones [R10]; trigger for unexplained loss |
| Sodium (estimated from food log) | Daily average, weekly view | HTN, CKD, HF, diabetes | <2 g/day target [R4][R5b] |
| Potassium (estimated) | Weekly view; only if the clinician set a limit | CKD with hyperkalaemia | [R35] |
| Protein g/kg/day | Weekly average | CKD, osteoporosis, sarcopenia risk | 0.8 g/kg (CKD) [R5b]; 1.0–1.2 g/kg (post-menopausal) [R29b] |
| Carbohydrate g per meal | Per meal | T1D (insulin dosing), T2D on insulin | [R19] |
| Glucose readings and hypo events | As entered or synced | Diabetes on insulin/SU | Hypo-level classification [R16] |
| Fibre g/day | Weekly | Diabetes, constipation, IBS | ≥14 g/1,000 kcal [R2]; psyllium >10 g/day [R37] |
| Alcohol units | Weekly | MASLD, gout, HTN, diabetes | [R7][R10][R42] |
| Symptom scores (bloating, pain, stool form, reflux) | Daily during elimination/reintroduction; otherwise weekly | IBS, GERD, lactose | To support the low-FODMAP reintroduction phase [R22b] |
| Headache days | Per event | Migraine | Personal trigger finding [R49] |
| Medication timing vs meals/coffee | Daily (optional reminder) | Levothyroxine, iron | [R31][R36] |
| Lab values (user-entered) | When available (e.g. HbA1c every 3–6 months; eGFR/ACR, lipids, ferritin per clinician) | Various | Display only |
| SCOFF re-screen | Every 6 months, or when behaviour flags appear | All users who track calories | [R48] |
| Red-flag symptom check | Monthly prompt plus any time a symptom is logged | All | [R41] |

---

## Rules Nouri could implement (if/then, each tied to a source)

Rule format: IF condition THEN action [source]. Thresholds are defaults unless the clinician overrides them.

**Diabetes**
1. IF prediabetes AND BMI ≥25, THEN offer a weight-loss goal of ≥7% and an activity goal of ≥150 min/week [R3].
2. IF T2D, THEN offer a choice of eating patterns (Mediterranean, DASH, plant-based, low-carb 26–45% energy). Do not impose one [R2].
3. IF the user selects very low-carb (<50 g/day) AND takes an SGLT2 inhibitor, THEN block it and say "Ask your doctor first. This combination can cause ketoacidosis" [R44].
4. IF the user selects very low-carb or intensive weight loss AND takes insulin or a sulfonylurea, THEN require confirmation that the clinician has adjusted doses [R2][R16].
5. IF on insulin or a sulfonylurea AND logs glucose <70 mg/dL (3.9 mmol/L), THEN show "Take 15–20 g fast glucose, recheck in 15 min, repeat if still low, then have a meal or snack" [R16][R17].
6. IF glucose <54 mg/dL (3.0 mmol/L), OR the user reports confusion or needing help, THEN show an urgent alert: "Severe hypo: get help, glucagon if prescribed, call 112 if unconscious." Do not give food advice to an unconscious person [R16].
7. IF on insulin or a sulfonylurea AND logs alcohol, THEN remind about delayed hypoglycaemia and a bedtime glucose check [R2].
8. IF T2D <6 years, BMI 27–45, not on insulin, AND the user asks about remission, THEN explain the DiRECT approach and say it needs medical supervision. Do not start total diet replacement inside the app [R14][R15].

**Blood pressure and heart**
9. IF hypertension or elevated BP, THEN set the sodium target to <2,000 mg/day and show a DASH-style plan [R4][R6].
10. IF hypertension AND no CKD G3b+ AND no potassium-raising drugs (ACE inhibitor/ARB/MRA/K-sparing diuretic) flagged, THEN suggest potassium-rich foods. Potassium-enriched salt only with a "check with your doctor" note [R4b][R9].
11. IF CKD G3b–G5 OR on an MRA/K-sparing diuretic, THEN never suggest salt substitutes containing KCl [R5b][R35].
12. IF heart failure, THEN set salt ≤5 g/day (≈2 g sodium) and do NOT set a lower default. Fluid limit only if the clinician enters one [R12][R13].
13. IF HF AND weight gain >2 kg in 3 days is logged, THEN prompt "Contact your HF team" (threshold: see Unverified; use only if the clinician sets it).

**Kidney, liver, gout**
14. IF CKD G3–G5 and not on dialysis, THEN protein display target = 0.8 g/kg/day, with a warning if >1.3 g/kg/day. Do not combine with high-protein sport goals [R5b].
15. IF dialysis, THEN disable default protein, potassium and phosphate rules and require clinician-set values [R5c].
16. IF MASLD AND BMI ≥25, THEN show weight-loss milestones at 5%, 7–10% and 10%. Promote a Mediterranean-like pattern, fewer ultra-processed foods and no sugary drinks [R10].
17. IF MASLD with advanced fibrosis or cirrhosis, THEN alcohol target = 0. Do not apply calorie deficits without the hepatologist (risk of sarcopenia in cirrhosis; detail not retrieved) [R10].
18. IF gout, THEN suggest limiting alcohol, high-purine foods and HFCS/sugary drinks; weight loss if overweight. Do not suggest vitamin C supplements [R7].

**Gut**
19. IF IBS (diagnosed) AND no red flags, THEN step 1: regular meals, soluble fibre 3–4 g/day rising slowly. Step 2: offer a 2–6 week low-FODMAP elimination followed by structured reintroduction, and suggest a dietitian [R22b][R21]. (Elimination length: see Unverified.)
20. IF IBS-type symptoms but **no diagnosis**, THEN do not start low-FODMAP or gluten-free. Advise coeliac testing **before** cutting gluten [R21][R25].
21. IF coeliac disease, THEN filter recipes to gluten-free (EU ≤20 mg/kg claim). Flag oats unless labelled gluten-free [R26].
22. IF lactose intolerance, THEN allow up to 12–15 g lactose per sitting; suggest lactose-free dairy or hard cheese to keep calcium intake [R38].
23. IF GERD, THEN suggest no food within 2–3 h of bedtime, a head-of-bed raise for night symptoms, a personal trigger log, and weight loss if overweight [R24].
24. IF chronic constipation, THEN suggest psyllium building to >10 g/day for ≥4 weeks, with fluids. Warn about initial wind [R37].

**Other**
25. IF on levothyroxine, THEN schedule a reminder: dose on an empty stomach (or at bedtime, consistently), with coffee, soy, calcium and iron kept separate. Gap length: see Unverified; a common clinical practice is 30–60 min before breakfast and 4 h from calcium/iron [R31][R32].
26. IF IDA diagnosed AND oral iron prescribed, THEN offer a reminder for once-daily or alternate-day dosing (per the prescriber), away from tea, coffee and calcium, and log GI side effects [R30][R36].
27. IF post-menopausal woman OR osteoporosis, THEN protein target 1.0–1.2 g/kg/day with 20–25 g per main meal; calcium ≥1,000 mg/day from food first; vitamin D 800 IU/day per doctor [R29b].
28. IF PCOS, THEN do not prescribe a "PCOS diet". Use the user's preferred healthy pattern. If weight loss is chosen, apply a modest energy deficit. Run the disordered-eating screen first [R27].
29. IF cancer history AND in active treatment, THEN disable weight-loss goals and supplements, and show "Follow your oncology team". IF survivor and finished treatment, THEN apply WCRF prevention recommendations with a professional-check prompt [R45].
30. IF food allergy, THEN apply a hard allergen filter, including "may contain" warnings where data exist. Never suggest "trace" amounts [R51][R52].
31. IF the user logs night leg cramps, THEN do not suggest magnesium for cramps. Suggest stretching and a medication review with a doctor (statins/diuretics: not verified here) [R39].
32. IF SCOFF ≥2 OR an eating-disorder history, THEN hide calorie numbers, disable weight-loss targets, show supportive resources and suggest professional help [R48][R27].

---

## Red flags and safety limits (when Nouri must say "see a doctor" or refuse)

**Urgent: call 112 or go to emergency now**
- Chest pain, pressure or tightness, especially with breathlessness or sweating. Nouri should not give reflux advice for new chest pain (expert consensus; not separately cited).
- Severe hypoglycaemia (<54 mg/dL / 3.0 mmol/L with confusion, seizure or unconsciousness; Level 3) [R16].
- Signs of anaphylaxis after food (throat swelling, breathing difficulty): use adrenaline if prescribed, then call 112 [R51].
- Vomiting blood or black tarry stools [R24][R30].
- In diabetes: vomiting with abdominal pain, deep breathing or drowsiness, especially on SGLT2 inhibitors even with normal glucose (possible DKA) [R44]. (ADA hyperglycaemic-crisis thresholds: see Unverified.)
- Sudden breathlessness or rapid weight gain with swelling in heart failure (contact HF team urgently) [R13].

**See a doctor soon (days to 2 weeks)**
- **Unintentional weight loss.** In UK primary care, 2.2% were diagnosed with cancer within 2 years. Cancer risk is highest in men ≥50 and women ≥70 [R40]. A commonly used threshold is >5% in 6–12 months (not verified in a retrieved source; see Unverified). Nouri must check whether the loss was intended.
- **Dysphagia** (food sticking, painful swallowing) at any age: NICE says suspected-cancer referral [R41]. ACG says endoscopy for dysphagia and other alarm symptoms [R24].
- **Age ≥55 with weight loss AND upper abdominal pain, reflux or dyspepsia**: NICE suspected-cancer pathway [R41].
- **Rectal bleeding or blood in stool**; change in bowel habit; unexplained abdominal pain ≥50 (NICE: FIT test) [R41].
- **Persistent vomiting**, GI bleeding or anaemia with reflux symptoms: ACG says endoscopy [R24].
- **Iron-deficiency anaemia** in men or post-menopausal women, or IDA not explained by periods: needs GI investigation. Diet alone is not acceptable [R30].
- **New IBS-like symptoms with any alarm feature** (weight loss, bleeding, nocturnal symptoms, family history of bowel cancer/IBD/coeliac): IBS diet rules stay off until reviewed [R21][R22].
- **Diarrhoea** with suspected coeliac disease or IBD: ACG recommends coeliac serology and faecal calprotectin [R21].
- **Repeated hypoglycaemia** (≥2 Level 1 episodes per week; threshold set as product logic, not from a source) or any Level 2: review medication with the doctor [R16].
- **Persistent fatigue, breathlessness, pallor**: possible anaemia, thyroid problem or diabetes. Nouri can suggest blood tests via the doctor but must not attribute it to diet alone (expert consensus).
- **Numbness, tingling, memory change or glossitis** with low B12 intake, vegan diet or metformin: possible B12 deficiency; needs blood test (symptom list from general clinical knowledge; see Unverified).

**Nouri must refuse or hand over when:**
- Asked to set CKD potassium/phosphate limits, dialysis diets, HF fluid limits, insulin doses or carb ratios. Display clinician values only [R5b][R5c][R13][R19].
- Asked to stop or change medication (including using diet to replace levothyroxine, insulin or urate-lowering therapy).
- An eating disorder is suspected (SCOFF positive) and the user requests aggressive deficits [R48].
- The user is in active cancer treatment and asks for restrictive or "anti-cancer" diets or high-dose supplements [R45].
- The user is pregnant and requests weight-loss or ketogenic diets (handled by the life-stage area).
- Symptoms suggest a red flag, even if the user only asked about food.

**Safety design for the condition-rule library**
- Store each condition as a **rule pack** with: source ID and year, evidence grade, population, exclusions, clinician-overridable fields, and a "last reviewed" date. ADA updates every January [R1], so ADA rules need an annual review job.
- **Precedence order** when rules conflict: (1) red flags; (2) allergy and medication safety; (3) clinician-entered targets; (4) organ-failure conditions (CKD, HF, cirrhosis); (5) metabolic conditions; (6) user goals (sport, body composition); (7) general healthy eating.
- **Clinician-set only** (no app default): CKD G4–G5/dialysis protein, potassium, phosphate; HF fluid; insulin ratios and correction factors; glucose targets in pregnancy, children or older frail adults; very low-energy diets (<1,000 kcal); urate, LDL and HbA1c targets (display only).
- **App-set defaults allowed** (strong guideline, low harm): sodium <2 g (HTN/CKD); fibre; Mediterranean/DASH pattern; MASLD weight-loss milestones; GERD meal timing; gluten-free filtering for diagnosed coeliac disease; allergen filters.
- Every condition rule must carry the phrase "supports, does not replace, your doctor" and a link to the source.
- **Regulatory note.** Software that gives patient-specific treatment recommendations may qualify as a medical device under EU MDR (Rule 11). This was not researched here; see Unverified and flag for legal review.

---

## Data sources Nouri could use

| Source | Use | Licence / notes |
|---|---|---|
| EU Regulation 1169/2011 Annex II (14 allergens) | Allergen taxonomy | EU law, free (EUR-Lex) [R52] |
| EU Implementing Regulation 828/2014 | Gluten-free claim thresholds | EU law, free [R26] |
| Open Food Facts | Barcode → ingredients, allergens, sodium, "gluten-free" labels in RO/EU | ODbL (licence not verified this session) |
| National food composition tables (e.g. CIQUAL France, USDA FoodData Central) | Sodium, potassium, phosphorus, protein, fibre per food | CIQUAL open licence; USDA public domain (not verified this session) |
| Monash University FODMAP data | FODMAP content of foods | Proprietary; licence required (not verified) |
| WHO ATC/DDD index + EMA/ANMDMR product lists | Map Romanian brand names to active ingredients for drug–diet rules | See region area file |
| KDIGO, ESC, EASL, ADA, ACG, BSG, ACR, EULAR, EAACI, ESsCD guideline documents | Rule pack sources | Copyrighted; cite, do not copy text |
| NICE NG12 | Red-flag thresholds (UK) | Open Government Licence (UK) [R41] |

---

## Unverified

These items are commonly stated but were **not confirmed** in a source retrieved in this session. Do not implement them as numbers without checking.

- Riddell 2017 T1D exercise consensus: pre-exercise glucose start ranges (e.g. 7–10 mmol/L "OK to start", <5 mmol/L "eat first", >15 mmol/L check ketones) and in-exercise carbohydrate g/h. Secondary news reports gave 0.5 g/kg/h or up to 60 g/h, plus 20% basal insulin reduction overnight; these varied between reports [R18 only abstract retrieved].
- ADA Standards 2026 Section 5 and Section 6 exact wording (full text not available). Hypoglycaemia values used are from ADA professional materials found by web search [R16][R17].
- ADA hyperglycaemic crisis / DKA thresholds and sick-day rules.
- Metformin-associated B12 deficiency prevalence and screening interval (meta-analyses found but not opened).
- B12: whether oral treatment is suitable in severe neurological deficiency (Cochrane did not assess this).
- KDIGO 2024 practice-point wording on potassium and phosphate; numbers are from the NephJC summary and KDIGO patient takeaways [R5b].
- ESC/EAS 2019 and 2025 lipid guideline diet specifics (e.g. plant sterols 2 g/day, fibre, trans fat): not opened.
- ESC 2024 HTN exact class/level for potassium-enriched salt and the exact alcohol wording.
- ESPEN 2023 IBD: specific statements on low-fibre diet in stricturing Crohn's, vitamin D and exclusion diets.
- ESsCD 2025 Part 2 (management) details; oats tolerance.
- Low-FODMAP elimination length (2–6 weeks commonly quoted).
- Levothyroxine gap times (30–60 min before food; 4 h from calcium/iron).
- PCOS energy deficit "30% or 500–750 kcal/day" (seen in secondary summaries; the 2023 summary text retrieved says "tailored energy deficit" without numbers) [R27b].
- HF "weight gain >2 kg in 3 days" alert threshold.
- "Unintentional weight loss >5% in 6–12 months" definition.
- Iodine supplementation guidance in Hashimoto's (excess iodine risk) and soy–thyroid effects beyond absorption.
- Hypothyroidism dietary iodine and selenium upper limits (EFSA ULs): see the supplements area.
- Euglycaemic DKA: frequency and EMA/FDA label warnings (only a case report was retrieved) [R44].
- US allergen list (FALCPA + sesame, 9 allergens), to contrast with the EU 14.
- EU MDR Rule 11 implications for Nouri's condition features.
- Licences for Open Food Facts, CIQUAL, USDA and Monash.
- Evidence for diet in fatigue, poor sleep and low appetite in otherwise healthy adults: no specific guideline was retrieved for this area. Nouri should treat these as "check basics (meals, protein, iron, caffeine/alcohol timing) and see a doctor if persistent". Low appetite with weight loss is a red flag [R40].
- Chest pain and other urgent signs are listed from general clinical consensus, not a retrieved guideline.

---

## References

1. [R1] American Diabetes Association Professional Practice Committee. Standards of Care in Diabetes—2026 (Sections 2, 5, 6, 7, 9, 11, 13; Summary of Revisions). Diabetes Care 2026;49(Suppl 1). Section 5: PMID 41358898, DOI 10.2337/dc26-S005. Section 6: PMID 41358894, DOI 10.2337/dc26-S006. Section 11: PMID 41358881, DOI 10.2337/dc26-S011. Section 13: PMID 41358888, DOI 10.2337/dc26-S013. Summary of Revisions: PMID 41358896, DOI 10.2337/dc26-SREV.
2. [R2] Evert AB, et al. Nutrition Therapy for Adults With Diabetes or Prediabetes: A Consensus Report. Diabetes Care 2019;42:731–754. PMID 31000505. DOI 10.2337/dci19-0014 (full text read).
3. [R3] Knowler WC, et al. Reduction in the incidence of type 2 diabetes with lifestyle intervention or metformin. N Engl J Med 2002. PMID 11832527. DOI 10.1056/NEJMoa012512.
4. [R4] McEvoy JW, et al. 2024 ESC Guidelines for the management of elevated blood pressure and hypertension. Eur Heart J 2024. PMID 39210715. DOI 10.1093/eurheartj/ehae178.
5. [R4b] Key updates to the 2024 ESC hypertension guidelines and future perspectives. Medicina 2025;61:193. PMID 40005310. DOI 10.3390/medicina61020193 (full text read). Plus ESC Essential Messages 2024 HTN: https://escardio.org/static-file/Escardio/Guidelines/Products/Essential%20Messages/2024%20EM/Essential%20Messages_2024%20HTN.pdf (2024; via web search).
6. [R4c] Mancia G, et al. 2023 ESH Guidelines for the management of arterial hypertension. J Hypertens 2023. PMID 37345492. DOI 10.1097/HJH.0000000000003480.
7. [R5] KDIGO CKD Work Group. KDIGO 2024 Clinical Practice Guideline for the Evaluation and Management of Chronic Kidney Disease. Kidney Int 2024;105(4S):S117–S314. PMID 38490803. DOI 10.1016/j.kint.2023.10.018.
8. [R5b] KDIGO 2024 CKD guideline summaries: NephJC "The KDIGO 2024 CKD Guidelines: part 2" https://www.nephjc.com/news/kdigo-ckd-part2 (2024); KDIGO Key Takeaways for People Living with CKD https://kdigo.org/wp-content/uploads/2025/01/Key-Takeaways_KDIGO-2024-CKD-Guideline_People-Living-with-CKD.pdf (2025); AAFP editorial https://www.aafp.org/pubs/afp/issues/2025/0300/editorial-chronic-kidney-disease.html (2025). Via web search.
9. [R5c] Ikizler TA, et al. KDOQI Clinical Practice Guideline for Nutrition in CKD: 2020 Update. Am J Kidney Dis 2020. PMID 32829751. DOI 10.1053/j.ajkd.2020.05.006.
10. [R5d] Fiaccadori E, et al. ESPEN guideline on clinical nutrition in hospitalized patients with acute or chronic kidney disease. Clin Nutr 2021. PMID 33640205. DOI 10.1016/j.clnu.2021.01.028.
11. [R6] Sacks FM, et al. Effects on blood pressure of reduced dietary sodium and the DASH diet. N Engl J Med 2001. PMID 11136953. DOI 10.1056/NEJM200101043440101.
12. [R7] FitzGerald JD, et al. 2020 American College of Rheumatology Guideline for the Management of Gout. Arthritis Care Res 2020. PMID 32391934. DOI 10.1002/acr.24180 (full text read).
13. [R8] Richette P, et al. 2016 updated EULAR evidence-based recommendations for the management of gout. Ann Rheum Dis 2017. PMID 27457514. DOI 10.1136/annrheumdis-2016-209707.
14. [R9] Neal B, et al. Effect of Salt Substitution on Cardiovascular Events and Death (SSaSS). N Engl J Med 2021. PMID 34459569. DOI 10.1056/NEJMoa2105675.
15. [R10] EASL, EASD, EASO. EASL-EASD-EASO Clinical Practice Guidelines on the management of MASLD. J Hepatol 2024. PMID 38851997. DOI 10.1016/j.jhep.2024.04.031. Diabetologia version PMID 38869512, DOI 10.1007/s00125-024-06196-3 (full text read).
16. [R11] Vilar-Gomez E, et al. Weight loss through lifestyle modification significantly reduces features of NASH. Gastroenterology 2015. PMID 25865049. DOI 10.1053/j.gastro.2015.04.005.
17. [R12] Ezekowitz JA, et al. Reduction of dietary sodium to less than 100 mmol in heart failure (SODIUM-HF). Lancet 2022. PMID 35381194. DOI 10.1016/S0140-6736(22)00369-5.
18. [R13] Mullens W, et al. Dietary sodium and fluid intake in heart failure. A clinical consensus statement of the HFA of the ESC. Eur J Heart Fail 2024. PMID 38606657. DOI 10.1002/ejhf.3244. Also McDonagh TA, et al. 2021 ESC HF Guidelines, Eur Heart J 2021, PMID 34447992, DOI 10.1093/eurheartj/ehab368; and 2023 Focused Update, PMID 37622666, DOI 10.1093/eurheartj/ehad195.
19. [R13b] Heidenreich PA, et al. 2022 AHA/ACC/HFSA Guideline for the Management of Heart Failure. Circulation 2022. PMID 35363499. DOI 10.1161/CIR.0000000000001063.
20. [R14] Lean MEJ, et al. Primary care-led weight management for remission of type 2 diabetes (DiRECT). Lancet 2018. PMID 29221645. DOI 10.1016/S0140-6736(17)33102-1.
21. [R15] Lean MEJ, et al. Durability of a primary care-led weight-management intervention for remission of T2D: 2-year results of DiRECT. Lancet Diabetes Endocrinol 2019. PMID 30852132. DOI 10.1016/S2213-8587(19)30068-3.
22. [R16] American Diabetes Association. Hypoglycemia professional resources (2023–2025): https://professional.diabetes.org/sites/dpro/files/2025-05/hypoglycemia-hcp-5-27-25.pdf ; https://professional.diabetes.org/sites/dpro/files/2023-12/hypoglycemia_in_diabetes.pdf. Via web search. Aligned with ADA Standards 2026 Section 6 (PMID 41358894).
23. [R17] Dyson PA, et al. Diabetes UK evidence-based nutrition guidelines for the prevention and management of diabetes. Diabet Med 2018. PMID 29443421. DOI 10.1111/dme.13603.
24. [R17b] Moser O, et al. Glucose management for exercise using CGM and isCGM in type 1 diabetes: EASD/ISPAD position statement. Diabetologia 2020. PMID 33047169. DOI 10.1007/s00125-020-05263-9.
25. [R18] Riddell MC, et al. Exercise management in type 1 diabetes: a consensus statement. Lancet Diabetes Endocrinol 2017. PMID 28126459. DOI 10.1016/S2213-8587(17)30014-1.
26. [R19] Wiyono L, et al. Carbohydrate counting implementation on pediatric type 1 diabetes: systematic review and meta-analysis. Ann Pediatr Endocrinol Metab 2023. PMID 37798895. DOI 10.6065/apem.2244242.121.
27. [R20] (Red-flag cluster) See R24, R30, R40, R41.
28. [R21] Lacy BE, et al. ACG Clinical Guideline: Management of Irritable Bowel Syndrome. Am J Gastroenterol 2021. PMID 33315591. DOI 10.14309/ajg.0000000000001036.
29. [R22] Black CJ, et al. Efficacy of a low FODMAP diet in IBS: systematic review and network meta-analysis. Gut 2022. PMID 34376515. DOI 10.1136/gutjnl-2021-325214.
30. [R22b] Vasant DH, et al. British Society of Gastroenterology guidelines on the management of IBS. Gut 2021. PMID 33903147. DOI 10.1136/gutjnl-2021-324598 (abstract plus quoted recommendations via web search).
31. [R23] (Same as R22, network analysis.)
32. [R23b] Cuffe MS, et al. Efficacy of dietary interventions in IBS: systematic review and network meta-analysis. Lancet Gastroenterol Hepatol 2025. PMID 40258374. DOI 10.1016/S2468-1253(25)00054-8.
33. [R24] Katz PO, et al. ACG Clinical Guideline for the Diagnosis and Management of GERD. Am J Gastroenterol 2022. PMID 34807007. DOI 10.14309/ajg.0000000000001538 (full text read).
34. [R25] Al-Toma A, et al. ESsCD guideline for coeliac disease and other gluten-related disorders. United European Gastroenterol J 2019. PMID 31210940. DOI 10.1177/2050640619844125.
35. [R25b] Al-Toma A, et al. ESsCD 2025 Updated Guidelines on Coeliac Disease in Adults. Part 1: Diagnostic Approach. United European Gastroenterol J 2025. PMID 40999951. DOI 10.1002/ueg2.70119.
36. [R26] European Commission. Commission Implementing Regulation (EU) No 828/2014 on gluten-free / very low gluten information. https://eur-lex.europa.eu/eli/reg_impl/2014/828/oj (2014).
37. [R27] Teede HJ, et al. Recommendations from the 2023 International Evidence-based Guideline for the Assessment and Management of PCOS. J Clin Endocrinol Metab 2023. PMID 37580314. DOI 10.1210/clinem/dgad463 (full text read).
38. [R27b] Gautam R, et al. The role of lifestyle interventions in PCOS management: a systematic review. Nutrients 2025. PMID 39861440. DOI 10.3390/nu17020310.
39. [R28] Bischoff SC, et al. ESPEN guideline on Clinical Nutrition in inflammatory bowel disease. Clin Nutr 2023. PMID 36739756. DOI 10.1016/j.clnu.2022.12.004.
40. [R29] Kanis JA, et al. European guidance for the diagnosis and management of osteoporosis in postmenopausal women. Osteoporos Int 2019. PMID 30324412. DOI 10.1007/s00198-018-4704-5.
41. [R29b] Rizzoli R, et al. Role of dietary protein and vitamin D in maintaining musculoskeletal health in postmenopausal women: ESCEO consensus. Maturitas 2014. PMID 25082206. DOI 10.1016/j.maturitas.2014.07.005.
42. [R29c] Tai V, et al. Calcium intake and bone mineral density: systematic review and meta-analysis. BMJ 2015. PMID 26420598. DOI 10.1136/bmj.h4183.
43. [R30] Snook J, et al. British Society of Gastroenterology guidelines for the management of iron deficiency anaemia in adults. Gut 2021. PMID 34497146. DOI 10.1136/gutjnl-2021-325210 (full text read).
44. [R31] Wiesner A, et al. Levothyroxine interactions with food and dietary supplements: a systematic review. Pharmaceuticals 2021. PMID 33801406. DOI 10.3390/ph14030206.
45. [R32] Skelin M, et al. Factors affecting gastrointestinal absorption of levothyroxine: a review. Clin Ther 2017. PMID 28153426. DOI 10.1016/j.clinthera.2017.01.005.
46. [R32b] Jonklaas J, et al. Guidelines for the treatment of hypothyroidism (American Thyroid Association). Thyroid 2014. PMID 25266247. DOI 10.1089/thy.2014.0028.
47. [R33] Huwiler VV, et al. Selenium supplementation in patients with Hashimoto thyroiditis: systematic review and meta-analysis of RCTs. Thyroid 2024. PMID 38243784. DOI 10.1089/thy.2023.0556.
48. [R34] Wang H, et al. Oral vitamin B12 versus intramuscular vitamin B12 for vitamin B12 deficiency. Cochrane Database Syst Rev 2018. PMID 29543316. DOI 10.1002/14651858.CD004655.pub3.
49. [R35] Palmer BF, et al. Hyperkalemia treatment standard. Nephrol Dial Transplant 2024. PMID 38425037. DOI 10.1093/ndt/gfae056.
50. [R36] Stoffel NU, et al. Iron absorption from oral iron supplements given on consecutive versus alternate days. Lancet Haematol 2017. PMID 29032957. DOI 10.1016/S2352-3026(17)30182-5.
51. [R37] van der Schoot A, et al. The effect of fiber supplementation on chronic constipation in adults: updated systematic review and meta-analysis. Am J Clin Nutr 2022. PMID 35816465. DOI 10.1093/ajcn/nqac184.
52. [R38] Shaukat A, et al. Systematic review: effective management strategies for lactose intolerance. Ann Intern Med 2010. PMID 20404262. DOI 10.7326/0003-4819-152-12-201006150-00241.
53. [R39] Garrison SR, et al. Magnesium for skeletal muscle cramps. Cochrane Database Syst Rev 2020. PMID 32956536. DOI 10.1002/14651858.CD009402.pub3.
54. [R40] Nicholson BD, et al. The association between unexpected weight loss and cancer diagnosis in primary care: matched cohort of 65,000 presentations. Br J Cancer 2020. PMID 32291391. DOI 10.1038/s41416-020-0829-3.
55. [R41] NICE. Suspected cancer: recognition and referral (NG12), updated 2025. https://www.nice.org.uk/guidance/ng12 (via web search).
56. [R42] Visseren FLJ, et al. 2021 ESC Guidelines on cardiovascular disease prevention in clinical practice. Eur Heart J 2021. PMID 34458905. DOI 10.1093/eurheartj/ehab484. Diet values via ESC web pages: https://escardio.org/Education/ESC-Prevention-of-CVD-Programme/Treatment-goals/Risk-factor-control/nutrition (2021).
57. [R43] Mach F, et al. 2019 ESC/EAS Guidelines for the management of dyslipidaemias. Eur Heart J 2020. PMID 31504418. DOI 10.1093/eurheartj/ehz455.
58. [R43b] Mach F, et al. 2025 Focused Update of the 2019 ESC/EAS Guidelines for the management of dyslipidaemias. Eur Heart J 2025. PMID 40878289. DOI 10.1093/eurheartj/ehaf190.
59. [R44] Earle M, et al. Euglycemic DKA in concurrent very low-carbohydrate diet and SGLT2 inhibitor use: a case report. Clin Pract Cases Emerg Med 2020. PMID 32426668. DOI 10.5811/cpcem.2020.2.45904.
60. [R45] World Cancer Research Fund. Cancer survivors / "After a cancer diagnosis, follow our Recommendations, if you can". https://www.wcrf.org/research-policy/evidence-for-our-recommendations/after-a-cancer-diagnosis-follow-recommendations/ (accessed 2026, via web search).
61. [R45b] Clinton SK, et al. The WCRF/AICR Third Expert Report on Diet, Nutrition, Physical Activity, and Cancer: impact and future directions. J Nutr 2020. PMID 31758189. DOI 10.1093/jn/nxz268.
62. [R45c] Chan DSM, et al. Post-diagnosis dietary factors, supplement use and colorectal cancer prognosis: CUP Global systematic review and meta-analysis. Int J Cancer 2024. PMID 38692645. DOI 10.1002/ijc.34906.
63. [R46] Srivastava S, et al. Crossover study of timing of levothyroxine (morning vs evening). J Assoc Physicians India 2018. PMID 31321928. Also Navid H, et al. Pediatr Endocrinol Diabetes Metab 2021. PMID 34008397. DOI 10.5114/pedm.2021.105635.
64. [R47] Anderberg I, et al. Tracking every bite and step: diet and fitness app use, disordered eating, body image concern and compulsive exercise. Psychol Sport Exerc 2025. PMID 40409576. DOI 10.1016/j.psychsport.2025.102890. Also Berry et al. Int J Eat Disord 2024. PMID 38469879. DOI 10.1002/eat.24192.
65. [R48] Morgan JF, et al. The SCOFF questionnaire: assessment of a new screening tool for eating disorders. BMJ 1999. PMID 10582927 (via web search; PubMed page https://pubmed.ncbi.nlm.nih.gov/10582927/). Primary care validation: BMJ 2002 (PMC128378).
66. [R49] Hindiyeh NA, et al. The role of diet and nutrition in migraine triggers and treatment: a systematic literature review. Headache 2020. PMID 32449944. DOI 10.1111/head.13836.
67. [R50] Sazali S, et al. Coenzyme Q10 supplementation for prophylaxis in adult patients with migraine: a meta-analysis. BMJ Open 2021. PMID 33402403. DOI 10.1136/bmjopen-2020-039358.
68. [R51] Santos AF, et al. EAACI guidelines on the management of IgE-mediated food allergy. Allergy 2025. PMID 39473345. DOI 10.1111/all.16345. And Santos AF, et al. EAACI guidelines on the diagnosis of IgE-mediated food allergy. Allergy 2023. PMID 37815205. DOI 10.1111/all.15902.
69. [R52] European Parliament and Council. Regulation (EU) No 1169/2011, Annex II (substances or products causing allergies or intolerances). https://www.legislation.gov.uk/eur/2011/1169/annex/II and FSAI list https://www.fsai.ie/enforcement-and-legislation/legislation/food-legislation/food-information-fic-(labelling)/list-of-14-allergens (2011/2014).
70. [R53] (Allergy cluster) See R51, R52.

Reference count: about 60 distinct retrieved sources (PubMed-indexed articles and official guideline or regulatory URLs).

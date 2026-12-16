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
2. **Sodium is the most reusable condition rule.** ESC 2024 (hypertension) and KDIGO 2024 (CKD) both set **<2 g sodium/day (about 5 g salt)** [R4][R5][R10]. ADA uses <2,300 mg/day [R2]. Heart failure is the exception. SODIUM-HF (n=806) found that a <1,500 mg/day target did not reduce clinical events [R12]. ESC and the HFA now advise only **≤5 g salt/day** in HF, with fluid limits of 1.5–2 L/day for selected patients only [R13]. (Note: SODIUM-HF's low-sodium arm actually reached a median of about 1,658 mg/day, not <1,500, so the trial tested "moderately lower" rather than "very low" sodium [R12].)
3. **Weight loss is the main lever in metabolic conditions, and dose-response targets exist.** In prediabetes, the DPP lifestyle arm (goal ≥7% weight loss and 150 min/week activity) cut diabetes incidence by 58% [R3]. In type 2 diabetes, DiRECT gave 46% remission at 1 year and 36% at 2 years, and remission tracked weight lost (86% remission with ≥15 kg) [R14][R15]. In MASLD, guidelines target ≥5% weight loss for liver fat, 7–10% for inflammation and ≥10% for fibrosis [R10].
4. **There is no single "diabetes diet" or "PCOS diet".** ADA consensus says there is "no ideal mix" of macronutrients [R2]. The 2023 PCOS guideline found "no evidence to support any 1 type of diet composition over another" [R27]. Nouri should personalise eating patterns (Mediterranean, DASH, lower-carb, plant-based) to preference, not push one diet.
5. **Some diet–drug combinations are dangerous and need hard-coded safety rules.** Examples: SGLT2 inhibitors with ketogenic or very low-carb diets (euglycaemic ketoacidosis) [R44]. Insulin or sulfonylureas with alcohol or exercise (delayed hypoglycaemia) [R2][R18]. Potassium-enriched salt in moderate-to-advanced CKD [R5]. Levothyroxine taken with coffee, soy, calcium or iron [R31][R32].
6. **Diet helps many gut symptoms, but only after red flags are excluded.** Low-FODMAP has the strongest evidence for IBS [R21][R22][R23b]. Soluble fibre (psyllium) above 10 g/day helps constipation [R37]. Most people with lactose malabsorption tolerate 12–15 g lactose, about one cup of milk [R38]. Each of these needs a "check red flags first" gate.
7. **Red flags must override any nutrition advice.** Examples: unintentional weight loss, dysphagia, GI bleeding, persistent vomiting, iron-deficiency anaemia without a clear cause in men or post-menopausal women, chest pain, and signs of hypo- or hyperglycaemia. These are triggers for "see a doctor", and some are urgent [R20][R30][R40][R41].
8. **Tracking can harm a minority.** In a cross-sectional survey of 386 Australian women aged 17–35, diet-app users had more disordered-eating symptoms [R47]. This design cannot show cause. A small 8-week longitudinal study (n=68 college women using MyFitnessPal) found tracking was linked to weight/shape concern as a trait, but did not increase concerns over time [R47]. The evidence is mixed, so Nouri should act on caution, not certainty. The PCOS guideline says eating disorders "should be considered in PCOS, regardless of weight" [R27]. Nouri needs a screening gate (for example SCOFF; pooled sensitivity 0.86, specificity 0.83 [R48b]) and softer modes. It must never offer calorie targets when an eating disorder is suspected.
9. **Several supplements people expect to help do not.** Magnesium does not prevent nocturnal leg cramps in older adults (Cochrane) [R39]. Vitamin C does not lower urate meaningfully in gout [R7]. WCRF advises survivors against supplements unless a professional recommends them [R45]. Selenium lowers thyroid antibodies in Hashimoto's, but its effect on TSH is small [R33].

---

## Recommendations

Format: Recommendation | Value / range | Applies to | Grade + reason | Sources

### A. Diabetes and prediabetes

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| A1 | Intensive lifestyle programme for prediabetes: weight loss plus activity | ≥7% body weight loss; ≥150 min/week activity (DPP goals). This cut incidence by 58% vs placebo (metformin: 31%) over 2.8 years | Adults with prediabetes (DPP: n=3,234, mean BMI 34, age 51, 68% women, US) | **A**: large RCT; long-term follow-ups of Da Qing (43% reduction at 20 years), Finnish DPS (43% at 7 years) and DPPOS (27% at 15 years) as summarised in the ADA consensus | [R3][R2] |
| A2 | No single ideal macronutrient split; individualise the eating pattern | Average intake in people with diabetes is about 45% carbohydrate, 36–40% fat and 16–18% protein. This is descriptive, not a target | Adults with T1D, T2D or prediabetes | **A**: ADA consensus based on a systematic review | [R2][R1] |
| A3 | Low or very low-carbohydrate eating is a valid option in T2D when glucose targets are not met or the goal is fewer drugs | Low-carb = 26–45% of energy from carbohydrate; very low-carb = <26% of energy, often a goal of 20–50 g non-fibre carbohydrate per day | Adults with T2D. **Not** with SGLT2 inhibitors unless the clinician agrees (see F4) | **B**: a meta-analysis cited by ADA found the A1C benefit of very low-carb at 3 and 6 months but **not** at 12 and 24 months | [R2] |
| A4 | Fibre at least at population level, from whole foods first | ≥14 g fibre per 1,000 kcal (US DGA level used by ADA) | Diabetes and prediabetes | **B**: cohort data on mortality; modest A1C effect in RCTs | [R2] |
| A5 | Sodium | <2,300 mg/day (ADA). ESC/KDIGO <2 g/day applies if hypertension or CKD | Diabetes | **B**: BP benefit; ADA warns against going much lower | [R2][R4][R5] |
| A6 | Alcohol in moderation, with education on delayed hypoglycaemia | ≤1 drink/day for women, ≤2 for men (ADA consensus). Glucose check after drinking if on insulin or secretagogue | Adults with diabetes who drink | **C**: expert consensus, mechanistic | [R2] |
| A7 | Weight loss for T2D remission where suitable | Total diet replacement 825–853 kcal/day for 12–20 weeks, then food reintroduction and maintenance support. Remission 46% at 12 months, 36% at 24 months | Age 20–65, T2D <6 years, BMI 27–45, not on insulin, **clinician-supervised (drugs withdrawn)** | **B**: one cluster RCT (n=298 ITT); UK-only population; remission tracked weight loss (86% with ≥15 kg at 12 months) | [R14][R15] |
| A8 | Greater weight loss gives greater benefit; no threshold | T2D: 5% is the minimum for clinical benefit; ≥15% gives better outcomes "when feasible and safe". Prediabetes: 7–10% | T2D or prediabetes with overweight | **A/B**: ADA consensus based on trial data | [R2] |
| A9 | Hypoglycaemia treatment, "15–15 rule" | Level 1: <70 mg/dL (3.9 mmol/L) and ≥54 mg/dL. Level 2: <54 mg/dL (3.0 mmol/L), "clinically important"; still treated with oral glucose if conscious. Level 3 (severe): no glucose threshold; altered mental or physical status needing another person's help. Treat with about 15 g glucose (5–10 g if using an automated insulin delivery system) and recheck after 15 min. Repeat every 15 min until above 70 mg/dL (3.9 mmol/L). If insulin is still active or exercise caused the low, have a further ~20 g carbohydrate as a snack or meal. If consciousness is reduced: no food or drink; glucagon given by another person | Anyone on insulin or a sulfonylurea | **A** for level definitions (ADA/EASD T1D consensus 2026 and ISPAD 2022, full texts); **B** for the ~15 g dose (ADA/EASD T1D consensus 2026, full text verified 2026-12-15; expert consensus). ADA Standards 2027 Section 6 full text not opened | [R16][R17][ISPAD-hypo 2022, PMID 36537534][ADA/EASD T1D 2026, PMID 42747450] |
| A10 | Carbohydrate counting for insulin dosing (T1D) | Meta-analysis of 9 paediatric studies: A1C −0.55% (95% CI −0.81 to −0.28), high heterogeneity | T1D on flexible insulin. **Ratios set by the clinician** | **B**: heterogeneous; adult data from other sources not retrieved | [R19] |
| A11 | Exercise in T1D: plan carbohydrate and insulin adjustment around exercise, use CGM where available | Education only (clinician sets personal numbers): pre-exercise target 7–10 mmol/L; do not start <3.0 mmol/L; >15 mmol/L check ketones, no exercise if ketones ≥1.5 mmol/L; carbohydrate 0.3–0.5 g/kg/h (basal insulin only) to 0.5–1.0 g/kg/h (high bolus insulin); avoid alcohol around exercise | T1D | **C**: consensus (ISPAD 2022 tables evidence level D; small adult studies) | [R18][R17b][ISPAD-exercise 2022, PMID 36537529] |

### B. Cardiovascular

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| B1 | Reduce sodium | <2 g sodium/day (about 5 g salt) | Adults with elevated BP or hypertension | **A**: ESC 2024; DASH-Sodium RCT | [R4][R4b][R6] |
| B2 | DASH-type diet combined with low sodium | DASH + low sodium lowered systolic BP by 11.5 mmHg in people with hypertension and 7.1 mmHg without, vs a high-sodium control diet | Adults with or without hypertension | **A**: landmark RCT | [R6] |
| B3 | Increase potassium, mainly from fruit and vegetables, or use potassium-enriched salt (75% NaCl / 25% KCl) | Food first. SSaSS (n=20,995, 4.74 years): stroke rate ratio 0.86, MACE 0.87, death 0.88; serious hyperkalaemia events not higher (rate ratio 1.04, 0.80–1.37) | Hypertension **without moderate-to-advanced CKD**. SSaSS population: mean age 65, 73% prior stroke, high BP, rural China (high baseline salt) | **B**: one very large open-label cluster RCT in one country. ESC 2024 recommends more dietary potassium [R4b]; the ESC class for salt substitutes was not verified. CKD exclusion is critical | [R4b][R5b][R9] |
| B4 | Limit alcohol | ESC 2021 prevention: ≤100 g alcohol/week [R42]. ESC 2024 HTN: "refined", stricter alcohol limits; the exact number was not verified (the review read says only "stricter limits") [R4b] | Adults | **B** | [R4b][R42] |
| B5 | Aerobic plus resistance or isometric exercise | 150 min/week aerobic: about −7.2 mmHg systolic and −5.6 mmHg diastolic (meta-analysis of RCTs cited in the ESC 2024 review) | Hypertension | **A** | [R4b] |
| B6 | Avoid sugar-sweetened drinks | Qualitative | Hypertension | **B** | [R4b] |
| B7 | CV prevention diet (relevant to dyslipidaemia) | Saturated fat <10% of energy; salt <5 g/day; fish 1–2×/week; red meat ≤350–500 g/week; limit processed meat | Adults, CV prevention | **A/B**: ESC 2021 prevention (values from ESC web summaries; full text not opened) | [R42] |
| B8 | Dyslipidaemia: lifestyle per ESC/EAS 2019 and 2025 focused update | Specific food targets not opened in this session (see Unverified) | Adults with dyslipidaemia | **A** for diet pattern (guideline) | [R43][R43b] |
| B9 | Heart failure: avoid high salt, do not push very low sodium | Salt ≤5 g/day. Fluid 1.5–2 L/day only in selected or advanced patients. SODIUM-HF (n=806, open-label, 12 months): <1,500 mg/day target (achieved median about 1,658 mg/day) gave HR 0.89 (0.63–1.26) for the primary outcome, not significant; all-cause death HR 1.38 (0.73–2.60), not significant | Chronic HF, NYHA II–III, on guideline therapy | **B** for "no proven benefit from strict sodium restriction": one moderate-sized open-label RCT plus ESC/HFA consensus; the trial cannot exclude modest benefit or harm | [R12][R13][R13b] |

### C. Kidney, liver, gout

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| C1 | Protein in CKD | 0.8 g/kg/day in CKD G3–G5 (KDIGO 2C). Avoid >1.3 g/kg/day if at risk of progression (practice point). Very low-protein diet 0.3–0.4 g/kg/day plus essential amino acids or ketoacid analogues (up to 0.6 g/kg/day) only under close specialist supervision, never in metabolically unstable people (PP 3.3.1.2–3.3.1.3). Older adults with frailty or sarcopenia: KDIGO says consider higher protein and calorie targets (PP 3.3.1.5; no number). Diabetes + CKD (not on dialysis, any stage): 0.8 g/kg/day (KDIGO 2022 Rec 3.1.1, 2C) | Adults with CKD G3–G5, not on dialysis | **B/C**: KDIGO Rec 3.3.1.1 grade 2C; the >1.3 g/kg ceiling and VLPD are practice points (C). Wording confirmed against the primary PDFs: KDIGO 2024, Kidney Int 2024;105(4S):S157, and KDIGO 2022 diabetes-CKD, Kidney Int 2022;102(5S):S24 (verification/p-kidney-who.md) | [R5][R5b] |
| C2 | Sodium in CKD | <2 g/day (<90 mmol/day; <5 g salt). Not for sodium-wasting nephropathy (KDIGO PP 3.3.2.1); KDIGO says the target "may not apply" with salt-wasting disease, malnutrition or extremely hot climatic conditions | CKD (no sodium target if the user reports salt-wasting kidney disease; clinician decides) | **B/C**: KDIGO 2024 Rec 3.3.2.1, 2C (primary PDF pp. S157, S211, verification/p-kidney-who.md) | [R5][R5b] |
| C3 | Potassium in CKD: no blanket restriction. Review diet only if hyperkalaemia. Favour plant foods; limit non-plant and additive potassium | Clinician-set if K+ is high | CKD | **C**: evidence for food restriction is lacking; paradigm is shifting | [R5b][R35] |
| C4 | Protein in diabetic kidney disease: do not go below 0.8 g/kg/day | 0.8 g/kg/day | Diabetes with non-dialysis CKD | **B** | [R2] |
| C5 | MASLD weight loss | ≥5% to reduce liver fat; 7–10% for inflammation; ≥10% for fibrosis (sustained). Single-centre prospective cohort (Cuba, n=293 with biopsy-proven NASH): all who lost ≥10% had lower NAS, 90% had NASH resolution and 45% fibrosis regression; but only a minority reached ≥10% | Adults with MASLD and overweight | **A** for the targets: EASL-EASD-EASO 2024, LoE 2, strong recommendation, strong consensus. Cohort numbers alone would be **C** | [R10][R11] |
| C6 | MASLD diet quality | Mediterranean-like pattern, limit ultra-processed food, avoid sugar-sweetened drinks | Adults with MASLD | **A/B**: LoE 2, strong | [R10] |
| C7 | MASLD and alcohol | Discourage alcohol. Stop "completely and permanently" in advanced fibrosis or cirrhosis | MASLD / SLD | **B/C**: LoE 3, strong recommendation | [R10] |
| C7b | MASH cirrhosis with sarcopenia or decompensation: adapt diet to disease severity; high-protein diet plus a late-evening snack | Clinician/dietitian-set | Adults with MASH cirrhosis, sarcopenia or sarcopenic obesity | **B**: EASL-EASD-EASO LoE 2, strong recommendation | [R10] |
| C8 | MASLD and coffee | Associated with less liver damage in observational studies. Nouri may mention it but not prescribe | MASLD | **C**: LoE 4 | [R10] |
| C9 | Gout lifestyle (all conditional) | Limit alcohol (low certainty), purines (low), high-fructose corn syrup (very low). Weight loss if overweight (very low). **Against** vitamin C supplements | Adults with gout | **C**: ACR 2020, low or very low certainty. Diet is an adjunct to urate-lowering therapy | [R7] |
| C10 | Gout urate target is clinician territory | Serum urate <6 mg/dL (360 µmol/L) (ACR strong; EULAR). <5 mg/dL (300 µmol/L) in severe gout is EULAR only | Adults with gout on ULT | **A**: ACR 2020 strong recommendation; EULAR 2016 | [R7][R8] |

### D. Gut

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| D1 | GERD: weight loss if overweight | — | Adults with GERD and BMI ≥25 | **A/B**: ACG strong, moderate evidence | [R24] |
| D2 | GERD: no meals within 2–3 h of bedtime; raise head of bed for night symptoms; avoid tobacco; avoid personal trigger foods | 2–3 h | Adults with GERD | **C**: ACG conditional, low evidence | [R24] |
| D3 | IBS first-line: general diet advice plus soluble fibre (ispaghula/psyllium) started low | 3–4 g/day, increased slowly. Avoid wheat bran (numbers from web-quoted BSG text; not re-verified in the fact-check, the BSG abstract has no numbers) | Adults with IBS | **B**: BSG strong, moderate (as quoted) | [R22b] |
| D4 | IBS: low-FODMAP diet, time-limited, ideally dietitian-led, then reintroduce | 2022 NMA (13 RCTs, 944 patients): RR of global symptoms not improving 0.67 (0.48–0.91) vs habitual diet. 2025 NMA (28 RCTs; low-FODMAP in 24): RR 0.51 (0.37–0.70). A starch- and sucrose-reduced diet ranked higher (RR 0.41) on only 2 trials. Direct comparisons rated moderate confidence; most network comparisons low or very low | Adults with IBS, coeliac disease excluded | **A/B**: ACG recommends; consistent NMAs, but moderate-to-low confidence and blinding is hard in diet trials | [R21][R22][R23b] |
| D5 | IBS: gluten-free diet not recommended | — | IBS without coeliac disease | **C**: BSG weak | [R22b] |
| D6 | Coeliac disease: lifelong strict gluten-free diet; test **before** removing gluten | EU "gluten-free" = ≤20 mg/kg gluten; "very low gluten" = ≤100 mg/kg. ESsCD 2025: a no-biopsy diagnosis is now conditionally possible in selected adults with IgA anti-TG2 ≥10× upper limit, but testing must still be done while eating gluten | Diagnosed coeliac disease | **A**: ESsCD 2019/2025; EU law (regulation thresholds not re-opened in the fact-check) | [R25][R25b][R26] |
| D7 | IBD: no single diet is recommended for remission. Treat iron deficiency; screen for malnutrition | — | IBD | **B/C**: ESPEN 2023 (abstract only) | [R28] |
| D8 | Lactose intolerance: most people tolerate a moderate dose; no need for total avoidance | 12–15 g lactose (about 1 cup of milk) | Adults with lactose malabsorption (most trials studied malabsorption, not symptomatic intolerance) | **B**: systematic review of RCTs, moderate-quality evidence; no pooling possible | [R38] |
| D9 | Chronic constipation: fibre supplement, preferably psyllium | >10 g/day for ≥4 weeks. Responders 66% vs 41% (RR 1.48). Flatulence increases | Adults with chronic constipation | **A/B**: meta-analysis of 16 RCTs, heterogeneous | [R37] |

### E. Blood, thyroid, bone, hormones, cancer, migraine, allergy

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| E1 | Iron-deficiency anaemia: diet alone is not treatment. The cause must be investigated (about a third of men and post-menopausal women with IDA have an underlying abnormality, most often GI). Initial work-up includes coeliac screening | BSG: start with **one tablet per day** of ferrous sulphate, fumarate or gluconate; if not tolerated, one tablet every other day (medium evidence, strong). Take fasting or between meals: food can cut absorption by up to 75%; tea's effect fades within about 60 min. Alternate-day dosing raised fractional absorption (21.8% vs 16.3%) | Adults with confirmed IDA, **after medical review**. Stoffel data: non-anaemic iron-depleted women aged 18–40 (n=40) | **A** (BSG guideline); **B/C** for alternate-day dosing (small absorption studies, not anaemic patients) | [R30][R36] |
| E2 | B12 deficiency: oral treatment is an option | Two trials of 1,000 µg/day oral: serum B12 similar to IM. One trial of 2,000 µg/day: serum B12 higher than IM (+680 pg/mL). Low-quality evidence; 3 RCTs, n=153; no trial measured symptoms | Adults with confirmed deficiency; route decided by clinician (not for severe neurological cases; see Unverified) | **B/C**: Cochrane, 3 small RCTs | [R34] |
| E3 | Levothyroxine: separate from food, coffee, soy, calcium and iron | Take on an empty stomach, or at bedtime, consistently. The review concluded morning and bedtime are equally effective; one small crossover RCT (n=60) found bedtime slightly better for TSH; a paediatric study (n=84) found them equal. Evidence for coffee, soy, fibre, calcium and iron interactions is "limited", but all reduced absorption | Adults on levothyroxine | **B/C**: systematic review of 63 mostly small studies; small RCTs | [R31][R32][R46] |
| E4 | Selenium in Hashimoto's: not routine | TPOAb SMD −0.96 (I² 90%); TSH SMD −0.21 (7 cohorts, n=869, not on hormone therapy). Adverse events similar to placebo. Authors rate overall certainty moderate and call it "effective and safe" for these markers. No proven benefit on symptoms or disease course | Hashimoto's | **B/C**: meta-analysis of RCTs; surrogate outcomes only | [R33] |
| E5 | Osteoporosis / post-menopausal bone health | Protein 1.0–1.2 g/kg/day with 20–25 g per main meal; vitamin D 800 IU/day (25OHD >50 nmol/L); calcium 1,000 mg/day; exercise 3–5×/week | Post-menopausal women (ESCEO: women aged >50) | **B/C**: ESCEO consensus; calcium RCTs in adults >50 show only a +0.6–1.8% BMD gain, not progressive, "unlikely" to cut fractures meaningfully | [R29][R29b][R29c] |
| E6 | PCOS: healthy lifestyle for all; no specific diet type is superior; if weight loss is the goal, use a tailored energy deficit; watch for weight stigma and disordered eating | Guideline wording: "a tailored energy deficit could be prescribed", with no number. (A "30% or 500–750 kcal/day" figure is in secondary summaries only; see Unverified) | Women with PCOS | **B** for lifestyle (guideline, mostly low-quality evidence); **C** for diet type: "no evidence to support any 1 type of diet composition" (very low certainty) | [R27] |
| E7 | Cancer survivors: follow WCRF cancer-prevention recommendations "if you can", with professional input; no supplements unless advised | — | Adults after cancer diagnosis (not during active treatment without oncology input) | **C**: WCRF; CUP Global evidence "limited" | [R45][R45b][R45c] |
| E8 | Migraine: identify personal triggers (alcohol and caffeine are most commonly reported); no diet is proven | — | Adults with migraine | **C**: systematic review of mostly low-quality studies | [R49] |
| E9 | Migraine: CoQ10 may reduce frequency and duration, but not severity | Meta-analysis of 6 RCTs (n=371): frequency MD −1.52 attacks (−2.40 to −0.65); duration MD −0.19; severity not reduced | Adults with migraine; discuss with doctor | **B/C**: small trials | [R50] |
| E10 | Food allergy (IgE-mediated): strict avoidance of confirmed allergens, dietitian support, written plan and adrenaline auto-injector prescribed by a doctor | EU labels must show 14 allergen groups (Reg. 1169/2011 Annex II) | Diagnosed food allergy | **A**: EAACI 2023/2025 | [R51][R52][R53] |

### F. Symptoms and cross-cutting safety

| # | Recommendation | Value | Applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| F1 | Night-time leg cramps: do not recommend magnesium | No effect: −0.18 cramps/week (−0.84 to 0.49; moderate certainty); ≥25% reduction RR 1.04 (high certainty). Pregnancy cramps: evidence conflicting | Older adults (mean age 62–69) with idiopathic cramps; **not** pregnancy | **A**: Cochrane, moderate–high certainty | [R39] |
| F2 | Bloating in IBS: low-FODMAP is the only diet superior to habitual diet for bloating | RR 0.55 (0.37–0.80), 23 trials. "Only" applies among diets tested in more than one trial | IBS | **B**: NMA, mostly low-confidence comparisons | [R23b] |
| F3 | Screen for disordered eating before offering calorie or weight targets | SCOFF ≥2 "yes" answers = positive screen. Meta-analysis of 25 studies: pooled sensitivity 0.86 (0.78–0.91), specificity 0.83 (0.77–0.88). Works best in young women for anorexia/bulimia; lower sensitivity in men, binge-eating disorder and community samples. (Original-study and primary-care sensitivity figures: see Unverified) | All users, especially young women, PCOS, T1D | **B/C**: screening accuracy only; no trial shows app screening improves outcomes | [R48][R48b][R47][R27] |
| F4 | SGLT2 inhibitor plus ketogenic/very low-carb diet = euglycaemic DKA risk. ADA also lists prolonged fasting, dehydration, excess alcohol and large insulin reductions as risk factors; up to one-third of SGLT2i DKA cases have glucose <200 mg/dL | Block very low-carb plans (ADA Standards S9, by snippet: "should be avoided"). Warn on prolonged fasting days and heavy alcohol; consensus advice is that the doctor may pause the SGLT2 inhibitor during prolonged fasting or carbohydrate restriction | People on gliflozins | **B**: risk factors and the "about a third euglycaemic" figure verified in full text (ADA/EASD/JBDS/AACE/DTS hyperglycaemic-crises consensus 2024, PMID 38907161; ADA/EASD T1D 2026, PMID 42747450; ADA/EASD T2D 2026, PMID 42825923); ADA Standards 2027 S9 wording still snippet-only; underlying evidence is case series, pharmacovigilance and mechanism | [R44][R44b][ADA 2027 S9, DOI 10.2337/dc27-S009][Crises 2024][ADA/EASD T2D 2026] |
| F5 | GLP-1 receptor agonist users: protect protein intake and muscle (resistance training), manage GI side effects, prevent nutrient deficits, screen for disordered eating at baseline | Qualitative; weight loss with GLP-1s 5–18% in trials | Adults with obesity on GLP-1 RAs (US expert advisory) | **C**: expert advisory, not a graded guideline | [R55] |
| F6 | Metformin users: periodic B12 check via the doctor | Metformin linked to B12 deficiency RR 2.09 (1.49–2.93), dose- and duration-dependent; authors suggest annual B12 testing | Adults with diabetes on metformin | **B/C**: meta-analysis of 31 mostly observational studies; no link to anaemia or neuropathy shown | [R54] |

---

## What changes the advice (modifiers)

- **CKD stage (eGFR category G1–G5, albuminuria A1–A3).** This changes protein (0.8 g/kg in G3–G5; ceiling 1.3 g/kg), the potassium approach, and whether potassium-enriched salt is safe [R5][R5b]. Dialysis changes protein needs entirely (higher; KDOQI 2020 [R5c]), so Nouri must not apply non-dialysis rules.
- **Medications.**
  - Insulin or sulfonylureas: hypoglycaemia rules, plus alcohol and exercise warnings [R2][R16].
  - SGLT2 inhibitors: no ketogenic diet without the clinician [R44].
  - Metformin: B12 watch (deficiency risk about doubled, RR 2.09; suggest periodic testing via the doctor) [R54].
  - GLP-1 receptor agonists: protein, muscle, GI side effects and disordered-eating screen [R55].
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
3. **Potassium in CKD.** Old practice was restriction. Newer views say evidence for dietary restriction is lacking. KDIGO 2024 practice points advise "healthy and diverse diets with a higher consumption of plant-based foods compared to animal-based foods and a lower consumption of ultraprocessed foods", and, only for CKD G3–G5 with a history of hyperkalaemia, to "limit the intake of foods rich in bioavailable potassium (e.g., processed foods)" (PP 3.11.5.2). These are ungraded practice points without high-quality data [R5][R5b][R35]. **Nouri:** no blanket potassium limits; show clinician-set limits only.
4. **Protein in CKD.** KDIGO suggests 0.8 g/kg (weak, 2C) [R5b]. ADA says going below 0.8 g/kg in diabetic kidney disease gives no benefit and risks malnutrition [R2]. Muscle-gain and sport goals (1.6+ g/kg; see area 02/03) conflict. CKD must override.
5. **Best IBS diet.** Low-FODMAP has the most evidence [R21][R22]. The 2025 NMA ranked a starch- and sucrose-reduced diet first for global symptoms, but on only 2 trials [R23b]. BSG puts low-FODMAP second-line, after traditional advice and soluble fibre [R22b]. ACG simply "recommends a limited trial" [R21]. This is a UK vs US difference in sequencing.
6. **Selenium in Hashimoto's.** The 2024 meta-analysis rates certainty moderate and calls selenium "effective and safe" for lowering TPOAb and (in untreated patients) TSH. But these are surrogate markers, antibody results are very heterogeneous, and no symptom or disease-course benefit is shown [R33]. Many patient sites promote it. **Nouri:** neutral and informational; mention selenium toxicity risk at high doses (UL not retrieved here; see area on supplements).
7. **Alcohol.** ADA's 2019 consensus allows ≤1/≤2 drinks and cites lower T2D incidence with moderate drinking [R2]. EASL-EASD-EASO 2024 says emerging evidence "does not support a protective effect" in people with cardiometabolic risk [R10]. ESC prevention caps at 100 g/week [R42]. **Nouri:** never recommend starting alcohol for health.
8. **Levothyroxine timing.** The classic advice is fasting morning dosing. A systematic review found bedtime equally effective [R31]. One small adult crossover trial found bedtime slightly better for TSH; a paediatric trial found no difference [R46]. **Nouri:** consistency matters more than clock time; let the user pick, with the doctor's agreement.
9. **Very low-carb diets in T2D.** ADA accepts them as viable [R2]. The risks are SGLT2 inhibitors (euglycaemic DKA) [R44] and hypoglycaemia on insulin or sulfonylureas unless doses are adjusted. Long-term adherence data are weaker.
10. **Calcium supplements.** BMD gains are small (0.7–1.8%) and do not grow over time [R29c]. ESCEO still advises 1,000 mg/day total intake [R29b]. **Nouri:** food first; supplements only on medical advice.
11. **Does food tracking cause disordered eating?** Cross-sectional data link diet-app use with more symptoms in young women [R47]. A small longitudinal study found no rise in concerns over 8 weeks of tracking [R47]. Direction of effect is unknown. **Nouri:** screen and offer non-numeric modes, but do not claim tracking is proven harmful or proven safe.
12. **Sodium in heart failure, the other side.** SODIUM-HF was open-label, moderate-sized and the low-sodium arm missed its target. It shows no clear benefit; it does not prove that strict restriction is harmful or safe [R12]. US guidance wording was not retrieved [R13b].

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
3. IF the user selects very low-carb (<50 g/day) or ketogenic AND takes an SGLT2 inhibitor, THEN block it and say "Ask your doctor first. This combination can cause ketoacidosis" [R44][ADA 2026/2027 S9]. IF an SGLT2i user plans a prolonged fast (strict fast day, Ramadan, extended TRE) or logs heavy alcohol, THEN show a ketoacidosis warning and "ask your doctor about your medicine on fasting days" [ADA 2027 S9].
4. IF the user selects very low-carb or intensive weight loss AND takes insulin or a sulfonylurea, THEN require confirmation that the clinician has adjusted doses [R2][R16].
5. IF on insulin or a sulfonylurea AND logs glucose <70 mg/dL (3.9 mmol/L), THEN show "Take about 15 g fast glucose (less, 5–10 g, if your pump adjusts insulin automatically), recheck in 15 min, repeat until above 70 mg/dL. If insulin is still active or exercise caused it, then have a snack or meal" [R16][R17][ADA/EASD T1D 2026].
6. IF glucose <54 mg/dL (3.0 mmol/L) AND the user is alert, THEN show the Rule 5 treatment steps with a stronger warning ("Level 2 hypo: treat now, recheck in 15 min, tell your diabetes team"). IF the user reports confusion, seizure, unconsciousness or needing help (Level 3, severe; no glucose threshold), THEN show an urgent alert: "Severe hypo: get help, glucagon if prescribed, call 112 if unconscious." Do not give food or drink to an unconscious person [R16][ISPAD-hypo 2022].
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
17. IF MASLD with advanced fibrosis or cirrhosis, THEN alcohol target = 0. Do not apply calorie deficits without the hepatologist. In cirrhosis with sarcopenia, EASL-EASD-EASO recommends a high-protein diet and a late-evening snack, adapted to disease severity [R10].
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
26. IF IDA diagnosed AND oral iron prescribed, THEN offer a reminder for once-daily or alternate-day dosing (per the prescriber), taken fasting or between meals, away from tea, coffee and calcium, and log GI side effects [R30][R36].
27. IF post-menopausal woman OR osteoporosis, THEN protein target 1.0–1.2 g/kg/day with 20–25 g per main meal; calcium ≥1,000 mg/day from food first; vitamin D 800 IU/day per doctor [R29b].
28. IF PCOS, THEN do not prescribe a "PCOS diet". Use the user's preferred healthy pattern. If weight loss is chosen, apply a modest energy deficit. Run the disordered-eating screen first [R27].
29. IF cancer history AND in active treatment, THEN disable weight-loss goals and supplements, and show "Follow your oncology team". IF survivor and finished treatment, THEN apply WCRF prevention recommendations with a professional-check prompt [R45].
30. IF food allergy, THEN apply a hard allergen filter, including "may contain" warnings where data exist. Never suggest "trace" amounts [R51][R52].
31. IF the user logs night leg cramps, THEN do not suggest magnesium for cramps. Suggest a medication review with a doctor (which drugs cause cramps, and whether stretching helps, were not verified here) [R39].
32. IF SCOFF ≥2 OR an eating-disorder history, THEN hide calorie numbers, disable weight-loss targets, show supportive resources and suggest professional help [R48][R27].

---

## Red flags and safety limits (when Nouri must say "see a doctor" or refuse)

**Urgent: call 112 or go to emergency now**
- Chest pain, pressure or tightness, especially with breathlessness or sweating. Nouri should not give reflux advice for new chest pain (expert consensus; not separately cited).
- Severe hypoglycaemia (Level 3: confusion, seizure or unconsciousness needing another person's help, at any glucose value). Level 2 (<54 mg/dL / 3.0 mmol/L) is "clinically important" and needs prompt treatment and review, but is not by itself "severe" [R16][ISPAD-hypo 2022].
- Signs of anaphylaxis after food (throat swelling, breathing difficulty): use adrenaline if prescribed, then call 112 [R51].
- Vomiting blood or black tarry stools [R24][R30].
- In diabetes: vomiting with abdominal pain, deep breathing or drowsiness, especially on SGLT2 inhibitors even with normal glucose (possible DKA) [R44]. (Clinician criteria, for context only: DKA = glucose ≥200 mg/dL (11.1 mmol/L) or known diabetes at any glucose, plus blood ketones ≥3.0 mmol/L and acidosis; ADA/EASD/JBDS/AACE/DTS consensus 2024, PMID 38907161. Nouri does not diagnose; it escalates on symptoms.)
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
- Store each condition as a **rule pack** with: source ID and year, evidence grade, population, exclusions, clinician-overridable fields, and a "last reviewed" date. ADA updates every January [R1], so ADA rules need an annual review job. The 2027 Standards (Diabetes Care 2027;50 Suppl 1) are already published; ADA-based rules (A1–A11, F4) cite 2026 and should be re-checked against 2027.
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

- Riddell 2017 full text still not opened. Its framework is confirmed in the ISPAD 2022 Exercise chapter (PMID 36537529, full text): exercise range 5.0–15.0 mmol/L; pre-exercise target 7.0–10.0 mmol/L; <3.9 mmol/L treat and delay until >4.9; <3.0 do not start; >15 mmol/L check ketones (0.6–1.4 postpone and correct; ≥1.5 exercise contraindicated); carbohydrate 0.3–0.5 g/kg/h with only basal insulin active, 0.5–1.0 g/kg/h with high bolus insulin; overnight basal −20% (adults MDI). EASD/ISPAD 2025 AID-exercise position statement (PMID 39653802, full text, adults and youth) confirms the 7.0–10.0 mmol/L exercise target, 10–20 g carbohydrate before unplanned activity if <7.0 mmol/L, and a ketone check if >15.0 mmol/L. Riddell-only snippet still unverified: about 30–60 g/h for 60–150 min with low insulin. Display as education only; the diabetes team sets the numbers.
- ADA Standards 2027 Section 5, 6 and 9 exact wording (full text not opened: diabetesjournals.org returns a Cloudflare challenge and PMC has no copy). Hypoglycaemia levels and the ~15 g / 15-min treatment are verified in the ADA/EASD T1D consensus 2026 full text (verification/p-diabetes.md); "15–20 g" was older ADA Standards wording [R16][R17].
- Sick-day rule details (which medicines to pause and when) beyond the consensus statement that SGLT2 inhibitors may be paused for prolonged fasting, acute illness or surgery (3–4 days before). DKA thresholds are now verified (hyperglycaemic-crises consensus 2024, full text; verification/p-diabetes.md).
- Metformin B12: a formal guideline screening interval (the "annual" suggestion in [R54] is the meta-analysis authors' view, not a guideline). Verification/v3: EU SmPCs and MHRA say periodic monitoring should be considered with risk factors, but no regulator sets an interval.
- B12: whether oral treatment is suitable in severe neurological deficiency (Cochrane did not assess this).
- KDIGO 2024 phosphate practice-point wording. (Potassium resolved in verification/v1: plant-forward diet, fewer ultraprocessed foods; only for G3–G5 with past hyperkalaemia limit foods rich in bioavailable potassium, PP 3.11.5.2; no numeric potassium limit found.)
- ESC/EAS 2019 and 2025 lipid guideline diet specifics (e.g. plant sterols 2 g/day, fibre, trans fat): not opened.
- ESC 2024 HTN exact class/level for potassium-enriched salt and the exact alcohol wording.
- ESPEN 2023 IBD: specific statements on low-fibre diet in stricturing Crohn's, vitamin D and exclusion diets.
- ESsCD 2025 Part 2 (management) details; oats tolerance.
- Low-FODMAP elimination length (2–6 weeks commonly quoted).
- Levothyroxine gap times. Verification/v3 (UK SmPC search extracts): EU label "at least half an hour before breakfast"; calcium, iron and antacids 4–5 h apart. Coffee is not in any SmPC excerpt. SmPC not opened in full.
- PCOS energy deficit "30% or 500–750 kcal/day" (seen in secondary summaries only; the fact-check searched the 2023 guideline summary full text and found only "a tailored energy deficit", no numbers) [R27].
- HF "weight gain >2 kg in 3 days" alert threshold.
- "Unintentional weight loss >5% in 6–12 months" definition.
- Iodine supplementation guidance in Hashimoto's (excess iodine risk) and soy–thyroid effects beyond absorption.
- Hypothyroidism dietary iodine and selenium upper limits (EFSA ULs): see the supplements area.
- EU SmPC 4.4 and US label wording for SGLT2i ketoacidosis seen only as search extracts (verification/v2, v4) [R44]. (Euglycaemic DKA frequency is now verified: about a third of SGLT2i DKA cases, 35% <200 mg/dL in one series; hyperglycaemic-crises consensus 2024 and ADA/EASD T1D 2026, full texts.)
- US allergen list (FALCPA + sesame, 9 allergens), to contrast with the EU 14.
- EU MDR Rule 11 implications for Nouri's condition features.
- Licence for Monash FODMAP data. (Verification/v6: Open Food Facts and USDA confirmed; CIQUAL licence name not found, citation mandatory.)
- Evidence for diet in fatigue, poor sleep and low appetite in otherwise healthy adults: no specific guideline was retrieved for this area. Nouri should treat these as "check basics (meals, protein, iron, caffeine/alcohol timing) and see a doctor if persistent". Low appetite with weight loss is a red flag [R40].
- Chest pain and other urgent signs are listed from general clinical consensus, not a retrieved guideline.
- SCOFF: "100% sensitivity" in the original study and "84.6%" in the primary-care study. Both papers exist (PMID 10582927; PMID 12364305) but no abstract or full text was available to the fact-check. Use the meta-analysis figures instead [R48b].
- (Resolved) KDIGO 2024 numbers (Rec 3.3.1.1 protein 0.8 g/kg/day in G3–G5, 2C; PP 3.3.1.1 >1.3 g/kg ceiling; Rec 3.3.2.1 sodium <2 g/day, 2C; PP 3.3.2.1 no sodium restriction in sodium-wasting nephropathy) were confirmed against the primary KDIGO PDF, Kidney Int 2024;105(4S):S157 (verification/p-kidney-who.md). A KDIGO 2027 focused update on medications management is in progress; it does not cover diet.
- (Resolved; confirmed in the KDIGO 2024 PDF p. S157, verification/p-kidney-who.md) Very low-protein diet 0.3–0.4 g/kg plus essential amino acids or ketoanalogues up to 0.6 g/kg, only under close supervision (KDIGO 2024 PP 3.3.1.2–3.3.1.3).
- ADA hypoglycaemia levels (<70 / <54 mg/dL; Level 3 with no glucose threshold) and the 15-min recheck: verified via the ISPAD 2022 hypoglycaemia full text (PMID 36537534), which aligns with ADA (verification/v2). The ADA/EASD T1D consensus 2026 full text (PMID 42747450) confirms the levels verbatim and gives "approximately 15 g", repeated every 15 min (5–10 g on AID). The ADA Standards 2027 Section 6 full text is still not opened.
- BSG IBS soluble-fibre dose (3–4 g/day) and low-FODMAP sequencing: from web-quoted BSG text; the BSG abstract has no numbers.
- ESC 2024 HTN: whether potassium-enriched salt substitutes carry a formal class of recommendation, and the exact alcohol limit. The review read [R4b] only says "increase dietary potassium" and "stricter" alcohol limits.
- EU Regulation 828/2014 thresholds and NICE NG12 "updated 2025" status: URLs not re-opened in the fact-check (web search quota exhausted). Values match the fact-checker's understanding but were not re-retrieved.

---

## References

1. [R1] American Diabetes Association Professional Practice Committee. Standards of Care in Diabetes—2026 (Sections 2, 5, 6, 7, 9, 11, 13; Summary of Revisions). Diabetes Care 2026;49(Suppl 1). Section 5: PMID 41358898, DOI 10.2337/dc26-S005. Section 6: PMID 41358894, DOI 10.2337/dc26-S006. Section 11: PMID 41358881, DOI 10.2337/dc26-S011. Section 13: PMID 41358888, DOI 10.2337/dc26-S013. Summary of Revisions: PMID 41358896, DOI 10.2337/dc26-SREV.
2. [R2] Evert AB, et al. Nutrition Therapy for Adults With Diabetes or Prediabetes: A Consensus Report. Diabetes Care 2019;42:731–754. PMID 31000505. DOI 10.2337/dci19-0014 (full text read).
3. [R3] Knowler WC, et al. Reduction in the incidence of type 2 diabetes with lifestyle intervention or metformin. N Engl J Med 2002. PMID 11832527. DOI 10.1056/NEJMoa012512.
4. [R4] McEvoy JW, et al. 2024 ESC Guidelines for the management of elevated blood pressure and hypertension. Eur Heart J 2024. PMID 39210715. DOI 10.1093/eurheartj/ehae178.
5. [R4b] Burlacu A, et al. Key updates to the 2024 ESC hypertension guidelines and future perspectives. Medicina 2025;61:193. PMID 40005310. DOI 10.3390/medicina61020193 (full text read). Plus ESC Essential Messages 2024 HTN: https://escardio.org/static-file/Escardio/Guidelines/Products/Essential%20Messages/2024%20EM/Essential%20Messages_2024%20HTN.pdf (2024; via web search).
6. [R4c] (Listed for context; not cited in the text. ESH 2023 is the other current European hypertension guideline.) Mancia G, et al. 2023 ESH Guidelines for the management of arterial hypertension. J Hypertens 2023. PMID 37345492. DOI 10.1097/HJH.0000000000003480.
7. [R5] KDIGO CKD Work Group. KDIGO 2024 Clinical Practice Guideline for the Evaluation and Management of Chronic Kidney Disease. Kidney Int 2024;105(4S):S117–S314. PMID 38490803. DOI 10.1016/j.kint.2023.10.018.
8. [R5b] KDIGO 2024 CKD guideline summaries: NephJC "The KDIGO 2024 CKD Guidelines: part 2" https://www.nephjc.com/news/kdigo-ckd-part2 (2024); KDIGO Key Takeaways for People Living with CKD https://kdigo.org/wp-content/uploads/2025/01/Key-Takeaways_KDIGO-2024-CKD-Guideline_People-Living-with-CKD.pdf (2025); AAFP editorial https://www.aafp.org/pubs/afp/issues/2025/0300/editorial-chronic-kidney-disease.html (2025). Via web search.
9. [R5c] Ikizler TA, et al. KDOQI Clinical Practice Guideline for Nutrition in CKD: 2020 Update. Am J Kidney Dis 2020. PMID 32829751. DOI 10.1053/j.ajkd.2020.05.006.
9b. [R5e] Madero M, et al. Evaluation and Management of Chronic Kidney Disease: Synopsis of the KDIGO 2024 Clinical Practice Guideline. Ann Intern Med 2025;178:705–713. PMID 40063957. DOI 10.7326/ANNALS-24-01926.
10. [R5d] (Listed for context; not cited in the text.) Fiaccadori E, et al. ESPEN guideline on clinical nutrition in hospitalized patients with acute or chronic kidney disease. Clin Nutr 2021. PMID 33640205. DOI 10.1016/j.clnu.2021.01.028.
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
25. [R18] Riddell MC, et al. Exercise management in type 1 diabetes: a consensus statement. Lancet Diabetes Endocrinol 2017;5(5):377-390. PMID 28126459. DOI 10.1016/S2213-8587(17)30014-1. (Correction: PMID 28291677.)
25b. [ISPAD-exercise 2022] Adolfsson P, et al. ISPAD Clinical Practice Consensus Guidelines 2022: Exercise in children and adolescents with diabetes. Pediatr Diabetes 2022. PMID 36537529. PMC10107219. DOI 10.1111/pedi.13452.
25c. [ISPAD-hypo 2022] Abraham MB, et al. ISPAD Clinical Practice Consensus Guidelines 2022: Assessment and management of hypoglycemia in children and adolescents with diabetes. Pediatr Diabetes 2022. PMID 36537534. PMC10107518. DOI 10.1111/pedi.13443.
25d. [ADA 2027] American Diabetes Association Professional Practice Committee. Standards of Care in Diabetes—2027. Diabetes Care 2027;50(Suppl 1). Section 6 PMID 43183007 (DOI 10.2337/dc27-S006); Section 9 PMID 43183012 (DOI 10.2337/dc27-S009).
26. [R19] Wiyono L, et al. Carbohydrate counting implementation on pediatric type 1 diabetes: systematic review and meta-analysis. Ann Pediatr Endocrinol Metab 2023. PMID 37798895. DOI 10.6065/apem.2244242.121.
27. [R20] (Red-flag cluster) See R24, R30, R40, R41.
28. [R21] Lacy BE, et al. ACG Clinical Guideline: Management of Irritable Bowel Syndrome. Am J Gastroenterol 2021. PMID 33315591. DOI 10.14309/ajg.0000000000001036.
29. [R22] Black CJ, et al. Efficacy of a low FODMAP diet in IBS: systematic review and network meta-analysis. Gut 2022. PMID 34376515. DOI 10.1136/gutjnl-2021-325214.
30. [R22b] Vasant DH, et al. British Society of Gastroenterology guidelines on the management of IBS. Gut 2021. PMID 33903147. DOI 10.1136/gutjnl-2021-324598 (abstract plus quoted recommendations via web search).
31. [R23] (Duplicate of R22; citations to R23 were merged into R22 by the fact-check.)
32. [R23b] Cuffe MS, et al. Efficacy of dietary interventions in IBS: systematic review and network meta-analysis. Lancet Gastroenterol Hepatol 2025. PMID 40258374. DOI 10.1016/S2468-1253(25)00054-8.
33. [R24] Katz PO, et al. ACG Clinical Guideline for the Diagnosis and Management of GERD. Am J Gastroenterol 2022. PMID 34807007. DOI 10.14309/ajg.0000000000001538 (full text read).
34. [R25] Al-Toma A, et al. ESsCD guideline for coeliac disease and other gluten-related disorders. United European Gastroenterol J 2019. PMID 31210940. DOI 10.1177/2050640619844125.
35. [R25b] Al-Toma A, et al. ESsCD 2025 Updated Guidelines on Coeliac Disease in Adults. Part 1: Diagnostic Approach. United European Gastroenterol J 2025. PMID 40999951. DOI 10.1002/ueg2.70119.
36. [R26] European Commission. Commission Implementing Regulation (EU) No 828/2014 on gluten-free / very low gluten information. https://eur-lex.europa.eu/eli/reg_impl/2014/828/oj (2014).
37. [R27] Teede HJ, et al. Recommendations from the 2023 International Evidence-based Guideline for the Assessment and Management of PCOS. J Clin Endocrinol Metab 2023. PMID 37580314. DOI 10.1210/clinem/dgad463 (full text read).
38. [R27b] (Broad review; abstract makes no numeric claims; no longer relied on in the tables.) Gautam R, et al. The role of lifestyle interventions in PCOS management: a systematic review. Nutrients 2025. PMID 39861440. DOI 10.3390/nu17020310.
39. [R28] Bischoff SC, et al. ESPEN guideline on Clinical Nutrition in inflammatory bowel disease. Clin Nutr 2023. PMID 36739756. DOI 10.1016/j.clnu.2022.12.004.
40. [R29] Kanis JA, et al. European guidance for the diagnosis and management of osteoporosis in postmenopausal women. Osteoporos Int 2019. PMID 30324412. DOI 10.1007/s00198-018-4704-5.
41. [R29b] Rizzoli R, et al. Role of dietary protein and vitamin D in maintaining musculoskeletal health in postmenopausal women: ESCEO consensus. Maturitas 2014. PMID 25082206. DOI 10.1016/j.maturitas.2014.07.005.
42. [R29c] Tai V, et al. Calcium intake and bone mineral density: systematic review and meta-analysis. BMJ 2015. PMID 26420598. DOI 10.1136/bmj.h4183.
43. [R30] Snook J, et al. British Society of Gastroenterology guidelines for the management of iron deficiency anaemia in adults. Gut 2021. PMID 34497146. DOI 10.1136/gutjnl-2021-325210 (full text read).
44. [R31] Wiesner A, et al. Levothyroxine interactions with food and dietary supplements: a systematic review. Pharmaceuticals 2021. PMID 33801406. DOI 10.3390/ph14030206.
45. [R32] Skelin M, et al. Factors affecting gastrointestinal absorption of levothyroxine: a review. Clin Ther 2017. PMID 28153426. DOI 10.1016/j.clinthera.2017.01.005.
46. [R32b] (Listed for context; not cited in the text.) Jonklaas J, et al. Guidelines for the treatment of hypothyroidism (American Thyroid Association). Thyroid 2014. PMID 25266247. DOI 10.1089/thy.2014.0028.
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
59b. [R44b] Mistry S, Eschler DC. Euglycemic diabetic ketoacidosis caused by SGLT2 inhibitors and a ketogenic diet: a case series and review of literature. AACE Clin Case Rep 2021;7:17–19. PMID 33851013. DOI 10.1016/j.aace.2020.11.009.
59c. [Crises 2024] Umpierrez GE, et al. Hyperglycaemic crises in adults with diabetes: a consensus report (ADA, EASD, JBDS, AACE, DTS). Diabetologia 2024. PMID 38907161. PMC11343900. DOI 10.1007/s00125-024-06183-8 (full text read).
59d. [ADA/EASD T1D 2026] Holt RIG, et al. The management of type 1 diabetes in adults. The updated 2026 consensus report by the ADA and EASD. Diabetologia 2026, PMID 42747450, PMC13830583, DOI 10.1007/s00125-026-06833-z (full text read); also Diabetes Care 2026;49(12):2124–2165, PMID 42742157. Supersedes the 2021 report.
59e. [ADA/EASD T2D 2026] Davies MJ, et al. Management of type 2 diabetes, 2026. A consensus report by the ADA and EASD. Diabetologia 2027;70(1):60–116. PMID 42825923. PMC13830398. DOI 10.1007/s00125-026-06855-7 (full text read). Supersedes the 2022 consensus.
59f. [AID-exercise 2025] Moser O, et al. The use of automated insulin delivery around physical activity and exercise in type 1 diabetes: EASD/ISPAD position statement. Diabetologia 2025;68(2):255–280. PMID 39653802. PMC11732933. DOI 10.1007/s00125-024-06308-z (full text read).
60. [R45] World Cancer Research Fund. Cancer survivors / "After a cancer diagnosis, follow our Recommendations, if you can". https://www.wcrf.org/research-policy/evidence-for-our-recommendations/after-a-cancer-diagnosis-follow-recommendations/ (accessed 2026, via web search).
61. [R45b] Clinton SK, et al. The WCRF/AICR Third Expert Report on Diet, Nutrition, Physical Activity, and Cancer: impact and future directions. J Nutr 2020. PMID 31758189. DOI 10.1093/jn/nxz268.
62. [R45c] Chan DSM, et al. Post-diagnosis dietary factors, supplement use and colorectal cancer prognosis: CUP Global systematic review and meta-analysis. Int J Cancer 2024. PMID 38692645. DOI 10.1002/ijc.34906.
63. [R46] Srivastava S, et al. Crossover study of timing of levothyroxine (morning vs evening). J Assoc Physicians India 2018. PMID 31321928. Also Navid H, et al. Pediatr Endocrinol Diabetes Metab 2021. PMID 34008397. DOI 10.5114/pedm.2021.105635.
64. [R47] Anderberg I, et al. Tracking every bite and step: diet and fitness app use, disordered eating, body image concern and compulsive exercise. Psychol Sport Exerc 2025. PMID 40409576. DOI 10.1016/j.psychsport.2025.102890. Also Berry et al. Exploring longitudinal relationships between fitness tracking and disordered eating outcomes in college-aged women. Int J Eat Disord 2024. PMID 38469879. DOI 10.1002/eat.24192. (Anderberg is cross-sectional, n=386 Australian women 17–35; Berry is longitudinal, n=68.)
65. [R48] Morgan JF, et al. The SCOFF questionnaire: assessment of a new screening tool for eating disorders. BMJ 1999. PMID 10582927 (via web search; PubMed page https://pubmed.ncbi.nlm.nih.gov/10582927/). DOI 10.1136/bmj.319.7223.1467. Primary care validation: Luck AJ, et al. BMJ 2002;325:755–6. PMID 12364305. DOI 10.1136/bmj.325.7367.755 (no abstract available; figures not verified).
65b. [R48b] Kutz AM, et al. Eating disorder screening: a systematic review and meta-analysis of diagnostic test characteristics of the SCOFF. J Gen Intern Med 2020;35:885–893. PMID 31705473. DOI 10.1007/s11606-019-05478-6.
66. [R49] Hindiyeh NA, et al. The role of diet and nutrition in migraine triggers and treatment: a systematic literature review. Headache 2020. PMID 32449944. DOI 10.1111/head.13836.
67. [R50] Sazali S, et al. Coenzyme Q10 supplementation for prophylaxis in adult patients with migraine: a meta-analysis. BMJ Open 2021. PMID 33402403. DOI 10.1136/bmjopen-2020-039358.
68. [R51] Santos AF, et al. EAACI guidelines on the management of IgE-mediated food allergy. Allergy 2025. PMID 39473345. DOI 10.1111/all.16345. And Santos AF, et al. EAACI guidelines on the diagnosis of IgE-mediated food allergy. Allergy 2023. PMID 37815205. DOI 10.1111/all.15902.
69. [R52] European Parliament and Council. Regulation (EU) No 1169/2011, Annex II (substances or products causing allergies or intolerances). https://www.legislation.gov.uk/eur/2011/1169/annex/II and FSAI list https://www.fsai.ie/enforcement-and-legislation/legislation/food-legislation/food-information-fic-(labelling)/list-of-14-allergens (2011/2014).
70. [R53] (Allergy cluster) See R51, R52.
71. [R54] Yang W, et al. Associations between metformin use and vitamin B12 levels, anemia, and neuropathy in patients with diabetes: a meta-analysis. J Diabetes 2019;11:729–743. PMID 30615306. DOI 10.1111/1753-0407.12900.
72. [R55] Mozaffarian D, et al. Nutritional priorities to support GLP-1 therapy for obesity: a joint Advisory from ACLM, ASN, OMA and The Obesity Society. Obesity (Silver Spring) 2025;33:1475–1503. PMID 40445127. DOI 10.1002/oby.24336.

Reference count: about 65 distinct sources (PubMed-indexed articles and official guideline or regulatory URLs).

---

## Fact-check log

Independent fact-check, 2026-12-15. Tools: PubMed (metadata, abstracts, PMC full text). Web search was not available to the fact-checker (session quota exhausted), so web-only sources (ADA web PDFs, KDIGO/NephJC summaries, ESC web pages, EUR-Lex, NICE, WCRF, FSAI) could not be re-opened. These are flagged in the text or under "Unverified".

**1. Reference existence (all PubMed-indexed references).** All 71 PMIDs were retrieved. Every PMID, DOI, first author, journal, year and title matched the citation. No fabricated or mismatched PubMed reference was found. Minor fixes:
- R4b: first author (Burlacu A) added.
- R23 was a duplicate of R22; merged.
- R4c, R5d, R32b are listed but never cited in the text; labelled as context only.
- R27b (Gautam 2025) makes no numeric claim in its abstract; it no longer supports any value.
- R48 primary-care paper (Luck 2002) now has its PMID 12364305 and DOI.

**2. Claims checked against abstracts or full text.**
- Verified as written: DPP 58%/31% (R3); DASH-Sodium −11.5/−7.1 mmHg (R6); SSaSS rate ratios (R9); DiRECT 46%/36% and 86% at ≥15 kg (R14, R15); SODIUM-HF HR 0.89 (R12); HFA ≤5 g salt and 1.5–2 L fluid in selected patients (R13); EASL-EASD-EASO 5% / 7–10% / ≥10%, diet quality, coffee LoE 4, alcohol "does not support a protective effect" (R10, full text); ADA consensus macronutrient averages, low-carb 26–45%, fibre 14 g/1,000 kcal, sodium <2,300 mg, alcohol ≤1/≤2, DKD protein 0.8 g/kg, delayed hypoglycaemia (R2, full text); ACG GERD lifestyle grades and endoscopy for alarm features (R24, full text); PCOS "no evidence to support any 1 type of diet" and "tailored energy deficit" (R27, full text); low-FODMAP NMAs (R22, R23b); psyllium >10 g/day, 66% vs 41% (R37); lactose 12–15 g (R38); magnesium −0.18 cramps/week (R39); weight loss 2.2% cancer, men ≥50 / women ≥70 (R40); selenium SMDs (R33); calcium BMD 0.6–1.8% (R29c); ESCEO protein/vitamin D/calcium (R29b); CoQ10 n=371 (R50); carb counting −0.55% (R19); Stoffel 21.8% vs 16.3% (R36); ESC 2024 HTN <2 g sodium and −7.2 mmHg exercise effect (R4b, full text); BSG IDA "about a third", PPIs, coeliac screening (R30, full text); hyperkalaemia diet "being reassessed" (R35); EAACI management elements (R51); EULAR urate targets (R8); ACR <6 mg/dL (R7).

**3. Corrections made.**
- E1 iron dose: "50–100 mg elemental once daily (BSG)" is not in the BSG guideline. BSG says one tablet per day of ferrous sulphate, fumarate or gluconate, or every other day if not tolerated. Corrected. Added that food can cut absorption by up to 75% (BSG). Alternate-day grade lowered to B/C: data are from non-anaemic iron-depleted women.
- B4 alcohol: "ESC 2024 HTN ≤1 drink/day women, ≤2 men" was attributed to R4b, which gives no numbers. Removed; moved to Unverified.
- B3: "ESC 2024 supports" potassium-enriched salt was not supported by R4b (it only says increase dietary potassium). Reworded; grade lowered from A/B to B.
- B9 / summary: SODIUM-HF grade lowered from A to B (one open-label RCT, n=806, wide CI). Added that the low-sodium arm reached about 1,658 mg/day, not <1,500, and that death HR was 1.38 (not significant).
- A3: very low-carb definition corrected to "<26% of energy" (20–50 g/day is a typical goal). Grade lowered from A/B to B: the A1C benefit disappeared by 12 and 24 months.
- A7: DiRECT age range 20–65 added; grade lowered from A/B to B (single UK cluster RCT).
- A8: wording aligned with ADA (5% minimum in T2D; 7–10% in prediabetes; ≥15% "when feasible and safe").
- A1: "replicated in DPS and Da Qing" had no citation. Now sourced to the ADA consensus with its long-term numbers.
- C5: Vilar-Gomez is a single-centre cohort in Cuba; numbers relabelled and the population stated.
- C10: "<5 mg/dL if severe" is EULAR only, not ACR; clarified.
- D4/F2: added confidence ratings and the "among diets tested in more than one trial" limit; F2 lowered to B; D4 to A/B.
- E2: B12 oral dosing corrected (2,000 µg/day gave higher, not similar, levels).
- E3: levothyroxine timing nuanced (one adult RCT favoured bedtime). Grade B/C.
- E4: selenium now states the authors' "moderate certainty" and "effective and safe" conclusion for markers, to avoid a one-sided negative framing.
- E6: PCOS grades reduced (guideline evidence mostly low quality); R27b removed as support.
- F3: SCOFF "100%" and "84.6%" sensitivities could not be verified; replaced with a meta-analysis (Kutz 2020, R48b: sensitivity 0.86, specificity 0.83, weaker in men, binge-eating and community samples).
- Summary 8: one-sided claim on tracking harm corrected. Anderberg (R47) is cross-sectional; Berry (R47) found no increase over time. Added conflict 11.
- PCOS wording "asks clinicians to screen" corrected to the guideline's "should be considered".
- Rule 31: "stretching" and "statins/diuretics" were unsourced; removed.
- C1, D3, D6: numbers that came only from web summaries are now labelled as not re-verified.

**4. Additions (new evidence, all retrieved).**
- C7b and rule 17: EASL-EASD-EASO full text gives the cirrhosis/sarcopenia advice (high-protein diet, late-evening snack), which the original marked "not retrieved".
- F4: case series R44b added (euDKA after 1 week of keto on an SGLT2 inhibitor).
- F5: GLP-1 RA nutrition advisory (R55). Gap in the original: GLP-1 drugs are now common and change nutrition needs.
- F6 / modifiers: metformin and B12 meta-analysis (R54), replacing an Unverified item.
- D6: ESsCD 2025 no-biopsy diagnosis option (from the R25b abstract).
- R5e: KDIGO 2024 synopsis (Ann Intern Med 2025) added as a PubMed-indexed anchor for KDIGO.

**5. Currency check.** ADA 2026, KDIGO 2024, ESC 2024 HTN, ESC 2023 HF update, ESC/EAS 2025 lipid update, EASL-EASD-EASO 2024, ESsCD 2025, EAACI 2025, PCOS 2023 and ESPEN IBD 2023 are the newest versions found. The ACR 2020 gout, EULAR 2016 gout, ACG 2021 IBS, BSG 2021 IBS/IDA and ATA 2014 hypothyroidism guidelines are older. The fact-checker could not search the web to confirm that no newer versions exist.

**6. Not checked.** Web-only sources (R5b, R16, R26, R41, R42 web page, R45, R52 URLs) could not be re-opened. Their values are kept but flagged.

# Verification v2: Diabetes (ADA hypoglycaemia, exercise in T1D/T2D, SGLT2 inhibitors and ketoacidosis)

Checked 2026-12-15. Scope: ADA hypoglycaemia levels and the 15-15 rule; ADA nutrition items used in the files; Riddell 2017 T1D exercise consensus; SGLT2 inhibitors and euglycaemic DKA with low-carb diets, fasting or exercise. Gestational diabetes is out of scope.

## Access log (read this first)

| Source | Result |
|---|---|
| ADA Standards of Care 2026, Section 6 (PMID 41358894, PMC12690178, DOI 10.2337/dc26-S006) | **CANNOT OPEN (primary).** PubMed full-text tool: "PMC sent no full text" (the publisher blocks the XML). WebFetch to diabetesjournals.org and pmc.ncbi.nlm.nih.gov: host not resolvable from this session (outside the allowed network domains). Only web-search snippets were seen. |
| ADA Standards 2024 / 2025 Section 6 (PMC10725808, PMC11635034) | CANNOT OPEN (same block). |
| **ADA Standards of Care 2027** (published, Diabetes Care 50 Suppl 1; Section 6 PMID 43183007, DOI 10.2337/dc27-S006; Section 9 PMID 43183012, DOI 10.2337/dc27-S009; Summary of Revisions PMID 43183010) | Found in PubMed (metadata only). **The files cite 2026 as current. 2027 is now out.** Full text cannot be opened. Snippets only. |
| ADA/EASD 2022 consensus (Davies, PMID 36148880, PMC10008140) | CANNOT OPEN (no XML from PMC). |
| ADA 2016 Physical Activity position statement (Colberg, PMID 27926890, PMC6908414) | CANNOT OPEN (no XML from PMC). |
| Riddell et al. 2017, Lancet Diabetes Endocrinol 5:377-390 (PMID 28126459, DOI 10.1016/S2213-8587(17)30014-1; correction PMID 28291677) | **CANNOT OPEN.** Not open access. No PMC. Unofficial PDF copies exist (digibete.org, University of Dundee repository). I did not fetch them, because fetches to other hosts were blocked. Only web-search snippets of those copies were seen. |
| Moser et al. 2020 EASD/ISPAD CGM-exercise statement (PMID 33047169) | No PMC copy. Not opened. |
| **ISPAD 2022 Exercise chapter** (Adolfsson P, et al. Pediatr Diabetes 2022; PMID 36537529; PMC10107219; DOI 10.1111/pedi.13452) | **OPENED, full text.** Primary consensus document. It reuses the Riddell 2017 and EASD/ISPAD 2020 framework. Its population is children and adolescents, but many statements cite adult data. |
| **ISPAD 2022 Hypoglycaemia chapter** (Abraham MB, et al. Pediatr Diabetes 2022; PMID 36537534; PMC10107518; DOI 10.1111/pedi.13443) | **OPENED, full text.** It states that its level definitions align with the ADA. |
| EMA SmPCs (Jardiance, Forxiga) section 4.4 | CANNOT OPEN (EMA and EC hosts not fetched; snippets only). |

So the ADA and Riddell numbers below are checked against (a) the full text of the ISPAD 2022 consensus chapters, which use the same definitions and framework, and (b) web-search snippets of the ADA and Riddell texts. Snippets are summaries made by a search model, not verbatim page reads. They are marked "snippet" and must not be treated as verbatim.

---

## Item 1: Hypoglycaemia levels (05 A9; 05 Rules 5-6; README hard rule 3; 05 red flags)

**As written** (05-clinical-conditions-symptoms.md, A9):
> "Level 1: <70 mg/dL (3.9 mmol/L). Level 2: <54 mg/dL (3.0 mmol/L). Level 3: needs assistance. Treat with 15–20 g glucose and recheck after 15 min. Repeat if still low, then eat a meal or snack" — Grade "**A**: ADA Standards; based on physiology and consensus" [R16][R17]

**Primary source (opened):** ISPAD 2022 Hypoglycaemia chapter, Table 1 "Definition of hypoglycemia and clinical targets for CGM data" (PMC10107518; DOI 10.1111/pedi.13443):
> "Clinical hypoglycemia alert | Threshold < 3.9 mmol/L or < 70 mg/dl | Requires hypoglycemia treatment"
> "Clinically important or serious hypoglycemia | <3.0 mmol/L or < 54 mg/dl | Requires hypoglycemia treatment"
> "Severe hypoglycemia Coma/convulsions/severe cognitive impairment | No specific glucose threshold | Requires third‐party assistance to administer carbohydrates, glucagon, or intravenous dextrose"

Section 3: "Severe hypoglycemia is defined as an event associated with severe cognitive impairment (including coma and convulsions) requiring assistance by another person ... This aligns with the definition of severe hypoglycemia in adults in accordance with the American Diabetes Association (ADA) guidelines."

**ADA (snippet, not verbatim):** Search snippets of ADA material put Level 1 at 54 to <70 mg/dL (3.0–3.8 mmol/L) and Level 2 at <54 mg/dL (<3.0 mmol/L) (ADA hypoglycaemia HCP infographic 2025, https://professional.diabetes.org/sites/dpro/files/2025-05/hypoglycemia-hcp-5-27-25.pdf; Standards 2025/2026 Section 16 snippet). In the 2026 Standards, Section 6 is titled "Glycemic Goals, Hypoglycemia, and Hyperglycemic Crises", Diabetes Care 2026;49(Suppl 1):S132–S149.

**Verdict:**
- Level 1 (<70 mg/dL / 3.9 mmol/L) and Level 2 (<54 mg/dL / 3.0 mmol/L) thresholds: **CONFIRMED** (ISPAD full text; ADA by snippet).
- Level 3 "needs assistance": **CONFIRMED.** Note that Level 3 has **no glucose threshold**.
- **CORRECTED (the red-flag and urgent-alert logic).** The files treat Level 2 (<54 mg/dL) as "severe hypo" with an urgent "call 112" alert:
  - 05 red flags: "Severe hypoglycaemia (<54 mg/dL / 3.0 mmol/L with confusion, seizure or unconsciousness; Level 3)"
  - 05 Rule 6: "IF glucose <54 mg/dL (3.0 mmol/L), OR the user reports confusion or needing help, THEN show an urgent alert: "Severe hypo..."
  
  In the source, Level 2 is "clinically important or serious" and "Requires hypoglycemia treatment" (oral glucose if conscious). "Severe" (Level 3) is defined by needing help or by impaired cognition, not by a glucose number. Keeping an escalated alert for <54 mg/dL is a reasonable product choice. But it must not be labelled "severe", and it must still give the oral-glucose step if the person is conscious.

**Grade:** A for the threshold definitions (international consensus: ADA, ISPAD, IHSG). Keep the "A" in A9 only for the definitions.

## Item 2: The 15-15 rule (05 A9 and Rule 5; README hard rule 3)

**As written** (05 Rule 5): "Take 15–20 g fast glucose, recheck in 15 min, repeat if still low, then have a meal or snack" [R16][R17]

**Primary sources:**
- ADA Standards 2026 Section 6: **CANNOT OPEN.** Snippets say Recommendation **6.15** reads that "glucose is the preferred treatment for the conscious individual with glucose <70 mg/dL [<3.9 mmol/L]", that "any form of carbohydrate that contains glucose may be used", that individuals "should be counseled to recheck their glucose 15 min after ingesting carbohydrates", and that foods high in fat or protein should be avoided for initial treatment (Guideline Central summary of 2026: https://www.guidelinecentral.com/guideline/14119/). The older ADA wording, "Glucose (approximately 15–20 g) is the preferred treatment ... Fifteen minutes after treatment, if [glucose] monitoring shows continued hypoglycemia, the treatment should be repeated. Once the glucose level returns to normal, the individual should consume a meal or snack", was rec 6.12 in 2024 (snippet). It was seen only as a verbatim copy inside a ClinicalTrials.gov protocol. **I could not confirm whether "15–20 g" is still in the 2026 or 2027 recommendation text.** The ADA consumer and HCP materials use "15 grams" (snippet, ADA 2025 HCP infographic: "have 15 grams of fast-acting carbohydrates, and recheck glucose in 15 minutes. Repeat every 15 minutes until hypoglycemia resolves").
- ADA 2027 Summary of Revisions (snippet): Recommendation **6.17** (glucagon) gained an indication "for severe hypoglycemia when a person cannot or will not take oral carbohydrate, or has reduced consciousness or loss of airway protection or swallowing reflexes". Table 6.5 now uses severity-specific ICD-10 codes. No change to levels or the oral treatment step was reported.
- ISPAD 2022 Hypoglycaemia chapter (opened; paediatric): "Treatment of hypoglycemia should increase blood glucose level by ~3 to 4 mmol/L ... ~0.3 g/kg glucose orally, which equates to 9 g of glucose for a 30 kg child and 15 g for children >50 kg. C" and "Following initial hypoglycemia treatment, blood glucose should be retested in 15 min. If there is no response or an inadequate response, repeat hypoglycemia treatment. ... E". In the background section: "In adults, 20 g of carbohydrate in the form of glucose tablets raised glucose levels by ~2.5 to 3.6 mmol/L (45–65 mg/dl) at 45 min." After recovery, have the usual meal, "otherwise, a snack (15 g) of slower‐acting carbohydrate".

**Verdict:** Structure (glucose first, recheck at 15 min, repeat, then a meal or snack): **CONFIRMED** (ISPAD full text; ADA by snippet). The "15–20 g" adult dose is **CORRECTED by verification/p-diabetes.md**: the ADA/EASD T1D consensus 2026 (full text) gives "approximately 15 g", repeated every 15 min (5–10 g on AID). It matches ADA wording up to 2024, and ADA lay material says 15 g. Safe app wording: "about 15–20 g". Grade: **B** for the dose until ADA 2027 Section 6 is opened. The underlying ADA evidence grade for this recommendation is "E" (expert opinion) in past editions, which was not re-verified here. The file's "A" overstates it.

## Item 3: Repeated hypoglycaemia threshold (05 "Repeated hypoglycaemia ≥2 Level 1 episodes per week")

The file already labels this as product logic, not from a source. Nothing found. **NOT FOUND (correctly labelled as product logic).** ISPAD gives CGM targets instead: "<4% or <1 h/day" below 3.9 mmol/L and "<1% or < 15 min/day" below 3.0 mmol/L (Table 1). These are paediatric figures; the adult international TIR consensus was not opened.

## Item 4: Riddell 2017 / T1D exercise numbers (05 A11 and Unverified list; gaps §2.1)

**As written** (05 Unverified): "pre-exercise glucose start ranges (e.g. 7–10 mmol/L "OK to start", <5 mmol/L "eat first", >15 mmol/L check ketones) and in-exercise carbohydrate g/h. Secondary news reports gave 0.5 g/kg/h or up to 60 g/h, plus 20% basal insulin reduction overnight"

**Riddell 2017 itself: CANNOT OPEN.** Snippets of unofficial copies of the paper (search results; not verbatim reads):
- "Ingest 10–20 g of glucose before starting exercise" and "Delay exercise until blood glucose is more than 5 mmol/L (>90 mg/dL) and monitor" (start glucose below target, <5 mmol/L).
- "Ingest 10 g of glucose before starting aerobic exercise" (the 5–6.9 mmol/L band, by snippet).
- Ketones: "If blood ketones are elevated (≥1.5 mmol/l), exercise is contraindicated"; "If ketones are modestly elevated (up to 1.4 mmol/l), exercise should be limited to a light intensity for only a brief duration (<30 minutes)"; mild to moderate aerobic exercise may start if blood ketones are "<0.6 mmol/l".
- Carbohydrate during exercise (Healio news report of the consensus, 2017): for exercise lasting 60–150 min, people "with low amounts of insulin in circulation should consume 30 to 60 g carbohydrates per hour", and more when insulin is higher. Another report gives 0.5 g/kg/h on MDI.

**ISPAD 2022 Exercise chapter (opened, full text; PMC10107219):**
- Exercise glucose range: "keep the glucose level in the exercise range of 5.0–15.0 mmol/L or 90–270 mg/dl and prevent exercise induced‐hypoglycemia. A"
- Ketones: "Exercise ... is contraindicated in the presence of blood ketones ≥1.5 mmol/L or urine ketones: 2+ or 4.0 mmol/L. If blood ketone levels are between 0.6 and 1.4 mmol/L, exercise should be postponed until the cause ... has been evaluated and an insulin bolus dose is given equal to half the usual individual correction dose (or 0.05 U/kg). B"
- Temporary contraindications: "An episode of severe hypoglycemia or recurrent antecedent hypoglycemia within the previous 24 h is a temporary contraindication to PA, C as is hyperglycemia ≥15.0 mmol/L (≥ 270 mg/dl) with concomitant ketonemia/ketonuria due to insulin deficiency".
- Table 4 (evidence level D; children): "Exercise target 7.0–10.0 mmol/L (126–180 mg/dl)"; "4.0–4.9 mmol/L (70–89 mg/dl): Delay or stop exercise for 20 min"; "3.0–3.9 mmol/L (54–70 mg/dl): Treat hypoglycemia and delay exercise until greater than 4.9 mmol/L (89 mg/dl)"; "Less than 3.0 mmol/L (54 mg/dl): Treat hypoglycemia and do not start exercise".
- Carbohydrate during exercise (§7.3): "Research shows 0.5–1.0 g/kg/h is required in the presence of high circulating bolus insulin, but only 0.3–0.5 g/kg/h if more than 2 h have passed since the last prandial insulin."
- Pre-exercise bolus (§7.2): "Reductions of pre‐exercise prandial insulin by 25%–75% have proven successful for adults".
- Overnight (§7.5): "Following exercise lasting 45 min the risk of hypoglycemia lasts for 7–11 h ... Reducing background insulin by 20% for adults using MDI regimens has proven effective and reducing basal rates for insulin pump users by 20% for 6 h overnight mitigates hypoglycemia in youth"; "a bedtime snack of 0.4 g/kg/BW of low to medium GI carbohydrate without bolus insulin has prevented hypoglycemia in adult males"; a bedtime snack is "only needed if the glucose level before bed is less than 10.0 mmol/L (180 mg/dl)".
- Alcohol: "Alcohol should be avoided before and during exercise as it may increase hypoglycemia risk, including nocturnal hypoglycemia after exercise ... A".

**Verdict:**
- 7–10 mmol/L "OK to start": **CONFIRMED in substance.** It is ISPAD's "exercise target 7.0–10.0 mmol/L" (paediatric table, level D). Riddell 2017 not opened.
- <5 mmol/L "eat first": **CONFIRMED in substance** (Riddell by snippet: 10–20 g glucose, delay until >5 mmol/L). ISPAD refines this. Below 3.9 mmol/L, treat the hypo and do not start until >4.9 mmol/L. Below 3.0 mmol/L, do not start exercise.
- >15 mmol/L check ketones: **CONFIRMED** (ISPAD, plus the ketone cut-offs 0.6 / 1.4 / ≥1.5 mmol/L).
- Carbohydrate g/h: **CORRECTED.** There is no single figure. It depends on insulin on board: 0.3–0.5 g/kg/h with only basal insulin active, 0.5–1.0 g/kg/h with high bolus insulin (ISPAD §7.3). About 30–60 g/h for 60–150 min with low insulin (Riddell, by news snippet).
- 20% overnight basal reduction: **CONFIRMED** (ISPAD §7.5, adults on MDI and youth on pumps).
- App implication: all of these are insulin-adjustment and dosing-support numbers. Per 05 refusals and 09 MDR notes, Nouri should **display them as education only and defer to the diabetes team**. It must not compute personal carb or insulin amounts from them.

**Grade:** C (consensus; ISPAD tables are evidence level D; mostly small adult ergometer studies, as ISPAD itself says: "based on studies with small numbers of mainly healthy adults").

## Item 5: Exercise in T2D on metformin vs insulin/SU (gaps §2.1; 02 notes)

**As written** (gaps §2.1): "Metformin alone has low hypoglycaemia risk. Insulin and sulfonylureas need dose and carbohydrate changes around exercise."
**Primary:** ADA 2016 Physical Activity position statement (PMC6908414) and ADA/EASD 2022: **CANNOT OPEN.** ISPAD 2022 exercise chapter covers youth T2D only briefly ("There is a lack of evidence on best practice insulin advice for youth with T2D undertaking afternoon activity").
**Verdict:** **CANNOT OPEN.** The statement is standard pharmacology, but it is unverified here. Keep grade C. Gaps already lists it as "not retrieved".

## Item 6: SGLT2 inhibitors and euglycaemic DKA (05 F4, Rule 3, red flags; README hard rule 5; gaps §2.1; 08 notes)

**As written:**
- 05 F4: "SGLT2 inhibitor plus ketogenic/very low-carb diet = euglycaemic DKA risk | Block very low-carb plans unless the clinician confirms | **C**: case reports/series and mechanism ...; regulatory warnings not retrieved"
- README hard rule 5: "... Grade C (case reports and mechanism)."
- gaps §2.1: "SGLT2 inhibitors plus low-carb diet, long exercise, heat or dehydration can cause euglycaemic DKA."

**Sources (ADA full text CANNOT OPEN; snippets):**
- ADA Standards 2026, Section 9 (snippet of an unofficial PDF copy; the page footer reads Section 9): "Very-low-carbohydrate eating plans should be avoided in those taking sodium–glucose cotransporter 2 (SGLT2) inhibitors because of the potential risk of ketoacidosis." Recommendations 9.39 and 10.46 (2026; snippet): "Educate individuals with diabetes who are at risk for developing diabetic ketoacidosis and who are treated with SGLT inhibition on the risks and signs of ketoacidosis".
- ADA Standards 2027, Section 9 (snippet from diabetesjournals.org; DOI 10.2337/dc27-S009): "Risk factors for DKA in individuals with either type 1 or type 2 diabetes treated with SGLT inhibitors include very-low-carbohydrate (ketogenic) eating patterns, prolonged fasting, dehydration, excessive alcohol intake, large dose reductions in or discontinuation of insulin, and other common precipitating factors." Also (snippet) "up to one-third" of people on SGLT2 inhibitors who develop DKA present with glucose <200 mg/dL. The 2026 Section 9 (snippet) gives DKA incidence in T2D as 0.6–4.9 events per 1,000 person-years.
- ADA 2026 Section 16 (snippet): stop SGLT2 inhibitors 3 days before scheduled surgery (4 days for ertugliflozin).
- ADA 2026 (snippet, Ramadan): no dose change of SGLT2 inhibitors is advised during fasting, but do not start them close to the fasting period.
- EMA SmPCs (snippets only): the Jardiance SmPC 4.4 lists as higher risk patients with "low beta-cell function reserve" and "conditions leading to restricted food intake or severe dehydration" (2016 EC annex snippet). Lareb (Dutch pharmacovigilance) reports DKA cases on SGLT2 inhibitors with carbohydrate-restricted diets. I did not see a verbatim current SmPC line naming "ketogenic diet". **CANNOT OPEN** the current SmPC text.

**Verdict:**
- Block very low-carb/ketogenic plans for SGLT2i users: **CONFIRMED and strengthened.** ADA explicitly says such plans "should be avoided" (snippet; 2026 Section 9). The grade should rise from C to **B** ("guideline recommendation; underlying evidence is case reports, pharmacovigilance and mechanism"). Note: ADA says "avoid", not "unless the clinician confirms". A softer override is a product choice.
- Prolonged fasting, dehydration and alcohol as risk factors: **CONFIRMED** (ADA 2027 Section 9, snippet). These are not in 05 Rule 3, and they should be added: fasting days (Orthodox strict fast, Ramadan, TRE/IF) and heavy alcohol in SGLT2i users.
- "Long exercise" or "heat" as a named risk factor: **NOT FOUND** in the ADA text seen. Dehydration is named; prolonged exercise is not. Keep exercise and heat only as "can cause dehydration" (grade C, mechanism).
- euDKA can present with normal glucose: **CONFIRMED** (ADA 2027 snippet: up to one-third <200 mg/dL).

## Item 7: ADA nutrition-therapy items used in the files (05 A2-A8, A6; README)

The earlier fact-check verified these against the **full text of the ADA 2019 nutrition consensus (Evert et al., R2)**: macronutrient averages, low-carb 26–45% / very-low-carb <26%, fibre 14 g/1,000 kcal, sodium <2,300 mg, alcohol ≤1/≤2, 5% / ≥15% weight loss. I did **not re-open** R2 (Diabetes Care XML is blocked from PMC). I did not open the 2026/2027 Standards Section 5 either. **CANNOT OPEN (this round).**

One finding: the files cite "ADA Standards 2026" as current. **The ADA Standards of Care 2027 are now published** (Diabetes Care 2027;50 Suppl 1; e.g. Section 5 PMID 43183009, DOI 10.2337/dc27-S005; Section 6 PMID 43183007; Section 9 PMID 43183012). The annual review job described in 05 should run now.

## Item 8: Ramadan / fasting with insulin or SU (07 Rule 12; gaps)

Not in my check list beyond the cross-link. ADA 2026 (snippet) on SGLT2 inhibitors in Ramadan, as noted in Item 6. Not otherwise checked.

---

## Corrections to apply

1. **File:** research/areas/05-clinical-conditions-symptoms.md (table row A9)
   - Old: `| A9 | Hypoglycaemia treatment, "15–15 rule" | Level 1: <70 mg/dL (3.9 mmol/L). Level 2: <54 mg/dL (3.0 mmol/L). Level 3: needs assistance. Treat with 15–20 g glucose and recheck after 15 min. Repeat if still low, then eat a meal or snack | Anyone on insulin or a sulfonylurea | **A**: ADA Standards; based on physiology and consensus | [R16][R17] |`
   - New: `| A9 | Hypoglycaemia treatment, "15–15 rule" | Level 1: <70 mg/dL (3.9 mmol/L) and ≥54 mg/dL. Level 2: <54 mg/dL (3.0 mmol/L), "clinically important"; still treated with oral glucose if conscious. Level 3 (severe): no glucose threshold; altered mental or physical status needing another person's help. Treat with about 15–20 g glucose (ADA lay material: 15 g) and recheck after 15 min. Repeat if still low, then eat a meal or snack | Anyone on insulin or a sulfonylurea | **A** for level definitions (ADA; ISPAD 2022 Table 1, full text verified 2026-12-15); **B** for the 15–20 g dose (ADA 2026/2027 Section 6 full text not opened; ADA rec historically graded E) | [R16][R17][ISPAD-hypo 2022, PMID 36537534] |`

2. **File:** research/areas/05-clinical-conditions-symptoms.md (Rules list, rule 6)
   - Old: `6. IF glucose <54 mg/dL (3.0 mmol/L), OR the user reports confusion or needing help, THEN show an urgent alert: "Severe hypo: get help, glucagon if prescribed, call 112 if unconscious." Do not give food advice to an unconscious person [R16].`
   - New: `6. IF glucose <54 mg/dL (3.0 mmol/L) AND the user is alert, THEN show the Rule 5 treatment steps with a stronger warning ("Level 2 hypo: treat now, recheck in 15 min, tell your diabetes team"). IF the user reports confusion, seizure, unconsciousness or needing help (Level 3, severe; no glucose threshold), THEN show an urgent alert: "Severe hypo: get help, glucagon if prescribed, call 112 if unconscious." Do not give food or drink to an unconscious person [R16][ISPAD-hypo 2022].`

3. **File:** research/areas/05-clinical-conditions-symptoms.md (red flags)
   - Old: `- Severe hypoglycaemia (<54 mg/dL / 3.0 mmol/L with confusion, seizure or unconsciousness; Level 3) [R16].`
   - New: `- Severe hypoglycaemia (Level 3: confusion, seizure or unconsciousness needing another person's help, at any glucose value). Level 2 (<54 mg/dL / 3.0 mmol/L) is "clinically important" and needs prompt treatment and review, but is not by itself "severe" [R16][ISPAD-hypo 2022].`

4. **File:** research/README.md (hard rule 3)
   - Old: `IF below 54 mg/dL (3.0 mmol/L) or confusion THEN urgent alert, "call 112 if unconscious". (05 Rules 5-6.) Grade B until the ADA source is opened (gaps §3).`
   - New: `IF below 54 mg/dL (3.0 mmol/L) THEN treat as above with a stronger warning (Level 2). IF confusion, seizure, unconsciousness or needing help (Level 3, no glucose threshold) THEN urgent alert, "call 112 if unconscious". (05 Rules 5-6.) Grade A for the level definitions (ISPAD 2022 full text; ADA by snippet); B for the 15–20 g dose (ADA 2026/2027 Section 6 full text still not opened; see verification/v2-diabetes.md).`

5. **File:** research/areas/05-clinical-conditions-symptoms.md (table row F4)
   - Old: `| F4 | SGLT2 inhibitor plus ketogenic/very low-carb diet = euglycaemic DKA risk | Block very low-carb plans unless the clinician confirms | People on gliflozins | **C**: case reports/series and mechanism (euDKA after as little as 1 week of keto on an SGLT2 inhibitor in one case); regulatory warnings not retrieved | [R44][R44b] |`
   - New: `| F4 | SGLT2 inhibitor plus ketogenic/very low-carb diet = euglycaemic DKA risk. ADA also lists prolonged fasting, dehydration, excess alcohol and large insulin reductions as risk factors; up to one-third of SGLT2i DKA cases have glucose <200 mg/dL | Block very low-carb plans (ADA: "should be avoided"). Warn on prolonged fasting days and heavy alcohol | People on gliflozins | **B**: ADA Standards 2026 Section 9 and 2027 Section 9 recommendation (wording from search snippets; full text not opened); underlying evidence is case reports/series, pharmacovigilance and mechanism. EMA SmPC wording not opened | [R44][R44b][ADA 2027 S9, DOI 10.2337/dc27-S009] |`

6. **File:** research/areas/05-clinical-conditions-symptoms.md (Rules list, rule 3)
   - Old: `3. IF the user selects very low-carb (<50 g/day) AND takes an SGLT2 inhibitor, THEN block it and say "Ask your doctor first. This combination can cause ketoacidosis" [R44].`
   - New: `3. IF the user selects very low-carb (<50 g/day) or ketogenic AND takes an SGLT2 inhibitor, THEN block it and say "Ask your doctor first. This combination can cause ketoacidosis" [R44][ADA 2026/2027 S9]. IF an SGLT2i user plans a prolonged fast (strict fast day, Ramadan, extended TRE) or logs heavy alcohol, THEN show a ketoacidosis warning and "ask your doctor about your medicine on fasting days" [ADA 2027 S9].`

7. **File:** research/gaps-and-crosscutting.md (§2.1)
   - Old: `  - SGLT2 inhibitors plus low-carb diet, long exercise, heat or dehydration can cause euglycaemic DKA. Low-carb or "train low" plans must be blocked for SGLT2i users. Hydration warnings in heat should mention it.`
   - New: `  - SGLT2 inhibitors plus very low-carb/ketogenic eating, prolonged fasting, dehydration, excess alcohol or large insulin reductions can cause (often euglycaemic) DKA (ADA Standards 2027 Section 9, by snippet). Long exercise and heat are not named by ADA; they count through dehydration (grade C). Low-carb or "train low" plans must be blocked for SGLT2i users. Hydration warnings in heat should mention it.`

8. **File:** research/areas/05-clinical-conditions-symptoms.md (Unverified list, Riddell bullet)
   - Old: `- Riddell 2017 T1D exercise consensus: pre-exercise glucose start ranges (e.g. 7–10 mmol/L "OK to start", <5 mmol/L "eat first", >15 mmol/L check ketones) and in-exercise carbohydrate g/h. Secondary news reports gave 0.5 g/kg/h or up to 60 g/h, plus 20% basal insulin reduction overnight; these varied between reports [R18 only abstract retrieved].`
   - New: `- Riddell 2017 full text still not opened. Its framework is confirmed in the ISPAD 2022 Exercise chapter (PMID 36537529, full text): exercise range 5.0–15.0 mmol/L; pre-exercise target 7.0–10.0 mmol/L; <3.9 mmol/L treat and delay until >4.9; <3.0 do not start; >15 mmol/L check ketones (0.6–1.4 postpone and correct; ≥1.5 exercise contraindicated); carbohydrate 0.3–0.5 g/kg/h with only basal insulin active, 0.5–1.0 g/kg/h with high bolus insulin; overnight basal −20% (adults MDI). Riddell (snippets): <5 mmol/L take 10–20 g glucose and delay; about 30–60 g/h for 60–150 min with low insulin. Display as education only; the diabetes team sets the numbers.`

9. **File:** research/areas/05-clinical-conditions-symptoms.md (table row A11)
   - Old: `| A11 | Exercise in T1D: plan carbohydrate and insulin adjustment around exercise, use CGM where available | Specific glucose start ranges and g/h: see Unverified. EASD/ISPAD 2020 position statement gives CGM-based guidance | T1D | **C**: consensus | [R18][R17b] |`
   - New: `| A11 | Exercise in T1D: plan carbohydrate and insulin adjustment around exercise, use CGM where available | Education only (clinician sets personal numbers): pre-exercise target 7–10 mmol/L; do not start <3.0 mmol/L; >15 mmol/L check ketones, no exercise if ketones ≥1.5 mmol/L; carbohydrate 0.3–0.5 g/kg/h (basal insulin only) to 0.5–1.0 g/kg/h (high bolus insulin); avoid alcohol around exercise | T1D | **C**: consensus (ISPAD 2022 tables evidence level D; small adult studies) | [R18][R17b][ISPAD-exercise 2022, PMID 36537529] |`

10. **File:** research/areas/05-clinical-conditions-symptoms.md (references; add after [R18])
    - Old: `25. [R18] Riddell MC, et al. Exercise management in type 1 diabetes: a consensus statement. Lancet Diabetes Endocrinol 2017. PMID 28126459. DOI 10.1016/S2213-8587(17)30014-1.`
    - New: `25. [R18] Riddell MC, et al. Exercise management in type 1 diabetes: a consensus statement. Lancet Diabetes Endocrinol 2017;5(5):377-390. PMID 28126459. DOI 10.1016/S2213-8587(17)30014-1. (Correction: PMID 28291677.)
25b. [ISPAD-exercise 2022] Adolfsson P, et al. ISPAD Clinical Practice Consensus Guidelines 2022: Exercise in children and adolescents with diabetes. Pediatr Diabetes 2022. PMID 36537529. PMC10107219. DOI 10.1111/pedi.13452.
25c. [ISPAD-hypo 2022] Abraham MB, et al. ISPAD Clinical Practice Consensus Guidelines 2022: Assessment and management of hypoglycemia in children and adolescents with diabetes. Pediatr Diabetes 2022. PMID 36537534. PMC10107518. DOI 10.1111/pedi.13443.
25d. [ADA 2027] American Diabetes Association Professional Practice Committee. Standards of Care in Diabetes—2027. Diabetes Care 2027;50(Suppl 1). Section 6 PMID 43183007 (DOI 10.2337/dc27-S006); Section 9 PMID 43183012 (DOI 10.2337/dc27-S009).`

11. **File:** research/README.md (verification-sprint note) and research/areas/05-clinical-conditions-symptoms.md (rule-pack note "ADA updates every January [R1]")
    - Add after the existing sentence `ADA updates every January [R1], so ADA rules need an annual review job.` the sentence: ` The 2027 Standards (Diabetes Care 2027;50 Suppl 1) are already published; ADA-based rules (A1–A11, F4) cite 2026 and should be re-checked against 2027.`

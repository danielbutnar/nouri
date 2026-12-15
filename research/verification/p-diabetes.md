# Primary-source pass: diabetes family (p-diabetes)

Checked 2026-12-15. Scope: every claim in verification/v2-diabetes.md, areas/05, areas/10, areas/02 and README.md that rests on a search snippet or web summary, or is marked unverified or cannot-open, and that belongs to the diabetes family. The family covers the ADA Standards of Care (Sections 5, 6, 9, 14, 15), ISPAD 2022, Riddell 2017 and the ADA/EASD consensus reports on SGLT2 inhibitors and DKA. No other file was edited. Git was not touched.

## Access log

| Source | Result this pass |
|---|---|
| ADA Standards of Care 2027, Diabetes Care 2027;50(Suppl 1). PubMed metadata gives the page ranges: S5 PMID 43183009 (S95–S143), S6 PMID 43183007 (S144–S171), S9 PMID 43183012 (S209–S246), S14 PMID 43183013 (S334–S361), S15 PMID 43183005 (S362–S382), Summary of Revisions PMID 43183010 (S6–S11) | **STILL CANNOT OPEN.** diabetesjournals.org returns HTTP 403 with a Cloudflare "Just a moment..." challenge page. I did not try to get around the challenge. WebFetch cannot resolve the host. None of the 2027 sections has a PMCID (PubMed ID converter, 2026-12-15). The 2026 S6 (PMC12690178) has a PMC record, but the PubMed full-text tool says "PMC sent no full text". |
| ADA/EASD 2022 T2D consensus (Diabetes Care version, PMC10008140) | No XML from PMC. **Superseded:** see the next row. |
| **ADA/EASD "Management of type 2 diabetes, 2026" consensus.** Davies MJ, et al. Diabetologia 2027;70(1):60–116 (epub 2026-10-02). PMID 42825923, PMC13830398, DOI 10.1007/s00125-026-06855-7. A correction (PMID 42955083) also exists. | **OPENED, full text** (PMC via the PubMed tool). Supersedes the 2022 consensus. |
| **ADA/EASD "Management of type 1 diabetes in adults", updated 2026 consensus.** Holt RIG, et al. Diabetologia (PMID 42747450, PMC13830583, DOI 10.1007/s00125-026-06833-z). Also Diabetes Care 2026;49(12):2124–2165 (PMID 42742157, DOI 10.2337/dci26-0122). Correction PMID 42814152 concerns C-peptide units only. | **OPENED, full text** (Diabetologia version). Supersedes the 2021 report (PMC8481000). I also opened the 2021 report for comparison. |
| **Hyperglycaemic crises in adults with diabetes: a consensus report** (ADA, EASD, JBDS, AACE, DTS). Umpierrez GE, et al. Diabetologia 2024. PMID 38907161, PMC11343900, DOI 10.1007/s00125-024-06183-8 | **OPENED, full text.** |
| **EASD/ISPAD 2025 position statement on AID around physical activity.** Moser O, …, Riddell MC. Diabetologia 2025;68(2):255–280. PMID 39653802, PMC11732933, DOI 10.1007/s00125-024-06308-z | **OPENED, full text.** Covers children, adolescents and adults. It partly supersedes Moser 2020 [R17b] for AID users. |
| ADA 2016 Physical Activity position statement (PMC6908414) | **STILL CANNOT OPEN** (no XML from PMC). |
| Riddell 2017, Lancet Diabetes Endocrinol 5:377–390 (PMID 28126459) | **STILL CANNOT OPEN.** No PMC copy. PubMed has the abstract only. Unofficial copies are on hosts that are not allowed. PubMed lists no newer Riddell-led adult T1D exercise consensus. The ADA/EASD 2026 T1D report still refers readers to "the consensus statement for management of exercise in type 1 diabetes" [its ref 105] for detailed numbers. |
| ISPAD 2022 Exercise (PMC10107219) and Hypoglycaemia (PMC10107518) chapters | Opened in full in v2. Not re-opened. **Supersession check:** the ISPAD 2024 cycle (Horm Res Paediatr 2024;97(6)) updated glycaemic targets, T2D in youth, insulin/adjuncts, insulin delivery, glucose monitoring and staging. The **exercise and hypoglycaemia chapters were not reissued in 2024**, so the 2022 versions stand. A 2026 cycle has been announced (PMID 41362170). |
| ADA HCP hypoglycaemia PDFs on professional.diabetes.org [R16] | **STILL CANNOT OPEN** (host not allowed). They are now not needed for the dose: see Claim 2. |
| Moser 2020 EASD/ISPAD CGM-exercise statement [R17b] (PMID 33047169) | No PMC copy. **STILL CANNOT OPEN.** |

---

## Claim-by-claim results

### Claim 1: Hypoglycaemia levels (05 A9; 05 Rule 6; 05 red flags; README hard rule 3; v2 Item 1 "ADA by snippet")
**CONFIRMED from an ADA-authored full text.** ADA/EASD T1D consensus 2026 (PMC13830583), section "Hypoglycaemia":
> "Level 1: plasma or interstitial glucose concentrations <3.9 mmol/l (<70 mg/dl) and ≥3.0 mmol/l (≥54 mg/dl). This is an alert threshold at which people on insulin should take action."
> "Level 2: plasma or interstitial glucose concentrations <3.0 mmol/l (<54 mg/dl). Level 2 hypoglycaemia is considered clinically important hypoglycaemia."
> "Level 3: hypoglycaemia characterised by an altered mental state and/or physical status needing the intervention of a third party for recovery. Level 3 hypoglycaemia is also called severe hypoglycaemia."

The 2021 report (PMC8481000) has the same wording. The v2 correction is now confirmed against ADA wording, not only ISPAD: Level 3 has no glucose threshold, and Level 2 is "clinically important", not "severe". The ADA Standards 2027 S6 itself is still not opened.

### Claim 2: "15–20 g glucose" dose (05 A9, 05 Rule 5, README hard rule 3, 05 Unverified/Verified notes, v2 Item 2)
**CORRECTED.** ADA/EASD T1D consensus 2026 (PMC13830583), "Treatment of hypoglycaemia":
> "The standard recommendation for correcting level 1 or level 2 hypoglycaemia is the oral intake of approximately 15 g of glucose or equivalent simple carbohydrate when the capillary or interstitial blood glucose concentration is <3.9 mmol/l (<70 mg/dl). This should be repeated every 15 min until any symptoms have resolved and the blood glucose level is >3.9 mmol/l (>70 mg/dl). ... Less glucose (5–10 g) may be needed to correct hypoglycaemia while using AID, because the delivery system should have already reduced or stopped basal insulin delivery, and because over-correction may trigger additional insulin delivery."
> "When there is a reduced level of consciousness, oral glucose intake is contraindicated because of the risk of aspiration. Instead, caregivers or bystanders should administer glucagon ..."
> "After the acute symptoms have resolved, a further 20 g of carbohydrate as part of a snack or meal may need to be ingested if there is still significant insulin on board or if exercise was the cause of the hypoglycaemic episode."

The 2021 report said "approximately 15 g" and added: "A larger amount of glucose may be needed if glucose levels are below 3.0 mmol/l (54 mg/dl)." The 2026 report drops that sentence and changes the AID amount from 5–15 g to 5–10 g.

Corrections:
- The current ADA-endorsed adult figure is **about 15 g**, repeated every 15 min until glucose is above 70 mg/dL. The figure "15–20 g" comes from older ADA Standards wording (up to 2024, seen only by snippet). ISPAD's adult background data use 20 g.
- AID (closed-loop) users may need only 5–10 g.
- The follow-up "meal or snack" is conditional in the source: a further ~20 g as a snack or meal **if** significant insulin is on board or exercise caused the episode.
- Grade: the dose can return to **A/B (consensus, ADA/EASD 2026 full text)**. Use B to stay consistent with the file scale, since this is expert consensus.

### Claim 3: Hyperglycaemic-crisis / DKA thresholds and sick-day rules (05 red flag line "ADA hyperglycaemic-crisis thresholds: see Unverified"; 05 Unverified "ADA hyperglycaemic crisis / DKA thresholds and sick-day rules")
**Now verifiable: CONFIRMED and filled in** from the 2024 ADA/EASD/JBDS/AACE/DTS consensus (PMC11343900), Section 3 and Table 2:
> "we have defined hyperglycaemia as a diagnostic criterion for DKA from >13.9 mmol/l (250 mg/dl) to either a glucose value of ≥11.1 mmol/l (200 mg/dl) or a prior history of diabetes irrespective of the presenting glucose value."

Table 2 gives "β-Hydroxybutyrate 3.0–6.0 mmol/l" (mild or moderate) and "pH >7.25 to <7.30 or bicarbonate 15–18 mmol/l" for mild DKA. Resolution: "plasma ketone <0.6 mmol/l and venous pH ≥7.3 or bicarbonate ≥18 mmol/l".

The T1D 2026 consensus says that DKA prevention "include[s] diabetes self-management education and support and awareness of sick-day advice, including intensified glucose and ketone monitoring".

App implication: these are diagnostic criteria for clinicians. Nouri should use them only to explain why it escalates (symptoms on an SGLT2i → seek care). It should not ask users to self-diagnose DKA.

### Claim 4: SGLT2i DKA risk factors, "up to one-third euglycaemic", incidence (05 F4, 05 Rule 3, 05 Unverified euDKA line, README hard rule 5, gaps §2.1, v2 Item 6 "ADA 2027 S9 snippet")
**CONFIRMED** from full texts, which replace the snippets:
- Hyperglycaemic crises consensus 2024 (PMC11343900), Section 1: "Risk factors for DKA in individuals with type 2 diabetes treated with SGLT2 inhibitors include very-low-carbohydrate diets and prolonged fasting, dehydration, excessive alcohol intake and the presence of autoimmunity, in addition to typical precipitating factors". Also: "in one series, 35% of people treated with SGLT2 inhibitors presenting with DKA had glucose levels <11.1 mmol/l (200 mg/dl) ... in another series, 71% ... ≤13.9 mmol/l (250 mg/dl)". Also: "estimated incidence of 0.6–4.9 events per 1000 patient-years". Table 4 (SGLT2 inhibitor row): "May be spontaneous or preceded by insulin dose reduction or insulin omission, prolonged fasting or acute illness. • May be prevented using specific 'sick day rules.'"
- ADA/EASD T1D 2026 (PMC13830583): "About a third of cases of DKA in the setting of SGLT inhibitor use are euglycaemic DKA, suggesting that glucose monitoring alone is insufficient for detection". It also says "Very-low-carbohydrate (ketogenic) diets raise ongoing concerns, including ... the potential for relative insulin deficiency leading to DKA".
- ADA/EASD T2D 2026 (PMC13830398): "Guidelines suggest that risk may be mitigated with education and guidance, including education on signs and symptoms of DKA, and temporary discontinuation of the medication in clinical situations that predispose to DKA (e.g. prolonged fasting or carbohydrate restriction, surgery, acute illness, infection, insulin omission or dose reduction)". The ketogenic-diet section says these diets should "consider medication adjustment to mitigate both risk of hypoglycaemia and ketoacidosis risk, particularly with concomitant SGLT2 inhibitor use". Table 1, SGLT2 inhibitors: "discontinue before scheduled surgery (e.g. 3–4 days), during critical illness or during prolonged fasting".

Verdict on each part:
- Risk factors (very low-carb, prolonged fasting, dehydration, alcohol, insulin reduction): CONFIRMED.
- "Up to one-third <200 mg/dL": CONFIRMED (35% in one series; "about a third").
- The ADA Standards S9 phrase "should be avoided" is **still snippet-only**. The ADA-co-authored consensus documents frame the action as clinician-led medication adjustment or temporary discontinuation, not only diet avoidance. The block plus "ask your doctor" remains appropriate. Grade B stands, now on full-text consensus.
- Surgery: "3–4 days" in ADA/EASD 2026 is consistent with the v2 snippet of ADA S16 ("3 days, 4 for ertugliflozin"). CONFIRMED in substance.
- Ramadan snippet in v2 Item 6 ("no dose change of SGLT2 inhibitors is advised during fasting"): not verifiable from ADA. ADA/EASD 2026 advises discontinuation "during prolonged fasting", and "prolonged" is not defined. The existing 05 Rule 3 wording ("ask your doctor about your medicine on fasting days") is the safe position. Keep it.
- "Long exercise" or "heat" as named risk factors: still NOT FOUND in any opened source. They count only through dehydration. No change.

### Claim 5: "Metformin alone has low hypoglycaemia risk; insulin and sulfonylureas need changes around exercise" (gaps §2.1 and gaps Unverified; v2 Item 5 CANNOT OPEN)
**CONFIRMED (first half); partly confirmed (second half).** ADA/EASD T2D 2026 (PMC13830398), Table 1 "Hypoglycaemia" column: Metformin "No"; SGLT2 inhibitors "No"; GLP-1 RAs "No"; Sulfonylureas (second-generation) "Yes"; Insulin "Yes". The text says metformin has "minimal hypoglycaemia risk when used as monotherapy". On exercise: "Gradual increases in activity volume and intensity generally do not require medical clearance, though additional assessment may be warranted for individuals with advanced microvascular complications, unstable heart failure, insulin use or a history of hypoglycaemia." The specific "dose and carbohydrate changes around exercise" for insulin or SU is not stated verbatim. It remains standard practice, grade C. ADA 2016 PA statement: STILL CANNOT OPEN.

### Claim 6: Riddell 2017 exercise numbers (05 A11, 05 Unverified Riddell bullet, README item 2, gaps Unverified)
**STILL CANNOT OPEN (Riddell itself).** Extra corroboration from a newer full text: EASD/ISPAD 2025 AID position statement (PMC11732933; adults and youth; Riddell is a co-author), Table "general considerations":
> "Optimise the type of CHO that works best for an individual to maintain glucose levels between 7.0 and 10.0 mmol/l ... (consensus D) • Consume CHO in small amounts (10–20 g) just before PA if sensor glucose is <7.0 mmol/l before unplanned PA, or as needed during PA (e.g. every 30 min)"
> "Have a blood ketone meter (or urine ketone strips) available if the PA is prolonged or intense [4] (D)"
> "If glucose >15.0 mmol/l (and symptoms of DKA exist), check infusion site ... and test for ketones"

So the 7–10 mmol/L target, the 10–20 g pre-exercise carbohydrate and the >15 mmol/L ketone check are now **CONFIRMED in an adult-inclusive 2025 consensus (AID users)**. The Riddell-only snippet figure "30–60 g/h for 60–150 min" stays unverified. The ISPAD 2022 g/kg/h figures stand.

### Claim 7: ADA Standards Section 5 nutrition items (05 A2–A8 via [R2] Evert 2019; 05 Unverified "Section 5 and Section 6 exact wording")
**STILL CANNOT OPEN** (ADA 2027 S5, PMID 43183009). The R2 consensus was read in full in an earlier round and was not re-opened. Partial support from ADA/EASD T2D 2026: "There is no single dietary pattern appropriate for all people living with type 2 diabetes; multiple dietary approaches, particularly the Mediterranean diet and low-carbohydrate diet, and potentially ketogenic diet and intermittent fasting strategies, can be effective when they are structured, sustainable and aligned with the individual's circumstances". It also says intermittent fasting is "relatively safe and effective in people with type 2 diabetes, though caution in the setting of specific glucose-lowering medications, such as insulin, is required". This agrees with the files' approach. Newer guidance in ADA/EASD T1D 2026: "Low-carbohydrate and very-low-carbohydrate eating patterns may be used safely with appropriate education and monitoring". Nouri's block applies only to SGLT2i users, so this does not conflict.

### Claim 8: ADA Standards Section 15 (pregnancy) targets (10 Unverified; 10 [R27])
**STILL CANNOT OPEN.** Superseding version: ADA Standards 2027 S15 is now published (Diabetes Care 2027;50(Suppl 1):S362–S382, PMID 43183005, DOI 10.2337/dc27-S015). Area 10 still cites only 2026 S15. The third-party summary values (<95 / <140 / <120 mg/dL) remain unverified from ADA. They match the Endocrine Society/ESE 2025 values that area 10 already holds [10 R2].

### Claim 9: ADA Standards Section 14 (children)
No claim in the in-scope files cites Section 14. Nothing to check. 2027 S14 = PMID 43183013 (S334–S361), not opened.

### Claim 10: Superseded citations (05 [R1] ADA 2026; 05 [R17b] Moser 2020; v2 citations of ADA/EASD 2022 and the T1D 2021 report)
**CORRECTED (versioning):**
- ADA Standards 2027 replaces 2026. The 2027 S6 page range is S144–S171; v2 quotes the 2026 S6 range S132–S149.
- ADA/EASD T2D 2026 replaces 2022.
- ADA/EASD T1D 2026 replaces 2021.
- EASD/ISPAD AID-exercise 2025 adds to Moser 2020 for AID users.
- ISPAD 2022 exercise and hypoglycaemia chapters are still current (no 2024 reissue).

### Claim 11: area 02 diabetes mentions
02 line 162 only defers to the diabetes area file and the doctor. No snippet-based diabetes claim was found in 02. Nothing to change.

---

## Tally
- Confirmed: 9. These are: hypoglycaemia levels; Level 3 definition and glucagon for reduced consciousness; DKA diagnostic thresholds and sick-day advice; SGLT2i risk factors; "about one-third" euglycaemic; SGLT2i DKA incidence 0.6–4.9/1,000 patient-years; surgery stop of 3–4 days; metformin low hypoglycaemia risk; Riddell-framework numbers (7–10 mmol/L, 10–20 g, >15 check ketones) via EASD/ISPAD 2025.
- Corrected: 4. These are: the 15–20 g dose becomes about 15 g, with 5–10 g on AID and a conditional 20 g follow-up snack; the grade for the dose; superseded citations (ADA 2027, ADA/EASD 2026 T1D and T2D); 2027 S15 now published.
- Still cannot open: 6. These are: ADA Standards 2027 S5, S6, S9, S15 (plus S14, which no claim uses); the ADA S9 phrase "should be avoided"; Riddell 2017; ADA 2016 PA statement; Moser 2020; ADA HCP PDFs [R16].

---

## Corrections to apply

1. **File:** research/areas/05-clinical-conditions-symptoms.md (table row A9)
   - Old: `Treat with about 15–20 g glucose (ADA lay material: 15 g) and recheck after 15 min. Repeat if still low, then eat a meal or snack | Anyone on insulin or a sulfonylurea | **A** for level definitions (ADA; ISPAD 2022 Table 1, full text verified 2026-12-15); **B** for the 15–20 g dose (ADA 2026/2027 Section 6 full text not opened; ADA rec historically graded E) | [R16][R17][ISPAD-hypo 2022, PMID 36537534] |`
   - New: `Treat with about 15 g glucose (5–10 g if using an automated insulin delivery system) and recheck after 15 min. Repeat every 15 min until above 70 mg/dL (3.9 mmol/L). If insulin is still active or exercise caused the low, have a further ~20 g carbohydrate as a snack or meal. If consciousness is reduced: no food or drink; glucagon given by another person | Anyone on insulin or a sulfonylurea | **A** for level definitions (ADA/EASD T1D consensus 2026 and ISPAD 2022, full texts); **B** for the ~15 g dose (ADA/EASD T1D consensus 2026, full text verified 2026-12-15; expert consensus). ADA Standards 2027 Section 6 full text not opened | [R16][R17][ISPAD-hypo 2022, PMID 36537534][ADA/EASD T1D 2026, PMID 42747450] |`

2. **File:** research/areas/05-clinical-conditions-symptoms.md (Rules list, rule 5)
   - Old: `5. IF on insulin or a sulfonylurea AND logs glucose <70 mg/dL (3.9 mmol/L), THEN show "Take 15–20 g fast glucose, recheck in 15 min, repeat if still low, then have a meal or snack" [R16][R17].`
   - New: `5. IF on insulin or a sulfonylurea AND logs glucose <70 mg/dL (3.9 mmol/L), THEN show "Take about 15 g fast glucose (less, 5–10 g, if your pump adjusts insulin automatically), recheck in 15 min, repeat until above 70 mg/dL. If insulin is still active or exercise caused it, then have a snack or meal" [R16][R17][ADA/EASD T1D 2026].`

3. **File:** research/README.md (hard rule 3)
   - Old: `Grade A for the level definitions (ISPAD 2022 full text; ADA by snippet); B for the 15–20 g dose (ADA 2026/2027 Section 6 full text still not opened; see verification/v2-diabetes.md).`
   - New: `Grade A for the level definitions (ADA/EASD T1D consensus 2026 and ISPAD 2022, full texts); B for the dose, which is about 15 g (5–10 g on automated insulin delivery) per the ADA/EASD T1D consensus 2026 full text (verification/p-diabetes.md). ADA Standards 2027 Section 6 full text still not opened.`

4. **File:** research/areas/05-clinical-conditions-symptoms.md (table row F4)
   - Old: `| Block very low-carb plans (ADA: "should be avoided"). Warn on prolonged fasting days and heavy alcohol | People on gliflozins | **B**: ADA Standards 2026 Section 9 and 2027 Section 9 recommendation (wording from search snippets; full text not opened); underlying evidence is case reports/series, pharmacovigilance and mechanism. EMA SmPC wording not opened | [R44][R44b][ADA 2027 S9, DOI 10.2337/dc27-S009] |`
   - New: `| Block very low-carb plans (ADA Standards S9, by snippet: "should be avoided"). Warn on prolonged fasting days and heavy alcohol; consensus advice is that the doctor may pause the SGLT2 inhibitor during prolonged fasting or carbohydrate restriction | People on gliflozins | **B**: risk factors and the "about a third euglycaemic" figure verified in full text (ADA/EASD/JBDS/AACE/DTS hyperglycaemic-crises consensus 2024, PMID 38907161; ADA/EASD T1D 2026, PMID 42747450; ADA/EASD T2D 2026, PMID 42825923); ADA Standards 2027 S9 wording still snippet-only; underlying evidence is case series, pharmacovigilance and mechanism | [R44][R44b][ADA 2027 S9, DOI 10.2337/dc27-S009][Crises 2024][ADA/EASD T2D 2026] |`

5. **File:** research/areas/05-clinical-conditions-symptoms.md (red flags)
   - Old: `(ADA hyperglycaemic-crisis thresholds: see Unverified.)`
   - New: `(Clinician criteria, for context only: DKA = glucose ≥200 mg/dL (11.1 mmol/L) or known diabetes at any glucose, plus blood ketones ≥3.0 mmol/L and acidosis; ADA/EASD/JBDS/AACE/DTS consensus 2024, PMID 38907161. Nouri does not diagnose; it escalates on symptoms.)`

6. **File:** research/areas/05-clinical-conditions-symptoms.md (Unverified list)
   - Old: `- ADA hyperglycaemic crisis / DKA thresholds and sick-day rules.`
   - New: `- Sick-day rule details (which medicines to pause and when) beyond the consensus statement that SGLT2 inhibitors may be paused for prolonged fasting, acute illness or surgery (3–4 days before). DKA thresholds are now verified (hyperglycaemic-crises consensus 2024, full text; verification/p-diabetes.md).`

7. **File:** research/areas/05-clinical-conditions-symptoms.md (Unverified list)
   - Old: `- ADA Standards 2026/2027 Section 5 and Section 6 exact wording (full text not opened; the 2027 Standards are now published). Hypoglycaemia level definitions are verified via ISPAD 2022 full text (verification/v2); the 15–20 g dose is not verbatim in ADA (lay material: 15 g) [R16][R17].`
   - New: `- ADA Standards 2027 Section 5, 6 and 9 exact wording (full text not opened: diabetesjournals.org returns a Cloudflare challenge and PMC has no copy). Hypoglycaemia levels and the ~15 g / 15-min treatment are verified in the ADA/EASD T1D consensus 2026 full text (verification/p-diabetes.md); "15–20 g" was older ADA Standards wording [R16][R17].`

8. **File:** research/areas/05-clinical-conditions-symptoms.md (Unverified list)
   - Old: `- Euglycaemic DKA: frequency (ADA 2027 Section 9 by snippet: up to one-third of SGLT2i DKA cases have glucose <200 mg/dL). EU SmPC 4.4 and US label wording seen only as search extracts (verification/v2, v4) [R44].`
   - New: `- EU SmPC 4.4 and US label wording for SGLT2i ketoacidosis seen only as search extracts (verification/v2, v4) [R44]. (Euglycaemic DKA frequency is now verified: about a third of SGLT2i DKA cases, 35% <200 mg/dL in one series; hyperglycaemic-crises consensus 2024 and ADA/EASD T1D 2026, full texts.)`

9. **File:** research/areas/05-clinical-conditions-symptoms.md (verified notes)
   - Old: `The ADA 2026/2027 Section 6 full text is still not opened, and the 15–20 g adult dose is not verbatim in ADA.`
   - New: `The ADA/EASD T1D consensus 2026 full text (PMID 42747450) confirms the levels verbatim and gives "approximately 15 g", repeated every 15 min (5–10 g on AID). The ADA Standards 2027 Section 6 full text is still not opened.`

10. **File:** research/areas/05-clinical-conditions-symptoms.md (Unverified list, Riddell bullet)
    - Old: `Riddell (snippets): <5 mmol/L take 10–20 g glucose and delay; about 30–60 g/h for 60–150 min with low insulin. Display as education only; the diabetes team sets the numbers.`
    - New: `EASD/ISPAD 2025 AID-exercise position statement (PMID 39653802, full text, adults and youth) confirms the 7.0–10.0 mmol/L exercise target, 10–20 g carbohydrate before unplanned activity if <7.0 mmol/L, and a ketone check if >15.0 mmol/L. Riddell-only snippet still unverified: about 30–60 g/h for 60–150 min with low insulin. Display as education only; the diabetes team sets the numbers.`

11. **File:** research/areas/05-clinical-conditions-symptoms.md (references; add after [R44b])
    - Old: `59b. [R44b] Mistry S, Eschler DC. Euglycemic diabetic ketoacidosis caused by SGLT2 inhibitors and a ketogenic diet: a case series and review of literature. AACE Clin Case Rep 2021;7:17–19. PMID 33851013. DOI 10.1016/j.aace.2020.11.009.`
    - New: `59b. [R44b] Mistry S, Eschler DC. Euglycemic diabetic ketoacidosis caused by SGLT2 inhibitors and a ketogenic diet: a case series and review of literature. AACE Clin Case Rep 2021;7:17–19. PMID 33851013. DOI 10.1016/j.aace.2020.11.009.
59c. [Crises 2024] Umpierrez GE, et al. Hyperglycaemic crises in adults with diabetes: a consensus report (ADA, EASD, JBDS, AACE, DTS). Diabetologia 2024. PMID 38907161. PMC11343900. DOI 10.1007/s00125-024-06183-8 (full text read).
59d. [ADA/EASD T1D 2026] Holt RIG, et al. The management of type 1 diabetes in adults. The updated 2026 consensus report by the ADA and EASD. Diabetologia 2026, PMID 42747450, PMC13830583, DOI 10.1007/s00125-026-06833-z (full text read); also Diabetes Care 2026;49(12):2124–2165, PMID 42742157. Supersedes the 2021 report.
59e. [ADA/EASD T2D 2026] Davies MJ, et al. Management of type 2 diabetes, 2026. A consensus report by the ADA and EASD. Diabetologia 2027;70(1):60–116. PMID 42825923. PMC13830398. DOI 10.1007/s00125-026-06855-7 (full text read). Supersedes the 2022 consensus.
59f. [AID-exercise 2025] Moser O, et al. The use of automated insulin delivery around physical activity and exercise in type 1 diabetes: EASD/ISPAD position statement. Diabetologia 2025;68(2):255–280. PMID 39653802. PMC11732933. DOI 10.1007/s00125-024-06308-z (full text read).`

12. **File:** research/README.md (hard rule 5)
    - Old: `Grade B for the ketogenic block (US Jardiance label names "ketogenic diet"; ADA "should be avoided").`
    - New: `Grade B for the ketogenic block (US Jardiance label names "ketogenic diet"; ADA Standards S9 "should be avoided", snippet only; the full-text ADA/EASD/JBDS/AACE/DTS consensus 2024 names very-low-carbohydrate diets, prolonged fasting, dehydration and excessive alcohol as risk factors, and ADA/EASD 2026 advises pausing SGLT2 inhibitors during prolonged fasting or carbohydrate restriction; verification/p-diabetes.md).`

13. **File:** research/README.md (verification-sprint item 2)
    - Old: `Still unverified: ADA 2026/2027 Section 6 and 9 full text, the 15-20 g adult dose (graded B), Riddell full text.`
    - New: `Primary pass (verification/p-diabetes.md): hypoglycaemia levels and dose verified in the ADA/EASD T1D consensus 2026 full text; the dose is about 15 g (5–10 g on AID), not 15–20 g. SGLT2i DKA risk factors verified in the 2024 hyperglycaemic-crises consensus. Still unverified: ADA Standards 2027 Section 5/6/9/15 full text (Cloudflare block, no PMC copy) and Riddell 2017 full text.`

14. **File:** research/gaps-and-crosscutting.md (§2.1)
    - Old: `(ADA Standards 2027 Section 9, by snippet)`
    - New: `(hyperglycaemic-crises consensus 2024 and ADA/EASD 2026, full texts; ADA Standards 2027 Section 9 by snippet)`

15. **File:** research/gaps-and-crosscutting.md (Unverified list)
    - Old: `- Metformin alone has low hypoglycaemia risk (not retrieved here).`
    - New: `- (Resolved) Metformin alone has low hypoglycaemia risk: ADA/EASD T2D consensus 2026 Table 1 (hypoglycaemia "No" for metformin; "Yes" for sulfonylureas and insulin), PMID 42825923, full text. Exercise dose changes for insulin/SU remain grade C (not stated verbatim).`

16. **File:** research/areas/10-pregnancy-diabetes-vegan-refeeding-stones.md (Unverified, ADA Section 15 entry)
    - Old: `- **ADA Standards of Care 2026, Section 15** (PMID 41358885, PMC12690181): a PMC record exists, but the PMC API returns no full text (publisher restriction), and diabetesjournals.org and pmc.ncbi.nlm.nih.gov were blocked again at the 2026-12-15 fact-check.`
    - New: `- **ADA Standards of Care 2026, Section 15** (PMID 41358885, PMC12690181), superseded by **2027 Section 15** (Diabetes Care 2027;50(Suppl 1):S362–S382, PMID 43183005, DOI 10.2337/dc27-S015; no PMC copy): a PMC record exists for 2026, but the PMC API returns no full text (publisher restriction), and diabetesjournals.org returned a Cloudflare challenge (HTTP 403) at the 2026-12-15 primary pass.`

17. **File:** research/verification/v2-diabetes.md (Item 2 verdict)
    - Old: `The "15–20 g" adult dose is **PLAUSIBLE but not verbatim-confirmed for 2026/2027**.`
    - New: `The "15–20 g" adult dose is **CORRECTED by verification/p-diabetes.md**: the ADA/EASD T1D consensus 2026 (full text) gives "approximately 15 g", repeated every 15 min (5–10 g on AID).`

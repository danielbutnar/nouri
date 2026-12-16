# V1: Kidney checks (KDIGO 2024 CKD, KDIGO 2022 diabetes in CKD, KDIGO 2025 ADPKD, EAU urolithiasis)

Verification date: 2026-12-15.

## How this was checked, and what could not be opened

- **Direct fetches failed.** Every guideline host returned DNS failure because the session's network allowlist blocks it: kdigo.org, www.kidney-international.org, www.nephjc.com, www.guidelinecentral.com, uroweb.org, d56bochluxqnz.cloudfront.net (EAU PDFs) and eprints.whiterose.ac.uk. **No primary guideline PDF or journal full text was opened directly.** To open them, these hosts must be added to the session's network settings.
- **PubMed:** I checked metadata for KDIGO 2024 CKD (PMID 38490803; no abstract, no PMC copy), the KDIGO 2025 ADPKD executive summary (PMID 39848746; abstract only, no numbers), the KDIGO 2024 Annals synopsis (PMID 40063957; abstract has no diet numbers) and the EAU 2024 metabolic update (Skolarikos, Eur Urol 2024;86(4):343-363, PMID 39069389, DOI 10.1016/j.eururo.2024.05.029; no PMC copy). From the abstract: "Patients should be given general instructions on how to prevent recurrence, including adequate fluid and calcium intake, and low consumption of sodium and protein."
- **WebSearch (search-engine index of the primary PDFs):** Searches against the KDIGO and EAU PDFs returned the recommendation text as index extracts. Below, a quote marked **[index extract]** is the recommendation wording as the search engine returned it from the named primary document. It is near-verbatim, but I did not see it on the page myself, and the page numbers could not be read. Treat these as **confirmed from a secondary channel**. They are good enough to set wording and grades, but someone should re-read the primary page before release.
- Verdict labels: CONFIRMED (index extract of the primary agrees with the claim), CORRECTED, NOT FOUND, CANNOT OPEN.

---

## A. KDIGO 2024 CKD guideline (Kidney Int 2024;105(4S):S117-S314; PMID 38490803; DOI 10.1016/j.kint.2023.10.018). Primary URL https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf (CANNOT OPEN directly; index extracts only)

### A1. Protein 0.8 g/kg/day in CKD G3-G5
- **Claim:** 05 C1: "0.8 g/kg/day in CKD G3–G5 (KDIGO 2C)". The same claim is in 05 Rule 14, README line 107 and 05 Unverified line 345.
- **Source [index extract, KDIGO 2024 §3.3.1]:** "Recommendation 3.3.1.1: We suggest maintaining a protein intake of 0.8 g/kg body weight/d in adults with CKD G3–G5 (2C)." Also seen in the Rev Med Liege 2025 summary (PMID 40518893, abstract): "The latest KDIGOs advise a protein intake of 0.8 g/kg/day, with a potential reduction for some non-diabetic patients."
- **Verdict:** CONFIRMED (secondary channel). The wording is "maintaining", and the grade is 2C (weak recommendation, low certainty).
- **Grade:** B/C (weak guideline suggestion). README's "C until KDIGO full text is read" can move to "B/C (KDIGO 2C; wording confirmed via index extract)".

### A2. Ceiling of 1.3 g/kg/day
- **Claim:** 05 C1: "Avoid >1.3 g/kg/day if at risk of progression (practice point)".
- **Source [index extract]:** "Practice Point 3.3.1.1: Avoid high protein intake (>1.3 g/kg body weight/d) in adults with CKD at risk of progression." One secondary summary numbered it 3.3.2. That numbering is unreliable. The index extracts of the KDIGO PDF place it in the 3.3.1.x series.
- **Verdict:** CONFIRMED. Note the scope: it applies to **any adult with CKD at risk of progression**, not only G3-G5.
- **Grade:** C (ungraded practice point, expert opinion).

### A3. Very-low-protein diet with ketoanalogues ("exact g/kg: see Unverified")
- **Claim:** 05 C1: "Very low-protein diets with ketoanalogues only under specialist care (exact g/kg: see Unverified)".
- **Source [index extract]:** "Practice Point 3.3.1.2: In adults with CKD who are willing and able, and who are at risk of kidney failure, consider prescribing, under close supervision, a very low–protein diet (0.3–0.4 g/kg body weight/d) supplemented with essential amino acids or ketoacid analogs (up to 0.6 g/kg body weight/d)." "Practice Point 3.3.1.3: Do not prescribe low- or very low–protein diets in metabolically unstable people with CKD."
- **Verdict:** CORRECTED (the gap is filled). Nouri must never set this target. It is display-only, and only when a clinician sets it.
- **Grade:** C (practice point).

### A4. Older adults, frailty and sarcopenia (bears on the PROT-AGE vs CKD conflict)
- **Claim:** README line 107: "Anyone who reports CKD of any stage: no raise above 0.8 g/kg; the clinician sets the target." gaps §1.3 line 35: "It may allow more protein in some older people with CKD G3 who are at risk of malnutrition."
- **Source [index extract]:** "Practice Point 3.3.1.5: In older adults with underlying conditions such as frailty and sarcopenia, consider higher protein and calorie dietary targets." "Practice Point 3.3.1.4: Do not restrict protein intake in children with CKD due to the risk of growth impairment."
- **Verdict:** CONFIRMED that the open question in gaps §1.3 has an answer. KDIGO does allow higher protein in frail or sarcopenic older adults with CKD, but it gives no number. Nouri's "no raise above 0.8 g/kg in any CKD" is therefore **stricter than KDIGO** and should be labelled an app safety choice. The fix is to send frail or sarcopenic older adults with CKD to their clinician for a higher target. It is not to auto-raise.
- **Grade:** C (practice point).

### A5. Protein in diabetes plus CKD
- **Claim:** 05 line 152 (Conflict 4): "KDIGO suggests 0.8 g/kg (weak, 2C)". The files do not state KDIGO's diabetes-specific value.
- **Source [index extract, KDIGO 2022 Clinical Practice Guideline for Diabetes Management in CKD, Kidney Int 2022;102(5S), https://kdigo.org/wp-content/uploads/2022/10/KDIGO-2022-Clinical-Practice-Guideline-for-Diabetes-Management-in-CKD.pdf, CANNOT OPEN directly]:** "Recommendation 3.1.1: We suggest maintaining a protein intake of 0.8 g protein/kg (weight)/d for those with diabetes and CKD not treated with dialysis (2C)." Practice point: "Patients treated with hemodialysis, and particularly peritoneal dialysis, should consume between 1.0 and 1.2 g protein/kg (weight)/d." Rationale [index extract]: "The WHO recommends a daily protein intake of 0.8 g/kg for healthy people. In the judgment of the Work Group, this recommendation is reasonable in those with diabetes and CKD."
- **Verdict:** CONFIRMED, with an addition. In **diabetes plus CKD, the 0.8 g/kg suggestion covers all non-dialysis CKD stages**, not only G3-G5. Without diabetes, KDIGO 2024 applies 0.8 g/kg to G3-G5. The dialysis value (1.0-1.2 g/kg) supports 05 Rule 15: no default, clinician-set.
- **Grade:** B/C (2C).

### A6. Sodium below 2 g/day in CKD
- **Claim:** 05 C2: "<2 g/day (<90 mmol/day; <5 g salt) | CKD | **B**: KDIGO 2C". README line 45: "ESC 2024 and KDIGO 2024 also use under 2 g sodium."
- **Source [index extract, KDIGO 2024 §3.3.2]:** "Recommendation 3.3.2.1: We suggest that sodium intake be <2 g of sodium per day (or <90 mmol of sodium per day, or <5 g of sodium chloride per day) in people with CKD (2C)." PMID 40518893 abstract: "A low-salt diet (less than 5 g of salt per day) is also recommended."
- **Verdict:** CONFIRMED (number, units, population and grade).
- **Grade:** B for the BP effect across the wider evidence base. The KDIGO recommendation itself is 2C, so "B/C" would be the honest label for the CKD-specific rule.

### A7. Potassium and dietary pattern
- **Claim:** 05 line 151: "KDIGO 2024 favours plant-based diets, with critics noting this is a practice point without high-quality data … **Nouri:** no blanket potassium limits; show clinician-set limits only." 05 Unverified line 326: "KDIGO 2024 practice-point wording on potassium and phosphate".
- **Source [index extract]:** "Practice Point 3.3.1 [dietary pattern]: Advise people with CKD to adopt healthy and diverse diets with a higher consumption of plant-based foods compared to animal-based foods and a lower consumption of ultraprocessed foods." "Practice Point 3.11.5.1: Implement an individualized approach in people with CKD G3–G5 and emergent hyperkalemia that includes dietary and pharmacologic interventions and takes into consideration associated comorbidities and quality of life (QoL)." "Practice Point 3.11.5.2: Provide advice to limit the intake of foods rich in bioavailable potassium (e.g., processed foods) for people with CKD G3–G5 who have a history of hyperkalemia or as a prevention strategy during disease periods in which hyperkalemia risk may be a concern." Supporting text [index extract]: "Although short-term dietary restriction of the foods highest in potassium is a valid strategy to treat acute hyperkalemia, restriction of foods highest in bioavailable potassium may be a supportive prevention strategy." The text also names potassium-chloride salt substitutes, along with processed foods, meats, dairy and juices, as sources of highly absorbable potassium. (The exact number of the plant-based practice point could not be confirmed. The index text gave "3.3.1", but a separate extract called the renal-dietitian practice point "3.3.2".)
- **Verdict:** CONFIRMED. Both points are ungraded practice points. Nouri's "no blanket potassium limits" agrees with KDIGO. One addition: KDIGO's targeted advice is to limit **processed or additive potassium** (not fruit and vegetables) in G3-G5 with past hyperkalaemia. The search found no KDIGO numeric potassium limit (mg/day). Phosphate practice-point wording: NOT FOUND (not retrieved).
- **Grade:** C (practice points).

### A8. KDIGO 2024 CKD fluid advice
- **Claim:** 08 line 246: "KDIGO 2024 CKD guideline advice on fluid intake: not found."
- **Source:** Nothing retrieved. CANNOT OPEN the full text.
- **Verdict:** NOT FOUND (unchanged).

---

## B. KDIGO 2025 ADPKD guideline (full guideline: Kidney Int 2025, S0085-2538(24)00479-4; executive summary PMID 39848746, DOI 10.1016/j.kint.2024.07.010). Primary URL https://kdigo.org/wp-content/uploads/2025/01/KDIGO-2025-ADPKD-Guideline.pdf (CANNOT OPEN directly; index extracts only)

### B1. Water intake of 2-3 L/day and the eGFR threshold
- **Claim:** 08 R19: "2-3 L/day water, individualised, if eGFR is 25 or more and no condition or drug impairs urine dilution | … B (KDIGO 2025, limited trial data)". 08 Rule 8: "IF ADPKD AND eGFR is 25 or more AND no thiazide or other diluting-impairing drug or condition THEN suggest 2-3 L/day after checking with the nephrologist."
- **Source [index extracts of the KDIGO 2025 ADPKD PDF and the KDOQI US commentary]:** Recommendation 4.2.1.1 (grade **2D**) suggests that people with ADPKD and **eGFR ≥30 ml/min per 1.73 m²** with no contraindication to excreting a solute load tailor water intake, spread through the day, to 2-3 L/day. "Practice Point 4.2.2.1": before advising increased intake, assess risk factors for fluid retention or dilutional hyponatremia. "Practice Point 4.2.2.2": in CKD G4-G5 (eGFR <30), drink to thirst or follow individualised advice; safety data are limited. The executive summary [index extract] lists drugs that raise hyponatraemia risk, naming thiazide diuretics, serotonin reuptake inhibitors and tricyclic antidepressants. In the KDIGO 2025 ADPKD guideline, **"eGFR ≥25"** is the tolvaptan start threshold (Rec 4.1.1.1, 1B), not a water-intake threshold (primary PDF opened later, verification/p-kidney-who.md). The recommendation says "at least 2–3 liters" of water per day. Evidence [index extract]: only one RCT has tested long-term water intake on ADPKD progression, and KDOQI notes the PREVENT-ADPKD behavioural trial found no benefit on eGFR decline.
- **Verdict:** CORRECTED. The threshold in the formal recommendation is **eGFR ≥30**, not 25. The grade is 2D (very low certainty), so B is too high. Add SSRIs and tricyclics to the listed drugs. For eGFR below 30, the advice is drink to thirst or individualised.
- **Grade:** C (KDIGO 2D; one RCT plus a negative behavioural trial).

---

## C. EAU Guidelines on Urolithiasis (Metabolic evaluation and recurrence prevention, Table 4.5 "General preventive measures"; 2025 full text and 2026 limited update). URLs https://uroweb.org/guidelines/urolithiasis/chapter/metabolic-evaluation-and-recurrence-prevention and https://d56bochluxqnz.cloudfront.net/documents/full-guideline/EAU-Guidelines-on-Urolithiasis-2026.pdf (CANNOT OPEN directly; index extracts only). Journal version: Skolarikos A et al., Eur Urol 2024;86:343-363, PMID 39069389 (abstract only).

### C1. Fluid intake of 2.5-3.0 L/day
- **Claim:** 08 R16, 08 Summary line 15 and 08 Rule 6: "Intake 2.5-3.0 L/day … water preferred". README line 169: "2.5-3.0 L/day target".
- **Source [index extract, EAU Table 4.5 (2025 full guideline; retained in the March 2026 limited update; 2024/2025 pocket guidelines)]:** "Fluid intake (drinking advice) · Fluid amount: 2.5–3.0 L/day · Water is the preferred fluid". The 2026 update [index extract]: "All stone formers, independent of their individual risk, should follow the preventive measures in Table 4.5."
- **Verdict:** CONFIRMED.
- **Grade:** B for the exact target (guideline consensus table). A for "high fluid intake reduces recurrence" (Borghi 1996 RCT and meta-analyses, already cited in 08). The gaps file's "B until opened" stands. Moving the numeric target to A would require the strength rating from the opened page.

### C2. Urine output of 2.0-2.5 L/day
- **Claim:** 08 R16: "urine output 2.0-2.5 L/day; urine SG below 1.010". 08 Rule 6: "suggest checking that urine output is 2.0-2.5 L/day with the urologist."
- **Source [index extracts]:** Table 4.5 lists "Diuresis: 2.0–2.5 L/day" and urine "specific weight" below 1,010 (the extract's unit was garbled). The EAU **recommendation** is rated **Strong**: "Advise patients that a generous intake of fluids, preferably water, is to be maintained, allowing for a 24-hour urine volume > 2.5L." An independent review (PMC6448328, 2019) notes that the 2-2.5 L/day diuresis target rests mainly on one RCT of 199 calcium stone patients.
- **Verdict:** CORRECTED (partly). The 2.0-2.5 L/day table value is real, but the strong recommendation sets the urine goal at **more than 2.5 L/24 h**. The rule should state the recommendation and not use 2.0-2.5 L as the target. Cystine stones need more than 3 L/24 h (letter in BJUI Compass, PMC10764161: "these type of stones require an even higher daily voided volume (>3 L/24 h)"). The cystine figure was not re-checked against EAU.
- **Grade:** B (strong EAU recommendation, low-to-moderate evidence: one key RCT).

### C3. Diet for stone formers (calcium, oxalate, sodium, animal protein, citrate)
- **Claim:** gaps line 184: "No file covers oxalate, calcium, sodium and animal protein advice. Unverified." No current rule exists.
- **Source [index extracts, EAU general preventive measures / Table 4.5 and Uroweb chapter]:**
  - "Balanced diet" "rich in vegetables and fibre"; "Normal calcium content: 1–1.2 g/day". Narrative: calcium "should not be restricted, unless there are strong reasons for doing so, due to the inverse relationship between dietary calcium and stone formation". Calcium supplements are generally not recommended except in enteric hyperoxaluria, taken with meals.
  - "Limited NaCl content: 4–5 g/day."
  - "Limited animal protein content: 0.8–1.0 g/kg/day." "Protein requirements are age-dependent, so protein restriction in childhood should be handled carefully."
  - Lifestyle: "retain a normal BMI level". A numeric BMI range (18-25) was NOT FOUND in the extracts.
  - Oxalate: "limited oxalate" is **not** in the general box. Pocket guideline, hyperoxaluria section: "Diet reduced in fat and oxalate", rated **Weak**.
  - Citrate: pocket guideline drug table: hypercalciuria "Thiazide + alkaline citrate", rated **Strong**. Hypocitraturia: alkali citrate therapy (strength not retrieved). This is a prescription treatment, not an app diet rule.
- **Verdict:** CONFIRMED as source content (new material that can fill gap §9). Strength ratings for the general diet items: NOT FOUND.
- **Grade:** B for general measures (EAU consensus table backed by cohort data and the Borghi 2002 diet RCT; not re-checked here). C for oxalate restriction (EAU Weak, only for hyperoxaluria).

---

## D. Summary of verdicts

| # | Item | Verdict |
|---|---|---|
| A1 | KDIGO 0.8 g/kg G3-G5 (2C) | CONFIRMED (index extract) |
| A2 | >1.3 g/kg ceiling | CONFIRMED (index extract; scope = any CKD at risk) |
| A3 | VLPD 0.3-0.4 g/kg plus EAA/KA up to 0.6 | CORRECTED (gap filled) |
| A4 | Older frail adults: consider higher protein | CONFIRMED (new; affects README conflict row) |
| A5 | Diabetes + CKD 0.8 g/kg (2C), dialysis 1.0-1.2 | CONFIRMED (KDIGO 2022) |
| A6 | Sodium <2 g/day (2C) | CONFIRMED |
| A7 | Plant-forward diet; potassium: limit bioavailable K (processed) only if past hyperkalaemia | CONFIRMED |
| A8 | KDIGO CKD fluid advice | NOT FOUND |
| B1 | ADPKD 2-3 L/day, eGFR threshold, grade | CORRECTED (eGFR ≥30, grade 2D) |
| C1 | EAU intake 2.5-3.0 L/day | CONFIRMED |
| C2 | EAU urine 2.0-2.5 L/day | CORRECTED (recommendation: >2.5 L/24 h, Strong) |
| C3 | EAU diet: Ca 1-1.2 g, NaCl 4-5 g, animal protein 0.8-1.0 g/kg, oxalate (Weak, hyperoxaluria only) | CONFIRMED (new content) |

All of the above were seen only through search-index extracts. Primary pages: CANNOT OPEN (network block on kdigo.org, kidney-international.org, uroweb.org and the EAU cloudfront host).

## Corrections to apply

1. **File:** research/areas/05-clinical-conditions-symptoms.md (C1 row)
   - Old: `Very low-protein diets with ketoanalogues only under specialist care (exact g/kg: see Unverified) | Adults with CKD G3–G5, not on dialysis | **B/C**: KDIGO grade 2C (numbers from web summaries; not re-verified in the fact-check) | [R5][R5b] |`
   - New: `Very low-protein diet 0.3–0.4 g/kg/day plus essential amino acids or ketoacid analogues (up to 0.6 g/kg/day) only under close specialist supervision, never in metabolically unstable people (PP 3.3.1.2–3.3.1.3). Older adults with frailty or sarcopenia: KDIGO says consider higher protein and calorie targets (PP 3.3.1.5; no number). Diabetes + CKD (not on dialysis, any stage): 0.8 g/kg/day (KDIGO 2022 Rec 3.1.1, 2C) | Adults with CKD G3–G5, not on dialysis | **B/C**: KDIGO Rec 3.3.1.1 grade 2C; the >1.3 g/kg ceiling and VLPD are practice points (C). Wording confirmed via search-index extracts of the KDIGO PDF (verification/v1-kidney-stones.md); primary page still to be opened | [R5][R5b] |`

2. **File:** research/areas/05-clinical-conditions-symptoms.md (line 151, Conflict 3)
   - Old: `KDIGO 2024 favours plant-based diets, with critics noting this is a practice point without high-quality data [R5b][R35].`
   - New: `KDIGO 2024 practice points advise "healthy and diverse diets with a higher consumption of plant-based foods compared to animal-based foods and a lower consumption of ultraprocessed foods", and, only for CKD G3–G5 with a history of hyperkalaemia, to "limit the intake of foods rich in bioavailable potassium (e.g., processed foods)" (PP 3.11.5.2). These are ungraded practice points without high-quality data [R5][R5b][R35].`

3. **File:** research/areas/05-clinical-conditions-symptoms.md (line 345, Unverified)
   - Old: `- KDIGO 2024 numbers (protein 0.8 g/kg/day, grade 2C; >1.3 g/kg ceiling; sodium <2 g/day, grade 2C): taken by the original author from web summaries [R5b]. The KDIGO abstract and the 2025 Annals synopsis [R5e] retrieved by the fact-check do not state them. Plausible, but re-check against the full guideline before coding.`
   - New: `- KDIGO 2024 numbers (Rec 3.3.1.1 protein 0.8 g/kg/day in G3–G5, 2C; PP 3.3.1.1 >1.3 g/kg ceiling; Rec 3.3.2.1 sodium <2 g/day, 2C): wording confirmed via search-index extracts of the KDIGO PDF in verification/v1-kidney-stones.md. The primary page could not be opened (network block); re-read it before release.`

4. **File:** research/README.md (line 107, conflict row)
   - Old: `KDIGO 2024 suggests 0.8 g/kg in CKD G3-G5 (from web summaries, 05 C1). These clash at eGFR 30-59. | Anyone who reports CKD of any stage: no raise above 0.8 g/kg; the clinician sets the target. Dialysis: no default at all (gaps §1.3; 05 Rule 15). | C until KDIGO full text is read |`
   - New: `KDIGO 2024 suggests 0.8 g/kg in CKD G3-G5 (Rec 3.3.1.1, 2C) but also says "in older adults with underlying conditions such as frailty and sarcopenia, consider higher protein and calorie dietary targets" (PP 3.3.1.5). These clash at eGFR 30-59. | Anyone who reports CKD of any stage: no automatic raise above 0.8 g/kg (app safety choice, stricter than KDIGO); if older and frail or sarcopenic, prompt the user to ask their clinician for a higher target. Dialysis: no default at all (gaps §1.3; 05 Rule 15). | B/C (KDIGO 2C; practice point C; confirmed via index extracts, v1-kidney-stones.md) |`

5. **File:** research/gaps-and-crosscutting.md (line 35)
   - Old: `- Unresolved: KDIGO 2024 full text must be read. It may allow more protein in some older people with CKD G3 who are at risk of malnutrition.`
   - New: `- Partly resolved (verification/v1-kidney-stones.md): KDIGO 2024 PP 3.3.1.5 says to consider higher protein and calorie targets in older adults with frailty or sarcopenia (no number given). Nouri should send these users to their clinician and not raise protein itself.`

6. **File:** research/areas/08-hydration.md (R19 row)
   - Old: `| R19 | ADPKD (polycystic kidney disease) | 2-3 L/day water, individualised, if eGFR is 25 or more and no condition or drug impairs urine dilution | Adults with ADPKD | B (KDIGO 2025, limited trial data). The exact volume and eGFR threshold were not re-opened in fact-check; confirm against the guideline text | [42][76] |`
   - New: `| R19 | ADPKD (polycystic kidney disease) | 2-3 L/day water spread through the day, individualised, if eGFR is 30 or more and no contraindication to excreting a solute load (risk of fluid retention or dilutional hyponatraemia, e.g. thiazides, SSRIs, tricyclics). eGFR below 30: drink to thirst or individualised advice | Adults with ADPKD | C (KDIGO 2025 Rec 4.2.1.1, grade 2D; one RCT; PREVENT-ADPKD behavioural trial showed no eGFR benefit). The eGFR ≥25 figure appears only in KDIGO's clinician key-takeaways document; the recommendation says ≥30 (verification/v1-kidney-stones.md) | [42][76] |`

7. **File:** research/areas/08-hydration.md (Rule 8)
   - Old: `8. **IF** ADPKD **AND** eGFR is 25 or more **AND** no thiazide or other diluting-impairing drug or condition **THEN** suggest 2-3 L/day after checking with the nephrologist. [42]`
   - New: `8. **IF** ADPKD **AND** eGFR is 30 or more **AND** no thiazide, SSRI, tricyclic or other condition or drug that raises hyponatraemia risk **THEN** suggest 2-3 L/day spread through the day, after checking with the nephrologist. **IF** ADPKD **AND** eGFR below 30 **THEN** set no target; drink to thirst or follow the nephrologist. [42]`

8. **File:** research/areas/08-hydration.md (line 138, inputs table)
   - Old: `| ADPKD | Optional (essential if CKD is reported) | 2-3 L/day [42] |`
   - New: `| ADPKD | Optional (essential if CKD is reported) | 2-3 L/day if eGFR ≥30 [42] |`

9. **File:** research/areas/08-hydration.md (R16 row)
   - Old: `| R16 | Kidney stones: drink to make urine | Intake 2.5-3.0 L/day; urine output 2.0-2.5 L/day; urine SG below 1.010; water preferred | Adults with past stones, unless a fluid limit applies | A (EAU guideline + meta-analyses of RCTs, RR about 0.40). Note the RCT evidence is only 2 trials (269 patients) in one meta-analysis and 0.39 in the other. The EAU numbers were not re-opened in fact-check | [43][44][45][46] |`
   - New: `| R16 | Kidney stones: drink to make urine | Intake 2.5-3.0 L/day (EAU Table 4.5); aim for 24-h urine volume above 2.5 L (EAU recommendation, Strong; the table lists diuresis 2.0-2.5 L/day); urine SG below 1.010; water preferred | Adults with past stones, unless a fluid limit applies | A that high fluid intake cuts recurrence (RCTs, RR about 0.40; only 2 trials / 269 patients in one meta-analysis); B for the exact EAU numbers (confirmed via search-index extracts, verification/v1-kidney-stones.md; primary page not opened) | [43][44][45][46] |`

10. **File:** research/areas/08-hydration.md (line 15, Summary)
    - Old: `The EAU target is 2.5-3.0 L/day of intake and 2.0-2.5 L/day of urine [43][44][46].`
    - New: `The EAU target is 2.5-3.0 L/day of intake, with a 24-hour urine volume above 2.5 L (the EAU general-measures table lists diuresis 2.0-2.5 L/day) [43][44][46].`

11. **File:** research/areas/08-hydration.md (Rule 6)
    - Old: `6. **IF** kidney-stone history **AND** no fluid limit **THEN** target intake 2.5-3.0 L/day; prefer water; suggest checking that urine output is 2.0-2.5 L/day with the urologist. [46][43][44]`
    - New: `6. **IF** kidney-stone history **AND** no fluid limit **THEN** target intake 2.5-3.0 L/day; prefer water; suggest checking with the urologist that 24-hour urine volume is above 2.5 L. [46][43][44]`

12. **File:** research/areas/08-hydration.md (line 375, Remaining concerns)
    - Old: `The web-only guideline numbers (EFSA caffeine, EAU 2.5-3.0 L and urine 2.0-2.5 L, KDIGO ADPKD 2-3 L, Army 1.5 qt/h, EU 20 mg/L sodium claim, Romanian water compositions) should be re-opened before they become hard-coded rules.`
    - New: `The web-only guideline numbers (EFSA caffeine, Army 1.5 qt/h, EU 20 mg/L sodium claim, Romanian water compositions) should be re-opened before they become hard-coded rules. EAU 2.5-3.0 L (urine >2.5 L) and KDIGO ADPKD 2-3 L at eGFR ≥30 were confirmed via search-index extracts in verification/v1-kidney-stones.md; the primary pages are still unopened.`

13. **File:** research/gaps-and-crosscutting.md (line 166)
    - Old: `| 08 | R16 EAU kidney-stone fluid targets | Graded A but EAU guideline not opened. | B until opened |`
    - New: `| 08 | R16 EAU kidney-stone fluid targets | Intake 2.5-3.0 L confirmed via index extracts; urine target corrected to >2.5 L/24 h (Strong). Primary page not opened. | A for effect; B for exact numbers |`

14. **File:** research/gaps-and-crosscutting.md (line 184)
    - Old: `9. Kidney stones beyond fluid. 08 covers fluid. No file covers oxalate, calcium, sodium and animal protein advice. Unverified.`
    - New: `9. Kidney stones beyond fluid. EAU general measures (index extracts, verification/v1-kidney-stones.md): balanced diet rich in vegetables and fibre; normal calcium 1-1.2 g/day (do not restrict); NaCl 4-5 g/day; animal protein 0.8-1.0 g/kg/day; normal BMI. Oxalate restriction only for hyperoxaluria (Weak). Citrate is a prescription treatment, not an app rule. No area file has rules for this yet.`

15. **File:** research/areas/05-clinical-conditions-symptoms.md (C2 row grade)
    - Old: `| C2 | Sodium in CKD | <2 g/day (<90 mmol/day; <5 g salt) | CKD | **B**: KDIGO 2C | [R5b] |`
    - New: `| C2 | Sodium in CKD | <2 g/day (<90 mmol/day; <5 g salt) | CKD | **B/C**: KDIGO Rec 3.3.2.1, 2C (confirmed via index extract, verification/v1-kidney-stones.md) | [R5][R5b] |`

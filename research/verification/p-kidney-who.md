# P-kidney-who: primary-document check of KDIGO, EAU and WHO claims

Verification date: 2026-12-15. Source family: KDIGO 2024 CKD, KDIGO 2022 diabetes in CKD, KDIGO 2025 ADPKD (kdigo.org PDFs), EAU urolithiasis guideline (uroweb.org), WHO 2025 lower-sodium salt substitutes (LSSS) guideline and WHO sodium/potassium pages (www.who.int).

## What was opened

| Document | URL | Version | How read |
|---|---|---|---|
| KDIGO 2024 CKD guideline | https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf | Kidney Int 2024;105(4S):S117–S314 | Full PDF downloaded (5.97 MB), text extracted with pdftotext. Page = journal page in footer |
| KDIGO 2022 Diabetes Management in CKD | https://kdigo.org/wp-content/uploads/2022/10/KDIGO-2022-Clinical-Practice-Guideline-for-Diabetes-Management-in-CKD.pdf | Kidney Int 2022;102(5S):S1–S127 | Full PDF (8.2 MB) |
| KDIGO 2025 ADPKD guideline | https://kdigo.org/wp-content/uploads/2025/01/KDIGO-2025-ADPKD-Guideline.pdf | Kidney Int 2025;107(2S):S1–S239 | Full PDF (9.5 MB) |
| EAU Guidelines on Urolithiasis, chapter "Metabolic evaluation and recurrence prevention" | https://uroweb.org/guidelines/urolithiasis/chapter/metabolic-evaluation-and-recurrence-prevention | 2026 edition (page cites "Guidelines 2026 edition"; "The Urolithiasis Guidelines will be updated in full for 2028") | Full HTML chapter |
| WHO healthy diet fact sheet | https://www.who.int/news-room/fact-sheets/detail/healthy-diet | dated 26 January 2026 on page | Full HTML |
| WHO sodium reduction fact sheet | https://www.who.int/news-room/fact-sheets/detail/sodium-reduction | dated 11 May 2026 on page | Full HTML |
| WHO LSSS guideline landing page and summary landing page | https://www.who.int/publications/i/item/9789240105591 ; https://www.who.int/publications/i/item/9789240108363 | Guideline 27/28 Jan 2025 (ISBN 978-92-4-010559-1, 82 pp); summary 2025 (ISBN 978-92-4-010836-3, 19 pp) | Landing pages only. The PDFs are on iris.who.int (bitstream/handle/10665/380227 and 10665/381064), which the proxy refused (HTTP 403). **The guideline text itself STILL CANNOT OPEN.** |
| WHO LSSS launch event page | https://www.who.int/news-room/events/detail/2025/01/27/default-calendar/launch-of-the-who-guideline-on-the-use-of-lower-sodium-salt-substitutes | 27 Jan 2025 | Full HTML |

Not reachable: d56bochluxqnz.cloudfront.net (EAU full-guideline PDF), iris.who.int, eutils.ncbi.nlm.nih.gov (all HTTP 403). The uroweb chapter HTML is the same guideline text, so the EAU PDF was not needed.

Newer versions and supersession:
- KDIGO CKD page (kdigo.org/guidelines/ckd-evaluation-and-management) lists a **"KDIGO 2027 CKD Guideline: Medications Management Focused Update"** that has finished public review. It covers medicines management, not the diet chapter (3.3), so it does not supersede the protein or sodium numbers. Re-check when it is published.
- No newer KDIGO ADPKD or diabetes-CKD guideline was listed (the diabetes-CKD page URL I tried returned 404, so this is not fully checked).
- EAU: the chapter is the 2026 edition. A full update is announced for 2028.
- WHO fact sheets were updated in 2026. They do not change the LSSS recommendation.

---

## A. KDIGO 2024 CKD guideline

### A1. Protein 0.8 g/kg/day in G3–G5 (05 C1, 05 Rule 14, README row "Protein: older adult vs kidney disease", 03 line 288, gaps line 32)
- Quote (Ch. 3.3.1, summary of recommendations, p. S157): "Recommendation 3.3.1.1: We suggest maintaining a protein intake of 0.8 g/kg body weight/d in adults with CKD G3–G5 (2C)."
- **CONFIRMED.**

### A2. >1.3 g/kg ceiling (05 C1)
- Quote (p. S157): "Practice Point 3.3.1.1: Avoid high protein intake (>1.3 g/kg body weight/d) in adults with CKD at risk of progression."
- **CONFIRMED.** Scope is any adult with CKD at risk of progression, as v1 said.

### A3. Very-low-protein diet (05 C1, 05 line 346)
- Quote (p. S157): "Practice Point 3.3.1.2: In adults with CKD who are willing and able, and who are at risk of kidney failure, consider prescribing, under close supervision, a very low–protein diet (0.3–0.4 g/kg body weight/d) supplemented with essential amino acids or ketoacid analogs (up to 0.6 g/kg body weight/d)." "Practice Point 3.3.1.3: Do not prescribe low- or very low–protein diets in metabolically unstable people with CKD."
- **CONFIRMED.**

### A4. Older adults with frailty or sarcopenia (README conflict row; gaps line 35)
- Quote (p. S157; repeated p. S211): "Practice Point 3.3.1.5: In older adults with underlying conditions such as frailty and sarcopenia, consider higher protein and calorie dietary targets." No number is given.
- **CONFIRMED.** Also: "Practice Point 3.3.1.4: Do not restrict protein intake in children with CKD due to the risk of growth impairment."

### A5. Sodium <2 g/day (05 C2, README key finding 2, 05 Summary 2)
- Quote (Ch. 3.3.2, p. S157): "Recommendation 3.3.2.1: We suggest that sodium intake be <2 g of sodium per day (or <90 mmol of sodium per day, or <5 g of sodium chloride per day) in people with CKD (2C)."
- Not in the files: "Practice Point 3.3.2.1: Dietary sodium restriction is usually not appropriate for patients with sodium-wasting nephropathy" (p. S158). Rationale text (p. S211): "People with CKD may have salt-wasting kidney disease, malnutrition, or be exposed to extremely hot climatic conditions. In such scenarios, this recommendation may not apply."
- **CORRECTED (addition).** The number, units, population and grade are confirmed. 05 C2 should add the sodium-wasting exception and the malnutrition and heat caveat. The heat caveat matters for the 08 heat rules.

### A6. Plant-based pattern and dietitian practice points (05 Conflict 3, line 151)
- Quote (Ch. 3.3, p. S157): "Practice Point 3.3.1: Advise people with CKD to adopt healthy and diverse diets with a higher consumption of plant-based foods compared to animal-based foods and a lower consumption of ultraprocessed foods." "Practice Point 3.3.2: Use renal dietitians or accredited nutrition providers to educate people with CKD about dietary adaptations regarding sodium, phosphorus, potassium, and protein intake…"
- **CONFIRMED.** This settles the numbering doubt in v1 A7: the plant-based point is 3.3.1 and the dietitian point is 3.3.2. KDIGO 2024 has no numeric phosphate practice point in Ch. 3.3. Phosphate appears only inside PP 3.3.2.

### A7. Potassium (05 line 151)
- Quote (Ch. 3.11.5, p. S161): "Practice Point 3.11.5.1: Implement an individualized approach in people with CKD G3–G5 and emergent hyperkalemia that includes dietary and pharmacologic interventions … Assessment and education through a renal dietitian or an accredited nutrition provider are advised." "Practice Point 3.11.5.2: Provide advice to limit the intake of foods rich in bioavailable potassium (e.g., processed foods) for people with CKD G3–G5 who have a history of hyperkalemia or as a prevention strategy during disease periods in which hyperkalemia risk may be a concern."
- Rationale (p. S227): "Highly processed foods (rich in potassium additives), meats, dairy products, juices, and salt substitutes made with potassium chloride are actually higher in absorbable potassium than many plant-based fresh foods (Figure 33)."
- **CONFIRMED.** This supports the README hard block on potassium salt substitutes in CKD.

### A8. KDIGO 2024 fluid advice (08 line 246 "not found")
- I searched the full text for fluid/water-intake recommendations. The guideline mentions hydration only for acute dehydrating illness (sick-day medicine guidance, Ch. 4.4) and contrast studies. It has **no recommendation or practice point on daily fluid volume** in CKD.
- **CONFIRMED (absence).** Replace "not found" with a positive statement (see corrections).

## B. KDIGO 2022 Diabetes Management in CKD (05 C1 last clause; README Rule 1; 03 line 288)
- Quote (summary, p. S24): "Recommendation 3.1.1: We suggest maintaining a protein intake of 0.8 g protein/kg (weight)/d for those with diabetes and CKD not treated with dialysis (2C)." "Practice Point 3.1.2: Patients treated with hemodialysis, and particularly peritoneal dialysis, should consume between 1.0 and 1.2 g protein/kg (weight)/d." "Recommendation 3.1.2: We suggest that sodium intake be <2 g of sodium per day … in patients with diabetes and CKD (2C)." The same text appears on pp. S63–S66.
- **CONFIRMED.**

## C. KDIGO 2025 ADPKD guideline

### C1. Water intake (08 R19, 08 Rule 8, 08 inputs table line 138)
- Quote (Ch. 4.2.1, summary p. S36–S37; chapter p. S124): "Recommendation 4.2.1.1: We suggest adapting water intake, spread throughout the day, to achieve **at least** 2–3 liters of water intake per day in people with ADPKD and an eGFR ≥30 ml/min per 1.73 m2 without contraindications to excreting a solute load (2D)."
- **CORRECTED.** eGFR ≥30 and grade 2D are confirmed. The target is "**at least** 2–3 L of water intake per day", not "2-3 L/day". It is a minimum, not a range to stay inside.

### C2. Where "eGFR ≥25" comes from (08 R19 note; v1 B1)
- Quote (Ch. 4.1.1, p. S36): "Recommendation 4.1.1.1: We recommend initiating tolvaptan treatment in adults with ADPKD with an estimated glomerular filtration rate (eGFR) ≥25 ml/min per 1.73 m2 who are at risk for rapidly progressive disease (Figure 25) (1B)."
- **CORRECTED.** In the guideline, 25 is the **tolvaptan** start threshold. It is not a water-intake threshold. v1's claim that it "appears only in KDIGO's clinician key-takeaways document" was not checked and should be dropped.

### C3. Contraindications (08 R19, Rule 8)
- Quote (Table 11, p. S126): "Medications: Does the person regularly use medications that enhance salt excretion (e.g., diuretics) or AVP production (e.g., serotonin uptake inhibitors, tricyclic antidepressants)?" Other items in Table 11: "Comorbidities: Conditions that have requirement for fluid restriction, including heart failure, chronic liver disease, nephrotic syndrome, chronic hyponatremia"; "Voiding mechanism: Can the voiding mechanism handle increased urine output of 2–3 l/d?"; "Diet: Does the person consume an ultra-low-sodium and/or protein diet (<60 mEq/d or <0.6 g/kg ideal body weight/d)?"; "Is there any evidence of volume overload (e.g., edema)?" PREVENT-ADPKD exclusions (p. S126): "baseline serum sodium level <135 mmol/l; … chronic use of diuretics, selective serotonin reuptake inhibitors, or tricyclic antidepressants".
- **CORRECTED.** The drug group is **diuretics in general**, not thiazides only. Add the comorbidities, the ultra-low-sodium or ultra-low-protein diet, low serum sodium and voiding problems.

### C4. eGFR <30 (08 R19, Rule 8)
- Quote (p. S37 and p. S126): "Practice Point 4.2.2.2: People with CKD G4–G5 (eGFR <30 ml/min per 1.73 m2) or who have a clinical contraindication to high water intake should drink to thirst and/or follow individualized clinical advice." "Water intake beyond drinking to thirst is not advised for people with CKD G4–G5, as the safety data in this population are limited."
- **CONFIRMED.**

### C5. Evidence base (08 R19 grade text)
- Quote (p. S124): "Long-term data include a single 3-year multicenter study that compared the effect of usual ad libitum water intake to individualized, prescribed, and closely monitored water intake … The study found no significant differences between groups on the rate of htTKV, eGFR decline, systolic or diastolic BP…" (ref 257). On p. S126 the same ref 257 is named "the PREVENT-ADPKD study".
- **CORRECTED.** 08 R19 says "one RCT; PREVENT-ADPKD behavioural trial showed no eGFR benefit", which reads as two trials. It is **one** long-term trial (PREVENT-ADPKD), and it showed no benefit on htTKV or eGFR. Grade C stands.

## D. EAU Urolithiasis Guidelines, 2026 edition (uroweb chapter 4)

### D1. Fluid intake (08 R16, Summary line 15, Rule 6)
- Quote (§4.2, Table 4.5 "General preventive measures"): "Fluid intake (drinking advice) | Fluid amount: 2.5–3.0L/day | Water is the preferred fluid | Diuresis: 2.0–2.5L/day | Specific weight of urine: < 1,010". §4.2.4: "Increasing water intake reduces the risk of stone recurrence. | 1a" and "Advise patients that a generous intake of fluids, preferably water, is to be maintained, allowing for a 24-hour urine volume > 2.5L. | Strong".
- **CONFIRMED** (the intake numbers, the >2.5 L urine recommendation rated Strong, and SG <1.010). The evidence level for "increasing water reduces recurrence" is LE 1a, which supports grade A for the effect.

### D2. General diet (gaps item 9; 10 key finding 7, D1, line 103, line 231)
- Quote (Table 4.5): "Balanced diet* | Rich in vegetables and fibre | Normal calcium content: 1–1.2g/day | Limited NaCl content: 4–5g/day | Limited animal protein content: 0.8–1.0g/kg/day | Lifestyle advice to normalise general risk factors | Retain a normal BMI level | Adequate physical activity | Balancing of excessive fluid loss | Reduce the intake of alcohol containing fluids | Reduce the intake of sodas and calorie-containing fluids" "* Avoid excessive consumption of vitamin supplements." §4.2.2: "Calcium should not be restricted, unless there are strong reasons for doing so … The daily requirement for calcium is 1,000 to 1,200mg." "Daily sodium (NaCl) intake should not exceed 4–5g."
- **CONFIRMED** for calcium, NaCl, animal protein and the vitamin-supplement footnote. **CORRECTED** for "BMI 18–25" (10 line 231): EAU says only "Retain a normal BMI level" and gives no numeric range. Table 4.5 has no strength ratings. Only the fluid recommendation is rated (Strong).

### D3. Oxalate (gaps item 9 note)
- Quote (§4.2.2, general diet for all stone formers): "Oxalate: Excessive intake of oxalate-rich products should be limited or avoided to prevent high oxalate load [667], particularly in patients who have high oxalate excretion." §4.4.4 recommendations: "Advise oxalate restriction if hyperoxaluria is present. | Weak"; "Advise reduced dietary fat and oxalate in enteric hyperoxaluria. | Weak".
- **CORRECTED.** v1 and gaps said EAU puts oxalate restriction only under hyperoxaluria. The general-measures text also advises all stone formers to limit or avoid *excessive* oxalate-rich foods, with no rating. Strict restriction is rated Weak and applies to hyperoxaluria only. So 10 Rule 21's "limit oxalate-rich foods" is in line with EAU §4.2.2. It is not stricter, as long as it says "limit excess" and not "avoid".

### D4. Vitamin C and purines (10 key finding 7)
- Quote (§4.2.2): "it seems wise to advise calcium oxalate stone formers to avoid excessive intake [of vitamin C]." "Intake of purine-rich food should be restricted in patients with hyperuricosuric calcium oxalate and uric acid stones. Intake should not exceed 500mg/day."
- **CONFIRMED** as background. It is consistent with 10.

### D5. Cystine (v1 C2 note)
- Quote (cystine section): "A high level of diuresis is of fundamental importance, aiming for a 24-hour urine volume of > 3L"; "ensure appropriate hydration with a minimum of > 3L/day in adults or 1.5L/m2 body surface area in children". Also "Patients are usually advised to avoid sodium consumption > 2g/day (5g NaCl)". Primary hyperoxaluria: "fluid intake to 3.5–4.0L/day in adults".
- **CONFIRMED** (>3 L/24 h for cystine, now from EAU itself).

## E. WHO pages

### E1. WHO LSSS recommendation wording (01 R3; README rule 3; gaps line 47; v5 §1)
- Quote (WHO sodium reduction fact sheet, "Recommendations for reducing sodium", 11 May 2026): "If choosing to use table salt, WHO suggests replacing regular table salt with lower-sodium salt substitutes that contain potassium."
- **CONFIRMED** (wording of the conditional "suggests" recommendation, from an official WHO page).

### E2. LSSS conditions (01 R3)
- Quote (WHO healthy diet fact sheet, "Salt/sodium and potassium", 26 Jan 2026): "These products can contribute to reducing sodium intake in people not at risk of hyperkalaemia (elevated potassium levels in the blood), especially in populations where discretionary salt is a major source of sodium intake … WHO recommends this intervention for settings where health systems have the capacity to detect promptly and manage potential cases of kidney disease."
- **CORRECTED (addition).** The files do not carry the health-system-capacity condition. Add it to 01 R3. Romania has such a health system, but the app should state the condition.

### E3. LSSS scope: adults only; no recommendation for pregnancy and children; kidney impairment excluded; household-meal caveat; certainty of evidence (01 R3, 01 Unverified line 287, README rule 3, gaps line 47)
- The guideline and summary PDFs are only on iris.who.int, which the proxy blocked. The www.who.int landing pages carry only the overview. The launch page says only: "Concerns have been raised about the safety of LSSS that contain potassium, because too high a level of blood potassium (hyperkalaemia) may be harmful, especially to individuals with impaired kidney function."
- **STILL CANNOT OPEN.** The scope wording stays extract-based (v5). Grade B stays.

### E4. WHO sodium and potassium targets (01 R2; README key finding 2)
- Quote (sodium fact sheet): "For adults, WHO recommends less than 2000 mg/day of sodium (equivalent to less than 5 g/day salt)"; "All salt that is consumed should be iodized". Healthy diet fact sheet: "In adults, salt intake should be limited to less than 5 grams per day (2 grams per day sodium)." "A potassium intake of at least 90 mmol/day (3510 mg/day) for adults may be beneficial."
- **CONFIRMED.**

---

## Summary

| # | Claim | Verdict |
|---|---|---|
| A1 | KDIGO 0.8 g/kg G3–G5, 2C | CONFIRMED (S157) |
| A2 | >1.3 g/kg ceiling | CONFIRMED (S157) |
| A3 | VLPD 0.3–0.4 + EAA/KA to 0.6 | CONFIRMED (S157) |
| A4 | Frail/sarcopenic older adults: higher targets | CONFIRMED (S157) |
| A5 | Sodium <2 g, 2C | CORRECTED: add sodium-wasting exception (PP 3.3.2.1) and malnutrition or heat caveat |
| A6 | Plant-based PP 3.3.1; dietitian PP 3.3.2 | CONFIRMED (numbering settled) |
| A7 | Potassium PP 3.11.5.1–2; KCl salt substitutes high in absorbable K | CONFIRMED (S161, S227) |
| A8 | KDIGO CKD fluid advice | CONFIRMED absent |
| B | KDIGO 2022 diabetes-CKD 0.8 g/kg, dialysis 1.0–1.2 | CONFIRMED (S24) |
| C1 | ADPKD water volume | CORRECTED: "at least 2–3 L/day" |
| C2 | eGFR ≥25 origin | CORRECTED: tolvaptan threshold (Rec 4.1.1.1) |
| C3 | ADPKD contraindications | CORRECTED: diuretics generally plus Table 11 items |
| C4 | eGFR <30: drink to thirst | CONFIRMED |
| C5 | ADPKD evidence | CORRECTED: one trial (PREVENT-ADPKD), not two |
| D1 | EAU fluid, urine >2.5 L Strong, SG <1.010 | CONFIRMED (LE 1a for effect) |
| D2 | EAU Ca, NaCl, animal protein | CONFIRMED; "BMI 18–25" CORRECTED (no numeric range) |
| D3 | EAU oxalate | CORRECTED: general advice to limit excess; restriction (Weak) only in hyperoxaluria |
| D4 | Vitamin C, purines | CONFIRMED |
| D5 | Cystine >3 L | CONFIRMED |
| E1 | WHO "suggests" LSSS | CONFIRMED |
| E2 | LSSS health-system condition | CORRECTED (addition) |
| E3 | LSSS full scope and caveats | STILL CANNOT OPEN (iris.who.int blocked) |
| E4 | WHO <2 g sodium, <5 g salt, K ≥3510 mg | CONFIRMED |

Totals: 15 CONFIRMED, 8 CORRECTED, 1 STILL CANNOT OPEN.

## Corrections to apply

1. **File:** research/areas/05-clinical-conditions-symptoms.md (C1 row)
   - Old: `Wording confirmed via search-index extracts of the KDIGO PDF (verification/v1-kidney-stones.md); primary page still to be opened`
   - New: `Wording confirmed against the primary PDFs: KDIGO 2024, Kidney Int 2024;105(4S):S157, and KDIGO 2022 diabetes-CKD, Kidney Int 2022;102(5S):S24 (verification/p-kidney-who.md)`

2. **File:** research/areas/05-clinical-conditions-symptoms.md (C2 row)
   - Old: `| C2 | Sodium in CKD | <2 g/day (<90 mmol/day; <5 g salt) | CKD | **B/C**: KDIGO Rec 3.3.2.1, 2C (confirmed via index extract, verification/v1-kidney-stones.md) | [R5][R5b] |`
   - New: `| C2 | Sodium in CKD | <2 g/day (<90 mmol/day; <5 g salt). Not for sodium-wasting nephropathy (KDIGO PP 3.3.2.1); KDIGO says the target "may not apply" with salt-wasting disease, malnutrition or extremely hot climatic conditions | CKD (no sodium target if the user reports salt-wasting kidney disease; clinician decides) | **B/C**: KDIGO 2024 Rec 3.3.2.1, 2C (primary PDF pp. S157, S211, verification/p-kidney-who.md) | [R5][R5b] |`

3. **File:** research/areas/05-clinical-conditions-symptoms.md (Unverified, line 345)
   - Old: `- KDIGO 2024 numbers (Rec 3.3.1.1 protein 0.8 g/kg/day in G3–G5, 2C; PP 3.3.1.1 >1.3 g/kg ceiling; Rec 3.3.2.1 sodium <2 g/day, 2C): wording confirmed via search-index extracts of the KDIGO PDF in verification/v1-kidney-stones.md. The primary page could not be opened (network block); re-read it before release.`
   - New: `- (Resolved) KDIGO 2024 numbers (Rec 3.3.1.1 protein 0.8 g/kg/day in G3–G5, 2C; PP 3.3.1.1 >1.3 g/kg ceiling; Rec 3.3.2.1 sodium <2 g/day, 2C; PP 3.3.2.1 no sodium restriction in sodium-wasting nephropathy) were confirmed against the primary KDIGO PDF, Kidney Int 2024;105(4S):S157 (verification/p-kidney-who.md). A KDIGO 2027 focused update on medications management is in progress; it does not cover diet.`

4. **File:** research/areas/05-clinical-conditions-symptoms.md (line 346)
   - Old: `(Resolved in verification/v1, search-index extract)`
   - New: `(Resolved; confirmed in the KDIGO 2024 PDF p. S157, verification/p-kidney-who.md)`

5. **File:** research/areas/08-hydration.md (R19 row)
   - Old: `| R19 | ADPKD (polycystic kidney disease) | 2-3 L/day water spread through the day, individualised, if eGFR is 30 or more and no contraindication to excreting a solute load (risk of fluid retention or dilutional hyponatraemia, e.g. thiazides, SSRIs, tricyclics). eGFR below 30: drink to thirst or individualised advice | Adults with ADPKD | C (KDIGO 2025 Rec 4.2.1.1, grade 2D; one RCT; PREVENT-ADPKD behavioural trial showed no eGFR benefit). The eGFR ≥25 figure appears only in KDIGO's clinician key-takeaways document; the recommendation says ≥30 (verification/v1-kidney-stones.md) | [42][76] |`
   - New: `| R19 | ADPKD (polycystic kidney disease) | At least 2-3 L/day of water spread through the day, individualised, if eGFR is 30 or more and no contraindication to excreting a solute load (KDIGO Table 11: regular diuretics, SSRIs, tricyclics; heart failure, chronic liver disease, nephrotic syndrome, oedema, chronic hyponatraemia; ultra-low-sodium or ultra-low-protein diet; voiding problems). eGFR below 30: drink to thirst or individualised advice; no extra water | Adults with ADPKD | C (KDIGO 2025 Rec 4.2.1.1, grade 2D; the only long-term trial, PREVENT-ADPKD, found no difference in kidney volume growth or eGFR decline). eGFR ≥25 is KDIGO's tolvaptan start threshold (Rec 4.1.1.1), not a water threshold (primary PDF pp. S36-S37, S124-S126, verification/p-kidney-who.md) | [42][76] |`

6. **File:** research/areas/08-hydration.md (Rule 8)
   - Old: `no thiazide, SSRI, tricyclic or other condition or drug that raises hyponatraemia risk **THEN** suggest 2-3 L/day spread through the day`
   - New: `no regular diuretic (including thiazides), SSRI or tricyclic, no fluid-restricting condition (heart failure, chronic liver disease, nephrotic syndrome, oedema), no known low sodium and no ultra-low-sodium or ultra-low-protein diet **THEN** suggest at least 2-3 L/day of water spread through the day`

7. **File:** research/areas/08-hydration.md (inputs table, line 138)
   - Old: `| ADPKD | Optional (essential if CKD is reported) | 2-3 L/day if eGFR ≥30 [42] |`
   - New: `| ADPKD | Optional (essential if CKD is reported) | At least 2-3 L/day if eGFR ≥30 [42] |`

8. **File:** research/areas/08-hydration.md (line 246)
   - Old: `- **KDIGO 2024 CKD guideline** advice on fluid intake: not found.`
   - New: `- **KDIGO 2024 CKD guideline** advice on fluid intake: none. The full guideline was searched (verification/p-kidney-who.md). It has no recommendation or practice point on daily fluid volume in CKD; hydration appears only in sick-day (dehydrating illness) and contrast guidance. Nouri sets no CKD fluid target unless a clinician enters one.`

9. **File:** research/areas/08-hydration.md (R16 row)
   - Old: `B for the exact EAU numbers (confirmed via search-index extracts, verification/v1-kidney-stones.md; primary page not opened)`
   - New: `B for the exact EAU numbers (consensus table, unrated); confirmed on uroweb.org, EAU Urolithiasis Guidelines 2026 edition, §4.2 Table 4.5 and §4.2.4 (water intake reduces recurrence, LE 1a; urine >2.5 L, Strong) (verification/p-kidney-who.md)`

10. **File:** research/areas/08-hydration.md (Remaining concerns, line 375)
    - Old: `EAU 2.5-3.0 L (urine >2.5 L) and KDIGO ADPKD 2-3 L at eGFR ≥30 were confirmed via search-index extracts in verification/v1-kidney-stones.md; the primary pages are still unopened.`
    - New: `EAU 2.5-3.0 L (urine >2.5 L; cystine >3 L) and KDIGO ADPKD "at least 2-3 L" at eGFR ≥30 were confirmed against the primary documents in verification/p-kidney-who.md.`

11. **File:** research/areas/01-longevity-everyday-health.md (R3 row)
    - Old: `do not use LSSS for family meals if a household member is at risk of hyperkalaemia [81].`
    - New: `do not use LSSS for family meals if a household member is at risk of hyperkalaemia [81]. WHO healthy diet fact sheet (2026): LSSS suit "people not at risk of hyperkalaemia", and "WHO recommends this intervention for settings where health systems have the capacity to detect promptly and manage potential cases of kidney disease" [68].`

12. **File:** research/areas/01-longevity-everyday-health.md (Unverified, line 287)
    - Old: `- **WHO 2025 salt-substitute guideline** details (conditional recommendation; exclusions) came from WHO pages and summaries found by web search, not the full guideline PDF [81]. Verification/v5 (PDF still not opened) found the extracts consistent: adults in the general population; no recommendation for pregnant women or children; kidney impairment excluded; no LSSS for family meals if a household member is at risk of hyperkalaemia.`
    - New: `- **WHO 2025 salt-substitute guideline** [81]: the conditional wording ("If choosing to use table salt, WHO suggests replacing regular table salt with lower-sodium salt substitutes that contain potassium") and the conditions (people not at risk of hyperkalaemia; health systems able to detect and manage kidney disease) are confirmed on the official WHO sodium and healthy-diet fact sheets (verification/p-kidney-who.md). The guideline PDF itself (iris.who.int) is still blocked. These points remain extract-based (v5): adults in the general population; no recommendation for pregnant women or children; kidney impairment excluded; no LSSS for family meals if a household member is at risk of hyperkalaemia; certainty of evidence.`

13. **File:** research/areas/03-body-composition.md (line 109)
    - Old: `its protein values were not read this session (see Unverified)`
    - New: `its protein values (Rec 3.3.1.1: 0.8 g/kg/day in G3–G5, 2C; PP 3.3.1.1: avoid >1.3 g/kg/day) were confirmed in the primary PDF (verification/p-kidney-who.md)`

14. **File:** research/areas/03-body-composition.md (line 288)
    - Old: `confirmed via search-index extracts in verification/v1 (primary not opened)`
    - New: `confirmed in the KDIGO 2024 PDF p. S157 (verification/p-kidney-who.md); dialysis 1.0–1.2 g/kg/day confirmed as KDIGO 2022 PP 3.1.2 (p. S24)`

15. **File:** research/areas/10-pregnancy-diabetes-vegan-refeeding-stones.md (line 103)
    - Old: `A web search summary says the EAU table gives 4–5 g/day (not opened).`
    - New: `EAU 2026 Table 4.5 gives "Limited NaCl content: 4–5g/day" (uroweb.org, opened; verification/p-kidney-who.md).`

16. **File:** research/areas/10-pregnancy-diabetes-vegan-refeeding-stones.md (line 231)
    - Old: `BMI 18–25, and a footnote`
    - New: `"Retain a normal BMI level" (EAU gives no numeric BMI range; the 18–25 figure in the web summary is not in the EAU table), and a footnote`
    - And in the same line, old: `it found oxalate restriction only under hyperoxaluria, rated Weak. Uroweb still not opened.)`
    - New: `uroweb.org 2026 edition was later opened (verification/p-kidney-who.md): all of these are confirmed; EAU §4.2.2 also tells all stone formers to limit or avoid excessive oxalate-rich foods (unrated), while oxalate restriction is rated Weak and only for hyperoxaluria.)`

17. **File:** research/gaps-and-crosscutting.md (line 32)
    - Old: `are now confirmed via search-index extracts of the KDIGO PDF (verification/v1); the primary page is still unopened.`
    - New: `are confirmed against the primary KDIGO PDF, p. S157 (verification/p-kidney-who.md).`

18. **File:** research/gaps-and-crosscutting.md (line 47)
    - Old: `Verification/v5 (WHO PDF still not opened; extracts consistent):`
    - New: `Verification/v5 and p-kidney-who (WHO guideline PDF on iris.who.int still blocked; the WHO fact sheets confirm the "suggests" wording and add the condition that health systems can detect and manage kidney disease):`

19. **File:** research/gaps-and-crosscutting.md (line 162)
    - Old: `| 05 | C1 KDIGO protein | Confirmed via search-index extracts of the KDIGO PDF (verification/v1); primary not opened. | B/C (KDIGO 2C; practice points C) |`
    - New: `| 05 | C1 KDIGO protein | Confirmed in the primary KDIGO 2024 PDF, p. S157 (verification/p-kidney-who.md). | B/C (KDIGO 2C; practice points C) |`

20. **File:** research/gaps-and-crosscutting.md (line 166)
    - Old: `| 08 | R16 EAU kidney-stone fluid targets | Intake 2.5-3.0 L confirmed via index extracts; urine target corrected to >2.5 L/24 h (Strong). Primary page not opened. | A for effect; B for exact numbers |`
    - New: `| 08 | R16 EAU kidney-stone fluid targets | Intake 2.5-3.0 L and urine >2.5 L/24 h (Strong) confirmed on uroweb.org, EAU 2026 edition (verification/p-kidney-who.md); water reduces recurrence, LE 1a. | A for effect; B for exact numbers |`

21. **File:** research/gaps-and-crosscutting.md (line 184)
    - Old: `EAU general measures (index extracts, verification/v1-kidney-stones.md) agree: balanced diet rich in vegetables and fibre; normal calcium 1-1.2 g/day (do not restrict); NaCl 4-5 g/day; animal protein 0.8-1.0 g/kg/day; normal BMI. Note: EAU puts oxalate restriction only under hyperoxaluria (Weak), so 10 Rule 21's oxalate "limit" list for all calcium-oxalate formers is stricter than EAU (grade C). Citrate is a prescription treatment, not an app rule. EAU and AUA 2026 primary texts not opened.`
    - New: `EAU general measures (2026 edition, opened; verification/p-kidney-who.md) agree: balanced diet rich in vegetables and fibre; normal calcium 1-1.2 g/day (do not restrict); NaCl 4-5 g/day (stricter than 10's 4-6 g); animal protein 0.8-1.0 g/kg/day; "retain a normal BMI level" (no number); avoid excessive vitamin supplements. Oxalate: EAU §4.2.2 tells all stone formers to limit or avoid excessive oxalate-rich foods (unrated); strict oxalate restriction is rated Weak and is for hyperoxaluria only. So 10 Rule 21's "limit oxalate-rich foods" matches EAU if it says "limit excess", not "avoid". Citrate is a prescription treatment, not an app rule. AUA 2026 primary text not opened.`

22. **File:** research/gaps-and-crosscutting.md (line 221)
    - Old: `1. KDIGO 2024 CKD protein targets (needed for 1.3). Confirmed via search-index extracts (verification/v1); full text still not opened.`
    - New: `1. KDIGO 2024 CKD protein targets (needed for 1.3). Resolved: confirmed in the full KDIGO PDF (verification/p-kidney-who.md).`

23. **File:** research/gaps-and-crosscutting.md (line 224)
    - Old: `4. EAU urolithiasis guideline numbers. Confirmed via search-index extracts (verification/v1; urine target corrected to >2.5 L/24 h); uroweb.org not opened.`
    - New: `4. EAU urolithiasis guideline numbers. Resolved: confirmed on uroweb.org, 2026 edition (verification/p-kidney-who.md); urine target >2.5 L/24 h (Strong); no numeric BMI range; full EAU update due 2028.`

24. **File:** research/gaps-and-crosscutting.md (line 225)
    - Old: `5. WHO 2025 salt-substitute guideline. Scope confirmed via extracts (verification/v5); 01 [81] is the single citation; PDF not opened.`
    - New: `5. WHO 2025 salt-substitute guideline. Wording and hyperkalaemia and health-system conditions confirmed on WHO fact sheets (verification/p-kidney-who.md); population scope (adults; no recommendation for pregnancy and children; kidney impairment excluded) still extract-only because the PDF on iris.who.int is blocked; 01 [81] is the single citation.`

25. **File:** research/README.md (protein conflict row, line 110)
    - Old: `confirmed via index extracts, v1-kidney-stones.md`
    - New: `confirmed in the KDIGO 2024 PDF p. S157, verification/p-kidney-who.md`

26. **File:** research/README.md (line 571)
    - Old: `(a) No primary page opened: allow kdigo.org, uroweb.org, diabetesjournals.org,`
    - New: `(a) KDIGO 2024 CKD, KDIGO 2022 diabetes-CKD, KDIGO 2025 ADPKD and EAU 2026 urolithiasis have now been opened (verification/p-kidney-who.md); the WHO 2025 salt-substitute PDF is on iris.who.int, which is still blocked. For the rest, no primary page opened: allow iris.who.int, diabetesjournals.org,`

27. **File:** research/verification/v1-kidney-stones.md (B1)
    - Old: `The **"eGFR ≥25"** figure appears only in KDIGO's *Key Takeaways for Clinicians* document, not in the recommendation.`
    - New: `In the KDIGO 2025 ADPKD guideline, **"eGFR ≥25"** is the tolvaptan start threshold (Rec 4.1.1.1, 1B), not a water-intake threshold (primary PDF opened later, verification/p-kidney-who.md). The recommendation says "at least 2–3 liters" of water per day.`

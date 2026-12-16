# P-medicines: primary-document check of medicine label claims (EMA product information, ANMDMR RCP/prospect, ANMDMR Nomenclator)

Checked 2026-12-16. Checker: verification subagent (p-medicines). Scope: every claim in verification/v3, verification/v4, areas/06, areas/11 and README that rested on a search snippet/summary/extract or was marked unverified/CANNOT OPEN, where the primary is an EMA EPAR product-information PDF or a Romanian RCP/prospect on www.anm.ro, plus how ANMDMR publishes its Nomenclator.

## Method and access

- Opened with `curl` and read with `pdftotext -layout` (files kept under the session scratchpad `pdfs/`). Quotes below are verbatim from those PDFs. Section numbers are the SmPC/RCP section in which the quote sits.
- **Reachable:** `www.anm.ro` (RCP/PRO PDFs and web pages), `www.ema.europa.eu` (product information and PSUSA/referral PDFs; one 429 rate-limit, then fine).
- **Not reachable:** `anm.ro` (bare host) and `nomenclator.anm.ro` (proxy: host not allowed). So the Nomenclator search page and its xlsx file could not be opened. Hosts outside this family (medicines.org.uk, gov.uk, hpra.ie, cima.aemps.es, bayer.com) were not tried.
- EMA product-information PDFs carry no "date of revision" line, so the version is given as the PDF creation/modification date (pdfinfo). Romanian RCPs carry section 10 "DATA REVIZUIRII TEXTULUI".
- **Important for the data model (new finding):** the date in an ANMDMR file name is **not** the text revision date. `rcp_2606_16.06.10.pdf` (Sintrom 4 mg) holds a text revised "Noiembrie 2025". File names keep the authorisation date while the content is replaced. Nouri must read section 10 of the PDF, not the URL, to know the version.

Documents opened (URL — version):
| Code | Document | URL | Version |
|---|---|---|---|
| D1 | Trombostop 2 mg RCP (acenocumarol), APP 14886/2023/01 | https://www.anm.ro/_/_RCP/RCP_14886_17.02.23.pdf | sect. 10: Februarie 2023 |
| D2 | Trombostop prospect | https://www.anm.ro/_/_PRO/PRO_14886_17.02.23.pdf | "revizuit în Februarie 2023" |
| D3 | Sintrom 4 mg RCP, APP 2606/2010/01 | https://www.anm.ro/_/_RCP/rcp_2606_16.06.10.pdf | sect. 10: Noiembrie 2025 |
| D4 | Sintrom 4 mg prospect | https://www.anm.ro/_/_PRO/pro_2606_16.06.10.pdf | "revizuit în noiembrie 2025" |
| D5 | Euthyrox RCP (APP 13813-13814/2021 etc.) | https://www.anm.ro/_/_RCP/RCP_13814_24.03.21.pdf | sect. 10: Martie 2023 |
| D6 | Euthyrox prospect | https://www.anm.ro/_/_PRO/PRO_13814_24.03.21.pdf | "revizuit în martie 2023" |
| D7 | Verospiron RCP (spironolactone), APP 11026/2018/01 | https://www.anm.ro/_/_RCP/RCP_11026_15.10.18.pdf | sect. 10: Octombrie 2018 |
| D8 | Sotret 10/20 mg RCP (isotretinoin), APP 14668-14669/2022 | https://www.anm.ro/_/_RCP/RCP_14669_30.09.22.pdf | sect. 10: Septembrie 2024 |
| D9 | Depakine 57.64 mg/ml sirop RCP (valproate), APP 11541/2019 | https://www.anm.ro/_/_RCP/RCP_11541_28.03.19.pdf | sect. 10: Februarie 2026 |
| D10 | Neurotop retard RCP (carbamazepine), APP 8466/2016 | https://www.anm.ro/_/_RCP/RCP_8466_04.01.16.pdf | sect. 10: Octombrie 2024 |
| D11 | Concerta RCP (methylphenidate), APP 5339-5340/2013 | https://www.anm.ro/_/_RCP/rcp_5340_31.01.13.pdf | sect. 10: Octombrie 2024 |
| D12 | Leponex 25/100 mg RCP (clozapine), APP 12018/2019 | https://www.anm.ro/_/_RCP/RCP_12018_21.06.19.pdf | sect. 10: Aprilie 2022 |
| D13 | Rybelsus EU product information (EN; RO version also checked) | https://www.ema.europa.eu/en/documents/product-information/rybelsus-epar-product-information_en.pdf ; …/ro/documents/…_ro.pdf | PDF 20 Apr 2026 |
| D14 | Wegovy EU product information | …/wegovy-epar-product-information_en.pdf | PDF 13 Oct 2026 |
| D15 | Mounjaro EU product information | …/mounjaro-epar-product-information_en.pdf | PDF 6 Aug 2026 |
| D16 | Xarelto EU product information | …/xarelto-epar-product-information_en.pdf | PDF 7 Aug 2026 |
| D17 | Forxiga EU product information | …/forxiga-epar-product-information_en.pdf | PDF 11 Nov 2025 |
| D18 | Jardiance EU product information | …/jardiance-epar-product-information_en.pdf | PDF 27 Jan 2026 |
| D19 | Xigduo (dapagliflozin/metformin) EU product information | …/xigduo-epar-product-information_en.pdf | PDF 11 Nov 2025 |
| D20 | Jentadueto (linagliptin/metformin) EU product information | …/jentadueto-epar-product-information_en.pdf | PDF 1 Apr 2026 |
| D21 | Bonviva 150 mg (ibandronic acid) EU product information | …/bonviva-epar-product-information_en.pdf | PDF 20 Feb 2024 |
| D22 | Fosavance (alendronate + colecalciferol) EU product information | …/fosavance-epar-product-information_en.pdf | PDF 10 Feb 2026 |
| D23 | Zyprexa (olanzapine) EU product information | …/zyprexa-epar-product-information_en.pdf | PDF 16 Feb 2026 |
| D24 | CMDh scientific conclusions, PSUSA/00000027/202407 (acenocoumarol) | https://www.ema.europa.eu/en/documents/psusa/acenocoumarol-cmdh-scientific-conclusions-grounds-variation-amendments-product-information-timetable-implementation-psusa-00000027-202407_en.pdf | CMDh Feb 2025; implementation 12 June 2025 |
| D25 | CHMP, elements for SmPCs of methylphenidate (ADHD) | https://www.ema.europa.eu/en/documents/referral/elements-recommended-inclusion-summaries-product-characteristics-methylphenidate-containing-medicinal-products-authorised-treatment-adhd-children-aged-six-years-and-above-and-adolescents_en.pdf | "Wording recommended by the CHMP on 22 January 2009" |
| D26 | ANMDMR home page (Nomenclator links) | https://www.anm.ro/ | fetched 2026-12-16 |
| D27 | "Politica ANMDMR privind actualizările paginii web" | https://www.anm.ro/_/INTERES%20PUBLIC/Politica%20ANMDMR%20privind%20actualiz%C4%83rile%20paginii%20web.pdf | undated PDF |

(Romanian RCP numbers for D3, D7-D12 were found with a site-restricted web search; the documents themselves were then opened.)

---

## 1. Vitamin K antagonists (acenocoumarol)

### 1.1 Trombostop RCP 14886 — v3 §3a; 06 ref 8; 06 Unverified; README §9 item 3
**Claim:** cranberry "interzis" and alcohol "nu trebuie să consume" (Mediately excerpt; CANNOT OPEN).
**Primary (D1, RCP 4.5, p. 6-7):** "Deoarece nici severitatea, nici semnele precoce de interacţiune nu pot fi prevăzute, pacienţii trataţi cu Trombostop şi în special cei cu disfuncţii hepatice nu trebuie să consume alcool etilic." and "Sucul de merișoare este interzis pacienților care primesc Trombostop din cauza riscului teoretic crescut de anticoagulare. Supravegherea medicală suplimentară și monitorizarea INR trebuie luate în considerare la orice pacient tratat cu Trombostop care utilizează regulat suc de merișoare. Nu se cunoaște dacă alte produse care conțin merișoare, ca de exemplu capsulele sau sucul concentrat, interacționează cu Trombostop. De aceea, aceeași precauție trebuie respectată și cu aceste produse."
RCP 4.4 (p. 5): "Creşterea INR a fost raportată la pacienţii care au luat glucozamină şi antagonişti ai vitaminei K orale."
RCP 4.5 (p. 6): "Vitamina E și corticosteroizii (de exemplu, metilprednisolon, prednison) pot diminua efectul anticoagulant al derivaților cumarinici."
**Prospect (D2, "Trombostop împreună cu alimente şi băuturi"):** "Evitaţi utilizarea de cantităţi mari de alcool etilic şi de alimente bogate în vitamina K, cum sunt legumele cu frunze verzi, spanacul, varza, varza creaţă, sucul de merișoare." Dosing section: response may change "dacă vă modificaţi dieta, în special dacă includeţi alimente bogate în vitamina K".
**Verdict: CONFIRMED.** Note the RCP (professional text) says no alcohol; the leaflet (patient text) says avoid large amounts. The RCP contains **no** sentence on vitamin K foods; the diet wording is in the leaflet. The Feb 2023 text does **not** yet contain the 2025 semaglutide interaction or anticoagulant-related nephropathy (grep: absent). Whether a newer Trombostop text exists could not be checked (Nomenclator blocked).
**Grade:** B (label wording, now read in full).

### 1.2 Sintrom in Romania — 06 Unverified "Whether 'Sintrom' is currently marketed in Romania"
**Primary (D3):** "AUTORIZAŢIE DE PUNERE PE PIAŢĂ NR. 2606/2010/01", Sintrom 4 mg; sect. 10 "Noiembrie 2025". RCP 4.5: "Deoarece nici severitatea, nici semnele precoce de interacţiune nu pot fi prevăzute, pacienţii trataţi cu Sintrom şi în special cei cu disfuncţii hepatice nu trebuie să consume alcool etilic." "Componente ale alimentelor cu conţinut ridicat de vitamina K — Alimentele cu conţinut ridicat de vitamina K pot diminua efectele acenocumarolului." Vitamin E is listed among medicines that "pot potenţa efectul anticoagulant al acenocumarolului". No cranberry sentence in the RCP or leaflet (D4: "Evitaţi utilizarea de cantităţi mari de alcool etilic şi de alimente bogate în vitamina K, cum sunt legumele cu frunze verzi, spanacul, varza, varza creaţă.").
**Verdict: CORRECTED (partly).** Sintrom 4 mg holds a Romanian authorisation with a product text revised Nov 2025. Actual marketing (supply) status is **STILL CANNOT OPEN** (needs the Nomenclator). The two Romanian VKA labels disagree on the direction of vitamin E (Sintrom: potentiates; Trombostop: diminishes); both name it, so the app should treat vitamin E as "ask the clinic first".

### 1.3 Acenocoumarol + semaglutide (EMA PSUSA) — v3 §3f; 06 Rule 3; README §5.4 item 1
**Primary (D24, Scientific conclusions):** "the PRAC considers a causal relationship between the International normalized ratio decreased and concomitant use of acenocoumarol and semaglutide is at least a reasonable possibility." Annex, SmPC 4.5: "Semaglutide may impair acenocoumarol absorption due to its effect to delay gastric emptying." 4.8: "Anticoagulant-related nephropathy" (frequency not known). Timetable: "Adoption of CMDh position: February 2025 CMDh meeting"; "Transmission to National Competent Authorities 13 April 2025"; "Implementation of the position by the Member … 12 June 2025".
Implemented in Romania: D3 RCP 4.5 "Semaglutida poate afecta absorbția acenocumarolului, din cauza efectului său de întârziere a evacuării gastrice." D4 leaflet lists "semaglutida, un medicament utilizat pentru scăderea concentrației de zahăr din sânge" among medicines that reduce the effect.
Also D13 Rybelsus SmPC 4.5: "cases of decreased INR have been reported during concomitant use of acenocoumarol and semaglutide. Upon initiation of semaglutide treatment in patients on warfarin or other coumarin derivatives, frequent monitoring of INR is recommended."
**Verdict: CONFIRMED** (now verbatim; dates: CMDh Feb 2025, implementation 12 June 2025, so "PSUSA 2024" refers to the PSUR period, not the decision date). Applies to warfarin users too, per the Rybelsus SmPC.
**Grade:** B.

### 1.4 06 A4 "Vitamin E not found in label excerpts"
**Verdict: CORRECTED.** Vitamin E is named in both Romanian acenocoumarol RCPs (1.1, 1.2), with opposite stated directions. Glucosamine is in both RCPs (4.4).

---

## 2. Levothyroxine (Euthyrox, Romania) — v3 §1d; 06 A12, Rule 9; README §5.5 item 1

**Primary (D5 RCP 4.2):** "Dozele zilnice se pot administra în priză unică, dimineaţa, pe nemâncate, cu o jumătate de oră înainte de micul dejun, preferabil cu o cantitate mică de lichid".
**RCP 4.5:** "Răşinile schimbătoare de ioni (cum sunt colestiramină, colestipol) inhibă absorbţia levotiroxinei sodice. De aceea, Euthyrox trebuie administrat cu 4 - 5 ore înaintea administrării unor medicamente din această clasă." and "Aluminiu, fier și săruri de calciu … levotiroxina trebuie administrată cu cel puţin 2 ore înaintea administrării medicamentelor pe bază de aluminiu. Acest lucru se aplică şi pentru medicamentele care conţin fer şi săruri de calciu." "Produsele pe bază de soia pot reduce asorbţia intestinală a levotiroxinei. De aceea, o ajustare a dozei de Euthyrox poate fi necesară". No coffee statement.
**Leaflet (D6):** same "cu cel puţin jumătate de oră înainte de micul dejun"; iron and calcium "cu cel puţin 2 ore înainte".
**Verdict: CORRECTED (precision).** The v3 excerpt "4-5 hours before" refers to **cholestyramine/colestipol only**. For calcium, iron and aluminium the Romanian label says **at least 2 h** (levothyroxine first). The UK SmPC (v3 excerpt) says 4-5 h. Nouri's ≥4 h rule is stricter than the Romanian label; keep it as a safe default but state the Romanian wording. Soy is in the EU (Romanian) label, so "soy is in US/Canadian labels" is incomplete. Coffee: still not in any label seen.
**New (D13 Rybelsus 4.5):** "Total exposure (AUC) of thyroxine … was increased by 33% following administration of a single dose of levothyroxine. … Monitoring of thyroid parameters should be considered when treating patients with semaglutide at the same time as levothyroxine." Not in the research files.
**Grade:** B.

---

## 3. Oral bisphosphonates — v3 §2a, §2c; 06 A14, Rule 10; README §5.5 item 2

### 3.1 Alendronate (D22 Fosavance SmPC 4.2)
"FOSAVANCE must be taken with water only (not mineral water) at least 30 minutes before the first food, beverage, or medicinal product (including antacids, calcium supplements and vitamins) of the day." "…swallowed after getting up for the day with a full glass of water (not less than 200 ml)." "Patients should not lie down for at least 30 minutes after taking FOSAVANCE and until after the first food of the day." "FOSAVANCE should not be taken at bedtime or before arising for the day."
**Verdict: CONFIRMED** (EU text read in full). "Not mineral water" is explicit in the EU label; add "full glass, ≥200 ml".

### 3.2 Ibandronate 150 mg (D21 Bonviva SmPC)
4.2: "Bonviva should be taken after an overnight fast (at least 6 hours) and 1 hour before the first food or drink (other than water) of the day (see section 4.5) or any other oral medicinal products or supplementation (including calcium)." "swallowed whole with a glass of water (180 to 240 ml) while the patient is sitting or standing in an upright position. Water with a high concentration of calcium should not be used. If there is a concern regarding potentially high levels of calcium in the tap water (hard water), it is advised to use bottled water with a low mineral content." "Patients should not lie down for 1 hour after taking Bonviva." 4.3: "Inability to stand or sit upright for at least 60 minutes". 4.5: "patients should not take other oral medicinal products for at least 6 hours before taking Bonviva and for 1 hour following intake".
**Verdict: CONFIRMED** (v3 correction to 60 min is right). Additions: no other oral medicines/supplements for 6 h before; avoid hard/high-calcium water.
**Grade:** B (label, read in full).

---

## 4. Metformin — v3 §4a, §4b; 06 Summary 6, A16, ref 81; README inputs table

**Primary (D19 Xigduo SmPC 4.4):** "Vitamin B12 decrease/deficiency — Metformin may reduce vitamin B12 serum levels. The risk of low vitamin B12 levels increases with increasing metformin dose, treatment duration, and/or in patients with risk factors known to cause vitamin B12 deficiency. In case of suspicion of vitamin B12 deficiency (such as anaemia or neuropathy), vitamin B12 serum levels should be monitored. Periodic vitamin B12 monitoring could be necessary in patients with risk factors for vitamin B12 deficiency." 4.8 table lists "Vitamin B12 decrease/deficiency" in the second ("common") frequency column. D20 Jentadueto 4.4 carries the same paragraph.
**Alcohol (D19):** 4.3 "acute alcohol intoxication, alcoholism"; 4.4 "Other risk factors for lactic acidosis are excessive alcohol intake, hepatic insufficiency, inadequately controlled diabetes, ketosis, prolonged fasting"; 4.5 "Alcohol intoxication is associated with an increased risk of lactic acidosis, particularly in the case of fasting, malnutrition or hepatic impairment … Consumption of alcohol and medicinal products containing alcohol should be avoided."
**Verdict: CONFIRMED** (B12 wording, "common", no interval). Alcohol: CONFIRMED and **stronger** than v3 wording: EU text says alcohol "should be avoided". The EMA procedural-steps PDFs (dates 02/03/2023, WS/2544) were **not opened** (STILL CANNOT OPEN in this run: not fetched); the current SmPC text makes them non-critical.
**Grade:** B (label).

---

## 5. Oral semaglutide — v4 item 1; 06 A24, Rule 12, ref 51, Summary 5

**Primary (D13 Rybelsus 4.2, EN and RO):** "This medicinal product should be taken on an empty stomach after a recommended fasting period of at least 8 hours (see section 5.2)." "It should be swallowed whole with a sip of water (up to half a glass of water equivalent to 120 mL). Tablets should not be split, crushed or chewed". "Patients should wait at least 30 minutes before eating, drinking or taking other oral medicinal products. Waiting less than 30 minutes decreases the absorption of semaglutide". RO: "post alimentar de cel puțin 8 ore", "echivalent cu 120 ml", "cel puțin 30 de minute". Strengths (sect. 1): 1.5, 4, 9, 25, 50 mg; 4.1: type 2 diabetes only; 4.2: "The recommended single daily maintenance doses are 4 mg, 9 mg, 25 mg and 50 mg."
**D14 Wegovy (EU, PDF Oct 2026):** EU-authorised "Wegovy 1.5 mg / 4 mg / 9 mg / 25 mg tablets", 4.2 identical wording (8 h fast, 120 mL, 30 min). Also a new "Wegovy 7.2 mg" injection strength.
**Verdict: CONFIRMED.** Corrections of detail: 25/50 mg are EU Rybelsus strengths for type 2 diabetes (v4 could not confirm); Wegovy tablets are **EU**-authorised (v4 cited only the US product).
**Grade:** A (label read in full).

---

## 6. Tirzepatide and oral contraceptives — v4 item 6; 06 A23; README §9 item 3

**Primary (D15 Mounjaro SmPC 4.5):** "Administration of a combination oral contraceptive (0.035 mg ethinyl estradiol plus 0.25 mg norgestimate …) in the presence of a single dose of tirzepatide (5 mg) resulted in a reduction of oral contraceptive Cmax and area under the curve (AUC). Ethinyl estradiol Cmax was reduced by 59 % and AUC by 20 % … This reduction in exposure after a single dose of tirzepatide is not considered clinically relevant. No dose adjustment of oral contraceptives is required." 4.6: "Women of childbearing potential are recommended to use contraception when treated with tirzepatide." "Tirzepatide should be discontinued at least 1 month before a planned pregnancy". No barrier-method / 4-week advice anywhere in the EU PI (grep "barrier": absent).
**Verdict: CORRECTED.** The EU SmPC (Aug 2026) does **not** contain the 4-week non-oral/barrier advice; it says no OC dose adjustment is required. The 4-week advice is UK MHRA / Australian TGA / Lilly US precaution only. For Romanian users, the app should present it as "some regulators (UK, Australia) advise…; ask your doctor", grade C for the EU, and add the EU 4.6 points (use contraception; stop ≥1 month before planned pregnancy).

---

## 7. Rivaroxaban — v4 item 2; 06 A5, ref 10

**Primary (D16, Xarelto 15 mg / 20 mg SmPC 4.2):** "The tablets are to be taken with food (see section 5.2)." "After the administration of crushed Xarelto 15 mg or 20 mg film-coated tablets, the dose should be immediately followed by food." 2.5 mg and 10 mg: "The tablets can be taken with or without food". Patient card text: "2.5 mg can be taken with or without food - 10 mg can be taken with or without food - 15 mg must be taken with food - 20 mg must be taken with food".
**Verdict: CONFIRMED** (EU text, Aug 2026; supersedes the Dec 2022 Bayer copy cited).

---

## 8. SGLT2 inhibitors — v4 item 7; 06 A27; README hard rule 5; README §9 item 3 "EU SGLT2i 4.4 full text"

**Primary (D17 Forxiga 4.4):** "Patients who may be at higher risk of DKA include patients with a low beta-cell function reserve (e.g. type 2 diabetes patients with low C-peptide or latent autoimmune diabetes in adults (LADA) or patients with a history of pancreatitis), patients with conditions that lead to restricted food intake or severe dehydration, patients for whom insulin doses are reduced and patients with increased insulin requirements due to acute medical illness, surgery or alcohol abuse. SGLT2 inhibitors should be used with caution in these patients." "Treatment should be interrupted in patients who are hospitalised for major surgical procedures or acute serious medical illnesses. … Measurement of blood ketone levels is preferred to urine." D18 Jardiance 4.4: same text with "ketoacidosis" (not only DKA). D19 Xigduo: same.
**Verdict: CONFIRMED.** EU 4.4 does not name "ketogenic" or "low-carbohydrate" diets (grep: absent in all three). v4's split (A for restricted intake/dehydration/alcohol; B for keto block from US label + ADA) stands, now from full text.

---

## 9. Spironolactone — v4 item 3; 06 A11

**Primary (D7 Verospiron RCP 4.4, Oct 2018):** "Utilizarea concomitentă a spironolactonei cu alte diuretice care economisesc potasiu, inhibitori ai enzimei de conversie a angiotensinei (ECA), antiinflamatoare nesteroidiene, antagoniști ai angiotensinei II, blocanți de aldosteron, heparină, heparină cu greutate moleculară mică sau alte medicamente sau afecțiuni cunoscute că determină hiperkaliemie, suplimente de potasiu, o dietă bogată ȋn potasiu sau substituenți de sare care conțin potasiu, poate duce la hiperkaliemie severă." Under "Hiperkaliemia la pacienții cu insuficienţă cardiacă severă": "Trebuie evitată utilizarea suplimentelor de potasiu cu administrare orală la pacienţii cu kaliemie >3,5 mEq/L. … Întrerupeţi tratamentul dacă kaliemia este >5 mEq/L sau creatininemia >4 mg/dl".
**Verdict: CONFIRMED** (Romanian label, full text; the ">5" stop is in the severe heart-failure paragraph, as v4 said).
**Eplerenone:** not checked (no Romanian RCP looked up; UK SmPC outside family).

---

## 10. Lithium — v4 item 5; 06 A15

No Romanian lithium RCP was found by site search of anm.ro (results were other products mentioning lithium interactions). Lithium is not centrally authorised, so no EMA PI exists. **STILL CANNOT OPEN** (Romanian label). Open question for the Nomenclator: is any lithium product authorised in Romania? If none, users may hold imported products (e.g. Priadel), and the UK label (v4 excerpts) remains the only source.

---

## 11. Area 11 label items

### 11.1 Isotretinoin — 11 G1, Summary 8, [M2]; 11 Unverified; 11 line 173; 11 modifiers "pregnancy-prevention … not re-opened"
**Primary (D8 Sotret RCP, rev. Sept 2024):** 4.3: "Isotretinoin este contraindicat la femeile aflate la vârsta fertilă, cu excepția cazului în care toate condițiile Programului de prevenire a sarcinii sunt îndeplinite"; "Isotretinoin este contraindicat, de asemenea, la pacienții - cu insuficiență hepatică - cu valori ale lipidemiei excesiv de mari - cu hipervitaminoză A - cărora li se administrează tratament concomitent cu tetracicline". Also: "Sotret conține ulei de soia … Prin urmare, Sotret este contraindicat la pacienții cu alergie la arahide sau la soia." 4.4: "Concentrațiile serice ale lipidelor (în condiții de repaus alimentar) trebuie verificate înaintea tratamentului, la o lună după începerea tratamentului și apoi la intervale de 3 luni"; "Concentrații mai mari de 800 mg/dl sau 9 mmol/l sunt asociate uneori cu pancreatita acută, care poate fi letală."; "La pacienții cu diabet zaharat, obezitate, alcoolism sau tulburare metabolică lipidică … pot fi necesare verificări mai frecvente ale lipidemiei și/sau ale glicemiei." 4.5: "Pacienții nu trebuie să utilizeze vitamina A ca medicație concomitentă, din cauza riscului de dezvoltare a hipervitaminozei A."
**Verdict:** G1 vitamin A — **CONFIRMED** (4.3 and 4.5). Pancreatitis threshold — **FOUND: >800 mg/dL (9 mmol/L)**. Monitoring interval — **FOUND** (baseline, 1 month, then every 3 months). Pregnancy-prevention programme — **CONFIRMED**. Alcohol (G3) — **CONFIRMED that no label statement exists** beyond "alcoholism" as a reason for more frequent checks. New: some isotretinoin capsules contain soybean oil → contraindicated in peanut/soy allergy (product-specific; relevant to Nouri's allergy input). Grade for G1 can rise C → B.

### 11.2 Valproate — 11 Unverified; modifiers
**Primary (D9 Depakine RCP, rev. Feb 2026):** "Valproatul este prescris și eliberat din farmacie conform cu Programul de Prevenire a Sarcinii". Male patients: "Un studiu observațional retrospectiv sugerează un risc crescut de apariție a tulburărilor de neurodezvoltare (TND) la copiii concepuți de bărbați care urmau tratament cu medicamente care conțin valproat în cele trei luni dinaintea momentului concepției". 4.4: "Pacienţii trebuie atenţionaţi asupra riscului de creştere în greutate la începutul tratamentului şi trebuie adoptate strategii adecvate pentru a reduce la minimum acest risc"; "Consumul de alcool etilic nu este recomandat în timpul tratamentului cu valproat."; hypocarnitinaemia paragraph lists "afectare a aportului nutrițional de carnitină" as a risk factor and "Suplimentarea cu carnitină trebuie luată în considerare atunci când se observă simptome de hipocarnitinemie." 4.8: "*Creşterea în greutate trebuie supravegheată cu atenţie, deoarece este un factor pentru apariţia sindromului de ovar polichistic".
**Verdict: CONFIRMED** (PPP) plus new label points: alcohol not recommended; weight-gain counselling; carnitine; paternal exposure warning. The weight-gain frequency category was not extracted (table layout); "Creştere în greutate" is listed under Metabolism.

### 11.3 Carbamazepine + grapefruit — 11 H1 "SmPC wording was not found"; 11 Unverified
**Primary (D10 Neurotop retard RCP 4.5, rev. Oct 2024):** "Alte interacţiuni: suc de grepfrut, nicotinamidă (la adulţi, numai în doze mari)" (listed among agents that may raise carbamazepine levels); 4.2: tablets may be dispersed in "suc de portocale sau lapte dar nu suc de grepfruit".
**Verdict: CORRECTED (found).** Grapefruit is in a Romanian carbamazepine RCP. A stronger sentence ("trebuie evitat pe toată perioada tratamentului") appeared only in a search snippet of another RCP and was not opened.

### 11.4 Methylphenidate 6-month monitoring — 11 J2, Summary 4, [M23]
**Primary (D25, CHMP 22 Jan 2009):** "height, weight and appetite should be recorded at least 6 monthly with maintenance of a growth chart"; "Patients who are not growing or gaining height or weight as expected may need to have their treatment interrupted." **D11 Concerta RCP (rev. Oct 2024):** "Înălţimea, greutatea şi apetitul alimentar trebuie măsurate, în cazul copiilor, cel puţin o dată la 6 luni şi trebuie să se regăsească într-un grafic de creştere"; and "se recomandă ca pacienţii să evite consumul de alcool etilic în timpul tratamentului" (alcohol >10% increases release from the tablets in vitro).
**Verdict: CONFIRMED.** New: label says avoid alcohol (relevant to adult users and 16-17-year-olds).

### 11.5 Olanzapine monitoring — 11 K2, [M31]; 11 Unverified (adolescent weight gain)
**Primary (D23 Zyprexa SmPC 4.4):** "measuring of blood glucose at baseline, 12 weeks after starting olanzapine treatment and annually thereafter"; "Weight should be monitored regularly, e.g. at baseline, 4, 8 and 12 weeks after starting olanzapine treatment and quarterly thereafter."; lipids "at baseline, 12 weeks after starting olanzapine treatment and every 5 years thereafter." 4.8: "Clinically significant weight gain (≥ 7 %) appears to occur more frequently in the adolescent population compared to adults with comparable exposures." Smoking (4.2/4.5): "The metabolism of olanzapine may be induced by smoking. Clinical monitoring is recommended and an increase of olanzapine dose may be considered if necessary".
**Verdict: CONFIRMED** (glucose schedule). Additions: weight and lipid schedules; adolescent ≥7% gain more frequent.

### 11.6 Clozapine — 11 K3, K4, [M32]; 11 Unverified ("1.5-fold", "3-5 days")
**Primary (D12 Leponex RCP 4.5, rev. Apr 2022):** "Deoarece concentraţia plasmatică a clozapinei este crescută de consumul de cafeină şi scăzută cu aproape 50% ulterior, în a 5-a zi a perioadei fără cafeină, pot fi necesare modificări ale dozei de clozapină atunci când apare o modificare în obiceiul privind consumul de cafeină. În cazurile de întrerupere bruscă a fumatului, concentraţiile plasmatice de clozapină pot creşte, aceasta ducând la o creştere a reacţiilor adverse."
**Verdict:** K4 smoking — **CONFIRMED** in the Romanian label (abrupt cessation raises levels). The e-cigarette wording attributed to UK Zaponex is **not** in the Romanian Leponex RCP (UK label not opened: outside family). K3 caffeine — **CORRECTED (strengthened):** the label effect (≈50% fall by day 5 of a caffeine-free period) is larger than the Hägg single-dose study; grade C → B for "keep caffeine steady".

### 11.7 Not in this family / not attempted
Lamotrigine labels [M14], prednisolone SmPC [M20], Vyvanse CMI [M24], eplerenone, UK Priadel: not looked up in this run (no Romanian RCP searched; non-EMA hosts). Status unchanged.

---

## 12. ANMDMR Nomenclator: format, URL, update, terms — v4 item 11; 06 data table; 06 Unverified; README §9 item 7

**Primary (D26, www.anm.ro home page HTML):** link text "descarcă nomenclatorul în format xlsx" → `http://nomenclator.anm.ro/files/nomenclator.xlsx`; search tool "caută medicament" / "Nomenclatorul medicamentelor de uz uman" → `https://nomenclator.anm.ro/medicamente`. Medical devices have separate xlsx files (`https://dispozitive.anm.ro/files/nomenclator-f1f2.xlsx`, `…/nomenclator-f1mdr-f2ivdr.xlsx`). Footer: "Copyright © 2000-2020 - Agenția Națională a Medicamentului și a Dispozitivelor Medicale din România". No open-data licence or reuse statement on the page.
**Primary (D27, web-update policy):** "Actualizările de rutină vor avea loc cel puțin lunar, cu actualizări suplimentare făcute prompt pentru a reflecta schimbările sau evoluțiile semnificative." "PIP, RCP și RPE vor fi actualizate imediat după acordarea unei noi autorizații de introducere pe piață (APP) pentru un medicament sau orice altă acțiune de reglementare conexă relevantă." "Versiunile revizuite ale PIP, RCP și RPE vor fi puse la dispoziție pe website-ul nostru împreună cu versiunile anterioare pentru a asigura transparența și trasabilitatea."
**Observed:** RCP/PRO PDFs keep the original file name while the content is replaced (Sintrom file dated 2010 holds a Nov 2025 text).
**Verdict: CORRECTED.** A bulk **xlsx download exists** (v4 "no bulk export found" is wrong). Its columns, the update frequency of the xlsx itself and reuse terms are **STILL CANNOT OPEN** (nomenclator.anm.ro not allowed in this session). No API found. Reuse terms: none published on the pages seen; Law 179/2022 (open data) not checked. Action: allow `nomenclator.anm.ro`, download the xlsx, record columns (expect CIM, name, DCI, form, strength, ATC, holder, dispensing class, RCP/PRO links) and ask ANMDMR about reuse.

---

## Summary table

| # | Claim (file/id) | Primary | Verdict |
|---|---|---|---|
| 1.1 | Trombostop RCP 14886 (v3 3a; 06 ref 8, Unverified; README §9) | D1, D2 | CONFIRMED (alcohol "nu trebuie să consume"; cranberry "interzis"); Feb 2023 text lacks semaglutide |
| 1.2 | Sintrom in Romania (06 Unverified) | D3, D4 | CORRECTED: authorised, text rev. Nov 2025; marketing status STILL CANNOT OPEN |
| 1.3 | Acenocoumarol + semaglutide (v3 3f; 06 Rule 3) | D24, D3, D13 | CONFIRMED; CMDh Feb 2025, implemented by 12 Jun 2025; in RO Sintrom RCP |
| 1.4 | "Vitamin E not found" (06 A4) | D1, D3 | CORRECTED: in both RO labels, opposite directions |
| 2 | Romanian Euthyrox (v3 1d; 06 A12, Rule 9) | D5, D6 | CORRECTED: Fe/Ca/Al ≥2 h; 4-5 h is for resins; soy in EU label |
| 2b | Levothyroxine + semaglutide (new) | D13 | NEW: thyroxine AUC +33% |
| 3.1 | Alendronate (v3 2a; 06 A14) | D22 | CONFIRMED (+ not mineral water, ≥200 ml) |
| 3.2 | Ibandronate 60 min (v3 2c) | D21 | CONFIRMED (+ 6 h no other oral meds before; hard water) |
| 4 | Metformin B12 and alcohol (v3 4a/4b; 06 Summary 6) | D19, D20 | CONFIRMED; alcohol "should be avoided" |
| 4b | EMA procedural steps (06 ref 81 dates) | – | STILL CANNOT OPEN (not fetched) |
| 5 | Rybelsus / Wegovy tablets (v4 1; 06 A24, Rule 12) | D13, D14 | CONFIRMED; 25/50 mg are EU T2D strengths; Wegovy tablets EU-authorised |
| 6 | Tirzepatide + pill (v4 6; 06 A23) | D15 | CORRECTED: EU SmPC says no OC adjustment; 4-week advice is UK/AU only |
| 7 | Rivaroxaban with food (v4 2; 06 A5, ref 10) | D16 | CONFIRMED (Aug 2026 EU text) |
| 8 | SGLT2i 4.4 (v4 7; 06 A27) | D17-D19 | CONFIRMED; EU text silent on ketogenic diet |
| 9 | Spironolactone K (v4 3; 06 A11) | D7 | CONFIRMED |
| 10 | Lithium Romanian label (v4 5; 06 A15) | – | STILL CANNOT OPEN (no RO RCP found) |
| 11.1 | Isotretinoin (11 G1, G3, line 173, Unverified) | D8 | CONFIRMED + FOUND 800 mg/dL / 9 mmol/L; lipid checks 0/1/3-monthly; soy/peanut CI |
| 11.2 | Valproate PPP (11 Unverified) | D9 | CONFIRMED (+ alcohol not recommended, weight counselling, carnitine) |
| 11.3 | Carbamazepine grapefruit (11 H1) | D10 | CORRECTED: found in RO RCP |
| 11.4 | Methylphenidate 6-monthly (11 J2, [M23]) | D25, D11 | CONFIRMED (+ avoid alcohol) |
| 11.5 | Olanzapine glucose schedule (11 K2, [M31]) | D23 | CONFIRMED (+ weight/lipid schedules, adolescents) |
| 11.6 | Clozapine smoking/caffeine (11 K3, K4, [M32]) | D12 | CONFIRMED smoking; CORRECTED caffeine (≈50% fall by day 5); e-cig not in RO label |
| 12 | ANMDMR Nomenclator access (v4 11; 06 table; README §9 item 7) | D26, D27 | CORRECTED: xlsx download exists; content/terms STILL CANNOT OPEN |

Counts: CONFIRMED 14 (1.1, 1.3, 3.1, 3.2, 4, 5, 7, 8, 9, 11.1, 11.2, 11.4, 11.5, 11.6 smoking). CORRECTED 7 (1.2, 1.4, 2, 6, 11.3, 11.6 caffeine, 12). NEW items not in the files: levothyroxine + semaglutide; valproate alcohol/carnitine/paternal warning; methylphenidate alcohol; isotretinoin soy/peanut. STILL CANNOT OPEN 4 (current acenocoumarol marketing status and any Trombostop text newer than Feb 2023; Nomenclator xlsx columns and reuse terms; Romanian lithium label; EMA metformin procedural-steps PDFs, not fetched).

**Superseding versions noted:** Xarelto EU PI Aug 2026 supersedes Bayer Dec 2022/Jul 2023 copies (06 ref 10). Rybelsus EU PI Apr 2026 and Wegovy EU PI Oct 2026 (oral Wegovy now EU-authorised). Mounjaro EU PI Aug 2026 (no 4-week OC advice). Sintrom RO text Nov 2025 already carries the 2025 PSUSA changes; Trombostop RO text (Feb 2023) does not, so it may be superseded by a version not visible without the Nomenclator. Methylphenidate CHMP wording dates from 2009 but is current in the Concerta RCP of Oct 2024.

---

## Corrections to apply

1. **File:** `research/areas/06-medications-supplements.md` (header, line 9)
   - Old: `- Romanian product documents (e.g. the Trombostop SmPC) were located by search but not opened. Their content is marked "(search summary)" or listed under Unverified.`
   - New: `- Romanian product documents were opened in verification/p-medicines.md (2026-12-16): Trombostop RCP/prospect (rev. Feb 2023), Sintrom 4 mg RCP/prospect (rev. Nov 2025), Euthyrox RCP/prospect (rev. Mar 2023), Verospiron RCP (rev. Oct 2018). Note: the date in an anm.ro file name is the authorisation date, not the text revision date; read RCP section 10.`

2. **File:** `research/areas/06-medications-supplements.md` (A4, evidence cell)
   - Old: `UK warfarin SmPC and UK Sinthrome/Romanian Trombostop leaflets say avoid cranberry products (search excerpts; primaries not opened). Vitamin E not found in label excerpts.`
   - New: `UK warfarin SmPC and UK Sinthrome leaflet say avoid cranberry products (search excerpts). Romanian Trombostop RCP 4.5 (opened, rev. Feb 2023): cranberry juice "este interzis", same precaution for cranberry capsules/concentrate, and patients "nu trebuie să consume alcool etilic"; Romanian Sintrom RCP 4.5 (rev. Nov 2025): same alcohol sentence. Vitamin E is named in both Romanian RCPs (Sintrom: may potentiate; Trombostop: may diminish the effect); glucosamine in both (4.4).`

3. **File:** `research/areas/06-medications-supplements.md` (Rule 3)
   - Old: `For cranberry juice or supplements, advise avoiding them (UK warfarin SmPC, UK Sinthrome and Romanian Trombostop leaflets, search excerpts; verification/v3).`
   - New: `For cranberry juice or supplements, advise avoiding them (Romanian Trombostop RCP 4.5: "interzis"; UK warfarin SmPC; verification/p-medicines).`
   - Old (same rule): `(INR may fall because of delayed gastric emptying; extract only).`
   - New: `(INR may fall because of delayed gastric emptying; CMDh position Feb 2025, implementation 12 June 2025; already in the Romanian Sintrom RCP rev. Nov 2025; Rybelsus SmPC 4.5 adds "frequent monitoring of INR is recommended" for warfarin or other coumarins).`

4. **File:** `research/areas/06-medications-supplements.md` (Unverified list)
   - Old: `- Exact Romanian SmPC text for Trombostop (acenocoumarol) section 4.5 on diet, alcohol, cranberry. We confirmed the product exists (RCP 14886, 2 mg) only by search summary [8]. Verification/v3 search excerpts (via Mediately) suggest cranberry juice is "interzis" and patients "nu trebuie să consume alcool etilic"; RCP not opened. Whether "Sintrom" is currently marketed in Romania: unverified.`
   - New: `- Romanian acenocoumarol labels: Trombostop RCP 14886 (rev. Feb 2023) and Sintrom 4 mg RCP 2606 (rev. Nov 2025) opened in verification/p-medicines (cranberry "interzis", no alcohol, vitamin E and glucosamine named). Still open: whether a Trombostop text newer than Feb 2023 (with the 2025 semaglutide interaction) exists, and which acenocoumarol products are actually marketed (needs the ANMDMR Nomenclator).`

5. **File:** `research/areas/06-medications-supplements.md` (ref 8)
   - Old: `(not opened; anm.ro blocked in v3 check. Search excerpts of the RCP/PIL suggest cranberry juice is "interzis" and patients "nu trebuie să consume alcool etilic", especially with liver dysfunction; confirm before use).`
   - New: `(opened 2026-12-16 at https://www.anm.ro/_/_RCP/RCP_14886_17.02.23.pdf, text rev. Feb 2023, section 4.5: "Sucul de merișoare este interzis pacienților care primesc Trombostop"; "pacienţii trataţi cu Trombostop şi în special cei cu disfuncţii hepatice nu trebuie să consume alcool etilic"; verification/p-medicines). Also Sintrom 4 mg RCP, APP 2606/2010/01, rev. Nov 2025: https://www.anm.ro/_/_RCP/rcp_2606_16.06.10.pdf.`

6. **File:** `research/areas/06-medications-supplements.md` (Modifiers, Region)
   - Old: `same INN (e.g. acenocoumarol) is Trombostop in Romania (search summary) and Sintrom in Spain [7, 8].`
   - New: `same INN (e.g. acenocoumarol) is Trombostop 2 mg and Sintrom 4 mg in Romania (both authorised; RCPs opened in verification/p-medicines) and Sintrom in Spain [7, 8].`

7. **File:** `research/areas/06-medications-supplements.md` (A12)
   - Old: `Keep calcium, iron, magnesium and antacids at least 4 h apart (UK SmPC: 4-5 h); keep high-fibre/soy foods and coffee well apart (SmPC wording on coffee not found; soy is in US/Canadian labels).`
   - New: `Keep calcium, iron, magnesium and antacids at least 4 h apart (UK SmPC: 4-5 h; the Romanian Euthyrox RCP 4.5 says levothyroxine "cel puţin 2 ore" before aluminium, iron and calcium products and 4-5 h before cholestyramine/colestipol; Nouri keeps the stricter 4 h); keep high-fibre/soy foods and coffee well apart (soy is in the Romanian Euthyrox RCP 4.5 as reducing absorption; no label wording on coffee found).`

8. **File:** `research/areas/06-medications-supplements.md` (Rule 9)
   - Old: `(UK SmPC 4-5 h) [21-23].`
   - New: `(UK SmPC 4-5 h; Romanian Euthyrox RCP: at least 2 h for aluminium, iron and calcium) [21-23]. IF levothyroxine AND oral semaglutide THEN say "ask your doctor whether your thyroid tests need checking" (Rybelsus SmPC 4.5: thyroxine exposure +33%).`

9. **File:** `research/areas/06-medications-supplements.md` (A14)
   - Old: `Ibandronate 150 mg tablet: overnight fast ≥6 h, then wait 60 min and stay upright 60 min.`
   - New: `Alendronate (EU Fosavance SmPC 4.2): "water only (not mineral water)", a full glass (≥200 ml), not at bedtime. Ibandronate 150 mg tablet (EU Bonviva SmPC 4.2/4.5): overnight fast ≥6 h with no other oral medicines or supplements in those 6 h, 180-240 ml plain low-calcium water, then wait 60 min and stay upright 60 min.`

10. **File:** `research/areas/06-medications-supplements.md` (A5, grade cell)
    - Old: `(Xarelto SmPC 4.2, Dec 2022, search extract; crushed 15/20 mg tablets must be followed at once by food)`
    - New: `(EU Xarelto SmPC 4.2, EMA product information Aug 2026, opened: "The tablets are to be taken with food"; crushed 15/20 mg tablets "should be immediately followed by food"; 2.5 and 10 mg with or without food)`

11. **File:** `research/areas/06-medications-supplements.md` (ref 10)
    - Old: `(search summary, 2022-2023 versions).`
    - New: `(search summary, 2022-2023 versions); superseded by EU product information https://www.ema.europa.eu/en/documents/product-information/xarelto-epar-product-information_en.pdf (PDF Aug 2026, opened in verification/p-medicines).`

12. **File:** `research/areas/06-medications-supplements.md` (A11, grade cell)
    - Old: `A. Spironolactone and eplerenone SmPCs (EMC, search extracts, v4) + trial exclusions.`
    - New: `A. Spironolactone SmPC (Romanian Verospiron RCP 4.4, rev. Oct 2018, opened: K supplements, K-rich diet or K salt substitutes "poate duce la hiperkaliemie severă"; stop if K >5 mEq/L in severe heart failure) and eplerenone SmPC (EMC, search extract, v4) + trial exclusions.`

13. **File:** `research/areas/06-medications-supplements.md` (A23, whole row)
    - Old: `| A23 | Tirzepatide + oral contraceptive: use a non-oral or added barrier method for 4 weeks after starting and after each dose increase. | 4 weeks after start and each escalation | Women on tirzepatide and the pill | B. Regulator precautionary advice (TGA PI section 4.5 update; MHRA June 2025, which frames it for people who are overweight or obese; Lilly) + one PK trial. Current EU Mounjaro SmPC 4.5 wording not verified. | [49, 50] |`
    - New: `| A23 | Tirzepatide + oral contraceptive: tell the user that UK and Australian regulators advise a non-oral or added barrier method for 4 weeks after starting and after each dose increase, and to ask their doctor. Women who could become pregnant should use contraception; stop tirzepatide at least 1 month before a planned pregnancy. | UK/AU: 4 weeks after start and each escalation. EU SmPC 4.5: single 5 mg dose cut ethinyl estradiol Cmax 59%, AUC 20%; "not considered clinically relevant. No dose adjustment of oral contraceptives is required." | Women on tirzepatide and the pill | C for the 4-week advice in the EU (UK MHRA June 2025, TGA, Lilly; not in the EU SmPC, EMA product information Aug 2026, opened in verification/p-medicines). B for "use contraception; stop ≥1 month before planned pregnancy" (EU SmPC 4.6). | [49, 50] |`

14. **File:** `research/areas/06-medications-supplements.md` (A24, grade cell)
    - Old: `A. EU/UK SmPC 4.2 (search extracts from EMA EPAR and EMC, v4 verification 2026-12-15).`
    - New: `A. EU SmPC 4.2 (Rybelsus EMA product information, PDF 20 Apr 2026, EN and RO opened in verification/p-medicines; identical 4.2 in the EU Wegovy tablet SmPC, Oct 2026). EU Rybelsus strengths 1.5, 4, 9, 25 and 50 mg, all for type 2 diabetes; Wegovy tablets 1.5, 4, 9 and 25 mg are EU-authorised for weight management.`

15. **File:** `research/areas/06-medications-supplements.md` (ref 51)
    - Old: `EMA product information https://www.ema.europa.eu/documents/product-information/rybelsus-epar-product-information_ro.pdf (search summary).`
    - New: `EMA product information https://www.ema.europa.eu/documents/product-information/rybelsus-epar-product-information_ro.pdf (opened, PDF Apr 2026; verification/p-medicines); Wegovy EU product information https://www.ema.europa.eu/en/documents/product-information/wegovy-epar-product-information_en.pdf (tablets, Oct 2026).`

16. **File:** `research/areas/06-medications-supplements.md` (A27, grade cell)
    - Old: `A for fasting/dehydration/alcohol warning (EU SmPC, search extract); B for ketogenic block (US label + ADA).`
    - New: `A for fasting/dehydration/alcohol warning (EU SmPC 4.4 of Forxiga, Jardiance and Xigduo, opened in verification/p-medicines; the EU text does not name ketogenic or low-carbohydrate diets); B for ketogenic block (US label + ADA).`

17. **File:** `research/areas/06-medications-supplements.md` (data table, ANMDMR row)
    - Old: `No bulk export, API, update frequency or reuse terms found (v4).`
    - New: `Bulk download exists: anm.ro home page links "descarcă nomenclatorul în format xlsx" (http://nomenclator.anm.ro/files/nomenclator.xlsx); search at https://nomenclator.anm.ro/medicamente. Columns, xlsx refresh frequency and reuse terms not yet read (host not reachable in p-medicines check); no API found; site policy: routine web updates at least monthly, RCP/PIL updated right after each authorisation action, earlier versions kept. File-name dates are authorisation dates, not text revision dates.`

18. **File:** `research/areas/06-medications-supplements.md` (Unverified list)
    - Old: `- ANMDMR Nomenclator bulk download or API (verification/v4: legal duty confirmed; format, download, update frequency and reuse terms NOT FOUND); CNAS reimbursed list machine-readable format.`
    - New: `- ANMDMR Nomenclator xlsx (http://nomenclator.anm.ro/files/nomenclator.xlsx, found in verification/p-medicines): columns, refresh frequency and reuse terms not yet read; no API found. CNAS reimbursed list machine-readable format.`

19. **File:** `research/areas/06-medications-supplements.md` (Summary 6)
    - Old: `in people with risk factors; no regulator sets an interval [32, 81].`
    - New: `in people with risk factors; no regulator sets an interval [32, 81]. EU metformin SmPC 4.5 also says "Consumption of alcohol and medicinal products containing alcohol should be avoided" (lactic acidosis risk, especially with fasting) (Xigduo SmPC, opened in verification/p-medicines).`

20. **File:** `research/areas/11-more-medicines-and-support.md` (G1, grade and source cells)
    - Old: `| Contraindicated in hypervitaminosis A (label, search summary) | Anyone on oral isotretinoin | **C**: label text not opened; mechanism (same retinoid class) plausible | [M2][M3] |`
    - New: `| Contraindicated in hypervitaminosis A; "Pacienții nu trebuie să utilizeze vitamina A ca medicație concomitentă" (Romanian Sotret RCP 4.3/4.5, rev. Sept 2024) | Anyone on oral isotretinoin | **B**: label text opened (verification/p-medicines); mechanism plausible | [M2][M3] |`

21. **File:** `research/areas/11-more-medicines-and-support.md` (G3)
    - Old: `| G3 | Alcohol advice on isotretinoin: no opened source. Default to the general alcohol guidance and "ask your prescriber". | — | — | **Not graded**: no source found (see Unverified) | — |`
    - New: `| G3 | Alcohol advice on isotretinoin: the label has no alcohol interaction; it lists alcoholism (with diabetes, obesity, lipid disorders) as a reason for more frequent lipid/glucose checks. Default to the general alcohol guidance and "ask your prescriber". | — | — | **C** (Romanian Sotret RCP 4.4, opened in verification/p-medicines) | [M2] |`

22. **File:** `research/areas/11-more-medicines-and-support.md` (red flags, line 173)
    - Old: `- Severe abdominal pain on isotretinoin (pancreatitis is linked to very high triglycerides; the threshold was not confirmed, see Unverified).`
    - New: `- Severe abdominal pain on isotretinoin (label: triglycerides "mai mari de 800 mg/dl sau 9 mmol/l sunt asociate uneori cu pancreatita acută, care poate fi letală"; Romanian Sotret RCP 4.4).`

23. **File:** `research/areas/11-more-medicines-and-support.md` (Unverified, isotretinoin bullet)
    - Old: `- **Isotretinoin:** the triglyceride level that the label links to pancreatitis (often quoted as 800 mg/dL or 9 mmol/L) was **not found**. Monitoring intervals were also not found. The search found a review saying that hypertriglyceridaemia >1,000 mg/dL can cause pancreatitis, but that review was not opened. There is no source on alcohol, and no section 4.5 wording on vitamin A. The pregnancy-prevention programme was not re-opened.`
    - New: `- **Isotretinoin:** resolved in verification/p-medicines from the Romanian Sotret RCP (rev. Sept 2024): pancreatitis threshold >800 mg/dL (9 mmol/L); fasting lipids before treatment, at 1 month, then every 3 months; 4.5 "Pacienții nu trebuie să utilizeze vitamina A"; pregnancy-prevention programme in 4.3; no alcohol interaction. Sotret contains soybean oil and is contraindicated in peanut or soy allergy (check per product).`

24. **File:** `research/areas/11-more-medicines-and-support.md` (Unverified, valproate and carbamazepine bullets)
    - Old: `- **Valproate:** the EMA/PRAC pregnancy-prevention programme was not opened. No SmPC weight-gain frequency.`
    - New: `- **Valproate:** pregnancy-prevention programme confirmed in the Romanian Depakine RCP (rev. Feb 2026, verification/p-medicines); the label also says "Consumul de alcool etilic nu este recomandat", asks for weight-gain counselling at the start, names low dietary carnitine as a hypocarnitinaemia risk, and warns about paternal exposure in the 3 months before conception. Weight-gain frequency category still not extracted.`
    - Old: `- **Carbamazepine:** SmPC grapefruit statement not found by search.`
    - New: `- **Carbamazepine:** grapefruit juice is listed in the Romanian Neurotop retard RCP 4.5 (rev. Oct 2024; verification/p-medicines); a stronger "avoid for the whole treatment" sentence was seen only in a search snippet of another Romanian RCP.`

25. **File:** `research/areas/11-more-medicines-and-support.md` (H1, grade cell)
    - Old: `The mechanism (CYP3A4) is well established. The SmPC wording was not found`
    - New: `The mechanism (CYP3A4) is well established. Romanian carbamazepine RCP 4.5 lists "suc de grepfrut" (verification/p-medicines)`

26. **File:** `research/areas/11-more-medicines-and-support.md` (J2, grade cell)
    - Old: `**C** for the 6-month interval (label via search summary)`
    - New: `**B** for the 6-month interval (CHMP 2009 SmPC wording "height, weight and appetite should be recorded at least 6 monthly with maintenance of a growth chart"; Romanian Concerta RCP rev. Oct 2024; opened in verification/p-medicines). The Concerta RCP also advises avoiding alcohol during treatment`

27. **File:** `research/areas/11-more-medicines-and-support.md` (K2, value cell)
    - Old: `Olanzapine label: blood glucose at baseline, 12 weeks, then annually (search summary).`
    - New: `Olanzapine label (EU Zyprexa SmPC 4.4, opened): blood glucose at baseline, 12 weeks, then annually; weight at baseline, 4, 8 and 12 weeks, then quarterly; lipids at baseline, 12 weeks, then every 5 years. Adolescents: clinically significant gain (≥7%) more frequent than in adults.`

28. **File:** `research/areas/11-more-medicines-and-support.md` (K3, grade cell)
    - Old: `**C**: small single-dose PK study; caffeine is listed among factors changing clozapine levels [M30]`
    - New: `**B**: Romanian Leponex RCP 4.5 (rev. Apr 2022, opened): clozapine levels rise with caffeine and fall "cu aproape 50%" by day 5 of a caffeine-free period, so dose changes may be needed when caffeine habits change; plus a small single-dose PK study [M27] and review [M30]`

29. **File:** `research/areas/11-more-medicines-and-support.md` (K4, value cell)
    - Old: `Clozapine label advises level monitoring when stopping smoking or switching to e-cigarettes (search summary)`
    - New: `Romanian Leponex RCP 4.5: "În cazurile de întrerupere bruscă a fumatului, concentraţiile plasmatice de clozapină pot creşte" (opened); the e-cigarette wording is from the UK Zaponex SmPC (search summary, not opened)`

30. **File:** `research/areas/11-more-medicines-and-support.md` (references M23, M31, M32)
    - Old: `adolescents_en.pdf. **Search summary; not opened.**` (end of the [M23] line; unique in that form)
    - New: `adolescents_en.pdf. **Opened** in verification/p-medicines (CHMP wording 22 January 2009); also Romanian Concerta RCP https://www.anm.ro/_/_RCP/rcp_5340_31.01.13.pdf (rev. Oct 2024).`
    - Old: `- [M31] Olanzapine (Zyprexa) EU product information / UK SmPC: glucose at baseline, 12 weeks and annually; greater weight gain in adolescents. **Search summary; not opened.**`
    - New: `- [M31] Olanzapine (Zyprexa) EU product information, https://www.ema.europa.eu/en/documents/product-information/zyprexa-epar-product-information_en.pdf (PDF Feb 2026), section 4.4/4.8. **Opened** in verification/p-medicines.`
    - Old: `- [M32] Clozapine (Zaponex) UK SmPC: level monitoring when stopping smoking or switching to e-cigarettes. **Search summary; not opened.**`
    - New: `- [M32] Clozapine: Romanian Leponex RCP, https://www.anm.ro/_/_RCP/RCP_12018_21.06.19.pdf (rev. Apr 2022), section 4.5, **opened** in verification/p-medicines (caffeine and abrupt smoking cessation). UK Zaponex SmPC (e-cigarette wording): search summary, not opened.`

31. **File:** `research/areas/11-more-medicines-and-support.md` (reference M2)
    - Old: `- [M2] Isotretinoin SmPC (UK emc, e.g. https://www.medicines.org.uk/emc/product/10555/smpc), section 4.3 contraindications. **Search summary; primary not opened (DNS blocked).**`
    - New: `- [M2] Isotretinoin SmPC: Romanian Sotret 10/20 mg RCP, https://www.anm.ro/_/_RCP/RCP_14669_30.09.22.pdf (rev. Sept 2024), sections 4.3-4.5, **opened** in verification/p-medicines. (UK emc 10555: search summary, not opened.)`

32. **File:** `research/README.md` (§9 item 3)
    - Old: `Still unverified: no SmPC was opened in full; Romanian Trombostop RCP 14886 (excerpt suggests no alcohol at all); EU Mounjaro section 4.5; EU SGLT2i 4.4 full text.`
    - New: `Opened in full (verification/p-medicines): Trombostop and Sintrom RCPs (no alcohol; cranberry "interzis"), Euthyrox RCP (Fe/Ca/Al ≥2 h; Nouri keeps 4 h), EU Rybelsus/Wegovy, Xarelto, Forxiga/Jardiance/Xigduo, Bonviva, Fosavance, Zyprexa, Mounjaro. CORRECTED: the EU Mounjaro SmPC 4.5 says no oral-contraceptive adjustment is required; the 4-week barrier advice is UK/Australian only (06 A23 grade C for the EU). Still unverified: Romanian lithium label; current Trombostop text after the 2025 PSUSA.`

33. **File:** `research/README.md` (§9 item 7)
    - Old: `STILL UNVERIFIED: ANMDMR Nomenclator format, download, update frequency and reuse terms; WHO ATC commercial terms; EMA API terms.`
    - New: `ANMDMR Nomenclator: xlsx download found (http://nomenclator.anm.ro/files/nomenclator.xlsx; verification/p-medicines); STILL UNVERIFIED: its columns, refresh frequency and reuse terms (host not reachable); WHO ATC commercial terms; EMA API terms.`

34. **File:** `research/verification/v3-smpc-a.md` (summary table rows 1d and 3a) — record only; v3 is a historical check, so prefer adding a pointer rather than rewriting:
    - Old: `| 1d | Romanian Euthyrox RCP | CANNOT OPEN | – |`
    - New: `| 1d | Romanian Euthyrox RCP | Opened in p-medicines: ≥30 min before breakfast; Fe/Ca/Al ≥2 h; resins 4-5 h; soy listed | B |`
    - Old: `| 3a | Trombostop RCP 14886 | CANNOT OPEN; excerpts suggest cranberry "interzis", alcohol "nu trebuie să consume" | C until opened |`
    - New: `| 3a | Trombostop RCP 14886 | CONFIRMED in p-medicines (RCP rev. Feb 2023): cranberry "interzis", alcohol "nu trebuie să consume" | B |`

35. **File:** `research/verification/v4-smpc-b-atc.md` (summary table row 6 and row 11) — record only:
    - Old: `| 6 | Tirzepatide + pill | CORRECTED (TGA/MHRA source; EU SmPC not seen) | B |`
    - New: `| 6 | Tirzepatide + pill | CORRECTED again in p-medicines: EU SmPC 4.5 says "No dose adjustment of oral contraceptives is required"; 4-week advice is UK/AU only | C (EU) |`
    - Old: `| 11 | ANMDMR Nomenclator | NOT FOUND (format/terms) | n/a |`
    - New: `| 11 | ANMDMR Nomenclator | CORRECTED in p-medicines: xlsx download linked from anm.ro; columns/terms not read | n/a |`

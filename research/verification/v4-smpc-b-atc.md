# Verification v4: SmPCs (set B) and medicine identity data

Checked 2026-12-15. Scope: SGLT2 inhibitors (dapagliflozin, empagliflozin), spironolactone/eplerenone, lithium, tirzepatide, oral semaglutide (Rybelsus), rivaroxaban; WHO ATC codes for every medicine named in `areas/06-medications-supplements.md`; ANMDMR Nomenclator, EMA SPOR/PMS and ePI, RxNorm and openFDA access and licence.

## Method and access limits (read first)

- **Direct opening failed.** WebFetch could not resolve `atcddd.fhi.no`, `www.ema.europa.eu` or `www.medicines.org.uk` in this session ("getaddrinfo ENOTFOUND ... outside the session's allowed network domains"). The tool told me to stop trying more hosts, so I did not try bayer.com, fda.gov, anm.ro or open.fda.gov directly. To open the primary documents, these hosts must be allowed in the session's network settings.
- **What I used instead:** WebSearch, which returns short text extracts that the search engine indexed from the primary URLs (EMA EPAR PDFs, EMC SmPCs, the FHI ATC/DDD index pages, FDA/NLM pages). Every quote below is one of these **search extracts**, tied to the URL it came from. I did not read the full documents, so I could not always check section numbers or version dates. Where the extract did not show a section number, I say so.
- **ChEMBL** (secondary ATC source) timed out and was not used.
- **Grading of evidence for the app:** an extract from the primary URL is better than the earlier "search summary", but it is not a full read. Rules that block or schedule medicines should be re-read against the full EU SmPC (EMA for centrally authorised products) before release.
- **Note on Romania:** Rybelsus, Mounjaro, Forxiga, Jardiance, Xarelto and Inspra/eplerenone generics are, or include, **centrally authorised** EU products. Their binding Romanian SmPC is the EMA EPAR "product information_ro" PDF, not an ANMDMR RCP. The French ANSM extract says the same of its own site: centrally authorised products' SmPCs and leaflets "are not available on the ANSM site and are instead on the EMA site". Nouri's SmPC link for these products should point to EMA.

---

## Item 1. Oral semaglutide (Rybelsus): water ≤120 mL, ≥30 min before food

**Claim (06 A24):** "Oral semaglutide (Rybelsus): on waking, empty stomach, with up to 120 mL water; wait ≥30 min before food, drink or other tablets. | ≤120 mL water; ≥30 min | ... | A. SmPC (search summary). | [51]"
**Claim (06 Rule 12):** "IF oral semaglutide THEN schedule: ≤120 mL water, ≥30 min before breakfast or other tablets [51]."
**Claim (06 Summary 5):** "Oral semaglutide: ≤120 mL water, then wait ≥30 min (search summary) [51]."

**Source (search extracts):**
- UK SmPC, Rybelsus 7 mg (EMC product 14388, section 4.2 per context): "swallowed whole with a sip of water (up to half a glass of water equivalent to 120 ml)". "Tablets should not be split, crushed, or chewed". Patients should "wait at least 30 minutes before eating or drinking or taking other oral medicinal products"; "waiting less than 30 minutes decreases the absorption of semaglutide". https://www.medicines.org.uk/emc/product/14388/smpc and /11507/smpc.
- UK SmPC, Rybelsus 9 mg (new formulation, EMC product 101231) and EMA EPAR (Slovenian version): to be taken "on an empty stomach after a fasting period of at least 8 hours". https://www.medicines.org.uk/emc/product/101231/smpc ; https://www.ema.europa.eu/en/documents/product-information/rybelsus-epar-product-information_sl.pdf
- EMA EPAR product information (Romanian, Swedish, Slovenian) carries the same 120 mL and 30-minute wording (extracts). https://www.ema.europa.eu/documents/product-information/rybelsus-epar-product-information_ro.pdf
- **New formulation (EMA medication-error communication, extract):** the old 3, 7 and 14 mg tablets "are replaced by new-formulation tablets with higher bioavailability and lower semaglutide strengths (1.5 mg, 4 mg and 9 mg)". Equivalence: 3 mg → 1.5 mg, 7 mg → 4 mg, 14 mg → 9 mg. Extracts also list 25 mg and 50 mg tablets in the EU product information; I could not confirm their indication from extracts. https://www.ema.europa.eu/ro/documents/medication-error/rybelsus-risk-medication-error-due-new-tablet-formulation_ro.pdf
- **Related product:** US Wegovy tablets (oral semaglutide 25 mg, FDA approved December 2025; DailyMed extract): "on an empty stomach in the morning with water (up to 4 ounces). Do not take with other liquids besides water." "wait at least 30 minutes before eating food, drinking beverages or taking other oral medications." The UK label for the oral weight-loss product uses "up to half a glass of water equivalent to 120 mL" (extract).

**Verdict: CORRECTED.** The 120 mL and 30-minute values are confirmed. The EU/UK text says "empty stomach" and, in the new formulation, "after a fasting period of at least 8 hours". It does not say "on waking"; the morning timing is a practical consequence of the 8-hour fast and is explicit only in US labels. Two additions matter for the app: (a) the strengths changed (1.5/4/9 mg replace 3/7/14 mg), so a strength picker must accept both sets; (b) oral semaglutide for weight loss (Wegovy tablets) needs the same rule.

**Suggested grade:** A (regulator label; extracts from EMA/EMC; re-read full EU SmPC 4.2 before release).

---

## Item 2. Rivaroxaban 15/20 mg with food

**Claim (06 A5):** "**Rivaroxaban 15 mg and 20 mg must be taken with food.** | Rivaroxaban 15/20 mg: with food; 10 mg: with or without food | DOAC users | A for rivaroxaban food rule (SmPC)."
**Claim (06 Rule 4):** "IF rivaroxaban 15 mg or 20 mg THEN remind "take with a meal" [10]."

**Source (search extracts):**
- Bayer Xarelto 15 mg and 20 mg SmPC (December 2022): "The tablets are to be taken with food (see section 5.2)." https://www.bayer.com/sites/default/files/xarelto-15mg-smpc-dec-2022.pdf ; .../xarelto-20mg-smpc-dec-2022.pdf
- Bayer Xarelto 10 mg SmPC (December 2022): can be taken "with or without food". https://www.bayer.com/sites/default/files/xarelto-10mg-smpc-dec-2022.pdf
- UK SmPC 15/20 mg (EMC): "After the administration of crushed Xarelto 15 mg or 20 mg film-coated tablets, the dose should be immediately followed by food." https://www.medicines.org.uk/emc/product/2793/smpc
- Malta Medicines Authority prescriber guide (EU risk-minimisation material): "Xarelto 10 mg: TAKE WITH OR WITHOUT FOOD – Xarelto 15/20 mg: MUST BE TAKEN WITH FOOD". https://medicinesauthority.gov.mt/file.aspx?f=5174

**Verdict: CONFIRMED.** Optional addition: the crushed-tablet line (a meal must follow at once).
**Suggested grade:** A (SmPC, extract). The July 2023 Bayer versions were cut off in the extracts; the December 2022 wording was seen.

---

## Item 3. Spironolactone and potassium

**Claim (06 A11):** "Spironolactone SmPC: K supplements, K-rich diet or K salt substitutes may cause severe hyperkalaemia; stop/interrupt if K >5 mmol/L | ... | A. SmPC (search summary) + trial exclusions."

**Source (search extract, UK SmPC, EMC product 100142/100141; the extract did not show a section number):** "Concomitant use of spironolactone with other potassium-sparing diuretics, angiotensin converting enzyme (ACE) inhibitors, nonsteroidal anti-inflammatory drugs, angiotensin II antagonists, aldosterone blockers, heparin, low molecular weight heparin or other drugs or conditions known to cause hyperkalaemia, potassium supplements, a diet rich in potassium or salt substitutes containing potassium, may lead to severe hyperkalaemia." In the heart-failure part (section 4.4 material): hyperkalaemia may be fatal in severe heart failure; oral potassium supplements are not advised when serum potassium is >3.5 mEq/L; "Treatment should be stopped or interrupted when serum potassium exceeds 5 mEq/L" (wording as given by the extract). https://www.medicines.org.uk/emc/product/100142/smpc

**Verdict: CONFIRMED,** with one clarification: the ">5 mmol/L stop" threshold is in the **heart-failure** context of the SmPC. The app does not interpret potassium values anyway (06 "never interpret" list), so this changes only the wording.
**Suggested grade:** A (SmPC, extract).

---

## Item 4. Eplerenone and potassium

**Claim (06 A11 "Who" column; Rule 7):** eplerenone is grouped with spironolactone for "never suggest potassium salt substitutes or potassium supplements". No eplerenone-specific SmPC source is cited.

**Source (search extracts):**
- UK SmPC Inspra 25 mg and 50 mg (EMC products 120 and 1226): "Patients with a serum potassium of > 5.0 mmol/L should not be started on eplerenone." Dose table: "5.0 – 5.4 Maintain No dose adjustment; 5.5 – 5.9 Decrease 50 mg OD to 25 mg OD; ≥ 6.0 Withhold". "the use of potassium supplements after initiation of eplerenone therapy is not recommended, due to an increased risk of hyperkalaemia" (25 mg SmPC). "eplerenone should not be administered to patients receiving other potassium-sparing diuretics and potassium supplements" (50 mg SmPC, warnings). The UK section 4.3 contraindications name potassium-sparing diuretics and strong CYP3A4 inhibitors, not supplements. https://www.medicines.org.uk/emc/product/120/smpc ; https://www.medicines.org.uk/emc/product/1226/smpc
- NZ Medsafe Inspra datasheet: "should generally not be administered to patients taking potassium supplements or salt substitutes containing potassium". https://www.medsafe.govt.nz/profs/Datasheet/i/inspratab.pdf
- NHS SPS eplerenone monitoring: advise patients to "avoid salt substitutes containing potassium". https://www.sps.nhs.uk/monitorings/eplerenone-monitoring/

**Verdict: CORRECTED (source added).** The rule is right. Potassium supplements are "not recommended" (UK warning, not a 4.3 contraindication). Salt substitutes are named explicitly in the NZ datasheet and NHS SPS guidance; the UK extracts I saw did not name them.
**Suggested grade:** A for supplements (SmPC); B for salt substitutes (NZ datasheet + NHS guidance; the EU SmPC wording was not seen).

---

## Item 5. Lithium: sodium and fluid

**Claim (06 A15):** "Lithium: keep salt and fluid intake **constant**. ... | SmPC: low-sodium diets and dehydration are contraindications/warnings; recheck lithium after a significant change in sodium or fluid intake | People on lithium | A. SmPC (search summary) + case reports."

**Source (search extracts):**
- UK Priadel SmPC (EMC 13162/13163/13164) and Priadel liquid SmPC, contraindications: "Patients with low body sodium levels, including for example dehydrated patients or those on low sodium diets."
- Priadel 200 mg SmPC: extra lithium levels are needed "following significant change in sodium or fluid intake"; "sodium depletion increases the lithium plasma concentration (due to competitive reabsorption at the renal level)". https://www.medicines.org.uk/emc/product/13162/smpc
- NZ Medsafe Priadel datasheet: "Caution should be exercised to ensure that diet and fluid intake are normal, thus maintaining a stable electrolyte balance. This may be of special importance in very hot weather or work environment." https://www.medsafe.govt.nz/profs/Datasheet/p/priadeltab.pdf
- HPRA (Ireland) licence SmPC: "gastro-enteritis and urinary infection may alter fluid balance and thus affect serum lithium levels." https://assets.hpra.ie/products/Human/18140/Licence_PA22587-001-001_24092024160830.pdf

**Verdict: CONFIRMED.** Low-sodium diets and dehydration are a **contraindication** in the UK Priadel SmPC. Hot weather and gastroenteritis are explicitly named, which supports 06 Rule 14 (illness, heatwave, sweating). A Romanian lithium SmPC was not found or opened.
**Suggested grade:** A (SmPC, extract; UK/IE/NZ labels).

---

## Item 6. Tirzepatide and oral contraceptives

**Claim (06 A23):** "Tirzepatide + oral contraceptive: use a non-oral or added barrier method for 4 weeks after starting and after each dose increase. | 4 weeks after start and each escalation | Women on tirzepatide and the pill | A. Label (search summary) + review of one PK trial."

**Source (search extracts):**
- TGA (Australia) safety update: the PI section 4.5 now advises patients on oral hormonal contraception to "switch to a non-oral contraceptive method or add a barrier method of contraception for 4 weeks after initiation and for 4 weeks after each dose escalation"; this is "a precautionary measure" because reduced efficacy "cannot be excluded". https://www.tga.gov.au/news/safety-updates/updated-contraception-advice-mounjaro-tirzepatide
- MHRA press release (June 2025): "Mounjaro may reduce the effectiveness of oral contraceptives in those who are overweight. Therefore, those taking Mounjaro who are overweight and are using an oral form of contraception are advised to also use a non-oral form of contraception." The MHRA patient guide gives a barrier method "for four weeks after starting ... and for four weeks after any increase in dose". https://www.gov.uk/government/news/women-on-skinny-jabs-must-use-effective-contraception-mhra-urges-in-latest-guidance
- Lilly US medical information: same 4-week advice; non-oral hormonal contraceptives "should not be affected". https://medical.lilly.com/us/products/answers/can-mounjaro-tirzepatide-be-used-with-oral-contraceptives-or-hormone-replacement-therapy-200617
- **EU Mounjaro SmPC section 4.5: NOT FOUND** in extracts (EMA PDFs could not be opened). A December 2024 South African insert is quoted by a secondary source as saying "No dose adjustment of oral contraceptives is required", so labels differ between regions.

**Verdict: CORRECTED (grade and source).** The rule content is confirmed by TGA, MHRA and Lilly. The current EU SmPC wording was not seen, so "A. Label" overstates what was verified for the EU.
**Suggested grade:** B (regulator precautionary advice from TGA/MHRA plus one PK trial; EU SmPC text not verified).

---

## Item 7. SGLT2 inhibitors (dapagliflozin, empagliflozin): ketoacidosis, low-carb, fasting

**Claim (README hard rule 5):** "**SGLT2 inhibitors.** IF the user picks very low-carb or ketogenic AND takes an SGLT2 inhibitor THEN block ... Grade C (case reports and mechanism)." 06 has no SGLT2 rule. 06 Data inputs line 126 does not list SGLT2 inhibitors. (v2-diabetes.md Item 6 already proposed raising the grade to B from ADA; this item adds the label text.)

**Source (search extracts):**
- Forxiga (dapagliflozin) SmPC 4.4 (EMA/UK EMC 2865, UK version updated July 2026): "Patients who may be at higher risk of DKA include patients with a low beta-cell function reserve (e.g. type 2 diabetes patients with low C-peptide or latent autoimmune diabetes in adults (LADA) or patients with a history of pancreatitis), patients with conditions that lead to restricted food intake or severe dehydration, patients for whom insulin doses are reduced and patients with increased insulin requirements due to acute medical illness, surgery or alcohol abuse." (The extract's start was cut off; the joined sentence follows the standard EU class text.) Also: "Restarting SGLT2 inhibitor treatment in patients experiencing a DKA while on SGLT2 inhibitor treatment is not recommended, unless another clear precipitating factor is identified and resolved." https://www.medicines.org.uk/emc/product/2865/smpc ; https://www.ema.europa.eu/documents/product-information/forxiga-epar-product-information_en.pdf
- Jardiance (empagliflozin) EU SmPC 4.4 (extract): treatment "should be interrupted" in patients hospitalised for major surgical procedures or acute serious medical illness; ketone monitoring, blood ketones preferred over urine. Earlier EC annex (2016) lists "conditions leading to restricted food intake or severe dehydration". **Neither EU SmPC extract mentioned "ketogenic" or "low-carbohydrate" diets.**
- US Jardiance prescribing information section 5.1 (third-party copy of the FDA label; FDA PDF 204629s041lbl not opened): "Precipitating conditions for diabetic ketoacidosis or other ketoacidosis include under-insulinization due to insulin dose reduction or missed insulin doses, acute febrile illness, reduced caloric intake, ketogenic diet, surgery, volume depletion, and alcohol abuse." The US label also says to withhold Jardiance "for at least 3 days, if possible, prior to major surgery or procedures associated with prolonged fasting".
- FDA Drug Safety Communication (2015, label revision): consider pancreatic insulin deficiency, caloric restriction and alcohol abuse before starting. https://www.fda.gov/drugs/drug-safety-and-availability/fda-revises-labels-sglt2-inhibitors-diabetes-include-warnings-about-too-much-acid-blood-and-serious

**Verdict: CORRECTED.** The EU SmPC supports a warning for **restricted food intake (fasting, very low-calorie diets), severe dehydration and alcohol abuse**. "Ketogenic diet" is named in the US Jardiance label (and by ADA; see v2), not in the EU SmPC extracts I saw. Grade C ("case reports and mechanism") understates the evidence.
**Suggested grade:** B for the ketogenic block (US label + ADA guideline; underlying evidence is pharmacovigilance); A for the "restricted food intake / severe dehydration / alcohol" warning (EU SmPC 4.4, extract).

---

## Item 8. ATC codes in 06 Rule 1 (vitamin K antagonists)

**Claim (06 Rule 1):** "acenocoumarol B01AA07, warfarin B01AA03, phenprocoumon B01AA04 ... (ATC codes: see Unverified.)" 06 Unverified: "ATC codes quoted in rule 1 ... from memory; verify in the WHO ATC index."

**Source (search extract, WHO ATC/DDD Index, FHI, valid from January 2026):** "B01AA01 dicoumarol 0.1 g; B01AA03 warfarin 7.5 mg; B01AA04 phenprocoumon 3 mg; B01AA07 acenocoumarol 5 mg" (oral DDDs); B01AA also contains B01AA02 phenindione and B01AA12 fluindione. https://atcddd.fhi.no/atc_ddd_index/?code=B01AA

**Verdict: CONFIRMED.** Rule 1 should match the whole B01AA group (fluindione and phenindione are VKAs too).
**Suggested grade:** A (reference standard).

---

## Item 9. ATC codes for all other medicines named in 06

06 does not list ATC codes other than B01AA. The table below gives codes **as shown in search extracts of the WHO ATC/DDD Index (atcddd.fhi.no) pages for each code** (index valid from January 2026). The index pages themselves could not be opened, so each row is "extract-confirmed". DDDs are given only where the extract showed them; DDDs are for drug-use statistics, not dosing.

| Medicine (06 mention) | ATC code | Extract evidence (DDD, route) | Status |
|---|---|---|---|
| warfarin | B01AA03 | 7.5 mg O | Confirmed |
| phenprocoumon | B01AA04 | 3 mg O | Confirmed |
| acenocoumarol | B01AA07 | 5 mg O | Confirmed |
| dabigatran etexilate | B01AE07 | 0.3 g O | Confirmed |
| rivaroxaban | B01AF01 | 20 mg O | Confirmed |
| apixaban | B01AF02 | 10 mg O | Confirmed |
| edoxaban | B01AF03 | 60 mg O | Confirmed |
| simvastatin | C10AA01 | 30 mg O (changed 2009) | Confirmed |
| lovastatin | C10AA02 | 45 mg O (changed 2009) | Confirmed |
| atorvastatin | C10AA05 | 20 mg O | Confirmed |
| amlodipine | C08CA01 | 5 mg | Confirmed |
| felodipine | C08CA02 | 5 mg O | Confirmed |
| ciclosporin | L04AD01 | 0.25 g O/P (from L04AA01 in 2008) | Confirmed |
| tacrolimus | L04AD02 | (moved from L04AA05 in 2008) | Confirmed |
| digoxin | C01AA05 | 0.25 mg | Confirmed |
| isocarboxazid | N06AF01 | 15 mg O | Confirmed |
| phenelzine | N06AF03 | 60 mg O | Confirmed |
| tranylcypromine | N06AF04 | 10 mg O | Confirmed |
| moclobemide | N06AG02 | 0.3 g O | Confirmed |
| selegiline | N04BD01 | 5 mg O | Confirmed |
| linezolid | J01XX08 | 1.2 g O/P | Confirmed |
| spironolactone | C03DA01 | 37.5 mg (was 75 mg; changed 2025) | Confirmed |
| eplerenone | C03DA04 | 50 mg | Confirmed |
| amiloride | C03DB01 | 10 mg O | Confirmed |
| triamterene | C03DB02 | 0.1 g O | Confirmed |
| levothyroxine sodium | H03AA01 | 0.15 mg O/P | Confirmed |
| alendronic acid | M05BA04 | 10 mg O | Confirmed |
| ibandronic acid | M05BA06 | 6 mg P (changed 2007) | Confirmed |
| risedronic acid | M05BA07 | 5 mg O | Confirmed |
| ciprofloxacin | J01MA02 | 1 g O, 0.8 g P | Confirmed |
| levofloxacin | J01MA12 | 0.5 g O/P | Confirmed |
| gemifloxacin | J01MA15 | 0.32 g O | Confirmed |
| doxycycline | J01AA02 | 0.1 g | Confirmed |
| tetracycline | J01AA07 | 1 g | Confirmed |
| metronidazole (oral, rectal) | P01AB01 | 2 g O/R | Confirmed. Parenteral = J01XD01 (1.5 g P); topical = D06BX01 |
| tinidazole (oral) | P01AB02 | 2 g O | Confirmed. Parenteral = J01XD02 |
| lithium | N05AN01 | 24 mmol O | Confirmed |
| metformin | A10BA02 | 2 g O | Confirmed |
| dapagliflozin | A10BK01 | 10 mg O | Confirmed |
| empagliflozin | A10BK03 | 17.5 mg (was A10BX12 until 2017) | Confirmed |
| liraglutide | A10BJ02 | 1.5 mg P | Confirmed |
| semaglutide (oral and injectable) | A10BJ06 | 10.5 mg O, 0.11 mg P | Confirmed. WHO 2026 guidelines: liraglutide, semaglutide and tirzepatide used for obesity are also classified in A10B |
| tirzepatide | A10BX16 | 1.4 mg P | Confirmed |
| omeprazole | A02BC01 | 20 mg O | Confirmed |
| pantoprazole | A02BC02 | 40 mg O | Confirmed |
| esomeprazole | A02BC05 | 30 mg O | Confirmed |
| methotrexate | L04AX03 (all oral forms and non-cancer pre-filled pens); L01BA01 (parenteral, cancer) | moved 2017 | Confirmed |
| clozapine | N05AH02 | 0.3 g O | Confirmed |
| fluvoxamine | N06AB08 | 0.1 g O | Confirmed |
| fexofenadine | R06AX26 | 0.12 g O | Confirmed |
| atenolol | C07AB03 | 75 mg O/P | Confirmed |
| sildenafil | G04BE03 | 50 mg O | Confirmed (also used for PAH, same code) |
| sibutramine | A08AA10 | 10 mg O | Confirmed (withdrawn product; relevant only as a supplement adulterant) |
| aliskiren | C09XA02 | n/a | **NOT FOUND**: group C09XA (renin inhibitors) confirmed; the 5th-level page did not appear |

Not given 5th-level codes because 06 names only classes: insulin (A10A), ACE inhibitors (C09A/C09B), ARBs (C09C/C09D), fluoroquinolones (J01MA), tetracyclines (J01AA), bisphosphonates (M05BA). Rules that target a class should match by ATC prefix (e.g. `B01AA*`, `C03DA*`, `A10BK*`, `N06AF*`).

**Important for the Nouri data model:**
- One substance can have several ATC codes by route or indication (metronidazole P01AB01 / J01XD01 / D06BX01; methotrexate L04AX03 / L01BA01). Store the code per **product**, not per INN.
- Codes and DDDs change (empagliflozin moved 2017; spironolactone DDD changed 2025). The index is updated every year (January), so Nouri needs a yearly refresh.

**Verdict: CONFIRMED** for 52 codes; **NOT FOUND** for aliskiren (C09XA02).
**Suggested grade:** A (reference standard; extract-level check).

---

## Item 10. WHO ATC/DDD index: access and licence

**Claim (06 data table):** "Free online search; Excel/XML available. Use must follow WHO guidelines; terms for embedding in commercial software need checking with the Centre (see Unverified)."

**Source (search extracts):**
- FHI "Use of ATC/DDD" page: the Centre follows the "Terms and conditions for WHO collaborating centres", version February 2024. "The ATC/DDD Centre does neither take responsibility for the correctness of national translations nor the use of the ATC/DDD system in any electronic health system. These are solely the responsibility of the users of the methodology." https://atcddd.fhi.no/use_of_atc_ddd/ ; https://fhi.no/en/fi/who-collaborating-centre-for-drug-statistics-methodology/atcddd-handbook/general/use-of-atcddd
- Guidelines copyright notice: "use of all or parts of the material requires reference to the WHO Collaborating Centre for Drug Statistics Methodology". A clause on commercial copying exists, but the extract was cut off before its terms.
- HSE (Ireland) copy of "WHO ATC User Conditions": "National versions should be free of charge for the users." https://assets.hse.ie/media/documents/WHO_ATC_User_Conditions.pdf
- "Excel/XML available": **NOT FOUND** in this run. A paid electronic index has historically been sold by the Centre, but I did not see that page.

**Verdict: CORRECTED.** Free search and the attribution duty are confirmed. The commercial-use terms are still open. Contact: whocc@fhi.no.
**Suggested grade:** n/a (data-licence fact). Status: partly verified.

---

## Item 11. ANMDMR Nomenclator (Romania): format, URL, update frequency, terms

**Claim (06 data table):** "ANMDMR is legally responsible for keeping the Nomenclator updated. No bulk export or API confirmed (see Unverified)."

**Source (search extracts):**
- Legal duty: an EU TRIS notification of the Romanian act reorganising ANMDMR (Art. 3) lists among its functions that it "elaborates and updates the Nomenclator" of medicines authorised for marketing in Romania, "including the dispensing classification". https://technical-regulation-information-system.ec.europa.eu/en/notification/25418/text/D/RO
- ANMDMR publishes each national product's SmPC and leaflet as separate PDFs at fixed paths: `https://www.anm.ro/_/_RCP/RCP_<number>_<date>.pdf` and `https://www.anm.ro/_/_PRO/PRO_<number>_<date>.pdf` (e.g. RCP_12927_27.01.20.pdf, PRO_13560_25.11.20.pdf).
- ANMDMR "Buletin informativ" (BI), quarterly PDFs (e.g. BI nr. 3_2025), list newly authorised medicines and other notices.
- **Nomenclator download format, URL of the search tool, update frequency, open-data listing on data.gov.ro and reuse terms: NOT FOUND.** No CSV, Excel or API was found in two searches (Romanian and English). anm.ro could not be opened.
- Centrally authorised products are not covered by ANMDMR RCPs; their Romanian SmPC is the EMA "_ro" product information.

**Verdict: NOT FOUND** (the legal duty is confirmed; the publication format and terms are not).
**Action:** write to ANMDMR asking about a machine-readable Nomenclator and reuse terms (Law 179/2022 on open data and re-use of public sector information may apply; not checked).

---

## Item 12. EMA SPOR/PMS and ePI: access and licence

**Claim (06 data table):** "Public PMS API announced for 2026; dates may have moved; registration needed for full API (search summary)."

**Source (search extracts):**
- EMA: "The European Medicines Agency (EMA) has released the beta version of the Product Management Service (PMS) Public Application Programming Interface (API)." It makes selected public product data for EU-authorised human medicines available in machine-readable form. "The beta Public API is subject to EMA's API Terms and Conditions of use." Moving from beta to full release depends on success criteria including data-quality metrics. The page date reads "12/06/2026" (most likely 12 June 2026, since a public webinar was planned for 13 July 2026). https://www.ema.europa.eu/en/human-regulatory-overview/research-development/data-medicines-iso-idmp-standards-overview/substance-product-organisation-referential-spor-master-data/substance-product-data-management-services
- PMS Public API FAQ (dated 29 July 2026): "provides registered users with access to public medicinal product data"; data in **FHIR R5 (5.0.0)**; the token "must include the roles PMS-PUBLIC-USER and PMS-SEARCH-VIEW-EXPORT"; only non-nullified human medicinal products; confidential elements, including manufacturer information, excluded. https://www.ema.europa.eu/system/files/documents/other/pms-public-api-faq_en.pdf
- ePI: published "via a read-only application programming interface (API)"; EU ePI Common Standard "is based on Fast Healthcare Interoperability Resources (FHIR)"; EMA ePI roadmap draft made available March 2026. https://www.ema.europa.eu/en/human-regulatory/marketing-authorisation/product-information/electronic-product-information-epi
- EMA also offers "Download medicine data" (spreadsheet downloads of EPAR data). https://www.ema.europa.eu/en/medicines/download-medicine-data
- The text of EMA's API Terms and Conditions (reuse/licence): **NOT FOUND.**

**Verdict: CORRECTED.** The PMS Public API is live in **beta** (2026), FHIR R5, registered users only, under EMA API Terms and Conditions. ePI has a read-only FHIR API.
**Status:** partly verified; licence terms still open.

---

## Item 13. RxNorm / RxNav

**Claim (06 data table):** "APIs free, no licence for most functions; limit 20 requests/second/IP; full dataset download needs free UMLS licence; some sources restricted."

**Source (search extracts):** RxNav Terms of Service: users should stay at or below "20 requests per second per IP address"; exceptions may be granted by NLM staff; over-limit requests get HTTP 403; NLM "recommends caching results for a 12-24 hour period". The RxNorm, RxTerms and Prescribable APIs need no licence, except the `getProprietaryInformation` function, which needs a UMLS licence. Full RxNorm downloads need a free UMLS licence; "sources with SRL=1,2,3,4 have restrictions outlined in section 12 of the license". https://lhncbc.nlm.nih.gov/RxNav/TermsofService.html ; https://www.nlm.nih.gov/research/umls/rxnorm/docs/termsofservice.html

**Verdict: CONFIRMED.** Optional addition: cache 12-24 h.

---

## Item 14. openFDA

**Claim (06 data table):** "Free API key; 240 requests/min and 120,000/day per key; licence reported as CC0 in a secondary source (see Unverified)."

**Source (search extracts):**
- open.fda.gov/license: "Unless otherwise noted, the content, data, documentation, code, and related materials on openFDA is public domain and made available with a Creative Commons CC0 1.0 Universal dedication." https://open.fda.gov/license
- open.fda.gov/apis/authentication: with a key, "240 requests per minute, per key" and "120,000 requests per day, per key"; without a key, 240/min and 1,000/day per IP address. The key is free; signing up means agreeing to the terms of service. https://open.fda.gov/apis/authentication

**Verdict: CONFIRMED** (CC0 now from the official licence page, not a secondary source).

---

## Summary table

| # | Item | Verdict | Grade |
|---|---|---|---|
| 1 | Rybelsus 120 mL / 30 min | CORRECTED (add ≥8 h fast; new 1.5/4/9 mg strengths; oral Wegovy) | A |
| 2 | Rivaroxaban 15/20 mg with food | CONFIRMED | A |
| 3 | Spironolactone K warning | CONFIRMED (">5" is heart-failure context) | A |
| 4 | Eplerenone K | CORRECTED (source and thresholds added) | A supplements / B salt substitutes |
| 5 | Lithium sodium/fluid | CONFIRMED (contraindication) | A |
| 6 | Tirzepatide + pill | CORRECTED again in p-medicines: EU SmPC 4.5 says "No dose adjustment of oral contraceptives is required"; 4-week advice is UK/AU only | C (EU) |
| 7 | SGLT2i DKA | CORRECTED (EU SmPC: restricted food intake/dehydration/alcohol; US label: ketogenic diet) | B (keto block) / A (fasting warning) |
| 8 | B01AA codes | CONFIRMED | A |
| 9 | ATC list (52 codes) | CONFIRMED; aliskiren NOT FOUND | A |
| 10 | WHO ATC licence | CORRECTED (partly verified) | n/a |
| 11 | ANMDMR Nomenclator | CORRECTED in p-medicines: xlsx download linked from anm.ro; columns/terms not read | n/a |
| 12 | EMA PMS/ePI | CORRECTED | n/a |
| 13 | RxNorm | CONFIRMED | n/a |
| 14 | openFDA | CONFIRMED | n/a |

## Corrections to apply

1. **File:** `research/areas/06-medications-supplements.md` (A24 row)
   - Old: `| A24 | Oral semaglutide (Rybelsus): on waking, empty stomach, with up to 120 mL water; wait ≥30 min before food, drink or other tablets. | ≤120 mL water; ≥30 min | People on oral semaglutide | A. SmPC (search summary). | [51] |`
   - New: `| A24 | Oral semaglutide (Rybelsus; also Wegovy tablets): on an empty stomach after a fast of at least 8 hours (in practice on waking), swallowed whole with a sip of water, up to half a glass (120 mL); wait ≥30 min before food, drink or other tablets. Strengths changed in the EU: new 1.5/4/9 mg tablets replace 3/7/14 mg. | ≤120 mL water; ≥30 min; ≥8 h fast | People on oral semaglutide | A. EU/UK SmPC 4.2 (search extracts from EMA EPAR and EMC, v4 verification 2026-12-15). | [51] |`

2. **File:** `research/areas/06-medications-supplements.md` (Rule 12)
   - Old: `12. IF oral semaglutide THEN schedule: ≤120 mL water, ≥30 min before breakfast or other tablets [51].`
   - New: `12. IF oral semaglutide (any strength, incl. 1.5/4/9/25/50 mg, Rybelsus or Wegovy tablets) THEN schedule: after ≥8 h fast, ≤120 mL plain water, ≥30 min before breakfast, any drink or other tablets [51].`

3. **File:** `research/areas/06-medications-supplements.md` (Summary 5)
   - Old: `Oral semaglutide: ≤120 mL water, then wait ≥30 min (search summary) [51].`
   - New: `Oral semaglutide: empty stomach after ≥8 h fast, ≤120 mL water, then wait ≥30 min (EU/UK SmPC, search extract) [51].`

4. **File:** `research/areas/06-medications-supplements.md` (A5 row, grade cell)
   - Old: `A for rivaroxaban food rule (SmPC).`
   - New: `A for rivaroxaban food rule (Xarelto SmPC 4.2, Dec 2022, search extract; crushed 15/20 mg tablets must be followed at once by food).`

5. **File:** `research/areas/06-medications-supplements.md` (A11 row)
   - Old: `| Spironolactone SmPC: K supplements, K-rich diet or K salt substitutes may cause severe hyperkalaemia; stop/interrupt if K >5 mmol/L |`
   - New: `| Spironolactone SmPC: K supplements, K-rich diet or K salt substitutes may cause severe hyperkalaemia; in heart failure, stop/interrupt if K >5 mmol/L. Eplerenone SmPC: do not start if K >5.0 mmol/L; K supplements not recommended; NZ datasheet and NHS SPS: avoid K salt substitutes |`
   - Old (same row, grade cell): `A. SmPC (search summary) + trial exclusions.`
   - New: `A. Spironolactone and eplerenone SmPCs (EMC, search extracts, v4) + trial exclusions. Eplerenone + salt substitutes: B (NZ datasheet, NHS SPS).`

6. **File:** `research/areas/06-medications-supplements.md` (A15 row, grade cell)
   - Old: `A. SmPC (search summary) + case reports.`
   - New: `A. Priadel SmPC (EMC; contraindication: "dehydrated patients or those on low sodium diets"; recheck after "significant change in sodium or fluid intake"; hot weather and gastroenteritis named in NZ/IE labels), search extracts v4 + case reports.`

7. **File:** `research/areas/06-medications-supplements.md` (A23 row, grade cell)
   - Old: `A. Label (search summary) + review of one PK trial.`
   - New: `B. Regulator precautionary advice (TGA PI section 4.5 update; MHRA June 2025, which frames it for people who are overweight or obese; Lilly) + one PK trial. Current EU Mounjaro SmPC 4.5 wording not verified.`

8. **File:** `research/areas/06-medications-supplements.md` (Rule 1)
   - Old: `1. IF medicine ATC is B01AA (vitamin K antagonists: acenocoumarol B01AA07, warfarin B01AA03, phenprocoumon B01AA04) THEN show "keep greens steady" guidance AND block-recommend any vitamin K or K2 supplement AND flag multivitamins containing vitamin K [1, 2, 7]. (ATC codes: see Unverified.)`
   - New: `1. IF medicine ATC starts with B01AA (vitamin K antagonists, incl. acenocoumarol B01AA07, warfarin B01AA03, phenprocoumon B01AA04, fluindione B01AA12) THEN show "keep greens steady" guidance AND block-recommend any vitamin K or K2 supplement AND flag multivitamins containing vitamin K [1, 2, 7]. (ATC codes verified in the WHO ATC/DDD Index 2026, v4.)`

9. **File:** `research/areas/06-medications-supplements.md` (Unverified list)
   - Old: `- ATC codes quoted in rule 1 (B01AA07, B01AA03, B01AA04): from memory; verify in the WHO ATC index.`
   - New: `- ATC codes: verified for B01AA and 49 other substances in v4 (verification/v4-smpc-b-atc.md, table in Item 9); aliskiren C09XA02 not yet confirmed. Store ATC per product (route/indication can change the code, e.g. metronidazole P01AB01/J01XD01/D06BX01; methotrexate L04AX03/L01BA01) and refresh every January.`

10. **File:** `research/areas/06-medications-supplements.md` (Unverified list)
    - Old: `- openFDA licence (CC0) and the WHO ATC licence terms for commercial apps.`
    - New: `- WHO ATC licence terms for commercial apps (Centre follows WHO CC terms, Feb 2024; attribution required; commercial-copying clause not read; ask whocc@fhi.no). openFDA CC0 is confirmed (open.fda.gov/license).`

11. **File:** `research/areas/06-medications-supplements.md` (data table, WHO row)
    - Old: `Free online search; Excel/XML available. Use must follow WHO guidelines; terms for embedding in commercial software need checking with the Centre (see Unverified).`
    - New: `Free online search; updated every January. Use requires reference to the WHO Collaborating Centre; the Centre takes no responsibility for use in electronic health systems. Machine-readable file and commercial embedding terms not verified; ask the Centre (whocc@fhi.no).`

12. **File:** `research/areas/06-medications-supplements.md` (data table, ANMDMR row)
    - Old: `ANMDMR is legally responsible for keeping the Nomenclator updated. No bulk export or API confirmed (see Unverified).`
    - New: `ANMDMR is legally responsible for keeping the Nomenclator updated (incl. dispensing class). National SmPC/leaflet PDFs at anm.ro/_/_RCP/ and anm.ro/_/_PRO/. Quarterly Buletin informativ PDFs. No bulk export, API, update frequency or reuse terms found (v4). Centrally authorised products (e.g. Rybelsus, Mounjaro, Forxiga, Jardiance, Xarelto): use EMA "_ro" product information.`

13. **File:** `research/areas/06-medications-supplements.md` (data table, EMA SPOR row)
    - Old: `Public PMS API announced for 2026; dates may have moved; registration needed for full API (search summary).`
    - New: `PMS Public API released as beta in 2026 (FHIR R5; registered users; token roles PMS-PUBLIC-USER and PMS-SEARCH-VIEW-EXPORT; confidential fields excluded; EMA API Terms and Conditions apply, text not read). ePI: read-only FHIR API (EU ePI Common Standard). EPAR spreadsheets via "Download medicine data".`

14. **File:** `research/areas/06-medications-supplements.md` (data table, openFDA row)
    - Old: `Free API key; 240 requests/min and 120,000/day per key; licence reported as CC0 in a secondary source (see Unverified).`
    - New: `Free API key; 240 requests/min and 120,000/day per key (without key: 1,000/day per IP). Licence: CC0 1.0 unless otherwise noted (open.fda.gov/license).`

15. **File:** `research/areas/06-medications-supplements.md` (data table, RxNorm row)
    - Old: `APIs free, no licence for most functions; limit 20 requests/second/IP; full dataset download needs free UMLS licence; some sources restricted.`
    - New: `APIs free, no licence except getProprietaryInformation (UMLS licence); limit 20 requests/second/IP (HTTP 403 above it); NLM advises caching 12-24 h; full dataset download needs free UMLS licence; sources with SRL 1-4 restricted.`

16. **File:** `research/areas/06-medications-supplements.md` (add after A24 as new row A25, and add as Rule 20)
    - Old: (none)
    - New row: `| A25 | SGLT2 inhibitors (dapagliflozin, empagliflozin and other gliflozins, ATC A10BK*): do not suggest ketogenic/very low-carb plans; warn before fasting days, very low-calorie diets, heavy alcohol or dehydration (heat, vomiting). | EU SmPC 4.4: higher DKA risk with "conditions that lead to restricted food intake or severe dehydration" and alcohol abuse; US Jardiance label 5.1 names "ketogenic diet" and "reduced caloric intake" | People on SGLT2 inhibitors | A for fasting/dehydration/alcohol warning (EU SmPC, search extract); B for ketogenic block (US label + ADA). | v4; 05 [R44] |`
    - New rule: `20. IF ATC starts with A10BK THEN block ketogenic/very low-carb plans and show a ketoacidosis warning on fasting days, very low-calorie plans, heavy alcohol logs and dehydration events (heat, vomiting, diarrhoea) (v4 Item 7).`

17. **File:** `research/README.md` (hard rule 5)
    - Old: `(05 Rule 3; gaps §2.1.) Grade C (case reports and mechanism).`
    - New: `(05 Rule 3; gaps §2.1; 06 A25.) Grade B for the ketogenic block (US Jardiance label names "ketogenic diet"; ADA "should be avoided"). Grade A for warning on fasting, restricted food intake, severe dehydration and alcohol (EU SmPC 4.4, search extract).`

18. **File:** `research/README.md` (line 459)
    - Old: `Note: ATC codes quoted in 06 (e.g. B01AA07 for acenocoumarol) were from memory and must be checked in the WHO index (06 Unverified).`
    - New: `Note: ATC codes for the medicines in 06 were checked against the WHO ATC/DDD Index 2026 by search extract (verification/v4-smpc-b-atc.md); aliskiren is still open. Store ATC per product and refresh yearly.`

19. **File:** `research/README.md` (line 534)
    - Old: `3. SmPCs for levothyroxine, bisphosphonates, VKAs (incl. Romanian Trombostop), metformin, SGLT2 inhibitors, spironolactone, lithium, tirzepatide, oral semaglutide (06 fact-check "Remaining limitations").`
    - New: `3. SmPCs for levothyroxine, bisphosphonates, VKAs (incl. Romanian Trombostop), metformin (06 fact-check "Remaining limitations"). SGLT2 inhibitors, spironolactone, eplerenone, lithium, tirzepatide, oral semaglutide and rivaroxaban were checked by search extract in v4; full EU SmPC read (EMA) still needed for the EU Mounjaro 4.5 text and EU SGLT2 4.4 wording.`

20. **File:** `research/README.md` (line 538)
    - Old: `7. ATC codes and the ANMDMR data access route (06 Unverified).`
    - New: `7. ANMDMR Nomenclator machine-readable access and reuse terms; WHO ATC commercial terms; EMA API Terms and Conditions (v4: ATC codes themselves now verified).`

**Network note for the next run:** allow `atcddd.fhi.no`, `www.ema.europa.eu`, `www.medicines.org.uk`, `www.anm.ro` and `nomenclator.anm.ro` (if it exists) in the session's network settings so the full documents can be read.

# P – EFSA reference values and EU law: re-check against primary documents

Checked: 16 Dec 2026. Family: EFSA DRVs/ULs/caffeine (areas 04, 07, 08) and EU/Romanian law (areas 09, behaviour/01, README §7), following up verification v5 and v6.

## Access this time (read first)

**Opened (primary or official):**
- **EFSA 2017, *Dietary reference values for nutrients: Summary report*.** EFSA Supporting Publication 2017:e15121, doi 10.2903/sp.efsa.2017.e15121, approved 4 Dec 2017. PDF: https://www.efsa.europa.eu/sites/default/files/2017_09_DRVs_summary_report.pdf (92 pp.). EFSA's own technical report. It reproduces the summary of every DRV opinion plus the synthetic tables. It is **not** the full opinion, and it states: "This report is not meant to replace the original opinions." Also opened: the summary tables at https://www.efsa.europa.eu/sites/default/files/assets/DRV_Summary_tables_jan_17.pdf.
- **EFSA web pages:**
  - caffeine topic page (https://www.efsa.europa.eu/en/topics/topic/caffeine);
  - caffeine press release 27 May 2015 (https://www.efsa.europa.eu/en/press/news/150527);
  - "EFSA explains risk assessment: Caffeine" leaflet (https://www.efsa.europa.eu/sites/default/files/corporate_publications/files/efsaexplainscaffeine150527.pdf);
  - calcium press release 27 May 2015 (…/press/news/150527-0);
  - DRV topic page, "Last reviewed 5 August 2024" (…/topics/topic/dietary-reference-values);
  - food composition page, "Last reviewed 7 July 2026" (…/data-report/food-composition).
- **EFSA vitamin D UL 2023 and vitamin B6 UL 2023:** official abstracts via PubMed (PMID 37560437, 37207271).
- **MDCG 2019-11 Rev.1** (October 2019, rev.1 June 2025). PDF: https://health.ec.europa.eu/document/download/b45335c5-1679-4c71-a91c-fc7a4d37f12b_en?filename=mdcg_2019_11_en.pdf. The Commission news page says "News announcement 17 June 2025".
- **MDCG 2025-6 / AIB 2025-1**, *Interplay between the MDR & IVDR and the AI Act* (June 2025). PDF: https://health.ec.europa.eu/document/download/b78a17d7-e3cd-4943-851d-e02a2f22bbb4_en?filename=mdcg_2025-6_en.pdf.
- **MDCG guidance index** (health.ec.europa.eu, "guidance-mdcg-endorsed-documents-and-other-guidance_en"). It lists "MDCG 2019-11 rev.1 … June 2025" as the current version. No Rev.2 is listed.

**Still blocked:**
- **eur-lex.europa.eu:** every URL (HTML, PDF, ELI) returns HTTP 202 with an empty body, which is a bot-challenge page. WebFetch also got an empty page. No legal text could be read there.
- **www.efsa.europa.eu/en/efsajournal/pub/…** and **efsa.onlinelibrary.wiley.com:** HTTP 403 Cloudflare "Just a moment… Enable JavaScript". So no full EFSA Journal opinion was opened. Values below come from EFSA's own 2017 summary report.
- **Some EFSA press releases** (130110, 160817, nda100326, 161028) returned HTTP 429 (rate limit).
- **Hosts outside the allowlist:** multimedia.efsa.europa.eu (DRV Finder), legislatie.just.ro, cdep.ro and commission.europa.eu were not tried, or were refused.

Grading: "CONFIRMED (EFSA summary report)" means EFSA's own wording and tables, one step from the opinion. That is enough for grade A on the value.

---

## 1. EFSA dietary reference values

### E1. Energy increments in pregnancy and lactation — CONFIRMED
- **Claim:** 04 V1, key finding 4, Rule 3, Rule 11; ref [2] marked "(search summary)". "Pregnancy +70 / +260 / +500 kcal/day (T1/T2/T3); exclusive breastfeeding +500 kcal/day (first 6 months)".
- **Primary:** EFSA 2017 summary report, section on energy, p. ~16:
  - "a mean gestational increase in body mass of 12 kg was considered … the average additional energy requirement for pregnancy is 320 MJ (76,530 kcal) which equates to approximately 0.29 MJ/day (70 kcal/day), 1.1 MJ/day (260 kcal/day) and 2.1 MJ/day (500 kcal/day) during the first, second and third trimesters, respectively (Table 1)."
  - "For women exclusively breastfeeding during the first six months after birth, the additional energy requirement during lactation was estimated factorially as 2.1 MJ/day (500 kcal/day) over pre-pregnancy requirements".
  - "No additional energy requirement is proposed for women lactating beyond the sixth month".
- **Note:** the "no increment after 6 months" point matches Nouri (04 Rule 11 gives +500 only for 0–6 months).

### E2. Protein PRI and increments — CONFIRMED
- **Claim:** 04 V2, Rule 3, Rule 11; ref [3]. "PRI 0.83 g/kg … Pregnancy +1 / +9 / +28 g/day; lactation +19 g/day (0–6 months), +13 g/day (after 6 months)".
- **Primary:** EFSA 2017 summary report, protein section and Table 3:
  - "the value of 0.83 g/kg body weight per day as the Population Reference Intake (PRI)";
  - "for pregnant women a PRI for protein of 1, 9 and 28 g/d in the first, second and third trimesters, respectively, is proposed in addition to the PRI for non-pregnant women (Table 3)";
  - "an additional 19 g protein/d during the first six months of lactation (exclusive breastfeeding), and 13 g protein/d after six months (partial breastfeeding)".
  - The table row "≥ 18 y … 0.83" shows the PRI has no upper age cut-off.

### E3. Calcium — CONFIRMED (values); CORRECTED (citation)
- **Claim:** 04 V7, Rule 16; ref [4] "Press release on calcium DRVs (PRI 1000 mg 18-24 y; 950 mg ≥25 y; 1150 mg 11-17 y) … (search summary)". 07 Unverified: "PRI via EFSA search extracts".
- **Primary:** EFSA 2017 summary report §4.1 Calcium, p. 25:
  - "when dermal losses are added this gives a PRI of 950 mg/day (Table 5, Table 7)";
  - "the PRIs for children aged 1–3, 4–10 and 11–17 years are 450, 800 and 1,150 mg/day";
  - "The AR for young adults (18–24 years) … is 860 mg/day … the PRI is 1,000 mg/day";
  - "the PRI for non-pregnant women also applies to pregnant and lactating women of the same age groups".
- **Correction:** the calcium press release (27 May 2015, …/press/news/150527-0, opened) gives **no values**. It only says EFSA "has proposed dietary reference values (DRVs) for calcium". Ref [4] should cite the opinion (EFSA J 2015;13(5):4101) and the summary report, not the press release or BfR.
- **UL 2,500 mg:** unchanged; already primary via PubMed abstract (v5).

### E4. Choline — CONFIRMED
- **Claim:** 04 V14; ref [11]. "AI 400 mg/day; Pregnancy 480; lactation 520 mg/day".
- **Primary:** EFSA 2017 summary report §5.2:
  - "For all adults, the Panel set an AI of 400 mg/day";
  - "AIs ranging from 140 mg/day (1–3 years) to 400 mg/day (15–17 years)";
  - "For pregnant women, the Panel set an AI of 480 mg/day";
  - "The Panel set an AI of 520 mg/day" (lactation).
- **Extra:** the 15–17 y choline AI is also 400 mg.

### E5. Dietary fibre 25 g — CONFIRMED
- **Claim:** 04 V4; ref [12]; 01 R5.
- **Primary:** EFSA 2017 summary report, carbohydrates section: "Based on the available evidence on bowel function, the Panel considers dietary fibre intakes of 25 g per day to be adequate for normal laxation in adults (Table 2)." Children: "A fibre intake of 2 g per MJ is considered adequate for normal laxation in children".

### E6. Water AIs and the male P95 of 4.0 L — CONFIRMED; 08 Unverified item CORRECTED
- **Claim:**
  - 04 V5 and ref [78]; 08 R1.
  - 08 line 216: "The claim that it matches an EFSA male P95 of 4.0 L could not be verified".
  - 08 Unverified: "EFSA male P95 of 4.0 L total water … Not found in any retrieved source."
- **Primary:** EFSA 2017 summary report, water section, p. 20–21:
  - "Adequate total water intakes for females would have to be 2.0 L/day (95th percentile 3.1 L) and for males 2.5 L/day (95th percentile 4.0 L) (Table 2)";
  - "proposes the same water intake as in non-pregnant women plus an increase in proportion to the increase in energy intake (300 mL/day)";
  - "adequate water intakes for lactating women of about 700 mL/day above the adequate intakes of non-lactating women";
  - "These adequate intakes apply only to conditions of moderate environmental temperature and moderate physical activity levels (PAL = 1.6)";
  - "Adolescents of 14 years and older are considered as adults with respect to adequate water intake".
- **Verdict:** the P95 of 4.0 L for men is EFSA's own figure, so the 4 L sedentary cap is anchored. The 1.6/2.0 L drinks split remains a derivation (v5).

### E7. Iodine (including 15–17 y) — CONFIRMED (primary replaces BfR)
- **Claim:** 04 V11, Unverified "130 µg/day … via BfR restatement"; 07 R5.
- **Primary:** EFSA 2017 summary report §4.5:
  - "an Adequate Intake (AI) for iodine for adult men and women can be set at 150 µg/day";
  - "AIs of 70 µg/day to 130 µg/day were derived";
  - "an AI of 200 µg/day is proposed for pregnant women";
  - for lactation, "the same AI is proposed as for pregnant women, i.e. 200 µg/day".
- **Age bands:** Table 5/7 (minerals) rows read "11–14 … 120" and "15–17 … 130" under "Iodine (μg/d)".

### E8. Iron (adolescents, pregnancy, lactation) — CONFIRMED
- **Claim:** 04 V6, Rule 1; ref [75]. Boys 12–17 y 11 mg; girls 12–17 y 13 mg; pregnancy and lactation 16 mg.
- **Primary:** EFSA 2017 summary report §4.6:
  - "a PRI of 16 mg/day for premenopausal women";
  - "The PRI for boys is 11 mg/day … After rounding, the PRI is 13 mg/day for girls (Table 7)";
  - pregnancy: "The Panel therefore considers that no additional iron is required in pregnancy (Table 6, Table 7)";
  - lactation: "the AR and PRI for lactating women are the same as for non-pregnant women of childbearing age".
- **Safe level of 40 mg/day (adults incl. pregnancy/lactation) and 35 mg (15–17 y):** also restated on EFSA's DRV topic page, "Milestones 2024 June".

### E9. Folate — CONFIRMED
- **Claim:** 04 V9, key finding 4, Rules 4 and 11; ref [76] "(search summary)".
- **Primary:** EFSA 2017 summary report, folate section:
  - "A Population Reference Intake (PRI) of 330 µg DFE/day is derived";
  - PRIs "range from 120 μg DFE/day for 1–3 year old children to 330 μg DFE/day for both boys and girls aged 15–17 years";
  - "an AI of 600 μg DFE/day for folate is proposed for pregnancy";
  - lactation: "a PRI of 500 μg DFE/day is established".
- **UL:** the DRV topic page ("2023 November") says "Existing ULs for folate for all population groups (e.g. 1000 micrograms per day for adults) remain unchanged and a new UL of 200 micrograms per day for infants aged 4–11 months is established." So the 1,000 µg UL in 04 V9 and Rule 20 is current. Nouri has no infant users (minimum age 16), so the new infant UL does not matter.

### E10. Vitamin D AI — CONFIRMED (closes 07 Unverified)
- **Claim:** 04 V8 and ref [74] "(search summary)"; 07 R7 and conflict 1; 07 Unverified: "EFSA vitamin D AI 15 µg/day (2016) … original DRV opinions were not re-retrieved".
- **Primary:** EFSA 2017 summary report §5.12:
  - "For adults, the Panel sets an AI for vitamin D at 15 µg/day … at this intake, the majority of the adult population will achieve a serum 25(OH)D concentration near or above the target of 50 nmol/L";
  - "For children aged 1–17 years … 15 µg/day";
  - "For pregnant and lactating women … 15 µg/day";
  - "The Panel underlines that the meta-regression analysis … was done on data collected under conditions of assumed minimal cutaneous vitamin D synthesis. In the presence of cutaneous vitamin D synthesis, the requirement for dietary vitamin D is lower or may even be zero."
- **Relevance to the user's vitamin D decision** (mention official winter advice without prescribing): this EFSA sentence is the official basis for saying that dietary needs are higher when skin synthesis is low, as in winter. EFSA does **not** give a seasonal dose. The 50 nmol/L (20 ng/mL) target in 07 conflict 2 is confirmed.

### E11. Vitamin D UL — CONFIRMED (year is 2023, not 2024)
- **Claim:** 04 V8 and Rule 20; 07 R7 and Rule 2; README §upper-limit stacking. The task brief said "ULs 2024 vitamin D".
- **Primary:** EFSA NDA 2023, EFSA J 21(8):e08145, PMID 37560437, doi 10.2903/j.efsa.2023.8145 (abstract): "A UL of 100 μg vitamin D equivalents (VDE)/day is established for adults (including pregnant and lactating women) and for adolescents aged 11-17 years … For children aged 1-10 years, a UL of 50 μg VDE/day". EFSA DRV topic page: "2023 August EFSA maintains the tolerable upper intake level for vitamin D at 100 micrograms per day for adults".
- **Verdict:** the research files already cite 2023 correctly. No vitamin D UL dated 2024 exists. 100 µg = 4,000 IU (arithmetic). No file change needed.

### E12. EPA+DHA 250 mg and pregnancy DHA — CONFIRMED (closes 07 Unverified)
- **Primary:** EFSA 2017 summary report, fats section:
  - "the Panel proposes to set an Adequate Intake of 250 mg for eicosapentaenoic acid plus docosahexaenoic acid for adults based on cardiovascular considerations";
  - "To this intake 100 to 200 mg of preformed docosahexaenoic acid should be added during pregnancy and lactation".

### E13. Caffeine safe levels (2015) — CONFIRMED (EFSA pages); opinion PDF STILL CANNOT OPEN
- **Claim:** 04 V24, L4, Rule 5; ref [27] "(search summary)"; 01 R18–R20; 08 R8; README row 20.
- **Primary (EFSA topic page, opened; identical wording in "EFSA explains risk assessment: Caffeine", 27 May 2015):**
  - "Single doses of caffeine up to 200mg – about 3mg per kilogram of body weight (mg/kg bw) from all sources do not raise safety concerns for the general healthy adult population. The same amount … less than two hours prior to intense physical exercise".
  - "Single doses of 100mg (about 1.4mg/kg bw) of caffeine may affect sleep duration and patterns in some adults, particularly when consumed close to bedtime."
  - "Intakes up to 400mg per day (about 5.7mg/kg bw per day) consumed throughout the day do not raise safety concerns for healthy adults in the general population, except pregnant women."
  - Under the heading "Pregnant/lactating women": "Caffeine intakes from all sources up to 200mg per day consumed throughout the day do not raise safety concerns for the foetus."
  - Children and adolescents: "A safety level of 3mg/kg bw per day is also proposed for habitual caffeine consumption".
- **Verdict:** 400 / 200 single / 200 pregnancy: CONFIRMED. Lactation 200 mg: EFSA places lactating women under the 200 mg heading, but the topic-page sentence mentions only the foetus. The abstract sentence on breastfed infants (v5) remains seen only in search extracts, because the EFSA Journal is behind Cloudflare. Keep 200 mg/day for lactation (grade A–).
- **New and useful:** EFSA's own "100 mg close to bedtime may affect sleep" supports the README's caffeine-sleep rule.
- **Superseded?** No. The topic page still lists the 2015 opinion as the reference.

### E14. EFSA EU food composition database — CORRECTED
- **Claim:** 07 data-source table: "Open access planned mid-2026; release not confirmed [62] | Watch for release".
- **Primary:** EFSA "Food composition" page, "Last reviewed date: 7 July 2026": "EFSA developed a new comprehensive Open Access European Food Composition database (EU FCDB) … food composition data covering approximately 28,000 food commodities, including fortified foods and food supplements, were collected and harmonised … integrates information from at least 16 national food composition databases". The page links "Food composition data 2026", an interactive dashboard at …/microstrategy/food-composition-data-2026.
- **Not checked:** bulk-download format and licence. Romania's inclusion is also unconfirmed.

### E15. Other EFSA items noticed
- **Vitamin B6 UL 12 mg/day** (04 V19, Rule 20): CONFIRMED. The PMID 37207271 abstract gives "a UL of 12 mg/day is established … for adults (including pregnant and lactating women)". The 12.5 mg figure on the topic page is an intermediate step, not the UL.
- **EFSA DRV topic page:** "DRVs are not nutrient goals or recommendations for individuals … DRVs are intended for healthy people. Those who suffer from diseases may have different needs." This supports Nouri's framing of targets as reference values and its clinician override for conditions.
- **DRV Finder** (multimedia.efsa.europa.eu): host not allowed. The topic page confirms it was "launched" in November 2018. All values above match the summary report it draws on.

---

## 2. EU medical-device law (MDR 2017/745, MDCG)

### L1. MDR Recital 19 — STILL CANNOT OPEN (EUR-Lex); supported by MDCG
- **Claim:** 09 key finding and §1, "Software for 'life-style and well-being purposes' is not a medical device (MDR Recital 19, quoted in secondary sources)".
- **Status:** EUR-Lex returned an empty 202 page. MDCG 2019-11 Rev.1 does not quote Recital 19, but §3.1 says the same in its own words: "software only intended for non-medical purposes (excluding MDR Annex XVI devices), such as invoicing, staff planning, e-mailing, web or voice messaging, data parsing, word processing, and back-up, wellness or fitness apps, do not qualify as MDSW."
- **Verdict:** the wording of Recital 19 itself is still from secondaries. The principle is confirmed by official MDCG guidance.

### L2. MDR Annex VIII Rule 11 — CONFIRMED (official MDCG quotation); tiny wording fix
- **Primary:** MDCG 2019-11 Rev.1, §4.2.1 "Rule 11 – Software for decisions with diagnosis or therapeutic purposes or software intended to monitor physiological processes", p. 17. "Rule 11 states:
  - Software intended to provide information which is used to take decisions with diagnosis or therapeutic purposes is classified as class IIa, except if such decisions have an impact that may cause: death or an irreversible deterioration of a person's state of health, in which case it is in class III; or a serious deterioration of a person's state of health or a surgical intervention, in which case it is classified as class IIb.
  - Software intended to monitor physiological processes is classified as class IIa, except if it is intended for monitoring of vital physiological parameters, where the nature of variations of those parameters is such that it could result in immediate danger to the patient, in which case it is classified as class IIb.
  - All other software is classified as class I."
- **Correction:** 09 §1 ends the quote with "All other software **are** classified as class I". The MDCG quotation reads "**is**".
- **Also from MDCG (§4.2.1):** "this sub-rule is generally applicable to all MDSW (excluding those MDSW that have no medical purpose)". In other words, any MDSW is at least class IIa under 11a unless it has no medical purpose.

### L3. MDR Art. 2(1) "medical device" definition — CONFIRMED
- **Primary:** MDCG 2019-11 Rev.1 §2, which quotes the definition: "'medical device' means any instrument, apparatus, appliance, software … intended by the manufacturer to be used … for … diagnosis, prevention, monitoring, prediction, prognosis, treatment or alleviation of disease".
- **Note:** "prevention" and "prediction" are medical purposes (v6 note stands).

### L4. MDCG 2019-11 Rev.1 date and currency — CONFIRMED
- **Primary:** the PDF cover reads "October 2019 / June 2025 rev.1". The news page reads "News announcement 17 June 2025". The MDCG guidance index (opened 16 Dec 2026) still lists "MDCG 2019-11 rev.1 … June 2025" as current, so there is no Rev.2.

### L5. MDCG qualification decision steps — CORRECTED (now complete; was partly unconfirmed)
- **Primary:** MDCG 2019-11 Rev.1 §3.2, "Decision steps for deciding if a software is covered by Medical Device Regulations (Figure 1)":
  1. "if the product is software according to Section 2 … then it may be a MDSW, proceed to decision step 2";
  2. "if the product is an MDR Annex XVI device, or is an accessory for a medical device, or is software driving or influencing the use of a medical device, then it must be considered as part of that device …";
  3. "if the software does perform an action on data, or performs an action beyond storage, archival, communication, simple search, lossless compression … then it may be a MDSW";
  4. "is the action for the benefit of individual patients?" Not for individual patients are software "intended only to aggregate population data, provide generic diagnostic or treatment pathways (not directed to individual patients), scientific literature, medical atlases, models and templates";
  5. "Is the software medical device software (MDSW) according to the definition of this guidance?"
- **Changes from v6:** v6 lacked "lossless compression" in step 3 and the full list.
- **Relevance:** step 4 supports Nouri's "general guideline information" framing. Note that software filtering guidance *for an individual's reported condition* is directed to an individual.

### L6. MDCG Rev.1 content: "keeps qualification logic" and the "diet to reduce disease risk" example — CORRECTED
- **Claim:** 09 §1: "MDCG 2019-11 Rev.1 … keeps the qualification logic and adds examples, including on illness-prevention software; secondary sources say suggesting measures such as diet to reduce disease risk is discussed as an example".
- **Primary:** Rev.1 change table (p. 1):
  - "1. Scope clarification";
  - "3. Addition of considerations related to the importance of crafting a clear intended purpose and references to modular MDSW";
  - "3.1 Clarifications on the scope of document with regards to Annex XVI software";
  - "3.2 Addition of new examples, including MDSW intended to treat";
  - "4.2.1 Addition of clarification to Rule 11 (Subrule a). Addition of references and examples on devices intended to prevent the risk of illness […]";
  - "7. Update and further elaboration on 'Modules'";
  - "Annex I c.1 … European Health Data Space";
  - "Annex IV Inclusion of a new Class I example".
- **The prevention example (§4.2.1, p. 17–18)** is: "a device intended to prevent the risk of illnesses or pathologies by analysing physiological parameters (e.g. placement of the dorsal vertebrae, analysis of arterial stiffness, etc.) can be considered as a device providing information which is used to take decisions with diagnosis purpose (potential detection of pathologies) and in this case is in class IIa."
- **Diet appears only once** (§3.2 examples): "MDSW intended to alleviate certain eating disorder behaviours such as bulimia and anorexia. The MDSW reacts on different patient inputs related of the disease (diet, physical activity, body image, etc.) via personalized psycho-educational interactive and immersive workshops". That is listed as a qualifying MDSW.
- **New Class I examples (Annex IV):** a fertility-status app (BBT + menstruation) and a communication-aid app, both "class I per Rule 11c".
- **Verdict:**
  - No "diet to reduce disease risk" example exists.
  - The decision steps are not listed as changed, so "keeps the qualification logic" is fair.
  - Rule 11a was clarified: prevention software that analyses physiological parameters is IIa.
  - The eating-disorder example matters to Nouri: an ED-alleviation feature is a medical device. Nouri's ED safeguards must stay "signpost and switch off tracking", never "treat".

### L7. "Placing on the market" — CONFIRMED (definition only)
- **Primary:** MDCG §2: "'Placing on the market' means the first making available of a device, other than an investigational device, on the Union market" (MDR Art. 2(28)). "Putting into service" is defined as made available "to the final user as being ready for use on the Union market for the first time" (Art. 2(29)).
- **Still interpretation:** whether a developer-only tool is outside these definitions. The Art. 2(27) "making available … in the course of a commercial activity, whether in return for payment or free of charge" text was not opened (EUR-Lex).

### L8. Rule 11 reform COM(2025) 1023 — CORRECTED (status); text STILL CANNOT OPEN
- **Claim:** 09 conflict 7 and Unverified: "status unverified".
- **Found (search snippets of Council and EESC pages; not opened):**
  - Commission proposal of **16 December 2025**, procedure **2025/0404(COD)**;
  - the Council working party began article-by-article examination on 23 March 2026;
  - the EPSCO Council "took note of a progress report" on 16 June 2026;
  - Parliament aimed to vote its position "by the end of December 2026 or early 2027";
  - the EESC adopted an opinion (191/0/4).
- **Not found:** any adoption, and the Rule 11 wording of the proposal. health.ec.europa.eu "new-regulations" (opened) does not mention it.
- **Verdict:** not law as of Dec 2026. Grade C (snippets).

---

## 3. AI Act (Reg. 2024/1689)

### L9. High-risk route for an AI medical device (Art. 6(1)) — CONFIRMED and contested point resolved; wording CORRECTED
- **Claim:** 09 §2: "An AI system that is itself a medical device needing third-party conformity assessment (in practice class IIa and above) is high-risk under Art. 6(1)". v6 B2 left "self-certified class I" contested.
- **Primary:** MDCG 2025-6 / AIB 2025-1 (June 2025), Q2: "A MDAI is considered a high-risk AI system under Article 6(1) AIA if it meets both of the following conditions: 1. the MDAI is a safety component, or the AI system is itself a medical device and 2. the MDAI is subject to a third-party conformity assessment by a notified body in accordance with the MDR/IVDR".
- **Table 1:**
  - "MDR Class I (non-sterile, non-measuring, non-reusable surgical) – No [notified body] – No [high-risk]";
  - "MDR Class I (sterile, measuring, reusable surgical) – Yes – Yes";
  - "MDR Class IIa, IIb, III – Yes – Yes".
- **Q4:** "the AIA does not impact the risk classification of medical devices … under the MDR or IVDR … The application of Article 5 AIA, prohibited AI practices and Article 50 AIA transparency obligations … does not depend on the MDR/IVDR classification."
- **Verdict:** a self-certified class I MDSW is **not** high-risk under Art. 6(1) (joint MDCG/AIB view, not binding). "In practice class IIa and above" should also name class I with notified-body involvement, though that rarely applies to software. Art. 50 applies whatever the MDR class.

### L10. Art. 50(1) wording and 2 Aug 2026 date — STILL CANNOT OPEN
- EUR-Lex is blocked. MDCG 2025-6 confirms that Art. 50 applies independently of MDR class, but it does not quote Art. 50(1) or give its date.
- v6's AI Act Service Desk snippet remains the source. Grade B is unchanged.

### L11. Digital Omnibus = Reg. (EU) 2026/1744 and its dates — STILL CANNOT OPEN
- The EUR-Lex ELI returns an empty page. There is no new information beyond v6.

---

## 4. GDPR, Romania, food-claims law, Digital Fairness Act

| Id | Claim (file) | Result |
|---|---|---|
| L12 | GDPR Art. 9(2)(a) explicit consent (09 key findings, §3, R21) | STILL CANNOT OPEN (EUR-Lex empty 202). v6 secondary-verbatim stands. |
| L13 | GDPR Art. 8(1), age 16, lowering to 13 (09, README §7) | STILL CANNOT OPEN. v6 stands, including the scope note that Art. 8 is tied to Art. 6(1)(a) consent. |
| L14 | Romania Law 190/2018 sets no different age (09 R21, README) | STILL CANNOT OPEN (legislatie.just.ro not on the allowlist). |
| L15 | Romanian "Digital Age of Majority" bill (09 §3, README §7) | STILL CANNOT OPEN (cdep.ro not allowed). A Dec 2026 search found no Chamber vote or promulgation. An advocacy commentary names the Chamber file **PL-x 356/2025**, "still under debate". The status "not law" stands, now extended to Dec 2026 (grade C). |
| L16 | Reg. 1924/2006 Art. 12 (09 §4) | STILL CANNOT OPEN. v6 stands; point (c) still needs the EU wording. |
| L17 | Reg. 1169/2011 Art. 7(3)–(4) (09 §4) | STILL CANNOT OPEN. v6 stands. |
| L18 | EU Digital Fairness Act proposal, 11 Nov 2026 (behaviour/01 [72]) | STILL CANNOT OPEN (EUR-Lex blocked; commission.europa.eu not on the allowlist). Search snippets give the number **COM(2026) 1100**, procedure **2026/0356(COD)**, with companion texts COM(2026) 1110 and COM(2026) 1120. "Streaks" by name appears only in a pre-proposal law-firm preview (June 2026). The proposal must still pass Parliament and Council. Keep "default-off push" and "streak switch-off" as reported, not confirmed. |

---

## 5. Summary

| Id | Item | Verdict |
|---|---|---|
| E1 | Energy +70/+260/+500; lactation +500 | CONFIRMED |
| E2 | Protein 0.83; +1/+9/+28; +19/+13 | CONFIRMED |
| E3 | Calcium 1000/950/1150 | CONFIRMED; ref [4] CORRECTED |
| E4 | Choline 400/480/520 | CONFIRMED |
| E5 | Fibre 25 g | CONFIRMED |
| E6 | Water 2.0/2.5, +300/+700; male P95 4.0 L | CONFIRMED; 08 Unverified CORRECTED |
| E7 | Iodine 150/200/200; 130 at 15–17 | CONFIRMED |
| E8 | Iron 11/13/16/16 | CONFIRMED |
| E9 | Folate 330/600/500; UL 1000 unchanged 2023 | CONFIRMED |
| E10 | Vitamin D AI 15 µg; "may even be zero" with skin synthesis | CONFIRMED; 07 Unverified CORRECTED |
| E11 | Vitamin D UL 100/50 µg (2023) | CONFIRMED |
| E12 | EPA+DHA 250 mg; +100–200 mg DHA | CONFIRMED |
| E13 | Caffeine 400/200/200 | CONFIRMED (EFSA pages); opinion text STILL CANNOT OPEN |
| E14 | EFSA EU FCDB status | CORRECTED |
| E15 | B6 UL 12 mg | CONFIRMED |
| L1 | Recital 19 | STILL CANNOT OPEN (principle confirmed by MDCG) |
| L2 | Rule 11 text | CONFIRMED; "are" → "is" CORRECTED |
| L3 | Art. 2(1) definition | CONFIRMED |
| L4 | MDCG Rev.1 date, current | CONFIRMED |
| L5 | MDCG decision steps | CORRECTED (completed) |
| L6 | MDCG "diet" example | CORRECTED |
| L7 | Placing on the market definition | CONFIRMED (definition) |
| L8 | COM(2025) 1023 status | CORRECTED (status, snippets) |
| L9 | AI Act Art. 6(1) route | CONFIRMED; wording CORRECTED |
| L10 | Art. 50(1) text and date | STILL CANNOT OPEN |
| L11 | Digital Omnibus 2026/1744 | STILL CANNOT OPEN |
| L12–L18 | GDPR 9, GDPR 8, Law 190/2018, RO bill, 1924 Art. 12, 1169 Art. 7, DFA | STILL CANNOT OPEN (7) |

Counts:
- CONFIRMED: 19 (E1–E13 and E15 = 14 items, plus L2, L3, L4, L7, L9).
- CORRECTED: 9 (E3 citation, E6 P95, E10 Unverified note, E14, L2 wording, L5, L6, L8, L9 wording).
- STILL CANNOT OPEN: 11 (L1, L10, L11, L12–L18, and the E13 opinion text).

What would unblock the rest: EUR-Lex and the EFSA Journal both sit behind JavaScript bot challenges, so allowing the host is not enough. Possible routes:
- the Publications Office's CELLAR (publications.europa.eu);
- the AI Act Service Desk (ai-act-service-desk.ec.europa.eu);
- legislatie.just.ro (Romania);
- multimedia.efsa.europa.eu (DRV Finder);
- the EFSA Journal opinions via PMC (some are back-deposited).

---

## Corrections to apply

1. **File:** areas/08-hydration.md
   - Old: `(The 4 L figure is a Nouri design choice. The claim that it matches an EFSA male P95 of 4.0 L could not be verified; see Unverified.)`
   - New: `(The 4 L figure is a Nouri design choice. It matches EFSA's 95th percentile of total water intake for men: "for males 2.5 L/day (95th percentile 4.0 L)", EFSA 2017 DRV summary report, water section; verification/p-efsa-eu-law.)`

2. **File:** areas/08-hydration.md
   - Old: `- **EFSA male P95 of 4.0 L total water** (used to justify the 4 L sedentary cap). Not found in any retrieved source.`
   - New: `- (Resolved in verification/p-efsa-eu-law) EFSA male P95 of 4.0 L total water: EFSA 2017 DRV summary report (doi 10.2903/sp.efsa.2017.e15121), water section: females 2.0 L/day (95th percentile 3.1 L), males 2.5 L/day (95th percentile 4.0 L).`

3. **File:** areas/04-who-you-are.md (ref 4)
   - Old: `4. EFSA. Press release on calcium DRVs (PRI 1000 mg 18-24 y; 950 mg ≥25 y; 1150 mg 11-17 y). 2015. https://www.efsa.europa.eu/en/press/news/150527-0 ;`
   - New: `4. EFSA NDA Panel. Scientific Opinion on Dietary Reference Values for calcium. EFSA Journal 2015;13(5):4101. Values (PRI 1000 mg 18-24 y; 950 mg ≥25 y; 1150 mg 11-17 y; same in pregnancy/lactation) confirmed in EFSA 2017 DRV summary report §4.1, doi 10.2903/sp.efsa.2017.e15121 (verification/p-efsa-eu-law). The press release https://www.efsa.europa.eu/en/press/news/150527-0 (27 May 2015) gives no values ;`

4. **File:** areas/04-who-you-are.md (ref 2)
   - Old: `https://www.efsa.europa.eu/en/press/news/130110 (search summary)`
   - New: `https://www.efsa.europa.eu/en/press/news/130110 ; values confirmed in EFSA 2017 DRV summary report, energy section, doi 10.2903/sp.efsa.2017.e15121 (verification/p-efsa-eu-law)`

5. **File:** areas/04-who-you-are.md (ref 3)
   - Old: `DOI 10.2903/j.efsa.2012.2557 (search summary)`
   - New: `DOI 10.2903/j.efsa.2012.2557 ; values confirmed in EFSA 2017 DRV summary report, protein section and Table 3 (verification/p-efsa-eu-law)`

6. **File:** areas/04-who-you-are.md (ref 11)
   - Old: `https://efsa.europa.eu/en/efsajournal/pub/4484 (search summary)`
   - New: `https://efsa.europa.eu/en/efsajournal/pub/4484 ; values confirmed in EFSA 2017 DRV summary report §5.2 (AI 400 mg adults and 15-17 y; 480 pregnancy; 520 lactation) (verification/p-efsa-eu-law)`

7. **File:** areas/04-who-you-are.md (ref 12)
   - Old: `https://www.efsa.europa.eu/fi/press/news/nda100326 (search summary)`
   - New: `https://www.efsa.europa.eu/fi/press/news/nda100326 ; values confirmed in EFSA 2017 DRV summary report (fibre "25 g per day to be adequate for normal laxation in adults"; water 2.0/2.5 L) (verification/p-efsa-eu-law)`

8. **File:** areas/04-who-you-are.md (ref 27)
   - Old: `https://www.efsa.europa.eu/en/topics/topic/caffeine (search summary)`
   - New: `https://www.efsa.europa.eu/en/topics/topic/caffeine (topic page opened 16 Dec 2026: single doses up to 200 mg and 400 mg/day for healthy adults; "Pregnant/lactating women" up to 200 mg/day; 100 mg near bedtime may affect sleep. Opinion PDF not opened; verification/p-efsa-eu-law)`

9. **File:** areas/04-who-you-are.md (ref 74)
   - Old: `press release https://www.efsa.europa.eu/en/press/news/161028 (search summary;`
   - New: `press release https://www.efsa.europa.eu/en/press/news/161028 (confirmed in EFSA 2017 DRV summary report §5.12, which adds "In the presence of cutaneous vitamin D synthesis, the requirement for dietary vitamin D is lower or may even be zero";`

10. **File:** areas/04-who-you-are.md (ref 75)
    - Old: `https://www.efsa.europa.eu/en/efsajournal/pub/4254 (search summary;`
    - New: `https://www.efsa.europa.eu/en/efsajournal/pub/4254 (confirmed in EFSA 2017 DRV summary report §4.6: boys 12-17 y 11 mg, girls 12-17 y 13 mg, pregnancy and lactation same as premenopausal women;`

11. **File:** areas/04-who-you-are.md (ref 76)
    - Old: `(search summary; PRI 330 µg DFE`
    - New: `(confirmed in EFSA 2017 DRV summary report, folate section; UL 1000 µg unchanged per EFSA Nov 2023; PRI 330 µg DFE`

12. **File:** areas/04-who-you-are.md (ref 78)
    - Old: `DOI 10.2903/j.efsa.2010.1459 (search summary;`
    - New: `DOI 10.2903/j.efsa.2010.1459 (confirmed in EFSA 2017 DRV summary report, water section, incl. P95 3.1 L women / 4.0 L men;`

13. **File:** areas/04-who-you-are.md (Unverified)
    - Old: `via BfR restatement; abstract confirms child AIs up to 130 µg/day.`
    - New: `confirmed in EFSA 2017 DRV summary report Table 5/7 (15–17 y: 130 µg; 11–14 y: 120 µg) (verification/p-efsa-eu-law).`

14. **File:** areas/04-who-you-are.md (Unverified, caffeine bullet)
    - Old: `PDF still not opened (see verification/v5).`
    - New: `Opinion PDF still not opened (EFSA Journal behind a bot check). EFSA's caffeine topic page and "EFSA explains" leaflet (opened) list up to 200 mg/day under the heading "Pregnant/lactating women" (verification/p-efsa-eu-law).`

15. **File:** areas/07-region-diet-choices.md (Unverified)
    - Old: `PRI via EFSA search extracts, UL via the EFSA abstract, verification/v5)`
    - New: `PRI confirmed in EFSA 2017 DRV summary report §4.1, UL via the EFSA abstract; verification/v5 and p-efsa-eu-law)`

16. **File:** areas/07-region-diet-choices.md (Unverified)
    - Old: `- EFSA vitamin D AI 15 µg/day (2016) and EPA+DHA AI 250 mg/day (2010): consistent with the retrieved 2012/2023 EFSA opinions, but the original DRV opinions were not re-retrieved in fact-check.`
    - New: `- (Resolved in verification/p-efsa-eu-law) EFSA vitamin D AI 15 µg/day (target 25(OH)D near or above 50 nmol/L; "In the presence of cutaneous vitamin D synthesis, the requirement for dietary vitamin D is lower or may even be zero") and EPA+DHA AI 250 mg/day (+100–200 mg DHA in pregnancy/lactation): confirmed in the EFSA 2017 DRV summary report (doi 10.2903/sp.efsa.2017.e15121).`

17. **File:** areas/07-region-diet-choices.md (data sources table)
    - Old: `| Open access planned mid-2026; release not confirmed [62] | Watch for release |`
    - New: `| EFSA page (last reviewed 7 July 2026) describes the Open Access EU FCDB as developed (~28,000 foods, ≥16 national databases) and links a "Food composition data 2026" dashboard; download format, Romanian coverage and licence not checked [62] | Check download format and licence before use |`

18. **File:** areas/09-behaviour-safety-regulation.md (§1)
    - Old: `(verbatim as reproduced in Keutzer & Simonsson, JMIR mHealth uHealth 2020, PMID 32589154; EUR-Lex not opened)`
    - New: `(verbatim as quoted in MDCG 2019-11 Rev.1 §4.2.1, opened 16 Dec 2026, and in Keutzer & Simonsson 2020, PMID 32589154; EUR-Lex not opened)`

19. **File:** areas/09-behaviour-safety-regulation.md (§1)
    - Old: `All other software are classified as class I." [57, v6]`
    - New: `All other software is classified as class I." [57, 58, v6, p-efsa-eu-law]`

20. **File:** areas/09-behaviour-safety-regulation.md (§1)
    - Old: `- **MDCG 2019-11 Rev.1 (17 June 2025)** keeps the qualification logic and adds examples, including on illness-prevention software; secondary sources say suggesting measures such as diet to reduce disease risk is discussed as an example [58]. I could not read the primary text (see Unverified).`
    - New: `- **MDCG 2019-11 Rev.1 (17 June 2025; still current Dec 2026)** keeps the five qualification decision steps (software? → Annex XVI/accessory/driving a device? → action on data beyond storage, archival, communication, simple search, lossless compression? → for the benefit of individual patients? → MDSW by definition?). Its change list adds a clear-intended-purpose section, new examples, a Rule 11(a) clarification and a new class I example. Rule 11(a) example: software "intended to prevent the risk of illnesses or pathologies by analysing physiological parameters (e.g. … arterial stiffness)" is class IIa. There is no "diet to reduce disease risk" example. The only diet mention is an MDSW "intended to alleviate certain eating disorder behaviours", which qualifies as a device. "Wellness or fitness apps, do not qualify as MDSW" (§3.1) [58; verification/p-efsa-eu-law].`

21. **File:** areas/09-behaviour-safety-regulation.md (§1)
    - Old: `(MDR Recital 19, quoted in secondary sources) [57, 58].`
    - New: `(MDR Recital 19, quoted in secondary sources; EUR-Lex still not opened). MDCG 2019-11 Rev.1 §3.1 agrees: software for non-medical purposes such as "wellness or fitness apps, do not qualify as MDSW" [57, 58].`

22. **File:** areas/09-behaviour-safety-regulation.md (R20)
    - Old: `Wording from secondary sources, not re-verified by fact-checker | [57, 58] |`
    - New: `Rule 11 wording confirmed in MDCG 2019-11 Rev.1 §4.2.1 (verification/p-efsa-eu-law) | [57, 58] |`

23. **File:** areas/09-behaviour-safety-regulation.md (§2)
    - Old: `(in practice class IIa and above)`
    - New: `(MDCG 2025-6 / AIB 2025-1, Table 1: class IIa, IIb and III, plus class I devices that need a notified body, i.e. sterile, measuring or reusable surgical; self-certified class I is not high-risk; Art. 50 applies whatever the MDR class)`

24. **File:** areas/09-behaviour-safety-regulation.md (conflict 7)
    - Old: `7. **Rule 11 reform.** A Commission proposal (COM(2025) 1023) would relax Rule 11 so more software defaults to class I; status unverified [59].`
    - New: `7. **Rule 11 reform.** A Commission proposal of 16 Dec 2025 (COM(2025) 1023; procedure 2025/0404(COD)) is reported to relax Rule 11 so more software defaults to class I. It was not adopted as of Dec 2026: the Council took note of a progress report on 16 June 2026, and Parliament aimed to vote its position end 2026/early 2027 (Council documents seen via search snippets; proposal text not opened) [59].`

25. **File:** areas/09-behaviour-safety-regulation.md (Unverified)
    - Old: `- Status of the Commission's Rule 11 amendment proposal COM(2025) 1023: unverified.`
    - New: `- COM(2025) 1023 (Rule 11 amendment): exact proposed Rule 11 wording not read; status "not adopted as of Dec 2026" from search snippets of Council documents only (verification/p-efsa-eu-law).`

26. **File:** areas/09-behaviour-safety-regulation.md (Unverified)
    - Old: `- MDCG 2019-11 Rev.1 (17 June 2025) content: only the data-action test and the individual-patient-benefit test were confirmed (v6, secondaries); the diet / illness-prevention example was NOT FOUND. PDF not opened.`
    - New: `- (Resolved in verification/p-efsa-eu-law) MDCG 2019-11 Rev.1 PDF opened: all five decision steps confirmed; the illness-prevention example concerns analysis of physiological parameters (class IIa); there is no diet-for-risk-reduction example.`

27. **File:** behaviour/01-disengagement-attrition.md (Unverified, DFA bullet)
    - Old: `The proposal text was not read;`
    - New: `Search snippets give the number COM(2026) 1100 (procedure 2026/0356(COD)); it still needs Parliament and Council agreement. The proposal text was not read (EUR-Lex behind a bot check; verification/p-efsa-eu-law);`

28. **File:** README.md (§7 GDPR row)
    - Old: `was not found promulgated, v6`
    - New: `was not found promulgated; still pending in the Chamber of Deputies (PL-x 356/2025) per Dec 2026 searches, v6 and p-efsa-eu-law`

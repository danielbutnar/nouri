# Medications and supplements: food-drug interactions, medicine identity by region, and supplement evidence

Scope: clinically important food-drug and supplement-drug interactions (mechanism and a practical rule for each), how Nouri should identify medicines (INN + WHO ATC, with regional brand names for Romania/EU and the US), and which supplements have good evidence, for whom, at what dose, and with which upper limits and quality risks.

How this was built. Evidence was retrieved in this session (December 2026) from PubMed and from official pages found by web search. Every number has a reference in square brackets, e.g. [12]. The reference list is at the end.

Access note. The EFSA website, the ANMDMR website (anm.ro) and some EMA pages could not be opened directly from this machine (network block). So:
- EFSA upper limits come from EFSA opinions indexed in PubMed, which we read, plus search summaries of the EFSA UL summary table. Search-summary-only facts are marked "(search summary)".
- Romanian product documents were opened in verification/p-medicines.md (2026-12-16): Trombostop RCP/prospect (rev. Feb 2023), Sintrom 4 mg RCP/prospect (rev. Nov 2025), Euthyrox RCP/prospect (rev. Mar 2023), Verospiron RCP (rev. Oct 2018). Note: the date in an anm.ro file name is the authorisation date, not the text revision date; read RCP section 10.
- Several SmPC statements (UK EMC, EMA) come from search summaries, not from reading the full SmPC. They are marked.

Grades:
- **A**: guideline, regulator label (SmPC/FDA label) or consistent meta-analyses of RCTs.
- **B**: some RCTs, controlled pharmacokinetic (PK) studies, or consistent strong cohorts.
- **C**: observational, case reports, mechanistic, or expert opinion.

Note on PK studies. Many food-drug interactions are proven by small, well-controlled crossover studies in healthy volunteers. They show a real change in drug levels. They do not always show clinical harm. We grade a well-replicated PK effect plus a regulator label as A; a single PK study alone as B.

Golden rule for Nouri: Nouri never tells a user to stop, start or change the dose of a medicine. It tells them how food, drink and supplements interact with what they take, and when to talk to their doctor or pharmacist.

---

## Summary

1. **A short list of interactions matters a lot; most "food-drug interactions" do not.** The high-value list for Nouri is: vitamin K antagonists (acenocoumarol, warfarin), grapefruit/pomelo/Seville orange with some CYP3A4 drugs, tyramine with MAOIs and linezolid, potassium (salt substitutes, supplements) with spironolactone/ACE inhibitors/ARBs, timing rules for levothyroxine, bisphosphonates, tetracyclines/fluoroquinolones and oral semaglutide, sodium/fluid with lithium, liquorice, St John's wort, and nutrient depletion by metformin (B12) and PPIs (B12, magnesium) [1, 5, 11-13, 14-16, 17-20, 21-28, 30-37, 41-45, 51].
2. **Vitamin K and acenocoumarol/warfarin: consistency beats avoidance.** The evidence that dietary vitamin K changes INR is mixed; an effect appears mainly at high intakes (>150 µg/day) [1]. Small amounts of vitamin K2 supplement (10-45 µg/day MK-7) clinically lowered INR in people on acenocoumarol [2]. So the rule is: keep leafy greens steady week to week, and never start a vitamin K (or K2) supplement without the anticoagulation clinic [1, 2, 7]. Acenocoumarol is sold in Romania as Trombostop (search summary) [8].
3. **Grapefruit is the classic CYP3A4 inhibitor.** Large amounts (200 mL double-strength juice three times a day) raised simvastatin exposure about 16-fold [12]; one ordinary 200 mL glass a day still raised it 3.6-fold [83]. The effect was still ~2-fold 24 h after high-dose juice and faded over 3-7 days [82] (healthy volunteers, n=10 per study). More than 85 drugs can interact; 43 can cause serious harm (predicted, not all documented; numbers from a search summary of [11], full text not retrievable). Pomelo and Seville (bitter) orange act similarly; sweet orange does not inhibit CYP3A4 but cuts absorption of some drugs [13].
4. **Potassium salt substitutes help most people but are dangerous for some.** In 20,995 high-risk adults, a 25% KCl salt substitute cut stroke (RR 0.86), major CV events (RR 0.87) and death (RR 0.88) without more hyperkalaemia [17]. But every trial excluded people at risk of high potassium (CKD, potassium-sparing diuretics, K supplements) [17, 19]. Spironolactone labels warn against potassium supplements, potassium-rich diets and K salt substitutes (search summary) [20].
5. **Timing rules are where an app can help most.** Levothyroxine: empty stomach, at least 30 min before breakfast (EU label: "at least half an hour before breakfast"; US label: 30-60 min), and at least 4 h apart from calcium, iron and antacids (UK SmPC: 4-5 h); keep fibre, soy and coffee apart too [21-23]. Alendronate: plain water only, 30 min before any food or drink; coffee or orange juice cut absorption about 60% [26, 27]. Ciprofloxacin with milk or yoghurt: absorption down 30-36% [24]. Oral semaglutide: empty stomach after ≥8 h fast, ≤120 mL water, then wait ≥30 min (EU/UK SmPC, search extract) [51].
6. **Metformin and PPIs deplete nutrients over years.** Metformin doubles to triples the odds of B12 deficiency (OR 2.45-2.95) [30, 31]. ≥2 years of PPI use: OR 1.65 for B12 deficiency [34]. PPIs raise hypomagnesaemia risk (RR ~1.43) [35]. Regulators (EU 2023-2024, UK MHRA June 2022) now list low B12 as a "common" side effect, advise B12 testing when deficiency is suspected (anaemia, neuropathy), and say periodic monitoring should be considered (EU SmPC: "could be necessary") in people with risk factors; no regulator sets an interval [32, 81]. EU metformin SmPC 4.5 also says "Consumption of alcohol and medicinal products containing alcohol should be avoided" (lactic acidosis risk, especially with fasting) (Xigduo SmPC, opened in verification/p-medicines).
7. **Supplements with strong evidence are few and targeted.** Folic acid 400 µg/day (US: 400-800 µg) for anyone who could become pregnant (grade A) [61]. B12 for vegans (grade A/B) [62, 63]. Iron only when deficient; in iron-depleted young women, alternate-day dosing was absorbed better than consecutive-day dosing, and splitting into two daily doses gave no gain [60]. Iodine in pregnancy (150 µg supplement in US/ATA; WHO total intake 250 µg) [64]. Vitamin D: Endocrine Society suggests empiric supplements only for ages 1-18, >75 years, pregnancy and high-risk prediabetes, and against routine 25(OH)D testing [53]. Creatine is safe and effective for strength/power [68].
8. **Fish-oil supplements are not a general heart pill.** 1 g/day did not reduce major CV events in VITAL (HR 0.92, 0.80-1.06) [67]. A prescription 4 g/day EPA product reduced events in high-triglyceride statin users (HR 0.75) [66], but a 4 g/day EPA+DHA product did not (STRENGTH, HR 0.99) [84]. Marine omega-3 supplements raise atrial fibrillation risk (HR 1.25 overall; 1.12 at ≤1 g/day; 1.49 at >1 g/day) [65].
9. **Upper limits matter because supplements stack.** EFSA adult ULs: vitamin D 100 µg/day [54], vitamin B6 12 mg/day [55], selenium 255 µg/day [56], supplemental magnesium 250 mg/day (search summary) [58]. Iron has a "safe level" of 40 mg/day, not a UL [57]. Nouri must add up all supplements plus fortified foods.
10. **Supplement quality is a real risk, especially "sexual", "weight loss" and "muscle" products.** The FDA found 776 adulterated supplements in 2007-2016; sildenafil, sibutramine and steroids were the common hidden drugs [72]. EU food supplements are notified, not approved like medicines [73, 74].
11. **Represent every medicine by active ingredient (INN) + WHO ATC code,** then map local brand names. Sources: ANMDMR Nomenclator (Romania), EMA product data (EU, SPOR/PMS), RxNorm and openFDA (US) [75-79].

---

## Recommendations

### A. Food-drug interactions (high priority)

| # | Recommendation (plain rule) | Value / threshold | Who it applies to | Grade + reason | Sources |
|---|---|---|---|---|---|
| A1 | Keep vitamin K intake **steady**: no sudden big increases or decreases, and no very large amounts (label wording: "sudden changes in diet can potentially affect control"; Trombostop leaflet: avoid large amounts of vitamin K foods). Do not cut out greens. Flag big changes (new diet, fasting periods, juicing, "detox"). | INR effect seen mainly when intake changes are large or intake >150 µg/day; median intakes in studies 76-217 µg/day | People on acenocoumarol (Sintrom, Trombostop), warfarin, phenprocoumon | C. Systematic review (2 dietary trials + 9 observational studies) finds conflicting evidence; "keep intake stable" is the authors' inference, not a tested intervention. Mechanism is clear; SmPC (search summary) warns about large amounts of vitamin K foods. | [1, 7] |
| A2 | Do not take vitamin K1 or K2 (MK-7) supplements, or multivitamins with vitamin K, unless the anticoagulation clinic agrees. | 10 µg/day MK-7 lowered INR to a clinically relevant degree in ≥40%, 20 µg/day in ≥60%; 45 µg/day lowered mean INR ~40% | People on acenocoumarol (tested in 18 healthy volunteers given acenocoumarol; 15 reached target INR) | B. Small controlled dose-response study. | [2] |
| A3 | Low-dose vitamin K for unstable INR is a **clinic decision**, not app advice. | 100 µg/day K1: time in range +3.6% (CI -0.8 to 8.0, not significant), but "maximal stability" more likely (RR 1.8, CI 1.1-2.7) | RCT: 200 unselected phenprocoumon users at a Dutch clinic (not selected for unstable INR); meta-analysis: 4 studies, 678 people | B. One RCT + meta-analysis (pooled ES 0.31, CI 0.03-0.59); authors judge evidence insufficient for routine use, possible benefit in persistently unstable INR. | [3, 4] |
| A4 | On VKAs, advise avoiding cranberry juice and cranberry supplements (label wording), and warn about ginkgo, green tea (large amounts), ginger, chamomile, St John's wort, and alcohol/blackcurrant juice. Ask before any new herb. | 78 foods/herbs/supplements reported; 45 potentiate, 23 inhibit warfarin | VKA users | C for most items (case reports); SmPC (Spain, Sintrom 4.5) says avoid currant juice ("zumo de grosella") and alcohol; UK Sinthrome SmPC lists glucosamine and says limit alcohol; UK warfarin SmPC and UK Sinthrome leaflet say avoid cranberry products (search excerpts). Romanian Trombostop RCP 4.5 (opened, rev. Feb 2023): cranberry juice "este interzis", same precaution for cranberry capsules/concentrate, and patients "nu trebuie să consume alcool etilic"; Romanian Sintrom RCP 4.5 (rev. Nov 2025): same alcohol sentence. Vitamin E is named in both Romanian RCPs (Sintrom: may potentiate; Trombostop: may diminish the effect); glucosamine in both (4.4). | [5, 7] |
| A5 | Direct oral anticoagulants (apixaban, rivaroxaban, dabigatran, edoxaban) do not work through vitamin K; no vitamin K diet rule is needed. **Rivaroxaban 15 mg and 20 mg must be taken with food.** | Rivaroxaban 15/20 mg: with food; 10 mg: with or without food | DOAC users | A for rivaroxaban food rule (EU Xarelto SmPC 4.2, EMA product information Aug 2026, opened: "The tablets are to be taken with food"; crushed 15/20 mg tablets "should be immediately followed by food"; 2.5 and 10 mg with or without food). C for "no vitamin K rule" (mechanism; review). | [6, 10] |
| A6 | Avoid grapefruit, pomelo and Seville (bitter) orange, including juice and marmalade, with interacting drugs. Effect lasts >24 h, so "spacing" does not work. | High-dose juice: simvastatin AUC ×16 (range 9-38), Cmax ×9 [12]; one 200 mL glass/day: AUC ×3.6 (range 1.8-6.0) [83]; 24 h after high-dose juice still ×2.1, gone by 3-7 days [82] | People on simvastatin, lovastatin, some calcium-channel blockers (e.g. felodipine), ciclosporin, some others on the CYP3A4 list. PK data: healthy volunteers, n=10 per study. | A. Replicated controlled PK studies + review of >85 interacting drugs (43 serious; search summary). No regulator label opened in this session. | [11, 12, 13, 82, 83] |
| A7 | Sweet orange and apple juice are not CYP3A4 inhibitors but can lower absorption of some drugs (e.g. fexofenadine, atenolol, aliskiren, fluoroquinolones, alendronate). Take these drugs with water. | Not quantified here | Users of those drugs | B. RCT-based review. | [13] |
| A8 | MAO inhibitors: avoid very aged, fermented or spoiled high-tyramine foods (aged cheese, cured/fermented meat, tap beer, soy sauce in large amounts, spoiled leftovers). Modern foods are lower in tyramine than older tables suggest. | As little as 8-10 mg tyramine can raise BP dangerously on a classic MAOI | Phenelzine, tranylcypromine, isocarboxazid, high-dose selegiline | B. Pharmacology reviews; tables are imprecise. | [14, 15] |
| A9 | Linezolid (antibiotic) is a weak MAO inhibitor. During a course, avoid large amounts of high-tyramine foods. | Tyramine pressor sensitivity ×1.8 (similar to moclobemide ×2.1) | People on linezolid (study: 12 healthy men, single linezolid dose, intravenous tyramine) | B. Crossover RCT (n=12). | [16] |
| A10 | Potassium salt substitutes (e.g. 75% NaCl/25% KCl) are a good swap for most adults with high BP. | SSaSS: stroke RR 0.86, CV events RR 0.87, death RR 0.88 (rural China, mean age 65, 73% prior stroke) [17]; same pattern in the prespecified stroke subgroup [18]. Cochrane: SBP -4.76 mmHg, blood K +0.12 mmol/L (moderate certainty) [19] | Adults with high BP or prior stroke **without** CKD and not on K-sparing drugs or K supplements | A for BP lowering (Cochrane, moderate certainty, 20 RCTs); B for hard outcomes (one large cluster RCT in one setting, generalisability to Europe uncertain). | [17, 18, 19] |
| A11 | Do **not** suggest potassium salt substitutes or potassium supplements, and do not push very high-potassium diets, without a doctor's OK. | Spironolactone SmPC: K supplements, K-rich diet or K salt substitutes may cause severe hyperkalaemia; in heart failure, stop/interrupt if K >5 mmol/L. Eplerenone SmPC: do not start if K >5.0 mmol/L; K supplements not recommended; NZ datasheet and NHS SPS: avoid K salt substitutes | Spironolactone, eplerenone, amiloride, triamterene; ACE inhibitors/ARBs **with** CKD; anyone with known high potassium | A. Spironolactone SmPC (Romanian Verospiron RCP 4.4, rev. Oct 2018, opened: K supplements, K-rich diet or K salt substitutes "poate duce la hiperkaliemie severă"; stop if K >5 mEq/L in severe heart failure) and eplerenone SmPC (EMC, search extract, v4) + trial exclusions. Eplerenone + salt substitutes: B (NZ datasheet, NHS SPS). | [19, 20] |
| A12 | Levothyroxine: take with water on an empty stomach, at least 30 min before breakfast (EU label: "at least half an hour"; US: 30-60 min) (or at bedtime, ≥2-3 h after food). Keep calcium, iron, magnesium and antacids at least 4 h apart (UK SmPC: 4-5 h; the Romanian Euthyrox RCP 4.5 says levothyroxine "cel puţin 2 ore" before aluminium, iron and calcium products and 4-5 h before cholestyramine/colestipol; Nouri keeps the stricter 4 h); keep high-fibre/soy foods and coffee well apart (soy is in the Romanian Euthyrox RCP 4.5 as reducing absorption; no label wording on coffee found). | Coffee with T4 cut absorption (AUC) by 36% in 6 patients and 27% in 9 volunteers; 3-4 h spacing advised by review [23] | People on levothyroxine | B for timing (systematic review says evidence for each food interaction is "limited"; levothyroxine SmPC/ATA guideline not opened in this session); C for coffee (case series + small PK test). | [21, 22, 23] |
| A13 | Tetracyclines and fluoroquinolones: do not take with milk, yoghurt, calcium, iron, zinc or magnesium (incl. fortified juices). | Ciprofloxacin + milk/yoghurt: AUC -30 to -36%, Cmax -36 to -47%; gemifloxacin + calcium carbonate at the same time: AUC -21% (no effect when 2 h apart) | People on ciprofloxacin, levofloxacin, doxycycline, tetracycline etc. | B. Controlled PK studies (tetracycline/dairy SmPC wording not opened - see Unverified). | [24, 25] |
| A14 | Bisphosphonates: plain water only, on waking, stay upright. Alendronate and risedronate: wait ≥30 min before any food, drink, coffee, juice, mineral water or other medicine (alendronate: stay upright until after the first food). Alendronate (EU Fosavance SmPC 4.2): "water only (not mineral water)", a full glass (≥200 ml), not at bedtime. Ibandronate 150 mg tablet (EU Bonviva SmPC 4.2/4.5): overnight fast ≥6 h with no other oral medicines or supplements in those 6 h, 180-240 ml plain low-calcium water, then wait 60 min and stay upright 60 min. Delayed-release risedronate (US) is taken after breakfast; match by product form. | Bioavailability ~0.6-0.8% fasting; food within 30-60 min cuts it ~40%; with breakfast >85%; coffee or orange juice ~60% | People on oral bisphosphonates | A. PK RCTs + SmPC (search summary). | [26, 27] |
| A15 | Lithium: keep salt and fluid intake **constant**. Do not start low-salt diets, fasting, very high sweating sports or diuretic "detox" teas without the psychiatrist. Seek help fast with vomiting, diarrhoea or fever. | SmPC: low-sodium diets and dehydration are contraindications/warnings; recheck lithium after a significant change in sodium or fluid intake | People on lithium | A. Priadel SmPC (EMC; contraindication: "dehydrated patients or those on low sodium diets"; recheck after "significant change in sodium or fluid intake"; hot weather and gastroenteritis named in NZ/IE labels), search extracts v4 + case reports. | [28, 29] |
| A16 | Metformin: B12 check if symptoms (tingling, numbness, anaemia, fatigue) or risk factors (long use, high dose, vegan/vegetarian, older age, PPI use). | Deficiency OR 2.45 (18 cohorts + 11 RCTs) [30] and OR 2.95 (17 mostly cross-sectional studies) [31]; serum B12 about -57 to -66 pmol/L [30, 31] | People with type 2 diabetes on metformin | A. Consistent meta-analyses + EU SmPC update, MHRA and ADA advice (regulator/ADA wording via search summary only). | [30, 31, 32, 33, 81] |
| A17 | Long-term PPI (or H2-blocker): consider B12 and magnesium status; vegans and older adults most at risk. | ≥2 y PPI: B12 deficiency OR 1.65; >1.5 pills/day OR 1.95; hypomagnesaemia RR 1.43 [35]; adjusted OR 1.71, higher with high dose [37]; another meta-analysis found the link unclear because of heterogeneity [36] | People on omeprazole, pantoprazole, esomeprazole etc. for ≥1-2 years | B. Large case-control + observational meta-analyses (no RCTs; one meta-analysis inconclusive). | [34, 35, 36, 37] |
| A18 | Metronidazole and alcohol: Nouri should repeat the label advice (avoid alcohol during and for a short time after), but not exaggerate. | Controlled data do not show a reliable disulfiram-like reaction | People on metronidazole/tinidazole | C. Label warning vs reviews and a case-control study showing weak evidence. Conflict listed below. | [38, 39, 40] |
| A19 | Liquorice (real liquorice sweets, liquorice tea, some herbal teas and supplements): limit it, especially with high BP, heart failure, low potassium, or diuretics/corticosteroids. | EU SCF: ≤100 mg glycyrrhizic acid/day protects most people; but 100 mg/day raised home SBP by 3.1 mmHg in 2 weeks in young adults | Everyone; strict for hypertension, heart/kidney disease, diuretics, pregnancy | A for EU limit (SCF via EU directive); B for new RCT showing harm at 100 mg. | [41, 42, 43] |
| A20 | St John's wort: do not combine with prescription medicines without a pharmacist check. It can make oral contraceptives, anticoagulants, statins, immunosuppressants and HIV drugs fail. | Interaction strength tracks hyperforin dose; <1 mg hyperforin/day less likely to cause major CYP3A4/P-gp interactions | Anyone on prescription drugs, esp. contraception, warfarin, ciclosporin, tacrolimus, digoxin | B. Consistent PK studies and transplant-rejection case reports summarised in reviews; no regulator label opened in this session. Dose threshold is C (review of extract hyperforin content). | [44, 45] |
| A21 | Caffeine with fluvoxamine (and other strong CYP1A2 inhibitors): reduce coffee, energy drinks and caffeine pills. | Fluvoxamine cut caffeine clearance from 107 to 21 mL/min; half-life rose from 5 to 31 h | People on fluvoxamine; possibly ciprofloxacin (see Unverified) | B. Crossover RCT + review (CYP1A2 metabolises ~95% of caffeine). | [46, 47] |
| A22 | GLP-1 medicines (semaglutide, liraglutide, tirzepatide): support small, protein-first meals, enough fluid and fibre, resistance training, and screen for disordered eating and nutrient gaps. | Weight loss 5-18% in trials; risks: GI effects, nutrient gaps, muscle and bone loss | People on GLP-1 RAs for obesity or diabetes | C for the nutrition rules (expert advisory, no formal grading); the 5-18% weight-loss figure comes from RCTs summarised in it. | [48] |
| A23 | Tirzepatide + oral contraceptive: tell the user that UK and Australian regulators advise a non-oral or added barrier method for 4 weeks after starting and after each dose increase, and to ask their doctor. Women who could become pregnant should use contraception; stop tirzepatide at least 1 month before a planned pregnancy. | UK/AU: 4 weeks after start and each escalation. EU SmPC 4.5: single 5 mg dose cut ethinyl estradiol Cmax 59%, AUC 20%; "not considered clinically relevant. No dose adjustment of oral contraceptives is required." | Women on tirzepatide and the pill | C for the 4-week advice in the EU (UK MHRA June 2025, TGA, Lilly; not in the EU SmPC, EMA product information Aug 2026, opened in verification/p-medicines). B for "use contraception; stop ≥1 month before planned pregnancy" (EU SmPC 4.6). | [49, 50] |
| A24 | Oral semaglutide (Rybelsus; also Wegovy tablets): on an empty stomach after a fast of at least 8 hours (in practice on waking), swallowed whole with a sip of water, up to half a glass (120 mL); wait ≥30 min before food, drink or other tablets. Strengths changed in the EU: new 1.5/4/9 mg tablets replace 3/7/14 mg. | ≤120 mL water; ≥30 min; ≥8 h fast | People on oral semaglutide | A. EU SmPC 4.2 (Rybelsus EMA product information, PDF 20 Apr 2026, EN and RO opened in verification/p-medicines; identical 4.2 in the EU Wegovy tablet SmPC, Oct 2026). EU Rybelsus strengths 1.5, 4, 9, 25 and 50 mg, all for type 2 diabetes; Wegovy tablets 1.5, 4, 9 and 25 mg are EU-authorised for weight management. | [51] |
| A25 | Methotrexate (weekly, low dose): folic acid as prescribed by the doctor is helpful; do not change it yourself, and never take methotrexate daily. | Folate cut GI side effects (RR 0.74), liver enzyme rises (RR 0.23) and drop-outs (RR 0.39) | People with RA on MTX ≤25 mg/week | A. Cochrane-type review of RCTs. | [52] |
| A26 | Levodopa: a very high-protein meal and iron supplements taken at the same time can reduce effect. Consider protein redistribution only with the neurologist. | Not quantified here | People with Parkinson's on levodopa | C. Systematic review (81 studies) whose authors rate the evidence level as low (poor design, old data). | [80] |
| A27 | SGLT2 inhibitors (dapagliflozin, empagliflozin and other gliflozins, ATC A10BK*): do not suggest ketogenic/very low-carb plans; warn before fasting days, very low-calorie diets, heavy alcohol or dehydration (heat, vomiting). | EU SmPC 4.4: higher DKA risk with "conditions that lead to restricted food intake or severe dehydration" and alcohol abuse; US Jardiance label 5.1 names "ketogenic diet" and "reduced caloric intake" | People on SGLT2 inhibitors | A for fasting/dehydration/alcohol warning (EU SmPC 4.4 of Forxiga, Jardiance and Xigduo, opened in verification/p-medicines; the EU text does not name ketogenic or low-carbohydrate diets); B for ketogenic block (US label + ADA). | v4; 05 [R44] |

### B. Supplements: who benefits, dose, and limits

| # | Supplement | Recommendation | Dose / limit | Who | Grade + reason | Sources |
|---|---|---|---|---|---|---|
| B1 | Folic acid | Take daily before conception and in early pregnancy. | 400 µg/day (US USPSTF: 400-800 µg/day). Higher doses only on medical advice. | Anyone who could become pregnant | A. USPSTF A recommendation, high certainty. (EU 400 µg in area 04.) | [61] |
| B2 | Vitamin B12 | Vegans must supplement or use fortified foods. | Dose not set here (see Unverified); status improves in all biomarkers with supplements | Vegans; many vegetarians; long-term metformin or PPI users; older adults with low status | A/B. Meta-analysis shows lower B12 and higher homocysteine in vegans; supplements fix it. | [62, 63, 30, 34] |
| B3 | Iron | Only when iron deficiency is shown or advised by a doctor. A single morning dose on alternate days was absorbed better than the same dose on consecutive days; splitting into two daily doses did not raise absorption and raised hepcidin. | 60 mg alternate days: cumulative fractional absorption 21.8% vs 16.3% consecutive days; EFSA safe level 40 mg/day total iron for adults (not a UL; not for medical treatment) | Trial: iron-depleted, non-anaemic women aged 18-40 (ferritin ≤25 µg/L), Switzerland; authors say it needs confirming in anaemic patients | B. Two small open-label isotope RCTs (absorption, not haemoglobin outcomes). Safe level: EFSA opinion. | [60, 57] |
| B4 | Iodine | In pregnancy and breastfeeding, ensure adequate iodine; supplement where advised. | ATA: 150 µg/day supplement; WHO: total intake 250 µg/day | Pregnant and breastfeeding women; vegans (low iodine intake/status) | A (WHO/ATA statements); Europe/US differ. | [64, 63] |
| B5 | Vitamin D | Do not recommend high-dose vitamin D for disease prevention in healthy adults <75. Supplement is suggested for ages 1-18, >75, pregnancy, high-risk prediabetes. Daily dosing preferred over large intermittent doses (>50 y). No routine 25(OH)D test. | EFSA UL 100 µg (4000 IU)/day adults; 50 µg children 1-10 | Population groups listed (Endocrine Society: people without an established indication for vitamin D treatment or testing) | B for the supplementation advice: GRADE guideline, but all are conditional "suggests" recommendations and optimal doses are stated to be unclear. A for the EFSA UL (regulatory risk assessment). European national advice may differ (see area 07). | [53, 54] |
| B6 | Omega-3 (fish oil) | Prefer fish in the diet. Do not promote fish-oil capsules for heart protection in healthy people. Prescription EPA 4 g/day is a doctor's decision. Warn about AF, most at >1 g/day. | EFSA: up to 5 g/day EPA+DHA raises no safety concern (search summary); AF HR 1.25 overall, 1.12 at ≤1 g/day, 1.49 at >1 g/day | VITAL: US adults ≥50 (men)/≥55 (women), primary prevention. REDUCE-IT: statin users with CVD or diabetes + risk factors and TG 135-499 mg/dL. STRENGTH: similar high-risk statin users. Caution with AF history, anticoagulants | A. Large RCTs (VITAL null; STRENGTH null for 4 g EPA+DHA; REDUCE-IT positive for prescription EPA only); AF meta-analysis of 7 RCTs. | [65, 66, 67, 84, 59] |
| B7 | Creatine monohydrate | Safe and effective for strength and high-intensity training. | Long-term use up to 30 g/day for 5 years reported safe in healthy people; habitual ~3 g/day | Healthy adults doing resistance or power training | B. Society position stand (narrative review of many RCTs, not a GRADE guideline). Competing interests of authors not checked in this session (see Unverified). Kidney disease: see red flags. | [68] |
| B8 | Protein powder | Optional convenience to hit protein targets; not needed if food covers it. | ISSN: 1.4-2.0 g/kg/day for most exercising people; 20-40 g per serving | Exercising adults, older adults with low intake, GLP-1 users | B. Society position stand (not GRADE). | [69, 48] |
| B9 | Magnesium | Small BP-lowering effect; keep supplemental magnesium within the EU limit. | Median 368 mg/day lowered SBP 2.0, DBP 1.8 mmHg; EFSA UL supplemental 250 mg/day (search summary) | Adults, esp. low intake, PPI users | B. Meta-analysis of 34 RCTs; UL from EFSA table. Note conflict: trial dose > EU UL. | [70, 58, 35] |
| B10 | Probiotics | Do not recommend for IBS, Crohn's, UC or C. difficile treatment outside trials. Certain multi-strain products may help prevent C. difficile on antibiotics (conditional, low quality). | Strain-specific | Adults and children | A (guideline) that evidence is weak; AGA 2020. | [71] |
| B11 | Vitamin B6 | Keep total supplemental B6 low; neuropathy risk. | EFSA UL 12 mg/day adults | Everyone using B-complex, "energy", magnesium+B6 products | A. EFSA opinion. | [55] |
| B12 | Selenium | Avoid high-dose selenium; Brazil nuts count. | EFSA UL 255 µg/day | Everyone | A. EFSA opinion (based on SELECT). | [56] |

---

## What changes the advice (modifiers)

- **Specific medicines (the biggest modifier).** Each drug in table A changes food rules. Nouri needs the active ingredient, not just "blood thinner" or "thyroid pill" [1-52].
- **Kidney function (CKD).** Turns potassium salt substitutes and potassium supplements from "good" to "dangerous" [17, 19, 20]. Also affects creatine and protein advice (see area on medical conditions).
- **Age.** Older adults: more medicines, more PPI and metformin use, lower B12 absorption, and the Endocrine Society suggests vitamin D supplements above 75 [34, 53]. Liquorice harm is greater in older adults and women [42].
- **Sex and life stage.** Pregnancy possible: folic acid [61]; pregnancy/breastfeeding: iodine [64], vitamin D suggested [53], avoid liquorice excess [42, 43]. Women on tirzepatide and the pill: contraception rule [49, 50]. Women of reproductive age are the main group for iron deficiency [60].
- **Diet pattern.** Vegans: B12, iodine, calcium, vitamin D lower [62, 63]. Juicing, smoothies, fasting periods (including Orthodox fasts with big swings in vegetable intake) change vitamin K intake for VKA users [1]. Low-salt diets matter for lithium [28].
- **Goals.** Strength goals bring creatine and protein powder into scope [68, 69]. Weight-loss goals bring GLP-1 nutrition, and the highest risk of adulterated "fat burner" supplements [48, 72].
- **Region.** EU ULs (EFSA) vs US ULs differ; iodine advice differs (ATA vs WHO) [54-58, 64]. Brand names differ: same INN (e.g. acenocoumarol) is Trombostop 2 mg and Sintrom 4 mg in Romania (both authorised; RCPs opened in verification/p-medicines) and Sintrom in Spain [7, 8].
- **Supplement load.** Multiple products stack the same nutrient (vitamin D, B6, magnesium, iron, selenium). Nouri must sum all sources against the UL [54-58].
- **Sport.** Athletes in tested sport face doping risk from contaminated supplements (see Unverified: EU data) and from hidden steroids in "muscle" products [72].

---

## Conflicts and open debates

1. **Does dietary vitamin K really destabilise INR?** One side: a systematic review found conflicting evidence and suggests a minimum vitamin K intake may even stabilise INR [1]; low-dose vitamin K supplements gave small, uncertain gains [3, 4]. Other side: labels still warn about large amounts of vitamin K foods [7], and small K2 doses clearly lower INR [2]. Practical answer: consistency, not avoidance.
2. **Grapefruit: how many drugs?** Bailey et al. list >85 drugs, 43 serious [11]; a published letter argues this counts predicted, not documented, interactions (search summary) [11]. For simvastatin the effect is large and documented [12].
3. **Salt substitutes: safe for whom?** Trials show benefit and no excess hyperkalaemia [17, 18, 19]. But all excluded people at risk, and SSaSS did not measure serum potassium routinely (search summary) [19]. Advice must split by kidney status and medicines.
4. **Metronidazole and alcohol.** Labels warn of a disulfiram-like reaction. Reviews and a matched case-control study find little evidence that it occurs [38, 39, 40]. Nouri should follow the label (low cost of abstaining for a few days) and not scare users.
5. **Omega-3: benefit vs atrial fibrillation.** VITAL (1 g/day) null for CV events [67]; REDUCE-IT (4 g/day EPA) positive but with more AF hospitalisations (3.1% vs 2.1%) [66]; STRENGTH (4 g/day EPA+DHA, corn-oil comparator, 13,078 high-risk statin users) stopped early for futility, HR 0.99 [84]; meta-analysis: AF risk rises with dose [65]. The different comparators (mineral oil vs corn oil) are part of the debate about REDUCE-IT (controversy itself not retrieved; see Unverified).
6. **Vitamin D: Europe vs US vs Endocrine Society.** EFSA sets intake values and a UL of 100 µg [54]. The Endocrine Society advises against doses above the DRI for disease prevention in healthy adults <75 and against routine testing [53]. Many apps and clinicians still test and supplement widely.
7. **Magnesium dose vs EU UL.** BP benefit was seen at median 368 mg/day [70], above the EU supplemental UL of 250 mg/day (search summary) [58]. Nouri should not recommend >250 mg/day supplemental magnesium without a clinician.
8. **Liquorice limit.** EU SCF: 100 mg glycyrrhizic acid/day protects most people [43]. A 2024 RCT found BP and hormone effects at exactly 100 mg/day [41]. A lower personal threshold for people with hypertension is sensible.
9. **Iodine in pregnancy.** ATA says 150 µg/day supplement; WHO targets 250 µg/day total intake and supplements only where iodised salt coverage is low [64]. Country practice in Europe varies.
10. **Probiotics.** Marketed for everything; AGA guideline finds evidence too weak for most uses [71]. Sources differ on whether IBS is "trial only" or "no recommendation" (search summary) [71].
11. **Creatine safety evidence** here comes from one society position stand [68]. Its authors' competing interests were not checked in this session (see Unverified). Independent long-term data in kidney disease were not retrieved.

---

## What Nouri must ask the user (inputs)

| Input | Essential / optional | Why |
|---|---|---|
| Current prescription medicines (search by brand **or** active ingredient; store INN + ATC) | **Essential** | Drives all interaction rules (table A). |
| Dose and timing for key drugs (levothyroxine, bisphosphonate, oral semaglutide, rivaroxaban, lithium, MTX weekly day) | Essential for those drugs | Timing rules and meal planning. |
| Over-the-counter medicines (PPIs, antacids, iron, calcium, painkillers) | **Essential** | PPIs (B12, Mg), antacids/minerals (chelation). |
| All supplements, herbal products and teas (incl. St John's wort, liquorice, vitamin K/K2, fish oil, B6, magnesium, iron, selenium, "fat burners") | **Essential** | Supplement-drug interactions and UL stacking. |
| Kidney disease or known high potassium | **Essential** | Gate for salt substitutes, potassium, creatine, protein. |
| Pregnancy, trying to conceive, breastfeeding, or could become pregnant | **Essential** | Folic acid, iodine, vitamin D, liquorice, supplement safety. |
| Diet pattern (vegan, vegetarian, religious fasting periods) | **Essential** | B12, iodine; vitamin K swings for VKA users. |
| Contraception type (only if on tirzepatide) | Essential for that group | Tirzepatide-pill rule. |
| Recent lab results the user chooses to enter (INR, B12, ferritin, potassium, magnesium, TSH, eGFR) | Optional | Personalises advice; Nouri never interprets as diagnosis. |
| Alcohol intake | Optional (essential if on metronidazole, VKAs, MAOIs) | Interaction rules. |
| Coffee/caffeine intake and timing | Optional (essential if on levothyroxine or fluvoxamine) | Timing and dose rules. |
| Competitive tested sport | Optional | Doping risk from supplements. |
| Country of residence and of purchase | **Essential** | Brand-name mapping, EU vs US limits. |
| Symptoms list (tingling/numbness, palpitations, unusual bleeding/bruising, muscle weakness) | Optional, prompted | Red flags. |

---

## What Nouri should track over time, and how often

| What | How often | Why |
|---|---|---|
| Medication list (changes, new courses like antibiotics) | Prompt at onboarding, then monthly check-in and whenever the user logs a new medicine | New interactions appear with each change. |
| Supplement list and total daily amount of each nutrient vs EFSA UL | On every change; summary monthly | Stacking above UL [54-58]. |
| Vitamin K food intake (leafy greens servings/week) for VKA users | Weekly, show trend and flag a >50% swing (see Unverified on threshold) | Consistency rule [1]. |
| Grapefruit/pomelo/Seville orange logging for users on CYP3A4-list drugs | Real time at food logging | Immediate alert [11-13]. |
| High-tyramine foods for MAOI/linezolid users | Real time at food logging | Immediate alert [14-16]. |
| Potassium-rich salt substitute or K-supplement logging for at-risk users | Real time | Immediate alert [19, 20]. |
| Timing of levothyroxine / bisphosphonate / oral semaglutide vs first food, coffee, calcium/iron | Daily (optional reminder) | Absorption [21-27, 51]. |
| Salt and fluid consistency for lithium users; hot weather/sport/sickness days | Daily or on event (illness, heatwave) | Toxicity risk [28]. |
| Liquorice products | At logging; weekly total | Hypertension risk [41, 43]. |
| User-entered labs (B12 for metformin/PPI/vegan; ferritin if on iron) | When entered; remind user to ask their doctor about periodic B12 if on metformin ≥ several years (see Unverified for interval) | [30-34]. |
| Symptoms linked to red flags | On prompt; weekly check-in | Escalation. |

---

## Rules Nouri could implement

Each rule triggers an explanation and, where stated, a "talk to your doctor/pharmacist" message. Nouri does not alter medicines.

1. IF medicine ATC starts with B01AA (vitamin K antagonists, incl. acenocoumarol B01AA07, warfarin B01AA03, phenprocoumon B01AA04, fluindione B01AA12) THEN show "keep greens steady" guidance AND block-recommend any vitamin K or K2 supplement AND flag multivitamins containing vitamin K [1, 2, 7]. (ATC codes verified in the WHO ATC/DDD Index 2026, v4.)
2. IF VKA user AND weekly vitamin K food intake changes sharply (e.g. new juicing/smoothie habit, start or end of a fasting period) THEN suggest telling the anticoagulation clinic before the next INR [1].
3. IF VKA user logs or adds cranberry products, ginkgo, St John's wort, high-dose fish oil, vitamin E or glucosamine THEN warn and advise asking the clinic [5, 7]. For cranberry juice or supplements, advise avoiding them (Romanian Trombostop RCP 4.5: "interzis"; UK warfarin SmPC; verification/p-medicines). IF a VKA user also starts semaglutide THEN say "tell your anticoagulation clinic": EMA PSUSA/00000027/202407 adds this interaction to acenocoumarol SmPC 4.5 (INR may fall because of delayed gastric emptying; CMDh position Feb 2025, implementation 12 June 2025; already in the Romanian Sintrom RCP rev. Nov 2025; Rybelsus SmPC 4.5 adds "frequent monitoring of INR is recommended" for warfarin or other coumarins).
4. IF rivaroxaban 15 mg or 20 mg THEN remind "take with a meal" [10].
5. IF drug is on the grapefruit list (at minimum simvastatin, lovastatin, felodipine, ciclosporin; full list from a licensed interaction database) AND user logs grapefruit, pomelo or Seville orange (juice, fruit, marmalade) THEN alert; do not suggest spacing doses [11-13].
6. IF classic MAOI (phenelzine, tranylcypromine, isocarboxazid) or high-dose selegiline OR linezolid THEN enable tyramine filter on recipes; flag aged cheese, cured/fermented meats, tap beer, large soy sauce amounts, spoiled leftovers [14-16].
7. IF (spironolactone OR eplerenone OR amiloride OR triamterene) OR (ACE inhibitor/ARB AND user reports CKD or high potassium) THEN never suggest potassium salt substitutes or potassium supplements; show caution on very high-potassium diet changes [19, 20].
8. IF hypertension AND no CKD AND none of the drugs in rule 7 AND no potassium supplements THEN Nouri may suggest a potassium-enriched salt substitute as one option, with "check with your doctor if you have kidney problems" [17, 19].
9. IF levothyroxine THEN schedule: tablet on waking with water; first food/coffee ≥30 min later (EU label; US 30-60 min); calcium/iron/magnesium/antacid/soy-rich or high-fibre supplement ≥4 h apart (UK SmPC 4-5 h; Romanian Euthyrox RCP: at least 2 h for aluminium, iron and calcium) [21-23]. IF levothyroxine AND oral semaglutide THEN say "ask your doctor whether your thyroid tests need checking" (Rybelsus SmPC 4.5: thyroxine exposure +33%).
10. IF oral bisphosphonate THEN schedule: plain water only, upright, ≥30 min (alendronate, risedronate immediate-release) or ≥60 min (ibandronate tablet) before any food, drink or medicine; flag coffee, juice, milk, mineral water in that window [26, 27].
11. IF fluoroquinolone or tetracycline course THEN for the course duration flag dairy, calcium-fortified drinks and mineral supplements within 2 h before / 4-6 h after the dose (see Unverified for exact window per drug) [24, 25].
12. IF oral semaglutide (any strength, incl. 1.5/4/9/25/50 mg, Rybelsus or Wegovy tablets) THEN schedule: after ≥8 h fast, ≤120 mL plain water, ≥30 min before breakfast, any drink or other tablets [51].
13. IF tirzepatide AND user reports oral contraceptive THEN, at start and each dose increase, say that UK and Australian regulators advise a non-oral or added barrier method for 4 weeks and to ask their doctor (the EU SmPC requires no pill adjustment; grade C in the EU). IF tirzepatide AND could become pregnant THEN say to use contraception and to stop tirzepatide at least 1 month before a planned pregnancy (EU SmPC 4.6) [49, 50; verification/p-medicines].
14. IF lithium THEN disable "low-salt" and "fasting" plan suggestions; on illness/heatwave/high-sweat sport log, show "keep fluids and salt steady; contact your doctor if vomiting or diarrhoea" [28, 29].
15. IF metformin for ≥ (see Unverified) years OR vegan OR PPI ≥2 years THEN suggest asking the doctor about a B12 check; IF user reports tingling, numbness or anaemia THEN escalate [30-34, 62].
16. IF PPI ≥1 year THEN include magnesium-rich foods; IF user reports cramps, palpitations or tremor THEN escalate [35-37].
17. IF liquorice intake logged THEN estimate glycyrrhizic acid if product data exist; IF hypertension, heart failure, kidney disease, low potassium, diuretic or corticosteroid use, or pregnancy THEN advise avoiding regular liquorice; ELSE advise staying well below 100 mg/day [41-43].
18. IF St John's wort AND any prescription medicine THEN warn and advise pharmacist check; IF hormonal contraception THEN warn of contraceptive failure [44, 45].
19. IF fluvoxamine THEN advise cutting caffeine and avoiding caffeine pills/energy drinks [47].
20. IF metronidazole course THEN advise avoiding alcohol as per label (without alarming language) [38-40].
21. IF weekly methotrexate THEN never schedule MTX daily; remind folic acid only as prescribed [52].
22. IF could become pregnant (sex, age, not using reliable contraception, or planning) THEN suggest folic acid 400 µg/day [61].
23. IF pregnant or breastfeeding THEN check iodine source; suggest discussing an iodine-containing prenatal supplement (US/ATA 150 µg; WHO total 250 µg) [64].
24. IF vegan THEN recommend reliable B12 source (supplement or fortified foods) [62, 63].
25. IF sum(supplemental + fortified) vitamin D >100 µg/day, OR B6 >12 mg/day, OR selenium >255 µg/day, OR supplemental magnesium >250 mg/day, OR total iron >40 mg/day without medical supervision THEN warn "above EU safe upper level" [54-58].
26. IF iron supplement prescribed by doctor THEN offer tip: single morning dose, alternate days absorbs best (ask your doctor before changing) [60]; separate from levothyroxine, tetracyclines, fluoroquinolones [21, 24].
27. IF fish-oil supplement >1 g/day AND (AF history OR anticoagulant) THEN advise discussing with doctor [65, 66].
28. IF supplement category is "sexual enhancement", "weight loss/fat burner" or "muscle building/pro-hormone" THEN show adulteration warning [72].
29. IF creatine AND (CKD OR eGFR entered <60) THEN do not recommend; advise doctor [68] (threshold: see Unverified).
30. IF probiotics for IBS/IBD THEN state evidence is weak; do not recommend specific products [71].
31. IF ATC starts with A10BK THEN block ketogenic/very low-carb plans and show a ketoacidosis warning on fasting days, very low-calorie plans, heavy alcohol logs and dehydration events (heat, vomiting, diarrhoea) (verification/v4-smpc-b-atc.md Item 7; added as A27/Rule 31 because A25 and Rule 20 were already taken).

---

## Red flags and safety limits (say "see a doctor" or refuse to advise)

**Seek urgent care now (emergency number 112 in Romania/EU):**
- On an MAOI or linezolid: sudden severe headache, pounding heart, very high BP, stiff neck after food [14-16].
- On an anticoagulant: black stools, vomiting blood, blood in urine, severe headache, large unexplained bruising, bleeding that will not stop [5, 7].
- On lithium: vomiting, diarrhoea, coarse tremor, confusion, unsteady walking [28, 29].
- Signs of high potassium on K-sparing drugs/CKD: muscle weakness, palpitations, slow or irregular pulse [20].

**See your doctor soon:**
- Tingling, numbness, unexplained anaemia or fatigue on metformin, PPIs or a vegan diet (possible B12 deficiency) [30-34, 62].
- Muscle cramps, palpitations or tremor on long-term PPIs (possible low magnesium) [35].
- High BP readings plus regular liquorice intake [41].
- Unplanned pregnancy while on any medicine.
- Symptoms of hypothyroidism returning after changing breakfast/coffee habits on levothyroxine [21, 22].

**Nouri must refuse or redirect:**
- Requests to stop, start, swap or change the dose of any prescription medicine.
- Requests to use food or supplements to "replace" anticoagulants, thyroid hormone, insulin, lithium, antiepileptics, HIV drugs or immunosuppressants.
- Supplement advice in pregnancy above standard doses, in children, in CKD stage 3+ (see Unverified for stage), in liver disease, or before surgery (fish oil, ginkgo and others affect bleeding) - redirect to clinician.
- Advice on products that are not food supplements in the EU (e.g. imported "medicines" sold online, SARMs, DNP, prohormones).
- Interpreting INR, potassium, lithium levels or TSH as a diagnosis or dose instruction.

---

## Data sources Nouri could use

**Medicine identity (core model).** Store each user medicine as: INN (active ingredient) + WHO ATC code (5th level) + strength + form + route + country + local brand name + authorisation number where available.

| Source | What it gives | Access / licence notes | Sources |
|---|---|---|---|
| WHO ATC/DDD Index (WHO Collaborating Centre, Oslo) | ATC codes for active substances; updated annually | Free online search; updated every January. Use requires reference to the WHO Collaborating Centre; the Centre takes no responsibility for use in electronic health systems. Machine-readable file and commercial embedding terms not verified; ask the Centre (whocc@fhi.no). | [75] |
| ANMDMR Nomenclator of medicines for human use (Romania) | Every medicine authorised in Romania, with dispensing class; SmPC (RCP) and leaflet PDFs (e.g. Trombostop RCP 14886) | ANMDMR is legally responsible for keeping the Nomenclator updated (incl. dispensing class). National SmPC/leaflet PDFs at anm.ro/_/_RCP/ and anm.ro/_/_PRO/. Quarterly Buletin informativ PDFs. Bulk download exists: anm.ro home page links "descarcă nomenclatorul în format xlsx" (http://nomenclator.anm.ro/files/nomenclator.xlsx); search at https://nomenclator.anm.ro/medicamente. Columns, xlsx refresh frequency and reuse terms not yet read (host not reachable in p-medicines check); no API found; site policy: routine web updates at least monthly, RCP/PIL updated right after each authorisation action, earlier versions kept. File-name dates are authorisation dates, not text revision dates. Centrally authorised products (e.g. Rybelsus, Mounjaro, Forxiga, Jardiance, Xarelto): use EMA "_ro" product information. | [79, 8] |
| CNAS / Ministry of Health lists (HG 720/2008 annexes) | Reimbursed medicines listed by INN (DCI) with ATC code | Public legal texts (PDF). | [79] |
| EMA EPARs and product information | Centrally authorised medicines; SmPC section 4.5 (interactions) and 4.2 (food timing) in all EU languages | Public. | [51, 81] |
| EMA SPOR / Product Management Service (ISO IDMP, HL7 FHIR) | EU product master data | PMS Public API released as beta in 2026 (FHIR R5; registered users; token roles PMS-PUBLIC-USER and PMS-SEARCH-VIEW-EXPORT; confidential fields excluded; EMA API Terms and Conditions apply, text not read). ePI: read-only FHIR API (EU ePI Common Standard). EPAR spreadsheets via "Download medicine data". | [78] |
| RxNorm / RxNav APIs (US NLM) | US drug names, ingredients, normalised concepts; RxClass links to ATC | APIs free, no licence except getProprietaryInformation (UMLS licence); limit 20 requests/second/IP (HTTP 403 above it); NLM advises caching 12-24 h; full dataset download needs free UMLS licence; sources with SRL 1-4 restricted. | [76] |
| openFDA drug label API (US) | Structured US labels, including a `drug_interactions` field | Free API key; 240 requests/min and 120,000/day per key (without key: 1,000/day per IP). Licence: CC0 1.0 unless otherwise noted (open.fda.gov/license). | [77] |
| Spanish AEMPS CIMA (example of national EU SmPC database) | Full SmPC/leaflet text, e.g. Sintrom (acenocoumarol) | Public web. | [7] |
| Interaction knowledge | Nouri should **not** build its own complete interaction database. Use a curated short list (table A) and, for production, a licensed clinical interaction database (e.g. Stockley-type or national compendium). | Licensed; cost not assessed here. | [5, 11] |

**Supplement data.**
| Source | Use | Notes | Sources |
|---|---|---|---|
| EFSA UL opinions and UL summary table | Upper limits for stacking checks | Public. | [54-59] |
| EU Directive 2002/46/EC + Regulation 1925/2006 | Legal frame: permitted vitamin/mineral forms; maximum levels per daily portion are still not harmonised at EU level | Public (EUR-Lex). | [73] |
| Romania: Law 56/2021 on food supplements | National notification system (certificate issued by the public-health authority; plant-based products historically via IBA Bucharest) - (search summary) | Public law; current lists of notified products not confirmed. | [74] |
| FDA "Tainted products marketed as dietary supplements" database | Adulteration warnings | Public; US-focused. | [72] |

---

## Unverified

These were not confirmed by a source opened in this session. Nouri must not use them as facts until checked.

- Romanian acenocoumarol labels: Trombostop RCP 14886 (rev. Feb 2023) and Sintrom 4 mg RCP 2606 (rev. Nov 2025) opened in verification/p-medicines (cranberry "interzis", no alcohol, vitamin E and glucosamine named). Still open: whether a Trombostop text newer than Feb 2023 (with the 2025 semaglutide interaction) exists, and which acenocoumarol products are actually marketed (needs the ANMDMR Nomenclator).
- ATC codes: verified for B01AA and 49 other substances in v4 (verification/v4-smpc-b-atc.md, table in Item 9); aliskiren C09XA02 not yet confirmed. Store ATC per product (route/indication can change the code, e.g. metronidazole P01AB01/J01XD01/D06BX01; methotrexate L04AX03/L01BA01) and refresh every January.
- That direct oral anticoagulants need no vitamin K dietary restriction: mechanistically certain, but we did not open a guideline that states it (EHRA 2021 guide not opened) [6, 9].
- The EHRA 2021 NOAC guide's statements on grapefruit and food [9].
- Doxycycline/tetracycline SmPC wording and the exact spacing windows (e.g. 2 h before / 4-6 h after minerals) per drug.
- Ciprofloxacin-caffeine interaction size. (Clozapine-caffeine now sourced in areas/11 [M27]: caffeine 400–1,000 mg/day raised clozapine AUC by 19% and cut oral clearance by 14% in 12 healthy non-smoking men, Hägg 2000, PMID 10606838.)
- Atorvastatin and amlodipine size of grapefruit effect; full grapefruit drug list.
- EFSA UL for zinc (25 mg/day), vitamin A (3000 µg RE/day preformed), folic acid (1 mg/day), calcium (2500 mg/day; confirmed from the EFSA abstract in verification/v5), iodine (600 µg/day), niacin forms, vitamin E. Not retrieved in this session.
- EFSA supplemental magnesium UL 250 mg/day and omega-3 5 g/day statements were confirmed only by search summary [58, 59].
- B12 supplement doses for vegans (e.g. 50-100 µg/day or 2000 µg/week) and the B12 re-test interval for metformin users (verification/v3: no regulator sets an interval; EU SmPC says monitoring "could be necessary" with risk factors).
- Creatine threshold for kidney function (eGFR <60) and CKD stage for supplement refusal.
- A threshold for "sharp change" in vitamin K intake (we suggested >50% week-to-week; no source).
- WHO ATC licence terms for commercial apps (Centre follows WHO CC terms, Feb 2024; attribution required; commercial-copying clause not read; ask whocc@fhi.no). openFDA CC0 is confirmed (open.fda.gov/license).
- ANMDMR Nomenclator xlsx (http://nomenclator.anm.ro/files/nomenclator.xlsx, found in verification/p-medicines): columns, refresh frequency and reuse terms not yet read; no API found. CNAS reimbursed list machine-readable format.
- Which Romanian authority currently issues food-supplement notifications (INSP vs Ministry of Health vs IBA for plant products) under Law 56/2021 [74].
- EU red yeast rice (monacolin) limits and statin-like risks.
- REDUCE-IT placebo controversy (mineral oil).
- Creatine position stand [68]: authors' industry ties (claimed in the original draft; competing-interest statement not read in this session).
- WHO 2025 guideline on lower-sodium salt substitutes: exists (cited as 01 [81]); scope confirmed via extracts in verification/v5 (adults in the general population; no recommendation for pregnancy or children; kidney impairment excluded). PDF not opened.
- Contamination rates of sports supplements sold in the EU (e.g. with anabolic steroids or stimulants).
- Availability in Romania of classic MAOIs (phenelzine, tranylcypromine) versus moclobemide; Romanian brands for St John's wort products.
- Iodine status of Romanian pregnant women. (Iodised salt policy: HG 568/2002 appears in force, 30 mg/kg; verification/v5.)

---

## References

1. Violi F, et al. Interaction between dietary vitamin K intake and anticoagulation by vitamin K antagonists: is it really true? A systematic review. Medicine (Baltimore). 2016. PMID 26962786. DOI 10.1097/MD.0000000000002895
2. Theuwissen E, et al. Effect of low-dose supplements of menaquinone-7 (vitamin K2) on the stability of oral anticoagulant treatment: dose-response relationship in healthy volunteers. J Thromb Haemost. 2013. PMID 23530987. DOI 10.1111/jth.12203
3. Rombouts EK, et al. Daily vitamin K supplementation improves anticoagulant stability. J Thromb Haemost. 2007. PMID 17666020. DOI 10.1111/j.1538-7836.2007.02715.x
4. Kramps M, et al. The use of vitamin K supplementation to achieve INR stability: a systematic review and meta-analysis. J Am Assoc Nurse Pract. 2013. PMID 24170485. DOI 10.1111/1745-7599.12022
5. Tan CSS, Lee SWH. Warfarin and food, herbal or dietary supplement interactions: a systematic review. Br J Clin Pharmacol. 2021. PMID 32478963. DOI 10.1111/bcp.14404
6. Di Minno A, et al. Old and new oral anticoagulants: food, herbal medicines and drug interactions. Blood Rev. 2017. PMID 28196633. DOI 10.1016/j.blre.2017.02.001
7. AEMPS (Spain), CIMA. Sintrom (acenocumarol) - prospecto and ficha técnica. https://cima.aemps.es/cima/dochtml/p/25670/Prospecto.html ; https://cima.aemps.es/cima/dochtml/ft/25670/FT_25670.html (accessed via search summary, 2026).
8. ANMDMR. Rezumatul caracteristicilor produsului - Trombostop 2 mg comprimate (acenocumarol), APP 14886/2023/01. https://anm.ro/_/_RCP/RCP_14886_17.02.23.pdf (opened 2026-12-16 at https://www.anm.ro/_/_RCP/RCP_14886_17.02.23.pdf, text rev. Feb 2023, section 4.5: "Sucul de merișoare este interzis pacienților care primesc Trombostop"; "pacienţii trataţi cu Trombostop şi în special cei cu disfuncţii hepatice nu trebuie să consume alcool etilic"; verification/p-medicines). Also Sintrom 4 mg RCP, APP 2606/2010/01, rev. Nov 2025: https://www.anm.ro/_/_RCP/rcp_2606_16.06.10.pdf.
9. Steffel J, et al. 2021 European Heart Rhythm Association practical guide on the use of non-vitamin K antagonist oral anticoagulants in patients with atrial fibrillation. Europace. 2021;23:1612-1676. DOI 10.1093/europace/euab065 (located by search; content not opened).
10. Bayer. Xarelto (rivaroxaban) 15 mg / 20 mg SmPC. https://www.bayer.com/sites/default/files/xarelto-20mg-smpc-jul-2023.pdf ; https://www.medicines.org.uk/emc/product/2794/smpc (search summary, 2022-2023 versions); superseded by EU product information https://www.ema.europa.eu/en/documents/product-information/xarelto-epar-product-information_en.pdf (PDF Aug 2026, opened in verification/p-medicines).
11. Bailey DG, Dresser G, Arnold JMO. Grapefruit-medication interactions: forbidden fruit or avoidable consequences? CMAJ. 2013;185(4):309-316. PMID 23184849. DOI 10.1503/cmaj.120951 (numbers via search summary of the CMAJ page https://www.cmaj.ca/content/185/4/309).
12. Lilja JJ, Kivistö KT, Neuvonen PJ. Grapefruit juice-simvastatin interaction. Clin Pharmacol Ther. 1998. PMID 9834039. DOI 10.1016/S0009-9236(98)90130-8
13. Chen M, et al. Food-drug interactions precipitated by fruit juices other than grapefruit juice: an update review. J Food Drug Anal. 2018. PMID 29703387. DOI 10.1016/j.jfda.2018.01.009
14. Van den Eynde V, et al. The prescriber's guide to the MAOI diet - thinking through tyramine troubles. Psychopharmacol Bull. 2022. PMID 35721816. DOI 10.64719/pb.4434
15. Edinoff AN, et al. Clinically relevant drug interactions with monoamine oxidase inhibitors. Health Psychol Res. 2022. PMID 36425231. DOI 10.52965/001c.39576
16. Cantarini MV, et al. Effect of oral linezolid on the pressor response to intravenous tyramine. Br J Clin Pharmacol. 2004. PMID 15521893. DOI 10.1111/j.1365-2125.2004.02186.x
17. Neal B, et al. Effect of salt substitution on cardiovascular events and death (SSaSS). N Engl J Med. 2021. PMID 34459569. DOI 10.1056/NEJMoa2105675
18. Ding X, et al. Salt substitution and recurrent stroke and death: a randomized clinical trial. JAMA Cardiol. 2025. PMID 39908026. DOI 10.1001/jamacardio.2024.5417
19. Brand A, et al. Replacing salt with low-sodium salt substitutes (LSSS) for cardiovascular health in adults, children and pregnant women. Cochrane Database Syst Rev. 2022. PMID 35944931. DOI 10.1002/14651858.CD015207 (plus SSaSS exclusion criteria via search summary: ACC trial summary https://acc.org/Latest-in-Cardiology/Clinical-Trials/2021/08/26/01/19/SSaSS).
20. Spironolactone 12.5 mg film-coated tablets, SmPC. EMC (UK). https://www.medicines.org.uk/emc/product/12015/smpc/print (search summary, 2026).
21. Wiesner A, et al. Levothyroxine interactions with food and dietary supplements - a systematic review. Pharmaceuticals (Basel). 2021. PMID 33801406. DOI 10.3390/ph14030206
22. Benvenga S, et al. Altered intestinal absorption of L-thyroxine caused by coffee. Thyroid. 2008. PMID 18341376. DOI 10.1089/thy.2007.0222
23. Mana et al. Challenges in the treatment of hypothyroidism: malabsorption and pseudo-malabsorption of levothyroxine. Medicina (B Aires). 2025. PMID 41109285. (No DOI listed in PubMed record.)
24. Neuvonen PJ, Kivistö KT, Lehto P. Interference of dairy products with the absorption of ciprofloxacin. Clin Pharmacol Ther. 1991. PMID 1934862. DOI 10.1038/clpt.1991.174
25. Pletz MW, et al. Effect of calcium carbonate on bioavailability of orally administered gemifloxacin. Antimicrob Agents Chemother. 2003. PMID 12821462. DOI 10.1128/AAC.47.7.2158-2160.2003
26. Gertz BJ, et al. Studies of the oral bioavailability of alendronate. Clin Pharmacol Ther. 1995. PMID 7554702. DOI 10.1016/0009-9236(95)90245-7
27. Alendronic acid SmPCs, EMC (UK), e.g. https://www.medicines.org.uk/emc/product/12322/smpc ; and SPS "Checking if medicines can be given with food" https://sps.nhs.uk/articles/checking-if-medicines-can-be-given-with-food/ (search summary, 2026).
28. Lithium carbonate SmPCs (Priadel, Liskonum, Li-Liquid), EMC (UK). https://www.medicines.org.uk/emc/product/13162/smpc ; https://medicines.org.uk/emc/product/6680/smpc (search summary, 2026).
29. Dilmen ÖK, et al. Lithium intoxication accompanied by hyponatremia. Turk J Anaesthesiol Reanim. 2016. PMID 27909597. DOI 10.5152/TJAR.2016.74317
30. Niafar M, et al. The role of metformin on vitamin B12 deficiency: a meta-analysis review. Intern Emerg Med. 2015. PMID 25502588. DOI 10.1007/s11739-014-1157-5
31. Kakarlapudi Y, et al. Effect of metformin on vitamin B12 deficiency in patients with type 2 diabetes mellitus: a meta-analysis. Cureus. 2022. PMID 36628003. DOI 10.7759/cureus.32277 ; and Chapman LE, et al. Diabetes Metab. 2016. PMID 27130885. DOI 10.1016/j.diabet.2016.03.008
32. MHRA. Metformin and reduced vitamin B12 levels: new advice for monitoring patients at risk. Drug Safety Update. 2022. https://www.gov.uk/drug-safety-update/metformin-and-reduced-vitamin-b12-levels-new-advice-for-monitoring-patients-at-risk (search summary).
33. American Diabetes Association. 9. Pharmacologic approaches to glycemic treatment: Standards of Care in Diabetes-2025. Diabetes Care. 2025. PMID 39651989 (B12 recommendation via search summary).
34. Lam JR, et al. Proton pump inhibitor and histamine 2 receptor antagonist use and vitamin B12 deficiency. JAMA. 2013. PMID 24327038. DOI 10.1001/jama.2013.280490
35. Cheungpasitporn W, et al. Proton pump inhibitors linked to hypomagnesemia: a systematic review and meta-analysis of observational studies. Ren Fail. 2015. PMID 26108134. DOI 10.3109/0886022X.2015.1057800
36. Liao S, et al. Does the use of proton pump inhibitors increase the risk of hypomagnesemia: an updated systematic review and meta-analysis. Medicine (Baltimore). 2019. PMID 30921222. DOI 10.1097/MD.0000000000015011
37. Srinutta T, et al. Proton pump inhibitors and hypomagnesemia: a meta-analysis of observational studies. Medicine (Baltimore). 2019. PMID 31689852. DOI 10.1097/MD.0000000000017788
38. Williams CS, Woodcock KR. Do ethanol and metronidazole interact to produce a disulfiram-like reaction? Ann Pharmacother. 2000. PMID 10676835. DOI 10.1345/aph.19118
39. Feldman R, et al. Can metronidazole cause a disulfiram-like reaction? A case-control study. WMJ. 2023. PMID 37494646.
40. Orire et al. Revisiting the disulfiram-like reaction between alcohol and oral metronidazole. Sex Transm Dis. 2026. PMID 41366815. DOI 10.1097/OLQ.0000000000002276
41. af Geijerstam P, et al. A low dose of daily licorice intake affects renin, aldosterone, and home blood pressure in a randomized crossover trial. Am J Clin Nutr. 2024. PMID 38246526. DOI 10.1016/j.ajcnut.2024.01.011
42. Nazari S, Rameshrad M, Hosseinzadeh H. Toxicological effects of Glycyrrhiza glabra (licorice): a review. Phytother Res. 2017. PMID 28833680. DOI 10.1002/ptr.5893
43. European Commission. Commission Directive 2004/77/EC (labelling of liquorice-containing confectionery and beverages; cites SCF opinion of 4 April 2003: 100 mg/day glycyrrhizinic acid). https://eur-lex.europa.eu/eli/dir/2004/77/oj/eng ; labelling thresholds now in Regulation (EU) No 1169/2011 Annex III (search summary).
44. Nicolussi S, et al. Clinical relevance of St. John's wort drug interactions revisited. Br J Pharmacol. 2020. PMID 31742659. DOI 10.1111/bph.14936
45. Chrubasik-Hausmann S, Vlachojannis J, McLachlan AJ. Understanding drug interactions with St John's wort: impact of hyperforin content. J Pharm Pharmacol. 2019. PMID 29411879. DOI 10.1111/jphp.12858
46. Nehlig A. Interindividual differences in caffeine metabolism and factors driving caffeine consumption. Pharmacol Rev. 2018. PMID 29514871. DOI 10.1124/pr.117.014407
47. Jeppesen U, et al. A fluvoxamine-caffeine interaction study. Pharmacogenetics. 1996. PMID 8807660. DOI 10.1097/00008571-199606000-00003
48. Mozaffarian D, et al. Nutritional priorities to support GLP-1 therapy for obesity: a joint advisory from ACLM, ASN, OMA and TOS. Obesity (Silver Spring). 2025. PMID 40445127. DOI 10.1002/oby.24336 (also Obes Pillars 2025, PMID 40673264).
49. Skelley JW, et al. The impact of tirzepatide and GLP-1 receptor agonists on oral hormonal contraception. J Am Pharm Assoc. 2024. PMID 37940101. DOI 10.1016/j.japh.2023.10.037
50. Eli Lilly Medical Information. Can Mounjaro (tirzepatide) be used with oral contraceptives? https://medical.lilly.com/us/products/answers/can-mounjaro-tirzepatide-be-used-with-oral-contraceptives-or-hormone-replacement-therapy-200617 ; NHS Grampian CEU statement quoting SmPC/BNF https://www.communitypharmacy.scot.nhs.uk/nhs-grampian/wp-content/uploads/sites/10/CEU-statement-GLP-1-agonists-and-contraception.pdf (search summary).
51. Rybelsus (oral semaglutide) SmPC. EMC (UK) https://www.medicines.org.uk/emc/product/11507/smpc ; EMA product information https://www.ema.europa.eu/documents/product-information/rybelsus-epar-product-information_ro.pdf (opened, PDF Apr 2026; verification/p-medicines); Wegovy EU product information https://www.ema.europa.eu/en/documents/product-information/wegovy-epar-product-information_en.pdf (tablets, Oct 2026).
52. Shea B, et al. Folic acid and folinic acid for reducing side effects in patients receiving methotrexate for rheumatoid arthritis. J Rheumatol. 2014. PMID 24737913. DOI 10.3899/jrheum.130738
53. Demay MB, et al. Vitamin D for the prevention of disease: an Endocrine Society clinical practice guideline. J Clin Endocrinol Metab. 2024. PMID 38828931. DOI 10.1210/clinem/dgae290
54. EFSA NDA Panel. Scientific opinion on the tolerable upper intake level for vitamin D. EFSA J. 2023. PMID 37560437. DOI 10.2903/j.efsa.2023.8145
55. EFSA NDA Panel. Scientific opinion on the tolerable upper intake level for vitamin B6. EFSA J. 2023. PMID 37207271. DOI 10.2903/j.efsa.2023.8006
56. EFSA NDA Panel. Scientific opinion on the tolerable upper intake level for selenium. EFSA J. 2023. PMID 36698500. DOI 10.2903/j.efsa.2023.7704
57. EFSA NDA Panel. Scientific opinion on the tolerable upper intake level for iron. EFSA J. 2024. PMID 38868106. DOI 10.2903/j.efsa.2024.8819
58. EFSA. Overview on tolerable upper intake levels as derived by the SCF and EFSA (UL summary report, version 11, Aug 2025). https://www.efsa.europa.eu/sites/default/files/2024-05/ul-summary-report.pdf (search summary; not opened).
59. EFSA NDA Panel. Scientific opinion on the tolerable upper intake level of EPA, DHA and DPA. EFSA J. 2012;10(7):2815. DOI 10.2903/j.efsa.2012.2815 (search summary).
60. Stoffel NU, et al. Iron absorption from oral iron supplements given on consecutive versus alternate days and as single morning doses versus twice-daily split dosing in iron-depleted women. Lancet Haematol. 2017. PMID 29032957. DOI 10.1016/S2352-3026(17)30182-5
61. US Preventive Services Task Force. Folic acid supplementation to prevent neural tube defects: reaffirmation recommendation statement. JAMA. 2023. PMID 37526713. DOI 10.1001/jama.2023.12876
62. Niklewicz A, et al. A systematic review and meta-analysis of functional vitamin B12 status among adult vegans. Nutr Bull. 2024. PMID 39373282. DOI 10.1111/nbu.12712
63. Neufingerl N, Eilander A. Nutrient intake and status in adults consuming plant-based diets compared to meat-eaters: a systematic review. Nutrients. 2021. PMID 35010904. DOI 10.3390/nu14010029
64. WHO eLENA. Iodine supplementation in pregnant and lactating women (commentary). https://www.who.int/tools/elena/commentary/iodine-pregnancy ; NIH ODS Iodine fact sheet https://ods.od.nih.gov/factsheets/Iodine/ ; CDC iodine and breastfeeding https://www.cdc.gov/breastfeeding-special-circumstances/hcp/diet-micronutrients/iodine.html (search summaries; ATA 2006 statement as quoted there).
65. Gencer B, et al. Effect of long-term marine omega-3 fatty acids supplementation on the risk of atrial fibrillation in RCTs of cardiovascular outcomes: a systematic review and meta-analysis. Circulation. 2021. PMID 34612056. DOI 10.1161/CIRCULATIONAHA.121.055654
66. Bhatt DL, et al. Cardiovascular risk reduction with icosapent ethyl for hypertriglyceridemia (REDUCE-IT). N Engl J Med. 2019. PMID 30415628. DOI 10.1056/NEJMoa1812792
67. Manson JE, et al. Marine n-3 fatty acids and prevention of cardiovascular disease and cancer (VITAL). N Engl J Med. 2019. PMID 30415637. DOI 10.1056/NEJMoa1811403
68. Kreider RB, et al. International Society of Sports Nutrition position stand: safety and efficacy of creatine supplementation in exercise, sport, and medicine. J Int Soc Sports Nutr. 2017. PMID 28615996. DOI 10.1186/s12970-017-0173-z
69. Jäger R, et al. International Society of Sports Nutrition position stand: protein and exercise. J Int Soc Sports Nutr. 2017. PMID 28642676. DOI 10.1186/s12970-017-0177-8
70. Zhang X, et al. Effects of magnesium supplementation on blood pressure: a meta-analysis of randomized double-blind placebo-controlled trials. Hypertension. 2016. PMID 27402922. DOI 10.1161/HYPERTENSIONAHA.116.07664
71. Su GL, et al. AGA clinical practice guidelines on the role of probiotics in the management of gastrointestinal disorders. Gastroenterology. 2020. PMID 32531291. DOI 10.1053/j.gastro.2020.05.059 (recommendation wording via search summary).
72. Tucker J, et al. Unapproved pharmaceutical ingredients included in dietary supplements associated with US FDA warnings. JAMA Netw Open. 2018. PMID 30646238. DOI 10.1001/jamanetworkopen.2018.3337
73. European Parliament and Council. Directive 2002/46/EC on food supplements (consolidated 2025). https://eur-lex.europa.eu/eli/dir/2002/46 ; Regulation (EC) No 1925/2006 https://eur-lex.europa.eu/eli/reg/2006/1925/2025-11-26/eng/pdf ; European Commission, About food supplements https://food.ec.europa.eu/food-safety/labelling-and-nutrition/food-supplements_en (search summary).
74. Romania. Law 56/2021 on food supplements. https://www.anm.ro/_/LEGI%20ORDONANTE/Law%2056_2021%20EN.pdf (search summary; not opened).
75. WHO Collaborating Centre for Drug Statistics Methodology. ATC/DDD Index and guidelines; use of ATC/DDD. https://atcddd.fhi.no/atc_ddd_index_and_guidelines ; https://www.who.int/tools/atc-ddd-toolkit/methodology (search summary, 2026).
76. US National Library of Medicine. RxNorm and RxNav Terms of Service; Prescribable RxNorm API. https://lhncbc.nlm.nih.gov/RxNav/TermsofService.html ; https://www.nlm.nih.gov/research/umls/rxnorm/docs/termsofservice.html (search summary, 2026).
77. US FDA. openFDA authentication and drug label API. https://open.fda.gov/apis/authentication ; https://open.fda.gov/apis/drug/label/ (search summary, 2026).
78. European Medicines Agency. Substance and product data management services (SPOR, PMS, IDMP). https://www.ema.europa.eu/en/human-regulatory-overview/research-development/data-medicines-iso-idmp-standards-overview/substance-product-organisation-referential-spor-master-data/substance-product-data-management-services (search summary, 2026).
79. ANMDMR. Buletin informativ nr. 3/2019 and organisational regulation (Nomenclator duties). https://www.anm.ro/_/BULETINE%20INFORMATIVE/BI%20nr.%203_2019.pdf ; HG 720/2008 (list of reimbursed INNs with ATC codes), updated 2020: https://www.anm.ro/_/LEGI%20ORDONANTE/HG%20720%20din%202008%20versiunea%20actualizata%20in%2023.04.2020.pdf (search summaries).
80. Wiesner A, Paśko P, Kujawska M (PubMed indexes the names with given and family names swapped, as "Agnieszka W"). How to optimize the effectiveness and safety of Parkinson's disease therapy? A systematic review of drug interactions with food and dietary supplements. Curr Neuropharmacol. 2022. PMID 34784871. DOI 10.2174/1570159X19666211116142806
81. European Medicines Agency. Procedural steps taken and scientific information after authorisation (metformin-containing products; SmPC 4.4/4.8 update on vitamin B12 decrease/deficiency: Jentadueto WS 02/03/2023; Xigduo/Ebymect WS/2544 2024, frequency changed to "common"). https://www.ema.europa.eu/en/documents/procedural-steps-after/ebymect-epar-procedural-steps-taken-scientific-information-after-authorisation-archive_en.pdf (search summary).
82. Lilja JJ, Kivistö KT, Neuvonen PJ. Duration of effect of grapefruit juice on the pharmacokinetics of the CYP3A4 substrate simvastatin. Clin Pharmacol Ther. 2000;68(4):384-90. PMID 11061578. DOI 10.1067/mcp.2000.110216
83. Lilja JJ, Neuvonen M, Neuvonen PJ. Effects of regular consumption of grapefruit juice on the pharmacokinetics of simvastatin. Br J Clin Pharmacol. 2004;58(1):56-60. PMID 15206993. DOI 10.1111/j.1365-2125.2004.02095.x
84. Nicholls SJ, et al. Effect of high-dose omega-3 fatty acids vs corn oil on major adverse cardiovascular events in patients at high cardiovascular risk: the STRENGTH randomized clinical trial. JAMA. 2020;324(22):2268-2280. PMID 33190147. DOI 10.1001/jama.2020.22258

---

## Fact-check log

Independent fact-check, 15 December 2026. Method: every PMID was re-fetched from PubMed (get_article_metadata) and title, first author, year, journal and DOI compared. Abstracts were read against each number in the tables. The web-search budget for this run was already used up, so web-only sources (SmPCs, EFSA summary table, MHRA, EMA, ANMDMR, openFDA, RxNorm, WHO ATC, Bailey CMAJ full text) could **not** be re-opened. They keep their original "(search summary)" labels and were not independently verified.

**References checked.**
- 62 PubMed records behind refs 1-6, 11-19, 21-26, 29-31 (incl. Chapman), 33-42, 44-49 (incl. the Obes Pillars copy of 48), 52-57, 60-63, 65-72 and 80. All exist; title, year, journal and DOI match. None fabricated.
- Ref 23: journal corrected to "Medicina (B Aires)".
- Ref 80: first author corrected to Wiesner A (PubMed record swaps given and family names).
- Ref 11 (Bailey, CMAJ 2013): exists (PMID/DOI match) but has no abstract and PMC gave no full text. ">85 drugs, 43 serious" stays labelled as search summary.
- Ref 71 (AGA 2020) exists; no abstract, so recommendation wording remains search summary.
- Web-only references (7-10, 20, 27, 28, 32, 43, 50, 51, 58, 59, 64, 73-79, 81): not re-opened (no search budget). Kept with their existing labels.

**Values confirmed against abstracts.** Violi >150 µg/day and 76-217 µg/day; Theuwissen 10/20/45 µg MK-7 (≥40%, ≥60%, ~40%); Kramps ES 0.31 (0.03-0.59); Tan 78/45/23; Lilja simvastatin AUC ×16 (9-38), Cmax ×9; Cantarini ×1.8 vs ×2.1; SSaSS 20,995 and RR 0.86/0.87/0.88; Cochrane SBP -4.76; Benvenga 27-36%; Neuvonen cipro AUC -30 to -36%, Cmax -36 to -47%; Pletz -21%/-17%; Gertz 0.59-0.76%, -40%, >85%, ~60%; Niafar OR 2.45; Kakarlapudi OR 2.95; Lam OR 1.65 and 1.95; Cheungpasitporn RR 1.43; Jeppesen 107→21 mL/min, 5→31 h; Nehlig 95%; Geijerstam +3.1 mmHg at 100 mg GA; Chrubasik <1 mg hyperforin; Mozaffarian 5-18%; Shea RR 0.74/0.23/0.39; Demay recommendations; EFSA ULs vitamin D 100/50 µg, B6 12 mg, selenium 255 µg, iron safe level 40 mg; Stoffel 21.8% vs 16.3%; USPSTF 400-800 µg (grade A); Gencer HR 1.25/1.49; REDUCE-IT HR 0.75, AF 3.1% vs 2.1%; VITAL HR 0.92; Kreider 30 g/day 5 years, 3 g/day; Jäger 1.4-2.0 g/kg, 20-40 g; Zhang 368 mg, -2.00/-1.78 mmHg; Tucker 776 products and adulterant shares.

**Corrections made.**
1. A16: metformin serum B12 fall corrected from "-58 to -66" to "-57 to -66 pmol/L" (Chapman 57, Niafar 65.8). Noted that the OR 2.95 meta-analysis is mostly cross-sectional.
2. A3: population corrected. The Rombouts RCT enrolled 200 unselected phenprocoumon users, not people with unstable INR. Added its positive secondary result (maximal stability RR 1.8) for balance.
3. B3 and Summary 7: the original said single alternate-day doses beat "daily split doses". The trial compared alternate vs consecutive days, and separately single vs split doses (no significant absorption difference). Rewritten; population (non-anaemic iron-depleted women 18-40) added.
4. A6 and Summary 3: the 16-fold simvastatin figure was with large amounts of double-strength juice. Added that one ordinary glass/day gave 3.6-fold [83], and the >24 h persistence claim now has a source [82] (×2.1 at 24 h; gone by 3-7 days).
5. B6, Summary 8, Conflict 5: added the STRENGTH trial (4 g/day EPA+DHA, HR 0.99) [84], a key null result missing from the original, and the ≤1 g/day AF HR 1.12 (risk is not confined to >1 g/day).
6. A10: split grade. BP effect A (Cochrane moderate certainty); hard outcomes B (one cluster RCT in rural China; Ding 2025 is a subgroup of the same trial, not an independent trial). Added +0.12 mmol/L potassium rise.

**Grades downgraded.**
- A1 B→C (conflicting evidence; "keep stable" is an inference).
- A12 timing A→B, coffee B→C (SmPC not opened; review calls evidence limited; coffee data are 6 patients + 9 volunteers).
- A20 A→B (no regulator label opened); hyperforin threshold B→C.
- A22 A/C→C (expert advisory, not graded).
- A26 B→C (review authors rate the evidence as low).
- B5 A→B for supplementation advice (conditional "suggests" recommendations); EFSA UL stays A.
- B7 and B8 A/B→B (society position stands, not GRADE guidelines).

**Claims moved to Unverified.** Creatine position-stand "industry ties" (competing interests not read).

**Remaining limitations.** Several A grades (A5 rivaroxaban, A11 spironolactone, A14 alendronate, A15 lithium, A23 tirzepatide, A24 oral semaglutide) rest on SmPC/label text seen only as search summaries. The wording is standard label content, but it should be confirmed against the EMA/ANMDMR SmPC before it is built into rules. The same applies to the EFSA magnesium UL (250 mg/day) and omega-3 (5 g/day) values, the ADA/MHRA/EMA metformin-B12 advice, and the API rate limits and licences in the data-sources table. Possible newer guidance not checked: a WHO 2025 salt-substitute guideline and any 2026 ADA Standards update. (Update 2026-12-15: verification/v3 and v4 re-checked these SmPC items by search extract and changed A12, A14, A1, A4, A11, A23 and A24, and added A27; the WHO 2025 guideline and the ADA 2027 Standards are now noted in 01/05 and verification/v2, v5.) (Update 2026-12-16, verification/p-medicines.md: the EU or Romanian SmPC text was opened for A1/A4 (Trombostop, Sintrom), A5 (Xarelto, with food for 15/20 mg), A11 (Verospiron), A12 (Euthyrox), A14 (Bonviva, Fosavance), A23 (Mounjaro: grade C in the EU), A24 (Rybelsus, Wegovy tablets) and A27 (Forxiga, Jardiance, Xigduo). Still label-by-extract: A15 lithium (no Romanian RCP found; not centrally authorised).)


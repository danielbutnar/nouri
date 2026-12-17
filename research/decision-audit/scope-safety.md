# Decision audit: 0002 (product scope) and 0003 (safety boundary)

Auditor run: 2026-12-16. Method: every premise in the two records was traced to a research file and its verification status (research/README.md §9; verification/*.md). Every premise that matters and was UNRESEARCHED or SECONDARY was checked again now, through PubMed/PMC (full text where available), firebase.google.com (opened) and web search. Hosts that refused: bmj.com, link.springer.com, ancom.ro, ueaeprints.uea.ac.uk (all outside the session's allowed hosts); nothing from them is claimed as opened.

Status key: **VERIFIED** = primary source opened (by an earlier checker or in this audit). **SECONDARY** = search snippet, summary, or a review that reproduces the primary. **UNRESEARCHED** = asserted, never investigated. **CONTRADICTED** = a source says otherwise. **APP CHOICE** = a Nouri design number that no source sets (fine if labelled).

Principle applied (0002, private first): restrictions that only bite on publication do not block the private build, but each must be listed under "before publishing".

---

## 0002. Product scope

### Premises

| # | Premise | Where it comes from | Status |
|---|---|---|---|
| P1 | Personal/private build is not "placed on the market", so MDR does not apply | 09 "Unverified" ("my interpretation; not confirmed by a retrieved source"); README §6.5 | SECONDARY now (see I-7): MDR Art. 2(27)–(28) defines making available as supply "in the course of a commercial activity, whether in return for payment or free of charge" (secondary restatement). Holds for Daniel-only use. **Not defined: does "private" include family or friends?** |
| P2 | "All in" on medicine is safe enough for a private build (possible causes plus tests, never diagnosis or dose) | Daniel's choice; 0003 part 1 | APP CHOICE. No research on how accurate symptom-based possible-cause lists are (see I-8) |
| P3 | Numbers chosen at onboarding by one neutral question | Daniel's choice; research says numbers **opt-in / off by default** (09 R15, README §6.4 point 2, Tier 0 table "Numbers are opt-in") | APP CHOICE that **departs from the research default** (grade C either way). 0003 part 4.3 still lists this as an "open sub-question": stale |
| P4 | Numbers forced off for under-18s, positive SCOFF, ED history | 09 Rule 1, R14–R16; 03 Rule 4 | SECONDARY/C (AAP 2016 report via 09 [49]; the gate itself is C per 09 R14) |
| P5 | 16+ "matching Romania's age of digital consent under GDPR" | 09 R21 [65]; v6 C2–C3; p-efsa-eu-law L13–L15 | SECONDARY: 16 is the GDPR Art. 8 default, Romania did not derogate (White & Case, FRA, Lex Mundi; Law 190/2018 never opened). Art. 8 applies to Art. 6(1)(a) consent for services offered to a child; its use for Art. 9 health-data consent is an inference (v6). For a private app used by Daniel it is moot |
| P6 | Romanian "Digital Age of Majority" bill is not law | v6 C4; p-efsa-eu-law L15 | SECONDARY, re-checked now: still not adopted by the Chamber as of the newest sources (I-6) |
| P7 | 16–17: growth-focused, no deficits, numbers hidden | 09 Rule 1 [49]; 03 Rule 1 | SECONDARY (AAP 2016 via abstract). Sound |
| P8 | Romania first, EU-ready via EFSA values | 04 V-table; p-efsa-eu-law (EFSA 2017 DRV summary report opened) | VERIFIED |
| P9 | Bilingual RO/EN from day one | Choice | APP CHOICE. Hidden cost: validated instruments (SCOFF) have **no validated Romanian version** (I-1) |
| P10 | Tier 0 onboarding takes "about 2 minutes" with 14 field groups incl. SCOFF, medicines (INN/ATC), conditions, clinician limits | README §3.1–3.2 ("Tiering is an app choice, C") | **UNRESEARCHED.** The 2-minute figure was never measured or sourced. behaviour/01 S11 says onboarding should be "fast, value-first" with the first insight in the first session (B/C, "no RCT of onboarding variants in nutrition apps found"); 0012 and behaviour/01–05 add more onboarding asks (a "why", 1–3 focus habits, prompt cap, tracking effort, favourite foods). Combined, 2 minutes is implausible |
| P11 | Protein default cap 2.0 g/kg | 03 Conflict 4: GLP-1 joint advisory "prolonged intake at or above 2 g/kg/day should be avoided" [62]; gaps §1.x ("Grade C for the default cap (app choice)") | Advisory quote checked by the 03 fact-checker (listed under "checked and found correct"); the cap itself is APP CHOICE. The advisory is about people with obesity on GLP-1 drugs; a meta-analysis found no GFR harm in healthy adults (03 [25]). So the cap is a precaution, not a safety limit |
| P12 | 2.2 g/kg for resistance-trained users in a deficit | 02 C1–C2 (Morton 2018 breakpoint 1.62, CI 1.03–2.20, authors suggest ~2.2; ISSN 2017 2.3–3.1; ISSN 2026 1.9–3.2; IOC up to 2.2) | VERIFIED via PubMed abstracts and fact-check. Note: 2.2 is **below** ISSN 2017's 2.3–3.1 g/kg and in the lower half of ISSN 2026's 1.9–3.2 g/kg for lean trained dieters; the opt-in above 2.2 covers this |
| P13 | Kidney-disease and clinician limits always win over the protein cap | KDIGO 2024 (p-kidney-who, primary) | VERIFIED. Nouri's "no raise in any CKD" is stricter than KDIGO PP 3.3.1.5 (labelled app choice) |
| P14 | Vitamin D: winter UVB too low at Romania's latitude | 07 [5][10]; 07 "Unverified: duration of the vitamin D winter at 44–48° N" | Was UNRESEARCHED for Romania; now SECONDARY-by-model (I-3): about 2–4 months, centred on Nov–Feb |
| P15 | EFSA AI 15 µg and UL 100 µg | p-efsa-eu-law (EFSA 2017 DRV summary; EFSA 2023 UL) | VERIFIED |
| P16 | Endocrine Society 2024 position | 07 R8 [13] | VERIFIED (abstract re-opened now, I-4). **Two mismatches with 0002**: ES uses **≥75 y**, not 65+; and ES suggests **against routine 25(OH)D testing in all populations considered, including people with obesity or dark complexion** |
| P17 | "Romanian guidance" on winter vitamin D exists | 07 R6 cites the Central/Eastern European consensus (Pludowski 2022), not a Romanian body | **UNRESEARCHED as stated.** A Romanian Ministry of Health order exists (Ordin 1240/2019, vitamin D deficiency in pregnancy, newborns and children), found by search, not opened (I-5) |
| P18 | Risk groups for vitamin D: 65+, pregnancy, darker skin, little sun, vegans | 07 R6 (CEE consensus groups) mixed with ES | SECONDARY/mixed (see P16) |
| P19 | Orthodox calendar: all levels, fish/oil days computed | 07 [27] (basilica.ro, "Public, needs yearly update"); gaps "Must be computed, not hard-coded. Unverified source" | **UNRESEARCHED as a data source.** Romanian fast-day count unverified (07). Dispensation days (fish/oil/wine) are set each year by the Patriarchate's calendar, not only by the Easter computus (I-9) |
| P20 | INR-check prompt for VKA users at start and end of long fasts | gaps §2.2 (Ramadan studies: Rabea 2022, Sridharan 2021, Alwhaibi 2021, Awiwi 2017) | SECONDARY/C: Ramadan and warfarin only, extrapolated. Low-cost prompt; sound as labelled |
| P21 | Interaction rules can be hand-built free from SmPCs | p-medicines (many RCPs opened) | Mostly VERIFIED (belongs to 0007 audit) |
| P22 | AI reviewer now, human clinician before publication | Choice | APP CHOICE; publication item correctly recorded |
| P23 | Estimated Romanian prices without scraping | README §7.4; "Monitorul Prețurilor terms NOT FOUND" | UNRESEARCHED source of estimates (belongs to 0006/0008 audits) |
| P24 | Wearables: Apple Health/Health Connect, Garmin, Strava | 0002 batch 3; 02 wearables | Integration terms partly checked. **Strava's API Policy (effective 2026-06-01) bars using Strava Data in the operation of any AI Application, including context-window ingestion (I-10, VERIFIED 2026-12-16)**, which matters because 0005 runs a language model over logs. Garmin still unopened |

### Investigations

**I-1. SCOFF in Romanian and the "exact wording" rule.**
- The SCOFF authors' own 2024 systematic review (Eat Weight Disord, PMC11039549, opened full text) sets criteria "developed with the tool's original authors". Verbatim, Table 1: "Translated/modified versions — Needs to have been back translated or used another appropriate translation method; Needs to be some evidence of validation of the modified version." Also: "Must be utilised as a screening tool, not diagnostic"; "Consisting of just five items, the SCOFF should be taken as a whole, categorical measure"; "the SCOFF has not been validated against future risk"; "Some articles mistakenly interpreted a negative SCOFF result as indicating 'no risk of ED'". It found 16 translations; Romanian is not named in the text.
- PubMed "SCOFF AND (Romania OR Romanian)": 2 hits, neither a validation. A 2026 Romanian adult survey (Diseases 2026;14:189, PMC13298476, opened) used SCOFF in Romanian without describing a validated version; Cronbach's α was 0.618. A web search found Romanian adolescent ED studies used EAT-26, not SCOFF.
- The original item 3 is "lost more than One stone in a 3 month period" (a UK unit; MDCalc gives "14 pounds or 6.35 kg"; the 1999 paper reportedly says "approximately 6 kg", search snippet only, bmj.com blocked).
- **Result:** "use the exact published wording" is possible only in English, and even the English item needs a unit adaptation for Romania. A Romanian SCOFF would be an unvalidated translation by the authors' own criteria. This affects 0003 part 4 and 0002 Q3/Q10.

**I-2. Calorie floors 1,200/1,500 kcal.**
- AHA/ACC/TOS 2013 guideline full text opened (PMC5819889): "Prescribe 1200–1500 kcal/d for women and 1500–1800 kcal/d for men (kilocalorie levels are usually adjusted for the individual's body weight)"; "Very-low-calorie diets (<800 kcal/d) should be used only in limited circumstances in a medical care setting where medical supervision and a high-intensity lifestyle intervention can be provided." VERIFIED. These are **prescription ranges, not floors**, as 03 R36 already says.
- **Missed newer guideline:** NICE NG246 (2025; PDF dated 8 Jan 2026, search summaries, nice.org.uk blocked) defines low-energy diets as "800 to 1,200 kilocalories per day" to be considered "only as part of a multicomponent overweight and obesity management strategy with long-term support", "nutritionally complete", "no more than 12 weeks", and not "as a long-term strategy". This supports a women's floor at 1,200 kcal (anything at or below 1,200 is a supervised "low-energy diet") better than the 2013 US ranges do. VA/DoD 2025 obesity guideline also exists (no sex-specific kcal figures in the snippets).

**I-3. Vitamin D winter at 44–48° N.** O'Neill 2016 (PMC5037520, opened full text): modelled "vitamin D winter" = 2 months at Thessaloniki 40.6° N, 4 months for Germany 47–55° N; Webb (cited there) found no pre-vitamin D3 synthesis for 4 months at 42° N. "Much of mid-Europe has a vitamin D winter which lasts from around four to six months." December: "lack of UVB dose > 1000 Jm−2 throughout all of Europe". So Romania (about 44–48° N) has roughly 3–4 months (about November to February), with the 25(OH)D low point in March (Chirita-Emandi 2015, 07 [5]). Good enough for messaging; label it a model estimate.

**I-4. Endocrine Society 2024 (PMID 38828931, abstract opened).** "The panel suggests empiric vitamin D for those aged 1 to 18 years and adults over 75 years of age, those who are pregnant, and those with high-risk prediabetes"; "suggests against empiric vitamin D supplementation above the current DRI ... in healthy adults younger than 75 years"; "No clinical trial evidence was found to support routine screening for 25(OH)D in the general population, nor in those with obesity or dark complexion ... the panel suggests against routine 25(OH)D testing". Two corrections were published (2025). Note: 16–17-year-olds fall in the ES "1 to 18 years" empiric group, which 0002 does not mention.

**I-5. Romanian guidance.** Search found Ordin MS nr. 1240/2019 approving a "Ghid privind evaluarea şi terapia deficitului de vitamină D la gravidă, nou-născut şi copil" (hosted copy hosptm.ro; not opened). No Romanian adult guideline was found; Romanian press repeats "600–2000 UI/zi" for adults (not a guideline). So "Romanian guidance" in 0002 Q7 has no identified source for adults; the source the research actually has is the CEE expert consensus (Pludowski 2022, PMID 35406098: 800–2000 IU/day for healthy adults).

**I-6. Romanian Digital Age of Majority bill (PL-x 356/2025).** A Dec 2026 search finds committee records (cdep.ro, May 2026), an APADOR-CH critique and a report that the Ministry of Digitalization warned the Chamber about a possible EU Commission postponement request; no Chamber vote or promulgation found. Status "not law" stands (SECONDARY). Irrelevant to a 16+ app unless the age moves above 16.

**I-7. "Private = not placed on the market".** MDR Art. 2(27) (secondary restatement, EUR-Lex blocked): making available = "any supply of a device ... for distribution, consumption or use on the Union market in the course of a commercial activity, whether in return for payment or free of charge". Daniel using his own build is not a supply. Giving it to friends or family free of charge is a grey zone (whether that is a "commercial activity" is untested). The GDPR household exemption (Art. 2(2)(c)) likewise covers Daniel's own data only. Once any other person's health data sits in Daniel's Firebase project, Daniel is a controller. **0002 should define "private" as Daniel-only (or name who else).**

**I-8. Accuracy of symptom-based "possible causes".** Wallace 2022 systematic review (npj Digit Med, PMID 35977992): accuracy of the primary diagnosis "was low across included studies (range: 19–37.9%)"; triage accuracy 48.8–90.1%; "reliance upon symptom checkers could pose significant patient safety hazards". Riboli-Sasco 2023 (JMIR, PMID 37266983): diagnostic accuracy "deemed to be low and was almost always lower than that of the comparator"; 9/13 studies showed suboptimal triage. This does not overturn Daniel's private choice, but no research file states it. The safeguards in 0003 (rule-based level 2/3 red flags, tests named, "see a doctor") are the right response; the differential should also be shown as uncertain, with no ranking presented as likelihood.

**I-9. Orthodox calendar data.** Searches (Romanian press for 2025–2026, citing the Patriarchate/Basilica calendar) show dispensations vary each year beyond the Easter date: for example 14 fish-relief days in the 2026 Nativity fast, "four consecutive days" including 1 December, and fixed-feast fish days (25 March, 6 August) that apply on any weekday. No machine-readable official source was found. Implication: the calendar needs **yearly data from the Patriarchate's published calendar**, plus the computus for movable dates. "Old Calendar" users differ by 13 days for fixed feasts (07).

**I-10. Strava terms vs the language model.** *Corrected 2026-12-16 from the primary pages.* The 2024 wording ("for any model training related to artificial intelligence...", via DC Rainmaker/The Verge) is superseded. Strava's API Agreement and API Policy now in force are both "Effective Date: June 1, 2026" (strava.com/legal/api, /legal/api_policy, opened). Policy s. 5.3: "You may not use the Strava API Materials or Strava Data, directly or indirectly, in connection with the development, training, evaluation, or operation of any AI Application", extended to "Any data derived from ... Strava Data" and to "ingestion into a context window or working memory". The only carve-out is Strava's own MCP (s. 3.5). s. 5.4 also bars analytics processing and combining Strava Data "with other customer data for these or any other purposes". This is a contract term that applies to a private app too, not only on publication. Sending Strava-derived activities to an LLM (0005) **would breach it** (VERIFIED), unless Strava grants a written exception. The TechRepublic June 2026 report is consistent with this but remains SECONDARY.

### Missed options / outdated
- NICE NG246 (2025/2026) not in the research; a better EU-adjacent anchor for floors and "low-energy diet" wording than AHA 2013 (I-2).
- Tier 0 could be **split into a 60-second safety core** (age, sex, pregnancy, conditions, medicines "none" tap, ED history plus SCOFF, numbers choice) and **deferred items** (city, eating pattern, clinician limits, activity), asked before the first feature that needs them. That keeps safety and fits behaviour/01 S11. The 2-minute target should be measured in usability tests, not assumed.
- Numbers: a third option the research supports better than a neutral question: **numbers off pre-selected**, one tap to turn on (09 R15 grade C, README §6.4).
- Vitamin D: say plainly that the ES suggests empiric vitamin D for 16–18 and 75+ (and pregnancy) and against testing; don't invite testing in "darker skin" users.

### Conflicts with other decisions
- **0002 Q3 vs 0003 part 4.1/4.3:** 0002 says numbers are "forced off" for a positive SCOFF; 0003 part 4.1 says a positive screen "offers hide-numbers mode", part 4.3 says it is "automatic", and part 4.3 still lists "numbers off by default" as an open question that 0002 has since answered. The records disagree with each other.
- **0002 Q7 vs research rule 07 Rule 1** ("suggest considering 800–1000 IU/day"): this auto-suggests a dose, which "inform, don't dose" forbids. The knowledge-file rule must be rewritten as information.
- **0002 Q5 (Tier 0, 2 minutes) vs 0012** and behaviour/01–05 onboarding additions (why, focus habits, prompt cap, tracking effort, favourite foods).
- **0002 Q17 (Strava) vs 0005** (LLM over logs): I-10.
- **0002 Q3 and Q10 (bilingual) vs 0003 part 4.1 (exact SCOFF wording):** I-1.

### Verdict: SOUND WITH FIXES
1. Q1/Q2: define "private" (Daniel only, or a named small group) and record that sharing the build with others, even free, brings in GDPR controller duties and an MDR "making available" question (I-7).
2. Q3: either pre-select "numbers off" (research default) or record explicitly that the neutral question departs from 09 R15 (grade C); make the forced-off list identical in 0002 and 0003.
3. Q5: drop "about 2 minutes" as a fact; set a target and test it; split Tier 0 into a safety core plus just-in-time items; reconcile with 0012's onboarding asks.
4. Q6: record the cap as an app choice based on the GLP-1 advisory (obesity, older, comorbid), not a safety limit for healthy adults.
5. Q7: change risk-group "65+" to "75+ (Endocrine Society) and older adults generally (CEE consensus)"; add 16–18-year-olds (ES); add "Nouri never suggests getting a 25(OH)D test just to check" (ES against routine testing); replace "Romanian guidance" with "Central and Eastern European expert consensus (Pludowski 2022)" until a Romanian adult guideline is found; add Ordin 1240/2019 to the reading list for pregnancy. Rewrite knowledge-file rule 07 Rule 1 so it informs, not doses. State the winter as "about November–February at Romania's latitude (model estimate)".
6. Q9: record that the Orthodox calendar needs yearly official data (Patriarchate calendar) plus computus, and that the source has not been checked for reuse terms (a "before publishing" item).
7. Q17: keep Strava-derived data out of any LLM context (Strava API Policy s. 5.3, read 2026-12-16; the bar covers derived data too); prefer Health Connect/Apple Health and Garmin for activity data (Garmin terms not yet opened).

### Sources
- Cotton/Morgan group, "The use and misuse of the SCOFF screening measure over two decades", Eat Weight Disord 2024, PMC11039549, https://doi.org/10.1007/s40519-024-01656-6 (full text opened via PubMed/PMC, 2026-12-16)
- Molnar et al., Diseases 2026;14(6):189, https://doi.org/10.3390/diseases14060189 (opened)
- MDCalc SCOFF https://www.mdcalc.com/calc/10524 (search snippet)
- Jensen et al. 2013 AHA/ACC/TOS guideline, Circulation, PMC5819889, https://doi.org/10.1161/01.cir.0000437739.71477.ee (opened)
- NICE NG246 https://www.nice.org.uk/guidance/NG246/chapter/physical-activity-and-diet (search snippets; host blocked)
- O'Neill et al. 2016, Nutrients, PMC5037520, https://doi.org/10.3390/nu8090533 (opened)
- Demay et al. 2024 Endocrine Society, PMID 38828931, https://doi.org/10.1210/clinem/dgae290 (abstract opened)
- Pludowski et al. 2022, PMID 35406098, https://doi.org/10.3390/nu14071483 (via 07)
- Ordin MS 1240/2019 https://www.hosptm.ro/files/juridic/2019/ORDIN-nr-1240-din-9-august-2019.pdf (search only)
- APADOR-CH https://apador.org/tag/cont-online-cu-buletinul/ ; cdep.ro committee records May 2026 (search only)
- MDR Art. 2 secondary: https://legislation.gov.uk/eur/2017/745/article/2/2017-04-05 (search only)
- Wallace et al. 2022, PMID 35977992, https://doi.org/10.1038/s41746-022-00667-w ; Riboli-Sasco et al. 2023, PMID 37266983, https://doi.org/10.2196/43803 (abstracts opened)
- Strava API: https://www.strava.com/legal/api ; https://www.strava.com/legal/api_policy (both opened 2026-12-16, effective 2026-06-01). Superseded/secondary: https://dcrainmaker.com/2024/11/stravas-changes-to-kill-off-apps.html ; https://www.techrepublic.com/article/news-strava-api-scraping-crackdown/ (search only)
- Orthodox calendar 2026 reports: https://alba24.ro/patru-zile-consecutive-cu-dezlegare-la-peste-in-postul-craciunului-2026-de-ce-se-poate-manca-acest-aliment-si-de-1-decembrie-1170029 ; https://alba24.ro/calendar-ortodox-2026-toate-sarbatorile-din-an-randuieli-bisericesti-zile-de-post-si-cu-dezlegare-la-peste-untdelemn-si-vin-1113672 (search only)

---

## 0003. Safety and regulation boundary

### Premises

| # | Premise | Where it comes from | Status |
|---|---|---|---|
| S1 | Symptom-based possible conditions make software a device under MDR; Rule 11 gives class IIa or higher | 09; p-efsa-eu-law (MDCG 2019-11 Rev.1 opened: Rule 11 verbatim) | VERIFIED (MDCG). MDR Recital 19 and the Regulation text on EUR-Lex still unopened. Rule 11 reform COM(2025) 1023 **still a proposal** as of the newest sources (Oct 2026 stakeholder papers; search only). If adopted it would make most software class I by default: a later publication should re-check |
| S2 | Diet-based statements ("your meals are low in iron vs the reference") stay ordinary nutrition information | 0003 part 1; MDCG 2019-11 has **no diet example** (p-efsa-eu-law) | SECONDARY/interpretation, grade C |
| S3 | Private, unpublished app is not placed on the market | 09 Unverified | SECONDARY now (I-7 above) |
| S4 | Possible-cause lists help users and are safe with "see a doctor" | Daniel's view | **UNRESEARCHED** until now: symptom checkers' primary-diagnosis accuracy is 19–37.9% (I-8 above) |
| S5 | Four urgency levels; most urgent wins; levels 2–3 rule-based, cannot be switched off | Design; README §5.8, §6.1–6.2; 05 red flags | APP CHOICE, consistent with the evidence that triage is more accurate than diagnosis (I-8). Sound |
| S6 | Red-flag lists come from area 05 and guidelines, each sourced | README §6.1 | Mostly SECONDARY/VERIFIED. Exception: chest pain is "general clinical consensus, not separately cited" (README §6.1). Hypoglycaemia and DKA thresholds VERIFIED (p-diabetes) |
| S7 | 112 is the emergency number | gaps "Unverified" ("consistent search summaries in 11 [M40]; not opened at source") | SECONDARY, re-checked now: the European Commission lists Romania among states with 112 as the **only** national emergency number; ANCOM points to 112.ro run by STS (search summaries; ancom.ro blocked). Safe to use |
| S8 | Never start, stop, change or dose a medicine | 06 "Golden rule"; README §6.3 | Policy. Sound |
| S9 | Interaction and timing examples (levothyroxine, VKA vitamin K consistency and cranberry, grapefruit and statins, MAOI tyramine) | 06; v3/v4; p-medicines (RCPs opened) | Mostly VERIFIED (detail belongs to the 0007 audit). Note p-medicines: Romanian Euthyrox says ≥2 h from minerals; Nouri keeps 4 h (stricter, labelled) |
| S10 | SCOFF: 5 items, ≥2 positive, sens 84–86%, spec 80–83% in adults; weaker in men and BED | 09 [51–54], Kutz 2020, USPSTF review | VERIFIED via PubMed abstracts (09 fact-check "checked and found correct"). USPSTF 2022 I statement recorded |
| S11 | ESP (4 items) alternative; ≥2 as cut-off | 09 [52] Cotton 2003 (≤1 rules out, ≥3 rules in) | VERIFIED values; ≥2 is APP CHOICE (labelled C) |
| S12 | Use the exact published SCOFF wording, "because changing validated questions changes their accuracy" | Daniel, 2026-12-15 | **CONTRADICTED in practice** for the Romanian half of a bilingual app: no validated Romanian SCOFF found; the developers' criteria require back-translation and validation (I-1). Item 3 uses stones |
| S13 | Positive screen does not block the app, turns off weight-loss goals and calorie targets | 09 Rule 4 | SECONDARY/C. Sound |
| S14 | Repeat screen every 3 months while numbers are on | 09 inputs table | APP CHOICE (no source; the 2024 SCOFF review warns it is not validated for future risk) |
| S15 | Floors 1,200 kcal (women) / 1,500 kcal (men) without medical supervision | 03 R36 (AHA 2013 [14], "C for using them as hard floors") | Ranges VERIFIED now (I-2), floors APP CHOICE. Supported further by NICE NG246's 800–1,200 kcal "low-energy diet" category (SECONDARY) |
| S16 | VLCD < 800 only under a doctor | AHA 2013 (opened); NICE NG246 | VERIFIED |
| S17 | No deficit for <18, pregnancy/breastfeeding, BMI<18.5, ED current/past, low energy availability | 03 hard stops; 09 R16 | SECONDARY/C, consistent across sources. Sound |
| S18 | Rapid-loss alert: >~1% body weight per week, sustained | 03 Rule 10 (">1%/week for 3 consecutive weeks"; Helms review [17]) | APP CHOICE built on B evidence (athletes). Not tested in people with obesity, whose first weeks often exceed 1%/week (water and glycogen); 03 Rule 10's action is "raise intake ~10%", while 0003 pauses deficit advice and hides numbers (stricter) |
| S19 | Hide-numbers mode, permanent option | 09 R15 | C. Sound |
| S20 | Pregnancy: folate 600 µg DFE, iodine 200 µg, energy +70/+260/+500 | EFSA 2017 DRV summary (p-efsa-eu-law) | VERIFIED |
| S21 | Folic acid 400 µg/day around conception | 04 V10 [47] Cochrane (RR 0.31), WHO [50]; national timing "not retrieved" | VERIFIED effect (Cochrane abstract); timing advice UNRESEARCHED for Romania |
| S22 | Caffeine ≤200 mg/day in pregnancy | EFSA topic page opened (04 [27]); opinion PDF not opened | VERIFIED (official page) |
| S23 | No alcohol; no liver; listeria-risk foods; raw meat/fish | WHO Europe 2026 FASD sheet [56] (secondary host); EFSA vitamin A UL [8]; Khsim 2022 umbrella review [52]; toxoplasma [53] | SECONDARY/VERIFIED mix. Sound content |
| S24 | Fish limited to low-mercury kinds | 04 L5 [28]; 04 Unverified: "High-mercury species list for Europe ... not retrieved" | **UNRESEARCHED list.** Search now: European Commission says high-mercury fish consumption "should be limited" and advice "should typically be refined at national level"; EFSA names shark, swordfish, bigeye and bluefin tuna; most national authorities advise 1–2 portions/week of higher-mercury-limit species (search summaries of food.ec.europa.eu and efsa.europa.eu). The Romanian national advice (ANSVSA) was not found. *Update 2026-12-17:* list sourced in research/verification/v6-low-mercury-fish.md and applied in the engine (`lowMercuryFishTaxa`); independent review the same day refused mussels and cockles (EU 0.3 placement of bivalves not clear) and mixed dishes naming fish; ANSVSA still not found |
| S25 | Older adults: protein 1.0–1.2, ≥1.2 active, 1.2–1.5 ill, CKD exception | PROT-AGE (PMID 23867520) | VERIFIED (abstract re-opened now: wording matches, incl. "eGFR <30 ... not on dialysis") |
| S26 | Older adults: offer ≥1.6 L (women) / 2.0 L (men) of drinks | 08 R5; ESPEN guideline text "not read"; Beck 2021 reproduces it | SECONDARY (Beck 2021 table and search summary). README §9.2 item 11 calls these "a derivation (80% of total water), not EFSA AIs": that is true for EFSA, but ESPEN itself states the 1.6/2.0 L drinks figures as a grade B recommendation, so the source label should be ESPEN, not "derivation" |
| S27 | GDPR Art. 9 explicit consent, separate switches | 09 R21; GDPR text unopened (EUR-Lex blocked) | SECONDARY (law not read; content uncontroversial) |
| S28 | Data "hosted in the EU" on Firebase | 0009 | **CONTRADICTED in part (I-11).** Firestore can be pinned to eur3/europe-west, but Firebase's privacy page says "The Firebase Authentication service is run only from US data centers" and "Firebase Authentication processes data exclusively in the United States". Most other Firebase services are "global" |
| S29 | Encrypted in transit and at rest; per-user security rules | 0009 | Firestore default encryption: not re-checked here (belongs to the 0009 audit) |
| S30 | One-tap deletion and export | Design | APP CHOICE. Firebase privacy page (opened via summary): Auth data is removed "from live and backup systems within 180 days after deletion is initiated" (search summary). The deletion copy should not promise instant erasure everywhere |
| S31 | Conflict order: safety/ED/vulnerable > clinician > conditions/medicines > life stage > goals > preferences | gaps §2 resolutions; design | APP CHOICE. **Internal clash (see Conflicts)** |
| S32 | Ambiguous rules fail the build | 0004 | Design. Sound |
| S33 | No Romanian ED helpline verified; GP or ED service suggested | 11 section M (search summaries only) | UNRESEARCHED at source (must be called by a person; recorded in README) |

### Investigations
- **I-1 (SCOFF wording and translation), I-2 (floors), I-7 (private use), I-8 (symptom checkers)**: see 0002 above. They apply directly to parts 1 and 4.
- **I-11. Firebase data location (opened, https://firebase.google.com/support/privacy, 2026-12-16):** "The Firebase Authentication service is run only from US data centers." / "Firebase Authentication processes data exclusively in the United States." / "The majority of Firebase services run on global Google infrastructure." / "Firebase may process and store your data anywhere Google or its agents maintain facilities." Google relies on the EU–US Data Privacy Framework for transfers. Firestore locations page (opened): eur3 keeps read-write replicas in Belgium and the Netherlands, with a witness in Finland. **Effect:** health records can stay in the EU (Firestore eur3), but the account identity (email, IP, sign-in data) is processed in the US. For a private build this is acceptable; it must be recorded honestly and kept out of health data (no health fields in Auth custom claims or display name).
- **I-12. 112.** See S7.
- **I-13. Fish and mercury.** See S24. The EU text explicitly leaves portion advice to national authorities, so Romanian advice is the missing source.
- **I-14. Rule 11 reform.** Search results (Oct 2026 stakeholder position papers, RAPS, Osborne Clarke): COM(2025) 1023 not adopted; current Rule 11 "remains in full effect" (search only).

### Missed options / outdated
- **Calorie floors:** cite NICE NG246 (2025/2026) alongside AHA 2013; consider scaling the floor down for small, sedentary older women (1,200 kcal may exceed their maintenance needs, in which case "no deficit" is the right message, not a floor), and expressing the floor as max(1,200/1,500, a share of estimated needs). Grade C either way.
- **Rapid-loss alert:** ignore the first 2–4 weeks of a new deficit (water and glycogen) and use the smoothed trend over 3 weeks, as 03 Rule 10 already does; otherwise the alert fires for many people with obesity on a normal plan and hides their numbers.
- **SCOFF alternatives:** for the Romanian UI, look for a validated Romanian ED screener before choosing. EAT-26 has been used in Romanian adolescents (search summary of a Nutrients 2025 study; validation not checked). Until one is found: English SCOFF with the stone item given as "about 6.35 kg (one stone)", and a Romanian translation **labelled unvalidated**, with the result used only as a gate (which is what Nouri does), never reported as a finding.
- **Differential display:** show the possible causes unranked, or ranked only by "which to rule out first", never as percentages. This follows the low diagnostic accuracy in I-8.

### Conflicts
1. **Part 7 order vs "without medical supervision" (part 4.2) and the clinician-target layer.** Part 7 puts ED protection and vulnerable-group hard rules (level 1) above clinician targets (level 2). But part 4.2 itself allows going below the floors "with medical supervision", and real clinician plans can conflict with the level-1 rules: a dietitian's weight-restoration meal plan in ED recovery needs numbers that level 1 forces off; a paediatric obesity team (AAP 2023, 09 [71]) may set an intake for a 16–17-year-old; a gestational-diabetes carbohydrate plan restricts intake in pregnancy. As written, Nouri would override the treating clinician. Fix: split level 1 into **1a absolute** (red flags, food-safety hard rules, no medicine changes) and **1b protective defaults** (floors, numbers off, no deficit) that a clinician-set value entered by the user can override, logged and shown as "set by your clinician".
2. **Part 4.1 vs 4.3 vs 0002 Q3** on what a positive SCOFF does to numbers ("offers" vs "automatic" vs "forced off"), and part 4.3's stale "open sub-question".
3. **Part 4.1 "exact published wording" vs 0002 Q10 bilingual** (I-1).
4. **Part 6 "hosted in the EU" vs Firebase Auth (US-only)** (I-11); also 0009 says the same.
5. **Part 6 "language model over a person's logs on the server" vs Strava terms** (I-10), via 0002 Q17.
6. **Part 5 older adults "vitamin D ... for bones"** vs 0002 Q7 "inform, don't dose": consistent if worded as information.

### Verdict: SOUND WITH FIXES
1. Part 1: add the symptom-checker evidence (I-8) to the "Why" and require that possible causes are shown unranked, with no likelihood numbers. Record that Rule 11 reform is still a proposal (re-check before publication).
2. Part 2: replace "112 unverified" with the European Commission/ANCOM confirmation (secondary); keep the rule that chest pain and other uncited red flags get a guideline source before release.
3. Part 4.1: replace "exact published wording" with "the English SCOFF as published (stone item shown with kg); in Romanian, a careful translation marked unvalidated until a validated version is found; used only as a gate, never as a diagnosis". Make the positive-screen action identical to 0002 Q3 (numbers forced off). State that a negative screen is not reassurance in anyone (not only men and BED), per the SCOFF authors. Label the 3-month repeat an app choice.
4. Part 4.2: cite AHA 2013 (opened) and NICE NG246; label the floors an app choice; add the small-older-woman caveat.
5. Part 4.3: delete the stale open sub-question (answered in 0002).
6. Part 4.4: define "sustained" as a smoothed trend over 3 weeks, skip the first 2–4 weeks of a new deficit.
7. Part 5: low-mercury fish needs a sourced species list (EFSA/Commission species plus Romanian national advice) before the rule ships; relabel the 1.6/2.0 L drinks figures as ESPEN (grade B, via Beck 2021) rather than an EFSA derivation; add national folic-acid timing as an open item.
8. Part 6: say "health data stored in the EU (Firestore eur3); sign-in identity processed in the US by Firebase Authentication (Google, EU–US Data Privacy Framework)"; keep health data out of Auth; deletion copy should reflect Google's up-to-180-day backup purge.
9. Part 7: split level 1 into absolute rules and protective defaults that a clinician-set value can override (Conflict 1).

### Sources
- Firebase privacy and security https://firebase.google.com/support/privacy (opened 2026-12-16); Firestore locations https://firebase.google.com/docs/firestore/locations (opened 2026-12-16)
- European Commission 112 list and ANCOM/112.ro (search summaries): https://www.ancom.ro/en/112_4519 ; https://digital-strategy.ec.europa.eu/en/node/182/printable/pdf
- Jensen et al. 2013, PMC5819889 (opened); NICE NG246 (search only)
- PROT-AGE, Bauer 2013, PMID 23867520, https://doi.org/10.1016/j.jamda.2013.05.021 (abstract opened)
- Beck et al. 2021 (ESPEN reproduction), PMC8470893, https://doi.org/10.3390/nu13093142 (search summary of the table); ESPEN Volkert 2022, PMID 35306388 (not opened; host blocked)
- EFSA and European Commission mercury pages: https://www.efsa.europa.eu/en/news/fish-and-seafood-consumption-eu-awareness-dietary-advice-mercury ; https://food.ec.europa.eu/food-safety/chemical-safety/contaminants/catalogue/mercury_en (search only)
- SCOFF review PMC11039549 (opened); Wallace 2022 and Riboli-Sasco 2023 (abstracts opened)
- Rule 11 reform status: https://www.cocir.org/position/targeted-revision-of-eu-mdr-rule-11-for-medical-device-software/ ; https://www.osborneclarke.com/insights/revised-eu-medtech-regulations-proposal-sharpens-software-and-cybersecurity-rules-digital (search only)
- Internal: research/README.md §3, §6, §8, §9.2; areas 02, 03, 04, 07, 08, 09, 11; gaps-and-crosscutting.md §1, §2.2; verification/v6-legal-licences.md C2–C4, E5; verification/p-efsa-eu-law.md L13–L15.

---

## Before publishing (both records)
- SCOFF reuse permission (BMJ or the authors; v6 found no licence) and a validated Romanian version.
- MDR: switch off or certify possible-cause features (Rule 11, re-check the reform's status).
- GDPR: DPIA; Daniel becomes controller for any other user; Firebase Auth US processing in the privacy notice.
- Orthodox calendar source reuse terms.
- Strava API terms (applies already to the private build if Strava data reaches the LLM; verified 2026-12-16, Policy s. 5.3).
- Human clinician review of red-flag wording; Romanian helplines called and checked by a person.

## Primary check (2026-12-16)

Scope: I-10 / P24 (Strava, Garmin). Read normally with curl; no crawling.

- **Strava API Agreement** (https://www.strava.com/legal/api, opened 2026-12-16): "API Agreement (2026) / Effective Date: June 1, 2026". It incorporates the API Policy: "The Policy is incorporated by reference into, and forms part of, this Agreement." Contact route for unclear uses (s. 2.2): "If you are unsure if a certain use of the Strava API Materials is permitted ... please contact us at developers@strava.com". The Agreement text itself has no AI clause; it is in the Policy.
- **Strava API Policy** (https://www.strava.com/legal/api_policy, opened 2026-12-16), "Effective Date: June 1, 2026":
  - s. 5.3 "No AI/ML Training, Fine-Tuning, Grounding, Evaluation, Embedding, or Retrieval-Augmented Generation": "You may not use the Strava API Materials or Strava Data, directly or indirectly, in connection with the development, training, evaluation, or operation of any AI Application." It extends to "Any data derived from, aggregated from, anonymized from, or generated using Strava Data" and to "ingestion into a context window or working memory". Only exception: "This prohibition does not extend to use of the Strava MCP".
  - s. 3.5 Strava MCP: "the sole authorized first-party agent-mediated interface"; subscribers "may bring their own AI Application to interact with their own data through the Strava MCP", but it "may not be used to enable ... any commercial or third-party access ... outside the developer's own personal use."
  - s. 5.4: no processing "for the purposes of analytics, analyses, customer insight generation" and "You may not combine Strava Data with other customer data for these or any other purposes."
  - s. 5.5: no storage of Strava Data or derived data "in any Persistent Index"; s. 6.2: "You may not retain Strava Data in your cache for longer than seven (7) days."
  - s. 3.3 tiers: Standard Tier "limited to 10 registered Strava users (generally intended for hobbyists, side projects, and early development)"; "Standard Tier Applications are subject to subscription requirements ... including a requirement that the developer or specified end users maintain an active Strava subscription."
  - s. 3.6 approval: "Admission to the Strava Developer Program is at Strava's discretion and is not guaranteed. Strava does not commit to a fixed review-time service-level agreement".
  - s. 4.4: Garmin-sourced data shown via Strava needs "attribution to Garmin".
  - "AI Application" is not defined in either page as extracted (it is capitalised, so the definition is presumably in the Service Terms, not opened). A per-user LLM coach that reads Strava activities is, on the plain words, "operation of [an] AI Application" with "ingestion into a context window".
- **Server requirement (Strava):** neither legal page states it. The OAuth/client-secret point rests on developers.strava.com, which is a different host and was refused by the proxy (HTTP 403, not allowed). Stays SECONDARY. The Policy adds a related bar (s. 5.16): no "pass-through proxy" and no re-use of "API Tokens or authentication credentials across multiple servers, services, applications, or end users".
- **Garmin:** developers.garmin.com (as allowed) returned HTTP 502 "connect_unreachable" twice (30 s apart). The programme pages live on developer.garmin.com (singular), which is not on the allowed list. **Nothing opened; all Garmin claims stay SECONDARY.**

Result for I-10: **CONFIRMED and corrected** (effective date 2026-06-01, not 2024-11-11; prohibition covers operation and context-window use of Strava and derived data, not only training). Garmin and the Strava server/OAuth point **still unopened**.

## Review (2026-12-16): terms-integrations primary check

Independent re-check, pages re-opened with curl on 2026-12-16 (www.strava.com/legal/api and /legal/api_policy, both HTTP 200; no crawling).
- All Strava quotes in "Primary check (2026-12-16)" match the live pages word for word (ellipses drop only connecting words), and the section numbers (2.2, 3.3, 3.5, 3.6, 4.4, 5.3, 5.4, 5.5, 5.16, 6.2) are right. Both pages say "Effective Date: June 1, 2026". "AI Application" is indeed not defined in either page. The s. 5.3 carve-out reads in full "This prohibition does not extend to use of the Strava MCP, as discussed above in Section 3.5."
- Fixed in place: the s. 5.4 summary understated the bar. The page says "You may not combine Strava Data with other customer data for these or any other purposes", which covers any purpose, not only analytics.
- Server requirement and developer docs: both legal pages link "the Strava developer site" to developers.strava.com, which the proxy still refuses (HTTP 403). So the OAuth/client-secret point stays SECONDARY. Garmin: developers.garmin.com still returns HTTP 502 connect_unreachable (two tries, 30 s apart), and developer.garmin.com is refused (403). The Garmin claims (personal tier, paused approvals, server push endpoint) stay SECONDARY.
- Verdict: **CONFIRMED with one minor correction.** The Strava AI/ML bar, tiers, subscription requirement and approval status are primary-verified. The Strava server need and all Garmin points remain unopened.

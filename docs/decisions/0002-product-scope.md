# 0002. Product scope

- **Status:** Accepted (2026-12-15): all 17 research questions answered
- **Depends on:** research/README.md section 8 (17 open questions), and decisions 0003, 0005, 0009

## What we are deciding
What Nouri does first, for whom, and how deep it goes. The research synthesis lists 17 questions only Daniel can answer. Each is recorded here when answered.

## Principle: private first (Daniel, 2026-12-16)
Nouri is a **private application** for now. Licence or legal restrictions that only apply on publication (non-commercial or research-only datasets, share-alike, reuse permission, MDR) **do not block** the private build. Each one is still recorded in its decision under "before publishing", so a later publication starts from a clean list.

## Already settled by earlier decisions
| # (research §8) | Question | Answer | Where |
|---|---|---|---|
| 1 | Personal or published? | Personal for now; publishing later would trigger the MDR review | 0003 part 1 |
| 2 | How far into medicine? | All in for the private build (possible causes plus confirming tests; never a confirmed diagnosis or a dose change) | 0003 parts 1, 3 |
| 11 | Storage and AI | Local-first plus Firebase sync in the EU (server can read); language model for conversation, rule engine for every number; separate consent for the model provider | 0009, 0003 part 6, 0005 |
| 14 | Verification sprint | Running: research/verification/ and new areas 10–11 | TASK.md |
| 16 | Groups not yet researched | Being researched in the verification sprint (areas 10–11). Until a group is covered, Nouri gives that group no specific advice | TASK.md |

## Answered 2026-12-15 (batch 1)
| # | Question | Answer |
|---|---|---|
| 3 | Numbers by default? | **Chosen at onboarding**: one clear question ("Do you want to see calories and nutrient numbers?") with a short explanation. Forced off for under-18s, a positive SCOFF or an eating-disorder history (0003 part 4). Can be changed in settings at any time. |
| 4 | Minimum age | **16+**, matching Romania's age of digital consent under GDPR. 16–17-year-olds get growth-focused advice, no deficits and numbers hidden (0003 part 5). Under 16: not allowed. |
| 8 | Regions at launch | **Romania first, EU-ready**: Romanian foods, prices and medicine brand names; EFSA reference values, so other EU countries are a data addition later, not a rewrite. |
| 10 | Language | **Romanian and English from day one.** All text, rules and messages are bilingual. |

## Answered 2026-12-15 (batch 2)
| # | Question | Answer |
|---|---|---|
| 5 | Onboarding depth | **Keep Tier 0 as proposed** (about 2 minutes): birth date, sex, height and weight, country and city, goals, pregnancy status, eating pattern and fasting, allergies, a short conditions list, medicines (INN/ATC), clinician-set limits, SCOFF plus eating-disorder history, numbers on or off, activity level. Every screen says why it asks. Everything else is asked just in time (Tier 1) or is optional (Tier 2); see research/README.md §3. |
| 6 | Default protein cap | **2.0 g/kg by default; 2.2 g/kg for resistance-trained users in a deficit**; higher only if the user opts in. Kidney-disease and clinician limits always win (0003 part 7). |
| 7 | Vitamin D | **Inform, don't dose.** Nouri explains winter UVB at Romania's latitude and food sources, flags risk groups (65+, pregnancy, darker skin, little sun, vegans) to discuss with a doctor, and tailors advice if the user enters a 25(OH)D result. **Daniel's addition:** Nouri also states what official bodies recommend for winter (e.g. EFSA's intake value, the Endocrine Society 2024 position, Romanian guidance), with sources, without prescribing a personal dose. Never auto-prescribe; never exceed the EFSA upper limit (100 µg/day) in any statement. |
| 9 | Religious calendars | **Romanian Orthodox calendar, all strictness levels** (general, strict, monastic; fish and oil days), with nutrient checks during fasts and the INR-check prompt for vitamin K antagonists at the start and end of long fasts. Other calendars later. |

## Answered 2026-12-15 (batch 3)
| # | Question | Answer |
|---|---|---|
| 12 | Paid data | **Free now, paid if published.** Personal build: interaction rules hand-built from SmPCs and the research; FODMAP from published lists; prices estimated. Licences (interaction database, FODMAP, price data) revisited before any publication. |
| 13 | Clinical review | **Claude plus an independent AI reviewer now**: every rule is traced to its source and checked by a separate reviewer agent before it ships. **A human dietitian or doctor must review the rules and red-flag wording before any publication.** |
| 15 | Food cost | **Core feature, with estimated Romanian prices** per ingredient (no scraping), refined later. |
| 17 | Wearables | **Apple Health and Health Connect, Garmin, and Strava.** Order to set in design: the phone hubs first (they also bring data from other devices), then Garmin (needs developer programme approval) and Strava. Device calorie numbers are shown as rough ranges (research). |

All 17 questions from research §8 are answered. Next: the open questions in research/behaviour/README.md §7 (decision 0012).

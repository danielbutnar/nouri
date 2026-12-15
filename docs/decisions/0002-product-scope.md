# 0002. Product scope

- **Status:** In progress. Settled items are recorded below; the remaining questions are being taken in batches (2026-12-15).
- **Depends on:** research/README.md section 8 (17 open questions), and decisions 0003, 0005, 0009

## What we are deciding
What Nouri does first, for whom, and how deep it goes. The research synthesis lists 17 questions only Daniel can answer. Each is recorded here when answered.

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

## Still to answer
5 onboarding depth (Tier 0 list) · 6 default protein cap · 7 vitamin D stance · 9 religious calendars · 12 paid data · 13 clinical review · 15 price-aware recipes · 17 wearables

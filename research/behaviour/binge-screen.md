# Which binge-eating screen Nouri uses

> **Superseded in part, 2026-12-17.** This file's "Decision: BEDS-7" is replaced by phase 6b's reconciled decision: Nouri's own three DSM-5-based questions, one binge-eating gate for both phases (phase 6b's deficit block and phase 8's counted sweets, sweet-drink and fast-food goals), the BEDS-7 out on licence (anything the app shows is compiled into the public Pages bundle, so the private store does not keep permission-bound item text away from friends; the form is © Shire, now Takeda, with no terms found). See research/behaviour/conditions/binge-screen.md "Reconciled decision" (phase 6b, branch `claude/phase-6b-conditions`, commit de42f9f). Phase 6b adopted three tightenings from this file (purging, when the questions are asked, R2). Everything below is kept as the record of how the BEDS-7 was weighed; the lines that stated the choice are struck through and dated.

Scope: choosing the binge-eating screen that `gaps.md` S1 asks for ("BEDS-7 or equivalent") and that `habits.md` needs before the sweets, sweet-drink and fast-food goals can ship ("The binge-eating screen does not exist yet"). This file compares the candidates from primary sources, decides which one Nouri uses, and says exactly what is still open. It does not redo the binge-eating pathway (gaps S1; conditions/README §3.6) or the gate rows (habits.md "Who gets what").

This file builds on, and does not redo:
- `gaps.md` S1 (screen and BED pathway), P5 (ADHD), E1 (screen validation in Romanian), [G1] prevalence, [G2] primary-care review, [G10] BEDS-7 in 42 countries.
- `habits.md` "Safety and the eating-disorder gate", [100] (BEDS-7).
- `conditions/README.md` §3.6 (binge eating, "food addiction" words), D7 (lapses), "Safety screens are always the union".
- Decisions 0002 ("Principle: private first"), 0003 part 4.1 (SCOFF wording and translation rule; screens are gates, never scores shown), 0003 part 7 (strictest wins), 0012, 0015 (wave 1 binge eating "once the screen is chosen").

Every source was found through PubMed on 2026-12-16 unless marked "web". Each reference says what was opened: abstract, full text or search snippet only. The exact supporting sentences are in "Key quotes".

**Evidence grades** (as in habits.md). **A** = consistent meta-analysis or RCT evidence for the outcome. **B** = some RCT evidence, strong observational evidence, or one interview-referenced accuracy study. **C** = weak, indirect, lab-only, expert opinion or a Nouri design choice. For a screen, "accuracy" always means against a clinical interview; agreement with another questionnaire is not accuracy and is graded C.

Citations: plain numbers [1]–[28] are this file's References. "gaps [G10]" is reference G10 in gaps.md; "habits [100]" is reference 100 in habits.md.

---

## Summary (one screen)

1. ~~**Decision: Nouri uses the BEDS-7** (7-item Binge-Eating Disorder Screener; Herman 2016) [1], **asked and scored exactly as published**, in English as published and in Romanian as a careful translation marked unvalidated, the same rule 0003 part 4.1 set for the SCOFF.~~ *(Superseded 2026-12-17 by phase 6b's reconciled decision: Nouri's own three DSM-5-based questions, one gate for both phases, BEDS-7 out on licence; see the note at the top.)* **Nothing waits on Daniel.**
2. **Why the BEDS-7.** In Nouri the screen is a gate whose harm is a *miss*: a person with binge-eating disorder (BED) getting a counted "stop sweets" goal. The BEDS-7 was built to minimise misses and missed none: 16 of 16 people with BED by clinical interview screened positive (sensitivity 100%; 95% CI about 81–100%, our calculation) [1]. A 2026 systematic review found it is still "the only brief screening tool with established diagnostic accuracy to identify BED in adults" [4]. **B** (one small interview study, industry-funded).
3. **Its weakness is specificity:** 29 of 75 people without BED screened negative (38.7%; 95% CI about 29–50%, our calculation) in a sample that over-recruited people with binge-like eating [1]. Most positives will not have BED. In Nouri a false positive costs the *counted* sweets or fast-food goal, which becomes the add-and-swap form; the app, the goal and every other feature stay. That is an acceptable price for a gate that 0003 lets Nouri tighten but never loosen. **C** (design judgement).
4. **The alternatives are worse for this job.** The Binge Eating Scale is 16 multi-statement items with sensitivity 0.51–0.98 at its usual cut-off of 17 (4 of the 6 BES studies in the review optimised sensitivity at that cut-off) [4]. The QEWP-5 is free but missed about half of BED cases in both interview studies (sensitivity 0.41 and 0.49) [13, 14]. The EDE-Q is 28 items and its binge item agrees poorly with interview [4, 16]. The newer BED-Q (9 items, sensitivity 0.91, specificity 0.81, freely available) has one study, in older adults with type 2 diabetes, and its published numbers do not reconcile (see Unverified) [6]. It is the named fallback.
5. **Licence.** The BEDS-7 form carries "©2014 Shire US Inc." (search snippet of the published supplement; Shire is now part of Takeda); no terms of use were found, and one research group reports asking the authors before translating it [24]. ~~Under 0002 "private first", reuse permission is a publication-only limit: it does not block the private build. So the **item text lives in the private store, never in the public repo**; the engine holds only item ids and the scoring rule. "Before publishing": ask the copyright holder for the English text and the Romanian translation (listed under 0002, not on Daniel now; directions: licence clean-up only before publication).~~ *(2026-12-17: superseded by phase 6b's reconciled decision: the private store does not keep item text out of the public Pages bundle, and no BEDS-7, BES or QEWP-5 wording goes in the repo, the private store or the bundle; see the note at the top.)*
6. **No validated Romanian version of any candidate exists.** PubMed (2026-12-16): no Romanian BEDS-7, BES, QEWP-5, EDE-Q or BED-Q validation. The 42-country BEDS-7 study planned Romania but dropped it for lack of timely ethics approval [3]. **C** for the Romanian version's accuracy (unknown, not known to be lower).
7. **One Nouri tightening, outside the BEDS-7 result.** The published algorithm turns a screen *negative* when the person reports making themselves vomit "often" or "always" (that points to bulimia, not BED) [1]. Nouri keeps the BEDS-7 result as published but treats any vomiting answer other than "never or rarely" as a positive eating-disorder answer in its own right (same branch as a positive SCOFF). This only tightens (0003 part 7). **C.**
8. **Screens are gates, never diagnoses (0003).** The result is stored as positive, negative or declined with a date; the answers and any score are never stored or shown; no wording says or implies "you have BED".
9. **What this unblocks:** the phase 6 readiness blocker "binge-eating screen chosen" (gaps S1) is met. Still open before release: the screen built in both languages (habits.md, 0003 part 2.3), the Romanian translation pair recorded in `knowledge/`, and the helplines (directions "Waiting on Daniel" #3, for 0015 wave 1).

---

## The problem, precisely

**What the screen is for.** It decides one branch of the eating-disorder gate: whether a person who chooses a sweets, sweet-drink or fast-food goal, a weight goal, or who reports ADHD or repeated loss of control, gets counting and food-distance features or the binge-eating pathway (gaps S1; habits.md "Who gets what"; conditions/README §3.6). Its errors are not symmetric:
- **A miss (false negative)** gives a person with BED a counted reduction goal, a "stop one item" step or a food-distance step. Restriction and banned foods drive the restrict → binge loop (gaps S1 [G8]; 03 [38], [39]). This is the harm 0003 exists to prevent.
- **A false alarm (false positive)** gives the add-and-swap form of the goal and a kind "talk to your GP" offer. Nothing is blocked; the person can re-screen at 3 months (gaps S1).

So the screen must be **sensitive first**, short (onboarding target about 90 s, behaviour/01 S11), usable on a phone without a clinician, and translatable to Romanian under the 0003 part 4.1 rule.

**How common BED is in the people who will take it.** By interview, 14% of adults seeking obesity treatment (gaps [G1]); 1.4% in a Rio de Janeiro household survey [25]; 0.6–1.8% of women and 0.3–0.7% of men worldwide (cited in [3]). Nouri's users who pick a weight or sweets goal sit between these. The prevalence sets how many positives are true: with sensitivity 100% and specificity 38.7%, at 14% prevalence about 21% of positives would have BED (our calculation; C, because specificity in Nouri's users is unknown).

**How many people would screen positive.** Herman's sample is not a guide (over-recruited). In about 73,800 online adults in 42 countries (73,767 analysed of 82,243 who took the survey), 32% reported any episode of excessive overeating in the last 3 months and 19% said they were distressed about it [3]. A BEDS-7 positive needs both, so at most about **1 in 5** community adults could screen positive (an upper bound from item frequencies; C). Other BEDS-7 surveys report 21–31% "positive" (21.2% [24], 28.4% [26], about 31% [27]) with varying scoring rules (the Bahrain study summed a 0–3 score instead of the published algorithm [24]); they are prevalence of symptoms, not of BED.

---

## Candidates

Accuracy is against a clinical interview unless the row says otherwise. Sens = sensitivity, spec = specificity.

| Instrument | Length | Accuracy for BED (population) | Grade | Licence and terms found | Romanian | Fit for Nouri |
|---|---|---|---|---|---|---|
| **BEDS-7** (Herman 2016) [1] | 7 items: 2 yes/no, 5 frequency (never or rarely / sometimes / often / always); about 1 minute (C) | Sens 100% (16/16), spec 38.7% (29/75); semi-structured SCID-based interview by PhD psychologists; 97 enrolled US adults, BMI ≥19, people likely to have BED over-recruited; 91 analysed [1]. Review extraction: spec 0.34–0.48 by BMI range [4]. Factor structure and reliability (α 0.90–0.94 across languages) held across 26 languages and 42 countries, but that study "lacks criterion validity data" [3] (its abstract's "moderate criterion validity" means correlations with depression and anxiety items, not an interview) | **B** sens (one small study, wide CI, Shire-funded); **C** spec in Nouri's users | Form: "©2014 Shire US Inc." (web snippet of the published supplement); article © Physicians Postgraduate Press. No terms of use found (hosts with the form were unreachable 2026-12-16). Bahrain study: "Permission was obtained from the original authors… for its translation" [24] | None. Spanish (Chile) adaptation exists [22]; Romania dropped from the 42-country study [3] | **Chosen.** Short, built for primary care, designed to miss nobody |
| **BED-Q** (Linnet 2026) [6] | 9 items (7 frequency items scored 0–5, a compensatory item, a distress item) | At ≥12: sens 0.91, spec 0.81; at ≥8: sens 0.96, spec 0.70. SCID-I modified to DSM-5, mostly by phone (321 of 364), n = 364 Danish adults with type 2 diabetes, 42 with BED, mean age 58 [6] | **B−** (one study, developers, narrow population; figures do not reconcile, see Unverified) | "The BED-Q is freely available and is included as Supplementary Material" [6]; article CC BY | None | **Fallback** if the BEDS-7 licence is refused before publication, or if BED-Q is replicated in general adults |
| **Binge Eating Scale (BES)** (Gormally 1982) [7] | 16 items, each a choice between 3–4 statements | At 17: sens 0.51–0.98, spec 0.48–0.77; at 15: 0.72–0.82 / 0.67–0.69; 6 studies, n = 178–1,133, adults in obesity or bariatric treatment [4]. Examples: 84.8% / 74.6% (n = 344) [8]; 97.8% / 47.7% (n = 178, women) [9]; correctly classified 78% of those with BED (n = 473, bariatric) [10]; lifetime BED 50.8% / 74.7% [11] | **B** (several interview studies, inconsistent) | Article © 1982 Pergamon Press (now Elsevier; web snippet). No public-domain statement or terms found | None (Malay, Portuguese, Turkish, Chinese exist) | Too long for onboarding; inconsistent sensitivity; licence unclear |
| **QEWP-5** (Yanovski 2015) [12] | Multi-page, branching (item count not checked) | Sens 0.41, spec 0.90 (n = 2,297 Brazilian general population; all screen-positives and a subset of screen-negatives interviewed with the SCID by phone) [14]; sens 0.49, spec 0.93 (n = 604 Italian adults seeking obesity treatment, EDE interview) [13] | **B** (two interview studies, both low sensitivity) | "may be used by investigators and clinicians without cost"; adaptation or translation needs permission from Dr Marsha Marcus [12] | None | Misses about half of BED: wrong for a gate whose harm is a miss |
| **EDE-Q 6.0** (binge items or global score) | 28 items | BED: sens 0.40–0.87, spec 0.62–1.0 (7 studies) [4]; agreement with interview on objective binge episodes κ = 0.19 (Greek adolescents) [15]; Eating Concern subscale 87% / 100% in 15 BED vs 26 controls [16] | **B** (variable) | CREDO, Oxford: copyright; "freely available for non-commercial research use only and no permission need to be sought"; commercial use by licence (web snippet) | Used in Romania without a reported validation (0003 4.1; [23]) | 28 items breaks the onboarding target; the binge item agrees poorly with interview |
| **SCOFF** (already in Nouri, 0003) | 5 yes/no | Not a BED screen: sens for EDE-Q-defined BED 69.6% (veterans in primary care) [17]; 0003: "weaker in binge-eating disorder" | B (for BN/AN), weak for BED | Decided in 0003 | Unvalidated translation (0003) | Stays as the general gate; does not replace a BED screen |
| **Screen for Disordered Eating (SDE)** (Maguen 2018) [17] | 5 yes/no | 87.2% of BED cases defined by the **EDE-Q**, not an interview; better specificity than the EDS-PC (figure not in the abstract); primary care (the veteran setting is not stated in the abstract) [17] | **C** for BED accuracy (questionnaire reference) | Not checked | None | Reference standard is a questionnaire; not validated in people with higher weight [4] |
| **InsideOut Institute Screener** (Bryant 2021) [18] | 6 items, digital | Any probable ED (EDE-Q ≥2.3 plus behaviours): sens 82.8%, spec 89.7%; not BED-specific; no interview [18] | **C** | Not checked (host unreachable) | None | Targets any ED, not BED; no interview reference |
| **LOC / binge-eating screener** (Manasse 2021) [19] | Short (count not in abstract) | Full-threshold binge eating: sens 75.2%, spec 74.1%; interview; n = 364 treatment-seeking adults with overweight or obesity; men more often misclassified [19] | **B−** (one study) | Not checked | None | Misses 1 in 4 |
| **Eating Disorder Diagnostic Scale** (Stice 2000) [20] | 22 items (DSM-IV version) | Diagnoses agreed with interview, mean κ = 0.83 (n = 367 women) [20]; DSM-5 version not checked | **B** (DSM-IV) | Not checked | None | Longer; diagnostic in design; DSM-5 version not reviewed |
| **ED-15** (Tatham 2015) [21] | 15 items | No interview accuracy; a session-by-session change measure, "not proposed as an alternative to existing measures" [21] | n/a | Not checked | None | Not a screen |
| **Adolescent tools** (ADO-BED, CBBEQ) | 10 items / short | ADO-BED: high risk 83.3% vs low risk 4% (n = 94, 12–18 with obesity) [28]; first two questions alone sens 1.0 / spec 0.27 [4]; CBBEQ sens 1.0 / spec 0.93 at cut-point 8 (n = 70) [4] | B− | Not checked | None | Out of scope: under-18s already get no counted goal (habits.md) |
| **2-item "SCOFF-style" BED screens** | 2 | None found with interview accuracy for BED in adults. SCOFF item 2 alone, or the SDE's two binge items alone, are parts of validated tools, not validated tools | — | — | — | Rejected: taking items out of a validated tool changes its accuracy (0003 4.1) |

---

## Recommendation

### R1. ~~Use the BEDS-7, asked and scored exactly as published~~

*Superseded 2026-12-17: the screen is Nouri's own three DSM-5-based questions (see the note at the top). R1 is kept as the record of the comparison.*

**What.** The 7 published items in the published order and response options; positive by the published algorithm and nothing else. From Herman's Table 4 [1]: positive when item 1 (episodes of excessive overeating in the last 3 months) = yes, **and** item 2 (distress about them) = yes, **and** items 3–6 (felt no control; kept eating when not hungry; embarrassed by the amount; disgusted or guilty afterwards) are each "sometimes", "often" or "always", **and** item 7 (made yourself vomit to control weight or shape) is "never or rarely" or "sometimes". Every other answer pattern is negative. The published form's instruction reads "If the response to Q2 is 'Yes' and a shaded box is checked for each of the items Q3 through Q7, the screening result is positive" (web snippet).

**Why it fits Nouri.** It is the only brief adult BED screen with interview-referenced accuracy [4], it was designed for non-specialists ("for further evaluation or referral") [1], and its design choice ("item 1 and item 3 (distress) were included to maintain maximum sensitivity") matches a gate whose harm is a miss [1]. Its factor structure held across 26 languages [3], which supports a translation keeping its meaning; it does not show accuracy in any language other than English.

**Grade.** **B** for sensitivity (one interview study; 16 BED cases; Shire-funded). **C** for specificity and positive rate in Nouri's users, and for the Romanian version.

**Wording around it (C, from 0003 and gaps S1).** Introduce it as questions "about eating that sometimes feels out of control", never as a test for a disorder. After a positive: the gaps S1 message ("Some of your answers suggest eating sometimes feels out of control. That's common and very treatable…"), never "you may have BED"; no score, no item feedback. After a negative: nothing that reassures ("You're fine") (0003 4.1: a negative screen is never full reassurance).

### R2. Do not relax the positive branch for low specificity

habits.md left open "Whether to relax that for a low-specificity screen". **Decided: no.** A positive BEDS-7 removes the counted sweets and fast-food goal and gives the add-and-swap form, as habits.md and the phase 8 design already say. Reasons: 0003 can be tightened, never loosened; the cost of a false positive is small (no feature outside counting is lost); the 3-month re-screen (gaps S1) lets a person whose eating has settled move to the counted goal. **C.**

### R3. Vomiting answers are an eating-disorder answer in their own right

Item 7 "often" or "always" makes the BEDS-7 negative by design (it points away from BED and toward bulimia) [1]. Nouri keeps that result as published but, separately, treats item 7 above "never or rarely" as a **positive eating-disorder answer** (the positive-SCOFF branch: numbers off, no deficit, suggest GP; 0003 4.1–4.3). This does not change the BEDS-7's own result, so its published accuracy still applies; it only adds protection (0003 part 7). **C.**

### R4. Romanian: translate under the SCOFF rule, mark unvalidated

Forward translation by one bilingual person, blind back-translation by a second, reconciliation against the English; both translators recorded in `knowledge/` (0003 4.1, applied unchanged). Marked unvalidated in the app's data. Scoring identical in both languages. Revisit when a Romanian validation of any BED screen appears (search PubMed before any release beyond the private build), and through gaps E1 (screen validation against a remote clinical interview with a clinical partner). **C.**

### R5. ~~Licence handling (decided from 0002, nothing for Daniel now)~~ *(2026-12-17: superseded by phase 6b's reconciled decision: the private store does not keep item text out of the public Pages bundle, and no BEDS-7, BES or QEWP-5 wording goes in the repo, the private store or the bundle; see the note at the top.)*

- ~~Item text (English and Romanian) lives in the **private store**, fetched at build time, never in the public repo (0002 audit answer C: "licensed text"). The engine and tests use item ids, response enums and the scoring rule only.~~ *(2026-12-17: superseded by phase 6b's reconciled decision: the private store does not keep item text out of the public Pages bundle, and no BEDS-7, BES or QEWP-5 wording goes in the repo, the private store or the bundle; see the note at the top.)*
- ~~Recorded under 0002 "before publishing": permission from the BEDS-7 copyright holder (Shire, now Takeda) for the English form and the Romanian translation. If refused, switch to the BED-Q (freely available [6]) after checking its English wording and re-reading its accuracy.~~ *(2026-12-17: superseded by phase 6b's reconciled decision: the private store does not keep item text out of the public Pages bundle, and no BEDS-7, BES or QEWP-5 wording goes in the repo, the private store or the bundle; see the note at the top.)*

### R6. Store and show (0003, unchanged)

Store `positive | negative | declined` with the date; never the answers, never a score. Never shown as a result. Declining is allowed, asks no reason, and gives the swap-first form (habits.md "Who gets what").

---

## How it plugs into habits.md and phase 6

**habits.md and the phase 8 design.**
- The engine already takes `BingeScreen {notAvailable, declined, negative, positive}`, and `cutDownShippable(kind, bingeScreenExists:)` is false for sweets, sweet drinks and fast food (phase-8-habits-design.md). Once the BEDS-7 is built in both languages *(2026-12-17: read "the screen"; the BEDS-7 is superseded, see the note at the top)*, the app passes the real result and `bingeScreenExists` becomes true. Nothing else in the gate table changes.
- A suggested engine shape, mirroring `profile/scoff.dart`: a pure `beds7Positive(Beds7Answers)` taking two booleans and five `Beds7Frequency {neverOrRarely, sometimes, often, always}` values, plus `beds7VomitingReported(answers)` for R3. Tests cover each algorithm row of Herman's Table 4, the item-7 "often/always → negative" edge, and the R3 tightening.
- Triggers (the union, all already in other files): choosing a sweets, sweet-drink or fast-food goal (habits.md); choosing a weight goal (gaps S1); ≥2 "lost control" tags in 14 days (gaps S1; habits.md "More fixed rules"); loss-of-control words in free text (phase 8 `lostControlIn`); self-reported ADHD or stimulant medicine (gaps P5; habits.md row "Stimulants for ADHD"); "food addiction" said (conditions/README §3.6); a drinking lapse with a binge (conditions/README D7). Re-screen at 3 months while a counted goal or weight goal is active (gaps S1).
- habits.md [100] and its "Choosing the instrument" paragraph are answered by this file (R1, R2).

**Phase 6 (condition approaches, `claude/phase-6-conditions`).**
- `readiness.dart` lists "binge-eating screen chosen (gaps S1)" as an external blocker for the binge-eating approach. ~~**Chosen: BEDS-7.**~~ *(2026-12-17: superseded; chosen: Nouri's own three questions, see the note at the top.)* The remaining blockers are the screen built in both languages and the helplines phoned (directions "Waiting on Daniel" #3).
- `screens.dart` (PHQ-2, GAD-2, AUDIT-C: "Scores are gates only… Romanian versions marked unvalidated") is the natural home for the BEDS-7 types if phase 6 merges first; otherwise `profile/` next to the SCOFF. Either way the type exposes `positive`, never a number. *(2026-12-17: the shared type is packages/engine/lib/src/profile/binge_screen.dart.)*
- "Safety screens are always the union" (conditions/README): the BEDS-7 adds to the SCOFF; neither replaces the other. A reported `Condition.bingeEating` already counts as positive without asking (habits.md; phase 6 `gates.dart`).

---

## What does NOT fit

| Idea | Why not | Grade |
|---|---|---|
| Using a subset of items, or changing the BEDS-7 cut-off "to improve specificity" | Changes the accuracy that justified the choice; 0003 4.1 forbids it for the SCOFF on the same reasoning | C |
| The QEWP-5 because it is free | Sensitivity 0.41 and 0.49 in the two interview studies [13, 14]: half of BED missed | B |
| The EDE-Q global score | 28 items; binge-episode reports agree poorly with interview (κ 0.19) [15]; review finds its binge utility "unclear" [4] | B |
| Relying on the SCOFF alone | Built for anorexia and bulimia; 69.6% for BED against EDE-Q [17]; 0003 says weaker in BED | B |
| Showing the result or a score, or saying "you may have BED" | 0003: gates, never diagnoses; gaps S1 ethical risks (stigma from false positives) | C |
| Asking only people who "look at risk" | BED occurs across weights; the triggers above are behaviours and choices, not body size | C |

---

## Unverified

- **The exact BEDS-7 item wording and response boxes.** Read from the 42-country paper's item table [3] and Herman's Table 4 [1] (via web fetch of PMC); the published Supplementary Appendix 1 (psychiatrist.com) and three reproductions of the form (Carelon, BC Pharmacy, TREDD) were unreachable from this session on 2026-12-16 (hosts not allowed). ~~Before building, the implementer must copy the wording from the published appendix into the private store and check the shaded boxes against Table 4.~~ *(2026-12-17: superseded by phase 6b's reconciled decision: the private store does not keep item text out of the public Pages bundle, and no BEDS-7, BES or QEWP-5 wording goes in the repo, the private store or the bundle; see the note at the top.)*
- **Whether the published form tells respondents to stop after item 1 = "no".** Not seen. Nouri shows all 7 items, which cannot change the published result.
- **BEDS-7 terms of use.** Only the "©2014 Shire US Inc." notice (search snippet) was seen; no permission policy found. The transfer of rights to Takeda follows Takeda's 2019 acquisition of Shire (general knowledge; not checked in a source).
- **Herman's numbers.** The abstract says 97 participants; Table 4 analyses 91 (16 + 75; footnote: "due to missing values on the pilot version of the BEDS"); the 2026 review extracts n = 80 and specificity 0.34–0.48 by BMI range [4], probably the higher-weight subgroup it is limited to. The confidence intervals here are our own Wilson calculations from 16/16 and 29/75 (rechecked in the fact-check: 80.6–100% and 28.5–50.0%).
- **BED-Q figures do not reconcile** [6]. Table 1 has 42 BED cases out of 364. In the cut-off table (Table 4) some sensitivities fit 42 cases (0.905 = 38/42, 0.857 = 36/42) but most do not (0.961, 0.948, 0.935, 0.922 and 0.818 fit 77 cases: 74, 73, 72, 71 and 63 of 77), and a PPV of 0.77 cannot follow from 42/364 at sensitivity 0.91 and specificity 0.81 (it would be about 0.38). The English wording of the BED-Q (supplement, Danish authors) was not opened. Treat its accuracy as uncertain until clarified.
- **QEWP-5 item count** and the SDE's specificity figure: not in the parts opened. The item counts of the SDE (5), the InsideOut screener (6) and the EDDS (22), and the SDE's veteran setting, are not stated in the abstracts opened (fact-check).
- **EDE-Q licence:** CREDO's wording comes from a search snippet; its scope for a non-commercial app (not research) was not confirmed.
- **BES licence:** no rights statement beyond the 1982 article's Pergamon copyright (search snippet).
- **A Romanian BEDS-7 from the 42-country study:** the study's translations are on OSF (osf.io/jcz96); Romania was dropped from data collection [3]; whether a Romanian translation was nevertheless made was not checked.
- **Whether the public GitHub Pages build counts as "publication"** for licensed text fetched from the private store at build time is a 0002 question, not reopened here.

---

## Key quotes

Exact sentences from the sources, as copied on 2026-12-16. "Opened" says what was read.

| Ref | Claim it supports | Exact quote | Opened |
|---|---|---|---|
| [1] | Accuracy | "Of the 97 participants in the noninterventional study, 16 were diagnosed with BED (10/62 female, 16%; 6/35 male, 17%). Seven BEDS items (BEDS-7) yielded 100% sensitivity and 38.7% specificity." | Abstract |
| [1] | Purpose | "Develop a brief, patient-reported screening tool designed to identify individuals with probable binge-eating disorder (BED) for further evaluation or referral to specialists." | Abstract |
| [1] | Built for sensitivity | "item 1 and item 3 (distress) were included to maintain maximum sensitivity" | Full text (web fetch of PMC) |
| [1] | Sample enriched | "individuals more likely to meet diagnostic criteria for BED were overrecruited" | Full text (web fetch of PMC) |
| [1] | Funding | "Funding for this study and article was provided by Shire Development, LLC." | Full text (web fetch of PMC) |
| [1] | Scoring table | Table 4 footnote a: "X indicates that the response is required for a positive classification by the BEDS". BEDS-7 rows (pilot numbering): X under "Yes" for items 1 and 3; under "Sometimes", "Often" and "Always" for items 4, 7, 8 and 9; under "Never/rarely" and "Sometimes" for item 10 (vomiting) | Full text (PMC HTML, fact-check) |
| [4] | BES at cut-off 17 | Table 2: "Cut‐point of 15–0.72–0.82/0.67–0.69 Cut‐point of 17–0.51‐0.98/0.48–0.77" | Full text |
| [4] | BEDS-7 extraction | "1 study (Herman et al. 2016), n = 80 … 1.0/0.34–0.48 (dependent on BMI range)" | Full text |
| [3] | Romania dropped | "Egypt, Iran, Pakistan, and Romania were included in the study protocol paper as collaborating countries (Bőthe et al. 2021); however, we could not get timely ethical approval for the study in these countries." | Full text |
| [3] | No criterion validity | "In addition, this study lacks criterion validity data for the BEDS‐7." | Full text |
| [3] | Item frequencies | "Among all participants, 32% reported episodes of overeating (yes, no) over the last 3 months; referring to these overeating episodes, 19% felt distressed (yes, no) about these episodes over the last 3 months." | Full text |
| [4] | Only brief adult BED tool | "The BEDS‐7 remains the only brief screening tool with established diagnostic accuracy to identify BED in adults (Herman et al. 2016)" | Full text |
| [4] | BES range | "Binge Eating Scale (6 studies; sensitivity 0.37-0.98; specificity 0.48-0.96)" | Abstract |
| [5] | No primary-care accuracy study for BED | "No studies reported on the accuracy of screening tools for BED and suitability for BN." | Abstract |
| [6] | BED-Q accuracy | "A cut-off score of 12 provided optimal discrimination between BED and non-BED cases (Youden's index = 0.71, sensitivity = 0.91, specificity = 0.81, PPV = 0.77, NPV = 0.92)." | Full text |
| [6] | BED-Q licence | "The BED-Q is freely available and is included as Supplementary Material." | Full text |
| [12] | QEWP-5 terms | "The QEWP-5 may be used by investigators and clinicians without cost, although the source should be cited and copyright observed. If an investigator or clinician wishes to adapt the QEWP-5 (for example, for administration to children or translation to another language), permission should be requested from Dr. Marsha Marcus" | Full text |
| [12] | Screen, not diagnosis | "It should not be used to make a diagnosis, a task that requires a clinical interview." | Full text |
| [13] | QEWP-5, Italy | "The sensitivity of the QEWP-5 was 0.49, and its specificity 0.93." | Abstract |
| [14] | QEWP-5, Brazil | "For the assessment of BED, the sensitivity of QEWP-5 was 0.41 and its specificity was 0.90." | Abstract |
| [15] | EDE-Q binge item vs interview | "A very low agreement level, between EDE-Q and interview, was observed regarding the presence of objective bulimic episodes (OBEs) [k=0.191 (SE=0.057)]" | Abstract |
| [17] | SDE and SCOFF for BED | "The SDE correctly classified 87.2% (CI: 74.3%-95.2%) of BED cases… Sensitivity estimates were higher than the SCOFF, which correctly identified 69.6% (CI: 54.2%-82.3%) of BED" | Abstract |
| [8] | BES, obese outpatients | "Using the BES as a screening instrument for BED with a threshold of 17, the sensitivity was 84.8%, specificity 74.6%, positive predictive value 26.2%, and negative predictive value 97.9%." | Abstract |
| [24] | Permission sought for translation | "Permission was obtained from the original authors of of the BEDS-7 for its translation and use in this study." | Full text (web fetch of PMC) |
| web | BEDS-7 rights holder | "©2014 Shire US Inc., Lexington, MA 02421." | Search snippet of the published supplement (psychiatrist.com, unreachable) |
| web | EDE-Q terms | "The EDE-Q (and its items) is under copyright. It is freely available for non-commercial research use only and no permission need to be sought. For commercial use of the EDE-Q contact: credo@medsci.ox.ac.uk" | Search snippet of credo-oxford.com |

---

## References

PubMed items give PMID and DOI. "Opened" says what was read on 2026-12-16. "(= gaps [Gn])" or "(= habits [n])" marks a source already in another file.

**BEDS-7**
1. Herman BK, Deal LS, DiBenedetti DB, Nelson L, Fehnel SE, Brown TM. Development of the 7-Item Binge-Eating Disorder Screener (BEDS-7). Prim Care Companion CNS Disord. 2016;18(2). PMID 27486542. PMC4956427. DOI 10.4088/PCC.15m01896. Abstract; full text (tables 3–4, methods, limitations) via web fetch of PMC; supplement not reachable. (= habits [100])
2. Herman BK, Deal LS, Kando JC, et al. Use and value of the 7-item Binge Eating Disorder Screener in clinical practice. Prim Care Companion CNS Disord. 2017;19(3). PMID 28682526. DOI 10.4088/PCC.16m02075. Abstract.
3. Gewirtz-Meydan A, Spivak-Lavi Z, Kraus SW, et al. Cross-cultural validation of the Binge Eating Disorder Screener-7 (BEDS-7) across 42 countries. Int J Eat Disord. 2025;58(5):926–38. PMID 40040591. PMC12067514. DOI 10.1002/eat.24365. Full text. (= gaps [G10])
22. Escandón-Nagel N, Olivera MP, Baeza-Henríquez C, et al. Cross-cultural adaptation and psychometric evaluation of the Spanish BEDS-7 in a high-symptom Chilean sample: evidence for a two-factor model. J Eat Disord. 2026;14(1). PMID 42069661. PMC13281422. DOI 10.1186/s40337-026-01623-9. Abstract.
24. Abdulla ZARA, Almahmood HO, Alghasra RR, et al. Prevalence and associated factors of binge eating disorder among Bahraini youth and young adults: a cross-sectional study in a self-selected convenience sample. J Eat Disord. 2023;11(1):5. PMID 36627719. PMC9831363. DOI 10.1186/s40337-022-00726-3. Abstract; full text (methods) via web fetch of PMC.
26. Forlano R, Harlow C, Mullish BH, et al. Binge-eating disorder is associated with an unfavorable body mass composition in patients with non-alcoholic fatty liver disease. Int J Eat Disord. 2021;54(11):2025–30. PMID 34272900. DOI 10.1002/eat.23584. Abstract.
27. Radwan H, Abdelrahim DN, Osaili T, et al. The association of binge eating with internet addiction, body shape concerns, and BMI among university students in the United Arab Emirates. J Eat Disord. 2025;13(1):21. PMID 39930515. PMC11809045. DOI 10.1186/s40337-025-01205-1. Abstract.

**Reviews**
4. House ET, McMaster CM, Lister NB, Jardine IR, Lorien SJ, Seidler AL, et al. Identifying eating disorders in adolescents and adults living with higher weight: an updated systematic review of questionnaire diagnostic accuracy. Int J Eat Disord. 2026;59(9):1876–96. PMID 42163036. PMC13536217. DOI 10.1002/eat.70132. Full text.
5. Kozmér S, Yin R, Evans J, et al. Accuracy and suitability of eating disorder screening tools for binge eating disorder and bulimia nervosa in a primary care setting: a systematic review and narrative summary. BJGP Open. 2026;10(2). PMID 41062252. PMC13752950. DOI 10.3399/BJGPO.2025.0149. Abstract. (= gaps [G2])

**Other candidates**
6. Linnet J, Nielsen NV, Nybo PF, Christiansen E, Lichtenstein MB, et al. Validation of the Binge Eating Disorder Questionnaire (BED-Q) in individuals with type 2 diabetes. J Eat Disord. 2026;14(1). PMID 42169177. PMC13495186. DOI 10.1186/s40337-026-01631-9. Full text (supplement not opened).
7. Gormally J, Black S, Daston S, Rardin D. The assessment of binge eating severity among obese persons. Addict Behav. 1982;7(1):47–55. PMID 7080884. DOI 10.1016/0306-4603(82)90024-7. Abstract.
8. Ricca V, Mannucci E, Moretti S, et al. Screening for binge eating disorder in obese outpatients. Compr Psychiatry. 2000;41(2):111–5. PMID 10741889. DOI 10.1016/s0010-440x(00)90143-3. Abstract.
9. Freitas SR, Lopes CS, Appolinario JC, Coutinho W. The assessment of binge eating disorder in obese women: a comparison of the binge eating scale with the structured clinical interview for the DSM-IV. Eat Behav. 2006;7(3):282–9. PMID 16843232. DOI 10.1016/j.eatbeh.2005.09.002. Abstract.
10. Grupski AE, Hood MM, Hall BJ, et al. Examining the Binge Eating Scale in screening for binge eating disorder in bariatric surgery candidates. Obes Surg. 2013;23(1):1–6. PMID 23104387. PMC4874644. DOI 10.1007/s11695-011-0537-4. Abstract.
11. Quilliot D, Brunaud L, Mathieu J, et al. Links between traumatic experiences in childhood or early adulthood and lifetime binge eating disorder. Psychiatry Res. 2019;276:134–41. PMID 31082748. DOI 10.1016/j.psychres.2019.05.008. Abstract.
12. Yanovski SZ, Marcus MD, Wadden TA, Walsh BT. The Questionnaire on Eating and Weight Patterns-5: an updated screening instrument for binge eating disorder. Int J Eat Disord. 2015;48(3):259–61. PMID 25545458. PMC4374019. DOI 10.1002/eat.22372. Full text (appendix not opened).
13. Calugi S, Pace CS, Muzi S, et al. Psychometric proprieties of the Italian version of the questionnaire on eating and weight patterns (QEWP-5) and its accuracy in screening for binge-eating disorder in patients seeking treatment for obesity. Eat Weight Disord. 2020;25(6):1739–45. PMID 31784945. DOI 10.1007/s40519-019-00818-1. Abstract.
14. Moraes CEF, Mourilhe C, Veiga GVD, et al. Concurrent validity of the Brazilian Portuguese version of the Questionnaire on Eating and Weight Patterns-5 (QEWP-5) in the general population. Eat Behav. 2021;43:101571. PMID 34562857. DOI 10.1016/j.eatbeh.2021.101571. Abstract.
15. Pliatskidou S, Samakouri M, Kalamara E, et al. Validity of the Greek Eating Disorder Examination Questionnaire 6.0 (EDE-Q-6.0) among Greek adolescents. Psychiatriki. 2015;26(3):204–16. PMID 26480225. No DOI in PubMed. Abstract.
16. Vander Wal JS, Stein RI, Blashill AJ. The EDE-Q, BULIT-R, and BEDT as self-report measures of binge eating disorder. Eat Behav. 2011;12(4):267–71. PMID 22051358. DOI 10.1016/j.eatbeh.2011.07.006. Abstract.
17. Maguen S, Hebenstreit C, Li Y, et al. Screen for Disordered Eating: improving the accuracy of eating disorder screening in primary care. Gen Hosp Psychiatry. 2018;50:20–5. PMID 28987918. DOI 10.1016/j.genhosppsych.2017.09.004. Abstract.
18. Bryant E, Miskovic-Wheatley J, Touyz SW, et al. Identification of high risk and early stage eating disorders: first validation of a digital screening tool. J Eat Disord. 2021;9(1):109. PMID 34488899. PMC8419810. DOI 10.1186/s40337-021-00464-y. Abstract.
19. Manasse SM, Michael ML, Lin M, et al. Can a short screening tool discriminate between overeating and binge eating in treatment-seeking individuals with obesity? Obesity (Silver Spring). 2021;29(4):706–12. PMID 33759384. PMC8142689. DOI 10.1002/oby.23128. Abstract.
20. Stice E, Telch CF, Rizvi SL. Development and validation of the Eating Disorder Diagnostic Scale: a brief self-report measure of anorexia, bulimia, and binge-eating disorder. Psychol Assess. 2000;12(2):123–31. PMID 10887758. DOI 10.1037//1040-3590.12.2.123. Abstract.
21. Tatham M, Turner H, Mountford VA, et al. Development, psychometric properties and preliminary clinical validation of a brief, session-by-session measure of eating disorder cognitions and behaviors: the ED-15. Int J Eat Disord. 2015;48(7):1005–15. PMID 26011054. DOI 10.1002/eat.22430. Abstract.
28. Chamay-Weber C, Combescure C, Lanza L, Carrard I, Haller DM. Screening obese adolescents for binge eating disorder in primary care: the Adolescent Binge Eating Scale. J Pediatr. 2017;185:68–72.e1. PMID 28285753. DOI 10.1016/j.jpeds.2017.02.038. Abstract.

**Context**
23. Pleșea-Condratovici C, Dionisie V, Moroianu LA, Serban PS, et al. Perception versus actual weight: body image dissatisfaction as a stronger correlate of anxiety and depression than BMI among Romanian health sciences students. Healthcare (Basel). 2025;13(23):3118. PMID 41373335. PMC12692367. DOI 10.3390/healthcare13233118. Abstract.
25. Appolinario JC, Sichieri R, Lopes CS, et al. Correlates and impact of DSM-5 binge eating disorder, bulimia nervosa and recurrent binge eating: a representative population survey in a middle-income country. Soc Psychiatry Psychiatr Epidemiol. 2022;57(7):1491–503. PMID 35044479. PMC9246799. DOI 10.1007/s00127-022-02223-z. Abstract.

**Web (search snippets only; hosts unreachable from this session on 2026-12-16)**
- BEDS-7 Supplementary Appendix 1, psychiatrist.com (15m01896-SM.pdf): "©2014 Shire US Inc." and the scoring instruction quoted in R1.
- CREDO, Oxford (credo-oxford.com/7.2.html): EDE-Q terms quoted in Key quotes.
- Gormally 1982 scans: "Copyright 1982 Pergamon Press Ltd".

---

## Fact-check log

**2026-12-16, independent fact-check** (by a checker who did not write this file). Every PubMed reference [1]–[28] was looked up by PMID (metadata, abstract and citation fields). Full text was opened in PMC for [1] (the article HTML, including Tables 2–4 and their footnotes), [3], [4], [6], [12] and [24]. PubMed was searched again for a Romanian validation of any binge-eating screen ("Romanian AND (binge eating OR eating disorder) AND (validation OR psychometric)", 12 hits: EAT-26, body appreciation, intuitive eating and TFEQ work, no BED screen). The licence pages could not be opened: psychiatrist.com and credo-oxford.com did not resolve from this session, so the BEDS-7 "©2014 Shire US Inc." notice and the CREDO EDE-Q terms remain search snippets, as the file already says. The BED-Q article licence (CC BY 4.0) was confirmed on the PMC page. All fixes below are already made in the text above.

| Reference | Claim checked | What the source says (quote or figure) | Verdict | Grade |
|---|---|---|---|---|
| [1] Herman 2016 | 97 enrolled, 16 BED; sens 100%, spec 38.7% | Abstract quote matches exactly; Table 4: 16/16 positive, 29/75 negative, 46 false positives, 91 analysed ("due to missing values on the pilot version of the BEDS") | CONFIRMED | B |
| [1] | Scoring rule in R1 (items 1 and 2 yes; 3–6 sometimes or more; vomiting never/rarely or sometimes) | Table 4 BEDS-7 rows (pilot numbering 1, 3, 4, 7, 8, 9, 10): X under "Yes" for 1 and 3; "Sometimes/Often/Always" for 4, 7, 8, 9; "Never/rarely" and "Sometimes" for 10. Footnote a: "X indicates that the response is required for a positive classification" | CONFIRMED (and so R3's "often/always makes the BEDS-7 negative" is right) | B |
| [1] | Semi-structured SCID-based interview by PhD psychologists; BMI ≥19; over-recruited; US | "semistructured diagnostic interview administered by 1 of 2 PhD-level clinical psychologists"; modified SCID-I/NP BED section, DSM-5; "normal or greater BMI (≥ 19)"; "overrecruited"; "4 US locations" | CONFIRMED | B |
| [1] | "item 1 and item 3 (distress) were included to maintain maximum sensitivity"; funding | Exact text: "item 1 and item 3 (distress) were included to maintain maximum sensitivity (100% using only items 1 and 3)"; "Funding for this study and article was provided by Shire Development, LLC." | CONFIRMED | — |
| [1] | Wilson CIs 81–100% and 29–50% | Recomputed: 80.6–100% and 28.5–50.0% | CONFIRMED | — |
| [1] | Article © Physicians Postgraduate Press | "Copyright © 2016, Physicians Postgraduate Press, Inc."; no licence for the BEDS-7 itself on the page | CONFIRMED | — |
| [2] Herman 2017 | Physician survey of BEDS-7 use | Abstract: 245 physicians completed both waves; users found it valuable and easy | CONFIRMED (cited only as a reference) | — |
| [3] Gewirtz-Meydan 2025 | 42 countries, 26 languages; Romania dropped; "lacks criterion validity data"; α 0.90–0.94 | All quotes match the full text; "Cronbach's alpha values across languages ranged from 0.90 to 0.94". The abstract's "moderate criterion validity" is a correlation with depression and anxiety items, not an interview | CONFIRMED (note added) | C for accuracy |
| [3] | "73,000 online adults … 32% … 19%" | 82,243 took part; 73,767 analysed; "32% reported episodes of overeating … 19% felt distressed" | CORRECTED (exact denominators added) | C |
| [3] | World prevalence 0.6–1.8% women, 0.3–0.7% men | "estimated to be 0.6%–1.8% in women and 0.3%–0.7% in men (Giel et al. 2022)" | CONFIRMED | — |
| [4] House 2026 | "the only brief screening tool with established diagnostic accuracy to identify BED in adults" | Exact sentence in the full text | CONFIRMED | — |
| [4] | BES at 17: sens 0.51–0.98, spec 0.48–0.77; at 15: 0.72–0.82 / 0.67–0.69; 6 studies, n = 178–1,133 | Table 2 matches exactly | CONFIRMED | B |
| [4] | Summary: BES 0.51–0.98 "across 6 studies" at the usual cut-off | 6 BES studies in all; the cut-off of 17 was the sensitivity-optimising one in 4 of them (figure note) | CORRECTED | B |
| [4] | EDE-Q for BED 0.40–0.87 / 0.62–1.0 (7 studies); binge utility "unclear" | Table 2: "BED—0.40–0.87/0.62–1.0"; "the utility of the EDE‐Q to assess binge‐eating behaviors is unclear" | CONFIRMED | B |
| [4] | BEDS-7 extraction n = 80, spec 0.34–0.48 by BMI | "1 study (Herman et al. 2016), n = 80 … 1.0/0.34–0.48 (dependent on BMI range)" | CONFIRMED | — |
| [4] | CBBEQ 1.0 / 0.93 (n = 70) | "Cut‐point 8–1.0/0.93", n = 70; ADO-BED first two questions 1.0/0.27 (added) | CONFIRMED (detail added) | B− |
| [4] | Volume and pages 59(9):1876–96 | PubMed citation: 59(9), 1876–1896 | CONFIRMED | — |
| [5] Kozmér 2026 | "No studies reported on the accuracy of screening tools for BED and suitability for BN." | Exact sentence in the abstract | CONFIRMED | — |
| [6] Linnet 2026 | Cut-off 12: sens 0.91, spec 0.81, PPV 0.77, NPV 0.92; ≥8: 0.96 / 0.70; 42/364 BED; mean age 58; freely available; CC BY | Quotes match; Table 4 at 8: 0.961 / 0.696; Table 1: BED+ 42, BED− 322, mean age 57.6; "The BED-Q is freely available and is included as Supplementary Material"; CC BY 4.0. SCID by phone for 321 of 364 (added) | CONFIRMED (detail added) | B− |
| [6] | Figures do not reconcile | 0.905 = 38/42 and 0.857 = 36/42 do fit 42 cases; 0.961, 0.948, 0.935, 0.922, 0.818 fit 77 (74, 73, 72, 71, 63 of 77); expected PPV about 0.38 recomputed | CORRECTED (claim made precise; the conclusion stands) | — |
| [7] Gormally 1982 | 16-item BES | "A 16-item Binge Eating Scale was constructed" | CONFIRMED | — |
| [8] Ricca 2000 | 84.8% / 74.6%, n = 344, PPV 26.2% | Abstract quote matches exactly | CONFIRMED | B |
| [9] Freitas 2006 | 97.8% / 47.7%, n = 178 women | "sensitivity of 97.8%, a specificity of 47.7%"; 178 obese women | CONFIRMED | B |
| [10] Grupski 2013 | "78% correct (n = 473)" | "correctly classified 78% of patients with BED" (that is close to sensitivity, not overall accuracy) | CORRECTED (wording) | B |
| [11] Quilliot 2019 | Lifetime BED 50.8% / 74.7% | "the sensitivity … for BED during lifetime was 50.8% with 74.7% specificity" | CONFIRMED | B |
| [12] Yanovski 2015 | Free use; adaptation or translation needs Dr Marcus's permission; "should not be used to make a diagnosis" | Both quotes match the full text exactly | CONFIRMED | — |
| [13] Calugi 2020 | Sens 0.49, spec 0.93; 604 Italian adults seeking obesity treatment; EDE interview | Abstract quote matches; EDE interview | CONFIRMED | B |
| [14] Moraes 2021 | Sens 0.41, spec 0.90; n = 2,297; SCID by phone | Abstract quote matches; only screen-positives and a subset of screen-negatives were interviewed (added) | CONFIRMED (detail added) | B |
| [15] Pliatskidou 2015 | κ = 0.191 for objective binge episodes, Greek adolescents | Abstract quote matches exactly; only 5 BED cases | CONFIRMED | B |
| [16] Vander Wal 2011 | EDE-Q Eating Concern 87% / 100%; 15 BED vs 26 controls | "Eating Concern subscale … sensitivity (100 vs 87), specificity (96 vs 100)" for BULIT-R vs Eating Concern; 15 vs 26 | CONFIRMED | B |
| [17] Maguen 2018 | SDE 87.2% of EDE-Q-defined BED; SCOFF 69.6%; better specificity than EDS-PC | Abstract quote matches; reference standard is the EDE-Q. "Veterans" and the 5-item count are not in the abstract | CONFIRMED (setting and item count flagged unverified) | C |
| [18] Bryant 2021 | Sens 82.8%, spec 89.7%; EDE-Q ≥2.3 plus behaviours; no interview | Abstract matches; item count not in the abstract | CONFIRMED (item count flagged) | C |
| [19] Manasse 2021 | 75.2% / 74.1% for full-threshold binge eating; n = 364; men misclassified | Abstract matches exactly | CONFIRMED | B− |
| [20] Stice 2000 | Mean κ = 0.83 with interview, n = 367 women | Abstract matches; item count not in the abstract | CONFIRMED (item count flagged) | B |
| [21] Tatham 2015 | 15 items; "not proposed as an alternative to existing measures" | Abstract quote matches | CONFIRMED | — |
| [22] Escandón-Nagel 2026 | Spanish (Chile) BEDS-7 adaptation | Translation, back-translation, two-factor model, n = 435; "Future research should assess diagnostic accuracy" | CONFIRMED | C |
| [23] Pleșea-Condratovici 2025 | EDE-Q used in Romania | 137 Romanian students completed the EDE-Q; no Romanian validation reported | CONFIRMED | — |
| [24] Abdulla 2023 | Permission sought for translation; BEDS-7 surveys | "Permission was obtained from the original authors of of the BEDS-7 for its translation and use in this study" (sic); 21.2% positive, scored as a 0–3 sum | CONFIRMED | — |
| [24], [26], [27] | "10–31% positive" | 21.2% [24], 28.4% [26], about 31% [27]; no source gives 10% | CORRECTED to 21–31% | C |
| [25] Appolinario 2022 | BED 1.4% in a Rio de Janeiro household survey | "Prevalence of BED was 1.4%" | CONFIRMED | B |
| [28] Chamay-Weber 2017 | ADO-BED 83.3% vs 4%, n = 94, ages 12–18 | Abstract matches | CONFIRMED | B− |
| All | Authors, years, journals, PMIDs, DOIs, PMCIDs | All match PubMed; missing volume and page data added for [3], [5], [22], [26], [27] | CONFIRMED (details added) | — |
| web | BEDS-7 "©2014 Shire US Inc."; CREDO EDE-Q terms; BES Pergamon copyright | Hosts unreachable from this session (psychiatrist.com, credo-oxford.com); not checkable | UNVERIFIED (already marked as search snippets) | — |
| Own calc | PPV about 21% at 14% prevalence | 1 × 0.14 / (0.14 + 0.613 × 0.86) = 0.21 | CONFIRMED | C |

**Overall verdict: sound after fixes.** The decision (BEDS-7, asked and scored as published) and its scoring rule are confirmed against Herman's Table 4. No grade had to change. The fixes were small: one overstated study count for the BES, one unsupported lower bound (10%) for BEDS-7 survey positives, the 42-country denominators, the BED-Q reconciliation made exact, a Grupski wording fix, and some detail added (phone interviews, partial verification, the abstract's "criterion validity"). Still unverified, as the file says: the BEDS-7 rights notice and form text, the EDE-Q terms, and some item counts.

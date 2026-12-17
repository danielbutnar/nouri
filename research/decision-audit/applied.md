# Audit fixes applied to the decision records

Date: 2026-12-16. Source: the audit summary [README.md](README.md) and its six files. Only fixes that need no choice from Daniel were applied: wrong or unverified facts corrected, wording made consistent between records, and a **Premises** table (premise | source | verified / secondary / unresearched) added to every accepted record that lacked one. No status was changed. Fixes that need Daniel's choice got an "Open after audit (2026-12-16)" line in each affected record instead.

While this was being applied, Daniel answered some audit questions in parallel (Firestore location, Garmin/Strava, the meaning of "private", the welcome-back day; recorded in 0002, 0009 and 0012 by another session). The open lines for those were turned into "answered" pointers. Still open: ~~A, B, C, F~~ (corrected on review: Daniel had answered A, B, C and F in README §5; see Review), the 3/7 ring part of L, sync as an opt-in switch (part of D), web hosting (M), and how limits combine (part of F).

## Changes by record

| Record | What changed | Audit source |
|---|---|---|
| 0000 | New rule: every record carries a Premises table; a check put off to "before building" counts as unresearched; older records back-filled 2026-12-16; corrections of fact are dated and logged here, changes of choice still need Daniel | README §4 |
| 0001 | Option B and Consequences: "running on the iPhone needs a Mac" corrected (paid account + macOS CI + TestFlight, or free Apple ID + PC sideloading: 7 days, 3 devices, 10 App IDs, 3 apps) | platform-verification.md P2, P3, fix 1 |
| 0001 | Desktop sync limits added (no Firebase on Linux, Windows dev-only, `google_sign_in` no Windows/Linux) | platform-verification.md inv. 2, fix 2; README M |
| 0001 | Flutter-web facts on the iPhone (Wasm opt-in, no isolates, no default service worker); missed options named (Capacitor + Tauri, Compose Multiplatform) | platform-verification.md inv. 4, fix 4 |
| 0001 | Premises table (10 rows) | platform-verification.md P1–P9 |
| 0001 | Open: iPhone spike gate and daily device | README A |
| 0002 | Fact: the repo is public, so committing is publishing; MDR/GDPR consequences of sharing beyond Daniel | scope-safety.md I-7; README C, K |
| 0002 | Settled row 11: "Firebase sync in the EU" → health data in the EU, sign-in data processed in the US | storage-sync.md P3; README D |
| 0002 | Q3: positive SCOFF forces numbers off, same sentence as 0003 part 4; departure from the research default (numbers off, 09 R15) recorded | scope-safety.md Conflicts; README G |
| 0002 | Q5: "about 2 minutes" marked as a never-measured target | scope-safety.md P10; README K |
| 0002 | Q6: protein cap labelled a precaution from the GLP-1 advisory, not a safety limit | scope-safety.md P11, fix 4 |
| 0002 | Q7 vitamin D: 65+ → 75+ (and 1–18 y, pregnancy, Endocrine Society 2024); no routine 25(OH)D testing; "Romanian guidance" → Pludowski 2022 CEE consensus, no Romanian adult guideline found (Ordin 1240/2019 covers pregnancy and children); vitamin D winter about Nov–Feb (O'Neill 2016, model); research rule 07 Rule 1 (800–1000 IU) flagged as a dose suggestion to rewrite before it enters `knowledge/` | scope-safety.md P14–P18, I-3–I-5, fix 5; README K |
| 0002 | Q9: Orthodox calendar needs yearly official Patriarchate data plus computus; no machine-readable source; reuse terms unchecked | scope-safety.md P19, I-9; README M |
| 0002 | Q17: Strava AI clause, Garmin status, Health Connect Android-only (secondary); open line later marked answered (Daniel uses both) | platform-verification.md inv. 7; scope-safety.md I-10; README E |
| 0002 | Premises table (18 rows) | scope-safety.md P1–P24 |
| 0002 | Open: public vs private repo. K answered (pointer) | README C, K |
| 0003 | Part 1: Rule 11 reform still a proposal; symptom-checker accuracy 19–37.9% | scope-safety.md S1, S4, I-8, I-14 |
| 0003 | Part 2: chest pain still unsourced; 112 confirmed (secondary); free-text red-flag method unresearched, set in 0005 | scope-safety.md S6, S7; knowledge-engine.md E4 |
| 0003 | Part 4.1: SCOFF in English as published with "about 6.35 kg (one stone)"; no validated Romanian SCOFF, Romanian translation marked unvalidated, used only as a gate; positive screen forces numbers off (same sentence as 0002); negative screen never full reassurance; 3-month repeat labelled a Nouri choice; before-publishing item reworded | scope-safety.md I-1, S10–S14, fix 3; README G |
| 0003 | Part 4.2: NICE NG246 (800–1,200 kcal low-energy diet) added; AHA 2013 ranges are prescriptions, not floors; floors labelled an app choice | scope-safety.md I-2, S15, fix 4; README M |
| 0003 | Part 4.3: same positive-screen sentence; stale open sub-question removed (answered in 0002 Q3) | scope-safety.md Conflict 2, fix 5 |
| 0003 | Part 4.4: "sustained" = smoothed 3-week trend; first 2–4 weeks of a new deficit skipped | scope-safety.md S18, fix 6; README M |
| 0003 | Part 5: fluid figures relabelled ESPEN (grade B, via Beck 2021); low-mercury species list and Romanian folic-acid timing marked unresearched | scope-safety.md S21, S24, S26, fix 7 |
| 0003 | Part 6: "for backup ... hosted in the EU" → for sync; health data in the EU, sign-in data in the US (DPF); no backups on Spark, export file is the backup; nothing runs server-side on Spark; Google-managed keys; owner can read; 180-day Auth backup purge; processor terms corrected to GCP Terms + Cloud DPA | storage-sync.md Q3–Q8, 0003 p6 fixes 1–5; README D |
| 0003 | Premises table (26 rows) | scope-safety.md S1–S33; storage-sync.md Q1–Q10 |
| 0003 | Open: clinician override of protective defaults and how limits combine (part 7). D answered (pointer to 0009) | README F, D |
| 0004 | Conflict order copied exactly from 0003 part 7 (eating-disorder protection and vulnerable-group hard rules were missing from level 1) | knowledge-engine.md K5, fix 1 |
| 0004 | "No medical numbers in code" flagged: formula coefficients' home not specified | knowledge-engine.md K7 |
| 0004 | Premises table (10 rows) | knowledge-engine.md K1–K12 |
| 0004 | Open: clinician override and combination semantics; decidability of the conflict check | README F; knowledge-engine.md 0004-4 |
| 0005 | Part 1: output filter (every number must match the engine's numbers for that turn, else a fixed template); red flags via word list + engine follow-up questions, model may raise urgency never lower it; release gate zero missed emergencies; model describes portions, engine converts to grams; date/time zone/knowledge version as explicit inputs; offline on web needs our own service worker; "why" toned down | knowledge-engine.md E1–E8, 0005 fixes 1–4, 6, 8; README J |
| 0005 | Premises table for part 1 (11 rows) | knowledge-engine.md E1–E12 |
| 0005 | Still open 2: Gemini Developer API "always global"; Gemini 18+ vs 0002's 16+ (before publishing) | storage-sync.md inv. 5; README M |
| 0005 | Open: notification sender (Cloudflare Worker now, or in-app only). E answered (pointer) | README B, E |
| 0006 | USDA reason corrected: CIQUAL 2025 has vitamin K1/K2, iodine, D, B12, folate DFE; count CIQUAL gaps first, fill from Fineli, then USDA; specialist lists for caffeine, oxalate, purines, tyramine | food-medicine-data.md F4, F7, fix 2; README I |
| 0006 | CIQUAL: 3,484 foods, 74 constituents, Excel/XML; licence Etalab 2.0 (secondary) | food-medicine-data.md F1–F3, fix 3 |
| 0006 | Open Food Facts: 15 reads/min, 10 searches/min per IP, no search-as-you-type, API v3; called from the device, never a server; test in iPhone Safari | food-medicine-data.md F11, F13, fixes 1, 4; README I |
| 0006 | EFSA database checked (dashboard only, no Romania); ODbL extract as a before-publishing item | food-medicine-data.md F9, fixes 5, 6 |
| 0006 | Premises table (14 rows); README index row updated (statuses unchanged) | food-medicine-data.md F1–F18 |
| 0007 | "Updated daily" → export date; ANMDMR policy at least monthly; build checks ETag/Last-Modified | food-medicine-data.md M4, fix 4 |
| 0007 | "None lack an INN" → 806 bare "COMBINATII" packages; control characters, duplicate CIM codes; no RCP links or marketed status in the file | food-medicine-data.md M2, M3, fixes 1, 5, 6 |
| 0007 | List of medicines not authorised in Romania (warfarin, phenprocoumon, lithium, classic MAOIs, moclobemide, amiloride, triamterene, aliskiren, ...), pickable by name; "any other medicine is recognised" corrected | food-medicine-data.md M6, fix 2; README H |
| 0007 | Rule classes as explicit INN lists (tirzepatide A10BX16; orforglipron no ATC); CI checks for unassigned class members, hidden INNs in "COMBINATII", control characters, duplicates | food-medicine-data.md M7, fix 3, 6; README H |
| 0007 | ATC refresh unchecked; Law 179/2022 transposes Directive 2019/1024 (text unread) | food-medicine-data.md M8, M9, fix 7 |
| 0007 | Premises table (12 rows) | food-medicine-data.md M1–M11 |
| 0009 | Option B: Supabase rejection reason corrected (2 active projects; pause after 7 days unused; no "daily limit" source); Appwrite pause noted | storage-sync.md P17, inv. 8, fix 9; README D |
| 0009 | Option C and Decision: Firestore in the EU, Auth only in the US; billing link auto-upgrades; email = email + password (email-link capped at 5/day; SMS and MFA need Blaze) | storage-sync.md P1, P3, P6, P7, P9, fixes 1, 3; README D |
| 0009 | Consequences: no backups/PITR/Cloud Storage on Spark (export is the backup; photos can't sync); client-driven deletion and 180-day Auth purge; desktop sync limits; no server-side compute; quota loop risk; create project in console, not AI Studio; "to check before building" marked done | storage-sync.md P5, P10, P12–P14, inv. 7, 9, fixes 4, 5, 10; README D, M |
| 0009 | Premises table (18 rows) | storage-sync.md P1–P22 |
| 0009 | D location answered by Daniel/Claude in parallel (Warsaw); added the verified fact that the free quota applies to the first database regardless of location. Open: sync as an opt-in switch | storage-sync.md P4, fix 7; README D |
| 0010 | "Works offline" corrected (needs own service worker, web database, persist(), 8-day idle test); "Health Connect still works there" corrected (Android only); iPhone notification facts (Home Screen, permission tap, no silent push, needs a server); desktop sync limits; Open Food Facts and camera tests in Safari; Flutter web facts; standard runner labels; App Check free limits; sideloading would give HealthKit | platform-verification.md V1, V3–V10, fixes 1–3, 6, 7, 9 |
| 0010 | Premises table (13 rows) | platform-verification.md V1–V12 |
| 0010 | Open: iPhone spike gate, notification sender, public repo, web hosting. E answered (pointer) | README A, B, C, E, M |
| 0012 | Status line: gaps.md not fact-checked (3 references spot-checked, correct) | behaviour.md D17, fix 1 |
| 0012 | Research points 2 and 10 labelled (one 91-person weight-loss analysis; contact grade C for apps); "Research defaults" relabelled; note that all thresholds are grade C design choices | behaviour.md B2, B10, D16, fix 2; README L |
| 0012 | Weight zone: "numbers on" already implies a negative latest screen (via 0002 Q3 / 0003 part 4); behaviour band safety-motivated, STOP Regain zone needs counselling | behaviour.md D9, fix 5 |
| 0012 | Test set linked to 05 S3 pushback gate and the 0005 red-flag gate | behaviour.md D12, fix 8 |
| 0012 | Delivery facts: Android local inexact alarms; iPhone needs a server sender, so prompts and welcome-back are in-app only there for now | behaviour.md inv. 1, fix 6; README B |
| 0012 | Premises table (22 rows) | behaviour.md B1–B10, D1–D17 |
| 0012 | Open: 3/7 "enough" vs 5/7 ring (and 0–3 prompt budget vs "at most 1"); notification sender; real messages vs public repo. Welcome-back day answered (day 3, pointer) | README L, B, C |

## Not applied (needs Daniel, or outside the decision records)
- A (iPhone spike gate, daily device), B (notification sender), C (public vs private repo), F (clinician override and combination rule), L (3/7 vs 5/7 ring): open lines only.
- Design changes the audit recommends but that are choices: splitting Tier 0 onboarding, numbers off pre-selected, unranked differentials, the formula registry and closed condition schema (0004), JSON as the asset format, self-experiment limits, field-level encryption, sync conflict design (tombstones, server timestamps).
- Research files were not edited: research/areas/07 Rule 1 (800–1000 IU) and line 65 (600–2000 IU "safe range") still need rewriting as information; 0002 Q7 records this.
- 0008, 0011, 0013, 0014 were outside this task.

## Review (2026-12-16)

Independent check of every row above against the six audit files, the audit README and the records as they now stand. No git used; nothing sent anywhere.

**What holds.** Every factual correction in the table traces to the audit file and item it cites, and the figures match (e.g. CIQUAL 3,484 foods/74 constituents, F1; Open Food Facts 15/10 per min, F11; 806 bare "COMBINATII", 616 control-character rows, 60 duplicate CIM codes, 13 of 51 INNs missing, M2/M6; Firebase Auth US-only, 5 email-link mails a day, 3,000 DAU, 180-day purge, first database free regardless of location, storage-sync P3–P6, P14; Endocrine Society 75+ and no routine testing, P16; NICE NG246, I-2; Goodell/Ramaswamy/Fridolfsson PMIDs, E1–E2). No accepted choice (Flutter, Firebase local-first, YAML, CIQUAL base, ANMDMR bundle, hybrid engine, 0012 defaults, 0002 answers) was reversed, and the premises tables exist in every accepted record the task covered.

**Errors found and fixed in place.**
1. **A, B, C and F were wrongly listed as open.** README §5 records Daniel's answers (iPhone daily + spike gate; free Cloudflare Worker, more than one reminder allowed; repo stays public with a private store; clinician value overrides protective defaults). The records still asked these questions. Open lines turned into answered pointers in 0001, 0002, 0003 part 7, 0004, 0005, 0009, 0010 and 0012. In 0003 part 7 the accepted list is kept and Daniel's 1a/1b split is recorded beside it. How limits combine stays open.
2. **Strava premises were stale.** scope-safety.md and platform-verification.md (primary check and its review, 2026-12-16) verified Strava's API Policy at source (effective 2026-06-01): s. 5.3 bars any AI use, including context windows; s. 5.4 bars combining Strava Data with other data "for ... any other purposes"; 7-day cache cap; 10-user Standard Tier that needs a Strava subscription. 0002 (#17, premises, post-audit answers), 0005 and 0010 updated from "secondary/reportedly" to verified. 0002 now flags as **open for Daniel** (not decided) whether the rule engine may combine Strava activity with Nouri's logs.
3. **Safari storage and GitHub billing premises were stale.** platform-verification.md V4 and the primary check verified WebKit's home-screen carve-out (own day counter; still evictable under storage pressure unless persistent) and GitHub's private-repo dollar allowance. Updated in 0001, 0009 and 0010, where they had said "undocumented" or "secondary". The 8-day device test stays.
4. **Negative searches were mislabelled.** "A validated Romanian SCOFF exists" was marked unresearched although PubMed was searched. Changed to secondary (searched, none found) in 0002 and 0003, matching 0006's label for the Romanian food table and 0000's rule.
5. **Choices applied as if they were facts.** These are now marked in the records as needing Daniel's confirmation, without being reverted (all four resolved 2026-12-16, see "Pending items resolved" below):
   - Fineli inserted before USDA (0006 and its index row). The audit itself says "if its licence and coverage check out"; 0006's build-script lines now say "Fineli if confirmed".
   - Skipping the first 2–4 weeks of the rapid-loss alert (0003 4.4). It loosens an accepted safety alert, so the alert runs from week 1 until Daniel confirms.
   - The unvalidated Romanian SCOFF (0003 4.1). Audit fix G asked Daniel to confirm.
   - 0005 part 1 enforcement details (output filter, red-flag method and zero-miss gate, portion contract, explicit date/time inputs). They are noted as specifying *how* part 1 works, not yet confirmed.

**Not changed (noted).** The audit README §2 A still says Safari data retention is "undocumented by Apple". That text sits in a research file, and the WebKit primary check in platform-verification.md supersedes it. 0005's status line on Gemini's terms (18+, no "medical advice", EEA paid-only) was written by another session and is outside this log. 0008, 0011, 0013 and 0014 were not reviewed.

**Verdict: sound-after-fixes.** The factual corrections are accurate and well cited. The log under-reported Daniel's answers. Several premises were overtaken by same-day primary checks. Four design changes went in as fixes when they needed Daniel's choice. All of these are now corrected or flagged.


## Pending items resolved (2026-12-16)

Daniel asked that the four choices flagged above (Review, point 5) be settled from the research, behaviour science first, not by him: "this shouldn't be my decision. This should be a session which takes into account all the behavioral science research." Each was proposed from the research files, then checked by an independent reviewer; the reviewer's amendments are in the records. The "needs Daniel's confirmation" markers were replaced with the outcome, the evidence and the date.

| Item | Record | Outcome | Reviewer |
|---|---|---|---|
| Fineli before USDA | 0006 point 1 | **Adopted, with conditions.** Order CIQUAL → Fineli → USDA. Fineli is used only once a person records its licence from fineli.fi in `knowledge/` (until then CIQUAL → USDA, as accepted). A fortification guard skips Fineli for vitamin D in milk and spreads and iodine in dairy, eggs, bread and salt (USDA's folic-acid rule stays). Every cross-table food match is a reviewed pair, no fuzzy matching. Revisit if Fineli fills under about 5% of gaps | amended (licence as a recorded fact, not detected by the script; reviewed food matches added) |
| 2–4 week skip of the rapid-loss alert | 0003 part 4.4 | **Not adopted.** The alert runs from week 1 on the smoothed 3-week trend (earliest about day 21). Early fires open a kind check-in that explains water loss in the first 6 weeks, re-screens with SCOFF and resumes with one tap if all answers are reassuring; it then re-arms after 2 weeks on new weigh-ins only. Stricter settings allowed; loosening only by a clinician | amended (corrected the claim that the 3-week window excludes early water loss; re-arming judges only post-check-in data) |
| Unvalidated Romanian SCOFF | 0003 part 4.1 | **Adopted.** Scored as published, same cut-off, used only as a gate and labelled unvalidated; translated by forward and blind back-translation with both translators recorded. The user may answer the English original or decline (then weight-loss features stay off). PubMed re-searched: still no validated Romanian SCOFF | upheld (two reasoning corrections: alpha 0.618 unconfirmed and not a measure of sensitivity; Nouri meets only the translation half of the authors' criteria) |
| 0005 part 1 enforcement details | 0005 part 1 | **Confirmed as binding.** Output filter (numbers must match the engine's turn result, including knowledge text shown), red-flag word list with engine-owned questions and a zero-miss gate on at least 100 level-3 items, portion contract (picture step or "my usual", one tap at most per meal), explicit now / time zone / knowledge version | amended (reported red-flag cases enter the test set only with per-message consent, in the private store, de-identified; filter log carries no content) |

The same session settled 0013's planning questions Q1–Q14 from the evidence (0013, "Decisions from the evidence"), which made 0013 Accepted. It also updated 0013's leftover premise from unresearched to secondary (strictest authority figures, verification moved to a release gate), and added one interpretation of 0014 decision 8 (prices on the shared list) for Daniel to confirm.

## Correction (2026-12-17, phase 5 review round 4)

The storage audit (storage-sync.md lines 11, 82, 88, 100, 176) cites "area 09 R16" for "keep on device unless the user opts into sync". In research/areas/09-behaviour-safety-regulation.md the label R16 is the no-deficit rule for minors and other risk groups (line 43); the opt-in text is decision rule 16 in "Rules Nouri could implement" (line 140), with the inputs row "Explicit consent per data category (health, conditions, photos, cloud sync)" (line 103). The conclusion (sync is opt-in) stands; only the label was wrong. The audit file is left as written; 0009, the phase 5 spec and the code comments that inherited the label now cite decision rule 16.

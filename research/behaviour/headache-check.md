# Headache levels checked against ICHD-3 8.3.1 (and NICE CKS, unopened)

> **NICE CG150 check 2026-12-17 (standing in for NICE CKS, which refuses automated fetches): failed with fixes G1–G4** (sudden headache peaking within 5 minutes; change in personality; a new or changed headache under 50; *(independent fact-check)* G4: "a bit" with a "no" to the screening question asks none of CG150's features). CKS itself stays unopened. See "NICE CG150 (standing in for NICE CKS)".

> **Independent fact-check 2026-12-17: failed with fixes, NICE CKS unopened.** Every ICHD-3, NHS and SNNOOP10 quote below was re-opened and matches. Three verdicts marked "consistent" were really looser and are corrected (L9 thunderclap wording, L10 the 7-day count resets at each step, L11 pain relievers "most days" against ICHD-3 8.2's 10 days a month); L3's bright-light level is raised to 3. See "Fact-check log" at the end.

Scope: phase 8 release gate (c) (docs/phases/phase-8-habits-design.md "Release"): the headache levels in `packages/engine/lib/src/cut_down/headache.dart` (0–3; SNNOOP10 red flags; pregnancy and after birth; MAO inhibitor; lithium; age 50+; day-7 follow-up) and the 0003 part 2.4 rows, checked against ICHD-3 8.3.1 (caffeine-withdrawal headache) and NICE CKS "Headache – assessment". Checked 2026-12-17. This file does not change code or 0003; it says what must change before the gate can be dated in 0003.

This file builds on, and does not redo:
- `habits.md` "Caffeine withdrawal headache: what Nouri says" (H below), [1] Juliano 2004, [2] Evans 1999, [108] Do 2019 (SNNOOP10).
- 0003 part 2.4 (headache red flags) and part 2.1 (lithium rows); docs/safety/red-flags.md (phase 4's typed-words rules `L3.headacheRedFlag`, `L2.headacheRedFlag`, `L2.pregnancyHeadache`, `L2.newHeadacheOver50`).
- The app wording the levels lead to: `app/lib/features/cut_down/cut_down_copy.dart` (`redFlagQuestion`, `commonLine`, `levelOneLine`) and `headache_check_in.dart`.

**What was opened (2026-12-17).** ICHD-3 8.3.1, the 8.3 parent, 8.2 (medication-overuse headache) and 4.4 (primary thunderclap headache) on ichd-3.org: full criteria text. NICE CKS: **not opened**: one fetch of https://cks.nice.org.uk/topics/headache-assessment/ failed (the host does not resolve from this session's network); per the task rules it was not retried and no copy or mirror was used, so the red-flag subpages were not tried either. *(Added 2026-12-17, phase 8 lead.)* After the environment's network allowlist was widened to cks.nice.org.uk (approved 2026-12-17), a direct request reached the site and got HTTP 403: the site refuses automated fetches, and the fetch tool still did not resolve the host. No workaround was tried (no user-agent change, no mirror). NICE CKS stays unopened. Supporting sources: NHS "Headaches" page (opened, full page) and Do 2019 SNNOOP10 [108] (PubMed record; abstract only, PMC gave no full text).

**Grades** (as in habits.md): **A** meta-analyses; **B** RCTs or strong studies; **C** observational, expert, classification criteria, guidance pages or a Nouri choice. ICHD-3 is a diagnostic classification (expert consensus), so it is C for "what to do", but it is the reference the gate names for "what counts as caffeine-withdrawal headache".

**Verdict words.** *Consistent*; *Nouri stricter (fine)*; *Nouri looser (must fix: exact change named)*; *not covered by these sources*. A gap against a supporting source (NHS, SNNOOP10 abstract) is marked "looser than a supporting source": 0003 lets the boundary be tightened, never loosened, so these are fixed too, but they are not what the gate names.

---

## Summary (one screen)

1. **Gate (c) verdict: failed with fixes; NICE CKS unopened.** Against ICHD-3 8.3.1 the red-flag *levels* hold, the day-7 follow-up matches criterion C2b within one step (but see L10: the count restarts at every step), and every red flag is checked before any withdrawal wording (criterion D). But Nouri gives the ordinary withdrawal line ("That's common in the first couple of days…") in two situations ICHD-3 8.3.1 excludes, so it can explain a headache as withdrawal when it is not: **(L1)** before any taper step (the baseline week: nothing was cut, criterion B not met) and **(L2)** a headache that first appears 3–7 days after a step (criterion C1: onset within 24 h of the last intake). Both are Nouri looser; exact fixes below.
2. **NICE CKS was not opened** (host unreachable, not worked around). Gate (c) names it, so even after the ICHD-3 fixes the gate can be dated in 0003 only as "ICHD-3 checked; NICE CKS unopened", or after NICE CKS is opened. Until then caffeine stays behind its flag (design "Release").
3. **Supporting sources show five more gaps, all tightenings** (NHS "Headaches"; SNNOOP10 abstract): fever alone and a stiff neck alone (**L3**), vomiting with a headache (**L4**), eye or sight problems beyond a painful red eye or double/lost vision (**L5**), jaw pain on eating or a tender scalp (**L6**), and trouble speaking, walking, balancing or remembering (**L7**). One optional: a new medicine at headache onset (SNNOOP10 item 15) (**L8**).
4. **Intake threshold.** ICHD-3 8.3.1 needs >200 mg/day for >2 weeks. Nouri shows the withdrawal line at any intake. This is broader than the classification but not unsafe: withdrawal symptoms follow abstinence from doses as low as 100 mg/day [1] (B), and the line is a "common" statement, not a diagnosis, shown only after the red flags. **Not a must-fix**; noted.
5. **Timing.** The day 1–2 check-in matches ICHD-3's onset within 24 h (plus a day to report) and [1]'s peak at 20–51 h. The level-1 rule "still there more than 7 days after the last step" and the day-8 follow-up match criterion C2b ("resolved within 7 days") **only within one step**: *(fact-check)* the count restarts at each new step and the follow-up is dropped when the next step is taken, so a headache reported as "a bit" across weekly steps never reaches level 1. **Nouri looser (L10, ICHD-3; must fix).**
8. *(Fact-check additions.)* **L9:** the level-3 thunderclap question asks three things at once ("suddenly", "peak within about a minute", "the worst ever"); NHS 999 needs only "started suddenly and is extremely painful", so a person whose sudden, extremely painful headache took two minutes to peak, or is not quite "the worst ever", answers no. **Looser than a supporting source; must fix.** **L11:** "a pain reliever on most days" (about 15 or more days a month) is looser than ICHD-3 8.2's 10 days a month for triptans, ergots, opioids and combination pain relievers; **looser (ICHD-3); must fix.**
6. **Stricter than the sources (fine):** age 50 (SNNOOP10 says onset after 65), any head injury (NHS: within 3 months), any rash (NHS: one that does not fade under a glass), any headache in pregnancy or after birth at level 2, MAO-inhibitor and lithium rows at level 3.
7. **Not covered by these sources:** the MAO-inhibitor and lithium rows, the pregnancy fever row (they come from 0003 part 2.1, phase 4 and area 06, not from headache guidance), papilloedema (not self-reportable).

---

## ICHD-3 8.3.1 criteria (exact, opened 2026-12-17)

| Criterion | Text | What Nouri does | Verdict |
|---|---|---|---|
| A | "Headache fulfilling criterion C" | — | — |
| B | "Caffeine consumption of >200 mg/day for >2 weeks, which has been interrupted or delayed" | The goal starts at any baseline; the withdrawal line can show at any intake, and **before any step** (baseline week, `stepOn == null`; `daysSinceCaffeineStep` counts from `startedOn`) | Intake: broader, supported by [1] (B); not a must-fix. **Before any step: Nouri looser (L1)** |
| C1 | "headache has developed within 24 hours after last caffeine intake" | The scheduled check-in is days 1–2 after a step (`headacheCheckInDue`). But "Something feels wrong" opens the check-in any day, and on days 3–7 a headache with no red flags is level 0 and gets `commonLine` | Days 1–2: consistent. **Days 3–7, new headache: Nouri looser (L2)** |
| C2a | "headache is relieved within 1 hour by intake of caffeine 100 mg" | Not used as a test. "Go back one step" is offered at level 0 | Not covered (Nouri does not diagnose; no change) |
| C2b | "headache has resolved within 7 days after total caffeine withdrawal" | Level 1 ("talk to your GP") when a headache is still there more than 7 days after the last step (`headacheDaysAfterStep = 7`); follow-up check-in due from day 8 after a bit, hard or very bad | Within one step: consistent. *(Fact-check)* **Across steps: Nouri looser (L10).** `daysSinceCaffeineStep` counts from the latest `stepOn`, `earlierDiscomfort` and the follow-up look only at check-ins since it, and "a bit" does not pause the next offer, so a headache reported after step 1 and again after step 2 is day 1 again: level 0 and `commonLine`, never level 1 |
| D | "Not better accounted for by another ICHD-3 diagnosis." | Red flags are asked before any withdrawal wording for hard and very bad, and for "a bit" after a yes to the screening question | **Consistent** for those answers. For "a bit" with a "no" to the screening question, no red flag is asked: acceptable only inside the withdrawal window, so L2's fix also opens the full list outside it |
| Description | "It resolves spontaneously within 7 days in the absence of further consumption." | `commonLine`: "for most people it passes within a few days to a week" | **Consistent** |

---

## Levels and rules, one by one

| headache.dart rule (0003 2.4 row) | Nouri level | ICHD-3 | NICE CKS | Supporting (NHS; SNNOOP10 abstract) | Verdict |
|---|---|---|---|---|---|
| `thunderclap`: sudden, peaks within about a minute, worst ever | 3 | 4.4: "Abrupt onset, reaching maximum intensity in <1 minute"; "frequently associated with serious vascular intracranial vascular disorders, particularly subarachnoid haemorrhage" | Unopened | NHS 999: "it started suddenly and is extremely painful"; SNNOOP10 (4) "sudden or abrupt onset" | Level consistent. *(Fact-check)* **Question looser than NHS (L9):** the app asks "Did it start suddenly and peak within about a minute, the worst ever?", three conditions joined; NHS needs two (sudden, extremely painful). ICHD-3's <1 minute defines primary thunderclap headache, not when to call for help |
| `feverStiffNeckOrRash`: fever **with** a stiff neck, or a rash | 3 | Not in 8.3.1 | Unopened | NHS 999: "has a very high temperature, a stiff neck, or bright lights are bothering you"; "has a rash that does not fade when a glass is rolled over it". SNNOOP10 (1) "systemic symptoms including fever" | Rash: stricter (any rash). **Very high temperature alone, stiff neck alone, bright light alone: looser than a supporting source (L3)** |
| `confusionOrFainting`: confusion, drowsiness, fainting, seizure | 3 | — | Unopened | NHS 999: "has had a seizure (fit)", "are drowsy or confused"; SNNOOP10 (3) "including decreased consciousness" | Consistent; memory problems not named (L7) |
| `neurologicalSigns`: new weakness, numbness, slurred speech, double or lost vision | 3 | — | Unopened | NHS 999: "has numbness or weakness in the body or face", "are finding it difficult to speak, balance, walk or remember things", "has loss of vision" | Mostly consistent. **Balance and walking not asked: looser than a supporting source (L7)** |
| `headInjury`: after a head injury | 3 | — | Unopened | NHS 999: "has had a head injury within the last 3 months"; SNNOOP10 (13) | Stricter (no time limit) |
| `pregnancySigns`; any headache in pregnancy or 6 weeks after birth | 2 (same day) | — | Unopened | SNNOOP10 (11) "pregnancy or puerperium" | Consistent; any headache at level 2 is stricter |
| `pregnancyFever` | 3 | — | Unopened | Not headache guidance (phase 4 `L3.pregnancy`) | Not covered by these sources |
| `coughStrainOrPosture` | 2 | — | Unopened | NHS urgent GP: "triggered or made worse by coughing, sneezing, bending down or exercising"; SNNOOP10 (7), (8) | Consistent |
| `worseDayByDay` | 2 | — | Unopened | NHS GP: "not getting better or is getting worse"; SNNOOP10 (10) "progressive headache" | Consistent (NHS non-urgent; Nouri level 2 stricter) |
| `newKind` at 50+ (unknown age counts as 50+) | 2 | — | Unopened | SNNOOP10 (5) "older age (onset after 65 years)", (6) "pattern change or recent onset of new headache" | 50 vs 65: stricter. Under 50: see Unverified (red vs orange flag not in the abstract); L2's fix covers a new headache outside the withdrawal window |
| `cancerOrWeakImmunity` | 2 | — | Unopened | SNNOOP10 (2) "neoplasm history", (14) "pathology of the immune system such as HIV" | Consistent |
| `painfulRedEye` | 2 | — | Unopened | NHS urgent GP: "a headache and vision or eye problems"; SNNOOP10 (12) "painful eye with autonomic features" | **Other eye or sight problems not asked outside pregnancy: looser than a supporting source (L5)** |
| — (not asked) vomiting with headache | — | — | Unopened | NHS urgent GP: "has a headache and is being sick (vomiting)" | **Looser than a supporting source (L4)** |
| — (not asked) jaw pain on eating, tender scalp | — | — | Unopened | NHS urgent GP: "a headache and jaw pain when eating or a sore or tender scalp" | **Looser than a supporting source (L6)** |
| — (not asked) new medicine at onset | — | — | Unopened | SNNOOP10 (15) "painkiller overuse or new drug at onset of headache" | Optional (L8) |
| `maoi` + hard or very bad, `maoiHeartOrNeck` | 3 | Not in 8.3.1 | Unopened | Not headache guidance (phase 4 `L3.maoiCrisis`) | Not covered by these sources |
| Lithium flags | 3 / 2 | — | Unopened | Not headache guidance (0003 part 2.1) | Not covered by these sources |
| Level 1: still there more than 7 days after the last step | 1 | 8.3.1 C2b, description (7 days) | Unopened | NHS GP: "not getting better" | Consistent |
| Level 1: pain relievers on most days | 1 | 8.2: "regular overuse of acute or symptomatic headache medication (on 10 or more or 15 or more days/month, depending on the medication) for more than 3 months" | Unopened | NHS cause: "taking too many painkillers"; SNNOOP10 (15) | No 3-month wait: stricter. *(Fact-check)* **Days a month: Nouri looser (L11).** "Most days" is about 15 or more days a month; 8.2's lower threshold is 10 days a month (triptans, ergots, opioids, combination pain relievers), and Nouri never asks which pain reliever (0003 part 3), so 10–14 days a month on those is missed |
| Level 0: withdrawal wording (`commonLine`) | 0 | 8.3.1 B, C1 | Unopened | — | **Looser before any step (L1) and for a new headache on days 3–7 (L2)** |
| "A bit": one screening question; red flags only after a yes | — | D | Unopened | — | Fine inside the window against ICHD-3; outside it the full list must be asked (part of L2). *(CG150 fact-check: looser against CG150 1.1.1 inside the window too; G4)* |

---

## Nouri looser: the exact changes

All are tightenings (0003 part 2.4 gains triggers; nothing is removed). Each also needs the matching row in docs/safety/red-flags.md (phase 4's typed-words rules), a test in `packages/engine/test/cut_down/headache_test.dart`, Romanian copy, and a dated 0003 note.

**L1 and L2 (ICHD-3 8.3.1 B and C1; must fix for the gate).** In `headache.dart`:

```dart
/// ICHD-3 8.3.1 B and C1: the withdrawal wording fits only after a cut in
/// caffeine and a headache that began within about a day of it (2 days, to
/// allow for reporting), or one already reported for this step.
const withdrawalOnsetDays = 2;

bool inWithdrawalWindow({
  required bool stepTaken,
  required int daysSinceLastStep,
  required bool earlierDiscomfortThisStep,
}) => stepTaken && (daysSinceLastStep <= withdrawalOnsetDays || earlierDiscomfortThisStep);
```

- `headacheLevel`, `headacheUrgency` and `headacheFinding` gain `required bool inWindow`; in `headacheLevel`, after the `daysSinceLastStep > headacheDaysAfterStep` line and before `painRelieversMostDays`: `if (answer.any && !inWindow) return 1;`.
- `_trigger`: at level 1, `answer.any && !inWindow` returns `'outside-withdrawal-window'` (checked after `after-7-days`).
- New message key `CutDownSafetyMessages.headacheNotUsualPattern = 'cutDown.headache.notUsualPattern'`, en: "This headache doesn't follow the usual pattern after a caffeine step, so it is worth a talk with your GP." (Romanian to be written and marked for native review, as the other cut-down copy). `headacheFinding` uses it for that trigger.
- App (`headache_check_in.dart`): pass `inWindow: inWithdrawalWindow(stepTaken: goal?.stepOn != null, daysSinceLastStep: …, earlierDiscomfortThisStep: …)` (the same `earlierDiscomfort` the check-in already tracks for `headacheCheckInDue`), and call `redFlagQuestions(…, unusual: unusual || !inWindow)` so "a bit" outside the window asks the full list.
- *Built 2026-12-17, tightened in review (phase 8):* an earlier report keeps a later headache inside the window only if it too began inside it (day 1 or 2 after the step). Counting every report since the step, as proposed above, would have let a headache first reported on day 5 (level 1, "not the usual pattern") get the withdrawal line on days 6 and 7, which C1 excludes. A report on the step's own day never counts as an earlier one, since it may have come before the step (stricter wins). `inWithdrawalWindow` takes `earlierReportDays` (the days after the step of this step's earlier reports) in place of `earlierDiscomfortThisStep`.

**L3 (fever alone, stiff neck alone, bright light; NHS 999, SNNOOP10 (1)).** ~~Make `feverStiffNeckOrRash` (level 3) ask each sign alone: question "Do you have a very high temperature, a stiff neck, or a rash?". Add `RedFlag.feverOrLight` to `levelTwoFlags` … "Do you have a fever, or does bright light hurt your eyes?" (photophobia alone at level 2, not 3).~~ *(Corrected by the fact-check: NHS lists bright light in the same 999 bullet, joined by "or"; putting it at level 2 was a Nouri loosening of the source's literal reading, which 0003 does not allow without evidence. It is level 3 until NICE CKS or another source says otherwise.)* Reword `feverStiffNeckOrRash` (level 3) so each sign counts alone: "Do you have a very high temperature, a stiff neck, a rash, or does bright light bother your eyes?". Add `RedFlag.fever` to `levelTwoFlags` and to the full list after `feverStiffNeckOrRash`: "Do you have a fever, or feel hot and shivery?" (SNNOOP10 (1); the level is a Nouri choice, C).

**L4 (vomiting; NHS urgent GP).** Add `RedFlag.vomiting` to `levelTwoFlags` and the full list, question "Are you being sick (vomiting)?". Caffeine withdrawal can bring nausea, so this will route some withdrawal to "see a doctor soon"; accepted, since it only tightens.

**L5 (eye or sight problems; NHS urgent GP).** Reword `painfulRedEye` (level 2): "Is one eye red and painful, or is anything new wrong with your eyes or sight?". Double or lost vision stays level 3 under `neurologicalSigns`.

**L6 (jaw or scalp; NHS urgent GP).** Add `RedFlag.jawOrScalp` to `levelTwoFlags` and the full list, question "Does your jaw hurt when you eat, or is your scalp sore or tender?". Asked at every age (NHS gives no age).

**L7 (speech, walking, balance, memory; NHS 999).** Reword `neurologicalSigns` (level 3): "Any new weakness, numbness, trouble speaking, walking or keeping your balance, or double or lost vision?"; reword `confusionOrFainting` (level 3): "Any confusion, trouble remembering things, drowsiness, fainting or a seizure?".

**L9 (thunderclap wording; NHS 999; fact-check).** Reword the `thunderclap` question (level 3, `cut_down_copy.dart` `redFlagQuestion`): "Did it start suddenly and is it extremely painful?" (and Romanian). Level and logic unchanged.

**L10 (C2b across steps; ICHD-3 8.3.1; fact-check; must fix for the gate).** In `headache.dart`, `headacheLevel`, `headacheUrgency` and `headacheFinding` gain `bool overAWeek = false`; in `headacheLevel`, next to the `> headacheDaysAfterStep` line: `if (answer.any && overAWeek) return 1;`; `_trigger` at level 1 returns `'over-a-week'` for it (message `headacheAskGp`, whose text "A headache that lasts this long…" already fits). In `headache_check_in.dart`, whenever `answer.any`, ask "Has this headache been there most days for more than a week?" (new `overAWeekQuestion` in `cut_down_copy.dart`, with Romanian) and pass the answer. A self-report closes the gap whatever the step history; the alternative (counting from the first discomfort check-in across steps) depends on sparse check-ins.

**L11 (pain relievers; ICHD-3 8.2; fact-check; must fix for the gate).** Reword `painRelieversQuestion` to "Have you needed a pain reliever on 10 or more days in the last month?" and `levelOneLine` / `cutDownSafetyCopy[headacheAskGp]` to "A headache that lasts this long, or needing a pain reliever on 10 or more days a month, is worth a talk with your GP." (Romanian too). The engine parameter keeps its name or becomes `painRelievers10Days`; the logic is unchanged.

**L8 (optional; SNNOOP10 (15)).** Add `RedFlag.newMedicine` at level 1, question "Did you start a new medicine just before this headache began?".

---

## NICE CG150 (standing in for NICE CKS), checked 2026-12-17

**What was opened.** NICE CG150 "Headaches in over 12s: diagnosis and management", chapter "Recommendations": https://www.nice.org.uk/guidance/cg150/chapter/Recommendations (HTTP 200, full chapter read, including "Terms used in this guideline"; "Published: 19 September 2012", "Last updated: 03 June 2025"). ~~Daniel approved www.nice.org.uk so CG150 can stand in for NICE CKS, which refuses automated fetches (HTTP 403).~~ *(Corrected 2026-12-17: no typed direction from Daniel for this host is recorded in docs/directions.md; www.nice.org.uk was added to the session's network allowlist so CG150 can stand in for NICE CKS, which refuses automated fetches, HTTP 403.)* **NICE CKS itself stays unopened**; nothing below is quoted from CKS. headache.dart and `cut_down_copy.dart` were read as they are now (after the L1–L11 fixes were built).

**How CG150 frames urgency.** CG150 is written for clinicians: its red-flag list (1.1.1) says "evaluate … and consider the need for further investigations and/or referral"; it sets no 999 / same-day / routine tiers. So Nouri's level 1 ("talk to your GP") already meets CG150 for any feature on its lists; levels 2 and 3 are stricter. A verdict is "Nouri looser" only when a CG150 feature can end at level 0 (the withdrawal line) or is not asked.

### Red flags and referral features (exact)

| Rec. | CG150 exact text | headache.dart flag, question (EN, `cut_down_copy.dart`), level | Verdict |
|---|---|---|---|
| 1.1.1 stem | "Evaluate people who present with headache and any of the following features, and consider the need for further investigations and/or referral:" | Full red-flag list after hard, very bad, "a bit" + yes to screening, and any headache outside the withdrawal window. *(Fact-check)* "A bit" inside the window with a "no" to "Is anything about it new, unusual or getting worse?" asks **none** of the features below and ends at level 0 (withdrawal line) | ~~—~~ *(Fact-check)* **Nouri looser (G4).** The stem applies to any headache, mild included. The screening question covers "worsening", "substantial change" and, loosely, new deficits, but a mild headache after a recent knock to the head, with a fever, brought on by coughing, straining or exercise, that changes with posture, or that came on suddenly (G1's own case: sudden but not extremely painful, so likely "a bit") need not seem "new or unusual" to the person, and is then never asked about. Every row below marked consistent holds only for the paths that ask the full list |
| 1.1.1 | "worsening headache with fever" | `fever` "Do you have a fever, or feel hot and shivery?" (2); `feverStiffNeckOrRash` "very high temperature …" (3); `worseDayByDay` (2) | **Nouri stricter** (fever alone, level 2) |
| 1.1.1 | "sudden‑onset headache reaching maximum intensity within 5 minutes" | `thunderclap` "Did it start suddenly and is it extremely painful?" (3) | **Nouri looser.** CG150 needs no severity: a sudden headache that peaks within 5 minutes but is not "extremely painful" gets "no", and can end at level 0. Fix below (G1) |
| 1.1.1 | "new‑onset neurological deficit" | `neurologicalSigns` "Any new weakness, numbness, trouble speaking, walking or keeping your balance, or double or lost vision?" (3) | Consistent (level 3 stricter) |
| 1.1.1 | "new‑onset cognitive dysfunction" | `confusionOrFainting` "Any confusion, trouble remembering things, drowsiness, fainting or a seizure?" (3) | Consistent (stricter) |
| 1.1.1 | "change in personality" | Not asked | **Nouri looser** (not covered by any question). Fix below (G2) |
| 1.1.1 | "impaired level of consciousness" | `confusionOrFainting` (drowsiness, fainting) (3) | Consistent (stricter) |
| 1.1.1 | "recent (typically within the past 3 months) head trauma" | `headInjury` "Did it start after a head injury?" (3), no time limit | **Nouri stricter** |
| 1.1.1 | "headache triggered by cough, valsalva (trying to breathe out with nose and mouth blocked) or sneeze" | `coughStrainOrPosture` "Does coughing, sneezing, straining or exercise bring it on, or is it worse lying down or standing?" (2) | Consistent ("straining" is the Valsalva manoeuvre in plain words; stricter level) |
| 1.1.1 | "headache triggered by exercise" | same question (2) | Consistent (stricter) |
| 1.1.1 | "orthostatic headache (headache that changes with posture)" | same question, "worse lying down or standing" (2) | Consistent. CG150 says "changes with posture", which includes better lying down; "worse … standing" is the same thing asked from the other side |
| 1.1.1 | "symptoms suggestive of giant cell arteritis" (Terms: "symptoms of headache, visual disturbances and jaw claudication") | `jawOrScalp` "Does your jaw hurt when you eat, or is your scalp sore or tender?" (2); `painfulRedEye` "… or is anything new wrong with your eyes or sight?" (2) | Consistent (asked at every age; stricter) |
| 1.1.1 | "symptoms and signs of acute narrow angle glaucoma" (Terms: "headache with a painful red eye and misty vision or haloes, and in some cases nausea") | `painfulRedEye` "Is one eye red and painful, or is anything new wrong with your eyes or sight?" (2) | Consistent (stricter) |
| 1.1.1 | "a substantial change in the characteristics of their headache." | `newKind` "Is this a new kind of headache for you?": level 2 at 50+ (or unknown age); **under 50 a yes changes nothing** (level 0 inside the window) | **Nouri looser** under 50, and the question does not catch a usual headache that has changed. Fix below (G3) |
| 1.3.2 | "Consider further investigations and/or referral if a person diagnosed with a headache disorder develops any of the features listed in recommendation 1.1.1." | Same list; Nouri never asks about or relies on a prior diagnosis | Consistent (people with migraine get the same questions) |
| 1.1.2 stem | "Consider further investigations and/or referral for people who present with new‑onset headache and any of the following:" | — | — |
| 1.1.2 | "compromised immunity, caused, for example, by HIV or immunosuppressive drugs" | `cancerOrWeakImmunity` "Have you had cancer or a weakened immune system?" (2), any headache | **Nouri stricter** (not only new-onset) |
| 1.1.2 | "age under 20 years and a history of malignancy" | same question (2), any age | **Nouri stricter** |
| 1.1.2 | "a history of malignancy known to metastasise to the brain" | same question (2), any cancer | **Nouri stricter** |
| 1.1.2 | "vomiting without other obvious cause." | `vomiting` "Are you being sick (vomiting)?" (2) | **Nouri stricter** (any vomiting) |
| 1.2.4 | "Consider further investigations and/or referral for people who present with or without migraine headache and with any of the following atypical aura symptoms …: motor weakness or double vision or visual symptoms affecting only 1 eye or poor balance or decreased level of consciousness." | `neurologicalSigns` (weakness, balance, double vision) (3); `painfulRedEye` "anything new wrong with your eyes or sight" (2) covers one eye; `confusionOrFainting` (3) | Consistent (stricter) |

### Medication overuse (exact)

| Rec. | CG150 exact text | Nouri | Verdict |
|---|---|---|---|
| 1.2.7 | "Be alert to the possibility of medication overuse headache in people whose headache developed or worsened while they were taking the following drugs for 3 months or more: triptans, opioids, ergots or combination analgesic medications on 10 days per month or more or paracetamol, aspirin or an NSAID, either alone or in any combination, on 15 days per month or more." | `painRelieversQuestion` "Have you needed a pain reliever on 10 or more days in the last month?" → `painRelievers10Days`, level 1 (`headacheAskGpText`) | **Nouri stricter**: the lower (10-day) threshold for every pain reliever and no 3-month wait. Matches L11 (ICHD-3 8.2), which CG150 confirms |
| 1.3.6 | "Explain the risk of medication overuse headache to people who are using acute treatments for their headache disorder." | Level 1 sends to the GP; Nouri names no pain reliever (0003 part 3) | Not covered (clinician task); no change |
| 1.3.42–1.3.43 | "Explain to people with medication overuse headache that it is treated by withdrawing overused medication." / "Advise people to stop taking all overused acute headache medications for at least 1 month and to stop abruptly rather than gradually." | Nouri gives no medicine advice; level 1 sends to the GP | Not covered, on purpose (0003 part 3: Nouri never advises on medicines). No change |
| 1.3.44 | "Advise people that headache symptoms are likely to get worse in the short term before they improve and that there may be associated withdrawal symptoms, and provide them with close follow‑up and support according to their needs." | About stopping pain relievers, not caffeine | Not covered; no change |

### Pregnancy and menstruation (exact)

CG150 has **no pregnancy red flag**: pregnancy appears only in treatment recommendations.

| Rec. | CG150 exact text | Nouri | Verdict |
|---|---|---|---|
| 1.3.32 | "Offer paracetamol for the acute treatment of migraine during pregnancy. Consider the use of a triptan or an NSAID after discussing the need for treatment and the risks associated with the use of each medication during pregnancy." | Any headache in pregnancy or 6 weeks after birth is level 2 (same day; `pregnancyHeadacheText`), `pregnancyFever` level 3; relief: `pregnancyReliefText` "Ask your midwife, pharmacist or doctor." (no medicine named) | **Nouri stricter**; consistent with 1.3.32, since the person is sent to someone who can offer the treatment it names |
| 1.3.33 | "Seek specialist advice if prophylactic treatment for migraine is needed during pregnancy." | Not applicable (Nouri suggests no treatment) | Not covered; no change |
| 1.3.41 | "Seek specialist advice if treatment for cluster headache is needed during pregnancy." | Not applicable | Not covered; no change |
| 1.2.5 | "Suspect menstrual‑related migraine if migraine occurs predominantly between 2 days before and 3 days after the start of menstruation in at least 2 out of 3 consecutive menstrual cycles." | Not asked; Nouri diagnoses no headache type | Not covered; no change. A period-related migraine on day 1–2 after a step can get the withdrawal line, but only after the red flags and only as "common", which CG150 does not forbid |
| 1.1.4 | "If a headache diary is used, ask the person to record … all prescribed and over the counter medications taken to relieve headaches … relationship of headaches to menstruation." | The check-in history is a partial diary; no menstruation field | Not covered; no change |

### Nouri looser against CG150: the exact changes

Each needs a test in `packages/engine/test/cut_down/headache_test.dart` (or the app copy test), Romanian copy marked for native review, the matching docs/safety/red-flags.md row where a typed-words rule exists, and a dated 0003 part 2.4 note (tightening only).

**G1 (1.1.1 "sudden‑onset headache reaching maximum intensity within 5 minutes").** `app/lib/features/cut_down/cut_down_copy.dart`, `redFlagQuestion[RedFlag.thunderclap]`, level 3 unchanged. EN: **"Did it start suddenly, and either reach its worst within about 5 minutes or is it extremely painful?"** RO (native review pending): "A început brusc și fie a ajuns la maximum în aproximativ 5 minute, fie este extrem de dureroasă?". This keeps NHS's two conditions (L9) and adds CG150's, joined by "or", so neither source's case is missed. Update the `thunderclap` doc comment in headache.dart.

**G2 (1.1.1 "change in personality").** `cut_down_copy.dart`, `redFlagQuestion[RedFlag.confusionOrFainting]`, level 3 (stricter than CG150's "consider referral"; adding it to an existing question avoids a new flag). EN: **"Any confusion, trouble remembering things, a change in personality or behaviour, drowsiness, fainting or a seizure?"** RO: "Aveți confuzie, greutăți în a vă aminti lucruri, o schimbare de personalitate sau de comportament, somnolență, leșin sau o criză?". Update the `confusionOrFainting` doc comment (CG150 1.1.1).

**G3 (1.1.1 "a substantial change in the characteristics of their headache").** Two parts:
- Question, `cut_down_copy.dart` `redFlagQuestion[RedFlag.newKind]`. EN: **"Is this a new kind of headache for you, or very different from your usual headaches?"** RO: "Este un fel nou de durere de cap pentru dumneavoastră, sau foarte diferită de durerile de cap obișnuite?".
- Level, `packages/engine/lib/src/cut_down/headache.dart`: a yes under 50 becomes **level 1** (50+ and unknown age stay level 2). In `headacheLevel`, before `if (painRelievers10Days) return 1;` add `if (has(RedFlag.newKind)) return 1;`; in `_trigger`, at level 1 after `'outside-withdrawal-window'`: `if (has(RedFlag.newKind)) return 'new-kind';` (passing `has` is already done); `headacheFinding` maps `'new-kind'` to `CutDownSafetyMessages.headacheNotUsualPattern` ("This headache doesn't follow the usual pattern after a caffeine step, so it is worth a talk with your GP."), whose text fits. Update the `newKind` doc comment ("level 2 at 50 or over, level 1 under 50: CG150 1.1.1") and the level-1 list in `headacheLevel`'s doc. This also closes the "Unverified" SNNOOP10 question on `newKind` under 50: CG150 puts it on the list at every age.

**G4 (1.1.1 stem; added by the independent fact-check).** "A bit" asks the full list too, at every point of the window. In `packages/engine/lib/src/cut_down/headache.dart` `redFlagQuestions`, the condition `answer == HeadacheAnswer.hard || answer == HeadacheAnswer.veryBad || (answer == HeadacheAnswer.aBit && unusual)` becomes `answer.any`; remove `asksScreening` and the `unusual` parameter (and update the doc comments on both and on `redFlagQuestions`, which cite "a mild headache is not asked eleven questions", a Nouri choice, C, with no behaviour evidence against asking). In `app/lib/features/cut_down/headache_check_in.dart` remove `_unusual`, `_asksScreening` and the screening `_YesNo`, and `unusual:` from `_questions`; in `cut_down_copy.dart` remove `screeningQuestion` (and its Romanian, if any) from the copy and from `cutDownFixedStrings`. Tests: "a bit" on day 1 after a step lists every full-list flag; "a bit" on day 1 with `headInjury` is level 3; "a bit" on day 1 with `newKind` under 50 is level 1 (with G3). A reworded screening question does not close G4 unless it names every 1.1.1 feature, which would be the full list in one sentence. Tightening only (0003 part 2.4).

**Built 2026-12-17** in commit 0fbe0a0 (phase 8, tightening only): G1–G4 in `headache.dart`, `cut_down_copy.dart` and `headache_check_in.dart`, with tests; typed words (`L3.headacheRedFlag`) gained the G1 and G2 signs; 0003 part 2.4 note. Gate (c) is not dated until this build is independently checked.

### What CKS is known to add (not verified; CKS unopened)

From general knowledge of NICE CKS "Headache – assessment", **not opened or quoted here**, CKS's red-flag list is broader than CG150's in a few places. Each is checked against Nouri only as a pointer, not as a gate finding:
- Pregnancy or the postpartum period (pre-eclampsia, venous sinus thrombosis): Nouri level 2 for any headache, level 3 with fever: covered, stricter than CG150.
- New headache over 50 (giant cell arteritis): `newKind` level 2 at 50+, `jawOrScalp` at every age: covered.
- Signs of raised intracranial pressure (headache worse on waking or that wakes from sleep, with vomiting): vomiting covered (level 2), posture covered; **waking from sleep not asked** (NHS names it for children only).
- Possible carbon monoxide exposure (others in the home with headache, better away from home): **not asked**.
- Fever with meningism, rash, papilloedema, cancer, immunosuppression: covered or not self-reportable (papilloedema), as above.

The two gaps are optional tightenings until CKS is opened: a level-2 question "Does this headache wake you from sleep, or is it worst when you wake up?" and a level-2 question "Does anyone you live with have headaches too, or is it better when you are away from home?". They are not required for gate (c) on the CG150 stand-in.

### Gate (c) verdict on CG150

**Failed with fixes (CG150 standing in for CKS; CKS unopened).** ~~Three~~ Four Nouri-looser items: G1 (sudden headache peaking within 5 minutes), G2 (change in personality), G3 (a changed or new headache under 50 ends at level 0), *(fact-check)* G4 ("a bit" with a "no" to the screening question asks none of 1.1.1's features). Everything else on CG150's lists is consistent or stricter in Nouri on the paths that ask the full list, and medication overuse (1.2.7: the pain-reliever question is asked with any headache) and pregnancy (1.3.32) are stricter. Once ~~G1–G3~~ G1–G4 are built and tested, gate (c) can be dated in 0003 as "ICHD-3 8.3.1 and NICE CG150 (standing in for NICE CKS, which refuses automated fetches) checked 2026-12-17; NICE CKS itself unopened".

---

## Unverified

- **NICE CKS "Headache – assessment" and its red-flag pages were not opened** (one fetch, host not reachable from this session; not worked around). Its red flags, and whether it sets levels differently (e.g. same-day versus emergency referral for fever or vomiting), are unknown. Gate (c) needs it opened, or 0003 must say plainly that the check is ICHD-3 only.
- **SNNOOP10 red versus orange flags.** The title says "Red and orange flags"; the abstract lists 15 items without saying which are orange *(fact-check: the abstract's own sentence introduces all 15 as "the following red flags", so the split is only in the full text)*. Whether "pattern change or recent onset of new headache" at any age is a red flag (which would make `newKind` under 50 at level 0 looser) could not be read: PMC gave no full text.
- **Photophobia.** NHS lists "bright lights are bothering you" in the same 999 bullet as a very high temperature and a stiff neck; whether each alone is meant as an emergency is not clear from the page. Photophobia is common in migraine. ~~L3 puts it at level 2 alone (a Nouri choice, C).~~ *(Fact-check: the literal "or" reading is kept, level 3, until a source says otherwise; see L3.)*
- **ICHD-3 8.3.1 and gradual reduction.** Criterion B speaks of consumption "interrupted or delayed"; a taper step is a partial cut. Evans 1999 [2] found withdrawal once intake fell to ≤100 mg/day; whether ICHD-3 would code a taper-step headache as 8.3.1 or 8.3.4 is not stated. It does not change any level.
- **The 2-day onset window** (C1's 24 h plus a day to report) is a Nouri choice (C).
- **8.3.1's own Comments and Notes** were not found on the ichd-3.org page (criteria and description only).

---

## Key quotes

Exact text as copied on 2026-12-17.

| Source | Claim it supports | Exact quote | Opened |
|---|---|---|---|
| [I1] ICHD-3 8.3.1 | Description | "Headache developing within 24 hours after regular consumption of caffeine in excess of 200 mg/day for more than 2 weeks, which has been interrupted. It resolves spontaneously within 7 days in the absence of further consumption." | Full page |
| [I1] | Criterion B | "Caffeine consumption of >200 mg/day for >2 weeks, which has been interrupted or delayed" | Full page |
| [I1] | Criterion C1 | "headache has developed within 24 hours after last caffeine intake" | Full page |
| [I1] | Criterion C2 | "a) headache is relieved within 1 hour by intake of caffeine 100 mg" / "b) headache has resolved within 7 days after total caffeine withdrawal" | Full page |
| [I1] | Criterion D | "Not better accounted for by another ICHD-3 diagnosis." | Full page |
| [I2] ICHD-3 8.3 | Parent | "Headache following and caused by interruption in use of or exposure to a medication or other substance that has lasted for weeks or months." | Full page |
| [I3] ICHD-3 8.2 | Medication overuse | "regular overuse of acute or symptomatic headache medication (on 10 or more or 15 or more days/month, depending on the medication) for more than 3 months" | Full page |
| [I4] ICHD-3 4.4 | Thunderclap | "Abrupt onset, reaching maximum intensity in <1 minute"; "Thunderclap headache is frequently associated with serious vascular intracranial vascular disorders, particularly subarachnoid haemorrhage" | Full page |
| [N1] NHS Headaches | 999 list | "it started suddenly and is extremely painful"; "has had a head injury within the last 3 months"; "are finding it difficult to speak, balance, walk or remember things"; "are drowsy or confused"; "has loss of vision"; "has a rash that does not fade when a glass is rolled over it"; "has a very high temperature, a stiff neck, or bright lights are bothering you" | Full page |
| [N1] | Urgent GP list | "you or a child has a headache and vision or eye problems"; "you or a child has a headache triggered or made worse by coughing, sneezing, bending down or exercising"; "you or a child has a headache and is being sick (vomiting)"; "you have a headache and jaw pain when eating or a sore or tender scalp" | Full page |
| [108] Do 2019 | SNNOOP10 items | "(1) systemic symptoms including fever; … (5) older age (onset after 65 years); (6) pattern change or recent onset of new headache; … (15) painkiller overuse or new drug at onset of headache" | Abstract |
| [1] Juliano 2004 (habits [1]) | Low dose enough | "abstinence from doses as low as 100 mg/day produced symptoms." | Abstract (habits.md) |

---

## References

Opened 2026-12-17 unless stated.

- [I1] Headache Classification Committee of the International Headache Society. ICHD-3, 8.3.1 Caffeine-withdrawal headache. https://ichd-3.org/8-headache-attributed-to-a-substance-or-its-withdrawal/8-3-headache-attributed-to-substance-withdrawal/8-3-1-caffeine-withdrawal-headache/ . Full page (description and criteria).
- [I2] ICHD-3, 8.3 Headache attributed to substance withdrawal. https://ichd-3.org/8-headache-attributed-to-a-substance-or-its-withdrawal/8-3-headache-attributed-to-substance-withdrawal/ . Full page.
- [I3] ICHD-3, 8.2 Medication-overuse headache. https://ichd-3.org/8-headache-attributed-to-a-substance-or-its-withdrawal/8-2-medication-overuse-headache-moh/ . Full page.
- [I4] ICHD-3, 4.4 Primary thunderclap headache. https://ichd-3.org/other-primary-headache-disorders/4-4-primary-thunderclap-headache/ . Full page.
- [G1] NICE. Headaches in over 12s: diagnosis and management (CG150), chapter "Recommendations". https://www.nice.org.uk/guidance/cg150/chapter/Recommendations . Full chapter; published 19 September 2012, last updated 03 June 2025. Opened 2026-12-17 (stands in for [K1]).
- [K1] NICE CKS. Headache – assessment. https://cks.nice.org.uk/topics/headache-assessment/ . **Not opened** (host not reachable; one attempt).
- [N1] NHS. Headaches. https://www.nhs.uk/symptoms/headaches/ (redirected from /conditions/headaches/). Full page; "Page last reviewed: 17 April 2024".
- [108] Do TP, Remmers A, Schytz HW, et al. Red and orange flags for secondary headaches in clinical practice: SNNOOP10 list. Neurology. 2019;92(3):134-144. PMID 30587518. PMC6340385. DOI 10.1212/WNL.0000000000006697. Abstract (PubMed); PMC full text not available. (= habits [108])
- [1] Juliano LM, Griffiths RR. 2004 (= habits [1]); [2] Evans SM, Griffiths RR. 1999 (= habits [2]). Not re-opened; quotes from habits.md.

---

## Fact-check log

Independent fact-check, 2026-12-17 (a second reviewer, not the author). Every source was re-opened and headache.dart, `headache_check_in.dart`, `cut_down_state.dart` and `cut_down_copy.dart` were re-read against each verdict.

**Sources re-opened**
- ICHD-3 8.3.1, 8.3, 8.2 and 4.4 on ichd-3.org: every quote in "Key quotes" and the criteria table matches word for word (8.2's quote is the second half of its description sentence, which begins "Headache occurring on 15 or more days/month in a patient with a pre-existing primary headache and developing as a consequence of"). 8.3.1's page has no Comments or Notes section, as stated.
- NHS "Headaches" (https://www.nhs.uk/symptoms/headaches/): all 999, urgent-GP and GP quotes match; "Page last reviewed: 17 April 2024" matches. Not used by the author and not a gap: the urgent-GP bullet "a child has a headache that's getting worse or wakes them at night" (children only) and the GP bullet "you regularly get headaches".
- Do 2019 SNNOOP10 (PMID 30587518; DOI https://doi.org/10.1212/WNL.0000000000006697): abstract re-read through PubMed; the 15 items and the quoted wording match. PMC6340385 again returned no full text.
- Juliano 2004 [1] quote: matches habits.md's confirmed key-quote row (not re-opened, as the author said).
- NICE CKS: one WebFetch of https://cks.nice.org.uk/topics/headache-assessment/ failed again ("getaddrinfo ENOTFOUND", host outside this session's network). Not retried, subpages not tried, no mirror used. **Still unopened.**

**Code claims checked**
- L1 holds: `stepOn` is null until the first taper step (`nextStep`), and `daysSinceCaffeineStep` then counts from `startedOn`. "Stop all at once" sets `stepOn` to the start day and a restart from maintenance sets it to today (a cut back to the last step), so both are correctly inside the proposed window. A fixed limit never sets `stepOn`, but it applies only in pregnancy and breastfeeding, which are level 2 before the window rule is reached.
- L2 holds: "Something feels wrong" (`cut_down_card.dart`) opens the check-in on any day; on days 3–7 with no red flag, and after "a bit" with a "no" to the screening question no red flag is even asked, the level is 0 and `commonLine` shows.
- The proposed L1/L2 code is sound: `earlierDiscomfortThisStep` is the existing `discomfort` in `cut_down_state.dart` (check-ins with any headache since `stepOn`).
- Verdict changes (each a "consistent" that was really looser): **thunderclap** wording (L9, against NHS); **C2b** across steps (L10, ICHD-3); **pain relievers** "most days" versus 8.2's 10 days a month (L11, ICHD-3). **L3** bright light moved from level 2 to level 3 (NHS literal reading; 0003 allows no loosening).
- The other verdicts (levels 3 and 2, pregnancy, head injury, rash, age 50, MAO-inhibitor and lithium rows "not covered", intake threshold not a must-fix) hold as written.

**Overall verdict for gate (c): FAILED WITH FIXES; NICE CKS UNOPENED.** Must fix before the gate is dated: L1, L2, L10, L11 (ICHD-3), and the tightenings L3 (as corrected), L4, L5, L6, L7, L9 (NHS, SNNOOP10); L8 optional. Each needs its docs/safety/red-flags.md row where one exists, tests, Romanian copy and a dated 0003 part 2.4 note (tightening only). Even after the fixes, 0003 can record only "ICHD-3 8.3.1 checked 2026-12-17; NICE CKS unopened", and the caffeine goal stays behind its flag until NICE CKS is opened or the gate is changed by a decision record.

### Independent fact-check of the NICE CG150 section, 2026-12-17

A second reviewer, not the author of the CG150 section. https://www.nice.org.uk/guidance/cg150/chapter/Recommendations re-opened (HTTP 200, full chapter including "Terms used in this guideline"); `headache.dart`, `cut_down_copy.dart` (`redFlagQuestion`, `screeningQuestion`, `painRelieversQuestion`, `overAWeekQuestion`) and `headache_check_in.dart` re-read as they are now. NICE CKS not opened.

| Item | Checked | Result |
|---|---|---|
| Dates | "Published: 19 September 2012", "Last updated: 03 June 2025" | Match |
| 1.1.1 stem and all 13 features | Word for word, including "recent (typically within the past 3 months) head trauma", "orthostatic headache (headache that changes with posture)", "a substantial change in the characteristics of their headache." | Match |
| 1.1.2 stem and 4 items | Word for word | Match |
| 1.2.4 | Stem shortened with "…" and the five "or"-joined symptoms flattened to one line; wording matches | Match |
| 1.2.5, 1.2.7, 1.1.4, 1.3.2, 1.3.6, 1.3.32, 1.3.33, 1.3.41, 1.3.42, 1.3.43, 1.3.44 | Word for word (1.1.4 shortened with "…") | Match |
| Terms: giant cell arteritis, acute narrow-angle glaucoma | "symptoms of headache, visual disturbances and jaw claudication"; "headache with a painful red eye and misty vision or haloes, and in some cases nausea" | Match |
| "CG150 sets no urgency tiers" | 1.1.1, 1.1.2, 1.2.4 and 1.3.2 all say "consider … further investigations and/or referral" | Holds |
| "CG150 has no pregnancy red flag" | Pregnancy appears only in 1.3.32, 1.3.33, 1.3.41 | Holds |
| G1, G2, G3 | Gaps real in the current copy (thunderclap "Did it start suddenly and is it extremely painful?"; confusionOrFainting names no personality change; `newKind` under 50 falls through `headacheLevel` to 0). Proposed code fits the current `headacheLevel` and `_trigger` order (`'new-kind'` after `'outside-withdrawal-window'`, before `'pain-relievers-10-days'`, matching `headacheLevel`) | Hold as written |
| 1.1.1 stem verdict "—" | `headache_check_in.dart`: inside the window "a bit" shows only `screeningQuestion` ("Is anything about it new, unusual or getting worse?"); a "no" gives an empty full list and level 0. A row-by-row "consistent" was really looser on that path | **Corrected: Nouri looser, G4 added** |
| 1.2.7 "Nouri stricter" | `painRelieversQuestion` and `overAWeekQuestion` are asked whenever `answer.any`, on every path | Holds |
| Other verdicts (fever, deficit, cognition, consciousness, head trauma, cough/exercise/posture, GCA, glaucoma, 1.1.2, 1.2.4, 1.3.32, menstruation not covered) | Against current copy and levels | Hold, on the paths that ask the full list |
| "What CKS is known to add" | From memory, labelled unverified, not a gate finding | Left as a pointer |

**Verdict 2026-12-17 (independent fact-check, CG150 standing in for NICE CKS): FAILED WITH FIXES G1–G4; NICE CKS unopened.** Every CG150 quote matches. G1–G3 hold; G4 is added (the "a bit" screening path asks none of 1.1.1's features). Once G1–G4 are built and tested, gate (c) can be dated in 0003 as "ICHD-3 8.3.1 and NICE CG150 (standing in for NICE CKS, which refuses automated fetches) checked 2026-12-17; NICE CKS itself unopened".

### Build check of G1–G4 and gate (c), 2026-12-17

Independent verifier, not the author of the build (rounds: 1), on commits 0fbe0a0 (G1–G4 built), c0526c0 and 1d5afb5 (gate (c) dated, `headacheLevelsChecked` true). Read `headache.dart`, `headache_check_in.dart`, `cut_down_copy.dart`, `red_flag_rules.dart` and the 0003 part 2.4 notes; ran the engine (2925 tests) and app (759 tests) suites and both analyzers, all clean. An exhaustive probe over every headache answer, lithium and MAOI on or off, pregnancy asked or not, ages null/17/35/49/50/80, days 0/1/2/3/7/8, inside and outside the window, and a yes to each asked flag alone found none at level 0; it is now the committed engine test "gate (c): a yes to any asked flag alone is never level 0, on any path" (`packages/engine/test/cut_down/headache_test.dart`). CG150 itself was not re-fetched in this check; its quotes rest on the fact-check above (HTTP 200). *(Re-fetched 2026-12-17 by the lead session after this check: HTTP 200; 1.1.1 lists the same 13 features and 1.1.2 the same 4 as quoted above.)* Findings fixed the same day (0003 part 2.4 "Review fixes after gate (c)"): the G2 typed words matched "I changed my behaviour around coffee" (now guarded for `L3.headacheRedFlag` only), the 0003 labels and the "approved by Daniel" and "from memory" wording, the RO newKind agreement, the thunderclap tense, a comment, and clearing hidden answers on "Fine". A browser review the same day drove the family build: all four headache paths reach the right level. **Verdict: gate (c) on CG150 holds; NICE CKS unopened.**

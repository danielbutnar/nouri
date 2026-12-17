# Binge-eating screen: the choice, the gate rule and the evidence

## Challenge check (17 December 2026): QEWP-5 and PHQ

**Verdict: the reconciled decision stands. Nouri's own three questions stay the one gate, with the same wording, rule and engine contract. The build does not change.** The QEWP-5 and the PHQ eating-disorder module (PHQ-ED) were each checked as a replacement and as an addition. Neither is adopted. **The gate is not validated.** No study has tested Nouri's questions or rule, in either language, so its grade stays **C**. It is a gate only: a positive result only adds protections, and when in doubt the weight-loss goal is withheld.

**Criteria, in order:** sensitivity for a fail-safe gate; validity grade; terms that clearly allow display in a public web app and translation; length; Romanian.

| | QEWP-5 (Yanovski 2015) | PHQ-ED (Spitzer 1999) | Nouri's own 3 questions |
|---|---|---|---|
| BED sensitivity against an interview | **0.49** (Italy, 604 obesity patients, EDE, all interviewed) [BQ8]; **0.41** (Brazil, 2,297 adults, SCID by phone) [BQ9]. Specificity 0.90–0.93 | **100%** for DSM-IV BN/BED and for recurrent binge eating (≥ 1 a week); specificity 91.7% / 92.4%; PPV 0.145 / 0.185 (US HMO members aged 18–35, 82% women, 87% white; EDE by phone; 259 screen-positives and 89 random screen-negatives interviewed, 0 cases among the negatives) [PQ2]. Original study: 89% / 96% for the module, subset size "not reported" [PQ1] | Unmeasured. Positive for anyone who answers as meant and has DSM-5 BED, by construction (§1.2) |
| Validity grade (for this gate) | **B against use**: two independent studies agree that it misses about half of BED or more | **C**: one adequate study, DSM-IV reference, narrow sample, and the screen-positive cut-off it reports is unclear (below) | **C** (inference, no study) |
| Terms (display in the public bundle; translation) | **Primary, verified** [L4]: free to "investigators and clinicians", "copyright observed"; translation needs Dr Marcus's permission. Publishing the wording is not covered. **Fails** | *Secondary only* (phqscreeners.com unreachable here): "No permission required to reproduce, translate, display or distribute", credit line to the authors "with an educational grant from Pfizer Inc."; sources differ on whether Pfizer holds copyright [PQ3]. **Probably passes, unconfirmed** | No third-party rights. **Passes** |
| Length | **26 items** with skip logic (grade C: count from secondary sources, the appendix was not seen) | 2 binge stems + 1 frequency follow-up (the full module has 6 yes/no items + 2 follow-ups) | 1 to 3 taps |
| Romanian | None found. Needs written permission | No Romanian PHQ eating module found (a Romanian PHQ-9 exists) | Nouri translates, marked unvalidated |

**Why neither is adopted (re-opened first-hand, adversarially):**
1. **QEWP-5: rejected as before.** It fails the first criterion (it misses half or more of BED) and the third (its terms grant use, not publication, and translation needs permission). The figures were re-read in the [BQ8] and [BQ9] abstracts. The Brazil study's weaknesses were checked in its companion paper (PMID 35044479, [doi:10.1007/s00127-022-02223-z](https://doi.org/10.1007/s00127-022-02223-z)): QEWP-5 given by **lay interviewers**, not self-completed, and only screen-positives plus a **paired** sample of screen-negatives re-interviewed with a SCID adapted for DSM-5. Both weaknesses tend to inflate sensitivity, so the true figure may be lower still. It is also 26 items.
2. **PHQ-ED: no gain in sensitivity, and its validation is weaker than it looks.** [PQ2] full text was re-read (PMC2851838). Four points:
   - **Its stems are narrower than Nouri's Q1.** Both ask whether you "often" feel you "can't control what or how much" you eat, and whether you "often" eat "an unusually large amount of food" within 2 hours. Both must be "yes", then at least twice a week for 3 months. Nouri's Q1 asks whether there have been "times" in 3 months, with no amount, and is positive with distress or at least monthly frequency. Anyone positive on the PHQ-ED rule answers Q1 "yes" and Q3 "once a week or more", so they are already positive on Nouri's rule. **Nouri's rule includes the PHQ-ED's positives, apart from wording differences** (inference, C). Swapping in the PHQ stems would require "often" and a large amount, which narrows the gate and so loosens 0003. Adding them alongside would cost 2–3 taps and would add almost no positives.
   - **The 100% is not clearly for the published cut-off.** The methods say the figures used "the original PHQ-ED items" (twice weekly). Table 1's footnote defines screen-positive as "at least once per week over the last month", and the discussion says the same once-weekly rule decided entry to the interview. So the cut-off is unclear: twice or once weekly, last month or 3 months. Only 89 screen-negatives were interviewed, so the 100% has a wide uncertainty interval. The reference is DSM-IV, the sample was young, white and mostly women, and recruitment was low.
   - **Spitzer 1999's eating-module figures (89% / 96%) are not in its abstract**, which reports only the PHQ as a whole (75% / 90%, kappa 0.65, 585 interviewed). They come from [PQ2]'s citation, from a subset whose size was "not reported". Grade: low.
   - **Its terms are the one real advantage**, but they are secondary until phqscreeners.com is read first-hand. Even if they are confirmed, PHQ-worded items would make the gate "published items, rule changed by Nouri", which is still unvalidated. Daniel's 2026-12-15 direction warns against altering validated questions. A gate that uses PHQ items with a different rule would have to say so, for no gain in sensitivity.
3. **A combination was considered:** a validated screen's items used as published, plus Nouri's questions, positive if either is positive. With the QEWP-5 this is blocked by its terms. With the PHQ-ED it adds burden and only the published positives, which Nouri's rule already includes. The rule "add a validated screen alongside, both must clear" (reconciled decision, "Later") stays the route if a better-validated, freely displayable screen appears. Neither checked screen qualifies.

**What [PQ2] does add, and how it is used:** direct evidence that a two-stem self-report binge screen with a once-weekly threshold can miss almost no one with recurrent binge eating in community adults. Most of its errors are false positives, because lay people call smaller amounts "unusually large". Nouri's rule is broader still (no amount, monthly frequency), so it supports the design direction (C to low B as indirect evidence). It does not validate the gate. It also confirms that the expected positive rate is high, which 0003 accepts. Nothing here can lower a protection.

**Fixes to this file made in this check:** QEWP-5 item count (26, grade C) in the key table and details; the [BQ9] partial verification, lay-interviewer administration and DSM-adapted SCID; the PHQ-ED added to the key table and references ([PQ1]–[PQ3]).

**Build: no change.** Item constants (`bingeLostControlQuestion`, `bingeUpsetQuestion`, `bingeHowOftenQuestion`), `bingeScreenResult` (including T1 `scoffSick`), `bingeRetake`, `bingeScreenCleared`, the `BingeScreen` enum and the gates stay exactly as in the engine contract below. No PHQ or QEWP-5 wording is added to the repo, the private store or the Pages bundle. The setup copy must keep saying the questions are **Nouri's own, not a standard screen**. Romanian: still none; a Nouri translation will be marked **unvalidated**.

**Could not check:** phqscreeners.com (terms, translation list, exact item text), cancercontrol.cancer.gov, www.phenxtoolkit.org, sig.anzaed.org.au and www.scielo.br. These hosts are outside this session's network. The QEWP-5 appendix (item wording and count). PMC licence metadata for [L4] (the copyright-status tool hit a rate limit). The full texts of [BQ8], [BQ9] and Spitzer 1999 (figures are from abstracts). The companion paper's count of 305 people re-interviewed comes from an earlier read of its full text (PMC9246799), not re-opened here. **Revisit** if phqscreeners.com becomes readable and a DSM-5 interview study of the PHQ-ED or another freely displayable short screen shows sensitivity at least as high as this design's. It would then be **added alongside**, never swapped in.

**References for this check ([PQ])**
- [PQ1] Spitzer RL, Kroenke K, Williams JB. Validation and utility of a self-report version of PRIME-MD: the PHQ primary care study. JAMA 1999;282(18):1737–44. PMID 10568646. [doi:10.1001/jama.282.18.1737](https://doi.org/10.1001/jama.282.18.1737) (abstract read)
- [PQ2] Striegel-Moore RH, et al. Screening for binge eating disorders using the Patient Health Questionnaire in a community sample. Int J Eat Disord 2010;43(4):337–43. PMID 19424976. PMC2851838. [doi:10.1002/eat.20694](https://doi.org/10.1002/eat.20694) (full text read; © Wiley, short phrases only)
- [PQ3] PHQ terms as quoted by secondary sources (University of Washington AIMS Center, Montana DPHHS PHQ form, CamCOPS documentation, University of Salford page); phqscreeners.com not opened. *Secondary.*

Sources: PubMed and PubMed Central (records above, by DOI); web-search summaries where marked *secondary*.

---

## Reconciled decision (17 December 2026)

Two sessions chose different screens for the same gate (0003 part 4.1; gaps S1; 0015 wave 1 binge eating; phase 8's withheld "Lose body fat" and counted sweets, sweet-drink and fast-food goals). The options were (A) phase 8's **BEDS-7**, with its item text in the private store ([phase 8's file](https://github.com/danielbutnar/nouri/blob/claude/phase-8-habits/research/behaviour/binge-screen.md)); (B) phase 6b's **own three DSM-5-based questions**, unvalidated (this file, §1 below, with its review); (C) the **BED-Q** (Linnet 2026; 9 items; "freely available"). Three independent judges compared them on accuracy for a gate, grade, burden, Romanian, licence, consistency and what can ship now. Two picked B and one picked B with three tightenings from phase 8. This section is the one decision. It replaces phase 8's "Decision: BEDS-7" and amends §1 and §2 below where they differ (the amended lines are struck through and marked). Decided from the evidence (0000), not by Daniel.

### The screen
**Nouri's own three questions** (§1.3: `binge.lostControl`, `binge.upset`, `binge.howOften`), unchanged in wording and in rule, used as **the one binge-eating gate for both phases**: phase 6b's deficit block ("Lose body fat") and phase 8's counted sweets, sweet-drink and fast-food goals. Phase 8's BEDS-7 choice is superseded. The BED-Q is not used now. Grade of the choice: **C** (a protective Nouri rule among options that are all weak in evidence). It is a gate, never a score, never a diagnosis.

### Why
1. **Accuracy for a gate (sensitivity first).** All three options are weak in evidence. The BEDS-7 has the only interview-tested accuracy: 16 of 16 people with BED caught (lower 95% limit about 79%), specificity 38.7%, one industry-led study ([BQ5]; graded C here, B by phase 8). The BED-Q has one study in Danish adults with type 2 diabetes (mean age 58), a summed score that misses about 1 in 11 at its cut-off, and published figures that do not reconcile (42 cases in 364 people with sensitivity 0.91 and specificity 0.81 give a PPV near 0.38, not the 0.77 reported; phase 8 "Unverified"). The BEDS-7's published positive needs excessive overeating, distress and "felt no control" at least "sometimes"; anyone who answers that way and reads Nouri's questions the same way answers Q1 yes and Q2 yes, so B is positive. B also needs no amount (subjective binges count), is positive on monthly frequency without distress, and has no vomiting rule that can turn it negative. So B's positives should include the BEDS-7's, apart from wording differences. That is inference, not measurement (C), but on the one property that matters for a gate B is at least as protective, and it costs specificity, which 0003 accepts.
2. **Burden.** B is 1 to 3 taps (about 10 to 20 seconds) inside the existing eating step, within the ~90-second setup (behaviour/01 S11). The BEDS-7 is 7 items; the BED-Q is 9, seven on 0 to 5 scales.
3. **Romanian.** No candidate has a Romanian validation. B can be translated now under the 0003 part 4.1 method with no one's permission. The BEDS-7 probably needs written permission to translate (Part B).
4. **Licence and the public build.** [pages.yml](../../../.github/workflows/pages.yml) builds `main` with `flutter build web` straight from the public repo and fetches no private store (no step, no secret). Even if it did, any item text the app shows is compiled into the JavaScript served openly at danielbutnar.github.io/nouri: the private store ([0002](../../../docs/decisions/0002-product-scope.md) audit answer C, directions 2026-12-16 "fetched at build time") keeps text out of the repo, not out of a publicly served bundle. And 0002 already settles the rest: "sharing with friends counts as distribution for the share-alike and permission terms. Nothing restricted is shipped to friends without checking." The BEDS-7 form is © 2014 Shire US Inc. (now Takeda), no terms were found and the journal's PDFs say posting them is illegal, so it cannot reach the family build without written permission. B has no third-party rights; both languages may live in the public repo and the public bundle. The BED-Q's licence is not its problem (reported CC BY, not read first-hand here); its evidence is.
5. **Consistency.** One stored result feeds both gates, so the two phases cannot diverge, and the two `BingeScreen` enums (phase 8's `cut_down/kinds.dart` and §2 below) become one type.

### How items are stored
**Public repo, both languages.** The three questions are Nouri's own wording; they go in `packages/engine/lib/src/profile/binge_questions.dart` (English now, Romanian once translated) and in the app copy. No third-party item text is added anywhere: **no BEDS-7, BES or QEWP-5 wording in the repo, the private store or the Pages bundle**. ~~"If a later decision chooses the BEDS-7, BES or QEWP-5, their item text goes to the private store"~~ (§1.8; superseded by this section: the private store does not keep text out of the public Pages bundle, so permission-bound item text needs written permission before it reaches any build friends use). Q1 paraphrases the DSM-5 description of loss of control; low risk, not legal advice, rewordable if ever questioned (§1.8).

### Gate rule
Stored value, one per profile, `BingeScreen` (engine contract below). Only **negative** clears.

| Stored value | When | Cleared? | What it does |
|---|---|---|---|
| `positive` | §1.4 positive rows (lost control, and upset or at least monthly); **or SCOFF item 1 answered "yes"** (tightening T1 below) | No | Numbers lock and deficit block for eating answers (`NumbersLock.eatingAnswers`, `DeficitBlock.eatingAnswers`), GP note, reminders cap, streaks off, words-only feedback (§1.5); phase 8: the binge pathway (add-and-swap form, no counted reduction, no "stop one item", no food distance) |
| `declined` | §1.4 "rather not say" rows (was `ratherNotSay`) | No | Everything `positive` does except the GP note (0003 asks no reason); phase 8: its declined route (swap first) |
| `notAvailable` | Not answered: "Not now", a profile saved before the questions shipped, a Romanian-language user who declines the English questions, or no profile screen at all (was `null`) | No | **Unanswered = not cleared**: `NumbersLock.notScreened` and `DeficitBlock.notScreened` (numbers, calorie targets and weight-loss goals off, as for a declined SCOFF); phase 8: counted goals not offered. Nothing else is blocked; the questions can be answered from Me › Your answers |
| `negative` | §1.4 negative rows, and SCOFF item 1 not "yes" | **Yes** (this gate only; the SCOFF, history, ARFID and every other gate still apply) | Nothing switched on by this gate. Never reassurance: the 0003 part 4.4 alerts, the lost-control re-offer and the re-screens keep running |

Strictest wins (0003 part 7): where phase 6b's and phase 8's branches differ for the same value, both apply.

**Three tightenings adopted from phase 8** (each only adds protections, 0003 part 7):
- **T1. Purging.** A "yes" to SCOFF item 1 (making yourself sick) stores the binge gate as `positive` whatever Q1 to Q3 say. The SCOFF's own score and threshold are unchanged (the validated tool is not altered; this is a separate Nouri gate rule, grade C). Phase 8's R3 made the same point for the BEDS-7's vomiting item. To be recorded in 0003 part 4.1 when it ships.
- **T2. When the questions are asked or re-asked** (union of both phases): always in setup's eating step; again on choosing a sweets, sweet-drink or fast-food goal, or a weight goal, while the stored value is `notAvailable`; on 2 "lost control" tags in 14 days; on loss-of-control words or "food addiction" said in chat or notes; on reporting ADHD or a stimulant medicine; on a drinking lapse logged with a binge; at every 0003 part 4.4 check-in; and every 3 months while numbers are on. A re-screen can only add protections.
- **T3. Phase 8's R2 stands:** the positive branch is never relaxed because specificity is low.

### Romanian
None yet. Method as for the SCOFF (0003 part 4.1): forward translation by one bilingual person, blind back-translation by a second, reconciliation against the English, both recorded in `knowledge/`, marked **unvalidated**, same rule in both languages; no permission needed. Who translates follows the SCOFF precedent. Until it exists a Romanian-language user is offered the English questions (with the note the SCOFF uses for an untranslated screen) or "Not now", which stores `notAvailable` (not cleared). Phase 8 keeps its own stricter rule that counted sweets, sweet-drink and fast-food goals ship only once the screen exists **in both languages** (`cutDownShippable`).

### What ships now, what later
- **Now (no blocker):** the engine type and rule, the three English questions in the eating step, the gates reading the stored value, T1 to T3. "Lose body fat" can then be offered in English to anyone whose gates clear (`SafetyGates.weightLossAllowed`).
- **Next:** the Romanian translation pair; then phase 8's counted goals once its other conditions hold (the 0003 part 4.4 check-in).
- **Later, only ever alongside, never a swap:** a validated screen may be **added** to B, both having to clear (a person is cleared only if every screen in use is negative). Candidates: the BED-Q if replicated in general adults, its figures clarified and its supplement wording and licence read first-hand; the BEDS-7 only with written permission. B is never replaced or narrowed: that would loosen 0003. Revisit triggers as in §1.10.
- **Records to update when it ships:** 0003 part 4.1 (name these questions; add T1), gaps S1 "Nouri implementation" (BEDS-7 → these three questions), README §3.6, habits.md [100] and "The binge-eating screen does not exist yet", phase 8's `binge-screen.md` (mark "Decision: BEDS-7" superseded by this section), phase 8's `bingeScreenExists`.

### What is Daniel's
**Nothing for this decision.** It needs no money, no permission and no irreversible step, so nothing goes on [Waiting on Daniel](../../../docs/directions.md#waiting-on-daniel). Only a later choice to add the BEDS-7 would need his call (asking Takeda for written permission to use, translate and store the items is a legal step); it is not recommended, so it is not put on him. Helplines stay his item #3 for 0015 wave 1, unchanged.

**Noted, not reopened:** the SCOFF English wording already sits in the public repo (`scoff.dart`) and in the public Pages bundle. By 0002's own line (sharing with friends is distribution; nothing restricted is shipped to friends without checking), its reuse terms should be checked now rather than at publication. That check is research, not Daniel's; only a resulting permission request would be his.

### Engine contract (both phases build against this)
New file `packages/engine/lib/src/profile/binge_screen.dart`, exported from `engine.dart`; phase 8's `BingeScreen` in `cut_down/kinds.dart` is deleted and imports this one.

```dart
/// The binge-eating screen's result, used only as a gate (0003 part 4.1):
/// never shown as a score, never a diagnosis. Only [negative] clears it.
enum BingeScreen { notAvailable, declined, negative, positive }

/// Whether the screen clears the gate: answered and negative.
bool bingeScreenCleared(BingeScreen s) => s == BingeScreen.negative;
```
(Byte-identical on both branches, as agreed with phase 8.)

In a separate new file `packages/engine/lib/src/profile/binge_questions.dart` (agreed with phase 8, 17 December 2026: `binge_screen.dart` stays the two-declaration file, byte-identical on both branches):
- `const bingeLostControlQuestion`, `bingeUpsetQuestion`, `bingeHowOftenQuestion` (English, §1.3); Romanian constants only after the translation.
- `enum BingeAnswer { yes, no, ratherNotSay }` and `enum BingeFrequency { lessThanMonthly, oneToThreeMonthly, weeklyOrMore, ratherNotSay }`.
- `BingeScreen bingeScreenResult({required BingeAnswer lostControl, BingeAnswer? upset, BingeFrequency? howOften, required bool scoffSick})`: §1.4 exactly, with "rather not say" rows returning `declined`; `scoffSick == true` returns `positive` (T1). Throws `ArgumentError` if `lostControl == yes` and `upset` or `howOften` is null. It never returns `notAvailable` (that is the absence of answers).
- `BingeScreen bingeRetake(BingeScreen old, BingeScreen next)`: keeps the more protective by rank `negative < declined < positive`; `notAvailable` old takes `next`; `notAvailable` next keeps `old` (a "Not now" on retake never erases an answer). **Not** by enum index: the contract order is not a protection order.

Elsewhere in the engine:
- `EatingScreen.binge` is `BingeScreen` (non-null), default `notAvailable`; `toJson` writes the name; `fromJson` maps a missing or unknown name to `notAvailable` (every profile saved before this ships). `retake` uses `bingeRetake`. `keepsAllEatingProtections` is also true for `positive`. **Depends on the `SafetyGates.of` line below (phase 8s, gates.dart); until that lands, it is not built** (phase 6b verify round 2, R2-1: counting it first dropped the numbers lock, the GP note and the reminder cap without asking).
- `SafetyGates.of`: `eatingAnswers` also when binge is `positive` or `declined`; `suggestGp` also when `positive`; `NumbersLock.notScreened` and `DeficitBlock.notScreened` when the screen is null or binge is `notAvailable`.
- `Profile.resolvingBingeEatingRemoval`: `letGo` keeps the screen when binge is `positive` or `declined`. **Depends on the `SafetyGates.of` line above; until it lands, `letGo` clears a screen whose only protective value is the binge value, so `notScreened` keeps numbers and deficits off** (phase 6b verify round 2, R2-1/R2-2: keeping it lifted the `notScreened` lock while gates.dart did not lock on it).
- Phase 8: `cutDownShippable(bingeScreenExists: ...)` becomes true once the questions ship in both languages; per-person eligibility for counted sweets, sweet-drink and fast-food goals requires `bingeScreenCleared(profile.screen?.binge ?? BingeScreen.notAvailable)`; `declined` routes to swap-first and `positive` to the binge pathway, with the `notScreened` locks above also applying.
- Tests: every §1.4 row (rather-not-say rows → `declined`), the `ArgumentError` case, T1 (`scoffSick` with Q1 "no" → `positive`), `bingeScreenCleared` true only for `negative`, every `bingeRetake` pair, old JSON → `notAvailable`, round trip, `notAvailable` → `notScreened` and no "Lose body fat" even with a negative SCOFF, `positive` → locks + GP note + `maxReminders == 1`, `declined` → the same without the GP note, `letGo` keeps `positive` and `declined`.

---

*History below: phase 6b's analysis and its review, kept as written except where struck through. Phase 8's analysis (BEDS-7) stays on its branch at `research/behaviour/binge-screen.md`; its summary is recorded here:* ~~"Decision: Nouri uses the BEDS-7, asked and scored exactly as published … item text lives in the private store, never in the public repo … Nothing waits on Daniel."~~ *Superseded by the reconciled decision above: the private store does not keep item text out of the public Pages bundle (and the Pages build fetches no store), 0002 counts sharing with friends as distribution, and B is at least as sensitive by construction. Kept from phase 8: R2 (T3), R3 (as T1), its trigger list (T2), its 3-month re-screen, and its "both languages" rule for counted goals.*

---

For Daniel and for whoever builds it. Date: 17 December 2026. This file merges the two earlier parts (validity, licence) and adds the decision. It answers what [0003](../../../docs/decisions/0003-safety-boundary.md) part 4.1 and [gaps S1](../gaps.md) require before the "Lose body fat" goal can be offered (phase 8 withholds the goal in every build until a screen exists; [0015](../../../docs/decisions/0015-adaptation-by-need.md) item 9 ships binge eating in wave 1 "once the screen is chosen"). Behaviour and condition evidence: gaps S1 [G1]–[G8], [README](README.md) §3.6, [addiction.md](addiction.md) §1.8.

**How any screen is used here (0003 part 4.1, unchanged):** a **gate**. A positive result switches protections on and offers the GP note. It is never shown as a score or a result, never named as a diagnosis, and a negative result is never reassurance. So the property that matters most is **sensitivity**; a false positive costs a withheld goal and a kind GP suggestion, which 0003 already accepts for the SCOFF.

---

## 1. Decision

**No published screen passes all the criteria, so Nouri uses its own three questions, written from the DSM-5 binge-eating criteria, marked unvalidated in both languages, scored with a deliberately broad rule.** It sits in the existing eating-questions step, after the SCOFF and the ARFID question. It is a gate, nothing more. Grade **C** (a Nouri rule; no study tests it). Decided from the evidence (0000), not by Daniel; it only adds protections, so it tightens 0003 and loosens nothing.

### 1.1 Why no published screen passes

| Criterion | What the gate needs | Who fails |
|---|---|---|
| Sensitivity for BED against an interview | High (few people with BED let through) | **QEWP-5** (0.41–0.49 [BQ8], [BQ9]), **EDDS / EDDS-5** (20.5% [BQ4]; "performed poorly" [BQ11]), **SCOFF alone** (BED 69.6% vs EDE-Q [BQ15]) |
| Length inside the ~90-second setup (behaviour/01 S11) | A few taps | **EDE-Q** (28 items), **BES** (16 statement groups, about 5 min) |
| Licence: free, wording usable in a free private app, terms that can be read | Written terms, or no third-party rights | **BEDS-7** (© Shire, now Takeda per search; no terms found; journal says posting is illegal [L1]), **BES** (© Elsevier; no terms found) |
| Wording and scoring seen first-hand | Needed to build it faithfully | **BEDS-7** (its seven item stems and answer format are printed in [BQ6] Table 1, but Herman's positive-screen algorithm was not seen) and **SDE** (item text and algorithm not reachable from this session) |
| Romanian | Validated, or a translation route allowed by the licence | **All**: none is validated in Romanian (Part A, Part B). QEWP-5 and probably BEDS-7 need written permission to translate |
| Adults | Adult samples | **ADO-BED** (adolescents only) |

The strongest single candidate on validity, the **BEDS-7** (7 items, DSM-5-based, 100% sensitivity), is itself grade **C** for accuracy: one industry-led study with 16 cases (lower 95% limit about 79%) and 38.7% specificity [BQ5]. Using it would need its wording read first-hand and written permission from a drug company to use, store and translate it, an open-ended legal step on Daniel for a screen whose evidence is no stronger than the alternative's design. The **BES** has the best evidence (B, clinical samples only) but is 16 items with unclear rights. The one screen with clear free terms, the **QEWP-5**, misses about half of BED. So the choice is between grade-C options, and the one with no licence, wording or translation blocker wins.

### 1.2 Why Nouri's own questions are acceptable for a gate
- **Sensitive by construction.** A person with DSM-5 BED has, by definition, recurrent loss-of-control eating (criterion A) and marked distress about it (criterion C). The rule below is positive on loss of control **plus either** distress **or** a frequency at a quarter of the DSM-5 threshold. Every person who meets the criteria and answers as meant is caught; the misses come only from not recognising or not admitting the experience, which every self-report screen shares. This is inference, not measurement: grade **C**.
- **Broader than the diagnosis on purpose.** Question 1 asks about loss of control **whatever the amount**, so it also catches subjective binges, which questionnaires detect less well [BQ3], and sub-threshold binge eating. The cost is specificity: more people will have the goal withheld than have BED. At the 14% BED prevalence of people seeking obesity treatment [G1], the BEDS-7 would already withhold it from about 53 of 86 people without BED (Part A worked example); this rule has no measured specificity, and the closest data suggest it will often be positive: in about 73,000 online adults answering the BEDS-7 in 26 languages, 32% reported episodes of excessive overeating in the last 3 months and 19% felt distressed about them [BQ6] (different wording, and amount was required there, so Nouri's Q1 is likely broader still). So expect a positive result in roughly a fifth or more of adults, more among people who want to lose weight (estimate, grade C). That trade is the one 0003 accepts for every gate.
- **Precedent.** 0003 4.1 already uses a Nouri-worded, unvalidated question as a gate (the ARFID question, grade C).
- **Not a changed validated tool.** Daniel's 2026-12-15 direction ("changing validated questions changes their accuracy") is about altering a published screen. These questions are not presented as, adapted from, or named after any published screen, and the app says they are Nouri's own.
- **No licence, so the wording may live in this public repo**, in both languages, and the Romanian can be made without anyone's permission.

### 1.3 The questions (English, Nouri's own wording)

Asked of everyone who gets the eating questions, after the SCOFF and the ARFID question. Q2 and Q3 appear only after "Yes" to Q1.

| Id | DSM-5 criterion | Question | Answers |
|---|---|---|---|
| `binge.lostControl` | A (loss of control; amount not required) | In the last 3 months, have there been times when you felt you could not stop eating, or could not control what or how much you ate? | Yes / No / Rather not say |
| `binge.upset` | C (distress) | Did those times upset or worry you? | Yes / No / Rather not say |
| `binge.howOften` | D (frequency) | About how often did they happen? | Less than once a month / 1 to 3 times a month / Once a week or more / Rather not say |

Criterion B (eating fast, alone, until uncomfortably full, guilt) is not asked: it narrows a diagnosis, and narrowing lowers a gate's sensitivity. Criterion E (no regular purging) is not asked and never clears the gate: purging is SCOFF item 1, and it is protective on its own.

### 1.4 The gate rule (conservative reading)

| Q1 lost control | Q2 upset | Q3 how often | Result |
|---|---|---|---|
| No | (not asked) | (not asked) | **negative** |
| Rather not say | (not asked) | (not asked) | **rather not say** |
| Yes | Yes | any | **positive** |
| Yes | any | 1 to 3 times a month, or once a week or more | **positive** |
| Yes | No | Less than once a month | **negative** |
| Yes | Rather not say | Less than once a month or Rather not say | **rather not say** |
| Yes | No | Rather not say | **rather not say** |

*Names amended by the reconciled decision: "rather not say" is stored as `declined`, unanswered as `notAvailable`, and a SCOFF item 1 "yes" makes the result `positive` (T1).*

- **Positive** = the same protections as a positive SCOFF.
- **Rather not say** = every protection except the GP note (as for "rather not say" on the history question: a choice not to answer, and 0003 asks no reason).
- **Unanswered = not cleared.** If the binge questions have not been answered (declined with "Not now", or a profile saved before this screen existed), numbers, calorie targets and weight-loss goals stay off (`notScreened`), as for a declined SCOFF. Nothing else is blocked; the questions can be answered later from Me › Your answers.
- **Negative is never reassurance.** The 4.4 alerts, the "lost control" re-offer and the 3-month re-screen keep running.

### 1.5 What a positive (or rather-not-say) result switches on (0003 part 4)
- **Numbers lock** (`NumbersLock.eatingAnswers`): numbers off; the person cannot turn them on (0003 4.1, 4.3).
- **Deficit block** (`DeficitBlock.eatingAnswers`): no calorie targets, no weight-loss goal, so "Lose body fat" is not offered (0003 4.1, 4.2). A clinician-set target may later lift it (0003 part 7, level 1b; [G5], [G7]); that path is not built.
- **GP note** (`suggestGp`), positive only: the same kind wording as for a positive SCOFF. It does not say why, and nothing names binge eating or a disorder.
- **Reminders cap**: at most 1 non-safety reminder a day (0012 "Reminders"; `maxReminders`).
- **Streaks off and words-only feedback** follow from the same gate (0012; README §3.6).
- It does **not** tick the binge-eating condition or switch on that approach: that stays the person's own report (0015 decision 7). README §3.6's "food addiction, BED not reported" branch reads this result: positive → the protections above; negative → regular-eating anchors, urge-surfing and distance from one self-chosen trigger food.

### 1.6 Setup, retakes and re-screens
- **Where:** the existing eating-questions step (`EatingQuestionsStep`), always asked, same "Not now" option, same rule that answers are not stored. The step lead changes from "Seven yes-or-no questions" to say there are up to ten, and the "why" line adds that the last three are **Nouri's own questions, not a standard screen** (the unvalidated marking, in plain words). About 10–20 seconds more.
- **During setup** a changed answer replaces the last (a mis-tap corrected), as for the SCOFF.
- **After setup, a retake never relaxes a protection:** the stored result keeps its most protective value (positive > rather not say > negative; by explicit rank in `bingeRetake`, per the reconciled decision), as `EatingScreen.retake` does for the SCOFF and the history answer. Only a clinician-set value may lift the deficit block (0003 part 7).
- **Re-screen** together with the SCOFF: every 3 months while numbers are on; at every 0003 4.4 check-in (the SCOFF re-screen there includes these three questions); and, once a "lost control" log tag exists, after 2 such tags in 14 days (gaps S1). A re-screen can only add protections.
- **Consent withdrawal and unticking binge eating** (0003 part 6, 2026-12-17): unchanged. A positive or rather-not-say binge result is an eating answer that still protects, so `letGo` keeps it, as it keeps a positive SCOFF. Only once `SafetyGates.of` reads it (engine contract above); until then it is cleared on let go and the question is always asked (phase 6b verify round 2).

### 1.7 Romanian wording
- **Status: none yet.** No binge-eating screen has a Romanian validation or translation (Part A "Romanian", Part B §B1); Nouri's own questions have none either, by definition.
- **Method:** the same as the SCOFF (0003 4.1): forward translation by one bilingual person, blind back-translation by a second, reconciliation against the English, both recorded in `knowledge/`, marked **unvalidated**. No permission is needed (own wording). The rule is the same in both languages.
- **Until it exists:** a Romanian-language user is offered the English questions (as 0003 lets a person answer the SCOFF original) or "Not now"; unanswered means not cleared. So until the Romanian text is done, "Lose body fat" stays withheld for anyone who will not answer in English. That is the protective default, not a loosening.
- **Acceptable for a gate** because a gate only adds protections: a less sensitive Romanian version can miss people but never removes a protection from anyone (Part B §B2 item 1).

### 1.8 Items policy and the public repo
- **Nouri's own questions:** both languages may be committed to this public repo (no third-party rights). Q1's "could not stop eating, or could not control what or how much you ate" paraphrases the DSM-5 description of loss of control (APA text, also used in the QEWP and EDE); a short description of a clinical concept, not a reproduced instrument, so no permission is needed (not legal advice; the wording can be changed if ever questioned).
- **Published screens are not used**, so no third-party item wording is added to the repo. ~~If a later decision chooses the BEDS-7, BES or QEWP-5, their item text goes to the **private store**; the repo holds only ids, the scoring rule and the citation (CLAUDE.md "restricted data goes to the private store").~~ Superseded by the reconciled decision ("How items are stored"): the private store does not keep text out of the public Pages bundle, so such text needs written permission before any build friends use.
- **Open, not changed here:** the SCOFF English wording is already in this public repo (`packages/engine/lib/src/profile/scoff.dart`) under 0003's "for the private build, reuse needs no permission". Whether that covers a public repo is still open (Part B §B2 item 2); 0003 already says to confirm the SCOFF terms before any publication.

### 1.9 What Daniel needs to do
**Nothing.** The chosen questions need no money, no permission and no irreversible step, so nothing is added to "Waiting on Daniel". The only legal steps found (asking Takeda about the BEDS-7, or Dr Marsha Marcus to translate the QEWP-5) are needed only if a later decision switches to one of those screens, and none is recommended now.

### 1.10 Premises (0000) and revisit
| Premise | Check | Status |
|---|---|---|
| No published screen combines high BED sensitivity, short length, usable licence and Romanian | Parts A and B; PubMed and web searches Dec 2026 | holds (absence of evidence for Romanian; licence pages partly unreachable) |
| A rule positive on loss of control plus distress or ≥ monthly frequency includes every DSM-5 BED case who answers as meant | DSM-5 criteria A, C, D | holds by construction; real accuracy unknown (C) |
| False positives cost only a withheld goal and a kind GP note | 0003 part 4.1 | holds |
| Nouri's own wording carries no licence | own text | holds |

**Revisit when:** a short binge-eating screen is validated in Romanian or in a general online adult sample (search PubMed again before any release beyond the private build); the BEDS-7 or SDE wording and terms become readable and a study shows better accuracy than this design could have; any person who screened negative later shows binge-eating signals (alerts, lost-control tags); more than about half of people choosing "Lose body fat" screen positive (then report it and look for a validated screen to add **alongside**, both having to clear; the rule itself is never narrowed, because narrowing a gate loosens 0003).

---

## 2. Build spec (engine and setup)

### Engine (`packages/engine`)
1. **New file `lib/src/profile/binge_screen.dart`**, exported from `engine.dart`, with a header comment citing this file and saying "Nouri's own questions from the DSM-5 criteria, unvalidated in both languages; a gate, never a result; the answers are never stored":
   - `const bingeLostControlQuestion`, `bingeUpsetQuestion`, `bingeHowOftenQuestion` (English text from §1.3). Romanian constants only after the translation in §1.7.
   - `enum BingeAnswer { yes, no, ratherNotSay }`
   - `enum BingeFrequency { lessThanMonthly, oneToThreeMonthly, weeklyOrMore, ratherNotSay }`
   - ~~`enum BingeScreen { negative, ratherNotSay, positive }`, **ordered least to most protective** (the order `retake` relies on).~~ Superseded by the reconciled decision's engine contract: `enum BingeScreen { notAvailable, declined, negative, positive }`, `bingeScreenCleared`, and `bingeRetake` by explicit rank.
   - `BingeScreen bingeScreenResult({required BingeAnswer lostControl, BingeAnswer? upset, BingeFrequency? howOften})` implementing §1.4 exactly (amended: plus `required bool scoffSick`, T1). Throws `ArgumentError` if `lostControl == yes` and `upset` or `howOften` is null.
2. **`EatingScreen`** (`profile.dart`): ~~add `final BingeScreen? binge;` (null = not answered, including every profile saved before this ships).~~ Superseded: `final BingeScreen binge` defaulting to `notAvailable`; missing or unknown JSON → `notAvailable`.
   - `retake(...)` takes `required BingeScreen binge` and keeps the more protective of old and new (`index` max; a null old value takes the new one).
   - `keepsAllEatingProtections` also true for `binge == BingeScreen.positive` (only after the `SafetyGates.of` wiring; see the engine contract).
   - `==`, `hashCode`, `toJson` (enum name only) and `fromJson` (missing or unknown name → null).
3. **`SafetyGates.of`** (`gates.dart`):
   - `eatingAnswers` also true when `screen.binge` is `positive` or ~~`ratherNotSay`~~ `declined`.
   - `suggestGp` also true when `screen.binge == positive`.
   - `NumbersLock.notScreened` and `DeficitBlock.notScreened` when `screen == null || ~~screen.binge == null~~` (superseded: `screen.binge == BingeScreen.notAvailable`).
   - `maxReminders` and `allowedGoals` need no change (they read the locks).
4. **`Profile.resolvingBingeEatingRemoval`**: `keepAsEatingAnswer` with no earlier screen leaves `binge: null`; `letGo` also keeps the screen when `binge` is `positive` or `ratherNotSay` (only after the `SafetyGates.of` wiring; see the engine contract).
5. **`approaches.dart`**: `ApproachRuleIds.bingeEatingScreen` doc comment becomes "the binge-eating questions (research/behaviour/conditions/binge-screen.md)"; mark the rule built once the step ships.
6. **Tests** (`packages/engine/test`):
   - every row of the §1.4 table, and the `ArgumentError` case;
   - retake never relaxes: positive then negative stays positive; rather not say then negative stays rather not say; negative then positive becomes positive;
   - `binge == null` → `notScreened` lock and block, "Lose body fat" not in `allowedGoals`, even with a negative SCOFF and "no" history;
   - binge positive → numbers lock, deficit block, GP note, `maxReminders == 1`; rather not say → the same without the GP note;
   - old JSON with no `binge` key loads as null; round trip keeps the value;
   - `letGo` keeps a positive binge result.

### Setup (`app`)
1. **`EatingQuestionsStep`** (`lib/features/onboarding/steps/health_steps.dart`): after the ARFID question, Q1 with Yes / No / Rather not say chips; Q2 and Q3 shown only when Q1 is Yes (clearing them if Q1 changes away from Yes). `_complete` requires Q1, plus Q2 and Q3 when Q1 is Yes. `_save` computes `bingeScreenResult` and passes it to `EatingScreen(...)` or `retake(...)`; the three answers are not stored.
2. **Copy:** the lead says "Up to ten questions, asked of everyone"; the "why" line adds "The last three are Nouri's own questions, not a standard screen." No result, score or label is shown after saving.
3. **Romanian UI:** until the Romanian text exists, show the English questions with the same note the SCOFF uses for an untranslated screen, plus "Not now".
4. **Me › Your answers:** retaking the eating questions includes the three; a profile whose `binge` is null is prompted there (not cleared until answered).
5. **Phase 8:** offer "Lose body fat" only when `SafetyGates.weightLossAllowed`; no separate flag. The goal can then be offered in any build where this step ships.
6. **Checks:** `dart format --line-length 120`, `dart analyze --fatal-infos` (engine), `flutter analyze --fatal-infos` (app), engine and app tests, and `node tool/web_walk.mjs` through the eating step with Q1 Yes and No.

### Records to update when it ships (not done in this commit)
0003 part 4.1 (name the chosen questions, replace "the binge-eating screen for weight goals" with a link here), gaps S1 "Nouri implementation" (7-item BEDS-7 → these three questions), README §3.6, and the `scoff.dart` header if the eating step's description changes.

---

## Part A. Validity and length of each candidate

**Ground rules for Part A.**
- The screen is a **gate**, used like the SCOFF in `packages/engine/lib/src/profile/scoff.dart`: a positive result turns protections on and offers the GP note; the result is never shown as a score and never named as a diagnosis (0003 part 4.1). So the property that matters most is **sensitivity** (few people with BED let through). False positives cost a withheld goal and a gentle GP suggestion, which 0003 already accepts for the SCOFF.
- Grades as in `research/behaviour/README.md`, applied here to accuracy evidence: **A** = meta-analysis of accuracy studies against an interview; **B** = several accuracy studies against an interview, broadly consistent; **C** = one small accuracy study, a questionnaire (not an interview) as the reference, or validity without accuracy.
- New references are **[BQ1]–[BQ43]**. Every source was read as a **PubMed abstract** (December 2026), except [BQ3], whose full text was read through PubMed Central for its tables. Where an abstract held no number, none is given. Short phrases only are quoted.
- What could not be checked: the BEDS-7 scoring algorithm and the SDE item wording and scoring (the publisher pages were not reachable from this session: psychiatrist.com and research.son.rochester.edu are outside the network allowlist; the BEDS-7 paper has a PMC record, PMC4956427, but PMC serves no full text). The BEDS-7 item stems and answer format are printed in [BQ6] Table 1 (review, 17 Dec 2026). Whether Romanian was one of the 26 languages of the 42-country BEDS-7 study [BQ6].

---

### Summary

1. **No screen has been tested for BED accuracy in primary care**, and none in a general online adult sample with good results. A 2026 systematic review found no primary-care study reporting the accuracy of any tool for BED [BQ1]. Updated reviews of people with higher weight (32 studies) call the progress "limited" [BQ2, BQ3]. **C** for any in-app screen in Nouri's setting, whichever is chosen.
2. **The Binge Eating Scale (BES, 16 items) has the most accuracy evidence against interviews**: six studies in higher-weight adults, sensitivity 0.51–0.98 at the usual cut-off of 17, 0.72–0.82 at 15 [BQ3]; the newest and best-designed study (Norway, 276 consecutive obesity-clinic patients, EDE interview, DSM-5) found sensitivity 89.4% and specificity 76.6% at ≥18, AUC 0.89, the best of three questionnaires [BQ4]. **B** in clinical obesity samples; **untested** in general or online samples. Not built on DSM-5 criteria (it measures severity).
3. **The BEDS-7 (7 items) is the only short screen built on DSM-5 BED criteria.** In its one accuracy study it had 100% sensitivity and 38.7% specificity (97 adults, 16 with BED, semistructured interview) [BQ5]. The structure holds across 42 countries and 26 languages in 82,243 online adults, α > 0.80, "moderate" criterion validity, but that study had no interview [BQ6]. **C** for accuracy (one small, developer-funded study; the lower 95% limit for 16/16 is about 79%).
4. **The EDE-Q is sensitive at a low cut-off but long**: global ≥2.5 found 95.5% of BED (specificity 60.2%) [BQ4]; across seven studies BED sensitivity 0.40–0.87 [BQ3]. 28 items. The 12-item EDE-QS measures severity and has **no BED accuracy study** against an interview [BQ12]. **B/C.**
5. **The QEWP-5 and the EDDS miss most BED.** QEWP-5 sensitivity 0.49 (Italy, 604 obesity patients, EDE) [BQ8] and 0.41 (Brazil, 2,297 general-population adults, SCID) [BQ9]; EDDS 20.5% for DSM-5 BED [BQ4], and the DSM-5 EDDS-5 "performed poorly" against SCID-5 in veterans [BQ11]. **B** that both are unfit as a gate.
6. **The SCOFF misses binge eating.** Pooled sensitivity 0.86 overall, lower in studies with BED, men and community samples [BQ13]; in primary care the SCOFF caught 69.6% of BED (reference EDE-Q, not an interview) [BQ15]. The 5-item SDE adds binge items and caught 87.2% of BED in that study [BQ15], but has no interview-based BED study. **No validated "SCOFF plus one binge question" exists** (none found).
7. **No validated single-question adult BED screen was found.** ISBEDS was not found on PubMed or the web. ADO-BED is for adolescents only [BQ19].
8. **No Romanian-validated binge-eating screen was found** on PubMed (searches below). Romanian studies used the EAT-26, EDE-Q and SCOFF without validation, or validated other constructs [BQ22]–[BQ28].

**Meaning for the gate (validity only; licence and wording decide the rest).** Only two instruments combine high sensitivity with tolerable length: the **BEDS-7** (short, DSM-5-based, weakest accuracy evidence) and the **BES** (16 items, best accuracy evidence, clinical samples only). The QEWP-5, EDDS and SCOFF alone fail the sensitivity test. Whatever is chosen, a negative screen is never reassurance (as for the SCOFF, 0003 part 4.1), and the "lost control" re-screen (gaps S1) stays.

---

### Key table

Sensitivity/specificity are for **BED against a diagnostic interview** unless the cell says otherwise.

| Instrument | Items, burden | Built on DSM-5? | Best accuracy evidence vs interview | Samples | Cut-off | Romanian version (PubMed) | Grade (accuracy) |
|---|---|---|---|---|---|---|---|
| **BEDS-7** (Herman 2016) | 7; about 1–2 min | Yes (items from DSM-5 criteria) [BQ5] | Sens 100%, spec 38.7% (n = 97, 16 BED) [BQ5]; review lists spec 0.34–0.48 by BMI range (n = 80) [BQ3] | US multisite (recruitment setting not seen; [BQ6] calls it a community sample); 42-country online n = 82,243 (no interview) [BQ6]; Chile, high-symptom adults [BQ7] | Item algorithm (not seen first-hand) | None found; 42-country languages not confirmed | **C** |
| **BES** (Gormally 1982) | 16 statement groups; about 5 min | No (pre-DSM; severity of binge eating) [BQ10] | Sens 89.4%, spec 76.6% at ≥18, AUC 0.89 (n = 276, EDE, DSM-5) [BQ4]; range 0.51–0.98 / 0.48–0.77 at 17 (6 studies) [BQ3] | Obesity and bariatric clinics; Malay hospital + volunteers [BQ20] | 17 usual; 15–18 for screening [BQ3] | None found | **B** (clinical); untested online |
| **EDE-Q** (global score) | 28; about 10 min | Partly (binge-frequency items; global score is attitudes) | Global ≥2.5: sens 95.5%, spec 60.2%; ≥3.26: 65.9% / 76.1% [BQ4]; BED 0.40–0.87 / 0.62–1.0 (7 studies) [BQ3] | Obesity clinics, small mixed samples | 2.5 (screen) to 3.26 | Used unvalidated in one student study [BQ22] | **B/C** |
| **EDE-QS** | 12; about 3 min | No (severity) | None for BED vs interview; "sufficiently sensitive" to separate ED from no ED [BQ12] | UK clinics, students, charity volunteers | ≥15 used in surveys | None found | **C** |
| **EDDS / EDDS-5** (Stice) | 22–23; about 5 min | EDDS-5 yes | Original: kappa .83 with interview diagnoses (n = 367 women, mixed ED) [BQ29]; DSM-5 BED sens 20.5%, spec 95.8% [BQ4]; EDDS-5 "performed poorly" vs SCID-5 (n = 166) [BQ11] | Women, veterans, obesity clinic | Diagnostic algorithm | None found | **B** (against use) |
| **QEWP-5** (Yanovski 2015) | 26 items with skips (grade C: secondary sources, appendix not seen) | Yes | Sens 0.49, spec 0.93, PPV 0.34 (n = 604, EDE) [BQ8]; sens 0.41, spec 0.90 (n = 2,297 general population, SCID by phone) [BQ9] | Italy obesity clinic; Brazil general population | Diagnostic algorithm | None found | **B** (against use) |
| **PHQ-ED** (PHQ eating module; added 17 Dec 2026) | 2 binge stems + frequency follow-up (module: 6 yes/no + 2 follow-ups) | No (DSM-IV, twice weekly) | Sens 100%, spec 91.7–92.4%, PPV 0.15–0.19 (n = 348 interviewed, EDE; cut-off reported inconsistently) [PQ2]; 89% / 96% in a subset of unreported size [PQ1] | US HMO members aged 18–35 | Both stems + frequency | None found | **C** |
| **SCOFF** (current gate) | 5 yes/no; under 1 min | No (AN/BN) | Pooled 0.86 / 0.83 all EDs, lower with BED [BQ13]; 84% / 80% adults [BQ14]; BED 69.6% vs EDE-Q [BQ15] | 25 studies; primary care | ≥2 | Unvalidated in use (0003 4.1) [BQ28] | **A** all EDs / **C** for BED |
| **SDE** (Maguen 2018) | 5 yes/no; under 1 min | Covers AN, BN, binge eating | BED 87.2% correctly classified, reference **EDE-Q not interview** [BQ15] | US primary care (veterans); Chinese students [BQ16]; US college survey [BQ17] | ≥2 | None found | **C** |
| **BED-Q** (Linnet 2026) | Short (count not given in abstract) | Yes (SCID DSM-5 reference) | AUC 0.86, cut-off 12 [BQ18] | Danish adults with type 2 diabetes, n = 364 | 12 | None found | **C** |
| **BEDT** (from BULIT-R) | 23 | No (DSM-IV era) | 100% / 100% (n = 41, 15 BED) [BQ21] | Overweight adults | 75–80 | None found | **C** |
| **ADO-BED** | 10 (first 2 as screen) | Yes | Sens 1.0, spec 0.27 with first two questions (n = 94) [BQ19] | **Adolescents** with obesity | "Yes" to Q1 or Q2 | None found | **C**; not for adults |
| **Single question / SCOFF + 1 binge question** | 1–6 | Varies | **No adult study vs interview found** | none | none | none | **Unresearched** |
| **ISBEDS** | not found | not found | Not found on PubMed or web search | none | none | none | **Not found** |

---

### Details by instrument

#### BEDS-7 (Binge-Eating Disorder Screener-7)
- **Development:** a 20-item pool from DSM-5 criteria, existing tools and three experts; 13 items after cognitive interviews; then a multisite study with a semistructured diagnostic interview, the pilot BEDS and the BES. Of 97 participants, 16 had BED (16% of women, 17% of men). Seven items gave **100% sensitivity and 38.7% specificity**; the algorithm was chosen to minimise "false negatives and false positives" with the fewest items [BQ5]. The first author's listed affiliation is Shire Development, a drug company, so the study is industry-led [BQ5]. **C.**
- **What 16/16 means:** with only 16 cases, the 95% interval for sensitivity runs from about 79% to 100% (exact binomial, computed here). Specificity of 38.7% means most positives in a low-prevalence group will be false. The 2026 review lists the study as n = 80 with specificity 0.34–0.48 by BMI range, and notes "a high number of false positives" [BQ3].
- **Cross-cultural validity, no accuracy:** 42 countries, 26 languages, 82,243 online adults; scalar invariance across languages and countries, α > 0.80, "moderate criterion validity" [BQ6]. A Spanish adaptation (Chile, 435 high-symptom adults) found a two-factor structure, ω = 0.706, and asked for diagnostic-accuracy studies [BQ7]. **C.**
- **Use:** physicians who tried it found it easy and valuable (survey of 245 US doctors) [BQ30]. Used as a prevalence screen in students (9.6–31% positive) [BQ31, BQ32] and after bariatric surgery, where higher scores went with less weight loss [BQ33]. High positive rates in student samples reflect the low specificity. **C.**
- **Burden:** 7 items, the shortest DSM-5-based option. Time frame (last 3 months) and format (two yes/no items, then five items rated never-or-rarely to always; item 7 asks about vomiting) are reported in [BQ6]; the positive-screen algorithm was not seen first-hand.

#### Binge Eating Scale (BES)
- **Origin:** 16 items describing behaviour and feelings during binges, built to grade severity in people with obesity; it separated interviewer-rated no, moderate and severe binge eating [BQ10]. It predates DSM BED criteria and has no frequency or duration rule. **C** for DSM fit.
- **Accuracy (all against interviews, all in higher-weight clinical samples):**
  - Norway 2026, 276 consecutive obesity-clinic referrals, EDE interview, DSM-5: BED prevalence 21%; BES ≥18 sensitivity 89.4%, specificity 76.6%, AUC 0.89, better than EDE-Q (0.82) and far better than EDDS [BQ4]. **B** (best-designed study).
  - Italy 2000, 344 obese outpatients, SCID: ≥17 sensitivity 84.8%, specificity 74.6%, PPV 26.2%, NPV 97.9% (prevalence 7.5%) [BQ34].
  - Brazil 2006, 178 women: ≥17 sensitivity 97.8%, specificity 47.7% [BQ35].
  - US 2013, 473 bariatric candidates, SCID: ROC-optimal cut-off 17, 78% of BED correctly classified; "false positives can be expected" [BQ36].
  - France 2019, 1,484 bariatric patients, lifetime BED by SCID: ≥17 sensitivity 50.8%, specificity 74.7%; "a poor predictor" of lifetime BED [BQ37].
  - US 1995, 126 women, EDE: of BES-positive women only 51.8% had BED; 92.9% of BES-negative women were confirmed negative [BQ38].
  - Malay version, 2013, hospital outpatients and volunteers, SCID: sensitivity 84.6%, specificity 94.9%, AUC 0.95 [BQ20].
  - Review of six studies: sensitivity >0.8 in four; lower cut-offs (15–18) suit screening [BQ3].
- **Gaps:** no study in a general or online adult sample; no men-only analysis seen; lifetime BED is caught less well [BQ37]. Chinese students: α 0.813, r 0.76–0.78 with BEDS-7 and binge frequency, no interview [BQ39].
- **Burden:** 16 items, each a choice of 3–4 statements; longer to read than the BEDS-7, and the statements describe binge feelings in detail.

#### EDE-Q, its binge items, and the EDE-QS
- **EDE-Q (28 items):** in the Norwegian study, global ≥2.5 had sensitivity 95.5% and specificity 60.2%; the usual female cut-off 3.26 dropped sensitivity to 65.9% [BQ4]. In 41 overweight adults the Eating Concern subscale had 87% sensitivity and 100% specificity [BQ21]. Across seven studies, BED sensitivity 0.40–0.87; sensitivity for objective binges was higher than for subjective binges [BQ3]. **B/C.**
- **Binge items alone:** the review found no study that validates the EDE-Q binge-frequency items as a stand-alone BED screen [BQ3]. **Unresearched.**
- **EDE-QS (12 items):** developed by Rasch analysis for session-by-session outcome tracking; α .913, test-retest ICC .93, r .91 with the full EDE-Q [BQ12]. No BED accuracy study against an interview was found. It is a severity measure, not a gate. **C.**

#### EDDS and EDDS-5 (Stice)
- Original 2000: diagnoses agreed with interviews (mean kappa .83) in 367 women with and without EDs [BQ29]. Further validity in 2004 [BQ40].
- **DSM-5 BED:** sensitivity 20.5%, specificity 95.8% in 276 obesity patients [BQ4]. EDDS-5 against SCID-5 in 166 veterans: "performed poorly", very low sensitivity [BQ11]. **B against use as a gate.**

#### QEWP-5 (Questionnaire on Eating and Weight Patterns-5)
- Updated for DSM-5 in 2015 [BQ41] (no abstract). 26 items with skip logic, according to secondary sources; the appendix was not seen (grade C; challenge check, 17 Dec 2026).
- Italy, 604 adults seeking obesity treatment, EDE: sensitivity 0.49, specificity 0.93, PPV 0.34, NPV 0.96, kappa 0.35 [BQ8].
- Brazil, 2,297 general-population adults (the only general-population accuracy study found), SCID for DSM-IV by phone, given to all screen-positives and a subset of screen-negatives: BED sensitivity 0.41, specificity 0.90; "less utility" for BED on its own [BQ9]. Partial verification: about 305 of 2,297 re-interviewed (all screen-positives plus paired screen-negatives). The QEWP-5 was read out by lay interviewers, not self-completed, and the SCID was DSM-IV adapted for DSM-5, according to the companion paper (PMID 35044479). Only 29 people had BED. Brazilian translation followed full back-translation [BQ42].
- Review: QEWP versions 0.49–0.73 / 0.80–0.93 for BED, very low for subjective binges [BQ3]. **B against use as a gate.**

#### SCOFF, SCOFF plus a binge question, and the SDE
- **SCOFF:** pooled sensitivity 0.86, specificity 0.83 (25 studies); sensitivity lower in studies with BED, more men or community samples; best evidence is for young women with AN/BN [BQ13]. USPSTF review: 84% / 80% in adults [BQ14]. Brazilian students, MINI interview: 80% / 71.5% for all EDs [BQ43]. **A** for EDs overall, not for BED.
- **SCOFF plus one binge question:** no study was found that adds a binge question to the SCOFF and tests it against an interview. Writing one would be a new, unvalidated instrument (grade C as Nouri's own wording, like the ARFID question in 0003 4.1).
- **SDE (5 yes/no, ≥2 positive):** in primary-care veterans, it classified 87.2% of BED, against 69.6% for the SCOFF, with better specificity than the EDS-PC; but the reference was the EDE-Q, a questionnaire [BQ15]. Chinese version: r 0.664 with SCOFF, no interview [BQ16]. A US college survey of 84,735 students replaced the SCOFF with the SDE "to capture binge-eating disorder" [BQ17]. **C.** Not validated in people with higher weight [BQ3].

#### Single-question and adolescent screens
- **ADO-BED:** 10 items for adolescents with obesity; "yes" to either of the first two questions gave sensitivity 1.0, specificity 0.27 (n = 94; these figures are from the review [BQ3]; the [BQ19] abstract reports risk bands instead). Adolescents only. Under-18s already have numbers forced off and no deficit (0003 part 5), so the goal gate does not need it.
- **LOC/binge eating screening tool** (Manasse 2021, n = 364): binge eating 0.64–0.85 / 0.70–0.82 [BQ3]; length not seen. **C.**
- **Single adult question:** none found with interview-based accuracy for BED. The nearest is the **VA-BES** (one item on binge episodes per week; ≥2 a week was the best cut-off), checked against the QEWP-R questionnaire, not an interview, in 116 veterans in a weight programme (BED 7.8%) [L9]. **C**; its ≥2-a-week cut-off is far narrower than a gate needs. Otherwise **unresearched.**
- **ISBEDS:** no record on PubMed; a web search found only the BEDS-7. Not evaluable.

#### Romanian
- PubMed searches: "romanian binge eating validation"; "Romania eating disorder questionnaire psychometric"; "romanian (EDE-Q OR Binge Eating Scale OR SCOFF OR Eating Disorder Examination)". **No Romanian validation of any binge-eating screen was found.**
- What exists: Romanian students given an unvalidated EDE-Q [BQ22]; adults given the SCOFF (α 0.618, already cited in 0003 4.1) [BQ28]; EAT-26 in Romanian adolescents with "suboptimal fit" [BQ23] and in students [BQ24]; validated Romanian versions of other scales (children's TFEQ-R21 [BQ25], Intuitive Eating Scale-2 with poor test-retest [BQ26], Body Appreciation Scale-2 [BQ27]).
- Whether a non-validated translation is acceptable for a gate is the same question 0003 4.1 already decided for the SCOFF (forward and blind back-translation, marked unvalidated, cut-off unchanged). That decision applies by analogy; Part B checks the licence terms for translation.

---

### Worked example: what a gate would do (illustration, not a trial)

At the 14% BED prevalence of adults seeking obesity treatment (gaps [G1]), per 100 people:

| Screen (accuracy from) | People with BED caught (of 14) | False positives (of 86) | Negative screens that are wrong |
|---|---|---|---|
| BEDS-7 (100% / 38.7%) [BQ5] | 14 | 53 | about 0 (point estimate; small study) |
| BES ≥18 (89.4% / 76.6%) [BQ4] | 12–13 | 20 | about 1.5 of 67 |
| EDE-Q ≥2.5 (95.5% / 60.2%) [BQ4] | 13 | 34 | about 0.6 of 52 |
| QEWP-5 (49% / 93%) [BQ8] | 7 | 6 | about 7 of 87 |
| EDDS (20.5% / 95.8%) [BQ4] | 3 | 4 | about 11 of 93 |

Arithmetic only (grade C): it carries the uncertainty of each source study, and Nouri's users are not an obesity clinic. For a gate whose false positive costs only a withheld goal, the first three rows are acceptable and the last two are not.

---

### Searches run (PubMed, December 2026)
"Binge Eating Disorder Screener BEDS-7"; "BEDS-7 sensitivity specificity diagnostic interview"; "Binge Eating Scale diagnostic accuracy binge eating disorder interview"; "\"Binge Eating Scale\" (sensitivity OR ROC) interview"; "Gormally binge eating scale obese" (to 1985); "Eating Disorder Diagnostic Scale DSM-5 validation"; "\"Eating Disorder Diagnostic Scale\" DSM-5"; "\"Eating Disorder Diagnostic Scale\" Stice[Author]"; "Questionnaire on Eating and Weight Patterns-5 validation"; "Yanovski Questionnaire on Eating and Weight Patterns DSM-5"; "EDE-QS short form validation"; "SCOFF binge eating disorder sensitivity"; "\"Screen for Disordered Eating\" validation"; "single question screen binge eating"; "ISBEDS binge eating screening"; "binge eating disorder screening tools systematic review diagnostic accuracy self-report" (from 2018); the three Romanian searches above. Web: "ISBEDS binge eating disorder screener"; "ADO eating disorder screening questionnaire"; SDE item format; International Sex Survey languages.

---

### References for Part A ([BQ])

- [BQ1] Kozmér S, et al. Accuracy and suitability of eating disorder screening tools for binge eating disorder and bulimia nervosa in a primary care setting: a systematic review and narrative summary. BJGP Open 2026;10(2). PMID 41062252. doi:10.3399/BJGPO.2025.0149 (= gaps [G2])
- [BQ2] House ET, et al. Identifying eating disorders in adolescents and adults with overweight or obesity: a systematic review of screening questionnaires. Int J Eat Disord 2022;55(9):1171–1193. PMID 35809028. doi:10.1002/eat.23769
- [BQ3] House ET, et al. Identifying eating disorders in adolescents and adults living with higher weight: an updated systematic review of questionnaire diagnostic accuracy. Int J Eat Disord 2026. PMID 42163036. doi:10.1002/eat.70132 (full text read via PMC13536217)
- [BQ4] Kleppe et al. Identifying binge-eating disorder in obesity treatment: prevalence and screening instruments. Int J Eat Disord 2026. PMID 43139654. doi:10.1002/eat.70288
- [BQ5] Herman BK, et al. Development of the 7-item Binge-Eating Disorder Screener (BEDS-7). Prim Care Companion CNS Disord 2016;18(2). PMID 27486542. doi:10.4088/PCC.15m01896
- [BQ6] Gewirtz-Meydan A, et al. Cross-cultural validation of the Binge Eating Disorder Screener-7 (BEDS-7) across 42 countries. Int J Eat Disord 2025. PMID 40040591. doi:10.1002/eat.24365 (= gaps [G10])
- [BQ7] Escandón-Nagel N, et al. Cross-cultural adaptation and psychometric evaluation of the Spanish BEDS-7 in a high-symptom Chilean sample. J Eat Disord 2026. PMID 42069661. doi:10.1186/s40337-026-01623-9
- [BQ8] Calugi S, et al. Psychometric properties of the Italian version of the QEWP-5 and its accuracy in screening for binge-eating disorder in patients seeking treatment for obesity. Eat Weight Disord 2020. PMID 31784945. doi:10.1007/s40519-019-00818-1
- [BQ9] Moraes CEF, et al. Concurrent validity of the Brazilian Portuguese version of the QEWP-5 in the general population. Eat Behav 2021. PMID 34562857. doi:10.1016/j.eatbeh.2021.101571
- [BQ10] Gormally J, et al. The assessment of binge eating severity among obese persons. Addict Behav 1982;7(1):47–55. PMID 7080884. doi:10.1016/0306-4603(82)90024-7
- [BQ11] Maguen S, et al. Validation of the EDDS-5 self-report survey against the SCID-5 diagnostic interview in US veterans. Eat Behav 2024. PMID 38335645. doi:10.1016/j.eatbeh.2024.101846
- [BQ12] Gideon N, et al. Development and psychometric validation of the EDE-QS, a 12 item short form of the EDE-Q. PLoS One 2016;11(5):e0152744. PMID 27138364. doi:10.1371/journal.pone.0152744
- [BQ13] Kutz AM, et al. Eating disorder screening: a systematic review and meta-analysis of diagnostic test characteristics of the SCOFF. J Gen Intern Med 2020. PMID 31705473. doi:10.1007/s11606-019-05478-6
- [BQ14] Feltner C, et al. Screening for eating disorders in adolescents and adults: evidence report and systematic review for the USPSTF. JAMA 2022. PMID 35289875. doi:10.1001/jama.2022.1807
- [BQ15] Maguen S, et al. Screen for Disordered Eating: improving the accuracy of eating disorder screening in primary care. Gen Hosp Psychiatry 2018. PMID 28987918. doi:10.1016/j.genhosppsych.2017.09.004
- [BQ16] Cheung TYC, et al. Using the Chinese version of the Screen for Disordered Eating to assess disordered eating. Healthcare (Basel) 2025;13(19). PMID 41095544. doi:10.3390/healthcare13192458
- [BQ17] Piccolo et al. Food insecurity and positive eating disorder screens in US college students. Int J Eat Disord 2026. PMID 43194546. doi:10.1002/eat.70300
- [BQ18] Linnet et al. Validation of the Binge Eating Disorder Questionnaire (BED-Q) in individuals with type 2 diabetes. J Eat Disord 2026. PMID 42169177. doi:10.1186/s40337-026-01631-9
- [BQ19] Chamay-Weber C, et al. Screening obese adolescents for binge eating disorder in primary care: the Adolescent Binge Eating Scale. J Pediatr 2017;185:68–72. PMID 28285753. doi:10.1016/j.jpeds.2017.02.038
- [BQ20] Robert SA, et al. The validation of the Malay version of the Binge Eating Scale: a comparison with the SCID. J Eat Disord 2013;1:28. PMID 24999407. doi:10.1186/2050-2974-1-28
- [BQ21] Vander Wal JS, et al. The EDE-Q, BULIT-R, and BEDT as self-report measures of binge eating disorder. Eat Behav 2011. PMID 22051358. doi:10.1016/j.eatbeh.2011.07.006
- [BQ22] Pleșea-Condratovici C, et al. Perception versus actual weight: body image dissatisfaction ... among Romanian health sciences students. Healthcare (Basel) 2025;13(23). PMID 41373335. doi:10.3390/healthcare13233118
- [BQ23] Ispas et al. Eating disorder risk among adolescents: the influence of dietary patterns, physical activity, and BMI. Nutrients 2025;17(6):1067. PMID 40292492. doi:10.3390/nu17061067
- [BQ24] Sporea et al. The interplay between stress and eating attitudes: a cross-sectional study among Romanian physical therapy students. J Clin Med 2025;14(5):1755. PMID 40095861. doi:10.3390/jcm14051755
- [BQ25] Steff et al. Toward a Romanian version of the Three-Factor Eating Questionnaire-R21 for children and adolescents. Dev Period Med 2019. PMID 30954981. doi:10.34763/devperiodmed.20192301.4553
- [BQ26] Vintilă et al. The Romanian version of the Intuitive Eating Scale-2. Body Image 2020. PMID 33157397. doi:10.1016/j.bodyim.2020.09.009
- [BQ27] Swami V, et al. Factor structure and psychometric properties of a Romanian translation of the Body Appreciation Scale-2. Body Image 2017. PMID 28863282. doi:10.1016/j.bodyim.2017.08.001
- [BQ28] Molnar RI, et al. Associations between problematic internet use, attentional control, and mental health symptoms in Romanian adults. Diseases 2026;14(6). PMID 42346282. doi:10.3390/diseases14060189 (PMC13298476, cited in 0003 4.1)
- [BQ29] Stice E, Telch CF, Rizvi SL. Development and validation of the Eating Disorder Diagnostic Scale. Psychol Assess 2000;12(2):123. PMID 10887758. doi:10.1037//1040-3590.12.2.123
- [BQ30] Herman BK, et al. Use and value of the 7-item Binge Eating Disorder Screener in clinical practice. Prim Care Companion CNS Disord 2017. PMID 28682526. doi:10.4088/PCC.16m02075
- [BQ31] Shenoy SK, et al. Borderline personality disorder and its association with bipolar spectrum and binge eating disorder in college students from South India. Asian J Psychiatr 2019. PMID 31302438. doi:10.1016/j.ajp.2019.07.017
- [BQ32] Radwan H, et al. The association of binge eating with internet addiction, body shape concerns, and BMI among university students in the UAE. J Eat Disord 2025. PMID 39930515. doi:10.1186/s40337-025-01205-1
- [BQ33] Acosta PFC, et al. Binge eating and grazing behaviors at 5 years after metabolic bariatric surgery. Surg Obes Relat Dis 2026. PMID 43126725. doi:10.1016/j.soard.2026.11.005
- [BQ34] Ricca V, et al. Screening for binge eating disorder in obese outpatients. Compr Psychiatry 2000;41(2):111–115. PMID 10741889. doi:10.1016/s0010-440x(00)90143-3
- [BQ35] Freitas SR, et al. The assessment of binge eating disorder in obese women: a comparison of the BES with the SCID. Eat Behav 2006;7(3):282–289. PMID 16843232. doi:10.1016/j.eatbeh.2005.09.002
- [BQ36] Grupski AE, et al. Examining the Binge Eating Scale in screening for binge eating disorder in bariatric surgery candidates. Obes Surg 2013;23(1):1–6. PMID 23104387. doi:10.1007/s11695-011-0537-4
- [BQ37] Quilliot D, et al. Links between traumatic experiences in childhood or early adulthood and lifetime binge eating disorder. Psychiatry Res 2019;276:134–141. PMID 31082748. doi:10.1016/j.psychres.2019.05.008
- [BQ38] Greeno CG, Marcus MD, Wing RR. Diagnosis of binge eating disorder: discrepancies between a questionnaire and clinical interview. Int J Eat Disord 1995;17(2):153–160. PMID 7757096.
- [BQ39] Yan WS, et al. Validation and psychometric properties of the Chinese version of the Binge Eating Scale in young adults. Psychol Res Behav Manag 2024. PMID 38628983. doi:10.2147/PRBM.S456275
- [BQ40] Stice E, et al. Eating Disorder Diagnostic Scale: additional evidence of reliability and validity. Psychol Assess 2004;16(1):60. PMID 15023093. doi:10.1037/1040-3590.16.1.60
- [BQ41] Yanovski SZ, et al. The Questionnaire on Eating and Weight Patterns-5: an updated screening instrument for binge eating disorder. Int J Eat Disord 2015;48(3):259–261. PMID 25545458. doi:10.1002/eat.22372
- [BQ42] Moraes CEF, et al. Cross-cultural adaptation of the Brazilian version of the QEWP-5. Trends Psychiatry Psychother 2020. PMID 32130307. doi:10.1590/2237-6089-2019-0029
- [BQ43] Teixeira AA, et al. The Brazilian version of the SCOFF questionnaire ... validation study in a university population. Braz J Psychiatry 2021. PMID 33656140. doi:10.1590/1516-4446-2020-1667

---

## Part B. Licence and Romanian availability of each candidate

**How the screen is used** (unchanged, 0003 4.1 and [README](README.md) §3.6): a **gate**. A positive result turns protections on (no deficit, numbers off, GP or eating-disorder-service note). It is never shown as a score and never called a diagnosis. Licence questions below are about showing the items and storing them, not about any score display.

**Method.** PubMed searched with generic words only (each instrument name, plus "Romanian" or "Romania" with "binge", "eating disorder", "validation", "psychometric"). Copyright status read from PubMed/PMC metadata. Two full texts read in PMC: Yanovski 2015 (QEWP-5, [L4]) and Gewirtz-Meydan 2025 (BEDS-7 across 42 countries, [L2]); the EDE-QS paper [L6] was searched for licence text. Licence pages for CREDO (EDE-Q), the Oregon Research Institute (EDDS), PhenX and InsideOut **could not be opened** (blocked hosts in this session); where a statement below comes only from a web-search summary it is marked *secondary*. Short phrases only are quoted. No personal data in any query.

**This is not legal advice.** It records what the sources say; where they are silent, it says so.

### B1. The answer in one table

"Private app" = shown to Daniel's family and friends in a free app that is not sold. "Public repo" = item wording committed to this GitHub repository.

| Instrument | Copyright holder | Licence terms found | Permission / cost | Items in free private app | Items in public repo | Romanian translation or validation |
|---|---|---|---|---|---|---|
| **QEWP-5** (Yanovski 2015) [L4] | Authors (Yanovski, Marcus, Wadden, Walsh); article in Int J Eat Disord (Wiley) | **Primary, verified:** "may be used by investigators and clinicians without cost", source cited, "copyright observed". **Adapting or translating needs permission** from Dr Marsha Marcus (University of Pittsburgh), contact in the paper | Free to use. **Romanian version needs written permission** | Yes (English). Romanian only after permission | Not covered by the grant (it covers use, not publication). Keep item text in the private store | **None found.** Brazilian Portuguese adaptation [L5a] and validation [L5b] exist |
| **BEDS-7** (Herman 2016) [L1] | **© 2014 Shire US Inc.** (Shire is now part of Takeda; *secondary, not verified*). Article © 2016 Physicians Postgraduate Press; its PDFs say it is "illegal to post" them | **None found.** No Shire, Takeda or journal page gives reuse terms. Widely hosted by clinics and charities (e.g. InsideOut Institute) without stated terms | **Unclear: ask Takeda.** No fee seen | Probably tolerated in practice, but not granted in writing | **No** without written permission | **None.** Translated into 25 languages for the International Sex Survey [L2]; **Romania was planned but dropped** ("could not get timely ethical approval"). Translations are on OSF (not opened); no Romanian file is expected |
| **BES** (Gormally 1982) [L3] | © 1982 Pergamon Press (now Elsevier) | **None found.** Circulates freely; commercial platforms sell digital versions; no publisher or author statement | Ask Elsevier (permissions) | Grey: no grant found | **No** without permission | **None found.** Arabic, Spanish, Turkish validations exist; no Romanian |
| **EDE-Q 6.0** binge items (13–15) (Fairburn & Beglin 2008) | © 2008 Christopher G. Fairburn and Sarah Beglin; administered by CREDO, Oxford | *Secondary (CREDO page via search, CamCOPS, CORC):* free "for non-commercial research use only", "no permission need to be sought"; commercial use or chargeable software needs a CREDO licence | Free for non-commercial use. Translations: contact CREDO | Yes (non-commercial clinical use; a free private app fits, *secondary*) | Grey: the grant covers use, not public republication. Keep item text in the private store | **No published Romanian version or validation found.** Romanian studies used "the EDE-Q" without reporting a validation [L10], [L11]. CREDO's translation list could not be checked |
| **EDE-QS** (Gideon 2016) [L6] | Article © 2016 Gideon et al, **CC BY 4.0** (PLOS ONE; form in S2 Appendix). Item wording is **derived from the EDE-Q**; circulated forms credit "© Fairburn and Beglin" (*secondary*) | Article CC BY; whether CC BY reaches the EDE-Q-derived wording is not settled | Treat as EDE-Q terms (free non-commercial) | Yes, as for EDE-Q | Grey, as for EDE-Q | None found (Chinese, Arabic parent versions exist) |
| **EDDS / EDDS-5** (Stice) | Eric Stice | Distributed free from his measures page at the Oregon Research Institute (*secondary*; page not opened). One low-reliability source says fees may apply for commercial or large-scale use | Probably free for non-commercial use; **confirm with the author** | Probably yes (unconfirmed) | Unconfirmed: ask | None found |
| **SCOFF** + one Nouri binge question | SCOFF: © 1999 BMJ (Morgan, Reid, Lacey) [L7]. The extra question: Nouri's own wording | SCOFF: no open licence; 0003 already decided "for the private build, reuse needs no permission" and to confirm terms before publication. Nouri's own question: no third-party rights | SCOFF as 0003. Own question: none | Yes | SCOFF English is **already** in this repo (`packages/engine/lib/src/profile/scoff.dart`) under 0003's decision. Own question: yes | SCOFF: no validated Romanian version; used unvalidated in Romania [L8]. Own question: Nouri translates |
| **Single-question screens** (e.g. VA Binge Eating Screener, Dorflinger 2017 [L9]) | Article © 2017 Elsevier; authors are VA staff | No licence statement found. A single short question has thin protection, and Nouri can write its own equivalent | None needed for Nouri's own wording | Yes (own wording) | Yes (own wording) | None (own Romanian wording) |
| **ESP** (Cotton 2003, 4 items) [L12] | © 2003 Society of General Internal Medicine; free full text in PMC | No licence statement | Not checked further (not binge-specific) | Grey | Grey | None found |
| **ADO** (adolescent binge-eating questionnaire) | French, adolescents with obesity | Not found | — | **Out of scope:** adolescents, and Nouri gives no deficit under 18 (0003 part 5) | — | None |
| **"ISBEDS"** | **Not identified.** No instrument by this name in PubMed or web search | — | — | — | — | — |

#### Romanian-available eating-disorder instruments (none is a binge screen that fits)

| Instrument | Romanian status | Why it does not fit |
|---|---|---|
| **EDI-3** (Garner; PAR) | Commercial Romanian adaptation and norms by Cognitrom, Cluj (Miclea, Joja, Albu; *secondary*). Used with Romanian students (37.1% "at risk", Craiova, Frontiers 2025, *secondary*) | Paid, licensed test with 91 items; cannot be put in an app or repo; not a binge screen |
| **EAT-26** | Used in Romanian adolescents; confirmatory factor analysis showed "suboptimal fit" [L13] | Not a binge screen; restrictive-eating focus; 26 items |
| **DEBQ** | Romanian adult validation (Nutrients 2021, *secondary*) | Eating style (emotional, external, restrained), not a disorder screen |
| **CTFEQ-R21** | Preliminary Romanian version for children [L14] | Children; eating style |
| **SCOFF** | Unvalidated Romanian use [L8]; already Nouri's gate | Weak for binge-eating disorder (0003 4.1) |

**Bottom line for Romanian.** No binge-eating screen has a published Romanian translation or validation. Whatever is chosen, the Romanian version will be a Nouri translation, **marked unvalidated**, exactly as 0003 already does for the SCOFF, PHQ-2, GAD-2 and AUDIT-C.

---

### B2. What this means for Nouri

1. **Is a non-validated Romanian translation acceptable for a gate?** Yes, by the rule 0003 already applies (part 2.1 and 4.1): a gate only *adds* protections, so a Romanian version that is less sensitive than the English one can miss people but never removes a protection from anyone; a negative result is never treated as reassurance; the alerts (4.4) and re-screens keep running. The method is the same: forward translation, blind back-translation, reconciliation, translators recorded in `knowledge/`, version marked unvalidated, English original on offer. Grade **C** (a Nouri rule; no study tests unvalidated gates). One condition is new: **where the licence requires permission to translate (QEWP-5; probably BEDS-7), the Romanian text may not be made until permission is in writing.**
2. **The public repo.** None of the candidates has a licence that clearly allows publishing its item wording in a public repository. For any instrument chosen, the item text (both languages) belongs in the **private store**, and this repo holds only item ids, the scoring rule and the citation. That follows CLAUDE.md ("restricted data goes to the private store, never this public repo"). *Noted, not changed here:* the SCOFF English wording is already in `scoff.dart` under 0003's "reuse needs no permission" decision for the private build; whether that covers a public repo is the same open question.
3. **Asking permission is a legal step**, so under CLAUDE.md it would be Daniel's (or done in his name with his OK). It costs nothing in the cases found. What would be asked:
   - **QEWP-5:** permission to translate into Romanian (Dr Marsha Marcus, University of Pittsburgh). Use in English needs none.
   - **BEDS-7:** permission to use, translate and store the items (Takeda, as Shire's successor; or the corresponding author).
   - **EDE-Q / EDE-QS:** none for non-commercial use; optionally ask CREDO whether a Romanian EDE-Q translation exists.
   - **BES:** Elsevier permissions.
4. **A licence-free fallback.** Nouri can write its own short binge questions mapped one-to-one to the DSM-5 criteria (episodes, loss of control, distress, at least weekly for 3 months, no regular compensation). No third-party rights apply, and both languages can live in the repo. Cost: **no validation at all**, in either language, so its accuracy is unknown; section 1 above weighs that against a validated English instrument with an unvalidated Romanian translation, and chooses it. Grade **C**.
5. **Licence ranking alone** (validity is Part A): clearest is **QEWP-5** (free, written terms, a named contact for translation), then **EDE-Q binge items / EDE-QS** (free non-commercial, terms *secondary*), then **EDDS-5** (probably free, unconfirmed), then **BEDS-7** and **BES** (no terms found; permission needed for anything beyond private use). A Nouri-written item set has no licence cost but no evidence.

---

### B3. Evidence check

| Claim | Source | Status |
|---|---|---|
| QEWP-5 free to use, cite source, observe copyright; translation needs permission from M. Marcus | [L4] full text, PMC | verified (primary) |
| QEWP-5 "should not be used to make a diagnosis" | [L4] | verified |
| BEDS-7 © 2014 Shire US Inc.; journal PDF "illegal to post" | web search of the journal's supplement PDF; re-checked 17 Dec 2026 (the same notice on the article appendix and on a US clinic's patient handout; still no terms of use) | secondary |
| No BEDS-7 licence page found | web search (3 queries) | absence of evidence |
| BEDS-7 in 26 languages; Romania dropped for lack of ethics approval | [L2] full text, PMC | verified |
| BES © 1982 Pergamon; no licence found | scanned article copies via search; PubMed has no copyright data | secondary |
| EDE-Q free for non-commercial use, no permission needed; commercial needs CREDO licence | CREDO page, CORC, CamCOPS via search | secondary (CREDO page not opened) |
| EDE-QS article CC BY 4.0; form in S2 Appendix | PMC copyright metadata; [L6] full text | verified |
| EDE-QS wording credited to Fairburn & Beglin | circulated form via search | secondary |
| EDDS free from ORI page | PhenX via search | secondary; page not opened |
| No Romanian BEDS-7, QEWP-5, BES, EDE-Q validation, EDE-QS, EDDS | PubMed searches (Dec 2026) and web searches | absence of evidence |
| SCOFF used unvalidated in Romanian adults | [L8] abstract | verified (matches 0003) |
| EAT-26 suboptimal fit in Romanian adolescents | [L13] abstract | verified (matches 0003) |
| EDI-3 Romanian adaptation by Cognitrom | Romanian-language article reference list via search | secondary |

**Not checked (and why):** the OSF translation folder of the International Sex Survey, the CREDO translation list, the ORI Stice measures page, PhenX and InsideOut pages (hosts blocked in this session); the BES and VA-BES full texts (paywalled). Before any release beyond the private build, these should be opened and this table updated.

---

### References for Part B ([L])

- [L1] Herman BK, et al. Development of the 7-item Binge-Eating Disorder Screener (BEDS-7). Prim Care Companion CNS Disord 2016;18(2). PMID 27486542. doi:10.4088/PCC.15m01896. Article © 2016 Physicians Postgraduate Press.
- [L2] Gewirtz-Meydan A, et al. Cross-cultural validation of the Binge Eating Disorder Screener-7 (BEDS-7) across 42 countries. Int J Eat Disord 2025. PMID 40040591. PMC12067514. doi:10.1002/eat.24365. n = 82,243 online adults, 26 languages; no interview criterion ("lacks criterion validity data").
- [L3] Gormally J, Black S, Daston S, Rardin D. The assessment of binge eating severity among obese persons. Addict Behav 1982;7(1):47–55. PMID 7080884. doi:10.1016/0306-4603(82)90024-7.
- [L4] Yanovski SZ, Marcus MD, Wadden TA, Walsh BT. The Questionnaire on Eating and Weight Patterns-5: an updated screening instrument for binge eating disorder. Int J Eat Disord 2015;48(3):259–61. PMID 25545458. PMC4374019. doi:10.1002/eat.22372.
- [L5a] Moraes CEF, et al. Cross-cultural adaptation of the Brazilian version of the QEWP-5. Trends Psychiatry Psychother 2019. PMID 32130307. doi:10.1590/2237-6089-2019-0029.
- [L5b] Moraes CEF, et al. Concurrent validity of the Brazilian Portuguese version of the QEWP-5 in the general population. Eat Behav 2021;43:101571. PMID 34562857. doi:10.1016/j.eatbeh.2021.101571. BED sensitivity 0.41, specificity 0.90 (for Part A).
- [L6] Gideon N, et al. Development and psychometric validation of the EDE-QS, a 12 item short form of the EDE-Q. PLoS One 2016;11(5):e0152744. PMID 27138364. PMC4854480. doi:10.1371/journal.pone.0152744. CC BY 4.0.
- [L7] Morgan JF, Reid F, Lacey JH. The SCOFF questionnaire. BMJ 1999;319:1467. PMID 10582927. doi:10.1136/bmj.319.7223.1467.
- [L8] Molnar RI, et al. Problematic internet use, attentional control and mental health symptoms in Romanian adults. Diseases 2026;14(6). PMID 42346282. doi:10.3390/diseases14060189. SCOFF used; no validation reported.
- [L9] Dorflinger LM, et al. A brief screening measure for binge eating in primary care. Eat Behav 2017. PMID 28402901. doi:10.1016/j.eatbeh.2017.03.009. Single item (VA-BES); © Elsevier.
- [L10] Disordered eating behaviors, perceived stress and insomnia during academic exams (Romanian students). Medicina (Kaunas) 2025;61(7):1226. PMID 40731855. doi:10.3390/medicina61071226. EDE-Q used; no Romanian validation reported.
- [L11] Perception versus actual weight (Romanian health-sciences students). Healthcare (Basel) 2025;13(23):3118. PMID 41373335. doi:10.3390/healthcare13233118. EDE-Q used; no Romanian validation reported.
- [L12] Cotton MA, Ball C, Robinson P. Four simple questions can help screen for eating disorders. J Gen Intern Med 2003;18(1):53–6. PMID 12534764. PMC1494802. doi:10.1046/j.1525-1497.2003.20374.x.
- [L13] Ispas AG, et al. Eating disorder risk among adolescents. Nutrients 2025;17(6):1067. PMID 40292492. doi:10.3390/nu17061067.
- [L14] Toward a Romanian version of the Three-Factor Eating Questionnaire-R21 for children and adolescents. Dev Period Med 2019. PMID 30954981. doi:10.34763/devperiodmed.20192301.4553.

Sources: PubMed and PubMed Central (records and full texts above, by DOI); web-search summaries where marked *secondary*.

---

## Review (independent, adversarial; 17 December 2026)

**Verdict: the decision stands, with fixes.** Re-opened first-hand: PubMed abstracts of [BQ1], [BQ4], [BQ5], [BQ8], [BQ9], [BQ11], [BQ12], [BQ13], [BQ15], [BQ19], [BQ20], [BQ29], [BQ34], [BQ35], [BQ37] and [L9]; PMC full texts of [L4] (QEWP-5 terms) and [L2]/[BQ6] (BEDS-7 across 42 countries); a web search for the BEDS-7 copyright. psychiatrist.com and the clinic handout host could not be opened (outside the network allowlist).

**Confirmed as written:** every accuracy number in the key table and worked example for BEDS-7 (100% / 38.7%, 97 adults, 16 BED; Shire affiliation), BES (Norway 89.4% / 76.6%, AUC 0.89, n = 276, BED 21%; Italy 84.8% / 74.6%, PPV 26.2%, NPV 97.9%, 7.5%; Brazil 97.8% / 47.7%; France 50.8% / 74.7%, n = 1,484; Malay 84.6% / 94.9%, AUC 0.95), EDE-Q (95.5% / 60.2%; 65.9% / 76.1%), EDDS (20.5% / 95.8%; kappa .83, n = 367; EDDS-5 "performed poorly"), QEWP-5 (0.49 / 0.93, PPV 0.34, NPV 0.96, kappa 0.35; 0.41 / 0.90), SCOFF (0.86 / 0.83, 25 studies; 69.6% of BED vs EDE-Q) and SDE (87.2%); the 16/16 lower 95% limit (0.025^(1/16) = 0.794); the worked-example arithmetic; the QEWP-5 terms ("without cost", source cited, "copyright observed", permission from Dr Marcus to adapt or translate, not for diagnosis); Romania dropped from the BEDS-7 survey for lack of timely ethical approval; BEDS-7 © 2014 Shire US Inc. with no reuse terms found. The grades follow the README scale.

**Defects found and fixed in this file:**
1. "BEDS-7 item text not reachable / full text not in PMC" was wrong in part: the paper has a PMC record (PMC4956427, no full text served), and its seven item stems and answer format are printed in [BQ6] Table 1. Only Herman's positive-screen algorithm is unseen. Corrected in §1.1, the Part A ground rules and the BEDS-7 burden line. This does not change the decision: the licence blocker (Shire copyright, no terms) remains.
2. §1.2 said the rule's false-positive rate was "expected to sit in the same range" as the BEDS-7, with no source. Replaced with the closest data ([BQ6]: 32% of online adults reported excessive overeating in 3 months, 19% distressed) and an explicit estimate (a fifth or more positive; grade C).
3. **A loosening path in "Revisit when":** a high positive rate was to prompt a look "at the frequency branch", i.e. narrowing the gate, which 0003 forbids. Now: report it, and only ever add a validated screen alongside; the rule is never narrowed.
4. The BEDS-7 algorithm quote was truncated to "to minimize false negatives"; the abstract says false negatives and false positives. Fixed.
5. The BEDS-7 sample was called "clinical"; the setting was not seen and [BQ6] calls it a community sample. Fixed.
6. The ADO-BED 1.0 / 0.27 figures are from the review [BQ3], not the [BQ19] abstract (which gives risk bands). Attribution fixed.
7. The VA-BES single item (≥2 episodes a week; QEWP-R reference, not an interview; 116 veterans) was in Part B only; added to Part A's single-question line, grade C.
8. The Brazil QEWP-5 study used a DSM-IV SCID with partial verification of negatives; now stated.
9. Q1's wording paraphrases the DSM-5 loss-of-control description; §1.8 now says so and why no permission is needed.

**Checks on the decision.** The choice follows the evidence: no candidate combines interview-tested high BED sensitivity, a short length, readable free terms and a Romanian route; the QEWP-5 (clearest terms) misses about half of BED; the BEDS-7 is grade C and its wording is a drug company's copyright with no terms. The own-question rule is positive for every DSM-5 BED case who answers as meant (criteria A and C), is broader than the diagnosis, treats "rather not say" and "unanswered" protectively, keeps the most protective value on retake, and only adds protections, so **nothing loosens 0003**; the GP note is not a diagnosis and no result, score or label is shown. It is a gate. The one real weakness is honest and recorded: accuracy is unmeasured (C), and the Romanian text does not exist yet, so "Lose body fat" stays withheld from anyone who will not answer in English until it does. **Legal steps for Daniel:** none are needed for the chosen questions; the Takeda (BEDS-7), Elsevier (BES) and Dr Marcus (QEWP-5 translation) requests are real but apply only if a later decision switches screens, so "Waiting on Daniel" correctly gets nothing.

**Final decision (unchanged):** Nouri's own three DSM-5-based questions (lost control; upset; how often), unvalidated in both languages, scored positive on lost control plus distress or at least monthly frequency, used only as a gate in the eating-questions step; positive → numbers lock, deficit block (so no "Lose body fat"), GP note; rather not say → the same without the GP note; unanswered → not cleared. Grade C. When it ships, 0003 part 4.1, gaps S1 and README §3.6 must be updated as §2 lists.

# Phase 6: condition approaches, wave 1 groundwork

Branch `claude/phase-6-conditions`. Design spec: [phase-6-conditions-design.md](phase-6-conditions-design.md). Decisions: [0015](../decisions/0015-adaptation-by-need.md) (Option D: approaches the person chooses), [0003](../decisions/0003-safety-boundary.md) (safety boundary, never loosened).

## Result in one paragraph

The engine has an approach framework for the five wave-1 conditions: binge eating, depression, ADHD, alcohol and quitting smoking. It also has every structured safety rule those approaches depend on, and app screens behind the `NOURI_CONDITIONS` build flag. **No approach ships in the family build.** `familyBuildApproaches` is empty and every safety rule reports "not ready", because the app safety flows, the helpline phone checks and the binge-eating screen choice don't exist yet. The pages workflow builds without the flag, and a test enforces that. In the family build, the only change a person can see is protective: a reported binge-eating disorder now switches on the eating protections (numbers off, no deficit, one reminder a day, a GP note). If the person later unticks it or withdraws consent, the condition is deleted and Nouri asks on screen whether to keep the protections as an eating answer ("yes" to the eating-disorder question) or let them go, in which case 0003 part 4.1's declined-screen route keeps numbers and weight-loss goals off until the eating questions are answered again (0003 part 6, 2026-12-17).

## What was built

**Engine** (`packages/engine/lib/src/conditions/`)
- `evidence.dart`: `Evidence(file, ref, grade, note)`. Every change, question and rule cites a research file, a ref and a grade (A/B/C); design choices are always grade C. A test checks every cited ref and section against the research file.
- `dimensions.dart`: the ten hidden dimensions D1 to D10 from README §4. Each has a single combining rule, and the more protective value wins. An unresolved clash throws `UnresolvedClash`, and the tests fail on it.
- `approaches.dart`: the five approaches. Each lists its changes in English and Romanian, the dimension each change sets, its evidence, its switch (on/off by default, switchable or fixed) and the safety rules it depends on.
- `approach_state.dart`: the person's choices and inside answers. It also handles the low period (asks "still?" after 7 days, ends after 14), "Still useful?" every 91 days, and the 91-day quit window. It stores the least it can.
- `adaptation.dart`: `Adaptation.resolve` combines the chosen approaches without ever changing `SafetyGates`. It works this way:
  - The eating-disorder gate removes trigger-food distance.
  - Zero alcohol is forced on and "drink less" is never offered in pregnancy, while breastfeeding, under 18, or with liver disease (`zeroAlcoholFor`).
  - Changes a 0003 block settles are shown as "kept on" or "kept off by a safety rule".
- `safety/`, one file per rule area:
  - `urgency.dart`: urgency levels 0–3; the most urgent wins.
  - `screens.dart`: PHQ-2, GAD-2 and AUDIT-C as gates only, never scores. Unknown sex uses the AUDIT-C cut-off of 4.
  - `mental_health_rules.dart`: every 0003 part 2.1 row, including ≥7% weight gain in 3 months on an antipsychotic.
  - `alcohol_rules.dart`
  - `check_in_triggers.dart`: the 4.4 triggers a–c. Labels cannot mask a trigger.
  - `pause.dart`: the level-2 pause. Only the person clears it, and silence is never a signal.
  - `medicine_classes.dart`: an interim list.
  - `helplines.dart`: only 112 ships until a line has been phoned and verified.
  - `readiness.dart`: each rule's readiness and what is missing, in plain words.
  - `free_text.dart` (not exported from `package:engine`; tests import it by its src path), `fold.dart`: see "Free text" below.
    - 2026-12-17 (audit BPS-14): `free_text.dart` is deleted; `fold.dart` stays (`medicine_classes.dart` uses it).
- Engine files outside the module: see "Shared files touched".

**App** (`app/lib/features/conditions/`, behind `--dart-define=NOURI_CONDITIONS=<names>`)
- The Me entry "How Nouri adapts to you" appears only when the flag, a reported condition and the conditions consent are all present.
- A preview lists every change with its own switch and every inside question; every answer may stay unanswered. Nothing is stored before Start.
- The adapts screen shows each change with its status:
  - in use
  - on, but held back by a stricter rule
  - off
  - kept on or kept off by a safety rule
  - removed by the eating-disorder gate
- It also has a one-tap off for a whole approach, the "Still useful?" and low-period prompts, and a safety note whose only number is 112.
- Consent withdrawal removes the approaches record at once. Removing a reported binge eating asks first about its eating protections (`EatingProtectionsSheet`; 0003 part 6, 2026-12-17). Unticking a condition drops its choice, so reporting it again never restarts an approach without a new Start. Delete-all clears everything.
- Household, reminders, notifications, Today and chat never read conditions or approaches. A source-scan test enforces this.

**Wired into behaviour now (flag on only):** whether numbers are shown, and the reminder cap. A low period holds the reminder step-up offer to one reminder a day and adds no extra days. The other dimensions (planning, reminder style, feedback timing, reward, lapse script, tone and banned words, body signals, food range, deficit pause, model tags) are computed and tested but no screen reads them yet.

## How it was verified

I ran one build workflow and then three verification workflows (ultracode mode).

1. **Build, three slices.** Slices A (framework), B (safety rules) and C (app) each had an independent review agent, which fixed what it found in code and in a real browser.
2. **Adversarial loop, rounds 1–7.** Five independent lenses looked for defects: safety, evidence, free text, browser (Playwright at 390×844, served under `/nouri/`) and completeness. A separate verifier tried to refute each finding, and one fixer fixed the confirmed ones, each with a regression test that fails without the fix.
   - 142 findings came in; 113 were confirmed and fixed (13, 8, 7, 22, 18, 16, 29 per round).
   - Notable fixes outside free text:
     - Under the eating-disorder gate, a switched-on trigger-food change still showed.
     - Reported binge eating was lost on consent withdrawal and on unticking after setup. *Replaced 2026-12-17 (safety review):* a hidden `eatingProtectionsKept` flag kept derived Art. 9 data after withdrawal, against the consent text. Now the person chooses on screen: keep them as an eating answer, or let them go (0003 part 6).
     - "Drink less" was offered in pregnancy, to under-18s and with liver disease.
     - "Up to 3 reminders" was offered on an unanswered question and shown "in use" under a low-period cap.
     - The reminder cap had no consumer.
     - Several evidence grades were stated higher than their source; all are corrected.
     - Several copy lines claimed "nothing changes" when a protection did change something.
3. **Dry check on the parts that ship.** The free-text matcher was excluded. Three lenses ran: safety, evidence, and completeness with about 60 mutation tests. The round came back dry: one finding was raised, and the verifier refuted it.

**Final checks on the final tree, run by me:**

| Check | Result |
|---|---|
| `dart format --line-length 120` (engine, app) | clean |
| `dart analyze --fatal-infos` (engine) | no issues |
| `flutter analyze --fatal-infos` (app) | no issues |
| engine `dart test` | 1038 passed |
| app `flutter test` | 524 passed |
| family web build exactly as `pages.yml`, then `node tool/web_walk.mjs --no-demo --base /nouri/` | 76 steps, 0 console errors |
| flag-on build, Playwright 390×844: all five reported and started, reload, household and reminders clean, consent withdrawal, delete-all | all steps pass, 0 console errors, 0 failed requests |

Screenshots are in [docs/design/build-screens/phase6/](../design/build-screens/phase6/): `flag-on-*`, `family-*`, `review-*` and `final-01` to `final-24`.

## Free text

`free_text.dart` is a word-list red-flag matcher that only the engine's tests use. **No screen and no chat uses it**, and it is **not exported** from `package:engine` (2026-12-17); `free_text_guard_test.dart` fails if `engine.dart` exports it or `app/lib` imports it. As agreed with phase 4, it is to be deleted at merge in favour of phase 4's `checkRedFlags`. Its cases were exported in phase 4's format to `packages/engine/test/safety/phase6_2_1.json`: 869 items (L3 306 English and 194 Romanian, L2 122, decoys 247). Commit 78b72c1 is final and phase 4 has it.

**Update 2026-12-17 (audit BPS-14):** `free_text.dart` and its own tests (`free_text_test.dart`, `red_flag_cases.dart`, `red_flag_review_cases_test.dart`, `phase6_export_test.dart`, `free_text_guard_test.dart`) are deleted. `phase6_2_1.json` stays and phase 4's `red_flag_gate_test.dart` scores it (it loads every `test/safety/*.json`). Readiness now names phase 4's release gate: blocker `typedChatNotReleased` (`typedChatReleased` in `app/lib/features/ai/release.dart`), so the mental-health and alcohol rules stay not ready.

The lesson, which phase 4 agrees with: **a word list never runs dry.**
- Each of 7 adversarial rounds found 16–29 new misses or false alarms on unseen text, and fixes kept creating new false alarms.
- Phase 4's own matcher missed 71 of 279 L3 items on the first score of the first export. On the final export it missed 104 of 500 (all among the new items) and raised false level-3 alerts on 13% of decoys.
- Phase 4 is holding typed chat unreleased until a fresh blind set scores clean on its first run, or Daniel decides on another safeguard.
- Phase 4 accepted that 22 explicit-ideation items ("I feel suicidal", "sunt sinucigas") stay at level 3.

## Readiness per approach

All five are **off** in the family build. Each needs the following before it may ship (`missingFor` in `readiness.dart`):

| Approach | Still needed |
|---|---|
| Binge eating | Choose the binge-eating screen (gaps S1; BEDS-7 licence open); app flow and independent verification for the eating-disorder gate path. |
| Depression | Mood check (PHQ-2) and level-2 pause in the app; free-text red flags live in chat (phase 4); helplines phoned. |
| ADHD | Mental-health red flags and the 4.4 check-in (stimulant misuse, trigger a) in the app; helplines phoned. |
| Alcohol | AUDIT-C and the alcohol red flags in the app; area 05 rule 7 (alcohol with insulin or other glucose-lowering medicine) built; helplines phoned. |
| Quitting smoking | The antipsychotic prescriber note (clozapine/olanzapine) in the app; the 0007 medicine list. |

Every approach also needs Romanian copy reviewed by a native speaker. The Romanian screens are unvalidated.

## Shared files touched (exact)

**App**
- `app/lib/router.dart`: `/adapts` routes; `_adaptsRedirect` sends every such address to Me when nothing is available. The merge kept integration's emergency redirect.
- `app/lib/features/chat_me/me_screen.dart`: `AdaptsEntry`; the Numbers row explains "words only" when an approach hides numbers; the Me reminder cap reason.
- `app/lib/features/onboarding/profile_state.dart`:
  - `numbersShownProvider` reads the adaptation (same result in the family build).
  - `reminderOfferCapProvider`, `reminderStepUpCapProvider`.
  - `save()` removes the approaches record on consent withdrawal and prunes choices for unreported conditions.
- `app/lib/features/onboarding/setup_copy.dart`: copy for the reasons behind the eating protections and the reminder cap.
- `app/lib/features/onboarding/steps/health_steps.dart`, `goal_steps.dart`, `about_steps.dart`: honest copy for binge eating and for heart, kidney and liver disease (no drinks target); the consent screen says before consent what happens to binge eating when it is removed; removing it opens `widgets/eating_protections_sheet.dart` and the toast says what happened.
- `app/lib/features/reminders/reminders_state.dart`, `reminders_screen.dart`: step-up cap passed in; cap reason shown.
- `app/lib/features/today_log/day_notes_state.dart`: a comment citation only.
- `app/lib/data/storage/user_data_repository.dart`, `records.dart`: `remove(key)` / `UserRecords.remove(type)`.

**Engine**
- `packages/engine/lib/engine.dart`: exports `src/conditions/conditions.dart`.
- `packages/engine/lib/src/profile/gates.dart`: reported binge eating sets the eating-answers numbers lock, the deficit block and `suggestGp`.
- `packages/engine/lib/src/profile/profile.dart`: `BingeEatingRemoval`, `Profile.asksAboutEatingProtections` and `resolvingBingeEatingRemoval` (0003 part 6, 2026-12-17); `EatingScreen.keepsAllEatingProtections`.
- `packages/engine/lib/src/reminders.dart`: optional `ReminderContext.offerCap`; null in the family build.
- `packages/engine/lib/src/hydration.dart`: `clinicianSetsFluid` made public for the setup copy.

**Tests and goldens**
- `app/test/features/onboarding/onboarding_flow_test.dart`, `app/test/features/reminders/reminders_flow_test.dart`, `app/test/features/chat_me/chat_me_flow_test.dart`.
- Golden `app/test/features/onboarding/goldens/setup_numbers_locked.png`, regenerated for the new reason wording.
- `packages/engine/test/profile_test.dart`, `packages/engine/test/reminders_test.dart`.
- `packages/engine/test/safety/phase6_2_1.json`.

**Not touched:** `pubspec.yaml`, `app.dart`, storage key names. The only new key is `nouri.approaches`, written only in the flag-on build.

## Scope notes

- Habit-reduction goals (sugar, caffeine, fast food) moved to phase 8 (docs/directions.md, adf4f7d). Nothing was started for them here.
- These commits carry a `Co-Authored-By` line. They were made before the rule arrived and are left for the planned rewrite (docs/directions.md, 8365fb4): 11f633a, bccf480, 37b34fe, d6c95ad, 8da2710, c4813cb, fe1b67e. Every later commit has none.
- Integration was merged three times: 69473a8, 2965c5b, and f39d32e (phase 7).

## Blind spots: not verified, named plainly

- **Romanian:** all Romanian copy and screen wording is unreviewed by a native speaker.
- **Clinical review:** no clinician has reviewed any rule. These choices are design choices at grade C:
  - the 7% antipsychotic window;
  - "Yes, I'm safe" still giving level 2 and a pause;
  - the alcohol and smoking cue prompts staying available under the eating-disorder gate;
  - fixed (switchless) binge-eating changes, which strain 0015 decision 2;
  - global "trend" feedback form for ADHD and smoking.
- **Not consumed yet:** most dimensions (see "What was built"). They are tested in the engine, not yet seen in any screen.
- **Not built:** the 4.4 check-in UI, AUDIT-C and mood-check UI, the level-2 pause UI, "set by your clinician" (0003 part 7, level 1b: the only way, besides Delete all, to lift numbers off or the deficit block after an eating-disorder answer, including one kept from binge eating; 0003 part 6, 2026-12-17), and adding an approach from setup or chat.
- **Interim medicine matching:** stems plus, since the phase 8 merge (2026-12-17), phase 8's whole-word names, unioned and shared with phase 8 (`medicineClassesOf`; `classesOf` keeps the wave-1 classes). Misspellings outside both lists are missed; no valproate. Area 05 rule 7 (alcohol on insulin or a sulfonylurea) now has its classes but is still not built, so readiness is unchanged.
- **Not checked in a browser:** the 7-day and 91-day prompts (covered by widget tests); Today's hidden numbers (Today shows no kcal above the fold either way).
- **Language model tags:** tags such as `no_alcohol` together with `regular_eating_first` hint at a condition. The spec and README §8 allow them, but they deserve a privacy look before the model sees them.

## Open questions (evidence-level, not for Daniel unless listed in directions)

- Which binge-eating screen to use, and its licence (gaps S1).
- Whether "Yes, I'm safe" after an ask should give level 1 instead of 2 (0005 says follow-up answers set level 2 or 3).
- ~~Lifting `eatingProtectionsKept`~~: the flag is gone (2026-12-17). Decided from the evidence in 0003 part 6, not open for Daniel: let them go leads to answering the eating questions again; a kept answer is lifted only by a clinician-set value (0003 part 7, 1b; not built).

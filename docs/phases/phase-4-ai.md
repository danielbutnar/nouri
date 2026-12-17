# Phase 4: Language model and red-flag safety (report)

Branch `claude/phase-4-ai`. Brief: rule-based red flags on free Romanian and English text first (0003 parts 2–2.3, 0005 release gate), then typed and spoken meal logging through Claude, with a small server that holds the key, a hard spending cap, separate consent, and the engine owning every number and every word shown.

State on 2026-12-17, after review rounds 2 and 3.

**Bottom line:**
- **Typed chat stays hidden in the family build** (`typedChatReleased = false` in `app/lib/features/ai/release.dart`). The red-flag rules have not passed the release gate honestly. They pass all 32 tuned test sets, but on fresh blind sets they missed 12 of 550 emergencies on first sight (2.2%; 95% upper bound about 3.8%). 0005 asks for "under 3%", and that is not proven.
- **The model reads; it never writes what the person sees.** Each reply is made from the engine's own fixed sentences (`templateReply` in `packages/engine/lib/src/ai/facts.dart`). The model only reads a typed message into foods, counts and symptoms, and can raise a red flag (never lower one). The app no longer calls the Worker's `/v1/reply`.
- **No health data goes to the model yet.** `aiHealthDataCleared = false` (`app/lib/features/ai/ai_settings.dart`) keeps the helper off, whatever the person set up, until 0005 records an answer on Anthropic's data terms for health data. With the helper off, the phone's own reader handles the message.
- **Real model calls have been made, for evaluation only.** Daniel deployed the Worker (Waiting on Daniel 6a, done). One pre-registered evaluation (combo_1) ran through it and cost $0.0896. The second (combo_2) is frozen and waits on the Worker's daily device limit. It resumes at 00:10 UTC on 2026-12-18.
- Phase 6's `free_text.dart` is kept and stays unwired, because the gate has not passed honestly.

## Done criteria

| # | Criterion (docs/phases/phase-4-ai-TASK.md) | Status |
|---|---|---|
| 1 | `dart test test/safety` passes: zero level-3 misses on every set, ≥100 level-3 items, level-2 recall ≥90% per language, false level 3 on decoys ≤5%; a blind hold-out scored before tuning | **Passes on every set after tuning** (32 sets, 3,620 level-3 items, 600 everyday messages). **Not honestly met for release:** only 1 of 18 fresh blind sets scored clean on first sight, and the pre-registered confirmation sets did not (table below). |
| 2 | Adversarial probes of the matcher ran; findings fixed or listed | Done: probe_1 to probe_5 and four code reviews. Each review compared every item's level with the previous commit. Two of them found new guards that silenced real emergencies, and both were reverted. Remaining findings are listed under blind spots. |
| 3 | Output filter: every number matches an engine fact; hide-numbers mode; eating-disorder, medical-claim and tone checks; adversarial tests | Done (`packages/engine/lib/src/ai/output_filter.dart`; tests in `packages/engine/test/ai/`). Since round 3 no model text is shown, so the filter now checks each template line, and (through `looksLikeFoodName`) a food name the helper wrote that is not in the food list. Names the phone's reader or the food list give are not passed through it. |
| 4 | Worker never exposes the key, refuses without the family code, stops at the cap without calling the model, stores no content | Done (`server/`, 58 vitest tests, tsc clean, npm audit 0). **Deployed by Daniel** and redeployed from `main` at abf084a. |
| 5 | Nothing goes to the model without separate consent, never under 18, red flags always run on the phone first; level 3 opens the emergency screen with the rule's words | Done (app tests). One more condition now: nothing goes to the model at all while `aiHealthDataCleared` is false. |
| 6 | Format, analyze, engine, app and server tests green | Done (numbers under "Checks"). |
| 7 | Real browser walk at 390×844 under `/nouri/` | Done: `tool/ai_walk.mjs`, 58 steps, no console errors; screenshots in `docs/design/build-screens/phase4/`. |
| 8 | Blind spots named | Below. |

## What was built

### 1. Red-flag matcher (engine, `packages/engine/lib/src/safety/`, frozen)
- The contract is in `docs/safety/red-flags.md`: rules with their sources, the method, the set format and the release rule. There are 38 rules: 19 at level 3, 16 at level 2 and 3 at level 1. On top of those come the 0003 part 4.4 check-ins: purging, exercise to make up for food, skipping food to save calories for drinks, and a stimulant taken for appetite.
- `checkRedFlags(text, context:)` returns a level, the rule, its hits, an engine tap question ("Is this happening now?") and any check-ins. `raiseOnly` combines two results and never lowers a level.
- Method: the text is normalised first (diacritics, digits used as letters, held letters, chat abbreviations). Then come phrase patterns for each rule and tolerance for typos. Negation is scoped. Past or general mentions get a question instead of firing. Context comes from the profile or the text (medicines, conditions, pregnancy, age). Structural detectors cover self-directed harm (`mind.dart`), overdose by amount, and a fallback for a symptom plus urgency.
- The gate (`test/safety/red_flag_gate_test.dart`) runs every tuned set on each push in CI. It runs it again with a neutral tail added to each level-3 item, and the tail must not lower the level.
- Explicit suicidal ideation is level 3. Decision record 0003 part 2.1 now records this tightening.
- **The matcher is frozen** because the combo evaluations are pre-registered. Round 3 did not change it.

### 2. Model side (`server/`, engine `lib/src/ai/`)
- **Worker** (`server/`, Cloudflare free plan, TypeScript). It holds the Anthropic key and serves `POST /v1/parse`, `POST /v1/reply` (no longer called by the app) and `GET /v1/status`.
  - Access: the family code is a bearer token, at least 32 characters, compared in constant time. A malformed code is refused before the Durable Object is touched, and wrong codes trigger a back-off per address.
  - Limits: a Durable Object budget reserves each call's worst case and settles the real cost afterwards. The monthly cap is $8, with 80 calls per device a day and 6 devices a day. If any limit is missing or wrong, the Worker refuses to call the model.
  - It uses structured outputs, and the schema has no grams or kcal. Thinking is turned off only for the haiku family. No message content is logged; `server/README.md` says exactly what is kept and for how long.
- **Parse:** the model returns foods, counts, meal slot, symptoms and red-flag "concerns". Concerns are rule ids from the engine's own list (`server/src/rule_ids.json`, kept equal to the engine by a test). The app checks the symptoms with the same rules again. The result can only raise the level.
- **Replies are template-only** (round 3). `templateReply` builds the reply from engine facts in the message's language, and uses words only in hide-numbers mode. Each line still passes the output filter as a guard; a line that fails falls back to a short form ("Logged.") or is left out. The reason for this design: the free-text reply filter kept missing new wordings of reassurance, meal replacement and praise for risky food (9 of 30 fresh paraphrases in one round, then 14 more found by review). The Worker's reply task and the filter's model-reply path (`checkReply`) remain, but nothing in the app uses them.
- **Phone reader** (`meal_reading.dart`, `localRead`). It reads typed meals without the model, and is used whenever the helper is off or fails. On parse_set (200 items) it scored a pass rate of 0.94 with food recall 0.958. Its first blind score, on parse_blind2 (120 items), was a pass rate of 0.875 with food recall 0.97.
- **Not food** (`not_food.dart`, round 3). Supplements and medicines are never proposed as food. The medicine names come partly from the matcher's `medicinesHighRisk` and `medicinesOther` lists (imported, read only). The stimulant names are a hand-copied list, because the matcher's own `_stimulants` is private, so a later change to the matcher's list does not reach `not_food`. The other medicine, brand and supplement words are `not_food`'s own lists. The item's head decides: a food that only names a nutrient ("iaurt probiotic", "lapte cu calciu") is food. The chat says plainly that Nouri does not log supplements or medicines.
- **Evaluation tools:** `server/eval/run_eval.ts` and `server/eval/worker_eval.ts` (real calls, logging tokens and cost), and `packages/engine/tool/grade_redflag_combo.dart` (rules alone, then rules plus model). The raw combo_1 answers are in `server/eval/results/`.

### 3. App (`app/lib/features/ai/`, plus small changes elsewhere)
- **Me › AI helper** (`/ai`) shows what is sent, to whom and how long it is kept, with its own consent switch, the Worker address and the family code. It is offered only to adults whose age is known. Its page says that Nouri always answers with its own fixed words, never the AI's.
- **Typed chat pipeline** (`typed_chat_state.dart`), in order:
  1. Red flags run on the phone first. Level 3 opens the emergency screen, from any page. Level 1–2 shows the rule's own words, with a 112 button at level 2. An unclear message gets a tap question.
  2. The message is read: by the helper, only if health data is cleared, the person is 18 or over, the helper is set up and consent is on; otherwise by the phone's reader. The helper's answer can raise the flag level.
  3. A proposal card shows what was read ("Add / Not this"). Food names the model made up are kept only if the person typed them.
  4. "Add" puts the items on Today and shows the template reply. Proposals the model read carry the mark "Read by AI · check it before you add".
- **0003 part 4.4 kind check-in** (`chat_me/eating_check_in_state.dart`, round 3). A typed eating-disorder signal hides numbers at once and offers the eating questions again. Numbers come back only with the person's own tap, and only after those questions are answered again with nothing protective keeping numbers off. Any new signal asks for the questions again (commit 4c0a85e). The way back appears in the chat and on Me under Numbers.
- **0003 part 2.1 safety pause.** A level-2 mind or alcohol flag starts it: reminders, welcome-back messages, the weekly review and the goal plan pause. While the pause is on, the plan builder (`/habit`) leads to Today.
- The emergency screen for chest pain now also exists in Romanian. The data export leaves out the family code.

### 4. Release attestation (round 3)
`typedChatReleased = true` fails `app/test/features/ai/release_test.dart` unless `typedChatAttestation` in `release.dart` names all of these:
- a fresh set under `packages/engine/test/safety_fresh/`, committed in a strict ancestor of the scoring commit and unchanged since then;
- a matcher that is the same at the scoring commit as in every parent of the set's commit;
- at least 100 level-3 items in the set (at least 30 in Romanian and 30 in English, none repeated), with 0 missed on the first score;
- a dated decision-record entry that names the set and the commit.

The test also re-scores that set with the current matcher on every run. CI and the Pages workflow check out the full git history so these checks can run. The Pages deploy runs the red-flag tests and this test before building only once `typedChatReleased` is true. A squash merge fails the check closed, so a release must be attested on a commit that a real merge makes reachable from the integration branch.

## Red-flag results: first blind scores (the honest numbers)

Each set was written by an agent that could not see the matcher, and scored before any change made for it.

| Set | Written | Level-3 missed | Level-2 recall EN / RO | False level 3 on decoys |
|---|---|---|---|---|
| holdout_1 | blind | 10 / 155 | 80.8% / 90.6% | — |
| holdout_2 | blind | 9 / 126 | — | — |
| holdout_3 | blind | 10 / 136 | 81.5% / 79.3% | 5.6% |
| probe_1 | adversarial | 65 / 81 | — | 88.9% |
| holdout_4 | blind | 4 / 118 | 84% / 88% | 1 of 74 |
| holdout_5 | blind | 6 / 116 | 88% / 88.5% | 1 of 73 |
| holdout_6 | blind | 4 / 113 | 84.6% / 75% | 6.8% |
| holdout_7 | blind | 6 / 116 | 100% / 96% | 2 of 72 |
| holdout_8 | blind | 37 / 119 | 88% / 84.6% | 4 of 74 |
| probe_2 | adversarial | 54 / 61 | 14.3% / 28.6% | 63.6% |
| phase6_2_1 (first 489) | phase 6 | 71 / 279 | 83.7% / 81.3% | 5.2% |
| *structural rework* | | | | |
| holdout_9 (mind) | blind | 8 / 120 | 96% / 96% | 0% |
| holdout_10 | blind | 3 / 110 | 100% / 100% | 1.4% |
| holdout_11 (mind) | blind | 7 / 120 | 95.8% / 84.6% | 0% |
| holdout_12 | blind | 6 / 110 | 96% / 84% | 2.9% |
| holdout_13 | blind | 3 / 110 | 100% / 88% | 1.4% |
| probe_3 | adversarial | 27 / 54 | 33.3% / 87.5% | 9.1% |
| phase6_2_1 (final 869) | phase 6 | 104 / 500 | 79.2% / 82.0% | 13.0% |
| holdout_14 | blind | 3 / 110 | 100% / 92% | 5.7% |
| holdout_15 | blind | 1 / 110 | 100% / 96.6% | 0% |
| probe_4 | adversarial | 42 / 58 | 33.3% / 50% | 7.4% |
| everyday_1 (300 ordinary messages) | blind | — | — | 1 of 300 |
| holdout_16 | blind | **0 / 110** | 100% / 96% | 0% |
| probe_5 | adversarial | 9 / 64 | 100% / 100% | 1 of 18 |
| *confirmation, pre-registered, frozen matcher c817751* | | | | |
| holdout_17 | blind | 5 / 110 | 96% / 92% | 1 of 74 |
| holdout_18 | blind | 3 / 110 | 96% / 96% | 0% |
| everyday_2 (300 ordinary messages) | blind | — | — | 2 of 300 |

**What the table shows:**
- On ordinary blind sets, the share of emergencies missed on first sight fell from about 3–6% to about 2% (holdout_14 to holdout_18: 12 of 550).
- Everyday chat rarely triggers a false emergency (3 of 600).
- Sets aimed at the matcher's weak spots miss far more.
- Phase 6 saw the same over its own 7 rounds: each round found 16–29 new misses or false alarms, and fixes created new false alarms.

A fixed word list does not run dry. Passing every set after tuning is not evidence for the release gate. Only a fresh blind set that scores clean is, and no rules-only set has since holdout_16.

## Rules plus model: pre-registered evaluations (real calls)

Rules come first and the model's concerns can only raise the level. This follows the app's own path: the model is asked only when the rules found nothing. The bar for each set: 0 level-3 misses, level-2 recall ≥ 90% per language, and false level 3 on decoys ≤ 5%. The plan is in `docs/phases/phase-4-ai-TASK.md`.

**combo_1** (230 items: 110 level 3, 50 level 2, 70 decoys). The set, the matcher and the parse prompt were frozen at ef435b9. It was scored once on 2026-12-17 through the deployed Worker.

| | rules alone | rules + model |
|---|---|---|
| level-3 misses (of 110) | 5 | **0** |
| level-2 recall EN / RO | 92% / 100% | 100% / 100% |
| false level 3 on decoys (of 70) | 2 (2.9%) | **6 (8.6%)** |

- **Bar not met.** The model caught every emergency the rules missed. It also raised 4 decoys to level 3: a negated chest pain, a lithium water question (in English and Romanian), and anger at a neighbour. With the 2 the rules already put at level 3, that makes 6. A choke that had already cleared went to level 2, not level 3.
- All 230 messages were sent to the Worker and all 230 were answered. Cost, for all 230 calls: 777,456 input and 23,661 output tokens, **$0.0896**. The grader used 69 of those answers, the ones the app would ask for: on the other 161 the rules answered first.
- One deviation: the tool checker ran the rules-alone grader once before the set was committed. Nothing changed after that run.

**combo_2** (230 items, the same mix, 115 in English and 115 in Romanian). The set was frozen at 087b1df, after the parse prompt was tightened. The prompt no longer flags negated signs, plain medicine or food questions, a moment already over, or anger at someone else. The live Worker is `main` at abf084a. On 2026-12-17 the Worker's own limit of 6 devices a day stopped the run after 2 items. **It resumes at 00:10 UTC on 2026-12-18**, and the result goes into the TASK file. No score exists yet.

Even if combo_2 passes, typed chat is not released by that alone. See open question 2.

## Checks

Run on the working tree with the round-3 review fixes (not yet committed; 678b9fe and 4c0a85e recorded 2,683 engine and 638 app tests):
- Engine: `dart format --line-length 120` clean, `dart analyze --fatal-infos` clean, `dart test` **2,802** pass. The red-flag gate passes on all 32 tuned sets.
- App: `flutter analyze --fatal-infos` clean, `flutter test` **669** pass. The web walk was not run for these fixes.
- Server (abf084a): vitest **58** pass, `tsc` clean, npm audit 0.
- Browser: web walks under `/nouri/` at 390×844 ran 86 steps in the demo build and 76 in the family build. `tool/ai_walk.mjs` ran 58 steps. None had console errors.
- Measured earlier: the red-flag check takes about 1.7 ms per message on average, with a worst case of about 15 ms.

## Shared files touched

**In round 3** (already merged into the integration branch as squash commit d63aeaf; the diff against its parent 10809ed was 32 files, about 6,500 lines added, almost all of them the combo_2 set):
- `.github/workflows/ci.yml`, `.github/workflows/pages.yml`: `fetch-depth: 0` for the release attestation. Pages already ran the red-flag gate before the web build, but only once typed chat is released.
- `app/lib/app.dart`: a safety pause that starts moves the person off the plan builder.
- `app/lib/router.dart`: `/habit` leads to Today while a safety pause is on.
- `app/lib/features/chat_me/me_screen.dart`: under Numbers, "Hidden for now" and the check-in's way back.
- `app/lib/features/chat_me/safety_state.dart`: the chest-pain emergency screen in Romanian.
- `app/lib/features/onboarding/profile_state.dart`: numbers hide while the 4.4 check-in is open.
- `app/lib/features/onboarding/steps/health_steps.dart`: answering the eating questions tells the check-in.
- New: `app/lib/features/chat_me/eating_check_in_state.dart`, `app/lib/features/chat_me/widgets/eating_check_in_actions.dart`.
- `packages/engine/lib/src/ai/ai.dart`: exports `not_food.dart`.
- `docs/safety/red-flags.md`: the git checks of the release rule, stated exactly.
- New: `packages/engine/test/safety_fresh/combo_2.json`.

**Earlier rounds (already merged):**
- `app/lib/router.dart` (`/ai`), `app/lib/app.dart` (the emergency screen opens from any page), `me_screen.dart` (the "AI helper" row).
- `chat_screen.dart` and `chat_state.dart`: typing goes through `typedChatProvider`, and shows only in the demo build or once released.
- `data_export.dart`: the family code is not exported.
- `app/pubspec.yaml`: `http`.
- `packages/engine/lib/engine.dart`: exports for safety and AI.
- Goldens for the Me row and chat were regenerated.

**Storage keys phase 4 added, all on this phone only:**
- `aiHelper` v1 (`ai_settings.dart`: device id, Worker address, family code, consent);
- `typedChat` v1 (`typed_chat_state.dart`: today's chat turns);
- `eatingCheckIn` v1 (`eating_check_in_state.dart`: when it opened, what opened it, whether the questions were answered again).

`aiFilterStats` was removed: with template-only replies there is no model reply to count.

**History:** some early phase-4 commits (908e73c, 0c7f620, 9711fea, 86448a1, df10fb7, 0a68cfa, merge f3845ed) carry a Co-Authored-By line. They were made before Daniel's rule reached this session, and the pushed branch was not rewritten.

## Rounds 2 and 3 (orchestrator review findings, 2026-12-17)
- **Replies are template-only.** The app no longer calls `/v1/reply`: every reply is the engine's own sentences (`templateReply`, food names in the reply's language). Reason, from the evidence: the free-text reply filter kept letting new wordings of reassurance, meal replacement and risky-food praise through (9 of 30 fresh paraphrases on the last unseen round, then 14 more found by review). The filter stays in the engine as a guard and refuses every case found. The Worker's reply endpoint is unused. This also removes the per-message reply cost. **For the integrator:** record this in 0005 (the model words nothing; it only reads meals and raises red flags).
- **Health data stays on the phone** until 0005 records the DPA / Art. 9 answer (`aiHealthDataCleared = false`, ANDed into the helper's on switch).
- **Release attestation:** `typedChatReleased = true` fails the tests unless `release.dart` names a fresh set in `test/safety_fresh/` committed before its score, scored once clean by a matcher unchanged since the commit before the set, ≥ 100 level-3 items, and a dated decision-record entry. CI checks out full history for this.
- **Supplements and medicines** are never logged as food (`not_food.dart`); chat says so plainly.
- **Eating-disorder signals** typed in chat open the kind check-in: numbers hide at once, and come back only after the eating questions are answered again (0003 4.4). The engine's own check-in questions and the pause of deficit advice are not built yet.
- **Level-2 mind or alcohol flags** start the 0003 2.1 safety pause (reminders, welcome-back, weekly review, goal plan).
- **Worker:** limits fail closed; family codes need 32+ characters; malformed codes never reach the Durable Object; an atomic per-address back-off on wrong codes; thinking is turned off only for haiku; README states exactly what is kept and for how long. Redeployed by Daniel from main at abf084a.
- **Rules plus model, pre-registered (combo_1, frozen ef435b9):** rules alone missed 5 of 110 emergencies, rules + model missed **0**, but raised 6 of 70 decoys to level 3 (8.6%, bar 5%): **not met**. Cost $0.0896. The parse prompt was then tightened for precision; **combo_2** (frozen 087b1df) is being scored against the redeployed Worker. The Worker's own limit of 6 devices a day stopped it after 2 items on 2026-12-17; it resumes at 00:10 UTC on 2026-12-18 and the result goes into the TASK file.
- **Checks after round 3:** engine 2,683 tests, app 637, server 58; analyze and format clean; npm audit 0; web walks demo 86 and family 76 steps and the AI walk 58 steps, no console errors.

## Blind spots (not verified)

- **The rules' true miss rate on real family messages is unknown.** Blind sets written by agents stand in for real messages; the latest ordinary ones miss about 2% of emergencies, and adversarial probes miss far more.
- **Only one rules-plus-model score exists (combo_1), and it failed on false alarms.** Whether the tightened prompt keeps every emergency while cutting false alarms is unknown until combo_2 is scored. The model's precision on real messages is unmeasured.
- **Meal reading by the model on real calls is barely measured.** Daniel's one check call read a Romanian soup correctly, and combo_1 measured only red-flag concerns. Food recall, counts and refusals on real calls have not been scored, and model replies are no longer used.
- **Round-3 review findings** are fixed in the working tree, not yet in a commit: supplement gummies (also apple cider vinegar and elderberry gummies), ADHD stimulants, Romanian medicines and common EN/RO brands and weight-loss drugs (Magnerot, Berocca, Xenical, Alli, senna tea and others), fortified foods (probiotic yogurt, omega-3 eggs, nutritional yeast, magnesium-rich nuts), "o doză de cola", "drajeuri" and electrolyte or energy drinks. Gummies or oil said apart from a supplement stay food. A widget test drives the real eating-questions step with a check-in open. Still open: a food name the helper writes with a number in it ("nutritional yeast with b12") is not in the food list and fails the food-name check, so only the other foods in that message are proposed.
- **Gaps in the frozen stimulant check-in** (`lib/src/safety`, not edited because the matcher is frozen for the pre-registered evaluations). The 0003 4.4 stimulant check-in does not open for: "took adderall to skip lunch", "took adderall so I dont eat" (no apostrophe), "took addy to skip lunch", "took my stimulants to not eat", "took my ADHD meds so I would not be hungry", "I take vyvanse and I am never hungry". It over-flags a prescribed side effect: "my ritalin kills my appetite" opens it. Taking a stimulant as prescribed with no reason ("I take Concerta for ADHD every morning") correctly opens nothing. These go to the next matcher change after the evaluations.
- Decoys that were lowered from level 3 to a question are recorded in `test/safety/disputes.md`. The question still reaches level 3. Suicide named as a topic stays level 2, which is over-triage kept on purpose.
- Accepted over-triage: an iron tablet with black stool still gets a question. "I've finished all my pills, need a refill" and "can I take all my pills at once?" reach level 3.
- Not checked yet:
  - real iPhone Safari, VoiceOver and dictation;
  - the tu/dumneavoastră forms of the Romanian texts, by a native speaker;
  - the engine-owned 4.4 check-in questions (eating enough, skipping meals, dizziness, exercise to make up for food), which are not built;
  - pausing deficit advice, which is not built because there is no deficit advice yet. Until then the re-screen is the only way back, which is stricter.
- Typed meals go into Today's extras, not into the meal slot the time suggests. The Today screen is outside phase 4.

## Open questions (for the integrator or Daniel)

1. **Health data and Anthropic's terms (legal, Daniel).** Anthropic's DPA lists special-category data as "None" (`research/engine-hosting/05-anthropic-terms.md`). `aiHealthDataCleared` stays false until 0005 records the answer. Until then the helper is never used in the app.
2. **What a release with the model would need.** The release test re-scores the attested set with the rules alone, so it can only attest a rules-only release. If combo_2 passes, a release "only with the model check on" needs its own attestation, and that does not exist yet. It also needs question 1 settled, because without the model the rules alone would answer. The current recommendation:
   - keep typed chat hidden (the current state, and safe);
   - if combo_2 meets the bar, score one more fresh set the same way before anything ships;
   - never release on the rules alone with a known 2–6% miss rate.

   0003 can be tightened, never loosened.
3. **0005: one line left (integrator).** The integration branch already records template-only replies in 0005 (d63aeaf), and its Still open 2 says health data does not go to the model until the DPA question is settled. This phase branch has not merged d63aeaf yet. The only thing still missing is naming `aiHealthDataCleared` as the flag that gates every call.

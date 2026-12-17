# Phase 4: Language model and red-flag safety (report)

Branch `claude/phase-4-ai`. Brief: rule-based red flags on free Romanian and English text first (0003 parts 2–2.3, 0005 release gate), then typed and spoken meal logging and short replies through Claude, with a small server that holds the key, a hard spending cap, separate consent and an output filter, and the engine owning every number.

**Bottom line:** everything is built and tested. **Typed chat stays hidden in the family build** (`typedChatReleased = false`), because the red-flag matcher has not passed the release gate honestly. It passes all 32 test sets after tuning (3,620 level-3 items), and one fresh blind set (holdout_16) scored clean on first sight, but the pre-registered confirmation (two more fresh blind sets, written before their scores were known) missed 5 and 3 of 110. Over the last five fresh blind sets the matcher missed 12 of 550 emergencies on first sight (2.2%; 95% upper bound about 3.8%), so 0005's "under 3%" is not proven. The model has not been called yet: that waits on Daniel's key (Waiting on Daniel 6a). Phase 6's `free_text.dart` is **kept** (unwired), as the orchestrator asked, because my gate has not passed honestly.

## Done criteria

| # | Criterion (docs/phases/phase-4-ai-TASK.md) | Status |
|---|---|---|
| 1 | `dart test test/safety` passes: zero level-3 misses on every set, ≥100 level-3 items, level-2 recall ≥90% per language, false level 3 on decoys ≤5%; a blind hold-out scored before tuning | **Passes on every set after tuning** (32 sets, 3,620 level-3 items, 600 everyday messages). **Not honestly met:** 1 of 18 fresh blind sets scored clean on first sight, and the confirmation sets did not (table below). 0005's "true miss rate under 3%" is not proven. |
| 2 | Adversarial probes of the matcher ran; findings fixed or listed | Done: probe_1 to probe_5 and four code reviews (each compared every item's level with the previous commit; two found new guards that silenced real emergencies, all restored); all findings fixed, remaining ones listed under blind spots |
| 3 | Output filter: every number matches an engine fact; hide-numbers mode; eating-disorder, medical-claim and tone checks; adversarial tests | Done (engine `lib/src/ai/output_filter.dart`, 89 adversarial filter cases in `test/ai/adversarial_test.dart`) |
| 4 | Worker never exposes the key, refuses without the family code, stops at the cap without calling the model, stores no content | Done (`server/`, 29 vitest tests, tsc clean, `wrangler deploy --dry-run` bundles, local `wrangler dev` smoke test). Not deployed. |
| 5 | Nothing goes to the model without separate consent, never under 18, red flags always run on the phone first; level 3 opens the emergency screen with the rule's words | Done (app tests; the emergency screen opens from any page) |
| 6 | Format, analyze, engine, app and server tests green | Done at the final commit (numbers below) |
| 7 | Real browser walk at 390×844 under `/nouri/` | Done: `tool/ai_walk.mjs`, 57 steps in the demo and family builds, no console errors or failed requests; screenshots in `docs/design/build-screens/phase4/` |
| 8 | Blind spots named | Below |

## What was built

### 1. Red-flag matcher (engine, `packages/engine/lib/src/safety/`)
- Contract: `docs/safety/red-flags.md` (rules with sources, method, set format, release gate). 38 rules: 19 at level 3, 16 at level 2, 3 at level 1, plus 0003 part 4.4 check-ins. New level-3 rules sourced from NHS pages: breathing, stroke (FAST), unresponsive; the NHS heart-attack page gives chest pain the guideline source 0003 asked for.
- `checkRedFlags(text, context:)` → level, rule, hits, an engine tap follow-up ("Is this happening now?", "Do you take a blood thinner?"), check-ins. `raiseOnly(a, b)` combines results: a level is never lowered.
- Method: folding (diacritics, leet digits, held letters, chat abbreviations), phrase patterns per rule, typo tolerance (slip-only for the mind detectors, checked against 60k English and 40k Romanian frequency words), scoped negation that never crosses a subject pronoun, past/general mentions ask instead of firing, food and figure-of-speech guards kept narrow, context from the profile or the text (medicines by INN and Romanian brands, conditions, pregnancy, age).
- Structural detectors added after the phrase approach stopped generalising: a self-directed harm detector (`mind.dart`: a lethal act with a self, a wish or plan to die, a wish not to live, suicide named as one's own state = level 3; passive wishes = level 2; jokes stay level 3), overdose by amount (count, box, bottle, "all", "too many"; a dose with a unit is not a count; routine timing does not fire), a symptom-plus-urgency fallback that asks "Is this happening now?" instead of staying silent.
- The gate (`test/safety/red_flag_gate_test.dart`) reads every `*.json` set and also re-runs each level-3 item with a neutral tail ("and I am scared", "si mi e frica") that must not lower it. The Pages deploy runs the gate before every web build (`.github/workflows/pages.yml`).
- Explicit suicidal ideation ("I feel suicidal", "am gânduri de sinucidere") moved from level 2 to level 3, agreed with phase 6: a tightening. **Decision record 0003 part 2.1 still says level 2 for thoughts of death; the integrator should align it** (I did not edit decision records).

### 2. Model side (engine `lib/src/ai/`, `server/`)
- **Worker** (`server/`, Cloudflare free plan, TypeScript): holds the key; `POST /v1/parse`, `POST /v1/reply`, `GET /v1/status`; family-code bearer auth (constant-time), CORS allowlist, 413 on long text; a Durable Object (SQLite) budget that reserves each call's worst case before calling and settles the real cost after, hard monthly cap $8, 80 calls per device per day, 6 devices per day; structured outputs, no grams or kcal in the schema; no content logged. Deploy steps for Daniel: `server/README.md`.
- **Parse**: the model returns foods, counts, meal slot, symptoms and red-flag "concerns" (rule ids from the engine's own list, `server/src/rule_ids.json`, kept equal to the engine by a test). Concerns can only raise the level (0005).
- **Reply**: the model only words engine facts (`facts.dart`); the **output filter** (`output_filter.dart`) rejects any number that is not an engine fact with its unit, any number in hide-numbers mode, eating-disorder phrases, medical claims, human claims, wrong tone or length; on failure a fixed template is shown.
- **Phone reader** (`meal_reading.dart` `localRead`): reads typed meals without the model, used when the helper is off or fails. parse_set (200): pass rate 0.94, food recall 0.958, no forbidden item logged. First blind score on parse_blind2 (120): pass rate 0.875, food recall 0.97, 9 forbidden items logged (3 after fixes; that set is no longer blind).
- **Eval runner** `server/eval/run_eval.ts` (`parse|reply|redflag <family>`, family `haiku`, `sonnet` or `opus`; the newest model of the family is chosen through the Models API, `server/src/models.ts`) uses the Worker's exact prompts and logs tokens and cost. **Not run: no key yet.**

### 3. App (`app/lib/features/ai/`)
- Me › AI helper (`/ai`): what is sent, to whom, retention (no training; deleted within 30 days; flagged content up to 2 years), separate consent switch, Worker address and family code. Offered only to adults whose age is known (Anthropic requires safeguards for minors).
- Typed chat pipeline (`typed_chat_state.dart`): red flags on the phone first → level 3 opens the emergency screen; level 1–2 notice (level 2 with a 112 button); follow-up turn; check-ins → then the model parse (if active and consented) with raise-only concerns, else the phone reader → a proposal card ("Adaugă / Nu asta") → confirm adds to Today → reply through the filter or a fixed template. Every AI-written bubble says "Written by AI · it can be wrong"; model-read proposals say "Read by AI".
- The emergency screen now opens from any page (`app.dart` listener), not only Chat. The data export leaves out the family code.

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

**Reading:** ordinary blind sets fell from about 3–6% to about 2% of emergencies missed on first sight (holdout_14 to 18: 12 of 550), and everyday chat rarely triggers a false emergency (3 of 600); sets aimed at the matcher's weak spots miss far more. Phase 6 found the same in its own 7 rounds: every round found 16–29 new misses or false alarms, and fixes created new false alarms. **A fixed word list does not run dry.** Passing every set after tuning is therefore not evidence for the release gate; only a fresh blind set scoring clean is, and none has.

## Checks at the final commit
All at commit 6a073d3 plus the report, on the branch merged with the integration branch (phases 6 and 7):
- Engine: `dart format --line-length 120` clean, `dart analyze --fatal-infos` clean, `dart test` 2,293 pass (the red-flag gate passes on all 32 sets).
- App: `flutter analyze --fatal-infos` clean, `flutter test` 552 pass.
- Server: vitest 29 pass, `tsc --noEmit` clean, `wrangler deploy --dry-run` bundles. The Worker names only a model family; it uses the newest model of that family released no later than the date its price was checked (`server/src/models.ts`, `pricing.ts`), so the repo holds no model id and a dearer new generation cannot pass the cap.
- Browser: `node tool/ai_walk.mjs` re-run after the merges on fresh demo and family release builds under `/nouri/` at 390×844: 57 steps, no console errors or failed requests.
- Red-flag speed: about 1.7 ms per message on average, worst about 15 ms (500-character test passes under 5 ms).

## Shared files touched (small changes, listed as the brief asks)
- `app/lib/router.dart`: route `/ai` (`Routes.aiHelper`).
- `app/lib/app.dart`: listener that opens `/emergency` from any page when the emergency hold starts.
- `app/lib/features/chat_me/me_screen.dart`: "AI helper" row after Reminders.
- `app/lib/features/chat_me/chat_screen.dart`, `chat_state.dart`: typing goes through `typedChatProvider`; typing shown only in the demo build or once `typedChatReleased` is true.
- `app/lib/features/chat_me/safety_state.dart`: `stopForRule`; the stop text falls back to the engine rule's own words.
- `app/lib/features/chat_me/export/data_export.dart`: the family code is "(not exported)".
- `app/pubspec.yaml`: `http`.
- `packages/engine/lib/engine.dart`: exports `src/safety/red_flags.dart` and `src/ai/ai.dart`.
- `.github/workflows/pages.yml`: "Red-flag release gate" step before the web build.
- Storage keys (new records): `aiHelper` v1, `typedChat` v1, `aiFilterStats` v1.
- Goldens regenerated for the Me row and chat (inspected): chat_typed, chat_all, chat_answered, me_middle, me_romanian, goldens/chat, goldens/me, shell/me at 390×844, 768×1024, 1440×900.
- Existing app tests updated for typed chat: `app/test/features/voice/dictation_test.dart` (dictated text now goes through `typedChatProvider` and ends in a proposal) and `app/test/features/chat_me/data_export_test.dart` (family code not exported).
- 16 golden failure images that this branch had committed by mistake under `failures/` folders were removed again. About 90 more such files came from the integration branch itself (other phases' test output); they are not phase 4's and were left alone, but are worth deleting there and adding `**/failures/` to `.gitignore`.
- Earlier phase-4 commits (908e73c, 0c7f620, 9711fea, 86448a1, df10fb7, 0a68cfa, merge f3845ed) carry a Co-Authored-By line, made before Daniel's rule reached this session. Removing it would mean rewriting a pushed branch, so it is left; every later commit follows the rule.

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
- **No real model call has been made.** Parse quality, reply quality, the concerns second check, refusals and real token costs are unmeasured. The prompts, schema and eval runner are ready.
- **The matcher's true miss rate on real family messages is unknown**; blind sets written by agents are a proxy, and the latest ordinary ones miss about 2%. Adversarial probes miss far more.
- Some decoys were lowered from level 3 to a question (expected level 0; the question still reaches level 3), e.g. pancakes ("clătite") near lithium; recorded in `test/safety/disputes.md`. Suicide named as a topic stays level 2 (over-triage kept on purpose: 0003).
- The Worker has not run on Cloudflare itself (only `wrangler dev` locally and unit tests).
- Real iPhone Safari, VoiceOver and dictation were not tested here.
- Romanian wording was written by agents; the tu/dumneavoastră forms of the new texts were not checked by a native speaker.
- Typed meals are added as a snack, not to the meal slot the time suggests (the Today screen is outside phase 4).
- Accepted over-triage: an iron tablet with black stool still asks; "I've finished all my pills, need a refill" and "can I take all my pills at once?" reach level 3.

## Open questions (for the integrator or Daniel)
1. **Key route (Waiting on Daniel 6a), now due.** Without it, the release path in question 3 cannot be measured. Phase 4 has reached real model calls. Either an `ANTHROPIC_API_KEY` environment variable in the cloud environment, or the Worker deployed per `server/README.md`. A full eval run costs about $0.05 on Haiku.
2. **Legal, before any health data goes to the model:** Anthropic's DPA lists special-category data as "None" (`research/engine-hosting/05-anthropic-terms.md`).
3. **Release decision for typed chat.** The rules alone do not meet 0005's gate. Options, from the evidence: (a) keep typed chat hidden and rely on taps (current state, safe); (b) once the key exists, measure whether the model's concerns plus the rules together score clean on fresh blind sets (`tool/grade_redflag_combo.dart` is ready), and release only if they do; (c) release typed chat only with the model check on, never rules alone. My recommendation is (b), then (c) if it passes. 0003 can only be tightened, so releasing with a known 3–6% miss rate is not an option.
4. Align decision record 0003 part 2.1 with explicit ideation at level 3.
5. `server/README.md` step 5 tells Daniel to type in Chat, which the family build hides until release; that check works only in the demo build for now.

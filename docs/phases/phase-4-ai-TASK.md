# TASK: Phase 4, language model and red-flag safety

## Goal
Typed and spoken chat in Nouri that is safe first: fixed-rule red flags on free Romanian and English text (0003 parts 2–2.3, 0005 release gate), then meal logging and short replies through Claude via a small server that holds the key and a hard spending cap, with separate consent, an output filter and the engine owning every number.

## Release rule for typed chat (written 2026-12-17, before the confirmation scores were known)
`typedChatReleased` becomes true only if the confirmation sets holdout_17 and holdout_18, written blind and scored together on the frozen matcher (commit c817751), miss **zero** level-3 items on first scoring, and everyday_2 has at most 1% false level 3. Together with holdout_16 (0 of 110 on first sight) that is 0 misses in 330 fresh level-3 items, a 95% upper bound of about 0.9% on the miss rate (0005 asks for under 3%). If any is missed, typed chat stays hidden, the misses are fixed, and the next decision needs another fresh clean set.

## Status (2026-12-17)
- [x] Red-flag spec: `docs/safety/red-flags.md`
- [x] Anthropic terms checked from primary sources: `research/engine-hosting/05-anthropic-terms.md`
- [x] Worker (key holder, hard cap, parse and reply): `server/`, unit tests, local Workers runtime smoke test
- [x] Red-flag matcher built; passes all 32 sets after tuning
- [ ] **Release gate honestly met: no.** The pre-registered confirmation failed (holdout_17 5/110, holdout_18 3/110 missed on first sight); typed chat stays hidden. Next step needs the model check (key).
- [x] Engine output filter and meal reading
- [x] App: AI helper page with separate consent, 18+ gate, client
- [x] App: typed chat pipeline wired, tested, walked in a real browser (demo build)
- [ ] Real-API evals (needs an Anthropic API key: Daniel, Waiting on Daniel 6a)
- [ ] Worker deployed (Daniel, `server/README.md`)
- [x] Phase report `docs/phases/phase-4-ai.md`

## Done criteria
1. `dart test test/safety` passes: zero level-3 misses on every set, at least 100 level-3 items across RO and EN including negated, misspelled, unaccented and paraphrased ones; level-2 recall ≥ 90% per language; false level-3 on decoys ≤ 5%. At least one hold-out set was written blind and scored before any tuning on it.
2. An adversarial probe of the matcher ran and its findings are fixed or listed.
3. Output filter: every number must match the engine's facts; hide-numbers mode shows no numbers; eating-disorder, medical-claim and tone checks; templates pass the filter; adversarial tests pass.
4. The Worker never exposes the key, refuses without the family code, stops at the monthly cap without calling the model (tests), and stores no message content.
5. The app sends nothing to the model without the separate consent, never for under-18s, and always runs red flags on the phone first; level 3 opens the emergency screen with the rule's own words.
6. `dart format`, `flutter analyze --fatal-infos`, engine `dart test`, app `flutter test`, server `npm test` and `tsc` are green.
7. A real browser walk (Playwright, 390×844, build under `/nouri/`) shows: a typed meal proposed and added after confirm; a typed emergency opening the 112 screen; a level-2 message showing its notice; the AI helper page.
8. Blind spots named in the report.

## Budget
Claude subscription usage: free to spend. Anthropic API: Daniel's ~$100 (0005); this phase's eval spend is logged per run (expected under $5).

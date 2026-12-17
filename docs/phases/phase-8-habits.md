# Phase 8: cutting-down goals (sweets, sweet drinks, caffeine, fast food)

Branch `claude/phase-8-habits`. Report written 2026-12-17. The spec is [phase-8-habits-design.md](phase-8-habits-design.md).

## What Daniel asked for
Help with "things like sugar addiction and coffee addiction, fast food addiction". Nouri treats these as **goals anyone can choose** (fewer sweets, fewer sweet drinks, less coffee or caffeine, less fast food). They are never diagnoses. Nouri reflects the person's own words and never confirms an addiction.

## What ships, and what waits
| Goal | Built and tested | In the family build (Pages) | What it waits for |
|---|---|---|---|
| Less coffee or caffeine | yes | ~~**no**, behind `NOURI_CUT_DOWN`~~ **yes** *(2026-12-17: gate (c) met with NICE CG150 standing in for NICE CKS; see "Gate (c) on NICE CG150 and the caffeine release")* | ~~Release gate (c): NICE CKS headache red flags opened and checked. ICHD-3, NHS and SNNOOP10 are done and their fixes are built (research/behaviour/headache-check.md).~~ Nothing *(2026-12-17)*. NICE CKS is still to be opened; it can only add flags. |
| Fewer sweet drinks, fewer sweets, less fast food | yes | **no**, behind `NOURI_CUT_DOWN` | The binge-eating screen (~~BEDS-7, chosen in research/behaviour/binge-screen.md~~; 2026-12-17: Nouri's own three DSM-5-based questions, phase 6b's reconciled decision, one gate for both phases) built in both languages (0003 part 2.3), **and** the 0003 part 4.4 check-in screen (design rule 9: `cutDownShippable` also needs `fourFourCheckInExists`, false today). |

Build every goal with `--dart-define=NOURI_CUT_DOWN=caffeine,sweets,sweetDrinks,fastFood`. ~~Without the flag, no goal, Me row or route shows; a typed `/cut-down` address shows "This goal is not in Nouri yet."~~ *(2026-12-17: without the flag the family build shows caffeine only, in the Me row, the picker and Today; a typed address for sweets, sweet drinks or fast food shows "This goal is not in Nouri yet.")*

## Research (research/behaviour/)
- **[habits.md](../../research/behaviour/habits.md):** about 112 primary sources graded A/B/C. It went through two independent fact-check passes (verdict: sound after fixes). It covers:
  - caffeine: EFSA amounts and limits, taper versus stopping at once, withdrawal, sleep, pregnancy at most 200 mg, medicine interactions;
  - sugar and sugary drinks;
  - how often people eat fast food;
  - which behaviour-change techniques work;
  - what harms: forbidden lists, "detox", framing it as quitting for good, shame;
  - the "Who gets what" safety table: which form of a goal each group gets.
- **[binge-screen.md](../../research/behaviour/binge-screen.md):** the instrument for the eating-disorder gate. ~~Decision: BEDS-7, asked and scored as published, with one Nouri tightening on the vomiting item.~~ It was independently fact-checked against 28 PubMed references. ~~The item text is copyrighted (Shire/Takeda), so it goes to the private store, never this repo (0002, private first).~~ *(Superseded 2026-12-17 by phase 6b's reconciled decision, research/behaviour/conditions/binge-screen.md "Reconciled decision" on `claude/phase-6b-conditions` (de42f9f): Nouri's own three DSM-5-based questions, one gate for both phases; the BEDS-7 is out on licence, since anything the app shows is in the public Pages bundle. Phase 6b adopted the vomiting tightening as its T1.)*
- **[headache-check.md](../../research/behaviour/headache-check.md):** release gate (c), checking `headache.dart` against ICHD-3 8.3.1/8.3/8.2/4.4, NHS "Headaches" and SNNOOP10. The fact-checked verdict was "failed with fixes". All the fixes are built. NICE CKS could not be opened. *(2026-12-17: NICE CG150 was opened and checked in its place, fixes G1–G4 built; see "Gate (c) on NICE CG150 and the caffeine release".)*

## What was built
- **Engine, `packages/engine/lib/src/cut_down/`** (pure Dart; the engine owns every number):
  - `kinds`;
  - `eligibility`: `CutDownAccess.of` gives the strictest form and every restriction flag from every matching row;
  - `medicines`: policy only; recognition is phase 6's `medicine_classes.dart`;
  - `caffeine`: EFSA drink values, the taper that reproduces habits.md's worked example, limits by age and pregnancy, energy-drink rules;
  - `headache`: levels 0–3, the withdrawal window, SNNOOP10/NHS red flags, pregnancy and postpartum, MAOI, lithium;
  - `progress`: first targets, advance after at least 3 weeks with the goal met in 3 of the last 4, ease after 2 weeks above, celebration days, maintenance, restart after drift;
  - `fasts`: Orthodox Easter and the long fasts;
  - `wording`: banned words in English and Romanian, insulin-omission and meal-skipping phrases.
  - Shared `text.dart` holds the fold and whole-word matching.
- **Reminders:** a user-scheduled **cue reminder** inside 0012's single budget. It outranks capture prompts (on a cue day the earliest capture prompt drops), 0 a day means no cue, and under the gate the total is at most 1. Lock-screen text is generic ("Your HH:MM plan"). It pauses while the goal is paused and follows the 0012 ignored-prompt rule. A Reminders card can move or remove it.
- **App, `app/lib/features/cut_down/`:**
  - the screens: a picker, setup per kind with safety screens along the way, and the Today card (count, lapse sheet with the lost-control chip, celebration days, hold, back one step, next step, maintenance);
  - the caffeine check-in, which asks the red-flag questions before any withdrawal wording; level 3 opens the existing emergency screen;
  - the one-tap medicine question, kept only under the medicines consent;
  - entry from Me and from the One small step screen.
  - The record is versioned and is covered by delete-all and export.
- **Phase 6 plug-in:**
  - one medicine table;
  - banned words unioned with the condition approaches;
  - the cue counted as user-scheduled;
  - the SafetyPause pauses counting and the cue;
  - headache levels mapped onto phase 6's `Urgency`;
  - 0003 4.4 triggers (d) and (e) built as `CheckInTrigger`s;
  - a depression low period holds steps;
  - medicine answers deleted when the consent is withdrawn.
- **Phase 4 plug-in:** free-text rules for the 0003 part 2.4 headache signs and the lithium/MAOI rows, at the same or a higher level than the check-in (the stricter wins). They come with a 81-item English and Romanian test set (`packages/engine/test/safety/phase8_2_4.json`). Phase 4's release-gate results on all its existing sets are unchanged.

## How it was checked
Each slice (engine, reminders and 0003, app, browser, the phase 6 plug-in, the phase 4 plug-in, the gate (c) fixes) had an independent review, by correctness and safety reviewers, followed by a fixer. After that came a final correctness review and a final safety/done-criteria review (15 findings, all fixed).

Final checks, run by me on the merged branch (2026-12-17, after merging `claude/focused-hawking-xurfby` at f5f82f5):

| Check | Result |
|---|---|
| `dart format --line-length 120` | 317 files, 0 changed |
| Engine `dart analyze --fatal-infos` | no issues |
| Engine `dart test` | 2665 passed |
| App `flutter analyze --fatal-infos` | no issues |
| App `flutter test` (goldens included) | 679 passed |
| Web build, family (no defines, `--base-href /nouri/`) + `node tool/web_walk.mjs --base /nouri/ --no-demo` | 76 steps, no console errors; no cutting-down UI shows *(true of that build; since 2026-12-17 the family build shows the caffeine goal, see the gate (c) section)* |
| Web build, demo (`NOURI_DEMO=true`) + walk | 86 steps, no console errors |
| Web build, all goals (`NOURI_CUT_DOWN=caffeine,sweets,sweetDrinks,fastFood`) + walk `--no-demo --cut-down` | 91 steps, no console errors. Covers caffeine setup, Today card, check-in, hold, stop, and delete-all clearing the record. I looked at the screenshots: no overflow or clipping. |

An earlier browser slice also went through sweet drinks, sweets and fast food in a flag build with Playwright at 390x844: lost-control twice leads to the paused card, and the caffeine red flag leads to the emergency screen, then the safe screen. That ran as a scratch script, not as part of `web_walk.mjs`.

## 0003 changes (all pure tightenings) *(2026-12-17: except the gate (c) decision note, which changes which source meets a release gate, as the ICHD-3 note allows, and loosens no rule row; see the gate (c) section)*
Against `claude/focused-hawking-xurfby`, the 0003 diff has **0 removed lines**. Old wording is struck through and replaced, never deleted. All changes are dated 2026-12-16 or 2026-12-17 and sit under entries marked "phase 8, tightening only". The two 2026-12-17 lithium rows in part 2.1 had misaligned table cells; fixed in the same commit as this note, with no rule text changed:
- **Part 2.1:**
  - Lithium during any caffeine change. Confusion or unsteady walking is level 3. Large, jerky shaking is level 3. A bit more shaky after vomiting or diarrhoea is level 3. Milder worse shaking is level 2.
  - Bullets in 0003's header change log record each addition.
  - Status note (2026-12-17, after the integration merge e2afbfe): the check-in's lithium answers start the same part 2.1 pause as typed words (the lithium 112 stop and "a bit more shaky than usual", `L2.lithiumShakingWorse`); the emergency hold also pauses the goal while it is on.
- **New part 2.4, headache red flags:**
  - Level 3: thunderclap, very high temperature, stiff neck, rash, bright light, confusion, memory, drowsiness, fainting or seizure, focal signs including speech or walking, head injury, fever in pregnancy or after birth, MAOI severe headache or pounding heart or stiff neck.
  - Level 2: any new or severe headache in pregnancy or within 6 weeks of birth (same day), the SNNOOP10 signs, fever, vomiting, eye or sight problems, jaw or scalp.
  - Level 1: a headache past 7 days, most days for over a week, or outside the withdrawal window; pain relievers on 10 or more days a month; a new medicine.
  - The rows apply whether or not a goal is set.
  - The ICHD-3 check is dated. NICE CKS is recorded as unopened.
- **Part 4.4:** trigger (d), insulin omission; trigger (e), caffeine used to skip meals or curb appetite.
  - Status note (2026-12-17, review finding 7): 0003 says "any text", but (d) and (e) are read only in the cutting-down setup box; typed chat does not read them yet. `insulinOmissionIn` and the new `caffeineToSkipMealsIn` (which also needs a caffeine word) are exported and tested on chat-like sentences (`packages/engine/test/cut_down/wording_test.dart`, "0003 4.4 (d) and (e) on chat-like sentences"), ready for phase 4 round 3's typed eating-disorder wiring (its item F). Recorded in 0003 part 4.4.
- ~~**Part 2.4, typed words narrowed (2026-12-17, review finding 6):** the word groups phase 8 added to phase 4's `L3.headacheRedFlag` gave false 112 on ordinary messages ("I can't remember what I ate yesterday", "struggling to remember to drink water", "off balance with my diet", "walking the dog", light hurting "like usual" in a typical migraine, spots from mosquitoes, "hit my head against the wall trying to quit sugar lol", "sunt confuză, durerea de cap e de la cafea?"). Guards in `red_flag_rules.dart` (`redFlagGuards`, with one exception for light that hurts more than or unlike the usual) mask only those everyday senses. No 0003 row changed. Every level-3 item in `phase8_2_4.json` and phase 4's sets still fires; the gate summaries of all existing sets are unchanged; the probes are a new decoy set, `everyday_3.json` (14 items: 10 at level 3 before, 0 after). Recorded over-narrowing risk: a person on lithium who writes "I'm confused, is the headache from the coffee?" is read as puzzled, not confused, the same as phase 4's existing "confused about" guard.~~ *(superseded 2026-12-17, fix round: the guards were global and lowered real cases of other rules, so the claims "every level-3 item still fires" and "the only risk is lithium confusion" were wrong; see the next bullet)*
- **Part 2.4, typed words narrowed, scoped (2026-12-17, fix round):** the guards for the phase 8 headache word groups now live in `redFlagRuleGuards` and mask words for `L3.headacheRedFlag` only, never for another rule. Each is narrower than before: the light guard needs a migraine word ("usual/typical migraine"), the head-against-the-wall guard needs "trying to quit/cut/stop…" or "metaphorically" (never a desk, a time or "over and over"), and the confused guard needs the headache itself named as the thing asked about ("is the headache from the coffee?"; "is it from the coffee?" still fires). Guard exceptions lift them for a second memory sign ("or where I am"), legs that give way or a fall, light getting worse, and a rash with a fever, a stiff neck, a rash that does not fade or spreads, or a hedged cause ("probably from mosquito bites"). No 0003 row changed. The 32 real cases from the reviews are a new gate set, `cross_rule_1.json` (27 level 3, 5 level 2, EN and RO, among them `L3.lithium`, `L3.severeHypo`, `L3.anticoagulantBleed` and `L2.selfHarm`): on the earlier global-guard commit 27 of the 27 level-3 items missed; now every item passes, at the same level as at e2afbfe, before any narrowing. The 14 `everyday_3.json` decoys stay below level 2; 4 ask "Is this happening now?" instead of being silent as under the global guards: the head-against-the-wall idiom for `L2.selfHarm` (as at e2afbfe), and "confused, is the headache from the coffee?" (EN and RO) for `L3.stroke` (level 3 at e2afbfe). A question is the stricter outcome, so it is kept. Every other set's gate summary is unchanged.
- **Part 6:** the caffeine medicine answer and "My doctor knows" sit under the conditions-and-medicines consent and are deleted with it. They are asked again for each new goal and cover only the medicines named.

## Shared files touched
Outside the new `cut_down/` folders, research and phase 8 docs:
- **App:**
  - `router.dart` (two routes)
  - `today_log/today_screen.dart` (the card)
  - `chat_me/me_screen.dart` (the Me row)
  - `habits/habit_screen.dart` (the link, plus clearing the cue on "Stop this plan")
  - `reminders/{reminders_state, reminder_copy, reminder_banner, reminders_screen}.dart` (the cue)
  - `chat_me/safety_state.dart` (red-flag stops)
  - `chat_me/safe_screen.dart` and `emergency_screen.dart` ("What happened" wording)
  - `onboarding/profile_state.dart` (clears medicine answers on consent withdrawal)
  - `ai/typed_chat_state.dart` (red-flag context from the caffeine medicine answer, and breastfeeding or postpartum)
  - `app/.gitignore` (`**/failures/`)
  - `test/support/seed.dart`
  - four safe-screen goldens
  - tests: `test/features/ai/typed_chat_test.dart`, `test/features/reminders/reminder_copy_test.dart`
- **Engine:**
  - `engine.dart` (one export)
  - `behaviour.dart` (the fold moved to `text.dart`)
  - `text.dart`
  - `reminders.dart` (the cue)
  - phase 6's `conditions/{adaptation, dimensions, safety/medicine_classes, safety/check_in_triggers, safety/urgency}.dart`
  - phase 4's `safety/{red_flag_rules, red_flags, medicines}.dart` (2026-12-17: guards narrowing the phase 8 headache word groups, finding 6; fix round: moved to the new rule-scoped `redFlagRuleGuards`, read by the matcher in `red_flags.dart` as a per-rule mask, plus four guard exceptions)
  - plus their tests, and phase 4's gate folder gained `test/safety/everyday_3.json` (decoys) and `test/safety/cross_rule_1.json` (real level-2 and level-3 cases across rules, fix round)
- **Other:**
  - `server/src/rule_ids.json` (5 new phase 4 rule ids)
  - `tool/web_walk.mjs` (`--cut-down` mode, a step filter, `nth` on tap)
  - `docs/safety/red-flags.md`
  - `docs/decisions/0003`
  - `docs/decisions/0015` (one line)
  - `docs/phases/phase-6-conditions.md` (plug-in note)
  - `research/behaviour/README.md` (three rows and a paragraph)

Phase 4 and phase 6 should look at the edits in their own files at merge. All are additions or tightenings, with their tests passing.

## Blind spots (not verified)
- **NICE CKS headache red flags were never opened.** The host was added to the network allowlist, but the site refuses automated fetches (HTTP 403), and the fetch tool does not resolve it (recorded in headache-check.md). ~~This is why caffeine stays off.~~ *(2026-12-17: caffeine ships; NICE CG150 stands in for CKS, 0003 part 2.4 decision note.)*
- **0003 4.4 (d) and (e) are not read in typed chat yet** (see "0003 changes"): the readers are ready; phase 4's wiring calls them.
- **No binge-eating screen and no 0003 4.4 check-in screen in the app,** so sweets, sweet drinks and fast food stay off. ~~BEDS-7 is only chosen, not built.~~ The screen (2026-12-17: Nouri's own three questions, phase 6b's reconciled decision) is not built on this branch.
- **No real phone was tested** (iPhone or Android). Cue reminders on iPhone are in-app only. The browser walks use Chromium at 390x844.
- **Romanian:** the cutting-down screens show English only (as the rest of the app does today). The Romanian strings for the new red-flag questions and phase 4 rule headlines exist but have had no native-speaker review.
- **The interim behaviour is not tested with people.** The taper pace, the 2-day withdrawal onset window, cup sizes, fast-food buckets and the "sudden rise" threshold are Nouri design choices, graded C.
- **No auto-count from meal logs.** It waits for the 0006 sweet and caffeine tags. Instant coffee and green tea caffeine values are unsourced, so they count as cups.
- **Not built** (named in the spec's "Not built and named" list, rule 9 and the plug-in section):
  - the gaps S2 restriction-risk metric
  - the monthly review
  - the SRBAI cue step-down
  - the 0003 4.4 check-in screen itself (an interim screen stands in)
  - the hydration-watch signal
  - the energy-drink-with-alcohol line
  - the stimulant palpitations flag
  - ~~phase 6's level-2 pause screen (so `SafetyPause` is wired but never set)~~ *(struck 2026-12-17, fix round: typed chat, the emergency screen and the goal's lithium check-in store a real pause since the e2afbfe merge)*
  - `noEnergyCut` and `noMoney` are set by the engine but read by no screen (~~`noDistance` too~~: corrected 2026-12-17, the environment page and the card now read it; see "Review round, behaviour and copy")
- **The flag-build walk covers caffeine only.** Sweets, sweet drinks and fast food were walked once by a scratch Playwright script, not by `web_walk.mjs`.

## Review round, behaviour and copy (2026-12-17)
Orchestrator review items 1, 8–11, 13, 15–19. Each is a tightening or a wording fix; no 0003 rule was loosened.
- **Food distance (item 1).** The sweets environment idea "Sweets in a box you cannot see into, on a high shelf" is a food-distance step (H S5 [83]). It is now left out under `noDistance` and in the add-and-swap form (H "Who gets what"), on the environment page and on the card if it was chosen earlier. The pack-size, smaller-glass and in-view ideas stay (they move no food away, [82]). "No energy drinks in the fridge" shows only when the usual day has an energy drink. The spec's "no distance step exists" line is struck through and corrected.
- **Reflections (item 8).** H's per-kind reflection states an experience ("sweet things are hard to stop once you start"). It now shows only when the person's words carry that theme (`reflectionFits`: the loss-of-control words for sweets, and theme lists for the others, EN and RO, design C). Otherwise the screen quotes their words back with no claim ("In your words: …").
- **Caffeine limit without mg (items 9, 10).** `limitUnitCup` takes the cup's name and mg from the same drink, never a tablet, half-caf or decaf, and under 18 never an energy drink or cola. With no such drink, or a cup larger than the limit, the line has no number: "Nouri keeps a daily caffeine limit for you and says if a day goes over it."
- **Celebration days (item 11).** Marked in advance only (H "Lapses"): a later day, or today before its first tap. A tap taken back still counts as a tap. Unmarking is always allowed (`celebrationMarkable`; the notifier refuses a late mark too).
- **The one-tap medicine question (item 13): over-triage recorded, not split.** A "yes" stands for every class the question names (`answeredYesClasses`), so a person on clozapine or theophylline also gets the MAO-inhibitor 112 rule for a severe headache, a pounding heart or a stiff neck, and the lithium questions. This over-triages: it sends some people to 112 who need not go. It is kept because it errs toward safety (0003: tighten, never loosen), and a separate MAOI tap would add a fifth answer to a one-tap question. It should be revisited if real use shows people being sent to 112 needlessly. Typing the medicine in the profile gives the exact class.
- **Words (item 15).** Romanian gains the habits-rule equivalents that were missing: "adictiv(ă)", "creează/provoacă dependență", "scăpare", "abatere", "dependent(ă) de dulce", "serie de zile". "Ești dependent(ă)" stays banned. The bare nouns ("addiction", "dependență", "adicție") are allowed only to quote the person: the screen quotes the word as they typed it, and a copy test checks that no other copy uses them.
- **Withdrawal reassurance (item 16).** The check-in now says H's sentence verbatim, with "sometimes it takes up to about 9 days", and then asks "Want to hold this step?" before the choices.
- **Appetite check-in (item 17).** The line no longer claims coffee "can make eating harder over time" (no source). It now says only that a GP can talk it through and that Nouri keeps regular meals first. This is design wording (C).
- **"None" reached (item 18).** An end of none reads ~~"You've kept to your plan for a month, choosing something else each time."~~ "You've kept to your plan for a month." *(fix round 2026-12-17: it claims only what was recorded)*, never "0 a week".
- **0012 words in engine lines (item 19).** The copy test now checks the engine-held safety lines shown on these screens against 0012 section 5's words too. Two are exempt, by name and only for "should": the pregnancy and postpartum headache lines, which keep 0003 part 2's exact wording.

## Fix round (2026-12-17)
After the orchestrator's 20 findings were addressed (commits 6d6154f, af482db, 6ab4492), a correctness review and a safety review checked them. Both found that item 6 lowered real cases of other rules. This round fixes that and the nits.

| Item | Outcome |
|---|---|
| 1 food distance | Done in 6ab4492; confirmed by both reviews. |
| 2–4 merge follow-ups | Done in 6d6154f. Fix round: the `cutDownAccessProvider` doc comment sat on the `emergencyHoldTrigger` const (moved and reflowed to 120 columns); the design doc's "no source yet" and this report's blind spot "`SafetyPause` is wired but never set" are struck, dated. |
| 5 lithium 112 starts the pause | Done in 6d6154f (`lithium-caffeine` in `startsSafetyPause`, with an end-to-end test). |
| 6 headache false 112 | **Redone.** The first version's guards were global and lowered `L3.lithium`, `L3.severeHypo`, `L3.anticoagulantBleed`, `L2.selfHarm` and real headache signs (27 of 27 level-3 review probes missed). Now guards are rule-scoped (`redFlagRuleGuards`, `L3.headacheRedFlag` only) and narrower, with four new guard exceptions; new gate set `cross_rule_1.json` (32 items) all pass at their e2afbfe level; every `everyday_3.json` decoy stays below level 2. See "0003 changes" above and 0003 part 2.4's ICHD-3 note. |
| 7 (d)/(e) ready for chat | Done in af482db; gap recorded in 0003 4.4 and above. Not wired to typed chat (phase 4's item F). |
| 8 reflections | Done in 6ab4492. Fix round (safety nit): the setup box ran no red-flag check, so a quote could repeat distress words. Words that raise any red-flag level or follow-up question are now never quoted back (the "no words needed" line shows); flow test. **Gap recorded:** the setup box still does not route a red flag (no 112 or level-2 screen from it); like item 7, that wiring belongs with phase 4's typed-text checks. |
| 9, 10 caffeine limit unit | Done in 6ab4492 (`limitUnitCup`). |
| 11 celebration in advance | Done in 6ab4492 (`celebrationMarkable`). |
| 12 one lithium behaviour | Done in 6d6154f. Fix round: the one remaining difference (the check-in also holds the step at its level-2 headache answer; typed words only pause) is documented in 0003 part 2.1's status notes as a tightening for phase 4 to add, not changed in typed chat. The check-in's pause event stays `lang: 'en'` on purpose: its message is the fixed English `lithiumShakingWorseMessage`, and the event's language names the message's language (rejected: passing the screen language would mislabel it). |
| 13 MAOI over-triage | Recorded, not split (section above). |
| 14 hidden kinds | Done in 6d6154f (`shownCutDownGoalProvider`). |
| 15 RO banned list | Done in 6ab4492. |
| 16 withdrawal wording | Done in 6ab4492 (H verbatim, then the hold offer). |
| 17 appetite line | Done in 6ab4492 (design wording, C). |
| 18 end of none | Done in 6ab4492. Fix round (safety nit): "choosing something else each time" claimed an experience Nouri does not know; it now reads "You've kept to your plan for a month." (copy test). |
| 19 0012 words in engine lines | Done in 6ab4492. |
| 20 emergency hold pauses the goal | Done in 6d6154f (`emergency-hold` trigger). |

Checks, fix round (2026-12-17, run by me on this branch):

| Check | Result |
|---|---|
| `dart format --line-length 120` | 326 files, 0 changed |
| Engine `dart analyze --fatal-infos` | no issues |
| Engine `dart test` (release gate included) | 2920 passed |
| App `flutter analyze --fatal-infos` | no issues |
| App `flutter test` (goldens included) | 756 passed |
| Web build, family (no defines) + walk `--no-demo` | 76 steps, no console errors |
| Web build, demo (`NOURI_DEMO=true`) + walk | 86 steps, no console errors |
| Web build, all goals (`NOURI_CUT_DOWN=caffeine,sweets,sweetDrinks,fastFood`) + walk `--no-demo --cut-down` | 91 steps, no console errors |

All three builds `--release --no-web-resources-cdn --base-href /nouri/`, walked with `--base /nouri/`. Not checked: the setup box's no-quote line in a browser (covered by a flow test only), and the screenshots were not looked at this round.

Shared files changed in this round: phase 4's `packages/engine/lib/src/safety/red_flag_rules.dart` (guards moved to `redFlagRuleGuards`, four guard exceptions) and `red_flags.dart` (a per-rule mask; `_combo` takes the mask), `packages/engine/test/safety/red_flag_test.dart`, `everyday_3.json` (writer note), the new `cross_rule_1.json`; `docs/decisions/0003-safety-boundary.md` (two dated status notes, parts 2.1 and 2.4; no row changed).

## Gate (c) on NICE CG150 and the caffeine release (2026-12-17)
NICE CKS "Headache – assessment" refuses automated fetches (HTTP 403), so NICE CG150 "Headaches in over 12s" (the guideline CKS's red flags draw on) was opened in its place and `headache.dart` checked against it (research/behaviour/headache-check.md, "NICE CG150 (standing in for NICE CKS)", independently fact-checked: failed with fixes G1–G4).

**Built.**
- **G1–G4** in 0fbe0a0 (noted in headache-check.md in c0526c0): (G1) the level-3 sudden-headache question also asks whether it reached its worst within about 5 minutes; (G2) the level-3 confusion question names a change in personality or behaviour, and typed words agree (`L3.headacheRedFlag`); (G3) a new kind of headache, or one very different from the usual, is level 1 under 50 and level 2 at 50 or over or with no age; (G4) "a bit" asks the full red-flag list at every point of the window, and the one screening question is gone. Each only adds a question or raises a level.
- **The release** in 1d5afb5: `headacheLevelsChecked = true` (`app/lib/features/cut_down/cut_down_flags.dart`), so with `cutDownShippable` the family build exposes caffeine only; sweets, sweet drinks and fast food still need the binge-eating screen and the part 4.4 check-in.
- **Independent verifier's verdict (rounds: 1): gate (c) holds.** It ran both suites and analyzers, read every change, and ran an exhaustive probe over every headache answer, lithium, MAOI, pregnancy asked or not, ages null/17/35/49/50/80, days 0/1/2/3/7/8 and the window, with a yes to each asked flag alone: none ended at level 0. That probe is now a committed engine test ("gate (c): a yes to any asked flag alone is never level 0, on any path", `packages/engine/test/cut_down/headache_test.dart`), and the check is logged in headache-check.md ("Build check of G1–G4 and gate (c)"). A browser review the same day drove the family build as a new user: all four headache paths reach the right level, with no console errors.
- **Dated in 0003 part 2.4:** the gate (c) note and the decision note "NICE CG150 stands in for NICE CKS". After review both are relabelled: the decision note changes which source meets a release gate, as the ICHD-3 note allows; it removes no question, lowers no level and removes no rule text, and CKS is still to be opened and can only add flags. The claims "www.nice.org.uk approved by Daniel" (no typed direction is recorded in docs/directions.md; the host was added to the allowlist) and "quotes checked from memory" (the fact-check re-opened CG150, HTTP 200) are struck and corrected, dated.
- **Goldens regenerated:** `me_delete.png`, `me_end.png` and `sign_in_sheet.png` in 1d5afb5 (the Me row for Cutting down now shows in the family build); `cut_down_check_in.png` in 0fbe0a0 and again in this round (the thunderclap wording).
- **The walk change** (1d5afb5, `tool/web_walk.mjs`): the caffeine steps (Me › Cutting down, setup, the Today card, the check-in, stopping the goal) run in every walk, family and demo; `--cut-down` now limits its picker names to sweets, sweet drinks and fast food.

**Review fixes (this round).** Two independent reviews (code and safety; browser) of the CG150 build and the release. Recorded in 0003 part 2.4 "Review fixes after gate (c)".

| Finding | Severity | Outcome |
|---|---|---|
| G2 typed words send "I changed my behaviour around coffee … headache" to 112 | should | **Fixed** with the reviewer's guard option: a guard scoped to `L3.headacheRedFlag` masks a behaviour word within three words of coffee, caffeine, sugar, sweets or a habit (EN, RO). Eating, drinking and food were left out of the guard so "his behaviour while eating is strange" still fires. The verb-first arm stays. Decoys p8-en-309..311 and p8-ro-306 at level 0; new level-3 item p8-en-312 ("his behaviour has changed since he stopped coffee"). Every level-3 item still fires; only the `phase8_2_4.json` summary changed (99 items, 38 level 3, 0 missed; 31 decoys, 0 false level 3). docs/safety/red-flags.md names the example next to "Acting weird". |
| 0003 decision note labelled "tightening only" | should | **Fixed**: both notes relabelled, with the reviewer's sentence. |
| 0003 gate note: unrecorded verification, "from memory", "approved by Daniel" | should | **Fixed**: the exhaustive check is a committed test, the build check is in headache-check.md's fact-check log, "from memory" is corrected, and "approved by Daniel" is struck in 0003 and headache-check.md (no typed direction recorded). If Daniel did approve it in a typed message, the lead session can add the directions.md entry. |
| "Very bad or unusual" with every no gets the "common" line | should | **Fixed** (both options, tightening): a GP line instead of "common", and hold pre-selected as for "hard" (`holdPreselected`). No behaviour evidence exists either way; a Nouri choice (C), recorded in the design doc and 0003. Engine and widget tests. |
| Romanian: the check-in stays English | should | **Fixed with option (b)**: in Română the check-in opens with one Romanian line, tu or dumneavoastră by the form of address, saying the safety questions are in English for now and to call 112 if unsure and very unwell. Option (a), the full Romanian check-in, waits for a native speaker's review; recorded under "Release" in the design doc. Widget test. |
| RO newKind agreement; EN thunderclap tense | nit (both reviews) | **Fixed**: "… sau este foarte diferită de durerile de cap pe care le aveți de obicei?"; "… or become extremely painful?" (RO "… fie a devenit extrem de dureroasă?"). The question was not split in two: one question keeps one `RedFlag`. Copy test and golden updated. |
| `_peakInMinutes` comment | nit | **Fixed**. |
| "Fine" after a yes keeps the hidden yes | nit | **Fixed**: choosing "Fine" clears the hidden answers (lithium answers stay); widget test. |
| Copy test `isNot(contains('minute '))` | nit | **Fixed**: `isNot(contains('a minute'))` and `contains('5 minutes')`. |
| `headache.dart` header still says caffeine stays behind its flag | nit | **Fixed**. |
| Emergency heading "these signs" names none | nit | **Fixed**: "A headache like this needs a doctor now." (English only: this screen has no Romanian text yet). |

No finding was rejected; none would have loosened 0003.

**Checks (2026-12-17, this round, run by me on this branch):**

| Check | Result |
|---|---|
| `dart format --line-length 120 .` | 326 files, 0 changed |
| Engine `dart analyze --fatal-infos` | no issues |
| Engine `dart test` (release gate included) | 2927 passed |
| App `flutter analyze --fatal-infos` | no issues |
| App `flutter test` (goldens included) | 762 passed |
| Web build, family (no defines) + walk `--no-demo` | 91 steps (76 before: the caffeine steps now run), no console errors |
| Web build, demo (`NOURI_DEMO=true`) + walk | 101 steps, no console errors |
| Web build, all goals (`NOURI_CUT_DOWN=…`) + walk `--no-demo --cut-down` | 91 steps, no console errors |

All three builds `--release --no-web-resources-cdn --base-href /nouri/`. Screenshots compared with the previous round's: the cut-down walk is pixel-identical; the family and demo walks differ where caffeine now ships (the picker with caffeine only, the Me row, the caffeine steps). I looked at the changed ones: no overflow or clipping. The walk does not open the result pages, so the "very bad" line, the Romanian note and the new emergency heading are covered by widget tests only.

**Shared files touched (gate (c) and this round):** `tool/web_walk.mjs`; app `chat_me/safety_state.dart` (heading) and three Me/reminders goldens; phase 4's `packages/engine/lib/src/safety/red_flag_rules.dart` (G2 and peak groups, one rule-scoped guard) and `packages/engine/test/safety/phase8_2_4.json`; `docs/safety/red-flags.md`; `docs/decisions/0003-safety-boundary.md` (dated notes only, no rule row changed).

**Blind spots.**
- **NICE CKS is still unopened.** CG150 stands in for it; the CKS pointers ("wakes you from sleep", carbon monoxide) are unverified optional tightenings.
- **Romanian copy awaits a native speaker's review**, including the two new note lines and the reworded questions; the check-in itself still shows English in Română.
- **The www.nice.org.uk approval** is not in docs/directions.md; it is recorded only as an allowlist change.
- ~~**CG150 was not re-fetched in the build check**; its quotes rest on the earlier fact-check (HTTP 200).~~ *(Closed 2026-12-17: the lead session re-opened the CG150 Recommendations chapter, HTTP 200; 1.1.1 still lists the same 13 features and 1.1.2 the same 4.)*
- **Not checked in a browser:** age 50 or over with a new kind, "Hard", lithium, MAO-inhibitor and pregnancy profiles, the Romanian note, touch devices, real phones.
- **The guard narrows a word match added the same day.** It masks only behaviour words next to coffee, caffeine, sugar, sweets or a habit; a real change of behaviour said right next to coffee ("his behaviour around coffee has changed", with a headache) is read as a habit by typed words; the check-in still asks about personality and behaviour.

## Audit pre-pass BC-1 and BC-4 (2026-12-17)
The orchestrator gave phase 8 two audit musts from [docs/audit/prepass.md](../audit/prepass.md). Both are fixed (first pass 27f4e2b, then a second pass on two independent reviews).

**What changed**
- **BC-1 (0003 part 4.1, tightening only).** New engine `DeficitBlock.bingeScreenMissing`. `SafetyGates.of(..., bingeScreen:)` takes phase 8's `BingeScreen` and defaults to `notAvailable`; only `negative` lifts the block, `positive` counts as an eating answer. The ~~BEDS-7~~ binge-eating screen (2026-12-17: Nouri's own three questions, phase 6b's reconciled decision; the enum moved to `packages/engine/lib/src/profile/binge_screen.dart`) is not built, so no build offers "Lose body fat". The app reads it through `bingeScreenProvider` (always `notAvailable`). The goal step and Done say "Weight-loss goals are off for now: Nouri will ask a few more questions about eating first, and those are not ready yet." (no condition or result named; 0015 decision 2 and criterion 3, design choice; no behaviour evidence exists for the wording). Second pass, from the reviews:
  - The reason now comes before "until the eating questions are answered", which had become untrue (answering does not lift the block).
  - The "Keep the eating protections?" sheet and its toast no longer promise weight-loss goals come back once the eating questions are answered: numbers stay off until then, weight-loss goals "for now".
  - A stored weight-loss goal stays stored (saving the goal step keeps it), so it can come back when the screen allows; every reader filters through `allowedGoals`. "Your answers" names why it is off ("weight-loss goal off for now: ..."), 0015 decision 2.
  - 0003 part 4.1's bullet carries the new wording and the open item below.
- **BC-4.** The setup Reminders step shows the Reminders page's own delivery note (`ReminderDeliveryNote`, `deliveryNote`), not "Nouri cannot send reminders yet". Second pass: the website wording is now true ("...when you open it at or after the reminder time. This website cannot send notifications; the Nouri app for Android can."), replacing "need a Nouri server, which comes with sync" (the signed Android app notifies locally; no record promises push with sync) and "this time" (no time is shown on the setup step). The note is hidden when "No reminders" is chosen. A true description of delivery, so no behaviour evidence is needed; the count follows 0012 "Reminders".

**Tests.** Engine: binge-screen group in `profile_test.dart`, `learn_test.dart` (weight topic hidden), `adaptation_test.dart`. App: `goal_and_reminder_steps_test.dart` (12 tests: goal offered only on a negative screen, the reason with no eating answers, stored goal kept but withheld, "Your answers" reason, habit plan, the three delivery wordings, no note with "No reminders"); `onboarding_flow_test.dart` and `reminder_delivery_test.dart` updated.

**Goldens.** `setup_goals.png` (new reason line) and `reminders.png` (new website note) regenerated and looked at.

**Checks.** `dart format` 0 changed; engine analyze clean, 3625 passed; app analyze clean, 856 passed; web walks family (`--no-demo`) 91 steps and demo 101 steps, no console errors; screenshots 14-setup-goals and 17-setup-reminders read correctly.

**Shared files touched.** `packages/engine/lib/src/profile/gates.dart`, `docs/decisions/0003-safety-boundary.md` (part 4.1, tightening), onboarding (`setup_copy.dart`, `goal_steps.dart`, `answers_screen.dart`, `profile_state.dart`, `eating_protections_sheet.dart`), reminders (`reminder_copy.dart`, `reminders_screen.dart`), `habits/habit_screen.dart`, `tool/web_walk.mjs`, `docs/audit/prepass.md` (status on the two headings).

**Blind spots.** Native wording checked by widget tests only, not on a device. The audit probes were not re-run on the second pass (the walks cover the same steps). No Romanian: the whole setup flow is still English (prepass FSD-5); RO for the BC-1 reason and the delivery note comes with it, with a native review. Open: a declined binge-eating screen shares the "not ready yet" wording; replace it when the screen ships.

## Audit pre-pass round 2 and leftovers (2026-12-17)
The orchestrator gave phase 8 five more rows from [docs/audit/prepass.md](../audit/prepass.md) (B1, BPS-3 + B6, BC-9 banner part, BC-6, BPS-8 for the Safe screen) and three leftovers. Commits 85e03c3 (audit items) and 7efcd6f (leftovers).

**What changed**
- **B1.** `router.dart` opens `/safe` only when `safeScreenOpens` holds: the latest level-3 emergency was raised today and "I'm safe now" released the hold. With no emergency, an older one, or only a level-2 pause, the address leads to Today; while a hold stands it leads to the emergency screen, as before. So the Safe screen's claims are never made up and "Tell someone" cannot record `toldHousehold` for no event.
- **BPS-3 + B6.** The Safe screen's first row says what is really paused: "No reminders until tomorrow" only when no 0003 part 2.1 pause is on (the emergency screen quiets today, as "Not today" does); after a part 2.1 emergency (lithium during a caffeine change today) it says reminders, welcome-back messages and goals stay paused until the person turns them back on, and where (Me › Reminders › "I'm OK now", `SafetyController.endPause`). The Safe screen, the tell sheet, `householdNote` and the mail subject follow the emergency event's language, and in Romanian the person's tu/dumneavoastră setting (`safe_copy.dart`). The household note is the person's own words to someone close, so it has one Romanian form ("tu"). The Reminders screen is still English, so its names are quoted as they appear. Romanian: native review pending.
- **BC-9 (banner).** The capture reminder banner has the decided one-tap "Photo" (0012 §2 moment 2, §5), which answers the reminder and opens the photo flow. "Same as usual" is not added: the Add sheet's usuals are still mockup A's examples (`LogDemo.usuals`), so there are no real usuals to repeat. Cue and welcome-back banners are unchanged. Notification text is unchanged (generic, 0015 #7); native actions stay phase 7's.
- **BC-6.** The Reminders "why" and the setup step now say one reminder "makes opening the app in the next hour more likely (Bell 2023, a behaviour-change app, not a food one); it did not keep people using it longer." The orchestrator's wording said "an alcohol app"; the conditions build test (0015 #7: no condition word on the Reminders page, with every approach on) rejects "alcohol" there, so the stricter rule won. 0012 line 106 ("one prompt raises the near-term action", citing Bell 2023 and Klasnja 2019) is loose but not a factual misquote (the near-term action Bell measured is opening the app, Klasnja's is steps), so no correction note was added.
- **BPS-8 (Safe screen).** `safe_screen.dart` names its evidence: research/behaviour/05 S3 ("one-tap route to human help and crisis lines (Romania: 112)", a design rule; S3 is B short-term, C long-term), 0012 §1 (safety messages outside the budget) and §3 (the "Not today" day-pause behind "until tomorrow", grade C), 05 S4 for "Tell someone" (close ties, B, for weight, never forced; not about emergencies), and says no behaviour study tests a follow-up screen after an emergency.
- **Shared `BingeScreen` (with phase 6b).** `packages/engine/lib/src/profile/binge_screen.dart` holds the enum and `bingeScreenCleared`, byte-identical to the agreed text (sha256 `0a22d2e09da2824810d3c792c5846038768fe4872015220f9db5c5b29e53c4bf`). `cut_down/kinds.dart` re-exports it (so `engine.dart` needs no second export); `profile/gates.dart` imports it; `eligibility.dart` uses `bingeScreenCleared`.
- **Caffeine check-in language.** `headache_check_in.dart` opens the 112 screen with `appStopIn(id, lang)` and records a lithium shaking pause in the app's language; a Romanian app no longer gets the English 112 screen. Romanian headlines reworded: headache "O astfel de durere de cap are nevoie de un medic acum.", lithium "Confuzia, mersul nesigur sau tremurul puternic, cu smucituri, când luați litiu au nevoie de un medic acum." (native review pending).
- **BEDS-7 superseded.** research/behaviour/binge-screen.md's "Decision: BEDS-7" is struck and dated, pointing to phase 6b's reconciled decision (research/behaviour/conditions/binge-screen.md "Reconciled decision", `claude/phase-6b-conditions` de42f9f): Nouri's own three DSM-5-based questions, one gate for both phases, the BEDS-7 out on licence. Dated pointers, nothing deleted, in this file, research/behaviour/README.md, 0003 part 4.1 (nothing loosened), `gates.dart` and `profile_state.dart`. `docs/phases/phase-6-conditions.md` is phase 6's and was left alone.

**Tests.** App: `safe_screen_test.dart` (14: the router guard with no emergency, yesterday's, a level-2 pause only, the hold, today's released one; `safeScreenOpens`; pause and no-pause copy in English and Romanian formal and informal; the place it names really ends the pause; the Romanian tell sheet, note and mail subject; English emergency in a Romanian app; the note in both languages); `reminders_flow_test.dart` (Photo opens the photo flow and answers the reminder, no "Same as usual", no Photo on a welcome-back banner, the Bell 2023 "why" on the Reminders page and in setup); `cut_down_flow_test.dart` (a Romanian app's check-in emergency shows `headacheRedFlagStopRo.headline` and `EmergencyCopy.callButton('ro')`). Tests that open `/safe` now seed today's released emergency (`safeStore`). Engine: `binge_screen_test.dart` (only negative clears; the deficit block follows).

**Goldens.** `reminders_end.png` (the new "why") and `today_reminder.png` (Photo in the banner) regenerated and looked at. The Safe screen goldens did not change.

**Checks.** `dart format` 0 changed; engine analyze clean, 3627 passed; app analyze clean, 891 passed; web walks family (`--no-demo`) 91 steps, demo 101 steps and cut-down (`--no-demo --cut-down`) 91 steps, no console errors; `tool/web_walk.mjs` unchanged (no expected text changed). Screenshots 76-safe and 17-setup-reminders (demo) read correctly.

**Blind spots.** The Romanian Safe screen, the part 2.1 pause wording and the Romanian check-in emergency are checked by widget tests only: the walks' emergency is the English chest-pain demo, and no walk raises a lithium emergency or runs in Romanian. Romanian wording needs a native review. The audit probes (`tool/audit/probes/flowB/safe.mjs`, `flowB/ro.mjs`, `bps/probe6.mjs`) were not re-run. No real phone, no screen reader.

### Round 2: two independent reviews of the above (2026-12-17)
Two reviews (code and probes; a person-like walk of both web builds in Playwright) found three must/should problems with the safety follow-up, three should/nit problems with the copy and one leftover. All fixed; nothing loosens 0003 (every change keeps prompts off longer or reaches 112 sooner).

**What changed**
- **Undo after an emergency (must).** Today's notice after the emergency screen had "Undo", which brought today's reminder banner back minutes after a 112 stop and made the Safe screen's "No reminders until tomorrow" untrue. `PausedNotice` (`today_log/widgets/tell_nouri_bar.dart`) no longer takes an Undo; "Not today" keeps its Undo on `RestDayNotice`. Evidence: 0003 part 2 (the emergency pauses everything else), 0012 §3 (the day-pause).
- **The notice after a part 2.1 emergency (must).** It said "Prompts paused until tomorrow", but the 2.1 pause has no end date. With a stored `SafetyPause` the notice now says "Reminders, welcome-back messages and goals are paused after what you told Nouri. Turn them back on in Me › Reminder times and pauses › “I'm OK now”." Today is English for now (as the rest of the screen).
- **B1 across midnight (should).** `SafetyState.releasedAt` (optional in the stored JSON; older records read it as null) is set by `release()`. `safeScreenOpens` uses the day of release when it is not older than the latest emergency, else the emergency's day: an emergency raised at 23:50 and released at 00:10 opens the Safe screen. "I'm safe now" also pauses today (`todayProvider.pause()`), so "until tomorrow" holds on the day of release.
- **Thunderclap reaches 112 at once (should).** In the caffeine check-in, Continue opens as soon as the answers so far reach level 3 (`_levelThree`, the same engine call as Continue with unanswered questions counted as no). `headacheLevel` only rises with more yeses, so nothing is missed; a level-2 yes alone still waits for every question. Evidence: 0003 parts 2 and 2.4.
- **Row name in the pause copy (should).** The Safe screen now says "Me › Reminder times and pauses › “I'm OK now”" (the row's real title), and names the Me tab as the tab bar shows it in the app's language ("Me" or "Eu"), which can differ from the emergency's language.
- **binge-screen.md (should).** Summary item 5, the R5 heading and both bullets, and the "copy the wording into the private store" line are struck and dated, each pointing to phase 6b's reconciled decision (no BEDS-7, BES or QEWP-5 wording in the repo, the private store or the bundle). The screens.dart line now points to `packages/engine/lib/src/profile/binge_screen.dart`. Nothing deleted.
- **Nits.** `EmergencyCopy` says why its Romanian is always dumneavoastră (a bystander may read the screen) and is marked native review pending; the Safe screen keeps the person's form, so the switch is chosen and recorded, not accidental. The lithium shaking record in a Romanian app keeps `lithiumShakingWorseMessageRo` (native review pending). The goal_steps "why" lines are re-split to 120 columns, same words. The Reminders "why" says "a reminder" (Bell 2023 tested whether a daily prompt was sent, not one against more) and "to be tuned as Nouri learns what works" (nothing tunes the numbers per person). While the capture reminder banner shows, the header's "Not today" is hidden, so the banner's (0012 §5 lists it with the reminder's actions; §"always with a way out") is the only one and a screen reader hears it once.
- **Not taken here.** The L3.lithium first step "Stay with the person until help comes" for a first-person message is phase 4's rule text (engine safety rules) and predates this phase: handed back to phase 4, not changed on this branch.

**Tests.** `safe_screen_test.dart` +7 (21 now): released after midnight (unit and through the router at 00:10, with today paused and no Undo after), `releasedAt` kept and read back, a control evening with the 19:30 banner and one "Not today", no Undo and no banner at 19:40 after an emergency, the part 2.1 notice on Today and its row on Me, the Me tab named in an English app after a Romanian emergency; the pinned pause strings updated. `cut_down_flow_test.dart` +2: a thunderclap yes opens 112 without the other answers; a level-2 yes alone keeps Continue off. `phase6_plug_in_test.dart` +1: a Romanian app keeps the Romanian shaking message.

**Goldens.** `reminders_end.png` ("a reminder", "as Nouri learns what works") and `today_reminder.png` (no header "Not today" while the banner shows) regenerated and looked at.

**Checks.** `dart format` 0 changed; engine analyze clean, 3627 passed; app analyze clean, 901 passed; web walks family (`--no-demo`) 91 steps, demo 101 steps, cut-down (`--no-demo --cut-down`) 91 steps, no console errors. Looked at demo 79-today-paused (notice without Undo) and 17-setup-reminders.

**Shared files touched.** `app/lib/features/today_log/today_screen.dart` and `widgets/tell_nouri_bar.dart` (phases 1-2's Today), `app/lib/features/chat_me/safety_state.dart` and `emergency_screen.dart` (shared with phase 4/7's safety work: `releasedAt` is additive and optional in the stored record), `app/lib/features/onboarding/steps/goal_steps.dart` (phase 5: the same single string, re-split), `research/behaviour/binge-screen.md`.

**Blind spots.** No walk goes past midnight, raises a part 2.1 emergency, or runs the check-in in Romanian: those are widget tests only. The audit probes and the reviewers' Playwright drivers were not re-run. Romanian wording still needs a native review. No real phone, no screen reader.

## Photo action on notifications (2026-12-17)

**What.** A capture check-in notification now has three buttons: "Photo", "Later", "Not today" (in that order, 0012's order). "Photo" answers the prompt (engine `answeredPrompt`, the same path as "Later") and opens Nouri straight in the photo log flow (`/log/camera`, with the photo log reset), as the banner's "Photo" does. It is built on phase 7's answer mechanism (`NotificationAnswer`, `takeBackgroundAnswers`); "Later" and "Not today" behave exactly as before.

**Why.** 0012 section 2 moment 2 and section 5: capture prompts carry one-tap actions "Same as usual / Photo / Later / Not today" that work from the notification. The photo is rung 4 of the capture ladder (research/behaviour/02 S2, C); one tap from the notification to the camera removes the steps between the cue and the action.

**Where it is, and where not.** Only on capture check-ins (`Reminder.slot != null`). Welcome-back messages still have no buttons; the person's plan cue keeps phase 7's "Later" and "Not today" (it gets its own Apple category, `cue`, so "Photo" is not shown there). Safety and review messages are not notifications. The lock-screen text is unchanged: the title "Nouri" and the reminder's one generic line (0012 section 5, 0015 #7). The button adds no food or numbers.

**Per platform.**
- Android: an `AndroidNotificationAction` with `showsUserInterface`, so the press opens `MainActivity` (the plugin's launch intent) instead of the background receiver. The answer arrives as a foreground response, or as the launch details on a cold start. No manifest change was needed (the comment by `ActionBroadcastReceiver` says why).
- iOS and macOS: "Photo" is added to the `capture` category as a foreground action. The plan cue moved to a new `cue` category with the old two buttons. The native iPhone build is still not built.
- Windows: a toast button with launch arguments `photo:<reminder>`, using the plugin's default foreground activation.
- Linux: the same button while Nouri runs. The app moves to the camera, but the window may stay behind other windows.
- Web: no notifications; the banner's "Photo" (BC-9) is unchanged.
- Opening a route: every platform hands the press to Dart, and the app then opens `/log/camera` itself (`notificationPhotoProvider`, app.dart). No platform deep-links natively. The router's redirects still apply: an emergency hold or unfinished setup wins. When Nouri already shows a page, the camera is pushed over it, so closing the camera (or Android back) returns to that page; on a cold start it goes to the camera, and the close leads to Today.
- Never during a safety pause (0003 parts 2 and 2.1, `safetyPauseProvider`): a press that reaches the app after a pause began (a toast still in the Windows or macOS notification centre, a Linux notification, launch details) still answers its prompt, but the camera does not open. 0003 can only be tightened, so this gate is added rather than relying on the next sync withdrawing the notification.
- A "Photo" press that reaches the app more than 10 minutes late (`photoActionWindow`) still answers its prompt but does not open the camera. This could happen if a press is written down and read at a later start. Opening the camera hours later would surprise the person.
- `notificationDetailsVersion` is now 3, so check-ins scheduled before this update are set again once, with "Photo".

**Labels.** English only ("Photo"), like the rest of the notification: phase 7's buttons and the reminder copy have no Romanian. When the reminder copy gets Romanian, the labels follow, and they need a native review (pending).

**Tests** (`app/test/platform/reminder_delivery_test.dart`, 13 new or changed, 5 of them after the independent review):
- "Photo" is on capture check-ins only: never on win-back messages or the cue. The lock-screen line stays generic.
- Each platform's way of reporting the press reads the same.
- Pressed while Nouri runs: it answers the prompt and opens the photo flow, not Today, and records no rest day.
- A cold start from the launch details answers and requests the photo flow; a widget test mounts `NouriApp` and checks it ends on `CameraScreen`.
- A cold start through `takeBackgroundAnswers` does the same, also checked to end on `CameraScreen`.
- Per-platform details: on Android only "Photo" has `showsUserInterface` ("Later" and "Not today" stay background actions); a capture prompt gets the Apple `capture` category, the cue `cue`, a win-back none (`notificationDetailsFor`, `darwinCategoryFor`, visible for testing).
- During a part 2.1 safety pause a "Photo" press answers but does not open the camera (removing the gate makes it fail, checked).
- Pressed while Nouri shows another page (water): the camera opens over it and closing it returns there (with `go` instead of `push` it fails, checked).
- A press read hours later answers the prompt but does not open the camera.
- Check-ins from version 2 are set again.
- A widget test checks that the running app shows `CameraScreen` after a "Photo" press. Removing the app.dart listener makes it fail (checked).

**What waits.**
- "Same as usual" is not built. The only usuals are mockup A's examples (`LogDemo.usuals`), so there is nothing real to repeat. It waits on real usual meals learned from the person's own logs. Android shows at most three action buttons, and capture prompts already have three, so adding it needs one of the four dropped or merged on Android (for example "Later"), decided from 0012 then.
- Not checked on a device: no Android, Apple or Windows build ran a real notification. Whether Android 14+ lets the action start the activity from the notification shade is checked only against the plugin's code (it uses `PendingIntent.getActivity`, which is allowed from a notification action), not on a phone.
- Noticed, not changed: the plan cue's notification offers "Not today", but its banner does not. That is phase 7's behaviour, kept as asked.

## Binge-screen wiring (SG-21) and the date fix, 2026-12-17
On the integration base f60640b (phase 6b's three binge-eating questions merged). Commit 70773ea. Spec: research/behaviour/conditions/binge-screen.md "Reconciled decision" (gate-rule table, "Elsewhere in the engine"; same text as 34501ef). Nothing loosens 0003: every change keeps a protection on longer or adds one.

**What changed**
- **One source, read by the gates.** `SafetyGates.of(profile, today)` reads `profile.eatingScreen?.binge` itself; the `bingeScreen:` parameter, `DeficitBlock.bingeScreenMissing` and the app's `bingeScreenProvider` are gone, and `CutDownAccess.of` reads the same stored value (no `bingeScreen:` input). Mapping: **positive** → `NumbersLock.eatingAnswers`, `DeficitBlock.eatingAnswers`, GP note (`suggestGp` now uses `EatingScreen.keepsAllEatingProtections`), one reminder a day; **declined** → the same without the GP note; **not answered** (`notAvailable`: "Not now", a profile saved before the questions existed) or **no eating screen** → `NumbersLock.notScreened` and `DeficitBlock.notScreened`; **negative** clears this gate only. Compared with BC-1 this adds the numbers lock to an unanswered screen, and the numbers lock, reminders cap and GP note to a positive or declined one (0003 part 4.1, dated tightening note). Downstream, through the same gates: a caffeine goal for someone with the binge questions unanswered or declined is now counted in cups and asks why (its gate is no longer negative), and food widening is kept off while they are unanswered. Strictest wins (0003 part 7).
- **An existing user's way to answer.** The retake entry already reaches the binge questions: Me › "Your answers" › "Questions about eating" opens the whole eating step (history, SCOFF, ARFID and the three binge questions); its row says "Answered … · the last three are not answered yet" while the value is `notAvailable`. No new entry was needed. The reason copy is now true for a partly answered screen and names no condition or result: goal step and "Your answers": "Weight-loss goals are off until all the eating questions are answered (you can answer them in Me, under "Your answers")"; numbers: "Numbers stay off until all the eating questions are answered. You can answer them in Me, under "Your answers"."; the "Keep the eating protections?" sheet and toast no longer say weight-loss goals stay off "for now" (answering does bring them back). Wording: design choice, grade C (0015 decision 2 and criterion 3, every change visible with its why); no behaviour evidence exists for the wording itself.
- **Cut-down release flags** (`app/lib/features/cut_down/cut_down_flags.dart`). `bingeScreenExists = bingeQuestionsInEnglish && bingeQuestionsInRomanian` = true && false = **false** (English: phase 6b; Romanian: phase 6b is translating by the 0003 part 4.1 method; design "Release" needs both languages). `fourFourCheckInExists = false`, passed to `cutDownShippable` by name: the check-in on this tree (`chat_me/eating_check_in_state.dart`) opens only on typed signals; design rule 9 needs falling intake or weight, and nothing computes it (`CheckInInputs.intakeOrWeightFalling` and `CutDownAccess.of(fourFourAlert:)` have no caller that sets them), nor are the check-in's own questions or the deficit-advice pause built. **The family build still shows caffeine only.**
- **Date fix (phase 10's finding).** `calendarDate` read a UTC-midnight "today" as a local instant and returned the day before west of UTC (so `SafetyGates.of` could count an 18th birthday a day late). A calendar date (UTC midnight, `isCalendarDate`) is now returned as it is; a local instant, or any other UTC instant, still gives its local date. Callers in `profile/` (`gates.dart`, `Profile.resolvingBingeEatingRemoval`) go through it; `cut_down/` has no `calendarDate` caller and its `daysBetween`/`inLongFast` read the date's own fields, so no other bug there. The fix is in `dates.dart`, so every other engine caller (reminders, safety pause, approach state) gets it too; none relied on the old reading.

**Tests.** Engine 4425 passed (also under `TZ=America/Los_Angeles` and `TZ=Asia/Tokyo`): `profile_test.dart` (every gate-rule row, a null screen, a profile JSON saved before `binge` existed and an unknown stored name, negative clearing this gate only, every value × null screen never lets weight loss through unless negative, retake never relaxing, `SafetyGates.of` with a UTC-midnight date, a local instant and a UTC instant, constructed so the assertions hold in any zone); `dates_test.dart`; `binge_screen_test.dart`, `learn_test.dart`, `adaptation_test.dart`, `exhaustive_test.dart`, `cut_down/eligibility_test.dart` (eligibility reads the same stored value; caffeine with unanswered or declined), `phase6_plug_in_test.dart`, `medicines_test.dart`. App 1181 passed: `goal_and_reminder_steps_test.dart` (existing user never answered: no goal and the true reason; answering from "Your answers" brings it back; declined or positive keeps it off; a retake never relaxes), `onboarding_flow_test.dart`, cut-down tests. The test seed `demoProfile()` now answers the binge questions negative; tests about swap-first use a not-answered profile.

**Goldens.** `setup_goals.png` (the new reason line) and `cut_down_picker_all.png` (that golden's person has the binge questions unanswered, so the caffeine card now says "Counted in cups and times of day") regenerated and looked at. `setup_done.png` stays byte-identical (its profile now answers the binge questions negative, as it was drawn).

**Checks.** `dart format --line-length 120` 0 changed; engine `dart analyze --fatal-infos` clean; app `flutter analyze --fatal-infos` clean; family build and `check_private.dart --web` passed. Web walks: family (`--no-demo`) 123 steps, demo 101 steps, cut-down (`--no-demo --cut-down`) 123 steps, no console errors; `tool/web_walk.mjs` unchanged (no expected text changed: the walk answers every question "No", so "Lose body fat" is still offered). A separate Playwright probe on the family build (not committed) chose "Not now": no "Lose body fat", the new reason, numbers off; then answered the questions from "Your answers" and got "Lose body fat" back; no page errors.

**Blind spots.** Romanian copy for the new reason lines waits with the rest of setup (prepass FSD-5). No real phone or screen reader. The 3-month re-screen and the other T2 re-asks are not built.

## Open questions and next steps
1. ~~**Gate (c), NICE CKS.** Option one: allow `www.nice.org.uk` and check the levels against NICE guideline CG150 (the guideline CKS is built on), then decide in the decision record whether CG150 can stand in for CKS. Option two: someone opens CKS in a browser. Once that is done, set `headacheLevelsChecked = true` and caffeine can ship. This is a research step and needs no decision from Daniel.~~ *(Done 2026-12-17 by option one: see "Gate (c) on NICE CG150 and the caffeine release". Still open: open NICE CKS when it becomes reachable.)*
2. ~~**Build the BEDS-7 screen** in both languages, with the item text in the private store, and feed `BingeScreen` from it.~~ *(2026-12-17: superseded; the screen is phase 6b's three questions, built there, and both phases read the one shared `BingeScreen` in `packages/engine/lib/src/profile/binge_screen.dart`.)* ~~Feed `BingeScreen` from the shared screen once it merges.~~ *(done 2026-12-17, SG-21: the gates read `EatingScreen.binge`)* What still blocks the other three goals: the Romanian binge questions (phase 6b) and a 0003 4.4 check-in that opens on falling intake or weight. It touches setup, so it belongs in its own slice or in the combined audit after phases 3–8 (directions 2026-12-17).
3. **Phase 4 should review** the rules phase 8 added to its files (`L3/L2.headacheRedFlag`, `L2.pregnancyHeadache`, `L2.newHeadacheOver50`, `L2.lithiumShakingWorse`, the MAOI phrases).
4. **Make one medicine table the source.** Phase 4's `safety/medicines.dart` and phase 6's `medicine_classes.dart` still both exist. A test keeps them in agreement on lithium and MAOI names.
5. **Get a native-speaker review** of the new Romanian copy.
6. **"Same as usual" on capture notifications and the banner** waits on real usual meals (today only `LogDemo.usuals`, mockup examples). Build it on the same notification answer path as "Photo" once usuals come from the person's own logs. Android shows at most three action buttons; adding "Same as usual" needs one of the four dropped or merged on Android (for example "Later"), decided from 0012 then.

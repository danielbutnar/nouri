# Phase 8: cutting-down goals (sweets, sweet drinks, caffeine, fast food)

Branch `claude/phase-8-habits`. Report written 2026-12-17. The spec is [phase-8-habits-design.md](phase-8-habits-design.md).

## What Daniel asked for
Help with "things like sugar addiction and coffee addiction, fast food addiction". Nouri treats these as **goals anyone can choose** (fewer sweets, fewer sweet drinks, less coffee or caffeine, less fast food). They are never diagnoses. Nouri reflects the person's own words and never confirms an addiction.

## What ships, and what waits
| Goal | Built and tested | In the family build (Pages) | What it waits for |
|---|---|---|---|
| Less coffee or caffeine | yes | **no**, behind `NOURI_CUT_DOWN` | Release gate (c): NICE CKS headache red flags opened and checked. ICHD-3, NHS and SNNOOP10 are done and their fixes are built (research/behaviour/headache-check.md). |
| Fewer sweet drinks, fewer sweets, less fast food | yes | **no**, behind `NOURI_CUT_DOWN` | The binge-eating screen (BEDS-7, chosen in research/behaviour/binge-screen.md) built in both languages (0003 part 2.3), **and** the 0003 part 4.4 check-in screen (design rule 9: `cutDownShippable` also needs `fourFourCheckInExists`, false today). |

Build every goal with `--dart-define=NOURI_CUT_DOWN=caffeine,sweets,sweetDrinks,fastFood`. Without the flag, no goal, Me row or route shows; a typed `/cut-down` address shows "This goal is not in Nouri yet."

## Research (research/behaviour/)
- **[habits.md](../../research/behaviour/habits.md):** about 112 primary sources graded A/B/C. It went through two independent fact-check passes (verdict: sound after fixes). It covers:
  - caffeine: EFSA amounts and limits, taper versus stopping at once, withdrawal, sleep, pregnancy at most 200 mg, medicine interactions;
  - sugar and sugary drinks;
  - how often people eat fast food;
  - which behaviour-change techniques work;
  - what harms: forbidden lists, "detox", framing it as quitting for good, shame;
  - the "Who gets what" safety table: which form of a goal each group gets.
- **[binge-screen.md](../../research/behaviour/binge-screen.md):** the instrument for the eating-disorder gate. Decision: BEDS-7, asked and scored as published, with one Nouri tightening on the vomiting item. It was independently fact-checked against 28 PubMed references. The item text is copyrighted (Shire/Takeda), so it goes to the private store, never this repo (0002, private first).
- **[headache-check.md](../../research/behaviour/headache-check.md):** release gate (c), checking `headache.dart` against ICHD-3 8.3.1/8.3/8.2/4.4, NHS "Headaches" and SNNOOP10. The fact-checked verdict was "failed with fixes". All the fixes are built. NICE CKS could not be opened.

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
| Web build, family (no defines, `--base-href /nouri/`) + `node tool/web_walk.mjs --base /nouri/ --no-demo` | 76 steps, no console errors; no cutting-down UI shows |
| Web build, demo (`NOURI_DEMO=true`) + walk | 86 steps, no console errors |
| Web build, all goals (`NOURI_CUT_DOWN=caffeine,sweets,sweetDrinks,fastFood`) + walk `--no-demo --cut-down` | 91 steps, no console errors. Covers caffeine setup, Today card, check-in, hold, stop, and delete-all clearing the record. I looked at the screenshots: no overflow or clipping. |

An earlier browser slice also went through sweet drinks, sweets and fast food in a flag build with Playwright at 390x844: lost-control twice leads to the paused card, and the caffeine red flag leads to the emergency screen, then the safe screen. That ran as a scratch script, not as part of `web_walk.mjs`.

## 0003 changes (all pure tightenings)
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
- **NICE CKS headache red flags were never opened.** The host was added to the network allowlist, but the site refuses automated fetches (HTTP 403), and the fetch tool does not resolve it (recorded in headache-check.md). This is why caffeine stays off.
- **0003 4.4 (d) and (e) are not read in typed chat yet** (see "0003 changes"): the readers are ready; phase 4's wiring calls them.
- **No binge-eating screen and no 0003 4.4 check-in screen in the app,** so sweets, sweet drinks and fast food stay off. BEDS-7 is only chosen, not built.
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

## Open questions and next steps
1. **Gate (c), NICE CKS.** Option one: allow `www.nice.org.uk` and check the levels against NICE guideline CG150 (the guideline CKS is built on), then decide in the decision record whether CG150 can stand in for CKS. Option two: someone opens CKS in a browser. Once that is done, set `headacheLevelsChecked = true` and caffeine can ship. This is a research step and needs no decision from Daniel.
2. **Build the BEDS-7 screen** in both languages, with the item text in the private store, and feed `BingeScreen` from it. This, together with the 0003 4.4 check-in screen, unblocks the other three goals. It touches setup, so it belongs in its own slice or in the combined audit after phases 3–8 (directions 2026-12-17).
3. **Phase 4 should review** the rules phase 8 added to its files (`L3/L2.headacheRedFlag`, `L2.pregnancyHeadache`, `L2.newHeadacheOver50`, `L2.lithiumShakingWorse`, the MAOI phrases).
4. **Make one medicine table the source.** Phase 4's `safety/medicines.dart` and phase 6's `medicine_classes.dart` still both exist. A test keeps them in agreement on lithium and MAOI names.
5. **Get a native-speaker review** of the new Romanian copy.

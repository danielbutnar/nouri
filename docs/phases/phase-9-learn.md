# Phase 9: Learn (research and content)

- **Branch:** `claude/phase-9-learn` · **Date:** 2026-12-17 · **Status:** research and content done; screens wait for the regroup after phases 3–8 merge (docs/directions.md, 2026-12-17).
- **Goal (Daniel, 2026-12-17):** "an educational portal in which based on your profile you also get some summarization and also the links to the full studies". Tailored only to what the person reported, never inferred; condition topics follow the condition-approach switch (0015); 0003 only tightened.

## Done criteria and evidence
| # | Criterion | Evidence | Met |
|---|---|---|---|
| 1 | Behaviour evidence on health education and personalised information: what helps people act, what backfires (fear, overload, health anxiety, orthorexia), reading level, how to present evidence strength; every source cited | research/learn/01-what-helps-and-what-backfires.md (34 sources, rules L1–L13); research/learn/02-presenting-evidence-and-placement.md (33 sources, rules P1–P20). Each ends with a Review section: an independent auditor re-checked 30 and 23 sources against PubMed and fixed 12 errors | yes (abstracts only, see blind spots) |
| 2 | A topic catalogue mapped to existing profile fields; per topic who sees it, a 150–300 word RO and EN summary with honest evidence strength, 2–5 links, safety notes | 28 topics in packages/engine/lib/src/learn/topics.dart; sources, grades and link checks per topic in research/learn/03-topic-sources.md | yes |
| 3 | Stored as data in packages/engine with an engine test: both languages, at least one link, valid profile mapping | packages/engine/test/learn_test.dart: 251 tests, all pass, including near-miss and negative cases for every gate | yes |
| 4 | Decision record draft on where Learn lives, from the evidence, as proposals | docs/decisions/0016-learn.md (Proposed); row in docs/decisions/README.md | yes |
| 5 | Checks: dart format --line-length 120, dart analyze --fatal-infos, engine tests; merge of the integration branch | see "Checks" below | yes |

## What was built
- **Selection (packages/engine/lib/src/learn/learn.dart).** `learnShelf(LearnContext, learnTopics)` returns a "For you" list, a browsable library, whether figures may show and how study links may open. Every audience reads a field that already exists (goals, whys, activity, trains, eating pattern, fasting, pregnancy only if asked, age group, conditions under consent, the eating-disorder history answer "yes"). Rules, each tested:
  - A positive screen and "rather not say" never pick a topic (0003 part 4.1: never show the result back). Eating-problems is in everyone's library and picked "for you" only by the person's own "yes".
  - Condition topics: reported + "conditions and medicines" consent + approach active for the 0015 approach conditions; report + consent for diabetes, high blood pressure and coeliac disease. Never in anyone else's library. While no approach is enabled in a build, those topics stay hidden (a tightening: they wait with their approach for its safety rules).
  - Figures only with numbers on, no 0003 numbers lock, no safety pause, no 4.4 check-in. Study links: open; behind a "these pages use numbers" note when numbers are off by choice; publisher only when numbers are forced off or a pause or check-in is open (02 P11, a tightening).
  - Restriction topics (sugar, fast food, salt) hide during a pause or check-in and, under any eating answer, from the library too. Fasting hides in a pause or check-in and is not picked "for you" under an eating answer. The weight topic needs the loseWeight goal, no deficit block and no approach deficit pause, and is never browsable. Diabetes and high blood pressure stay during a pause on purpose (medicine and 112 lines), figures off.
  - Alcohol is adults-only (hidden at 16–17 and with an unknown age); an unknown age also locks figures and links. Under 16: nothing. A reported binge-eating disorder under consent picks the eating-problems support topic even with its approach off. Insomnia replaces sleep in "For you" (`yieldsTo`).
- **Content (topics.dart).** 28 topics. General: eating basics, protein, fibre, sugar, caffeine, fast food, alcohol, sleep, movement, salt. Profile: plant-based, fasting, pregnancy, older adults, young people, sport, weight. Support: eating problems. Conditions: binge eating, ADHD, depression, anxiety, drinking less, quitting smoking, insomnia, diabetes, high blood pressure, coeliac disease. Each has a key message, a 150–300 word summary in English, Romanian "tu" and Romanian "dumneavoastră" (0011 item 9), the fixed certainty phrase for its grade (02 Q3), one optional if-then step (01 L2), optional figures, 2–5 links with publisher, year, language and "free to read", and safety notes. Summaries contain no digits except 112, "type 1/2", B12, omega-3 and the age 18 (tested).
- **Phase 8 hooks.** Sugar, caffeine and fast food carry `NotPickedYet('phase 8 cut-down goal …')`: when phase 8's `CutDownKind` merges, replace it with an audience on that field (and keep the restriction rules).

## How the content was made and checked
1. Two research agents wrote 01 and 02; an independent auditor re-checked their key citations against PubMed (12 fixes, listed in each file's Review section).
2. Four writers (7 topics each) wrote the topics from a fixed brief; four independent reviewers re-fetched every link and checked safety, facts, grades and Romanian (fixes included overclaimed grades in fibre, fast food and plant-based; an outdated alcohol claim updated to GBD 2020; a figure misstated against EFSA; gendered Romanian adjectives).
3. A harmonisation pass added key messages, the formal register, link years and the fixed certainty phrases; four more reviewers diffed every change against the reviewed version.
4. A whole-catalogue critic resolved cross-topic conflicts (caffeine evidence in sleep vs caffeine; protein certainty; "body weight" removed from fibre; EFSA breastfeeding wording; Romanian terms: dietetician, TCC-I).
5. Lead fixes after the critic: lithium caution in salt and high blood pressure (salt changes lithium levels); salt marked restriction-adjacent; restriction topics hidden from the library under an eating answer; the alcohol topic's NHS pregnancy page, which prints a UK helpline number, replaced by NHS "Foods to avoid in pregnancy".
6. A final independent review of the code, tests and lead edits. It found no path where a screen result or an inferred signal picks a topic, but it found rules written in topic safety notes that the code did not enforce, and content faults. All were fixed and pinned by tests: fasting hidden in a pause or check-in (high); alcohol adults-only, the weight topic under an approach deficit pause, "no alcohol while breastfeeding or with liver disease" in the alcohol text, 0016 wording, the high-blood-pressure DASH figure's population and "one of the main levers", condition food topics during a pause decided on purpose (medium); unknown age locked, insomnia replacing sleep, binge-eating report picking the support topic, one English certainty heading, gender-neutral Romanian, the formal-register word cap (low). The lead's last text edits (salt, high blood pressure, alcohol, fasting, diabetes, sleep) were checked by the tests only, not by another reviewer.

## Checks
- `dart format --line-length 120` on packages/engine: clean.
- `dart analyze --fatal-infos` (packages/engine): no issues.
- `dart test` (packages/engine), after merging the integration branch: 3,053 tests, all pass (Learn: 251).
- `flutter analyze --fatal-infos` (app): no issues (the engine exports new names). App tests (`flutter test`): 669, all pass.
- The web walk was not run: no app screen changed.

## Coverage gaps (profile fields with no topic yet)
From the catalogue critic; none written in this phase.
- **Conditions:** kidney disease, heart failure, liver disease (each needs a "your care team's limits win" topic, 0003 part 7); bipolar disorder (regular rhythm; lithium and salt/fluids), autism and ARFID-type eating (safe foods valid, no pressure, no numbers), chronic pain or ME/CFS, memory problems. The approach ones should come with their wave-2 approaches (the parallel conditions wave-2 session).
- **Other answers:** Activity.active, EatingPattern.pescatarian and Why.feelingInControl pick no topic (Why.healthLater now picks fibre and movement; Why.performance picks sport) (feelingInControl must never pick a restriction topic). A short "diet limits set by your clinician" support topic is optional.

## Blind spots (not verified)
- **No fluent Romanian reader and no clinician has read the texts.** All Romanian, both registers, was written and reviewed by agents (02 P17 requires a fluent reader; 0002 requires a clinician before publication).
- **Sources read as abstracts,** not full texts, in research 01 and 02. Some hosts were blocked in this session (doi.org, BMJ, Wiley, Springer, EBI, eutils, ms.ro, climatechangecommunication.org, m-pohl.net, arxiv.org, training.cochrane.org, ec.europa.eu); claims resting on them are marked unverified in the files. No Romanian official sources could be linked because ms.ro did not resolve: every link is English.
- **The lead's last text edits** (from the final review) were checked by the tests only.
- **Safety notes are free text.** The rules that matter are now flags in code with tests, but a note could still promise something the code does not do; the regroup should read the notes against learn.dart once more.
- **Links can rot.** All were live on 2026-12-17; nothing checks them in CI.
- **No user test of the card form** (02 P20) and no screens, so nothing is "experienced as its real user would"; that waits for the regroup.
- **Decision number 0016** was free on every branch on 2026-12-17; a parallel phase could take it too, in which case the merge renumbers one.
- **"Same switch" reading.** Condition topics need the approach to be active, not just the condition reported. That is the stricter reading of Daniel's rule; the regroup may choose a separate opt-in for reading only.

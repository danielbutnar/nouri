# 0016. Learn: where it lives in the app and how it is reached

- **Status:** Proposed (2026-12-17, phase 9). Screens are confirmed at the regroup with Daniel after phases 3–8 are merged (docs/directions.md, 2026-12-17 "More work in parallel"). The content rules and the engine selection below are built and tested; nothing in the app shows Learn yet.
- **Depends on:** 0003 (safety boundary, parts 1, 2.2, 4, 5), 0011 (tabs, register), 0012 (contact caps, behaviour rules), 0014 (household), 0015 (condition switch), research/learn/01-what-helps-and-what-backfires.md ("L" rules), research/learn/02-presenting-evidence-and-placement.md ("P" rules)

## What we are deciding
Daniel (2026-12-17): "an educational portal in which based on your profile you also get some summarization and also the links to the full studies". This record proposes where Learn sits in the app, how a person reaches it, what one topic card looks like, and the rules that keep it safe. The topic catalogue itself is data in `packages/engine/lib/src/learn/topics.dart`, selected by `learnShelf()` in `learn.dart` and tested in `packages/engine/test/learn_test.dart`.

## What matters (criteria)
1. **Safety first (0003).** Learn may only tighten 0003. It never diagnoses, never becomes a symptom search, never shows numbers to someone the eating-disorder rules protect, and names no helpline but 112.
2. **Behaviour evidence (ground rule).** Knowing more changes diet only a little (01 [L31], [L32]; 02 [P29]); tailoring helps a little (A, d = 0.14; 01 [L1], 02 [P26]). So Learn supports action and must not compete with the parts that drive it (logging feedback, plans, approaches).
3. **Tailored only to what the person reported.** Never inferred (0015 decision 2); a screen result is never shown back (0003 part 4.1).
4. **Honest about evidence strength,** in the same words every time (02 P3).
5. **Small and testable** by one developer plus Claude, in both languages and both Romanian forms of address (0011 item 9).

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| Knowledge links only weakly to diet; education alone rarely changes it | 01 [L31], [L32]; 05 [40]; 02 [P29] | verified (abstracts; B/C) |
| Web-tailored health communication beats generic, a little | 01 [L1]; 02 [P26]; behaviour 05 [13] | verified (abstract; A, small) |
| Fear without efficacy adds little; efficacy matters more | 01 [L2]–[L4] | verified (abstracts; A) |
| Contradictory or overloading information lowers action | 01 [L5]–[L7] | verified (abstracts; B/C) |
| Health reading can feed health anxiety; literacy does not protect | 01 [L8], [L9]; conditions [N18], [N19] | verified (abstracts; C link, B treatment) |
| Calorie information is described as harmful by people with eating disorders; "healthy eating" content can feed orthorexia | 01 [L10]–[L14], [L17] | verified (abstracts; C) |
| A structured plain-language summary with certainty more than doubled understanding | 02 [P11] | verified (abstract; B, one RCT) |
| Without a certainty cue people assume strong evidence; honesty costs a little trust | 02 [P20], [P21] | verified (abstracts; B) |
| Verbal frequency words mislead; relative risk inflates | 02 [P17], [P18] | verified (abstracts; A) |
| Few readers open full studies; links work mainly as a trust signal | 02 [P25], [P23], [P24] | verified (abstracts; C) |
| Where an education section should sit in an app | searched 2026-12-17, none found (02 "What is not known") | unresearched: no evidence exists |
| Whether a just-in-time "Why?" beats a library | none found (02 Q7) | unresearched |
| Learn changes understanding, trust or healthy use in Nouri | none | unresearched: Nouri tests it on itself (02 P20, 01 L13) |
| Each topic summary is accurate and its links live (2026-12-17) | phase 9 writers plus independent reviewers per batch, a catalogue critic and a final code-and-content review; docs/phases/phase-9-learn.md | verified as reviewed, except the lead's last edits to salt, high blood pressure, alcohol, fasting, diabetes and sleep (made from the final review's findings, checked by the tests only); not yet read by a clinician or a Romanian-only reader |

## Options
### A. A fifth tab, "Learn"
For: easy to find. Against: 0011 chose four tabs plus Add; a tab costs prime space for something we judge few will use (02 summary item 9, a judgement: [P27] and [P28] are correlational outcome data, not usage rates); a tab invites "time in Learn" as a goal, which 05 S8 and 01 L13 reject. No evidence that a tab helps understanding. Rejected.

### B. A row in Me ("Learn" / „Învață”) with "For you" and "All topics", plus "Why?" links where advice is given
For: matches 0011's structure and platform guidance (02 Q9, P16); keeps Learn a pull, never a push (02 P14); "Why?" links put the explanation next to the advice it explains (02 P15; 04 [87]). Against: less visible; the just-in-time benefit is unproven (C). **Proposed.**

### C. Learn cards in the Today feed
For: seen daily. Against: pushes education into the place that should give feedback on the person's own logs (behaviour README, problem 1); adds contact that 0012 caps; overload backfires (01 [L5]). Rejected.

### D. Learn only inside Chat
For: answers the question the person actually asked. Against: the model speaks and the engine decides (0005); summaries must stay the reviewed text, not paraphrase. Kept as a complement: when a person asks "why" in chat, the engine may offer the matching card by its id, and the model shows it unchanged.

## Decision (proposed)
**Option B, with D as a complement.**
1. **Where.** Me › „Învață” / "Learn": a short "For you" shelf (3–6 topics) from the person's own answers, then "All topics" (02 P12, P16).
2. **Reached from.** Me; a "Why?" link from a plan step, a swap, a cut-down goal or the "How Nouri adapts to you" screen to the matching card (02 P15); Chat, when the person asks why (D). Never from a notification, never from Today's feed, no streaks, badges or quizzes (02 P14; 0012).
3. **Who sees what** (built in `learnShelf()`, tested):
   - "For you" reads only profile answers that already exist: goals, reasons ("why"), activity, sport, eating pattern, fasting, pregnancy (only if asked), age group, conditions (under consent), and the eating-disorder history answer "yes". Never logs, chat or a screen result (01 L1; 0015).
   - A positive screen and "rather not say" never pick a topic: picking "eating problems" from them would show the result back (0003 part 4.1). The eating-problems topic is in everyone's library, so finding help needs no label.
   - **Condition topics follow the condition switch** exactly: reported, consent on, and the approach active where 0015 gives one; medical conditions without an approach (diabetes, high blood pressure, coeliac disease) need report and consent. Never in anyone else's library.
   - Food-restriction-adjacent topics (sugar, fast food, salt) hide entirely, library included, while an eating answer locks numbers, and during a safety pause or a 4.4 check-in. Fasting hides during a pause or check-in and is not picked "for you" under an eating answer. The weight topic needs the goal, no 0003 deficit block and no approach deficit pause, and is never browsable. Diabetes and high blood pressure stay during a pause (they carry medicine and 112 safety lines), with figures off.
   - Alcohol is for adults only (hidden at 16–17 and with an unknown age); an unknown age also locks figures and links. The drinking-less topic ("less or none are both good goals") is hidden wherever Nouri advises no alcohol at all (`zeroAlcoholFor`: pregnancy, breastfeeding, under 18, liver disease), when trying to conceive, and with an unknown age; the alcohol approach itself is already settled the same way (`settledBySafety`). Under 16: nothing (0002 #4).
   - A reported binge-eating disorder (under consent) also picks the eating-problems support topic, even with its approach off; insomnia replaces sleep in "For you" when shown.
4. **One card** (02 P2): title → key message → summary (150–300 words, certainty in fixed words, ends with one optional "if-then" step, 01 L2) → "How sure are we?" badge with a "what this means" tap (02 P3, P4) → figures (only when allowed) → sources with publisher, year, language and "free to read" (02 P9). Both Romanian forms of address are written; "dumneavoastră" is not generated on the fly.
5. **Numbers.** Summaries and key messages carry no nutrient, calorie, weight, BMI, mg, serving or effect-size numbers (tested: no digit but 112). Figures show only with numbers on, no 0003 numbers lock, and no pause or check-in (0003 part 4; 02 P6, P7).
6. **Study links** (02 P11, a tightening): open normally; behind a "These pages use numbers" note when numbers are off by choice; publisher names only while numbers are forced off or a pause or check-in is open.
7. **Never:** fear, shame or "purity" words (01 L4, L10); lists of possible causes or "related conditions" (01 L8; 02 P19); helpline numbers other than 112 until each is phoned (0003 part 2.2); ads or sponsors (02 P10); a card that names a sensitive answer ("because of your answers in Me" instead, 02 P13); household members seeing another person's topics (0014).
8. **Measure** (01 L13; 02 P14): "opened at least once" and a one-tap "clear?" and "want to try this?"; never time in Learn. Review the form with 3–5 of Nouri's own users, including one older and one Romanian-only reader, before it ships (02 P20).

Main reason: the evidence says Learn helps a little and only when it supports action, and it can harm people with eating problems or health anxiety; a pull-only place in Me with "Why?" links next to the advice fits that, and keeps every safety rule in the engine where it is tested.

## Open for the regroup (screens only)
- The exact Me row, card layout and badge design (0011 direction A).
- Whether the Today screen mentions Learn once after setup (no evidence either way; default: no).
- Which plan, swap and approach screens get a "Why?" link first.

## Consequences
- **Easier:** every topic, rule and audience is data with tests; new topics add data, not code paths; phase 8's cut-down goals plug into the sugar, caffeine and fast-food topics by replacing `NotPickedYet` with their field.
- **Harder:** two Romanian forms per text; each topic needs re-review when its evidence changes (01 L7); a clinician and a fluent Romanian reader must read every summary before publication (0002 "AI review now; a human clinician before any publication").
- **Next:** at the regroup, confirm the place and the card; then build the Me row and card screens, the "Why?" links, the walk in `tool/web_walk.mjs`, and the reading test with Nouri's users.
- **Revisit when:** a study tests education placement or just-in-time explanations in a health app; users rarely open Learn and say it is unclear; any Learn reader shows a rise in an eating-concern or anxiety flag.

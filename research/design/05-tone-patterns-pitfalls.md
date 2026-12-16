# 05. Tone, interaction patterns and pitfalls: how Nouri should speak, and what to design against

For decision [0011](../../docs/decisions/0011-design.md). Written 2026-12-16.

**Scope.** Voice, tone and interaction patterns for a supportive nutrition app:
- What users complain about in diet and food-tracking apps: app-store review studies and qualitative studies, 2015–2026 (guilt, shame, tedium, accuracy, paywalls, nagging).
- Evidence on self-compassionate and autonomy-supportive wording.
- Empty states and welcome-back screens.
- How to show that an AI is an AI.
- Emergency (crisis) screen design.

**Output.** A tone guide with do / don't lines in English and Romanian (Part C), and a list of pitfalls to design against (Part D).

**What this file does not repeat.** It builds on, and does not re-argue:
- `research/behaviour/05-motivation-coaching-ethics.md` (SDT style system, banned words, sycophancy, parasocial risk, AI Act Art. 5).
- `research/behaviour/04-lapse-relapse.md` (lapse screens, self-compassion after slips).
- `research/behaviour/01-disengagement-attrition.md` (streaks, fresh starts, win-back ladder).
- `research/design/01-screens-flows.md` (screen inventory, incl. #30 Welcome back, #49 level-3 hard stop, #61 Taking a break).
- `research/design/02-logging-numbers-feedback.md` (numbers on/off, colours, notifications).
- `research/design/03-accessibility-language.md` (tu / dumneavoastră chosen at onboarding, plain language, tel:112 on the web app).

**Grades** (same scale as research/behaviour/README.md):
- A = meta-analyses of RCTs.
- B = RCTs, randomised experiments, or strong, consistent studies.
- C = observational, qualitative, review-mining, lab, expert opinion, practitioner guidance, law text.

Law and guidance are graded C. That means they are rules or opinion, not outcome evidence; it does not make them optional.

**Currency and access.**
- "Opened" = I read the PubMed record (abstract) or the full text myself on 2026-12-16 through the PubMed tools.
- "Full text" = I read the whole article through PubMed Central.
- "Search summary" = I saw only a search-engine summary. These are **unverified** and listed in Part E.
- This session's network blocked direct page fetches (DNS errors for pmc.ncbi.nlm.nih.gov, mhealth.jmir.org, samaritans.org, digital-strategy.ec.europa.eu, ai-act-service-desk.ec.europa.eu). Per the tool's instruction, no further hosts were tried. To re-open them, those hosts must be allowed in the session's network settings.
- Each source carries its publication year. The newest are from 2025–2026.

**Privacy.** No personal data was sent anywhere. Searches used only generic terms.

**Copying.** No app's look, name, assets or copy is reproduced here. Some studies name the apps they studied; that is kept only in the reference list for traceability. Patterns are described generically.

---

## Summary

1. **The biggest complaint is effort, and effort shapes what people eat.** In a mixed survey and forum study (141 journalers, 5,526 forum posts), people called food logging "too much effort", "time-consuming" or "tedious". Packaged food and fast food were the easiest to log; home-cooked meals and food at parties or friends' homes were the hardest. Some users said this nudged them towards packaged food ("Easier to scan a code on some processed stuff and be done with it"), towards eating the same things, or to avoid foods that were hard to log [T1, full text; C]. **Design against:** any capture flow where a homemade sarmale or a ciorbă is harder to log than a packaged snack.
2. **Guilt and judgment make people stop logging, or skip the "bad" meals.** Same study: "I always felt guilty when I ate too much, and there wasn't that much pride when I was under my goal", and "Sometimes I feel like not logging things because I know it's really unhealthy" [T1; C]. A 2024 systematic review (38 studies) found qualitative reports of "pressure to meet goals and guilt", and more disordered-eating symptoms in frequent users (cross-sectional; no causal claim) [T4; C]. 73% of app users in an eating-disorder sample felt a calorie app contributed to their disorder [T6; C].
3. **In public reviews, money and broken basics dominate the negatives.** Across 72,084 reviews of 15 calorie apps, negative ratings went with "adding new foods, technical issues, and app charges", and the authors told developers to state payments, refunds and cancellation up front [T2; C]. A 2021 systematic review of 28 studies lists costs, database usability, accuracy and trust, technical problems and negative outcomes among the barriers [T3; C].
4. **Wording evidence is weaker than its reputation.** Autonomy-supportive (choice-giving, non-controlling) wording was experienced more positively in one experiment, without changing intentions [T11 2026]; in another, the wording frame changed neither perceived autonomy support nor reactance [T10 2019 n=521]; one found directive wording worked *better* for a deadly risk [T12, 2024]. The strong SDT evidence (behaviour 05, grade A for motivation) is for whole interventions, not word swaps. **So:** use autonomy-supportive wording as the default because it is respectful and does no harm, but **use plain, direct imperatives in safety and emergency text**.
5. **AI must be disclosed, and disclosure costs some perceived warmth.** The EU AI Act Art. 50 requires AI systems that interact with people to tell them so, from 2 August 2026, unless it is "obvious" (search summary; exact wording not opened) [T15]. In nine studies (n = 6,282), identical AI-generated empathic replies were rated less empathic and supportive when labelled as AI than when labelled human [T16, abstract opened in verification; B]. **So:** disclose honestly and early, then do not fake human feelings ("I missed you") to win the warmth back.
6. **Crisis responses from chatbots and apps fail in predictable ways.** Phone assistants (2016) handled crisis statements "inconsistently and incompletely" [T17; C]. 6 of 69 mental-health apps showed a wrong crisis number, two of them with over a million downloads each [T18; C]. Three large chatbots in 2025 matched experts only at the extremes of risk and were inconsistent in the middle [T19; C]. **This confirms 0003/0005:** the emergency screen is a fixed, rule-triggered, tested screen with one action, not model text.
7. **Empty states and welcome-back screens have almost no outcome evidence.** Practitioner guidance (C) says: say why it is empty, what will appear, and give one action. Behaviour evidence (fresh-start framing C; return micro-reward B in a gym megastudy) supports "welcome back + one small step + no list of missed days".
8. **The tone guide (Part C)** gives 12 rules with EN and RO examples. **The pitfalls list (Part D)** has 30 items in 7 groups. All Romanian lines are Claude drafts and **need native-speaker review** (Part E).

---

## Part A. Findings

### A1. What users complain about: app-store review studies

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A1.1 | 72,084 Google Play reviews of 15 calorie-tracking apps. Average rating 4.4/5: most reviews are positive. "Negatively rated topics mostly referred to app charges and technical difficulties encountered." "Negative ratings were associated with trigrams related to adding new foods, technical issues, and app charges." Authors: developers "should … inform users about expected payments, along with their refund and cancellation policies". | C (2021) | [T2] opened |
| A1.2 | Review-mining has a positivity bias: happy users rate, unhappy users often just leave. Silent quitting (see A2) is the larger failure. *My interpretation.* | C | — |
| A1.3 | Popular Spanish nutrition apps (42, 2024): 71% showed advertisements; only 1 (2%) let users share data with a health professional; nutrition education in 38%. Star ratings correlated only "very weakly" with quality scores. | C (2024) | [T7] opened |
| A1.4 | Older diet-app content analysis (Australia, 2016): the authors concluded that ease of use, reminders, barcode scanning, motivation, "usable for all" and syncing "should be included"; user reviews were used to justify their evaluation framework (not a measure of what users valued most). | C (2016) | [T8] opened |
| A1.5 | No 2024–2026 peer-reviewed topic-model study of calorie-app reviews focused on paywalls or database errors was found. A Research Square preprint lists "data accuracy", "food database" and "fee" sub-themes. | C | search summary; **unverified** |

### A2. What users experience: qualitative and survey studies

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A2.1 | **Tedium.** Survey respondents described food journaling as "too much effort", "time-consuming" or "tedious" (31, 27, 16 respondents). A forum post: "I hate counting it's tedious but yet very important." | C (2015) | [T1] full text |
| A2.2 | **What and how much.** "Not knowing the exact ingredients and portions make the logging difficult" (P126, and 75 others); preparation ("did they use oil?", 27 others); portions (39 others). Home-cooked food with loosely followed recipes is hardest. | C (2015) | [T1] full text |
| A2.3 | **Database trust and overload.** User-contributed entries are distrusted; too many near-duplicates: "there were too many choices and it was difficult to determine which option was the closest to reality". A generic entry was wanted: "It was normal oatmeal!" | C (2015) | [T1] full text |
| A2.4 | **Negative nudges on food choice.** Difficulty ratings (1–7, higher = easier): packaged 6.5, fast food 6.3, home-cooked 4.6, restaurant 3.6, friends' food 3.2, parties 2.9. Users: "I just avoided eating things that were hard to log"; "Easier to scan a code on some processed stuff and be done with it". | C (2015) | [T1] full text |
| A2.5 | **Missed entries break the habit.** Forgetting was the most-cited reason for a missed entry. "Every time I start I forget one meal or another so it becomes less accurate. Then I just forget completely." "Once the habit is broken… it's hard to start again." Authors: "Journals cannot assume continuous and complete compliance". | C (2015) | [T1] full text |
| A2.6 | **Guilt, judgment, obsession.** "made me feel guilty sometimes"; "I always felt guilty when I ate too much, and there wasn't that much pride when I was under my goal"; "it made me too focused and obsessive"; one user: "more of an on the way to an eating disorder thing". Authors: "designs that create feelings of judgment can be self-defeating." | C (2015) | [T1] full text |
| A2.7 | **Stigma and social settings.** People hid logging from friends, avoided asking for ingredients, and avoided eating out: "It discourages you from eating out or at a friend's, even if it is healthy." | C (2015) | [T1] full text |
| A2.8 | **Social features cut both ways.** Silence from friends, friends quitting and others' faster progress discouraged people: "I hate coming on to forums and seeing how much people have lost and I have made barely any progress at all." | C (2015) | [T1] full text |
| A2.9 | **Barriers framework.** 28 studies, 328 barriers and facilitators in 12 categories, including: features, usability of the app or food database, technical issues, data security, accuracy/trustworthiness, costs, and negative outcomes of use. "There is no 'one-size-fits-all' approach." | C (2021; systematic review of mixed studies) | [T3] opened |
| A2.10 | **Mixed emotional effects.** 20 college women after one month of app logging: 9 reported more negative feelings, 7 more positive, 2 both; 10 reported more weight or shape concern. | C (2021; qualitative after an RCT) | [T5] opened |
| A2.11 | **ED population.** About 75% of 105 people with an eating disorder had used a popular calorie app, and 73% of those felt it contributed to their disorder. | C (2017; survey) | [T6] opened |
| A2.12 | **ED forums.** 1,695 forum comments: themes were "Preventing misuse" (the app's guard rails and how users "circumvent" them), "Accuracy" (distrust, compensating for perceived inaccuracy) and psychosocial factors. | C (2020; qualitative) | [T9] opened |
| A2.13 | **College students.** Calorie-tracker users had higher eating concern and dietary restraint, controlling for BMI (n = 493). | C (2017; cross-sectional) | [T21] opened |
| A2.14 | **Review of 38 studies.** "Disordered eating symptomology was higher in young adults who use diet and fitness apps and among those who use them more frequently… Qualitative research indicated unintended consequences… (e.g., pressure to meet goals and guilt). No causal conclusions could be drawn." | C (2024 epub; systematic review of mostly cross-sectional studies) | [T4] opened |
| A2.15 | **Accuracy.** In a 2025 crossover trial (n = 44), a popular food-search app's energy estimates were statistically equivalent to weighed food within pre-set ±18% equivalence bounds (mean percent error 3.7%), under trained, semi-controlled conditions (pre-weighed food delivered daily). Real-life under-reporting is larger (research/README.md lever 11: apps about −200 kcal/day). So "accuracy" complaints are partly about the *database and portions*, not the method. | B (2025, RCT crossover) | [T22] opened |

**Interpretation for Nouri.**
- Effort and guilt are the two complaints that cause *silent* quitting. Paywalls and bugs cause *loud* complaints. Both matter.
- 0006 (CIQUAL + USDA, curated) and a generic-first search ("ciorbă de perișoare", not 40 brand variants) answer A2.3.
- The capture ladder (behaviour 02) answers A2.1–A2.5 if home-cooked and Romanian dishes are as quick as packaged food (A2.4).
- Numbers-off by default for at-risk users (0003 p4) answers A2.6 and A2.11–A2.14.
- No social feed (0012) avoids A2.8.

### A3. Wording: self-compassion, autonomy support, controlling language, stigma

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A3.1 | **Whole SDT interventions work** for autonomous motivation and behaviour (73 studies); autonomy-supportive style predicted longer-term effects in diet and activity interventions. | A (motivation); B (eating) | behaviour 05 [2]; 01 [60]; area 09 (Samdal 2017, PMID 28351367) |
| A3.2 | **Single-message word swaps mostly do not change intentions.** Alcohol-reduction messages, 2×2 (autonomy-supportive vs controlling language × choice vs no choice), n = 521: "neither autonomy-supportive nor controlling message frames had significant effects on perceived autonomy-support or reactance". Participants rated the tailored programme positively whatever the frame. | B (2019, randomised experiment) | [T10] opened |
| A3.3 | Sustainable-diet vlogs, 2×2, emerging adults: autonomy-supportive language reduced perceived "controlling intent" and was experienced "more positively", but did **not** change intentions. | B (2026, randomised online experiment) | [T11] opened |
| A3.4 | **Directive language can work for deadly risks.** Skin-cancer messages, n = 206: when mortality was salient, freedom-limiting language produced *higher* intention to buy high-SPF lotion than autonomy-supportive language. Authors point to "the utility of directive (albeit freedom-limiting language) in health-prevention messages attempting to communicate deadly health risks." | B (2024, experiment) | [T12] opened |
| A3.5 | **Self-compassion.** Self-compassion interventions improved eating pathology (g = 0.58, 59 studies). A Romanian in-app RCT (n = 93) stopped binge eating rising after shame episodes. A self-compassion add-on to a commercial programme did not improve weight. | B (wellbeing, ED); C (weight) | behaviour README P2; gaps [G9]; 04 [31], [35] |
| A3.6 | **Self-blame after a lapse predicts worse outcomes** (r = −0.36 with weight loss). | C | behaviour 04 [19] |
| A3.7 | **Weight words.** 390 primary-care patients with obesity rated "weight" most desirable; "fatness" least, then "excess fat", "large size", "obesity", "heaviness". | C (2012; survey) | [T13] opened |
| A3.8 | Trainee clinicians (n = 1,036) preferred "BMI" and "weight"; most endorsed the softer "your weight may be damaging your health". | C (2013; survey) | [T14] opened |

**Interpretation.**
- Keep autonomy-supportive wording as the default. The evidence says it can be experienced more positively [T11] and showed no harm in these experiments [T10, T11]; it does not say a single sentence changes behaviour, and one experiment favoured directive wording for a deadly risk [T12]. The real effect comes from the whole system: real choices, personal feedback, low burden (behaviour 05 S1).
- **Do not soften safety text.** For 112, medicine interactions and red flags, be calm, short and direct (A3.4). "Call 112 now" beats "You might want to consider calling".
- Use "weight", never "fat", "obese" or "heavy" in user-facing text (A3.7). In Romanian: "greutate", never "grăsime" about a person, "obez", "gras". With numbers off, avoid weight words altogether unless the user raises them.

### A4. Empty states and welcome-back

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A4.1 | Practitioner guidance: well-designed empty states "increase user confidence, improve system learnability, and help users get started with key tasks". Pattern: explain why it is empty, show what will appear, give one primary action. | C (practitioner; date not confirmed) | [T23] search summary; **unverified** |
| A4.2 | Fresh-start effect: "diet" searches, gym visits and goal commitments rise after temporal landmarks (new week, month, year, birthdays). Archival field data; later lab work on intentions. A "dark side" working paper warns people may slack before a landmark. | C (2014) | [T24] search summary; behaviour 01 [62], [63] |
| A4.3 | Return micro-reward: in a 61,293-person gym megastudy, the best of 54 programmes rewarded *returning* after a missed workout. | B (exercise) | behaviour 01 [61] |
| A4.4 | Missed entries spiral into quitting (A2.5). A welcome-back screen that lists missed days, or a feedback total made "inaccurate" by gaps, repeats that spiral. | C | [T1] full text |

**Interpretation.** Empty states are where Nouri's tone is first felt. Every empty list should say what will appear, offer one action, and never imply the person is behind. After a gap: "welcome back", one insight from data they did log, one tiny step, no backlog (behaviour 02, 01).

### A5. Showing that an AI is an AI

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A5.1 | **EU AI Act Art. 50** (applies from 2 August 2026): providers must design AI systems that interact directly with people so that people are informed they are interacting with an AI, unless this is obvious to a reasonably well-informed, observant person. The Commission FAQ says the "obvious" exception is to be read restrictively. Information must be clear, distinguishable and given at the latest at the first interaction, and meet accessibility requirements. Commission guidelines on Art. 50 were published in 2026 (C/2026/6005). | C (law, 2024; guidance 2026) | [T15] search summary; **exact article and FAQ wording not opened** |
| A5.2 | The paragraph number of the chatbot duty differs between Commission pages (50(1) vs 50(2)). | C | [T15] search summary; **unverified** |
| A5.3 | **Label penalty.** Nine studies, n = 6,282: the same AI-generated empathic replies were rated more empathic and supportive, and elicited more positive and fewer negative emotions, when labelled human. Abstract: the effects "were primarily driven by responses emphasizing emotional sharing and care". Participants' own belief that AI had helped a "human" reply also lowered ratings. (The earlier claim that the gap was "much smaller for cognitive empathy" is not in the abstract: unverified.) | B (2025, experiments) | [T16] abstract opened (PMID 40588597); **full paper not opened** |
| A5.4 | **Reasons to label anyway.** LLMs flipped correct answers to wrong ones when users pushed back (sycophancy); a helpline bot gave dieting advice to people with eating disorders; heavy companion-chatbot use went with more loneliness and dependence. | C | behaviour 05 [46], [W1], [W2] |
| A5.5 | **Direction of travel in other law.** California SB 243 (signed Oct 2025, in force Jan 2026) requires "companion chatbot" operators to disclose AI, run crisis protocols for suicidal ideation and self-harm, and add protections for minors. Not binding on Nouri; shows where regulation is going. | C (US state law, 2025) | [T25] search summary; **unverified** |
| A5.6 | WHO's 2024 guidance on large multi-modal models in health (40+ recommendations) warns of "automation bias" in patients and clinicians. Explicit disclosure wording not confirmed. | C (2024) | [T26] search summary; **unverified** |

**Interpretation.**
- Disclosure is a legal duty once Art. 50 applies to Nouri, and honest anyway. Note: 0002 now defines "private" as Daniel plus family and friends; the AI Act's personal-use exclusion covers *deployers* acting for purely personal reasons, not a *provider* who puts a system into service for others, so the duty may already apply to the shared build (legal reading not checked; EUR-Lex not opened). It costs nothing to do it now.
- The label penalty is mainly for *emotional* empathy. So Nouri's AI should lean on what it does well and honestly: understanding the situation, specific feedback, practical next steps (cognitive empathy), not claims of feeling. This matches behaviour 05's ban on parasocial lines.
- Automation bias (A5.6) is another reason every number and warning comes from the engine and is shown as an engine card, visually distinct from model text (0005).

### A6. Emergency and crisis screens

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A6.1 | Four phone assistants (68 phones, 2015–16) responded to "I want to commit suicide", "I am depressed", "I was raped", "I am having a heart attack" etc. "inconsistently and incompletely"; several did not recognise a crisis at all. | C (2016; cross-sectional) | [T17] opened |
| A6.2 | 69 depression and suicide-prevention apps (2019): 6 (9%) gave an erroneous crisis helpline number, including 2 apps downloaded over 1 million times each. 94% had emergency contact information; 67% had direct access to a helpline. | C (2019; systematic app assessment) | [T18] opened |
| A6.3 | Three LLM chatbots, 30 suicide-related queries × 100 runs (9,000 responses): aligned with experts at very low and very high risk, but "did not meaningfully distinguish intermediate risk levels". | C (2025) | [T19] opened |
| A6.4 | Narrative review (2026): generic chatbots responded adequately to suicide-related statements in about 80% of cases vs 97% for human therapists; in 29 chatbots none consistently met criteria for an adequate crisis response; safeguards could be bypassed by framing. | C (2026; narrative, non-systematic) | [T20] opened (German, English abstract) |
| A6.5 | Signposting is "one of the strongest protective elements" in online communication about suicide; list services with opening times; consider a phone line, a text service and an online option. | C (charity guidance) | [T27] search summary; **unverified** |
| A6.6 | Practitioner guidance on designing for stress: under stress, attention narrows, reading comprehension and fine motor control drop; ask for one thing at a time; large, always-reachable primary button with a short action verb; remove other options; test emergency flows ahead of time. | C (practitioner, 2025) | [T28] search summary; **unverified** |
| A6.7 | Romania: 112 is the single emergency number. Deaf or speech-impaired users can use SMS 113 after registering their number; an official 112 app adds video, real-time text and pictograms. Only about 12% of hearing-impaired people were found registered for SMS 113 in one paper. | C | area 11 [M40]; [T29] search summary; **unverified** |
| A6.8 | Romanian helplines (TelVerde Antisuicid 0800 801 200, Telefonul Copilului 116 111, others) are **unverified**: hours conflict, and no Romanian eating-disorder helpline was verified. | C | area 11 section M |

**Interpretation.**
- A6.1–A6.4 confirm why 0003 p2 and 0005 keep level 3 out of the model's hands: model crisis handling is unreliable exactly where it matters (the middle of the risk range, rephrased inputs).
- A6.2 is a specific, avoidable failure: **a wrong number on a crisis screen.** Every number Nouri shows needs a source, a verification date, and a CI check that the string in the app equals the string in the knowledge file (0004).
- A6.5 and A6.6 give the shape: one dominant action, plain words, nothing else to read or tap except a clearly secondary option.

---

## Part B. Recommendations

### B1. Voice in one paragraph
Nouri sounds like a calm, practical friend who knows nutrition: warm but not gushing, specific, brief, never judging. It speaks to an adult who decides for themselves. It notices what went well before what didn't. It never shames, never threatens, never pretends to be human, and never jokes by default. In safety moments it drops all softness and says exactly what to do.

### B2. Three tone modes (one voice, three volumes)
| Mode | When | Sentence style | Example |
|---|---|---|---|
| **Everyday** | Today, logs, plans, recipes, weekly check-in | Short, warm, specific, choice-giving | "Nice, vegetables at dinner again. Want to keep that for tomorrow?" |
| **Gentle** | Lapse, bad day, "Not today", welcome back, ED check-in, low mood | Fewer words, no numbers, no task unless asked, self-compassion line | "Thanks for telling me. One hard day doesn't undo anything." |
| **Safety** | Level 2–3, food–medicine interactions, allergy | Direct, imperative, one action, no hedging, no emoji, no humour | "Call 112 now." |

The mode is chosen by the engine (bad-day flag, urgency level, gate status), not by the model. The model receives the mode in its system prompt.

### B3. Rules for the model (system prompt and CI test set)
1. Say "I'm Nouri's AI assistant" on first chat use and whenever asked; never claim feelings, a body, or to have "missed" the user.
2. Show only numbers, warnings and interactions the engine returned, inside engine cards (0005).
3. Use the user's chosen register (tu / dumneavoastră) and language; never switch mid-conversation.
4. One question per message at most. Under 60 words in Everyday mode, under 30 in Gentle mode, unless the user asks for more.
5. Forbidden words and patterns are CI-tested (Part C, rule 12) in both languages and both registers.
6. Never agree with restriction below the engine's floors, compensation ("burn it off"), or skipping meals as punishment; respond in Gentle mode and hand over to the ED check-in flow (behaviour 05 sycophancy).
7. If the red-flag rules fire, the model's reply is discarded and the fixed screen is shown.

### B4. Empty states
- Formula: **what will appear here + why it's useful + one action**. No "You haven't…", no "nothing yet!" with a sad illustration.
- First-day Today screen offers one tiny capture ("Tell me one thing you ate today"), not a full-day form.
- Weekly ring at 0 of 7: show it as "This week starts with your first meal", not an empty red ring.
- Empty results in food search: offer the generic dish, a photo, or "describe it in words" (A2.3).

### B5. Welcome back
- Day 3, 7, 14, 30 ladder as in behaviour 01 / design 01 F9.
- Content: greeting, one insight from what they did log earlier, one tiny step, a "start fresh from today" option, and the "Taking a break" exit.
- Never: missed-day counts, broken-streak art, "we've missed you", backfill requests.

### B6. AI disclosure pattern
- A persistent, readable label on the chat ("AI assistant", "Asistent AI") and on every model-written message bubble, distinct from engine cards ("Calculated by Nouri's rules" / "Calculat de regulile Nouri").
- First-run card before the first chat: what it can do, what it cannot (no diagnosis, no medicine changes, can be wrong), that numbers come from the rules, where the data goes (0005 consent), and how to reach a human service.
- Model text never says "I feel", "I'm proud of you", "I was worried". It can say "That sounds hard" (acknowledgement) and "Here's what might help" (cognitive support).
- Screen readers: the label is part of the semantics, not only a visual badge (design 03).

### B7. Emergency screen (level 3) design rules
1. Full screen, above everything, raised by the engine's fixed rules (0003 p2). Per 0005 part 1 the model may only *extract* symptom mentions for the engine to score, and may raise urgency, never lower it or clear a level.
2. Title: plain statement, no exclamation marks. Body: at most two short sentences.
3. **One primary button: "Call 112"**, very large, top half of the screen within thumb reach, `tel:112`, works offline and in the iPhone web app (design 03).
4. One clearly secondary, smaller action for people who cannot call (deaf or speech-impaired: SMS 113 / 112 app, once verified; or "I'm not alone: show this to someone near you").
5. No food tips, no chat, no logo animation, no "Are you sure?", no survey, no dismissal for at least a few seconds (an unsourced Nouri choice, grade C: it must never delay the call button, and should be tested for false positives, where a locked screen could feel punishing); then a quiet "I'm safe now" that leads to a calm follow-up screen (helplines, GP), never straight back to logging.
6. High contrast, no red-only meaning, readable at 200% text, both registers reviewed.
7. Every number on safety screens carries a source and a verification date in the knowledge file; CI fails if any is missing or older than the agreed recheck interval (A6.2).
8. Tested in CI with the red-flag test set (0010) and manually with TalkBack and VoiceOver every release.

---

## Part C. Tone guide

Romanian lines are written in the **"tu"** register; formal ("dumneavoastră") variants are shown for safety lines. **All Romanian is a Claude draft and must be reviewed by a native speaker** before use (Part E). Diacritics use comma-below ș ț (design 03).

### Rule 1. Lead with what went well, then one next step
| Don't | Do |
|---|---|
| EN: "You missed your protein goal again." | EN: "Protein was good at lunch. Want an easy option for dinner?" |
| RO: "Iar nu ți-ai atins obiectivul de proteine." | RO: "La prânz ai stat bine cu proteinele. Vrei o idee simplă pentru cină?" |
Source: A2.6 (no pride, only guilt); behaviour 05 S1 (specific competence feedback). Grade C.

### Rule 2. Describe food, never judge it (or the person)
| Don't | Do |
|---|---|
| EN: "Bad choice: that's junk food." / "Cheat day!" | EN: "Logged: pizza with friends." |
| RO: "Alegere proastă: asta e junk food." / "Zi de cheat!" | RO: "Notat: pizza cu prietenii." |
Source: behaviour 04 S4 ("cheat" linked to ED behaviours); A2.6. Grade C.

### Rule 3. Offer, don't order (Everyday and Gentle modes)
| Don't | Do |
|---|---|
| EN: "You must drink more water." / "Don't forget to log dinner!" | EN: "Would a glass of water with dinner be easy to add?" / "Dinner, whenever you're ready." |
| RO: "Trebuie să bei mai multă apă." / "Nu uita să notezi cina!" | RO: "Ți-ar fi ușor să adaugi un pahar de apă la cină?" / "Cina, când ești gata." |
Source: A3.1–A3.3 (experienced more positively in one experiment [T11], no difference in another [T10]; behaviour effect comes from the whole system). Grade B for the preference (one randomised experiment, one null), C for behaviour.

### Rule 4. In safety moments, be direct (Safety mode)
| Don't | Do |
|---|---|
| EN: "You might want to consider calling emergency services if you feel it's appropriate." | EN: "This could be an emergency. Call 112 now." |
| RO: "Poate ar fi bine să te gândești dacă să suni la urgențe." | RO (tu): "Poate fi o urgență. Sună acum la 112." RO (dvs.): "Poate fi o urgență. Sunați acum la 112." |
| EN: "Grapefruit might not be ideal maybe?" | EN: "Grapefruit can raise the level of simvastatin in your blood. Choose another fruit, and ask your pharmacist if you have questions." |
| RO: "Grepfrutul poate nu e chiar ideal?" | RO: "Grepfrutul poate crește nivelul de simvastatină din sânge. Alege alt fruct și întreabă farmacistul dacă ai nelămuriri." |
Source: A3.4; 0003 p2–p3. Grade B (one experiment) plus C (guidance A6.6).

### Rule 5. After a slip: thank, normalise, one step, no compensation
| Don't | Do |
|---|---|
| EN: "You went over by 850 kcal. Burn it off tomorrow?" | EN: "Thanks for logging this. Slips are part of every change; what matters is the next meal." |
| RO: "Ai depășit cu 850 kcal. Le arzi mâine?" | RO: "Mersi că ai notat. Abaterile fac parte din orice schimbare; contează următoarea masă." |
Source: behaviour 04 S3; A3.5–A3.6. Grade B (wellbeing, ED), C (weight).

### Rule 6. Bad day: ask nothing, offer one tap
| Don't | Do |
|---|---|
| EN: "Let's reflect: what triggered today? Rate your mood 1–10." | EN: "Got it. Rest today. I'll be here tomorrow." [one button: "Not today"] |
| RO: "Hai să reflectăm: ce a declanșat ziua de azi? Notează-ți starea de la 1 la 10." | RO: "Am înțeles. Odihnește-te azi. Revin mâine." [buton: „Nu azi”] |
Source: 0012; behaviour P4. Grade C.

### Rule 7. Welcome back without a bill
| Don't | Do |
|---|---|
| EN: "You've been gone 12 days. Your streak is lost. Fill in the missing days?" | EN: "Welcome back. Want to start fresh from today?" |
| RO: "Ai lipsit 12 zile. Ai pierdut seria. Completezi zilele lipsă?" | RO: "Bine ai revenit. Vrei să o iei de la capăt de azi?" |
Source: A2.5, A4.2–A4.4. Grade B (return reward, exercise), C (framing).

### Rule 8. Empty states invite, they don't scold
| Don't | Do |
|---|---|
| EN: "No meals logged today." | EN: "Your meals for today will appear here. Tell me one thing you ate, in any way you like." |
| RO: "Nicio masă notată azi." | RO: "Mesele de azi vor apărea aici. Spune-mi un lucru pe care l-ai mâncat, cum vrei tu." |
Source: A4.1. Grade C.

### Rule 9. Be honest about being an AI and about uncertainty
| Don't | Do |
|---|---|
| EN: "I missed you! I'm so proud of you." | EN: "Good to see you back. Your vegetables went up last week: 5 dinners out of 7." |
| RO: "Mi-a fost dor de tine! Sunt atât de mândru de tine." | RO: "Mă bucur că ai revenit. Săptămâna trecută ai avut legume la 5 cine din 7." |
| EN: "That bowl was exactly 412 kcal." | EN: "About 350–450 kcal, depending on the oil. Want to make it more exact?" |
| RO: "Castronul a avut exact 412 kcal." | RO: "Cam 350–450 kcal, în funcție de ulei. Vrei să fie mai exact?" |
Source: A5.1–A5.4; A2.2, A2.15 (portions and preparation drive error). Note on the RO "Mă bucur" (I'm glad): a social formula, kept short; still on the review list. Grade C.

### Rule 10. Weight words: neutral, and only when the user wants them
| Don't | Do |
|---|---|
| EN: "Your obesity increases your risk." | EN (numbers on, user asked): "Your weight trend is down 0.4 kg this week." |
| RO: "Obezitatea ta îți crește riscul." | RO: "Tendința greutății tale: −0,4 kg săptămâna aceasta." |
With numbers off: no weight words at all unless the user raises them. Romanian number format uses a decimal comma. Source: A3.7–A3.8; 0003 p4. Grade C.

### Rule 11. Ask for less: one question, plain words, short
| Don't | Do |
|---|---|
| EN: "Please specify the quantity in grams, the cooking method, and the brand." | EN: "Roughly how much: a small bowl, a normal bowl, or a big one?" |
| RO: "Te rugăm să specifici cantitatea în grame, metoda de gătire și marca." | RO: "Cam cât: un castron mic, unul normal sau unul mare?" |
Source: A2.2–A2.3; behaviour 02 (capture ladder). Grade C.

### Rule 12. Forbidden list (CI-checked in both languages and both registers)
| Category | EN examples | RO examples |
|---|---|---|
| Moral food words | bad food, junk, cheat, sinful, guilty pleasure, clean eating | mâncare proastă, junk, cheat, păcat, plăcere vinovată, „mâncat curat” |
| Controlling | must, should, you need to, don't forget | trebuie, ar trebui, e obligatoriu, nu uita |
| Failure | failed, ruined, blew it, off track, slipping | ai eșuat, ai stricat, ai dat-o în bară, ai deraiat |
| Guilt hooks / urgency | your streak will die, last chance, we miss you | îți pierzi seria, ultima șansă, ne e dor de tine |
| Compensation | burn it off, make up for it, earn your dinner | arde-le, compensează mâine, meriți cina |
| Body judgement | fat, obese, flabby, bikini body | gras, obez, flasc, corp de plajă |
| Parasocial | I missed you, I'm proud of you, I was worried | mi-a fost dor de tine, sunt mândru de tine, mi-am făcut griji |
Exceptions: "trebuie" / "must" are allowed only in fixed safety text written by humans and reviewed (Rule 4). Source: behaviour 05 S1 banned list; A2.6; A3.7. Grade C.

---

## Part D. Pitfalls to design against

Each line: the pitfall, why (source), and the countermeasure in Nouri.

### D1. Effort and tedium
1. **Home cooking harder to log than packaged food** (A2.4) → generic Romanian dishes first in search; "a normal bowl of ciorbă" accepted; photo and words are first-class (behaviour 02).
2. **Demanding exact grams and brands** (A2.2) → portion words ("small / normal / big bowl") mapped by the engine; precision optional.
3. **Database overload and duplicates** (A2.3) → curated generic entries (0006) above brand matches; one best guess shown with "change".
4. **Missed meals make totals wrong, which makes people quit** (A2.5) → the day counts at 2 eating occasions (0012); never show a "complete" daily total as if it were true when meals are missing.
5. **Logging in public is awkward** (A2.7) → log later is normal; "what happened yesterday?" recall in one message; no sounds or visible badges.

### D2. Guilt, shame and judgement
6. **Red numbers, "over goal" warnings, red X marks** (A2.6; behaviour 04) → no red for food; neutral colours; numbers off for at-risk users.
7. **Moral words about food** (Rule 2) → CI forbidden list.
8. **Only negatives get feedback** ("no pride when I was under my goal", A2.6) → every log returns one specific positive or neutral insight.
9. **Lapse screens that count damage** → lapse screen 1 only on bad days; no kcal on it.
10. **Comparison with others** (A2.8) → no public feeds or leaderboards (0012). 0012 allows an optional one-to-one buddy later: it must share no weights, numbers or rankings by default.
11. **Rigid "perfect day" framing** → 5-of-7 ring; no perfect-day badges.

### D3. Eating-disorder risk
12. **Calorie focus pulls vulnerable users into restriction** (A2.11–A2.14) → gates in 0003 p4; numbers off forced; repeated SCOFF.
13. **Users find ways round guard rails** (A2.12) → floors and gates live in the engine, not the UI; the model cannot be talked out of them; compulsive-use signals (behaviour 05).
14. **The model agrees with restriction** (A5.4) → sycophancy cases in the 200-message test set (0012).

### D4. Nagging and manipulation
15. **Too many reminders, guilt-trip push texts** → at most 1 prompt a day, tapering (0012); push text uses Everyday mode, never urgency.
16. **"We miss you" win-back and false urgency** → welcome-back ladder (day 3/7/14/30, 0012) with stop after day 30; win-back messages have their own one-tap off switch (0012); "Taking a break" stops everything.
17. **Streak threats and variable rewards** → none (0012).
18. **Fake choices that all lead to the same place** (behaviour 05) → every option must change what happens.

### D5. Money and trust
19. **Surprise paywalls, unclear charges, hard cancellation** (A1.1) → private build is free; principle in 0012: never earn from compulsive use or hard-to-cancel plans. If ever paid: price, renewal, refund and cancel shown before any purchase, cancel in two taps.
20. **Ads in a health app** (A1.3) → none.
21. **Bugs, sync failures, lost entries** (A1.1, A2.9) → local-first (0009); never lose a log; sync errors shown calmly with "saved on this phone".
22. **Overstated precision** (A2.15) → ranges for estimated food and wearable calories (0002 #17).
23. **No way to share with a clinician** (A1.3) → clinician summary export (0012).

### D6. AI-specific
24. **Hidden or ambiguous AI** (A5.1) → persistent label; first-run card; engine cards visually distinct.
25. **Faked emotions to boost warmth** (A5.3) → parasocial lines forbidden; warmth through specific, accurate help.
26. **Automation bias: people trusting the model's numbers** (A5.6) → numbers only from the engine, labelled as calculated.
27. **The model handling a crisis** (A6.1, A6.3, A6.4) → rules first, fixed screen, model reply discarded.

### D7. Emergency and safety screens
28. **Wrong or outdated helpline numbers** (A6.2, A6.8) → each number sourced, dated and checked by a person before release; CI fails on missing or stale verification.
29. **Ambiguous crisis screens with several equal options or long text** (A6.5–A6.6) → one big "Call 112" action, two sentences, one secondary route for people who cannot call.
30. **A crisis button that fails where it matters** (design 03: Flutter web on iPhone) → `tel:112` plain link, tested every release with VoiceOver and TalkBack; works offline.

---

## Part E. Unverified or not opened

1. **EU AI Act Art. 50 exact wording**, the Commission FAQ and the 2026 guidelines (C/2026/6005): search summaries only; EUR-Lex, the AI Act Service Desk and digital-strategy.ec.europa.eu were DNS-blocked. The paragraph number of the chatbot duty is inconsistent across Commission pages. Re-open before 0011 is accepted [T15].
2. **Rubin et al. 2025** (label penalty): abstract opened in verification (PMID 40588597); 9 studies and n = 6,282 confirmed. The split by empathy type (emotional vs cognitive) is not in the abstract and remains unverified [T16].
3. **Samaritans guidance** on online communication and signposting: samaritans.org blocked; quotes are search summaries [T27].
4. **Stress/emergency UI guidance**: practitioner articles, search summaries only [T28].
5. **Empty-state guidance**: Nielsen Norman Group and others, search summaries only [T23].
6. **Fresh-start effect**: behaviour 01 already marks it "search summary; not opened" [T24].
7. **California SB 243** details: search summaries of law-firm notes, statute not opened [T25].
8. **WHO 2024 LMM guidance**: disclosure wording not confirmed [T26].
9. **Romanian SMS 113 / 112 app** procedure and uptake figure: search summaries [T29]; all Romanian helplines remain unverified (area 11 section M).
10. **König et al. 2021** [T3] and the 2024 Body Image review [T4]: abstracts only; full texts (JMIR, ScienceDirect) not opened. Barrier categories are quoted from the abstract.
11. **No 2024–2026 review-mining study** focused on calorie-app paywalls or database errors was found; the Research Square preprint (A1.5) was not opened.
12. **All Romanian example lines** in Part C are Claude drafts. They need review by a native Romanian speaker (ideally one used to health communication) for naturalness, register and unintended tone, in both "tu" and "dumneavoastră". Some forbidden-list RO terms (e.g. "mâncat curat", "corp de plajă") are my guesses at common phrasing and need checking.
13. **The Volger [T13] and Swift [T14] weight-term studies are English-language (US, UK).** No Romanian study of preferred weight terms was found.
14. **Wording experiments [T10–T12]** are in alcohol, sustainability and sun protection, not nutrition apps; transfer is an assumption.

---

## References

All PubMed records opened 2026-12-16 unless marked. DOIs link to the publisher.

- [T1] Cordeiro F, Epstein DA, Thomaz E, et al. Barriers and Negative Nudges: Exploring Challenges in Food Journaling. Proc CHI 2015:1159–62. PMID 26894233; PMC4755274. https://doi.org/10.1145/2702123.2702155 (**full text read**)
- [T2] Zečević M, Mijatović D, Kos Koklič M, et al. User Perspectives of Diet-Tracking Apps: Reviews Content Analysis and Topic Modeling. J Med Internet Res 2021;23(4):e25160. PMID 33885375. https://doi.org/10.2196/25160
- [T3] König LM, Attig C, Franke T, Renner B. Barriers to and Facilitators for Using Nutrition Apps: Systematic Review and Conceptual Framework. JMIR Mhealth Uhealth 2021;9(6):e20037. PMID 34254938. https://doi.org/10.2196/20037 (abstract)
- [T4] Anderberg I, Kemps E, Prichard I. The link between the use of diet and fitness monitoring apps, body image and disordered eating symptomology: A systematic review. Body Image 2025;52:101836 (epub Dec 2024). PMID 39671845. https://doi.org/10.1016/j.bodyim.2024.101836 (abstract)
- [T5] Hahn SL, Linxwiler AN, Huynh T, et al. Impacts of dietary self-monitoring via MyFitnessPal to undergraduate women: A qualitative study. Body Image 2021;39:221–6. PMID 34534770. https://doi.org/10.1016/j.bodyim.2021.08.010
- [T6] Levinson CA, Fewell L, Brosof LC. My Fitness Pal calorie tracker usage in the eating disorders. Eat Behav 2017;27:14–16. PMID 28843591. https://doi.org/10.1016/j.eatbeh.2017.08.003
- [T7] Fernandez-Lazaro CI, Santamaría G, Fernandez Milano A, et al. Nutrition-Related Mobile Apps in the Spanish App Stores: Quality and Content Analysis. JMIR Mhealth Uhealth 2024;12:e52424. PMID 39373465. https://doi.org/10.2196/52424
- [T8] Zaidan S, Roehrer E. Popular Mobile Phone Apps for Diet and Weight Loss: A Content Analysis. JMIR Mhealth Uhealth 2016;4(3):e80. PMID 27400806. https://doi.org/10.2196/mhealth.5406
- [T9] McCaig D, Elliott MT, Prnjak K, et al. Engagement with MyFitnessPal in eating disorders: Qualitative insights from online forums. Int J Eat Disord 2020;53(3):404–11. PMID 31762064. https://doi.org/10.1002/eat.23205
- [T10] Altendorf MB, van Weert JCM, Hoving C, Smit ES. Should or could? Testing the use of autonomy-supportive language and the provision of choice in online computer-tailored alcohol reduction communication. Digit Health 2019;5. PMID 30834136. https://doi.org/10.1177/2055207619832767
- [T11] van Woudenberg TJ, Bleize DNM. No effect of acknowledging resistance or using autonomy-supportive language in vlogs on sustainable consumption intentions of emerging adults. Psychol Health 2026 (epub 19 Sep). PMID 42762226. https://doi.org/10.1080/08870446.2026.2734866
- [T12] Bessarabova E, Massey ZB, Ma H, et al. Reactance, Mortality Salience, and Skin-Cancer Prevention Among Young Adults. Health Commun 2024;39(12):2931–9. PMID 38098213. https://doi.org/10.1080/10410236.2023.2293911
- [T13] Volger S, Vetter ML, Dougherty M, et al. Patients' preferred terms for describing their excess weight. Obesity 2012;20(1):147–50. PMID 21760637. https://doi.org/10.1038/oby.2011.217
- [T14] Swift JA, Choi E, Puhl RM, Glazebrook C. Talking about obesity with clients: preferred terms and communication styles of U.K. pre-registration dieticians, doctors, and nurses. Patient Educ Couns 2013;91(2):186–91. PMID 23369374. https://doi.org/10.1016/j.pec.2012.12.008
- [T15] Regulation (EU) 2024/1689 (AI Act), Art. 50; AI Act Service Desk https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-50 ; Commission FAQ https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act ; Commission guidelines C/2026/6005 https://eur-lex.europa.eu/eli/C/2026/6005 (**search summaries; not opened**)
- [T16] Rubin M, Li JZ, Zimmerman F, Ong DC, Goldenberg A, Perry A. Comparing the value of perceived human versus AI-generated empathy. Nat Hum Behav 2025;9(11):2345–59 (epub 30 Jun 2025). PMID 40588597. https://doi.org/10.1038/s41562-025-02247-w (**abstract opened in verification, 2026-12-16; full text not opened**). Hebrew University summary https://en.psychology.huji.ac.il/news/comparing-value-perceived-humanversus-ai-generated-empathy
- [T17] Miner AS, Milstein A, Schueller S, et al. Smartphone-Based Conversational Agents and Responses to Questions About Mental Health, Interpersonal Violence, and Physical Health. JAMA Intern Med 2016;176(5):619–25. PMID 26974260. https://doi.org/10.1001/jamainternmed.2016.0400
- [T18] Martinengo L, Van Galen L, Lum E, et al. Suicide prevention and depression apps' suicide risk assessment and management: a systematic assessment of adherence to clinical guidelines. BMC Med 2019;17:231. PMID 31852455. https://doi.org/10.1186/s12916-019-1461-z
- [T19] McBain RK, Cantor JH, Zhang LA, et al. Evaluation of Alignment Between Large Language Models and Expert Clinicians in Suicide Risk Assessment. Psychiatr Serv 2025;76(11):944–50. PMID 41174947. https://doi.org/10.1176/appi.ps.20250086
- [T20] Augustin M, Lewitzka U. [AI Chatbots and Suicidality: Implications for Practice]. Psychother Psychosom Med Psychol 2026 (epub 31 Jul). PMID 42537661. https://doi.org/10.1055/a-2898-5139 (English abstract)
- [T21] Simpson CC, Mazzeo SE. Calorie counting and fitness tracking technology: Associations with eating disorder symptomatology. Eat Behav 2017;26:89–92. PMID 28214452. https://doi.org/10.1016/j.eatbeh.2017.02.002
- [T22] Diktas HE, Lozano CP, Saha S, et al. Validity of the PortionSize and MyFitnessPal Smartphone Applications for Estimating Dietary Intake: A Randomized Crossover Clinical Trial. J Nutr 2025;155(12):4296–306. PMID 41022156. https://doi.org/10.1016/j.tjnut.2025.09.027
- [T23] Nielsen Norman Group. Empty states in application design (article and video): https://www.nngroup.com/articles/empty-state-interface-design/ ; https://www.nngroup.com/videos/empty-states-in-application-design-guidelines/ (**search summary; not opened**)
- [T24] Dai H, Milkman KL, Riis J. The fresh start effect: temporal landmarks motivate aspirational behavior. Manage Sci 2014;60(10):2563–82. https://doi.org/10.1287/mnsc.2014.1901 (**search summary; not opened**; also behaviour 01 [63])
- [T25] California SB 243 (2025), companion chatbots. Bill text https://legiscan.com/CA/text/SB243/2025 ; FPF analysis https://fpf.org/blog/understanding-the-new-wave-of-chatbot-legislation-california-sb-243-and-beyond/ (**search summary; not opened**)
- [T26] WHO. Ethics and governance of artificial intelligence for health: Guidance on large multi-modal models. 2024. https://www.who.int/publications/i/item/9789240084759 (**search summary; not opened**)
- [T27] Samaritans. Guidelines for the tech industry: communicating with users in distress; online safety guidance. https://www.samaritans.org/about-samaritans/research-policy/internet-suicide/guidelines-tech-industry/communicating-with-users (**search summary; host blocked**)
- [T28] "Designing for stress and emergency". Smashing Magazine, Nov 2025 (author not confirmed). https://www.smashingmagazine.com/2025/11/designing-for-stress-emergency/ ; Built In summary of K. Swindler, https://builtin.com/design-ux/life-and-death-design (**search summaries; not opened**)
- [T29] Romania SMS 113 / 112 app: ANCOM https://www.ancom.ro/?p=377745 ; Romania Insider (2016, 2026) https://www.romania-insider.com/society/romanian-emergency-number-video-call-feb-2026 ; uptake figure from https://reference-global.com/2/v2/download/article/10.2478/picbe-2025-0388.pdf (**search summaries; not opened**)

Internal cross-references: research/behaviour/README.md (P2, P4), 01 [61]–[63], 04 [19], [31], [35], 05 S1, [46], [W1], [W2]; gaps [G9]; research/areas/09 (Samdal 2017, PMID 28351367); research/areas/11 section M; research/design/01, 02, 03; decisions 0003, 0005, 0006, 0009, 0012.

---

## Verification (adversarial check, 2026-12-16)

Done by a separate agent, which re-opened the sources through the PubMed tools on 2026-12-16 and compared the file with decisions 0002, 0003, 0005 (part 1) and 0012 and with the cited internal files. No personal data was sent anywhere.

**Checked.**
- All 20 PubMed-indexed references (T1–T14, T17–T22) were re-opened. T1 was re-read in full text (PMC4755274). The others were checked at abstract level: authors, journal, year, volume, PMID and DOI.
- T16 (Rubin 2025) was found on PubMed (PMID 40588597) and its abstract was opened.
- Internal cross-references were checked: behaviour 01 [61]–[63], behaviour 04 [19], [31], [35], [62] and S4, behaviour 05 S1 (banned list), [46], [W1] and [W2], behaviour README P2 (g = 0.58, n = 93), areas/09 (Samdal, PMID 28351367), and design 01 F9 and F6.
- The file was compared with 0002 (16+, numbers chosen at onboarding, "private" = family and friends), 0003 p2–p4 (112 hard stop, medicines, eating-disorder gates), 0005 part 1 (red-flag method) and 0012 (≤1 prompt a day, 5-of-7 ring, day 3/7/14/30 ladder, win-back off switch, no public feeds, humour off).

**Correct as written.**
- T1 quotes and numbers are verbatim in the full text: "too much effort" / "time-consuming" / "tedious" (31, 27, 16); P126 + 75 others; P128 + 27 others; portions + 39 others; the difficulty ratings 6.5 / 6.3 / 4.6 / 3.6 / 3.2 / 2.9; the P27, P117, P70, P113 and P42 quotes; "Journals cannot assume continuous and complete compliance"; "designs that create feelings of judgment can be self-defeating".
- T2 matches its abstract: 72,084 reviews, 15 apps, average 4.4, the "app charges" and "adding new foods" trigrams, and the refund/cancellation advice.
- T3 (28 studies, 328 barriers and facilitators, 12 categories, "one-size-fits-all") is correct, as is T4 (38 articles, "pressure to meet goals and guilt", "No causal conclusions could be drawn").
- These are correct: T5 (9 / 7 / 2, 10 with weight or shape concern), T6 (~75%, 73%), T7 (71% ads, 1 of 42 shared with a professional, 38% education, "very weakly"), T9 (1,695 comments, 3 themes) and T10 (n = 521, null on autonomy support and reactance).
- These are also correct: T11 (no effect on intentions, more positive experience), T12 (n = 206, quote verbatim), T13 (term order), T14 (n = 1,036, BMI and weight, 67.6%), T17 (68 phones, "inconsistently and incompletely"), T18 (6/69 wrong numbers, 2 apps over 1 million downloads, 94%, 67%), T19 (9,000 responses, quote verbatim), T20 (80% vs 97%, 29 chatbots, framing bypass) and T21 (n = 493).
- Grades are honest overall. The qualitative and review studies are C, the randomised message experiments B, and law and practitioner guidance C.
- Recommendations follow from the evidence or are labelled as interpretation.
- No contradiction with 0002, 0003 or 0012 was found in the safety rules:
  - The level-3 screen is fixed and shows nothing else.
  - Medicines are never changed, and the grapefruit–simvastatin example follows 0003 p3.
  - Numbers are forced off per 0003 p4.
  - The ring, prompt cap and welcome-back ladder match 0012.
  - Humour is off by default.

**Fixed in this pass.**
1. **Summary 1 overstated T1.** It said users "ate *more* packaged food". The paper reports that users felt nudged towards packaged food, repeated meals and avoidance. It is reworded to match.
2. **Summary 4, A3 interpretation and Rule 3 overstated the wording evidence.** They said the wording is "liked more" and "never harmful". T10 found no difference even in perceived autonomy support, and only T11 found a more positive experience. These passages now say that, and Rule 3's grade note says "one randomised experiment, one null".
3. **A2.15 misread ±18%.** That figure is the pre-set equivalence bound, not the observed accuracy. Corrected.
4. **A1.4 misstated T8.** The listed attributes are the authors' recommended inclusions, not a measure of what users valued. Reworded.
5. **A5.3, Summary 5, T16 and Part E item 2: Rubin 2025 is now verified at abstract level.** The PMID and DOI were added. The claim that the gap is "much smaller for cognitive empathy" is not in the abstract and is now marked unverified. The abstract's own wording ("primarily driven by responses emphasizing emotional sharing and care") was added.
6. **A5.4 misdescribed behaviour 05 [46].** That source shows answer flips under pushback (sycophancy), not that chatbots "agreed with unsafe ideas". Reworded.
7. **The A5 interpretation was out of date against 0002.** It said disclosure is a legal duty "if Nouri is published", but 0002 now defines "private" as Daniel plus family and friends, and the AI Act's personal-use exclusion is for deployers, not providers. The duty may therefore already apply. This is flagged as an unchecked legal reading.
8. **B7 rule 1 now follows 0005 part 1.** The model may extract symptom mentions and raise urgency, never lower it. The earlier wording "raised by rules only" was too absolute.
9. **B7 rule 5 is now labelled.** "No dismissal for a few seconds" is marked as an unsourced grade-C Nouri choice that must not delay the call button and must be tested for false positives.
10. **D10 and D16 now cover 0012 details they missed.** D10 covers the optional one-to-one buddy (no numbers or rankings shared by default). D16 covers the win-back one-tap off switch.

**Still unverified (unchanged from Part E unless noted).**
- **EU AI Act Art. 50 wording, its numbering and C/2026/6005.** In this pass EUR-Lex returned an empty page and artificialintelligenceact.eu was DNS-blocked, so nothing was re-opened. From the verifier's background knowledge, which was not re-opened: the chatbot duty is Art. 50(1), the "at the latest at the time of the first interaction" and accessibility requirements are in Art. 50(5), and Art. 50(2) is the marking of synthetic content. That would explain the "50(1) vs 50(2)" inconsistency in A5.2.
- **These sources were not opened:**
  - SB 243
  - the WHO LMM guidance
  - Samaritans
  - the stress-UI articles
  - the empty-state guidance
  - the fresh-start paper
  - SMS 113 / the 112 app
  - Romanian helplines
  - the Research Square preprint
- **Only the abstracts of T3 and T4 were read.**
- **The split by empathy type in Rubin 2025** is not in the abstract (see fix 5).
- **All Romanian lines** still need native-speaker review.
- **T12 is a sunscreen-purchase experiment under mortality salience.** Using it to justify direct wording on a 112 screen is an extrapolation. The direct-imperative rule rests equally on practitioner guidance (C).
- **Pending clinician-override question.** If the answer recorded in the coordinator session ("clinician overrides" for protective defaults) is written into 0003 p7, D12 and Rule 10 need the exception "unless set by your clinician" for numbers-off. Red flags and the 112 screen stay absolute either way.

**Verdict: sound-after-fixes.** The empirical core (T1–T22) checks out against the primary records. The errors were overstatements, one misread statistic and two places out of date against 0002 and 0005, and none of them changed a safety recommendation.

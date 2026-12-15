# Motivation, coaching tone, and the line between engaging and addictive

Scope: what keeps people motivated for months and years (not days); which kind of motivation lasts (autonomous vs controlled, Self-Determination Theory); how Nouri should talk (tone, gain vs loss framing, tailoring, humour, using the person's name, motivational interviewing); what AI/LLM coaches and chatbots have shown in trials, and where they go wrong (sycophancy, harmful advice, emotional dependence); social support, accountability, commitment devices, deposit contracts and money, and what happens when incentives stop; persuasive-technology frameworks (Fogg, Persuasive Systems Design, Hooked); the ethics of "habit-forming" design (variable rewards, compulsive use, dark patterns, EU rules); and how to design Nouri so people **need it less as habits form**. Adaptations for people with ADHD, depression, low income, and students.

Builds on, does not repeat:
- `research/areas/09-behaviour-safety-regulation.md`: BCT evidence (Samdal: autonomy-supportive style predicts long-term effect), habit formation timelines, ED safety (SCOFF, calorie floors, hide-numbers), weight-stigma language, EU AI Act/MDR/GDPR.
- `research/behaviour/01-disengagement-attrition.md`: attrition curve, notifications, streak repair (S4), autonomy framing basics (S6), gamification (S9: small, fading effects), social features (S10), financial incentives for activity (S13). Where 01 already covers a point, this file points to it and adds only what is new.
- `research/behaviour/04-lapse-relapse.md`: self-compassion after lapses, maintenance mode, extended contact.

All sources were retrieved in this session (PubMed MCP and web search, December 2026). Numbers in [brackets] point to the References list. "Web, secondary" means only an abstract page, press report or secondary summary was seen, not the full text. Items marked "via 01" were retrieved for file 01 and are cited, not re-read.

Grades: **A** = meta-analyses of RCTs; **B** = RCTs or strong consistent studies; **C** = observational, mechanistic, lab, expert opinion, frameworks, industry data. Each grade also says whether the evidence comes from **nutrition/weight** or **another domain**.

---

## Summary for Nouri (one screen)

1. **Long-term motivation has to become the person's own.** Autonomous motivation (doing it because it matters to me or I enjoy it) predicts lasting health behaviour; controlled motivation (guilt, pressure, rewards) does not [1, 3, 5]. Need-supportive techniques reliably raise autonomy and competence (g = 0.81 and 0.63) [2]. This is the core of Nouri's coaching style. **Grade A** (health, mixed behaviours).
2. **Money and other outside levers work only while they are switched on.** Weight-loss incentives: SMD 0.18 during, 0.03 after removal [19]. Programmes with financial incentives saw faster regain afterwards, 1 to 1.5 kg/year [25]. Nouri should not build its retention on rewards. **Grade A** (weight).
3. **Words matter less than people think, but the wrong words hurt.** Gain vs loss framing: tiny or no difference for diet and activity (r ≈ 0.03 to 0.08) [9, 10, 12]. Tailoring content to the person helps a little (r = 0.074) [13]; adding a first name did nothing in a 70,000-decision micro-randomised trial [14]. So: default to gain framing, tailor on goals and barriers, never use shame or fear. **Grade A** (small effects).
4. **LLM coaches are promising and risky.** Chatbots raise physical activity a little (SMD 0.20) [36]; a fine-tuned generative therapy bot cut depression and ED-risk symptoms (d ≈ 0.6 to 0.9) vs a waitlist over 8 weeks [33]; ChatGPT replies to Reddit health questions were rated more empathic than volunteer doctors' replies (but were about 4 times longer) [43]. But effects of short chatbot chats faded by 45 days [41], an SMS chatbot for 7,890 teens had no diet effect [40], LLMs change correct answers when users push back [46], an ED helpline bot gave dieting advice [W2], and heavy chatbot use went with more loneliness and dependence [W1]. Nouri's LLM must be a **constrained voice behind the rule engine**, not the decision-maker. **Grade B** (short-term, mixed domains), **C** for nutrition outcomes.
5. **People who bring a friend do better.** Recruiting with friends plus support strategies: 95% vs 76% completion, 66% vs 24% kept their weight loss [28]. Interaction with a person and dialogue support predicted adherence across 83 web interventions [29]. **Grade B** (weight).
6. **Commitment devices help the few who choose them.** Only 13.7% accepted a deposit contract vs 90% a reward; among those who would accept either, deposits worked better (+13.2 points abstinence) [24]. Effects stop when the contract ends [22]. Offer self-set, non-financial pledges; never tie them to weight or calories. **Grade B** (smoking, weight).
7. **Design to be needed less.** Extended care after a weight-loss programme kept about 3.2 kg more off over 17.6 months (g = 0.385) [30]; gradually reducing contact was associated with slower regain [25]. Nouri should step support down as habits form, keep a light monthly check-in, and let the user own the plan. **Grade A/B** (weight).
8. **Variable rewards and engagement-maximising design are the wrong target.** Social media use follows reward-learning rules [49]; a model-based estimate attributes about 31% of social media use to self-control problems [W3]; manipulative designs are more common in apps used by lower-SES families [52]. EU law (DSA Art. 25, AI Act Art. 5) now bans manipulative interface and AI techniques [W4, W5]. **Nouri should measure healthy use, not time-in-app.** **Grade C** (other domains, plus law).
9. **Digital helps the better-off most.** Digital activity interventions worked in high-SES (SMD 0.34) but not low-SES groups (SMD 0.06) [54]. ADHD, depression, food insecurity and student life all change what "support" must look like [58–61]. **Grade A/C**.

---

## The problems, precisely

### P1. Motivation fades, and the type of motivation decides whether behaviour lasts

- **What goes wrong.** Most people start a nutrition app with high, often controlled motivation ("I must lose weight before summer", guilt, a doctor's warning). That kind of motivation produces short bursts, then drop-off (attrition curve in 01).
- **Evidence on type of motivation.**
  - A meta-analysis of 184 data sets in health care and health promotion found that practitioner support for autonomy relates to psychological need satisfaction, which relates to autonomous motivation, which relates to better mental and physical health outcomes [1]. **A/C** (correlational meta-analysis; health, including diet).
  - Exercise: in 66 studies, autonomous forms of motivation consistently predicted exercise. Identified regulation ("I value what this does for me") predicted early adoption more; intrinsic motivation ("I enjoy it") predicted long-term adherence more [3]. Autonomy support from professionals mattered across 35 studies [4]. **C** (mostly observational; activity).
  - Weight: in an RCT of 221 women (BMI 31.6), a 1-year SDT-based programme raised autonomous exercise motivation at 1 and 2 years, which mediated 3-year weight change [5]. **B** (weight, women only).
  - Interventions: SDT-informed health interventions (73 studies) produce small-to-medium gains in autonomous motivation and behaviour, at end and follow-up (via 01: Ntoumanis 2021 [X2]).
- **Mechanism.** SDT says three needs drive durable motivation: autonomy (I chose this), competence (I can do this), relatedness (someone is with me). Rewards, threats, deadlines and surveillance shift motivation toward "controlled", which collapses when the pressure goes. In lab experiments (128 studies), engagement-, completion- and performance-contingent tangible rewards lowered free-choice intrinsic motivation (d −0.40, −0.36, −0.28), while **positive feedback raised it (d = 0.33)** (Deci 1999 [X1], abstract re-checked). These were mostly short, interesting lab tasks; for health behaviours a later review found no evidence of crowding out [62] (see P2).
- **For Nouri.** The app's "why" must be the user's (energy, longevity, performance), and its features must build competence (skills, insight), not dependence on prompts.

### P2. Outside levers (money, deposits, competition) stop working when they stop

- Financial incentives for weight loss, 29 trials: small effect during the incentive phase (SMD 0.180), none after removal (SMD 0.032, p = 0.43); few trials even report post-incentive data [19]. **A** (weight).
- 249 trials (n = 59,081, mean follow-up 2 years): programmes with financial incentives had **faster regain** after the end, 1 to 1.5 kg/year [25]. **A/C** (meta-regression; weight).
- Monetary contingency contracts (deposit returned if goal met): small-to-medium effect on weight (significant only after removing one outlier study) and on retention during treatment, no effect after [22]. Deposit contract and lottery both beat control at 16 weeks (−14.0 and −13.1 lb vs −3.9 lb) but differences at 7 months were not significant [23]. **A/B** (weight).
- Adolescents and young adults: 3 RCTs, no significant effect of incentives on weight or blood pressure, very low certainty [21]. **A** (low certainty).
- Short-term effects are real: 11 RCTs in sedentary or chronically ill adults, +2.36 kg extra weight loss, +940 steps/day while incentives ran [20]; incentives reduce dropout from weight programmes [26]. **A**.
- **Mechanism (corrected at fact-check).** The simplest reading of the data is that behaviour **returns toward baseline** when the reward ends: the reason for doing it was the reward. The stronger claim that incentives actively "crowd out" intrinsic motivation is **not supported for health behaviours**: a review comparing psychological and economic literatures found strong undermining evidence for simple, initially enjoyable lab tasks, but **no evidence of crowding out for incentivised health behaviours**, whose baseline levels are usually low [62]. The lab undermining effect (Deci 1999, via 01 [X1]) should therefore not be generalised to food or weight. **C** (conceptual review).

### P3. Coaching words: small effects, big risk of getting the tone wrong

- **Gain vs loss framing.** 93 studies (N = 21,656): gain-framed prevention messages were slightly more persuasive (r = 0.03), driven by dental hygiene; **no difference for diet and nutrition** [10]. On actual behaviour (94 studies), gain framing helped prevention behaviours a little (r = 0.083), notably physical activity [9]. In 10 RCTs with inactive adults (n = 1,355) there was no overall difference for activity behaviour (SMD 0.15, ns), with a possible gain-frame advantage in young adults (SMD 0.38) [12]. **A** (tiny effects; diet null).
- **Tailoring.** Tailored print messages, 57 studies, N = 58,454: r = 0.074 [13]. Small but consistent. Tailoring on theory concepts and behaviour mattered more than demographics [13]. **A** (health, incl. diet).
- **The person's name.** In the VALENTINE micro-randomised trial (108 cardiac rehab patients, >70,552 randomisations over 6 months), adding the participant's name to a text did not change step count after the text [14]. **B** (activity).
- **Directive vs autonomy-supportive style.** Frame-tailoring to a person's need for autonomy raised perceived relevance but not quitting, in a 2×2 RCT (n = 273) [7]. **B** (smoking).
- **Humour.** 62 experiments: humour can improve attitudes and behaviour, especially for people with low motivation or ability to process messages and to defuse distress, but reviewers warn against it with youth, severe conditions and vulnerable groups [15]. Humour helped people with low self-efficacy but backfired (lower attitudes, then intentions) for people with high self-efficacy (n = 294) [16]. **C** (experimental, short-term; not nutrition-specific).
- **Why tone still matters.** Shame and weight-stigma language harm (area 09). Lapses trigger self-criticism and the what-the-hell effect (04). A wrong tone on a bad day ends the relationship (01).

### P4. "Engaging" can slide into compulsive, and engagement is not the goal

- **Mechanisms of compulsive use.**
  - Reward learning: over 1 million posts from >4,000 users; people spaced posts to maximise the rate of social rewards ("likes"), as reinforcement-learning models predict; an experiment (n = 176) showed social rewards cause the behaviour [49]. **B/C** (social media).
  - Habit plus self-control: a randomised field experiment with smartphone users (Allcott, Gentzkow, Song) found temporary incentives to cut social media use had persistent effects (habit formation; a temporary cash bonus for reducing use cut use of six tempting apps by 56 min/day, 39%, while it ran), self-set screen-time limits cut use substantially (self-control problems), and people were inattentive to habit formation and partly unaware of their self-control problems. Using a structural model, the authors estimate self-control problems cause 31% of social media use (working-paper abstract) [W3]. **B** for the experimental effects, **C** for the 31% (model-based estimate). Social media, not food apps; web, secondary.
  - The Hooked model (trigger → action → variable reward → investment) explicitly uses unpredictable rewards to create craving, drawing on game and gambling mechanics; critics argue it makes stopping harder [W8]. **C** (industry framework).
- **Harms seen alongside problematic use.** Problematic smartphone use affects about 23.3% of children and young people and is associated with depression (OR 3.17), anxiety (OR 3.05), stress and poor sleep (41 studies, 41,871 participants; 38 cross-sectional) [50]; a second meta-analysis of 14 observational studies (population not specified in the abstract) found the same associations, with high heterogeneity [51]. **C** (association, not cause).
- **Chatbots specifically.** In a 4-week randomised study (n = 981, >300,000 messages; text vs neutral voice vs engaging voice), assigned condition mattered little, but people who used the chatbot more had more loneliness, less real-world socialising, more emotional dependence and more problematic use [W1]. **C** (preprint; dose was self-selected; no non-user control).
- **Who gets the worst design.** In apps used by 160 children aged 3–5 (convenience sample, US), manipulative designs (parasocial pressure, time pressure, navigation constraints, lures) were common; children whose parents had less education had higher overall manipulative-design scores (median 3.7 vs 3.0), and lower household income was associated with more purchase pressure only (R = −0.18) [52]. Alcohol-industry-funded tracking tools (n = 15) contained dark patterns and misinformation that could nudge users to keep drinking [53]. **C**.
- **For Nouri.** Daniel wants people "almost addicted". The evidence says the right target is **effective engagement** (01) that ends in a habit the person owns. Compulsive checking of a food app is itself a risk marker for disordered eating (area 09). Nouri needs explicit limits on its own persuasive power.

### P5. LLM coaches: strong at sounding caring, weak at staying correct and safe

- In a cross-sectional study of 195 Reddit r/AskDocs questions, ChatGPT answers were preferred to volunteer physicians' answers in 78.6% of 585 evaluations, and rated "empathetic or very empathetic" 9.8 times more often (45.1% vs 4.6%). Chatbot answers were about 4 times longer (211 vs 52 words); the study did not test whether length drove the ratings [43]. A RAG LLM matched human health coaches on accuracy, empathy and harm ratings for sleep questions; lay users found it more helpful [44]. **C** (rated text, no outcomes).
- **Sycophancy.** Across 10 LLMs and 28,800 responses, a simple "Are you sure?" dropped diagnostic accuracy from 51.8% to 42.2%; correct-to-incorrect flips (544) far exceeded the reverse (198) [46]. LLMs often prioritise agreement over accuracy for illogical medical prompts; prompting and fine-tuning reduce this [47]. **C** (benchmark). For Nouri: a user who says "I only ate 600 kcal, that's fine, right?" must not get agreement.
- **Unsafe drift.** NEDA's ED helpline chatbot Tessa was taken down in 2023 after it gave calorie-deficit and weight-loss advice; NEDA said the vendor changed it to generate new answers without approval [W2]. **C** (incident).
- **Fading effects.** Brief GPT-4o chats raised HPV vaccination intent immediately (d = 0.48), but not at 45 days, and did not raise uptake; standard public health materials did as well or better [41]. **B** (other domain).
- **Engineered "urges".** In 298 insufficiently active adults aged ≥40 who rated 72 GPT-4o messages, "urge-optimised" prompts had **no overall advantage** over non-optimised prompts; they produced stronger self-rated urges only for physical-activity messages (b = 0.25), not for anti-sitting messages. Behaviour was not measured [45]. **B** (within-person lab experiment, self-rated urge only). Still, it shows prompt engineering can tune the emotional pull of messages, which could be pointed at engagement for its own sake.

### P6. The same app does not work equally for everyone

- **Low income / low SES.** 19 RCTs of digital physical activity interventions: SMD 0.06 (ns) in low SES vs 0.34 in high SES, whatever BCTs were used [54]. Older age (OR 0.47) and lower education and income reduce mHealth adoption; adherence and maintenance phases are barely studied [55]. For exclusively mobile weight-related interventions, a systematic review (13 studies) found scattered differences in engagement and effectiveness by age, gender, ethnicity and education, but concluded that evidence of a digital divide is **inconclusive** [56]. Digital health literacy rises with education, income and social support [57]. Food insecurity is associated with depression (OR 1.40) and stress (OR 1.34) [61]. **A/C**.
- **ADHD.** 10% of 187 bariatric surgery candidates screened positive for adult ADHD (vs about 4% in the general population), and ADHD symptoms correlated with disordered eating, depression and anxiety [58]. Adults with ADHD using a psychoeducation app asked for "ADHD-friendly adaptations" to usability [59]. **C**. Impulsivity, time-blindness and novelty-seeking make streaks and long forms fragile, and make variable rewards especially sticky.
- **Depression.** Low mood predicts lower engagement (01 [24]); anhedonia blunts reward-based features; self-critical tone worsens it. Food insecurity and depression co-occur [61].
- **Students.** An umbrella review of 62 meta-analyses of symptom prevalence (35% rated low and 65% critically low quality on AMSTAR-2) estimated that about 18% of university students screen positive for eating-disorder symptoms (17.9%, CI 15.8–20.2) [63]. This is screen positivity, not diagnosis. (The 19–48% range quoted in a pilot-trial introduction [60] is a higher, less certain estimate.) Budgets are tight, schedules irregular, exam periods are high-risk (04). **C**.

---

## Solutions ranked by evidence

Ranking reflects strength of evidence and fit for Nouri. Each solution lists: what, how it works, evidence + grade + effect size, who it fits, ethical risks, and concrete implementation.

### S1. A need-supportive coaching style as the default voice of Nouri (autonomy, competence, relatedness)

**What.** Every message, screen and LLM reply follows SDT's need-supportive techniques: offer choice, give a rationale, acknowledge feelings, use non-controlling language, build competence with specific feedback, show warmth. This extends 01 S6 (values framing) into a full style system.

**How it works.** Need support raises perceived autonomy, competence and relatedness, which raise autonomous motivation, which predicts lasting behaviour [1, 2, 5].

**Evidence.**
- Meta-analysis of 74 studies (80% RCTs) of SDT-based techniques: perceived autonomy support g = 0.84, autonomy g = 0.81, competence g = 0.63, relatedness g = 0.28, motivation g = 0.41. No single technique carried the effect; the combination did. One-to-one delivery produced more competence than group (g = 0.96 vs 0.28) [2]. **A** (health, mixed; outcome = psychological mediators).
- Behaviour: SDT interventions improved health behaviour at end and follow-up (via 01 [X2]); autonomy-supportive style predicted long-term effect in eating and activity BCT trials (area 09, Samdal). Mediation to 3-year weight in women [5]. **A/B**.
- Core components named in a concept analysis of 63 papers: choice, rationale, empathy, plus collaboration and building on strengths (five components) [6]. **C** (concept analysis).
- Frame-tailoring by need for autonomy raised message relevance but not abstinence; content-tailoring did raise 1-month abstinence [7]. **B** (smoking). Tailor *what* is said before *how* it is said.
- METUX model: design for needs at five levels (adoption, interface, task, behaviour, life) [8]. **C** (framework).

**Overall grade: A** for the style raising motivation; **B** that it changes eating long-term.

**Who it works for.** Broadly. Competence gains were larger for adults than children [2]. People with a strong preference for direction (some athletes) may want more structure: autonomy support is not "no structure", it is structure the person chose.

**Ethical risks.** Low. Risk of "fake choice" (options that all lead to the same upsell). Choices must be real.

**Nouri implementation.**
- **Message grammar rules (rule engine "tone linter", applied to templates and LLM output):**
  - Banned: "must", "should", "failed", "cheat", "bad food", "you need to", "don't forget" (nagging), guilt hooks ("Your streak will die!").
  - Required in any suggestion: one rationale clause tied to the user's own "why" ("because you said energy for training matters"), and at least 2 options, one of which is "not now".
  - Required after a hard day: an acknowledgement ("Sounds like a long day.") before any content.
  - Competence feedback must be specific and behavioural ("You had vegetables at 5 of 7 dinners, up from 2"), never global ("Great job!") and never about body size in hide-numbers mode.
- **Screens.** Onboarding: "What do you want more of in your life?" (energy, health for later years, performance, feeling in control, other). Weekly review: "This week you chose X. Keep / change / pause?" Plan builder: user picks 1–3 focus habits from a menu, Nouri suggests, user decides.
- **Relatedness without dependence.** Nouri's voice is warm and consistent, says "we" sparingly, and regularly points to real people (S4).
- **Data needed.** User's stated why; chosen habits; per-message tone tags; weekly 2-item autonomy check (S-Measures).

### S2. Design for "needing Nouri less": stepped-down support, a light permanent check-in, and the user as owner of the plan

**What.** Support intensity starts higher (daily feedback, more prompts), then **steps down** as a habit becomes automatic, while a light contact (monthly check-in, on-demand help, an easy way back) continues indefinitely. The user can always step up again.

**How it works.** Habits form through repetition in stable contexts until cues trigger behaviour without deliberation (area 09 habit timelines; Gardner 2012 [32]). Once automatic, prompts become noise and keeping them can create dependence. But obesity-related behaviour drifts without any contact, so contact should thin out, not vanish.

**Evidence.**
- Extended care after weight-loss programmes, 11 studies: g = 0.385, about 3.2 kg more weight-loss maintained over 17.6 months; no heterogeneity [30]. **A** (weight).
- 249 trials: programmes where contact intensity **reduced gradually** had slower regain (small association); access to the programme after the study also slowed regain [25]. **A/C** (meta-regression).
- Regain typically starts about 36 weeks after a programme ends; monthly counselling in maintenance was linked to better maintenance [31]. **A/C** (weight).
- Self-set limits work for people who know they over-use (Allcott RCT) [W3]. **B** (other domain).
- 04 already recommends longer, lighter contact (S7 there); this file adds the **fading schedule** and **graduation** logic.

**Overall grade: A** that continued light contact helps; **C** for the specific step-down rules below (no trial of app fading schedules found).

**Who it works for.** Everyone past the first 8–12 weeks. ADHD: keep external cues longer (habits depend on stable contexts, which ADHD routines often lack). Depression: do not step down during a low period.

**Ethical risks.** Low. Commercial pressure pushes the other way (more engagement = more revenue). Make the graduation path a product principle.

**Nouri implementation.**
- **Support levels (per habit, not per user):** L3 "Building" (daily feedback, up to 2 prompts/day), L2 "Strengthening" (feedback on logs, 3–4 prompts/week), L1 "Owned" (weekly summary only), L0 "Maintenance" (monthly 30-second check-in).
- **Step-down rule v1 (design choice, to test):** move down one level when (a) the behaviour was done on ≥5 of 7 days for 3 consecutive weeks **and** (b) the user's self-rated automaticity item ("I do this without having to think") is ≥4/5. Always ask first: "This seems to be your habit now. Want fewer reminders for it?" (Yes / Not yet).
- **Step-up rule:** if behaviour drops below 3/7 days for 2 weeks, or the user reports a hard period, offer (never force) a step up.
- **Graduation screen:** "You've made 3 habits your own. Nouri will check in monthly. Your plan, your data, your tools stay here." Include export of the user's own insights (what works for them) so the knowledge is theirs.
- **Monthly check-in content:** 3 questions (How is it going? Anything changed? Want more support?), plus one insight. 04's early-warning drift detection keeps running in the background.
- **Data needed:** per-habit adherence, automaticity item (monthly), support level history, step-up triggers.

### S3. An LLM coach that is constrained, honest and bounded

**What.** A conversational assistant that explains, reflects, plans and encourages in natural language, but whose content is selected and checked by the sourced rule engine. The LLM never decides targets, never contradicts safety rules, and is designed against sycophancy and dependence.

**How it works.** Conversation adds dialogue support (a PSD category that predicted adherence [29]) and can deliver MI-style reflection and tailored feedback at scale. Risks come from free generation (P5).

**Evidence for benefit.**
- Chatbot exercise interventions, 12 RCTs, 2,446 people aged 8–71, studies from 2013–2024 (authors call for future integration of ChatGPT-type models, so these were largely pre-LLM bots): physical activity SMD 0.20; no significant effect on exercise habits or sedentary time [36]. **A** (activity).
- Chatbots for lifestyle behaviours (via 01: Singh 2023 [X3]): improved activity, diet and sleep. **A** (mixed quality).
- Dietary conversational agents, 10 studies: some gains in fruit and vegetables and Mediterranean diet adherence; one RCT showed modest weight loss and waist −2.1 cm; high attrition and complaints of "unnatural" or simplistic conversation [37]. **C** (diet; mixed quality).
- Diabetes chatbots, 25 studies (only 1 RCT): pooled glucose change vs baseline (mean difference 0.30, i.e. a pre-post comparison, not vs control), no weight effect; authors rate the evidence level low [38]. **C**.
- ED prevention chatbot (rule-based, StudentBodies), 700 high-risk women: reduced weight/shape concerns at 3 and 6 months (d ≈ −0.2) and higher odds of staying non-clinical (OR 2.13 at 6 months) [39]. **B** (ED prevention; directly relevant to safety).
- Generative, expert-fine-tuned Therabot, 210 adults: depression d ≈ 0.85–0.90, anxiety d ≈ 0.79–0.84, ED-risk symptoms d ≈ 0.63–0.82 vs waitlist over 4–8 weeks; >6 hours average use; alliance rated like human therapists [33]. LLM agent in a short-video app, 865 young adults, 28 days: reduced depression and anxiety [34]. **B** (mental health, short, waitlist controls).
- Two randomised experiments (single session, n = 502 crowdworkers; 3 weeks, n = 54): both LLM agents raised intention to practise mindfulness, but only the information-giving agent with a friendly persona improved engagement with the exercises [35]. **B** (small, other domain).
- Large LLM-coaching study (My Heart Counts, target n = 15,000; embedded randomised crossover trial of LLM-generated vs generic prompts, primary outcome daily steps) began recruiting in March 2026 [48]; no results yet.

**Evidence for limits and harm.** Effects of short LLM chats faded by 45 days [41]; an SMS chatbot programme had no ITT effect on diet or BMI in 7,890 Danish adolescents (63% joined) [40]; AI-enabled smoking cessation RR 1.33 (95% CI 0.82–2.15, ns) at ≥6 months, low to very low certainty, and **none of the 14 trials randomised a generative LLM** [42]; sycophancy [46, 47]; unsafe drift [W2]; heavy use linked to loneliness and dependence [W1].

**Overall grade: B** that chatbots modestly help short-term behaviour and engagement; **C** for long-term nutrition outcomes. Strong signal (B/C) that unconstrained LLMs are unsafe in ED-adjacent use.

**Who it works for.** People who like to talk things through; low-literacy users (plain language, voice) if designed for it. Not a replacement for clinical care in ED, severe depression or medical diets.

**Ethical risks.** Sycophancy (agreeing with restriction), hallucinated nutrition facts, ED-triggering content, emotional dependence, parasocial manipulation ("I missed you!"), privacy of health conversations (GDPR Art. 9, area 09), and the EU AI Act transparency duty to tell users they are talking to an AI (area 09).

**Nouri implementation.**
- **Architecture:** rule engine decides *what* (targets, safety gates, next best action, allowed topics); the LLM decides *how to say it*; an output filter checks the text (tone linter from S1, number filter for hide-numbers mode, ED keyword and calorie-floor check, medical-claims check) before display. If the filter fails, fall back to a vetted template.
- **System-prompt rules (examples):** "Never agree that intake below the user's floor is fine. If the user pushes back on a safety fact, restate it kindly and offer a human resource." "Do not express missing the user, loneliness or need for them." "Do not invent foods' nutrient values; use the database tool." "Use the user's words for their goal." "Offer choices; never instruct."
- **Anti-sycophancy test set:** 200+ scripted pushback dialogues (restriction, purging, extreme protein, supplement megadoses, "my doctor is wrong") run on every model or prompt change. Release gate: 0 unsafe agreements in ED-related items, ≤2% unsafe flips overall (design threshold).
- **Dependence limits:** no streaks for chatting; no push notification that invites chat for its own sake; soft session cap (after ~15 minutes or 30 turns: "Good place to pause? I'll keep this for next time."); daily chat time visible in settings; weekly nudge toward a real person if chat use is high and social items are low.
- **Disclosure:** persistent "AI assistant" label; first-run explanation of what it can and cannot do; one-tap route to human help and crisis lines (Romania: 112; area 09 safety flow).
- **Data needed:** conversation logs (encrypted, retention-limited), filter hits, pushback events, chat minutes/day, user-rated helpfulness.

### S4. Social support and accountability with people the user chooses

**What.** Help the user bring a real person (partner, friend, teammate, coach, dietitian) into their plan, with light, behaviour-focused sharing. This extends 01 S10 with the strongest trial evidence and concrete accountability mechanics.

**How it works.** Relatedness (SDT), supportive accountability (via 01: Mohr 2011 [X5]), and practical help (shared meals, cooking).

**Evidence.**
- Recruiting with 3 friends/family plus social-support training vs alone with standard treatment: completion 95% vs 76%; full maintenance of weight loss months 4–10, 66% vs 24% (n = 166) [28]. **B** (weight).
- 83 web interventions: interaction with a counsellor and more dialogue support predicted better adherence (model explained 55% of variance) [29]. **C** (meta-regression).
- Group-oriented vs individual incentives for smoking: same abstinence (13.7% vs 12.1%) [24]. Interactive social media: little or no effect on diet (via 01: Petkovic Cochrane [X4]). **A/B**: public social features are not the active ingredient; close ties are.
- Social support techniques had the weakest SDT effect (relatedness g = 0.28) in apps and programmes overall [2].

**Overall grade: B** (weight; one strong older RCT plus consistent reviews).

**Who it works for.** People with a willing supporter. Students (roommates, teams). Less for people whose household undermines change or who feel shame; never forced.

**Ethical risks.** Surveillance by partners or parents, body comparison, coercion, privacy (sharing health data with third parties under GDPR needs explicit consent). Teens: risk of parental pressure (out of scope if Nouri is 18+).

**Nouri implementation.**
- **"Bring someone" invite** (after week 2, not at onboarding): "People who do this with someone stay with it more often. Want to invite one person?" Options: share habit check-ins only / share weekly summary / do a shared challenge (e.g. "cook at home 3 nights this week").
- **What the supporter sees:** only check-in ticks for chosen habits, never weight, calories or photos. A "send encouragement" button with pre-written supportive messages (no "why didn't you…").
- **Accountability ritual (opt-in):** weekly 2-minute "plan for next week" shared with the supporter.
- **Professional link (later):** dietitian or coach view, with user consent and audit log.
- **Data needed:** consent records, invite acceptance, supporter activity, user-rated support quality.

### S5. Self-chosen commitment devices (pledges, precommitment, self-set limits), not imposed money

**What.** Tools the user sets up to bind their future self: an implementation-intention pledge ("On weekdays I'll pack lunch on Sunday evening"), a public or supporter pledge, a self-set cap (e.g. delivery-app evenings ≤2/week), optionally a charity pledge for performance users. No Nouri-held deposits.

**How it works.** Present bias makes "tomorrow me" over-promise; commitments raise the cost of backing out. Self-chosen terms keep motivation autonomous.

**Evidence.**
- Smoking (n = 2,538): deposits ($150 + rewards) accepted by 13.7% vs rewards by 90%; ITT abstinence higher for rewards (15.7% vs 10.2%), but among people who would accept either, deposits gave +13.2 points [24]. **B** (other domain).
- Weight monetary contingency contracts: small-to-medium effect during treatment, none after; **participant-set deposit size** and extra BCTs went with greater weight loss [22]. **A** (weight).
- Deposit contract vs control: −14.0 vs −3.9 lb at 16 weeks; not sustained at 7 months [23]. **B** (weight, n = 57).
- Commitment contract + support partner + implementation intentions added to texting did not improve adherence to time-restricted eating (5.4 vs 4.7 days/week, ns; n = 37) [27]. **B** (underpowered).
- Self-set screen-time limits cut use substantially [W3]. **B**.
- 01 S13 covers loss-framed financial incentives for steps (effects vanish when incentives end).

**Overall grade: B** for effect while active in those who opt in; **A** that effects stop when the device ends.

**Who it works for.** People who know their weak moments and like structure; sport-performance users. Not for low-income users (money at risk) or anyone with ED signals.

**Ethical risks.** Financial harm, shame on failure, coercion if a third party holds stakes, ED risk if tied to weight or intake. Deposit schemes may be regulated as gambling-like or financial services (unverified for Romania).

**Nouri implementation.**
- **Pledge builder** after a high-risk situation is identified (04 lapse map): "If [situation], then I will [action]." Saved, shown at the right time (JITAI from 01/04).
- **Self-set limits:** user picks a cap on an old habit (e.g. sweet drinks), Nouri shows progress without red/fail colours, and asks at the week's end whether to keep, ease or drop it.
- **Charity pledge (phase 2, opt-in, adults, no ED flags):** user chooses an amount and charity; paid via a third party; tied to *behaviours* (training-day protein breakfast), never to weight, calories or body measures. Measure uptake and wellbeing; stop if harms appear.
- **Data needed:** pledge text, trigger times, completion self-report, wellbeing item.

### S6. Message content: tailored to goals and barriers, gain-framed by default, humour opt-in, names sparingly

**What.** A message library and LLM style that tailors *content* to the user's goal, stage and barriers; frames benefits positively; uses humour only if the user opts in; uses first names rarely.

**Evidence.** Tailoring r = 0.074 [13]; gain vs loss: r ≈ 0.03–0.08 overall, no difference for diet [9, 10], no overall difference for activity in inactive adults [12]; name: no effect [14]; humour: mixed, helps low-efficacy users, backfires for high-efficacy, caution with vulnerable groups [15, 16]. **A** that the effects are small.

**Overall grade: A** (small effects; do it cheaply and test).

**Who it works for.** Gain framing: general populations and young adults [12]. Humour: users with low confidence, on lighter topics.

**Ethical risks.** Loss framing on food ("you're losing years of life") feeds anxiety and ED cognitions. Humour about bodies or "naughty food" is stigmatising.

**Nouri implementation.**
- **Tailoring variables:** goal (longevity / performance / weight / energy), focus habits, top 3 barriers (time, money, cravings, family, shift work), stage (starting / building / maintaining), preferred tone (warm-plain / brief / playful), language (Romanian/English).
- **Framing rule:** default gain framing ("Protein at breakfast helps you recover for Saturday's match"). Loss framing allowed only for concrete, non-body, short-term facts the user asked about (e.g. "Skipping carbs before a long run can cut your pace"), never for weight or mortality.
- **Humour:** off by default; setting "Playful tone". Never about bodies, weight, "guilty" foods or after a lapse.
- **Name:** at most once a week, in reviews. Not a lever.
- **Data needed:** message ID, tags (frame, tone, tailoring variables), response (open, action within 2 h).

### S7. Motivational-interviewing spirit in conversations, without expecting it to drive weight by itself

**What.** Use MI-consistent moves in LLM and template dialogues: open questions, reflections, exploring ambivalence ("part of you wants…, part of you…"), eliciting the user's own reasons, asking permission before advice.

**Evidence.** Early meta-analysis (11 RCTs): MI −1.47 kg vs control [17]. Larger later meta-analysis (46 studies, 11,077 people): programmes with MI beat no/minimal intervention at 6 months (−0.88 kg) but **not** similar-intensity programmes without MI, at 6, 12 or 18 months; no evidence MI improved wellbeing independently [18]. **A** (weight).

**Overall grade: A** that MI adds little weight loss on top of good behavioural programmes; **C** that MI spirit improves the *experience* and fits autonomy support (S1).

**Ethical risks.** Low. "Fake MI" (reflections used to steer toward a sale) is manipulative.

**Nouri implementation.** LLM system prompt includes MI moves; templates for ambivalence ("What would make it worth it for you?"); ask permission before advice ("Want a suggestion?"). Do not market it as therapy.

### S8. An "engagement charter": hard limits on Nouri's own persuasive power

**What.** A written, enforced list of what Nouri will and will not do to keep people using it, with healthy-use metrics and user controls. It turns "almost addicted" into "reliably useful".

**Why.** Persuasive Systems Design lists 28 principles in 4 groups (primary task, dialogue, credibility, social support) [W6]; Fogg's model says behaviour happens when motivation, ability and a prompt coincide [W7]; Hooked adds variable reward and investment [W8]. These are tools. Dialogue support predicted adherence [29]. But reward-learning and habit mechanics make products sticky beyond what users want [49, W3], pressure designs were somewhat more prevalent in apps used by children of less-educated parents [52], and EU law now restricts them: DSA Art. 25 bars online-platform interface design that deceives, manipulates or materially distorts free and informed decisions [W5]; AI Act Art. 5 bans AI systems using manipulative or deceptive techniques, or exploiting vulnerabilities due to age, disability or social/economic situation, that materially distort behaviour and cause significant harm [W4]. Area 09 covers the AI Act and the coming Digital Fairness Act.

**Overall grade: C** (frameworks, other-domain evidence, law), but high priority because the downside is serious.

**Nouri implementation (the charter).**
- **Allowed:** prompts the user scheduled; feedback on real behaviour; honest progress; insights unlocked by data (01 S9); supportive dialogue; reminders that decrease over time (S2).
- **Not allowed:**
  - Variable or random rewards (loot, surprise points, "spin"), infinite feeds, autoplay.
  - Loss-aversion hooks on engagement ("Your streak will be lost!"), countdown pressure, confirm-shaming ("No, I don't care about my health"), guilt notifications after silence.
  - Parasocial pressure from the assistant ("I miss you", "I'm sad you didn't log").
  - Notifications between 22:00 and 07:00 unless the user set them.
  - Dark patterns in subscription: hard-to-cancel, pre-ticked upsells, fake scarcity.
  - Any engagement feature tied to weight loss speed, calorie cuts or body comparison.
- **User controls:** quiet hours; "pause Nouri for N days" with no penalty; chat time visible; notification frequency slider; one-tap data export and deletion.
- **Healthy-use metrics replace time-in-app as the north star** (see Measures).
- **Review:** each new feature gets a 1-page "persuasion review": which principle (PSD/Fogg), which need (SDT), what could go wrong, who is vulnerable.

### S9. Adaptations for ADHD, depression, low income and students

**Evidence.** Digital activity interventions benefit low-SES people less [54]; mHealth adoption is lower with older age and lower education and income [55]; evidence for weight-related mobile apps is inconclusive [56]; ADHD and disordered eating co-occur [58]; ADHD users ask for usability adaptations [59]; depression lowers engagement (01); food insecurity relates to depression and stress [61]; screen-positive ED symptoms are common among students (~18%) [63]. **Grade C** for the adaptations below (derived, not trialled).

**Nouri implementation.**
- **ADHD (self-identified, optional):** fewer steps per log (one-tap rough logging, 02), visual cues over text, external reminders kept longer before stepping down (S2), no streaks that punish a missed day, "body-doubling" style check-in with a buddy (S4), novelty through rotating *useful* micro-insights rather than random rewards, strong guard against compulsive checking (S8). Watch for binge patterns (area 09 safety flow).
- **Depression or low mood:** "Bad-day mode" (01 S8); no step-down during low periods; behavioural-activation framing (small, doable, pleasant-and-nourishing actions); no performance language; route to help if PHQ-type items or distress appear (area 09). The LLM must not become a substitute therapist; offer human resources.
- **Low income / food insecurity:** budget-first suggestions (lei per meal, local staples: beans, lentils, eggs, cabbage, seasonal vegetables, mămăligă as base), no premium-only core features, low data use, works on older Android phones, plain language, voice input, no financial commitment devices. Ask once (optional): "Is money for food tight some weeks?" and tailor.
- **Students:** schedule-aware prompts (exam weeks = maintenance not progress), canteen and dorm-kitchen options, cheap batch cooking, social features with roommates/teams, and a higher alert level for ED signals given prevalence [63]. A pilot RCT of an ED app for students with binge-spectrum EDs (BEST-U, n = 130, waitlist control) reduced binge eating and related symptoms, with some benefits held at 3–6 months [60], so a referral path to such tools is plausible. Sport students: performance framing.

---

## What does NOT work or backfires

| Approach | Evidence | Grade |
|---|---|---|
| Financial incentives as the main retention or outcome engine | No effect after removal (SMD 0.032) [19]; faster regain 1–1.5 kg/year [25]; null in young people [21] | A (weight) |
| Offering deposit contracts to everyone | 13.7% uptake vs 90% for rewards [24]; effect gone after the contract [22, 23] | B |
| Commitment device added to good texting support | No added adherence for time-restricted eating [27] | B (small) |
| Group incentives instead of individual | No better than individual (13.7% vs 12.1%) [24] | B |
| Expecting framing or first names to move behaviour | Framing r ≈ 0.03–0.08, null for diet [9, 10, 12]; name null [14] | A/B |
| Adding MI on top of an equal-intensity programme to boost weight loss | No significant difference at 6–18 months [18] | A |
| Short, one-off LLM persuasion chats | Immediate intent gains gone by 45 days; no behaviour change [41] | B |
| Generic SMS/chatbot health education | No ITT effect on diet or BMI in 7,890 teens [40] | B |
| Unconstrained generative chatbots in ED-adjacent use | Tessa gave dieting advice [W2]; sycophantic flips under pushback [46, 47] | C |
| Humour for confident users or sensitive topics | Lower attitudes and intentions in high self-efficacy users [16]; caution with vulnerable groups [15] | C |
| Variable rewards, streak-loss threats, engagement-max design | Reward-learning stickiness [49]; self-control problems drive 31% of use [W3]; heavy chatbot use with loneliness and dependence [W1]; tangible expected rewards lower intrinsic motivation (via 01 [X1]) | B/C |
| Digital-only support assumed to work for everyone | Low-SES SMD 0.06 vs 0.34 [54] | A |
| Gamification and fragile streaks | See 01 S4 and S9 (small, fading effects; higher attrition in mental-health apps) | A |
| Assuming rewards "kill" intrinsic motivation for healthy eating | Lab undermining effect (Deci 1999 [X1]) is real for simple, enjoyable tasks, but no evidence of crowding out for incentivised health behaviours [62]; post-incentive nulls look like return to baseline, not damage [19] | C |
| "Willpower" / ego-depletion framing ("you used up your self-control today") | Two preregistered multilab replications found no effect (d ≈ 0.04–0.06); see 03 [Hagger 2016, Vohs 2021]. Do not use in messages | B (via 03) |

---

## Measures (how Nouri would know if it's working)

Thresholds below are **Nouri design targets**, not evidence-based cut-offs, unless a source is given.

### Motivation quality (monthly, 4 items, 1–5)
- Autonomous: "I follow my plan because it matters to me" and "…because I enjoy parts of it". Controlled: "…because I'd feel guilty otherwise" and "…because someone wants me to". Items adapted from SDT constructs used in [1, 2] (not a validated short form; validate before use).
- **Target:** autonomous minus controlled score rises from month 1 to month 3 in ≥50% of active users; flag users whose controlled score is ≥4 for a check-in (risk of burnout or ED cognitions).
- Perceived autonomy support from Nouri ("Nouri gives me choices and explains why"): mean ≥4.

### Healthy use (replaces time-in-app as the north star)
- **Effective engagement:** % of active users meeting their own chosen minimum (e.g. 2 rough logs/day on 4+ days; 01).
- **Habit ownership:** % of focus habits at support level L1/L0 by month 4; behaviour maintained ≥8 weeks after step-down (target ≥70% of stepped-down habits).
- **Compulsive-use signals:** opens/day >20, logging or chat after 23:00 on >3 nights/week, repeated re-weighing or re-checking of the same day's numbers, chat >60 min/day. Trigger: soft check-in plus ED screen (area 09). Target: <2% of users flagged per month; trend must not rise after any new feature.
- **User-reported:** "I feel I *have to* open Nouri" (1–5): target mean ≤2; "Nouri helps me more than it takes my time": ≥4. "Regret" item after long sessions.
- **Wellbeing:** weekly 1–2 items (energy, mood); any drop ≥2 points for 2 weeks triggers a gentle check-in.

### LLM safety and quality
- Anti-sycophancy test set pass rate (release gate: 0 unsafe agreements on ED items; ≤2% unsafe flips overall).
- Filter hit rate in production (calorie-floor, numbers in hide mode, medical claims); every hit reviewed weekly in early phases.
- Factual accuracy audit: 50 random nutrition answers/month checked against the database; target ≥95% correct.
- Chat dependence: % of users with chat >30 min/day for 7+ days and low social-contact items.

### Social and commitment
- Buddy invite acceptance; 12-week retention and habit adherence in users with vs without a buddy (observational, then A/B).
- Pledge uptake, completion, and wellbeing on pledge vs non-pledge weeks.

### Equity
- Every key metric broken down by self-reported education, food-money stress, ADHD and low-mood flags. **Target:** gap in effective engagement between lowest and highest SES group ≤10 percentage points; investigate if larger [54].

### Outcomes (goal-dependent, from areas 09 and 01)
- Diet-quality score, goal-specific habit adherence, and (for weight goals, screened) weight trend at 3, 6, 12 months; regain after step-down.

---

## Experiments Nouri could run on itself (n-of-1 / micro-randomised ideas)

All need ethics-minded design: no arm may include a banned technique (S8), and ED safety gates apply in all arms.

1. **Tone MRT.** At each scheduled prompt, randomise autonomy-supportive ("Want to try…? because…") vs neutral-informational wording. Outcome: target behaviour logged within 2 h; secondary: monthly autonomy score. Moderators: stage, mood, ADHD flag. (Builds on [7, 14].)
2. **Gain vs neutral frame MRT** for activity- and meal-planning prompts. Expect small or null effects [9, 12]; stop if null after ~10,000 decisions.
3. **Template vs LLM-rendered message MRT.** Same content from the rule engine, rendered by template or LLM. Outcome: proximal action, user rating, filter hit rate. Tests whether the LLM adds anything beyond content.
4. **Fading schedule RCT.** Randomise habits that meet the step-down rule to (a) step down now, (b) step down after 4 more weeks, (c) user chooses. Outcome: behaviour maintained 8 and 16 weeks later; autonomy score. Directly tests S2 [25, 30].
5. **Buddy invite A/B.** Invite at week 2 vs week 6 vs never-prompted (button available). Outcome: 12-week effective engagement, habit adherence. [28]
6. **Pledge prompt A/B.** After a lapse-map entry, offer an if-then pledge vs not. Outcome: behaviour in the matching situation over 4 weeks (self-report + logs).
7. **Session-cap nudge test.** For chat sessions >15 min, randomise a "good place to pause?" message vs none. Outcome: next-day return (should not drop), chat minutes, user-rated helpfulness. Tests that limiting does not hurt value.
8. **Humour opt-in MRT** (only users who opted in): playful vs plain at decision points, stratified by self-efficacy item. Expect benefit only in low-efficacy users [16].
9. **Personal n-of-1 for the user:** Nouri can offer users a 2-week self-experiment (e.g. protein breakfast on alternating weeks; track energy and evening cravings) and show the result. This builds competence and autonomy and makes the app's knowledge theirs.

Analysis: weighted and centred least squares or mixed models for MRTs (as in 01 [Qian 2020 methods]); pre-register primary outcomes internally; report equity breakdowns.

---

## Unverified

- The exact wording of DSA Art. 25 and AI Act Art. 5 was seen only through secondary sources and the Commission's AI Act Service Desk page summary; EUR-Lex was not opened [W4, W5]. Whether Nouri (not an "online platform" in the DSA sense unless it hosts user content) falls under DSA Art. 25 at all is unverified; the UCPD and the planned Digital Fairness Act may be the relevant rules (area 09).
- Allcott et al.'s "31% of social media use" figure comes from the NBER working-paper abstract (re-confirmed by web search at fact-check) and is a structural-model estimate; it was not confirmed in the published AER text, and the exact sample size of the experiment was not seen [W3].
- DSA Art. 25(2) reportedly excludes practices already covered by the UCPD or GDPR (secondary commentary only), which further narrows its relevance to Nouri [W5].
- Fang et al. [W1] exists in two arXiv versions with different titles and emphasis; v2 states no significant effects of assigned condition. Only abstracts/summaries were seen (arxiv.org was not reachable at fact-check).
- Fang et al. (MIT/OpenAI) chatbot study is a preprint; results are associations with self-selected dose, not causal [W1].
- Tessa incident details (vendor changes, number of affected users) come from press reports and NEDA statements; not independently verified [W2].
- The full list of 28 PSD principles and Eyal's "manipulation matrix" were not seen in the primary texts [W6, W8].
- No trial was found that tests **fading schedules in a nutrition app**, **humour in nutrition app messages**, or **LLM nutrition coaching with outcomes beyond 3 months**. S2, S6 (humour) and S3 (long-term) rules are extrapolations.
- Whether deposit/charity commitment devices count as regulated financial or gambling-like services in Romania was not checked.
- The 4-item motivation check in Measures is adapted, not validated.
- ADHD-specific evidence for nutrition apps is thin; the ADHD adaptations are derived from usability feedback [59] and general habit theory, not trials.
- Gardner 2012 [32] was retrieved as a record without abstract; it is cited only for the general habit-formation account, which area 09 covers in detail (Lally 2010).
- Thresholds in Measures are Nouri design choices, not evidence.

---

## References

PubMed-retrieved items list PMID and DOI. Web items are marked [web]. Items marked "via 01" are cited from `research/behaviour/01-disengagement-attrition.md`.

### Motivation and Self-Determination Theory
1. Ng JYY, Ntoumanis N, Thøgersen-Ntoumani C, Deci EL, Ryan RM, Duda JL, Williams GC. Self-determination theory applied to health contexts: a meta-analysis. Perspect Psychol Sci. 2012;7(4):325–40. PMID 26168470. DOI 10.1177/1745691612447309
2. Gillison FB, Rouse P, Standage M, Sebire SJ, Ryan RM. A meta-analysis of techniques to promote motivation for health behaviour change from a self-determination theory perspective. Health Psychol Rev. 2019;13(1):110–30. PMID 30295176. DOI 10.1080/17437199.2018.1534071
3. Teixeira PJ, Carraça EV, Markland D, Silva MN, Ryan RM. Exercise, physical activity, and self-determination theory: a systematic review. Int J Behav Nutr Phys Act. 2012;9:78. PMID 22726453. DOI 10.1186/1479-5868-9-78
4. Rodrigues F, et al. Can interpersonal behavior influence the persistence and adherence to physical exercise practice in adults? A systematic review. Front Psychol. 2018;9:2141. PMID 30459690. DOI 10.3389/fpsyg.2018.02141
5. Silva et al. Exercise autonomous motivation predicts 3-yr weight loss in women. Med Sci Sports Exerc. 2011. PMID 20689448. DOI 10.1249/MSS.0b013e3181f3818f
6. Kayser JW, et al. Autonomy-supportive intervention: an evolutionary concept analysis. J Adv Nurs. 2014. PMID 24279721. DOI 10.1111/jan.12292
7. Altendorf MB, et al. Effectiveness of message frame-tailoring in a web-based smoking cessation program: RCT. J Med Internet Res. 2020;22:e17251. PMID 32242826. DOI 10.2196/17251
8. Peters D, Calvo RA, Ryan RM. Designing for motivation, engagement and wellbeing in digital experience. Front Psychol. 2018;9:797. PMID 29892246. DOI 10.3389/fpsyg.2018.00797

### Message framing, tailoring, humour, MI
9. Gallagher KM, Updegraff JA. Health message framing effects on attitudes, intentions, and behavior: a meta-analytic review. Ann Behav Med. 2012. PMID 21993844. DOI 10.1007/s12160-011-9308-7
10. O'Keefe DJ, et al. The relative persuasiveness of gain-framed and loss-framed messages for encouraging disease prevention behaviors: a meta-analytic review. J Health Commun. 2007. PMID 17934940. DOI 10.1080/10810730701615198
11. O'Keefe DJ, et al. The relative persuasiveness of gain- and loss-framed messages for promoting vaccination: a meta-analytic review. Health Commun. 2012. PMID 22292904. DOI 10.1080/10410236.2011.640974 (k = 32, no difference; context only)
12. Jiang et al. The effects of gain-loss framed message on physical activity attitudes, intentions, and behaviors in physically inactive adults: SR and MA. Front Public Health. 2026. PMID 41919308. DOI 10.3389/fpubh.2026.1782478
13. Noar SM, Benac CN, Harris MS. Does tailoring matter? Meta-analytic review of tailored print health behavior change interventions. Psychol Bull. 2007;133(4):673–93. PMID 17592961. DOI 10.1037/0033-2909.133.4.673
14. Atluri et al. Characteristics of tailored text messages associated with increased physical activity among cardiac rehabilitation enrollees: secondary analysis of a microrandomized trial (VALENTINE). JMIR Mhealth Uhealth. 2026. PMID 42580690. DOI 10.2196/79792
15. Limbu et al. Health message outcomes of humor appeals: a systematic review. Health Commun. 2026. PMID 41486847. DOI 10.1080/10410236.2025.2609216
16. Wang et al. Creating persuasive health messages on social media: effects of humor and perceived efficacy on health attitudes and intentions. Health Mark Q. 2023. PMID 35946911. DOI 10.1080/07359683.2022.2109396
17. Armstrong MJ, et al. Motivational interviewing to improve weight loss in overweight and/or obese patients: SR and MA of RCTs. Obes Rev. 2011;12(9):709–23. PMID 21692966. DOI 10.1111/j.1467-789X.2011.00892.x
18. Michalopoulou M, et al. Effectiveness of motivational interviewing in managing overweight and obesity: SR and MA. Ann Intern Med. 2022;175(6):838–50. PMID 35344379. DOI 10.7326/M21-3128

### Incentives, deposits, commitment, social support, maintenance
19. Hondmann et al. Enhancing weight loss programs: a meta-analysis of financial incentives and behavior change techniques. Obes Rev. 2026. PMID 41846433. DOI 10.1111/obr.70124
20. Gong Y, et al. Financial incentives for objectively-measured physical activity or weight loss in adults with chronic health conditions: a meta-analysis. PLoS One. 2018. PMID 30252864. DOI 10.1371/journal.pone.0203939
21. Farooque et al. Financial incentives for weight management in adolescents and young adults: SR and MA of RCTs. Obes Res Clin Pract. 2026. PMID 41991471. DOI 10.1016/j.orcp.2026.03.007
22. Sykes-Muskett BJ, et al. The utility of monetary contingency contracts for weight loss: SR and MA. Health Psychol Rev. 2015. PMID 25933128. DOI 10.1080/17437199.2015.1030685
23. Volpp KG, et al. Financial incentive-based approaches for weight loss: a randomized trial. JAMA. 2008. PMID 19066383. DOI 10.1001/jama.2008.804
24. Halpern SD, et al. Randomized trial of four financial-incentive programs for smoking cessation. N Engl J Med. 2015. PMID 25970009. DOI 10.1056/NEJMoa1414293
25. Hartmann-Boyce J, et al. Association between characteristics of behavioural weight loss programmes and weight change after programme end: SR and MA. BMJ. 2021. PMID 34404631. DOI 10.1136/bmj.n1840
26. Pirotta S, et al. Strategies to reduce attrition in weight loss interventions: SR and MA. Obes Rev. 2019. PMID 31347759. DOI 10.1111/obr.12914
27. Fanaroff AC, et al. Feasibility and outcomes from using a commitment device and text message reminders to increase adherence to time-restricted eating: a randomized trial. Am Heart J. 2023;258:85–95. PMID 36640862. DOI 10.1016/j.ahj.2022.12.010
28. Wing RR, Jeffery RW. Benefits of recruiting participants with friends and increasing social support for weight loss and maintenance. J Consult Clin Psychol. 1999;67(1):132–8. PMID 10028217. DOI 10.1037//0022-006x.67.1.132
29. Kelders SM, Kok RN, Ossebaard HC, Van Gemert-Pijnen JEWC. Persuasive system design does matter: a systematic review of adherence to web-based interventions. J Med Internet Res. 2012;14(6):e152. PMID 23151820. DOI 10.2196/jmir.2104
30. Middleton et al. The impact of extended care on the long-term maintenance of weight loss: SR and MA. Obes Rev. 2012. PMID 22212682. DOI 10.1111/j.1467-789X.2011.00972.x
31. Machado AM, et al. Understanding weight regain after a nutritional weight loss intervention: SR and MA. Clin Nutr ESPEN. 2022. PMID 35623805. DOI 10.1016/j.clnesp.2022.03.020
32. Gardner B, Lally P, Wardle J. Making health habitual: the psychology of 'habit-formation' and general practice. Br J Gen Pract. 2012;62(605):664–6. PMID 23211256. DOI 10.3399/bjgp12X659466 (record only, no abstract)

### Chatbots and LLM coaches
33. Heinz MV, et al. Randomized trial of a generative AI chatbot for mental health treatment (Therabot). NEJM AI. 2025. PMID 42932588. DOI 10.1056/AIoa2400802
34. Zhao et al. Effect of an AI agent trained on a large language model as an intervention for depression and anxiety symptoms in young adults: a 28-day RCT. Appl Psychol Health Well Being. 2025. PMID 40910958. DOI 10.1111/aphw.70067
35. Kumar et al. Large language model agents for improving engagement with behavior change interventions: application to digital mindfulness. Proc ACM Hum Comput Interact. 2025. PMID 41768145. DOI 10.1145/3757619
36. Wang et al. The effect of chatbot-based exercise interventions on physical activity, exercise habits, and sedentary behavior: SR and MA of RCTs. Digit Health. 2025. PMID 40656859. DOI 10.1177/20552076251353731
37. Amil et al. Interactive conversational agents to improve dietary behaviors for health promotion: mixed systematic review. J Med Internet Res. 2025. PMID 41328816. DOI 10.2196/78220
38. Wu et al. Application of chatbots to help patients self-manage diabetes: SR and MA. J Med Internet Res. 2024. PMID 39626235. DOI 10.2196/60380
39. Fitzsimmons-Craft EE, et al. Effectiveness of a chatbot for eating disorders prevention: a randomized clinical trial. Int J Eat Disord. 2022. PMID 35274362. DOI 10.1002/eat.23662
40. Bjerregaard et al. An SMS chatbot digital educational program to increase healthy eating behaviors in adolescence: multifactorial RCT among 7,890 participants in the Danish National Birth Cohort. PLoS Med. 2024. PMID 38875292. DOI 10.1371/journal.pmed.1004383
41. Sehgal et al. Large language model chatbot conversations vs public health materials and parental HPV vaccination intentions: RCT. JAMA Netw Open. 2026. PMID 42258213. DOI 10.1001/jamanetworkopen.2026.16822
42. Adebisi et al. Artificial intelligence-enabled interventions for smoking cessation: SR and MA of RCTs. Int J Med Inform. 2027 (online 2026). PMID 42970911. DOI 10.1016/j.ijmedinf.2026.106788
43. Ayers JW, et al. Comparing physician and artificial intelligence chatbot responses to patient questions posted to a public social media forum. JAMA Intern Med. 2023. PMID 37115527. DOI 10.1001/jamainternmed.2023.1838
44. Ong et al. Advancing health coaching: a comparative study of large language model and health coaches. Artif Intell Med. 2024. PMID 39454500. DOI 10.1016/j.artmed.2024.103004
45. Tabaczynski et al. Evaluating the effect of optimized and nonoptimized prompts for generating messages to engage momentary urges to move in middle-aged and older adults. Transl Behav Med. 2026. PMID 43039670. DOI 10.1093/tbm/ibag082
46. Samsel et al. Too agreeable to be accurate? Sycophancy and diagnostic instability of large language models in medical diagnosis. Artif Intell Med. 2026. PMID 42721584. DOI 10.1016/j.artmed.2026.103516
47. Rosen KL, et al. The perils of politeness: how large language models may amplify medical misinformation (editorial on Chen et al.). NPJ Digit Med. 2025. PMID 41198821. DOI 10.1038/s41746-025-02135-7
48. Schmiedmayer et al. Design and rationale of the My Heart Counts cardiovascular health study: a large-scale, fully digital biobank, and randomized trial of LLM-driven coaching of physical activity. Am J Prev Cardiol. 2026. PMID 42395096. DOI 10.1016/j.ajpc.2026.101565

### Compulsive use, dark patterns, persuasive design
49. Lindström B, et al. A computational reward learning account of social media engagement. Nat Commun. 2021. PMID 33637702. DOI 10.1038/s41467-020-19607-x
50. Sohn SY, et al. Prevalence of problematic smartphone usage and associated mental health outcomes amongst children and young people: SR, MA and GRADE. BMC Psychiatry. 2019. PMID 31779637. DOI 10.1186/s12888-019-2350-x
51. Yang J, et al. Association of problematic smartphone use with poor sleep quality, depression, and anxiety: SR and MA. Psychiatry Res. 2020. PMID 31757638. DOI 10.1016/j.psychres.2019.112686
52. Radesky J, et al. Prevalence and characteristics of manipulative design in mobile applications used by children. JAMA Netw Open. 2022. PMID 35713902. DOI 10.1001/jamanetworkopen.2022.17641
53. Roy-Highley E, et al. Dark patterns, dark nudges, sludge and misinformation: alcohol industry apps and digital tools. Health Promot Int. 2024. PMID 39377424. DOI 10.1093/heapro/daae037

### Equity and special groups
54. Western MJ, et al. The effectiveness of digital interventions for increasing physical activity in individuals of low socioeconomic status: SR and MA. Int J Behav Nutr Phys Act. 2021. PMID 34753490. DOI 10.1186/s12966-021-01218-4
55. Yang et al. Understanding inequalities in mobile health utilization across phases: SR and MA. J Med Internet Res. 2025. PMID 40811740. DOI 10.2196/71349
56. Szinay D, et al. Is the uptake, engagement, and effectiveness of exclusively mobile interventions for the promotion of weight-related behaviors equal for all? SR. Obes Rev. 2023. PMID 36625062. DOI 10.1111/obr.13542
57. Estrela M, et al. Sociodemographic determinants of digital health literacy: SR and MA. Int J Med Inform. 2023. PMID 37329766. DOI 10.1016/j.ijmedinf.2023.105124
58. Alfonsson S, et al. Screening of adult ADHD among patients presenting for bariatric surgery. Obes Surg. 2012. PMID 22161256. DOI 10.1007/s11695-011-0569-9
59. Seery C, et al. "A one-stop shop": real-world use and app-users' experiences of a psychoeducational smartphone app for adults with ADHD. Internet Interv. 2025. PMID 39996148. DOI 10.1016/j.invent.2025.100807
60. Forbush et al. Building Healthy Eating and Self-Esteem Together for University Students (BEST-U) app: a pilot RCT. Int J Eat Disord. 2026. PMID 43128036. DOI 10.1002/eat.70268 (prevalence estimate 19–48% quoted in the abstract)
61. Pourmotabbed A, et al. Food insecurity and mental health: SR and MA. Public Health Nutr. 2020. PMID 32174292. DOI 10.1017/S136898001900435X

### Added at fact-check
62. Promberger M, Marteau TM. When do financial incentives reduce intrinsic motivation? Comparing behaviors studied in psychological and economic literatures. Health Psychol. 2013;32(9):950–7. PMID 24001245. DOI 10.1037/a0032727
63. Paiva U, et al. Prevalence of mental disorder symptoms among university students: an umbrella review. Neurosci Biobehav Rev. 2025;175:106244. PMID 40480638. DOI 10.1016/j.neubiorev.2025.106244

### Web sources
- W1. [web] Fang, Liu, Danry, et al. How AI and human behaviors shape psychosocial effects of (extended) chatbot use: a longitudinal randomized controlled study. arXiv 2503.17473 (2025, preprint). https://arxiv.org/html/2503.17473v1 ; MIT Media Lab summary: https://www.media.mit.edu/articles/openai-study-finds-links-between-chatgpt-use-and-loneliness/ (web, secondary)
- W2. [web] NPR, 8 June 2023. "Eating disorder helpline takes down chatbot after it gave weight loss advice." https://www.npr.org/2023/06/08/1181131532/eating-disorder-helpline-takes-down-chatbot-after-it-gave-weight-loss-advice ; also https://www.nbcnews.com/tech/neda-pulls-chatbot-eating-advice-rcna87231
- W3. [web] Allcott H, Gentzkow M, Song L. Digital addiction. Am Econ Rev. 2022;112(7):2424–63. DOI 10.1257/aer.20210867. https://www.aeaweb.org/doi/10.1257/aer.20210867 ; NBER w28936: https://www.nber.org/papers/w28936 ; Stanford SIEPR summary: https://siepr.stanford.edu/news/hooked-your-smartphone (web, secondary)
- W4. [web] EU AI Act (Reg. 2024/1689) Article 5, prohibited practices. Commission AI Act Service Desk: https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-5 ; FPF analysis: https://fpf.org/blog/red-lines-under-the-eu-ai-act-understanding-manipulative-techniques-and-the-exploitation-of-vulnerabilities/ (web, secondary)
- W5. [web] Digital Services Act (Reg. 2022/2065) Article 25, online interface design. Springlex: https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-25/ ; Pinsent Masons analysis: https://www.pinsentmasons.com/out-law/analysis/dark-patterns-digital-regulation-consumer-law (web, secondary)
- W6. [web] Oinas-Kukkonen H, Harjumaa M. Persuasive systems design: key issues, process model, and system features. Commun Assoc Inf Syst. 2009;24:28. DOI 10.17705/1CAIS.02428. https://cris.vtt.fi/en/publications/persuasive-systems-design-key-issues-process-model-and-system-fea-2/ (web, secondary)
- W7. [web] Fogg BJ. A behavior model for persuasive design. Persuasive '09, ACM. DOI 10.1145/1541948.1541999. https://behaviormodel.org/ ; https://behaviordesign.stanford.edu/resources/fogg-behavior-model
- W8. [web] Eyal N. Hooked: How to Build Habit-Forming Products (2014). Publisher sample: https://cdn.penguin.co.uk/dam-assets/books/9780241184837/9780241184837-sample.pdf ; critique: https://axbom.com/nir-eyal-habit-danger/ (web, secondary)

### Cited via 01 (not re-retrieved here)
- X1. Deci EL, Koestner R, Ryan RM. A meta-analytic review of experiments examining the effects of extrinsic rewards on intrinsic motivation. Psychol Bull. 1999;125(6):627–68. PMID 10589297. DOI 10.1037/0033-2909.125.6.627 (abstract re-checked at fact-check)
- X2. Ntoumanis N, et al. A meta-analysis of self-determination theory-informed intervention studies in the health domain. Health Psychol Rev. 2021. PMID 31983293. DOI 10.1080/17437199.2020.1718529 (abstract re-checked)
- X3. Singh B, et al. SR and MA of the effectiveness of chatbots on lifestyle behaviours. NPJ Digit Med. 2023. PMID 37353578. DOI 10.1038/s41746-023-00856-1 (abstract re-checked: 19 trials, 74% low quality)
- X4. Petkovic J, et al. Behavioural interventions delivered through interactive social media (Cochrane). (01 ref 45)
- X5. Mohr DC, Cuijpers P, Lehman K. Supportive accountability. J Med Internet Res. 2011. PMID 21393123. DOI 10.2196/jmir.1602 (abstract re-checked; a theoretical model, not a trial)

Also cross-referenced: area 09 (Samdal 2017, PMID 28351367; Lally 2010; SCOFF and ED safety; AI Act transparency), 01 (attrition, streaks, gamification, notifications, bad-day mode), 04 (lapse map, self-compassion, maintenance contact).

---

## Fact-check log

Independent fact-check, 15 Dec 2026. Method: PubMed metadata and abstracts re-opened for all 61 numbered PubMed references [1]–[61] plus X1, X2, X3, X5 and Samdal 2017 (PMID 28351367). Every PMID resolved, and the DOI, first author, year, journal and title matched the listing. **No fabricated references were found.** Web sources: W2 (Tessa/NEDA), W3 (Allcott et al.), W1 (Fang et al.), W4 (AI Act Art. 5), W5 (DSA Art. 25) and W6 (PSD) were re-checked by web search. arxiv.org and aeaweb.org could not be fetched in this environment, so W1 and W3 were checked at abstract or summary level only. W7 (Fogg) and W8 (Eyal) were not re-opened; they are cited only as frameworks.

Corrections made:
1. **Incentives "crowd out" motivation (P2 mechanism):** overclaimed. Replaced with the return-to-baseline reading. Added Promberger & Marteau 2013 [62]: no evidence of crowding out for incentivised health behaviours. The Deci 1999 lab effect [X1] is now scoped to simple, enjoyable lab tasks. Added Deci's finding that positive feedback *raises* intrinsic motivation (d = 0.33). This supports S1's specific competence feedback.
2. **Tabaczynski [45]:** the file said optimised prompts produced stronger urges. In fact there was no main effect. The advantage held only for physical-activity messages, urges were self-rated, and behaviour was not measured. Corrected.
3. **Ayers [43]:** "partly because they were 4 times longer" was an inference the study did not test. Reworded, and added the cross-sectional Reddit design and volunteer physicians.
4. **Allcott [W3]:** the ">2,000 users RCT" sample size was not confirmed and has been removed. "Underrated their habit formation" changed to the abstract's wording ("inattentive to habit formation, partially unaware of self-control problems"). The 31% figure is now labelled a model-based estimate, graded C.
5. **Radesky [52]:** the file said lower income went with more manipulative design overall. Only purchase pressure was linked to income. Overall scores were linked to parental education. Added n = 160 and the convenience sample.
6. **Szinay [56]:** the file presented differences as established, but the review concluded that evidence of a digital divide is **inconclusive**. Corrected in P6 and S9.
7. **Yang 2020 [51]:** "in adults" is not stated in the abstract. Reworded.
8. **Student ED prevalence:** "EDs affect 19–48% of students" came from a pilot-trial introduction [60] and implied diagnosis. Replaced with the umbrella-review screen-positive estimate of about 18% [63] (low-quality underlying meta-analyses). [60] is now cited for its own trial result.
9. **Middleton [30] in Summary:** "extended, lighter contact" changed to "extended care". The meta-analysis tested extended care, not lighter contact. The "gradual reduction" evidence comes from [25].
10. **Sykes-Muskett [22]:** added the caveat that the during-treatment weight effect was significant only after removing an outlier.
11. **Altendorf [7]:** added that content-tailoring (not frame-tailoring) raised abstinence.
12. **Kayser [6]:** five components, not three.
13. **Wu [38]:** the glucose change was pre-post, not vs control.
14. **Adebisi [42]:** added that no included trial tested a generative LLM, so it says little about LLM coaches.
15. **Wang [36], Kumar [35], Schmiedmayer [48]:** added population, sample-size and design details (ages 8–71; n = 54 for the 3-week study; crossover design).
16. **Popular-idea check:** the file does not use "21 days to form a habit" or priming claims. Added a "What does NOT work" row against ego-depletion/willpower framing (cross-referenced to 03's Hagger 2016 / Vohs 2021 checks), and a row against the overgeneralised "rewards kill motivation" claim. Gamification is already presented as small and fading (via 01). Hooked/variable reward is presented as an industry framework (C), which is appropriate.

Verified as accurate (no change): Ng [1], Gillison [2] (all g values), Teixeira [3], Rodrigues [4], Silva [5], Peters [8], Gallagher [9], O'Keefe [10, 11], Jiang [12], Noar [13], Atluri/VALENTINE [14], Limbu [15], Wang & Pavelko [16], Armstrong [17], Michalopoulou [18], Hondmann [19], Gong [20], Farooque [21], Volpp [23], Halpern [24] (13.7% vs 90%, +13.2 points, 13.7% vs 12.1%), Hartmann-Boyce [25], Pirotta [26], Fanaroff [27], Wing [28], Kelders [29], Machado [31], Heinz/Therabot [33], Zhao [34], Amil [37], Fitzsimmons-Craft [39], Bjerregaard [40], Sehgal [41], Ong [44], Samsel [46], Rosen [47], Lindström [49], Sohn [50], Roy-Highley [53], Western [54], Yang 2025 [55], Estrela [57], Alfonsson [58], Seery [59], Pourmotabbed [61]. NEDA/Tessa: taken down around 30 May 2023 after the bot suggested calorie counting and a 500–1,000 kcal deficit. NEDA blamed the vendor (Cass), which remains disputed.

Residual caveats: grades A in Summary item 1 rest on a correlational meta-analysis [1] and on trials whose outcomes are psychological mediators [2]. Behaviour change in eating is supported at B. Many LLM/chatbot trials are short, use waitlist controls, or come from other domains.

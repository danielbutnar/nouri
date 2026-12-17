# 02. Presenting the evidence in Learn, and where Learn lives

Phase 9, "Learn". Written 2026-12-17 for Daniel.

**Scope.** How Nouri Learn should *show* the research behind Nouri, and *where* it should sit in the app. It covers:
- plain language and readability, and health literacy in Europe and Romania;
- how to say how sure the evidence is, in words lay people read correctly;
- numbers versus words, absolute versus relative risk, icon arrays;
- whether people open links to full studies, and what makes a source trusted;
- a personal shelf ("for you") versus a library to browse;
- just-in-time explanations versus a library, and what in-app education data show;
- bilingual (Romanian and English) health information;
- placement: navigation and progressive disclosure.

The *content* of each topic is in the phase 9 brief and in the topic files. This file is about form and place.

**Builds on, does not repeat** (cited by their ids):
- `research/behaviour/05-motivation-coaching-ethics.md`: tailoring helps a little (05 [13], r = 0.074); a first name added nothing (05 [14]); autonomy-supportive tone (05 S1); engagement charter, no persuasion tricks (05 S8).
- `research/behaviour/conditions/README.md`: possible-cause lists can feed health anxiety (conditions [N18], cyberchondria r = 0.62; [N19]); condition approaches only by self-report (section 6); accommodating preferences lowers drop-out (other-and-model [O20], OR 1.79).
- `research/behaviour/04-lapse-relapse.md`: the only between-group JITAI estimate is small (04 [87], g = 0.15, mental health).
- `research/design/03-accessibility-language.md`: the 6th-grade reading target and that health materials miss it (design/03 A8.4, its [P1]–[P3]); validated Romanian health-literacy tools were still being translated in 2024 (design/03 A8.5, its [P4]); "tu" or "dumneavoastră" (A8, Rec 9); no validated Romanian readability formula (A8).
- `research/design/01-screens-flows.md` Part C5 and decision 0011: four tabs, Today · Plan · Shop · Me, plus Add; platform guidance of 3 to 5 bottom-bar destinations.
- docs/decisions/0003 part 4 (numbers can be off; can only be tightened) and 0015 (condition approaches by self-report and consent).

**Grades** (as research/behaviour/README.md): **A** = meta-analyses of RCTs. **B** = RCTs, micro-randomised trials or strong, consistent studies. **C** = observational, lab, qualitative, expert opinion, frameworks, standards or industry data. Each grade names the population. Where only an abstract was seen, the reference says so.

**Reference ids.** [P1]… are this file's references (file 02 of `research/learn/`). Ids from other files keep their file prefix, for example "05 [13]" or "design/03 [P4]". Note: design/03 also uses [P1]–[P4] for its own list; those are always written with the "design/03" prefix here.

---

## Summary (one screen)

1. **Many readers will struggle.** In 8 EU countries, 47% of adults had limited health literacy (29–62% by country) [P1]. In the 2019–21 survey of 17 countries it was 25–75%; judging whether media health information can be trusted was a particular difficulty [P2]. Romania was in neither survey; a rural Cluj pilot found inadequate-to-marginal levels [P5]. **C** (surveys). So write for the reader who struggles, not the average.
2. **A structured plain-language summary works.** A summary with a short narrative, then a results table with absolute numbers and the certainty of the evidence, nearly tripled correct understanding (53% vs 18%; 143 people, 5 countries) and did not depend on education [P11]. **B** (one RCT). An infographic did not beat text for knowledge, but people liked it more (d ≈ 0.5) [P12]. **B**.
3. **Say how sure we are, every time, in calibrated words.** GRADE's wording: "results in" (high), "likely results in" (moderate), "may result in" (low) [P15]. Lay readers only partly understood "probably" and "may"; a symbol with an explanation helped more [P10]. **B/C**. Without any certainty cue, people treat evidence as strong [P21]. **B**.
4. **Honesty costs a little trust, and it is still right.** Saying "low quality" lowered trust (d = 0.25) and perceived effect (d = 0.19) in 2,140 US adults [P21]. Stating uncertainty cut trust only slightly, mostly when it was verbal (5 experiments, n = 5,780) [P20]. **B**. Nouri says it anyway (0000, 0003).
5. **Words like "common" or "rare" mislead; numbers are read more accurately** (10 RCTs) [P18]. **A**. Relative risk looks bigger and persuades more than absolute risk, with no better understanding [P17]. **A** (moderate certainty). Icon arrays help low-numeracy readers [P19]. **B**. But 0003 part 4 keeps nutrient and weight numbers out of summaries, so Nouri uses calibrated words there and puts any numbers, as absolute frequencies, in the optional figures layer.
6. **Few people open the full study.** Wikipedia medical readers look at footnotes more but click through to the sources less than other readers [P25]. **C**. Links work mainly as a trust signal. Provide 2–5 good links; do not build Learn around them.
7. **Trust comes from who stands behind the content and a clean look; ads destroy it** (review of 73 studies) [P24]. **C**. People say they check the source but in practice do not look [P23]. **C**. So show the publisher and date on every link, and no ads, ever.
8. **"For you" helps a little; less is more.** Tailored web interventions: d = 0.14 (40 studies, n = 20,180) [P26]. **A** (small). Fewer, clearer items improved understanding, most in low-numeracy readers [P9]. **B**. So: a short "for you" shelf from what the person reported, plus a full library to browse by choice.
9. **Learn will be used by a few, and that is fine.** Reading articles goes with better outcomes in Noom data [P27], but that is correlation in a commercial sample. **C**. Knowing more about nutrition links only weakly to eating better (r < 0.5 in most of 29 studies) [P29]. **C**. Learn supports Nouri's behaviour work; it does not replace it.
10. **Placement: no study tests where an education section should live.** The evidence is platform guidance (3–5 tabs) and Nouri's own 0011 tabs. Learn goes under **Me**, with "Why?" links from the screen where advice appears. **C** (no outcome evidence).

---

## Method

- **Date:** 2026-12-17.
- **Tools:** PubMed (search and article metadata) and general web search and fetch.
- **Only search terms were sent outside.** No personal data. Terms used, in full: "health literacy Europe comparative results HLS-EU"; "HLS19 health literacy European survey"; "health literacy Romania adults survey"; "Santesso plain language summary Cochrane randomized"; "GRADE informative statements communicate findings systematic reviews"; "Buljan infographic plain language summary Cochrane knowledge"; "Akl alternative statistical formats presenting risks Cochrane"; "quality of evidence communication perception public health information randomised trials Schneider Freeman"; "van der Bles communicating uncertainty facts numbers trust"; "Galesic icon arrays low numeracy"; "Büchter words or numbers communicating risk adverse effects consumer health information meta-analysis"; "readability online patient education materials systematic review grade level"; "Daraz readability online health information"; "plain language summaries Cochrane readability systematic review"; "Sheridan interventions individuals low health literacy systematic review"; "Eysenbach consumers search appraise health information world wide web"; "Sbaffi Rowley trust credibility web-based health information review"; "Maggio reader engagement medical content Wikipedia"; "Lustria meta-analysis web-delivered tailored health behavior change interventions"; "Noom articles read weight loss engagement"; "psychoeducation app usage patterns log data"; "Spronk relationship nutrition knowledge dietary intake systematic review"; "Peters less is more presenting quality information consumers"; "Khoong Google Translate discharge instructions"; "health literacy migrants language proficiency systematic review Europe"; "progressive disclosure health app interface"; "health information avoidance prevalence meta-analysis"; "\"certainty of evidence\" lay people understanding"; "layered information format comprehension randomized online"; "Lawson Flocke teachable moments health behavior change concept"; "mobile health apps educational content systematic review features nutrition"; plus web searches on the HLS19 report and country list, click-through on Wikipedia citations, the Cochrane plain-language-summary template, and Eurostat online health-information seeking.
- **What I read.** For every PubMed source cited, the abstract. For [P31] (Khoong), the abstract is one line, so I read the key results in the PMC full text. For [P2], the WHO Europe news page. No other full texts.
- **Blocked or not reached.** This session could not open m-pohl.net (HLS19 report), arxiv.org, elifesciences.org, training.cochrane.org or ec.europa.eu (Eurostat). Items that rest on those are under "Unverified" in "What is not known".
- **Searched, nothing usable found:** a trial of where to put an education section in an app's navigation; a trial of progressive disclosure for health education; a trial comparing a just-in-time explanation with a library; in-app log data showing how often education screens are opened in nutrition apps (only correlational Noom data); a Romanian translation of the GRADE wording; a validated Romanian readability formula (design/03 found the same).

---

## Findings by question

### Q1. How hard is health information for the people Nouri serves?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 1.1 | In 8 EU countries (Austria, Bulgaria, Germany, Greece, Ireland, Netherlands, Poland, Spain; n = 8,000; run around 2011, year not stated in the abstract), 12% had insufficient and 47% limited health literacy. The range by country was 29–62%. Financial deprivation, low social status, low education and old age went with lower literacy. | C (cross-sectional survey) | [P1] abstract |
| 1.2 | The 2019–21 WHO Europe survey (HLS19) ran in 17 countries. 25–75% of adults had limited health literacy. Judging whether mass-media health information is trustworthy was particularly hard, as was mental-health information. | C (survey; news page) | [P2] opened |
| 1.3 | The HLS19 short scale (12 items) was validated across 17 countries and languages. | C (psychometric) | [P3] abstract |
| 1.4 | In 9 HLS19 countries (n = 18,137), communicating with doctors was harder for people with money worries and lower social status, in every country. | C (survey) | [P4] abstract |
| 1.5 | **Romania has no national HLS-EU or HLS19 figure.** Romania is not in the HLS-EU 8. The HLS19 participant list did not include Romania (search summary only). The HLS19 tools were still being translated into Romanian in 2024 (design/03 A8.5, [P4] there). | C | [P1] abstract; HLS19 list unverified; design/03 |
| 1.6 | A rural Cluj County pilot (4 villages, mean age 56, 2010) found inadequate-to-marginal functional health literacy, linked to education and self-rated health. | C (small pilot) | [P5] abstract |
| 1.7 | A 2024 national survey of 1,200 Romanian adults: health literacy and resistance to fake news protected against willingness to use falsified medicines; reliance on non-professional advice and susceptibility to misinformation raised it. | C (survey) | [P6] abstract |
| 1.8 | Online health information in the US and Canada reads at school grade 10–15 (157 studies, 7,891 websites), against a 6th-grade target. Design/03 found the same in three newer reviews. | B that materials miss the target (systematic review of cross-sectional studies); C for the target itself (expert) | [P7] abstract; design/03 A8.4 |
| 1.9 | Even Cochrane plain-language summaries read hard: median SMOG 13 in oncology (275 summaries) [P13]; about 15.5 years of schooling across 8,638 Cochrane summaries, and only 8% were conclusive [P14]. | C (cross-sectional) | [P13], [P14] abstracts |

**What this means.** Plan for low and uneven health literacy, a social gradient, and no Romanian baseline. Nouri's users are family and friends, but they include older and less-schooled people (design/03 Summary 1). Readability formulas exist for English; for Romanian, design/03's rules apply (short sentences, a jargon list, read aloud). The brief's "reading age 12–14 (B1)" and design/03's "about grade 6" point the same way; use the stricter one for safety text.

### Q2. What makes a plain-language summary understood?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 2.1 | Iterative user testing with 34 lay people in 4 countries: people preferred **results in words, supplemented by numbers in a table**. They did not understand that a review is different from a single study, that effects are rarely exact, or that quality is separate from size of effect. Confidence intervals were ignored or misread. "Probably" and "may" were only partly understood; **symbols with explanations helped more**. People rarely joined "how big" and "how sure" on their own. | C (qualitative) | [P10] abstract |
| 2.2 | The resulting format (condition and intervention, narrative results, then a table of absolute effects with GRADE certainty) versus the old Cochrane summary: understanding of benefits, harms and certainty 53% vs 18%; median correct answers 3 vs 1 of 5. Better understanding did not depend on education. People rated it more reliable and easier. | B (RCT, n = 143, 5 countries) | [P11] abstract |
| 2.3 | Infographic versus text summary: no difference in knowledge in three RCTs (students n = 171, consumers n = 99, doctors n = 64). People preferred the infographic: reading experience d = 0.48, user-friendliness d = 0.46. | B | [P12] abstract |
| 2.4 | In people with low health literacy, single design features improved understanding in one or a few studies: essential information **alone or first**; "higher number is better" layouts; **icon arrays added to numbers**; video added to spoken narratives. | B− (systematic review of 38 studies; each feature in few studies) | [P8] abstract |
| 2.5 | "Less is more": in three studies, presenting less information, organised to show what matters, gave better comprehension and choices, **most of all in people with lower numeracy**. | B (randomised experiments, hospital-choice reports, US) | [P9] abstract |

**What this means.** The tested shape is layered: a short message first, then detail, then numbers, then sources. That is the shape of a Learn card. Pictures are a comfort, not a learning gain; text alone is enough. Do not leave "how sure" for the reader to infer; put it next to the claim.

### Q3. How should Nouri say how sure the evidence is?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 3.1 | GRADE's standard statements join size and certainty. For a large effect: high certainty "x results in a large reduction…"; moderate "x likely results in…"; low "x may result in…". Acceptable to over 60% of 110 producers and users of reviews. | C (expert consensus, survey) | [P15] abstract |
| 3.2 | Translating these into Brazilian Portuguese needed changes: "moderate" was ambiguous because it named both an effect size and a certainty level; some low-certainty statements had under 50% acceptability. | C | [P16] abstract |
| 3.3 | No Romanian version of the GRADE statements was found. | (gap) | searched |
| 3.4 | Telling people evidence was "low" quality lowered trust (d = 0.25), perceived effectiveness (d = 0.19) and, in one study, intention (d = 0.18). "High" quality changed nothing versus no cue: **without a cue, people assume evidence is strong**. | B (2 online RCTs, US, n = 2,140) | [P21] abstract |
| 3.5 | Communicating uncertainty about facts and numbers: people saw more uncertainty, but trust in the numbers and the source fell only a little, **mostly when the uncertainty was verbal** rather than a numeric range. | B (5 experiments incl. a BBC field test, n = 5,780) | [P20] abstract |
| 3.6 | Official wording that named the limits of a COVID-19 test led to more realistic readings (fewer "certainly yes/no" answers) and only a marginal drop in trust; it was rated harder to read. | B (RCT, UK, n = 1,744) | [P22] abstract |
| 3.7 | Lay readers only partly understood "probably" and "may"; symbols with explanations helped (see 2.1). | C | [P10] abstract |

**What this means.**
- Every Learn summary says how sure we are, in fixed wording tied to the grade, and the same wording in every topic.
- Pair the words with one small, consistent badge (three levels) and a one-tap "what this means".
- Honest "early evidence" will make some claims feel weaker. That is the point. 0000 and 0003 do not allow overstating.
- For Romanian, fix the wording once (a small glossary), avoid a word that means both "moderate effect" and "moderate certainty", and check it by reading aloud with Romanian speakers. Proposed wording (C, Nouri's choice, to be checked):

| Grade (brief) | English summary wording | Romanian summary wording (to check) | Badge |
|---|---|---|---|
| A | "Strong evidence from many trials…" / "…helps" | „Dovezi solide din multe studii…” / „…ajută” | ●●● Strong |
| B | "Good evidence, from fewer or smaller trials…" / "…probably helps" | „Dovezi bune, din mai puține studii…” / „…probabil ajută” | ●●○ Good |
| B, no trials (added 2026-12-17, orchestrator review) | "Good, consistent evidence from long studies and guidelines…" / "…probably helps" (when grade B rests on consistent observational studies and guidelines, not trials: alcohol, coeliac disease) | „Dovezi bune și constante, din studii lungi și ghiduri…” / „…probabil ajută” | ●●○ Good |
| C | "Early or indirect evidence: studies show a link, not a cause…" / "…may help" | „Dovezi timpurii sau indirecte: studiile arată o legătură, nu o cauză…” / „…s-ar putea să ajute” | ●○○ Early |
| none | "There is little research on this so far." | „Deocamdată s-a cercetat puțin acest lucru.” | ○○○ Not studied |

The words in the table are a design proposal, graded C. The badge levels map to the brief's A/B/C grades, not to GRADE certainty, because Learn grades bodies of evidence the way research/behaviour/README.md does.

### Q4. Numbers or words? Absolute or relative?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 4.1 | Natural frequencies ("3 in 100") were understood better than probabilities: SMD 0.69. Relative risk reduction was understood no better than absolute (SMD 0.02) but looked bigger (SMD 0.41) and persuaded more (SMD 0.66). Health professionals and consumers did not differ. No comparison measured behaviour. | A (Cochrane review, 35 randomised and non-randomised controlled studies; moderate certainty) | [P17] abstract |
| 4.2 | Verbal labels ("common", "rare") made people overestimate side-effect risk far more than numbers did (mean estimates 3–54% vs 2–20%). Numbers raised satisfaction (MD 0.48 on a 6-point scale). | A (meta-analysis, 10 RCTs, written consumer information) | [P18] abstract |
| 4.3 | Icon arrays improved accuracy for both low- and high-numeracy people, including older adults (62–77). Risks shown as icons seemed less serious; bigger arrays (1,000 icons) made risks seem more serious. | B (2 experiments, n = 59 and 112) | [P19] abstract |

**The conflict, and how 0003 resolves it.** Numbers are read more accurately. But 0003 part 4 and the phase 9 brief keep nutrient, calorie, weight, BMI, mg and serving numbers out of every summary, and effect-size statistics out of summaries, because numbers can harm people with eating problems. The safety boundary can be tightened, never loosened. So:
- **Summaries:** calibrated words only (Q3 table), never "common/rare" style frequency words without a defined meaning, and never relative-risk framing ("cuts risk by half").
- **Figures layer (only when numbers are allowed and no 4.4 check-in or pause is on):** if an outcome frequency is given, give it as an absolute natural frequency ("about 3 in 100 people"), never as a relative risk alone. An icon array is allowed there, never in the summary.
- This is a **C** design rule built on **A** evidence about formats and on 0003.

### Q5. Do people open links to full studies? What makes a source trusted?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 5.1 | Readers of Wikipedia's medical articles hover over and view footnotes more than other readers, but are **less likely to visit the linked sources**. The authors read this as using links to verify and authorise the content, not to read the sources. | C (log analysis, Wikipedia readers) | [P25] abstract |
| 5.2 | Across all English Wikipedia, about 0.29% of page views include a click on a reference, and 93% of citation links are never clicked in a month (search summary; paper not opened). | C, **unverified** | Piccardi 2020 (see "What is not known") |
| 5.3 | In focus groups people said they judge credibility by source, professional design, an official or scientific look, language and ease of use. Watched while searching, **none** checked "about us", disclaimers or disclosure pages, and few remembered which sites they had used. | C (qualitative, n = 21 + 17, Germany) | [P23] abstract |
| 5.4 | Across 73 studies, website design, clear layout, interactivity and the owner's authority raised trust; **advertising lowered it**. Author authority, ease of use and content mattered too. Age, gender and perceived health changed trust. | C (systematic review) | [P24] abstract |
| 5.5 | Possible-cause and checking behaviour can feed health anxiety (cyberchondria r = 0.62). | C | conditions [N18], [N19] |

**What this means.**
- Links are a trust signal and a door for the few who want more. Keep them (Daniel asked for "links to the full studies"), but expect low use. Do not measure Learn by clicks.
- On each link show the publisher (Cochrane, WHO, NHS, EFSA, PubMed Central…), the year, the language, and "free to read" or not. People do not check "about us", so the publisher must be visible on the card itself.
- No ads, no sponsored content, no affiliate links, ever (also 05 S8).
- Prefer open-access full texts and official guidelines over paywalled papers. A paywall link tells the reader "not for you".
- For a person on the anxiety approach (0015), do not chain links into "more studies" or "related conditions"; one topic, its sources, done (conditions §3.3).
- **Numbers on linked pages.** The linked study or guideline will contain calories, weights and BMIs. When numbers are forced off (eating-disorder gate, 4.4 check-in, safety pause, under-18), Nouri cannot filter an outside page. Tightening rule (C, from 0003 part 4): hide external study links while numbers are forced off; show the publisher names only. When numbers are merely switched off by choice, show links behind one line: "These pages use numbers."

### Q6. A personal shelf or a library?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 6.1 | Web-based tailored interventions beat non-tailored ones: d = 0.139 after, 0.158 at follow-up (40 studies, n = 20,180). | A (small effect) | [P26] abstract |
| 6.2 | Tailoring print materials helped a little (r = 0.074); a first name added nothing. | A (small) | 05 [13], [14] |
| 6.3 | Less, better-organised information improved comprehension, most in low-numeracy readers. | B | [P9] abstract |
| 6.4 | Accommodating people's own preferences lowered drop-out (OR 1.79) and improved outcomes (d = 0.28) in psychotherapy. | A (not apps) | other-and-model [O20] |
| 6.5 | In a bipolar self-management app (n = 28), use concentrated on the modules for the person's own main problems (depression 35%, anxiety 22% of use). | C (small feasibility study) | [P33] abstract |

**What this means.**
- A short **"For you"** shelf, built only from what the person reported (brief; 0015: never inferred), helps relevance and keeps the list short. Effects of tailoring are small, so the shelf is a convenience, not a lever.
- A full **library** anyone can browse respects choice (SDT, 05 S1) and lets people read about family members. Condition topics stay outside the library (brief; 0015).
- Do not explain *why* a topic is "for you" by naming a sensitive answer on a screen others might see. "Because of your answers in Me" is enough, with a tap to see which answer.

### Q7. Just-in-time explanations, a library, or both? What do in-app education data show?

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 7.1 | "Teachable moment" is poorly defined: 81% of uses just mean "opportunity". The idea that a cue creates readiness to learn is plausible but barely tested. | C (concept analysis) | [P30] abstract |
| 7.2 | Just-in-time adaptive interventions: the best-controlled pooled effect is small (g = 0.15, mental health). | A (small, other domain) | 04 [87] |
| 7.3 | In Noom data (n = 11,252), people with 5–10% or ≥10% weight loss read more articles (and logged more meals, steps, messages) than people whose weight was stable, from week 9 to week 52. | C (retrospective, company authors; reverse causation likely) | [P27] abstract |
| 7.4 | In a 65-week Noom diabetes-prevention pilot (43 people with prediabetes signed up), engagement groups defined by lessons read lost 6.2% to 9.0% of body weight; in regression, **in-app self-monitoring actions** predicted weight loss (the abstract does not say whether lesson reading did). | C (pilot, company authors) | [P28] abstract |
| 7.5 | Nutrition knowledge links to diet only weakly: 65.5% of 29 studies found significant, positive, but weak associations (r < 0.5), mostly with fruit and vegetables. Samples were mostly educated women. | C (systematic review of observational studies) | [P29] abstract |

**What this means.**
- Knowing more does not by itself change eating much. Learn's job is understanding, trust and informed choice, not behaviour change. Nouri's behaviour work (0012) stays where it is.
- No study compares a just-in-time "why" with a library. The low-cost design that uses both: a small **"Why?"** link on the screen where a piece of advice appears (a weekly plan step, a condition approach, a swap) that opens the matching Learn card, and the library for browsing. **C** (no outcome evidence).
- No push notifications for Learn. 0012's contact caps already hold; education is not a reason to interrupt.
- Measure "people who opened a card at least once and said it was clear", not time in Learn (05, healthy use).

### Q8. Two languages

| # | Finding | Grade, population, effect | Source |
|---|---|---|---|
| 8.1 | Machine translation of emergency discharge instructions (647 sentences): 92% accurate in Spanish, 81% in Chinese; 2% and 8% of sentences could cause significant harm. | C (cross-sectional evaluation) | [P31] PMC full text, key results |
| 8.2 | People who do not speak the main language of their country have lower health literacy, and tested interventions for them are scarce (3 studies, pregnancy, mixed results). | C (systematic review) | [P32] abstract |
| 8.3 | Translating GRADE wording needed cultural adaptation; some statements were poorly accepted (Portuguese). | C | [P16] abstract |
| 8.4 | No study was found on reading health information in a second language among Romanian speakers, or on Romanian machine translation of health text. | (gap) | searched |

**What this means.**
- Write each summary natively in both languages from the same facts (the brief already asks for this). Machine translation, including an LLM's, is a draft at most and must be checked by a fluent reader, most of all for safety lines and certainty wording.
- Most full studies are in English. Mark each link's language ("EN", "RO"). Prefer a good Romanian official source where one exists, but never a weaker source only because it is Romanian.
- Mixed-language screens need language marking for screen readers (design/03 A8.6).

### Q9. Where should Learn live in the app?

| # | Finding | Grade | Source |
|---|---|---|---|
| 9.1 | No study was found that tests where an educational section should sit in an app's navigation, or that tests progressive disclosure for health education. | (gap) | searched |
| 9.2 | Android guidance: a bottom bar holds 3 to 5 destinations at the same level; drawers for more than 5 are "not as ideal". Flutter guidance: switch to a navigation rail on large screens. | C (platform guidance) | design/01 C5 |
| 9.3 | Nouri's accepted navigation is four tabs, Today · Plan · Shop · Me, plus one Add button; daily jobs get the shortest paths and "everything else one level down". | C (decision) | 0011; design/01 Summary 2 |
| 9.4 | Layered, essential-first presentation helps understanding (Q2: [P8], [P9], [P11]). | B− | above |

**What this means.** There is **no evidence** on the best place for an education section. The available guidance and Nouri's own decisions point to:
- **Not a fifth tab.** A fifth tab fits the platform limit, but it would change 0011 and give daily-use space to something used now and then. Learn is not a daily job.
- **Learn sits in Me** as one clear row, "Learn" / „Învață”, with two parts: "For you" and "All topics".
- **"Why?" links** from the screens where advice is given (just-in-time, Q7).
- **Progressive disclosure inside a card:** key message → summary → "How sure are we?" → "Something you could try" → figures (only if allowed) → sources. The first two are visible; the rest open on tap. This follows the tested layered format [P11] but the exact layering is untested in apps. **C.**
- Every placement choice here is graded **C** and should be checked with Nouri's own users (see "What is not known").

---

## Rules for Nouri Learn

Each rule has a grade for the evidence under it. "C (design)" means no direct evidence: a choice made from the evidence above and from Nouri's decisions.

- **P1. Write for the reader who struggles.** Short sentences, everyday words, one idea per sentence, a medical word explained the first time. Target about English grade 6–8 for summaries and grade 6 or lower for any safety line; Romanian checked by design/03's rules and read aloud. *Grade C for the target (expert); B that health materials usually miss it [P7], design/03 A8.4; C that literacy is low and uneven in Europe [P1], [P2].*
- **P2. Use one fixed card shape, essential first.** Title → key message (1–2 sentences) → summary (150–300 words) → "How sure are we?" → "Something you could try" → figures (only when allowed) → sources. Key message and summary show first; the rest open on tap. *Grade B for the structured summary format [P11] and essential-first [P8], [P9]; C for the exact app layering.*
- **P3. State certainty in every summary, in fixed words tied to the grade.** Use the wording table in Q3 ("helps", "probably helps", "may help", "little research so far") in both languages, the same in every topic. Never leave certainty out, because people then assume it is strong. *Grade B [P21]; C for the GRADE wording [P15].*
- **P4. Pair the words with one consistent three-level badge and a "what this means" tap.** Symbols with an explanation were understood better than modifier words alone. *Grade C [P10].*
- **P5. Be honest about weak evidence even though it costs a little trust.** Say "early evidence" or "studies show a link, not a cause" where that is true. *Grade B that it lowers trust slightly [P20], [P21]; the choice to say it anyway rests on 0000 and 0003, not on evidence.*
- **P6. No numbers in summaries; calibrated words instead.** No nutrient, calorie, weight, BMI, mg, serving or effect-size numbers in any summary (0003 part 4; brief). Do not use loose frequency words ("common", "rare") or relative framing ("halves the risk") in summaries. *Grade A that verbal labels mislead and relative risk inflates [P17], [P18]; the ban itself is a 0003 safety rule.*
- **P7. In the figures layer, use absolute natural frequencies.** When numbers are allowed and no 4.4 check-in or safety pause is on: "about 3 in 100 people", never a relative risk alone; an icon array is allowed there. *Grade A for natural frequencies and against relative-only [P17]; B for icon arrays [P19].*
- **P8. Text first; pictures optional.** An infographic is a comfort, not a learning gain. Do not hold a topic back because it lacks a graphic. *Grade B [P12].*
- **P9. Give 2–5 sources per topic, chosen for trust, not volume.** Prefer open-access full texts, Cochrane, WHO, NICE, EFSA, NHS and Romanian official sources where good. On each link show publisher, year, language and "free to read". *Grade C that authority and clear layout build trust and that people do not check "about us" [P23], [P24]; C that few people open sources [P25].*
- **P10. No ads, sponsors or affiliate links in Learn, ever.** *Grade C (advertising lowers trust [P24]); also 05 S8.*
- **P11. Hide external study links while numbers are forced off.** When the eating-disorder gate, a 4.4 check-in, a safety pause or the under-18 rule has numbers off, show publisher names only. When numbers are off by the person's own choice, show the links behind "These pages use numbers." *Grade C (design), a tightening under 0003 part 4.*
- **P12. "For you" comes only from what the person reported; the library is open to all.** A short "For you" shelf (3–6 topics) from profile answers, never from inferred data; a full browsable library for general topics; condition topics only through the 0015 switch. *Grade A that tailoring helps a little [P26], 05 [13]; B that less is more [P9]; A (psychotherapy) that honouring choice helps, other-and-model [O20].*
- **P13. Never name a sensitive answer on the card.** "Because of your answers in Me", with a tap to see which. *Grade C (design), from 0015 privacy and conditions §7.*
- **P14. Learn explains; it does not drive behaviour.** No push notifications, streaks, badges or quizzes-for-points in Learn; contact caps from 0012 apply. Measure "opened at least once and found clear", not time in Learn. *Grade C that knowledge links only weakly to diet [P29] and that reading goes with outcomes only by correlation [P27], [P28]; 05 S8.*
- **P15. Add "Why?" links where advice is given.** A plan step, a swap or a condition approach links to its Learn card. *Grade C (design); the just-in-time idea is plausible but its evidence is small or poorly defined, 04 [87], [P30].*
- **P16. Learn lives in Me, not in a new tab.** One row, "Learn" / „Învață”, with "For you" and "All topics". *Grade C (platform guidance and 0011; no outcome evidence), design/01 C5.*
- **P17. Write both languages natively; never ship an unchecked machine translation.** A fluent reader checks every Romanian summary, the certainty wording and every safety line. Mark each link's language. *Grade C [P31], [P32], [P16].*
- **P18. Fix a small bilingual glossary for evidence words before writing topics.** One Romanian term per concept, with no word that means both "moderate effect" and "moderate certainty". *Grade C [P16].*
- **P19. For the anxiety approach, no chains of "more studies" or "related conditions".** One topic, its sources, done. *Grade C, conditions [N18], [N19], §3.3.*
- **P20. Test the form on Nouri's own users.** Before calling Learn done: 3–5 users (at least one older reader, one Romanian-only reader) read two cards aloud and answer "what does it say, and how sure is it?". Change wording where they get it wrong. *Grade C (method); the user-testing approach is the one that produced the tested Cochrane format [P10], [P11].*

---

## What is not known

**No evidence found** (say so plainly in the app's own documentation):
- Where an education section should sit in an app's navigation, and whether progressive disclosure helps health education in apps.
- Whether a just-in-time "why" beats a library for understanding or trust.
- How often people open educational content in nutrition apps, outside one company's correlational data [P27], [P28].
- Whether Learn changes anything Nouri cares about (understanding, trust, healthy use). Nouri can only check this on itself (P20).
- Romanian health-literacy levels nationally; a validated Romanian readability formula; Romanian versions of GRADE wording; second-language reading of health information by Romanian speakers.
- Whether showing certainty badges changes how people act on advice in a nutrition app (the trust studies are on COVID-19 and general facts, US and UK).

**Unverified** (search summary only, or the host was blocked):
- HLS19 country list without Romania (m-pohl.net blocked; search summary listed Austria, Belgium, Bulgaria, Czech Republic, Denmark, France, Germany, Hungary, Ireland, Israel, Italy, Norway, Portugal, Russia, Slovakia, Slovenia, Switzerland). Supported indirectly by the 2024 Romanian translation protocol (design/03 [P4]).
- Piccardi T, Redi M, Colavizza G, West R. Quantifying engagement with citations on Wikipedia. The Web Conference 2020. arXiv 2001.08614. The 0.29% click rate (0.56% desktop, 0.13% mobile) and "93% never clicked" come from a search summary; arxiv.org was blocked.
- Cochrane's current plain-language-summary template and guidance (training.cochrane.org blocked). The search summary said it asks for certainty in plain phrases and gave a 2017 length of 400–700 words; not opened.
- Eurostat on seeking health information online: a search summary said Romania had among the lowest shares in the EU (about 40% in one release, year not shown); ec.europa.eu was blocked.

**Tensions left open:**
- Numbers are read more accurately than words [P18], but 0003 keeps them out of summaries. Rule P6 resolves this for safety; the cost is less precise summaries for people who could safely see numbers. The figures layer (P7) recovers part of it.
- Honest certainty lowers trust a little [P21]. Nouri accepts that.

---

## References

PubMed items give PMID and DOI; "abstract" means only the abstract was read. All accessed 2026-12-17.

- [P1] Sørensen K, Pelikan JM, Röthlin F, et al. Health literacy in Europe: comparative results of the European health literacy survey (HLS-EU). Eur J Public Health. 2015;25(6):1053-8. PMID 25843827. DOI [10.1093/eurpub/ckv043](https://doi.org/10.1093/eurpub/ckv043). https://pubmed.ncbi.nlm.nih.gov/25843827/ (abstract)
- [P2] WHO Regional Office for Europe. Health information often difficult to interpret across the European Region, WHO survey shows. News, 30 September 2021. https://www.who.int/europe/news/item/30-09-2021-health-information-often-difficult-to-interpret-across-the-european-region--who-survey-shows (opened)
- [P3] Pelikan JM, Link T, Straßmayr C, et al.; HLS19 Consortium. Measuring comprehensive, general health literacy in the general adult population: the development and validation of the HLS19-Q12 instrument in seventeen countries. Int J Environ Res Public Health. 2022;19(21):14129. PMID 36361025. DOI [10.3390/ijerph192114129](https://doi.org/10.3390/ijerph192114129). https://pubmed.ncbi.nlm.nih.gov/36361025/ (abstract)
- [P4] Metanmo S, Finbråten HS, Bøggild H, et al.; HLS19 Consortium. Communicative health literacy and associated variables in nine European countries: results from the HLS19 survey. Sci Rep. 2024;14(1):30245. PMID 39632907. DOI [10.1038/s41598-024-79327-w](https://doi.org/10.1038/s41598-024-79327-w). https://pubmed.ncbi.nlm.nih.gov/39632907/ (abstract)
- [P5] Pop OM, Brînzaniuc A, Sirlincan EO, Baba CO, Chereches RM. Assessing health literacy in rural settings: a pilot study in rural areas of Cluj County, Romania. Glob Health Promot. 2013;20(4):35-43. PMID 24307167. DOI [10.1177/1757975913502686](https://doi.org/10.1177/1757975913502686). https://pubmed.ncbi.nlm.nih.gov/24307167/ (abstract)
- [P6] Voicu B, Prisada RM, Mihai LT. Health literacy, misinformation and the willingness to use falsified medicines: evidence from a national survey. Res Social Adm Pharm. 2026. PMID 42926169. DOI [10.1016/j.sapharm.2026.10.154](https://doi.org/10.1016/j.sapharm.2026.10.154). https://pubmed.ncbi.nlm.nih.gov/42926169/ (abstract)
- [P7] Daraz L, Morrow AS, Ponce OJ, et al. Readability of online health information: a meta-narrative systematic review. Am J Med Qual. 2018;33(5):487-92. PMID 29345143. DOI [10.1177/1062860617751639](https://doi.org/10.1177/1062860617751639). https://pubmed.ncbi.nlm.nih.gov/29345143/ (abstract)
- [P8] Sheridan SL, Halpern DJ, Viera AJ, Berkman ND, Donahue KE, Crotty K. Interventions for individuals with low health literacy: a systematic review. J Health Commun. 2011;16 Suppl 3:30-54. PMID 21951242. DOI [10.1080/10810730.2011.604391](https://doi.org/10.1080/10810730.2011.604391). https://pubmed.ncbi.nlm.nih.gov/21951242/ (abstract)
- [P9] Peters E, Dieckmann N, Dixon A, Hibbard JH, Mertz CK. Less is more in presenting quality information to consumers. Med Care Res Rev. 2007;64(2):169-90. PMID 17406019. DOI [10.1177/10775587070640020301](https://doi.org/10.1177/10775587070640020301). https://pubmed.ncbi.nlm.nih.gov/17406019/ (abstract)
- [P10] Glenton C, Santesso N, Rosenbaum S, et al. Presenting the results of Cochrane systematic reviews to a consumer audience: a qualitative study. Med Decis Making. 2010;30(5):566-77. PMID 20643912. DOI [10.1177/0272989X10375853](https://doi.org/10.1177/0272989X10375853). https://pubmed.ncbi.nlm.nih.gov/20643912/ (abstract)
- [P11] Santesso N, Rader T, Nilsen ES, et al. A summary to communicate evidence from systematic reviews to the public improved understanding and accessibility of information: a randomized controlled trial. J Clin Epidemiol. 2015;68(2):182-90. PMID 25034199. DOI [10.1016/j.jclinepi.2014.04.009](https://doi.org/10.1016/j.jclinepi.2014.04.009). https://pubmed.ncbi.nlm.nih.gov/25034199/ (abstract)
- [P12] Buljan I, Malički M, Wager E, et al. No difference in knowledge obtained from infographic or plain language summary of a Cochrane systematic review: three randomized controlled trials. J Clin Epidemiol. 2018;97:86-94. PMID 29269021. DOI [10.1016/j.jclinepi.2017.12.003](https://doi.org/10.1016/j.jclinepi.2017.12.003). https://pubmed.ncbi.nlm.nih.gov/29269021/ (abstract)
- [P13] Šuto J, Marušić A, Buljan I. Linguistic analysis of plain language summaries and corresponding scientific summaries of Cochrane systematic reviews about oncology interventions. Cancer Med. 2023;12(9):10950-60. PMID 36951519. DOI [10.1002/cam4.5825](https://doi.org/10.1002/cam4.5825). https://pubmed.ncbi.nlm.nih.gov/36951519/ (abstract)
- [P14] Bralić N, Mijatović A, Marušić A, Buljan I. Conclusiveness, readability and textual characteristics of plain language summaries from medical and non-medical organizations: a cross-sectional study. Sci Rep. 2024;14(1):6016. PMID 38472285. DOI [10.1038/s41598-024-56727-6](https://doi.org/10.1038/s41598-024-56727-6). https://pubmed.ncbi.nlm.nih.gov/38472285/ (abstract)
- [P15] Santesso N, Glenton C, Dahm P, et al. GRADE guidelines 26: informative statements to communicate the findings of systematic reviews of interventions. J Clin Epidemiol. 2020;119:126-35. PMID 31711912. DOI [10.1016/j.jclinepi.2019.10.014](https://doi.org/10.1016/j.jclinepi.2019.10.014). https://pubmed.ncbi.nlm.nih.gov/31711912/ (abstract)
- [P16] Parahiba SM, Dorneles G, Stein C, et al. Informative statements to communicate the findings of systematic reviews of interventions: cross-cultural translation of GRADE plain language into Portuguese language. J Clin Epidemiol. 2025;187:111923. PMID 40816437. DOI [10.1016/j.jclinepi.2025.111923](https://doi.org/10.1016/j.jclinepi.2025.111923). https://pubmed.ncbi.nlm.nih.gov/40816437/ (abstract)
- [P17] Akl EA, Oxman AD, Herrin J, et al. Using alternative statistical formats for presenting risks and risk reductions. Cochrane Database Syst Rev. 2011;(3):CD006776. PMID 21412897. DOI [10.1002/14651858.CD006776.pub2](https://doi.org/10.1002/14651858.CD006776.pub2). https://pubmed.ncbi.nlm.nih.gov/21412897/ (abstract)
- [P18] Büchter RB, Fechtelpeter D, Knelangen M, Ehrlich M, Waltering A. Words or numbers? Communicating risk of adverse effects in written consumer health information: a systematic review and meta-analysis. BMC Med Inform Decis Mak. 2014;14:76. PMID 25155972. DOI [10.1186/1472-6947-14-76](https://doi.org/10.1186/1472-6947-14-76). https://pubmed.ncbi.nlm.nih.gov/25155972/ (abstract)
- [P19] Galesic M, Garcia-Retamero R, Gigerenzer G. Using icon arrays to communicate medical risks: overcoming low numeracy. Health Psychol. 2009;28(2):210-6. PMID 19290713. DOI [10.1037/a0014474](https://doi.org/10.1037/a0014474). https://pubmed.ncbi.nlm.nih.gov/19290713/ (abstract)
- [P20] van der Bles AM, van der Linden S, Freeman ALJ, Spiegelhalter DJ. The effects of communicating uncertainty on public trust in facts and numbers. Proc Natl Acad Sci U S A. 2020;117(14):7672-83. PMID 32205438. DOI [10.1073/pnas.1913678117](https://doi.org/10.1073/pnas.1913678117). https://pubmed.ncbi.nlm.nih.gov/32205438/ (abstract)
- [P21] Schneider CR, Freeman ALJ, Spiegelhalter D, van der Linden S. The effects of quality of evidence communication on perception of public health information about COVID-19: two randomised controlled trials. PLoS One. 2021;16(11):e0259048. PMID 34788299. DOI [10.1371/journal.pone.0259048](https://doi.org/10.1371/journal.pone.0259048). https://pubmed.ncbi.nlm.nih.gov/34788299/ (abstract)
- [P22] Recchia G, Schneider CR, Freeman ALJ. How do the UK public interpret COVID-19 test results? Comparing the impact of official information about results and reliability used in the UK, USA and New Zealand: a randomised controlled trial. BMJ Open. 2021;11(5):e047731. PMID 34016665. DOI [10.1136/bmjopen-2020-047731](https://doi.org/10.1136/bmjopen-2020-047731). https://pubmed.ncbi.nlm.nih.gov/34016665/ (abstract)
- [P23] Eysenbach G, Köhler C. How do consumers search for and appraise health information on the world wide web? Qualitative study using focus groups, usability tests, and in-depth interviews. BMJ. 2002;324(7337):573-7. PMID 11884321. DOI [10.1136/bmj.324.7337.573](https://doi.org/10.1136/bmj.324.7337.573). https://pubmed.ncbi.nlm.nih.gov/11884321/ (abstract)
- [P24] Sbaffi L, Rowley J. Trust and credibility in web-based health information: a review and agenda for future research. J Med Internet Res. 2017;19(6):e218. PMID 28630033. DOI [10.2196/jmir.7579](https://doi.org/10.2196/jmir.7579). https://pubmed.ncbi.nlm.nih.gov/28630033/ (abstract)
- [P25] Maggio LA, Steinberg RM, Piccardi T, Willinsky JM. Reader engagement with medical content on Wikipedia. eLife. 2020;9:e52426. PMID 32142406. DOI [10.7554/eLife.52426](https://doi.org/10.7554/eLife.52426). https://pubmed.ncbi.nlm.nih.gov/32142406/ (abstract)
- [P26] Lustria MLA, Noar SM, Cortese J, Van Stee SK, Glueckauf RL, Lee J. A meta-analysis of web-delivered tailored health behavior change interventions. J Health Commun. 2013;18(9):1039-69. PMID 23750972. DOI [10.1080/10810730.2013.768727](https://doi.org/10.1080/10810730.2013.768727). https://pubmed.ncbi.nlm.nih.gov/23750972/ (abstract)
- [P27] Carey A, Yang Q, DeLuca L, Toro-Ramos T, Kim Y, Michaelides A. The relationship between weight loss outcomes and engagement in a mobile behavioral change intervention: retrospective analysis. JMIR Mhealth Uhealth. 2021;9(11):e30622. PMID 34747706. DOI [10.2196/30622](https://doi.org/10.2196/30622). https://pubmed.ncbi.nlm.nih.gov/34747706/ (abstract)
- [P28] Michaelides A, Major J, Pienkosz E, Wood M, Kim Y, Toro-Ramos T. Usefulness of a novel mobile diabetes prevention program delivery platform with human coaching: 65-week observational follow-up. JMIR Mhealth Uhealth. 2018;6(5):e93. PMID 29724709. DOI [10.2196/mhealth.9161](https://doi.org/10.2196/mhealth.9161). https://pubmed.ncbi.nlm.nih.gov/29724709/ (abstract)
- [P29] Spronk I, Kullen C, Burdon C, O'Connor H. Relationship between nutrition knowledge and dietary intake. Br J Nutr. 2014;111(10):1713-26. PMID 24621991. DOI [10.1017/S0007114514000087](https://doi.org/10.1017/S0007114514000087). https://pubmed.ncbi.nlm.nih.gov/24621991/ (abstract)
- [P30] Lawson PJ, Flocke SA. Teachable moments for health behavior change: a concept analysis. Patient Educ Couns. 2009;76(1):25-30. PMID 19110395. DOI [10.1016/j.pec.2008.11.002](https://doi.org/10.1016/j.pec.2008.11.002). https://pubmed.ncbi.nlm.nih.gov/19110395/ (abstract)
- [P31] Khoong EC, Steinbrook E, Brown C, Fernandez A. Assessing the use of Google Translate for Spanish and Chinese translations of emergency department discharge instructions. JAMA Intern Med. 2019;179(4):580-2. PMID 30801626. DOI [10.1001/jamainternmed.2018.7653](https://doi.org/10.1001/jamainternmed.2018.7653). https://pmc.ncbi.nlm.nih.gov/articles/PMC6450297/ (research letter; key results read in PMC full text)
- [P32] Khan M, Dave A, Benton M, Moss N, Kaler MK. Health literacy interventions for pregnant women with limited language proficiency in the country they live in: a systematic review. BMC Public Health. 2024;24(1):3287. PMID 39592991. DOI [10.1186/s12889-024-20747-8](https://doi.org/10.1186/s12889-024-20747-8). https://pubmed.ncbi.nlm.nih.gov/39592991/ (abstract)
- [P33] Ryan KA, Smith SN, Yocum AK, et al. The Life Goals self-management mobile app for bipolar disorder: consumer feasibility, usability, and acceptability study. JMIR Form Res. 2021;5(12):e32450. PMID 34898452. DOI [10.2196/32450](https://doi.org/10.2196/32450). https://pubmed.ncbi.nlm.nih.gov/34898452/ (abstract)

Cited from other Nouri files (not re-read here): 05 [13], [14], S1, S8; 04 [87]; conditions [N18], [N19], §3.3, §7; other-and-model [O20]; design/01 Summary 2 and C5; design/03 A8, A8.4, A8.5, A8.6, [P1]–[P4]; decisions 0000, 0003, 0011, 0012, 0015.

---

## Review (2026-12-17)

An adversarial check of the citations, made the same day by a second agent. Each source below was re-opened through PubMed (article metadata and abstract). The checks: the PMID and DOI point to the paper named; the number and the population match the abstract; the grade follows `research/behaviour/README.md`.

**Checked, correct as written (PMID, DOI, numbers, population):** [P1] Sørensen (8 countries, n = 8,000, 12% / 47%, 29–62%); [P5] Pop (4 villages, mean age 56, 2010); [P6] Voicu (n = 1,200 Romanian adults, 2024); [P7] Daraz (157 studies, 7,891 websites, grade 10–15); [P8] Sheridan (38 studies); [P9] Peters (three studies, low numeracy); [P10] Glenton (34 people, 4 countries; "probably"/"may" partly understood); [P11] Santesso (n = 143, 5 countries, 53% vs 18%, median 3 vs 1); [P12] Buljan (n = 171 / 99 / 64; d = 0.48, 0.46); [P13] Šuto (275 summaries, SMOG 13.0); [P14] Bralić (8,638 summaries, 15.51 years, 8.40% conclusive); [P15] GRADE 26 (110 producers and users, >60%); [P17] Akl (35 studies, SMD 0.69, 0.02, 0.41, 0.66; moderate certainty); [P18] Büchter (10 RCTs, 3–54% vs 2–20%, MD 0.48); [P19] Galesic (n = 59 aged 62–77, n = 112); [P20] van der Bles (5 experiments, n = 5,780); [P21] Schneider (2 RCTs, n = 2,140, d = 0.25, 0.19, 0.18); [P22] Recchia (n = 1,744); [P25] Maggio; [P27] Carey (n = 11,252, weeks 9–52, Noom authors); [P29] Spronk; [P33] Ryan (n = 28; 35%, 22%).

**Fixed in place:**
- Summary 2: 53% vs 18% "more than doubled" understanding; it nearly tripled it. Corrected.
- 4.1 [P17]: the Cochrane review included randomised *and* non-randomised controlled studies, and no comparison measured behaviour. Both now stated. Kept A because GRADE certainty is moderate and the review is Cochrane; under a strict reading of the README ("meta-analyses of RCTs") this is borderline A/B. It does not change rules P6 or P7, which also rest on [P18] (10 RCTs, A).
- 7.4 [P28]: "self-monitoring actions, *not lessons*, predicted weight loss" was not in the abstract; the abstract only says self-monitoring actions predicted weight loss. Also, "people who read more lessons lost more weight" was a loose reading of groups defined by lessons read. Rewritten to match the abstract.

**Grade notes, not changed:** 1.8 [P7] is graded B for "materials miss the target", from a systematic review of 157 consistent cross-sectional studies (the README's "strong, consistent studies"); a strict reader could call it C. [P9], [P19] and [P20] are randomised experiments graded B, consistent with each other.

**Could not be checked:** [P2] (WHO Europe news page; not re-opened), [P3], [P4], [P16], [P23], [P24], [P26] (same paper as file 01 [L1], checked there), [P30], [P31] (PMC full text not re-read), [P32]. The items under "Unverified" (HLS19 country list, Piccardi 2020, Cochrane template, Eurostat) remain unverified. The cross-file citations (05, 04, conditions, other-and-model, design/01, design/03) were not re-checked here.

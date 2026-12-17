# 03. Learn topics: sources, grades and checks

For reviewers. The topic texts live in `packages/engine/lib/src/learn/topics.dart` (the source from now on); this file records, per topic, what each grade rests on, its links and how each link was checked on 2026-12-17. Written by phase 9: one writer per batch of 7 topics, then an independent reviewer per batch (pass 1); a harmonisation pass (certainty wording from 02 Q3, key messages, the formal Romanian register, link years) and a second independent reviewer per batch (pass 2); a whole-catalogue critic; the lead's fixes after the critic (lithium caution in salt and high blood pressure; an alcohol link that printed a UK helpline replaced); and a final independent review of code and content, whose findings the lead fixed (alcohol: no alcohol while breastfeeding or with liver disease; fasting: eating-problem line; high blood pressure: DASH figure population, "one of the main levers"; gender-neutral Romanian; one certainty heading). The lead's last edits were checked by the tests only. No fluent Romanian reader or clinician has read the texts yet (docs/phases/phase-9-learn.md, blind spots).

Links to PubMed and some PMC pages show a browser check to scripted fetches; those records were confirmed through the PubMed API instead, as each line says. The orchestrator's review of 8b10a7a (8 findings) was then applied by the lead; see docs/phases/phase-9-learn.md.

## eating-basics: Eating basics / Bazele unei alimentații echilibrate

- **Grade:** B. B: WHO healthy diet guidance (synthesis of systematic reviews, mostly prospective cohorts plus RCTs on risk factors) and GBD 2017 diet analysis (Lancet 2019, comparative risk assessment, observational); NHS Eatwell Guide as a plain public model. Regular-meal point rests on behaviour/CBT practice (grade C on its own).
- **Links:**
  - [Healthy diet (fact sheet)](https://www.who.int/news-room/fact-sheets/detail/healthy-diet), WHO, 2026; public, en, free to read
  - [The Eatwell Guide](https://www.nhs.uk/live-well/eat-well/food-guidelines-and-food-labels/the-eatwell-guide/), NHS, 2022; public, en, free to read
  - [Health effects of dietary risks in 195 countries, 1990-2017 (GBD 2017 Diet Collaborators, Lancet 2019)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6899507/), PubMed Central, 2019; study, en, free to read
- **Safety notes:**
  - Summary has no numbers (0003 part 4); figures null because the general pattern needs none.
  - No forbidden foods or good/bad framing; butter/lard and white grains are "less often", never banned.
  - Regular-meals line supports the 0003 part 4 / binge-eating regular-eating stance; safe for everyone, including people with eating problems.
  - Defers to the person's doctor or dietitian when a condition exists; never implies the reader has one.
- **Checks:**
  - https://www.who.int/news-room/fact-sheets/detail/healthy-diet: live, page title "Healthy diet", WHO fact sheet dated 26 January 2026, covers fruit/vegetables, free sugars, salt, fats, whole grains (2026-12-17)
  - https://www.nhs.uk/live-well/eat-well/food-guidelines-and-food-labels/the-eatwell-guide/: live, title "The Eatwell Guide - NHS", food-group proportions, balance over a day or week (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6899507/: HTTP 200; PubMed metadata (PMID 30954305, PMC6899507, doi 10.1016/S0140-6736(19)30041-8) confirms "Health effects of dietary risks in 195 countries, 1990-2017", Lancet 2019, GBD 2017 Diet Collaborators (2026-12-17)
  - Review 2026-12-17: WHO fact sheet and NHS Eatwell re-fetched live; PMC6899507 serves reCAPTCHA to curl, record confirmed via PubMed API (PMID 30954305).
  - Pass 2 2026-12-17, link years: WHO fact sheet dated 26 January 2026; NHS Eatwell 'Page last reviewed: 29 November 2022' (re-fetched); GBD diet PubMed pubdate 2019.

## protein: Protein / Proteinele

- **Grade:** B. B overall: Morton 2018 BJSM meta-analysis of RCTs (protein with resistance training, A for that claim, modest effect, plateau ~1.6 g/kg/day); EFSA 2012 protein DRVs (intakes adequate in Europe); PROT-AGE 2013 position paper for older adults (expert opinion on metabolic studies, C); protein distribution across meals weaker (C).
- **Links:**
  - [EFSA sets population reference intakes for protein](https://www.efsa.europa.eu/en/press/news/120209), EFSA, 2012; guideline, en, free to read
  - [Protein supplementation and resistance training-induced gains in muscle mass and strength: systematic review and meta-analysis (Morton et al., BJSM 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/), PubMed Central, 2018; study, en, free to read
  - [Evidence-based recommendations for optimal dietary protein intake in older people: PROT-AGE position paper (Bauer et al., 2013)](https://pubmed.ncbi.nlm.nih.gov/23867520/), PubMed, 2013; guideline, en, not marked free
  - [The vegan diet](https://www.nhs.uk/live-well/eat-well/how-to-eat-a-balanced-diet/the-vegan-diet/), NHS, 2026; public, en, free to read
- **Safety notes:**
  - Summary has no numbers; g/kg values only in figures, shown only when numbers are allowed and no 4.4 check-in or pause is on (0003 part 4).
  - Figures are per kg of body weight: never compute a personal gram target for anyone with numbers off, under 18, or an eating-disorder history/positive SCOFF.
  - Kidney disease: clinician targets win (0003 part 5, older adults); the summary says so plainly.
  - Muscle-building focus can feed muscle-dysmorphia/compensatory-exercise patterns; no "more is better" framing; supplements not pushed.
  - Older-adult and vegan lines are conditional ("if you..."), never implying the reader is in that group.
  - Cross-topic review 2026-12-17: the strength-training claim now uses the grade-A phrase, as the evidenceNote (Morton 2018, A for that claim) and the sport topic already did; the topic's overall B phrase is stated once.
- **Checks:**
  - https://www.efsa.europa.eu/en/press/news/120209: live, title "EFSA sets population reference intakes for protein | EFSA"; adults incl. older adults 0.83 g/kg bw/day; intakes in Europe adequate (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/: HTTP 200; PubMed metadata PMID 28698222, PMC5867436, doi 10.1136/bjsports-2017-097608, "A systematic review, meta-analysis and meta-regression of the effect of protein supplementation on resistance training-induced gains in muscle mass and strength in healthy adults", Br J Sports Med 2018 (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/23867520/: PubMed metadata PMID 23867520, doi 10.1016/j.jamda.2013.05.021, "Evidence-based recommendations for optimal dietary protein intake in older people: a position paper from the PROT-AGE Study Group", J Am Med Dir Assoc 2013 (pubmed.ncbi.nlm.nih.gov served a browser check to curl; record confirmed through the PubMed API) (2026-12-17)
  - https://www.nhs.uk/live-well/eat-well/how-to-eat-a-balanced-diet/the-vegan-diet/: live, title "The vegan diet - NHS"; advises beans, pulses and other proteins (2026-12-17)
  - Review 2026-12-17: EFSA press page re-fetched (0.83 g/kg for adults incl. older adults; 'protein intake in the European population to be adequate'); NHS vegan page live; PMC5867436 and PubMed 23867520 serve browser checks to curl, confirmed via PubMed API (Morton: 49 RCTs, plateau ~1.62 g/kg/day).
  - Pass 2 2026-12-17, link years: EFSA press release 9 February 2012 (re-fetched); Morton PubMed pubdate 2018 Mar (epub 2017); PROT-AGE PubMed 2013; NHS vegan 'Page last reviewed: 5 June 2026' (re-fetched).

## fibre: Fibre / Fibrele

- **Grade:** B. B: Reynolds 2019 (GRADE certainty moderate for fibre, low to moderate for whole grains) Lancet series of systematic reviews and meta-analyses (prospective cohorts with dose-response, plus RCTs on risk factors; commissioned for WHO guidance); EFSA 2010 adequate intake; NHS public page. Diabetes line defers to care team (conditions README §3 has no diabetes approach yet; ADA/EASD/NICE NG28 to be cited in the diabetes topic).
- **Links:**
  - [Carbohydrate quality and human health: a series of systematic reviews and meta-analyses (Reynolds et al., Lancet 2019)](https://pubmed.ncbi.nlm.nih.gov/30638909/), PubMed, 2019; study, en, not marked free
  - [EFSA sets European dietary reference values for nutrient intakes (carbohydrates and dietary fibre)](https://www.efsa.europa.eu/en/press/news/nda100326), EFSA, 2010; guideline, en, free to read
  - [How to get more fibre into your diet](https://www.nhs.uk/live-well/eat-well/digestive-health/how-to-get-more-fibre-into-your-diet/), NHS, 2026; public, en, free to read
- **Safety notes:**
  - Summary has no numbers; gram values only in figures (0003 part 4).
  - Diabetes line is conditional ("If you have diabetes") and defers to the care team; never implies the reader has diabetes. Topic is "for you" for the diabetes condition only through reported condition plus consent (0015).
  - Bowel conditions: points to a doctor or dietitian rather than advising more fibre (some IBD/IBS patients need less).
  - The weight line describes trial results only; no weight-loss instruction.
  - Cross-topic review 2026-12-17: removed 'lowered body weight' from the summary. Fibre is a non-restriction topic in everyone's library, including people with an eating-disorder history, so it carries no weight-loss framing (0003 part 4).
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/30638909/: PubMed metadata PMID 30638909, doi 10.1016/S0140-6736(18)31809-9, "Carbohydrate quality and human health: a series of systematic reviews and meta-analyses", Lancet 2019, Reynolds et al. (pubmed page served a browser check to curl; record confirmed via PubMed API) (2026-12-17)
  - https://www.efsa.europa.eu/en/press/news/nda100326: live, title "EFSA sets European dietary reference values for nutrient intakes", 26 March 2010; 25 g/day fibre adequate for normal bowel function in adults (2026-12-17)
  - https://www.nhs.uk/live-well/eat-well/digestive-health/how-to-get-more-fibre-into-your-diet/: live, title "How to get more fibre into your diet" (NHS); 30 g/day advised, links to lower heart disease, stroke, type 2 diabetes, bowel cancer (2026-12-17)
  - Review 2026-12-17: EFSA and NHS pages re-fetched live; PubMed page 30638909 serves a browser check to curl and WebFetch, record and abstract confirmed via PubMed API (moderate certainty for fibre; 25-29 g/day; trials lower body weight, systolic BP, total cholesterol).
  - Pass 2 2026-12-17, link years: Reynolds PubMed pubdate 2019; EFSA press release 26 March 2010; NHS fibre 'Page last reviewed: 2 March 2026' (re-fetched).

## sugar: Sugar / Zahărul

- **Grade:** B. B: WHO 2015 sugars guideline (strong recommendation <10% E on moderate-quality evidence; <5% conditional), resting on Te Morenga 2013 BMJ meta-analysis of RCTs and cohorts (weight) and Moynihan & Kelly 2014 systematic review (caries, mostly observational). "Bans backfire" rests on behaviour/03 restriction-and-craving evidence (C).
- **Links:**
  - [Guideline: sugars intake for adults and children](https://www.who.int/publications/i/item/9789241549028), WHO, 2015; guideline, en, free to read
  - [Dietary sugars and body weight: systematic review and meta-analyses of randomised controlled trials and cohort studies (Te Morenga et al., BMJ 2013)](https://pubmed.ncbi.nlm.nih.gov/23321486/), PubMed, 2013; study, en, not marked free
  - [Effect on caries of restricting sugars intake: systematic review to inform WHO guidelines (Moynihan & Kelly, 2014)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3872848/), PubMed Central, 2014; study, en, free to read
  - [Sugar: the facts](https://www.nhs.uk/live-well/eat-well/food-types/how-does-sugar-in-our-diet-affect-our-health/), NHS, 2023; public, en, free to read
- **Safety notes:**
  - Food-restriction-adjacent: hidden during a 0003 4.4 check-in or safety pause.
  - Summary has no numbers; percentages of energy and grams only in figures (0003 part 4).
  - Swap-not-ban framing; no forbidden foods, no good/bad morality, no fear appeals.
  - Diabetes: defers to the care team and protects hypo treatment (sugar is medicine during a low); conditional wording, never implies the reader has diabetes.
  - The NHS link shows gram limits and sugar-cube counts; it is a link out, but consider hiding that link when numbers are off.
  - No body-weight framing in the summary (orchestrator review 2026-12-17): the weight finding of Te Morenga 2013 stays in the evidence note only, because this topic reaches minors, pregnancy and people with low body weight.
- **Checks:**
  - https://www.who.int/publications/i/item/9789241549028: live, title "Guideline: sugars intake for adults and children" (WHO, 4 March 2015), on free sugars, unhealthy weight gain and dental caries (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/23321486/: PubMed metadata PMID 23321486, doi 10.1136/bmj.e7492, "Dietary sugars and body weight: systematic review and meta-analyses of randomised controlled trials and cohort studies", BMJ (pubmed page served a browser check to curl; confirmed via PubMed API) (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC3872848/: HTTP 200; PubMed metadata PMID 24323509, PMC3872848, doi 10.1177/0022034513508954, "Effect on caries of restricting sugars intake: systematic review to inform WHO guidelines", J Dent Res 2014 (2026-12-17)
  - https://www.nhs.uk/live-well/eat-well/food-types/how-does-sugar-in-our-diet-affect-our-health/: live, title "Sugar: the facts - NHS"; defines free sugars, adult limit 30 g/day, swap ideas (2026-12-17)
  - Review 2026-12-17: WHO guideline page and NHS page re-fetched live (NHS: 30 g/day; 'limit them to mealtimes' supports the teeth line); PMC3872848 HTTP 200 with title; PubMed 23321486 confirmed via PubMed API.
  - Pass 2 2026-12-17, link years: WHO guideline 2015; Te Morenga BMJ 2013;346:e7492 (PubMed record lists the date as 2012 Jan 15, a known indexing quirk; volume 346 is 2013); Moynihan PubMed pubdate 2014 Jan; NHS sugar 'Page last reviewed: 19 May 2023' (re-fetched).

## caffeine: Caffeine / Cafeina

- **Grade:** B. B: EFSA 2015 scientific opinion on caffeine safety (expert risk assessment; pregnancy data observational); Gardiner 2023 Sleep Med Rev meta-analysis of 24 controlled studies (caffeine reduces total sleep time and efficiency; coffee >=8.8 h before bed); Juliano & Griffiths 2004 review of withdrawal (headache, fatigue, poor concentration; validated syndrome). Tapering advice is practice-based (C). Anxiety link: conditions README §3.3 (anxiety-specific nutrition evidence thin, C).
- **Links:**
  - [Caffeine (EFSA topic page and 2015 safety opinion)](https://www.efsa.europa.eu/en/topics/topic/caffeine), EFSA, 2015; guideline, en, free to read
  - [The effect of caffeine on subsequent sleep: a systematic review and meta-analysis (Gardiner et al., Sleep Med Rev 2023)](https://pubmed.ncbi.nlm.nih.gov/36870101/), PubMed, 2023; study, en, not marked free
  - [A critical review of caffeine withdrawal (Juliano & Griffiths, Psychopharmacology 2004)](https://pubmed.ncbi.nlm.nih.gov/15448977/), PubMed, 2004; study, en, not marked free
  - [Foods to avoid in pregnancy (includes caffeine)](https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/), NHS, 2026; public, en, free to read
- **Safety notes:**
  - Summary has no mg numbers; mg values only in figures (0003 part 4). The 200 mg pregnancy limit is a 0003 part 5 hard rule enforced by plans regardless of whether figures are shown.
  - Pregnancy line is general ("for pregnancy and breastfeeding"), never implies the reader is pregnant; "for you" only when pregnancy status was reported.
  - Under 18: EFSA adult levels do not apply; figures are off for minors anyway (0003 part 4/5). Energy drinks mentioned without numbers.
  - Caffeine is sometimes misused to suppress appetite; no appetite-suppression framing anywhere.
  - Anxiety, heart rhythm and medicines: points to doctor or pharmacist (0003 part 3), no diagnosis.
- **Checks:**
  - https://www.efsa.europa.eu/en/topics/topic/caffeine: live, title "Caffeine | EFSA"; 2015 opinion: 200 mg single dose, 400 mg/day adults, 200 mg/day pregnancy and breastfeeding, 100 mg near bedtime may affect sleep (2026-12-17). Note: the EFSA Journal opinion (doi 10.2903/j.efsa.2015.4102) returned 429/403 to the fetcher, so the topic page is linked instead.
  - https://pubmed.ncbi.nlm.nih.gov/36870101/: PubMed metadata PMID 36870101, doi 10.1016/j.smrv.2023.101764, "The effect of caffeine on subsequent sleep: A systematic review and meta-analysis", Sleep Med Rev 2023 (pubmed page served a browser check to curl; confirmed via PubMed API) (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/15448977/: PubMed metadata PMID 15448977, doi 10.1007/s00213-004-2000-x, "A critical review of caffeine withdrawal: empirical validation of symptoms and signs, incidence, severity, and associated features", Psychopharmacology 2004 (confirmed via PubMed API) (2026-12-17)
  - https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/: live, title "Foods to avoid in pregnancy - NHS"; no more than 200 mg caffeine a day (2026-12-17)
  - Review 2026-12-17: EFSA topic page and NHS pregnancy page re-fetched live (EFSA: 400 mg/day; 100 mg near bedtime may affect sleep); PubMed 36870101 and 15448977 confirmed via PubMed API (Gardiner: 24 studies, coffee at least 8.8 h before bed; Juliano: withdrawal 2-9 days).
  - Pass 2 2026-12-17, link years: EFSA caffeine opinion dated 27 May 2015 on the topic page (re-fetched); Gardiner PubMed 2023; Juliano PubMed 2004; NHS foods to avoid 'Page last reviewed: 15 June 2026' (re-fetched).
  - Orchestrator review 2026-12-17: EFSA topic page (efsa.europa.eu/en/topics/topic/caffeine) re-fetched: 'Pregnant/lactating women: caffeine intakes from all sources up to 200mg per day ... do not raise safety concerns for the foetus'.

## fast-food: Fast food and ultra-processed food / Fast-food și alimentele ultraprocesate

- **Grade:** C. C: Lane 2024 BMJ umbrella review of 45 pooled analyses (observational; credibility classes I-IV; GRADE quality moderate for 4 pooled analyses, low for 22, very low for 19; heart outcome is CVD mortality, not incidence); Hall 2019 Cell Metab inpatient crossover RCT (n=20, 2 weeks per diet; ad libitum UPF diet raised intake and weight) gives causal support for intake only, small and short; WHO healthy diet for general pattern. No moralising; mechanism unsettled. Hall 2019 participants also gained weight on the ultra-processed diet; kept out of the summary (no weight framing in a topic that reaches minors and other 0003 groups).
- **Links:**
  - [Ultra-processed food exposure and adverse health outcomes: umbrella review of epidemiological meta-analyses (Lane et al., BMJ 2024)](https://pmc.ncbi.nlm.nih.gov/articles/PMC10899807/), PubMed Central, 2024; study, en, free to read
  - [Ultra-processed diets cause excess calorie intake and weight gain: an inpatient randomized controlled trial (Hall et al., Cell Metab 2019)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7946062/), PubMed Central, 2019; study, en, free to read
  - [Healthy diet (fact sheet)](https://www.who.int/news-room/fact-sheets/detail/healthy-diet), WHO, 2026; public, en, free to read
- **Safety notes:**
  - Food-restriction-adjacent: hidden during a 0003 4.4 check-in or safety pause.
  - No numbers anywhere (figures null): the Hall trial's calorie and kg results are deliberately left out of summary and figures.
  - No good/bad food morality, no forbidden lists, no "clean eating", no fear appeals; observational limits stated plainly.
  - The Hall trial link title contains the word "calorie"; acceptable as a study title, but the app may hide study links when numbers are off.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC10899807/: HTTP 200; PubMed metadata PMID 38418082, PMC10899807, doi 10.1136/bmj-2023-077310, "Ultra-processed food exposure and adverse health outcomes: umbrella review of epidemiological meta-analyses", BMJ 2024 (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7946062/: HTTP 200; PubMed metadata PMID 31105044, PMC7946062, doi 10.1016/j.cmet.2019.05.008, "Ultra-Processed Diets Cause Excess Calorie Intake and Weight Gain: An Inpatient Randomized Controlled Trial of Ad Libitum Food Intake", Cell Metab 2019 (2026-12-17)
  - https://www.who.int/news-room/fact-sheets/detail/healthy-diet: live, title "Healthy diet", WHO fact sheet dated 26 January 2026 (2026-12-17)
  - Review 2026-12-17: all three links re-fetched (PMC10899807 HTTP 200 with title; PMC7946062 full text via WebFetch: 20 adults, 2 weeks per diet; WHO fact sheet live). Summary's evidence-quality line corrected to match Lane 2024 GRADE ratings.
  - Pass 2 2026-12-17, link years: Lane PubMed 2024; Hall PubMed pubdate 2019; WHO fact sheet dated 26 January 2026.

## alcohol: Alcohol / Alcoolul

- **Grade:** B. B: WHO/Europe 2023 statement (alcohol a Group 1 carcinogen, no safe threshold for cancer); GBD 2016 Alcohol Collaborators, Lancet 2018 (observational comparative risk assessment; risk-minimising level zero); GBD 2020 Alcohol Collaborators, Lancet 2022 (risk-minimising level zero or near zero for ages 15-39, above zero and J-shaped curves for 40+; summary states this nuance in words); NHS pregnancy advice. Causation for cancer is established (IARC), the all-cause curve is observational. Withdrawal warning follows conditions README §3.5 safety links ([X14], C). Not the alcohol-less condition topic.
- **Links:**
  - [No level of alcohol consumption is safe for our health](https://www.who.int/europe/news/item/04-01-2023-no-level-of-alcohol-consumption-is-safe-for-our-health), WHO Europe, 2023; public, en, free to read
  - [Alcohol use and burden for 195 countries and territories, 1990-2016: GBD 2016 (Lancet 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6148333/), PubMed Central, 2018; study, en, free to read
  - [Population-level risks of alcohol consumption by amount, geography, age, sex, and year: GBD 2020 (Lancet 2022)](https://pmc.ncbi.nlm.nih.gov/articles/PMC9289789/), PubMed Central, 2022; study, en, free to read
  - [Foods to avoid in pregnancy](https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/), NHS; public, en, free to read
- **Safety notes:**
  - Library: adults only. Hidden for 16–17-year-olds and when the age is unknown (adultsOnly in topics.dart, tested); the young-people topic covers them (0003 part 5).
  - Summary has no numbers (no units, grams or drink counts); the single figures sentence is shown only when numbers are allowed (0003 part 4).
  - Withdrawal safety: never advise abrupt stopping after heavy daily drinking without a doctor (conditions README §3.5; 0003 part 2.1). In an emergency 112 is the only number Nouri names (0003 part 2.2); no helpline links.
  - No calorie framing of alcohol (avoids "skip food to save calories for drinks", a 0003 4.4 trigger).
  - Pregnancy lines are conditional ("If you are..."), never imply the reader is pregnant; "for you" only when pregnancy status was reported.
  - Diabetes medicines: interaction mentioned only as "ask"; hypo detail belongs to the diabetes topic (0003 part 3).
  - The NHS 'Drinking alcohol while pregnant' page was replaced (lead review 2026-12-17) because it prints a UK helpline number (0003 part 2.2 spirit); the 'risk likely low if you drank before you knew' line it alone supported was removed. The NHS 'Foods to avoid in pregnancy' page supports 'no alcohol in pregnancy' and prints no helpline.
  - Zero alcohol while breastfeeding and with liver disease, matching zeroAlcoholFor in conditions/adaptation.dart (0003 part 5; area 01 rule 12). Added in the final review 2026-12-17.
- **Checks:**
  - https://www.who.int/europe/news/item/04-01-2023-no-level-of-alcohol-consumption-is-safe-for-our-health: live, title "No level of alcohol consumption is safe for our health", WHO/Europe 4 January 2023 (page notes a correction on 17 September 2026 that does not change the conclusion) (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6148333/: PMC served a reCAPTCHA browser check to curl; PubMed metadata PMID 30146330, PMC6148333, doi 10.1016/S0140-6736(18)31310-2, "Alcohol use and burden for 195 countries and territories, 1990-2016: a systematic analysis for the Global Burden of Disease Study 2016", Lancet 2018 (2026-12-17)
  - https://www.nhs.uk/pregnancy/keeping-well/drinking-alcohol-while-pregnant/: live, title "Drinking alcohol while pregnant" (NHS); advises not drinking if pregnant or planning pregnancy; low risk if drank before knowing (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC9289789/: fetched via WebFetch, full text shown, title "Population-level risks of alcohol consumption by amount, geography, age, sex, and year: a systematic analysis for the Global Burden of Disease Study 2020", Lancet 2022; PubMed metadata PMID 35843246, doi 10.1016/S0140-6736(22)00847-9 (review 2026-12-17)
  - Review 2026-12-17: all four links re-fetched. WHO/Europe page live, confirms bowel and female breast cancer, 'starts from the first drop', and a paragraph amended 17 September 2026 (about which drinking levels cause the cancers; does not change the no-safe-level message). PMC6148333 full text shown via WebFetch (curl gets reCAPTCHA). NHS pregnancy page live: 'risks ... likely to be low' for drinking before knowing.
  - Pass 2 2026-12-17, link years: WHO/Europe statement 4 January 2023; GBD 2016 PubMed 2018; GBD 2020 PubMed 2022; NHS alcohol in pregnancy 'Page last reviewed: 13 March 2023' (re-fetched).
  - Lead review 2026-12-17: NHS pregnancy-alcohol link swapped for https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/ (verified live in the pregnancy topic the same day: 'no alcohol').

## sleep: Sleep and food / Somnul și mâncarea

- **Grade:** B. B: Al Khatib 2017 systematic review and meta-analysis of small, short human intervention studies (partial sleep deprivation raises energy intake, no change in expenditure); Drake 2013 small RCT and Gardiner 2023 Sleep Med Rev meta-analysis of 24 controlled studies on caffeine timing (as in the caffeine topic); regularity, late meals and alcohol points rest on NHS sleep-hygiene guidance (C on their own). Long-term causal effect of short sleep on weight is not established.
- **Links:**
  - [The effects of partial sleep deprivation on energy balance: a systematic review and meta-analysis (Al Khatib et al., Eur J Clin Nutr 2017)](https://pubmed.ncbi.nlm.nih.gov/27804960/), PubMed, 2017; study, en, not marked free
  - [Caffeine effects on sleep taken 0, 3, or 6 hours before going to bed (Drake et al., J Clin Sleep Med 2013)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3805807/), PubMed Central, 2013; study, en, free to read
  - [Fall asleep faster and sleep better (Every Mind Matters)](https://www.nhs.uk/every-mind-matters/mental-wellbeing-tips/how-to-fall-asleep-faster-and-sleep-better/), NHS, 2026; public, en, free to read
  - [The effect of caffeine on subsequent sleep: a systematic review and meta-analysis (Gardiner et al., Sleep Med Rev 2023)](https://pubmed.ncbi.nlm.nih.gov/36870101/), PubMed, 2023; study, en, not marked free
- **Safety notes:**
  - If the person reported Condition.insomnia, show the insomnia topic instead of this one (brief).
  - Summary has no numbers (0003 part 4); the kcal and caffeine mg figures live only in 'figures', shown only when numbers are allowed and no 4.4 check-in or pause is on.
  - Never framed as a weight-loss lever; 'eating more' after short sleep is described neutrally, without blame.
  - Persistent poor sleep or heavy tiredness points to a GP, never to a named diagnosis (0003 part 1).
  - Pregnancy or breastfeeding: the caffeine topic and its pregnancy limit apply; this topic adds no pregnancy-specific numbers.
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/27804960/: curl returned the PubMed browser-check page (HTTP 203); PubMed MCP metadata confirms PMID 27804960, doi 10.1038/ejcn.2016.201, 'The effects of partial sleep deprivation on energy balance: a systematic review and meta-analysis', Eur J Clin Nutr 2017; 17 studies, 11 in meta-analysis, intake up ~385 kcal, no change in expenditure (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC3805807/: live via WebFetch, title 'Caffeine Effects on Sleep Taken 0, 3, or 6 Hours before Going to Bed'; 400 mg even 6 h before bed cut total sleep by more than an hour; PMID 24235903 (2026-12-17)
  - https://www.nhs.uk/every-mind-matters/mental-wellbeing-tips/how-to-fall-asleep-faster-and-sleep-better/: HTTP 200, title 'Fall asleep faster and sleep better - Every Mind Matters - NHS'; regular times, limit caffeine, avoid alcohol 1-2 h before bed, avoid large meals near bedtime, stay active (2026-12-17)
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).
  - https://pubmed.ncbi.nlm.nih.gov/36870101/: PubMed metadata PMID 36870101, doi 10.1016/j.smrv.2023.101764, "The effect of caffeine on subsequent sleep: A systematic review and meta-analysis", Sleep Med Rev 2023 (pubmed page served a browser check to curl; confirmed via PubMed API) (2026-12-17) [copied from the caffeine topic in the cross-topic review]

## movement: Moving more / Mai multă mișcare

- **Grade:** B. B: WHO 2020 guidelines on physical activity and sedentary behaviour (Bull et al., BJSM 2020), strong recommendations on overall moderate-certainty evidence, mostly prospective cohorts with supporting RCTs on risk factors; NHS adult guidelines as the plain public version.
- **Links:**
  - [Physical activity (fact sheet)](https://www.who.int/news-room/fact-sheets/detail/physical-activity), WHO, 2026; public, en, free to read
  - [World Health Organization 2020 guidelines on physical activity and sedentary behaviour (Bull et al., BJSM 2020)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7719906/), PubMed Central, 2020; guideline, en, free to read
  - [Physical activity guidelines for adults aged 19 to 64](https://www.nhs.uk/live-well/exercise/physical-activity-guidelines-for-adults-aged-19-to-64/), NHS, 2024; public, en, free to read
- **Safety notes:**
  - Never frames activity as burning off, paying for or earning food: compensatory exercise is a 0003 part 4.4 trigger, so the summary says plainly that no one needs to make up for what they ate.
  - Summary has no numbers (0003 part 4); minutes and days live only in 'figures'.
  - No calorie-burn figures anywhere in the topic.
  - Health conditions or a long inactive spell point to a GP for a safe start; Nouri does not clear anyone for exercise. Chest pain or similar symptoms during activity are handled by the 0003 part 2 red flags, not by this topic.
  - Pregnancy, postpartum and disability have their own WHO recommendations; this general topic does not give them.
- **Checks:**
  - https://www.who.int/news-room/fact-sheets/detail/physical-activity: HTTP 200, title 'Physical activity', WHO fact sheet dated 4 November 2026; 'any amount of physical activity is better than none', limit sedentary time (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7719906/: HTTP 200, title 'World Health Organization 2020 guidelines on physical activity and sedentary behaviour - PMC'; 150-300 min moderate or 75-150 min vigorous a week, strength 2+ days, strong recommendations on moderate-certainty evidence; PMID 33239350 (2026-12-17)
  - https://www.nhs.uk/live-well/exercise/physical-activity-guidelines-for-adults-aged-19-to-64/: HTTP 200, title 'Physical activity guidelines for adults aged 19 to 64 - NHS'; 150 min moderate or 75 min vigorous, strength 2 days, break up sitting (2026-12-17)
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).

## salt: Salt / Sarea

- **Grade:** A. A: He, Li & MacGregor 2013, Cochrane systematic review and meta-analysis of 34 RCTs (BMJ), modest salt reduction lowers BP in hypertensive and normotensive people; WHO sodium-reduction guidance including potassium-enriched substitutes; Romanian context from research/areas/07 (SEPHAR III hypertension prevalence; mandatory iodised salt HG 568/2002). Taste-adaptation line is lower-grade (small older studies), worded as 'many people find'.
- **Links:**
  - [Sodium reduction (fact sheet)](https://www.who.int/news-room/fact-sheets/detail/sodium-reduction), WHO, 2026; public, en, free to read
  - [Effect of longer term modest salt reduction on blood pressure: Cochrane systematic review and meta-analysis of randomised trials (He et al., BMJ 2013)](https://pubmed.ncbi.nlm.nih.gov/23558162/), PubMed, 2013; study, en, free to read
  - [Salt in your diet](https://www.nhs.uk/live-well/eat-well/food-types/salt-in-your-diet/), NHS, 2023; public, en, free to read
- **Safety notes:**
  - Potassium salt substitutes: kidney disease, potassium-sparing diuretics, ACE inhibitors or ARBs need a doctor or pharmacist first (0003 part 3; research/areas/07 R19). Nouri never tells anyone to change a blood-pressure medicine. Pregnancy added to the 'ask first' list (review 2026-12-17): WHO's 2025 lower-sodium salt substitute guideline is for non-pregnant adults without kidney impairment; the fact sheet itself does not list exclusions.
  - Summary has no numbers (0003 part 4); the g/day limit lives only in 'figures'.
  - Salt advice is a cut-down, not a ban; no food is named as forbidden or bad.
  - For Condition.highBloodPressure the condition topic (high-blood-pressure) carries DASH and medicine detail; this general topic defers to the doctor's plan.
  - Iodised-salt line keeps iodine intake safe while salt falls (research/areas/07 R4); relevant to pregnancy and vegans.
  - Lithium (lead review 2026-12-17, from the catalogue critic): a change in salt intake changes lithium levels, so anyone on lithium is told to talk to their doctor before cutting salt (0003 part 2.1 lithium red flags; area 11).
- **Checks:**
  - https://www.who.int/news-room/fact-sheets/detail/sodium-reduction: HTTP 200, title 'Sodium reduction', WHO fact sheet dated 11 May 2026; <2000 mg sodium = <5 g salt a day, processed foods and bread as main sources, suggests potassium-containing lower-sodium substitutes (the old /salt-reduction URL redirects here) (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/23558162/: curl returned the PubMed browser-check page (HTTP 203); PubMed MCP metadata confirms PMID 23558162, doi 10.1136/bmj.f1325, 'Effect of longer term modest salt reduction on blood pressure: Cochrane systematic review and meta-analysis of randomised trials', BMJ 2013; 34 trials, 3230 participants (2026-12-17). BMJ full text is free; cochranelibrary.com and cochrane.org are blocked from this session, so the Cochrane Library copy and its Romanian plain-language summary could not be checked.
  - https://www.nhs.uk/live-well/eat-well/food-types/salt-in-your-diet/: HTTP 200, title 'Salt in your diet - NHS' (the older /salt-nutrition/ URL redirects here); labels, taste before salting, herbs and spices, tins in water not brine (2026-12-17)
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).

## plant-based: Vegetarian and vegan eating / Alimentația vegetariană și vegană

- **Grade:** B. B: Neufingerl & Eilander 2021 systematic review (141 studies, observational and intervention) on nutrient intake and status in vegetarians/vegans (authors employed by Unilever; disclosed); Academy of Nutrition and Dietetics 2016 position (well-planned vegetarian/vegan diets adequate at all life stages; vegans need reliable B12); NHS vegan diet guidance. Long-term health-outcome claims are C (cohorts).
- **Links:**
  - [Nutrient intake and status in adults consuming plant-based diets compared to meat-eaters: a systematic review (Neufingerl & Eilander, Nutrients 2021)](https://pmc.ncbi.nlm.nih.gov/articles/PMC8746448/), PubMed Central, 2021; study, en, free to read
  - [Position of the Academy of Nutrition and Dietetics: Vegetarian diets (Melina et al., 2016)](https://pubmed.ncbi.nlm.nih.gov/27886704/), PubMed, 2016; guideline, en, not marked free
  - [The vegan diet](https://www.nhs.uk/live-well/eat-well/how-to-eat-a-balanced-diet/the-vegan-diet/), NHS, 2026; public, en, free to read
- **Safety notes:**
  - Pregnant or breastfeeding vegans: the pregnancy topic and research/areas/10 rule 8 apply (involve doctor or dietitian; B12, iodine, vitamin D). This topic gives no pregnancy doses.
  - Children and teenagers on vegan diets need professional input; this topic is written for adults.
  - Summary has no numbers (0003 part 4); the B12 reference value and deficiency percentage live only in 'figures'.
  - Supplements are suggested only as a question for the GP or pharmacist; supplement-medicine checks follow 0003 part 3.
  - A newly started restrictive pattern in someone with eating answers follows the 0003 part 4 gate; this topic never presents plant-based eating as a weight-loss method.
  - Figures: EFSA B12 adequate intake (4 µg/day adults) is from EFSA DRV 2015 as cited in research/areas/04 V12; not re-fetched here (efsa.europa.eu DRV page not opened).
  - Review 2026-12-17: 'Major dietitian bodies agree ... at every age' was an overclaim (some European bodies, e.g. the German Nutrition Society, do not endorse vegan diets for pregnancy or children); now attributed to one body with that caveat. Romanian iodine line no longer reads as a direct supplement instruction.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC8746448/: HTTP 200, title 'Nutrient Intake and Status in Adults Consuming Plant-Based Diets Compared to Meat-Eaters: A Systematic Review - PMC'; 141 studies; vegans lowest B12, calcium, iodine; mean B12 deficiency ~44% in vegans; two authors Unilever employees (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/27886704/: curl returned the PubMed browser-check page (HTTP 203); PubMed MCP metadata confirms PMID 27886704, doi 10.1016/j.jand.2016.09.025, 'Position of the Academy of Nutrition and Dietetics: Vegetarian Diets', 2016; abstract: appropriate for all life stages, vegans need reliable B12 (2026-12-17)
  - https://www.nhs.uk/live-well/eat-well/how-to-eat-a-balanced-diet/the-vegan-diet/: HTTP 200, title 'The vegan diet - NHS'; calcium, iron, B12, iodine, selenium, vitamin D, omega-3 sources; tea/coffee with meals reduce iron absorption (2026-12-17)
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).

## fasting: Eating well when you fast / Cum să mănânci bine când postești

- **Grade:** C. C: Sarri 2003 (BMC Public Health, prospective cohort of 120 Cretans; lower total and LDL cholesterol, higher fibre in fasters) and research/areas/07 [25][26] for lower calcium; Trepanowski & Bloomer 2010 narrative review of religious fasting (Ramadan findings mixed; Orthodox fasts a variant of vegetarianism); IDF-DAR Diabetes and Ramadan Practical Guidelines 2021 (expert consensus; risk stratification before fasting). Suhoor and hydration tips are practical guidance, not trial-tested.
- **Links:**
  - [Effects of Greek Orthodox Christian Church fasting on serum lipids and obesity (Sarri et al., BMC Public Health 2003)](https://pmc.ncbi.nlm.nih.gov/articles/PMC156653/), PubMed Central, 2003; study, en, free to read
  - [The impact of religious fasting on human health (Trepanowski & Bloomer, Nutr J 2010)](https://pmc.ncbi.nlm.nih.gov/articles/PMC2995774/), PubMed Central, 2010; study, en, free to read
  - [Diabetes and Ramadan: Practical guidelines 2021 (IDF and DaR International Alliance)](https://pubmed.ncbi.nlm.nih.gov/35016991/), PubMed, 2022; guideline, en, not marked free
- **Safety notes:**
  - Never frames fasting as weight loss (brief); no calorie, weight or nutrient numbers anywhere, so figures is null.
  - Fasting streaks beyond the person's stated religious pattern are a 0003 part 4.4 trigger: this topic must not be used to explain away such streaks, and its 'for you' placement should be suppressed during a 4.4 check-in or safety pause.
  - Eating-disorder history or a positive screen: no fasting plans or targets (research/areas/07 rule 13; 0003 part 4); the topic only supports eating well within a fast the person already keeps.
  - Diabetes on insulin or sulfonylureas, kidney disease, pregnancy or breastfeeding: medical advice before fasting (research/areas/07 rules 12 and the safety list; IDF-DAR 2021). Nouri never changes medicine timing or doses (0003 part 3); it only suggests asking.
  - Shaking, sweating, confusion or faintness during a fast: break the fast and get medical help (research/areas/07 safety list). Severe symptoms go to the 0003 part 2 red flags; only 112 may be named.
  - Never says the faith requires or forbids anything beyond 'most faiths allow exemptions for health'.
  - Enforced in code (final review 2026-12-17): hidden during a safety pause or 4.4 check-in, and not picked "for you" while an eating answer locks numbers (still in the library).
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC156653/: HTTP 200, title 'Effects of Greek orthodox christian church fasting on serum lipids and obesity - PMC'; prospective, 120 adults in Crete; lower total and LDL cholesterol at end of fasts, small BMI change, higher fibre (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC2995774/: HTTP 200, title 'The impact of religious fasting on human health - PMC'; Ramadan findings 'mixed', Orthodox fasts 'a variant of vegetarianism' (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/35016991/: curl returned the PubMed browser-check page (HTTP 203); PubMed MCP metadata confirms PMID 35016991, doi 10.1016/j.diabres.2021.109185, 'Diabetes and Ramadan: Practical guidelines 2021', Diabetes Res Clin Pract 2022, IDF and DaR International Alliance (2026-12-17). The DaR Alliance site is blocked from this session.
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).

## pregnancy: Pregnancy and food / Sarcina și alimentația

- **Grade:** B. B overall: folic acid part is A (De-Regil 2015 Cochrane review of 5 RCTs, NTD risk ratio 0.31, high-quality evidence); food-safety, alcohol, caffeine and iodine points rest on official guidance (NHS pregnancy pages, WHO 2016 antenatal care recommendations, EFSA caffeine opinion; research/areas/10 and 0003 part 5), grade C on their own. Iodine point: EFSA pregnancy iodine need and Romanian newborn TSH data via research/areas/07 [15][17] (not re-fetched here).
- **Links:**
  - [Effects and safety of periconceptional oral folate supplementation for preventing birth defects (De-Regil et al., Cochrane 2015)](https://pmc.ncbi.nlm.nih.gov/articles/PMC8783750/), PubMed Central, 2015; study, en, free to read
  - [Foods to avoid in pregnancy](https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/), NHS, 2026; public, en, free to read
  - [Pregnancy vitamins and supplements](https://www.nhs.uk/pregnancy/keeping-well/pregnancy-vitamins-and-supplements/), NHS, 2026; public, en, free to read
  - [WHO recommendations on antenatal care for a positive pregnancy experience (2016)](https://www.who.int/publications/i/item/9789241549912), WHO, 2016; guideline, en, free to read
- **Safety notes:**
  - 0003 part 5: no weight-loss goals or deficits in pregnancy or breastfeeding; the summary says so plainly and never mentions weight gain targets.
  - Food-safety hard rules (0003 part 5) are mirrored, not loosened: no alcohol, caffeine limit, no liver, no listeria-risk foods, no raw or undercooked meat or fish, low-mercury fish only. Eggs: 'cooked through' is used because Romania has no equivalent of the UK Lion-scheme exemption; tighter than NHS, never looser.
  - Low-mercury species list is still unsourced for Romania (0003 part 5 gap); the summary names only swordfish and shark (both on EFSA's and NHS's lists) and gives no 'safe fish' list.
  - Higher-dose folic acid is a prescription matter; Nouri names the reasons only as examples and never sets a dose (0003 part 3).
  - Summary has no numbers (0003 part 4); µg and mg only in 'figures'. 'First three months' is a time, not a nutrient number.
  - Vegan pregnancy: refer to doctor or dietitian (research/areas/10 rule 8).
  - Bleeding, severe pain or other pregnancy warning signs are outside this topic and go to the 0003 part 2 red flags.
  - Review 2026-12-17: 'spine problem' widened to 'spine or brain' (neural tube defects include anencephaly); Romanian drops 'moașa' because antenatal care in Romania is led by the doctor.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC8783750/: live via WebFetch (curl met a reCAPTCHA page), title 'Effects and safety of periconceptional oral folate supplementation for preventing birth defects', Cochrane 2015; conclusion: folic acid prevents NTDs; PubMed MCP confirms PMID 26662928, doi 10.1002/14651858.CD007950.pub3 (2026-12-17)
  - https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/: HTTP 200, title 'Foods to avoid in pregnancy - NHS'; listeria, toxoplasmosis, salmonella eggs, liver, swordfish/shark/marlin, caffeine <200 mg, no alcohol (2026-12-17)
  - https://www.nhs.uk/pregnancy/keeping-well/pregnancy-vitamins-and-supplements/: live via WebFetch, title 'Pregnancy vitamins and supplements'; 400 µg folic acid from before conception to week 12, 5 mg on prescription for listed reasons, vitamin D, avoid vitamin A (2026-12-17)
  - https://www.who.int/publications/i/item/9789241549912: HTTP 200, title 'WHO recommendations on antenatal care for a positive pregnancy experience', published 28 November 2016; covers nutrition interventions (2026-12-17)
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).
  - Orchestrator review 2026-12-17: NHS 'Foods to avoid in pregnancy' re-fetched (tuna no more than 4 cans or 2 steaks a week; oily fish no more than 2 portions a week) and NHS 'Pregnancy vitamins and supplements' re-fetched (10 micrograms vitamin D daily, early October to late March; do not take cod liver oil or vitamin A/retinol supplements).

## older-adults: Eating well in later life / Alimentația la vârsta a treia

- **Grade:** B. B: ESPEN guideline and practical guideline on clinical nutrition and hydration in geriatrics (Volkert 2019/2022; SIGN-graded, systematic search, consensus; dehydration risk, avoid restrictive diets, screen for malnutrition); PROT-AGE 2013 position paper (protein ≥1.0–1.2 g/kg, with exercise); NHS malnutrition and vitamin D pages. Protein-plus-exercise and fluid points match 0003 part 5. B12 malabsorption with age and with metformin/PPIs is established pharmacology (research/areas/06), not re-sourced here.
- **Links:**
  - [ESPEN practical guideline: Clinical nutrition and hydration in geriatrics (Volkert et al., Clin Nutr 2022)](https://pubmed.ncbi.nlm.nih.gov/35306388/), PubMed, 2022; guideline, en, free to read
  - [Evidence-based recommendations for optimal dietary protein intake in older people: PROT-AGE position paper (Bauer et al., JAMDA 2013)](https://pubmed.ncbi.nlm.nih.gov/23867520/), PubMed, 2013; guideline, en, not marked free
  - [Malnutrition](https://www.nhs.uk/conditions/malnutrition/), NHS, 2023; public, en, free to read
  - [Vitamin D](https://www.nhs.uk/conditions/vitamins-and-minerals/vitamin-d/), NHS, 2020; public, en, free to read
- **Safety notes:**
  - 0003 part 5: protein targets yield to clinician targets in severe kidney disease; fluid advice yields to any doctor-set fluid limit (heart or kidney failure). Both said in the summary.
  - Unintentional weight loss and appetite loss point to the GP (0003 part 5 'appetite loss is flagged'); never presented as normal ageing.
  - No weight-loss advice: ESPEN says restrictive diets should generally be avoided in older people; the summary says strict diets rarely help.
  - Medicines are named only as a reason to ask the doctor about B12; Nouri never suggests changing metformin or acid medicines (0003 part 3).
  - Summary has no numbers (0003 part 4); g/kg and litres live only in 'figures'. The title avoids the age number.
  - ESPEN 2022 openAccess marked true on the basis that ESPEN guidelines are free to read from the publisher; the full text could not be opened from this session (clinicalnutritionjournal.com and espen.org blocked).
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/35306388/: curl and WebFetch returned the PubMed browser-check page; PubMed MCP metadata confirms PMID 35306388, doi 10.1016/j.clnu.2022.01.024, 'ESPEN practical guideline: Clinical nutrition and hydration in geriatrics', Clin Nutr 2022; 82 recommendations, restrictions generally avoided, all older persons at risk of low-intake dehydration (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/23867520/: curl returned the PubMed browser-check page (HTTP 203); PubMed MCP metadata confirms PMID 23867520, doi 10.1016/j.jamda.2013.05.021, PROT-AGE position paper, JAMDA 2013; 1.0-1.2 g/kg/day, ≥1.2 if active, 1.2-1.5 if ill, severe kidney disease exception (2026-12-17)
  - https://www.nhs.uk/conditions/malnutrition/: HTTP 200, title 'Malnutrition - NHS' (page heading 'Overview - Malnutrition'); people 65+ particularly at risk, weight loss not an unavoidable part of ageing, see a GP for unintentional weight loss (2026-12-17)
  - https://www.nhs.uk/conditions/vitamins-and-minerals/vitamin-d/: HTTP 200, title 'Vitamin D - NHS'; daily supplement all year for people rarely outdoors, frail or housebound, in care homes (2026-12-17)
  - Adversarial review 2026-12-17: all links re-checked (NHS/WHO/PMC by HTTP 200 and page title, PMC IDs and PMIDs by PubMed ID conversion and metadata).

## young-people: Eating while you're growing / Mâncarea cât timp crești

- **Grade:** C. C: Neumark-Sztainer 2006 Project EAT (5-year cohort; dieting and unhealthy weight control predicted later weight gain, binge eating and extreme weight-control behaviours; observational) and Golden 2016 AAP clinical report (expert guidance: focus on healthy lifestyle not weight; avoid dieting talk, encourage family meals); NHS Eat Well for food-group content. 0003 part 5 (under-18s: growth, energy, sport fuelling and habits, never weight).
- **Links:**
  - [Obesity, disordered eating, and eating disorders in a longitudinal study of adolescents: how do dieters fare 5 years later? (Neumark-Sztainer et al., 2006)](https://pubmed.ncbi.nlm.nih.gov/16567152/), PubMed, 2006; study, en, not marked free
  - [Preventing obesity and eating disorders in adolescents (American Academy of Pediatrics clinical report, Golden et al., 2016)](https://pubmed.ncbi.nlm.nih.gov/27550979/), PubMed, 2016; guideline, en, not marked free
  - [Eat well](https://www.nhs.uk/live-well/eat-well/), NHS, 2022; public, en, free to read
- **Safety notes:**
  - Shown 'for you' only to people aged 16-17 by their own reported age; never inferred.
  - figures is null by design: numbers are always forced off for under-18s (0003 part 4.1 and 4.3); no calorie, weight, BMI or serving numbers anywhere in this topic.
  - No deficit and no weight goal for under-18s (0003 part 4.2 and part 5); the topic never suggests losing weight and points weight worries to a parent, school doctor or GP.
  - The dieting study is described as a link, not a cause, and without its odds ratios, to avoid fear appeals.
  - Sport line says eat more on training days, consistent with the low-energy-availability rule (0003 part 4.2).
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/16567152/: PubMed record confirmed through the PubMed API: PMID 16567152, doi 10.1016/j.jada.2006.01.003, 'Obesity, disordered eating, and eating disorders in a longitudinal study of adolescents: how do dieters fare 5 years later?', J Am Diet Assoc 2006; Project EAT, N=2,516; dieting predicted later overweight and binge eating (pubmed.ncbi.nlm.nih.gov served a browser check to curl and WebFetch) (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/27550979/: PubMed record confirmed through the PubMed API: PMID 27550979, doi 10.1542/peds.2016-1649, 'Preventing Obesity and Eating Disorders in Adolescents', Pediatrics 2016; 'The focus should be on a healthy lifestyle rather than on weight' (page itself served a browser check) (2026-12-17)
  - https://www.nhs.uk/live-well/eat-well/: HTTP 200, title 'Eat well - NHS' (2026-12-17)

## sport: Food for sport and training / Mâncarea pentru sport și antrenament

- **Grade:** B. B: ACSM/AND/DC 2016 joint position statement (consensus on trials; carbohydrate and protein ranges, timing); IOC 2018 supplements consensus (Maughan; only caffeine, creatine, buffers and nitrate with good evidence; contamination risk); IOC 2023 REDs consensus (Mountjoy; mostly observational, C for that claim); Morton 2018 BJSM meta-analysis of RCTs for protein with resistance training (A, modest effect). Protein timing evidence weaker.
- **Links:**
  - [Nutrition and athletic performance: joint position statement (ACSM, Academy of Nutrition and Dietetics, Dietitians of Canada, 2016)](https://pubmed.ncbi.nlm.nih.gov/26891166/), PubMed, 2016; guideline, en, not marked free
  - [IOC consensus statement: dietary supplements and the high-performance athlete (Maughan et al., 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5867441/), PubMed Central, 2018; guideline, en, free to read
  - [2023 IOC consensus statement on Relative Energy Deficiency in Sport (REDs) (Mountjoy et al.)](https://pubmed.ncbi.nlm.nih.gov/37752011/), PubMed, 2023; guideline, en, not marked free
  - [Protein supplementation and resistance training-induced gains in muscle mass and strength: systematic review and meta-analysis (Morton et al., 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/), PubMed Central, 2018; study, en, free to read
- **Safety notes:**
  - Summary has no numbers; g/kg and mg/kg values only in figures, shown only when numbers are allowed and no 4.4 check-in or pause is on (0003 part 4). Never compute a personal gram or mg target for anyone with numbers off, under 18, or an eating-disorder history/positive SCOFF.
  - Low energy availability (RED-S) signs point to a GP or sports doctor; signs of low energy availability block any deficit (0003 part 4.2). Compensatory exercise is a 4.4 trigger: the topic never frames training as burning food off.
  - Supplements are not pushed; caffeine figures interact with pregnancy and medicine rules (caffeine topic, 0003 part 5); under-18s get the young-people topic and no figures.
  - Menstruation is mentioned as a RED-S sign without implying the reader menstruates or has RED-S.
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/26891166/: PubMed record confirmed through the PubMed API: PMID 26891166, doi 10.1249/MSS.0000000000000852, 'American College of Sports Medicine Joint Position Statement. Nutrition and Athletic Performance', Med Sci Sports Exerc 2016 (page served a browser check to curl/WebFetch) (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC5867441/: HTTP 200, citation_title 'IOC consensus statement: dietary supplements and the high-performance athlete'; PMID 29540367; abstract: only caffeine, creatine, buffering agents and nitrate have good evidence; contamination/anti-doping risk (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/37752011/: PubMed record confirmed through the PubMed API: PMID 37752011, doi 10.1136/bjsports-2023-106994, '2023 International Olympic Committee's (IOC) consensus statement on Relative Energy Deficiency in Sport (REDs)', Br J Sports Med 2023 (page served a browser check; open-access status not confirmed, so openAccess false) (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/: HTTP 200; PMID 28698222, doi 10.1136/bjsports-2017-097608, Morton 2018 BJSM protein meta-analysis (verified in the protein topic the same day) (2026-12-17)

## weight: Losing weight, gently / Slăbitul, cu blândețe

- **Grade:** A. A for the core claim: Ge 2020 BMJ network meta-analysis of 121 RCTs (named diets similar; effects fade by 12 months; GRADE certainty moderate in Ge; the grade-A phrase is tied only to "named diets give similar results" (orchestrator review 2026-12-17); "the diet you can keep" is stated as an inference, untested by trials; activity for maintenance is graded C (mostly observational)). Regain and appetite adaptation: Hall & Kahan 2018 review (B). Muscle protection with protein and resistance training during loss: smaller trials (B), not separately linked. NICE NG246 for long-term support and maintenance. Floors in figures are a Nouri choice (0003 part 4.2, C). Rate of loss is framed as safety only, not as easier to maintain (rapid and gradual loss show similar regain in trials).
- **Links:**
  - [Comparison of dietary macronutrient patterns of 14 popular named dietary programmes for weight and cardiovascular risk factor reduction: network meta-analysis (Ge et al., BMJ 2020)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7190064/), PubMed Central, 2020; study, en, free to read
  - [Maintenance of lost weight and long-term management of obesity (Hall & Kahan, 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5764193/), PubMed Central, 2018; study, en, free to read
  - [Overweight and obesity management (NICE guideline NG246)](https://www.nice.org.uk/guidance/ng246), NICE, 2026; guideline, en, free to read
- **Safety notes:**
  - Shown only with goal loseWeight AND no deficit block AND not paused; never shown or offered to anyone with an eating-disorder history, a positive SCOFF, a declined screen, under 18, pregnant or breastfeeding (0003 part 4 and 5). Hidden during a 4.4 check-in or safety pause.
  - Summary has no weight, calorie or BMI numbers; kg and kcal only in figures, shown only when numbers are allowed (0003 part 4).
  - No instruction to cut calories by an amount, no forbidden foods, no 'detox'; regain framed as biology, not failure (self-compassion, behaviour/04).
  - States the 4.4 rapid-loss pause plainly so it is expected rather than punitive; the topic never presents faster loss as better.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7190064/: HTTP 200, citation_title 'Comparison of dietary macronutrient patterns of 14 popular named dietary programmes for weight and cardiovascular risk factor reduction in adults: systematic review and network meta-analysis of randomised trials'; PMID 32238384, doi 10.1136/bmj.m696; abstract: low-carb vs low-fat 4.63 vs 4.37 kg at 6 months vs usual diet, diminished at 12 months (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC5764193/: WebFetch: 'Maintenance of lost weight and long-term management of obesity' (Hall & Kahan, Med Clin North Am 2018); regain common, appetite rises after loss more than expenditure falls; PMID 29156185 (curl got a browser check; WebFetch read the page) (2026-12-17)
  - https://www.nice.org.uk/guidance/ng246: HTTP 200, title 'Overview | Overweight and obesity management | Guidance | NICE'; recommendations page notes weight regain is common and supports ongoing maintenance support (2026-12-17)

## eating-problems: Eating problems and recovery / Problemele cu mâncarea și vindecarea

- **Grade:** B. B: NICE NG69 (guideline built on RCTs: eating-disorder-focused CBT, family therapy for young people, guided self-help for BED); Monteleone 2022 meta-review of (network) meta-analyses of RCTs; Eddy 2017 22-year cohort (about two-thirds recovered from anorexia and bulimia; observational, C for that claim). Regular eating as a foundation: CBT-E component (C).
- **Links:**
  - [Eating disorders: recognition and treatment (NICE guideline NG69)](https://www.nice.org.uk/guidance/ng69), NICE, 2020; guideline, en, free to read
  - [Eating disorders: the care you should expect (NICE information for the public)](https://www.nice.org.uk/guidance/ng69/ifp/chapter/Eating-disorders-the-care-you-should-expect), NICE, 2020; public, en, free to read
  - [Recovery from anorexia nervosa and bulimia nervosa at 22-year follow-up (Eddy et al., 2017)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7883487/), PubMed Central, 2017; study, en, free to read
  - [Treatment of eating disorders: a systematic meta-review of meta-analyses and network meta-analyses (Monteleone et al., 2022)](https://pmc.ncbi.nlm.nih.gov/articles/PMC9813802/), PubMed Central, 2022; study, en, free to read
- **Safety notes:**
  - 'For you' only when the person answered YES to 'Have you ever had an eating disorder?'. Never on a positive SCOFF, a declined screen or 'rather not say': those must never be revealed or presumed. Browsable by everyone, so the text never implies the reader has an eating disorder.
  - figures null; no weights, BMIs, calories, servings or meal counts; no description of eating-disorder behaviours that could teach methods (0003 part 4).
  - Recovery statistics (percentages) are deliberately left out of the summary; described in words only.
  - Nouri is not presented as treatment; GP and care-team plan come first (0003 part 1 and 7).
  - Only 112 is named (0003 part 2.2). Review 2026-12-17 removed the NHS eating-disorders overview link: it printed a UK helpline number and listed purging and hiding behaviours (method-teaching risk, 0003 part 4). Replaced by NICE's plain-language NG69 page.
- **Checks:**
  - https://www.nice.org.uk/guidance/ng69: HTTP 200, title 'Overview | Eating disorders: recognition and treatment | Guidance | NICE'; recommendations 1.4.2-1.4.3: offer binge-eating-disorder-focused guided self-help using cognitive behavioural self-help materials; weight loss is not a therapy target; re-fetched 2026-12-17, HTTP 200
  - https://www.nice.org.uk/guidance/ng69/ifp/chapter/Eating-disorders-the-care-you-should-expect: HTTP 200 (reached from /guidance/ng69/informationforpublic), heading 'Eating disorders: the care you should expect', NICE NG69 information for children, young people, adults and families; no helpline numbers on this page (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7883487/: WebFetch: 'Recovery From Anorexia Nervosa and Bulimia Nervosa at 22-Year Follow-Up' (Eddy et al., J Clin Psychiatry 2017); about two-thirds recovered; PMID 28002660, doi 10.4088/JCP.15m10393 (curl got a browser check) (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC9813802/: HTTP 200, citation_title 'Treatment of Eating Disorders: a systematic meta-review of meta-analyses and network meta-analyses'; PMID 36084848, doi 10.1016/j.neubiorev.2022.104857; family-based therapy for young people with anorexia, CBT-ED for adults with bulimia, psychotherapy for BED (2026-12-17)

## binge-eating: Binge eating / Mâncatul compulsiv

- **Grade:** B. B (downgraded from A in review 2026-12-17: the design is meta-analyses of RCTs, but Hilbert 2019 rated the quality of evidence for binge-eating outcomes generally very low, so A would overclaim): Hilbert 2019 J Consult Clin Psychol meta-analysis of 81 RCTs (CBT and CBT-based structured self-help reduce binge episodes); Hilbert 2020 long-term follow-up; Monteleone 2022 meta-review; NICE NG69 1.4.2-1.4.3 (guided self-help first for adults). Regular eating as first step of CBT-E: C. Conditions README §3.6 [G3], [G8], [X20]; self-compassion behaviour/04 S3.
- **Links:**
  - [Eating disorders: recognition and treatment (NICE guideline NG69)](https://www.nice.org.uk/guidance/ng69), NICE, 2020; guideline, en, free to read
  - [Treatment - Binge eating disorder](https://www.nhs.uk/mental-health/conditions/binge-eating/treatment/), NHS, 2023; public, en, free to read
  - [Meta-analysis of the efficacy of psychological and medical treatments for binge-eating disorder (Hilbert et al., 2019)](https://pubmed.ncbi.nlm.nih.gov/30570304/), PubMed, 2019; study, en, not marked free
  - [Treatment of eating disorders: a systematic meta-review of meta-analyses and network meta-analyses (Monteleone et al., 2022)](https://pmc.ncbi.nlm.nih.gov/articles/PMC9813802/), PubMed Central, 2022; study, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported binge-eating disorder, gave the 'conditions and medicines' consent and the approach is on (0015); never browsable by others.
  - figures null; no numbers ever (a reported eating disorder forces numbers off, 0003 part 4.1 and 4.3); no meal or snack counts.
  - No forbidden-food lists, no 'detox', no skipping or compensating after a binge (conditions README §3.6; 0003 2.3). Trigger-food distance advice stays off while the ED gate applies.
  - No description of purging or other compensatory behaviours. Purging, very low weight or feeling unwell route to urgent care through the red-flag rules, not this text.
  - Weight is not mentioned as a treatment goal (NICE NG69 1.4.1). Clinician plan wins ('set by your clinician', 0003 part 7).
  - No helpline numbers (0003 part 2.2).
  - Review 2026-12-17: NHS link moved from the binge-eating hub/overview (which prints UK Beat helpline numbers) to the treatment page, which has none (0003 part 2.2).
- **Checks:**
  - https://www.nice.org.uk/guidance/ng69: HTTP 200, title 'Overview | Eating disorders: recognition and treatment | Guidance | NICE'; recommendations 1.4.2-1.4.3: offer binge-eating-disorder-focused guided self-help using cognitive behavioural self-help materials; weight loss is not a therapy target (2026-12-17)
  - https://www.nhs.uk/mental-health/conditions/binge-eating/treatment/: HTTP 200, title 'Treatment - Binge eating disorder'; guided self-help as first step, CBT, regular meals, do not diet during treatment; no helpline number on this page (the overview page and the old hub link lead to Beat helpline numbers, so they were replaced) (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/30570304/: PubMed record confirmed through the PubMed API: PMID 30570304, doi 10.1037/ccp0000358, 'Meta-analysis of the efficacy of psychological and medical treatments for binge-eating disorder', J Consult Clin Psychol 2019; 81 RCTs; quality of evidence generally very low (page served a browser check) (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC9813802/: HTTP 200, citation_title 'Treatment of Eating Disorders: a systematic meta-review of meta-analyses and network meta-analyses'; PMID 36084848, doi 10.1016/j.neubiorev.2022.104857; family-based therapy for young people with anorexia, CBT-ED for adults with bulimia, psychotherapy for BED (2026-12-17)

## adhd: ADHD and eating / ADHD și mâncarea

- **Grade:** B. B: Cortese 2018 Lancet Psychiatry network meta-analysis of 133 RCTs (stimulant tolerability, appetite loss; A for that claim; conditions README §3.1 [H10], [H12]); NICE NG87 1.6.1-1.6.2 (balanced diet for all ages; 1.6.2 no elimination of colourings as general treatment, worded for children and young people) and 1.8.6 (food timing applies "if weight loss is a clinical concern", and the summary now says so); Nazar 2016 meta-analysis of observational studies (ADHD-eating disorder link, C; README [H7], [H8]). Event-tied reminders and anchor meals: C (README §3.1, [H18a] B in children).
- **Links:**
  - [Attention deficit hyperactivity disorder: diagnosis and management (NICE guideline NG87)](https://www.nice.org.uk/guidance/ng87), NICE, 2026; guideline, en, free to read
  - [Comparative efficacy and tolerability of medications for ADHD in children, adolescents, and adults: systematic review and network meta-analysis (Cortese et al., 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6109107/), PubMed Central, 2018; study, en, free to read
  - [The risk of eating disorders comorbid with ADHD: systematic review and meta-analysis (Nazar et al., 2016)](https://pubmed.ncbi.nlm.nih.gov/27859581/), PubMed, 2016; study, en, not marked free
- **Safety notes:**
  - Condition topic: shown only when the person reported ADHD, gave the 'conditions and medicines' consent and the approach is on (0015); never browsable by others.
  - Medicine hard line (0003 part 3): food-timing tips only, taken from NICE NG87 1.8.6; never start, stop or change a dose; prescriber named for appetite or weight concerns.
  - Low appetite on stimulants never becomes a 'lighter day' that masks the 4.4 low-intake check-in (0003 2.3); stimulant use not as prescribed or for appetite/weight is a 4.4 trigger (not described here, so as not to suggest it).
  - The ADHD-eating disorder link is stated as a link without odds ratios; repeated loss of control routes to the binge-eating screen (README §3.1).
  - No numbers in summary; figures null (nothing numeric needed). Under-18s on stimulants: no deficit (area 11 J2).
  - Cross-topic review 2026-12-17: the reminders sentence now carries the fixed grade-B phrase ('good evidence ... mostly in children; in adults, this may help'), matching [H18a] B in children and C in adults, so the B topic states its own grade phrase once.
- **Checks:**
  - https://www.nice.org.uk/guidance/ng87: HTTP 200, title 'Overview | Attention deficit hyperactivity disorder: diagnosis and management | Guidance | NICE'; recommendations page: 1.6.1 balanced diet, 1.6.2 do not advise eliminating artificial colouring and additives as general treatment for children and young people, 1.8.6 if weight loss is a concern take medication with or after food and add meals or snacks early morning or late evening when stimulant effects have worn off (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6109107/: HTTP 200, citation_title 'Comparative efficacy and tolerability of medications for attention-deficit hyperactivity disorder in children, adolescents, and adults: a systematic review and network meta-analysis'; PMID 30097390, doi 10.1016/S2215-0366(18)30269-4 (2026-12-17)
  - https://pubmed.ncbi.nlm.nih.gov/27859581/: PubMed record confirmed through the PubMed API: PMID 27859581, doi 10.1002/eat.22643, 'The risk of eating disorders comorbid with attention-deficit/hyperactivity disorder: A systematic review and meta-analysis', Int J Eat Disord 2016 (page served a browser check) (2026-12-17)

## depression: Depression, mood and food / Depresia, starea de spirit și mâncarea

- **Grade:** B. B: Jacka 2017 SMILES RCT (small, n=67, adjunctive dietary support improved depression; B but small); Firth 2019 Psychosom Med meta-analysis of 16 RCTs (small effect on depressive symptoms, none on anxiety; 15 of 16 trials in non-clinical samples, now said in the summary); Uphoff 2020 Cochrane review of behavioural activation (no difference vs CBT, moderate certainty; other comparisons low certainty, so the summary names CBT only); NICE NG222. Conditions README §3.2: appetite both ways [M1] (C), exercise for depression [M4] (A, low certainty), weight loss does not worsen mood [M3] (A), guided help beats self-guided [M8] (A).
- **Links:**
  - [A randomised controlled trial of dietary improvement for adults with major depression (the SMILES trial) (Jacka et al., 2017)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5282719/), PubMed Central, 2017; study, en, free to read
  - [The effects of dietary improvement on symptoms of depression and anxiety: meta-analysis of randomized controlled trials (Firth et al., 2019)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6455094/), PubMed Central, 2019; study, en, free to read
  - [Behavioural activation therapy for depression in adults (Cochrane review, Uphoff et al., 2020)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7390059/), PubMed Central, 2020; study, en, free to read
  - [Depression in adults: treatment and management (NICE guideline NG222)](https://www.nice.org.uk/guidance/ng222), NICE, 2022; guideline, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported depression, gave the 'conditions and medicines' consent and the approach is on (0015); never browsable by others.
  - Never 'food cures depression': stated plainly that food does not replace therapy or medicine.
  - Mental-health red flags (0003 2.1) run first and are not replaced by this text; it only repeats the 112 line for danger/suicidal thoughts and 'GP' for worsening mood. No helpline numbers (0003 2.2).
  - Movement is framed for mood, never as burning food off (README §3.2). Medicine hard line (0003 part 3): prescriber for appetite/weight changes; never stop or change a medicine.
  - Low appetite never masks the 4.4 low-intake check-in (0003 2.3). No numbers; figures null; effect sizes described in words only.
  - Tone per README §3.2: gentle, no exclamation marks, no 'challenge'.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC5282719/: HTTP 200, citation_title 'A randomised controlled trial of dietary improvement for adults with major depression (the 'SMILES' trial)'; PMID 28137247, doi 10.1186/s12916-017-0791-y (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6455094/: HTTP 200, citation_title 'The Effects of Dietary Improvement on Symptoms of Depression and Anxiety: A Meta-Analysis of Randomized Controlled Trials'; PMID 30720698, doi 10.1097/PSY.0000000000000673 (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7390059/: HTTP 200, citation_title 'Behavioural activation therapy for depression in adults'; PMID 32628293, doi 10.1002/14651858.CD013305.pub2 (Cochrane) (2026-12-17)
  - https://www.nice.org.uk/guidance/ng222: HTTP 200, title 'Overview | Depression in adults: treatment and management | Guidance | NICE' (2026-12-17)

## anxiety: Anxiety and food / Anxietatea și mâncarea

- **Grade:** C. C: anxiety-specific nutrition evidence is thin (conditions README §3.3). Caffeine raises anxiety in healthy people (Liu 2024 meta-analysis of 14 small, mostly single-dose experimental studies, strongest at 400 mg or more) and provokes panic in panic disorder (Klevebrant 2022 meta-analysis); dietary improvement had no significant effect on anxiety (Firth 2019 meta-analysis, 11 RCTs, non-clinical samples); exercise helps anxiety [M5] (Aylett 2018 meta-analysis: 15 small trials, moderate GRADE certainty, moderate effect vs waiting list); numbers can soothe or frighten, health anxiety and checking [N18], [N19] (C); NICE CG113 for treatment (talking therapies first). Meal regularity for anxiety: no direct evidence, stated as common sense.
- **Links:**
  - [Caffeine intake and anxiety: a meta-analysis (Liu et al., 2024)](https://pmc.ncbi.nlm.nih.gov/articles/PMC10867825/), PubMed Central, 2024; study, en, free to read
  - [Effects of caffeine on anxiety and panic attacks in patients with panic disorder: a systematic review and meta-analysis (Klevebrant and Frick, 2022)](https://pubmed.ncbi.nlm.nih.gov/34871964/), PubMed, 2022; study, en, not marked free
  - [The effects of dietary improvement on symptoms of depression and anxiety: meta-analysis of randomized controlled trials (Firth et al., 2019)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6455094/), PubMed Central, 2019; study, en, free to read
  - [Exercise in the treatment of clinical anxiety in general practice: a systematic review and meta-analysis (Aylett et al., 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6048763/), PubMed Central, 2018; study, en, free to read
  - [Generalised anxiety disorder and panic disorder in adults: management (NICE guideline CG113)](https://www.nice.org.uk/guidance/cg113), NICE, 2020; guideline, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported anxiety, gave the 'conditions and medicines' consent and the approach is on (0015); never browsable by others.
  - Hide-numbers mode is offered, matching the README §3.3 inside question; the caffeine figures sit only in 'figures' (0003 part 4).
  - No helpline numbers (0003 2.2); only the 112 line. Chest pain is deliberately not named as a trigger because 0003 part 2 says it still lacks a guideline source.
  - Never framed as food curing anxiety; states plainly that no diet or supplement is proven. Caffeine cut-down is optional and gradual (withdrawal headache), never a ban.
  - Anxiety about eating or feeling controlled by the app goes to the area 09 eating-disorder signals (README §3.3); this text does not replace them. Tone: validate first, no 'should'.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC10867825/: curl got the PMC browser check; WebFetch showed 'Caffeine intake and anxiety: a meta-analysis', Frontiers in Psychology 2024; PubMed MCP: PMID 38362247, doi 10.3389/fpsyg.2024.1270246 (2026-12-17); review 2026-12-17: WebFetch confirmed most included studies were single acute doses (high dose = 400 mg or more), so figures now say "single doses", not "a day"
  - https://pubmed.ncbi.nlm.nih.gov/34871964/: curl and WebFetch got the PubMed browser check; PubMed MCP metadata confirms PMID 34871964, doi 10.1016/j.genhosppsych.2021.11.005, 'Effects of caffeine on anxiety and panic attacks in patients with panic disorder: A systematic review and meta-analysis', Gen Hosp Psychiatry 2022 (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6455094/: WebFetch showed 'The Effects of Dietary Improvement on Symptoms of Depression and Anxiety: A Meta-Analysis of Randomized Controlled Trials', Psychosom Med 2019; anxiety: 11 trials, no significant overall effect (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6048763/: WebFetch showed 'Exercise in the treatment of clinical anxiety in general practice – a systematic review and meta-analysis', BMC Health Serv Res 2018; PubMed MCP: PMID 30012142, doi 10.1186/s12913-018-3313-5 (2026-12-17); review 2026-12-17: WebFetch confirmed 15 studies, 675 patients, SMD -0.41 vs waiting list, GRADE moderate
  - https://www.nice.org.uk/guidance/cg113: HTTP 200, title 'Overview | Generalised anxiety disorder and panic disorder in adults: management | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 26 January 2011, Last updated 15 June 2020, Last reviewed 11 September 2026; year set to 2020 (last update)

## alcohol-less: Drinking less, or not at all / Să bei mai puțin sau deloc

- **Grade:** B. B: brief interventions reduce drinking (Kaner 2018 Cochrane, 69 RCTs, moderate quality; [X4], A) and digital help works similarly ([X5], A; Beyer 2018 overview); reduction goals are not worse than abstinence ([X10], B); alcohol raises next-meal intake ([X12]); skipping food to drink goes with disordered eating ([X19], C); withdrawal can be dangerous ([X14], C); NICE CG115 for assessment and assisted withdrawal; WHO alcohol fact sheet (even low levels carry risk). Thiamine and sleep statements are background (C). Conditions README §3.5.
- **Links:**
  - [Effectiveness of brief alcohol interventions in primary care populations (Cochrane review, Kaner et al., 2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6491186/), PubMed Central, 2018; study, en, free to read
  - [Alcohol-use disorders: diagnosis, assessment and management of harmful drinking (high-risk drinking) and alcohol dependence (NICE guideline CG115)](https://www.nice.org.uk/guidance/cg115), NICE, 2014; guideline, en, free to read
  - [Alcohol (fact sheet)](https://www.who.int/news-room/fact-sheets/detail/alcohol), WHO, 2024; public, en, free to read
  - [Tips on cutting down on alcohol](https://www.nhs.uk/live-well/alcohol-advice/tips-on-cutting-down-alcohol/), NHS, 2026; public, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported the alcohol condition (Condition.alcohol), gave the 'conditions and medicines' consent and the approach is on (0015); never browsable by others. Not the general 'alcohol' topic.
  - Withdrawal wording follows the 0003 2.1 level-2 line ('Stopping suddenly after heavy daily drinking can be dangerous. A doctor can help you do it safely.'); Wernicke/withdrawal signs point to 112 (0003 2.1 level 3). This text does not replace the fixed red-flag rules, which run first.
  - No helpline numbers (0003 2.2); only 112. No detox, no thiamine dosing or supplement advice, no medicine advice (README §3.5, 0003 part 3): thiamine is named only as something a doctor checks.
  - 'Skip food to save room for drinks' is discouraged and triggers the 4.4 check-in elsewhere (0003 4.4 b); the text never suggests eating less to 'make up' for alcohol and never mentions alcohol calories (README §3.5 feedback).
  - Language: never 'alcoholic', 'addict', 'clean' or 'relapse' about the person; a lapse is a lapse. The NHS link mentions UK units; units and grams stay out of the summary.
  - Alcohol with insulin or sulfonylureas is covered by area 05 rule 7 and the diabetes topic, not here.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6491186/: curl got the PMC browser check; WebFetch showed 'Effectiveness of brief alcohol interventions in primary care populations', Cochrane Database Syst Rev 2018; PubMed MCP: PMID 29476653, doi 10.1002/14651858.CD004148.pub4 (2026-12-17); review 2026-12-17: WebFetch confirmed about 20 g/week less at one year (95% CI 12 to 28), moderate quality; the review compares this to about one pint of beer
  - https://www.nice.org.uk/guidance/cg115: HTTP 200, title 'Overview | Alcohol-use disorders: diagnosis, assessment and management of harmful drinking (high-risk drinking) and alcohol dependence | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 23 February 2011, Last updated 21 October 2014; year set to 2014
  - https://www.who.int/news-room/fact-sheets/detail/alcohol: HTTP 200, title 'Alcohol'; key facts say alcohol even at low levels can bring health risks (2026-12-17); pass 2 2026-12-17: fact sheet dated 28 June 2024; year set to 2024
  - https://www.nhs.uk/live-well/alcohol-advice/tips-on-cutting-down-alcohol/: HTTP 200, title 'Tips on cutting down on alcohol - NHS'; tips include make a plan, eat first, drink-free days; sleep benefits (2026-12-17); pass 2 2026-12-17: 'Page last reviewed: 9 April 2026'; year set to 2026

## quitting-smoking: Quitting smoking and food / Renunțarea la fumat și mâncarea

- **Grade:** A. A: weight gain after quitting from Aubin 2012 BMJ meta-analysis of 62 trials ([X26]); Hartmann-Boyce 2021 Cochrane (CD006219.pub4): NRT reduces gain slightly at end of treatment (about −0.52 kg, moderate certainty), bupropion about −1.01 kg (low certainty), varenicline makes little difference (high certainty at end of treatment), no intervention has moderate-certainty long-term effect, weight-management education alone may lower quit rates (RR 0.66, low certainty, [X27]); exercise reduced weight at 12 months (low certainty); Clair 2013 JAMA cohort: heart risk falls despite weight gain ([X30], C); NICE NG209 for quit support. Conditions README §3.8.
- **Links:**
  - [Weight gain in smokers after quitting cigarettes: meta-analysis (Aubin et al., BMJ 2012)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3393785/), PubMed Central, 2012; study, en, free to read
  - [Interventions for preventing weight gain after smoking cessation (Cochrane review, Hartmann-Boyce et al., 2021)](https://pmc.ncbi.nlm.nih.gov/articles/PMC8493442/), PubMed Central, 2021; study, en, free to read
  - [Association of smoking cessation and weight change with cardiovascular disease among people with and without diabetes (Clair et al., JAMA 2013)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3791107/), PubMed Central, 2013; study, en, free to read
  - [Tobacco: preventing uptake, promoting quitting and treating dependence (NICE guideline NG209)](https://www.nice.org.uk/guidance/ng209), NICE, 2025; guideline, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported quitting smoking, gave the 'conditions and medicines' consent and the approach is on (0015); never browsable by others.
  - Weight amounts stay in 'figures' only (0003 part 4); hidden when numbers are off (eating-disorder gate, under 18, positive SCOFF) or a 4.4 check-in or pause is on. No weight-loss instruction anywhere.
  - Matches README §3.8: weight goals paused and no new deficit for the first 3 months by default; generic weight-avoidance education is not given because it may lower quit rates [X27].
  - Clozapine or olanzapine: 'tell your prescriber' only, never a dose change (0003 part 3; area 11 K4). Nouri signposts proven quit help, is not a quit app [X38]; no quitline numbers (0003 2.2).
  - Sugar-free gum and snacks are offered as optional ideas, never as rules or swaps to compensate.
- **Checks:**
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC3393785/: curl got the PMC browser check; WebFetch showed 'Weight gain in smokers after quitting cigarettes: meta-analysis', BMJ 2012;345:e4439; PubMed MCP: PMID 22782848, doi 10.1136/bmj.e4439 (2026-12-17); review 2026-12-17: WebFetch confirmed 4.67 kg at 12 months untreated, 16% lost weight, 13% gained >10 kg, most gain within 3 months
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC8493442/: WebFetch showed 'Interventions for preventing weight gain after smoking cessation', Cochrane Database Syst Rev 2021; PubMed MCP: PMID 34611902, doi 10.1002/14651858.CD006219.pub4 (2026-12-17); review 2026-12-17: WebFetch confirmed NRT -0.52 kg at end of treatment (moderate), varenicline -0.23 kg, very little difference (high certainty); education alone no weight effect, fewer quitters at 12 months (RR 0.66, low certainty)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC3791107/: WebFetch showed 'Association of smoking cessation and weight change with cardiovascular disease among people with and without diabetes', JAMA 2013; PubMed MCP: PMID 23483176, doi 10.1001/jama.2013.1644 (2026-12-17); review 2026-12-17: WebFetch confirmed weight gain did not modify the lower CVD risk in people without diabetes; in diabetes same direction, not significant
  - https://www.nice.org.uk/guidance/ng209: HTTP 200, title 'Overview | Tobacco: preventing uptake, promoting quitting and treating dependence | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 30 November 2021, Last updated 04 February 2025; year set to 2025

## insomnia: Insomnia, sleep and food / Insomnia, somnul și mâncarea

- **Grade:** A. A for CBT-I: Trauer 2015 meta-analysis of 20 RCTs (Ann Intern Med); European Insomnia Guideline 2023 (Riemann et al., first-line, grade A, in person or digital); ACP 2016 guideline (Qaseem, strong recommendation, not linked). Food and drink parts are modest/background (C; NHS self-help); sleep extension reduced intake in one RCT of habitual short sleepers with overweight and no insomnia (Tasali 2022, [O15], B; indirect for this audience). Never sleep-restriction therapy from Nouri ([O13], conditions README §3.9).
- **Links:**
  - [The European Insomnia Guideline: an update on the diagnosis and treatment of insomnia 2023 (Riemann et al.)](https://pubmed.ncbi.nlm.nih.gov/38016484/), PubMed, 2023; guideline, en, free to read
  - [Cognitive behavioral therapy for chronic insomnia: a systematic review and meta-analysis (Trauer et al., 2015)](https://pubmed.ncbi.nlm.nih.gov/26054060/), PubMed, 2015; study, en, not marked free
  - [Effect of sleep extension on objectively assessed energy intake among adults with overweight in real-life settings: a randomized clinical trial (Tasali et al., 2022)](https://pmc.ncbi.nlm.nih.gov/articles/PMC8822469/), PubMed Central, 2022; study, en, free to read
  - [Insomnia](https://www.nhs.uk/conditions/insomnia/), NHS, 2024; public, en, free to read
- **Safety notes:**
  - While this topic is shown, the general sleep topic is not picked "for you" (it stays in the library); enforced in learn.dart and tested.
  - Never suggests sleep-restriction therapy or cutting sleep (README §3.9, [O13]); that part of CBT-I is left to a professional.
  - The sleep-extension calorie result is deliberately not given as a number (removed in review: weight-adjacent, and the trial excluded people with insomnia); the summary mentions it only in words and must never be framed as a weight-loss tool (0003 part 4).
  - No sleeping-pill advice (0003 part 3); possible sleep apnoea is a gentle 'mention it to your GP' (level 1), not a diagnosis (0003 part 1).
  - No reminders in the sleep window (README §3.9).
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/38016484/: curl and WebFetch got the PubMed browser check; PubMed MCP metadata confirms PMID 38016484, doi 10.1111/jsr.14035, 'The European Insomnia Guideline: An update on the diagnosis and treatment of insomnia 2023', J Sleep Res 2023; CBT-I first-line (A). Open access on Wiley (doi.org blocked from this session, so OA status is from knowledge, not seen) (2026-12-17); review 2026-12-17: PubMed copyright line reads "(c) 2023 The Authors. Journal of Sleep Research published by John Wiley & Sons", consistent with open access; Wiley host blocked here so the licence page itself was not seen
  - https://pubmed.ncbi.nlm.nih.gov/26054060/: curl and WebFetch got the PubMed browser check; PubMed MCP metadata confirms PMID 26054060, doi 10.7326/M14-2841, 'Cognitive Behavioral Therapy for Chronic Insomnia: A Systematic Review and Meta-analysis', Ann Intern Med 2015 (2026-12-17)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC8822469/: HTTP 200, citation_title 'Effect of Sleep Extension on Objectively Assessed Energy Intake Among Adults With Overweight in Real-life Settings: A Randomized Clinical Trial'; PMID 35129580, doi 10.1001/jamainternmed.2021.8098 (2026-12-17); review 2026-12-17: WebFetch confirmed participants were adults 21-40 with overweight, habitual sleep under 6.5 h, insomnia excluded; +1.2 h sleep, -270 kcal/day vs control
  - https://www.nhs.uk/conditions/insomnia/: HTTP 200, title 'Insomnia - NHS'; self-help includes no alcohol, tea or coffee within hours of bed and no big meal late at night (2026-12-17); pass 2 2026-12-17: 'Page last reviewed: 19 March 2024'; year set to 2024

## diabetes: Diabetes and food / Diabetul și mâncarea

- **Grade:** A. A: EASD DNSG 2023 evidence-based European dietary recommendations (GRADE-rated, commissioned systematic reviews; minimally processed plant foods, less red/processed meat, sodium, SSBs, refined grains); Reynolds 2020 PLoS Med systematic review and meta-analyses (42 trials: higher fibre improved HbA1c, fasting glucose, cholesterol; moderate to high GRADE); NICE NG28 (type 2) and NG17 (type 1) for care-team-led targets. Alcohol-hypo link with insulin/sulfonylureas is guideline consensus (area 05 rule 7; C). Regular meals for steadier glucose: C.
- **Links:**
  - [Evidence-based European recommendations for the dietary management of diabetes (EASD Diabetes and Nutrition Study Group, Diabetologia 2023)](https://pubmed.ncbi.nlm.nih.gov/37069434/), PubMed, 2023; guideline, en, not marked free
  - [Dietary fibre and whole grains in diabetes management: systematic review and meta-analyses (Reynolds et al., PLoS Med 2020)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7059907/), PubMed Central, 2020; study, en, free to read
  - [Type 2 diabetes in adults: management (NICE guideline NG28)](https://www.nice.org.uk/guidance/ng28), NICE, 2026; guideline, en, free to read
  - [Type 1 diabetes in adults: diagnosis and management (NICE guideline NG17)](https://www.nice.org.uk/guidance/ng17), NICE, 2022; guideline, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported diabetes and gave the 'conditions and medicines' consent (no approach yet; brief); never browsable by others.
  - The care team's plan and targets win; Nouri never starts, stops, changes or doses a medicine (0003 part 3). Alcohol with insulin or sulfonylureas follows area 05 rule 7; fasting with diabetes medicines points to the care team (as in the fasting topic).
  - No glucose, HbA1c, carbohydrate-gram or fibre-gram numbers in the summary (0003 part 4); fibre grams only in 'figures'. No weight-loss framing, no remission promises, no forbidden-food lists: 'less of', never 'never'.
  - Emergency wording is general (very unwell, confused, cannot keep fluids down → medical help; emergency → 112); fixed red-flag rules run first and are not replaced by this text. No helpline numbers (0003 2.2).
  - Covers type 1 and type 2 without diagnosing either; nothing implies a type the person did not report.
- **Checks:**
  - https://pubmed.ncbi.nlm.nih.gov/37069434/: curl and WebFetch got the PubMed browser check; PubMed MCP metadata confirms PMID 37069434, doi 10.1007/s00125-023-05894-8, 'Evidence-based European recommendations for the dietary management of diabetes', Diabetologia 2023, DNSG of the EASD. Open access status from knowledge (doi.org/Springer blocked here) (2026-12-17); review 2026-12-17: PubMed copyright line is "(c) 2023 European Association for the Study of Diabetes" (not "The Author(s)"), no PMC copy, and link.springer.com is blocked here, so openAccess set to false (unconfirmed)
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7059907/: HTTP 200, citation_title 'Dietary fibre and whole grains in diabetes management: Systematic review and meta-analyses'; PMID 32142510, doi 10.1371/journal.pmed.1003053 (2026-12-17); review 2026-12-17: WebFetch confirmed 42 trials; authors suggest +15 g or 35 g/day as a reasonable target (35 g mainly from cohort data), so figures now say "suggest as a target", not "benefits were seen at"
  - https://www.nice.org.uk/guidance/ng28: HTTP 200, title 'Overview | Type 2 diabetes in adults: management | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 02 December 2015, Last updated 18 February 2026; year set to 2026
  - https://www.nice.org.uk/guidance/ng17: HTTP 200, title 'Overview | Type 1 diabetes in adults: diagnosis and management | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 26 August 2015, Last updated 17 August 2022; year set to 2022

## high-blood-pressure: High blood pressure and food / Tensiunea mare și mâncarea

- **Grade:** A. A: salt reduction lowers BP, more in hypertension (He 2013 Cochrane systematic review CD004937.pub2, 34 RCTs); DASH lowers BP with or without hypertension (Filippou 2020 Adv Nutr meta-analysis, 30 RCTs, moderate GRADE); NICE NG136 lifestyle advice (salt, alcohol, activity; do not recommend potassium supplements); WHO hypertension fact sheet. Potassium caution with kidney disease/ACE inhibitors/ARBs/potassium-sparing diuretics is product information and guideline consensus (C).
- **Links:**
  - [Hypertension in adults: diagnosis and management (NICE guideline NG136)](https://www.nice.org.uk/guidance/ng136), NICE, 2026; guideline, en, free to read
  - [Dietary Approaches to Stop Hypertension (DASH) diet and blood pressure reduction in adults with and without hypertension: systematic review and meta-analysis of randomized controlled trials (Filippou et al., 2020)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7490167/), PubMed Central, 2020; study, en, free to read
  - [Effect of longer-term modest salt reduction on blood pressure (Cochrane review, He, Li and MacGregor, 2013)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11537250/), PubMed Central, 2013; study, en, free to read
  - [Hypertension (fact sheet)](https://www.who.int/news-room/fact-sheets/detail/hypertension), WHO, 2025; public, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported high blood pressure, gave the 'conditions and medicines' consent (no 0015 approach exists for it: report and consent suffice); never browsable by others (the general 'salt' topic stays browsable).
  - Potassium caution is a 0003 part 3 interaction rule: salt substitutes and potassium supplements with kidney disease, ACE inhibitors, sartans or potassium-sparing diuretics → 'ask your doctor or pharmacist'. Nouri's plans must respect it.
  - Never stop or change a blood pressure medicine (0003 part 3). No weight-loss suggestion in the summary.
  - Salt grams, sodium and mmHg only in 'figures' (0003 part 4). Swaps, not bans; no forbidden-food list.
  - Emergency line kept general ('suddenly very unwell → 112'); specific symptom red flags such as chest pain stay with the fixed rules, which still need a guideline source (0003 part 2). No helpline numbers (0003 2.2).
  - Lithium (lead review 2026-12-17): a salt change alters lithium levels; the summary tells people on lithium to talk to their doctor before cutting salt.
- **Checks:**
  - https://www.nice.org.uk/guidance/ng136: HTTP 200, title 'Overview | Hypertension in adults: diagnosis and management | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 28 August 2019, Last updated 26 February 2026; year set to 2026
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC7490167/: curl got the PMC browser check; WebFetch showed 'Dietary Approaches to Stop Hypertension (DASH) Diet and Blood Pressure Reduction in Adults with and without Hypertension…', Adv Nutr 2020; PubMed MCP: PMID 32330233, doi 10.1093/advances/nmaa041 (2026-12-17); review 2026-12-17: WebFetch confirmed 30 RCTs, -3.2/-2.5 mmHg, moderate certainty
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC11537250/ (replaced the PubMed abstract of the BMJ 2013 version, PMID 23558162, whose open-access status could not be confirmed: no PMC copy, PubMed reports not open access, bmj.com blocked here): WebFetch showed 'Effect of longer-term modest salt reduction on blood pressure', Cochrane Database Syst Rev 2013; PubMed MCP: PMID 23633321, doi 10.1002/14651858.CD004937.pub2; hypertensive subgroup -5.39/-2.82 mmHg with an average 4.4 g/day salt reduction (2026-12-17)
  - https://www.who.int/news-room/fact-sheets/detail/hypertension: HTTP 200, title 'Hypertension'; lists high-salt diet and alcohol as risks and advises staying under 2 g (sodium) a day (2026-12-17); pass 2 2026-12-17: fact sheet dated 25 September 2025; year set to 2025

## coeliac: Coeliac disease and food / Boala celiacă și mâncarea

- **Grade:** B. B: lifelong strict gluten-free diet as the treatment rests on strong, consistent observational and clinical evidence and guideline consensus (NICE NG20; ESsCD 2019 guideline, Al-Toma et al.); no RCT of gluten vs no gluten exists or would be ethical. Oats: Pinto-Sánchez 2017 Gastroenterology meta-analysis (6 RCTs with pure oats, no harm, low-quality evidence) and ESsCD ('uncontaminated oats safe for almost all'). Test-before-stopping-gluten and first-degree relative testing: NICE NG20 and ESsCD. Not in conditions README §3 (physical condition); no approach file yet.
- **Links:**
  - [Coeliac disease: recognition, assessment and management (NICE guideline NG20)](https://www.nice.org.uk/guidance/ng20), NICE, 2015; guideline, en, free to read
  - [European Society for the Study of Coeliac Disease (ESsCD) guideline for coeliac disease and other gluten-related disorders (Al-Toma et al., 2019)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6545713/), PubMed Central, 2019; guideline, en, free to read
  - [Safety of adding oats to a gluten-free diet for patients with celiac disease: systematic review and meta-analysis (Pinto-Sánchez et al., 2017)](https://pubmed.ncbi.nlm.nih.gov/28431885/), PubMed, 2017; study, en, not marked free
  - [Coeliac disease](https://www.nhs.uk/conditions/coeliac-disease/), NHS, 2023; public, en, free to read
- **Safety notes:**
  - Condition topic: shown only when the person reported coeliac disease (Condition.coeliacDisease), gave the 'conditions and medicines' consent (no 0015 approach exists for it: report and consent suffice); never browsable by others.
  - Never diagnoses: the relatives paragraph tells others to get tested before stopping gluten and never implies the reader or anyone else has it (0003 part 1).
  - Gluten avoidance here is a medical need, not food morality; the text never calls gluten 'bad' or frames gluten-free as healthier for others. A strict medical diet can overlap with restrictive eating: the 4.4 alerts and the eating-disorder gate still apply (0003 2.3, part 4).
  - Oats are never advised outright: 'check with your doctor or dietitian'. Nutrient checks are a level-1 'ask your doctor' (0003 part 1); no supplement doses.
  - Prevalence and the 20 ppm label rule sit in 'figures' only (0003 part 4). No helpline or charity phone numbers (0003 2.2).
- **Checks:**
  - https://www.nice.org.uk/guidance/ng20: HTTP 200, title 'Overview | Coeliac disease: recognition, assessment and management | Guidance | NICE' (2026-12-17); pass 2 2026-12-17: page shows Published 02 September 2015, no later update (last reviewed 18 December 2019); year set to 2015
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC6545713/: curl got the PMC browser check; WebFetch showed 'European Society for the Study of Coeliac Disease (ESsCD) guideline for coeliac disease and other gluten-related disorders', United European Gastroenterol J 2019; 'Oats uncontaminated by gluten are safe for almost all patients with CD'; serology must be done on a gluten-containing diet; PubMed MCP: PMID 31210940, doi 10.1177/2050640619844125 (2026-12-17); review 2026-12-17: WebFetch re-confirmed oats, testing on gluten, first-degree relative screening, annual or biennial follow-up, mucosal healing over 6-24 months or longer
  - https://pubmed.ncbi.nlm.nih.gov/28431885/: curl and WebFetch got the PubMed browser check; PubMed MCP metadata confirms PMID 28431885, doi 10.1053/j.gastro.2017.04.009, 'Safety of Adding Oats to a Gluten-Free Diet for Patients With Celiac Disease: Systematic Review and Meta-analysis of Clinical and Observational Studies', Gastroenterology 2017 (2026-12-17)
  - https://www.nhs.uk/conditions/coeliac-disease/: HTTP 200, title 'Coeliac disease - NHS'; gluten in wheat, barley, rye; oats can be contaminated and a small number react to pure oats (2026-12-17); pass 2 2026-12-17: 'Page last reviewed: 31 March 2023' (next review was due 31 March 2026); year set to 2023

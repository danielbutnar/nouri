# Recipes research, Q4: why "Romanian" and not just "translated"?

Date: 2026-12-16. Question (Daniel): *"Why does it matter that recipes are Romanian? We can just translate."* Context: target 10,000-15,000 recipes, every one checked for nutrition, safety tags and taste (decision 0008, reopened). Daniel's own criteria in 0008 are (1) the ingredients can be found in Romania and (2) the dish tastes genuinely good; "the cuisine does not matter in itself". This note tests whether "Romanian" is a useful stand-in for those two criteria, and how much.

Related: [README.md](README.md) (licences, not redone here), [q1-tested-sources.md](q1-tested-sources.md), [q2-taste-quality-science.md](q2-taste-quality-science.md) (taste checking), research/areas/07-region-diet-choices.md (Romanian diet, Orthodox fasting, price sources), decisions 0002 and 0008.

**Grades.** **A** = peer-reviewed primary paper, systematic review or official statistic, abstract or full text read. **B** = official or peer-reviewed source seen only through a search-engine excerpt, or a weaker design (retrospective, single-arm). **C** = press report, my own count or calculation, practitioner knowledge, or my judgement. **[excerpt]** = wording from a search excerpt; the page itself was not opened.

**Access limits in this session.** insse.ro (INS), ec.europa.eu (Eurostat), mdpi.com, forbes.ro, datasets-server.huggingface.co and the Hugging Face file CDN were blocked. INS and Eurostat figures below therefore come from press reports or search excerpts and are marked as such. PubMed and PMC full text came through the PubMed tool. The UniTools recipe file came from raw.githubusercontent.com. No personal data was sent anywhere; the only searches were generic topic queries.

---

## Summary

1. **"Translated into Romanian" means the words are Romanian. "Romanian cuisine" (better: *what people in Romania actually cook*) means the food is.** A translated US or world recipe still asks for canned pumpkin, cups, °F, cheddar or gochujang. It ignores fast days and assumes an oven and kitchen gadgets the cook may not have. Translation fixes the language, not the food.
2. **The strongest reasons are practical, not cultural, and they are Daniel's own criteria.** In a 501-recipe open world set (UniTools, my count), **29%** of recipes need at least one ingredient a typical Romanian supermarket outside the big cities does not stock. Only **7%** fit a normal Orthodox fast day (no meat, dairy, eggs or fish) and **13%** a fish day. Meanwhile **170-184 days a year** (2026-2028, my calculation from the Romanian Church's rules) are fast days for someone who keeps them all. That is about half the year. A translated foreign library therefore fails criterion 1 for nearly a third of recipes and leaves a devout user with very few choices on half their days. (Grade C, own count; the rules behind it are B.)
3. **Familiar food also helps people stick with a diet, but the evidence is moderate, not strong.** Weight loss in diet trials follows adherence, not diet type (JAMA 2005, r = 0.60 vs 0.07; A). Culturally adapted diabetes education improves HbA1c by 0.4-0.5 percentage points at 3-6 months (Cochrane 2014, 33 RCTs; A), but those trials do not isolate the food itself. When cultural adaptation *was* tested on its own, only 5 of 17 studies showed an effect (systematic review 2013; A for the review, so the claim "culture alone improves adherence" is only B/C). "Familiarity" is one of nine stable food-choice motives (Food Choice Questionnaire; A). There is **no** study of recipe apps that compares translated foreign recipes with local ones. Engagement claims are inference (C).
4. **Familiar dishes are also the best taste anchor we have.** Q2 found that the best *available* signal for taste without cooking is how *typical* a recipe is, while calling it "a proxy with thin direct evidence, not a measured law" (one burger study; see Q2 §Summary 3). [Fixed in verification: the earlier wording "most reliable predictor" overstated Q2.] For Romanian users, "typical" means typical in Romania. It also means Daniel can actually judge his cook-tests against a known standard.
5. **Recommendation:** treat "Romanian" as *"cooked and liked in Romania today"*, not as "of Romanian origin". Pizza, pasta, shaorma, musaca, pilaf and gulaș all count. Proposed mix of **base dishes**: ~45% Romanian and regional (Romanian, Moldovan, Balkan, Hungarian or Turkish-influenced dishes eaten in Romania), ~35% international dishes already mainstream in Romania, ~20% other world dishes, made only with Romanian supermarket ingredients. Hard rules: every recipe passes an ingredient-availability check, and **at least 40% of all recipes are fast-compatible** (a planner constraint, see §4). Translation stays the method for the **EN** side, not the source of the RO side.

---

## 1. Plain explanation: "translated into Romanian" vs "Romanian cuisine"

| | Translated recipe (e.g. a US pumpkin pie, translated) | Recipe from what Romanians cook (e.g. *plăcintă cu dovleac*) |
|---|---|---|
| Language | Romanian words | Romanian words |
| Ingredients | "1 can (425 g) pumpkin purée", "graham crackers", "evaporated milk" | Fresh *dovleac plăcintar* (bought or grown in autumn), flour, sugar, cinnamon; a fast version with oil and no dairy or eggs |
| Units | cups, ounces, sticks of butter, 425 °F | grams, ml, *linguri*, °C, and "oven on medium" for a gas oven (*aragaz*) |
| Shopping | Some items imported or missing (§2.3) | Found at Lidl, Kaufland, Profi or the market |
| Fasting | Usually contains dairy or eggs. A user who fasts has to give it up or improvise | Fast versions are part of the tradition (*de post*) |
| Taste reference | The user has never eaten it, so cannot tell if it came out right | The user knows how it should taste, so it is easy to judge and easy to like |
| Name | Literal translation, sometimes misleading (e.g. "cottage cheese" ≠ *brânză de vaci*; "sour cream" ≠ *smântână* when boiled) | Real dish names people search for and recognise |

The table's point is not "only Romanian dishes". Romanians eat plenty of foreign food. A good spaghetti bolognese made with Romanian supermarket ingredients and grams **is** Romanian home food today. The useful test is not where a dish comes from. It is: *would a home cook in Romania make this, with what they can buy, on the days they can eat it, and like it?*

---

## 2. Findings

### 2.1 Do culturally familiar foods improve adherence and app engagement?

| # | Source | What it shows | Limits | Grade |
|---|---|---|---|---|
| 2.1.1 | Dansinger ML et al. *Comparison of the Atkins, Ornish, Weight Watchers, and Zone diets.* JAMA 2005;293(1):43-53. PMID 15632335. [doi:10.1001/jama.293.1.43](https://doi.org/10.1001/jama.293.1.43) | RCT, n = 160. Weight loss correlated with self-reported adherence (r = 0.60, P < .001), not with diet type (r = 0.07, P = .40). 1-year completion was only 50-65%. | Old trial; US; adherence self-reported. It shows that **adherence** matters, not that familiarity causes adherence | A |
| 2.1.2 | Attridge M et al. *Culturally appropriate health education for people in ethnic minority groups with type 2 diabetes.* Cochrane 2014. PMID 25188210. [doi:10.1002/14651858.CD006424.pub3](https://doi.org/10.1002/14651858.CD006424.pub3); update Creamer J et al. Diabet Med 2016, PMID 26202820, [doi:10.1111/dme.12865](https://doi.org/10.1111/dme.12865) | 33 RCTs, 7,453 people. HbA1c fell 0.4% at 3 months and 0.5% at 6 months (high-quality evidence), and 0.2-0.3% at 12-24 months, compared with usual care. | Compared with *usual care*, not with the same education without the cultural adaptation, so the cultural element is not isolated. Minorities in high-income countries, not a majority population | A (for the effect of the package); C (for "culture alone") |
| 2.1.3 | Nierkens V et al. *Effectiveness of cultural adaptations of interventions aimed at smoking cessation, diet, and/or physical activity in ethnic minorities.* PLoS One 2013;8(10):e73373. PMID 24116000. [doi:10.1371/journal.pone.0073373](https://doi.org/10.1371/journal.pone.0073373) | The one review that compared adapted vs the same intervention unadapted: **5 of 17** studies showed a significant effect of the adaptation. Packages of adaptations, family involvement and higher intensity worked better. Adaptations "seem to be more effective" for smoking than for diet and physical activity. | All US; several small studies (the authors note "several small non-effective studies"); searches covered 1997-2009 | A (review); it shows the evidence for culture *alone* is weak |
| 2.1.4 | Zeng Q et al. *Cross-cultural adaptation of Mediterranean-type diets … in Chinese adults.* Front Nutr 2026;13:2004776. PMID 43134978. [doi:10.3389/fnut.2026.2004776](https://doi.org/10.3389/fnut.2026.2004776) | Culturally adapted Mediterranean-type diets "may reduce BMI" (MD -0.9 kg/m², low certainty). "Cultural adaptation has not been established as an independent effect modifier." | Sparse, low certainty | A (as a review); it confirms the cultural effect is unproven |
| 2.1.5 | Steptoe A, Pollard TM, Wardle J. *The Food Choice Questionnaire.* Appetite 1995;25(3):267-84. PMID 8746966. [doi:10.1006/appe.1995.0061](https://doi.org/10.1006/appe.1995.0061) | "Familiarity" is one of nine factors that drive food choice (with health, mood, convenience, sensory appeal, natural content, price, weight control, ethical concern). Price and convenience are separate factors, both relevant here. | UK sample, 1995. Shows familiarity is a real motive, not how big it is for Romanians | A |
| 2.1.6 | Pliner P, Hobden K. *Food neophobia scale.* Appetite 1992;19(2):105-20. PMID 1489209. [doi:10.1016/0195-6663(92)90014-w](https://doi.org/10.1016/0195-6663(92)90014-w) | Reluctance to eat novel foods is a measurable trait. It predicted actual food choice in lab studies and correlated with trait anxiety, age, experience seeking and familiarity/experience with unusual foods (the abstract gives no directions). | Trait varies a lot between people. Some users will *want* new food | A |
| 2.1.7 | Vida Health Spanish-language, culturally adapted diabetes app. JMIR Form Res 2022. PMID 36476397. [doi:10.2196/40278](https://doi.org/10.2196/40278) | n = 182. HbA1c -1.23 points, larger in highly engaged users. | Retrospective, no control, company-run. It cannot separate the cultural adaptation from the coaching | B (C for the cultural claim) |
| 2.1.8 | Search for studies of recipe or meal-planning apps that compare local and translated foreign recipe sets | **None found** (PubMed queries on culture + nutrition app + engagement, and on recipe recommendation + regional preference). | Absence of evidence | — |
| 2.1.9 | Q2 of this series ([q2-taste-quality-science.md](q2-taste-quality-science.md) §Summary 3) | The best *available* taste signal without cooking is **typicality**: recipes close to how many people already make a dish tend to be liked (Stanford burger study, n = 101 blind tasters, PMID 42362594). The authors *assume* popularity as a proxy for palatability; the tasting supported it for one dish. | US tasters; one dish type; a proxy, not a measured law (Q2's own words) | A as a reported method; the claim "typicality predicts taste in general" is C |

**Reading.** People stick with diets they find easy and pleasant, and sticking is what produces results (A). Familiar food is one plausible lever (A for "familiarity is a food-choice motive"). But the trials that tried to isolate "culturally adapted content" show small or inconsistent effects (A-grade reviews, so the conclusion "culture alone is a big lever" is only **B/C**). The stronger, more direct reasons for Nouri are the practical ones in §2.3-2.5, which act as hard filters rather than soft preferences.

### 2.2 What Romanians actually eat

| # | Source | Finding | Grade |
|---|---|---|---|
| 2.2.1 | Eur J Nutr 2026, *Beyond total ultra-processed food intake …* PMID 43111590, PMC13820193. [doi:10.1007/s00394-026-04151-z](https://doi.org/10.1007/s00394-026-04151-z) (full text read) | Romania **has a national adult dietary survey in the EFSA EU Menu format**: "RO-DIET-NATIONAL-STUDY", data collected in **2019**, **1,730 adults**, two non-consecutive 24-hour recalls, FoodEx2-coded. Access was "granted through EFSA with the permission of the data owners". Romania had the lowest diet-quality score of the four countries (GDQS 13.2 vs 15.3-15.9 out of 49). Refined grains and baked goods made up the largest UPF share in Romania and Italy. In the main analysis Romania's UPF energy share was 40.5% (Italy 37.3%, Finland 49.0%, Netherlands 52.4%); it became the lowest (6.6% vs 9.9-28.0%) only in a sensitivity analysis that reassigned uncertain items, mostly bakery products. [Main-analysis figure added in verification.] | A |
| 2.2.2 | EFSA Comprehensive European Food Consumption Database (https://www.efsa.europa.eu/en/data/food-consumption-data) | This is where the Romanian 2019 survey's summary statistics (chronic consumption by FoodEx2 food group, g/day) would be published. EFSA's network minutes say the next database release is planned for December 2026 [excerpt]. I could not open the database here, so I could not confirm that the Romanian adult survey's summary tables are in the current public release. | B / **unverified** |
| 2.2.3 | Older Romanian EFSA-harmonised survey: DIETA-PILOT 2012, children and adolescents only, single 24-hour recall (FAO GIFT microdata catalogue https://microdata.fao.org/index.php/catalog/2925) [excerpt] | Not useful for adults | B |
| 2.2.4 | INS food availability for consumption, 2023 (*Disponibilitățile de consum ale populației*), via press [excerpt] | Per inhabitant per year: cereals (grain equivalent) **198.5 kg**; wheat and rye 157.7 kg; maize **35 kg** (mămăligă country); rice 5.2 kg. Meat: **pork ~38 kg**, **poultry ~28-29 kg**, beef ~5 kg, sheep and goat ~2.7 kg. Outlets disagree slightly (poultry 28.2 vs 29 kg). 2024 [press]: pork 38.2 kg, poultry 30.5 kg. | B (press, INS site blocked) |
| 2.2.5 | INS household budget survey (ABF), 2021, via press [excerpt] | Per person per month: bread **7.38 kg**, fresh meat 3.88 kg (5.37 kg with meat products), milk 5.45 L, potatoes 3.02 kg. 2024: average spending 2,800 lei per person per month, of which **178 lei of food came from own resources** (garden, animals) [press] | B |
| 2.2.6 | Eurostat household budget shares, via Eurostat news and press [excerpt] | Romania spends the **largest share of household consumption on food in the EU**: 24.8% in 2021 per one secondary source citing Eurostat news ddn-20230201-1; other secondary reports of the same release give 25.2% or "25%", with an EU average of 14.3% in 2021 (verification, search excerpts only; release page not opened). 27.8% in 2018 and an EU average of 13.2% in 2024 are unchecked. Romania's food *price level* is the lowest in the EU (~76% of the EU average, earlier year). | B |
| 2.2.7 | research/areas/07-region-diet-choices.md | Romanians eat the least fruit and vegetables in the EU (fewer than 40% eat fresh vegetables daily; OECD 2024) | B (as graded there) |
| 2.2.8 | EvZ online poll, *Sarmalele, mâncarea preferată a românilor* (https://evz.ro/sondaj-evz-sarmalele-mancarea-preferata-a-romanilor.html) [excerpt] | Sarmale 42%, soups (*ciorbe*) 20%, mămăligă/bulz 15%, roast and mici 13%, brânză cu ceapă 10%. Tazz/Cult Research (n = 406): bean stew (*fasole*) was the top National Day craving (24%). iVox/Agricola: >80% say home-cooked food tastes better. | C (self-selected polls, date unclear) |

**What this means for recipes.** The everyday base is bread, mămăligă, potatoes, pork and chicken, dairy (*telemea*, *brânză de vaci*, *smântână*), cabbage and pickles, beans, soups (*ciorbe* and *supe*), and seasonal produce, often home-grown. The everyday problem is a low intake of vegetables, fruit and whole grains. A recipe library that is "healthy foreign food" will be unfamiliar. A library of "healthier versions of what Romanians already cook" (more vegetables in the ciorbă, beans and lentils, wholegrain bread, less salt and fewer processed meats) works with existing habits instead of against them. The EFSA-format 2019 survey is the right data to weight the dish list by real consumption once it can be opened (see unverified list).

### 2.3 Ingredient availability and price: Romania vs US/UK recipe sets

**Own count (grade C).** In the UniTools World Recipes file (501 recipes, 127 countries, CC BY-SA 4.0; analysed locally, nothing copied into the repo), **147 recipes (29%)** need at least one ingredient I judged not stocked by a typical Romanian supermarket outside Bucharest or Cluj. Examples: galangal and lime leaves (tom yum), asafoetida (dal), achiote, ancho and guajillo (tacos al pastor), gochujang and gochugaru (Korean), doubanjiang (mapo tofu), dashi and mirin (katsudon), plantain, cassava leaves, teff and injera. The list is my judgement. Some of these items are sold in big-city Asian shops or online, at specialty prices.

**Typical US/UK recipe items and the Romanian reality (grade C unless marked):**

| US/UK item | In Romania | Effect on a translated recipe |
|---|---|---|
| Canned pumpkin purée | No canned product found in searches. A **frozen** pumpkin purée (Edenia, 400 g) is sold online in Bucharest [excerpt: sezamo.ro]. Fresh *dovleac plăcintar* is common in autumn | Recipe needs rewriting (roast and purée fresh pumpkin) or fails |
| Cups, ounces, sticks, °F | Not used. Grams, ml, *lingură*/*linguriță*, °C. Many kitchens have gas ovens (*aragaz*) with unmarked or imprecise dials (equipment ownership data **unverified**, INS site blocked) | Volume measures for flour vary a lot by how the cup is filled. Conversion must be done per ingredient and checked |
| Cheddar, Monterey Jack, Colby, American cheese | Cheddar is sold in large chains as an imported product. Local equivalents for melting are *cașcaval*; for crumbling, *telemea* or *brânză* | Swap changes salt and melt. A translated recipe does not say so |
| Cottage cheese, ricotta, cream cheese | *Brânză de vaci* is drier and more acidic than US cottage cheese. Ricotta and cream cheese are in big chains | Literal translation gives a different result in baking |
| Heavy cream, half-and-half, buttermilk | *Smântână pentru gătit/frișcă* exists. Half-and-half does not. *Lapte bătut* or *sana* are close to buttermilk but not the same | Needs a substitution table |
| Kosher salt, baking mixes, canned soups ("cream of mushroom"), graham crackers | Mostly absent or imported | Recipe needs rewriting |
| Price | Imported specialty items are priced like in Western Europe, while Romanian incomes are lower and food takes ~25% of the household budget (§2.2.6). One price point found: sheep *telemea* ~68 lei/kg at Kaufland, early 2025 [excerpt, gandul.ro]. I found no Romanian cheddar price; in Germany cheddar is ~18-19 €/kg [excerpt, supermarktcheck.de] | Cost-per-serving (0008 #3) penalises imported-ingredient recipes. Price data must come from permitted sources (area 07: Monitorul Prețurilor needs permission; no scraping) |

UK recipes are closer than US ones (grams and °C, EU-like supermarkets), but they still lean on items that are rare in Romania (double cream, specific cheeses, Marmite, golden syrup, self-raising flour).

### 2.4 Orthodox fasting: how many days, and how many foreign recipes fit

**Fast days per year (grade C, my calculation; rules B).** I counted the Romanian Orthodox Church's rules for 2026-2028: Orthodox Easter by the Julian paschalion; fixed feasts on the revised (Gregorian) calendar the Romanian Church uses; Great Lent 48 days; Nativity fast 15 Nov-24 Dec (40 days); Dormition fast 1-14 Aug; Apostles' fast from the Monday after All Saints to 28 June; 5 Jan, 29 Aug and 14 Sep; and all Wednesdays and Fridays except the fast-free weeks (25 Dec-4 Jan, the week after the Publican and Pharisee, cheese-fare week, Bright Week and the week after Pentecost). Sources for the rules: basilica.ro and Romanian press summaries [excerpt], research/areas/07 [27].

| Year | Orthodox Easter | Fast days | Of which Wed/Fri | Apostles' fast |
|---|---|---|---|---|
| 2026 | 12 Apr | **184** | 58 | 21 days |
| 2027 | 2 May | **170** | 64 | 1 day |
| 2028 | 16 Apr | **180** | 58 | 17 days |

So **170-184 days a year (47-50% of days)** for someone who keeps every fast. That is at or below the 180-200 often quoted in Greek Orthodox nutrition literature (area 07, [26][27]). The reason for the gap is **not established**. [Fixed in verification: the earlier text called that literature "old-calendar" and blamed a shorter Romanian Apostles' fast. But the Church of Greece also uses the revised calendar for fixed feasts, so its Apostles' fast varies in the same way. The Cretan studies (Sarri 2003/2004, PMID 12753698, 15333159) count Christmas 40 d, Lent 48 d and Assumption 15 d; the 180-200 total is not derived in those abstracts. Different counting conventions (cheese-fare week, Wed/Fri in fast-free weeks, the 15th of August) are the likely cause, but that is C.] Cheese-fare week (meat-free, dairy allowed) is not counted. Within fast days, the strictness varies: fish allowed on some days (e.g. Annunciation, Palm Sunday, Transfiguration, and many weekends in the Nativity fast: press sources disagree on 14 vs 15 fish days in 2026 [excerpt]), oil and wine on others, strict days (no oil) on others. How many Romanians keep all, some or none of the fasts was **not found** (no poll located). Census figures for Orthodox affiliation were not re-checked here.

**How many foreign recipes fit (grade C, own count on UniTools, n = 501, ingredient-ID rules: meat, stock, dairy, eggs, fish/seafood, oil):**

| Category | Recipes | Share |
|---|---|---|
| Fits a normal fast day (no meat, stock, dairy, eggs or fish; oil allowed) | 36 | **7.2%** |
| Fits a fish-allowed day | 66 | **13.2%** |
| Fits a strict day (also no oil) | 4 | **0.8%** |
| Vegetarian with dairy (fits no fast day) | 123 | 24.6% |
| Contains meat | 270 | 53.9% |

Notes: (a) The dataset's own "vegan" tag marks 45 recipes, but at least 9 of them are not vegan by the verifier's re-check of the JSON. 4 have a non-vegan item in the dish itself: samosa (ghee), jollof rice (chicken stock), callaloo (butter), Trinidad roti (ghee *and* chicken). 5 more list eggs, cheese or yoghurt "to serve": waakye, gallo pinto, gallo pinto nicaragüense, api morado, bolani. Imqaret lists "margarine or lard". [Fixed in verification: the earlier count was 6.] Hand tags are unreliable, which supports 0008's rule that tags are computed. (b) All 8 Romanian/Moldovan recipes in the set contain meat or dairy. Its Moldovan *mucenici* use milk, butter and eggs, while the Muntenian boiled *mucenici* eaten on 9 March, in Lent, are traditionally *de post*. Even "Romanian" recipes from a foreign set miss the fasting dimension. (c) Big US sets (Food.com, Allrecipes) could not be analysed here (research-only licences, and the Wikibooks dump was blocked). I expect a similarly low share, but that is **unverified**.

**Consequence.** If half the days are fast days for a devout user and only 7-13% of a foreign library fits those days, a 10,000-recipe translated library gives that user roughly 700-1,300 options on fast days, mostly unfamiliar ones (Indian dals, Asian stir-fries). Those are also the recipes most likely to need specialty ingredients. Romanian cuisine has a large native *de post* repertoire (*fasole bătută*, *ciorbă de legume*, *sarmale de post*, *ghiveci*, *zacuscă*, *iahnie*, *plachie de pește*, *mâncare de cartofi*) that is familiar, cheap and made from local ingredients.

### 2.5 Units, equipment and cooking context (grade C unless marked)

- **Units:** Romanian recipes use grams, ml, *lingură*/*linguriță* and *cană* (a mug of about 200-250 ml, not the US 240 ml cup). US recipes use volume for dry goods. Converting flour, sugar and grated cheese from cups to grams needs per-ingredient densities, and errors change texture (Q2: texture failures are a major cause of disliking, Foods 2026, PMID 42279812, A).
- **Oven:** many homes cook on a gas stove with oven (*aragaz*). Dials are often marked 1-8 or unmarked. Recipes should give °C *and* a visual doneness cue. Household equipment shares (microwave, food processor, slow cooker, air fryer) could not be checked (INS *Condițiile de viață* blocked) and are **unverified**. US slow-cooker and stand-mixer recipes assume equipment that is not standard here.
- **Seasonality and own production:** 178 lei per person per month of food comes from own resources (2024, press [excerpt]). Rural households cook with what the garden gives (autumn pumpkins, summer vegetables, winter pickles and *murături*). A Romanian library can use seasons. A translated one does not know them.
- **Language and names:** Romanian dish names are what users search and recognise. Literal translations of foreign names ("cartofi dulci" for sweet potatoes, "dovlecel" for zucchini, "brânză cottage") are right in words but can mislead in the kitchen (§2.3).

---

## 3. How much does it matter? (verdict per reason)

| Reason | Effect on Nouri | Evidence grade | Size |
|---|---|---|---|
| Ingredients must be buyable in Romania (Daniel's criterion 1) | Hard filter; ~29% of a world set fails it | C (own count) | **Large** |
| Orthodox fast days (~half the year for the devout; 0002 #9) | Hard filter on those days; 7-13% of a world set fits | C (own calculation and count; rules B) | **Large** for fasting users, nil for others |
| Cost per serving (0002 #15, core feature) | Imported items are expensive where food takes ~25% of spending | B | Medium |
| Taste judged without cooking (Q2) | Typical, familiar dishes are the best taste anchor and are easier to cook-test | A/B (Q2) | Medium-large |
| Adherence and engagement from familiarity | Plausible; trials of cultural adaptation alone are inconsistent | A for the reviews; **B/C** for the claim | Small-medium |
| Units and equipment | Fixable by careful conversion, but every converted recipe is a new, untested recipe | C | Medium (it is a quality risk, not a blocker) |
| Pure "national identity" | Not a goal (0008: "the cuisine does not matter in itself") | — | Nil |

**Bottom line:** it matters a lot, but mostly for the reasons Daniel already set (findable ingredients, tasty), plus fasting and cost, which are both core Nouri features. "Translation" is fine for **language**. It is not a way to **source** the Romanian library.

---

## 4. Recommendations

1. **Define the target as "food cooked and liked in Romania today".** Origin does not matter: Italian pasta, Greek salad, Turkish or Balkan dishes, shaorma-style wraps and Chinese-style stir-fries are all in. What matters is what is in the pot.
2. **Recommended mix of base dishes** (grade C: a judgement, not derived from data; revisit when the RO-DIET 2019 tables can be opened) (before variants; Q2 recommends a few hundred to low thousands of base dishes plus controlled variants to reach the 10,000-15,000 count):
   - **~45% Romanian and regional:** Romanian and Moldovan staples and their lighter versions (*ciorbe*, *tocănițe*, *mâncăruri de legume*, *sarmale*, *fasole*, *ghiveci*, *mămăligă* dishes, *salate de boeuf/vinete*, *plăcinte*), plus Balkan, Hungarian and Turkish dishes eaten in Romania (musaca, pilaf, gulaș, *ardei umpluți*, *chiftele*, *zacuscă*).
   - **~35% international dishes already mainstream in Romania:** pasta and risotto, pizza at home, Greek and Mediterranean dishes, French and German classics, simple Asian stir-fries with supermarket sauces (soy sauce, not doubanjiang), Mexican-style beans and wraps.
   - **~20% wider world dishes**, but only if every ingredient passes the availability check (rule 3) and the dish passes the same taste pipeline. This keeps variety for adventurous users (neophobia varies, 2.1.6).
3. **Hard checks on every recipe (extends 0008 #3):** (a) every ingredient is flagged `available_ro: everywhere | big_cities | specialty` and only `everywhere` is allowed by default (user setting to allow more); (b) units are grams/ml with household measures (*lingură*, *linguriță*, *cană* 250 ml) and °C plus a visual cue; (c) no equipment beyond stove, oven, pot, pan and grater unless tagged.
4. **Fasting coverage is a library quota, not an afterthought.** At least **40% of all recipes** should be fast-compatible (vegan with oil), with a strict (no-oil) subset of at least 5% and a fish-day subset. Every Romanian base dish that has a traditional *de post* form gets it as a variant. Check the quota per meal type (breakfast, lunch, dinner, snack), because breakfasts are the hardest (dairy and eggs). Rationale: about half of a devout user's days are fast days (§2.4), and the planner must still offer varied weekly plans then. The 40% and 5% figures are judgement (C): how many users keep the fasts is unknown (§5).
5. **Translation is for the EN side.** Write each recipe in RO from Romanian practice, then translate to EN, which is low risk. Do not source RO recipes by translating EN corpora. That is also where the licence problems are (README §2).
6. **Weight the dish list by real consumption** when the EFSA/RO-DIET 2019 summary tables can be opened (needs efsa.europa.eu access). Until then, use Wikidata's Romanian dish list (CC0, README §2) plus the INS staples in §2.2.
7. **Use familiarity in the app, carefully:** label dishes with names users know, show "classic" vs "lighter version", and let users mark dishes they already like. All of this works on device; no personal data leaves the phone (0009).
8. **Price:** cost per serving uses estimated Romanian prices from permitted sources only (area 07: INS indices are public; Monitorul Prețurilor needs permission or a data agreement; no scraping). No paid price data without Daniel's approval.

**Before publishing (0002 "private first"):** nothing in this note adds a publication-only restriction. UniTools was only *counted* here. Nothing was copied into the repo, so its share-alike terms are not triggered (README §3). If the EFSA microdata (not just public summaries) were ever wanted, access goes "through EFSA with the permission of the data owners" (PMID 43111590), so it would need an application, not a download.

---

## 5. Unverified (re-check before relying on it)

- The Romanian 2019 EU Menu adult survey (RO-DIET-NATIONAL-STUDY, n = 1,730): its EFSA supporting-publication report and whether its summary statistics are in the current public EFSA Comprehensive Database. Seen only as a citation in PMID 43111590; efsa.europa.eu was not opened.
- INS 2023/2024 per-capita figures (pork, poultry, cereals, bread, milk, potatoes): from press reports, with small disagreements between outlets. Check the INS tables (insse.ro blocked here).
- Eurostat food budget share for Romania in 2024 and the 76% price level: from excerpts only.
- Household kitchen equipment shares in Romania (gas oven, microwave, food processor, air fryer): not found.
- Share of Romanians who keep all, some or no Orthodox fasts: no poll found. The Orthodox share in the 2021 census was not re-checked.
- Fast-day counts (170-184/yr): my own calculation from the general rules. They do not include local or monastic variations or the exact fish/oil days. Check against the Patriarchate's printed calendar (*calendarul creștin-ortodox*) for 2027 before building the calendar engine.
- The 29% "hard to find" share: based on my own ingredient list. A shop check (Lidl, Kaufland, Profi, Carrefour, Mega Image) would firm it up.
- No canned pumpkin purée in Romanian shops: absence in search results only.
- Share of fast-compatible recipes in large US sets (Food.com, Allrecipes): not measured. I expect it to be similar to UniTools or lower.
- The EvZ, Tazz and iVox polls: self-selected or small; dates unclear.

---

## 6. Sources

**Peer-reviewed (read via PubMed/PMC):**
- Dansinger ML et al. JAMA 2005;293(1):43-53. PMID 15632335. https://doi.org/10.1001/jama.293.1.43
- Attridge M et al. Cochrane Database Syst Rev 2014, CD006424.pub3. PMID 25188210. https://doi.org/10.1002/14651858.CD006424.pub3
- Creamer J et al. Diabet Med 2016;33(2):169-83. PMID 26202820. https://doi.org/10.1111/dme.12865
- Nierkens V et al. PLoS One 2013;8(10):e73373. PMID 24116000. https://doi.org/10.1371/journal.pone.0073373
- Zeng Q, Jia D, Xue S. Front Nutr 2026;13:2004776. PMID 43134978. https://doi.org/10.3389/fnut.2026.2004776
- Steptoe A, Pollard TM, Wardle J. Appetite 1995;25(3):267-84. PMID 8746966. https://doi.org/10.1006/appe.1995.0061
- Pliner P, Hobden K. Appetite 1992;19(2):105-20. PMID 1489209. https://doi.org/10.1016/0195-6663(92)90014-w
- *Beyond total ultra-processed food intake: food group-specific contributions to diet quality across four European countries.* Eur J Nutr 2026. PMID 43111590, PMC13820193. https://doi.org/10.1007/s00394-026-04151-z
- Spanish-language culturally adapted diabetes program (Vida Health). JMIR Form Res 2022. PMID 36476397. https://doi.org/10.2196/40278
- Via Q2: Tac et al. npj Sci Food 2026, PMID 42362594, https://doi.org/10.1038/s41538-026-00953-x; Tac et al. Foods 2026, PMID 42279812, https://doi.org/10.3390/foods15112026

**Data:**
- UniTools World Recipes v2.0.0, CC BY-SA 4.0: https://github.com/farcrak/unitools-recipes (file `unitools-recipes-v1.json`, fetched from raw.githubusercontent.com on 2026-12-16; counted only)
- EFSA food consumption data: https://www.efsa.europa.eu/en/data/food-consumption-data [excerpt]; 18th FCD Network minutes https://www.efsa.europa.eu/sites/default/files/2026-10/18th_network_minutes_agreed.pdf [excerpt]
- FAO GIFT, Romania DIETA-PILOT 2012: https://microdata.fao.org/index.php/catalog/2925 [excerpt]

**Official statistics through press or excerpts (B):**
- INS, *Disponibilitățile de consum ale populației 2023*: https://insse.ro/cms/sites/default/files/field/publicatii/disponibilitatile_de_consum_ale_populatiei_anul_2023.pdf (blocked); meat figures via https://meat-milk.ro/article/paradoxul-carnii-in-romania-productie-in-scadere-consum-si-importuri-in-ascensiune-ins-2024-2025-RjifUkL4 and https://www.dailybusiness.ro/diverse/romanii-14-522890/ [excerpt]; cereals via https://www.forbes.ro/?p=429591 [excerpt]
- INS ABF 2021 and 2024 via https://www.stiripesurse.ro/ins-consumul-de-paine-si-produse-de-franzelarie-a-scazut_2449135.html and https://www.digi24.ro/digieconomic/consumer/date-ins-veniturile-totale-medii-lunare-au-crescut-cu-15-anul-trecut-la-8-270-lei-pe-gospodarie-56839 [excerpt]
- Eurostat: https://ec.europa.eu/eurostat/web/products-eurostat-news/w/ddn-20230201-1; https://www.romania-insider.com/society/romanian-households-highest-share-income-food-eu; https://www.nsi.bg/en/press-release/ravnishta-na-potrebitelski-ceni-v-es-8317 [excerpt]

**Fasting rules (B/C):** basilica.ro pages cited in research/areas/07 [27]; https://stirileprotv.ro/divers/cand-incepe-postul-craciunului-in-2026-in-ce-zile-este-dezlegare-la-peste-si-cat-dureaza.html; https://agerpres.ro/culte/2026/02/23/a-inceput-postul-pastelui-praznicul-invierii-domnului-sarbatorit-pe-12-aprilie-patriarhul-daniel-pos--1530776 [excerpt]

**Availability, prices and polls (C):** https://sezamo.ro/en-RO/22379-edenia-pumpkin-puree; https://www.gandul.ro/actualitate/de-necrezut-cu-cat-se-vinde-1-kg-de-telemea-in-kaufland-la-inceput-de-2025-reactia-asociatiei-pentru-protectia-consumatorilor-din-romania-20396242; https://www.supermarktcheck.de/kaufland/sortiment/cheddar/; https://evz.ro/sondaj-evz-sarmalele-mancarea-preferata-a-romanilor.html [all excerpt]

## Check log
- Re-ran the fast-day count for 2026-2028 (Orthodox Easter dates 12 Apr 2026, 2 May 2027 and 16 Apr 2028 match the published dates; 2026 confirmed by Agerpres [excerpt]).
- Re-checked the UniTools counts and the 8 RO/MD recipes' ingredients directly in the JSON.
- PubMed abstracts for all A-graded items were read in this session. PMID 43111590 was read in full text (PMC).
- Not done: no shop visits, no EFSA database download, no INS tables (blocked).

---

## Verification (adversarial check, 2026-12-16)

Done by a second agent. Sources re-opened through PubMed (abstracts for all 11 cited PMIDs; full text of PMC13820193 and PMC3792111), the UniTools JSON re-downloaded from raw.githubusercontent.com and re-counted with an independent script, the fast-day count recomputed from scratch, and decisions 0002/0008, Q2, area 07 and the README cross-checked. romania-insider.com and ec.europa.eu could not be opened (network); Eurostat figures were checked by search excerpt only.

**Checked and correct**
- Dansinger 2005 (PMID 15632335): n = 160; r = 0.60 (P < .001) for adherence vs r = 0.07 (P = .40) for diet type; completion 50-65%. Correct.
- Attridge 2014 Cochrane (PMID 25188210): 33 trials, 7,453 people; HbA1c -0.4% at 3 mo and -0.5% at 6 mo (high quality), -0.2% at 12 mo, -0.3% at 24 mo (moderate); control = usual care. Correct. Creamer 2016 (PMID 26202820) citation correct.
- Nierkens 2013 (PMID 24116000): 17 studies, all US, 5 significant; packages, family values and higher intensity; smoking > diet/PA; searches 1997-2009. Correct.
- Zeng 2026 (PMID 43134978): BMI MD -0.90 kg/m², low certainty; quote "cultural adaptation has not been established as an independent effect modifier" is verbatim.
- Steptoe 1995 (PMID 8746966): nine factors, list correct. Pliner 1992 (PMID 1489209): correct after the wording fix below.
- Vida Health (PMID 36476397, Edwards C et al.): n = 182, -1.23 points, retrospective, authors are company staff. Correct.
- Eur J Nutr 2026 (PMID 43111590, full text): RO-DIET-NATIONAL-STUDY, 2019, 1,730 adults; two non-consecutive 24 h recalls; FoodEx2; access "granted through EFSA with the permission of the data owners" (verbatim); GDQS 13.2 vs 15.3-15.9 out of 49; refined grains and baked goods the leading UPF group in Italy and Romania; 6.6% vs 9.9-28.0% in the sensitivity analysis. Correct.
- Fast days: the verifier's own script, using the stated rules, gives **184 / 170 / 180** (2026/2027/2028), Wed/Fri **58 / 64 / 58** and Apostles' fast **21 / 1 / 17** days. Orthodox Easter 12 Apr 2026, 2 May 2027 and 16 Apr 2028 are correct. The rules themselves (e.g. whether cheese-fare Wed/Fri count) remain B/C, as stated.
- UniTools: 501 recipes, 127 countries, licence "CC BY-SA 4.0" in the file header (matches file A). The 8 RO/MD recipes' ingredients match the text (Moldovan mucenici: milk, butter, egg; all 8 contain meat or dairy). Counting the file locally, without copying it into the repo, raises no licence issue. The verifier's independent keyword classifier gives fast-day 39 (7.8%), fish day 72 (14.4%), strict 5 (1.0%), meat 274 (54.7%). That is within about 1 percentage point of the author's 7.2 / 13.2 / 0.8 / 53.9%. The conclusion holds; the exact figures depend on ingredient rules.
- Cross-references: 0008 criteria quoted correctly; 0002 #9 (fasting, 14 fish days in the 2026 Nativity fast) and #15 (cost) correct; README lists Wikidata as CC0.

**Fixed in place**
1. Summary 4 and §2.1.9: "most reliable predictor" overstated Q2, which calls typicality "a proxy with thin direct evidence, not a measured law". Reworded and regraded (C for the general claim).
2. §2.4: the explanation for 170-184 vs the Greek 180-200 was wrong. Greek literature is not "old-calendar" (the Church of Greece uses the revised calendar), so a "shorter Romanian Apostles' fast" does not explain the gap. The cause is now marked as not established.
3. §2.4 note (a): the vegan-tag error count was 6. It is at least 9 (4 in the dish itself, including Trinidad roti with chicken; 5 with egg, cheese or yoghurt "to serve"), plus imqaret with "margarine or lard". This strengthens the point.
4. §2.2.1: added Romania's main-analysis UPF share (40.5%; Italy was lowest at 37.3%). Before, only the sensitivity figure, where Romania is lowest, was given, which was selective.
5. §2.2.6: secondary sources disagree on Romania's 2021 food share (24.8% vs 25.2%); the 2021 EU average per excerpts is 14.3%. Recorded.
6. §2.1.3 "mostly small" changed to the authors' own "several small non-effective studies". §2.1.6: Pliner's correlations reworded (the abstract gives no direction).
7. Summary 2: "about a third" changed to "nearly a third" (29%). Recommendations 2 (the 45/35/20 mix) and 4 (the 40% / 5% fasting quotas) are now labelled grade C judgement.

**Still unverified** (in addition to §5)
- The Eurostat release itself (ddn-20230201-1), the 2018 figure of 27.8%, the 2024 EU average of 13.2% and the food price level of ~76%. ec.europa.eu was blocked; the 76% comes from a single Bulgarian statistics-office excerpt for an unstated year.
- The INS press figures and the EvZ/Tazz/iVox polls were not re-opened by the verifier.
- The 29% "hard to find" share is still a single judge's list; not re-scored.
- Whether the Romanian Church shortens or cancels the Apostles' fast in very late-Easter years such as 2027 (1 day by the general rule) was not checked against the Patriarchate's calendar.

**Recommendations vs evidence.** They follow from the evidence. The hard filters (availability, fasting) rest on the author's own counts, which the verifier reproduced; the adherence argument is correctly graded as weak. The mix and quota percentages are design judgement and are now labelled as such. No paid option, scraping or personal-data transfer is proposed. The note's "before publishing" paragraph is accurate: UniTools was only counted, and EFSA microdata would need an application.

**Verdict: sound-after-fixes.**


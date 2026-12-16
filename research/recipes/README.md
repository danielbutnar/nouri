# Recipes for Nouri: summary for Daniel

## Quality and scale (Daniel's 10-15k goal)

Date: 2026-12-16. This section answers Daniel's new requirement (2026-12-16): **10,000-15,000 recipes, every one checked for nutrients, safety tags and taste**, because recipes Claude writes and nobody cooks may taste bad, and v1's 5,931 generated recipes felt like near-copies. It pulls together four verified notes (each ends with an independent adversarial check, verdict "sound after fixes"):

- [q1-tested-sources.md](q1-tested-sources.md): can we get recipes that are already tested or rated?
- [q2-taste-quality-science.md](q2-taste-quality-science.md): can taste be checked without cooking, and what pipeline?
- [q3-how-many.md](q3-how-many.md): how many recipes are actually needed?
- [q4-cultural-fit.md](q4-cultural-fit.md): why Romanian food and not translated recipes?

The licence findings in the earlier summary (further down this file, and files A and B) still stand and are not redone here. **Grades:** A = peer-reviewed or official source read; B = seen only as a search excerpt, or a weaker design; C = company claim, practitioner rule, or our own estimate. Items marked **[unverified]** were not confirmed. This is research, not legal advice. **Nothing was signed up for or bought, nobody was contacted, and no personal data was sent anywhere.** Decision 0008 was not edited; the decisions Daniel must take are in part 7 below.

### 1. The short answer

1. **Daniel's worry is justified.** No study has cooked a large set of AI-written recipes and had people taste them blind. The one real tasting study (Stanford burgers, 101 blind tasters) used a model trained on real recipes, a human chef wrote the cooking steps, and its "healthy" burger scored much worse: 3.8 vs 5.3 out of 7, "bland" and "dry" (Tac et al., *npj Sci Food* 2026, [doi:10.1038/s41538-026-00953-x](https://doi.org/10.1038/s41538-026-00953-x), PMID 42362594; A). [q2 §1]
2. **An AI cannot taste.** Asked to rate 15 brownie recipes, ChatGPT gave all of them 8.5-9.5 out of 10, including one where citric acid replaced all the sugar (9.5) (Torrico, *Foods* 2025, [doi:10.3390/foods14030464](https://doi.org/10.3390/foods14030464), PMID 39942062; A). AI reviewers are good at finding **mistakes** (missing steps, wrong amounts, unsafe temperatures). They cannot tell whether a correct recipe is **delicious**, and they favour text from their own model family (Panickssery et al., NeurIPS 2024, arXiv 2404.13076; B). [q2 §3.4]
3. **Tested or rated recipes cannot be bought or downloaded at this scale for Romania.** Every rated set of 10,000+ recipes is scraped from US sites, in cups, with no licence that covers app use. Test-kitchen recipes you may store exist only under paid, unpriced English contracts. The live recipe APIs forbid storing recipes. No Romanian rated or tested source with a usable licence exists. [q1 §1]
4. **10,000-15,000 *different, good* dishes is not realistic.** Real Romanian and European home cooking has a few hundred to low thousands of distinct dishes. A big number is reachable only as **base dishes plus controlled variants** (fast-day, milk-free, gluten-free, cheaper or quicker versions). [q1 §5.4, q2 §4, grade C]
5. **But a big pool *is* needed by the people Daniel had in mind.** A person with a strict fast + a medicine + an allergy + picky taste keeps only ~3-4% of a general pool, so they need ~2,600-3,000 recipes to have 60 liked main dishes left, and ~6,500-7,600 for 150 (our model, grade C). An unrestricted eater already has ~58 liked mains from 150 recipes. Building the pool **on purpose** for the hard cases (more *de post*, more naturally allergen-free dishes) roughly halves the size needed. [q3 §3]
6. **So the recommendation:** build a **quality-first pool of base dishes, each anchored to a real dish and cooked by Daniel's household before it is marked "tested"**, and grow it with **variants derived only from tested bases**, measured by **coverage per person-type**, not by the total. Treat 10,000-15,000 as a **ceiling** reached only if real use shows people running out, not as the build target.

### 2. The recommended route

**Principle:** taste comes from **cooking dishes people already make and love, then checking for defects**. It does not come from AI creativity followed by AI approval. [q2 §4]

1. **Source of dishes: real food cooked and liked in Romania today**, not translated recipe sets. Origin does not matter (pasta, musaca, pilaf, shaorma-style wraps all count); what matters is that the ingredients are in Romanian shops and the dish fits fast days and budgets. In a 501-recipe open world set, 29% needed an ingredient a typical Romanian supermarket does not stock, only 7% fit a normal Orthodox fast day, while a person who keeps every fast has **170-184 fast days a year** (2026-2028) (own counts and calculation, grade C, reproduced by the verifier; fasting rules B). [q4 §2.3-2.4]
2. **Suggested mix of base dishes** (judgement, grade C): ~45% Romanian and regional (incl. Moldovan, Balkan, Hungarian, Turkish-influenced dishes eaten here), ~35% international dishes already mainstream in Romania, ~20% other world dishes **only** with ingredients sold everywhere in Romania. **At least 40% of recipes fast-compatible**, with at least 5% strict (no oil) and a fish-day subset, checked per meal type (breakfast is hardest). [q4 §4]
3. **Each base dish is written by Claude in our own words and grams**, from the *idea* of several independent sources (what most versions contain, typical proportions, key steps), never copying wording or bulk-extracting any site (rules in the earlier summary, §4). Grounding in real recipes cuts hallucination (Hwang et al. 2023, arXiv 2306.13986; B). RO is written first; EN is a translation. [q2 Stage 1, q4 §4.5]
4. **Variants come only from tested bases**, using known swap types (pork → chicken thigh in a *tocăniță* with the cooking time adjusted by rule; a *de post* version where tradition has one). A variant is shown as "tested" only if its base was cooked **and** the swap is from a tested swap type. [q2 §4]
5. **No outside content in the repo** that is scraped, research-only or non-commercial (unchanged from the earlier summary, §5). Note: **the GitHub repo is public** (0002, 0010), so any recipe file committed is already published; the "private first" relief does not apply to anything committed.

### 3. The quality pipeline (every recipe passes all automatic stages)

| Stage | What happens | What it catches | What it cannot do |
|---|---|---|---|
| 0. Dish list | Base dishes from Wikidata (CC0) Romanian/regional/European dish items, plus Daniel's household list; weighted later by the Romanian 2019 national diet survey (RO-DIET, n = 1,730, PMID 43111590; summary tables not yet opened **[unverified]**) | Invented "dishes" nobody eats; v1 near-copies at the source | Judge any written version |
| 1. Grounded writing | Own text, grams + household measures (*lingură*, *cană* 250 ml), °C plus a visual doneness cue (many gas ovens have unmarked dials), every seasoning with an amount, "core" ingredients marked | Most hallucination; makes recipes typical by construction | Guarantee the merged version works |
| 2. Automatic checks (code, every change) | Schema; every ingredient in the food data and buyable everywhere in Romania by default; nutrients and safety tags computed (0008 #3); **ratio bands**: salt ~0.5-1.0% of finished weight in soups (warn outside 0.3-1.2%), bread salt 1.8-2.2% and hydration ~60-75% of flour, acid present in *ciorbe*, a fat floor for vegetable dishes; **safety hard-fails**: core temperatures (poultry 74 °C, minced meat 71 °C, whole cuts 63 °C + rest, USDA FSIS; A official, page not fetched), kidney beans boiled ≥10 min; plausibility of times, oven temperatures, yields | Gross seasoning errors, impossible methods, safety errors, tag mismatches | Detect bland or boring food inside the bands. Bands outside safety are warnings (grade C conventions), not fails |
| 3. Near-copy control | Ingredient-difference score between recipes of the same dish type (as in the burger study); close ones count as **variants**; ≤10 variants per base unless they differ in something a user filters on (fasting, allergen, budget, equipment) | v1's problem, measurably | Judge whether a different recipe is good |
| 4. AI defect jury | Several judges, recipe shown without its author; a fixed **defect checklist** (seasoning, acid/fat/salt balance, texture risk, step order, doneness cues, translation, "is this really that dish?"); output is a list of defects, **never a tastiness score**. A seeded set of ~50 deliberately broken recipes measures each judge's catch rate; a judge catching <80% is dropped (threshold grade C) | Writing and logic errors; many "a cook would know this is wrong" problems | Taste. Agrees with dietitians only ~68% of the time on dietetics questions (Szymanski et al., IUI 2025, arXiv 2410.20266; B) |
| 5. Cook-test (the only stage that measures taste) | Daniel's household cooks **every base dish** before it is marked cook-tested, plus a random sample of variants and untested recipes to measure their failure rate. One-minute form: "Would you make this again? yes / with changes / no"; unclear? too salty / bland / sour / dry / mushy / too long? A base passes on "yes" or "with changes", with the changes folded in and cooked once more | Real taste, texture, timing and clarity problems | Speak for other palates (one household); cover thousands of recipes |
| 6. In-app feedback | After a planned meal, the same "make again?" question, stored **on the device only**. A "no" demotes the recipe for that person; repeated complaints send the **base dish** back through Stages 1-5, because variants inherit its faults | Problems that slipped through | Act fast: one household gives ~350-700 ratings a year |

**Visible quality level on every recipe:** *cook-tested*, *variant of a tested dish*, or *checked, not yet cooked*. The planner prefers higher levels. "Checked, not yet cooked" recipes are not mass-produced. [q2 §4]

**Why "would you make it again" and not stars:** online star ratings pile up at 4-5 and barely separate good from great (Hu, Pavlou, Zhang, CACM 2009; B); America's Test Kitchen approves a recipe only when ≥80% of home testers say they would make it again (ATK pages, excerpt; C). [q2 §2-3]

**What to expect without any cooking** (our estimate, grade C, no study measures this): Stages 0-4 alone probably leave **~1-5% outright failures and ~10-25% "edible but meh"** recipes. The "meh" share is what no automatic stage removes; cooking the base dishes is what moves it. "Healthier" versions (less salt or fat, more beans) are the riskiest for taste: cut salt by at most ~20% per step and always compensate with umami, acid or herbs, because people notice cuts under 20% (Drake et al. 2011, [doi:10.3168/jds.2010-3509](https://doi.org/10.3168/jds.2010-3509); A), and cook-test these first. [q2 §3.1, §4]

**How much sampling proves:** if *n* randomly chosen recipes are cooked and none fails, the failure rate is at most about 3/*n* with 95% confidence (rule of three, Hanley & Lippman-Hand, JAMA 1983, [doi:10.1001/jama.1983.03330370053031](https://doi.org/10.1001/jama.1983.03330370053031); A). 30 clean tests → ≤ ~10%; 100 → ≤ ~3%. [q2 Stage 5]

### 4. Realistic numbers and ramp

**Target per person-type, not total.** A build-time **coverage check** counts recipes that pass every filter per cell (meal type × diet/fast type × each EU-14 allergen × pregnancy × low potassium × tyramine × time band × budget band) and prints the thinnest cells for ten test personas. Thresholds: **≥30 liked mains = usable, ≥60 = good, ≥150 = generous**, plus ≥15 breakfasts and ≥15 snacks. A release fails if a supported persona drops below 30 mains. Basis: households cook only ~14-46 main meals over six months (Meat & Livestock Australia survey, n = 928; B, excerpt); the same dish daily wears out fast, and even weekly repeats bore people over 10 weeks unless they can choose among a few options (Epstein 2011, PMID 21593492; Zandstra 2000, PMID 10986104; A). No study links recipe-library size to diet adherence (none found). [q3 §1-4]

| Stage | Size | Content | Gate to move on |
|---|---|---|---|
| 0. Private launch | **150-300** base dishes | Romanian staples and *de post*, all meal types | All pass Stages 0-4; Daniel's "make again" ≥ ~80% on what he cooked (threshold grade C) |
| 1. First real target | **~1,000** (300-400 base dishes + variants) | Every persona "usable" (30 mains); quick and budget mains; thin cells first (*de post* oil and no-oil, quick weekday, milk-/gluten-free staples, low-potassium) | Coverage green at 30; pass rate stable; near-copy check clean |
| 2. | **~3,000** | Thin cells to "good" (60); everyday European dishes with Romanian ingredients | Data on where people run out |
| 3. Ceiling | **10,000-15,000** | Only cells where real use shows exhaustion; seasonal breadth | Only with evidence of need and a taste gate that holds |

**Arithmetic check on the ceiling** (grade C): 300-500 bases × ≤10 variants = **3,000-5,000**. Reaching 10,000-15,000 needs ~20-50 variants per base or many more base dishes; either way it is mostly variants. That is acceptable **only** because a filtered person sees one version of a dish: the planner must show **at most one version of a dish per 4-week window** to a given person. [q2 §4, q3 §5.4]

**Cook-testing capacity is the real limit** (our arithmetic, grade C): one household eats ~7-14 planned main meals a week. If about half are new base dishes, that is ~3-7 new dishes a week, **~150-350 cook-tested bases a year**. So Stage 0 takes most of a year of Daniel's cooking, and Stage 1 (300-400 tested bases) one to two years, unless more cooks help (decision D3 below). Report the collection honestly as "**N dishes, M variants**" and how many are cook-tested.

### 5. Costs

| Item | Cost | Paid? | Grade / source |
|---|---|---|---|
| Wikidata dish list, FoodOn, public-domain books, our own writing | Free | No | earlier summary §2 |
| Claude writing the recipes in coding sessions | Within Daniel's existing Claude plan **[unverified for volume]**. If done through the API instead (our arithmetic: 15,000 recipes × ~5k input + ~3k output tokens at Opus 5.5 list prices $4/$20 per million) about **$1,200**, half with batch | **Flag for Daniel** if API | C; prices from the bundled claude-api price table cached 2026-11-03, not the live page |
| AI defect jury (3 judges) | All 15,000 recipes: ~$1,440 on Opus 5.5, ~$720 on Sonnet 5.5 ($2/$10), half with batch; Haiku 5.5 ~$36 but same family as the writer. **~500 base dishes: tens of dollars** | **Yes, needs approval** (API account) | q2 Stage 4; same price table. **Other vendors' prices not checked** |
| A non-Claude judge (e.g. another model vendor) | Not priced | **Yes, needs approval + sign-up** | q2 §3.4 (unpriced) |
| Paid Romanian cook or culinary student to cook-test | Not priced (Romanian rates not searched) | **Yes, needs approval** | q2 Stage 5 |
| Licensed test-kitchen recipes (Edamam publisher licensing incl. an America's Test Kitchen subset; People Inc/Allrecipes; Good Food; Baldwin Health eCooks) | **No published prices**; English, mostly US units | **Yes, contract** | q1 §3 P3-P8 (B) |
| Per-recipe licence from a recipe developer (incl. Romanian bloggers) | Benchmark **$35-250 per recipe per year** (one blogger's own rates); 10,000 recipes ≈ $0.35M-2.5M/yr; 30 signature dishes ≈ $1,050-7,500/yr | **Yes, contract** | q1 P14 (C) |
| Live APIs (Spoonacular $0/$29/$79/$149 a month; Edamam Recipe Search $9/$99/$399; Cookbutler €799/month) | As listed | Yes | q1 §3 (B/C). **Not recommended**: their terms forbid storing recipes |

### 6. What is lost or risked

- **"Tasty" is certified only for Daniel's household palate.** One household is a defect check, not a liking measurement; consumer taste tests normally use ~40-100 people per product (q2 §3.3; B/C).
- **Variants are not separately cooked** (except the random sample). A bad swap rule fails many recipes at once; that is why the sample and the in-app loop send faults back to the base.
- **Untested recipes stay in the "meh" range** at ~10-25% (estimate, C) until cooked. Healthier versions carry the highest taste risk.
- **The total grows slowly** (a few hundred tested dishes a year), so 10,000+ is years away and mostly variants. Promising 10-15k *distinct tested* recipes would bring back v1's near-copies.
- **We give up** English test-kitchen and rated collections (paid or not licensed), and the "taste signal" in US rating data (a modest one: ingredient combinations predicted the better-rated of two recipes ~79% of the time, Teng et al. WebSci 2012, [doi:10.1145/2380718.2380757](https://doi.org/10.1145/2380718.2380757); B; and biased towards fat, sugar and salt).
- **AI judges are biased towards passing** fluent and same-family text; the seeded broken-recipe audit limits but does not remove this.
- **Public repo:** every recipe file is published from its first commit; anything licence-restricted must never be committed (0002 open question on keeping the repo public).
- **Assumptions to replace with real counts:** all filter pass rates in q3 (±50%), the 40%/5% fasting quota, the 45/35/20 mix, the 29% "hard to find" share, and how many Romanians keep the fasts (no poll found).

### 7. Decisions for Daniel (options and recommendation)

*History (2026-12-16): these are no longer open. Daniel answered the sources (0008 "Daniel's choices on sources": open collections first, Food.com privately, no paid sources) and then directed "established recipes, not our own" (0008 "Daniel's direction"), which replaces D2's household cook-testing; the rest is decided from the evidence. Nothing here waits on Daniel: see docs/directions.md.*

**D1. What does "10,000-15,000" mean?**
- (a) Build 10-15k recipes as the target now. (b) **Target coverage per person-type** (every supported persona has ≥60 liked mains, ≥15 breakfasts, ≥15 snacks), report "N dishes, M variants", with 10-15k as a ceiling reached only if real use shows the need. (c) Stay at ~150.
- **Recommendation: (b).** Launch with 150-300 base dishes, first real target ~1,000, then ~3,000. Reason: hard-case people are served by a designed pool at a few thousand; 10-15k distinct good dishes does not exist to be written.

**D2. Who decides that a recipe tastes good?**
- (a) AI review only (as 0008 says now). (b) AI defect checks + **Daniel's household cooks every base dish** before it is marked "cook-tested", plus a random sample of the rest. (c) As (b) plus paid cooks.
- **Recommendation: (b).** AI cannot taste (Torrico 2025). This needs Daniel's time: roughly 3-7 new dishes a week.

**D3. Paid help for cook-testing?**
- (a) No. (b) A paid Romanian cook or culinary student later, to speed up Stage 1 (price unknown; we would research rates first, with your approval).
- **Recommendation: (a) for now**; reconsider at Stage 1 if the pace is too slow.

**D4. Should untested recipes appear at all?**
- (a) Only cook-tested and variants of tested dishes. (b) Also "checked, not yet cooked" recipes, labelled, used by the planner only when nothing better fits. (c) No labels.
- **Recommendation: (b)**, labelled, and kept small. It keeps hard-case people from running out while tested coverage grows.

**D5. A non-Claude AI judge (paid API)?**
- (a) Claude-only jury (different Claude models) + seeded audit + cook-tests. (b) Add one judge from another vendor for base dishes only (tens of dollars; needs an account; vendor prices not checked). (c) Another vendor for every recipe.
- **Recommendation: (a) now, (b) later if you approve.** Cook-testing is the real check; a second vendor reduces self-preference bias but costs money and a sign-up.

**D6. Use statistics from scraped rating data (Food.com) for a "taste warning"?**
- (a) No. (b) Yes: analyse offline, outside the repo, keep only aggregate statistics. This is a **legal grey area**: the EU data-mining exception (Directive 2019/790 Art. 4) needs "lawfully accessible" data and can be overridden by licence terms; the Kaggle copy grants no licence ("Data files © Original Authors", excerpt). [q1 §4.2]
- **Recommendation: (a).** The gain is modest and US-biased; ratio checks from many sources give most of it cleanly.

**D7. Pay for tested recipes?**
- (a) No. (b) Ask Edamam for a quote on a small English test-kitchen set as a reference (asking needs your approval; no price published). (c) License 20-50 signature Romanian dishes from one or two Romanian recipe developers (benchmark $35-250 per recipe per year; contract and conversation needed).
- **Recommendation: (a).** English US-unit recipes do not fit Romania; (c) is the only route to professionally tested Romanian recipes if you ever want it.

**D8. Cuisine mix and fasting quota.**
- Proposed: 45% Romanian and regional / 35% mainstream international / 20% wider world; ≥40% fast-compatible, ≥5% strict (no oil), a fish-day subset; ingredients "sold everywhere in Romania" by default (a setting can allow big-city or specialty items).
- **Recommendation: accept as starting values**, revisit when real counts and the RO-DIET 2019 survey tables are available.

**D9. The share-alike lane (still open from the earlier summary, §5).**
- **Recommendation: unchanged, optional and not part of the plan.** Note that with a public repo, any CC BY-SA recipe is published from its first commit.

**Follow-ups (no approval needed):** add the network hosts listed in q1 §5.6 and earlier summary §5.6 so excerpt-only items can be checked; open the EFSA consumption database for the RO-DIET 2019 tables; check the 2027 fast calendar against the Patriarchate's printed calendar.

---

## Open recipe sources (earlier summary: licences)

Date: 2026-12-16. This summarises two research notes and an independent check of both:
- [a-datasets-apis.md](a-datasets-apis.md): datasets, APIs, Hugging Face/GitHub, EU database law.
- [b-public-domain-romanian.md](b-public-domain-romanian.md): public-domain and Romanian sources, Romanian and EU copyright.

Each file ends with a "Check log" saying what was re-opened and confirmed. **Caveat:** many official pages (Wikibooks, Wikidata, TheMealDB, Spoonacular, Edamam, EUR-Lex, Gutenberg, Commons) were blocked in this session. Where a quote comes only from a search-engine excerpt, the files say so. This is research, not legal advice.

## 1. The short answer

Decision 0008 said "no licensed recipe dataset exists". **That is wrong, but only barely.** Openly licensed recipe data does exist. None of it is large, Romanian, in grams *and* free of strings:

- The **big datasets** (RecipeNLG 2.2M, Recipe1M, Food.com, Cookpad) are **research-only** or scraped from websites. Nouri cannot ship them, and Hugging Face copies with "MIT"/"Apache" labels do not change that.
- The **commercial APIs** (Spoonacular, Edamam, TheMealDB) let you *display* their recipes live under a paid plan. They do not let you build your own recipe files from them.
- The **genuinely open sources** are small and mostly **share-alike** (CC BY-SA 4.0).
- **No open Romanian recipe collection** with a clear licence was found. The one Romanian dataset (`BlackKakapo/recipes-ro`, 818 recipes in grams) is almost certainly scraped from a single food blog: nearly every recipe ends with "Pofta Buna!". It is not usable.

## 2. What is usable

| Source | What you get | Licence | Private build now | Published / commercial app | What you must do |
|---|---|---|---|---|---|
| **UniTools World Recipes** (github.com/farcrak/unitools-recipes) | 501 world recipes in EN+RU, grams, steps with minutes, nutrition. **8 RO/MD dishes**: sarmale, mămăligă, plăcintă, zeamă, ciorbă de burtă, papanași, Moldovan sarmale, mucenici | CC BY-SA 4.0 ("free to use, commercially included") | Yes | Yes, with duties | Credit "UniTools — theunitools.com", link the licence, say you changed it. Share your adapted versions under CC BY-SA 4.0. Check each photo's licence; ~97 photos have none, so do not use those. |
| **English Wikibooks Cookbook** | ~3,800-3,900 community recipe pages (3,836 in Category:Recipes), mostly US cups/spoons; exactly 6 Romanian | CC BY-SA 4.0 + GFDL (live footer and Wikibooks:COPY confirmed 2026-12-16) | Yes | Yes, with duties | Credit the Wikibooks contributors (link to the page), link the licence, mark changes, share-alike on adapted text. Check images separately. |
| **Romanian Wikibooks "Carte de bucate"** | **Exists.** About 115 recipe pages (153 pages in the book; the index's "58 de rețete" dates from 2015); 49 flagged as needing clean-up; some pages "gathered from forums" (confirmed) | CC BY-SA 4.0 (footer confirmed 2026-12-16) | Yes | Only page by page, after checking each one is genuinely original | As above. |
| **Wikidata** | Dish names in RO/EN and ingredient links (P186 "made from material"). No quantities, no steps. Thin Romanian tagging: only 29 items link to "Romanian cuisine" (Q265309); a SPARQL count was not possible (query.wikidata.org blocked) | CC0 (confirmed 2026-12-16) | Yes | Yes | Nothing required. Credit is courteous. Good as a checklist of real Romanian dishes. |
| **FoodOn** | Food-name ontology (not recipes) | CC BY 4.0 | Yes | Yes | Attribution. |
| **Public-domain old cookbooks** (1841 *200 rețete cercate*; Victorian/US Gutenberg books) | Historic recipes, old units (oca, dram, lbs), rich food | Public domain (authors dead >70 years) | Yes | Yes, for the original text only | Nothing legally. Don't copy modern editions or translations. Remove all "Project Gutenberg" branding, otherwise the PG trademark licence (20% royalty for commercial use) applies. Useful for heritage notes, not data. |
| **EU Commission cookbooks** (*Zero waste, more taste*, 27 recipes; JRC *Lunch at school*) | Modern, healthy-leaning | EU default reuse is CC BY 4.0 / Decision 2011/833/EU, **but chefs' recipes and photos may not be EU-owned** | Yes | Only after checking each book's notice | "© European Union, [year]" + source. |
| **USDA MyPlate Kitchen** (USDA-authored recipes only) | US healthy budget recipes | US federal works (no US copyright); partner recipes excluded | Yes | Probably, recipe by recipe | The site asks for attribution; no endorsement implied. |

**Not usable for a published app:** RecipeNLG ("only for non-commercial research and educational purposes"), Recipe1M ("granted only for research purposes to universities and research institutions"), Food.com and Kaggle mirrors, Cookpad (approved researchers only), Web Data Commons, `recipes-ro`, `datahiveai/recipes-with-nutrition` and `llmmm` (CC BY-NC), NHS Healthier Families (no commercial use without a licence), Sanda Marin's *Carte de bucate* (in copyright until 2032 if she died in 1961), Pro Patrimonio's Cantili booklet (© 2022). The AI-generated "open" sets (FitFuel, Fancy Fox) are legally fine but are exactly the near-copies 0008 rejected.

**Private build now.** Almost anything carries little practical risk while the app is not distributed. Even so, the research-only datasets do not technically permit app use. The EU's private-use exception for databases covers only **paper** databases (Directive 96/9/EC Art. 9(a)). And whatever enters the repo now must be cleanable later. **Rule: nothing from the "not usable" list goes into the repo**, even privately.

## 3. What share-alike actually costs (CC BY-SA 4.0)

- **Your adapted recipe stays open.** If Nouri translates a UniTools sarmale recipe, converts it and rewrites the steps, that version must be published under CC BY-SA 4.0. Anyone (including a competitor) may copy that recipe. In-house recipes and the app code are **not** affected.
- **The database trap.** Licence Section 4(b): if you include "all or a substantial portion" of a BY-SA database in your own database, then your database "(but not its individual contents) is Adapted Material". Take a **small named selection** (for example, the 8 RO/MD dishes), never the whole set.
- **App stores.** BY-SA forbids adding restrictions or DRM that limit others' rights in the BY-SA material. The usual way to handle this is to publish the BY-SA recipe files openly as well (for example, a public repo or a credits page with download). Do that if you use any BY-SA recipe. (This is common practice; I found no official CC statement on app stores.)
- **Attribution in practice:** for each recipe, store `source`, `licence`, `author/credit`, `url`, `modified: yes`, and show it on the recipe screen or a credits screen.

## 4. What EU law says about recipes

- **The dish, ingredient list and method: very likely free.** Copyright needs the author's "own intellectual creation" (CJEU *Infopaq*, C-5/08). Romanian Law 8/1996 Art. 9(a) excludes "procedeele, metodele de funcţionare" (procedures, methods of operation). French courts have long held recipes unprotectable "know-how" (TGI Paris 1974, 1997, via CMS and Dreyfus commentary). The US Copyright Office says "mere listings of ingredients" are not protected. **But no CJEU or Romanian court has ruled on recipes**, so "very likely" is the honest wording. *Levola* (C-310/17, 2018) says the **taste** of food is not a work. It says nothing about recipe text.
- **The wording, headnotes, photos and an original selection: protected.** Prose method text can be original. A cookbook's selection or arrangement can be a protected database "by reason of the selection or arrangement of their contents" (Directive 96/9/EC Art. 3(1)), but that protection "shall not extend to their contents" (Art. 3(2)).
- **Database right (sui generis), Directive 96/9/EC Art. 7** (checked against the Directive's text): the maker of a database with "a substantial investment in either the obtaining, verification or presentation of the contents" can stop "extraction and/or re-utilization of the whole or of a substantial part" of it, and "repeated and systematic" taking of small parts (Art. 7(5)). It lasts 15 years and renews with substantial updates (Art. 10). Anyone may take **insubstantial** parts (Art. 8(1)). It only protects EU makers (Art. 11). Investment in *creating* recipes may not count (*BHB v William Hill*, C-203/02). Even so, **bulk-copying a Romanian recipe portal would very likely infringe, even if each recipe on its own is free.**
- **Practical rule for writers (and for Claude):** write each dish in our own words and our own quantities. Use many sources for the *idea* of a dish, never copy any source's wording or photos, and never import a substantial part of any site or app. Because Claude writes the recipes, the reviewer should also check that no recipe reproduces recognisable text from a known site or book.

## 5. Recommendation on decision 0008

**Keep in-house curated recipes as the core. Correct the stated basis, and add a narrow, optional open-source lane.**

1. **Correct the wording** in 0008 to: *"Openly licensed recipe data exists but is small, mostly English and share-alike (CC BY-SA); none is a Romanian, gram-based, commercially clean set. Large datasets are research-only or scraped."*
2. **Core stays in-house** (about 150 recipes). This is still the only route that gives Romanian staples, *de post* versions, grams, RO+EN and clean ownership. The law supports writing our own versions of traditional dishes.
3. **Use open facts freely:** Wikidata (CC0) as the coverage checklist of real Romanian dishes and RO/EN names; FoodOn (CC BY 4.0) for ingredient naming if useful.
4. **Optional, only if Daniel accepts share-alike for those recipes:** adapt a few UniTools RO/MD dishes and selected Wikibooks recipes as *starting drafts*. Keep them in a separate folder with licence and credit fields, run the same 0008 checks and review on them, and publish that folder openly under CC BY-SA 4.0. Gain: modest (8 RO/MD dishes, which we would write anyway). Cost: a public licence on those recipes plus attribution plumbing. **My view: worth it only if the credit/licence fields are cheap to add to the recipe file format anyway. Do not plan the launch set around it.**
5. **Do not use** scraped or research-only corpora, NC datasets or API content, either for the private build or later.
6. **Small follow-ups:** (a) ~~allow Wikibooks and Wikidata hosts~~ done 2026-12-16 (see Primary check below); still allow `query.wikidata.org` to count Romanian dishes by SPARQL (P31 dish + P2012 Romanian cuisine or P495 Romania); (b) if the UniTools lane is taken, ask its maintainer how the recipes were written (own work or adapted), because the dataset does not say; (c) a library look at Bacalbașa's 1935 *1501 feluri de mâncări* (possibly public domain) is optional, for heritage notes only.

## Sources (main, verified directly unless marked)
- UniTools README, LICENSE (CC BY-SA 4.0 legal code) and data: https://github.com/farcrak/unitools-recipes
- Wikibooks dump card and pages: https://huggingface.co/datasets/gossminn/wikibooks-cookbook
- RecipeNLG terms: https://huggingface.co/datasets/mbien/recipe_nlg
- Recipe1M access terms: https://github.com/torralba-lab/im2recipe-Pytorch
- `recipes-ro`: https://huggingface.co/datasets/BlackKakapo/recipes-ro
- FoodOn licence: https://raw.githubusercontent.com/FoodOntology/foodon/master/foodon.owl
- Project Gutenberg licence text (in ebook #10136): https://raw.githubusercontent.com/GITenberg/The-Book-of-Household-Management_10136/master/10136.txt
- Directive 96/9/EC, consolidated EUR-Lex text via mirror: https://raw.githubusercontent.com/legalize-dev/legalize-eu/main/eu/7c/31996L0009.md (official: https://eur-lex.europa.eu/eli/dir/1996/9/2019-06-06, blocked here)
- Fetched 2026-12-16: Wikidata licensing (https://www.wikidata.org/wiki/Wikidata:Licensing); Wikibooks:COPY; ro.wikibooks Carte de bucate pages; en.wikibooks Romanian recipes category. Full list in file A.
- Search excerpts only: TheMealDB/Spoonacular/Edamam terms; NHS terms; MyPlate; Levola press release (https://curia.europa.eu/jcms/jcms/p1_1438780/en); BHB press release (https://curia.europa.eu/en/actu/communiques/cp04/aff/cp040089en.pdf); Romanian Law 8/1996 consolidated text (https://upfr.ro/…); French case law commentary (https://cms.law/en/fra/publication/le-droit-d-auteur-en-cuisine); EU Commission reuse policy (https://digital-strategy.ec.europa.eu/en/news/rules-reuse-commission-information). Full lists are in files A and B.

## Primary check (2026-12-16)
Wikibooks and Wikidata pages opened directly (details and URLs in file A, "Primary check"):
- **Confirmed:** ro.wikibooks "Carte de bucate" exists, footer CC BY-SA 4.0; the "recipes gathered from forums" note is real. en.wikibooks Cookbook footer CC BY-SA 4.0, Wikibooks:COPY dual licence (CC BY-SA 4.0 + GFDL); "Romanian recipes" category has exactly 6 pages. Wikidata structured data is CC0.
- **Corrected:** the ro book has about 115 recipe pages, not 58 (the 58 is a stale 2015 index line); 49 pages are flagged as needing clean-up. File B's "no ro.wikibooks cookbook" was wrong. Wikidata's Romanian dish tagging is thin (29 items link to Romanian cuisine), so the CC0 checklist needs manual additions.
- **Still unopened:** query.wikidata.org (SPARQL count of Romanian dishes) is blocked; units in the ro book were not counted; the Wikimedia Terms of Use page was not read.

## Review (2026-12-16)
Independent re-check of the Primary check above: all cited Wikibooks and Wikidata pages re-opened. Every figure (58 on the 2015 index, 153 non-redirect pages, about 115 recipe pages, 54 in Rețete, 49 to clean up, 6 en Romanian recipes, 3,836 in Category:Recipes, 29 items linking to Q265309) and every quote (ro and en footers, Wikibooks:COPY, Wikidata Licensing, "culeg aici câteva rețete de pe forumuri") matched the live pages. query.wikidata.org is still blocked (proxy 403). **Verdict: confirmed, no corrections.** Details in file A, "Review (2026-12-16)".

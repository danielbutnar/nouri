# Recipes research, Q2: making and checking recipes for taste at scale

Date: 2026-12-16. Question (Daniel, 2026-12-16): Nouri should have **10,000-15,000 recipes**, and **every** recipe must pass a quality check for nutrients, safety tags **and taste**. His worry is that recipes Claude writes and nobody cooks may taste bad, and v1's 5,931 generated recipes felt like near-copies. What does the evidence say about checking taste without cooking, and what pipeline should Nouri use?

Related: [README.md](README.md), [a-datasets-apis.md](a-datasets-apis.md), [b-public-domain-romanian.md](b-public-domain-romanian.md) (licences, not redone here), decision 0008, 0010 (verification).

**Grades.** **A** = peer-reviewed primary paper or official standard, abstract or full text read (PubMed/PMC). **B** = preprint, conference paper, or primary page seen only through a search-engine excerpt. **C** = practitioner convention, company self-report, blog, or my own estimate. **[excerpt]** = wording came from a search excerpt; I did not open the page. **Access limits:** arxiv.org, tandfonline.com, usu.edu, aclanthology.org, semanticscholar.org, openalex.org and pmc.ncbi.nlm.nih.gov (direct) were blocked in this session. PubMed and PMC full text came through the PubMed tool. arXiv items are therefore grade B at best.

---

## Summary

1. **Nobody has shown that LLM-written recipes taste good at scale.** I found no controlled study (2023-2026) where cooks made a large set of LLM-written recipes and tasters scored them blind against human recipes. Published evaluations rate recipes **on paper** (experts or crowd workers read them) or use **LLM judges**. The closest real tasting study (Stanford burgers, *npj Science of Food* 2026, n = 101 blind tasters) used a model trained on **real recipes**. Its human chef had to write the cooking steps, and its "most nutritious" burger was rated clearly worse (3.8 vs 5.3 out of 7: "bland", "dry"). Daniel's worry is reasonable.
2. **An LLM cannot judge taste.** Asked to taste 15 brownie formulas, including ones with mealworm flour and fish oil, ChatGPT scored all of them 8.5-9.5 out of 10 (*Foods* 2025). LLM judges agree with experts only moderately on nutrition (68% agreement with dietitians, against about 75% between dietitians) and favour their own writing. **LLM review is good at finding errors** (missing steps, impossible quantities, wrong times, unsafe temperatures, mismatched tags). **It cannot tell you whether a correct recipe is delicious.**
3. **The best available signal for taste without cooking is how typical a recipe is.** Recipes that sit close to how many people already make a dish tend to be liked (burger study; Allrecipes rating prediction; ATK's "make again" practice). Flavour-pairing science is weak: the food-pairing hypothesis is called "now-discredited" in a 2020 review, and it fails for Indian and East Asian cuisines. Use it only as a weak flag, never as proof of taste.
4. **10,000-15,000 *distinct, good* recipes is not realistic for Romania-first home cooking.** Without cook-testing, what can be built is a few hundred well-anchored **base dishes** plus **controlled variants** (protein/vegetable/fasting/allergen swaps within tested substitution classes) on checked ratios. Count them honestly: "N dishes, M variants". Otherwise the v1 near-copy problem simply returns at a larger size.
5. **Recommended pipeline (section 4):** (0) dish list from real cuisine (Wikidata + Romanian canon). (1) Write each base dish from several independent sources' *ideas* in our own words, with grams. (2) Automated ratio, safety and sanity checks. (3) Near-duplicate filter. (4) A jury of different LLM judges with a rubric that looks for defects, not praise. (5) Human cook-tests: Daniel cooks a stratified sample and every base dish he plans to eat often. (6) In-app "Would you make this again?" feedback, which demotes or retires recipes. **Honest estimate (grade C):** without any human cooking, a strongly anchored and checked set probably has ~1-5% outright failures and ~10-25% "edible but meh" recipes. Cook-testing a few hundred base dishes, and deriving variants only from tested bases, is what moves that.

---

## 1. Findings: LLM-generated recipes evaluated by people (2023-2026)

| # | Study | What was done | Key result | Failure modes seen | Grade |
|---|---|---|---|---|---|
| 1.1 | Tac, Gardner, Kuhl. *Generative AI creates delicious, sustainable, and nutritious burgers.* npj Sci Food 10 (2026). [doi:10.1038/s41538-026-00953-x](https://doi.org/10.1038/s41538-026-00953-x), PMID 42362594 (full text read via PubMed/PMC) | A diffusion model (not an LLM) trained on 2,216 Food.com burger recipes, ingredients + grams only. 1M samples. An executive chef wrote the preparation steps, other chefs cooked them. Blind restaurant tasting, **n = 101**, 7-point scale, vs a Big Mac | "Delicious" burgers (selected as the **most-repeated / most typical** samples) matched or beat the Big Mac (overall 5.7 vs 5.3; flavour 5.8 vs 5.4). The mushroom-only burger scored lower (4.8). The **bean "nutritious" burger was much worse** (overall 3.8 vs 5.3; described as bland 43%, dry 51%, grainy 42%) | (a) Model had no cooking steps: "cannot guarantee reproducibility … without standardized preparation protocols, culinary expertise". (b) Optimising for nutrition cost a lot of liking. (c) Novelty is safe only when anchored to familiar structure. Authors use **popularity as a proxy for palatability**. No multiple-comparison correction; one dish type; US tasters | A |
| 1.2 | Tac, Koosis, Kuhl. *Texture independently drives liking in AI-generated alternative protein burgers.* Foods 15(11):2026 (2026). [doi:10.3390/foods15112026](https://doi.org/10.3390/foods15112026), PMID 42279812 | Same tasting, plus texture analysis | "Increasing texture liking by one point increases overall liking by 0.28". Plant burgers: "dry, brittle, and crumbly" | **Texture** fails (dryness, mushiness) are a separate, large cause of disliking. A text review rarely catches them | A |
| 1.3 | Torrico. *The potential use of ChatGPT as a sensory evaluator of chocolate brownies.* Foods 14(3):464 (2025). [doi:10.3390/foods14030464](https://doi.org/10.3390/foods14030464), PMID 39942062 | ChatGPT-3.5, prompted as "an experienced taster", rated 15 hypothetical brownie formulas | "Overall quality scores … extremely high, in the range of 8.5-9.5 (out of 10)"; "higher positive emotions to formulations (some including worm meals and fish oil) that might have the opposite reactions with real consumers" | **Positivity bias**: an LLM asked "is this tasty?" says yes. No human panel for comparison. Old model | A |
| 1.4 | Mizrahi, Shani, Stanovsky, Jurafsky, Shahaf. *Cooking Up Creativity* (DishCOVER). arXiv 2504.20643 (2025); TACL 2026 ([MIT Press](https://direct.mit.edu/tacl/article/doi/10.1162/TACL.a.638/136339/Cooking-Up-Creativity-Enhancing-LLM-Creativity)) | Domain experts **read** (did not cook) recipes from GPT-4o and a structured-recombination system | GPT-4o: 82% judged "valuable" (mean 4.326); DishCOVER 80% (4.320) [excerpt]. Abstract (HF papers API, read): outputs "mostly coherent and feasible" | GPT-4o "consistently generated recipes that prepared each component separately and combined them at the end … in the same superficial manner" [excerpt]: a **template sameness** that fits v1's near-copy feel | B |
| 1.5 | Jiang et al. *Artificial Hivemind: the open-ended homogeneity of language models.* NeurIPS 2025 D&B oral, arXiv 2510.22954 | 26K open-ended prompts, 31,250 human ratings | "Intra-model repetition" and "inter-model homogeneity": different LLMs give strikingly similar answers. LM judges are "less well calibrated to human ratings" where human tastes differ [excerpt] | Using several LLMs does **not** by itself bring diversity, and LLM judges are weakest exactly on taste-like questions | B |
| 1.6 | Hwang, Li, Hou, Roth. *Large Language Models as Sous Chefs: revising recipes with GPT-3.* arXiv 2306.13986 (2023) | 100 Recipe1M+ recipes revised by LLMs; MTurk annotators compared original vs revision | Annotators preferred the revision 62.5% vs 33.3% [excerpt]. Giving the model the **original recipe** steered it "toward helpful elaborations rather than harmful hallucinations" [excerpt] | Ungrounded generation hallucinates; **grounding in an existing recipe helps** | B |
| 1.7 | Lee et al. *Culinary Class Wars: evaluating LLMs using ASH in cuisine transfer.* arXiv 2411.01996; AACL 2026 | LLMs adapt dishes to other cuisines; LLM judges + 5 non-expert human raters on 200 recipes | Judges and humans only partly aligned. An evaluator LLM "fixated on a cuisine-specific ingredient gave high ratings to recipes just for including it" [excerpt] | **Keyword-ticking judges** (ingredient present means "authentic") | B |
| 1.8 | "Recipes for Creativity: iterative generation and evaluation in LLMs", arXiv 2608.07243 (2026) | FunSearch-style loop vs Pillsbury Bake-Off recipes, LLM-rated | "Only partial agreement with the human competition outcome"; "LLM evaluation is only a proxy for human judgment" [excerpt] | Iterating against an LLM judge improves the **judge's** score, not necessarily people's | B (very recent; not opened) |
| 1.9 | Kraus et al., *Dietetics* (MDPI) 4(4):50, Nov 2025 ([mdpi](https://www.mdpi.com/2674-0311/4/4/50)); USU press release | 948 people **read** a student-written or AI-written recipe blog (not cooked) | AI recipes rated similar on ease, common ingredients and time; lower on budget-friendliness. 42% would use a blog less if they knew it was AI [excerpt]. Author: "using AI-generated recipes for more complicated dishes is a gamble" (press release) | Perception study only | B |
| 1.10 | Califano, Zhang, Spence. *Would you trust an AI chef?* Int J Gastron Food Sci 37:100973 (2024). [doi:10.1016/j.ijgfs.2024.100973](https://doi.org/10.1016/j.ijgfs.2024.100973) | Online trust experiment | Equal trust for AI vs human **standard** dishes; significantly lower for **innovative** AI dishes [excerpt] | People forgive AI for classics, not inventions. This favours "established dishes" | B |
| 1.11 | "Losses that Cook", arXiv 2601.02531 (2026) | Structured recipe generation with error analysis | Baseline generation errors 24.0%, reduced to 7.8%. Authors warn about "implausible times and temperatures [that] could lead to undercooking" [excerpt] | **Time/temperature errors** are a known class; checkable by rule | B |
| 1.12 | Varshney et al. *A big data approach to computational creativity* (IBM Chef Watson), arXiv 1311.1213 (2013) | Flavour-compound + hedonic psychophysics model to rate novelty/quality | Passed a "consensual assessment" creativity test [excerpt]. A widely repeated claim of a salad blind test (computer salads "competitive … but did score lower") comes from a secondary write-up and an AAAI paper I could not open | Pre-LLM; creativity-focused | B/C |
| 1.13 | Anecdotes: American University student blog (AI empanadas "lacked flavor" in a family blind tasting); Tasty AI cake (people preferred the human cake) | Informal | Consistent direction: AI versions edible but **flatter** | Under-seasoning, generic flavour | C |

**What this adds up to.** (a) Published work almost never cooks LLM recipes. Where cooking happened (1.1), it was a model trained on real recipes, with a chef supplying the method. (b) On paper, experts find GPT-4o-class recipes "valuable" about 80% of the time. That is not a taste measure, and the 20% includes real failures. (c) Typical failure modes: template sameness, generic or under-seasoned flavour, wrong times and temperatures, missing or extra steps, texture problems (dry, mushy), and "healthy" versions that drop liking sharply. (d) LLM taste ratings are inflated.

## 2. Findings: predicting recipe quality and taste from text

| # | Source | Finding | What it means for Nouri | Grade |
|---|---|---|---|---|
| 2.1 | Teng, Lin, Adamic. *Recipe recommendation using ingredient networks.* WebSci 2012:298-307; arXiv 1111.3919 | From 1.98M Allrecipes reviews, built a **complement** network (savoury vs sweet communities) and a **substitute** network (functionally equivalent ingredients, from users' "I swapped X for Y"). Ingredient-network + nutrition features predicted ratings with accuracy 0.792, 84% of the power from the networks [excerpt]. **Unverified:** I recall the task was *pairwise* (which of two recipes for the same dish rates higher), not absolute rating | Ingredient combination carries real signal about liking. **Substitution classes** learned from cooks are the right tool for making variants | B |
| 2.2 | Trattner, Moesslang, Elsweiler. *On the predictability of the popularity of online recipes.* EPJ Data Sci 7:20 (2018). [doi:10.1140/epjds/s13688-018-0149-5](https://doi.org/10.1140/epjds/s13688-018-0149-5) | Popularity is "predictable to some degree" from recipe features (Allrecipes, Kochbar.de) [excerpt]; full numbers not read | Moderate signal only | B |
| 2.3 | Student projects on Food.com (e.g. Random Forest R² = -0.04) | Predicting a recipe's average star rating from metadata barely beats the mean [excerpt] | Star averages are J-shaped and compressed (most recipes 4-5 stars), so there is little to predict. **Do not train a "tastiness model" on star ratings** | C |
| 2.4 | Hu, Pavlou, Zhang. *Overcoming the J-shaped distribution of product reviews.* CACM 52(10), 2009; MISQ 41(2), 2017 | Online ratings are J-shaped because of purchase bias and under-reporting bias. Under forced random assignment the distribution was roughly normal [excerpt] | In-app ratings will be biased upward. Ask **everyone who cooked it** one fixed question, not optional stars | B |
| 2.5 | Burger study (1.1), Methods | "We propose to use popularity as a proxy for palatability"; recipes in high-probability regions (typical combinations) were the liked ones; rare combinations sit in low-palatability regions | **Typicality** (how close a recipe is to the consensus of many real versions of the dish) is the best cheap taste proxy available | A (as a reported method; it is a proxy, not proof) |
| 2.6 | Licence note | The datasets these models are trained on (Food.com, RecipeNLG, Recipe1M) are research-only or scraped (see file A). Training or running a rating model on them for Nouri, even privately, is outside their terms | Nouri cannot build its own typicality model from those corpora. Use **LLM knowledge + several named reference recipes read by a person or the writer agent for the *idea* only** (no copying, no bulk extraction) | (licence, from file A) |

## 3. Findings: culinary rules, flavour pairing, test kitchens, LLM judges

### 3.1 Ratio and seasoning rules (checkable by code)

These rules catch **gross** errors (a soup at 3% salt, bread at 40% hydration, a sauce with no acid). They cannot make a dish good. Where a number has no peer-reviewed source it is a **practitioner convention (C)**. Use it as a warning band, not a hard fail, unless the band is safety-related.

| Rule | Band to check | Source | Grade |
|---|---|---|---|
| Salt in soups and broths (total NaCl ÷ total finished weight) | ~0.5-1.0%; warn above 1.2% or below 0.3% (unless the recipe marks salt "to taste" with a stated amount) | Tested range 0.3-0.9% NaCl in a 584-person blinded trial; 0.3% NaCl + 0.3% MSG was liked best: Hayabuchi et al., Hypertens Res 2020 [doi:10.1038/s41440-020-0397-1](https://doi.org/10.1038/s41440-020-0397-1). People notice salt cuts under 20%: Drake et al., J Dairy Sci 2011 [doi:10.3168/jds.2010-3509](https://doi.org/10.3168/jds.2010-3509). Oil raises perceived saltiness in broth (Zhang et al., J Sci Food Agric 2024 [doi:10.1002/jsfa.13438](https://doi.org/10.1002/jsfa.13438)) | A (for the range tested); the exact warn band is C |
| Salt reduction for health tags | Cut ≤ ~20% per step and compensate (umami: tomato, mushrooms, cheese, MSG/yeast; acid; herbs; a little oil) | Walker & Dando, Foods 2023 [doi:10.3390/foods12102063](https://doi.org/10.3390/foods12102063): 18% sodium cut with KCl/MSG scored higher in liking. Lee et al., J Food Sci 2015 [doi:10.1111/1750-3841.13098](https://doi.org/10.1111/1750-3841.13098): below the consumer rejection threshold, substitutes do not recover liking | A |
| Bread (baker's %, flour = 100) | Salt 1.8-2.2%; hydration ~60-75% for ordinary loaves (>80% is "high hydration"); instant yeast ~0.5-1.5% | King Arthur Baking, [Baker's percentage](https://www.kingarthurbaking.com/pro/reference/bakers-percentage) and [hydration](https://www.kingarthurbaking.com/blog/2023/01/11/bread-hydration) [excerpt]; common formula 100/60/1/2 | C (industry reference) |
| Classic ratios (by weight) | Vinaigrette oil:acid ~3:1; pie/short dough flour:fat:water 3:2:1; pound cake 1:1:1:1; custard liquid:egg ~2:1; pasta dough flour:egg ~3:2 | Ruhlman, *Ratio* (Scribner 2009), a book; not opened here | C |
| Starch-to-liquid | Long-grain rice ~1:1.5-2 water (volume); mămăligă cornmeal:water ~1:3.5-4 (volume) for soft, less for firm; risotto ~1:3-4 stock | Culinary convention; Romanian ratio from common practice, **unverified** | C |
| Acid in sour soups (*ciorbă*) | Must contain a souring agent (borș, lemon, vinegar, sauerkraut juice, sour cream) with an amount | Definition of the dish | C |
| Fat floor | Sautéed or roasted vegetable dishes should have fat ≥ ~3-5% of vegetable weight, or texture/flavour complaints (dry, bland) become likely | Burger texture data (1.2) shows "dry" drives dislike; band is my convention | C |
| Food safety (hard fail) | Poultry 74 °C core; minced meat 71 °C; whole cuts of beef/pork/lamb 63 °C + 3 min rest; egg dishes 71 °C; reheat leftovers to 74 °C; no raw egg / unpasteurised soft cheese / raw sprouts for pregnancy tag | USDA FSIS [Safe Minimum Internal Temperature Chart](https://www.fsis.usda.gov/food-safety/safe-food-handling-and-preparation/food-safety-basics/safe-temperature-chart) (not fetched; widely reproduced official values) | A (official) |
| Time/temperature plausibility | Oven 120-260 °C; boil steps ≥ known minimums (dried beans need soaking + ~60-90 min; red kidney beans must boil ≥ 10 min for lectin) | Convention; kidney-bean lectin is a well-known hazard (UK FSA guidance), not re-checked here | C (lectin item B) |

### 3.2 Flavour pairing: evidence and limits

- **Ahn, Ahnert, Bagrow, Barabási.** *Flavor network and the principles of food pairing.* Sci Rep 2011;1:196. [doi:10.1038/srep00196](https://doi.org/10.1038/srep00196). Western cuisines tend to pair ingredients that share flavour compounds; **East Asian cuisines tend to avoid it.** (A)
- **Jain, Rakhi, Bagler.** *Analysis of food pairing in regional cuisines of India.* PLoS One 2015;10:e0139539. [doi:10.1371/journal.pone.0139539](https://doi.org/10.1371/journal.pone.0139539). Every Indian regional cuisine shows **negative** food pairing. (A)
- **Spence.** *Food and beverage flavour pairing: a critical review.* Food Res Int 2020;133:109124. [doi:10.1016/j.foodres.2020.109124](https://doi.org/10.1016/j.foodres.2020.109124). Calls it "the now-discredited food-pairing hypothesis". The shared-molecule approach is "an ultimately unsuccessful attempt to predict matches". Pairings that work are mostly **cultural/conventional** (learned) or **perceptual** (contrast, harmony). (A)
- **Conclusion:** do not score recipes by shared aroma compounds. The usable form of "pairing" is **co-occurrence in a cuisine**: has this combination appeared in many real Romanian/European recipes for this dish type? That is typicality again (2.5). Any unusual pairing gets flagged for a human, not rejected.

### 3.3 How professional test kitchens test

- **America's Test Kitchen.** Recipes are developed in-house and then sent to a large volunteer home-tester panel (it says "tens of thousands"). The survey asks whether instructions were unclear, whether results met expectations, and **whether the tester would make it again**. A recipe is approved only when **≥ 80% say they would make it again**; otherwise it goes back for rework. ATK pages: [join our community of recipe testers](https://www.americastestkitchen.com/articles/5237-join-our-community-of-recipe-testers), [how we make our recipes failproof](https://www.americastestkitchen.com/articles/7088-how-we-make-our-recipes-failproof-every-time) [excerpts]. Self-reported. (C)
- **Cookbook publishing.** There is no industry standard. Common practice: the author tests, then independent testers cook from the written text with a survey. Revisions go back to the same tester, then to a fresh one. Testers who do not follow instructions are dropped. Recipes are anonymised before scoring. Sources: The Cook's Cook ([how do cookbook recipes get tested](https://www.thecookscook.com/guides/how-do-cookbook-recipes-get-tested/)), NPR 2015 ([try, try again](https://www.npr.org/sections/thesalt/2015/05/27/410027149/in-this-test-kitchen-the-secret-to-a-great-cookbook-is-try-try-again)), Leite's Culinaria ([most tested](https://leitesculinaria.com/why-most-tested-trusted-recipes-on-web)) [excerpts]. (C)
- **Lessons for Nouri:** (1) the decision metric is **"would make again"**, not stars; (2) testing checks **the written text** (can someone else follow it?), not only the dish; (3) every failed recipe is fixed and re-tested, not just dropped.
- **Sensory-science sample sizes:** consumer acceptance tests usually use roughly 40-100+ people per product (ASTM E2943-15 names sample size as a core problem; Moskowitz's 40-50 figure rests on two datasets) [excerpts]. Nouri cannot reach this per recipe. **A household cook-test is a defect check, not a liking measurement.** (B/C)

### 3.4 LLM-as-judge reliability

| Source | Finding | Grade |
|---|---|---|
| Zheng et al. *Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena.* NeurIPS 2023; arXiv 2306.05685 | GPT-4 judge > 80% agreement with humans on general chat, "the same level of agreement between humans". Documents **position, verbosity and self-enhancement bias** [excerpt] | B |
| Szymanski et al. *Limitations of the LLM-as-a-Judge approach … in expert knowledge tasks.* ACM IUI 2025; arXiv 2410.20266 | **Dietetics**: registered dietitians agreed with the LLM judge **68%** of the time (mental health 64%); dietitians agreed with each other ~75% (secondary source). Conclusion: keep human experts in the loop [excerpt] | B |
| Panickssery, Bowman, Feng. *LLM evaluators recognize and favor their own generations.* NeurIPS 2024; arXiv 2404.13076 | Self-recognition causes **self-preference** [excerpt]. **A Claude-written recipe reviewed only by Claude is biased toward passing** | B |
| Verga et al. *Replacing judges with juries (PoLL).* arXiv 2404.18796 (2024) | A panel of **different-family** models matched human rankings better than a single large judge and cost ~7× less [excerpt] | B |
| Torrico 2025 (1.3); Culinary Class Wars (1.7); Artificial Hivemind (1.5) | Positivity bias in taste ratings; keyword fixation; poorest calibration exactly where human preferences differ | A/B |

**Practical reading:** LLM judges are useful as **defect detectors** with a specific checklist ("is any step missing an ingredient that is in the list?", "is the salt above 1.2% of weight?", "does any step overcook a green vegetable?"). They are **unreliable as tasters** ("would this be delicious?"). Use several model families, hide which model wrote the recipe, ask for defects rather than scores, and measure each judge's catch rate on a seeded set of known-bad recipes.

---

## 4. Recommendation: a quality pipeline for Nouri

**Principle:** taste comes from **anchoring to dishes people already cook and love, then checking for defects**. It does not come from LLM creativity followed by LLM approval. Every stage below states what it catches and what it cannot.

### Stage 0. Dish list from the real cuisine (not from the model)
- Build the list of **base dishes** from Wikidata (CC0) Romanian/Moldovan/Balkan/European dish items, plus Daniel's own list of what his household eats. Add a small set of everyday European dishes. Target **~300-500 base dishes** for v1 of the collection.
- **Catches:** invented "dishes" nobody eats; the v1 near-copy problem at its source.
- **Cannot:** say anything about a given written version's quality.

### Stage 1. Write each base dish, grounded
- For each dish, the writer agent works from the *idea* of **several independent reputable sources**: what ingredients appear in most versions, typical proportions, the method's key steps. It writes **our own text and quantities in grams** (rules in file B and README §4: no copied wording, no bulk extraction from any site, nothing from the research-only datasets). Record in the file which kinds of source were consulted (e.g. "3 Romanian cookbooks/sites, 1 public-domain 1841 book"). Do not store their text.
- Each recipe states the **"core" ingredients** (what makes it this dish) and the **"seasoning" lines** with amounts, never just "salt to taste".
- **Catches:** most hallucination (grounding effect, 1.6); typicality by construction (2.5).
- **Cannot:** guarantee the merged version works; a mix of three good recipes can be worse than any one of them.

### Stage 2. Automated checks (code, run on every change; extends 0008 #3)
- **Schema and data:** every ingredient in the food data; grams present; servings; steps reference only listed ingredients; every listed ingredient used in a step.
- **Ratios (section 3.1):** salt % of finished weight per dish class; bread and pastry baker's %; starch:liquid; acid present for sour dishes; fat floor; sugar % for desserts. **Warn bands** send a recipe to human review. **Hard fails** only for safety.
- **Safety:** core temperatures and times for meat, poultry, fish, eggs; kidney-bean boil; pregnancy, allergen and fasting tags consistent with ingredients (already in 0008).
- **Plausibility:** total time = sum of steps ± tolerance; oven temperatures in range; yield vs servings vs pan size; cooked-weight factor (raw → cooked) within normal ranges.
- **Catches:** gross seasoning errors, impossible methods, safety errors, tag mismatches: the "objectively broken" class.
- **Cannot:** detect bland, unbalanced or boring food inside the bands; texture failures beyond crude ones.

### Stage 3. Near-duplicate and variety control
- Compute an ingredient-set distance per recipe (like the burger paper's "substantial difference score": count ingredients present/absent or with quantity differing ×2). Recipes within a small distance of another **of the same dish type** count as **variants**, not new dishes.
- Report the collection as "**N base dishes, M variants**". Cap variants per base (e.g. ≤ 10) unless they differ in a user-relevant way (fasting, allergen, budget, equipment).
- **Catches:** v1's problem, measurably.
- **Cannot:** judge whether a genuinely different recipe is good.

### Stage 4. Multi-judge defect review (LLM jury)
- **At least two model families other than the writer** plus Claude. Recipe shown without author info. Fixed **defect checklist** (seasoning, balance (acid/fat/salt/sweet), texture risk, step order, doneness cues, equipment, RO/EN translation, culturally wrong for the named dish). Output = list of defects with severity, **not a tastiness score**.
- **Seeded audit:** keep ~50 deliberately broken recipes (too much salt, missing acid, overcooked fish, wrong steps). Measure each judge's catch rate every time the prompt or model changes. Drop judges that catch less than ~80% of seeded defects (threshold = my proposal, C).
- **Catches:** many writing and logic errors and many "a cook would know this is wrong" issues.
- **Cannot:** taste. It is biased toward passing fluent text and its own family's text (3.4). Agreement with real experts is ~2/3 on nutrition-type tasks.
- **Paid:** API calls to other model families need accounts and money; **Daniel's approval required**. Cost estimate (Anthropic list prices from the claude-api skill, cached 2026-11-03; batch = 50% off): for 15,000 recipes × 3 judges × ~3k input + ~1k output tokens, about **$1,400 with Claude Opus 5.5 ($4/$20 per M tokens), ~$700 with batch**; ~$700 / ~$350 with Sonnet 5.5 ($2/$10). Other vendors' prices: **not checked**. For a ~500 base-dish core this is tens of dollars.

### Stage 5. Human cook-tests (the only stage that measures taste)
- **Who:** Daniel and his household are the realistic panel for a private app. Optionally a paid cook or culinary student later (**price unknown; needs Daniel's approval; I did not search Romanian rates**).
- **What:** (a) **every base dish** Daniel expects to see often, before it enters weekly plans; (b) a **random stratified sample** of the rest (by dish type and by which pipeline route produced it) to *estimate* the failure rate of untested recipes.
- **Form (ATK-style, 1 minute):** "Would you make this again? yes / with changes / no"; "Was anything unclear?"; "Too salty / bland / sour / dry / mushy / too long?"; free text. A base dish passes if it gets **yes or with changes** and its changes are folded back in and re-cooked once.
- **Sample size arithmetic (A, standard statistics):** if 0 failures are seen in *n* random tests, the 95% upper bound on the failure rate is about **3/n** (the "rule of three", Hanley & Lippman-Hand, JAMA 1983, [doi:10.1001/jama.1983.03330370053031](https://doi.org/10.1001/jama.1983.03330370053031); not re-fetched). So 30 clean tests → failure rate ≤ ~10%; 100 → ≤ ~3%. Estimating a ~10% failure rate to ±5% needs ~140 tests.
- **Catches:** real taste, texture, timing and clarity problems.
- **Cannot:** speak for people with other palates (n = one household); cannot cover 10,000+ recipes.

### Stage 6. In-app feedback (after launch, private)
- After a planned meal: the same "Would you make this again?" prompt. Recipes with a **no** are demoted immediately for that user. Two **no**s in the household, or a pattern ("too salty"), send the recipe back to Stage 1-4 with the complaint attached. **Variants inherit a base dish's problems**, so the fix goes to the base dish.
- Expect few data points: one household cooking ~7-14 planned meals a week gives ~350-700 ratings a year. This is a slow correction loop, not a quality gate.
- Store only on device / in Daniel's own storage (0009). **No ratings or personal data go to any outside service.**

### Getting to 10,000-15,000
- **Honest arithmetic:** ~300-500 base dishes × controlled variants (fasting-strict / oil / fish, gluten-free, budget, protein swap within Teng-style substitute classes, side-dish pairing, portion size) gives several thousand recipes **that share a tested core**. Reaching 10-15k therefore means mostly variants. Only show a variant as "tested" if its base was cook-tested **and** the swap is from a tested substitution class (e.g. pork → chicken thigh in a tocăniță, with the cook time adjusted by rule).
- **Recommendation to Daniel:** state the goal as "≥ 300 cook-tested base dishes and up to ~10k checked variants". Each recipe carries a visible **quality level**: *cook-tested*, *variant of a tested dish*, *checked but untested*. The planner prefers higher levels. Do not ship "checked but untested" free-form inventions in bulk.

### Honest estimate of quality without any human cooking (grade C, my judgement)
No study measures this directly; the figures are reasoned from sections 1-3, not measured.
- Free LLM generation + one same-model reviewer (v1-style): expect noticeable sameness. Of recipes, perhaps **5-15% clearly flawed** (wrong salt, wrong times, texture failures) and **a large share "fine but generic"**. Experts on paper call ~80% "valuable" (1.4), and real cooks find more problems than paper readers.
- Stages 0-4 (anchored base dishes, ratio checks, jury with seeded audit): probably **~1-5% outright failures** and **~10-25% "edible but meh"** (under-seasoned, flat, texture off). The meh share is the part no automated stage can remove.
- Adding Stage 5 on all base dishes and deriving variants only from them: failures in base dishes become rare *for Daniel's household's palate*. The variant failure rate depends on the swap rules and is measurable by the Stage 5 random sample.
- "Healthy" adaptations (less salt, less fat, more legumes/wholegrain) are the **highest-risk** category for taste (burger 3.8 vs 5.3; salt-reduction studies). Cap changes per step (≤ ~20% salt cut, compensate with umami/acid/herbs) and cook-test these first.

### Changes this implies for decision 0008
1. Replace "~150 recipes, Claude writes, an agent reviews" with **Stages 0-6**. Writer ≠ sole judge: at least one non-Claude judge, or Daniel's cook-test, before a base dish is marked cook-tested.
2. Add file fields: `base_dish_id`, `variant_of`, `quality_level` (cook-tested / tested-base-variant / checked), `cook_tests[]` (date, verdict, notes; no personal data), `ratio_class`, `sources_consulted` (kinds only).
3. Add the ratio, safety and plausibility checks and the near-duplicate metric to the automated checks (0008 #3, 0010).
4. Note for the licence work: **0010 says the repo is public**. Recipe files in a public repo are effectively *published*, so the 0002 "private first" relief does not apply to anything committed. This strengthens the rule in README §2 that nothing research-only, NC or scraped goes in the repo, and means any CC BY-SA lane is published from the first commit.

---

## Unverified (re-check before relying on it)
- Numbers from arXiv papers (1.4-1.8, 1.11, 1.12, 3.4 rows) come from search excerpts; arxiv.org was blocked. In particular: GPT-4o 82%/4.326 (DishCOVER); the dietitian inter-rater ~75% (secondary review); PoLL "7× cheaper"; Culinary Class Wars agreement details; 2608.07243 (very recent).
- Teng et al.'s 0.792: whether it is pairwise accuracy (my recollection) or another metric.
- The Kraus *Dietetics* 2025 details and the "gamble" quote (press release not opened; usu.edu blocked).
- The claimed IJHCI 2025/2026 AI-recipe blind-taste paper ([doi:10.1080/10447318.2026.2623543](https://doi.org/10.1080/10447318.2026.2623543)) appeared in search results but could not be opened or confirmed; **not used**.
- The Chef Watson / AAAI "computer vs human salad" blind test (Priceonomics write-up: "9 of 62 tasters" told them apart); primary paper not opened.
- ATK's 80% "make again" threshold and panel size: ATK's own pages, via excerpts.
- King Arthur baker's-percentage bands and Ruhlman ratios: excerpts / book not opened. Romanian mămăligă and other starch ratios: convention, no source.
- USDA FSIS temperatures and the Hanley rule-of-three citation: from well-known official/standard sources, not fetched in this session.
- All cost figures: Anthropic prices from the bundled claude-api skill (cached 2026-11-03), not the live pricing page; other vendors' prices and Romanian cook/tester rates were not searched. **Any paid use needs Daniel's approval.**
- The quality estimates in section 4 are my judgement (C), not measurements.

## Sources (main)
- PubMed/PMC, read: Tac 2026 [10.1038/s41538-026-00953-x](https://doi.org/10.1038/s41538-026-00953-x) (full text); Tac 2026 [10.3390/foods15112026](https://doi.org/10.3390/foods15112026); Torrico 2025 [10.3390/foods14030464](https://doi.org/10.3390/foods14030464); Ahn 2011 [10.1038/srep00196](https://doi.org/10.1038/srep00196); Jain 2015 [10.1371/journal.pone.0139539](https://doi.org/10.1371/journal.pone.0139539); Spence 2020 [10.1016/j.foodres.2020.109124](https://doi.org/10.1016/j.foodres.2020.109124); Hayabuchi 2020 [10.1038/s41440-020-0397-1](https://doi.org/10.1038/s41440-020-0397-1); Walker & Dando 2023 [10.3390/foods12102063](https://doi.org/10.3390/foods12102063); Zhang 2024 [10.1002/jsfa.13438](https://doi.org/10.1002/jsfa.13438); Lee 2015 [10.1111/1750-3841.13098](https://doi.org/10.1111/1750-3841.13098); Drake 2011 [10.3168/jds.2010-3509](https://doi.org/10.3168/jds.2010-3509).
- Hugging Face papers API, abstract read: Mizrahi et al. 2025, arXiv 2504.20643.
- Search excerpts only: arXiv 2306.05685, 2404.13076, 2404.18796, 2410.20266, 2411.01996, 2306.13986, 2510.22954, 2601.02531, 2608.07243, 2506.23527, 1111.3919, 1311.1213; EPJ Data Sci 10.1140/epjds/s13688-018-0149-5; IJGFS 10.1016/j.ijgfs.2024.100973; MDPI Dietetics 4(4):50; Hu/Pavlou/Zhang CACM 2009; ATK, King Arthur, Cook's Cook, NPR, Leite's Culinaria pages linked above; ASTM E2943-15 (https://www.astm.org/e2943-15.html).

## Check log
- 2026-12-16: PubMed metadata/abstracts checked for all A-graded papers; burger paper full text read (methods, selection rule, chef-written steps, n = 101, scores). arXiv, T&F, USU, ACL Anthology, Semantic Scholar, OpenAlex blocked (proxy 403/DNS), so the arXiv rows stay B. No personal data was sent in any query.

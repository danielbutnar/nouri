# L2. Mixed dishes and their variants: logging "I ate ciorbă de burtă" without making it a chore

Date: 16 December 2026. Audience: Daniel. Plain English.

**The problem (Daniel, 2026-12-16).** "Am mâncat ciorbă de burtă" hides two unknowns: (1) **how much** (small or big bowl) and (2) **which dish** (several versions; home or restaurant; with or without smântână, bread, ardei iute). Nouri needs one general solution for dishes whose size and recipe are uncertain, without adding logging burden (burden drives drop-out: research/behaviour/02-low-burden-capture.md, P1; simpler capture keeps people logging: S2), with numbers hidden for some users and no guilt (0012, 0003).

**Builds on:** decisions 0005 (LLM parses and talks; the rule engine owns every number), 0006 (CIQUAL 2025 + USDA gaps; Romanian dishes built from ingredients), 0008 (in-house recipes, computed tags), 0012 (capture ladder, "enough not everything"); research/behaviour/02-low-burden-capture.md (cited as **[B02]**, with its own reference numbers, e.g. [B02-54]).

**Grades** (same scheme as research/README.md): **A** = guideline or standard from a recognised body, or meta-analyses of RCTs; **B** = RCTs, validation studies or consistent strong studies; **C** = observational, single small study, expert opinion, industry data, or a Nouri design choice ("app choice").

**How sources were checked.** PubMed records (abstracts, and the full text of [5]) were read in this session. Web hosts other than search (eurofir.org, fao.org, ciqual.anses.fr, zenodo.org, abs.gov.au, arxiv.org, foodstandards.gov.scot) were **blocked in this environment**, so every claim that rests only on a web search snippet is marked **[snippet, not opened]** and is listed under Unverified. No personal data were sent anywhere; searches contained only generic terms.

---

## Summary (the five things that matter most)

1. **The survey and recall systems reviewed here all solve this the same way: a named dish with a default recipe, plus a few modifiers.** National surveys and recall tools do not ask people for recipes. They map a reported dish to a *generic default* code and only probe the details that matter. Foodbook24 collapsed a 2,319-item national food list into **751 generic codes** and nutrient intakes moved by **<6%** (Cohen's d < 0.1) [8]. Intake24 links whole dishes ("pasta dishes, casseroles, curries") to single databank codes [5]. EFSA's FoodEx2 describes any food as a *base term + facets* (ingredient, process, etc.) [10]. Grade **B** (validation studies) that defaults lose little at population level.
2. **The nutrients that swing most are the invisible ones: fat, salt, and the portion itself.** Recipe calculation from food tables gets cooked-dish energy within ~3% and fat within ~3% per food, but vitamins can be 32–46% off [16]. Restaurant meals measured by bomb calorimetry had a within-meal SD of **271 kcal** and held **19% more energy** than the national database values for equivalent items [14]. "Free" side dishes raised energy to **245%** of the stated value of the main dish [15]. AI models **overestimate lipids** in plated meals by more than 20% [20], **underestimate sodium** across all five chatbots tested [21], and **underestimate large portions** [18, 19]. Grade **B/C**.
3. **Only a handful of follow-up questions are worth asking, and tools that ask everything become huge.** ASA24 needs **>1,100 food probes and >2 million "food pathways"** to reach a code and gram weight [6]. Intake24 halved completion time (22 to 13 min) while agreement with an interviewer *improved*, by simplifying the interface and using targeted prompts (associated foods like "butter on bread"; drinks with meals) [5]. The evidence supports *few, targeted* questions on add-ons people forget (bread, spreads, sauces) and portion, not recipe interrogation. Grade **B/C**.
4. **An LLM is good at naming the dish and bad at the numbers, so it should do only the naming.** A multimodal LLM grounded in a food composition database (retrieval) had **63%** lower mean absolute error on real mixed dishes than existing methods (commercial platforms and computer-vision baselines; the study did not compare grounded vs ungrounded versions of the same LLM) [17]. Ungrounded models drift: a persona in the prompt shifted portion estimates in all six models tested [22]; general models missed Peruvian dish nutrients badly [23]; an LLM pipeline failed reproducibility on repeated identical meals [B02-54]. This is exactly decision 0005: the LLM returns *dish + variant hints + portion words*, the engine computes. Grade **B/C**.
5. **Recommended model: dish family → variants (each a computed recipe) → one default → add-ons → portion in household units; ask a question only when the answer is expected to change energy by ≥75 kcal (≥50 kcal for people who chose energy tracking) or would cross one of that person's safety rules; otherwise use the default, show it as editable chips, and keep the uncertainty as a range.** Remember every answer as the person's own default, so each question is asked once, not every time. Grade **C** (app design built from A/B components).

---

## 1. How composition databases and surveys model composite dishes

### F1. Recipe calculation is the standard way to get a dish's nutrients; the EuroFIR "mixed method" is the European default
- **What it says.** EuroFIR (the EU food composition network) reviewed how European national databanks calculate recipes and adopted the most common approach as its recommended procedure: **weight yield factors applied at the recipe level, nutrient retention factors applied at the ingredient level** (Reinivuo and Laitinen 2007; harmonisation paper 2009) [1, 2]. A search summary of the proposal: it "concluded that weight yields apply at recipe level and retention factors at ingredient level", and the FAO teaching material calls this the "mixed method", "the most used and recommended recipe calculation method" [3]. Retention factors are mostly available for heat treatment [1]. **[snippet, not opened]**: the PDFs were blocked here.
- **Why it matters for Nouri.** 0006 already says Romanian dishes are built from ingredients. Each *variant* of a dish should be a recipe (0008 format) computed with this method: raw ingredients → sum → apply recipe yield (water lost in simmering) → apply retention factors per ingredient (vitamins) → nutrients per 100 g cooked dish.
- **Accuracy.** In India, food-table calculation with moisture correction versus chemical analysis of 92 composite meals and 104 cooked foods: mean difference **3.1% for energy, 5.3% protein, 2.6% fat, 5.1% carbohydrate**, but **32% (vitamin C) to 45.5% (beta-carotene)** for vitamins and up to 19.8% (zinc) for minerals; at the level of daily intake the fat error rose to 27% [16]. "Estimates based on food composition table values with moisture correction show macronutrients for cooked foods to be within ±5% whereas at daily intake levels the error increased up to 27%" [16].
- **Grade.** Method: **A** as a recognised-body standard, but **unverified** against the primary text here. Accuracy: **C** (one study, Indian foods and tables).

### F2. CIQUAL handles composite dishes as named foods with a confidence code; it has no Romanian dishes
- **What is known.** CIQUAL (ANSES) lists about 3,000+ foods, each nutrient with a **confidence code A (most reliable) to D (least reliable)** [4] **[snippet, not opened]**. It includes French composite dishes and soups, but no Romanian ones (0006; research/areas/07 [62]). How CIQUAL derives each composite value (analysed vs recipe-calculated) and what confidence code recipe-calculated values receive could not be confirmed (ciqual.anses.fr and zenodo.org blocked).
- **Implication.** Nouri's dish values will be *Nouri-calculated* from CIQUAL ingredients. Label them as such ("calculated from a standard recipe") and give them a confidence level, as CIQUAL does for its own values.
- **Grade.** **C** (unverified documentation).

### F3. FoodEx2 (EFSA): a base term plus "facets" is the EU way to describe a variant
- **What it says.** FoodEx2 is EFSA's "standardised system for classifying and describing food" (revision 2; yearly maintenance documents 2015–2025) [10] (EFSA data-standardisation page, opened by the verifier 2026-12-16; the "April 2015" date is from a snippet only). Facets are "collections of additional terms describing properties and aspects of foods from various perspectives" [10] (same page, confirmed); an EFSA webinar names **F04 = ingredient** and **F28 = process** (e.g. F04.A032J "ingredient = white sugar") [10] **[snippet]**.
- **Evidence it works.** Italy's IV SCAI children's survey was harmonised to FoodEx2: "The large use of FoodEx2 categories at a high level of detail (core and extended terms) combined with the use of descriptors (facets) has minimized information loss and made the reference food categories at country level comparable" [11].
- **Implication.** Nouri's own variant model should look like FoodEx2 (dish family = base term; variant, setting, added ingredients, cooking method = facets), and each dish family should carry an optional FoodEx2 code so Nouri's data stays EU-compatible (0006 says "watch for EFSA's harmonised EU database").
- **Grade.** **A** (EFSA standard) for the structure; **B** for "facets minimise information loss" (one national harmonisation).

### F4. Surveys default to a generic code when the respondent does not know
- **What it says.** USDA's FNDDS (the database behind NHANES, ASA24 and AMPM) carries generic "**NFS** (not further specified)" codes alongside specific ones, e.g. "Almonds, NFS" next to "Almonds, unroasted"; "Potato, scalloped, NFS" [12] **[snippet]**. Food descriptions also encode cooking-fat variants such as "fat added in cooking, with vegetable oil, NFS" [12] **[snippet]**. The exact rule for coding a "don't know" answer was **not found** (AMPM manual not retrieved).
- **Foodbook24 evidence that generic defaults are good enough at population level.** From the Irish NANS list of 2,319 items, "foods similar in nutritional composition were recoded with a generic type food code to produce a concise list of 751 food codes"; nutrient differences were "<6%" with "Cohen's d < 0.1"; 80–97% of people stayed in the same tertile [8].
- **Grade.** **B** for "generic defaults lose little at population level" [8]; individual-level loss is larger and not measured there.

### F5. Restaurant and take-away versions are systematically higher and more variable
- **Measured.** 157 meals from independent and small-chain restaurants (Boston, bomb calorimetry): mean **1,327 kcal**; "Within-meal variability was large (average SD, 271 kcal)"; meals held **19% more energy than national food database information for directly equivalent items** [14]. Reduced-energy restaurant foods held 18% more than stated; "free side dishes increased provided energy to an average of 245% of stated values for the entrees they accompanied" [15].
- **Implication.** "Restaurant" is a facet that should shift the default up and widen the range. Bread and sides served with a dish are a real energy source, not a detail.
- **Grade.** **B** (direct measurement), but US data; transfer to Romanian restaurants is **unverified**.

---

## 2. How 24-hour recall tools choose defaults and follow-up questions

### F6. ASA24: the full-detail approach is enormous
- "The ASA24 interview database ... contains more than **1,100 food probes** and more than **2 million food pathways** and will include about 10,000 pictures of individual foods depicting up to 8 portion sizes per food." A "food pathway" is "the sequence of steps that leads from a respondent's initial food selection, through the AMPM probes and portion pictures, to the point at which a food code and gram weight portion size are assigned" [6].
- **Implication.** Copying the survey approach would be far too heavy for daily logging. Nouri needs the *pathway idea* (dish → a few probes → code + grams), with most probes pre-answered by defaults.
- **Grade.** **B** (primary description of the tool).

### F7. Intake24: targeted prompts and builders beat long question lists
From the full text of the Intake24 development paper [5] (80 users aged 11–24, four rounds):
- **Associated-food prompts**: "associated foods have been linked to foods within the INTAKE24 system. Associated food prompts were initially based on common prompts used in interviewer-led recalls, such as **butter/margarine on bread, ketchup/sauce on chips, sugar in tea/coffee**." If no drink is entered with a meal, the system asks; it also flags long time gaps and a day below 500 kcal.
- **Builders for open-ended dishes**: "if a user input 'tuna sandwich' during the first pass, then the user often selected 'tuna' in the second pass and **failed to realise that bread was missing**." The Sandwich Wizard asks six component questions, each (except bread) with "I didn't have any".
- **Whole dishes as single codes**: "Whole dishes are also included, such as pasta dishes, casseroles, curries, etc."; composite dishes are assigned to multiple food groups.
- **Portion**: four methods (as-served images, guide images, drink sliders, standard portions). As-served images cover "the 5th to 95th centile of the weight of food served"; "Up to seven portion images are depicted."
- **Burden and accuracy together**: the flat single-screen interface cut average completion time "from 22 min to 13 min" while the energy ratio versus an interviewer improved from 0.84 to 0.89 (fat ratio stayed lowest, 0.81).
- A **recipe editor** was added later [5]. An Australian survey page says the default as-served picture is the **median** portion with "I had less / I had more" buttons [13] **[snippet, not opened]**.
- **Grade.** **B/C** (development study, small n; directions consistent with later validations in [B02-8, B02-10]).

### F8. Foodbook24 and myfood24: generic lists plus local adaptation
- Foodbook24 vs interviewer recall: food match 85%, **omissions 11.5%**, intrusions 3.5% [9]. Adding Brazilian and Polish foods (546 new items) covered 86.5% of foods people actually ate; omissions differed by group (24% Brazilian vs 13% Irish) [7]. *Lesson: the dish list must be local; missing dishes become omissions.*
- myfood24-Germany vs weighed records: no significant difference in mean energy and macronutrients, but 15 nutrients underestimated; correlations 0.45–0.87 [24]. myfood24 vs interviewer recall in adolescents: mean energy difference −55 kcal; ICC 0.46 (sodium) to 0.88 (energy) [25]. *Sodium was the weakest-agreeing nutrient in [25]; the [24] abstract does not say which nutrients were underestimated (not checked in full text).*
- **Grade.** **B**.

### F9. Portion size: pictures beat words and utensils
- Systematic review of 334 records / 542 portion-size tools: "food image-based [tools] were more accurate than food models and household utensils" (only a few validation studies were of high quality) [26].
- Intake24 Malaysia is being adapted for "mixed dishes, portion sizes, terminology, and local food composition data", with "4 options for portion-size estimation and a photograph validation study" [27]. *Every country adaptation rebuilds dish lists and portion photos; Romania would too.*
- **Grade.** **B** (systematic review, mostly low-quality primary studies).

---

## 3. Which clarifying questions are worth asking

### F10. What drives the variance in a soup-type dish (worked example, illustrative)
No study measured Romanian ciorbă variants. The table below is a **Nouri back-of-envelope estimate** from typical per-100 g values (white bread ≈ 260 kcal; smântână 20% fat ≈ 200 kcal) and assumed recipes. It is **illustrative only, not data**: the engine must recompute it from CIQUAL once the food file exists (0006).

| Unknown in "ciorbă de burtă" | Plausible answers | Approx. energy swing per serving | Approx. other swing | Worth a question? |
|---|---|---|---|---|
| Portion (bowl) | small ~250 g / medium ~350 g / large ~500 g | ~±100–130 kcal around medium | salt scales with portion | Sometimes (see rule) |
| Recipe variant (liaison of smântână + egg yolk in the pot vs lighter) | rich / lighter | ~100 kcal per bowl | fat, sat. fat; egg = allergen | Rarely; default to the usual rich version |
| Bread | none / 1 slice / 2+ slices (~35 g each) | 0 / ~90 / ~180+ kcal | carbs; salt (bread is salty) | Often (classic forgotten add-on, like "butter on bread" [5]) |
| Extra smântână on top | none / spoon (~30 g) | 0 / ~60 kcal | sat. fat; milk allergen | Rarely |
| Mujdei / garlic sauce (with oil or smântână) | none / 1 tbsp | 0 / ~50–90 kcal | fat | Rarely |
| Ardei iute | yes / no | ~5 kcal | none | **Never** |
| Home vs restaurant | home / restaurant / canteen | restaurant default higher and wider (F5) | sodium likely higher (unverified for RO) | Only if the person has a sodium rule |
| Salt in the pot | unknown | 0 kcal | roughly 0.8–1.2 g salt / 100 g assumed → ~3–4 g salt per medium bowl (**unverified assumption**) | Never asked (people cannot know); carried as a range |

**What this shows.** For energy, portion and bread together matter most; the recipe variant and smântână are second; ardei iute never matters. For safety, the salt in a bowl of ciorbă may be a large share of the WHO 5 g/day (research/README.md lever 2), but people cannot answer "how much salt", so the right response is a range and a pattern-level message, not a question. Grade **C** (illustrative).

### F11. Evidence on which details are worth probing
- **Fat is the hardest nutrient.** In Intake24's development, fat had the lowest agreement with the interviewer at every round (ratio 0.52–0.81) [5]. AI models systematically overestimated lipids (>+20%), called "a critical 'invisible nutrient' bias", and the authors call for "integration of cooking metadata" [20]. Dietitians themselves were least consistent on fat (mean CV 33.3 ± 37.6%) and sodium (mean CV 40.2 ± 30.3%) [21] (only 8 ready-to-eat meals, 4 dietitians). Grade **B/C**.
- **Sodium is hard for everyone.** All five chatbots underestimated sodium versus the meal labels, CVs 20–70% [21] (n = 8 meals); sodium had the lowest agreement in myfood24 (ICC 0.46) [25]. Grade **C**.
- **Portion is the main error in AI estimates and grows with size.** ChatGPT and Claude: energy MAPE ~36%, "systematic underestimation that increased with portion size" [18]; ChatGPT-4: good weights for small meals, "poor agreement for medium (p < 0.001) and large (p < 0.001) meals" [19]. Grade **B** (two validation studies, consistent).
- **Forgotten add-ons**: bread, spreads, sauces, sugar in drinks are the standard associated-food prompts because people omit them [5]. Grade **C** (developer observation, consistent with omission rates of ~11% in [9]).
- **Context adds to the image.** ChatGPT-5 accuracy (195 dishes) improved step by step when given non-visual descriptors and then ingredient lists; removing the image while keeping the ingredients made it worse again [28]. So a well-chosen fact from the person ("restaurant", "with bread") adds real information on top of a photo; the study did not compare it against a better photo. Grade **C**.
- **Not found:** any study that ranks follow-up questions by "value of information" in a consumer logging app, or that measures the drop-out cost of each extra question. The threshold rule below is therefore an app choice (grade C) to be tuned by Nouri's own experiments (0012 #9 allows harmless micro-randomised variations).

---

## 4. Using an LLM to parse free text into dish + variant + portion

### F12. Ground the LLM in a database; never let it produce the numbers
- **DietAI24** combined a multimodal LLM with retrieval over FNDDS "to ground the MLLM's visual recognition in authoritative nutrition databases rather than relying on the model's internal knowledge", giving "a 63% reduction in MAE for food weight estimation and four key nutrients ... on real-world mixed dishes" [17]. Grade **B** (one strong comparative study).
- **A hybrid T1D system** used a classifier for the food, a database for values and an LLM only for portion, and "requires user confirmation or correction of the recognized food category and estimated portion before insulin guidance is displayed" [29]. Same pattern as 0005. Grade **C**.
- **Ungrounded LLM estimates are unstable and biased.** A "Japanese-dietitian" persona lowered predicted energy in all six models (p < 10⁻⁹⁴) [22]; Gemma-3 27B (a small open model, working from meal name + photo) matched Peruvian recipe calories in only 45% of meals, MAE 108 kcal [23]; NutriBench (11,857 meal descriptions, 12 LLMs) found the best model with chain-of-thought gave the most accurate estimates and LLMs were "comparable but significantly faster" than nutritionists [30] **[snippet, not opened; arXiv/ICLR 2025, not peer-reviewed in a journal]**; the WhatsApp audit found energy ICC 0.71 for repeated identical text descriptions, below 0.75 [B02-54]. A scoping review found 40 studies, nearly all in "hypothetical situations" [31]. Grade **B/C**.
- **Implication.** The LLM's job is *classification into Nouri's own dish list*, plus extracting words like "un castron mare", "la restaurant", "cu smântână și ardei", "două felii de pâine". The engine maps words to grams (household-measure table per dish family) and computes nutrients. This also fixes reproducibility: the same parsed fields give the same numbers every time, and the parse of an identical string is cached ([B02] S5).

---

## 5. Recommendations: the Nouri dish model

### R1. Data model (knowledge files, per 0004)
```
DishFamily  ciorba_de_burta
  names:        RO ["ciorbă de burtă", "burtă"], EN ["tripe soup"]
  foodex2:      optional base code (to look up)
  food_groups:  [soup, offal, dairy]               # for numbers-hidden views
  variants:                                        # each = a 0008 recipe, computed (EuroFIR mixed method)
    - id: home_classic       (smântână + yolk liaison)   default: true
    - id: home_light         (less smântână, no yolk)
    - id: restaurant         (energy & salt range wider, default shifted up)
    - id: de_post            only if a real fast-day version exists; else none
  setting_facet: home | restaurant | canteen | bought_ready     default: home
  portion:      household units → grams, by setting
                small bowl 250 g | medium bowl 350 g (default) | large bowl 500 g
  addons:       (each with grams per unit, default, typical probability)
                bread_slice 35 g      default 1      p(any) high  [to estimate]
                smantana_top 30 g     default 0
                mujdei 15 g           default 0
                ardei_iute 15 g       default 0      never asked
  uncertainty:  per variant, P10–P90 energy and sodium, from recipe spread
  safety_tags:  allergens (milk, egg), fast-day type, sodium band, purine flag (offal)
```
- **Dish families, not dish variants, are what the user sees.** Start with the dishes Romanians eat most (ciorbe, sarmale, mămăligă, tocăniță, fasole, zacuscă, mici, salată de boeuf, cozonac, plăcintă...). Foodbook24 covered the whole Irish diet (all foods, not only dishes) with 751 generic codes at <6% nutrient difference [8]; how many Romanian dish families are needed is **unresearched**.
- **One generic fallback per category** ("ciorbă, generic", "tocăniță, generic"): the Nouri equivalent of an NFS code [12], used when the LLM recognises the category but not the dish. Flag these entries so the dish list grows from real use (as Intake24 and Foodbook24 did [5, 7]).
- **Variants are computed recipes**, not hand-typed numbers: same build, same checks and same safety tags as 0008 recipes. A dish family can reuse a 0008 recipe as its default variant. Note: 0008 defines one recipe with per-serving nutrients; several variants per dish, portion tables and add-ons need an **amendment to 0008** before they are built (same point as research/logging/l1-portion-size.md P2).

### R2. Defaults
- **Default variant** = the most common version in Romania (home, classic), chosen by the recipe reviewer and recorded with a reason. **Default portion** = medium household serving (median-like, as in Intake24's as-served pictures [13]). **Default add-ons** = what usually comes with the dish (for ciorbă: one slice of bread). Restaurant setting shifts portion and energy up and widens the range (F5). When the person shares the restaurant's menu line (Romanian menus must show net quantity per dish under ANPC Order 201/2022, per research/logging/l4-restaurant-data.md, itself marked "official text not opened"), the engine scales the default variant to that gramaj instead of the restaurant prior.
- **Personal defaults beat population defaults.** Once a person answers (e.g. "big bowl, two slices, home-made"), store that as *their* default for that dish and setting. Re-confirm every 4th use, as [B02] S2 does for templates.
- Every logged dish stores: family, variant, setting, add-ons, grams, *and which of these were defaults vs answered*, plus a P10–P90 range. Weekly estimates use the ranges ([B02] S6).

### R3. The question rule (when to ask a follow-up)
For each logged dish, the engine (not the LLM) works out, for every still-unknown slot (portion, variant, setting, each add-on):
- **Expected change (EC)** = sum over plausible answers of P(answer) × |nutrient(answer) − nutrient(default)|, using the dish family's stored probabilities (start with reviewer estimates; later learn from answers).

Then:
1. **Safety trigger (always wins).** Ask, or mark "may contain", if an answer could:
   - include a declared **allergen** (e.g. egg yolk liaison, milk in smântână). Never assume "absent". If the person skips, log "may contain" and keep the allergen warning on.
   - cross one of **that person's active rule thresholds** set by the engine (0003/0005): for example sodium for hypertension, CKD, heart failure or lithium; potassium for CKD or potassium-raising drugs; vitamin K band for VKA users; carbohydrate for people who track carbs for diabetes. Proposed starting thresholds (app choice, grade C): sodium EC ≥ 400 mg (1 g salt); potassium EC ≥ 300 mg; carbohydrate EC ≥ 15 g; any change of vitamin K band.
2. **Energy trigger (only for people who chose energy numbers).** Ask if energy **EC ≥ 75 kcal** for the dish, or **≥ 50 kcal** for people in an energy-goal mode with numbers on (weight loss, sport fuelling). 50–75 kcal is about 2.5–4% of a 2,000 kcal day, small next to the ~11% energy under-reporting of interviewer-led AMPM recalls vs doubly labelled water [B02-11], but large enough to add up over a week. App choice, grade C; tune by experiment.
3. **Numbers hidden, or capture rungs 1–3** ([B02] S2): **no energy questions at all**. Log the default with its range; food groups and patterns still work.
4. **Budget.** At most **1** question per meal (aligned with research/logging/l1-portion-size.md P5; the earlier draft allowed 2 per meal, which no evidence supports over 1); safety triggers may instead mark "may contain" without asking; none on a "rough day" ([B02] S10); none in the morning catch-up recall unless a safety trigger fires. Every question has "nu știu / I don't know", which keeps the default and counts as a full log (no guilt, 0012).
5. **Order.** Ask the slot with the largest EC first. Usually that is portion or bread, never ardei iute.
6. **Learn and stop asking.** An answered slot becomes the personal default (R2); the same question is not asked again for that dish and setting until the re-confirm cycle.

### R4. Zero-question path first: the confirm card
The cheapest "question" is not a question. After parsing, show the existing "Here's what I understood" card ([B02] S5) with **pre-selected chips**: `Ciorbă de burtă · casă · castron mediu · 1 felie pâine`. Tapping a chip offers the alternatives (bowl photos small/medium/large, as image-based portion aids are the most accurate [26]). Saving without touching anything is a complete log. An explicit follow-up question (R3) is reserved for the cases where it pays. App choice, grade C; consistent with Intake24's single-screen design that halved time while improving agreement [5].

### R5. LLM ↔ engine contract (extends 0005)
1. **LLM output (schema-validated):** `{dish_family_id | category_fallback | unknown, variant_hints[], setting, addons[{id, count_words}], portion_words, eaten_fraction_words, raw_text_span}`. Only ids from Nouri's dish list are allowed; free nutrient numbers are rejected by the schema.
2. **Engine:** resolves hints to a variant, applies defaults, converts household words to grams from the dish's table, computes nutrients and the range, runs R3, and returns either "save" or "ask slot X".
3. **LLM:** phrases the engine-chosen question in RO or EN from a template, warmly and briefly. It cannot add questions.
4. **Unknown dish:** use the category fallback with a wide range, offer "Spune-mi ce conținea" (a light recipe builder, like Intake24's sandwich wizard [5]), and queue the dish for the reviewer.
5. **Tests (0010):** a Romanian test set of dish descriptions (slang, diacritics, "o ciorbă de burtă mare la Caru' cu bere cu ardei și pâine") with expected parsed fields; parse reproducibility measured as in [B02] S5 (identical strings must give identical fields).

### R6. Honesty and no guilt
- Show ranges, not false precision, for dishes logged with defaults ("about 300–450 kcal" for those who see numbers). Never say "you didn't tell us the size".
- For restaurant dishes, say plainly that restaurant portions and recipes vary a lot (F5); never imply the person under-reported.
- Salt: talk about patterns over a week ("soups and bread are where most of your salt comes from"), not about one bowl.

### R7. What to build first
1. Dish-family file format (R1) and 20 pilot families, each with default variant, portion table, add-ons and ranges, computed from CIQUAL once the food build exists.
2. The R3 rule as a pure engine function with persona tests.
3. The confirm-card chips (R4).
4. An experiment, once live: threshold 50 vs 75 vs 100 kcal on logging days per week and on completion of logs (micro-randomised, consented, 0012 #9).

---

## 6. Unverified and open items

| # | Item | Why unverified | What would verify it |
|---|---|---|---|
| U1 | EuroFIR mixed method wording (yield at recipe level, retention at ingredient level) [1–3] | eurofir.org and fao.org blocked; search snippets only | Open the EuroFIR proposal PDF and the 2009 paper (DOI not confirmed) |
| U2 | CIQUAL: how composite values are derived; confidence codes A–D [4] | ciqual.anses.fr, zenodo.org blocked | CIQUAL 2025 documentation |
| U3 | FoodEx2 facet codes F04 = ingredient, F28 = process [10] (the facet definition itself was confirmed on the EFSA page by the verifier) | EFSA webinar snippet only | FoodEx2 revision 2 technical report / browser |
| U4 | FNDDS NFS codes as the default for "don't know" [12] | Only data-file snippets; AMPM manual not retrieved | FNDDS user guide and AMPM documentation |
| U5 | Intake24 default picture = median portion [13] | ABS page blocked | Intake24 docs or the ABS methods page |
| U6 | NutriBench results [30] | arxiv.org blocked; conference paper | Read the paper |
| U7 | All ciorbă de burtă numbers in F10 (energy per 100 g, bowl sizes, bread slice weight, salt 0.8–1.2 g/100 g) | Nouri estimates, no Romanian composition or survey data | Engine recomputation from CIQUAL; weigh real Romanian bowls and slices; check any Romanian portion data |
| U8 | Restaurant uplift (+19%, SD 271 kcal) applies in Romania [14] | US data | Any Romanian or EU restaurant measurement |
| U9 | Bread is eaten with most ciorbă servings in Romania | Cultural assumption | Ask users once (onboarding), or Romanian survey data |
| U10 | A few hundred dish families cover most Romanian intake | Extrapolated from Ireland [8] | Count from early Nouri logs and the unknown-dish queue |
| U11 | Thresholds 50/75 kcal, 400 mg sodium, 300 mg potassium, 15 g carbohydrate | App choices; no study found ranking follow-up questions by value of information in consumer apps | Nouri experiment (R7.4); clinician review before publication (0002) |

---

## References

PubMed records were retrieved via the PubMed tool on 2026-12-16; DOIs are given as links.

1. Reinivuo H, Laitinen K. Proposal for the harmonisation of recipe calculation procedures. EuroFIR, 2007. https://www.eurofir.org/how-do-recipes-and-composite-foods-come-to-their-nutritional-values/wp-content/uploads/Final_recipe_calc_harmonisation.pdf **[snippet, not opened]**
2. Reinivuo H, et al. Harmonisation of recipe calculation procedures in European food composition databases. 2009 (journal/DOI not confirmed). Record: https://www.research-collection.ethz.ch/handle/20.500.11850/17834 **[snippet, not opened]**
3. FAO/INFOODS. Food composition: recipes and other calculations (presentation). https://www.fao.org/fileadmin/templates/food_composition/documents/Presentations/Food_Composition_-_Recipes_and_other_calculations.pdf; Vásquez-Caicedo AL, et al. EuroFIR recipe rules D2.2.9, 2007. https://fao.org/uploads/media/vasquez-caicedo_et_al__2007_recipe_rulesD2.2.9_02.pdf **[snippets, not opened]**
4. ANSES. Ciqual food composition table. https://www.anses.fr/en/content/anses-ciqual-food-composition-table; documentation 2020: https://doi.org/10.5281/zenodo.4770202 **[snippets, not opened]**
5. Simpson E, et al. Iterative development of an online dietary recall tool: INTAKE24. Nutrients. 2017;9(2):118. PMID 28208763. [DOI 10.3390/nu9020118](https://doi.org/10.3390/nu9020118) (full text read)
6. Zimmerman TP, et al. Challenges in converting an interviewer-administered food probe database to self-administration in the NCI ASA24. J Food Compost Anal. 2009;22(Suppl 1):S48-S51. PMID 20161418. [DOI 10.1016/j.jfca.2009.02.003](https://doi.org/10.1016/j.jfca.2009.02.003)
7. Bennett G, et al. Expansion and assessment of a web-based 24-hour dietary recall tool, Foodbook24, for use among diverse populations living in Ireland. Online J Public Health Inform. 2025;17:e52380. PMID 39919284. [DOI 10.2196/52380](https://doi.org/10.2196/52380)
8. Evans K, et al. Development and evaluation of a concise food list for use in a web-based 24-h dietary recall tool. J Nutr Sci. 2017;6:e46. PMID 29152250. [DOI 10.1017/jns.2017.49](https://doi.org/10.1017/jns.2017.49)
9. Timon CM, et al. Comparison of a web-based 24-h dietary recall tool (Foodbook24) to an interviewer-led 24-h dietary recall. Nutrients. 2017;9(5):425. PMID 28441358. [DOI 10.3390/nu9050425](https://doi.org/10.3390/nu9050425)
10. EFSA. Data standardisation / FoodEx2 (revision 2, April 2015); FoodEx2 maintenance 2016–2018 (https://www.efsa.europa.eu/en/supporting/pub/en-1584); FoodEx2 webinar presentation (https://www.efsa.europa.eu/sites/default/files/FoodEx2-presentation-2-181003.pdf). https://www.efsa.europa.eu/en/data/data-standardisation **[snippets, not opened]**
11. D'Addezio L, et al. FoodEx2 harmonization of the food consumption database from the Italian IV SCAI children's survey. Nutrients. 2024;16(7):1065. PMID 38613101. [DOI 10.3390/nu16071065](https://doi.org/10.3390/nu16071065)
12. USDA ARS. FNDDS 2021–2023 documentation. https://ars.usda.gov/ARSUserFiles/80400530/pdf/fndds/2021_2023_FNDDS_Doc.pdf; NHANES food code description files (e.g. https://wwwn.cdc.gov/NCHS/Data/Nhanes/Public/2011/DataFiles/drxfcd_g.xpt) **[snippets, not opened]**
13. Australian Bureau of Statistics. Intergenerational Health and Mental Health Study 2020–24: food and beverage recall (Intake24 methods). https://www.abs.gov.au/statistics/detailed-methodology-information/concepts-sources-methods/intergenerational-health-and-mental-health-study-concepts-sources-and-methods/2020-24/food-and-nutrient-collections/food-and-beverage-recall **[snippet, not opened]**
14. Urban LE, et al. The energy content of restaurant foods without stated calorie information. JAMA Intern Med. 2013;173(14):1292-9. PMID 23700076. [DOI 10.1001/jamainternmed.2013.6163](https://doi.org/10.1001/jamainternmed.2013.6163)
15. Urban LE, et al. The accuracy of stated energy contents of reduced-energy, commercially prepared foods. J Am Diet Assoc. 2010;110(1):116-23. PMID 20102837. [DOI 10.1016/j.jada.2009.10.003](https://doi.org/10.1016/j.jada.2009.10.003)
16. Chiplonkar SA, Agte VV. Extent of error in estimating nutrient intakes from food tables versus laboratory estimates of cooked foods. Asia Pac J Clin Nutr. 2007;16(2):227-39. PMID 17468077 (no DOI listed).
17. Yan R, et al. DietAI24 as a framework for comprehensive nutrition estimation using multimodal large language models. Commun Med. 2025;5:458. PMID 41193610. [DOI 10.1038/s43856-025-01159-0](https://doi.org/10.1038/s43856-025-01159-0)
18. Fridolfsson J, et al. Performance evaluation of 3 large language models for nutritional content estimation from food images. Curr Dev Nutr. 2025;9(10):107556. PMID 41081011. [DOI 10.1016/j.cdnut.2025.107556](https://doi.org/10.1016/j.cdnut.2025.107556)
19. O'Hara C, et al. An evaluation of ChatGPT for nutrient content estimation from meal photographs. Nutrients. 2025;17(4):607. PMID 40004936. [DOI 10.3390/nu17040607](https://doi.org/10.3390/nu17040607)
20. Isobe T, et al. Accuracy of AI-based nutrient estimation from standardized hospital meal images: a comparison with registered dietitians. Nutrients. 2026;18(6):966. PMID 41901141. [DOI 10.3390/nu18060966](https://doi.org/10.3390/nu18060966)
21. Hsuan CF, et al. Comparison of accuracy in the evaluation of nutritional labels on commercial ready-to-eat meal boxes between professional nutritionists and chatbots. Nutrients. 2025;17(19):3044. PMID 41097121. [DOI 10.3390/nu17193044](https://doi.org/10.3390/nu17193044)
22. Nakagawa S, Yamamoto A. A Japanese-dietitian prompt systematically shifts portion estimates in LLM-based nutrient estimation from food images. Nutrients. 2026;18(17):2892. PMID 42739063. [DOI 10.3390/nu18172892](https://doi.org/10.3390/nu18172892)
23. Carrillo-Larco RM, et al. Evaluating large language model accuracy in predicting Peruvian meal nutrition. J Nutr. 2026;156(10):101786. PMID 42607839. [DOI 10.1016/j.tjnut.2026.101786](https://doi.org/10.1016/j.tjnut.2026.101786)
24. Koch SAJ, et al. Validation of the web-based self-administered 24-h dietary recall myfood24-Germany. Eur J Nutr. 2021;60(7):4069-4082. PMID 33974128. [DOI 10.1007/s00394-021-02547-7](https://doi.org/10.1007/s00394-021-02547-7)
25. Albar SA, et al. Agreement between an online dietary assessment tool (myfood24) and an interviewer-administered 24-h dietary recall in British adolescents aged 11-18 years. Br J Nutr. 2016;115(9):1678-86. PMID 26975650. [DOI 10.1017/S0007114516000593](https://doi.org/10.1017/S0007114516000593)
26. Amoutzopoulos B, et al. Portion size estimation in dietary assessment: a systematic review of existing tools, their strengths and limitations. Nutr Rev. 2020;78(11):885-900. PMID 31999347. [DOI 10.1093/nutrit/nuz107](https://doi.org/10.1093/nutrit/nuz107)
27. Nik Mohd Fakhruddin NNI, et al. A digital dietary assessment tool for a multicultural population (Intake24 Malaysia): protocol. JMIR Res Protoc. 2026;15:e90106. PMID 42550985. [DOI 10.2196/90106](https://doi.org/10.2196/90106)
28. Rodríguez-Jiménez M, et al. Image-based dietary energy and macronutrients estimation with ChatGPT-5: cross-source evaluation across escalating context scenarios. Nutrients. 2025;17(22):3613. PMID 41305663. [DOI 10.3390/nu17223613](https://doi.org/10.3390/nu17223613)
29. Velombe JC, et al. A hybrid CNN-MLLM architecture for image-based nutrition estimation and advisory insulin decision support in type 1 diabetes. Nutrients. 2026;18(13):2205. PMID 42451203. [DOI 10.3390/nu18132205](https://doi.org/10.3390/nu18132205)
30. Hua A, et al. NutriBench: a dataset for evaluating large language models on nutrition estimation from meal descriptions. ICLR 2025; arXiv:2407.12843. https://arxiv.org/abs/2407.12843 **[snippet, not opened]**
31. O'Hara C, et al. Language models in nutrition and dietetics: a scoping review. Am J Clin Nutr. 2026;123(2):101127. PMID 41317995. [DOI 10.1016/j.ajcnut.2025.101127](https://doi.org/10.1016/j.ajcnut.2025.101127)

Also cited: research/behaviour/02-low-burden-capture.md references [B02-8] Foster 2019 (Intake24 DLW), [B02-10] Whitton 2024, [B02-11] Moshfegh 2008 (AMPM −11%), [B02-54] the 2026 WhatsApp LLM pipeline audit (ICC 0.71/0.53).

---

## Verification (adversarial check, 2026-12-16)

**Method.** I re-opened all 23 PubMed-indexed references ([5]–[9], [11], [14]–[29], [31]) via the PubMed tool and checked authors, journal, year, PMID and DOI against this file. I re-read the full text of Intake24 [5] (PMC5331549), including Table 2. I opened the EFSA data-standardisation page [10]. arxiv.org and ciqual.anses.fr do not resolve in this environment, so [30] and [4] are still unverified, and so are the EuroFIR/FAO PDFs [1]–[3] and the FNDDS/ABS pages [12], [13]. I checked every [B02-n] pointer against research/behaviour/02-low-burden-capture.md and the fit with decisions 0002, 0003, 0005, 0006, 0008 and 0012, and with the sibling files l1-portion-size.md and l4-restaurant-data.md. No personal data was sent anywhere.

**Confirmed as written.** All 23 PubMed citations exist, with the right metadata. Their key numbers match the abstracts or full text:
- [6] >1,100 probes and >2 million pathways.
- [8] 2,319 to 751 codes; differences <6%; d < 0.1; 80–97% in the same tertile.
- [9] 85% / 11.5% / 3.5%.
- [7] 546 foods; 86.5%; 24% vs 13% (these come from 6/25 and 5/38 people).
- [14] 1,327 kcal; SD 271; +19%.
- [15] +18%; 245%.
- [16] 3.07 / 5.3 / 2.6 / 5.1%; vitamins 32–45.5%; zinc 19.8%; fat E/M 127% at daily level; the ±5% and 27% quote.
- [17] 63% lower MAE.
- [18] MAPE 35.8% for energy; underestimation grows with portion size.
- [19] poor weight agreement for medium and large meals.
- [20] lipid bias > +20%; quote correct.
- [22] the persona result.
- [23] 45%.
- [25] ICC 0.46–0.88; −55 kcal.
- [26] the 334/542 figures and the quote.
- [27] the quotes.
- [29] the quote.
- [31] 40 studies; "hypothetical".
- Intake24 [5]: associated-food quote; 500 kcal check; sandwich wizard (6 questions, "I didn't have any" for questions 2–6); 22 to 13 min; energy ratio 0.84 to 0.89; fat ratio lowest in every round (0.78, 0.52, 0.81, 0.81); 5th–95th centile; up to 7 images; recipe editor added later.
- B02 pointers: S2 every-4th-use re-confirm; S5 confirm card, cache and ICC 0.71/0.53; S6 ranges; S10 rough day; [B02-11] −11%.
- Fit with the decisions: the LLM only parses and the engine computes (0005); variants are built from CIQUAL ingredients (0006); no energy questions when numbers are hidden, which matches the 0002 #3 onboarding choice and 0003 part 4; micro-randomised threshold test (0012 answer 9); no guilt (0012).

**Fixed in place.**
1. Source for "burden drives drop-out" pointed to S2 and S5. It now points to B02 P1 (with S2).
2. Summary 1: "Every serious system" overgeneralised. It is now limited to the systems reviewed.
3. DietAI24 [17] (Summary 4): the text said grounding *caused* the 63% gain. The comparison was against commercial and computer-vision baselines, not an ungrounded version of the same LLM, so the wording now says that.
4. F8: "sodium weakest in both" was not supported for myfood24-Germany [24], whose abstract does not name the nutrients. Corrected.
5. F11 [21]: dietitian CVs were given as "up to 33%/40%". They are mean CVs (33.3 ± 37.6%; 40.2 ± 30.3%) from only 8 meals. Corrected, with n added.
6. F11 [28]: the heading "Context helps more than the image" was wrong. The same study found that removing the image made results worse. Changed to "Context adds to the image".
7. F12 [23]: added that these were small open models working from name + photo, MAE 108 kcal.
8. R1: Foodbook24's 751 codes covered *all foods*, not "a few hundred dish families". Corrected.
9. R1: added that variants, portion tables and add-ons need an amendment to 0008, as l1 P2 already says.
10. R2: added the menu-gramaj route (ANPC Order 201/2022, from l4, itself marked as an unopened excerpt) for restaurant portions. This ties in Daniel's 0006 follow-up.
11. R3 rule 2: "the best recall method" for AMPM had no support. Now reads "interviewer-led AMPM vs DLW".
12. R3 rule 4: the budget of "1 per dish, 2 per meal" conflicted with l1 P5 ("at most one question per meal") and had no evidence behind it. Aligned to 1 per meal.
13. F3: EFSA facet definition is now confirmed from the primary page, and U3 is updated.

**Still open (correctly flagged by the author).** U1–U11 stand. EuroFIR mixed method, CIQUAL confidence codes, FNDDS NFS rules, the Intake24 median default picture, NutriBench and every F10 ciorbă number are still unverified. All thresholds (50/75 kcal, 400 mg Na, 300 mg K, 15 g carbohydrate) are app choices (grade C) and need the planned experiment and clinician review. The F10 numbers are internally plausible: bread 35 g × ~260 kcal/100 g ≈ 90 kcal; smântână 20% 30 g ≈ 60 kcal; ~3–4 g salt per 350 g bowl at 0.8–1.2 g/100 g. They remain illustrative.

**Verdict: sound-after-fixes.** The core recommendation (dish family → computed variants → default → a few add-ons → household portion, with an engine-owned value-of-information question rule, a zero-question confirm card and ranges) follows from the evidence: generic defaults lose little ([8], B), targeted associated-food prompts and a flat interface reduce burden ([5]), and ungrounded LLM numbers are unreliable ([18]–[23]). It is consistent with 0003, 0005, 0006 and 0012. No citation was fabricated. The errors were overstatements and one internal inconsistency with l1, all now corrected.

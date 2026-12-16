# L1. Portion size: how people estimate "how much", how wrong they are, and how Nouri should handle it

For Daniel. Written 2026-12-16 in answer to the "ciorbă de burtă" problem (portion varies; the dish itself varies).

**Scope.** How accurately people estimate how much they ate with each aid: household measures, photo atlases and photo series (EFSA EU Menu and PILOT-PANEU, national atlases, any Romanian one), small/medium/large choices with pictures, hand-based guides, and image-based AI including general vision LLMs (2022–2026). Error ranges against weighed food. Which aid gives the most accuracy for the least effort. How to store uncertainty (range or point) and how to show it with numbers on and with numbers off.

**Builds on, does not repeat:** `research/behaviour/02-low-burden-capture.md` (cited **B02**): logging decays, coverage beats precision, Intake24/ASA24 recall, photo prompts. `research/design/02-logging-numbers-feedback.md` (cited **D02**): capture ladder L1–L5, ranges rule N2, numbers-off rule Z1. `research/areas/09-behaviour-safety-regulation.md` (cited **[09]**): app under-reporting about −200 kcal/day, AI photo MAPE about 36%, ED gate. Decisions 0005 (engine owns every number), 0006 (CIQUAL + USDA, OFF by barcode), 0008 (recipes built from ingredients), 0012 (no guilt, enough not everything).

**Method.** PubMed (MCP) and web search on 2026-12-16. Numbers are quoted from abstracts unless marked otherwise. Full texts were not read for most papers, so subgroup details are not given. Two hosts (zenodo.org, microdata.fao.org) were blocked in this session; items that depended on them are in the Unverified list.

**Grades** (same scheme as `research/README.md`): **A** = guideline or consistent meta-analyses of RCTs. **B** = RCTs, or several consistent validation studies against weighed food. **C** = a single validation study, lab study, narrative review, preprint, expert opinion, or a Nouri design choice. Most portion-size evidence is validation studies against weighed food (not trials), so B is the ceiling here.

---

## Summary (the seven things that matter)

1. **Nobody, human or AI, estimates portions precisely.** Unaided errors range from a median 24% (weight guesses of real food in a lab, n = 128) [5] to a MAPE of 79% (photographed Central Asian foods, n = 128) [15]. A photo series brings this to roughly 9–45% average error per food [12, 13, 15]. General vision LLMs reached about 36% MAPE for weight and energy on standardised photos [18] and 52–90% on real-world photos (preprint) [21]. Weighing is the only precise method, and it is the most burdensome. **B.**
2. **Pictures of several sizes beat a single "standard" picture, household cups and food models.** A systematic review of 542 aids found image-based aids more accurate than food models and household utensils [1]. Eight-photo series gave mean errors of −4% to +5%, but a single "average portion" photo under-estimated by up to 23%, and large portions by 13–37% [2]. **B.**
3. **With pictures and with AI, errors grow with portion size and run in one direction: big portions are under-estimated.** (Volume aids such as cups and fists mostly *over*-estimate instead [4].) This holds for photo atlases [2, 9, 12] and for every LLM tested (bias slopes −0.23 to −0.50 [18]; poor agreement for medium and large meals [17]; larger portions "increasingly underestimated" [21]). This error does **not** average out over a week. **B.**
4. **Three to eight pictures is the right range; one tap on "small / usual / large" with photos is the best accuracy per unit of effort.** People pick the correct or adjacent picture 90% to over 98% of the time when the food is in front of them [9, 10]. Accuracy drops when they rely on memory (ICC 0.81 vs 0.54) [8] and when the food looks different from the picture [8]. **B** for the accuracy; **C** that it is the best ratio (no trial measured burden and accuracy together).
5. **For a dish like ciorbă de burtă, "which version" is often as big an uncertainty as "how much".** The same menu item from different restaurants varied with an average SD of 271 kcal (portion and recipe combined), and small restaurants' meals held 19% more energy than database values for equivalent items [24]. LLMs get better when given descriptors or the ingredient list, not just a photo [20]; food-name input is recommended [19]. So Nouri should model the **dish variant and add-ons** (smântână, bread, ardei iute, egg-and-cream liaison) separately from the **bowl size**. **B** for the size of the variation (US data); **C** for the design.
6. **Hand guides and household measures are weak for soups and mixed dishes.** A finger-width "ruler" put 80% of geometric foods within ±25%, against 29% for cups and spoons [4]. But it needs measuring and geometry, and it does not suit liquids or amorphous dishes. The "fist" method was tested against weighed food in the same study and failed for amorphous foods: none of 8 items within ±10%, 1 within ±25%, 6 off by more than 50% (all over-estimated) [4]. In that study, plain "small / medium / large" words without pictures were "highly subjective" [4]. A measuring cup was the worst aid tested (median error 88%) [5]. **C.**
7. **Store a range; show a range or no number at all.** Communicating numeric uncertainty caused "only a small decrease in trust", mostly for verbal uncertainty, across 5 experiments (n = 5,780) [27]. With numbers on: rounded ranges, ranges widen with uncertainty. With numbers off: words and pictures ("a usual bowl"), no numbers anywhere, no "accuracy" scolding. **B** for trust effects (not tested in food apps); **C** for the display rules.

**Bottom line for the ciorbă problem.** The engine (0005) holds, per dish, a small set of **variants** (home / restaurant; with or without smântână; with the egg-and-cream liaison) and a **portion distribution** per variant. The language model only maps "am mâncat o ciorbă de burtă" to a dish ID and a variant guess. The user is asked **at most one question**, and only when the answer would move the estimate a lot, as a one-tap photo choice. Everything else uses the user's own "usual" (learned) or the population default, stored as low / likely / high. Details in "Recommendations".

---

## 1. Findings

### 1.1 How big are portion-size errors with each aid?

| Aid | Typical error vs weighed food | Direction | Population, setting | Grade | Ref |
|---|---|---|---|---|---|
| **No aid** (guess grams) | MAPE 79% (MAE 134 g) | Men report larger portions | 128 adults, Kazakhstan, standardised photos of 51 foods + 8 drinks | C | [15] |
| No aid (guess weight) | Median error 23.5% (IQR 80%) | not stated | 128 adults, lab, 17 foods | C | [5] |
| **Household cup / spoons** | 29% of foods within ±25%, 8% within ±10% (median error per food item) | Mostly over-estimated [4, full text] | 67 adults, 42 pre-weighed foods | C | [4] |
| Household measuring cup (volume) | Median error 88% | not stated | 128 adults, randomised between aids | C | [5] |
| Tennis/golf-ball aids (2-D or 3-D) | Accuracy "only about 60%" after use; improvement persisted without the aid | — | 113 young adults, RCT within session | C | [6] |
| **Hand: finger-width "ruler" + geometry** | 80% within ±25%, 13% within ±10% (24 geometric items, after excluding fish, chicken and steak, all of which were >50% off) | Mostly over-estimated | 67 adults | C | [4] |
| Hand: "fist" (amorphous foods) and thumb/finger "tips" (spreads) | Fist: 0 of 8 items within ±10%, 1 within ±25%, 6 off by >50%; tips: all 4 items significantly off | Over-estimated | 67 adults (same study) | C | [4] (full text) |
| Words only: "small / medium / large" | Same portion rated differently by different people; ≥80% agreement for only 8 of 30 geometric items | — | 67 adults | C | [4] (full text) |
| 4 × 4 × 4 cm cube (International Food Unit) | Median error 19% | — | 128 adults, randomised | C | [5] |
| **Photo series, food in front of you (perception)** | 8-photo series: mean −4% to +5%. Single "average" photo: −23% to +9%; large portions −13% to −37% | Large portions under-estimated | 51 adults, 7,284 assessments, UK | B (classic, consistent with later studies) | [2] |
| Photo series (perception) | 90% correct or adjacent picture | Small over-, large under-estimated | 103 people ≥12 y, Greek national atlas | C | [9] |
| Photo series (perception) | 60% correct picture; >98% correct or adjacent | — | 35 lay and professional raters, Balkan atlas | C | [10] |
| Photo series (perception) | ICC 0.81, mean difference very low; 18% (cheese) to 96% (ratatouille) chose the correct picture | — | 345 people in 5 countries, PILOT-PANEU (EFSA EU Menu pilot) | C | [8] |
| **Photo series, from memory** (1 hour later) | ICC 0.54; agreement falls when the plate looks different from the picture | — | same PILOT-PANEU sample | C | [8] |
| Photo series, real-life lunch | 42% correct (range 19–77%); mean difference 17% (range 1–111%); protein in a weekly menu off by 29% | Children over-estimate more | 622 adults and 109 children, Danish canteens and schools, 4–6 photos per series | C | [13] |
| Photo series, next day, web | 10 of 14 foods significantly off, from −30% (curry sauce) to +34% (margarine); average relative difference 8.8%; 52% of estimates within ±25% | Mixed; variance grows with serving size | 54 Japanese adults | C | [12] |
| Photo atlas, Kazakhstan | MAPE 45% (vs 79% unaided) | — | 128 adults, randomised to atlas vs none | C | [15] |
| Photo atlas, Singapore | 97% correct for small portions vs 42% for extra-large | Correct share falls with size; 3 entries under-estimated | 41 adults, 14 entries | C | [14] |
| Age-appropriate photos | Children: −1% with child photos vs +45% with adult photos | — | UK children | C | [11] |
| **Food images (computer), 4 vs 8 pictures** | 8 more accurate than 4; aerial photos supported; for some food forms, images of mounds or measures were as good as food photos | — | US, ASA24 development | C | [3] |
| 3 vs 5 options (Malawi) | Photos with **3** portion sizes gave the most accurate selections; 45° angle beat 90°; showing all options at once beat one-by-one | — | Malawi women, formative study | C | [16] |
| **Systematic review of aids** | Image-based aids "more accurate than food models and household utensils"; only 21 of 334 studies validated an aid against real amounts, few high quality | — | 542 aids | B | [1] |

**Plain-language reading.** Without help, people are often off by a quarter to most of the portion, depending on food and setting [5, 15]. A good set of photos roughly halves the error. Choosing among 3–8 pictures is easy and usually lands on the right picture or the one next to it. The error that is left is mostly in big portions, mostly under-estimation, and bigger from memory than with the plate in front of you.

**Why 3 vs 8 pictures disagree.** Nelson [2] and Subar [3] found more pictures better in UK/US adults. Schnefke [16] found 3 best in Malawi, with participants preferring 3 and 5. A plausible reading (C): more steps help precision when the user looks carefully; fewer steps help when the task must be fast and literacy or attention is limited. For a one-tap phone log, 3 visible choices with a "more / less" nudge to reach 5 steps is a reasonable compromise to test.

### 1.2 Picture books in Europe and in Romania

- **EFSA EU Menu** recommends a picture book for food quantification, together with household measures, standard units or weight (EFSA Guidance on the EU Menu methodology, EFSA Journal 2014;12(12):3944, https://www.efsa.europa.eu/de/efsajournal/pub/3944; wording seen only as a search extract, see Unverified). The country picture books in the PILOT-PANEU pilot were built from the **EPIC-Soft picture book** and validated in Bulgaria, Finland, Germany, Hungary and Portugal [8]. Children: the **PANCAKE** picture book, 38 series of 6 pictures, validated in 3 countries; baby foods, salads and cakes worked only for foods that look like the picture [7]. **B.**
- **Status of EU Menu.** EFSA's food consumption page says (fetched 2026-12-16): "All EU Menu projects were finalised by 2023", "An updated version of the EU Menu guidance is expected to be published at the beginning of 2027", with "the next round of EU Menu surveys planned for launch in 2027" (https://www.efsa.europa.eu/en/data/food-consumption-data). **A** for the fact (official source).
- **Romania.** EFSA news of 22 December 2014 says "Romania and Austria were awarded contracts to collect data on adults" under EU Menu (https://www.efsa.europa.eu/ro/press/news/141222). An earlier children's survey, **DIETA PILOT 2012** (Dunărea de Jos University of Galați), is listed in FAO's microdata catalogue and IHME's GHDx (https://ghdx.healthdata.org/node/457584); catalogue records disagree on whether it used 24-h recall or a 7-day estimated record. **No Romanian food photo atlas or picture book was found** by English or Romanian searches. Whether the Romanian EU Menu adult survey used a Romanian picture book, and whether that book is public, is **unverified**.
- **Closest regional atlas:** the Balkan food atlas (Serbia-based CAPNUTRA, 135 foods, 3–4 sizes each, includes regional recipes) [10]. Some of its dishes overlap Romanian ones (stews, sarmale-type dishes, pies), but its licence and photos were not checked. Greek atlas: traditional pies and meat-pastry dishes were perceived **larger** than they were [9], a warning that layered or filled dishes need their own pictures.

**What this means.** Nouri cannot borrow a validated Romanian photo series. It must make its own small set of pictures for the dishes that carry the most uncertainty (soups in bowls, mămăligă, sarmale, pies, salads with dressing). The PILOT-PANEU / PANCAKE / Balkan method (pre-weighed plates matched to a photo series, three or two test portions per series; "correct or adjacent" share and mean difference in picture steps as the acceptance test) [7, 8, 10] is a ready recipe for checking them.

### 1.3 Image-based AI, including general vision LLMs (2022–2026)

| Study | System | Reference | Main result | Grade | Ref |
|---|---|---|---|---|---|
| Shonkoff 2023, systematic review, 52 studies | Mostly CNNs, fully automated | Mostly nutrient tables (51%), weighed food (27%) | Relative error 0.10–38% for energy and 0.09–33% for volume; lower for single or simple foods; no meta-analysis possible | B (review of heterogeneous lab studies) | [22] |
| O'Hara 2025 | ChatGPT-4, 114 meal photos from survey data | Known recipe values | Foods identified well (93% precision); weight agreed for small meals but **poor for medium and large**; under-estimated 11 of 16 nutrients | C | [17] |
| Fridolfsson 2025 | GPT-4o, Claude 3.5 Sonnet, Gemini 1.5 Pro, 52 photos in 3 sizes | Weighed | Weight MAPE 36–37%, energy 35.8% (GPT-4o, Claude); Gemini 64–110%; **"systematic underestimation that increased with portion size"** | C | [18] |
| Chen 2025 | Customised GPT-4o chatbot, 714 free-living images from 3-day weighed records | Weighed records | With images alone recognised 74% of items; portion, energy, carbohydrate within ±10–20% at group level; **adding the food name improved accuracy**; errors came from portions, hidden food, bad prompts, hallucinated items; the custom bot given the food name (DBFN) beat plain GPT-4o given the food name; authors call food-name input essential (abstract does not isolate the food-name effect on its own) | C (single validation study; good design, group-level equivalence, one population) | [19] |
| Rodríguez-Jiménez 2025 | ChatGPT-5, 195 dishes, 4 context levels | Mixed (recipes, SNAPMe, weighed home meals) | Error fell as context was added (image → + descriptors → + ingredient list); **removing the image made it worse again** | C | [20] |
| Gravellier 2026 (medRxiv preprint, not peer reviewed) | 8 mLLMs on SNAPMe real-world photos | Participant-recorded intake | MAPE 52–90%; drinks 312%; larger portions increasingly under-estimated; **size markers did not help**; newer models and chain-of-thought did not consistently help | C | [21] |
| Nakagawa 2026 | Claude Haiku 4.5, Sonnet 4.6, Opus 4.6 on Japanese meals, SNAPMe, packaged foods | Dietitian-validated / label | Energy R² from 0.23 (Haiku) to 0.60 (Sonnet), on **packaged foods**; meals lower; salt poor (MedAPE 34–64%); a better prompt helped "only when paired with a sufficiently capable model" | C | [23] |
| Isobe 2026 | 10 AI models vs 10 dietitians, 15 standardised hospital meals | Weighed | Energy and carbohydrate often within ±10% (best models and dietitians); **all models over-estimated fat by >20%** ("invisible nutrient") | C | [25] |
| Nurmanova 2026 | Custom multitask AI vs humans, Central Asian foods | Weighed | AI MAPE 68%: better than unaided people (79%) but **worse than people with a photo atlas (45%)**; worst for complex foods and small portions | C | [15] |
| Lawabni 2026 | ChatGPT 5.2, Claude Opus 4.5, Gemini 3 Pro, Llama 4, **text only** | US research food database | High agreement for energy and macronutrients for named foods; micronutrients variable; **condiments and mixed dishes contributed disproportionately to variability** | C | [26] |

**Plain-language reading.**
- General vision LLMs **recognise** foods well but **size** them poorly, and they shrink big portions. For a soup in a bowl, volume is mostly hidden by the bowl's depth; no study tested Romanian soups.
- Telling the model *what* is in the dish (descriptors, ingredient list) reduced error step by step [20]; food-name input is recommended [19]. Removing the photo made it worse again [20], so photo plus name is best. Mixed dishes are where even text-only LLM values vary most [26]. This fits 0005: the model names the dish; the engine supplies the recipe and the numbers.
- A good photo atlas used by a person beat a trained AI in the one head-to-head study [15].
- Fat (oil, smântână, butter) is among the least reliable nutrients from images: least consistent in one study (CV 24%) [19] and over-estimated by more than 20% by all 10 models in another [25]. It is also the main energy swing in ciorbă de burtă and many Romanian dishes.
- LLM output also varies run to run (energy ICC 0.71 text, 0.53 with photos for identical recurring meals) (B02 [54]). A single LLM point number should never be stored as fact.

### 1.4 Composition uncertainty: "which ciorbă de burtă?"

- Measured restaurant meals (bomb calorimetry, 157 meals from independent and small-chain Boston restaurants): 1,327 kcal mean, within-meal SD **271 kcal** (the same menu item across restaurants, so portion and recipe differences combined), and, in a subset, 19% more energy than national database values for equivalent items [24]. A multisite follow-up found 1,205 ± 465 kcal per meal (SD across all meals and cuisines, not one dish) [24b]. US data; no Romanian measurements found. **B** for "restaurant versions vary a lot and run above database values"; transfer to Romania **C**.
- Ethnic and traditional dishes are the weakest point of portion tools: only 17% of aids for UK minority groups had been validated against weighed data; reviewers advise using customary portions, traditional utensils, and combined aids [1b]. **B.**
- Picture series work only for foods that look like the picture [7, 8]. A clear broth and a creamy ciorbă de burtă in the same bowl look different and differ in energy. **B.**
- For ciorbă de burtă specifically, the main swing factors are (design reasoning, **C**, not measured): bowl volume; the egg-yolk and smântână liaison in the soup; extra smântână on top; bread (slices); ardei iute (negligible energy, matters only for salt/irritation questions); garlic sauce (mujdei) if made with oil. The engine can compute each from recipes (0008) and CIQUAL (0006). **No numbers are given here on purpose:** they belong in the engine's recipe files, computed and checked.

### 1.5 Representing and showing uncertainty

- **Trust.** Communicating uncertainty about numbers caused only a small fall in trust, mostly when it was expressed in words rather than numbers (so a numeric range is, if anything, safer for trust than a vague "about") (5 experiments incl. a BBC field test, n = 5,780) [27]. A review describes 9 levels of expressing direct uncertainty, from not mentioning it to full distributions, and finds "communicating epistemic uncertainty does not necessarily affect audiences negatively" [28]. **B** (strong experiments, not food or health apps).
- **Errors that cancel and errors that do not.** Random portion errors on separate items partly cancel when summed over a day or week (statistics, **A** as mathematics). The under-estimation of large portions by people [2, 9] and LLMs [17, 18, 21] is systematic and does **not** cancel. So a weekly total should keep a bias-aware range, not shrink to a precise number. **C** for applying this to Nouri.
- **Single-day noise.** Even a validated online recall has single-day energy ICC 0.35 and under-reports by about 25% against doubly labelled water [29]. Portion precision on one meal is not where Nouri's value lies; patterns over weeks are (B02 Summary 4). **B.**
- **Existing Nouri rules.** D02 N2 already says: energy rounded to 50 kcal and shown as a range for photo/voice/text logs; exact values only for barcode or weighed items. D02 Z1 says numbers-off shows no numbers anywhere and portions in household words only. This file supports both and adds how the range is built.

---

## 2. Which approach gives the best accuracy per unit of burden?

Burden is in taps or seconds for one meal, estimated by design reasoning (**C**). Accuracy is from section 1.

| Approach | Extra burden | Accuracy (vs weighed) | Accuracy per burden | Use in Nouri |
|---|---|---|---|---|
| Default portion for the dish (population "usual") | 0 | A single average reference under-estimates large eaters by 13–37% [2] | Good for small eaters, biased for big ones | Fallback only |
| **User's own "usual" for that dish** (learned) | 0 after the first time | Not studied directly; removes between-person bias that a population default has (C) | **Best** once learned | **Default** |
| **3 photos: smaller / usual / bigger** (+ "more" for 5 steps) | 1 tap, ~2 s | Correct or adjacent 90–98% in perception [9, 10]; real-life mean error ~17% [13]; atlas MAPE 45% vs 79% unaided [15] | **Best for a first log or when it matters** | **Main question** |
| Photo + LLM draft, user confirms | Photo already taken: ~0; else ~5 s | MAPE ~36% best case [18]; under-estimates large; better with dish name [19, 20] | Good for recognition; weak for size | Recognise dish and variant; size via the photo choice above, not the LLM's grams |
| Variant chips (home / restaurant; smântână yes/no; bread: 0–1–2+) | 1–2 taps | Captures the largest composition swings (C; restaurant SD 271 kcal [24]) | High for mixed dishes, zero value for plain foods | Only for dishes with big variant spread |
| Ladles / spoons / cups (Romanian "polonic") | 1–2 taps + thinking | Cups poor (29% within ±25% [4]; median 88% error [5]) | Low | Optional "I know exactly" path |
| Hand guides | 2+ steps | Finger-width good for geometric foods only [4]; fist poor for amorphous foods (6 of 8 items >50% off) [4]; palm unvalidated | Low for soups and mixed dishes | Do not use as main path |
| Weighing | High | Reference | Lowest | Opt-in "detailed" mode (D02 L1) |

**Answer.** The best accuracy per unit of burden is: **learn the person's usual portion once, then ask nothing; when a question is worth asking, ask one tap on 3 pictures of that dish (smaller / usual / bigger)**. Use the LLM to name the dish and guess the variant, never to set grams. Grade: **C** as a combined design (its parts are B).

---

## 3. Recommendations

Each is a design rule for Nouri. Grades say how strong the evidence behind the rule is.

| # | Rule | Grade | Basis |
|---|---|---|---|
| P1 | **Separate "what" from "how much".** A log is: dish ID (from 0008 recipes or 0006 foods) + variant + add-ons + portion. The LLM proposes the dish and variant; the engine owns every gram and number (0005). | C (B for "name improves AI estimates") | [19, 20]; 0005 |
| P2 | **Each mixed dish has a few variants in the recipe file**, not one recipe (this extends 0008, which defines one recipe with per-serving nutrients; it needs an amendment to 0008 before it is built). For ciorbă de burtă, e.g.: home / restaurant; liaison with smântână and yolk yes/no; smântână on top 0 / some / lots; bread 0 / 1 / 2+. Variants are computed from ingredients and checked in CI like other recipes. Restaurant variants get a wider range. | C (B that restaurant energy varies widely and exceeds databases) | [24], [24b]; 0008 |
| P3 | **Portion = picture step, not grams.** Each portion-heavy dish has 3 photos (smaller / usual / bigger), never words alone (size words are "highly subjective" [4]), shown together at a 45° angle (Malawi [16]; ASA24 found aerial photos adequate [3], but a 45° view shows soup depth), in Nouri's own bowls and plates, with a way to go one step further each side (5 steps). Grams per step are set by the engine. | B for photo series over single images and utensils; C for 3+2 steps | [1], [2], [3], [4], [16] |
| P4 | **Learn "my usual" once per dish.** The first time a dish is logged, ask the picture question. After that, default to the person's usual and ask nothing, unless they tap to change. | C | [2] (single reference biases big eaters); [9] (people who always eat small or large portions perceive pictures with bias) |
| P5 | **Ask at most one question per meal**, and only when the answer moves the estimate a lot (the engine compares the high and low ends; e.g. bowl size or "with smântână?" for ciorbă). Never ask about ardei iute for energy. Skip all questions on a "rough day" capture. | C | B02 S5 and P1; D02 L2; 0012 |
| P6 | **Photos: AI names, picture series sizes.** From a meal photo the LLM proposes dish and visible add-ons; the portion is taken from the user's usual or one tap on the picture series. Do not store LLM-estimated grams as the portion. | B (LLM size errors consistent across studies) | [17], [18], [21], [15] |
| P7 | **Every estimate is stored as low / likely / high** (e.g. 10th / 50th / 90th percentile of portion × variant), with a source tag (weighed, barcode, picture-chosen, usual, default, AI-guessed). Day and week totals combine ranges, and keep a one-sided widening for the known under-estimation of large portions. | C (A for the statistics) | [2], [18], [27], [29] |
| P8 | **Numbers on: show rounded ranges** ("about 350–500 kcal"; protein rounded to 5 g) for anything not weighed or barcoded. Range width shows confidence; no "±" jargon, no decimals. Weekly views show trends, not exact totals. | B for trust in numeric ranges; C for the format | [27], [28]; D02 N2 |
| P9 | **Numbers off: no numbers at all.** Show words and pictures: "a usual bowl", "a big bowl with smântână", food-group credit (e.g. protein yes, vegetables a little). Uncertainty is never shown as a problem to fix; "about" is enough. | C | D02 Z1; 0003 part 4; 0012 |
| P10 | **No accuracy guilt.** Never tell users their portion was "probably more" or nag for precision. Correct known biases silently inside the engine's range, not in the user's face. | C | B02 Summary 5; 0012 |
| P11 | **Build a small Nouri picture set** for the 30–50 dishes that carry the most energy uncertainty (soups in bowls, mămăligă, sarmale, pies, salads with dressing, pasta, rice, meat portions, cakes). Validate with the PILOT-PANEU method: people choose a picture for pre-weighed plates; accept a series when the mean difference is small in picture steps (published thresholds: <0.4 with SD <1.1 PANCAKE [7]; <|0.7| with SD <1 Balkan [10]; <|0.3| with SD <1 Singapore [14]; Nouri should use the strictest, 0.3–0.4) and most choices are correct or adjacent. | B for the method; C for the dish list | [7], [8], [10], [14] |
| P12 | **Test every AI pipeline on Romanian dishes before release**: name accuracy, variant accuracy, and run-to-run stability (energy ICC ≥ 0.75, per B02 S5). Do not rely on published benchmarks: none contain Romanian dishes. | C | [21], [23]; B02 [54] |
| P13 | **Never use portion estimates for insulin or medical dosing** (already a rule: [09] R12). | B | [09]; [21] |

### Worked example: "am mâncat o ciorbă de burtă"

1. LLM parses: dish = ciorbă de burtă; place unknown; no add-ons mentioned. Engine looks up the user's history.
2. **Seen before:** log the user's usual (bowl size and variant). No question. The card says "Ciorbă de burtă, your usual bowl" with chips to change.
3. **First time:** one question with 3 bowl photos (smaller / usual / bigger), plus small chips under it: "acasă / la restaurant", "smântână: fără / puțină / multă", "pâine: 0 / 1 / 2+". One tap on a bowl is enough; the chips are optional.
4. Engine computes low / likely / high from the variant recipes and the chosen step. Numbers on: "about X–Y kcal" rounded. Numbers off: "a usual bowl of ciorbă de burtă, with smântână", and whatever habit it counts towards.
5. Next morning recall (B02 S3) can revise it; nothing is ever flagged as "wrong".

---

## 4. Open questions to test in Nouri

1. Does a 3-picture question (vs a 5-step slider) change logging completion and the share of "usual" answers? (Self-experiment per 0012 Q9; timing and wording only.)
2. How often do users change the default "usual"? If almost never, the default may hide drift.
3. Does showing a range vs a single rounded number change trust or the rate of edits, with numbers on?
4. How well does the chosen LLM recognise Romanian dish variants from photos and Romanian text (P12)?

---

## 5. Unverified

1. **Any Romanian food photo atlas or picture book.** None found (English and Romanian searches). Whether the Romanian EU Menu adult survey (contract awarded 2014) used a Romanian picture book, and whether it is public, is unknown. ANSVSA or INSP could be asked.
2. **EFSA EU Menu guidance wording** about picture books (EFSA Journal 2014;12(12):3944) was seen only as a search extract, not read in full.
3. **DIETA PILOT 2012 methods** (24-h recall vs 7-day record; whether photos were used): FAO catalogue blocked in this session (microdata.fao.org); records conflict.
4. **ERA EU Menu evaluation of current EU Menu data** (zenodo.org) not read: host blocked.
5. **Balkan atlas licence** and whether its photos could be reused [10]. Not checked.
6. **Palm-based consumer guides** (e.g. "a palm of protein"): no validation against weighed food found. (The fist and thumb/finger-tip methods *were* tested against weighed food [4] and performed poorly; corrected in verification.)
7. **Gravellier 2026** [21] is a preprint, not peer reviewed.
8. Most papers were read as **abstracts only** (Gibson [4] full text read in verification); Bland–Altman limits, per-food errors and soup-specific results were not extracted.
9. **No study** measured portion or composition error for any Romanian dish, by people or by AI.
10. **Burden estimates** (taps, seconds) in section 2 are design reasoning, not measurements.
11. Several 2026 PubMed records (e.g. [14], [15], [23], [25], [26]) were retrieved via PubMed on 2026-12-16; their full texts were not checked.

---

## References

PubMed IDs and DOIs as retrieved from PubMed on 2026-12-16.

1. Amoutzopoulos B, et al. Portion size estimation in dietary assessment: a systematic review of existing tools, their strengths and limitations. Nutr Rev. 2020. PMID 31999347. DOI 10.1093/nutrit/nuz107 — quote: "food image-based PSEEs were more accurate than food models and household utensils."
1b. Almiron-Roig E, et al. Dietary assessment in minority ethnic groups: a systematic review of instruments for portion-size estimation in the United Kingdom. Nutr Rev. 2017. PMID 28340101. DOI 10.1093/nutrit/nuw058 — quote: "Only 17% of PSEEs had been validated against weighed data."
2. Nelson M, Atkinson M, Darbyshire S. Food photography. I: The perception of food portion size from photographs. Br J Nutr. 1994. PMID 7826990. DOI 10.1079/bjn19940069 — quote: "use of a series of eight photographs is associated with relatively small errors in portion size perception, whereas use of an average photograph is consistently associated with substantial underestimation."
3. Subar AF, et al. Assessment of the accuracy of portion size reports using computer-based food photographs aids in the development of an automated self-administered 24-hour recall. J Am Diet Assoc. 2010. PMID 20102828. DOI 10.1016/j.jada.2009.10.007 — quote: "the use of eight vs four images was more accurate."
4. Gibson AA, et al. Accuracy of hands v. household measures as portion size estimation aids. J Nutr Sci. 2016. PMID 27547392. DOI 10.1017/jns.2016.22 — quote: "80 % were within ±25 % of the true weight … in contrast to 29 % of those estimated with the household method."
5. Bucher T, et al. The international food unit: a new measurement aid that can improve portion size estimation. Int J Behav Nutr Phys Act. 2017. PMID 28899402. DOI 10.1186/s12966-017-0583-y
6. Byrd-Bredbenner C, Schwartz J. The effect of practical portion size measurement aids on the accuracy of portion size estimates made by young adults. J Hum Nutr Diet. 2004. PMID 15250844. DOI 10.1111/j.1365-277X.2004.00534.x
7. Trolle E, et al. Validation of a food quantification picture book targeting children of 0-10 years of age for pan-European and national dietary surveys (PANCAKE). Br J Nutr. 2013. PMID 23803561. DOI 10.1017/S0007114513001694
8. Vilela S, et al. Validation of a picture book to be used in a pan-European dietary survey (PILOT-PANEU). Public Health Nutr. 2018. PMID 29388532. DOI 10.1017/S1368980017004153 — quote: "Agreement also seemed to decrease as the appearance of food on the plate differed from food in the picture."
9. Naska A, et al. Evaluation of a digital food photography atlas used as portion size measurement aid in dietary surveys in Greece. Public Health Nutr. 2016. PMID 26917048. DOI 10.1017/S1368980016000227
10. Nikolić M, et al. The development and validation of food atlas for portion size estimation in the Balkan region. Front Nutr. 2018. PMID 30271776. DOI 10.3389/fnut.2018.00078
11. Foster E, et al. Accuracy of estimates of food portion size using food photographs – the importance of using age-appropriate tools. Public Health Nutr. 2006. PMID 16870024. DOI 10.1079/phn2005872
12. Shinozaki N, et al. Accuracy of estimates of serving size using digitally displayed food photographs among Japanese adults. J Nutr Sci. 2022. PMID 36452397. DOI 10.1017/jns.2022.102
13. Biltoft-Jensen A, et al. Accuracy of food photographs for quantifying food servings in a lunch meal setting among Danish children and adults. J Hum Nutr Diet. 2018. PMID 28656744. DOI 10.1111/jhn.12490
14. Ong et al. Development and validation of a photographic food atlas for portion size estimation in Singapore. Front Nutr. 2026. PMID 42827631. DOI 10.3389/fnut.2026.1930409
15. Nurmanova et al. Evaluating a multitask artificial intelligence model compared with humans for portion-size estimation. J Nutr. 2026. PMID 42269935. DOI 10.1016/j.tjnut.2026.101658
16. Schnefke CH, et al. Optimizing portion-size estimation aids: a formative evaluation in Malawi. Public Health Nutr. 2019. PMID 31327322. DOI 10.1017/S1368980019001733
17. O'Hara C, et al. An evaluation of ChatGPT for nutrient content estimation from meal photographs. Nutrients. 2025. PMID 40004936. DOI 10.3390/nu17040607
18. Fridolfsson J, et al. Performance evaluation of 3 large language models for nutritional content estimation from food images. Curr Dev Nutr. 2025. PMID 41081011. DOI 10.1016/j.cdnut.2025.107556 — quote: "All models exhibited systematic underestimation that increased with portion size."
19. Chen et al. Customized multimodal Diabot-GPT-4o enhances accuracy of image-based dietary assessments in dietetic trainees in Taiwan: validation against weighed food records. Am J Clin Nutr. 2025. PMID 41138916. DOI 10.1016/j.ajcnut.2025.10.013
20. Rodríguez-Jiménez et al. Image-based dietary energy and macronutrients estimation with ChatGPT-5: cross-source evaluation across escalating context scenarios. Nutrients. 2025. PMID 41305663. DOI 10.3390/nu17223613
21. Gravellier et al. Image-based dietary assessment using multimodal large language models: performance, limitations, and clinical applicability in diabetes. medRxiv preprint 2026. PMID 42996283. DOI 10.64898/2026.10.21.26365949 (not peer reviewed)
22. Shonkoff E, et al. AI-based digital image dietary assessment methods compared to humans and ground truth: a systematic review. Ann Med. 2023. PMID 38060823. DOI 10.1080/07853890.2023.2273497
23. Nakagawa et al. Prompt engineering and model selection for LLM-based nutritional estimation from food images: a multi-dataset investigation. Nutrients. 2026. PMID 42356404. DOI 10.3390/nu18122017
24. Urban LE, et al. The energy content of restaurant foods without stated calorie information. JAMA Intern Med. 2013. PMID 23700076. DOI 10.1001/jamainternmed.2013.6163 — quote: "Within-meal variability was large (average SD, 271 kcal)."
24b. Urban LE, et al. Energy contents of frequently ordered restaurant meals and comparison with human energy requirements and USDA database information: a multisite randomized study. J Acad Nutr Diet. 2016. PMID 26803805. DOI 10.1016/j.jand.2015.11.009
25. Isobe et al. Accuracy of AI-based nutrient estimation from standardized hospital meal images: a comparison with registered dietitians. Nutrients. 2026. PMID 41901141. DOI 10.3390/nu18060966
26. Lawabni et al. Evaluation of energy and nutrient estimates from large language models using text-based queries. J Nutr. 2026. PMID 42401322. DOI 10.1016/j.tjnut.2026.101712
27. van der Bles AM, et al. The effects of communicating uncertainty on public trust in facts and numbers. PNAS. 2020. PMID 32205438. DOI 10.1073/pnas.1913678117 — quote: "we observed only a small decrease in trust in numbers and trustworthiness of the source, and mostly for verbal uncertainty communication."
28. van der Bles AM, et al. Communicating uncertainty about facts, numbers and science. R Soc Open Sci. 2019. PMID 31218028. DOI 10.1098/rsos.181870
29. Foster E, et al. Validity and reliability of an online self-report 24-h dietary recall method (Intake24): a doubly labelled water study and repeated-measures analysis. J Nutr Sci. 2019. PMID 31501691. DOI 10.1017/jns.2019.20

Web sources (fetched or seen 2026-12-16): EFSA food consumption data page https://www.efsa.europa.eu/en/data/food-consumption-data ; EFSA news 22 Dec 2014 https://www.efsa.europa.eu/ro/press/news/141222 ; EFSA EU Menu guidance https://www.efsa.europa.eu/de/efsajournal/pub/3944 (extract only) ; GHDx DIETA PILOT 2012 https://ghdx.healthdata.org/node/457584 (listing only).

---

## Verification

Adversarial check on 2026-12-16 by a second agent. All 31 PubMed records (PMIDs above) were re-opened through PubMed: every PMID, DOI, title, journal and year matches. All quoted sentences ([1], [1b], [2], [3], [4], [8], [18], [24], [27]) appear verbatim in the abstracts. Gibson [4] full text was read (PMC4976119). The two EFSA web pages were re-fetched: the food-consumption page quotes ("All EU Menu projects were finalised by 2023"; updated guidance "expected to be published at the beginning of 2027"; next surveys "planned for launch in 2027") and the 22 Dec 2014 news ("Romania and Austria were awarded contracts to collect data on adults") are confirmed. pmc.ncbi.nlm.nih.gov was not reachable by web fetch; the PubMed full-text tool was used instead. No personal data was sent anywhere.

**Errors fixed in place**
1. **Hand guides (Summary 6, table 1.1, section 2, Unverified 6).** The file said fist/palm/thumb guides had "no validation". Wrong: Gibson [4] tested the fist and thumb/finger-tip methods against pre-weighed food. For amorphous foods the fist put 0 of 8 items within ±10%, 1 within ±25% and 6 more than 50% off, all over-estimated. Only palm guides remain unvalidated.
2. **Size words without pictures.** Not in the original. Gibson [4] found "small / medium / large" ratings "highly subjective" (≥80% agreement for only 8 of 30 items). Added, because it directly supports pictures (P3) over words alone. Words remain fine for *display* with numbers off (P9), not for *capture*.
3. **"Unaided people miss by about 80%" (Summary 1)** cherry-picked the worst figure. Bucher [5] found a median 24% for unaided weight guesses of real food. Now stated as a 24–79% range. The photo-series range now cites [12, 13, 15]; [7] reports picture steps, not percentages.
4. **LLM "36% MAPE at best" (Summary 1)**: 36% was on standardised photos [18]. The real-world 52–90% (preprint) [21] was added.
5. **Food name improves LLM accuracy [19]**: the abstract compares a custom bot with plain GPT-4o, both given the food name. It recommends food-name input but does not isolate its effect. Reworded. The context effect rests on [20]. Added from [26]: mixed dishes and condiments drive most LLM variability, even in text-only use.
6. **Fat "wrong in both directions" [19, 25]**: not supported. [19] reports lower consistency (CV 24%); [25] reports over-estimation by all models. Reworded.
7. **Nakagawa [23]**: R² 0.60 was for packaged foods, not meals. "Model mattered more than prompt" reworded to the paper's own claim.
8. **Urban [24, 24b]**: the SD of 271 kcal is the same menu item across restaurants, so it mixes portion and recipe. The 19% database gap was a subset analysis. ±465 kcal in [24b] is the SD across all meals and cuisines, not variation of one dish. Clarified.
9. **Acceptance threshold (P11)**: "about 0.5 picture step" had no source. Replaced with the published thresholds: PANCAKE <0.4 [7], Balkan <|0.7| [10], Singapore <|0.3| [14]. The "3 portions per series" description of PILOT-PANEU was wrong: 3 *test* portions were drawn from each series.
10. **Grades**: single validation studies [8], [9] and [19] were graded B or B− in the tables. The file's own scheme says C, so they are now C. Summary-level B grades, which rest on several consistent studies, are kept.
11. **Fit with decisions**: P2 (variants in recipe files) goes beyond 0008, which defines one recipe with per-serving nutrients. P2 is now flagged as needing a 0008 amendment. The cross-references were checked: 0003 part 4 (hide-numbers), 0005 (engine owns numbers), 0006, 0012 row 9 (self-experiments), D02 N2/Z1/L1/L2, B02 [54] and S5, and [09] R12 all exist and say what is claimed. One tension is noted but not changed: D02 L2 specifies a portion *slider*, while this file proposes 3 pictures. Open question 1 already covers testing it.

**Checked and correct:** Nelson [2] figures (−4 to +5%; −23 to +9%; large −37 to −13%), Subar [3], Byrd-Bredbenner [6], PANCAKE [7], PILOT-PANEU ICC 0.805 / 0.536 and n = 345 [8], Naska 90% [9], Balkan 60% / >98% [10], Foster −1% vs +45% [11], Biltoft-Jensen 42% / 17% / 29% [13], Singapore 96.7% vs 42.4% [14], Nurmanova 79.4% / 44.8% / 67.8% [15], Schnefke [16], O'Hara [17], Fridolfsson 36.3 / 37.3 / 35.8%, slopes −0.23 to −0.50 [18], Rodríguez-Jiménez [20], Gravellier [21], Shonkoff [22], Isobe [25], van der Bles [27, 28], Intake24 −25% and ICC 0.35 [29].

**Do the recommendations follow?** Yes. "AI names the dish, the engine and picture series set the size" (P1, P6) follows from consistent findings that LLMs under-size large portions [17, 18, 21] and that people with an atlas beat AI [15]. It fits 0005. Ranges with a source tag (P7, P8) fit D02 N2 and the trust evidence [27]. Numbers-off and no-guilt (P9, P10) fit 0003 part 4 and 0012. The combined "learn the usual, then one tap on 3 pictures" design is correctly graded C. Still untested: there is no Romanian dish data and no trial measuring burden and accuracy together.

**Verdict: sound-after-fixes.**

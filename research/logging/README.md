# Logging a dish whose size and recipe are uncertain ("am mâncat o ciorbă de burtă"): summary for Daniel

Date: 2026-12-16. Plain English. This file pulls together three research notes, each checked by a second agent ("sound after fixes"):
- [l1-portion-size.md](l1-portion-size.md) (**L1**): how wrong people and AI are about "how much", which portion aid gives the most accuracy for the least effort, and how to store and show uncertainty.
- [l2-mixed-dishes-variants.md](l2-mixed-dishes-variants.md) (**L2**): how food tables and recall tools handle mixed dishes and their versions, which follow-up questions are worth asking, and the language model's job.
- [l3-romanian-dishes-data.md](l3-romanian-dishes-data.md) (**L3**): what data exists for Romanian dishes and portions, restaurant menu grams, and how to build the dish library.

A fourth note, [l4-restaurant-data.md](l4-restaurant-data.md) (**L4**, also "sound after fixes"), covers how to use restaurant menus legally. It is used here only for the menu route (section 2, step 6) and is summarised in its own file.

It also relies on [../behaviour/02-low-burden-capture.md](../behaviour/02-low-burden-capture.md) (**B02**) and [../design/02-logging-numbers-feedback.md](../design/02-logging-numbers-feedback.md) (**D02**), and on decisions 0003 (safety, numbers off), 0005 (the language model talks, the engine owns every number), 0006 (CIQUAL 2025 + USDA gaps, Open Food Facts by barcode), 0008 (recipes) and 0012 (behaviour change: "enough, not everything", no guilt).

**Grades** (as in [../README.md](../README.md)): **A** = guideline, recognised-body standard read directly, or consistent meta-analyses of RCTs. **B** = RCTs, or several consistent validation studies (most portion research is validation against weighed food, so B is usually the ceiling). **C** = one study, search extract, expert opinion, or a Nouri design choice. Items marked **[unverified]** rest on search-engine extracts or on no source at all (section 7).

**Privacy.** The research used only generic search terms. No personal data was sent anywhere. The design below keeps it that way: every number is computed on the phone (0005), and nothing a user logs leaves the phone for the dish library unless Daniel decides otherwise (question Q9).

---

## 1. The answer in one paragraph

Treat "ciorbă de burtă" as **a dish family with a few computed versions**, not as one number. The language model only recognises the dish and picks up any words the person used ("mare", "la restaurant", "cu smântână", "două felii de pâine"). The engine fills every gap with **the person's own usual** for that dish, or a sensible default the first time. It works out a **low / likely / high** range and saves the log at once. A **"here's what I understood" card** shows the guesses as pre-selected chips that the person can tap to change, but never has to. Nouri asks **at most one question per meal**, and only when the answer would change the estimate a lot, or when it touches one of that person's safety rules (an allergy, a salt limit). When it asks about size, it shows **three photos of the bowl** (smaller / usual / bigger), not words or grams. People who see numbers see a rounded range ("about 350–500 kcal"). People with numbers off see only words ("your usual bowl, with smântână"). Neither group is ever told their log was "inaccurate". Grade: **C** for the design as a whole. Its parts are mostly **B**: pictures beat words and cups, generic defaults lose little, AI cannot size portions, and burden drives drop-out.

---

## 2. End to end: what happens when someone logs a ciorbă de burtă

### Step 1. What the person does
Any of these, whichever is easiest at the moment (D02 L1 capture ladder; B02 S2):
- **Says or types** "am mâncat o ciorbă de burtă" (or "ciorba de burta mare la Caru' cu bere cu ardei și pâine").
- **Taps** a recent or favourite item ("ciorbă de burtă, as usual").
- **Takes a photo** of the bowl, or of the **menu line** at a restaurant.
- On a **rough day**, taps one button ("rough day, ate something"). Nouri asks nothing and offers a 60-second recall the next morning (B02 S3, S10).

Any of these counts as a complete log. That matters because logging always declines (in two 6-month trials, under half were still tracking after week 10), and "≥2 eating occasions a day" predicts results better than completeness (B02 Summary 1–2; **B/C**).

### Step 2. What the language model does (and does not do)
- It maps the words or photo to **one ID from Nouri's own dish list** (`ciorba_de_burta`), or to a category fallback ("ciorbă, generic") if it recognises only the type, or to "unknown". It also extracts hints: setting (home, restaurant, canteen, bought ready), add-ons and counts ("2 felii pâine"), portion words ("un castron mare"), and how much was eaten ("jumătate") (L2 R5).
- It **never produces a gram or a calorie**. The output schema rejects numbers (L2 R5; 0005; D02 L3).
- Why: language models recognise foods well but size them poorly. GPT-4o, Claude 3.5 Sonnet and Gemini 1.5 Pro showed "systematic underestimation that increased with portion size", energy MAPE about 36% on standardised photos (Fridolfsson 2025, PMID 41081011) and 52–90% on real-world photos (Gravellier 2026, medRxiv preprint, not peer reviewed, PMID 42996283). Their answers also vary from run to run (energy ICC 0.71 for identical text, B02 [54]). Being told *what* is in the dish reduces their error (Rodríguez-Jiménez 2025, PMID 41305663). An LLM grounded in a food-composition database had 63% lower error on real mixed dishes than commercial platforms and vision baselines (DietAI24, PMID 41193610). So the model names the dish and the engine does the arithmetic. **B** (L1 P1, P6; L2 F12).
- The same sentence always gives the same parse (cached), so the same words give the same numbers (B02 S5).

### Step 3. What the engine assumes (zero questions)
For every slot the person did not mention, the engine fills a default, in this order (L2 R2; L3 D12; L1 P4):
1. **The person's own usual** for this dish in this setting (learned from earlier logs).
2. Else the **dish default**: the most common home version (chosen by the recipe reviewer, with a written reason). Portion: a medium household serving. Add-ons: what usually comes with it.
3. Restaurant setting: the restaurant version and restaurant portion. If the person gave the menu grams, those grams instead (step 6).

Starting defaults for ciorbă de burtă (**design defaults, not data**; flagged `source: design-default` until replaced, L3 D5):

| Slot | Default | Choices | Basis |
|---|---|---|---|
| Version | home, classic (smântână and egg-yolk liaison) | home lighter / restaurant | Reviewer choice (C) |
| Bowl, at home | 300 ml (range 250–450) | smaller / usual / bigger photos | A consumer guide uses a 300 g bowl [unverified, extract]; no Romanian home data exists (L3 §1.5) |
| Bowl, restaurant | 400 g (range 300–500) | same | Menus seen list 400 ml, 400 g, 450 g [unverified, extracts] (L3 §1.5) |
| Bread | **open question Q4** (L2 proposes 1 slice of ~35 g) | 0 / 1 / 2+ | Bread is the add-on people forget most (Intake24, below); whether most Romanians eat it with ciorbă is unverified (L2 U9) |
| Smântână on top | 0 | 0 / some (30 g) / lots (60 g) | C |
| Mujdei | 0 | 0 / 1 tbsp | C |
| Ardei iute | not counted for energy | tap if wanted | About 5 kcal: never worth a question (L2 F10) |

The log is saved immediately with these defaults. It records **which slots were defaults and which the person gave** (L2 R2).

### Step 4. When Nouri asks, and what
**Default: no question.** The confirm card shows `Ciorbă de burtă · acasă · castron obișnuit · 1 felie pâine`, and saving without touching it is a full log (L2 R4). This follows Intake24, where a flatter single-screen design cut completion time "from 22 min to 13 min" while agreement with an interviewer improved (energy ratio 0.84 to 0.89) (Simpson 2017, PMID 28208763, full text read; **B/C**).

**A question is asked only if** the engine (not the model) finds one of these (L2 R3; L1 P5):
1. **Safety.** An answer could add a declared **allergen** (egg in the liaison, milk in smântână), or cross one of **that person's** rule thresholds: salt or sodium (hypertension, CKD, heart failure, lithium), potassium, vitamin K band, carbohydrate (diabetes). Proposed starting thresholds: sodium change ≥400 mg (1 g salt), potassium ≥300 mg, carbohydrate ≥15 g, any change of vitamin K band (**C, app choices, need clinician review**). Instead of asking, Nouri can log "may contain" and keep the warning on. It **never assumes an allergen is absent**.
2. **Energy, only for people with numbers on.** The expected change from the answer is ≥75 kcal (≥50 kcal for people in an energy-goal mode). "Expected change" = for each plausible answer, its probability × how far it moves the estimate from the default, added up. **C**: no study ranks follow-up questions this way, so the thresholds are to be tuned by a consented experiment (0012 answer 9; L2 R7).
3. **Never** with numbers off (no energy questions at all), on a rough day, or in the morning recall unless a safety trigger fires.

**Budget:** at most **one question per meal**. Ask about the slot that moves the estimate most (usually bowl size or bread, never ardei iute). Every question has "nu știu / I don't know", which keeps the default and still counts as a full log (L1 P5; L2 R3 rule 4; 0012).

**What the question looks like:**
- Size: **three photos of that dish in a Romanian bowl**, shown together at about 45°, with one extra step beyond each end (five steps in total) (L1 P3). Not words, not grams, not cups, not hands. The evidence:
  - "food image-based PSEEs were more accurate than food models and household utensils" (systematic review of 542 aids; Amoutzopoulos 2020, PMID 31999347, DOI 10.1093/nutrit/nuz107; **B**).
  - "use of a series of eight photographs is associated with relatively small errors in portion size perception, whereas use of an average photograph is consistently associated with substantial underestimation" (Nelson 1994, PMID 7826990; mean errors −4% to +5% with a series; a single photo under-estimated large portions by 13–37%; **B**).
  - People pick the right or adjacent picture 90% to over 98% of the time with the food in front of them (Naska 2016, PMID 26917048; Nikolić 2018, PMID 30271776). It is less from memory: ICC 0.81 vs 0.54, and "Agreement also seemed to decrease as the appearance of food on the plate differed from food in the picture" (Vilela 2018, PILOT-PANEU, PMID 29388532) (**B** together).
  - The words "small / medium / large" alone were "highly subjective". A measuring cup was the worst aid (median error 88%; Bucher 2017, PMID 28899402). The "fist" put 6 of 8 amorphous foods more than 50% off (Gibson 2016, PMID 27547392, full text read) (**C**). Note: D02 L2 specifies a slider; L1 proposes photos. This is open question Q3.
- Add-ons: chips (bread 0 / 1 / 2+; smântână none / some / lots).
- Version: chips (acasă / la restaurant / cantină), only when it matters.

**Learn and stop asking.** An answer becomes the person's usual for that dish and setting. The same question is not asked again. A one-tap "Still the same?" comes every 4th reuse (D02 L4; B02 S2). See Q5.

### Step 5. How the uncertainty is worked out and stored
- **Every log is stored as low / likely / high** (roughly the 10th, 50th and 90th percentile of portion × version × add-ons), with a **source tag per slot**: weighed, barcode, menu, picture-chosen, usual, default, AI-guessed (L1 P7; L2 R2). Nothing from the model is stored as fact.
- **Day and week totals combine the ranges.** Random errors on separate items partly cancel when added (arithmetic, **A**). Two biases do **not** cancel, and the engine widens the upper end for them: big portions are under-estimated by people and by every AI tested (L1 Summary 3), and restaurant food runs above database values. Measured restaurant meals had "Within-meal variability ... large (average SD, 271 kcal)" for the same menu item across restaurants, and 19% more energy than the database values for equivalent items (Urban 2013, PMID 23700076, DOI 10.1001/jamainternmed.2013.6163; US data, transfer to Romania **unverified**). The exact way to combine ranges is an engine design choice (**C**); it must be deterministic and tested with personas (0005, 0010).
- **Why ranges, not one number.** Even a validated online recall has a single-day energy ICC of only 0.35 and under-reports by about 25% against doubly labelled water (Intake24; Foster 2019, PMID 31501691). Nouri's value is in patterns over weeks, not in one bowl (B02 Summary 4; **B**).

### Step 6. Restaurant: the menu route (optional, user-driven)
Romanian menus must show each dish's **net quantity**, the ingredients over 20 g with their quantities, and allergens, under ANPC Order 201/2022, in force since 15 March 2023. Romania adopted this as a national measure, which EU Regulation 1169/2011 Art. 44 allows (L3 §1.6; L4 §1.1; **B** for the legal basis, from consistent extracts; the official text was not opened). L4's check found the mandatory nutrition declaration is the reduced one (energy, fat, saturates, sugars, salt), not protein or carbohydrate [unverified, extract].
- If the person **photographs or pastes the menu line** ("Ciorbă de burtă 450 g"), the engine uses that as the portion (net plate weight, unless the line reads like a raw recipe). It picks the version and add-ons from listed ingredients, and **computes nutrients from Nouri's own recipe scaled to those grams**. That is Daniel's idea, recorded under 0006 (L3 D7; L4 Summary 6).
- The menu's own kcal is **never** Nouri's number. With numbers on it may appear as a separate "the menu says …" line. With numbers off it never appears (L3 D7; 0003 part 4). Reason: menu values are calculated by software, not measured. ANPC has found portions below the stated weight [unverified, extract] (L4 Summary 3).
- No scraping and nothing from delivery platforms (their terms forbid it; L4 Summary 4). The menu line is the user's own input for their own meal.

### Step 7. What the person sees

| | Numbers on (adults who chose numbers and screened negative, 0002 #3) | Numbers off (chosen, or forced: under 18, positive SCOFF, eating-disorder history) |
|---|---|---|
| Card after logging | "Ciorbă de burtă, castronul tău obișnuit, cu smântână · about 350–500 kcal" (rounded to 50 kcal; protein to 5 g) | "Ciorbă de burtă, castronul tău obișnuit, cu smântână", plus what it counts towards (e.g. protein yes, vegetables a little) |
| Range width | Shows confidence: wider for restaurant and default-only logs. No "±", no decimals | Not shown. "About" is enough |
| Exact numbers | Only for barcode or weighed items (D02 N2) | None anywhere, including chat (D02 Z1) |
| Questions | At most 1 per meal (energy or safety) | Safety only (allergen, salt rule); never energy |
| Salt | Weekly pattern ("soups and bread are where most of your salt comes from"), not per bowl (L2 R6) | Same, in words, if the person has a salt rule |
| Tone | Never "you didn't say the size", never "probably more". Restaurant variation is described as the restaurant's, not the person's (L1 P10; L2 R6) | Same |

Showing uncertainty does not damage trust much: across 5 experiments (n = 5,780) there was "only a small decrease in trust in numbers and trustworthiness of the source, and mostly for verbal uncertainty communication" (van der Bles 2020, PMID 32205438, DOI 10.1073/pnas.1913678117; **B**, not tested in food apps).

### Step 8. Later corrections
The next-morning recall (B02 S3) or a tap on the card can change anything. Nothing is ever marked "wrong". Each change updates the person's usual.

---

## 3. The data model

### 3.1 One file per dish, shared by recipes and logging (L3 D1; L2 R1; L1 P2)
A 0008 recipe file **is** the dish. Logging adds fields to it; there is no second "dish table". The planner uses the default version; the logger uses all versions. **This needs an amendment to 0008**, which today defines one recipe with per-serving nutrients (Q1).

The structure follows the EU's own way of describing foods: EFSA FoodEx2 describes any food as a base term plus "facets", which are "collections of additional terms describing properties and aspects of foods from various perspectives" (EFSA data-standardisation page, opened by the L2 checker; **A** for the structure). Here the dish family is the base term, and version, setting and add-ons are the facets. When Italy recoded a national survey this way, "the use of descriptors (facets) has minimized information loss" (D'Addezio 2024, PMID 38613101; **B**).

```yaml
dish_id: ciorba_de_burta
names:    { ro: "Ciorbă de burtă", en: "Romanian tripe soup" }
synonyms: ["ciorba de burta", "burtă", "ciorbă de burtă cu smântână"]   # with and without diacritics
wikidata: Q_TODO          # CC0 dish checklist; ID not yet looked up
foodex2:  TODO            # optional, for comparison with EFSA data later
food_groups: [soup, offal, dairy]                 # used by numbers-off views
variants:                 # each one a full recipe in grams, computed like any 0008 recipe
  - { id: home_classic, context: home, default: true, note: "smântână + yolk liaison" }
  - { id: home_light,   context: home }
  - { id: restaurant,   context: restaurant }     # default shifted up, range wider
yield:    { raw_total_g: …, cooked_total_g: …, source: "kitchen-measured <date>" }
addons:                   # logged separately so they are never double-counted
  bread:        { food: bread_white, per_piece_g: 35, counts: [0, 1, 2], default: Q4 }
  smantana_top: { food: cream_12_25_thick, portions_g: [0, 30, 60], default: 0 }
  mujdei:       { portions_g: [0, 15], default: 0 }
  ardei_iute:   { per_piece_g: 15, energy_relevant: false }
portions:                 # 3 picture steps + 1 extra each side; low/likely/high per step
  home:       { unit: ml, smaller: 250, usual: 300, bigger: 450, source: design-default }
  restaurant: { unit: g,  smaller: 300, usual: 400, bigger: 500, source: "menu anchors; design-default" }
answer_probabilities:     # reviewer estimates at first, learned later; used by the question rule
  bread: { "0": 0.3, "1": 0.5, "2+": 0.2 }        # illustrative only
safety_tags: [allergen_milk, allergen_egg, purine_offal, sodium_band]   # computed
sources:  { recipe: "own words from N independent sources (0008)", nutrients: "computed, CIQUAL 2025 + gaps" }
```
(Values illustrative and not checked. The engine computes the real ones; L3 sketch, L2 R1.)

### 3.2 The pieces

| Piece | What it is | Rule | Grade |
|---|---|---|---|
| **Dish family** | What the person sees and says | Start with ~40 high-uncertainty Romanian dishes (L3 D8: ciorbe, sarmale, mămăligă, tochitură, fasole, mici, salată de boeuf, cozonac, plăcintă…); 20 pilot families first (L2 R7) | C |
| **Category fallback** | "ciorbă, generic", "tocăniță, generic": Nouri's version of USDA's "NFS" codes | Used when only the type is recognised; wide range; logged so the library grows from real use | B that generic codes lose little at population level: Foodbook24 cut 2,319 items to 751 codes with differences "<6%" and "Cohen's d < 0.1" (Evans 2017, PMID 29152250). Loss for one person is larger and not measured |
| **Variant** | A full recipe in grams, computed | Few per dish (2–4); restaurant variant wider | C |
| **Add-on** | Separate food with its own portion steps | Bread, smântână, mujdei, mămăligă on the side, the liaison; never counted inside a variant (CI check) | B that forgotten add-ons matter: Intake24's prompts were "based on common prompts used in interviewer-led recalls, such as butter/margarine on bread, ketchup/sauce on chips, sugar in tea/coffee" (Simpson 2017, PMID 28208763) |
| **Portion steps** | 3 photos + 1 each side, grams per step set by the engine | Count-based for discrete items (sarmale, mici, slices: "4 sarmale"; L3 D6) | B for photo series; C for 3+2 steps |
| **Yield** | Raw → cooked weight, measured in a kitchen for the top 20 dishes | Mămăligă, ciorbe, sarmale move most (L3 D4) | C |
| **Uncertainty** | Low / likely / high per variant × portion, plus a source tag per slot | Kept through day and week totals | C (A for the arithmetic) |
| **Personal usual** | The person's own answers, per dish and setting | Overrides population defaults; re-confirm every 4th use | C |

### 3.3 Link to food data (0006) and recipes (0008)
- **Nutrients are computed, never copied.** Per 100 g of cooked dish = sum of raw ingredients (CIQUAL 2025 first, then gap sources) → recipe-level yield (water lost in cooking) → ingredient-level retention factors (vitamins). This is the EuroFIR "mixed method", the most common approach in European databases (Reinivuo et al. 2009) [unverified: abstract and FAO teaching material seen only as extracts; DOI not confirmed] (L2 F1; L3 D3; **B** for the method). The same method appears in Romanian teaching material ("reţeta de fabricaţie, pierderile procentuale de materii prime", UMF Craiova course, extract).
- **Accuracy of the method.** Calculated values were within about 3% of laboratory values for energy and fat in cooked dishes, but vitamins were 32–46% off: "Estimates based on food composition table values with moisture correction show macronutrients for cooked foods to be within ±5% whereas at daily intake levels the error increased up to 27%" (Chiplonkar 2007, PMID 17468077; Indian foods; **C**).
- **No ready Romanian dish values exist.** CIQUAL 2025 (3,484 foods, DOI 10.57745/RDMHWY) has no ciorbă, no sour soup, no Romanian sarmale and no firm mămăligă. Its nearest items are wrong for Romania: "Stuffed cabbage, prepacked" (code 25106, 94.9 kcal/100 g) is French chou farci, and "Polenta ... cooked" (9615, 76.1 kcal/100 g, 79.9 g water) is a soft polenta (L3 §1.1, own analysis of the file, re-checked; **A** for what the file contains). Romania's official composition tables are old, print-only and unlicensed. INSP publishes none (**B**, negative searches). The Serbian database has "1046 foods and 129 traditional/common Serbian composite dishes" (Gurinović 2016, PMID 26433284) but no open licence was found. So 0006 is right: **Romanian dishes are built from in-house recipes**.
- **Add-on swings are as big as the soup itself.** From CIQUAL values: 50 g of 12–25% smântână (codes 19431/19430, 162–189 kcal/100 g) is about 80–95 kcal; two 35 g slices of white bread (7002, baguette as proxy, 261 kcal/100 g) are about 180 kcal (L3 Summary; arithmetic re-checked). That is why add-ons are separate one-tap chips.
- **Fineli** (Finland, CC BY 4.0 [unverified, extract]) as a second gap source between CIQUAL and USDA is proposed by L3 D3 but is **not in 0006** (Q8).
- **Open Food Facts** jarred sarmale or ciorbă pouches can be used as a live cross-check only (if Nouri's value differs from the median by more than about 40%, a reviewer looks again). They are never copied into Nouri's file, because of ODbL share-alike (L3 D11; 0006).
- **CI checks** (extending 0008): every variant's ingredients exist in the food file; per-100 g energy within a plausibility band (e.g. ciorbe 30–130, sarmale 120–250 kcal/100 g); low ≤ likely ≤ high; add-ons not double-counted; every `design-default` portion listed in a report until it is replaced (L3 D9).

---

## 4. Expected accuracy against burden

Burden figures are design estimates (**C**). Accuracy figures come from the studies cited. **No study measured any Romanian dish**, by people or AI (L1 Unverified 9).

| Way of logging | Extra effort | What the evidence says about accuracy | Nouri's use |
|---|---|---|---|
| Population default, no question | 0 taps | A single "average" picture under-estimated large portions by 13–37% (Nelson 1994). Restaurant versions of one item: SD 271 kcal (Urban 2013). Fine for groups, biased for big eaters | Fallback only, first log |
| **Person's own usual** | 0 taps after the first time | Not studied directly. Removes the bias between people that a population default has (C) | **Default** |
| **3 bowl photos, one tap** | 1 tap, ~2 s | Right or adjacent picture 90–98% with food in front (Naska 2016; Nikolić 2018); real-life lunches: 42% exactly right, mean difference 17% (Biltoft-Jensen 2018, PMID 28656744); photo atlas MAPE 45% vs 79% unaided (Nurmanova 2026, PMID 42269935) | **The one question**, when worth asking |
| Add-on and version chips | 1–2 taps | Capture the largest composition swings (bread ≈ 90 kcal per slice; smântână 30 g ≈ 50–60 kcal; illustrative, L2 F10) | Only when the expected change passes the threshold |
| Photo + AI | ~0–5 s | Recognises well, sizes badly (MAPE ~36% standardised, 52–90% real-world; preprint). All 10 models tested over-estimated fat by >20% (Isobe 2026, PMID 41901141) | Names the dish and visible add-ons only |
| Menu grams (photo of the menu line) | ~5 s | Gives that restaurant's own portion, which is legally required but not always followed [unverified] | Optional, for people who want precision |
| Cups, ladles (*polonic*), hands | 2+ steps | Weak for soups: cup median error 88% (Bucher 2017); fist 6 of 8 amorphous foods >50% off (Gibson 2016) | Not offered as the main path |
| Weighing | High | Reference | Opt-in "detailed" mode (D02 L1) |

**What this adds up to.** Learning the person's usual and then asking nothing gives the best accuracy per unit of effort. When a question is worth asking, one tap on three photos is the best use of it (L1 §2, **C** as a combined design, parts **B**). Coverage matters more than precision: simplified logging was kept up on 97% of days against 49% for full app logging, with similar weight change (B02 [2], pilot, **C**). And the remaining error per bowl is small next to day-to-day noise (single-day ICC 0.35, Foster 2019). **Expected residual error** for a ciorbă logged this way is not known for Romania. The honest statement is "roughly the photo-atlas range (mean differences around 10–45% per food in other countries), wider for restaurant meals". That is why Nouri stores and shows a range.

---

## 5. What to build first (in order)

1. **Amend 0008** so a recipe file can carry variants, add-ons, portion steps, yield and uncertainty (Q1).
2. **File format and 20 pilot dish families**, computed from CIQUAL once the food build exists (L2 R7; L3 D2).
3. **Kitchen session**: cook and weigh the top dishes for yields, and photograph three bowl and plate sizes in real Romanian dishware (L3 D4; L1 P11) (Q2).
4. **Validate the photos** with the PILOT-PANEU method: people choose a picture for pre-weighed plates. Accept a series when the mean difference is below about 0.3–0.4 picture steps (thresholds used by PANCAKE, Trolle 2013, PMID 23803561, and Singapore, Ong 2026, PMID 42827631) and most choices are right or adjacent (L1 P11; **B** for the method).
5. **The question rule** as a pure engine function, with persona tests (0010).
6. **The confirm card** with chips.
7. **A Romanian parse test set** (dish names, slang, diacritics, restaurants), with expected fields and a run-to-run stability check (energy ICC ≥0.75) for whatever model 0005 picks (L1 P12; L2 R5).
8. **Once live, a consented experiment**: question threshold 50 vs 75 vs 100 kcal; 3 photos vs slider; range vs single rounded number. Measure logging days per week and edits (0012 answer 9).

---

## 6. Questions for Daniel

Each has options and a recommendation. Plain words.

**Q1. Should a recipe and a loggable dish be the same file?**
- (a) Yes: one file per dish holds the recipe plus its versions, add-ons and bowl sizes. Amend 0008.
- (b) Two separate collections, one for cooking and one for logging.
- **Recommendation: (a).** One source of truth, one set of safety checks, and the planner and the logger always agree (L3 D1). It does mean 0008 must be amended before building.

**Q2. Who does the kitchen work: weighing cooked dishes and photographing bowl sizes?** No Romanian photo set or home-portion data exists, so Nouri must make its own (L1 §1.2; L3 §1.5).
- (a) You (or a helper) cook and weigh the top 20 dishes, and photograph 3 sizes in your own bowls and plates. A kitchen scale is enough.
- (b) Start with design-default sizes only and no photos; use word chips until photos exist.
- (c) Pay a food photographer or a dietitian later.
- **Recommendation: (a) for the top 20, then grow.** Until then use (b), with every default clearly flagged in the files.

**Q3. How does a person say "how much"?**
- (a) Three photos of that dish (smaller / usual / bigger), with one extra step each side.
- (b) A slider, as D02 L2 says today.
- (c) Words only ("small / medium / large").
- **Recommendation: (a)**, and update D02 L2. Photos beat words and utensils (B); words alone were "highly subjective" (Gibson 2016). Test (a) against (b) once live.

**Q4. When someone says only "ciorbă de burtă", should Nouri assume bread?** Bread is the add-on people forget most, and two slices are about 180 kcal, as much as a smaller bowl of soup. Nobody has measured how often Romanians eat bread with ciorbă (L2 U9).
- (a) Assume 1 slice, shown as a pre-selected chip that can be changed.
- (b) Assume none.
- (c) Ask once, the first time the person logs a soup, then remember.
- **Recommendation: (c), falling back to (a)** if they skip. One question, asked once, then it becomes their usual.

**Q5. How often should Nouri check that "my usual" is still right?**
- (a) Every 4th reuse, one tap "Still the same?" (D02 L4).
- (b) Never: the person edits when they want.
- (c) Only when something suggests a change (e.g. a different setting or a photo that looks different).
- **Recommendation: (a)**, counted inside the one-question budget and skipped on rough days. With (b) the usual can drift without anyone noticing (L1 open question 2).

**Q6. How many questions, and when?**
- (a) At most one per meal, only when it changes energy by about 75 kcal or more (50 for people with an energy goal and numbers on), or touches their safety rules. Never energy questions with numbers off or on rough days.
- (b) Never ask; always use defaults and let people edit.
- (c) Always ask size for mixed dishes.
- **Recommendation: (a)**, with 50/75/100 kcal tested later. (b) would miss allergens and salt for people who need them. (c) adds the effort that drives drop-out (B02 P1).

**Q7. Restaurant menus: how should Nouri use the calories printed on the menu?**
- (a) Use the menu's grams and listed ingredients; compute calories from Nouri's own recipe. Show the menu's figure only as a separate "the menu says …" line, numbers-on only.
- (b) Use the menu's calories as Nouri's number.
- (c) Ignore menus.
- **Recommendation: (a).** Menu figures are calculated by software and portions are not always as stated [unverified]. 0005 requires the engine to own every number. Menus stay user input only: no scraping, nothing from delivery platforms (L4).

**Q8. May Nouri use Finland's Fineli database as a second source after CIQUAL, before USDA?** 0006 names only CIQUAL and USDA.
- (a) Yes, amend 0006 (CC BY 4.0 [unverified], attribution needed).
- (b) No, keep CIQUAL then USDA.
- **Recommendation: (a), after confirming the licence on the Fineli site.** European foods fit Romania better than US ones, which is the same reason CIQUAL was chosen.

**Q9. When someone logs a dish Nouri does not know, may that dish name ever leave the phone to improve the library?**
- (a) Never. Unknown dishes stay on the phone; the library grows only from your own and the reviewer's lists.
- (b) Opt-in only: with the person's consent, send just the dish name text (no person, no time, no health data) to a review queue.
- **Recommendation: (a) for now**, (b) only after 0005/0009 decide hosting and consent. The rest of this design works fully offline.

**Q10. May Nouri contact EFSA or the Romanian survey team (CARF) to ask for Romanian portion data?** Romania ran an EU Menu survey (CARF, 2015–2020, 740 adults plus other groups, two 24-hour recalls; Neagu 2020, DOI 10.2903/sp.efsa.2020.EN-1923 [unverified details, extract]). It is the only source of real Romanian portion sizes.
- (a) Yes, a short email asking whether the data are public or can be shared, and under what terms.
- (b) No, only check EFSA's public database.
- **Recommendation: (a)**, after (b) shows the data are not already public. No personal data is involved. This needs your approval because it contacts outside people.

**Q11. Is the starting list of ~40 dishes right?** (L3 D8: ciorbe of burtă, perișoare, văcuță, legume, fasole, pui a la grec, pește, borș de miel; supă de găluște; sarmale in cabbage and vine leaves, and fast-day; mămăligă, also with brânză and smântână; tochitură; tocăniță; ostropel; varză călită; fasole bătută and iahnie; fasole cu ciolan; musaca; mici; chiftele; șnițel; piure; cartofi prăjiți; salată de boeuf; zacuscă; pilaf; papanași; clătite; cozonac; plăcintă; salată de vinete; pizza; paste.)
- **Recommendation:** accept it as a start, and add what your household eats most often. The first 20 to build should be the ones with the biggest size and recipe swings: ciorbe, sarmale, mămăligă, tochitură, fasole, salată de boeuf, plăcintă, pizza, paste.

---

## 7. Unverified and open

1. **Romanian data:** no Romanian food photo atlas; no measurement of Romanian home bowls, *polonic* sizes or sarmale counts; no study of portion or recipe error for any Romanian dish (L1 U1, U9; L3 U10). Every default in section 2 step 3 is a design guess.
2. **ANPC Order 201/2022** (net quantity, the 20 g ingredient rule, the nutrition content, dates, enforcement): search extracts only; official text not opened (L3 U2; L4).
3. **CARF survey** details and whether its data are in EFSA's public database (L3 U5).
4. **EuroFIR recipe method** wording and the 2009 paper's venue and DOI (L2 U1; L3 [S2]).
5. **CIQUAL licence:** the Etalab 2.0 statement is secondary (0006 still records it as unconfirmed). The CIQUAL file was analysed from the Open Food Facts mirror, not compared byte-for-byte with ANSES (L3 U1).
6. **Restaurant uplift** (+19%, SD 271 kcal) is US data (L2 U8).
7. **All thresholds** (50/75 kcal; 400 mg sodium; 300 mg potassium; 15 g carbohydrate) are app choices that need the planned experiment and clinician review (L2 U11).
8. **Bread with ciorbă** is a cultural assumption (L2 U9).
9. **Gravellier 2026** is a preprint. Most papers in L1 and L2 were read as abstracts only.
10. **Fineli licence** (CC BY 4.0) is from an extract.
11. **Burden estimates** (taps, seconds) are design reasoning, not measurements.

## 8. Key references (full lists in L1, L2, L3)

- Amoutzopoulos B, et al. Nutr Rev 2020. PMID 31999347. DOI 10.1093/nutrit/nuz107.
- Nelson M, et al. Br J Nutr 1994. PMID 7826990. DOI 10.1079/bjn19940069.
- Gibson AA, et al. J Nutr Sci 2016. PMID 27547392. DOI 10.1017/jns.2016.22.
- Bucher T, et al. Int J Behav Nutr Phys Act 2017. PMID 28899402. DOI 10.1186/s12966-017-0583-y.
- Vilela S, et al. Public Health Nutr 2018. PMID 29388532. DOI 10.1017/S1368980017004153.
- Naska A, et al. Public Health Nutr 2016. PMID 26917048. DOI 10.1017/S1368980016000227.
- Nikolić M, et al. Front Nutr 2018. PMID 30271776. DOI 10.3389/fnut.2018.00078.
- Biltoft-Jensen A, et al. J Hum Nutr Diet 2018. PMID 28656744. DOI 10.1111/jhn.12490.
- Trolle E, et al. Br J Nutr 2013. PMID 23803561. DOI 10.1017/S0007114513001694.
- Ong et al. Front Nutr 2026. PMID 42827631. DOI 10.3389/fnut.2026.1930409.
- Nurmanova et al. J Nutr 2026. PMID 42269935. DOI 10.1016/j.tjnut.2026.101658.
- Fridolfsson J, et al. Curr Dev Nutr 2025. PMID 41081011. DOI 10.1016/j.cdnut.2025.107556.
- Gravellier et al. medRxiv 2026 (preprint). PMID 42996283. DOI 10.64898/2026.10.21.26365949.
- Rodríguez-Jiménez et al. Nutrients 2025. PMID 41305663. DOI 10.3390/nu17223613.
- Isobe et al. Nutrients 2026. PMID 41901141. DOI 10.3390/nu18060966.
- Yan R, et al. (DietAI24). Commun Med 2025. PMID 41193610. DOI 10.1038/s43856-025-01159-0.
- Urban LE, et al. JAMA Intern Med 2013. PMID 23700076. DOI 10.1001/jamainternmed.2013.6163.
- Simpson E, et al. (Intake24). Nutrients 2017. PMID 28208763. DOI 10.3390/nu9020118.
- Foster E, et al. (Intake24 DLW). J Nutr Sci 2019. PMID 31501691. DOI 10.1017/jns.2019.20.
- Evans K, et al. (Foodbook24). J Nutr Sci 2017. PMID 29152250. DOI 10.1017/jns.2017.49.
- D'Addezio L, et al. Nutrients 2024. PMID 38613101. DOI 10.3390/nu16071065.
- Chiplonkar SA, Agte VV. Asia Pac J Clin Nutr 2007. PMID 17468077.
- Gurinović M, et al. Food Chem 2016. PMID 26433284. DOI 10.1016/j.foodchem.2015.01.107.
- van der Bles AM, et al. PNAS 2020. PMID 32205438. DOI 10.1073/pnas.1913678117.
- ANSES. Ciqual 2025. DOI 10.57745/RDMHWY.
- Neagu et al. (CARF). EFSA Supporting Publications 2020. DOI 10.2903/sp.efsa.2020.EN-1923 [details from extract].
- EFSA FoodEx2 / data standardisation: https://www.efsa.europa.eu/en/data/data-standardisation
- Regulation (EU) No 1169/2011, Art. 44: https://eur-lex.europa.eu/eli/reg/2011/1169/oj ; ANPC Order 201/2022: https://legislatie.just.ro/Public/DetaliiDocument/259513 (not opened).

---

## Daniel's direction (2026-12-16): solve portion size with photos
Daniel wants a feature where you photograph your plate and Nouri works out the size. That replaces most of the kitchen work.

What the evidence (l1 §1.3) says this can and cannot do:
- **From a photo alone, AI is about 36% off** on weight and energy on standard photos, and 52–90% off on real-world photos (preprint). It underestimates big portions, and soups are worst because the bowl's depth hides the volume. Fat (oil, smântână) is among the least reliable things to estimate from an image.
- **A photo plus the dish name is clearly better** than either alone [19, 20]. In the one head-to-head study, a person choosing from a photo series beat the AI [15].

Proposed design (for Daniel to confirm):
1. **Photo logging is a core feature.** The photo plus the spoken or typed dish name goes to the model. The model names the dish and estimates the size class, and the engine computes the numbers as a range (0005).
2. **One-time calibration of your own dishware** replaces the 20-dish kitchen work. Once, you photograph your usual bowls and plates and enter how much each holds. A measuring jug and water take about 2 minutes per item. After that, Nouri only judges "which of my bowls, and how full", which is far easier than absolute volume. At restaurants, it falls back to the menu's grams (ANPC Order 201/2022) or to typical sizes.
3. **A one-tap correction** ("less / about right / more") follows the photo estimate, only when the size matters (the one-question budget).
4. **Validation still needed:** a small check against weighed portions at home, about 10 meals, before trusting the estimates. The design was synthesised from the evidence; no study has tested dishware calibration.

### Daniel's decision (2026-12-16): propose, confirm, learn
Daniel prefers a simpler flow, with no bowl calibration and no weighing required:
1. **The user takes a photo** (optionally saying what it is). **Nouri shows its guess**: the dish, the version and the size.
2. **The user accepts or corrects it** (a different dish, or more or less), in one or two taps.
3. **Nouri learns from every confirmation and correction** and gets better for that person over time: their usual dishes, versions, portion sizes and their correction pattern (for example "this person always says *more* on soups"). This is per-user adaptation, stored on the device and in their own synced data, with deterministic rules owned by the engine (0005). It is **not** training an AI model on the user's data.

Kept from the evidence, as options and not requirements: dishware setup and a few weighed meals stay available as an optional "improve accuracy" step. Known limit (recorded, not hidden): corrections teach Nouri the person's own *perception* of size, and people also underestimate big portions (l1 §1.1). So ranges stay wide for big portions, and the optional weigh-in is the only way to correct that bias.

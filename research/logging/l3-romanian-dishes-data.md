# L3. Romanian dishes: what data exists, typical portions, menu grams, and how to build a dish library for logging

For Daniel. Written 2026-12-16 in answer to the "ciorbă de burtă" problem (portion varies; the dish itself varies).

**Scope.** (1) What CIQUAL, USDA and other European food composition databases contain for Romanian and regional mixed dishes. (2) Romanian food composition tables or dish lists (INSP, universities, old state recipe books) and Romania's part in EFSA EU Menu. (3) Typical Romanian portions: home, canteen, restaurant (ciorbă bowl, sarmale count, mămăligă). (4) Restaurant menu grams (*gramaje*): the legal basis, and whether they are a usable signal. (5) A proposal for a Romanian dish library for logging, with sources and licences.

**Builds on, does not repeat:** `research/logging/l1-portion-size.md` (cited **L1**: portion-estimation error, picture series, variants vs size, ranges, rules P1–P13). `research/behaviour/02-low-burden-capture.md` (**B02**: logging burden drives drop-out; coverage beats precision). `research/decision-audit/food-medicine-data.md` (**FA**: CIQUAL 2025 licence, no open Romanian table, Fineli, Frida, Bulgaria). `research/recipes/` (**R**: no open gram-based Romanian recipe set; Wikidata CC0 as dish checklist; database right). Decisions 0004 (YAML knowledge files, CI-checked), 0005 (engine owns every number), 0006 (CIQUAL + gaps; Romanian dishes built from ingredients), 0008 (recipes in-house, tagged, checked), 0012 (no guilt). Restaurant data collection methods are in a sibling file, `l4-restaurant-data.md`; this file covers only the legal basis of menu grams and whether they are a usable signal.

**Method and access limits.** On 2026-12-16: PubMed (MCP); web search (standard and extended); the CIQUAL 2025 English table, downloaded from the Open Food Facts server repository mirror on GitHub (`openfoodfacts/openfoodfacts-server`, file `external-data/ciqual/ciqual/CIQUAL2025_ENG_2025_11_03.csv`, 3,484 foods) and analysed locally. **Blocked in this session** (proxy or DNS): legislatie.just.ro, anpc.ro, infocons.ro, efsa.onlinelibrary.wiley.com (HTTP 403), api.nal.usda.gov, fineli.fi, all Romanian restaurant sites, dspbihor.gov.ro. Everything that rests on those hosts comes from **search-engine extracts** and is marked *(extract)*. It is not a verified primary read. No personal data was sent anywhere; queries were generic.

**Grades** (same scheme as `research/README.md` and L1): **A** = official source read directly, guideline, or consistent meta-analyses. **B** = several consistent studies or an official source seen only in part. **C** = a single study, search extract, secondary commentary, a few examples, or a Nouri design choice.

---

## Summary (the seven things that matter)

1. **No open food composition table for Romanian dishes exists.** CIQUAL 2025 has 407 "starters and dishes" (176 dishes, 50 soups), almost all French and mostly prepacked. It has a few that are close to Romanian ones ("Stuffed cabbage, prepacked" 94.9 kcal/100 g; "Vine leaf stuffed with rice" 150; "Moussaka" 147; beef tripe raw 81.5; cooked polenta 76.1). It has **no ciorbă, no sour soups, no Romanian sarmale, no mămăligă in its firm form** (own analysis of the file, **A** for what the file contains). USDA FNDDS has US mixed dishes; Romanian items were not verified (host blocked). The closest regional table, the Serbian EuroFIR-standard database, has "1046 foods and 129 traditional/common Serbian composite dishes" [S1], but no open licence was found. **Conclusion: Nouri must compute Romanian dishes from its own recipes and ingredient data, as 0006 already says.**
2. **Romanian official composition tables are old, print-only and unlicensed.** What exists online is course material, hospital and prison annexes, and a communist-era state recipe book (*Rețetar general de preparate culinare*, about 2,011 recipes with grams per portion) *(extract)*. None is a usable, licensed data source. INSP publishes no table (repeat of FA F8, still negative). **B** (consistent negative searches; no record proves absence).
3. **Romania did run an EFSA EU Menu survey (CARF, 2015–2020)**: two 24-h recalls, 740 adults aged 18–64 plus adolescents, the elderly, pregnant women and vegetarians, with the GloboDiet picture book for portions [E1] *(extract; report page blocked)*. Its recipes and portion data are not public as files. It is the best future source of **real Romanian portion distributions**, through EFSA or the study team. **B** for the survey's existence and method; status in EFSA's public database unconfirmed.
4. **Restaurant menus must show net quantity per dish, by national order, not EU law.** EU Regulation 1169/2011 makes only allergens mandatory for non-prepacked food and lets member states add more (Art. 44) [L1169]. Romania did so with **ANPC Order 201/2022** (19 April 2022, amended by Order 779/2022, applicable from 15 March 2023 *(extract)*): name, **net quantity** and price on the menu; ingredients over 20 g with their quantities; energy and nutrients, typically per 100 g [L201] *(extracts; official text blocked)*. ANPC says the quantity should be the **net quantity that reaches the plate, not the raw recipe quantity**, and that this is a common mistake [L201c] *(extract)*. **B** for the legal basis; **C** for how well it is followed.
5. **Menu grams are a useful but noisy signal.** A handful of menus seen in search extracts list ciorbă de burtă at **400 ml, 400 g or 450 g**, sometimes as a recipe breakdown ("100 g burtă, 300 ml apă, 30 g smântână"), sarmale as **4 or 5 pieces** or **200–300 g**, mămăligă **150–350 g**, smântână **30–50 g** [M1–M5] *(extracts)*. So menus mix volume, net weight and raw recipe weights, and include or exclude add-ons. Use them as **portion anchors** for restaurant variants, not as truth. **C.**
6. **Home and canteen portions in Romania are not measured anywhere we could find.** Old canteen norms give grams per portion (e.g. mămăligă simplă: 1 kg cornmeal for 10 portions, i.e. **100 g cornmeal per portion**, recipe no. 1204 *(extract)*), and school-meal rules require recording "quantity per portion" (HG 1171/2025 *(extract)*). No study measured what Romanians actually put in their bowl at home. **C**; listed as the top data gap.
7. **The dish library should be the recipe files themselves.** Each recipe (0008) becomes loggable by adding: a dish ID and RO/EN names and synonyms; a small set of **variants** (home / restaurant / canteen; with or without liaison or smântână); **add-ons** logged separately (smântână, bread, ardei iute, mujdei, mămăligă on the side); a **portion model** per context (smaller / usual / bigger in grams or ml, with low/likely/high); a **yield factor** (raw to cooked weight); and **sources per field**. The engine computes nutrients from CIQUAL (Etalab 2.0 per FA, secondary; 0006 still records the licence as unconfirmed) plus gap sources, using the EuroFIR recipe procedure (yield at recipe level, retention at ingredient level) [S2]. **C** for the design; **B** for the EuroFIR method.

**Bottom line for "am mâncat o ciorbă de burtă".** Nouri cannot look this up in any table. It computes it: the in-house recipe for *ciorbă de burtă* (home and restaurant variants, written from several independent sources' ideas, in grams) × CIQUAL ingredient values × a yield factor, giving per-100 g values. Then the portion model (home bowl vs restaurant bowl, anchored on menu grams such as 400–450 g) and the add-ons (smântână 0/30/50 g; bread 0/1/2 slices) produce a low/likely/high range. The swing from add-ons alone is large: 50 g of 12–25% smântână is about 80–95 kcal and two 35 g slices of white bread about 180 kcal, from CIQUAL values (codes 19431/19430 at 162–189 kcal/100 g; 7002 "Bread, French bread, with yeast", i.e. baguette, used as a white-bread proxy, at 261 kcal/100 g). That is the same order as the soup itself, which is why add-ons are separate one-tap chips (L1 P2, P5).

---

## 1. Findings

### 1.1 What CIQUAL 2025 contains for Romanian and regional dishes

Own analysis of the CIQUAL 2025 English table (3,484 foods; Open Food Facts mirror of the ANSES file, dated 2025-11-03). **A** for counts and values (the file itself), subject to the mirror matching ANSES's release (see Unverified 1).

| Group | Count | Notes |
|---|---|---|
| All foods | 3,484 | Matches FA's "3,484 foods" |
| Starters and dishes | 407 | 176 dishes, 67 sandwiches, 50 soups, 49 pizzas/crêpes/pies, 39 mixed salads, 26 savoury pastries |
| …of which prepacked, canned or dehydrated | 296 of 407 | Industrial French products, not home cooking |
| …of which "home-made" or "homemade" | 22 (+1 "home-prepared from kit") | Mostly French, Mediterranean or North African (paëlla, osso buco, molokhia, brick pastry, baguette sandwiches). *Verification fix: was 23 and listed chorba frik, which is not labelled home-made in the file.* |

**Closest items to Romanian dishes** (energy, kcal per 100 g, EU 1169/2011 factors):

| Romanian dish | Nearest CIQUAL item (code) | kcal/100 g | Fit |
|---|---|---|---|
| Sarmale | Stuffed cabbage, prepacked (25106) | 94.9 | Poor: French *chou farci*, prepacked; no sauerkraut leaves, different meat/rice ratio |
| Sarmale în foi de viță | Vine leaf stuffed with rice or dolmas, drained, prepacked (25217) | 150 | Partial: rice-only, oily Greek style |
| Musaca | Moussaka, prepacked (25123) | 147 | Partial: Greek aubergine version; Romanian musaca is often potato-based |
| Ciorbă de burtă | none. Beef tripe raw (40502), 81.5; Caen-style tripe, prepacked (8601), 120 | — | No soup; tripe ingredient is usable |
| Any ciorbă / borș-soured soup | none. "Soup (average)" (25969), 39.5; "Soup, chorba frik, with meat and frik" (25915), 62.9 | — | No sour soups; chorba frik is Algerian |
| Mămăligă | Polenta or maize/corn semolina, cooked, no added salt (9615), 76.1 | 76.1 | **Poor for firm mămăligă.** 76 kcal/100 g implies a soft, watery polenta. Firm mămăligă has less water and more energy per gram. CIQUAL lists it at 79.9 g water/100 g. Compute from cornmeal + water + yield instead: 9545 "Maize/corn flour" (362 kcal/100 g) or, closer to *mălai*, 9614 "Polenta or maize/corn semolina, pre-cooked, raw" (350 kcal/100 g) |
| Varză călită / cu carne | Sauerkraut, seasoned and cooked with bacon bits (25220), 75.5; with garnish (25003), 109 | — | Partial (Alsatian choucroute) |
| Fasole bătută / iahnie | White bean stew, canned (25002), 129 | — | Partial |
| Smântână | Cream, 12–25% fat, light, thick, refrigerated (19431), 162; semi-thick UHT (19430), 189 | — | Good proxy for 12–20% smântână; check Romanian 25–30% products against Open Food Facts labels |
| Telemea | Feta-type cheese, cow's milk (12060), 273 | — | Reasonable proxy; salt differs |

**What this means.** CIQUAL is the right **ingredient** base (FA, 0006) but cannot supply Romanian **dish** values. Using "Stuffed cabbage, prepacked" for sarmale, or "polenta, cooked" for mămăligă, would put a wrong number in the engine. **A** (data) / **C** (judgement of fit).

### 1.2 USDA, other EU and regional databases

| Source | Romanian / regional dishes | Licence | Grade | Ref |
|---|---|---|---|---|
| **USDA FNDDS** (Survey foods, with portion weights) | US mixed dishes with standard portions ("1 cup", "1 roll"). Whether it has stuffed cabbage, tripe soup or polenta entries was **not verified** (FDC host blocked; search found no FNDDS record) | CC0 1.0 (0006, verified earlier) | C (unverified for dishes) | [U1] |
| **Serbian FCDB** (Belgrade, CAPNUTRA, EuroFIR standards) | "upgraded Serbian FCDB with 1046 foods and 129 traditional/common Serbian composite dishes"; indexed with LanguaL and coded with EFSA FoodEx2; extended with other Balkan countries' data (Balkan Food Platform) | No open licence found | B (peer-reviewed description) | [S1] |
| **Balkan food atlas** (same group) | 135 foods, 3–4 portion sizes each, with regional recipes | Licence not checked | B | L1 [10] |
| **Bulgaria NCPHA** database (2021 PDF) | Regionally closest; content not opened | Unknown | C | FA §7 |
| **Fineli** (Finland), **Frida** (Denmark) | Nordic dishes, no Romanian ones expected. Fineli CC BY 4.0 (extract); Frida licence unconfirmed | see FA | C | FA §7 |
| **EFSA** food composition dashboard | Dashboard only, no download; Romania not included | n/a | B | FA F8 |
| **Open Food Facts** | Romanian **packaged** ready meals (sarmale in jars, ciorbă in pouches, zacuscă) with label values | ODbL (share-alike for the database) | B | 0006 |

**Plain reading.** The only place with ready-made values for Romanian-style dishes is packaged ready meals on Open Food Facts. These are useful as a sanity check ("does our computed sarmale per 100 g land near what the jars say?") but must not be copied into Nouri's own file (ODbL share-alike, 0006). **C.**

### 1.3 Romanian composition tables and dish lists

- **INSP / Ministry of Health:** no published food composition table or dish table found (repeat search; consistent with FA F8 and R a-15). **B** (negative).
- **Legacy tables online:** a "TABEL cu compunerea şi valoarea calorică a alimentelor (la 100 grame produs comestibil)" annexed to the 2018 prison food-allowance norms (*Normele de acordare a drepturilor de hrană … administrației penitenciare*, published in Monitorul Oficial; lege5.ro mirror) [T1]; a UMF Craiova pharmacy course on food composition [T2]; hospital and personal copies of "tables of composition" without authors or dates [T3]. These are **ingredient** tables (protein, fat, carbohydrate, kcal), copied between documents, with unknown original sources. **C.**
- **Method in Romanian teaching:** the course material states that a dish's value is computed from "reţeta de fabricaţie, pierderile procentuale de materii prime rezultate prin prelucrare" and the composition of each raw material [T2] *(extract)*. That is the same recipe-calculation method EuroFIR harmonised [S2]. **C** (agreement with **B** method).
- **Rețetar general de preparate culinare** (communist-era state catering recipe book): "cuprindea 2011 rețete", with grams per portion; "Mămăliga simplă poartă numărul 1204, are un kilogram de mălai la zece porții" [T4] *(extract from a secondary site; the book was not seen)*. This is the closest thing to a national canteen portion standard. Copyright status unknown (state publication, probably 1970s–80s; authors and date not confirmed). Use, if at all, only as **facts** (grams per portion), never by copying text (R b). **C.**
- **Dish lists:** Wikidata (CC0) remains the open checklist of real Romanian dishes and RO/EN names (R README; host blocked here and in R). **B** (licence), unverified count.

### 1.4 Romania in EFSA EU Menu

- **CARF survey** [E1]: "Romanian national food consumption survey for adolescents, adults and elderly", Neagu et al., EFSA Supporting Publications 2020, DOI 10.2903/sp.efsa.2020.EN-1923. Fieldwork 2015–2020; two 24-h recalls on non-consecutive days across two seasons, weekdays and weekends equally; a Food Propensity Questionnaire; 740 adults aged 18–64 plus adolescents, elderly, pregnant women and vegetarians; separate samples of 356 adolescents, 356 elderly, 142 pregnant women and 266 vegetarians (verification extract of the EFSA abstract); 72% participation, 59.6% final response; portions estimated with the **GloboDiet picture book**, using "pictures sets from the Picture Book, representative for usually consumed national foods" *(all from search extracts; the Wiley page returned 403)*. **B** for the facts (EFSA publication), quotes unverified.
- **Database status:** the report says the data "will be included" in EFSA's Comprehensive European Food Consumption Database; EFSA's December 2024 update listed other countries *(extract)*. Whether Romanian CARF data are now public in EFSA's database is **unconfirmed**. EFSA plans the next EU Menu round from 2027 (L1 §1.2, fetched). **B.**
- **Use for Nouri:** EFSA's public database gives consumption **statistics** by FoodEx2 category (e.g. mean grams per eating occasion), not recipes. If Romanian data are there, they give the first real **Romanian portion distributions** for soups, mămăligă and so on. EFSA data terms were not checked. **C.**
- **Earlier pilot:** DIETA PILOT 2012 (children; Dunărea de Jos University of Galați), see L1 §1.2 and Unverified there.

### 1.5 Typical Romanian portions

**Restaurant (menus seen in search extracts, 2023–2026; a convenience sample, not a survey).**

| Dish | Menu portion seen | Source |
|---|---|---|
| Ciorbă de burtă | 450 g, "cu burtă de vită, smântână și ardei iute" | Restaurant Belgrad, daily menu [M1] *(extract)* |
| Ciorbă de burtă | 400 ml | Restaurant Pronto [M2] *(extract)* |
| Ciorbă de burtă | recipe-style: 100 g burtă de vită, 300 ml apă, 30 g smântână; ardei iute sold separately | Belvedere Resort menu PDF [M3] *(extract)* |
| Ciorbă de burtă | 400 g | Restaurant Blu, Craiova [M4] *(extract)* |
| Sarmale | 4 pieces + mămăligă + smântână, weights per component | [M1] *(extract)* |
| Sarmale | 5 pieces with mămăliguță | Casa Rustic, Pitești (Wolt) [M5] *(extract)* |
| Sarmale | 200 g sarmale + 200 g mămăliguță | [M3] *(extract)* |
| Sarmale | 300 g sarmale, 150 g mămăligă, 50 g smântână | Bucharest restaurant blog [M6] *(extract)* |
| Mămăligă (side) | 150 g, 200 g, 350 g | [M2], [M6] *(extracts)* |
| Smântână (side) | 30–50 g | [M3], [M6] *(extracts)* |

**Plain reading.** A restaurant ciorbă de burtă is about **400–450 g or ml** in these examples (a "usual" restaurant bowl). Sarmale come as **4–5 pieces** or **200–300 g**, so one sarma is roughly **50–75 g** (derived, **C**). Mămăligă varies by more than 2× (150–350 g). Smântână is 30–50 g when listed. Whether ardei iute, bread and smântână are inside the stated grams differs by menu. **C** (few examples, extracts).

**Canteen and institutional.**
- Communist-era canteen norm: mămăligă simplă **100 g cornmeal per portion** [T4] *(extract)*. Cooked weight depends on the water ratio and is not stated; with a firm 1:3 to 1:4 cornmeal-to-water ratio and some evaporation, roughly 300–450 g cooked (own estimate, **C**, to be replaced by a measured yield).
- School meals: HG 1171/2025 (programme "Masă sănătoasă") requires schools to record food consumed, "including the quantity per portion" *(extract)*; INSP supplied menu suggestions (e.g. ciorbă de legume) *(extract)*. Ministry of Health Order 541/2025 (MO 179, 28 Feb 2025) sets energy and nutrient needs by age for school food, replacing a 2008 order *(extracts disagree whether 1563/2008 or 651/2008 is the one replaced)*. An older order (1563/2008) reportedly contains gram-based portion tables by age, with "one cup = 100 ml" *(extract)*. A catering guide cites Order 1456/2020 for showing portion weight on school menus *(extract)*. None of these texts was read. **C.**
- Prisons, hospitals, army: allowance norms are in grams of **ingredients per person per day**, not dish portions [T1]. Not useful for logging. **C.**

**Home.** No Romanian data found on bowl volumes, ladle (*polonic*) sizes, number of sarmale eaten, or mămăligă slices. Romanian soup plates and bowls are commonly said to hold 300–500 ml, and a nutrition guide uses a **300 g bowl** as a reference ciorbă serving (55–130 kcal/100 g, i.e. about 170–380 kcal) [M7] *(extract; a consumer guide, not data)*. A nutrition article suggests 3–4 sarmale as "a proper portion" [M8] *(advice, not data)*. **C**; this is the largest gap. CARF (§1.4) or Nouri's own photo-validation step (L1 P11) are the only ways to close it.

### 1.6 Menu grams: legal basis and whether they are a usable signal

**EU level.** Regulation (EU) No 1169/2011, Art. 44: for food offered without pre-packaging (including restaurants), only the allergen particulars of Art. 9(1)(c) are mandatory EU-wide; other particulars are not mandatory "unless Member States adopt national measures" requiring some or all of them [L1169]. **B** for the rule (official EU law, but the text was not re-opened: EUR-Lex returned no page in this session either; the verifier's knowledge of Art. 44(1)(a)–(b) agrees with this summary; see Unverified). *Verification fix: was A, which the file's own scheme reserves for sources read directly.*

**Romania.** ANPC **Order no. 201 of 19 April 2022** "privind furnizarea de informații la comercializarea produselor finite/mâncărurilor furnizate de unitățile de restaurație colective" [L201]. What extracts and commentary agree on *(none read in the official text; legislatie.just.ro, anpc.ro and infocons.ro blocked)*:
- **Scope:** restaurants, bars, cafés, fast food, canteens, catering, pastry shops, terraces, event venues [L201a].
- **Menu content:** product name, **net quantity** and price; a summary menu is allowed if the full version is available (e.g. by QR code) [L201b].
- **Ingredients:** type and quantity of ingredients above a share of **20 g** in the dish; smaller ones may be listed without quantity; allergens and additives in the extended menu [L201a, L201c].
- **Nutrition:** energy (kJ, kcal), fat, saturated fat, carbohydrate, sugars, protein, salt; commonly given **per 100 g/ml** of the finished product [L201b, L201d].
- **Raw vs cooked:** ANPC's president said the common mistake is giving the quantity of ingredients "din rețetă" rather than the **net quantity that reaches the plate**, because meat, vegetables and especially cereals change weight in cooking [L201c] *(extract from horeca.ro)*.
- **Dates:** amended by Order 779 of 29 Nov 2022 (MO 1182 of 9 Dec 2022); the menu obligations apply from **15 March 2023** (originally 20 Dec 2022) [L201a]. Sanctions: one commentary says the order itself sets none (enforcement would rest on the general consumer law) *(extract)*.
- **Older basis:** before 2022, Romanian menus already commonly showed grams. Search extracts point to tourism classification rules (Order 65/2013, chapter on consumer information) and HG 843/1999 (types of catering units), but neither text was read and no extract confirmed a gram requirement in them. **C.**

**Is it a usable signal?**

| Question | Answer | Grade |
|---|---|---|
| Is there a legal duty to show portion quantity? | Yes, net quantity per dish under ANPC Order 201/2022 (national measure under EU 1169/2011 Art. 44) | B (extracts agree; official text not read) |
| Do menus follow it? | Most menus seen show grams or ml; some show recipe breakdowns or raw weights instead of net plate weight; whether add-ons are included varies | C |
| Are menu nutrition values reliable? | Unknown. They are calculated by restaurants or menu consultants (several commercial tools exist), not measured; no audit data found. US measured restaurant meals ran 19% above database values with SD 271 kcal (L1 [24]) | C (transfer from US) |
| Best use for Nouri | (a) **Portion anchor:** the stated grams/ml set the restaurant variant's "usual" portion. (b) **Composition hint:** the ingredients over 20 g (e.g. "burtă 100 g, smântână 30 g") pick the variant and add-ons. (c) **Never** take the menu's kcal as truth; compute from Nouri's own recipe scaled to the menu grams (0006 open follow-up), and show the menu value at most as a cross-check | C |
| Can Nouri collect menus at scale? | Not by scraping (site terms, EU database right; 0006). Legitimate routes are in l4. A user can photograph or paste a menu line for their own meal; that is the user's own input | C (legal reasoning, see R b and l4) |

### 1.7 How dish values are built elsewhere (method)

- **EuroFIR recipe calculation** (Reinivuo, Bell, Ovaskainen, J Food Compos Anal 2009, "Harmonisation of recipe calculation procedures in European food composition databases") [S2]: the most common approach, chosen as the EuroFIR procedure, applies a **yield factor for weight at the recipe level** and **retention factors for nutrients at the ingredient level** *(abstract via extract; EuroFIR guideline PDF listed but not opened)*. **B.**
- **Generic recipes, median per 100 g**: a multi-country trial compiled "generic recipes for mixed dishes consumed by the study population … followed by calculation of a median recipe per 100 g", with "nutrient retention and yield factors after cooking" (Lander et al. 2017, Food Nutr Res, PMID 28469549, DOI 10.1080/16546628.2017.1311185) [S3]. **C** (one study, in rural pregnant women in four low- and middle-income countries, so only the method transfers; the method is standard).
- **Serbian FCDB** [S1]: composite dishes coded with FoodEx2 and LanguaL. Coding Nouri's dishes with FoodEx2 would let them be compared later with EFSA consumption data (CARF). **C.**

### 1.8 Licences of usable sources

| Source | Use in the dish library | Licence / terms | Status |
|---|---|---|---|
| CIQUAL 2025 (ANSES) | Ingredient nutrients (base) | Etalab Licence Ouverte 2.0, attribution (FA F2, secondary) | Use; cite ANSES + DOI 10.57745/RDMHWY |
| Fineli (THL) | Gap nutrients | CC BY 4.0 (FA, extract) | Use after check |
| USDA FDC / FNDDS | Gap nutrients; US portion weights as a last resort | CC0 1.0 (0006) | Use; never US fortified grains for RO foods |
| Open Food Facts | Packaged products; cross-check of ready-meal dishes | ODbL + DbCL | Live lookup only; do not copy into own file (0006) |
| Wikidata | Dish checklist, RO/EN names, synonyms | CC0 | Use |
| Serbian FCDB, Balkan atlas | Cross-check only | No open licence found | Ask before any use |
| CARF / EFSA consumption data | Romanian portion distributions | EFSA terms not checked | Check; ask EFSA / study team |
| Rețetar general (state recipe book) | Canteen grams per portion as facts | Unknown (state publication) | Facts only, no text; library check |
| Restaurant menus | Portion anchors and variant hints | Each menu is the restaurant's content; collection of many = database right risk | Only via l4 routes or user's own input |
| Romanian legislation (orders, HG) | Legal facts | Official texts are excluded from copyright (Law 8/1996 Art. 9) | Cite freely |

---

## 2. Recommendations

| # | Recommendation | Grade | Basis |
|---|---|---|---|
| D1 | **One file per dish, shared by recipes and logging.** A recipe file (0008) is the dish. Add the logging fields below; do not create a second "dish table". The planner uses the default variant; the logger uses all variants. Needs a small amendment to 0008 (L1 P2 already flagged this). | C | 0004, 0006, 0008; L1 P1–P2 |
| D2 | **Fields to add per dish:** `dish_id`; names RO/EN + synonyms and spellings with and without diacritics ("ciorba de burta", "burtă"); `wikidata` ID; optional FoodEx2 code; `variants` (each a full ingredient list in grams, with `context`: home / restaurant / canteen); `addons` (separate items with their own portions: smântână, bread, ardei iute, mujdei, mămăligă, smântână+yolk liaison); `yield` (raw total → cooked total, g); `portions` per context (smaller / usual / bigger, in g or ml with density, plus low/likely/high); `sources` per field (recipe sources' ideas, menu anchors, CARF, own measurement). | C | §1.5–1.7 |
| D3 | **Compute, never copy, dish nutrients.** The build script computes per-100 g values from ingredients with yield at recipe level and retention at ingredient level (EuroFIR) [S2], using CIQUAL first, then Fineli, then USDA (FA). Do not use CIQUAL's French dish entries ("Stuffed cabbage, prepacked", "Polenta, cooked") for Romanian dishes. | B (method) | §1.1, [S2] |
| D4 | **Measure yields in a kitchen for the top dishes.** Cook each top-20 dish once by the recipe, weigh raw ingredients and the finished pot, and record the yield. Mămăligă, ciorbe and sarmale are where yield moves energy per gram most. A home kitchen scale is enough; record date and method. | C | §1.1 (polenta), §1.5 |
| D5 | **Portion defaults per context.** Start with design defaults, clearly marked `source: design-default`: restaurant ciorbă usual 400 g (range 300–500); home ciorbă usual 300 ml (range 250–450); sarmale usual 4 pieces at ~60 g (range 2–6); mămăligă usual 200 g (range 120–350); smântână usual 30 g (0 / 30 / 60). Replace them with (a) the person's own "usual" (L1 P4), (b) CARF distributions if obtainable, (c) Nouri's own photo-validation data (L1 P11). | C | §1.5; L1 P4, P11 |
| D6 | **Count-based portions where natural.** Sarmale, mici, chiftele, slices of bread or mămăligă, pieces of cozonac: let the person say a number ("4 sarmale"), with a typical weight per piece and its range. Counting is cheaper than choosing a picture and less error-prone for discrete items. | C | L1 §1.1 (geometric/discrete foods do better) |
| D7 | **Menu grams as user input, not scraped data.** When the user says "the menu said 450 g" or photographs the menu line, the engine sets the portion to that amount and, if ingredients over 20 g are listed, picks the variant and add-ons. Treat the stated grams as net plate weight unless the line reads like a recipe (water, raw meat). Never show the menu's kcal as Nouri's number; at most show "the menu says X" as a separate line, and never in hide-numbers mode (0003 part 4). | C | §1.6; 0005; 0003 |
| D8 | **Start with ~40 high-uncertainty dishes.** Ciorbe (burtă, perișoare, de văcuță, de legume, de fasole, de pui a la grec, de pește, borș de miel), supa de găluște, sarmale (varză, viță; post), mămăligă, mămăligă cu brânză și smântână, tochitură, tocăniță, ostropel, varză călită, fasole bătută / iahnie, fasole cu ciolan, musaca, mici, chiftele, șnițel, piure, cartofi prăjiți, salată de boeuf, zacuscă, pilaf, papanași, clătite, cozonac, plăcintă (brânză, mere), salată de vinete, pizza and paste ("restaurant everyday"). This list is an assumption; check it against Daniel's household and CARF top foods if obtainable. | C | R q2 (base dishes); L1 P11 |
| D9 | **CI checks for loggable dishes** (extending 0008's checks): every variant's ingredients exist in the food file; computed per-100 g energy for each variant lies inside a plausibility band (e.g. ciorbe 30–130 kcal/100 g, sarmale 120–250); low ≤ likely ≤ high for every portion; every design-default portion is flagged in a report so it gets replaced; add-ons are never double-counted inside a variant. | C | 0004, 0008 |
| D10 | **Ask CARF's team or EFSA for Romanian portion data**, and check whether EFSA's database already holds it. This is the only route to real Romanian portion distributions without running our own survey. Daniel's approval needed before contacting anyone. | C | §1.4 |
| D12 | **Zero extra taps by default.** Every variant, add-on and portion field has a default (the person's own usual, else the context default), so "am mâncat o ciorbă de burtă" logs in one step; chips are offered, never required, and only for dishes whose add-ons swing energy a lot. In hide-numbers mode the same structure runs silently and the reply is in words. No wording that implies the person under- or mis-reported. *Added by verification: the file's recommendations did not tie back to logging burden or hide-numbers mode.* | B (burden drives drop-out; coverage beats precision) / C (design) | B02 S1; 0003 part 4; 0012 |
| D11 | **Optional cross-check against packaged ready meals** (Open Food Facts, live, no copying): if computed sarmale or ciorbă per 100 g differ from the median of Romanian jarred/pouched products by more than ~40%, the recipe gets a reviewer look. | C | §1.2 |

### Sketch of a dish file (illustrative values, not checked)

```yaml
dish_id: ciorba_de_burta
names: { ro: "Ciorbă de burtă", en: "Romanian tripe soup" }
synonyms: ["ciorba de burta", "burtă", "ciorbă de burtă cu smântână"]
wikidata: Q_TODO            # look up; host blocked in this session
variants:
  - id: home
    context: home
    ingredients_g: { beef_tripe_raw: 500, beef_bones: 800, carrot: 150, ... , sour_cream_20: 200, egg_yolk: 60, garlic: 20, vinegar: 30 }
    yield: { raw_total_g: 4200, cooked_total_g: 3300, source: "kitchen-measured 2027-xx-xx" }
  - id: restaurant
    context: restaurant
    ingredients_g: { ... richer liaison ... }
addons:
  smantana_top: { food: cream_12_25_thick, portions_g: [0, 30, 60] }
  bread:        { food: bread_white, per_piece_g: 35, counts: [0, 1, 2] }
  ardei_iute:   { food: hot_pepper_raw, per_piece_g: 15, counts: [0, 1], energy_relevant: false }
portions:
  home:       { unit: ml, smaller: 250, usual: 300, bigger: 450, source: design-default }
  restaurant: { unit: g,  smaller: 300, usual: 400, bigger: 500, source: "menu anchors M1-M4; design-default" }
sources:
  recipe: ["written in own words from ideas in N independent sources (0008)"]
  nutrients: "computed: CIQUAL 2025 (ANSES, Etalab 2.0) + gap sources, EuroFIR yield/retention"
```

---

## 3. Open questions for Daniel

1. Accept "one file per dish, recipes and logging shared" (D1)? This needs a short amendment to 0008.
2. Approve contacting EFSA or the CARF team about Romanian portion data (D10)?
3. Approve a small kitchen-weighing session for yields of the top 20 dishes (D4), done by you or a helper?
4. Is the starting list in D8 right for your household and target users?

---

## 4. Unverified

1. **CIQUAL mirror identity.** The file analysed is Open Food Facts' copy of the ANSES CIQUAL 2025 English table (dated 2025-11-03). It matches FA's count (3,484) but was not compared byte-for-byte with ANSES's release (ciqual.anses.fr blocked).
2. **ANPC Order 201/2022 text.** All details (net quantity, 20 g rule, per-100 g values, dates, raw-vs-cooked statement, sanctions) come from search extracts of commentary sites and news. The official text (legislatie.just.ro doc 259513 / 179122), Order 779/2022 and ANPC's 2024 good-practice guide were not read. Hosts blocked: legislatie.just.ro, anpc.ro, infocons.ro.
3. **EU 1169/2011 Art. 44 wording** quoted from knowledge of the consolidated text; EUR-Lex not re-opened.
4. **Older legal basis for menu grams** (Order 65/2013, HG 843/1999): not confirmed.
5. **CARF survey details** (sample, response rates, GloboDiet picture book, inclusion in EFSA's database): search extracts only; Wiley page returned 403.
6. **USDA FNDDS** entries for stuffed cabbage, tripe soup or polenta: not checked (FDC blocked).
7. **Rețetar general de preparate culinare**: existence, number of recipes (2,011), recipe 1204 and its grams come from one secondary website; the book, its date, authors and copyright status were not seen.
8. **School-meal and institutional rules** (HG 1171/2025, HG 23/2025, Order 541/2025, Order 1563/2008 portion tables, Order 1456/2020): extracts only, partly conflicting.
9. **Restaurant menu portions** [M1–M6]: search extracts summarising menus; no menu page was opened. Prices and grams may have changed.
10. **Home portions**: no data. Bowl volumes (300–500 ml) and the 3–4 sarmale advice are consumer-guide statements, not measurements.
11. **Serbian FCDB and Balkan atlas licences**: not found.
12. **Wikidata dish count and IDs**: host blocked.
13. **Reliability of menu nutrition values in Romania**: no audit or study found.
14. **Mămăligă cooked yield** (300–450 g per 100 g cornmeal) is an own estimate, to be measured (D4).

---

## 5. References

**Databases and methods**
- [C25] ANSES. Ciqual 2025 French food composition table. DOI 10.57745/RDMHWY. File analysed: Open Food Facts mirror, https://github.com/openfoodfacts/openfoodfacts-server/blob/main/external-data/ciqual/ciqual/CIQUAL2025_ENG_2025_11_03.csv (downloaded 2026-12-16). Codes cited: 25106, 25217, 25123, 40502, 8601, 25969, 25915, 9615, 9545, 25220, 25003, 25002, 19431, 19430, 12060, 7002.
- [S1] Gurinović M, et al. Establishment and advances in the online Serbian food and recipe data base harmonized with EuroFIR standards. Food Chem. 2016;193:30-8. PMID 26433284. DOI 10.1016/j.foodchem.2015.01.107. Quote: "upgraded Serbian FCDB with 1046 foods and 129 traditional/common Serbian composite dishes".
- [S2] Reinivuo H, Bell S, Ovaskainen M-L. Harmonisation of recipe calculation procedures in European food composition databases. Published August 2009 (ETH record lists it as a conference paper from a lecture of 23 Oct 2007; Zenodo record 10058411 lists it as a 2009 journal article; journal believed to be J Food Compos Anal, not confirmed). DOI not confirmed. Record: https://www.research-collection.ethz.ch/handle/20.500.11850/17834 ; EuroFIR guideline: https://www.eurofir.org/wp-admin/wp-content/uploads/2015/12/EUROFIR-RECIPE-GUIDELINE_FINAL.pdf (not opened). *(extract)*
- [S3] Lander RL, et al. Repeat 24-hour recalls and locally developed food composition databases… Food Nutr Res. 2017;61:1311185. PMID 28469549. DOI 10.1080/16546628.2017.1311185. Quote: "Generic recipes for mixed dishes consumed by the study population were compiled at each site, followed by calculation of a median recipe per 100 g."
- [U1] USDA FoodData Central / FNDDS. https://fdc.nal.usda.gov (not reachable in this session).

**Romanian consumption data**
- [E1] Neagu et al. Romanian national food consumption survey for adolescents, adults and elderly. EFSA Supporting Publications 2020. DOI 10.2903/sp.efsa.2020.EN-1923. https://www.efsa.europa.eu/en/supporting/pub/en-1923 *(extract; page 403)*
- EFSA food consumption data page: https://www.efsa.europa.eu/en/data/food-consumption-data (fetched in L1).

**Romanian tables and canteen norms**
- [T1] Normele de acordare a drepturilor de hrană pentru persoanele private de libertate (2018), annex "TABEL cu compunerea şi valoarea calorică a alimentelor (la 100 grame produs comestibil)". https://lege5.ro/Gratuit/gmydcmjqguyq/ *(extract)*
- [T2] UMF Craiova course, "Compoziţia chimică a produselor alimentare şi valoarea lor nutritivă". https://suportcursonline.umfcv.ro/CursuriOnline/Farmacie/AN%204/CHIMIA%20FACTORILOR%20DE%20MEDIU,%20IGIENA,%20NUTRITIE/Compozitia%20chimca%20a%20produselor%20alimentare.pdf *(extract)*
- [T3] e.g. http://www.spitaltgbujor.ro/docs/tabel_alimente.pdf ; https://www.irinareisler.ro/wp-content/uploads/2009/01/regim_1000_calorii1.pdf *(extracts)*
- [T4] "Mâncarea României" (on the *Rețetar general de preparate culinare*). https://www.retetecomuniste.ro/despre-mancarea-romaniei *(extract)*
- School meals: HG 1171/2025, https://www.infodosar.ro/monitorul-oficial/guvernul/11947-hotarare-1171-2025 ; Order MS 541/2025, https://legeaz.net/monitorul-oficial-179-2025/ordin-ms-541-2025 ; Order 1563/2008, https://legislatie.just.ro/Public/DetaliiDocumentAfis/97359 ; catering guide citing Order 1456/2020, https://nutriadmin.ro/meniul-pentru-scoli-si-gradinite-in-regim-catering/ *(all extracts)*

**Law**
- [L1169] Regulation (EU) No 1169/2011 on the provision of food information to consumers, Art. 9(1)(c), Art. 44. https://eur-lex.europa.eu/eli/reg/2011/1169/oj
- [L201] ANPC Order no. 201 of 19 April 2022. https://legislatie.just.ro/Public/DetaliiDocument/259513 (not reachable); copy: https://infocons.ro/wp-content/uploads/2023/05/ORDIN-nr.-201-din-19-aprilie-2022.pdf (not reachable)
- [L201a] Avocatnet, postponement to spring 2023: https://www.avocatnet.ro/articol_62551 ; Alba24: https://alba24.ro/lista-informatiilor-pe-care-restaurantele-sunt-obligate-sa-le-ofere-clientilor-din-20-decembrie-ce-trebuie-sa-contina-meniurile-954213.html *(extracts)*
- [L201b] InfoCons model menu: https://infocons.ro/model-de-meniu-pentru-respectarea-ordinului-anpc-nr-201-2022-de-informare-transparenta-a-consumatorilor/ *(extract)*
- [L201c] Horeca.ro, "Trei greșeli întâlnite la implementarea meniului": https://www.horeca.ro/food-beverage/trei-greseli-intalnite-la-implementarea-meniului-conform-ordinului-201-al-anpc/ *(extract)*
- [L201d] Nutrimeniu: https://nutrimeniu.ro/ordinul-201-explicat-horeca ; Platestudio (says portion grams not mandatory, conflicting): https://platestudio.ro/blog/model-meniu-restaurant *(extracts)*
- ANPC good-practice guide 2024: https://anpc.ro/wp-content/uploads/2024/04/Ghid-de-bune-practici-alimentatie-publica-versiune-actualizata-2024.pdf (not reachable)
- Law 8/1996 on copyright, Art. 9 (official texts excluded): see research/recipes/b-public-domain-romanian.md.

**Menus and consumer guides (search extracts, not opened)**
- [M1] https://restaurantbelgrad.ro/meniu-zilei.html
- [M2] https://restaurantpronto.ro/menu-v1/
- [M3] https://belvedereresort.ro/wp-content/uploads/2023/06/meniu-belvedere-resort_edited.pdf
- [M4] https://restaurantblu.ro/meniu/
- [M5] https://wolt.com/en/rou/pitesti/restaurant/autoservire-casa-rustic-67dac5137fe08d5f0a8cba06
- [M6] https://terasaflorilor.ro/blog/sarmale-cu-mamaliga-bucuresti
- [M7] https://rodapp.ro/ghiduri/mancarea-romaneasca-si-caloriile/
- [M8] https://stirileprotv.ro/stiri/doctor-de-bine/sarmalele-cel-mai-echilibrat-preparat-al-mesei-de-craciun-care-sunt-recomandarile-nutritionale-pentru-o-portie.html

**Hosts to allow to verify this file:** legislatie.just.ro, anpc.ro, infocons.ro, efsa.onlinelibrary.wiley.com, eur-lex.europa.eu, fdc.nal.usda.gov, ciqual.anses.fr, www.wikidata.org.

---

## Verification

Adversarial check on 2026-12-16 by a second agent. No personal data was sent anywhere; all queries were generic.

**Re-opened.**
- **CIQUAL 2025 file** (same Open Food Facts mirror, downloaded again and analysed locally): 3,484 foods; 407 "starters and dishes" (176 dishes, 67 sandwiches, 50 soups, 49 pizzas/crêpes/pies, 39 mixed salads, 26 savoury pastries); 296 with prepacked/canned/dehydrated in the name. All 16 cited codes and kcal values match exactly (25106 94.9; 25217 150; 25123 147; 40502 81.5; 8601 120; 25969 39.5; 25915 62.9; 9615 76.1; 9545 362; 25220 75.5; 25003 109; 25002 129; 19431 162; 19430 189; 12060 273; 7002 261). No item contains "ciorb", "sarma", "mamalig" or "borsch". Arithmetic of the add-on swing checked (50 g × 1.62–1.89 = 81–95 kcal; 70 g × 2.61 = 183 kcal).
- **[S1]** PMID 26433284 / DOI 10.1016/j.foodchem.2015.01.107: title, journal, year and the quote "upgraded Serbian FCDB with 1046 foods and 129 traditional/common Serbian composite dishes" are verbatim in the abstract (PubMed).
- **[S3]** PMID 28469549 / DOI 10.1080/16546628.2017.1311185: quote verbatim (PubMed); setting added (LMIC pregnant women).
- **[E1]** efsa.europa.eu/en/supporting/pub/en-1923 redirects to efsa.onlinelibrary.wiley.com/doi/10.2903/sp.efsa.2020.EN-1923 (so the DOI is real; the page then returns 403). Search extract of the abstract confirms Neagu 2020, CARF, 2015–2020, two 24-h recalls over two seasons, 740 adults, 72% / 59.6%, and "will be included" in EFSA's database. The GloboDiet picture-book quote was **not** confirmed (only a reference-list entry was seen); it stays unverified.
- **[L201]** Search extracts (economica.net, digi24, alba24, contabilul.manager.ro, InfoCons guide) agree on: Order 201 of 19 April 2022; amended by Order 779 of 29 Nov 2022 (MO 1182, 9 Dec 2022); start moved from 20 Dec 2022 to 15 March 2023; name + net quantity + price on the menu; type and quantity of ingredients over 20 g. Official text still unreachable (infocons.ro and legislatie.just.ro blocked). The horeca.ro raw-vs-cooked quote [L201c] was not found by the verifier and stays an unconfirmed extract.
- **[S2]** Exists (ETH research collection; Zenodo 10058411, Aug 2009); venue and DOI still unconfirmed, reference reworded.
- Internal cross-references (L1 [10], [24]; B02 S1; FA F2, F8, §7) exist and say what is claimed.

**Fixed in place.**
1. "Home-made" count 23 → 22 (+1 "home-prepared from kit"); chorba frik removed from the examples (not labelled home-made).
2. Bread code 7002 is "French bread" (baguette); now labelled as a white-bread proxy.
3. Mămăligă: added CIQUAL's water value (79.9 g/100 g, supports "soft") and 9614 (pre-cooked polenta/corn semolina, raw, 350 kcal) as a closer *mălai* proxy than corn flour.
4. EU 1169/2011 Art. 44 downgraded A → B (not read this session; the file's own scheme reserves A for direct reads).
5. CARF sample sizes added; [S3] setting added; [S2] reference reworded.
6. CIQUAL licence: summary now says Etalab 2.0 is secondary (FA) and that 0006 still records it as unconfirmed; 0006 should be updated when the record page is opened.
7. D7 now respects hide-numbers mode; new **D12** ties the dish library to logging burden (one-step log with defaults, chips optional) and hide-numbers mode, which the recommendations had not done.

**Fit with decisions.** 0005: sound (dish values computed by the engine from recipes; menu kcal never shown as Nouri's number; the LLM only parses "ciorbă de burtă, big bowl"). 0006: sound (CIQUAL first, USDA gaps, Open Food Facts live only and not copied; Romanian dishes from ingredients); note 0006 lists Fineli nowhere, so "CIQUAL → Fineli → USDA" in D3 is an extension that needs Daniel's approval. 0003: now sound after D7/D12 (hide-numbers; no numbers for those screened positive). 0012: D12 added (no guilt, low burden). D1 needs a 0008 amendment, as the file says.

**Remaining weaknesses (unchanged, honestly marked in the file).** All Romanian legal, canteen and menu facts rest on search extracts; there is no Romanian home-portion data at all; D5 defaults are design guesses. These are labelled C and listed in Unverified, so they do not undermine the conclusions, which are mostly negative findings plus a design.

**Verdict: sound-after-fixes.** The core claims (no open Romanian dish table; CIQUAL dish entries unsuitable; compute from recipes × yield; menus as portion anchors via user input, not scraping; ANPC Order 201/2022 net-quantity duty) hold. The errors found were minor (one count, two labels, one grade, missing decision links) and are fixed.

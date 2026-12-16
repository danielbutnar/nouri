# Phase 3: real food data

Branch `claude/phase-3-food-data`. This file is the phase's TASK record (Goal, Status, Budget, Done criteria) and the shared contract every slice of the phase builds against. The final report is appended at the end.

## Goal
Replace Nouri's example data with real data, per decisions 0006 (food tables), 0008 (recipes), 0013 (planner, Q14) and the prices override in 0006, so the plan, recipe and shop screens run on real, sourced numbers, with honest labels where data is missing. Only openly licensed data is committed or deployed; collected prices and Food.com data stay private.

## Budget
Claude usage is free to spend; no paid services. One multi-agent workflow (Daniel asked for multi-agent orchestration in this phase). Network: CIQUAL (recherche.data.gouv + INRAE storage), USDA FDC and Zenodo were allowed in this environment on 2026-12-16. monitorulpreturilor.info is allowed but its TLS chain is incomplete (no intermediate certificate), so the price collector cannot be run live from here. fineli.fi answers HTTP 403 to this client, so the Fineli licence cannot be recorded from here (0006: gate stays closed, gaps come from USDA).

## Done criteria (verifiable)
1. `knowledge/food/` holds the source licence records (CIQUAL read at source on 2026-12-16: Etalab 2.0; USDA FDC: CC0; Fineli: no record, gate closed), the nutrient list, the fill order, the fortification guard and the reviewed CIQUAL→USDA pairs. A Dart build script turns the CIQUAL 2025 XML and USDA CSV downloads into `app/assets/data/foods.json`, with a per-nutrient gap count report committed as `docs/data/food-gaps.md`. Engine tests cover the loader, the source per nutrient, the guard and the pair rule (no fuzzy matching).
2. Recipes: a recipe schema in `knowledge/recipes/`, importers for open collections with a quality signal (0008 order), a launch set in grams with RO and EN text, credit/source/licence/changed fields, share-alike sources in their own folder with a NOTICE, every ingredient mapped to a CIQUAL food (reviewed mapping), computed tags (nutrients per serving by the engine, allergens, fast-day consistency). Compiled to `app/assets/data/recipes.json`. A CI-run test fails on any schema or consistency error.
3. Food.com private importer with its filter (well rated, many reviews, Romanian availability) tested on synthetic fixtures; it writes only to a private directory outside the repo.
4. Prices: a polite weekly collector for monitorulpreturilor.info (robots.txt read first and honoured, rate-limited, weekly guard, stop switch, no access controls bypassed, every price dated and sourced) writing a private price pack; a reviewed mapping from Nouri's shopping classes to monitor products; tested on fixtures written by us (not collected data). The app loads private packs (imported file kept on the device; optional git-ignored `app/assets/private/`) and shows no price where none exists.
5. Planner (0013 Q14): staged deterministic heuristic in the engine, integer arithmetic only, engine-owned seed hash, iteration-counted improvement; tests compare it with an exhaustive solver on small cases, check determinism and that every intermediate stays within ±2^53.
6. Plan, recipe and shop screens run on the real data in the Pages build: walk at 390×844 under /nouri/ with 0 console errors; `dart format --line-length 120`, `flutter analyze --fatal-infos`, engine `dart test`, app `flutter test` all green.
7. Nothing collected (monitor prices, Food.com) is in git or in the web build: checked by a test or script that scans the repo and `build/web`.

## Status
- [ ] 1 food table · [ ] 2 recipes · [ ] 3 Food.com importer · [ ] 4 prices · [ ] 5 planner · [ ] 6 app on real data · [ ] 7 privacy check

## Shared contract (all slices build against this)

### Where things live
- Build tools: Dart scripts in `packages/engine/tool/` (run from `packages/engine` with `dart run tool/<name>.dart`). Dev dependencies of the engine may be added (`xml`, `yaml`); the engine's `lib/` stays pure Dart with no new runtime dependency.
- Raw downloads are never committed. Tools take their paths as arguments; default download folder `~/.nouri/downloads/`.
- Private data: default `~/.nouri/private/` (prices, Food.com). Never inside the repo. `.gitignore` also ignores `app/assets/private/*` except its README.
- Knowledge (sources, mappings, curated YAML): `knowledge/food/`, `knowledge/recipes/`, `knowledge/shop/`.
- Compiled assets the app loads: `app/assets/data/foods.json`, `app/assets/data/recipes.json`, `app/assets/data/shop.json`. Generated, committed, and checked by a test that regenerating from knowledge gives the same bytes where the inputs are in the repo.

### Food table (`foods.json`)
- Nutrient ids (lower snake case, unit fixed per id): `energy_kcal`, `protein_g`, `fat_g`, `sat_fat_g`, `carb_g`, `sugars_g`, `fibre_g`, `salt_g`, `sodium_mg`, `potassium_mg`, `calcium_mg`, `iron_mg`, `magnesium_mg`, `phosphorus_mg`, `zinc_mg`, `iodine_ug`, `vit_a_ug`, `vit_d_ug`, `vit_e_mg`, `vit_k1_ug`, `vit_k2_ug`, `vit_c_mg`, `vit_b12_ug`, `folate_ug`, `water_g`, `alcohol_g`. Values per 100 g edible part.
- Each food: CIQUAL code (int, the food id everywhere: `ciqual:<code>` in YAML), French and English names, group codes, values, and per value its source (`ciqual`, `usda:<fdc_id>`) and CIQUAL confidence code where given. CIQUAL "traces" (`traces`, `< x`) are kept as their own marker, never as 0 and never as a guess. Missing stays missing (null).
- Engine API: `FoodTable.fromJson`, `FoodTable.food(code)`, `nutrientsFor(code, grams)` returning per-nutrient value + source + "missing" flags; a user value overrides for that user only (0006) via an override map passed in.

### Recipes (`knowledge/recipes/<source-folder>/<id>.yaml`)
Fields: `id` (stable, kebab), `name: {ro, en}`, `subtitle: {ro, en}`, `source: {name, url, licence, credit, changed: true|false, changes: [..]}`, `quality: {signal, note}` (the source's taste evidence, 0008), `servings`, `minutes`, `level` (easy|medium|slowCook|weekend), `meals` (dinner|lunch|breakfast|snack list), `fast` (none|strict|oil|fish: hand-set, checked against ingredients), `pregnancy_safe` (hand-set, checked), `equipment`, `ingredients: [{food: ciqual:<code>, taxon: <food-list id or null>, shop: <shopping class id or null for water>, g: <grams>, measure: {value, unit} , name: {ro, en}, optional: bool}]`, `steps: [{ro, en, timer_min}]`, `romania: {available: true, note}`. Share-alike sources (CC BY-SA) live in `knowledge/recipes/by-sa/` with a NOTICE; Unlicense/CC0/MIT in `knowledge/recipes/open/`.
Engine: nutrients per serving computed from the food table (ranges for display come from the engine's rounding, 0011 point 5), allergens from the food-list taxonomy (`taxon`) and from the ingredient's food, fast-day check, cost per serving from prices when a price pack exists.

### Shopping classes (`knowledge/shop/classes.yaml`)
`id`, `name: {ro, en}`, `aisle`, `perishable`, `typical_packs: [{label, size: {value, unit}}]` (marked as typical, not read at a shop), `grams_per_piece` where sold by the piece, `monitor: {categories: [...], include: [...regex], exclude: [...regex], size_from_name: true}`.

### Private price pack (`nouri-prices/1`, JSON)
`{format: "nouri-prices/1", source: "Monitorul Prețurilor (Consiliul Concurenței)", sourceUrl, collectedOn: ISO date, robotsCheckedOn, robotsAllowed: true, stores: {<Store enum name>: {<class id>: [{product, sizeValue, sizeUnit, bani, seenOn}]}}}`. The engine turns these into `Pack`s with `Price(bani, seenOn)` per store. Prices only ever come from a pack the person loaded; the public build has none.

### Planner (engine, `lib/src/planner/`)
Inputs: days, slots per day, recipe candidates with integer attributes, a hard-rule predicate per eater, tier weights/bands from data, a seed. Output: dish per slot, portion step (in quarters: 3/4, 4/4, 5/4, 6/4), reason codes. Integer arithmetic only; seed hash written in the engine (no `hashCode`, no bitwise operators); improvement budget counted in iterations.

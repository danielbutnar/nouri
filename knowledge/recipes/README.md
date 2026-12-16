# Recipes

Nouri's recipes (decision 0008, with Daniel's direction at its end): **established recipes from collections that
show evidence of taste**, not recipes we invent. Taste must be shown by the source; health comes from the engine
(choosing among proven recipes, portions, small recorded swaps) and the behaviour plan does the switching (0012:
small steps, familiar dishes first). Romania first and Orthodox fasting (0002).

## What is here

| Path | What |
|---|---|
| `open/*.yaml` | Recipes from **permissive** sources (public domain, CC0, Unlicense, MIT, CC BY). Committed and deployed. |
| `open/NOTICE.md` | Credits for every permissive recipe. |
| `ingredient_map.yaml` | The reviewed map: ingredient name as a source writes it (EN, RO, PL) → CIQUAL food, food-list id, shopping class, grams per household unit. |
| `recipe.schema.json` | The recipe schema as JSON Schema (the Dart validator in the engine is the authority; a test keeps them in step). |
| `../shop/classes.yaml` | Shopping classes (aisles, typical packs, grams per piece). |

Not here, on purpose: **share-alike recipes** (CC BY-SA: Wikibooks, open-recipe-corpus, UniTools) and **Food.com**
recipes. They live in the private store, `~/.nouri/private/recipes/by-sa/` (same schema, with a `NOTICE.md` of
credit lines and "changed" notes, stating that those files are CC BY-SA 4.0) and `~/.nouri/private/foodcom/`, and
reach the app only as a private pack (0002 audit answer C). They are never committed and never deployed.

## Schema (phase 3 contract)

`id` (kebab, equals the file name) · `name {ro, en}` · `subtitle {ro, en}` · `source {name, url, licence (SPDX),
credit, changed, changes[]}` · `quality {signal, note, cook_tests?}` · `servings` · `minutes` · `level`
(easy|medium|slowCook|weekend) · `meals` (dinner|lunch|breakfast|snack) · `fast` (none|strict|oil|fish, hand-set,
checked) · `pregnancy_safe` (hand-set, checked) · `equipment` · `ingredients[{food: ciqual:<code>, taxon, shop, g,
measure {value, unit}, name {ro, en}, optional}]` · `steps[{ro, en, timer_min}]` · `romania {available, note}`.

Computed by the engine (`packages/engine/lib/src/recipes/facts.dart`), never typed by hand: nutrients per serving
from the food table (0006; a missing value stays missing and is counted), allergens (EU 14 + lactose) from the
food list and the ingredient's CIQUAL group, the fast-day type the ingredients allow, and pregnancy hazards.

**Checks that fail the build** (`tool/build_recipes.dart`, and `test/recipes_knowledge_test.dart` in CI): schema;
every `ciqual:` code exists in `app/assets/data/foods.json`; every food-list id exists; every shopping class exists
(only water may have none); grams agree with a measure in g, kg, ml or l; `fast` equals what the ingredients allow
(a "strict" recipe with oil, dairy, eggs, meat or fish fails; so does a "none" recipe that would fit a fast day);
`pregnancy_safe: true` with liver, unpasteurised cheese, cold-smoked fish, alcohol (wine, beer; 0003), a raw-egg
step or a rare / raw meat or fish step fails; each counted household measure weighs a plausible amount (a tsp
0.1-12 g, a pinch at most 1.5 g, ...), and a serving has at most 10 g of salt and 2,500 kcal; the longest
step timer fits `minutes`; a share-alike credit names its licence; the licence is permissive for anything under
`open/`. The compiled `app/assets/data/recipes.json` and `shop.json` must equal a fresh compile.

## Quality ladder (research/recipes/README.md, q2 §4)

| Level | Meaning |
|---|---|
| **cook-tested** | Daniel (or a named cook) cooked it and would make it again (`quality.cook_tests` with verdict `again`). |
| **checked, not yet cooked** | Passed the import filter and the checks above; written and reviewed, not cooked by us. |

**Every recipe in the launch batch is "checked, not yet cooked"**; none is cook-tested yet. The ladder is computed
(`computed.ladder` in the compiled file) so the planner can prefer cook-tested recipes once there are some. An
LLM cannot judge taste (q2 summary 2); the source's taste evidence is what `quality.signal` records.

## Sources and licences

| Source | Licence (read at source) | Taste evidence (`quality.signal`) | Where it goes | Importer |
|---|---|---|---|---|
| based.cooking (github.com/LukeSmithxyz/based.cooking) | Unlicense (LICENSE.md, read 2026-12-16) | `editor-curated`: accepted after review by the maintainer ("good traditional and substantial food") | `open/` (repo, public build) | `tool/recipes/based_cooking_import.dart` |
| HowToCook (github.com/Anduin2017/HowToCook), Chinese home cooking with grams per serving | Unlicense (LICENSE, read 2026-12-16) | `editor-curated`: merged after pull-request review by the maintainers | `open/` (repo, public build) | none: drafted by hand from the Markdown (amounts are formulas per serving), checked against the same filter |
| open-recipe-corpus, Polish Wikibooks records (github.com/Rippy1911/open-recipe-corpus) | CC BY-SA 4.0 (LICENSE-DATA.md) | `community-wiki`: Wikibooks page edited by its community, corpus validation | private store only | `tool/recipes/open_recipe_corpus_import.dart` |
| Romanian Wikibooks, *Carte de bucate* (ro.wikibooks.org) | CC BY-SA 4.0 | `community-wiki`: page history (edits, editors, first edit) read through the API | private store only | `tool/recipes/ro_wikibooks_import.dart` |
| UniTools, English Wikibooks | CC BY-SA 4.0 | community / editorial | private store only | not built yet |
| Food.com (Kaggle "Food.com Recipes and Interactions") | none: private use only (0008, Daniel's call); licence id `LicenseRef-none-private-use`, accepted only in a private pack | `rated`: mean ≥ 4.5 from ≥ 25 ratings (defaults) | `~/.nouri/private/foodcom/` only | `tool/recipes/foodcom_import.dart` |

## The import filter

An importer drafts a candidate YAML (source fields, grams through the map, quality signal) and runs the filter
(`tool/recipes/src/import_common.dart`, `qualityProblems`):

1. **Complete amounts.** Only salt, pepper, spices, herbs and water may be "to taste"; an optional line without an
   amount, or an optional ingredient not in the map, is left out (and the draft says so).
2. **At least 3 real steps** (4 words or more each).
3. **Every ingredient mapped** through `ingredient_map.yaml`, by exact lookup after folding case and diacritics and
   dropping listed descriptor words. **No fuzzy matching**: an unmapped name fails the recipe, it is never guessed.
4. **Sold everywhere in Romania** (`availability: everywhere` on every mapped food; q4 §4 rule 3a).
5. **A real quality signal** (above).
6. **No near-duplicates**: same title, or ingredient overlap (Jaccard) ≥ 0.8 with a recipe already kept.

Then a person (for this batch: an LLM, recorded as such) translates and rewrites each recipe in Nouri's own words,
checks every amount against the source, sets the hand-set tags, and records every change in `source.changes`. A
changed recipe is marked `changed: true`; the original stays reachable through `source.url`, so the source's taste
evidence still applies to what the user cooks (Daniel's direction in 0008).

## Launch batch (2026-12-16)

44 recipes passed the filter and the checks: **30 permissive** (based.cooking, in `open/`) and **14 share-alike**
(13 Polish Wikibooks via open-recipe-corpus and 1 Romanian Wikibooks, in the private store). Dinners first (0013
Q2); Romanian staples and fast-day dishes prioritised: mămăligă (strict), bob ciorbă (strict), zacuscă, lentil
and bean soups, tocăniță de legume, sarmale-style gołąbki, papricaș, gulaș, pilaf, ciorbă de gulaș; treats rare
(gogoșele de brânză, kaiserschmarrn, clătite).

Romanian Wikibooks gave few usable pages: most recipe pages in *Bucătărie românească* are prose flagged
"de retușat" without ingredient lists or numbered steps, so they fail the filter as they should.

## Batch a (2026-12-16): Central-European soups, stews, cabbage, legumes, dumplings, fish

60 more **share-alike** recipes from the Polish Wikibooks records of open-recipe-corpus, private store only (74
there in all): 15 for strict or oil fast days (lentils, beans, vegetable stews, imam bayildi, Silesian potato
dumplings, salads) and 4 for fish days (cod, hake, trout, baked fish), plus kapuśniak, avgolemono, tarator, river
fish (trout, carp), cabbage and potato dishes. New map entries: sauerkraut, red cabbage, dried wild mushrooms,
allspice, cloves, herbes de Provence, sage, trout, carp, kefir, lard (stand-ins listed in the map's comment: the
sauerkraut stand-in leaves the brine's salt uncounted, so those recipes show salt as a floor). New shopping classes:
`sauerkraut`, `red-cabbage`, `wild-mushrooms`, `allspice`, `cloves`, `trout`, `carp`, `kefir`, `lard`. Romanian
Wikibooks answered HTTP 429 (too many requests) from this network again, so no Romanian page was added in this
batch. Polish "bulion" means stock, but the map's "bulion" is the Romanian tomato paste: a Polish draft that says
"bulion" alone must be corrected by hand (done in `pl-zupa-marchwiowa-z-curry`).

## Batch b (2026-12-16): weeknight dinners

50 more permissive recipes in `open/`: **21 from based.cooking** and **29 from HowToCook**, mostly dinners ready in 40
minutes or less (stir-fries, egg dishes, pasta, soups), plus a few breakfasts, a Lenten tomato sauce and a flatbread.
HowToCook was read at commit d9766cb; only dishes whose ingredients are sold everywhere in Romania were taken, and
every swap is recorded in `source.changes` (ordinary soy sauce for Chinese light and dark soy, wine vinegar for black
vinegar, leek for Chinese long onion; oyster sauce, Chinese cooking wine, sesame oil, five-spice and fermented beans
left out). HowToCook amounts are per serving; they were multiplied out and the source's own servings kept.

The filter was applied by hand for HowToCook (no importer: its amounts are formulas in Chinese prose) and for
based.cooking recipes whose list the importer cannot parse ("Spaghetti: 320 g", typos such as "White whine"): complete
amounts (only seasonings, herbs and water to taste; a frying fat the steps use but the list omits is counted at a stated
amount and recorded, as in the launch batch), at least 3 real steps, every ingredient through `ingredient_map.yaml`,
sold everywhere in Romania, and no near-duplicate of a kept recipe. Recipes with a listed fat but no amount for it
(Spanish tortilla, menemen, rösti, ...) were left out. Safety changes (0003): minced meat cooked to 71 °C, fried eggs
cooked until set; carbonara, soft scrambled eggs and the wine sauté are marked not safe in pregnancy.

New map entries: broccoli, cauliflower, canned mushrooms, pork loin, pork chop, lean beef topside, cooked ham, cooked
chicken. New shopping classes: `broccoli`, `cauliflower`, `pork-loin`, `ham` (with monitor mappings and test
examples). Every recipe here is "checked, not yet cooked"; the translations are an LLM's, not yet read by a native
speaker.

## How to add a recipe

1. Run the importer for its source (drafts go to `~/.nouri/private/recipes/candidates/...`).
2. Map any unmapped ingredient by adding its name to `ingredient_map.yaml` (reviewed; never a guess).
3. Write the recipe in the schema: permissive → `open/<id>.yaml` and a line in `open/NOTICE.md`; share-alike →
   `~/.nouri/private/recipes/by-sa/<id>.yaml` and its credit in that folder's `NOTICE.md`.
4. `dart run tool/build_recipes.dart` (public) or `dart run tool/build_private_recipes.dart` (private pack, written
   outside the repo; the tool refuses a path inside any git working tree).
5. `dart test` in `packages/engine`.

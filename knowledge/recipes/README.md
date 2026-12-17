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
**Not retained (2026-12-17):** the 134 share-alike recipes imported in phase 3 were written to the private store of a
throwaway development container and are lost with it; no durable private store exists until Daniel sets one up
(docs/data/private-store.md, a private repository in his account). Once it exists, a session can rebuild them there.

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
| UniTools World Recipes (github.com/farcrak/unitools-recipes, also theunitools.com/en/data), dishes in English | CC BY-SA 4.0 (LICENSE and README, read 2026-12-16; photos carry their own licences and are never imported) | `editor-curated`: traditional dishes chosen and written by the one maintainer, corrected from reported mistakes; no ratings | private store only | `tool/recipes/unitools_import.dart` |
| Food.com (Kaggle "Food.com Recipes and Interactions") | none: private use only (0008, Daniel's call); licence id `LicenseRef-none-private-use`, accepted only in a private pack | `rated`: mean ≥ 4.5 from ≥ 25 ratings (defaults) | `~/.nouri/private/foodcom/` only | `tool/recipes/foodcom_import.dart` |
| hadley/recipes (github.com/hadley/recipes), the Wickham family's recipes | CC BY 4.0 (LICENSE.md and README, read 2026-12-16) | `author-iterated`: family recipes kept and cooked over years, some with the family's comments; only recipes naming no outside source or a family member or friend | `open/` (repo, public build) | none: drafted by hand from the Markdown |
| recetario (github.com/peregrinogris/recetario) | MIT (LICENSE, read 2026-12-16) | `author-iterated`: "recipes I have already tried and know I liked"; only recipes without a third-party *Fuente* | `open/` | none: drafted by hand |
| The Bread Code (github.com/hendricius/the-bread-code) | MIT (LICENSE, read 2026-12-16) | `author-iterated`: base recipe refined over years of documented bakes | `open/` | none: drafted by hand |
| Sernik i inne przepisy programisty (github.com/jan-warchol/przepisy-programisty) | CC BY 4.0 (LICENSE.md, read 2026-12-16); covers the author's own derivatives only | `author-iterated`: logged iterations (cheesecake 70+); only recipes naming no other author | `open/` | none: drafted by hand |
| ReteteFit (github.com/razvantomegea/retetefit), a Romanian author's bilingual blog | MIT (LICENSE, read 2026-12-17 at commit 471c57e) | `author-iterated`: the author's own recipes, each cooked and photographed for the blog; only recipes naming no outside source | `open/` | none: drafted by hand from the Markdown |
| FOODITY Flavours (Zenodo record 18070896, EU FOODITY project recipe book, 2025) | CC BY 4.0 (the Zenodo record's licence, read through the Zenodo API 2026-12-17) | `editor-curated`: traditional dishes contributed by community members, curated by the project partners | `open/` | none: drafted by hand from the PDF |
| Historic cookbooks via Open Recipe Archive (github.com/AdamBouhmad/open-recipe-archive): *The International Jewish Cook Book* (1918), *An Easy and Economical Book of Jewish Cookery* (1874) | public domain (records marked so, with the archive.org scan); the archive's own work is Unlicense (LICENSE.md, read 2026-12-17) | `editor-curated`: a historic published cookbook; only recipes whose main ingredients have amounts | `open/` | none: drafted by hand; historic measures converted with the conversion stated |
| SAVOR corpus (Romanian-Italian recipes, Zenodo record 8729471) | **not read at source** (2026-12-17: zenodo.org now answers, but the API says this record "does not exist"). Earlier, zenodo.org answered HTTP 403 ("restricted due to unusual traffic from your network") to every request on 2026-12-16, and the project pages are not reachable from here. Search excerpts disagree (CC0 for pre-1925 records, CC BY-SA 4.0 for the rest), so the licence is unrecorded | - | **nothing imported** (gate closed until the licence is read at source) | none |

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

49 more permissive recipes in `open/`: **20 from based.cooking** and **29 from HowToCook**, mostly dinners ready in 40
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

**Review of batches b and d (2026-12-16).** Swedish pancakes (based.cooking) were removed: their foods overlap
kaiserschmarrn's at 0.86, above the filter's 0.8, and the dish is a second thin pancake beside the French crêpes. A test
now applies the near-duplicate rule to the whole committed set (`recipes_knowledge_test.dart`), not only within one
import run. The marinated pork steaks now boil the leftover marinade that was on the uncooked meat in the pan (0003).

## Batch c (2026-12-16): vegetables, pulses, fish and whole grains (share-alike, private store)

60 more **share-alike** recipes, private store only (134 there in all): **24 from UniTools World Recipes** (new importer
`tool/recipes/unitools_import.dart`, read at commit 2f55407 of github.com/farcrak/unitools-recipes, version 2.0.0) and
**36 more Polish Wikibooks records** of open-recipe-corpus. **20 for strict or oil fast days** (tavče gravče, ratatouille,
hummus, gemista, chakalaka, jollof rice, Sudanese aubergine salad, gazpacho, galayet bandora, Armenian Lenten tolma,
Swabian potato salad, tomato-garlic soup, a quick tomato and pepper salad, tumbet, roast potatoes, sauerkraut with beans and millet, brown rice with beans,
barley pilaf and two green-bean dishes) and 4 for fish days (halászlé, Ohrid trout, wine-basted trout, ryba po grecku);
whole grains (pearl barley, millet, brown rice, bulgur) and pulses in 16; Moldovan sarmale, harira, minestrone, spanakopita.
The filter was applied as for the launch batch; the importer drafts were the starting point, and amounts the sources
leave "to taste" (salt, lemon, oil for frying) are given as stated amounts and recorded in `source.changes`. Swaps are
recorded too: chicken stock → vegetable stock in jollof rice (the source marks it vegan), scotch bonnet → hot chilli,
curdled milk → kefir, margarine → butter, dried red peppers → fresh. Safety (0003): the tortilla is cooked until set;
dishes with wine are marked not safe in pregnancy; dried red kidney beans boil hard for 10 minutes. The batch-a
`pl-zupa-kremowa-z-kukurydzy` was rewritten from the same page: it had mapped the sweetcorn to the potato food and left the
potatoes out. New map entries: brown rice, pearl barley, millet, dried red kidney beans, dried chickpeas, baked beans,
Chinese cabbage, mozzarella, tomato juice, white bread, filo pastry, smoked pork ribs (stand-ins in the map's comment).
New shopping classes: `barley`, `millet`, `baked-beans`, `chinese-cabbage`, `mozzarella`, `tomato-juice`, `white-bread`,
`filo`, `pork-ribs`. Every recipe is "checked, not yet cooked"; the Romanian is an LLM's, not yet read by a native
speaker.

**Review of batches a and c (2026-12-16).** Fifteen recipes were checked by hand against their sources (credit,
private lane, grams, Romanian, tags). Two shared defects were fixed: a bare "bulion" no longer maps to passata (it is
stock in Polish and tomato paste in Romanian; `ambiguous` names in the map are left unmapped for a person to decide),
and potato starch is now bought as `potato-starch`, not as wheat flour (a gluten-free dish put wheat flour on the
shopping list); a test keeps every line bought as wheat flour a wheat-flour food. Plausibility notes, not changed:
poaching stock is counted in full in the fish poached in stock (salt there is an upper bound), and the hummus from
UniTools (private) and the hummus with yogurt (open) are two takes on one dish (food overlap 0.5, under the filter's 0.8).

## Batch d (2026-12-16): small high-signal sets

23 more permissive recipes in `open/` from the small sets in research/recipes/q5-github-open.md §3 rank 5: **17 from
hadley/recipes** (CC BY 4.0: bacon and cabbage soup, chicken and courgette soup, pumpkin soup, curried sweet potato
soup, beef and apple curry, beef and stout stew with dumplings, chicken pilaf, Greek roast lamb, crustless quiche,
pumpkin and coconut curry for oil fast days, potato bake, coleslaw, hummus, apple crumble, carrot cake, a sultana loaf
and beer bread), **3 from recetario** (MIT: pork stew with rice, lentil stew with sausage, courgette parmigiana), **1
from The Bread Code** (MIT: the basic overnight bread, a strict fast-day staple) and **2 from przepisy-programisty**
(CC BY 4.0: sernik and pleśniak). Every licence was read at source in a fresh clone; MIT notices are copied into
`open/NOTICE.md`.

**Per-recipe licence rule** (as for recetario in q5): CC BY or MIT on a collection cannot license text the collector
copied from someone else, so a recipe was taken only when it names no outside source, or names a family member or
friend (hadley/recipes "Source:" lines such as "Alison Wickham", "Brian Wickham", "Grandma Nancy"). Recipes whose source
is a cookbook, magazine or website (about two thirds of hadley/recipes), recetario files with a *Fuente*, and
przepisy-programisty recipes based on another author's (e.g. `biszkopt`, `ciasteczka-kokosowe`) were left out.

**Per-file provenance of HowToCook and based.cooking (2026-12-17).** The same rule was applied to every file of the two
large collections (q5 had left "per-file copy checks" open): three HowToCook recipes name an outside source
(xiachufang.com, icook.tw, an unnamed video) and were removed from `open/`; the other 26 HowToCook and all 52
based.cooking recipes name none. The check is recorded per recipe in `research/recipes/provenance.yaml` and pinned by
`test/recipe_provenance_test.dart`.

**Not taken, and why**: recipes with vague amounts ("a handful of pasta", "breadcrumbs", "olive oil" without an
amount; lasagna, minestrone, potato gratin, chicken risotto, Indian stir-fry); recipes built on packet soup mixes or
Worcestershire sauce (not in the food table); hendricius/pizza-dough (a dough without a dish; toppings are "beyond this
guide"); the Sourdough Framework recipes (CC BY-SA, and need a starter); preserves. The aim was 60; these sources hold
far fewer usable recipes, and **SAVOR**, the Romanian source that could have filled the gap, stays closed: its licence
could not be read at source (zenodo.org answered HTTP 403 to every request on 2026-12-16), so no SAVOR recipe was
imported, in either lane. No Romanian dish came from this batch.

New map entries: parsnip, pumpkin, orange (flesh, juice, zest), jam, cocoa, coconut milk, desiccated coconut, mixed
seeds, wholemeal flour, bread flour, dark chocolate, sponge fingers, vanilla pudding powder, dry and fresh yeast,
canned pineapple, red wine, stout, sultanas, leg of lamb (stand-ins listed in the map's batch d comment). Two new
food-list ids, `yeast` and `baking-soda`, so bread and soda breads are not taken as "unknown" composite foods (a plain
loaf now computes as a strict fast-day food). New shopping classes: `parsnip`, `pumpkin`, `orange`, `jam`, `cocoa`,
`coconut-milk`, `coconut`, `pumpkin-seeds`, `wholemeal-flour`, `dark-chocolate`, `biscuits`, `pudding-powder`,
`yeast`, `pineapple` (monitor mappings and test examples added). Changes recorded per recipe include: self-raising
flour as plain flour with baking powder, golden syrup as honey, cheddar as cașcaval, margarine as butter, salt halved
in the pumpkin curry, and the chicken in the pilaf cooked through (0003). Every recipe is "checked, not yet cooked";
the translations are an LLM's, not yet read by a native speaker.

## How to add a recipe

1. Run the importer for its source (drafts go to `~/.nouri/private/recipes/candidates/...`).
2. Map any unmapped ingredient by adding its name to `ingredient_map.yaml` (reviewed; never a guess).
3. Write the recipe in the schema: permissive → `open/<id>.yaml` and a line in `open/NOTICE.md`; share-alike →
   `~/.nouri/private/recipes/by-sa/<id>.yaml` and its credit in that folder's `NOTICE.md`.
4. `dart run tool/build_recipes.dart` (public) or `dart run tool/build_private_recipes.dart` (private pack, written
   outside the repo; the tool refuses a path inside any git working tree).
5. `dart test` in `packages/engine`.

## Batch r (2026-12-17): Romanian staples and *de post* dinners

9 more permissive recipes in `open/`, for done criterion 2 (0008 points 1-2; Daniel's direction: established recipes,
never written in-house): **4 from ReteteFit** (MIT: ciorbă de fasole and ciorbă de cartofi cu scăriță afumată, mâncare
de mazăre cu cârnați, tocăniță cremoasă de pui cu ciuperci), **2 from FOODITY Flavours** (CC BY 4.0: sarma in sour
cabbage, fasolada) and **3 from historic public-domain cookbooks** via Open Recipe Archive (fasole bătută, 1918; varză cu
orez, 1874; kidney beans with peppers and tomatoes, 1918). Romanian staples in the public set: 1 → 8; fast-day dinners:
12 → 16 (pinned by `test/romanian_staples_test.dart`). Historic measures were converted with the conversion stated in
`source.changes` (1 lb = 454 g; imperial pint 568 ml for the London book, US cup 240 ml and pint 473 ml for the New York
one); amounts a book leaves open (frying oil, garlic, servings) are given and recorded, as in batch c. One fat swap is
recorded (butter → oil in the 1918 kidney beans, so it fits an oil fast day). Ribs bought with bone carry `edible: 0.7`
(USDA SR28 10088, spareribs, refuse 30 %). New map entry `lovage` (stand-in parsley) and shopping class `lovage`;
"vegeta" now maps to the dehydrated vegetable stock. What was searched and the staples still without a permissive
established source are listed in docs/phases/phase-3-food-data.md (Recipes, "Romanian staples and *de post* dinners").
Every recipe is "checked, not yet cooked"; the translations are an LLM's, not yet read by a native speaker.

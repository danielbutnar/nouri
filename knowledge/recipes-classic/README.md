# Classic Romanian staples: "classic recipe, Nouri's version"

The 11 Romanian staples phase 3 could not source from any permissively licensed established collection (done
criterion 2; docs/phases/phase-3-food-data.md, Recipes, "Gaps"): zacuscă, ciulama, iahnie de fasole, ghiveci, plachie,
ardei umpluți, ciorbă de perișoare, borș, mâncare de fasole verde, varză călită and salată de vinete.

Daniel's direction (docs/directions.md, 2026-12-17; 0008 "Exception"): Nouri writes each one as the **consensus of
several well-rated established versions** of the dish, read for proportions and method only and never copied (the
dish and method are free, the wording is not), in Nouri's own words, in grams, RO and EN, with those versions listed as
references and the recipe labelled "classic recipe, Nouri's version". An independent reviewer checks authenticity,
that no text is copied, food safety and the numbers. This does not open in-house recipes in general.

## What is here

| Path | What |
|---|---|
| `<id>.yaml` | The 11 recipes, in the phase 3 recipe schema (knowledge/recipes/README.md "Schema"). |
| `REFERENCES.md` | Per dish: the versions read (link, taste evidence, date read), the consensus table and where Nouri departs. Built from `refs/*.md`. |
| `refs/<id>.md` | One dish's references (source of `REFERENCES.md`). |
| `additions/ingredient_map_additions.yaml` | New map entries and names the staples need (borș). |
| `additions/shop_classes_additions.yaml` | New shopping classes (borș). |

How each recipe is labelled in the schema: `source.name` "Classic recipe, Nouri's version"; `source.licence`
`LicenseRef-nouri-own` (Nouri's own text of a traditional dish; may be committed and deployed); `quality.signal`
`classic-consensus` (the taste evidence is the dish's long use and the ratings of the versions read, not Nouri's text);
`source.url` points at the dish's section of `REFERENCES.md`; `source.changes` lists every place Nouri departs from
the consensus. Both values were added to the engine (`catalog.dart`), the JSON schema and the app's licence names.

Checked by `packages/engine/test/classic_staples_test.dart`: the schema and every consistency check of the public set
(`checkRecipe`, `launchSetErrors`: food codes, food list, shopping classes, fast-day and pregnancy tags, main-meal
energy and salt), both languages, every ingredient line found through the reviewed ingredient map (with these
additions) with the same food, nutrient totals the engine computes and that add up (Atwater within 15 %), at least 3
references per dish, and the food-safety words each kind of dish needs (71 °C minced meat, 74 °C poultry, 63 °C fish,
dried beans boiled, zacuscă and salată de vinete kept in the fridge).

## Wiring them in (phase 3)

They wait here so that phase 3's ongoing fixes and compiled assets do not conflict. To plug them in:

1. Merge `additions/ingredient_map_additions.yaml` into `knowledge/recipes/ingredient_map.yaml` (entries under
   `foods`, extra names onto their entries) and `additions/shop_classes_additions.yaml` into
   `knowledge/shop/classes.yaml` (with monitor test examples, as for other classes).
2. `git mv knowledge/recipes-classic/*.yaml knowledge/recipes/open/` and add a "Classic recipes, Nouri's version"
   section to `open/NOTICE.md` (one line per recipe: name (`id`), link to its `REFERENCES.md` section, credit).
3. Point `classic_staples_test.dart` at `knowledge/recipes/open/` (or keep it reading the ids from there), rebuild
   with `dart run tool/build_recipes.dart`, and update the counts pinned by `romanian_staples_test.dart` and
   `recipe_coverage_test.dart`.

Every recipe is "checked, not yet cooked"; the Romanian is an LLM's, not yet read by a native speaker.

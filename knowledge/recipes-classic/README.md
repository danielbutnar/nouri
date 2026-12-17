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

The 11 recipes were wired into the public set on 2026-12-17 (phase 3): they now live in `knowledge/recipes/open/<id>.yaml`
and are credited in `knowledge/recipes/open/NOTICE.md` ("Classic recipes, Nouri's version"); borș was merged into
`knowledge/recipes/ingredient_map.yaml` and `knowledge/shop/classes.yaml`. What stays here:

| Path | What |
|---|---|
| `REFERENCES.md` | Per dish: the versions read (link, taste evidence, date read), the consensus table and where Nouri departs. Built from `refs/*.md`. Each recipe's `source.url` points at its section. |
| `refs/<id>.md` | One dish's references (source of `REFERENCES.md`). |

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

## Wiring them in (phase 3): done 2026-12-17

Map and shopping-class additions merged; YAMLs moved with `git mv` to `knowledge/recipes/open/`; NOTICE section added;
`classic_staples_test.dart` reads the 11 from `knowledge/recipes/open/`; `recipes.json` rebuilt; the counts pinned by
`romanian_staples_test.dart`, `recipe_coverage_test.dart`, `computed_tags_test.dart` and `ingredient_map_review_test.dart`
updated (docs/phases/phase-3-food-data.md, Recipes, "Romanian staples").

Every recipe is "checked, not yet cooked"; the Romanian is an LLM's, not yet read by a native speaker.

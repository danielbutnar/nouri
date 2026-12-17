# Phase 3b: the 11 classic Romanian staples ("classic recipe, Nouri's version")

Started 2026-12-17 as a parallel session, split from phase 3 round 2 (docs/directions.md 2026-12-17, "More work in
parallel" (b) and "Exception for classic Romanian staples"; 0008 "Exception").

## Goal
Write the 11 classic Romanian staples that phase 3 found with no permissively licensed established source (phase 3
done criterion 2, docs/phases/phase-3-food-data.md, Recipes, "Gaps"): zacuscă, ciulama, iahnie de fasole, ghiveci,
plachie, ardei umpluți, ciorbă de perișoare, borș, mâncare de fasole verde, varză călită, salată de vinete. Each is the
consensus of several well-rated established versions (read for proportions and method, never copied), in Nouri's own
words, grams, RO and EN, labelled "classic recipe, Nouri's version", with the versions listed as references, in phase
3's recipe format, in separate files so phase 3 can wire them in; reviewed independently for authenticity, copying,
food safety and numbers.

## Status: done (waiting for phase 3 to wire the files in)

- [x] 11 recipes in `knowledge/recipes-classic/<id>.yaml`, phase 3 schema, RO and EN, grams, servings, steps with
  timers, food-safety notes (core temperatures, beans boiled soft, fridge storage and days, no pantry jars of
  vegetables in oil, wine → not pregnancy safe, borș salt as a floor).
- [x] References: `knowledge/recipes-classic/REFERENCES.md` (built from `refs/<id>.md`): per dish 5-9 versions **read
  in full** (Romanian and English; Sanda Marin's *Carte de bucate* for 10 of 11), their taste evidence checked on the
  page (rating and votes, cookbook, community site), a consensus table in Nouri's own words, and every place Nouri
  departs. Each departure is also in the recipe's `source.changes`.
- [x] Label: `source.name` "Classic recipe, Nouri's version", `source.licence` `LicenseRef-nouri-own`,
  `quality.signal` `classic-consensus` (both values added to the engine's `catalog.dart`, the JSON schema and the
  app's licence names, RO and EN), `source.url` → the dish's section of `REFERENCES.md`.
- [x] Engine tests: `packages/engine/test/classic_staples_test.dart` (68 tests): exactly the 11 dishes; schema and
  every check of the public set (`checkRecipe`, `launchSetErrors`); label and ≥ 3 references; both languages;
  every ingredient line found through the reviewed ingredient map (plus the additions) with the same CIQUAL food,
  food-list id, shopping class, salt floor and edible part, sold everywhere in Romania; nutrient totals the engine
  computes, with energy within 15 % of Atwater from protein, fat, carbohydrate and fibre, and salt 0.2-3 g where known;
  allergens known (or a varying bought food, bread, declared); food-safety words per dish type.
- [x] Independent review as workflow stages that did not write the recipes (two rounds, below); every finding fixed or
  rejected with evidence.

### The recipes (per serving, computed by the engine)

| Dish | Servings | Meals | Fast | Pregnancy | kcal | Protein g | Fat g | Carb g | Salt g |
|---|---|---|---|---|---|---|---|---|---|
| Ardei umpluți cu carne și orez | 5 | dinner, lunch | none | yes | 530 | 35 | 26 | 33 | 1.86 |
| Borș de legume | 8 | side | oil | yes | 128 | 3 | 4 | 17 | ≥ 1.12 |
| Ciorbă de perișoare | 6 | side | none | yes | 318 | 20 | 17 | 18 | ≥ 1.32 |
| Ciulama de pui cu ciuperci | 6 | dinner, lunch | none | yes | 393 | 25 | 26 | 12 | 1.30 |
| Ghiveci de legume | 8 | dinner, lunch | oil | yes | 311 | 7 | 15 | 32 | 1.15 |
| Iahnie de fasole | 4 | dinner, lunch | oil | yes | 500 | 26 | 15 | 55 | 1.73 |
| Mâncare de fasole verde (with bread) | 5 | dinner, lunch | oil | yes | 348 | 9 | 13 | 44 | 1.68 |
| Plachie de crap | 4 | dinner, lunch | fish | no (wine, 5 of 6 versions) | 458 | 39 | 24 | 15 | 1.34 |
| Salată de vinete | 6 | side, snack | oil | yes | 218 | 2 | 19 | 7 | 0.68 |
| Varză călită | 6 | side | oil | yes | 212 | 5 | 11 | 18 | 1.47 |
| Zacuscă de vinete și ardei | 20 | side, snack | oil | yes | 139 | 2 | 9 | 10 | 0.63 |

"≥": the borș (fermented bran sour) has no CIQUAL food; it is a declared stand-in (water, `salt_floor`, gluten
declared), so the two soups soured with it have salt only as a floor and are sides, never planned as a main meal
(phase 3's main-meal salt rule). New map entry `bors` and shopping class `bors` are in
`knowledge/recipes-classic/additions/`.

## How it was made (evidence)

Workflow 1 (`classic-staples`, 33 agents): per dish a writer read versions and wrote the recipe, an independent
reviewer checked (a)-(d), a fixer applied the findings. Two writers (zacuscă, iahnie) left no file; their reviewers
found nothing to review and the fixers wrote those two recipes, so they had no independent review in round 1.

Most recipe sites were blocked by the cloud environment's network policy in round 1, so the writers had largely
search-result summaries, not pages. **Environment change:** 20 recipe hosts (lalena.ro, jamilacuisine.ro,
bucataras.ro, e-retete.ro, gustos.ro, lauralaurentiu.ro, pofta-buna.com, whereismyspoon.co, cupofyum.com, jocooks.com,
food52.com, theromaniancookbook.com, evz.ro, adevarul.ro, bzi.ro, chefspencil.com, cristinaskitchen.com, bylena.com, a
cookbook-archive host (not named here: it hosts an unlicensed cookbook scan, which nothing in Nouri links to), reteteonline.com) were added to the `nouri` environment's allowed hosts on 2026-12-17, approved on
Daniel's approval card.

Workflow 2 (`classic-staples-round2`, 34 agents), per dish, by agents that wrote nothing in it: a source gatherer
fetched the full pages (5-9 per dish read in full, ratings checked on the page, unverifiable claims marked or dropped);
a reviewer re-checked authenticity, copying, food safety, numbers and references against the full texts; a fixer
applied the findings; then one critic read all 11 side by side.

Review results, round 2: 47 must-fix and 37 should-fix findings across the 11, all fixed or rejected with evidence;
every dish `pass-after-fixes`. Typical must-fixes: reference claims that the full pages contradicted (wrong ratings,
"no version gives salt" when several do), amounts outside the real consensus (zacuscă tomato and onion, oil ranges),
leftover cooling and storage missing, egg-yolk liaisons (now left out or brought back to the boil), RO and EN saying
different things. The critic aligned conventions across dishes (storage and temperature wording, English names,
"merge și în post") and fixed unnatural Romanian. Copying: scripts folded case, diacritics and punctuation and compared
every text field with every source text; the longest shared prose runs are 4-6 generic words ("amestecă din când în
când"); longer runs are only citations (URLs, titles, ratings) in the references. One 9-word generic run in varză
călită was reworded.

After the workflows (this session): mâncare de fasole verde had been made a main meal by a 250 g-of-beans plate, bigger
than any version's (83-200 g), against the "never inflate to pass" rule. It is now 5 servings of 200 g (the top of the
range) with bread on the side as it is usually eaten (8 slices counted); its allergens are "vary: read the label", as
for the public recipes with bread (sarma, chicken paprikash), and the test allows that only when `source.changes`
says so.

Private reading notes (the source texts the reviewers compared against) stayed in the session scratchpad, never in the
repo.

## Checks

On the merged tree (this branch + phase 3 + `origin/claude/focused-hawking-xurfby`):
`dart format --line-length 120` (engine and app: clean), `dart analyze --fatal-infos` (engine: no issues), engine
tests (4,110 passed, 4 skipped), `flutter analyze --fatal-infos` (app: no issues), app tests (805 passed). The
per-dish test is `dart test test/classic_staples_test.dart` (68 pass). The web walk was not run: the only app change is
two entries in the licence-name maps, and no staple is compiled into the app yet.

**Merge fix found here:** phase 3's recipe catalog and the integration branch's Learn module (phase 9) each export a
class `Bilingual` with the opposite argument order, so a tree holding both does not compile (`ambiguous_export`).
Phase 3's class is renamed `RecipeText` (9 uses: `catalog.dart`, `test/price_pack_test.dart`); Learn's keeps its
name (110 uses). Any merge of phase 3 into the integration branch needs this.

## For phase 3 (wiring in)

Steps in `knowledge/recipes-classic/README.md`: merge the two additions files into the map and shop classes (rebuild
`shop.json`), `git mv` the 11 YAMLs into `knowledge/recipes/open/`, add a NOTICE section, point
`classic_staples_test.dart` at `open/`, rebuild `recipes.json`, update the counts in `romanian_staples_test.dart` and
`recipe_coverage_test.dart`. This branch already contains phase 3's branch as of cb0889c (merged to have the format and
checks).

## Blind spots
- **Not cooked.** Every recipe is "checked, not yet cooked"; taste rests on the consensus of rated versions, not on a
  cook-test.
- **Romanian not read by a native speaker** (an LLM's, reviewed by LLMs).
- **Some versions unread:** hosts still blocked (e.g. food.com, allrecipes.com, romaniatv.net, antena3.ro,
  thebossykitchen.com, adihadean.ro) were dropped or marked unverified, not counted as read.
- **Fetched texts may be excerpts:** the critic did not re-verify every consensus-table cell against complete pages.
- **Borș salt** has no reviewed upper bound, so the two borș soups are sides and never planned; a borș label survey
  would allow a bound.
- **Copy check** is a word-run comparison against the texts read; it cannot see sources nobody read.
- **Legal:** "dish and method free, wording protected" is the secondary-source premise of 0008, not a court ruling.

## Orchestrator review of b063718 (2026-12-17): three findings, fixed
1. Zacuscă lacked the 2-hour cooling rule (the biggest batch). Now: spread in shallow boxes and in the fridge within 2
   hours, in RO and EN; salată de vinete lacked it too and now says "within 2 hours of roasting". New test: every
   cooked dish (hob, oven, slow cooker or steamer) states the 2-hour rule in both languages; it fails when zacuscă's is
   removed (checked).
2. The references linked an online scan of Sanda Marin's *Carte de bucate* whose licence is unclear (the book is
   likely in copyright until 2031). Every link is removed; the entries cite title, recipe number and page, and say
   the copy read is not linked. The other links all go to the recipe sites' own pages (and Wikipedia); no other
   copy of a book is linked.
3. Zacuscă RO: "Coace-i, întorcându-i" (masculine, for the aubergines and peppers together).

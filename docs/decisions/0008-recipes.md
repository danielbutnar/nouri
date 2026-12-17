# 0008. Recipes

- **Status:** Accepted (2026-12-16); **under review**. The basis "no licensed recipe dataset exists" was never researched (Daniel spotted it). Searched on 2026-12-16 (research/recipes/README.md). The core decision holds, the basis is corrected below, and ~~one question for Daniel is open (the share-alike lane)~~ *(answered 2026-12-16 by "Daniel's choices on sources" and "Daniel's direction" below: established collections, open ones first; nothing is open for Daniel)*. **New requirement (Daniel, 2026-12-16):** the goal is 10,000–15,000 recipes, each checked for taste as well as nutrition, because untested written recipes may taste bad. Points 1–2 are reopened. Research running: research/recipes/q1–q4.
- **Daniel's criteria (2026-12-16):** a recipe qualifies if (1) its ingredients can be found in Romania and (2) it tastes genuinely good. The cuisine does not matter in itself. Sources: a mix of database and in-house recipes is fine, but every one must be extremely high quality. Aim for a big number, because people with few liked meals or with restrictions need enough choices left after filtering.
- **Depends on:** 0002 (Romania first; Orthodox fasting; cost core), 0004 (files, checked automatically), 0006 (food data)

## What we are deciding
Where recipes come from, how many there are at launch, and how they connect to the safety rules. In v1, 5,931 generated recipes felt like near-copies.

## Decision (Daniel, on the recommendations)
1. **Curated recipes, written in-house.** Real dishes, written properly: ingredients in grams (with household measures), real steps with timers, both languages (RO and EN). Romanian staples and fast-day (*de post*) versions first, then everyday European dishes. **Corrected basis (research/recipes/, verified):** openly licensed recipe data exists, but it is small, mostly English and share-alike (CC BY-SA 4.0): UniTools has 501 recipes, 8 of them Romanian or Moldovan; English Wikibooks has about 3,900 pages, about 6 of them Romanian. The large datasets (RecipeNLG, Recipe1M, Food.com) are research-only or scraped, and the only Romanian set (`recipes-ro`) was scraped from a blog. No open, gram-based Romanian set exists, so writing our own is still the only route to Romanian staples, *de post* versions, grams and RO+EN. EU and Romanian law very likely leave the dish and method free; the wording, photos and any substantial part of a recipe database are protected. Rules: write in our own words and quantities; the reviewer checks that no text is copied from a known source; nothing research-only, non-commercial (NC) or scraped goes into the repo. Wikidata (CC0) is used as the checklist of real Romanian dishes. User-added recipes are left for later.
2. **About 150 recipes at launch**, enough for varied weekly plans across breakfasts, lunches, dinners and snacks, including fast-day versions. The collection grows steadily after launch. Quality comes before quantity.
3. **Every recipe is tagged for the safety rules, and the tags are computed and checked:**
   - computed from ingredients (0006): nutrients per serving, EU 14 allergens, gluten-free status, potassium and vitamin K bands, tyramine flag, cost per serving (estimated Romanian prices);
   - set by hand where they can't be computed: fast-day type (strict / oil allowed / fish allowed), pregnancy-safe (e.g. no raw egg, unpasteurised cheese or liver), meal type, cooking time, equipment;
   - checked automatically on every change (schema, every ingredient exists in the food data, hand-set tags consistent with ingredients: e.g. a recipe tagged "strict fast" with dairy fails the build).
4. **Review:** Claude writes each recipe; an independent reviewer agent checks it (culinary sense, quantities, steps, translations, tags) before it ships (0002 #13).

- **Daniel's choices on sources (2026-12-16):**
  1. **Baseline:** open-source recipe collections (for example on GitHub) that are good on quality and taste come first. A deeper search is running in research/recipes/q5-github-open.md. More recipes are added on top over time.
  2. **Food.com rated collection: use it privately (Daniel's call, a grey area).** The data has no licence. Daniel accepts the risk for a private app for about five people. Conditions:
     - It lives in the private store, never in the public repo.
     - Only well-rated recipes with many reviews, whose ingredients are available in Romania.
     - Quantities are converted to grams and the steps rewritten in Nouri's own words.
     - Each recipe keeps a source field.
     - It is removed before any publication.
  3. **No paid sources for now.**

## Premises
| Premise | Source | Status |
|---|---|---|
| No open Romanian, gram-based recipe set with a clear licence exists | research/recipes/a, b + independent check | verified (searched; ro.wikibooks size unconfirmed, host blocked) |
| Open sets are small and share-alike | UniTools LICENSE/README, Wikibooks footer | verified |
| Dish and method are not protected; wording and databases are | Law 8/1996 Art. 9(a); Directive 96/9/EC Art. 3, 7; CJEU Infopaq | secondary (no court has ruled on recipes) |
| ~150 recipes are enough for varied weekly plans | design estimate | unresearched (checked when the planner is built) |

## Consequences
- Recipes are files in the repo (like `knowledge/`), compiled into the app at build time with the food data.
- The planner can trust the tags: it never offers a recipe that breaks a person's rules (allergies, medicines, pregnancy, fasting day).
- Next: the recipe file format and a first batch, written once the food data build exists.

## Daniel's direction (2026-12-16, after the open-source search q5)

- **Established recipes, not our own.** Daniel: "we don't necessarily want to create recipes on our own. We want something which is already established … we know it tastes good, and we know it's okay." Point 1 ("written in-house") is replaced. Nouri's recipes come from established collections with evidence of taste: ratings and reviews, a test kitchen, or long community use.
- **Exception (Daniel, 2026-12-17): classic Romanian staples with no permissive source.** For the dishes phase 3 could not source (criterion 2), Claude writes the classic recipe as the consensus of several well-rated established versions (read, never copied), in its own words, grams, RO and EN, labelled "classic recipe, Nouri's version", with those versions listed as references; an independent reviewer checks authenticity, copying and food safety. In-house recipes otherwise stay excluded.
- **Tasty and healthy, in that order of proof.** Taste must be shown by the source (well rated by many people). Health comes from Nouri's engine: choosing among proven recipes, portions, and swaps.
  - Any change for health is small and recorded, for example less oil or a side of salad.
  - A changed recipe is marked as changed.
  - The original stays available, so the taste evidence still applies to what the user cooks.
- **Behaviour science does the switching.** Getting people from what they eat now to healthier dishes is done with the behaviour plan already accepted in 0012: small steps, familiar dishes first, gradual swaps. It is not done by inventing new recipes.
- **Sources, as Daniel already chose:**
  1. Open collections with a quality signal first (research/recipes/q5-github-open.md: open-recipe-corpus, Wikibooks, UniTools, based.cooking and the small cooked-many-times sets).
  2. The Food.com rated collection for private use, with the conditions recorded above.
  3. No paid sources.
- **Consequence for "about 150 at launch" (point 2).** The launch set is drawn from these sources by the quality filter, not written. Its size follows from how many recipes pass the filter.

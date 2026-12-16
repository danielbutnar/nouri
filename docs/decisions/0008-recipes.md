# 0008. Recipes

- **Status:** Accepted (2026-12-16); **under review**: the basis "no licensed recipe dataset exists" was never actually researched (Daniel spotted it). Search running: research/recipes/.
- **Depends on:** 0002 (Romania first; Orthodox fasting; cost core), 0004 (files, checked automatically), 0006 (food data)

## What we are deciding
Where recipes come from, how many there are at launch, and how they connect to the safety rules. In v1, 5,931 generated recipes felt like near-copies.

## Decision (Daniel, on the recommendations)
1. **Curated recipes, written in-house.** Real dishes, written properly: ingredients in grams (with household measures), real steps with timers, both languages (RO and EN). Romanian staples and fast-day (*de post*) versions first, then everyday European dishes. The research said no licensed recipe dataset was found (§7.2), but no area actually searched for one; being checked in research/recipes/. User-added recipes and open-licence sources are left for later.
2. **About 150 recipes at launch**, enough for varied weekly plans across breakfasts, lunches, dinners and snacks, including fast-day versions. The collection grows steadily after launch. Quality comes before quantity.
3. **Every recipe is tagged for the safety rules, and the tags are computed and checked:**
   - computed from ingredients (0006): nutrients per serving, EU 14 allergens, gluten-free status, potassium and vitamin K bands, tyramine flag, cost per serving (estimated Romanian prices);
   - set by hand where they can't be computed: fast-day type (strict / oil allowed / fish allowed), pregnancy-safe (e.g. no raw egg, unpasteurised cheese or liver), meal type, cooking time, equipment;
   - checked automatically on every change (schema, every ingredient exists in the food data, hand-set tags consistent with ingredients: e.g. a recipe tagged "strict fast" with dairy fails the build).
4. **Review:** Claude writes each recipe; an independent reviewer agent checks it (culinary sense, quantities, steps, translations, tags) before it ships (0002 #13).

## Consequences
- Recipes are files in the repo (like `knowledge/`), compiled into the app at build time with the food data.
- The planner can trust the tags: it never offers a recipe that breaks a person's rules (allergies, medicines, pregnancy, fasting day).
- Next: the recipe file format and a first batch, written once the food data build exists.

# 0006. Food data

- **Status:** Accepted (2026-12-15)
- **Depends on:** 0002 (Romania first, EU-ready; cost is core), 0004 (knowledge format), research/README.md §7.1, research/verification/v6-legal-licences.md

## What we are deciding
Where nutrient data for foods comes from, how packaged products work, and where the data lives.

## Decision (Daniel, on the research's recommendations)
1. **Basic foods: CIQUAL 2025 as the base, USDA FoodData Central to fill gaps.**
   - CIQUAL (ANSES, France; Ciqual 2025, published 19 Nov 2025): about 3,000 EU foods. Free, open access; **the source must be cited** (licence name not found; "Etalab" unconfirmed). EU foods match Romania better than US ones.
   - USDA FoodData Central: public domain (CC0 1.0, confirmed). Used only for nutrients CIQUAL lacks (e.g. vitamin K for warfarin/acenocoumarol users). Never use USDA values for fortified US grain products for Romanian foods.
   - Every food records which source each nutrient came from.
2. **Packaged foods: Open Food Facts, looked up live by barcode**, with a local cache of what the user scans. Nouri's own food file stays separate from Open Food Facts data, so the ODbL share-alike duty isn't triggered. Missing Romanian products can be added back to Open Food Facts. Crowd data varies in quality: label nutrients as "from the package label (Open Food Facts)". API limits: about 100 product reads/min, 10 searches/min per IP.
3. **The basic food database ships inside the app** as a compact file, built by a script from CIQUAL and USDA, versioned and checked automatically like the knowledge files (0004). Logging and planning work fully offline.

## Also part of food data
- **Romanian dishes** (sarmale, mămăligă, ciorbă, zacuscă and fast-day versions) are built from ingredients (0008), since no open Romanian food table exists.
- **Specialist lists**, curated from the research into knowledge files with sources: caffeine in drinks (incl. Romanian brands), vitamin K bands, potassium and phosphate additives, oxalate and purines, tyramine, mineral-water sodium (from producer labels; "low sodium" only below 20 mg/L), and FODMAP from published lists (Monash data is paid: not now, per 0002).
- **Prices** (cost is core, 0002): estimated Romanian price per ingredient, kept in its own versioned file and dated; no scraping. Monitorul Prețurilor only with permission.

## Consequences
- Write the build script that turns CIQUAL 2025 and USDA FDC downloads into Nouri's food file, with checks (units, missing values, source per nutrient).
- Watch for EFSA's harmonised EU food composition database; switch if it opens.
- The v1 ingredient table (81 foods) is not reused.

## Open follow-up (Daniel, 2026-12-16)
Logging a dish by name ("ciorbă de burtă") needs a solution for **portion size** (small or big bowl) and **dish variant** (several kinds; home or restaurant; with smântână or bread). Research running: research/logging/.
- Daniel's idea (2026-12-16): use Romanian restaurants as a data source. Menus list grams, so Nouri can compute calories itself from its own standard recipe for that dish scaled to the menu's grams, even when the menu shows no calories. Bulk scraping is out (site terms, EU database right). Legitimate methods are being researched in research/logging/l4-restaurant-data.md.
- Daniel (2026-12-16): he wants real prices from the big Romanian supermarkets, refreshed weekly, across all food types. Sources to check: the Competition Council price monitor, and how existing Romanian price apps get their data. The method must stay within each site's terms and the law. Research running: research/prices/.

# 0006. Food data

- **Status:** Accepted (2026-12-15)
- **Depends on:** 0002 (Romania first, EU-ready; cost is core), 0004 (knowledge format), research/README.md §7.1, research/verification/v6-legal-licences.md
- **Audit corrections (2026-12-16):** facts corrected and premises added from research/decision-audit/food-medicine-data.md; log in research/decision-audit/applied.md. The structure (EU base table, bundled offline, Open Food Facts live by barcode) is unchanged.
- **Pending item resolved (2026-12-16):** Fineli before USDA, which the audit had added and Daniel had not confirmed, was decided from the evidence at Daniel's request, with a licence gate, a fortification guard and reviewed food matches (point 1).

## What we are deciding
Where nutrient data for foods comes from, how packaged products work, and where the data lives.

## Decision (Daniel, on the research's recommendations)
1. **Basic foods: CIQUAL 2025 as the base; gaps filled from Fineli, then USDA FoodData Central.** *(Corrected 2026-12-16.)*
   - CIQUAL (ANSES, France; Ciqual 2025, published 19 Nov 2025): **3,484 foods and 74 constituents** (ANSES news, snippet), in Excel and XML. Licence: **Etalab Licence Ouverte 2.0** (recherche.data.gouv record doi:10.57745/RDMHWY; secondary, record page blocked), so reuse is allowed with credit; **the source must be cited** (ANSES and the DOI). EU foods match Romania better than US ones.
   - **CIQUAL 2025 already has vitamin K1 and K2, iodine, vitamin D, B12 and folate (DFE, with added folic acid separated)** (secondary: two independent parsers of its constituent list). The earlier reason for USDA ("vitamin K, which CIQUAL lacks") was wrong. How many foods actually have a value for each nutrient is unknown.
   - **The build script first counts what CIQUAL is missing**, per nutrient and per food. Only then are gaps filled, per food and nutrient, **first from Fineli** (Finland, THL) **and then from USDA FoodData Central** (public domain, CC0 1.0; secondary). *Decided 2026-12-16 from the evidence, at Daniel's request ("this shouldn't be my decision"); it replaces the earlier "needs Daniel's confirmation" marker.* Three conditions are part of the rule:
     - **Licence gate, as a recorded fact.** `knowledge/` holds a licence record for Fineli: licence name, source URL, date read, who read it, and the quoted text. The build uses Fineli only if that record exists, comes from the Fineli/THL site itself (not a third-party snippet) and says CC BY 4.0 or an equally open, attribution-only licence. The script also compares any licence file in the download with the record and fails the build if they differ. **Until a person opens fineli.fi and fills in the record, gaps come from USDA, as accepted** (fineli.fi was not reachable from the research sessions, so the CC BY 4.0 licence is still secondary).
     - **Fortification and feed guard.** No foreign table fills a nutrient whose value depends on that country's fortification or farming. Skip Fineli for vitamin D in milk and fat spreads, and for iodine in dairy, eggs, bread and salt; skip USDA for folic acid in grain products (the existing rule). Those cells stay empty and are flagged for a specialist or Romanian source. Salt and bread iodine look for a Romanian value first (Romania's iodised-salt rule: unverified here).
     - **Reviewed food matches.** Every CIQUAL-to-Fineli and CIQUAL-to-USDA match used for a gap fill is listed in `knowledge/` as a reviewed pair. No automatic fuzzy name matching, because a wrong match (raw vs cooked, fortified vs plain) does more harm than an empty cell.
     - The order, the guard list and the match pairs live in the build config in `knowledge/` (0004), not in code. In the app, a food's detail view shows the source of each nutrient; the user can enter their own value (for example from a pack label) or pick the other available source, and their value wins for them only, marked "your value". If Fineli is used, its credit line ships with the app.
     - **Evidence:** EU tables fit Romanian foods better than US ones, the reason CIQUAL was chosen (logging/README Q8 recommends Fineli "after confirming the licence"; audit food-medicine-data.md item 7; grade C, reasoning). Fineli was used to compute iodine intakes in a published study (Aumeistere 2022, PMID 35159411; indirect evidence of coverage); vitamin K coverage unverified. The guard extends 0006's accepted US-grain rule; the Finnish fortification facts are unverified this session.
     - **Revisit when:** the first gap-count run shows Fineli fills under about 5% of gaps for every key nutrient (then drop it for simplicity); the licence read at source says anything other than attribution-only; an open Romanian or Bulgarian table appears. Nutrients neither table has (caffeine, oxalate, purines, tyramine) come from the specialist lists below. Never use USDA values for fortified US grain products for Romanian foods.
   - Every food records which source each nutrient came from.
2. **Packaged foods: Open Food Facts, looked up live by barcode**, with a local cache of what the user scans. Nouri's own food file stays separate from Open Food Facts data, so the ODbL share-alike duty isn't triggered. Missing Romanian products can be added back to Open Food Facts. Crowd data varies in quality: label nutrients as "from the package label (Open Food Facts)". **API limits (corrected 2026-12-16, Open Food Facts API docs fetched that day): 15 product reads a minute and 10 searches a minute per IP address; no search-as-you-type; API v2 is deprecated, use v3.** The limits apply per user only when calls come from the user's device, so **Open Food Facts is called from the phone, never through a Nouri server.** It must be tested in iPhone Safari (web app, 0010): browser access (CORS) was fixed by Open Food Facts in 2026 but not tested from Nouri, and barcode scanning in a home-screen web app is untested.
3. **The basic food database ships inside the app** as a compact file, built by a script from CIQUAL and the gap sources (Fineli, once its licence record exists, then USDA), versioned and checked automatically like the knowledge files (0004). Logging and planning work fully offline.

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/food-medicine-data.md (F1–F18).

| Premise | Source | Status |
|---|---|---|
| CIQUAL 2025: 3,484 foods, 74 constituents, Excel and XML | ANSES news 19/11/2025; data.gouv metadata mirror (snippets) | secondary |
| CIQUAL licence is Etalab Licence Ouverte 2.0 | recherche.data.gouv doi:10.57745/RDMHWY; Zenodo 17550133 (search results) | secondary |
| CIQUAL lacks vitamin K | constituent list via two third-party parsers | wrong: CIQUAL 2025 has K1 and K2 (secondary); per-food coverage unresearched |
| EU foods match Romania better than US foods | none | unresearched (low risk) |
| USDA FoodData Central is public domain (CC0) | USDA API guide (snippet); read at source on fdc.nal.usda.gov, "Licensing" section, 2026-12-17, quote in knowledge/food/sources.yaml | **checked at source** (2026-12-17) |
| Fineli is CC BY 4.0 | University of Helsinki page (snippet); fineli.fi not reachable from the 2026-12-16 sessions | secondary; the build uses Fineli only after a person records the licence from fineli.fi (decided 2026-12-16) |
| Fineli covers the nutrients CIQUAL lacks | Aumeistere 2022, PMID 35159411 (iodine intakes computed from Fineli; abstract) | secondary, indirect; vitamin K unresearched; the first gap-count run measures it |
| No open Romanian food composition table exists | web and PubMed searches (0 hits), INFOODS | secondary (searched; negative result) |
| EFSA's EU food composition database is not usable yet | EFSA page (opened 2026-12-16) | verified |
| Open Food Facts licences: ODbL / DbCL / CC BY-SA | Open Food Facts API docs source (fetched 2026-12-16) | verified |
| Open Food Facts limits: 15 reads/min, 10 searches/min per IP | Open Food Facts API docs (fetched 2026-12-16) | verified |
| Open Food Facts works from the iPhone web app | Dart SDK source (web mode); CORS issues closed 2026 | secondary (not tested from a browser) |
| Many Romanian products in Open Food Facts | ro.openfoodfacts.org pages (snippets: 14,719 with Romanian text) | secondary |
| Keeping Nouri's food file separate avoids ODbL share-alike | Open Food Facts support page (snippet) | secondary (reasonable privately) |
| "Low sodium" water below 20 mg/L | Directive 2009/54/EC (EUR-Lex not opened) | secondary |

## Also part of food data
- **Romanian dishes** (sarmale, mămăligă, ciorbă, zacuscă and fast-day versions) are built from ingredients (0008), since no open Romanian food table exists.
- **Specialist lists**, curated from the research into knowledge files with sources: caffeine in drinks (incl. Romanian brands), vitamin K bands, potassium and phosphate additives, oxalate and purines, tyramine, mineral-water sodium (from producer labels; "low sodium" only below 20 mg/L), and FODMAP from published lists (Monash data is paid: not now, per 0002).
- **Prices** (cost is core, 0002): estimated Romanian price per ingredient, kept in its own versioned file and dated; no scraping. Monitorul Prețurilor only with permission. *(Superseded 2026-12-16 by "Prices: Daniel's override" below: real weekly prices collected politely from the monitor, no permission email.)*

## Consequences
- Write the build script that turns CIQUAL 2025 and the gap-source downloads (Fineli once its licence record exists; USDA FDC) into Nouri's food file, with checks (units, missing values, source per nutrient).
- EFSA's harmonised EU food composition database: **checked 2026-12-16, dashboard only, no download or licence, and Romania is not included**. Re-check every six months; switch if it opens.
- Before publishing: a local or bundled Open Food Facts extract is an ODbL database (share-alike) and carries Open Food Facts' "no assurances" disclaimer.
- The v1 ingredient table (81 foods) is not reused.

## Open follow-up (Daniel, 2026-12-16)
Logging a dish by name ("ciorbă de burtă") needs a solution for **portion size** (small or big bowl) and **dish variant** (several kinds; home or restaurant; with smântână or bread). Research running: research/logging/.
- Daniel's idea (2026-12-16): use Romanian restaurants as a data source. Menus list grams, so Nouri can compute calories itself from its own standard recipe for that dish scaled to the menu's grams, even when the menu shows no calories. Bulk scraping is out (site terms, EU database right). Legitimate methods are being researched in research/logging/l4-restaurant-data.md.
- Daniel (2026-12-16): he wants real prices from the big Romanian supermarkets, refreshed weekly, across all food types. Sources to check: the Competition Council price monitor, and how existing Romanian price apps get their data. The method must stay within each site's terms and the law. Research running: research/prices/.
- **Prices: Daniel's override (2026-12-16).** Daniel decided that Nouri may collect a weekly baseline from the Competition Council's price monitor (Monitorul Prețurilor) without first asking for permission. His reasons: the project is personal, non-commercial and used by about five people, and businesses already do this. Claude advised asking first (EU database right Art. 7(5) has no private-use exception for digital databases). Daniel accepts the remaining risk. Conditions Claude keeps:
  - The collection is polite: weekly, rate-limited, honours robots.txt and any technical block, and never gets around access controls.
  - The data goes in the private store, never in the public repo.
  - Each price shows its date and source.
  - It stops if the Council or a retailer objects.
  - Retailer websites whose terms explicitly forbid copying (Carrefour, Mega Image, Profi) are not collected from.
  - The permission email to the Council stays drafted, in case Nouri is ever published.

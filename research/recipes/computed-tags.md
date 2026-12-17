# Computed tags of a recipe serving: thresholds and sources

Written 2026-12-17 for phase 3 (0008 point 3 "computed from ingredients: … potassium and vitamin K bands, tyramine flag, cost per serving"; 0006 specialist lists; 0007; 0013 Q8). Code: `packages/engine/lib/src/recipes/computed_tags.dart`; tests: `packages/engine/test/computed_tags_test.dart`. These tags are facts about a dish, not advice to a person: nothing here diagnoses (0003), and no tag is shown as a warning to someone who has given no medicine or condition.

## What was looked for, and what exists

- **No per-serving band for potassium or vitamin K exists in Nouri's research** (searched `research/` on 2026-12-17: areas/05, areas/06, verification/v3, p-medicines). The research gives daily figures only: vitamin K affects INR "mainly when intake changes are large or intake >150 µg/day" (areas/06 A1, Violi 2016, PMID 26962786); potassium limits in kidney disease are a clinician's numbers (areas/05 point 1; 0003 part 7). So the bands below are a documented, conservative design choice (grade C), not a clinical limit.
- **Band rule chosen:** the EU labelling convention for "a significant amount": 15 % of the nutrient reference value (NRV) per portion is moderate, twice that (30 %) is high. Sources: Regulation (EU) No 1169/2011 Annex XIII Part A (NRVs: potassium 2,000 mg, vitamin K 75 µg; point 2: 15 % of the NRV is a significant amount) and Regulation (EC) No 1924/2006 Annex ("high" = at least twice "source of"). **Not re-read at source in this session** (eur-lex is not reachable from this machine); the figures are the well-known published values and must be checked by a person before release.

| Tag | Moderate from | High from | Very high from | Evidence |
|---|---|---|---|---|
| Potassium per serving | 300 mg | 600 mg | (none) | EU NRV 2,000 mg × 15 % / 30 % (C) |
| Vitamin K1 per serving | 11.25 µg | 22.5 µg | 150 µg | EU NRV 75 µg × 15 % / 30 %; 150 µg = the daily intake above which an INR effect was seen (areas/06 A1, [1]) (C) |

- **Unknown is never low.** A sum with a line that has no value is a floor: it gets a band only if the floor already reaches "high" (it can only be higher); otherwise the band is "not known". A vitamin K1 floor that is high but not very high is shown as "high or more" and is refused by the "no very high vitamin K1" rule: the lines with no value could carry it over 150 µg (review 2026-12-17). On the 111 public recipes (2026-12-17): vitamin K1 low 30, moderate 8, high 30, very high 6, not known 37; potassium low 18, moderate 23, high 68, not known 2.
- **Vitamin K2 is not in the band.** CIQUAL 2025 + USDA give K2 for 175 of 3,484 foods (K1: 1,580), so a K2 sum would almost always be a floor. The band is named "vitamin K1" and the app says K2 is not counted. The research's vitamin K rule is about dietary intake from greens (K1) and about K2 supplements, which are not food (areas/06 A1, A2).

## Tyramine flag

- **Source:** research/areas/06 A8 (classic MAO inhibitors: "aged cheese, cured/fermented meat, tap beer, soy sauce in large amounts, spoiled leftovers"; Van den Eynde, Gillman, Blackwell 2022, PMID 35721816, DOI 10.64719/pb.4434, a review: tyramine varies widely within a food category and modern foods are lower than old tables say) and A9 (linezolid, Cantarini 2004, PMID 15521893). PubMed metadata and abstract of Van den Eynde 2022 were re-read on 2026-12-17; PMC gave no full text, so its food tables were not read.
- **Food-list ids flagged** (`tyramineFoods`): aged and matured cheeses (cașcaval, smoked cheese, parmesan, cheddar, gouda, emmental, blue cheese, burduf), dry-cured and fermented meats (salami, smoked sausage, pastramă), soy sauce, tempeh, sauerkraut, beer. The food list cannot tell aged from young cheese, a small from a large amount of soy sauce, or tap from bottled beer, so the flag is set on presence (stricter than the source; 0003 may be tightened). **Sauerkraut and tempeh are not in A8's wording**: they are on classic MAOI lists as fermented foods and are added to be strict; no amount data were read for them. A food made of a flagged food is flagged through it (sarmale contain sauerkraut).
- **Not flagged, with reason:** cooked or fresh cured meats (ham, bacon, bologna, frankfurters: not "aged or fermented" in A8), fresh and brined cheeses (no source here says they are risky; the review's abstract says modern cheeses are mostly low), borș (fermented bran: no tyramine data found), wine (not named in A8), spoiled leftovers (not a recipe property).
- On the public recipes: 33 of 111 flagged, mostly for soy sauce (2026-12-17).

## Cost per serving

- From a loaded private price pack only (`nouri-prices/1`, 0013 Q8); the public build has none, so the app shows no price. Per ingredient line (not optional, not water): the grams the recipe uses as bought × the class's lowest unit price at the person's chosen chain; per serving. Not the till total of whole packs (that is the shop list's job, 0013 Q10). A line whose class has no price at that chain makes the cost "not known" (the priced part is kept but not shown as the cost). Shown as an estimate with the collection date and the source, never "what you pay" (Q8).
- Grade C design choice; no behaviour evidence of its own beyond Q8 (cost is core, 0002 #15; a dated estimate with its source).

## Wiring to medicine and condition rules

`RecipeFoodRule` (avoid tyramine; no very high or unknown vitamin K1; no high or unknown potassium) maps research/areas/06 rules 6, 1 and 7 to a dish predicate that only removes dishes. **No medicine is mapped to a rule yet**: 0007's bundled medicine list is not in and medicines are typed names, so the app passes no rule and the planner's medicine predicate stays empty. The 0007 slice adds the INN → rule mapping.

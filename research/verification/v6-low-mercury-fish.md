# V6: Low-mercury fish for pregnancy and breastfeeding (0003 part 5)

Verification date: 2026-12-17. Read by an agent; not yet re-checked by a person.

**Why this note exists.** 0003 part 5 limits fish in pregnancy and breastfeeding to "low-mercury kinds", and its gap says the list is unsourced. Until now `lowMercuryFishTaxa` (`packages/engine/lib/src/recipes/facts.dart`) has been empty, so every fish and seafood line is `PregnancyHazard.fishNotKnownLowMercury`. That is safe on mercury, but it removes a food the authorities recommend in pregnancy. This note sources a list and maps it onto Nouri's food-list ids and CIQUAL foods. **Fail closed:** only LOW may go into `lowMercuryFishTaxa`. NOT_LOW and UNKNOWN keep the hazard.

## Access note (read first)

- **Read in full:** two papers through the PubMed/PMC tools, (A) Taylor et al. 2018 (PMC6033312) and (B) EFSA 2026 (PMC12895293). Two EFSA web pages, (C) and (D), were fetched with curl from efsa.europa.eu, and the quotes below were checked against the downloaded HTML.
- **Could not be read here** (host blocked or not resolvable in this container; no workaround tried):
  - fda.gov and epa.gov: the FDA/EPA "Advice about Eating Fish" chart, including the 2021 revision.
  - The EFSA Journal on Wiley (efsa.onlinelibrary.wiley.com, HTTP 403): the NDA opinion 2014;12(12):3761 and the Scientific Committee statement 2015;13(1):3982. Neither is indexed in PubMed (searched by DOI and by title).
  - Copies of the FDA chart on wicworks.fns.usda.gov and deq.nd.gov (DNS blocked).
  - aesan.gob.es (Spain's advice PDF).
  - eur-lex (Regulation (EU) 2022/617 / 2023/915 annex).
  - ansvsa.ro.
- **What stands in for them:**
  - The FDA/EPA species lists come from (A), a peer-reviewed table that reproduces the January 2017 FDA/EPA chart word for word.
  - The 2014 and 2015 EFSA findings come from (A) (Table 1), from (B) (Introduction) and from EFSA's own press page (C).
  - The EU maximum-level groups come from (B) (Appendix A, built on Regulation (EU) 2022/617).
- **Romania:** no ANSVSA or Romanian Ministry of Health advice on fish and mercury was found through reachable sources. One web search (2026-12-17) returned only Romanian news articles that retell EFSA. They are not used. Romania took part in the EFSA survey (B), but it is not among the 10 countries listed with updated national advice (B, Appendix F).

## Sources and exact lines

### (A) Taylor CM, Emmett PM, Emond AM, Golding J. A review of guidance on fish consumption in pregnancy: is it fit for purpose? Public Health Nutr 2018;21(11):2149–2159. PMID 29576029, PMC6033312, doi:10.1017/S1368980018000599. Read 2026-12-17 (full text, PMC).
Table 2 and Table 3 reproduce the US FDA/EPA 2017 guidance (ref. [25] there). Quoted lines:
- US weekly advice: "For women of childbearing age (16–49 years) and especially during pregnancy and breast-feeding: Eat 2–3 servings per week†† from ‘Best choices’ or 1 serving per week†† from ‘Good choices’ list". Footnote ††: "A serving is defined as 4 oz for an adult (about 110 g)."
- **Best choices:** "‘Best choices’. Eat 2–3 servings/week: anchovy, Atlantic croaker, Atlantic mackerel, black sea bass, butterfish, catfish, clam, cod, crab, crawfish, flounder, haddock, hake, herring, lobster (American and spiny), mullet, oyster, Pacific chub mackerel, perch (freshwater and ocean), pickerel, plaice, pollock, salmon, sardine, scallop, shad, shrimp, skate, smelt, sole, squid, tilapia, trout (freshwater), tuna (canned light – includes skipjack), whitefish, whiting".
- **Good choices:** "‘Good choices’. Eat 1 serving/week: bluefish, buffalo fish, carp, Chilean sea bass/Patagonian toothfish, grouper, halibut, mahi mahi/dolphinfish, monkfish, rockfish sable fish, sheepshead, snapper, Spanish mackerel, striped bass (ocean), tilefish (Atlantic Ocean), tuna (albacore/white tuna, canned and fresh/frozen), tuna (yellowfin), white croaker/pacific croaker".
- **Choices to avoid** (Table 3, 2017): "Tilefish from the Gulf of Mexico", "Shark ∙ Swordfish ∙ King mackerel ∙ Marlin ∙ Orange roughy ∙ Bigeye tuna". Also: "Additional warning on large carp, catfish, trout and perch caught by family and friends: check with state advisories".
- EFSA 2014 (Table 1, citing EFSA NDA 2014): "About 1–2 servings per week up to 3–4 servings per week in pregnancy associated with better neurodevelopmental outcomes in offspring compared with no consumption."
- EFSA 2015 (Table 1): "Women of childbearing age should gain benefits of eating fish by increasing the consumption of species lower in Hg but not exceed the tolerable weekly intake of 1·3 µg/kg body weight per week".
- EU national lists, as reproduced in Table 2 (EU member states only):
  - France 2016, pregnancy and breastfeeding. "Do not eat": "Shark, lamprey, swordfish, marlin, siki". "Limit to 150 g per week": "monkfish or angler fish, Atlantic wolf-fish, bonito, eels and elvers, emperor, orange roughy, rosy soldierfish, grenadier, Atlantic halibut, megrim, mullet, pike, plain bonito, poor cod, Portuguese dogfish, rays (skate), redfish, Atlantic sailfish, silver and black scabbardfish, sea bream, pandora, black or striped escolar, oilfish, snake mackerel, sturgeon, tuna, etc."
  - Spain, pregnancy. "Do not eat": "Swordfish, fresh tuna, pike, shark ∙ Raw fish, smoked fish, oysters, clams, raw mussels".
  - Netherlands 2015: "Predatory fish such as sharks, king mackerel, swordfish, tilefish, tuna (except canned tuna)".
  - Germany 2013: "Carnivorous fish such as tuna and swordfish".
  - Sweden 2008, limit 2–3 times a year: "Atlantic halibut, burbot, perch, pike, pikeperch, ray, shark, swordfish, tuna (fresh/frozen)". The Baltic-origin items are marked as cadmium, lead, PCB or dioxin advice, not mercury. Sweden's "Safe to eat" list includes "Alaska pollock, anchovies, blue mussels, canned tuna, catfish, cod, crab (white flesh), crayfish, … haddock, hake, herring (including pickled), … lobster, mackerel, plaice, prawns, saithe, salmon, trout, sardines, scallops, … tilapia, whitefish".
  - Finland, do not eat: "Pike". Limit: "Fish from the Baltic Sea, such as salmon, trout and large Baltic herrings (>17 cm), should not be eaten more than once or twice per month".
  - Denmark, avoid: "Large predatory fish such as tuna, rockfish, halibut, escolar, swordfish, herring, shark, perch, pike and pikeperch"; also "Canned white tuna or albacore".
  - Ireland 2004: "Shark, swordfish, marlin".
  - Italy 2016: "1–2 up to 3–4 servings of fish per week; prefer small fish such as sardines, mackerel and anchovies". During breastfeeding: "2 servings of fish per week".
- Non-EU European lists in the same table (recorded, not used as EU limit lists):
  - UK: avoid "Shark, swordfish, marlin". Limit oily fish "to not more than two portions per week (oily fish includes fresh tuna, salmon, trout, mackerel, herring, sardines, pilchards)". Limit other fish "(dogfish (rock salmon), sea bass, sea bream, turbot, halibut, crab)".
  - Norway: avoid "Shrimp, Greenland halibut >3 kg, freshwater fish (pike, perch >25 cm, trout >1 kg, char >1 kg), exotic fish (hai, swordfish, skater, fresh tuna), fish liver". Also avoid "brown crab meat", marked as cadmium, lead, PCB or dioxin advice.
  - Iceland.

### (B) EFSA (Bearth A, et al.). Frequency of consumption of different fish, crustacean and mollusc species contributing to methylmercury exposure and consumer awareness of national advice on their consumption. EFSA Journal 2026;24(2):e9865. PMID 41696490, PMC12895293, doi:10.2903/j.efsa.2026.9865. Read 2026-12-17 (full text, PMC).
- EFSA 2015 statement, as summarised in the Introduction: "to achieve the benefits of fish consumption associated with 1–4 fish servings per week and to protect against neurodevelopmental toxicity of methylmercury, the consumption of fish/seafood species with a high content of mercury should be limited (EFSA Scientific Committee, 2015)."
- DG SANTE information note, as quoted there: "when consuming species with a high methylmercury content, only a few numbers of servings (< 1–2) can be eaten on a weekly basis."
- EU maximum levels (Regulation (EU) 2022/617): "fish species are divided into three categories according to the ML: 1.0 mg/kg of wet weight (26 species), 0.5 mg/kg of wet weight (crustaceans and fish species for which the ML is not set to 1.0 or 0.3 mg/kg of wet weight) and 0.3 mg/kg of wet weight (cephalopods, marine gastropods and 19 fish species)."
- Appendix A ("Pre-defined fish and other seafood categories based on their ML of mercury"). It covers the 38 surveyed species, not the full annex.
  - **ML 1.0 mg/kg:** Bonito; Cusk-eel; Emperor, Orange Roughy, Rosy Soldierfish; Grenadier; Halibut; Kingklip; Marlin; Megrim; "Mullet (Red mullet, Surmullet)"; Pike; Plain bonito; Poor cod; Sail fish; Scabbard fish; "Seabream (Axillary seabream, Blackspot seabream), Pandora/Common pandora"; Shark; "Snake mackerel, Oilfish, Butterfish or Escolars"; Sturgeon; Swordfish; "Tuna (e.g. also in sushi)"; "Canned tuna"; "Fresh tuna".
  - **ML 0.5:** "Crustaceans (prawns, shrimps, lobsters etc.)", Eels, Anglerfish, Rays, "Redfish/Ocean perch".
  - **ML 0.3:** Anchovy, Atlantic herring, Carp, Mackerel, European plaice, European sprat, Pollock, "Saithe, Coalfish", Salmon, Trout, "Sardine or Pilchard", Sole, "Molluscs (mussel, squid, octopus etc.)".
- National advice summary: "Predatory fish like shark, swordfish, tuna etc. were proposed to be avoided or consumed in limited quantities. Instead fish and seafood with a low mercury ML such as anchovies, sardines, salmon, etc. were suggested to be consumed more often."
- A knowledge item that EFSA scores as correct: "‘Predator fish like tuna, swordfish, cod, whiting and pike, are a major source of mercury in the diet’". The opposite item, which EFSA scores as wrong: "‘Fatty/oily fish such as salmon and trout are the highest contributors to mercury in the diet’".

### (C) EFSA press release "Fish: scenarios indicate benefits versus risks", 22 January 2015. https://www.efsa.europa.eu/en/press/news/150122. Read 2026-12-17 (curl).
- "This particularly applies to countries where fish/seafood species with a high mercury content – such as swordfish, pike, tuna and hake – are consumed regularly."
- "recommended weekly intakes of fish of between 1-2 servings and 3-4 servings" (wording as returned by the page reader; the full sentence ties these intakes to benefits for child neurodevelopment and adult heart health).

### (D) EFSA news "Fish and seafood consumption in the EU: awareness of dietary advice on mercury", 12 February 2026. https://www.efsa.europa.eu/en/news/fish-and-seafood-consumption-eu-awareness-dietary-advice-mercury. Read 2026-12-17 (curl).
- "Most national authorities in the EU recommend 1-2 portions per week of fish and seafood species with higher mercury limits (1.0 mg/kg of fish wet weight), or 3-4 portions of species with lower mercury limits (0.5 mg/kg or 0.3 mg/kg of fish)."
- "Pregnant women are often advised to replace their intake … of large fish with smaller fish containing less mercury." (The ellipsis marks a glossary tooltip in the page.)
- "Examples of these species are large predator fish such as shark, swordfish, and tuna (bigeye and bluefin)".

## Servings per week (pregnancy and breastfeeding)

| Source | Advice |
|---|---|
| FDA/EPA 2017, via (A) | 2–3 servings a week from Best choices, or 1 from Good choices; adult serving 4 oz (about 110 g); applies in pregnancy **and breastfeeding** |
| EFSA NDA 2014, via (A) | about 1–2 up to 3–4 servings a week in pregnancy, linked to better child neurodevelopment |
| EFSA SC 2015, via (B) and (C) | 1–4 servings a week, while limiting species high in mercury |
| EU national authorities, via (D) | 1–2 portions a week of ML 1.0 species, or 3–4 of ML 0.5/0.3 species |
| DG SANTE, via (B) | species high in methylmercury: fewer than 1–2 servings a week |
| Italy, via (A) | pregnancy 1–2 up to 3–4; breastfeeding 2 servings a week |

**For the engine (proposal for the code slice):**
- Plan only LOW lines, up to **3 servings a week** of about 110–150 g. Three is the overlap of FDA 2–3 and EFSA 1–4, and it stays inside the 3–4 that EU authorities allow for lower-ML species.
- Never plan NOT_LOW or UNKNOWN lines in pregnancy or breastfeeding. A planned weekly cap is a tightening, which 0003 allows.
- Optional, stricter: at most 2 oily-fish servings a week (salmon, trout, mackerel, sardines, anchovies). This matches the UK cap, which is about pollutants other than mercury and comes from outside the EU. No EU source read here requires it.

## Rule used for the mapping

- **LOW** requires both:
  1. The species is on a sourced low-mercury list: FDA/EPA **Best choices** (A), or the EU **ML 0.3** group (B, Appendix A; 0.5 for crustaceans, which (D) counts among the "lower mercury limits").
  2. It is on **no** EU or EFSA limit or avoid list. These are the EU ML 1.0 group (B); EFSA's named examples (C, D, and the scored item in B); and the EU member-state lists in (A) (France, Spain, Netherlands, Germany, Sweden, Finland, Denmark, Ireland). It must also not be on the FDA/EPA Good choices or Avoid lists.
- **NOT_LOW:** on any limit or avoid list, or on no low list.
- **UNKNOWN:** the id is generic, mixes species, or its Romanian or English name could mean a species that is not LOW.
- Not counted as limit lists:
  - Origin-only or size-only advisories for wild Baltic or freshwater fish (Finland, Sweden, Norway). They are about where a fish was caught or how big it is, not the species; FDA keeps the same split ("fish caught by family and friends").
  - Items marked as cadmium, lead, PCB or dioxin advice.
  - Raw-only items, such as Spain's "raw mussels". Raw fish is the existing `undercookedMeatOrFish` hazard.
  - Non-EU lists (UK, Norway, Iceland). These are recorded per row.
- Listeria (cold-smoked fish) is a separate existing hazard and is not touched here.

## Mapping: Nouri food-list ids (`packages/engine/lib/src/food/taxonomy_data.dart`)

| Food-list id | RO / EN | Class | Why (source line) |
|---|---|---|---|
| fish-seafood, freshwater-fish, sea-fish, preserved-fish, crustaceans, molluscs | group ids | UNKNOWN | Generic. A line with only a CIQUAL fish food and no taxon also stays UNKNOWN (the engine checks the taxon). |
| trout | Păstrăv / Trout | **LOW** | (A) Best: "trout (freshwater)". (B) ML 0.3: "Trout". On no EU species limit list. Finland lists "rainbow trout" under "Eat a variety of fish". Origin-only advisories (Finland Baltic trout; Norway freshwater trout >1 kg) are not species lists. |
| carp | Crap / Carp | NOT_LOW | (A) Good choices: "carp" (1 serving a week only), although (B) puts it at ML 0.3. |
| pike | Știucă / Pike | NOT_LOW | (B) ML 1.0 "Pike". (C) "swordfish, pike, tuna and hake". Spain, Finland and Denmark avoid; France and Sweden limit. |
| catfish | Somn / Catfish | UNKNOWN | Romanian "somn" is the wels catfish (*Silurus glanis*), a large predator. FDA's Best "catfish" is not species-specific and FDA warns about "large … catfish". |
| zander | Șalău / Zander | NOT_LOW | Sweden limits "pikeperch"; Denmark avoids "pikeperch". |
| bony-fish | Pește cu oase multe | UNKNOWN | Mixes bream, crucian carp and others. |
| sturgeon | Sturion / Sturgeon | NOT_LOW | (B) ML 1.0 "Sturgeon"; France limits it. |
| salmon | Somon / Salmon | **LOW** | (A) Best: "salmon". (B) ML 0.3: "Salmon". (B) "anchovies, sardines, salmon, etc. were suggested to be consumed more often". Sweden "Safe to eat: … salmon". Baltic-origin salmon advisories (Finland, Sweden, Denmark) are about origin and pollutants, not mercury species lists. |
| tuna | Ton / Tuna | NOT_LOW | (B) ML 1.0 "Tuna"; (D) "tuna (bigeye and bluefin)"; (C) "tuna". It is generic, so it is not canned light or skipjack. |
| cod | Cod / Cod | NOT_LOW | Fail closed. (A) Best "cod", but EFSA scores as correct "Predator fish like tuna, swordfish, cod, whiting and pike, are a major source of mercury in the diet" (B). Recheck if the full Regulation 2022/617 annex places cod at 0.3. |
| hake | Merluciu / Hake | NOT_LOW | (C) EFSA 2015 names "swordfish, pike, tuna and hake" as species with a high mercury content. FDA Best conflicts, so fail closed. |
| pollock | Pollock / Alaska pollock | **LOW** | (A) Best: "pollock". (B) ML 0.3: "Pollock". Sweden safe: "Alaska pollock". Its alias "cod negru" means saithe, which is also ML 0.3: (B) "Saithe, Coalfish". |
| mackerel | Macrou / Mackerel | **LOW** | (A) Best: "Atlantic mackerel", "Pacific chub mackerel". (B) ML 0.3: "Mackerel". In Romania, "macrou" means *Scomber*. King mackerel (Avoid) and Spanish mackerel (Good) are other genera, and the Romanian name does not cover them. |
| herring | Hering / Herring | NOT_LOW | Denmark lists "herring" among predatory fish to avoid (A). FDA Best and EU ML 0.3 conflict, so fail closed. The alias "scrumbie de dunare" is Pontic shad, a different species. Recheck the Danish wording at source. |
| sardines | Sardine / Sardines | **LOW** | (A) Best: "sardine". (B) ML 0.3: "Sardine or Pilchard". Italy: "prefer small fish such as sardines". |
| anchovies | Hamsii / Anchovies | **LOW** | (A) Best: "anchovy". (B) ML 0.3: "Anchovy". Sweden safe: "anchovies". |
| sprats | Șprot / Sprats | UNKNOWN | (B) ML 0.3 "European sprat" would make it LOW, but the alias "stavrid" (horse mackerel, *Trachurus*) is on no low list. It becomes LOW if "stavrid" is split out. |
| sea-bass | Lup de mare / Sea bass | NOT_LOW | European sea bass is on no low list. FDA's Best "black sea bass" is *Centropristis*, a different fish, and FDA lists striped and Chilean sea bass as Good. The UK (non-EU) limits it. |
| sea-bream | Doradă / Sea bream | NOT_LOW | France limits "sea bream". (B) ML 1.0 lists several seabreams. |
| plaice | Cambulă / Flatfish | UNKNOWN | (A) Best "plaice", "sole" and (B) ML 0.3 "European plaice", "Sole" would qualify, but the alias "calcan" (turbot) is on no low list and the UK limits turbot. Megrim is also a flatfish (ML 1.0). It becomes LOW if limited to plaice, sole and flounder. |
| smoked-salmon | Somon afumat | **LOW (mercury only)** | Salmon, as above. The `coldSmokedFish` listeria hazard stays. |
| smoked-mackerel | Macrou afumat | **LOW (mercury only)** | Mackerel, as above. The smoking method is a question for the listeria rule, not for this note. |
| canned-tuna | Ton din conservă | NOT_LOW | (B) ML 1.0 lists "Canned tuna". The kind is not stated: only "tuna (canned light – includes skipjack)" is Best, and canned albacore is Good, avoided by Denmark. |
| fish-roe | Icre | UNKNOWN | Mixes pike roe, carp roe and sturgeon caviar. |
| surimi | Surimi | UNKNOWN | Species not stated. |
| fish-fingers | Degețele de pește | UNKNOWN | Species not stated. Only Sweden's safe list names them. |
| shrimp | Creveți / Prawns | **LOW** | (A) Best: "shrimp". (B) ML 0.5 "Crustaceans (prawns, shrimps, lobsters etc.)", which (D) counts as "lower mercury limits". Sweden safe: "prawns". Norway's (non-EU) avoid list in (A) starts with "Shrimp"; recheck that at source. |
| crab | Crab / Crab | **LOW** | (A) Best: "crab". (B) ML 0.5 crustaceans. Sweden safe: "crab (white flesh)". The cadmium advisory on brown crab meat (Norway, non-EU) is not about mercury; the UK (non-EU) limits crab. |
| lobster | Homar / Lobster | **LOW** | (A) Best: "lobster (American and spiny)", which covers "langustă" (spiny lobster). (B) ML 0.5. Sweden safe: "lobster". |
| crayfish | Raci / Crayfish | **LOW** | (A) Best: "crawfish". (B) ML 0.5 crustaceans. Sweden safe: "crayfish". |
| mussels | Midii / Mussels | ~~**LOW**~~ UNKNOWN (independent review, 2026-12-17) | Not clearly LOW, so refused. Mussels are on no FDA/EPA list. (B) Appendix A puts "Molluscs (mussel, squid, octopus etc.)" in its 0.3 column, but (B)'s own text gives 0.3 only to "cephalopods, marine gastropods and 19 fish species" and 0.5 to the rest, so bivalves are not clearly 0.3; the 0.5 group is not a low list under this note's rule (it holds eels, anglerfish and rays, which France limits). Sweden's "blue mussels" (safe) is one national list. Becomes LOW if the Regulation 2022/617 annex, read at source, puts bivalves at 0.3. |
| squid | Calamar / Squid | **LOW** | (A) Best: "squid". (B) ML 0.3 cephalopods. The alias "sepie" (cuttlefish) is also a cephalopod. |
| octopus | Caracatiță / Octopus | **LOW** | (B) ML 0.3 "cephalopods" and "Molluscs (… octopus …)". On no limit list. |
| clams | Scoici / Clams | NOT_LOW | Spain lists "oysters, clams" without "raw" (A). FDA Best "clam" conflicts, so fail closed. |
| oysters | Stridii / Oysters | NOT_LOW | Spain lists "oysters" (A). |
| snails | Melci / Snails | UNKNOWN | Land snails; no mercury list read covers them. |

**LOW ids (14):** trout, salmon, pollock, mackerel, sardines, anchovies, smoked-salmon, smoked-mackerel, shrimp, crab, lobster, crayfish, squid, octopus.

**Recipe lines today** (`knowledge/recipes/**`):
- `finnish-salmon-soup` ciqual:26036 "Salmon, raw, farmed", taxon salmon: **LOW** (cooked in the soup).
- `spaghetti-alla-puttanesca` ciqual:26694 "Anchovy, fillets, salted, in olive oil", taxon anchovies: **LOW**.

No other recipe line is fish or seafood by taxon or CIQUAL group.

## Independent review (2026-12-17)

Re-read (A) and (B) in full through the PMC tools; eur-lex (Regulation 2022/617) still returned nothing readable.
- **Mussels and cockles moved from LOW to UNKNOWN** (see the mussels row): the 0.3 placement of bivalves contradicts (B)'s own text, and they are on no FDA/EPA list. Scallops stay LOW on (A) Best "scallop" alone.
- **Missed in (A), Table 1:** the International Federation of Gynecology and Obstetrics (2015) advises "Avoid … cold smoked seafood; undercooked or raw fish" and "Limit intake of bass, carp, Alaskan cod, halibut, mahi mahi, freshwater perch, monkfish, sea trout and snapper to 1–2 meals per week". It supports the smoked-fish refusal and NOT_LOW carp, sea bass and cod. "Sea trout" is the sea-run brown trout, not the freshwater trout of (A) Best and the CIQUAL farmed and rainbow trout foods; "Alaskan cod" is read as Pacific cod, not Alaska pollock. Both readings are this review's own, not sourced.
- **Also in (A), Table 2:** Germany "Do not eat … Smoked fish"; Finland "Raw-cured or smoke-cured fish, raw fish"; Iceland "Raw fish, cured fish, cold-smoked fish". Salted anchovy fillets are salt-cured: the engine allows them (puttanesca cooks them in the sauce) because only "marinated", "carpaccio" and similar names are refused by name. Recorded as a blind spot.
- **Mixed dishes** (CIQUAL groups outside 0405–0409 and 0904 whose name says fish or seafood, such as "Pizza, tuna" or "Sandwich, baguette, smoked salmon") are now fish lines whose species this list does not cover, so they are refused in pregnancy and while breastfeeding even under a LOW id.

## What could not be checked

1. **The FDA/EPA chart itself** (fda.gov blocked). The lists come from its 2017 version, reproduced in (A). The October 2021 revision was not read. A web-search summary says the Best list still begins "Anchovy, Atlantic croaker, Atlantic mackerel, Black sea bass, Butterfish, Catfish, Clam, Cod". That summary is not verified.
2. **EFSA 2014 (3761) and 2015 (3982) full texts** (Wiley 403; not in PubMed). Read only through (A), (B) and (C).
3. **The full annex of Regulation (EU) 2022/617 / 2023/915** (eur-lex not reached). (B) Appendix A lists only 38 surveyed species, so cod, hake and haddock have no ML read here.
4. **National advice at source**: AESAN (Spain, DNS blocked); Denmark, France, Sweden and Finland (not tried after the block rule). The Danish "herring" and Norwegian "Shrimp" entries come from (A)'s translation and are unconfirmed.
5. **Romania (ANSVSA, Ministry of Health)**: nothing found through reachable sources.
6. **Species names**: how Romanian names map to species (somn, scrumbie, stavrid, calcan, cod negru) is this note's own judgment, not sourced.

## Appendix: every CIQUAL fish and seafood food in `app/assets/data/foods.json`

These are the 299 foods in CIQUAL subgroups 0405–0409 and 0904. The engine's mercury rule checks the food-list id (taxon), not the CIQUAL code. This table is for the code slice and for future recipe lines. It applies the same rule to the CIQUAL English name and was generated by a name-keyword pass, then reviewed. Its reasons are short forms of the table above:
- "EU ML 1.0" means (B) Appendix A.
- "France limit list" means (A) Table 2.
- A LOW row's reason names the species row above that carries its source line.

Fish oils are UNKNOWN: they are not a fish serving, and no source was read for them.

| CIQUAL | Class | Name (CIQUAL EN) | Reason |
|---|---|---|---|
| 8059 | UNKNOWN | Rillettes, crab, prepacked | species not stated or mixed |
| 8080 | UNKNOWN | Rillette, fish, prepacked | species not stated or mixed |
| 8081 | UNKNOWN | Rillettes, salmon, prepacked | species not stated or mixed |
| 8082 | UNKNOWN | Rillettes, tuna, prepacked | species not stated or mixed |
| 8083 | UNKNOWN | Rillettes, mackerel, prepacked | species not stated or mixed |
| 8290 | UNKNOWN | Taramasalata, with smoked salmon, prepacked | species not stated or mixed |
| 8291 | UNKNOWN | Fish terrine, prepacked | species not stated or mixed |
| 8292 | UNKNOWN | Seafood terrine, with or without fish, prepacked | species not stated or mixed |
| 8293 | UNKNOWN | Taramasalata, with cod eggs, prepacked | species not stated or mixed |
| 10000 | LOW | Winkle, cooked | marine gastropod |
| 10001 | LOW | Squid, raw | cephalopod |
| 10002 | UNKNOWN | Squid fritter, Roman-style, prepacked | species not stated or mixed |
| 10003 | LOW | Scallop, with coral, raw | scallop |
| 10004 | LOW | Scallop, with coral, cooked | scallop |
| 10005 | LOW | Flaked crab and/or decorticated crab leg, canned, drained | crab |
| 10006 | LOW | Grey shrimp, boiled | shrimp |
| 10007 | LOW | Shrimp or prawn, boiled | shrimp |
| 10008 | UNKNOWN | Snail, raw | species not matched to a list |
| 10009 | LOW | Lobster, boiled/cooked in water | lobster |
| 10010 | LOW | Lobster, raw | lobster |
| 10011 | NOT_LOW | Oyster, raw | Spain avoid list |
| 10012 | UNKNOWN | Norway lobster or scampi, breaded, fried | species not stated or mixed |
| 10013 | UNKNOWN | Mussel, boiled/cooked in water | bivalve: ML 0.3 not clear (see mussels row); was LOW before the independent review |
| 10014 | UNKNOWN | Mussel, common, raw | bivalve: ML 0.3 not clear (see mussels row); was LOW before the independent review |
| 10015 | LOW | Spiny lobster, raw | lobster |
| 10016 | LOW | Cuttlefish, raw | cephalopod |
| 10017 | NOT_LOW | Clam, raw | Spain avoid list |
| 10018 | LOW | Octopus, common, raw | cephalopod |
| 10019 | LOW | Whelk, raw | marine gastropod |
| 10020 | LOW | Whelk, cooked | marine gastropod |
| 10021 | LOW | Shrimp or prawn, raw | shrimp |
| 10022 | LOW | Spiny lobster, boiled/cooked in water | lobster |
| 10023 | UNKNOWN | Shrimp fritters | species not stated or mixed |
| 10024 | UNKNOWN | Norway lobster, raw | species not matched to a list |
| 10025 | LOW | Crab, boiled/cooked in water | crab |
| 10026 | UNKNOWN | Mediterranean mussel, raw | bivalve: ML 0.3 not clear (see mussels row); was LOW before the independent review |
| 10027 | NOT_LOW | Clam, boiled/cooked in water | Spain avoid list |
| 10028 | UNKNOWN | Mussel, canned in brine, drained | bivalve: ML 0.3 not clear (see mussels row); was LOW before the independent review |
| 10030 | LOW | Crayfish, raw | crayfish |
| 10031 | LOW | Crayfish, cooked | crayfish |
| 10033 | LOW | Prawn, "bouquet", wild, boiled | shrimp |
| 10034 | UNKNOWN | Cockle, cooked | bivalve: ML 0.3 not clear (see mussels row); was LOW before the independent review |
| 10035 | NOT_LOW | Pacific oyster, raw | Spain avoid list |
| 10036 | NOT_LOW | European oyster, raw | Spain avoid list |
| 10037 | LOW | Squid, boiled/cooked in water | cephalopod |
| 10038 | LOW | Shrimp or prawn, frozen, raw | shrimp |
| 10039 | LOW | Crab, raw | crab |
| 10041 | LOW | Abalone or ormer or sea ear, raw | marine gastropod |
| 10042 | UNKNOWN | Snail in parsley butter, prepacked, cooked | species not matched to a list |
| 10043 | UNKNOWN | Crustacean or mollusc (average) | species not stated or mixed |
| 10044 | UNKNOWN | Norway lobster, boiled/cooked in water | species not matched to a list |
| 10045 | LOW | Scallop, without coral, raw | scallop |
| 10048 | LOW | American or Canadian sea scallop, without coral, raw | scallop |
| 10049 | LOW | Peru sea scallop, without coral, raw | scallop |
| 10057 | LOW | Spinous spider crab, boiled/cooked in water | crab |
| 10061 | LOW | White shrimp or tropical shrimp (rose), boiled | shrimp |
| 10062 | LOW | Tropical tiger prawn, boiled | shrimp |
| 10064 | LOW | Pinkspotted shrimp, boiled | shrimp |
| 10074 | LOW | Winkle, raw | marine gastropod |
| 10079 | LOW | Octopus, common, cooked | cephalopod |
| 10080 | UNKNOWN | Seafood, cooked, frozen | species not stated or mixed |
| 10081 | UNKNOWN | Mussels, in Catalan-style sauce or marinade (tomatoes), canned, drained | bivalve: ML 0.3 not clear (see mussels row); was LOW before the independent review |
| 10084 | LOW | Squid, fried or pan-fried, with fat | cephalopod |
| 10086 | LOW | Shrimp or prawn, peeled, boiled, refrigerated, prepacked | shrimp |
| 10088 | LOW | Crayfish, peeled, cooked, refrigerated, prepacked | crayfish |
| 10089 | LOW | Grey shrimp, peeled, boiled, refrigerated, prepacked | shrimp |
| 10099 | UNKNOWN | Snail, without added fat, cooked | species not matched to a list |
| 10100 | LOW | Shrimp or prawn, wild, boiled | shrimp |
| 10101 | LOW | Shrimp or prawn, farmed, boiled (average) | shrimp |
| 17630 | UNKNOWN | Cod liver oil | fish oil: not a fish serving, no source read |
| 17640 | UNKNOWN | Sardine oil | fish oil: not a fish serving, no source read |
| 17645 | UNKNOWN | Salmon oil | fish oil: not a fish serving, no source read |
| 17650 | UNKNOWN | Herring oil | fish oil: not a fish serving, no source read |
| 25433 | UNKNOWN | Caribbean-style fish fritters, fish acras, prepacked | species not stated or mixed |
| 25537 | LOW | Salmon carpaccio, with marinade, home-made | salmon |
| 25990 | NOT_LOW | Mahimahi, flesh, cooked | on no low-mercury list read |
| 25991 | NOT_LOW | Mahimahi, flesh, raw | on no low-mercury list read |
| 25992 | LOW | Salmon, smoked, with spices | salmon |
| 25993 | LOW | Salmon, smoked, marinated with dill and lemon | salmon |
| 25994 | LOW | Mackerel, grilled filet, canned in sauce, drained | mackerel |
| 25996 | LOW | Salmon, cooked (average) | salmon |
| 25997 | NOT_LOW | Cod, cooked (average) | EFSA 2026: cod, whiting named as major mercury source |
| 25998 | NOT_LOW | Atlantic herring, smoked | Denmark avoid list |
| 25999 | LOW | Anchovy, fillets, rolled with capers, salted, in oil, semi-preserved, drained | anchovy |
| 26000 | LOW | Anchovy, fillets, marinated in oil, semi-preserved, drained | anchovy |
| 26001 | NOT_LOW | American bass, raw | on no low-mercury list read |
| 26002 | UNKNOWN | European plaice, breaded, fried | species not stated or mixed |
| 26003 | LOW | European plaice, steamed | plaice/sole |
| 26004 | UNKNOWN | Lump roe, semi-preserved | species not stated or mixed |
| 26005 | UNKNOWN | Caviar, semi-preserved | species not stated or mixed |
| 26006 | LOW | Alaska pollock, raw | pollock |
| 26008 | LOW | Haddock, steamed | haddock |
| 26009 | NOT_LOW | Atlantic halibut, raw | EU ML 1.0 species |
| 26010 | NOT_LOW | Atlantic herring, marinated, or rollmops, prepacked | Denmark avoid list |
| 26011 | NOT_LOW | Atlantic herring, raw | Denmark avoid list |
| 26012 | NOT_LOW | Atlantic herring, fried | Denmark avoid list |
| 26013 | NOT_LOW | Atlantic herring, smoked, canned in brine | Denmark avoid list |
| 26014 | NOT_LOW | Atlantic herring, grilled/pan-fried without added fat | Denmark avoid list |
| 26015 | LOW | Saithe, cooked | saithe |
| 26016 | UNKNOWN | Lemon sole, breaded, fried | species not stated or mixed |
| 26017 | UNKNOWN | Lemon sole, steamed | species not matched to a list |
| 26018 | NOT_LOW | Anglerfish, raw | France limit list / EU ML |
| 26019 | LOW | Mackerel, roasted/baked | mackerel |
| 26020 | LOW | Mackerel, fried | mackerel |
| 26021 | NOT_LOW | Whiting, fried | EFSA 2026: cod, whiting named as major mercury source |
| 26022 | NOT_LOW | Whiting, steamed | EFSA 2026: cod, whiting named as major mercury source |
| 26023 | NOT_LOW | Cod, roasted/baked | EFSA 2026: cod, whiting named as major mercury source |
| 26024 | NOT_LOW | Cod, salted, boiled/cooked in water | EFSA 2026: cod, whiting named as major mercury source |
| 26025 | NOT_LOW | Cod, steamed | EFSA 2026: cod, whiting named as major mercury source |
| 26026 | NOT_LOW | Mullet, roasted/baked | EU ML 1.0 species |
| 26027 | LOW | Pilchard, in tomato sauce, canned, drained | sardine |
| 26028 | UNKNOWN | Fish nuggets, breaded croquette, prepacked | species not stated or mixed |
| 26029 | UNKNOWN | Fish, breaded, frozen, raw | species not stated or mixed |
| 26030 | UNKNOWN | Fish, breaded, fried, prepacked | species not stated or mixed |
| 26031 | NOT_LOW | Ray, roasted/baked | France limit list / EU ML |
| 26033 | NOT_LOW | Nursehound or lesser spotted dogfish, cooked | EU ML 1.0 species |
| 26034 | LOW | European pilchard or sardine, in oil, canned, drained | sardine |
| 26035 | LOW | European pilchard or sardine, in tomato sauce, canned, drained | sardine |
| 26036 | LOW | Salmon, raw, farmed | salmon |
| 26037 | LOW | Salmon, smoked | salmon |
| 26038 | LOW | Salmon, steamed | salmon |
| 26039 | NOT_LOW | Tuna,  canned in brine, drained | tuna/bonito: EU ML 1.0 |
| 26040 | LOW | European pilchard or sardine, in olive oil, canned, drained | sardine |
| 26041 | NOT_LOW | Tuna, roasted/baked | tuna/bonito: EU ML 1.0 |
| 26042 | NOT_LOW | Turbot, wild, raw | France limit list / EU ML |
| 26043 | NOT_LOW | Cod, raw | EFSA 2026: cod, whiting named as major mercury source |
| 26044 | NOT_LOW | European hake, raw | EFSA 2015: high-mercury example |
| 26046 | UNKNOWN | Surimi, on sticks, in slices or grated, crab flavour | species not stated or mixed |
| 26047 | LOW | Saithe, frozen, raw | saithe |
| 26048 | NOT_LOW | Hake, fillet, frozen, raw | EFSA 2015: high-mercury example |
| 26051 | LOW | Mackerel, raw | mackerel |
| 26052 | NOT_LOW | Ray, raw | France limit list / EU ML |
| 26053 | NOT_LOW | Tuna, raw | tuna/bonito: EU ML 1.0 |
| 26055 | LOW | European plaice, raw | plaice/sole |
| 26056 | UNKNOWN | Cod roe, smoked, semi-preserved | species not stated or mixed |
| 26057 | UNKNOWN | Common dab, raw | species not matched to a list |
| 26058 | LOW | Common sole, raw | plaice/sole |
| 26059 | LOW | Common sole, steamed | plaice/sole |
| 26060 | LOW | Common sole, roasted/baked | plaice/sole |
| 26061 | LOW | Common sole, boiled/cooked in water | plaice/sole |
| 26062 | LOW | Common sole, fried | plaice/sole |
| 26063 | NOT_LOW | Spiny scorpionfish, raw | on no low-mercury list read |
| 26064 | NOT_LOW | Yellowfin tuna, raw | tuna/bonito: EU ML 1.0 |
| 26065 | LOW | European pilchard or sardine, raw | sardine |
| 26068 | NOT_LOW | Skipjack tuna, raw | tuna/bonito: EU ML 1.0 |
| 26069 | NOT_LOW | Atlantic bluefin tuna, raw | tuna/bonito: EU ML 1.0 |
| 26072 | NOT_LOW | European bass, raw | on no low-mercury list read |
| 26073 | NOT_LOW | Ray, cooked in an aromatic stock | France limit list / EU ML |
| 26074 | NOT_LOW | Nursehound or lesser spotted dogfish, raw | EU ML 1.0 species |
| 26075 | NOT_LOW | Atlantic bass, raw | on no low-mercury list read |
| 26076 | NOT_LOW | Albacore, raw | tuna/bonito: EU ML 1.0 |
| 26077 | NOT_LOW | Albacore, steamed under pressure | tuna/bonito: EU ML 1.0 |
| 26079 | LOW | Anchovy, raw | anchovy |
| 26080 | NOT_LOW | Gilthead seabream, wild, raw | France limit list / EU ML |
| 26081 | NOT_LOW | Anglerfish, grilled/pan-fried without added fat | France limit list / EU ML |
| 26082 | NOT_LOW | Swordfish, raw | EU ML 1.0 species |
| 26083 | LOW | Pond smelt, raw | smelt |
| 26084 | NOT_LOW | Megrim, raw | EU ML 1.0 species |
| 26085 | NOT_LOW | Surmullet or red mullet, raw | EU ML 1.0 species |
| 26086 | LOW | Mackerel, fillet, in tomato sauce, canned, drained | mackerel |
| 26087 | LOW | Mackerel, smoked | mackerel |
| 26088 | NOT_LOW | Gilthead seabream, raw, farmed | France limit list / EU ML |
| 26090 | LOW | Haddock, smoked | haddock |
| 26091 | NOT_LOW | Mullet, raw | EU ML 1.0 species |
| 26092 | UNKNOWN | Sea trout, raw | species not matched to a list |
| 26093 | NOT_LOW | Swordfish, roasted/baked | EU ML 1.0 species |
| 26094 | NOT_LOW | Turbot, roasted/baked | France limit list / EU ML |
| 26095 | NOT_LOW | Whiting, raw | EFSA 2026: cod, whiting named as major mercury source |
| 26096 | LOW | Mackerel, fillet, in mustard sauce, canned, drained | mackerel |
| 26097 | LOW | Mackerel, fillet in white wine, canned, drained | mackerel |
| 26098 | NOT_LOW | Cod, salted, dried | EFSA 2026: cod, whiting named as major mercury source |
| 26099 | NOT_LOW | Black seabream, raw | France limit list / EU ML |
| 26100 | NOT_LOW | Bogue, raw | on no low-mercury list read |
| 26101 | NOT_LOW | Bonito, raw | tuna/bonito: EU ML 1.0 |
| 26102 | LOW | Atlantic chub mackerel, raw | mackerel |
| 26103 | NOT_LOW | Common dentex, raw | on no low-mercury list read |
| 26104 | NOT_LOW | John dory, raw | on no low-mercury list read |
| 26106 | NOT_LOW | Red gurnard, raw | on no low-mercury list read |
| 26107 | NOT_LOW | Brown meagre, raw | on no low-mercury list read |
| 26108 | UNKNOWN | Capelin, raw | species not matched to a list |
| 26109 | NOT_LOW | Blackspot seabream, raw | EU ML 1.0 species |
| 26110 | NOT_LOW | Surmullet or red mullet, steamed | EU ML 1.0 species |
| 26111 | NOT_LOW | Salema, raw | on no low-mercury list read |
| 26113 | NOT_LOW | Horse mackerel, raw | on no low-mercury list read |
| 26119 | LOW | Salmon, canned, drained | salmon |
| 26120 | NOT_LOW | European hake, braised | EFSA 2015: high-mercury example |
| 26122 | LOW | Haddock, raw | haddock |
| 26123 | LOW | Mackerel, fillet (grilled or not grilled), canned in brine, drained | mackerel |
| 26124 | UNKNOWN | Whiting, breaded | species not stated or mixed |
| 26125 | NOT_LOW | Pacific cod, raw | EFSA 2026: cod, whiting named as major mercury source |
| 26126 | LOW | Haddock, grilled/pan-fried without added fat | haddock |
| 26127 | NOT_LOW | Conger, raw | on no low-mercury list read |
| 26128 | NOT_LOW | Roundnose grenadier, raw | EU ML 1.0 species |
| 26129 | UNKNOWN | Pollack, raw | species not matched to a list |
| 26130 | NOT_LOW | Ling, raw | France limit list / EU ML |
| 26133 | NOT_LOW | Pouting, raw | on no low-mercury list read |
| 26134 | LOW | Saithe, raw | saithe |
| 26135 | UNKNOWN | Lemon sole, raw | species not matched to a list |
| 26136 | LOW | European pilchard or sardine, grilled/pan-fried without added fat | sardine |
| 26141 | NOT_LOW | Cod liver, raw | fish liver (avoid lists: Norway, Iceland) |
| 26142 | NOT_LOW | Cod liver, canned, drained | fish liver (avoid lists: Norway, Iceland) |
| 26146 | NOT_LOW | Snapper, raw | on no low-mercury list read |
| 26147 | NOT_LOW | Snapper, cooked | on no low-mercury list read |
| 26148 | NOT_LOW | Spiny scorpionfish, steamed | on no low-mercury list read |
| 26151 | UNKNOWN | Trout roe, canned | species not stated or mixed |
| 26152 | LOW | Alaska pollock, smoked | pollock |
| 26153 | NOT_LOW | Largehead hairtail, raw | on no low-mercury list read |
| 26154 | NOT_LOW | Greenland halibut, raw | EU ML 1.0 species |
| 26157 | NOT_LOW | Crevalle jack, raw | on no low-mercury list read |
| 26159 | NOT_LOW | Bigeye scad, raw | on no low-mercury list read |
| 26161 | LOW | Salmon, wild, raw | salmon |
| 26162 | NOT_LOW | Shark, raw | EU ML 1.0 species |
| 26166 | NOT_LOW | Garfish, raw | on no low-mercury list read |
| 26168 | NOT_LOW | Lump fish, raw | on no low-mercury list read |
| 26170 | UNKNOWN | Freshwater bream, raw | species not matched to a list |
| 26171 | NOT_LOW | Arctic char, raw | on no low-mercury list read |
| 26172 | NOT_LOW | Spotted wolffish, raw | on no low-mercury list read |
| 26173 | LOW | European sprat, raw | sprat |
| 26174 | NOT_LOW | Turbot, raw | France limit list / EU ML |
| 26175 | LOW | European whitefish, raw | whitefish |
| 26177 | LOW | Anchovy, fillets, salted, in oil, semi-preserved, drained | anchovy |
| 26178 | NOT_LOW | Grouper, raw | on no low-mercury list read |
| 26179 | NOT_LOW | Albacore, in olive oil, canned, drained | tuna/bonito: EU ML 1.0 |
| 26180 | NOT_LOW | Tuna, whole slice, in sunflower oil, canned, drained | tuna/bonito: EU ML 1.0 |
| 26181 | NOT_LOW | Yellowfin tuna, canned in brine, drained | tuna/bonito: EU ML 1.0 |
| 26186 | LOW | Mackerel, marinated | mackerel |
| 26192 | LOW | Pollock, cooked | pollock |
| 26194 | NOT_LOW | Blue ling, raw | France limit list / EU ML |
| 26200 | UNKNOWN | Tonguesole, raw | species not matched to a list |
| 26201 | NOT_LOW | Turbot, farmed, raw | France limit list / EU ML |
| 26205 | NOT_LOW | Mediterranean bass, raw, wild | on no low-mercury list read |
| 26206 | NOT_LOW | Mediterranean bass, raw, farmed | on no low-mercury list read |
| 26208 | NOT_LOW | Anglerfish (Lophius budegassa), raw | France limit list / EU ML |
| 26210 | NOT_LOW | Golden redfish, raw | France limit list / EU ML |
| 26211 | LOW | Salmon, microwaved, farmed | salmon |
| 26213 | NOT_LOW | Grenadier, from any fishing spot, raw | EU ML 1.0 species |
| 26214 | NOT_LOW | Blue grenadier, raw | EU ML 1.0 species |
| 26217 | LOW | Salmon, boiled/cooked in water, farmed | salmon |
| 26219 | NOT_LOW | Tub gurnard, raw | on no low-mercury list read |
| 26222 | NOT_LOW | Black seabream, roasted/baked | France limit list / EU ML |
| 26223 | LOW | Coho salmon, raw | salmon |
| 26229 | LOW | Salmon, grilled/pan-fried without added fat | salmon |
| 26230 | LOW | Salmon, farmed, roasted/baked | salmon |
| 26231 | LOW | European pilchard or sardine, fillets without fishbone, in olive oil, canned, drained | sardine |
| 26232 | UNKNOWN | Atlantic herring, smoked, in oil | fish oil: not a fish serving, no source read |
| 26233 | NOT_LOW | Shallow-water Cape hake, frozen, raw | EFSA 2015: high-mercury example |
| 26234 | NOT_LOW | Ling, cooked | France limit list / EU ML |
| 26235 | NOT_LOW | Horse mackerel, lean (spring, summer), raw | on no low-mercury list read |
| 26236 | NOT_LOW | Horse mackerel, oily (autumn, winter), raw | on no low-mercury list read |
| 26237 | NOT_LOW | Atlantic herring, lean, raw | Denmark avoid list |
| 26238 | NOT_LOW | Atlantic herring, oily, raw | Denmark avoid list |
| 26239 | UNKNOWN | Surimi, filled with fresh cheese | species not stated or mixed |
| 26240 | UNKNOWN | Big-scale sand smelt (whole small fish), to fry, raw | species not matched to a list |
| 26241 | NOT_LOW | Blue shark, fillet, without skin, raw | EU ML 1.0 species |
| 26242 | NOT_LOW | Tuna, flaked, in tomato sauce, canned, drained | tuna/bonito: EU ML 1.0 |
| 26243 | NOT_LOW | Tuna, in Catalan-style or tomato sauce, canned | tuna/bonito: EU ML 1.0 |
| 26244 | NOT_LOW | Surmullet or red mullet, fillet with skin, frozen, raw (from Thailand or Senegal) | EU ML 1.0 species |
| 26245 | NOT_LOW | Tuna, flaked, in sunflower oil, canned, drained | tuna/bonito: EU ML 1.0 |
| 26247 | NOT_LOW | Greenland halibut, steamed | EU ML 1.0 species |
| 26248 | LOW | Common sole, grilled/pan-fried without added fat | plaice/sole |
| 26275 | UNKNOWN | Salmon roe, semi-preserved | species not stated or mixed |
| 26692 | LOW | Anchovy, fillets, marinated in oriental style (oil,chili pepper…), semi-preserved, drained | anchovy |
| 26693 | LOW | Anchovy, fillets, salted, in sunflower oil, semi-preserved, drained | anchovy |
| 26694 | LOW | Anchovy, fillets, salted, in olive oil, semi-preserved, drained | anchovy |
| 26695 | LOW | Salmon, wild, smoked | salmon |
| 26696 | LOW | Salmon, smoked, farmed | salmon |
| 26697 | LOW | European pilchard or sardine, in sunflower oil, canned, drained | sardine |
| 26698 | LOW | European pilchard or sardine, in peanut oil, canned, drained | sardine |
| 26700 | LOW | Anchovy, marinated, semi-preserved, drained (average) | anchovy |
| 26998 | UNKNOWN | Salmon trout, sautéed/pan-fried without added fat | species not matched to a list |
| 26999 | NOT_LOW | Eel, cooked (average) | France limit list / EU ML |
| 27000 | NOT_LOW | Eel, roasted/baked | France limit list / EU ML |
| 27001 | NOT_LOW | Eel, boiled/cooked in water | France limit list / EU ML |
| 27002 | NOT_LOW | Northern pike, roasted/baked | EU ML 1.0 species |
| 27003 | NOT_LOW | Carp, raw, farmed | FDA/EPA Good Choices (1/week) |
| 27004 | NOT_LOW | Carp, roasted/baked | FDA/EPA Good Choices (1/week) |
| 27005 | NOT_LOW | European perch, roasted/baked | limit/avoid lists Denmark, Sweden |
| 27006 | LOW | Trout, roasted/baked | trout |
| 27007 | LOW | Trout, steamed | trout |
| 27008 | LOW | Trout, raw, farmed | trout |
| 27009 | LOW | Rainbow trout, raw, farmed | trout |
| 27010 | NOT_LOW | European perch, raw | limit/avoid lists Denmark, Sweden |
| 27011 | NOT_LOW | Northern pike, raw | EU ML 1.0 species |
| 27012 | NOT_LOW | Sturgeon, raw | EU ML 1.0 species |
| 27014 | LOW | Rainbow trout, farmed, roasted/baked | trout |
| 27015 | LOW | Rainbow trout, farmed, steamed | trout |
| 27016 | NOT_LOW | Eel, raw | France limit list / EU ML |
| 27017 | UNKNOWN | Brown bullhead, raw | species not matched to a list |
| 27018 | UNKNOWN | Pangasius, filets, cooked | species not matched to a list |
| 27019 | LOW | Tilapia, raw | tilapia |
| 27021 | UNKNOWN | Salmon trout, raw | species not matched to a list |
| 27023 | NOT_LOW | Burbot, raw | limit/avoid lists Denmark, Sweden |
| 27024 | NOT_LOW | Pike-perch, raw | limit/avoid lists Denmark, Sweden |
| 27025 | NOT_LOW | Nile perch, raw | limit/avoid lists Denmark, Sweden |
| 27029 | LOW | Trout, smoked, farmed | trout |
| 27030 | NOT_LOW | European bass, roasted/baked | on no low-mercury list read |
| 27031 | NOT_LOW | Gilthead seabream, roasted/baked | France limit list / EU ML |
| 34500 | UNKNOWN | Frog, leg, raw | species not matched to a list |
| 34501 | UNKNOWN | Frog, leg, grilled/pan-fried without added fat | species not matched to a list |

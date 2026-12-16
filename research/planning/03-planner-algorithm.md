# Planning research, 03: the planner and shopping-list algorithm

Date: 2026-12-16. For decision 0013 (meal planning and shopping lists are required; plan period one week by default but changeable; the list accounts for what is at home).

**Question.** How should Nouri build meal plans and shopping lists? Meal-plan generation as constraint optimisation (nutrient targets; hard rules from safety, medicines, allergies and Orthodox fast days; budget; cooking time; variety; likes; pantry use-up; leftovers). What has been published on this (2015-2026) and how was it evaluated? How to keep it deterministic (0005: the engine owns every number; the language model may only explain). How to aggregate a shopping list (unit conversion, Romanian package sizes, rounding, splitting by store and price). How a plan adapts when the person does something else. **Output: a concrete architecture, the data it needs, and what to test.**

**Builds on, does not repeat:** `01-planning-evidence.md` (does planning help; horizon; flexibility; leftovers; cited **P1**), `02-pantry-tracking.md` (the pantry model: assumed staples, side-effect tracking, estimated freshness, pre-shopping check; cited **P2**), `research/behaviour/README.md` (**BEH**: low burden, no guilt, drop-out is normal), `research/prices/README.md` (**PRICES**: where prices may legally come from), decisions 0002, 0003, 0005, 0006, 0008, 0012, 0014.

**Method.** PubMed (MCP tool: search and abstracts) and web search on 2026-12-16. The web-fetch tool could not reach `arxiv.org`, `pmc.ncbi.nlm.nih.gov`, `icml.cc` or `edepot.wur.nl` in this session, so non-PubMed papers were seen only as search-result excerpts and are marked. No personal data was sent anywhere; searches used only generic terms.

**Grades** (as in BEH): **A** = meta-analyses of RCTs. **B** = RCTs or strong, consistent studies. **C** = observational, lab, computational/simulation studies, expert opinion, official texts read only as excerpts, or **my own design reasoning**. Marks: **[abstract]** = quoted verbatim from the PubMed abstract; **[excerpt]** = wording from a search-engine excerpt, page not opened; **[unverified]** = not confirmed in this session.

**One warning up front.** There is a lot of published *diet optimisation* (mostly linear programming for populations, schools and hospitals) and a growing pile of *"can a chatbot write a diet plan"* studies. There is almost **no published evaluation of an individual, app-based weekly planner with real users** that measures what Nouri cares about (do people cook the plan, keep planning, eat better). Every algorithmic study found here is evaluated **computationally** (feasibility, nutrient fit, cost, run time) or by **expert ratings**, so nearly every architectural choice below is grade C and has to be tested in Nouri itself (section 7).

---

## Summary

1. **Model the plan as dishes in slots, not grams of foods.** Classic diet linear programming gives food *amounts* that "meet nutrients" but are not meals; reviews say acceptability is the unsolved part ("no study has provided the ultimate solution to calculating acceptability", van Dooren 2018 [abstract]). Binary integer models that pick **whole dishes for day-slots** and **bound repetitions** handle variety and cultural fit "in a very natural way" (Benvenuti & De Santis 2020 [abstract]). Unconstrained optimisation produces absurd diets (one model raised some foods by "more than 800%" and was "deemed unfeasible", Eustachio Colombo 2019 [abstract]). Grade **C** (computational studies, consistent).
2. **Hard rules are filters, not penalties.** Allergens, medicine rules, pregnancy rules, fast-day type, "never again" dishes and upper limits are applied **before** optimisation and **re-checked after**; they can never be traded off. A 2026 prototype combining explicit dietetic rules with MILP showed "deterministic pathway selection … and explicit warnings when required information was unavailable" and that only 4.78% of all daily combinations met all constraints at ±6.5% energy tolerance (Marić 2026 [abstract]). Feasibility is scarce, so the planner must **say why** when it cannot satisfy something. Grade **C**.
3. **Language models must not plan the numbers.** Every evaluation of chatbot-written plans 2023-2026 found nutrient errors: "potential to produce harmful diets" with allergens (Niszczota 2023), >50% of one chatbot's plans off target energy by >20% (Kaya Kaçar 2025), systematic energy underestimation of ~695 kcal in adolescent plans (Bilen 2026), phosphorus and potassium underestimated for dialysis (Shi 2026), ketogenic plans "not reliable or safe" (Ajmera 2026), phenylalanine below prescription in 75% of PKU plans (Kulu 2026) [all abstract]. This strongly supports 0005: **the Dart engine selects recipes and computes all amounts; the model only explains reason codes and parses free text into structured requests.** Grade **B-** for "LLMs are unreliable at nutrient arithmetic" (many consistent evaluation studies, none an RCT).
4. **Recommended engine: deterministic, staged heuristic search in pure Dart, benchmarked against an exact solver offline.** No pure-Dart MILP solver was found (pub.dev has only native bindings: `glpk`, `osqp` [excerpt]). With 150 recipes now and 10,000-15,000 later (0008), a weekly plan is a combinatorial problem with ~21 slots × thousands of candidates. Metaheuristics gave solutions of similar quality to an exact method in less time in a menu-planning study (Bello 2020 [abstract]). So: filter → score → assemble the week with seeded, tie-broken local search → scale portions with a tiny bounded integer step → validate. In CI, run the same persona instances through an exact MILP solver (developer machine only) and track the optimality gap. Grade **C**.
5. **Shopping list = package-aware, pantry-aware aggregation.** Sum recipe grams per canonical ingredient, subtract what the pantry model says is at home (P2), convert to buyable units, and choose **package combinations** that cover the need with the least cost plus a waste penalty. The only published meal planner that models **discrete retail package sizes** found that weekly planning with package sizes reduces household waste and carbon (van Rooijen et al. 2024, Resour Conserv Recycl 205:107559 [excerpt]). EU law no longer fixes pack sizes for most foods (Directive 2007/45/EC [excerpt]), so Nouri needs **its own Romanian pack-size table**; Directive 98/6/EC makes shops show unit prices (per kg/L) [excerpt], which is the right price basis. Grade **C**.
6. **Variety is not "more is always better".** Greater variety within a meal raises intake (lab evidence consistent: Raynor & Epstein 2001; Raynor & Vadiveloo 2018 [abstract]); limiting variety in energy-dense snack foods reduced their intake (Raynor 2012 [abstract]). So the planner should **push variety in vegetables, fruit, legumes and protein sources across the week**, cap repeats of the same dish (except deliberate leftovers), and **not** add variety to energy-dense extras. Grade **B-/C**.
7. **When the person deviates, re-plan forward only, change as little as possible, and never compensate.** Re-planning is a "minimal perturbation" problem (El Sakkout & Wallace 2000, Constraints 5:359-388 [excerpt]): keep the remaining plan, keep ingredients already bought in use, and change the fewest future slots. **Energy is never lowered on later days to "make up" for a big meal** (0003 eating-disorder protections, BEH no guilt). Micronutrient gaps may only be closed by *adding* foods. Grade **C** (design, from 0003/0012 and P1).
8. **What to test:** hard-rule invariants with property-based tests over thousands of generated profiles; byte-identical output for identical inputs on Android, iOS and the test VM; persona golden plans (0010); infeasibility explanations; optimality gap vs exact solver; run time on a low-end phone; stability of re-plans; recipe coverage after filtering (checks the "150 recipes are enough" premise in 0008); list correctness against hand-made lists; and, with users, % planned meals cooked, swaps per plan, and whether people keep planning (P1).

---

## 1. Findings: optimisation approaches to diets and menus (2015-2026)

| # | Finding | Evidence (quoted where possible) | Grade |
|---|---|---|---|
| 1.1 | Linear programming is the standard tool for diet problems; constraints have grown from nutrients to cost, acceptability and environment; **acceptability is unsolved**. | Review of 52 papers: "Introducing acceptability constraints is recommended, but no study has provided the ultimate solution to calculating acceptability." van Dooren 2018, Front Nutr, PMID 29977894, doi:10.3389/fnut.2018.00048 [abstract] | C (narrative review) |
| 1.2 | Infeasibility is informative: it shows conflicts between recommendations, monotonous food patterns or missing nutrient-dense foods. | "If some constraints prove difficult to fulfill, this signals an incompatibility between nutrient recommendations, over-monotonous food-consumption patterns, an inadequate supply of nutrient-rich foods…" Gazan 2018, Adv Nutr, PMID 30239584, doi:10.1093/advances/nmy049 [abstract] (67 studies) | C |
| 1.3 | "Minimise deviation from what people already eat" is the common acceptability device. | FAO DietSolve: "Objective functions can vary, such as minimizing deviation from observed dietary patterns"; used by 8 countries. Wijesinha-Bettoni 2026, Food Nutr Bull, PMID 41117389, doi:10.1177/03795721251379976 [abstract]. Systematic review of LP complementary-feeding work: objectives included "minimize deviation between observed and modeled diets"; "All studies applied nutritional and acceptability constraints." Uzhir 2026, Nutrition, PMID 41176885, doi:10.1016/j.nut.2025.112983 [abstract]. Brazil: "Each food could progressively deviate 5g from the observed consumption averages until the models found a solution." Verly Junior 2021, PMID 34852164, doi:10.11606/s1518-8787.2021055003329 [abstract] | C |
| 1.4 | Without per-food bounds, optimisers produce unrealistic diets. | School food (Sweden): models without per-food limits "omitted entire food categories or increased the supply of some individual foods by more than 800% and were deemed unfeasible"; adding per-food and food-group-ratio limits fixed this at the cost of smaller gains. Eustachio Colombo 2019, IJERPH, PMID 31438517, doi:10.3390/ijerph16173019 [abstract] | C |
| 1.5 | **Binary integer programming over dishes** gives realistic, varied menus; variety is handled by bounding repetitions. | "meal plans consist of providing the sequence and composition of daily meals over a given period of time and each meal can be composed using dishes from a given set… acceptability can be explicitly taken into account in a very natural way, that is bounding the daily, weekly, or total repetitions of single dishes and of dishes in the same food groups." Benvenuti & De Santis 2020, Front Nutr, PMID 33240916, doi:10.3389/fnut.2020.562833 [abstract] (schools, nursing homes) | C |
| 1.6 | Goal programming (minimise weighted over/under-achievement of nutrient goals) suits "targets, not hard limits". | Paidipati 2021 used "linear, pre-emptive, and non-pre-emptive goal programming … to minimize the deviations of over and under achievements of specific nutrients" over 62 recipes. PMID 34360135, doi:10.3390/ijerph18157842 [abstract]. Also used in hospital menus (Ehsanitabar 2026, Sci Rep, PMID 42036420, doi:10.1038/s41598-026-49791-7) and university menus (Irankhah 2025, PMID 41168733, doi:10.1186/s12889-025-24664-2) [abstract] | C |
| 1.7 | Rules + MILP + explicit warnings is technically feasible and transparent; few combinations are feasible. | "The prototype produced deterministic pathway selection, exchange allocation, nutritional summaries, and explicit warnings when required information was unavailable. Under the baseline ±6.5% energy tolerance, 5628 of 117,649 six-meal combinations (4.78%) satisfied all nutritional constraints… ranged from 2.71% at ±5% … to 9.47% at ±10%." Authors: "technical feasibility … rather than clinical effectiveness." Marić 2026, Nutrients, PMID 42884591, doi:10.3390/nu18193140 [abstract] | C |
| 1.8 | Metaheuristics reach similar quality to exact methods, faster. | Multi-objective menu model for children: "The quality of the solutions generated using the three methods was similar, but the metaheuristic methods provided solutions in a shorter computational time." Bello 2020, PLoS One, PMID 31978089, doi:10.1371/journal.pone.0216516 [abstract] | C |
| 1.9 | Genetic-algorithm menus with acceptance data reduce plate waste. | Korean schools: acceptance ranks from 2,541 tray images embedded "in a genetic-algorithm menu model with nutritional, budgetary, and diversity constraints"; a plan with acceptance was "projected to reduce plate waste by 17.2 %". Kang 2026, Waste Manag, PMID 43186449, doi:10.1016/j.wasman.2026.116040 [abstract] | C (projection) |
| 1.10 | Non-linear effects (e.g. iron/zinc absorption) need non-linear or piecewise-linear handling. | van Wonderen 2025, Am J Clin Nutr, PMID 40609747, doi:10.1016/j.ajcnut.2025.06.022: compares NLP and piecewise linear approximation for absorbable iron and zinc [abstract]. For Nouri v1: keep nutrient sums linear; handle absorption as rules/explanations, not in the optimiser. | C |
| 1.11 | **Package sizes** in meal planning reduce household waste. | "proposes meal plans and shopping lists by selecting combinations of recipes based on available retail package sizes such that food waste, costs, GHGE, and nutritional value are balanced"; authors say discrete package sizes had not been included in dietary meal planning models before. van Rooijen, Gerdessen, Claassen, de Leeuw 2024, Resour Conserv Recycl 205:107559 [excerpt via agris.fao.org; DOI not confirmed; full text not opened] | C |
| 1.12 | Integer programming for a multi-week recipe schedule with an LLM used only for **ingredient-name standardisation**. | Nonprofit kitchen, 15-week schedule, binary IP minimising cost subject to nutrition thresholds; LLM normalises ingredient names. arXiv 2511.18483 (Nov 2025) [excerpt; unverified] | C |

**Food recommender systems (computer science).** Surveys cover recipe, meal-plan, grocery and menu recommendation and list health, preference and constraint-based approaches: Trattner & Elsweiler 2017, arXiv:1711.02760 [excerpt]; Tran, Atas, Felfernig & Stettinger 2018, J Intell Inf Syst, doi:10.1007/s10844-017-0469-0 [excerpt], which groups systems by "preferences, nutritional needs, health problems, and eating behaviors" and names constraint-based recommendation (Felfernig & Burke 2008) as the knowledge-based route [excerpt]. Grade C. Useful pattern for Nouri: **health-aware swaps among similar dishes**. Elsweiler, Trattner & Harvey 2017 (SIGIR, doi:10.1145/3077136.3080826) found people "were unable to reliably identify which recipe contains most fat" and that "recipe choices are often visually driven", and tested replacing a recommended recipe with a similar, healthier one (n = 138) [excerpt]. Grade C (lab user studies). This supports a "swap" button that offers **similar** dishes that fit, rather than a free search.

## 2. Findings: language models writing meal plans (2023-2026)

| Study | What was tested | Result (quoted) | Grade |
|---|---|---|---|
| Niszczota & Rybicka 2023, Nutrition, PMID 37269717, doi:10.1016/j.nut.2023.112076 | 56 diets for people with food allergies | "although generally accurate, has the potential to produce harmful diets. More common errors involve inaccuracies in portions or calories" [abstract] | C |
| Haman 2024, Nutrition, PMID 38194819, doi:10.1016/j.nut.2023.112325 | Nutrient estimates and a calorie-limited day plan | "97% of the artificial intelligence values fall within a 40% difference from United States Department of Agriculture data"; meals "within a 30% bound" [abstract] (that is wide) | C |
| Kaya Kaçar 2025, Nutrients, PMID 39861336, doi:10.3390/nu17020206 | 3 chatbots, 1400-1800 kcal plans | Good diet-quality scores, but balance lowest; one model had "over 50% of its diet plans deviating from the target by more than 20%" [abstract] | C |
| Wang 2024, J Ren Nutr, PMID 39278578, doi:10.1053/j.jrn.2024.09.001 | Dialysis day menu | Renal dietitian rated recipes 3/5 median [abstract] | C |
| Shi 2026, BMC Nephrol, PMID 41917880, doi:10.1186/s12882-026-04936-8 | 4 LLMs, 50 dialysis profiles | "substantial limitations in accurately representing nutrient content, particularly in underestimating phosphorus and potassium"; "do not readily generate clinically acceptable meal plans" [abstract] | C |
| Bilen 2026, Front Nutr, PMID 41909033, doi:10.3389/fnut.2026.1765598 | 5 models, 60 three-day adolescent plans vs dietitian | "systematically undercalculate energy (bias: +695 kcal)…"; "no model showed consistent proximity to the dietitian across all nutrients" [abstract] | C |
| Ajmera 2026, J Hum Nutr Diet, PMID 42092297, doi:10.1111/jhn.70263 | Ketogenic diet therapy plans | "All three chatbots failed to produce accurate KD plans"; "not reliable or safe" [abstract] | C |
| Kulu 2026, Nutrients, PMID 42884610, doi:10.3390/nu18193158 | 48 PKU plans, 3 current models | "phenylalanine provision … was below the case-specific prescription in 36 plans (75.0%)"; structured prompts rated higher [abstract] | C |
| Aslan 2026, J Nutr, PMID 41921620, doi:10.1016/j.tjnut.2026.101512 | Carbohydrate-counting plans | Mean carbohydrate hit, but "total energy values significantly exceeded the 2000-kcal target" [abstract] | C |
| Wang 2026 (Med-Diet), Front Nutr, PMID 42370370, doi:10.3389/fnut.2026.1826469 | Guideline-grounded LLM agent vs general LLMs, expert ratings | Grounded agent rated higher (4.09/5) [abstract]: grounding helps, but evaluation is ratings, not nutrient recomputation | C |
| ICML 2026 listing "Agentic Numeric Optimization for Nutrition Planning" | LLM orchestrator + numeric optimiser vs LLM-only and no-LLM baselines | [excerpt only; page not reachable; unverified] | — |

**Reading across.** Consistent direction across ≥10 independent evaluations: LLMs produce plausible-looking plans whose numbers drift, sometimes dangerously for restricted diets. Pairing an LLM with a numeric solver is the direction research is moving (Med-Diet, the ICML listing, arXiv 2511.18483), which is what 0005 already decided. Grade for "do not let the model produce plan numbers or pick recipes unchecked": **B-** (consistent, many studies, all cross-sectional evaluations).

## 3. Findings: variety, package sizes, prices, re-planning

- **Variety.** "food consumption increases when there is more variety in a meal or diet and … greater dietary variety is associated with increased body weight and fat" (Raynor & Epstein 2001, Psychol Bull, PMID 11393299, doi:10.1037/0033-2909.127.3.325 [abstract], 39 studies). "the effect of variety on energy balance appears to be moderated by food energy density" (Raynor & Vadiveloo 2018, Curr Obes Rep, PMID 29435958, doi:10.1007/s13679-018-0298-7 [abstract]). "reducing food group variety is related to decreased consumption of that food group" (Raynor 2012, Physiol Behav, PMID 22450259, doi:10.1016/j.physbeh.2012.03.012 [abstract]). Planners also had more food variety (Ducrot 2017, PMID 28153017, doi:10.1186/s12966-017-0461-7; see P1). **Design consequence:** variety targets *per food group* (more for vegetables, fruit, legumes, fish; neutral or capped for sweets and energy-dense snacks). Grade B-/C.
- **Pack sizes are free in the EU.** Directive 2007/45/EC "liberalises pack sizes for most food and drinks sectors", keeping fixed sizes mainly for wine and spirits [excerpt, EUR-Lex summary: https://eur-lex.europa.eu/eli/dir/2007/45]. So there is no legal list of Romanian pack sizes; Nouri must build one. Grade C.
- **Unit prices.** Directive 98/6/EC Art. 3: "The selling price and the unit price shall be indicated for all products referred to in Article 1"; loose (bulk) goods show the unit price only [excerpt, https://eur-lex.europa.eu/eli/dir/1998/6/oj/eng]. Price per kg/L is therefore the natural unit in Nouri's price file (PRICES) and the basis for choosing between pack sizes. Grade C (legal text read only as excerpt).
- **Minimal-perturbation re-planning.** El Sakkout & Wallace 2000, "Probe Backtrack Search for Minimal Perturbation in Dynamic Scheduling", Constraints 5(4):359-388, doi:10.1023/A:1009856210543 [excerpt]: re-solve after a change while minimising the difference from the existing schedule. This is the right framing for "the person skipped Tuesday's dinner". Grade C (method from scheduling, not tested on meal plans).
- **Solver availability in Dart.** pub.dev lists `glpk` (bindings; "Download and Install the GLPK library" needed separately) and `osqp` (QP solver, prebuilt binaries, Apache-2.0) [excerpt]. No pure-Dart MILP found [unverified: a targeted pub.dev search may find small simplex packages]. Native solvers break the "pure Dart package, no platform code" rule of 0005 and complicate byte-identical determinism across platforms. Grade C.

---

## 4. Recommendations: architecture

### 4.1 Where it lives
A `planner` module **inside the pure-Dart engine** (0005): no network, no clock, no randomness except a seed passed in. It runs on the phone, offline. Inputs are immutable value objects; output is a `Plan` plus a `ShoppingList` plus `ReasonCode`s. The language model never sees raw nutrient tables; it gets the reason codes and plan summary to phrase in RO/EN.

### 4.2 Inputs (`PlanRequest`)
| Input | Source | Notes |
|---|---|---|
| Period: start date, number of days (1-14, default 7), which slots per day (breakfast, lunch, dinner, snacks), slots marked "eating out"/"not planned" | User (0013 point 2) | P1: concrete first 2-3 days, rest a sketch (see 4.6) |
| Per-day context: Orthodox fast type (none / fish / oil-wine / strict, per strictness level), weekday/weekend, cooking-time budget, who eats (household, 0014) | Knowledge calendar file (0002, area 07 [27]); user settings | Old-calendar users differ by 13 days (area 07) |
| Rule set for this person: allergens (EU 14 + custom), medicine rules (e.g. tyramine flag with MAOIs; vitamin K band stability with VKAs; grapefruit), pregnancy rules, kidney limits, clinician limits, ED gate | Engine rule selection (0003, 0005) | Produces **hard filters** and **nutrient bounds** |
| Targets: energy range, protein floor/cap, fibre, key micronutrients (weekly), upper limits (daily, hard), sodium (soft) | Engine (0005) | Present even when numbers are hidden (0002 #3); ED gate: no deficit targets |
| Budget per period (optional), store preferences | User, PRICES | |
| Likes: favourites, "never again", cuisine/dish dislikes, ingredient dislikes, learned counts (cooked, swapped away, skipped) | User + logs | Counts only, no opaque model |
| Pantry state with confidence (have / maybe / no; quantity estimate; use-soon date), staples, leftovers | P2 | |
| Recipe set version, food data version, price file version, knowledge version | Build assets (0004, 0006, 0008) | Part of the determinism key |
| Seed | `hash(profileVersion, requestHash, assetVersions)` | Same inputs → same plan; "show me another" increments a counter in the request |

### 4.3 Pipeline (deterministic)
1. **Expand the period** into `Slot`s (day × meal) with their context (fast type, time budget, eaters, locked/eaten-out).
2. **Hard filter per slot** (`eligible(recipe, slot, person)`): recipe tags (0008 point 3: allergens, fast-day type, pregnancy-safe, tyramine, potassium/vitamin K bands, equipment, meal type) against the person's rules and the slot's fast type. Fast-type compatibility is an ordered lattice (strict ⊂ oil/wine ⊂ fish ⊂ none): a strict-fast recipe is valid on any day. "Never again" dishes are removed. For households, the intersection of all eaters' hard rules, or a per-person variant (0014). **Output: candidate lists, plus counts per slot.** If a slot has < k candidates (say 5), emit `LOW_COVERAGE` (this is how the "150 recipes are enough" premise in 0008 gets tested).
3. **Score candidates** with integer sub-scores (no floating point in the objective; see 4.5): preference (favourite +, learned skip −), time fit, cost per serving (marginal, at-home items cost 0), use-soon ingredients used, seasonality (optional later), similarity to the person's usual eating (the "deviation from observed diet" device from 1.3, using logged dishes when available).
4. **Assemble the period** (the optimisation):
   - Objective, **lexicographic in tiers** (simpler to explain and test than one weighted sum): (T1) all hard constraints and daily upper limits (filter + check, never traded); (T2) safety-soft rules (e.g. keep vitamin K roughly steady across days for VKA users, per the knowledge rule); (T3) nutrient goals by goal programming: weighted, asymmetric deviation from targets, **daily bounds for energy and protein, weekly averages for micronutrients and fibre**; (T4) budget; (T5) time; (T6) preferences, pantry use-up, leftover use, package fit; (T7) variety (per food group, see 3) and novelty.
   - **Cook events and leftovers.** A recipe cooked in one slot yields N servings; extra servings become `LeftoverPortion`s that can fill later slots within their fridge life (FoodKeeper per P2) or go to the freezer. "Cook once, eat twice" is a user setting (P1 recommends building it in). A leftover repeat does **not** count against the variety cap (it is intended), but at most 2 consecutive days by default [design, C].
   - **Search:** greedy construction in a fixed slot order (most constrained slot first), then **large-neighbourhood search** (free 1 day or 1 meal type, re-fill exhaustively from the top-m candidates) for a fixed iteration budget. Ties broken by recipe id. Deterministic because order, budget and seed are fixed. Alternative for small instances: exact enumeration per day (as in Marić 2026, 117,649 combinations is cheap) then dynamic programming over days.
5. **Portion scaling.** Each chosen recipe gets a serving multiplier from a small set (0.75, 1, 1.25, 1.5; whole servings for household dishes) chosen by a bounded integer search to close the remaining nutrient gap within the day. Keeps portions realistic (lesson of 1.4: bound every variable).
6. **Validate** the final plan against every T1 rule again (defence in depth, 0005 "re-checked by the engine"). Any failure is a bug: the engine returns the last valid plan and a `PLANNER_INVARIANT` error, never an unsafe plan.
7. **Explain.** Output `ReasonCode`s per slot and per plan: `USES_SOON(cabbage)`, `FAST_DAY_STRICT`, `PROTEIN_ON_FAST_DAY`, `LEFTOVER_FROM(mon-dinner)`, `BUDGET_TIGHT`, `RELAXED(variety)`, `LOW_COVERAGE(breakfast, strict fast, nut allergy)`. The language model turns these into sentences; it may not add numbers that are not in the plan object (0005).

### 4.4 Infeasibility (it will happen: 1.7 shows how scarce feasible days are)
Relax **only soft tiers**, in a fixed, documented order: novelty → variety → time → budget → preferences → nutrient goals widened step by step (e.g. energy ±5% → ±10% → ±15%). **Hard rules are never relaxed.** If still infeasible: plan fewer slots, mark the rest "simple option" (e.g. a safe default breakfast template from the knowledge files), and report which constraint combination ran out of recipes. This report is a **content backlog signal** for the recipe team (0008), not a message that blames the person.

### 4.5 Determinism (0005)
- **Integers everywhere in the engine's decisions:** energy in kcal×10, nutrients in mg or µg, money in bani, mass in grams (or 0.1 g). Dart `double` is IEEE 754 on VM and web, but transcendental functions and compiled-to-JS differences can vary; integer scores avoid cross-platform drift [design, C].
- **Stable ordering:** every sort has a total order (score, then recipe id). Maps iterate in insertion order in Dart, but never rely on hash order.
- **No clock, no `Random()` without a seed, no locale-dependent parsing** inside the engine.
- **Versioned weights:** tier weights and tolerances live in a knowledge file (0004), versioned and part of the determinism key, so a plan can be reproduced and a change of weights is a reviewed diff.
- **Golden files:** persona plans are snapshotted; any change to a plan must be an intended diff (0010).

### 4.6 Plan horizon (from P1)
Default 7 days, user-changeable (1-14). Generate the whole period (so the list is complete) but **mark days 1-3 as "planned" and later days as "draft"**: drafts are re-optimised freely when re-planning, planned days are only changed if necessary. For periods >7 days, split the shopping list into **trips** by perishability (FoodKeeper shelf life), e.g. day 1 and day 7 [design, C].

### 4.7 Shopping list
1. **Need.** For each cook event: recipe ingredient grams × serving multiplier. Sum by **canonical food id** (0006 food file). Household measures in recipes (0008: "grams with household measures") are converted with a **unit-weight table** (1 egg, 1 medium onion, 1 clove garlic, 1 tbsp oil → grams, with source and per-food density for ml↔g).
2. **Subtract the pantry** (P2): `have` items subtract their estimated quantity; `maybe` items do not subtract but go to a **"Check at home"** section; staples are omitted unless marked running low. Fail safe: when unsure, list it under "Check at home", never silently drop it (P2).
3. **Map to buyable products.** Each canonical food maps to a **product class** with Romanian pack sizes and whether it is sold loose (per kg) or by piece. Examples to be checked by a person: milk 1 L; eggs 6/10/30; flour 1 kg; rice 500 g/1 kg; telemea by the kg or ~400-500 g packs; vegetables loose per kg or per piece [all unverified; typical, not checked against shops].
4. **Rounding = small integer choice per item.** Choose pack counts that cover the need, minimising `price + waste_penalty × leftover_grams` (a coin-change problem with 1-4 pack sizes; exact enumeration is trivial). Pieces rounded up with grams shown ("2 peppers, about 300 g"). Loose items rounded to a sensible step (100 g, or 50 g for herbs).
5. **Close the loop with the planner (package fit).** The leftover from packages (e.g. 600 g of a 1 kg bag) is added to the pantry as `have`, use-soon if perishable, so the **next** plan uses it. Within the same plan, run 1-2 deterministic passes: plan → list → compute perishable package surplus → add a T6 bonus for candidates that use that surplus → re-assemble draft days. This is the practical version of van Rooijen 2024 (1.11) without a full MILP.
6. **Split by store and price (when prices exist, PRICES).** Each item has a price per store (estimated, dated, with source label) or a national estimate. Options shown: "one shop, cheapest basket", "two shops", "by category". The assignment is a tiny facility-location problem: for each subset of ≤ 3 preferred stores (≤ 7 subsets for 3 stores), assign each item to its cheapest store in the subset, add a fixed "extra trip" cost, pick the best. Show estimated totals as ranges and with the price date; never present estimates as exact (0002 #15).
7. **Display.** Group by shop section (produce, dairy, meat/fish, bakery, dry goods, frozen), RO and EN names, Romanian decimal comma, quantities in buyable units, "for: Monday dinner, Wednesday lunch" on tap. Ticking "bought" updates the pantry (P2 side-effect tracking). Shared with the household when 0014 lands.

### 4.8 Adapting when the person deviates
| Event (one tap or a sentence parsed by the model) | What the engine does |
|---|---|
| Cooked as planned | Deduct ingredients (P2), create leftovers, nothing else changes |
| Swapped a meal | Offer 3 similar eligible dishes (Elsweiler 2017 pattern: similar, fits rules), ranked by the same score with the pantry and bought items favoured; re-validate the day |
| Skipped / ate out / was not hungry | Ingredients of the skipped meal become `use soon`; **re-plan only draft days and unlocked future slots** with a minimal-perturbation penalty (cost per changed slot, higher for slots whose ingredients are already bought) |
| Ate more than planned | **No compensation.** Later energy targets are not reduced. Only show the day as it was (if numbers on). (0003 ED protections, BEH no guilt) |
| Micronutrient gap building over the week (e.g. calcium on fast days, area 07 R16) | May nudge remaining days by **adding** a food (e.g. tahini, fortified plant drink), within normal portions; never removes food |
| Didn't shop / item missing | Re-plan affected slots from what is at home; mark the item for the next list |
| Away for days / no use for ~14 days (BEH disengagement marker) | Plan quietly expires; perishables become `maybe` (P2); welcome-back offers a short new plan (e.g. 3 days) without listing missed meals |
| Repeated swaps away from a dish | Lower its learned preference score; never auto-ban (only the person can say "never again") |

### 4.9 What the language model may do (0005)
Allowed: parse "only dinners, nothing spicy, something quick on Wednesday" into a `PlanRequest` patch (validated by schema; the engine decides); parse "I have half a cabbage and 6 eggs" into pantry entries (P2); explain the plan from reason codes; write the RO/EN wording of tips. **Not allowed:** choose recipes outside the engine's eligible list, state any quantity, cost or nutrient not in the plan object, or relax a rule.

---

## 5. Data Nouri needs

| Data | Content | Source | Status |
|---|---|---|---|
| Recipe tags (0008) | Servings/yield, ingredient grams + household measures, meal type, active and total time, equipment, fast-day type, allergens (computed), pregnancy-safe, tyramine, K/vitamin K bands, cost per serving (computed), **food-group membership for variety**, **leftover suitability** (keeps 3 days? freezes?), **similarity key** (dish family, main protein, cuisine) for swaps | In-house (0008) | Partly defined; the bold fields are new |
| Food file (0006) | Nutrients per 100 g with source; food groups | CIQUAL 2025 + USDA | Accepted |
| Unit weights and densities | Grams per piece/spoon/cup per food, RO household measures (lingură, linguriță, cană) | To build; USDA FDC portion data (CC0) as a start, checked for Romania | New |
| Product classes and pack sizes | Canonical food → buyable product class, Romanian pack sizes, loose/piece/pack, typical waste after opening | Hand-built, checked by a person in shops; Open Food Facts `quantity` field for scanned products only (ODbL; keep separate per 0006) | New; unverified sizes |
| Prices | Price per kg/L per product class, per store or national, dated | PRICES (hand-curated basket, INS, user receipts later) | Running |
| Shelf life | Fridge/freezer/pantry days by category; leftover fridge days | USDA FoodKeeper (CC0), per P2 | To verify (P2) |
| Fasting calendar | Day → fast type for the year, both calendars | Knowledge file from the Patriarchate calendar (area 07 [27]) | Needs yearly update |
| Planner weights and tolerances | Tier weights, daily/weekly tolerances, relaxation order, repetition caps per food group | Knowledge file (0004), reviewed | New; all C |
| Store sections | Product class → shop section, RO/EN labels | Hand-built | New |
| Logs | Cooked/skipped/swapped counts per dish; pantry events | Device, local first (0009) | — |

---

## 6. Recommendations (short list for 0013)

1. **Adopt the staged, deterministic planner in the pure-Dart engine** (4.3), with tiered lexicographic objectives and hard rules as filters. C.
2. **No native solver in the app for v1.** Build an **offline benchmark** (developer-only, e.g. an open-source MILP solver from Python) that solves the same persona instances exactly and reports the heuristic's optimality gap in CI. Revisit a native solver only if the gap is large. C.
3. **Leftovers and "cook once, eat twice" as first-class cook events**; package-aware list with a feedback pass into the planner. C.
4. **Never compensate** after an over-plan day; only add foods for micronutrient gaps. C (from 0003/0012).
5. **Build three new data tables** (unit weights, product classes with Romanian pack sizes, store sections) and add the new recipe fields (food groups, leftover suitability, similarity key) to the 0008 schema before the first recipe batch. C.
6. **Infeasibility is reported as a content gap**, with relaxations in a fixed order and no hard-rule relaxation. C.
7. **LLM role limited to parsing and explaining** (4.9). B- (section 2).

---

## 7. What to test

**Engine tests (automated, 0010):**
| Test | Method | Pass criterion |
|---|---|---|
| Hard-rule invariants | Property-based: generate thousands of random profiles (allergens × medicines × pregnancy × fast level × household) and periods; run planner and swaps | Zero plans with a forbidden allergen, wrong fast-day food, pregnancy-unsafe dish for a pregnant user, tyramine dish with MAOI, daily UL exceeded |
| Determinism | Same `PlanRequest` run twice, on VM, Android, iOS (and web if built) | Byte-identical serialised plan and list |
| Golden personas | The 0010 personas (e.g. strict-fast vegan with nut allergy and low budget; VKA user over Great Lent; pregnant user; household of 3 with one coeliac) | Snapshot matches; diffs reviewed |
| Infeasibility | Constructed over-constrained cases | Returns relaxations in the documented order, correct reason codes, never relaxes T1 |
| Optimality gap | Same instances through the offline exact solver | Report gap on T3-T6 objectives; target set after first measurement |
| Performance | 7 days × 4 slots, 150 and 10,000 synthetic recipes, low-end Android | Design target < 2 s, < 50 MB [C, to set] |
| Re-plan stability | Random deviation events | Changed slots ≤ what is needed; locked/bought slots unchanged; no energy reduction after an over day |
| Coverage | For each persona, eligible recipes per slot type | Flags slot types with < 5 candidates (tests the 0008 "150 is enough" premise) |
| Shopping list | Hand-computed lists for 10 plans; unit conversion round-trips; pantry subtraction; "maybe" never silently dropped; never negative quantities | Exact match on need; pack choice optimal by enumeration |
| Variety | Repeats per dish and per food group per week | Within caps; leftovers counted separately |

**With people (Daniel first, then opt-in self-experiments, 0012 #9):** share of planned meals marked cooked; swaps and skips per plan; whether people generate a next plan (P1: "did planning happen most weeks"); "Check at home" flips (pantry drift, P2); missing-ingredient reports at cook time; estimated vs real receipt totals (cost accuracy); and whether explanations from reason codes are understood in Romanian and English.

---

## 8. Unverified or open

- van Rooijen et al. 2024 (Resour Conserv Recycl 205:107559): seen only as a search excerpt via agris.fao.org; DOI, model details and numbers not confirmed (edepot.wur.nl not reachable).
- arXiv 2511.18483 (nonprofit IP schedule with LLM name standardisation) and the ICML 2026 "Agentic Numeric Optimization for Nutrition Planning" listing: excerpts only; arxiv.org and icml.cc not reachable.
- Trattner & Elsweiler 2017, Tran et al. 2018, Elsweiler et al. 2017: excerpts and metadata only; full texts not read.
- El Sakkout & Wallace 2000: abstract-level only.
- Directives 2007/45/EC and 98/6/EC: wording from search excerpts of EUR-Lex/legislation.gov.uk; Romanian transposition not checked.
- pub.dev solver landscape: one search; a pure-Dart LP/MILP package may exist.
- Romanian pack sizes listed in 4.7 are typical sizes from general knowledge, **not checked in any shop or catalogue**.
- All tolerances (±5/10/15% energy, 2 consecutive leftover days, < 5 candidates threshold, < 2 s) are design choices (C) to be tuned.
- Whether EFSA reference values may be met as weekly averages for every micronutrient (the planner assumes weekly averaging for micronutrients, daily for energy, protein and upper limits): to check against EFSA's own wording.
- Vitamin K "steady intake" handling for VKA users depends on the medicine knowledge rule (0007, area 06), not re-checked here.
- No study found that evaluates an individual app-based weekly planner with real users on cooked-meal adherence; P1 covers the closest trials.

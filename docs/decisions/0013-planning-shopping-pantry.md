# 0013. Meal planning, shopping lists and pantry

- **Status:** In progress. Scope accepted by Daniel (2026-12-16). Research done 2026-12-16: research/planning/README.md (files 01–03 each checked by a second agent, 'sound after fixes'); how it works waits on Daniel's answers to the questions in README §7.
- **Depends on:** 0002 (cost core, Orthodox fasting), 0006 (food data, prices), 0008 (recipes), 0012 (behaviour change: low burden, no guilt)

## What we are deciding
Whether Nouri plans meals and writes shopping lists, how long a plan covers, and whether it tracks what the user already has at home.

## Scope (Daniel, 2026-12-16)
1. **Meal planning and shopping lists are required features**, not optional extras.
2. **The plan period is not fixed.** A week is the default; the user can change it (for example 3 days, 2 weeks, or only some meals).
3. **The shopping list takes into account what is already at home** (fridge and pantry), so it lists only what is missing.

## Daniel's rules (2026-12-16)
4. **The shopping list shows what you pay at the till.** Recipe amounts (30 g of apple) are turned into what is actually bought: whole units and real pack sizes (1 apple, a 500 g bag, a 680 g jar). Each line has the price of that pack, and the list has a **final total**. The cost of a plan is the cost of the shopping, with leftovers carried in the pantry, not the sum of per-portion costs.
5. **Nothing is hard-coded; every default is the user's to change.** This covers the plan length (a week by default), the shop-twice rhythm, which meals are planned, how many times you cook, leftovers, the staples assumed at home, the reminders, the numbers and the shops. Defaults are a starting point, shown with a change control, and the settings are stored per user (and per household for shared plans).

## Premises (what this rests on)
Updated 2026-12-16 from research/planning/README.md. Status words as in 0000; papers read as PubMed abstracts count as secondary.

| Premise | Source | Status |
|---|---|---|
| Meal planning helps diet quality and adherence | Being *given* a plan and grocery list improved weight loss (Wing 1996, PMID 8788323, RCT n = 163) and diet quality (Hansel 2017, PMID 29117929, doi:10.2196/jmir.7947, RCT n = 120); planners eat slightly better but causality is unproven (Ducrot 2017, PMID 28153017, n = 40,554); planning/01 | **secondary** for the two RCTs (abstracts; grade B, weight-loss and diabetes programmes only); **verified** for the association (Ducrot full text; small, cross-sectional, C). Adherence to an app plan: searched, no study found |
| Pantry tracking can be kept low-burden enough that people keep using it | Manual inventory app abandoned, "too many manual operations" (Mathisen 2022, PMID 36053667, n = 6, uncontrolled); household presence checks fairly accurate (Fulkerson 2008, PMID 18983668, kappa 0.61–0.83); planning/02 | **wrong for manual tracking** (secondary, tiny pilot). The proposed light model (assumed staples, "bought"/"cooked" taps, estimates, short pre-shopping check) is **unresearched** design (C), to be measured in Nouri |
| Prices per supermarket can be known weekly | research/prices/README.md (verified by a second agent, 'sound after fixes', search excerpts only); Daniel's weekly-baseline override (0006) | **secondary**: no open all-chains feed exists; a weekly per-store baseline is possible only via the Competition Council monitor (override) or hand checks; collection not yet tried |
| (added) Most planners plan a few days, not a week | Ducrot 2017: 79% "a few days", 20% one week (question said "next few days") | **verified** (full text); C |
| (added) Flexible plans and leftovers suit people better than rigid ones | Westenhoefer 1999, PMID 10349584 (traits, not plans); Aloysius 2023, PMID 37121486 (waste review); Epstein 2011, PMID 21593492 (repetition) | **secondary**; no trial of plan formats (C) |
| (added) Language models cannot be trusted with plan numbers | 8 of 10 evaluations found clinically relevant errors, e.g. Wang 2024, PMID 39278578; Bilen 2026, PMID 41909033; planning/03 §2 | **secondary** (abstracts); B- |
| (added) A deterministic heuristic planner in pure Dart gives near-optimal plans fast enough on a phone | Bello 2020, PMID 31978089 (metaheuristics ≈ exact, faster); no pure-Dart MILP found on pub.dev | **secondary**; to be measured against an offline exact solver (planning/03 §7) |
| (added) About 150 recipes leave enough choices per slot after filters | 0008 design estimate | **unresearched**; the planner's coverage test checks it |
| (added) Leftover and fridge times can be set from a citable food-safety source | USDA FoodKeeper (CC0, data.gov catalogue) | **unresearched** (file not opened; no EU or Romanian source checked); blocks building leftovers |
| (added) Romanian pack sizes, unit weights and staples can be listed | none (EU pack sizes are free: Directive 2007/45/EC, EUR-Lex summary excerpt) | **unresearched**; to be hand-built and checked in shops |

## Open questions (after research)
Research answers with options and recommendations: research/planning/README.md §7 (Q1–Q14).
- How the pantry is kept up to date with little effort: receipts, barcodes, "used it up" taps, automatic deduction when a planned meal is cooked, or estimates.
- How the planner works: constraints (rules, allergies, fasting, budget, time), leftovers and batch cooking, use-up-first suggestions, variety.
- How the list is split by store and price, and whether it can be shared with a household.

## Consequences
- The recipe collection (0008) needs servings, yields and ingredient amounts that scale; prices (0006) feed plan cost.
- Pantry data is stored locally first and synced like the rest (0009).

# 0013. Meal planning, shopping lists and pantry

- **Status:** In progress. Scope accepted by Daniel (2026-12-16); how it works is still being researched (research/planning/).
- **Depends on:** 0002 (cost core, Orthodox fasting), 0006 (food data, prices), 0008 (recipes), 0012 (behaviour change: low burden, no guilt)

## What we are deciding
Whether Nouri plans meals and writes shopping lists, how long a plan covers, and whether it tracks what the user already has at home.

## Scope (Daniel, 2026-12-16)
1. **Meal planning and shopping lists are required features**, not optional extras.
2. **The plan period is not fixed.** A week is the default; the user can change it (for example 3 days, 2 weeks, or only some meals).
3. **The shopping list takes into account what is already at home** (fridge and pantry), so it lists only what is missing.

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| Meal planning helps diet quality and adherence | research/planning (running) | unresearched |
| Pantry tracking can be kept low-burden enough that people keep using it | research/planning (running) | unresearched |
| Prices per supermarket can be known weekly | research/prices (running) | unresearched |

## Open questions (after research)
- How the pantry is kept up to date with little effort: receipts, barcodes, "used it up" taps, automatic deduction when a planned meal is cooked, or estimates.
- How the planner works: constraints (rules, allergies, fasting, budget, time), leftovers and batch cooking, use-up-first suggestions, variety.
- How the list is split by store and price, and whether it can be shared with a household.

## Consequences
- The recipe collection (0008) needs servings, yields and ingredient amounts that scale; prices (0006) feed plan cost.
- Pantry data is stored locally first and synced like the rest (0009).

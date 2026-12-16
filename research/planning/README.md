# Meal planning, shopping lists and pantry: research summary for decision 0013

For Daniel. Written 2026-12-16 for [0013](../../docs/decisions/0013-planning-shopping-pantry.md). Your scope stands: meal planning and shopping lists are required; a week is the default plan period and you can change it; the shopping list leaves out what is already at home. This file says **how** it should work from start to finish, what data it needs, what it costs the user in effort, and which questions you need to decide (section 7).

**Builds on three files, each checked by a second agent ("sound after fixes"):**
- `01-planning-evidence.md` (**P1**): does planning help; how far ahead people plan; rigid vs flexible plans; leftovers. Rules P1–P16.
- `02-pantry-tracking.md` (**P2**): how Nouri can know what is at home without a burden that makes people quit.
- `03-planner-algorithm.md` (**P3**): how the engine builds the plan and the list; data; tests.

It also uses `research/behaviour/README.md` (**BEH**: low burden, no guilt, drop-out is normal), `research/prices/README.md` (**PRICES**), `research/household/README.md` (**HH**), and decisions 0002, 0003, 0005, 0006, 0008, 0012, 0014. Nothing new was searched for this summary; every number comes from those files. Where this file and a source file disagree, trust the source file and its verification notes.

**Grades** (as in BEH): **A** = meta-analyses of RCTs. **B** = RCTs or strong, consistent studies. **C** = observational, lab, computational, qualitative, official guidance, industry data, or a Nouri design choice. **Status words** (0000): **verified** = primary source opened (full text or the official page); **secondary** = abstract or search excerpt only; **unresearched** = not searched. Most papers below were read as PubMed abstracts, so they count as **secondary** under 0000 even though they are the primary papers. Full texts were read for Ducrot 2017, Mills 2017 and Patra 2024 (P1).

No personal data was sent anywhere. No existing app's name or look is used as a model.

---

## Summary in 10 lines

1. **Being handed a concrete plan and a shopping list is what helped in trials.** Adding "highly structured meal plans and grocery lists" to a weight programme gave −12.0 vs −8.0 kg at 6 months; giving the food itself added nothing (Wing 1996, PMID 8788323, RCT, n = 163; B). An automated web programme with personalised menus and a shopping list raised diet quality in type 2 diabetes (DQI-I "+4.55 … vs −1.68"; Hansel 2017, PMID 29117929, RCT, n = 120; B). **So Nouri builds the plan; the user edits it.**
2. **People who plan eat a little better, but that may be because healthy people plan.** OR 1.13 for guideline adherence, 1.25 for variety, lower odds of obesity; "only small differences" in intake; the authors say "reverse causality cannot be excluded" (Ducrot 2017, PMID 28153017, n = 40,554, full text; C). Do not promise results in the app.
3. **Most planners plan a few days, not a week** (79% "a few days", 20% one week; Ducrot 2017; C, and the question itself said "the next few days"). So: **a week by default, but only the next 2–3 days are fixed; the rest is a light draft** that firms up mid-week.
4. **Planning is often dropped** (17% of the French sample had stopped). Measure "planned in most weeks", never "% of planned meals eaten"; make restarting easy (BEH; C).
5. **Flexibility beats rigidity.** Rigid control of eating goes with higher BMI and binge eating, flexible control with weight-loss success (Westenhoefer 1999, PMID 10349584; C for plans). Swap, skip, move and "ate out" are one tap and never "missed".
6. **Leftovers and "cook once, eat twice" are built in.** Leftover management is the top household waste lever (Aloysius 2023 review, PMID 37121486; C); eating the same dish again soon does not raise intake (Epstein 2011, PMID 21593492; small lab RCT, B for habituation).
7. **A manual kitchen inventory will be abandoned.** The only trial of a pantry app found "too many manual operations … to induce permanent use" and no change in waste (Mathisen 2022, PMID 36053667, n = 6, uncontrolled; C). So Nouri **never asks people to type in their stock**: staples are assumed, items are tracked as a side effect of ticking "bought" and "cooked", freshness is estimated, and uncertain items are checked in one short screen before shopping.
8. **When unsure, the list asks rather than drops.** Items Nouri is not sure about go in a "Check at home" section, because a missing ingredient at cooking time costs more than buying twice (P2 §4; C).
9. **The engine plans; the language model only explains.** Eight of ten studies that rechecked chatbot meal plans found clinically relevant number errors, e.g. phosphorus underestimated by 54% and potassium by 49% for dialysis (Wang 2024, PMID 39278578) and energy bias of "+695 kcal" in adolescent plans (Bilen 2026, PMID 41909033) (B- for "LLMs are unreliable at nutrient arithmetic"). Matches 0005.
10. **The weak link is data, not the algorithm.** Nouri needs new recipe fields (food groups, how long a dish keeps, similar dishes), a unit-weight table, a Romanian pack-size table and store sections. None exists yet; pack sizes and shelf lives are unverified.

---

## 1. The design, end to end

What the person sees, step by step. Rule numbers point to the source files.

### 1.1 First plan (about one minute)
1. **What to plan.** A short choice, pre-filled: period (a week from today; 3 days, 2 weeks or custom one tap away), which meals (see Q2), how many evenings they want to cook (see Q3). Unplanned slots are not "gaps" (P1 P3).
2. **Staples.** A pre-ticked list "I usually have these" (salt, oil, flour, sugar, rice, pasta, onions, garlic, bulion, common spices…), edited once (P2 layer A; the Romanian list is a C assumption, see Q5).
3. **Nouri proposes the whole plan.** The person can accept in one tap, swap any meal, or clear slots (P1 P1; B for "give a plan and a list").

### 1.2 How the plan is built (inside the engine, no network)
- **Hard rules are filters, never traded off:** allergens, medicine–food rules, pregnancy food safety, fast-day type (strict ⊂ oil/wine ⊂ fish ⊂ none), "never again" dishes, daily upper limits, the 0003 calorie floors (P3 §4.3; C).
- **Then soft goals, in tiers with tolerance bands:** nutrient goals (energy and protein daily, micronutrients and fibre as weekly averages), then use-soon pantry items, budget, cooking time, preferences, variety (see Q7 on the order). Variety is pushed for vegetables, fruit, legumes and protein sources, **not** for sweets and energy-dense snacks ("reducing food group variety is related to decreased consumption of that food group", Raynor 2012, PMID 22450259; B-/C).
- **Dishes in slots, not grams of foods.** Choosing whole dishes and bounding repeats gives realistic menus "in a very natural way" (Benvenuti & De Santis 2020, PMID 33240916; C); free gram optimisation produced diets with some foods up "more than 800%" (Eustachio Colombo 2019, PMID 31438517; C).
- **Portions** are scaled in small steps (0.75, 1, 1.25, 1.5), never free grams (P3 §4.3 step 5; C).
- **Same inputs, same plan**, on every device (integers only, fixed seed and tie-breaks; P3 §4.5).
- **When nothing fits** (it will happen: in one test only 4.78% of daily meal combinations met all constraints, Marić 2026, PMID 42884591; C, small test set), soft goals are relaxed in a fixed order and Nouri says which combination ran out of recipes. That is a signal to write more recipes, never a message blaming the person (P3 §4.4).

### 1.3 The shopping list
1. **Need** = recipe grams × portion, summed per food; household measures ("1 onion", "2 linguri") converted with a unit-weight table (P3 §4.7).
2. **Subtract what is at home:** `have` items are subtracted; `maybe` items go to **"Check at home"**; staples are left off unless marked "running low" or a recipe needs an unusually large amount (P2 §5).
3. **Only fixed days are shopped.** The list covers days 1–3 plus long-life items for later days; perishables for draft days wait for a second trip (P1 P2, P3 §4.6).
4. **Buyable units.** Each item is rounded to real packs ("1 kg bag", "2 peppers, about 300 g") by choosing the pack combination with the lowest price plus a waste penalty. Pack leftovers go into the pantry and the next plan is nudged to use them (P3 §4.7; the idea of planning around pack sizes is from van Rooijen 2024, doi:10.1016/j.resconrec.2024.107559, excerpt only; C).
5. **Prices and shops.** Each item shows an estimated price with its date; when per-store prices exist, Nouri can offer "one shop, cheapest basket" or "two shops" (P3 §4.7 step 6; Q8). Totals are shown as ranges, never as exact (0002 #15).
6. **Display.** Grouped by shop section, RO and EN names, decimal comma, "for: Monday dinner" on tap. Shared with the household when 0014 lands (Q11).

### 1.4 The pantry (what is at home)
| Layer | What | How Nouri knows (user effort) | Grade |
|---|---|---|---|
| A. Assumed | Staples | Set once; one tap "running low" | C |
| B. Side effect | Items bought from the list; leftovers | Ticking "bought" adds them; ticking "cooked" deducts the recipe and adds leftover portions | C (no study of this method) |
| C. Estimated | Amount left; freshness | Deduction from cooking; shelf life by food category (USDA FoodKeeper, CC0, **file not opened**); optional use-by date | C |
| D. Checked | Only uncertain items | "Still at home?" screen when a new list opens: at most ~10 items, pre-set to Nouri's guess, skippable | C; people checking their own kitchen agree with trained staff at category level, kappa 0.61–0.83 (Fulkerson 2008, PMID 18983668, one-off research checklist) |
| E. Optional | Extras, gifts, garden produce | Search, barcode (only the barcode goes to Open Food Facts, 0006), or a sentence ("I have half a cabbage and 6 eggs") parsed by the model into household units, converted by the engine | C |
| Not in v1 | Receipt import, fridge cameras, waste logging | Receipt photos are out of v1 (0012). Watch Romania's digital fiscal receipt (draft, status unverified) | C |

The pantry is a helper, never a gate: with the pantry off or stale, the plan and list still work, with more items under "Check at home" (P2 summary 5).

### 1.5 During the week
| What happens | What Nouri does (P3 §4.8) |
|---|---|
| Cooked as planned | One tap. Ingredients deducted, leftovers created. Nothing else changes |
| Swap | 3 similar dishes that fit the rules, favouring what is already bought |
| Skip / ate out / not hungry | Ingredients become "use soon"; only draft and unlocked future slots are re-planned, changing as few as possible |
| Ate more than planned | **No compensation.** Later days are never cut (0003, BEH) |
| A nutrient falls short over the week | Only by **adding** a food (e.g. tahini on a fast day), never by removing |
| Item missing | Re-plan from what is at home; item goes on the next list |
| Mid-week | At most one offer to "firm up the rest of the week", timed to the usual shopping day; counts within 0012's prompt limit |
| Repeated swaps away from a dish | Its score drops; only the person can say "never again" |

### 1.6 After a gap, and how success is judged
- After about 14 days without use (BEH disengagement marker): the plan quietly expires, perishables become `maybe`, and the existing welcome-back message (0012, days 3/7/14/30) offers "repeat a week you liked" or "3 easy dinners". No list of missed meals, no "your food probably went off" (P1 P13, P2).
- **The person sees "weeks with a plan"**, in the forgiving style of 0012. **Never** a per-meal compliance rate (P1 P5; average planning frequency, not week-to-week ups and downs, predicted weight loss: Hayes 2021, PMID 32301494; C).
- **Nouri measures internally:** weeks with a plan, share of fixed meals cooked, swaps per plan, list-only use, "Check at home" flips (pantry drift), missing-ingredient reports, estimated vs real totals.

### 1.7 Safety rules that are already fixed (no decision needed)
- All numbers come from the engine; the model may only parse requests and explain reason codes (0005; P3 §4.9).
- With numbers off (SCOFF positive, under 18, eating-disorder history, or chosen): no calorie or macro targets on the plan, no amounts in explanations (0003 part 4; P1 P15).
- No "missed" states, no red marks, no plan below the 0003 calorie floors, no compensation after a big day, swaps never questioned.
- Freshness labels say "use soon" or "use by this date", never "safe" or "unsafe" (P2 verification). For pregnancy, leftovers show "reheat until steaming hot" (0003).
- No waste scores or "you threw away X lei" messages (P2; 0012).

---

## 2. Data Nouri needs

| Data | What | Source | Status |
|---|---|---|---|
| **Recipe fields** (0008) | Servings and yield; grams with household measures; active and total time; equipment; meal type; fast-day type; computed allergens and cost. **New:** food groups (for variety), **leftover suitability** (keeps how many days, freezes?), **similarity key** (dish family, main protein) for swaps | In-house recipes (0008) | Partly defined; new fields must be added before the first recipe batch (P3 §5) |
| **Recipe count** | Enough eligible dishes per slot after filters (strict fast + nut allergy + quick weekday dinner…) | 0008 (150 at launch, 10,000–15,000 goal) | **Unresearched**: the engine's coverage test flags any slot type with fewer than ~5 candidates; that tests 0008's "150 is enough" |
| **Food file** (0006) | Nutrients per 100 g, food groups | CIQUAL 2025 + gap sources | Accepted |
| **Unit weights and densities** | Grams per egg, onion, clove, lingură, linguriță, cană; ml↔g | USDA FDC portion data (CC0) as a start, checked for Romania | New; unbuilt |
| **Product classes and pack sizes** | Each food → how it is sold in Romania (loose per kg, per piece, packs: e.g. milk 1 L, eggs 6/10/30, flour 1 kg) | Hand-built and checked in shops; Open Food Facts `quantity` only for scanned products (ODbL, kept separate, 0006) | New; **all sizes unverified**. EU law no longer fixes most pack sizes (Directive 2007/45/EC "liberalises pack sizes", EUR-Lex summary excerpt), so no official list exists |
| **Prices** | Price per kg or L per product class, per store or national, dated, with source | PRICES: weekly baseline from the Competition Council monitor (Daniel's override, 0006), hand-checked basket, INS, own receipts | Running; unit prices per kg/L are what shops must show (Directive 98/6/EC Art. 3, excerpt), so they are the right basis |
| **Shelf life** | Fridge, freezer and cupboard days by food category; leftover fridge days | USDA FoodKeeper (CC0, data.gov catalogue) | **Unverified**: file not opened; US storage habits; the 3–4 day leftover window has no checked source. Needs a food-safety authority (EFSA or ANSVSA) check before leftovers are built (Q9) |
| **Store sections** | Product class → shop aisle, RO/EN labels | Hand-built | New |
| **Fasting calendar** | Day → fast type, both calendars, yearly | Patriarchate calendar (0002 #9) | Needs yearly data |
| **Planner weights** | Tier tolerances, relaxation order, repeat caps | Knowledge file (0004), versioned | New; all C |
| **Logs** | Cooked, skipped, swapped counts per dish; pantry events | Device, local first (0009) | — |

**Practical suggestion:** build pack sizes, store sections and prices from **one list**, the ~150–250 item reference basket in PRICES §5. One person checking a shelf records all three at once.

---

## 3. Burden vs benefit

| Feature | Effort for the user | Benefit | Evidence |
|---|---|---|---|
| Generated plan + list, user edits | Low: accept, swap | The part that worked in trials | B (Wing 1996; Hansel 2017) |
| Week default, 2–3 days fixed | None extra; one mid-week offer | Matches how most people plan; fewer perishables bought too early | C (Ducrot 2017; Tonini 2023, PMID 37876618: "over-purchasing perishable items leading to waste") |
| Partial plans (e.g. dinners only) | Lower | Benefit tracks home-cooked **main** meals | C (Mills 2017, PMID 28818089: >5 home-cooked main meals a week, +62 g fruit, +98 g vegetables, 28% lower odds of overweight) |
| Leftovers built in | Lower (fewer cooking sessions) | Less waste; ~6 of 7 home-cooked mains with 3–4 cooking sessions | C |
| Staples assumed | One setup screen | Short list, few false alarms | C |
| "Bought" and "cooked" taps | Ticks the person already makes | Pantry kept without typing | C (design) |
| "Still at home?" check | ~20–30 s per list, skippable | Catches drift; avoids double buying and missing items | C (Fulkerson 2008 accuracy) |
| Manual inventory entry | **High** | None shown | C (Mathisen 2022: abandoned) — **not used** |
| Barcode for extras | One scan per item, optional | Identity of packaged goods only | C |
| Receipt import | Medium; accuracy unknown | Could be high with digital receipts | Not in v1 (0012) |
| Price per plan and per list | None | Cost is core (0002); cooking at home "without any significant increase" in at-home spending (Tiwari 2017, PMID 28256283) | C; no study shows **planning itself** saves money, so Nouri must not claim it (P1 P14) |
| Store split | None (offered option) | Cheaper basket | C; depends on per-store prices |

**The pantry's real value**, in order (P2): (1) not listing what is at home; (2) "use soon" items in the plan, since about 40% of UK household food waste is food "not used in time" (WRAP 2021/22, excerpt; C); (3) items at home cost 0 lei in the plan cost. Planning and shopping routines predict food waste in Romania (Stefan 2013, doi:10.1016/j.foodqual.2012.11.001, n = 244, excerpt only; C). Inventory precision does not appear in any of the evidence as the lever.

---

## 4. What is not known (and how Nouri will find out)

- No study of a real app planner reports how many planned meals were actually cooked, how often plans were edited, or how planning fades over weeks (P1 §1.5, P3). Nouri measures this itself (1.6).
- No trial compares rigid and flexible plans, planning horizons, or batch cooking (P1). Horizon and "dinners only" are **structural** choices: 0012 lets Nouri randomise only timing and wording, so these are decided by you and compared as user choices (Q12).
- No study tests side-effect pantry tracking or auto-deduction accuracy (P2 §3.5).
- Safe fridge times for leftovers: no source checked (P1, P2).
- Romanian pack sizes, staples list, store sections: not checked anywhere.
- Unverified sources used only as support: Stefan 2013 and Stanciu 2024 (Romanian surveys, excerpts), Schanes 2018 (via a secondary review), industry horizon surveys, van Rooijen 2024 effect sizes, the Romanian digital receipt timeline, whether a pure-Dart MILP solver exists (P1 §5, P2 §6, P3 §8).

---

## 5. Engine tests before release (from P3 §7)

Hard-rule invariants over thousands of generated profiles (zero forbidden allergens, wrong fast-day foods, pregnancy-unsafe dishes, tyramine with MAOIs, upper limits exceeded); byte-identical plans on Android, iOS and the test VM; golden persona plans (0010); infeasibility returns relaxations in the documented order and never touches hard rules; optimality gap against an exact solver run offline; under ~2 s on a low-end phone (target to set); re-plans change only what is needed and never reduce energy after a big day; recipe coverage per slot type; shopping lists match hand-made lists and never drop a "maybe" item silently.

---

## 6. How this fits the decisions

- **0002:** cost core (plan cost, unit prices); Orthodox fasting as a hard filter with the fast-type order; Romania first.
- **0003:** calorie floors in the hard tier; no compensation; numbers-off rules; pregnancy leftovers; freshness never a safety verdict.
- **0005:** engine owns every number; deterministic; offline; model parses and explains.
- **0006 / PRICES:** unit prices per kg/L; Open Food Facts only by barcode from the phone.
- **0008:** new recipe fields; the coverage test checks "150 is enough".
- **0012:** one generated plan instead of a blank week; no missed states; forgiving "weeks with a plan"; mid-week offer inside the prompt limit; restart inside the welcome-back ladder; receipts out of v1.
- **0014:** one shared list and pantry per household; a shared dish must satisfy every eater's hard rules, with base + add-ons or per-person variants (HH Q6).

---

## 7. Questions for Daniel

Each has options and a recommendation. Grades are for the evidence behind the recommendation.

**Q1. What the default week looks like.**
(a) All 7 days fully chosen and shopped at once. (b) Days 1–3 chosen and shopped; days 4–7 a draft with 2–3 suggestions per meal, firmed up mid-week with a second, smaller list. (c) Default to 3 days instead of a week.
**Recommendation: (b).** It keeps your one-week default, matches how most planners actually plan (79% "a few days"), and avoids buying perishables too early. (a) and (c) stay one tap away. *Grade C.*

**Q2. Which meals Nouri plans by default.**
(a) All meals every day (breakfast, lunch, dinner, snacks). (b) Dinners only, plus next-day lunch from leftovers; the person adds more. (c) Ask at the first plan, with (b) pre-selected.
**Recommendation: (c).** The benefit in the studies is tied to home-cooked main meals, and every extra planned slot is extra effort; but some people want breakfasts planned too. *Grade C.*

**Q3. How much cooking the default plan asks for.**
(a) Cook every day. (b) A home-cooked main meal on about 6 of 7 days, of which 2–3 are leftovers or batch-cooked portions (so 3–4 cooking sessions), plus 1 free "eat out or easy" slot. (c) The person sets the number of cooking evenings at the first plan, with (b) as the default.
**Recommendation: (c) with (b) as default.** Benefits were strongest above 5 home-cooked main meals a week (Mills 2017) and 6–7 dinners (Wolfson 2015, PMID 25399031); time is the main barrier (Kopetsky 2021, PMID 33589381). *Grade C.*

**Q4. How much pantry tracking at the start.**
(a) A full inventory at onboarding and manual updates. (b) Light: assumed staples, side-effect tracking from "bought" and "cooked", estimated freshness, and a short "Still at home?" check before each list. (c) No pantry: list everything except staples, with a "Check at home" section.
**Recommendation: (b), on by default.** (a) is what the only trial found people abandon. (c) is what (b) falls back to automatically when the person ignores the pantry. *Grade C.*

**Q5. The default staples list.**
(a) Use Claude's draft (salt, pepper, sunflower oil, olive oil, vinegar, sugar, flour, mălai if the person cooks mămăligă, rice, pasta, common dried spices and herbs, bulion, baking soda, garlic, onions). (b) You edit the draft for a typical Romanian kitchen. (c) No staples; everything is tracked.
**Recommendation: (b).** The list is a guess about Romanian kitchens (unverified); each person can still edit theirs. *Grade C.*

**Q6. Items Nouri is unsure about.**
(a) Leave them off the list (trust the pantry). (b) Put them on the main list (may buy twice). (c) A separate, collapsed "Check at home" section.
**Recommendation: (c).** A missing ingredient at cooking time breaks the meal and trust; buying twice only costs money. (c) keeps both small. *Grade C.*

**Q7. How strongly to "use up what is at home".**
The two research files disagree: P1 ranks use-soon items above time, cost and variety; P3 puts them with preferences, near the bottom. (a) P1 order: right after safety and nutrient goals, before budget, time and variety. (b) P3 order: together with preferences.
**Recommendation: (a)** for perishables near their end and leftovers only (staples and long-life items stay low). That is where the waste evidence points, and items at home cost 0 lei, so it rarely conflicts with the budget. It never overrides a safety rule or the calorie floor. *Grade C.*

**Q8. Prices and shops on the list.**
(a) One national price estimate per item, with date and as a range. (b) Per-store prices with "one shop, cheapest basket" or "two shops" (up to 3 preferred stores). (c) No prices on the list, only plan cost.
**Recommendation: (a) at first, (b) once the weekly per-store baseline exists (PRICES and your 0006 override).** Prices are estimates and must look like estimates (0002 #15). *Grade C.*

**Q9. Where leftover and fridge times come from.**
(a) USDA FoodKeeper (CC0) categories, checked against EU or Romanian guidance, with a conservative cap. (b) Only a Romanian or EU authority (ANSVSA, EFSA), which may not exist in a usable form. (c) One fixed rule (e.g. 3 days for every cooked dish).
**Recommendation: (a), with (c) as the safe fallback until the check is done.** Leftovers cannot be built until a food-safety source is opened and cited; wording stays "use soon", never "safe". *Grade C; source unverified.*

**Q10. Pack sizes.**
(a) A hand-built Romanian pack-size table, checked in shops together with the price basket. (b) Only Open Food Facts pack sizes from scanned products. (c) No packs: the list shows grams only.
**Recommendation: (a).** No official list exists (EU pack sizes are free), Open Food Facts covers only what people scan, and grams alone ("340 g flour") are not how people shop. *Grade C.*

**Q11. Household list and pantry (with 0014).**
(a) One shared list and pantry per household, everyone can tick. (b) Shared list, private pantries. (c) Nothing shared.
**Recommendation: (a).** Coordinating with household members avoids duplicate buying (Schanes 2018, via a secondary review; unverified). Shared screens stay number-free (HH Q8). *Grade C.*

**Q12. How to choose between structural defaults later (horizon, dinners-only, number of leftover slots).**
(a) You decide the defaults now (Q1–Q3); alternatives are offered as user choices and Nouri compares them from its own data. (b) Extend 0012 so that structural defaults may also be randomised, with consent.
**Recommendation: (a).** 0012 allows randomising only timing and wording; (b) would reopen an accepted decision for a group of about five users, too small for a randomised comparison anyway. *Grade C.*

**Q13. What the person is shown about their planning.**
(a) "Weeks with a plan", forgiving, like the 0012 ring. (b) Percentage of planned meals eaten. (c) Nothing.
**Recommendation: (a).** (b) turns a helper into a test and conflicts with 0003 and 0012. *Grade C (Hayes 2021: average planning frequency, not perfect weeks, predicted weight loss).*

**Q14. Planner engine (technical, for completeness).**
(a) A step-by-step search written in Dart inside the engine, checked in CI against an exact solver run on the developer machine. (b) A native optimisation library inside the app. (c) Let the language model write the plan.
**Recommendation: (a).** No pure-Dart exact solver was found; native libraries break 0005's pure-Dart, same-result-everywhere rule; (c) fails on numbers (summary 9). Revisit (b) only if the measured gap is large. *Grade C for (a); B- against (c).*

---

## 8. Sources

All from P1, P2 and P3, where full references, quotes and verification notes are. Main ones:

- Wing RR et al. 1996. Int J Obes 20(1):56-62. PMID 8788323 (no DOI). RCT. Secondary (abstract).
- Hansel B et al. 2017. J Med Internet Res 19(11):e360. PMID 29117929. doi:10.2196/jmir.7947. RCT. Secondary (abstract).
- Ducrot P et al. 2017. Int J Behav Nutr Phys Act 14:12. PMID 28153017. doi:10.1186/s12966-017-0461-7. Verified (full text).
- Mills S et al. 2017. Int J Behav Nutr Phys Act 14:109. PMID 28818089. doi:10.1186/s12966-017-0567-y. Verified (full text).
- Wolfson JA et al. 2015. Public Health Nutr 18(8):1397-406. PMID 25399031. doi:10.1017/S1368980014001943.
- Tiwari A et al. 2017. Am J Prev Med 52(5):616-24. PMID 28256283. doi:10.1016/j.amepre.2017.01.017.
- Hayes JF et al. 2021. Ann Behav Med 55(1):14-23. PMID 32301494. doi:10.1093/abm/kaaa021.
- Westenhoefer J et al. 1999. Int J Eat Disord 26(1):53-64. PMID 10349584.
- Aloysius N et al. 2023. Appetite 186:106577. PMID 37121486. doi:10.1016/j.appet.2023.106577.
- Epstein LH et al. 2011. Am J Clin Nutr 94(2):371-6. PMID 21593492. doi:10.3945/ajcn.110.009035.
- Tonini P et al. 2023. Front Nutr. PMID 37876618. doi:10.3389/fnut.2023.1249310.
- Kopetsky A et al. 2021. J Acad Nutr Diet 121(7):1339-49. PMID 33589381. doi:10.1016/j.jand.2021.01.001.
- Patra E et al. 2024. Life 14(10):1238. PMID 39459538. doi:10.3390/life14101238. Verified (full text).
- Mathisen & Johansen 2022. JMIR Form Res 6(9):e38520. PMID 36053667. doi:10.2196/38520.
- Stancu V et al. 2016. Appetite 96:7-17. PMID 26299713. doi:10.1016/j.appet.2015.08.025.
- Stefan V et al. 2013. Food Qual Prefer 28(1):375-81. doi:10.1016/j.foodqual.2012.11.001. Unverified detail (excerpt).
- Fulkerson JA et al. 2008. Int J Behav Nutr Phys Act 5:55. PMID 18983668. doi:10.1186/1479-5868-5-55.
- WRAP. Household Food and Drink Waste in the UK 2021/22. https://wrap.ngo/resources/report/Household%20Food%20and%20Drink%20Waste%20in%20the%20United%20Kingdom%202021/22 (excerpt).
- USDA FSIS FoodKeeper data, CC0. https://catalog.data.gov/dataset/fsis-foodkeeper-data (file not opened).
- Benvenuti L & De Santis A 2020. Front Nutr. PMID 33240916. doi:10.3389/fnut.2020.562833.
- Eustachio Colombo P et al. 2019. IJERPH. PMID 31438517. doi:10.3390/ijerph16173019.
- Marić 2026. Nutrients. PMID 42884591. doi:10.3390/nu18193140.
- Raynor HA et al. 2012. Physiol Behav. PMID 22450259. doi:10.1016/j.physbeh.2012.03.012.
- Wang 2024. J Ren Nutr. PMID 39278578. doi:10.1053/j.jrn.2024.09.001. Bilen 2026. Front Nutr. PMID 41909033. doi:10.3389/fnut.2026.1765598. (And the other LLM evaluations in P3 §2.)
- van Rooijen et al. 2024. Resour Conserv Recycl 205:107559. doi:10.1016/j.resconrec.2024.107559 (excerpt; effect sizes not seen).
- Directive 2007/45/EC (pack sizes) and 98/6/EC (unit prices): EUR-Lex summaries, excerpts only.

# Recipes research, Q3: how many recipes does Nouri actually need?

Date: 2026-12-16. Question (Daniel, 2026-12-16): the target is now **10,000-15,000 recipes**, each passing a nutrient, safety and **taste** check. Is that the right number? What does research say about menu fatigue and food variety, how many dishes do people really cook, and after Nouri's filters (EU-14 allergens, vegetarian/vegan, Orthodox fast types, medicines, pregnancy, budget, time, meal type) how many recipes are left for one person from a pool of 150 / 1,000 / 10,000 / 15,000? How should the collection grow?

Related: [README.md](README.md) (licences, not redone here), [q1-tested-sources.md](q1-tested-sources.md), [q2-taste-quality-science.md](q2-taste-quality-science.md) (taste checking, base dishes + variants), decision 0008, 0002 (fasting, cost), research/areas/06-medications-supplements.md (medicine rules reused here).

**Grades.** **A** = peer-reviewed primary paper or review, abstract read via PubMed (DOI given). **B** = industry or official report, or a paper seen only as a search excerpt. **C** = commercial survey, company marketing, or **my own model and assumptions**. **[excerpt]** = wording from a search-engine excerpt; I did not open the page. **[unverified]** = not confirmed. Access limit: www.mla.com.au (the Australian meal-repertoire report) was blocked by the session network, so its numbers are from a search excerpt only.

No personal data was sent anywhere. No paid service was contacted.

---

## Summary

1. **People do not need thousands of dishes; they need enough *liked* dishes for their own constraints.** Households cook from a repertoire of roughly **14-46 main meals** (Australian industry study, B) and commercial surveys report as few as 7-9 (C). Food-diary data shows breakfast is the most repetitive meal and dinner the least (Pai & Sabharwal 2022, A). The monotony research gives a clear rule of thumb: the **same dish daily** quickly loses appeal (Meiselman 2000; Epstein 2011, A); **once a week** still builds boredom over 10 weeks without choice (Zandstra 2000, A); **free choice among a few options** reduces it most (Zandstra 2000, A).
2. **What sets the pool size is the hardest filter combination, not the average user.** My model (grade C, section 3) gives the liked main dishes left for one person. An unrestricted omnivore keeps ~70% of the pool: **150 recipes already give ~58 liked mains**. A strict-fast (no oil) weekday user keeps ~4%; a warfarin + strict fast + nut allergy + picky eater keeps ~3.6%. To give those people **60 liked mains** you need **~2,600-3,000** recipes; for a generous 150, **~6,500-7,600**.
3. **So 10,000-15,000 is not wrong as a long-run ceiling, but it is the wrong target to plan around.** The binding constraint is quality (q2: cook-testing capacity; v1's near-copies). A pool **designed for coverage** (more *de post*, allergen-free and quick dishes than a "typical" cookbook) needs roughly half the size for the same hard-case coverage (section 3.3). Variants (one base dish, fasting / milk-free / gluten-free versions) are legitimate here: a filtered user sees only one version, so variants add real variety *for them* without looking like near-copies, as long as the planner shows at most one version of a dish per window.
4. **Target the number per cell, not the total.** Track a **coverage matrix**: for each meal type × diet/fast type × major allergen × time/budget band, count recipes that pass all checks. Grow where cells are thin. Suggested thresholds: ≥30 liked mains per realistic persona = usable; ≥60 = good; ≥150 = generous (headroom for nutrient and cost optimisation).
5. **Recommended ramp (quality first):** launch with **~150-300 cook-tested base dishes** (fine for Daniel; 0008 point 2 survives as a *launch* number). Then **~1,000** (300-400 base dishes + variants) as the first real target, then **~3,000** focused on thin cells. Go to 10,000+ only if in-app data shows users with real constraints running out (repeats, vetoes, "nothing to eat" on fast days) **and** the taste gate's pass rate holds. Report it honestly as "N dishes, M variants".

---

## 1. Findings: monotony, sensory-specific satiety, variety and adherence

| # | Source | What was found | What it means for Nouri | Grade |
|---|---|---|---|---|
| 1.1 | Rolls BJ, Rolls ET, Rowe, Sweeney. *Sensory specific satiety in man.* Physiol Behav 27(1):137-42 (1981). PMID 7267792, [doi:10.1016/0031-9384(81)90310-3](https://doi.org/10.1016/0031-9384(81)90310-3) | Founding paper of **sensory-specific satiety**: the pleasantness of a food eaten falls more than that of foods not eaten (abstract not in PubMed; finding as summarised in 1.2) | Variety matters **within a meal and a day** (do not plan the same flavour profile at lunch and dinner) | A (summary via 1.2) |
| 1.2 | Raynor & Epstein. *Dietary variety, energy regulation, and obesity.* Psychol Bull 127(3):325-41 (2001). PMID 11393299, [doi:10.1037/0033-2909.127.3.325](https://doi.org/10.1037/0033-2909.127.3.325) | Review of 39 studies: "food consumption increases when there is more variety in a meal or diet and … greater dietary variety is associated with increased body weight and fat". Mechanism: sensory-specific satiety / habituation | Variety is **double-edged**: it keeps food appealing but also raises intake. For weight-loss users, **variety of energy-dense snacks** should be *limited*, not maximised | A |
| 1.3 | Epstein, Temple, Roemmich, Bouton. *Habituation as a determinant of human food intake.* Psychol Rev 116(2):384-407 (2009). PMID 19348547, [doi:10.1037/a0015074](https://doi.org/10.1037/a0015074) | Review: repeated food cues produce habituation, which ends eating; memory of recent meals affects it | Theory behind spacing repeats | A |
| 1.4 | Epstein et al. *Long-term habituation to food in obese and nonobese women.* Am J Clin Nutr 94(2):371-6 (2011). PMID 21593492, [doi:10.3945/ajcn.110.009035](https://doi.org/10.3945/ajcn.110.009035) | RCT, n = 32. Mac and cheese 5 times: **daily for 1 week** gave faster habituation and less intake; **once weekly for 5 weeks** did not show long-term habituation | **Daily repeats of a main dish wear out; weekly repeats are much safer.** Small study, one food | A |
| 1.5 | Zandstra, de Graaf, van Trijp. *Effects of variety and repeated in-home consumption on product acceptance.* Appetite 35(2):113-9 (2000). PMID 10986104, [doi:10.1006/appe.2000.0342](https://doi.org/10.1006/appe.2000.0342) | n = 105, a meat sauce **once a week for 10 weeks** at home. "Substantial increase in boredom and decline in acceptance" even at once a week; largest in the monotony group, **least in the free-choice group** (choice among 3 flavours), imposed variation in between | Even weekly repeats bore people over months. **Letting the user choose** among a few options beats the planner imposing variety. Supports "swap" buttons with 2-3 alternatives | A |
| 1.6 | Meiselman, deGraaf, Lesher. *The effects of variety and monotony on food acceptance and intake at a midday meal.* Physiol Behav 70(1-2):119-25 (2000). PMID 10978486, [doi:10.1016/s0031-9384(00)00268-7](https://doi.org/10.1016/s0031-9384(00)00268-7) | Same lunch 5 days: acceptance and intake fell; varied week: no fall. "Monotony can occur with acceptable foods." **Potato (staple) resisted monotony; green beans did not** | Staples (bread, potatoes, mămăligă, rice) can repeat often; the **"main" component** is what needs variety. Recipe count should be spent on mains, not sides | A |
| 1.7 | Hirsch, Kramer, Meiselman. *Effects of food attributes and feeding environment … twenty-year program of military ration research.* Appetite 44(1):33-45 (2005). PMID 15604032, [doi:10.1016/j.appet.2004.04.010](https://doi.org/10.1016/j.appet.2004.04.010) | Rations as sole food in the field: intake too low, weight loss. Same rations in a cafeteria setting for 3-42 days: intake normal. Monotony is one factor among acceptability, context, ease | Variety is **not the only lever**: context, ease of preparation, appropriateness for time of day matter as much. Quick, easy recipes count | A |
| 1.8 | Kramer, Lesher, Meiselman. *Monotony and choice: repeated serving of the same item to soldiers under field conditions.* Appetite 36(3):239-40 (2001). PMID 11358349, [doi:10.1006/appe.2001.0395](https://doi.org/10.1006/appe.2001.0395) | Conference abstract (no abstract in PubMed) | Supports 1.5-1.7; not used for numbers | A (record only) |
| 1.9 | Raynor et al. *Limiting variety in non-nutrient-dense, energy-dense foods during a lifestyle intervention: an RCT.* Am J Clin Nutr 95(6):1305-14 (2012). PMID 22552025, [doi:10.3945/ajcn.111.031153](https://doi.org/10.3945/ajcn.111.031153) | n = 202, 18 months. Limiting variety of energy-dense snacks ("non-nutrient-dense, energy-dense foods") to 2 choices reduced their variety and energy intake at 6, 12 and 18 mo, and the hedonic rating of one chosen snack fell more, but **weight loss did not differ** (-9.9% vs -9.6%) | Restricting variety in one area did not worsen weight loss; nor did it add any. (Adherence itself was not the outcome measured.) **No evidence that a huge recipe library by itself improves diet outcomes** | A |
| 1.10 | Pai & Sabharwal. *Food Habits: Insights from Food Diaries via Computational Recurrence Measures.* Sensors 22(7):2753 (2022). PMID 35408366, [doi:10.3390/s22072753](https://doi.org/10.3390/s22072753) | MyFitnessPal public diaries: "Recurrence is the strongest at breakfast, weakest at dinner, and higher on weekdays than on weekends"; food items recur more than whole meals | **Breakfast needs few recipes; dinner needs the most.** Weekend slots can carry the longer, more special recipes | A |

**Not found:** a study that measured diet-app retention or diet adherence as a function of **recipe library size**. I found none (searched PubMed for adherence + boredom/monotony; no matches). The link "more recipes → better adherence" is therefore **unproven** for Nouri.

## 2. Findings: how many dishes people actually cook

| # | Source | Finding | Grade |
|---|---|---|---|
| 2.1 | Meat & Livestock Australia, *Main meal repertoires* report ([PDF](https://www.mla.com.au/globalassets/mla-corporate/blocks/research-and-development/main-meal-repertoires.pdf)) | "The repertoire varies from **14 to 46 meals**, depending on life stage and lifestyle"; it peaks when children join the household; "the more limited the resources, the more limited the number of meals regularly cooked" [excerpt; host blocked]. Verifier's search excerpt (2026-12-16) adds: the range is meals cooked **in a six-month period**, from an online survey of **928 main meal preparers, June 2010** (companion PDF [d.mhn.0036](https://www.mla.com.au/contentassets/dacfdc28ef6647078e8d7d2579bb5c9d/d.mhn.0036_main_meal_repertoires.pdf)) [excerpt] | B |
| 2.2 | UK survey of 4,000 mothers (sponsor: Merchant Gourmet), via [RetailWire](https://retailwire.com/discussion/mothers-rely-on-limited-number-of-recipes-for-the-family) | "Average" mother relies on **9** different meals [excerpt] | C (commercial) |
| 2.3 | UK Organix survey, via [Candis](https://www.candis.co.uk/?p=18558) | 40% serve "the same seven meals" to children week in, week out [excerpt] | C (commercial) |
| 2.4 | Khare & Inman. *Habitual behavior in American eating patterns: the role of meal occasions.* J Consum Res 32(4):567-575 (2006), [IDEAS](https://ideas.repec.org/a/oup/jconrs/v32y2006i4p567-575.html) | Habit carry-over (same as yesterday) is strongest at breakfast and stronger within the same meal occasion than across meals [excerpt] | B |
| 2.5 | HelloFresh menus ([menus and plans](https://hellofresh.com/about/menus-and-plans)) | Reports "100+" weekly menu options in 2025, incl. sides and add-ons; older figures 40-60 dinner recipes a week [excerpt]. A large commercial kitchen rotating ~40-60 new dinners a week is roughly 2,000-3,000 a year **[my arithmetic, unverified]** | C |

**Reading.** A household's real repertoire is **tens** of mains, not hundreds. A planner app needs more than one household's repertoire because (a) it does not know in advance which dishes each person likes, and (b) filters remove many. But the *per-person* need is in the tens to low hundreds.

## 3. Combinatorics for Nouri (my model, grade C)

### 3.1 How many liked mains one person needs

Built from section 1-2 (assumptions marked):

- Lunch + dinner = 14 main slots a week. Romanian home cooking uses leftovers (a *ciorbă* or *tocană* lasts 2-3 days) **[assumption]**, so ~7 distinct mains a week.
- No main repeated within ~4 weeks (1.4: weekly is safe short-term; 1.5: boredom still builds over 10 weeks) → **~28 distinct mains per 4-week cycle**.
- Seasons (summer vs winter dishes) roughly double the set over a year → **~40-60**.
- The planner must also hit nutrient, cost and time targets and offer 2-3 alternatives per swap (1.5). Give it **×2-3 headroom**.

Thresholds used below: **30 liked mains = usable; 60 = good; 150 = generous.** Breakfast needs far less (1.10; staples resist monotony, 1.6): ~10-20 liked breakfasts. Snacks: ~10-20.

### 3.2 What survives the filters

Pool split: 20% breakfast, 55% mains, 25% snacks/desserts. Pass rates (fraction of a Romanian-first, general pool that passes) are **design assumptions** to be replaced by real counts once recipes exist:

| Filter | Assumed pass rate | Basis |
|---|---|---|
| Ordinary dislikes (per user) | 70%; picky eater 40% | assumption |
| Orthodox fast, oil allowed (= vegan) | 30% | assumption; Romanian *de post* canon is large |
| Orthodox strict fast, no oil | 10% | assumption |
| Vegetarian | 45% | assumption |
| Gluten-free (coeliac) | 45% overall; 50% of vegan dishes | assumption (bread, pasta, flour roux, *găluște*) |
| Milk-free | 65% | assumption (smântână, telemea in many dishes) |
| Nut allergy | 90% | assumption |
| Pregnancy-safe | 92% | assumption (raw egg, unpasteurised cheese, liver, some fish) |
| MAOI / tyramine | 85% | assumption (aged cheese, cured meats, fermented soy); rule from research/areas/06 A8 |
| Low potassium (CKD, spironolactone) | 40% | assumption; rule from research/areas/06 A11 |
| Vitamin K (warfarin/acenocoumarol) | ~100%, **not a filter** | research/areas/06 A1: "consistency beats avoidance". Planner keeps vitamin K steady, does not remove greens |
| Low budget band | 50% | assumption |
| Weekday ≤30 min | 50%; 60% among strict-fast dishes | assumption |

Filters are multiplied, with nested ones conditioned (e.g. milk-free is automatic on a fast day). Real filters are correlated, so treat results as ±50%.

**Liked main dishes left for one person, by pool size:**

| Persona | Pass | 150 | 1,000 | 3,000 | 10,000 | 15,000 |
|---|---|---|---|---|---|---|
| P1 omnivore, no restrictions | 70% | 58 | 385 | 1,155 | 3,850 | 5,775 |
| P2 omnivore, weekday ≤30 min, low budget | 17.5% | 14 | 96 | 289 | 962 | 1,444 |
| P3 Orthodox fast day, oil allowed | 21% | 17 | 116 | 347 | 1,155 | 1,732 |
| P4 Orthodox strict fast (no oil), ≤30 min | 4.2% | **3** | 23 | 69 | 231 | 346 |
| P5 pregnant + milk allergy + low budget | 20.9% | 17 | 115 | 345 | 1,151 | 1,727 |
| P6 vegan + coeliac | 10.5% | 9 | 58 | 173 | 578 | 866 |
| P7 CKD low-K + low budget + ≤30 min | 7% | 6 | 38 | 116 | 385 | 577 |
| P8 MAOI + vegetarian + nut allergy + picky | 13.8% | 11 | 76 | 227 | 757 | 1,136 |
| P9 warfarin + strict fast + nut allergy + picky | 3.6% | **3** | 20 | 59 | 198 | 297 |
| P10 milk+egg+wheat allergy, fast day, picky | 6% | 5 | 33 | 99 | 330 | 495 |

**Pool size needed to reach each threshold:**

| Persona | 30 liked mains | 60 | 150 |
|---|---|---|---|
| P1 | 78 | 156 | 390 |
| P2 | 312 | 623 | 1,558 |
| P3 | 260 | 519 | 1,299 |
| P4 | 1,299 | 2,597 | 6,494 |
| P5 | 261 | 521 | 1,303 |
| P6 | 519 | 1,039 | 2,597 |
| P7 | 779 | 1,558 | 3,896 |
| P8 | 396 | 792 | 1,981 |
| P9 | 1,515 | 3,030 | 7,576 |
| P10 | 909 | 1,818 | 4,545 |

### 3.3 Designing the pool beats growing it

If the pool is built **on purpose** for coverage (my assumption: strict-fast share 10% → 20%, oil-fast/vegan share 30% → 45%, gluten-free share among vegan dishes 50% → 70%), the hard cases improve a lot for the same total:

| Persona | Pass (designed) | Pool for 60 liked mains | Pool for 150 |
|---|---|---|---|
| P4 strict fast, ≤30 min | 8.4% (was 4.2%) | 1,299 (was 2,597) | 3,247 (was 6,494) |
| P6 vegan + coeliac | 22% (was 10.5%) | 495 (was 1,039) | 1,237 (was 2,597) |
| P9 warfarin + strict fast + nuts + picky | 7.2% (was 3.6%) | 1,515 (was 3,030) | 3,788 (was 7,576) |
| P10 milk+egg+wheat, fast day, picky | 12.6% (was 6%) | 866 (was 1,818) | 2,165 (was 4,545) |

This is cheap for Romania: the *de post* canon (fasole bătută, iahnie, sarmale de post, ciorbă de legume, tocăniță de ciuperci, zacuscă, mâncare de cartofi, etc.) is naturally vegan and often gluten-free.

### 3.4 Context for the hard cases

- **Fast days are many.** Orthodox calendars give roughly **180-200 fast days a year** (Wednesdays, Fridays and four seasons) [excerpt, general Orthodox sources, e.g. [OrthodoxWiki](https://orthodoxwiki.org/Fasting); B/C]; no Romanian church source with an exact total was found **[unverified]**. The seasons studied in Crete: Christmas 40 d, Lent 48 d, Assumption 15 d (Sarri et al., Br J Nutr 92(2):277-84, 2004, PMID 15333159, [doi:10.1079/BJN20041197](https://doi.org/10.1079/BJN20041197), A). **Lent alone is 48 consecutive days** of fast meals, so fast-day coverage must be planned like a separate diet.
- **Strict (no-oil) days** in Romanian practice apply mainly to Lent weekdays and for stricter observers **[unverified how many Nouri users keep them]**. 0002 #9 commits to all strictness levels, so P4/P9 are real requirements, not edge cases.
- **Allergies are individually rare but many in total.** Self-reported lifetime prevalence in Europe: milk 6.0%, wheat 3.6%, egg 2.5%, peanut 1.3%, tree nuts 2.2% (Nwaru et al., Allergy 69(8):992-1007, 2014, PMID 24816523, [doi:10.1111/all.12423](https://doi.org/10.1111/all.12423), A); challenge-confirmed rates are far lower (0.1-0.6%). For a private app the point is not prevalence but that **each affected user** needs enough left.

## 4. Is 10,000-15,000 the right target?

**As a long-run ceiling, it is defensible; as a build target, no.**

- **For it:** the hardest realistic combinations (strict fast + medicine + allergy + picky eater) need ~2,600-7,600 recipes in a general pool to reach 60-150 liked mains (section 3.2). Daniel's instinct that restricted users need a big pool is correct.
- **Against it:** (a) a designed pool reaches the same coverage at roughly half the size (3.3); (b) every recipe must pass a taste gate, and q2 found ~10-15k *distinct, good* Romanian-first dishes unrealistic without cook-testing; v1 shows what happens when count beats quality; (c) no study links library size to adherence (section 1); (d) for the typical user, 1,000 well-made recipes already give ~385 liked mains, far beyond the 14-46 a household actually cooks (2.1).
- **The honest metric** is not the total but the **thinnest cell** of the coverage matrix: "every supported persona has ≥ 60 liked, checked mains, ≥ 15 breakfasts and ≥ 15 snacks". Counted as **dishes** and **variants** separately (q2 recommendation 4).

## 5. Recommendations

1. **Replace "about 150 at launch" with a two-part target in 0008:** "Launch: ~150-300 base dishes, cook-tested where Daniel eats them. Goal: every supported persona has ≥ 60 liked mains, ≥ 15 breakfasts and ≥ 15 snacks after filters; total size follows from that (expected ~1,000-3,000; ceiling 10,000-15,000 only if data shows the need)."
2. **Build a coverage-matrix check into the recipe build (0004/0010).** At every build, count recipes per cell (meal type × diet/fast type × each EU-14 allergen-free × pregnancy × low-K × tyramine-safe × time band × budget band) and print the thinnest cells and the 10 personas above. Fail a release if a supported persona drops below "usable" (30 mains).
3. **Write for the thin cells first.** Order: Romanian *de post* mains (oil and no-oil), quick weekday mains, milk-free and gluten-free versions of staples, low-potassium mains, then breadth. Prefer dishes that are naturally free of an allergen over "free-from" substitutes (substitutes are where taste fails; q2).
4. **Use variants on purpose, show them carefully.** A base dish may carry tested variants (fast, milk-free, gluten-free, low-K). The planner shows **at most one version of a dish per 4-week window** to a user, so variants fill filters without feeling like near-copies.
5. **Planner rules from the monotony evidence:** no main dish twice within ~4 weeks (soft) and never on consecutive days except planned leftovers; staples and breakfasts may repeat freely; offer **2-3 swap choices** rather than one fixed plan (1.5); do not maximise variety of energy-dense snacks for weight-loss users (1.2, 1.9); weekends get the longer dishes (1.10).
6. **Quality-first ramp:**

| Stage | Size | Content | Gate to move on |
|---|---|---|---|
| 0, private launch | 150-300 | Romanian staples + *de post*, all meal types; Daniel cook-tests what he eats | All pass q2 checks; Daniel's "make again" ≥ ~80% on what he cooked **[threshold is my suggestion]** |
| 1 | ~1,000 (300-400 base dishes + variants) | Fill the coverage matrix to "usable" for all 10 personas; quick and budget mains | Matrix green at 30; taste-gate pass rate stable; near-duplicate filter clean |
| 2 | ~3,000 | Thin cells to "good" (60); everyday European dishes using Romanian ingredients | In-app data (if more users): repeats/vetoes concentrated in specific cells |
| 3 | 10,000-15,000 (ceiling) | Only cells where data shows exhaustion; seasonal breadth | Taste gate holds at this rate; not before evidence of need |

7. **Measure, then grow.** Log (on-device, private) per user: share of plan slots where the planner had < 5 candidates, swap and veto rates, repeats. These tell where the pool is too thin far better than any total.

## 6. Unverified and open items

- All pass rates in 3.2-3.3 are **my assumptions**; replace them with real counts once ~300 recipes exist. Correlations between filters are ignored (±50%).
- The leftovers assumption (~7 distinct mains a week) and the 4-week no-repeat window are inferences from 1.4-1.5, not tested in Romanian households.
- MLA repertoire report (2.1): full report not read (host www.mla.com.au blocked). Six-month window, online survey, n = 928, June 2010 come from a search excerpt only.
- UK survey figures (2.2, 2.3) are sponsor surveys, quoted via secondary sites.
- HelloFresh annual recipe count (2.5): my arithmetic.
- Number of Romanian Orthodox fast days and how many are strict (no oil): no Romanian church source with a total found.
- No study found linking recipe-library size to diet-app retention or dietary adherence.
- Rolls 1981 (1.1) and Kramer 2001 (1.8): no abstract in PubMed; content as summarised by later reviews.

---

## Verification (adversarial check, 2026-12-16)

Done by a second agent. All 12 PubMed records (1.1-1.10, Sarri 2004, Nwaru 2014) were re-opened via PubMed metadata. The model numbers in section 3 were recomputed. Web items were checked by search where hosts allowed it (orthodoxwiki.org, ideas.repec.org and www.mla.com.au do not resolve in this session). No licence claims are made in this file, so there were no licence quotes to check. No personal data was sent and no paid service was used.

**Checked and correct**
- Citations (authors, journal, volume, pages, year, PMID, DOI) for 1.1-1.10, Sarri 2004 and Nwaru 2014 all match PubMed.
- Quoted wording matches the abstracts: Raynor & Epstein 2001 ("food consumption increases ... body weight and fat"); Zandstra 2000 (n = 105, once a week for 10 weeks, "substantial increase in boredom and decline in acceptance", free-choice < imposed < monotony); Meiselman 2000 ("monotony can occur with acceptable foods", potato resisted and green beans did not); Pai & Sabharwal 2022 (the recurrence sentence); Epstein 2011 (n = 32, daily vs once a week, habituation with daily serving only); Hirsch 2005 (3-42 days, context factors); Sarri 2004 (40 / 48 / 15 days).
- Nwaru 2014 figures. The abstract names 8 foods but gives only 7 self-reported values, so fish/shellfish are ambiguous there. The values the file uses (milk 6.0, egg 2.5, wheat 3.6, peanut 1.3, tree nuts 2.2) follow the abstract's order. The challenge-confirmed range of 0.1-0.6% is correct.
- Rolls 1981 and Kramer 2001 have no PubMed abstract, as stated.
- Khare & Inman 2006: bibliographic details and the finding ("carryover habit strongest at breakfast", stronger within a meal than across meals) confirmed by search excerpt (still grade B, excerpt).
- "180-200 fast days a year": parish and popular sources found by search give 180-200 (one gives 180-220). No official count exists. Grade B/C, excerpt, as stated.
- Personas P1-P8 and P10, the 3.3 designed-pool figures for P4, P6 and P10, and every pool-size threshold except P9 recompute correctly. The model is: pool × 55% mains × product of pass rates.
- Cross-references hold. research/areas/06 A1 (vitamin K: steady, not avoided), A8 (tyramine) and A11 (potassium) say what this file claims. 0002 #9 commits to all fasting strictness levels. q2 summary point 4 says 10-15k *distinct, good* dishes is not realistic.
- The recommendations follow from the evidence. They are explicitly based on a grade-C model plus monotony studies of single foods. The file says that no study links library size to adherence (I agree: none was found).

**Fixed**
1. **P9 arithmetic.** The stated factors (strict fast 10% × nut 90% × picky 40%, warfarin not a filter) give **3.6%, not 3.2%**. Corrected the P9 rows in 3.2: 3 / 20 / 59 / 198 / 297 liked mains, and pool sizes of 1,515 / 3,030 / 7,576. Corrected the designed-pool P9 row in 3.3: 7.2%, 1,515 for 60 and 3,788 for 150. Updated the knock-on ranges in Summary 2 (~2,600-3,000 for 60; ~6,500-7,600 for 150) and in section 4 (~2,600-7,600). The conclusions do not change.
2. **Raynor 2012 (1.9).** The file said the hedonic rating of snacks fell. In the abstract, the hedonic rating of *one chosen* snack fell more. The file also said "does not break adherence", but adherence was not measured; the outcome was weight loss. Both reworded.
3. **MLA (2.1).** Added from a search excerpt: the 14-46 range is meals cooked over six months, from an online survey of 928 main meal preparers in June 2010. Added the companion PDF URL. This makes the "repertoire" a six-month count, not a weekly rotation, which supports the "tens, not hundreds" reading.

**Still unverified**
- Everything already listed in section 6, in particular all pass rates (grade C) and the leftover and 4-week rules.
- The MLA full report, Khare & Inman full text, the OrthodoxWiki page and the UK sponsor surveys (2.2, 2.3) were not opened (host blocked or excerpt only). The HelloFresh figures were not re-checked.
- Note for the planner, not a pool-size issue: area 06 A1 lists **fasting periods** among the big diet changes that matter for vitamin K antagonists. For P9 the safety need is the INR prompt from 0002 #9, not more recipes.
- Small tension with q2: q2 suggests "≥ 300 cook-tested base dishes and up to ~10k checked variants", while this file suggests launching with 150-300 and growing to ~1,000-3,000. These fit together as stages (q2's figure is a ceiling), but decision 0008 should state one number.

**Verdict: sound-after-fixes.** The evidence is cited correctly and the main reasoning holds: plan per coverage cell, design the pool for the hard cases, put quality first, and treat 10-15k as a ceiling only. One persona's arithmetic and two wording points were corrected. The pool-size model is still a grade-C assumption set.

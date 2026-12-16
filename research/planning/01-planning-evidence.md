# P1. Meal planning: what the evidence says, and design rules for Nouri

For Daniel. Written 2026-12-16 for decision 0013 (meal planning and shopping lists are required; the plan period defaults to a week but can be changed; the list accounts for what is already at home).

**Scope.** Associations and trials that link meal planning, home cooking and shopping lists with diet quality, weight, cost, food waste and adherence. What people who plan actually do: how far ahead, how often, whether they keep to the plan, whether they plan only some meals. Rigid vs flexible plans. Leftovers and batch cooking. Which planning horizon people prefer. Output: design rules with grades.

**Builds on, does not repeat:** `research/behaviour/README.md` (cited **BEH**): drop-out is normal, aim for "enough", no guilt, "If X, then I will Y", lapses are the main event. Decisions 0002 (cost is core, Orthodox fasting), 0006 (food data and prices), 0008 (recipes with grams and servings), 0012 (low burden, no guilt, forgiving consistency), 0013 (scope), and 0003 (eating-disorder protections).

**Method.** PubMed (MCP: search, abstracts and PMC full texts) and web search on 2026-12-16. Full texts were read for [1], [5], [9] and [17]; the rest are quoted from abstracts. The hosts `pmc.ncbi.nlm.nih.gov` and `www.mdpi.com` could not be reached with the web fetch tool in this session, so full texts came through the PubMed tool instead. Papers outside PubMed (food-waste and consumer studies) were seen only as search-result summaries and are in the Unverified list where it matters.

**Grades** (same scheme as `research/behaviour/README.md`): **A** = meta-analyses of RCTs. **B** = RCTs, micro-randomised trials, or strong and consistent studies. **C** = observational, lab, qualitative, expert opinion, industry data, or a Nouri design choice.

**One warning up front.** Almost all the evidence that planning helps comes from **cross-sectional** studies of people who already plan. People who care about healthy eating are more likely to plan (the authors of the largest study say so themselves [1]). Only two randomised trials isolate the effect of *being given* a meal plan and shopping list [7, 8], and both were in weight-loss or diabetes programmes. **No trial has compared rigid with flexible plans, tested a planning horizon, or tested leftovers or batch cooking.** Those rules below are design choices (C).

---

## Summary (the eight things that matter)

1. **People who plan meals eat somewhat better and are less often obese, but the effect is small and causality is unproven.** In 40,554 French adults, planners had slightly higher adherence to French dietary guidelines (OR 1.13 for top vs bottom quartile) and more food variety (OR 1.25), and lower odds of obesity (women OR 0.79, men OR 0.81) [1]. Intakes of energy and food groups differed only slightly. **C** (large, adjusted, cross-sectional; volunteers interested in nutrition).
2. **Being *given* a structured meal plan and a grocery list improves weight loss in a programme. That was the active part of providing food.** In an RCT of 163 women, adding meal plans and grocery lists to standard behavioural treatment gave −12.0 vs −8.0 kg at 6 months and −6.9 vs −3.3 kg one year later; giving the food itself (free or shared-cost) added nothing more [7]. A fully automated web programme with personalised menus and a shopping list raised a diet-quality score vs general advice in type 2 diabetes (+4.55 vs −1.68 DQI-I points, n = 120, 16 weeks) [8]. **B** (two RCTs, specific populations, one from 1996).
3. **Regular planning matters more than any single perfect plan.** In a 40-week worksite weight-loss programme (n = 139), people who planned meals more often *on average* lost more weight; a person's own ups and downs in meal planning (asked at weeks 0, 10, 20, 30 and 40) did not predict their BMI [9]. Successful weight-loss maintainers more often "planned meals on most days" (35.9% vs 24.9%) [10]. **C.**
4. **Most planners plan a few days ahead, not a week.** Among French planners, 79% planned for "a few days", 20% for one week and 1% for two weeks or more; 46% planned several times a week and 35% once a week; 15% planned "not regularly" [1]. 56% planned from "ingredients available during grocery shopping", 41% from their own recipe repertoire, and 2.5% from internet or apps [1]. **C** (one large descriptive survey; consistent with consumer surveys [U4]). *Caveat (verification): the questionnaire defined planning as "to plan ahead the foods that will be eaten for the next few days", which probably pushed answers towards "a few days"; treat 79% as an upper-leaning estimate.*
5. **Planning is often given up.** 17.3% of the French sample had planned meals in the past and stopped; 25.3% had never planned [1]. Planning is "perceived as complex and time consuming", and "fatigue and time scarcity can also decrease the likelihood for following meal plans" (both [1], citing earlier studies, not its own data). **C.** This matches BEH: drop-out is normal, design for coming back.
6. **Home cooking is a plausible pathway (hypothesised by [1], not tested), and it costs no more.** Note that [1] adjusted for cooking frequency and still found the planning association, so cooking does not explain all of it. Eating home-cooked main meals more than 5 times a week (vs fewer than 3) went with +62 g fruit and +98 g vegetables a day and 28% lower odds of overweight (UK, n = 11,396) [5]. Cooking dinner 6–7 times a week went with fewer kilojoules, less fat and less sugar (US, n = 9,569) [4]. Frequent home cooking went with *lower* total food spending ($273 vs $330 per person per month) and higher diet quality (US, n = 437) [6]. Meal-planning skills were the one factor linked with making more than 70% of family evening meals at home (OR 1.27) [11]. **C** (all cross-sectional).
7. **Planning, shopping lists and leftovers are the main household levers against food waste, and the newest expert model recommends *shorter-term, flexible* planning.** A survey of Romanian consumers found planning and shopping routines were key predictors of food waste [15, unverified detail]. A 42-study systematic review puts leftover management, meal planning and food preparation skills first among waste interventions [14]. A 2026 psychological model of household waste names "promoting shorter term, flexible meal planning" as one of two main levers [13]. **C.**
8. **Nothing tests rigid vs flexible plans directly. The nearest evidence favours flexibility.** "Rigid control" of eating went with more disinhibition, higher BMI and more binge eating; "flexible control" with lower BMI and more weight-loss success (n = 54,517 programme users plus 1,838 population sample) [18]. These are traits, not plan designs. **C** for plans. Combined with 0003 and 0012, this is reason enough to make every plan easy to change and never to frame a change as failure.

**Bottom line for 0013.** Keep a week as the default (Daniel's choice), but build the plan so that **the next 2–3 days are concrete and the rest is a light sketch** that fills in as the week goes. Let people plan **only some meals** (most often dinners). Make **swap, skip, move and "we ate out"** one tap with no penalty. **Build leftovers and "cook once, eat twice" into the plan.** **Start the plan from what is at home** (pantry) and what is cheap this week, not only from recipes. Judge success by **"did planning happen most weeks"**, not "did you eat exactly what was planned".

---

## 1. Findings

### 1.1 Meal planning, diet quality and weight

| Finding | Population, design | Numbers (quoted) | Grade | Ref |
|---|---|---|---|---|
| Planners eat slightly better, with more variety | 40,554 French adults, NutriNet-Santé, cross-sectional, repeated 24-h records + FFQ | "Meal planners were more likely to have a higher mPNNS-GS (OR quartile 4 vs. 1 = 1.13, 95% CI: [1.07–1.20]), higher overall food variety (OR quartile 4 vs. 1 = 1.25 …)" | C | [1] |
| Planners less often obese | same | "In women, meal planning was associated with lower odds of being overweight (OR = 0.92 [0.87–0.98]) and obese (OR = 0.79 [0.73–0.86]). In men, the association was significant for obesity only (OR = 0.81 [0.69–0.94])." | C | [1] |
| The differences in intakes are small | same, full text | "only small differences were observed with energy, macronutrient and food group intakes"; vegetables 315 vs 308 g/day adjusted | C | [1] |
| Reverse causation is likely | same, authors' discussion | "reverse causality cannot be excluded since individuals interested in having a healthy diet might be more likely to plan their meals" | — | [1] |
| Meal plans + grocery lists improve weight loss; food itself adds nothing | 163 overweight women, US, RCT, 6 months + 1-year follow-up | "−8.0 kg vs −12.0, −11.7 and −11.4 kg … at follow-up one year later (−3.3 kg vs −6.9, −7.5 and −6.6 kg)"; "the component of food provision that is responsible for its success is the provision of highly structured meal plans and grocery lists" | B | [7] |
| Why plans helped | same | People given plans "were more likely to exhibit an eating pattern of three meals/day, had more definite plans regarding what to eat and reported more favorable changes in foods stored in their homes" | B | [7] |
| Automated personalised menus + shopping list raise diet quality | 120 adults with type 2 diabetes and abdominal obesity, France, RCT, 16 weeks | DQI-I "+4.55, SD 5.91 vs −1.68, SD 5.18; between arms P<.001"; weight, waist and HbA1c also improved | B | [8] |
| Planning *regularly* predicts weight loss | 139 adults, 40-week worksite programme, repeated measures | "higher average meal planning frequency (B = −0.029 …) … was associated with greater weight loss"; within-person variation in meal planning (measured every 10 weeks) did not predict BMI; within-person *exercise* planning did (B = 3.17) | C | [9] |
| Maintainers plan more | US mail survey (Styles 2004) | "planned meals (35.9% vs. 24.9%)" on most days, successful vs unsuccessful | C | [10] |
| Students who plan eat more fruit and vegetables | 1,108 first-year US students, cross-sectional | "practicing meal planning behaviors are associated with greater fruit and vegetable intake and lower BMI" | C | [12] |
| Planning did not explain a healthier home food stock | 196 adults, US, home food inventories | "Meal planning and grocery list use did not explain the relationship between a weight loss attempt and obesogenic foods or FV in the home" | C | [21] |

**Reading.** The association is consistent but small, and the people studied are often health-conscious. The two RCTs show that *handing people a concrete plan and list* helps inside a structured programme. Nouri is closer to that than to "teaching people to plan", which supports generating plans for the user rather than asking them to build plans from scratch.

### 1.2 Home cooking (the likely mechanism), cost

| Finding | Population, design | Numbers (quoted) | Grade | Ref |
|---|---|---|---|---|
| More home-cooked main meals, better diet and less adiposity | 11,396 UK adults aged 29–64, Fenland, cross-sectional, measured BMI, DEXA, plasma vitamin C | ">5 vs <3/week … consumed 62.3 g more fruit (99% CI 43.2 to 81.5) and 97.8 g more vegetables"; "28% less likely to have overweight BMI (99% CI 8 to 43%)". Authors: "Infrequent home cooking, such as a weekly Sunday lunch, is unlikely to be of benefit"; benefits were strongest at >5/week | C | [5] |
| Cooking dinner 6–7 times a week, fewer kJ and less sugar | 9,569 US adults, NHANES 2007–10 | "9054 v. 9627 kJ … sugar (119 v. 135 g)" vs 0–1 times/week | C | [4] |
| Home cooking costs no more and improves diet quality | 437 adults, Seattle | "frequent at-home cooking was associated with higher HEI-2010 (β=7.4)"; per-person food spending "$330/month among low vs $273/month among high cooking group … without any significant increase in at-home food expenditures" | C | [6] |
| Meal planning skills, more evening meals at home | 108 US families, real-time (EMA) meal reports | "only meal planning skills (odds ratio=1.27, 95% CI 1.06 to 1.51) was significantly associated with odds of preparing more than 70% of evening meals at home" | C | [11] |
| Time and tastes are the barriers | 30 mothers, US, focus groups | Barriers: "limited time, cooking for multiple needs and tastes, exposure to food and sales while shopping, and food cost" | C | [22] |
| Planning is about organisation on weekdays, pleasure at weekends | 53,025 French adults | Constraints mattered more than pleasure on weekdays (3.77 vs 3.42) and the reverse at weekends; "Organization was more important on weekdays" | C | [20] |

**Cost of planning itself.** No study found here measured whether *meal planning* (as opposed to cooking at home) lowers spending. The cost case rests on home cooking [6] and on less waste (1.4). Mark as a gap.

### 1.3 Shopping lists

| Finding | Population, design | Numbers (quoted) | Grade | Ref |
|---|---|---|---|---|
| Consistent list use, better diet, lower BMI | 1,372 shoppers in two low-income Pittsburgh neighbourhoods, cross-sectional, measured BMI | "consistently using a list was associated with lower body mass index … and higher dietary quality (based on the Healthy Eating Index-2005)" | C | [3] |
| Lists are part of the active ingredient in the RCT | see [7] | meal plans *and* grocery lists | B | [7] |
| Romanian consumers: stock-checking more common than lists | 369 Romanian consumers (2024 survey) | mean scores "checking food stocks (3.82)" and "creating a shopping list (3.32)" | C, **unverified** | [16] |
| Users of a pilot app found its shopping list helpful for keeping to meals | PROTEIN pilot, UK subgroup | "In the UK, where the shopping list feature was piloted, users found it to be helpful in meal adherence" | C | [17] |

### 1.4 Food waste, leftovers and batch cooking

| Finding | Design | Quote or number | Grade | Ref |
|---|---|---|---|---|
| Planning and shopping routines predict waste in Romania | 244 Romanian consumers, theory-of-planned-behaviour survey | Title: "the importance of planning and shopping routines"; skills and tools for food-related activities recommended (abstract not read directly) | C, **unverified detail** | [15] |
| Leftover management is a top lever | Systematic review, 42 studies | "Reducing food leftovers must be given top priority along with consumer meal planning and food preparation skills in household food waste reduction interventions" | C | [14] |
| Shorter-term, flexible planning recommended | Psychological model (expert synthesis), 2026 | "two important potential levers for change: promoting shorter term, flexible meal planning and changing the way we feel about food waste" | C | [13] |
| Structured and flexible planners waste the same | 1,066 US households, cluster analysis | "Structured Planners" and "Flexible Planners" were "statistically similar at approximately 4.6 and 4.4 times" of waste per week; casual shoppers 6.7 | C | [19] |
| Over-buying perishables drives waste | 806 families with children | "over-purchasing perishable items leading to waste"; fruit, vegetables, cereal products and dairy most wasted | C | [23] |
| Reusing leftovers is among the most effective household strategies | Systematic review (2018), quoted by a secondary source | "Reusing leftovers is considered one of the most effective strategies to combat food waste at the household level" | C, **unverified quote** | [U2] |

**Batch cooking and leftovers for diet and weight.** No study found tests batch cooking or planned leftovers on diet quality or weight. One small lab RCT is relevant to the worry that repeating a dish is bad: when the *same* meal was served daily for 5 days, women habituated faster and ate *less* energy than when it was served once a week (16 obese and 16 non-obese women) [24]. So eating the same dish twice in a few days is unlikely to cause over-eating. Variety across the week still matters for diet quality (food variety was one of the planning-linked outcomes in [1]). **B** for habituation (small lab RCT); **C** for its use in planning.

### 1.5 What people who plan, and users of planning tools, actually do

| Finding | Source | Quote or number | Grade | Ref |
|---|---|---|---|---|
| Horizon: mostly a few days | French planners (n = 23,283) | Duration: "A few days 79.05%", "One week 19.77%", "Two weeks or more 1.18%" (the question defined planning as "for the next few days", see caveat in Summary 4) | C | [1] |
| Frequency: several times a week or weekly | same | "Several times a week 46.39%", "Once a week 34.72%", "Not regularly 14.81%" | C | [1] |
| When non-planners decide | French non-planners | "During the day" 41.7%, "Just before meal" 30.5%, "The day before" 21.5% | C | [1] |
| Plans start from what is available | French planners | "Ingredients available during grocery shopping 56.32%", "Personal recipe repertoire 41.15%", "Internet, apps for meal planning 2.53%". Authors: "the ingredients available during grocery shopping are likely to influence meal planning while existing tools rather propose menus to plan grocery shopping" | C | [1] |
| Planning reduces the "what do I cook?" burden | same | Strongly agree or agree that thinking about what to cook is a constraint: 39% of non-planners vs 28% of planners | C | [1] |
| Many stop planning | same | 17.3% planned in the past but not anymore | C | [1] |
| Consumer surveys agree: few days, or same-day decisions | US and UK industry surveys | Most plan "for the coming days"; one survey reports 85% decide on the same day | C, **unverified** | [U4] |
| App users accept most suggested meals, among those still active | PROTEIN AI meal-plan app, 5 EU countries, 579 active users | "Meal confirmations occurred more often (78%) than rejections (22%)"; users with no confirmation or rating activity were removed first, and the 78% counts confirm/reject actions, not plans. Most useful features: "ease of tracking water consumption" and "new suggestions for healthy meals" (15% each), then calorie tracking and meal information (14% each). People with eating disorders were excluded from the pilots | C | [17] |
| Early adopters of a planning app already planned | Cooking-skills app, 461 low-income US parents | "Early adopters of the CM App may already be engaged in and/or are motivated to engage in the targeted health behaviours"; planning described as "intrinsic, based on habit, and influenced by family preference and food costs" | C | [25] |
| Users want simple, non-judging help and planning ahead | Vegetable app development, interviews n = 18 + 14 | "interests in accountability without judgment; their desire for simple and efficient dietary self-monitoring; and the importance of planning meals in advance" | C | [26] |

**What is missing.** No study found reports, for a real planning app, the share of planned meals that were actually cooked, how often plans were edited, or how plan completion decays over weeks. Nouri will have to measure this itself (section 4).

### 1.6 Rigid vs flexible

- **Traits.** Rigid control of eating went with higher BMI, more binge eating and more disinhibition; flexible control with lower BMI and "a higher probability of successful weight reduction during the 1-year weight reduction program" (n = 54,517 programme users; n = 1,838 population sample) [18]. Grade **C** for plans (these are eating styles, not plan formats).
- **Food waste.** Structured and flexible planners wasted about the same [19]; an expert model recommends shorter, flexible planning [13]. **C.**
- **Plans as "If X, then I will Y".** Implementation intentions helped people *add* healthy foods (Cohen's d = 0.51) more than *cut* unhealthy ones (d = 0.29), across 23 studies [2]. A meal plan is a set of "if it is Tuesday dinner, then I cook X" intentions. This supports plans framed as additions ("lentil soup on Tuesday") rather than bans. **B** (meta-analysis of mostly short experiments; some effects may be inflated, as the authors note).
- **Repetition is fine.** See [24] above.
- **Safety (0003).** Rigid, numbers-heavy meal plans are a known pattern in disordered eating. With the eating-disorder gate positive, plans must not show calorie targets, must not mark meals as "missed", and must not escalate. This follows 0003 and BEH (no guilt); it is a design rule, **C**.

---

## 2. Design rules for Nouri (with grades)

Grades refer to the evidence for the *rule*, not just the underlying finding.

| # | Rule | Grade | Basis |
|---|---|---|---|
| P1 | **Nouri generates the plan and the list; the user edits.** Do not ask users to build plans from an empty week. A concrete plan with a grocery list is the part that worked in trials. | B | [7], [8]; planning "perceived as complex and time consuming" [1] |
| P2 | **Week by default (Daniel), but "next 2–3 days concrete, rest a sketch".** Days 1–3 have chosen recipes; days 4–7 hold suggested slots that firm up as the user goes (or at a mid-week refresh). "3 days", "2 weeks" and custom ranges stay one tap away. | C | 79% of planners plan a few days [1]; shorter flexible planning reduces waste [13]; perishables are over-bought [23] |
| P3 | **Partial plans are first-class.** The user can plan only dinners, only weekdays, only lunches to take to work, or any set of slots. Unplanned slots are not "gaps". | C | Planners differ in what they plan (weekdays and weekend 68%, weekdays only 23%) [1]; benefit tracks home-cooked *main* meals [5] |
| P4 | **One-tap swap, skip, move, "ate out", "had leftovers".** No streaks on plan adherence, no red marks, no "you missed 3 meals". Changes silently update the list and the pantry. | C | Flexible > rigid control [18]; BEH no guilt, lapses are normal; 0012 |
| P5 | **Measure and encourage the habit of planning, not plan compliance.** The success signal is "planned something in most weeks" (forgiving, like the 5-of-7 ring in 0012), never "% of planned meals eaten". | C | Average planning frequency, not week-to-week variation, predicted weight loss [9]; maintainers plan on most days [10] |
| P6 | **Start the plan from what is at home and what is cheap this week.** Use-up-first: perishables already in the pantry are scheduled first, then items on sale (0006 prices). Show "uses the spinach you have" as a reason. | C | 56% plan from what is available [1]; over-buying perishables drives waste [23]; planning and shopping routines predict waste in Romania [15] |
| P7 | **Leftovers and "cook once, eat twice" are built in.** A recipe can fill two slots (dinner today, lunch tomorrow); a batch-cooked base (e.g. a pot of ciorbă or beans) can cover 2–3 slots within a safe fridge time (limit to be set from a food-safety source; see Unverified). The planner counts these slots in servings (0008 scaling). | C | Leftover management is a top waste lever [14]; repetition does not drive over-eating [24]; fewer cooking sessions answers the time barrier [22] |
| P8 | **Variety across the week, repetition within a few days is fine.** Avoid the same main dish on more than ~2 days running unless the user chose it; aim for variety of vegetables and protein sources over the plan. | C | Variety is a planning-linked outcome [1]; habituation [24] |
| P9 | **Aim for home-cooked main meals on most days, counting leftovers, but never demand 7/7.** Default suggestion: a home-cooked main meal on about 6 of 7 days, of which 2–3 are leftovers or batch-cooked portions (so only 3–4 cooking sessions), plus 1 free "eat out / easy" slot. *(Corrected in verification: was "about 5 days". In [5] the top group was ">5 per week"; 3–5 per week went with better diet but its link with overweight was not significant, OR 0.81, 99% CI 0.64–1.02. In [4] the top group was 6–7 dinners a week.)* | C | Benefits strongest at >5/week [5] and 6–7/week [4]; time barrier [22]; leftovers P7 |
| P10 | **Weekday plans are faster than weekend plans.** Weekday slots favour short cooking time and few ingredients; weekend slots can be more pleasure-oriented. | C | Constraints dominate on weekdays, pleasure at weekends [20] |
| P11 | **Plans are additions, phrased as "then I will".** "Tuesday: lentil soup", not "no takeaway this week". | C (underlying evidence B; regraded in verification because no study tested meal-plan wording) | Implementation intentions d = 0.51 for adding healthy foods [2]; BEH (03 [15], [16], [21]) |
| P12 | **The shopping list is always one step away and works on its own.** Some users will use only the list; that is a valid use. List shows only what is missing (0013 point 3) and is grouped by store aisle or store. | C | List use linked with better diet [3]; list was part of the active ingredient [7]; users found a list helpful [17] |
| P13 | **Design for stopping and restarting.** After a gap, offer "repeat a week you liked" or "3 easy dinners" rather than a full new week. No reproach. | C | 17% of the French sample had stopped planning [1]; BEH: design for coming back |
| P14 | **Cost is shown, but claims are modest.** Nouri may say a plan costs X lei (0006); it should not claim "planning saves you money" as fact. It can say cooking at home is usually cheaper than eating out. | C | Home cooking costs no more [6]; no direct evidence on planning and cost (gap) |
| P15 | **Eating-disorder protections (0003 part 4).** Whenever numbers are off (forced by a positive SCOFF, age under 18 or an eating-disorder history, or chosen in hide-numbers mode): no calorie or macro targets on the plan, plans described in words; in all modes: no "missed" states, no rigid portion prescriptions, swaps never questioned, and no plan below the 0003 calorie floors. | C | Rigid control and binge eating [18]; 0003, 0012 |
| P16 | **Do not over-claim causality in user-facing text.** "People who plan meals tend to eat more vegetables" is accurate; "planning will make you lose weight" is not. | — | [1] authors on reverse causality; [5] limitations |

---

## 3. Recommendations for 0013 (how the planner should behave)

0. **Who builds the plan (0005).** Slot filling, ranking, servings, scaling, list quantities, pantry deduction and plan cost are all done by the deterministic rule engine. The language model may only explain a plan or turn a user's wish ("something quicker on Thursday") into a request; anything it proposes is re-checked by the engine before it is shown or saved, and it never states a number the engine did not return.
1. **Generate, then edit (P1).** On first use, Nouri proposes a plan from: the person's rules (allergies, fasting days per 0002, conditions, budget), the pantry, this week's prices and the recipe set (0008). The user can accept it in one tap, swap any meal, or clear slots they do not want planned.
2. **Horizon model (P2, P3).** Store the plan as slots with a state: *chosen* (recipe fixed), *suggested* (a short list of 2–3 options, not shopped yet) and *open*. Default week: days 1–3 chosen, days 4–7 suggested. The shopping list includes only chosen slots plus long-life staples, so perishables are bought closer to use. Offer a mid-week refresh ("firm up the rest of the week?") at most once, timed to the user's usual shopping day; it counts within 0012's limit of at most one prompt a day.
3. **Pantry first (P6).** When filling a slot, rank recipes by: safety rules (hard filter: 0003 medicine–food rules, allergies, pregnancy food-safety rules, calorie floors, 0002 fasting days) → uses items at home that expire soon → fits time available on that day (P10) → cost → variety (P8) → liked before.
4. **Leftovers (P7).** Each recipe declares servings and how long it keeps; when a recipe yields more than one meal, the planner offers to place the extra portion in a later slot within that limit (for pregnancy, 0003 requires leftovers reheated until steaming; show that on the slot). "Had leftovers" is a one-tap log that also updates the pantry.
5. **Success signal (P5).** Show the user "weeks with a plan" in the forgiving style of 0012. Internally, measure: share of weeks with any plan, share of chosen slots that were cooked, edits per plan, list-only use. Never show the user a per-meal compliance rate.
6. **Restart (P13).** After 2+ weeks without a plan, the welcome-back (0012: days 3, 7, 14, 30) offers "repeat a week you liked" or "3 easy dinners", never a reminder of the broken plan. This is part of the same welcome-back message, not an extra one, and it obeys the win-back off switch.

---

## 4. Open questions to test in Nouri (self-experiments with consent, 0012)

- Default horizon: full week concrete vs "3 days concrete + sketch". Outcome: weeks with a plan after 8 weeks, share of chosen slots cooked, items wasted (self-reported "threw away").
- Do users who plan only dinners keep planning longer than those who plan everything?
- Does showing "uses what you have" as the reason for a suggestion raise acceptance?
- How many slots per week can be leftovers before users start rejecting plans?
- Mid-week refresh: helpful or burden?

*Corrected in verification:* 0012 allows micro-randomised variations of **timing and wording only**. The "uses what you have" wording and the timing of the mid-week refresh fit that. The default horizon, dinners-only planning and the share of leftover slots are **structural defaults**, not wording: they need Daniel's decision before they are randomised, or they can be offered as user choices and compared observationally. Never vary safety rules.

---

## 5. Unverified

- **[15] Stefan et al. 2013 (Romania, n = 244).** Only the title, the sample and a summary sentence were seen via search results (FAO AGRIS, WUR repository). The claim that "planning and shopping routines explain most of the variance" comes from a later paper citing it, not the original. *Verification:* DOI 10.1016/j.foodqual.2012.11.001, pp. 375–381 (from search results); the abstract, as shown in search summaries, says planning and shopping routines "are important predictors of food waste". The WUR full-text host could not be reached in this session.
- **[16] Stanciu et al. 2024 (Romania, n = 369).** Scores 3.82 (checking stocks) and 3.32 (shopping list) from a search summary; full text not read; scale not checked. *Verification: still unverified* (the journal host could not be reached). A PubMed-indexed Romanian survey, Danciu et al. 2024 (*Foods* 13(20):3313, PMID 39456375, https://doi.org/10.3390/foods13203313), names "established food routines" among the predictors of food-waste reduction (abstract read); it can replace [16] if [16] cannot be checked.
- **[U2] Schanes et al. 2018** quote on leftovers: from a secondary source (New Zealand Ministry for the Environment review); not checked against the original.
- **[U4] Industry surveys** (FMI 2019 via Statista; Acosta/Technomic 2018 "85% decide on the same day"; BBC Good Food UK "34% plan a few days in advance"): seen only as search summaries.
- **[13] Tapper et al. 2026** was read as abstract only; how the authors define "shorter term, flexible meal planning" was not checked.
- **[19] Foods 2025 cluster study** read as abstract only.
- **Safe fridge times for leftovers and batch-cooked dishes** (needed for P7): no source checked here. Must come from a food-safety authority (EFSA or ANSVSA) before P7 is built.
- **[7] Wing et al. 1996**: PubMed lists no DOI; numbers are from the abstract.
- **Foodsmart retrospective** (Hu et al. 2021, PMID 33478516, DOI 10.1186/s12937-021-00666-9): 22.4% of 1,740 users sustained weight loss over a median 25 months. Not used for any rule: retrospective, no comparison group, and (verified on the PubMed record) four of the five authors are affiliated with the company (Zipongo Inc., DBA Foodsmart).

---

## References

PubMed records were retrieved with the PubMed tool on 2026-12-16.

1. Ducrot P, et al. Meal planning is associated with food variety, diet quality and body weight status in a large sample of French adults. *Int J Behav Nutr Phys Act* 2017;14:12. PMID 28153017. https://doi.org/10.1186/s12966-017-0461-7 (full text read)
2. Adriaanse MA, Vinkers CDW, De Ridder DTD, Hox JJ, De Wit JBF. Do implementation intentions help to eat a healthy diet? A systematic review and meta-analysis. *Appetite* 2011;56(1):183-93. PMID 21056605. https://doi.org/10.1016/j.appet.2010.10.012
3. Dubowitz T, et al. Using a grocery list is associated with a healthier diet and lower BMI among very high-risk adults. *J Nutr Educ Behav* 2015;47(3):259-64. PMID 25959448. https://doi.org/10.1016/j.jneb.2015.01.005
4. Wolfson JA, et al. Is cooking at home associated with better diet quality or weight-loss intention? *Public Health Nutr* 2015;18(8):1397-406. PMID 25399031. https://doi.org/10.1017/S1368980014001943
5. Mills S, et al. Frequency of eating home cooked meals and potential benefits for diet and health: cross-sectional analysis of a population-based cohort study. *Int J Behav Nutr Phys Act* 2017;14:109. PMID 28818089. https://doi.org/10.1186/s12966-017-0567-y (full text read)
6. Tiwari A, Aggarwal A, Tang W, Drewnowski A. Cooking at home: a strategy to comply with U.S. dietary guidelines at no extra cost. *Am J Prev Med* 2017;52(5):616-24. PMID 28256283. https://doi.org/10.1016/j.amepre.2017.01.017
7. Wing RR, Jeffery RW, Burton LR, Thorson C, Nissinoff KS, Baxter JE. Food provision vs structured meal plans in the behavioral treatment of obesity. *Int J Obes Relat Metab Disord* 1996;20(1):56-62. PMID 8788323. (no DOI in PubMed)
8. Hansel B, et al. A fully automated web-based program improves lifestyle habits and HbA1c in patients with type 2 diabetes and abdominal obesity: randomized trial of patient e-coaching nutritional support (ANODE). *J Med Internet Res* 2017;19(11):e360. PMID 29117929. https://doi.org/10.2196/jmir.7947
9. Hayes JF, et al. Greater average meal planning frequency predicts greater weight loss outcomes in a worksite-based behavioral weight loss program. *Ann Behav Med* 2021;55(1):14-23. PMID 32301494. https://doi.org/10.1093/abm/kaaa021
10. Kruger J, Blanck HM, Gillespie C. Dietary and physical activity behaviors among adults successful at weight loss maintenance. *Int J Behav Nutr Phys Act* 2006;3:17. PMID 16854220. https://doi.org/10.1186/1479-5868-3-17
11. Horning ML, et al. Family characteristics associated with preparing and eating more family evening meals at home. *J Acad Nutr Diet* 2022;122(1):121-8. PMID 34399976. https://doi.org/10.1016/j.jand.2021.07.002
12. Hanson AJ, et al. Cooking and meal planning as predictors of fruit and vegetable intake and BMI in first-year college students. *Int J Environ Res Public Health* 2019;16(14):2462. PMID 31373293. https://doi.org/10.3390/ijerph16142462
13. Tapper K, Thompson B, Reynolds C, Morrison R, Leask E, Toma L. How to understand the psychological drivers of household food waste. *Appetite* 2026;216:108309. PMID 40953768. https://doi.org/10.1016/j.appet.2025.108309
14. Aloysius N, Ananda J, Mitsis A, Pearson D. Why people are bad at leftover food management? A systematic literature review and a framework to analyze household leftover food waste generation behavior. *Appetite* 2023;186:106577. PMID 37121486. https://doi.org/10.1016/j.appet.2023.106577
15. Stefan V, van Herpen E, Tudoran AA, Lähteenmäki L. Avoiding food waste by Romanian consumers: the importance of planning and shopping routines. *Food Qual Prefer* 2013;28(1):375-81. Not in PubMed. https://doi.org/10.1016/j.foodqual.2012.11.001 ; https://research.wur.nl/en/publications/avoiding-food-waste-by-romanian-consumers-the-importance-of-plann/ (**unverified detail**)
16. Stanciu et al. A study of Romanian consumers' food purchasing, consumption behavior and motivation to avoid and reduce food waste. *Scientific Papers Series Management, Economic Engineering in Agriculture and Rural Development* 2024;24(4). https://managementjournal.usamv.ro/pdf/vol.24_4/Art84.pdf (**unverified**)
17. Patra E, Kokkinopoulou A, et al. Personal goals, user engagement, and meal adherence within a personalised AI-based mobile application for nutrition and physical activity. *Life (Basel)* 2024;14(10):1238. PMID 39459538. https://doi.org/10.3390/life14101238 (full text read)
18. Westenhoefer J, et al. Validation of the flexible and rigid control dimensions of dietary restraint. *Int J Eat Disord* 1999;26(1):53-64. PMID 10349584. https://doi.org/10.1002/(sici)1098-108x(199907)26:1<53::aid-eat7>3.0.co;2-n
19. Yang X, et al. Household food waste patterns across groups: a clustering analysis based on Theory of Planned Behavior constructs and shopping characteristics. *Foods* 2025;14(22):3883. PMID 41300041. https://doi.org/10.3390/foods14223883
20. Ducrot P, Méjean C, Allès B, Fassier P, Hercberg S, Péneau S. Motives for dish choices during home meal preparation: results from a large sample of the NutriNet-Santé study. *Int J Behav Nutr Phys Act* 2015;12:120. PMID 26419533. https://doi.org/10.1186/s12966-015-0270-9
21. Konsor M, et al. Associations between weight loss attempts, food planning, and the home food environment. *J Nutr Educ Behav* 2021;53(1):36-42. PMID 33127283. https://doi.org/10.1016/j.jneb.2020.09.001
22. Kopetsky A, et al. Understanding mothers' perceptions of food skills: a qualitative study. *J Acad Nutr Diet* 2021;121(7):1339-49.e2. PMID 33589381. https://doi.org/10.1016/j.jand.2021.01.001
23. Tonini P, et al. Predicting food waste in households with children: socio-economic and food-related behavior factors. *Front Nutr* 2023. PMID 37876618. https://doi.org/10.3389/fnut.2023.1249310
24. Epstein LH, Carr KA, Cavanaugh MD, Paluch RA, Bouton ME. Long-term habituation to food in obese and nonobese women. *Am J Clin Nutr* 2011;94(2):371-6. PMID 21593492. https://doi.org/10.3945/ajcn.110.009035
25. Garvin TM, et al. Cooking Matters Mobile Application: a meal planning and preparation tool for low-income parents. *Public Health Nutr* 2019;22(12):2220-7. PMID 31084663. https://doi.org/10.1017/S1368980019001101
26. Mummah SA, et al. Iterative development of Vegethon: a theory-based mobile app intervention to increase vegetable consumption. *Int J Behav Nutr Phys Act* 2016;13:90. PMID 27501724. https://doi.org/10.1186/s12966-016-0400-z

Secondary and unverified sources:

- [U2] Schanes K, Dobernig K, Gözet B. Food waste matters: a systematic review of household food waste practices and their policy implications. *J Clean Prod* 2018;182:978-91. Quote via New Zealand Ministry for the Environment literature review: https://environment.govt.nz/assets/publications/Reducing-household-and-business-food-waste-literature-review.pdf
- [U4] Consumer surveys on planning horizon: https://www.statista.com/statistics/1112740/meal-planning-consumer-attitudes-united-states/ ; https://foodindustryexecutive.com/2018/08/most-people-dont-plan-ahead-for-dinner-new-survey-shows/ ; https://www.inpublishing.co.uk/articles/good-food-releases-survey-results-26705

First-author names marked "et al." without full author lists, and missing volume or page numbers, were not checked beyond the PubMed record.

---

## Verification (2026-12-16, adversarial second pass)

**Method.** I re-opened every PubMed-indexed source ([1]–[14], [17]–[26] and the Foodsmart paper) with the PubMed tool on 2026-12-16 and checked the PMID, DOI, title, journal, design, sample size and every quoted number against the abstract. I read the full texts of [1] (PMC5288891), [5] (PMC5561571) and [17] (PMC11508961) again. Non-PubMed sources were checked by web search only; `www.ebi.ac.uk`, `edepot.wur.nl` and `managementjournal.usamv.ro` could not be reached from this session. No personal data was sent anywhere.

**What holds (verified).**
- All 26 numbered citations exist, and the PMIDs and DOIs resolve to the papers named. The quoted numbers match the source: [1] ORs 1.13, 1.25, 0.92, 0.79, 0.81; horizon 79.05/19.77/1.18%; frequency 46.39/34.72/14.81%; sources 56.32/41.15/2.53%; 17.3% stopped and 25.3% never planned; weekdays-and-weekend 68.15%, weekdays only 22.83%; "thinking about what to cook is a constraint" 39% vs 28% (9.45 + 29.52 vs 4.33 + 23.62); vegetables 314.86 vs 307.68 g/day adjusted. [7]: −8.0 vs −12.0/−11.7/−11.4 kg and −3.3 vs −6.9/−7.5/−6.6 kg. [8]: DQI-I +4.55 vs −1.68. [4], [5], [6], [10], [11], [18]–[24]: numbers and quotes match the abstracts. The [5] quote "Infrequent home cooking, such as a weekly Sunday lunch, is unlikely to be of benefit to population health" is in the full text (Discussion). The [13] quote is the abstract's last sentence. The [14] quote is the abstract's last sentence. The [17] quotes ("78%", "In the UK, where the shopping list feature was piloted …") are in the full text.
- The central reading is right: the evidence is mostly cross-sectional, there are two relevant RCTs, and nothing tests horizon, rigid vs flexible plans or batch cooking. The caveat at the top is honest.

**Errors fixed in place.**
1. **Misquote, [1].** "fatigue and time pressure" → the source says "fatigue and time scarcity". Both "complex and time consuming" and this sentence are the authors citing earlier studies, not their data; now marked.
2. **[9] described wrongly.** Planning was measured at weeks 0, 10, 20, 30 and 40, not week to week. Now says so, and adds that within-person *exercise* planning predicted higher BMI.
3. **P9 contradicted its own basis.** The default "about 5 home-cooked days" sat in the 3–5/week group of [5], whose link with overweight was not significant (OR 0.81, 99% CI 0.64–1.02); the benefit was in the >5/week group, and in [4] the top group was 6–7 dinners. Changed to about 6 of 7 days, leftovers counting, so that cooking sessions stay at 3–4 (consistent with low burden).
4. **Horizon finding over-read.** [1] defined planning for participants as "for the next few days", which favours the "a few days" answer. Caveat added to Summary 4 and to table 1.5. The P2 rule still stands (supported also by [13] and [23]), grade C.
5. **"Likely pathway" overstated.** [1] adjusted all models for cooking frequency and still found the association, and only hypothesises that cooking mediates it. Reworded to "plausible pathway (hypothesised, not tested)".
6. **P11 graded B for a rule no study tested.** The meta-analysis [2] is about implementation intentions in general; using it for meal-plan wording is extrapolation. Regraded C (underlying evidence B), which follows the file's own rule that grades refer to the *rule*.
7. **[17] details.** Inactive users were defined as no confirmation *or rating* activity; 78% counts actions, not plans; water tracking tied with meal suggestions at 15%; people with eating disorders were excluded from the pilots (relevant to 0003: its adherence figure does not apply to that group).
8. **Missing bibliographic details** (volumes and pages for [3], [4], [9], [11], [15], [21], [22], [25]; DOI for [15]) added from PubMed records and search results.
9. **Foodsmart paper.** The authors' company links were "not checked"; the PubMed record shows four of five authors at Zipongo Inc. (Foodsmart). Updated.

**Fit with decisions (fixed in place).**
- **0003.** P15 only covered "gate positive"; 0003 forces numbers off also for under-18s and an eating-disorder history, and offers hide-numbers mode. P15 now covers all of these and the calorie floors. Recommendation 3 now names the 0003 hard filters (medicine–food rules, pregnancy food safety, calorie floors) and 0002 fasting days; recommendation 4 carries the pregnancy rule that leftovers are reheated until steaming. Food-safety fridge times for P7 remain open (already in Unverified).
- **0005.** The file did not say who builds the plan. Added recommendation 0: plan generation, servings, quantities, pantry deduction and cost are done by the deterministic engine; the model only explains or passes on requests, and its proposals are re-checked.
- **0012.** The mid-week refresh now counts within the one-prompt-a-day limit; the plan restart is part of the existing welcome-back ladder, not a second message, and obeys the win-back off switch. Section 4 wrongly called horizon and dinners-only tests "timing and wording"; 0012 allows micro-randomisation of timing and wording only, so those structural tests now need Daniel's decision or must be run as user choices.

**Still unverified.** [15] full text (abstract seen only in search summaries; DOI now known); [16] (journal host unreachable; a PubMed-indexed alternative, Danciu et al. 2024, PMID 39456375, is noted); [U2] and [U4] (secondary); [13] and [19] (abstracts only); safe fridge times (needed before P7 is built). A minor point not changed in the text: in [1] the odds ratios come from models in which *being a planner* is the outcome, so each OR is the odds of planning in the top vs bottom quartile, not the odds of a high score among planners. The authors' wording ("planners were more likely to have a higher score") is kept because it is a quote; it is an association either way and does not change any rule.

**Verdict: sound after fixes.** The citations are real and the numbers are accurate; the errors were one misquote, one misdescribed design, one rule whose default did not match its evidence, one over-graded rule, an over-read horizon finding, and gaps in how the rules fit 0003, 0005 and 0012. The design rules are honestly graded C where they are design choices, and none rests on an unverified source alone (P6 also cites [1] and [23]).

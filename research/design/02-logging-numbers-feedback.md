# 02. Logging, numbers and feedback: how to show food and progress

For Daniel, as input to decision 0011 (design). Written 2026-12-16.

**Scope.** How food is captured (photo, voice, text/chat, barcode, quick-add, recent and favourites), how accurate and how tiring each mode is; calorie and macro displays versus number-free displays and their eating-disorder risk (rings, red/green, "over budget"); front-of-pack and traffic-light colour evidence and whether it transfers to an app; how to show weight (7-day averages, trend lines, daily values); how to show habit progress (rings, calendars, streaks); notification design. Output: concrete design rules, each graded, **separately for numbers-on and numbers-off modes**.

**Already decided, so not re-argued here** (0002, 0003, 0005, 0012): numbers on/off chosen at onboarding and forced off for under-18s, a positive SCOFF or an eating-disorder history; 5-of-7 ring, not streaks; one-tap "Not today"; lapse screens without guilt; level-3 emergency is a hard-stop screen (112); at most 1 prompt a day by default; LLM for conversation, rule engine for every number; local-first.

**How this file was made.** PubMed (via the PubMed tool) and web search, 2026-12-16. Where an earlier Nouri file already holds a source and its fact-check, this file cites it as well ("09 [40]" = `research/areas/09-behaviour-safety-regulation.md` ref 40; "B02 [2]" = `research/behaviour/02-low-burden-capture.md` ref 2; "B01 [25]" = `research/behaviour/01-disengagement-attrition.md` ref 25). New sources are cited by author and year and listed as [1]–[37] below. Abstracts were read for every PubMed source; full texts were not opened unless stated. Quotes are from abstracts.

**Grades.** **A** = meta-analysis of RCTs or a guideline. **B** = RCTs, or consistent prospective studies. **C** = cross-sectional, qualitative, lab, single small studies, expert opinion, or a Nouri design choice. "**Indirect**" means the evidence comes from a different setting (shop shelves, restaurant menus, alcohol apps) and is transferred by inference.

**Currency.** Each finding gives the year of its newest source. The newest relevant items found are from 2026 (Raffoul 2026, Nadarajah 2026/27, Li 2026, López Torres 2026). Nothing in 2025–2026 overturned the older findings below.

---

## Summary (the 8 things that matter)

1. **No capture mode is accurate; the cheapest good-enough mode wins.** Apps under-count energy by about 200 kcal/day (meta-analysis, A) [Zhang 2021]. General AI photo estimates miss energy by about 36% and under-estimate big portions (C) [Fridolfsson 2025]. LLM text parsing is not reproducible enough (ICC 0.71) to trust a single number (C) [López Torres 2026]. Coverage probably matters more than precision (one pilot): a simple checklist was used on 97% of days versus 49% for full logging, with similar weight change (pilot, C) [B02 [2]]. So: default to "same as usual", recent/favourites, photo or voice, and show results as ranges or words.
2. **Calorie numbers help some people and harm others; who sees them must be gated, and that is already decided.** In adults with BMI ≥27 in a weight-loss programme (not ED-screened; about half reported binge episodes at baseline), calorie-app use and daily weighing did not raise eating-disorder symptoms over 12 months (RCT, B) [Jospe 2018]. In students, young adults, men from fitness communities and people with eating disorders, calorie-tracker use goes with more restraint, eating concern and disordered behaviours (all associational, mostly cross-sectional, C) [Simpson 2017; Hahn 2022; Linardon 2019; Levinson 2017]. With calorie labels on a menu, women with questionnaire-derived anorexia or bulimia chose fewer calories and women with binge-eating disorder chose more; when disordered eating was analysed as a continuous score there was no differential effect (p = .45) (randomised online experiment, hypothetical choices; C–B) [Haynos 2017].
3. **Even in numbers-on mode, numbers should be visible on request, not shouted.** People with eating disorders split: 55% expected calorie labels to worsen symptoms, others felt "informed and reassured" (survey, C) [Putra 2023]. Eating-disorder clinicians favour options that "promote individual autonomy about whether to view calorie information" (qualitative, C) [Nadarajah 2026]. Population-level, mandatory menu labels did not raise disordered eating in 16–30-year-olds (natural experiment, B) [Raffoul 2026], but people with existing eating disorders were not studied.
4. **Colour coding works on shop shelves, not proven inside a personal log.** Traffic-light labels raised the odds of choosing a healthier product (OR 1.5) and warning labels more (OR 3.61) (network meta-analysis of 156 studies, 95% lab-based; A for the lab effect, Indirect for an app) [Song 2021]. Nutri-Score's real-world effects look small (systematic review, B) [Muzzioli 2025]. Red works as an avoidance signal in lab eating studies (C) [Genschow 2012]. Inside a log of what the person *already ate*, red/green becomes a verdict on the person, which collides with the "no good/bad food" rule (09 R18). So: colour for *choices still to make* (a scanned product), never for *meals already eaten*.
5. **Weight is noisy; show the trend.** Weight rises at weekends and falls on weekdays (n = 80, 4,657 weigh-ins, C) [Orsama 2014]. Daily and weekly weighing showed no significant difference in weight loss (meta-analysis subgroup comparison, not an equivalence test; B for "no difference") [Madigan 2015]. Daily weighing with a graph helped overweight adults and caused no psychological harm (RCT, B) [Steinberg 2013, 2014], but in weight-concerned students frequent weighing predicted compensatory behaviours (OR 3.90) and more weight gain (prospective, B) [Rohde 2018]. So: a smoothed 7-day trend line as the main view, daily dots faint or hidden, weekly weighing by default.
6. **Feedback is the active ingredient; the format is not settled.** Feedback beats no feedback (physical activity d = 0.73, wide CI 0.09–1.37; meta-analysis, A for PA; no pooled estimate was possible for diet or weight, so C for diet); "mixed results regarding which form of feedback ... is superior" [Krukowski 2024]. So the design must give feedback on every log, but its format (ring, words, calendar) is a Nouri choice to test, grade C.
7. **Broken streaks hurt; repair helps; gamification is weak.** Intact versus broken streaks changed later engagement, more with self-blame, less when repair was possible (7 studies, consumer behaviour; B mechanism, Indirect) [Silverman & Barasch 2023; B01 [64]]. This supports the decided 5-of-7 ring and a calendar with no red marks.
8. **One notification lifts the next hour, not long-term retention.** A daily notification raised opening the app within an hour 3.5-fold but did not delay disengagement over 30 days (micro-randomised trial, n = 350, UK alcohol-reduction app; B, Indirect for nutrition) [Bell 2023]. Individualised reminders are among the few features linked to adherence (systematic review of 99 studies, C) [Jakob 2022]. Prompt burden is a common barrier in dietary JITAIs (systematic review, 20 studies, C) [Li 2026]. So the decided budget (≤1/day, timed to routine, tapering) is right; the rest is wording and privacy.

---

## Findings

### F1. Capture modes: accuracy and burden

| Mode | Accuracy (what is known) | Burden and use | Grade, newest source | Sources |
|---|---|---|---|---|
| **Any app food record** | All apps under-estimated energy: pooled −202 kcal/day (95% CI −319 to −85); only −57 kcal/day when app and reference used the same food table | — | A (2021; meta-analysis of 14 validation studies, not RCTs, which is the strongest design for an accuracy question) | [Zhang 2021], 09 [26] |
| **Database search (manual)** | A large crowd-sourced database agreed well with the Belgian Nubel food table for energy and macros (r = 0.90–0.96; agreement between databases, not with true intake; n = 50) but poorly for sodium (ρ = 0.53) and cholesterol (ρ = 0.51); 2.8% of entries had to be removed as implausible. Quote: "accurate and efficient for total energy intake, macronutrients, sugar, and fiber, but not for cholesterol and sodium" | Detailed tracking took 23.2 min/day in month 1 (B02, Harvey 2019) | C (2020) | [Evenepoel 2020]; B02 note on Harvey 2019 (09 [11]) |
| **Barcode** | Packaged foods estimate better than plated meals (packaged images had higher R² in an LLM study); label data are near-exact for the product but the portion is still guessed | Fast for packaged food; useless for home cooking (most Romanian meals) | C (2026) | 09 R13, 09 [33] |
| **Photo + general AI** | ChatGPT-4o and Claude 3.5: energy MAPE 35.8%; "systematic underestimation that increased with portion size"; "not yet suitable for precise dietary assessment in clinical or athletic populations". Customised pipelines with food names and weighed references do better (±10–20%). Diabetes preprint: carbohydrate within ±10 g in only 57% of meals | Lowest effort per meal. Photo with personal-time prompts: energy error −270 vs −895 kcal/day with standard prompts (small, confounded) | C (2025–26) | [Fridolfsson 2025]; 09 [31], [32], [36]; B02 [21] |
| **Free text / chat parsed by an LLM** | Passed internal-consistency checks but failed reproducibility: energy ICC 0.71 (text) and 0.53 (text with photos) for identical repeated meal descriptions. An industry study (all authors from the device maker) found an LLM's glycaemic-impact classification and component identification comparable to inter-expert agreement among dietitian/diabetes educators (988 meal images and 200 text descriptions) | Natural, low effort; good for messy meals ("pizza with friends") | C (2026) | B02 [54]; [Vaughan 2026] |
| **Voice** | No accuracy study found for nutrient values from voice | 1.7× more logging events than the comparison in an 18-person pilot | C (2023) | B02 [31] |
| **Quick-add, recent, favourites, "same as usual", checklist** | Accuracy depends on the saved item; the error is repeated, not random | Checklist of "watch foods" used on 97% of days vs 49% for full logging, similar 3-month weight change (n = 38 pilot). "≥2 eating occasions a day" is the best adherence marker found (n = 91) | C (2022) | B02 [2]; B01 [10] |
| **Next-morning recall** | Multi-pass recall reduces bias (USDA method); the 60–90-second version is not validated | One short session | B method, C short form (2008/2024) | B02 [10], [11] |

**What this means.** Every mode is an estimate. The biggest gains come from *more days captured*, not from more precise single meals (C). The LLM's numbers must never be shown directly; the rule engine computes nutrients from a food database after the user confirms the parsed items (0005). Because LLM parsing of the same text is not reproducible, Nouri should cache a confirmed parse and reuse it for the same phrase (B02 S5; C).

### F2. Calorie and macro displays, and eating-disorder harm

| Finding | Population and design | Grade, year | Source |
|---|---|---|---|
| Calorie-tracker users had "higher levels of eating concern and dietary restraint, controlling for BMI"; fitness tracking was "uniquely associated with ED symptomatology" | 493 college students, cross-sectional | C (2017) | [Simpson 2017], 09 [39] |
| About 75% of people diagnosed with an eating disorder used a calorie app; "73% of these users perceived the app as contributing to their eating disorder" | 105 people with diagnosed ED, survey | C (2017) | [Levinson 2017], 09 [40] |
| Men: app users had higher attitudinal and behavioural ED symptoms, large effect sizes; "Nearly 40% of users perceived MFP as a factor contributing to disorder eating symptoms to some extent" | 122 men recruited via fitness social media, cross-sectional | C (2019) | [Linardon 2019] |
| Motive matters: using a calorie app for weight/shape reasons went with reports that the app contributed to "food preoccupation, all-or-none thinking around food, food anxiety, purging" more than using it for health reasons | 1,357 adults, survey | C (2021) | [Messer 2021] |
| Diet and activity app use linked to fasting, purging and steroid use in emerging adults, not explained by adolescent behaviour | 1,446, EAT 2010–2018 cohort | C (cohort data, but app use and behaviours measured at the same wave; adjusted for adolescent behaviours) (2022) | [Hahn 2022], 09 [41] |
| Women with disordered eating choose general food-diary apps, not ED-specific ones | Qualitative | C (2018) | [Eikey 2018] |
| No rise in EDE-Q scores, binge eating, vomiting, laxatives or excessive exercise with a calorie app or daily weighing | 250 adults BMI ≥27 in a weight-loss programme, 12-month RCT (5 arms, about 50 per arm; not ED-screened; binge episodes in 53.6% at baseline) | B (2018) | [Jospe 2018], 09 [42] |
| Calorie labels: women with AN or BN ordered fewer calories, women with BED ordered more, versus no labels. But "when disordered eating was examined continuously, menu labeling did not differentially affect food selections" (p = .45); diagnoses were derived from the EDE-Q, not clinical | 716 women, randomised online menu | C–B (randomised, but hypothetical choices and subgroup analysis) (2017) | [Haynos 2017] |
| 55% of people with an ED said calorie labelling may worsen their symptoms; qualitative data showed both harm ("gateway to relapse") and benefit ("feeling informed and reassured") | 1,273 UK adults with mental-health conditions (583 ED), survey | C (2023) | [Putra 2023] |
| Mandatory menu calorie labels did not raise disordered eating, weight bias or poorer mental health; "the impact on people with pre-existing disordered eating and eating disorders is unknown" | 2,327 people aged 16–30, natural experiment, difference-in-differences | B (2026) | [Raffoul 2026] |
| ED clinicians "mainly identified negative impacts ... such as facilitating dietary restriction" and "supported implementation options which promote individual autonomy about whether to view calorie information" | 20 clinicians, qualitative | C (2026) | [Nadarajah 2026] |
| A review asked whether menu labels cause or worsen eating disorders and found the evidence limited | Narrative review | C (2024) | [Brealey 2024] (abstract not available; title and authors only) |
| Exercise-equivalent ("minutes of running to burn this") labels cut calories selected by about 65 kcal | 15 studies, meta-analysis | A for the effect on selection (2020) | [Daley 2020] |

**Interpretation.**
- The harm signal is consistent across samples but almost all cross-sectional; direction is unclear (vulnerable people may seek trackers) (09 Conflict 1). The reassuring RCT is in adults with BMI ≥27 in a structured weight-loss programme (not ED-screened), so it does not cover young adults, lean users or people with ED history. This supports the decided gate (screen, numbers opt-in, forced off for at-risk groups), grade B/C.
- Haynos 2017 is the most design-relevant: the **same number may push different disorders in opposite directions** (subgroup finding in hypothetical choices; the continuous analysis was null). Nouri cannot assume a calorie number nudges everyone towards "healthier".
- Daley 2020 shows exercise-equivalents *work* at reducing calories, but they frame food as something to be "burned off", the compensation logic Nouri bans (B behaviour README, avoid list). Nouri keeps them out of **both** modes. This is a value choice over an A-grade effect; recorded honestly as such.
- **No study tested a "calorie ring", "budget" or "over by X kcal" wording directly.** Rules on rings and "over budget" language below are inferences (C) from the harm literature, from the self-blame finding in streak research, and from consensus on weight-neutral language (09 R18, R19).

### F3. Front-of-pack and traffic-light colours

| Finding | Grade, year | Source |
|---|---|---|
| Traffic-light labels: OR 1.5 (1.2–1.87) for choosing more healthful products; nutrient warnings OR 3.61; Nutri-Score lowered choice of less healthful products (OR 0.66). Colour-coded labels better at nudging *towards* healthy choices; warnings better at discouraging unhealthy ones. "95% were laboratory studies", no long-term data | A for lab choice; Indirect for apps (2021) | [Song 2021] |
| Since 2017: FOP labels lowered sugar and sodium of purchases slightly (−0.40 g sugar/100 g; −24 mg sodium/100 g); "findings regarding consumption were limited and inconsistent" | A/B (2020) | [Croker 2020] |
| Nutri-Score: "no evidence of nutrition literacy impact and nonsignificant or little effect sizes on eating patterns and health status", "C, D, and E categories seem ineffective in changing consumers' purchases" | B (2025) | [Muzzioli 2025] |
| Orthorexia tendency did not predict response to Nutri-Score vs a nutrient-battery label (Italy, n = 436) | C (2025) | [Cela 2025] |
| Red plate / red cup reduced snack and drink intake versus blue or white: "red functions as a subtle stop signal" | C (small lab RCTs; not replicated in this search) (2012) | [Genschow 2012] |
| Traffic-light *diet* (foods sorted green/yellow/red) is a long-used paediatric obesity programme; a community adaptation **removed calorie counting** and still reduced BMI z by 0.31 at 6 months | C (single-arm, children 6–12) (2024) | [Bartee 2024] |
| EU: no harmonised mandatory FOP label has been proposed; Romania notified a draft decision for **voluntary** Nutri-Score (TRIS 2025/0283/RO) and the Commission issued a detailed opinion; final status unclear | Status (web, read via search snippets, 2025–26) | [EP Legislative Train]; [TRIS 2025/0283/RO]; [CMS Romania] |

**Interpretation.** Colour labels change choices *at the point of choice*. That is where they belong in Nouri: a barcode scan of a product the user is deciding about, a shopping list, a recipe pick. A log is different: it is a record of something done. Colouring a past meal red is feedback on the person, which the self-blame and shame findings (B behaviour README Problem 2; [Silverman & Barasch 2023]) say causes disengagement. Children's traffic-light programmes are run by clinicians with families; Nouri has 16–17-year-olds with numbers forced off and must not import "red foods" (C). Romania has no settled FOP scheme, so Nouri should not depend on one being on the pack.

### F4. Showing weight

| Finding | Grade, year | Source |
|---|---|---|
| Weekly rhythm: higher on Sunday/Monday, falling through the week. "Weight variations between weekends and weekdays should be considered as normal instead of signs of weight gain" | C (2014; retrospective, n = 80). Note: a co-author (Wansink) later had many papers retracted; this paper was not found retracted in this search, but treat as C | [Orsama 2014] |
| Self-weighing alone: no evidence it works (−0.5 kg, one trial). Added to a programme: −1.7 kg. **"No significant difference in the interventions with weekly or daily weighing"** (subgroup comparison, not an equivalence test). Accountability added benefit | A for self-weighing within programmes; B for "daily = weekly" (2015) | [Madigan 2015] |
| Regular self-weighing went with more weight loss and not with depression or anxiety in adults seeking weight loss | B (2015, 17 longitudinal studies) | [Zheng 2015]; [Shieh 2016] |
| Daily weighing with a smart scale, web **weight graph** and weekly tailored e-mails: −6.55% vs −0.35% at 6 months; no differences in depressive symptoms, anorectic cognitions or binge eating; lower body dissatisfaction **but greater dietary restraint** in the daily-weighing arm | B (2013–14, n = 91) | [Steinberg 2013]; [Steinberg 2014] |
| Daily weighers lost more than "most days" weighers (−6.1 kg); note this points the other way from the Madigan subgroup result, but is a non-randomised comparison within one arm | C (2015, secondary analysis, n = 47) | [Steinberg 2015] |
| Weight-concerned students: more frequent weighing predicted +0.8 BMI over 2 years and compensatory-behaviour onset OR 3.90 | B (2018, prospective, n = 762) | [Rohde 2018], 09 [45] |
| Adaptive energy estimates need daily weights for 28+ days to reach about ±300 kcal/day | B (single validation + simulation) | research/README §1 item 11 (03 R4) |

**Interpretation.** A raw daily number carries water and weekly-cycle noise of a size similar to a week's real change (C, mechanistic; Orsama shows the weekly cycle). A smoothed line answers the real question ("which way, how fast?"). Daily weighing is only needed for adaptive energy estimates and is risky in weight-concerned young adults, so it stays opt-in for adults with obesity in weight-loss mode (already in 09 R15–R17). Because daily vs weekly did not differ for weight loss [Madigan 2015], **weekly is the safe default** (B for "no significant loss of effect", C for the safety reasoning).

### F5. Showing habit progress (rings, calendars, streaks)

| Finding | Grade, year | Source |
|---|---|---|
| Feedback improved PA interventions (d = 0.73, 95% CI 0.09–1.37; wide); no meta-analysis possible for diet or weight; no consensus on best format | A for PA, C for diet (2024) | [Krukowski 2024] |
| Broken vs intact streaks: lower later engagement, amplified by self-blame, attenuated by repair | B mechanism, Indirect (2023) | [Silverman & Barasch 2023] |
| Gamification effects small and fade (about −0.7 kg, +489 steps/day) | A (2024) | B01 [52] |
| Personalisation, individualised push reminders, user-friendly and stable design, and personal support were the factors positively linked with adherence across health domains; "social and gamification features were also identified as drivers of app adherence across several health domains" (this sits in tension with the small, fading gamification effect above); mean adherence 56% of intended use | C (2022; 99 mostly pilot studies) | [Jakob 2022] |
| Days with ≥2 eating occasions logged was the best adherence marker for weight loss | C as a target (B01 [10]) | B01 [10] |

**Interpretation.** No study compares a ring, a calendar and a number head-to-head in a nutrition app. The decided **5-of-7 ring of counted days** is a good fit because (a) it measures behaviour, not intake; (b) it rolls, so one missed day cannot "break" it; (c) a missed day is not displayed as a failure. A calendar view is useful for patterns ("weekends are harder") if empty days are neutral, not marked.

### F6. Notifications

| Finding | Grade, year | Source |
|---|---|---|
| Daily 8 pm notification: 3.5-fold (2.91–4.25) chance of opening within an hour; effect did not fade over 30 days; **no difference in time to disengagement** across no-notification, fixed and varied arms | B (2023, n = 350 MRT + 219 parallel; alcohol app, Indirect for nutrition) | [Bell 2023], B01 [25] |
| Tailored, individualised reminders linked with adherence | C (2022) | [Jakob 2022] |
| Diet JITAIs: benefits mostly on proximal behaviours (including "responsiveness to prompts"); barriers include "burden from frequent prompts"; distal outcomes inconsistent | C (2026; 20 studies, narrative) | [Li 2026] |
| Decreasing or individualised schedules beat fixed ones (text-message meta-analysis moderator) | A as a moderator | B01 [30] |
| iPhone: web push works only for web apps **added to the Home Screen** (iOS/iPadOS 16.4+), and the permission request must follow a direct user tap | Platform fact (2023, Apple WebKit, via search snippets) | [WebKit 2023] |

**Interpretation.** Notifications are a reliable *in-the-moment* cue, not a retention engine. The design question is when, what words, and what the person can do from the notification itself without opening the app. Because the iPhone build is a web app for now, push requires (1) Home-Screen install, (2) a tap to grant permission, and (3) a push service (Apple/Google). The push payload passes through that service (the Web Push standard can encrypt payloads end to end, RFC 8291, from background knowledge, not re-opened), and in any case the text is shown on the lock screen, so **the payload must carry no personal or health data** (project rule; GDPR Art. 9; C as design).

---

## Recommendations: design rules

IDs are for 0011. "Both" = applies in both modes. Grade is for the rule as a whole; where the rule is mainly a Nouri choice, it is C even if parts rest on stronger evidence.

### Rules that apply in both modes

| ID | Rule | Grade | Basis |
|---|---|---|---|
| L1 | **Capture ladder, lightest first.** Each meal slot offers, in this order: "Same as usual" / recent / favourites → photo → voice → type or chat → barcode (shown when the item is packaged) → detailed (search and grams). No mode is required; any one counts. | C (B for coverage-over-detail) | F1; B02 [2]; B01 [10] |
| L2 | **"Here's what I understood" before saving** any photo, voice or text parse: editable food chips, portion in household words (plate, bowl, slice) with a slider, one clarifying question only for big plates, drinks and mixed dishes. | C | 09 R11, Rule 9; B02 S5 |
| L3 | **The LLM never shows a nutrient number.** Nutrients come from the rule engine and food database after confirmation; same phrase → reuse the confirmed parse (cache). | C (backed by reproducibility failure ICC 0.71) | 0005; B02 [54] |
| L4 | **Offer "Save as my usual …"** after a near-identical meal 3 times in 14 days; every 4th reuse ask "Still the same?" | C | B behaviour README Problem 3 |
| L5 | **Packaged food: barcode first, then label photo**, then search. Show the data source (Open Food Facts / CIQUAL / user) quietly under the item. | C | 09 R13; [Evenepoel 2020] for crowd-sourced data limits |
| L6 | **No exercise-equivalents anywhere** ("X minutes of running to burn this"). | C (value choice over an A-grade effect) | [Daley 2020]; behaviour README §4 item 8 |
| L7 | **Food is never coloured as good/bad after it has been eaten.** No red/amber/green on logged meals, days or totals. | C | F3 interpretation; 09 R18; [Silverman & Barasch 2023] |
| L8 | **Red is reserved for safety.** Red (and the alarm style) is used only for level-2/3 urgency (0003 part 2) and interaction warnings, so it keeps its meaning. Level 3 stays a full-screen hard stop with 112 and nothing else. | C | [Genschow 2012] (red = stop signal); 0003 |
| L9 | **Colour is never the only carrier of meaning**: every colour has a word or icon. (WCAG 2.x SC 1.4.1 "Use of Color", level A; text not re-opened, see Unverified.) | C (standard) | WCAG 1.4.1 |
| L10 | **Words: no "over", "budget", "exceeded", "cheat", "bad", "junk", "earn", "burn off", "compensate", "you forgot"**, in Romanian or English ("depășit", "buget", "trișat", "rău", "compensează", "ai uitat"). The rule engine keeps the banned-word list; every LLM reply is filtered. | C (consensus) | 09 R18, R19; behaviour README Problem 2 |
| L11 | **Feedback within about 2 seconds of every log**: one personal, factual observation from the rule engine (pattern, not verdict). | A that feedback works for PA, C for diet; C for timing | [Krukowski 2024]; B01 [49], [50] |
| L12 | **Home progress = 5-of-7 ring of counted days** (≥2 eating occasions, any mode, or a "Not today"). No calorie ring on Home in either mode. | B mechanism / C | 0012; [Silverman & Barasch 2023]; B01 [10] |
| L13 | **Calendar view: logged days filled, other days blank** (never red, never "missed"). "Not today" days show a neutral rest mark. Backfilling allowed. | C | [Silverman & Barasch 2023]; 0012 |
| L14 | **Weekly summary leads with behaviour** (counted days, one pattern, one next step); nutrients come after, in the mode's own format. | C | 09 R19; behaviour README §3 |
| L15 | **Notifications: ≤1/day default** (0012), at the user's chosen meal time, adaptive downwards; quiet hours 22:00–07:00; a slot ignored 5 times pauses 7 days. | B (near-term effect) / C (budget) | [Bell 2023]; B01 [30]; behaviour README §3 |
| L16 | **Notification text is generic and data-free on the lock screen**, e.g. "Nouri: a 10-second check-in?" Never food names, weight, calories, symptoms, medicines or mood in the payload; details appear only inside the app. | C (privacy design; required by the no-personal-data rule because web push passes through Apple/Google) | [WebKit 2023]; 0003 part 6 |
| L17 | **Notification actions do the job without opening the app**: "Same as usual", "Not today", "Later". | C | 0012 ("Not today" one tap) |
| L18 | **Never notify about weight or a missed log by name**; win-back messages follow the **3/7/14/30-day** ladder decided in 0012 (the behaviour README §5 table starts at day 2; the accepted decision wins), no guilt, no "we miss you". | C | 0012; behaviour README §5 |
| L19 | **iPhone web app: ask for notification permission only after the user taps a clear button**, after Home-Screen install, never on first open. On Android ask at the same moment (Android 13+ runtime permission; not re-checked, see Unverified). | Platform fact / C | [WebKit 2023] |
| L20 | **All numbers are estimates and say so**: "about", ranges, or a confidence badge (high ≥5 counted days, medium 3–4, low ≤2). | A that apps under-count / C for the badge | [Zhang 2021]; B02 S6 |

### Numbers-on mode (adults who chose numbers and screened negative)

| ID | Rule | Grade | Basis |
|---|---|---|---|
| N1 | **Numbers live one tap down, not on Home.** Home shows the 5-of-7 ring and food-quality words; a "Details" view shows energy and macros. Each user can hide calories while keeping macros, or hide everything, from any numbers screen (one tap, reversible). | C | [Nadarajah 2026] (autonomy about viewing); [Putra 2023] |
| N2 | **Show ranges and rounded values**: energy rounded to 50 kcal and shown as a range for photo/voice/text logs ("about 550–700 kcal"); exact values only for barcode or weighed items. Protein in g rounded to 5 g. | C (A for under-counting; C for photo error) | [Zhang 2021]; [Fridolfsson 2025] |
| N3 | **Daily energy is shown against a range, not a single target**, as a plain bar that fills; no "remaining", "left", "budget" or "over". Above the range: the bar simply extends, same colour, with the neutral word "above your usual range". | C | F2 interpretation; L10 |
| N4 | **The weekly average is the headline**, not the single day (most targets are judged on 7-day averages). The day view says "one day is just one day; the week is what counts". | C (from research/README §4.1) | research/README §4.1 |
| N5 | **Macro display: protein, fibre, salt, free sugars first** (the levers that matter for longevity and the base layer), carbohydrate and fat after; sport modules add carbohydrate g/kg. | C (A for the underlying levers) | research/README §1 items 2, 3, 6, 9 |
| N6 | **Below-floor intake is never shown as success.** If the 7-day average falls below the calorie floor (0003 part 4), the screen shows no praise, no "under target" tick, and the engine's rapid-loss/low-intake check-in runs. | C (A/B safety basis) | 0003 part 4; 09 R16 |
| N7 | **Over-precision watch**: re-editing a meal ≥3 times, or grams on ≥90% of items for 14 days → soft check-in and SCOFF re-screen. | C | behaviour README §4 item 5 |
| N8 | **SCOFF re-screen every 3 months while numbers are on** (decided); a positive result switches the user to numbers-off with a kind explanation. | C (A for SCOFF accuracy) | 0003 part 4 |
| N9 | **Product scan (point of choice): the product's own FOP information may be shown factually** (e.g. Nutri-Score letter if on the pack or in Open Food Facts, plus "high in salt" style descriptors), with a one-line neutral explanation and a "compare with a similar product" option. Never repeated on the meal log. | A for lab choice effect / Indirect | [Song 2021]; [Croker 2020]; [Muzzioli 2025] for small real-world effect |
| N10 | **Weight (opt-in only): 7-day smoothed trend line is the main view; daily dots light grey and can be hidden.** The rate is shown as "about −0.4 kg/week" from the trend, not day-to-day changes. No "today vs yesterday". | B (weighing works with a graph) / C (smoothing) | [Steinberg 2013]; [Orsama 2014] |
| N11 | **Weekly weighing by default**; daily only for adults with obesity in weight-loss mode who choose it, and never for 18–25 with weight/shape concern. | B (no significant difference daily vs weekly) / B (harm signal) | [Madigan 2015]; [Rohde 2018]; 09 R15–R17 |
| N12 | **Weekend-cycle note** on the weight screen: "Weight is often higher after weekends and settles midweek; the line smooths this out." | C | [Orsama 2014] |
| N13 | **No weight goal date, no countdown, no "x kg to go" on Home.** Goal progress appears only inside the weight view, as the trend against a band. | C | 0012 (maintenance band); 09 R19 |
| N14 | **Rate cap shown in words, not alarm colours**: loss faster than about 1%/week over a sustained period (0003 part 4; "2+ weeks" is this file's proposed operationalisation, C) → the engine pauses deficit advice, **hides numbers** and opens the kind check-in with support resources and a GP suggestion (all four required by 0003 part 4 item 4), shown in the normal style, not red. | C (B for rate) | 0003 part 4 |

### Numbers-off mode (forced for under-18s, positive SCOFF, ED history; or chosen)

| ID | Rule | Grade | Basis |
|---|---|---|---|
| Z1 | **No calories, kilojoules, grams of macros, percentages, points or scores anywhere**, including charts, recipes, barcode pages, notifications, exports shown in-app, and LLM chat (the engine filter strips numbers about intake). Portions in household words only. | C (B/C harm basis) | F2; 0003 part 4 |
| Z2 | **Food described by what it brings, not what it costs**: "plenty of vegetables", "a good protein source", "salty one", "a sweet treat". Treats are named neutrally and never flagged. | C | 09 R18, R19 |
| Z3 | **Meal feedback = food groups present**, shown as simple icons that appear (vegetables, fruit, whole grains, protein, dairy or alternative, legumes) with no "missing" marks; one gentle word line, e.g. "Balanced" / "Light on protein today". | C | 0003 part 4 item 3 |
| Z4 | **No red/green, no letter grades, no Nutri-Score** on products or meals. Barcode pages show ingredients, allergens and interaction warnings only. | C | F3; [Haynos 2017] (numbers/labels push ED subtypes both ways) |
| Z5 | **Weekly summary = patterns in words** ("More home-cooked dinners this week", "Breakfast on 5 days"), never totals. No "coverage %" card (gaps S3). | C | behaviour README Problem 5 "Avoid" |
| Z6 | **No weight screen by default.** Under-18s and ED-history users: no weight entry prompts, no graph, no weigh-in reminders. Others in numbers-off who still want weight: entries stored, shown only as a trend line **without an axis value**, opt-in, and the engine still runs rapid-loss checks. | C | 0003 parts 4–5; 09 R16 |
| Z7 | **Streaks forced off when the eating-disorder gate is positive** (positive SCOFF or ED history; 0012). For under-18s, Nouri *proposes* streaks off too (new proposal for Daniel, not in 0012). Adults who simply *chose* numbers-off keep the 0012 default: streaks opt-in, with grace days and backfilling. The 5-of-7 ring stays for everyone, counting any logging mode or "Not today". | C | 0012 |
| Z8 | **Lapse flows only when the user starts them** (no energy-based "slip" detection). | C | behaviour README §4 item 3, Problem 2 "Avoid" |
| Z9 | **Notifications never mention food amounts, skipped meals or weight**; capture prompts can be turned off entirely, leaving only user-scheduled reminders and safety. | C | L16; 0012 |
| Z10 | **Regular-eating support instead of restriction feedback** for ED-history and BED-pathway users: the meal-slot cards show "Breakfast / Lunch / Dinner / Snack" with a soft tick when any food is logged, no judgement of content. | B for regular eating in BED CBT self-help (gaps [G3]) / C as an app feature | behaviour README §4 item 1 |
| Z11 | **Switching to numbers-on from settings requires a fresh SCOFF** and is blocked for under-18s, ED history and a positive result; the screen explains why, kindly. (0002 Q3 says numbers can be changed in settings at any time; the fresh-SCOFF step is this file's proposal, consistent with 0003 part 4's "screening before any calorie feature".) | C | 0002 Q3; 0003 part 4 |

---

## What Nouri should test on itself (all opt-in, gates on in every arm)

1. **Numbers one tap down vs on Home** (numbers-on users): counted days, guilt item, SCOFF changes at 3 months.
2. **Trend-only vs trend + daily dots** for opted-in weighers: weighing adherence, "felt anxious after weighing" item.
3. **Ring vs calendar as Home progress**: counted days at weeks 4 and 10.
4. **Notification wording MRT**: generic "10-second check-in" vs "same as usual?" action-first prompt; outcome: meal logged within 2 h (extends behaviour README experiment 2).
5. **Photo-first vs "same as usual"-first default** in the capture ladder: counted days and parse corrections.

---

## Unverified (not opened, or only partly)

- **WCAG 1.4.1 wording** ("Color is not used as the only visual means of conveying information, indicating an action, prompting a response, or distinguishing a visual element", level A) is quoted from memory; w3.org was not reachable from this session (network allowlist). Re-check before citing in 0011.
- **Silverman & Barasch 2023** (J Consum Res, DOI 10.1093/jcr/ucac029): abstract text confirmed by the verifier via the University of Delaware repository record (search result, 2026-12-16); full text not opened.
- **Romania's Nutri-Score status** (TRIS 2025/0283/RO, Commission detailed opinion, possible withdrawal): read via search snippets and trade press; final status unknown at 2026-12-16.
- **EU harmonised FOP proposal**: European Parliament Legislative Train page seen in search results only; no proposal confirmed.
- **iOS web push requirements**: from WebKit blog and forum snippets (2023); current iOS behaviour in December 2026 not re-checked. **Android 13+ notification runtime permission** (POST_NOTIFICATIONS) is from background knowledge, not re-opened.
- **Brealey 2024** (Int J Obes, menu labelling and EDs): abstract not available in PubMed; conclusions not read.
- **Genschow 2012** red-colour effect: no replication searched; small lab samples.
- **Orsama 2014**: co-author later subject to many retractions; this paper's status was not specifically verified beyond PubMed showing no retraction notice.
- **Vaughan 2026** (LLM glycaemic impact): industry-authored, published 2026-12-06; not independently replicated.
- **Accuracy of voice logging** for nutrient values: no study found.
- **Romanian dishes** in any photo or text pipeline: no study found (also in 09 Unverified).
- **Open Food Facts data quality for Romanian products**: not measured anywhere found.
- **No study** directly tests calorie rings, "over budget" wording, red/green meal colouring in apps, or smoothed-vs-raw weight displays; the related rules are grade C inferences.

---

## References

New sources (PubMed metadata and abstracts retrieved 2026-12-16 unless marked web):

1. [Zhang 2021] Zhang L, Misir A, Boshuizen H, Ocké M. A systematic review and meta-analysis of validation studies performed on dietary record apps. Adv Nutr. 2021;12(6):2321-2332. PMID 34019624. DOI 10.1093/advances/nmab058
2. [Evenepoel 2020] Evenepoel C, et al. Accuracy of nutrient calculations using the consumer-focused online app MyFitnessPal: validation study. J Med Internet Res. 2020;22(10):e18237. PMID 33084583. DOI 10.2196/18237
3. [Fridolfsson 2025] Fridolfsson J, et al. Performance evaluation of 3 large language models for nutritional content estimation from food images. Curr Dev Nutr. 2025;9(10):107556. PMID 41081011. DOI 10.1016/j.cdnut.2025.107556
4. [Vaughan 2026] Vaughan S, et al. Development and evaluation of a generative AI glycemic impact prediction system relative to expert dietitians. J Diabetes Sci Technol. 2026 (online 6 Dec). PMID 43145624. DOI 10.1177/19322968261501981
5. [Simpson 2017] Simpson CC, Mazzeo SE. Calorie counting and fitness tracking technology: associations with eating disorder symptomatology. Eat Behav. 2017;26:89-92. PMID 28214452. DOI 10.1016/j.eatbeh.2017.02.002
6. [Levinson 2017] Levinson CA, Fewell L, Brosof LC. My Fitness Pal calorie tracker usage in the eating disorders. Eat Behav. 2017;27:14-16. PMID 28843591. DOI 10.1016/j.eatbeh.2017.08.003 (abstract re-read in verification)
7. [Linardon 2019] Linardon J, Messer M. My fitness pal usage in men: associations with eating disorder symptoms and psychosocial impairment. Eat Behav. 2019;33:13-17. PMID 30772765. DOI 10.1016/j.eatbeh.2019.02.003
8. [Messer 2021] Messer M, et al. Using an app to count calories: motives, perceptions, and connections to thinness- and muscularity-oriented disordered eating. Eat Behav. 2021;43:101568. PMID 34543856. DOI 10.1016/j.eatbeh.2021.101568
9. [Hahn 2022] Hahn SL, et al. Using apps to self-monitor diet and physical activity is linked to greater use of disordered eating behaviors among emerging adults. Prev Med. 2022;155:106967. PMID 35065981. DOI 10.1016/j.ypmed.2022.106967
10. [Eikey 2018] Eikey EV, et al. The use of general health apps among users with specific conditions: why college women with disordered eating adopt food diary apps. AMIA Annu Symp Proc. 2018;2018:1243-1252. PMID 30815166 (no DOI listed)
11. [Jospe 2018] Jospe MR, et al. Self-monitoring has no adverse effect on disordered eating in adults seeking treatment for obesity. Obes Sci Pract. 2018;4(3):283-288. PMID 29951219. DOI 10.1002/osp4.168
12. [Haynos 2017] Haynos AF, Roberto CA. The effects of restaurant menu calorie labeling on hypothetical meal choices of females with disordered eating. Int J Eat Disord. 2017;50(3):275-283. PMID 28130796. DOI 10.1002/eat.22675
13. [Putra 2023] Putra IGNE, et al. Acceptability and perceived harm of calorie labeling and other obesity policies: a cross-sectional survey study of UK adults with eating disorders and other mental health conditions. Int J Eat Disord. 2023;56(11):2049-2061. PMID 37507841. DOI 10.1002/eat.24031
14. [Raffoul 2026] Raffoul A, et al. The impact of calorie menu labeling on disordered eating and related psychosocial outcomes: a longitudinal study among young adults in Canada. Am J Prev Med. 2026;70(6):108296. PMID 41654276. DOI 10.1016/j.amepre.2026.108296
15. [Nadarajah 2026] Nadarajah A, et al. Eating disorder clinician views about the impact of out-of-home calorie labelling on their patients: a qualitative interview study. Eur Eat Disord Rev. 2027;35(1):16-25 (online 18 Jul 2026). PMID 42470693. DOI 10.1002/erv.70153
16. [Brealey 2024] Brealey J, et al. Does menu calorie labelling cause or exacerbate eating disorders? Int J Obes. 2024;48(12):1679-1683. PMID 39198583. DOI 10.1038/s41366-024-01622-3 (abstract not available)
17. [Daley 2020] Daley AJ, et al. Effects of physical activity calorie equivalent food labelling to reduce food selection and consumption: systematic review and meta-analysis of randomised controlled studies. J Epidemiol Community Health. 2020;74(3):269-275. PMID 31822568. DOI 10.1136/jech-2019-213216
18. [Song 2021] Song J, et al. Impact of color-coded and warning nutrition labelling schemes: a systematic review and network meta-analysis. PLoS Med. 2021;18(10):e1003765. PMID 34610024. DOI 10.1371/journal.pmed.1003765
19. [Croker 2020] Croker H, et al. Front of pack nutritional labelling schemes: a systematic review and meta-analysis of recent evidence relating to objectively measured consumption and purchasing. J Hum Nutr Diet. 2020;33(4):518-537. PMID 32364292. DOI 10.1111/jhn.12758
20. [Muzzioli 2025] Muzzioli L, et al. Nutri-Score effectiveness in improving consumers' nutrition literacy, food choices, health, and healthy eating pattern adherence: a systematic review. Nutrition. 2025;140:112880. PMID 40712552. DOI 10.1016/j.nut.2025.112880
21. [Cela 2025] Cela N, et al. Directive vs. reductive front-of-pack labels: differences in Italian consumers' responses to the Nutri-Score and the NutrInform Battery. Foods. 2025;14(23):4033. PMID 41375971. DOI 10.3390/foods14234033
22. [Genschow 2012] Genschow O, Reutner L, Wänke M. The color red reduces snack food and soft drink intake. Appetite. 2012;58(2):699-702. PMID 22245725. DOI 10.1016/j.appet.2011.12.023
23. [Bartee 2024] Bartee RT, et al. Adaptations of an effective evidence-based pediatric weight management intervention. Prev Sci. 2024;25(Suppl 1):72-84. PMID 37477808. DOI 10.1007/s11121-023-01557-7
24. [Orsama 2014] Orsama AL, et al. Weight rhythms: weight increases during weekends and decreases during weekdays. Obes Facts. 2014;7(1):36-47. PMID 24504358. DOI 10.1159/000356147
25. [Madigan 2015] Madigan CD, et al. Is self-weighing an effective tool for weight loss: a systematic literature review and meta-analysis. Int J Behav Nutr Phys Act. 2015;12:104. PMID 26293454. DOI 10.1186/s12966-015-0267-4 (correction PMID 27029188)
26. [Zheng 2015] Zheng Y, et al. Self-weighing in weight management: a systematic literature review. Obesity. 2015;23(2):256-265. PMID 25521523. DOI 10.1002/oby.20946. Also [Shieh 2016] Shieh C, et al. Self-weighing in weight management interventions: a systematic review of literature. Obes Res Clin Pract. 2016;10(5):493-519. PMID 26896865. DOI 10.1016/j.orcp.2016.01.004
27. [Steinberg 2013] Steinberg DM, et al. The efficacy of a daily self-weighing weight loss intervention using smart scales and e-mail. Obesity. 2013;21(9):1789-1797. PMID 23512320. DOI 10.1002/oby.20396. [Steinberg 2014] Daily self-weighing and adverse psychological outcomes: a randomized controlled trial. Am J Prev Med. 2014;46(1):24-29. PMID 24355668. DOI 10.1016/j.amepre.2013.08.006. [Steinberg 2015] Weighing every day matters. J Acad Nutr Diet. 2015;115(4):511-518. PMID 25683820. DOI 10.1016/j.jand.2014.12.011
28. [Rohde 2018] Rohde P, Arigo D, Shaw H, Stice E. Relation of self-weighing to future weight gain and onset of disordered eating symptoms. J Consult Clin Psychol. 2018;86(8):677-687. PMID 30035584. DOI 10.1037/ccp0000325
29. [Krukowski 2024] Krukowski RA, Denton AH, König LM. Impact of feedback generation and presentation on self-monitoring behaviors, dietary intake, physical activity, and weight: a systematic review and meta-analysis. Int J Behav Nutr Phys Act. 2024;21(1):3. PMID 38178230. DOI 10.1186/s12966-023-01555-6 (correction PMID 38395892)
30. [Bell 2023] Bell L, et al. How notifications affect engagement with a behavior change app: results from a micro-randomized trial. JMIR Mhealth Uhealth. 2023;11:e38342. PMID 37294612. DOI 10.2196/38342
31. [Jakob 2022] Jakob R, et al. Factors influencing adherence to mHealth apps for prevention or management of noncommunicable diseases: systematic review. J Med Internet Res. 2022;24(5):e35371. PMID 35612886. DOI 10.2196/35371
32. [Li 2026] Li CY, et al. Application of just-in-time adaptive interventions in dietary health management: systematic review. J Med Internet Res. 2026;28:e92139. PMID 42462070. DOI 10.2196/92139
33. [Silverman & Barasch 2023] (web) Silverman J, Barasch A. On or off track: how (broken) streaks affect consumer decisions. J Consum Res. 2023;49(6):1095-1117. DOI 10.1093/jcr/ucac029. Summary read: https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions (also B01 [64])
34. [WebKit 2023] (web) WebKit blog, "Web Push for Web Apps on iOS and iPadOS", https://webkit.org/blog/13878/ (read via search snippets)
35. [EP Legislative Train] (web) "Proposal for a harmonised mandatory front-of-pack nutrition labelling", https://www.europarl.europa.eu/legislative-train/theme-a-european-green-deal/file-mandatory-front-of-pack-nutrition-labelling (search snippet only)
36. [TRIS 2025/0283/RO] (web) EU TRIS notification, Romanian draft decision on voluntary Nutri-Score, https://technical-regulation-information-system.ec.europa.eu/en/notification/26971 ; [CMS Romania] https://cms.law/en/rou/legal-updates/romania-publishes-draft-decision-regulating-the-nutri-score-label-to-market-foods (search snippets only)
37. WCAG 2.x Success Criterion 1.4.1 Use of Color, https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html (not reachable; unverified)

Sources reused from earlier Nouri files (their fact-checks apply): 09 [11], [26], [31], [32], [33], [36], [39]–[45]; B02 [2], [10], [11], [21], [31], [54]; B01 [10], [25], [30], [49], [50], [52], [64]; gaps [G3].

---

## Verification (adversarial check, 2026-12-16)

**Method.** All 31 PubMed-indexed new sources had their metadata and abstracts re-fetched via the PubMed tool (PMIDs 34019624, 33084583, 41081011, 43145624, 28214452, 28843591, 30772765, 34543856, 35065981, 30815166, 29951219, 28130796, 37507841, 41654276, 42470693, 39198583, 31822568, 34610024, 32364292, 40712552, 41375971, 22245725, 37477808, 24504358, 26293454, 25521523, 26896865, 23512320, 24355668, 25683820, 30035584, 38178230, 37294612, 35612886, 42462070). Every PMID resolves to the stated title, authors, journal and DOI. Rules were checked line by line against accepted decisions 0002, 0003 and 0012 and against research/behaviour/README.md. Web: w3.org and webkit.org could not be reached from this session (network allowlist); WebKit and Silverman & Barasch checked via search-result text only.

**Checked and correct (numbers match the abstracts).** Zhang 2021 (−202 kcal/d, CI −319 to −85; −57 with the same food table); Fridolfsson 2025 (energy MAPE 35.8%, underestimation rising with portion size, quoted conclusion verbatim); Evenepoel 2020 (r 0.90–0.96, ρ 0.51/0.53, 2.8% removed, quote verbatim); Simpson 2017 (n = 493, quotes verbatim); Linardon 2019 (n = 122, "Nearly 40%" verbatim); Messer 2021 (n = 1,357, symptom list verbatim); Putra 2023 (1,273 / 583 ED, 55%, quotes verbatim); Raffoul 2026 (n = 2,327, ages 16–30, null result, "unknown" quote verbatim); Nadarajah 2026/27 (20 clinicians, both quotes verbatim; online 18 Jul 2026); Daley 2020 (15 studies, −64.9 kcal selected); Song 2021 (TLS OR 1.5 [1.2–1.87], NW 3.61, NS 0.66, 156 studies, "95% were laboratory studies"); Croker 2020 (−0.40 g sugar, −24 mg sodium per 100 g; consumption "limited and inconsistent"); Muzzioli 2025 (quotes verbatim); Cela 2025 (n = 436, orthorexia not predictive); Genschow 2012 (two studies, "subtle stop signal" verbatim); Bartee 2024 (BMI z −0.31; calorie counting removed; note only 45 of 84 families at 6-month follow-up); Orsama 2014 (n = 80, 4,657 measurements, quote verbatim; Wansink co-author, no retraction notice on PubMed record); Zheng 2015 (17 studies); Shieh 2016 (22 articles, no negative psychological effects); Steinberg 2013 (−6.55% vs −0.35%); Steinberg 2015 (−6.1 kg); Rohde 2018 (n = 762, +0.8 BMI, OR 3.90 [1.76–8.75]); Bell 2023 (3.5-fold [2.91–4.25]; n = 350 + 98 + 121; no difference in disengagement); Jakob 2022 (99 studies, 56%); Li 2026 (20 studies, 2,948 participants, "burden from frequent prompts"); Vaughan 2026 (online 6 Dec 2026, industry-authored); Brealey 2024 (PubMed shows no abstract, only a contributions note: correctly flagged).

**Fixed in this file.**
1. **Jospe 2018** was described as "screened adults"; the abstract describes adults with BMI ≥27 in a weight-loss programme, with no ED screening and binge episodes in 53.6% at baseline. Corrected in Summary 2, F2 table and F2 interpretation.
2. **Haynos 2017**: the file omitted that the continuous disordered-eating analysis was null (p = .45) and that diagnoses were questionnaire-derived; grade lowered from B to C–B and "pushes" softened to "may push".
3. **Hahn 2022**: graded B− as "prospective"; app use and behaviours were measured at the same wave, so the association is cross-sectional within a cohort. Lowered to C (also in Summary 2).
4. **Madigan 2015**: "A for no difference" over-graded a non-significant subgroup comparison (not an equivalence test). Changed to B in Summary 5, F4, F4 interpretation and N11; the conflicting Steinberg 2015 result (daily > most days) is now noted.
5. **Steinberg 2014**: added the omitted finding that daily weighing increased dietary restraint (relevant to ED safety).
6. **Krukowski 2024**: "B for diet" not supported (no diet meta-analysis possible; mixed results). Changed to C for diet in Summary 6, F5 and L11; added the wide CI.
7. **Bell 2023**: marked Indirect (UK alcohol app), Summary 8 and F6.
8. **Jakob 2022**: added the omitted finding that social and gamification features were also linked with adherence, which sits in tension with the "gamification is weak" line.
9. **Levinson 2017**: abstract re-read; vague "a large share" replaced with the numbers (n = 105; 73% of users); citation completed.
10. **Evenepoel 2020**: clarified that agreement is database-vs-database (Belgian Nubel), not vs true intake. **Zhang 2021**: noted A is for a meta-analysis of validation studies, not RCTs. **Vaughan 2026**: added 988 images and all-industry authorship.
11. **L18 contradicted 0012**: win-back ladder was 2/7/14/30 (from behaviour README §5); 0012 (accepted) says days 3, 7, 14, 30. Changed to 3/7/14/30.
12. **Z7 went beyond 0012**: "no streaks at all" in numbers-off mode would remove opt-in streaks from adults who merely chose numbers-off. 0012 forces streaks off only when the ED gate is positive. Rewritten; streaks-off for under-18s is flagged as a new proposal for Daniel.
13. **N14 was incomplete against 0003 part 4 item 4**: added "hides numbers" and support resources/GP suggestion; "2+ weeks" flagged as this file's operationalisation of "sustained".
14. **Z11**: made explicit that the fresh-SCOFF step is a proposal layered on 0002 Q3, and that a positive result also blocks.
15. **F6/L16**: added that Web Push payloads can be encrypted (RFC 8291, background knowledge, unverified); the lock-screen argument stands on its own.
16. Summary 1: "Coverage matters more than precision" softened to "probably", since it rests on one n = 38 pilot.

**No contradiction found** with 0003 part 2 (L8 keeps level 3 as a 112 hard stop), 0003 part 4 items 1–3 (N6, N8, Z1), 0003 part 6 (L16), 0005 (L3: the LLM never shows a number) or 0012 (≤1 prompt/day, 5-of-7 ring, "Not today" counts, no leaderboards). The rule set is internally consistent between modes.

**Still unverified.** WCAG 1.4.1 wording (w3.org unreachable; quoted from memory); WebKit 2023 iOS web-push rules (confirmed only by search-result text that permission must follow "direct user interaction" on a Home-Screen web app; current iOS behaviour in Dec 2026 not checked); Android 13+ POST_NOTIFICATIONS; RFC 8291 payload encryption; Silverman & Barasch 2023 full text (abstract confirmed via the University of Delaware repository search result); Romania Nutri-Score TRIS status and EU FOP proposal (not re-checked); Brealey 2024 conclusions; the B02/B01/09 sources reused from earlier files were not re-opened here (their own fact-checks apply); Fridolfsson's "customised pipelines ±10–20%" and the diabetes-preprint 57% figure come from 09 and were not re-opened.

**Verdict: sound-after-fixes.** The citations are real and almost every number matches its abstract. The fixes were grade inflation (Madigan, Hahn, Haynos, Krukowski), one wrong population description (Jospe "screened") and three places where rules went beyond or left out accepted decisions (L18, Z7, N14). The design rules still follow from the evidence once their grades are read as C, and the file says so itself.

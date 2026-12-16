# Household mode: research for decision 0014

For Daniel. Written 2026-12-16 for [0014](../../docs/decisions/0014-household.md) (household mode; scope accepted). It answers four questions: how to split one shared dish into each person's portion; how to plan for several people with different rules; what privacy law and eating-disorder safety require; and whether each member needs an account. It ends with recommendations and the questions you need to decide.

**Builds on, does not repeat:** `research/logging/l1-portion-size.md` (**L1**: picture steps beat grams, the person's "usual" portion, AI names the dish but does not size it); `research/logging/l2-mixed-dishes-variants.md` (**L2**); `research/design/02-logging-numbers-feedback.md` (**D02**, numbers-off rules Z1–Z7); `research/areas/09-behaviour-safety-regulation.md` (**[09]**: tracking and ED risk, GDPR Art. 9); `research/areas/07-region-diet-choices.md` (**[07]**: Orthodox fasting); `research/decision-audit/storage-sync.md` (**DA-S**) and `scope-safety.md` (**DA-SS**), which already flagged that "the household exemption covers Daniel's own data only"; decisions 0002 (age 16+), 0003 (safety, privacy), 0009 (Firebase), 0012, 0013.

**Method and limits.** PubMed (MCP) and web search on 2026-12-16. **Status words** follow 0000: **verified** = primary source opened; **secondary** = abstract, press release, commentary or search excerpt only; **unresearched** = not searched. PubMed items below were read **as abstracts only** (full texts not opened), so they are **secondary** under 0000, even though they are the primary papers. Grades for design rules: A = meta-analysis of RCTs; B = RCTs or strong consistent studies; C = observational, expert opinion, or design reasoning.

**Hosts that could not be opened in this session:** `eur-lex.europa.eu` (returns an empty page to automated clients, as in v6 and DA-S), `curia.europa.eu`, `fra.europa.eu`, `gdpr-info.eu`, `dataprotection.ie`, `childreninthedigitalworld.twobirds.com`, `collab.dpa.gr` (not allowed by this session's network). **So every legal statement in section 3 is secondary.** `firebase.google.com` was reachable; the Firestore rules facts in section 4 are **verified**.

No personal data was sent anywhere. Searches used generic terms only.

---

## Summary in 8 lines

1. **No study tests splitting a home-cooked pot among family members in an app.** The nearest evidence says the easy shortcuts are biased: splitting household food by "adult male equivalents" or per head per-capita splitting over-estimated energy 1.9–2.6× in Mongolia, while AME and statistical disaggregation performed variably [1]; both AME and per-capita overestimated "nearly all dietary indicators" in Bangladesh [2]. *Caveat (verification 2026-12-16): these compare household acquisition surveys with individual recalls, so much of the bias comes from the data type (waste, guests, purchases ≠ intake), not only from the allocation rule; they show formula splits are unreliable, not by how much a split of a known pot would err*; parents report *what* a child ate well (79% of items) but *how much* poorly [3]. So: the recipe fixes *what is in the pot*; each eater fixes *their own share*. (Secondary; design C.)
2. **Best low-burden split:** "the pot made N servings; I had 1 / 1½ / 2" with L1's picture steps, sums checked against the pot, leftovers go to the fridge (0013). The cook's split is only a draft; each member with an account confirms their own. (C.)
3. **Several people's rules at once:** treat each member's *hard* rules (allergy, medicine–food interaction, pregnancy food safety, fast day if they keep it) as filters on the *shared base*, and everything else as per-person **add-ons** served at the table. Severe allergy = whole dish free of it, not an add-on. (C; popular dietitian practice, no trial.)
4. **Family meals matter, but how they are eaten matters more than what the app counts.** Meta-analyses: frequency ~ better diet quality (r = 0.13) [5]; TV off, parental modelling, positive atmosphere and longer meals each help [6]; regular family meals predicted fewer extreme weight-control behaviours in girls (OR 0.71) [7]; parents' talk about their own weight at meals weakens the protective association [8], and parents urging children to lose weight is linked to more dieting (effect sizes 0.20–0.47) [9]. (Secondary, observational.)
5. **So nobody in a household ever sees another member's numbers, weight, screening result, logs, or the *reason* behind a food rule.** Shared screens are number-free for everyone. (C, from [7]–[9] and 0003.)
6. **GDPR:** the household exemption (Art. 2(2)(c)) is read narrowly by the CJEU (Lindqvist, Ryneš) and does **not** cover whoever "provides the means" (Recital 18). Treat Nouri as if GDPR applies: each adult gives their **own** explicit Art. 9 consent; no one consents for another adult. (Secondary; law texts not opened.)
7. **Accounts:** own account for every member 16+ whose rules Nouri applies; a light **"eater card"** (name, age band, allergies, avoid-list, fasting yes/no) kept by the cook for children under 16 and for people who don't use Nouri. No logs, numbers, weight, conditions or medicines on eater cards. **Correction (verification 2026-12-16): allergies are data concerning health and "fasts" reveals religious belief, so an eater card is still Art. 9 special-category data; see 3.4.** (C.)
8. **Firestore can enforce this** with private `users/{uid}` trees plus a shared `households/{hid}` tree checked by one `get()`; rules are not filters and allow at most 10 document lookups per single-document request (verified [F1]).

---

## 1. Splitting a shared dish into individual portions

### 1.1 What the evidence says

| Evidence | Finding | Status / grade | Ref |
|---|---|---|---|
| Narrative review of shared-plate eating (mostly low- and lower-middle-income countries) | "Few studies" have assessed methods; most used 24-h recalls; aids used: food photographs, portion images, line drawings, bread "carrying capacity". Calls it a research gap. | secondary (abstract); C | [4] |
| Mongolia, 4 ways to get individual diet from household consumption data | Per-capita household consumption **over-estimated energy 2.63× (single-person) and 1.89× (multi-person)**; "adult male equivalent" and statistical disaggregation performed variably (statistical method least biased for intake densities); prediction models with basic individual dietary measures explained 54–72% of variance in energy. Authors note household and dietary measurements are recorded differently, which makes comparison hard | secondary (abstract re-read 2026-12-16); C for "household → person shortcuts are biased" (single country, observational comparison, not a trial) | [1] |
| Karageorgou 2018, Bangladesh BIHS, 5,503 households, 22,173 individual 24-h recalls | AME and per-capita estimates overestimated intake for all 33 indicators except starchy vegetables (foods +4% to ~+240%; nutrients +11% to +55%), similar for both methods; Spearman r 0.30–0.70 (AME) vs 0.20–0.50 (per capita) | secondary (abstract, PubMed, read 2026-12-16) | [2] |
| Knight 2022: Kenya, Uganda, Guatemala, Bangladesh, AME-split household data vs 24-h recall, children 12–23 months, as **inputs to Optifood diet modelling** | Agreement of model parameters 42% (food), 63% (subgroup), 80% (food group); nutrient gaps and recommendations agreed 71–100%. **Authors conclude household data *can* be used for this purpose**: evidence of coarse usefulness, not of individual-portion accuracy | secondary (abstract) | [2b] |
| FAO on AME | AME assumes food is shared in proportion to energy needs; FAO cautions this is an assumption | secondary (search excerpt) | [2c] |
| Parents reporting preschoolers' intake (ASA24, observed meals, n = 40) | Exact or close match for **79%** of foods; energy and macros **over-reported**; "accuracy of portion size estimates is low" | secondary (abstract); C | [3] |
| Systematic review vs doubly labelled water, children | Multiple-pass 24-h recall with **parents as proxy** was the most accurate for ages 4–11; food records under-reported 19–41% | secondary (abstract); B | [3b] |
| UK supermarket purchases split by household composition vs individual FFQ (n = 642) | **No agreement** for any nutrient without screening thresholds | secondary (abstract); C | [3c] |

**Plain reading.**
- A shared pot has one known composition (the recipe, 0008) and several unknown shares. All the error moves to the share.
- Assigning shares by a formula (per head, or by energy need like AME) is **unreliable for individuals**; AME assumes people eat in proportion to need. [1], [2], [2c] (The surveys' bias is partly from acquisition-vs-intake data; [2b] finds AME splits good enough at food-group level for population modelling.)
- A cook can say reliably *who ate the dish*, not reliably *how much each ate*. [3]
- No study was found on any consumer app's "split recipe among household" feature. Searches: PubMed "shared plate", "household … individual allocation", "intrahousehold food distribution", web search on family meal apps. **"Nobody has tested it" is therefore a searched negative, not an assumption.**

### 1.2 Methods compared

Burden estimated by design reasoning (C). Accuracy drawn from section 1.1 and L1.

| Method | How it works | Burden | Accuracy | Verdict |
|---|---|---|---|---|
| **Equal split** | Pot ÷ number of eaters | 0 | Wrong whenever adults, children and appetites differ ([1]: per-capita bias) | Fallback only, never silently |
| **Formula split (age/sex/AME)** | Shares by energy need | 0 | Biased: assumes intake follows need [1], [2c] | Do not use as default |
| **Servings of the pot** | Recipe says "makes 6 servings"; each person picks 1 / 1½ / 2 (L1 picture steps: smaller / usual / bigger) | 1 tap per person | Same as L1 picture steps (correct or adjacent 90–98% in perception studies, L1 §1.1); bounded by the pot total | **Default** |
| **Fraction of the pot** | "I had about a quarter" | 1 tap | Fractions of an unseen pot are hard to judge (C); fine for small pots of 2–3 portions | Offer for 2–3 person pots only |
| **Ladles / bowls** | "2 ladles" | 1–2 taps | Household measures poor in L1 | Optional "I know exactly" path |
| **Per-person plate photo** | Each eater photographs own plate | 1 photo each | AI sizes poorly (L1 §1.3: MAPE ≈ 36%, shrinks big portions) | Use photo to *confirm the dish*, size from picture steps |
| **"My usual" learned per dish** | After first time, default to the person's usual share | 0 | Removes between-person bias of formulas (C) | **Default after first log** |

**One consistency check that only households get.** Shares must add up to no more than the pot, minus leftovers. If the cook says "6 servings", 4 people each pick "2", and 1 serving is left over, the engine knows something is off and can ask one question (P5 in L1: at most one question per meal). Design reasoning, **C**.

### 1.3 Low-burden design (recommended)

- **S1. One log of the pot, many portions.** The cook logs the dish once (recipe + variant from L2 + yield). Each eater gets a portion card. (C)
- **S2. The cook's split is a draft.** For members with accounts, the portion card lands in their inbox prefilled with "my usual" (or 1 serving), one tap to accept or change. The member can turn on "accept automatically from this person". (C; matches [3]: cooks know who ate, not how much.)
- **S3. Leftovers close the loop.** Remaining servings become a pantry item (0013) and can be logged later as "leftovers of X" with no new recipe work. (C)
- **S4. Add-ons are per person.** Smântână, cheese, bread, extra oil are separate add-on taps on each person's card (L1 P2, L2 variants), because they are the largest swings and differ between eaters. (C; L1 [24])
- **S5. People without accounts get no portion log.** The cook's split for an eater card only feeds shopping quantities and yield scaling, not a diet record. Data minimisation (0003 part 6). (C)
- **S6. No "who ate how much" view.** The cook never sees what each person accepted or changed. (C; section 3.5.)

---

## 2. Planning for several people with different rules

### 2.1 Kinds of rule in a Romanian household

| Rule | Hard or soft for the *shared base* | Can an add-on solve it? | Source of the rule in Nouri |
|---|---|---|---|
| Food allergy (severe) | Hard | **No**: cross-contact in one pot; whole dish must be free of it | 0003; popular dietitian advice on cross-contact [12] |
| Intolerance / dislike | Soft | Usually yes (serve separately) | user |
| Medicine–food interaction (e.g. grapefruit with some statins; vitamin K *consistency* on warfarin/acenocoumarol) | Hard for the specific food; vitamin K is "keep consistent", not "avoid" | Often yes (no grapefruit in shared dessert; the greens are fine if the member's intake stays steady) | 0003 part 3, 0007 |
| Pregnancy food safety (no liver, no raw/undercooked meat, fish or eggs, no unpasteurised cheese, no alcohol, caffeine cap) | Hard | Sometimes (pâté on the side; but a dish cooked with wine or with soft-cooked egg is hard) | 0003 part 5 |
| Orthodox fast day (for those who keep it) | Hard *for that person* | **Yes, ideally**: vegan base, meat/dairy as add-ons for non-fasters | [07] R16; 0002 |
| Low-salt (hypertension, kidney) | Soft for base, hard for that person | Yes: cook with less salt, salt at the table | [07]; area 05 |
| Potassium salt substitute | **Hard: never in a shared dish** if any member is outside WHO's target group: kidney impairment or other conditions/medicines limiting potassium excretion (hyperkalaemia risk), and also children and pregnant women (excluded by WHO because the recommendation is for general-population adults, not because a hyperkalaemia risk was shown) | No | WHO 2025 via `verification/v5` (secondary), `p-kidney-who` E3 |
| Numbers-off | Not a food rule; a **display** rule | n/a | 0003 part 4, D02 Z1 |
| Children (age band) | Portion size, choking hazards for small children, no added-sugar/salt targets, no deficits | Mostly portion size | 0003 part 5; 0002 |

### 2.2 Constraint approach

The planning literature for groups comes from **group recommender systems**. A survey of healthy-food recommenders notes that for groups "the preferences of all group members have to be taken into account" and reviews aggregation strategies [13]; Trattner and Elsweiler's survey of food recommenders covers recipe, meal-plan and grocery recommenders and dietary constraints [14]. Neither reports a tested household planner with medical rules (**secondary**, search excerpts; full texts not opened). So the approach below is design reasoning (**C**):

1. **Hard rules are filters, combined as a union over the people eating that meal.** A recipe's shared base must pass every eater's hard rules. This is cheap: recipes are already tagged (0008) and rules are already in the knowledge files (0004).
2. **Soft preferences are scored, not filtered.** Use "least misery" (no one strongly dislikes it) over "average" so one person is not always outvoted; this is a standard group-recommender aggregation named in [13] (secondary).
3. **If nothing passes, split the meal, not the household:** offer (a) a base + add-ons variant; (b) two dishes sharing most ingredients (one shopping list); (c) for one person, a separate simple plate. Never quietly relax a hard rule.
4. **Only members eating that meal count.** A pregnant member away for lunch does not constrain lunch.
5. **Fast days are per person.** A household where one person fasts gets a vegan base on that day with non-fasting add-ons; the planner adds calcium/protein replacements for the faster only ([07] R16).

### 2.3 "Base + add-ons": one dish, per-person variants

Dietitian and parenting sources consistently recommend cooking one base (pasta, rice, lettuce, taco shells, broth, a protein) and letting each person add toppings and sides, to avoid being a "short-order cook" [12]. This is practice advice, **not trial evidence** (secondary, C). It fits Romanian cooking well: smântână, cheese, bread, ardei iute and mujdei are often served at the table already (C, not sourced).

Data model implication (extends 0008, needs an amendment there): a recipe has **components** tagged `base` or `addon`. Nutrition is computed per component, so each eater's portion = share of base + their add-ons. This is the same structure as L2 variants.

| Example | Shared base | Add-ons | Rules it satisfies |
|---|---|---|---|
| Ciorbă de legume (fast day) | Vegetable soup, little salt, no smântână in the pot | Smântână, extra salt, bread, ardei iute | Faster (vegan base); low-salt member; non-faster adds dairy |
| Tocăniță | Vegetable stew | Chicken pieces cooked separately; polenta | Fast day; children's portions |
| Paste | Pasta + tomato sauce | Parmesan; cooked chicken or low-mercury fish; chilli | Dairy-free member skips cheese; pregnant member's add-on follows 0003 part 5 (cooked, low-mercury fish only) |

### 2.4 Family meals and diet quality

| Study | Finding | Status / grade | Ref |
|---|---|---|---|
| Dallacker 2018, meta-analysis, 57 studies, 203,706 participants | More frequent family meals ~ better overall diet quality (r = 0.13), healthier diet (r = 0.10), lower BMI (r = −0.05); held across age, country, number present, meal type | secondary (abstract); B for association, causality not shown | [5] |
| Dallacker 2019, meta-analysis, 50 studies, 49,137 participants | TV off (r = .09), parental modelling (r = .12), food quality (r = .12), positive atmosphere (r = .13), child involved in preparation (r = .08), longer meals (r = .20) | secondary (abstract); B (associations) | [6] |
| Neumark-Sztainer 2008, Project EAT, 5-year cohort, n = 2,516 | Girls with ≥ 5 family meals/week: fewer extreme weight-control behaviours 5 years later (OR 0.71, 0.52–0.97); no effect in boys | secondary (abstract); B (cohort) | [7] |
| Sabelli 2025, US cross-sectional, n = 2,090 parent–adolescent pairs | Higher family-dinner *quality* ~ less fasting, binge eating, purging, diet-pill use; protection weaker **when parents talk about their own weight at meals** | secondary (abstract); C | [8] |
| Gillison 2016, meta-analysis of 38 associative studies | Parents encouraging children to lose weight, or criticising weight, ~ poorer self-perception and more dieting/dysfunctional eating (effect sizes 0.20–0.47); encouraging healthy habits *without* mentioning weight ~ better wellbeing (2 studies) | secondary (abstract); B/C | [9] |

**What this means for Nouri.** Household mode's main health value is probably *making shared meals easier to have*, not making each person's numbers more precise. It should help plan and cook meals everyone can eat, encourage cooking together (children helping, [6]), and never bring weight or numbers to the table ([8], [9]). Grade **C** for the design inference.

---

## 3. Privacy and safety

### 3.1 The household exemption: what it is

- **Art. 2(2)(c) GDPR:** the Regulation does not apply to processing "by a natural person in the course of a purely personal or household activity" (secondary: wording from commentaries; EUR-Lex not opened) [L1].
- **Recital 18:** such activity has "no connection to a professional or commercial activity"; examples include correspondence, holding addresses, social networking within such activities. **But "this Regulation applies to controllers or processors which provide the means for processing personal data for such personal or household activities."** (secondary, search excerpts of the recital) [L1].

### 3.2 Its limits (case law)

| Case | Holding relevant to Nouri | Status | Ref |
|---|---|---|---|
| **Lindqvist**, C-101/01 (2003) | The exemption covers only activities carried out in the course of private or family life; it does **not** apply where data are published on the internet to an indefinite number of people. | secondary (commentaries and press-release listing; paragraph number not checked) | [L2] |
| **Ryneš**, C-212/13 (2014) | The exemption is interpreted **narrowly**; "purely" matters. A home camera that also covered a public path was not purely household. | secondary (CJEU press release 175/14 via search; commentaries; para 33 per one commentary, unchecked) | [L3] |
| **Jehovan todistajat**, C-25/17 (2018) | Notes collected by members in door-to-door preaching are not purely personal or household because the activity reaches beyond the private sphere; the community was a joint controller with its members. | secondary (press-release summary) | [L4] |

**Note (verification 2026-12-16):** all three judgments interpret the household exemption of Directive 95/46/EC (Art. 3(2), second indent), not the GDPR; the GDPR wording is near-identical and they are generally read as still applying, but no post-GDPR CJEU ruling on Art. 2(2)(c) was checked (secondary).

**Cloud storage.** No CJEU case on "household data kept in a cloud service" was found. One Article 29 Working Party text (not identified with certainty) is quoted in a search excerpt as accepting storage "on a private device or on a private cloud" within household use; academic commentary says WP29/EDPB have tried to soften the Court's narrow reading [L5]. **Unverified.** What is clear from Recital 18 is that **the provider of the tool is not exempt** even when users are.

### 3.3 What this means for Nouri

- **Daniel alone:** his own data is very likely exempt (DA-S Q10).
- **Daniel's household on Daniel's Firebase project:** arguably still "household" (small, closed group, no commercial link, not published to an indefinite audience; Lindqvist and Ryneš do not directly decide it). But the exemption is read narrowly [L3], and Daniel is the one "providing the means" [L1]. **Not settled; secondary.** (Reviewer's caveat 2026-12-16: Recital 18 is usually read as aimed at third-party service providers such as social networks; whether a household member who runs the app for his own household counts as a "provider of the means" is an interpretation, not stated in any source opened here.)
- **Anyone outside the household (friends, another family):** Daniel is a controller (DA-SS I-7). Google is his processor.
- **Recommendation (C, legal-risk reasoning, not legal advice):** build household mode **as if GDPR applies from the first other member**: own explicit Art. 9(2)(a) consent per adult, separate switches (0003 part 6), withdrawal, export, deletion. It costs little because 0003 and 0009 already require it for Daniel, and it avoids rebuilding if the circle widens.

### 3.4 Consent for members' health data (Art. 9) and minors

- **Health data is special-category; explicit consent is the basis Nouri uses** (0003 part 6; [09]; secondary, v6). Consent is the data subject's own: **one adult cannot give it for another adult** (Art. 4(11), 7, 9 read together; secondary, uncontroversial). So a cook may not enter a partner's or parent's medicines or conditions "for" them.
- **What a cook may reasonably keep about someone they cook for:** food facts the person told them for cooking (allergy, dislikes, "fasts on Wednesdays"). Under the household exemption the cook's own note-keeping is the classic exempt case (address books, Recital 18), but once it sits on Daniel's server, the "provider of means" point applies (3.1). Keep it minimal (an "eater card", section 4) and tell the person. **C.**
- **Correction (verification 2026-12-16): eater cards are special-category data.** An allergy is data concerning health (Art. 4(15), Recital 35), and "keeps Orthodox fasts" reveals religious belief (Art. 9(1)) (secondary: law texts not opened; the categories themselves are uncontroversial). So if GDPR applies (R8), an eater card needs an Art. 9(2) basis too: in practice the adult's own explicit consent, or a parent's for a child. Mitigations: offer a neutral label ("avoids meat on some days") instead of "fasting"; option to keep eater cards **on the device only**, not synced; delete on request. **C.**
- **Minors.** Romania uses the GDPR default age of digital consent, **16** (Art. 8; Law 190/2018 has no child-specific rule) per White & Case, Linklaters, Bird & Bird; Lex Mundi reads it more strictly (parent must authorise) [L6] (secondary, DA-SS P5). Art. 8 covers consent to "information society services"; applying it to Art. 9 health consent is an inference (v6). 0002 already sets Nouri's minimum age at 16.
- **Pending Romanian law:** the "Digital Age of Majority" bill (L190/2025) passed the Senate on 6 Oct 2025: under-16s could open online accounts only with verifiable parental consent; a 2026 EU country profile still lists it as Senate-adopted only. **Enactment unverified** [L7].
- **Children under 16 in a household:** they are not users (0002). A parent may keep an **eater card** for them (allergies, age band, avoid list) for cooking. No logs, no weight, no screening, no numbers (0003 part 5 already hides numbers and forbids deficits under 18). **C.**

### 3.5 What members may see of each other

| Shown to other members | Never shown to other members |
|---|---|
| Shared plan, shared shopping list, shared pantry | Any number about intake (kcal, grams, %, scores) |
| Dish names and recipes, **number-free** in household screens | Weight, weight trend, BMI, goals |
| Each member's **food rules as labels they choose**, without reasons ("no peanuts", "fasting today", "no raw fish", "less salt", "personal rule") | Screening results (SCOFF/ESP), ED flags, numbers-off status |
| Who is eating which planned meal (yes/no) | Conditions, medicines, pregnancy, test results |
| | Personal logs, portions accepted, what someone changed, streaks |

**Inference leak.** Rules can reveal reasons: "no liver, no raw fish, no soft cheese, no alcohol" strongly suggests pregnancy; "no grapefruit" suggests a medicine. So each rule label is **chosen by the member** before it is shared, with a neutral option ("personal rule", "can't eat this") and the option to share only "this dish doesn't work for me". **C**, design reasoning; no study found.

### 3.6 Eating-disorder safety in shared settings

- **Evidence:** tracking is risky for people already vulnerable ([09] [39]–[41]; ~73% of MyFitnessPal users with a diagnosed ED felt it contributed [40]); self-directed parental weight talk at family meals weakens the protective association of family-meal quality (cross-sectional) [8]; parents urging weight loss ~ more dieting [9]. Secondary/observational.
- **Shared-setting risks** (design reasoning, **C**; no study of household nutrition apps found): a parent or partner using the app to watch someone's eating; comparison between members; a cook "correcting" another person's portion; numbers on a shared recipe card reaching a member who has numbers off; the household feature becoming a channel for weight talk.
- **Rules:**
  - H1. **Household screens are number-free for everyone**, whatever each viewer's setting. A member with numbers on sees numbers only in their own private views. (C; D02 Z1)
  - H2. **No cross-member visibility of logs or portions** (3.5). The cook sees "portion sent", never "accepted / changed / skipped". (C)
  - H3. **No household leaderboards, streaks, comparisons or "family score".** (C; 0012 no-guilt rule)
  - H4. **No weight or body talk in any household message or LLM output.** The engine's number filter (D02 Z1) applies to all household text. (C; [8], [9])
  - H5. **The ED gate stays individual.** A positive screen changes only that member's own app; nothing visible to others changes, so nothing is disclosed. (C)
  - H6. **A member can leave a household at any time without the others being told why**, and their shared rules disappear from the plan. (C)
  - H7. **Plans never set portions for another adult.** Portion suggestions for adults are private to that adult; the shared plan shows dishes and servings of the pot only. (C)

---

## 4. Accounts: own account per member vs profiles kept by one person

### 4.1 Options

| | A. Own account for every member | B. One person keeps profiles for everyone | **C. Hybrid (recommended)** |
|---|---|---|---|
| How | Each signs in (Firebase Auth) and joins a household by invite | Profiles live in the keeper's account | Own account for anyone 16+ whose health rules Nouri applies; **eater cards** kept by the cook for under-16s and non-users |
| Consent | Each gives own Art. 9 consent | Keeper enters others' data: no valid consent for other adults | Health data only from people who consent for themselves |
| Health rules (medicines, pregnancy, conditions) | Applied safely, private | Keeper would see them | Only in own accounts; eater cards hold food rules only |
| Privacy between members | Enforced by security rules | Keeper sees everything | Enforced; eater cards hold only allergy/avoid/fasting (still special-category, 3.4) |
| Burden | Every member must install and sign in | Lowest | Medium; only people who want their own guidance sign in |
| Children | Not allowed under 16 (0002) | Possible but sensitive | Eater card only |
| Spark limits | Email-link sign-in 5/day is "useless for a household"; use email+password (DA-S) | No issue | As A for members |
| Fits 0003 / 0009 | Yes | **No** (0003 part 6: each user only reaches own data) | Yes |

### 4.2 Firestore security-rule implications (verified facts, sketch is untested)

Verified from Firebase docs [F1]:
- Per-user access is done by comparing `request.auth.uid` with the user id in the path.
- Rules can read other documents with `get()` / `exists()` (full paths), with a limit of **10 document access calls for single-document requests and queries, 20 for multi-document reads, transactions and batched writes (and 10 per operation within them)**; exceeding it denies the request. (Re-opened 2026-12-16, page last updated 2026-12-14.)
- **Rules are not filters:** a query is rejected if it *could* return a document the user may not read. So the app must query in ways the rules allow (e.g. only within `households/{hid}` the user belongs to).

Suggested layout (C, untested; for 0009 amendment):

```
users/{uid}/...                       private: profile, health, logs, settings. Owner only (unchanged from 0009).
users/{uid}/eaterCards/{cardId}       cook's cards for non-users. Owner only.
households/{hid}                      { members: {uid: role}, createdBy }   members can read
households/{hid}/plan/{id}            shared plan: dish ids, who eats, servings. Members read/write.
households/{hid}/list/{id}            shared shopping list. Members read/write.
households/{hid}/rules/{uid}          the member's *chosen* rule labels (no reasons). Member writes own; members read.
households/{hid}/meals/{mealId}       shared dish: recipe, variant, yield, leftovers. No per-person shares.
households/{hid}/inbox/{uid}/items/{id}  portion card sent to one member: any member may create; only {uid} may read/delete.
```

Rule shape: `allow read: if request.auth.uid in get(/databases/$(database)/documents/households/$(hid)).data.members` (1 `get()`, well within the limit of 10). Inbox: `allow create: if isMember(hid); allow read, delete: if request.auth.uid == uid`. **Nutrient values are never written to household documents**; each member's device computes their own portion's nutrients from the bundled recipe data (0004, 0006) into their private log. This keeps numbers out of shared data by construction.

Other implications:
- **Invites** need a join code or link; on Spark there are no Cloud Functions (DA-S), so joining must be a client write that rules can check (e.g. a one-time invite document the joiner deletes). Design detail, C.
- **Leaving / deletion:** account deletion (0009) must also remove the member from `members`, delete `rules/{uid}` and their inbox. Without server code, the client does this before deleting the account. C.
- **Eater card → own account:** a cook can offer to "hand over" a card when that person signs up; the card is copied into their account only after they consent, then deleted from the cook's. C.

---

## 5. Recommendations

| # | Recommendation | Grade | Basis |
|---|---|---|---|
| R1 | Log the pot once; each eater's share = servings of the pot via L1 picture steps; "my usual" after the first time; sum check against yield and leftovers | C (C that formula splits are unreliable for individuals; corrected from B 2026-12-16) | [1], [2], [3]; L1 |
| R2 | The cook's split is a draft; members with accounts confirm in one tap or opt in to auto-accept | C | [3] |
| R3 | No portion logs for eater cards; their split only scales recipes and shopping | C | 0003 p6 (minimisation) |
| R4 | Hard rules filter the shared base (union over eaters of that meal); soft preferences scored by least misery; never relax a hard rule silently | C | [13], [14] |
| R5 | Recipes get `base` and `addon` components (amend 0008); fast-day and low-salt needs solved by add-ons; severe allergy and potassium salt substitutes never by add-ons | C | [12]; 0003; v5 |
| R6 | Household screens are number-free for everyone; no cross-member logs, portions, weight, screening, conditions, medicines or reasons | C (B/C harm basis) | [7]–[9]; [09]; D02 |
| R7 | Rules are shared as labels the member chooses, with a neutral option | C | 3.5 |
| R8 | Treat household mode as GDPR-applicable: own explicit Art. 9 consent per adult member; nobody consents for another adult | C (legal: secondary) | [L1]–[L5]; 0003 p6 |
| R9 | Hybrid accounts: own account 16+; eater cards for under-16s and non-users with food facts only (treated as special-category: consent of the person or parent, neutral labels, device-only option) | C | 0002; 0003; 3.4 |
| R10 | Firestore: private `users/{uid}`, shared `households/{hid}` with one membership `get()`, per-member inbox; no nutrient values in shared docs | Verified mechanism; layout C | [F1] |
| R11 | Before any member outside Daniel's own household: a short legal check of the household exemption with the full texts (EUR-Lex, curia) and the status of Romania's digital-majority bill | n/a | 3.3, [L7] |

---

## 6. Questions Daniel must decide

**Q1. Accounts.** (a) Own account for everyone; (b) one keeper holds profiles for all; (c) hybrid: own account for 16+ people whose health rules Nouri applies, eater cards for children and non-users.
**Recommendation: (c).** (b) breaks 0003 part 6 and consent for adults; (a) excludes children and anyone who won't install the app.

**Q2. Children under 16.** (a) Not in household mode at all; (b) eater card only (nickname, age band, allergies, avoid list; no logs, weight, numbers or screening); (c) a full child profile kept by a parent.
**Recommendation: (b).** It lets the cook plan safe meals without making the child a user (0002 says under-16s may not use Nouri). (c) would put a child's health data on the server without the child's own consent and invites parental monitoring ([9]).

**Q3. What members see of each other.** (a) Nothing but the shared plan and list; (b) plan, list and each member's rule labels chosen by them, without reasons; (c) also each other's portions and logs.
**Recommendation: (b).** The planner needs the rules; reasons, numbers and logs are never needed (3.5, H1–H7).

**Q4. Default way to split a dish.** (a) Equal split; (b) formula by age/sex; (c) servings of the pot with picture steps, "my usual" remembered; (d) per-person photo.
**Recommendation: (c),** with (d) only to confirm the dish. (a) and (b) are biased ([1], [2]); (d) sizes poorly (L1).

**Q5. Who confirms a member's portion.** (a) The cook's entry is final; (b) the member confirms each time; (c) the member confirms, with an opt-in "auto-accept from this person".
**Recommendation: (c).** Cooks know who ate, not how much [3]; auto-accept keeps burden near zero for people who trust the cook.

**Q6. When rules conflict.** (a) Plan only dishes everyone can eat as-is; (b) base + add-ons first, then two related dishes, then a separate plate for one person; (c) let the planner relax soft rules and warn.
**Recommendation: (b)**, and never relax a hard rule. (a) leaves too few dishes, especially across fast days.

**Q7. Legal stance.** (a) Rely on the household exemption while only family uses it; (b) build as if GDPR applies from the first other member.
**Recommendation: (b).** The exemption is narrow and does not cover the provider of the means (Recital 18); consent screens already exist for Daniel (0003, 0009). Revisit with full legal texts before anyone outside the household joins (R11).

**Q8. Numbers on shared recipe cards.** (a) Each viewer's own setting; (b) number-free in all household screens, numbers only in each person's private views.
**Recommendation: (b).** A shared screen may be read over someone's shoulder or by a member with numbers off; it also prevents comparison (H1, H3).

**Q9. How the cook logs for people who don't use Nouri.** (a) Full portion log on an eater card; (b) only servings for scaling and shopping, no diet record; (c) not at all.
**Recommendation: (b).** No one benefits from a diet record nobody reads, and it is health data about a person who did not consent.

**Q10. Sign-in method for household members.** (a) Email link; (b) email + password with verification; (c) Google only.
**Recommendation: (b) plus Google.** Spark allows only 5 email-link sign-ins a day (DA-S P6).

---

## 7. Unverified and gaps

- **All law (section 3) is secondary.** GDPR Art. 2(2)(c), Recital 18, Art. 8, Art. 9; Lindqvist, Ryneš and C-25/17 judgments; WP29/EDPB views on cloud storage: none opened in full (hosts blocked or not allowed). Paragraph numbers not checked.
- **Romania's Digital Age of Majority bill (L190/2025):** enactment and final text not verified [L7].
- **No study found** of: splitting a home-cooked pot in a consumer app; household meal planners with medical rules; ED harm from shared nutrition apps; "base + add-ons" as an intervention. Searches are listed in 1.1 and 2.2.
- **Bangladesh AME comparison [2]:** identified 2026-12-16 as Karageorgou et al. 2018 (PLoS One); abstract read, full text not opened.
- **Medical-device angle not covered here.** DA-SS I-7: giving the build to family or friends, even free, is a grey zone for MDR "making available". Household mode makes that question live; it belongs to 0002/0003, not here.
- **Group recommender surveys [13], [14]:** read as search excerpts only; the "least misery" strategy is standard in that field but the exact text was not opened.
- All PubMed items were read as abstracts only.

---

## References

PubMed items retrieved through the PubMed MCP on 2026-12-16 (abstracts only).

1. Bromage S, et al. Comparison of methods for estimating dietary food and nutrient intakes and intake densities from household consumption and expenditure data in Mongolia. *Nutrients* 2018;10(6):703. PMID 29857536. [doi:10.3390/nu10060703](https://doi.org/10.3390/nu10060703)
2. Karageorgou D, Imamura F, Zhang J, Shi P, Mozaffarian D, Micha R. Assessing dietary intakes from household budget surveys: a national analysis in Bangladesh. *PLoS One* 2018;13(8):e0202831. PMID 30148863, PMC6110494. [doi:10.1371/journal.pone.0202831](https://doi.org/10.1371/journal.pone.0202831) — abstract read via PubMed 2026-12-16 (secondary).
2b. Knight F, et al. Household-level consumption data can be redistributed for individual-level Optifood diet modeling: analysis from four countries. *Ann N Y Acad Sci* 2022;1509:145–160. PMID 34850396. [doi:10.1111/nyas.14709](https://doi.org/10.1111/nyas.14709)
2c. FAO. Measuring hunger, food security and food consumption: FAQ (AME assumption). https://www.fao.org/measuring-hunger/food-consumption/frequently-asked-questions — search excerpt only.
3. Wallace A, et al. Accuracy of parental reporting of preschoolers' dietary intake using an online self-administered 24-h recall. *Nutrients* 2018;10(8):987. PMID 30060605. [doi:10.3390/nu10080987](https://doi.org/10.3390/nu10080987)
3b. Burrows TL, Martin RJ, Collins CE. A systematic review of the validity of dietary assessment methods in children when compared with the method of doubly labeled water. *J Am Diet Assoc* 2010;110:1501–10. PMID 20869489. [doi:10.1016/j.jada.2010.07.008](https://doi.org/10.1016/j.jada.2010.07.008)
3c. Sawczuk et al. The impact of calorific screening thresholds and weight status when validating UK supermarket transaction records in dietary evaluation: FIO-STRIDE. *Int J Obes* 2026. PMID 42185656. [doi:10.1038/s41366-026-02107-1](https://doi.org/10.1038/s41366-026-02107-1)
4. Burrows T, Collins C, Adam M, et al. Dietary assessment of shared plate eating: a missing link. *Nutrients* 2019;11(4):789. PMID 30959779. [doi:10.3390/nu11040789](https://doi.org/10.3390/nu11040789)
5. Dallacker M, Hertwig R, Mata J. The frequency of family meals and nutritional health in children: a meta-analysis. *Obes Rev* 2018. PMID 29334693. [doi:10.1111/obr.12659](https://doi.org/10.1111/obr.12659)
6. Dallacker M, Hertwig R, Mata J. Quality matters: a meta-analysis on components of healthy family meals. *Health Psychol* 2019. PMID 31556657. [doi:10.1037/hea0000801](https://doi.org/10.1037/hea0000801)
7. Neumark-Sztainer D, et al. Family meals and disordered eating in adolescents: longitudinal findings from Project EAT. *Arch Pediatr Adolesc Med* 2008;162:17–22. PMID 18180407. [doi:10.1001/archpediatrics.2007.9](https://doi.org/10.1001/archpediatrics.2007.9). See also the Project EAT overview, *Public Health Nutr* 2010;13:1113–21, PMID 20144257, [doi:10.1017/S1368980010000169](https://doi.org/10.1017/S1368980010000169).
8. Sabelli, Hajinazarian, Skeer, et al. Cross-sectional associations between family dinner frequency and quality, self-directed parental weight talk during meals, and disordered eating behaviors in adolescents. *J Acad Nutr Diet* 2025. PMID 40714218. [doi:10.1016/j.jand.2025.07.007](https://doi.org/10.1016/j.jand.2025.07.007)
9. Gillison FB, et al. Can it be harmful for parents to talk to their child about their weight? A meta-analysis. *Prev Med* 2016;93:135–146. PMID 27746340. [doi:10.1016/j.ypmed.2016.10.010](https://doi.org/10.1016/j.ypmed.2016.10.010)
12. Popular dietitian and parenting advice on "base + toppings" family meals and allergen cross-contact (practice advice, not evidence): ParentMap, https://www.parentmap.com/article/meeting-your-familys-dietary-needs-without-becoming-short-order-cook ; Livestrong, https://livestrong.com/article/13720371-meal-plan-different-diets ; Good Cheap Eats, https://goodcheapeats.com/meal-planning-for-different-diets/ — search excerpts only.
13. Tran TNT, Atas M, Felfernig A, Stettinger M. An overview of recommender systems in the healthy food domain. *J Intell Inf Syst* 2018. [doi:10.1007/s10844-017-0469-0](https://doi.org/10.1007/s10844-017-0469-0) — search excerpt only.
14. Trattner C, Elsweiler D. Food recommender systems: important contributions, challenges and future research directions. arXiv:1711.02760. https://arxiv.org/abs/1711.02760 — search excerpt only.

Legal (all **secondary**; primary texts not opened):

- L1. GDPR (Regulation (EU) 2016/679) Art. 2(2)(c) and Recital 18. Official text: https://eur-lex.europa.eu/eli/reg/2016/679/oj (not opened: empty response). Recital wording seen via search excerpts of https://gdpr-info.eu/recitals/no-18/ and https://gdpr-text.com/en/read/recital-18/.
- L2. CJEU C-101/01 *Lindqvist*, 6 Nov 2003, ECLI:EU:C:2003:596. Commentary: https://www.thomashelbing.com/en/wissen/dsgvo-hub/rechtsprechung/1.4.43-eugh-lindqvist ; press release 96/03: https://curia.europa.eu/en/actu/communiques/cp03/aff/cp0396en.htm (not opened).
- L3. CJEU C-212/13 *Ryneš*, 11 Dec 2014. Press release 175/14: https://curia.europa.eu/jcms/jcms/P_152318 (not opened); commentaries: https://www.hoganlovells.com/en/publications/cctv-cjeu-narrows-the-scope-of-the-household-exemption , https://www.thomashelbing.com/en/wissen/dsgvo-hub/rechtsprechung/1.4.20-eugh-rynes , https://eulawanalysis.blogspot.com/2014/12/bringing-data-protection-home-cjeu.html .
- L4. CJEU C-25/17 *Jehovan todistajat*, 10 Jul 2018. Press release 103/2018 summary: https://eno.ombudsman.europa.eu/home/news/archives-2018/maincontent/1032018--10-july-2018---judgment.html ; https://fra.europa.eu/en/caselaw-reference/cjeu-case-c-2517-judgment (not opened).
- L5. Academic commentary on WP29/EDPB vs CJEU on the household exemption: https://jde.pubsys.hbz-nrw.de/index.php/jipitec/article/download/683/838?inline=1 ; https://script-ed.org/wp-content/uploads/2020/08/de_conca.pdf — search excerpts only.
- L6. Romania age of digital consent 16: White & Case https://whitecase.com/insight-our-thinking/gdpr-guide-national-implementation-romania ; Linklaters https://www.linklaters.com/insights/data-protected/data-protected---romania ; Bird & Bird https://childreninthedigitalworld.twobirds.com/home/romania ; Lex Mundi https://www.lexmundi.com/guides/global-data-privacy-guide/jurisdictions/europe/romania — search excerpts (consistent with DA-SS P5).
- L7. Romania Digital Age of Majority bill L190/2025: CMS https://cms.law/en/rou/legal-updates/romania-approves-draft-law-creating-stricter-rules-for-protecting-children-online ; Better Internet for Kids RO country profile 2026 https://better-internet-for-kids.europa.eu/sites/default/files/2026-06/RO%20Country%20Profile%202026_final.pdf ; Romania Insider https://www.romania-insider.com/society/romania-close-adopting-digital-adulthood-law-2025 ; Digital Policy Alert (Senate passage 6 Oct 2025; Senate no. L190/2025, Chamber no. PL-x 356/2025) https://digitalpolicyalert.org/event/35933-senate-passed-digital-age-of-majority-law-l1902025-including-consumer-protection-authority-governance — search excerpts; a 2026-12-16 web search found no report of promulgation or Monitorul Oficial publication; enactment unverified.

Technical (**verified**, page opened 2026-12-16):

- F1. Firebase. Writing conditions for Cloud Firestore Security Rules. https://firebase.google.com/docs/firestore/security/rules-conditions (per-user `request.auth.uid`; `get()`/`exists()`; 10/20 document-access limit; "security rules are not filters").

---

## Verification (adversarial review, 2026-12-16)

**Verdict: sound-after-fixes.** The design conclusions (servings-of-the-pot split, member confirms, hard rules filter the shared base, number-free household screens, build as if GDPR applies, hybrid accounts) survive. Several evidence statements were overstated or mis-described and one privacy claim was wrong; all fixed in place above.

**What was re-opened.**
- PubMed (MCP), abstracts and metadata, 2026-12-16: [1] Bromage 2018, [2] Karageorgou 2018 (doi:10.1371/journal.pone.0202831), [2b] Knight 2022, [3] Wallace 2018, [3b] Burrows 2010, [3c] Sawczuk 2026, [4] Burrows 2019, [5] Dallacker 2018, [6] Dallacker 2019, [7] Neumark-Sztainer 2008, [8] Sabelli 2025, [9] Gillison 2016. Status stays **secondary** (abstracts only).
- Firebase docs opened 2026-12-16: `firestore/security/rules-conditions` (access-call limits, "security rules are not filters"; last updated 2026-12-14) and `auth/limits` ("Email link sign-in emails 5 emails/day" on Spark). **Verified.**
- Web search 2026-12-16 on Romania's digital-majority bill: still only Senate passage (6 Oct 2025) reported; no promulgation found. **Unverified.**
- **Could not open:** EUR-Lex (empty response, HTTP 202 / 0 bytes), curia.europa.eu, gdpr-info.eu, legislation.gov.uk, ncbi.nlm.nih.gov (not allowed by this session's network). All legal statements remain **secondary**; the CJEU paragraph numbers remain unchecked.

**Errors found and fixed.**
1. **Bromage [1] mis-summarised** (Summary 1, table 1.1): the 1.9–2.6× energy over-estimate is for *per-capita* splitting only; AME performed variably and was not shown to over-estimate by that much. Grade lowered from B to C; caveat added that these studies compare acquisition surveys with recalls, so the bias is partly a data-type artefact, not purely the allocation rule.
2. **[2] was unidentified and unread**; now identified (Karageorgou 2018) with the abstract's effect sizes (foods +4% to ~+240%, nutrients +11% to +55%).
3. **Knight 2022 [2b] mis-cited as evidence of bias** (here and in 0014's Premises): it compares Optifood model parameters, and its authors conclude AME-split household data *can* be used for that purpose. Re-described in both files.
4. **Sabelli [8] overstated:** "weight talk removes the protection" → *self-directed* parental weight talk *weakens* the association; cross-sectional (Summary 4, 3.6, 0014).
5. **Eater cards were called free of health data** (Summary 7, 3.4, 4.1, R9, 0014). Allergies are data concerning health and Orthodox fasting reveals religious belief, both Art. 9 categories. Corrected; mitigations added (consent of the person or parent, neutral labels, device-only option).
6. **Potassium substitute row:** children and pregnancy are excluded by WHO's target population, not shown to be at hyperkalaemia risk; reworded.
7. **Firestore limits:** "20" also applies to multi-document reads; wording aligned with the page.
8. **Legal framing:** added that Lindqvist, Ryneš and C-25/17 interpret Directive 95/46, and that "Daniel provides the means" (Recital 18) is an interpretation.
9. **Gap added:** MDR "making available" grey zone once family members use the build (DA-SS I-7).

**Checked and correct:** Dallacker 2018 (57 studies, 203,706; r = 0.13/0.10/−0.05), Dallacker 2019 (50 studies, 49,137; r values as given), Neumark-Sztainer 2008 (n = 2,516; OR 0.71, 0.52–0.97; girls only), Gillison 2016 (38 associative studies; 0.20–0.47), Wallace 2018 (n = 40; 79.2%), Burrows 2010 (food records −19% to −41%; parent-proxy multiple-pass recall best at 4–11 y), Burrows 2019 (research gap), Sawczuk 2026 (no agreement without screening thresholds; agreement with ≥1000–1500 kcal thresholds), L1 cross-references (90–98% correct or adjacent; ~36% MAPE), Spark email-link limit.

**Still open (blocks nothing in scope, blocks R11):** primary GDPR text and CJEU judgments; Romanian bill status; whether "household" covers a family on Daniel's Firebase project. The premise "little effort" for the split remains untested design reasoning.


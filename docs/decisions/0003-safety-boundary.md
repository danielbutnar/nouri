# 0003. Safety and regulation boundary

- **Status:** Accepted (2026-12-15): all seven parts
- **Depends on:** 0002, research/areas/09-behaviour-safety-regulation.md (to check these parts against when it lands)

## What we are deciding
How Nouri behaves around health risk. Daniel wants the highest quality of advice, so each safety element is argued for and against and kept only if it earns its place (2026-12-15).

## Part 1. Stance on diagnosis: **Accepted (2026-12-15)**
**Decision:** Nouri goes "all in" for the private build. From a person's symptoms, logs and profile, it may name **possible causes** (a differential), stating plainly that it cannot examine or test. It always names **the tests or examination that would confirm or rule each one out** (e.g. "this pattern can come from iron deficiency; confirming it needs ferritin and a full blood count"), and says when to see a doctor. Once a result is entered (e.g. ferritin), Nouri tailors the nutrition to it.
- Serious possibilities always come with "see a doctor", never only a test suggestion.
- Nouri never claims a confirmed diagnosis, and never changes or stops medicines or doses.
- **Why:** Daniel sees pointing to a possible cause plus "get tested / see a doctor" as a benefit, not a grey area. A private, unpublished app is not placed on the market, so EU device rules don't apply to it.
- **If Nouri is ever published:** symptom-based suggestions of possible conditions make software a medical device under EU MDR 2017/745. Its software rule (Rule 11) puts software that informs diagnosis decisions in class IIa or higher, which needs a notified body, clinical evidence and a quality system. Before any public release, this feature must be switched off or certified. Diet-based statements ("your logged meals are low in iron compared with the recommended intake") remain ordinary nutrition information. *To be checked against research area 09.*

## Part 2. Urgency levels and red flags: **Accepted (2026-12-15)**
**Decision:** one scale for anything symptom-related, where the most urgent level that applies always wins and is the only answer shown:
0. **Nutrition tweak**: food and habit advice.
1. **Ask your doctor about a test**: possible cause plus the test that confirms it.
2. **See a doctor soon**: no self-management advice beyond basics.
3. **Emergency: call 112 now**: a **hard stop**. Nothing else is shown (no food tips).
- Level 3 (and the level 2 red flags) is checked **first**, by **fixed, explicit rules** in the knowledge files (0004), never by a model's judgement. It **cannot be switched off**.
- Red-flag lists come from the research (area 05) and clinical guidelines, each with its source.

## Part 3. Medicines: **Accepted (2026-12-15)**
**Decision:**
- **Hard line:** Nouri never starts, stops, changes or doses a medicine, and never suggests doing so.
- **Interactions are flagged:** when a person's medicines (identified by active ingredient, INN/ATC, see 0007) interact with a food, drink or supplement, Nouri shows the interaction, what it does, and the practical food rule. For clinically significant ones it adds "check with your doctor or pharmacist".
- **Food and timing tips are allowed**, because they are food guidance, not medical instructions. Examples: take levothyroxine on an empty stomach, apart from coffee, calcium, iron and soy; keep vitamin K intake *consistent* (not avoided) on warfarin or acenocoumarol; avoid grapefruit with the statins it affects. Exact timings and lists come from the knowledge files, each sourced from product information (SmPC) or the research (area 06).
- Nouri's meal plans and recipe suggestions respect these rules automatically (e.g. no grapefruit in a plan for someone on simvastatin, no high-tyramine foods on an MAO inhibitor).
- Supplements are checked against medicines in the same way.

## Part 4. Eating-disorder protection: **Accepted (2026-12-15)**, all four elements
Numbers below come from the research drafts (areas 03 and 09, still being fact-checked). They go into the knowledge files with their sources.
1. **Screening at sign-up**, before any calorie, macro or weight-loss feature: SCOFF (5 yes/no questions; 2 or more "yes" is positive; pooled sensitivity about 84–86% and specificity about 80–83% in adults; weaker in men and in binge-eating disorder), or ESP (4 questions). A positive screen **does not block the app**. It turns off weight-loss goals and calorie targets, offers hide-numbers mode, and gently suggests a GP or eating-disorder service. A negative screen in a man, or with binge eating, is not treated as full reassurance. Repeat the screen every 3 months while numbers are on. **Wording: the exact published SCOFF wording is used** (Daniel, 2026-12-15), because changing validated questions changes their accuracy. For the private build, reuse needs no permission. *Before any publication, confirm the reuse terms (SCOFF: Morgan et al., BMJ 1999) and the validated Romanian translation.*
2. **Calorie floors**: Nouri never plans below about 1,200 kcal/day (women) or 1,500 kcal/day (men) without medical supervision, whatever the goal. Very-low-calorie diets (<800 kcal/day) only under a doctor. **No deficit at all** for under-18s, pregnancy or breastfeeding, BMI < 18.5, a current or past eating disorder, or signs of low energy availability in athletes.
3. **Hide-numbers mode**: meals and days are described in words ("balanced", "a bit low in protein") with no calories. Users can turn it on permanently. It is automatic for under-18s, a positive screen or an eating-disorder history. *Open sub-question:* the research suggests numbers be **off by default** for everyone (grade C); decide in 0002 or 0011.
4. **Rapid-loss and behaviour alerts**: Nouri watches the weight trend and logs. If weight falls faster than about 1% of body weight per week over a sustained period, or it sees very low intake, fasting streaks beyond the user's stated religious or planned pattern, or compensatory exercise, it pauses deficit advice, hides numbers and checks in kindly, with support resources and a GP suggestion.

## Part 5. Vulnerable groups: **Accepted (2026-12-15)**
Numbers come from the research draft for area 04 (being fact-checked) and go into the knowledge files with sources.
- **Under-18s:** no calorie deficit (point to paediatric care for weight concerns); hide-numbers mode automatic; the focus is growth, energy, sport fuelling and habits, never weight.
- **Pregnancy and breastfeeding:** no weight-loss goals or deficits. Key nutrients get raised targets: folate (600 µg DFE in pregnancy; folic acid 400 µg/day around conception for anyone who could become pregnant), iodine (200 µg), iron, choline, B12, DHA. Energy rises modestly by trimester (EFSA: about +70, +260, +500 kcal/day). **Food-safety hard rules**: no alcohol; caffeine ≤ 200 mg/day; no liver or liver products; no listeria-risk foods (unpasteurised dairy, cold smoked fish, leftovers not reheated until steaming); no raw or undercooked meat or fish; fish limited to low-mercury kinds. Plans and recipes respect these automatically.
- **Older adults (65+):** protein 1.0–1.2 g/kg/day (≥ 1.2 if active, 1.2–1.5 if ill), except in severe kidney disease where clinician targets win; vitamin D and calcium for bones; hydration watched more closely (thirst blunts with age; offer at least about 1.6 L of drinks a day for women and 2.0 L for men unless a condition limits fluid); appetite loss is flagged; extra care with interactions because of multiple medicines.

## Part 6. Privacy: **Accepted (2026-12-15)**
Health data is a special category under GDPR (Art. 9).
- **Explicit consent**, asked clearly before anything health-related is stored, with **separate switches** per kind of data (e.g. conditions and medicines, symptoms, test results, weight). Consent can be withdrawn at any time.
- **Synced to a server** (Firebase, see 0009) for backup and multiple devices, **hosted in the EU**.
- **The server can read the data** (no end-to-end encryption): Daniel's choice, so that heavier processing (e.g. a language model over a person's logs, see 0005) can run on the server. Data is **encrypted in transit (TLS) and at rest** (Firestore's default encryption). Each user can reach only their own data (security rules).
- **One-tap deletion** of everything, on the device and on the server, and **export** of all your data in a readable format.
- Data minimisation: only what a feature needs is collected; optional profile depth stays optional.
- *Consequence:* Google acts as a data processor, under the Firebase data processing terms. Any server-side model use must also be EU-compliant; decided in 0005.

## Part 7. When rules clash: **Accepted (2026-12-15)**
**Order, strongest first:**
1. Safety and red flags (part 2), eating-disorder protection (part 4), vulnerable-group hard rules (part 5)
2. Targets set by the person's clinician (e.g. a CKD protein limit, a fluid restriction, insulin plans)
3. Medical conditions and medicines (part 3)
4. Life stage (age, pregnancy, breastfeeding)
5. Goals (longevity, endurance, strength, body composition, everyday health)
6. Preferences (likes, dislikes, budget, cooking time)

Examples: muscle-gain goal + a doctor's CKD protein limit → the doctor's limit wins. Loves grapefruit + a statin it affects → the medicine rule wins over the preference.

**No ambiguity ships:** if two rules at the same level contradict each other for the same person and neither says which wins, the automatic check fails when a new version is built, and that version is not produced until the rules are fixed (see 0004). People never see conflicting advice.

## Open question carried to 0005 (engine)
Whether any part of Nouri's advice uses a language model at run time, or everything comes from the rule engine. Red flags (part 2) are rule-based either way.

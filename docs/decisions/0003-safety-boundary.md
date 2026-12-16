# 0003. Safety and regulation boundary

- **Status:** Accepted (2026-12-15): all seven parts
- **Depends on:** 0002, research/areas/09-behaviour-safety-regulation.md (to check these parts against when it lands)
- **Audit corrections (2026-12-16):** facts corrected and premises added from research/decision-audit/scope-safety.md and storage-sync.md (part 6); log in research/decision-audit/applied.md. The seven parts stand as accepted.
- **Pending items resolved (2026-12-16):** the Romanian SCOFF wording (4.1) and the proposed 2–4 week skip of the rapid-loss alert (4.4) were decided from the evidence at Daniel's request. The SCOFF is used as an unvalidated gate in Romanian; the alert runs from week 1 with no skip.
- **Safety additions (added 2026-12-16 from 0015, accepted by Daniel):** "Accept all three" (2026-12-16). Every proposal in research/behaviour/conditions/README.md §5 (as fixed by its Review section) is added as one change: mental-health, lithium, alcohol and signs-of-a-high red flags (part 2.1); the helpline rule (part 2.2); the rules that hold for any condition approach (part 2.3); a level-1 check-in after gastric bypass (part 2.1); three new triggers for the 4.4 check-in (part 4.4); one ARFID question (part 4.1). Each only adds a trigger or a rule; nothing existing was removed or loosened. The seven parts stand as accepted.

## What we are deciding
How Nouri behaves around health risk. Daniel wants the highest quality of advice, so each safety element is argued for and against and kept only if it earns its place (2026-12-15).

## Part 1. Stance on diagnosis: **Accepted (2026-12-15)**
**Decision:** Nouri goes "all in" for the private build. From a person's symptoms, logs and profile, it may name **possible causes** (a differential), stating plainly that it cannot examine or test. It always names **the tests or examination that would confirm or rule each one out** (e.g. "this pattern can come from iron deficiency; confirming it needs ferritin and a full blood count"), and says when to see a doctor. Once a result is entered (e.g. ferritin), Nouri tailors the nutrition to it.
- Serious possibilities always come with "see a doctor", never only a test suggestion.
- Nouri never claims a confirmed diagnosis, and never changes or stops medicines or doses.
- **Why:** Daniel sees pointing to a possible cause plus "get tested / see a doctor" as a benefit, not a grey area. A private, unpublished app is not placed on the market, so EU device rules don't apply to it.
- **If Nouri is ever published:** symptom-based suggestions of possible conditions make software a medical device under EU MDR 2017/745. Its software rule (Rule 11) puts software that informs diagnosis decisions in class IIa or higher, which needs a notified body, clinical evidence and a quality system. Before any public release, this feature must be switched off or certified. Diet-based statements ("your logged meals are low in iron compared with the recommended intake") remain ordinary nutrition information. *To be checked against research area 09.* The Rule 11 reform (COM(2025) 1023) is still a proposal (search, Oct 2026): re-check before publication.
- *Evidence noted 2026-12-16:* symptom checkers name the right primary diagnosis in only 19–37.9% of cases (Wallace 2022, PMID 35977992; Riboli-Sasco 2023, PMID 37266983; abstracts opened). Possible causes are therefore uncertain by nature, which is why the tests and "see a doctor" always come with them.

## Part 2. Urgency levels and red flags: **Accepted (2026-12-15)**
**Decision:** one scale for anything symptom-related, where the most urgent level that applies always wins and is the only answer shown:
0. **Nutrition tweak**: food and habit advice.
1. **Ask your doctor about a test**: possible cause plus the test that confirms it.
2. **See a doctor soon**: no self-management advice beyond basics.
3. **Emergency: call 112 now**: a **hard stop**. Nothing else is shown (no food tips).
- Level 3 (and the level 2 red flags) is checked **first**, by **fixed, explicit rules** in the knowledge files (0004), never by a model's judgement. It **cannot be switched off**.
- Red-flag lists come from the research (area 05) and clinical guidelines, each with its source. Chest pain is still "general clinical consensus, not separately cited": it needs a guideline source before release. 112 is Romania's only national emergency number (European Commission list and ANCOM, search summaries; secondary).
- How fixed rules read free Romanian and English text (diacritics, negation, slang, typos) was never researched; the mechanism is set in 0005 part 1 (2026-12-16).

### 2.1 Mental-health, medicine and alcohol red flags (added 2026-12-16 from 0015, accepted by Daniel)
Fixed rules, checked first like every red flag above; they cannot be switched off and key on **symptoms, answers, medicines and age, never on a condition approach** (0015). Sources: research/behaviour/conditions/README.md §5, mood-anxiety.md "Safety", addiction.md §3.

| Level | Trigger | What Nouri does | Source and grade |
|---|---|---|---|
| **3 (112)** | Says they plan or intend to end their life or harm themselves now; has taken an overdose | Hard stop: "Please call 112 now." Nothing else shown | mood-anxiety.md "Safety"; asking is safe, DeCou 2018 [M31] (B); level C |
| **3 (112)** | Takes lithium and has confusion, unsteady walking or coarse tremor after vomiting or diarrhoea | Hard stop, as above | mood-anxiety.md; area 06 [28, 29] (C) |
| **3 (112)** | Confusion, seizure, hallucinations or severe shaking after stopping or cutting down heavy drinking; confusion with unsteady walking or eye problems in someone who drinks heavily (Wernicke-type signs) | Hard stop, as above | addiction.md §3 [X14]–[X16] (C) |
| **2** | Thoughts of death or of not wanting to be here, without a plan; self-harm mentioned; PHQ-2 ≥ 3 twice in a row; rapid weight gain on an antipsychotic; if the full PHQ-9 is ever used, item 9 positive whatever the total | Pause all goals, reminders and win-back messages; kind message; crisis line (once verified, 2.2); "talk to your GP or psychiatrist this week" | mood-anxiety.md "Safety", F6; PHQ-2 accuracy [M10] (A); levels C |
| **2** | Signs of a high (several days of little sleep with lots of energy, racing thoughts), **for everyone**, whether or not bipolar disorder is reported | As above | mood-anxiety.md F11; conditions/README.md [N12] (C). Fixed-rule matching will miss many; accepted, the person's own plan and doctor stay the main safeguard |
| **2** | Morning drinking; drinking to stop shaking; failed attempts to cut down; wants to stop after daily heavy drinking ("Stopping suddenly after heavy daily drinking can be dangerous. A doctor can help you do it safely."); positive AUDIT-C with a stated wish to stop | See a doctor soon | addiction.md §3 [X14] (C) |
| **1** | PHQ-2 or GAD-2 ≥ 3 once; "I've felt low for weeks"; appetite or weight changed on a psychiatric medicine | Gentle "talk to your GP" | mood-anxiety.md F6; [M10] (A), [M11] (B); level C |
| **1** | Past gastric bypass plus rising drinks | Gentle check-in: "talk to your surgical team or GP" | addiction.md [X33], [X34] (C) |

- Romanian PHQ-2, GAD-2 and AUDIT-C have no validated versions; they are used as unvalidated gates, marked as such, with the original wording available, as for the SCOFF (part 4.1). Screen answers are gates, never scores shown to the person.
- Nouri never counsels a crisis and builds no in-app safety plan; it says that a GP or crisis line can help make one (mood-anxiety.md, [M8], [M9], [M14]).

### 2.2 Helpline numbers (added 2026-12-16 from 0015, accepted by Daniel)
- **Only 112 ships** until a person has phoned each Romanian helpline or service (crisis line, alcohol, eating disorders, quit-smoking) and confirmed its number and hours. 9% of depression apps gave a wrong helpline number (design/05 A6.2); the numbers in research area 11 section M come from search summaries only, and the TelVerde Antisuicid hours conflict.
- **Who:** Daniel, or a Romanian speaker he names, **before wave 1 of 0015 ships**. The date of the call, the number and the hours are recorded in `knowledge/` with each line. **Re-checked every year**; a line whose check is more than a year old is withdrawn until re-checked, leaving 112.

### 2.3 Rules that hold for any condition approach (added 2026-12-16 from 0015, accepted by Daniel)
- The eating-disorder gate (part 4) overrides every approach.
- No approach masks restriction: "safe foods", "low period", "lighter day on your medicine" and "appetite changed" never change the 4.4 alerts, the 4.2 floors or the weight-loss red flag.
- Suggestions (part 1) never replace red flags: hopelessness or self-harm words go to the red flags first.
- Silence is not a signal: missing logs never trigger a mental-health message on their own (behaviour/gaps P2, S4).
- "Don't suggest this again" and the 90-day limit on suggestions (0015) apply to level 1 only; level 2 and 3 messages cannot be silenced.
- **No approach ships before the safety rule it depends on** (0015 decision 6).
- No approach may be used to raise engagement (behaviour/05 S8; AI Act Art. 5).

## Part 3. Medicines: **Accepted (2026-12-15)**
**Decision:**
- **Hard line:** Nouri never starts, stops, changes or doses a medicine, and never suggests doing so.
- **Interactions are flagged:** when a person's medicines (identified by active ingredient, INN/ATC, see 0007) interact with a food, drink or supplement, Nouri shows the interaction, what it does, and the practical food rule. For clinically significant ones it adds "check with your doctor or pharmacist".
- **Food and timing tips are allowed**, because they are food guidance, not medical instructions. Examples: take levothyroxine on an empty stomach, apart from coffee, calcium, iron and soy; keep vitamin K intake *consistent* (not avoided) on warfarin or acenocoumarol; avoid grapefruit with the statins it affects. Exact timings and lists come from the knowledge files, each sourced from product information (SmPC) or the research (area 06).
- Nouri's meal plans and recipe suggestions respect these rules automatically (e.g. no grapefruit in a plan for someone on simvastatin, no high-tyramine foods on an MAO inhibitor).
- Supplements are checked against medicines in the same way.

## Part 4. Eating-disorder protection: **Accepted (2026-12-15)**, all four elements
Numbers below come from the research drafts (areas 03 and 09, still being fact-checked). They go into the knowledge files with their sources.
1. **Screening at sign-up**, before any calorie, macro or weight-loss feature: SCOFF (5 yes/no questions; 2 or more "yes" is positive; pooled sensitivity about 84–86% and specificity about 80–83% in adults; weaker in men and in binge-eating disorder), or ESP (4 questions). A positive screen **does not block the app**. It turns off weight-loss goals and calorie targets and gently suggests a GP or eating-disorder service. **A positive SCOFF screen forces numbers off, as do being under 18 and an eating-disorder history; the user cannot turn them back on while any of these applies** (same wording in 0002 Q3). A negative screen is never treated as full reassurance (SCOFF authors' 2024 review, PMC11039549), least of all in men or with binge eating. Repeat the screen every 3 months while numbers are on (a Nouri choice; the SCOFF is not validated for future risk). **Wording** (Daniel, 2026-12-15: changing validated questions changes their accuracy; corrected 2026-12-16): **in English, the SCOFF exactly as published** (Morgan et al., BMJ 1999), with the stone item shown as **"about 6.35 kg (one stone)"**. **No validated Romanian SCOFF exists** (none found on PubMed; the authors require back-translation and validation for any translation; a 2026 Romanian study used an unvalidated version with Cronbach's α 0.618, PMC13298476). The Romanian version is a careful translation **marked unvalidated** (audit fix G). In both languages the result is **used only as a gate** for these protections, never shown to the user as a result or a diagnosis.
   - **Decided 2026-12-16 from the evidence, at Daniel's request** (this replaces the "needs Daniel's confirmation" marker): use the SCOFF in both languages, **scored exactly as published** (5 items, 2 or more "yes" is positive, taken as a whole); **the cut-off is not changed for Romanian**. The Romanian text is made by forward translation (one bilingual person), blind back-translation (a second person) and reconciliation against the English; both translators are recorded in `knowledge/`. This meets the "back-translation or another appropriate method" half of the SCOFF authors' criteria; the validation half stays unmet, hence the "unvalidated" label. The same protections apply in both languages: a positive screen forces numbers off; a negative screen is never reassurance; the eating-disorder history question and the binge-eating screen for weight goals are always asked; the 4.4 alerts and the 3-month and trigger re-screens stay on.
   - **Default and user control:** the screen runs in the app's language. The user may answer the English original instead (with "about 6.35 kg (one stone)"), or decline the screen. Declining keeps calorie, deficit and weight-loss features off, blocks nothing else and asks for no reason; the screen can be taken later from settings (design/02 Z11).
   - **Evidence:** SCOFF accuracy in adults (A for test accuracy; the gate itself C). PubMed re-searched 2026-12-16 ("SCOFF AND Romania"): no validated Romanian SCOFF; Molnar 2026 (PMID 42346282) used it unvalidated. Romanian EAT-26 had suboptimal fit (Ispas 2025, PMID 40292492); EDE-Q has been used in Romania without a reported validation. A 26- or 28-item instrument would break the ~90-second onboarding target (behaviour/01 S11). The reported alpha of 0.618 could not be confirmed in the abstract, and alpha does not measure sensitivity, so the Romanian version's sensitivity is **unknown**, not known to be lower.
   - **ARFID question (added 2026-12-16 from 0015, accepted by Daniel):** one plain question about avoiding or restricting food for reasons other than weight or shape (for example fear of choking, texture, little interest in food), asked with the screen, because the SCOFF misses ARFID. A "yes" with falling intake or weight leads to the 4.4 check-in. No validated single item exists (other-and-model.md Q2; grade C); like the SCOFF it is a gate, never shown as a result.
   - **Revisit when:** a validated brief Romanian eating-disorder screener is published (search PubMed again before any release beyond the private build); any user who screened negative later shows eating-disorder signals through the alerts; Nouri goes beyond the private group (then confirm the SCOFF reuse terms). For the private build, reuse needs no permission. *Before any publication, confirm the reuse terms (SCOFF: Morgan et al., BMJ 1999) and look for a validated Romanian ED screener (EAT-26 has been used in Romanian adolescents; validation not checked).*
2. **Calorie floors**: Nouri never plans below about 1,200 kcal/day (women) or 1,500 kcal/day (men) without medical supervision, whatever the goal. Very-low-calorie diets (<800 kcal/day) only under a doctor. *Sources (added 2026-12-16):* the floors are a Nouri choice (grade C). **NICE NG246 (2025)** treats 800–1,200 kcal/day as a "low-energy diet", to be used only within a multicomponent programme with long-term support, nutritionally complete and for no more than 12 weeks (secondary: search summaries, nice.org.uk blocked); this supports the 1,200 kcal floor better than the AHA/ACC/TOS 2013 guideline, whose 1,200–1,500 (women) and 1,500–1,800 (men) kcal/day are prescription ranges, not floors (verified, PMC5819889). **No deficit at all** for under-18s, pregnancy or breastfeeding, BMI < 18.5, a current or past eating disorder, or signs of low energy availability in athletes.
3. **Hide-numbers mode**: meals and days are described in words ("balanced", "a bit low in protein") with no calories. Users can turn it on permanently. **A positive SCOFF screen forces numbers off, as do being under 18 and an eating-disorder history; the user cannot turn them back on while any of these applies** (same wording in 0002 Q3). *(The earlier sub-question, "numbers off by default for everyone?", was answered in 0002 Q3: chosen at onboarding.)*
4. **Rapid-loss and behaviour alerts**: Nouri watches the weight trend and logs. If weight falls faster than about 1% of body weight per week over a sustained period (**sustained = the smoothed trend over 3 weeks**, research area 03 Rule 10; **the first 2–4 weeks of a new deficit are skipped**, because early loss is mostly water and glycogen and would otherwise trigger the alert for many people on a normal plan; proposed 2026-12-16 by the audit's "missed options", scope-safety.md fix 6; **not adopted**, see below), or it sees very low intake, fasting streaks beyond the user's stated religious or planned pattern, or compensatory exercise, it pauses deficit advice, hides numbers and checks in kindly, with support resources and a GP suggestion.
   - **Decided 2026-12-16 from the evidence, at Daniel's request** (this replaces the "needs Daniel's confirmation" marker on the 2–4 week skip): **the alert runs from week 1, with no blind period.** The trigger stays: the smoothed trend over a rolling 3-week window falls faster than about 1% of body weight per week, checked weekly, so the earliest it can fire is about day 21. That window still includes the week 1–2 water and glycogen loss (area 03 Rule 13), so early alerts in heavier people on a normal plan are expected, not rare (for example 120 kg, −3 kg in week 1 then −1 kg a week averages about 1.4%/week). The intake, fasting and compensatory-exercise triggers run from day 1. The alert also runs in numbers-off mode for people who log weight (design/02 Z6).
   - **When it fires:** deficit advice pauses and numbers hide, as above. The kind check-in (#51) opens; in the first 6 weeks of a new deficit it says plainly that early loss is often water. It asks engine-owned questions (eating enough, skipping meals, dizzy or unwell, exercising to make up for food) and runs a SCOFF re-screen (area 09: on any red-flag trigger). Advice and numbers come back with one tap only if every answer is reassuring, the re-screen is negative and no forced-off condition applies. The alert then re-arms after 2 weeks and judges only weigh-ins logged after the check-in, so it does not fire again on the same early water loss. Any concerning answer keeps the pause and the GP or support suggestion. The >1.5 kg/week any-time flag stays with the GLP-1 rules (0007, area 03 Rule 21).
   - **More triggers for the check-in (added 2026-12-16 from 0015, accepted by Daniel):** each opens the same check-in as above, from day 1. (a) A stimulant taken not as prescribed, or for appetite or weight: the check-in and a SCOFF re-screen (adhd.md §1.9 [H29]–[H31]; C). (b) "Skip food to save calories for drinks" or skipping a meal before drinking (addiction.md [X19]; C). (c) A narrowing food range with falling intake or weight: the check-in first, before any other advice (other-and-model.md B2 [O4]; C).
   - **User control:** the user can make it stricter (for example 0.7%/week, area 03 R8, or a shorter window), but cannot loosen it or switch it off alone. A clinician-set rate overrides it and is shown as "set by your clinician" (Daniel's answer F, part 7, level 1b protective default).
   - **Evidence:** area 03 Rule 10 uses 3 consecutive weeks with no skip; dieting onset is a risk window (area 09 R16); a resettable blind period could be gamed. Early loss is mostly water (Rule 13, B; CALERIE energy figures at weeks 4–6, area 03 [7], support the 6-week wording window). Self-blame after a lapse goes with worse outcomes (r = −0.36) and self-compassion helps (g = 0.58) (behaviour/04, README item 3; B), hence a kind, reversible check-in rather than a silent hide or a skip; autonomy support (behaviour/05 S1) is why resuming is one tap. The 1%/week threshold is an app choice (C), untested in people with obesity.
   - **Revisit when:** more than 1 in 3 people starting a deficit get an early alert that their check-in clears (then consider a higher early threshold, never a blind skip); any missed case is found (a disordered-eating signal that surfaced elsewhere first); a validation of rate-of-loss alerts in people with obesity is published.

## Part 5. Vulnerable groups: **Accepted (2026-12-15)**
Numbers come from the research draft for area 04 (being fact-checked) and go into the knowledge files with sources.
- **Under-18s:** no calorie deficit (point to paediatric care for weight concerns); hide-numbers mode automatic; the focus is growth, energy, sport fuelling and habits, never weight.
- **Pregnancy and breastfeeding:** no weight-loss goals or deficits. Key nutrients get raised targets: folate (600 µg DFE in pregnancy; folic acid 400 µg/day around conception for anyone who could become pregnant), iodine (200 µg), iron, choline, B12, DHA. Energy rises modestly by trimester (EFSA: about +70, +260, +500 kcal/day). **Food-safety hard rules**: no alcohol; caffeine ≤ 200 mg/day; no liver or liver products; no listeria-risk foods (unpasteurised dairy, cold smoked fish, leftovers not reheated until steaming); no raw or undercooked meat or fish; fish limited to low-mercury kinds. Plans and recipes respect these automatically. *Gaps (2026-12-16):* the low-mercury species list is unsourced (EFSA names shark, swordfish, bigeye and bluefin tuna; Romanian national advice from ANSVSA not found) and must be sourced before the rule ships; national folic-acid timing advice for Romania is unresearched.
- **Older adults (65+):** protein 1.0–1.2 g/kg/day (≥ 1.2 if active, 1.2–1.5 if ill), except in severe kidney disease where clinician targets win; vitamin D and calcium for bones; hydration watched more closely (thirst blunts with age; offer at least about 1.6 L of drinks a day for women and 2.0 L for men unless a condition limits fluid; source: ESPEN guideline, grade B, via Beck 2021, not an EFSA derivation); appetite loss is flagged; extra care with interactions because of multiple medicines.

## Part 6. Privacy: **Accepted (2026-12-15)**
Health data is a special category under GDPR (Art. 9).
- **Explicit consent**, asked clearly before anything health-related is stored, with **separate switches** per kind of data (e.g. conditions and medicines, symptoms, test results, weight). Consent can be withdrawn at any time.
- **Synced to a server** (Firebase, see 0009) **for sync between devices**. **Health data is stored in the EU** (Cloud Firestore in an EU location); **sign-in data is processed in the US**: "Firebase Authentication processes data exclusively in the United States" (email, password hash, IP address, user agent), under the EU–US Data Privacy Framework (firebase.google.com/support/privacy, opened 2026-12-16). No health data goes into sign-in fields. **The Spark plan has no server-side backups**, so the user's export file is the backup. *(Corrected 2026-12-16: was "for backup ... hosted in the EU".)*
- **The server can read the data** (no end-to-end encryption): Daniel's choice, to keep heavier processing (e.g. a language model over a person's logs, see 0005) possible on a server. *Fact (2026-12-16):* on Spark nothing runs server-side today (no Cloud Functions, no Cloud Run), so any future server that reads user data needs its own decision. Data is **encrypted in transit (TLS) and at rest** (Firestore's default encryption, Google-managed keys). Each user can reach only their own data (security rules); the project owner can technically read synced data in the console.
- **One-tap deletion** of everything, on the device and on the server, and **export** of all your data in a readable format. Google removes deleted sign-in data from its backups within 180 days (firebase.google.com/support/privacy), so the deletion text must not promise instant erasure everywhere.
- Data minimisation: only what a feature needs is collected; optional profile depth stays optional.
- *Consequence:* Google acts as a data processor. For Firestore, Authentication and App Check the terms are the **Google Cloud Platform Terms and the Cloud Data Processing Addendum**; the Firebase Data Processing and Security Terms cover Hosting and Cloud Messaging (firebase.google.com/terms, opened 2026-12-16; corrected from "the Firebase data processing terms"). Any server-side model use must also be EU-compliant; decided in 0005. *Fact:* the Gemini Developer API through Firebase AI Logic has no location choice ("always global").
- *Audit question D (Firestore location) was answered on 2026-12-16: `europe-central2` (Warsaw), see 0009. It can never change.*

## Part 7. When rules clash: **Accepted (2026-12-15)**
**Order, strongest first:**
1. Safety and red flags (part 2), eating-disorder protection (part 4), vulnerable-group hard rules (part 5)
2. Targets set by the person's clinician (e.g. a CKD protein limit, a fluid restriction, insulin plans)
3. Medical conditions and medicines (part 3)
4. Life stage (age, pregnancy, breastfeeding)
5. Goals (longevity, endurance, strength, body composition, everyday health)
6. Preferences (likes, dislikes, budget, cooking time)

Examples: muscle-gain goal + a doctor's CKD protein limit → the doctor's limit wins. Loves grapefruit + a statin it affects → the medicine rule wins over the preference.

- **Answered by Daniel 2026-12-16 (audit fix F, research/decision-audit/README.md §5):** a clinician-set value **overrides the protective defaults** (calorie floors, numbers off, no deficit) and is shown as "set by your clinician". Red flags, food-safety rules and "never change medicines" stay **absolute**. So level 1 above splits into 1a absolute rules (part 2 red flags, part 5 food-safety hard rules, part 3 hard line) and 1b protective defaults (part 4 floors and numbers off, part 5 no-deficit rules), which a clinician-set value at level 2 overrides. *The list above is kept as accepted on 2026-12-15; this answer refines it.* This also resolves the clash with part 4.2's "without medical supervision".
- **Still open after audit (2026-12-16):** how limits from several rules combine (audit proposes: intersect all limits, use the order only when they can't all be met; knowledge-engine.md 0004 fix 2).

**No ambiguity ships:** if two rules at the same level contradict each other for the same person and neither says which wins, the automatic check fails when a new version is built, and that version is not produced until the rules are fixed (see 0004). People never see conflicting advice.

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/scope-safety.md (S1–S33) and storage-sync.md (Q1–Q10).

| Premise | Source | Status |
|---|---|---|
| Symptom-based suggestion of possible conditions makes software a medical device; Rule 11 puts it in class IIa or higher | MDCG 2019-11 Rev.1 (opened, p-efsa-eu-law) | verified (MDR text on EUR-Lex not opened) |
| Diet-based statements stay ordinary nutrition information | 0003 interpretation; MDCG has no diet example | secondary (grade C) |
| A private, unpublished app is not placed on the market | MDR Art. 2(27) restatement | secondary |
| Possible-cause lists are useful with "see a doctor" | Wallace 2022 (PMID 35977992), Riboli-Sasco 2023 (PMID 37266983): diagnostic accuracy 19–37.9% | verified (abstracts): accuracy is low |
| Red-flag lists are sourced | research area 05, README §6.1 | secondary/verified; chest pain unsourced |
| 112 is the emergency number in Romania | European Commission 112 list; ANCOM (search summaries) | secondary |
| Rule-based red flags work on free RO/EN text | none | unresearched (see 0005) |
| SCOFF: ≥2 of 5 positive; sensitivity about 84–86%, specificity about 80–83% in adults | research area 09 [51–54], USPSTF review (abstracts) | verified |
| A validated Romanian SCOFF exists | PubMed searches (re-run 2026-12-16: Molnar 2026, PMID 42346282, unvalidated use only); PMC11039549 | secondary (searched; none found). Romanian SCOFF used as an unvalidated gate, decided 2026-12-16 |
| SCOFF repeat every 3 months | none | app choice (unresearched) |
| Calorie floors 1,200/1,500 kcal | AHA/ACC/TOS 2013 (PMC5819889, opened); NICE NG246 (search) | ranges verified; NICE secondary; floors are an app choice |
| VLCD < 800 kcal only under a doctor | AHA 2013 (opened); NICE NG246 | verified |
| No deficit for under-18s, pregnancy, BMI < 18.5, eating disorder, low energy availability | research areas 03, 09 | secondary (grade C) |
| Rapid-loss alert at > ~1%/week sustained | area 03 Rule 10 (athlete evidence) | app choice; untested in people with obesity. Runs from week 1, no skip (decided 2026-12-16) |
| Pregnancy targets: folate 600 µg DFE, iodine 200 µg, energy +70/+260/+500 kcal | EFSA 2017 DRV summary | verified |
| Folic acid 400 µg/day around conception | Cochrane (area 04 [47]), WHO | verified (effect); Romanian timing advice unresearched |
| Caffeine ≤ 200 mg/day in pregnancy | EFSA topic page | verified |
| Low-mercury fish list | EFSA/Commission pages (search) | unresearched (species list, Romanian advice) |
| Older adults: protein 1.0–1.2 / ≥ 1.2 / 1.2–1.5 g/kg | PROT-AGE, PMID 23867520 (abstract) | verified |
| Older adults: ≥ 1.6 L (women) / 2.0 L (men) of drinks | ESPEN via Beck 2021 | secondary |
| GDPR Art. 9 explicit consent | research area 09; EUR-Lex not opened | secondary |
| Health data in the EU; sign-in data in the US | firebase.google.com/support/privacy; /docs/firestore/locations | verified |
| The server is a backup | firebase.google.com/docs/firestore/quotas (no backups/PITR on Spark) | verified false: export file is the backup |
| Server-side processing is available | firebase pricing-plans (no Functions or Cloud Run on Spark) | verified false today |
| Google is a processor under GCP Terms + Cloud DPA | firebase.google.com/terms; cloud.google.com/terms/data-processing-addendum | verified |
| Romanian eating-disorder helplines | research area 11 section M (search) | unresearched (a person must call them) |
| Asking about suicidal thoughts does not raise risk | DeCou 2018 [M31] (13 prospective studies; mood-anxiety.md) | verified (abstract; B) |
| PHQ-2 ≥ 3 and GAD-2 ≥ 3 are accurate enough as level-1 gates | Levis 2020 [M10], Plummer 2016 [M11] | verified (abstracts; A / B); Romanian versions unvalidated |
| Alcohol withdrawal and Wernicke signs need emergency care | [X14]–[X16] (addiction.md) | verified (abstracts; C) |
| Stimulant misuse for weight goes with disordered eating | [H29]–[H31] (adhd.md) | verified (abstracts; C) |
| Alcohol use rises after bariatric surgery | [X33], [X34] (addiction.md) | verified (abstracts; C) |
| The 2.1 levels and 4.4 triggers above catch the people they target | none | unresearched (app choices, C; fixed-rule matching of free text unresearched, see 0005) |
| Romanian crisis, alcohol and quit-smoking lines are correct | area 11 section M (search summaries) | unresearched: a person phones each before wave 1 (part 2.2) |

## Open question carried to 0005 (engine)
Whether any part of Nouri's advice uses a language model at run time, or everything comes from the rule engine. Red flags (part 2) are rule-based either way.

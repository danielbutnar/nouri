# Adapting Nouri to needs, not diagnoses: synthesis

For Daniel. Date: 16 December 2026. Plain English, short sentences.

**What this file is.** The short version of the four condition files in this folder: `adhd.md`, `mood-anxiety.md`, `addiction.md` and `other-and-model.md`. All four were read in full, including their Review sections. This file merges them into one model. It proposes how Nouri adapts to what a person *needs*, not to a diagnosis label. Decision record [0015](../../../docs/decisions/0015-adaptation-by-need.md) (Proposed) is drafted from it.

**Daniel's idea (2026-12-16).** Some conditions change how the app should behave, because the behaviour science differs (ADHD, depression, addiction to fast food or alcohol). No hard-coded categories. Ideally a needs-based adaptation.

**Method.** First, everything the existing files already say was listed (below). Then PubMed was searched only for gaps that block the model. Seven new sources were opened as PubMed abstracts (December 2026). No full texts were read. Legal points not opened at source are marked **unverified**. Only search terms went to PubMed. Nothing personal was sent anywhere.

**Grades** (as in `research/behaviour/README.md`): **A** = meta-analyses of RCTs. **B** = RCTs or strong, consistent studies. **C** = observational, lab, expert opinion, frameworks, or a Nouri design choice.

**How to read the citations.** "ADHD [H5]" = `adhd.md`, reference H5. "mood [M1]" = `mood-anxiety.md`. "addiction [X10]" = `addiction.md`. "model [O20]" = `other-and-model.md`. "05 S9" = `../05-motivation-coaching-ethics.md`, solution 9. "gaps S1" = `../gaps.md`. "0003 part 4" = decision 0003. New sources in this file are **[N1]–[N7]**.

---

## Already covered

These say most of what is needed. This file cites them and does not repeat their evidence.

| Topic | Where | What it already says |
|---|---|---|
| First adaptations for ADHD, depression, low income, students | 05 S9 | Lower load, bad-day mode, budget-first meals, exam-week mode. Grade C (derived, not trialled). |
| Populations: ADHD, depression, students, shift work, low income | gaps P5, S9 | ADHD: obesity OR 1.55, any eating disorder OR 3.82, binge-eating disorder OR 4.13 [G24], [G25]. Depression: RAINBOW RCT, behavioural activation SMD −0.74 [G15], [G16]. Shift work anchors [G21]–[G23]. |
| Binge-eating screen and BED pathway | gaps S1; 0003 part 4 | Screen weight-goal users; ADHD adds the screen. Positive → regular eating, no deficit. |
| Food-addiction framing | gaps [G54], "what does not work"; 03 | Overlaps with BED (OR 5.72). No "detox" or forbidden lists. |
| Bad days, mood check, activation micro-steps | gaps S6; 01 S8; 02 S10 | One state machine for bad days; monthly opt-in mood check. |
| Sleep and shift work | gaps S5 | Sleep loss +253 kcal/day (A); shift-relative anchors. |
| Behaviour change defaults | 0012 | 1 reminder a day by default, user 0–3; quiet hours; welcome-back days 3/7/14/30; no variable rewards; JITAIs off in version 1. |
| Safety boundary | 0003 parts 1–7 | Fixed-rule red flags; SCOFF gate; numbers forced off; calorie floors; 4.4 alerts; never touch medicines; GDPR Art. 9 consent switches; rule order. |
| Medicines and appetite | area 11 J1–J4, K1–K4, L1–L2; area 06 A15 | Stimulant meal anchors; antipsychotic weight; antidepressant weight; lithium rules. |
| Consent and regulation | area 09 R21, §3 | Explicit, granular, revocable consent; data minimisation; age of digital consent 16. |
| **ADHD in depth** | `adhd.md` | Delay discounting (B), time perception (B), stimulant appetite numbers (A/B), no ADHD diet trial exists, stimulant misuse for weight as an ED signal (C). Needs table §2. Reviewed: sound after fixes. |
| **Depression, anxiety, bipolar in depth** | `mood-anxiety.md` | Appetite goes both ways [M1]; movement treats depression (A); PHQ-2/GAD-2 accuracy (A/B); proposed mental-health red flags. Needs table "Needs, not labels". Reviewed: sound after fixes. |
| **Alcohol, smoking, food addiction in depth** | `addiction.md` | AUDIT-C (A/B); brief and digital advice work a little (A); reduction goals are valid [X10] (B); smoking-quit weight gain [X26] (B); bariatric surgery and alcohol (C). Needs table §2. Reviewed: sound with minor corrections. |
| **Other conditions and the first draft of the model** | `other-and-model.md` | Autism and ARFID, pain and fatigue, insomnia, cognitive decline. Evidence for needs over labels (B1). Three layers, need list, opt-in flow, GDPR (B2–B4). Reviewed: sound, with corrections. |

## New here

1. **One merged model.** The four files each built a need table. They overlap and sometimes disagree (expiry 7 vs 14 days; some needs "switched on" by patterns). This file merges them into **8 adaptation dimensions with 18 switches**, and settles the disagreements with one rule: Nouri may *offer* a need from a pattern, but only the person switches it on (section 4).
2. **Modular beats diagnosis-specific packages in one RCT** [N2]: a modular therapy that picks modules by the person's current problems beat both standard per-diagnosis manuals and usual care in referred youth. **B** (one RCT, clinician-delivered, children). This is the closest trial evidence for Daniel's idea. A secondary analysis found the same pattern in youth with severe irritability [N3] (C).
3. **Dimensions fit mental health better than categories** [N1]: the HiTOP model groups symptoms by how they occur together, to fix comorbidity, mixed-up diagnoses and unstable labels. **C** (conceptual review). It supports "dimensions, not boxes".
4. **Pain medicines and weight, partly answered** (open question 5 in `other-and-model.md`). Pregabalin: weight gain in 5.4–17.1% of patients, dose-related, in pooled RCT data [N4] (B); more weight gain than active comparators in a Cochrane review [N5] (A, epilepsy add-on); weight gain listed as a common adverse event over years of use [N6] (C). Methadone: BMI rose 2.2–5.4 units after at least a year [N7] (C). No source found for opioid painkillers in chronic pain. So the "my medicine affects my appetite or weight" need covers gabapentinoids and methadone too.
5. **Safety links in one place** (section 6): every proposed red flag from the four files, mapped to 0003 levels. None changes 0003 until Daniel accepts it.
6. **Data handling in one place** (section 7), and the few questions only Daniel can answer (section 9).

**Searched, nothing usable found (December 2026):** a meta-analysis of prospective memory in adult ADHD (the one hit was off-topic); trials comparing self-selected with system-assigned components in digital health; reviews of users' willingness to disclose conditions to health apps. These stay **unresearched**.

---

## 1. The answer in short

- Nouri adapts to **needs**, never to a diagnosis. A need is a plain-language switch such as "Keep it short" or "Numbers make me anxious". Each switch says exactly what it changes.
- **The person switches needs on.** A diagnosis the person mentions only *suggests* a bundle, shown pre-ticked but not active. Nouri may *offer* a need when it notices a pattern. It never switches one on or off silently, and it never infers a condition.
- **Safety never adapts downwards.** Red flags, the eating-disorder gate, calorie floors and the 4.4 alerts are triggered by symptoms, answers, medicines and age (0003), never by a need. A need can make Nouri more careful, never less.
- **Evidence.** The case for needs over labels is good (sections 2 and 3: A–B for the principle). The case for each *specific* feature change is weak: almost all are grade C design choices. No trial has tested a needs-based nutrition app. Nouri has to measure its own needs (section 8).

## 2. Why needs, not labels

| Finding | Source | Grade | Consequence |
|---|---|---|---|
| The same label needs opposite help. Depression: 45% eat less, 16% eat more. ADHD goes with binge *and* restrictive eating | mood [M1]; ADHD [H8] | C | A "depression mode" would be wrong for many people |
| Severity, a state, decided who needed guided help in depression, not the label | model [O19] | A | Needs must be able to come and go |
| One shared approach worked across anxiety and depression | model [O34] | A vs control | One shared tool set can serve many labels |
| A modular therapy, chosen by current problems, beat per-diagnosis manuals and usual care | [N2]; [N3] | B; C | The closest trial support for need modules over diagnosis packages |
| Dimensions handle comorbidity and unstable diagnoses better than categories | [N1] | C | Build dimensions, not boxes |
| Letting people choose: fewer drop-outs (OR 1.79), better outcomes (d 0.28) | model [O20] | A (psychotherapy) | Self-chosen adaptation is itself evidence-based |
| Lack of personalisation is an app barrier; feeling in control helps | model [O35] | C | Choice and visible control |
| Tailoring adds only a small effect (r = 0.074); LLM style-tailoring added nothing | 05 S6 [13]; 01 [76] | A; B | Keep the list short; each need must change something concrete |
| Self-report screens for autism or ADHD do poorly in real settings | model [O25], [O26] | C | Never screen for, or guess, a neurodevelopmental condition |
| Trait tests (impulsivity, executive function) predict outcomes weakly | model [O21], [O22] | C | Ask what helps; do not profile |

## 3. The model: three layers

1. **Safety (fixed, never weakened).** 0003 parts 2–5 and 7. Triggered by symptoms, answers, medicines (0007) and age. Proposed additions are in section 6.
2. **Needs (this file).** Switches the person controls. Anyone may turn any need on, with or without a condition.
3. **Preferences.** Tone, times, foods, cooking effort, language (05 S6; 0013).

**Where needs sit in 0003 part 7.** Needs never override levels 1–5 (safety, clinician targets, medical rules, life stage, goals). They change *how* Nouri asks, plans, reminds and talks. When two needs clash, the **more protective** one wins for anything about numbers, goals, food restriction or activity (model B2). Example: "Show me results now" plus "Numbers make me anxious" gives instant feedback in words, with no numbers.

## 4. The adaptation dimensions

Eight dimensions. The person sees them as eight short groups on one screen ("What would make Nouri easier for you?"). Each switch has one line on what it changes. Grades: the evidence for the *need*, then **C** for the feature change unless stated.

### D1. Mental load
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Keep it short** | trait | Lowest capture rung (02 S2); one question at a time; at most 3 choices; short chat messages | ADHD §2, 05 S9; cognitive load in fatigue and memory problems (model A2, A4). C |
| **Same as usual** (plan for me) | trait | Plans 1–3 days ahead; 3–5 repeating anchor meals; standing shopping list; "same as last week" default; a fallback "no energy, no plan" meal | ADHD §3 Planning; mood features table. C |

### D2. Energy and capacity
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Low energy today** | state | No new goals; smaller asks; no-cook defaults; ring "enough" = 3 of 7; reminders never above the person's default; one optional activation step (a short walk outside, never "to burn it off") | mood F3 (movement treats depression, A, low certainty); gaps S6. Feature changes C |
| **Pace, don't push** | trait | Nouri never raises activity targets on its own; rest days are normal; a person- or clinician-set gradual build-up is followed | model A2: [O11] favoured graded build-up, [O12] contested. A cautious design choice, C |

### D3. Time and cues
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Remind me by events, not hours** | trait | Reminders tied to an event or a fixed alarm the person chose ("after my morning dose", "when I get home"); never "in 2 hours"; one-tap actions; no repeats | ADHD [H5], [H6] (B, lab timing); 03 S2; gaps S5. Reminder design C |
| **Steady rhythm** | trait | Fixed meal and reminder times; no late prompts; no stretch goals; no fasting plans on lithium (area 06 A15) | mood [M26] (C); model [O13]. C |
| **Memory support** | trait | Few fixed reminders with a one-tap "done"; no reminder for a meal already logged; plain words | model [O17], [O18] (C) |

Quiet hours follow the person's sleep, for everyone (model A3; extends 0012).

### D4. Feedback timing
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Show me results now** | trait | Feedback right after each log, one line plus one icon; what the change gives *today* before any long-term "why"; "start today" shown before "start Monday" | ADHD [H1]–[H4] (B, lab money tasks). Feature change C |

### D5. Numbers, shame and reward pressure
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Numbers make me anxious** | trait | The 0003 part 4.3 hide-numbers mode, offered with this wording; weight as a 4-week trend only | mood features table; 0003 part 4.3. C |
| **Gentle with gaps** | on for everyone; a stronger version is a switch | Stronger version: no day counts anywhere; no review of "bad" days; streaks hidden, not just off; no badges; self-compassion lines first | 04 S3 (B for ED outcomes); mood F4 (A, low quality); addiction [X8] (C); 01 [64]. C |

### D6. Body signals and medicines
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Help me notice hunger** | trait | Optional one-tap hunger check at meal anchors, always paired with "when did you last eat?" | ADHD [H8] (C); [H23] shows felt hunger can stay normal on stimulants while intake falls (B, small) |
| **My appetite has changed** | state | Asks which way; never praises low intake; no deficit while appetite is low | mood [M1] (C) |
| **My medicine affects my appetite or weight** | while the medicine is in the list (0007) | Neutral explanation; meal anchors (stimulants: before the dose and at wear-off, area 11 J1); weight-neutral habits; "worth raising with your prescriber"; never a drug name or change | ADHD [H10]–[H12], [H21], [H22]; mood [M15]–[M19]; [N4]–[N7]. Drug effects A–C; the feature change C |

### D7. Food range
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Keep my safe foods** | trait | Plans built from the person's safe foods; texture and "no mixing" respected like allergies; eating only safe foods is never a lapse; nutrient gaps named, with "ask your doctor about a blood test" | model A1 [O1]–[O3] (C) |
| *Later:* **Help me widen my foods** | opt-in, only under "Keep my safe foods" | One tiny, person-chosen step a week; stop any time; points to a clinician for broad avoidance or low weight | model [O32], [O33] (C; the treatment is clinician-delivered) |

### D8. Drinking, smoking and hard-to-stop foods
These are goals as much as needs. They are always chosen by the person.
| Switch | Kind | What it changes | Evidence |
|---|---|---|---|
| **Help me drink less** | goal | Drink-free days or a weekly count the person picks; substitution and problem-solving first; one if-then plan for the most common drinking evening ("food before drinks"); counts, not alcohol calories | addiction [X4], [X5] (A), [X10] (B), [X12] (B/C) |
| **I don't drink** | goal | Alcohol never appears in recipes, plans, swaps or chat | addiction 04 [4]; person's choice |
| **I'm quitting smoking** | goal | 3 months with no new deficit by default and weight goals paused; weight as a trend with "some gain is common; your heart is better off either way"; prescriber prompt on clozapine or olanzapine (area 11 K4) | addiction [X26] (B), [X27] (A, low certainty), [X30] (C). The 3-month window is C |
| **Some foods are hard to stop** | trait | Binge-eating screen first. Positive: the BED pathway wins (gaps S1). Negative: regular-eating anchors, urge-surfing, distance from one trigger food the person picks. Never a forbidden list | addiction §1.8; gaps [G54]; 03. C |

In every D8 switch: no resetting "days clean" counters (a cumulative "drink-free days this month" if asked), no normative shaming, no words like "addict", "clean" or "relapse" about the person (addiction §3).

### Not a switch in version 1
**Help in tricky moments** (just-in-time coping prompts). 0012 keeps these off in version 1. Later an opt-in only, never while the eating-disorder gate applies.

### Size
That is 18 switches in 8 groups (17 in version 1 if "help me widen" waits). `other-and-model.md` proposed a ceiling of about 14. No study sets the right number. Small tailoring effects (05 S6) argue for fewer. Proposal: ship the 8 groups; inside each, show the switches only after the person opens the group. Which switches ship first is open question 1 for Daniel (section 9).

## 5. How a person opts in

**Rule: self-report or self-choice only. Never inferred silently.**

1. **The person picks.** In onboarding, after the safety gate and optional, and any time in settings: "What would make Nouri easier for you?" No condition is asked for (model B3).
2. **A stated condition suggests a bundle.** If the person says "I have ADHD" (or depression, autism, ME/CFS, chronic pain, insomnia, "I'm in recovery from alcohol", "I'm quitting smoking"), Nouri shows the suggested switches **pre-ticked but not yet on**. The person confirms each. The condition is stored only if the person ticks "remember my condition" (section 7).
3. **A pattern leads to an offer, never a switch.** Examples: 4 "rough day" taps in 14 days → "Want lighter days for a while?"; alcohol logged on 2 evenings in 14 → "Want a plan for evenings out?"; a stimulant added to the medicine list → "Want meal reminders around your dose?". The offer names the need, never a condition. Declining is remembered for 30 days. A "never suggest adaptations" switch turns offers off.
   - **This settles a disagreement between the files.** `mood-anxiety.md` lists patterns that "switch on" needs (self-critical words, sharp changes in logs, PHQ-2 ≥ 3). `addiction.md` offers a need after a positive AUDIT-C. Under this model all of them become **offers**. Evidence: preference accommodation and a sense of control (model [O20], [O24], [O35]); GDPR transparency (section 7).
4. **Seeing it.** A "How Nouri adapts to you" screen lists active switches and, for each, what it changes ("Because 'Keep it short' is on, you get one question at a time") (model [O24]).
5. **Changing it.** One tap off, any time. **State switches** ("Low energy today", "My appetite has changed") ask "Still want this?" after 7 days; with no answer they stay on 7 more days, then turn off with an in-app note. This merges the 7-day (model) and 14-day (mood) proposals and keeps the "never silently" rule. Both numbers are grade C. **Trait switches** get a quiet "Still useful?" every 3 months, with 0012's quarterly "re-choose your why". The medicine switch stays on while the medicine is listed.
6. **What patterns may never do.** Infer ADHD, autism, depression, dementia, an addiction or an eating disorder from logs, gaps or missed reminders (model B6; ADHD §4.1; addiction §4). Reported *symptoms* still get the normal 0003 part 1 answer (possible causes, tests, see a doctor). See question 4 in section 9.

## 6. Safety: links to 0003

Safety rules key on **symptoms, answers, medicines and age**, never on a need switch. The table collects every proposal from the four files. **All are proposals.** 0003 is unchanged until Daniel accepts them (question 2).

| Proposal | 0003 level or part | From | Grade |
|---|---|---|---|
| Mental-health red flags: plan or intent to self-harm, overdose → 112 (level 3); thoughts of death, self-harm mentioned, PHQ-2 ≥ 3 twice, signs of a high in someone who reports bipolar → level 2; PHQ-2 or GAD-2 ≥ 3 once → level 1 | part 2 | mood "Safety" | Asking is safe [M31] (B); screen accuracy [M10] (A); levels C |
| Lithium with confusion, unsteady walking or coarse tremor after vomiting or diarrhoea → 112 | part 2 | mood; area 06 | C |
| Alcohol: confusion, seizure, hallucinations or severe shaking after cutting down → 112; morning drinking, drinking to stop shaking, wanting to stop after daily heavy drinking → level 2 ("stopping suddenly can be dangerous") | part 2 | addiction §3 | [X14]–[X16] (C, reviews) |
| Stimulant taken not as prescribed, or to curb appetite or weight → treated like laxative misuse: the 4.4 check-in and SCOFF re-screen | part 4.4; area 09 signals | ADHD §1.9 | [H29]–[H31] (C) |
| "Skip food to save calories for drinks" → the 4.4 check-in | part 4.4 | addiction [X19] | C |
| Past gastric bypass plus rising drinks → gentle check-in, "talk to your surgical team or GP" | level 1 | addiction [X33], [X34] | C |
| Narrowing food range with falling intake or weight → the 4.4 check-in **first**, never a "keep my safe foods" offer | part 4.4 | model B2 | [O4] (C) |
| One plain question for food avoidance not about weight (ARFID), because SCOFF misses it | part 4.1 | model Q2 | No validated single item. C |
| Reported memory problems or choking when eating → level 2 | part 2 | model A4; area 05 [R41], [R24] | Already sourced |

**Rules that hold whatever needs are on** (from all four files):
- The eating-disorder gate overrides: no "help me widen", no trigger-food distance, no tricky-moment prompts, numbers stay forced off (0003 part 4).
- **No need masks restriction.** "Keep my safe foods", "My appetite has changed", "Low energy today" and the medicine switch never change the 4.4 alerts, the 4.2 floors or the GLIM weight-loss flag. Neutral "lighter day on your medicine" wording never replaces the 4.4 check-in (ADHD review; model review).
- **Offers never replace red flags.** Hopelessness or self-harm words go to the red flags first (model review).
- **Silence is not a signal.** Missing logs never trigger a mental-health message on their own (mood; gaps G4).
- Nouri never names, starts, stops or doses a medicine, including GLP-1 drugs for drinking or ADHD stimulants for weight (0003 part 3; ADHD §4; addiction §4).
- **Only 112 ships** until a person has called and confirmed each Romanian helpline (mood; area 11 section M).
- No need may be used to raise engagement, for example more prompts for ADHD to get more opens. That would exploit a disclosed vulnerability (05 S8; AI Act Art. 5).

## 7. Data protection

All from the four files and 0003 part 6, merged. Legal points not opened at source are **unverified**.
- **Need switches are health data.** "Low energy" or "keep my safe foods" can reveal health. The CJEU has held that data which indirectly reveal health fall under Art. 9 (C-184/20, 2022; **unverified**). So needs get their own consent switch, "How Nouri adapts", under 0003 part 6. Without that consent, Nouri runs with defaults and stores no needs.
- **Store needs, not diagnoses.** The condition is stored only if the person ticks "remember my condition" under the "conditions and medicines" switch. Medicines are stored anyway when entered (0007), because safety needs them.
- **Screen answers are gates.** SCOFF, the binge-eating screen, AUDIT-C, PHQ-2 and GAD-2 are used only to route. They are never shown as a score or a label (0003 part 4; addiction §2; mood F6).
- **Offers from patterns are profiling.** They are suggestions the person accepts, which should keep them outside GDPR Art. 22 (interpretation; **unverified**). Explain them in the privacy notice. Keep the "never suggest adaptations" switch.
- **Withdrawal is one tap.** Turning off "How Nouri adapts" deletes stored needs and any stored condition, after a plain warning of what changes (Art. 7(3); **unverified** wording). Export includes needs (0003 part 6).
- **Never in notifications.** No need, condition, mood, drink or medicine in lock-screen text (0012 §5).
- **The language model sees short tags only** ("keep_short", "gentle_gaps"), never the condition, unless the person chose to share it (0003 part 6; 0005).
- **Household (0014).** Needs are never visible to other household members or a buddy unless the person shares them. A carer acting for someone with fading capacity needs legal advice first (model Q8).

## 8. How Nouri will know it works

No trial tests any of this in a nutrition app. With about 5 users, Nouri can only see large effects (0012; Liao 2016). So track, per switch: still on after 30 days; switched off (and when); a 1–5 "this helps" rating at the quarterly check; offers made and declined. Any eating-disorder or compulsive-use flag in a user with a switch on triggers a review of that switch's rules. Wording and timing variants may be self-experiments (0012 Q9), never safety rules.

## 9. Questions only Daniel can answer

The evidence is silent on these, and each is a scope, legal or safety-policy choice. Everything else above is settled from the evidence as a grade C default.

1. **Which switches ship in the first version?** Proposal: all of D1–D7 plus "Help me drink less", "I don't drink" and "I'm quitting smoking"; "Some foods are hard to stop" waits for the binge-eating screen choice (gaps S1); "Help me widen my foods" and tricky-moment prompts wait. Scope is your call (0002).
2. **Accept the safety proposals in section 6 into 0003?** They change an accepted decision. Each is a fixed rule with its source.
3. **May Nouri store the condition itself** if the person asks, or only the switches? Storing only switches is safer; storing the condition lets bundles be suggested again later.
4. **Confirm the "no inference from behaviour logs" rule.** It is stricter than 0003 part 1, which allows possible causes from reported symptoms (model Q12).
5. **Romanian screens and helplines.** No validated Romanian AUDIT-C, PHQ-2 or GAD-2 was found; only a PHQ-9 in diabetes inpatients (mood [M33]). Use them as unvalidated gates like the SCOFF? And who calls the helplines to confirm them?
6. **Carer access** for memory problems: not without legal advice. Agree?

**Still unresearched (not for Daniel, for later research):** the NICE ME/CFS guideline (NG206) wording; opioid painkillers and weight in chronic pain; SSRI appetite course (area 11 L2); prospective memory in adult ADHD; Romanian standard drink size; whether literal, concrete chat suits autistic users; whether self-selected adaptation beats system-assigned adaptation in apps.

---

## Premises

| Premise | Source | Status |
|---|---|---|
| The same diagnosis can need opposite help | mood [M1]; ADHD [H8] | verified (abstracts, in sibling files) |
| Severity, not label, moderated benefit in depression | model [O19] | verified (abstract) |
| Modular, problem-led therapy beat per-diagnosis manuals and usual care | [N2] (abstract) | verified (one RCT, youth, clinician-delivered) |
| Dimensional models handle comorbidity and unstable diagnoses better | [N1] (abstract) | verified as a conceptual claim (C) |
| Accommodating preferences reduces drop-out | model [O20] | verified (psychotherapy, not apps) |
| Tailoring effects are small | 05 S6 [13]; 01 [76] | secondary (existing files) |
| Pregabalin causes dose-related weight gain | [N4], [N5], [N6] (abstracts) | verified (epilepsy trials; pain populations not separately checked) |
| Methadone raises BMI over a year or more | [N7] (abstract) | verified (4 observational studies) |
| Opioid painkillers change weight in chronic pain | none | unresearched |
| Self-selected adaptation beats system-assigned in apps | PubMed search, none found | unresearched |
| Pattern offers feel acceptable, not intrusive | none (03 S11 ethics note) | unresearched |
| 8 groups and 18 switches are the right size | none | unresearched (design choice, C) |
| 7 + 7 days for state switches | none | unresearched (design choice, C) |
| Each feature change in section 4 helps | none | unresearched (grade C design choices) |
| Need switches are Art. 9 data | CJEU C-184/20 | unverified (not opened) |
| Offers stay outside GDPR Art. 22 | interpretation | unverified |
| Safety proposals in section 6 | sibling files, each sourced there | proposals; 0003 unchanged |

## References (new in this file; PubMed abstracts opened December 2026, no full texts)

- [N1] Kotov R, et al. The Hierarchical Taxonomy of Psychopathology (HiTOP): a dimensional alternative to traditional nosologies. J Abnorm Psychol 2017;126(4):454–477. PMID 28333488. doi:10.1037/abn0000258. **C** (conceptual review).
- [N2] Weisz JR, et al. Testing standard and modular designs for psychotherapy treating depression, anxiety, and conduct problems in youth: a randomized effectiveness trial. Arch Gen Psychiatry 2012;69(3):274–282. PMID 22065252. doi:10.1001/archgenpsychiatry.2011.147. 174 youths aged 7–13, 84 clinicians; modular treatment gave steeper improvement than usual care and standard manuals, and fewer diagnoses than usual care; standard manuals did not differ from usual care. **B.**
- [N3] Evans SC, et al. Effects of standard and modular psychotherapies in the treatment of youth with severe irritability. J Consult Clin Psychol 2020;88(3):255–268. PMID 32068426. doi:10.1037/ccp0000456. Secondary analysis of the same trial (n = 81 with severe irritability): modular gave faster improvement, median effect size 0.60. **C.**
- [N4] Gil-Nagel A, et al. Add-on treatment with pregabalin for partial seizures: pooled data analysis of four randomised placebo-controlled trials. Seizure 2009;18(3):184–192. PMID 18951818. doi:10.1016/j.seizure.2008.09.004. Weight gain in 5.4–17.1% across dose groups, dose-related; led to withdrawal in 0.74%. **B.** (A correction was published; not opened.)
- [N5] Panebianco M, et al. Pregabalin add-on for drug-resistant focal epilepsy. Cochrane Database Syst Rev 2022;3:CD005612. PMID 35349176. doi:10.1002/14651858.CD005612.pub5. Weight gain significantly more common than with active comparators (no number in the abstract). **A** (11 RCTs; industry-funded).
- [N6] Uthman BM, et al. Long-term add-on pregabalin treatment in patients with partial-onset epilepsy: pooled analysis of open-label clinical trials. Epilepsia 2010;51(6):968–978. PMID 20345940. doi:10.1111/j.1528-1167.2010.02532.x. Weight gain among common adverse events over up to 8 years (n = 2,061). **C.**
- [N7] Manza P, et al. Sex differences in weight gain during medication-based treatment for opioid use disorder. Drug Alcohol Depend 2022;238:109575. PMID 35868182. doi:10.1016/j.drugalcdep.2022.109575. BMI +2.2 to +5.4 after at least a year of methadone (4 studies, n = 362); no clear change in 12 weeks of buprenorphine (n = 360). **C.**

Also opened but not used: Tzellos TG, et al. J Clin Pharm Ther 2010;35(6):639–656, PMID 21054455, doi:10.1111/j.1365-2710.2009.01144.x (gabapentinoids in fibromyalgia, 3 RCTs: weight gain among consistent adverse events, no size given; supports [N4] in a pain population, **C**); PMID 33359622 (off-topic hit for prospective memory).

**Not opened (unverified):** CJEU C-184/20; GDPR Art. 7(3) and Art. 22 text; NICE NG206.

**Status.** This synthesis has not had an independent review. The four source files have (see their Review sections).

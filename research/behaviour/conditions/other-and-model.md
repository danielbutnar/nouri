# Other conditions, and one model for adapting without diagnosis labels

For Daniel. Date: 16 December 2026. Plain English, short sentences.

**Scope.** Two parts.
1. **Other conditions, briefly:** autism and narrow eating (sensory food selectivity, ARFID); chronic pain and fatigue; insomnia and shift work; cognitive decline.
2. **The cross-cutting design question:** how Nouri adapts without hard-coded diagnosis categories. This covers tailoring evidence (JITAI, tailoring variables, trait or needs profiles), self-report versus diagnosis, consent and GDPR special-category data, and how users opt in, see and change what the app adapts.

**Sibling files.** `adhd.md` and `mood-anxiety.md` in this folder already built condition-specific need tables (ADHD file section 2, "A needs-based model"; mood file "Needs, not labels"). This file does not redo them. It merges them into one model (section B) and adds the needs those files did not cover.

**Method.** The existing files were read first and listed below. PubMed was then searched only for what was missing. Every new source was opened **as a PubMed abstract only** (December 2026). No full text was read. Legal points not opened at source are marked **unverified**. Nothing personal was sent to any outside service.

**Grades** (as in `research/behaviour/README.md`): **A** = meta-analyses of RCTs. **B** = RCTs or strong, consistent studies. **C** = observational, lab, qualitative, expert opinion or a Nouri design choice. New references are **[O1]–[O31]** (list at the end). Existing ones use the house style: "05 S9" = file 05, solution 9; "gaps [G18]"; "0003 part 6"; "ADHD [H5]" and "mood [M1]" = the sibling files' references.

---

## Already covered (do not redo)

| Topic | Where | What it already says |
|---|---|---|
| Adaptations for ADHD, depression, low income, students | 05 S9 | Usability, bad-day mode, budget-first meals, exam-week mode. Grade C (derived). |
| ADHD needs table and bundle | `conditions/adhd.md` §2–4 | "Keep it short", "show me results now", "remind me by events", "help me notice hunger", stimulant appetite, "plan for me", "gentle with gaps". Need toggles stored instead of the diagnosis (design suggestion, C). |
| Mood needs table | `conditions/mood-anxiety.md` "Needs, not labels" | Low energy, appetite changed, shame-sensitive, numbers make me anxious, medicine-linked weight change, steady rhythm, safety. Proposed mental-health red flags for 0003 part 2. |
| Sleep loss raises intake | gaps S5 [G18]–[G20] | Sleep restriction +253 kcal/day, hunger +13 mm (41 RCTs). **A** for short-term intake. |
| Shift work | gaps S5 [G21]–[G23], [G47]; 03 S2; 0012 quiet hours | Shift-relative meal anchors; quiet hours follow sleep; no TRE as a fix (very low certainty null); no extra prompts on short-sleep days. App design C. |
| Binge-eating screen, food addiction framing | gaps S1, P5, table "what not to do" [G54] | BED pathway; "food addiction / detox" framing not advised for people who binge (overlaps with BED, OR 5.72). |
| Tailoring in general | 01 S1 [49], [50]; 05 S6 [13]; 03 S10; area 09 R8 (Food4Me) | Computer-tailored interventions work (A); tailoring adds a **small** effect (r = 0.074); dynamic re-assessment beats one-off; diet-based personalisation beat generic advice, genes added nothing (B). |
| LLM tailoring | 01 [76] | LLM linguistic tailoring added no behaviour benefit over plain messages (RCT, n = 587 adolescents). **B.** |
| JITAI | 02 S7; 03 S11; 04 S6 [74], [85]–[87]; 0012 §2 | Mental-health JITAI g = 0.15 (best-controlled); diet JITAI evidence C; risk-window JITAIs **off** in version 1, later opt-in only. |
| Older adults | 0003 part 5; area 04 L14–L17 | Protein 1.0–1.2 g/kg; drinks ≥ 1.6/2.0 L; appetite loss flagged; **no restrictive diets** unless obese with problems (ESPEN, A). |
| Diet and dementia prevention | area 01 R29 | MIND observational benefit, RCT null. Never claim a food prevents dementia. |
| GDPR basics | 0003 part 6; area 09 R21, §3 | Health data = Art. 9 special category; explicit, granular, revocable consent with separate switches; data minimisation; Romania's age of digital consent 16. |
| Manipulation limits | 05 S8 | AI Act Art. 5 bans exploiting vulnerabilities due to age or disability; no variable rewards, no streak threats. |
| Preference for autonomy | 05 S1; 0012 point 7 | Autonomy-supportive coaching. **A** for motivation mediators, B for eating. |

## New here

1. **Autism and ARFID:** about 1 in 9 autistic people have ARFID, and 1 in 6 people with ARFID are autistic [O1]. ARFID is not about weight or shape, so the SCOFF gate is the wrong tool for it (inference). A popular ARFID screen flags **1 in 4** adults in the general population [O3], so screens overcall.
2. **Chronic pain:** weight loss eases osteoarthritis pain a little, but no more than exercise alone in knee OA, and pain relief did not track kilos lost [O9, O10]. Do not sell weight loss as a pain cure.
3. **Fatigue (ME/CFS):** pacing helps fatigue (g −0.52) [O11]; graded exercise evidence is contested and low certainty [O12]. Nouri must never push activity up for someone who reports crashes after effort.
4. **Insomnia:** the active parts of CBT-I are sleep restriction and stimulus control [O13]. These are clinician-delivered; Nouri should not run them. Sleep extension cut intake by about 270 kcal/day in short sleepers (RCT) [O15], so "more sleep" is a fair opt-in goal.
5. **Cognitive decline:** swallowing problems are very common in dementia (pooled 72%, very wide CI) [O16]. Electronic reminders help everyday functioning after brain injury (practice-guideline level) [O18]; dementia reminder tools need autonomy and personalisation [O17].
6. **Labels predict less than needs or states.** In depression, baseline *severity* decided who needed guided help, not the label [O19]. Executive function predicted weight loss only weakly [O21]. Self-reported food impulsivity did not predict bariatric outcome [O22].
7. **Self-report screens are much weaker in real settings.** The AQ-10 looked excellent in a research sample (sensitivity 0.88) [O25] but much worse in real referrals, with only about half of non-autistic people correctly identified [O26]. Self-diagnosis of ADHD and autism is rising [O27, O28]. So Nouri should not screen for neurodevelopmental conditions, and should not need to.
8. **Letting people choose works.** Accommodating preferences in therapy: fewer drop-outs (OR 1.79) and better outcomes (d = 0.28) (53 studies) [O20]. JITAIs did best with simple rules, user input and options matched to preferences [O23]. Explanations gave users a sense of control [O24].
9. **One model for all conditions** (section B): safety layer, a short list of plain-language needs, and preferences. Diagnoses only *suggest* needs.
10. **Consent and data rules for the model** (section B4), including the point that need flags are themselves health data.

---

# Part A. Other conditions (brief)

## A1. Autism, sensory food selectivity and ARFID

### Key findings
- **Overlap.** Autism prevalence in people with ARFID: 16.3% (95% CI 8.6–28.5). ARFID in autistic groups: 11.4% (2.9–35.8). 21 studies, n = 7,442 [O1]. **C** (meta-analysis of prevalence; wide CIs).
- **Children with ARFID:** anxiety 44%, autism 19%, ADHD 15%; nutritional deficiencies 32%; GI disorders 30% (84 studies; very low to low certainty) [O2]. **C.**
- **Adults, general population.** 26.0% screened positive on the Nine-Item ARFID Screen (NIAS) in a UK/US online survey (n = 4,002). Rates were higher in women and younger adults. Positive screens went with underweight, gut-brain disorders, low mood and poorer quality of life [O3]. **C.** This is a *screen* rate, not a diagnosis rate; it shows how easily a screen overcalls. The NIAS works the same in food-secure and food-insecure people [O30] (C).
- **Gut and allergy conditions.** ARFID-like eating in adults with IBD: 10–51%, depending on tool and cut-off [O7]. Disordered eating in adults with GI disorders: 13–55% [O8]. ED rates in food allergy vary from 0.8% to 63% [O31]. **C.** Many people with ARFID had a medical condition with pain or malaise before the avoidance started (cited as up to 81.5% in children) [O6].
- **Autism and anorexia.** People with anorexia score higher on autistic traits (g = 0.88); 29% scored above an autism cut-off [O4]. **C.**
- **Treatment.** ARFID treatment is repeated, gradual exposure to feared foods with clinical support [O6] (narrative). Low-intensity (self-help) interventions work for eating disorders in general, but evidence for ARFID specifically is missing [O5]. **C** for ARFID.
- **Gap in Nouri's gate (inference, C).** SCOFF asks about weight, shape and control. ARFID is avoidance *without* weight or shape concern. So a negative SCOFF says nothing about ARFID. No study of SCOFF in ARFID was found.

### What it means for Nouri
- A narrow range of "safe foods" is a **need**, not a problem to fix. The meal plan works *from* the person's safe foods. New foods are offered only if the person opts in to "help me widen my foods", one tiny step at a time, never as a goal Nouri sets.
- Sensory needs (texture, mixed foods, strong smells, foods touching) are **preferences** the planner respects, like allergies.
- Nutrient gaps are likely (32% in paediatric ARFID [O2]). Nouri may say which nutrients the current foods are low in and suggest a blood test via the doctor (0003 part 1). It must not push a supplement or a diet change that would shrink the safe-food list.
- Weight loss in someone with a narrow diet and low weight is a **safety** signal (0003 part 4.4), not progress.

## A2. Chronic pain and fatigue

### Key findings
- **Pain and weight loss.** In adults with overweight and chronic musculoskeletal pain (14 RCTs), interventions gave 4.9 kg more weight loss and 7.3/100 points less pain than control. **Pain relief did not track weight lost** (meta-regression slope not significant). Qualitative data: people want professionals to understand how pain limits weight control [O9]. **B/C.**
- In knee and hip OA, weight-loss programmes cut pain moderately (SMD −0.54, very low credibility) and disability a little versus minimal care. In knee OA, **weight loss plus exercise was no better than exercise alone** (SMD −0.13, not significant). Spinal pain: inconclusive [O10]. **A** (low-credibility trials).
- **Fatigue (ME/CFS).** Activity pacing reduced fatigue (g −0.52) and distress (g −0.37) versus usual care (14 RCTs) [O11]. **A** (small trials). The Cochrane review of exercise therapy found a probable short-term fatigue benefit, but its update was discontinued and harms are uncertain [O12]. **Contested.** The 2021 NICE guideline for ME/CFS advises against graded exercise therapy (**unverified**: not opened).
- Disordered eating is common in gut disorders and in IBD (above) [O7, O8], and pain can start food avoidance [O6]. **C.**

### What it means for Nouri
- Treat **energy** and **pain** as daily states that shrink capacity. Low-effort cooking (no-cook, batch, frozen, shop-ready) is the default on low days.
- Never frame weight loss as a pain cure [O9, O10]. If the person has OA and wants less pain, say that movement helps as much as weight loss, and both together are reasonable.
- Never raise activity targets for someone who reports crashes after effort. "Pace, don't push" is the rule. The rapid-loss and low-intake alerts (0003 part 4.4) stay.
- Pain medicines and weight (opioids, gabapentinoids) were not researched here (see open questions).

## A3. Insomnia and shift work

Shift work, sleep loss and intake are covered (gaps S5). New here:
- **CBT-I.** In a component network meta-analysis (80 studies, n = 15,351), **sleep restriction** (d −0.45 on insomnia severity) and **stimulus control** were the active parts. Psychoeducation, relaxation and cognitive therapy added no significant effect [O13]. **A** (no blinding; mostly self-report). CBT-I improves quality of life (SMD 0.47), digital about as well as face-to-face [O14]. **A** (high heterogeneity).
- **Sleep extension.** In adults with overweight who slept under 6.5 h, one tailored sleep-hygiene session added about 1.2 h of sleep and **cut energy intake by about 270 kcal/day** (measured by doubly labelled water), with weight loss, over 2 weeks (RCT, n = 80) [O15]. **B.**

### What it means for Nouri
- "Get more sleep" is a fair **opt-in** if-then goal for short sleepers ("If it's 23:00, then I put the phone in the kitchen"). It is one change at a time (03 S3).
- Nouri must **not** run sleep-restriction therapy. It is a clinician-guided method that deliberately cuts time in bed. Point to a GP or a validated digital CBT-I programme instead (none checked for Romania).
- No reminders inside the person's sleep window. Quiet hours follow sleep for everyone, not only shift workers (extends 0012).
- On short-sleep days: plan, don't target (gaps S5). Expect more hunger; say so kindly.

## A4. Cognitive decline (mild cognitive impairment, early dementia)

### Key findings
- Swallowing problems (oropharyngeal dysphagia): pooled 43.8% across studied groups; **72.4% in dementia** (95% CI 26.7–95.0, very wide) [O16]. **C.**
- Electronic reminders: enough evidence to support them as a **practice guideline** for everyday functioning after acquired brain injury; no top-level RCTs [O18]. **C.**
- Reminder and guidance tools for dementia (40 studies): people find them useful; tools should respect **autonomy, identity and personalisation**; support is needed during mood changes and insecurity [O17]. **C.**
- Older age lowers mHealth adoption (05 S9 [55]). Older adults should avoid restrictive diets (area 04 L16, A).

### What it means for Nouri
- Weight loss and low intake in someone with memory problems is a **safety** signal (0003 part 5 "appetite loss is flagged"), never a success.
- Coughing or choking when eating, or food "going down the wrong way", is a level-2 "see a doctor" sign (proposal; needs a guideline source before shipping).
- Reminders: few, fixed, plainly worded, with a one-tap "done" so they do not repeat a meal already eaten. A trusted person may be added later (household, 0014), only with the person's own consent.
- Nouri never assesses cognition or hints at dementia (0003 part 1 stance; no screen here).

---

# Part B. The model: adapting to needs, not diagnoses

## B1. Evidence for needs over labels

| Finding | Source | Grade | Design consequence |
|---|---|---|---|
| The same diagnosis needs opposite help: depression can cut or raise appetite; ADHD goes with binge **and** restrictive eating | mood [M1]; ADHD [H8] | C | Adapt to what the person reports, not to the label |
| What moderated benefit in depression was **severity** (a state), not the label: guided iCBT beat unguided only when PHQ-9 > 9 (39 RCTs, individual data, n = 8,107) | [O19] | A | Needs can be states that come and go |
| Trait tests predict weakly: executive function predicted weight loss with small effects (11.0% vs 8.7%, n = 320); self-reported food impulsivity did **not** predict bariatric outcome (40 studies) | [O21]; [O22] | B; C | Do not profile people with trait questionnaires. Ask what helps |
| Self-report autism screen: sensitivity 0.88 / specificity 0.91 in research volunteers, but in 210 real referrals only about half of non-autistic people were correctly identified; "insufficient validity" | [O25]; [O26] | C | Never screen for autism or ADHD in-app |
| ARFID screen positive in 26% of adults | [O3] | C | Screens overcall; a "positive" must not become a label |
| Self- and desired diagnoses of ADHD and autism are rising, tied to identity and relief from guilt | [O27], [O28] | C | Accept a self-reported condition without gatekeeping, because the adaptations are low-risk. Safety rules key on **symptoms and medicines**, not on labels |
| Accommodating preferences: drop-out OR 1.79, outcome d = 0.28 (53 studies, > 16,000 clients) | [O20] | A (psychotherapy) | Letting people pick their adaptations is itself evidence-based |
| Tailoring adds small effects (r = 0.074); LLM style-tailoring added nothing | 05 S6 [13]; 01 [76] | A; B | Keep the model small: a few needs that change concrete things |
| JITAIs did best with simple if-then rules, device data plus user input, and options matched to preferences | [O23] | C (weak studies) | Simple, visible rules; no black-box model |
| Explaining a recommendation raised understanding and a sense of control | [O24] | C | Every adaptation says "because you chose X" |
| Weight stigma explains part of the weight–health link | [O29]; mood [M27] | C | Shame sensitivity is common; default to gentle |

## B2. The model in three layers

**Layer 1. Safety (never adapts downwards).** 0003 parts 2–5 and the proposed mental-health red flags (mood file). Triggered by symptoms, answers, medicines (0007) and age, never by a need toggle. Needs can make Nouri *more* protective, never less.

**Layer 2. Needs.** A short list of plain-language switches. Each says what it changes. Anyone can switch any need on, with or without a condition.

**Layer 3. Preferences.** Tone, times, foods, cooking effort, language (05 S6).

### The need list (merged from the sibling files, plus new ones)

| Need (what the person sees) | Kind | Typical shortcuts that *suggest* it | What it changes | Evidence |
|---|---|---|---|---|
| **Keep it short** | trait | ADHD; cognitive decline; fatigue; low digital confidence | Lowest capture rung (02 S2); one question at a time; ≤ 3 options | ADHD §2; 05 S9 (C) |
| **Show me results now** | trait | ADHD | Same-day feedback after each log | ADHD [H1]–[H4] (B lab) |
| **Remind me by events, not hours** | trait | ADHD; shift work; insomnia | Event or fixed-alarm reminders; no "in 2 hours" | ADHD [H5], [H6]; gaps S5 (C) |
| **Low energy today** | state (expires after 7 days unless renewed) | "Rough day" taps; pain or fatigue days; depression | Smaller asks, no new goals, low-effort meals | mood; gaps S6; [O11] (C) |
| **Pace, don't push** | trait | ME/CFS; chronic pain; long illness | No activity step-ups; no "do more" goals; rest days are normal | [O11], [O12] (A/contested) |
| **Gentle with gaps** (shame-sensitive) | trait | Everyone by default; stronger if chosen | No day counts, no reviews of "bad" days, self-compassion first | 04 S3; [O29] (B/C) |
| **Numbers make me anxious** | trait | Anxiety; ED history (forced, 0003) | Hide-numbers mode; trends only | mood; 0003 part 4.3 |
| **Keep my safe foods** | trait | Autism; ARFID; GI disorders; allergies | Plans built from safe foods; no "try new foods" unless asked; texture and "no mixing" respected | [O1]–[O3], [O6] (C) |
| **Help me widen my foods** | opt-in, only after "Keep my safe foods" | Person asks | One tiny exposure step a week, person-chosen; stop any time | [O6] (C, clinical practice) |
| **Help me notice hunger** | trait | ADHD; binge-eating pathway | Optional 1-tap hunger check at anchors | ADHD [H8] (C) |
| **My appetite has changed** | state | Mood; medicines (0007) | Ask which way; never praise low intake | mood [M1] (C) |
| **Steady rhythm** | trait | Bipolar; insomnia; shift work | Fixed meal and reminder times; no late prompts | mood [M26]; [O13] (C) |
| **Memory support** | trait | Cognitive decline; brain injury | Fixed reminders with one-tap "done"; meal-already-eaten check; plain words | [O17], [O18] (C) |
| **Help in tricky moments** (JITAI) | opt-in, later | Person asks; only if no ED gate | Coping offers at the person's own risk times | 04 S6; 0012 (off in v1) |

**Hard rules for the list.**
- **Opposing needs:** the more protective one wins for anything that touches numbers, goals or food restriction. Example: "show me results now" plus "numbers make me anxious" → instant feedback in words, no numbers.
- **The ED gate overrides** (0003 part 4): "help in tricky moments", "help me widen my foods" and any food-cap feature stay off while it applies.
- **Safety links** (support card, red flags) are never behind a need.
- **At most about 14 needs.** Small effects of tailoring (05 S6) do not justify more.

## B3. How a need gets switched on, seen and changed

1. **The person picks it.** In onboarding (optional, after the safety gate) and in settings: "What would make Nouri easier for you?" with the need list, each with one line on what changes. No condition is asked for.
2. **A condition shortcut suggests a bundle.** If the person says "I have ADHD" (or autism, ME/CFS, insomnia, chronic pain), Nouri shows the suggested needs **pre-ticked but not yet on**. The person confirms each. The label itself is stored only if the person chooses (see B4).
3. **Nouri notices a pattern and offers.** Example: "You've marked 4 rough days this fortnight. Want lighter days for a while?" It names the need, never a condition. It never switches a need on silently. Declining is remembered for 30 days.
4. **Seeing it.** A "How Nouri adapts to you" screen lists active needs and, for each, what it changes ("Because 'Keep it short' is on, you get one question at a time"). Explanations support a sense of control [O24].
5. **Changing it.** One tap off, any time. State needs (low energy, appetite changed) expire by themselves after 7 days unless renewed. Trait needs get a quiet review every 3 months: "Still useful?" (fits 0012's quarterly "re-choose your why").
6. **Safety cannot be switched off** by any of the above (0003 part 2).

## B4. Consent, GDPR and storage

- **Need flags are health data.** A need like "low energy" or "keep my safe foods", especially when inferred from logs or chat, can reveal health. The CJEU has held that data which *indirectly* reveal health fall under Art. 9 (case C-184/20, 2022; **unverified**, not opened). So need flags sit under 0003 part 6's explicit consent, with their own switch ("How Nouri adapts"). Grade C (legal interpretation).
- **Store needs, not diagnoses, by default.** The diagnosis is stored only if the person ticks "remember my condition" under the "conditions and medicines" switch. This extends the ADHD file's data note to all conditions. Medicines are stored anyway when entered (0007), because safety rules need them.
- **Pattern-based offers are profiling.** They use health data to suggest an adaptation. GDPR Art. 22 limits *solely automated decisions with legal or similarly significant effects*; Nouri's offers are suggestions the person accepts, which keeps them outside Art. 22 (interpretation; **unverified**). Still, explain them in the privacy notice (area 09 §3; 01 S5 ethics line) and allow "never suggest adaptations" as a switch.
- **Withdrawal must be as easy as consent** (GDPR Art. 7(3); **unverified** wording). Turning off the adaptation switch deletes stored need flags and any stored condition, with a clear warning of what changes.
- **No need or condition in notification text** (0012 §5; mood file privacy line).
- **The LLM** only sees active needs as short tags ("keep_short", "gentle_gaps"), never the diagnosis, unless the person chose to share it. This is data minimisation (0003 part 6) and 0005's provider rules.
- **Household (0014):** needs are never visible to other household members unless the person shares them.

## B5. What changes in Nouri's behaviour features (all conditions in this file)

All **C** (design inference), unless stated. Where the ADHD or mood file already set a rule, it is cited, not repeated.

| Feature | Default (0012 and others) | Autism / narrow eating | Pain and fatigue | Insomnia / shift | Cognitive decline |
|---|---|---|---|---|---|
| **Goals** | One if-then change at a time (03 S1, S3) | Never "try new foods" unless "help me widen" is on; nutrient goals built from safe foods | Process goals with low effort; no activity step-ups; no weight-for-pain promise [O9, O10] | "More sleep" offered as an opt-in goal [O15] | Regular meals and drinks; no weight-loss goals by default (area 04 L16) |
| **Planning load** | 0013 planner | Repeat safe meals; "same as last week" default | No-cook and batch defaults on low days | Shift-relative plan (gaps S5) | 3–5 fixed meals; shop list fills itself |
| **Reminders: count** | Default 1, user 0–3 (0012) | Default | Default; skip on "low energy" days | Default | Up to the user's choice, tied to meals |
| **Reminders: timing** | User-set; quiet hours 22–07 | Predictable, same time daily | Not during the person's usual rest | Never inside the sleep window | Fixed times; one-tap "done"; no repeats if a meal is logged |
| **Feedback and numbers** | Per 0002 Q3 and 0003 | Nutrient feedback in words; never shame about "limited" eating | Words; acknowledge the day was hard | Link hunger to sleep kindly | Simple, one line |
| **Streaks and rings** | 5/7 ring, streaks opt-in (0012; gaps P2 suggests 3/7) | Default | 3/7 "enough" when "low energy" is on | Ring counts shift days, not calendar days | Ring optional |
| **Lapse handling** | User-initiated self-compassion flow (04 S3; gaps S2) | Eating only safe foods is **never** a lapse | Takeaway on a pain day is never a lapse | — | — |
| **Welcome-back** | Days 3/7/14/30 (0012) | Default | No catch-up tasks; "pace" language | — | Simple wording; no day counts |
| **Chat tone** | Autonomy-supportive (05 S1); gentle register | Literal, concrete, no idioms or sarcasm (C; not researched) | Validate first; no "push through" | Calm, short at night | Short sentences, one idea each |
| **Safety links** | Support card; 0003 levels | Weight loss with narrow eating → 0003 4.4 alert; GP for nutrient tests | Unexplained weight loss, new severe pain → level 2 (area 05) | No sleep-restriction advice; GP or CBT-I | Choking, weight loss, confusion → level 2; carer only with consent |

## B6. What must NOT be done

| Don't | Why | Grade |
|---|---|---|
| Infer or hint at a diagnosis (ADHD, autism, ARFID, dementia, depression) from logs, chat or missed reminders | 0003 part 1 forbids confirmed diagnoses; screens perform poorly in real settings [O26]; labelling harms | C |
| Run in-app screens for autism or ADHD | Weak real-world validity [O26]; no benefit to the adaptations, which anyone can switch on | C |
| Hard-code behaviour by diagnosis (e.g. "autism → no reminders") | Same label, opposite needs (mood [M1]; ADHD [H8]); severity matters more than label [O19] | A/C |
| Switch a need on, or off, silently | Preference accommodation and control matter [O20], [O24]; GDPR transparency | A/C |
| Let any need loosen a safety rule (alerts, floors, numbers-off, red flags) | 0003 parts 2, 4, 5, 7 | — |
| Push new foods, "food exposure" or "challenge foods" on someone with narrow eating | ARFID treatment is clinician-supported exposure [O6]; pushing can shrink intake | C |
| Treat narrow eating with low weight, or weight loss in cognitive decline, as progress | Safety signal (0003 parts 4.4, 5) | C |
| Promise weight loss will fix pain | Pain relief did not track kilos lost; exercise alone matched weight loss plus exercise in knee OA [O9, O10] | A/B |
| Raise activity targets for people reporting crashes after effort | Graded exercise is contested in ME/CFS [O12]; pacing helps [O11] | A/C |
| Deliver sleep-restriction therapy or sleep medicine advice | Clinician-guided component [O13]; 0003 part 3 | A |
| Send reminders in the sleep window, or repeat a reminder after a meal is logged | 0012 quiet hours; memory support [O17] | C |
| Profile people with trait tests (impulsivity, executive function) to set their plan | Weak prediction [O21], [O22]; burden | B/C |
| Show conditions or needs in notifications, or share them with household members by default | 0003 part 6; 0012 §5 | — |
| Use "food addiction / detox / abstinence" framing | gaps [G54]; BED overlap | C |
| Exploit a disclosed vulnerability to raise engagement (e.g. more prompts for ADHD to boost opens) | AI Act Art. 5 (05 S8); 05 charter | — |

---

## Open questions (for Daniel)

1. **Need list size.** Is about 14 needs the right size, or should version 1 ship only 6 (keep it short, low energy today, events not hours, gentle with gaps, numbers make me anxious, keep my safe foods)?
2. **ARFID safety gate.** SCOFF misses ARFID. Should onboarding add one plain question ("Do you avoid many foods because of texture, fear of choking or being sick, or low interest in eating?") that turns on "keep my safe foods" and blocks deficits if weight is low? No validated single item was found. NIAS (9 items) overcalls in the general population [O3].
3. **State-need expiry.** Is 7 days right for "low energy" and "appetite changed"? No evidence; design choice.
4. **Pattern-based offers.** Should Nouri offer needs from patterns at all, or only on request? Offers help people who do not know the option exists; they also feel like being watched (03 S11 ethics).
5. **Pain medicines and weight** (opioids, gabapentin, pregabalin, steroids): not researched. Needed before "pain" shortcuts ship.
6. **ME/CFS guidance:** the NICE 2021 position against graded exercise was not opened. Check before shipping "pace, don't push" wording.
7. **Dysphagia red flag:** needs a guideline source (e.g. ESPEN geriatrics or ESSD) before it becomes a level-2 rule.
8. **Carer involvement for cognitive decline:** household (0014) has no consent model for a carer acting for someone with fading capacity. Legal advice needed before any such feature.
9. **Autistic communication style** (literal, concrete chat): no evidence opened. Worth a co-design check with an autistic user if one is in the group.
10. **GDPR points** (C-184/20, Art. 22, Art. 7(3)) were not opened at source; area 09 already notes EUR-Lex was blocked. Verify before any publication.
11. **Measuring the model.** With about 5 users, Nouri can only see large effects (0012, Liao 2016). Track per need: kept on after 30 days, switched off, and a 1–5 "this helps" rating.

---

## Premises

| Premise | Source | Status |
|---|---|---|
| ARFID is over-represented in autism (11.4%) and autism in ARFID (16.3%) | [O1] (abstract) | verified |
| ARFID screen positive in 26% of UK/US adults | [O3] (abstract) | verified (screen rate, not diagnosis) |
| Paediatric ARFID has high anxiety, autism and nutrient-deficiency rates | [O2] (abstract) | verified (low certainty) |
| ARFID-like eating is common in IBD and GI disorders | [O7], [O8] (abstracts) | verified (wide ranges) |
| ARFID treatment is gradual exposure with clinical support | [O6] (abstract, narrative) | secondary |
| SCOFF misses ARFID | inference from SCOFF content | unresearched |
| Autistic traits are raised in anorexia | [O4] (abstract) | verified |
| Weight loss eases MSK pain a little, not in proportion to kilos lost | [O9], [O10] (abstracts) | verified (low credibility) |
| In knee OA, weight loss + exercise ≈ exercise alone for pain | [O10] (abstract) | verified |
| Pacing reduces fatigue in ME/CFS | [O11] (abstract) | verified (small trials) |
| Graded exercise in ME/CFS is contested; NICE advises against | [O12] (abstract); NICE 2021 not opened | verified (Cochrane status); NICE unverified |
| Sleep restriction and stimulus control are the active CBT-I parts | [O13] (abstract) | verified |
| Digital CBT-I improves quality of life about as well as face-to-face | [O14] (abstract) | verified (high heterogeneity) |
| Sleep extension cuts intake by ~270 kcal/day in short sleepers | [O15] (abstract) | verified (one RCT, 2 weeks) |
| Dysphagia is common in dementia (~72%) | [O16] (abstract) | verified (very wide CI) |
| Electronic reminders support everyday function after brain injury | [O18] (abstract) | verified (practice-guideline level) |
| Dementia reminder tools need autonomy and personalisation | [O17] (abstract) | verified (qualitative synthesis) |
| Severity, not label, moderated guided vs unguided iCBT benefit | [O19] (abstract) | verified (depression only) |
| Executive function weakly predicts weight loss | [O21] (abstract) | verified (one cohort) |
| Self-reported food impulsivity does not predict bariatric outcome | [O22] (abstract) | verified (surgery only) |
| Self-report autism screens perform poorly in real referrals | [O25], [O26] (abstracts) | verified (one clinical sample) |
| Self-diagnosis of ADHD/autism is rising | [O27], [O28] (abstracts) | verified (survey of 93 psychologists; integrative review) |
| Accommodating preferences reduces drop-out and improves outcome | [O20] (abstract) | verified (psychotherapy, not apps) |
| Simple JITAI rules with user input work best | [O23] (abstract) | verified (weak studies) |
| Explanations give users a sense of control | [O24] (abstract) | verified (one design study, 77% drop-out) |
| Tailoring effects are small; LLM tailoring added nothing | 05 S6 [13]; 01 [76] | secondary (existing files) |
| Weight stigma explains part of the weight–health link | [O29] (abstract) | verified (mostly narrative) |
| Need flags are special-category data (indirect inference) | CJEU C-184/20 | unverified (not opened) |
| Pattern-based offers fall outside GDPR Art. 22 | interpretation | unverified |
| Withdrawal as easy as consent (Art. 7(3)) | GDPR | unverified (not opened; area 09 notes EUR-Lex blocked) |
| A ~14-item needs list is the right size | none | unresearched (design choice) |
| 7-day expiry for state needs | none | unresearched (design choice) |
| Literal, concrete chat suits autistic users | none | unresearched |
| Pain medicines change appetite or weight | none here | unresearched |
| Each feature change in table B5 helps | none | unresearched (grade C design choices) |

---

## References (new in this file; all PubMed abstracts opened December 2026, no full texts)

- [O1] Sader M, et al. The co-occurrence of autism and ARFID: a prevalence-based meta-analysis. Int J Eat Disord 2025;58(3):473–488. PMID 39760303. doi:10.1002/eat.24369
- [O2] Borch NB, et al. Prevalence of medical and psychiatric comorbidities in paediatric ARFID: a meta-analysis. Eur Eat Disord Rev 2027;35(1):261–270. PMID 42830628. doi:10.1002/erv.70172
- [O3] Brownlow G, et al. The prevalence and burden of ARFID symptoms in the adult general population of the UK and USA. Int J Eat Disord 2026;59(2):362–370. PMID 41159250. doi:10.1002/eat.24588
- [O4] Inal-Kaleli I, et al. Autistic traits and ASD symptoms in anorexia nervosa: a systematic review and meta-analysis. Int J Eat Disord 2025;58(1):66–90. PMID 39530423. doi:10.1002/eat.24307
- [O5] Davey E, et al. Low intensity psychological interventions for the treatment of feeding and eating disorders: a systematic review and meta-analysis. J Eat Disord 2023;11(1):56. PMID 37016447. doi:10.1186/s40337-023-00775-2
- [O6] Parent MB, et al. Systematic review of pharmacological treatments that reduce conditioned taste aversions in rodents: a potential animal model of pediatric feeding disorder and ARFID. Appetite 2024;194:107172. PMID 38135183. doi:10.1016/j.appet.2023.107172
- [O7] Caruso A, et al. Prevalence and clinical correlates of ARFID among patients with inflammatory bowel disease: a systematic review. J Clin Psychol Med Settings 2026;33(4):688–697. PMID 42321472. doi:10.1007/s10880-026-10155-y
- [O8] Peters JE, et al. Prevalence of disordered eating in adults with gastrointestinal disorders: a systematic review. Neurogastroenterol Motil 2022;34(8):e14278. PMID 34618988. doi:10.1111/nmo.14278
- [O9] Cooper L, et al. Weight loss interventions for adults with overweight/obesity and chronic musculoskeletal pain: a mixed methods systematic review. Obes Rev 2018;19(7):989–1007. PMID 29781096. doi:10.1111/obr.12686
- [O10] Robson EK, et al. Effectiveness of weight-loss interventions for reducing pain and disability in people with common musculoskeletal disorders: a systematic review with meta-analysis. J Orthop Sports Phys Ther 2020;50(6):319–333. PMID 32272032. doi:10.2519/jospt.2020.9041
- [O11] Casson S, et al. The effectiveness of activity pacing interventions for people with chronic fatigue syndrome: a systematic review and meta-analysis. Disabil Rehabil 2023;45(23):3788–3802. PMID 36345726. doi:10.1080/09638288.2022.2135776
- [O12] Larun L, et al. Exercise therapy for chronic fatigue syndrome. Cochrane Database Syst Rev 2024;12:CD003200. PMID 39697147. doi:10.1002/14651858.CD003200.pub9
- [O13] Steinmetz L, et al. Network meta-analysis examining efficacy of components of cognitive behavioural therapy for insomnia. Clin Psychol Rev 2024;114:102507. PMID 39504928. doi:10.1016/j.cpr.2024.102507
- [O14] Alimoradi Z, et al. Effects of CBT-I on quality of life: a systematic review and meta-analysis. Sleep Med Rev 2022;64:101646. PMID 35653951. doi:10.1016/j.smrv.2022.101646
- [O15] Tasali E, et al. Effect of sleep extension on objectively assessed energy intake among adults with overweight in real-life settings: a randomized clinical trial. JAMA Intern Med 2022;182(4):365–374. PMID 35129580. doi:10.1001/jamainternmed.2021.8098
- [O16] Rajati F, et al. The global prevalence of oropharyngeal dysphagia in different populations: a systematic review and meta-analysis. J Transl Med 2022;20(1):175. PMID 35410274. doi:10.1186/s12967-022-03380-0
- [O17] Peres B, Campos PF. A systematic review of reminder and guidance systems for Alzheimer's disease and related dementias patients. Disabil Rehabil Assist Technol 2024;19(6):2133–2146. PMID 37987633. doi:10.1080/17483107.2023.2277821
- [O18] Charters E, et al. Efficacy of electronic portable assistive devices for people with acquired brain injury: a systematic review. Neuropsychol Rehabil 2015;25(1):82–121. PMID 25121394. doi:10.1080/09602011.2014.942672
- [O19] Karyotaki E, et al. Internet-based cognitive behavioral therapy for depression: a systematic review and individual patient data network meta-analysis. JAMA Psychiatry 2021;78(4):361–371. PMID 33471111. doi:10.1001/jamapsychiatry.2020.4364
- [O20] Swift JK, et al. The impact of accommodating client preference in psychotherapy: a meta-analysis. J Clin Psychol 2018;74(11):1924–1937. PMID 30091140. doi:10.1002/jclp.22680
- [O21] Butryn ML, et al. Executive functioning as a predictor of weight loss and physical activity outcomes. Ann Behav Med 2019;53(10):909–917. PMID 30689688. doi:10.1093/abm/kaz001
- [O22] Giel KE, et al. Longitudinal dynamics of impulsivity in individuals undergoing obesity surgery: a systematic review. Rev Endocr Metab Disord 2025. PMID 41108361. doi:10.1007/s11154-025-10000-x
- [O23] Fiedler J, et al. Just-in-time adaptive interventions for behavior change in physiological health outcomes and the use case for knee osteoarthritis: systematic review. J Med Internet Res 2024;26:e54119. PMID 39331951. doi:10.2196/54119
- [O24] De Croon R, et al. An explanation interface for healthy food recommendations in a real-life workplace deployment: user-centered design study. JMIR Mhealth Uhealth 2025;13:e51271. PMID 39935009. doi:10.2196/51271
- [O25] Allison C, et al. Toward brief "red flags" for autism screening: the Short Autism Spectrum Quotient and the Short Quantitative Checklist for Autism in toddlers. J Am Acad Child Adolesc Psychiatry 2012;51(2):202–212. PMID 22265366. doi:10.1016/j.jaac.2011.11.003
- [O26] Sizoo BB, et al. Predictive validity of self-report questionnaires in the assessment of autism spectrum disorders in adults. Autism 2015;19(7):842–849. PMID 26088060. doi:10.1177/1362361315589869
- [O27] Neumann M, et al. Increasing self- and desired psychiatric diagnoses among emerging adults: mixed-methods insights from clinical psychologists. Int J Clin Health Psychol 2026;26(1):100661. PMID 41551064. doi:10.1016/j.ijchp.2025.100661
- [O28] Petreca VG, et al. When diagnosis becomes identity: navigating the cultural inflation of psychiatric diagnoses in nursing practice. J Am Psychiatr Nurses Assoc 2026;32(3):208–221. PMID 41439525. doi:10.1177/10783903251404481
- [O29] McGarity-Shipley EC, et al. Does weight stigma contribute to the relationship between body weight and health? A systematic review and meta-analysis. Obes Rev 2026:e70275. PMID 43166908. doi:10.1111/obr.70275
- [O30] Ban KF, et al. Examining measurement invariance of appetitive trait and ARFID symptom measures by food security status. Appetite 2024;197:107304. PMID 38467192. doi:10.1016/j.appet.2024.107304
- [O31] Ciciulla D, et al. Systematic review of the incidence and/or prevalence of eating disorders in individuals with food allergies. J Allergy Clin Immunol Pract 2023;11(7):2196–2207. PMID 37088367. doi:10.1016/j.jaip.2023.04.010

**Not opened (unverified):** NICE NG206 (2021) ME/CFS guideline; CJEU judgment C-184/20 (OT v Vyriausioji tarnybinės etikos komisija, 1 August 2022); GDPR Art. 7(3) and Art. 22 text; ESPEN/ESSD dysphagia guidance.

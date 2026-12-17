# Condition approaches, chosen by the person: synthesis

For Daniel. Date: 16 December 2026. Plain English, short sentences.

**What this file is.** The short version of the four condition files in this folder: `adhd.md`, `mood-anxiety.md`, `addiction.md` and `other-and-model.md`. All four were read in full, including their Review sections. This file turns them into one model. Decision record [0015](../../../docs/decisions/0015-adaptation-by-need.md) (Proposed) is drafted from it.

**What Daniel asked (2026-12-16).** Some conditions change how the app should behave, because the behaviour science differs (ADHD, depression, addiction to fast food or alcohol). No hard-coded categories; ideally needs-based.

**What Daniel clarified (2026-12-16).** "There is a difference between diagnosing somebody and adapting for their specific needs." Nouri never diagnoses. If a person reports an **existing** diagnosis (ADHD, depression, anxiety, alcohol use disorder, binge eating, autism, and so on), Nouri switches to the structural approach the evidence supports for that condition, so the person keeps their goals. And, in line with 0003 part 1, when logged patterns or answers fit a condition the person has **not** reported, Nouri may gently name it as a possibility, say what fits and what is missing, and suggest which check to ask a doctor about. It never labels the person and never switches an approach on by itself.

**This replaces an earlier draft of this file** (same day). That draft made "needs" the thing the person chooses and treated a diagnosis only as a hint. Under Daniel's clarification, the **condition approach** is what the person chooses. Needs survive one level down, as **dimensions** that let several approaches combine (section 4). The earlier draft's "no inference from behaviour logs" question is answered by Daniel: Nouri may suggest from logged patterns, within the rules in section 6.

**Updated 2026-12-17 (phase 6b, wave 2).** Three new files were absorbed: `pain-fatigue.md` (NICE NG206 and NG193 opened, [P1]–[P11]), `medicines-weight.md` ([MW1]–[MW37]) and `wave2-evidence.md` (every wave-2 citation re-checked, new [Q1]–[Q30]). Sections 3.3, 3.4, 3.7, 3.9, 4, 5 and 10 were edited from them; each edit cites its file. "pain [P1]" = `pain-fatigue.md`, "meds [MW1]" = `medicines-weight.md`, "wave2 [Q1]" = `wave2-evidence.md`. NICE recommendation numbers are as read in `pain-fatigue.md` by its author; its reviewer could not re-open nice.org.uk, so a second reader should confirm them.

**Method.** First, everything the existing files already say was listed ("Already covered"). Then PubMed was searched only for what this model needs and the files lack: screening tools Nouri would name for unreported conditions, whether app data can detect a condition, whether screening alone helps, and how possible-cause lists affect anxious people. New sources were opened as PubMed abstracts (December 2026). No full texts were read. Only search terms went to PubMed. Nothing personal was sent anywhere.

**Grades** (as in `research/behaviour/README.md`): **A** = meta-analyses of RCTs (here also meta-analyses of diagnostic accuracy, as in `mood-anxiety.md`). **B** = RCTs or strong, consistent studies. **C** = observational, lab, expert opinion, frameworks, or a Nouri design choice.

**How to read the citations.** "ADHD [H5]" = `adhd.md`, reference H5. "mood [M1]" = `mood-anxiety.md`. "addiction [X10]" = `addiction.md`. "model [O20]" = `other-and-model.md`. "05 S9" = `../05-motivation-coaching-ethics.md`, solution 9. "gaps S1" = `../gaps.md`. "area 05" = `research/areas/05-clinical-conditions-symptoms.md`. "0003 part 4" = decision 0003. New sources in this file are **[N1]–[N20]**.

---

## Already covered

This file cites these and does not repeat their evidence.

| Topic | Where | What it already says |
|---|---|---|
| First adaptations for ADHD, depression, low income, students | 05 S9 | Lower load, bad-day mode, budget-first meals, exam-week mode. Grade C (derived). |
| Populations | gaps P5, S9 | ADHD: obesity OR 1.55, any eating disorder OR 3.82, binge-eating disorder OR 4.13 [G24], [G25]. Depression: behavioural activation SMD −0.74; RAINBOW [G15], [G16]. Shift work anchors [G21]–[G23]. |
| Binge-eating screen and BED pathway | gaps S1; 0003 part 4 | Screen weight-goal users and self-identified ADHD; after ≥2 "lost control" tags in 14 days. CBT and CBT-based self-help work (A, low-quality trials) [G3]. Positive → regular eating, no deficit, GP or ED service. |
| Food-addiction framing | gaps [G54], "what does not work"; 03 | Overlaps with BED (OR 5.72). No "detox" or forbidden lists. |
| Bad days, mood check, activation micro-steps | gaps S6; 01 S8; 02 S10 | One bad-day state for everyone; monthly opt-in mood check. |
| Sleep and shift work | gaps S5 | Sleep loss +253 kcal/day (A); shift-relative anchors. |
| Behaviour-change defaults | 0012 | 1 reminder a day, user 0–3; quiet hours; welcome-back days 3/7/14/30; no variable rewards; JITAIs off in version 1. |
| Safety boundary | 0003 parts 1–7 | Possible causes plus tests plus "see a doctor" (part 1); fixed red flags (part 2); never touch medicines (part 3); SCOFF gate, floors, numbers forced off, 4.4 alerts (part 4); GDPR Art. 9 consent switches (part 6); rule order (part 7). |
| Fatigue and possible physical causes | area 05 (symptoms list) | Persistent fatigue, breathlessness, pallor: possible anaemia, thyroid problem or diabetes; suggest blood tests via the doctor (expert consensus, C). |
| Medicines and appetite | area 11 J1–J4, K1–K4, L1–L2; area 06 A15 | Stimulant meal anchors; antipsychotic weight; antidepressant weight; lithium rules. |
| **ADHD in depth** | `adhd.md` | Delay discounting (B), time perception (B), stimulant appetite (A/B), if-then plans (B, children), no ADHD diet trial, stimulant misuse for weight as an ED signal (C). Reviewed: sound after fixes. |
| **Depression, anxiety, bipolar in depth** | `mood-anxiety.md` | Appetite goes both ways [M1]; movement treats depression (A); PHQ-2 and GAD-2 accuracy (A/B); asking about suicide is safe [M31]; proposed mental-health red flags. Reviewed: sound after fixes. |
| **Alcohol, smoking, food addiction in depth** | `addiction.md` | AUDIT-C (A/B); brief and digital advice work a little (A); reduction goals valid [X10] (B); quit-smoking weight gain [X26] (B); bariatric surgery and alcohol (C). Reviewed: sound with minor corrections. |
| **Autism, ARFID, pain, fatigue, insomnia, memory; tailoring evidence** | `other-and-model.md` | ARFID overlap [O1]; CBT-AR is clinician-led [O32]; pacing [O11]; CBT-I parts [O13]; self-report autism screens weak in real settings [O26]; choice lowers drop-out [O20]; GDPR points (B4). Reviewed: sound, with corrections. |

## New here

1. **One condition approach per reported condition** (section 3), merged from the four files' feature tables, each with the evidence that makes it specific to that condition.
2. **A composition layer** (section 4): ten dimensions underneath, with one combining rule each, so two or three approaches never contradict each other.
3. **The "not reported" path** (section 6), aligned with 0003 part 1. It names the checks a person can ask a doctor about, with new evidence on how good they are:
   - The WHO adult ADHD screener (ASRS, 6 questions) did well in a US community sample that oversampled people reporting childhood ADHD (sensitivity 68.7%, specificity 99.5%) [N8] and in a health plan (AUC 0.90) [N9]. But in treatment-seeking people with borderline personality disorder its specificity fell to 43.9% [N10], and in a French convenience sample it did worse with DSM-5 criteria [N11]. **C.** So Nouri names it; it does not run it.
   - The bipolar screen (MDQ) caught only 37% of cases in depressed people without a known diagnosis [N12]. **A** (accuracy). So Nouri never screens for bipolar disorder; it routes reported symptoms.
4. **App data cannot reliably detect a condition.** No single digital marker is enough to detect depression; prediction intervals were wide [N13]. Phone-GPS movement links to depression only weakly (r = −0.25 at best; most studies underpowered) [N14]. Passive-sensing studies are small (median n = 15) [N15]. **C.** So suggestions come only from what the person logged or said, never from silent sensing.
5. **Screening alone has no proven benefit.** Systematic reviews found no well-conducted RCT showing that depression screening improves outcomes, in pregnancy and postpartum or in cancer [N16], [N17]. **C** (absence of evidence). So every suggestion comes with where to go, never a score alone.
6. **Possible-cause lists can feed health anxiety.** Health anxiety correlates strongly with distressing health searching ("cyberchondria", r = 0.62) [N18], which works like a reassurance-seeking safety behaviour kept going by intermittent reinforcement [N19]. **C.** So the anxiety approach changes how possible causes are offered (section 3.3), without hiding red flags.
7. **An update for ADHD**: an umbrella review (BMJ 2025) found moderate-certainty evidence in adults for atomoxetine, CBT and methylphenidate, and no high-certainty long-term evidence for any treatment [N20]. **A.** It does not change the ADHD approach; it updates `adhd.md` [H16].
8. **Why per-condition approaches can still be "not hard-coded"**: a modular therapy that combines evidence-based modules beat both separate per-diagnosis manuals and usual care [N2] (**B**, one RCT, youth, clinician-delivered). Dimensional models handle overlap between diagnoses better than boxes [N1] (**C**). Section 4 builds on both.
9. **Pain medicines and weight, partly answered** (open question 5 in `other-and-model.md`): weight gain was reported by 5.4–17.1% of people on pregabalin, more at higher doses, in epilepsy trials [N4] (B), more than comparators [N5] (A), over years [N6] (C); methadone BMI +2.2 to +5.4 after a year or more [N7] (C).

**Searched, nothing usable found (December 2026):** a meta-analysis of ASRS accuracy; reviews of autistic adults' communication preferences in health care; trials of self-chosen versus assigned adaptation in apps; studies of harm from being told "you may have condition X" by an app. These stay **unresearched**.

---

## 1. The answer in short

- **The person reports, Nouri adapts.** If someone says "I have ADHD" (or depression, anxiety, bipolar disorder, an alcohol problem, binge eating, autism, or "I'm quitting smoking"), Nouri offers that condition's approach. It shows every change before it starts. The person can keep, change or untick each one. No proof is asked for.
- **Goals stay.** The approach changes *how* Nouri helps (load, reminders, feedback, lapses, tone), not *whether* the person can pursue their goal. An approach may set a gentler default pace (for example no new deficit in the 3 months after quitting smoking, or while appetite is low in depression); the person sees it in the preview and can change it. Only 0003 can block a goal outright (for example no deficit with binge-eating disorder).
- **Several conditions combine.** Each approach sets values on ten shared dimensions. One rule per dimension settles clashes. For numbers, goals, food restriction and activity, the more protective value always wins.
- **Nouri never diagnoses and never labels.** When answers or logs fit a condition the person has not reported, Nouri may say what fits, what is missing, that it cannot examine or test, and which check to ask a doctor about. Serious possibilities always come with "see a doctor". It never switches an approach on by itself.
- **Safety never adapts downwards.** Red flags, the eating-disorder gate, calorie floors and the 4.4 alerts key on symptoms, answers, medicines and age (0003). No approach can weaken them.
- **Evidence.** The mechanisms behind each approach are mostly A–B (stimulant appetite, quit-smoking weight gain, reduction goals for alcohol, regular eating for binge eating, movement for depression). The exact feature changes are grade C design choices. No trial has tested a condition-adapted nutrition app.

## 2. Why this model fits the evidence

| Finding | Source | Grade | What it means for the model |
|---|---|---|---|
| Some conditions change the mechanism, so the structure must change: stimulants cut daytime appetite; quitting smoking adds 4–5 kg; reduction goals are valid for alcohol; binge eating is driven by restriction | ADHD [H10]–[H12]; addiction [X26], [X10]; gaps S1 | A–B | A per-condition approach is justified, not just a set of generic toggles |
| The same label can need opposite help (depression: 45% eat less, 16% more; ADHD: binge *and* restrictive eating) | mood [M1]; ADHD [H8] | C | Each approach asks a few **inside questions** ("less, more or the same?") instead of assuming |
| Combining modules beat separate per-diagnosis manuals | [N2]; [N3] | B; C | Approaches are made of shared modules (dimensions) that combine |
| Transdiagnostic therapy for anxiety and depression worked as well as disorder-specific therapy in 4 comparisons | model [O34] | A vs control; C vs disorder-specific | Condition-specific changes are justified only where the mechanism differs (stimulants, quitting smoking, binge eating, alcohol goals). Elsewhere approaches share dimensions rather than inventing condition-only features |
| Dimensions handle overlap between diagnoses | [N1] | C | Combine through dimensions, not by stacking modes |
| Letting people choose: fewer drop-outs (OR 1.79), better outcomes (d 0.28) | model [O20] | A (psychotherapy) | The person opts in and can change every element |
| Explanations give a sense of control; lack of personalisation is an app barrier | model [O24], [O35] | C | "Because you told Nouri about ADHD, reminders are tied to events. Change this?" |
| Tailoring adds a small effect (r = 0.074); LLM style-tailoring added nothing | 05 S6 [13]; 01 [76] | A; B | Each approach must change concrete things, not just wording |
| Self-report screens for autism and ADHD do poorly in real settings | model [O26]; [N10], [N11] | C | Accept reported diagnoses; never run these screens in-app |
| App data detect depression poorly | [N13]–[N15] | C | Suggestions come only from what the person logged or said |

## 3. The condition approaches

Each approach lists: why it is specific to the condition, the questions Nouri asks inside it, and what changes. "Default" means 0012 behaviour. All feature changes are **grade C** unless a grade is given. Evidence details are in the source file named in each heading.

### 3.1 ADHD (`adhd.md` §1–3)
- **Why specific:** reward now beats reward later (d 0.43–0.47, B) [H1]–[H3]; time is hard to feel (g 0.69, B) [H5], [H6]; overeating and restriction both (C) [H7], [H8]; stimulants cut appetite (children RR 3.66, A; adults RR 1.77, B) [H10], [H12]; adults drop out of programmes more (C) [H24]–[H26]; if-then plans work in children with ADHD (B) [H18a].
- **Inside questions:** "Do you take ADHD medicine? About when does it start and wear off?" "Would up to 3 reminders a day help?"
- **Goals:** one if-then process goal tied to an event ("after my morning dose, I eat breakfast"). What it gives *today* shown first.
- **Planning load:** plan 1–3 days ahead; 3–5 repeating anchor meals; standing shopping list; one "no energy, no plan" meal.
- **Reminders:** tied to events or fixed alarms the person chose, never "in 2 hours". Up to 3 offered; default stays 1. One-tap actions. No repeats. On medicine: breakfast before the dose, a meal at wear-off (area 11 J1).
- **Feedback and numbers:** right after each log, one line plus one icon. Ranges and weekly patterns over daily totals. ADHD alone never forces numbers off.
- **Streaks and rings:** "enough" = 3 of 7; streaks off by default; no badges; rotating useful insights instead (05 S9).
- **Lapses:** "the plan didn't fit the day", then one tweak. Look for the setup (long gaps, skipped lunch on medicine days). Hunger check paired with "when did you last eat?" [H23]. Repeated "lost control" → binge-eating screen.
- **Tone:** short; one idea, one question; no willpower language.
- **Safety links:** binge-eating screen even without a weight goal (gaps S1); stimulant use not as prescribed, or for appetite or weight → 0003 4.4 check-in (proposal, [H29]–[H31]); "lighter day on your medicine" wording never replaces the 4.4 low-intake check-in; under 18 on stimulants → no deficit (area 11 J2).

### 3.2 Depression (`mood-anxiety.md` F1–F9)
- **Why specific:** appetite changes both ways [M1] (C); movement treats depression (walking g −0.62, A, low certainty) [M4]; self-compassion lowers depression (A, low quality) [M6]; lifestyle programmes do not worsen mood on average [M3] (A); self-guided help is weak, guided help works (g 0.34 vs 0.63) [M8] (A), so Nouri connects to people.
- **Inside questions:** "Has your appetite changed: less, more, or the same?" "Is this a low period right now?" (a one-tap state inside the approach; asks "still?" after 7 days). Medicines from the list (0007).
- **Goals:** the goal stays, but in a low period no new goals and no step-ups: "just keep the thread". One activation step instead of a food goal (a short walk outside, daylight, message someone), never framed as burning food off. No new deficit while appetite is low (a default the person can change; the 4.4 low-intake alert runs regardless).
- **Planning load:** three easy meals the person likes; no-cook options; choices of at most 3.
- **Reminders:** 0–1 a day at the person's best time; never "you haven't logged".
- **Feedback and numbers:** in a low period, words by default; name one thing that went OK; no weekly review of low days.
- **Streaks and rings:** "enough" = 3 of 7; streaks hidden; nothing resets.
- **Lapses:** skip "what triggered it?"; one kind line, then done.
- **Welcome-back:** asks about the person, not the logs; "Not great" opens the support card.
- **Tone:** gentle, short, no exclamation marks, no "challenge".
- **Safety links:** monthly opt-in mood check, PHQ-2 plus GAD-2 (gaps S6; section 10); proposed mental-health red flags (section 5); support card always one tap away; safety links never expire when the low-period state turns off (mood review, fix 8); only 112 ships until Romanian helplines are confirmed by a person; medicine-linked weight explained neutrally, "worth raising with your prescriber", never a drug change.

### 3.3 Anxiety (`mood-anxiety.md` F3, F4, F6; new [N18], [N19])
- **Why specific:** movement helps anxiety (median effect −0.42, A, low-quality reviews) [M5]; compassion-based work helps (d 0.49, A, small samples) [M7]; numbers can soothe or frighten; health anxiety goes with distressing health searching (r 0.62, C) [N18], a reassurance loop kept going by intermittent reinforcement (C) [N19]. Anxiety-specific nutrition evidence is thin: mostly **C**.
- **Inside questions:** "Do numbers help you feel in control, or make you more worried?" (sets numbers on or the hide-numbers mode). "When Nouri spots something worth checking with a doctor, should it tell you straight away, or only when you ask?"
- **Goals:** process goals ("vegetables at lunch"); weight or calorie goals only if the person wants numbers.
- **Planning load:** predictable; same structure each week.
- **Reminders:** neutral text; never right after weighing; no alarming words.
- **Feedback and numbers:** weight as a 4-week trend, no daily dots; calm wording.
- **Possible causes (0003 part 1):** with "only when I ask", ordinary level-0 and level-1 possibilities wait in a "worth checking" list the person opens. They are shown one at a time, most likely first, with what is missing. Nouri does not repeat the same list on request within a day unless something new was reported. The list shows a count on the home screen, so nothing is hidden. This applies only to possibilities Nouri spots from logs; when the person raises a symptom themselves, they have asked, and the normal 0003 part 1 answer is given then. **Red flags and level 2–3 messages are never held back.** Removing the "when I ask" answer (or the approach, or the consent) shows every held item at once; nothing is dropped. (Design from [N18], [N19]; C. [N19]'s reinforcement loop is the authors' proposed model, not a measured finding, wave2 §1.1. Repeated reassurance keeps health anxiety going [Q20], [Q21], C.)
- **Possible-cause wording:** unambiguous; says what is likely and what is unlikely in plain words; no open phrases like "could be serious". People with health anxiety read ambiguous information as threat (g 0.67) wave2 [Q23] (C).
- **Pointer, not treatment:** "Talking therapy (CBT) helps health anxiety; your GP can refer you." CBT for health anxiety d 1.01 vs controls, holding at 12 months (14 RCTs) wave2 [Q22] (**A**). Shown in the approach's adapts screen, never in a notification.
- **Tone:** validate first; no "should".
- **Safety links:** GAD-2 ≥ 3 → level 1 card (mood F6); "the app makes me feel controlled" or anxiety about eating → the area 09 ED signals.

### 3.4 Bipolar disorder (`mood-anxiety.md` F9, F11)
- **Why specific:** more obesity and eating disorders (C) [M23]–[M25]; routine helps, too much or too little exercise may tip mood (C) [M26]; lithium raises weight (OR 1.89) [M18] (A/B); keep salt and fluid steady (area 06 A15, label by extract; [M18] says nothing on salt or fluid, wave2 §1.2–1.3); antipsychotic weight gain comes fast (A) [M19].
- **Inside questions:** medicines (0007); "Would fixed meal times help?"
- **Goals:** steady; no stretch goals; no "do more" pushes.
- **Planning load:** fixed meal times, opt-in ("Would fixed meal times help?"). Fixed meal times are a routine aid, part of a steady day, **not a treatment**: no trial of meal timing exists; regular meals "may be considered" within social-rhythm work wave2 [Q6], [Q7] (C); structured routine therapy helps generally [Q1] (A), [Q2] (B). **No time-restricted eating or fasting plans** offered in the bipolar approach, on lithium or not: time-restricted eating is "investigational" [Q6]; 45% relapsed in one small Ramadan cohort [Q10] (C; a tightening). On lithium (any person with lithium on the medicine list, approach or not): no fasting, time-restricted eating, very-low-calorie or low-salt plans (area 06 A15, label by extract, unverified); religious fasting days get "check with your prescriber first", because the risk is mood change from disrupted sleep and routine as much as blood level [Q8]–[Q11] (C). Orthodox food-type fasting with lithium was not searched; the same line applies if a fast cuts salt or fluid.
- **Reminders:** same time daily; never late at night.
- **Feedback:** calm; activity shown without "more is better".
- **Lapses:** binge eating after a high → the ED safety flow (area 09).
- **Safety links:** signs of a high (days of little sleep with lots of energy) → level 2; lithium toxicity signs → 112 (proposals, section 5); antipsychotic weight → weight-neutral habits early, prescriber prompt.

### 3.5 Alcohol use disorder, drinking less, or in recovery (`addiction.md` §1–3)
- **Why specific:** brief and digital advice cut drinking a little (−20 to −23 g/week, A) [X4], [X5]; substitution and problem solving carry the effect (B) [X5]; reduction goals are not worse than abstinence (B) [X10]; alcohol raises next-meal intake (d 1.03) [X12]; skipping food to drink goes with disordered eating (C) [X19]; withdrawal can be dangerous (C) [X14].
- **Inside question:** "What is your goal: drink less, or not at all?" The person chooses [X10].
- **Goals:** "drink less" = drink-free days or a weekly count the person picks, built with substitution and problem solving. "Not at all" = alcohol never appears in recipes, plans, swaps or chat.
- **Planning load:** one if-then plan for the most common drinking situation; "food before drinks"; a pre-chosen late-night option.
- **Reminders:** an optional cue before an event the person names. Never during or after drinking, never late at night.
- **Feedback:** counts and drink-free days, not alcohol calories; the person's own goal, no "you drink more than most people" [X9].
- **Streaks:** no "days sober" counter that resets; a cumulative "drink-free days this month" if asked.
- **Lapses:** a lapse, not a relapse; one next step; never "make up for it" with food.
- **Tone:** never "alcoholic", "addict", "clean", "relapse" about the person.
- **Safety links:** confusion, seizure, hallucinations or severe shaking after stopping or cutting down heavy drinking, or confusion with unsteady walking or eye problems in a heavy drinker → 112; morning drinking, drinking to stop shaking, failed attempts to cut down, wanting to stop after daily heavy drinking, or a positive AUDIT-C with a wish to stop → level 2 with "stopping suddenly can be dangerous" (proposals, addiction §3); "skip food to drink" → 4.4 check-in; past gastric bypass plus rising drinks → gentle check-in; alcohol with insulin or sulfonylureas → area 05 rule 7; never detox, thiamine or medicine advice; never say a GLP-1 drug will cut drinking.

### 3.6 Binge-eating disorder, and "food addiction" as the person's own words (gaps S1; `addiction.md` §1.8)
- **Why specific:** CBT and CBT-based self-help cut binge episodes (A, low-quality trials) [G3]; they start by building regular eating (C) [G8]; restriction and banning foods raise craving (03).
- **What 0003 already fixes:** a reported eating disorder forces numbers off and blocks deficits (0003 part 4.1–4.3). The binge-eating screen for weight goals is Nouri's own three questions (research/behaviour/conditions/binge-screen.md, reconciled decision; T1: a SCOFF item 1 "yes" stores it as positive); only a negative answer lets a weight-loss goal be offered. The approach works inside that. Behavioural weight loss is not harmful in BED trials [G5], [G7], so a clinician-set target can lift the deficit block (0003 part 7, 1b).
- **Inside question:** "Is a doctor or therapist helping you with this?" (if yes, Nouri follows their plan and says "set by your clinician").
- **Goals:** regular eating first (three meals and planned snacks); fewer loss-of-control episodes. Never a food ban.
- **Planning load:** regular anchors; no forbidden lists, no "detox".
- **Reminders:** meal anchors, inside the person's budget.
- **Feedback:** words only (forced by 0003); "regular-eating days" instead of intake.
- **Streaks and rings:** no streaks (0012: off when the ED gate applies); the ring counts regular-eating days.
- **Lapses:** a binge is a lapse; the next step is the next regular meal, never skipping one; self-compassion first (04 S3).
- **Tone:** reflects "food addiction" in the person's words without confirming it ("it feels hard to stop once you start") [X20].
- **"Food addiction" said, BED not reported:** binge-eating screen first. Positive → this approach's protections (0003). Negative → regular-eating anchors, urge-surfing (03 S5), and distance from one trigger food the person picks (03 S1).
- **Safety links:** purging, very low weight or feeling unwell → urgent care (area 09); trigger-food distance and tricky-moment prompts stay off while the ED gate applies (gaps S2).
- **Other eating disorders** (anorexia, bulimia, others) get no approach of their own: 0003 part 4 governs (numbers off, no deficit, point to an ED service).

### 3.7 Autism, ARFID and narrow eating (`other-and-model.md` A1)
- **Why specific:** ARFID in autistic groups about 11% in 3 small studies, very uncertain (3–36%); autism in people with ARFID about 1 in 6 (18 studies) [O1] (C; precision corrected, wave2 §1.4); ARFID is avoidance without weight or shape worry, so the SCOFF misses it (inference); its treatment is clinician-led exposure; evidence is uncontrolled (C) wave2 [Q12], [O33]; no adult RCT results yet [Q13] ([O32] is one uncontrolled arm and no longer cited as support, wave2 §1.4); nutrient gaps are common (32% in children; may be an overestimate) [O2]; autistic adults liked a "non-coercive, intuitive, and minimalist" app and felt strain from keeping up with its demands [Q16] (C).
- **Inside questions:** "Which foods are your safe foods?" "Any textures, smells, mixed foods or foods touching that you avoid?" "Would you like help widening your foods?" (default no).
- **Goals:** built from safe foods; nutrient goals met with safe foods first.
- **Planning load:** repeat safe meals; predictable weeks; sensory needs respected like allergies.
- **Reminders:** same time daily; plain, literal text; no repeated logins; nothing that piles up when skipped [Q16] (C).
- **Feedback:** nutrient gaps in words, with "ask your doctor about a blood test" (0003 part 1).
- **Lapses:** eating only safe foods is never a lapse.
- **Tone:** literal and concrete; no idioms or sarcasm. Metaphors are harder for autistic people in lab tasks (g −0.57; not significant when matched for language) [Q17] (C, indirect); the co-design check stays open (other-and-model Q9).
- **Widening, only if asked (default off):** one tiny step a week, chosen by the person, stop any time. No evidence that self-guided widening in an app helps or harms (wave2 §2.3; C). Kept off under the eating-disorder gate, before the eating questions are answered, under 18, with an adult BMI under 18.5 or unknown, with falling weight or intake, or while a 4.4 check-in is open; then "a clinician can help with widening foods" and the check-in comes first (0003 part 4.4, added 2026-12-17).
- **Safety links:** narrowing range with falling intake or weight → the 4.4 check-in **first**, never answered with "keep your safe foods" (autistic traits are raised in anorexia [O4]); one plain ARFID question at onboarding (proposal).

### 3.8 Quitting smoking (`addiction.md` §1.9, §1.12)
- **Why specific:** quitters gain about 4.7 kg at 12 months, most in 3 months (B) [X26]; heart risk still falls (C) [X30]; generic weight education may lower quitting (RR 0.66, low certainty) [X27].
- **Goals:** for 3 months after the quit date, no new deficit and weight goals paused by default; the person may keep a deficit within the 0003 floors.
- **Feedback:** weight as a smoothed trend only; fixed note "Some gain is common after quitting. Your heart is better off either way."
- **Reminders:** an optional cue at a craving time the person sets.
- **Safety links:** on clozapine or olanzapine → tell the prescriber (area 11 K4); Nouri signposts proven quit help, it is not a quit app [X38].

### 3.9 Smaller approaches (`other-and-model.md` A2–A4; `pain-fatigue.md`; `wave2-evidence.md` §1.5–1.6, §2.6–2.7)
- **Insomnia:** "more sleep" as an opt-in if-then goal (sleep extension cut intake by about 270 kcal/day, B) [O15]; **never sleep-restriction therapy** (clinician-guided; scope choice, C; [O13] shows it is the most active part of CBT-I and says nothing about harm, wave2 §1.5); no reminders in the person's own sleep window (design, C); never "eat earlier to sleep better" (no trial of meal timing for insomnia exists, wave2 [Q25]; late chronotypes eat less healthily, observational [Q24], C).
- **ME/CFS: "pace, don't push"** (`pain-fatigue.md` "What it means", ME/CFS rules 1–11). NICE NG206 [P1] (A guideline; C beneath, rationale [P2]): no exercise advice outside a specialist programme (1.11.9); no fixed incremental increases (1.11.14, box 4); activity "never automatically increased" (1.11.2); after a flare-up, a new baseline only once the person is stable (1.11.15–1.11.16). So Nouri never suggests exercise or more activity (from any approach or default), never schedules an increase, never prompts a return to an earlier level, and never asks for activity or heart-rate logging (1.11.7). A level the person sets is shown and only the person moves it ("set by your clinician" if so). The trials lean the other way ([O11], [O12], A, contested; [P11] C); Nouri follows NICE because it cannot see post-exertional crashes (C). No diet or supplement as a cure (1.12.15, 1.12.24; [P8], [P9], C). Low-effort meals by default (1.12.20). Dietitian note (level 1) for unintended weight loss, weight gain, a restrictive diet or being housebound (1.12.22, 1.17.10).
- **Chronic pain:** movement allowed, **opt-in**, sized by the person, may stay flat for good; Nouri never designs a programme and never raises it (NICE NG193 1.2.1–1.2.2 [P3], [P4], A; app rule C). Flare-up days use "Low energy today", never a lapse (1.1.15). No diet-for-pain claims (NG193 makes none [P3]; [P5] C). Never promise weight loss will fix pain [O9] (A pooled; C for "not in proportion"), [O10] (A; in knee OA, exercise alone matched weight loss plus exercise, low to moderate credibility). If a person has both, the ME/CFS rules win (pain-fatigue "Chronic pain" rule 7); an unanswered "which fits you" applies the ME/CFS rules (more protective, C).
- **Pain and other medicines:** neutral weight notes for gabapentin and pregabalin ([N4]–[N6]; pain [P10] A; meds [MW1], [MW3] A), methadone ([N7]; meds [MW12]–[MW16], C), tricyclics, duloxetine, SSRIs, mirtazapine, long-term oral steroids and valproate (meds §1); **none** for opioid painkillers (no evidence, [MW19] C), buprenorphine (unclear, [MW12], [MW17] C), short steroid courses or lamotrigine. Every note says "please don't change how you take it"; never a number when numbers are off; never another drug's name (0003 part 3).
- **Memory problems:** few fixed reminders with one-tap "done" (other-and-model A4, C); a reminder app gave a modest quality-of-life gain but no adherence benefit, with about 40% drop-out [Q26] (B); more use of a reminder app went with better everyday memory [Q27] (B); phone prompts raised on-time tasks from 56% to 93% in a 10-person laboratory task [Q28] (C). **No reminder for a meal already logged** (design, C; [O17], [O18] do not test it, wave2 §1.6). Choking, food sticking, new confusion, or forgetting meals with weight loss → level 2 (area 05; 0003 part 2.1, added 2026-12-17), never from missed reminders.

## 4. Combining approaches: the dimensions underneath

People often have more than one condition (ADHD goes with depression, moderate certainty, and eating disorders [H9]). Each approach above sets values on ten dimensions. The person never sees the dimensions; they see the approaches and the list of changes. One rule per dimension settles clashes. The rule for "protective" dimensions follows 0003 part 7: the stricter one wins.

| Dimension | Values set by approaches | Combining rule | Evidence |
|---|---|---|---|
| D1. Goal pace and type | normal; process only; no new goals in a low period; steady, no stretch; regular eating first; no deficit | **Most protective wins.** No deficit > no new goals > steady > process only > normal | 0003 part 7; mood F1; gaps S1 (A for BED treatment) |
| D1. Activity stance (`ActivityStance`, added 2026-12-17) | normal; no "more is better" (bipolar); no escalation, a movement goal only if the person picks and sizes it (chronic pain); no activity nudges at all (ME/CFS) | **Most protective wins.** The values are cumulative: each forbids everything the lower ones forbid. No activity nudges > no escalation > no "more is better" > normal | mood [M26] (C); pain [P3], [P4] (A); pain [P1] 1.11.2, 1.11.9, 1.11.14 (A guideline; C beneath) |
| D2. Planning load | horizon 1–3 days; anchor meals; ≤ 3 choices; predictable week | Shortest horizon, fewest choices; anchors from every approach kept | ADHD §3; mood table (C) |
| D3. Reminder style | events or fixed alarms; same time daily; best time of day; before an event | Fixed-time anchors win; an event anchor gets a fixed usual time (ADHD + bipolar → "breakfast at 08:00, after your dose") | ADHD [H5], [H6] (B lab); mood [M26] (C) |
| D4. Reminder count | offer up to 3; 0–1 in a low period; default | The person's own choice within 0–3 always rules. Offers above 1 are not made while any approach is in a low-period state | 0012; mood table (C) |
| D5. Feedback timing and form | immediate; words; trend only; no norms | Immediacy kept if any approach sets it; **form most protective** (words beat numbers; trend beats daily) | ADHD [H1] (B); 0003 part 4 |
| D6. Reward pressure | ring 3 of 7; streaks off or hidden; no resetting counters; no badges | Lowest ring threshold; streaks hidden if any approach hides them | 01 S4; addiction [X8] (C) |
| D7. Lapse script | plan-didn't-fit; one kind line; lapse not relapse; next regular meal | No compensation, always. BED script wins over all others. A drinking lapse with a binge goes to the binge-eating screen | 04 (A/B for the lapse model); gaps S1 |
| D8. Tone | short; gentle; literal; banned words | Union of banned words; shortest length; gentlest register; literal if any approach sets it | 05 S1; addiction §3 (C) |
| D9. Body signals and medicines | hunger check; appetite direction; dose anchors; quit window | Union of all checks and anchors | ADHD [H23] (B); mood [M1]; addiction [X26] |
| D10. Food range and substances | safe foods; alcohol absent; trigger-food distance | Union, except trigger-food distance is removed while the ED gate applies | 03 S1; gaps S2 |

**Combining notes (added 2026-12-17, phase 6b).**
- "No activity nudges" overrides every movement suggestion from any approach or default, including depression's movement suggestions (mood F3) and the chronic-pain movement goal. With both pain and ME/CFS, the ME/CFS value wins (pain "Chronic pain" rule 7).
- Food widening and trigger-food distance are both removed under the eating-disorder gate (gaps S2; exposure is clinician-led, [O33], wave2 [Q12]); widening is also removed under 18 and with an adult BMI under 18.5.
- Quiet sleep windows (insomnia) are a union: a minute is quiet if any window covers it. Weight-trend smoothing (anxiety, 4 weeks) takes the longest; it never touches the 0003 4.4 rapid-loss window.
- Banned words never filter safety copy: red-flag, level 2–3 and 112 messages are fixed text (0003 part 2).
- Model tags gain only dimension tags (for example `no_activity_nudges`, `no_fasting_plans`, `safe_foods_first`), never a condition name. Some tags hint at a condition; a privacy look is due before the model sees them (phase 6b spec, open question 8).

**Safety screens are always the union.** ADHD adds the binge-eating screen; depression adds the opt-in PHQ-2; alcohol adds AUDIT-C when relevant. None removes a screen.

**Worked examples.**
- **ADHD + depression:** event-anchored reminders, default 1, no offer of 3 while "low period" is on; immediate feedback in words; 1–3-day plans with three easy meals; ring 3 of 7; gentle and short. Hunger check plus "when did you last eat?" covers stimulant appetite and low-mood appetite together.
- **Alcohol + binge eating:** numbers off (0003); regular eating first; drink-free days counted, never alcohol calories; no trigger-food distance; any "skip a meal before drinking" → 4.4 check-in.
- **Autism + ADHD:** plans from safe foods, repeated; events at fixed times; literal, short messages; immediate feedback naming one nutrient gap in words.

**Clash that no rule settles → no ambiguity ships** (0003 part 7): the build check fails until the rules are fixed.

## 5. Safety: links to 0003

Safety keys on **symptoms, answers, medicines and age**, never on an approach. Approaches can add care, never remove it. ~~All items below are **proposals** from the four files; 0003 is unchanged until Daniel accepts them.~~ *Superseded 2026-12-16:* Daniel accepted them ("Accept all three"); they are in 0003 parts 2.1–2.3, 4.1 and 4.4. The wave-2 rows at the end of the table (2026-12-17) are tightenings added to 0003 under its ground rule that safety may be tightened, never loosened.

| Proposal | 0003 level or part | From | Grade |
|---|---|---|---|
| Mental-health red flags: plan or intent to end their life or harm themselves now, overdose → 112; thoughts of death, self-harm mentioned, PHQ-2 ≥ 3 twice in a row, rapid weight gain on an antipsychotic → level 2 (pause goals, reminders and win-back; crisis line; "talk to your GP or psychiatrist this week"); PHQ-2 or GAD-2 ≥ 3 once, "I've felt low for weeks", appetite or weight changed on a psychiatric medicine → level 1. If the full PHQ-9 is ever used, item 9 → level 2 whatever the total | part 2 | mood "Safety" | Asking is safe [M31] (B); screen accuracy [M10] (A), [M11] (B); levels C |
| Lithium with confusion, unsteady walking or coarse tremor after vomiting or diarrhoea → 112 | part 2 | mood; area 06 | C |
| Alcohol: confusion, seizure, hallucinations or severe shaking after stopping or cutting down heavy drinking; confusion with unsteady walking or eye problems in a heavy drinker → 112. Morning drinking, drinking to stop shaking, failed attempts to cut down, wanting to stop after daily heavy drinking, positive AUDIT-C with a wish to stop → level 2 | part 2 | addiction §3 | [X14]–[X16] (C) |
| Stimulant taken not as prescribed, or for appetite or weight → the 4.4 check-in and SCOFF re-screen | part 4.4 | ADHD §1.9 | [H29]–[H31] (C) |
| "Skip food to save calories for drinks" → the 4.4 check-in | part 4.4 | addiction [X19] | C |
| Past gastric bypass plus rising drinks → gentle check-in, "talk to your surgical team or GP" | level 1 | addiction [X33], [X34] | C |
| Narrowing food range with falling intake or weight → the 4.4 check-in first | part 4.4 | model B2 | [O4] (C) |
| One plain question for food avoidance not about weight (ARFID), because the SCOFF misses it | part 4.1 | model Q2 | No validated single item. C |
| Signs of a high (several days of little sleep with lots of energy, racing thoughts) → level 2 for **everyone**, whether or not bipolar disorder is reported. (Replaces the mood file's "in someone who reports bipolar", so that safety keys on symptoms, not on a label.) Fixed-rule matching will miss many; accepted, because the person's own plan and doctor remain the main safeguard | part 2 | mood F11; this file, [N12] | C |
| *Wave 2 (2026-12-17):* on lithium, no fasting, time-restricted eating, very-low-calorie or low-salt plans (absolute, by the medicine list); a religious fasting day → level 1 "check with your prescriber first" | part 3 | area 06 A15 (label by extract, unverified); wave2 §2.2 [Q8]–[Q11] | C |
| *Wave 2:* coughing or choking when eating, food sticking or pain swallowing, new or worse confusion, forgetting meals with weight loss → level 2 for everyone; never from missed reminders | part 2.1 | other-and-model A4; area 05 [R41], [R24]; [O16] | C |
| *Wave 2:* appetite or weight changed on a pain, antidepressant, steroid or antiseizure medicine → level 1; wants to stop or skip a medicine because of weight → level 1 "talk to them before changing anything"; fast gain with new leg swelling on a gabapentinoid or oral steroid → level 2 (raised from the proposed level 1; design, C); swelling with breathlessness → "see a doctor today" (unsourced; level to confirm in review); weight falling with low appetite on an opioid → level 1, or the 4.4 check-in with very low intake. A medicine never starts or raises a deficit | parts 2.1, 3 | meds §2–3: [MW1], [MW3] A; [MW4], [MW7], [MW19], [MW36] C | C (levels) |
| *Wave 2:* chronic pain or ME/CFS reported (not "chronic pain" only) with unintended loss, gain, a restrictive diet or housebound → level 1 dietitian note; loss over GLIM stays level 2 | part 2.1 | pain [P1] 1.12.22, 1.17.10 | A guideline; C consensus |
| *Wave 2:* food widening kept off under the ED gate, under 18, adult BMI < 18.5, falling weight or intake, or an open 4.4 check-in; the check-in first | part 4.4 | wave2 [Q12], [Q13]; [O33] | C |
| *Wave 2:* the anxiety "worth checking" hold applies only to level 0–1 possibilities spotted from logs; never a symptom the person raised, never level 2–3; the count stays visible; removing the preference releases every held item | part 2.3 | this file §3.3; wave2 [Q20], [Q21], [Q23] | C |
| *Wave 2:* no ordinary reminder inside the person's sleep window | 0012 quiet hours (a guard, not a level) | other-and-model A3, B6 | C |

**Rules that hold whatever approaches are on.**
- The eating-disorder gate overrides every approach (0003 part 4).
- No approach masks restriction: "safe foods", "low period", "lighter day on your medicine" and "appetite changed" never change the 4.4 alerts, the 4.2 floors or the weight-loss red flag.
- Suggestions never replace red flags. Hopelessness or self-harm words go to the red flags first.
- Silence is not a signal: missing logs never trigger a mental-health message on their own (gaps P2, S4).
- **No approach ships before its safety rule.** 0003 has no mental-health red flags yet (mood "Already covered"). So the depression, anxiety and bipolar approaches, the monthly mood check and the depression and anxiety suggestions in section 6 do not ship until the mental-health red flags are in 0003 part 2. The alcohol approach and the AUDIT-C path wait for the alcohol rules in the same way. The ADHD and "skip food to drink" items route through the existing 4.4 flow and do not block anything.
- Nouri never names, starts, stops or doses a medicine (0003 part 3).
- Only 112 ships until a person has called and confirmed each Romanian helpline (mood; area 11 section M).
- No approach may be used to raise engagement, for example more prompts for ADHD to get more opens (05 S8; AI Act Art. 5).

## 6. Conditions the person has not reported: the 0003 part 1 path

This is the "possible causes" stance of 0003 part 1 applied to these conditions. It is a **suggestion to see a doctor**, never a label and never a switch.

### 6.1 Rules
1. **Only from what the person logged or said.** Answers to opt-in checks, chat messages, "rough day" taps, alcohol logs, "lost control" tags. Never from silent sensing (phone use, location, opening times) [N13]–[N15], and never from missing logs alone (gaps G4).
2. **A differential, not a verdict.** "Here is what fits. Here is what is missing. Other things can cause this too. I can't examine you or run tests." Physical causes that look alike come with it (for example low mood and tiredness: also anaemia, thyroid problems, poor sleep; area 05).
3. **Always where to go.** A check to ask the doctor about, by name. Screening alone has no proven benefit without care behind it [N16], [N17].
4. **Serious possibilities always say "see a doctor"** (0003 part 1). Red flags (section 5) run first and win.
5. **Never switch an approach on.** After the message, Nouri may say: "If a doctor confirms this, you can tell Nouri, and it will adjust." The person decides.
6. **Not too often, for level 1 only.** At most one level-1 suggestion per possibility in 90 days, each with "don't suggest this again". People with the anxiety approach choose how these are shown (section 3.3). The 90 days is a design choice (C). **Level 2 and 3 messages (bipolar signs, memory problems or new confusion, the red flags) have no limit and no "don't suggest again"**: 0003 part 2 says they cannot be switched off.
7. **When a condition is uncommon, most positives are false alarms.** Example: if about 5% of adults have current major depression (an assumption, not sourced here), PHQ-2 ≥ 3 (sensitivity 0.72, specificity 0.85 [M10]) would be right about 1 time in 5; at the 10% seen in [M10]'s pooled studies, about 1 time in 3. This is why the wording says "worth checking", never "you may have".
8. **Never in notifications**, never visible to household members (0014).

### 6.2 What Nouri may suggest

| Possibility | What can prompt it | What Nouri may say to ask the doctor about | Level | Evidence |
|---|---|---|---|---|
| Depression | The person says they have felt low or lost interest for weeks; or ≥ 4 rough days in 14 **and** an opt-in PHQ-2 ≥ 3 | A depression check (often the PHQ-9) and blood tests for tiredness (full blood count, ferritin, thyroid) | 1; thoughts of death or self-harm → red flags | PHQ-2 (A) [M10]; area 05 (C) |
| Anxiety | The person describes constant worry; opt-in GAD-2 ≥ 3 | An anxiety check (often the GAD-7) | 1 | GAD-2 (B) [M11] |
| ADHD | The person describes **lifelong** trouble with focus, forgetting or impulsivity in several parts of life. Missed reminders or irregular logging never count | An adult ADHD assessment. "Doctors often start with a short questionnaire such as the WHO ASRS." Also say that poor sleep, low mood, anxiety and thyroid problems can look similar | 1 | ASRS good in the community [N8], [N9]; weak with other conditions [N10], [N11] (C). Not run in-app |
| Risky drinking | Alcohol logged on ≥ 2 evenings in 14, or the person mentions drinking (trigger is a design choice, C; addiction Q4) | An opt-in AUDIT-C in-app; if positive: brief feedback, the "drink less" goal on offer, and "talk to your GP". Dependence signs, or a positive AUDIT-C with a wish to stop → level 2 | 1–2 | AUDIT-C (A/B) [X1]–[X3] |
| Binge eating | ≥ 2 "lost control" tags in 14 days | The binge-eating screen (gaps S1). Positive: 0003 protections apply, GP or ED service suggested | 1 (0003 gate) | gaps S1 (C for the screen) |
| Bipolar disorder | The person describes days of little sleep with lots of energy, or racing thoughts | "See a doctor soon." No in-app screen | 2 | MDQ misses most cases in depressed people [N12] (A) |
| Autism or ARFID | Very narrow eating with stable weight, and the person asks why | Possible reasons (sensory sensitivity, ARFID, gut problems); "a doctor can assess this". No in-app screen. Falling weight → 4.4 first | 1 | [O3], [O26] (C) |
| Memory problems | The person reports forgetting meals or new confusion | "See a doctor soon" | 2 | area 05; model A4 |

If the person declines a level-1 check, Nouri does not ask again for 90 days and never brings it up in other messages. Level 2 and 3 rules still run. A positive binge-eating screen triggers 0003's protections by 0003 itself; that is a safety gate, not Nouri switching on an approach.

## 7. How a person opts in, sees and changes an approach

**Rule: self-report only. Never inferred.**
1. **Where:** onboarding, in the short conditions list (0002 Tier 0), with an optional line "Anything that affects how you'd like Nouri to work?"; settings at any time; or in chat ("I have ADHD") → "Would you like Nouri to adjust for ADHD? Here's what would change."
2. **Preview:** one screen lists every change in plain words, each with its own switch. The person keeps, changes or unticks each one, then starts. No proof of diagnosis is asked for (model [O27], [O28]; the changes are low-risk and safety keys on symptoms, not labels).
3. **Inside questions** are asked once at the start, then only when relevant.
4. **Seeing it:** a "How Nouri adapts to you" screen lists active approaches and each change, with "because you told Nouri about …" (model [O24]).
5. **Changing it:** any change or the whole approach off in one tap. A quiet "Still useful?" every 3 months, with 0012's quarterly check. State parts inside an approach ("low period") ask "still?" after 7 days, then turn off with a note after 7 more days without an answer. All periods are grade C.
6. **Without any condition:** everyday adjustments that 0012 and gaps already give everyone stay available (bad-day mode, quiet hours, hide-numbers mode, event reminders). Nobody needs a diagnosis to get them.

## 8. Data protection

Legal points not opened at source are **unverified**.
- **A reported condition is health data** (GDPR Art. 9). It sits under 0003 part 6's "conditions and medicines" consent switch. Without that consent, Nouri runs with defaults and stores nothing about conditions. The dimension values derived from it are health data too (indirect inference, CJEU C-184/20; **unverified**).
- **Store the least.** The condition and the person's choices for each change. No scores: PHQ-2, GAD-2, AUDIT-C, SCOFF and binge-eating answers are gates, never shown as a score or label (0003 part 4; mood F6; addiction §2).
- **Suggestions from patterns are profiling.** They are suggestions the person can ignore, which should keep them outside GDPR Art. 22 (interpretation; **unverified**). Explain them in the privacy notice. Each possibility has "don't suggest this again".
- **Withdrawal is one tap.** Turning the consent off deletes stored conditions and choices after a plain warning (Art. 7(3); **unverified** wording). Export includes them (0003 part 6).
- **Never in notifications**, and never on the lock screen (0012 §5).
- **The language model sees short tags** for active dimensions ("short", "gentle", "no_alcohol"), not the condition, unless the person chose to share it (0003 part 6; 0005).
- **Household (0014):** conditions and approaches are never visible to other members. A carer for someone with fading memory needs legal advice first.

## 9. How Nouri will know it works

No trial tests any of this in a nutrition app. With about 5 users, only large effects show (0012). Track per approach and per change: kept after 30 days; switched off (and which change); a 1–5 "this helps" rating at the quarterly check. Track suggestions made, declined and "don't suggest again". Any eating-disorder or compulsive-use flag in a user with an approach on triggers a review of that approach. Wording and timing variants may be self-experiments (0012 Q9), never safety rules.

## 10. Settled from the evidence, and what is left for Daniel

Under the ground rule (docs/decisions/README.md), open product choices are settled from the evidence. Daniel decides only where the evidence is silent and the choice is his: money, legal, irreversible steps, or changing an accepted decision. (Re-sorted in the review below.)

### 10.1 Settled from the evidence (not questions for Daniel)

1. **Which approaches ship first.** Ranked by three things: how common the condition is among likely users (adults with weight or health goals, 0002), how strong the evidence is that the condition changes the mechanism, and how much harm the approach prevents.

   | Approach | Likely users (sourced where possible) | Mechanism evidence | Harm prevented | Wave |
   |---|---|---|---|---|
   | Binge eating / "food addiction" | BED 14% and moderate binge eating 26% among adults seeking obesity treatment [G1] | A (low-quality trials) [G3] | Highest: stops deficit and ban advice that feed binges | 1, once the screen is chosen (gaps S1) |
   | Depression | Common; no Romanian figure sourced here | A (movement, activation) [M4], [G16] | High: no pushes in low periods; routes to people | 1, after the mental-health red flags (section 5) |
   | ADHD | About 10% of bariatric candidates (05 S9); obesity OR 1.55, BED OR 4.13 [G24], [G25] | A/B (stimulant appetite) [H10], [H12] | Medium: meal anchors on stimulant days; binge-eating screen | 1 |
   | Alcohol | No Romanian figure sourced here | B (reduction goals [X10]; brief advice A [X4]) | Medium: no "make up for it" with food; withdrawal routing | 1, after the alcohol red flags |
   | Quitting smoking | No Romanian figure sourced here | B (+4.7 kg at 12 months [X26]) | Medium: no deficit stacked on a quit; few changes to build | 1 |
   | Anxiety | Common; not sourced here | Mostly C | Low to medium: how possible causes are shown | 2, after the mental-health red flags |
   | Bipolar disorder | Rare | C (lithium rules already run from the medicine list, 0007) | Medium, mostly covered by medicine rules | 2 |
   | Autism, ARFID | About 1 in 9 autistic people have ARFID [O1] | C | Medium: the ARFID question goes in with the safety proposals anyway | 2 |
   | Insomnia, pain/ME-CFS, memory | Varies | B for sleep extension [O15]; A guideline for the ME/CFS and pain rules [P1], [P3]; C otherwise | Low to medium | 2 (~~after NICE NG206 and the pain-medicine research~~: both done 2026-12-17, `pain-fatigue.md`, `medicines-weight.md`) |

   Daniel named ADHD, depression and "addiction to fast food or alcohol"; the ranking reaches the same first wave on the evidence. Scope stays within 0002: these are adaptations, not new product areas.
2. **Do the safety proposals in section 5 tighten 0003?** Yes, every one. Each adds a trigger to an existing level or the 4.4 flow; none lowers a level, removes a rule or adds an exception. One was reworded so it keys on symptoms, not on a reported label (signs of a high → level 2 for everyone). They still need Daniel's yes, because 0003 is Accepted (10.2).
3. **Monthly mood check content:** PHQ-2 plus GAD-2 (4 items, opt-in), not PHQ-2 alone. GAD-2 accuracy is B [M11] and costs two taps. Licensing of the PHQ/GAD wording is unverified (research item, not a choice).
4. **AUDIT-C at onboarding or just in time:** just in time (after alcohol is logged on ≥ 2 evenings in 14, or mentioned). It keeps onboarding near its ~90-second target (behaviour/01 S11); no evidence favours asking everyone (addiction Q4).
5. **Suggestions from logged patterns** (other-and-model Q4, Q12): answered by Daniel's clarification, within the rules of section 6.
6. **Family members seeing a level-2 flag** (mood Q7): never. Conditions and suggestions are never visible to household members (0014; GDPR Art. 9).
7. **Romanian AUDIT-C, PHQ-2 and GAD-2** have no validated versions (addiction §1.1; mood [M33]). Following the SCOFF decision (0003 part 4.1), they are used as unvalidated gates, marked as such, with the original wording available.
8. **Bipolar "high" signals from free text will be missed often** (mood Q6). Accepted: the rule still catches clear statements, and the person's own plan and doctor stay the main safeguard.

### 10.2 Questions only Daniel can answer

1. **Add the section 5 safety rules to 0003?** 0003 is an accepted safety record, and changing it needs your yes. *Recommended: yes to all, as one amendment.* They only make Nouri more careful. Without the mental-health ones, 0003 has no rule for someone who says they want to end their life, and the depression, anxiety and bipolar approaches cannot ship.
2. **Who phones the Romanian helplines and services** (crisis line, alcohol, eating disorders, quit-smoking) to check each number and its hours? *Recommended: you, or a Romanian speaker you name, before wave 1 ships. Write down the date, number and hours, and re-check every year. Until then the app shows only 112.*
3. **Carer access for someone with memory problems.** This needs legal advice on consent when capacity fades. *Recommended: no carer access in version 1. Get legal advice before building any.*

**Still unresearched (for later research):** ~~NICE NG206 (ME/CFS) wording~~ (opened 2026-12-17, `pain-fatigue.md`; recommendation numbers to be confirmed by a second reader); opioid painkillers and weight in chronic pain (searched 2026-12-17: **no evidence**, `medicines-weight.md` F2); ~~SSRI appetite course (area 11 L2)~~ (closed, `medicines-weight.md` F4); prospective memory in adult ADHD; Romanian standard drink size; literal chat for autistic users; whether self-chosen adaptation beats assigned adaptation in apps; whether being told "this may be X, ask a doctor" by an app helps or harms.

---

## Premises

| Premise | Source | Status |
|---|---|---|
| Some conditions change the mechanism of eating behaviour (stimulants, quitting smoking, binge eating, alcohol) | ADHD [H10]–[H12]; addiction [X10], [X26]; gaps S1 | verified (abstracts, in sibling files) |
| The same diagnosis can need opposite help | mood [M1]; ADHD [H8] | verified (abstracts) |
| Combining modules beat separate per-diagnosis manuals | [N2] (abstract) | verified (one RCT, youth, clinician-delivered) |
| Dimensions handle overlap between diagnoses | [N1] (abstract) | verified as a conceptual claim (C) |
| Accommodating preferences lowers drop-out | model [O20] | verified (psychotherapy, not apps) |
| Tailoring effects are small | 05 S6 [13]; 01 [76] | secondary (existing files) |
| ASRS screener accurate in community samples | [N8], [N9] (abstracts) | verified (US samples) |
| ASRS specificity falls with other conditions and DSM-5 | [N10], [N11] (abstracts) | verified (one borderline-personality clinical sample; one French convenience sample) |
| MDQ misses most bipolar cases in depressed people without a known diagnosis | [N12] (abstract) | verified (meta-analysis) |
| App and sensor data cannot reliably detect depression | [N13], [N14], [N15] (abstracts) | verified (observational, heterogeneous) |
| Depression screening alone has no proven benefit | [N16], [N17] (abstracts); Thombs 2021 BMJ analysis not opened | verified for pregnancy/postpartum and cancer; general adults secondary |
| Possible-cause lists can feed health anxiety | [N18], [N19] (abstracts) | verified as association (C); effect of Nouri's wording unresearched |
| PHQ-2 positive predictive value about 1 in 5 in a small group | arithmetic from [M10] with an assumed 5% prevalence | assumption (prevalence unsourced) |
| Pregabalin and methadone raise weight | [N4]–[N7] (abstracts) | verified (epilepsy trials: share of people reporting weight gain; opioid-use-disorder studies) |
| Each feature change in section 3 helps | none | unresearched (grade C design choices) |
| The combining rules in section 4 are right | none | unresearched (design choice, C, follows 0003 part 7) |
| 90-day suggestion limit; 7 + 7 days for "low period" | none | unresearched (design choices, C) |
| Self-chosen adaptation beats assigned adaptation in apps | PubMed searched, none found | unresearched |
| Condition data and derived dimensions are Art. 9 data | CJEU C-184/20 | unverified (not opened) |
| Suggestions stay outside GDPR Art. 22 | interpretation | unverified |
| Safety proposals in section 5 | sibling files, each sourced there | proposals; 0003 unchanged |

## References (new in this file; PubMed abstracts, December 2026, no full texts)

- [N1] Kotov R, et al. The Hierarchical Taxonomy of Psychopathology (HiTOP): a dimensional alternative to traditional nosologies. J Abnorm Psychol 2017;126(4):454–477. PMID 28333488. doi:10.1037/abn0000258. **C** (conceptual review).
- [N2] Weisz JR, et al. Testing standard and modular designs for psychotherapy treating depression, anxiety, and conduct problems in youth: a randomized effectiveness trial. Arch Gen Psychiatry 2012;69(3):274–282. PMID 22065252. doi:10.1001/archgenpsychiatry.2011.147. 174 youths, 84 clinicians; modular beat usual care and standard manuals; standard manuals did not differ from usual care. **B.**
- [N3] Evans SC, et al. Effects of standard and modular psychotherapies in the treatment of youth with severe irritability. J Consult Clin Psychol 2020;88(3):255–268. PMID 32068426. doi:10.1037/ccp0000456. Secondary analysis of [N2], n = 81. **C.** (Opened in the earlier draft today; not re-opened.)
- [N4] Gil-Nagel A, et al. Add-on treatment with pregabalin for partial seizures: pooled data analysis of four randomised placebo-controlled trials. Seizure 2009;18(3):184–192. PMID 18951818. doi:10.1016/j.seizure.2008.09.004. 807 on pregabalin; weight gain **reported by** 5.4–17.1% of patients across doses, apparently dose-related (a share of people, not a percentage of body weight). **B.** (A correction exists; not opened.)
- [N5] Panebianco M, et al. Pregabalin add-on for drug-resistant focal epilepsy. Cochrane Database Syst Rev 2022;3:CD005612. PMID 35349176. doi:10.1002/14651858.CD005612.pub5. **A.** (Opened in the earlier draft today; not re-opened.)
- [N6] Uthman BM, et al. Long-term add-on pregabalin treatment in patients with partial-onset epilepsy: pooled analysis of open-label clinical trials. Epilepsia 2010;51(6):968–978. PMID 20345940. doi:10.1111/j.1528-1167.2010.02532.x. **C.** (Opened in the earlier draft today; not re-opened.)
- [N7] Manza P, et al. Sex differences in weight gain during medication-based treatment for opioid use disorder. Drug Alcohol Depend 2022;238:109575. PMID 35868182. doi:10.1016/j.drugalcdep.2022.109575. BMI +2.2 to +5.4 after ≥ 1 year of methadone (4 studies, n = 362); no change in 12 weeks of buprenorphine. **C.**
- [N8] Kessler RC, et al. The World Health Organization Adult ADHD Self-Report Scale (ASRS): a short screening scale for use in the general population. Psychol Med 2005;35(2):245–256. PMID 15841682. doi:10.1017/s0033291704002892. 6-item screener vs blind clinical rating, n = 154 from the US NCS-R, oversampling people reporting childhood ADHD: sensitivity 68.7%, specificity 99.5%. **C** (one validation sample).
- [N9] Kessler RC, et al. Validity of the WHO Adult ADHD Self-Report Scale (ASRS) Screener in a representative sample of health plan members. Int J Methods Psychiatr Res 2007;16(2):52–65. PMID 17623385. doi:10.1002/mpr.208. n = 668; AUC 0.90; test-retest 0.58–0.77. **C.**
- [N10] Weibel S, et al. Screening for ADHD in borderline personality disorder. J Affect Disord 2018;226:85–91. PMID 28964997. doi:10.1016/j.jad.2017.09.027. n = 317; sensitivity 72.8%, specificity 43.9%, PPV 38.5%. **C.**
- [N11] Caci H, et al. Validation and bifactor structure of the French Adult ADHD Symptoms Rating Scale v1.1 (ASRS). Encephale 2024;50(1):68–74. PMID 36641267. doi:10.1016/j.encep.2022.11.007. n = 105; all scoring methods worse with DSM-5 criteria. **C.**
- [N12] Wang HR, et al. The validity of the Mood Disorder Questionnaire for screening bipolar disorder: a meta-analysis. Depress Anxiety 2015;32(7):527–538. PMID 26010478. doi:10.1002/da.22374. 21 studies; sensitivity 0.62, specificity 0.85 overall; 0.37 and 0.88 where known bipolar disorder was excluded. **A** (diagnostic accuracy).
- [N13] Lee H, et al. The role of digital biomarkers in physiological signal-based depression assessment: systematic review and meta-analysis. J Med Internet Res 2026;28:e76432. PMID 41926632. doi:10.2196/76432. 132 studies; sleep onset +4.75 min, activity SMD −0.71 with wide prediction intervals; "no single marker is sufficient". **C.**
- [N14] Terhorst Y, et al. The relation between passively collected GPS mobility metrics and depressive symptoms: systematic review and meta-analysis. J Med Internet Res 2024;26:e51875. PMID 39486026. doi:10.2196/51875. 19 studies; strongest r = −0.25 (distance); 79% underpowered; possible publication bias. **C.**
- [N15] Cornet VP, Holden RJ. Systematic review of smartphone-based passive sensing for health and wellbeing. J Biomed Inform 2018;77:120–132. PMID 29248628. doi:10.1016/j.jbi.2017.12.008. 35 studies, median n = 15; privacy and method problems. **C.**
- [N16] Thombs BD, et al. Depression screening and patient outcomes in pregnancy or postpartum: a systematic review. J Psychosom Res 2014;76(6):433–446. PMID 24840137. doi:10.1016/j.jpsychores.2014.01.006. No well-conducted RCT shows benefit. **C** (absence of evidence).
- [N17] Meijer A, et al. Depression screening and patient outcomes in cancer: a systematic review. PLoS One 2011;6(11):e27181. PMID 22110613. doi:10.1371/journal.pone.0027181. No RCT of screening on outcomes. **C.**
- [N18] McMullan RD, et al. The relationships between health anxiety, online health information seeking, and cyberchondria: systematic review and meta-analysis. J Affect Disord 2019;245:270–278. PMID 30419526. doi:10.1016/j.jad.2018.11.037. 20 studies, n = 7,373; r = 0.34 (searching), r = 0.62 (cyberchondria). **C.**
- [N19] Schenkel SK, et al. Conceptualizations of cyberchondria and relations to the anxiety spectrum: systematic review and meta-analysis. J Med Internet Res 2021;23(11):e27835. PMID 34792473. doi:10.2196/27835. r = 0.63 with health anxiety; a safety behaviour kept by intermittent reinforcement. **C.**
- [N20] Gosling CJ, et al. Benefits and harms of ADHD interventions: umbrella review and platform for shared decision making. BMJ 2025;391:e085875. PMID 41297970. doi:10.1136/bmj-2025-085875. Adults: atomoxetine, CBT and methylphenidate at least moderate certainty; no high-certainty long-term evidence. **A.**

**Not opened (unverified):** Thombs 2021 BMJ "Does depression screening in primary care improve mental health outcomes?" (PMID 34281908; no abstract); CJEU C-184/20; GDPR Art. 7(3) and Art. 22 text; NICE NG206.

**Status.** This synthesis had an independent review on 16 December 2026 (below). The four source files have (see their Review sections). Their need tables (`adhd.md` §2, `mood-anxiety.md` "Needs, not labels", `addiction.md` §2, `other-and-model.md` B2) are now read as the building blocks of the approaches and dimensions above; where they let a pattern "switch on" a need, this file's rule wins: patterns lead to suggestions, never switches.

---

## Review (independent, adversarial; 16 December 2026)

**Method.** Read this file and 0015 against the four condition files (with their Review sections), 05 S9, gaps.md, 0003, 0012 and the ground rule in docs/decisions/README.md. Re-opened as PubMed abstracts: [N1], [N2], [N4], [N7], [N8]–[N20], and from the sibling files [O20], [O26], [O34], [M10], [M11], [X10], [X26], [H12]. One PubMed search for Romanian smoking and alcohol prevalence (search terms only); nothing usable was opened. No full texts. Nothing personal was sent anywhere.

**Daniel's framing holds.** Nouri never diagnoses or labels. A reported diagnosis leads to an opt-in approach, shown change by change, each changeable, approaches combinable. For unreported conditions, section 6 follows 0003 part 1: what fits, what is missing, "I can't examine or test", the check to ask a doctor about, "see a doctor" for serious possibilities, never a switch. Every 0003 rule (red flags, ED gate, floors, 4.4 alerts, medicines line, consent) still wins.

**Citations.** Every re-opened PMID exists and matches its authors, journal and year. Numbers match the abstracts, except as fixed below.

**Fixed in place.**
1. **Safety: the 90-day limit and "don't suggest this again" could silence level-2 messages** (bipolar signs, memory problems or new confusion are level 2 in section 6.2). That would have weakened 0003 part 2, whose red flags "cannot be switched off". Both now apply to level 1 only (6.1 rule 6 and the note under 6.2; 0015 decision 5).
2. **Safety: 0003 has no mental-health red flags yet**, yet the depression approach, the mood check and the depression suggestions leaned on them. Added a rule: no approach ships before its safety rule (section 5; 0015 decision 6).
3. **Safety keyed on a label.** "Signs of a high in someone who reports bipolar → level 2" contradicted "safety keys on symptoms, never on an approach". Merged with the unreported-bipolar row: signs of a high → level 2 for everyone.
4. **Safety proposals under-copied from the sources.** Alcohol "withdrawal signs → 112" was broader and vaguer than addiction §3 (level 3 only for confusion, seizure, hallucinations, severe shaking, or Wernicke-type signs; shaking that drinking relieves is level 2). The mood file's level-2 "rapid weight gain on an antipsychotic", level-1 "appetite or weight changed on a psychiatric medicine" and "felt low for weeks", the PHQ-9 item 9 rule, and addiction's "positive AUDIT-C with a wish to stop → level 2" were missing. All restored (sections 3.5, 5, 6.2).
5. **Anxiety "only when I ask"** could have read as hiding 0003 part 1 output. Now it covers only possibilities Nouri spots from logs, shows a visible count, and never applies when the person raises a symptom themselves.
6. **"Goals stay" contradicted the approaches**: depression's "no deficit while appetite is low" and quitting smoking's 3-month pause are approach-set limits, while section 1 said only 0003 can block a goal. Reworded: approaches may set a gentler, changeable default pace; only 0003 blocks outright. Depression's safety links now never expire with the "low period" state (mood review fix 8).
7. **[N4] misread.** 5.4–17.1% is the share of people who *reported* weight gain on pregabalin, not a percentage of body weight. Fixed in "New here", Premises and References.
8. **[N10], [N11] overgeneralised.** "People with another condition" was one borderline-personality sample; [N11] is a French convenience sample, not a clinical one. [N8] oversampled people reporting childhood ADHD. Fixed. Conclusions unchanged (still name, never run).
9. **0015 overstated [X10].** "Reduction goals are as good as abstinence" became "did no worse in 5 RCTs; non-randomised studies favoured abstinence unless goal-specific support was given".
10. **A counterweight was left out.** [O34]: transdiagnostic therapy matched disorder-specific therapy, so condition-only features are justified only where the mechanism differs. Added to section 2 and 0015 premises.
11. **Smaller points.** "Silence is not a signal" cited "gaps G4" (G4 is a BED reference); now gaps P2, S4. "Low numbers" in 6.1 rule 7 meant low prevalence, not small groups; reworded, with the PPV at [M10]'s own 10% prevalence (about 1 in 3). "App data cannot detect" softened to "cannot reliably detect" ([N13] says no single marker is sufficient). The binge-eating screen is run because 0003 and gaps S1 require it, not because its accuracy is shown (0015 decision 5).
12. **Questions re-sorted under the ground rule** (section 10). Settled from the evidence: shipping order (ranked by prevalence among likely users, mechanism evidence and harm prevented), whether the safety proposals tighten 0003 (yes, all), mood check content, AUDIT-C timing, household visibility, accepted bipolar misses. Left for Daniel: accepting the 0003 amendment, who phones the helplines, carer access and legal advice.

**Checked and left as they were.** Grades in sections 2–4 match the sibling files after their reviews. The approaches in section 3 match the four files' feature tables. Combining rules in section 4 follow 0003 part 7. 0012 defaults (1 reminder by default, 0–3 by choice; streaks off under the ED gate) are respected; the 3-of-7 ring inside approaches is consistent with 0012's open ring question. Data points in section 8 stay marked unverified where not opened.

**Still open.** Prevalence of drinking, smoking and depression among Nouri's likely users in Romania was not sourced (the ranking does not depend on it: wave 1 holds either way). Binge-eating screen choice and licence (gaps S1). PHQ/GAD licensing. Everything in "Still unresearched" above.

**Verdict: sound after fixes.** The model (opt-in condition approaches over shared dimensions, plus 0003 part 1 suggestions for unreported conditions) follows the evidence and Daniel's framing. Before the fixes, two points would have weakened 0003 (level-2 messages could be silenced; a depression approach could ship with no mental-health red flags). Both are fixed. 0015 can go to Daniel with three questions.

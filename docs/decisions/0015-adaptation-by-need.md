# 0015. Adapting Nouri to a condition the person reports

- **Status:** Accepted (2026-12-16). Drafted 2026-12-16, revised the same day after Daniel's clarification, independently reviewed the same day (see the Review section of research/behaviour/conditions/README.md); Daniel answered the three questions below with "Accept all three" (2026-12-16).
- **Depends on:** 0002 (scope, onboarding), 0003 (safety boundary, especially part 1), 0005 (rule engine decides, the model speaks), 0007 (medicine list), 0009 (storage), 0012 (behaviour change), 0014 (household), research/behaviour/conditions/ (README plus four condition files)

## What we are deciding
Daniel (2026-12-16): some conditions change how the app should behave, because the behaviour science differs (ADHD, depression, addiction to fast food or alcohol). No hard-coded categories. Clarified the same day: "there is a difference between diagnosing somebody and adapting for their specific needs." Nouri never diagnoses. If a person reports an existing diagnosis, Nouri switches to the structural approach the evidence supports for that condition, so the person keeps their goals. When answers or logs fit a condition the person has not reported, Nouri may suggest a check with a doctor, as 0003 part 1 allows. This record decides how approaches are chosen, combined, kept safe and stored.

## What matters (criteria)
1. **Safety first** (0003): no approach may weaken a red flag, the eating-disorder gate, the calorie floors or the 4.4 alerts.
2. **Behaviour evidence** (ground rule, docs/decisions/README.md): change structure where the science shows the condition changes the mechanism; say plainly where a change is only a design choice.
3. **The person stays in control:** self-report only; every change visible and changeable; no label put on anyone.
4. **Goals stay:** an approach changes how Nouri helps, not whether the person can pursue their goal (only 0003 can block a goal).
5. **Privacy:** a condition is health data (GDPR Art. 9); collect the least.
6. **Small and testable:** tailoring effects are small, and Nouri has about 5 users.

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| Some conditions change the mechanism: stimulants cut daytime appetite (children RR 3.66; adults RR 1.77); quitters gain about 4.7 kg in a year; reduction goals for alcohol did no worse than abstinence goals in 5 RCTs (non-randomised studies favoured abstinence unless goal-specific support was given); binge eating is treated by building regular eating | conditions/adhd.md [H10], [H12]; addiction.md [X26], [X10]; behaviour/gaps.md S1 [G3] | verified (abstracts; A–B) |
| The same diagnosis can need opposite help (depression: 45% eat less, 16% eat more) | mood-anxiety.md [M1]; adhd.md [H8] | verified (abstracts; C) |
| Combining evidence-based modules beat separate per-diagnosis manuals and usual care | conditions/README.md [N2] (Weisz 2012, PMID 22065252) | verified (abstract; B, one RCT, youth, clinician-delivered) |
| Transdiagnostic therapy for anxiety and depression matched disorder-specific therapy (4 comparisons), so condition-only features are justified only where the mechanism differs | other-and-model.md [O34] (PMID 26094079) | verified (abstract; C for the comparison) |
| Dimensional models handle overlap between diagnoses better than categories | conditions/README.md [N1] (Kotov 2017, PMID 28333488) | verified (abstract; C) |
| Accommodating people's preferences lowers drop-out (OR 1.79) and improves outcomes (d 0.28) | other-and-model.md [O20] (PMID 30091140) | verified (abstract; A, psychotherapy not apps) |
| Tailoring adds only a small effect (r = 0.074); LLM style-tailoring added nothing | behaviour/05 S6 [13]; 01 [76] | secondary (existing files) |
| Short screens are accurate enough to suggest a doctor's check: PHQ-2 ≥3 (0.72/0.85), GAD-2 ≥3 (0.76/0.81), AUDIT-C (0.70–0.85) | mood-anxiety.md [M10], [M11]; addiction.md [X1]–[X3] | verified (abstracts; A/B) |
| Self-report ADHD and autism screens are weak outside research samples (ASRS specificity 43.9% in borderline personality disorder; AQ-10 poor in referrals); the bipolar MDQ misses 63% in depressed people without a known bipolar diagnosis | conditions/README.md [N10], [N11], [N12]; other-and-model.md [O26] | verified (abstracts; A for MDQ, C otherwise) |
| App and sensor data cannot reliably detect depression | conditions/README.md [N13]–[N15] | verified (abstracts; C) |
| Screening alone has no proven benefit without care behind it | conditions/README.md [N16], [N17] | verified for pregnancy and cancer (abstracts; C); general adults secondary |
| Possible-cause lists can feed health anxiety (cyberchondria r = 0.62) | conditions/README.md [N18], [N19] | verified as association (C) |
| Each feature change in an approach helps (e.g. 3-of-7 ring, event reminders, 3-month quit window) | none | unresearched (grade C design choices) |
| The ten combining rules are right; 90-day suggestion limit; 7 + 7 days for a "low period" | none | unresearched (design choices, C) |
| Self-chosen adaptation beats assigned adaptation in apps | PubMed searched 2026-12-16, nothing found | unresearched |
| Condition data and what is derived from it are Art. 9 data (CJEU C-184/20) | other-and-model.md B4 | unverified (judgment not opened) |
| Suggestions from patterns stay outside GDPR Art. 22 | interpretation | unverified |

## Options
### A. Fixed condition modes ("ADHD mode")
For: simple to explain; matches the condition-specific mechanisms. Against: fixed packages ignore that the same label needs opposite help [M1]; stacking two modes gives contradictions; per-diagnosis manuals did worse than combined modules [N2]. Rejected as fixed packages; its strength is kept in option D.

### B. Needs only, with conditions as hints (the first draft of this record)
For: anyone can use any adaptation; stores less. Against: Daniel wants the evidence-based approach for a reported condition, not a list of switches to assemble; the person carries the design work; condition-specific evidence (stimulants, quitting smoking, binge eating, alcohol goals) gets diluted. Rejected as the main model; kept as the hidden combining layer in option D.

### C. Nouri infers conditions and adapts automatically
For: no effort from the person. Against: app data detect depression poorly [N13]–[N15]; ADHD and autism screens fail in real settings [N10], [O26]; it labels people and profiles health data silently. Rejected.

### D. Condition approaches chosen by the person, combined through shared dimensions, plus 0003 part 1 suggestions for unreported conditions
For: uses each condition's specific evidence; the person chooses and can change every element [O20], [O24]; inside questions handle "same label, different needs" [M1]; dimensions make several approaches combine without clashes [N1], [N2]; suggestions follow the accepted 0003 part 1 stance. Against: more rules to build and test; every feature change is still grade C; suggestions in a small group are often false alarms (PHQ-2 PPV about 1 in 5 at an assumed 5% prevalence).

### E. No adaptation beyond 0012 defaults
For: nothing new to build. Against: ignores clear mechanisms and Daniel's request. Rejected.

## Decision (accepted 2026-12-16)
**Option D**, as set out in research/behaviour/conditions/README.md. In short:
1. **Approaches, one per reported condition:** ADHD; depression; anxiety; bipolar disorder; alcohol use disorder, drinking less or in recovery; binge-eating disorder (and "food addiction" in the person's own words); autism, ARFID and narrow eating; quitting smoking; smaller ones for insomnia, chronic pain or ME/CFS, and memory problems. Each sets goals, planning load, reminders, feedback and numbers, rings and streaks, lapse handling, tone and safety links (README §3). Other eating disorders get no approach: 0003 part 4 governs.
2. **Self-report only.** Onboarding (0002 Tier 0 conditions list), settings, or chat. A preview lists every change, each with its own switch; no proof is asked. A "How Nouri adapts to you" screen explains each change. One tap off. "Still useful?" every 3 months. Never inferred, never switched on by Nouri.
3. **Goals stay.** Approaches change how Nouri helps. An approach may set a gentler default pace (for example no new deficit for 3 months after quitting smoking), shown in the preview and changeable by the person. Only 0003 blocks a goal outright (for example no deficit with binge-eating disorder, unless a clinician sets one, 0003 part 7).
4. **Combining.** Ten hidden dimensions (goal pace, planning load, reminder style, reminder count, feedback, reward pressure, lapse script, tone, body signals and medicines, food range and substances), each with one combining rule. For numbers, goals, food restriction and activity, the more protective value wins (0003 part 7). Safety screens are always the union. An unresolved clash fails the build (0003 part 7).
5. **Unreported conditions (0003 part 1).** Only from what the person logged or said, never from silent sensing or missing logs. A differential ("what fits, what is missing, other causes, I can't examine or test"), always with the check to ask a doctor about (README §6.2); serious possibilities say "see a doctor". At most one level-1 suggestion per possibility in 90 days, with "don't suggest this again"; level 2 and 3 messages have no limit and cannot be silenced (0003 part 2). In-app checks only where accurate enough (PHQ-2, GAD-2, AUDIT-C) or where 0003 and gaps S1 already require one (the binge-eating screen); ADHD, autism and bipolar screens are named, never run. People with the anxiety approach choose whether level-1 suggestions that Nouri spots from logs wait in a visible list until they open it; symptoms they raise themselves get the normal answer, and red flags never wait.
6. **Safety keys on symptoms, answers, medicines and age, never on an approach.** No approach changes the 4.4 alerts, the 4.2 floors, forced numbers-off or red flags. The additions to 0003 listed in README §5 (each only adds a trigger, checked in review) were accepted by Daniel on 2026-12-16 and are now in 0003 parts 2.1–2.3, 4.1 and 4.4. **No approach ships before the safety rule it depends on:** the depression, anxiety and bipolar approaches, the monthly mood check and the mental-health suggestions wait for the mental-health red flags; the alcohol approach and AUDIT-C path wait for the alcohol rules.
7. **Data.** Conditions sit under 0003 part 6's "conditions and medicines" consent switch. Screen answers are gates, never scores. Nothing in notifications. The language model sees dimension tags, not the condition. Household members never see conditions. Withdrawing consent deletes them. *Clarified 2026-12-17 (a tightening, 0003 part 6):* withdrawing consent, or unticking a condition, also deletes everything derived from it. A reported binge-eating disorder's eating protections stay only if the person confirms them on screen as an eating answer ("yes" to the eating-disorder question, a safety answer always kept and disclosed before consent); otherwise 0003 part 4.1's declined-screen route applies.
8. **Measure.** Per approach and per change: kept at 30 days, switched off, a 1–5 "this helps" rating; suggestions made and declined; review an approach if an eating-disorder or compulsive-use flag appears.
9. **Order of shipping (settled from the evidence, README §10.1):** wave 1 is binge eating (once the screen is chosen), depression, ADHD, alcohol and quitting smoking, each behind its safety rule; wave 2 is anxiety, bipolar disorder, autism/ARFID and the smaller approaches (pain and ME/CFS after NICE NG206 and the pain-medicine research).

Main reason: the evidence shows that some conditions change the mechanism behind eating behaviour, so a reported condition deserves its own evidence-based structure; building those structures from shared dimensions keeps them combinable and changeable, and safety stays in 0003 where no approach can switch it off.

## Questions for Daniel: answered 2026-12-16 ("Accept all three")
1. **Add the safety rules in README §5 to 0003?** **Answer: yes, all of them, as one change.** Added to 0003 on 2026-12-16 (parts 2.1 red flags, 2.2 helplines, 2.3 rules for any approach, 4.1 ARFID question, 4.4 check-in triggers), with sources and grades. Nothing in 0003 was removed or loosened.
2. **Who phones the Romanian helplines and services** (crisis, alcohol, eating disorders, quit-smoking) to confirm each number and its hours? **Answer: Daniel, or a Romanian speaker he names, before wave 1 ships.** Record the date, number and hours; re-check every year. Until then the app shows only 112 (0003 part 2.2; task in TASK.md).
3. **Carer access** for someone with memory problems. **Answer: no carer access in version 1; legal advice before building any.**

Settled from the evidence, not questions (README §10.1): which approaches ship first; that the safety proposals tighten 0003; the monthly mood check is PHQ-2 plus GAD-2, opt-in; AUDIT-C is offered just in time, not at onboarding; household members never see conditions or flags; missed bipolar signals from free text are accepted. Settled by precedent: Romanian AUDIT-C, PHQ-2 and GAD-2 are used as unvalidated gates, marked as such, as decided for the SCOFF (0003 part 4.1).

## Consequences
- **Easier:** a person with ADHD, depression, an alcohol goal or binge eating gets a structure built for them without assembling it; several conditions combine predictably; new conditions add an approach on the same dimensions, not new code paths.
- **Harder:** each approach needs rule-engine work (0005), Romanian and English copy, and CI persona tests (0010) proving that no approach or combination weakens a 0003 rule; the suggestion texts need the same red-flag test set (0012 answer 11).
- **Next:** (questions answered and 0003 amended, 2026-12-16) Daniel or a named Romanian speaker phones the helplines before wave 1; carer access stays out of version 1; 0002's Tier 0 conditions list gains the optional line; 0011 designs the preview and "How Nouri adapts to you" screens; 0009 stores conditions and choices under the consent switch; the open research items (NICE NG206, opioid painkillers and weight, SSRI appetite, prospective memory in adult ADHD, literal chat for autistic users) are researched before the approaches that depend on them ship. The README has had its independent review (2026-12-16, verdict in its Review section).
- **Revisit when:** a trial of condition-adapted or self-chosen adaptation in a health app is published; any user with an approach on shows an eating-disorder or compulsive-use flag; a change is switched off by most users who get it; suggestions are mostly declined; Nouri goes beyond the private group (then re-check the GDPR points at source and MDR Rule 11 for the suggestion feature, 0003 part 1).

## Habit-reduction goals: sugar, caffeine, fast food (Daniel, 2026-12-16)
Daniel: support also "things like sugar addiction and coffee addiction, fast food addiction".
- These are **goals anyone can choose** ("cut down on sweets / sweet drinks", "cut down on coffee", "less fast food"), not diagnoses. Nouri reflects the person's own words ("it feels hard to stop") without confirming an addiction (conditions/addiction.md §1.8).
- **Already covered:** sugar and fast food under "Some foods are hard to stop" (conditions/addiction.md table, README §3.6): binge-eating screen first; if positive, the binge-eating pathway wins (no deficit, no food distance, 0003); if negative, regular-eating anchors, distance from one self-chosen trigger food, urge-surfing. Never a forbidden list or "detox".
- **Not yet researched:** caffeine reduction (tapering vs stopping, withdrawal headache and sleep, EFSA limits from area 01 R18–R20, pregnancy ≤200 mg), sugary-drink reduction and fast-food frequency reduction as behaviour-change goals (swap and implementation-intention evidence). *Corrected 2026-12-16 (Daniel):* not part of phase 6, which keeps its original goal. These goals are their own phase (phase 8, branch `claude/phase-8-habits`): research first, connected to the behaviour-science research (research/behaviour/), then built opt-in and changeable, with the eating-disorder gate overriding. Every gap found in an existing phase goes to a separate phase the same way.
- **Researched 2026-12-16 (phase 8):** research/behaviour/habits.md (two independent fact-check passes, "sound after fixes"). Outcome for the build: caffeine ships once its headache red flags are in 0003; the sweets, sweet-drink and fast-food goals are built but stay off in the family build until a binge-eating screen exists in both languages (0003 part 2.3). Design: docs/phases/phase-8-habits-design.md.

# 0015. Adapting Nouri to a person's needs (not to diagnoses)

- **Status:** Proposed (drafted 2026-12-16). Not accepted: nothing is built on it yet.
- **Depends on:** 0003 (safety boundary), 0005 (rule engine decides, the model speaks), 0007 (medicine list), 0009 (storage), 0012 (behaviour change), 0014 (household), research/behaviour/conditions/ (README plus four condition files)

## What we are deciding
Daniel (2026-12-16): some conditions change how the app should behave, because the behaviour science differs (ADHD, depression, addiction to fast food or alcohol). He does not want hard-coded categories; ideally a needs-based adaptation. This record decides how Nouri adapts, who switches it on, how safety stays intact, and how the data is handled.

## What matters (criteria)
1. **Safety first** (0003): no adaptation may weaken a red flag, the eating-disorder gate, the calorie floors or the 4.4 alerts.
2. **Behaviour evidence** (ground rule, docs/decisions/README.md): adapt where the science shows people differ, and say plainly where it is only a design choice.
3. **The person stays in control**: nothing switched on or off silently; no label put on anyone.
4. **Privacy**: adaptation data is health data (GDPR Art. 9); collect the least.
5. **Small and testable**: tailoring effects are small, and Nouri has about 5 users.

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| The same diagnosis can need opposite help (depression: 45% eat less, 16% eat more; ADHD: binge and restrictive eating) | research/behaviour/conditions/mood-anxiety.md [M1]; adhd.md [H8] | verified (abstracts; C) |
| Severity, not the label, decided who needed guided help in depression | other-and-model.md [O19] (Karyotaki 2021, PMID 33471111) | verified (abstract; A) |
| A modular, problem-led therapy beat per-diagnosis manuals and usual care | conditions/README.md [N2] (Weisz 2012, PMID 22065252) | verified (abstract; B, one RCT in youth, clinician-delivered) |
| Dimensional models handle comorbidity and unstable diagnoses better than categories | conditions/README.md [N1] (Kotov 2017, PMID 28333488) | verified (abstract; C, conceptual) |
| Accommodating people's preferences lowers drop-out (OR 1.79) and improves outcomes (d 0.28) | other-and-model.md [O20] (Swift 2018, PMID 30091140) | verified (abstract; A, psychotherapy not apps) |
| Tailoring adds only a small effect (r = 0.074); LLM style-tailoring added nothing | behaviour/05 S6 [13]; 01 [76] | secondary (existing files) |
| Self-report screens for autism or ADHD do poorly in real settings | other-and-model.md [O25], [O26] | verified (abstracts; C) |
| Explanations of a recommendation give users a sense of control | other-and-model.md [O24] | verified (abstract; C, one study) |
| Mechanisms behind specific needs: delay discounting and time perception in ADHD (B); stimulant appetite loss (A/B); smoking-quit weight gain (B); reduction goals valid for alcohol (B); pregabalin and methadone weight gain (A–C) | adhd.md [H1]–[H6], [H10]–[H12]; addiction.md [X10], [X26]; conditions/README.md [N4]–[N7] | verified (abstracts) |
| Each specific feature change (e.g. 3-of-7 ring under "low energy", event reminders, 3-month quit window) helps | none | unresearched (grade C design choices) |
| 8 groups and 18 switches is the right size; 7 + 7 days for state switches | none | unresearched (design choices) |
| Self-chosen adaptation beats system-assigned adaptation in apps | PubMed searched 2026-12-16, nothing found | unresearched |
| Need switches are GDPR Art. 9 data (indirect inference, CJEU C-184/20) | other-and-model.md B4 | unverified (judgment not opened) |
| Pattern-based offers stay outside GDPR Art. 22 | interpretation | unverified |

## Options
### A. Condition modes ("ADHD mode", "depression mode")
For: simple to explain and build. Against: the same label needs opposite help [M1], [H8]; labels are unstable and overlap [N1]; per-diagnosis packages did worse than modular care [N2]; it stores diagnoses, the most sensitive data. Rejected.

### B. Needs chosen by the person, with conditions only suggesting needs
For: matches the evidence on states and dimensions ([O19], [N1], [N2]) and on choice and control ([O20], [O24], [O35]); anyone can use any adaptation, with or without a diagnosis; stores less. Against: more switches to design; people may not know what helps them (answered by offers, below); every feature change is still grade C.

### C. Nouri infers needs or conditions automatically from logs and chat
For: no effort from the person. Against: screens and trait tests predict poorly [O21], [O22], [O26]; silent profiling of health data raises GDPR and trust problems; risks labelling people. Rejected.

### D. No adaptation beyond 0012 defaults
For: nothing new to build. Against: ignores clear mechanisms (stimulant appetite, quit-smoking weight gain, food avoidance, reward sensitivity) and Daniel's request. Rejected.

## Decision (proposed)
**Option B**, as set out in research/behaviour/conditions/README.md. In short:
1. **Three layers.** Safety (0003, fixed) → needs (person-controlled switches) → preferences. Needs never override 0003 part 7 levels 1–5. When needs clash, the more protective one wins.
2. **Eight groups of switches:** mental load; energy and capacity; time and cues; feedback timing; numbers, shame and reward pressure; body signals and medicines; food range; drinking, smoking and hard-to-stop foods. Each switch states what it changes ("Because 'Keep it short' is on, you get one question at a time").
3. **Opt-in only.** The person picks switches in onboarding (optional, after the safety gate) or settings. A stated condition shows a suggested bundle, pre-ticked but not on. A pattern (for example 4 rough days in 14) leads to an **offer** that names the need, never a condition; declining is remembered for 30 days; "never suggest adaptations" turns offers off. Nouri never switches a need on or off silently and never infers a condition from logs.
4. **State switches** ("Low energy today", "My appetite has changed") ask "Still want this?" after 7 days, then turn off with a note after 7 more days without an answer. Trait switches get a "Still useful?" every 3 months. The medicine switch stays on while the medicine is listed.
5. **Safety keys on symptoms, answers, medicines and age, never on a switch.** No switch changes the 4.4 alerts, the 4.2 floors, forced numbers-off or red flags. A narrowing food range with falling intake goes to the 4.4 check-in first. The eating-disorder gate overrides trigger-food, food-widening and tricky-moment features.
6. **Data.** Switches sit under their own consent switch ("How Nouri adapts", 0003 part 6). Conditions are stored only if the person asks. Screen answers are gates, never scores. Nothing in notifications. The language model sees short tags only. Household members never see switches unless shared. Turning consent off deletes stored switches and conditions.
7. **Measure.** Per switch: kept on at 30 days, switched off, a 1–5 "this helps" rating; review a switch's rules if an eating-disorder or compulsive-use flag appears.

Main reason: the evidence says people with the same label need different things and that choice and control help, so adapting to self-chosen needs fits the science better than diagnosis modes, while safety stays in 0003 where it cannot be switched off.

## Questions for Daniel (the evidence is silent; these are his choices)
1. **First-version switches.** Proposal: all of groups 1–7 plus "Help me drink less", "I don't drink" and "I'm quitting smoking". "Some foods are hard to stop" waits for the binge-eating screen choice (gaps S1). "Help me widen my foods" and tricky-moment prompts wait.
2. **Safety additions to 0003** (conditions/README.md §6): mental-health red flags, alcohol withdrawal red flags, stimulant misuse for weight, "skip food to drink", the ARFID question, bariatric surgery plus alcohol. Accept each into 0003?
3. **Store the condition itself** when the person asks, or only the switches?
4. **The "no inference from behaviour logs" rule**, stricter than 0003 part 1: confirm?
5. **Unvalidated Romanian screens** (AUDIT-C, PHQ-2, GAD-2) as gates like the SCOFF, and who verifies the Romanian helplines (until then only 112 ships)?
6. **Carer access** for memory problems: not without legal advice?

## Consequences
- **Easier:** one switch set serves ADHD, low mood, anxiety, alcohol, smoking, food avoidance, pain, fatigue, sleep and memory problems without a mode per diagnosis. New conditions add suggested bundles, not new code paths.
- **Harder:** each switch needs its rule-engine changes (0005), copy in Romanian and English, and CI persona tests (0010) proving that no switch weakens a 0003 rule.
- **Next:** Daniel answers the questions above; 0003 is amended only for the safety proposals he accepts; 0011 designs the "What would make Nouri easier for you?" and "How Nouri adapts to you" screens; 0009 adds the needs consent switch and deletion; research gaps (NICE NG206, opioid painkillers and weight, SSRI appetite, prospective memory in adult ADHD) are researched before the switches that depend on them ship.
- **Revisit when:** a trial of self-chosen versus assigned adaptation in a health app is published; any user with a switch on shows an eating-disorder or compulsive-use flag; a switch is turned off by most users who try it; Nouri goes beyond the private group (then re-check the GDPR points at source).

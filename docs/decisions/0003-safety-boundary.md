# 0003. Safety and regulation boundary

- **Status:** In progress. Parts 1 and 2 accepted (2026-12-15); parts 3–7 still to discuss one by one.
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

## Still to discuss (one by one, each kept only if it earns its place)
3. Medicines: how interactions are shown; "never suggest changing a dose" (already implied by part 1).
4. Eating-disorder protection: screening, calorie floors, an option to hide numbers, rapid weight-loss alerts.
5. Vulnerable groups: under-18s, pregnancy, older adults.
6. Privacy: GDPR Art. 9 health data, consent, encryption, deletion (ties to 0009).
7. Rule conflict order (proposed in 0004): safety > clinician-set targets > conditions and medicines > life stage > goals > preferences.

## Open question carried to 0005 (engine)
Whether any part of Nouri's advice uses a language model at run time, or everything comes from the rule engine. Red flags (part 2) are rule-based either way.

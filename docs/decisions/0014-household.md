# 0014. Household: cooking for and with other people

- **Status:** Accepted (2026-12-16).
- **Depends on:** 0003 (safety: each person's protections stay private to them), 0009 (accounts, sync), 0012 (behaviour), 0013 (planning, shopping)

## What we are deciding
How Nouri handles meals cooked for, or by, other people: shared dishes, split portions, shared plans and shopping lists.

## Scope (Daniel, 2026-12-16)
1. **Nouri is built for the individual first.** Everything works for one person on their own.
2. **An optional household or family mode** adds 2–3 (or more) people who eat together: one shared dish is logged once and split into each person's portion; plans and shopping lists can be shared. It applies the same principles as for one person, combined across the members.
3. Daniel cooks for others, and others cook for him. Both directions must work.

## Decision (Daniel, 2026-12-16): recommendations accepted as a set (research/household/README.md §6)
1. Accounts: adults (16+) whose rules Nouri applies have their own account. Children and people who don't use Nouri get eater cards.
2. Children under 16: eater card only (nickname, age band, allergies, avoid list). No logs, weight, numbers or screening.
3. Members see the shared plan, the list and each other's rule labels as each person chooses them. They never see reasons, numbers, logs, weight or screening results.
4. Splitting a dish: servings of the pot with picture steps, and "my usual" is remembered. A photo only confirms the dish.
5. The cook enters portions. Each member confirms them, with an opt-in "auto-accept from this person".
6. Rule conflicts: base dish plus add-ons first, then two related dishes, then a separate plate. Hard rules are never relaxed.
7. GDPR applies from the first other member: each adult gives their own explicit consent, with withdrawal, export and deletion.
8. Shared screens are number-free. Numbers appear only in each person's private views.
   - *Confirmed by Daniel (2026-12-16, "yes, show prices on the shared list"), from 0013 Q11:* the shared shopping list shows pack prices and the till total, as Daniel's 0013 rule 4 requires, reading "number-free" as "no intake numbers (kcal, grams, nutrients, weight); money is shown". Any adult can switch "hide prices on the shared list" on for the household. ~~Until Daniel confirms, prices show by default.~~ (Confirmed; prices show by default.)
9. For people who don't use Nouri, the cook records only servings, for scaling and shopping. No diet record is kept.
10. Sign-in: email and password with verification, plus Google.

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| Shared meals can be split into individual portions with acceptable accuracy and little effort | research/household §1. No study of splitting a home-cooked pot in an app was found (searched 2026-12-16). Indirect evidence: formula splits (per head, adult-male-equivalent) are unreliable for individuals (Bromage 2018, doi:10.3390/nu10060703; Karageorgou 2018, doi:10.1371/journal.pone.0202831; both compare household acquisition surveys with recalls, so part of the bias is the data type), though Knight 2022 (doi:10.1111/nyas.14709) found AME splits usable for food-group-level diet modelling *(corrected 2026-12-16: Knight had been cited as showing bias)*; parents report *what* was eaten well but portions poorly (Wallace 2018, doi:10.3390/nu10080987); shared-plate methods are a research gap (Burrows 2019, doi:10.3390/nu11040789). Proposed method (servings of the pot + L1 picture steps + member confirms) is design reasoning | **secondary** (abstracts only); "little effort" is design reasoning (C), untested |
| A household plan can satisfy several people's rules (allergies, medicines, fasting, numbers-off) at once | research/household §2. Hard rules as filters on a shared base + per-person add-ons; group-recommender surveys (Tran 2018, doi:10.1007/s10844-017-0469-0; Trattner & Elsweiler, arXiv:1711.02760) and dietitian practice advice; no tested household planner with medical rules found | **secondary** (search excerpts); approach is C. Feasibility depends on 0008 recipes getting base/add-on components |
| Other members' health data can be handled lawfully in a private app (GDPR household exemption vs consent) | research/household §3. Art. 2(2)(c) and Recital 18 (provider of the means is not exempt); CJEU Lindqvist C-101/01, Ryneš C-212/13 (narrow reading), C-25/17. Lawful if built as if GDPR applies: each adult's own explicit Art. 9 consent; eater cards with food facts only for non-users and under-16s. *Correction 2026-12-16: eater-card food facts (allergies; fasting) are themselves Art. 9 data (health; religious belief), so they need consent of the person or a parent, or device-only storage (research §3.4).* Judgments cited interpret Directive 95/46, not the GDPR | **secondary** (EUR-Lex returned empty; curia, fra, gdpr-info not reachable). Exemption for a household on Daniel's Firebase is **not settled**. Romanian digital-majority bill L190/2025 (PL-x 356/2025) enactment **unverified** (no promulgation found by web search 2026-12-16) |
| (added) Family meals are linked to better diet quality and less disordered eating; parents' talk about their own weight at meals weakens the benefit *(corrected 2026-12-16 from "removes")* | research/household §2.4, §3.6: Dallacker 2018 (doi:10.1111/obr.12659), 2019 (doi:10.1037/hea0000801); Neumark-Sztainer 2008 (doi:10.1001/archpediatrics.2007.9); Sabelli 2025 (doi:10.1016/j.jand.2025.07.007); Gillison 2016 (doi:10.1016/j.ypmed.2016.10.010) | **secondary** (abstracts); observational, causality not shown |
| (added) Firestore rules can keep each member's data private while sharing household plan and list | research/household §4.2: firebase.google.com/docs/firestore/security/rules-conditions (uid matching; get()/exists() limit 10 for single-document requests and queries, 20 for multi-document reads, transactions and batches; rules are not filters) | **verified** (page opened 2026-12-16, re-checked by reviewer); the proposed layout is untested |

Premises reviewed adversarially 2026-12-16 (research/household §Verification): verdict **sound-after-fixes**; statuses unchanged (abstracts and legal summaries remain secondary).

## Open questions (after research)
- Does each member need their own account, or can one person keep profiles for others (for example a child or a parent)?
- What do members see of each other: nothing by default, only the shared plan and list, never another person's numbers, weight or screening results.
- How the cook logs for people who don't use Nouri.

## Consequences
- The data model needs households, members, shared meals and portion splits; Firestore security rules must keep each person's health data private.
- The planner (0013) must find meals that fit every member's hard rules, or offer per-person variants.

## Built in phase 5 (2026-12-16 to 2026-12-17)
Spec, slices, reviews and blind spots: [docs/phases/phase-5-sync.md](../phases/phase-5-sync.md) ("Household"; slices A4, F1, F3 and review rounds 1 to 4). Only in a build with accounts and only for a signed-in person; the default and demo builds keep the local mockup.
- **One household per person** (decided in phase 5, slice A4; the decisions above do not say): `users/{uid}.householdId` is the index, and the Firestore rules accept a member document only in the same write that points the index at that household, so even a modified client cannot be in two. Leaving or being removed frees the person; a removed person cannot rejoin that household (a `removed/{uid}` marker) and is told so.
- **Eater cards (decisions 2 and 7; research §3.4):** stored only on the cook's phone (a device-only record that never syncs, stricter than "the cook's devices", 0003 tighten-only) until the cook confirms that the person, or for under-16s their parent, agreed to share it with the household; for the 16+ band only the person can agree. The shared copy holds nickname, age band, allergies, avoid list and a yes/no shown as "Avoids meat on some days" (stored as `fasting`), with `consentBy` (the confirming adult) and `consentAt` (server time). Allergies and avoid items are short text and the age band a closed list (rules); a card leaves the household with the adult who confirmed it (leaving or removal).
- **What members see (decisions 3 and 8):** names, initials, role and the labels each person chooses from neutral options; never reasons, numbers, logs, weight or screening. The shared list carries item, pack, aisle and price (decision 8 as confirmed), never who added or ticked it. Every adult's own consent is asked before their member document is written, the creator's too (decision 7).
- **Not built yet:** portion splitting (decisions 4 and 5), the household planner and rule conflicts (decision 6), shared pantry and plan screens.

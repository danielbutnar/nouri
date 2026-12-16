# 0014. Household: cooking for and with other people

- **Status:** In progress. Scope accepted by Daniel (2026-12-16); how it works is being researched (research/household/).
- **Depends on:** 0003 (safety: each person's protections stay private to them), 0009 (accounts, sync), 0012 (behaviour), 0013 (planning, shopping)

## What we are deciding
How Nouri handles meals cooked for, or by, other people: shared dishes, split portions, shared plans and shopping lists.

## Scope (Daniel, 2026-12-16)
1. **Nouri is built for the individual first.** Everything works for one person on their own.
2. **An optional household or family mode** adds 2–3 (or more) people who eat together: one shared dish is logged once and split into each person's portion; plans and shopping lists can be shared. It applies the same principles as for one person, combined across the members.
3. Daniel cooks for others, and others cook for him. Both directions must work.

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| Shared meals can be split into individual portions with acceptable accuracy and little effort | research/household (running) | unresearched |
| A household plan can satisfy several people's rules (allergies, medicines, fasting, numbers-off) at once | research/household (running) | unresearched |
| Other members' health data can be handled lawfully in a private app (GDPR household exemption vs consent) | research/household (running) | unresearched |

## Open questions (after research)
- Does each member need their own account, or can one person keep profiles for others (for example a child or a parent)?
- What do members see of each other: nothing by default, only the shared plan and list, never another person's numbers, weight or screening results.
- How the cook logs for people who don't use Nouri.

## Consequences
- The data model needs households, members, shared meals and portion splits; Firestore security rules must keep each person's health data private.
- The planner (0013) must find meals that fit every member's hard rules, or offer per-person variants.

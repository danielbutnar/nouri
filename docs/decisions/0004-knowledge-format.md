# 0004. Knowledge format

- **Status:** Accepted (2026-12-15): readable files in the repo, checked automatically, bundled into each build
- **Depends on:** 0002 (scope), which decides *which* rules exist but not how they are stored. That is why this record could be taken before 0002.

## What we are deciding
How Nouri's medical and nutrition knowledge (targets, food rules, food–medicine interactions, hydration, supplements, red flags) is stored, changed and shipped.

## What matters (criteria)
1. Every piece of advice is traceable to its source and evidence grade.
2. Every change is reviewed and tested like code, because this is health advice.
3. Fast and fully offline in the app.
4. Simple for one developer; updates will be rare once the base is built (Daniel, 2026-12-15).

## Options
### A. Readable files in GitHub, compiled into the app at build time
- For: every change is a reviewable diff with history; checked automatically; ships exactly the rules each build was tested with.
- Against: a rule change needs a new app build.
### B. A database edited directly
- Against: changes are hard to review, diff and test.
### C. Served live from Firebase
- For: updates without a new build.
- Against: version matching between rules and older app versions, download and cache with an offline fallback, a fast rollback path for a bad rule, and protection against tampering. All of that is complexity that pays off only with frequent updates.

## Decision
**A.** Chosen by Daniel on 2026-12-15, on Claude's recommendation. Live updates (C) stay possible later because the format is well defined, but they aren't built now.

## How it works
- **Where:** `knowledge/` in the repo, in YAML files grouped by kind (targets, conditions, interactions, hydration, supplements, red flags, life stages, goals).
- **One rule per entry, with at least:** a stable `id`; `applies_to` (conditions on the profile: goal, age, sex, life stage, conditions, medicines by INN/ATC, diet, region); `effect` (a target, a food rule, a warning or a red flag, with values and units); `priority` (its class in the conflict order below); `evidence` (grade A/B/C and a one-line reason); `sources` (PMID, DOI or guideline URL with year); `population`; `version` and `last_reviewed`; and the user-facing text in English and Romanian, worded within EU health-claims rules.
- **Conflict order (proposed, to confirm in 0003):** safety and red flags > clinician-set targets (e.g. a CKD protein limit, a fluid restriction) > medical conditions and medicines > life stage > goals > preferences. Two rules that conflict at the same level must name which one wins, or the build fails.
- **Checks on every change (CI):** schema valid; ids unique; every rule has a source and a grade; every referenced condition, medicine (INN/ATC), nutrient and unit exists; no unresolved conflicts; persona tests (0010) pass with the new rules.
- **Shipping:** at build time the files compile into one compact bundled asset (a JSON or SQLite file, decided in 0005), stamped with a knowledge version that the app shows and records next to every piece of advice.
- **Source of content:** the evidence review in `research/`. Claude drafts rules from it; Daniel approves; each rule links to its research reference.

## Consequences
- Health advice changes only through a reviewed, tested commit and a new build.
- The engine (0005) reads only the compiled asset. It never contains medical numbers in code.
- Next: write the JSON Schema and a handful of example rules once 0002 sets the scope.

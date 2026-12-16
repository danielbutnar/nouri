# 0004. Knowledge format

- **Status:** Accepted (2026-12-15): readable files in the repo, checked automatically, bundled into each build
- **Depends on:** 0002 (scope), which decides *which* rules exist but not how they are stored. That is why this record could be taken before 0002.
- **Audit corrections (2026-12-16):** wording aligned with 0003 and premises added from research/decision-audit/knowledge-engine.md; log in research/decision-audit/applied.md. The choice (A) is unchanged.

## What we are deciding
How Nouri's medical and nutrition knowledge (targets, food rules, food–medicine interactions, hydration, supplements, red flags) is stored, changed and shipped.

## What matters (criteria)
1. Every piece of advice is traceable to its source and evidence grade.
2. Every change is reviewed and tested like code, because this is health advice.
3. Fast and fully offline in the app.
4. Simple for one developer; updates will be rare once the base is built (Daniel, 2026-12-15).

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/knowledge-engine.md (K1–K12). No research file compared formats when this was accepted.

| Premise | Source | Status |
|---|---|---|
| Each rule needs id, sources, grade, population, last_reviewed | research/README.md §5.1 | secondary (the A/B/C grade scale is Nouri's own, not GRADE) |
| Files in Git, compiled per build, beat a database or live Firebase delivery for one developer with rare updates | Daniel, 2026-12-15 | unresearched (sound by reasoning; on the web build a fix ships by redeploy) |
| YAML is a safe authoring format | Dart `yaml` 3.1.4 loader source (YAML 1.2 booleans, opened); YAML 1.1 traps (yaml.org blocked) | verified for the Dart parser; secondary for the traps |
| "The higher class wins" settles conflicts | none | unresearched: wrong operator for numeric floors and caps that can both hold |
| This record's conflict order equals 0003 part 7 | 0003 part 7 | was wrong (missing two level-1 items); corrected 2026-12-16 |
| CI can prove "no unresolved conflicts for the same person" | none | unresearched: decidable only with a closed, typed condition vocabulary |
| The engine contains no medical numbers in code | none | wrong as written: energy equations and trend thresholds are formulas; where their coefficients live is not yet specified |
| Units can be checked | `ucum` 0.9.1 on pub.dev (UCUM Dart port) | unresearched before audit; a standard exists |
| Conditions have identifiers | none (medicines use INN/ATC, 0007) | unresearched |
| Rule text is worded within EU health-claims rules | none | unresearched (applies on publication) |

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
- **Conflict order (accepted in 0003 part 7, copied exactly; corrected 2026-12-16, the earlier copy left out two level-1 items):** safety and red flags, eating-disorder protection, vulnerable-group hard rules > targets set by the person's clinician (e.g. a CKD protein limit, a fluid restriction, insulin plans) > medical conditions and medicines > life stage > goals > preferences. Two rules that conflict at the same level must name which one wins, or the build fails.
- *Clinician override answered by Daniel 2026-12-16 (0003 part 7; research/decision-audit/README.md §5): a clinician-set value overrides the protective defaults (calorie floors, numbers off, no deficit); red flags, food-safety rules and never changing medicines stay absolute. The `priority` classes must therefore separate 1a absolute from 1b protective defaults.*
- **Open after audit (2026-12-16):** how limits from several rules combine (audit proposal: intersect all floors and caps; use the order only when they can't all be met; log what was dropped). The "same person" conflict check is only decidable if `applies_to` uses a closed, typed vocabulary (enumerations, booleans, numeric intervals). (audit README, fix F; knowledge-engine.md 0004-4)
- **Checks on every change (CI):** schema valid; ids unique; every rule has a source and a grade; every referenced condition, medicine (INN/ATC), nutrient and unit exists; no unresolved conflicts; persona tests (0010) pass with the new rules.
- **Shipping:** at build time the files compile into one compact bundled asset (a JSON or SQLite file, decided in 0005), stamped with a knowledge version that the app shows and records next to every piece of advice.
- **Source of content:** the evidence review in `research/`. Claude drafts rules from it; Daniel approves; each rule links to its research reference.

## Consequences
- Health advice changes only through a reviewed, tested commit and a new build.
- The engine (0005) reads only the compiled asset. It never contains medical numbers in code. *(Audit 2026-12-16: formulas such as energy equations need coefficients; where they live, and how the formula code is tested against its source, is not yet written down.)*
- Next: write the JSON Schema and a handful of example rules once 0002 sets the scope.

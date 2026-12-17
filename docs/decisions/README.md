# Decision records

Every big choice in Nouri gets one short file here: what we are deciding, the options, what we chose and why. Nothing gets built on a decision that is not **Accepted**.

**Statuses:** Proposed (options written, not chosen) · Accepted (chosen by Daniel) · Superseded (replaced by a later record, which it links to).

**How to add one:** copy [`template.md`](template.md), take the next number, add a row below, and commit it before building on it.

## Ground rule: behaviour science is the source (Daniel, 2026-12-16)

Behaviour science is the source of everything in Nouri: what it asks, what it shows, how it plans, how it reminds, how it brings people back, and how it moves people toward their goals. Daniel: "the behavioral science needs to be like the source of everything, including how the app reaches its goals."
- Every decision record and every screen must say which behaviour-science evidence it rests on (research/behaviour/, 0012), or say plainly that no evidence exists and what was assumed.
- Where behaviour evidence and convenience disagree, the evidence wins. Safety (0003) still outranks both.
- Open product choices are settled from the evidence, not by Daniel's taste. Daniel decides only where the evidence is silent and the choice is his to make (money, legal, irreversible steps).
- Reviews of the app check each screen against this rule.

## Order of work
Decisions are taken top to bottom, because each one depends on the ones above it.

| # | Decision | Depends on | Status |
|---|----------|-----------|--------|
| [0000](0000-decision-records.md) | How we make decisions | none | Accepted |
| [0001](0001-platform.md) | Platform and framework: Flutter | none | Accepted |
| [0002](0002-product-scope.md) | Product scope: what Nouri does, for whom, in what order | research | Accepted |
| [0003](0003-safety-boundary.md) | Safety and regulation boundary | 0002, research area 09 | Accepted (Romanian SCOFF and alert start decided from the evidence 2026-12-16; safety additions from 0015 accepted by Daniel 2026-12-16: mental-health, lithium, alcohol and signs-of-a-high red flags, helpline rule (only 112 until each line is phoned), 4.4 triggers, ARFID question) |
| [0004](0004-knowledge-format.md) | Knowledge format: sourced YAML in the repo, CI-checked, bundled per build | 0002 | Accepted |
| [0005](0005-engine.md) | Engine: rule engine + language model (hybrid) | 0001, 0004 | In progress (part 1 accepted; its enforcement details decided from the evidence 2026-12-16; model provider chosen by Daniel 2026-12-16: the Anthropic API, about $100; where calls run still open) |
| [0006](0006-food-data.md) | Food data: CIQUAL (gaps from Fineli once its licence is recorded, then USDA; in app), Open Food Facts live | 0002 | Accepted (Fineli decided from the evidence 2026-12-16) |
| [0007](0007-medicine-data.md) | Medicine data: ANMDMR list bundled (brand → INN → ATC); researched rules | 0002 | Accepted |
| [0008](0008-recipes.md) | Recipes: ~~about 150 curated in-house~~ established, proven-tasty recipes (Daniel, 2026-12-16), safety-tagged and checked | 0002, 0006 | Accepted |
| [0009](0009-storage-sync.md) | Storage, accounts and sync: local-first + Firebase | 0001, 0003 | Accepted |
| [0010](0010-verification.md) | Verification: personas + full CI; iPhone via web app for now | 0001, 0005 | Accepted |
| [0011](0011-design.md) | Design system and screens | 0002, 0005, 0012 | Accepted (direction A) |
| [0012](0012-behaviour-change.md) | Behaviour change: engagement, logging, habits, relapse | 0003, research/behaviour | Accepted |
| [0013](0013-planning-shopping-pantry.md) | Meal planning, shopping lists and pantry | 0002, 0006, 0008, 0012 | Accepted (scope by Daniel; Q1–Q14 decided from the evidence 2026-12-16; prices on the shared list confirmed by Daniel) |
| [0014](0014-household.md) | Household: cooking for and with others | 0003, 0009, 0012, 0013 | Accepted |
| [0015](0015-adaptation-by-need.md) | Adapting to a condition the person reports: evidence-based approach per condition, combined through shared dimensions; doctor suggestions for unreported conditions (0003 part 1) | 0002, 0003, 0005, 0007, 0009, 0012, 0014, research/behaviour/conditions | Accepted (2026-12-16, "Accept all three": 0003 amended; helplines phoned by Daniel or a named Romanian speaker before wave 1; no carer access in v1) |
| [0016](0016-learn.md) | Learn: where it lives (Me, plus "Why?" links) and who sees which topic | 0003, 0011, 0012, 0014, 0015, research/learn | Proposed (2026-12-17, phase 9; screens confirmed at the regroup) |

# Decision records

Every big choice in Nouri gets one short file here: what we are deciding, the options, what we chose and why. Nothing gets built on a decision that is not **Accepted**.

**Statuses:** Proposed (options written, not chosen) · Accepted (chosen by Daniel) · Superseded (replaced by a later record, which it links to).

**How to add one:** copy [`template.md`](template.md), take the next number, add a row below, and commit it before building on it.

## Order of work
Decisions are taken top to bottom, because each one depends on the ones above it.

| # | Decision | Depends on | Status |
|---|----------|-----------|--------|
| [0000](0000-decision-records.md) | How we make decisions | none | Accepted |
| [0001](0001-platform.md) | Platform and framework: Flutter | none | Accepted |
| [0002](0002-product-scope.md) | Product scope: what Nouri does, for whom, in what order | research | In progress (13 of 17 answered) |
| [0003](0003-safety-boundary.md) | Safety and regulation boundary | 0002, research area 09 | Accepted |
| [0004](0004-knowledge-format.md) | Knowledge format: sourced YAML in the repo, CI-checked, bundled per build | 0002 | Accepted |
| [0005](0005-engine.md) | Engine: rule engine + language model (hybrid) | 0001, 0004 | In progress (part 1 accepted) |
| [0006](0006-food-data.md) | Food composition and product data sources | 0002 | Proposed |
| [0007](0007-medicine-data.md) | Medicine identity data (INN / ATC / brand names by country) | 0002 | Proposed |
| [0008](0008-recipes.md) | Where recipes come from | 0002, 0006 | Proposed |
| [0009](0009-storage-sync.md) | Storage, accounts and sync: local-first + Firebase | 0001, 0003 | Accepted |
| [0010](0010-verification.md) | How we prove it works (tests, personas, real phone) | 0001, 0005 | Proposed |
| [0011](0011-design.md) | Design system and screens | 0002, 0005, 0012 | Proposed |
| [0012](0012-behaviour-change.md) | Behaviour change: engagement, logging, habits, relapse | 0003, research/behaviour | Proposed (waits for research) |

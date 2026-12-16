# 0005. Engine

- **Status:** In progress. Part 1 (rules plus a language model, hybrid) accepted on 2026-12-15. Model choice and hosting are still open. **2026-12-16, Gemini terms read and verified (research/verification/p-gemini-terms.md):** the EEA clause holds, so free-tier prompts are not used for training. But the terms also say: users must be 18+; the service is for professional or business use, not consumer use; it may only be offered to EEA end users as a Paid Service; and it may not be used "to provide medical advice". That last clause applies to paid use too. Nouri's conditions and medicines coaching may fall under it, so the Gemini route needs a fresh look against Claude, Mistral and on-device Gemma 4 (Apache 2.0).
- **Depends on:** 0001 (Flutter), 0003 (safety), 0004 (knowledge format), 0009 (storage), 0012 (behaviour change)
- **Audit corrections (2026-12-16):** part 1 made enforceable (output filter, red-flag method, portions) and premises added, from research/decision-audit/knowledge-engine.md; log in research/decision-audit/applied.md. Part 1 stays accepted; the rest stays open.

## What we are deciding
How a person's profile, logs and the knowledge become targets, suggestions, warnings and coaching.

## Part 1. Rules engine plus language model (hybrid): **Accepted (2026-12-15)**
**Decision:** Nouri uses a language model (LLM) while people use the app, **and** a deterministic rule engine. Each has a strict job.
- **The language model does:** conversation; understanding messy input ("pizza with friends, skipped lunch") and turning it into structured logs; daily check-ins ("how did yesterday go?"); coaching tone and behaviour-change dialogue (0012); explaining advice in plain words.
- **The rule engine does all of the following, and only the rule engine:**
  - every number (targets, portions, nutrients, calorie floors)
  - every food–medicine interaction
  - every urgency level and red flag
  - every eating-disorder guardrail
  - every pick of which rules apply to this person (0003 conflict order)
- **The model calls the engine like a calculator** (tool calls). It may only show numbers, interactions and warnings the engine returned. It never invents them. Tools alone don't guarantee this: with tools, LLM errors on clinical calculations fell 5.5- to 13-fold but not to zero (Goodell 2025, PMID 40097720), hence the filter below.
- **Output filter (added 2026-12-16, from research/behaviour/05 S3):** every model reply passes a deterministic check before it is shown. **Every number in the reply must match a number (value and unit) in the engine's results for that turn**; in hide-numbers mode there are no numbers at all; the eating-disorder and calorie-floor phrase check, the tone check and the medical-claims check also run. **If any check fails, a fixed template for that engine result is shown instead.**
- **Red flags come first.** User text is checked by the rule engine's red-flag rules before and after the model replies. An emergency (level 3) is a fixed response that the model can't change (0003 part 2). **Method (added 2026-12-16):** (1) a **word list** in Romanian and English (diacritic-folded, negation-aware, common misspellings), which can't be switched off; (2) **engine-owned follow-up questions** (taps) whenever a symptom term is hit, whose answers set level 2 or 3; (3) the model may only extract symptom mentions for the engine to score. **The model may raise urgency, never lower it** or clear a level the word list set. **Release gate: zero missed emergencies (level 3) on the red-flag items of the test set** (0010, 0012 #11), with the level-2 recall recorded. Why: ChatGPT Health under-triaged 52% of emergencies in a structured test (Ramaswamy 2026, PMID 41731097); keyword detection on free Romanian text has never been measured.
- **The model's output is checked.** Structured outputs (e.g. parsed meals) are validated against schemas, and anything the model proposes that touches a rule is re-checked by the engine before it is saved or shown. **Portions (added 2026-12-16): the model describes portions ("one bowl", "two pieces"), never grams or kcal; the engine converts them to grams from a sourced portion table in `knowledge/`.** (LLM meal-energy estimates from photos are off by about 36%, Fridolfsson 2025, PMID 41081011.)
- **The engine:** a pure Dart package with no screens and no network. It is deterministic and gives the same output for the same input, so every rule is testable with personas (0010); **the date and time, the time zone (default Europe/Bucharest) and the knowledge version are explicit inputs**, because age, pregnancy week, fasting days and trends depend on them (added 2026-12-16). It runs on the phone, works offline, and gives advice and warnings even with no model available. *On the web build (the iPhone path, 0010) offline is not automatic: Flutter no longer generates a service worker (Flutter 3.50 docs, verified), so the knowledge asset must be precached by our own.*
- **Without the model** (offline, no consent, model down): Nouri still works through simple taps and forms. The model is an extra, not a dependency, for safety-relevant features.

*Review note (2026-12-16):* the output filter, the red-flag method and release gate, the portion contract and the explicit date/time inputs above were added from the audit (knowledge-engine.md 0005 fixes 1–4) to make part 1's accepted rules enforceable. They specify *how*, not *whether*, but Daniel has not confirmed them yet.

*Review note (2026-12-16):* the output filter, the red-flag method and release gate, the portion contract and the explicit date/time inputs above were added from the audit (knowledge-engine.md 0005 fixes 1–4) to make part 1's accepted rules enforceable. They specify *how*, not *whether*, but Daniel has not confirmed them yet.

**Why:** the behaviour-change goals (0012) are expected to benefit from natural conversation (research grade B short-term, C long-term; whether it beats fixed templates is itself to be tested, research/behaviour/05 MRT; wording corrected 2026-12-16 from "need ... that fixed rules can't provide"). Medical safety needs numbers and warnings that are exact, sourced and testable, which a model alone can't guarantee.

### Premises (part 1)
Back-filled 2026-12-16 from research/decision-audit/knowledge-engine.md (E1–E12).

| Premise | Source | Status |
|---|---|---|
| A model alone can't guarantee exact numbers | Goodell 2025 (PMID 40097720): wrong in a third of calculation tasks; Fridolfsson 2025; Carrillo-Larco 2026 | verified (abstracts) |
| Tool calls reduce model calculation errors | Goodell 2025: 5.5- to 13-fold fewer errors, not zero | verified (abstract) |
| Conversation helps behaviour change beyond templates | research/behaviour/05 S3, line 358 (planned test) | secondary (grade B short-term, C long-term) |
| Urgency must not be left to a model | Ramaswamy 2026 (PMID 41731097); Wallace 2022; Riboli-Sasco 2023 | verified (abstracts) |
| Fixed rules detect red flags in free RO/EN text | none | unresearched (to be measured on the test set) |
| The Dart engine runs unchanged on the web build | pub.dev platform tags; Dart web number semantics (dart.dev blocked) | verified (packages); secondary (number semantics) |
| Offline works on the web build | docs.flutter.dev/platform-integration/web/faq (Flutter 3.50) | verified false by default: needs our own service worker |
| Firebase AI Logic tool calls come back to the app | firebase.google.com/docs/ai-logic/function-calling | verified |
| Firebase AI Logic's Gemini Developer API can be pinned to the EU | firebase.google.com/docs/projects/locations ("always global") | verified false |
| Prompt injection through Open Food Facts text is handled | OWASP LLM Top 10 (summaries) | unresearched |
| LLM behaviour is tested | 0010 item 1; 0012 #11; research/behaviour/05 S3 release gate | design (consistent) |

## Still open
1. **Which model and provider**: quality in Romanian and English, tool-calling, EU data terms (no training on users' data, EU processing or adequate safeguards), cost per active user. **Any paid API needs Daniel's approval before use.**
2. **Where model calls run.** Firebase Cloud Functions require the paid Blaze plan, which conflicts with 0009 (Spark plan, no billing account). Options to check: a model service usable from the app with a free tier and acceptable data terms (verify whether free tiers use data for training); a separate small server; or on-device models for some tasks. To be researched against current official terms before deciding. **Daniel leans towards a separate server (2026-12-15) but wants the research to decide.** Research done: `research/engine-hosting/README.md`. Its recommendation **for now** is Firebase AI Logic with the Gemini free tier on Spark (no server, €0), *if* Google's terms confirm that EEA users' free-tier data isn't used for training. For later (published), a small server (Cloudflare Workers) in front of a paid EU model with a hard spending limit. The primary-source pass is re-opening Google's and other providers' terms before Daniel decides.
   - *Facts noted 2026-12-16:* the Gemini Developer API through Firebase AI Logic has **no location choice ("always global")**; the EU-pinnable route needs the paid Blaze plan (firebase.google.com/docs/projects/locations). Gemini's terms require users to be 18+, while 0002 allows 16+: before publishing, 16–17-year-olds must be kept out of model features or another provider chosen.
   - *Audit question B answered by Daniel 2026-12-16 (research/decision-audit/README.md §5): **add a free Cloudflare Worker** (free tier, no card) to send web push to the iPhone, because Safari forbids silent pushes and a web app can't schedule local notifications, so a server must decide before sending (Spark has no server code). Its design (timer, what it may read, consent) is still to be written here. Daniel also allows more than one reminder a day where the research and the user's choice support it (0012).*
   - *Audit question E answered 2026-12-16 (0002): Garmin and Strava stay in scope; Strava's API Policy s. 5.3 bars AI use of its data, including context-window ingestion (verified 2026-12-16, scope-safety.md primary check), so Strava data, and anything derived from it, never goes to the model.*
3. **Separate consent** for sending health data to the model provider (0003 part 6).
4. Format of the compiled knowledge asset (JSON vs SQLite) and the engine's public interface.
5. Adaptive estimates (e.g. real energy needs from the intake and weight trend; research area 03).

# 0005. Engine

- **Status:** In progress. Part 1 (rules plus a language model, hybrid) accepted on 2026-12-15. Model choice and hosting are still open. **2026-12-16, Gemini terms read and verified (research/verification/p-gemini-terms.md):** the EEA clause holds, so free-tier prompts are not used for training. But the terms also say: users must be 18+; the service is for professional or business use, not consumer use; it may only be offered to EEA end users as a Paid Service; and it may not be used "to provide medical advice". That last clause applies to paid use too. Nouri's conditions and medicines coaching may fall under it, so the Gemini route needs a fresh look against Claude, Mistral and on-device Gemma 4 (Apache 2.0).
- **Depends on:** 0001 (Flutter), 0003 (safety), 0004 (knowledge format), 0009 (storage), 0012 (behaviour change)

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
- **The model calls the engine like a calculator** (tool calls). It may only show numbers, interactions and warnings the engine returned. It never invents them.
- **Red flags come first.** User text is checked by the rule engine's red-flag rules before and after the model replies. An emergency (level 3) is a fixed response that the model can't change (0003 part 2).
- **The model's output is checked.** Structured outputs (e.g. parsed meals) are validated against schemas, and anything the model proposes that touches a rule is re-checked by the engine before it is saved or shown.
- **The engine:** a pure Dart package with no screens and no network. It is deterministic and gives the same output for the same input, so every rule is testable with personas (0010). It runs on the phone, works offline, and gives advice and warnings even with no model available.
- **Without the model** (offline, no consent, model down): Nouri still works through simple taps and forms. The model is an extra, not a dependency, for safety-relevant features.

**Why:** the behaviour-change goals (0012) need natural conversation that fixed rules can't provide. Medical safety needs numbers and warnings that are exact, sourced and testable, which a model alone can't guarantee.

## Still open
1. **Which model and provider**: quality in Romanian and English, tool-calling, EU data terms (no training on users' data, EU processing or adequate safeguards), cost per active user. **Any paid API needs Daniel's approval before use.**
2. **Where model calls run.** Firebase Cloud Functions require the paid Blaze plan, which conflicts with 0009 (Spark plan, no billing account). Options to check: a model service usable from the app with a free tier and acceptable data terms (verify whether free tiers use data for training); a separate small server; or on-device models for some tasks. To be researched against current official terms before deciding. **Daniel leans towards a separate server (2026-12-15) but wants the research to decide.** Research done: `research/engine-hosting/README.md`. Its recommendation **for now** is Firebase AI Logic with the Gemini free tier on Spark (no server, €0), *if* Google's terms confirm that EEA users' free-tier data isn't used for training. For later (published), a small server (Cloudflare Workers) in front of a paid EU model with a hard spending limit. The primary-source pass is re-opening Google's and other providers' terms before Daniel decides.
3. **Separate consent** for sending health data to the model provider (0003 part 6).
4. Format of the compiled knowledge asset (JSON vs SQLite) and the engine's public interface.
5. Adaptive estimates (e.g. real energy needs from the intake and weight trend; research area 03).

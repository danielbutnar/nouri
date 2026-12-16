# 02 - Hosted model APIs: quality, EU data terms, training on data, prices

Research date: 2026-12-15. Author: research subagent (workflow step "model providers").

**Read this first: limits on what I could check.** This session's network allowed `platform.claude.com` (Anthropic docs). It did **not** resolve `ai.google.dev`, `firebase.google.com` or `mistral.ai`. After those failures I stopped opening new hosts, as the session's network rules require. Everything about Google (Gemini API, Firebase AI Logic, Vertex), Mistral, OpenAI, AWS Bedrock, Azure, Groq and OpenRouter therefore comes from **web-search result summaries**. Those summaries name official URLs, but I did **not** open the pages myself. Treat every non-Anthropic fact below as UNVERIFIED until someone opens the linked official page. To finish this file, ask for these hosts to be allowed: `ai.google.dev`, `firebase.google.com`, `cloud.google.com`, `mistral.ai`, `docs.mistral.ai`, `help.mistral.ai`, `developers.openai.com`, `openai.com`, `aws.amazon.com`, `docs.aws.amazon.com`, `learn.microsoft.com`, `azure.microsoft.com`, `console.groq.com`, `openrouter.ai`.

**Checker note (2026-12-15, independent re-check):** I re-opened all three Anthropic pages and confirmed every Anthropic figure quoted here (details in the Check log at the end). `ai.google.dev` and `firebase.google.com` still do not resolve in this session, so I could not upgrade any Google, Mistral, OpenAI, AWS, Groq or OpenRouter fact to [V]. Using web search only, I found newer changes the author had missed: Gemini 2.5 models may be shut down, and App Check enforcement became mandatory on 2026-11-02. These are marked **[S-check]** inline. Corrections are marked **[corrected]**.

Legend: **[V]** = I opened the official page and quote it. **[S]** = taken from a search-result summary that cites the official URL. I did not open the page, so it is not verified.

---

## 1. Comparison table

| Option | Free tier limits | Paid price (smallest useful model, per 1M tokens in / out) | EU region / data residency | Trains on data? free vs paid | DPA / GDPR terms | Needs card / billing? | Flutter/Dart fit | Firebase Auth token verification | Main risks |
|---|---|---|---|---|---|---|---|---|---|
| **Anthropic Claude API** (first-party) | **None** [V]: "The Claude API has no free tier or self-serve trial" | Haiku 5.5 $0.10 / $0.50 (prompts up to 100k); Sonnet 5.5 $2 / $10; Opus 5.5 $4 / $20; Haiku 4.5 $1 / $5 [V] | **No EU inference.** Only `"global"` and `"us"`; workspace geo only `"us"` [V]. `"us"` costs 1.1x on Claude 4.6+ [V]. Claude Platform on AWS and Claude Models on Google Cloud (Anthropic managed) are also limited to workspace geo `"us"` [V] | Paid only. "Retained data is never used for model training without your express permission" [V] | Commercial terms + DPA exist. Search [S-check]: the DPA with SCCs is "automatically incorporated" into the Commercial Terms (DPA effective 2025-02-24). anthropic.com/legal not opened | Yes. You buy prepaid credits, minimum $5 [V] | No official Dart SDK. Use plain HTTPS from a server. Never ship the API key in the app | Done by your own server (Admin SDK / JWKS) | US/global processing only. Covered Models (Fable/Mythos) need 30-day retention. Flagged content can be kept up to 2 years [V] |
| **Claude via AWS Bedrock (EU profile)** | AWS free tier does not cover Claude [unverified] | Anthropic says Bedrock regional endpoints cost "a 10 percent premium over global endpoints" [V]. Exact EU rates not opened | EU geo profile `eu.anthropic.claude-haiku-4-5...` routes only within EU regions (Frankfurt, Stockholm, Milan, Spain, Ireland, Paris) [S] | AWS is the processor [V]. Bedrock says it does not train on customer data [unverified] | AWS GDPR DPA is part of the AWS Service Terms [unverified] | Yes, an AWS account with a card | Server only (SigV4 signing) | Your own server | Needs a card on AWS, with no hard spending cap by default. Setup is complex |
| **Google Gemini Developer API (AI Studio)** | Free tier exists. Exact RPM/RPD limits not opened | Gemini 3.5 Flash-Lite ~ $0.30 / $2.50 and Gemini 2.5 Flash-Lite ~ $0.10 / $0.40 per third-party trackers [S, not official] | Not EU-pinned (global) [unverified] | Free tier: "Google uses submitted content and generated responses to develop its products", and human reviewers may read input/output. Paid: not used to improve products [S]. **EEA/CH/UK: the Paid-Services data terms apply to all use, including unpaid quota** [S] | Paid services fall under Google Cloud data-processing terms [unverified] | Free: no. Paid: Cloud Billing account | `firebase_ai` Dart package (via Firebase), or REST from a server | Not applicable through Firebase AI Logic (App Check instead) | **Terms [S]: "API clients made available to users in the EEA, Switzerland, or the UK may use only Paid Services."** So the free tier can't be used for a published app in Romania |
| **Firebase AI Logic** (Gemini through Firebase SDK) | Gemini Developer API free tier works on **Spark** ("To use this 'free tier', you do not link your project to a Cloud Billing account"; some preview and media models "might require billing") [V, firebase.google.com/docs/ai-logic/pricing] | Same as Gemini API once on Blaze | Developer API: global. "Agent Platform Gemini API (formerly Vertex AI)" has regions but "Always requires the pay-as-you-go Blaze pricing plan" [V] | Same Gemini API terms as above [S] | Same as Gemini API | **Spark: no card** [S] | **Best fit**: official Flutter plugin `firebase_ai`, e.g. `FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance)` [S] | No server needed. Firebase AI Logic proxies the call. App Check protects it. Auto-enforced in console guided setup from early July 2026 [S]. **[S-check] Enforcing App Check became required for all Firebase AI Logic projects starting 2026-11-02** Per-user Auth limits not confirmed | The EEA "Paid Services only" rule (above) seems to block publishing on Spark. Free-tier quota limits. Tool calling runs on the device (good: the rule engine is on the device) |
| **Vertex AI / "Agent Platform" (EU regions)** | None useful without billing | Vertex price list not opened | EU regions such as europe-west1/3/4 [unverified] | Paid. Google says it does not train on customer data [unverified] | Google Cloud DPA (CDPA) [unverified] | **Yes, Blaze / Cloud Billing** [S] | Via Firebase AI Logic (`FirebaseAI.vertexAI(location: ...)`) or server | Via AI Logic: App Check. Via server: your own | Needs billing, which breaks the "Spark, cannot charge" decision |
| **Mistral La Plateforme** (EU company) | **No free API [V, docs.mistral.ai usage-limits, 2026-12-16]:** "Free mode includes a monthly allowance for trying Vibe and Studio, but no API usage"; API calls fail with HTTP 402 until pay-as-you-go with prepaid credits or a Pro/Team plan | Ministral 3 3B $0.10 / $0.10; 8B $0.15 / $0.15; 14B $0.20 / $0.20; Mistral Small 4 $0.15 / $0.60 per 1M tokens [V, docs.mistral.ai/inference/pricing] | Global endpoint `api.mistral.ai`: "Mistral does not commit to a specific inference location". EU endpoint `api.eu.mistral.ai` at "1.1× standard list pricing" [V] | **Experiment (free): may be used to train, but you can opt out** ("you have the right to opt out of this program at any time"). Scale (paid): "not used to train our artificial intelligence models" [S] | Mistral DPA [unverified] | Free: no card. Paid: card | REST/OpenAI-compatible. A community Dart client may exist [unverified]. Server-side key | Your own server | Training opt-out on the free tier must be switched on by hand. Romanian quality is less documented. The terms may also limit free-tier production use [unverified] |
| **OpenAI API** | No free tier [unverified] | Not opened | EU data residency via `eu.api.openai.com`, set per project and covering EEA + Switzerland. **10% uplift** on eligible models released on or after 2026-03-05. "Contact sales ... to become eligible" [S] | API data not used for training by default [unverified] | OpenAI DPA [unverified] | Yes (card / prepaid) | Server-side | Your own server | EU residency may need sales approval, which is a poor fit for a student project |
| **Azure OpenAI / Foundry (EU Data Zone)** | Azure free credits only [unverified] | Not opened | EU Data Zone deployments [unverified]. Note: for Claude in Foundry, the only geo option Anthropic documents is the "US Data Zone Standard" deployment type (Azure-hosted) [V] | Microsoft does not train on customer data [unverified] | Microsoft Products and Services DPA [unverified] | Yes, Azure subscription + card | Server-side | Your own server | Enterprise setup is heavy. Not checked |
| **Groq** | Free tier exists [unverified] | Not opened | US infrastructure, as far as known [unverified] | "By default, Groq does not retain customer data for inference requests". ZDR toggle available [S] | Not checked | Free: no [unverified] | Server-side, OpenAI-compatible | Your own server | Open-weight models only. Romanian quality uncertain. No EU guarantee |
| **OpenRouter** (aggregator) | A few free models [unverified] | Pass-through provider price + fee [unverified] | Depends on the upstream provider | Per provider. Account setting can block providers that train. `zdr: true` routes only to ZDR endpoints [S]. OpenRouter itself says this "is not independent verification ... of the upstream's contractual behavior" [S] | OpenRouter DPA PDF exists [S] | Prepaid credits | Server-side | Your own server | An extra processor in the chain. Free models are often logged or trained on. Weak for Art. 9 data |

---

## 2. Cost estimates

### Assumptions (state them, change them)
- One user message = **1,500 input tokens + 300 output tokens** (system prompt + tool definitions + short history + message). With caching, 1,000 of the 1,500 input tokens are a stable prefix (system prompt + tool schemas) that hits the cache, and 500 are new.
- Tool calling usually needs **2 model calls per user message**: the model asks for an engine function, then writes the answer with the result. The real cost is therefore about **1.5-2x** the single-call figures below. I show single-call figures and a "x2" column.
- Volume: **Daniel = 30 msg/day x 30 = 900 msg/month**. **100 users and 1,000 users = 10 msg/day each** (an assumption; most users log less than Daniel). That gives 30,000 and 300,000 msg/month.
- Romanian text usually produces more tokens than English. Also [V]: Claude 4.7+ models use a tokenizer that "produces approximately 30% more tokens for the same text". The 1,500/300 figures are measured *in tokens*, so this matters only when you convert from characters.
- Cache-write cost (1.25x for a 5-minute cache) is ignored. Daniel alone will often miss the 5-minute cache between messages, so use the "no cache" row for him.

### Per-message cost (single call)
| Model | Price in/out per 1M | No cache | With cache (1,000 hit) | Source |
|---|---|---|---|---|
| Claude Haiku 5.5 | $0.10 / $0.50 (hit $0.01) | **$0.00030** | $0.00021 | [V] |
| Claude Haiku 4.5 | $1 / $5 (hit $0.10) | $0.0030 | $0.0021 | [V] |
| Claude Sonnet 5.5 | $2 / $10 (hit $0.10) | $0.0060 | $0.0041 | [V] |
| Gemini 2.5 Flash-Lite | ~$0.10 / ~$0.40 | $0.00027 | n/a | [S], third-party trackers only. [V, firebase.google.com/docs/ai-logic/models, 2026-12-16] Gemini Developer API: "Shutdown date: --- Replacement: gemini-3.5-flash-lite"; Agent Platform (Vertex): "Shutdown date: October 20, 2026". Marked for replacement; do not plan on this model |
| Gemini 3.5 Flash-Lite | ~$0.30 / ~$2.50 | $0.0012 | ~$0.0010 | [S], third-party trackers only |

### Monthly cost (USD, single call per message; multiply by ~2 for tool round-trips)
| Model | Daniel (900 msg) | 100 users (30k msg) | 1,000 users (300k msg) | x2 for tool calls (D / 100 / 1k) |
|---|---|---|---|---|
| Claude Haiku 5.5, no cache | $0.27 | $9 | $90 | $0.54 / $18 / $180 |
| Claude Haiku 5.5, cached | $0.19 | $6.30 | $63 | $0.38 / $12.60 / $126 |
| Claude Haiku 4.5 | $2.70 | $90 | $900 | $5.40 / $180 / $1,800 |
| Claude Sonnet 5.5, no cache | $5.40 | $180 | $1,800 | $10.80 / $360 / $3,600 |
| Claude Sonnet 5.5, cached | $3.69 | $123 | $1,230 | $7.38 / $246 / $2,460 |
| Gemini 2.5 Flash-Lite [S] | $0.24 | $8 | $81 | $0.49 / $16 / $162 |
| Gemini 3.5 Flash-Lite [S] | $1.08 | $36 | $360 | $2.16 / $72 / $720 |
| Gemini free tier (Spark / AI Studio) | $0 | not allowed for EEA users [S] | not allowed [S] | |

Plus Bedrock EU regional: about +10% on Claude list price [V]. OpenAI EU residency: +10% [S].

**Reading:** For Daniel alone, a paid small model costs **under $1/month (Haiku 5.5)** to **~$5-11/month (Sonnet 5.5)**. A $5 Anthropic credit purchase [V: "The minimum purchase is $5 USD"] would last Daniel about 9-18 months on Haiku 5.5 ($0.27-0.54/month, depending on the tool round-trips) **[corrected: the original said "more than a year", which holds only for single-call usage]**. Whether credits expire was not verified. Prepaid credit is also a natural spending cap, if auto-reload stays off (auto-reload not verified).

---

## 3. Per-option notes

### 3.1 Anthropic Claude API [V for everything quoted]
- Pricing page: https://platform.claude.com/docs/en/about-claude/pricing (opened 2026-12-15, no version date shown).
  - Smallest current model: "Claude Haiku 5.5 (for prompts up to 100,000 tokens) | $0.10 / MTok | $0.125 / MTok | $0.20 / MTok | $0.01 / MTok | $0.50 / MTok" (base in / 5m write / 1h write / cache hit / output).
  - "Claude Sonnet 5.5 | $2 / MTok | ... | $0.10 / MTok | $10 / MTok"; "Claude Opus 5.5 | $4 / MTok | ... | $20 / MTok"; "Claude Haiku 4.5 | $1 / MTok | ... | $5 / MTok".
  - Recent change: "The $2/$10 per million input/output token pricing for Claude Sonnet 5 ... is now the standard price. The previously scheduled increase to $3/$15 ... on September 1, 2026 will not occur."
  - Batch: "50 percent discount on both input and output tokens". Useful only for non-interactive jobs. Not ZDR-eligible (29-day retention).
  - Tool use overhead: "Claude Haiku 5.5 | 286 tokens | 406 tokens" are added per request when tools are present.
  - "The Claude API has no free tier or self-serve trial, and new accounts don't include free credits ... The minimum purchase is $5 USD."
- Data residency: https://platform.claude.com/docs/en/manage-claude/data-residency
  - "Inference geo: Only `"us"` and `"global"` are available." / "Workspace geo: Only `"us"` is currently available."
  - **So there is no EU processing on the first-party Claude API.** For EU processing of Claude, the path is Bedrock EU (or possibly Google Cloud regional) as the processor, at a premium: "Regional and multi-region endpoints include a 10 percent premium over global endpoints."
- Retention / training: https://platform.claude.com/docs/en/manage-claude/api-and-data-retention
  - "Retained data is never used for model training without your express permission."
  - "Conversation content (your prompts and Claude's outputs) is not retained by default; the exception is Covered Models, which require 30-day retention." (Covered = Fable/Mythos models, which Nouri does not need.)
  - "if a chat or session is flagged, Anthropic may retain inputs and outputs for up to 2 years."
  - ZDR is available by contacting sales. Prompt caching and structured outputs are ZDR-eligible. Structured outputs cache "Only the JSON schema ... for up to 24 hours". Do not put user data in schemas.
  - This page says Anthropic is "the data processor" for the first-party API. On Bedrock / Google-managed, "the cloud provider is the data processor".
- Tool calling and structured output: supported (strict tool use, structured outputs) per the same pages.
- Flutter fit: call it from a small server that verifies the Firebase ID token. An API key in the app would be extractable.

### 3.2 Google Gemini Developer API / AI Studio [S, NOT opened: ai.google.dev blocked]
- Terms: https://ai.google.dev/gemini-api/terms (search says effective **2026-03-23**; an archived 2025-10-07 version also exists). Points from the search summary:
  - Unpaid services: Google uses submitted content and responses to develop its products, and **human reviewers may read, annotate and process API input and output**.
  - Paid services: prompts and responses are not used to improve products, and are kept for a limited time for policy-violation detection.
  - **EEA / Switzerland / UK: the Paid Services data-use terms apply to all Services, including AI Studio and unpaid quota.** So for a Romanian developer, free-tier data would *not* be used for training (needs confirming by opening the page).
  - **"API Clients made available to users in the EEA, Switzerland, or the UK may use only Paid Services."** If this is confirmed, the free tier is fine for Daniel's own testing, but **a published app for EU users must be on a paid tier**.
  - "Paid" = a Cloud project with an active billing account (the 2026 wording, per the summary).
- **[S-check]** Web search on 2026-12-15 surfaced only archived versions of the terms (newest: terms_11_20_25). I could not confirm the claimed **2026-03-23** effective date or the current wording. The archived 2025-09-25 text reads: "You may use only Paid Services when making API Clients available to users in the European Economic Area, Switzerland, or the United Kingdom." The archived 2025-10-07 text reads: "If you're in the European Economic Area, Switzerland, or the United Kingdom, the terms under 'How Google uses Your Data' in 'Paid Services' apply to all Services". Both come from search snippets, not opened pages. Also: "When you activate a Cloud Billing account, all use of Gemini API and Google AI Studio is a 'Paid Service'" (2025-09-25).
- Pricing: https://ai.google.dev/gemini-api/docs/pricing (not opened). Third-party trackers (developersdigest.tech, pricepertoken.com, morphllm.com) list Gemini 3.5 Flash-Lite at $0.30 in / $2.50 out and Gemini 2.5 Flash-Lite at $0.10 / $0.40. These are not official.
- Free-tier RPM/RPD limits: not verified.
- **Model lifecycle [V, https://firebase.google.com/docs/ai-logic/models, 2026-12-16]:** `gemini-2.5-flash-lite` has no Developer API shutdown date but is marked for replacement by `gemini-3.5-flash-lite`; on Agent Platform (Vertex) it shut down October 20, 2026. `gemini-2.5-flash` and `gemini-2.5-pro` Developer API requests are "routed" to newer models "starting December 1, 2026". `gemini-3.5-flash-lite` (released July 21, 2026) has no shutdown date. ai.google.dev now redirects to aistudio.google.com (not allowed in this session), so the deprecations page itself is still unopened. Treat Gemini 2.5 prices as historical.

### 3.3 Firebase AI Logic [S, NOT opened: firebase.google.com blocked]
- https://firebase.google.com/docs/ai-logic/pricing and /faq-and-troubleshooting (per search):
  - The Gemini Developer API free tier "requires that your project is not linked to a Cloud Billing account. This means your Firebase project is on the no-cost Spark pricing plan." **So it works on Spark, from the app, with no server of our own.**
  - "Agent Platform Gemini API (formerly Vertex AI)" "always requires Blaze". So EU-region Vertex via AI Logic needs billing.
- App Check: https://firebase.google.com/docs/ai-logic/app-check. App Check protects both APIs. Flutter: `FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance)`, with optional `useLimitedUseAppCheckTokens: true` for replay protection. [V, 2026-12-16] "On November 2, 2026, Firebase automatically enforced App Check for Firebase AI Logic in all projects"; if unenforced, "on January 21, 2027, Firebase will automatically re-enforce App Check and it can't be unenforced." The explicit `appCheck:` argument is only needed for `firebase_ai` v3.11.0 or lower; replay protection needs Flutter v4.15.0+ (App Check v4.10.0+).
  - **[S-check] Newer change missed by the author:** the Firebase AI Logic security checklist says enforcing App Check "becomes required to use Firebase AI Logic starting November 2, 2026". A firebase.google.cn mirror describes it in the past tense, as auto-enforced in all projects on that date. Plan for App Check (Play Integrity / App Attest + debug provider) from day one.
  - [V, 2026-12-16] The current pricing page has no 1 September 2026 item. It says that after linking billing "the Gemini Developer API requires most projects to *provide a prepayment*", and that Free Trial credit rules for the Agent Platform API changed "as of November 16, 2026". It also says the Firebase/Google Cloud credit "cannot be used towards Gemini Developer API costs". Paid tiers move the project to Blaze: "all usage of the Gemini Developer API is pay-as-you-go".
- **Fit for Nouri:** this is technically the best fit for "free, Spark, no server". The rule engine lives on the phone, and with AI Logic tool calling the function call comes back to the app, which runs the Dart engine and sends the result back. **But** the same Gemini terms apply. The EEA "Paid Services only" rule for API clients made available to EEA users must be resolved before publishing. For personal use by Daniel alone it is probably fine, since he is the developer and not "making it available to users". This is my interpretation; confirm it.
- Per-user limit [V, https://firebase.google.com/docs/ai-logic/quotas]: the Firebase AI Logic API quota acts as a per-user limit, "set quite high by default (100 RPM)"; lower it for Nouri. Gemini Developer API limits are per project ("apply to all applications and IP addresses that use that Firebase project"). On Spark, the Gemini "Unpaid Services" terms apply (https://firebase.google.com/docs/ai-logic/data-governance).

### 3.4 Vertex AI in EU regions [mostly unverified]
- Needs Blaze / Cloud Billing [S]. That conflicts with the "Spark, no billing account" decision. Claude is also offered on Google Cloud (Google managed) with "global endpoints and multi-region endpoints" [V, Anthropic pricing page], so EU multi-region may be possible for Claude too, at +10%.

### 3.5 Mistral (docs.mistral.ai opened 2026-12-16 for plans, prices and regions [V]; help.mistral.ai still blocked, so the training/opt-out notes below are [S] and the Experiment notes are out of date)
- https://help.mistral.ai/en/articles/450104 (Experiment plan) and /455207, /347614 (training opt-out):
  - Experiment (free): data may be used for training by default. "You have the right to opt out of this program at any time". The toggle is in Admin Console > Privacy.
  - Scale (paid): "Scale Plan data (input and output) is not used to train our artificial intelligence models."
  - The Experiment plan needs a verified phone number, not a credit card (per a third-party guide).
  - [S-check] Search on 2026-12-15 matches this: Scale customers are "opted out of training by default", and Experiment users must use the Admin Console Privacy toggle. A Mistral developer-privacy doc (https://docs.mistral.ai/admin/security-access/privacy, not opened) reportedly says API data is not used for training without distinguishing plans. That conflicts with the help-center articles, so resolve it by opening both pages. Opting out in Le Chat does not cover the API, per a third-party source.
- ZDR page: https://docs.mistral.ai/admin/monitor-comply/zero-data-retention (not opened).
- Prices [V, https://docs.mistral.ai/inference/pricing, 2026-12-16]: Ministral 3 (3B) $0.1 / $0.1, (8B) $0.15 / $0.15, (14B) $0.2 / $0.2, Mistral Small 4 $0.15 / $0.6 per 1M tokens; EU regional endpoint +10%. **There is no free API plan any more**: "Free mode includes a monthly allowance for trying Vibe and Studio, but no API usage" (https://docs.mistral.ai/admin/billing-usage/usage-limits). The Experiment-plan notes above are out of date.
- Assessment: the only candidate with a **free tier, no card, EU company, and training opt-out**. But you must opt out of training by hand, and the free plan's terms may limit production use (not checked).

### 3.6 OpenAI [S]
- https://developers.openai.com/api/docs/guides/data-residency: EU endpoint `eu.api.openai.com`, set per project, region covers EEA + Switzerland, "10% uplift for models released on or after March 5, 2026". Eligibility may require contacting sales. Model prices not obtained.

### 3.7 AWS Bedrock / Azure [S / V mix]
- Bedrock: EU geographic cross-region profile for Claude Haiku 4.5 routes only within EU regions [S: docs.aws.amazon.com model card]. A third-party listing shows a "Claude Haiku 5.5 (EU)" Bedrock model [S, not official]. Anthropic [V]: Bedrock regional endpoints have a 10% premium, and AWS is the data processor.
- Azure: no results found. Anthropic [V]: Claude in Foundry only offers a "US Data Zone Standard" geo option, not EU.

### 3.8 Groq / OpenRouter [S]
- Groq https://console.groq.com/docs/your-data: "By default, Groq does not retain customer data for inference requests". A ZDR toggle also exists. Training on inference data is not addressed in the summary.
- OpenRouter https://openrouter.ai/docs/guides/privacy/zero-data-retention: `zdr: true` per request. Retention tiers are "Zero Data Retention, Safety Retention, Retention and Training". OpenRouter notes that this "is not independent verification by OpenRouter of the upstream's contractual behavior". For Art. 9 health data it adds a processor with no added benefit. Not recommended.

### 3.9 Romanian quality evidence
- Only academic evidence was found: OpenLLM-Ro technical report (arXiv 2405.07703) and "Vorbești Românește?" (arXiv 2406.18266). Both evaluate open models on Romanian-translated benchmarks (ARC, HellaSwag, MMLU, GSM8k, a Romanian MT-Bench, and a Romanian cultural benchmark). **I found no published Romanian benchmark comparing current hosted models** (Claude 5.x, Gemini 3.x, Mistral). Recommendation: run a small private eval of 30-50 real Romanian food-log messages (diacritics, slang like "am halit o shaorma", mixed RO/EN) against each candidate's tool-calling output before committing.
- Tool calling + structured output: Claude [V] supports both (strict tool use). Gemini, Mistral, OpenAI and Groq all advertise function calling [unverified in this session].

---

## 4. Recommendation sketch (for the decision doc, not a decision)
1. **Free path, Daniel only:** Firebase AI Logic + Gemini Developer API free tier on Spark, with App Check. No server, no card, and tool calls run against the on-device Dart engine. Before relying on it, open the Gemini terms and confirm (a) the EEA paid-terms protection for unpaid use and (b) the "Paid Services only for EEA users" rule. There is no free fallback: Mistral's free mode has no API usage since its plan change (verified 2026-12-16). The cheapest paid fallback is Mistral Ministral 3 or Hetzner Inference API behind your own server.
2. **Cheapest paid path with strong no-training terms:** Claude Haiku 5.5. About $0.30-0.60/month for Daniel, ~$10-20/month for 100 users, ~$60-180/month for 1,000 users. Prepaid credits from $5 act as a cap. Downside: **no EU processing on the first-party API** (US/global only). For EU processing, Claude via Bedrock EU at +10%, which needs an AWS card.
3. **Publishing to EU users** appears to require a paid tier on Gemini in any case [S]. That makes "free forever" unrealistic for a published app, whichever provider is chosen.

---

## 5. Unverified
- **Google Gemini API facts** (Gemini terms, free-tier data use, human review, the EEA rule, prices, free-tier rate limits, terms effective date). ai.google.dev now redirects to aistudio.google.com, which is not allowed; still search summaries only. Firebase AI Logic facts (Spark free tier, Vertex needs Blaze, App Check enforcement, per-user quota, model lifecycle) were opened on 2026-12-16 [V] (verification/p-ai-hosting.md).
- **Mistral help-center facts** (training opt-out, paid-plan no-training wording, the privacy-doc conflict): help.mistral.ai still blocked. Plans (no free API), prices and regional endpoints were verified on docs.mistral.ai on 2026-12-16.
- OpenAI EU residency and 10% uplift; OpenAI prices; OpenAI training default.
- AWS Bedrock EU Claude prices and Bedrock training/DPA terms; Azure OpenAI EU Data Zone (nothing found).
- Groq and OpenRouter terms (search summaries only); Groq free tier; Groq region.
- Anthropic DPA wording and how the DPA is accepted (I did not open the Commercial Terms / DPA page). Whether prepaid credit auto-reload can be switched off.
- Gemini free-tier RPM/RPD limits.
- [S-check items] Current (2026) Gemini API terms wording and effective date; Anthropic DPA auto-incorporation; Mistral privacy-doc conflict. (Resolved 2026-12-16: App Check enforced 2026-11-02 and permanently from 2027-01-21; Gemini 2.5 Flash-Lite shut down on Vertex 2026-10-20 and marked for replacement by 3.5 Flash-Lite on the Developer API; no 2026-09-01 pricing item on the current page.)
- Whether Anthropic API credits expire.
- Romanian quality of any current hosted model: no evidence found.
- Monthly cost estimates are my arithmetic on the token assumptions above. The Gemini rows rest on unofficial prices.

## 6. Sources
Opened (official, 2026-12-15):
- https://platform.claude.com/docs/en/about-claude/pricing
- https://platform.claude.com/docs/en/manage-claude/data-residency
- https://platform.claude.com/docs/en/manage-claude/api-and-data-retention

Seen only via web search (not opened), added by checker:
- https://ai.google.dev/gemini-api/terms-archive/terms_09_25_25, https://ai.google.dev/gemini-api/terms-archive/terms_11_20_25
- https://ai.google.dev/gemini-api/docs/deprecations, https://discuss.ai.google.dev/t/gemini-2-5-flash-lite-retirement-date-different-for-gemini-api-vs-vertex-ai/177897
- https://firebase.google.com/docs/ai-logic/security-checklist, https://firebase.google.com/docs/ai-logic/pricing.md.txt
- https://www.anthropic.com/legal/data-processing-addendum, https://www.anthropic.com/legal/commercial-terms, https://privacy.claude.com/en/articles/7996862
- https://docs.mistral.ai/admin/security-access/privacy

Seen only via web search (not opened), original author:
- https://ai.google.dev/gemini-api/terms (and archive https://ai.google.dev/gemini-api/terms-archive/terms_10_07_25)
- https://ai.google.dev/gemini-api/docs/pricing
- https://firebase.google.com/docs/ai-logic/pricing
- https://firebase.google.com/docs/ai-logic/faq-and-troubleshooting
- https://firebase.google.com/docs/ai-logic/app-check
- https://firebase.google.com/docs/ai-logic/get-started?platform=flutter
- https://help.mistral.ai/en/articles/450104-how-can-i-try-the-api-for-free-with-the-experiment-plan
- https://help.mistral.ai/en/articles/455207-can-i-opt-out-of-my-input-or-output-data-being-used-for-training
- https://help.mistral.ai/en/articles/323757-do-you-use-my-user-data-to-train-your-artificial-intelligence-models
- https://docs.mistral.ai/admin/monitor-comply/zero-data-retention
- https://developers.openai.com/api/docs/guides/data-residency
- https://openai.com/index/introducing-data-residency-in-europe/
- https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-anthropic-claude-haiku-4-5.html
- https://aws.amazon.com/bedrock/pricing/
- https://console.groq.com/docs/your-data
- https://openrouter.ai/docs/guides/privacy/zero-data-retention
- https://openrouter.ai/docs/guides/features/privacy-and-logging
- Third-party price trackers (not official): https://www.developersdigest.tech/models/gemini-3-5-flash-lite, https://pricepertoken.com/pricing-page/model/google-gemini-3.5-flash-lite, https://www.morphllm.com/gemini-api-pricing
- Romanian LLM papers: https://arxiv.org/abs/2405.07703, https://arxiv.org/abs/2406.18266

## Check log

Independent check, 2026-12-15.

**Re-opened [V] (all 3 official pages the file cites as opened):**
- https://platform.claude.com/docs/en/about-claude/pricing. All quoted figures match: Haiku 5.5 $0.10 / $0.125 / $0.20 / $0.01 / $0.50 (prompts up to 100k; over 100k: $0.50 / $2.50); Sonnet 5.5 $2 / $10 (hit $0.10, 0.05x); Opus 5.5 $4 / $20; Haiku 4.5 $1 / $5. Also matched: the Sonnet 5 $2/$10 footnote; "no free tier or self-serve trial"; "The minimum purchase is $5 USD"; batch 50%; the Haiku 5.5 tool overhead "286 tokens | 406 tokens"; the tokenizer "approximately 30% more tokens"; and "Regional and multi-region endpoints include a 10 percent premium over global endpoints" (applies from Claude Sonnet/Haiku/Opus 4.5 onward). Additions: `inference_geo: "us"` costs 1.1x; the page also says "Billing is based on actual monthly usage" and "Credit card and invoicing options are available".
- https://platform.claude.com/docs/en/manage-claude/data-residency. Confirmed: "Inference geo: Only `"us"` and `"global"` are available." / "Workspace geo: Only `"us"` is currently available." Still no EU option.
- https://platform.claude.com/docs/en/manage-claude/api-and-data-retention. Confirmed verbatim: "Retained data is never used for model training without your express permission."; Covered Models need 30-day retention; "if a chat or session is flagged, Anthropic may retain inputs and outputs for up to 2 years"; structured outputs "Only the JSON schema is cached, for up to 24 hours since last use"; batch "29-day retention"; Anthropic is the data processor on the first-party API, while on Bedrock / Google-managed "the cloud provider is the data processor". Newer items, not essential for Nouri: Enterprise Frontier Safeguards ZDR (beta) and a self-serve HIPAA BAA (US law, not GDPR).

**Could not open:** `ai.google.dev` and `firebase.google.com` (DNS blocked, ENOTFOUND). Following the session network rule, I did not try further hosts (mistral.ai, openai, aws, groq, openrouter, anthropic.com/legal). All of their [S] items remain unverified.

**Arithmetic:** I recomputed every per-message and monthly figure in section 2, and all are correct for the stated assumptions.

**Corrections / additions made:**
1. "A $5 credit lasts more than a year" changed to about 9-18 months (true only at the single-call rate).
2. Added: Firebase AI Logic App Check enforcement became mandatory 2026-11-02 [S-check]. The author mentioned only the July 2026 guided-setup auto-enforcement.
3. Added: Gemini 2.5 Flash-Lite (a cost-table row) may have been shut down around 2026-10-16 [S-check]. The cost row is likely stale.
4. Flagged: the claimed 2026-03-23 effective date of the Gemini terms could not be confirmed. Search shows archives only up to 2025-11-20.
5. Added: the Anthropic DPA (with SCCs) is reportedly auto-incorporated into the Commercial Terms [S-check, not opened].
6. Reworded the Foundry note: "US Data Zone Standard" is the only documented geo option, rather than "only offers".
7. Added a Mistral privacy-doc conflict to resolve.

**Verdict:** The Anthropic content is accurate and current. Everything else is still search-sourced, and the file says so honestly. Before deciding, open `ai.google.dev/gemini-api/terms`, `ai.google.dev/gemini-api/docs/pricing`, `/deprecations` and `firebase.google.com/docs/ai-logic/*`.

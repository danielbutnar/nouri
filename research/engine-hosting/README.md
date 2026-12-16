# Engine hosting: where Nouri's language model should run

Research date: 2026-12-15. This is the summary for Daniel. It combines four research files:

- [01-servers.md](01-servers.md): where a small server could run. Verdict: sound after fixes.
- [02-model-providers.md](02-model-providers.md): hosted model APIs. Verdict: **weak**, improved by the 2026-12-16 primary pass: Anthropic, Firebase AI Logic and Mistral docs pages are now opened; the Gemini API terms, prices and rate limits, OpenAI and AWS facts still come from search summaries.
- [03-open-weight-self-host.md](03-open-weight-self-host.md): running an open model on our own server. Verdict: **fair** after the 2026-12-16 primary pass: Hetzner product and docs pages and the Hugging Face model cards were opened; Gemma docs (now on gemma.ai) were not.
- [04-on-device.md](04-on-device.md): running a model on the phone. Verdict: sound after fixes.

It also follows the decisions in [0005-engine.md](../../docs/decisions/0005-engine.md) (rule engine on the phone; the model only talks and calls the engine; numbers come only from the engine) and [0009-storage-sync.md](../../docs/decisions/0009-storage-sync.md) (local-first, Firebase on the Spark plan with no billing account).

## Read this first: how sure are we?

- **Well checked:** Anthropic prices and data terms, Google Cloud Run pricing, Google's Starter Tier terms, the Oracle Free FAQ, Apple's on-device model docs, Android's Gemini Nano docs, and the Flutter packages on pub.dev.
- **Now checked (primary-source pass, 2026-12-16, [verification/p-ai-hosting.md](../verification/p-ai-hosting.md): 40 confirmed, 19 corrected, 16 still cannot open):** Firebase AI Logic (Spark free tier, Vertex needs Blaze, App Check auto-enforced since 2026-11-02 and permanently from 2027-01-21, per-user quota 100 RPM by default, model lifecycle, spend caps), Cloudflare Workers limits and pricing (all figures verbatim) and Regional Services (Enterprise only), Hetzner Cloud and GPU prices and the Hetzner Inference API (prices, data use, spending limit, model list), Mistral plans, prices and regional endpoints, and the Gemma 4, Qwen and Ministral model cards on Hugging Face.
- **Biggest corrections:** Mistral has **no free API** any more ("Free mode includes a monthly allowance for trying Vibe and Studio, but no API usage"), so there is no €0 fallback; Mistral's global endpoint makes no EU location commitment (EU endpoint +10%); Hetzner GEX44 is withdrawn (GEX45 €214/month + €209 setup, Helsinki); CX23 is €5.99 incl. IPv4 and all cost-optimized plans were shown "not available" on 2026-12-16; Gemini 2.5 Flash-Lite shut down on Vertex on 2026-10-20 (Developer API: marked for replacement by 3.5 Flash-Lite); Firebase AI Logic does have a per-user limit.
- **Still not checked:** the Gemini API terms (including the EEA "Paid Services only" clause the "now" recommendation depends on and the "effective March 23, 2026" date), Gemini prices and free-tier rate limits. `ai.google.dev` now redirects to `aistudio.google.com`, and Gemma docs and terms to `gemma.ai`; neither host is allowed. Also unopened: the Cloudflare DPA, Mistral help-center training wording, Hetzner "no SLA", Gemma release dates and terms, and whether Romanian is in Gemma 4's 35 languages.
- Labels used below: **[V]** = an official page was opened and quoted in the cited file. **[S]** = an official page seen only in search summaries. **[E]** = our own estimate or arithmetic.
- **Before any spending decision,** someone must open the remaining [S] pages, above all the Gemini terms. The hosts to allow are listed under "Unverified".

## Usage assumptions behind the costs

- (a) **Daniel alone:** 30 messages/day, about 900/month.
- (b) **100 active users** and (c) **1,000 active users:** 10 messages/day each, about 30,000 and 300,000/month (file 02). If people chat as much as Daniel (30/day), multiply model costs by 3.
- One message is about 1,500 input tokens and 300 output tokens. Tool calling usually needs **2 model calls per message**. So costs are shown as a range: 1 call to 2 calls [E, file 02].
- Prices exclude VAT unless stated. Romania's VAT is 21% (file 01; not verified against an official source).

---

## 1. Comparison table: the parts we could use

| Option | Free tier limits | Paid price | EU region / data residency | Trains on data? (free vs paid) | DPA / GDPR terms | Needs card / billing? | Flutter/Dart fit | Verifies Firebase Auth how? | Main risks |
|---|---|---|---|---|---|---|---|---|---|
| **Firebase AI Logic + Gemini Developer API** (no own server) | Free tier works on Spark ("you do not link your project to a Cloud Billing account") [V]. Rate limits not found (page now on aistudio.google.com) | Needs Blaze. Gemini 3.5 Flash-Lite ~$0.30 in / $2.50 out per 1M tokens (third-party trackers only) | Global, not EU-pinned. The EU-region version (Vertex) "always requires" Blaze [V] | Unpaid tiers normally train and allow human review. **But in the EEA, the paid-tier data terms apply to all use, including free quota** [S] | Google Cloud data terms for paid use [S, not opened] | Free: no. Paid: Cloud Billing (Blaze) | **Best.** Official `firebase_ai` plugin; tool calls come back to the phone, where the Dart engine runs [S] | It does not use Auth. **App Check** protects it; auto-enforced since 2026-11-02 and permanently from 2027-01-21 [V] | "API Clients made available to users in the EEA ... may use only Paid Services" [S, terms page now at aistudio.google.com, still not opened]. So publishing needs Blaze. Per-user limit: Firebase AI Logic API quota, default 100 RPM per user [V] |
| **Cloudflare Workers** (small proxy server) | 100,000 requests/day; **10 ms CPU** per request; waiting on the model does not count [V] | $5/month minimum, includes 10M requests [V] | Runs at the nearest edge. EU-only processing (Regional Services) is an Enterprise add-on, not on Free or Paid [V] | Not a model provider | Cloudflare DPA v6.4, part of self-serve terms [S] | No for Free [S] | App calls HTTPS. Server code is TypeScript, not Dart | `jose` + Google's public keys; App Check keys the same way [S] | Cloudflare says auth-heavy Workers "typically use 10-20 ms", above the free 10 ms cap. Must be measured |
| **Hetzner Cloud VM** (small server) | None | CX23 €5.99/month incl. IPv4 (= €5.49 + €0.50), excl. VAT [V]; all cost-optimized plans shown "not available" on 2026-12-16 [V] | Germany, Finland. EU company | Not a model provider | Hetzner DPA (not opened) | Yes | **Dart server** (`shelf`, `dart compile exe`) | Any JWT library + Google's public keys | Daniel runs and patches it. Prices rose twice in 2026; new-customer availability limited [S] |
| **Google Cloud Run** | 2M requests/month etc. [V] | Pay as you go | EU regions [V] | Not a model provider | Google Cloud DPA | **Yes, billing account** [V] | Dart container works | Same Google project | Breaks the "cannot charge" rule |
| **Anthropic Claude API** (Haiku 5.5) | **No free tier** [V] | $0.10 in / $0.50 out per 1M tokens [V]; $5 minimum prepaid credit [V] | **No EU processing.** Only "us" and "global" [V] | No: "never used for model training without your express permission" [V] | DPA with SCCs reportedly part of Commercial Terms [S] | Yes (prepaid credits) | Via our server (no Dart SDK) | Our server | US/global processing of Art. 9 data needs SCCs and a stronger consent text |
| **Claude via AWS Bedrock EU** | Not in AWS free tier [unverified] | About list price +10% [V] | EU-only routing profile [S] | AWS says no training [unverified] | AWS DPA [unverified] | Yes, AWS card, no hard cap by default | Via our server (SigV4) | Our server | Complex setup |
| **Mistral La Plateforme** (French) | **No free API** ("Free mode ... no API usage") [V] | Ministral 3 3B $0.10 / $0.10; Mistral Small 4 $0.15 / $0.60 per 1M tokens [V] | Global endpoint has no location commitment; EU endpoint +10% [V] | **Free: trains unless you opt out by hand.** Paid "Scale": "not used to train" [S] | Mistral DPA [unverified] | Free: no. Paid: card | Via our server | Our server | Free-plan production limits unknown. Mistral docs conflict on training [S] |
| **Hetzner Inference API** (new, 1 Dec 2026) | None; free experiment ended 8 Dec 2026 [S] | GLM 5.3 Flash €0.10 in / €0.40 out per 1M tokens; Qwen4 35B €0.055 / €0.33 [V] | Germany / EU [S] | "do not use them to train or improve models" [S] | Hetzner DPA (not opened) | Yes. **Spending limit, default €10/month** [S] | Via our server | Our server | New, "no SLA", few models; Romanian quality unknown |
| **Open model on our own server** (Gemma 4, Qwen 3.5, Ministral 3; Apache 2.0) | Oracle Always Free ARM VM (maybe cut to 2 OCPU / 12 GB in 2026) [S] | Hetzner CAX41 €41.49/month incl. IPv4 (CPU, slow; shown "not available"); GEX45 GPU €214/month + €209 setup (GEX44 withdrawn) [V] | Our choice (EU) | No model company involved | Only the host's DPA | Yes (Oracle verifies a card [V]; Hetzner) | Dart server possible | Our server | Free CPU: **1-2 minutes per message** [E]. Weaker Romanian. We own all security. Avoid Llama 4 (EU exclusion) [S] |
| **On-device open model** (Gemma 4 E2B or ~1B via `flutter_edge_ai` / `llamadart`) | Free | None | Never leaves the phone | No | None needed | No | Good: Dart packages from verified publishers [V] | Not needed | 0.6-2.6 GB download; slow on older phones; Romanian unknown; tool picking errors |
| **Apple Foundation Models / Gemini Nano** (built into the phone) | Free | None | Never leaves the phone | No | None needed | No | Community wrappers or `flutter_edge_ai` [V] | Not needed | **Not on Daniel's iPhone 14 Pro** [V]. Romanian not supported by Apple [S]. Nano only on flagships; its tool calling is alpha [V] |

---

## 2. The realistic architectures

### A. App → small free server → hosted model API

How it works: the phone sends the message to a small server. The server checks the Firebase sign-in token and the App Check token, limits each user's messages per day, adds the secret API key, and streams the model's answer back. The rule engine stays on the phone. When the model asks for an engine function, the server sends that request to the phone, the phone runs the Dart engine, and sends the result back. (The server holds no health data.)

- **Server:** Cloudflare Workers Free (best free choice, file 01). Fallback: Hetzner VM, ~€6-7/month.
- **Monthly cost** (server + model) [E from files 01, 02, 03]:

| Model behind the server | (a) Daniel | (b) 100 users | (c) 1,000 users |
|---|---|---|---|
| Mistral Experiment | No longer exists: Mistral free mode has no API usage [V, 2026-12-16] | n/a | n/a |
| Claude Haiku 5.5 | $0.27-0.54 | $9-18 | $90-180 (+$5 if Workers Free is exceeded) |
| Hetzner Inference API, GLM 5.3 Flash | €0.24-0.49 | €8-16 | €81-162 |
| Claude Sonnet 5.5 (stronger) | $5-11 | $180-360 | $1,800-3,600 |

  With a Hetzner VM instead of Workers, add about €6-7/month at every level.
- **Privacy / GDPR:** depends on the model company. Hetzner Inference and Mistral are EU. Claude's own API is US or global only [V], so it would be an international transfer. In every case Daniel needs the separate Art. 9 consent, and the server must not log message text.
- **Quality:** hosted models are the strongest choice. No published Romanian test of current hosted models exists. We must run our own test (section 4).
- **Latency:** good. Streaming starts in about a second. Workers has no cold start; Render-style free servers sleep and take ~1 minute to wake [S], so avoid those.
- **Maintenance:** low on Workers (code only). Medium on a VM (updates, TLS, firewall).
- **Lock-in:** low. The server is a thin pass-through; the model company can be swapped.
- **Risks:** Workers' 10 ms CPU cap; the Workers code is TypeScript, not Dart; Mistral free terms are unverified.

### B. App → our own EU server running an open model

- **Monthly cost** [V Hetzner prices 2026-12-16, E capacity, file 03]: (a) €0 on Oracle Always Free, but about **1-2 minutes per message**, or €41.49 (CPU, still 20-40 s) to €214 (GPU, GEX45). (b) €214 + €209 one-time setup. (c) €214-428 (one or two GEX45 GPU servers).
- **Privacy / GDPR:** best on paper. No model company sees the data. The host (Oracle, Hetzner) is still a processor. We take full responsibility for security (GDPR Art. 32).
- **Quality:** clearly lower than hosted models, especially in Romanian, at the 4-9B size cheap servers can run [E].
- **Latency:** unusable on free hardware; fine on a GPU.
- **Maintenance:** highest. OS, model server, security, uptime. Oracle may reclaim idle free servers [S].
- **Lock-in:** none.
- **Risks:** fixed cost even with zero users; Oracle needs a card [V] and may have halved its free allowance [S]; Hetzner GEX44 is withdrawn and its replacement GEX45 costs €214/month + €209 setup [V].
- **Verdict:** good for **free experiments on Daniel's laptop** (Ollama or llama.cpp). Not for production now.

### C. On-device model only

- **Monthly cost:** **€0** at all three levels. The cost is a 0.6-2.6 GB model download, battery and engineering time [V/S, file 04]. Android model packs are hosted free by Google Play [V].
- **Privacy / GDPR:** best. The text never leaves the phone. The Art. 9 "send to a model provider" consent is not needed for this path.
- **Quality:** weak for coaching. Fine for short English meal-log parsing. Romanian is untested. Apple's model does not support Romanian [S] and does not run on Daniel's iPhone 14 Pro [V].
- **Latency:** a 1-3B model runs at chat speed on an iPhone 14 Pro (2023 community benchmark) [V]. Larger models are too slow.
- **Maintenance:** medium. Model updates, many device types.
- **Lock-in:** low.
- **Risks:** many phones cannot run it; tool picking is error-prone; Apple and Google's terms forbid "medical advice" [V/S]. It cannot do the coaching that 0012 needs.

### D. Hybrid: on-device first, server model with consent

- The phone model handles parsing, routing and short check-ins offline. Coaching and hard cases go to A, only if the user has given the Art. 9 consent. Without consent or a network, Nouri falls back to taps and forms (as 0005 already requires).
- **Monthly cost:** C (€0) plus A for the share of messages sent to the server. If half go to the server: about $0.15-0.30 (a), $5-9 (b), $45-90 (c) with Haiku 5.5 or GLM 5.3 Flash [E].
- **Privacy:** best balance. Less data leaves the phone.
- **Quality:** as good as A where it matters.
- **Maintenance:** **highest engineering effort.** Two model paths to build and test.
- **Lock-in:** low.
- **Risks:** complexity too early. Do it after the server path works.

### E. Firebase AI Logic directly (Gemini, no own server)

- **Monthly cost:** (a) **$0** on Spark, free tier [V, Firebase pricing page]. (b) and (c) need Blaze (a billing account). With Gemini 3.5 Flash-Lite at unofficial prices: about $36-72 (b) and $360-720 (c) [S, third-party prices]. Cheaper Gemini models may exist; prices were not opened.
- **Privacy / GDPR:** Google processes the data, globally, not EU-pinned. Because Daniel is in the EEA, the paid-tier data terms apply even to the free quota, so Google says it does not use the content to improve its products [S]. EU-region processing needs Vertex, which needs Blaze [V].
- **Quality:** strong hosted model. Romanian untested.
- **Latency:** good. No hop through our own server.
- **Maintenance:** lowest. No server. App Check must be set up (Play Integrity, App Attest, debug provider).
- **Lock-in:** **highest.** Firebase plus Gemini only. Keep the model behind one interface in the code so it can move to A later.
- **Risks:**
  - The terms say apps "made available to users in the EEA" may use only paid services [S]. So **E is free only while Daniel is the only user.** Using it for himself as the developer is our reading of the terms, not a legal opinion.
  - Publishing means Blaze, which ends the "cannot charge" rule. Firebase spend caps exist but are **not hard caps**: "overages incurred during this delay will be billed as normal" [V].
  - Gemini models are retired often: 2.5 Flash-Lite shut down on Vertex on 2026-10-20 and is marked for replacement by 3.5 Flash-Lite on the Developer API; 2.5 Flash and 2.5 Pro requests are routed to newer models from 2026-12-01 [V, firebase.google.com/docs/ai-logic/models].

---

## 3. Recommendation

### For now (Daniel alone, free): **E, Firebase AI Logic with the Gemini free tier, on Spark.**
**Main reason:** it is the only option that costs €0, needs no card and no server, keeps the Spark plan, and runs tool calls on the phone where the Dart engine already lives.
- Put all model calls behind one Dart interface (a "model gateway"), like the sync repository in 0009. Then moving to A later is a swap, not a rewrite.
- Turn on App Check from day one (auto-enforced since 2026-11-02 and permanently from 2027-01-21 [V]). Lower the Firebase AI Logic per-user quota from its 100 RPM default [V].
- **Condition:** first open the Gemini terms page and confirm the two EEA sentences quoted below. If they do not hold (for example, if Google could train on Daniel's free-tier data), there is no longer a €0 fallback (Mistral's free mode has no API usage, verified 2026-12-16). The cheapest fallback is **A with Cloudflare Workers Free + a paid EU model with a hard cap** (Hetzner Inference API, €1-€10 cap, or Mistral pay-as-you-go prepaid credits with a monthly spending cap).
- Daniel leaned towards a separate server. For personal use, a server adds work and no benefit, because E needs none. The server becomes the right choice when Nouri is published (next point).

### Later (published): **A, then D. A small server (Cloudflare Workers, $0-5/month) in front of a paid EU model API with a no-training contract and a hard spending limit. Then add on-device parsing (D) to cut cost and data sent.**
**Main reason:** publishing to EEA users requires a paid model service in any case. A server lets us pay a provider with **EU processing and a hard spending limit** (for example Hetzner Inference API, default €10/month limit, or Mistral's paid plan), while the Firebase project stays on Spark and can never be billed.
- Expected model cost: about €8-16/month at 100 users and €81-162/month at 1,000 users (Hetzner GLM 5.3 Flash or Claude Haiku 5.5 class) [E]. Server: $0, or $5 if Workers Free is exceeded.
- Pick the model only after the Romanian test (section 4). If Claude wins the test, use it through Bedrock EU (+10%), not the US-only first-party API.
- B (own GPU) makes sense only far beyond 1,000 users.

---

## 4. What Daniel must decide or approve

**Spending (nothing is needed for the "now" plan):**
1. Approve or reject €0 personal use of the Gemini free tier, after the terms are confirmed.
2. Later: approve a paid model provider and a monthly cap (suggested: start with a €10 limit or a $5 prepaid credit). Anthropic's minimum purchase is $5 [V]; Hetzner's default limit is €10 [V].
3. Later, only if needed: Cloudflare Workers Paid ($5/month) or a Hetzner VM (~€7/month incl. VAT).
4. Do **not** move the Firebase project to Blaze unless you decide so on purpose. Spend caps are not hard caps.

**Accounts to create:**
1. Now: enable Firebase AI Logic (Gemini Developer API) and App Check in the existing Firebase project (Spark). Register Play Integrity (Android) and App Attest (iOS).
2. For the fallback or later: a Cloudflare account (no card), and one paid model account (Mistral pay-as-you-go, Hetzner or AWS); there is no free model API fallback any more.
3. Optional: Ollama on your laptop for the free Romanian test of open models.

**Consents and texts:**
1. The separate Art. 9 consent screen (0003 part 6): it must name the model company (Google now; the later provider) and the country of processing. For E and Claude's own API that means outside the EU.
2. Privacy notice: list Google (Firebase, Gemini), and later Cloudflare and the model provider, as processors.
3. Confirm you are fine sending your own health data to Google for testing.

**Checks before deciding:**
1. Allow these hosts so the remaining [S] facts can be opened: `aistudio.google.com` (ai.google.dev Gemini docs and terms now redirect there), `gemma.ai` (Gemma docs and terms now redirect there), `help.mistral.ai`, `legal.mistral.ai`, `www.cloudflare.com`, `support.apple.com`. Firebase, Cloudflare docs, Hetzner, Mistral docs and Hugging Face facts were opened on 2026-12-16 (see verification/p-ai-hosting.md).
2. Build a test set of 30-50 real Romanian and English messages (diacritics, slang like "am halit o shaorma", mixed languages) and score each candidate on correct tool calls and natural Romanian.
3. Measure the Workers CPU time for verifying two tokens (must stay under 10 ms on Free).

---

## 5. Per-option notes, with quotes

Quotes come from the research files. The label shows whether the official page was opened.

**Gemini API terms** (https://ai.google.dev/gemini-api/terms; search summary of the same page 2026-12-15 says "effective March 23, 2026") [S]:
- "You may use only Paid Services when making API Clients available to users in the European Economic Area, Switzerland, or the United Kingdom."
- "If you're in the European Economic Area, Switzerland, or the United Kingdom, the terms under 'How Google uses Your Data' in 'Paid Services' apply to all Services"
- Unpaid use elsewhere: "Google uses the content you submit to the Services and any generated responses to provide, improve, and develop Google products and services"; "human reviewers may read, annotate, and process your API input and output."
- "Your access to Gemini API is a 'Paid Service' only when accessing the API through a Cloud Project associated with an active billing account."

**Firebase AI Logic** (https://firebase.google.com/docs/ai-logic/pricing, /app-check, /security-checklist) [S, file 02]:
- Free tier "requires that your project is not linked to a Cloud Billing account. This means your Firebase project is on the no-cost Spark pricing plan."
- Vertex version "always requires Blaze".
- App Check enforcement "becomes required to use Firebase AI Logic starting November 2, 2026".

**Firebase spend caps** (https://firebase.google.com/docs/projects/billing/spend-caps) [S, file 01]: "spend cap enforcement is not instantaneous and can be delayed by several minutes. Any cost overages incurred during this delay will be billed as normal."

**Anthropic** [V, file 02, pages opened and re-checked 2026-12-15]:
- https://platform.claude.com/docs/en/about-claude/pricing: Haiku 5.5 "$0.10 / MTok" input, "$0.50 / MTok" output; "The Claude API has no free tier or self-serve trial ... The minimum purchase is $5 USD."; "Regional and multi-region endpoints include a 10 percent premium over global endpoints."
- https://platform.claude.com/docs/en/manage-claude/data-residency: "Inference geo: Only `"us"` and `"global"` are available."
- https://platform.claude.com/docs/en/manage-claude/api-and-data-retention: "Retained data is never used for model training without your express permission."; "if a chat or session is flagged, Anthropic may retain inputs and outputs for up to 2 years."

**Cloudflare Workers** (https://developers.cloudflare.com/workers/platform/limits/, /pricing/) [S, file 01]: "100,000 requests per day"; free CPU "10 ms"; "Waiting on network requests ... does not count toward CPU time"; workloads that "handle authentication ... typically use 10-20 ms"; paid "minimum charge of $5 USD per month".

**Google Cloud Run** (https://cloud.google.com/run/pricing) [V, file 01]: free tier "is aggregated across projects by billing account".

**Mistral** (https://help.mistral.ai/en/articles/455207) [S, file 02; the Experiment plan no longer exists, free mode has no API usage, verified 2026-12-16]: free Experiment users had "the right to opt out of this program at any time"; "Scale Plan data (input and output) is not used to train our artificial intelligence models."

**Hetzner Inference API** (https://www.hetzner.com/ai/inference-api, https://docs.hetzner.com/ai/inference-api/billing) [S, file 03]: "hosted in Europe, with transparent pricing and zero data retention"; "We do not store them and do not use them to train or improve models"; GLM 5.3 Flash "€ 0.1000 excl. VAT /mio. tokens" input, "€ 0.4000" output; spending limit €1-€20,000, default €10.

**Oracle Always Free** (https://www.oracle.com/cloud/free/faq/) [V, file 01]: "We use your contact information and credit/debit card information for account setup and identity verification."; "Accounts left idle for 30 days or more may be deemed abandoned".

**Open models** [S, file 03]: Gemma 4 is Apache 2.0 (https://opensource.googleblog.com/2026/03/gemma-4-expanding-the-gemmaverse-with-apache-20.html). Llama 4 policy: rights for multimodal models "are not being granted to you if you are an individual domiciled in ... the European Union" (https://www.llama.com/llama4/use-policy/).

**On-device** [V, file 04]:
- Apple device tables (https://developer.apple.com/documentation/foundationmodels/detecting-available-apple-foundation-models) start at A17 Pro. A16 / iPhone 14 Pro is not listed.
- Apple: "If the model detects a language it doesn't support, the session throws `unsupportedLanguageOrLocale(_:)`."
- Apple acceptable use forbids "inaccurate or dangerous outputs ... in high-risk domains, including ... medical".
- Android Agent API (https://developer.android.com/ai/gemini-nano/mlkit-agent-api): `genai-agent:1.0.0-alpha2`, Developer Preview only.
- `flutter_edge_ai` 2.9.3 and `llamadart` 0.30.0 on pub.dev: verified publishers, function calling.

---

## 6. Unverified

- **Gemini API terms, prices and free-tier limits:** the EEA terms, free-tier rate limits, prices, terms effective date (pages now on aistudio.google.com, not allowed). Firebase AI Logic facts (Spark support, App Check enforcement, per-user quota, model retirements) were verified on 2026-12-16. This is the base of the "now" recommendation, so check it first.
- Whether a developer using his own app counts as "making API Clients available to users in the EEA". This is our reading, not legal advice.
- Mistral: the help-center training wording for paid plans and the conflict between its help pages and docs on training. (Resolved 2026-12-16: there is no free API; prices; the global endpoint makes no location commitment and the EU endpoint costs +10%.)
- Cloudflare: whether token checks fit in 10 ms (must be measured) and the DPA. (Limits and pricing verified 2026-12-16; EU-only processing is Enterprise-only.)
- Hetzner: when cost-optimized VM plans can be ordered again (shown "not available" on 2026-12-16), whether the Inference API has an SLA, its contract terms and DPA. (VM and GPU prices verified 2026-12-16.)
- Oracle: the 2026 halving of the free ARM allowance; idle-reclaim rules.
- Romanian quality of **every** model, hosted, self-hosted or on-device. No current benchmark exists. It must be tested.
- Whether Romanian is in Gemma 4's "35+ languages"; whether Apple has added Romanian.
- Open-model speed on cheap servers (all estimates). Battery cost per message on the phone.
- Romanian VAT treatment for a private customer of Hetzner or Cloudflare.
- Whether Anthropic credits expire and whether auto-reload can be switched off.
- All cost tables are our arithmetic on assumed message sizes and counts.

## 7. Sources

Research files: [01-servers.md](01-servers.md), [02-model-providers.md](02-model-providers.md), [03-open-weight-self-host.md](03-open-weight-self-host.md), [04-on-device.md](04-on-device.md); decisions [0005-engine.md](../../docs/decisions/0005-engine.md), [0009-storage-sync.md](../../docs/decisions/0009-storage-sync.md).

Opened (official, in the cited files, 2026-12-15):
- https://platform.claude.com/docs/en/about-claude/pricing
- https://platform.claude.com/docs/en/manage-claude/data-residency
- https://platform.claude.com/docs/en/manage-claude/api-and-data-retention
- https://cloud.google.com/run/pricing
- https://cloud.google.com/blog/topics/developers-practitioners/the-starter-tier-for-google-ai-studio-explained (22 Jun 2026)
- https://cloud.google.com/terms/starter-tier-additional-terms-of-service (last modified 11 May 2026)
- https://www.oracle.com/cloud/free/faq/
- https://developer.apple.com/documentation/foundationmodels and sub-pages listed in file 04
- https://developer.android.com/ai/gemini-nano, /ai/gemini-nano/mlkit-agent-api, /ai/hybrid, /guide/playcore/asset-delivery
- https://pub.dev/packages/flutter_edge_ai, https://pub.dev/packages/llamadart
- https://github.com/google-ai-edge/LiteRT-LM, https://github.com/ggml-org/llama.cpp/discussions/4508

Tried in this pass, failed (host not allowed): https://ai.google.dev/gemini-api/terms, https://firebase.google.com/docs/ai-logic/pricing.

Official pages seen only through search (not opened):
- [Gemini API Additional Terms of Service](https://ai.google.dev/gemini/terms) (search 2026-12-15; "effective March 23, 2026"), and archive https://ai.google.dev/gemini-api/terms-archive/terms_12_18_25
- https://firebase.google.com/docs/ai-logic/pricing, /app-check, /security-checklist
- https://firebase.google.com/docs/projects/billing/spend-caps
- https://developers.cloudflare.com/workers/platform/limits/, /pricing/
- https://help.mistral.ai/en/articles/455207-can-i-opt-out-of-my-input-or-output-data-being-used-for-training
- https://www.hetzner.com/ai/inference-api, https://docs.hetzner.com/ai/inference-api/billing, https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/
- https://www.llama.com/llama4/use-policy/
- https://opensource.googleblog.com/2026/03/gemma-4-expanding-the-gemmaverse-with-apache-20.html
- Full lists are in each research file's Sources section.

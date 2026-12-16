# P-pass: AI hosting source family (primary-document check)

Checked on 2026-12-16 by a verification subagent. Scope: engine-hosting/01-04 and engine-hosting/README.md. The research/README.md synthesis was grepped and does not repeat any of these claims, so nothing there needs changing. Every claim below was marked [S], [SEARCH-OFFICIAL], [SECONDARY], "search snippet/summary", "not opened" or "unverified" in those files.

## Method and access

- Pages were fetched with `curl -sL`. The Firebase docs were read in their official `.md.txt` form, and the Cloudflare docs in their official `/index.md` form. HTML pages (Hetzner, Mistral) were converted to text locally. Hugging Face model cards were read from `huggingface.co/<repo>/raw/main/README.md`, with licence and dates taken from `huggingface.co/api/models/<repo>`. All downloaded content was treated as data.
- Opened successfully: firebase.google.com, developers.cloudflare.com, www.hetzner.com, docs.hetzner.com, mistral.ai, docs.mistral.ai, huggingface.co.
- **Blocked (important new finding):** `ai.google.dev` now answers **HTTP 301** for every Gemini API and Gemma page. Examples:
  - `ai.google.dev/gemini-api/terms` goes to `https://aistudio.google.com/docs/terms`.
  - `.../gemini-api/docs/pricing` goes to `https://aistudio.google.com/docs/pricing`.
  - `.../gemini-api/terms-archive/...` goes to `aistudio.google.com/docs/terms-archive/...`.
  - `ai.google.dev/gemma/docs/core/model_card_4` goes to `https://gemma.ai/models/gemma-4/model-card/`.
  - `ai.google.dev/gemma/terms` goes to `https://gemma.ai/resources/terms/`.
  - `ai.google.dev/gemma/docs/releases` goes to `https://gemma.ai/models/releases/`.

  `aistudio.google.com` (agent proxy: "HTTP 403 ... this session's network settings don't allow this host") and `gemma.ai` are **not** on this session's allowlist. `help.mistral.ai` and `legal.mistral.ai` are also refused (HTTP 403 from the proxy). `www.cloudflare.com` is not on the list (DPA page). To finish, the session network must allow `aistudio.google.com`, `gemma.ai`, `help.mistral.ai`, `legal.mistral.ai` and `www.cloudflare.com`.
- `docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/` returns **404** (the page has been removed).

Labels: **CONFIRMED** = the primary page says this. **CORRECTED** = the primary page says something different; the exact replacement is given. **STILL CANNOT OPEN** = the primary page could not be reached.

---

## A. Gemini Developer API (terms, pricing, rate limits, lifecycle)

**G1. EEA "Paid Services only" clause** (02 §1 table and §3.2; README rows E, §5 "Gemini API terms").
**STILL CANNOT OPEN.** The page `ai.google.dev/gemini-api/terms` now moves (301) to `aistudio.google.com/docs/terms`, which is blocked. Indirect primary support from Firebase:
- https://firebase.google.com/docs/ai-logic/data-governance (read 2026-12-16) says: "Any usage of the Gemini Developer API is governed by its applicable terms of service ... [Gemini API Additional Terms of Service](https://ai.google.dev/gemini-api/terms)".
- The same page adds: "If your Firebase project is *not* linked to a Cloud Billing account (no-cost Spark pricing plan), then make sure to review the [Gemini API Additional Terms of Service: Unpaid Services](https://ai.google.dev/gemini-api/terms#unpaid-services)."

So Spark use of Firebase AI Logic falls under the Gemini "Unpaid Services" terms. The EEA sentences themselves remain unverified. **This is still the blocker for the "now" recommendation.**

**G2. EEA: "Paid Services" data-use terms apply to all Services** (02, README). **STILL CANNOT OPEN**, for the same reason as G1.

**G3. Unpaid services: Google uses content to improve products, and human reviewers may read it** (02, README §5). **STILL CANNOT OPEN.** The Firebase data-governance page (above) confirms that an "Unpaid Services" section exists and applies on Spark. It does not quote the section.

**G4. Terms "effective March 23, 2026"** (02 §3.2, README). **STILL CANNOT OPEN.**

**G5. "Paid Service" = a Cloud project with an active billing account** (02, README §5). **CONFIRMED in substance** via Firebase. https://firebase.google.com/docs/ai-logic/pricing (no page date), section "Gemini Developer API 'paid tiers'": "To use these "paid tiers", you must link your project to a Cloud Billing account. This means your Firebase project is upgraded to the pay-as-you-go Blaze pricing plan." The exact Gemini-terms wording was not opened.

**G6. Prices: Gemini 3.5 Flash-Lite ~$0.30/$2.50 and 2.5 Flash-Lite ~$0.10/$0.40** (02 §1-2, README). **STILL CANNOT OPEN.** `ai.google.dev/gemini-api/docs/pricing` redirects to aistudio.google.com. The Firebase pricing page gives no per-token prices; it only links to the Gemini pricing page.

**G7. Free-tier RPM/RPD limits** (02 §3.2, README "Rate limits not found"). **STILL CANNOT OPEN** (the rate-limits page redirects the same way). https://firebase.google.com/docs/ai-logic/quotas confirms only the structure:
- "Rate limits (quotas) are measured across four dimensions: Requests per minute (RPM) ... Requests per day (RPD) ... Tokens per minute (TPM) ... Tokens per day (TPD)".
- "Rate limits are applied at the project-level and apply to all applications and IP addresses that use that Firebase project."
- Exceeding a limit returns "a **429 error message**".

**G8. Gemini 2.5 Flash-Lite shutdown 2026-10-16, replacement gemini-3.1-flash-lite** (02 §2 table row, §3.2 "Model lifecycle"; README §3 E). **CORRECTED.** Source: https://firebase.google.com/docs/ai-logic/models, table "General-use models" (columns: Gemini Developer API | Agent Platform Gemini API):
- `gemini-2.5-flash-lite` (released July 22, 2025): Gemini Developer API "Shutdown date: --- Replacement: `gemini-3.5-flash-lite`"; Agent Platform "Shutdown date: October 20, 2026 Replacement: `gemini-3.5-flash-lite`".
- `gemini-2.5-flash`: Developer API "Requests routed to `gemini-3.5-flash-lite` *(starting December 1, 2026)*"; Agent Platform "Shutdown date: October 20, 2026".
- `gemini-2.5-pro`: Developer API "Requests routed to `gemini-3.8-flash` *(starting December 1, 2026)*".
- `gemini-3.5-flash-lite` (released July 21, 2026) has no shutdown date in either column. `gemini-3.1-flash-lite` (May 7, 2026) has replacement `gemini-3.5-flash-lite`.

So on the Developer API, 2.5 Flash-Lite had no shutdown date at fetch time, but it is marked for replacement. The 2026-10-20 date applies to Vertex / Agent Platform, and the replacement is 3.5 Flash-Lite, not 3.1. Newer models also exist: `gemini-3.8-flash` (Sep 2, 2026), and `gemini-4-*` (Oct-Nov 2026, some "Requires the pay-as-you-go Blaze pricing plan regardless of your Gemini API provider").

## B. Firebase AI Logic, App Check, spend caps, token verification

**F1. Spark free tier quote: "requires that your project is not linked to a Cloud Billing account. This means your Firebase project is on the no-cost Spark pricing plan."** (02 §3.3, README §5). **CORRECTED wording; substance confirmed.** https://firebase.google.com/docs/ai-logic/pricing, "Gemini Developer API 'free tier'":
- "The Gemini Developer API "free tier" lets you get started without having to provide a payment method. It gives you limited access to certain models and access to many basic features."
- "To use this "free tier", you do ***not*** link your project to a Cloud Billing account. This means your Firebase project is on the no-cost Spark pricing plan."
- The page also says that "Using some models (especially preview models and media-generating models) might require billing."

**F2. Agent Platform / Vertex "always requires Blaze"** (02, README). **CONFIRMED.** https://firebase.google.com/docs/ai-logic/faq-and-troubleshooting, comparison table, Pricing row: Developer API "Available on both the no-cost Spark pricing plan and the pay-as-you-go Blaze pricing plan"; Agent Platform "Always requires the pay-as-you-go Blaze pricing plan (when used with Firebase AI Logic)".

**F3. App Check enforcement required from 2026-11-02** (02 §1 and §3.3 [S-check], README). **CONFIRMED, with a newer detail.**
- https://firebase.google.com/docs/ai-logic/security-checklist: "On November 2, 2026, Firebase automatically enforced App Check for Firebase AI Logic in all projects to help protect the Gemini API from abuse."
- Same page: "If you unenforce App Check *(strongly not recommended)*, be aware that **on January 21, 2027, Firebase will automatically re-enforce App Check and it can't be unenforced.**"
- The app-check page carries the same wording.

**F4. "Starting in early July 2026 ... Firebase automatically enforces Firebase App Check for Firebase AI Logic" in guided setup** (02 §3.3; 02 §1 table "Auto-enforced in console guided setup from early July 2026"). **CORRECTED (superseded).** The current app-check, security-checklist and FAQ pages do not contain this sentence. The only July 2026 events are API-key changes: "early July 2026 (which was when Firebase AI Logic stopped using these API keys)". The operative fact is now F3.

**F5. Flutter: `FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance)`, optional `useLimitedUseAppCheckTokens: true`** (02 §1, §3.3). **CORRECTED (detail).** https://firebase.google.com/docs/ai-logic/app-check:
- "This special instantiation is only required if your app uses the Flutter plugin `firebase_ai` v3.11.0 or lower (BoM v4.12.0 or lower). If your app uses a newer version of the plugin, this special instantiation isn't needed."
- Replay protection needs at minimum "Flutter v4.15.0+ (App Check v4.10.0+)".

**F6. Pricing "takes effect starting September 1, 2026"** (02 §3.3 [S-check]). **CORRECTED.** The current pricing page has no September 1, 2026 text. It now says:
- "**Prepayment usually required** ... After linking a Cloud Billing account, the Gemini Developer API requires most projects to *provide a prepayment* to access the API".
- Welcome credits "*cannot* be used towards Gemini Developer API costs, and **as of *November 16, 2026*, the applicability of these credits has changed for the Agent Platform Gemini API (formerly Vertex AI)**".

**F7. Credits "cannot be used towards Gemini Developer API costs"** (02). **CONFIRMED** (same page, quoted in F6).

**F8. "all usage of the Gemini Developer API is pay-as-you-go" after billing is linked** (02). **CONFIRMED** (pricing page): "After linking a Cloud Billing account, *all usage* of the Gemini Developer API is *pay-as-you-go pricing* (including any usage through the Firebase AI Logic SDKs)."

**F9. Per-user abuse limits "not verified"; README "No per-user limit by Auth confirmed"** (02 §3.3, README row E). **CORRECTED.**
- https://firebase.google.com/docs/ai-logic/quotas: "**You can use the Firebase AI Logic API rate limit (quota) as a "per user" rate limit for your app**" and "The Firebase AI Logic API rate limit is set quite high by default (100 RPM)".
- The FAQ says: "By default, Firebase AI Logic sets the request limit per user at 100 requests per minute (RPM)."

**F10. Spend caps cover AI Logic, App Hosting, Cloud Functions, Extensions** (01 notes). **CONFIRMED.** https://firebase.google.com/docs/projects/billing/spend-caps: "Firebase AI Logic, Firebase App Hosting, Cloud Functions for Firebase, and Firebase Extensions."

**F11. Spend caps are not hard caps, enforcement is delayed, and overages are billed** (01, README §5). **CONFIRMED.** Same page: "**Spend caps are *not* "hard caps".** Due to latency in usage reporting, spend cap enforcement is ***not instantaneous*** and can be delayed by several minutes. Any cost overages incurred during this delay will be billed as normal."

**F12. Usage is paused for the rest of the month; caps are measured on gross costs** (01). **CONFIRMED.** Same page:
- "new usage of the service for the rest of the month is paused unless the [spend cap is lifted]".
- "When a service is paused due to an enforced spend cap, your client-side app will start throwing errors".
- The cap "is based on gross costs and do *not* include savings and credits".

**F13. App Hosting requires Blaze** (01). **CONFIRMED.** https://firebase.google.com/docs/app-hosting/costs: "App Hosting requires a project that's on the pay-as-you-go Blaze pricing plan." The quoted "starting August 1, 2025, you begin incurring costs" sentence is no longer on the page. This is immaterial.

**F14. Firebase ID token verification** (01 §"Firebase ID token", 03 §4). **CONFIRMED** for `alg` "RS256", `iss` "Must be `"https://securetoken.google.com/<projectId>"`", `sub` "Must be a non-empty string and must be the `uid` of the user or device", and the use of "the value of `max-age`". Also: "This does not check whether or not the token has been revoked."
- `kid`: "Must correspond to one of the public keys listed at `https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com`" (https://firebase.google.com/docs/auth/admin/verify-id-tokens).
- **CORRECTED:** the JWK-format URL in 01 (`.../service_accounts/v1/jwk/securetoken@...`) is not on the page. The documented source is the X.509 URL.

**F15. App Check custom backend** (01). **CONFIRMED.** https://firebase.google.com/docs/app-check/custom-resource-backend:
- "Obtain the Firebase App Check public JSON Web Key (JWK) Set from the App Check JWKS endpoint: `https://firebaseappcheck.googleapis.com/v1/jwks`".
- "cache them for up to 6 hours".
- Replay protection uses `consume` with the "Firebase App Check Token Verifier" role (Admin SDK).

## C. Cloudflare Workers

Sources:
- https://developers.cloudflare.com/workers/platform/limits/ (schema `dateModified` 2026-12-15).
- https://developers.cloudflare.com/workers/platform/pricing/ (`dateModified` 2026-12-08).
- https://developers.cloudflare.com/durable-objects/reference/data-location/ (`dateModified` 2026-06-26).
- https://developers.cloudflare.com/data-localization/regional-services/ (`dateModified` 2026-07-23).
- https://developers.cloudflare.com/workers/runtime-apis/bindings/rate-limit/ (`dateModified` 2026-11-12).

**CF1. Request limit** (01, README). **CONFIRMED.** Requests "100,000/day"; "Accounts on the Workers Free plan have a daily request limit of 100,000 requests, resetting at midnight UTC. When a Worker exceeds this limit, Cloudflare returns **Error 1027**."

**CF2. CPU limit** (01, README). **CONFIRMED.** CPU time "10 ms | 5 min"; exceeding it returns "Error 1102 ... `Worker exceeded resource limits`".

**CF3. Typical CPU use** (01, README). **CONFIRMED** verbatim: "The average Worker uses approximately 2.2 ms per request. Heavier workloads that handle authentication, server-side rendering, or parse large payloads typically use 10-20 ms."

**CF4. Network waits are free** (01, README). **CONFIRMED.** "Waiting on network requests (such as `fetch()` calls, KV reads, or database queries) does **not** count toward CPU time."

**CF5. Duration** (01). **CONFIRMED.**
- "There is no hard limit on duration for HTTP-triggered Workers. As long as the client remains connected, the Worker can continue processing, making subrequests, and streaming a response body."
- "`waitUntil()` can extend execution for up to 30 seconds".
- During runtime updates there is "up to 20 minutes to finish. This includes streaming HTTP responses".

**CF6. Memory and subrequests** (01). **CONFIRMED.** Memory "128 MB"; Subrequests "50/request" (Free) / "10,000/request" (Paid).

**CF7. Paid pricing** (01, README). **CONFIRMED.**
- "minimum charge of $5 USD per month for an account".
- Standard: "10 million included per month +$0.30 per additional million"; "30 million CPU milliseconds included per month +$0.02 per additional million CPU milliseconds".
- "Max of 5 minutes of CPU time per invocation (default: 30 seconds)".

**CF8. Worked example and subrequest billing** (01). **CONFIRMED.** The 15M requests at 7 ms example gives "Total | $8.00", and "Cloudflare does not bill for subrequests you make from your Worker."

**CF9. Durable Object jurisdictions** (01). **CONFIRMED.** "Jurisdictions are used to create Durable Objects that only run and store data within a region to comply with local regulations such as the GDPR". "Workers may still access Durable Objects constrained to a jurisdiction from anywhere in the world."

**CF10. "Whether Regional Services is available on Free is not confirmed"** (01, README "EU-only processing not guaranteed on Free"). **CORRECTED (resolved).** The Regional Services page says: "**Confirm your entitlements.** Regional Services is an Enterprise add-on." So EU-only request processing is **not** available on Free or Paid self-serve plans.

**CF11. Rate Limiting binding "(not verified)"** (01 abuse protection). **CONFIRMED (exists).** The binding page shows `MY_RATE_LIMITER` with a `limit()` method. It also warns: "The Rate Limiting API provides an approximate limit. Counts are eventually consistent". The page does not say which plans include it.

**CF12. Cloudflare DPA v6.4, effective 3 Apr 2026, incorporated in self-serve terms** (01, README). **STILL CANNOT OPEN** (`www.cloudflare.com` is not allowed).

**CF13. "Search metadata suggests the Limits page was updated late July 2026 and Pricing early October 2026"** (01). **CORRECTED.** The pages' own `dateModified` values are 2026-12-15 (Limits) and 2026-12-08 (Pricing). None of the figures above changed.

## D. Hetzner (Cloud, GPU, Inference API)

Sources:
- https://www.hetzner.com/cloud/cost-optimized/ (fetched 2026-12-16).
- https://www.hetzner.com/cloud/regular-performance/.
- https://docs.hetzner.com/general/others/ipv4-pricing/ ("Last change on 2026-11-27").
- https://www.hetzner.com/gpu and https://www.hetzner.com/dedicated-rootserver/gex44/ (which now redirects).
- https://www.hetzner.com/ai/inference-api.
- https://docs.hetzner.com/ai/inference-api/api-usage/limits, /billing and /models/models-and-licences (each "Last change on 2026-11-11").
- https://docs.hetzner.com/general/company-and-policy/experiments/inference/.
- https://www.hetzner.com/pressroom/ and its press releases.

Note: the Hetzner site showed "We noticed you're browsing from a different part of the world", but the prices shown are EUR for eu-central (FSN/NBG/HEL).

**H1. CX23 €5.49 vs €5.99 conflict** (01 table, notes, check log; README row). **CORRECTED (resolved).**
- The cost-optimized page lists "CX23 ... 2 Intel®/AMD 4 GB 40 GB NVMe ... € 5.99 per month, excl. VAT ... € 0.0096 per hour" and shows a "Price incl. IPv4" label.
- The IP pricing doc lists "Cloud Primary IPv4 € 0.50 ($ 0.60) monthly".
- €5.99 = €5.49 + €0.50, so both figures are right: **€5.49 without IPv4 and €5.99 with IPv4, excl. VAT.** (Reading the €5.99 as IPv4-inclusive is an inference from the label plus the arithmetic. The €5.49 base comes from the removed price-adjustment doc.)

**H2. CAX11 "€5.99/mo excl. VAT, +~€0.50 IPv4"** (01). **CORRECTED.** The page shows "CAX11 ... 2 Ampere® 4 GB 40 GB ... € 6.49 per month, excl. VAT" (the IPv4-inclusive figure; = €5.99 + €0.50).

**H3. Primary IPv4 ~€0.50/month** (01, README). **CONFIRMED.** "Cloud Primary IPv4 € 0.50 ($ 0.60) monthly" (ipv4-pricing doc, last change 2026-11-27). Also: "We charge € 0.50 / $ 0.60 per month (excl. VAT) for our Primary IPv4s" (docs.hetzner.com/cloud/servers/primary-ips/overview/).

**H4. CAX41 "€40.99/month net"** (03, README). **CONFIRMED as the base price; the page displays €41.49.** The page shows "CAX41 ... 16 Ampere® 32 GB 320 GB ... € 41.49 per month, excl. VAT ... € 0.0665 per hour" under "Price incl. IPv4" (= €40.99 + €0.50).

**H5. "Limited availability" of cloud instances / cost-optimized plans not orderable** (01, 03, README). **CONFIRMED and stronger.**
- On 2026-12-16 the static HTML of the cost-optimized page marks **all eight** plans (CX23, CAX11, CX33, CAX21, CX43, CAX31, CX53, CAX41) "not available" with "This product is currently unavailable. Please check back later."
- The regular-performance page does the same for the EU CPX plans (CPX02 €5.49 ... CPX62).
- Caveat: availability may be updated by JavaScript or per location in the Console. Check it in the Hetzner Console before relying on any Hetzner VM.

**H6. Price increases of 1 April 2026 and 15 June 2026 (docs price-adjustment page)** (01, 03). **Split result.**
- 1 April: **CONFIRMED.** https://www.hetzner.com/pressroom/statement-price-adjustment, "Statement on price adjustment as of April 1st 2026", 23rd February 2026: "The price changes take effect on 1 April 2026 and are for both new orders and existing products."
- 15 June: **STILL CANNOT OPEN.** The docs page now returns 404.
- **Newer:** https://www.hetzner.com/pressroom/price-reduction-cloud-servers-in-helsinki-now-15-percent-cheaper/ (10th November 2026): "Starting 10 November 2026, we are reducing prices for cloud servers at our Helsinki (HEL1) location by 15 percent for new orders and rescales." This covers "Regular Performance (CPX)" and "General Purpose (CCX)" only, so CX/CAX prices are unchanged.

**H7. GEX44 (RTX 4000 SFF Ada 20 GB) €184/month + €79 or €159 setup; €232.30 + €114 in the price-adjustment doc; Falkenstein only** (03 table §1, §3, §4, §7, §8; README rows B and option text). **CORRECTED.**
- **GEX44 is no longer offered.** https://www.hetzner.com/dedicated-rootserver/gex44/ now redirects to `/dedicated-rootserver/gex45/`, and the GPU page (https://www.hetzner.com/gpu) lists GEX45, GEX63, GEX131 and GEX430, with no GEX44.
- The cheapest GPU server is now **GEX45**: "Intel® Core™ i5-13500 ... NVIDIA RTX PRO™ 4000 Blackwell SFF Edition ... 64 GB DDR4 ... 2x 512 GB NVMe ... Available Locations HEL 1 ... € 214.00 per month, excl. VAT ... € 209.00 one-time setup fee, excl. VAT". The description says "With 24 GB of GDDR7 ECC VRAM".

**H8. GEX45 €214 + €209 setup** (03). **CONFIRMED** (quoted in H7). Location on the product page: HEL1 (Helsinki), not Falkenstein.

**H9. Inference API launched 1 Dec 2026** (03, README). **CONFIRMED.** Pressroom: "Taking control of AI: Hetzner introduces its own Inference API — 1st December 2026".

**H10. Inference API prices** (03, README). **CONFIRMED** (https://www.hetzner.com/ai/inference-api):
- "GLM 5.3 Flash | Chat, code, vision | € 0.1000, excl. VAT /mio. tokens | € 0.0250, excl. VAT /mio. tokens cached | € 0.4000, excl. VAT /mio. tokens".
- "GLM 5.3 | € 0.6300 ... € 0.1580 cached ... € 2.5200".
- "BGE M3 | Embedding | € 0.0100".

**H11. Inference API data use** (03, README). **CONFIRMED.**
- "Do you store my prompts or use them for training? No. Our zero-retention policy covers prompts and responses. We do not store them and do not use them to train or improve models. The policy applies to all customers ... For prompt caching, we briefly store parts of prompts in RAM ... Log files and billing data do not contain any content from your requests."
- "Hosted in Europe: Without exception, the models run in our own data centers: GDPR-compliant and ISO 27001-certified."
- The docs add: "Requests and responses are never stored permanently, neither on disks nor in logs."
- The DPA itself was not opened.

**H12. Spending limit €1-€20,000/month, default €10** (03, README). **CONFIRMED.**
- docs .../api-usage/limits: "Consumption cap | €1 to €20,000 per calendar month, default €10 (excl. VAT)".
- Caveat from the same page: running and in-flight requests still complete, "This means your consumption for the month can be slightly higher than the consumption cap" (example: cap €10, actual €10.09).
- Rate limit: "Each inference token can send 100 requests per minute per model" (product FAQ).

**H13. No free trial** (03). **CONFIRMED.** "Is there a free trial? No. Initial tests usually cost only a few cents."

**H14. Model list "GLM-5.3, GLM 5.3 Flash, Kolibri 1, BGE M3"** (03 table). **CORRECTED (out of date).**
- Kolibri 1 was in the launch list: "At launch, four selected open-weight AI models are available: GLM 5.3, GLM 5.3 Flash, Kolibri 1, and BGE M3" (press release, 1 Dec 2026).
- The current models-and-licences doc lists "GLM 5.3 (GLM-5.3 License), GLM 5.3 Flash (MIT License), Qwen4 35B (`Qwen/Qwen4-35B-A3B`, Apache License 2.0), Bienenelfe 1 (`Aleph-Alpha/Bienenelfe-1`, Apache License 2.0), BGE M3 (MIT License)".
- Prices: "Qwen4 35B | Chat, code, vision | € 0.0550 ... € 0.0100 cached ... € 0.3300"; "Bienenelfe 1 | Chat | € 0.0700 ... € 0.0180 cached ... € 0.2800".
- "Bienenelfe 1 is designed for German and English."
- The product FAQ still mentions "Kolibri 1".

**H15. "no SLA"** (03, README). **STILL CANNOT FIND.** "SLA" does not appear on the Inference API product page, the press release or the docs pages opened. The only SLA text found is the 99.9% cloud-server SLA on /cloud. Leave it marked unverified.

**H16. "A free experiment ran Aug-8 Dec 2026, now closed"** (03, README). **Partly confirmed.** https://www.hetzner.com/blog/inference-experiment/ ("Inference Experiment: What we learned after one week", August 17, 2026): "use our LLM free of charge"; "the experiment will continue on a smaller scale". The product page says "The Hetzner Inference API started as an experiment in which we provided our customers with a free prototype". **The 8 Dec 2026 end date was not found: STILL CANNOT OPEN / unverified.**

## E. Mistral

**M1. "Experiment" plan: free API, phone verification, no card, ~1 req/s, 500k TPM, 1B tokens/month** (02 §1 table, §3.5; README Mistral row, option A cost table, §4 condition; 02 §4 point 1). **CORRECTED: there is no free API tier now.** https://docs.mistral.ai/admin/billing-usage/usage-limits (fetched as `/llms/admin/billing-usage/usage-limits/llms.txt`):
- "**Free mode** includes a monthly allowance for trying Vibe and Studio, but no API usage. You can create API keys in Studio › API keys. Model requests made with these keys, such as chat completions, fail with HTTP status `402` (code `2314`). The requests fail until you enable pay-as-you-go with prepaid credits, or move to a plan that includes API usage: Pro or Team."
- The subscriptions doc adds: "Available plans include Free mode, Pro, Team, and Enterprise" and "Free mode includes only Vibe usage."
- **The README's free fallback ("A with Cloudflare Workers Free + Mistral Experiment with training switched off, also €0 and no card") no longer exists.**

**M2. Experiment opt-out quote: "You have the right to opt out of this program at any time"** (02, README §5). **STILL CANNOT OPEN** (help.mistral.ai is refused by the proxy), and it is superseded by M1.
- The ZDR doc (https://docs.mistral.ai/admin/monitor-comply/zero-data-retention) says: "ZDR and training opt-out are separate controls ... Training opt-out | Whether eligible data can be used to improve Mistral models. You do not need ZDR to opt out of model training." It links to the help-center article.
- The pricing page row "Model training" shows "Opt-out available" for Free, Pro and Team, and "Opt-out" for Enterprise.

**M3. Scale (paid): "not used to train our artificial intelligence models"** (02, README). **STILL CANNOT OPEN** (help.mistral.ai). Note that the plan name "Scale" no longer appears in the docs read; the plans are now Free / Pro / Team / Enterprise, plus pay-as-you-go. Per M2, the pricing page suggests opt-out (not default-off) on Pro and Team. Confirm on help.mistral.ai before claiming "paid = no training".

**M4. "Prices for Mistral Small / Ministral: not obtained"** (02 §3.5; README "Not found"). **CORRECTED.** https://docs.mistral.ai/inference/pricing (USD per 1M tokens, Standard):
- "Mistral Small 4 | $0.15 | - | $0.6"
- "Ministral 3 (14B) | $0.2 | - | $0.2"
- "Ministral 3 (8B) | $0.15 | - | $0.15"
- "Ministral 3 (3B) | $0.1 | - | $0.1"
- "Mistral Large 4 | $0.7 | $0.07 | $2.1"
- The page also lists "Regional inference (+10%)".

**M5. "EU hosting is the default per Mistral marketing" / "EU by default"** (02 table; README). **CORRECTED.** https://docs.mistral.ai/inference/regional-inference:
- "`api.mistral.ai` | Global | No [upcharge] | Not region-specific ... Mistral does not commit to a specific inference location for requests sent to this endpoint."
- "`api.eu.mistral.ai` | EU | Yes | Multiple data centers in EU and EFTA countries".
- "Regional inference is billed at 1.1× standard list pricing (a 10% upcharge)".
- Limits: "Function calling is the only supported regional tool" and "Regional inference does not make the Mistral control plane regional."

**M6. ZDR page exists** (02). **CONFIRMED.** ZDR applies to stateless endpoints including `/v1/chat/completions`. It is granted on request: "We review each request and may approve or deny it."

**M7. Mistral privacy doc says API data is not used for training, which conflicts with the help center** (02 [S-check]). **STILL CANNOT OPEN.** `docs.mistral.ai/admin/security-access/privacy` resolves to help.mistral.ai, which is blocked.

**M8. Ministral 3: Apache 2.0, 3B/8B/14B, base/instruct/reasoning, 2 Dec 2025, 256K context** (03). **CONFIRMED.**
- https://mistral.ai/news/mistral-3/ (December 2, 2025): "we release the Ministral 3 series, available in three model sizes: 3B, 8B, and 14B parameters ... base, instruct, and reasoning variants ... each with image understanding capabilities, all under the Apache 2.0 license."
- The docs model page (`/llms/models/ministral-3-3b-25-12/llms.txt`) gives "Released: 2025-12-02", "Context window: 256K tokens" and "Function Calling".
- The HF card (`mistralai/Ministral-3-3B-Instruct-2512`, `license: apache-2.0`, lastModified 2026-11-24) says "native function calling and JSON outputting".
- Languages listed: "en, fr, es, de, it, pt, nl, zh, ja, ko, ar". **Romanian is not listed.**

**M9. New conflict to flag (not in the files).** The mistral.ai/pricing FAQ says: "Open-weight models (e.g., Mistral 7B) are Apache 2.0 licensed for research/individual use; while commercial deployments require a Mistral license with separate terms for derivatives and production use." This conflicts with the Apache 2.0 licence itself and with the Ministral 3 HF card ("Open-source license allowing usage and modification for both commercial and non-commercial purposes"). The licence file in the weights repo governs, but note the marketing statement before publishing.

## F. Open-weight model cards (Hugging Face)

**O1. Gemma 4 is Apache 2.0** (03, 04, README). **CONFIRMED.** https://huggingface.co/google/gemma-4-E4B-it (README front matter `license: apache-2.0`, `license_link: https://ai.google.dev/gemma/docs/gemma_4_license`; lastModified 2026-11-03): "License: Apache 2.0 | Authors: Google DeepMind". E2B has the same licence.

**O2. Languages, tool use and context** (03, 04). **CONFIRMED** (same card): "Out-of-the-box support for 35+ languages, pre-trained on 140+ languages"; "Native support for structured tool use, enabling agentic workflows"; "Context windows of up to 128K tokens (E2B/E4B) and 256K tokens (12B, 26B A4B/31B)".

**O3. Romanian in the 35+ list** (03, 04, README). **STILL NOT NAMED.** The HF card does not list the 35 languages. The full gemma.ai model card is blocked.

**O4. Gemma release dates (Mar 31 / Apr 16 / "12B Unified" June 3, 2026)** (03). **STILL CANNOT OPEN** (`gemma.ai/models/releases/`). HF repo creation dates are consistent: gemma-4-E4B-it 2026-03-02, 26B-A4B-it 2026-03-11, 12B-it 2026-05-23, 12B-it-qat gguf 2026-06-05. The HF card describes "12B Unified" as an "encoder-free architecture".

**O5. Memory: "E4B ~4.5 GB at 4-bit; 26B A4B ~14.4 GB at 4-bit"** (03 §3, §7). Model card not reachable (gemma.ai). Google's own official QAT GGUF files on HF (`/api/models/.../tree/main`):
- `google/gemma-4-26B-A4B-it-qat-q4_0-gguf`: `gemma-4-26B_q4_0-it.gguf` = 14.44 GB, so **26B figure CONFIRMED**.
- `google/gemma-4-E4B-it-qat-q4_0-gguf`: `gemma-4-E4B_q4_0-it.gguf` = 5.15 GB (+0.99 GB vision `mmproj`), so the **E4B figure is CORRECTED** to "~5.2 GB (Google's Q4_0 QAT GGUF; ~4.5 GB per model card, not opened)".

**O6. Gemma Terms of Use "last modified April 1, 2026"** (03). **STILL CANNOT OPEN** (redirects to gemma.ai).

**O7. Qwen3.5 small: Apache 2.0, 201 languages, 262,144 context** (03). **CONFIRMED on the official cards** (this resolves the checker's "came from mirrors" concern).
- https://huggingface.co/Qwen/Qwen3.5-4B and /Qwen3.5-9B: `license: apache-2.0`; "Expanded support to 201 languages and dialects"; "Context Length: 262,144 natively and extensible up to 1,010,000 tokens."
- Created 2026-02-27.

**O8. Qwen3.5-9B BFCL-V4 66.1 and TAU2-Bench 79.1, "from a news article, not an official page"** (03 table and §5). **CONFIRMED on the official HF card.** In the Qwen3.5-9B/4B card benchmark table (columns GPT-OSS-120B, GPT-OSS-20B, Qwen3-Next-80B-A3B-Thinking, Qwen3-30BA3B-Thinking-2507, Qwen3.5-9B, Qwen3.5-4B):
- BFCL-V4 row: "--, --, 49.7, 42.4, **66.1**, 50.3".
- TAU2-Bench row: "--, --, 57.4, 41.9, **79.1**, 79.9".

**O9. Qwen3.8-27B under Apache 2.0** (03). **CONFIRMED.** https://huggingface.co/Qwen/Qwen3.8-27B: `license: apache-2.0`, created 2026-08-05, "262,144 natively". The Qwen3.8-Max custom licence was not checked (it has no HF weights page).

**O10. "A 'Qwen4-35B-A3B' open release appears in only one source ... treat as unverified"** (03 §7). **CORRECTED.** https://huggingface.co/Qwen/Qwen4-35B-A3B exists: `license: apache-2.0`, createdAt 2026-12-03, lastModified 2026-12-08, "Context Length: 1,048,576 natively". It is also served by the Hetzner Inference API (H14). It is a 35B-total / 3B-active MoE, so it is a strong candidate for a single 24 GB GPU (GEX45).

**O11. Gemma 4 E2B on LiteRT-LM, iPhone 17 Pro: GPU decode 56 tok/s, TTFT 0.3 s, 1,450 MB; CPU 25 tok/s, 1.9 s, 607 MB; "~2.58GB"** (04). **CONFIRMED.** https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm (`license:apache-2.0`):
- "iPhone 17 Pro | CPU | 532 | 25.0 | 1.9 | 2583 | 607".
- "iPhone 17 Pro | GPU | 2,878 | 56.5 | 0.3 | 2583 | 1450" (prefill tok/s, decode tok/s, TTFT s, model size MB, peak memory MB).
- Benchmarks used "1024 prefill tokens and 256 decode tokens with a context length of 2048". The file size is also given as "2,722,352,245 bytes (approximately 2.72 GB)".

## Tally

- CONFIRMED: 40 (F2, F3, F7, F8, F10-F15, G5, CF1-CF9, CF11, H3-H6 (April), H8-H13, M6, M8, O1, O2, O5 (26B), O7-O9, O11).
- CORRECTED: 19 (G8, F1, F4, F5, F6, F9, F14 (JWK URL), CF10, CF13, H1, H2, H7, H14, M1, M4, M5, O5 (E4B), O10, plus 01's CAX41 display price folded into H4).
- STILL CANNOT OPEN: 16 (G1, G2, G3, G4, G6, G7, CF12, H6 (15 June doc), H15, H16 (end date), M2, M3, M7, O3, O4, O6).

## What this changes for decisions

1. **The free fallback path is gone.** Mistral has no free API (M1). If the Gemini EEA terms block Spark use, there is no €0, no-card fallback in this file family.
2. **The Gemini terms are still unopened.** They are now served from aistudio.google.com, which must be allowed before the "now" recommendation (E) can be confirmed.
3. **App Check is permanently enforced from 21 Jan 2027.** Firebase AI Logic gives a 100 RPM per-user limit by default, so "no per-user limit" is wrong.
4. **Hetzner VMs and GEX44 cannot be planned on as written.** The VM plans are shown as unavailable; GEX44 is withdrawn, and GEX45 (€214 + €209, Helsinki) replaces it.
5. **Cheaper EU paid options now exist:**
   - Hetzner Qwen4 35B at €0.055 in / €0.33 out.
   - Mistral Ministral 3 3B at $0.10 / $0.10, +10% for the EU endpoint.
   - Mistral's pay-as-you-go runs on prepaid credits and has a "Monthly overage spending cap".
6. **Cloudflare is confirmed, apart from the DPA.** EU-only request processing (Regional Services) is Enterprise-only.

---

## Corrections to apply

Each entry gives the file, the exact old text and the exact new text. Paths are relative to /home/user/nouri/research/.

1. File: engine-hosting/02-model-providers.md
   Old: `| **Mistral La Plateforme** (EU company) | "Experiment" plan is free and needs phone verification, no card. ~1 req/s, 500k TPM, 1B tokens/month per model per a third-party guide [S] | Prices not opened (mistral.ai blocked) | EU hosting is the default per Mistral marketing [unverified] |`
   New: `| **Mistral La Plateforme** (EU company) | **No free API [V, docs.mistral.ai usage-limits, 2026-12-16]:** "Free mode includes a monthly allowance for trying Vibe and Studio, but no API usage"; API calls fail with HTTP 402 until pay-as-you-go with prepaid credits or a Pro/Team plan | Ministral 3 3B $0.10 / $0.10; 8B $0.15 / $0.15; 14B $0.20 / $0.20; Mistral Small 4 $0.15 / $0.60 per 1M tokens [V, docs.mistral.ai/inference/pricing] | Global endpoint `api.mistral.ai`: "Mistral does not commit to a specific inference location". EU endpoint `api.eu.mistral.ai` at "1.1× standard list pricing" [V] |`

2. File: engine-hosting/02-model-providers.md
   Old: `- Prices for Mistral Small / Ministral: **not obtained**.`
   New: `- Prices [V, https://docs.mistral.ai/inference/pricing, 2026-12-16]: Ministral 3 (3B) $0.1 / $0.1, (8B) $0.15 / $0.15, (14B) $0.2 / $0.2, Mistral Small 4 $0.15 / $0.6 per 1M tokens; EU regional endpoint +10%. **There is no free API plan any more**: "Free mode includes a monthly allowance for trying Vibe and Studio, but no API usage" (https://docs.mistral.ai/admin/billing-usage/usage-limits). The Experiment-plan notes above are out of date.`

3. File: engine-hosting/02-model-providers.md
   Old: `Fallback free path: Mistral Experiment with training opt-out, but that needs your own server to hide the key.`
   New: `There is no free fallback: Mistral's free mode has no API usage since its plan change (verified 2026-12-16). The cheapest paid fallback is Mistral Ministral 3 or Hetzner Inference API behind your own server.`

4. File: engine-hosting/02-model-providers.md
   Old: `"Starting in early July 2026 ... Firebase automatically enforces Firebase App Check for Firebase AI Logic" in guided setup.`
   New: `[V, 2026-12-16] "On November 2, 2026, Firebase automatically enforced App Check for Firebase AI Logic in all projects"; if unenforced, "on January 21, 2027, Firebase will automatically re-enforce App Check and it can't be unenforced." The explicit `appCheck:` argument is only needed for `firebase_ai` v3.11.0 or lower; replay protection needs Flutter v4.15.0+ (App Check v4.10.0+).`

5. File: engine-hosting/02-model-providers.md
   Old: `  - **[S-check]** The Firebase AI Logic pricing page snippet mentions pricing that "takes effect starting September 1, 2026", but it does not say which line items.`
   New: `  - [V, 2026-12-16] The current pricing page has no 1 September 2026 item. It says that after linking billing "the Gemini Developer API requires most projects to *provide a prepayment*", and that Free Trial credit rules for the Agent Platform API changed "as of November 16, 2026".`

6. File: engine-hosting/02-model-providers.md
   Old: `- Per-user abuse limits (only App Check, no Firebase Auth gate) and how terms/processor roles apply under Firebase: not verified.`
   New: `- Per-user limit [V, https://firebase.google.com/docs/ai-logic/quotas]: the Firebase AI Logic API quota acts as a per-user limit, "set quite high by default (100 RPM)"; lower it for Nouri. Gemini Developer API limits are per project ("apply to all applications and IP addresses that use that Firebase project"). On Spark, the Gemini "Unpaid Services" terms apply (https://firebase.google.com/docs/ai-logic/data-governance).`

7. File: engine-hosting/02-model-providers.md
   Old: `**[S-check] May already be shut down**: one snapshot of the Gemini deprecations page lists shutdown on 2026-10-16, with Gemini 3.1 Flash-Lite as the replacement. Other snapshots show no date. Do not plan on this model |`
   New: `[V, firebase.google.com/docs/ai-logic/models, 2026-12-16] Gemini Developer API: "Shutdown date: --- Replacement: gemini-3.5-flash-lite"; Agent Platform (Vertex): "Shutdown date: October 20, 2026". Marked for replacement; do not plan on this model |`

8. File: engine-hosting/02-model-providers.md
   Old: `- **[S-check] Model lifecycle:** the Gemini API deprecations page (https://ai.google.dev/gemini-api/docs/deprecations, not opened) has conflicting snapshots. One lists `gemini-2.5-flash-lite` shutdown on 2026-10-16 (replacement `gemini-3.1-flash-lite`). A Google forum thread cites a Vertex retirement date of 2026-10-20. A Firebase search snippet also says Gemini 2.5 models shut down "in October 2026". Treat Gemini 2.5 prices as historical.`
   New: `- **Model lifecycle [V, https://firebase.google.com/docs/ai-logic/models, 2026-12-16]:** `gemini-2.5-flash-lite` has no Developer API shutdown date but is marked for replacement by `gemini-3.5-flash-lite`; on Agent Platform (Vertex) it shut down October 20, 2026. `gemini-2.5-flash` and `gemini-2.5-pro` Developer API requests are "routed" to newer models "starting December 1, 2026". `gemini-3.5-flash-lite` (released July 21, 2026) has no shutdown date. ai.google.dev now redirects to aistudio.google.com (not allowed in this session), so the deprecations page itself is still unopened. Treat Gemini 2.5 prices as historical.`

9. File: engine-hosting/01-servers.md
   Old: `| **Hetzner Cloud** | None | CX23 **€5.49/mo** / CAX11 (ARM) €5.99/mo excl. VAT, +~€0.50 IPv4 (from 15 June 2026) [SECONDARY citing Hetzner docs]. **Conflict (checker)**: a hetzner.com search snippet lists CX23 "from € 5.99 per month, excl. VAT" (cache age unclear); check live page |`
   New: `| **Hetzner Cloud** | None | CX23 **€5.99/mo incl. IPv4** (= €5.49 + €0.50 Primary IPv4) / CAX11 (ARM) €6.49/mo incl. IPv4, excl. VAT [OPENED hetzner.com/cloud/cost-optimized and docs ipv4-pricing, 2026-12-16]. **On 2026-12-16 all cost-optimized plans were shown "not available"**; check orderability in the Console |`

10. File: engine-hosting/01-servers.md
    Old: `- Checker: hetzner.com is blocked here too. A search snippet of https://www.hetzner.com/cloud/cost-optimized/ shows CX23 "from € 5.99 per month, excl. VAT, or € 0.0096 per hour", which conflicts with the €5.49 above; the snippet's cache date is unknown. Treat the CX23 price as €5.49-5.99 + VAT until the live page is checked.`
    New: `- [OPENED 2026-12-16] https://www.hetzner.com/cloud/cost-optimized/ shows CX23 "€ 5.99 per month, excl. VAT ... € 0.0096 per hour" and CAX11 "€ 6.49 per month" under a "Price incl. IPv4" label. Cloud Primary IPv4 is "€ 0.50 ($ 0.60) monthly" (https://docs.hetzner.com/general/others/ipv4-pricing/), so €5.99 = €5.49 + IPv4. All eight cost-optimized plans were marked "not available" ("This product is currently unavailable. Please check back later."). The docs price-adjustment page now returns 404. Hetzner cut Helsinki CPX/CCX prices 15% from 10 Nov 2026 (CX/CAX not affected).`

11. File: engine-hosting/01-servers.md
    Old: `The JWK-format URL `https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com` is from memory, **unverified**. The docs reference an X.509 cert endpoint.`
    New: `[OPENED 2026-12-16] The docs give only the X.509 endpoint: `kid` "Must correspond to one of the public keys listed at `https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com`"; verification "does not check whether or not the token has been revoked". The JWK-format URL is not on the page, so use the X.509 endpoint.`

12. File: engine-hosting/01-servers.md
    Old: `Whether Regional Services is available on Free is **not confirmed**.`
    New: `[OPENED 2026-12-16, https://developers.cloudflare.com/data-localization/regional-services/] "Regional Services is an Enterprise add-on", so EU-only request processing is not available on Free or self-serve Paid.`

13. File: engine-hosting/01-servers.md
    Old: `Search metadata suggests the Limits page was updated late July 2026 and Pricing early October 2026 (not seen on the page).`
    New: `[OPENED 2026-12-16] All Limits and Pricing figures above are confirmed verbatim on the pages (dateModified 2026-12-15 for Limits, 2026-12-08 for Pricing).`

14. File: engine-hosting/03-open-weight-self-host.md
    Old: `| **Server: Hetzner GPU (GEX44, RTX 4000 SFF Ada 20 GB)** | None | **€184/month** + setup of **€79 or €159** (search snippets of Hetzner's product page conflict; checker's 2026-12-15 snippet showed "184.00 ... Setup + 159.00") [S]. Hetzner's price-adjustment doc lists **GEX44-1 at €232.30/month + €114 setup** [S]; not clear if in force. GEX45 (24 GB Blackwell) €214/month + €209 setup [S] | Falkenstein, Germany only [S] |`
    New: `| **Server: Hetzner GPU (GEX45, RTX PRO 4000 Blackwell SFF 24 GB)** | None | **€214/month + €209 one-time setup**, excl. VAT [V, hetzner.com/gpu, 2026-12-16]. GEX44 is no longer offered (its page redirects to GEX45) | HEL1 (Helsinki, Finland) per product page [V] |`

15. File: engine-hosting/03-open-weight-self-host.md
    Old: `- GEX44: "€184 per month plus a €79 one-time setup fee. All prices excl. VAT", Falkenstein only; i5-13500, 64 GB RAM, RTX 4000 SFF Ada 20 GB. https://www.hetzner.com/gpu , https://www.hetzner.com/dedicated-rootserver/gex44/ [S].`
    New: `- [V 2026-12-16] GEX44 has been withdrawn: https://www.hetzner.com/dedicated-rootserver/gex44/ redirects to /gex45/. GEX45: "Intel® Core™ i5-13500 ... NVIDIA RTX PRO™ 4000 Blackwell SFF Edition ... 64 GB DDR4 ... Available Locations HEL 1 ... € 214.00 per month, excl. VAT ... € 209.00 one-time setup fee, excl. VAT"; 24 GB GDDR7 VRAM. Use GEX45 wherever this file says GEX44 (€214/month instead of €184-232).`

16. File: engine-hosting/03-open-weight-self-host.md
    Old: `New product, "no SLA" [S]. Model list is small (GLM-5.3, GLM 5.3 Flash, Kolibri 1, BGE M3) [S].`
    New: `New product; "no SLA" not found on the official pages (unverified). Models [V, docs.hetzner.com/ai/inference-api/models/models-and-licences, 2026-11-11]: GLM 5.3, GLM 5.3 Flash (MIT), Qwen4 35B (Apache 2.0; €0.055 in / €0.33 out), Bienenelfe 1 (German/English; Apache 2.0), BGE M3. Kolibri 1 was in the launch list only. Rate limit 100 requests/min per token per model; the consumption cap can be slightly exceeded by in-flight requests.`

17. File: engine-hosting/03-open-weight-self-host.md
    Old: `A "Qwen4-35B-A3B" open release appears in only one source and conflicts with others; treat as unverified.`
    New: `[V, 2026-12-16] Qwen4-35B-A3B is released: https://huggingface.co/Qwen/Qwen4-35B-A3B, `license: apache-2.0`, created 2026-12-03, "Context Length: 1,048,576 natively"; it is also on the Hetzner Inference API. Qwen3.8-27B is confirmed Apache 2.0 on https://huggingface.co/Qwen/Qwen3.8-27B.`

18. File: engine-hosting/03-open-weight-self-host.md
    Old: `Benchmarks: Qwen3.5-9B BFCL-V4 66.1 and TAU2-Bench 79.1, from a news article, not an official page [S].`
    New: `Benchmarks: Qwen3.5-9B BFCL-V4 66.1 and TAU2-Bench 79.1 [V, official model card https://huggingface.co/Qwen/Qwen3.5-9B].`

19. File: engine-hosting/03-open-weight-self-host.md
    Old: `Memory: E4B ~4.5 GB at 4-bit; 26B A4B ~14.4 GB at 4-bit. https://ai.google.dev/gemma/docs/core/model_card_4 [S].`
    New: `Memory: Google's official Q4_0 QAT GGUF files are 5.15 GB for E4B (+0.99 GB vision projector) and 14.44 GB for 26B A4B [V, huggingface.co/google/gemma-4-*-it-qat-q4_0-gguf]; the model card (now at gemma.ai, not reachable here) reportedly says ~4.5 GB / ~14.4 GB. Licence Apache 2.0, "35+ languages" out of the box and "140+" pre-trained, and native tool use are confirmed on https://huggingface.co/google/gemma-4-E4B-it; Romanian is not named.`

20. File: engine-hosting/README.md
    Old: `| **Mistral La Plateforme** (French) | "Experiment" plan free, phone check, no card [S] | Not found | EU by default [unverified] |`
    New: `| **Mistral La Plateforme** (French) | **No free API** ("Free mode ... no API usage") [V] | Ministral 3 3B $0.10 / $0.10; Mistral Small 4 $0.15 / $0.60 per 1M tokens [V] | Global endpoint has no location commitment; EU endpoint +10% [V] |`

21. File: engine-hosting/README.md
    Old: `| Mistral Experiment (free, opt-out) | **$0** | Probably not allowed / too limited (unverified) | Not realistic |`
    New: `| Mistral Experiment | No longer exists: Mistral free mode has no API usage [V, 2026-12-16] | n/a | n/a |`

22. File: engine-hosting/README.md
    Old: `use the free fallback instead: **A with Cloudflare Workers Free + Mistral Experiment with training switched off**, also €0 and no card.`
    New: `there is no longer a €0 fallback (Mistral's free mode has no API usage, verified 2026-12-16). The cheapest fallback is **A with Cloudflare Workers Free + a paid EU model with a hard cap** (Hetzner Inference API, €1-€10 cap, or Mistral pay-as-you-go prepaid credits with a monthly spending cap).`

23. File: engine-hosting/README.md
    Old: `It does not use Auth. **App Check** protects it; required since 2026-11-02 [S] | "API Clients made available to users in the EEA ... may use only Paid Services" [S]. So publishing needs Blaze. No per-user limit by Auth confirmed |`
    New: `It does not use Auth. **App Check** protects it; auto-enforced since 2026-11-02 and permanently from 2027-01-21 [V] | "API Clients made available to users in the EEA ... may use only Paid Services" [S, terms page now at aistudio.google.com, still not opened]. So publishing needs Blaze. Per-user limit: Firebase AI Logic API quota, default 100 RPM per user [V] |`

24. File: engine-hosting/README.md
    Old: `| **Hetzner Cloud VM** (small server) | None | CX23 €5.49-5.99/month + ~€0.50 IPv4 (sources conflict) [S] |`
    New: `| **Hetzner Cloud VM** (small server) | None | CX23 €5.99/month incl. IPv4 (= €5.49 + €0.50), excl. VAT [V]; all cost-optimized plans shown "not available" on 2026-12-16 [V] |`

25. File: engine-hosting/README.md
    Old: `Hetzner CAX41 ~€41/month (CPU, slow); GEX44 GPU €184-232/month + €79-159 setup [S]`
    New: `Hetzner CAX41 €41.49/month incl. IPv4 (CPU, slow; shown "not available"); GEX45 GPU €214/month + €209 setup (GEX44 withdrawn) [V]`

26. File: engine-hosting/README.md
    Old: `  - Gemini models are retired often (2.5 Flash-Lite possibly shut down in Oct 2026) [S].`
    New: `  - Gemini models are retired often: 2.5 Flash-Lite shut down on Vertex on 2026-10-20 and is marked for replacement by 3.5 Flash-Lite on the Developer API; 2.5 Flash and 2.5 Pro requests are routed to newer models from 2026-12-01 [V, firebase.google.com/docs/ai-logic/models].`

27. File: engine-hosting/README.md
    Old: `1. Allow these hosts in the research environment so the [S] facts can be opened: `ai.google.dev`, `firebase.google.com`, `mistral.ai`, `docs.mistral.ai`, `help.mistral.ai`, `developers.cloudflare.com`, `www.cloudflare.com`, `www.hetzner.com`, `docs.hetzner.com`, `huggingface.co`, `support.apple.com`, `developers.google.com`.`
    New: `1. Allow these hosts so the remaining [S] facts can be opened: `aistudio.google.com` (ai.google.dev Gemini docs and terms now redirect there), `gemma.ai` (Gemma docs and terms now redirect there), `help.mistral.ai`, `legal.mistral.ai`, `www.cloudflare.com`, `support.apple.com`. Firebase, Cloudflare docs, Hetzner, Mistral docs and Hugging Face facts were opened on 2026-12-16 (see verification/p-ai-hosting.md).`

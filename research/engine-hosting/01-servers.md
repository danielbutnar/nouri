# 01 - Where the server code runs (LLM proxy for Nouri)

Research date: 2026-12-15. Scope: a small backend that holds the model API key, verifies the Firebase ID token, (optionally) verifies a Firebase App Check token, calls the LLM (streaming), and rate-limits per user. It does NOT store health data; it forwards the user's message plus tool definitions to the model provider and streams the reply back. The rule engine stays on the phone.

## How the sources were checked (read this first)

This research session had heavy network limits. **Only `cloud.google.com` could be opened directly with WebFetch.** Every other official host failed DNS resolution in this sandbox (developers.cloudflare.com, vercel.com, deno.com, firebase.google.com, docs.cloud.google.com, render.com, docs.oracle.com, www.hetzner.com, and by implication the rest). For those, the figures below come from **web-search result summaries of the official pages** (the search tool returned the official URL and a summary or snippet of the page text). In this file:

- **[OPENED]** = I fetched the official page myself, and the quote is from that fetch.
- **[SEARCH-OFFICIAL]** = the official URL came up in search, and the quote is a search snippet of that page. I could not open the page or see its version/date. Treat these as likely correct but **re-check them before any spending decision**.
- **[SECONDARY]** = only third-party sources were found. Treat these as unverified.

To finish verification, the session network would need to allow these hosts: developers.cloudflare.com, firebase.google.com, docs.cloud.google.com, vercel.com, deno.com, render.com, fly.io, railway.com, koyeb.com, docs.oracle.com, hetzner.com, scaleway.com, supabase.com, netlify.com.

## Load assumptions used for the cost estimates

- (a) Daniel alone: ~30 messages/day, about 900 requests/month. With tool-calling round trips, assume up to ~3 model calls per message, so about 2,700 proxy requests/month.
- (b) 100 active users at the same rate: about 3,000 msgs/day, about 90k/month (up to about 270k proxy requests).
- (c) 1,000 active users: about 30,000 msgs/day, about 900k/month (up to about 2.7M proxy requests, or about 90k/day).
- Each request is I/O-bound. The server verifies 1-2 JWTs, does a rate-limit check, and spends 2-30 s waiting on a streamed LLM response. CPU work is small; wall-clock time is long. So **CPU-time-billed** platforms (Cloudflare) are cheap for this, and **wall-clock or instance-time-billed** platforms (Cloud Run request billing, Vercel or Netlify function duration) charge for the waiting.
- **LLM token costs are not included.** They are covered in other files and will dominate the cost at (b) and (c).

## Comparison table

| Option | Free tier limits | Paid price | EU region / data residency | Trains on data? | DPA / GDPR | Card / billing needed? | Flutter/Dart fit | Firebase ID token verification | Main risks |
|---|---|---|---|---|---|---|---|---|---|
| **Cloudflare Workers** | 100,000 req/day; **10 ms CPU per invocation**; I/O wait not counted; no wall-clock limit while client connected [SEARCH-OFFICIAL] | Workers Paid: **$5/mo minimum**, 10M req + 30M CPU-ms included, then $0.30/M req, $0.02/M CPU-ms [SEARCH-OFFICIAL] | Global edge by default. Durable Objects can be pinned with `jurisdiction("eu")`. Regional Services / Data Localization Suite were historically Enterprise add-ons; free-plan availability not confirmed | Hosting, so no model training involved; not verified on page | Cloudflare DPA v6.4 (effective 3 Apr 2026 per search) is incorporated into the Self-Serve Subscription Agreement [SEARCH-OFFICIAL, checker; not opened] | **No** for Free (unverified from page; widely known) | Dart client calls an HTTPS endpoint. Server code is JS/TS (or Wasm) | `jose` library + Google JWKS (WebCrypto RS256). App Check JWKS supported the same way | 10 ms CPU cap (Error 1102 if exceeded). Cloudflare's own docs say workloads that "handle authentication ... typically use 10-20 ms" [SEARCH-OFFICIAL, checker], so JWT verification may exceed Free; edge runs in any country unless you pay for regional controls |
| **Deno Deploy** | ~1M req/mo, 20 GiB egress, 10 h active CPU/mo [SECONDARY] | Pro ~$20/mo [SECONDARY] | Not verified | n/a | Not verified | Not verified | JS/TS | `jose` + JWKS | Pricing pages could not be opened; the product has been reorganized (Subhosting "sunsetting July 20, 2026") |
| **Vercel Functions (Hobby)** | Numeric limits not retrieved | Pro (not retrieved) | Region selectable (not verified) | n/a | Not verified | No for Hobby (not verified) | JS/TS | `jose` + JWKS | **Hobby is non-commercial only**. Fine while personal, not if published commercially |
| **Netlify Functions** | Free: **300 credits/mo**; production deploy = 15 credits; functions draw from the same pool [SEARCH-OFFICIAL] | Paid credit plans (not retrieved) | Not verified | n/a | Not verified | No (not verified) | JS/TS | `jose` + JWKS | Credit pool is small and opaque for long streaming functions |
| **Google Cloud Run** | 2M req/mo, 180,000 vCPU-s, 360,000 GiB-s (request billing) [OPENED] | Pay as you go above free tier | **EU regions available** (europe-west1/4/8/9, europe-north1/2, europe-southwest1 are Tier 1) [OPENED] | n/a | Google Cloud DPA (not opened) | **Yes, normally needs a Cloud Billing account** ("aggregated across projects by billing account") [OPENED]. Possible exception: "Starter Tier" (needs "A Google account" only, no payment method or billing account [OPENED blog, 22 Jun 2026]); but it is an AI Studio app-builder bundle, region unknown, and its terms say use is "for trade, business, craft or professional purposes only" [OPENED terms, last modified 11 May 2026]. **Corrected by checker**: the "form of payment for anti-fraud" quote belongs to the Free Trial, not Starter Tier | **Can run Dart** (container with `dart compile exe`, `shelf`) | Official guidance + any JWT lib; same Google project as Firebase | Billing account = uncapped liability, which conflicts with the Spark-only decision |
| **Firebase App Hosting** | No-cost allowances on Blaze | Blaze pay-as-you-go | Cloud Run regions | n/a | Firebase/GCP terms | **Requires Blaze** [SEARCH-OFFICIAL] | Built for web frameworks, poor fit for an API | Admin SDK | Requires Blaze, so ruled out by the Spark constraint. Note that Firebase now offers **service-level spend caps** on Blaze for App Hosting / Functions (see notes) |
| **Supabase Edge Functions** | 500,000 invocations/mo, 150 s wall clock, 256 MB; **2 free projects** per owner [SEARCH-OFFICIAL] | Pro $25/mo (not retrieved this session) | Project region selectable (EU available, not verified this session) | n/a | Supabase DPA (not opened) | No for Free | Deno/TS | `jose` + JWKS | Daniel's free quota is used by another app. The 2-project limit applies across orgs he owns, so this is effectively unavailable for free |
| **Render (free web service)** | 750 free instance hours/mo; **spins down after 15 min idle, about 1 min cold start** [SEARCH-OFFICIAL] | Paid instances (not retrieved) | Frankfurt region exists; free in Frankfurt not confirmed | n/a | Not verified | Not verified | **Dart via Docker** | Any JWT lib (Dart: `dart_jsonwebtoken` + JWKS fetch) | 1-minute cold start ruins chat UX |
| **Fly.io** | **No free tier** in 2026 [SECONDARY] | shared-cpu-1x 256 MB **$2.19/mo** (Fly page per search; older docs say $1.94) [SEARCH-OFFICIAL] | Frankfurt, Amsterdam, Paris etc. (not verified this session) | n/a | Not verified | **Yes (card)** | Dart via Docker | Any JWT lib | Pay-as-you-go without a hard cap (not verified) |
| **Railway** | Free trial: one-time $5 credit, no card. Free plan $1/mo of usage (sources conflict: $1 vs $5); region choice needs Hobby [SEARCH-OFFICIAL] | Hobby **$5/mo** including $5 usage [SEARCH-OFFICIAL] | EU West exists (not verified) | n/a | Not verified | Free: no card; Hobby: yes | Dart via Docker | Any JWT lib | Free services sleep; docs contradict each other |
| **Koyeb** | 1 free instance (512 MB, 0.1 vCPU), Frankfurt or Washington, scale to zero after 1 h [SECONDARY] | Pro $29/mo + compute [SECONDARY] | Frankfurt | n/a | Not verified | **Card with $29 pre-auth hold** (FAQ) [SEARCH-OFFICIAL] | Dart via Docker | Any JWT lib | Koyeb's own Mistral AI announcement: "New users will only be able to sign up for those plans" (Pro and above) [SEARCH-OFFICIAL, checker]; another Koyeb post contradicts this |
| **Oracle Cloud Always Free (ARM)** | A1 ARM VM (allocation reportedly cut to **2 OCPU / 12 GB in Aug 2026**) [SECONDARY] | Pay as you go | EU home regions (Frankfurt, Amsterdam, etc.); home region fixed at signup | n/a | Oracle DPA (not opened) | **Card verification required; no prepaid/virtual cards** [OPENED FAQ, checker 2026-12-15] | Native Dart AOT on ARM64 works | Any JWT lib | Idle reclaim (A1 memory <10% over 7 days quoted second-hand); "accounts idle 30 days... may be deemed abandoned"; A1 capacity often unavailable; you run the OS yourself |
| **Hetzner Cloud** | None | CX23 **€5.99/mo incl. IPv4** (= €5.49 + €0.50 Primary IPv4) / CAX11 (ARM) €6.49/mo incl. IPv4, excl. VAT [OPENED hetzner.com/cloud/cost-optimized and docs ipv4-pricing, 2026-12-16]. **On 2026-12-16 all cost-optimized plans were shown "not available"**; check orderability in the Console | **Germany (Falkenstein/Nuremberg) and Finland (Helsinki)**, EU company | n/a | Hetzner DPA (AVV) available (not opened) | **Yes** | Native Dart AOT (x86 or ARM) | Any JWT lib | Two price hikes in 2026; "Limited availability of cloud instances" for some new customers since 26 June 2026; cost-optimized plans sometimes not orderable [SECONDARY] |
| **Scaleway** | Serverless Containers: 400,000 GB-s + 200,000 vCPU-s/mo free [SEARCH-OFFICIAL] | STARDUST1-S ~€0.43/mo (IPv6 only) or ~€3.35/mo with IPv4 [SEARCH-OFFICIAL + SECONDARY] | **France (Paris), Netherlands (Amsterdam), Poland (Warsaw)**, EU company | n/a | Scaleway DPA (not opened) | **Yes** (account requires payment method; not verified) | Dart container on Serverless Containers, or a VM | Any JWT lib | Stardust stock is often sold out (not verified); overage prices on the serverless page conflict |

"Trains on data?": none of these are model providers. They host the code and only see transit data. Model-training terms belong to the LLM provider file. The relevant hosting questions are logs, which must not contain message bodies, and DPA coverage.

## Recommendation

**Best free option: Cloudflare Workers Free.**
- It needs no billing account, so it cannot charge.
- Request volume fits all three scenarios. Even 1,000 users at ~90k proxy requests/day is under the 100,000/day cap, though only just if every message makes 3 model calls.
- Time spent waiting on the LLM stream does not count as CPU time, and there is no wall-clock limit while the phone stays connected. That suits streaming.
- The real constraint is **10 ms CPU per request**. Cloudflare itself says authentication-heavy Workers "typically use 10-20 ms", so this is a real risk, not a formality. RS256 verification of the ID token (and the App Check token) via WebCrypto, plus a pass-through stream, should fit, but it must be measured. Cache the JWKS, don't re-parse SSE chunks needlessly, and pipe the provider stream straight through.
- If the cap is hit, the upgrade is **$5/month flat**, which covers 10M requests. That would cover scenario (c) with no overage under these assumptions.
- **Caveats:**
  - The code is TypeScript, not Dart.
  - Workers run at the edge closest to the user, which for Romanian users is normally an EU location. Strict EU-only *processing* is not guaranteed on Free.
  - The Worker stores no health data, but it does process it in transit, so it should still go in the privacy notice. Cloudflare's DPA was not verified this session.

**Best cheap paid EU option: Hetzner Cloud CX23 (or CAX11 ARM) in Germany/Finland, ~€6/month + VAT (~€7.3/month at Romanian 21% VAT; VAT treatment not verified).**
- It is an EU company with EU-only data centres.
- It can run the server **in Dart** (`shelf` + `dart compile exe`), so the server can share code or types with the Flutter app.
- The flat price is the same for (a), (b) and (c). One small VM can easily proxy 1,000 users' I/O-bound streams, and it has no cold starts.
- **Downsides:** Daniel must run the server himself (OS updates, TLS via Caddy, systemd, firewall). Prices rose twice in 2026, and new-customer availability has been limited.
- **Fallback: Scaleway STARDUST1-S (~€3.35/mo with IPv4, France)** if it can be ordered.

**Not recommended:**
- Cloud Run / Firebase App Hosting: both need a billing account (Blaze), which conflicts with the "cannot charge" decision. Firebase spend caps soften this; see notes.
- Render free / Railway free: they sleep, so cold starts would ruin chat.
- Oracle Always Free: card verification, reclaim and capacity risks, and Daniel would do all the sysadmin.
- Supabase: the free quota is already used.
- Vercel Hobby: non-commercial only.
- Koyeb: needs a card, and signups are restricted.

**Abuse protection (any host):**
1. Verify the Firebase ID token on every request (signature via Google JWKS, `aud` = project ID, `iss` = `https://securetoken.google.com/<projectId>`, `exp`, non-empty `sub`).
2. Verify the App Check token from the `X-Firebase-AppCheck` header against `https://firebaseappcheck.googleapis.com/v1/jwks`. On Android this uses Play Integrity; Flutter's `firebase_app_check` package provides the token.
3. Apply a per-uid daily message quota. On Workers use the Rate Limiting binding or a Durable Object (not verified); on a VM, an in-memory or SQLite counter.
4. Cap `max_tokens` per call.
5. Set a hard monthly budget at the LLM provider, since that is where the real money is spent.

## Per-option notes

### Cloudflare Workers
- Limits [SEARCH-OFFICIAL, https://developers.cloudflare.com/workers/platform/limits/]: free CPU time "10 ms" per invocation; "Exceeding it returns Error 1102". Requests: "100,000 requests per day", reset "at midnight UTC", over limit gives "Error 1027". Memory 128 MB; subrequests 50/request. CPU accounting: "Waiting on network requests (such as fetch() calls, KV reads, or database queries) does not count toward CPU time."
- Duration (same page): "There is no hard limit on duration for HTTP-triggered Workers. As long as the client remains connected, the Worker can continue processing, making subrequests, and streaming a response body." Also: "waitUntil() can extend execution for up to 30 seconds after the response is sent or the client disconnects." During runtime updates, "existing Workers requests and connections up to 20 minutes to finish. This includes streaming HTTP responses". Changelog 2026-04-09 "relaxed connection limiting" exists (not read).
- **Checker (2026-12-15, search snippets of the same page; page still not openable):** limits re-confirmed (100,000/day, midnight UTC, Error 1027; 10 ms; Error 1102 "Worker exceeded resource limits"). The same page also says the average Worker uses about 2.2 ms per request, but heavier workloads that "handle authentication, server-side rendering, or parse large payloads typically use 10-20 ms". That is a real risk for verifying two RS256 JWTs on Free; measure before relying on Free. [OPENED 2026-12-16] All Limits and Pricing figures above are confirmed verbatim on the pages (dateModified 2026-12-15 for Limits, 2026-12-08 for Pricing).
- Pricing [SEARCH-OFFICIAL, https://developers.cloudflare.com/workers/platform/pricing/]: "minimum charge of $5 USD per month for an account"; "10 million included per month +$0.30 per additional million"; "30 million CPU milliseconds included per month +$0.02 per additional million CPU milliseconds"; paid CPU limit default 30 s, configurable up to 5 min. Free KV reads are 100,000/day, shared with Workers requests.
- Checker re-search: "$5 USD per month", 10M requests / 30M CPU-ms, "$0.30 per additional million" and "$0.02 per additional million CPU milliseconds" re-confirmed as the Standard usage model; Cloudflare's worked example: 15M requests at 7 ms = $8.00/month. Subrequests are not billed. [SEARCH-OFFICIAL]
- DPA [SEARCH-OFFICIAL, https://www.cloudflare.com/cloudflare-customer-dpa/, not opened; host blocked]: search shows version 6.4 effective April 3, 2026, and Cloudflare's APPI page says the DPA is "incorporated by reference into our Enterprise Service Agreement and our Self-Serve Subscription Agreement", i.e. it should also cover Free accounts. Confirm on the page.
- Data location [SEARCH-OFFICIAL, https://developers.cloudflare.com/durable-objects/reference/data-location/]: "Durable Objects can be created so that they only run and store data within a specific jurisdiction to comply with local regulations such as the GDPR". `jurisdiction("eu")` restricts the DO, but "Workers may still access Durable Objects constrained to a jurisdiction from anywhere in the world." The Data Localization Suite was launched as "an add-on for Enterprise customers" (2020 blog). [OPENED 2026-12-16, https://developers.cloudflare.com/data-localization/regional-services/] "Regional Services is an Enterprise add-on", so EU-only request processing is not available on Free or self-serve Paid.
- Cost: (a) $0, (b) $0, (c) $0 if CPU stays under 10 ms and requests stay under 100k/day; otherwise $5/mo.

### Deno Deploy
- deno.com could not be opened. Search: a third party (Toolradar, "checked Nov 2026") lists Free "1M requests/month, 20 GiB egress, 10 hr Active CPU/month", Pro $20/mo. Deno Subhosting docs say it is "sunsetting on July 20, 2026". Everything here is **unverified**. It would be a viable alternative to Workers (TS, `jose`), but no evidence was gathered for it this session.

### Vercel Functions
- [SEARCH-OFFICIAL, https://vercel.com/docs/limits/fair-use-guidelines and https://vercel.com/terms]: "Hobby teams are restricted to non-commercial personal use only. All commercial usage of the platform requires either a Pro or Enterprise plan." Terms: Hobby services "may be used only for personal or non-commercial purposes." Vercel may pause Hobby teams that exceed limits. Function limits were not retrieved.
- Fine for Daniel alone. Publishing with any monetization would require Pro. Duration-based billing is a poor fit for long LLM streams.

### Netlify Functions
- [SEARCH-OFFICIAL, https://docs.netlify.com/manage/accounts-and-billing/billing/billing-for-credit-based-plans/credit-based-pricing-plans/]: Free "300 monthly credits"; "Production deploys are charged 15 credits each"; function requests draw from the same credit pool; on Free "you can either wait till the start of your next billing cycle or upgrade". Credit rates changed 2026-04-14 (changelog). Credit cost per function-second was not retrieved, so it cannot be sized.

### Google Cloud Run
- [OPENED, https://cloud.google.com/run/pricing, fetched 2026-12-15, no date on page]: request-based billing free tier "First 180,000 vCPU-seconds free per month", "First 360,000 GiB-seconds free per month", "2 million requests free per month". The free tier "is applied as a spending based discount using Tier 1 pricing" and "is aggregated across projects by billing account and resets every month; you are billed only for usage past the free tier." Tier 1 includes europe-west1, europe-west4, europe-west8, europe-west9, europe-north1, europe-north2, europe-southwest1.
- Billing account: the page frames the free tier by billing account, so a normal project needs a Cloud Billing account (i.e. a card and uncapped liability).
- **Starter Tier (corrected by checker).** [OPENED, https://cloud.google.com/blog/topics/developers-practitioners/the-starter-tier-for-google-ai-studio-explained, dated June 22, 2026]: "You can get started with using this app builder bundle without a payment method (like a credit card) or a billing account." The comparison table's "What we need from you" row for Starter Tier is "A Google account. Accept Starter Tier Additional Terms of Service". **The original draft attributed "A form of payment for anti-fraud purposes" to Starter Tier; on the page that is the Free Trial column.** Other facts from the page: "you can deploy up to two active web applications at a time per Google Account"; "Every Google AI Studio deployment creates a Cloud Run service"; resources "run in a single region that is locked in when you first provision" and "You can't change the region"; it is "best for AI Studio prototyping"; the page says the max container instances is pinned to 1 (context unclear). It does **not** say whether you can deploy your own container (e.g. a Dart server) outside AI Studio, does not list Cloud Run quotas, and does not say an EU region is available.
- [OPENED, https://cloud.google.com/terms/starter-tier-additional-terms-of-service, "Last modified May 11, 2026"]: "4.1. Business Purpose. You agree that your use of the ST Offerings is for trade, business, craft or professional purposes only." "4.2. ... You must be 18 years of age or older". ST Offerings "are not Google Cloud services and, as such, are not subject to the Google Cloud Terms of Service". "5.1 ... When you use the ST Offering, we process Your Content in accordance with the DPA." It also bars processing HIPAA health information without a BAA (US rule; not the GDPR point). Conclusion: Starter Tier is a no-billing, Google-run option, but it is built for AI Studio apps, its region choice is unknown, and a purely personal hobby use may not fit the "business purpose" clause. **Not a confirmed path for a Dart proxy.**
- Streaming cost: request-based billing charges for the whole request duration. 900k msgs × 15 s × 1 vCPU = 13.5M vCPU-s, far above 180k free. One instance with concurrency 80 is cheaper, but sizing it is not done here.

### Firebase App Hosting / spend caps
- [SEARCH-OFFICIAL, https://firebase.google.com/docs/app-hosting/costs]: "App Hosting requires a project that's on the pay-as-you-go Blaze pricing plan"; "starting August 1, 2025, you begin incurring costs ... once you exceed the ... Blaze pricing plan allowances."
- **Recent change worth flagging:** [SEARCH-OFFICIAL, https://firebase.google.com/docs/projects/billing/spend-caps]: spend caps exist for "Firebase AI Logic, Firebase App Hosting, Cloud Functions for Firebase, and Firebase Extensions", set on the underlying Cloud Run service. When enforced, the "client-side app starts throwing errors". But the page also says spend cap budgets are not "hard caps". Checker, via search snippets of the same page [SEARCH-OFFICIAL]: "Due to latency in usage reporting, spend cap enforcement is not instantaneous and can be delayed by several minutes. Any cost overages incurred during this delay will be billed as normal." When enforced, "any new usage for the applicable service will be paused for the rest of the month unless you explicitly lift the enforced spend cap." Costs are measured "based on gross costs and do not include savings and credits". So a cap limits but does not eliminate spending. This could reopen Cloud Functions on Blaze with a cap, but it still needs a billing account, so it is Daniel's call. **Firebase AI Logic** is also covered by spend caps and is relevant to the LLM-provider file.

### Supabase Edge Functions
- [SEARCH-OFFICIAL, https://supabase.com/docs/guides/functions/pricing and /limits]: Free 500,000 invocations; "You are granted two free projects. The project limit applies across all organizations where you are an Owner or Administrator. Paused projects do not count"; wall clock "Free Plan: 150s"; "Maximum Memory: 256MB". Daniel's slots are taken. Pausing the other app's project would free one, but that is his call.

### Render
- [SEARCH-OFFICIAL, https://render.com/docs/free]: "Render spins down a Free web service that goes 15 minutes without receiving inbound traffic", "spin-up taking about one minute", "750 Free instance hours" per workspace per month. A minute-long cold start on the first message of the day is unacceptable for the check-in UX.

### Fly.io
- [SEARCH-OFFICIAL, https://fly.io/pricing]: "shared-cpu-1x · 256MB $0.0030 [per hour] $2.19 [per month]". Older docs page: $1.94. Third parties say there is no free plan or trial in 2026 and that RAM rose from $5 to $6/GB-month on Oct 1, 2026 [SECONDARY]. Cost: about $2-5/mo for all three scenarios (1 machine; 2 for HA), plus egress. A card is required.

### Railway
- [SEARCH-OFFICIAL, https://docs.railway.com/pricing/plans, /free-trial]: "One-time $5 credit grant to try Railway. No credit card required." "The Hobby plan includes $5 of resource usage per month" and "you always pay the $5 subscription fee". Free tier: "$1 of resource usage each month, no credit card, services that sleep when idle" (another page says $5, a conflict). To "pick a region" requires upgrading to Hobby.

### Koyeb
- Checker [SEARCH-OFFICIAL, https://www.koyeb.com/blog/koyeb-is-joining-mistral-ai-to-build-the-future-of-ai-infrastructure]: "New users will only be able to sign up for those plans" (Pro and above), and "You'll need a valid payment method and must subscribe to one of our paid plans to get started." A separate Koyeb post (https://www.koyeb.com/blog/sustaining-free-compute-in-a-hostile-environment) describes a card prompt only when bot checks fail. They conflict; neither page opened.
- [SEARCH-OFFICIAL, https://www.koyeb.com/docs/faqs/pricing]: "We require a credit card to prevent fraud and abuse. We verify the card you enter by placing a $29 pre-authorization hold and immediately canceling it." [SECONDARY]: free instance 512 MB / 0.1 vCPU, Frankfurt or Washington; new signups restricted from Sept 2026 during the move to Mistral AI.

### Oracle Cloud Always Free
- [OPENED by checker 2026-12-15, https://www.oracle.com/cloud/free/faq/, no date on page]: "We use your contact information and credit/debit card information for account setup and identity verification." "These holds are removed by your bank, typically within three to five days, and do not result in actual charges to your account." "We do not accept debit cards with a PIN or virtual, single-use, or prepaid cards." "Accounts left idle for 30 days or more may be deemed abandoned and become eligible for suspension or termination." "all existing Ampere A1 instances are disabled and then deleted after 30 days unless you upgrade to a paid account" (when A1 exceeds the Always Free limit). The FAQ and https://www.oracle.com/cloud/free/ do not state the A1 OCPU/GB numbers or the idle-reclaim thresholds, so the Aug 2026 reduction remains unverified.
- Idle reclaim: the official page has a "Reclamation of Idle Compute Instances" section (heading only seen). A forum quote of the policy says a 7-day window with "Memory utilization is less than 10% (applies to A1 shapes only)". CPU and network thresholds were **not verified**. If A1 resources exceed the Always Free allotment, "all existing Ampere A1 Compute instances are disabled and then deleted after 30 days". User reports say A1 limits dropped to 2 OCPU / 12 GB in Aug 2026 [SECONDARY].

### Hetzner
- [SECONDARY citing https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/]: "The price adjustment applies to new orders and cloud instance rescales starting from 15 June 2026". CX23 €3.99 → €5.49, CAX11 €4.49 → €5.99 (excl. VAT, excl. IPv4). An earlier April 1, 2026 increase took CX23 from €2.99 to €3.99. "Since 26 June 2026, Hetzner's status page has carried a 'Limited availability of cloud instances' notice". Primary IPv4 about €0.50/mo. **Not opened.** Confirm on hetzner.com/cloud before ordering.
- [OPENED 2026-12-16] https://www.hetzner.com/cloud/cost-optimized/ shows CX23 "€ 5.99 per month, excl. VAT ... € 0.0096 per hour" and CAX11 "€ 6.49 per month" under a "Price incl. IPv4" label. Cloud Primary IPv4 is "€ 0.50 ($ 0.60) monthly" (https://docs.hetzner.com/general/others/ipv4-pricing/), so €5.99 = €5.49 + IPv4. All eight cost-optimized plans were marked "not available" ("This product is currently unavailable. Please check back later."). The docs price-adjustment page now returns 404. Hetzner cut Helsinki CPX/CCX prices 15% from 10 Nov 2026 (CX/CAX not affected).

### Scaleway
- [SEARCH-OFFICIAL, https://www.scaleway.com/en/pricing/serverless/]: Serverless Containers "400 000 GB-s Free Tier per account and per month" plus 200,000 vCPU-s. Overage figures conflict between EN, FR and FAQ (€0.000005 vs €0.000002 vs €0.0000010 per GB-s).
- [SEARCH-OFFICIAL, https://www.scaleway.com/en/pricing/virtual-instances/]: STARDUST1-S "€0.0006 /HOUR, ~€0.43 /MONTH" (IPv6-only); Flexible IPv4 "€0.004/h", so about €3.35/mo total. Scaleway also blogged about a "hardware supercycle" affecting prices (not read).
- Serverless Containers may be a **free EU option for a Dart container**. Free tier vs scale-to-zero cold start was not verified, and an account with a payment method is likely required.

### Firebase ID token and App Check verification (all options)
- ID token [SEARCH-OFFICIAL, https://firebase.google.com/docs/auth/admin/verify-id-tokens]: when using a third-party JWT library, the token's `kid` "Must correspond to one of the public keys listed at" the securetoken endpoint; `alg` "RS256"; `aud` = project ID; `iss` = `https://securetoken.google.com/<projectId>`; `sub` "must be a non-empty string"; cache keys using "the value of max-age in the Cache-Control header". [OPENED 2026-12-16] The docs give only the X.509 endpoint: `kid` "Must correspond to one of the public keys listed at `https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com`"; verification "does not check whether or not the token has been revoked". The JWK-format URL is not on the page, so use the X.509 endpoint.
- App Check [SEARCH-OFFICIAL, https://firebase.google.com/docs/app-check/custom-resource-backend]: "Obtain the Firebase App Check public JSON Web Key (JWK) Set from the App Check JWKS endpoint: `https://firebaseappcheck.googleapis.com/v1/jwks`"; check RS256, header type, project, expiry, audience; do not hardcode keys; cache up to 6 h. Replay protection (`consume=True`) needs the Admin SDK with the "Firebase App Check Token Verifier" role, so it is not available from a plain JWKS check on Workers.
- On Workers: `jose`'s `createRemoteJWKSet` + `jwtVerify` works with WebCrypto (library behaviour not verified this session). On Dart: `dart_jsonwebtoken` or `jose` packages plus a manual JWKS fetch (not verified).

## Unverified

- Every Cloudflare figure was seen only via search snippets of the official pages; nothing was opened. The same applies to all non-Google providers.
- Cloudflare: the DPA (www.cloudflare.com not allowed) and log retention. (Resolved 2026-12-16: Regional Services is an Enterprise add-on; the Rate Limiting binding and Durable Object jurisdictions exist [V].)
- Whether RS256 verification of two JWTs plus streaming fits in 10 ms CPU. This needs a measurement.
- Deno Deploy free and paid limits (third-party only).
- Vercel Hobby function limits; Netlify credit cost per function-second.
- Google Cloud Starter Tier: Cloud Run quotas, whether a custom (Dart) container can be deployed outside AI Studio, whether an EU region can be chosen, and whether personal use fits the "business purpose" clause. (The "form of payment" question is resolved: that applies to the Free Trial, not Starter Tier.)
- Firebase spend-cap enforcement details: now seen via search snippets (several-minute delay, overages billed); page itself still not opened.
- Oracle idle-reclaim CPU/network thresholds; the Aug 2026 A1 reduction.
- Hetzner prices on the official page; current orderability for new customers; VAT handling for a Romanian private customer.
- Scaleway Stardust availability; correct serverless overage rate; payment-method requirement.
- Fly.io free trial and card requirements; Railway free tier ($1 vs $5); Render free in Frankfurt.
- Koyeb signup status after the Mistral AI move (official posts conflict).
- Cloudflare DPA version/coverage of Free accounts (search only).
- (Resolved 2026-12-16) The docs give only the X.509 endpoint for Firebase ID token keys; use it.

## Sources

Opened:
- https://cloud.google.com/run/pricing (fetched 2026-12-15; page shows no date; re-opened by checker, quotes match)
- https://cloud.google.com/blog/topics/developers-practitioners/the-starter-tier-for-google-ai-studio-explained (opened by checker; dated June 22, 2026)
- https://cloud.google.com/terms/starter-tier-additional-terms-of-service (opened by checker; "Last modified May 11, 2026")
- https://www.oracle.com/cloud/free/faq/ and https://www.oracle.com/cloud/free/ (opened by checker 2026-12-15; no date on page)

Official pages seen through search results only (not opened; dates/versions not visible):
- https://developers.cloudflare.com/workers/platform/limits/
- https://developers.cloudflare.com/workers/platform/pricing/
- https://developers.cloudflare.com/changelog/2026-04-09-relaxed-connection-limiting
- https://developers.cloudflare.com/durable-objects/reference/data-location/
- https://blog.cloudflare.com/introducing-the-cloudflare-data-localization-suite/
- https://vercel.com/docs/limits/fair-use-guidelines
- https://vercel.com/terms
- https://docs.netlify.com/manage/accounts-and-billing/billing/billing-for-credit-based-plans/credit-based-pricing-plans/
- https://www.netlify.com/changelog/2026-04-14-pricing-updates-april-2026/
- https://docs.cloud.google.com/free , https://docs.cloud.google.com/docs/starter-tier
- https://firebase.google.com/docs/app-hosting/costs
- https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- https://firebase.google.com/docs/projects/billing/spend-caps
- https://firebase.google.com/docs/auth/admin/verify-id-tokens
- https://firebase.google.com/docs/app-check/custom-resource-backend
- https://supabase.com/docs/guides/functions/pricing
- https://supabase.com/docs/guides/functions/limits
- https://supabase.com/docs/guides/platform/billing-on-supabase
- https://render.com/docs/free
- https://fly.io/pricing , https://fly.io/docs/about/pricing/
- https://docs.railway.com/pricing/plans , https://docs.railway.com/pricing/free-trial
- https://www.koyeb.com/docs/faqs/pricing
- https://www.koyeb.com/blog/koyeb-is-joining-mistral-ai-to-build-the-future-of-ai-infrastructure
- https://www.koyeb.com/blog/sustaining-free-compute-in-a-hostile-environment
- https://www.cloudflare.com/cloudflare-customer-dpa/ , https://www.cloudflare.com/trust-hub/appi/
- https://www.hetzner.com/cloud/cost-optimized/
- https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm
- https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/
- https://www.scaleway.com/en/pricing/serverless/
- https://www.scaleway.com/en/pricing/virtual-instances/

Secondary (used only where marked):
- https://toolradar.com/tools/deno-deploy/pricing
- https://northflank.com/blog/hetzner-cloud-server-price-increases
- https://www.bitdoze.com/hetzner-cloud-cost-optimized-plans/
- https://wz-it.com/en/blog/hetzner-price-increase-june-2026-cpx-ccx-alternatives/
- https://www.buildmvpfast.com/blog/fly-io-pricing-2026-ram-increase-vs-hetzner
- https://snapdeploy.dev/koyeb-alternative
- https://pcr.cloud-mercato.com/providers/scaleway/flavors/stardust1-s/pricing
- Oracle community forum threads on idle reclamation (community.oracle.com)

## Check log

Independent check, 2026-12-15. Network: only cloud.google.com and www.oracle.com could be opened. developers.cloudflare.com, firebase.google.com and docs.cloud.google.com failed DNS in WebFetch; curl through the proxy was refused (HTTP 403, host not allowed) for cloudflare.com, cf-assets.www.cloudflare.com, deno.com, netlify, koyeb, railway, render, fly.io, hetzner, scaleway, supabase and vercel. No further hosts were probed after the proxy said not to.

- Cloud Run pricing: re-opened. Free tier (180,000 vCPU-s, 360,000 GiB-s, 2M requests), "aggregated across projects by billing account", Tier 1 EU region list: all **confirmed**.
- Starter Tier: blog and terms opened. **Corrected** a misattributed quote: "a form of payment for anti-fraud purposes" belongs to the Free Trial, not Starter Tier, which needs only a Google account. **Added** limits (2 active web apps, region locked, AI Studio prototyping) and terms (business-purpose-only, 18+, processed under the Google DPA, not Google Cloud ToS).
- Oracle FAQ: opened. Card/hold/prepaid/idle-30-days/A1-deletion quotes **confirmed**, and the idle quote is now verbatim. The A1 allocation and idle-reclaim thresholds are not on these pages, so they **stay unverified**.
- Cloudflare Workers limits/pricing: still not openable. Search snippets of the official pages **re-confirm** every figure. **Added** a missed risk: Cloudflare says authentication workloads "typically use 10-20 ms", above the 10 ms Free cap. **Added** DPA status (search only).
- Firebase spend caps: page not openable. **Added** the "not hard caps" details from search snippets.
- Koyeb: **added** Koyeb's official statement that new users can only sign up for paid plans (search only, and a Koyeb post conflicts).
- Hetzner: **flagged** a price conflict (€5.49 vs €5.99 for CX23) from an official-page search snippet. (Resolved 2026-12-16: €5.99 is the IPv4-inclusive price, €5.49 + €0.50.)
- Deno, Vercel, Netlify, Supabase, Render, Fly.io, Railway, Scaleway: could not be re-opened or re-checked beyond what the author recorded. Labels left as they were; still unverified.
- No figure in the draft was found to be wrong apart from the Starter Tier quote attribution. Overall, most non-Google figures still rest on search snippets.

# P-pass: Gemini API terms, pricing, rate limits, Firebase AI Logic, Gemma (primary-document check)

Checked on 2026-12-16 by a verification subagent. Follows up `p-ai-hosting.md` items G1-G4, which could not be opened because `ai.google.dev` redirects (301) to `aistudio.google.com` and `gemma.ai`. Both hosts are now reachable and every page below was fetched directly with `curl -sL` (no retry was needed). No personal data was sent anywhere; only public pages were requested.

Notes on dates:
- `aistudio.google.com/docs/*` serves Markdown to non-browser clients and the HTML version too carries **no "last updated" date**. Only the terms page carries its own date ("Effective March 23, 2026"). For the pricing and rate-limit pages the date given is the retrieval date.
- firebase.google.com pages show "Last updated 2026-12-14 UTC."
- gemma.ai pages show "Last modified: ..." in the text and a `dateModified` in page metadata.

Status labels: **CONFIRMED** = the primary page says this. **CONTRADICTED** = the primary page says something different. **CANNOT OPEN** = not reachable or not published on a public page.

---

## 1. Gemini API Additional Terms of Service

- URL: https://aistudio.google.com/docs/terms (redirect target of https://ai.google.dev/gemini-api/terms)
- Date on page: **"Effective March 23, 2026"** (no other "last updated" date). Retrieved 2026-12-16.

### 1a. Unpaid (free) services: how content is used. **CONFIRMED**

> "Any Services that are offered free of charge like direct interactions with Google AI Studio or unpaid quota in Gemini API are unpaid Services (the "**Unpaid Services**")."

> "When you use Unpaid Services, including, for example, Google AI Studio and the unpaid quota on Gemini API, Google uses the content you submit to the Services and any generated responses to provide, improve, and develop Google products and services and machine learning technologies, including Google's enterprise features, products, and services, consistent with our Privacy Policy."

> "To help with quality and improve our products, human reviewers may read, annotate, and process your API input and output. Google takes steps to protect your privacy as part of this process. This includes disconnecting this data from your Google Account, API key, and Cloud project before reviewers see or annotate it. **Do not submit sensitive, confidential, or personal information to the Unpaid Services.**"

### 1b. EEA / Switzerland / UK exception on data use. **CONFIRMED (verbatim)**

> "If you're in the European Economic Area, Switzerland, or the United Kingdom, the terms under "How Google uses Your Data" in "Paid Services" apply to all Services, including Google AI Studio and unpaid quota in the Gemini API, even though they are offered free of charge."

The Paid Services data terms it points to:

> "When you use Paid Services, including, for example, the paid quota of the Gemini API, Google doesn't use your prompts (including associated system instructions, cached content, and files such as images, videos, or documents) or responses to improve our products, and will process your prompts and responses in accordance with the Data Processing Addendum for Products Where Google is a Data Processor."

> "For Paid Services, Google logs prompts and responses for a limited period of time, solely for detecting and preventing violations of the Prohibited Use Policy to maintain the safety and security of the Services, and any required legal or regulatory disclosures. This data may be stored transiently or cached in any country in which Google or its agents maintain facilities."

Note the wording "If **you're** in the EEA ...": it is keyed to the location of the developer/account holder ("you" = the party accepting the terms), not of end users.

### 1c. EEA end users: Paid Services only. **CONFIRMED (verbatim)** (section "Use Restrictions")

> "You may only access the Services (or make API Clients available to users) within an available region. **You may use only Paid Services when making API Clients available to users in the European Economic Area, Switzerland, or the United Kingdom.**"

"API Clients" is defined in the age clause below as "a website, application, or other service".

### 1d. What counts as Paid. **CONFIRMED**

> "Your access to Gemini API is a "Paid Service" only when accessing the API through a Cloud Project associated with an active billing account."

### 1e. Minimum age. **CONFIRMED**

> "You must be 18 years of age or older to use the APIs. You also will not use the Services as part of a website, application, or other service (collectively, "**API Clients**") that is directed towards or is likely to be accessed by individuals under the age of 18."

### 1f. Consumer use. **CONFIRMED** (new, not in earlier research)

> "Use of Google AI Studio and Gemini API is for developers building with Google AI models for professional or business purposes, not for consumer use."

### 1g. Health / medical use. **CONFIRMED** (new, not in earlier research)

> "You may not use the Services in clinical practice, to provide medical advice, or in any manner that is overseen by or requires clearance or approval from a medical device regulatory agency."

Disclaimers section:

> "**Don't rely on the Services for medical, mental health, legal, financial, or other professional advice. Any content regarding those topics is provided for informational purposes only, does not constitute medical diagnosis or treatment, and is not a substitute for advice from a qualified professional.**"

The Hardware Safety section also names "(i) healthcare" as a safety-critical setting, but only for Robotics Models; not relevant here.

### 1h. Effective date (p-ai-hosting G4). **CONFIRMED**: "Effective March 23, 2026".

---

## 2. Gemini Developer API pricing

- URL: https://aistudio.google.com/docs/pricing (redirect target of https://ai.google.dev/gemini-api/docs/pricing)
- Date: no date on page; retrieved 2026-12-16.

### 2a. Free vs Paid "improve our products". **CONFIRMED**

Plan summary at the top of the page:

> Free: "Limited access to certain models / Free input & output tokens / Google AI Studio access / Content used to improve our products"

> Paid: "Higher rate limits for production deployments / Access to Context caching / Batch API (50% cost reduction) / Access to Google's most advanced models / Content **not** used to improve our products"

Each model table ends with the row **"Used to improve our products" | Free Tier: "Yes" | Paid Tier: "No"** (both cells link to the terms page). Example, Gemini 3.8 Flash, Standard: "Used to improve our products / Yes / No". The pricing page does not mention the EEA exception; it is only in the terms (item 1b).

Also on the pricing page (added in verification): a **"Contributor" tier**: "The Gemini API Contributor Tier is invite-only and gives you 50% off Standard token rates. In exchange, Google may use your prompts and responses on participating models to improve our products." So a paid project that accepts a Contributor invite loses the "not used to improve our products" property. Do not accept such an invite for Nouri.

### 2b. Which current text models have a free tier (Standard tier, "Input price: Free of charge")

Free tier available:
- **Gemini 4 Hydrogen** (`gemini-4-hydrogen`): free; paid $1.50 in / $7.50 out per 1M tokens.
- **Gemini 3.8 Flash** (`gemini-3.8-flash`, "Our most intelligent Flash model"): free; paid "$0.75 through December 31, 2026. $1.50 starting January 1, 2027." input, "$3.75 through December 31, 2026. $7.50 starting January 1, 2027." output.
- **Gemini 3.6 Flash** (`gemini-3.6-flash`, "Our previous generation Flash model"): free.
- **Gemini 3.5 Flash-Lite** (`gemini-3.5-flash-lite`): free; paid "$0.30 (text / image / video / audio)" input, "$2.50" output. (This matches the third-party figure in engine-hosting README row E, now primary-confirmed.)
- **Gemini 3.1 Flash-Lite** (`gemini-3.1-flash-lite`): free; paid "$0.25 (text / image / video) $0.50 (audio)" input, "$1.50" output.
- Gemini 3 Flash Preview, Gemini 2.5 Flash-Lite, Gemini Embedding, Live/TTS/Transcribe models, and **Gemma 4** (free tier only: paid tier "Not available").

No free tier: Gemini 4 Carbon, Gemini 4 Neon, Gemini 4 Argon ("is not available on the Free tier"), Gemini 3.1 Pro Preview, all image models (Nano Banana), Genie 4, Gemini Omni 1.2 Flash. Batch and Flex are paid only ("Not available" in Free Tier).

---

## 3. Free-tier rate limits (RPM / RPD) for Flash and Flash-Lite. **CANNOT OPEN (not published)**

- URL: https://aistudio.google.com/docs/rate-limits (redirect target of https://ai.google.dev/gemini-api/docs/rate-limits). No date on page; retrieved 2026-12-16.
- The page no longer publishes a per-model table for the text models. It says:

> "Rate limits depend on a variety of factors (such as your usage tier) and can be viewed in Google AI Studio. As your tier and account status change over time, your rate limits will automatically update."

> "Specified rate limits are not guaranteed and actual capacity may vary."

> "Rate limits are applied per project, not per API key. Requests per day (**RPD**) quotas reset at midnight Pacific time."

> "Rate limits are more restricted for experimental and preview models."

- Tables are given only for a few special models (e.g. Gemini Transcribe 1, Free: "30" RPM, "100,000" TPM, "300" RPD). Gemini 3.8 Flash, 3.6 Flash, 3.5 Flash-Lite and 3.1 Flash-Lite appear only in the Batch enqueued-tokens tables (Tier 1-3), not with Free RPM/RPD.
- The link "View your active rate limits in AI Studio" (`aistudio.google.com/rate-limit`) redirects to a Google sign-in page. Not attempted (would need an account).
- Firebase's quota page also gives no numbers (see 4c). **Free-tier RPM/RPD for Flash/Flash-Lite remain unverified**; the only way to see them is to sign in to AI Studio with the project.

---

## 4. Firebase AI Logic with the Gemini Developer API on Spark

All pages "Last updated 2026-12-14 UTC", retrieved 2026-12-16.

### 4a. Spark uses the Developer API free tier. **CONFIRMED**

https://firebase.google.com/docs/ai-logic/pricing:

> "Using Firebase AI Logic is free-of-charge. However, the costs for your Gemini API usage and whether your Firebase project needs to be on the pay-as-you-go Blaze pricing plan depends on your chosen Gemini API provider and the features of Firebase AI Logic that you use."

> "The Gemini Developer API "free tier" lets you get started without having to provide a payment method. It gives you limited access to certain models and access to many basic features. To use this "free tier", you do not link your project to a Cloud Billing account. This means your Firebase project is on the no-cost Spark pricing plan."

> "To use these "paid tiers", you must link your project to a Cloud Billing account. This means your Firebase project is upgraded to the pay-as-you-go Blaze pricing plan." ... "After linking a Cloud Billing account, all usage of the Gemini Developer API is pay-as-you-go pricing (including any usage through the Firebase AI Logic SDKs)."

### 4b. It inherits the Gemini API terms, including Unpaid Services. **CONFIRMED**

https://firebase.google.com/docs/ai-logic/data-governance:

> "Your use of Firebase AI Logic is governed by the Google Cloud Platform Terms of Service."

> "Any usage of the Gemini Developer API is governed by its applicable terms of service. You can learn more in the Gemini API Additional Terms of Service and Additional usage policies."

> "Note: If your Firebase project is not linked to a Cloud Billing account (no-cost Spark pricing plan), then make sure to review the Gemini API Additional Terms of Service: Unpaid Services."

So Spark + AI Logic = Unpaid Services under item 1, and therefore also "not a Paid Service" for the purpose of the EEA end-user clause (1c).

### 4c. Quotas and per-user limit. **CONFIRMED**

https://firebase.google.com/docs/ai-logic/quotas:

> "When using Firebase AI Logic to access Gemini models, your project's rate limits depend on your chosen Gemini API provider."

> "Rate limits are applied at the project-level and apply to all applications and IP addresses that use that Firebase project."

> "If you're on a "paid tier" for the Gemini Developer API, then you can request a rate limit increase."

> "It's based on "Generate content requests" on a per-user per-region per-minute basis, and it's not based on model." ... "The default rate limit is 100 RPM per user. Note that you still need to consider the limits for your Gemini API provider (see above), which take precedence over the Firebase AI Logic API."

> "Currently, there isn't a way to set the rate limit for a specific user or specific group of users."

Also on the pricing page banner: "On November 2, 2026, Firebase automatically enforced App Check for Firebase AI Logic in all projects." And: "For the Gemini Developer API, starting December 1, 2026, requests to the general-use Gemini 2.5 Flash and Pro models will be automatically routed to newer models ... update to a newer model (like gemini-4-hydrogen, gemini-3.8-flash, gemini-3.5-flash-lite, or gemini-nano-banana-3)."

No Firebase AI Logic page found mentions the EEA, Switzerland or UK.

---

## 5. Gemma terms (on-device / self-hosted fallback). **CONFIRMED**

- Gemma Terms of Use: https://gemma.ai/resources/terms/ ("Last modified: April 1, 2026"; page metadata dateModified 2026-09-10).
- Gemma Prohibited Use Policy: https://gemma.ai/resources/prohibited-use/ ("Last modified: February 21, 2024"). Note: the URL inside the terms text, `gemma.ai/resources/prohibited_use_policy`, returns 404; the working page is `/resources/prohibited-use/`.
- Gemma 4 model card: https://gemma.ai/models/gemma-4/model-card/ (dateModified 2026-11-20): "License: Apache 2.0". The gemma.ai "Legal" menu lists "Gemma 4 license" as https://gemma.ai/resources/apache-2/ (Apache License 2.0 text; dateModified 2026-09-04).

Summary: Yes, Gemma can be used for an on-device or self-hosted fallback in a private app. **Gemma 4 is released under Apache 2.0**, which allows use, modification and redistribution (including bundling weights in an app) with only attribution/notice duties and no use-restriction or age clause. Earlier Gemma generations (Gemma 1-3) are under the Gemma Terms of Use, which also allow it: "You may use, reproduce, modify, Distribute, perform or display any of the Gemma Services only in accordance with the terms of this Agreement"; "Google claims no rights in Outputs you generate using Gemma"; Distribution "other than through a Hosted Service" needs a Notice file ("Gemma is provided under and subject to the Gemma Terms of Use found at gemma.ai/resources/terms"), and anyone Distributing must pass on the Section 3.2 use restrictions. Purely private self-use is not "Distribution" at all. The Gemma Prohibited Use Policy (which binds Gemma 1-3, not Apache-licensed Gemma 4) forbids "Engagement in the illegal or unlicensed practice of any vocation or profession including, but not limited to, legal, medical, accounting, or financial professional practices" and "Making automated decisions in domains that affect material or individual rights or well-being (e.g., finance, legal, employment, healthcare, housing, insurance, and social welfare)"; an informational nutrition app with human-readable suggestions is outside both, but it should not present itself as medical practice. Local inference sends no data to Google, so no data-use question arises.

---

## Verdict for 0005

**The EEA data-use condition holds.** The terms say verbatim that if "you're in the European Economic Area, Switzerland, or the United Kingdom", the Paid Services data terms "apply to all Services, including ... unpaid quota in the Gemini API". For Daniel (developer in the EEA) Google does not use prompts or responses to improve its products, processes them under the Data Processing Addendum, and keeps them only for a limited abuse-monitoring period. Firebase AI Logic on Spark is that unpaid quota (4a, 4b). The engine-hosting README quote (line 166) is correct.

**The second EEA clause is also confirmed and limits the "now" option.** "You may use only Paid Services when making API Clients available to users in the European Economic Area, Switzerland, or the United Kingdom." Spark is never a Paid Service (1d, 4a). So Option E (AI Logic + free tier on Spark) is allowed only while the app is not made available to other EEA users, i.e. Daniel using his own build. This is exactly the README's existing reading ("E is free only while Daniel is the only user"); it is now primary-confirmed rather than [S]. That reading (a developer running his own app is not "making API Clients available to users") is still our interpretation, not legal advice.

**Three clauses not in the earlier research should be added to 0005:**
1. **Medical use:** "You may not use the Services in clinical practice, to provide medical advice, or in any manner that is overseen by or requires clearance or approval from a medical device regulatory agency." Nouri's kidney, diabetes and medicine warnings must be framed as information, not medical advice, and model output must not decide anything that would need medical-device clearance. This applies to Paid Services too, so it constrains any Gemini route, not only the free tier. It fits 0003 (safety): keep safety rules in deterministic Dart code, with the LLM only phrasing and coaching.
2. **Age:** users must be 18+, and the app must not be "likely to be accessed by individuals under the age of 18". For a private adult app this is met; if published, add an 18+ gate.
3. **Consumer use:** the API "is for developers building with Google AI models for professional or business purposes, not for consumer use." This most naturally means the developer's own use of AI Studio/API (Daniel building an app), which it is. Low risk, but noted.

**Caveats added in verification (not errors, but the verdict above should be read with them):**
- The Unpaid-Services paragraph on human review and the sentence "**Do not submit sensitive, confidential, or personal information to the Unpaid Services.**" sit inside the Unpaid "How Google Uses Your Data" subsection. The EEA sentence says the Paid "How Google uses Your Data" terms "apply to all Services", which most naturally replaces that subsection for EEA developers, but the page does not say explicitly that the human-review paragraph and the "do not submit" warning stop applying. Nouri's prompts can contain health data (kidney, diabetes, medicines), which is special-category data under GDPR. Keep prompts minimal and free of identifiers either way.
- Daniel is himself a user located in the EEA. Whether a developer running his own build counts as "making API Clients available to users in the European Economic Area" is not settled by the text; the reading that it does not is ours (as the README already says), not a legal opinion.
- Avoid the invite-only Contributor tier (item 2a), which reintroduces product-improvement use.

**What this means for the "now" recommendation:** it stands, with its condition now met. Use Firebase AI Logic + Gemini Developer API free tier on Spark, for Daniel's own use only, with a current free-tier model (Gemini 3.5 Flash-Lite or 3.8 Flash; avoid 2.5 models, which are being auto-routed since 2026-12-01). Set the AI Logic per-user limit well below the 100 RPM default and keep App Check on. Before any release to other EEA users, switch to a Paid Service (Blaze + Gemini paid tier, or the README's "later" option of a small server in front of a paid EU model with a hard cap). One gap remains: **free-tier RPM/RPD for Flash/Flash-Lite are no longer published publicly** and can only be seen in AI Studio after sign-in; Daniel should check them in his project before relying on them. Gemma 4 (Apache 2.0) is a clean on-device or self-hosted fallback with no data leaving the device.

Suggested edits elsewhere (not made in this pass): in `research/engine-hosting/README.md`, change the EEA quotes (rows E, §5, lines ~34, 106, 112, 124, 165-166, 205) from [S] to [V] with the terms URL and "Effective March 23, 2026"; replace the third-party Flash-Lite price with the primary figure; add the medical-advice, age and consumer-use clauses; note that free-tier rate limits are only visible in AI Studio. In `p-ai-hosting.md`, G1-G4 are now CONFIRMED by this file.

---

## Verification (independent re-check, 2026-12-16)

Re-checked by a second subagent on 2026-12-16. Every URL cited above was fetched again with `curl -sL` through the proxy (no retries needed; all 200 except where noted). Each quoted passage was compared against the fetched text after stripping HTML/Markdown markup and normalising whitespace. No personal data was sent.

**Re-opened:**
- https://ai.google.dev/gemini-api/terms -> 301 -> https://aistudio.google.com/docs/terms (Markdown and browser HTML versions). Date "Effective March 23, 2026" in both; no other date.
- https://ai.google.dev/gemini-api/docs/pricing -> https://aistudio.google.com/docs/pricing
- https://ai.google.dev/gemini-api/docs/rate-limits -> https://aistudio.google.com/docs/rate-limits; `aistudio.google.com/rate-limit` -> Google sign-in (not attempted further).
- https://firebase.google.com/docs/ai-logic/pricing, /data-governance, /quotas ("Last updated 2026-12-14 UTC" on all three).
- https://gemma.ai/resources/terms/, /resources/prohibited-use/, /resources/prohibited_use_policy (404, as stated), /models/gemma-4/model-card/, /resources/apache-2/.

**Matched (verbatim, apart from whitespace/markup):**
- All terms quotes in 1a-1h, including both EEA sentences (1b, 1c), the Paid Services data-use and logging paragraphs, the "Paid Service only when ... active billing account" sentence, the age, consumer-use, medical-use and disclaimer text, and the Robotics-only healthcare mention.
- Pricing (2a, 2b): Free/Paid plan bullets; "Used to improve our products: Yes / No" rows; free-tier availability and paid prices for Gemini 4 Hydrogen, 3.8 Flash, 3.6 Flash, 3.5 Flash-Lite, 3.1 Flash-Lite; "not available on the Free tier" notes for 4 Carbon, 4 Neon, 4 Argon; no free tier for 3.1 Pro Preview, image models, Genie 4, Omni 1.2 Flash; Gemma 4 free-only. No EEA mention on the page.
- Rate limits (3): all four quotes; Gemini Transcribe 1 Free row 30 RPM / 100,000 TPM / 300 RPD; the Flash/Flash-Lite text models appear only in the Batch enqueued-tokens tables. Confirmed: no public free-tier RPM/RPD for them.
- Firebase (4a-4c): all quotes, the App Check banner and the 2.5-model auto-routing banner. No Firebase AI Logic page mentions the EEA, Switzerland or UK.
- Gemma (5): "Last modified" dates, dateModified metadata (terms 2026-09-10, Gemma 4 card 2026-11-20, Apache page 2026-09-04), "License: Apache 2.0" on the model card, "Gemma 4 license" -> `/resources/apache-2/` in the Legal menu, the Distribution/Notice/Section 3.2 text and both Prohibited Use Policy quotes.

**Corrected / added:**
- No quote, date, price or status label was wrong. Nothing had to be changed.
- Added to 2a: the invite-only **Contributor tier** on the pricing page, under which Google may use prompts and responses to improve products even on a paid project.
- Added caveats to the verdict: (1) the "do not submit ... personal information" warning and human-review paragraph sit in the Unpaid data-use subsection; the EEA clause most naturally replaces it but does not say so explicitly, and Nouri prompts may contain health data; (2) Daniel is himself an EEA user, so the "own use is not making API Clients available" reading remains an interpretation; (3) avoid the Contributor tier.
- Minor omissions, left as is: Gemini Decision 1/2 and Embedding also have free tiers; Gemini 3.6 Flash paid prices equal 3.8 Flash's; the Firebase quotas sentence "there isn't a way to set the rate limit for a specific user ..." carries a footnote asterisk on the page.
- Additional suggested edit elsewhere: `research/engine-hosting/README.md` line 34 puts a paraphrase in quote marks ("API Clients made available to users in the EEA ... may use only Paid Services"); replace it with the verbatim sentence from 1c. Line 165-166 quotes are verbatim.

**Verifier's verdict on the EEA clause:** Agrees with the original. The terms say verbatim that for anyone "in the European Economic Area, Switzerland, or the United Kingdom" the Paid Services data terms (no use to improve products; DPA processing; limited abuse-monitoring logs) "apply to all Services, including ... unpaid quota in the Gemini API". Firebase AI Logic on Spark is that unpaid quota. The condition for the "now" recommendation is therefore met, for the developer's own use only; the separate clause "You may use only Paid Services when making API Clients available to users in the EEA, Switzerland, or the United Kingdom" means any release to other EEA users needs a paid tier.

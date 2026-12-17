# Anthropic API terms for Nouri: primary-source check

Research date: 2026-12-16. Author: research subagent ("Anthropic terms" step).

**Scope.** Nouri is a private nutrition web app for one Romanian family (EU). It calls the Claude API through a small Cloudflare Worker that holds the API key. The model only parses meal descriptions into structured data and words short replies. A deterministic rule engine owns every number, red flag and medical rule. Users give a separate consent before their messages go to the model. Users can be 16 or 17.

**Legend.** **[V]** = I opened the official page on 2026-12-16 and the quote is from it. **[S]** = secondary: seen only in a search-result summary, page not opened. Quotes are exact but shortened.

**Network notes.** All Anthropic pages and `developers.cloudflare.com` loaded. `workers.cloudflare.com` (the Workers plans page) did not load: this session's network does not allow that host. So the "no card needed" point for Cloudflare is secondary only. I could not open the official EU-US Data Privacy Framework list.

---

## 1. Usage Policy (AUP): healthcare and high-risk use

Source: Usage Policy, https://www.anthropic.com/legal/aup. Page says "Effective Dec 8, 2026" [V]. This is a new version, so older summaries may be out of date.

**What "high-risk" means.** The rules apply to anyone who uses Claude "to make a High-risk AI Recommendation" [V]. The medical area is defined as [V]:

> "Medical — diagnosing a condition; recommending, starting, stopping, or adjusting a treatment or medication, including dose; interpreting an individual's symptoms or test results to triage, provide a diagnosis, advise on treatment risks or side effects, or create a treatment plan. This includes assessing, diagnosing, or treating a mental health condition."

A separate "Healthcare access" area covers "setting triage or waitlist priority; determining eligibility for, denying, or discontinuing a treatment, service, or care program" [V].

**What an integrator must do for high-risk use.** Two controls [V]:

- Qualified human-in-the-loop: "A qualified person must meaningfully review a High-risk AI Recommendation, with the authority to change or modify it, before it is delivered as advice to an individual who might rely on it". A qualified person has "the training or experience to evaluate the output in that field, and who holds a license where applicable law requires one".
- Disclosure: the person "must be clearly told that AI was used to produce it. Users do not need to identify Anthropic, Claude, or the model used."

**Exclusions that matter for Nouri.** The requirements "do not apply to" [V]:

- "General information or educational content, including explaining ... how a condition or treatment works ... without applying it to the individual's circumstances."
- "Wellness content, such as education on sleep, stress, nutrition, or exercise."
- "Carrying out a decision a person has already made, or applying a fixed rule, formula, or algorithm where the model exercises no judgment about the individual."
- "Internal drafting, research, summarization, or analysis that is not the ultimate High-risk AI Recommendation delivered."

**Rules that apply to every chatbot, high-risk or not** [V]:

- "All consumer-facing chatbots or AI agents that communicate directly with external users must disclose to users that they are interacting with AI rather than a human. This disclosure must be provided at a minimum at the beginning of each chat session or in the product interface."
- Universal standard: do not "Create or disseminate false or misleading information related to medical, health, or science issues."
- Universal standard: do not "Misuse, collect, solicit, or gain access without permission to private information such as ... health data".

**Does Nouri fall under high-risk?** Not as designed, in my reading. Parsing a meal into data and wording a short reply is not diagnosis, treatment or dosing. Nutrition education is named as an exclusion. Red flags come from a fixed rule engine, which matches the "fixed rule ... no judgment" exclusion. It would become high-risk if the **model** started to interpret symptoms or lab values, triage ("see a doctor now"), or adjust a diet for a named disease or medication. This is my interpretation, not an Anthropic statement.

Also from the Commercial Terms, section D.3 [V]: the customer "must notify its Users, that factual assertions in Outputs should not be relied upon without independently checking their accuracy".

## 2. Minors (users aged 16–17)

**AUP** [V]: "We define a minor or child to be any individual under the age of 18 years old, regardless of jurisdiction." And: "Products serving minors, including organizations providing minors with the ability to directly interact with products that incorporate our API(s), must comply with the additional guidelines outlined in our Support article and all applicable laws."

**The support article** ("Guidelines for Organizations Serving Minors", https://support.claude.com/en/articles/9307344-responsible-use-of-anthropic-s-models-guidelines-for-organizations-serving-minors) [V]. It says organizations "should implement" safety features. "These safety measures may include, but are not limited to":

- "Age verification systems to ensure only intended users can access the product"
- "Content moderation and filtering to block inappropriate or harmful content"
- "Monitoring and reporting mechanisms to identify and address potential issues"
- "Educational resources and guidance for minors on safe and responsible use of the product"

It also says [V]:

- Anthropic "may provide a child-safety system prompt, which organizations serving minors should implement".
- "It is the responsibility of organizations to comply with all applicable child safety and data privacy regulations ... Compliance with these regulations should be clearly stated on the organization's website or similar public-facing documentation."
- "Organizations must disclose to their users that they are interacting with an AI system rather than a human."
- "Anthropic will periodically audit organizations for compliance with these safeguards. If your organization has a high violation rate and has not implemented these safety recommendations, we may ask you to implement them. Failure to implement ... may lead to the suspension or termination of your account."

The AUP also links "Child Safety Guidance for Developers" (https://support.claude.com/en/articles/15591275-child-safety-guidance-for-developers). I did not open it.

**Consumer Terms age rule** (https://www.anthropic.com/legal/consumer-terms, effective Oct 8, 2025) [V]: "You must be at least 18 years old". These terms cover Claude.ai, not API keys: "Our Commercial Terms of Service govern your use of any Anthropic API key, the Anthropic Console". So the 18+ rule binds the person who holds a Claude.ai account. It does not directly bind end users of an API product.

**Conclusion.** I found no ban on 16–17-year-olds using an API product. It is allowed if Nouri follows the minors guidelines and the law. The Commercial Terms state no age for the account holder. I found none. An adult in the family should hold the Console account.

## 3. Data: training, retention, DPA, transfers, EU residency

**Training.**
- Commercial Terms, section B [V]: "Anthropic may not train models on Customer Content from Services." Inputs include "submissions to the Services by Customer or its Users".
- Privacy Center, "Is my data used for model training?" (updated Aug 18, 2026) [V]: "By default, we will not use your inputs or outputs from our commercial products (e.g. ... Anthropic API ...) to train our models." Exception: if you "report feedback or bugs" or "otherwise choose to allow us".

**Default retention** (Privacy Center, "How long do you store my organization's data?", dated July 1, 2026) [V]:
- "For Anthropic API users, we automatically delete inputs and outputs on our backend within 30 days of receipt or generation". Exceptions: longer-retention services such as the Files API, a separate agreement such as zero data retention, Usage Policy enforcement, and the law.
- "We retain inputs and outputs for up to 2 years and trust and safety classification scores for up to 7 years if your chat is flagged by our automated trust and safety systems as violating our Usage Policy."

**Zero data retention (ZDR).** It is not self-serve. "subject to Anthropic's approval"; "reach out to our Sales Team"; "reviewed and applied on a per-organization basis" [V]. Even with ZDR, "Anthropic still retains User Safety classifier results" [V]. Source: Privacy Center article 8956058 (dated Oct 15, 2026).

**Covered models.** "Prompts submitted to, and outputs generated by, covered models are retained for 30 days" [V]. This covers "Mythos-class models and future models with similar capabilities", in force since June 9, 2026. It changes things only for ZDR organizations. Source: Privacy Center article 15425996. It does not matter for Nouri if Nouri uses Haiku or Sonnet.

**DPA.**
- Commercial Terms, section C [V]: "Data submitted through the Services will be processed in accordance with the Anthropic Data Processing Addendum ("DPA"), which is incorporated into these Terms by reference." You sign nothing extra.
- DPA (https://www.anthropic.com/legal/data-processing-addendum, effective Feb 24, 2025) [V]: it "is incorporated into and forms part of the Anthropic Commercial Terms of Service".
- Contracting party, Commercial Terms [V]: "Anthropic" means "Anthropic Ireland, Limited if Customer resides in the European Economic Area". A Romanian customer contracts with the Irish entity.
- Roles, Privacy Center article 9267385 [V]: under the Commercial Terms, the customer is the "Controller" and "Anthropic acts as a 'Processor'". The article's example is Claude for Work. It says it is about commercial products including the API.

**Transfer mechanism.**
- DPA section I.1 [V]: "the terms of the SCCs Module Two (controller to processor) and/or Module Three (processor to processor) ... are hereby incorporated by reference and will be deemed to have been executed by the parties." Governing law is Ireland (Clause 17), and so is the forum (Clause 18) [V].
- DPA I.4 [V]: Anthropic will provide information "reasonably necessary for Customer to complete a transfer impact assessment".
- EU-US Data Privacy Framework: the DPA and Commercial Terms do not mention it (I searched both pages). Search results disagree on whether Anthropic is DPF-certified [S]. Rely on the SCCs.

**Special categories.** DPA Schedule 1, B.3 [V]: "Special categories of personal data (if applicable): None." The standard DPA does not describe processing Art. 9 data (health data).

**EU data residency / `inference_geo`.** Source: https://platform.claude.com/docs/en/manage-claude/data-residency [V].
- "Only `"us"` and `"global"` are available." There is **no `"eu"` value**.
- `"global"`: "Default. Inference may run in any available geography". `"us"`: "Inference runs only in US-based infrastructure."
- Workspace geo (data at rest): "Currently, `"us"` is the only available workspace geo."
- Price: "US-only inference (`inference_geo: "us"`) is priced at 1.1x the standard rate" on Claude 4.6 and later. "Global routing (`inference_geo: "global"`): Standard pricing applies." `inference_geo` works only on "Claude 4.6 and later models".
- So the first-party API has no EU processing or EU storage option. The data leaves the EU under the SCCs.

## 4. Spending limits and new-account tiers

Source: https://platform.claude.com/docs/en/api/rate-limits [V]. Tier names have changed. They are now Start, Build, Scale and Custom, not "Tier 1–4".

- Tier caps: "Start | $500 USD", "Build | $1,000 USD", "Scale | $200,000 USD" per month. "New organizations and organizations with limited usage history may start in the Evaluation tier, with limits below the standard limits".
- The tier cap is hard: "Once you reach your tier's spend cap, API usage pauses until 00:00 UTC on the first day of the next month". Requests then return HTTP 429 with `enforced_spend_limit_reached`.
- Your own lower limit: go to Spend limits (`platform.claude.com/spending/spend-limits`). Next to "Monthly spend limit", click "Adjust limit" or "Set limit". "Your spend limit cannot exceed your current tier's cap."
- Your own limit is also hard: "When usage reaches a spend limit you set, requests return HTTP 400 with error type `invalid_request_error`".
- Per-workspace limits: "you can set custom spend and rate limits for each workspace". Caveat: "A spend limit on the default workspace might not count or stop some usage in that workspace", such as the Console playground. The organization limit still covers that usage.

Prepaid credits are a second hard stop.
- Pricing page FAQ (https://platform.claude.com/docs/en/about-claude/pricing) [V]: "The Claude API has no free tier or self-serve trial, and new accounts don't include free credits." "The minimum purchase is $5 USD."
- Support article 8977456 [V]: "If you run out of credits, you can no longer call the API or use the playground until you add more." Auto-reload is optional. Credits "expire one year after purchase" and are "non-refundable" [S, search summary of the same article].
- Prices on the same pricing page [V]: Haiku 5.5 is "$0.10 / MTok" input and "$0.50 / MTok" output for prompts up to 100,000 tokens. Sonnet 5.5 is "$2 / MTok" input and "$10 / MTok" output.

## 5. Cloudflare Workers free plan

Sources: developers.cloudflare.com, opened 2026-12-16 [V] unless marked.

- **Requests:** "Accounts on the Workers Free plan have a daily request limit of 100,000 requests, resetting at midnight UTC. When a Worker exceeds this limit, Cloudflare returns Error 1027." (workers/platform/limits)
- **CPU time:** "CPU time per HTTP request | 10 ms" on Free. Waiting on network I/O does not count as CPU time. There is "no hard limit on duration for HTTP-triggered Workers" while the client stays connected.
- **Outbound fetch:** this is allowed. "A subrequest is any request a Worker makes using the Fetch API". The fetch docs discuss "`fetch()` requests to external APIs". Limit: "Subrequests per invocation | 50" on Free. Up to six connections can wait for headers at once.
- **Secrets:** "Secrets are a type of binding that allow you to attach encrypted text values to your Worker. Secrets are used for storing sensitive information like API keys". Command: `npx wrangler secret put <KEY>`. It "creates a new version of the Worker and deploys it immediately". A dashboard value "will be hidden in Wrangler and the dashboard". The limit is 64 variables (secrets plus text) per Worker on Free. (workers/configuration/secrets; workers/platform/limits)
- **KV free tier:** "Reads | 100,000 reads per day"; "Writes to different keys | 1,000 writes per day"; "Writes to same key | 1 per second"; "Storage/account | 1 GB". If you exceed a limit, "further operations of that type will fail with an error". (kv/platform/limits; workers/platform/pricing)
- **Durable Objects (SQLite):** these are on the free plan. "Durable Objects are available both on Workers Free and Workers Paid plans. Workers Free plan: Only Durable Objects with SQLite storage backend are available." Free limits: "Requests | 100,000 / day", "Rows reads | 5 million / day", "Rows written | 100,000 / day", "SQL Stored data | 5 GB (total)". The per-object limit on Free is 1 GB. "Daily free limits reset at 00:00 UTC." (durable-objects/platform/pricing; durable-objects/platform/limits)
- **Card:** the pricing docs say "By default, users have access to the Workers Free plan". The Paid plan has "a minimum charge of $5 USD per month". The Workers landing page says the free tier needs "No credit card" [S]. I could not open workers.cloudflare.com from this session.

## 6. Which terms apply; health and sensitive data

- **Commercial Terms apply.** "They govern Customer's use of Anthropic API keys" and "Services under these Terms are not for consumer use. Our consumer offerings (e.g., Claude.ai) are governed by our Consumer Terms of Service instead." (https://www.anthropic.com/legal/commercial-terms, effective Jun 17, 2025) [V]. They allow use "to power products and services Customer makes available to its own customers and end users ("Users")" [V].
- The Commercial Terms bring in the Usage Policy, the Supported Regions Policy and the Service Specific Terms "by reference" [V].
- Compliance, D.1 [V]: "Each party will comply with all laws applicable ... including any applicable data privacy laws."
- **Health and special-category data.** The Commercial Terms have **no clause** on health data, GDPR Art. 9 or "sensitive data". I searched the page. Related text I did find:
  - DPA Schedule 1: "Special categories of personal data (if applicable): None." [V]
  - AUP: health data must not be collected "without permission" [V].
  - A HIPAA BAA exists for US "HIPAA-ready services" (ZDR article) [V]. HIPAA is US law and is not relevant to a Romanian app.

---

## What this means for Nouri

1. **Keep the model out of medical judgment.** The model may parse meals and word replies. It must not produce red flags, triage, symptom or lab interpretation, or diet changes for a named disease or medication. The rule engine does those, as planned. Then the "wellness" and "fixed rule" exclusions apply, and no qualified human reviewer is needed. Write this boundary into the decision record and the system prompt.
2. **Disclose AI.** Show "you are talking to an AI" in the interface or at the start of each chat. Do this even though Nouri is not high-risk. It is required for consumer chatbots and for products serving minors.
3. **Add an accuracy notice.** Commercial Terms D.3 requires telling users not to rely on factual assertions without checking. Put one line in the consent screen and the help text.
4. **Minors (16–17).** This is allowed. Follow the support article:
   - an age gate (the family setting makes this easy);
   - content limits through the system prompt and output checks;
   - a way to report problems;
   - short guidance for teen users;
   - Anthropic's child-safety system prompt if one is offered;
   - a public or in-app statement that Nouri complies with child-safety and privacy law.
   
   Check GDPR Art. 8 and Romanian rules on a minor's own consent separately. That is outside this file.
5. **Account holder.** An adult family member opens the Claude Console organization. That person is the "Customer", the GDPR controller, and party to the Commercial Terms, DPA and SCCs. The contract is with Anthropic Ireland.
6. **Health data is the weak point.** The DPA lists special categories as "None". Inference is US or global only, never EU. So minimize what is sent:
   - meal text only;
   - no names, no diagnoses, no medications, no weights or lab values unless needed;
   - strip identifiers in the Worker;
   - keep the separate explicit consent.
   
   A lawyer should decide whether meal text from a family member is Art. 9 data and whether the standard DPA is enough. The household exemption may also apply to a private family app. I did not check either question.
7. **Retention.** Tell users in the consent text that Anthropic deletes API inputs and outputs within 30 days. Flagged content can be kept for up to 2 years. Nothing is used for training. Do not click thumbs-up or thumbs-down feedback in the Console with real user data: feedback is kept 5 years and can be used for training. ZDR is not available to a small private account without Sales approval. Do not plan on it.
8. **Residency setting.** Leave `inference_geo` at `"global"`, which is standard price. `"us"` costs 1.1x and adds no EU benefit. Do not wait for an `"eu"` option. None exists today.
9. **Cost control (three hard stops):**
   - Buy small prepaid credits (minimum $5) and leave auto-reload off.
   - Set an organization monthly spend limit, for example $5–10.
   - Create a dedicated, non-default workspace for Nouri's API key and give it its own spend limit. The default workspace limit may miss some usage.
   
   Also add a per-user daily request cap in the Worker. Handle both the HTTP 400 (your own limit) and the HTTP 429 `enforced_spend_limit_reached` (tier cap) by falling back to rule-engine-only replies.
10. **Cloudflare free plan is enough.** Use it for one family. The limits are 100k requests per day, 10 ms CPU (the Anthropic call is I/O and does not count), and 50 subrequests per request. Keep the key in `wrangler secret put ANTHROPIC_API_KEY`. Store per-user counters in a SQLite Durable Object (100k rows written per day) rather than KV. KV allows only 1,000 writes per day and 1 write per second to the same key.

## Sources (all opened 2026-12-16 unless marked [S])

- Anthropic Usage Policy (effective Dec 8, 2026): https://www.anthropic.com/legal/aup
- Guidelines for Organizations Serving Minors (updated Mar 16, 2026): https://support.claude.com/en/articles/9307344-responsible-use-of-anthropic-s-models-guidelines-for-organizations-serving-minors
- Commercial Terms of Service (effective Jun 17, 2025): https://www.anthropic.com/legal/commercial-terms
- Consumer Terms of Service (effective Oct 8, 2025): https://www.anthropic.com/legal/consumer-terms
- Data Processing Addendum (effective Feb 24, 2025): https://www.anthropic.com/legal/data-processing-addendum
- Privacy Policy (consumer; transfer section only): https://www.anthropic.com/legal/privacy
- Privacy Center, retention for commercial/API (Jul 1, 2026): https://privacy.claude.com/en/articles/7996866
- Privacy Center, training (Aug 18, 2026): https://privacy.anthropic.com/en/articles/7996868-is-my-data-used-for-model-training
- Privacy Center, ZDR (Oct 15, 2026): https://privacy.anthropic.com/en/articles/8956058-i-have-a-zero-retention-agreement-with-anthropic-what-products-does-it-apply-to
- Privacy Center, covered models: https://privacy.claude.com/en/articles/15425996-data-retention-practices-for-covered-models
- Privacy Center, processor or controller (Oct 30, 2026): https://privacy.claude.com/en/articles/9267385-does-anthropic-act-as-a-data-processor-or-controller
- Data residency docs: https://platform.claude.com/docs/en/manage-claude/data-residency
- Rate limits and spend limits docs: https://platform.claude.com/docs/en/api/rate-limits
- Pricing docs: https://platform.claude.com/docs/en/about-claude/pricing
- Billing support article: https://support.claude.com/en/articles/8977456
- Cloudflare Workers limits (dateModified 2026-12-15): https://developers.cloudflare.com/workers/platform/limits/
- Cloudflare Workers pricing: https://developers.cloudflare.com/workers/platform/pricing/
- Cloudflare secrets: https://developers.cloudflare.com/workers/configuration/secrets/
- Cloudflare fetch API: https://developers.cloudflare.com/workers/runtime-apis/fetch/
- Cloudflare KV limits (dateModified 2026-10-30): https://developers.cloudflare.com/kv/platform/limits/
- Cloudflare Durable Objects pricing: https://developers.cloudflare.com/durable-objects/platform/pricing/
- Cloudflare Durable Objects limits: https://developers.cloudflare.com/durable-objects/platform/limits/
- [S] Workers "No credit card" claim (page did not load in this session): https://workers.cloudflare.com/plans
- [S] DPF status, conflicting search results (not verified): https://www.heuking.de/en/news-events/newsletter-articles/detail/anthropic-claude-in-the-enterprise-data-protection-and-compliance-requirements-for-the-use-of-generative-ai.html

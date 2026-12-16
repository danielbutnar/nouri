# 03 - Open-weight models on our own server

Research date: 2026-12-15. Author: research subagent (workflow step "open-weight self-host").

**Read this first: limits on what I could check.** This session's network did **not** resolve `ai.google.dev` or `mistral.ai` when I tried to open them. The session rules then told me to stop trying new hosts, so I did not open Hugging Face, Oracle, Hetzner or Meta pages either. **Every fact below comes from web-search result summaries.** Those summaries name official URLs, but I did not open the pages myself. Under the task's integrity rule, nothing here counts as verified. The "quotes" are the wording the search summaries attributed to the official pages, so they are second-hand. To finish this file, allow these hosts and re-run: `ai.google.dev`, `opensource.googleblog.com`, `mistral.ai`, `docs.mistral.ai`, `huggingface.co`, `docs.oracle.com`, `blogs.oracle.com`, `docs.hetzner.com`, `www.hetzner.com`, `developer.meta.com`, `www.llama.com`.

Legend: **[S]** = from a search-result summary that cites the URL shown. I did not open the page. **[E]** = my own estimate or arithmetic. It is not a measurement. No item is marked [V] (verified), because I could not open any page.

---

## 1. Comparison table

"Option" here means a model family to run on a server we control, plus the two cheap server choices the task asked about. Licence and fit facts are per model; hosting facts are per server.

| Option | Free tier limits | Paid price | EU region / data residency | Trains on data? (free vs paid) | DPA / GDPR terms | Needs card / billing? | Flutter/Dart fit | Firebase Auth token verification | Risks |
|---|---|---|---|---|---|---|---|---|---|
| **Gemma 4** (Google): E2B, E4B, 26B A4B (MoE), 31B; "12B Unified" listed June 2026 [S] | Weights are free to download | n/a (you pay for the server) | Wherever our server is | **No.** Runs on our server, so no data goes to Google [E] | We are the only processor (plus the hosting company) [E] | No for the weights | Through our server (OpenAI-compatible HTTP from llama.cpp / vLLM / Ollama) | Our server verifies tokens (see section 4) | **Licence: Apache 2.0 from Gemma 4** [S]. Earlier Gemma used custom terms with use restrictions [S]. Native tool calling [S]. "35+ languages out of the box, pre-trained on 140+" [S]; Romanian not confirmed by name |
| **Qwen 3.5 small** (Alibaba): 0.8B, 2B, 4B, 9B; newer Qwen 3.6 / 3.8 mid-size | Free weights | n/a | Our server | No [E] | Ours [E] | No | Same as above | Same | **Apache 2.0** for the small models and Qwen3.8-27B [S]. The big Qwen3.8-Max has a custom licence [S]. "201 languages and dialects" [S]. Qwen3.5-9B BFCL-V4 66.1 (function calling), per a news article, not an official page [S] |
| **Ministral 3** (Mistral, EU company): 3B, 8B, 14B | Free weights | n/a | Our server | No [E] | Ours [E] | No | Same | Same | **Apache 2.0**, all 9 variants [S]. Released 2 Dec 2025, so it is a year old now. Image input. Mistral is French, which helps an "EU" story but does not change the self-host privacy picture |
| **Llama 4** (Meta) | Free weights | n/a | Our server | No [E] | Ours [E] | No | Same | Same | **Avoid.** The Llama 4 Acceptable Use Policy withholds the licence for *multimodal* Llama 4 models from "an individual domiciled in, or a company with a principal place of business in, the European Union" [S]. Daniel lives in Romania. Llama 4 models are also too large for cheap hardware [E] |
| **Server: Oracle Cloud Always Free, Ampere A1 (ARM)** | Officially "the first 3,000 OCPU hours and 18,000 GB hours per month" = 4 OCPU / 24 GB around the clock [S]. **A July 2026 InfoQ report says this was halved to 1,500 OCPU h / 9,000 GB h** (= 2 OCPU / 12 GB). Community posts mention a cap change on 18 Aug 2026 [S]; another report gives 15 June 2026 as the effective date, and users report existing larger A1 instances were stopped after 18 Aug 2026 [S]. Oracle's public price-list API was still reported showing 3,000 OCPU h / 18,000 GB h at $0 [S]. **Not confirmed (checker, 2026-12-15: docs.oracle.com still blocked). Plan on 2 OCPU / 12 GB.** | Pay-as-you-go above Always Free (not checked) | Oracle has EU regions (Frankfurt, Amsterdam, etc.) [not checked] | No (we run the model) | Oracle's cloud DPA (not opened) | **Yes. Sign-up needs a card** for identity checks [not checked in this session] | Server runs any language. Dart server possible (dart_frog / shelf) | Our code | **Too slow for chat** (section 3). Idle instances "may be reclaimed" if, over 7 days, 95th-percentile CPU < 20% [S]; one version of the Oracle page also lists network < 20% and, for A1 only, memory < 20% [S]. Free limits may have been halved in 2026 |
| **Server: Hetzner Cloud CAX (ARM) / CX** | None | CAX41 (16 vCPU / 32 GB ARM) about **€40.99/month net** after the 15 June 2026 increase, per Northflank's summary of Hetzner's table [S]. Hetzner's own price-adjustment table reportedly shows CAX41 "0.0657 / 40.99" new vs "0.0505 / 31.49" before, for new orders and rescales from 15 June 2026; existing servers keep the old price [S]. Hetzner raised prices at least twice in 2026 (April and June); one trade site says three times [S] | Germany and Finland [S] | No (we run the model) | Hetzner DPA (German company; not opened) | Yes, paid account | Same | Our code | CPU only, slow. Reports of CX/CAX plans being "not available" to order in Sep-Oct 2026; one site (checked 20 Oct 2026) saw a disabled Create button for CAX41 [S, conflicting] |
| **Server: Hetzner GPU (GEX45, RTX PRO 4000 Blackwell SFF 24 GB)** | None | **€214/month + €209 one-time setup**, excl. VAT [V, hetzner.com/gpu, 2026-12-16]. GEX44 is no longer offered (its page redirects to GEX45) | HEL1 (Helsinki, Finland) per product page [V] | No | Hetzner DPA (not opened) | Yes | Same | Our code | Fixed cost even with zero users. Dedicated server: we do all patching, backups and uptime ourselves |
| *(Related, not self-host)* **Hetzner Inference API** (launched 1 Dec 2026) | A free experiment ran from Aug 2026 (blog of 17 Aug 2026 [V]); end date 8 Dec 2026 [S] | Per token. GLM 5.3 Flash €0.10 in / €0.025 cached in / €0.40 out per 1M tokens, excl. VAT [V, hetzner.com/ai/inference-api, 2026-12-16]. Standard GLM 5.3 reported at €0.63 in / €2.52 out [S]. The "from €0.01/1M" headline seen elsewhere appears to be the BGE M3 embedding model. No free trial [V] | Germany / EU [S] | Hetzner pages reportedly say prompts and responses are not stored and "do not use them to train or improve models"; parts of prompts briefly held in RAM for prompt caching [V] | Hetzner (DPA not opened) | Yes. **Spending limit €1-€20,000/month, default €10** [V] | OpenAI-compatible HTTP from our server | Our server | New product; "no SLA" not found on the official pages (unverified). Models [V, docs.hetzner.com/ai/inference-api/models/models-and-licences, 2026-11-11]: GLM 5.3, GLM 5.3 Flash (MIT), Qwen4 35B (Apache 2.0; €0.055 in / €0.33 out), Bienenelfe 1 (German/English; Apache 2.0), BGE M3. Kolibri 1 was in the launch list only. Rate limit 100 requests/min per token per model; the consumption cap can be slightly exceeded by in-flight requests. This belongs in file 02, but it is the closest "open weights, EU, someone else runs the GPU" option, so I note it here |

---

## 2. Short answer for Daniel

1. **Licences are no longer the problem.** In late 2026, the good small multilingual models with tool calling are all **Apache 2.0**: Gemma 4, Qwen 3.5 small models, and Ministral 3 [S]. Apache 2.0 allows commercial use and has no EU exclusion. **Do not use Llama 4.** Its policy excludes EU residents from the multimodal models [S].
2. **Free hardware is not good enough for chat.** On Oracle's free 4 ARM cores, a 4B model probably writes about **3-6 tokens/s**. Reading a 1,500-token prompt (system prompt plus tool definitions) probably takes **tens of seconds** before the first word appears. Tool calling needs about 2 model calls per message, so one message could take **1-2 minutes** [E]. This is unmeasured, and Oracle may have halved the free allowance in 2026 [S], which would make it worse.
3. **Fast self-hosting costs real money, and the cost is fixed.** A usable GPU server at Hetzner (GEX45; GEX44 is withdrawn) costs **€214/month plus €209 setup** [V, 2026-12-16], even with one user. A CPU server big enough for a 4-9B model (CAX41) costs about **€41.49/month** incl. IPv4 [V], was shown "not available" on 2026-12-16, and is still slow [E].
4. **Quality is lower than hosted APIs, mainly in Romanian.** Small open models (4-14B) are clearly weaker than hosted frontier and "mini" models at Romanian fluency and at reliable tool calls. There is no current public Romanian leaderboard for these 2026 models (section 5).
5. **The privacy benefit is real but small for this design.** Self-hosting removes the model company as a processor. The hosting company (Oracle or Hetzner) is still a processor, and we take on all the security work ourselves. A hosted API with an EU region, a DPA and no training gets most of the same benefit (see file 02).
6. **Recommendation from this file alone:** self-hosting fits **local development and experiments** (free, on Daniel's laptop with Ollama or llama.cpp), and maybe a **later stage with many users** where a GPU server's fixed cost is cheaper than paying per token. It is **not** the best production path for "Daniel alone" or 100 users.

---

## 3. Can cheap servers run a small model at usable speed?

### Evidence found (all [S], none on the exact free shape)
- **Oracle / Ampere, Llama 2 7B Q4_K_M, A1 Flex with 64 OCPU / 512 GB:** "33 TPS at batch size 1". At batch 16 the total is 119 TPS, but only 7.5 TPS per user. Source: Oracle AI & Data Science blog, "democratizing generative AI with CPU-based inference" (https://blogs.oracle.com/ai-and-datascience/post/democratizing-generative-ai-with-cpu-based-inference).
- **Oracle, Llama 3 8B on A1:** 30 TPS at concurrency 1, 115 at 16. The OCPU count was not given in the summary. Ampere says Llama 3 8B "is on par to that of Llama 2 7B on Ampere A1" (https://blogs.oracle.com/ai-and-datascience/post/introducing-meta-llama-3-on-oci-ampere-a1, https://amperecomputing.com/blogs/llama3-on-Ampere-based-OCI-A1).
- **Oracle, Phi-3-mini (3.8B), 40 OCPU:** 39.77 TPS, and "performance expected to scale linearly with the number of cores" (https://blogs.oracle.com/ai-and-datascience/post/smaller-llama-llm-models-cost-efficient-ampere-cpus).
- **Hostinger CPU-only benchmark:** Qwen3.5-2B (Q8) at 18.8 tokens/s. The CPU model was not in the summary (https://www.hostinger.com/blog/slm-cpu-benchmark/).
- **Gemma 4 E4B on Raspberry Pi 5 (8 GB):** about 3-5 tokens/s once swapping. One anecdotal blog post (https://dev.to/alanwest/gemma-4-runs-on-a-raspberry-pi-i-tested-it-56c5).
- **Gemma 4 memory (official model card, per summary):** E4B weights about 4.5 GB at 4-bit, 8.9 GB at 8-bit. 26B A4B about 14.4 GB at 4-bit, because "all 26 billion parameters must be loaded into memory". The figures exclude the KV cache (context) (https://ai.google.dev/gemma/docs/core/model_card_4).
- No published llama.cpp benchmark exists for Hetzner CAX [S].

### Estimates [E]
Ampere's own claim is roughly linear scaling with cores. Scaling the 64-OCPU 7B result (33 TPS) and the 40-OCPU Phi-3 result (~40 TPS) down to 4 OCPU gives:

| Setup | Model | Output speed (est.) | Time to read a 1,500-token prompt (est.) | One message, 2 model calls (est.) |
|---|---|---|---|---|
| Oracle Always Free, 4 OCPU / 24 GB | 4B Q4 (Gemma 4 E4B, Qwen3.5-4B, Ministral 3B) | ~3-6 tok/s | ~20-60 s | ~1-2 min |
| Oracle, if cut to 2 OCPU / 12 GB | 4B Q4 | ~2-3 tok/s | ~40-120 s | ~2-4 min |
| Oracle 4 OCPU | 8-9B Q4 | ~2-3 tok/s | ~1-2 min | 3+ min |
| Hetzner CAX41 (16 ARM vCPU / 32 GB, ~€41/mo) | 4B Q4 | ~10-15 tok/s | ~5-15 s | ~20-40 s |
| Hetzner GEX45 (GPU, 24 GB; replaces GEX44) | 4-14B Q4/Q8 | ~40-100+ tok/s per user | < 1 s | a few seconds |

Linear scaling down to 4 cores is optimistic. Memory bandwidth, not core count, often limits token generation [E]. Prompt reading (prefill) on CPU matters a lot here, because our prompts carry a system prompt and tool schemas on every call. Prompt caching in llama.cpp can reuse a fixed prefix for a single user, which helps Daniel alone, but not many users at once [E].

**Verdict:** The Oracle free server could run a background, non-interactive job, such as drafting the daily check-in at night. It is not fit for live chat. It also cannot serve several users at once [E]. Before relying on any of these numbers, run `llama-bench` with the actual model on the actual server.

### Capacity at 100 and 1,000 users [E]
Assumption (same as file 02): 10 messages per user per day, 2 model calls each, ~1,500 input + 300 output tokens.
- 100 users: 2,000 calls/day. Spread over ~14 waking hours, about 2.4 calls/minute on average, with peaks several times higher. One CPU server falls behind at peaks. One GPU server copes easily.
- 1,000 users: 20,000 calls/day, about 24 calls/minute on average. That needs a GPU server with batching (vLLM or SGLang). One GEX45 is probably enough for a 4-9B model. Peak testing is needed.

---

## 4. Cost and maintenance

### Monthly cost (excl. VAT; prices from search summaries [S], capacity from [E])
| Scenario | Free path | Cheapest usable self-host | Note |
|---|---|---|---|
| (a) Daniel alone, ~30 msg/day | **€0**: Oracle Always Free (slow, 1-2 min per message) or Daniel's own laptop/PC (only works while it is on) | Hetzner CAX41 ~€41/month (still ~20-40 s per message) or GEX44 €184-232/month | For comparison, file 02 estimates a small hosted model at **under $1/month** for this volume |
| (b) 100 users | Not realistic on Oracle free | GEX45 €214/month + €209 one-time setup [V] | Hosted small model: about $10-20/month (file 02) |
| (b) 1,000 users | Not realistic | 1 GEX45 (maybe 2 for redundancy): €214-428/month | Hosted small model: about $100-200/month (file 02). Self-host only wins at higher volume or with larger models |

The price-increase trend matters: Hetzner raised prices twice in 2026, partly blamed on memory costs [S]. GPU rental is a fixed cost that keeps running if usage drops.

### Maintenance we would own [E]
- OS updates, security patches, firewall, TLS certificates, monitoring, backups of config.
- Model server (llama.cpp `llama-server`, Ollama or vLLM) upgrades, plus re-testing tool-call formats after every model change.
- Rate limiting and abuse protection, because the endpoint is public.
- **Firebase Auth token checks:** the server must verify the Firebase ID token on every request. Options: the Firebase Admin SDK (Node.js, Python, Go, Java, .NET), or check the JWT ourselves against Google's public keys (issuer `https://securetoken.google.com/<project-id>`, audience = project ID). A Dart server (dart_frog / shelf) would need a JWT library and manual key handling. Checker (2026-12-15, search snippet of https://firebase.google.com/docs/auth/admin/verify-id-tokens, not opened): alg must be RS256, `kid` must match a key from https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com (refresh per Cache-Control max-age); `iss` "Must be \"https://securetoken.google.com/<projectId>\""; `aud` = project ID; `sub` "Must be a non-empty string and must be the uid of the user or device". Verification "does not check whether or not the token has been revoked" [S].
- Uptime is ours. Oracle may reclaim "idle" free instances [S]. An LLM server waiting for messages is mostly idle, so this is a real risk [E].

---

## 5. Quality gap vs hosted APIs

- **Tool calling:** All three recommended families claim native tool/function calling: Gemma 4 "Native support for function-calling, structured JSON output, and native system instructions" [S]; Qwen 3.5 small models document a tool-call parser for SGLang/vLLM [S]; Ministral 3 is served with function calling on Mistral's API [S]. Benchmarks: Qwen3.5-9B BFCL-V4 66.1 and TAU2-Bench 79.1 [V, official model card https://huggingface.co/Qwen/Qwen3.5-9B]. In practice, small models more often call the wrong function, invent arguments, or skip the tool and guess a number [E]. Our rule "every number comes from the engine" needs a strict check on the server (validate every tool call, reject numbers in replies that did not come from a tool result).
- **Romanian:** No 2026 public leaderboard compares these models in Romanian [S]. The OpenLLM-Ro group publishes Romanian-tuned models (RoLlama, RoGemma3-4B-Instruct) and Romanian benchmarks, including a translated MT-Bench (https://huggingface.co/OpenLLM-Ro, https://arxiv.org/abs/2406.18266) [S]. Their older 7B model scored only 13.29 on GSM8K [S], a sign that small models in Romanian are weak at reasoning. Gemma 4 claims 35+ languages "out of the box" [S]; I could not confirm Romanian is one of them. Qwen claims 201 languages [S].
- **Overall** [E]: For messy Romanian food logs and coaching tone, expect a small self-hosted model (4-9B) to be clearly behind hosted models from Google, Anthropic or Mistral. A 26-31B model closes much of the gap, but needs a GPU server with 16-24 GB+ VRAM (Gemma 4 26B A4B: ~14.4 GB at 4-bit, plus context) [S].
- **Test before deciding:** Build 30-50 real Romanian/English test messages (food logs, check-ins, edge cases) and score each candidate on correct tool calls and natural Romanian. This can be done free on a laptop with Ollama.

---

## 6. Privacy advantages

- **What improves:** health data never goes to a model company. No question of a model provider training on it, keeping logs, or having its staff review it. We choose where it is stored and for how long [E].
- **What stays the same:** the hosting company (Oracle or Hetzner) is still a processor under GDPR and needs a DPA. Messages still leave the phone. Consent for sending Art. 9 health data to *our* server is still needed, although the consent text can be simpler (no third-party model provider) [E].
- **What gets harder:** we become fully responsible for security (Art. 32): patching, access control, encryption, logs. A breach of a home-made server is worse than a well-run provider's [E].
- **Middle path:** an EU-hosted open-weight API with zero data retention, such as Hetzner's Inference API (launched 1 Dec 2026, "zero data retention", default €10 monthly spending limit [V, 2026-12-16]). This keeps data in the EU with a German processor, with no GPU to run ourselves. It is new; whether it has an SLA was not found on the official pages (unverified).
- **Free and fully private for development:** run the model on Daniel's own computer. Nothing leaves his machine, which suits early testing with his own data [E].

---

## 7. Per-option notes with quotes and URLs

All quotes below are wording that search summaries attributed to the official pages. I did not open the pages.

### Gemma 4 (Google)
- Release dates: "March 31, 2026 - Release of Gemma 4 in E2B, E4B, 31B and 26B A4B sizes." "April 16, 2026 - Release of Gemma 4 - MTP for E2B, E4B, 31B, and 26B A4B." A "Gemma 4 12B Unified" entry is dated 3 June 2026. Source: https://ai.google.dev/gemma/docs/releases (fetch failed: host not allowed) [S].
- Licence: Google Open Source Blog, "Gemma 4: Expanding the Gemmaverse with Apache 2.0" (March/April 2026), https://opensource.googleblog.com/2026/03/gemma-4-expanding-the-gemmaverse-with-apache-20.html [S]. The Gemma Terms of Use page, "last modified April 1, 2026", says to see the Gemma 4 licence for Gemma 4, so the old terms still cover earlier Gemma models: https://ai.google.dev/gemma/terms [S]. **Change in 2026:** earlier Gemma used custom terms with use restrictions; Gemma 4 is Apache 2.0.
- Model card: "Out-of-the-box support for 35+ languages, pre-trained on 140+ languages"; "Native support for structured tool use, enabling agentic workflows"; context "up to 128K tokens (E2B/E4B) and 256K tokens (12B/26B A4B/31B)". Memory: Google's official Q4_0 QAT GGUF files are 5.15 GB for E4B (+0.99 GB vision projector) and 14.44 GB for 26B A4B [V, huggingface.co/google/gemma-4-*-it-qat-q4_0-gguf]; the model card (now at gemma.ai, not reachable here) reportedly says ~4.5 GB / ~14.4 GB. Licence Apache 2.0, "35+ languages" out of the box and "140+" pre-trained, and native tool use are confirmed on https://huggingface.co/google/gemma-4-E4B-it; Romanian is not named.

### Qwen (Alibaba)
- Qwen3.5 small: 0.8B, 2B, 4B, 9B, "open-weight under Apache 2.0"; "201 languages and dialects"; 9B context 262,144 tokens. https://huggingface.co/Qwen/Qwen3.5-4B, https://huggingface.co/Qwen/Qwen3.5-9B [S].
- Newer: Qwen3.6-35B-A3B (April 2026, Apache 2.0) and Qwen3.8 (14 Aug 2026): "Qwen3.8-27B ... covered by a standard Apache 2.0 license", while Qwen3.8-Max uses a custom licence with a $50M revenue threshold for some uses. Sources are news sites (https://the-decoder.com/alibabas-qwen-team-releases-qwen-3-8-models-with-open-weights-under-the-apache-2-0-license/, https://www.eweek.com/news/alibaba-qwen3-8-27b-license-apac-china/) [S]. [V, 2026-12-16] Qwen4-35B-A3B is released: https://huggingface.co/Qwen/Qwen4-35B-A3B, `license: apache-2.0`, created 2026-12-03, "Context Length: 1,048,576 natively"; it is also on the Hetzner Inference API. Qwen3.8-27B is confirmed Apache 2.0 on https://huggingface.co/Qwen/Qwen3.8-27B.
- Note: Qwen is from a Chinese company. With self-hosting, no data goes to Alibaba, so this is a reputation question, not a data-flow one [E].

### Ministral 3 (Mistral)
- "All Ministral 3 models (3 sizes x 3 variants) are open-weight under the Apache 2.0 license"; sizes 3B, 8B, 14B; base, instruct and reasoning variants; released 2 Dec 2025. https://mistral.ai/news/mistral-3 (fetch failed: host not allowed) [S]. Model doc: https://docs.mistral.ai/models/ministral-3-3b (256K context for 3B) [S].

### Llama 4 (Meta)
- Acceptable Use Policy: "With respect to any multimodal models included in Llama 4, the rights granted under Section 1(a) of the Llama 4 Community License Agreement are not being granted to you if you are an individual domiciled in, or a company with a principal place of business in, the European Union." End users of a product built with it are exempt. https://www.llama.com/llama4/use-policy/ and https://developer.meta.com/ai/llama4/use-policy/ [S; the copy the summary quoted was a third-party mirror].
- Meta's FAQ says the same EU restriction is in the Llama 3.2, 3.3 and 4 AUPs: https://developer.meta.com/ai/faq/ [S].
- The Llama licence is a custom licence, not Apache 2.0. Daniel, as the developer, is EU-domiciled, so he would be the excluded party for multimodal Llama. Text-only older Llama models are not excluded by this clause, but there is no reason to pick them over Apache 2.0 options [E].

### Oracle Cloud Always Free
- "All tenancies get the first 3,000 OCPU hours and 18,000 GB hours per month for free for VM instances using the VM.Standard.A1.Flex shape" https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm [S].
- **Possible 2026 change:** InfoQ (July 2026) quotes the current docs as "All tenancies get the first 1,500 OCPU hours and 9,000 GB hours per month for free." https://infoq.com/news/2026/07/oracle-cloud-free-tier-limits/ [S]. Oracle community posts describe a cap change on 18 Aug 2026 to 2 OCPU / 12 GB [S]. Linuxiac ("Oracle Quietly Cuts Free Tier Ampere A1 Resources in Half", https://linuxiac.com/oracle-quietly-cuts-free-tier-ampere-a1-resources-in-half/) and other reports agree on the halving; one gives 15 June 2026 as the effective date [S]. **Unresolved; must be checked on the Oracle page.**
- Idle reclaim: an instance is idle if, over 7 days, "CPU utilization for the 95th percentile is less than 20%" (rest of the criteria cut off in the summary) [S].

### Hetzner
- Price increases: 1 April 2026 (cloud +30-37%) and 15 June 2026 08:00 CEST (new orders and rescales; CAX +30-33%) [S]. https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/ , https://www.hetzner.com/pressroom/statement-price-adjustment [S].
- CAX41: "31.49 before and 40.99 after" (Germany/Finland, net), per Northflank's summary; the Hetzner docs table also shows "0.0777 / 48.49", region unclear [S].
- [V 2026-12-16] GEX44 has been withdrawn: https://www.hetzner.com/dedicated-rootserver/gex44/ redirects to /gex45/. GEX45: "Intel® Core™ i5-13500 ... NVIDIA RTX PRO™ 4000 Blackwell SFF Edition ... 64 GB DDR4 ... Available Locations HEL 1 ... € 214.00 per month, excl. VAT ... € 209.00 one-time setup fee, excl. VAT"; 24 GB GDDR7 VRAM. Use GEX45 wherever this file says GEX44 (€214/month instead of €184-232). Checker's snippet of the product page: "per month 184.00 205.00 once-off Setup + 159.00 177.00" (likely EUR/USD), so the €79 setup figure is in doubt [S]. Price-adjustment doc: "GEX44-1 | 232.30 | 114.00" [S]; one 2026 guide says GPU prices were unchanged in June 2026 [S].
- Inference API: launched 1 Dec 2026, "hosted in Europe, with transparent pricing and zero data retention", spending limit €1-€20,000, default €10. Pricing (per snippet): GLM 5.3 Flash "€ 0.1000 excl. VAT /mio. tokens" in, "€ 0.0250" cached, "€ 0.4000" out; billing doc https://docs.hetzner.com/ai/inference-api/billing [S]. Data use (per snippet): "We do not store them and do not use them to train or improve models" [S]. https://www.hetzner.com/ai/inference-api , https://docs.hetzner.com/general/company-and-policy/experiments/inference/ [S].

---

## 8. Unverified

Everything in this file is unverified, because I could not open any official page (see the top note). The most decision-relevant items to check first:
1. Oracle Always Free A1 limits now: 4 OCPU / 24 GB or 2 OCPU / 12 GB? And whether sign-up needs a card.
2. Real tokens/s on the actual free shape with Gemma 4 E4B / Qwen3.5-4B (run `llama-bench`). All speed numbers in section 3 are my extrapolations.
3. Whether Romanian is in Gemma 4's "35+ out-of-the-box" language list.
4. Exact Gemma 4 licence text (Apache 2.0) and whether any Gemma "prohibited use policy" still applies to Gemma 4.
5. (Resolved 2026-12-16, verification/p-ai-hosting.md) CAX41 €41.49/month incl. IPv4; GEX44 withdrawn, GEX45 €214 + €209 setup. Still open: when the cost-optimized CX/CAX plans (shown "not available") can be ordered again.
6. Hetzner Inference API: prices, DPA, data location, and whether "zero data retention" is in the contract terms.
7. Qwen3.8 / Qwen4 claims (news sources only).
8. Firebase ID-token verification details: now cross-checked by search snippet only (section 4); firebase.google.com not opened.
9. (Obsolete) GEX44 is withdrawn; see GEX45 above.
10. Oracle halving effective date (15 June vs 18 Aug 2026) and whether sign-up needs a card (no source found).

---

## 9. Sources

Pages named by search summaries. **None were opened by me.** Fetch attempts that failed: https://ai.google.dev/gemma/docs/releases?hl=en and https://mistral.ai/news/mistral-3 (host not allowed in this session).

- Gemma releases: https://ai.google.dev/gemma/docs/releases
- Gemma 4 model card: https://ai.google.dev/gemma/docs/core/model_card_4
- Gemma 4 licence blog: https://opensource.googleblog.com/2026/03/gemma-4-expanding-the-gemmaverse-with-apache-20.html
- Gemma Terms of Use: https://ai.google.dev/gemma/terms
- Gemma 4 on Hugging Face: https://huggingface.co/google/gemma-4-E4B-it
- Qwen3.5-4B / 9B model cards: https://huggingface.co/Qwen/Qwen3.5-4B , https://huggingface.co/Qwen/Qwen3.5-9B
- Qwen3.8 news: https://the-decoder.com/alibabas-qwen-team-releases-qwen-3-8-models-with-open-weights-under-the-apache-2-0-license/ , https://www.eweek.com/news/alibaba-qwen3-8-27b-license-apac-china/
- Mistral 3 / Ministral 3: https://mistral.ai/news/mistral-3 , https://docs.mistral.ai/models/ministral-3-3b , https://www.theregister.com/2025/12/02/mistral_3/
- Llama 4 use policy and FAQ: https://www.llama.com/llama4/use-policy/ , https://developer.meta.com/ai/llama4/use-policy/ , https://developer.meta.com/ai/faq/ , https://the-decoder.com/meta-releases-first-multimodal-llama-4-models-leaves-eu-out-in-the-cold/
- Oracle Always Free: https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm , https://infoq.com/news/2026/07/oracle-cloud-free-tier-limits/
- Oracle/Ampere CPU inference: https://blogs.oracle.com/ai-and-datascience/post/democratizing-generative-ai-with-cpu-based-inference , https://blogs.oracle.com/ai-and-datascience/post/smaller-llama-llm-models-cost-efficient-ampere-cpus , https://blogs.oracle.com/ai-and-datascience/post/introducing-meta-llama-3-on-oci-ampere-a1 , https://amperecomputing.com/blogs/llama3-on-Ampere-based-OCI-A1
- CPU benchmarks: https://www.hostinger.com/blog/slm-cpu-benchmark/ , https://dev.to/alanwest/gemma-4-runs-on-a-raspberry-pi-i-tested-it-56c5 , https://huggingface.co/qualcomm/Gemma-4-E4B-it
- Hetzner prices: https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/ , https://www.hetzner.com/pressroom/statement-price-adjustment , https://northflank.com/blog/hetzner-cloud-server-price-increases , https://www.hetzner.com/gpu , https://www.hetzner.com/dedicated-rootserver/gex44/
- Hetzner Inference API: https://www.hetzner.com/ai/inference-api , https://docs.hetzner.com/general/company-and-policy/experiments/inference/ , https://www.hetzner.com/blog/inference-experiment/
- Romanian LLMs: https://huggingface.co/OpenLLM-Ro , https://arxiv.org/abs/2405.07703 , https://arxiv.org/abs/2406.18266

---

## Check log

Checker: independent skeptical re-check, 2026-12-15.

**Access.** Direct fetches of https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm, https://ai.google.dev/gemma/docs/releases, https://mistral.ai/news/mistral-3 and https://www.hetzner.com/gpu all failed with `getaddrinfo ENOTFOUND` (hosts not allowed in this session). Per session rules I then stopped trying further hosts. **I opened no official page.** All checks below are cross-checks against fresh web-search snippets, so they remain [S]. The file's overall status stays "unverified". To finish: allow docs.oracle.com, ai.google.dev, mistral.ai, docs.mistral.ai, www.hetzner.com, docs.hetzner.com, huggingface.co, developer.meta.com, www.llama.com, firebase.google.com.

| Claim | Result of re-check (search snippets) | Action |
|---|---|---|
| Oracle A1 3,000 OCPU h / 18,000 GB h, possibly halved | Halving to 1,500 / 9,000 (2 OCPU / 12 GB) corroborated by several reports; effective date conflicts (15 June vs 18 Aug 2026); existing larger instances reportedly stopped; Oracle price-list API still shows old figures | Added detail; still unresolved |
| Oracle idle reclaim (CPU < 20%) | Consistent; page also lists network < 20% and A1 memory < 20% | Added |
| Oracle sign-up needs a card | No source found either way | Left marked not checked |
| Hetzner CAX41 €40.99 net | Consistent; Hetzner table reportedly shows 0.0657/h / 40.99 new vs 31.49 old; existing servers unaffected | Added quote; 48.49 figure likely a different region/IPv4-incl. |
| Hetzner GEX44 €184 + €79 setup | €184 consistent; **setup shown as 159.00 in a fresh product-page snippet**; €232.30 / €114 in price-adjustment doc still unexplained | **Corrected** setup to "€79 or €159 (conflicting)" |
| GEX45 €214 + €209 setup | Consistent | None |
| Hetzner Inference API price "sources conflict" | GLM 5.3 Flash €0.10 / €0.025 cached / €0.40 per 1M consistent across Hetzner page snippet and several write-ups; €0.01 headline is BGE M3 | **Corrected**; removed "sources conflict" |
| Hetzner Inference API data use | Snippets of Hetzner pages: prompts/responses not stored, not used to train; brief RAM caching | Added; DPA still not opened |
| Gemma 4 Apache 2.0, 35+/140+ languages | Consistent; Romanian still not named | None |
| Ministral 3 Apache 2.0, 3B/8B/14B, 2 Dec 2025, 256K | Consistent; arXiv 2601.08584 technical report exists | None |
| Qwen3.5 small Apache 2.0, 201 languages, 262,144 ctx | Consistent, but 201-language and licence snippets came from mirrors, not the official Qwen card | Left [S] |
| Llama 4 AUP EU exclusion for multimodal; end users exempt | Consistent; Meta FAQ and HF staff say text-only models not covered | None |
| Firebase token verification | Search snippet of Firebase docs confirms RS256, x509 key URL, iss/aud/sub rules, no revocation check | Added detail (still [S]) |
| Speed estimates, Qwen3.8 / Qwen4 news claims, Romanian benchmarks | Not re-checked (no official page; estimates are [E]) | None |

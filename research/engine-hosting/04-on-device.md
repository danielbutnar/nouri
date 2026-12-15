# 04 - On-device models on the phone (no server for the LLM)

Research date: 2026-12-15. Question: can Nouri run its language model **on the phone** (from Flutter) instead of on a server, for meal-log parsing, the daily check-in, coaching and explanations, in Romanian and English, with tool calling into the Dart rule engine? If yes, health data never leaves the phone, there is no server bill and no Blaze plan, and the GDPR Art. 9 "send to a model provider" consent is not needed for the on-device path.

## How the sources were checked (read this first)

This session had network limits. Hosts I **could** open: `developer.apple.com` (through its JSON documentation endpoints), `developer.android.com` (including its blog), `pub.dev`, `github.com` (HTML pages only). Hosts that **failed DNS** in this sandbox: `www.apple.com`, `support.apple.com`, `machinelearning.apple.com`, `developers.google.com`, `ai.google.dev`, `developers.googleblog.com`, `android-developers.googleblog.com`, `huggingface.co`, `arxiv.org`.

- **[OPENED]** = I fetched the official page myself; the quote is from that fetch.
- **[SEARCH-OFFICIAL]** = the official URL came up in web search and the quote is the search tool's summary or snippet of it. I could not open it. Re-check before relying on it.
- **[SECONDARY]** = third-party or community source.

To finish verification, allow: support.apple.com (Apple Intelligence language list), developers.google.com (ML Kit GenAI device list, languages, terms), ai.google.dev (Gemma 4 model card, LiteRT-LM model pages), huggingface.co (model file sizes and benchmarks).

## Short answer

1. **Cost: zero for everything on this page.** No account, no card, no per-token charge for on-device inference. Apple and Google charge nothing for their built-in models, and open models (Gemma 4, Apache 2.0) are free to ship. The cost moves to app size or download size, battery, and engineering time.
2. **Daniel's own iPhone 14 Pro (A16) cannot use Apple's built-in model.** Apple's device tables for both iOS 26 and iOS 27 start at the A17 Pro (iPhone 15 Pro). On an iPhone 14 Pro the only on-device option is **bundling or downloading an open model** (Gemma, Qwen, Llama) and running it with LiteRT-LM or llama.cpp from Flutter.
3. **Romanian is the weak point of the built-in models.** Apple's Oct 2026 Apple Intelligence language list does not include Romanian [SEARCH-OFFICIAL], and the framework throws `unsupportedLanguageOrLocale` on unsupported languages [OPENED]. Google's ML Kit Prompt API lists only "English, Korean" as validated [SEARCH-OFFICIAL]. Gemma 4 (the base of Gemini Nano 4) is "natively" trained on 140+ languages [OPENED, Android blog], with "out-of-the-box support for 35+ languages" [SEARCH-OFFICIAL, model card]. Whether Romanian is in the 35+ list is unverified, so Romanian quality must be tested.
4. **Tool calling on-device exists but is young.** Apple: `Tool` protocol, production since iOS 26 [OPENED]. Android Gemini Nano: `AgentRunner` with tool calling is **alpha, Developer Preview only** (`genai-agent:1.0.0-alpha2`) [OPENED]. Open models via LiteRT-LM or llama.cpp: function calling is supported by the runtime and by Gemma 4, but small models make mistakes picking tools. Google warns that Nano "generates tool call names without strict schema constraints" [OPENED].
5. **Recommendation for Nouri:** on-device cannot be the only path in 2026, because of iPhone 14 Pro support, Romanian, and the quality of coaching. It works well as a **first tier**: offline, private meal-log parsing into structured items that the Dart rule engine then scores, plus short templated check-in replies. Keep a server model (see 01/02) behind explicit consent for coaching, long explanations and anything the small model gets wrong. The free path is: open model (Gemma 4 E2B or a ~1B model) shipped as an optional download, run with `flutter_edge_ai` or `llamadart`, no server needed for those features.

## Comparison table

| Option | Free tier limits | Paid price | EU region / data residency | Trains on data? | DPA / GDPR terms | Card / billing? | Flutter/Dart fit | Firebase Auth token verification | Main risks |
|---|---|---|---|---|---|---|---|---|---|
| **Apple Foundation Models, on-device (`SystemLanguageModel`, AFM 3 Core 3B / Core Advanced 20B)** | Unlimited on-device use ("Unlimited" in Apple's capability table) [OPENED] | None | Runs on the phone, so data stays on the device | Not applicable, nothing is sent. Apple's training-data statements not opened | No processor involved (no transfer). Apple acceptable-use rules apply [OPENED] | No | Swift only. Dart wrappers exist: `flutter_foundation_models` 0.3.0 (tools, streaming; unverified uploader, 303 downloads) [OPENED]; `flutter_edge_ai` built-in backend [OPENED] | Not needed | **No A16 / iPhone 14 Pro support**; **Romanian not in the Apple Intelligence language list** [SEARCH-OFFICIAL]; 4K context (8K on A17 Pro+ from iOS 27.2) [OPENED]; model changes with every OS update |
| **Apple Private Cloud Compute (`PrivateCloudComputeLanguageModel`)** | "daily request limit" per person; more with iCloud+ [OPENED] | No developer price stated [OPENED] | Apple servers; region not stated | Not stated on the page opened | Not opened | No for the developer | Swift only, iOS 27+; needs a **managed entitlement** you apply for [OPENED] | Not needed (Apple handles it) | Same device and language limits as on-device; leaves the phone, so it is a transfer to Apple; entitlement eligibility unknown |
| **Android Gemini Nano via ML Kit GenAI (Prompt API, Agent API, AICore)** | Free; per-app quota (`BUSY` = "exceeded its quota") [OPENED]; foreground only (Decisions API page) [OPENED] | None | On device. "AICore ... doesn't store any record of the input data or the resulting outputs" [OPENED] | No upload of inputs: "processing of input data fully happens on-device" [SEARCH-OFFICIAL ML Kit terms]; ML Kit sends usage metrics [SEARCH-OFFICIAL] | ML Kit GenAI Additional Terms: bans use "to provide medical advice" [SEARCH-OFFICIAL] | No | Kotlin only; needs a platform channel, or `flutter_edge_ai` built-in backend [OPENED] | Not needed | **Only on flagship devices** (Pixel 10, Galaxy S26, some vivo/Xiaomi/Honor) [SEARCH-OFFICIAL]; validated languages "English, Korean" [SEARCH-OFFICIAL]; tool calling **alpha / Developer Preview only** [OPENED] |
| **Open model + LiteRT-LM (Gemma 4 E2B, Gemma 3 1B)** (successor of MediaPipe LLM Inference) | Free, open source; Gemma 4 is Apache 2.0 [SEARCH-OFFICIAL] | None | On device | No | None needed for on-device use | No | `flutter_edge_ai` 2.9.3 (verified publisher, MIT; LiteRT-LM, MediaPipe, ONNX, llama.cpp, built-in OS models; function calling) [OPENED]. LiteRT-LM lists Flutter as "Community" [OPENED] | Not needed | Large download (Gemma 4 E2B ~2.58 GB [SEARCH-OFFICIAL]); Android LiteRT path needs `minSdk 30`, arm64 only [OPENED]; RAM pressure on 6 GB phones |
| **Open model + llama.cpp (GGUF) from Dart** | Free, open source | None | On device | No | None | No | `llamadart` 0.30.0 (verified publisher, MIT, Metal on iOS, Vulkan experimental on Android, also LiteRT-LM; prebuilt binaries, iOS 16.4+) [OPENED]; `llama_cpp_dart` 0.2.2 (you compile llama.cpp yourself) [OPENED] | Not needed | Tool calling depends on the model's chat template; Android GPU path experimental; you own model updates |
| **MediaPipe LLM Inference API** | Free | None | On device | No | None | No | Used by the older `flutter_gemma` (now discontinued, renamed `flutter_edge_ai`) [OPENED] | Not needed | Mobile side **deprecated / maintenance-only**, with migration to LiteRT-LM [SEARCH-OFFICIAL]; `flutter_edge_ai` says "maintenance-only upstream, prefer `.litertlm`" [OPENED]. **Do not start new work on it.** |

## Which Nouri tasks fit on-device

| Task | On-device fit (2026) | Why |
|---|---|---|
| Parse a messy food log into items + portions ("pizza with friends, skipped lunch") as structured output, which the Dart engine then scores | **Good** (English); **test needed** (Romanian) | Short input, short structured output. Apple has `@Generable` guided generation [OPENED]. Gemma 4 has native function calling [SEARCH-OFFICIAL]. Numbers still come from the engine. |
| Classify / route ("is this a food log, a question, or a mood note?") | **Very good** | Android Decisions API (alpha, Dec 2026) does yes/no, pick-one and score "under several hundred ms" with "50% energy usage reduction" vs decoding [OPENED], but only on Gemini Nano 4 devices. Elsewhere use a small open model or plain rules. |
| Short daily check-in ("how did yesterday go?") with 1-2 engine tool calls and a 2-3 sentence reply | **OK on recent flagships; weak on older phones** | Fits a 4K context. Small models' tone in Romanian is unverified. |
| Coaching, multi-turn advice, explanations of trends over weeks | **Needs a server model** | Needs a long context (weeks of logs), better reasoning, good Romanian. Apple's own docs: "When you need more reasoning capabilities and context size, use Private Cloud Compute or any server model provider." [OPENED] |
| Anything that looks like medical advice | Avoid on any path | Apple prohibits "inaccurate or dangerous outputs ... in high-risk domains, including ... medical" [OPENED]. ML Kit GenAI terms forbid use "to provide medical advice" [SEARCH-OFFICIAL]. Keep Nouri framed as nutrition logging and coaching, with numbers from the engine. |

## Speed, size, battery and app size (iPhone 14 Pro class)

- **iPhone 14 Pro, llama.cpp, Dec 2023 community benchmark** [OPENED, github.com discussion #4508, community data, old llama.cpp]: TinyLlama 1.1B Q4_0 (0.59 GiB): prompt processing 505.5 tok/s, generation 54.2 tok/s. Phi-2 2.7B Q4_0: 121.6 / 23.3 tok/s. A 7B model was only measured on the iPhone 15 Pro (9.0 tok/s generation). So a **1-3B model at 4-bit runs at chat speed on an iPhone 14 Pro**; 7B models are too slow and too large for its 6 GB of RAM (the RAM figure comes from Apple specs I could not open).
- **Gemma 4 E2B with LiteRT-LM on an iPhone 17 Pro** [SEARCH-OFFICIAL, Google Gemma 4 LiteRT-LM model page / Google blog]: GPU decode 56 tok/s, time to first token 0.3 s, peak memory 1,450 MB. CPU: 25 tok/s decode, 1.9 s TTFT, 607 MB. Model "~2.58GB". There are no iPhone 14 Pro numbers. Expect it to be slower, and the ~2.6 GB file is heavy on a 6 GB phone.
- **Built-in models add nothing to app size.** Apple's model ships with the OS ("Each device has a single version of the model downloaded" [OPENED]). AICore "manages the distribution of Gemini Nano ... nor impact on your app's disk and runtime memory budget" [OPENED].
- **Open models must be downloaded.** On Android, Play Asset Delivery `fast-follow`/`on-demand` packs "do not contribute to the app size listed on the Google Play Store" and are hosted by Play for free [OPENED]. Exact Play size limits sit on support.google.com (not opened). On iOS, download from your own host after install (for example Firebase Hosting or Storage on Spark, but check its download quota). Apple's cellular download limits were not verified.
- **Battery:** Google says Gemma 4 on Android "uses up to 60% less battery" than previous versions [OPENED], and the Decisions API (no decode) cuts energy 50% [OPENED]. No official per-message mAh figure was found. Research summaries (not opened) say on-device decoding costs more energy per token than batched server inference. Rough reasoning: Nouri's load is ~30 short messages per day, each a few seconds of generation, which is small next to screen time. Measure with Xcode Instruments or the Android Battery Historian before claiming anything.

## Per-option notes

### Apple Foundation Models framework

- Availability [OPENED, developer.apple.com/documentation/foundationmodels JSON, page "Copyright 2026"]: "iOS 26.0+". Abstract: "Perform tasks with models that specialize in language understanding, structured output, and tool calling." "To use Apple Foundation Models, people need a device that supports Apple Intelligence."
- Device tables [OPENED, "Detecting available Apple Foundation Models"]: AFM 2 Core (iOS 26) iPhones: A17 Pro (iPhone 15 Pro/Pro Max), A18/A18 Pro (iPhone 16 family, 16e), A19 / A19 Pro (iPhone 17 family, Air). AFM 3 Core (iOS 27, "3 billion parameters"): A17 Pro and newer. AFM 3 Core Advanced ("20 billion parameters, 8K tokens context"): A19 Pro / A20 Pro only (iPhone 17 Pro/Pro Max, iPhone Air, iPhone 18 Pro/Pro Max, "iPhone Duo"). The overview table gives AFM Core as "3 billion parameters, 4-8K tokens context". **A16 / iPhone 14 Pro is not listed anywhere.**
- Context [OPENED, Detecting page]: "AFM 3 Core runs with a 4K token context window in 27.0 and 27.1 ... Starting in 27.2 versions, the context window size increased to 8K for devices with newer Apple silicon" (A17 Pro and newer). Token guidance [OPENED, "Managing the context window"]: "In Latin alphabet languages such as English, a token typically represents three to four characters."
- iOS 27 change [OPENED, "Detecting available Apple Foundation Models" note; checker: this sentence is on the Detecting page, not on the Updates page]: "In iOS 27, iPadOS 27, macOS 27, and visionOS 27 or later, Apple Intelligence is on by default and can no longer be turned off." New model per OS [OPENED, Foundation Models updates, June 2026]: "Because the model changes when a person updates to iOS 27 ... test your prompts with the new model."
- Tool calling [OPENED, "Expanding generation with tool calling"]: "the model decides whether it can provide an answer or if it needs the help of a tool ... After the tool completes the task, it returns control back to the model." Parallel calls are supported. `ToolCallingMode` = allowed / required / disallowed. "Keep descriptions as short as possible because long descriptions take up context size." This maps well onto Nouri's design: engine functions become `Tool`s and the numbers come from the tools.
- Languages [OPENED, "Supporting languages and locales"]: "If the model detects a language it doesn't support, the session throws `unsupportedLanguageOrLocale(_:)`." The language list lives on support.apple.com/en-us/121115 (could not open). Search summary of Apple Newsroom, Oct 2026 [SEARCH-OFFICIAL]: Apple Intelligence languages are "Chinese (Simplified and Traditional), Danish, Dutch, English, French, German, Italian, Japanese, Korean, Norwegian, Portuguese, Spanish, Swedish, Turkish, and Vietnamese". **Romanian is not listed**, so a Romanian food log would likely throw an error.
- Private Cloud Compute [OPENED]: "available on iOS 27 ... or later"; "provides a larger 32K-token context size and stronger reasoning"; "People just need a device that supports Apple Intelligence and gets a daily request limit"; "People can upgrade their iCloud+ subscription to get more access". Needs the `com.apple.developer.private-cloud-compute` managed entitlement. It is iOS-only and still needs an Apple Intelligence device, so it does not help Android users or iPhone 14 Pro users.
- Acceptable use [OPENED, developer.apple.com/apple-intelligence/acceptable-use-requirements-for-the-foundation-models-framework/, which now redirects (301) to developer.apple.com/support/terms/acceptable-use-requirements-for-the-foundation-models-framework; no date shown, "Copyright © 2026"]: prohibits use that "Provides inaccurate or dangerous outputs, or makes decisions without human supervision that have a material impact on individual rights, in high-risk domains, including in employment, medical, legal, or finance" and "Enables dependency or spiraling user interactions detrimental to a user's mental health". The second point matters for diet coaching and eating-disorder risk: design guardrails.
- Flutter: `flutter_foundation_models` 0.3.0, "Published 10 months ago", unverified uploader, MIT, tools + streaming, "303 downloads" [OPENED]. Other wrappers exist (`foundation_models_framework`, `native_ai_bridge`, `cupertino_fundations_models`) [SEARCH, pub.dev]. All are small community packages. Writing a thin platform channel yourself is a realistic alternative.

### Android: Gemini Nano, ML Kit GenAI, AICore

- What it is [OPENED, developer.android.com/ai/gemini-nano]: "Gemini Nano lets you deliver rich generative AI experiences without needing a network connection or sending data to the cloud." Privacy: "AICore is built to isolate each request and doesn't store any record of the input data or the resulting outputs after processing them". AICore "does not have direct internet access".
- Prompt API: alpha announced 30 Oct 2025; "performs best on the Pixel 10 device series, which runs ... nano-v3" [OPENED, Android blog]. Dependency `genai-prompt:1.0.0-beta1`; validated languages "English, Korean" [SEARCH-OFFICIAL, developers.google.com get-started page].
- Agent API with tool calling [OPENED, developer.android.com/ai/gemini-nano/mlkit-agent-api]: `com.google.mlkit:genai-agent:1.0.0-alpha2`, "available through the AICore Developer Preview program"; "Android 14 (API level 34) or higher enrolled in the AICore Developer Preview program". Tools are Android AppFunctions (Kotlin). Warning: "Because Gemini Nano generates tool call names without strict schema constraints, mismatched phrasing can cause it to emit near-miss names". Error `BUSY` (9): "System is busy or the calling app has exceeded its quota." Caution on the same page: "Agentic workflows and tool calling rely on generative AI model predictions, which might not always suggest the correct tool or arguments. You are responsible for the safety and quality of any outputs". Page "Last updated 2026-12-08 UTC". **Not shippable to normal users yet.**
- Gemini Nano 4 [OPENED, Android blog 2 Apr 2026]: Gemma 4 models "are the foundation for the next generation of Gemini Nano"; "Gemma 4 natively supports over 140 languages"; "E2B: Optimized for maximum speed (3x faster than the E4B model!)"; "up to 4x faster than previous versions and uses up to 60% less battery". The Dec 8 2026 Decisions API post says it runs "on all devices that support Gemini Nano 4" and "Foreground only (for now)" [OPENED].
- Devices [SEARCH-OFFICIAL, developers.google.com/ml-kit/genai, cached versions disagree]: nano-v3 on Pixel 10 series, Galaxy S26 series, some vivo, Xiaomi, Honor, Sony and Sharp flagships. Mid-range phones (common in Romania) are mostly **not** supported.
- Terms [SEARCH-OFFICIAL, developers.google.com/ml-kit/genai-terms, last modified May 14, 2025]: "You may not use the Services in clinical practice, to provide medical advice, or in any manner that is overseen by or requires clearance or approval from a medical device regulatory agency." Also 18+, and no production use of "Preview" or "Experimental" services, which rules out shipping the Agent API Developer Preview.
- Hybrid: Firebase AI Logic Hybrid API can fall back from Nano to cloud Gemini [OPENED, developer.android.com/ai/hybrid], with "spend caps". The cloud side is a Gemini API call, so it is a transfer to Google and is covered in the model-provider files. Whether it works on Spark was not checked here.

### LiteRT-LM and MediaPipe LLM Inference

- LiteRT-LM [OPENED, github.com/google-ai-edge/LiteRT-LM]: "Google's production-ready, high-performance, open-source inference framework"; platforms "Android, iOS, Web, Desktop, and IoT"; "Function calling support for agentic workflows"; latest "v0.20.0"; iOS Swift API is "Early Preview"; Flutter listed as "Community".
- MediaPipe LLM Inference [SEARCH-OFFICIAL, developers.google.com/edge/mediapipe/solutions/genai/llm_inference]: Android and iOS implementations deprecated / maintenance-only; migrate to LiteRT-LM; Web not affected.
- Gemma 4 E2B numbers [SEARCH-OFFICIAL]: see the speed section above. "LiteRT-LM successfully runs the ~2.58GB Gemma 4 E2B model with a physical memory footprint of just 607MB on Apple mobile CPUs".
- Gemma 4 licence and languages [SEARCH-OFFICIAL, ai.google.dev model card + blog.google]: Apache 2.0; "Out-of-the-box support for 35+ languages, pre-trained on 140+ languages"; native function calling; E2B/E4B context "up to 128K tokens". On a phone, practical context is set by RAM and `maxTokens`.

### Flutter packages for open models

- `flutter_edge_ai` 2.9.3 [OPENED, pub.dev, "Published 22 hours ago"]: "On-device AI for Flutter on Android, iOS, Web, macOS, Windows and Linux"; engines "LiteRT-LM (`.litertlm`), MediaPipe (`.task`), ONNX Runtime, llama.cpp (`.gguf`)" plus built-in OS models (Gemini Nano, Apple Foundation Models); function calling supported; 23.8k downloads; iOS min 15.0 (16.4 for llama backend); LiteRT on Android "needs `minSdk 30` and is `arm64-v8a` only"; models install "from the network, assets, bundled files or local paths". This is the most complete single Dart API, and it can target Apple FM, Gemini Nano and Gemma from one codebase. It is the renamed `flutter_gemma` ("final release under the name flutter_gemma") [OPENED].
- `llamadart` 0.30.0 [OPENED, pub.dev, "Published 8 hours ago" on 2026-12-15]: verified publisher (leehack.com), MIT, 56.6k downloads; GGUF with "Metal on iOS", "Vulkan on Android (experimental)", plus LiteRT-LM; tool calls "driven by the model's chat template"; iOS 16.4+; prebuilt runtimes fetched by a build hook.
- `llama_cpp_dart` 0.2.2 [OPENED, pub.dev]: stable version published "11 months ago" ("Latest: 0.2.2 / Prerelease: 0.9.0-dev.13", checker 2026-12-15: an active prerelease line exists); you compile llama.cpp into a shared library yourself; unverified uploader. More work, less suitable.

## Privacy and GDPR

- If inference runs fully on the phone, the meal text is **not disclosed to any processor**. The Art. 9 consent "to send health data to a model provider" is not triggered for those features, and there is no DPA, no training-on-data question, and no EU-residency question. Nouri still processes health data locally (and syncs it to Firebase), so the existing Firebase consent and privacy notice still apply.
- Caveats: Apple PCC and Firebase AI Logic hybrid fallback **do** send data off the device. Treat them like any server provider and route them through the consent switch. ML Kit sends API usage metrics to Google [SEARCH-OFFICIAL]. Make sure the analytics and crash reporting do not log prompts.
- Design suggestion: a per-feature mode, "on-device only" (default, works offline, no consent needed) and "better answers via server" (needs the Art. 9 consent). If the on-device model is unavailable (iPhone 14 Pro without a downloaded model, unsupported Android phone, unsupported language), fall back to plain forms or rules unless the user has consented to the server path.

## Cost summary (what Daniel would pay)

| Scenario | On-device path cost |
|---|---|
| (a) Daniel alone, ~30 msgs/day | **€0.** If shipping an open model, the one-off model hosting is free (Play Asset Delivery on Android; for iOS, a download host such as Firebase Hosting on Spark, quota not checked here). |
| (b) 100 active users | **€0** for inference. Model download bandwidth: about 100 × 0.6-2.6 GB once per model version. Play hosts Android packs for free [OPENED]. For iOS, a self-hosted download could exceed a free hosting quota, so check the Spark limits (01 file). |
| (c) 1,000 active users | **€0** for inference. Download bandwidth (1,000 × up to ~2.6 GB) is the only cost driver on iOS. Use a small model (~0.6 GB) or a free CDN. Server-model costs apply only to the share of messages escalated with consent (see 02). |

## Unverified

- The full Apple Intelligence language list and whether Romanian has been added (support.apple.com not reachable; Romanian absent per Oct 2026 Newsroom search summary).
- Gemini Nano device list, Prompt API languages, quota numbers, and ML Kit GenAI terms text (developers.google.com not reachable; search summaries only, and cached versions disagree).
- Whether Romanian is among Gemma 4's "35+ out-of-the-box" languages, and the real Romanian quality of any small model. **Must be tested on real Romanian food logs.**
- Gemma 4 E2B file size, iPhone 17 Pro benchmark, and MTP note (Google pages not reachable; search summaries).
- Any Gemma 4 or Gemma 3 1B benchmark on an iPhone 14 Pro (A16, 6 GB RAM). The only A16 numbers are 2023 llama.cpp community figures for TinyLlama and Phi-2.
- Battery cost per message (no official figure; research papers on arxiv.org not reachable).
- App Store and Google Play size limits, and Apple cellular download limits (support pages not reachable).
- Apple PCC developer eligibility, region, and data-retention terms (the page I opened has no retention or training statement; checker confirmed: only a "Preserves privacy" tick and "Model availability depends on whether the device and region supports Apple Intelligence").
- The Oct 2026 Apple Newsroom language post itself: a checker web search on 2026-12-15 only surfaced 2025 Newsroom posts (iOS 26.1 added eight languages, 16 total, no Romanian); the Oct 2026 URL could not be opened or found again. Romanian absence is consistent across both, but still unverified against an opened page.
- Current Prompt API status (beta vs stable) and dependency version: no 2026 release note found; developers.google.com not reachable.
- Whether Firebase AI Logic hybrid works on the Spark plan (firebase.google.com not checked here).

## Sources

Opened:
- https://developer.apple.com/documentation/foundationmodels (via `/tutorials/data/documentation/foundationmodels.json`), "Copyright 2026", iOS 26.0+
- https://developer.apple.com/documentation/updates/foundationmodels (June 2026, March 2026, February 2026 sections)
- https://developer.apple.com/documentation/foundationmodels/detecting-available-apple-foundation-models (device tables, context sizes)
- https://developer.apple.com/documentation/foundationmodels/adding-server-side-intelligence-with-private-cloud-compute
- https://developer.apple.com/documentation/foundationmodels/managing-the-context-window
- https://developer.apple.com/documentation/foundationmodels/supporting-languages-and-locales-with-foundation-models
- https://developer.apple.com/documentation/foundationmodels/expanding-generation-with-tool-calling
- https://developer.apple.com/apple-intelligence/acceptable-use-requirements-for-the-foundation-models-framework/ (no date; copyright 2026; now redirects to https://developer.apple.com/support/terms/acceptable-use-requirements-for-the-foundation-models-framework)
- https://developer.android.com/ai/gemini-nano ("Last updated 2026-12-14 UTC")
- https://developer.android.com/ai/gemini-nano/mlkit-agent-api (`genai-agent:1.0.0-alpha2`)
- https://developer.android.com/ai/gemini-nano/ml-kit-genai (checker 2026-12-15: now returns 404 Page Not Found; no claim in this file depends on it alone)
- https://developer.android.com/ai/hybrid ("Last updated 2026-10-08 UTC")
- https://developer.android.com/blog/posts/ml-kit-s-prompt-api-unlock-custom-on-device-gemini-nano-experiences (30 Oct 2025)
- https://developer.android.com/blog/posts/announcing-gemma-4-in-the-ai-core-developer-preview (2 Apr 2026)
- https://developer.android.com/blog/posts/fast-calibrated-on-device-decisions-ml-kit-decisions-api (8 Dec 2026)
- https://developer.android.com/guide/playcore/asset-delivery ("Last updated 2026-10-06 UTC"; "PAD ... is free to use. Using PAD, all asset packs are hosted and served on Google Play")
- https://github.com/google-ai-edge/LiteRT-LM (v0.20.0)
- https://github.com/ggml-org/llama.cpp/discussions/4508 (Dec 2023 community benchmarks)
- https://pub.dev/packages/flutter_edge_ai (2.9.3)
- https://pub.dev/packages/flutter_gemma (1.11.4, discontinued)
- https://pub.dev/packages/llamadart (0.30.0)
- https://pub.dev/packages/llama_cpp_dart (0.2.2)
- https://pub.dev/packages/flutter_foundation_models (0.3.0)

Search summaries only (not opened):
- https://www.apple.com/newsroom/2026/10/siri-ai-is-available-in-more-languages-starting-today/
- https://support.apple.com/en-us/121115
- https://developers.google.com/ml-kit/genai and https://developers.google.com/ml-kit/genai/prompt/android/get-started
- https://developers.google.com/ml-kit/genai-terms (last modified May 14, 2025)
- https://developers.google.com/edge/mediapipe/solutions/genai/llm_inference
- https://developers.google.com/edge/litert-lm/models/gemma-4 and https://developers.googleblog.com/blazing-fast-on-device-genai-with-litert-lm/
- https://ai.google.dev/gemma/docs/core/model_card_4 and https://blog.google/innovation-and-ai/technology/developers-tools/gemma-4/
- arXiv 2406.10290 (MobileAIBench, iPhone 14 battery drain), arXiv 2609.11940 (battery price of edge AI)

## Check log

Checker pass, 2026-12-15 (independent re-open of every cited page).

Re-opened and confirmed (quotes match):
- Apple JSON docs: foundationmodels (iOS 26.0+, abstract, "When you need more reasoning capabilities and context size, use Private Cloud Compute or any server model provider"), Detecting (device tables, A16/iPhone 14 Pro absent, 4K -> 8K in 27.2, "single version of the model"), PCC page ("Unlimited" vs "Limit per day", 32K, daily limit, iCloud+, entitlement `com.apple.developer.private-cloud-compute`, no retention/training text), Updates (June 2026 is newest section; "test your prompts with the new model"), Languages (`unsupportedLanguageOrLocale`), Tool calling ("returns control back to the model", parallel, ToolCallingMode, short descriptions), Managing context window (token guidance), Acceptable use (both quotes).
- Android: gemini-nano (privacy, "does not have direct internet access", "disk and runtime memory budget"), Agent API (`genai-agent:1.0.0-alpha2`, Developer Preview, API 34, strict-schema warning, BUSY), hybrid ("spend caps"), Prompt API blog (Alpha, 30 Oct 2025, Pixel 10 / nano-v3), Gemma 4 blog (2 Apr 2026; 140 languages, 3x, 4x, 60% battery), Decisions API blog (8 Dec 2026; several hundred ms, 50% energy, foreground only, alpha), Play Asset Delivery (packs "do not contribute to the app size", free to use).
- GitHub (via WebFetch): LiteRT-LM v0.20.0, "Early Preview" Swift, Flutter "Community", Apache-2.0; llama.cpp #4508 iPhone 14 Pro numbers (505.52/54.24, 121.64/23.31; 7B on iPhone 15 Pro 9.01 tg; Dec 2023).
- pub.dev: flutter_edge_ai 2.9.3 (minSdk 30 / arm64 for LiteRT, maintenance-only MediaPipe, iOS 15.0/16.4), flutter_gemma 1.11.4 discontinued "final release under the name flutter_gemma", llamadart 0.30.0 (56.6k downloads, Vulkan experimental, chat-template tool calls, iOS 16.4), llama_cpp_dart 0.2.2, flutter_foundation_models 0.3.0 (303 downloads, unverified uploader).

Corrected:
1. "Apple Intelligence is on by default and can no longer be turned off" was attributed to the Updates page; it is on the Detecting page. Attribution fixed, full quote given.
2. AFM 3 Core Advanced device list: added iPhone Air, iPhone 18 Pro/Pro Max and iPhone Duo (not only "iPhone 17 Pro and newer").
3. Acceptable-use URL now 301-redirects to /support/terms/...; noted.
4. developer.android.com/ai/gemini-nano/ml-kit-genai now returns 404; noted in Sources.
5. Agent API BUSY quote completed; added the page's tool-calling caution and last-updated date.
6. llama_cpp_dart: added the 0.9.0-dev.13 prerelease the author missed; llamadart publish recency; flutter_edge_ai download count; page last-updated dates.

Could not open (still [SEARCH-OFFICIAL] / unverified): support.apple.com/en-us/121115, www.apple.com newsroom (Oct 2026 post), developers.google.com (ML Kit GenAI device list, Prompt API page, genai-terms, MediaPipe LLM Inference, LiteRT-LM Gemma 4 page), ai.google.dev (Gemma 4 model card), developers.googleblog.com, blog.google, huggingface.co, arxiv.org, firebase.google.com. All failed DNS / were refused by the session network policy. Claims resting on them (Romanian absent from Apple list, ML Kit medical-advice clause, validated languages "English, Korean", Gemma 4 Apache 2.0 / 35+ languages / 2.58 GB / iPhone 17 Pro numbers, MediaPipe deprecation) remain unverified.

No price, free-tier or region figure in this file changed: all on-device options remain EUR 0 with no card.

# L5. Romanian voice input: does it work, how good is it, and what Nouri should do

For Daniel. Written 2026-12-16. Question: "Does voice work? Is Romanian covered? If Romanian quality is low, keep voice English-only."

**Builds on, does not repeat:** `research/behaviour/02-low-burden-capture.md` S5 (voice logged 1.7x more often in one small pilot; "LLM parsing for Romanian untested"; discard audio by default). `research/behaviour/gaps.md` (Romania's low digital skills make voice an equity need). `research/design/01-screens-flows.md` row 34 (voice capture sheet, Romanian or English). `docs/decisions/0005-engine.md` (model and hosting open; free and private-first; Gemini free tier not usable). This file covers only **speech to text** (sound to words). Turning words into foods is the text pipeline already described in L1 to L3 and 0005.

**Method and access limits.** Read directly on 2026-12-16: Hugging Face model cards (raw README files) and the Hugging Face API; GitHub raw files (MDN browser-compat-data, whisper.cpp README and its WASM example); pub.dev (`speech_to_text`); developer.apple.com (Speech framework doc; one Apple forum thread). **Blocked in this session** (DNS or proxy): webkit.org, bugs.webkit.org, lists.webkit.org, www.apple.com, support.apple.com, developer.mozilla.org, arxiv.org, datasets-server.huggingface.co, and Hugging Face's file storage (cas-server.xethub.hf.co, us.aws.cdn.hf.co). Anything that rests on those hosts comes from **search-engine extracts** and is marked **[extract]**. Not opened at all: **[unverified]**. No personal data was sent anywhere; searches were generic.

**Code check.** There is no voice code in the repository yet: no `speech_to_text`, no `SpeechRecognition`, and no text field in `app/lib`. A mic icon is drawn (`app/lib/design/icons.dart`, `NouriIcons.mic`) but nothing uses it, and the "Tell Nouri" bar exists only as design tokens. So today the answer to "does voice work?" is: **not built yet**. This file decides how to build it.

**Grades** (as in `research/README.md`): **A** = official source read directly. **B** = several consistent sources, or an official source seen in part. **C** = one source, search extract, or a Nouri design choice.

---

## Summary

1. **The in-app mic button (Web Speech API) is probably unusable on Daniel's iPhone.** Safari has `webkitSpeechRecognition` since Safari 14.1 (MDN compat data, read, **A**). But WebKit bug 225298 says the API "is not available in SFSafariViewController and web apps added to Home Screen" [extract; bug page blocked]. An Apple forum post from March 2024 says the same mic code works in Safari and stops working once the web app is added to the Home Screen, with no reply (read, **C**). No source says it was fixed. **Nouri runs as a Home Screen web app, so assume it fails there until Daniel's test (section 5) shows otherwise.**
2. **The iPhone keyboard's own mic does cover Romanian, and it works in any text field, including Nouri's.** Apple's Speech doc (read) says speech recognition supports "the same locales that are supported by the keyboard's dictation feature" and that "for some locales" it needs Apple's servers. Apple's feature-availability page lists **Romanian (Romania) under Dictation**, and a search extract says also under on-device dictation [extract; apple.com blocked]. So Romanian is covered; whether it runs on the phone or on Apple's servers is **[unverified]** and Daniel can check it with airplane mode.
3. **No published word error rate exists for Apple, Google or Microsoft dictation in Romanian.** None was found. The only measured Romanian numbers are for open models (table in section 2).
4. **Open models: Romanian is a mid-resource language, and size matters a lot.** On FLEURS Romanian: Whisper small 29.8% WER, Whisper large-v2 14.4%, a Romanian fine-tuned Whisper small 10.9% (readerbench card), NVIDIA Parakeet 0.6B 12.4%, **NVIDIA Canary 1B v2 6.6%** (model cards, read, **B**: self-reported by the model makers). Small models that fit in a phone browser are poor in Romanian (about 1 word in 3 wrong for Whisper small).
5. **Running Whisper inside the iPhone browser is not practical now.** The whisper.cpp WASM port runs "all models up to size small"; small is a 466 MiB download needing ~852 MB memory; the WASM example's README gives 2-3x real time only for tiny and base, "on a modern CPU and browser", not a phone (whisper.cpp READMEs, read, **A**). The sizes that are fast enough are the ones that are bad at Romanian.
6. **Our own measured test could not run.** The container could install the tools from PyPI, but Hugging Face's file storage hosts were blocked, so no model weights or audio could be downloaded. The script is ready (`research/logging/l5-test/run_ro_asr_test.py`) and runs in about 20-30 minutes once those hosts are allowed. **So this file has no own measurements.**
7. **Nothing measures food names, diacritics or Romanian-English mixing.** No study or benchmark was found for Romanian dish names, or for Romanian dish names inside English speech. This is the gap Daniel's 10-phrase test fills.

**Recommendation in one line:** keep Romanian voice, **through the phone keyboard's mic (option b; route 1 in section 4)**, not through a Nouri mic button, provided Daniel's phrase test passes (at least 8 of 9 Romanian phrases usable, and dictation lands correctly in Nouri's own field; section 5). If it fails, keep voice English-only on iPhone, as Daniel suggested.

---

## 1. The options and whether they cover Romanian

| # | Option | Romanian? | Where the sound goes | Cost | Works in Nouri's iPhone Home Screen web app? |
|---|---|---|---|---|---|
| a | **Web Speech API** (`webkitSpeechRecognition`) behind a Nouri mic button | Safari: depends on Apple dictation locales (so yes, if [extract] holds). Chrome: Google's recogniser [unverified list] | Safari: Apple (on device or server, per locale). Chrome: "server-based" by default, Google's servers [unverified, MDN blocked]. Chrome 139+ adds an on-device option (`processLocally`, `install()`) (MDN compat data, read) | Free | **Probably not.** WebKit bug 225298 [extract]; forum report 2024 (read). Also: the API object can exist but fail silently (WebKit bug 239816 [extract]), so feature detection is not enough |
| b | **iPhone keyboard dictation** (the mic key on Apple's keyboard) | **Yes**: "Romanian (Romania)" listed under Dictation and on-device dictation [extract]. Needs the Romanian keyboard added (Settings > General > Keyboard) [extract] | Apple; on device for supported languages and models [extract], otherwise Apple servers | Free | **Yes.** It types into any text field. Nouri never touches the audio |
| c | **Android**: Gboard voice typing, or the Android `SpeechRecognizer` (native) | Google lists ro-RO for its speech products [unverified; Google pages not opened] | Google; on device if the "offline speech recognition" language pack is installed (`speech_to_text` page, read) | Free | n/a (Android). In Chrome on Android, option (a) also works but sends audio to Google by default [unverified] |
| d1 | **Whisper in the browser** (whisper.cpp WASM or transformers.js) | Yes (Whisper is multilingual) | Stays on the phone | Free (MIT code, Apache-2.0 weights) | Technically yes, but tiny/base are fast and poor in Romanian; small is 466 MiB and slow; medium "unsatisfactory" in WASM (whisper.cpp, read). WebGPU exists in Safari 26 (MDN compat data, read), but no iPhone speed figure for Whisper was found [unverified] |
| d2 | **Romanian fine-tuned Whisper** | Yes | Wherever it runs | Free | Same size limits as d1. Licences differ: readerbench/whisper-ro **Apache-2.0**; gigant/whisper-medium-romanian **Apache-2.0**; TransferRapid/whisper-large-v3-turbo_ro **CC BY-NC 4.0** (non-commercial only) |
| d3 | **NVIDIA Canary 1B v2 / Parakeet 0.6B v3** | Yes, both list Romanian among 25 EU languages | A server or a desktop; not a phone browser (NeMo models, 0.6-1B parameters) | Free model (**CC BY 4.0**); a server costs money or needs Daniel's machine | No (needs a server, which 0005 has not decided) |
| d4 | **Qwen3-ASR 0.6B / 1.7B** | Yes, Romanian is one of 30 languages | Server or desktop | Free (**Apache-2.0**) | No. Card reports FLEURS only as a 30-language average; no Romanian figure seen |
| d5 | **Vosk** (small offline Kaldi models) | **No Romanian model found** in four Hugging Face mirrors; official list on alphacephei.com not opened [unverified] | On device | Free | n/a |
| e | **Cloud ASR** (Google Cloud Speech-to-Text, Azure AI Speech) | Yes: Azure lists ro-RO [extract]; Google lists Romanian [extract] | The provider's servers | Google: first 60 min/month free, then about $0.016/min [extract]. Azure: 5 audio hours/month free (F0) [extract]. Beyond free tiers it is **paid, so needs Daniel**. Needs a key, so needs a server | Only via a server. Sends health-related speech to a third party; needs the separate consent in 0003 part 6. No published Romanian WER from either vendor |

**What "Romanian is covered" means in practice:** (b) and (c) cover it for free, today, without Nouri writing speech code or handling audio. Everything else either probably does not work in the iPhone web app (a), is too weak or too big for a phone browser (d1, d2), or needs a server (d3, d4, e).

## 2. Measured quality for Romanian (published numbers)

WER = word error rate: share of words wrong. Lower is better. Roughly: under 10% reads well; 15-30% needs editing on most sentences.

| Model | FLEURS ro (test) | Common Voice ro (test) | Other | Source (all read on huggingface.co) | Grade |
|---|---|---|---|---|---|
| Whisper small (244M) | 29.8% | 33.2% | VoxPopuli 28.6% | readerbench/whisper-ro card (their own evaluation of the base model) | C |
| Whisper large-v2 (1.55B) | 14.4% | 15.8% | VoxPopuli 14.4%; RSC 28.5% | same | C |
| Whisper large-v3 | no Romanian figure on the card; claims 10-20% fewer errors than large-v2 overall | | | openai/whisper-large-v3 card | C |
| Whisper large-v3-turbo | | 20.7% (CV 20 test), CER 6.5% | | TransferRapid card | C |
| readerbench/whisper-ro (small, fine-tuned on Echo) | **10.9%** | 12.2% | VoxPopuli 9.4%; Echo 8.6%; RSC 5.4% | readerbench/whisper-ro card | C |
| gigant/whisper-medium-romanian | 19.6% | 4.7% (CV 11) | | gigant card | C |
| TransferRapid whisper-large-v3-turbo_ro | | 4.7% (CV 20), CER 1.2% | | TransferRapid card | C |
| NVIDIA Parakeet TDT 0.6B v3 | 12.4% | | | nvidia card; "WERs do not include punctuation and capitalization errors" | B (model maker) |
| **NVIDIA Canary 1B v2** | **6.6%** | | | nvidia card, same note | B (model maker) |
| Apple dictation, Google, Azure | **none found** | | | | |

What this tells us:
- **Fine-tuned models look much better on their own training corpus than elsewhere.** gigant's medium model: 4.7% on Common Voice (its training source) but 19.6% on FLEURS, worse than plain large-v2. Common Voice test sentences can overlap in wording with training sentences, so Common Voice figures flatter. Use FLEURS as the fairer comparison. (Reasoning from the two numbers; **C**.)
- **Text normalisation differs between cards** (punctuation, case, ș/ş), so differences of a few points are not meaningful.
- **Food names, diacritics, code-switching:** no Romanian benchmark found. Two known technical traps, from the text of the files rather than a study: Romanian ș and ț exist in two Unicode forms (comma below and cedilla); FLEURS Romanian test references almost all use comma-below (2,309 comma-below letters vs 3 cedilla letters, counted in `test.tsv` in review), so even the reference text is not fully consistent. Any matcher must fold both, and ideally fold all diacritics, as 0005 already requires for red-flag words. With English dictation, Romanian dish names are likely to come out spelled the English way or wrong ("mamaliga", "sarmale", "ciorba") [not measured]. Whisper and Apple dictation pick **one language per utterance** (Whisper's `language` setting; Apple's keyboard language), so mixed sentences are a risk either way [design reasoning, **C**].

## 3. Our own test (designed, not run)

**What was planned.** Whisper small and medium (faster-whisper, int8, CPU) on a fixed random sample of 60 utterances from the **FLEURS Romanian test split** (google/fleurs, licence **CC BY 4.0**, checked through the Hugging Face API; 883 test utterances, about 2.5 hours, counted from the test list which did download). Output: WER, CER, WER with diacritics removed (to show how much of the error is only ă/â/î/ș/ț), and real-time factor. Expected runtime on this 4-CPU container: about 20-30 minutes.

**What happened.** The tools installed from PyPI. The test list (`test.tsv`) downloaded. The audio archive and every model file are served from Hugging Face's file storage (`cas-server.xethub.hf.co`, `us.aws.cdn.hf.co`), and both were refused by the session's network policy. No Whisper weights are published on PyPI. **So there are no own measurements in this file.** Common Voice was not tried: it requires accepting Mozilla's terms and is no longer simply downloadable from Hugging Face [unverified].

**To run it later:** allow those two hosts, then `pip install faster-whisper jiwer huggingface_hub` and `python3 -I research/logging/l5-test/run_ro_asr_test.py 60 small medium`. Add `large-v3-turbo` if time allows. It uses only the public test set; no personal audio.

**Food sentences.** The food-sentence test needs real speech. It is not lawful or private to send Daniel's voice to this container, and synthetic voices (TTS) would flatter the result. So the food-sentence test is done **on Daniel's own phone** (section 5): the audio never leaves his device except to Apple, which he already uses for dictation.

## 4. Ranked recommendation

1. **Keep Romanian voice through the keyboard mic (option b on iPhone, c on Android).** Nouri shows one big text field: "Tell Nouri what you ate". Under it, a short hint: "Tap the mic on your keyboard to speak. Romanian or English." No Nouri mic button on iPhone. Why: it is the only route that is free, needs no server, does not put audio in Nouri's hands, covers Romanian [extract], and works in the Home Screen web app. Its accuracy is unknown, hence the gate below. **Gate:** Daniel's test in section 5 scores at least 8 of the 9 Romanian phrases (1-9) "usable", **typed into a real Flutter web text field** in the Home Screen app (see section 5). Grade **C** (no published accuracy; decision rests on the test).
2. **Add a Nouri mic button only where it is proven to work.** Show it only after a real `start()` succeeds once (not just feature detection). Expect this on Android Chrome and desktop Chrome. Note that Chrome's default sends audio to Google; prefer `processLocally: true` where available (Chrome 139+, MDN compat data). On iPhone, hide it unless Daniel's test step 11 shows it works.
3. **Later, if Nouri gets a server (0005 still open):** Canary 1B v2 (CC BY 4.0, 6.6% WER on FLEURS ro, best published) or Parakeet 0.6B v3 on that server, audio deleted after transcription. Only after the own test in section 3 confirms the published numbers, and with the separate consent of 0003 part 6.
4. **Not recommended:** Whisper in the phone browser (too big or too weak in Romanian); TransferRapid's model (non-commercial licence); paid cloud ASR (cost needs Daniel; health speech goes to a third party; no Romanian accuracy published).
5. **Fallback: English-only voice on iPhone**, if Daniel's test fails the gate. Note: with the keyboard route Nouri cannot switch Romanian dictation off; the keyboard language is the user's choice. "English-only" therefore means Nouri's hint says "speak in English" and Nouri does not promise Romanian voice. Typing in Romanian stays available; the parser still accepts Romanian text.

Whatever the route, the text pipeline must: fold diacritics and both ș/ş forms when matching dishes; show the "here's what I understood" card (`research/logging/README.md`, step 2) so a wrong word is one tap to fix; never keep audio (B02 S5).

## 5. Daniel's 10-phrase test on his iPhone (about 10 minutes)

**Setup.** iPhone: Settings > General > Keyboard > Keyboards: add **Romanian**. Make sure Dictation is on. Open Nouri **from the Home Screen icon** (not Safari). Open Nouri's "Tell Nouri" text field. Nouri has no text field yet, so do the test in two parts. **Part A now, in the Notes app:** this measures Apple's Romanian dictation quality only. **Part B before shipping, in Nouri's own field:** repeat phrases 1, 2 and 10. Flutter web draws its own text fields, so Notes passing does not prove dictation lands correctly in Nouri (Flutter has open dictation bugs on native iOS and Android, e.g. flutter/flutter #84419, #133034, #176283; titles read, bodies not opened, none is web-specific, **[unverified]** for web). Switch the keyboard to Romanian with the globe key. Tap the keyboard mic and say each phrase at normal speed, in a normal room.

**Do the first five twice: once online, once in airplane mode.** If airplane mode still works, Romanian dictation runs on the phone.

Romanian keyboard:
1. "Am mâncat o ciorbă de burtă cu smântână și o felie de pâine."
2. "Două sarmale cu mămăligă și un ardei iute."
3. "Un iaurt grecesc și un măr."
4. "La prânz am mâncat pui cu cartofi prăjiți și o salată de varză."
5. "Dimineața o cafea cu lapte și un covrig."
6. "Seara niște zacuscă pe pâine prăjită și o bucată de brânză telemea."
7. "Am băut două beri și am mâncat mici cu muștar."
8. "O porție de tochitură cu ou ochi și mămăligă."
9. "Gustare: o mână de nuci și o banană."

English keyboard (mixed language, the way Daniel might speak in English):
10. "I had ciorbă de perișoare and two slices of bread."

**Step 11 (only if Nouri has a mic button by then):** in the Home Screen app, tap Nouri's own mic and say phrase 3. Note: did a permission prompt appear? Did any text appear?

**Scoring, per phrase.** "Usable" = every food and every number is recognisable, even if diacritics or capitals are wrong (for example "ciorba de burta" counts; "ciorbă de bură" does not). Write down: usable yes/no; diacritics right yes/no; online or airplane mode. Send only the counts and the wrong words, not recordings.

**Decision rule.** 8 or 9 of phrases 1-9 usable online: **keep Romanian voice** (route 1). 6 or 7: borderline; say 9 more dishes of Daniel's choice and keep Romanian voice only if at least 15 of the 18 are usable, with the confirmation card always shown. 5 or fewer: quality is low, so, as Daniel asked, **English-only voice on iPhone**. Nine phrases is a small sample; one misheard word moves the score a lot, which is why the borderline band retests rather than guesses. Phrase 10 decides only whether Nouri should suggest "speak Romanian dish names on the Romanian keyboard".

## 6. Premises

| Premise | Source | Status |
|---|---|---|
| Nouri has no voice code yet | grep of the repo, 2026-12-16 | verified |
| Safari supports `webkitSpeechRecognition` (14.1+, iOS mirrors) | MDN browser-compat-data `api/SpeechRecognition.json` on GitHub | verified |
| Web Speech does not work in Home Screen web apps on iOS | WebKit bug 225298 (search extract); Apple forum thread 748048 (read, 2024, no reply) | extract + one report; current iOS **unverified** |
| The API can exist but fail silently in embedded web views | WebKit bug 239816 | extract |
| Apple keyboard dictation supports Romanian | apple.com feature availability (search extract); Apple Speech doc links to that list (read) | extract |
| Romanian dictation runs on the device | apple.com feature availability, KeyboardKit (search extracts) | **unverified**; Daniel's airplane-mode test settles it |
| Apple's recogniser needs its servers for some locales | developer.apple.com SFSpeechRecognizer.supportedLocales() | verified |
| Chrome Web Speech sends audio to a server by default | MDN guide (blocked) | **unverified** |
| Chrome 139+ has an on-device option | MDN compat data (`processLocally`, `install()`) | verified (compat data only) |
| Flutter `speech_to_text` supports web; "only some browsers"; targets short phrases | pub.dev/packages/speech_to_text | verified |
| Whisper small FLEURS ro 29.8%, large-v2 14.4% | readerbench/whisper-ro card (their evaluation); Whisper paper not opened | secondary |
| Canary 1B v2 FLEURS ro 6.6%; Parakeet 0.6B v3 12.4%; both CC BY 4.0 | nvidia model cards on huggingface.co | verified (self-reported) |
| Fine-tuned Romanian Whisper licences (Apache-2.0; TransferRapid CC BY-NC 4.0) | model cards | verified |
| Whisper sizes and WASM limits (small 466 MiB; tiny/base 2-3x real time) | whisper.cpp README and whisper.wasm README on GitHub | verified |
| Firefox 160+ also lists `SpeechRecognition` (desktop only matters for Nouri) | MDN compat data, re-read in review | verified (compat data only) |
| Safari 26 has WebGPU | MDN compat data `api/GPU.json` | verified |
| Whisper on iPhone browser is fast enough in Romanian | none | unresearched |
| No Vosk Romanian model | 4 HF mirrors had none; official list not opened | **unverified** |
| Qwen3-ASR covers Romanian (Apache-2.0) | Qwen/Qwen3-ASR card | verified |
| Google Cloud: 60 free min/month then ~$0.016/min; Azure: 5 free hours/month | search extracts of vendor pricing pages | extract |
| Published WER for Apple/Google/Azure Romanian dictation | none found | unresearched |
| WER on Romanian food names, diacritics, code-switching | none found | unresearched (Daniel's test, section 5) |
| FLEURS is CC BY 4.0 and has 883 Romanian test utterances (~2.5 h) | HF API; test.tsv counted | verified |
| Own WER measurement | blocked hosts (cas-server.xethub.hf.co, us.aws.cdn.hf.co) | not run |

## 7. Open items

- Allow the two Hugging Face file hosts and run `l5-test/run_ro_asr_test.py` (small, medium, large-v3-turbo) to replace the secondary Whisper numbers with our own.
- Re-open WebKit bug 225298 and Apple's feature-availability page when those hosts are reachable.
- Daniel's 10-phrase result decides route 1 vs English-only (section 5).
- Desktop (Windows/macOS/Linux) system dictation in Romanian was not researched.

---

## Review (independent check, 2026-12-16)

**Verdict: sound, with fixes.** The figures are right and the recommendation follows from the evidence. Four errors were fixed in place.

**Re-opened and confirmed (read directly in review):**
- Hugging Face model cards (raw README): Canary 1B v2 FLEURS ro **6.61**, CC BY 4.0; Parakeet TDT 0.6B v3 FLEURS ro **12.44**, CC BY 4.0; readerbench/whisper-ro table (CV 33.2/15.8/12.2; FLEURS 29.8/14.4/10.9; VoxPopuli 28.6/14.4/9.4; RSC 38.6/28.5/5.4), Apache-2.0; gigant medium CV11 **4.73**, FLEURS **19.64**, Apache-2.0; TransferRapid turbo base 20.72/6.50, fine-tuned 4.69/1.22, **CC BY-NC 4.0**; Qwen3-ASR lists Romanian, Apache-2.0, and reports Romanian only inside a 10-language FLEURS group average. All match the file.
- NVIDIA cards: "Presented WERs do not include Punctuation and Capitalization errors". Confirmed.
- whisper.cpp README: small 466 MiB, ~852 MB. WASM README: "x2 or x3 real-time for tiny and base on a modern CPU and browser"; "up to size small inclusive. Beyond that ... unsatisfactory". Confirmed; wording tightened (the README does not say small is slower, only that tiny/base reach 2-3x).
- MDN browser-compat-data: Safari `webkitSpeechRecognition` 14.1, iOS mirrors Safari; Chrome 139 `processLocally` and `install`, not in Safari. Confirmed. New: Firefox 160 lists the API (added to premises).
- Apple developer doc `SFSpeechRecognizer.supportedLocales()`: "same locales ... as the keyboard's dictation feature"; "for some locales ... requires an active Internet connection". Confirmed.
- pub.dev `speech_to_text`: "Only some browsers are supported"; "short phrases, not continuous". Confirmed.
- FLEURS: licence CC BY 4.0 (HF API); `ro_ro/test.tsv` re-downloaded: **883 rows, 2.53 h**. Confirmed.

**Could not re-open (still extract or unverified):** WebKit bug 225298 and 239816, apple.com feature availability (blocked by the session's network policy). The Apple forum thread 748048 now returns a bot check, so the "works in Safari, fails from Home Screen" report was **not re-read**. The central claim that the in-app mic fails in a Home Screen web app therefore rests on one extract plus one unre-read forum post. This does not change the recommendation, because route 1 does not depend on it, but a Nouri mic button on iPhone must not be built on it either way.

**Measurement script.** `l5-test/run_ro_asr_test.py` was not re-run: the FLEURS audio and the Whisper weights are still on the blocked Hugging Face storage hosts. `faster-whisper` 1.2.1 and `jiwer` 4.0.0 are installed, so it is cheap once the hosts are allowed. Code read: it fixes the random seed, folds cedilla to comma-below, and reports WER with diacritics removed. Fine as written.

**Errors fixed in place:**
1. The code check said there was no mic icon in any Dart file. There is one (`NouriIcons.mic` in `app/lib/design/icons.dart`), unused. Also noted: there is no text field in the app yet.
2. The gate said "8 of 10" in section 4 but "8 of phrases 1-9" in section 5. Phrase 10 is mixed language and does not count. Now "8 of 9" everywhere.
3. The test allowed the Notes app in place of Nouri. Notes only tests Apple's dictation. Flutter web draws its own text input, so Nouri's field must be tested too before shipping. Section 5 now has Part A (Notes, quality) and Part B (Nouri's field). Flutter's open dictation bugs found by title are native, not web; their web impact is **[unverified]**.
4. The 5-7 band said "keep it". That conflicts with Daniel's rule (low quality means English-only): 5 of 9 is nearly half of meals misheard. Now 6-7 is a retest band with a pass mark (15 of 18), and 5 or fewer is English-only.
Smaller: "option 1" in the summary pointed to a lettered table (now "option b"); FLEURS references are almost, not fully, comma-below (2,309 vs 3, counted).

**Does the recommendation follow?** Yes. No published Romanian accuracy exists for Apple, Google or Azure dictation, and no study covers food names. So a decision "from evidence" needs Daniel's own short test; the file correctly gates on it rather than guessing. The keyboard route is the only option that is free, needs no server, keeps audio out of Nouri, and works in a Home Screen web app. One caveat added: with the keyboard route Nouri cannot turn Romanian dictation off, so "English-only" means a hint and no promise, not a technical block.

**Final recommendation.** Do not build a Nouri mic button on iPhone. Show one text field with the hint "Tap the mic on your keyboard to speak". Keep Romanian voice if Daniel's test scores at least 8 of 9 Romanian phrases usable and dictation lands correctly in Nouri's own field; otherwise the hint says English, as Daniel asked. Always show the "here's what I understood" card. Server models (Canary 1B v2) wait for decision 0005.


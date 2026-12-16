# Decision audit: summary for Daniel

Date: 2026-12-16. This summarises six audit files in this folder:
- [platform-verification.md](platform-verification.md): 0001, 0010
- [scope-safety.md](scope-safety.md): 0002, 0003
- [knowledge-engine.md](knowledge-engine.md): 0004, 0005 part 1
- [food-medicine-data.md](food-medicine-data.md): 0006, 0007
- [storage-sync.md](storage-sync.md): 0009, 0003 part 6 (privacy)
- [behaviour.md](behaviour.md): 0012

**Why this exists.** 0008 (recipes) rested on a claim nobody had researched. You asked whether the other decisions have the same problem. Each auditor listed every premise, traced it to a source, and checked the weak ones today.

**Short answer.** No decision needs to be thrown away. None was found to rest on an invented "X doesn't exist" claim the way 0008 did. But three decisions (0001, 0009, 0010) had **no research file behind them at all**. Every decision has at least one wrong or unchecked fact. Several decisions also contradict each other. The fixes below are needed before building.

The decision records were not edited. Nothing was committed.

---

## 1. All decisions at a glance

| # | Decision | Verdict | One-line reason |
|---|---|---|---|
| 0000 | How we make decisions | Not audited | Process, not a factual claim. One lesson for it is in section 4. |
| 0001 | Platform: Flutter | **Sound with fixes** | Desktop reason is true. "iPhone needs a Mac" is wrong. Firebase has no Linux support. The iPhone web path was never tested. |
| 0002 | Product scope | **Sound with fixes** | "Tier 0 takes 2 minutes" was never measured. Vitamin D details are wrong (75+, not 65+; no Romanian adult guideline found). "Private" is not defined. |
| 0003 | Safety boundary | **Sound with fixes** | No validated Romanian SCOFF exists. The conflict order would override a real clinician's plan. "Hosted in the EU" is false for sign-in data. |
| 0004 | Knowledge format (YAML) | **Sound with fixes** | Right choice. Its conflict order is missing two safety levels from 0003. How conflicts combine was never defined. |
| 0005 | Engine, part 1 (hybrid) | **Sound with fixes** | Best-supported decision. Missing the output filter that stops the model inventing numbers, and a tested red-flag method. |
| 0006 | Food data | **Sound with fixes** | The reason for using USDA is wrong: CIQUAL 2025 already has vitamin K. The Open Food Facts limit is 15 reads/min, not 100. |
| 0007 | Medicine data | **Sound with fixes** | File verified today. But warfarin, lithium and 11 other researched medicines are not in it. 806 rows have no ingredients. |
| 0008 | Recipes | **Under separate review** | See [research/recipes/README.md](../recipes/README.md). Its key claim was wrong, but only barely. |
| 0009 | Storage and sync (Firebase) | **Sound with fixes** | Still the best free option. But sign-in runs in the US, Spark has no backups, and email-link sign-in is capped at 5 a day. |
| 0010 | Verification; iPhone via web | **Sound with fixes** | Free CI is verified. "Works offline" is not automatic. Health Connect does not work on iPhone. No server can send iPhone notifications. |
| 0011 | Design | Not audited | Still Proposed. Research is running. |
| 0012 | Behaviour change | **Sound with fixes** | Techniques are well sourced. Most numbers are design guesses, labelled as research. The daily prompt cannot reach your iPhone today. |

0013 (planning, shopping, pantry) is still being researched and was outside this audit. Its own premises table already marks everything "unresearched", which is the right habit.

**No decision got RECONSIDER.** One comes close: 0001 should be reopened if the iPhone test in fix A fails and the iPhone is your daily phone.

---

## 2. The important fixes

Ordered by how much they change what gets built.

### A. Test Flutter on your iPhone before building screens (0001, 0010)
- **What is wrong.** Flutter was chosen without any research. Your iPhone gets Flutter's weakest version: the web app. Nobody tested it.
- **Evidence.** Flutter 3.50 docs (updated 2026-11-30): Flutter "no longer generates or manages a caching service worker by default", so offline needs extra work. Wasm on Safari is off by default. There are reports of the keyboard and the barcode camera failing in installed web apps on iOS (WebKit bugs, secondary). How long Safari keeps a home-screen app's data is undocumented by Apple.
- **Also wrong in 0001.** "Running on the iPhone needs a Mac" is false. 0010 itself shows CI plus TestFlight works with no Mac. Free sideloading from a PC also works (Apple: 7-day expiry, 3 devices, 3 apps per device).
- **Missed options.** A web-first stack (TypeScript as a web app, Capacitor later for phones, Tauri for desktop) was never named. It is stronger if the iPhone is your main phone.
- **Recommended change.** Spend 3-5 days on a small Flutter web test on your iPhone 14 Pro, installed from the home screen. Test: typing with Romanian diacritics, opening offline, data surviving 8 days unused, the barcode camera, one push notification, first-load time. If it fails, reopen 0001.
- **Your question.** Which device will you use every day: the iPhone, the Android phone, or the computer?

### B. Nothing can send notifications to your iPhone (0012, 0010, 0009, 0005)
- **What is wrong.** 0012's daily prompt ("dinner, only if not logged yet") and the welcome-back messages cannot reach the iPhone web app.
- **Evidence.** Apple's docs (opened today): web push needs a Home Screen web app and a permission tap. Safari forbids silent pushes and revokes permission if one is sent. A web app cannot schedule local notifications. So a server must check "is dinner logged?" before sending. The Spark plan (0009) has no server code.
- **Recommended change.** Add a small free sender, for example a Cloudflare Worker on a timer. Decide it in 0005 part 2, which already plans a Worker "for later". Until then, iPhone prompts are in-app only, recorded as a blind spot. Android can use local reminders now (inexact alarms).
- **Your question.** Is it OK to add a free Cloudflare Worker now, or do you accept no reminders on the iPhone for the first months?

### C. A public GitHub repo is publication (0010, 0002, 0012)
- **What is wrong.** 0002 says licence limits that apply only on publication don't block the private build. But your repo is public (checked today). Anything committed is already published.
- **Evidence.** `gh api repos/danielbutnar/nouri` shows "public". This affects bundled data with share-alike or permission terms, copied medicine leaflet text, recipes, and the test set with your real messages (0012), which is your own health data.
- **Recommended change.** Either (a) keep the repo public and keep restricted data and your real messages in a private place fetched at build time, or (b) make the repo private. Option (b) ends free macOS CI minutes, so iOS builds would run weekly or by hand.
- **Your question.** (a) or (b)?

### D. Sign-in data is in the US, and there are no backups (0009, 0003 part 6)
- **What is wrong.** 0009 and 0003 say data is "hosted in the EU" and "synced for backup". Neither is fully true.
- **Evidence.** Firebase privacy page (opened today): "Firebase Authentication processes data exclusively in the United States." Only the Firestore database can be in the EU. The Spark plan has no Firestore backup or restore, and no Cloud Storage (so photos cannot sync). Email-link sign-in is capped at 5 emails a day. Phone sign-in and two-factor sign-in need the paid plan.
- **Recommended change.** Say "health data in the EU; sign-in data in the US". Pick the Firestore location now; it can never change (europe-central2 Warsaw is closest; avoid London and Zurich, which are outside the EU). Use email and password sign-in. Your export file is the backup. Make sync an opt-in switch. Never link a billing account.
- **Also corrected.** Supabase was rejected for a "daily limit" no source describes. The real problem: free projects pause after 7 days unused. Firebase is still the best free fit.
- **Your question.** Which Firestore location: eur3 (Belgium/Netherlands), Frankfurt, or Warsaw?

### E. Strava's terms forbid sending its data to an AI (0002, 0005, 0010)
- **What is wrong.** 0002 plans Strava. 0005 sends your logs to a language model.
- **Evidence (secondary; strava.com was blocked).** Strava's API agreement (November 2024) bars AI or machine-learning use of its data. A June 2026 change reportedly told developers using Strava data in AI models to stop and ask Strava. This is a contract term, so it applies to the private build too. Garmin's programme is business-oriented, approvals are reportedly paused, and it pushes data to a server Nouri doesn't have.
- **Recommended change.** Keep Strava data out of anything sent to the model. Prefer Health Connect (Android only) for activity. Treat Garmin as blocked for now.
- **Your question.** Do you actually use Strava or Garmin? If not, drop them from the first version.

### F. Safety rules would override your doctor (0003, 0004)
- **What is wrong.** 0003 puts eating-disorder protection and vulnerable-group rules above clinician targets. A real treatment plan could then be overridden: an eating-disorder recovery meal plan, a teenager's obesity-clinic plan, or a pregnancy diabetes diet. 0004's copy of the order is also missing those two levels.
- **Recommended change.** Split the top level in two. **Absolute:** red flags, food-safety rules, never changing medicines. **Protective defaults:** calorie floors, numbers off, no deficit. A clinician-set value can override the defaults, and the app shows "set by your clinician". Copy the order into 0004 exactly. Also define how rules combine: limits from all rules are intersected; the order is used only when they cannot all be met.
- **Your question.** Do you agree a clinician's value should beat the protective defaults?

### G. The eating-disorder screen has no Romanian version (0003, 0002)
- **What is wrong.** 0003 says "use the exact published SCOFF wording". That only exists in English, and one item uses stones (a UK weight unit).
- **Evidence.** The SCOFF authors' 2024 review (PMC11039549, opened): translations need back-translation and validation. No validated Romanian version was found on PubMed. A 2026 Romanian study used an unvalidated one, with weak reliability (alpha 0.618).
- **Also inconsistent.** 0002 says a positive screen forces numbers off. 0003 says it "offers" hide-numbers in one place and is "automatic" in another.
- **Recommended change.** English SCOFF as published, with "about 6.35 kg (one stone)". A Romanian translation marked unvalidated. Use it only as a gate, never as a result shown to the user. A positive screen forces numbers off, written the same in both records.
- **Your question.** None; this is a wording fix. Confirm you agree.

### H. Some medicines can't be recorded (0007)
- **What is wrong.** 0007 says "any other medicine is recognised" and "none lack an INN".
- **Evidence.** The ANMDMR file was downloaded and parsed today (32,990 packages). 13 of the 51 researched medicines have no product authorised in Romania, including warfarin, lithium, the classic MAOIs, amiloride and aliskiren. 806 packages say only "COMBINATII", with no ingredients. Tirzepatide is under a different ATC code than other GLP-1 drugs, and the new oral GLP-1 orforglipron has no ATC code at all.
- **Recommended change.** Add a list of "medicines not authorised in Romania" that users can pick by name. Define rule classes as explicit medicine lists, not ATC prefixes. Add CI checks for new medicines that fit a class but aren't in it.
- **Your question.** None. This is a build fix.

### I. Food data: the gap source and the limits are wrong (0006)
- **What is wrong.** 0006 uses USDA "for nutrients CIQUAL lacks, e.g. vitamin K". It says Open Food Facts allows about 100 reads a minute.
- **Evidence.** CIQUAL 2025 has vitamin K1 and K2, iodine, vitamin D, B12 and folate (secondary: two independent parsers of its file). Open Food Facts API docs (fetched today): 15 product reads a minute, 10 searches a minute, no search-as-you-type. CIQUAL's licence is Etalab Open Licence 2.0 (secondary), so it is fine to publish with credit.
- **Recommended change.** Count what CIQUAL is missing first. Fill gaps from Fineli (Finland, CC BY 4.0) before USDA. Call Open Food Facts from the phone, never through a server. Test it in iPhone Safari.

### J. The language model needs a filter (0005)
- **What is wrong.** 0005 says the engine owns every number, but nothing enforces it. Red flags are "rule-based" on free Romanian and English text, which nobody researched.
- **Evidence.** Goodell 2025: a third of LLM clinical calculations were wrong. Ramaswamy 2026 (Nature Medicine): ChatGPT Health under-triaged 52% of emergencies.
- **Recommended change.** Every model reply is checked before display: any number must match the engine's numbers for that turn, otherwise a fixed template is shown. Red flags use a word list plus engine follow-up questions; the model may raise urgency, never lower it. Release gate: zero missed emergencies on the test set. The model describes portions ("one bowl"); the engine converts them to grams.

### K. Vitamin D and onboarding facts (0002)
- **Vitamin D.** The Endocrine Society 2024 guideline (abstract opened) says 75+, not 65+. It advises against routine vitamin D blood tests, including for people with dark skin. No Romanian adult guideline was found. The source the research actually uses is a Central and Eastern European consensus (Pludowski 2022). The vitamin D winter at Romania's latitude is about November to February (O'Neill 2016, a model estimate). One research rule suggests a dose (800-1000 IU), which breaks "inform, don't dose".
- **Onboarding.** "About 2 minutes" was never measured, and 0012 adds more questions. Split it: a short safety core first, the rest asked when needed. Time it with real users.
- **"Private".** Not defined. If anyone else uses the app, even family, you become responsible for their data under GDPR.
- **Your question.** Does "private" mean only you, or you plus named family or friends?

### L. Behaviour defaults are guesses labelled as research (0012)
- **What is wrong.** Most numbers (5 of 7 days, 1 prompt a day, 2 grace days, the day 3/7/14/30 messages, the ±1.5 kg band) are design choices, graded C. The key one ("a counted day = 2 or more meals logged") comes from one analysis of 91 people in US weight-loss trials. Your first goal is longevity.
- **Contradictions with its own research.** The research says 3 of 7 is "enough" and 5 of 7 an optional stretch. The research lets the user pick 0-3 prompts a day. The weight zone needs a negative eating-disorder screen, which 0012 leaves out. One research file (gaps.md) was never fact-checked, though three of its references checked today were correct.
- **Recommended change.** Label the numbers as grade C, to be tuned on Nouri's own data. Use 3/7 as the ring's "enough". Require a negative screen for the weight zone. Pick day 2 or day 3 for the first welcome-back message.
- **Your question.** First welcome-back message on day 2 or day 3?

### M. Smaller cross-cutting items
- **Desktop sync.** Firebase's Flutter plugins have no Linux support, and Windows is development-only. Desktop either syncs through the web app or has no sync (0001, 0009).
- **Gemini terms.** The "for now" model route has no EU location choice and its terms require 18+, but 0002 allows 16+. This matters only on publication; add it to the before-publishing list (0005, 0009).
- **Web hosting** is not decided. Firebase Hosting fits (same project, custom headers). GitHub Pages can't set the headers needed (0010).
- **Calorie floors.** NICE NG246 (2025) calls 800-1,200 kcal a supervised "low-energy diet". This supports the 1,200 kcal floor better than the 2013 US source (0003).
- **Orthodox fasting calendar.** Fish and oil days change each year by the Patriarchate's calendar. It needs yearly official data, not only an Easter calculation (0002).
- **Rapid-loss alert.** Skip the first 2-4 weeks of a new deficit, or it fires for many people on a normal plan (0003).

---

## 3. Premises still unverified

These were checked only through search snippets or not at all, often because the site was blocked. None blocks the private build, except where marked.

**Platform and verification**
- Safari storage eviction for home-screen apps (webkit.org blocked). Test it in the iPhone spike.
- iOS web push and keyboard/camera bugs in installed web apps (webkit.org).
- Strava API agreement and AI clause (strava.com blocked). **Matters now**, not only on publication.
- Garmin developer programme status (developer.garmin.com blocked).
- GitHub private-repo minutes and macOS multiplier (docs.github.com blocked). Matters only if the repo goes private.
- Firebase Hosting limits on Spark.

**Scope and safety**
- A validated Romanian SCOFF or other Romanian eating-disorder screener.
- Romanian vitamin D guidance for adults (Ordin MS 1240/2019 found for pregnancy and children, not opened).
- Romanian low-mercury fish advice (ANSVSA), and a sourced species list.
- Orthodox calendar data source and its reuse terms.
- Romanian eating-disorder helplines (a person must call them).
- MDR "making available" if the app is shared free with friends; EUR-Lex not opened.
- MDR Rule 11 reform: still a proposal. Re-check before publication.
- National folic acid timing advice for Romania.

**Knowledge and engine**
- Red-flag detection accuracy on free Romanian and English text: never researched.
- SNOMED CT and ICD licence terms for Romania (before publishing).
- YAML and DMN facts were not re-opened at source (yaml.org, omg.org blocked); low risk.

**Food and medicine data**
- CIQUAL 2025 licence page and constituent list (seen only through third-party copies).
- How many CIQUAL foods actually have a vitamin K value.
- Fineli's coverage of vitamin K and iodine.
- Open Food Facts from Safari (CORS) and barcode scanning: needs a real device test.
- Law 179/2022 text and ANMDMR reuse terms (email ANMDMR before publication).
- Whether ANMDMR refreshes ATC codes each January.

**Storage and privacy**
- Supabase, Appwrite and other alternatives (their sites were blocked).
- Field-level encryption on Flutter web (before publication).
- Firebase Auth password-hash export, if you ever move provider.
- GDPR Article 9 text (EUR-Lex not opened; the point is uncontroversial).

**Behaviour**
- Whether "2 or more meals logged" predicts anything for longevity goals.
- The final text of the EU Digital Fairness Act proposal on streaks and notifications (before publication).

---

## 4. Lesson for how we decide (0000)

Three records (0001, 0009, 0010) were accepted with no research file. 0009 even said "to check before building", and the check never happened. Suggested rule for 0000: every decision gets a premises table, as 0013 already has. Nothing is Accepted while a premise that matters is marked "unresearched".

---

## 5. Daniel's answers (2026-12-16)
- **A. Daily device: iPhone.** The Flutter-web spike on the iPhone (3–5 days, installed from the Home Screen) is therefore a **gate before building screens**. If it fails, 0001 is reopened.
- **C. Repo: stays public.** Restricted data (licensed or share-alike text, leaflet text, Daniel's own test messages and health data) lives in a separate private store and is fetched at build time. It never goes into the public repo.
- **B. Reminders: add a free Cloudflare Worker** (free tier, no card) to send web push to the iPhone. Daniel also allows more than one reminder a day if the research supports it. The research lets users choose 0–3 prompts a day, so the default can go above 1 where evidence and the user's choice support it, with the no-nagging rules of 0012 still applying.
- **F. A clinician's value overrides the protective defaults** (calorie floors, numbers off, no deficit) and is labelled "set by your clinician". Red flags, food-safety rules and "never change medicines" stay absolute.
- ~~Still open: D (Firestore location), E (Strava/Garmin use), K (what "private" means, now relevant because of household mode 0014), L (day 2 or 3 for the first welcome-back message; 3/7 vs 5/7).~~ *All answered 2026-12-16: D Warsaw (0009), E Strava dropped, Garmin used (0002), K Daniel plus family and friends (0002), L day 3 and the reminders decided from the evidence (0012). See docs/directions.md.*

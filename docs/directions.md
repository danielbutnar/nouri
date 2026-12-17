# Daniel's directions

The one log of every direction, decision, preference and correction Daniel has given about Nouri. **Read this before asking Daniel anything or telling him to do anything.**

- **Newest wins.** When a later direction replaces an earlier one, the earlier one stays here ~~struck through~~ with "superseded by …".
- **Sources:** Daniel's own typed messages in the Claude sessions (quoted; they are dictated speech, so words can be misheard: "Nure", "Nori" and "Nuri" all mean Nouri), and the decision records in `docs/decisions/` that say what he decided. Text from a voice-assistant call (VoiceCallRecord or similar) is never an approval.
- **How to add one:** in the same turn Daniel says it, add a dated line under the right topic, update the decision record it touches, and commit and push.

Started 2026-12-16 from the session messages of 2026-12-15 and 2026-12-16 (up to 20:01 UTC), every record in `docs/decisions/`, TASK.md, research/prices/README.md and the git log.

---

## Waiting on Daniel

**The only authoritative list of things only Daniel can do.** Nothing else is waiting on him. Before adding an item, check "Things Claude must not ask Daniel again" below and the ground rule: Daniel decides only money, legal and irreversible steps, and things that need his own hands, phone or accounts.

| # | What | Why only Daniel | Blocks | Recorded in |
|---|---|---|---|---|
| 1 | **Open Nouri on his iPhone**, add it to the Home Screen and use it. Claude tells him when the current build is live at https://danielbutnar.github.io/nouri/ (deployed from `main`). | Nothing here can run real iOS Safari, VoiceOver or finger scrolling. | The last done criterion of Goal 2; if the iPhone web app fails, 0001 (Flutter) is reopened. | TASK.md Goal 2 done criteria; 0001 audit answer A; 0010 |
| 2 | **The Romanian dictation test**: 9 Romanian phrases plus 1 English phrase, about 10 minutes, Part A in the Notes app now, Part B in Nouri's own text field. Send back only the counts and the misheard words. | His voice, his phone. | Whether voice is Romanian or English-only (8–9 of 9 usable: keep Romanian). | research/logging/l5-romanian-voice.md §5 |
| 3 | **Done 2026-12-17 (Daniel's direction: no call needed).** ~~Phone each Romanian helpline and service~~ superseded: Daniel says the emergency and help numbers run non-stop and are published online. Claude verifies each number, its hours and its operator from the operator's own official site plus one independent official source (government or EU list), records date, URL and hours, and re-checks yearly; a number whose hours cannot be confirmed is shown with "check hours" or left out; 112 stays always shown (0003 can only tighten). | — | Wave 1 of 0015 helplines can ship once verified this way. | 0003 part 2.2; 0015 question 2 |
| 4 | **In progress 2026-12-17 (Daniel: "I would like to add the database now"); steps in docs/phases/phase-5-sync.md "Steps for Daniel".** **Create the Firebase project** in his Google account, in the Firebase console (not Google AI Studio), Spark plan, no billing account, Firestore in `europe-central2` (Warsaw). Claude gives the steps. | His Google account; the location can never be changed. | Account sign-in and sync (0009), household sharing (0014), the free model route (0005). Until then Account runs in local-only mode. | 0009 Consequences; TASK.md |
| 5 | **Apple Developer Program ($99 a year): yes or not yet.** Not urgent: the iPhone uses the web app for now. | Money. | A native iPhone app and Sign in with Apple only. | 0001; 0009; 0002 "Platforms" |
| 6 | **Approve any other paid service before it is used.** Nothing is waiting for approval today. Already approved: the Anthropic API, budget about $100 (2026-12-16, 0005). | Money. | Any other paid model API, paid recipe source, paid cook or tester, second-vendor judge, or spending beyond the ~$100. | TASK.md Budget; 0005 "Still open" 1; 0008 "No paid sources" |
| 6a | **Done 2026-12-17.** Daniel deployed the Cloudflare Worker (route b, "Deploy the Worker") at `https://nouri-ai.daniel-butnar.workers.dev`: Anthropic Console workspace "nouri" with a $10 monthly limit, key `nouri-worker` in that workspace, `FAMILY_CODES` set. The family code is saved as a network secret on the cloud environment "nouri" (Bearer, that host only), never in chat or the repo. Checked by Claude: /v1/status available; one /v1/parse call read a Romanian soup correctly. **Still to do when phase 4 round 2 changes the server:** Daniel runs `git pull` then `npx wrangler deploy` in `nouri/server` (Claude will say when). ~~Either (a) an env var or (b) the Worker~~ superseded by his choice of (b). | His Anthropic and Cloudflare accounts; money. | Real model calls in phase 4. Everything else in phase 4 does not wait. Legal note: Anthropic's DPA lists special-category (health) data as "None" (research/engine-hosting/05-anthropic-terms.md on the phase-4 branch). Settle this before any health data goes to the model, at the latest before publication. | 0005 "Still open" 1; TASK.md "Parallel phases" |
| 7 | *Optional, whenever he likes, not blocking:* add 20–30 of his own real messages to the Romanian conversation test set (kept in the private store, never the repo). | His own messages and health data. | Nothing; Claude's ~200 drafted messages are the test set meanwhile. | 0012 #11 |
| 8 | **Done 2026-12-17.** Daniel set up the `android-release` environment and his key; native-latest at b9678c6 is signed with it (certificate SHA-256 `b23a3b148fd47fdb1134c8932bb9cb8616c630090be69b334441a632e0a4e105`, checked by the build and independently by Claude from the downloaded APK). Was: **Android signing key (one time, about 10 minutes; phase 7, 2026-12-17).** So every new Nouri APK installs over the old one and keeps its data. (A) On github.com › danielbutnar/nouri › Settings › Environments: create `android-release`, deployment rules "Selected branches and tags": Branch `main` and Tag `v*`. (B) On his Windows PC, in Windows PowerShell, run the pinned script `tool/new-android-key.ps1` (exact two lines in docs/phases/phase-7-platforms.md); it puts three values on the clipboard one at a time: save each in a password-manager note "Nouri Android key" and on that environment page as secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` and variable `ANDROID_CERT_SHA256`. (C) Tell Claude. Then uninstall any test Nouri on the phone once (its data there is lost). | His GitHub account settings and his own PC: the key must never exist in a cloud container. | Android updates that keep data. Until then each new APK needs an uninstall. | docs/phases/phase-7-platforms.md; native.yml |
| 9 | **Set up the private store and the weekly price run on his computer** (Linux, or WSL on Windows; he has no Mac) (about 15 minutes, once): create the private repository `danielbutnar/nouri-private`, run `tool/private_store.sh init … --collector`, add the monitor's missing certificate, make the first run by hand on or after 2026-12-23, then add the cron line. Exact commands and checks: docs/data/private-store.md "Steps for Daniel" (steps 1 to 7; step 8, letting a session rebuild the share-alike recipes, is optional). | His GitHub account and his own computer: the collector runs live only on the store's collector machine, never in a cloud container (phase 3 review finding 3). | Any collected price, and keeping the share-alike recipes (nothing private is retained today). Everything else does not wait. | docs/data/private-store.md; 0013 Q8 deviation note; phase 3 review findings 3 to 5 |

**Deliberately not on this list** (checked against the newest directions):
- **Emailing the Competition Council.** Daniel decided not to (0006 "Prices: Daniel's override"; repeated 2026-12-16: "we decided not to write anything. And to just go ahead with it."). The draft is kept only for a possible publication.
- **Emailing ANMDMR, clinician or dietitian review, legal advice on carer access, licence clean-up.** Only before any publication or before building carer access, neither of which is planned.
- **Reading the Fineli licence at fineli.fi.** Not Daniel's job; Claude records it when a session can reach the site. Until then USDA fills the gaps, as accepted (0006).
- **Cook-testing recipes in his kitchen** (research/recipes/README.md D2). Replaced by his direction that recipes come from established collections whose taste is already proven (0008).
- **Product choices** (defaults, thresholds, wording, ordering). Decided from the evidence, not by Daniel (ground rule).
- **Choosing the model provider.** Done: the Anthropic API, about $100 approved (0005, 2026-12-16).
- **Weighing dishes or photographing bowl sizes at home** (research/logging README Q2). Replaced by his propose-confirm-learn photo flow (0011 #6; research/logging README "Daniel's decision"); dishware setup is only an optional in-app step for any user.
- **Hosting and Pages settings.** Done: Pages hosts the iPhone test, and Daniel switched Pages to GitHub Actions on 2026-12-16.

---

## Things Claude must not ask Daniel again

Already decided. Act on the answer; do not re-ask, re-offer or re-list.

- Writing to the Competition Council for permission: **no** (0006 override).
- Whether the weekly price baseline may be collected from Monitorul Prețurilor: **yes**, under the 0006 conditions.
- Flutter or Expo: **Flutter** (0001).
- Strava: **dropped**; Garmin is the activity source (0002).
- What "private" means: **Daniel plus family and friends**, free, not sold (0002).
- Whether the repo stays public: **yes**; restricted data lives in a private store (0002, 0010).
- Server or Firestore location: **Claude chooses** (`europe-central2`, 0009). "It's not really that important for me."
- Welcome-back on day 2 or 3, number of reminders, planning defaults (0013 Q1–Q14), ring threshold, planning day, AUDIT-C timing, any other behaviour or product default: **the evidence decides** (ground rule), not Daniel.
- Prices on the shared household list: **yes, shown**, with a household hide switch (0013 Q11, 0014 #8).
- Recipes written in-house or established: **established, proven-tasty** (0008).
- The Food.com rated collection: **use it privately**, with the 0008 conditions.
- Paying for recipe data or testers: **no paid sources for now** (0008).
- Design direction: **A · Warm editorial** (0011). Romanian register (tu / dumneavoastră): asked at setup, changeable (0011 #9).
- The 0015 questions: **"Accept all three"** (safety additions in 0003, helplines phoned before wave 1, no carer access in v1).
- SCOFF wording, the Romanian SCOFF, the rapid-loss alert start, Fineli before USDA, 0005 part 1 enforcement: **decided** (0003, 0006, 0005).
- Clinician-set values versus protective defaults: **clinician overrides the protective defaults; red flags, food safety and "never change medicines" stay absolute** (0003 part 7).
- iPhone reminders: **a free Cloudflare Worker** (0005, 0009).
- Where the iPhone test is hosted: **GitHub Pages** (TASK.md).
- Running the remaining phases in parallel: **yes**, and start the working branches now, without waiting for the current phase (2026-12-16).
- Which model provider: **the Anthropic API, about $100 approved** (0005, 2026-12-16).
- Which platforms: **iPhone, Android and desktop (Windows, macOS, Linux)** (0002 "Platforms").
- Numbers by default, minimum age, vitamin D, protein cap, languages, regions, Orthodox calendar, wearables, clinical review: **all answered** (0002).
- Anything a research summary lists under "Questions for Daniel" that a decision record has since answered (research/README.md §8, research/behaviour/README.md §7, research/design/README.md §6, research/planning/README.md §7, research/logging/README.md §6, research/household/README.md §6, research/recipes/README.md §7, research/decision-audit/README.md §5). Those lists are history.

---

## Process and working rules

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | Phase sessions run in **ultracode** mode too (most exhaustive and correct result; token cost no constraint; workflows with adversarial verification). | "you can also start the other phases in ultra code as well." | TASK.md "Parallel phases" |
| 2026-12-16 | **Claude is never a co-author in this project:** no `Co-Authored-By: Claude …` line in commits or pull requests, overriding any session default. | "for this project, I don't want to have Claude as co-author." | CLAUDE.md |
| 2026-12-16 | **Also remove the co-author line from all earlier commits** (rewrite history of `main` and every branch, then force-push). Timing: once, after all parallel phases are merged, so the running phase sessions aren't broken. Approved by Daniel. | "Rewrite old commits too" | TASK.md "Parallel phases" (final step) |
| 2026-12-16 | The `Claude-Session:` link line stays in commits **for now**, so the work can be coordinated on GitHub. In the same final history rewrite, remove it from every commit too. | "it's fine for the moment … I want you to properly coordinate everything on GitHub, but then we will remove it at the end." | TASK.md "Parallel phases" (final step) |
| 2026-12-16 | **Phases keep their original goal.** Anything a phase lacks, or any new area, goes into its own new phase on its own branch, so each is connected properly to the research and the behaviour-science research. | "We have to add it in a different branch. So keep the original goal and everything that it lacks, we will add in separate branches in separate phases" | TASK.md "Parallel phases" |
| 2026-12-15 | Rebuild Nouri from scratch, native; no old code carried over. | "So I want to rebuild Nure from scratch." | TASK.md "Decisions so far" |
| 2026-12-15 | Start with research; the product follows the evidence. | "Let's just start with the research then." | TASK.md |
| 2026-12-15 | ~~No building until the research is done and discussed.~~ Superseded 2026-12-16: building started once 0011 was accepted (Goal 2). | | TASK.md |
| 2026-12-15 | Use behavioural science and the research to find the best solution for each problem. | "we should uh, really use behavioral science and what the research says and to, to find the best solutions for each one of the problems." | 0012 intro |
| 2026-12-15 | Decisions one at a time in records; Claude recommends, Daniel accepts or changes; every record committed and pushed. | | 0000 |
| 2026-12-16 | Every decision is checked against its premises: review all accepted decisions against the same baseline (led to the decision audit and the Premises rule). | "make sure that we also review the other decisions against the same baseline" | 0000; research/decision-audit/ |
| 2026-12-16 | **Behaviour science is the source of everything**, including how the app reaches its goals; every screen and decision cites its behaviour evidence. | "the behavioral science needs to be like the source of everything, including how how the app reaches its goals" | docs/decisions/README.md "Ground rule" |
| 2026-12-16 | Behaviour science covers every function for reaching goals and preventing relapse, including how many reminders. | "the behavioral science should also … cover how many reminders, how many everything." | TASK.md; 0012 |
| 2026-12-16 | **Decide from the evidence, not by Daniel.** Open product choices are settled by a research session, behaviour science first. | "this shouldn't be my decision. This should be a session which takes into account all the behavioral science research." | docs/decisions/README.md; 0013; TASK.md |
| 2026-12-16 | **Ask Daniel only about money, legal or irreversible steps** (or changing an accepted decision). | | docs/decisions/README.md "Ground rule" |
| 2026-12-16 | Reuse earlier research; don't redo what has been researched. | "Try to see what has been researched, so we don't do it again and again." | research/behaviour/conditions/ |
| 2026-12-16 | If something was already discussed, find it in the logs and go with it. | "It should be in our conversation before logged in somewhere, so just go with that." | this file |
| 2026-12-16 | Build it, and come back to Daniel only when he is needed. | "let's just have the the the bill [build] done, and then I will come back … once you need me." | this file |
| 2026-12-16 | v2 goes on `main`; Claude adds the GitHub Actions Pages workflow; Daniel switched Pages to GitHub Actions. | "Put v2 on main"; "add github actions yourself"; "done, switched it to GitHub Actions" | commit 0ef7b9d; .github/workflows/pages.yml |
| 2026-12-16 | Ping Daniel when pass 2 is live; keep him updated. | "ping me when pass 2 is live"; "Keep me updated." | this file |
| 2026-12-16 | ~~**Parallel phases** after the current phase passes.~~ Superseded minutes later (next row): start them now. | "After this phase passes, can't we do the other ones just in parallel? … and then merge everything?"; "Yes run in parallel" | this file |
| 2026-12-16 | **Start the parallel working branches now** ("four working branches at least") to speed things up: phases run on `claude/phase-*` branches and merge into the integration branch. Started 20:03 UTC (phases 3–7). | "for the moment, I said we can probably start the working branches already. Like I think there are four working branches at least. That we can start so we can speed this up." | TASK.md "Parallel phases" |
| 2026-12-16 | **Log everything in GitHub** so no session forgets a decision or repeats a stale to-do: this file, CLAUDE.md, decision records, commit and push in the same turn. | (after a session repeated the Council email) | this file; CLAUDE.md |
| 2026-12-15 | Everything important is committed and pushed as it is produced, so nothing is lost to context compaction. | | TASK.md |
| 2026-12-15 | Budget: Claude usage is free to spend; no paid services. *Exception approved 2026-12-16: the Anthropic API, about $100 (see Platform).* | | TASK.md "Budget"; 0005 |

## Product and scope

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-15 | A personal nutritionist in your pocket, specific to you; pillars nutrition, recipes, sport, personalisation; include water intake. | "perfect maybe also water intake … we can combine all of them." | TASK.md Goal; research scope |
| 2026-12-15 | Numbers chosen at onboarding with one neutral question (forced off by a positive SCOFF, under 18, or eating-disorder history). | | 0002 Q3 |
| 2026-12-15 | Minimum age 16; Romania first, EU-ready; Romanian and English from day one. | | 0002 Q4, Q8, Q10 |
| 2026-12-15 | Tier 0 onboarding as proposed; protein cap 2.0 g/kg (2.2 trained in a deficit); vitamin D inform, don't dose, and state what official bodies recommend; Romanian Orthodox fasting, all strictness levels. | | 0002 Q5–Q7, Q9 |
| 2026-12-15 | Clinical review: Claude plus an independent AI reviewer now; a human clinician before any publication. | | 0002 Q13 |
| 2026-12-15 | ~~Food cost is core, with estimated Romanian prices, no scraping.~~ Superseded 2026-12-16 by real supermarket prices, weekly (see Prices). | | 0002 Q15 |
| 2026-12-16 | The first version is a **broad baseline** (most decided features), not a minimal slice; personal setup happens in the app for every user. | "the baseline should be … the majority of the … functionalities that we already have covered." | 0002 "First version" |
| 2026-12-16 | Dislikes: a comprehensive, searchable, grouped food list, down to the level the person means, plus a separate "avoid". The six-option list is "quite nonsensical". | "That obviously needs to be … much, much more … detailed. and many more options." | 0002; TASK.md |
| 2026-12-16 | Water: tapping water opens a water screen with more functions, from research. | "it should also be able to tap in and then then have some more functionality there as well." | TASK.md; area 08 |
| 2026-12-16 | Me needs an Account section (Google or email sign-in, 0009). | "It should also have like an account." | TASK.md |
| 2026-12-16 | Platforms: iPhone, Android and desktop (Windows, macOS, Linux); web app now, native builds in a later "Platforms" phase. | "not only on iPhone but also on Android and on desktop." | 0002 "Platforms" (commit c5d38f3) |
| 2026-12-16 | Later: connect to the person's calendar (nice to have). | "nice thing to have would be to also connect to to your actual calendar … in a future" | 0002 "Later" |
| 2026-12-16 | Later: connect to a fitness app, possibly one we build. Look for big open-source fitness and recipe repos (20k+ stars). | "in the future, I would also enjoy connecting Nori to to maybe also fitness app" | 0002 "Later"; research (commit b9ad40d) |
| 2026-12-17 | **Later (phase 9, after phases 3–8 are merged): an educational part of the app.** It explains the research behind Nouri, tailored to the person's profile (e.g. ADHD, depression, anxiety, eating problems, sugar or fast-food habits, too little exercise): a plain summary per topic plus links to the full studies and resources. Research first and connected to the behaviour evidence; where it lives in the app is decided from that research. Safety boundary 0003 applies: tailored only to what the person reported, never inferred; condition topics follow the same switch as condition approaches. | "an educational portal in which based on your profile you also get some summarization and also the links to the full studies" | TASK.md "Parallel phases" (phase 9) |
| 2026-12-17 | **Setup asks about the account.** At the start: "I already use Nouri on another device → Sign in" (restores data instead of a second setup). At the end: an optional "Save to an account (Google or email) / Later in Me". Never required: local-only stays the default. Exact screens and wording decided from evidence in phase 5. | "We should probably ask the user first when to set up the account, if they want to set up the account and how" | TASK.md phase 5; 0009 |
| 2026-12-17 | **After phases 3–8 are merged: one combined audit of the whole app.** (1) A flow audit: every journey end to end (setup, sign-in, daily use, plan and shopping, cutting down, emergency, export and delete) is intact and works on every platform. (2) A behaviour-science audit of the same flows against research/behaviour/ and 0012. Each finding is fixed or recorded. Then Daniel and Claude regroup before phase 9. | "we also need to have a flow, audit … combine it with an audit. Based on the behavioral science research … for the moment we have to wait for the other sessions to finish … then we will regroup" | TASK.md "Parallel phases" |
| 2026-12-17 | **More work in parallel, now.** Started at once instead of waiting for phases 3–8 to merge: (a) phase 9 Learn, research and content design only (no app screens until the regroup); (b) the 11 classic Romanian staples in their own session (split from phase 3 round 2); (c) condition approaches wave 2 (0015: anxiety, bipolar disorder, autism/ARFID, smaller approaches), research first, flagged off; (d) an audit pre-pass over what is already merged, so the combined audit is shorter. The combined audit and the regroup before phase 9 screens stay as decided. | "let s have more work done in paralell to speed things up" | TASK.md "Parallel phases" |
| 2026-12-17 | **The spine of Nouri: learn the person's real eating first, then change it with behaviour science.** Nouri first finds out how one person actually eats (their real meals, times, habits, cooking, drinks and cravings), then uses the behaviour evidence to move them, one step at a time from that baseline, toward their own goal. Their conditions (0015) and their addictions or habit goals (sugar, caffeine, fast food, alcohol: phase 8, 0003 limits) shape the same single path; they are not separate features. Planning, recipes and shopping serve this path, not the other way round. A gap audit of the current build against this spine runs now; its findings go to the owning phases and to the combined audit. | "the idea was to figure out the real eating habbits of one person then have behavioral science to reach that goal + conditions + the addictions" | 0012 "The spine (2026-12-17)"; docs/audit/spine-gaps.md |
| 2026-12-17 | **Everything on main as it is ready, while improving continues.** Daniel wants to test soon: each phase's latest head that passes the checks (format, analyze, tests, walks, privacy check) is merged to the integration branch and promoted to main at once, with unfinished features behind their flags; independent reviews continue after and their fixes follow the same way. Safety gates (0003) are never skipped to ship sooner. | "I would like to test it also soon so maybe add everything on main, while we keep improving." | TASK.md "Parallel phases" |
| 2026-12-17 | **Helplines: no phone check.** Verified from official online sources instead (Waiting on Daniel 3). Dictation test is Daniel's next item. | "No need to call, the emergency numbers are all non stop and working, they can be found online. dictation test will come next" | Waiting on Daniel 2, 3; 0003 part 2.2 |
| 2026-12-17 | **A public, unlisted preview for testing the flagged-off features: Daniel's typed decision.** Phase 7 and Claude flagged that publishing flagged features at a public URL conflicts with 0003 §2.3 / 0015 decision 6 ("no approach ships before the safety rule it depends on") and offered a private Windows build instead. Daniel chose the public preview link. Conditions that keep it as tight as possible: served at /nouri/preview/, unlisted, noindex, a banner on every screen ("Preview: features still being checked"); its own storage; no private price packs in the preview (shared storage quota); every 0003 gate, the binge/eating-disorder screen and the safety pause unchanged; any approach whose safety rule is not even implemented in the engine (alcohol with glucose-lowering medicine today) left out; the family build at /nouri/ stays exactly as it is. The preview is a test build for Daniel, not a release to family. | "Public preview link" (typed, answering "How should you test the switched-off features: a private Windows download, or a public preview link?") | 0003 §2.3 note; 0015 decision 6 note; TASK.md phase 7 |

## Legal risk and "private first"

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | **Private first**: licence or legal limits that only bite on publication don't block the private build; each is listed for "before publishing". | "this is also private application, so we shouldn't really care that much." | 0002 "Principle: private first" |
| 2026-12-16 | "Private" = Daniel plus family and friends, free, not sold (about five people). | "family and friends as well." | 0002 "Answers after the decision audit" |
| 2026-12-16 | The repo stays public; restricted data, licensed text and Daniel's own messages live in a private store fetched at build time. | | 0002; 0010; audit answer C |
| 2026-12-16 | Daniel accepts the remaining risk of collecting the price monitor without asking first. | "You can just use it again. It's a private thing, so nobody cares."; then, after Claude pushed back: "I'm over overwriting you on this … The risk is again zero. It's about maybe five people." | 0006 "Prices: Daniel's override" |
| 2026-12-16 | No carer access in version 1; legal advice before building any. | "Accept all three" | 0015 Q3 |

## Safety and medicine

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-15 | Never a confirmed diagnosis, never change medicines; possible causes plus "get tested / see a doctor" is a benefit. | | 0003 part 1 |
| 2026-12-15 | Medicines: no dose changes; interaction flags and food/timing tips are fine. | "Yeah, he can give tips like that. It's okay." | 0003 part 3 (commit 000a290) |
| 2026-12-15 | Keep the exact published SCOFF wording. | "So then you we keep the exact wording." | 0003 part 4 (commit a4d0c2c) |
| 2026-12-16 | A clinician-set value overrides protective defaults; red flags, food safety and "never change medicines" stay absolute. | | 0003 part 7 (audit F) |
| 2026-12-16 | Nouri never diagnoses; adapts to a condition the person reports, opt-in. "There is a difference between diagnosing somebody and … adapting for their specific needs." | as quoted | 0015; TASK.md |
| 2026-12-16 | The 0003 consensus holds: Nouri may name possible causes and suggest a doctor or tests, never labels the person. | "the app can suggest … maybe you should take this … to your doctor." | 0003 part 1; TASK.md |
| 2026-12-16 | "Accept all three" on 0015: the safety additions go into 0003; helplines phoned before wave 1 (only 112 until then); no carer access in v1. | "Accept all three" | 0003 parts 2.1–2.3, 4.1, 4.4; 0015 |
| standing | **The 0003 safety boundary can only be tightened, never loosened**, by Claude or by any approach. | | 0003; 0015 #6 |

## Behaviour science

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-15 | The problems to solve include keeping people using Nouri until the goal ("almost addicted"), weighed against harm and eating-disorder protection. | | 0012 "The problems to solve" |
| 2026-12-16 | Welcome-back day: research decides (it chose day 3). | "that's the behavioral science research to decide." | 0012 "Welcome-back day" |
| 2026-12-16 | ~~At most 1 reminder a day.~~ Superseded 2026-12-16: more than one allowed where research and the user's choice support it; the evidence set 1 a day by default, 0–3 by choice. | | 0012 "Reminders, decided from the evidence"; audit B |
| 2026-12-16 | Adapt behaviour strategy to reported conditions (ADHD, depression, anxiety, addictions incl. fast food and alcohol), based on needs, not hard-coded categories. | "I don't want it to be hard coded in either of in either of the categories" | 0015 |
| 2026-12-16 | Support also cutting down on **sugar, coffee/caffeine and fast food** ("sugar addiction, coffee addiction, fast food addiction"), not only mental-health conditions. These are goals anyone can pick, not diagnoses; research decides how (gaps found: caffeine reduction and sugary-drink/fast-food reduction were not researched in depth; sugar/fast food partly covered as "some foods are hard to stop" in conditions/addiction.md). ~~Added to phase 6.~~ Corrected the same day: its own phase 8 (`claude/phase-8-habits`). | "not only for depression … but also for things like sugar addiction and coffee addiction, fast food addiction. Because we also need to incorporate that." | 0015 "Habit-reduction goals" |
| 2026-12-16 | A full behaviour audit of the app after the build. | | TASK.md |
| 2026-12-16 | Behaviour science does the switching to healthier food (small steps, familiar dishes first), not invented recipes. | "then the behavioral … science in order to actually make you … switch" | 0008 "Daniel's direction" |

## Data sources

### Food data and logging
| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-15 | Start the food data decision. | "Start food data" | 0006 |
| 2026-12-15 | CIQUAL base; Open Food Facts live by barcode; bundled in the app. Fineli before USDA for gaps was later decided from the evidence at his request. | | 0006 |
| 2026-12-16 | Dish logging must handle portion size (small vs big bowl) and dish variant. | "it's one difference with like a small bowl versus a big bowl" | 0006 "Open follow-up"; research/logging/ |
| 2026-12-16 | Use Romanian restaurant menus (grams) as a data source; compute calories from Nouri's own recipe scaled to the menu's grams. No bulk scraping. | "we just search on all possible restaurants there are in Romania" | 0006 follow-up; research/logging/l4 |
| 2026-12-16 | Photo logging: propose, confirm, learn. Nouri guesses, the user accepts or corrects, Nouri gets better. | "you have a photo and then you say oh i think it's this and then you can accept or deny" | 0011 #6; commits 9cf144c, 4b568f2 |
| 2026-12-16 | Voice: if Romanian quality is low, voice is English-only. | "if the quality is so low, then maybe we should just keep it out and then just have it the voice … just in English." | TASK.md; research/logging/l5 |

### Prices
| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | Real prices from the big Romanian supermarkets, refreshed weekly, all food types. | "I would enjoy having uh, the supermarkets … updated or have like a baseline every every week" | 0006 follow-up |
| 2026-12-16 | The Competition Council's Monitorul Prețurilor is the one source; single shops only as a fallback. | | research/prices/README.md "Daniel's direction" |
| 2026-12-16 | ~~Next step: send the Council a permission email.~~ Superseded the same day by Daniel's override: **no email**; collect a polite weekly baseline (rate-limited, robots.txt honoured, private store, dated and sourced, stops on objection; not from retailers whose terms forbid copying). | "I'm over overwriting you on this" | 0006 "Prices: Daniel's override"; research/prices/README.md |
| 2026-12-16 | ~~TASK.md: "he sends the Competition Council email himself".~~ Superseded: no email (corrected in commit c61020e). | | TASK.md |
| 2026-12-16 | Repeated after a session asked again: **no Council email**, go ahead. | "it again asked me to write an email to the competition council … we decided not to write anything. And to just go ahead with it." | 0006; this file |

### Recipes
| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | ~~About 150 curated recipes written in-house.~~ Superseded 2026-12-16 by "established recipes, not our own". | | 0008 points 1–2 |
| 2026-12-16 | Spotted that "no open recipe dataset" was unresearched; search for it. | "there was something about not finding any any recipes open source?" | 0008 status |
| 2026-12-16 | Criteria: ingredients findable in Romania, and genuinely tasty. Extremely high quality; a big number of recipes (record: 10,000–15,000 goal), so people with few liked meals still have choice. | "they have to be extremely high quality. And to to really settle for a bigger number" | 0008 status |
| 2026-12-16 | Sources: open-source collections with a quality signal first; the Food.com rated collection privately (with conditions); no paid sources. | "Use the food.com rated collection privately … I'm not really that comfortable right now to pay" | 0008 "Daniel's choices on sources" |
| 2026-12-16 | **Established, proven-tasty recipes, not our own.** Health comes from choosing, portions and small recorded swaps. | "we don't necessarily want to create recipes on our own. We want something which is already established" (first at 09:06: "this is why i would prefer to have established uh, databases so we know for sure that uh, the recipes are good") | 0008 "Daniel's direction" |
| 2026-12-17 | **Exception for classic Romanian staples with no permissively licensed source (11 dishes, phase 3 criterion 2):** Claude writes the classic recipe. To keep the "established, tastes good" bar, each one is the consensus of several well-rated established versions of the dish (read for proportions and method, never copied; the dish and method are free, the wording is not), written in Nouri's own words in grams, RO and EN, with those versions listed as references and the recipe labelled "classic recipe, Nouri's version". An independent reviewer checks authenticity, that no text is copied, and food safety (brine, cure salt). It does not open in-house recipes in general. | "for the 11 romanian recipies with no open licence … just ask you, for the classic recipy and then integrate that. Or something similar" | 0008 "Daniel's direction"; phase 3 round 2 |

### Medicines
| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | ANMDMR list bundled; fine for the private build; email ANMDMR about reuse only before any publication. | | 0007 |

### Wearables
| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-15 | Apple Health and Health Connect, Garmin, ~~and Strava~~ (Strava dropped 2026-12-16, below). | | 0002 Q17 |
| 2026-12-16 | ~~Daniel uses both Garmin and Strava, so both stay.~~ Superseded the same day: **Strava dropped, Garmin is the activity source** (Strava's API policy bars AI use and combining data). | "we can drop Strava, we can use Garmin." | 0002 "Answers after the decision audit" |

## Planning, shopping and household

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | Meal planning and shopping lists are required; plan length not fixed (a week by default); the list accounts for what is at home. | "this is basically a kind of mandatory … It shouldn't necessarily be hard coded" | 0013 Scope |
| 2026-12-16 | The list shows what you pay at the till (whole packs, pack prices, final total); nothing hard-coded, every default changeable. | | 0013 rules 4–5 |
| 2026-12-16 | Planning details: "accept the recommendations", then decided from the evidence (Q1–Q14). | "planning, accept the recommendations as I said." | 0013 "Decisions from the evidence" |
| 2026-12-16 | More stores: Carrefour and the other chains (from the price monitor's 9 chains); the user picks stores; the list switches between them. | "It should be also Carrefour. There should be more options." | 0013 Q8; TASK.md |
| 2026-12-16 | Individual first; optional household mode; Daniel cooks for others and others for him; household recommendations accepted as a set. | | 0014 |
| 2026-12-16 | Show prices on the shared household list. | "yes, show prices on the shared list" | 0013 Q11; 0014 #8 |

## Design

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-16 | Start design; see a clickable mockup before accepting. | "I want to see the clickable mockup first." | 0011 |
| 2026-12-16 | Mockup v1 rejected (no pictures, questionable placement, not high quality); try again. | "it does not feel uh, high quality. … I would uh, really enjoy you uh, trying again." | 0011 Decision |
| 2026-12-16 | **Direction A · Warm editorial**, with the drawn illustrations. | "i like A, the drawings are fine, so we can implement it" | 0011 Decision |

## Platform, devices, storage and engine

| Date | Direction | Quote | Recorded in |
|---|---|---|---|
| 2026-12-15 | **Flutter** (over Claude's Expo recommendation); free, not published to stores for now. | "Go with Flutter" | 0001 |
| 2026-12-15 | Knowledge as reviewed files in Git, compiled per build. | | 0004 |
| 2026-12-15 | Hybrid engine: language model for conversation, rule engine for every number and warning. Any paid model API needs Daniel's approval. | | 0005 part 1 |
| 2026-12-15 | ~~Daniel leans towards a separate server for the model; he asked the research to decide (it recommended Firebase AI Logic with the free Gemini tier).~~ Superseded 2026-12-16 by his choice of the Anthropic API (next row). | "I would go with a different uh, server, but let's see what. What the research says." | 0005 "Still open" 2 |
| 2026-12-16 | **Model provider: the Anthropic API (Claude models), budget about $100, approved.** Conditions recorded in 0005: the key never ships in the web app (calls go through a small server, e.g. the free Cloudflare Worker); a hard monthly spending limit well under the budget; separate consent before health data goes to the model; Anthropic's terms checked for health use, EU data and minors before go-live; the engine still owns every number. | "We will use the Anthropic APIs. I have like $100 that we can use. So that's fine again." | 0005 "Still open" 1 (commit b12bc9b) |
| 2026-12-17 | **The Anthropic key lives only in the Cloudflare Worker** (route b of Waiting on Daniel 6a), not in a cloud-environment variable. Daniel deploys it; Claude receives only the Worker address, and the family code through the secure form. | "Deploy the Worker" | Waiting on Daniel 6a; 0005; server/README.md |
| 2026-12-15 | Local-first storage plus Firebase (Spark, no billing); server-readable sync; sign in with Google and email (Apple once there is a paid Apple account). | | 0009; 0003 part 6 |
| 2026-12-16 | Region doesn't matter to him; Claude picks (Warsaw). | "You can choose Warsaw for example … It's not really that important for me." | 0009 |
| 2026-12-16 | iPhone is the daily device; a Flutter-web spike on it gates the screens (if it fails, 0001 reopens). Devices: iPhone (web app, no Mac), Android and desktop. | | 0001 audit A; 0010 |
| 2026-12-16 | A free Cloudflare Worker sends iPhone web push. | | 0005; 0009; audit B |
| 2026-12-16 | The iPhone test is hosted on GitHub Pages. ~~Hosting to be decided: needs his OK.~~ | "Everything else is all right" | TASK.md |

---

## Stale or contradictory instructions found (2026-12-16)

Kept here so they are not mistaken for current to-dos. **Fixed in place** (annotated, history kept) by the verification pass of 2026-12-16:
- 0013 status line ("One point is left for Daniel") and its premise row ("Competition Council permission email pending"); 0014 #8 ("Until Daniel confirms"). Answered: prices shown; no email.
- 0006 "Also part of food data" (estimated prices, "no scraping", "Monitorul Prețurilor only with permission") and 0002 Q15 ("no scraping"): marked superseded by the 0006 override.
- 0005 status ("Model choice and hosting are still open") and the decisions README row for 0005: model chosen (the Anthropic API, ~$100); hosting still open.
- 0005 "Still open" 2 and 0010 "Garmin and Strava stay": marked superseded (Strava dropped).
- 0008 status ("one question for Daniel is open") and the README row for 0008 ("~150 curated in-house"): answered by the established-recipes direction.
- 0011's leftover "Decision: Pending." line.
- research/decision-audit/README.md §5 "Still open: D, E, K, L": all answered.
- research/prices/README.md "Practical plan" ("send the option 1 request") and the draft-email heading: marked not to be sent.
- research/recipes/README.md §7 D1–D9 (including D2, household cook-testing): marked history.
- TASK.md "Remaining decisions: 0005 model + hosting, 0011 design" and Goal 2 Budget: model chosen, 0011 accepted.
- Earlier: TASK.md "he sends the Competition Council email himself" (commit c61020e); research/prices/README.md "Next step: send the Council permission email"; TASK.md "For Daniel: may number-free shared screens show prices?"; TASK.md iPhone hosting "needs his OK".

**Still as written** (not instructions to Daniel, or need a real change rather than a note):
- 0001 / audit answer A make the iPhone spike a gate *before* building screens; the screens were built first and the iPhone test is still open (item 1 above).
- The l5 voice test is titled a "10-phrase test": 9 Romanian phrases decide it, plus one English phrase.
- TASK.md status lines "Decision audit running" and "Recipe sources search running" are out of date (both finished).
- Research summaries' "Questions for Daniel" lists (research/README.md §8, behaviour/README §7, design/README §3 and §6, planning/README §7, logging/README §6, household/README §6, behaviour/conditions files' "Open questions (for Daniel)") are history: everything in them is decided by a record, by the evidence (ground rule), or by a direction above. research/logging/README Q10 (emailing EFSA or the CARF survey team for Romanian portion data) was never answered; it is not needed for the propose-confirm-learn flow and is not on Daniel's list.
- research/engine-hosting/ and research/verification/p-gemini-terms.md still recommend the free Gemini route; superseded by Daniel's choice of the Anthropic API (0005).

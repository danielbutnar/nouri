# Design research → Nouri (synthesis for decision 0011)

For Daniel. This is the short version of the five design files. It says which screens Nouri needs, which design rules follow from the evidence, which choices only you can make, and what is still risky.

Written 2026-12-16. **Nothing here is decided.** Decision [0011](../../docs/decisions/0011-design.md) stays *Proposed* until you answer section 3.

## How to read this file

- **The five files** (all fact-checked by a separate agent on 2026-12-16; verdict "sound after fixes" for each):

| # | File | Topic |
|---|---|---|
| 01 | [01-screens-flows.md](01-screens-flows.md) | Screen inventory, main flows, chat vs forms, navigation options |
| 02 | [02-logging-numbers-feedback.md](02-logging-numbers-feedback.md) | Capture modes, numbers on/off, colour, weight display, rings, notifications |
| 03 | [03-accessibility-language.md](03-accessibility-language.md) | WCAG 2.2, EU accessibility law, Flutter accessibility, older users, colour blindness, dark mode, Romanian typography, tu/dumneavoastră |
| 04 | [04-design-system-flutter.md](04-design-system-flutter.md) | Material 3 / Cupertino / custom in Flutter 3.50, the iPhone web path, fonts, motion, haptics, bundle size, charts |
| 05 | [05-tone-patterns-pitfalls.md](05-tone-patterns-pitfalls.md) | Voice and tone, what users complain about, AI disclosure, empty states, the emergency screen, 30 pitfalls |

- **Citations.** "01 A2 #23" = file 01, section A2, screen 23. "02 L7" = file 02, rule L7. "03 P6" = file 03, checklist item P6. "04 R5" = file 04, recommendation 5. "05 Rule 4" = file 05, tone rule 4. Primary sources are given by PMID, DOI or URL; each design file has the full reference and says whether it was opened.
- **Grades** (same scale as research/behaviour/README.md): **A** = meta-analyses of RCTs. **B** = RCTs, micro-randomised trials or strong, consistent studies. **C** = observational, lab, qualitative, expert opinion, platform docs, law text, own measurements, or a Nouri design choice.
- **Almost every design choice is grade C.** No trial compares navigation styles, design systems, colour personalities or tone registers for a nutrition app. The evidence mostly tells us what to *avoid* (guilt, red food, nagging, hidden AI, model-run crisis handling) and gives platform facts.
- **Currency.** Sources run from 2012 to December 2026. Flutter facts are from Flutter 3.50.3 (released 2026-12-10) and docs pages updated July–December 2026. Apple and WebKit web-push and storage facts are from pages read on 2026-12-16 (the WebKit posts date from 2020, 2023 and 2025). The newest research items are from 2026 (Raffoul, Nadarajah, López Torres, Li, the adolescent chatbot review).
- **Unverified** means only a search summary was seen. Section 5 lists the ones that matter.
- No personal data was sent to any service while making these files or this synthesis. No existing app's look, name or assets were copied; patterns are described generically.

---

## 1. Screens and main flows

### 1.1 What the content needs (01 Part A)

About **108 numbered surfaces** in 14 groups: about 71 full screens (10 of them onboarding steps), 18 sheets, about 10 cards, 2 notification surfaces, and 7 provisional rows for pantry and household (01 Count; A14 is provisional until research/planning and research/household report). Only **about 17 are used daily**. Most of the rest are weekly, triggered by an event, or seen once.

| Group | What it holds | How often | Key screens (01 numbers) |
|---|---|---|---|
| A1 First run and safety gate | Language, welcome and AI disclosure, birth date (under-16 stop), consents, Tier 0 steps, SCOFF + ED history, numbers on/off, routine, gate result, first log | Once | #1–22 |
| A2 Today and week | **Today** (meal cards, 5-of-7 ring, habit tick, **Not today**, Craving now), day rating, day detail, week view, recall card, welcome back | Daily | #23–30 |
| A3 Capture | **One capture sheet** with the "capture ladder" (ticks → same as usual → photo → voice → text → barcode → detailed), **"Here's what I understood"** confirmation, feedback card, drinks, forgotten-food chips, notification quick actions | Daily | #31–42 |
| A4 Chat | Labelled AI chat, "what it can and can't do", chat-unavailable card | Daily (optional) | #43–45 |
| A5 Safety (outside navigation) | Urgency levels 0–3, **level-3 hard stop (112)**, food–medicine interaction, ED check-in, binge pathway, low-mood check | When triggered | #46–53 |
| A6 Lapse and relapse | Lapse screens, lapse map, pre-event plan, rough-stretch offer, "What changed?", taking a break | When triggered | #54–61 |
| A7 Plans, ladders, habits | Baseline tiles, barrier check, ladder, if-then builder, automaticity check, step-down, craving tool, food-rules check | Weekly or rarer | #62–69 |
| A8 Reviews and maintenance | Weekly review (~60 s), monthly check, quarterly re-screen, maintenance setup, drift check-in | Weekly or rarer | #70–74 |
| A9 Food, recipes, plans, prices | Meal plan (period user-chosen, week by default), recipe browser (built for 10,000+ recipes), recipe detail, cook mode, shopping list minus what is at home | Weekly | #75–79 |
| A10 Medicines | Medicines list, add medicine, interaction detail, timing reminder, monthly review | Rare / when triggered | #80–84 |
| A11 Orthodox fasting | Fasting calendar, pre-fast guide (+ INR prompt for VKA users), habit chip, carry-forward | Seasonal | #85–88 |
| A12 Profile and data sources | Just-in-time question sheet, profile, weight (opt-in), training, connected sources | Rare | #89–93 |
| A13 Settings | Numbers, messages, consents, export (incl. clinician summary), delete everything, sources, account | Rare | #94–101 |
| A14 Pantry and household (provisional) | Pantry ("at home"), plan period, household setup, shared-dish split, shared plan and list, member privacy, dish variant and portion picker | Weekly / when triggered | #102–108 |

### 1.2 Main flows and their budgets (01 Part B, C4)

The budgets are Nouri design choices (grade C): **no trial sets a tap target for food logging** (PubMed searches 2015–2026, 01 C4), and the "three-click rule" is not supported (search summary, unverified). So budgets are in **time and decisions**, checked in the automated screen runs (0010).

| Flow | Path | Budget |
|---|---|---|
| F1 First run | Language → welcome → birth date → consents → Tier 0 → SCOFF → numbers → routine → gate result → first log | Tier 0 about 2 min (0002, never measured); first log ≤90 s after the gate (behaviour 01 S11) |
| F2 Ordinary capture | Today → meal card "Same as usual" → feedback; or capture → photo/voice/text → "Here's what I understood" → save → feedback | 1 tap (usual), ≤10 s; ≤30 s for photo or voice with confirmation; feedback ≤2 s |
| F3 From a notification | Action button "Same as usual" / "Skip" | 1 tap, app not opened (weaker on the iPhone web app) |
| F4 Bad day | "Not today" → confirmation → prompts paused 24 h | **1 tap** (0012) |
| F5 Lapse | "I slipped" → lapse screen 1 → optional chips → one next step | ≤3 taps; nothing compulsory after screen 1 |
| F6 Red flag | Engine rules first → level 3 replaces the whole app → call 112 | 0 taps to reach, 1 tap to call |
| F7 Plan and ladder | Baseline → barriers → ladder → if-then plan → habit card on Today → daily tick | 1 tap per day |
| F8 Weekly review | Notification → 3–4 cards → next week's goal | ~60 s |
| F9 Return after a gap | Day 3 nudge → day 7 fresh start → day 14 "What changed?" → day 30 invite, then stop | 1 tap to resume |
| F10–F14 | Add a medicine; Orthodox fast; maintenance; export/delete; model unavailable → same task by taps | ≤5 taps + typing (medicine); ≤3 (export/delete) |

### 1.3 Three structural facts that shape every layout

1. **Nouri must work fully without the model** (0005: offline, no consent, model down; and Gemini's terms require users to be 18+, so 16–17-year-olds may have no chat at all, 0005). So every chat action needs a tap path. A chat-only app is ruled out (01 C6).
2. **Level 3 sits above everything** ("nothing else is shown", 0003 p2). It cannot live inside a tab or a chat thread (01 C6.2).
3. **One card library renders all engine output** (numbers, interactions, warnings, observations), in Today, Plan and Chat alike. This is how "the model shows only what the engine returned" (0005) and "numbers off everywhere" (0003 p4) are enforced in one place (01 E2).

---

## 2. Design principles that follow from the evidence

Each principle says what it rests on. Most are grade C because they turn indirect evidence into a design rule.

| # | Principle | Evidence (grade, date) | Where |
|---|---|---|---|
| P1 | **The cheapest good-enough capture wins.** Lightest mode first; any mode counts; Romanian home cooking must be as quick to log as a packaged snack. | Every app under-counts energy, pooled −202 kcal/day (A, 2021; Zhang, PMID 34019624). A watch-foods checklist was used on 97% of days vs 49% for full logging (pilot n = 38, C, 2022; Patel, PMID 36512404; arms differ in content too). Users avoided foods that were hard to log: "Easier to scan a code on some processed stuff and be done with it" (C, 2015; Cordeiro, PMID 26894233, full text). | 02 F1, L1; 05 A2.4, D1 |
| P2 | **Parse, then confirm; the model never shows a nutrient number.** Every photo/voice/text parse passes "Here's what I understood"; portions are in household words; the engine computes nutrients. | General LLMs miss meal energy from photos by ~36% (C, 2025; Fridolfsson, PMID 41081011). LLM text parsing was not reproducible, ICC 0.71 (C, 2026; López Torres, via behaviour 02 [54], not re-opened). Tools cut LLM calculation errors but not to zero (Goodell 2025, PMID 40097720, in 0005). | 01 C3; 02 L2–L3; 0005 |
| P3 | **Feedback on every log, within about 2 seconds, as a pattern, not a verdict.** | Feedback beats none for physical activity, d = 0.73, CI 0.09–1.37 (A for PA, C for diet; Krukowski 2024, PMID 38178230); "mixed results regarding which form of feedback … is superior". | 02 L11 |
| P4 | **Never colour eaten food as good or bad. Red means safety only.** Colour may help at the *point of choice* (a scanned product), never on a past meal. | Traffic-light labels raise healthier choice, OR 1.5 (A for lab choice, 95% lab studies; Song 2021, PMID 34610024); transfer to a personal log is untested. Users: "I always felt guilty when I ate too much" (C, 2015; PMID 26894233). Red works as a "subtle stop signal" in small lab studies (C, 2012; Genschow, PMID 22245725). | 02 F3, L7–L8 |
| P5 | **Numbers are for those who chose them, and even then on request, not shouted.** Ranges, rounding, one tap down. | Calorie-tracker use goes with more eating-disorder symptoms in students, men and ED samples (C, 2017–2022; PMIDs 28214452, 28843591, 30772765, 35065981); no harm in a 12-month RCT of adults with BMI ≥27 (B, 2018; Jospe, PMID 29951219). ED clinicians favour "individual autonomy about whether to view calorie information" (C, 2026; Nadarajah, PMID 42470693). | 02 F2, N1–N3 |
| P6 | **Weight: trend, not today.** Smoothed 7-day line, weekly weighing by default, no countdowns. | Weekends raise weight, weekdays lower it (C, 2014; Orsama, PMID 24504358). Daily vs weekly weighing: no significant difference (B, subgroup not equivalence; Madigan 2015, PMID 26293454). Frequent weighing predicted compensatory behaviour in weight-concerned students, OR 3.90 (B, 2018; Rohde, PMID 30035584). | 02 F4, N10–N13 |
| P7 | **Progress is counted days, forgiving and rolling.** 5-of-7 ring (0012); calendar with blank, not red, empty days; no perfect-day badges. | Broken streaks lower later engagement, worse with self-blame, softened by repair (B mechanism, consumer studies, 2023; Silverman & Barasch, DOI 10.1093/jcr/ucac029, abstract via repository). Gamification effects are small and fade (A, 2024; behaviour 01 [52]). | 02 F5, L12–L13 |
| P8 | **Few, well-timed, data-free notifications that let you act without opening the app.** | One daily notification raised next-hour opens 3.5-fold but did not delay disengagement (B, 2023, alcohol app; Bell, PMID 37294612). Prompt burden is a common barrier in dietary JITAIs (C, 2026; Li, PMID 42462070). Push text passes through Apple/Google and shows on the lock screen, so it carries no health data (C, design). | 02 F6, L15–L19 |
| P9 | **Chat is a helper, not the home.** Conversational framing with tap answers; chat has its own clearly labelled place. | People preferred chatbots to forms for one-off health questionnaires but chats were the same speed or slower (B, 2020–2024; Soni, PMID 36310920; Te Pas, PMID 33284125); one optimised button-based chatbot was faster (Nguyen, PMID 39348188). Chatbot diet effects: SMD 0.59 in mostly low-quality trials (B, 2023; Singh, PMID 37353578); no diet effect in NLP-chatbot RCTs (2025; PMID 40503914); null to unfavourable in adolescents (2026; PMID 43128941). **No trial compares chat-first with card-first for daily logging** (searched 2026-12-16). | 01 C1–C2 |
| P10 | **Honest AI.** A persistent "AI assistant" label, a first-run card, engine cards visibly distinct from model text, no faked feelings. | EU AI Act Art. 50 disclosure duty from 2 Aug 2026 (C; law text not opened, unverified). Identical empathic replies were rated less empathic when labelled AI (B, 2025, 9 studies, n = 6,282; Rubin, PMID 40588597). | 05 A5, B6 |
| P11 | **Safety screens are fixed, short and direct.** One big "Call 112" action, two sentences, no model text, tested every release. | Phone assistants handled crises "inconsistently and incompletely" (C, 2016; Miner, PMID 26974260). 6 of 69 mental-health apps showed a wrong crisis number (C, 2019; Martinengo, PMID 31852455). LLMs "did not meaningfully distinguish intermediate risk levels" (C, 2025; McBain, PMID 41174947). Directive wording worked better for a deadly risk (B, 2024, sunscreen; Bessarabova, PMID 38098213). | 05 A6, B7; 0003 p2 |
| P12 | **Autonomy-supportive wording everywhere else, without overclaiming.** Offer, don't order; thank, normalise, one step. | Whole SDT interventions work (A for motivation; behaviour 05). Single word swaps did not change intentions (B; Altendorf 2019, PMID 30834136; van Woudenberg 2026, PMID 42762226), but were experienced more positively in one. | 05 A3, Part C |
| P13 | **Older-user defaults are everyone's defaults.** Simplify; big, spaced targets; labels with icons; no time limits; tap alternative to every drag. | "Simplify" and "Increase the size and distance between interactive controls" were the cross-cutting guidelines in 40 usability studies with people over 60 (C, 2023; Gomez-Hernandez, PMID 37733401). About 20.3% of Romanians are 65+ (INS 2025, search summary). | 03 A4, Rec 11 |
| P14 | **Light theme by default, following the system; dark is a comfort option.** | Dark text on light reads better at every age, especially small text (B−, lab experiments; Piepenbrock 2013, PMID 23654206; 2014, PMID 25141597); dark mode was worst in dark surroundings (Dobres 2017, PMID 28166901). | 03 A6 |
| P15 | **Colour never carries meaning alone; palette from colour-blind-safe hue families.** Blue/orange/purple/grey, lightness tuned per theme; red only for level 2–3 and interactions. | 8.3% of boys and 1.8% of girls have a colour-vision deficiency (C, 2021; PMID 32285548); acquired blue-yellow loss in glaucoma (C, 2020; PMID 31705359). As published, most Okabe-Ito hues fail 4.5:1 text contrast on white (own calculation, 03 A5.3). WCAG 1.4.1 (wording unverified). | 03 A5, P5, P13 |
| P16 | **Plain language, about 6th-grade level, in both languages; one register per user.** | AMA 6th-grade target; health materials routinely miss it (B that they miss it; Armache 2024, PMID 38900443). No Romanian readability formula found. | 03 A8, U7 |
| P17 | **Correct Romanian typography.** Only comma-below ș ț; normalise all imported text; bundled OFL font. | Unicode separates comma-below (U+0218–021B) from cedilla (search summaries). 11 OFL fonts checked locally all cover ă â î ș ț (web subsets; recheck the shipped TTFs). | 03 A7, T1–T3 |
| P18 | **Build to WCAG 2.2 AA anyway.** Not a legal duty for the private build, but cheap now and needed if published. | EAA covers a closed list of services; nutrition coaching is not on it; microenterprises exempt for services (C, law text not opened, unverified). EN 301 549 V4.1.1 moves to WCAG 2.2 (vendor blogs, Sept 2026, unverified). | 03 A1–A2 |
| P19 | **Design for the iPhone web app as it really is.** No native look, no haptics, no dynamic colour, accessibility off unless forced on, no offline unless we add it, push only after install. | Flutter web paints its own canvas; `HapticFeedback` → `navigator.vibrate`, which iOS Safari lacks (MDN BCD, opened); web semantics off by default (docs.flutter.dev/ui/accessibility/web-accessibility, 2026-10-23); no service worker generated (docs.flutter.dev/platform-integration/web/faq, 2026-11-30); web push only for Home Screen web apps after a tap (Apple developer docs, read 2026-12-16). | 04 A8–A9; 03 A3 |
| P20 | **No hooks.** No variable rewards, confetti, badge counts, "we miss you", false urgency, leaderboards, ads, surprise paywalls. | 0012; negative app reviews cluster on "app charges" and technical issues (C, 2021, 72,084 reviews; Zečević, PMID 33885375); 71% of Spanish nutrition apps showed ads (C, 2024; PMID 39373465). | 05 D4–D5; 04 R4, R8 |

---

## 3. Choices for Daniel

Each choice has 2–3 options, the trade-offs, the evidence and a recommendation. **The recommendation is not a decision.** None of these has a trial behind it, so every recommendation is grade C unless stated.

### 3.1 Navigation structure

| | A. Four tabs: **Today · Plan · Chat · Me**, one "Add" button | B. Two or three tabs, chat as the centre | C. Five tabs: Today · Log · Food · Progress · Me, chat only as an "Ask" button |
|---|---|---|---|
| For | Daily 1-tap actions on a fixed screen; chat has a clearly labelled place; one card library serves all; inside the platform's 3–5 range | Simplest-looking; fits the one-off chat preference | Easiest to build; easiest to keep numbers out of chat |
| Against | Chat may feel secondary unless Today has a good entry ("Tell Nouri about yesterday") | Needs a full tap UI anyway (0005); home depends on the model; hardest place to enforce numbers-off | At the 5-tab limit; "Log" duplicates the Add button; under-uses the coaching 0012 asks for |
| Evidence | Android: "three to five navigation destinations", bottom bar → navigation rail on large screens (developer.android.com layout-and-nav-patterns, opened, undated); Flutter: switch `NavigationBar`/`NavigationRail` by width (docs.flutter.dev/ui/adaptive-responsive/large-screens, 2026-12-16). "Redundancy" (more than one way to do a task) helped engagement in conversational-agent studies, with a warning against excess (C, 2025; PMID 40966680, full text) | See P9: chat preference is for one-off questionnaires; diet effects weak; null in teens | Burden evidence (P1) |

**Recommendation: A** (01 Part D/E). Bottom bar on phones, rail on wide screens, Today and Chat side by side on desktop. Safety, lapse, weekly review and onboarding open as full-screen routes above the tabs. Sub-questions: "Week" as a toggle on Today (recommended) rather than a fifth tab; pantry and shared shopping list under Plan, household setup under Me, shared-dish split inside the capture sheet (01 E8.5).

### 3.2 Home screen: cards first or chat first

| | A. **Cards first, with a chat entry** (Today shows meal cards, ring, habit tick, Not today, and a "Tell Nouri" line) | B. **Chat first** (a conversation where Nouri posts the day's cards) | C. **Cards only** (no chat entry on Today) |
|---|---|---|---|
| For | 1-tap "Same as usual" and "Not today" always visible; works with no model; chat one tap away | Natural for messy input ("pizza with friends, skipped lunch"); feels personal | Fastest, quietest |
| Against | Two input styles to design | Cards scroll away; a "conversation feel" around emergencies; 16–17s may have no chat (Gemini 18+ terms, 0005) | Loses the recall and coaching dialogue 0012 wants |
| Evidence | Chat no faster for repeated logging; voice gave 1.7× more logging events in a pilot (C, 2023; Chikwetu, PMID 37191989); button taps caused errors in older users (B, lab, 2020; Liu, PMID 32985999) | Users liked buttons *inside* chats (Nguyen 2024, PMID 39348188) | — |

**Recommendation: A**, and test it on yourself: 2 weeks of "Tell Nouri" vs 2 weeks of card capture, comparing counted days, seconds per log and how often you correct the parse (01 E7).

### 3.3 Design system

| | A. **Material 3 core + Nouri skin** (one look everywhere) | B. **Adaptive**: Material on Android/desktop, Cupertino on iPhone | C. **Fully custom** Nouri widgets |
|---|---|---|---|
| For | Most complete widgets (pickers, sheets, search, text fields, Romanian localisation); strongest built-in accessibility (48 dp targets); fastest for one developer; Flutter already adds iOS bounce scroll and back-swipe on the iPhone web app | Closest to iOS feel on a *future native* iPhone app | Most distinctive; no Material defaults to fight (red error colour, badges) |
| Against | Looks "Android-ish" unless the skin is deliberate; some defaults must be overridden (04 R4); Material 3 Expressive still "under development" | On the iPhone web path there is no San Francisco font, no Liquid Glass, no native scroll, no haptics, so it is an imitation; about 2× screenshot tests; the main wrapper library is discontinued | Months of work (text fields, focus, semantics, pickers); accessibility must be re-earned; the ready kits copy a well-known web look |
| Evidence (all C, opened/measured Dec 2026) | `material_ui` 1.14.0 is the official package since Flutter 3.50 deprecated `package:flutter/material.dart` (docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui, 2026-12-10); `flutter create` defaults to it | `flutter_platform_widgets`: "No further bug fixes or compatibility updates will be provided" (pub.dev); SF font licence "limits its usage to software running on iOS, macOS, or tvOS only" (docs.flutter.dev platform-adaptations) | forui and shadcn_ui are pre-1.0 and depend on `material_ui` anyway (pub.dev) |

Bundle size is the same for all three: the renderer dominates (iPhone Safari first load about 3.6 MB gzip; Android Chrome about 2.2 MB; own measurement, 04 A10).

**Recommendation: A** (04 R1–R13): plain Material 3 now, Expressive component by component once it is stable; all colours and sizes from one token file plus a `ThemeExtension` (ring, data ink, emergency); dynamic colour off; fl_chart (MIT) for the weight trend, own painter for the ring and fill bar, every chart with a text alternative; no Syncfusion (commercial licence).

### 3.4 Visual personality and colour

| | A. **Calm and warm** (soft neutral surfaces, one gentle accent, generous space, rounded shapes, friendly but plain words) | B. **Clinical** (white, blue, dense data, formal) | C. **Playful** (bright colours, illustrations, animation, celebrations) |
|---|---|---|---|
| For | Matches the voice in 05 B1 ("calm, practical friend"); lowers guilt and pressure; suits older users and low vision | Signals trust for medicines and red flags | Engaging at first |
| Against | Can look bland; needs care so safety screens still stand out | Data-dense screens feel like judgment and raise effort; poorer for older users (P13) | Conflicts with "humour off by default", "no confetti, no variable rewards" (0012) and with the ED protections; celebrations imply failure on other days |
| Evidence | **No study compares visual personalities for a health app.** Indirect only: guilt and judgment drive silent quitting (C; PMID 26894233); gamification small and fading (A; behaviour 01 [52]); simplify for older users (C; PMID 37733401) | Same | Same |

**Colour, whatever the personality** (03 Rec 7, 04 R3/R5/R6): one seed colour from a colour-blind-safe family (blue/teal or purple, not green-vs-red), generated light/dark/high-contrast schemes, one neutral "data ink" for all intake and weight data, **red reserved for level 2–3 and interaction warnings**, the emergency screen on fixed tokens that no theme can change, every colour paired with a word or icon, checked in greyscale and colour-blindness simulation.

**Recommendation: A, calm and warm**, with you choosing between 2–3 seed colours on a "component sampler" screen (04 R13) rather than in the abstract.

### 3.5 Numbers-on display style (adults who chose numbers and screened negative)

| | A. **One tap down, ranges, rounded** (Home shows the ring and words; "Details" shows energy and macros; photo/voice/text energy as "about 550–700 kcal", rounded to 50) | B. **On Home** (a daily calorie bar or ring on Today) | C. **Exact numbers** (single values to the kcal and gram, as most trackers do) |
|---|---|---|---|
| For | Honest about error; respects the person's choice to look or not; same Home for everyone | Most visible feedback for those who want it | Familiar |
| Against | One more tap for people who live by numbers | Puts intake at the centre; collides with "no calorie ring on Home" (02 L12) and over-precision risk | False precision (apps under-count ~200 kcal/day, photo estimates off ~36%); invites over-control |
| Evidence | Nadarajah 2026 (PMID 42470693, C); Putra 2023: 55% of people with an ED expected calorie labels to worsen symptoms, others felt "informed and reassured" (C; PMID 37507841); Haynos 2017: the same labels pushed different disorders in opposite directions in a subgroup analysis (C–B; PMID 28130796) | No study tested rings, "budget" or "over by X" wording (02 F2) | Zhang 2021 (A; PMID 34019624); Fridolfsson 2025 (C; PMID 41081011) |

Fixed either way (02 N3–N14): a range, not a single target; no "remaining", "budget" or "over"; above the range the bar just extends in the same colour; weekly average is the headline; protein, fibre, salt and free sugars first; below-floor intake is never praised; no exercise-equivalents ("minutes to burn this") even though they reduce calories chosen (A; Daley 2020, PMID 31822568), because they teach compensation.

**Recommendation: A.** Also note your audit answer F: a clinician-set target can override numbers-off and floors, labelled "set by your clinician" (research/decision-audit/README.md §5 F); the numbers screens need that label and state.

### 3.6 Tone in Romanian: "tu" or "dumneavoastră"

| | A. **Ask once, on the language screen**, neutral wording („tu” / „dumneavoastră”), changeable in settings | B. **Always "tu"** (with a settings switch to formal) | C. **Always "dumneavoastră"** |
|---|---|---|---|
| For | Respects older and younger users; no guessing by age | Warm, coach-like; one set of strings to start | Safe with older users and for medical text |
| Against | Every Romanian string exists twice (ICU `select` handles it); both versions of safety text need review; it adds a choice to Tier 0, which 0002 fixed | May feel over-familiar to older users and in medical warnings | Feels distant for a daily coach; younger users may find it stiff |
| Evidence | **No study of tu vs dumneavoastră in Romanian health apps was found** (searched, 03 A8.1). Practice is mixed: marketing in "tu", medical and legal text in "dumneavoastră", sometimes on one screen (search summaries, unverified) | Same | Same |

Fixed either way: never mix registers on one screen; the register goes into the model's prompt; plain language about 6th grade; direct imperatives only in safety text ("Sună acum la 112" / "Sunați acum la 112"). All Romanian lines in 05 are Claude drafts and need native-speaker review.

**Recommendation: A** (it needs your approval because it changes the Tier 0 list). Fallback: B. Under-18s default to "tu".

### 3.7 Dark mode default

| | A. **Follow the phone's setting**; light when unknown | B. **Always light by default** (dark only by choice) | C. **Dark by default** |
|---|---|---|---|
| For | Respects the user's system choice; most phones are light | Best legibility for everyone | Fashionable; comfortable at night |
| Against | A user on system-dark gets the less legible theme | Ignores a user's system preference | Worst legibility in dark surroundings and for small text, at every age |
| Evidence | Positive polarity is better at all ages (B−; PMIDs 23654206, 25141597, 28166901); within dark themes brighter text helps (B−; PMID 34856871). No study on battery, sleep or eye strain found. The web engine passes the browser's light/dark setting to Flutter (source read, 04 A5.3) | Same | Same |

Fixed either way: dark and high-contrast themes pass the same contrast tests (4.5:1 text, 3:1 non-text); the 112 screen is identical and unmistakable in every theme.

**Recommendation: A**, follow the system, light as the fallback.

### 3.8 What to prototype first

| | A. **iPhone web spike with the daily core and the hard stop**: Today, capture sheet with "same as usual", "Here's what I understood", Not today, and the level-3 screen; installed from the Home Screen on your iPhone | B. **Component sampler first**: every token and component in light/dark/high-contrast, RO/EN, numbers on/off | C. **Chat-vs-cards comparison first** |
|---|---|---|---|
| For | Your audit answer A already makes a 3–5-day iPhone spike a **gate before building screens** (research/decision-audit/README.md §5 A); it tests the biggest unknowns: cold start, VoiceOver, `tel:112`, offline service worker, storage persistence, web push via the Cloudflare Worker | Sets the look; becomes the screenshot baseline for 0010 | Answers the main navigation question with your own data |
| Against | Ugly at first | Says nothing about whether the iPhone path works | Needs both UIs and the model working first |
| Evidence | Unmeasured on a real iPhone: bundle 3.6 MB first load is an estimate; Safari gets the JavaScript build unless opted in to Wasm (docs.flutter.dev/platform-integration/web/wasm, 2026-11-30) | — | — |

**Recommendation: A, then B, then C.** The spike uses Material defaults; the sampler follows once the spike passes; the comparison runs once the model and engine exist.

### 3.9 Smaller choices that also need your answer

| # | Question | Options | Recommendation and basis |
|---|---|---|---|
| a | **Onboarding order** | (1) Full Tier 0 (about 2 min, 0002) then the first log; (2) safety-critical fields first, the rest just-in-time | Keep Tier 0 as accepted (most of it is safety-critical: birth date, pregnancy, allergies, conditions, medicines, SCOFF), put the first log straight after, and **time it in the spike**; if it runs well over 2 minutes, move activity level and routine to just-in-time. A weight-loss goal picked before SCOFF is applied only after the gate (0003 p4.1). (01 A1, E8.2) |
| b | **Level-3 exit** | "I'm safe now" available at once, or after a few seconds | The 112 button is active at once; a quiet "I'm safe now" appears after a short pause and leads to a calm follow-up screen (helplines, GP), never back to logging. The pause is an unsourced grade-C choice; test for false positives. Wording vetted in both registers. (05 B7) |
| c | **Daily prompt budget** | 0012 still says "at most 1 a day"; your audit answer B allows the user to choose 0–3 (default 1) | Offer 0–3 in settings, default 1, tapering, as you answered; update 0012 so the records agree (files 01–02 still use 0–1, file 04 uses 0–3). |
| d | **Streaks for under-18s** | Opt-in like adults, or forced off | Forced off for under-18s too (02 Z7, new proposal; 0012 forces them off only for a positive ED gate). |
| e | **Font** | Atkinson Hyperlegible Next or Noto Sans | Decide on the sampler after a visual check of ș ț ă â î at 14–24 sp, bundled, never fetched at run time (03 Rec 5; 04 R7). |
| f | **Register question on the language screen** | See 3.6 | See 3.6. |

---

## 4. What the design must include whatever you choose

These follow from accepted decisions and verified platform facts, so they are not choices:

- **Web build profile** (04 R10): Flutter 3.50+, `material_ui` (never the deprecated SDK imports), `--no-web-resources-cdn`, bundled fonts, `fontFallbackBaseUrl` on our own host with mirrored fallback fonts, a CI network log showing no Google CDN requests, our own Workbox service worker for offline, `ensureSemantics()` at start-up, `navigator.storage.persist()`.
- **Notification states on iPhone** (04 R12): not installed (in-app card + install hint), installed but no permission (ask only after a tap, with a plain reason), granted (push within the user's budget, generic text with no health data).
- **Accessibility checks in CI** (03 R5): Flutter's tap-target, label and contrast matchers on every screen; screenshots at text scale 1.0/1.3/2.0 × light/dark/high-contrast × RO/EN; VoiceOver (iPhone web app) and TalkBack runs every release on onboarding, capture, Not today, the lapse screen and the 112 screen; a persona "Ana, 72, low vision, 200% text".
- **Romanian text pipeline** (03 Rec 6): normalise cedilla to comma-below on all input; search folds diacritics; CI fails on any cedilla in `ro` strings or knowledge files; `ro` number and date formats (2,5 g; 16.12.2026).
- **Forbidden-word list** in both languages and both registers, CI-tested against fixed text and model output (02 L10; 05 Rule 12).
- **Every number on a safety screen** carries a source and verification date; CI fails if missing or stale (05 B7.7, after Martinengo 2019).
- **Haptics are a bonus only**; every action has a visual or text confirmation (04 R9).

---

## 5. Open risks

| # | Risk | Why it matters | What would reduce it | Status of the evidence |
|---|---|---|---|---|
| R1 | **iPhone web push only works once Nouri is installed to the Home Screen and the user taps to allow it; a server must send it.** | Your daily device is the iPhone. Before install, reminders are in-app only. | The Cloudflare Worker sender (your answer B); the three notification states in §4; generic payloads. Worker free-plan cron and VAPID sending were **not opened** (04 Part D 11). | Apple docs verified; Worker details unverified |
| R2 | **Flutter web on the iPhone may be slow or awkward**: about 3.6 MB first load (estimate), canvas rendering, past VoiceOver and keyboard bugs, no find-in-page or browser translation. | A bad first experience defeats the daily habit. | The spike (3.8 A) as a gate; reopen 0001 if it fails (audit answer A). | Measured on a container build, not on a device |
| R3 | **Offline is not automatic on the web build.** | Local-first (0009) and the engine working offline (0005) depend on it. | Our own service worker, precaching the knowledge asset. | Verified (Flutter docs, 2026-11-30) |
| R4 | **iPhone web storage can be evicted.** Home Screen web apps have their own use counter; eviction is still possible. | Logs could be lost if sync is off. | Firestore sync as backup; request persistent storage; "saved on this phone" status. | Verified (WebKit 2020, 2023) |
| R5 | **Accessibility on Flutter web is off unless forced on, and iOS Safari has had VoiceOver bugs.** | The 112 screen must work for screen-reader users. | `ensureSemantics()`; real `tel:112` link; manual VoiceOver test every release. | Docs verified; GitHub issue status unverified |
| R6 | **Chat may be unavailable to 16–17-year-olds** if the Gemini route is kept (terms require 18+). | The tap paths must be complete, not a fallback. | Recommended navigation (3.1 A) already gives full tap parity. | Verified (0005) |
| R7 | **No evidence for most design choices** (navigation, personality, colour, register, numbers style, tap budgets). | We may pick wrong. | Nouri's own opt-in tests: chat vs cards; numbers one tap down vs on Home; ring vs calendar; trend-only vs dots; notification wording (01 E7; 02 test list). | Grade C throughout |
| R8 | **Romanian copy is unreviewed.** All Romanian examples are Claude drafts; the SCOFF translation is unvalidated (0003 p4). | Tone and safety wording can misfire. | Native-speaker review of every Romanian string, both registers, safety text first. | Unresearched |
| R9 | **Legal wording not opened**: WCAG 2.2 text, EAA Art. 2(2) and 4(5), Romania Law 232/2022, AI Act Art. 50. | AI disclosure may already be a duty for the shared build ("private" now includes family and friends, 0002). | Re-open from a network that reaches w3.org and EUR-Lex before 0011 is accepted; a lawyer before publication. | Secondary |
| R10 | **Crisis contacts beyond 112 are unverified** (Romanian helplines, SMS 113, the 112 app). | A wrong number on a crisis screen is a known app failure (6 of 69 apps). | Show only 112 until each other number is verified and dated. | Unverified (area 11 §M) |
| R11 | **Pantry, household and planning screens are placeholders** (01 A14). | Your baseline includes them (0002 "First version"). | Wait for research/planning and research/household; then extend the inventory. | Research running |
| R12 | **Records disagree on the prompt budget** (0012 "at most 1" vs audit answer B "0–3, default 1"). | Settings and tests need one number. | Your answer to 3.9 c, then update 0012. | Internal inconsistency |
| R13 | **A clinician override of numbers-off** (audit answer F) is not yet designed or written into 0003. | Numbers screens need a "set by your clinician" state that cannot be confused with the user's own choice. | Write F into 0003, then design the label and state. | Decided by you; not yet recorded in 0003 |
| R14 | **Material 3 Expressive is still changing.** | Visual churn if adopted early. | Plain M3 now; adopt Expressive per component later. | Verified (material_ui 1.14.0 source) |

---

## 6. Questions for Daniel (plain language)

1. **Tabs.** Four tabs (Today, Plan, Chat, Me) plus one "Add" button? *Recommended: yes.*
2. **Home screen.** Should Today show cards (meals, the week ring, "Not today") with a "Tell Nouri" line, rather than opening on a chat? *Recommended: cards first, then test chat vs cards on yourself for 2 weeks each.*
3. **Design system.** Build on Google's Material widgets with Nouri's own colours and fonts, the same on every device? *Recommended: yes (not a separate iPhone look, not fully custom).*
4. **Look and feel.** Calm and warm, rather than clinical or playful? You pick the main colour from 2–3 samples. Red only for emergencies. *Recommended: calm and warm.*
5. **Numbers for those who want them.** Kept one tap down, shown as ranges and rounded, never on the home screen? *Recommended: yes.*
6. **Romanian "tu" or "dumneavoastră".** Ask each person once, on the language screen? This adds one choice to the onboarding list you fixed. *Recommended: yes; if not, use "tu" with a switch in settings.*
7. **Dark mode.** Follow the phone's setting, light if unknown? *Recommended: yes.*
8. **What to build first.** The iPhone test of the daily core plus the emergency screen, then the colour/component sample screen, then the chat-vs-cards test? *Recommended: yes, in that order.*
9. **Onboarding order.** Keep the full safety questions first and time it in the iPhone test, moving activity and routine questions later only if it runs well over 2 minutes? *Recommended: yes.*
10. **Emergency screen exit.** "Call 112" works at once; "I'm safe now" appears after a short pause and leads to a calm help screen, not back to logging? *Recommended: yes.*
11. **Reminders per day.** Let people choose 0 to 3, starting at 1, and correct 0012 to match your earlier answer? *Recommended: yes.*
12. **Streaks for under-18s.** Always off? *Recommended: yes.*
13. **Week view and pantry placement.** Week as a switch on Today; pantry and shared shopping list under Plan; household setup under Me; splitting a shared dish inside the Add sheet? *Recommended: yes.*
14. **Font.** Choose between Atkinson Hyperlegible Next and Noto Sans on the sample screen after seeing ș ț ă â î? *Recommended: decide on the sample screen.*

# 0011. Design

- **Status:** Accepted (2026-12-16). Daniel chose mockup v2 direction **A · Warm editorial** after seeing two clickable directions. Research: research/design/01–05, synthesis in research/design/README.md.
- **Depends on:** 0002, 0003, 0005, 0012; also 0009, 0010, 0013, 0014 (screens for planning, pantry and household are provisional)

## What we are deciding
Design system and screens, shaped by what the engine needs to show and what the user needs to do daily.

## What matters (criteria)
1. Safety rules hold on every screen: level-3 hard stop above everything, numbers off where forced, red only for safety, the model shows only engine output (0003, 0005).
2. The daily job is tiny: 1 tap for a bad day or a usual meal, feedback within about 2 seconds (0012).
3. Works on Daniel's daily device, the iPhone web app, as it really is (0010; audit answer A).
4. Works fully without the language model (0005).
5. Accessible (WCAG 2.2 AA as a project bar) and correct in Romanian and English (0002).
6. Buildable and testable by one developer plus Claude.

## Options and notes so far
Full synthesis, with evidence and trade-offs: **[research/design/README.md](../../research/design/README.md)** (sections 3 and 6 hold the choices and the plain-language questions).
- **Screens:** about 108 surfaces in 14 groups, about 17 used daily; pantry and household rows are provisional (research/design/01).
- **Navigation:** A. four tabs Today · Plan · Chat · Me + one Add button; B. chat-first; C. five card tabs with chat as a button. Research recommends A.
- **Home:** cards first with a "Tell Nouri" entry vs chat first vs cards only. Research recommends cards first, then a 2-week chat-vs-cards self-test.
- **Design system:** A. Material 3 (`material_ui`) + Nouri token skin; B. adaptive Material/Cupertino; C. fully custom. Research recommends A.
- **Personality and colour:** calm-warm vs clinical vs playful; one colour-blind-safe seed colour, red reserved for safety, dynamic colour off. Research recommends calm-warm, seed picked on a sample screen.
- **Numbers-on style:** one tap down with ranges and rounding vs on Home vs exact. Research recommends one tap down.
- **Romanian register:** ask once on the language screen vs always "tu" vs always "dumneavoastră". Research recommends asking (changes the Tier 0 list in 0002, so needs Daniel).
- **Dark mode:** follow the system (light fallback) vs always light vs dark by default. Research recommends following the system.
- **Prototype first:** the iPhone spike (daily core + 112 screen), then a component sampler, then the chat-vs-cards test.
- **Also open:** onboarding order, level-3 exit wording, streaks off for under-18s, font (Atkinson Hyperlegible Next vs Noto Sans), where pantry and household live, the "set by your clinician" state (audit answer F).
- Almost every choice is grade C: no trial compares these options for a nutrition app. The evidence mainly says what to avoid.

## Premises (what this rests on)
| Premise | Source | Status |
|---|---|---|
| People prefer chat to forms for one-off health questionnaires, but chat is not faster | Soni 2022 (PMID 36310920), Te Pas 2020 (PMID 33284125), Nguyen 2024 (PMID 39348188); research/design/01 C1 | verified (abstracts; Nguyen full text) |
| Chatbot effects on diet are weak or uncertain, null in adolescents | Singh 2023 (PMID 37353578), PMID 40503914, PMID 43128941; design/01 C2 | verified (abstracts) |
| No trial compares chat-first and card-first navigation for daily food logging | PubMed searches 2026-12-16 (design/01 Part F) | verified as searched: none found |
| Lighter capture gives more logged days | Patel 2022 (PMID 36512404, pilot, arms differ in content); Chikwetu 2023 (PMID 37191989, pilot) | verified (abstracts); grade C |
| LLM meal parsing and photo estimates need confirmation and engine nutrients | Fridolfsson 2025 (PMID 41081011); López Torres 2026 (via research/behaviour/02 [54]) | verified (Fridolfsson abstract); secondary (López Torres not re-opened) |
| Calorie tracking is linked to ED symptoms in at-risk groups; not harmful in a BMI ≥27 RCT | PMIDs 28214452, 28843591, 30772765, 35065981, 29951219; design/02 F2 | verified (abstracts); mostly cross-sectional |
| Colour labels change choices at the point of choice; effect in a personal log untested | Song 2021 (PMID 34610024); design/02 F3 | verified for lab choice; unresearched for app logs |
| Weight trend beats daily values; weekly weighing is enough | Orsama 2014 (PMID 24504358), Madigan 2015 (PMID 26293454), Rohde 2018 (PMID 30035584) | verified (abstracts); "daily = weekly" is a subgroup result |
| Broken streaks lower later engagement | Silverman & Barasch 2023 (DOI 10.1093/jcr/ucac029) | secondary (abstract via repository record) |
| Notifications lift next-hour opens, not retention | Bell 2023 (PMID 37294612; alcohol app) | verified (abstract); indirect for nutrition |
| Dark text on light reads better at all ages | Piepenbrock 2013/2014 (PMIDs 23654206, 25141597), Dobres 2017 (PMID 28166901) | verified (abstracts); lab studies |
| Older users need simpler screens and bigger, spaced controls | Gomez-Hernandez 2023 (PMID 37733401) | verified (abstract) |
| Colour-vision deficiency is common; most Okabe-Ito hues fail text contrast on white | PMID 32285548; own contrast calculation (design/03 A5.3) | verified (abstract; calculation re-run) |
| WCAG 2.2 AA criteria (target size, contrast, colour, redundant entry, etc.) | w3.org (blocked) | secondary (wording from memory/search) |
| EAA and Law 232/2022 do not cover the private build or a nutrition coach | EUR-Lex, legislation.gov.uk (blocked/empty) | secondary |
| No study on "tu" vs "dumneavoastră" in Romanian health apps; practice is mixed | Searches 2026-12-16 (design/03 A8) | secondary (search summaries) |
| Single-message autonomy-supportive wording does not change intentions; directive wording can help for deadly risks | Altendorf 2019 (PMID 30834136), van Woudenberg 2026 (PMID 42762226), Bessarabova 2024 (PMID 38098213) | verified (abstracts); other domains |
| Labelling a reply as AI lowers perceived empathy | Rubin 2025 (PMID 40588597) | verified (abstract) |
| AI Act Art. 50 requires AI disclosure from 2 Aug 2026, possibly already for the shared build | Regulation (EU) 2024/1689 (not opened) | secondary |
| Chatbots and apps fail at crisis handling, including wrong numbers | Miner 2016 (PMID 26974260), Martinengo 2019 (PMID 31852455), McBain 2025 (PMID 41174947) | verified (abstracts) |
| Flutter 3.50 deprecates in-SDK Material/Cupertino; `material_ui` is the package; Material 3 Expressive is partial | docs.flutter.dev breaking-changes page (2026-12-10); material_ui 1.14.0 source | verified |
| On the iPhone web app: no native look, no haptics, no dynamic colour | Flutter source; MDN browser-compat-data; pub.dev dynamic_color | verified |
| Flutter web: accessibility off by default; no offline service worker by default | docs.flutter.dev web-accessibility (2026-10-23), web FAQ (2026-11-30) | verified |
| iPhone web push needs Home Screen install, a tap to allow, and a server sender | Apple developer docs (read 2026-12-16); Firebase Functions FAQ (Blaze needed) | verified |
| A free Cloudflare Worker can send the web push (cron, VAPID) | not opened | unresearched |
| First load on iPhone about 3.6 MB; acceptable cold start | own container build (design/04 A10) | verified as a measurement; unresearched on a real iPhone |
| The OFL fonts cover Romanian ș ț ă â î | fontTools check of web subsets (design/03 A7.2) | verified for woff2; unresearched for the shipped TTF files |
| A calm/warm visual personality works better than clinical or playful | none | unresearched (no study found) |
| Tap and time budgets (1 tap, ≤10 s, ≤30 s, ~60 s) | none | unresearched (design choices) |
| Romanian copy reads naturally in both registers | none | unresearched (native review pending) |
| Pantry, household and planning screens | research/planning, research/household (running) | unresearched |

## Decision
~~Pending.~~ Decided: see the next section.

## Decision (Daniel, 2026-12-16)

Daniel rated mockup v1 1/10 and saw two rebuilt directions. He chose **A · Warm editorial**: "i like A, the drawings are fine, so we can implement it".

The reference is the mockup itself: https://claude.ai/artifact/Cn2TVCUvhrGjZpGfchK2M7, with its files in `docs/design/v2/A/`. It settles:

1. **Look.**
   - Background: warm cream paper.
   - Type: Newsreader (serif) for display and titles, Instrument Sans for text. This replaces the research's suggestion of Atkinson Hyperlegible Next or Noto Sans. Legibility at small sizes must still pass the WCAG checks in 0010.
   - Colours: a paprika accent, with an olive green for "done" and "fixed".
   - Large dish pictures on Today, Plan, Recipe and Shop.
2. **Pictures.**
   - Drawn editorial dish illustrations seen from above, in the style of the v2 library (`docs/design/v2/A/img/`). Daniel: "the drawings are fine".
   - Each recipe needs one picture in that style. Making them is part of the recipe pipeline (0008).
3. **Navigation.**
   - Four tabs, Today · Plan · Shop · Me, plus a central Add button.
   - Chat opens from the "Tell Nouri" bar. It is not a tab.
   - This differs from the research's tab set (Today · Plan · Chat · Me), because shopping is daily-weekly and required (0013).
4. **Home.** Cards first: tonight's dinner as the hero, earlier meals, and the "Tell Nouri" bar.
5. **Numbers.** One tap down, shown as ranges.
6. **Photo logging.** Propose, confirm, learn: Nouri guesses, the user chooses the bowl size, and Nouri remembers it.
7. **Plan.** Length 3 / 5 / 7 / 14 days with a start day; the first 3 days are fixed and the rest stay drafts; swaps come with pictures.
8. **Shopping list.** Whole packs, a dated price per line, minus what is at home, a "left to buy" amount and a till total, and a store switch.
9. **Register.** Romanian or English, and tu or dumneavoastră, asked once at setup and changeable in Me. This adds the register question to the Tier 0 list in 0002.
10. **Emergency.** The full-screen 112 screen, "I'm safe now" after a delay, and a calm follow-up screen.

Taken from the research recommendations without a separate answer from Daniel (they are low-stakes and reversible; he can change any of them):
- Material 3 with Nouri tokens (04 R1).
- Follow the system dark mode, with a light fallback. A dark version of A still has to be designed.
- Dynamic colour off.
- Red reserved for safety. In A the paprika accent is used for actions, so it must never be the only signal for an error or a warning.
- **Touch targets: 48 × 48 logical px for every control, with at least 8 px between neighbouring targets** (decided from the evidence 2026-12-17, audit pre-pass A11Y-12). One Flutter build serves the web, Android and iOS, so it takes the largest platform minimum: 48 dp for Android and the web, 44 pt for iOS (research/design/03 A1.4 and recommendation O7, the only one that names the web; Part B #1: "the platform minimums"; Flutter's release checklist, 03 A3.1: "at least 48 × 48"; grade C). That is well above WCAG 2.2's 24 px (2.5.8, AA) and meets 2.5.5 (AAA, 44 px) (03 A1.3; the WCAG wording there is unverified, w3.org was blocked). The 8 px gap is a design choice: no opened source gives a number; 03 O7 credits unopened Material guidance. No behaviour evidence for a target size was found in research/behaviour/; the figure rests on accessibility and platform guidance, plus one systematic review of apps for older adults that supports larger, more widely spaced controls (03 A4.1 [O1], grade C). The build still uses 44 px (`NouriSize.touch`), and its tests check only `iOSTapTargetGuideline`. Moving it to 48 and adding `androidTapTargetGuideline` to the accessibility tests is a follow-up after phases 3, 5 and 8 merge, because it repaints goldens they rewrite (docs/audit/prepass.md §6).
- Prompt budget: 1 non-safety push a day by default; the user sets 0–3 at onboarding and can change it in one tap; one shared budget, safety messages outside it. Closed 2026-12-16 in 0012 "Reminders, decided from the evidence", which also sets the eating-disorder, compulsive-use and under-18 gate (at most 1 capture prompt).

**Build order:** the iPhone web-app spike comes first (Today, photo logging and the 112 screen in Flutter web on Daniel's iPhone), then the remaining screens.

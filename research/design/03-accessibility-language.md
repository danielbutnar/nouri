# 03. Accessibility and language: what Nouri must meet, and how it should speak

For decision [0011](../../docs/decisions/0011-design.md). Written 2026-12-16.

**Scope.** This file covers:
- WCAG 2.2 AA essentials for a mobile app.
- The European Accessibility Act (EAA, Directive (EU) 2019/882) and Romania's Law 232/2022: does it apply to the private build, and would it apply if Nouri were published?
- Flutter's accessibility support: Semantics, text scaling, screen readers on Android, iOS and web, and the known gaps of Flutter web. iPhone users reach Nouri through the web app (0010), so the web gaps matter.
- Older users (65+) and low vision.
- Colour-blind-safe palettes.
- Dark mode.
- Romanian typography: comma-below ș ț versus cedilla, which fonts handle it, and OFL licences.
- Romanian versus English tone: "tu" versus "dumneavoastră", and plain-language reading level.

The output is a checklist of requirements with sources (Part C).

**Grades** (same scale as research/behaviour/README.md, quoted: "A = meta-analyses of RCTs. B = RCTs, micro-randomised trials or strong, consistent studies. C = observational, lab, expert opinion, frameworks or industry data"):
- A = meta-analyses of RCTs.
- B = RCTs, micro-randomised trials, or strong, consistent studies.
- C = observational (including prevalence surveys), qualitative, pilot, single lab studies, expert opinion, standards, law text or platform guidelines.
- *Verifier's note:* the display-polarity findings (A4.2–A4.4, A6) are lab experiments, which this scale would normally put at C. They keep **B** only under "strong, consistent studies": several within-subject experiments from two independent groups (Düsseldorf, MIT AgeLab) and a 32-study review agree in direction. Read them as "B−".

Standards and laws are graded C. That does not make them optional: it means they are rules, not evidence about outcomes.

**Currency and access:**
- "Opened" means I read the page, the abstract or the file myself on 2026-12-16.
- "Search summary" means I saw only a search-engine extract. Treat these as **unverified**.
- "Checked locally" means I downloaded the file and inspected it with a script in this session.
- This session's network allowlist blocked w3.org, eur-lex (it returned empty pages), legislation.gov.uk, commission.europa.eu, api.flutter.dev, github.com and the Romanian law sites. So the **exact wording of WCAG and of the EAA could not be opened**. They are quoted from search extracts or from memory and listed under Unverified. Re-check them before 0011 is accepted.

**Privacy.** No personal data was sent anywhere. Searches used only generic terms.

---

## Summary

1. **The law does not force accessibility on the private build, but WCAG 2.2 AA should be the bar anyway.**
   - The EAA binds economic operators who supply covered products and services to consumers. A private app is outside it.
   - If published, Nouri as a nutrition coach is **not one of the six covered service types**. The only plausible route in is "e-commerce services", if paid features are sold through the app.
   - Even then, a microenterprise (fewer than 10 staff, €2 million or less turnover) is exempt for services.
   - Romania transposed the EAA as Law 232/2022 (law of 19 July 2022, published 25 July 2022), applying from 28 June 2025.
   - All of this is C and needs a lawyer before publication.
   - The reason to meet WCAG 2.2 AA anyway: about 20% of Romanians are 65+, and Nouri's users include older people, people with low vision and people on many medicines. The new EU standard EN 301 549 V4.1.1 (published September 2026, search summary) moves to WCAG 2.2, so building to it now avoids a rebuild if Nouri is published.
2. **Flutter is good on Android and adequate on desktop. Flutter web, which is how iPhone users get Nouri today, is the weak spot.**
   - Flutter's own docs say web semantics are **off by default** until the user finds an invisible "Enable accessibility" button. Nouri must call `SemanticsBinding.instance.ensureSemantics()` at start-up on web (Flutter docs, opened, updated 2026-10-23).
   - iOS Safari has a history of keyboard and VoiceOver bugs with Flutter text fields (GitHub issues, search summary).
   - Every release must be tested with VoiceOver on an iPhone in the installed web app. The level-3 emergency screen must work there with a plain `tel:112` link.
3. **Older users and low vision:**
   - **Simplify. Make controls bigger and spread them out.** These were the two cross-cutting rules among 27 from 40 usability studies with people over 60 (systematic review, 2023; C).
   - **Dark text on a light background reads better at every age.** Older adults were tested too (lab experiments, 2013–2017; B).
   - So: a light theme by default, following the system setting. Dark mode is a comfort option held to the same contrast rules, not a legibility feature.
4. **Colour:**
   - About 8% of boys and 1–2% of girls have a colour-vision deficiency (Irish school study, 2021; C, observational prevalence survey). Older users also acquire blue-yellow deficits (for example, in glaucoma).
   - Colour must never carry meaning alone.
   - My own contrast check: the well-known Okabe-Ito colour-blind-safe hues **mostly fail 4.5:1 text contrast on white** as published. Only blue (#0072B2, 5.19:1) passes text contrast, and three of seven (orange, sky blue, yellow) also fail the 3:1 minimum for fills and borders. So use them as *hue families* and darken or lighten them per theme. Do not use the hex values as they are.
5. **Romanian typography:**
   - Always store and show **ș ț (U+0219, U+021B, comma below)**, never ş ţ (U+015F, U+0163, cedilla).
   - Normalise all imported text (food databases, Open Food Facts, model output, user typing) to the comma-below letters.
   - I checked 11 OFL fonts locally: all cover ă â î ș ț. Ten also ship a Romanian substitution table. Strong candidates are **Atkinson Hyperlegible Next** and **Noto Sans**.
   - Bundle the font files in the app rather than fetching them at run time. This avoids an outbound request and fits "never send personal data".
6. **Tone:**
   - I found no study of "tu" versus "dumneavoastră" in Romanian health apps.
   - Practice is mixed. Romanian health brands use "tu" in marketing and "dumneavoastră" in medical warnings and legal text, sometimes on the same screen (search summary).
   - Recommendation: **ask once, on the language screen** (needs Daniel's approval, because 0002 fixed the Tier 0 list) and keep that register everywhere, including fixed safety text and the language model's system prompt.
   - Write both languages in plain language: short sentences, everyday words, about a 6th-grade reading level. The AMA's 6th-grade target is widely cited, and health materials routinely miss it (systematic reviews, 2023–2024; C for the target).

---

## Part A. Findings

### A1. WCAG 2.2: what it is and which criteria matter for Nouri

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A1.1 | WCAG 2.2 became a W3C Recommendation on 5 Oct 2023 (an updated edition is reported for Dec 2024). The W3C announced in 2025 that WCAG 2.2 was approved as an ISO/IEC International Standard. | C (2023–2025) | [W1], [W2] search summaries; **unverified** |
| A1.2 | WCAG 2.2 adds 6 A/AA criteria over 2.1: 2.4.11 Focus Not Obscured (Minimum), 2.5.7 Dragging Movements, 2.5.8 Target Size (Minimum), 3.2.6 Consistent Help, 3.3.7 Redundant Entry and 3.3.8 Accessible Authentication (Minimum). 4.1.1 Parsing was removed. | C (2023) | [W1] from memory; the six-criteria count is confirmed by [E3] (search summary) |
| A1.3 | 2.5.8 Target Size (Minimum), level AA: "The size of the target for pointer inputs is at least 24 by 24 CSS pixels, except when…" There are five exceptions: spacing (a 24-pixel circle around an undersized target does not touch another target), an equivalent control, inline text, user-agent control, and essential. The AAA criterion 2.5.5 asks for 44 × 44. | C (2023) | [W3] (W3C Understanding page, quoted in search summary; **unverified**) |
| A1.4 | Platform minimums are larger than WCAG's: Android 48 × 48 dp and iOS 44 × 44 pt. Flutter tests both with `androidTapTargetGuideline` and `iOSTapTargetGuideline`. | C (2026) | [F3], [F4] opened |
| A1.5 | Contrast: 4.5:1 for normal text and 3:1 for large text (18 pt regular or 14 pt bold and above). Flutter's docs repeat the W3C values and say: "We encourage you to have a contrast ratio of at least 4.5:1 between controls or text and the background, with the exception of disabled components." | C (2026) | [F1], [F4] opened; WCAG 1.4.3 itself unverified |
| A1.6 | The other WCAG criteria that most affect a Flutter mobile and web app are listed in checklist Part C with their numbers. The wording is from memory and is **unverified**: w3.org was blocked. | C | [W1] |

**Interpretation.** For a native app WCAG is guidance by analogy ("CSS pixel" means a logical pixel). EN 301 549 applies WCAG to non-web software, which is how the EU uses it [E3]. Nouri's platform minimums (48 dp) already exceed 2.5.8 (24 px), so the binding WCAG 2.2 additions in practice are:
- 2.5.7: a single-tap alternative to every drag, for example a weight slider or reordering.
- 3.3.7: within one process (for example onboarding, or a meal log), never ask twice for what the person already gave. Tier 0 data is reused. WCAG 3.3.7 covers the same process only; scheduled safety re-checks such as the SCOFF repeat every 3 months while numbers are on (0003 part 4) are deliberate and stay.
- 3.3.8: sign-in with no memory or puzzle test. Allow paste and password managers.
- 3.2.6: help, and the emergency route, sit in the same place on every screen.
- 2.4.11: a focused field is never hidden under the keyboard or a bottom sheet.

### A2. European Accessibility Act and Romania's Law 232/2022

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A2.1 | The EAA covers a closed list of services (Art. 2(2)): electronic communications; access to audiovisual media; elements of air, bus, rail and waterborne passenger transport; consumer banking; e-books; and **e-commerce services**. Health, fitness and nutrition apps are not named. | C (2019) | [E1] from memory; the list ends in "e-commerce services" per [E2] search summary; [E4] search summary says the Commission's list "isn't" naming health or fitness apps. **Article text unverified** |
| A2.2 | "Microenterprises providing services shall be exempt from complying with the accessibility requirements referred to in paragraph 3 of this Article and any obligations relating to the compliance with those requirements." (Art. 4(5)). A microenterprise has fewer than 10 persons and €2 million or less annual turnover or balance sheet. | C (2019) | [E2] search extract quoting legislation.gov.uk; definition from a secondary source; **unverified** |
| A2.3 | E-commerce services are, as I recall the definition, services provided at a distance through websites and mobile apps, by electronic means, at a consumer's request, "with a view to concluding a consumer contract". Selling a paid tier inside the app could fall under this. Selling through the app-store checkout may shift the duty to the store. No authority was found ruling on free or subscription health apps. | C | [E1] from memory; [E2] search summary found no source on free apps. **Unverified; legal question** |
| A2.4 | Application date: products placed on the market and services provided to consumers after **28 June 2025**. | C (2019/2022) | [E1], [R1], [R2] search summaries |
| A2.5 | **Romania: Law no. 232/2022** "privind cerințele de accesibilitate aplicabile produselor și serviciilor" transposes the EAA. It is dated 19 July 2022 (promulgated by Presidential Decree no. 1007 of 19 July 2022) and was published in Monitorul Oficial, Part I, no. 743 of 25 July 2022. | C (2022) | [R1] (EU AccessibleEU Centre listing "Lege nr. 232 din 19 iulie 2022"; decree listing on legeaz.net), [R2], [R3] search summaries. *Fixed by verifier: the original said "promulgated 25 July", which is the publication date.* |
| A2.6 | Enforcement is split by sector. One vendor guide says the Romanian Digitalisation Authority (ADR) handles e-commerce and e-books; ANPC handles consumer banking and most products; ANCOM handles electronic communications. A CNCD member is quoted saying fines of **5,000–15,000 lei**, with dialogue before sanctions. | C (2025) | [R3] search summary (secondary, conflicting sources); **unverified** |
| A2.7 | The harmonised standard is EN 301 549. **V4.1.1 (WCAG 2.2 A/AA, new EAA annex)** was reported adopted on 24 Aug 2026 and published by ETSI on 2 Sep 2026. It was not yet cited in the Official Journal, so V3.2.1 (WCAG 2.1) is still the legal presumption-of-conformity baseline. Deque's post first expected citation around 30 Nov 2026, then updated this to 22 Jan 2027 (search summary, re-checked 2026-12-16). | C (Sept–Dec 2026) | [E3] search summary (Deque, NDA Ireland, DWT, BrowserStack); **unverified** |
| A2.8 | The Web Accessibility Directive (2016/2102) applies to public-sector bodies' websites and apps, not to Nouri. | C | [E4] search summary |

**Interpretation for Nouri.**
- **Private build:** the EAA and Law 232/2022 do not apply. There is no "economic operator providing a service to consumers".
- **If published, free and with no in-app sales:** most likely out of scope. Nouri is not in Art. 2(2).
- **If published with in-app purchases:** e-commerce scope is arguable. The microenterprise exemption probably covers a small team at first.
- Each point is a C-grade reading, not legal advice. Add a line "EAA / Law 232/2022 scope opinion" to the "before publishing" list in 0002.
- The **MDR** review already on that list (0003) is a separate and bigger question. Its usability-engineering standard (IEC 62366-1) would also look at accessibility. Not researched here.

### A3. Flutter accessibility support (Flutter 3.50 docs)

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A3.1 | "Flutter includes first-class framework support for accessibility in addition to that provided by the underlying operating system." The release checklist covers: the screen reader describes all controls intelligibly; legible "at very large scale factors"; contrast of at least 4.5:1; usable in colour-blind and greyscale modes; targets at least 48 × 48; nothing changes context automatically while the user is typing; important actions can be undone. | C (page updated 2026-07-31) | [F1] opened |
| A3.2 | Supported screen readers: Android TalkBack and iOS VoiceOver. On web: VoiceOver on iOS, TalkBack on Android, VoiceOver on macOS, and JAWS and NVDA on Windows. On desktop: Narrator or NVDA on Windows, VoiceOver on macOS and Orca on Linux. Switch Access, Voice Access, Switch Control and Voice Control are listed under mobility. | C (2026-09-29) | [F2] opened; verifier re-opened it and confirmed the mobile and web lists verbatim; the desktop and mobility lists were not re-confirmed |
| A3.3 | **Language of speech:** "inform the screen reader which voice to use by calling `TextSpan.locale`. `MaterialApp.locale` and `Localizations.override` will affect screen reader voices starting from flutter 3.38 release." | C (2026-09-29) | [F2] opened |
| A3.4 | **Text scaling:** "Flutter text widgets respect this OS setting". Test "on a small-screen device configured to use the largest font setting." Android 14+ uses **nonlinear** scaling up to 200%. Flutter supports it after v3.14 through `TextScaler`. Use `TextScaler.scale()`, not `fontSize * factor`. A third-party blog warns that `dart fix` can wrap the scale in `TextScaler.linear` and lose the nonlinear curve. | C (2026-11-23; 2023 migration) | [F4] opened; [F5] search summary |
| A3.5 | Platform flags such as bold text, high contrast and inverted colours are exposed through `AccessibilityFeatures`. My understanding, from memory, is that `MediaQuery.boldTextOf`, `highContrastOf` and `disableAnimationsOf` read them. | C | [F4] opened; API names **unverified** (api.flutter.dev blocked) |
| A3.6 | **Automated checks:** `meetsGuideline(androidTapTargetGuideline)` (48 × 48), `iOSTapTargetGuideline` (44 × 44), `labeledTapTargetGuideline` (every tap or long-press target has a label) and `textContrastGuideline`. All run in widget tests after `tester.ensureSemantics()`. | C (2026-10-23) | [F3] opened |
| A3.7 | **Flutter web, semantics off by default:** "For performance reasons, Flutter's web accessibility is not on by default. To turn on accessibility, the user needs to press an invisible button with `aria-label="Enable accessibility"`." The fix is `SemanticsBinding.instance.ensureSemantics()` at start-up. `SemanticsRole` maps custom widgets to ARIA roles. | C (2026-10-23) | [F6] opened |
| A3.8 | Flutter web 3.50 allows pinch-zoom to 500% (`maximum-scale=5.0`, no `user-scalable=no`). It sets 16 px on hidden inputs so iOS Safari does not auto-zoom. Slider semantics, route landmarks and dialog focus restoration need 3.50 or later. | C (2026-10-23) | [F6] opened |
| A3.9 | Known Flutter web issues: screen-reader users had to pass the last announcement before reaching "Enable accessibility" (#127335); text inputs on iOS web did not raise the keyboard (#110284), with engine fixes for VoiceOver pointer events; email-field selection under semantics was fixed by using `type="text"` with `inputmode="email"`; a screen-reader autofill bug was fixed. VoiceOver in installed PWAs has non-Flutter WebKit bugs (state changes not read; date pickers not opening). | C (2022–2026) | [F7] search summaries; **unverified** |
| A3.10 | **A structural point (my inference):** Flutter web draws to a canvas. Browser features that act on page text (find in page, browser translation, reader mode, user style sheets that change spacing for WCAG 1.4.12) do not reach Flutter's text the way they reach HTML. | C (inference) | Not sourced; **unverified** |

**Interpretation.**
- On Android (and on a future native iOS build), Flutter meets Nouri's needs if the team adds labels, checks targets and tests at 200% text.
- On web, which is the iPhone path for now (0010), three things are mandatory: force semantics on; use Flutter 3.50 or later; test VoiceOver in Safari and in the home-screen web app before every release.
- The 112 hard stop (0003 part 2) must be reachable and readable there. That means focus moves to its heading on appear, a real `tel:112` link, and no reliance on canvas-only gestures.

### A4. Older users (65+) and low vision

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A4.1 | A systematic review of 40 usability-tested studies with people over 60 (2010–2021) produced 27 guidelines. "Simplify" and "Increase the size and distance between interactive controls" were "transversal and of the greatest significance". The other categories were Help & Training, Navigation, Visual Design, Cognitive Load and Interaction. | C (systematic review of usability tests, Sept 2023) | [O1] opened (abstract) |
| A4.2 | "A positive polarity advantage was found for both age groups… Dark characters on light background lead to better legibility and are strongly recommended independent of observer's age." | B (within-subject experiment, 2013) | [D1] opened |
| A4.3 | The positive-polarity advantage "linearly increased with decreasing character size". "Especially with small font sizes, negative polarity displays should be avoided." | B (2014) | [D2] opened |
| A4.4 | Glance reading: legibility thresholds were **worst for negative polarity in dark surroundings**; positive polarity in the dark and *all* conditions under daylight-like light were significantly better. So in bright light polarity mattered little; in the dark, dark mode was worst. The explanation offered is that a brighter screen contracts the pupil and reduces optical aberrations. | B (2017; see grade note) | [D3] opened |
| A4.5 | A review of 32 controlled screen-reading studies (lab studies on desktop LED/LCD monitors, written for emergency-medicine educators) favoured 14-point text over smaller sizes and positive polarity, and found "mixed or minimal evidence" for spacing and italics. Desktop point sizes do not transfer directly to phone sp. | C (conceptual review, 2021) | [D4] opened |
| A4.6 | Romania: about 20.3% of people were 65+ on 1 Jan 2025 (Romania's statistics institute INS, up from 20.0% in 2024; the same figure appears in Eurostat data via a republisher); EU-wide, 22.0% on 1 Jan 2025 (Eurostat). | C (2025) | [O2] search summaries, re-checked by verifier; primary tables not opened |
| A4.7 | Acquired colour-vision loss is common in eye disease of older age. In 151 glaucoma eyes, 33.8% were abnormal on the desaturated D-15 test, mostly diffuse, then blue-yellow. | C (cross-sectional, 2020) | [C2] opened |

**Interpretation.** Older users are not a separate mode. They are the reason the defaults are what they are:
- large body text;
- 48 dp targets with space between them;
- one task per screen;
- labels next to icons;
- no time limits;
- no gesture-only actions;
- a light theme by default;
- a visible way back.

Nouri's 65+ rules (0003: hydration, protein, interactions) mean these users are in scope from day one.

### A5. Colour-blind-safe palettes

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A5.1 | Congenital CVD: 8.3% of boys (95% CI 6.6–10.3) and 1.8% of girls in 1,626 Irish schoolchildren. Deutan was most common (boys 4.8%), then protan (1.7%); tritan 0.5%. | C (cross-sectional prevalence survey, randomly selected schools, 2021; consistent with other mostly White populations) | [C1] opened |
| A5.2 | The Okabe-Ito eight-colour set (black, orange #E69F00, sky blue #56B4E9, bluish green #009E73, yellow #F0E442, blue #0072B2, vermillion #D55E00, reddish purple #CC79A7) was popularised for science figures by Wong (Nature Methods, 2011) as distinguishable under common CVD. | C (2011) | [C3] **not opened** (Wong's companion column [C4] found on PubMed, abstract not available) |
| A5.3 | **My contrast check** (WCAG relative-luminance formula, computed locally). Against white: orange 2.25, sky blue 2.31, bluish green 3.42, yellow 1.32, blue 5.19, vermillion 3.87, reddish purple 3.06. Against #121212: blue 3.61 and all others 4.84–14.17. So **as published, only blue passes 4.5:1 on white, and three of seven (orange, sky blue, yellow) fail the 3:1 non-text minimum on white.** Bluish green (3.42), vermillion (3.87) and reddish purple (3.06) pass 3:1 but not 4.5:1. | C (calculation) | Checked locally; recomputed by verifier (same values). *Fixed: the original said "four of seven".* |
| A5.4 | Colour labels change choices at the point of choice. Nouri's earlier rule: never colour eaten food as good or bad, and colour never carries meaning alone (02 L7, L9). | — | [02-logging-numbers-feedback.md](02-logging-numbers-feedback.md) |

**Interpretation.**
- Pick hues that stay apart under deutan and protan vision: blue versus orange, never red versus green, for any pair that must be told apart.
- Adjust each hue's lightness separately for the light and dark themes until text reaches 4.5:1 and fills and borders reach 3:1.
- Always add a second signal: a label, an icon, a pattern or a position.
- Check final palettes with a CVD simulator and in greyscale. Flutter's own checklist asks for greyscale [F1].
- Because of A4.7 (acquired blue-yellow loss in older eyes), blue versus yellow is not a safe sole contrast either.

### A6. Dark mode

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A6.1 | Positive polarity is better for legibility at all ages and especially for small text (A4.2–A4.4). | B | [D1]–[D3] |
| A6.2 | Within dark themes, "higher brightness contrasts led to better legibility". Background hue made no significant difference. Brighter text was preferred for legibility and comfort. | B (two experiments, 2022) | [D5] opened |
| A6.3 | No study was found on dark mode and battery, sleep or eye strain in health apps. Platform guidance (Material's off-black dark surfaces) was not opened. | — | **Unverified** |

**Interpretation.**
- Offer light, dark and "follow system", with the system as the default. Most phones default to light.
- Dark mode is for comfort and preference. It is not an accessibility feature for low vision: that is the light theme plus high contrast.
- Both themes must pass the same contrast tests, and the 112 hard-stop screen must stay unmistakable in both.
- Honour the platform's high-contrast flag (A3.5) with a higher-contrast palette.

### A7. Romanian typography

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A7.1 | Unicode has separate characters for comma-below **Ș ș Ț ț (U+0218–U+021B, "Additions for Romanian")** and for cedilla Ş ş Ţ ţ (U+015E/F, U+0162/3, Turkish and legacy Romanian). Romanian requires the comma below. Legacy data and old fonts used the cedilla, and some fonts draw cedilla code points with a comma. | C (2002–2010 discussions) | [T1] search summary (Unicode mailing list, Ubuntu and Red Hat font bugs); **the Romanian standard SR 13011 was not found** |
| A7.2 | **Font check (checked locally, npm @fontsource packages, version 5.3.x, Dec 2026).** All 11 fonts cover Ă ă Â â Î î Ș ș Ț ț across their latin and latin-ext subsets: Atkinson Hyperlegible, Atkinson Hyperlegible Next, Figtree, IBM Plex Sans, Inter, Lexend, Noto Sans, Nunito, Open Sans, Roboto and Source Sans 3. All declare **OFL-1.1**; I opened the Roboto LICENSE file and it reads "licensed under the SIL Open Font License, Version 1.1". The ș and ş glyphs are distinct outlines in 10 of 11. *Verifier re-ran the coverage, ROM/MOL and licence check on Atkinson Hyperlegible Next, Noto Sans and Source Sans 3 (2026-12-16): same results.* Caveat: these are web (woff2) subsets; Flutter on Android and desktop bundles TTF or OTF files, so the check must be repeated on the exact files that ship. Those 10 also contain a Romanian (ROM/MOL) OpenType language system, which normally holds the `locl` swap of cedilla to comma. Source Sans 3 has no ROM language system, and its ş and ș have identical bounding boxes, so it probably draws both with a comma. A visual check is needed. | C (checked) | [T2] checked locally |
| A7.3 | The OFL lets you bundle, embed and redistribute fonts in software, including commercial software. You may not sell the fonts alone, and a modified version may not use a Reserved Font Name. Include the licence text. | C | [T3] the licence text comes with each package; FAQ **not opened** |
| A7.4 | **Privacy note:** the `google_fonts` Flutter package offers "HTTP fetching at runtime", and "Matching font files found in assets are prioritized over HTTP fetching" (pub.dev README, v9.0.0, opened by verifier 2026-12-16). A run-time fetch is an outbound request that exposes the device's IP. The switch that disables fetching (`GoogleFonts.config.allowRuntimeFetching`) is named from memory. | C | [T4] opened; API name **unverified** |
| A7.5 | **Romanian formatting conventions:** decimal comma (2,5 g), dot or space for thousands, dd.mm.yyyy dates, 24-hour clock, „quotation marks". | C | CLDR `ro` locale, through Dart `intl`; **unverified** (from memory) |

### A8. Tone: "tu" versus "dumneavoastră", and plain language

| # | Finding | Grade (date) | Source |
|---|---|---|---|
| A8.1 | No study or style guide was found on which form of address Romanian health apps should use. | — | [L1] search summary |
| A8.2 | Practice is mixed. One large Romanian private-clinic app listing opens in "tu" and then says "dosarul dumneavoastră medical". Its terms of use and a research app's disclaimers use "dumneavoastră". A big AI company's Romanian health page uses "tu" throughout. Pattern: marketing and onboarding use "tu"; medical warnings and legal text use "dumneavoastră". This comes from a handful of pages, not a norm. | C (2024–2026) | [L1] search summary; **unverified** |
| A8.3 | A Romanian linguistics article says "tutuire" is fashionable (advertising, banking) while hospitals, schools and the media keep "dumneavoastră". A learner guide says use is generational and regional, and that the higher-status party offers "tu". The middle form "dumneata" is fading. | C (linguistics, date not confirmed) | [L2] search summary; **unverified** |
| A8.4 | The AMA recommends patient materials at a 6th-grade reading level or lower. Systematic reviews find health materials far above it: mean Flesch-Kincaid grade 8.8–14.8 in head and neck cancer; SMOG 7.8–14 in stroke; 8th–10th grade in paediatric orthopaedics. | C for the target (expert recommendation); B that materials miss it (systematic reviews, 2023–2024) | [P1], [P2], [P3] opened |
| A8.5 | Validated Romanian health-literacy tools (HLS19-DIGI, HLS19-NAV and HLS19-COM-P) were still being translated and tested in 2024. There is no validated Romanian baseline to design against yet. | C (protocol, 2024) | [P4] opened |
| A8.6 | Mixed RO/EN text needs language marking for screen readers (`TextSpan.locale`; A3.3). WCAG 3.1.2 Language of Parts says the same. | C | [F2] opened; WCAG **unverified** |

**Interpretation.**
- **Register is a user choice, not a guess.** Older Romanians and people in institutions expect "dumneavoastră". Younger users and a coaching relationship expect "tu". Picking a default by age risks sounding patronising.
- The clean option: one choice on the same screen as the language choice, worded neutrally so it does not presume either form (for example "Formă de adresare: „tu” / „dumneavoastră”", with Romanian „” quotes per A7.5). Under-18s get "tu" by default but can still change it.
- *Scope note:* 0002 (answer 5) fixed the Tier 0 onboarding list. Adding this choice to the language screen keeps the step count the same, but it is still a change to an accepted list and needs Daniel's approval in 0011. Fallback if not approved: default "tu", with a switch in settings.
- Every Romanian string then exists in two registers. ICU `select` in ARB files handles this ({register, select, tu{…} formal{…}}).
- The register is also passed to the model's system prompt, and both versions of every fixed safety text are reviewed.
- Never mix registers on one screen, as the clinic app in A8.2 does.
- English needs no register switch. Keep it warm and direct.
- **Plain language in both languages:** aim for about a 6th-grade level.
  - Short sentences, one idea each.
  - Everyday words, with any medical term explained the first time.
  - Numbers with units.
  - No idioms in safety text.
- No validated Romanian readability formula was found (Unverified). So Romanian text is checked by rules (sentence length, word length, a jargon list) and by reading it aloud, not by a score.

---

## Part B. Recommendations

1. **Standard.** Nouri targets **WCAG 2.2 AA, applied through EN 301 549 V4.1.1 to native and web**, plus the platform minimums (48 dp Android, 44 pt iOS). This is a project rule, not a legal duty, for the private build. Grade C.
2. **Legal.** Add to 0002's "before publishing" list: "EAA / Law 232/2022 scope opinion (e-commerce via in-app purchase? microenterprise?) and accessibility statement". Grade C.
3. **Flutter web (the iPhone path).** Use Flutter 3.50 or later, and call `ensureSemantics()` on web at start-up. Run a VoiceOver smoke test in Safari and in the installed web app on every release: onboarding, capture, Not today and the 112 screen. Track issues #110284 and #127335. Grade C.
4. **Tests in CI (0010).** Every screen gets a widget test with `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline`. Run golden tests at text scale 1.0, 1.3 and 2.0 (nonlinear) in light, dark and high-contrast themes, in RO and EN, and with the longest Romanian strings. Add a persona "Ana, 72, low vision, 200% text, TalkBack" to 0010. Grade C.
5. **Type.**
   - Body 16 sp minimum, with no text under 14 sp.
   - Line height about 1.4–1.5.
   - Left-aligned, no justified text, no all-caps paragraphs.
   - Tabular figures for numbers-on mode.
   - Shortlist **Atkinson Hyperlegible Next** (designed for legibility; claim unverified) and **Noto Sans** (widest script coverage). Choose in 0011 after a visual check of ș ț ă â î at 14–24 sp.
   - Bundle the font files as assets, never fetched at run time.
   - Grade B for polarity (A4, A6). C for the sizes: no study here tested phone body sizes (A4.5 is desktop, 14 pt). C for the rest.
6. **Romanian text pipeline.**
   - One function maps U+015E/F and U+0162/3 to U+0218/9 and U+021A/B on every Romanian input: imports (CIQUAL translations, ANMDMR list, Open Food Facts), user typing and model output.
   - Search and matching treat ş and ș as the same letter, and ignore diacritics as a fallback ("ciorba" matches "ciorbă", "branza" matches "brânză"). Matching word variants such as "sarmale" / "sărmăluțe" needs stemming or synonyms, not diacritic folding.
   - A CI check fails on any cedilla in `ro` ARB files or knowledge YAML.
   - Grade C.
7. **Colour.**
   - Semantic colours are built from CVD-safe hue families (blue / orange / purple / grey). Red is reserved for the level-3 emergency, and even there it comes with a word and an icon.
   - Every colour pairs with a word or icon.
   - Lightness is tuned per theme to 4.5:1 (text) and 3:1 (fills and borders).
   - Greyscale and CVD-simulation checks.
   - Grade C for prevalence (observational survey) and for the method.
8. **Themes.** Light by default, following the system setting. Dark and high-contrast variants meet the same tests. Animations (the 5-of-7 ring) respect the reduce-motion setting. Grade B (polarity), C.
9. **Register.** One neutral choice on the language screen picks "tu" or "dumneavoastră", changeable in settings (Tier 0 change: needs Daniel's approval; fallback "tu" plus a settings switch). ARB `select` handles both. The register goes into the model prompt. Both registers of the safety texts are reviewed. Grade C (no outcome evidence).
10. **Plain language.**
    - Target about a 6th-grade level in EN, measured with Flesch-Kincaid in CI.
    - RO follows the same rules, with a sentence-length cap (about 20 words) and a jargon list.
    - Safety texts stay at or below EN grade 6 in both languages and are read aloud during review.
    - Grade C.
11. **Older-user defaults are the defaults.**
    - One primary action per screen.
    - Icons carry labels.
    - No time-outs (WCAG 2.2.1).
    - Undo for destructive actions.
    - A tap alternative to every swipe or drag (2.5.7).
    - Help and the emergency route in the same place on every screen (3.2.6).
    - Grade C (A4.1).

---

## Part C. Requirements checklist

Level: **M** = must (blocks release of a screen), **S** = should.

### C1. Perceivable

| ID | Requirement | Level | Source | Grade |
|---|---|---|---|---|
| P1 | Every image, icon-only button, chart and ring has a text label. Charts (weight trend, 5-of-7 ring) also give their content as text ("4 of the last 7 days"). | M | WCAG 1.1.1 [W1]; `labeledTapTargetGuideline` [F3] | C |
| P2 | Structure is exposed to assistive technology: headings, lists, buttons, toggles and dialogs use real widgets or `SemanticsRole` (web ARIA roles). | M | WCAG 1.3.1, 4.1.2 [W1]; [F6] | C |
| P3 | Both portrait and landscape work (no orientation lock) on every platform, phones included. WCAG 1.3.4 is level AA, which is Nouri's stated bar, so this is M. | M | WCAG 1.3.4 [W1] | C |
| P4 | Input fields declare their purpose (`autofillHints`: name, email, birth date). | M | WCAG 1.3.5 [W1] | C |
| P5 | Colour is never the only carrier of meaning. | M | WCAG 1.4.1 [W1]; 02 L9 | C |
| P6 | Text contrast is at least 4.5:1 (large text 3:1) in light, dark and high-contrast themes. | M | WCAG 1.4.3 [W1]; [F1], [F4] | C |
| P7 | Text scales to 200% (Android 14 nonlinear, iOS Dynamic Type, browser zoom to 500%) with nothing clipped or overlapping. Use `TextScaler`, never clamp below 2.0 on content. | M | WCAG 1.4.4 [W1]; [F4], [F5], [F6] | C |
| P8 | Content reflows at 320 px width (web and desktop) with no two-way scrolling. | M | WCAG 1.4.10 [W1] | C |
| P9 | Non-text contrast (borders, focus rings, ring segments, toggles) is at least 3:1. | M | WCAG 1.4.11 [W1]; A5.3 | C |
| P10 | Layouts survive larger line, letter and word spacing (test at 1.5× line height). | S | WCAG 1.4.12 [W1]; A3.10 caveat | C |
| P11 | Tooltips and popovers can be dismissed, hovered and do not vanish on their own. | M | WCAG 1.4.13 [W1]; Escape dismiss [F6] | C |
| P12 | The light theme is the default, following the system. Dark mode is optional and meets the same tests. | S | [D1]–[D5] | B |
| P13 | Palette built from CVD-safe hue families; red-green never the only difference; checked in greyscale and CVD simulation. | M | [C1], [C3], A5.3; [F1] | C |

### C2. Operable

| ID | Requirement | Level | Source | Grade |
|---|---|---|---|---|
| O1 | Everything works with keyboard, switch access and external keyboard (web and desktop); logical focus order; visible focus. | M | WCAG 2.1.1, 2.4.3, 2.4.7 [W1]; [F2] | C |
| O2 | No time limits (sessions, onboarding, emergency screen). | M | WCAG 2.2.1 [W1] | C |
| O3 | No flashing more than 3 times a second. Animations respect reduce motion. | M | WCAG 2.3.1 [W1]; reduce motion is a project rule (WCAG 2.3.3 is AAA); [F4] does not mention it, and the Flutter flag name is unverified (A3.5) | C |
| O4 | A focused element is never fully hidden by the keyboard, a bottom sheet or the navigation bar. | M | WCAG 2.4.11 [W1] | C |
| O5 | Multi-finger and path gestures have single-tap alternatives. Activation happens on release (can be cancelled). The visible label is contained in the accessible name. No shake-to-act. | M | WCAG 2.5.1–2.5.4 [W1] | C |
| O6 | Every drag (slider, reorder, swipe-to-dismiss) has a tap alternative. | M | WCAG 2.5.7 [W1] | C |
| O7 | Targets at least 48 × 48 dp (Android and web) or 44 × 44 pt (iOS), with at least 8 dp between them. | M | Sizes: [F3], [F4]; WCAG 2.5.8 [W3]. Spacing: [O1] says "increase the size and distance" but gives no number; the 8 dp figure is a design choice (commonly cited Material guidance, **not opened**) | C |
| O8 | The "Not today" one-tap and the capture button are the largest targets on Today. | S | 0012; [O1] | C |

### C3. Understandable

| ID | Requirement | Level | Source | Grade |
|---|---|---|---|---|
| U1 | The app locale (`ro`/`en`) is set; screen-reader voice follows it (Flutter 3.38 or later); English fragments in Romanian text (and the reverse) carry `TextSpan.locale`. | M | WCAG 3.1.1, 3.1.2 [W1]; [F2] | C |
| U2 | Nothing changes context on its own while the user types or focuses a field. | M | WCAG 3.2.1–3.2.2 [W1]; [F1] | C |
| U3 | Navigation and help (including the emergency route) are in the same place and order on every screen. | M | WCAG 3.2.3, 3.2.6 [W1] | C |
| U4 | Errors are named in text, with a suggested fix. Fields have visible labels (not placeholder-only). Important actions can be undone. | M | WCAG 3.3.1–3.3.3 [W1]; [F1] | C |
| U5 | Never ask again, within the same process, for data already given (Tier 0, allergies, medicines). Prefill or offer a choice. Exception: scheduled safety re-checks (SCOFF every 3 months while numbers are on, 0003 part 4) and confirming a changed medicine list are asked on purpose. | M | WCAG 3.3.7 [W1]; 0003 part 4 | C |
| U6 | Sign-in needs no memory or puzzle test: password managers, paste and autofill allowed; Google sign-in or email link offered. | M | WCAG 3.3.8 [W1]; autofill fix [F7] | C |
| U7 | Plain language: about a 6th-grade level in EN; RO sentence cap of about 20 words and a jargon list; medical terms explained once. | M for safety texts, S elsewhere | [P1]–[P3] | C |
| U8 | One register ("tu" or "dumneavoastră") chosen on the language screen and used everywhere, including fixed safety text and model output. Adding it to Tier 0 needs Daniel's approval (0002 answer 5). | S | A8.1–A8.3 | C |

### C4. Robust and platform

| ID | Requirement | Level | Source | Grade |
|---|---|---|---|---|
| R1 | Custom widgets expose name, role, value and state. Status changes (a log saved, an engine card added) are announced without moving focus. | M | WCAG 4.1.2, 4.1.3 [W1] | C |
| R2 | Web: `ensureSemantics()` at start-up; Flutter 3.50 or later. | M | [F6] | C |
| R3 | A VoiceOver test (iOS Safari and the home-screen web app) and a TalkBack test on every release, covering onboarding, capture, Not today, the lapse screen and the 112 screen. | M | [F1], [F2], [F7] | C |
| R4 | The 112 hard stop: takes focus on appear, its heading is announced, it has a real `tel:112` link, works offline, has no time-out, and uses red plus words plus an icon. | M | 0003 part 2; WCAG 2.2.1, 1.4.1 | C |
| R5 | CI runs the four Flutter guideline matchers on every screen, plus goldens at 1.0/1.3/2.0 text scale × light/dark/high contrast × RO/EN. | M | [F3]; 0010 | C |

### C5. Romanian language and typography

| ID | Requirement | Level | Source | Grade |
|---|---|---|---|---|
| T1 | Only ș ț (U+0219/U+021B) and Ș Ț (U+0218/U+021A) in stored and displayed Romanian. All inputs are normalised. CI fails on any cedilla in `ro` strings or knowledge files. | M | [T1] | C |
| T2 | Search and matching fold ş into ș and fall back to diacritic-free matching. | M | [T1] | C |
| T3 | A bundled OFL font with full Romanian coverage (shortlist: Atkinson Hyperlegible Next, Noto Sans); licence text shipped; no run-time font download. | M | [T2], [T3]; A7.4 | C |
| T4 | Romanian number, date and time formats through `intl` with the `ro` locale (2,5 g; 16.12.2026; 24-hour clock). | M | A7.5 | C |
| T5 | Layouts tested with the longest strings in either language (Romanian often runs longer; not measured here). | S | — | C |

---

## Part D. Unverified (not opened, or only partly)

- **WCAG 2.2 text.** Every SC wording and number in this file, and the Dec 2024 edition and ISO approval, are from memory or search extracts. w3.org was blocked by the network allowlist. [W1]–[W3]
- **EAA Articles 2(2), 3 and 4(5), and the e-commerce and microenterprise definitions.** EUR-Lex returned empty pages, and legislation.gov.uk and commission.europa.eu were blocked. Art. 4(5) is quoted from a search extract. [E1], [E2], [E4]
- **Law 232/2022.** The text was not opened (Romanian law sites blocked). The enforcement split (ADR/ANPC/ANCOM) and the fine range (5,000–15,000 lei) come from secondary sources that partly conflict. [R1]–[R3]
- **EN 301 549 V4.1.1 status:** adoption and publication dates and Official Journal citation, from vendor blogs only. [E3]
- **Whether a subscription sold in-app makes Nouri an "e-commerce service"** under the EAA: no authority found. A legal opinion is needed before publication.
- **Flutter API names** (`AccessibilityFeatures`, `MediaQuery.boldTextOf` etc.): api.flutter.dev was blocked. [F4] names the class only.
- **Flutter web GitHub issues** #110284, #127335, #146291 and #91914: current status not checked (github.com blocked). [F7]
- **The canvas limits of Flutter web** (find in page, translation, user style sheets): my inference, not sourced. A3.10
- **The google_fonts switch name** (`allowRuntimeFetching`). The run-time download itself is now confirmed from the pub.dev README. A7.4
- **The Okabe-Ito / Wong 2011 palette source:** not opened. The hex values are as commonly published; my contrast numbers are computed from those values. [C3]
- **Romania 65+ share (20.3%):** INS and a Eurostat republisher via search; primary tables not opened. [O2]
- **The SR 13011 Romanian keyboard and character standard:** not found.
- **Source Sans 3 cedilla rendering:** inferred from glyph bounds; needs a visual check.
- **"Atkinson Hyperlegible was designed for low-vision readers"** (Braille Institute claim): not opened.
- **A Romanian readability formula** (a Flesch adaptation): not searched to completion.
- **"Tu" versus "dumneavoastră":** no study found. The practice examples come from search extracts of app-store listings and terms pages [L1]. The linguistics article [L2] was not opened.
- **Dark mode effects on battery, sleep and eye strain**, and Material's dark-surface guidance: not researched.

---

## References

**Standards and law**
- [W1] W3C. Web Content Accessibility Guidelines (WCAG) 2.2. W3C Recommendation, 5 Oct 2023 (updated edition reported 12 Dec 2024). https://www.w3.org/TR/WCAG22/ (not reachable; unverified)
- [W2] W3C News. WCAG 2.2 approved as ISO/IEC International Standard (2025). https://www.w3.org/news/2025/web-content-accessibility-guidelines-wcag-2-2-approved-as-iso-iec-international-standard (search summary)
- [W3] W3C. Understanding SC 2.5.8 Target Size (Minimum). https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum (search summary)
- [E1] Directive (EU) 2019/882 on the accessibility requirements for products and services (European Accessibility Act). OJ L 151, 7.6.2019. https://eur-lex.europa.eu/eli/dir/2019/882/oj (page returned empty; unverified)
- [E2] Directive 2019/882, Chapter II / Art. 4, as republished at https://www.legislation.gov.uk/eudr/2019/882/article/4 (search extract only)
- [E3] EN 301 549 V4.1.1 reports: https://www.deque.com/blog/en-301-549-v4-1-1-is-final-what-changed-what-it-means-and-what-you-should-do/ ; https://nda.ie/news/en301549-published ; https://www.dwt.com/insights/2026/09/european-accessibility-act-ict-standards-update ; https://www.browserstack.com/blog/what-en-301-549-v4-1-1-means-for-your-accessibility-strategy/ (Sept 2026; search summaries)
- [E4] European Commission, European Accessibility Act: products and services covered. https://commission.europa.eu/strategy-and-policy/policies/justice-and-fundamental-rights/disability/european-accessibility-act-eaa_en ; Council of the EU, https://www.consilium.europa.eu/en/policies/accessibility-goods-services/ (search summaries)
- [R1] Legea nr. 232 din 19 iulie 2022 privind cerințele de accesibilitate aplicabile produselor și serviciilor. AccessibleEU Centre listing: https://accessible-eu-centre.ec.europa.eu/content-corner/digital-library/lege-nr-232-din-19-iulie-2022-privind-cerintele-de-accesibilitate-aplicabile-produselor-si_en ; text: https://legeaz.net/monitorul-oficial-743-2022/lege-232-2022 (search summary; blocked)
- [R2] Law-firm notes on Law 232/2022: https://chambers.com/articles/accessibility-in-the-spotlight-what-operators-need-to-know-under-law-no-232-2022 ; https://www.amcham.ro/business-intelligence/new-accessibility-obligations-how-law-no-2322022-will-affect-economic-operators-starting-june-28-2025 (search summaries)
- [R3] Gândul interview with a CNCD member (sanctions): https://www.gandul.ro/actualitate/cristian-jura-cncd-despre-noua-lege-privind-accesibilitatea-produselor-si-serviciilor-pentru-persoane-cu-dizabilitati-obligatiile-si-sanctiunile-20587808 ; enforcement split: https://www.qualibooth.com/accessibility/compliance/europe/romania---legea-number-232-2022-digital-accessibility (search summaries)

**Flutter** (all docs state "reflects Flutter 3.50")
- [F1] Flutter docs, Accessibility. https://docs.flutter.dev/ui/accessibility (opened; updated 2026-07-31)
- [F2] Flutter docs, Accessibility technologies. https://docs.flutter.dev/ui/accessibility/assistive-technologies (opened; updated 2026-09-29)
- [F3] Flutter docs, Accessibility testing. https://docs.flutter.dev/ui/accessibility/accessibility-testing (opened; updated 2026-10-23)
- [F4] Flutter docs, UI design and styling. https://docs.flutter.dev/ui/accessibility/ui-design-and-styling (opened; updated 2026-11-23)
- [F5] Flutter breaking changes: Android 14 nonlinear font scaling; Deprecate textScaleFactor in favour of TextScaler. https://docs.flutter.dev/release/breaking-changes/android-14-nonlinear-text-scaling-migration ; https://docs.flutter.dev/release/breaking-changes/deprecate-textscalefactor (search summary). Third-party `dart fix` caveat: https://startdebugging.net/2026/11/migrate-a-flutter-app-from-textscalefactor-to-textscaler/ (search summary)
- [F6] Flutter docs, Web accessibility. https://docs.flutter.dev/ui/accessibility/web-accessibility (opened; updated 2026-10-23)
- [F7] Flutter issues and engine changes: https://github.com/flutter/flutter/issues/127335 ; https://github.com/flutter/flutter/issues/110284 ; https://github.com/flutter/flutter/issues/146291 ; https://github.com/flutter/flutter/issues/91914 ; email-field fix https://dart.googlesource.com/monorepo//+/2cf63ba293f5ab4816c06e5f68182c1dbb520d9c ; autofill fix https://flutter.googlesource.com/mirrors/flutter/+/031c6b8463a1c75d7770f862a472438ac714d296 ; WebKit PWA VoiceOver report https://developer.apple.com/forums/thread/735673 (all search summaries)

**Older users, legibility, polarity**
- [O1] Gomez-Hernandez M, Ferre X, Moral C, Villalba-Mora E. Design guidelines of mobile apps for older adults: systematic review and thematic analysis. JMIR Mhealth Uhealth. 2023;11:e43186. PMID 37733401. DOI 10.2196/43186 (opened, abstract)
- [O2] Romania population 65+ (Eurostat data, republished): https://tradingeconomics.com/romania/proportion-of-population-aged-65-over-eurostat-data.html ; EU: https://ec.europa.eu/eurostat/statistics-explained/index.php/Population_structure_and_ageing (search summaries)
- [D1] Piepenbrock C, Mayr S, Mund I, Buchner A. Positive display polarity is advantageous for both younger and older adults. Ergonomics. 2013;56(7):1116-24. PMID 23654206. DOI 10.1080/00140139.2013.790485 (opened)
- [D2] Piepenbrock C, Mayr S, Buchner A. Positive display polarity is particularly advantageous for small character sizes. Hum Factors. 2014;56(5):942-51. PMID 25141597. DOI 10.1177/0018720813515509 (opened)
- [D3] Dobres J, Chahine N, Reimer B. Effects of ambient illumination, contrast polarity, and letter size on text legibility under glance-like reading. Appl Ergon. 2017;60:68-73. PMID 28166901. DOI 10.1016/j.apergo.2016.11.001 (opened)
- [D4] Pan J, Sheu J, Massimo L, Scott KR, Phillips AW. Learning experience design in health professions education: a conceptual review. AEM Educ Train. 2021;5(2):e10505. PMID 33898909. DOI 10.1002/aet2.10505 (opened)
- [D5] Li Y, et al. The influence of brightness combinations and background colour on legibility and subjective preference under negative polarity. Ergonomics. 2022;65(8):1046-56. PMID 34856871. DOI 10.1080/00140139.2021.2013546 (opened)

**Colour vision**
- [C1] Harrington S, Davison PA, O'Dwyer V. Prevalence of colour vision deficiency in the Republic of Ireland schoolchildren. Clin Exp Optom. 2021;104(1):48-55. PMID 32285548. DOI 10.1111/cxo.13072 (opened)
- [C2] Bayer L, Funk J, Töteberg-Harms M. Incidence of dyschromatopsy in glaucoma. Int Ophthalmol. 2020;40(3):597-605. PMID 31705359. DOI 10.1007/s10792-019-01218-1 (opened)
- [C3] Wong B. Points of view: Color blindness. Nat Methods. 2011;8(6):441. DOI 10.1038/nmeth.1618 (not opened; palette values as commonly published, originally Okabe M & Ito K, "Color Universal Design", 2002/2008, web; unverified)
- [C4] Wong B. Points of view: Avoiding color. Nat Methods. 2011;8(7):525. PMID 21850730. DOI 10.1038/nmeth.1642 (found; no abstract)

**Typography**
- [T1] Unicode mailing list, "U+015F (ş) vs. U+0219 (ș)", 2002: https://unicode.org/mail-arch/unicode-ml/y2002-m02/0426.html ; Ubuntu font bug 635615: https://bugs.launchpad.net/ubuntu-font-family/+bug/635615 ; Red Hat bug 448289: https://bugzilla.redhat.com/show_bug.cgi?id=448289 (search summaries)
- [T2] Fontsource npm packages, version 5.3.1–5.3.2: @fontsource/atkinson-hyperlegible, -atkinson-hyperlegible-next, -figtree, -ibm-plex-sans, -inter, -lexend, -noto-sans, -nunito, -open-sans, -roboto, -source-sans-3. Checked locally with fontTools on 2026-12-16 (cmap coverage, glyph bounds, GSUB ROM/MOL language systems, package licence field).
- [T3] SIL Open Font License 1.1, text shipped in each package (opened in the Roboto package). OFL FAQ: https://openfontlicense.org (not opened)

**Tone and plain language**
- [L1] Romanian health-app pages seen in search: MedLife app listing https://apps.apple.com/ro/app/medlife/id1551985892 ; iMED terms https://www.medlife.ro/termeni-si-conditii-de-utilizare-aplicatiei-imed ; Prepare Romania listing https://apps.apple.com/fr/app/id1553107320 ; OpenAI Romanian health page https://openai.com/ro-RO/index/introducing-chatgpt-health/ (search summaries; register patterns only; no look or assets used)
- [L2] Aioane M. On the allocutive pronoun "tu" in Romanian (Diacronia index): https://www.diacronia.ro/indexing/details/V4006/pdf ; learner guide https://elon.io/grammar/romanian/pragmatics/tu-dumneavoastra (search summaries)
- [P1] Armache M, et al. Readability of patient education materials in head and neck cancer: a systematic review. JAMA Otolaryngol Head Neck Surg. 2024;150(8):713-24. PMID 38900443. DOI 10.1001/jamaoto.2024.1569 (opened)
- [P2] Ahn AB, et al. Readability of patient education material in stroke: a systematic literature review. Top Stroke Rehabil. 2024;31(4):345-60. PMID 37724783. DOI 10.1080/10749357.2023.2259177 (opened)
- [P3] Hecht CJ, et al. Readability of online patient educational materials in pediatric orthopaedics: a systematic review. J Pediatr Orthop. 2023;43(7):e591-9. PMID 36998166. DOI 10.1097/BPO.0000000000002402 (opened)
- [P4] Cordoş AA, et al. ALSATION study protocol: Romanian translation of three health literacy surveys. Stud Health Technol Inform. 2024;321:12-6. PMID 39575771. DOI 10.3233/SHTI241052 (opened)

- [T4] google_fonts package README, pub.dev, v9.0.0: https://pub.dev/packages/google_fonts (opened by verifier 2026-12-16)
- [O2b] INS press release, resident population on 1 Jan 2025: https://insse.ro/cms/sites/default/files/com_presa/com_pdf/poprez_ian2025e.pdf (search summary)
- [R4] Decree no. 1007/2022 promulgating Law 232/2022: https://legeaz.net/monitorul-oficial-743-2022/decret-presedinte-1007-2022 (search summary)

**Internal**
- [02-logging-numbers-feedback.md](02-logging-numbers-feedback.md) rules L7, L9; [01-screens-flows.md](01-screens-flows.md); decisions 0002, 0003, 0005, 0010, 0012.

---

## Verification

Adversarial check by a second agent, 2026-12-16. Same network limits as the author: w3.org, eur-lex (empty page) and lawplayer.com were unreachable, so WCAG and EAA wording is still not checked against the primary text.

**Checked and correct**
- All 13 PubMed records ([O1], [D1]–[D5], [C1], [C2], [C4], [P1]–[P4]) re-opened through PubMed: titles, authors, journals, PMIDs and DOIs match, and every quoted phrase is in the abstract (D1 "Dark characters on light background lead to better legibility and are strongly recommended independent of observer's age"; D2 "linearly increased with decreasing character size"; O1 "Simplify and Increase the size and distance between interactive controls were transversal and of the greatest significance"; P1 "none of the studies reported a mean FKGL of grade 6 or lower"; C1 8.3% boys, 1.8% girls; C2 51/151 = 33.8% on desaturated D-15).
- Flutter docs [F1], [F3], [F4], [F6] and part of [F2] re-opened: the "first-class framework support" sentence, the release checklist (4.5:1 quote, 48 × 48, greyscale, no context change while typing, undo), the four `meetsGuideline` matchers, web semantics off by default with the `aria-label="Enable accessibility"` quote, `ensureSemantics()`, `SemanticsRole`, 500% pinch-zoom and 16 px iOS inputs needing Flutter 3.50, `TextSpan.locale` and the 3.38 note. All footers say "reflects Flutter 3.50"; update dates match (07-31, 09-29, 10-23, 11-23).
- Okabe-Ito contrast ratios recomputed locally: all 14 values match.
- Font check re-run on 3 of the 11 packages: Romanian coverage, ROM/MOL language systems (absent in Source Sans 3) and OFL-1.1 match.
- EN 301 549 V4.1.1 (adopted 24 Aug, published 2 Sep 2026, not yet in the Official Journal) matches current search summaries.
- No contradiction with 0002 (16+, numbers forced off under 18, RO + EN), 0003 (112 hard stop, nothing else shown, no time-out; 65+ rules) or 0012 (5-of-7 ring, one-tap Not today, ≤1 prompt a day). 0010 is correctly cited for the iPhone web path.

**Fixed**
1. Law 232/2022 dates: "promulgated 25 July" → law and promulgation decree of 19 July 2022, published in MO 743 on 25 July 2022 (A2.5, Summary).
2. Okabe-Ito: "four of seven fail 3:1" and "mostly fail 3:1" → three of seven fail 3:1; six of seven fail 4.5:1 (A5.3, Summary).
3. Grade scale: rewritten to match research/behaviour/README.md (the original added "within-subject experiments" to B, which that scale does not contain). Polarity kept at B only as "strong, consistent", flagged B−.
4. CVD prevalence regraded B → C (observational survey) in Summary, A5.1, Rec 7 and P13.
5. Rec 5: "Grade B for size" → B for polarity only; sizes are C (no phone-size study; A4.5 is desktop).
6. 3.3.7 / U5 overgeneralised: WCAG covers the same process only, and the 3-monthly SCOFF repeat (0003 part 4) must not be removed by this rule. Exception added.
7. Register question: it presumed "tu" ("Cum preferi să-ți vorbim?") and used « » instead of Romanian „ ” quotes. Reworded neutrally. Flagged that it changes the Tier 0 list fixed in 0002 and needs Daniel's approval; fallback given.
8. Rec 6 example: "sarmale" → "sărmăluțe" is not diacritic folding. Replaced with real examples.
9. P3 orientation: was S, but 1.3.4 is AA (the stated bar). Now M.
10. O7: the 8 dp spacing was attributed to Flutter docs and [O1], which do not give it. Re-attributed as a design choice. O3: [F4] does not mention reduce motion. Corrected.
11. A4.4 (D3): added that under daylight-like light all conditions were equally good, so the polarity effect is mainly a dark-surroundings effect.
12. A4.5 (D4): added that it is a desktop, lab, education review.
13. A7.4 google_fonts: run-time fetch and asset priority now confirmed from pub.dev [T4]. A4.6: INS source added. A2.7: expected OJ citation date (22 Jan 2027, per Deque update) added.
14. A7.2: added that fontsource files are web woff2 subsets, and Flutter native ships TTF or OTF, so the check must be repeated on the files actually bundled.

**Still unverified**
- Every WCAG 2.2 success-criterion wording and number, the Dec 2024 edition and the ISO approval (w3.org blocked). From the verifier's own knowledge, the six new A/AA criteria, the 4.1.1 removal and the 2.5.8 exceptions look right. They still need a primary check.
- EAA Art. 2(2), 3 and 4(5) text. A search summary paraphrases the e-commerce definition the same way as A2.3, and places it at Art. 3 point (30). The microenterprise thresholds were not confirmed.
- Law 232/2022 text, the enforcement split and the fine range.
- The [F2] desktop and mobility screen-reader lists, the Flutter flag APIs (A3.5), the GitHub issue status (A3.9) and the canvas inference (A3.10).
- Wong 2011 / Okabe-Ito source [C3], the Atkinson Hyperlegible design claim, the tu/dumneavoastră practice examples [L1] and the linguistics article [L2], the CLDR `ro` formats (A7.5) and the Material 8 dp spacing.

**Verdict: sound-after-fixes.** The evidence it cites exists and mostly says what is claimed. The errors were a wrong law date, a miscount in the contrast table, grades inflated relative to the project scale, and two recommendations that clashed with accepted decisions (3.3.7 versus the SCOFF repeat; a Tier 0 addition). The legal and WCAG wording still needs a primary-text check before 0011 is accepted.

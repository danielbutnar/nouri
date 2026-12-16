# 0002. Product scope

- **Status:** Accepted (2026-12-15): all 17 research questions answered
- **Depends on:** research/README.md section 8 (17 open questions), and decisions 0003, 0005, 0009
- **Audit corrections (2026-12-16):** facts corrected and premises added from research/decision-audit/scope-safety.md; log in research/decision-audit/applied.md. Daniel's answers are unchanged.

## What we are deciding
What Nouri does first, for whom, and how deep it goes. The research synthesis lists 17 questions only Daniel can answer. Each is recorded here when answered.

## Principle: private first (Daniel, 2026-12-16)
Nouri is a **private application** for now. Licence or legal restrictions that only apply on publication (non-commercial or research-only datasets, share-alike, reuse permission, MDR) **do not block** the private build. Each one is still recorded in its decision under "before publishing", so a later publication starts from a clean list.
- *Facts noted 2026-12-16:* the GitHub repository is public (`gh api repos/danielbutnar/nouri`, 2026-12-16), so anything committed to it is already published. Sharing the build beyond Daniel matters: MDR "making available" covers supply "free of charge" (Art. 2(27), secondary restatement; whether giving it to friends is a "commercial activity" is untested), and once anyone other than Daniel stores health data in his Firebase project, Daniel is a GDPR controller (the household exemption covers only his own data; research/decision-audit/scope-safety.md I-7).
- *Audit question K (what "private" means) was answered by Daniel on 2026-12-16: Daniel plus family and friends; see "Answers after the decision audit" below.*
- *Audit question C answered by Daniel 2026-12-16 (research/decision-audit/README.md §5): the repo **stays public**. Restricted data (licensed or share-alike text, leaflet text, Daniel's own test messages and health data) lives in a separate private store fetched at build time and never goes into the public repo.*

## Already settled by earlier decisions
| # (research §8) | Question | Answer | Where |
|---|---|---|---|
| 1 | Personal or published? | Personal for now; publishing later would trigger the MDR review | 0003 part 1 |
| 2 | How far into medicine? | All in for the private build (possible causes plus confirming tests; never a confirmed diagnosis or a dose change) | 0003 parts 1, 3 |
| 11 | Storage and AI | Local-first plus Firebase sync: health data in the EU, sign-in data processed in the US (server can read; corrected 2026-12-16, see 0009); language model for conversation, rule engine for every number; separate consent for the model provider | 0009, 0003 part 6, 0005 |
| 14 | Verification sprint | Running: research/verification/ and new areas 10–11 | TASK.md |
| 16 | Groups not yet researched | Being researched in the verification sprint (areas 10–11). Until a group is covered, Nouri gives that group no specific advice | TASK.md |

## Answered 2026-12-15 (batch 1)
| # | Question | Answer |
|---|---|---|
| 3 | Numbers by default? | **Chosen at onboarding**: one clear question ("Do you want to see calories and nutrient numbers?") with a short explanation. **A positive SCOFF screen forces numbers off, as do being under 18 and an eating-disorder history; the user cannot turn them back on while any of these applies** (same wording in 0003 part 4). Otherwise the choice can be changed in settings at any time. *Note (2026-12-16):* the research default was numbers off for everyone (area 09 R15, grade C); the neutral question is Daniel's departure from it. |
| 4 | Minimum age | **16+**, matching Romania's age of digital consent under GDPR. 16–17-year-olds get growth-focused advice, no deficits and numbers hidden (0003 part 5). Under 16: not allowed. |
| 8 | Regions at launch | **Romania first, EU-ready**: Romanian foods, prices and medicine brand names; EFSA reference values, so other EU countries are a data addition later, not a rewrite. |
| 10 | Language | **Romanian and English from day one.** All text, rules and messages are bilingual. |

## Answered 2026-12-15 (batch 2)
| # | Question | Answer |
|---|---|---|
| 5 | Onboarding depth | **Keep Tier 0 as proposed** (target about 2 minutes; *never measured, and 0012 adds more onboarding asks: to be timed with real users*, corrected 2026-12-16): birth date, sex, height and weight, country and city, goals, pregnancy status, eating pattern and fasting, allergies, a short conditions list, medicines (INN/ATC), clinician-set limits, SCOFF plus eating-disorder history, numbers on or off, activity level. Every screen says why it asks. Everything else is asked just in time (Tier 1) or is optional (Tier 2); see research/README.md §3. |
| 6 | Default protein cap | **2.0 g/kg by default; 2.2 g/kg for resistance-trained users in a deficit**; higher only if the user opts in. Kidney-disease and clinician limits always win (0003 part 7). The cap is a Nouri precaution based on the GLP-1 joint advisory (people with obesity on GLP-1 drugs), not a safety limit for healthy adults (audit 2026-12-16). |
| 7 | Vitamin D | **Inform, don't dose.** Nouri explains winter UVB at Romania's latitude (a "vitamin D winter" of about November to February: a model estimate, O'Neill 2016, PMC5037520) and food sources, flags groups to discuss with a doctor (adults **75+**, 1–18-year-olds and pregnancy, per the Endocrine Society 2024; older adults generally, darker skin, little sun and vegans, per the Central and Eastern European consensus), and tailors advice if the user enters a 25(OH)D result. **Nouri never suggests a 25(OH)D test just to check:** the Endocrine Society 2024 suggests against routine testing in the general population, including people with obesity or dark complexion (PMID 38828931, abstract opened). **Daniel's addition:** Nouri also states what official bodies and expert consensus recommend for winter (EFSA's adequate intake of 15 µg/day; the Endocrine Society 2024 position; the Central and Eastern European expert consensus, Pludowski 2022, PMID 35406098), with sources, without prescribing a personal dose. **No Romanian adult guideline was found** (Ordin MS 1240/2019 covers pregnancy, newborns and children; found by search, not opened). Never auto-prescribe; never exceed the EFSA upper limit (100 µg/day) in any statement. The research rule that suggests "considering 800–1000 IU/day" (research/areas/07 Rule 1) is a dose suggestion: it must be rewritten as information before it enters `knowledge/`. *(Corrected 2026-12-16: was "65+" and "Romanian guidance".)* |
| 9 | Religious calendars | **Romanian Orthodox calendar, all strictness levels** (general, strict, monastic; fish and oil days), with nutrient checks during fasts and the INR-check prompt for vitamin K antagonists at the start and end of long fasts. Other calendars later. **Data (added 2026-12-16):** fish, oil and wine dispensations are set each year by the Romanian Patriarchate's calendar (e.g. 14 fish days in the 2026 Nativity fast; fixed-feast fish days on any weekday), so the calendar needs **yearly official data** plus the Easter computation for movable dates. No machine-readable official source was found; reuse terms are unchecked (before publishing). |

## Answered 2026-12-15 (batch 3)
| # | Question | Answer |
|---|---|---|
| 12 | Paid data | **Free now, paid if published.** Personal build: interaction rules hand-built from SmPCs and the research; FODMAP from published lists; prices estimated. Licences (interaction database, FODMAP, price data) revisited before any publication. |
| 13 | Clinical review | **Claude plus an independent AI reviewer now**: every rule is traced to its source and checked by a separate reviewer agent before it ships. **A human dietitian or doctor must review the rules and red-flag wording before any publication.** |
| 15 | Food cost | **Core feature, with estimated Romanian prices** per ingredient (no scraping), refined later. *(Superseded 2026-12-16: real weekly supermarket prices from the Competition Council's monitor, collected politely without asking first; 0006 "Prices: Daniel's override".)* |
| 17 | Wearables | **Apple Health and Health Connect, Garmin, and Strava.** Order to set in design: the phone hubs first (they also bring data from other devices), then Garmin (needs developer programme approval) and Strava. Device calorie numbers are shown as rough ranges (research). *Facts noted 2026-12-16 (Strava primary-verified on review: strava.com/legal/api and /legal/api_policy, both "Effective Date: June 1, 2026", opened 2026-12-16, scope-safety.md "Primary check"):* Strava's API Policy s. 5.3 bars using Strava Data or anything derived from it "in connection with the development, training, evaluation, or operation of any AI Application", including "ingestion into a context window" (only Strava's own MCP is exempt). It also says: "You may not combine Strava Data with other customer data for these or any other purposes" (s. 5.4), no storage in a "Persistent Index" (s. 5.5), no caching beyond 7 days (s. 6.2), and the Standard Tier is limited to 10 users with an active Strava subscription required (s. 3.3). This is a contract term, so it applies to the private build. Whether a rule engine combining Strava activity with Nouri's logs is allowed under s. 5.4 is **not settled** (open for Daniel; developers@strava.com is the contact route, s. 2.2). The server/OAuth need and all Garmin points stay secondary (developers.strava.com and developer.garmin.com unreachable). Garmin's programme is business-oriented, new approvals are reportedly paused, and it pushes data to a server Nouri doesn't have. Health Connect works only in the native Android build. *Audit question E answered 2026-12-16: Daniel uses both; Strava data never goes to the model (see "Answers after the decision audit" below).* |

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/scope-safety.md (0002 P1–P24).

| Premise | Source | Status |
|---|---|---|
| A build used only by Daniel is not "placed on the market" (MDR) | MDR Art. 2(27) via legislation.gov.uk restatement; EUR-Lex not opened | secondary (sharing with others, even free, untested) |
| 16 is Romania's age of digital consent (GDPR Art. 8 default; no derogation) | White & Case, FRA, Lex Mundi summaries; Law 190/2018 not opened | secondary |
| Romania's "Digital Age of Majority" bill (PL-x 356/2025) is not law | cdep.ro committee records, May 2026 (search) | secondary |
| Under-18s: growth focus, no deficit, numbers hidden | AAP 2016 via research area 09 | secondary |
| EFSA reference values make Nouri EU-ready | EFSA 2017 DRV summary report (p-efsa-eu-law) | verified |
| A validated Romanian SCOFF exists | PubMed "SCOFF AND Romania": none; SCOFF authors' 2024 review PMC11039549 | secondary (searched; none found; see 0003 part 4) |
| Tier 0 takes about 2 minutes | none | unresearched (never measured) |
| Protein cap 2.0 g/kg; 2.2 g/kg for trained users in a deficit | GLP-1 joint advisory (area 03 [62]); Morton 2018, ISSN, IOC (area 02) | cap: app choice; 2.2 g/kg: verified (abstracts) |
| Kidney-disease limits win over the protein cap | KDIGO 2024 (p-kidney-who) | verified |
| Vitamin D winter at 44–48° N lasts about November to February | O'Neill 2016, PMC5037520 (model) | secondary (model estimate) |
| EFSA vitamin D AI 15 µg/day, UL 100 µg/day | EFSA 2017 DRV summary; EFSA 2023 UL | verified |
| Endocrine Society 2024: empiric vitamin D for 1–18 y, 75+ y, pregnancy; no routine 25(OH)D testing | Demay 2024, PMID 38828931 (abstract opened) | verified |
| Central and Eastern European consensus: 800–2000 IU/day for healthy adults | Pludowski 2022, PMID 35406098 (via area 07) | secondary |
| Romanian adult vitamin D guidance | none found; Ordin MS 1240/2019 covers pregnancy and children (search, not opened) | unresearched |
| Orthodox dispensation days can be computed | basilica.ro (area 07); Romanian press 2026 | unresearched as a data source: they change yearly |
| INR check for VKA users around long fasts | Ramadan and warfarin studies (gaps §2.2) | secondary (extrapolated, grade C) |
| Strava's API terms allow its data near a language model | strava.com/legal/api and /legal/api_policy (effective 2026-06-01, opened 2026-12-16) | verified false: s. 5.3 forbids AI use incl. context windows; s. 5.4 also bars combining with other data (see #17) |
| Estimated Romanian prices without scraping | research §7.4 | unresearched (see 0006) |

All 17 questions from research §8 are answered. Next: the open questions in research/behaviour/README.md §7 (decision 0012).

## First version and personal setup (Daniel, 2026-12-16)
- **The first version Daniel uses daily is a broad baseline.** It covers most of the features already decided: logging, safety, the weekly ring, recipes, planning and shopping, prices and household. It is not a minimal slice. Building can still happen in steps, but "ready to use" means this baseline.
- **Personal setup happens inside the app, for every user, not only Daniel.** Goals, routine, what you cook and what you dislike are all asked there. Dislikes are picked from a comprehensive list of foods covering the majority of common foods, not typed in.

## Answers after the decision audit (Daniel, 2026-12-16)
- **Daniel uses both Garmin and Strava**, so both stay in scope. Constraints from the audit (Strava terms since verified at source, see #17): Strava's API Policy bars AI/ML use of its data, so Strava data never goes to the language model, and the rule engine may use it. Garmin's developer programme is business-oriented and needs approval. Both need a server for OAuth or push (secondary), which could be the same free Cloudflare Worker that sends reminders. *Review note 2026-12-16:* the primary Strava terms (see #17) also limit storage (7-day cache, no persistent index) and combining Strava Data with other data, so how far the rule engine may use it is open. On the iPhone web app, Apple Health cannot be read. Fallbacks: Garmin/Strava file export (FIT/GPX) or the Worker route.
- **"Private" means Daniel plus family and friends**, used free and not sold. Consequences, researched in research/household/ (0014): each person gives their own consent for their health data, data access is separated per person, and the GDPR household exemption may not cover data held on behalf of friends in the cloud. Restrictions that only apply on publication still do not block this, but sharing with friends counts as distribution for the share-alike and permission terms. Nothing restricted is shipped to friends without checking.
- **Strava dropped, Garmin is the activity source (Daniel, 2026-12-16).** Strava's API Policy (effective 2026-06-01, verified) forbids using its data in any AI Application, combining it with other customer data, or caching it for more than 7 days. Garmin is used instead. Its developer terms are still unverified (the site was unreachable), and FIT/GPX file export from Garmin Connect is the fallback.

## Later: personal calendar connection (Daniel, 2026-12-16)
Daniel suggested a nice-to-have for the future: connect to the person's own calendar (Google or Apple), so that planning and reminders fit busy days (for example, an easy dinner on a late-meeting day, or no reminder during a meeting). It is not in the first version. When it is taken up, it needs:
- its own behaviour evidence check, under the ground rule in docs/decisions/README.md;
- a privacy note, because calendar data is personal data.

## Later: fitness app connection (Daniel, 2026-12-16)
Daniel would also like Nouri to connect to a fitness app in the future, possibly one built alongside Nouri. Garmin stays the activity source for now (see "Answers after the decision audit"). Not in the first version.

## Platforms: iPhone, Android and desktop (Daniel, 2026-12-16)
Daniel: Nouri should be available "not only on iPhone but also on Android and on desktop. That means Windows, Mac, Linux … we should also handle that at one point."
- **Now:** the web app at danielbutnar.github.io/nouri already opens in any browser. On Android (Chrome) and on desktop (Chrome or Edge on Windows, macOS, Linux) it can be installed like an app. Design A is phone-shaped, so on a wide screen it needs at least a centred phone-width layout until a desktop layout is designed.
- **Later phase ("Platforms"):** native builds from the same Flutter code, all free and unpublished: an Android APK installed directly (this also unlocks Health Connect, #17), Windows and Linux builds, and a macOS build (built on GitHub's macOS runners, which are free for a public repo; unsigned, so first launch needs "Open anyway"). A native iPhone app still waits on the Apple Developer decision.
- Each platform gets its own checks (layout at its screen sizes, storage, notifications) and the same behaviour and safety rules. A desktop layout gets its own design pass in design A's style.

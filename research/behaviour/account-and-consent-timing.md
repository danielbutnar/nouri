# When to offer an account, and how to ask for health-data consent

Short note for phase 5 slice S5 (docs/phases/phase-5-sync.md, "Slice S5"). Written 2026-12-17 because research/behaviour/ had nothing on the timing of account creation or on consent granularity. Grades as in README.md (A meta-analyses of RCTs, B RCTs or strong consistent studies, C observational, lab, survey, expert or industry data).

**Plain summary.** No study tests account timing or consent switches in a nutrition or health app. What exists comes from online shopping, usability practice, cookie-consent experiments and health-record consent pilots. All of it is grade C for Nouri, and it all points the same way: never require an account before the app is useful; offer it once the person has something worth keeping; keep sensitive switches off by default; give one choice per kind of data.

## 1. A required account costs completion (grade C, transferred from e-commerce)
- **K1.** Baymard Institute's checkout survey (1,026 US adults who shopped online in the previous three months, article updated November 2025): 18% said they had abandoned an order because "the site wanted me to create an account". https://baymard.com/blog/cart-abandonment-rate (figure as reported in the search result summary; the page could not be opened from this session because the host is blocked, so check it before quoting it anywhere else). Other sites quote 24–35% and attribute it to Baymard. Those numbers were not traced to a Baymard page and are not used here.
- **K2.** Nielsen Norman Group, "Login Walls" (https://www.nngroup.com/articles/login-walls/): asking people to create an account before they can use a site or app "is only justified in rare cases. Usually, people go away, rather than scale a wall". On mobile: "there may be no next time". This is expert usability guidance, not a trial. It was read through the search result summary only, because the host is blocked from this session.
- **Applied:** an account is never required. Local-only stays the default, and both new account screens are skippable.

## 2. Offer the account when it is worth something (grade C)
- **K3.** Baymard's "delayed account creation" guidance (https://baymard.com/blog/delayed-account-creation) moves account creation to the order confirmation page, after the task is done, so it does not distract from the task. It was read through the search result summary only, for the same reason as K1.
- **In this folder:** 01 S11 asks for onboarding that is short and puts value first (B/C; no RCT of onboarding variants in nutrition apps). 05 S4 places the "bring someone" invite after week 2, not in onboarding.
- **Applied:** the "keep your data in an account" offer comes at the end of setup, after the answers exist. A household is named only as a reason to have an account, and setup sends no invite.

## 3. Defaults stick, and a pre-selected "accept all" raises sharing and regret (grade B/C)
- **K4.** Johnson EJ, Goldstein D. Do defaults save lives? *Science* 2003;302(5649):1338–9. PMID 14631022. DOI 10.1126/science.1091721. In organ donation, the default drives the choice.
- **K5.** Machuletz D, Böhme R. Multiple purposes, multiple problems: a user study of consent dialogs after GDPR. *PoPETs* 2020(2):481–498. DOI 10.2478/popets-2020-0037. Lab experiment, n = 150 students: a pre-highlighted "select all" button made people accept more purposes, recall their choices less well, regret them more often and rate the dialog as more deceptive. Showing one purpose or three made no significant difference to the decisions. (Read from the abstract and indexed listings; the full text was not opened.)
- **K6.** Nouwens M, Liccardi I, Veale M, Karger D, Kagal L. Dark patterns after the GDPR: scraping consent pop-ups and demonstrating their influence. *CHI 2020*. DOI 10.1145/3313831.3376321. Field experiment, n = 40, 8 designs: removing the opt-out button from the first page raised consent by 22–23 percentage points, and granular controls on the first page lowered it by 8–20 points. (Read from the abstract through a search result; arxiv.org is blocked from this session.)
- **Applied:** every health switch starts off, with no "share all" button. Turning one on is a deliberate act per kind. "Not now" or "Later" is always on the same screen as "Turn on".

## 4. People want health-data consent per kind, and willingness differs by kind (grade C)
- **K7.** Karway G, et al. My data choices: pilot evaluation of patient-controlled medical record sharing technology. *Health Informatics J* 2022;28(4). DOI 10.1177/14604582221143893. Pilot, n = 199 patients with behavioural health conditions and guardians. All participants wanted granular control. 55% said that choosing by data type, recipient and purpose made them more willing to share, and 83% said the data-type categories matched their preferences.
- **K8.** Kim H, et al. iCONCUR: informed consent for clinical data and bio-sample use for research. *JAMIA* 2017;24(2):380–387. DOI 10.1093/jamia/ocw115. In a pilot in 4 clinics, 126 of 394 participants changed their choices by category. They were most willing to share demographics and body measurements and least willing to share family history and financial data. Tiered consent did not lower participation much.
- **K9.** Shojaei P, Chow YW, Vlahu-Gjorgievska E. User privacy concerns and preferences in mHealth applications. *Stud Health Technol Inform* 2025;329:229–233. DOI 10.3233/SHTI250835. Qualitative survey analysis: people ask for granular consent options and customisable privacy settings.
- (PubMed search, 2026-12-17, via the PubMed connector.)
- **Applied:** the single "Health answers" switch becomes one switch per kind (0003 part 6 already requires this; K7–K9 support it). There are five kinds rather than more, because the kinds follow the data the app actually holds. K5 found no difference between one and three purposes.

## What is not known
- No study compares "sign in to restore" at the start of setup with no such choice. The design rests on avoiding a second setup (burden, 01 S11), on the merge gap recorded in phase 5 A3, and on not asking the eating questions twice.
- No study tests account offers or consent screens in nutrition apps, in Romanian, or with this population.
- K1–K3 are industry and usability sources about shopping and websites, not health apps.

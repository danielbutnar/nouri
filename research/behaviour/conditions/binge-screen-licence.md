# Binge-eating screen: licence and Romanian availability

For Daniel. Date: 17 December 2026. Plain English, short sentences.

**What this file is.** Part 2 of choosing the binge-eating screen that decision [0003](../../../docs/decisions/0003-safety-boundary.md) part 4.1 and [gaps S1](../gaps.md) require before the "Lose body fat" goal can be offered (phase 8 withholds the goal until a screen exists; [0015](../../../docs/decisions/0015-adaptation-by-need.md) item 9 puts binge eating in wave 1 "once the screen is chosen"). Part 1 (validity: sensitivity and specificity against interview, DSM-5 fit, length) is a sibling file. This part answers, for each candidate: who holds the copyright, what the licence says, whether permission or money is needed, whether the items may be shown in a free private app and stored in this **public** repo, and whether a Romanian translation or validation exists.

**How the screen is used** (unchanged, 0003 4.1 and [README](README.md) §3.6): a **gate**. A positive result turns protections on (no deficit, numbers off, GP or eating-disorder-service note). It is never shown as a score and never called a diagnosis. Licence questions below are about showing the items and storing them, not about any score display.

**Method.** PubMed searched with generic words only (each instrument name, plus "Romanian" or "Romania" with "binge", "eating disorder", "validation", "psychometric"). Copyright status read from PubMed/PMC metadata. Two full texts read in PMC: Yanovski 2015 (QEWP-5, [L4]) and Gewirtz-Meydan 2025 (BEDS-7 across 42 countries, [L2]); the EDE-QS paper [L6] was searched for licence text. Licence pages for CREDO (EDE-Q), the Oregon Research Institute (EDDS), PhenX and InsideOut **could not be opened** (blocked hosts in this session); where a statement below comes only from a web-search summary it is marked *secondary*. Short phrases only are quoted. No personal data in any query.

**This is not legal advice.** It records what the sources say; where they are silent, it says so.

---

## 1. The answer in one table

"Private app" = shown to Daniel's family and friends in a free app that is not sold. "Public repo" = item wording committed to this GitHub repository.

| Instrument | Copyright holder | Licence terms found | Permission / cost | Items in free private app | Items in public repo | Romanian translation or validation |
|---|---|---|---|---|---|---|
| **QEWP-5** (Yanovski 2015) [L4] | Authors (Yanovski, Marcus, Wadden, Walsh); article in Int J Eat Disord (Wiley) | **Primary, verified:** "may be used by investigators and clinicians without cost", source cited, "copyright observed". **Adapting or translating needs permission** from Dr Marsha Marcus (University of Pittsburgh), contact in the paper | Free to use. **Romanian version needs written permission** | Yes (English). Romanian only after permission | Not covered by the grant (it covers use, not publication). Keep item text in the private store | **None found.** Brazilian Portuguese adaptation [L5a] and validation [L5b] exist |
| **BEDS-7** (Herman 2016) [L1] | **© 2014 Shire US Inc.** (Shire is now part of Takeda; *secondary, not verified*). Article © 2016 Physicians Postgraduate Press; its PDFs say it is "illegal to post" them | **None found.** No Shire, Takeda or journal page gives reuse terms. Widely hosted by clinics and charities (e.g. InsideOut Institute) without stated terms | **Unclear: ask Takeda.** No fee seen | Probably tolerated in practice, but not granted in writing | **No** without written permission | **None.** Translated into 25 languages for the International Sex Survey [L2]; **Romania was planned but dropped** ("could not get timely ethical approval"). Translations are on OSF (not opened); no Romanian file is expected |
| **BES** (Gormally 1982) [L3] | © 1982 Pergamon Press (now Elsevier) | **None found.** Circulates freely; commercial platforms sell digital versions; no publisher or author statement | Ask Elsevier (permissions) | Grey: no grant found | **No** without permission | **None found.** Arabic, Spanish, Turkish validations exist; no Romanian |
| **EDE-Q 6.0** binge items (13–15) (Fairburn & Beglin 2008) | © 2008 Christopher G. Fairburn and Sarah Beglin; administered by CREDO, Oxford | *Secondary (CREDO page via search, CamCOPS, CORC):* free "for non-commercial research use only", "no permission need to be sought"; commercial use or chargeable software needs a CREDO licence | Free for non-commercial use. Translations: contact CREDO | Yes (non-commercial clinical use; a free private app fits, *secondary*) | Grey: the grant covers use, not public republication. Keep item text in the private store | **No published Romanian version or validation found.** Romanian studies used "the EDE-Q" without reporting a validation [L10], [L11]. CREDO's translation list could not be checked |
| **EDE-QS** (Gideon 2016) [L6] | Article © 2016 Gideon et al, **CC BY 4.0** (PLOS ONE; form in S2 Appendix). Item wording is **derived from the EDE-Q**; circulated forms credit "© Fairburn and Beglin" (*secondary*) | Article CC BY; whether CC BY reaches the EDE-Q-derived wording is not settled | Treat as EDE-Q terms (free non-commercial) | Yes, as for EDE-Q | Grey, as for EDE-Q | None found (Chinese, Arabic parent versions exist) |
| **EDDS / EDDS-5** (Stice) | Eric Stice | Distributed free from his measures page at the Oregon Research Institute (*secondary*; page not opened). One low-reliability source says fees may apply for commercial or large-scale use | Probably free for non-commercial use; **confirm with the author** | Probably yes (unconfirmed) | Unconfirmed: ask | None found |
| **SCOFF** + one Nouri binge question | SCOFF: © 1999 BMJ (Morgan, Reid, Lacey) [L7]. The extra question: Nouri's own wording | SCOFF: no open licence; 0003 already decided "for the private build, reuse needs no permission" and to confirm terms before publication. Nouri's own question: no third-party rights | SCOFF as 0003. Own question: none | Yes | SCOFF English is **already** in this repo (`packages/engine/lib/src/profile/scoff.dart`) under 0003's decision. Own question: yes | SCOFF: no validated Romanian version; used unvalidated in Romania [L8]. Own question: Nouri translates |
| **Single-question screens** (e.g. VA Binge Eating Screener, Dorflinger 2017 [L9]) | Article © 2017 Elsevier; authors are VA staff | No licence statement found. A single short question has thin protection, and Nouri can write its own equivalent | None needed for Nouri's own wording | Yes (own wording) | Yes (own wording) | None (own Romanian wording) |
| **ESP** (Cotton 2003, 4 items) [L12] | © 2003 Society of General Internal Medicine; free full text in PMC | No licence statement | Not checked further (not binge-specific) | Grey | Grey | None found |
| **ADO** (adolescent binge-eating questionnaire) | French, adolescents with obesity | Not found | — | **Out of scope:** adolescents, and Nouri gives no deficit under 18 (0003 part 5) | — | None |
| **"ISBEDS"** | **Not identified.** No instrument by this name in PubMed or web search | — | — | — | — | — |

### Romanian-available eating-disorder instruments (none is a binge screen that fits)

| Instrument | Romanian status | Why it does not fit |
|---|---|---|
| **EDI-3** (Garner; PAR) | Commercial Romanian adaptation and norms by Cognitrom, Cluj (Miclea, Joja, Albu; *secondary*). Used with Romanian students (37.1% "at risk", Craiova, Frontiers 2025, *secondary*) | Paid, licensed test with 91 items; cannot be put in an app or repo; not a binge screen |
| **EAT-26** | Used in Romanian adolescents; confirmatory factor analysis showed "suboptimal fit" [L13] | Not a binge screen; restrictive-eating focus; 26 items |
| **DEBQ** | Romanian adult validation (Nutrients 2021, *secondary*) | Eating style (emotional, external, restrained), not a disorder screen |
| **CTFEQ-R21** | Preliminary Romanian version for children [L14] | Children; eating style |
| **SCOFF** | Unvalidated Romanian use [L8]; already Nouri's gate | Weak for binge-eating disorder (0003 4.1) |

**Bottom line for Romanian.** No binge-eating screen has a published Romanian translation or validation. Whatever is chosen, the Romanian version will be a Nouri translation, **marked unvalidated**, exactly as 0003 already does for the SCOFF, PHQ-2, GAD-2 and AUDIT-C.

---

## 2. What this means for Nouri

1. **Is a non-validated Romanian translation acceptable for a gate?** Yes, by the rule 0003 already applies (part 2.1 and 4.1): a gate only *adds* protections, so a Romanian version that is less sensitive than the English one can miss people but never removes a protection from anyone; a negative result is never treated as reassurance; the alerts (4.4) and re-screens keep running. The method is the same: forward translation, blind back-translation, reconciliation, translators recorded in `knowledge/`, version marked unvalidated, English original on offer. Grade **C** (a Nouri rule; no study tests unvalidated gates). One condition is new: **where the licence requires permission to translate (QEWP-5; probably BEDS-7), the Romanian text may not be made until permission is in writing.**
2. **The public repo.** None of the candidates has a licence that clearly allows publishing its item wording in a public repository. For any instrument chosen, the item text (both languages) belongs in the **private store**, and this repo holds only item ids, the scoring rule and the citation. That follows CLAUDE.md ("restricted data goes to the private store, never this public repo"). *Noted, not changed here:* the SCOFF English wording is already in `scoff.dart` under 0003's "reuse needs no permission" decision for the private build; whether that covers a public repo is the same open question.
3. **Asking permission is a legal step**, so under CLAUDE.md it would be Daniel's (or done in his name with his OK). It costs nothing in the cases found. What would be asked:
   - **QEWP-5:** permission to translate into Romanian (Dr Marsha Marcus, University of Pittsburgh). Use in English needs none.
   - **BEDS-7:** permission to use, translate and store the items (Takeda, as Shire's successor; or the corresponding author).
   - **EDE-Q / EDE-QS:** none for non-commercial use; optionally ask CREDO whether a Romanian EDE-Q translation exists.
   - **BES:** Elsevier permissions.
4. **A licence-free fallback.** Nouri can write its own short binge questions mapped one-to-one to the DSM-5 criteria (episodes, loss of control, distress, at least weekly for 3 months, no regular compensation). No third-party rights apply, and both languages can live in the repo. Cost: **no validation at all**, in either language, so its accuracy is unknown; Part 1 must weigh that against a validated English instrument with an unvalidated Romanian translation. Grade **C**.
5. **Licence ranking alone** (validity is for Part 1): clearest is **QEWP-5** (free, written terms, a named contact for translation), then **EDE-Q binge items / EDE-QS** (free non-commercial, terms *secondary*), then **EDDS-5** (probably free, unconfirmed), then **BEDS-7** and **BES** (no terms found; permission needed for anything beyond private use). A Nouri-written item set has no licence cost but no evidence.

---

## 3. Evidence check

| Claim | Source | Status |
|---|---|---|
| QEWP-5 free to use, cite source, observe copyright; translation needs permission from M. Marcus | [L4] full text, PMC | verified (primary) |
| QEWP-5 "should not be used to make a diagnosis" | [L4] | verified |
| BEDS-7 © 2014 Shire US Inc.; journal PDF "illegal to post" | web search of the journal's supplement PDF | secondary |
| No BEDS-7 licence page found | web search (3 queries) | absence of evidence |
| BEDS-7 in 26 languages; Romania dropped for lack of ethics approval | [L2] full text, PMC | verified |
| BES © 1982 Pergamon; no licence found | scanned article copies via search; PubMed has no copyright data | secondary |
| EDE-Q free for non-commercial use, no permission needed; commercial needs CREDO licence | CREDO page, CORC, CamCOPS via search | secondary (CREDO page not opened) |
| EDE-QS article CC BY 4.0; form in S2 Appendix | PMC copyright metadata; [L6] full text | verified |
| EDE-QS wording credited to Fairburn & Beglin | circulated form via search | secondary |
| EDDS free from ORI page | PhenX via search | secondary; page not opened |
| No Romanian BEDS-7, QEWP-5, BES, EDE-Q validation, EDE-QS, EDDS | PubMed searches (Dec 2026) and web searches | absence of evidence |
| SCOFF used unvalidated in Romanian adults | [L8] abstract | verified (matches 0003) |
| EAT-26 suboptimal fit in Romanian adolescents | [L13] abstract | verified (matches 0003) |
| EDI-3 Romanian adaptation by Cognitrom | Romanian-language article reference list via search | secondary |

**Not checked (and why):** the OSF translation folder of the International Sex Survey, the CREDO translation list, the ORI Stice measures page, PhenX and InsideOut pages (hosts blocked in this session); the BES and VA-BES full texts (paywalled). Before any release beyond the private build, these should be opened and this table updated.

---

## References

- [L1] Herman BK, et al. Development of the 7-item Binge-Eating Disorder Screener (BEDS-7). Prim Care Companion CNS Disord 2016;18(2). PMID 27486542. doi:10.4088/PCC.15m01896. Article © 2016 Physicians Postgraduate Press.
- [L2] Gewirtz-Meydan A, et al. Cross-cultural validation of the Binge Eating Disorder Screener-7 (BEDS-7) across 42 countries. Int J Eat Disord 2025. PMID 40040591. PMC12067514. doi:10.1002/eat.24365. n = 82,243 online adults, 26 languages; no interview criterion ("lacks criterion validity data").
- [L3] Gormally J, Black S, Daston S, Rardin D. The assessment of binge eating severity among obese persons. Addict Behav 1982;7(1):47–55. PMID 7080884. doi:10.1016/0306-4603(82)90024-7.
- [L4] Yanovski SZ, Marcus MD, Wadden TA, Walsh BT. The Questionnaire on Eating and Weight Patterns-5: an updated screening instrument for binge eating disorder. Int J Eat Disord 2015;48(3):259–61. PMID 25545458. PMC4374019. doi:10.1002/eat.22372.
- [L5a] Moraes CEF, et al. Cross-cultural adaptation of the Brazilian version of the QEWP-5. Trends Psychiatry Psychother 2019. PMID 32130307. doi:10.1590/2237-6089-2019-0029.
- [L5b] Moraes CEF, et al. Concurrent validity of the Brazilian Portuguese version of the QEWP-5 in the general population. Eat Behav 2021;43:101571. PMID 34562857. doi:10.1016/j.eatbeh.2021.101571. BED sensitivity 0.41, specificity 0.90 (for Part 1).
- [L6] Gideon N, et al. Development and psychometric validation of the EDE-QS, a 12 item short form of the EDE-Q. PLoS One 2016;11(5):e0152744. PMID 27138364. PMC4854480. doi:10.1371/journal.pone.0152744. CC BY 4.0.
- [L7] Morgan JF, Reid F, Lacey JH. The SCOFF questionnaire. BMJ 1999;319:1467. PMID 10582927. doi:10.1136/bmj.319.7223.1467.
- [L8] Molnar RI, et al. Problematic internet use, attentional control and mental health symptoms in Romanian adults. Diseases 2026;14(6). PMID 42346282. doi:10.3390/diseases14060189. SCOFF used; no validation reported.
- [L9] Dorflinger LM, et al. A brief screening measure for binge eating in primary care. Eat Behav 2017. PMID 28402901. doi:10.1016/j.eatbeh.2017.03.009. Single item (VA-BES); © Elsevier.
- [L10] Disordered eating behaviors, perceived stress and insomnia during academic exams (Romanian students). Medicina (Kaunas) 2025;61(7):1226. PMID 40731855. doi:10.3390/medicina61071226. EDE-Q used; no Romanian validation reported.
- [L11] Perception versus actual weight (Romanian health-sciences students). Healthcare (Basel) 2025;13(23):3118. PMID 41373335. doi:10.3390/healthcare13233118. EDE-Q used; no Romanian validation reported.
- [L12] Cotton MA, Ball C, Robinson P. Four simple questions can help screen for eating disorders. J Gen Intern Med 2003;18(1):53–6. PMID 12534764. PMC1494802. doi:10.1046/j.1525-1497.2003.20374.x.
- [L13] Ispas AG, et al. Eating disorder risk among adolescents. Nutrients 2025;17(6):1067. PMID 40292492. doi:10.3390/nu17061067.
- [L14] Toward a Romanian version of the Three-Factor Eating Questionnaire-R21 for children and adolescents. Dev Period Med 2019. PMID 30954981. doi:10.34763/devperiodmed.20192301.4553.

Sources: PubMed and PubMed Central (records and full texts above, by DOI); web-search summaries where marked *secondary*.

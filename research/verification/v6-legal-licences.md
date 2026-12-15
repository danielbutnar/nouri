# V6 — EU legal texts, Romanian consent age, data licences

Checked: 2026-12-15. Scope: areas/09 (sections 1-4, rules R20-R22, data-sources table, Unverified), README section 7 and data-source tables, areas/07 data sources, areas/02 Compendium row.

## Access limits (read first)

- **No primary web page could be opened.** WebFetch failed with DNS "ENOTFOUND" for every official host tried: eur-lex.europa.eu, www.legislation.gov.uk, health.ec.europa.eu, gdpr-info.eu, openfoodfacts.github.io, arxiv.org. Those hosts would have to be allowed in the session's network settings for a true primary re-read.
- What worked: (a) **PubMed Central full text** (one peer-reviewed article that reproduces MDR Art. 2(1) and Rule 11 verbatim); (b) **WebSearch result snippets**, which quote short passages from the official pages (EUR-Lex, legislation.gov.uk "adopted" EU text, AI Act Service Desk, USDA FDC API guide, Open Food Facts docs, pacompendium.com) and from law-firm or news secondaries. A snippet is not the full page, and the search tool paraphrases around it.
- Grading of verdicts below: "CONFIRMED (secondary verbatim)" means the wording matched a verbatim quote in a reliable secondary source or snippet, but the official document itself was **not** opened. Nothing here is a full primary re-read. Before public launch, re-open EUR-Lex for each article.

---

## A. Medical Device Regulation (EU) 2017/745 and MDCG 2019-11

### A1. MDR Recital 19 (lifestyle/well-being software)

- **As written:** 09 §1: "Software for 'life-style and well-being purposes' is not a medical device (MDR Recital 19, quoted in secondary sources) [57, 58]." Also 09 Key findings line 19.
- **Source:** EUR-Lex CELEX 32017R0745: **CANNOT OPEN** (DNS blocked). Search snippets reproduce the two halves of the recital in identical wording from several secondaries (RAPS 2019; CMS; Ludvigsen et al., *Eur J Risk Regul* 2022, Cambridge, DOI 10.1017/err.2021.45; RIVM report 2018-0083):
  - "software in its own right, when specifically intended by the manufacturer to be used for one or more of the medical purposes set out in the definition of a medical device, qualifies as a medical device"
  - "software for general purposes, even when used in a healthcare setting, or software intended for life-style and well-being purposes is not a medical device"
- Supporting primary-law text (MDR Art. 2(1), quoted verbatim in Keutzer & Simonsson, *JMIR mHealth uHealth* 2020, PMID 32589154, PMC7381013, DOI 10.2196/17567, Textbox 1): "'Medical device' means any instrument, apparatus, appliance, software, … intended by the manufacturer to be used … for … diagnosis, prevention, monitoring, prediction, prognosis, treatment or alleviation of disease". Note: **"prevention" and "prediction"** are medical purposes. A feature presented as preventing a specific disease can therefore pull software into the device definition.
- **Verdict:** CONFIRMED (secondary verbatim). Wording in 09 is correct.
- **Grade:** Law binding; wording B (consistent verbatim secondaries, primary not opened).

### A2. MDR Annex VIII, Rule 11

- **As written:** 09 §1: "Rule 11 (Annex VIII), as quoted in secondary sources [57]: software that provides information used to take decisions with diagnostic or therapeutic purposes is class IIa, rising to IIb where those decisions could seriously affect the patient; all other software is class I. (The class III branch and the physiological-monitoring branch are not in the retrieved snippets; see Unverified.)" R20: "Rule 11: decision-support software ≥ class IIa".
- **Source:** Rule 11 reproduced in full in Keutzer & Simonsson 2020, *JMIR mHealth uHealth* 8(6):e17567, PMID 32589154, PMC7381013 (full text opened via PubMed Central), Textbox 2 "Rule 11, Annex VIII MDR":
  > "Software intended to provide information which is used to take decisions with diagnosis or therapeutic purposes is classified as class IIa, except if such decisions have an impact that may cause:
  > - Death or an irreversible deterioration of a person's state of health, in which case it is in class III; or
  > - Serious deterioration of a person's state of health or a surgical intervention, in which case it is classified as class IIb.
  > Software intended to monitor physiological processes is classified as class IIa, except if it is intended for monitoring of vital physiological parameters, where the nature of variations of those parameters is such that it could result in immediate danger to the patient, in which case it is classified as class IIb. All other software are classified as class I."
  - The same article: "Medical device software may fall under class I only if it is not intended to provide information used to make decisions for diagnostic or therapeutic purposes."
  - EUR-Lex: CANNOT OPEN.
- **Verdict:** CORRECTED (completion). The IIa/IIb/class I statements were right. The missing class III branch and physiological-monitoring branch are now retrieved and should replace the "not in the retrieved snippets" caveat. The IIb branch also includes "or a surgical intervention".
- **Grade:** Law binding; wording B (full verbatim reproduction in a peer-reviewed article; EUR-Lex not opened).

### A3. Rule 11 reform proposal COM(2025) 1023 (context)

- **As written:** 09 Unverified item 7: "A Commission proposal (COM(2025) 1023) would relax Rule 11 … status unverified [59]."
- **Source:** Search snippets only. One secondary says "In December 2025, the European Commission proposed a revised version of Rule 11". A German stakeholder statement on COM(2025) 1023 and the COCIR position paper exist. No adoption found.
- **Verdict:** Proposal exists (Dec 2025). Adoption status NOT FOUND. Keep "status unverified". No edit.

### A4. MDCG 2019-11 Rev.1: date

- **As written:** 09 §1: "MDCG 2019-11 Rev.1 (June 2025) keeps the qualification logic and adds examples, including on illness-prevention software"; ref [58] "(European Commission, June 2025)".
- **Source:** The Commission news page URL itself is dated ("update-mdcg-2019-11-rev1-…-2025-06-17_en", health.ec.europa.eu). Secondary (Emergo by UL; search summary): "The European Commission published Revision 1 on 17 June 2025, one day following the release of MDCG 2025-4." Another summary: "new guidance specifically for disease prevention software"; another: Rev.1 "did not change the qualification logic or Rule 11's structure"; Rev.1 "expressly recognises that MDAI falls within the MDR and IVDR frameworks". Primary PDF (health.ec.europa.eu/document/download/b45335c5-…): CANNOT OPEN.
- **Verdict:** CONFIRMED (secondary): June 2025, specifically **17 June 2025**. The "keeps the qualification logic" statement is supported by one secondary. Another secondary claims Rev.1 "refines Rule 11", so the secondaries partly conflict.
- **Grade:** B for the date; C for the content summary.

### A5. MDCG 2019-11 qualification decision steps

- **As written:** Not stated step by step in 09. The README says "Software giving information used for diagnostic or therapeutic decisions is at least class IIa".
- **Source:** Primary PDF CANNOT OPEN. Search snippets (openregulatory; Ludvigsen et al. 2022; JMIR 2020 summary of MDCG 2019-11) confirm two of the decision-tree questions:
  - whether the software performs "an action on data different from storage, archival, communication, simple search" (snippet wording; any further items in the official list were not retrieved),
  - whether the action is "for the benefit of individual patients".
  - JMIR 2020 (PMC7381013): "If a mobile app or software performs an action on data beyond storage, archiving, communication, or simple search; the performed action is for medical purposes; and the performed action is for the benefit of an individual patient, it most likely qualifies as a medical device".
  - The full step list (step 1 "is it software", the Annex XVI/accessory step, and the final Art. 2(1) medical-purpose step), their exact numbering, and any changes made in Rev.1 were **not retrieved**.
- **Verdict:** CANNOT OPEN (partly confirmed: the data-action test and the individual-patient-benefit test).
- **Grade:** C until the PDF is read.

### A6. MDCG Rev.1 "diet to reduce disease risk" example

- **As written:** 09 §1: "secondary sources say suggesting measures such as diet to reduce disease risk is discussed as an example [58]".
- **Source:** Not found in any snippet. Only "new guidance specifically for disease prevention software" and a "Class I example for a speech-support app" were found.
- **Verdict:** NOT FOUND. Keep as Unverified.

---

## B. EU AI Act (Reg. 2024/1689) and Digital Omnibus

### B1. Art. 50(1) wording and date

- **As written:** R22: "Disclose AI use in chat ('You are talking to an AI'). | AI Act Art. 50(1) applies from 2 Aug 2026 (secondary sources)". README §7: "Tell users they are talking to an AI (Art. 50(1), from 2 August 2026)".
- **Source:** AI Act Service Desk (European Commission), "Article 50: Transparency obligations for providers and deployers of certain AI systems", https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-50 (text via search snippet):
  > "Providers shall ensure that AI systems intended to interact directly with natural persons are designed and developed in such a way that the natural persons concerned are informed that they are interacting with an AI system, unless this is obvious from the point of view of a natural person who is reasonably well-informed, observant and circumspect, taking into account the circumstances and the context of use."
  - Commission Art. 50 guidelines (EUR-Lex C/2026/6005; Commission FAQ), as summarised in snippets: the notice must be given from the start of the first interaction in a clear and distinguishable manner; the "obvious" exception should not be over-relied on.
  - Date: several secondaries (nicfab.eu; fontvera.eu; Orrick July 2026) say the Art. 50 duties apply on schedule from **2 August 2026**. The Official Journal text (Art. 113) was NOT opened.
  - Note: Art. 50(1) is a **provider** duty. An app that builds a chatbot on a third-party model is normally the provider of that AI system (interpretation, not retrieved).
- **Verdict:** CONFIRMED (secondary verbatim + consistent secondaries for the date).
- **Grade:** Law binding; B.

### B2. Is a nutrition app high-risk? (Art. 6(1), Annex III)

- **As written:** 09 §2: "An AI system that is itself a medical device needing third-party conformity assessment (in practice class IIa and above) is high-risk under Art. 6(1) [60]. A lifestyle nutrition chatbot is not in that route." README: "A lifestyle chatbot is not high-risk unless it is itself a class IIa+ device".
- **Source:** AI Act Service Desk Annex III page (https://ai-act-service-desk.ec.europa.eu/en/ai-act/annex-3, via snippet). The health-related Annex III entries are only in point 5:
  - 5(a): eligibility for essential public assistance benefits and services (including healthcare services);
  - 5(c): "risk assessment and pricing in relation to natural persons in the case of life and health insurance";
  - 5(d): systems that evaluate and classify emergency calls or dispatch emergency first response services "as well as of emergency healthcare patient triage systems".
  - None of these covers a consumer nutrition or lifestyle app.
  - Art. 6(1) route (secondaries: Taylor Wessing; PMC11379845): an AI medical device is high-risk if it is the product or its safety component and is "subject to third-party conformity assessment under MDR or IVDR". One secondary notes "the classification of a device under MDR or IVDR determines whether the AIA's high-risk provisions apply, but the reverse is not true."
  - Caveat: one secondary argues self-certified class I MDSW cannot be used to argue out of high-risk status. This is contested and was not resolved.
- **Verdict:** CONFIRMED (secondary). A nutrition/lifestyle app is not listed in Annex III. It becomes high-risk only via Art. 6(1) if it is itself an MDR device requiring notified-body assessment.
- **Grade:** B (law text via official Service Desk snippets); application to Nouri C.

### B3. Digital Omnibus on AI: number and dates

- **As written:** 09 Unverified 8: "Digital Omnibus (reported as Regulation (EU) 2026/1744) defers high-risk obligations; exact dates differ between sources [60]." 09 §2: "High-risk deadlines were deferred (reported: Annex III to 2 Dec 2027; Annex I product route to 2 Aug 2028) by the Digital Omnibus (reported as Reg. (EU) 2026/1744); confirm in the Official Journal [60]."
- **Source:** The search returned EUR-Lex ELI pages https://eur-lex.europa.eu/eli/reg/2026/1744 and …/oj (title only; page CANNOT OPEN). Secondaries agree (nicfab.eu "Regulation (EU) 2026/1744 Is Published in the Official Journal"; Orrick, July 2026; fontvera.eu; Obligara, Nov 2026; CSA research note):
  - Regulation (EU) **2026/1744**, published in the OJ on **24 July 2026**, in force **27 July 2026**. Sources differ on the adoption date (one says the act is dated 8 July 2026).
  - Annex III high-risk obligations: from 2 Aug 2026 moved to **2 December 2027**.
  - Annex I (product-route, incl. MDR devices) high-risk obligations: **2 August 2028**.
  - Art. 50: "the Article 50 transparency obligations … arrive on schedule on 2 August 2026."
  - New Art. 111(4) (secondaries; nicfab.eu "article-50-marking-2-december"; digitalpolicyalert.org): providers of generative systems placed on the market **before 2 August 2026** have until **2 December 2026** to meet the Art. 50(2) machine-readable marking duty. "It is not a delay of Article 50(1), (3), (4) or (5)." The 2 February 2027 date seen in some sources is a Code of Practice commitment, not law.
- **Verdict:** CORRECTED. The regulation number and the dates are now consistent across sources and a EUR-Lex ELI record exists. Remove "reported" / "sources conflict" and add the Art. 50(2) grace period. The OJ text itself was not opened.
- **Grade:** B (multiple consistent secondaries plus an existing ELI record).

---

## C. GDPR and Romania

### C1. GDPR Art. 9(2)(a)

- **As written:** 09 key finding: "Processing needs explicit consent under Art. 9(2)(a) [61]." §3: "explicit consent for specified purposes is the usual legal basis for consumer health apps (Art. 9(2)(a))".
- **Source:** Official text CANNOT OPEN (gdpr-info.eu, EUR-Lex blocked). Snippet wording of 9(2)(a) (Piwik PRO; Art. 29 WP consent guidelines via thomashelbing.com): "the data subject has given explicit consent to the processing of those personal data for one or more specified purposes, except where Union or Member State law provide that the prohibition referred to in paragraph 1 may not be lifted by the data subject". Secondary: Art. 9(2)(a) consent requirements "go beyond those for general consent, but remain within the framework laid down by Article 4(11) and Article 7 GDPR."
- **Verdict:** CONFIRMED (secondary verbatim).
- **Grade:** Law binding; B.

### C2. GDPR Art. 8 (child's consent)

- **As written:** 09 Who-you-are: "Under 16 in Romania, consent-based processing needs a parent (Art. 8 GDPR) [65]."
- **Source:** Snippets of Art. 8(1) (legislation.gov.uk "adopted" text; gdpr-text.com; FRA): "Where point (a) of Article 6(1) applies, in relation to the offer of information society services directly to a child, the processing of the personal data of a child shall be lawful where the child is at least 16 years old. Where the child is below the age of 16 years, such processing shall be lawful only if and to the extent that consent is given or authorised by the holder of parental responsibility over the child. Member States may provide by law for a lower age … not below 13 years."
  - Note: Art. 8 is tied to **Art. 6(1)(a)** consent for **information society services offered directly to a child**. It does not itself set an age for Art. 9(2)(a) explicit consent. Treating under-16 health-data consent as also needing a parent is a reasonable, cautious reading, but it is an inference.
- **Verdict:** CONFIRMED, with a clarification (scope).
- **Grade:** B.

### C3. Romania's age of digital consent (Law 190/2018)

- **As written:** R21: "Age of digital consent in Romania: 16 y … Romanian age 16 from secondary sources". §3: "Romania: age of digital consent 16". README §7: "Romania's digital consent age is 16."
- **Source:** Law 190/2018 PDF (ispaim.mapn.ro mirror) appeared in search, but was not opened. Secondaries: White & Case GDPR national-implementation guide (Romania) lists the age for information society services as **16**; FRA "Mapping minimum age requirements – consent to use data on children" lists Romania at 16; Lex Mundi: Member States may lower to 13 and "Romania has not used that option". CMS: Law 190/2018 has "no derogations from the GDPR on data subject rights". No source quoted a Law 190/2018 provision on Art. 8. The age of 16 is the GDPR default, applying because Romania did not derogate.
- **Verdict:** CONFIRMED (16, as the unchanged GDPR default). Law 190/2018 does not set a different age (by absence; not read directly).
- **Grade:** B.

### C4. Romanian draft "Digital Age of Majority" law

- **As written:** 09 §3: "a draft 'Digital Age of Majority' law (Senate approved Oct 2025) would require verified parental consent under 16; status unverified [65]."
- **Source:** CMS Romania; HotNews; Playtech; Observator News (1 Feb 2026); Edupedu (Mar 2026) via snippets: Senate adopted it on **6 October 2025** (123 votes for, 6 abstentions); the Chamber of Deputies is the decision chamber; on 1 Feb 2026 it was reported "blocked in the Chamber of Deputies"; a March 2026 article still called it a proposal. No promulgation found up to the search date. One source describes a two-tier design (no accounts under 13; parental consent 13-16); most describe one threshold at 16.
- **Verdict:** CORRECTED (status update): still not law as of the latest found report (March 2026).
- **Grade:** C (news secondaries).

---

## D. Food information and claims law

### D1. Reg. (EC) 1924/2006 Art. 12

- **As written:** 09 §4: "Reg. 1924/2006 Art. 12: forbids claims that health could be affected by not eating a food, claims about rate or amount of weight loss, and claims referring to recommendations of individual doctors or health professionals [62]."
- **Source:** legislation.gov.uk "adopted" (original EU) text of Art. 12 (https://legislation.gov.uk/eur/2006/1924/article/12/adopted), via snippet. Heading: "Restrictions on the use of certain health claims". Text: "The following health claims shall not be allowed: (a) claims which suggest that health could be affected by not consuming the food; (b) claims which make reference to the rate or amount of weight loss; (c) claims which make reference to recommendations of individual doctors or health professionals and other associations not referred to in Article 11." Point (c) was quoted in a snippet only as a partial phrase; the UK version of (c) was amended in 2020, so the EU wording of (c) should be re-checked on EUR-Lex.
- **Verdict:** CONFIRMED (secondary verbatim for (a) and (b)).
- **Grade:** Law binding; B. Whether it binds an app that does not sell food remains Unverified. The regulation applies to claims in commercial communications about food.

### D2. Reg. (EU) 1169/2011 Art. 7(3)-(4)

- **As written:** 09 §4: "Reg. 1169/2011 Art. 7(3): food information must not attribute to any food the property of preventing, treating or curing a human disease; Art. 7(4) extends this to advertising [63]."
- **Source:** legislation.gov.uk text of Art. 7 (https://www.legislation.gov.uk/eur/2011/1169/article/7), via snippet: "food information shall not attribute to any food the property of preventing, treating or curing a human disease, nor refer to such properties." Art. 7(4) begins "Paragraphs 1, 2 and 3 shall also apply to: (a) advertising; …" (the rest was cut off; from memory it continues with (b) the presentation of foods, but that was not retrieved). The opening derogation clause of 7(3), for natural mineral waters and foods for particular nutritional uses, was not in the snippet.
- **Verdict:** CONFIRMED (secondary verbatim).
- **Grade:** Law binding; B.

---

## E. Data licences

### E1. Open Food Facts

- **As written:** 09 data sources: "Database ODbL, contents DbCL, images CC BY-SA; attribution and share-alike; read API ~100 requests/min [68]". README: "Database ODbL (share-alike), contents DbCL, images CC BY-SA; read API about 100 requests/min". 07: same.
- **Source:** Open Food Facts API docs "License – be on the legal side" (openfoodfacts.github.io; page CANNOT OPEN; text via snippets) and openfoodfacts.org terms of use:
  - "The Open Food Facts database is available under the Open Database License. The individual contents of the database are available under the Database Contents License."
  - "Products images are available under the Creative Commons Attribution ShareAlike licence." Terms page: this CC BY-SA covers the photo and the rights of the contributor who took it. It does not cover third-party rights in the packaging design, such as trademarks.
  - Support page: the conditions are attribution and share-alike; combining the data with other databases means "the resulting database must be released as open data as well".
  - API introduction: "100 req/min for all read product queries (GET /api/v*/product)"; "10 req/min/IP address for all search queries"; exceeding limits returns HTTP 503. A snippet from an older page gives a different picture.
- **Verdict:** CONFIRMED for the licences; CORRECTED (completion) to add the **10 req/min search limit**.
- **Grade:** B (official docs via snippets).

### E2. ANSES CIQUAL

- **As written:** README: "Open licence (Etalab; exact version unverified)". 07: "Open licence (Etalab, exact version unverified); cite ANSES [57]".
- **Source:** No snippet showed a licence field for CIQUAL. ANSES page: the table is open access and "made available free of charge on the internet via the Ciqual site". Zenodo copy of the 2020 table (doi 10.5281/zenodo.4770202) carries the condition that the data "must not be reproduced in any form without clear indication of the source". data.gouv.fr "Ciqual 2020" page: the data are "now made available via the recherche.data.gouv platform, in an updated version that cancels and replaces this one". ANSES published a **new Ciqual version on 19/11/2025**. A 2013 ANSES document only says the data were put on data.gouv.fr (Etalab platform); it does not name a licence.
- **Verdict:** NOT FOUND (licence name). The "Etalab" licence is unconfirmed. What is confirmed: free and open access, with a mandatory source citation. A newer table (Ciqual 2025, 19 Nov 2025) supersedes 2020.
- **Grade:** C.

### E3. USDA FoodData Central

- **As written:** README: "Public domain / CC0; API key, about 1,000 requests/hour". 07: "Public domain / CC0 1.0; API key, 1,000 req/h default [56]".
- **Source:** FDC API Guide (https://fdc.nal.usda.gov/api-guide.html; via snippet): "USDA FoodData Central data are in the public domain and they are not copyrighted", published under CC0 1.0 Universal with a suggested citation; rate limit default "1,000 requests per hour per IP address"; exceeding it "will cause the API key to be temporarily blocked for 1 hour"; "A data.gov API key must be incorporated into each API request." (A third-party report says DEMO_KEY is limited to ~10/h; not official.)
- **Verdict:** CONFIRMED.
- **Grade:** A-/B (official page, via snippet).

### E4. Compendium of Physical Activities

- **As written:** README: "2024 Adult and Older Adult Compendium of Physical Activities (1,114 activities) | Licence not checked". 02 data sources: "Licence terms not checked in this session".
- **Source:** pacompendium.com usage notes (via snippet; page not opened): the Adult, Older Adult and Wheelchair Compendia "are free to use for commercial purposes"; users should not change MET values or combine activities with different MET levels; "Please cite the Compendium website or publication(s)". Researchers may download it; teachers may use it for teaching. No formal licence (e.g. CC) was found. The Youth Compendium terms were not covered.
- **Verdict:** CORRECTED: terms found (free incl. commercial for Adult/Older Adult/Wheelchair; no altering of MET values; citation required).
- **Grade:** B (owner's own site, via snippet).

### E5. SCOFF (and ESP)

- **As written:** 09: "Published in BMJ 1999 and JGIM 2003 [51, 52]; check reuse terms (Unverified)". README: "Reuse terms not checked".
- **Source:** No rights statement found for the questionnaire. PubMed record for Morgan, Reid, Lacey, BMJ 1999 (PMID 10582927) has no rights statement. A 2024 review by members of the original group (*Eat Weight Disord*, DOI 10.1007/s40519-024-01656-6) is CC-licensed for the article only and sets out criteria for appropriate use "developed with the tool's original authors". Clinic and university PDFs of SCOFF circulate without stated terms.
- **Verdict:** NOT FOUND. Keep Unverified. Recommend asking BMJ permissions or the authors (St George's, University of London) before a public release.
- **Grade:** n/a.

### E6. Monitorul Prețurilor (Romanian price data)

- **As written:** README/07: "Monitorul Prețurilor (Competition Council, run by GS1) | … | Public site and app; no open-data licence found | Ask for permission or a data agreement before reuse".
- **Source:** No terms of use, API or open-data page found. News (bursa.ro; profit.ro; agerpres.ro, 3 Jul 2024): the Consiliul Concurenței runs the platform at www.monitorulpreturilor.info, and "datele/informațiile sunt încărcate în aplicație … de către companiile partenere" (the partner retailers upload the data). The GS1 role was not confirmed in this search.
- **Verdict:** NOT FOUND (terms). The existing recommendation (ask for a data agreement) stands. "run by GS1" is unconfirmed here.
- **Grade:** C.

---

## Corrections to apply

1. **File:** research/areas/09-behaviour-safety-regulation.md (§1)
   - Old: `- **Rule 11 (Annex VIII), as quoted in secondary sources [57]:** software that provides information used to take decisions with diagnostic or therapeutic purposes is class IIa, rising to IIb where those decisions could seriously affect the patient; all other software is class I. (The class III branch and the physiological-monitoring branch are not in the retrieved snippets; see Unverified.)`
   - New: `- **Rule 11 (Annex VIII)** (verbatim as reproduced in Keutzer & Simonsson, JMIR mHealth uHealth 2020, PMID 32589154; EUR-Lex not opened): "Software intended to provide information which is used to take decisions with diagnosis or therapeutic purposes is classified as class IIa, except if such decisions have an impact that may cause: death or an irreversible deterioration of a person's state of health, in which case it is in class III; or a serious deterioration of a person's state of health or a surgical intervention, in which case it is classified as class IIb. Software intended to monitor physiological processes is classified as class IIa, except if it is intended for monitoring of vital physiological parameters, where the nature of variations of those parameters is such that it could result in immediate danger to the patient, in which case it is classified as class IIb. All other software are classified as class I." [57, v6]`

2. **File:** research/areas/09-behaviour-safety-regulation.md (Unverified)
   - Old: `- Rule 11 class III branch (decisions that may cause death or irreversible deterioration) and the class IIa rule for software monitoring physiological processes: known from general knowledge, not retrieved in this session.`
   - New: `- Rule 11 class III branch and physiological-monitoring branch: retrieved verbatim from a peer-reviewed reproduction (PMID 32589154) in verification v6; EUR-Lex itself still not opened.`

3. **File:** research/areas/09-behaviour-safety-regulation.md (§1)
   - Old: `- **MDCG 2019-11 Rev.1 (June 2025)** keeps the qualification logic`
   - New: `- **MDCG 2019-11 Rev.1 (17 June 2025)** keeps the qualification logic`

4. **File:** research/areas/09-behaviour-safety-regulation.md (§2)
   - Old: `- High-risk deadlines were deferred (reported: Annex III to 2 Dec 2027; Annex I product route to 2 Aug 2028) by the Digital Omnibus (reported as Reg. (EU) 2026/1744); confirm in the Official Journal [60].`
   - New: `- High-risk deadlines were deferred by the Digital Omnibus on AI, Regulation (EU) 2026/1744 (OJ 24 July 2026, in force 27 July 2026): Annex III high-risk obligations to 2 December 2027; Annex I product route (incl. MDR devices) to 2 August 2028. Art. 50 was not deferred, except that generative systems already on the market before 2 Aug 2026 have until 2 Dec 2026 for the Art. 50(2) machine-readable marking duty (new Art. 111(4)) [60, v6; consistent secondaries, OJ text not opened].`

5. **File:** research/areas/09-behaviour-safety-regulation.md (Unverified)
   - Old: `8. **AI Act timing.** Digital Omnibus (reported as Regulation (EU) 2026/1744) defers high-risk obligations; exact dates differ between sources [60].`
   - New: `8. **AI Act timing.** Digital Omnibus = Regulation (EU) 2026/1744 (OJ 24 July 2026): Annex III high-risk to 2 Dec 2027, Annex I route to 2 Aug 2028; Art. 50(1) unchanged from 2 Aug 2026. Consistent across secondaries; OJ text not opened (v6) [60].`

6. **File:** research/areas/09-behaviour-safety-regulation.md (Unverified)
   - Old: `- AI Act Digital Omnibus final dates and Regulation number 2026/1744: sources conflict; not confirmed in the Official Journal.`
   - New: `- AI Act Digital Omnibus: Regulation (EU) 2026/1744 and its dates are consistent across secondaries and an EUR-Lex ELI record exists (v6), but the OJ text was not opened.`

7. **File:** research/areas/09-behaviour-safety-regulation.md (rule table R22)
   - Old: `AI Act Art. 50(1) applies from 2 Aug 2026 (secondary sources)`
   - New: `AI Act Art. 50(1) applies from 2 Aug 2026; inform users from the start of the first interaction (Commission Art. 50 guidelines), unless AI use is obvious to a reasonably well-informed person (Art. 50(1) text via AI Act Service Desk; v6)`

8. **File:** research/areas/09-behaviour-safety-regulation.md (§3)
   - Old: `- Romania: age of digital consent 16; a draft "Digital Age of Majority" law (Senate approved Oct 2025) would require verified parental consent under 16; status unverified [65].`
   - New: `- Romania: age of digital consent 16 (GDPR Art. 8 default; Romania did not lower it, per White & Case and FRA). A draft "Digital Age of Majority" law (Senate adopted 6 Oct 2025) would require verified parental consent under 16; reported stuck in the Chamber of Deputies (Feb-Mar 2026) and not found promulgated (v6) [65].`

9. **File:** research/areas/09-behaviour-safety-regulation.md (Who you are)
   - Old: `Under 16 in Romania, consent-based processing needs a parent (Art. 8 GDPR) [65].`
   - New: `Under 16 in Romania, consent-based processing for an online service offered directly to a child needs a parent (Art. 8(1) GDPR, which applies to Art. 6(1)(a) consent); applying the same rule to Art. 9(2)(a) health-data consent is a cautious inference [65, v6].`

10. **File:** research/areas/09-behaviour-safety-regulation.md (data sources)
    - Old: `Database ODbL, contents DbCL, images CC BY-SA; attribution and share-alike; read API ~100 requests/min [68]`
    - New: `Database ODbL, contents DbCL, images CC BY-SA (photo only; not third-party trademark rights in packaging); attribution and share-alike; API limits 100 req/min for product reads, 10 req/min/IP for searches (HTTP 503 if exceeded) [68, v6]`

11. **File:** research/areas/09-behaviour-safety-regulation.md (data sources)
    - Old: `Published in BMJ 1999 and JGIM 2003 [51, 52]; check reuse terms (Unverified)`
    - New: `Published in BMJ 1999 and JGIM 2003 [51, 52]; no reuse licence found (v6): ask BMJ permissions or the authors before public release (Unverified)`

12. **File:** research/README.md (section 7 data table)
    - Old: `| ANSES CIQUAL (France) | About 3,000 generic foods | Open licence (Etalab; exact version unverified) |`
    - New: `| ANSES CIQUAL (France) | About 3,000 generic foods | Free open access; source citation mandatory; licence name not found (Etalab unconfirmed, v6). Current version: Ciqual 2025 (published 19 Nov 2025) |`

13. **File:** research/areas/07-region-diet-choices.md (data sources)
    - Old: `| ANSES CIQUAL (France) | ~3,000 generic foods, EU-relevant | Open licence (Etalab, exact version unverified); cite ANSES [57] |`
    - New: `| ANSES CIQUAL (France) | ~3,000 generic foods, EU-relevant | Free open access; "must not be reproduced … without clear indication of the source"; licence name not found (Etalab unconfirmed, v6); Ciqual 2025 (19 Nov 2025) supersedes 2020 [57] |`

14. **File:** research/README.md
    - Old: `| Exercise energy | 2024 Adult and Older Adult Compendium of Physical Activities (1,114 activities) | Licence not checked | 02 [69] |`
    - New: `| Exercise energy | 2024 Adult and Older Adult Compendium of Physical Activities (1,114 activities) | pacompendium.com: Adult, Older Adult and Wheelchair Compendia free to use incl. commercially; do not alter MET values; cite the Compendium (v6; no formal licence text found) | 02 [69] |`

15. **File:** research/areas/02-sport-performance.md (data sources)
    - Old: `Website https://pacompendium.com [69]. Licence terms not checked in this session (see Unverified) |`
    - New: `Website https://pacompendium.com [69]. Site states Adult, Older Adult and Wheelchair Compendia are free to use incl. for commercial purposes; do not change MET values; cite the Compendium (v6). Youth Compendium terms not checked |`

16. **File:** research/areas/02-sport-performance.md (Unverified)
    - Old: `- **Unverified:** Licence terms for the Compendium data on pacompendium.com and for Strava/Garmin/Polar APIs.`
    - New: `- **Unverified:** Formal licence text for the Compendium (usage notes found in v6) and terms for Strava/Garmin/Polar APIs.`

17. **File:** research/README.md
    - Old: `| Monitorul Prețurilor (Competition Council, run by GS1) |`
    - New: `| Monitorul Prețurilor (Competition Council; data uploaded by partner retailers; GS1 role unconfirmed in v6) |`

18. **File:** research/areas/09-behaviour-safety-regulation.md (Unverified, last bullet)
    - Old: `All web-only references [57]–[68] (MDR, MDCG, COM(2025) 1023, AI Act/Digital Omnibus, GDPR, claims regulations, EHDS, Romanian consent age and ANMDMR, MEED, Open Food Facts) could NOT be re-opened by the fact-checker in this session`
    - New: `All web-only references [57]–[68] could NOT be re-opened as primary pages (EUR-Lex and other official hosts blocked again in verification v6). V6 confirmed the core wording via verbatim secondaries: Rule 11 in full (PMID 32589154), Recital 19, AI Act Art. 50(1) (AI Act Service Desk), GDPR Art. 9(2)(a)/8(1), Reg. 1924/2006 Art. 12(a)-(b), Reg. 1169/2011 Art. 7(3), Romania age 16. They were first retrieved by the original author and could NOT be re-opened by the first fact-checker`

## Sources (as found by search; official pages not opened unless stated)

- Keutzer L, Simonsson USH. Medical Device Apps: An Introduction to Regulatory Affairs for Developers. JMIR mHealth uHealth 2020. PMID 32589154, PMC7381013, https://doi.org/10.2196/17567 (full text opened via PubMed Central).
- EUR-Lex MDR https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32017R0745 (CANNOT OPEN); CMS https://cms.law/en/gbr/legal-updates/digital-health-the-new-regulation-of-medical-software-and-apps ; RAPS https://raps.org/news-and-articles/news-articles/2019/3/is-your-software-a-medical-device ; RIVM https://www.rivm.nl/bibliotheek/rapporten/2018-0083.pdf ; Cambridge (Eur J Risk Regul) https://www.cambridge.org/core/product/A3E93F49605216B284554F3FBF1664AE
- MDCG 2019-11 Rev.1: https://health.ec.europa.eu/latest-updates/update-mdcg-2019-11-rev1-qualification-and-classification-software-regulation-eu-2017745-and-2025-06-17_en (CANNOT OPEN); Emergo https://www.emergobyul.com/news/european-revision-primary-software-guidance-mdcg-2019-11-revision-1-small-changes-meaningful ; openregulatory https://openregulatory.com/mdcg/mdcg-2019-11 ; COCIR https://www.cocir.org/wp-content/uploads/COCIR-Position-Paper-EU-MDR-Targeted-Revision-Classification-Rule-11_FINAL-.pdf
- AI Act Service Desk Art. 50 https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-50 ; Annex III https://ai-act-service-desk.ec.europa.eu/en/ai-act/annex-3 ; Commission FAQ https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act ; Taylor Wessing https://www.taylorwessing.com/en/international-life-sciences-newsletter/life-sciences-legal-lens-vol-2/update-ai-enabled-medical-devices-and-ivds-confirmed-as-high-risk
- Digital Omnibus: https://eur-lex.europa.eu/eli/reg/2026/1744/oj (CANNOT OPEN); https://www.nicfab.eu/en/posts/digital-omnibus-ai-official-journal/ ; https://www.nicfab.eu/en/posts/article-50-marking-2-december/ ; https://www.orrick.com/en/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes ; https://digitalpolicyalert.org/event/42377-ai-act-synthetic-content-marking-obligation-transitional-period-for-systems-placed-on-the-market-before-2-august-2026-becomes-applicable
- GDPR Art. 8: https://www.legislation.gov.uk/eur/2016/679/article/8/adopted/data.htm (CANNOT OPEN); FRA https://fra.europa.eu/en/publication/2017/mapping-minimum-age-requirements-concerning-rights-child-eu/consent-use-data-children ; Art. 9 consent: https://www.thomashelbing.com/en/wissen/dsgvo-hub/einzelthemen/rechtsgrundlagen-der-verarbeitung/1.3.2.1-einwilligung
- Romania: https://www.whitecase.com/insight-our-thinking/gdpr-guide-national-implementation-romania ; https://cms.law/en/rou/legal-updates/romania-approves-draft-law-creating-stricter-rules-for-protecting-children-online ; https://hotnews.ro/legea-majoratului-online-adoptata-de-senat-conturile-personale-pentru-minorii-sub-16-ani-vor-fi-posibile-doar-cu-acordul-parintilor-2080707 ; https://observatornews.ro/eveniment/autoritatile-vor-reguli-mai-dure-pentru-copii-pe-social-media-majoratul-digital-blocat-in-camera-deputatilor-644502
- Claims: https://legislation.gov.uk/eur/2006/1924/article/12/adopted ; https://www.legislation.gov.uk/eur/2011/1169/article/7 (both CANNOT OPEN; text via snippets)
- Open Food Facts: https://openfoodfacts.github.io/openfoodfacts-server/api/tutorials/license-be-on-the-legal-side ; https://openfoodfacts.github.io/openfoodfacts-server/api ; https://support.openfoodfacts.org/help/en-gb/12-api-data-reuse/94-are-there-conditions-to-use-the-api
- CIQUAL: https://www.anses.fr/en/content/anses-ciqual-food-composition-table ; https://www.data.gouv.fr/datasets/5369a15fa3a729239d2065b7/ ; https://zenodo.org/records/4770202 ; https://www.anses.fr/en/content/new-enhanced-and-more-representative-version-ciqual-table
- USDA FDC: https://fdc.nal.usda.gov/api-guide.html
- Compendium: https://pacompendium.com/
- SCOFF: PMID 10582927; https://link.springer.com/article/10.1007/s40519-024-01656-6
- Monitorul Prețurilor: https://agerpres.ro/economic/2024/07/03/consiliul-concurentei-a-actualizat-monitorul-preturilor-cu-o-sectiune-dedicata-produselor-cu-preturi--1322317 ; https://profit.ro/povesti-cu-profit/consiliul-concurentei-consumatorii-vor-gasi-in-monitorul-preturilor-informatii-despre-un-milion-de-produse-alimentare-si-carburanti-auto-18376685

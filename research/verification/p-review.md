# Independent review of the primary-source pass (p-*.md) and the edits applied from it

Reviewer pass: 2026-12-16. Read-only use of git, no commits.

## 1. What was diffed

- `git diff -- research/` (working tree) is **empty**: all corrections had already been committed.
- So I reviewed the committed range **4c280d9..HEAD** (`git diff 4c280d9 HEAD -- research/ ':!research/verification/p-*'`). It covers commits 28fdc47 (the bulk of the corrections), a232a37, cc74e11 and 5c1167e (README and engine-hosting follow-ups). The p-files themselves came in dc12818 (diabetes, kidney-who), 4c280d9 (medicines, efsa-eu-law) and 28fdc47 (ai-hosting).

## 2. Did every "Corrections to apply" entry land, and does every changed value have a quote behind it?

I parsed the "## Corrections to apply" list of each p-file (134 entries) and checked the target files with a script:

| p-file | entries | old text gone + new text present | notes |
|---|---|---|---|
| p-ai-hosting | 27 | 27 | - |
| p-diabetes | 17 | 16 | #11 is an append (old text kept, 59c-59f added: present). #13 README item 2 was reworded more fully than the proposed text; the content (about 15 g, 5-10 g on AID, crises consensus 2024, S5/6/9/15 still blocked, Riddell blocked) matches p-diabetes |
| p-efsa-eu-law | 28 | 28 | - |
| p-kidney-who | 27 | 27 | #11 is an append (present) |
| p-medicines | 35 | 33 | #19 is an append (present). #32/#33 (README §9 items 3 and 7) were reworded more fully. The content matches p-medicines: Mounjaro 4.5 correction, Euthyrox ≥2 h, xlsx download; columns, refresh frequency and reuse terms still unverified |

**Number check.** I took every added span in the word-diff (733 spans) and pulled out each number in it. Every multi-digit number appears in a p-file. The only one that does not, "9.4", is a section reference.

I also read the 5c1167e commit, whose message says "private-first". Its research changes are all p-file corrections: GEX45, CAX41 €41.49, Mistral with no free API, Mounjaro EU vs UK/AU, Sotret, Concerta, KDIGO Table 11 and the EFSA food-composition DB. Each has a matching quote in a p-file.

## 3. Spot-checks against the primary documents (21 re-opened, all CONFIRMED)

| # | Claim (p-file id) | Re-opened source | Verbatim found |
|---|---|---|---|
| 1 | Mistral has no free API (p-ai-hosting M1) | docs.mistral.ai/admin/billing-usage/usage-limits | "Free mode includes a monthly allowance for trying Vibe and Studio, but no API usage." |
| 2 | Ministral 3 and Mistral Small 4 prices | docs.mistral.ai/inference/pricing | "Ministral 3 (14B) $ 0.2 - $ 0.2 Ministral 3 (8B) $ 0.15 - $ 0.15 Ministral 3 (3B) $ 0.1 - $ 0.1"; "Mistral Small 4 $ 0.15 - $ 0.6" |
| 3 | EU endpoint +10%; no location commitment (M5) | docs.mistral.ai/inference/regional-inference | "Regional inference is billed at 1.1× standard list pricing (a 10% upcharge)"; "Mistral does not commit to a specific inference location" |
| 4 | GEX45 €214 + €209, 24 GB, HEL1 (H7/H8) | hetzner.com/gpu | "GEX45 ... € 214.00 per month, excl. VAT ... + € 209.00 one-time setup fee, excl. VAT ... 24 GB GDDR7 vRam ECC ... HEL1" |
| 5 | CX23 €5.99, CAX41 €41.49, "not available" (H1/H4) | hetzner.com/cloud/cost-optimized | "CX23 not available ... € 5.99 per month, excl. VAT"; "CAX41 not available ... € 41.49 per month, excl. VAT" |
| 6 | Firebase AI Logic free tier on Spark (F1) | firebase.google.com/docs/ai-logic/pricing | "To use this "free tier", you do not link your project to a Cloud Billing account. This means your Firebase project is on the no-cost Spark pricing plan" |
| 7 | Vertex/Agent Platform always needs Blaze (F2) | firebase.google.com/docs/ai-logic/faq-and-troubleshooting | "Always requires the pay-as-you-go Blaze pricing plan" |
| 8 | Workers Free 100,000/day, 10 ms CPU; Paid $5 (CF) | developers.cloudflare.com/workers/platform/limits/ | "Requests 100,000/day No limit CPU time 10 ms 5 min" |
| 9 | Qwen4-35B-A3B exists, Apache-2.0 (O10) | huggingface.co/api/models/Qwen/Qwen4-35B-A3B | "license:apache-2.0", createdAt 2026-12-03, lastModified 2026-12-08 |
| 10 | ADPKD "at least 2-3 L", eGFR ≥30, 2D (p-kidney-who C1) | KDIGO 2025 ADPKD PDF | "Recommendation 4.2.1.1: ... to achieve at least 2–3 liters of water intake per day in people with ADPKD and an eGFR ≥30 ... (2D)" |
| 11 | ADPKD Table 11: SSRIs, tricyclics (C3) | same PDF, PDF page 127 = journal p. S126 | "chronic use of diuretics, selective serotonin reuptake inhibitors, or tricyclic antidepressants; medical conditions that require fluid restriction" (page S126 confirmed) |
| 12 | EAU 2026 fluid 2.5-3.0 L; urine >2.5 L Strong (p-kidney-who D) | uroweb.org urolithiasis "metabolic evaluation" chapter | "Fluid amount: 2.5–3.0L/day ... Diuresis: 2.0–2.5L/day"; "allowing for a 24-hour urine volume > 2.5L. Strong" |
| 13 | WHO LSSS conditions (p-kidney-who E) | who.int healthy-diet fact sheet | "people not at risk of hyperkalaemia"; "WHO recommends this intervention for settings where health systems have the capacity to detect promptly and manage potential cases of kidney disease" |
| 14 | EFSA male P95 4.0 L (p-efsa E6) | EFSA 2017 DRV summary report PDF | "Adequate total water intakes for females would have to be 2.0 L/day (95th percentile 3.1 L) and for males 2.5 L/day (95th percentile 4.0 L) (Table 2)" |
| 15 | Rule 11 "is classified as class I" (p-efsa) | MDCG 2019-11 Rev.1 PDF (health.ec.europa.eu) | "All other software is classified as class I." |
| 16 | Trombostop cranberry "interzis" (p-medicines D1) | anm.ro RCP_14886_17.02.23.pdf | "Sucul de merișoare este interzis pacienților care primesc Trombostop" |
| 17 | Euthyrox Fe/Ca/Al ≥2 h; resins 4-5 h (D5) | anm.ro RCP_13814_24.03.21.pdf | "levotiroxina trebuie administrată cu cel puţin 2 ore înaintea ... Acest lucru se aplică şi pentru medicamentele care conţin fer şi săruri de calciu"; "4 - 5 ore" for resins |
| 18 | EU Mounjaro 4.5: no OC adjustment (D15) | EMA Mounjaro EPAR product information | "No dose adjustment of oral contraceptives is required." |
| 19 | Tirzepatide stop ≥1 month before pregnancy (4.6) | same | "Tirzepatide should be discontinued at least 1 month before a planned pregnancy" |
| 20 | Metformin: avoid alcohol (D19, Xigduo 4.5) | EMA Xigduo EPAR product information | "Consumption of alcohol and medicinal products containing alcohol should be avoided" |
| 21 | Hypoglycaemia about 15 g, 5-10 g on AID; about a third of SGLT2i DKA euglycaemic (p-diabetes claims 2 and 4) | ADA/EASD T1D 2026, PMC13830583 (PubMed full text) | "approximately 15 g of glucose or equivalent simple carbohydrate"; "Less glucose (5–10 g) may be needed to correct hypoglycaemia while using AID"; "About a third of cases of DKA in the setting of SGLT inhibitor use are euglycaemic DKA" |

## 4. Fixes made

None. No applied edit contradicts its p-file quote, and every quote I spot-checked matches its primary source word for word. I edited no research files other than this one.

## 5. Residual notes (no edit needed)

- README §9 items 2, 3 and 7 were written as fuller summaries rather than the exact "New" strings proposed. They are consistent with the p-files.
- These items stay unverified, as the p-files record: ADA Standards 2027 S5/6/9/15 full text; the WHO LSSS guideline PDF (iris.who.int); EUR-Lex texts (MDR Recital 19, AI Act Art. 50, GDPR Art. 8/9, Digital Omnibus); the Gemini API terms and prices (ai.google.dev now redirects to aistudio.google.com); the ANMDMR xlsx columns and reuse terms.

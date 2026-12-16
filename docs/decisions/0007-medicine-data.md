# 0007. Medicine data

- **Status:** Accepted (2026-12-16)
- **Depends on:** 0002 (free data now, Romania first), 0003 part 3 (medicines), 0004 (knowledge format), research/areas/06, 11, research/verification/v3, v4
- **Audit corrections (2026-12-16):** facts corrected, the not-authorised list and explicit class lists added, premises added, from research/decision-audit/food-medicine-data.md (file re-downloaded and parsed that day); log in research/decision-audit/applied.md. The choice (bundle the ANMDMR list) is unchanged.

## What we are deciding
How Nouri knows which medicines a person takes, and which of them get food and timing rules.

## Finding (2026-12-16, checked directly)
ANMDMR publishes the whole Romanian medicines list (Nomenclator) as a free Excel download: `https://nomenclator.anm.ro/files/nomenclator.xlsx`, linked as "Descarcă Varianta Excel" on https://nomenclator.anm.ro/medicamente, marked "Actualizat în 15.12.2026". *(Corrected 2026-12-16: "updated daily" was one observation. The "Data actualizare" column is 15.12.26 on every row, so it is the export date, not a change date; ANMDMR's written policy is "at least monthly". The file is served with a 10-year cache header, so the build script checks ETag/Last-Modified and stores the date and a checksum.)*
- 32,990 packages, 7,520 brand names, 1,643 active ingredients (DCI/INN), 1,699 ATC codes. 161 packages lack an ATC code. *(Corrected 2026-12-16: "none lack an INN" was misleading.)* **806 packages have the bare DCI "COMBINATII" with no ingredients listed** (e.g. ASPACARDIN, a potassium and magnesium product relevant to the potassium rule). Other combinations list their INNs ("COMBINATII (A+B)" or "A+B"). 616 rows carry control characters (`_x0002_`) in the Prescriptie column; 60 CIM codes appear twice.
- The file lists **authorised** packages only: no marketed status, and **no link to the RCP or leaflet** (the website rows have one, the Excel file does not).
- Columns: Cod CIM, Denumire comerciala, DCI, Forma farmaceutica, Concentratie, manufacturer and holder, Cod ATC, Actiune terapeutica, Prescriptie, pack details, Data actualizare.
- Spot checks: TROMBOSTOP and SINTROM → ACENOCUMAROLUM B01AA07; EUTHYROX → LEVOTHYROXINUM H03AA01; SIOFOR → METFORMINUM A10BA02; XARELTO → RIVAROXABANUM B01AF01; RYBELSUS → SEMAGLUTIDUM A10BJ06; MOUNJARO → TIRZEPATIDUM A10BX16; DEPAKINE → ACIDUM VALPROICUM + SARURI N03AG01.
- No reuse terms on the page (only "© 2017 - 2026"). This replaces the earlier research finding that no bulk export was found.

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/food-medicine-data.md (M1–M11).

| Premise | Source | Status |
|---|---|---|
| ANMDMR publishes the whole Nomenclator as a free Excel file | nomenclator.anm.ro/files/nomenclator.xlsx (downloaded 2026-12-16, 2,254,187 bytes) | verified |
| 32,990 packages, 7,520 brands, 1,643 INNs, 1,699 ATC codes, 161 without ATC | the file, parsed 2026-12-16 | verified |
| Every package names its INNs | the file | wrong: 806 bare "COMBINATII" rows |
| Columns as listed; no RCP link in the file | the file (20 columns) | verified |
| The list is updated daily | "Data actualizare" column; ANMDMR policy (p-medicines D27) | unresearched as stated: export date only; policy "at least monthly" |
| Spot checks (Trombostop, Sintrom, Xarelto, Rybelsus, Mounjaro, ...) | the file | verified |
| Every researched medicine can be found in the list | v4 ATC table matched against the file | wrong: 13 of 51 not authorised in Romania |
| ATC prefixes identify rule classes | the file (tirzepatide A10BX16; orforglipron no ATC) | wrong: classes need explicit INN lists |
| ANMDMR refreshes ATC codes each January | none | unresearched |
| Reuse terms (Law 179/2022) | page footer "© 2017 - 2026"; law title (snippet) | secondary (law text unread; doesn't block the private build) |
| Food/timing rules come from SmPC/RCP and research | areas 06, 11; p-medicines (RCPs opened) | verified (mostly) |
| Other EU countries later from EMA data | EMA "Download medicine data"; ePI roadmap (opened 2026-12-16; Romania not before 2028) | verified |

## Decision (Daniel, on the recommendations)
1. **Bundle the ANMDMR list in the app.** A build script turns the Excel file into a compact, versioned brand → INN → ATC (+ form and strength) file, checked automatically and refreshed with each app build, like the knowledge files (0004). Users can type a brand ("Trombostop") or an active ingredient; Nouri stores the INN and ATC code. It works offline. Combination products keep every INN. Packages without an ATC code fall back to the INN. Bare "COMBINATII" packages are stored as "combination, ingredients not listed" and get the no-rules message.
   - **Medicines not authorised in Romania (added 2026-12-16).** 13 of the 51 researched INNs have no product in the 15.12.2026 file, including **warfarin, phenprocoumon, lithium, isocarboxazid, phenelzine, tranylcypromine, moclobemide, amiloride, triamterene and aliskiren** (also gemifloxacin, fexofenadine, sibutramine). People in Romania can still take them (imported, special authorisation, bought abroad). The knowledge files keep a list of these INNs with ATC codes from research/verification/v4, and **users can pick them by name**, so their rules apply.
2. **Food and timing rules for the researched list, with an honest gap.** Rules cover the medicines and classes in research areas 06 and 11, written from official leaflets (SmPC/RCP) and the research. Examples: vitamin K antagonists, levothyroxine, the statins grapefruit affects, MAO inhibitors, metformin, SGLT2 inhibitors, GLP-1 agonists, lithium, bisphosphonates, potassium-raising drugs, antiepileptics, isotretinoin and others. Rules attach to the INN, never to a brand. **Each rule class is an explicit list of INNs, not an ATC prefix** (corrected 2026-12-16): tirzepatide is A10BX16, outside the GLP-1 class A10BJ, and the new oral GLP-1 medicine orforglipron (FOUNDAYO) has no ATC code at all. ATC is a secondary check. **Any medicine in the ANMDMR list or the not-authorised list is recognised and stored**; one that has no rules gets the message "Nouri has no food rules for this medicine; ask your pharmacist." *(Corrected 2026-12-16: was "any other medicine is still recognised", which was false for medicines missing from the ANMDMR list.)*
3. **Permission:** using the list in the private build is fine. **Before any publication, Daniel emails ANMDMR about reuse** (Romania's open-data law, Law 179/2022, may apply; not checked); Claude drafts the email.

## Consequences
- The engine's medicine model is INN + ATC + form + strength + country + local brand (research §7.3). Other EU countries are added later from EMA product data.
- Interaction rules are curated, not a full interaction database; a licensed database is reconsidered before publication (0002).
- WHO ATC codes are refreshed yearly (each January); the ANMDMR file carries them, but 161 packages (16 INNs) have none, and whether ANMDMR refreshes ATC codes each January is not checked.
- **CI checks (added 2026-12-16):** the build fails if a Nomenclator INN whose ATC code or therapeutic action ("Actiune terapeutica") matches a rule class is not assigned to that class or explicitly excluded; if a researched INN hides in a bare "COMBINATII" product (checked by hand for ASPACARDIN and ASPAMED); and if control characters or duplicate CIM codes are not handled. "COMBINATII (A+B)" and "A+B" are split into INNs.
- For the about 50 researched INNs, the RCP URL and its revision date are stored by hand, so each rule can show which label version it came from.
- Law 179/2022 transposes Directive (EU) 2019/1024, whose general rule is reuse for any purpose; the law text itself is still unread (search only).

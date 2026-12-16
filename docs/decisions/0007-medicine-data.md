# 0007. Medicine data

- **Status:** Accepted (2026-12-16)
- **Depends on:** 0002 (free data now, Romania first), 0003 part 3 (medicines), 0004 (knowledge format), research/areas/06, 11, research/verification/v3, v4

## What we are deciding
How Nouri knows which medicines a person takes, and which of them get food and timing rules.

## Finding (2026-12-16, checked directly)
ANMDMR publishes the whole Romanian medicines list (Nomenclator) as a free Excel download: `https://nomenclator.anm.ro/files/nomenclator.xlsx`, linked as "Descarcă Varianta Excel" on https://nomenclator.anm.ro/medicamente, marked "Actualizat în 15.12.2026" (updated daily).
- 32,990 packages, 7,520 brand names, 1,643 active ingredients (DCI/INN), 1,699 ATC codes. 161 packages lack an ATC code; none lack an INN.
- Columns: Cod CIM, Denumire comerciala, DCI, Forma farmaceutica, Concentratie, manufacturer and holder, Cod ATC, Actiune terapeutica, Prescriptie, pack details, Data actualizare.
- Spot checks: TROMBOSTOP and SINTROM → ACENOCUMAROLUM B01AA07; EUTHYROX → LEVOTHYROXINUM H03AA01; SIOFOR → METFORMINUM A10BA02; XARELTO → RIVAROXABANUM B01AF01; RYBELSUS → SEMAGLUTIDUM A10BJ06; MOUNJARO → TIRZEPATIDUM A10BX16; DEPAKINE → ACIDUM VALPROICUM + SARURI N03AG01.
- No reuse terms on the page (only "© 2017 - 2026"). This replaces the earlier research finding that no bulk export was found.

## Decision (Daniel, on the recommendations)
1. **Bundle the ANMDMR list in the app.** A build script turns the Excel file into a compact, versioned brand → INN → ATC (+ form and strength) file, checked automatically and refreshed with each app build, like the knowledge files (0004). Users can type a brand ("Trombostop") or an active ingredient; Nouri stores the INN and ATC code. It works offline. Combination products keep every INN. Packages without an ATC code fall back to the INN.
2. **Food and timing rules for the researched list, with an honest gap.** Rules cover the medicines and classes in research areas 06 and 11, written from official leaflets (SmPC/RCP) and the research. Examples: vitamin K antagonists, levothyroxine, the statins grapefruit affects, MAO inhibitors, metformin, SGLT2 inhibitors, GLP-1 agonists, lithium, bisphosphonates, potassium-raising drugs, antiepileptics, isotretinoin and others. Rules attach to the INN or ATC class, never to a brand. **Any other medicine is still recognised and stored**, with the message: "Nouri has no food rules for this medicine; ask your pharmacist."
3. **Permission:** using the list in the private build is fine. **Before any publication, Daniel emails ANMDMR about reuse** (Romania's open-data law, Law 179/2022, may apply; not checked); Claude drafts the email.

## Consequences
- The engine's medicine model is INN + ATC + form + strength + country + local brand (research §7.3). Other EU countries are added later from EMA product data.
- Interaction rules are curated, not a full interaction database; a licensed database is reconsidered before publication (0002).
- WHO ATC codes are refreshed yearly (each January); the ANMDMR file already carries them.

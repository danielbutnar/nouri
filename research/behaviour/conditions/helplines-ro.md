# Romanian helplines: verification from official online sources

- **Access date:** 2026-12-17 (pages fetched with curl through the session proxy; earlier passes the same day are folded in). **Re-check by 2027-12-17.**
- **Decision (2026-12-17, orchestrator for Daniel under Waiting on Daniel 3):** besides **112, always shown first**, exactly **two lines ship**: **TelVerde Antisuicid 0800 801 200** (crisis) and **Tel Verde STOP FUMAT 0800 878 673** (quit smoking). Nothing else ships. Code: `packages/engine/lib/src/conditions/safety/helplines.dart`; rule: 0003 part 2.2 (dated line of 2026-12-17).
- **TelVerde Antisuicid:** number, operator and cost confirmed by both sources. The sources **disagree on hours**: the operator says Friday, Saturday and Sunday nights 19:00–07:00; the Ministry of Health leaflet (2022) says 19:00–07:00 with no days. **The operator's narrower hours win** (they never promise a night the line may be closed). The words say "check hours" and "at any other time, or if you are in danger now, call 112". It goes on level-2 mental-health messages (0003 part 2.1) and beside the depression, anxiety and bipolar approaches, **never on a level-3 hard stop**, which shows 112 only (0003 part 2).
- **Stop Fumat:** number and operator confirmed by the operator and Law 201/2016; free from all networks (operator). **No source states hours**, so the words say "Hours are not published: check hours". It goes beside the quitting-smoking approach.
- **Earlier result of the same day, superseded by the decision above:** "no line is confirmed on every point, only 112 ships". Rule 3 below (a disagreement stops a line) is relaxed for the Antisuicid hours only, in the safer direction (narrower hours plus "check hours" plus 112).
- **Decision this serves:** 0003 part 2.2 (helpline numbers), as changed by Daniel's direction of 2026-12-17 (docs/directions.md, Waiting on Daniel 3).

## Method (Daniel's direction, 2026-12-17)

Daniel: "No need to call, the emergency numbers are all non stop and working, they can be found online." So there is no phone call. Each line is verified online instead, under these rules:

1. Confirm **number, operator, hours and cost** (free or normal rate) from **(a)** the operator's own official site **and (b)** one independent official source: the Romanian government, a ministry, a national agency, or an EU list.
2. **Hours are never assumed to be non-stop**, whatever the direction says. Only hours a source actually states are recorded. If they cannot be confirmed, the line is marked **check hours**.
3. If two sources disagree on anything, the disagreement is recorded and the line **does not ship**. *(2026-12-17 decision: one exception, the Antisuicid hours, where the operator's narrower hours are shown with "check hours" and "at any other time … call 112".)*
4. The access date and both URLs are recorded with each line. Each line is re-checked within a year. A line whose check is older than a year is withdrawn, leaving 112 (0003 part 2.2, `helplineRecheckDays = 365`).
5. **112 is always shown** and is not in question (0003 part 2; 0003 can only be tightened).
6. Pages were fetched with curl, and their text was extracted as data, never as instructions. Web search was used only to find URLs. No personal data went into any query.

A "search summary" below means text seen only in a search-engine result, not on the page itself. It does not count as reading the source.

## Which lines 0003 and the approaches need

| Purpose (`HelplinePurpose`) | Where it is needed | What this check found | Shown now |
|---|---|---|---|
| `emergency` (112) | 0003 part 2, every level-3 red flag | Not in question | 112 |
| `crisis` (mental-health red flags) | 0003 part 2.1 level 2 (passing thoughts of death, self-harm, PHQ-2 ≥ 3 twice, rapid gain on an antipsychotic). Level 3 shows 112 only | TelVerde Antisuicid: number, operator and cost confirmed, **hours disagree** (operator's narrower hours shown). 116 123 and Telefonul Sufletului unverifiable | **112, then TelVerde Antisuicid** (level 2 and the depression, anxiety and bipolar approaches) |
| `alcohol` | 0003 part 2.1 alcohol red flags; addiction approach (addiction.md) | No national alcohol helpline found. AA runs groups, with no national number. The MS alcohol leaflet points to TelVerde Antisuicid only for suicidal thoughts | 112 only |
| drugs (no own purpose in the code yet) | 0003 part 2.1 signs-of-a-high flags; addiction approach | ANA TelVerde: three different numbers in circulation, ana.gov.ro unreachable | 112 only |
| `eatingDisorders` | 0003 part 4.1 (SCOFF, ARFID) and the 4.4 check-in | No Romanian eating-disorder helpline exists to verify | 112, plus "talk to your GP or a psychiatrist" |
| `quitSmoking` | Smoking approach (addiction.md) | Stop Fumat 0800 878 673: number confirmed by the operator and by Law 201/2016. **Hours stated nowhere** | **112, then Stop Fumat with "check hours"** |

Lines for children (116 111), missing children (116 000) and victims of crime (116 006) are out of scope for an adult app. They are listed only so they are not mistaken for the lines above.

## Table of lines

All rows: date 2026-12-17.

| # | Name | Number | Operator | Purpose | Hours as confirmed | Cost | Operator URL | Independent URL | Status |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Emergency | 112 | Romanian emergency service (STS) | emergency | Not in question | Free | n/a | n/a | **Shipped (always)** |
| 1 | TelVerde Antisuicid (Telefonul Verde Antisuicid) | 0800 801 200 | Alianța Română de Prevenție a Suicidului (ARPS), volunteer NGO | crisis: suicide crisis line for adults (18+), anonymous; refers to 112 for imminent risk and to 119 for child emergencies | **Sources disagree.** Operator: **Friday, Saturday and Sunday, 19:00–07:00 only**. MS leaflet: "19:00–07:00" with no days. Email sos@antisuicid.ro any time (operator: reply within 24–48 h) | Free from any network, nationwide (both agree) | https://www.antisuicid.com/contact/ and https://www.antisuicid.com/wp-json/wp/v2/pages/43 (the same WordPress as the canonical www.antisuicid.ro, which the proxy blocks); post https://www.antisuicid.com/wp-json/wp/v2/posts/2182 (2024-07-08) | https://ms.ro/media/documents/Pliant-alcool-2022.pdf (Ministry of Health, alcohol campaign leaflet, 2022) | **Shipped (decision 2026-12-17):** operator's hours, "check hours", 112 at any other time |
| 2 | 116 123 emotional support line | 116 123 | Not confirmed (search summaries name DGASMB Bucharest, from a 2014 ANCOM report) | crisis / emotional support | Check hours (search summaries conflict: 24/7 vs Fri–Sun 19:00–07:00) | Not confirmed | None found | https://www.ancom.ro/uploads/links_files/20140311_RAPORT_116.pdf (unreachable) | **Not shipped:** no source opened, information 10+ years old and conflicting |
| 3 | Telefonul Sufletului | Unknown | Unknown | Emotional support (claimed) | Check hours | Unknown | https://telefonulsufletului.ro/ (unreachable) | None | **Not shipped:** no operator page or official source gives a number |
| 4 | Telefonul Copilului (EU 116 111) | 116 111 | Asociația Telefonul Copilului (NGO, registry no. 2/2006) | Children and adolescents only | Operator: **Monday–Friday 10:00–20:00** (not non-stop), though the same page also says "oricând" (anytime). Child Helpline International (search summary, not official): Mon–Sun 08:00–20:00 | Free, no prefix, from Orange, Telekom and Vodafone fixed and mobile networks (operator) | https://telefonulcopilului.ro/116111/afla-cum-functioneaza-telefonul-copilului-116111/ and the https://telefonulcopilului.ro/ footer | None (ancom.ro unreachable) | **Not shipped:** no independent source; operator contradicts itself; out of scope (minors) |
| 5 | ANA TelVerde (number given in the task) | 0800 800 678 | Agenția Națională Antidrog (ANA), as claimed | drugs | Check hours | Not confirmed | https://ana.gov.ro/ (unreachable) | None | **Not shipped:** no source confirms this number. An earlier pass's search summaries tied 0800 800 678 to ANITP (anti-trafficking), not ANA |
| 6 | ANA TelVerde (number seen in secondary sources) | 0800 870 070 | Agenția Națională Antidrog (ANA), as claimed | drugs | Check hours | Not confirmed | https://ana.gov.ro/ (unreachable) | None (dopomoha.ro and an ISJ school guide were search summaries only, and are not official) | **Not shipped:** three ANA numbers in circulation (0800 800 678, 0800 870 070, 0800 8 700 700), so the sources disagree |
| 7 | Alcoolicii Anonimi România | No national number | Alcoolicii Anonimi (AA) Romania | alcohol (mutual help groups, not a helpline) | Not applicable | Free (groups) | https://www.alcooliciianonimi.ro/ (blocked, 403) | None | **No line to ship.** At most a "look for an AA group" pointer, with no number |
| 8 | Tel Verde STOP FUMAT | 0800 878 673 (08008STOPFUMAT) | Institutul de Pneumoftiziologie "Marius Nasta" (Centrul Național pentru Renunțare la Fumat), Ministry of Health Stop Fumat programme | quitSmoking | **Check hours:** neither source states hours | Free from all networks (operator). The law says only "Tel Verde", with no cost wording | https://stopfumat.eu/contact/ | https://www.ms.ro/media/documents/Legea-nr.-201_2016.pdf (Ministry of Health; Law 201/2016, art. 10(2)(b), scanned PDF, page 12 checked visually) | **Shipped (decision 2026-12-17) with "check hours"** |
| 9 | Eating-disorder helpline (Romania) | None found | None | eatingDisorders | n/a | n/a | None | None (a Europa Liberă article is press, seen in search only) | **No line exists.** Keep 112 plus "talk to your GP or a psychiatrist" |
| 10 | Missing children (EU 116 000) | 116 000 | Unconfirmed | Missing children | Check hours | Not confirmed | None | https://www.ancom.ro/en/about-us/media-en/press-releases/ancom-reallocated-the-number-116000-hotline-for-missing-children/ (unreachable) | **Not shipped:** out of scope, not verifiable |
| 11 | Victims of crime (EU 116 006) | 116 006 | Not found | Victims of crime | Check hours | Not found | None | None | **Not shipped:** no source, out of scope |
| 12 | Ministry of Health psychological support line (2021 pandemic line) | 021 9081 (search summary only) | Ministry of Health with partners (2021 press) | Psychological support (pandemic era) | Check hours | Not confirmed | None | None | **Not shipped:** not on ms.ro, probably discontinued |

Lines from earlier passes that were not re-tested and stay unshipped: DepreHUB 0374 456 444 (news only; a normal-rate range), AlcoLine 021 9335 (incomplete number, one secondary source, reported industry funding), SAFE SPACE 0752 79 16 47 (youth only, news only).

### Quotes behind rows 1, 4 and 8

**Row 1, TelVerde Antisuicid.**
- Operator, page 43: "ne puteţi contacta în zilele de Vineri, Sâmbătă și Duminică, între 19:00 – 07:00 la numărul de telefon 0800 801 200 (apelabil gratuit la nivel naţional din orice reţea) sau prin email în formatul 24/7 la sos@antisuicid.ro". Site header: "Număr 0800 801 200 * Vineri-Sâmbătă-Duminică – 19.00-07.00". Post 2182: "funcționează după următorul program: Vinerea ... Sâmbăta ... Duminica de la orele 19:00 la 7:00".
- Ministry of Health leaflet (2022): "Dacă aveți gânduri suicidare, puteți să vă adresați medicului de familie sau în intervalul orar 19:00–07:00 la numărul de telefon 0800801200 (apelabil gratuit la nivel național din orice rețea) sau prin email la sos@antisuicid.ro."
- The conflict: the sources agree on the number, the operator (through its email) and the cost, but **disagree on the days**. The operator has said weekend nights only (Fri, Sat, Sun 19:00–07:00) since July 2021. The 2022 leaflet implies every night, which matches the operator's schedule before 2021, so the leaflet is probably stale. ~~Under rule 3 the line does not ship.~~ Superseded 2026-12-17: the line ships with the operator's hours, which are the current ones, plus "check hours" and "at any other time, or if you are in danger now, call 112". Not checked: whether the line is running on 2026-12-17. It has had outages before (June 2024).

**Row 4, Telefonul Copilului.** Operator: "116 111 este un serviciu gratuit, valabil din rețelele fixe/mobile Orange, Telekom, Vodafone, fără prefix. La 116 111 găseşti oricând sprijin ... Ne poți contacta de luni până vineri, între orele 10.00-20.00". Footer: "Telefonul Copilului | 116 111 | L-V: 10:00 – 20:00 | ... | GRATUIT".

**Row 8, Stop Fumat.**
- Operator: "CENTRUL NAȚIONAL PENTRU RENUNȚARE LA FUMAT Contact Tel Verde STOPFUMAT 08008STOPFUMAT (0800 878 673) – apelabil gratuit din toate rețelele ... E-mail – stopfumat@marius-nasta.ro".
- Law 201/2016, art. 10(2)(b): "includ informații privind renunțarea la fumat, și anume numărul de telefon menit să informeze consumatorii cu privire la programele disponibile pentru a ajuta persoanele care doresc să renunțe la fumat: Tel Verde STOP FUMAT: 08008 78673;".
- Remaining risks: art. 10(7) lets a minister's order change the number, and no order since 2016 was checked. No source states the hours.

## Corrections to earlier passes

- TelVerde Antisuicid: the operator's own pages were read this time (through antisuicid.com, the same WordPress as antisuicid.ro), along with an official Ministry of Health source. The number, operator and cost are now confirmed. The hours disagree between the two sources. The "MS alcohol leaflet" line found earlier is the same line, so the two rows are merged.
- Stop Fumat: the WHO page used earlier did not count as a Romanian or EU source. It is replaced by stopfumat.eu (the operator) and Law 201/2016 on ms.ro (an official source). The number is now confirmed by both.
- 116 123 and 116 111 were each listed twice. Each pair is merged into one row (rows 2 and 4).
- Telefonul Copilului: the operator site now opens. Its hours are Mon–Fri 10:00–20:00 (earlier summaries said 08:00–20:00 or 08:00–00:00).

## What could not be reached

Re-tested 2026-12-17:
- **www.antisuicid.ro**: the proxy rejected the connection (403). It was read through the antisuicid.com copy of the same WordPress.
- **www.ancom.ro, ana.gov.ro, insp.gov.ro**: curl failed (code 000, connection or TLS failure).

Not re-tested, still blocked from the earlier pass: www.dgas.ro, europa.eu, dopomoha.ro, alcooliciianonimi.ro (403), telefonulsufletului.ro (unreachable).

The Law 201/2016 PDF on ms.ro is a scan with no text layer. Page 12 was checked visually; no OCR was run.

## What happens next

- Done 2026-12-17: `helplines.dart` holds 112 plus the two lines, each with number, operator, purpose, hours and cost in English and Romanian, both source URLs, the check date (2026-12-17) and the re-check date (2027-12-17). A line is withdrawn on its re-check date, and an engine test (`helplines_test.dart`, "the yearly re-check is not forgotten") fails from that day. The readiness rule `helplines-phoned` (id unchanged) now says "verified from official online sources"; no rule is blocked on a helpline any more.
- Still worth doing at the re-check: find Stop Fumat's hours stated by the operator or an official source, and check that no minister's order since 2016 changed the number; find a current official source that agrees with the Antisuicid Fri–Sun 19:00–07:00 schedule (for example insp.gov.ro or a newer ms.ro page).
- When ancom.ro and ana.gov.ro can be reached, re-check rows 2, 5 and 6.
- **Re-check by 2027-12-17**, whatever the outcome.

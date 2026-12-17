# Romanian helplines: verification from official online sources

- **Access date:** 2026-12-17. **Re-check by 2027-12-17.**
- **Result:** no Romanian line could be confirmed from two official sources. **Only 112 ships.** This matches `packages/engine/lib/src/conditions/safety/helplines.dart`, which already ships only 112.
- **Decision this serves:** 0003 part 2.2 (helpline numbers), as changed by Daniel's direction of 2026-12-17 (docs/directions.md, Waiting on Daniel 3).

## Method (Daniel's direction, 2026-12-17)

Daniel: "No need to call, the emergency numbers are all non stop and working, they can be found online." So no phone call. Each line is verified online instead, under these rules:

1. Confirm **number, operator, hours and cost** (free or normal rate) from **(a)** the operator's own official site **and (b)** one independent official source: Romanian government, a ministry, a national agency, or an EU list.
2. **Hours are not assumed to be non-stop**, whatever the direction's wording. Only the hours a source actually states are recorded. If the hours cannot be confirmed, the line is marked **check hours**.
3. If two sources disagree on anything, the conflict is recorded and the line **is not shipped**.
4. The access date and both URLs are recorded with each line. A line is re-checked within a year; one whose check is older than a year is withdrawn, leaving 112 (0003 part 2.2, `helplineRecheckDays = 365`).
5. **112 is always shown** and is not in question (0003 part 2; 0003 can only be tightened).
6. Web search and fetch only. No personal data in any query.

A "search summary" below means text seen only in a search-engine result snippet, not on the page itself. It does not count as reading the source.

## Which lines 0003 and the approaches need

| Purpose (`HelplinePurpose`) | Where it is needed | What this check found | Shown now |
|---|---|---|---|
| `emergency` (112) | 0003 part 2, every level-3 red flag | Not in question | 112 |
| `crisis` | 0003 part 2.1 level 2 (passing thoughts of death, self-harm, PHQ-2 ≥ 3 twice); level 3 shows 112 only | TelVerde Antisuicid, Telefonul Sufletului and 116 123 all unconfirmed, with conflicts | 112 only |
| `alcohol` | 0003 part 2.1 alcohol red flags; addiction approach (addiction.md) | No national number found; one candidate is industry-funded | 112 only |
| drugs (no own purpose in the code yet; falls under `alcohol`/`crisis` use) | 0003 part 2.1 signs-of-a-high flags; addiction approach | Two conflicting ANA TelVerde numbers | 112 only |
| `eatingDisorders` | 0003 part 4.1 (SCOFF, ARFID), 4.4 check-in | No Romanian ED helpline exists, per the sources found | 112 only |
| `quitSmoking` | Smoking approach (addiction.md) | WHO gives 0800 878 673; conflicts with 0800 878 423; no Romanian source read | 112 only |

Lines for children (116 111), missing children (116 000) and victims of crime (116 006) are out of scope for an adult app and are listed only for completeness.

## Table of lines

| # | Name | Number | Operator | Purpose | Hours as confirmed | Cost | Operator URL | Independent URL | Date | Status |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | Emergency | 112 | Romanian emergency service (STS) | emergency | Not in question | Free | n/a | n/a | 2026-12-17 | **Shipped (always)** |
| 1 | TelVerde Antisuicid | 0800 801 200 (unconfirmed; an older article gives 0800 080 100) | Alianța Română de Prevenție a Suicidului (ARPS), unconfirmed | crisis | **Check hours**: secondary summaries conflict four ways (19:00–07:00; 24/7; Fri–Sun nights only; 12 h a day, 7 days) | Unconfirmed (0800 TelVerde numbers are normally free; no official page read) | https://www.antisuicid.com: ENOTFOUND (blocked), not read | None reachable | 2026-12-17 | **Not shipped**: two candidate numbers, hours conflict, no source read first-hand |
| 2 | Telefonul Sufletului | Not established | Not established | crisis | Check hours | Not established | https://www.telefonulsufletului.ro: not fetched (stopped after repeated blocked hosts) | None | 2026-12-17 | **Not shipped**: number and operator not identified; summaries conflate it with the ARPS line |
| 3 | Emotional support line (EU 116 123) | 116 123 | Unknown. A 2014 ANCOM report (search summary only) names DGAS București with a child/adolescent suicide-prevention centre from 1 Oct 2012; an undated ANCOM notice says no provider applied | crisis / emotional support | Check hours (only a non-official directory, TherapyRoute, says 24/7) | Unconfirmed (EU Decision 2007/116/EC requires free calls; no Romanian source read) | None found | https://www.ancom.ro/uploads/links_files/20140311_RAPORT_116.pdf (blocked); https://europa.eu/youreurope/citizens/travel/security-and-emergencies/emergency/faq/index_ro.htm (search summary only) | 2026-12-17 | **Not shipped**: operator unknown, ANCOM sources contradict, data 2012–2014, national reach unknown |
| 4 | Telefonul Copilului (EU 116 111) | 116 111 (online chat 116111.ro per a news article) | Asociația Telefonul Copilului (per Child Helpline International summary; operator site not opened) | children and young people | **Conflict**: ANCOM list (search summary) says non-stop national; Child Helpline International says Mon–Sun 08:00–20:00 | Unconfirmed | Not opened | https://childhelplineinternational.org/romania-telefonul-copilului-116111-romania/ (blocked; an NGO network, not an official source) | 2026-12-17 | **Not shipped**: hours conflict; out of scope (minors). ANA "Safe Place" link only from a news article |
| 5 | ANA TelVerde, candidate A | 0800 800 678 (no source links it to ANA) | Agenția Națională Antidrog (claimed) | drugs | Check hours | Unverified | https://ana.gov.ro: ENOTFOUND (blocked) | None | 2026-12-17 | **Not shipped**: disagrees with candidate B |
| 6 | ANA TelVerde, candidate B | 0800 870 070 | Agenția Națională Antidrog (per a third-party copy of a brochure) | drugs | Check hours | Unverified | https://ana.gov.ro: blocked | https://cdn.zoso.ro/img/2024/04/material-agentia-nationala-antidrog.pdf (news-site CDN, not official; search summary only: "Telverde:0800870070") | 2026-12-17 | **Not shipped**: no official source read; disagrees with candidate A; ANA reportedly being reorganised under the Ministry of Health (2024–25) |
| 7 | National alcohol helpline (AlcoLine, ALIAT) | Not found | ALIAT (reportedly funded by Heineken Romania, per search results) | alcohol | Check hours | Unverified | None | None | 2026-12-17 | **Not shipped**: no number, no official page; industry funding must be reviewed before any display |
| 8 | Alcoolicii Anonimi România (resource, not a helpline) | No national number; local coordinators' phones only (personal, undated news articles) | Local AA groups | alcohol (mutual help) | Meeting times only | Free | Not verified | https://www.alcoholics-anonymous.org.uk/wp-content/uploads/2024/05/Romania.pdf (AA Great Britain; not an official source) | 2026-12-17 | **Not shipped**: no phone number may ship; a link to the Romanian AA site only once its URL is verified |
| 9 | Programul Național Stop Fumat, TelVerde quit line | 0800 878 673 per WHO (read first-hand); conflicts with 0800 878 423 found earlier | Ministry of Health programme, reportedly run by Institutul de Pneumologie "Marius Nasta" (non-official directory only) | quitSmoking | **Check hours**: WHO gives none | Listed by WHO as "toll-free"; no Romanian source | https://stopfumat.eu/ (linked by WHO as Romania's cessation site; not fetched) | https://www.who.int/campaigns/world-no-tobacco-day/2021/quitting-toolkit/toll-free-quitlines (read 2026-12-17: "National quit line: 0800 878 673"). WHO is an international body's 2021 campaign page, not a Romanian or EU official source, so it does not meet rule 1b | 2026-12-17 | **Not shipped**: operator site not read, no qualifying independent source, number conflict unresolved. Closest to shipping: needs stopfumat.eu plus ms.ro or insp.gov.ro |
| 10 | Eating disorders | None found | APTTA surfaced as an association; no helpline | eatingDisorders | Check hours | Unknown | None | https://romania.europalibera.org/a/tulburarea-comportamentullui-alimentar-romania/31909790.html (news, not official: Romania has no specialised ED centres) | 2026-12-17 | **Not shipped**: no line exists to verify. `eatingDisorders` shows 112 only. DepreHUB's claims (free, 24/7) unverified and a different category |
| 11 | Missing children (EU 116 000) | 116 000 | Unconfirmed; ANCOM press release says the number was reallocated, current holder not read | missing children | Check hours | Unconfirmed | None | https://www.ancom.ro/en/about-us/media-en/press-releases/ancom-reallocated-the-number-116000-hotline-for-missing-children/ (blocked) | 2026-12-17 | **Not shipped**: out of scope; operator unknown |
| 12 | Victims of crime (EU 116 006) | 116 006 | Unconfirmed | victims of crime | **Conflict**: e-Justice summary says 09:00–21:00; ANCOM list summary implies non-stop | Unconfirmed | None | https://e-justice.europa.eu/topics/your-rights/victims-crime/victims-rights-country/5-my-rights-support-and-assistance/ro_ro (search summary only) | 2026-12-17 | **Not shipped**: out of scope; no operator; hours conflict |
| 13 | Ministry of Health / INSP mental-health information line | None found (021 9081, pandemic-era university clinic, and 021 9524 from a secondary source: both unverified, possibly inactive) | Ministry of Health / INSP | mental-health information | Check hours | n/a | None | None | 2026-12-17 | **Not shipped**: no national line found |

Note on hours: no line had its hours confirmed by any official source. Daniel's wording ("non stop") was not taken as evidence. Three lines (1, 4, 12) have sources that give different hours.

## Corrections made to the input list

- 116 123 appeared twice: merged into row 3.
- 116 111 appeared three times: merged into row 4.
- 116 000: the ANCOM URL was given as the operator URL. ANCOM is the regulator, not the operator, so it is moved to the independent column.

## What could not be reached

Re-checked 2026-12-17. These hosts did not resolve (ENOTFOUND), meaning this session's network blocks them:

- www.antisuicid.com
- www.ancom.ro
- childhelplineinternational.org
- ana.gov.ro

Under the network rule (stop after repeated blocked hosts), these were then not fetched: www.telefonulsufletului.ro, stopfumat.eu, europa.eu, e-justice.europa.eu. The only page opened was www.who.int.

To finish verification, these hosts need to be allowed in the environment's network settings: www.ancom.ro, www.antisuicid.com, ana.gov.ro, stopfumat.eu, www.ms.ro, insp.gov.ro (and ideally europa.eu, e-justice.europa.eu, www.telefonulsufletului.ro). Allowing hosts is an environment change, not one of Daniel's decisions about the app.

## What happens next

- `helplines.dart` stays as it is: 112 plus four Romanian purposes with no number. No code change is needed from this check.
- The comment in `helplines.dart` and 0003 part 2.2 still say "phoned"; they should be updated to the online method above in the change that next touches them (Daniel's direction 2026-12-17 supersedes the phone call).
- When the hosts are reachable, re-run this check line by line. A line ships only when both sources agree on number, operator and cost; hours are shown as stated, or as "check hours".
- **Re-check by 2027-12-17**, whatever the outcome.

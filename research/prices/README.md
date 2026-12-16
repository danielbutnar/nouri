# Supermarket prices for Nouri: where a weekly baseline can legally come from

Date: 2026-12-16. Context: decision 0002 makes cost a core feature (estimated price per recipe and per plan). Daniel wants a weekly baseline of real prices from the big Romanian chains (Kaufland, Lidl, Carrefour, Mega Image, Auchan, Profi, Penny, Selgros, Metro, ...) across all food types.

**Hard rule kept in this note:** stay inside every site's terms and the law. "Other apps do it" is not evidence that it is allowed. Nothing was scraped for this research.

**Big caveat on evidence.** In this session almost every Romanian host was blocked at the network level: monitorulpreturilor.info, consiliulconcurentei.ro, legislatie.just.ro, data.gov.ro, insse.ro, all retailer sites, prices.openfoodfacts.org and the comparison sites. **No robots.txt and no terms page could be opened directly.** Everything below comes from search-engine excerpts of those pages. Quotes are marked:
- **[excerpt]**: wording as returned by the search engine from that URL. Very likely the page's wording, but not read in full.
- **[UNVERIFIED]**: a claim I could not tie to a primary text, or that comes from memory or press only.
- **[TO CHECK]**: a concrete thing Daniel (or a later session with those hosts allowed) must open and read before relying on it.

**Update 2026-12-16 (primary check):** a later session could open lidl.ro, kaufland.ro, auchan.ro and prices.openfoodfacts.org directly. The quotes from those sites are now verbatim and marked **[primary]**. monitorulpreturilor.info, consiliulconcurentei.ro, legislatie.just.ro, data.gov.ro, insse.ro, mega-image.ro, carrefour.ro and EUR-Lex still could not be opened. Their items keep their old markers. Details are in the last section, "Primary check (2026-12-16)".

This is research, not legal advice.

---

## 0. The short answer

1. **There is no official, reusable, all-chains weekly price feed you can just download.** The Competition Council's *Monitorul Prețurilor* is the closest thing. Retailers must give it prices *on request* under the Competition Law, and it shows ~30,000 products from 9 chains. But **no open-data licence, public API or download was found**, and the data was supplied by the retailers, so reuse needs the Council's permission. Ask them. It is free and it is the single best source if they say yes.
2. **Retailer websites and apps forbid reproduction without written consent** (Auchan website terms [primary]; Carrefour app terms, Mega Image, Profi, Lidl campaign site [excerpts]). lidl.ro and kaufland.ro show no website terms of use at all [primary]. That is not a licence: copyright and the database right still apply. So **bulk-collecting prices from retailer sites, apps or leaflets is out**, unless the retailer agrees in writing. Also, the EU database right (Directive 96/9/EC Art. 7(1) and 7(5)) independently forbids extracting a substantial part of a retailer's catalogue, and "repeated and systematic" extraction of insubstantial parts where it conflicts with normal exploitation or unreasonably prejudices the maker, whatever its terms say (see [../recipes/README.md](../recipes/README.md) section 4). Where the database right does not apply, the site's terms can still bind on their own (CJEU *Ryanair v PR Aviation*, C-30/14, 2015 [from memory, UNVERIFIED wording]).
3. **Comparison apps in Romania mostly take data from retailer websites/leaflets "automatically"** (their own words), or from the official monitor's backend, or from users. None of them is evidence that Nouri may do the same.
4. **Legitimate sources that need no extra permission for Nouri's private use:** INS official statistics (average prices, CPI by food item; use with source citation, reproduction of INS content needs written authorisation [excerpt]), Open Prices (ODbL, crowdsourced; only **94 prices in RON** in the whole database on 2026-12-16 [primary, API count], so it is close to useless for Romania today), and the user's own receipts/inputs.
5. **Recommendation (ranked, revised 2026-12-16):** (1) ask the Competition Council for permission to reuse the Monitor data; (2) meanwhile build a hand-curated reference basket (~150-250 generic items) priced from INS statistics plus manual checks (mainly shelf prices seen in store and Daniel's own receipts; retailer websites only for occasional spot checks, and not on auchan.ro, whose terms forbid any use of its content without consent [primary]), refreshed weekly by a person, not a bot; (3) user-entered prices and on-device receipt reading; (4) direct written permission from Lidl (moved up: Lidl still publishes **one national price list of its whole permanent range as a downloadable PDF, every weekday** [primary]), then other retailers; (5) contribute to and read from Open Prices (moved down: 94 RON prices in total). Scraping retailer sites, apps or the Monitor's backend web service is ranked "do not do".

---

## 1. Official sources

### 1.1 Monitorul Prețurilor (Competition Council, monitorulpreturilor.info)

**What it is.** Run by Consiliul Concurenței (CC). Launched for food on 15 October 2019 after a 2016 pilot (Bucharest-Ilfov, 128 products in 64 generic categories, 303 stores). It also covers fuel. Web plus Android/iOS apps (Google Play id `ro.ingr.pmonand`; App Store id 1468449358).
- CC press release, "Consiliul Concurenței lansează «Monitorul prețurilor produselor alimentare»": https://www.consiliulconcurentei.ro/comunicate/consiliul-concurentei-lanseaza-monitorul-preturilor-produselor-alimentare/ . Per press coverage of that release, it shows about **30,000 products in over 1,700 stores** of Carrefour, Kaufland, Penny, Selgros, Mega Image, Lidl, Cora, Auchan and Profi (a1.ro, romania-insider.com/food-price-monitor-launch) [excerpt via press].
- CC release "Aplicația Monitorul Prețurilor a fost îmbunătățită" (April 2020): https://www.consiliulconcurentei.ro/comunicate/consiliul-concurentei-aplicatia-monitorul-preturilor-a-fost-imbunatatita/ (PDF: https://www.consiliulconcurentei.ro/wp-content/uploads/2020/04/actualizare_monitor_apr_2020.pdf). Data is uploaded "**zilnic, la nivel național, de către companiile partenere**" (daily, nationally, by the partner companies) [excerpt].
- A later CC release added a section for products with capped mark-ups: https://www.consiliulconcurentei.ro/comunicate/consiliul-concurentei-a-actualizat-monitorul-preturilor-cu-o-sectiune-dedicata-produselor-cu-preturi-plafonate/
- Technical partner: GS1 România ("consultantul si dezvoltatorul tehnic al platformei"), with ANPC and Nielsen involved at launch [excerpt via press, revistaprogresiv.ro]. Other press (search summary of economica.net / wall-street.ro, 2019) says the app was built by Maguay under a contract of about 1.42 million lei [UNVERIFIED; may refer to a different component].

**Coverage.** Food and some household goods (the full assortment that partners upload, not a fixed small basket), ~30,000 SKUs at launch. **Not in it:** Metro ("Lanţul Metro nu a intrat in acest proiect pentru că se adresează revânzătorilor" [excerpt, press]); Cora has since closed/converted to Carrefour. Auchan was missing at first (technical problems) and was later included [press; note that the launch-time list quoted above already names Auchan, and a Gândul article of April 2020 lists it too, so the timing of the gap is unclear, UNVERIFIED]. A 2026 money.ro/InfoCons article describes monthly analyses of shelf prices from Auchan, Carrefour, Kaufland, Lidl, Profi and Selgros for Sept 2025 to March 2026 [UNVERIFIED, search summary only]. In 2026, CC's president said: "Strângem date în fiecare zi, avem o platformă numită Monitorul preţurilor prin care primim preţurile din toate benzinăriile din marile lanţuri" (fuel) [excerpt, juridice.ro, July 2026]. **Current food chain list and update rhythm: [TO CHECK] on the site** (still not openable on 2026-12-16: the server does not send its intermediate TLS certificate, so a verifying client rejects it; see the last section). Known weakness: users say some prices lag shelf changes [excerpt, press].

**Legal basis.** Legea concurenței nr. 21/1996, **Art. 4** (paragraph (5), and per the July 2025 consolidated text also (6)):
- Introduced by OUG 39/2017 (Universul Juridic, https://www.universuljuridic.ro/legea-concurentei-21-1996-modificari-oug-39-2017/): "Întreprinderile care fac parte din comerţul modern cu produse alimentare şi nealimentare, de tip supermarket, hypermarket, discounter şi cash&carry vor transmite Consiliului Concurenţei, la cererea acestuia, preţurile de vânzare ale produselor, în scopul realizării de analize sau comparații de preț" [excerpt].
- Rewritten by OUG 25/2019 (https://www.universuljuridic.ro/legea-concurentei-nr-21-1996-modificari-oug-nr-25-2019/): "Întreprinderile transmit la cererea Consiliului Concurenţei preţurile de vânzare a produselor comercializate de acestea, în vederea realizării de analize, studii de piaţă sau comparaţii de preţ incluse în platformele on-line destinate informării consumatorilor. Selectarea sectoarelor din economie incluse în platformele online se realizează de către Consiliul Concurenţei, cu consultarea autorităţii de reglementare din sectorul respectiv." [excerpt].
- CC's consolidated text, July 2025: https://www.consiliulconcurentei.ro/wp-content/uploads/2025/07/Legea-concurentei-nr.-21-din-1996_iulie-2025.pdf ; official: https://legislatie.just.ro/Public/DetaliiDocument/189710 . **[TO CHECK]** exact current wording, and the fine article (press says 20,000-50,000 lei for not answering, zf.ro; that figure was reported for the 2017 version and may have changed since). Still not opened on 2026-12-16: legislatie.just.ro and consiliulconcurentei.ro reset the connection (also after a retry 30 s later), so the current Art. 4 text stays [excerpt].
- So: the obligation is **"at the Council's request"**, not a standing open-data duty. It is not a ministerial order. It is the law plus CC requests/protocols.

**Terms of use, reuse, API.** **None found.** No open-data licence, no documented public API, no download. The web app talks to a backend web service (an Apify actor for fuel says it "talks directly to the site's own JSON web service" and tells users to respect "the monitorulpreturilor.info terms and applicable law" [excerpt, apify.com/openrows/romania-fuel-prices]). A GitHub project `gov2-ro/monitorulpreturilor` (https://github.com/gov2-ro/monitorulpreturilor, About: "Interfață alternativă pentru monitorulpreturilor.info") documents the endpoints as `monitorulpreturilor.info/pmonsvc/Retail` and `/Gas` and says "Both APIs return XML with no authentication required" (so XML, not JSON, per that README). Its README names the source ("Monitorului Prețurilor, proiect al Consiliului Concurenței") but **states no permission or agreement from CC**, and no licence was visible on the repo page [read via GitHub page, 2026-12-16]. **An undocumented backend is not a licence.** Using it in bulk without permission is the same problem as scraping.

Reuse law: public-sector information reuse in Romania follows the Open Data Directive (EU) 2019/1024, transposed by **Legea nr. 179 din 9 iunie 2022 privind datele deschise şi reutilizarea informaţiilor din sectorul public** (title confirmed via the ONRC copy; it replaced Law 109/2007) [article numbers UNVERIFIED]. The Directive does **not** apply to "documents for which third parties hold intellectual property rights" (Art. 1(2)(c)) [from memory; EUR-Lex was not readable in two sessions, wording still UNVERIFIED]. The retailers supply the prices, and a retailer's price database may carry its own database right. So **CC may not be able to license reuse on its own**, and may refuse or need retailer consent. That is a question to ask, not to assume.

**robots.txt: still not readable [TO CHECK]**: https://monitorulpreturilor.info/robots.txt (TLS chain incomplete, 2026-12-16; terms page, "despre", reuse statement and API docs could not be opened either).

### 1.2 data.gov.ro

- Licence: **OGL-ROU-1.0** (https://static.anaf.ro/static/copyright/OGLROU10_14032016.pdf). Per the licence text: "Licența acordă inclusiv dreptul de a extrage şi/sau a reutiliza părţi substanţiale din această bază de date" [excerpt]; attribution required.
- **No food-price dataset (retail prices by chain) was found** on data.gov.ro in search results. [TO CHECK] search the portal for "prețuri", "IPC", "Consiliul Concurenței" (data.gov.ro reset the connection on 2026-12-16, also on retry).

### 1.3 INS (Institutul Național de Statistică)

- **What exists:** monthly CPI with detailed food sub-indices; and in the *Buletin statistic de prețuri* a table of **average prices of main products on agri-food markets in county-seat towns** (e.g. https://insse.ro/cms/sites/default/files/field/publicatii/buletin_statistic_de_preturi_nr01_2020.pdf). Prices are "prețuri cu amănuntul, inclusiv și TVA" (precizări metodologice, https://insse.ro/cms/files/statistici/comunicate/ipc/a25/precizari_metodologice_01.pdf) [excerpt]. TEMPO-Online gives CSV/XLS export.
- **Not by chain, monthly not weekly, and market (piață) prices for fresh produce**, not supermarket shelf prices. Good for a sanity check and a fallback "national average".
- **Reuse terms** (on INS publications) [excerpt]: "Reproducerea conţinutului acestei publicaţii, integrală sau parţială, în forma originală sau modificată, … este interzisă fără autorizarea scrisă a Institutului Naţional de Statistică. Utilizarea conţinutului acestei publicaţii, cu explicaţii sau justificări, în articole, studii, cărţi este autorizată numai cu indicarea clară şi precisă a sursei." Legal frame: Legea 226/2009 privind statistica oficială. **[TO CHECK]** TEMPO-Online's own terms (insse.ro reset the connection on 2026-12-16, also on retry, so the reuse terms and the average-price/CPI tables stay [excerpt]). Using INS averages inside Nouri's computed cost estimates, with "Sursa: INS" shown, is low risk while the app is private. Note the quoted permission covers use "în articole, studii, cărţi"; an app is not named, so **if Nouri is ever distributed, ask INS (or check TEMPO-Online terms) first**. Republishing INS tables wholesale needs written authorisation.

### 1.4 Other official

- Eurostat HICP by food item (EU reuse policy, CC BY 4.0 [from memory]): country-level indices only, no prices. Useful only to update a basket between manual checks.
- EU Price Indication Directive 98/6/EC requires unit prices on shelves (Romania: HG 947/2000 [UNVERIFIED]). This only makes manual checks easier.

---

## 2. The big retailers

**robots.txt read on 2026-12-16 [primary] for Lidl, Kaufland and Auchan** (quotes in the last section); Mega Image (HTTP 403, "Access Denied") and Carrefour (www.carrefour.ro redirects to carrefour.ro, which this network did not allow) are still [TO CHECK]. Note that robots.txt only states crawler etiquette. It does **not** grant a licence: the terms and the database right still apply.

| Chain | Site / app terms on reuse (what was found) | Public API / feed / affiliate | Online = in-store? |
|---|---|---|---|
| **Carrefour** (carrefour.ro) | Attributed here to the website terms ("Informații generale", https://carrefour.ro/vendor/page/general/front_vendor_id/Carrefour/): "Clientul nu va utiliza Website-ul pentru a reproduce, duplica, copia, vinde, revinde, distribui, publica sau exploata …" [excerpt]. **Verification:** a re-search for this exact phrase matched only the Carrefour *app* terms PDF ("Termene si Conditii App Carrefour 07.08.2020", https://carrefour.ro/corporate/storage/uploads/regulations/2020/08/Termene%20si%20Conditii%20App%20Carrefour%2007.08.2020.pdf), which bars using the app to reproduce, duplicate, copy, resell and distribute content; the website page itself is [TO CHECK]. Current app terms: https://carrefour.ro/corporate/aplicatia-carrefour/termeni-si-conditii/ [TO CHECK]. (2026-12-16: www.carrefour.ro answers 301 → carrefour.ro, a host this network did not allow; terms and robots.txt could not be opened.) | None found. Online shop has a marketplace (vendors), no public price API. No affiliate programme found on 2Performant. | **No guarantee.** "Ofertele de Produse si prețurile afișate pe Website sunt valabile atâta timp cat sunt vizibile pe Website și în limita stocului disponibil" [excerpt]. Store terms: https://carrefour.ro/termene-si-conditii-pentru-magazine (shelf vs till). Prices vary by store/format [UNVERIFIED]. |
| **Mega Image** (mega-image.ro) | https://www.mega-image.ro/termeni-si-conditii : all content (logos, images, texts, multimedia) belongs exclusively to Mega Image, protected by copyright and trademark law [excerpt, paraphrased by search]. Sister site abcmarket.ro: any reproduction, even partial, without prior written consent is forbidden [excerpt]. (2026-12-16: robots.txt and the terms page both return HTTP 403 "Access Denied" to this client; still unread.) | None found. | Online shop prices may differ from store [UNVERIFIED]. |
| **Profi** (profi.ro) | https://www.profi.ro/termeni-si-conditii/ : materials may not be copied, reproduced or distributed without written consent; commercial use forbidden [excerpt]. Via Profi terms list **databases and site structure** as protected and forbid storing/transmitting them without written consent [excerpt, https://www.via-profi.ro/termeni-si-conditii/]. | None found. | Leaflet prices only; no full online catalogue [UNVERIFIED]. |
| **Lidl** (lidl.ro, Lidl Plus) | Campaign-site terms (2019): content protected under "Legea nr. 8/1996"; limited, revocable licence for personal use only; other non-personal use forbidden [excerpt, https://surprize.lidl.ro/images/y2019/campaign/onlinecatalogue/pdf/termene-si-conditii.pdf]. Lidl Plus legal page https://www.lidl.ro/c/lidl-plus-informatii-legale/s10021655 opened [primary]: it is only a menu (data protection, assortment, scratch-card terms, Lidl Plus T&C). The Lidl Plus T&C link opens a leaflet viewer (image pages), not text, so its wording stays [TO CHECK]. **lidl.ro has no website terms-of-use page** [primary]: the footer "Informații" lists only payment methods, cookies, data protection, "Informații companie pentru website-ul Lidl" (operator: LIDL DISCOUNT SRL) and ANPC info. No terms page ≠ licence. | None found. | **Best case, confirmed 2026-12-16 [primary].** https://www.lidl.ro/c/preturile-la-zi/s10019622 : "Calitatea Lidl la același preț în toate magazinele din țară" (heading, no full stop on the page) / "În rețeaua de magazine Lidl găsești aceleași prețuri la produsele tale preferate. În fiecare zi, de luni* până vineri îți punem la dispoziție lista de prețuri a tuturor produselor din sortimentul permanent. Prețurile din fișier nu includ și garanția SGR. *Din motive logistice, în fiecare zi de luni prețurile se actualizează după ora 12:00." Link "Descarcă fișierul" → a PDF (preturiZilniceLidl.pdf; opened once on 2026-12-16: about 2,550 lines, columns "Denumire comerciala / Gramaj / Categorie / Pret vanzare"; no licence or reuse notice in it; not kept). History: since Aug 2015 Lidl says the same product has the same price in every Romanian store and publishes its permanent range online, "updated daily at 9:00" (Profit.ro, https://profit.ro/povesti-cu-profit/retail/lidl-va-avea-aceleasi-preturi-in-toate-magazinele-din-romania-si-le-va-afisa-pe-site-14466115: "Această listă va fi actualizată zilnic, la ora 9:00 AM", then 186 stores; Romania Insider). A 2016 Lidl clarification (antena3.ro) says the list covers the *basic (permanent) range*, updated daily; promotions are not in it [excerpt; current status UNVERIFIED]. A public list is still covered by site terms: it is a reason to ask Lidl, not permission to copy. |
| **Kaufland** (kaufland.ro) | **No website terms-of-use page exists** [primary, 2026-12-16]: neither the footer nor https://www.kaufland.ro/sitemap.html lists one; the only "termeni" page is "Termeni și condiții Kaufland Card XTRA" (loyalty card). No terms page ≠ licence. Group (Schwarz) terms elsewhere forbid automated access: Kaufland's BIT Benefit service bars "automated devices, search robots or data extractors" [excerpt, https://www.kaufland.bitbenefit.ro/terms] (that service only). | None found. Kaufland marketplace (kaufland.de etc.) has a *seller* API, not relevant to RO grocery [UNVERIFIED]. | Prices differ between stores (bugetul.ro report). The site itself is per store [primary, home page https://www.kaufland.ro/]: "Pentru a vedea oferta magazinului în care vrei să îți faci cumpărăturile, asigură-te că ai selectat acel magazin." Weekly offers are date-bound. |
| **Auchan** (auchan.ro) | https://www.auchan.ro/termeni-si-conditii , section "2. Drepturi de proprietate intelectuală și conținut" [primary, 2026-12-16]: "Conținutul www.auchan.ro , incluzând dar fără a se limita la logo-uri, reprezentări stilizate, simboluri comerciale, imagini statice, imagini dinamice, text și/sau conținut multimedia prezentate pe Site, sunt proprietatea exclusivă a Auchan România SA […]. Cumpărătorului nu îi este permisă copierea, distribuirea, publicarea, transferul către terțe părți, modificarea și/sau altfel alterarea, utilizarea, legarea la, expunerea, includerea oricărui Conținut în orice alt context decât cel original intenționat de Auchan România, includerea oricărui Conținut în afara Site-ului […] decât cu acordul scris expres al Auchan România." No clause on robots/automated access as such. | None found. | **Per store** [primary]: on delivery "se va aloca automat magazinul optim pentru livrare"; app terms: "pot aparea diferente de pret intre preturile afisate in aplicatie si preturile afisate la casele de marcat". |
| **Penny** (penny.ro) | Terms not found [TO CHECK]. | None found. | Leaflet prices; [TO CHECK] |
| **Selgros / Metro** | Terms not found [TO CHECK]. Cash-and-carry; Metro prices are for card-holding business customers. | Metro has partner/B2B programmes in other countries [UNVERIFIED for RO]. | Not consumer prices; low value for Nouri. |
| **Delivery apps** (Glovo, Wolt, Bringo, Freshful) | Glovo's Kaufland pages say prices are reference prices, final value on the receipt [excerpt]. | Their own terms; prices include platform mark-ups. | **No**: delivery prices are often higher than in store. |

**Conclusion for section 2:** every retailer whose terms could be seen forbids reproduction without written consent (Auchan now verified verbatim). Lidl and Kaufland have no website terms at all; that leaves copyright and the database right, not a licence. None offers a public API, product feed or affiliate programme for groceries (none found on 2Performant/Profitshare). The legal route to retailer data is **a written agreement**. Lidl is the most natural first ask (one national price list, already public).

---

## 3. Romanian price-comparison apps and sites: their own statements

| App / site | What it says about its data | Source |
|---|---|---|
| **Monitorul Prețurilor** (CC) | Data loaded "zilnic … de către companiile partenere" | CC release April 2020 [excerpt] |
| **Raft.** (app, 11 chains incl. Lidl, Carrefour, Auchan, Mega Image) | Takes offers daily and the full assortment periodically "din ce publică magazinele pe site-urile lor", normalises them and compares identical products | revistaprogresiv.ro, https://revistaprogresiv.ro/stiri/tech/raft-aplicatia-gratuita-care-compara-oferte-de-la-11-retele-de-magazine/ [excerpt; summary of the article, exact quote TO CHECK; a re-search on 2026-12-16 did not find this article or a "Raft" app, so treat the whole row as UNVERIFIED] |
| **PromoAzi** (promoazi.ro) | "Colectăm automat ofertele din cataloagele retailerilor și le afișăm într-un format ușor de căutat și comparat" | https://promoazi.ro/ [excerpt] |
| **CrowdPrice** (app) | Prices "provin din verificări de prețuri partajate de utilizatori direct în magazine"; users scan a product and add the price | Google Play, https://play.google.com/store/apps/details?id=com.crowdprice.app [excerpt] |
| **ePretz** (epretz.ro) | Prices collected periodically "from store feeds and public pages", stored with a timestamp | https://epretz.ro/presa [excerpt, translated by search] |
| **Preturi.ro** | Data from "automated sources of the online stores on the platform (product feeds and structured data channels)" i.e. shops that join | https://www.preturi.ro/ [excerpt, translated] |
| **Pretzi** (pretzi.ro, browser extension) | Prices "checked at every visit", each with a source and timestamp; 212 stores | https://pretzi.ro/ [excerpt]; source of data not stated |
| **Monitor de Preț** (monitordepret.ro, 70+ shops) | Not found [TO CHECK] | |
| **Kaufino, Ofertelecatalog, Tiendeo** (leaflet aggregators) | Show "cataloagele curente publicate" by chains; how they get them (agreement or copying) not stated | app store listings [excerpt] |

**Reading:** these apps use three models: retailer feeds or partnerships (only Preturi.ro-style shop programmes, mostly non-food e-commerce), **automated collection from retailer sites and leaflets** (Raft, PromoAzi, ePretz), and crowdsourcing (CrowdPrice). None publishes a licence from the supermarkets. They may have agreements we cannot see, or they may simply be taking the risk. **Neither is a precedent Nouri can rely on.**

---

## 4. Other legitimate sources

### 4.1 Open Food Facts / Open Prices
- Open Prices (prices.openfoodfacts.org), API docs https://openfoodfacts.github.io/open-prices/guides/API/ ; data guide https://openfoodfacts.github.io/open-prices/guides/data/ ; GitHub https://github.com/openfoodfacts/open-prices ; Parquet dump on Hugging Face `openfoodfacts/open-prices`.
- Licence: "data is licensed under ODbL 1.0, and images (proof) are licensed under CC-BY-SA 4.0" (OFF wiki, https://wiki.openfoodfacts.org/Project:Open-Prices) [excerpt]. ODbL duties: attribute; share-alike on a **public** derivative database; keep it open. A private app using it internally is fine; if Nouri ever publishes a merged price database, that database must be ODbL.
- Contributions come from users (photos of price tags and **receipts**, OCR-assisted) and via the API.
- **Romanian coverage: very thin [primary].** One query on 2026-12-16, `GET https://prices.openfoodfacts.org/api/v1/prices?currency=RON&size=1`, returned `{"page": 1, "pages": 94, "size": 1, "total": 94}`. That is 94 prices in lei in the whole database (the first one is dated 2024-07-11). The count of Romanian locations was not queried (one query only).

### 4.2 The user's own receipts and entries
- A user may photograph **their own** receipt and Nouri may read it. That is the user's own data, with no retailer licence issue. Keep it **on-device**. A Romanian *bon fiscal* shows store, CUI, date, products and prices. It can show partial card data or a loyalty-card number, so treat it as personal data under GDPR (Art. 4(1), Art. 5(1)(c) data minimisation). Store only item, price, chain, date, town. Never upload receipts or send them anywhere.
- Pooling users' prices across users = a crowdsourced database (like CrowdPrice/Open Prices). Fine legally with consent and minimisation, but Nouri is private and single-user for now, so this is only a per-user feature.

### 4.3 Weekly leaflets (cataloage)
- Leaflets are published by each chain (e.g. https://www.lidl.ro/c/cataloage-online/s10019911 ; offers "în limita stocului disponibil" [excerpt]). They are covered by the same site terms (reproduction only with consent) and by copyright on layout and photos.
- Promotional prices last about a week and are not the baseline. Copying them systematically into a database is the same problem as scraping. A person **reading** a leaflet and noting a handful of prices into a self-made basket (an insubstantial part, Directive 96/9/EC Art. 8(1)) is fine. Doing this every week for every chain may become "repeated and systematic" (Art. 7(5)) if it rebuilds a substantial part. Keep the manual basket small and generic. Separately from the database right, the site terms quoted in section 2 forbid using the site to "exploata" or reproduce content; a weekly routine that copies the same 150-250 items from one retailer's website into Nouri's database is closer to that than to ordinary browsing. So **the weekly manual round should rely on shelf prices seen in store and on Daniel's own receipts**; use retailer websites/leaflets only for occasional spot checks of a few items, and only where the site terms do not forbid copying (Lidl, Kaufland: no website terms; not Auchan, Carrefour, Mega Image, Profi).

---

## 5. Recommendation (ranked)

What Nouri actually needs: **a cost estimate per recipe and plan**, not live shelf prices. A per-ingredient *reference price per kg/l* (e.g. "pui piept ~32 lei/kg, range 27-38, Kaufland/Lidl/Carrefour typical") refreshed weekly is enough. Generic items (≈150-250: meat cuts, fish, eggs, dairy, oils, grains, pasta, legumes, fresh fruit/veg, frozen, bread, spices) cover almost every recipe.

| Rank | Option | Coverage | Freshness | Effort | Cost / permission |
|---|---|---|---|---|---|
| **1** | **Ask the Competition Council** for written permission to reuse Monitor data (weekly extract or API access) for a private, non-commercial nutrition app | 9 chains (not Metro), ~30k SKUs, nationwide | Daily upload by retailers | Low once granted; a weekly import + mapping SKUs to generic ingredients | Free. Permission needed (they may refuse or require retailer consent). Ask also whether the July 2025 consolidated Law 21/1996 lets them share. |
| **2** | **Hand-made reference basket**: a person checks ~150-250 generic items weekly, mainly on shelves in store and from own receipts (websites/leaflets only for occasional spot checks of a few items, and only on sites whose terms do not forbid it: Lidl and Kaufland yes; **not auchan.ro**, whose terms say "Cumpărătorul nu poate copia, transfera și/sau utiliza Conținutul în nicio situație, fără acordul prealabil al Auchan România" [primary], and not Carrefour, Mega Image or Profi, whose excerpted terms forbid reproduction), and records own numbers; cross-checked monthly against **INS average prices** (with "Sursa: INS") | The chains Daniel actually visits (realistically 2-4 per week, rotating), all food types | Weekly (manual), INS monthly | ~1-2 h/week for one person; no code that crawls | Free. No permission needed if it stays manual, generic and based on in-store observation (a single price is a fact, not copyrightable; in-store observation is not use of a website). Do not turn it into a weekly copy of one retailer's online catalogue: that is where terms (section 2) and Art. 7(5) start to bite. No bot, no bulk copying. |
| **3** | **User's own prices**: "I paid X" edit field plus on-device receipt reading | Whatever the user buys, exactly their shops | Real time for them | Medium (OCR on device) | Free. GDPR care; on-device only. |
| **4** | **Direct permission from a retailer**: Lidl first (one national price list of the whole permanent range, published as a PDF every weekday [primary]), then Kaufland/Carrefour | Lidl: ~2,550 permanent-range products, same price nationwide; others one chain each | Weekdays (Lidl) | Low once granted: one file a week maps to the basket | Free or refused. Expect "no" or a commercial deal for a non-partner; worth one email. Until Lidl says yes, a person may open the PDF to spot-check a few items, but importing it weekly is the systematic copying that needs consent. |
| **5** | **Open Prices**: read RO prices (ODbL), and optionally let Daniel contribute his own receipts | 94 RON prices in total (2026-12-16 [primary]) | Crowd-dependent | Low | Free; ODbL attribution; share-alike only if Nouri publishes a derived DB. Mostly useful as a place to give data, not to take it. |
| — | INS CPI / Eurostat HICP to *index* basket prices between checks | National, by food group | Monthly | Low | Free with citation. Supporting tool, not a source of prices. |
| **Do not** | Scrape retailer sites/apps/leaflets, call the Monitor's undocumented backend (XML web service per gov2-ro README) in bulk, copy comparison apps' data | — | — | — | Breaches terms (Carrefour, Mega Image, Profi, Lidl excerpts) and likely the EU database right (Art. 7(1), 7(5)). |

**Practical plan:** start option 2 now (it is enough for decision 0002's estimates), add option 3 in the app, ~~send the option 1 request, and swap in Monitor data if CC agrees~~ *(superseded 2026-12-16 by Daniel's override, 0006: no request is sent; the weekly baseline is collected politely from the monitor)*. Show every price as an **estimate** with a date and source ("estimare, prețuri verificate manual 2026-12-14; INS"), never as a retailer's offer.

### Draft permission request (to Consiliul Concurenței; send from Daniel's own address)

*Not to be sent: Daniel decided against it (0006 "Prices: Daniel's override", repeated 2026-12-16). Kept only for a possible future publication.*

> Subiect: Cerere de acord privind reutilizarea datelor din Monitorul Prețurilor
>
> Bună ziua,
>
> Dezvolt, cu titlu personal și necomercial, o aplicație privată de nutriție („Nouri”) care estimează costul rețetelor și al planurilor de masă pentru utilizatori din România. Aș dori să folosesc prețurile publicate în Monitorul Prețurilor (monitorulpreturilor.info) ca bază de calcul pentru aceste estimări, actualizată o dată pe săptămână.
>
> Vă rog să-mi comunicați:
> 1. dacă datele din Monitorul Prețurilor pot fi reutilizate în acest scop și în ce condiții (licență, mențiunea sursei, restricții);
> 2. dacă există un set de date descărcabil sau o interfață (API) pe care o pot folosi, sau dacă preferați un alt mod de acces (de ex. un extras săptămânal);
> 3. dacă este necesar și acordul rețelelor comerciale care furnizează prețurile.
>
> Nu voi colecta automat date de pe site fără acordul dumneavoastră, nu voi republica baza de date, iar sursa va fi menționată în aplicație („Sursa: Consiliul Concurenței – Monitorul Prețurilor”, cu data).
>
> Vă mulțumesc,
> [Nume], [e-mail]

Facts behind the CC draft did not change on 2026-12-16: the Monitor's terms, reuse statement and API docs still could not be opened, so the three questions stay as they are.

The same text, adapted, can go to a retailer's press/legal contact (Lidl România first; the website names LIDL DISCOUNT SRL as operator and info@lidl.ro as contact [primary]). For Lidl, replace the second paragraph with: „Aș dori să folosesc lista de prețuri pentru sortimentul permanent pe care o publicați zilnic pe lidl.ro (pagina „Prețurile la zi”, fișierul preturiZilniceLidl.pdf) ca bază de calcul pentru aceste estimări, descărcată o singură dată pe săptămână.” and the first question with: „1. dacă pot reutiliza această listă în acest scop și în ce condiții (mențiunea sursei, restricții);”. Keep questions 2 (a feed or file format you prefer) and the closing promise (no automated collection without consent, no republishing, source shown).

---

## 6. To check before relying on this note (hosts were blocked here)

1. monitorulpreturilor.info: footer terms, "despre", robots.txt, current chain list, update frequency. **Still open** (TLS chain incomplete, 2026-12-16).
2. legislatie.just.ro: current Art. 4(5)-(6) of Law 21/1996 and the fine; Law 179/2022 (open data) exceptions for third-party data. **Still open** (connection reset); Directive 2019/1024 Art. 1(2)(c) also still open (EUR-Lex bot challenge).
3. Each chain's site terms and robots.txt: ~~kaufland.ro, lidl.ro, auchan.ro~~ done 2026-12-16 (robots read; Auchan terms quoted; Lidl and Kaufland have no website terms page). **Still open:** carrefour.ro (host not allowed), mega-image.ro (403), profi.ro, penny.ro, selgros.ro, metro.ro (not in scope of this check), Lidl Plus T&C text (image viewer).
4. ~~Whether Lidl still publishes the full permanent range with prices online.~~ Yes, a PDF every weekday (section 2).
5. INS TEMPO-Online terms; data.gov.ro search for price datasets. **Still open** (connection reset).
6. ~~Open Prices: count of Romanian prices.~~ 94 RON prices (section 4.1). Count of Romanian locations not queried.
7. ~~GitHub `gov2-ro/monitorulpreturilor`: does it state any permission from CC?~~ Checked 2026-12-16: no permission stated, no licence visible (section 1.1).

## Sources (all accessed 2026-12-16 via search excerpts)
- CC releases: https://www.consiliulconcurentei.ro/comunicate/consiliul-concurentei-lanseaza-monitorul-preturilor-produselor-alimentare/ ; https://www.consiliulconcurentei.ro/comunicate/consiliul-concurentei-aplicatia-monitorul-preturilor-a-fost-imbunatatita/ ; https://www.consiliulconcurentei.ro/comunicate/consiliul-concurentei-lanseaza-monitorul-preturilor/
- Law 21/1996: https://legislatie.just.ro/Public/DetaliiDocument/189710 ; https://www.consiliulconcurentei.ro/wp-content/uploads/2025/07/Legea-concurentei-nr.-21-din-1996_iulie-2025.pdf ; Universul Juridic notes on OUG 39/2017 and OUG 25/2019 (links above); zf.ro on fines.
- Press on the Monitor: revistaprogresiv.ro (several), bursa.ro, economica.net, romania-insider.com/food-price-monitor-launch, juridice.ro (July 2026, fuel), infocons.ro (money.ro 2026 ranking).
- OGL-ROU: https://static.anaf.ro/static/copyright/OGLROU10_14032016.pdf
- INS: insse.ro price bulletins and methodology PDFs (links above); https://insse.ro/cms/en/content/re-use-ess-statistics
- Retailers: Carrefour, Mega Image, Profi, Via Profi, abcmarket, Lidl, Kaufland BIT Benefit, Auchan links in section 2; Lidl national pricing: profit.ro and romania-insider.com/lidl-prices-romania.
- Comparison apps: links in section 3; apify.com/openrows/romania-fuel-prices; github.com/gov2-ro/monitorulpreturilor.
- Open Prices: links in 4.1.
- EU database right: Directive 96/9/EC Arts. 7, 8, 10 (see ../recipes/README.md section 4).

---

## Verification (adversarial review, 2026-12-16)

**Method.** Every URL, law text, terms page and robots.txt cited above was re-tried. Network access in this review session was again blocked for monitorulpreturilor.info, consiliulconcurentei.ro, legislatie.just.ro, universuljuridic.ro, data.gov.ro, insse.ro, carrefour.ro, lidl.ro, prices.openfoodfacts.org, wiki.openfoodfacts.org, openfoodfacts.github.io and legislation.gov.uk; EUR-Lex returned a bot challenge (HTTP 202, empty body). **No robots.txt, no retailer terms page and no law text could be opened in full in either session.** Checks were done with search-engine excerpts (re-run independently) and the pages that were reachable (GitHub, Hugging Face). Nothing was scraped; no personal data was sent anywhere.

**Confirmed (by independent re-search or direct read):**
- Monitor launch 15 Oct 2019, ~30,000 products, ~1,700 stores; 2016 Bucharest-Ilfov pilot with 128 products (g4media.ro, bursa.ro, economica.net, romania-insider.com) [press].
- Data loaded daily, nationally, by partner companies (2020 update coverage; financialintelligence.ro, gandul.ro) [press summary of the CC release].
- OUG 25/2019 wording of Law 21/1996 Art. 4 ("Întreprinderile transmit la cererea Consiliului Concurenţei preţurile de vânzare a produselor comercializate de acestea …"): the phrase is found in the CC's own July 2025 consolidated PDF and in Universul Juridic. The paragraph number is shown as both (5) and (6) in sources, as the note already says. The obligation is "at the Council's request", not an open-data duty.
- zf.ro: fines of 20,000-50,000 lei (2017 version).
- Law 179/2022 title and that it transposes Directive (EU) 2019/1024.
- Lidl single national price and daily 9:00 list (Profit.ro 2015; 2016 clarification).
- Open Prices dataset on Hugging Face shows licence "odbl"; the code repo is AGPL-3.0.
- gov2-ro/monitorulpreturilor: read directly on GitHub (see 1.1).

**Corrected in place:**
1. Monitor backend: "JSON web service" changed to "backend web service"; the gov2-ro README documents **XML** endpoints (`/pmonsvc/Retail`, `/Gas`) with no authentication. It states no CC permission and shows no licence.
2. Carrefour quote: the exact phrase was matched only in the Carrefour **app** terms PDF (2020), not on the website page cited. Now attributed with that caveat.
3. Art. 7(5) paraphrase: added the Directive's condition (conflict with normal exploitation / unreasonable prejudice). Added *Ryanair* C-30/14: terms can bind even where the database right does not apply [from memory].
4. **Recommendation 2 was overstated** ("no permission needed" for weekly checks of 150-250 items on public pages). Doing this every week on one retailer's website is close to what the quoted terms forbid and may become Art. 7(5) extraction. The option now rests on **in-store shelf observation and own receipts**, with websites only for spot checks. Coverage was made realistic (2-4 chains a week, rotating), not "all chains".
5. INS: the quoted permission names "articole, studii, cărţi", not apps. Fine while Nouri is private; ask INS before any distribution.
6. Auchan timing contradiction flagged (it is in the launch list and in the April 2020 list). Maguay/GS1 developer discrepancy noted.
7. The Raft row (revistaprogresiv article) could not be found again: now marked UNVERIFIED.

**Still unverified / TO CHECK (unchanged):** all robots.txt files; the full Mega Image, Profi, Via Profi, abcmarket, Lidl campaign, Kaufland BIT Benefit texts (the Profi re-search returned nothing from profi.ro); Monitor terms and current chain list; current Art. 4 text and fine on legislatie.just.ro; Directive 2019/1024 Art. 1(2)(c) exact wording; Open Prices Romanian coverage; the PromoAzi, CrowdPrice, ePretz, Preturi.ro and Pretzi quotes (not re-checked one by one; they are descriptive only and do not drive any recommendation).

**Are the recommended options within terms and law?** Option 1 (ask CC), option 3 (user's own prices/receipts, on-device, minimised), option 4 (Open Prices under ODbL) and option 5 (ask a retailer) need no unlawful act. Option 2 is within terms and law **as corrected** (in-store and own receipts, not a weekly copy of a website). The "do not" list is right, including the Monitor backend: an endpoint that needs no authentication is still not a licence.

**Verdict: sound-after-fixes.** The structure and ranking hold, and the legal reasoning matches the verified notes in ../recipes/README.md section 4. But the evidence base is still search excerpts only. Before relying on any specific quote, open the pages in section 6 from a network that allows them.

---

## Primary check (2026-12-16)

**Method.** Each [excerpt], [UNVERIFIED] and [TO CHECK] item was retried against its primary page, using ordinary single page loads with curl (TLS verification on). One API count query was sent to Open Prices. Nothing was crawled, no data endpoint was called in bulk and no personal data was sent. The one Lidl price PDF that was opened was read once and then deleted. Hosts that failed were retried once after 30 s.

**Could not be opened (status unchanged):**

| Host | What happened | Items that stay [excerpt]/[TO CHECK] |
|---|---|---|
| monitorulpreturilor.info | TLS error "unable to get local issuer certificate": the server sends only its leaf certificate (`*.monitorulpreturilor.info`, issuer "Sectigo Public Server Authentication CA DV R36") without the intermediate. The intermediate is served from crt.sectigo.com, which this network does not allow. Verification was not turned off. | Monitor terms, "despre", legal notice, reuse statement, API docs, robots.txt, chain list, update rhythm |
| www.consiliulconcurentei.ro | Connection reset by peer (twice) | CC press releases, July 2025 consolidated Law 21/1996 PDF |
| legislatie.just.ro | Empty reply / connection reset (twice) | **Current text of Law 21/1996 Art. 4** and the fine; Law 179/2022 |
| data.gov.ro | Connection reset (twice) | Food-price datasets, OGL-ROU wording |
| insse.ro | Connection reset (twice) | INS reuse terms, TEMPO-Online terms, average-price and CPI tables that could index the basket |
| eur-lex.europa.eu | HTTP 202 bot challenge with an empty body (twice) | Directive 2019/1024 Art. 1(2)(c) |
| www.mega-image.ro | HTTP 403 "Access Denied" (Akamai) for both robots.txt and /termeni-si-conditii | Mega Image terms and robots |
| www.carrefour.ro | HTTP 301 to `https://carrefour.ro/`, a host this network does not allow | Carrefour website and app terms, robots |

These hosts look like they block foreign or datacenter IP addresses. A browser from a Romanian connection (Daniel's) will very likely open them. The section 6 list still applies to them.

**Opened and quoted verbatim [primary]:**

- **Lidl robots.txt** (https://www.lidl.ro/robots.txt), in full: `User-agent: *` / `Disallow: /q/search?id=*` / `Disallow: /cc.js*` / `Disallow: /1*` … `Disallow: /9*` / `Disallow: /cdn/assets/cwv/` / `Sitemap: https://www.lidl.ro/static/sitemap.xml`. The price page and the PDF path (`/explore/assets/webPriceData/…`) are not disallowed. It has no lines on reuse; robots.txt is etiquette, not a licence.
- **Lidl website terms:** none. The footer and the "Informații" menu have no terms-of-use page. "Informații companie pentru website-ul Lidl" (https://www.lidl.ro/c/informatii-informatii-companie-pentru-website-ul-lidl/s10058424) only says: "Operatorul tehnic al website-ului www.lidl.ro , responsabil pentru promovarea ofertelor din magazine, […]: LIDL DISCOUNT SRL […] Contact: Tel: 0800896622 info@lidl.ro". The Lidl Plus T&C (https://www.lidl.ro/ro/cataloage/lidl-plus-termeni-si-conditii) opens in a leaflet viewer as images, so it could not be read as text.
- **Lidl national price list:** still published. Quotes in section 2. File: https://www.lidl.ro/explore/assets/webPriceData/ro/preturiZilniceLidl.pdf (PDF metadata title "EPEL_16.12.xlsb", created 2026-12-15 19:44 UTC). It has about 2,550 product lines in categories such as Bauturi, Dulciuri si snackuri, Legume si Fructe, Mezeluri, Conserve, Paine si patiserie, Lactate, Carne si peste, Congelate, Branzeturi. There is no licence or reuse notice in the file.
- **Kaufland robots.txt** (https://www.kaufland.ro/robots.txt), in full: `User-agent: *` / `Disallow: /etc.clientlibs/` / `Allow: /etc.clientlibs/kaufland` / `Disallow: /*.shoppinglist_share*` / `Disallow: /*.klstorefinder*` / `Disallow: /*.storefinder_*` / `Disallow: /*.klonboarding*` / `Disallow: /*.mainnavigation*` / `Disallow: /*.marketplacemainnavigation*` / `Disallow: /*.priornoticestoreopening*` / `Disallow: /*.welcomemessage*` / `Disallow: /*.recipecollectioncluster*` / `Disallow: /*.calendar-overlay*` / `Disallow: /*.teasers.*` / `Sitemap: https://www.kaufland.ro/.sitemap.xml`. It has no lines on reuse.
- **Kaufland website terms:** none found on kaufland.ro (footer and sitemap.html). Offers are per selected store (quote in section 2).
- **Auchan robots.txt** (https://www.auchan.ro/robots.txt), lines on automated access: "# Blocaje standard pentru to?i ceilal?i / User-agent: * / Disallow: /account/ … /checkout/ /busca/ … /no-cache/"; "# Blocare URL-uri cu parametri non-SEO / Disallow: /*?map= … /*?query= …"; "# Blocheaza boti cunoscu?i de scraping / User-agent: 008 / … / User-agent: HTTrack / … / User-agent: EmailCollector / User-agent: penthesilea / Disallow: /". So Auchan explicitly names and blocks known scraping bots. Generic crawlers may read category pages but not search, query or map URLs.
- **Auchan terms:** see section 2 (intellectual property and content clause, quoted verbatim). This clause forbids copying, publishing, using or putting any content outside the site without Auchan's express written consent.
- **Open Prices:** 94 RON prices (section 4.1). (Review: the same single count query timed out twice from the review session, so this figure rests on the first primary check only.) The licence wording still comes from the OFF wiki [excerpt]. The prices.openfoodfacts.org front page is a JavaScript app with no licence text in its HTML.

**Items not attempted:** Profi, Via Profi, abcmarket, Penny, Selgros, Metro terms and the comparison-app quotes (section 3). Their hosts were not in this session's allowed list, so their markers are unchanged.

**What changed:**
1. Lidl's single national price list is confirmed as current. It is now a weekday PDF of the whole permanent range, not the 2015 "daily at 9:00" web list. On Mondays it updates after 12:00.
2. Open Prices has only 94 RON prices, so it moves from rank 4 to rank 5. Asking Lidl moves from rank 5 to rank 4.
3. Auchan's reuse ban is now verbatim. Lidl and Kaufland have no website terms. The conclusion does not change: their data may still be protected by copyright and the database right, so ask first. (Correction in review: whether a retailer's list of its *own* prices meets the Art. 7(1) "substantial investment" test is uncertain, because investment in creating data does not count, CJEU *British Horseracing Board*, C-203/02 [from memory]. Asking first is the safe course either way.)
4. Nothing new was learned about the Monitor or Law 21/1996, so the CC draft in section 5 is unchanged. A Lidl variant was added.

**Final ranking:** (1) ask the Competition Council for permission to reuse the Monitor data; (2) a hand-made weekly reference basket from in-store prices and Daniel's own receipts, checked against INS averages; (3) user-entered prices and on-device receipt reading; (4) written permission from Lidl for its daily national PDF, then other chains; (5) Open Prices (mainly to contribute to). Do not: scrape retailer sites, apps or leaflets, or call the Monitor backend in bulk.

---

## Review (independent re-check of the primary check, 2026-12-16)

**Method.** Each page cited in "Primary check" was re-opened once with curl (TLS verification on): the robots.txt of Lidl, Kaufland and Auchan; lidl.ro "Prețurile la zi", "Informații companie", Lidl Plus legal menu and the Lidl Plus T&C viewer; kaufland.ro home page and sitemap.html; auchan.ro/termeni-si-conditii. The Lidl price PDF was downloaded once, checked and deleted. One Open Prices count query was attempted (timed out, retried once after 30 s). Blocked hosts were each tried once and retried once after 30 s. No crawling, no bulk calls, no personal data sent.

**Confirmed word for word:** all three robots.txt files (Lidl, Kaufland in full; Auchan lines quoted); the Lidl operator text ("Operatorul tehnic al website-ului www.lidl.ro , responsabil pentru promovarea ofertelor din magazine, […]: LIDL DISCOUNT SRL […] Contact: Tel: 0800896622 info@lidl.ro"); the Lidl "Prețurile la zi" text; the Auchan IP clause and the Auchan delivery and app-price quotes; Kaufland's per-store sentence. No website terms page on lidl.ro or kaufland.ro (only the Kaufland Card XTRA terms); the Lidl Plus T&C page is still an image viewer with no text. Lidl PDF: title "EPEL_16.12.xlsb", created 2026-12-15 19:44 UTC, 34 pages, columns "Denumire comerciala / Gramaj / Categorie / Pret vanzare", 2,553 price lines, the ten categories listed, no licence or reuse wording. Blocked hosts behave as described (monitorulpreturilor.info: TLS issuer error; consiliulconcurentei.ro, data.gov.ro, insse.ro: connection reset; legislatie.just.ro: this time an HTTP/2 protocol error; EUR-Lex: HTTP 202 empty; mega-image.ro: 403; carrefour.ro: not allowed by this network).

**Fixed in place:**
1. Lidl quote: the first sentence is a page heading without a full stop; now quoted as a heading.
2. Kaufland per-store quote: source page added (it is on the home page, not on the offers pages).
3. **Option 2 (and 4.3, section 0) went beyond Auchan's terms.** Auchan's clause also says "Cumpărătorul nu poate copia, transfera și/sau utiliza Conținutul în nicio situație, fără acordul prealabil al Auchan România". Website spot checks are now limited to sites without such terms (Lidl, Kaufland); auchan.ro, and Carrefour, Mega Image and Profi on their excerpted terms, are excluded. In-store shelf prices at Auchan are unaffected.
4. "Their data is still protected by … the database right" was stated as certain; now "may", with the *British Horseracing Board* caveat [from memory]. The recommendation (ask first) does not change.
5. Open Prices count (94 RON prices) could not be reproduced (API timed out twice); marked as resting on the first check.

**Do the options stay within the quoted terms and Directive 96/9/EC Art. 7-8?** (Art. 7(1): the maker may prevent extraction or re-utilisation of a substantial part; Art. 7(5): repeated and systematic extraction of insubstantial parts is barred where it conflicts with normal exploitation or unreasonably prejudices the maker; Art. 8(1): a lawful user may extract insubstantial parts for any purpose. EUR-Lex still unreadable here, so this wording is from memory.)
- (1) Ask CC: a request, no extraction. Within.
- (2) Manual basket: in-store observation and own receipts are not use of any website or database. Website spot checks of a few items on Lidl and Kaufland are insubstantial extraction by a lawful user (Art. 8(1)), not repeated and systematic as long as they stay occasional and do not rebuild a chain's catalogue (Art. 7(5)). Within **as corrected** (no spot checks on auchan.ro or the other sites whose terms forbid copying).
- (3) User's own prices and receipts on device: the user's own data, no retailer database used. Within (GDPR minimisation noted in 4.2).
- (4) Ask Lidl: within; opening the PDF to read a few items is Art. 8(1) use; a weekly full import is correctly left until Lidl consents.
- (5) Open Prices under ODbL: within, with attribution; share-alike only on a public derived database.
- "Do not" list (scraping, bulk use of the Monitor backend, copying comparison apps): correct.

**Verdict: sound-after-fixes.** The quotes that could be opened are accurate (one punctuation fix, one missing source URL). One real gap was found and fixed: the spot-check allowance in option 2 did not respect Auchan's verbatim terms. The ranking stands. Monitor, CC, Law 21/1996, INS, data.gov.ro, Mega Image, Carrefour and EUR-Lex items remain unverified and still need a check from a Romanian connection (section 6).

## Daniel's direction (2026-12-16)

Daniel: if the Competition Council's Monitorul Prețurilor data can be used, no single shop's data is needed, because the monitor already covers the big chains. So:
- **The Competition Council is the one source to pursue.** Its data still lets the app compare chains (Lidl, Kaufland, Auchan and others), because the monitor records each chain's prices.
- Individual shops (the Lidl daily PDF, and the other chains) are only a fallback, used if the Council says no or does not answer.
- ~~Next step: send the Council permission email (section 5).~~ Superseded the same day by Daniel's override (decision 0006, "Prices: Daniel's override"): no email; Nouri collects a polite weekly baseline from the monitor (weekly, rate-limited, robots.txt honoured, private store, dated and sourced, stops on objection). The draft in section 5 is kept only for a possible future publication.

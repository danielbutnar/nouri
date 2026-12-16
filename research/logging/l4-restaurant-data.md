# L4. Restaurant dish data in Romania: what the law makes restaurants publish, what is published, and how Nouri can use it within terms and law

Date: 2026-12-16. Question (Daniel): when someone logs "am mâncat ciorbă de burtă" at a restaurant, how does Nouri know the dish's composition, portion and nutrition? Could Nouri learn from Romanian restaurants' online menus (names, grams, nutrition)?

Related notes, not repeated here: [l1-portion-size.md](l1-portion-size.md) (portion error, bowl photos, ranges), [l2-mixed-dishes-variants.md](l2-mixed-dishes-variants.md) (dish + variant + setting model; "restaurant" facet; US data that restaurant meals run ~19% above database values, SD 271 kcal). EU database-law basics are in [../recipes/README.md](../recipes/README.md) section 4.

**Hard rule kept.** Nothing was scraped. Only search-engine results were read. **Caveat on sources:** in this session, direct page fetches were blocked (infocons.ro, legislatie.just.ro, avocatnet.ro failed; the proxy rules say not to probe other hosts). So almost every quote below is a **search-engine excerpt** of the page cited, not a page I opened. Marked **[excerpt]**. Things I could not confirm at all are marked **[unverified]**. Legal text quoted from memory is marked **[memory, check EUR-Lex]**. This is research, not legal advice.

Design constraint to remember: Nouri shows **no calories or macro grams** to users (research/design/02-logging-numbers-feedback.md, Z1). Restaurant nutrition data is for the engine's internal estimates (food groups, salt, protein, fibre), not for display.

---

## Summary

1. **Romania already makes every restaurant publish the data Daniel wants.** ANPC **Order 201/2022** (Monitorul Oficial nr. 926, 21.09.2022; applies since **15 March 2023**) requires every public-catering menu (restaurants, canteens, fast food, cafés, and online ordering) to show for each dish the **net quantity (gramaj)**, the **ingredients over 20 g with their quantity**, **additives**, **allergens**, and a **nutrition declaration** (energy, fat, saturates, carbohydrate, sugars, protein, salt), computed under Reg. 1169/2011. This is much more than EU law requires (EU only requires allergens for non-prepacked food). **[excerpt; official text not opened]**
2. **So the data exists on the menu in front of the user.** The best source for "what did I eat at this restaurant" is that restaurant's own legally required menu, read by the user. A photo of the menu line (or the menu page the user opens) gives Nouri the gramaj, the main ingredients and the nutrition declaration for that exact dish.
3. **Reliability: gramaj moderate, nutrition values rough.** ANPC regularly finds portions below the menu weight (e.g. 60–70 g served vs 100 g in the recipe book; dishes up to 200 g off). Nutrition values are usually **calculated** by menu software from generic tables, not measured. They are about as good as Nouri's own recipe calculation, and tell us what that restaurant's version contains.
4. **Delivery platforms forbid automated collection.** Bolt Food (Romania) forbids "any form (manual or automated) of data scraping, data mining, data extraction". Wolt (which absorbed Tazz in 2025) forbids robots, spiders and "systematic retrieval" in every country version found. Glovo (which absorbed foodpanda in 2022) forbids copying and reusing app content "for public or commercial purposes". **Nouri must not take data from these platforms**, not even by hand into a dataset.
5. **Law:** menus are facts; a single dish's gramaj or kcal is an insubstantial part of any database. Taking whole menus or chain tables in bulk, or repeatedly, can infringe the database right where one exists. Where none exists, site terms still bind (CJEU *Ryanair*, C-30/14). The EU TDM exception (Art. 4, Directive 2019/790) does not override a site's reservation or terms, and Art. 3 is only for research bodies. GDPR does not cover menus, but it does cover the user's own log ("I was at X at 13:00"), so lookups must not leak it.
6. **Recommended combination:** (f) our own Romanian dish library with variants and **restaurant portion priors**, as the always-available base; (c) **menu photo** (or user-shared menu page) to replace the prior with that restaurant's own gramaj and values when the user wants precision; (a) **chain nutrition tables** for the handful of big chains, used item by item with a link, and (d) asking those chains for permission before storing a whole table; (e) a small, hand-collected sample of gramaje from restaurants' **own** websites (never platforms) to set the portion range per dish. Skip platform data entirely.

---

## 1. What Romanian law requires restaurants to show

### 1.1 Net quantity (gramaj), ingredients, nutrition: ANPC Order 201/2022

- **Instrument.** *Ordinul ANPC nr. 201 din 19 aprilie 2022 privind furnizarea de informații la comercializarea produselor finite/mâncărurilor furnizate de unitățile de restaurație colectivă*. Published in **Monitorul Oficial nr. 926 of 21.09.2022** [excerpt: infocons.ro guide; startupcafe.ro]. Due to start 20.12.2022, postponed after HoReCa consultations, **applies from 15.03.2023** [excerpt: economica.net, alba24.ro, digi24.ro "Începând de azi, meniurile restaurantelor trebuie să conţină detalii despre ingrediente, valori nutriționale şi E-uri"]. Order text: https://infocons.ro/wp-content/uploads/2023/05/ORDIN-nr.-201-din-19-aprilie-2022.pdf (**blocked here, not opened**).
- **Who.** "Restaurante (clasice, specializate, cantine-restaurant, cu autoservire etc.)", braserii, pizzerii, berării, baruri, cafenele; the list is illustrative [excerpt: InfoCons guide]. It covers units "atât cele care servesc mâncarea fizic, cât și cele care o comercializează online" [excerpt: valori-nutritionale.ro / magicmenu.ro explainers].
- **Gramaj.** ANPC guide (as quoted by InfoCons): "În meniu vor fi prezentate in mod obligatoriu, urmatoarele informații: a. Denumirea produsului urmata de cantitatea neta și prețul aferent" [excerpt]. So **net quantity per portion is mandatory** on Romanian menus. (Gramaj on menus was customary before 2022; I did not find the older legal basis. [unverified])
- **Ingredients.** "tipul și cantitatea ingredientelor compuse care depășesc 20 g" [excerpt: nutrimeniu.ro, smartmeniu.ro]. Frozen ingredients must be marked; additives (E-numbers) listed [excerpt: calo.ro summary].
- **Nutrition declaration.** Energy in kJ and kcal, fat, saturated fat, carbohydrate, sugars, protein, salt; calculated by Reg. 1169/2011 rules with the Annex XIV conversion factors [excerpt: InfoCons "Începând cu 15 martie 2023 restaurantele trebuie să afișeze ingredientele, declarația nutrițională și aditivii"]. **Per portion or per 100 g: sources disagree** (vendors show both; KFC and Spartan publish per 100 g plus the gramaj) [unverified which the order requires].
- **When and where.** Information must be "disponibile la locul de vânzare sau înainte de finalizarea comenzii online"; menus, digital displays and **QR codes** are allowed [excerpt]. "Nu necesită ștampilă de nutriționist" [excerpt: vendor explainers].
- **Status.** No court annulment or suspension found (a different ANPC pork order was suspended by the Bucharest Court of Appeal) [excerpt; absence not proven].
- **Industry objections** (FIHR, Nov 2022): what if a supplier changes an ingredient, buffets, and sanctions if lab results differ from the displayed values [excerpt: puterea.ro "Observatii-FIHR.pdf"]. These are exactly the reasons the values are approximate.

### 1.2 Allergens for non-prepacked food

- **EU.** Reg. (EU) 1169/2011 Art. 44(1): "Where foods are offered for sale to the final consumer or to mass caterers without prepackaging ... (a) the provision of the particulars specified in point (c) of Article 9(1) is mandatory; (b) the provision of other particulars referred to in Articles 9 and 10 is not mandatory unless Member States adopt national measures requiring the provision of some or all of those particulars or elements of those particulars." Art. 9(1)(c) = "any ingredient or processing aid listed in Annex II [the 14 allergens] ...". Art. 44(2): Member States may set the means of presentation. [memory, check EUR-Lex; the opening words are confirmed by the legislation.gov.uk excerpt https://www.legislation.gov.uk/eur/2011/1169/article/44, which shows UK-amended text]. Art. 14 (distance selling): the mandatory particulars must be available **before the purchase** is concluded [memory, check EUR-Lex]. This is why delivery apps show allergens.
- **Romania.** ANPC **Order 163/2021** "pentru furnizarea de informaţii privind prezenţa unor substanţe sau produse care pot cauza alergii sau intoleranţă la produsele alimentare neambalate" (03.06.2021): information "disponibile și accesibile direct la locul de desfacere/oferire ... sau, în cazul comercializării la distanță, înaintea achiziționării acestora" [excerpt: digi24.ro, financialintelligence.ro, alba24.ro]. Order 201/2022 then extends this into the full menu duty for catering. HG 106/2002 is the general labelling framework [excerpt].
- **Nutrition under EU law alone** is voluntary for non-prepacked food (Art. 30(5) allows a reduced declaration) [memory, check EUR-Lex]. Romania's Order 201/2022 is the national measure that makes it mandatory for catering, which is unusual in the EU.

### 1.3 How reliable are menu gramaje and values as data?

| Field | Reliability | Evidence |
|---|---|---|
| **Gramaj (net quantity)** | **Moderate.** It is a legal promise checked by ANPC, but portions often come in light. Also unclear what it covers (soup in ml or g; with or without bread, smântână, garnish). | ANPC found a hospital canteen serving "65, 60, 70, 65 and 63 grams" vs 100 g in the recipe book; Arcade Cafe dishes up to "200 grams" off; airport restaurants "cheating customers on portions"; in 2024 ANPC said it would check "that the weights indicated on menus are respected" [excerpt: newsweek.ro, gandul.ro, playtech.ro]. 2026 national campaign: 788 fines, ~4 M lei [excerpt]. |
| **Ingredients > 20 g** | **Good for composition** (what is in it, rough amounts). | Mandatory; restaurants copy from their technical sheets (fișe tehnice). |
| **Nutrition values** | **Rough (computed, not measured).** Usually made by menu software (calo.ro, nutrimeniu, QRCal, declaratie-nutritionala.ro) from generic tables and the recipe sheet. Errors in cooking losses, oil absorption and salt are typical. | FIHR's lab-difference objection [excerpt]. US measurements: restaurant meals have a large within-meal SD and exceed database values (see l2 F5). EU label tolerances (e.g. ±20% for many nutrients) apply to prepacked labels; how ANPC applies them to menus is [unverified]. |

**Practical rule:** treat a menu's gramaj as the **centre** of Nouri's portion range for that dish at that restaurant, shifted slightly down (served portions tend to come in under it, per ANPC findings) and kept wide; treat menu nutrition per 100 g as a **better recipe guess** than our generic one for that restaurant, but not as truth. **[C: design choice]**

---

## 2. What is actually published

Order 201/2022 means, in principle, **every** Romanian restaurant has per-dish gramaj and nutrition somewhere (menu, QR page, PDF, or the delivery listing). In practice compliance is uneven: I found no ANPC or InfoCons compliance figure **[unverified]**. Restaurants that host sites on Metro's dish.co builder have many "Valori-Nutritionale.pdf" files [excerpt: cdn.website.dish.co search results], which suggests many independents publish a PDF.

| Who | What, form | Coverage | Source |
|---|---|---|---|
| **KFC România** | Official PDF "Nutritionale si alergeni KFC": ingredients, allergens, **gramaje**, "DECLARATIE NUTRITIONALA exprimata per 100 g produs"; "MENIU KFC Editia 1, Revizia 22_16.11.2023"; also kfc.ro/informatii-produse | Whole menu (item count [unverified]) | https://www.kfc.ro/documente/Nutritionale%20si%20alergeni%20KFC.pdf [excerpt] |
| **McDonald's România** | Delivery listings point to mcdonalds.ro/alergeni "for weights, ingredients, allergens and nutrition"; e.g. Big Mac "204G" | Whole menu [unverified contents] | https://www.mcdonalds.ro/alergeni [not opened] |
| **Spartan** (Greek fast casual, Romanian chain) | "Lista Gramaje si Ingrediente", "VALABIL DIN 01 IULIE 2024", ingredients, allergens, "Declaraţie nutriţională exprimată în 100 g / produs" | Whole menu | https://spartan.ro/wp-content/uploads/2024/12/Lista-Gramaje-si-Ingrediente-24.05.2023.pdf [excerpt] |
| **Starbucks România** | Beverage PDFs per size (Short–Venti): kJ, kcal, fat, saturates, carbs, sugars, fibre, protein, salt, caffeine; latest "Alergeni_TotBeverage_plus_Spring2026" | Drinks; food PDF not found | https://www.starbucks.ro/sites/starbucks-ro-pwa/files/2026-03/Alergeni_TotBeverage_plus_Spring2026.pdf [excerpt] |
| **Rompetrol (Hello shops)** | "valori_nutritionale_jan_2026" PDF | Shop food/coffee | https://www.rompetrol.ro/upload/files/valori_nutritionale_jan_2026_1376.pdf [excerpt] |
| **Trattoria Il Calcio** (Romanian chain) | Web page + PDF, values per 100 g, allergens | Salads, starters at least | https://trattoriailcalcio.com/valori-nutritionale/ ; https://ilcalcio.ro/wp-content/uploads/2023/04/Valori_Nutritionale.pdf [excerpt] |
| **Salad Box** | Glovo listing shows a "Valori nutritionale - Alergeni" section | [unverified] | glovoapp.com listing [excerpt]. Own site not found. |
| **Burger King RO** | Only InfoCons' kids'-menu analysis and Glovo allergen text found | [unverified] | infocons.ro [excerpt] |
| Subway RO, Pizza Hut RO, Taco Bell RO, City Grill, 5 to go, Noodle Pack, Mesopotamia | Nothing found in search | — | [unverified; may exist on their sites or QR menus] |
| **Canteens** (corporate, hospital, school) | Covered by Order 201/2022 ("cantine-restaurant"); they work from recipe books (rețetar) with gramaje, rarely online | Local | ANPC canteen case above [excerpt] |
| **Delivery platforms** | Glovo hosts restaurants' own allergen/gramaj PDFs (e.g. glovo-allergy-info-prod S3; old foodpanda Spartan PDF); Wolt/Bolt show item info | Very large, but **terms forbid reuse** (section 3) | [excerpt] |

**Coverage, honestly:** a handful of international chains plus a few Romanian chains publish full tables; that is perhaps a few hundred items, almost all **fast food, coffee, salads and Greek/Italian casual**. **None of the chains found covers traditional Romanian restaurant dishes** (ciorbă de burtă, sarmale, tochitură, mici). Those are on independents' menus only, so chain tables do not solve Daniel's example.

---

## 3. Terms and robots.txt of platforms and aggregators

Platform landscape: **foodpanda** left Romania (moved into Glovo, Jan–Feb 2022) [excerpt: economedia.ro, revistabiz.ro]; **Tazz** was bought by **Wolt** (closed Jan 2025) and its service moved into the Wolt app [excerpt: press.wolt.com, profit.ro]. So the platforms are **Glovo, Wolt, Bolt Food**.

| Platform | Clause (quoted) | Effect for Nouri |
|---|---|---|
| **Bolt Food** (Romania client terms, effective 05.05.2025) | Clients are prohibited from "any form (manual or automated) of data scraping, data mining, data extraction, or any automated collection of data from the Bolt Food Platform, including but not limited to the use of bots, spiders, crawlers, or any other automated means"; Romanian law governs. https://bolt.eu/en-ro/legal/tnc-clients/ [excerpt] | Forbids **even manual** extraction. No use at all, not even hand-copying gramaje into a dataset. |
| **Wolt** (country versions found: HU, DE, MK, RS; **RO version not seen**) | "any robot, spider, web crawler, extraction software, automated process and/or device to scrape, copy and/or monitor any portion of the Wolt Service is strictly forbidden" (HU); "scraping or otherwise conducting any systematic retrieval of data or other content from the Wolt Service (including content accessible without being logged into your account)" (MK); not to "collect, use, copy, or transfer any information obtained from the Wolt Service without the consent of Wolt" (RS). https://wolt.com/pages/en/hun/terms ; https://explore.wolt.com/en/mkd/terms ; https://wolt.com/pages/en/srb/terms [excerpt] | Assume the RO terms are the same template [unverified]. No systematic retrieval, even of public pages. |
| **Glovo** (RO general terms) | Glovo holds exclusive rights of "reproducere, distribuire, publicare şi transformare"; "deleting, deriving, or modifying in any way the content of the Glovo application is totally prohibited"; English version: "modifying, copying, reusing, exploiting, reproducing, publicising ... all or some of the contents included in the Glovo APP for public or commercial purposes are also prohibited". https://glovoapp.com/docs/ro/legal/terms/ ; https://docs.glovoapp.com/en/global/terms/ [excerpt]. No explicit "scraping" word found in excerpts; one third party says robots.txt allows city/store pages [excerpt: Apify listing, **not reliable**]. | Reuse in an app (even a private one that may later be published) is not clearly allowed. Treat as **no**. |
| **robots.txt** of glovoapp.com, wolt.com, bolt.eu | Not readable here (fetch blocked; search did not return them). **[unverified]** | Irrelevant to the decision: the terms already rule out collection. |
| **Aggregators** | Only MeniulZilei.info found (daily menus, ~100 restaurants, 3 cities, possibly outdated) [excerpt: App Store listing]. Terms not read [unverified]. TripAdvisor/Restaurant Guru-style sites usually forbid automated collection [unverified]. | Do not use. |

Note: commercial scrapers openly sell Glovo/Wolt/Bolt menu data (Apify, Actowiz). That shows it is technically easy; it does not make it permitted.

---

## 4. The law applied to menus

- **Facts are free.** "Ciorbă de burtă, 350 g, 2,1 g sare" is a fact. Copyright does not protect facts or a plain menu list (no originality; Law 8/1996 Art. 9 excludes ideas, procedures, "simple fapte și date" [memory; check wording]). A menu's photos and descriptive prose can be protected: never copy them.
- **Database right (Directive 96/9/EC Art. 7; Romanian Law 8/1996, chapter on "drepturile sui generis ale fabricanţilor de baze de date", Art. 122^1–122^4 in the pre-2018 numbering, renumbered in the 2018 republication, MO 489/2018 [current numbers unverified]).** Protects a maker who made "a substantial investment in either the obtaining, verification or presentation of the contents" against extraction of "the whole or of a substantial part", and against "repeated and systematic" extraction of insubstantial parts (Art. 7(1), 7(5)); a lawful user may take insubstantial parts (Art. 8(1)), and contract terms that forbid this are void (Art. 15) (see ../recipes/README.md §4).
  - A **single restaurant's menu** probably has no qualifying investment in *obtaining* data: the restaurant *creates* its dishes and figures, and creation does not count (*BHB v William Hill*, C-203/02). A **platform's catalogue** (thousands of restaurants, collected and presented) very likely does qualify. A **chain's nutrition table** is borderline (lab or software computation of its own products is closer to creation).
  - ICCJ Decision 4504/2013 applied the Romanian provision and found taking a part of a legal database "not a substantial extraction" given its size [excerpt: legeaz.net; text garbled]. 
  - **Applied:** one dish's line, looked up when a user logs it, is insubstantial. Collecting the gramaje of every dish from a platform, or the whole of a chain's table, is the risky pattern, as is re-querying the same source systematically.
- **Contract terms bind even where no database right exists.** CJEU *Ryanair v PR Aviation*, C-30/14 (15.01.2015): the Directive "does not preclude the author of the database from laying down contractual limitations on its use by third parties" where the database has no copyright or sui generis protection [excerpt: commentary; judgment not opened]. So the platform terms in section 3 apply whatever the database-right answer is.
- **TDM exceptions (Directive 2019/790, transposed by Romanian Law 69/2022, MO 321 of 01.04.2022 [excerpt]).**
  - Art. 2(2): TDM is "any automated analytical technique aimed at analysing text and data in digital form in order to generate information which includes but is not limited to patterns, trends and correlations" [excerpt].
  - Art. 3: only for **research organisations and cultural heritage institutions**, for scientific research. Nouri is neither.
  - Art. 4: anyone, including private or commercial users, may reproduce and extract (it also covers the database right, Art. 7(1) of 96/9) for TDM from **lawfully accessible** content, **"on condition that the use ... has not been expressly reserved by their rightholders in an appropriate manner, such as machine-readable means in the case of content made publicly available online"** (Art. 4(3)); copies kept only "for as long as is necessary" (Art. 4(2)) [excerpt + memory, check EUR-Lex].
  - **Does it help?** Barely. (1) Platforms' terms are an express reservation, and *Ryanair* leaves contract in force; Art. 7(1) of 2019/790 (contract override) protects Art. 3, **not** Art. 4. (2) It is an exception to copyright and database right only; it does not authorise breaking site terms or Daniel's hard rule. (3) It would at most cover automated mining of restaurants' **own** sites that publish no reservation, which is still scraping, so it is out of scope by rule.
- **GDPR.** Menu data (dish, gramaj, nutrients, price) is not personal data. Watch three things: (1) chef or owner names and reviews on aggregators can be personal data, so do not collect them; (2) **the user's log is personal data** (where and when they ate; health-related inference), so any lookup of a restaurant page must not send who/when to anyone: keep it on the device or in the user's own browser; (3) a menu photo can include people or a receipt: crop or process on device.

---

## 5. Legitimate methods compared

Scale: coverage = share of restaurant logs it can serve; accuracy = for that restaurant's dish; effort = Daniel's build + user burden.

| Method | Coverage | Accuracy | Effort | Legality / terms | Verdict |
|---|---|---|---|---|---|
| **(a) Published chain nutrition tables as facts** | Low for Daniel's goal: fast food, coffee, salads only; no traditional Romanian dishes | Good for those items (official gramaj + values, computed) | Low per chain; must refresh (menus change several times a year) | Facts; per-item use is insubstantial. Storing a whole table is borderline database right and subject to the chain site's terms [chain site terms not read]. Safer: ask (d), or keep only the items users actually log, with source link and date. | **Use, narrowly**: top 5–10 chains. |
| **(b) User-initiated, one-item lookup of the restaurant's own menu page** | Medium: independents with a website/QR menu (compliance unknown) | Good (that restaurant's gramaj and values) | Medium to build; user must find the page | One page, one dish, when the user asks, is like a person reading. **Only restaurants' own sites, never Glovo/Wolt/Bolt.** Safest form: Nouri opens the page in the user's browser and the user **shares** the text or a screenshot into Nouri, so Nouri itself fetches nothing and no log data leaves the phone. Do not keep the page; keep only the one dish's facts in the user's own log. | **Use**, as share-to-Nouri, not as a fetcher. |
| **(c) User photographs the menu; Nouri reads gramaj (and values)** | **High**: every compliant Romanian menu carries gramaj, ingredients > 20 g and nutrition, by law | Good (as reliable as the menu, §1.3) | Low build (OCR + parse into dish ID, variant, grams); one photo for the user, optional | Cleanest: the user's own photo of a document shown to them; facts; one item; no site terms involved. Process on device where possible; crop people/receipts. | **Core precision path.** |
| **(d) Partner APIs / permission** | Platforms: no public menu API for third-party apps found (partner APIs serve restaurants' POS) [unverified]. Chains: possible. | Best (official, updatable) | Emails, waiting; low success with platforms | Fully legal once granted. Writing to chains costs little; a private, non-commercial app is an easy "yes" for some. | **Do for top chains**; don't plan on platforms. |
| **(e) Gramaje from many menus, used only as statistics** | High as a prior: "ciorbă de burtă in Romania: 300–450 g, median ~350" type ranges [numbers illustrative, unverified] | Good for the **portion range**, not for one restaurant | Moderate: Daniel reads ~30–60 restaurants' **own** menus by hand, notes only gramaj per dish (no prices, no text, no photos) | Facts; a few numbers per site is insubstantial and not systematic per source. **Exclude platforms** (Bolt forbids even manual extraction; Wolt systematic retrieval; Glovo reuse). Spread across many restaurants; record URL and date. Optional on-device learning from the user's own menu photos (never uploaded). | **Use once, small**, to set restaurant portion priors. |
| **(f) Own dish library from recipes + standard portions** | **Total**: works with zero restaurant data, offline, for every dish | Moderate (generic version), honest ranges via variants (l1, l2) | High once (recipes, variants, CI checks), then low | Our own work (0008 rules: own wording, no copied text). | **Base layer.** |

### Recommended combination

1. **(f) is the base.** Every restaurant log resolves to Nouri's own dish ID with a **restaurant variant** (setting facet "restaurant": portion and energy shifted up, range wider; l2 R1–R2). This alone meets "I say what I ate, Nouri knows the nutrition" at the accuracy the app needs, because Nouri shows ranges and words, not numbers.
2. **(e) sets the restaurant portion priors.** A one-off, hand-noted sample of gramaje for the ~50 most-logged restaurant dishes from restaurants' own websites/PDFs (not platforms) gives each dish's typical Romanian restaurant portion range. Record source and date per number.
3. **(c) + (b) refine one meal when the user wants it.** On the confirm card for a restaurant dish: "Ai meniul la îndemână? Fă o poză la rândul cu felul tău" (optional, never required). Nouri reads gramaj, ingredients > 20 g and the nutrition line, maps them onto the dish variant, and uses the menu's gramaj as the centre of the range (slightly lowered, kept wide). Same flow for a screenshot or shared text of the restaurant's own web/QR menu. Can be remembered per restaurant **on the device** for that user's repeat visits.
4. **(a) + (d) for chains.** For the few big chains (KFC, McDonald's, Spartan, Starbucks, Salad Box, Il Calcio...), store per-item facts with link and date for items users actually log; write to each chain asking permission to use their published table in a private app, and only then store the full table.
5. **Never** use Glovo, Wolt or Bolt Food data, by bot or by hand; never run a crawler; never upload a user's log or photo to look something up.

Why this order: (f) gives coverage, (e) fixes the biggest error source for restaurant meals (portion), (c) gives that restaurant's real numbers at the cost of one optional photo, and Romanian law (Order 201/2022) is what makes (c) work almost everywhere.

---

## 6. Unverified and open items

| # | Claim | Status | How to settle |
|---|---|---|---|
| U1 | Exact text of Order 201/2022 (per portion vs per 100 g; protein mandatory; online duty) | Search excerpts of secondary sources only | Open the MO 926/2022 text (infocons.ro PDF or legislatie.just.ro; both blocked here) |
| U2 | Order 201/2022 still in force, not amended or annulled | No annulment found | legislatie.just.ro consolidated text; portal.just.ro |
| U3 | Real compliance rate of menus with nutrition values | No data | Look at 20 random menus; ANPC campaign reports |
| U4 | Wolt Romania terms carry the same anti-scraping clause | Other countries only | Read wolt.com RO terms |
| U5 | robots.txt of glovoapp.com, wolt.com, bolt.eu | Not read | Read in a browser |
| U6 | Chain item counts; McDonald's RO page contents; Salad Box, Subway RO, BK RO tables; chain website terms | Not checked | Open each site |
| U7 | Reg. 1169/2011 Art. 44, 14, 30(5) and Directive 2019/790 Art. 4 wording | From memory + UK-hosted excerpts | EUR-Lex |
| U8 | Current article numbers of the sui generis right in Law 8/1996 (republished 2018) and Art. 9 wording | Pre-2018 numbering only | legislatie.just.ro doc 221527 |
| U9 | How much served portions fall short of menu gramaj on average | Individual ANPC cases only | ANPC campaign data; own weighing |
| U10 | Platforms offer no third-party menu API | Not checked | Ask Glovo/Wolt/Bolt partner teams |

## Sources

- ANPC Order 201/2022 text: https://infocons.ro/wp-content/uploads/2023/05/ORDIN-nr.-201-din-19-aprilie-2022.pdf (blocked)
- InfoCons guide: https://infocons.ro/infocons-te-informeaza-cu-privire-la-ordinul-anpc-201-2022-ghid-ordin-201-19-04-2022-privind-furnizarea-de-informatii-la-comercializarea-produselor-finite-mancarurilor-furnizate-de-unitatile-de-re/
- InfoCons, 15 March 2023: https://infocons.ro/incepand-cu-15-martie-2023-restaurantele-trebuie-sa-afiseze-ingredientele-declaratia-nutritionala-si-aditivii-pentru-preparate-conform-ordinului-anpc-infocons-organizatie-de-protectia-consumator/
- Digi24: https://www.digi24.ro/stiri/actualitate/incepand-de-azi-meniurile-restaurantelor-trebuie-sa-contina-detalii-despre-ingrediente-valori-nutritionale-si-e-uri-2282789
- Economica (postponement): https://www.economica.net/anpc-amana-introducerea-masurii-prin-care-sunt-detaliate-informatiile-din-meniurile-restaurantelor-pana-la-15-martie-2023_632226.html
- Explainers: https://nutrimeniu.ro/ordinul-201-explicat-horeca ; https://valori-nutritionale.ro/explicatie-ordin-anpc-201-2022 ; https://calo.ro/blog/legislatie-anpc-restaurante ; https://smartmeniu.ro/ro/ordin-anpc
- FIHR observations: https://www.puterea.ro/wp-content/uploads/2022/11/Observatii-FIHR.pdf
- ANPC Order 163/2021 (allergens, non-prepacked): https://www.digi24.ro/stiri/economie/consumatori/ordin-anpc-produsele-alimentare-neambalate-trebuie-sa-aiba-informatii-despre-continutul-de-substante-alergenice-1564197 ; https://financialintelligence.ro/anpc-reglementeaza-informarea-consumatorilor-referitor-la-prezenta-factorilor-alergeni-in-produsele-alimentare-neambalate/
- ANPC good-practice guide for catering (2024): https://anpc.ro/wp-content/uploads/2024/04/Ghid-de-bune-practici-alimentatie-publica-versiune-actualizata-2024.pdf (not opened)
- Gramaj enforcement: https://newsweek.ro/actualitate/cum-te-frig-restaurantele-pizza-cu-diametru-mai-mic-ciorba-mai-usoara-la-gramaj ; https://playtech.ro/2025/anpc-a-inchis-trei-localuri-celebre-din-centrul-vechi-hanul-lui-manuc-curtea-berarilor-si-arcade-cafe-ce-nereguli-au-fost-gasite/ ; https://www.gandul.ro/actualitate/restaurantele-din-aeroportul-henri-coanda-inselau-clientii-la-portii-anpc-a-dat-amenzi-de-35-000-lei-si-a-confiscat-marfa-de-peste-11-000-lei-20464804/amp ; https://informat.ro/actualite/lanpc-applique-des-amendes-de-4-millions-de-lei-pour-des-irregularites-dans-les-restaurants-131753
- Reg. 1169/2011 Art. 44: https://www.legislation.gov.uk/eur/2011/1169/article/44 (UK-amended); EU original on EUR-Lex (CELEX 32011R1169)
- Chains: KFC https://www.kfc.ro/documente/Nutritionale%20si%20alergeni%20KFC.pdf ; Spartan https://spartan.ro/wp-content/uploads/2024/12/Lista-Gramaje-si-Ingrediente-24.05.2023.pdf ; Starbucks https://www.starbucks.ro/sites/starbucks-ro-pwa/files/2026-03/Alergeni_TotBeverage_plus_Spring2026.pdf ; Rompetrol https://www.rompetrol.ro/upload/files/valori_nutritionale_jan_2026_1376.pdf ; Il Calcio https://trattoriailcalcio.com/valori-nutritionale/ ; McDonald's https://www.mcdonalds.ro/alergeni
- Platforms: Bolt RO https://bolt.eu/en-ro/legal/tnc-clients/ ; Wolt HU https://wolt.com/pages/en/hun/terms , MK https://explore.wolt.com/en/mkd/terms , RS https://wolt.com/pages/en/srb/terms ; Glovo RO https://glovoapp.com/docs/ro/legal/terms/ , global https://docs.glovoapp.com/en/global/terms/
- Market: foodpanda→Glovo https://economedia.ro/foodpanda-dispare-oficial-din-romania.html ; Tazz→Wolt https://press.wolt.com/en-WW/245944-wolt-completes-the-acquisition-of-romanian-local-commerce-platform-tazz/
- Aggregator: MeniulZilei.info app https://apps.apple.com/app/id938344824
- Law: Directive 96/9/EC https://eur-lex.europa.eu/legal-content/RO/TXT/?uri=CELEX:31996L0009 ; Directive 2019/790 https://eur-lex.europa.eu/eli/dir/2019/790/oj/ron , https://www.legislation.gov.uk/eudr/2019/790/article/4 ; Law 69/2022 https://legeaz.net/monitorul-oficial-321-2022/lege-69-2022 ; Law 8/1996 republished https://legislatie.just.ro/Public/DetaliiDocument/221527 ; ICCJ 4504/2013 https://legeaz.net/spete-civil-iccj-2013/decizia-4504-2013 ; CJEU C-30/14 Ryanair (CELEX 62014CJ0030), commentary https://www.pinsentmasons.com/out-law/news/website-operators-can-prohibit-screen-scraping-of-unprotected-data-via-terms-and-conditions-says-eu-court-in-ryanair-case ; CJEU C-203/02 BHB v William Hill.

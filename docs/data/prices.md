# Prices: the weekly collection and the private-data path

Decision 0006, "Prices: Daniel's override" (2026-12-16), lets Nouri collect a weekly baseline of shelf prices from the Competition Council's price monitor, Monitorul Prețurilor, without asking first. Claude kept a set of conditions, and 0013 Q8 and Q10 add the collection limits. This page explains how to run the collection on Daniel's machine and how to load the result on the iPhone. It then lists every condition with the code that enforces it and the test that proves it.

Nothing collected is ever in this repository or in the GitHub Pages build. The price pack lives in `~/.nouri/private/prices/` on Daniel's machine, in his private store repository and on the phone that loads it. The private store, and the steps only Daniel can take to set it up, are in [private-store.md](private-store.md).

**Nothing private is retained today (2026-12-17).** The first live run was made from a throwaway development container, not from Daniel's machine (a one-off deviation, recorded in 0013 Q8). Its pack, request ledger and weekly-guard record existed only in that container's `~/.nouri/private/` and are lost when it is reclaimed. No durable store exists until Daniel does the steps in private-store.md; until then no live run happens anywhere, and the collector refuses one outside a durable store's collector machine (exit 10).

## What runs

`packages/engine/tool/prices/collect.dart` reads the monitor's retail XML API (`https://monitorulpreturilor.info/pmonsvc/Retail/...`, documented by the third-party repository gov2-ro/monitorulpreturilor; Nouri copies none of its code or data). It works through these steps:

1. Reads the stop switch `knowledge/shop/prices_stop.yaml` and exits if it says `stopped: true`.
2. Fetches `robots.txt` and exits if any path it needs is disallowed.
3. Fetches the chains, then the category tree, then the products of only the categories named in `knowledge/shop/classes.yaml` (`monitor` blocks).
4. Keeps only the products that match a shopping class: up to 4 per class, 156 classes in all (2026-12-17).
5. Looks up one area (`--uat`, a town as the monitor names it).
6. Asks for the prices of only those products in that area.
7. Writes a `nouri-prices/1` pack. Each price is the lower median over the chain's stores in the area. It is dated by the oldest shelf date used, and it carries its source.

A run makes about 10 to 20 requests, 5 seconds apart.

## Running it on Daniel's machine

You need the repository checked out, the Dart SDK (it comes with Flutter 3.50.3) and the private store set up on this machine as its collector ([private-store.md](private-store.md), steps 1 to 4). The weekly run goes through the store script, which pulls the guard state first and saves it after the run, whatever the outcome:

```sh
~/nouri/tool/private_store.sh weekly "<TOWN>"
```

`<TOWN>` is a placeholder: the area as the monitor names it. Options after the town go to the collector (`--ca-file`, below). The collector itself is `packages/engine/tool/prices/collect.dart`; run by hand it takes the same options (`--uat`, `--prices-dir`), but then the guard state is not saved to the store.

- **`--uat`** is required. Use the town's name as the monitor writes it. The live monitor writes an area as "place, county" (for example `Municipiul Bucureşti, Bucuresti`, seen 2026-12-17); the place alone (`--uat "Municipiul Bucureşti"`) is enough when only one county has it, and diacritics in either spelling fold alike. If the name matches more than one place, or none, the run stops and lists what the monitor offered. Run it again with the exact name.
- **Output.** The file goes to `~/.nouri/private/prices/YYYY-MM-DD.json`. The collector refuses any path inside this repository or inside any git working tree (`--out` cannot change that). The store's git data lives beside the folder (`~/.nouri/private.git`), so the folder itself is not a working tree.
- **Only on the collector machine.** A live run needs a durable private store (`nouri-private-store.json` in `~/.nouri/private/`, written by `tool/private_store.sh init`) whose collector id matches `~/.nouri/collector-id` on this machine (`init --collector`). Anywhere else, for example a development container, it stops with exit 10 before any request.
- **Diagnosis.** When an answer's shape needs a look, never send a request by hand: `dart run tool/prices/collect.dart --diagnose GetUATByName --param uatname=<TOWN>` makes robots.txt plus one request to an endpoint the collector uses, through every guard (stop switch, durable store, robots.txt, 5 s interval, daily cap, technical blocks), and saves the answer in `~/.nouri/private/prices/log/diagnose-DATE-ENDPOINT.xml`. It writes no pack and does not take the week's run unless it meets a block. At most one diagnosis a day (`log/diagnosis-DATE.json`, written before the request, so a failed one counts too); without that cap, diagnoses could send up to the daily cap every day beside the weekly run.
- **Missing intermediate certificate.** The monitor's server leaves out its intermediate certificate, and some clients then fail with "unable to get local issuer certificate". If that happens:
  1. Find the issuer's address: `openssl s_client -connect monitorulpreturilor.info:443 </dev/null 2>/dev/null | openssl x509 -noout -text | grep "CA Issuers"`.
  2. Download that certificate.
  3. Convert it to PEM if it is DER: `openssl x509 -inform DER -in issuer.crt -out ~/.nouri/certs/monitor-intermediate.pem`.
  4. Pass it with `--ca-file ~/.nouri/certs/monitor-intermediate.pem`.

  This only adds a certificate to trust. Verification stays on, and the collector has no way to turn it off.
- **Dry run.** No network is used: `dart run tool/prices/collect.dart --fixtures test/fixtures/monitor --uat TESTOPOLIS`. The fixtures are files we wrote by hand. The pack is written to `~/.nouri/private/prices/dry-run/` and marked `"fixture": true`, and both the app and the engine refuse to load it. `--force` works only with `--fixtures`: it skips the weekly guard for a dry run.
- **Exit codes:**

  | Code | Meaning |
  |---|---|
  | 0 | Pack written |
  | 2 | Wrong option |
  | 3 | Stop switch |
  | 4 | Weekly guard |
  | 5 | robots.txt disallows |
  | 6 | Technical block or network error (403, 429, 5xx, redirect, TLS) |
  | 7 | Output path refused |
  | 8 | Daily cap reached |
  | 9 | No monitor product matched any class: no pack written (the requests sent still take the week's run) |
  | 10 | No durable private store on its collector machine: nothing sent (private-store.md) |

### Schedule

Once a week, at a quiet hour. The weekly guard refuses a second real run within 6 days, so a schedule that fires twice does no harm. The exact cron line is step 6 of [private-store.md](private-store.md); it calls `tool/private_store.sh weekly "<TOWN>"`, so the guard state is pulled before and saved after every run.

On a Mac, a launchd agent with `StartCalendarInterval` (Weekday 1, Hour 6, Minute 37) running the same command works too. A missed week is fine: the app shows the pack's date, prominently when it is older than 7 days (0013 Q8).

### Loading it on the iPhone

1. Send `~/.nouri/private/prices/YYYY-MM-DD.json` to the iPhone: AirDrop it to "Save to Files", or put it in iCloud Drive.
2. In the Nouri web app on the iPhone, open **Me › Data › Private data › Load private data file** and pick the file.
3. The app checks the file with the engine and keeps it on the phone, under the storage key `privateData`. The row then shows the source and the date, for example "Prices · Monitorul Prețurilor · 14 Dec 2026".
4. A newer file replaces the older one. "Remove" in the same sheet drops it, and "Delete all my data" removes it with everything else.

The same row loads a private recipe pack (`nouri-recipes/1` with `"private": true`, for example `~/.nouri/private/packs/nouri-recipes-by-sa.json`).

**Behaviour evidence.** The Private data row and sheet have no behaviour evidence of their own: they are a plain data-loading utility, a design choice. What they show follows 0013 Q8 (a price is never invented and always carries its source and date), a trust rule, not a behaviour finding.

**Checked in the browser** (2026-12-17): `node tool/web_walk.mjs --no-demo --base /nouri/` loads a made-up price pack and a made-up private recipe pack (written by the walk at run time to a temporary folder, never committed; the price pack's source says "Walk test pack") through this sheet and the browser's file chooser, then checks the dated Shop note and totals, a private recipe in a fresh plan with its "private recipe" note, and that the prices survive a reload.

A build made at home can also carry packs in `app/assets/private/` (git ignores that folder except its README). The GitHub Pages build never has them, and the privacy check fails CI if one gets in.

With no price pack loaded, the app shows no price at all. Shopping lines then use the typical packs from `knowledge/shop/classes.yaml`, marked "typical size", with no price (engine `shoppingLinesFor`).

## Stopping

The collection stops if the Competition Council or a retailer objects, or if the monitor blocks it. To stop it:

1. Edit `knowledge/shop/prices_stop.yaml`:
   - set `stopped: true`;
   - write who objected, when and how in `reason`;
   - set `since` to that date.
2. Commit and push.
3. Every later run reads the file first and exits (code 3) before any request. A missing or unreadable file also stops it.
4. If the objection asks for it, delete `~/.nouri/private/prices/` on the machine, and remove the pack from each phone (Me › Private data › Remove).
5. Only a written answer from the objector that allows collection again may set `stopped` back to `false`.

An HTTP 401, 403 or 429 already stops the current run without a retry, and the weekly guard counts it as that week's run. If it happens again the next week, set the switch.

## The conditions and how the code enforces them

Paths are under `packages/engine/` unless they say otherwise.

### From 0006, "Prices: Daniel's override"

**Weekly.**
- Enforced by: the weekly guard in `tool/prices/src/collector.dart` (`weeklyGuardDays = 6`; `newestPackDate`, `lastRunDate`). It counts the newest dated pack in the prices folder and the record `log/last-run.json`, written as soon as the retail API answers any request, whatever the outcome (a pack, also one sent elsewhere with `--out`; no product matched, exit 9; an unknown area; the daily cap; an error answer), and by a technical block (401, 403, 429), robots.txt included. Only a run that failed before any API answer (robots.txt unreadable, a TLS or network error) is not counted, so it can be repeated with `--ca-file`. An unreadable record counts as today. `--force` is accepted only with `--fixtures`, and dry runs never count. (Until review finding 6, a run that wrote no pack did not count: on 2026-12-17 three runs, 33 requests, went out in one day.)
- The guard only works if its state outlives the machine: live runs happen only on the private store's collector machine, and `tool/private_store.sh weekly` pulls the state before a run and pushes it after (`durableStoreProblem`, exit 10; [private-store.md](private-store.md)).
- Test: `test/price_collector_test.dart`, groups "weekly guard", "weekly guard counts every real run", "weekly guard counts any run the API answered" and "live runs only where the guard state persists"; `test/private_store_test.dart`.

**Rate-limited.**
- Enforced by: at least 5 s between requests (`minIntervalSeconds`), which can only be raised. A longer robots.txt `Crawl-delay` is used instead. The daily cap is 60 requests (`maxDailyRequests`), which can only be lowered. It is counted in `~/.nouri/private/prices/log/`, and an unreadable count is treated as a full day.
- Test: "rate limit…", "the interval can only be raised…", "the daily cap stops the run…".

**Honours robots.txt.**
- Enforced by: robots.txt is fetched first and read by RFC 9309 rules (`tool/prices/src/robots.dart`; a byte order mark or CR line ends are read correctly, and a group for `NouriPriceCollector/1.0` applies to us). Every needed path is checked before any API call, and every request URL is checked again before it is sent.
  - A 5xx answer, or an unreadable robots.txt, means disallow.
  - A 4xx answer (no robots.txt) means allow, as the RFC says.
  - The pack records `robotsCheckedOn`, `robotsAllowed: true` and the group and status used. The engine refuses a pack without `robotsAllowed: true`.
- Test: group "robots.txt"; `test/price_pack_test.dart` "refuses robots not recorded…".

**Honours any technical block; never gets around access controls.**
- Enforced by:
  - HTTP 401, 403 or 429 ends the run at once, with no retry.
  - So do 5xx answers, redirects (they are not followed) and network or TLS errors.
  - Certificate verification is always on. `--ca-file` only adds a trusted certificate, and there is no option to skip verification.
  - The client sends no cookies, no login and no rotating identity.
- Test: group "technical blocks"; "a TLS failure on robots.txt…".

**Honest identity.**
- Enforced by: `userAgent` in `tool/prices/src/collector.dart`: the product token `NouriPriceCollector`, version 1.0, and a generic description (a weekly basket of food classes for a private, non-commercial nutrition app, at most one run a week). It contains no name, e-mail, account or class count that goes stale.
- Test: "only the monitor host… a generic User-Agent".

**The data goes in the private store, never in the public repo.**
- Enforced by:
  - The output goes to `~/.nouri/private/prices/`. `refuseRepoPath` refuses the repository and any git working tree, also through symbolic links.
  - `tool/check_private.dart` and `tool/src/privacy_check.dart` scan the git tree (tracked and untracked, not ignored) and `app/build/web`. They flag price packs (under any name or extension; Dart source is exempt because tests build made-up packs in code), private recipe packs, share-alike or private-use recipes (also in a fenced YAML block of a Markdown file), Food.com markers, monitor answers or databases, the collector's log lines (`GET` lines to the monitor, its "prices from N requests" summary) and its User-Agent as a request log writes it, field names only a monitor price answer has, in any text file, and any file in `app/assets/private/` except its README.
  - `.gitignore` ignores `app/assets/private/*`.
- Test: "output stays private"; `test/privacy_check_test.dart` (runs on the real tree in every `dart test`). CI runs `dart run tool/check_private.dart --web ../../app/build/web` after the web build (`.github/workflows/ci.yml`, `pages.yml`, before upload).

**Each price shows its date and source.**
- Enforced by:
  - Every price carries `seenOn`: the oldest shelf date among the stores used. Shelf dates in the future, or more than 30 days old, are dropped.
  - The pack carries `source`, `sourceUrl`, `collectedOn` and `area`.
  - The engine refuses a price without a date, a date after the collection, or a pack without a source.
  - `summarizeList` gives the oldest date of the prices used (`pricesFrom`), and the app's row shows the source and the date.
- Test: `test/price_pack_test.dart`; "writes a valid private pack…".

**It stops if the Council or a retailer objects.**
- Enforced by: the stop switch `knowledge/shop/prices_stop.yaml`, read before any request. If the file is missing or broken, the run stops (fail closed).
- Test: group "stop switch".

**Retailer websites whose terms forbid copying (Carrefour, Mega Image, Profi) are not collected from.**
- Enforced by: the collector contacts only `monitorulpreturilor.info` over https, and every request is checked (`monitorHost`). No retailer site is ever fetched. The chains' prices come only from the Council's monitor.
- Test: "a URL to any other host is refused"; "only the monitor host…".

**The permission email to the Council stays drafted.**
- Not code. Per docs/directions.md, no e-mail is sent. Nothing here sends anything.

### From 0013 Q8 and Q10

**Only the basket: products mapped to the shopping classes, not the whole catalogue.**
- Enforced by: only the categories named in the `monitor` blocks are listed, and only products matching a class are priced, at most 4 per class (`--max-products-per-class`, 1–8). A product that matches two classes is left out and reported.
- Test: `test/price_mapping_test.dart`.

**The pipeline runs on Daniel's machine or CI, not on Firebase.**
- Enforced by: it is a command-line Dart tool; the app has no collector. A live run needs the private store's collector machine (`durableStoreProblem`, exit 10), which `tool/private_store.sh init --collector` makes Daniel's machine. Deviation: the first live run, 2026-12-17, ran in a development container (0013 Q8, recorded as a one-off); the check above now refuses that.
- Test: group "live runs only where the guard state persists"; `test/private_store_test.dart`.

**Promotions are used only when they are known to be valid on the shopping day.**
- Enforced by: the monitor's promo flag carries no validity, so promo prices are left out (counted in `skipped`). Only regular prices are used.
- Test: "writes a valid private pack…" (the promo is excluded).

**Pack sizes come from the product name and unit; one rule picks the lowest till total.**
- Enforced by:
  - `lib/src/prices/pack_size.dart`: the size in the name wins (multipacks such as "4x125g", "2 l x 6" or "20 plicuri x 1.5 g" count as the whole pack), then a size in the unit, then a per-kg or per-litre unit means loose. A bare "BUC" counts only for classes sold by the piece. Two sizes that disagree ("1 l + 0.5 l gratis") or a weight range ("1,2-1,4 kg") give no size. Otherwise the size is unknown, and the product is skipped, never guessed.
  - Loose food priced per kg or per litre is bought by the piece (the class's `grams_per_piece`) or in 100 g steps, each at its share of the per-kg price rounded to the nearest ban, never as a whole kilogram (Q10: "priced per kg").
  - Pack choice stays `choosePacks` in `lib/src/shopping.dart`.
  - Not built yet (2026-12-17, recorded in 0013 Q10's implementation status): pack combinations, the person's pick remembered per class and chain, the bigger-pack option line and the "buy bigger if cheaper per kg" switch, the waste penalty (none / normal / strong) and ties by price per kg then the product last bought. `choosePacks` tries each pack size on its own; these wait for live prices.
- Test: `test/pack_size_test.dart`; `test/price_pack_test.dart`.

**With no monitor data: the hand-built basket, never an invented price.**
- Enforced by: `shoppingLinesFor` without a pack (or for a class the pack lacks) offers the typical packs with no price, and the list shows the line as unpriced.
- Test: `test/price_pack_test.dart` "without a price pack…".

## The pack format (`nouri-prices/1`)

```
format              "nouri-prices/1"
source, sourceUrl   "Monitorul Prețurilor (Consiliul Concurenței)", "https://monitorulpreturilor.info/"
collectedOn         ISO date of the run
robotsCheckedOn     ISO date robots.txt was read; robotsAllowed: true; robots {status, group, crawlDelaySeconds}
area                the UAT the store medians cover
notice              "Private. … Never commit, publish or share this file."
collector           {tool, userAgent, intervalSeconds, requests}
stores              {<Store enum name>: {<class id>: [{product, productId, sizeValue, sizeUnit (g|ml|piece),
                     loose?, bani, seenOn, stores}]}}
skipped             counts by reason (chain not in Nouri, promotion, stale, size not readable), unresolved
                    categories, products matching two classes
fixture             true only for a dry run; the engine and the app refuse it
```

The engine reads it with `PricePack.fromJson` (`lib/src/prices/price_pack.dart`). `shoppingLinesFor` turns the products into `Pack`s, each with a `Price(bani, seenOn)` per `Store`. The same product name and size at two chains becomes one pack with two prices. Millilitres convert to grams with the class's `g_per_ml`, and pieces with its `grams_per_piece`. `gramsByShopClass` and `cookingsForFixedDays` sum each class's grams over the plan's fixed days, servings and portion steps. What is at home is subtracted by the existing rule.

## Blind spots

- **First live run, 2026-12-17, from a throwaway development container, not Daniel's machine** (a one-off deviation from 0013 Q8, recorded there; area Municipiul Bucureşti, chosen only as a test area). TLS: the server still leaves out its intermediate; the missing certificate (Sectigo Public Server Authentication CA DV R36, SHA-256 8C:54:C3:34:…:EF:22:E0) was taken from a public copy and checked with `openssl verify` against the system root (Sectigo Public Server Authentication Root R46) and against the server's leaf before it was passed with `--ca-file`; verification stayed on. The collector now also honours the machine's `HTTPS_PROXY`. What came back:
  - **robots.txt: HTTP 404** (no file), which RFC 9309 reads as "allow all"; recorded in the pack as `robots: {status: 404, group: none}`.
  - Chains, the category tree and the product lists answered 200 in the documented element names. **All category paths of the 151 classes that existed then resolved** (no "unresolved categories"). Five classes were added after the run (lovage, cardamom, maple-syrup, egg-white, tofu; 156 now): their category paths are first resolved live in the run allowed from 2026-12-23.
  - **Two shapes differed from the fixtures**, both fixed with tests (`test/price_collector_test.dart` group "the live shape", `test/price_uat_test.dart`): (1) every product's `Prodcateg/Id` was **empty**, so no product was attributed to a class and the run wrote a pack with **0 prices**; a product without a category now counts as in the categories it was asked for (its name must still match the class), and a run that matches no product stops without writing a pack (exit 9). (2) The area's `Name` is "place, county", so `--uat BUCURESTI` matched nothing; the place alone now matches when unique.
  - **Not seen yet:** a price answer (`GetStoresForProductsByUat`), the `csvprodids` / `csvnetworkids` syntax there, the promo flag's values and the network names in a price answer, and whether the 156 classes' name rules pick the right products from real names. The 0-price pack, the request ledger and the weekly-guard record of that run were written to the container's `~/.nouri/private/` and **are not retained**: the container is reclaimed, and no durable store existed. `tool/private_store.sh init` records the run (`prices/log/last-run.json`, date 2026-12-17) in every new store, so the guard allows the next run from 2026-12-23. Requests that day: 33 by the collector (three runs: two stopped at the area name, one wrote the empty pack; under the old rule only the last counted for the guard, review finding 6) and 2 sent by hand to read one area answer and one product answer for the diagnosis, outside the collector's guards (review finding 14; now `--diagnose`, and no request is sent by hand). All were at least 5 s apart and under the daily cap of 60.
- **Category paths** in `classes.yaml` come from a copy of the monitor's category list in the gov2-ro repository; on 2026-12-17 every one of them resolved against the live tree. A renamed category shows up under "unresolved categories" in the pack, and a class whose name rules match no product under "classes with no monitor product".
- **The mapping patterns and the size parser** were checked on names we wrote, not on real monitor names. No shop-checked pack table exists yet (Q10's fallback is the typical sizes, which were not read at a shop).
- **Carrefour, Mega Image and Profi.** Prices for these chains come from the Council's monitor, never from their sites. Whether their terms reach monitor data was not assessed beyond 0006.
- ~~**Not yet used by any screen.**~~ Superseded: the shop screen uses `shoppingLinesFor` and the loaded pack (App on real data, done criterion 6), checked in the browser walk with a made-up pack. Still unchecked: a real collected pack on the iPhone (Safari's file chooser, Files and iCloud Drive).
- **Not built yet from 0013 Q8** (2026-12-17, recorded for want of live price data): the "poate fi la ofertă" note (promotions are left out by the collector and no live price answer has been seen), the dismissible "another chain or a two-chain split saves at least 10 % and 15 lei" line, the first-list question "Unde cumperi de obicei?" with the county, and the reference-basket fallback. The planner's budget tier (T5) does use a loaded pack's cost per serving.

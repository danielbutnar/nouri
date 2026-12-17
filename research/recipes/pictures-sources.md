# Open picture sources for recipes and shop classes

Date: 2026-12-17. Question: Daniel tested the live build and said "No photos": all 126 recipes (`app/assets/data/recipes.json`) and all 157 shop classes (`app/assets/data/shop.json`) show an empty placeholder. Which open sources have a licensed picture of exactly that dish or item, and may it go in the public repo or only in the private store?

Rules applied (0002 audit answer C): public domain, CC0, Unlicense, MIT and CC BY may be committed and deployed. CC BY-SA and anything unclear go to the private store only. 0011 point 2 chose drawn editorial illustrations ("the drawings are fine"); photos would be a different look, so using any photo below is a design change that 0011 has to record first. This file only answers what is available and licensed.

Method: every source repository was cloned (`git clone --depth 1`) and each Nouri recipe was mapped through its `source.url` to the source file, then to the images that file references (or that sit next to it). Dimensions and sizes come from `identify` on the cloned files. The FOODITY PDF was downloaded from Zenodo and its images listed with `pdfimages`. Wikimedia Commons was queried through its API with a generic User-Agent.

Limits of this pass (named, not guessed around):
- **Wikimedia Commons rate-limited this session hard** (HTTP 429 and "cirrussearch-too-busy-error"). Full-text search failed on every try. Category sizes came through for 80 categories (one batched call); licence counts per file came through for 6 Romanian dish categories, Stuffed peppers and Garlic (below). *(Corrected in verification, 2026-12-17: the earlier text said 5 Romanian categories; the table has 6.)* Everything else on Commons is an estimate and says so.
- **Openverse**: the anonymous quota for this network address was already used up (`x-ratelimit-available-anon_search: 0`, retry in about 22 hours). Not checked.
- **gh api** is not enabled for these repositories in this session, so git history (who added each photo) was not read. `git clone` worked.
- Not opened: i.imgur.com, user-images.githubusercontent.com (blocked), Open Food Facts, USDA, Unsplash and Pexels sites (not on the allowed list). Their licence notes below come from earlier Nouri research or from general knowledge and are marked.

## 1. The recipe source collections

### based.cooking (52 Nouri recipes, Unlicense)
- Licence: `LICENSE.md` is the Unlicense. README "License": "This website and all its content is in the public domain. By submitting text or images or anything else to this repository, you waive any pretense of ownership to it". So the photos are covered, as public domain.
- Provenance rule in README: "Do not add stock images you found on the internet. Take a good picture yourself of the actual dish created." Each photo is a contributor's own home photo (checked by eye: kitchens, home plates). This rests on contributors keeping the rule; it cannot be verified per photo.
- Photos: 210 files in `static/pix/` (WebP, a few AVIF). **16 of the 52 Nouri recipes have a photo of that recipe:**

| Nouri id | File | Size (px) | KB |
|---|---|---|---|
| beef-goulash | beef-goulash.webp | 1181x787 | 114 |
| carbonara | carbonara.webp | 1600x779 | 104 |
| korv-stroganoff | korv-stroganoff.webp | 2936x1776 | 96 |
| lemon-and-oregano-chicken-traybake | lemon-and-oregano-chicken-traybake.webp | 384x435 | 44 |
| lentejas | lentejas.webp | 640x302 | 40 |
| lenten-chili | lenten-chili.webp | 591x702 | 42 |
| overnight-oats | overnight-oats.webp | 2872x2343 | 2887 |
| pasta-navy-style | pasta-navy-style.webp | 1004x670 | 103 |
| potato-leek-soup | potato-leek-soup.webp | 1672x1254 | 105 |
| quarkbaellchen | quarkbaellchen.webp | 3000x3000 | 93 |
| risengroed | risengroed.webp | 1408x1080 | 115 |
| schnitzel | schnitzel.webp | 1417x1064 | 112 |
| shakshouka | shakshouka.webp | 1024x1030 | 90 |
| stracciatella-soup | stracciatella-soup.webp | 1608x969 | 59 |
| two-ingredient-pancakes | two-ingredient-pancake-02.webp | 1967x1106 | 119 |
| ukrainian-borscht | borscht.webp | 570x600 | 85 |

- The other 36 based.cooking recipes have no photo (aglio-e-olio, basic-meatballs, chicken-paprikash, chicken-soup, corn-polenta, easy-chicken-and-rice-casserole, egyptian-lentils, exotic-ginger-cumin-chicken, finnish-salmon-soup, french-crepes, frittata, granola, greek-salad, gypsy-soup, ham-and-lentil-soup, hamburger-patties-all-beef, kaiserschmarrn, lebanese-lentil-soup, marinated-pork-steaks, mushroom-stroganoff, pasta-alla-norma, perfect-potato-salad, pilaf, plain-oats, red-lentil-dahl, shepherds-pie, spaghetti-alla-puttanesca, spaghetti-sauce, stoemp, tabouleh, taco-meat, tiroler-groestl, turkish-red-lentil-soup, turmeric-flatbread, winter-risotto, zurich-style-meat-saute).
- **Same dish, another source's version:** based.cooking also has `ardei-umpluti.webp` (1654x763, 120 KB; a 4624x2136, 548 KB original as `ardei_umpluti.webp`) for its own ardei umpluți recipe, usable for Nouri's `ardei-umpluti` (Nouri's own classic). `hummus.webp` fits `hummus-with-yogurt-and-lemon` (hadley). Both public domain.
- Quality: home phone photos, uneven. The README itself says "Most existing images on this site IMO look like unappetizing NEET photos". Four are small (384 to 640 px wide). WebP, mostly under 120 KB.

### HowToCook (26 Nouri recipes, Unlicense)
- Licence: `LICENSE` is the Unlicense. The pull-request template makes every contributor tick "I confirm my content involves no copyrighted content, and I license it under The Unlicense" (translated). Photos sit next to the recipe in the repo, so they are covered.
- **9 of 26 Nouri recipes have a photo of that recipe:**

| Nouri id | File | Size (px) | KB |
|---|---|---|---|
| blistered-green-peppers | 虎皮青椒.jpg | 1999x1413 | 998 |
| courgette-and-egg-stir-fry | 西葫芦炒鸡蛋.jpeg | 400x400 | 45 |
| garlic-celery-stir-fry | 蒜蓉炒芹菜.jpg | 800x516 | 103 |
| pork-and-potato-slices | 瘦肉土豆片.jpg | 1049x1118 | 248 |
| pork-with-peppers-and-potatoes | 青椒土豆炒肉.jpg (plus one hotlinked image on user-images.githubusercontent.com, blocked here) | 1280x1280 | 832 |
| roast-aubergine-with-garlic | 烤茄子.jpg | 2400x1800 | 793 |
| shredded-chicken-salad | 凉拌鸡丝.jpg (+2 step photos) | 605x807 | 216 |
| spinach-and-egg-stir-fry | 菠菜炒鸡蛋.jpg | 1220x987 | 347 |
| steamed-egg-custard | 鸡蛋羹.jpg | 1080x1081 | 213 |

- No photo: aloo-gobi, aubergine-and-potato-stew, braised-green-beans, cream-of-mushroom-soup, cucumber-egg-and-ham-stir-fry, cumin-beef, garlic-broccoli, garlic-cauliflower, green-bean-potato-and-tomato-stew, hot-and-sour-shredded-potato, italian-roast-chicken, milk-oats-with-fried-egg, pork-with-green-peppers, soft-scrambled-eggs, tomato-and-egg-stir-fry, tomato-beef-and-egg-soup, vinegar-glazed-eggs (17).
- Quality: home photos, fair. The celery one shows the celery half-cooked in the pan; the courgette one is only 400 px.

### ReteteFit (9 Nouri recipes, MIT)
- Licence: `LICENSE` is MIT, "Copyright (c) 2026 Razvan Tomegea", for "this software and associated documentation files". There is no separate notice for images and no exclusion anywhere in the README or docs. The README lists `public/<slug>/  # Recipe images` as part of the repository layout and ends "License: MIT — see LICENSE".
- Where the photos are: **not under `content/`** (that holds only the Markdown); they are in `public/<slug>/` (`hero.png` plus numbered step photos, PNG).
- Are they the author's own? Yes, by every sign available: the repo's publish skill (`.agents/skills/recipe-publisher/`) takes "photos" the author uploads from the phone ("Primary phone path: user uploads raw images to public/ root"); 7 heroes are 4032x3024 or 4031x3023 (12 MP phone camera); all nine are shot on the same marble counter and the same plates. Frontmatter credits `author: 'Maingain'` (the project's name).
- Covered by MIT? Yes: they are files in the repository the copyright holder released under the root LICENSE, with no carve-out. MIT is a software licence, so this is a reasonable reading, not a certainty; the condition is to keep the copyright and permission notice (Nouri's NOTICE already credits ReteteFit under MIT). MIT is on the allowed list, so public repo is fine.
- **9 of 9 Nouri recipes have a photo of that recipe:**

| Nouri id | ReteteFit slug | Hero size (px) | Hero KB | Files in folder | Folder KB |
|---|---|---|---|---|---|
| bean-ciorba-with-smoked-ribs | beans-and-ribs-soup | 4032x3024 | 6072 | 12 | 119288 |
| creamy-chicken-and-mushroom-tocanita | creamy-chicken-stew | 4032x3024 | 5704 | 1 | 5708 |
| creamy-spinach | creamy-spinach | 840x630 | 596 | 6 | 11044 |
| flatbread-quiche | quiche | 4031x3023 | 5688 | 11 | 107100 |
| peas-with-smoked-sausage | peas-and-sausage-stew | 840x630 | 1080 | 11 | 17460 |
| potato-ciorba-with-smoked-ribs | potatoes-and-ribs-soup | 4031x3023 | 13208 | 10 | 133660 |
| romanian-chicken-pilaf | chicken-pilaf | 4032x3024 | 5000 | 12 | 63016 |
| tofu-with-broccoli-and-rice | simple-broccoli-rice-tofu | 1184x864 | 476 | 1 | 480 |
| vegetable-omelette-with-egg-whites | veggie-omelette | 4031x3023 | 5924 | 3 | 15104 |

- Quality: the most consistent set found: clean, plain, real Romanian home food, top or three-quarter view on white marble. Files are huge PNGs; each hero must be cut to about 800 px WebP (roughly 60 to 120 KB) before it goes in the app.

### hadley/recipes (17 Nouri recipes, CC BY 4.0)
- No dish photos at all. `images/` holds 4 screenshots of GitHub buttons for the README. **0 of 17.**

### recetario (3 Nouri recipes, MIT)
- Licence: MIT, "Copyright (c) 2025 Hernán Rodríguez Colmeiro".
- All 3 Nouri recipes (courgette-parmigiana, lentil-stew-with-sausage, pork-stew-with-rice) show a photo, but **hotlinked from i.imgur.com**, not stored in the repo (`<img src="https://i.imgur.com/...jpg" height=320/>`). Files outside the repository are not "files associated with the Software" in any clear sense, and there is no other grant. **Unclear: private store only**, unless the author confirms. Dimensions not measured (imgur is not an allowed host; not fetched).

### The Bread Code (1 Nouri recipe, MIT)
- Licence: MIT, "Copyright (c) 2018 Hendrik Kleinwaechter". Photos are in the repo's `images/` folder and are the author's own bakes (the repository is his bread book). Covered.
- **1 of 1:** basic-bread: `final-basic-bread.jpg` 1536x2304, 344 KB; `basic-bread-crumbshot.jpeg` 1000x1358, 432 KB; plus step photos. Good quality.

### Sernik i inne przepisy programisty (2 Nouri recipes, CC BY 4.0)
- Licence: `LICENSE.md`: "This work by Jan Warchoł is licensed under a Creative Commons Attribution 4.0 International License" (with a disclaimer that the recipes build on others' work).
- Photos are **not in the repository tree**; they are assets of the GitHub release `v1.0-beta-photos`. `sernik/README.md` shows `sernik.3.jpg` (downloaded: 449x400, 88 KB, a home photo of the cheesecake). `pleśniak` shows no photo. Release assets of the same project are probably covered by "this work", but that is a reading, not a statement. **1 of 2, private until the author confirms** (one GitHub issue would settle it).

### FOODITY Flavours, Zenodo 18070896 (2 Nouri recipes, CC BY 4.0)
- The record is CC BY 4.0 (Zenodo API: `license: cc-by-4.0`), one file, `FOODITY Recipe Book.pdf` (6.4 MB, 64 pages, 61 images).
- Each recipe page has one dish image: sarma (p. 26, 1000x593) and fasolada (p. 38, 1020x592). **The book gives no photo credits anywhere** (searched its full text). By eye, the fasolada image has the look of a generated or stock image, and the sarma one of a stock photo. A CC BY on the book does not prove the publisher owned these images. **Unclear: private only, and better not used.** Other pages carry contributors' portrait photos: never use those.

### Open Recipe Archive historic books (3 Nouri recipes, public domain text, Unlicense repo)
- Text transcriptions only; the repository holds **no images**. The 1874 and 1918 books have no dish photographs. **0 of 3.**

### Nouri's own classic recipes (11, LicenseRef-nouri-own)
- No photos exist. The existing drawn library already covers 3 of these dishes: `salata-vinete.svg` (salata-de-vinete), `zacusca-paine.svg` (zacusca) and `fasole-tocanita.svg` (close to iahnie-de-fasole); `sarmale-mamaliga.svg` also fits FOODITY's `sarma-sour-cabbage-rolls`. Commons (below) and based.cooking's ardei umpluți photo add a few more.

## 2. Wikimedia Commons

Licences on Commons are per file. Counted per file where the API answered (`extmetadata.LicenseShortName`):

| Commons category | Files | PD/CC0 | CC BY | CC BY-SA | Nouri recipe it fits |
|---|---|---|---|---|---|
| Zacuscă | 2 | 0 | 1 | 1 | zacusca |
| Salată de vinete | 4 | 0 | 0 | 4 | salata-de-vinete |
| Ciorbă de perișoare | 4 | 1 | 0 | 3 | ciorba-de-perisoare |
| Iahnie de fasole | 5 | 2 | 0 | 3 | iahnie-de-fasole |
| Mamaliga | 33 | 6 | 6 | 21 | corn-polenta (mămăligă) |
| Fasole bătută | 4 | 0 | 0 | 4 | fasole-batuta |
| Stuffed peppers (all countries) | 48 | 4 | 12 | 31 (+1 other) | ardei-umpluti (only some are Romanian) |
| **Dishes total** | **100** | **13** | **19** | **67 (+1)** | |
| Garlic (first 50 files) | 50 | 26 | 7 | 16 (+1 GFDL) | shop class `garlic` |

*Verification, 2026-12-17: re-queried Zacuscă (2 files: CC BY 2.0 and CC BY-SA 3.0), Iahnie de fasole (5 files: 1 Public domain, 1 CC0, 3 CC BY-SA 3.0) and Salată de vinete (4 files, all CC BY-SA 2.5/4.0); counts match. Two caveats: Salată de vinete holds one off-topic file (`Gulasch 3.jpg`), and the two free Iahnie de fasole files are `Evangelical-Church-of-Sibiu-and-Sausage---Bean-Stew.jpg` (433x536, Public domain, the name suggests a collage with a church) and `Steaks fasole2.jpg` (CC0, the name suggests steak with beans). Neither was viewed, so iahnie-de-fasole is moved below from "verified" to "likely". Ciorbă de perișoare and Fasole bătută could not be re-queried (Commons HTTP 429 again).*

So about one Commons dish photo in three (32%) is usable in the public repo and two in three (67%) only privately. Raw ingredients do much better: two in three garlic photos (66%) are PD/CC0 or CC BY, many of them USDA or other public-domain uploads. Of the Romanian dishes, zacuscă, ciorbă de perișoare, iahnie de fasole and mămăligă have at least one public-repo candidate; salată de vinete and fasole bătută have BY-SA files only. Picture quality of the PD/CC BY files was not inspected (downloads were not attempted under the rate limit).

**No Commons category found** (the exact title does not exist): sarmale as files (Category:Sarmale exists but holds 0 files directly, only subcategories, not listed), ardei umpluți, ciulama, iahnie (alone), ghiveci, plachie, varză călită, borș, tocăniță, ciorbă de fasole. "Ciorbă" has 26, "Cuisine of Romania" 118, "Food of Romania" 109 files, which may hold some of the missing dishes under other names; not read.

**Category sizes for world dishes Nouri has without its own photo** (licences not read; at the measured rate, a category of 10 or more files will very likely hold at least one PD/CC0/CC BY file, but it must be a good picture of the right dish):
Dal 164 (red-lentil-dahl), Crêpes 117 (french-crepes), Coleslaw 116 (apple-and-carrot-coleslaw), Granola 77, Greek salad 75, Mushroom soup 69 (cream-of-mushroom-soup), Pilaf 62, Frittata 57, Aloo gobi 57, Tabbouleh 56 (tabouleh), Kaiserschmarrn 56, Meatballs 54 (basic-meatballs), Sernik 49, Stuffed peppers 48 (ardei-umpluti, generic), Spaghetti alla puttanesca 20, Chicken paprikash 13, Zürcher Geschnetzeltes 13 (zurich-style-meat-saute), Tiroler Gröstl 8, Pasta alla Norma 6, Fasolada 5. Also large but generic: Risotto 148, Hamburgers 53, Chili con carne 99, Green bean dishes 92, Pea dishes 93, Chawanmushi 37 (Japanese cousin of steamed-egg-custard).

**Groceries (shop classes):** Commons has many photos of every raw ingredient (garlic, carrots, onions, flour, potatoes, dill...), including public-domain USDA Agricultural Research Service photos. Only Garlic was counted per file before the rate limit stopped the run (Carrots, Wheat flour, Sauerkraut and the USDA ARS category were queued but did not return): 33 of 50 files are PD/CC0 or CC BY.

## 3. Other open image sets

| Source | Licence | Usable? |
|---|---|---|
| **Openverse** (api.openverse.org) | Aggregates CC and PD images (Flickr, Commons, museums); filter `license=cc0,pdm,by` | Good way to find PD/CC BY dish photos beyond Commons. Not checked: anonymous quota used up (10 searches a day per address). Needs a registered key (free) to be useful. Licence still checked per image. |
| **Open Food Facts** product images | CC BY-SA 3.0 ("Products images are available under the Creative Commons Attribution ShareAlike licence", research/verification/v6-legal-licences.md E1); packaging trademarks not covered | Private only. Also the wrong kind of picture: a branded pack, not the generic shop class. |
| **USDA ARS Image Gallery / USDA Flickr** | US federal works, public domain (credit line requested: "USDA ARS photo by ..."). Not opened this session; from general knowledge | Public repo fine. Strong on raw produce, grains, meat cuts; almost no Romanian dishes. Many are mirrored on Commons as PD. |
| **Other US government (NIH/NCI Visuals, FDA, CDC PHIL)** | Mostly PD, some third-party exceptions per image. From general knowledge | A few food photos; per-image check. |
| **Unsplash** | Unsplash License, not CC: free to use and modify, but no selling unaltered copies and no "compiling photos from Unsplash to replicate a similar or competing service". From general knowledge | Not on Nouri's allowed list. Nouri is not a photo service, so the compiling clause would likely not bite for a few dozen photos, but putting the files in a public repo redistributes them. **Private store only.** |
| **Pexels / Pixabay** | Own licences, not CC: free use, but no reselling unaltered copies and no redistribution as a stock collection. From general knowledge | Same as Unsplash: **private store only.** |
| **Food-101, Recipe1M, UEC-Food** | Research-only datasets of scraped photos | **Not usable.** |
| **Open Images (Google)** | Images listed as CC BY 2.0 by their Flickr uploaders, not verified by Google | Per-image check needed; low value over Commons. |
| **English / Romanian Wikibooks Cookbook** | Text CC BY-SA; images are Commons files | Same as Commons. |

## 4. Summary table

| Source | Licence | Covers photos? | Nouri recipes with a photo of that recipe | Quality | Size |
|---|---|---|---|---|---|
| based.cooking | Unlicense, README: all content PD | Yes, explicitly | 16 of 52 (+ ardei-umpluti, hummus-with-yogurt-and-lemon as same dish) | Home photos, uneven, 4 small | WebP 40 to 120 KB, one 2.9 MB; 384 to 3000 px |
| HowToCook | Unlicense, contributor declaration | Yes | 9 of 26 | Home photos, fair | JPG 45 to 998 KB; 400 to 2400 px |
| ReteteFit | MIT (Razvan Tomegea) | Yes, no carve-out; author's own phone photos | 9 of 9 | Best, consistent | PNG 0.5 to 13 MB heroes; 840 to 4032 px |
| The Bread Code | MIT | Yes, author's own | 1 of 1 | Good | JPG 344 KB, 1536x2304 |
| hadley/recipes | CC BY 4.0 | n/a | 0 of 17 | none | |
| recetario | MIT | Unclear (imgur, outside repo) | 3 of 3, private only | not seen | not measured |
| przepisy-programisty | CC BY 4.0 | Probably (release asset) | 1 of 2 (sernik), private until confirmed | Home photo | 449x400, 88 KB |
| FOODITY Flavours | CC BY 4.0 (book) | Unclear, no credits, looks stock/generated | 2 of 2, not recommended | Stock-like | ~1000x590 in PDF |
| Open Recipe Archive | PD text | n/a | 0 of 3 | none | |
| Nouri classics | own | n/a | 0 of 11 (drawings exist for 3 dishes) | | |
| Wikimedia Commons | per file: dishes 32% PD/CC0/CC BY, 67% BY-SA (100 files); garlic 66% PD/CC0/CC BY (50 files) | Per file | Verified PD/CC BY candidate for 3 Nouri dishes (zacusca, ciorba-de-perisoare, corn-polenta); iahnie-de-fasole has PD/CC0 files whose dish match is doubtful (corrected in verification); BY-SA only for salata-de-vinete and fasole-batuta; likely for 20 more (not verified) | Mixed | varies |
| Openverse | per image | Per image | not checked (quota) | | |
| Open Food Facts | CC BY-SA | packs only | 0 | | |
| USDA ARS | PD | Yes | groceries only | Good, technical | |
| Unsplash / Pexels | own non-CC licences | n/a | private only | High | |

## 5. Recommendation, with numbers

**Recipes (126):**
- **Public repo, verified, photo of exactly that recipe from its own source: 35** (based.cooking 16, HowToCook 9, ReteteFit 9, The Bread Code 1). All public domain or MIT.
- **Public repo, verified, same dish from another open source: +5**: ardei-umpluti and hummus-with-yogurt-and-lemon (based.cooking, PD); zacusca, ciorba-de-perisoare, corn-polenta (Commons PD or CC BY, picture quality still to be checked). **Total verified for the public repo: 40 of 126 (32%).** *(Corrected in verification, 2026-12-17: was +6 and 41; iahnie-de-fasole moved to "likely" because its two free Commons files may not show that dish.)*
- **Public repo, likely but not verified: up to 20 more** dishes: iahnie-de-fasole (see above) and 19 with Commons categories (red-lentil-dahl, french-crepes, apple-and-carrot-coleslaw, granola, greek-salad, cream-of-mushroom-soup, pilaf, frittata, aloo-gobi, tabouleh, kaiserschmarrn, basic-meatballs, spaghetti-alla-puttanesca, chicken-paprikash, zurich-style-meat-saute, tiroler-groestl, pasta-alla-norma, fasolada, sernik). Ceiling for the public repo: **about 60 of 126**.
- **Private store only: +6 more** recipes: recetario's 3 (imgur photos of those recipes), sarma-sour-cabbage-rolls (FOODITY image, provenance unknown, not recommended), salata-de-vinete and fasole-batuta (Commons BY-SA only). The sernik release photo and the FOODITY fasolada image are private-only too, but those two dishes are already counted above through Commons. Unsplash or Pexels could fill more, private only. Ceiling with private: **about 66 of 126**.
- **No open photo of that dish: about 60 recipes**, mostly 16 of hadley's 17 (British home cooking with idiosyncratic names), 15 HowToCook home dishes, about 20 based.cooking ones, and Nouri's Romanian classics with no Commons category (ciulama-de-pui, ghiveci-de-legume, plachie-de-peste, varza-calita, mancare-de-fasole-verde, bors-de-legume). These need drawings (0011) or own photography.

**Shop classes (157):**
- Raw and generic items (produce 42, spices 17, most dry goods, dairy, meat, fish): about **130 of 157** can get a PD/CC0/CC BY photo of exactly that item from Commons or USDA ARS (estimate: every such item has Commons photos, and for garlic two in three are non-share-alike; verified per file for garlic only).
- Packaged-only items where a generic photo is weak or every photo shows a brand (stock-cube, pudding-powder, vanilla-sugar, baking-powder, yeast, ketchup, mayonnaise, soy-sauce, jam, biscuits, filo, breadcrumbs, peanut-butter, tahini, maple-syrup, coconut-milk, canned-tomatoes, passata, tomato-paste, bors, baked-beans, tomato-juice, cooking-wine, beer, sweetcorn, pickled-cucumber, cocoa: about **27**): Open Food Facts pack shots would fit but are BY-SA, so **private only**; trademarks on packs are a second problem.
- The drawn library already has 10 grocery drawings (onion, yogurt, milk, apples, rice, eggs, bread, tomatoes, oil, cheese) in Nouri's chosen style.

**What to do:**
1. Decide in 0011 whether photos are allowed at all; Daniel's "No photos" can mean "I see no pictures", not "use photos". If drawings stay the rule, the 21 existing drawings cover about 8 recipes (some only roughly) and 10 shop classes today, and the remaining gap is a drawing job, not a licensing one.
2. If photos are allowed, take the 35 own-source photos first (all public, all verified, ReteteFit's 9 are the best and the most Romanian), resized to about 800 px WebP, credited in NOTICE (ReteteFit and The Bread Code MIT notices; based.cooking and HowToCook need no credit but get one).
3. For Commons, re-run the per-file licence query when the rate limit lifts (one `categorymembers` call per category, 4 s apart) and check each candidate by eye; keep BY-SA files in the private store.
4. Register a free Openverse key before relying on it.

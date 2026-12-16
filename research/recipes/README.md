# Open recipe sources for Nouri: summary for Daniel

Date: 2026-12-16. This summarises two research notes and an independent check of both:
- [a-datasets-apis.md](a-datasets-apis.md): datasets, APIs, Hugging Face/GitHub, EU database law.
- [b-public-domain-romanian.md](b-public-domain-romanian.md): public-domain and Romanian sources, Romanian and EU copyright.

Each file ends with a "Check log" saying what was re-opened and confirmed. **Caveat:** many official pages (Wikibooks, Wikidata, TheMealDB, Spoonacular, Edamam, EUR-Lex, Gutenberg, Commons) were blocked in this session. Where a quote comes only from a search-engine excerpt, the files say so. This is research, not legal advice.

## 1. The short answer

Decision 0008 said "no licensed recipe dataset exists". **That is wrong, but only barely.** Openly licensed recipe data does exist. None of it is large, Romanian, in grams *and* free of strings:

- The **big datasets** (RecipeNLG 2.2M, Recipe1M, Food.com, Cookpad) are **research-only** or scraped from websites. Nouri cannot ship them, and Hugging Face copies with "MIT"/"Apache" labels do not change that.
- The **commercial APIs** (Spoonacular, Edamam, TheMealDB) let you *display* their recipes live under a paid plan. They do not let you build your own recipe files from them.
- The **genuinely open sources** are small and mostly **share-alike** (CC BY-SA 4.0).
- **No open Romanian recipe collection** with a clear licence was found. The one Romanian dataset (`BlackKakapo/recipes-ro`, 818 recipes in grams) is almost certainly scraped from a single food blog: nearly every recipe ends with "Pofta Buna!". It is not usable.

## 2. What is usable

| Source | What you get | Licence | Private build now | Published / commercial app | What you must do |
|---|---|---|---|---|---|
| **UniTools World Recipes** (github.com/farcrak/unitools-recipes) | 501 world recipes in EN+RU, grams, steps with minutes, nutrition. **8 RO/MD dishes**: sarmale, mămăligă, plăcintă, zeamă, ciorbă de burtă, papanași, Moldovan sarmale, mucenici | CC BY-SA 4.0 ("free to use, commercially included") | Yes | Yes, with duties | Credit "UniTools — theunitools.com", link the licence, say you changed it. Share your adapted versions under CC BY-SA 4.0. Check each photo's licence; ~97 photos have none, so do not use those. |
| **English Wikibooks Cookbook** | ~3,900 community recipe pages, mostly US cups/spoons; only ~6 Romanian | CC BY-SA 4.0 (page footer confirmed) | Yes | Yes, with duties | Credit the Wikibooks contributors (link to the page), link the licence, mark changes, share-alike on adapted text. Check images separately. |
| **Romanian Wikibooks "Carte de bucate"** | Reportedly ~58 recipes, some "gathered from online forums" | CC BY-SA (Wikimedia) | Yes | Only page by page, after checking each one is genuinely original | As above. **Existence and size not confirmed** (site blocked). |
| **Wikidata** | Dish names in RO/EN and ingredient links. No quantities, no steps | CC0 | Yes | Yes | Nothing required. Credit is courteous. Good as a checklist of real Romanian dishes. |
| **FoodOn** | Food-name ontology (not recipes) | CC BY 4.0 | Yes | Yes | Attribution. |
| **Public-domain old cookbooks** (1841 *200 rețete cercate*; Victorian/US Gutenberg books) | Historic recipes, old units (oca, dram, lbs), rich food | Public domain (authors dead >70 years) | Yes | Yes, for the original text only | Nothing legally. Don't copy modern editions or translations. Remove all "Project Gutenberg" branding, otherwise the PG trademark licence (20% royalty for commercial use) applies. Useful for heritage notes, not data. |
| **EU Commission cookbooks** (*Zero waste, more taste*, 27 recipes; JRC *Lunch at school*) | Modern, healthy-leaning | EU default reuse is CC BY 4.0 / Decision 2011/833/EU, **but chefs' recipes and photos may not be EU-owned** | Yes | Only after checking each book's notice | "© European Union, [year]" + source. |
| **USDA MyPlate Kitchen** (USDA-authored recipes only) | US healthy budget recipes | US federal works (no US copyright); partner recipes excluded | Yes | Probably, recipe by recipe | The site asks for attribution; no endorsement implied. |

**Not usable for a published app:** RecipeNLG ("only for non-commercial research and educational purposes"), Recipe1M ("granted only for research purposes to universities and research institutions"), Food.com and Kaggle mirrors, Cookpad (approved researchers only), Web Data Commons, `recipes-ro`, `datahiveai/recipes-with-nutrition` and `llmmm` (CC BY-NC), NHS Healthier Families (no commercial use without a licence), Sanda Marin's *Carte de bucate* (in copyright until 2032 if she died in 1961), Pro Patrimonio's Cantili booklet (© 2022). The AI-generated "open" sets (FitFuel, Fancy Fox) are legally fine but are exactly the near-copies 0008 rejected.

**Private build now.** Almost anything carries little practical risk while the app is not distributed. Even so, the research-only datasets do not technically permit app use. The EU's private-use exception for databases covers only **paper** databases (Directive 96/9/EC Art. 9(a)). And whatever enters the repo now must be cleanable later. **Rule: nothing from the "not usable" list goes into the repo**, even privately.

## 3. What share-alike actually costs (CC BY-SA 4.0)

- **Your adapted recipe stays open.** If Nouri translates a UniTools sarmale recipe, converts it and rewrites the steps, that version must be published under CC BY-SA 4.0. Anyone (including a competitor) may copy that recipe. In-house recipes and the app code are **not** affected.
- **The database trap.** Licence Section 4(b): if you include "all or a substantial portion" of a BY-SA database in your own database, then your database "(but not its individual contents) is Adapted Material". Take a **small named selection** (for example, the 8 RO/MD dishes), never the whole set.
- **App stores.** BY-SA forbids adding restrictions or DRM that limit others' rights in the BY-SA material. The usual way to handle this is to publish the BY-SA recipe files openly as well (for example, a public repo or a credits page with download). Do that if you use any BY-SA recipe. (This is common practice; I found no official CC statement on app stores.)
- **Attribution in practice:** for each recipe, store `source`, `licence`, `author/credit`, `url`, `modified: yes`, and show it on the recipe screen or a credits screen.

## 4. What EU law says about recipes

- **The dish, ingredient list and method: very likely free.** Copyright needs the author's "own intellectual creation" (CJEU *Infopaq*, C-5/08). Romanian Law 8/1996 Art. 9(a) excludes "procedeele, metodele de funcţionare" (procedures, methods of operation). French courts have long held recipes unprotectable "know-how" (TGI Paris 1974, 1997, via CMS and Dreyfus commentary). The US Copyright Office says "mere listings of ingredients" are not protected. **But no CJEU or Romanian court has ruled on recipes**, so "very likely" is the honest wording. *Levola* (C-310/17, 2018) says the **taste** of food is not a work. It says nothing about recipe text.
- **The wording, headnotes, photos and an original selection: protected.** Prose method text can be original. A cookbook's selection or arrangement can be a protected database "by reason of the selection or arrangement of their contents" (Directive 96/9/EC Art. 3(1)), but that protection "shall not extend to their contents" (Art. 3(2)).
- **Database right (sui generis), Directive 96/9/EC Art. 7** (checked against the Directive's text): the maker of a database with "a substantial investment in either the obtaining, verification or presentation of the contents" can stop "extraction and/or re-utilization of the whole or of a substantial part" of it, and "repeated and systematic" taking of small parts (Art. 7(5)). It lasts 15 years and renews with substantial updates (Art. 10). Anyone may take **insubstantial** parts (Art. 8(1)). It only protects EU makers (Art. 11). Investment in *creating* recipes may not count (*BHB v William Hill*, C-203/02). Even so, **bulk-copying a Romanian recipe portal would very likely infringe, even if each recipe on its own is free.**
- **Practical rule for writers (and for Claude):** write each dish in our own words and our own quantities. Use many sources for the *idea* of a dish, never copy any source's wording or photos, and never import a substantial part of any site or app. Because Claude writes the recipes, the reviewer should also check that no recipe reproduces recognisable text from a known site or book.

## 5. Recommendation on decision 0008

**Keep in-house curated recipes as the core. Correct the stated basis, and add a narrow, optional open-source lane.**

1. **Correct the wording** in 0008 to: *"Openly licensed recipe data exists but is small, mostly English and share-alike (CC BY-SA); none is a Romanian, gram-based, commercially clean set. Large datasets are research-only or scraped."*
2. **Core stays in-house** (about 150 recipes). This is still the only route that gives Romanian staples, *de post* versions, grams, RO+EN and clean ownership. The law supports writing our own versions of traditional dishes.
3. **Use open facts freely:** Wikidata (CC0) as the coverage checklist of real Romanian dishes and RO/EN names; FoodOn (CC BY 4.0) for ingredient naming if useful.
4. **Optional, only if Daniel accepts share-alike for those recipes:** adapt a few UniTools RO/MD dishes and selected Wikibooks recipes as *starting drafts*. Keep them in a separate folder with licence and credit fields, run the same 0008 checks and review on them, and publish that folder openly under CC BY-SA 4.0. Gain: modest (8 RO/MD dishes, which we would write anyway). Cost: a public licence on those recipes plus attribution plumbing. **My view: worth it only if the credit/licence fields are cheap to add to the recipe file format anyway. Do not plan the launch set around it.**
5. **Do not use** scraped or research-only corpora, NC datasets or API content, either for the private build or later.
6. **Small follow-ups:** (a) allow `ro.wikibooks.org`, `en.wikibooks.org` and `www.wikidata.org` in the session network so the Romanian Wikibooks book and the Wikidata dish list can be checked directly; (b) if the UniTools lane is taken, ask its maintainer how the recipes were written (own work or adapted), because the dataset does not say; (c) a library look at Bacalbașa's 1935 *1501 feluri de mâncări* (possibly public domain) is optional, for heritage notes only.

## Sources (main, verified directly unless marked)
- UniTools README, LICENSE (CC BY-SA 4.0 legal code) and data: https://github.com/farcrak/unitools-recipes
- Wikibooks dump card and pages: https://huggingface.co/datasets/gossminn/wikibooks-cookbook
- RecipeNLG terms: https://huggingface.co/datasets/mbien/recipe_nlg
- Recipe1M access terms: https://github.com/torralba-lab/im2recipe-Pytorch
- `recipes-ro`: https://huggingface.co/datasets/BlackKakapo/recipes-ro
- FoodOn licence: https://raw.githubusercontent.com/FoodOntology/foodon/master/foodon.owl
- Project Gutenberg licence text (in ebook #10136): https://raw.githubusercontent.com/GITenberg/The-Book-of-Household-Management_10136/master/10136.txt
- Directive 96/9/EC, consolidated EUR-Lex text via mirror: https://raw.githubusercontent.com/legalize-dev/legalize-eu/main/eu/7c/31996L0009.md (official: https://eur-lex.europa.eu/eli/dir/1996/9/2019-06-06, blocked here)
- Search excerpts only: Wikidata licensing (https://www.wikidata.org/wiki/Wikidata:Licensing); Wikibooks:COPY; TheMealDB/Spoonacular/Edamam terms; NHS terms; MyPlate; Levola press release (https://curia.europa.eu/jcms/jcms/p1_1438780/en); BHB press release (https://curia.europa.eu/en/actu/communiques/cp04/aff/cp040089en.pdf); Romanian Law 8/1996 consolidated text (https://upfr.ro/…); French case law commentary (https://cms.law/en/fra/publication/le-droit-d-auteur-en-cuisine); EU Commission reuse policy (https://digital-strategy.ec.europa.eu/en/news/rules-reuse-commission-information). Full lists are in files A and B.

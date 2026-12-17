# Food pictures: do they change what people choose, cook and stick to?

Scope: the behaviour evidence for showing a picture with each recipe, plan meal, swap and shopping item. Five questions: (1) do food images in menus, recipe apps or meal plans change what people choose, how healthy it is, the intention to cook and adherence to a plan; (2) photos vs drawings or illustrations (appeal, recognition, perceived taste and healthiness, trust); (3) accuracy: harm when the image does not match the dish, and what placeholders do; (4) image quality and appeal, including "healthy food made attractive"; (5) portion perception from images.

Why now: Daniel tested the live build and said "No photos". All 126 recipes (`app/assets/data/recipes.json`) and 157 shopping classes (`app/assets/data/shop.json`) show an empty placeholder. Decision 0011 point 2 already chose drawn editorial dish illustrations seen from above ("the drawings are fine"), and 21 exist in `docs/design/v2/A/img-library/`. This file checks that choice against the evidence and sets the rules a picture must follow. Licences (0002 audit answer C) are a separate constraint and are not graded here.

**How the search was done (December 2026).** PubMed through the PubMed connector (search plus abstracts). The NCBI E-utilities host (`eutils.ncbi.nlm.nih.gov`) was refused by this session's network policy, and the `pubmed.ncbi.nlm.nih.gov` page returned a bot check, so abstracts came from the connector's metadata. No full texts were read. Searches covered: menu pictures and choice, recipe images, photos vs drawings or cartoons, food cue reactivity, packaging imagery and misperception, expectation disconfirmation, presentation and attractiveness, and portion depictions. Much of this literature sits in marketing and computing journals that PubMed does not index. Those papers are listed under "Secondary" and were not re-read.

**Grades** (this file uses the scheme the task set, which is a little different from files 01–05): **A** = systematic review or meta-analysis; **B** = RCT or randomised field experiment that measured real behaviour; **C** = observational, lab or online experiment (including randomised online experiments that measured only ratings or stated intentions), qualitative; **D** = expert opinion, or no evidence. **Verified** = the abstract was read in this session. **Secondary** = known from other sources and not re-read here.

---

## Summary (the six things that matter most)

1. **Pictures of food move behaviour, in both directions.** Food pictures and videos trigger cue reactivity and craving about as strongly as real food, and cue reactivity predicts eating and weight gain (r = 0.33, 45 reports, n = 3,292) [1]. A picture is not decoration: it adds pull to whatever it shows (grade A).
2. **A good picture of a healthy dish raises its choice.** An appetising picture of a vegetarian dish on a menu raised stated ordering of that dish, because people imagined eating it and expected to enjoy it (n = 742) [2]. Photos placed in school lunch trays raised vegetable selection [3]. Cartoon characters next to fruit and vegetables raised children's selection: 471 paired vs 284 unpaired of 755 selections, a ratio of 1.66 that the authors call an odds ratio [4]. *(Corrected in verification, 2026-12-17: "OR 1.66" was the authors' label for a simple count ratio, not a computed odds ratio.)* Most of this is choice or stated intention, not intake, and none of it is from a meal-plan app (grades B to C).
3. **Photos look healthier and more "real" than cartoons, but no study compared good editorial drawings with photos for adults choosing recipes.** Parents rated snacks with a food photo as healthier than every other condition (no image, food cartoon, cartoon children), and as more suitable and more worth buying than snacks showing cartoon children; visual appeal was the only rating that predicted purchase intention in every condition (n = 800) [5]. *(Corrected in verification, 2026-12-17: the suitability and purchase-intention advantage was shown against cartoon children gardening only, not against the food cartoon.)* That is a packaging study with cartoons, not editorial illustrations. For Nouri's drawn style the honest answer is: no direct evidence either way (grade C for photos > cartoons on perceived healthiness; D for drawings vs photos in recipe apps).
4. **A picture that does not match the food misleads, and the misleading part sticks.** A systematic review of 16 studies found that front-of-pack claims (mainly "natural" claims) and, to a lesser extent, fruit imagery on fruit drinks are associated with higher perceived healthiness and selection and with overestimating juice content [6]. *(Corrected in verification, 2026-12-17: the review attributes these effects mainly to natural claims; fruit imagery only "to some extent".)* Children judged snacks with fruit and vegetable packaging as more like healthy foods [7]. When a food is worse than expected, people mark it down (negative disconfirmation); when expectations are strong, they partly pull the experience toward them (assimilation) [8]. The image must show what the user will actually cook and eat (grades A and C).
5. **The portion in a picture becomes the portion on the plate.** Children shown a 90 g cereal portion on the box served 37% more and ate 63% more cereal than those shown 30 g [9]; a larger serving-suggestion image raised cereal and milk intake in a school dining room [10]. A systematic review of 40 packaging studies found front-of-pack images among the features that changed how much people ate [11]. Screen images of portions predict real portion choice and intake [12]. Pictures must show one real serving (grades A and C).
6. **Show healthy dishes finished and appetising, not as raw ingredients.** People picture healthy foods unprepared (a frozen veggie patty) and unhealthy foods ready to eat; describing the preparation raised preference for healthy dishes on a menu [13]. Prettier presentation tends to raise perceived healthiness and liking [S1, S3]. Attractive presentation raised children's fruit choice but not vegetable intake, so choice is not consumption [14] (grade C).

---

## 1. Do food pictures change choice, healthiness, cooking and adherence?

| Finding | Effect, population, design | Grade | Status | Source |
|---|---|---|---|---|
| Food pictures act like real food on appetite | Food cue reactivity and craving predict eating and weight gain, r = 0.33 (about 11% of variance); visual cues (pictures, videos) had a similar effect size to real food exposure and a stronger one than smells. 69 statistics, 45 reports, n = 3,292 | A | Verified | [1] |
| An appetising picture raises choice of a healthy (vegetarian) dish | Picture on the menu raised stated ordering; mediated by attention to the dish, imagining eating it and anticipated enjoyment. Adding "imagine eating it" text added nothing. Scenario experiment, n = 742 consumers | C | Verified | [2] |
| Photos of vegetables in school lunch trays raised vegetable selection | Field study in elementary school cafeterias, research letter | B− (field) | Secondary (abstract not available in PubMed; numbers not re-read) | [3] |
| Cartoon characters paired with produce raised children's selection | 62% of 755 selections were the paired items vs 38% unpaired (471 vs 284; authors' "odds ratio" 1.66 is this count ratio). Randomised, counterbalanced field experiment at two zoo family nights; real selections, no intake; unit is the selection, not the child | B− (corrected in verification from C: randomised field experiment measuring real selection) | Verified | [4] |
| Recipes with images were rated easier and more helpful | Five recipe styles tested; "with images" rated easier and more helpful; the very detailed text recipe rated hardest. Two online surveys, n = 600 | C | Verified | [15] |
| Pictures linked to text improve attention, recall, comprehension and can change adherence | Pictures closely tied to text "markedly" increased attention and recall; emotional response decides whether behaviour goes up or down; largest benefit in low literacy. Advice: minimise distracting detail, tie each picture to its caption, test with and without | C (narrative review) | Verified | [16] |
| Menu-item images helped an online canteen pre-order with lower-energy swaps | Users wanted images of menu items; swaps were accepted when similar in taste, texture and expected fullness; prompts that felt pushy threatened autonomy. Think-aloud, n = 30 | C (qualitative) | Verified | [17] |
| Food pictures were one of the core features users asked for in a diet app | Focus groups (n = 39) defined "informative, easy, exciting"; core features included food pictures and portion sizes; prototype acceptance "good" (n = 53) | C | Verified | [18] |
| Attractive presentation raises selection, not always intake | Better presentation, adverts and prompts raised fruit selection and intake; vegetable selection did not change and vegetable intake stayed the same or fell. School pilot, n = 107 | C | Verified | [14] |

**What is missing.** No study found tested pictures in a meal plan or recipe app against no pictures on cooking, intake or adherence over weeks. "Pictures raise cooking intention" rests on [2] (imagined eating drives anticipated enjoyment) and [15] (recipes with images feel easier), both C. Adherence to a plan: no evidence (D).

## 2. Photos vs illustrations or drawings

| Finding | Effect, population, design | Grade | Status | Source |
|---|---|---|---|---|
| Photos beat cartoons on perceived healthiness and purchase intention | Food photo vs food cartoon vs cartoon children gardening vs no image on child snacks. Photo rated healthiest of all conditions; photo beat cartoon children on suitability and purchase intention; fruit preferred to vegetables, most with photorealistic pictures. Visual appeal was the only perception that predicted purchase intention in every condition. Online experiment, n = 800 Australian parents | C | Verified | [5] |
| Cartoons can still drive children's choice | See [4]: cartoon animals beside produce raised selection | B− (corrected in verification from C) | Verified | [4] |
| Simple pictures with little distracting detail communicate best | Narrative review across health education; drawings and photos both used; the rule is relevance and simplicity, not realism | C | Verified | [16] |
| Physical presence beats pictures, which beat text | In lab auctions, willingness to pay was highest for real items, lower for pictures and lower again for text | C | Secondary (economics journal, not re-read) | [S4] |

**Reading.** The only direct photo-vs-cartoon comparison [5] is about packaged snacks and child-oriented cartoons, and it measured ratings, not eating. It suggests photos signal "real food" and healthiness more strongly. It says nothing about hand-drawn editorial dish illustrations seen from above, which are closer to recipe-book art than to cartoons. No study found compared the two for recipe choice, trust or cooking. Recognition of foods from drawings vs photos: no food-specific study found (D).

## 3. Accuracy: mismatch and placeholders

| Finding | Effect, population, design | Grade | Status | Source |
|---|---|---|---|---|
| Imagery that over-represents the healthy part misleads | Natural claims most of all, and "to some extent" nutrient claims and fruit imagery, on fruit drinks were associated with higher perceived healthfulness, selection and appeal, and with overestimating juice and underestimating added sugar; disclosures partly corrected this. Systematic review, 16 studies | A (narrative synthesis, mostly online experiments) | Verified | [6] |
| Children read packaging pictures as health information | Fruit and vegetable designs made snacks seem like healthy foods. Matching task, n = 31 children aged 6–8 | C | Verified | [7] |
| Experience that differs from expectation changes liking | Expected and actual liking differed (disconfirmation); liking moved partly toward expectations (incomplete assimilation). Lamb tasting, n = 84; driven by information, not images | C | Verified | [8] |
| Visual cues about a first course change what is chosen next | Soup pictures that looked more or less filling changed energy chosen for the main course, significantly only in restrained eaters. Within-subject online task, n = 126 | C | Verified | [19] |

**Placeholders.** No study found measured the effect of an empty image slot or a generic placeholder in a food app (D). Two indirect points: [1] and [2] imply an empty slot gives up the attention and anticipated-enjoyment benefit; [6] and [7] imply a generic picture that suggests a different or healthier food than the real one is worse than no picture.

## 4. Image quality and "healthy food made attractive"

| Finding | Effect, population, design | Grade | Status | Source |
|---|---|---|---|---|
| Healthy foods are pictured as unprepared; showing them prepared helps | Across image and word sorting and implicit tasks, healthy foods were represented raw and unhealthy ones ready to eat. A menu that emphasised preparation raised preference for healthy dishes, not unhealthy ones | C | Verified | [13] |
| Visual appeal is what drives purchase intention | See [5]: appeal predicted intention in every image condition | C | Verified | [5] |
| Aesthetically appealing food posts raise eating intention | Posts without a celebrity raised eating intention and engagement more than with one, for healthy and unhealthy foods. Online experiment, n = 432 students | C | Verified | [20] |
| Prettier food is judged healthier | Classical aesthetic presentation raised perceived healthiness, through perceived naturalness | C | Secondary (marketing journal, not re-read) | [S1] |
| Attractive pictures steer recipe choice online | In recipe-site experiments, image attractiveness biased which recipe was picked and could be used to steer toward healthier ones | C | Secondary (computing conference, not re-read) | [S2] |
| Art-inspired plating raised liking and willingness to pay | Same salad, different plating | C | Secondary (not re-read) | [S3] |

**Caution.** Appeal works for any food. [1] means highly appetitive close-ups of energy-dense foods add pull toward them, and [20] found appeal raised intention for unhealthy foods too. Nothing found tested image appeal in people at risk of eating disorders. Under the safety boundary (0003), which can only tighten, Nouri should not use "food porn" style close-ups.

## 5. Portion perception from images

| Finding | Effect, population, design | Grade | Status | Source |
|---|---|---|---|---|
| Depicted portion changes self-served portion and intake | 90 g vs 30 g on the box: +37% served, +63% eaten cereal; total energy with milk did not differ. Between-subjects, n = 41 children aged 7–11 | C | Verified | [9] |
| Larger serving-suggestion image raised intake | Children poured and ate more cereal and drank more milk with a larger image, in a school dining room | C | Verified | [10] |
| Packaging images are among the cues that change intake | 40 studies; most packaging features changed intake; front-of-pack images among them. Systematic review | A (heterogeneous lab and field studies) | Verified | [11] |
| Screen images of portions predict real behaviour | Expected satiety and ideal portion judged from screen images predicted real self-served portions and intake; liking did not. n = 30 | C | Verified | [12] |
| Pack pictures exaggerate servings | Front-of-box portions were 65.8% larger than the label serving (158 cereals); exaggerated pictures led to 20% more poured (n = 51) | C | Verified abstract; flagged: a co-author's lab has had many retractions, so this is used only as corroboration of [9]–[11] | [21] |

---

## Implications for Nouri

**Photos vs drawings.** The evidence does not overturn 0011. Pictures clearly help (attention, anticipated enjoyment, recipes feel easier) [1, 2, 15, 16]. Photos may score higher on perceived healthiness than cartoons [5], but no study tested editorial drawings against photos for recipe choice, and drawings avoid two real risks: licence problems and showing a photo of someone else's version of the dish. Keep the drawn, top-down editorial style Daniel chose (grade C that a picture helps; D that drawings and photos differ for this use). If one style is tested later, test drawing vs photo for the same recipe on "would you cook this", not appeal alone [5].

**The must-match rule** (from [6], [7], [8], [9]–[12], [19]; grade A–C):
1. A recipe picture shows that recipe as Nouri's ingredient list makes it: the same main ingredients, no garnish, sauce or side the recipe does not contain, the same cooking state (stew looks like stew, not raw vegetables) [13].
2. The portion shown is one serving of that recipe on an ordinary plate or bowl. Never a larger or "styled" portion [9]–[12].
3. A picture of a different dish is never reused for a recipe. If a recipe has no matching picture, use a neutral, clearly generic category mark (for example a plate outline with the dish type) rather than a picture of another dish (D: inferred from [6], [7]; no placeholder study exists).
4. Shopping classes may use one drawing per class (tomatoes, rice), because the class is generic by nature, but the drawing must show the plain product, not a prepared dish.
5. No appetitive close-ups, glistening "food porn" or exaggerated textures, especially for energy-dense foods; this tightens 0003 and never loosens it [1], [20].

**Where pictures matter most, in order.**
1. **Plan** (the week's meals): highest value. The picture is what makes a meal feel worth eating before it is cooked; anticipated enjoyment drives choice [2], and finished-dish pictures counter "healthy = unprepared" [13].
2. **Swap**: show both dishes side by side at the same size and style. Swaps are accepted when the options look similar in taste, texture and fullness, and pushy prompts backfire [17]; the picture must not make the healthier option look like a smaller or sadder plate [19].
3. **Recipe**: one hero picture; step pictures are optional. Recipes with images feel easier [15]; pictures must sit next to the text they explain [16].
4. **Shop**: lowest. A small class drawing helps recognition and scanning [16], but it does not need dish-level art; text plus a simple icon is enough.

**Gaps (say these plainly).**
- No trial of pictures in a meal-plan or recipe app on cooking, intake or adherence (D).
- No study of editorial drawings vs photos for adults choosing recipes, and none on recognising foods from drawings (D).
- No study of empty image slots or placeholders (D).
- No study of image appeal in people at risk of eating disorders (D).
- No Romanian or Eastern European population in any source.
- Most evidence measures ratings or stated intention, not eating [2], [5], [20]; field evidence is from children's cafeterias [3], [14].
- Because the evidence is thin, Nouri should test on itself: log whether planned meals with a picture are cooked more often than ones without, once pictures roll out in batches.

---

## References

1. Boswell RG, Kober H. Food cue reactivity and craving predict eating and weight gain: a meta-analytic review. Obes Rev. 2016;17(2):159-177. PMID 26644270. DOI 10.1111/obr.12354
2. Fechner D, Karl M, Grün B, Dolnicar S. How can restaurants entice patrons to order environmentally sustainable dishes? Testing new approaches based on hedonic psychology and affective forecasting theory. J Sustain Tour. 2024;32(10):2225-2244. PMID 39372039. DOI 10.1080/09669582.2023.2274283
3. Reicks M, Redden JP, Mann T, Mykerezi E, Vickers Z. Photographs in lunch tray compartments and vegetable consumption among children in elementary school cafeterias. JAMA. 2012;307(8):784-785. PMID 22302602. DOI 10.1001/jama.2012.170 (research letter; no abstract in PubMed; secondary)
4. Karpyn A, Allen M, Marks S, et al. Pairing animal cartoon characters with produce stimulates selection among child zoo visitors. Health Educ Behav. 2017;44(4):581-589. PMID 27866159. DOI 10.1177/1090198116679359
5. Dixon HG, Tran A, Allan MO, Capes HR, Hayward CL. Seeing is believing: how front-of-pack food imagery shapes parents' perceptions of child-oriented snack foods. Appetite. 2025;206:107804. PMID 39645084. DOI 10.1016/j.appet.2024.107804
6. Musicus AA, Jensen ML, Mita C, et al. The relationship between fruit drink front-of-package claims, fruit imagery, and ingredient disclosures and consumer perceptions, intentions, and behavior: a systematic review. J Acad Nutr Diet. 2025;125(10):1557-1582.e4. PMID 39894077. DOI 10.1016/j.jand.2025.01.017
7. Dial LA, Musher-Eizenman DR. Children's evaluations of deceptive packaged foods within a conceptual model of food choice. Appetite. 2026;222:108546. PMID 41864476. DOI 10.1016/j.appet.2026.108546
8. Napolitano F, Braghieri A, Caroprese M, et al. Effect of information about animal welfare, expressed in terms of rearing conditions, on lamb acceptability. Meat Sci. 2007;77(3):431-436. PMID 22061797. DOI 10.1016/j.meatsci.2007.04.008
9. McGale LS, Smits T, Halford JCG, Harrold JA, Boyland EJ. The influence of front-of-pack portion size images on children's serving and intake of cereal. Pediatr Obes. 2020;15(2):e12583. PMID 31747486. DOI 10.1111/ijpo.12583
10. Neyens E, Aerts G, Smits T. The impact of image-size manipulation and sugar content on children's cereal consumption. Appetite. 2015;95:152-157. PMID 26162951. DOI 10.1016/j.appet.2015.07.003
11. Chu R, Tang T, Hetherington MM. The impact of food packaging on measured food intake: a systematic review of experimental, field and naturalistic studies. Appetite. 2021;166:105579. PMID 34197837. DOI 10.1016/j.appet.2021.105579
12. Wilkinson LL, Hinton EC, Fay SH, et al. Computer-based assessments of expected satiety predict behavioural measures of portion-size selection and food intake. Appetite. 2012;59(3):933-938. PMID 22989621. DOI 10.1016/j.appet.2012.09.007
13. Turnwald BP, Fishbach A. Thinking of food: the mental representation of healthy foods as unprepared. Appetite. 2024;200:107510. PMID 38795945. DOI 10.1016/j.appet.2024.107510
14. Erjavec M, Williams S, Viktor S, Marcano-Olivier M. Nudge with caution: targeting fruit and vegetable consumption in primary schools. Eur J Clin Nutr. 2021;75(4):724-727. PMID 33051592. DOI 10.1038/s41430-020-00772-7
15. Lezama-Solano A, Chambers E. Development and validation of a recipe method for doughs. Foods. 2018;7(10):163. PMID 30279364. DOI 10.3390/foods7100163
16. Houts PS, Doak CC, Doak LG, Loscalzo MJ. The role of pictures in improving health communication: a review of research on attention, comprehension, recall, and adherence. Patient Educ Couns. 2006;61(2):173-190. PMID 16122896. DOI 10.1016/j.pec.2005.05.004
17. Breathnach S, Llewellyn CH, Koutoukidis DA, van Rugge CR, Sutherland A, Lally P. Experience of using an online pre-ordering system for a workplace canteen that offers lower-energy swaps: a think-aloud study. Nutrients. 2020;12(12):3878. PMID 33353077. DOI 10.3390/nu12123878
18. Agustina R, Febriyanti E, Putri M, et al. Development and preliminary validity of an Indonesian mobile application for a balanced and sustainable diet for obesity management. BMC Public Health. 2022;22(1):1221. PMID 35725407. DOI 10.1186/s12889-022-13579-x
19. Bulsing PJ, Gutjar S, Zijlstra N, Zandstra EH. High satiety expectations of a first course promote selection of less energy in a main course picture task. Appetite. 2015;87:236-243. PMID 25558023. DOI 10.1016/j.appet.2014.12.218
20. Sajjad A, Pasha FM. Beauty and the beast: an experimental study on the effect of Instagram food posts featuring a celebrity vs. without a celebrity on the eating intention of healthy vs. unhealthy food. BMC Public Health. 2025;25(1):4116. PMID 41286737. DOI 10.1186/s12889-025-25208-4
21. Tal A, Niemann S, Wansink B. Depicted serving size: cereal packaging pictures exaggerate serving sizes and promote overserving. BMC Public Health. 2017;17(1):169. PMID 28166756. DOI 10.1186/s12889-017-4082-5 (correction PMID 28314383; used only as corroboration, see table note)

### Secondary (not in PubMed, not re-read in this session; bibliographic details from memory, DOIs not checked)

- S1. Hagen L. Pretty healthy food: how and when aesthetics enhance perceived healthiness. J Mark. 2021;85(2):129-145. DOI 10.1177/0022242920944384
- S2. Elsweiler D, Trattner C, Harvey M. Exploiting food choice biases for healthier recipe recommendation. Proceedings of ACM SIGIR 2017.
- S3. Michel C, Velasco C, Gatti E, Spence C. A taste of Kandinsky: assessing the influence of the artistic visual presentation of food on the dining experience. Flavour. 2014;3:7. DOI 10.1186/2044-7248-3-7
- S4. Bushong B, King LM, Camerer CF, Rangel A. Pavlovian processes in consumer choice: the physical presence of a good increases willingness-to-pay. Am Econ Rev. 2010;100(4):1556-1571. DOI 10.1257/aer.100.4.1556

### Searched and not used
Food-image recognition with line drawings vs photos (no food-specific hits); placeholders or missing images in apps (none); images in meal-plan apps and adherence (none); a plating-and-vegetable-intake search returned only off-topic papers. The E-utilities API could not be reached from this session (network policy), so the searches used the PubMed connector instead.

# Nouri v2 picture library

One consistent style: gouache-like editorial food illustration, seen from above, warm stone table, light from the top-left, soft shadows to the bottom-right, subtle paper grain. No text or brand marks inside any image.

Rendered previews of everything: `contact.png` in this folder. Generator scripts (to tweak and regenerate): `../gen/dishes.py`, `../gen/groceries.py` (run `python3 dishes.py [name]`, then `node render.js ../img/<name>.svg` to preview).

## Dishes (square, 1:1, 800x800 px, opaque background)

Every dish fills its frame edge to edge (table, napkin and props bleed off the edges), so the images can go straight into cards, heroes and thumbnails with `object-fit: cover`. The focal point is the centre of the main plate or bowl. For tight thumbnails, use it as `object-position`.

| File | What it shows | Aspect | Focal point (x%, y%) |
|---|---|---|---|
| `ciorba-burta.svg` | Ciorbă de burtă: pale creamy soup with tripe strips, a dollop of smântână, fat droplets, in a terracotta-rimmed bowl on a white plate; red hot pepper, garlic bulb and cloves on a linen napkin, bread slice, spoon | 1:1 (800x800) | 47%, 53% |
| `sarmale-mamaliga.svg` | Sarmale cu mămăligă: cabbage rolls in tomato sauce with dill and bay leaf in a terracotta dish; side plate of mămăligă wedges with sour cream, small bowl of smântână, hot pepper, fork | 1:1 (800x800) | 43%, 45% |
| `fasole-tocanita.svg` | Tocăniță de fasole: white beans in brick-red tomato sauce with smoked sausage slices and parsley, cream bowl with blue band; red onion half, bread slice, green pepper, spoon | 1:1 (800x800) | 47%, 51% |
| `pastrav-legume.svg` | Păstrăv la grătar cu legume: whole grilled trout with char marks, lemon slices and dill on an oval platter with grilled zucchini rounds and cherry tomatoes; lemon slice, fork and knife | 1:1 (800x800) | 52%, 48% |
| `salata-vinete.svg` | Salată de vinete: creamy aubergine spread swirled on a blue-rimmed plate with diced red onion, olive oil and parsley; whole aubergine, toasts on a board (one spread), tomato slices, knife | 1:1 (800x800) | 48%, 47% |
| `ovaz-iaurt-fructe.svg` | Ovăz cu iaurt și fructe: oat bowl in speckled stoneware with yogurt, strawberries, blueberries, banana slices, almond flakes; honey pot with dipper, loose berries, spoon | 1:1 (800x800) | 46%, 53% |
| `omleta-legume.svg` | Omletă cu legume: folded golden omelette with peppers, tomato and greens peeking out, chives on top; side salad (lettuce, tomato, cucumber) on a blue-rimmed plate; cherry tomatoes on the vine, toast, fork | 1:1 (800x800) | 47%, 51% |
| `papanasi.svg` | Papanași (treat): fried doughnut ring and ball covered with smântână and sour-cherry jam, dusted with sugar, on a white plate; cherries, napkin, fork | 1:1 (800x800) | 49%, 55% |
| `supa-crema.svg` | Supă cremă de legume: orange vegetable cream soup with cream spiral, croutons, pumpkin seeds and parsley in a charcoal stoneware bowl; carrots with tops, bread slice, spoon | 1:1 (800x800) | 46%, 53% |
| `pui-orez.svg` | Pui cu orez: two roast chicken drumsticks on a mound of rice with carrot bits and parsley, thyme, lemon slice; fork, knife, napkin | 1:1 (800x800) | 45%, 55% |
| `zacusca-paine.svg` | Zacuscă pe pâine: three bread slices spread with chunky red-orange zacuscă on a wooden board; open jar of zacuscă, gold lid on a gingham cloth, hot pepper, garlic clove, knife with zacuscă | 1:1 (800x800) | 50%, 57% |

## Groceries (square, 1:1, 400x400 px, transparent background)

Product-style, front three-quarter view, the same light and grain as the dishes, with a soft ground shadow. They sit well on white or on light cards. Use at 40 to 120 px in shopping-list rows.

| File | What it shows | Aspect |
|---|---|---|
| `oua.svg` | Eggs: three eggs (brown, white, tan), soft ground shadow | 1:1 (400x400), transparent |
| `lapte.svg` | Milk: gable-top carton, white with blue wave band, no text | 1:1 (400x400), transparent |
| `paine.svg` | Bread: round rustic loaf with two scores and flour dust | 1:1 (400x400), transparent |
| `mere.svg` | Apples: two red apples, one with a leaf | 1:1 (400x400), transparent |
| `rosii.svg` | Tomatoes: three tomatoes on the vine | 1:1 (400x400), transparent |
| `ceapa.svg` | Onions: two yellow onions | 1:1 (400x400), transparent |
| `orez.svg` | Rice: kraft stand-up bag with window showing rice, a few spilled grains, blank green label | 1:1 (400x400), transparent |
| `iaurt.svg` | Yogurt: white cup with blue band, foil lid peeled back | 1:1 (400x400), transparent |
| `branza.svg` | Cheese: block of telemea (white brined cheese) with a cut slice on paper | 1:1 (400x400), transparent |
| `ulei.svg` | Sunflower oil: bottle of golden oil, yellow cap, green label with a sunflower, no text | 1:1 (400x400), transparent |

## Notes for screen builders

- Use them as `<img src="img/<name>.svg">` (this is the safest way). If you inline them, each file prefixes its own ids (`cb-`, `sm-`, and so on), so they do not collide.
- The files use SVG filters (for grain and a painted edge), so the first paint costs a little CPU. Keep it to roughly 12 or fewer large images visible at once. If a screen feels slow, rasterise to PNG/WebP.
- Sizes: most dishes are 50 to 260 KB. `fasole-tocanita.svg` is about 370 KB.

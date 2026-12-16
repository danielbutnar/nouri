// Dishes and recipes from mockup A's prototype (DCLogic `dishes()`), with
// every ingredient also given in grams. Gram weights of pieces, spoons and
// slices are demo estimates until the knowledge base's portion table (0005).
import 'package:engine/engine.dart';

const _dishes = <Dish>[
  Dish(
    id: 'ciorba',
    name: 'Ciorbă de burtă',
    subtitle: 'Tripe soup with smântână and garlic',
    picture: 'ciorba-burta',
    minutes: 150,
    level: Level.slowCook,
    perPortion: NutrientRanges(kcal: NumberRange(430, 520), proteinGrams: NumberRange(26, 32)),
  ),
  Dish(
    id: 'sarmale',
    name: 'Sarmale cu mămăligă',
    subtitle: 'Cabbage rolls, polenta and smântână',
    picture: 'sarmale-mamaliga',
    minutes: 180,
    level: Level.weekend,
    perPortion: NutrientRanges(kcal: NumberRange(610, 740), proteinGrams: NumberRange(28, 34)),
  ),
  Dish(
    id: 'fasole',
    name: 'Tocăniță de fasole',
    subtitle: 'White beans, tomato and smoked sausage',
    picture: 'fasole-tocanita',
    minutes: 45,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(520, 640), proteinGrams: NumberRange(24, 30)),
  ),
  Dish(
    id: 'pastrav',
    name: 'Păstrăv la grătar',
    subtitle: 'Grilled trout, zucchini and tomatoes',
    picture: 'pastrav-legume',
    minutes: 30,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(410, 500), proteinGrams: NumberRange(34, 40)),
  ),
  Dish(
    id: 'vinete',
    name: 'Salată de vinete',
    subtitle: 'Smoky aubergine spread with onion',
    picture: 'salata-vinete',
    minutes: 40,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(280, 360), proteinGrams: NumberRange(5, 8)),
  ),
  Dish(
    id: 'ovaz',
    name: 'Ovăz cu iaurt și fructe',
    subtitle: 'Oats, yogurt, berries and almonds',
    picture: 'ovaz-iaurt-fructe',
    minutes: 5,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(380, 450), proteinGrams: NumberRange(16, 20)),
  ),
  Dish(
    id: 'omleta',
    name: 'Omletă cu legume',
    subtitle: 'Folded omelette, peppers and greens',
    picture: 'omleta-legume',
    minutes: 15,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(350, 420), proteinGrams: NumberRange(20, 24)),
  ),
  Dish(
    id: 'papanasi',
    name: 'Papanași',
    subtitle: 'A Sunday treat with sour cherry jam',
    picture: 'papanasi',
    minutes: 40,
    level: Level.medium,
    perPortion: NutrientRanges(kcal: NumberRange(520, 640), proteinGrams: NumberRange(14, 18)),
  ),
  Dish(
    id: 'supa',
    name: 'Supă cremă de legume',
    subtitle: 'Carrot and pumpkin cream with croutons',
    picture: 'supa-crema',
    minutes: 35,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(260, 330), proteinGrams: NumberRange(6, 9)),
  ),
  Dish(
    id: 'pui',
    name: 'Pui cu orez',
    subtitle: 'Roast drumsticks on herbed rice',
    picture: 'pui-orez',
    minutes: 50,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(590, 700), proteinGrams: NumberRange(36, 42)),
  ),
  Dish(
    id: 'zacusca',
    name: 'Zacuscă pe pâine',
    subtitle: 'Homemade zacuscă on country bread',
    picture: 'zacusca-paine',
    minutes: 5,
    level: Level.easy,
    perPortion: NutrientRanges(kcal: NumberRange(300, 380), proteinGrams: NumberRange(7, 10)),
  ),
];

/// Every demo dish, by id.
final Map<String, Dish> demoDishes = {for (final d in _dishes) d.id: d};

/// An ingredient line; [food] is its food-list id (engine food/taxonomy_data.dart),
/// which food preferences are checked against.
Ingredient _i(
  String id,
  String name,
  String nameEn,
  double value,
  Unit unit,
  double grams, {
  required String food,
  bool home = false,
}) =>
    Ingredient(id: id, name: name, nameEn: nameEn, amount: Amount(value, unit), grams: grams, atHome: home, food: food);

/// Every demo recipe, by dish id. All are written for 3 servings.
final Map<String, Recipe> demoRecipes = {
  'ciorba': Recipe(
    dishId: 'ciorba',
    alsoContains: const ['bay-leaf', 'ciorba-de-burta'],
    servings: 3,
    ingredients: [
      _i('burta', 'Burtă de vită', 'cleaned tripe', 600, Unit.g, 600, food: 'beef-tripe'),
      _i('smantana', 'Smântână 20%', '', 200, Unit.g, 200, food: 'sour-cream'),
      _i('oua', 'Gălbenușuri', 'egg yolks', 2, Unit.piece, 36, food: 'chicken-egg', home: true),
      _i('usturoi', 'Usturoi', 'garlic', 4, Unit.clove, 20, food: 'garlic', home: true),
      _i('morcovi', 'Morcovi', 'carrots', 2, Unit.piece, 160, food: 'carrot', home: true),
      _i('otet', 'Oțet', 'vinegar', 2, Unit.tbsp, 30, food: 'vinegar', home: true),
    ],
    steps: const [
      RecipeStep('Simmer the tripe with carrots and a bay leaf until tender.', timerMinutes: 120),
      RecipeStep('Cut the tripe into thin strips and strain the broth.'),
      RecipeStep('Whisk the yolks with smântână, then temper with a ladle of hot broth.'),
      RecipeStep('Stir it back into the pot off the heat. Season with garlic and vinegar.'),
    ],
  ),
  'sarmale': Recipe(
    dishId: 'sarmale',
    alsoContains: const ['tomato', 'dill', 'black-pepper', 'sarmale'],
    servings: 3,
    ingredients: [
      _i('varza', 'Varză murată', 'sour cabbage leaves', 18, Unit.piece, 540, food: 'sauerkraut'),
      _i('carne', 'Carne tocată', 'minced pork', 500, Unit.g, 500, food: 'pork-mince'),
      _i('orez', 'Orez', 'rice', 80, Unit.g, 80, food: 'rice', home: true),
      _i('ceapa', 'Ceapă', 'onion', 1, Unit.piece, 150, food: 'onion', home: true),
      _i('malai', 'Mălai', 'cornmeal', 300, Unit.g, 300, food: 'cornmeal', home: true),
      _i('smantana', 'Smântână', '', 150, Unit.g, 150, food: 'sour-cream'),
    ],
    steps: const [
      RecipeStep('Mix the meat with rice, onion and pepper.'),
      RecipeStep('Roll a spoonful in each cabbage leaf.'),
      RecipeStep('Layer in the pot with tomato and dill. Cover with water.'),
      RecipeStep('Bake covered, low and slow.', timerMinutes: 150),
      RecipeStep('Stir the cornmeal into boiling salted water for the mămăligă.', timerMinutes: 20),
    ],
  ),
  'fasole': Recipe(
    dishId: 'fasole',
    alsoContains: const ['thyme', 'parsley', 'fasole-cu-carnati'],
    servings: 3,
    ingredients: [
      _i('fasole', 'Fasole albă fiartă', 'cooked white beans', 600, Unit.g, 600, food: 'white-beans', home: true),
      _i('carnati', 'Cârnați afumați', 'smoked sausage', 250, Unit.g, 250, food: 'smoked-sausage'),
      _i('ceapa', 'Ceapă', 'onions', 2, Unit.piece, 300, food: 'onion', home: true),
      _i('rosii', 'Roșii', 'tomatoes', 400, Unit.g, 400, food: 'tomato'),
      _i('pasta-tomate', 'Pastă de tomate', 'tomato paste', 2, Unit.tbsp, 30, food: 'tomato-paste', home: true),
      _i('ulei', 'Ulei', 'sunflower oil', 30, Unit.ml, 30, food: 'sunflower-oil', home: true),
    ],
    steps: const [
      RecipeStep('Soften the chopped onions in the oil, about 8 minutes.', timerMinutes: 8),
      RecipeStep('Add the sliced sausage and brown it lightly.', timerMinutes: 5),
      RecipeStep('Stir in the tomatoes and the paste. Simmer until it thickens.', timerMinutes: 10),
      RecipeStep('Add the beans, a splash of water and the thyme. Simmer gently.', timerMinutes: 15),
      RecipeStep('Finish with parsley. Serve with bread and pickles.'),
    ],
  ),
  'pastrav': Recipe(
    dishId: 'pastrav',
    servings: 3,
    ingredients: [
      _i('pastrav', 'Păstrăv', 'whole trout', 2, Unit.piece, 700, food: 'trout'),
      _i('dovlecei', 'Dovlecei', 'zucchini', 400, Unit.g, 400, food: 'courgette'),
      _i('rosii-cherry', 'Roșii cherry', '', 250, Unit.g, 250, food: 'cherry-tomato'),
      _i('lamaie', 'Lămâie', 'lemon', 1, Unit.piece, 100, food: 'lemon', home: true),
      _i('marar', 'Mărar', 'dill', 10, Unit.g, 10, food: 'dill'),
      _i('ulei', 'Ulei', '', 20, Unit.ml, 20, food: 'sunflower-oil', home: true),
    ],
    steps: const [
      RecipeStep('Heat the grill pan until very hot.'),
      RecipeStep('Oil and salt the trout, fill with lemon and dill.'),
      RecipeStep('Grill 6 minutes on each side.', timerMinutes: 12),
      RecipeStep('Grill the zucchini rounds and tomatoes alongside.', timerMinutes: 6),
    ],
  ),
  'vinete': Recipe(
    dishId: 'vinete',
    alsoContains: const ['salata-de-vinete'],
    servings: 3,
    ingredients: [
      _i('vinete', 'Vinete', 'aubergines', 1000, Unit.g, 1000, food: 'aubergine'),
      _i('ceapa-rosie', 'Ceapă roșie', 'red onion', 1, Unit.piece, 120, food: 'red-onion', home: true),
      _i('ulei', 'Ulei', '', 60, Unit.ml, 60, food: 'sunflower-oil', home: true),
      _i('paine', 'Pâine', 'bread', 6, Unit.slice, 180, food: 'white-bread'),
      _i('rosii', 'Roșii', 'tomatoes', 2, Unit.piece, 240, food: 'tomato'),
    ],
    steps: const [
      RecipeStep('Char the aubergines whole over a flame until soft.', timerMinutes: 20),
      RecipeStep('Peel and drain them in a colander.', timerMinutes: 10),
      RecipeStep('Chop with a wooden knife, then whisk in the oil.'),
      RecipeStep('Fold in the onion and salt. Serve on toast.'),
    ],
  ),
  'ovaz': Recipe(
    dishId: 'ovaz',
    alsoContains: const ['almonds'],
    servings: 3,
    ingredients: [
      _i('ovaz', 'Fulgi de ovăz', 'oats', 150, Unit.g, 150, food: 'oats', home: true),
      _i('iaurt', 'Iaurt grecesc', 'yogurt', 450, Unit.g, 450, food: 'greek-yogurt'),
      _i('fructe', 'Fructe de pădure', 'berries', 200, Unit.g, 200, food: 'berries'),
      _i('banana', 'Banană', '', 1, Unit.piece, 120, food: 'banana'),
      _i('miere', 'Miere', 'honey', 2, Unit.tbsp, 42, food: 'honey', home: true),
    ],
    steps: const [
      RecipeStep('Spoon the oats into bowls.'),
      RecipeStep('Top with yogurt, berries and banana.'),
      RecipeStep('Finish with honey and almonds.'),
    ],
  ),
  'omleta': Recipe(
    dishId: 'omleta',
    servings: 3,
    ingredients: [
      _i('oua', 'Ouă', 'eggs', 6, Unit.piece, 360, food: 'chicken-egg'),
      _i('ardei', 'Ardei', 'peppers', 1, Unit.piece, 150, food: 'bell-pepper'),
      _i('rosii', 'Roșii', 'tomatoes', 2, Unit.piece, 240, food: 'tomato'),
      _i('branza', 'Telemea', '', 90, Unit.g, 90, food: 'telemea'),
      _i('ulei', 'Ulei', '', 15, Unit.ml, 15, food: 'sunflower-oil', home: true),
    ],
    steps: const [
      RecipeStep('Whisk the eggs with a pinch of salt.'),
      RecipeStep('Soften the peppers in a little oil.', timerMinutes: 4),
      RecipeStep('Pour in the eggs and cook gently.', timerMinutes: 3),
      RecipeStep('Add tomato and telemea, then fold.'),
    ],
  ),
  'papanasi': Recipe(
    dishId: 'papanasi',
    alsoContains: const ['sour-cherry', 'sunflower-oil', 'papanasi'],
    servings: 3,
    ingredients: [
      _i('branza-vaci', 'Brânză de vaci', 'curd cheese', 500, Unit.g, 500, food: 'cottage-cheese'),
      _i('oua', 'Ouă', 'eggs', 2, Unit.piece, 120, food: 'chicken-egg'),
      _i('faina', 'Făină', 'flour', 150, Unit.g, 150, food: 'wheat-flour', home: true),
      _i('smantana', 'Smântână', '', 200, Unit.g, 200, food: 'sour-cream'),
      _i('dulceata', 'Dulceață de vișine', 'jam', 150, Unit.g, 150, food: 'jam', home: true),
    ],
    steps: const [
      RecipeStep('Mix curd, eggs and flour into a soft dough.'),
      RecipeStep('Shape rings and small balls.'),
      RecipeStep('Fry until golden, turning once.', timerMinutes: 8),
      RecipeStep('Serve with smântână and jam.'),
    ],
  ),
  'supa': Recipe(
    dishId: 'supa',
    alsoContains: const ['croutons', 'cream-soup'],
    servings: 3,
    ingredients: [
      _i('morcovi', 'Morcovi', 'carrots', 500, Unit.g, 500, food: 'carrot', home: true),
      _i('dovleac', 'Dovleac', 'pumpkin', 400, Unit.g, 400, food: 'pumpkin'),
      _i('ceapa', 'Ceapă', '', 1, Unit.piece, 150, food: 'onion', home: true),
      _i('smantana', 'Smântână', '', 100, Unit.g, 100, food: 'sour-cream'),
      _i('seminte', 'Semințe de dovleac', '', 30, Unit.g, 30, food: 'pumpkin-seeds', home: true),
    ],
    steps: const [
      RecipeStep('Soften the onion, add the vegetables and water.', timerMinutes: 5),
      RecipeStep('Simmer until tender.', timerMinutes: 20),
      RecipeStep('Blend smooth and stir in the smântână.'),
      RecipeStep('Top with croutons and seeds.'),
    ],
  ),
  'pui': Recipe(
    dishId: 'pui',
    alsoContains: const ['parsley'],
    servings: 3,
    ingredients: [
      _i('pui', 'Pulpe de pui', 'drumsticks', 6, Unit.piece, 900, food: 'chicken-legs'),
      _i('orez', 'Orez', 'rice', 300, Unit.g, 300, food: 'rice', home: true),
      _i('morcov', 'Morcov', 'carrot', 1, Unit.piece, 80, food: 'carrot', home: true),
      _i('cimbru', 'Cimbru', 'thyme', 3, Unit.sprig, 3, food: 'thyme'),
      _i('lamaie', 'Lămâie', '', 1, Unit.piece, 100, food: 'lemon', home: true),
    ],
    steps: const [
      RecipeStep('Season the drumsticks with thyme and lemon.'),
      RecipeStep('Roast at 200 °C.', timerMinutes: 40),
      RecipeStep('Cook the rice with diced carrot.', timerMinutes: 18),
      RecipeStep('Serve the chicken on the rice with parsley.'),
    ],
  ),
  'zacusca': Recipe(
    dishId: 'zacusca',
    servings: 3,
    ingredients: [
      _i('zacusca', 'Zacuscă', '', 1, Unit.jar, 314, food: 'zacusca', home: true),
      _i('paine', 'Pâine de casă', '', 6, Unit.slice, 180, food: 'white-bread'),
      _i('usturoi', 'Usturoi', 'garlic', 1, Unit.clove, 5, food: 'garlic', home: true),
    ],
    steps: const [
      RecipeStep('Toast the bread.', timerMinutes: 3),
      RecipeStep('Rub with garlic.'),
      RecipeStep('Spread the zacuscă thickly.'),
    ],
  ),
};

// The food list Nouri ships: common foods in Romania and Europe, in groups,
// subgroups and single foods, with Romanian and English names, aliases for
// search and links to the EU's 14 allergens (Regulation 1169/2011 Annex II,
// the list 0008 tags recipes with) plus lactose.
//
// Ids are stable: people's choices are stored by id, so an id is never
// renamed or reused once shipped. Add new foods with new ids.
//
// Allergen links mark what a food is or always contains. Products vary
// (sulphites in dried fruit, milk in chocolate, celery in stock cubes), so
// the app tells people with an allergy to keep reading labels; these links
// are not a label.
//
// Sources for what counts as which allergen: Regulation (EU) 1169/2011
// Annex II (cereals with gluten include oats, spelt and kamut; "nuts" are
// almonds, hazelnuts, walnuts, cashews, pecans, Brazil nuts, pistachios and
// macadamias, so pine nuts and coconut are not among them).
import 'allergens.dart';
import 'taxonomy.dart';

const _gluten = Allergen.gluten;
const _crust = Allergen.crustaceans;
const _eggs = Allergen.eggs;
const _fish = Allergen.fish;
const _peanuts = Allergen.peanuts;
const _soy = Allergen.soy;
const _milk = Allergen.milk;
const _nuts = Allergen.treeNuts;
const _celery = Allergen.celery;
const _mustard = Allergen.mustard;
const _sesame = Allergen.sesame;
const _sulph = Allergen.sulphites;
const _lupin = Allergen.lupin;
const _moll = Allergen.molluscs;
const _lactose = Allergen.lactose;

/// Foods whose allergens vary by brand and recipe, so their allergen links
/// are only what they always carry (`FoodTaxonomy.allergensVary`): stock
/// cubes and powders (wheat, milk, soy, mustard and celery are common in
/// them), cured meats and sausages (milk protein, soy, mustard, gluten and
/// celery are common), bread and bakery, cakes and biscuits, chocolate bars,
/// breakfast cereals, and ready sauces and spice mixes. A group covers every
/// food below it. Independent review of phase 3, finding 9: the stock cube
/// declared only celery and the smoked sausage nothing. Its independent
/// review added the other composite shop foods whose recipe varies by brand
/// (ready sauces and spreads, filled or egg pasta, processed cheese, ice
/// cream, margarine (often with whey or buttermilk), plant drinks (oat:
/// gluten unless labelled), chips and ready mash, and every ready dish).
const labelCheckFoodIds = {
  'stock-cube',
  'baked-beans',
  'hummus',
  'falafel',
  'egg-noodles',
  'lasagne',
  'gnocchi',
  'fries',
  'mashed-potato',
  'processed-cheese',
  'fruit-yogurt',
  'ice-cream',
  'marzipan',
  'hazelnut-spread',
  'margarine',
  'horseradish-sauce',
  'mujdei',
  'zacusca',
  'ajvar',
  'tzatziki',
  'hot-chocolate',
  'plant-drinks',
  'dishes',
  'curry-powder',
  'cured-meat',
  'bread',
  'breakfast-cereals',
  'cakes',
  'dark-chocolate',
  'milk-chocolate',
  'white-chocolate',
  'mayonnaise',
  'ketchup',
  'mustard',
  'soy-sauce',
  'pesto',
  'bechamel',
  'surimi',
  'fish-fingers',
};

/// What a label-check food ([labelCheckFoodIds], or a food below a
/// label-check group) MAY carry, by brand or recipe, on top of what it
/// always carries: the allergens whose avoiders Nouri does not plan the dish
/// for (independent review of phase 3, 2026-12-17: refusing every
/// label-check dish to every avoider left a peanut avoider 24 of 67 mains
/// and a two-week plan of one dish). The nearest entry up the food's groups
/// applies; a label-check food with no entry (and every food not in the
/// list) may carry any allergen, failing closed. Milk brings lactose.
///
/// Judgement, grade C (a Nouri choice, generous on purpose: an allergen is
/// listed whenever a common product of that kind can hold it as an
/// ingredient, so an avoider of it never gets the dish). Sources: the EU
/// list itself (Regulation (EU) 1169/2011 Annex II, which also names wheat
/// in soy sauce and mustard seed as allergens wherever used), and the
/// ingredient patterns already recorded for [labelCheckFoodIds] above
/// (stock cubes: wheat, milk, soy, mustard and celery; cured meats: milk
/// protein, soy, mustard, gluten and celery). Added on judgement: eggs and
/// sulphites in stock cubes, sauces and cured meats (egg white as a binder;
/// sulphite preservatives and wine vinegar); gluten in mustard, ketchup and
/// mayonnaise (wheat flour or starch, malt vinegar); peanuts and tree nuts
/// in curry powder (ground spices have been recalled for undeclared peanut
/// and almond); tree nuts in cured meats (pistachio mortadella, nut
/// salami); seeds, nuts, lupin flour, milk, eggs and soy in bread and
/// bakery. What no entry lists is never taken as safe by the label: the
/// recipe screen still tells the cook to check every label-check food
/// (`RecipeLibrary.labelCheckNote`), and precautionary "may contain"
/// traces, which no ingredient list shows, are the label's to say. Not
/// modelled, so left at "any allergen": ready dishes, breakfast cereals,
/// spreads, pesto, hummus, falafel, plant drinks and the other label-check
/// foods no launch recipe uses yet. Sources and judgement:
/// docs/phases/phase-3-food-data.md, "Label-check foods: what each may carry".
const labelCheckMayCarry = <String, Set<Allergen>>{
  'stock-cube': {_gluten, _milk, _eggs, _soy, _celery, _mustard, _sulph},
  'curry-powder': {_mustard, _celery, _gluten, _peanuts, _nuts, _sulph},
  'mayonnaise': {_eggs, _mustard, _milk, _soy, _gluten, _celery, _sulph},
  'mustard': {_mustard, _gluten, _celery, _eggs, _sulph},
  'ketchup': {_celery, _mustard, _gluten, _sulph},
  'soy-sauce': {_soy, _gluten, _sulph},
  // Cured meats and sausages: the group, and the three the launch recipes use.
  'cured-meat': {_milk, _eggs, _soy, _gluten, _mustard, _celery, _sulph, _nuts, _sesame},
  'bacon': {_milk, _eggs, _soy, _gluten, _mustard, _celery, _sulph},
  'ham': {_milk, _eggs, _soy, _gluten, _mustard, _celery, _sulph},
  'smoked-sausage': {_milk, _eggs, _soy, _gluten, _mustard, _celery, _sulph},
  'bread': {_gluten, _milk, _eggs, _soy, _sesame, _nuts, _peanuts, _lupin, _mustard, _sulph},
  'cakes': {_gluten, _milk, _eggs, _soy, _sesame, _nuts, _peanuts, _lupin, _sulph},
  'dark-chocolate': {_milk, _soy, _nuts, _peanuts, _gluten, _eggs, _sesame},
  'milk-chocolate': {_milk, _soy, _nuts, _peanuts, _gluten, _eggs, _sesame},
  'white-chocolate': {_milk, _soy, _nuts, _peanuts, _gluten, _eggs, _sesame},
};

class _Seed {
  const _Seed(this.id, this.ro, this.en, this.aka, this.allergens, this.not, this.has, this.children);

  final String id;
  final String ro;
  final String en;
  final String aka;
  final Set<Allergen> allergens;
  final Set<Allergen> not;
  final List<String> has;
  final List<_Seed> children;
}

/// A group or subgroup with its children.
_Seed _g(
  String id,
  String ro,
  String en,
  List<_Seed> children, {
  String aka = '',
  Set<Allergen> a = const {},
  Set<Allergen> not = const {},
}) => _Seed(id, ro, en, aka, a, not, const [], children);

/// A single food. [aka]: search aliases separated by `|`; [a]: allergens;
/// [not]: inherited allergens it does not carry; [has]: foods it is made of.
_Seed _i(
  String id,
  String ro,
  String en, {
  String aka = '',
  Set<Allergen> a = const {},
  Set<Allergen> not = const {},
  List<String> has = const [],
}) => _Seed(id, ro, en, aka, a, not, has, const []);

Iterable<FoodNode> _flatten(_Seed seed, String? parent, int depth) sync* {
  final level = seed.children.isEmpty && depth > 0
      ? FoodLevel.item
      : depth == 0
      ? FoodLevel.group
      : FoodLevel.subgroup;
  yield FoodNode(
    id: seed.id,
    nameRo: seed.ro,
    nameEn: seed.en,
    level: level,
    parentId: parent,
    aliases: [
      for (final alias in seed.aka.split('|'))
        if (alias.trim().isNotEmpty) alias.trim(),
    ],
    allergens: seed.allergens,
    notAllergens: seed.not,
    contains: seed.has,
  );
  for (final child in seed.children) {
    yield* _flatten(child, seed.id, depth + 1);
  }
}

/// Every node of the standard list, parents before children.
final List<FoodNode> standardFoodNodes = [for (final group in _groups) ..._flatten(group, null, 0)];

final _groups = <_Seed>[
  _g('vegetables', 'Legume', 'Vegetables', aka: 'zarzavat|verdeturi|veggies', [
    _g('leafy-greens', 'Salate și frunze verzi', 'Salad leaves and greens', aka: 'salata verde|frunze', [
      _i('lettuce', 'Salată verde', 'Lettuce', aka: 'laptuca|salata'),
      _i('iceberg', 'Salată iceberg', 'Iceberg lettuce'),
      _i('lambs-lettuce', 'Fetică', "Lamb's lettuce", aka: 'valeriana|salata fetica|corn salad'),
      _i('rocket', 'Rucola', 'Rocket', aka: 'arugula|rucola'),
      _i('spinach', 'Spanac', 'Spinach'),
      _i('chard', 'Mangold', 'Swiss chard', aka: 'sfecla de frunze'),
      _i('sorrel', 'Măcriș', 'Sorrel'),
      _i('nettles', 'Urzici', 'Nettles', aka: 'urzica'),
      _i('orache', 'Lobodă', 'Orache', aka: 'loboda'),
      _i('purslane', 'Iarbă grasă', 'Purslane', aka: 'portulaca'),
      _i('watercress', 'Năsturel', 'Watercress'),
      _i('endive', 'Andive', 'Endive', aka: 'cicoare|radicchio'),
    ]),
    _g('cabbages', 'Varză și crucifere', 'Cabbages and brassicas', aka: 'crucifere|brassica', [
      _i('white-cabbage', 'Varză albă', 'White cabbage', aka: 'varza|cabbage'),
      _i('red-cabbage', 'Varză roșie', 'Red cabbage'),
      _i('sauerkraut', 'Varză murată', 'Sauerkraut', aka: 'varza acra|sour cabbage'),
      _i('savoy-cabbage', 'Varză creață', 'Savoy cabbage'),
      _i('cauliflower', 'Conopidă', 'Cauliflower'),
      _i('broccoli', 'Broccoli', 'Broccoli'),
      _i('brussels-sprouts', 'Varză de Bruxelles', 'Brussels sprouts'),
      _i('kohlrabi', 'Gulie', 'Kohlrabi', aka: 'gulii'),
      _i('kale', 'Kale', 'Kale', aka: 'varza kale'),
      _i('chinese-cabbage', 'Varză chinezească', 'Chinese cabbage', aka: 'pak choi|bok choy'),
    ]),
    _g('roots', 'Rădăcinoase', 'Root vegetables', aka: 'radacini', [
      _i('carrot', 'Morcov', 'Carrot', aka: 'morcovi|carrots'),
      _i('parsnip', 'Păstârnac', 'Parsnip'),
      _i('parsley-root', 'Rădăcină de pătrunjel', 'Parsley root', aka: 'patrunjel radacina'),
      _i('celeriac', 'Țelină rădăcină', 'Celeriac', aka: 'telina|celery root', a: {_celery}),
      _i('beetroot', 'Sfeclă roșie', 'Beetroot', aka: 'sfecla|beets'),
      _i('turnip', 'Nap', 'Turnip', aka: 'napi'),
      _i('radish', 'Ridichi', 'Radish', aka: 'ridiche|ridichi de luna'),
      _i('black-radish', 'Ridiche neagră', 'Black radish'),
      _i('horseradish', 'Hrean', 'Horseradish'),
      _i('jerusalem-artichoke', 'Topinambur', 'Jerusalem artichoke', aka: 'nap porcesc'),
      _i('ginger-root', 'Ghimbir proaspăt', 'Fresh ginger', aka: 'ghimbir'),
    ]),
    _g('potatoes', 'Cartofi', 'Potatoes', aka: 'cartof|barabule', [
      _i('potato', 'Cartofi', 'Potatoes', aka: 'cartof'),
      _i('new-potatoes', 'Cartofi noi', 'New potatoes'),
      _i('sweet-potato', 'Cartofi dulci', 'Sweet potato', aka: 'batat'),
      _i('fries', 'Cartofi prăjiți', 'Chips', aka: 'french fries|fries|cartofi pai'),
      _i('mashed-potato', 'Piure de cartofi', 'Mashed potato', aka: 'piure', a: {_milk, _lactose}, has: ['potato']),
    ]),
    _g('alliums', 'Ceapă, usturoi și praz', 'Onions, garlic and leeks', aka: 'ceapa|usturoi', [
      _i('onion', 'Ceapă', 'Onion', aka: 'ceapa galbena|onions'),
      _i('red-onion', 'Ceapă roșie', 'Red onion'),
      _i('spring-onion', 'Ceapă verde', 'Spring onion', aka: 'scallion|green onion'),
      _i('shallot', 'Șalotă', 'Shallot', aka: 'salota'),
      _i('garlic', 'Usturoi', 'Garlic'),
      _i('green-garlic', 'Usturoi verde', 'Green garlic'),
      _i('wild-garlic', 'Leurdă', 'Wild garlic', aka: 'leurda|ramsons'),
      _i('leek', 'Praz', 'Leek'),
      _i('chives', 'Arpagic', 'Chives', aka: 'arpagic verde'),
    ]),
    _g('fruiting-vegetables', 'Roșii, ardei și dovlecei', 'Tomatoes, peppers and squash', aka: 'legume fruct', [
      _i('tomato', 'Roșii', 'Tomatoes', aka: 'rosie|tomata|tomato'),
      _i('cherry-tomato', 'Roșii cherry', 'Cherry tomatoes'),
      _i('green-tomato', 'Gogonele', 'Green tomatoes', aka: 'rosii verzi'),
      _i('bell-pepper', 'Ardei gras', 'Bell pepper', aka: 'ardei|capsicum|pepper'),
      _i('kapia-pepper', 'Ardei kapia', 'Kapia pepper', aka: 'ardei copt|ardei rosu'),
      _i('chili-pepper', 'Ardei iute', 'Chilli pepper', aka: 'chili|hot pepper|jalapeno'),
      _i('aubergine', 'Vinete', 'Aubergine', aka: 'vanata|eggplant'),
      _i('courgette', 'Dovlecei', 'Courgette', aka: 'dovlecel|zucchini'),
      _i('pumpkin', 'Dovleac', 'Pumpkin', aka: 'bostan|butternut|squash'),
      _i('cucumber', 'Castraveți', 'Cucumber', aka: 'castravete'),
      _i('okra', 'Bame', 'Okra'),
      _i('sweetcorn', 'Porumb dulce', 'Sweetcorn', aka: 'porumb boabe|corn'),
    ]),
    _g('pods', 'Păstăi și mazăre verde', 'Green beans and peas', [
      _i('green-beans', 'Fasole verde', 'Green beans', aka: 'pastai|fasole pastai'),
      _i('peas', 'Mazăre verde', 'Peas', aka: 'mazare'),
      _i('broad-beans', 'Bob', 'Broad beans', aka: 'fava'),
      _i('mangetout', 'Mazăre dulce', 'Mangetout', aka: 'snow peas'),
    ]),
    _g('stalks', 'Tulpini și muguri', 'Stalks and shoots', [
      _i('celery-stalk', 'Țelină apio', 'Celery stalks', aka: 'apio|telina|celery', a: {_celery}),
      _i('asparagus', 'Sparanghel', 'Asparagus'),
      _i('fennel', 'Fenicul', 'Fennel'),
      _i('artichoke', 'Anghinare', 'Artichoke'),
      _i('rhubarb', 'Rubarbă', 'Rhubarb', aka: 'revent'),
      _i('sprouts', 'Germeni', 'Sprouts', aka: 'lucerna|bean sprouts'),
    ]),
    _g('mushrooms', 'Ciuperci', 'Mushrooms', aka: 'ciuperca|fungi', [
      _i('button-mushroom', 'Ciuperci champignon', 'Button mushrooms', aka: 'champignon|ciuperci albe'),
      _i('oyster-mushroom', 'Pleurotus', 'Oyster mushrooms', aka: 'pleurotus'),
      _i('porcini', 'Hribi', 'Porcini', aka: 'manatarci|bureti'),
      _i('chanterelle', 'Gălbiori', 'Chanterelles', aka: 'galbiori'),
      _i('shiitake', 'Shiitake', 'Shiitake'),
      _i('wild-mushrooms', 'Ciuperci de pădure', 'Wild mushrooms', aka: 'bureti|ghebe'),
    ]),
    _g('pickles', 'Murături și măsline', 'Pickles and olives', aka: 'muraturi', [
      _i('pickled-cucumber', 'Castraveți murați', 'Pickled cucumbers', aka: 'gherkins|cornichons'),
      _i('pickled-peppers', 'Ardei murați', 'Pickled peppers', aka: 'gogosari'),
      _i('pickled-mix', 'Murături asortate', 'Mixed pickles', aka: 'muraturi asortate|vinete murate'),
      _i('green-olives', 'Măsline verzi', 'Green olives', aka: 'masline'),
      _i('black-olives', 'Măsline negre', 'Black olives', aka: 'kalamata|masline'),
      _i('capers', 'Capere', 'Capers'),
    ]),
  ]),
  _g('herbs-spices', 'Verdețuri, ierburi și condimente', 'Herbs and spices', aka: 'condimente|mirodenii', [
    _g('fresh-herbs', 'Verdețuri', 'Fresh herbs', aka: 'verdeata|ierburi', [
      _i('dill', 'Mărar', 'Dill', aka: 'marar'),
      _i('parsley', 'Pătrunjel', 'Parsley', aka: 'patrunjel verde'),
      _i('lovage', 'Leuștean', 'Lovage', aka: 'leustean'),
      _i('coriander', 'Coriandru', 'Coriander', aka: 'cilantro|coriander leaves'),
      _i('basil', 'Busuioc', 'Basil'),
      _i('mint', 'Mentă', 'Mint', aka: 'izma|menta'),
      _i('tarragon', 'Tarhon', 'Tarragon'),
      _i('thyme', 'Cimbru', 'Thyme', aka: 'cimbrisor'),
      _i('rosemary', 'Rozmarin', 'Rosemary'),
      _i('oregano', 'Oregano', 'Oregano'),
      _i('sage', 'Salvie', 'Sage'),
      _i('bay-leaf', 'Foi de dafin', 'Bay leaf', aka: 'dafin|bay leaves'),
    ]),
    _g('spices', 'Condimente', 'Spices', aka: 'mirodenii', [
      _i('black-pepper', 'Piper', 'Black pepper', aka: 'piper negru'),
      _i('paprika', 'Boia dulce', 'Paprika', aka: 'boia|sweet paprika'),
      _i('hot-paprika', 'Boia iute', 'Hot paprika', aka: 'cayenne|chilli powder'),
      _i('cumin', 'Chimion', 'Cumin'),
      _i('caraway', 'Chimen', 'Caraway'),
      _i('cinnamon', 'Scorțișoară', 'Cinnamon', aka: 'scortisoara'),
      _i('nutmeg', 'Nucșoară', 'Nutmeg', aka: 'nucsoara'),
      _i('cloves', 'Cuișoare', 'Cloves', aka: 'cuisoare'),
      _i('turmeric', 'Turmeric', 'Turmeric', aka: 'curcuma'),
      _i('ground-ginger', 'Ghimbir praf', 'Ground ginger'),
      _i('curry-powder', 'Curry', 'Curry powder', aka: 'curry', a: {_mustard, _celery}),
      _i('vanilla', 'Vanilie', 'Vanilla'),
      _i('star-anise', 'Anason', 'Anise', aka: 'anason stelat|star anise'),
      _i('cardamom', 'Cardamom', 'Cardamom'),
      _i('fenugreek', 'Schinduf', 'Fenugreek'),
      _i('stock-cube', 'Supă concentrată', 'Stock cube', aka: 'cub de supa|vegeta|delikat|bouillon', a: {_celery}),
    ]),
  ]),
  _g('fruit', 'Fructe', 'Fruit', aka: 'fruct|fruits', [
    _g('apples-pears', 'Mere, pere și gutui', 'Apples, pears and quinces', [
      _i('apple', 'Mere', 'Apples', aka: 'mar|apple'),
      _i('pear', 'Pere', 'Pears', aka: 'para'),
      _i('quince', 'Gutui', 'Quince', aka: 'gutuie'),
    ]),
    _g('stone-fruit', 'Fructe cu sâmbure', 'Stone fruit', aka: 'samburi', [
      _i('plum', 'Prune', 'Plums', aka: 'pruna'),
      _i('apricot', 'Caise', 'Apricots', aka: 'caisa'),
      _i('peach', 'Piersici', 'Peaches', aka: 'piersica'),
      _i('nectarine', 'Nectarine', 'Nectarines'),
      _i('cherry', 'Cireșe', 'Cherries', aka: 'cirese|cireasa'),
      _i('sour-cherry', 'Vișine', 'Sour cherries', aka: 'visine|visina|morello'),
      _i('mirabelle', 'Corcodușe', 'Cherry plums', aka: 'corcoduse|zarzare'),
    ]),
    _g('berries', 'Fructe de pădure', 'Berries', aka: 'fructe de padure|bace', [
      _i('strawberry', 'Căpșuni', 'Strawberries', aka: 'capsuna|capsuni'),
      _i('raspberry', 'Zmeură', 'Raspberries', aka: 'zmeura'),
      _i('blueberry', 'Afine', 'Blueberries', aka: 'afina'),
      _i('blackberry', 'Mure', 'Blackberries', aka: 'mura'),
      _i('redcurrant', 'Coacăze roșii', 'Redcurrants', aka: 'coacaze'),
      _i('blackcurrant', 'Coacăze negre', 'Blackcurrants', aka: 'coacaze'),
      _i('gooseberry', 'Agrișe', 'Gooseberries', aka: 'agrise'),
      _i('sea-buckthorn', 'Cătină', 'Sea buckthorn', aka: 'catina'),
      _i('rosehip', 'Măceșe', 'Rosehips', aka: 'macese'),
      _i('cranberry', 'Merișoare', 'Cranberries', aka: 'merisoare'),
      _i('mulberry', 'Dude', 'Mulberries', aka: 'duda'),
    ]),
    _g('citrus', 'Citrice', 'Citrus fruit', aka: 'citrice', [
      _i('orange', 'Portocale', 'Oranges', aka: 'portocala'),
      _i('lemon', 'Lămâie', 'Lemon', aka: 'lamaie|lamai'),
      _i('lime', 'Lime', 'Lime', aka: 'lamaie verde'),
      _i('grapefruit', 'Grepfrut', 'Grapefruit', aka: 'grapefruit'),
      _i('mandarin', 'Mandarine', 'Mandarins', aka: 'clementine|tangerine'),
      _i('pomelo', 'Pomelo', 'Pomelo'),
    ]),
    _g('grapes-melons', 'Struguri și pepeni', 'Grapes and melons', [
      _i('grapes', 'Struguri', 'Grapes', aka: 'strugure'),
      _i('watermelon', 'Pepene roșu', 'Watermelon', aka: 'harbuz'),
      _i('melon', 'Pepene galben', 'Melon', aka: 'cantalup'),
    ]),
    _g('exotic-fruit', 'Fructe exotice', 'Tropical fruit', aka: 'tropicale', [
      _i('banana', 'Banane', 'Bananas', aka: 'banana'),
      _i('pineapple', 'Ananas', 'Pineapple'),
      _i('mango', 'Mango', 'Mango'),
      _i('kiwi', 'Kiwi', 'Kiwi'),
      _i('avocado', 'Avocado', 'Avocado'),
      _i('pomegranate', 'Rodie', 'Pomegranate', aka: 'rodii'),
      _i('fig', 'Smochine', 'Figs', aka: 'smochina'),
      _i('persimmon', 'Kaki', 'Persimmon', aka: 'sharon'),
      _i('papaya', 'Papaya', 'Papaya'),
      _i('passion-fruit', 'Fructul pasiunii', 'Passion fruit', aka: 'maracuja'),
    ]),
    _g('dried-fruit', 'Fructe uscate', 'Dried fruit', aka: 'deshidratate', [
      _i('raisins', 'Stafide', 'Raisins', aka: 'sultanas', a: {_sulph}),
      _i('dried-apricots', 'Caise uscate', 'Dried apricots', a: {_sulph}),
      _i('prunes', 'Prune uscate', 'Prunes'),
      _i('dates', 'Curmale', 'Dates', aka: 'curmala'),
      _i('dried-figs', 'Smochine uscate', 'Dried figs'),
      _i('dried-cranberries', 'Merișoare uscate', 'Dried cranberries', a: {_sulph}),
    ]),
  ]),
  _g('legumes', 'Fasole, linte și soia', 'Beans, lentils and soy', aka: 'leguminoase|pulses|legumes', [
    _g('beans', 'Fasole uscată', 'Dried beans', aka: 'fasole boabe', [
      _i('white-beans', 'Fasole albă', 'White beans', aka: 'fasole boabe|cannellini|haricot'),
      _i('kidney-beans', 'Fasole roșie', 'Red kidney beans'),
      _i('borlotti', 'Fasole pestriță', 'Borlotti beans', aka: 'fasole pestrita'),
      _i('black-beans', 'Fasole neagră', 'Black beans'),
      _i('baked-beans', 'Fasole în sos de roșii', 'Baked beans', has: ['white-beans', 'tomato']),
    ]),
    _g('lentils-chickpeas', 'Linte, năut și mazăre uscată', 'Lentils, chickpeas and split peas', [
      _i('red-lentils', 'Linte roșie', 'Red lentils', aka: 'linte'),
      _i('green-lentils', 'Linte verde', 'Green lentils', aka: 'linte maro|linte'),
      _i('chickpeas', 'Năut', 'Chickpeas', aka: 'naut|garbanzo'),
      _i('split-peas', 'Mazăre uscată', 'Split peas', aka: 'mazare boabe'),
      _i('hummus', 'Humus', 'Hummus', aka: 'hummus', has: ['chickpeas', 'tahini']),
      _i('falafel', 'Falafel', 'Falafel', has: ['chickpeas']),
    ]),
    _g(
      'soy-foods',
      'Soia',
      'Soy foods',
      a: {_soy},
      [
        _i('soybeans', 'Boabe de soia', 'Soybeans', aka: 'soia'),
        _i('edamame', 'Edamame', 'Edamame'),
        _i('tofu', 'Tofu', 'Tofu'),
        _i('tempeh', 'Tempeh', 'Tempeh'),
        _i('soy-chunks', 'Carne de soia', 'Soy chunks', aka: 'soia texturata|tvp'),
      ],
    ),
    _i('lupin', 'Lupin', 'Lupin', aka: 'faina de lupin', a: {_lupin}),
  ]),
  _g('grains', 'Cereale, pâine și paste', 'Grains, bread and pasta', aka: 'cereale|carbohidrati|carbs', [
    _g(
      'gluten-grains',
      'Grâu și cereale cu gluten',
      'Wheat and grains with gluten',
      a: {_gluten},
      [
        _i('wheat-flour', 'Făină albă', 'Wheat flour', aka: 'faina|flour|grau'),
        _i('wholemeal-flour', 'Făină integrală', 'Wholemeal flour'),
        _i('semolina', 'Griș', 'Semolina', aka: 'gris'),
        _i('bulgur', 'Bulgur', 'Bulgur'),
        _i('couscous', 'Cuscus', 'Couscous'),
        _i('spelt', 'Spelt', 'Spelt', aka: 'alac'),
        _i('rye', 'Secară', 'Rye', aka: 'secara'),
        _i('barley', 'Orz', 'Barley', aka: 'arpacas|pearl barley'),
        _i('oats', 'Ovăz', 'Oats', aka: 'fulgi de ovaz|porridge|terci'),
      ],
    ),
    _g('gluten-free-grains', 'Orez, porumb și alte cereale', 'Rice, corn and other grains', [
      _i('rice', 'Orez', 'Rice', aka: 'orez alb'),
      _i('brown-rice', 'Orez brun', 'Brown rice'),
      _i('cornmeal', 'Mălai', 'Cornmeal', aka: 'malai|mamaliga|polenta'),
      _i('buckwheat', 'Hrișcă', 'Buckwheat', aka: 'hrisca'),
      _i('millet', 'Mei', 'Millet'),
      _i('quinoa', 'Quinoa', 'Quinoa'),
      _i('rice-noodles', 'Tăiței de orez', 'Rice noodles'),
      _i('popcorn', 'Floricele', 'Popcorn', aka: 'pop corn'),
    ]),
    _i('yeast', 'Drojdie', 'Yeast', aka: 'drojdie uscata|drojdie proaspata'),
    _i('baking-soda', 'Bicarbonat de sodiu', 'Baking soda', aka: 'bicarbonat'),
    _g(
      'bread',
      'Pâine și produse de panificație',
      'Bread and bakery',
      aka: 'paine',
      a: {_gluten},
      [
        _i('white-bread', 'Pâine albă', 'White bread', aka: 'paine|franzela|bread'),
        _i('wholemeal-bread', 'Pâine integrală', 'Wholemeal bread'),
        _i('rye-bread', 'Pâine de secară', 'Rye bread'),
        _i('toast-bread', 'Pâine toast', 'Sliced toast bread'),
        _i('flatbread', 'Lipie', 'Flatbread', aka: 'pita|tortilla|wrap'),
        _i('pretzel', 'Covrigi', 'Pretzels', aka: 'covrig', a: {_sesame}),
        _i('crackers', 'Biscuiți sărați', 'Crackers', aka: 'saratele|grisine'),
        _i('breadcrumbs', 'Pesmet', 'Breadcrumbs'),
        _i('croutons', 'Crutoane', 'Croutons', aka: 'crutoane'),
        _i('pizza-dough', 'Blat de pizza', 'Pizza base', aka: 'pizza'),
      ],
    ),
    _g(
      'pasta',
      'Paste și tăiței',
      'Pasta and noodles',
      aka: 'paste',
      a: {_gluten},
      [
        _i('dried-pasta', 'Paste', 'Pasta', aka: 'spaghete|penne|macaroane|spaghetti'),
        _i('egg-noodles', 'Tăiței cu ou', 'Egg noodles', aka: 'taitei|fidea', a: {_eggs}),
        _i('lasagne', 'Foi de lasagna', 'Lasagne sheets', a: {_eggs}),
        _i('gnocchi', 'Gnocchi', 'Gnocchi', has: ['potato']),
        _i('wholewheat-pasta', 'Paste integrale', 'Wholewheat pasta'),
      ],
    ),
    _g('breakfast-cereals', 'Cereale pentru mic dejun', 'Breakfast cereals', [
      _i('cornflakes', 'Fulgi de porumb', 'Cornflakes', aka: 'corn flakes', a: {_gluten}),
      _i('muesli', 'Musli', 'Muesli', aka: 'muesli', a: {_gluten, _nuts}),
      _i('granola', 'Granola', 'Granola', a: {_gluten, _nuts}),
    ]),
  ]),
  _g('meat', 'Carne', 'Meat', aka: 'carnuri', [
    _g('pork', 'Porc', 'Pork', aka: 'carne de porc', [
      _i('pork-chop', 'Cotlet de porc', 'Pork chop', aka: 'cotlet'),
      _i('pork-neck', 'Ceafă de porc', 'Pork neck', aka: 'ceafa'),
      _i('pork-loin', 'Mușchi de porc', 'Pork loin', aka: 'muschiulet|muschi'),
      _i('pork-belly', 'Piept de porc', 'Pork belly', aka: 'costita'),
      _i('pork-ribs', 'Coaste de porc', 'Pork ribs', aka: 'coaste'),
      _i('pork-leg', 'Pulpă de porc', 'Pork leg'),
      _i('pork-mince', 'Carne tocată de porc', 'Minced pork', aka: 'tocatura|carne tocata|mince'),
      _i('pork-trotters', 'Picioare de porc', 'Pork trotters', aka: 'piftie|racitura'),
    ]),
    _g('beef-veal', 'Vită și vițel', 'Beef and veal', aka: 'carne de vita', [
      _i('beef-steak', 'Friptură de vită', 'Beef steak', aka: 'antricot|steak|muschi de vita'),
      _i('beef-stew-meat', 'Carne de vită pentru ciorbă', 'Stewing beef', aka: 'rasol'),
      _i('beef-mince', 'Carne tocată de vită', 'Minced beef', aka: 'carne tocata|mince'),
      _i('veal', 'Vițel', 'Veal', aka: 'vitel'),
      _i('mixed-mince', 'Carne tocată amestec', 'Mixed mince', aka: 'porc si vita|tocatura'),
      _i(
        'beef-stock',
        'Supă de vită',
        'Beef stock',
        aka: 'supa de vita|supa de carne|bulion de vita',
        has: ['beef-stew-meat', 'stock-cube'],
      ),
    ]),
    _g('poultry', 'Pui și pasăre', 'Chicken and poultry', aka: 'pasare|pasari', [
      _i('chicken-breast', 'Piept de pui', 'Chicken breast'),
      _i('chicken-legs', 'Pulpe de pui', 'Chicken legs', aka: 'pulpe|drumsticks|thighs'),
      _i('chicken-wings', 'Aripi de pui', 'Chicken wings', aka: 'aripioare'),
      _i('whole-chicken', 'Pui întreg', 'Whole chicken', aka: 'pui'),
      _i('chicken-mince', 'Carne tocată de pui', 'Minced chicken'),
      _i(
        'chicken-stock',
        'Supă de pui',
        'Chicken stock',
        aka: 'supa de pui|bulion de pui|zeama de pui',
        has: ['whole-chicken', 'stock-cube'],
      ),
      _i('turkey', 'Curcan', 'Turkey'),
      _i('duck', 'Rață', 'Duck', aka: 'rata'),
      _i('goose', 'Gâscă', 'Goose', aka: 'gasca'),
    ]),
    _g('lamb-goat', 'Miel, oaie și capră', 'Lamb, mutton and goat', [
      _i('lamb', 'Miel', 'Lamb'),
      _i('mutton', 'Oaie', 'Mutton', aka: 'berbec|batal'),
      _i('goat', 'Capră', 'Goat', aka: 'ied'),
    ]),
    _g('game', 'Vânat și iepure', 'Game and rabbit', aka: 'vanat', [
      _i('rabbit', 'Iepure', 'Rabbit'),
      _i('venison', 'Căprioară', 'Venison', aka: 'cerb|caprioara'),
      _i('wild-boar', 'Mistreț', 'Wild boar', aka: 'mistret'),
      _i('pheasant', 'Fazan', 'Pheasant'),
    ]),
    _g('offal', 'Organe', 'Offal', aka: 'organe|maruntaie', [
      _i('liver', 'Ficat', 'Liver', aka: 'ficat de porc|ficat de vita'),
      _i('chicken-liver', 'Ficat de pui', 'Chicken liver', aka: 'ficatei'),
      _i('beef-tripe', 'Burtă', 'Tripe', aka: 'burta'),
      _i('kidneys', 'Rinichi', 'Kidneys'),
      _i('heart', 'Inimă', 'Heart', aka: 'inimi de pui'),
      _i('gizzards', 'Pipote', 'Gizzards', aka: 'pipota'),
      _i('tongue', 'Limbă', 'Tongue', aka: 'limba de vita'),
      _i('brain', 'Creier', 'Brain', aka: 'creier pane'),
      _i('bone-marrow', 'Măduvă', 'Bone marrow', aka: 'maduva'),
    ]),
    _g('cured-meat', 'Mezeluri și cârnați', 'Cured meats and sausages', aka: 'mezeluri|preparate din carne', [
      _i('smoked-sausage', 'Cârnați afumați', 'Smoked sausage', aka: 'carnati|carnat'),
      _i('fresh-sausage', 'Cârnați proaspeți', 'Fresh sausages', aka: 'carnati de casa|plescoi|oltenesti'),
      _i('salami', 'Salam', 'Salami', aka: 'salam de sibiu'),
      _i('ham', 'Șuncă', 'Ham', aka: 'sunca|kaiser'),
      _i('bacon', 'Bacon', 'Bacon', aka: 'costita afumata|bacon'),
      _i('slanina', 'Slănină', 'Cured pork fat', aka: 'slanina|lardo'),
      _i('pastrami', 'Pastramă', 'Pastrami', aka: 'pastrama de oaie'),
      _i('bologna', 'Parizer', 'Bologna sausage', aka: 'parizer|mortadella'),
      _i('hot-dogs', 'Crenvurști', 'Frankfurters', aka: 'crenvursti|hot dog|wiener'),
      _i('mici', 'Mici', 'Mici (grilled mince rolls)', aka: 'mititei|cevapi', has: ['mixed-mince']),
      _i('toba', 'Tobă', 'Brawn', aka: 'toba|caltabos|sangerete', has: ['pork-trotters']),
      _i('pate', 'Pateu', 'Pâté', aka: 'pate de ficat|pateu de porc', has: ['liver']),
    ]),
  ]),
  _g('fish-seafood', 'Pește și fructe de mare', 'Fish and seafood', aka: 'peste|seafood', [
    _g(
      'freshwater-fish',
      'Pește de apă dulce',
      'Freshwater fish',
      aka: 'peste de rau',
      a: {_fish},
      [
        _i('trout', 'Păstrăv', 'Trout', aka: 'pastrav'),
        _i('carp', 'Crap', 'Carp'),
        _i('pike', 'Știucă', 'Pike', aka: 'stiuca'),
        _i('catfish', 'Somn', 'Catfish'),
        _i('zander', 'Șalău', 'Zander', aka: 'salau|pike-perch'),
        _i('bony-fish', 'Pește cu oase multe', 'Bony fish', aka: 'platica|caras|peste cu oase'),
        _i('sturgeon', 'Sturion', 'Sturgeon', aka: 'nisetru'),
      ],
    ),
    _g(
      'sea-fish',
      'Pește de mare',
      'Sea fish',
      aka: 'peste oceanic',
      a: {_fish},
      [
        _i('salmon', 'Somon', 'Salmon'),
        _i('tuna', 'Ton', 'Tuna', aka: 'ton conserva'),
        _i('cod', 'Cod', 'Cod'),
        _i('hake', 'Merluciu', 'Hake', aka: 'merluciu'),
        _i('pollock', 'Pollock', 'Alaska pollock', aka: 'cod negru'),
        _i('mackerel', 'Macrou', 'Mackerel', aka: 'scrumbie'),
        _i('herring', 'Hering', 'Herring', aka: 'scrumbie de dunare'),
        _i('sardines', 'Sardine', 'Sardines', aka: 'sardele'),
        _i('anchovies', 'Hamsii', 'Anchovies', aka: 'ansoa'),
        _i('sprats', 'Șprot', 'Sprats', aka: 'sprot|stavrid'),
        _i('sea-bass', 'Lup de mare', 'Sea bass', aka: 'biban de mare|branzino'),
        _i('sea-bream', 'Doradă', 'Sea bream', aka: 'dorada'),
        _i('plaice', 'Cambulă', 'Flatfish', aka: 'calcan|plaice|sole'),
      ],
    ),
    _g(
      'preserved-fish',
      'Pește afumat și conserve',
      'Smoked and preserved fish',
      a: {_fish},
      [
        _i('smoked-salmon', 'Somon afumat', 'Smoked salmon'),
        _i('smoked-mackerel', 'Macrou afumat', 'Smoked mackerel'),
        _i('canned-tuna', 'Ton din conservă', 'Canned tuna', aka: 'ton conserva'),
        _i('fish-roe', 'Icre', 'Fish roe', aka: 'salata de icre|caviar|icre de stiuca'),
        _i('surimi', 'Surimi', 'Crab sticks', aka: 'batoane de crab', a: {_eggs}),
        _i('fish-fingers', 'Degețele de pește', 'Fish fingers', aka: 'fish sticks', a: {_gluten}),
      ],
    ),
    _g(
      'crustaceans',
      'Crustacee',
      'Crustaceans',
      aka: 'shellfish',
      a: {_crust},
      [
        _i('shrimp', 'Creveți', 'Prawns', aka: 'creveti|shrimp|prawns'),
        _i('crab', 'Crab', 'Crab'),
        _i('lobster', 'Homar', 'Lobster', aka: 'langusta'),
        _i('crayfish', 'Raci', 'Crayfish', aka: 'rac'),
      ],
    ),
    _g(
      'molluscs',
      'Moluște',
      'Molluscs',
      aka: 'scoici|shellfish',
      a: {_moll},
      [
        _i('mussels', 'Midii', 'Mussels'),
        _i('squid', 'Calamar', 'Squid', aka: 'calamari|sepie'),
        _i('octopus', 'Caracatiță', 'Octopus', aka: 'caracatita'),
        _i('clams', 'Scoici', 'Clams', aka: 'vongole'),
        _i('oysters', 'Stridii', 'Oysters'),
        _i('snails', 'Melci', 'Snails', aka: 'escargot'),
      ],
    ),
  ]),
  _g(
    'eggs',
    'Ouă',
    'Eggs',
    aka: 'oua|ou',
    a: {_eggs},
    [
      _i('chicken-egg', 'Ouă de găină', 'Hen eggs', aka: 'ou|oua|egg'),
      _i('quail-egg', 'Ouă de prepeliță', 'Quail eggs', aka: 'prepelita'),
      _i('duck-egg', 'Ouă de rață', 'Duck eggs'),
    ],
  ),
  _g(
    'dairy',
    'Lapte și lactate',
    'Milk and dairy',
    aka: 'lactate|dairy',
    a: {_milk, _lactose},
    [
      _g('milk-cream', 'Lapte, smântână și unt', 'Milk, cream and butter', [
        _i('milk', 'Lapte', 'Milk', aka: 'lapte de vaca'),
        _i('lactose-free-milk', 'Lapte fără lactoză', 'Lactose-free milk', not: {_lactose}),
        _i('goat-milk', 'Lapte de capră', "Goat's milk"),
        _i('sour-cream', 'Smântână', 'Sour cream', aka: 'smantana'),
        _i('whipping-cream', 'Frișcă', 'Whipping cream', aka: 'frisca|cream'),
        _i('butter', 'Unt', 'Butter'),
        _i('condensed-milk', 'Lapte condensat', 'Condensed milk'),
      ]),
      _g('yogurt', 'Iaurt, sana și chefir', 'Yogurt and kefir', aka: 'iaurt', [
        _i('plain-yogurt', 'Iaurt simplu', 'Plain yogurt', aka: 'iaurt'),
        _i('greek-yogurt', 'Iaurt grecesc', 'Greek yogurt'),
        _i('sana', 'Sana', 'Sana (cultured milk)', aka: 'lapte batut|buttermilk'),
        _i('kefir', 'Chefir', 'Kefir', aka: 'kefir'),
        _i('lactose-free-yogurt', 'Iaurt fără lactoză', 'Lactose-free yogurt', not: {_lactose}),
        _i('fruit-yogurt', 'Iaurt cu fructe', 'Fruit yogurt'),
      ]),
      _g('fresh-cheese', 'Brânzeturi proaspete', 'Fresh cheeses', aka: 'branza proaspata', [
        _i('cottage-cheese', 'Brânză de vaci', 'Cottage cheese', aka: 'branza de vaci|curd cheese|quark'),
        _i('urda', 'Urdă', 'Urdă (whey cheese)', aka: 'urda|ricotta'),
        _i('cream-cheese', 'Cremă de brânză', 'Cream cheese', aka: 'philadelphia'),
        _i('mascarpone', 'Mascarpone', 'Mascarpone'),
        _i('mozzarella', 'Mozzarella', 'Mozzarella'),
      ]),
      _g('white-cheese', 'Telemea și brânzeturi sărate', 'Brined and white cheeses', aka: 'branza alba', [
        _i('telemea', 'Telemea de vacă', 'Telemea (cow)', aka: 'telemea|branza'),
        _i('sheep-telemea', 'Telemea de oaie', 'Telemea (sheep)', aka: 'branza de oaie'),
        _i('feta', 'Feta', 'Feta'),
        _i('burduf', 'Brânză de burduf', 'Burduf cheese', aka: 'branza framantata'),
        _i('goat-cheese', 'Brânză de capră', 'Goat cheese', aka: 'chevre'),
        _i('halloumi', 'Halloumi', 'Halloumi'),
      ]),
      _g('hard-cheese', 'Cașcaval și brânzeturi maturate', 'Hard and semi-hard cheeses', aka: 'cascaval', [
        _i('cascaval', 'Cașcaval', 'Cașcaval', aka: 'cascaval|kashkaval'),
        _i('smoked-cheese', 'Cașcaval afumat', 'Smoked cheese', aka: 'branza afumata|cascaval afumat'),
        _i('parmesan', 'Parmezan', 'Parmesan', aka: 'parmigiano|grana padano'),
        _i('cheddar', 'Cheddar', 'Cheddar'),
        _i('gouda', 'Gouda', 'Gouda', aka: 'edam'),
        _i('emmental', 'Emmental', 'Emmental', aka: 'swiss cheese|cascaval elvetian'),
        _i('blue-cheese', 'Brânză cu mucegai', 'Blue cheese', aka: 'gorgonzola|roquefort|brie|camembert'),
        _i('processed-cheese', 'Brânză topită', 'Processed cheese', aka: 'branza topita|triunghiuri'),
      ]),
      _i('ice-cream', 'Înghețată', 'Ice cream', aka: 'inghetata|gelato'),
    ],
  ),
  _g('nuts-seeds', 'Nuci și semințe', 'Nuts and seeds', aka: 'seminte|nuci', [
    _g(
      'tree-nuts',
      'Nuci',
      'Tree nuts',
      aka: 'nuts',
      a: {_nuts},
      [
        _i('walnuts', 'Nuci', 'Walnuts', aka: 'miez de nuca|nuca'),
        _i('hazelnuts', 'Alune de pădure', 'Hazelnuts', aka: 'alune'),
        _i('almonds', 'Migdale', 'Almonds', aka: 'migdala'),
        _i('cashews', 'Caju', 'Cashews', aka: 'nuci caju'),
        _i('pistachios', 'Fistic', 'Pistachios'),
        _i('pecans', 'Nuci pecan', 'Pecans'),
        _i('brazil-nuts', 'Nuci braziliene', 'Brazil nuts'),
        _i('macadamia', 'Macadamia', 'Macadamia nuts'),
        _i('nut-butter', 'Unt de migdale sau alune', 'Nut butter', aka: 'crema de alune|almond butter'),
        _i('marzipan', 'Marțipan', 'Marzipan', aka: 'martipan', has: ['almonds']),
        _i(
          'hazelnut-spread',
          'Cremă de alune cu cacao',
          'Chocolate hazelnut spread',
          aka: 'nutella|eugenia',
          a: {_milk},
        ),
      ],
    ),
    _g(
      'peanuts',
      'Arahide',
      'Peanuts',
      aka: 'alune americane',
      a: {_peanuts},
      [
        _i('peanut', 'Arahide', 'Peanuts', aka: 'alune|arahida'),
        _i('peanut-butter', 'Unt de arahide', 'Peanut butter'),
      ],
    ),
    _g('seeds', 'Semințe', 'Seeds', aka: 'seminte', [
      _i('sunflower-seeds', 'Semințe de floarea-soarelui', 'Sunflower seeds', aka: 'seminte'),
      _i('pumpkin-seeds', 'Semințe de dovleac', 'Pumpkin seeds', aka: 'seminte de bostan'),
      _i('sesame', 'Susan', 'Sesame', aka: 'seminte de susan', a: {_sesame}),
      _i('tahini', 'Tahini', 'Tahini', aka: 'pasta de susan', a: {_sesame}),
      _i('flaxseed', 'Semințe de in', 'Flaxseed', aka: 'in|linseed'),
      _i('chia', 'Semințe de chia', 'Chia seeds', aka: 'chia'),
      _i('poppy-seeds', 'Mac', 'Poppy seeds'),
      _i('pine-nuts', 'Semințe de pin', 'Pine nuts', aka: 'muguri de pin|pignoli'),
      _i('hemp-seeds', 'Semințe de cânepă', 'Hemp seeds'),
    ]),
    _i('coconut', 'Nucă de cocos', 'Coconut', aka: 'cocos|fulgi de cocos'),
  ]),
  _g('fats-oils', 'Uleiuri și grăsimi', 'Oils and fats', aka: 'grasimi', [
    _i('sunflower-oil', 'Ulei de floarea-soarelui', 'Sunflower oil', aka: 'ulei'),
    _i('olive-oil', 'Ulei de măsline', 'Olive oil'),
    _i('rapeseed-oil', 'Ulei de rapiță', 'Rapeseed oil', aka: 'canola'),
    _i('coconut-oil', 'Ulei de cocos', 'Coconut oil'),
    _i('lard', 'Untură', 'Lard', aka: 'untura|jumari'),
    _i('margarine', 'Margarină', 'Margarine'),
    _i('ghee', 'Unt clarifiat', 'Ghee', aka: 'ghee', a: {_milk}),
  ]),
  _g('sauces', 'Sosuri și creme', 'Sauces and spreads', aka: 'sos|dressing', [
    _i('mayonnaise', 'Maioneză', 'Mayonnaise', aka: 'maioneza|maia', a: {_eggs, _mustard}),
    _i('ketchup', 'Ketchup', 'Ketchup', aka: 'sos de rosii'),
    _i('mustard', 'Muștar', 'Mustard', aka: 'mustar', a: {_mustard}),
    _i('horseradish-sauce', 'Hrean ras', 'Horseradish sauce', aka: 'hrean cu sfecla', has: ['horseradish']),
    _i('mujdei', 'Mujdei', 'Garlic sauce', aka: 'sos de usturoi|toum', has: ['garlic']),
    _i('tomato-paste', 'Pastă de tomate', 'Tomato paste', aka: 'bulion|passata|suc de rosii', has: ['tomato']),
    _i('soy-sauce', 'Sos de soia', 'Soy sauce', a: {_soy, _gluten}),
    _i('pesto', 'Pesto', 'Pesto', a: {_milk}, has: ['basil', 'pine-nuts']),
    _i('vinegar', 'Oțet', 'Vinegar', aka: 'otet', a: {_sulph}),
    _i('balsamic', 'Oțet balsamic', 'Balsamic vinegar', a: {_sulph}),
    _i('zacusca', 'Zacuscă', 'Zacuscă', aka: 'zacusca', has: ['aubergine', 'kapia-pepper', 'onion', 'sunflower-oil']),
    _i('ajvar', 'Ajvar', 'Ajvar', aka: 'pasta de ardei', has: ['kapia-pepper', 'aubergine']),
    _i('bechamel', 'Sos alb', 'White sauce', aka: 'bechamel|besamel', a: {_milk, _lactose, _gluten}),
    _i('tzatziki', 'Tzatziki', 'Tzatziki', aka: 'tzatziki', has: ['greek-yogurt', 'cucumber', 'garlic']),
  ]),
  _g('sweets', 'Dulciuri', 'Sweets', aka: 'desert|dulce|desserts', [
    _g('sugar-honey', 'Zahăr, miere și dulcețuri', 'Sugar, honey and jam', [
      _i('sugar', 'Zahăr', 'Sugar', aka: 'zahar'),
      _i('honey', 'Miere', 'Honey'),
      _i('jam', 'Dulceață', 'Jam', aka: 'dulceata|gem|magiun|marmelada'),
      _i('syrup', 'Sirop', 'Syrup', aka: 'sirop de artar|maple'),
    ]),
    _g('chocolate', 'Ciocolată', 'Chocolate', aka: 'ciocolata', [
      _i('dark-chocolate', 'Ciocolată neagră', 'Dark chocolate', aka: 'amaruie'),
      _i('milk-chocolate', 'Ciocolată cu lapte', 'Milk chocolate', a: {_milk, _lactose}),
      _i('white-chocolate', 'Ciocolată albă', 'White chocolate', a: {_milk, _lactose}),
      _i('cocoa', 'Cacao', 'Cocoa', aka: 'cacao praf'),
    ]),
    _g('cakes', 'Prăjituri și deserturi', 'Cakes and desserts', aka: 'prajituri|torturi', [
      _i('cake', 'Prăjitură', 'Cake', aka: 'tort|chec|blat', a: {_gluten, _eggs, _milk, _lactose}),
      _i('cozonac', 'Cozonac', 'Cozonac (sweet bread)', a: {_gluten, _eggs, _milk, _lactose}, has: ['walnuts']),
      _i('pancakes', 'Clătite', 'Pancakes', aka: 'clatite|crepes', a: {_gluten, _eggs, _milk, _lactose}),
      _i('doughnuts', 'Gogoși', 'Doughnuts', aka: 'gogosi', a: {_gluten, _eggs, _milk, _lactose}),
      _i('biscuits', 'Biscuiți', 'Biscuits', aka: 'biscuiti|cookies|fursecuri', a: {_gluten}),
      _i('croissant', 'Croissant', 'Croissant', aka: 'corn', a: {_gluten, _milk, _lactose, _eggs}),
      _i('pie', 'Plăcintă', 'Pie', aka: 'placinta|strudel|merdenele', a: {_gluten}),
      _i('rice-pudding', 'Orez cu lapte', 'Rice pudding', a: {_milk, _lactose}, has: ['rice']),
      _i('halva', 'Halva', 'Halva', aka: 'halva de floarea soarelui', has: ['sunflower-seeds']),
      _i('turkish-delight', 'Rahat', 'Turkish delight', aka: 'rahat'),
      _i('sweets-candy', 'Bomboane', 'Sweets and candy', aka: 'bomboane|jeleuri|gummies'),
    ]),
  ]),
  _g('drinks', 'Băuturi', 'Drinks', aka: 'bauturi', [
    _g('hot-drinks', 'Cafea și ceai', 'Coffee and tea', [
      _i('coffee', 'Cafea', 'Coffee', aka: 'espresso|cafeina'),
      _i('black-tea', 'Ceai negru', 'Black tea'),
      _i('green-tea', 'Ceai verde', 'Green tea'),
      _i('herbal-tea', 'Ceai de plante', 'Herbal tea', aka: 'musetel|tei|menta'),
      _i('hot-chocolate', 'Ciocolată caldă', 'Hot chocolate', a: {_milk, _lactose}),
    ]),
    _g('soft-drinks', 'Sucuri', 'Juices and soft drinks', aka: 'suc', [
      _i('orange-juice', 'Suc de portocale', 'Orange juice', has: ['orange']),
      _i('apple-juice', 'Suc de mere', 'Apple juice', has: ['apple']),
      _i('grapefruit-juice', 'Suc de grepfrut', 'Grapefruit juice', has: ['grapefruit']),
      _i('fizzy-drinks', 'Băuturi carbogazoase', 'Fizzy drinks', aka: 'cola|suc acidulat|soda'),
      _i('energy-drinks', 'Băuturi energizante', 'Energy drinks'),
      _i('socata', 'Socată', 'Elderflower drink', aka: 'socata|soc'),
      _i('sparkling-water', 'Apă minerală', 'Sparkling water', aka: 'apa minerala|apa carbogazoasa'),
    ]),
    _g('plant-drinks', 'Băuturi vegetale', 'Plant drinks', aka: 'lapte vegetal|plant milk', [
      _i('soy-drink', 'Băutură de soia', 'Soy drink', aka: 'lapte de soia', a: {_soy}),
      _i('oat-drink', 'Băutură de ovăz', 'Oat drink', aka: 'lapte de ovaz', a: {_gluten}),
      _i('almond-drink', 'Băutură de migdale', 'Almond drink', aka: 'lapte de migdale', a: {_nuts}),
      _i('rice-drink', 'Băutură de orez', 'Rice drink', aka: 'lapte de orez'),
      _i('coconut-drink', 'Băutură de cocos', 'Coconut drink', aka: 'lapte de cocos'),
    ]),
    _g('alcohol', 'Alcool', 'Alcohol', aka: 'bauturi alcoolice', [
      _i('beer', 'Bere', 'Beer', a: {_gluten}),
      _i('wine', 'Vin', 'Wine', aka: 'vin rosu|vin alb|spritz', a: {_sulph}),
      _i('spirits', 'Țuică și tărie', 'Spirits', aka: 'tuica|palinca|vodka|rachiu|whisky'),
      _i('liqueur', 'Lichior', 'Liqueur', aka: 'visinata'),
      _i('cooking-wine', 'Vin pentru gătit', 'Wine in cooking', a: {_sulph}),
    ]),
  ]),
  _g('dishes', 'Mâncăruri', 'Dishes', aka: 'feluri de mancare|mancare romaneasca', [
    _g('soups', 'Ciorbe și supe', 'Soups', aka: 'ciorba|supa', [
      _i(
        'ciorba-de-burta',
        'Ciorbă de burtă',
        'Tripe soup',
        has: ['beef-tripe', 'sour-cream', 'chicken-egg', 'garlic'],
      ),
      _i('ciorba-de-perisoare', 'Ciorbă de perișoare', 'Meatball soup', aka: 'perisoare', has: ['pork-mince', 'rice']),
      _i('ciorba-de-legume', 'Ciorbă de legume', 'Vegetable soup', has: ['carrot', 'onion']),
      _i('ciorba-de-fasole', 'Ciorbă de fasole', 'Bean soup', has: ['white-beans']),
      _i('chicken-soup', 'Supă de pui cu tăiței', 'Chicken noodle soup', has: ['whole-chicken', 'egg-noodles']),
      _i('cream-soup', 'Supă cremă', 'Cream soup', aka: 'supa crema', has: ['sour-cream']),
      _i('bors', 'Borș', 'Borș (fermented bran)', aka: 'bors', a: {_gluten}),
    ]),
    _g('mains', 'Feluri principale', 'Main dishes', aka: 'fel principal', [
      _i('sarmale', 'Sarmale', 'Cabbage rolls', has: ['sauerkraut', 'pork-mince', 'rice']),
      _i(
        'fasole-cu-carnati',
        'Fasole cu cârnați',
        'Beans with sausage',
        aka: 'iahnie',
        has: ['white-beans', 'smoked-sausage'],
      ),
      _i('tocanita', 'Tocăniță', 'Stew', aka: 'tocana|gulas|goulash', has: ['onion']),
      _i('drob', 'Drob', 'Drob (lamb offal loaf)', has: ['lamb', 'liver', 'chicken-egg']),
      _i('tochitura', 'Tochitură', 'Tochitură', has: ['pork-neck', 'fresh-sausage', 'chicken-egg', 'cornmeal']),
      _i(
        'stuffed-peppers',
        'Ardei umpluți',
        'Stuffed peppers',
        aka: 'ardei umpluti',
        has: ['bell-pepper', 'pork-mince', 'rice'],
      ),
      _i('musaca', 'Musaca', 'Moussaka', aka: 'moussaka', has: ['potato', 'pork-mince', 'chicken-egg']),
      _i('pilaf', 'Pilaf', 'Pilaf', aka: 'pilaf cu pui', has: ['rice']),
      _i('schnitzel', 'Șnițel', 'Schnitzel', aka: 'snitel', has: ['breadcrumbs', 'chicken-egg']),
      _i('chiftele', 'Chiftele', 'Meatballs', aka: 'parjoale', has: ['pork-mince', 'chicken-egg', 'breadcrumbs']),
    ]),
    _g('salads-sides', 'Salate și garnituri', 'Salads and sides', [
      _i('salata-de-vinete', 'Salată de vinete', 'Aubergine spread', has: ['aubergine', 'onion', 'sunflower-oil']),
      _i(
        'salata-de-boeuf',
        'Salată de boeuf',
        'Salată de boeuf',
        aka: 'boeuf|olivier',
        has: ['mayonnaise', 'potato', 'carrot', 'pickled-cucumber', 'peas'],
      ),
      _i('icre-salad', 'Salată de icre', 'Fish roe spread', has: ['fish-roe', 'sunflower-oil']),
      _i('mamaliga', 'Mămăligă', 'Polenta', aka: 'mamaliguta', has: ['cornmeal']),
    ]),
    _g('sweet-dishes', 'Deserturi românești', 'Romanian desserts', [
      _i('papanasi', 'Papanași', 'Papanași', has: ['cottage-cheese', 'chicken-egg', 'wheat-flour', 'sour-cream']),
      _i('placinta-cu-branza', 'Plăcintă cu brânză', 'Cheese pie', aka: 'poale-n brau', has: ['pie', 'cottage-cheese']),
      _i('sarlota', 'Șarlotă', 'Charlotte', aka: 'sarlota', has: ['cake']),
    ]),
  ]),
];

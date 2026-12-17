// Supplements and medicines are never food items (round-3 finding E): "took
// 4 melatonin" is not a meal, so meal reading leaves such names out of its
// items (MealReading.notFood keeps them apart) and looksLikeFoodName says no.
// The red-flag rules still read the person's own words; nothing here changes
// what they see (0003).
//
// The medicine names are the red-flag matcher's own lists (read only), so a
// medicine the safety rules know is never proposed as food either.
import '../food/taxonomy.dart' show foldForSearch;
import '../safety/medicines.dart' show medicinesHighRisk, medicinesOther;

/// Whether [name] (any case, with or without diacritics) names a supplement
/// or a medicine rather than a food: "melatonin", "vitamin D", "2 pastile
/// de magneziu", "ibuprofen". Food that only carries a nutrient's name
/// ("suc de portocale cu vitamina C" is read by its food words first) is the
/// caller's to split; this looks at the whole name.
bool isSupplementOrMedicine(String name) => supplementOrMedicineWord(name) != null;

/// The first word of [name] that makes it a supplement or a medicine, or
/// null.
String? supplementOrMedicineWord(String name) => supplementsAndMedicinesIn(name).firstOrNull;

/// Every supplement or medicine word in [text], in order, folded: what meal
/// reading keeps apart from the food (MealReading.notFood). Only a word
/// that names a pill's shape ("capsule", "pills", "tablete") is left out,
/// and only when it is joined to a sweet or a coffee: "capsule de cafea",
/// "coffee capsules", "mint pills". A medicine or supplement name is never
/// left out, whatever is next to it: "melatonin with coffee" and "nurofen cu
/// cafea" are both seen (round-3 review).
List<String> supplementsAndMedicinesIn(String text) {
  final words = foldForSearch(text).split(' ').where((w) => w.isNotEmpty).toList();
  bool sweet(int j) => j >= 0 && j < words.length && _sweetWords.contains(words[j]);
  bool joinedToSweet(int i) {
    if (!_pillShapes.contains(words[i])) return false;
    if (sweet(i - 1)) return true;
    return i + 2 < words.length && const {'de', 'of'}.contains(words[i + 1]) && sweet(i + 2);
  }

  bool foodUse(int i) {
    final word = words[i];
    final before = i > 0 ? words[i - 1] : '';
    final after = i + 1 < words.length ? words[i + 1] : '';
    // "iron-rich spinach", "cast iron pan"; "bogat în fier".
    if (word == 'iron') return after == 'rich' || before == 'cast';
    if (word == 'fier' || word == 'fierul') {
      return before == 'in' && i > 1 && const {'bogat', 'bogata', 'bogate', 'bogati'}.contains(words[i - 2]);
    }
    return false;
  }

  final found = <String>[];
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    String? phrase;
    for (final n in const [3, 2]) {
      if (i + n > words.length) continue;
      final p = words.sublist(i, i + n).join(' ');
      if (_phrases.contains(p)) {
        phrase = p;
        break;
      }
    }
    if (phrase != null) {
      found.add(phrase);
      i += phrase.split(' ').length - 1;
    } else if ((_exact.contains(word) || _prefixes.any(word.startsWith)) && !joinedToSweet(i) && !foodUse(i)) {
      found.add(word);
    }
  }
  return found;
}

final _parsed = _parse([medicinesHighRisk, medicinesOther, _supplements, _medicineWords].join('|'));
Set<String> get _exact => _parsed.$1;
List<String> get _prefixes => _parsed.$2;

/// The matcher's pattern syntax: "stem*" starts a word, "word!" and "word"
/// are the whole word.
(Set<String>, List<String>) _parse(String patterns) {
  final exact = <String>{};
  final prefixes = <String>[];
  for (final p in patterns.split('|')) {
    if (p.isEmpty) continue;
    if (p.endsWith('*')) {
      prefixes.add(p.substring(0, p.length - 1));
    } else {
      exact.add(p.endsWith('!') ? p.substring(0, p.length - 1) : p);
    }
  }
  return (exact, prefixes);
}

// Supplements, folded. Names that are also food on their own (turmeric,
// whey) are left out: a supplement named with them still has its own word
// ("capsule", "pill"). "iron" and "fier" are read as food only in
// "iron-rich", "cast iron" and "bogat în fier" (foodUse above).
const _supplements =
    'vitamin*|multivitamin*|melatonin*|supplement*|supliment*|magnesium|magneziu*|zinc|zincul|calcium|calciu|'
    'calciul|omega3|omega-3|probiotic|probiotics|probiotice|probioticele|collagen|colagen*|biotin*|selenium|seleniu*|'
    'electrolyte*|electroliti*|creatine|creatina|glucosamine|glucozamin*|echinacea|ginseng|ashwagandha|chlorella|'
    'b12|b6|d3|k2|lutein*|coenzym*|q10|spirulina|potassium|potasiu*|iron|fier|fierul|cbd|vitd|vitd3|vitc|vitb|vitb12|'
    'bcomplex|folat*|folate|cromium|crom|chromium|iod|iodine|psyllium|inulin*|metamucil';

// Words for a medicine or a dose, folded.
const _medicineWords =
    'pill|pills|pastila|pastile|pastilele|pastilei|pastilelor|comprimat*|capsule|capsules|capsula|capsulele|'
    'tablet|tablets|tableta|tablete|drajeu*|dragee*|somnifer*|antinevralgic*|paduden|fasconal|benadryl|tums|'
    'zzzquil|nyquil|dayquil|advil|tylenol|motrin|aleve|excedrin|panadol|medicine|medicines|medication|medications|meds|medicament*|antibiotic*|antiacid*|antacid*|'
    'laxativ*|laxative*|diuretic*|insulin*|omeprazol*|pantoprazol*|esomeprazol*|loratadin*|desloratadin*|'
    'cetirizin*|claritin|aerius|zyrtec|nospa|drotaverin*|smecta|espumisan|metoclopramid*|loperamid*|imodium|'
    'antihistamin*|decongestant*|fervex|theraflu|coldrex|strepsils|nurofen|paracetamol*|aspirin*|ibuprofen*|'
    'contraceptiv*|anticonceptional*|steroid*|orlistat|ozempic|semaglutid*|wegovy|saxenda|liraglutid*|mounjaro|'
    'tirzepatid*|phentermin*|sibutramin*|picaturi|dose|doza|dozei';

// Two or three words that name a supplement or a medicine together, folded.
const _phrases = {
  'fish oil',
  'cod liver oil',
  'ulei de peste',
  'vit c',
  'vit d',
  'vit b',
  'folic acid',
  'acid folic',
  'fat burner',
  'fat burners',
  'protein powder',
  'omega 3',
  'pre workout',
  'cough syrup',
  'sirop de tuse',
  'cough drops',
  'b complex',
  'fiber gummies',
  'fibre gummies',
  'gummy vitamins',
  'sleeping pill',
  'sleeping pills',
  'sleeping tablet',
  'sleeping tablets',
};

// Words for a pill's shape, folded: the only ones a sweet or a coffee next
// to them can make food ("capsule de cafea", "coffee capsules").
const _pillShapes = {
  'pill',
  'pills',
  'pastila',
  'pastile',
  'pastilele',
  'capsule',
  'capsules',
  'capsula',
  'capsulele',
  'tablet',
  'tablets',
  'tableta',
  'tablete',
};

// Sweets and coffee whose names hold a pill-shape word ("capsule de cafea",
// "mint pills").
const _sweetWords = {
  'mint',
  'mints',
  'menta',
  'mentolate',
  'ciocolata',
  'chocolate',
  'bomboane',
  'bomboana',
  'cafea',
  'coffee',
  'espresso',
  'nespresso',
};

// Supplements and medicines are never food items (round-3 finding E): "took
// 4 melatonin" is not a meal, so meal reading leaves such names out of its
// items (MealReading.notFood keeps them apart) and looksLikeFoodName says no.
// The red-flag rules still read the person's own words; nothing here changes
// what they see (0003).
//
// The medicine names include the red-flag matcher's medicinesHighRisk and
// medicinesOther lists (read only), so a medicine those lists know is never
// proposed as food either. The stimulant names are a copy (the matcher's own
// list is private): a change there must be made here too.
//
// Herbal remedies (round-3c review, finding 3; review 2, findings 3, 4 and
// 6). One rule, from the evidence:
// 1. A herb taken only for its effect on the body, or with a strong
//    interaction at the amounts people take it, is a medicine in every form,
//    its tea included: St John's wort (sunătoare, pojarniță, hypericum)
//    speeds up the breakdown of medicines and lowers the effect of the
//    contraceptive pill, ciclosporin and warfarin, and with SSRIs risks
//    serotonin syndrome (Henderson et al. 2002, Br J Clin Pharmacol
//    54(4):349-56, PMID 12392581, checked; NHS Specialist Pharmacy Service
//    and the MHRA Drug Safety Update say the same, not opened from this
//    session); valerian is sedating, ginkgo adds to blood thinners, kava and
//    black cohosh (liver), yohimbe (heart) and the stimulant laxatives
//    senna, cascara and frangula (crușin) are taken only for their effect
//    (NCCIH herb fact sheets and SPS; not opened from this session).
//    Herbs that are also everyday food or tea (chamomile, ginger, green
//    tea) are not in this rule: research/areas/06-medications-supplements.md
//    A4 lists them among those that can add to warfarin, as case reports
//    (evidence C) and green tea "in large amounts", so as a drink they are
//    a drink (rule 3); what to tell someone on warfarin about them belongs
//    to that advice, not to this list.
// 2. A herb taken for a symptom is a medicine in a medicine's form (syrup,
//    drops, tincture, pills, lozenges, gummies), and so is such a form named
//    by the symptom ("sirop pentru tuse", "sirop de soc pentru răceală",
//    "bomboane de tuse" like "cough drops"): ribwort plantain (pătlagină) is
//    an EU "traditional herbal medicinal product used for the relief of
//    cough" (EMA HMPC monograph Plantaginis lanceolatae folium, Revision 1,
//    EMA/HMPC/887979/2022, first published 14/08/2024; its wording not
//    re-read from this session), and so are ivy (iederă, Prospan), thyme
//    (cimbru) and pelargonium syrups. Gummies named by what they are for
//    ("sleep gummies", "jeleuri pentru somn", "weight loss gummies") are the
//    same; "jeleuri la somn" (at bedtime) is sweets.
// 3. A tea is a drink whatever it is drunk for ("ceai pentru tuse",
//    "chamomile tea for sleep"), as is a plain herbal tea with a traditional
//    use: linden (tei) has an EMA monograph for cough and cold and for mental
//    stress (EMA HMPC community herbal monograph Tiliae flos, 2012; its
//    interaction and undesirable-effect sections not read from this
//    session). The peppermint and chamomile safety lines were not checked
//    against a primary source here (NCCIH's "Peppermint oil" page is about
//    the oil, and the chamomile line came through HealthDay), so this rule
//    rests on tea being a drink people log, not on those pages. Plantain or
//    thyme tea, fruit tea and syrups for drinks (soc, zmeură) are drinks too.
// The red-flag rules read the person's words whatever this says (0003).
import '../food/taxonomy.dart' show FoodTaxonomy, foldForSearch;
import '../safety/medicines.dart' show medicinesHighRisk, medicinesOther;

/// Whether [name] (any case, with or without diacritics) names a supplement
/// or a medicine rather than a food: "melatonin", "vitamin D", "2 pastile
/// de magneziu", "melatonin gummies", "jeleuri cu melatonină", "ibuprofen".
/// The item's head decides (round-3 review, items 4 and 5): a food or a
/// drink that only names a nutrient, a dose or a pill-like word is food
/// ("iaurt cu probiotice", "omega 3 eggs", "o doză de cola", "biscuiți cu
/// picături de ciocolată"). A medicine's own name is never food, whatever
/// is next to it ("ceai laxativ", "nurofen cu cafea").
bool isSupplementOrMedicine(String name) => switch (notFoodKind(name)) {
  NotFoodKind.medicine || NotFoodKind.supplement => true,
  NotFoodKind.food || NotFoodKind.none => false,
};

/// The first word of [name] that makes it a supplement or a medicine, or
/// null.
String? supplementOrMedicineWord(String name) =>
    isSupplementOrMedicine(name) ? supplementsAndMedicinesIn(name).firstOrNull : null;

/// What an item's name is, by its head (see [isSupplementOrMedicine]).
enum NotFoodKind {
  /// A medicine's name is in it: never food.
  medicine,

  /// Its head is a supplement: a nutrient on its own ("calciu", "vitamin
  /// c with chocolate"), or a pill, a capsule or a gummy with one
  /// ("magnesium tablets", "jeleuri cu vitamina C").
  supplement,

  /// Its head is a food or a drink; a nutrient beside it is an ingredient
  /// ("lapte cu calciu", "electrolyte drink").
  food,

  /// Neither: no supplement, medicine or food word ("gummies", "drajeuri",
  /// "sirop de arțar"); the food list decides.
  none,
}

/// The kind of the item named [name]. When it lists more than one thing
/// ("melatonin and eggs"), a medicine wins, then a supplement.
NotFoodKind notFoodKind(String name) {
  final kinds = [for (final segment in _segments(name)) _read(segment).kind];
  for (final kind in NotFoodKind.values) {
    if (kinds.contains(kind)) return kind;
  }
  return NotFoodKind.none;
}

/// Whether the helper's item, named [food] in the person's words and
/// [foodEn] in English, is a supplement or a medicine (round-3 review, item
/// 4): a medicine's name in either makes it one; a supplement in either
/// does, unless one of the two names reads as a food ("iaurt probiotic"
/// with "probiotics").
bool isNotFoodItem(String food, String foodEn) {
  final kinds = {notFoodKind(food), notFoodKind(foodEn)};
  if (kinds.contains(NotFoodKind.medicine)) return true;
  return kinds.contains(NotFoodKind.supplement) && !kinds.contains(NotFoodKind.food);
}

/// Whether [name] is only a pill's, a gummy's or a dose's word, with a
/// count or an article ("gummies", "3 jeleuri", "o doză"): beside a
/// supplement it is the supplement's (round-3 review, item 2).
bool isNotFoodShape(String name) {
  final tokens = [for (final segment in _segments(name)) ...segment];
  return tokens.any((t) => t.kind == _Class.strongShape || t.kind == _Class.weakShape) &&
      tokens.every(
        (t) =>
            t.kind == _Class.strongShape ||
            t.kind == _Class.weakShape ||
            t.kind == _Class.linker ||
            _countWords.contains(t.text) ||
            RegExp(r'^[0-9]+$').hasMatch(t.text),
      );
}

/// Whether [name] is only a pill's, a gummy's or a dose's word (see
/// [isNotFoodShape]) that goes with a supplement or a medicine in the
/// person's own [text] ("3 melatonin gummies"): only then is it the
/// supplement's. Gummies said apart from the supplement ("un sandviș și 2
/// jeleuri, și am luat vitamina D") or oil on a salad stay food (round-3
/// review, item 2).
///
/// Each time the word is said counts on its own (round-3c finding 2): in
/// "jeleuri cu vitamina D și jeleuri haribo" the second gummies are sweets,
/// so "jeleuri" is not moved.
bool isNotFoodShapeIn(String name, String text) {
  if (!isNotFoodShape(name)) return false;
  final shapes = [
    for (final segment in _segments(name))
      for (final t in segment)
        if (t.kind == _Class.strongShape || t.kind == _Class.weakShape) t.text,
  ];
  return shapes.isNotEmpty && shapes.every((s) => isOnlyNotFoodIn(s, text));
}

/// Whether [said] is in the person's [text] and every time it is said it is
/// part of a supplement or a medicine ("jeleuri" in "jeleuri cu vitamina
/// D"), not once a food beside it ("jeleuri cu vitamina D și jeleuri
/// haribo"; round-3c finding 2). Each listed thing is read on its own.
bool isOnlyNotFoodIn(String said, String text) {
  final folded = foldForSearch(said);
  if (folded.isEmpty) return false;
  var seen = false;
  for (final segment in _segments(text)) {
    final words = ' ${segment.map((t) => t.text).join(' ')} ';
    if (!words.contains(' $folded ')) continue;
    seen = true;
    if (!_read(segment).found.any((n) => ' $n '.contains(' $folded '))) return false;
  }
  return seen;
}

/// How many times [said] is said in the person's [text] as part of a
/// supplement or a medicine: the helper's items with that name that are the
/// supplement's, the rest being food (round-3c review 2, finding 5: two
/// "jeleuri" for "jeleuri cu vitamina D și jeleuri haribo" are one each).
int notFoodTimesIn(String said, String text) {
  final folded = foldForSearch(said);
  // Said on its own, not inside another name ("ulei" in "ulei de pește").
  return [for (final segment in _segments(text)) ..._read(segment).found].where((n) => n == folded).length;
}

/// Whether the words from [start] to [end] (exclusive) of [words], the
/// person's folded words with clause marks as words ("|", ".", "?"), are
/// part of a supplement or a medicine in the thing they are said in: the
/// phone's reader asks this for each food it finds, so one gummy word
/// inside a supplement does not take every gummy in the message with it
/// (round-3c finding 2).
bool isNotFoodWordsAt(List<String> words, int start, int end) {
  if (start < 0 || end > words.length || start >= end) return false;
  bool cut(String w) => _separators.contains(w) || foldForSearch(w).isEmpty || const {'|', '.', '?', ':'}.contains(w);
  var a = start;
  while (a > 0 && !cut(words[a - 1])) {
    a--;
  }
  var b = end;
  while (b < words.length && !cut(words[b])) {
    b++;
  }
  // Every word of the food said, less "de" or "cu", is the supplement's or
  // the medicine's own ("sirop de soc" in "sirop de soc pentru răceală").
  final said = foldForSearch(words.sublist(start, end).join(' ')).split(' ').where((w) => w.isNotEmpty);
  final own = {for (final n in supplementsAndMedicinesIn(words.sublist(a, b).join(' '))) ...n.split(' ')};
  final content = said.where((w) => !_linkers.contains(w)).toList();
  return content.isNotEmpty && content.every(own.contains);
}

const _countWords = {
  'a', 'an', 'one', 'two', 'three', 'some', 'o', 'un', 'una', 'doua', 'doi', 'trei', 'cateva', 'niste', 'x', //
};

/// Every supplement or medicine word in [text], in order, folded: what meal
/// reading keeps apart from the food (MealReading.notFood). A pill's or a
/// gummy's word is in it when it goes with one ("melatonin gummies" gives
/// "melatonin" and "gummies", round-3 review item 2), so the reader never
/// also proposes the gummies as sweets. A food's own nutrient words are not
/// ("iaurt cu probiotice"); a supplement taken with a food is ("yogurt with
/// my vitamins", "lapte și o pastilă de magneziu"). A medicine's name is
/// never left out, whatever is next to it: "melatonin with coffee" and
/// "nurofen cu cafea" are both seen.
List<String> supplementsAndMedicinesIn(String text) => [for (final segment in _segments(text)) ..._read(segment).found];

/// One thing said, as its words' classes.
class _Token {
  _Token(this.text, this.kind);

  final String text;
  final _Class kind;
}

enum _Class { medicine, nutrient, shapeNutrient, strongShape, weakShape, food, linker, mine, other }

/// [text] cut into the things it lists: at punctuation and at "and", "și",
/// "plus", "then". Each is a list of folded, classed words; a known phrase
/// ("fish oil", "sirop de tuse", "omega 3") is one word.
List<List<_Token>> _segments(String text) {
  final out = <List<_Token>>[];
  for (final part in text.split(RegExp(r'[,;.!?\n]+'))) {
    final words = foldForSearch(part).split(' ').where((w) => w.isNotEmpty).toList();
    var current = <_Token>[];
    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      if (_separators.contains(word)) {
        if (current.isNotEmpty) out.add(current);
        current = <_Token>[];
        continue;
      }
      (String, _Class)? phrase;
      for (final n in const [4, 3, 2]) {
        if (i + n > words.length) continue;
        final p = words.sublist(i, i + n).join(' ');
        if (_phrases[p] case final kind?) {
          phrase = (p, kind);
          break;
        }
      }
      if (phrase != null) {
        current.add(_Token(phrase.$1, phrase.$2));
        i += phrase.$1.split(' ').length - 1;
        continue;
      }
      // "cast iron pan" is no supplement.
      final castIron = word == 'iron' && i > 0 && words[i - 1] == 'cast';
      current.add(_Token(word, castIron ? _Class.other : _classOf(word)));
    }
    if (current.isNotEmpty) out.add(current);
  }
  return [for (final segment in out) _resolveShapeNutrients(segment)];
}

/// A word that is a supplement only as gummies, pills or a syrup ("apple
/// cider vinegar gummies", "elderberry gummies", "turmeric capsules"; round-3
/// review, item 2) is a nutrient next to such a word, and food or nothing
/// otherwise ("salată cu oțet de mere").
///
/// What a medicine's form is for ("sleep gummies", "jeleuri pentru somn",
/// "sirop pentru tuse") counts only when said right by it or joined by
/// "pentru", "for" or "de": "jeleuri la somn" is sweets at bedtime (round-3c
/// review 2, finding 1). A symptom said with "pentru" or "for" names a
/// medicine's form anywhere before it, with the herb between them ("sirop de
/// soc pentru răceală"), and makes cough sweets one ("bomboane de tuse",
/// like "cough drops"); a tea stays a drink (rule 3 above).
List<_Token> _resolveShapeNutrients(List<_Token> segment) {
  if (!segment.any((t) => t.kind == _Class.shapeNutrient)) return segment;
  bool form(_Token t, {required bool symptom}) =>
      t.kind == _Class.strongShape ||
      _supplementShapeWords.contains(t.text) ||
      t.text.startsWith('jeleu') ||
      t.text.startsWith('drajeu') ||
      t.text.startsWith('dragee') ||
      (symptom && _symptomSweets.contains(t.text));

  // The index of the medicine's form the word at [i] goes with, or -1.
  int partner(int i) {
    final word = segment[i].text;
    final purpose = _purposeWords.contains(word);
    final symptom = _symptomWords.contains(word);
    for (final step in const [-1, 1]) {
      for (var j = i + step; j >= 0 && j < segment.length; j += step) {
        final t = segment[j];
        if (t.kind == _Class.linker) {
          if (purpose && !_purposeLinkers.contains(t.text)) break;
          continue;
        }
        if (form(t, symptom: symptom)) return j;
        break;
      }
    }
    if (symptom && i > 0 && const {'pentru', 'for'}.contains(segment[i - 1].text)) {
      for (var j = i - 2; j >= 0; j--) {
        if (form(segment[j], symptom: true)) return j;
      }
    }
    return -1;
  }

  final out = [...segment];
  for (final (i, t) in segment.indexed) {
    if (t.kind != _Class.shapeNutrient) continue;
    final j = partner(i);
    if (j < 0) {
      final purpose = _purposeWords.contains(t.text);
      out[i] = _Token(t.text, !purpose && (t.text.contains(' ') || _isFoodWord(t.text)) ? _Class.food : _Class.other);
      continue;
    }
    out[i] = _Token(t.text, _Class.nutrient);
    // Cough sweets are the medicine's form ("bomboane de tuse").
    if (segment[j].kind == _Class.food) out[j] = _Token(segment[j].text, _Class.weakShape);
    // The herb between the form and "pentru tuse" is the medicine's own
    // ("soc" in "sirop de soc pentru răceală"), as the tea is in "ceai de
    // senna".
    for (var k = j + 1; k < i; k++) {
      final between = out[k];
      if (between.kind == _Class.food || between.kind == _Class.other) out[k] = _Token(between.text, _Class.nutrient);
    }
  }
  return out;
}

// The weak shapes that make a shape-only supplement one: gummies, a syrup,
// drops or a powder; not oil, a can or a sachet.
const _supplementShapeWords = {
  'gummies', 'gummy', 'sirop', 'siropul', 'syrup', 'drops', 'drop', 'picaturi', 'picaturile', 'picatura', //
  'powder', 'pudra',
};

// Supplements only as gummies, pills or a syrup, folded (see
// [_resolveShapeNutrients]): herbs taken for a symptom (rule 2 above), what
// a medicine's form is for ([_purposeWords]) and supplement brands sold as
// gummies (round-3c finding 1). Next to anything else they are a food or
// nothing ("somn la grătar" is catfish, "energy drink", "pui cu cimbru").
const _shapeNutrientWords = {
  'acv', 'elderberry', 'elderberries', 'sambucus', 'turmeric', 'curcuma', //
  // Herbs for a cough or a cold (rule 2).
  'patlagina', 'patlagini', 'plantain', 'iedera', 'ivy', 'cimbru', 'cimbrisor', 'thyme', 'pelargonium', //
  'olly', 'goli', 'mushroom', 'mushrooms', //
  ..._purposeWords,
};

// What a medicine's form is for, folded, English and Romanian alike
// (round-3c review 2, finding 2): "sleep gummies", "jeleuri pentru somn",
// "weight loss gummies", "jeleuri de slăbit". Only right by the form or
// joined by [_purposeLinkers].
const _purposeWords = {
  ..._symptomWords,
  'sleep', 'somn', 'somnul', 'hair', 'par', 'parul', 'keto', 'immunity', 'immune', 'imunitate', 'imunitatea', //
  'stress', 'stres', 'energy', 'energie', 'beauty', 'frumusete', 'slabit', 'slabire', 'detox', 'focus', 'skin', //
  'piele', 'nails', 'unghii', 'calm', 'calmare', 'relax', 'relaxare', 'relaxing', 'hangover', 'mahmureala', //
  'prenatal', 'prenatale', 'sarcina', 'libido', 'gut', 'digestion', 'digestive', 'digestie', 'bones', 'bone', //
  'oase', 'memory', 'memorie', 'brain', 'mood', 'dispozitie', 'menopause', 'menopauza', 'fertility', //
  'fertilitate', 'joints', 'joint', 'articulatii', 'weight loss', 'gut health', 'pierdere in greutate', //
};

// Symptoms a medicine's form is named by ("sirop pentru tuse", "bomboane de
// tuse", "cough drops"), folded.
const _symptomWords = {
  'tuse', 'tusea', 'cough', 'raceala', 'raceli', 'gat', 'gatul', 'throat', 'gripa', 'flu', //
};

// Linkers that join a form to what it is for.
const _purposeLinkers = {'pentru', 'for', 'de'};

// Sweets that are a medicine's form when named by a symptom ("bomboane de
// tuse"), folded.
const _symptomSweets = {'bomboane', 'bomboana', 'bomboanele', 'candy', 'candies', 'sweets'};

_Class _classOf(String word) {
  if (_medicineExact.contains(word) || _medicinePrefixes.any(word.startsWith)) return _Class.medicine;
  if (_nutrientExact.contains(word) || _nutrientPrefixes.any(word.startsWith)) return _Class.nutrient;
  if (_shapeNutrientWords.contains(word)) return _Class.shapeNutrient;
  if (_strongShapes.contains(word) || word.startsWith('comprimat') || word.startsWith('softgel')) {
    return _Class.strongShape;
  }
  if (_weakShapes.contains(word) || word.startsWith('drajeu') || word.startsWith('dragee')) return _Class.weakShape;
  if (_linkers.contains(word)) return _Class.linker;
  if (_mine.contains(word)) return _Class.mine;
  if (_isFoodWord(word)) return _Class.food;
  return _Class.other;
}

bool _isFoodWord(String word) {
  if (word.length < 2) return false;
  final foods = _foodWords;
  if (foods.contains(word)) return true;
  // "orange" for the list's "oranges".
  if (foods.contains('${word}s') || foods.contains('${word}es')) return true;
  for (final ending in _foodEndings) {
    if (word.length > ending.length + 2 && word.endsWith(ending)) {
      if (foods.contains(word.substring(0, word.length - ending.length))) return true;
    }
  }
  return false;
}

/// What one listed thing is, and its supplement and medicine words.
({NotFoodKind kind, List<String> found}) _read(List<_Token> segment) {
  // The thing's parts, cut at "cu", "de", "with", "of": the first part
  // with a food, supplement or medicine word is the head; a part with only
  // a pill's or a gummy's word waits for the next ("capsule de cafea",
  // "pastile de magneziu", "jeleuri cu melatonină").
  final parts = <List<_Token>>[[]];
  // The linker before each part ("de" in "ceai de senna"), or null.
  final linkBefore = <String?>[null];
  for (final token in segment) {
    if (token.kind == _Class.linker) {
      if (parts.last.isNotEmpty) {
        parts.add([]);
        linkBefore.add(token.text);
      }
    } else {
      parts.last.add(token);
    }
  }
  bool has(List<_Token> part, _Class kind) => part.any((t) => t.kind == kind);
  bool shape(List<_Token> part) => has(part, _Class.strongShape) || has(part, _Class.weakShape);
  bool notFoodWord(_Token t) =>
      t.kind == _Class.medicine ||
      t.kind == _Class.nutrient ||
      t.kind == _Class.strongShape ||
      t.kind == _Class.weakShape;

  final found = <_Token>{};
  final waiting = <_Token>[];
  var kind = NotFoodKind.none;
  var i = 0;
  for (; i < parts.length; i++) {
    final part = parts[i];
    if (has(part, _Class.medicine)) {
      kind = NotFoodKind.medicine;
      found.addAll(waiting);
      for (final (j, t) in part.indexed) {
        // "ceai laxativ": the tea is the medicine's too.
        final byMedicine =
            (j > 0 && part[j - 1].kind == _Class.medicine) ||
            (j + 1 < part.length && part[j + 1].kind == _Class.medicine);
        if (notFoodWord(t) || (t.kind == _Class.food && byMedicine)) found.add(t);
      }
      break;
    }
    if (has(part, _Class.food)) {
      kind = NotFoodKind.food;
      // "ceai de senna", "tea of valerian": the tea is the medicine's, as in
      // "senna tea" (round-3 review, item 3). "Cafea cu nurofen" stays two
      // things.
      if (i + 1 < parts.length &&
          _ofLinkers.contains(linkBefore[i + 1]) &&
          has(parts[i + 1], _Class.medicine) &&
          !has(part, _Class.nutrient)) {
        kind = NotFoodKind.medicine;
        found
          ..addAll(waiting)
          ..addAll(part.where((t) => t.kind == _Class.food || notFoodWord(t)))
          ..addAll(parts[i + 1].where((t) => notFoodWord(t) || t.kind == _Class.food));
        for (var j = i + 2; j < parts.length; j++) {
          found.addAll(parts[j].where(notFoodWord));
        }
        i = parts.length + 1;
      }
      break;
    }
    if (has(part, _Class.nutrient)) {
      kind = NotFoodKind.supplement;
      found
        ..addAll(waiting)
        ..addAll(part.where(notFoodWord));
      break;
    }
    if (shape(part)) waiting.addAll(part.where(notFoodWord));
  }
  if (i > parts.length) {
    // Done above.
  } else if (i == parts.length) {
    // Only a pill's word, with nothing after it: "pills", "pastile", but
    // not "gummies" or "drajeuri", which are sweets on their own.
    if (waiting.any((t) => t.kind == _Class.strongShape)) {
      kind = NotFoodKind.supplement;
      found.addAll(waiting);
    }
  } else if (kind == NotFoodKind.food) {
    // After a food: a nutrient is the food's ingredient ("iaurt cu
    // probiotice", "eggs with omega 3"), and a sweet's word with a food is
    // too ("cu picături de ciocolată"). A medicine, a pill or a gummy with a
    // supplement, or "my vitamins" is something taken with the food.
    for (var j = i + 1; j < parts.length; j++) {
      final part = parts[j];
      if (has(part, _Class.medicine)) {
        found.addAll(part.where(notFoodWord));
        continue;
      }
      if (has(part, _Class.food)) continue;
      if ((has(part, _Class.nutrient) && (shape(part) || has(part, _Class.mine)))) {
        found.addAll(part.where(notFoodWord));
      } else if (shape(part) && !has(part, _Class.nutrient)) {
        final next = j + 1 < parts.length ? parts[j + 1] : const <_Token>[];
        if (has(next, _Class.food)) {
          j++;
        } else if (has(next, _Class.medicine) || has(next, _Class.nutrient)) {
          found
            ..addAll(part.where(notFoodWord))
            ..addAll(next.where(notFoodWord));
          j++;
        } else if (has(part, _Class.strongShape)) {
          found.addAll(part.where(notFoodWord));
        }
      }
    }
  } else {
    // After a supplement or a medicine: more of its own words count
    // ("pastile de magneziu și zinc" is cut before), a food does not
    // ("melatonin with coffee" leaves the coffee).
    for (var j = i + 1; j < parts.length; j++) {
      found.addAll(parts[j].where(notFoodWord));
    }
  }
  final ordered = [
    for (final t in segment)
      if (found.contains(t)) t.text,
  ];
  return (kind: kind, found: ordered);
}

final _medicines = _parse([medicinesHighRisk, medicinesOther, _stimulants, _medicineWords].join('|'));
final _nutrients = _parse(_supplements);
Set<String> get _medicineExact => _medicines.$1;
List<String> get _medicinePrefixes => _medicines.$2;
Set<String> get _nutrientExact => _nutrients.$1;
List<String> get _nutrientPrefixes => _nutrients.$2;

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

// Supplements that are also a food's ingredient, folded: a food or a drink
// with one is food ("iaurt cu probiotice", "electrolyte drink", "ceai de
// echinacea"), and one on its own is a supplement. Names that are also food
// on their own (turmeric, whey) are left out: a supplement named with them
// still has its own word ("capsule", "pill").
const _supplements =
    'vitamin*|multivitamin*|magnesium|magneziu*|zinc|zincul|calcium|calciu|calciul|omega3|probiotic|probiotics|'
    'probiotice|probioticele|collagen|colagen*|biotin*|selenium|seleniu*|electrolyte*|electroliti*|echinacea|ginseng|'
    'ashwagandha|chlorella|b12|b6|d3|k2|lutein*|spirulina|potassium|potasiu*|iron|fier|fierul|vitd|vitd3|vitc|vitb|'
    'vitb12|bcomplex|folat*|folate|cromium|crom|chromium|iod|iodine|psyllium|inulin*';

// Medicines and supplements that are never a food's ingredient, folded:
// their name makes the item one, whatever is next to it ("ceai laxativ",
// "melatonin with coffee").
const _medicineWords =
    'melatonin*|supplement*|supliment*|creatine|creatina|glucosamine|glucozamin*|coenzym*|q10|metamucil|cbd|'
    'somnifer*|antinevralgic*|paduden|fasconal|benadryl|tums|zzzquil|nyquil|dayquil|advil|tylenol|motrin|aleve|'
    'excedrin|panadol|medicine|medicines|medication|medications|meds|medicament*|antibiotic*|antiacid*|antacid*|'
    'laxativ*|laxative*|diuretic*|insulin*|omeprazol*|pantoprazol*|esomeprazol*|loratadin*|desloratadin*|'
    'cetirizin*|claritin|aerius|zyrtec|nospa|drotaverin*|smecta|espumisan|metoclopramid*|loperamid*|imodium|'
    'antihistamin*|decongestant*|fervex|theraflu|coldrex|strepsils|nurofen|paracetamol*|aspirin*|ibuprofen*|'
    'contraceptiv*|anticonceptional*|steroid*|orlistat|ozempic|semaglutid*|wegovy|saxenda|liraglutid*|mounjaro|'
    'tirzepatid*|phentermin*|sibutramin*|enap|eferalgan|efferalgan|faringosept|parasinus|triferment|mezym|linex|'
    // Round-3 review, item 3: brands and weight-loss drugs people name.
    'magnerot|supradyn|berocca|panangin|aspacardin|doppelherz|emergenc|bioflorin|ibusinus|mydocalm|detralex|'
    'spasmopan|ulcosan|duphalac|carnitin*|lcarnitin*|garcinia|hydroxycut|glutamin*|valerian*|propolis|'
    'preworkout|strattera|atomoxetin*|qsymia|contrave|mysimba|reductil|xenical|alli|ephedra|senna|hypericum|'
    // Round-3c finding 3, rule 1: herbs with effects on medicines or the body,
    // and medicine-form brands.
    'sunatoare*|pojarnit*|kava|ginkgo|yohimb*|cohosh|cimicifug*|cascara|frangul*|crusin|prospan|centrum|'
    'vitafusion|hairburst|sugarbearhair';

// Stimulants (round-3 review, item 3): the same names the red-flag
// stimulant check-in reads (lib/src/safety, frozen), so "took 2 ritalin" is
// never a food item.
const _stimulants =
    'ritalin*|concerta|medikinet|equasym|methylphenid*|metilfenid*|elvanse|vyvanse|lisdexamf*|adderall|'
    'amfetamin*|amphetamin*|dexamfet*|dexamphet*|modafinil|ephedrin*|efedrin*|fentermin*|clenbuterol|addy|cocain*';

// Two or three words that name a supplement or a medicine together, folded,
// with what they are.
const _phrases = {
  'fish oil': _Class.nutrient,
  'cod liver oil': _Class.nutrient,
  'ulei de peste': _Class.nutrient,
  'vit c': _Class.nutrient,
  'vit d': _Class.nutrient,
  'vit b': _Class.nutrient,
  'folic acid': _Class.nutrient,
  'acid folic': _Class.nutrient,
  'omega 3': _Class.nutrient,
  'b complex': _Class.nutrient,
  'apple cider vinegar': _Class.shapeNutrient,
  'cider vinegar': _Class.shapeNutrient,
  'otet de mere': _Class.shapeNutrient,
  'alka seltzer': _Class.medicine,
  'emergen c': _Class.medicine,
  'raspberry ketone': _Class.medicine,
  'raspberry ketones': _Class.medicine,
  'st john s': _Class.medicine,
  'st johns wort': _Class.medicine,
  'st john s wort': _Class.medicine,
  'saint john s wort': _Class.medicine,
  'saint johns wort': _Class.medicine,
  'propolis drops': _Class.medicine,
  'fat burner': _Class.medicine,
  'fat burners': _Class.medicine,
  'pre workout': _Class.medicine,
  'cough syrup': _Class.medicine,
  'sirop de tuse': _Class.medicine,
  'cough drops': _Class.medicine,
  'fiber gummies': _Class.medicine,
  'fibre gummies': _Class.medicine,
  'gummy vitamins': _Class.medicine,
  'sleeping pill': _Class.medicine,
  'sleeping pills': _Class.medicine,
  'sleeping tablet': _Class.medicine,
  'sleeping tablets': _Class.medicine,
  // Sweets shaped like gummies (round-3c findings 1 and 4): a dose's word
  // that is no supplement's shape on its own ("keto gummy bears" is candy,
  // "vitamin gummy bears" is not).
  'weight loss': _Class.shapeNutrient,
  'gut health': _Class.shapeNutrient,
  'pierdere in greutate': _Class.shapeNutrient,
  'gummy bears': _Class.weakShape,
  'gummy bear': _Class.weakShape,
  'gummy worms': _Class.weakShape,
  'jelly beans': _Class.weakShape,
  'ursuleti gumati': _Class.weakShape,
  'ursuleti de guma': _Class.weakShape,
};

// A pill's shape, folded: a supplement or a medicine even on its own
// ("took 2 pills"), but food with a food word ("mint pills", "capsule de
// cafea", "coffee capsules"). Words starting "comprimat" and "softgel" too.
const _strongShapes = {
  'pill', 'pills', 'pastila', 'pastile', 'pastilele', 'pastilei', 'pastilelor', 'capsule', 'capsules', 'capsula', //
  'capsulele', 'tablet', 'tablets', 'tableta', 'tablete', 'tabletele', 'lozenge', 'lozenges', 'efervescent', //
  'efervescente', 'effervescent', 'tinctura', 'tincturi', 'tincture', 'tinctures', //
};

// A dose's or a sweet's shape, folded: a supplement only with one ("melatonin
// gummies", "jeleuri cu melatonină", "o doză de vitamina D"), otherwise
// sweets, a drink or nothing ("gummies", "drajeuri", "o doză de cola",
// "picături de ciocolată", "ulei de măsline"). Words starting "drajeu" and
// "dragee" too.
const _weakShapes = {
  'gummies', 'gummy', 'jeleu', 'jeleuri', 'jeleurile', 'doza', 'dozei', 'dozele', 'dose', 'doses', 'picaturi', //
  'picaturile', 'picatura', 'drops', 'drop', 'oil', 'ulei', 'uleiul', 'sirop', 'siropul', 'syrup', 'powder', //
  'pudra', 'praf', 'plic', 'plicuri', 'plicul', 'sachet', 'sachets',
};

// Words that join a thing's parts ("jeleuri cu melatonină", "pastile de
// magneziu", "eggs with omega 3"), folded.
const _linkers = {'cu', 'de', 'din', 'with', 'of', 'from', 'in', 'into', 'la', 'pentru', 'for'};

// Linkers that make what follows the food's own kind ("ceai de senna").
const _ofLinkers = {'de', 'din', 'of', 'from'};

// Words that cut a message into the things it lists, folded.
const _separators = {'and', 'si', 'plus', 'apoi', 'then', 'also', 'iar', 'sau', 'or', 'dar', 'but'};

// "My vitamins": something of the person's taken with a food.
const _mine = {'my', 'mine', 'mea', 'mele', 'meu', 'mei', 'his', 'her', 'their', 'our', 'your'};

// Endings taken off a word before it is looked up as a food, folded.
const _foodEndings = [
  'urile',
  'urilor',
  'ului',
  'uri',
  'ele',
  'lor',
  'ul',
  'le',
  'ua',
  'ia',
  'ea',
  'es',
  'a',
  'e',
  'i',
  's',
];

// Foods and drinks, folded: the food list's one-word names and the words
// people use for what fortified foods and drinks are, less the shape and
// supplement words above.
final Set<String> _foodWords = {
  for (final node in FoodTaxonomy.standard.nodes)
    for (final name in [node.nameRo, node.nameEn])
      if (!foldForSearch(name).contains(' ')) foldForSearch(name),
  ..._everydayFoods,
}..removeWhere((w) => w.length < 2 || _strongShapes.contains(w) || _weakShapes.contains(w) || _classOfSupplement(w));

bool _classOfSupplement(String word) =>
    _medicineExact.contains(word) ||
    _medicinePrefixes.any(word.startsWith) ||
    _nutrientExact.contains(word) ||
    _nutrientPrefixes.any(word.startsWith);

const _everydayFoods = {
  'yogurt', 'yoghurt', 'yogurts', 'iaurt', 'iaurturi', 'milk', 'lapte', 'laptele', 'juice', 'juices', 'suc', //
  'sucul', 'water', 'apa', 'drink', 'drinks', 'bautura', 'bauturi', 'smoothie', 'shake', 'latte', 'cappuccino', //
  'coffee', 'cafea', 'cafeaua', 'espresso', 'nespresso', 'tea', 'ceai', 'cereal', 'cereals', 'cereale', 'bread', //
  'paine', 'bar', 'bars', 'baton', 'batoane', 'cookie', 'cookies', 'biscuit', 'biscuits', 'biscuiti', 'candy', //
  'candies', 'sweets', 'bomboane', 'bomboana', 'ciocolata', 'chocolate', 'cola', 'coke', 'pepsi', 'fanta', //
  'sprite', 'soda', 'limonada', 'lemonade', 'beer', 'bere', 'wine', 'vin', 'egg', 'eggs', 'ou', 'oua', 'ouale', //
  'cheese', 'branza', 'rice', 'orez', 'pasta', 'paste', 'soup', 'supa', 'ciorba', 'salad', 'salata', 'fruit', //
  'fructe', 'porridge', 'terci', 'oatmeal', 'oats', 'ovaz', 'muesli', 'granola', 'food', 'foods', 'mancare', //
  'alimente', 'spinach', 'spanac', 'mint', 'mints', 'menta', 'mentolate', 'cake', 'prajitura', 'pancakes', //
  'clatite', 'kefir', 'chefir', 'gum', 'guma', 'icecream', 'inghetata', 'nuts', 'nut', 'nuci', 'alune', //
  'migdale', 'almonds', 'seeds', 'seminte', 'yeast', 'drojdie', 'fulgi', 'flakes', 'brew', 'orange', 'oranges', //
  'portocala', 'mere', 'apples', 'vinegar', 'otet', //
};

// Turns what a person typed into engine-owned items (0005 part 1). The model
// reads the message (server/src/tasks.ts, the parse task); the engine checks
// its JSON again, matches each food to the food list and keeps only hints
// about portions. Grams and calories come later, from the portion table,
// never from the model. Without the model, localRead does a simpler,
// careful reading on the phone.
import '../food/taxonomy.dart';

enum ParseIntent { logFood, question, feeling, other }

/// How big the person said the portion was. The engine turns this into
/// grams later, through the portion table.
enum PortionHint { small, usual, large, unknown }

enum MealSlotHint { breakfast, lunch, dinner, snack, unknown }

/// One food or drink the person said they had.
class ReadItem {
  const ReadItem({
    required this.said,
    required this.food,
    required this.alternatives,
    required this.count,
    required this.hint,
    required this.needsPortionTap,
    required this.slot,
    this.amountWords = '',
    this.unit,
    this.whenWords = '',
  });

  /// The person's own words for the food.
  final String said;

  /// The best match in the food list; null when nothing matched (the app
  /// keeps [said] and asks).
  final FoodNode? food;

  /// Other close matches, best first (at most 3).
  final List<FoodNode> alternatives;

  /// How many the person said; 0 when they said none.
  final int count;

  final PortionHint hint;

  /// True when the app should ask one picture tap for the portion: a bowl
  /// or plate dish with no size and no count. At most one per meal.
  final bool needsPortionTap;

  final MealSlotHint slot;

  /// The person's words for how much ("un castron", "two slices").
  final String amountWords;

  /// The serving word in [amountWords], normalised: slice, glass, cup,
  /// bowl, plate, piece, portion or spoon. Null when there is none.
  final String? unit;

  /// The person's words for when ("azi la prânz").
  final String whenWords;

  @override
  String toString() =>
      'ReadItem($said -> ${food?.id}, count $count, ${hint.name}${unit == null ? '' : ', $unit'}'
      '${needsPortionTap ? ', tap' : ''})';
}

/// One message, read into items.
class MealReading {
  const MealReading({
    required this.intent,
    required this.language,
    required this.items,
    required this.symptoms,
    required this.fromModel,
  });

  final ParseIntent intent;

  /// 'ro', 'en' or 'mixed'.
  final String language;

  final List<ReadItem> items;

  /// Symptom phrases, word for word, for the red-flag rules to score. The
  /// model only copies them; the engine decides what they mean.
  final List<String> symptoms;

  /// Read by the model (readParsed) or on the phone (localRead).
  final bool fromModel;
}

const _topKeys = {'intent', 'language', 'items', 'symptoms'};
const _itemKeys = {'food', 'food_en', 'amount_words', 'count', 'meal', 'when_words'};
const _intents = {
  'log_food': ParseIntent.logFood,
  'question': ParseIntent.question,
  'feeling': ParseIntent.feeling,
  'other': ParseIntent.other,
};
const _slots = {
  'breakfast': MealSlotHint.breakfast,
  'lunch': MealSlotHint.lunch,
  'dinner': MealSlotHint.dinner,
  'snack': MealSlotHint.snack,
  'unknown': MealSlotHint.unknown,
};

/// Longest food or amount text accepted (characters), as the Worker checks.
const maxItemTextChars = 200;

/// Longest symptom phrase accepted, as the Worker checks.
const maxSymptomChars = 500;

/// Most items or symptoms in one message, as the Worker checks.
const maxParsedEntries = 30;

/// Reads the Worker's parse JSON (PARSE_SCHEMA in server/src/tasks.ts).
///
/// The JSON is checked again here and anything off the schema throws a
/// [FormatException]: a missing or extra key (a model that adds "kcal" or
/// "grams" is refused, not trimmed), a wrong type, a count below 0 or above
/// 50, a text longer than 200 characters.
MealReading readParsed(Map<String, Object?> json, FoodTaxonomy taxonomy) {
  Never fail(String why) => throw FormatException('Bad parse output: $why');

  void sameKeys(Map<String, Object?> map, Set<String> keys, String where) {
    for (final key in map.keys) {
      if (!keys.contains(key)) fail('unexpected key "$key" in $where');
    }
    for (final key in keys) {
      if (!map.containsKey(key)) fail('missing key "$key" in $where');
    }
  }

  sameKeys(json, _topKeys, 'message');
  final intent = _intents[json['intent']] ?? fail('intent');
  final language = json['language'];
  if (language is! String || !const {'ro', 'en', 'mixed'}.contains(language)) fail('language');
  final rawItems = json['items'];
  if (rawItems is! List || rawItems.length > maxParsedEntries) fail('items');
  final rawSymptoms = json['symptoms'];
  if (rawSymptoms is! List || rawSymptoms.length > maxParsedEntries) fail('symptoms');
  final symptoms = <String>[];
  for (final s in rawSymptoms) {
    if (s is! String || s.length > maxSymptomChars) fail('symptom');
    symptoms.add(s);
  }

  final drafts = <_Draft>[];
  for (final (index, raw) in rawItems.indexed) {
    if (raw is! Map) fail('item $index is not an object');
    final item = <String, Object?>{};
    for (final entry in raw.entries) {
      if (entry.key is! String) fail('item $index has a key that is not text');
      item[entry.key as String] = entry.value;
    }
    sameKeys(item, _itemKeys, 'item $index');
    String text(String key) {
      final value = item[key];
      if (value is! String || value.length > maxItemTextChars) fail('$key in item $index');
      return value;
    }

    final food = text('food');
    final foodEn = text('food_en');
    final amount = text('amount_words');
    final when = text('when_words');
    if (foldForSearch(food).isEmpty && foldForSearch(foodEn).isEmpty) fail('item $index has no food words');
    final count = item['count'];
    if (count is! int || count < 0 || count > 50) fail('count in item $index');
    final slot = _slots[item['meal']] ?? fail('meal in item $index');
    final (best, others) = _matchFood(food, foodEn, taxonomy);
    drafts.add(
      _Draft(
        said: food.trim().isEmpty ? foodEn : food,
        food: best,
        alternatives: others,
        count: count,
        hint: portionHintFor(amount),
        unit: servingWordIn(amount),
        amountWords: amount,
        whenWords: when,
        slot: slot,
      ),
    );
  }
  return MealReading(
    intent: intent,
    language: language,
    items: _finish(drafts, taxonomy),
    symptoms: symptoms,
    fromModel: true,
  );
}

class _Draft {
  _Draft({
    required this.said,
    required this.food,
    required this.alternatives,
    required this.count,
    required this.hint,
    required this.unit,
    required this.amountWords,
    required this.whenWords,
    required this.slot,
  });

  final String said;
  final FoodNode? food;
  final List<FoodNode> alternatives;
  final int count;
  final PortionHint hint;
  final String? unit;
  final String amountWords;
  final String whenWords;
  final MealSlotHint slot;
}

/// Sets [ReadItem.needsPortionTap]: at most one per meal slot, on the first
/// bowl or plate dish with no size, no serving word and no count.
List<ReadItem> _finish(List<_Draft> drafts, FoodTaxonomy taxonomy) {
  final asked = <MealSlotHint>{};
  return [
    for (final d in drafts)
      ReadItem(
        said: d.said,
        food: d.food,
        alternatives: d.alternatives,
        count: d.count,
        hint: d.hint,
        needsPortionTap:
            d.hint == PortionHint.unknown &&
            d.count == 0 &&
            d.unit == null &&
            d.food != null &&
            isBowlOrPlateDish(d.food!, taxonomy) &&
            asked.add(d.slot),
        slot: d.slot,
        amountWords: d.amountWords,
        unit: d.unit,
        whenWords: d.whenWords,
      ),
  ];
}

/// Food-list groups whose foods are served by the bowl or plate.
const bowlOrPlateGroups = {'soups', 'mains'};

/// True for a soup or main dish (or those groups themselves): portions
/// that vary a lot and need a picture tap when the person gave no size.
bool isBowlOrPlateDish(FoodNode food, FoodTaxonomy taxonomy) =>
    bowlOrPlateGroups.contains(food.id) || taxonomy.ancestors(food.id).any((a) => bowlOrPlateGroups.contains(a.id));

const _smallWords = {
  'mic', 'mica', 'mici', 'micut', 'micuta', 'putin', 'putina', 'putine', 'jumatate', 'sfert', //
  'small', 'little', 'half', 'quarter', 'tiny', 'mini', 'bit',
};
const _largeWords = {
  'mare', 'mari', 'multa', 'mult', 'multe', 'multi', 'dubla', 'dublu', 'imens', 'imensa', //
  'big', 'large', 'double', 'extra', 'huge', 'lot', 'lots', 'plenty',
};
const _usualWords = {
  'castron', 'castronel', 'bol', 'farfurie', 'portie', 'normal', 'normala', 'obisnuit', 'obisnuita', 'medie', //
  'mediu', 'bowl', 'plate', 'plateful', 'portion', 'serving', 'usual', 'regular', 'medium',
};

/// The size the person's [amountWords] say, in Romanian or English: "mic",
/// "puțin", "un pic", "jumătate", "small", "half" are small; "mare",
/// "multă", "dublă", "big", "double", "extra" are large; a bowl, plate or
/// portion with no size, or a serving word ("o felie", "two slices"), is
/// usual; nothing said is unknown. Small and large words together are
/// unknown.
PortionHint portionHintFor(String amountWords) {
  final words = foldForSearch(amountWords).split(' ').where((w) => w.isNotEmpty).toSet();
  if (words.isEmpty) return PortionHint.unknown;
  final small = words.any(_smallWords.contains) || _hasPhrase(amountWords, 'un pic');
  final large = words.any(_largeWords.contains);
  if (small && large) return PortionHint.unknown;
  if (small) return PortionHint.small;
  if (large) return PortionHint.large;
  if (words.any(_usualWords.contains) || servingWordIn(amountWords) != null) return PortionHint.usual;
  return PortionHint.unknown;
}

bool _hasPhrase(String text, String phrase) => ' ${foldForSearch(text)} '.contains(' $phrase ');

const _servingWords = {
  'felie': 'slice', 'felii': 'slice', 'feliuta': 'slice', 'slice': 'slice', 'slices': 'slice', //
  'pahar': 'glass', 'pahare': 'glass', 'paharel': 'glass', 'glass': 'glass', 'glasses': 'glass',
  'cana': 'cup', 'cani': 'cup', 'canuta': 'cup', 'ceasca': 'cup', 'cesti': 'cup', 'cup': 'cup', 'cups': 'cup',
  'mug': 'cup',
  'castron': 'bowl', 'castroane': 'bowl', 'castronel': 'bowl', 'bol': 'bowl', 'boluri': 'bowl', 'bowl': 'bowl',
  'bowls': 'bowl',
  'farfurie': 'plate', 'farfurii': 'plate', 'plate': 'plate', 'plates': 'plate', 'plateful': 'plate',
  'bucata': 'piece', 'bucati': 'piece', 'bucatica': 'piece', 'piece': 'piece', 'pieces': 'piece',
  'portie': 'portion', 'portii': 'portion', 'portion': 'portion', 'portions': 'portion', 'serving': 'portion',
  'servings': 'portion',
  'lingura': 'spoon', 'linguri': 'spoon', 'lingurita': 'spoon', 'lingurite': 'spoon', 'spoon': 'spoon',
  'spoons': 'spoon', 'spoonful': 'spoon', 'tablespoon': 'spoon', 'tablespoons': 'spoon', 'teaspoon': 'spoon',
  'teaspoons': 'spoon',
};

/// The serving word in [amountWords] ("o felie" → slice), or null.
String? servingWordIn(String amountWords) {
  for (final word in foldForSearch(amountWords).split(' ')) {
    final unit = _servingWords[word];
    if (unit != null) return unit;
  }
  return null;
}

const _stopWords = {
  'de', 'cu', 'si', 'la', 'in', 'din', 'pe', 'o', 'un', 'una', 'fara', 'sau', 'ca', //
  'of', 'with', 'and', 'the', 'a', 'an', 'on', 'without', 'or', 'some',
};

/// The best food-list match for [food] (the person's words) and [foodEn]
/// (the model's English name), and up to 3 alternatives.
///
/// Tries the whole of [food], then the whole of [foodEn], then the longest
/// run of words in either that is an exact name or alias ("piept de pui" in
/// "piept de pui la grătar"), then each word alone (only exact names or
/// aliases, so "fiert" in "ou fiert" adds nothing). A single food wins over
/// a group when it matches as well.
(FoodNode?, List<FoodNode>) _matchFood(String food, String foodEn, FoodTaxonomy taxonomy) {
  for (final query in [food, foodEn]) {
    final hits = taxonomy.search(query);
    if (hits.isEmpty) continue;
    final (best, others) = _pick(hits, foldForSearch(query));
    // An English plural that names a group ("eggs") means its single food
    // when the singular is one ("egg": hen eggs).
    final folded = foldForSearch(query);
    if (best!.isGroup && folded.endsWith('s') && folded.length > 3) {
      final singular = folded.substring(0, folded.length - 1);
      for (final node in taxonomy.search(singular)) {
        if (!node.isGroup && _rank(node, singular) == 0) {
          return (node, [best, ...others.where((n) => n != node)].take(3).toList());
        }
      }
    }
    return (best, others);
  }
  // The longest exact name inside either text, Romanian first.
  for (final query in [food, foodEn]) {
    final words = foldForSearch(query).split(' ').where((w) => w.isNotEmpty).toList();
    for (var length = words.length - 1; length >= 2; length--) {
      for (var start = 0; start + length <= words.length; start++) {
        final phrase = words.sublist(start, start + length);
        if (_stopWords.contains(phrase.first) || _stopWords.contains(phrase.last)) continue;
        final joined = phrase.join(' ');
        final hits = [
          for (final node in taxonomy.search(joined))
            if (_rank(node, joined) == 0) node,
        ];
        if (hits.isEmpty) continue;
        final (best, others) = _pick(hits, joined);
        return (best, others);
      }
    }
  }
  final words = [
    ...foldForSearch(food).split(' '),
    ...foldForSearch(foodEn).split(' ').reversed, // English puts the main word last
  ].where((w) => w.length >= 2 && !_stopWords.contains(w));
  final found = <FoodNode>[];
  for (final word in words) {
    final hits = [
      for (final node in taxonomy.search(word))
        if (_rank(node, word) == 0) node,
    ];
    if (hits.isEmpty) continue;
    final (best, _) = _pick(hits, word);
    for (final node in [best!, ...hits]) {
      if (!found.contains(node)) found.add(node);
    }
  }
  if (found.isEmpty) return (null, const []);
  // A single food named by one word beats a group named by another
  // ("ciorbă" names the soups, "perișoare" the soup itself).
  final ordered = [...found.where((n) => !n.isGroup), ...found.where((n) => n.isGroup)];
  return (ordered.first, ordered.skip(1).take(3).toList());
}

/// Picks the best-ranked hit, a single food over a group on a tie.
(FoodNode?, List<FoodNode>) _pick(List<FoodNode> hits, String query) {
  var best = hits.first;
  var bestRank = _rank(best, query);
  for (final node in hits.skip(1).take(20)) {
    final rank = _rank(node, query);
    if (rank < bestRank || (rank == bestRank && best.isGroup && !node.isGroup)) {
      best = node;
      bestRank = rank;
    }
  }
  return (
    best,
    [
      for (final node in hits)
        if (node != best) node,
    ].take(3).toList(),
  );
}

/// 0: [query] is a whole name or alias; 1: a name starts with it; 2: other.
int _rank(FoodNode node, String query) {
  var best = 2;
  for (final name in [node.nameRo, node.nameEn, ...node.aliases]) {
    final folded = foldForSearch(name);
    if (folded == query) return 0;
    if (folded.startsWith(query)) best = 1;
  }
  return best;
}

// ---------------------------------------------------------------------------
// Reading without the model.

final _indexes = Expando<_NameIndex>();

class _NameIndex {
  _NameIndex(FoodTaxonomy taxonomy) {
    for (final node in taxonomy.nodes) {
      for (final name in [node.nameRo, node.nameEn, ...node.aliases]) {
        final folded = foldForSearch(name);
        if (folded.isEmpty) continue;
        final list = byName.putIfAbsent(folded, () => []);
        if (!list.contains(node)) list.add(node);
        final length = folded.split(' ').length;
        if (length > longest) longest = length;
      }
    }
  }

  final Map<String, List<FoodNode>> byName = {};
  var longest = 1;
}

/// Short names that are also everyday words ("in" is flax, "somn" is
/// catfish and sleep, "ton" is tuna and tone). localRead takes them only
/// right after a count or a serving word ("3 mici", "o bucată de ton").
const _ambiguousNames = {
  'in', 'mac', 'mei', 'nap', 'bob', 'somn', 'ton', 'soc', 'rac', 'sole', 'mici', 'vin', 'rata', 'para', //
  'toba', 'cerb', 'sage', 'mint', 'dude', 'duda', 'pate', 'ied', 'pie', 'corn', 'lime', 'sos', 'tei', 'blat',
  'jam', 'gem', 'wrap', 'mare', 'mura', 'pui', 'cod', 'ham', 'boia',
};

const _countWords = {
  'un': 1, 'o': 1, 'una': 1, 'unu': 1, 'a': 1, 'an': 1, 'one': 1, //
  'doi': 2, 'doua': 2, 'two': 2, 'trei': 3, 'three': 3, 'patru': 4, 'four': 4, 'cinci': 5, 'five': 5,
  'sase': 6, 'six': 6, 'sapte': 7, 'seven': 7, 'opt': 8, 'eight': 8, 'noua': 9, 'nine': 9, 'zece': 10, 'ten': 10,
};

/// Words that cancel the food right after them ("fără zahăr", "no bread").
const _negations = {'fara', 'without', 'no', 'nu', 'not', 'nici'};

/// A negated verb cancels every food after it in the same clause ("nu am
/// mâncat pâine", "n-am mâncat", "I didn't eat bread").
const _verbNegations = {
  'nu', 'n', 'not', 'didn', 'didnt', 'don', 'dont', 'never', 'niciodata', 'haven', 'havent', 'hadn', 'hadnt', //
  'wasn', 'wasnt', 'nor', 'nici',
};

/// Words that end a clause for [_verbNegations].
const _clauseEnds = {'|', 'dar', 'but', 'insa', 'iar', 'apoi', 'then', 'though', 'although', 'however', 'totusi'};

/// A new "am" or "I" starts a new verb ("nu am mâncat pâine și am băut
/// cafea": the coffee counts).
const _subjects = {'am', 'i', 'we', 'eu'};

/// Articles: as a count they do not unlock an everyday word ("pe un ton
/// calm"), except for the names in [_articleOkNames] ("o pară").
const _articles = {'un', 'o', 'una', 'a', 'an'};
const _articleOkNames = {'para', 'mura', 'duda', 'wrap', 'pie'};

const _questionStarts = {
  'cate', 'cati', 'cata', 'how', 'what', 'which', 'why', 'should', 'can', 'could', 'does', 'do', 'is', 'are', //
  'pot', 'merita',
};
const _feelingWords = {
  'rau', 'greata', 'greturi', 'balonat', 'balonata', 'balonare', 'doare', 'durere', 'dureri', 'arsuri', 'ameteli', //
  'ametit', 'ametita', 'obosit', 'obosita', 'trist', 'trista', 'sick', 'nausea', 'nauseous', 'bloated', 'pain',
  'hurts', 'ache', 'aches', 'dizzy', 'tired', 'sad', 'unwell', 'cramps', 'crampe', 'heartburn',
};
const _eatingVerbs = {
  'mancat', 'baut', 'mananc', 'beau', 'luat', 'ate', 'eaten', 'had', 'drank', 'drunk', 'eat', 'drink', 'having', //
  'servit',
};

final _numberToken = RegExp(r'^\d+(?:[/,.\-–]\d+)*$');

const _slotWords = {
  'breakfast': MealSlotHint.breakfast,
  'pranz': MealSlotHint.lunch,
  'lunch': MealSlotHint.lunch,
  'cina': MealSlotHint.dinner,
  'dinner': MealSlotHint.dinner,
  'supper': MealSlotHint.dinner,
  'gustare': MealSlotHint.snack,
  'snack': MealSlotHint.snack,
};

const _roMarkers = {'am', 'si', 'cu', 'de', 'mancat', 'baut', 'azi', 'ieri', 'aseara', 'dimineata', 'o', 'un'};
const _enMarkers = {'i', 'ate', 'had', 'and', 'with', 'the', 'today', 'yesterday', 'drank', 'some'};

/// Reads [text] without the model, for when the AI helper is off, not
/// consented to or down.
///
/// Finds foods named in the text (the longest name first, diacritics and
/// case ignored, Romanian, English and aliases), the count written just
/// before ("2 ouă", "două ouă", "two eggs", "un măr"), a serving word ("o
/// felie de pâine") and a size word ("un castron mare de ciorbă"). It never
/// adds a food the text does not name, skips foods right after "fără",
/// "without" or "no", and leaves symptoms to the red-flag word list.
MealReading localRead(String text, FoodTaxonomy taxonomy) {
  final index = _indexes[taxonomy] ??= _NameIndex(taxonomy);
  final (words, originals) = _words(text);
  var slot = MealSlotHint.unknown;
  for (var i = 0; i < words.length; i++) {
    if ((words[i] == 'mic' || words[i] == 'micul') && i + 1 < words.length && words[i + 1] == 'dejun') {
      slot = MealSlotHint.breakfast;
      break;
    }
    final s = _slotWords[words[i]];
    if (s != null) {
      slot = s;
      break;
    }
  }

  final drafts = <_Draft>[];
  var i = 0;
  while (i < words.length) {
    FoodNode? hit;
    var length = 0;
    for (var l = index.longest; l >= 1; l--) {
      if (i + l > words.length) continue;
      final phrase = words.sublist(i, i + l).join(' ');
      final nodes = index.byName[phrase];
      if (nodes == null) continue;
      // A single food over a group with the same name ("eggs": hen eggs).
      hit = nodes.firstWhere((n) => !n.isGroup, orElse: () => nodes.first);
      if (hit.isGroup && phrase.endsWith('s')) {
        final single = index.byName[phrase.substring(0, phrase.length - 1)]?.where((n) => !n.isGroup);
        if (single != null && single.isNotEmpty) hit = single.first;
      }
      length = l;
      break;
    }
    if (hit == null) {
      i++;
      continue;
    }

    // Walk back over "[count] [size] [serving word] [size] [de|of]".
    var k = i - 1;
    if (k >= 0 && (words[k] == 'de' || words[k] == 'of')) k--;
    final amount = <String>[];
    String? unit;
    var sized = false;
    while (k >= 0 && (_smallWords.contains(words[k]) || _largeWords.contains(words[k]))) {
      amount.insert(0, words[k--]);
      sized = true;
    }
    if (k >= 0 && _servingWords.containsKey(words[k])) {
      unit = _servingWords[words[k]];
      amount.insert(0, words[k--]);
      while (k >= 0 && (_smallWords.contains(words[k]) || _largeWords.contains(words[k]))) {
        amount.insert(0, words[k--]);
        sized = true;
      }
    }
    var count = 0;
    var countIsDigits = false;
    var countIsArticle = false;
    if (k >= 0) {
      final digits = int.tryParse(words[k]);
      if (digits != null && digits > 0 && digits <= 50) {
        count = digits;
        countIsDigits = true;
        k--;
      } else if (_numberToken.hasMatch(words[k])) {
        // "1/2", "1,5", "2-3": an amount, but not a whole count.
        amount.insert(0, words[k--]);
      } else if (_countWords.containsKey(words[k])) {
        count = _countWords[words[k]]!;
        countIsArticle = _articles.contains(words[k]);
        k--;
      }
    }
    final phrase = words.sublist(i, i + length).join(' ');
    final negated =
        (k >= 0 && _negations.contains(words[k])) ||
        (k >= 1 && _negations.contains(words[k - 1])) ||
        _negatedClause(words, k);
    bool plainFoodAt(int j) =>
        j >= 0 && j < words.length && !_ambiguousNames.contains(words[j]) && index.byName.containsKey(words[j]);
    // "pui cu cartofi", "cartofi cu pui": next to another food.
    final besideFood =
        (i + length + 1 < words.length &&
            const {'cu', 'with'}.contains(words[i + length]) &&
            plainFoodAt(i + length + 1)) ||
        (i >= 2 && const {'cu', 'with'}.contains(words[i - 1]) && plainFoodAt(i - 2));
    final ambiguousOk =
        !_ambiguousNames.contains(phrase) ||
        countIsDigits ||
        unit != null ||
        (count > 0 && (!countIsArticle || _articleOkNames.contains(phrase))) ||
        besideFood;
    if (!negated && ambiguousOk && !drafts.any((d) => d.food == hit)) {
      final amountWords = amount.join(' ');
      drafts.add(
        _Draft(
          said: originals.sublist(i, i + length).join(' '),
          food: hit,
          alternatives: const [],
          count: count,
          hint: sized ? portionHintFor(amountWords) : (unit != null ? PortionHint.usual : PortionHint.unknown),
          unit: unit,
          amountWords: amountWords,
          whenWords: '',
          slot: slot,
        ),
      );
    }
    i += length;
  }

  final allWords = words.toSet();
  final ParseIntent intent;
  final firstWord = words.firstWhere((w) => w != '|', orElse: () => '');
  if (text.contains('?') || _questionStarts.contains(firstWord)) {
    intent = ParseIntent.question;
  } else if (allWords.any(_feelingWords.contains) && !allWords.any(_eatingVerbs.contains)) {
    intent = ParseIntent.feeling;
  } else {
    intent = drafts.isEmpty ? ParseIntent.other : ParseIntent.logFood;
  }
  final ro = allWords.any(_roMarkers.contains) || RegExp('[ăâîșşțţ]').hasMatch(text.toLowerCase());
  final en = allWords.any(_enMarkers.contains);
  return MealReading(
    intent: intent,
    language: ro && en ? 'mixed' : (en ? 'en' : 'ro'),
    items: _finish(drafts, taxonomy),
    symptoms: const [],
    fromModel: false,
  );
}

/// True when a negated verb comes before word [k] in the same clause.
bool _negatedClause(List<String> words, int k) {
  for (var j = k; j >= 0 && j > k - 8; j--) {
    final w = words[j];
    if (_clauseEnds.contains(w)) return false;
    if (_verbNegations.contains(w)) return true;
    // A fresh "am" / "I" not negated just before it starts a new verb.
    if (_subjects.contains(w) && j < k && !(j >= 1 && _verbNegations.contains(words[j - 1]))) return false;
  }
  return false;
}

/// The words of [text], folded for matching, and the same words as written.
/// Clause marks (, . ; : ! ?) become a "|" word.
(List<String>, List<String>) _words(String text) {
  final folded = <String>[];
  final originals = <String>[];
  final f = StringBuffer();
  final o = StringBuffer();
  void end() {
    if (f.isNotEmpty) {
      folded.add(f.toString());
      originals.add(o.toString());
    }
    f.clear();
    o.clear();
  }

  final runes = text.runes.toList();
  bool isDigit(int i) => i >= 0 && i < runes.length && runes[i] >= 0x30 && runes[i] <= 0x39;
  for (final (i, rune) in runes.indexed) {
    final char = String.fromCharCode(rune);
    // "1/2", "1,5", "1.5" and "2-3" stay one word, so they are not read as
    // a count of 2, 5 or 3.
    if ('/,.-–'.contains(char) && isDigit(i - 1) && isDigit(i + 1)) {
      f.write(char);
      o.write(char);
      continue;
    }
    final fc = foldForSearch(char);
    if (fc.isEmpty) {
      end();
      if (',.;:!?'.contains(char)) {
        folded.add('|');
        originals.add(char);
      }
    } else {
      f.write(fc);
      o.write(char);
    }
  }
  end();
  return (folded, originals);
}

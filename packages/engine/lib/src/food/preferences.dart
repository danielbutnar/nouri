import 'allergens.dart';
import 'taxonomy.dart';

/// What a person said about a food.
enum FoodChoice {
  /// Plan it more often.
  like,

  /// A strong preference: never suggested, but not a safety rule.
  dislike,

  /// A hard rule (allergy, intolerance, medical advice, religion or
  /// ethics): never planned or suggested, whatever else is chosen (0008,
  /// 0013 hard filters).
  avoid,
}

/// Why a person avoids a food. Stored with the choice; the planner treats
/// every reason the same (a hard filter). Nouri never asks for proof and
/// never comments on the reason (0003: it does not diagnose).
enum AvoidReason { allergy, intolerance, medicalAdvice, religionOrEthics }

/// A choice on one food or group; [reason] is set only for [FoodChoice.avoid].
class FoodMark {
  const FoodMark(this.choice, [this.reason]) : assert(choice == FoodChoice.avoid || reason == null);

  const FoodMark.like() : this(FoodChoice.like);
  const FoodMark.dislike() : this(FoodChoice.dislike);
  const FoodMark.avoid(AvoidReason reason) : this(FoodChoice.avoid, reason);

  final FoodChoice choice;
  final AvoidReason? reason;

  @override
  bool operator ==(Object other) => other is FoodMark && other.choice == choice && other.reason == reason;

  @override
  int get hashCode => Object.hash(choice, reason);

  @override
  String toString() => reason == null ? choice.name : '${choice.name}(${reason!.name})';
}

/// A person's food preferences: marks on foods or groups of the food list,
/// and allergens they avoid. A like or dislike on a group covers everything
/// in it, and a like or dislike lower down overrides it for that food. An
/// avoid is a hard rule: an avoided group, food or allergen covers every
/// food in it or made with it, and no like or dislike overrides it.
class FoodPreferences {
  const FoodPreferences({this.foods = const {}, this.allergens = const {}});

  static const none = FoodPreferences();

  /// Marks by food id (an item, subgroup or group of the food list).
  final Map<String, FoodMark> foods;

  /// Allergens avoided, with the reason.
  final Map<Allergen, AvoidReason> allergens;

  bool get isEmpty => foods.isEmpty && allergens.isEmpty;

  /// These preferences with [id] marked [mark] (null clears it).
  /// A changed mark moves to the end, so lists show the newest last.
  FoodPreferences withFood(String id, FoodMark? mark) {
    final next = {...foods}..remove(id);
    if (mark != null) next[id] = mark;
    return FoodPreferences(foods: next, allergens: allergens);
  }

  /// These preferences with [allergen] avoided for [reason] (null: not avoided).
  FoodPreferences withAllergen(Allergen allergen, AvoidReason? reason) => FoodPreferences(
    foods: foods,
    allergens: reason == null ? ({...allergens}..remove(allergen)) : {...allergens, allergen: reason},
  );

  /// Ids marked [choice], in the order they were added.
  List<String> marked(FoodChoice choice) => [
    for (final MapEntry(key: id, value: mark) in foods.entries)
      if (mark.choice == choice) id,
  ];

  @override
  bool operator ==(Object other) =>
      other is FoodPreferences && _mapEquals(other.foods, foods) && _mapEquals(other.allergens, allergens);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(foods.entries.map((e) => Object.hash(e.key, e.value))),
    Object.hashAllUnordered(allergens.entries.map((e) => Object.hash(e.key, e.value))),
  );

  static bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) =>
      a.length == b.length && a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);
}

/// Where a food's choice comes from.
class ResolvedChoice {
  const ResolvedChoice({this.choice, this.reason, this.fromFood, this.fromAllergen});

  static const unset = ResolvedChoice();

  /// The choice in force; null when nothing applies.
  final FoodChoice? choice;

  /// Why it is avoided, for [FoodChoice.avoid].
  final AvoidReason? reason;

  /// The food or group whose mark applies (the food itself, or a group above it).
  final String? fromFood;

  /// The avoided allergen that applies; it outranks every mark.
  final Allergen? fromAllergen;

  bool get isSet => choice != null;
}

/// How a dish or a set of ingredients fares against a person's preferences.
enum Fit {
  /// Nothing in it is disliked or avoided.
  ok,

  /// Something in it is disliked: never suggested.
  disliked,

  /// Something in it is avoided: never planned or suggested (hard filter).
  avoided,
}

/// One food of a dish that a choice reaches.
class FoodHit {
  const FoodHit(this.foodId, this.resolved);

  /// The food of the dish (an ingredient's food, or one it is made of).
  final String foodId;
  final ResolvedChoice resolved;
}

/// The result of checking foods against preferences.
class FoodCheck {
  const FoodCheck({required this.fit, this.hits = const [], this.liked = 0, this.unknown = const []});

  final Fit fit;

  /// Every food that is disliked or avoided, worst first.
  final List<FoodHit> hits;

  /// How many foods are liked (more is better for ranking).
  final int liked;

  /// Food ids not in the food list; they are ignored (tests keep this empty).
  final List<String> unknown;

  bool get isOk => fit == Fit.ok;

  /// The avoided hits only.
  Iterable<FoodHit> get avoided => hits.where((h) => h.resolved.choice == FoodChoice.avoid);
}

extension FoodPreferenceRules on FoodTaxonomy {
  /// The choice in force for [id]: an avoided allergen it carries first,
  /// then the nearest avoid on it, on a group above it or on what it is
  /// made of, then the nearest like or dislike on it or a group above it.
  ResolvedChoice resolve(String id, FoodPreferences preferences) {
    if (preferences.isEmpty) return ResolvedChoice.unset;
    if (preferences.allergens.isNotEmpty) {
      final carried = allergensOf(id);
      for (final allergen in Allergen.values) {
        final reason = preferences.allergens[allergen];
        if (reason != null && carried.contains(allergen)) {
          return ResolvedChoice(choice: FoodChoice.avoid, reason: reason, fromAllergen: allergen);
        }
      }
    }
    // An avoid is a hard rule (0008, 0013): the nearest avoid on the food
    // or a group above it wins over any like or dislike below it ("avoid
    // fish" with "like tuna" still avoids tuna; a like must never lift an
    // allergy). It also reaches what a mixed food is made of, as an avoided
    // allergen does ("avoid fish" reaches a fish soup).
    for (final food in expand([id]).where(contains)) {
      for (final node in [this[food], ...ancestors(food)]) {
        if (preferences.foods[node.id] case final mark? when mark.choice == FoodChoice.avoid) {
          return ResolvedChoice(choice: mark.choice, reason: mark.reason, fromFood: node.id);
        }
      }
    }
    for (final node in [this[id], ...ancestors(id)]) {
      if (preferences.foods[node.id] case final mark?) {
        return ResolvedChoice(choice: mark.choice, reason: mark.reason, fromFood: node.id);
      }
    }
    return ResolvedChoice.unset;
  }

  /// [foodIds] (a dish's ingredients) with everything each one is made of
  /// ([FoodNode.contains], followed all the way down), each once.
  List<String> expand(Iterable<String> foodIds) {
    final out = <String>[];
    final seen = <String>{};
    void visit(String id) {
      if (!seen.add(id)) return;
      out.add(id);
      if (lookup(id) case final node?) node.contains.forEach(visit);
    }

    foodIds.forEach(visit);
    return out;
  }

  /// Checks the foods of a dish (ingredient foods, followed into what they
  /// are made of) against [preferences]: avoided if any food is avoided,
  /// else disliked if any is disliked, else ok.
  FoodCheck check(Iterable<String> foodIds, FoodPreferences preferences) {
    final hits = <FoodHit>[];
    final unknown = <String>[];
    var liked = 0;
    for (final id in expand(foodIds)) {
      if (!contains(id)) {
        unknown.add(id);
        continue;
      }
      final resolved = resolve(id, preferences);
      switch (resolved.choice) {
        case FoodChoice.avoid || FoodChoice.dislike:
          hits.add(FoodHit(id, resolved));
        case FoodChoice.like:
          liked++;
        case null:
          break;
      }
    }
    hits.sort((a, b) => _severity(b).compareTo(_severity(a)));
    final fit = hits.isEmpty
        ? Fit.ok
        : hits.first.resolved.choice == FoodChoice.avoid
        ? Fit.avoided
        : Fit.disliked;
    return FoodCheck(fit: fit, hits: hits, liked: liked, unknown: unknown);
  }

  static int _severity(FoodHit hit) => hit.resolved.choice == FoodChoice.avoid ? 1 : 0;

  /// How the foods [group] covers resolve: counts of liked, disliked and
  /// avoided items below it (for "3 marked" on a category row).
  ({int liked, int disliked, int avoided, int total}) tally(String group, FoodPreferences preferences) {
    var liked = 0, disliked = 0, avoided = 0;
    final all = items(group);
    for (final id in all) {
      switch (resolve(id, preferences).choice) {
        case FoodChoice.like:
          liked++;
        case FoodChoice.dislike:
          disliked++;
        case FoodChoice.avoid:
          avoided++;
        case null:
          break;
      }
    }
    return (liked: liked, disliked: disliked, avoided: avoided, total: all.length);
  }

  /// The items carrying [allergen], in list order.
  List<String> itemsWith(Allergen allergen) => [
    for (final node in nodes)
      if (!node.isGroup && allergensOf(node.id).contains(allergen)) node.id,
  ];
}

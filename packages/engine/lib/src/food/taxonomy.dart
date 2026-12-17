import 'allergens.dart';
import 'taxonomy_data.dart';

/// How deep a node sits in the food list.
enum FoodLevel { group, subgroup, item }

/// One entry of the food list: a group ("Pește"), a subgroup ("Pește de
/// mare") or a single food ("Ton").
class FoodNode {
  const FoodNode({
    required this.id,
    required this.nameRo,
    required this.nameEn,
    required this.level,
    this.parentId,
    this.aliases = const [],
    this.allergens = const {},
    this.notAllergens = const {},
    this.contains = const [],
  });

  /// Stable id, for example `tuna`. Stored in the person's choices, so it
  /// never changes once shipped.
  final String id;

  final String nameRo;
  final String nameEn;
  final FoodLevel level;

  /// The group or subgroup above; null for a top-level group.
  final String? parentId;

  /// Other names people search for (regional words, plurals, brand-like
  /// names), in either language.
  final List<String> aliases;

  /// Allergens declared on this node. Children inherit them.
  final Set<Allergen> allergens;

  /// Allergens an ancestor declares that this node does not carry
  /// (lactose-free milk under dairy).
  final Set<Allergen> notAllergens;

  /// Other foods this one is made of (zacuscă: aubergine, peppers, onion,
  /// oil). A choice on any of them reaches this food too.
  final List<String> contains;

  bool get isGroup => level != FoodLevel.item;
}

/// Text folded for search: lower case, Romanian and other Latin diacritics
/// removed (ă â → a, î → i, ș ş → s, ț ţ → t, é → e, ...), anything that is
/// not a letter or digit turned into a space, spaces collapsed.
String foldForSearch(String text) {
  final out = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final folded = _fold[char] ?? char;
    out.write(_isWordChar(folded) ? folded : ' ');
  }
  return out.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

bool _isWordChar(String char) => RegExp(r'^[a-z0-9]+$').hasMatch(char);

const _fold = {
  'ă': 'a', 'â': 'a', 'á': 'a', 'à': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'î': 'i', 'í': 'i', 'ì': 'i', 'ï': 'i',
  'ș': 's', 'ş': 's', 'ś': 's', 'š': 's', 'ß': 'ss',
  'ț': 't', 'ţ': 't',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ő': 'o', 'ø': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ű': 'u',
  'ç': 'c', 'č': 'c', 'ć': 'c',
  'ñ': 'n', 'ń': 'n',
  'ý': 'y', 'ÿ': 'y',
  'ž': 'z', 'ź': 'z', 'ż': 'z',
  'ł': 'l', 'ğ': 'g', 'œ': 'oe', 'æ': 'ae',
};

/// One search hit: the node and how well it matched (lower is better).
class FoodMatch {
  const FoodMatch(this.node, this.rank);

  final FoodNode node;
  final int rank;
}

/// The food list: several hundred common foods for Romania and Europe in
/// groups, subgroups and items, with Romanian and English names, search
/// aliases and allergen links.
class FoodTaxonomy {
  FoodTaxonomy(
    Iterable<FoodNode> nodes, {
    Set<String> labelCheck = const {},
    Map<String, Set<Allergen>> mayCarry = const {},
  }) : _labelCheck = labelCheck,
       _mayCarry = mayCarry {
    for (final node in nodes) {
      if (_nodes.containsKey(node.id)) throw ArgumentError.value(node.id, 'nodes', 'Duplicate food id');
      _nodes[node.id] = node;
      _children.putIfAbsent(node.parentId, () => []).add(node);
    }
    for (final node in _nodes.values) {
      if (node.parentId case final parent? when !_nodes.containsKey(parent)) {
        throw ArgumentError.value(node.id, 'nodes', 'Unknown parent $parent');
      }
      for (final part in node.contains) {
        if (!_nodes.containsKey(part)) throw ArgumentError.value(node.id, 'nodes', 'Unknown food $part in contains');
      }
    }
    for (final id in labelCheck) {
      if (!_nodes.containsKey(id)) throw ArgumentError.value(id, 'labelCheck', 'Unknown food');
    }
    for (final id in mayCarry.keys) {
      if (!_nodes.containsKey(id)) throw ArgumentError.value(id, 'mayCarry', 'Unknown food');
      if (!_labelCheck.contains(id) && !ancestors(id).any((n) => _labelCheck.contains(n.id))) {
        throw ArgumentError.value(id, 'mayCarry', 'Not a label-check food');
      }
    }
    for (final node in _nodes.values) {
      _search[node.id] = [
        for (final name in [node.nameRo, node.nameEn, ...node.aliases]) foldForSearch(name),
      ];
    }
  }

  /// The list Nouri ships (taxonomy_data.dart). Built once.
  static final FoodTaxonomy standard = FoodTaxonomy(
    standardFoodNodes,
    labelCheck: labelCheckFoodIds,
    mayCarry: labelCheckMayCarry,
  );

  final Set<String> _labelCheck;
  final Map<String, Set<Allergen>> _mayCarry;

  /// The may-carry entries (`labelCheckMayCarry` for the standard list).
  Map<String, Set<Allergen>> get mayCarryEntries => Map.unmodifiable(_mayCarry);
  final Map<String, Set<Allergen>> _mayCarryCache = {};

  /// The label-check foods and groups ([allergensVary]).
  Set<String> get labelCheck => Set.unmodifiable(_labelCheck);
  final Map<String, bool> _varyCache = {};

  final Map<String, FoodNode> _nodes = {};
  final Map<String?, List<FoodNode>> _children = {};
  final Map<String, List<String>> _search = {};
  final Map<String, Set<Allergen>> _allergenCache = {};
  final Map<String, List<String>> _itemsCache = {};

  /// Every node, groups first, in list order.
  Iterable<FoodNode> get nodes => _nodes.values;

  /// The top-level groups, in list order.
  List<FoodNode> get groups => _children[null] ?? const [];

  bool contains(String id) => _nodes.containsKey(id);

  FoodNode operator [](String id) => _nodes[id] ?? (throw ArgumentError.value(id, 'id', 'No such food'));

  FoodNode? lookup(String id) => _nodes[id];

  /// The direct children of [id], in list order.
  List<FoodNode> children(String id) => _children[id] ?? const [];

  /// [id]'s parent, grandparent, ... up to its top-level group.
  List<FoodNode> ancestors(String id) {
    final out = <FoodNode>[];
    var parent = this[id].parentId;
    while (parent != null) {
      final node = this[parent];
      out.add(node);
      parent = node.parentId;
    }
    return out;
  }

  /// The top-level group [id] sits in ([id] itself for a group).
  FoodNode topGroup(String id) {
    final up = ancestors(id);
    return up.isEmpty ? this[id] : up.last;
  }

  /// "Pește › Pește de mare" for an item; empty for a top-level group.
  List<FoodNode> path(String id) => ancestors(id).reversed.toList();

  /// Every node below [id] (children, grandchildren, ...), in list order.
  List<FoodNode> descendants(String id) => [
    for (final child in children(id)) ...[child, ...descendants(child.id)],
  ];

  /// The single foods (items) [id] covers: itself for an item, every item
  /// below it for a group.
  List<String> items(String id) => _itemsCache[id] ??= this[id].isGroup
      ? [
          for (final node in descendants(id))
            if (!node.isGroup) node.id,
        ]
      : [id];

  /// The allergens [id] carries: its own and its ancestors', less those it
  /// or an ancestor marks as not carried, plus those of what it [FoodNode.contains].
  Set<Allergen> allergensOf(String id) => _allergenCache[id] ??= _computeAllergens(id, {});

  /// Whether the allergens of [id] vary by product, so [allergensOf] is only
  /// what it always carries and the rest is not known: [id] or a group above
  /// it is a label-check food (a stock cube, a sausage, bread, a sauce;
  /// `labelCheckFoodIds`), or it is made of one. An unknown is never taken
  /// as absent (0003), so a dish with such a food is refused for anyone who
  /// avoids an allergen (independent review of phase 3, finding 9); the label
  /// is the only proof.
  bool allergensVary(String id) => _varyCache[id] ??= _computeVary(id, {});

  /// The allergens [id] may carry because its product varies
  /// ([allergensVary]); empty when it does not vary. For a label-check food,
  /// the nearest `labelCheckMayCarry` entry of it and its groups, met before
  /// any label-check food without one; with none, every allergen (an unknown
  /// is never taken as absent, 0003). Plus what the foods it is made of may
  /// carry, and lactose whenever milk.
  Set<Allergen> mayCarry(String id) => _mayCarryCache[id] ??= Set.unmodifiable(_computeMayCarry(id, {}));

  Set<Allergen> _computeMayCarry(String id, Set<String> seen) {
    if (!seen.add(id)) return {};
    final out = <Allergen>{};
    for (final node in [this[id], ...ancestors(id)]) {
      final entry = _mayCarry[node.id];
      if (entry != null) {
        out.addAll(entry);
        break;
      }
      if (_labelCheck.contains(node.id)) {
        out.addAll(Allergen.values);
        break;
      }
    }
    for (final part in this[id].contains) {
      out.addAll(_computeMayCarry(part, seen));
    }
    if (out.contains(Allergen.milk)) out.add(Allergen.lactose);
    return out;
  }

  bool _computeVary(String id, Set<String> seen) {
    if (!seen.add(id)) return false;
    if (_labelCheck.contains(id) || ancestors(id).any((n) => _labelCheck.contains(n.id))) return true;
    return this[id].contains.any((part) => _computeVary(part, seen));
  }

  Set<Allergen> _computeAllergens(String id, Set<String> seen) {
    if (!seen.add(id)) return const {};
    final chain = [this[id], ...ancestors(id)];
    final declared = {for (final node in chain) ...node.allergens};
    final removed = {for (final node in chain) ...node.notAllergens};
    return {...declared.difference(removed), for (final part in this[id].contains) ..._computeAllergens(part, seen)};
  }

  /// The nodes whose names or aliases match [query], best first.
  ///
  /// Every word of the query must start a word of one name (so "ton" finds
  /// "Ton" and "ton conservă" but not "Wonton"); diacritics and case are
  /// ignored. Ranking: whole name, then a name that starts with the query,
  /// then other word matches; names before aliases; groups before items on
  /// a tie; then list order.
  List<FoodNode> search(String query, {int? limit}) {
    final words = foldForSearch(query).split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final joined = words.join(' ');
    final matches = <FoodMatch>[];
    var order = 0;
    final orderOf = <String, int>{};
    for (final node in _nodes.values) {
      orderOf[node.id] = order++;
      int? best;
      for (final (index, name) in _search[node.id]!.indexed) {
        final rank = _rankName(name, words, joined);
        if (rank == null) continue;
        // Romanian and English names (index 0, 1) before aliases.
        final weighted = rank * 2 + (index < 2 ? 0 : 1);
        if (best == null || weighted < best) best = weighted;
      }
      if (best != null) matches.add(FoodMatch(node, best));
    }
    matches.sort((a, b) {
      final byRank = a.rank.compareTo(b.rank);
      if (byRank != 0) return byRank;
      final byLevel = a.node.level.index.compareTo(b.node.level.index);
      if (byLevel != 0) return byLevel;
      return orderOf[a.node.id]!.compareTo(orderOf[b.node.id]!);
    });
    final found = [for (final m in matches) m.node];
    return limit == null || found.length <= limit ? found : found.sublist(0, limit);
  }

  static int? _rankName(String name, List<String> words, String joined) {
    if (name == joined) return 0;
    final nameWords = name.split(' ');
    for (final word in words) {
      if (!nameWords.any((w) => w.startsWith(word))) return null;
    }
    return name.startsWith(joined) ? 1 : 2;
  }
}

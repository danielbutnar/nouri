/// The 3-way JSON merge of the sync engine (phase 5 spec, "Sync (conflict rules)").
///
/// Given the last synced value ([base]), this device's value ([local]) and the server's value ([remote]):
/// - equal sides need no merge; a side equal to the base did not change, so the other side's value is taken;
/// - maps merge key by key, recursively; a key added, changed or removed on one side only takes that side;
/// - lists of maps that all carry a distinct `id` merge by id the same way, keeping order;
/// - other lists that both sides only added to (every item of the base is still on each side) keep every addition:
///   the local list, then the items only the remote side added (a scalar the local side already holds is not added
///   twice). A log appended on two phones keeps both phones' entries (review round 2);
/// - any other value (scalars, other lists) is atomic;
/// - [MergeRules] name top-level fields that merge as sets or as counters (below);
/// - when both sides changed the same value differently, **the local side wins**. The engine merges on the device
///   that reaches the server last, so the winner is decided by server arrival, never by device clocks (0009's
///   premise). The result is deterministic: the same three inputs always give the same output.
///
/// Values are JSON-like: `null`, `bool`, `num`, `String`, `List` and `Map<String, …>`. [absent] stands for "no
/// value" (a missing map key, or no base at all) and is distinct from JSON `null`.
library;

import 'dart:convert';

/// Marks a missing value: a key that is not in a map, or a record with no base.
const Object absent = _Absent();

class _Absent {
  const _Absent();
  @override
  String toString() => 'absent';
}

/// How some top-level fields of one record merge (sync policy `KeyRule`; review round 2).
class MergeRules {
  /// Lists of distinct values that are sets (shopping ticks, a profile's conditions): what either side added is
  /// added, what either side removed (relative to the base) is removed, in the local side's order.
  final Set<String> sets;

  /// Maps of name to number holding running totals (water per day): when both sides changed a total, both changes
  /// count (`base + (local - base) + (remote - base)`, never below 0). Equal totals on both sides that differ from the
  /// base are two changes, not one. Without a base there is nothing to count from: the totals merge as plain values.
  final Set<String> counters;

  const MergeRules({this.sets = const {}, this.counters = const {}});

  static const none = MergeRules();

  bool get isEmpty => sets.isEmpty && counters.isEmpty;
}

/// Merges [local] and [remote] against their common ancestor [base]. Any argument may be [absent]; the result is
/// [absent] when the merge deletes the value. [rules] apply to the top-level fields of a map value.
Object? merge3(Object? base, Object? local, Object? remote, [MergeRules rules = MergeRules.none]) {
  if (jsonEquals(base, local)) return remote;
  if (jsonEquals(base, remote)) return local;
  // Both sides changed. Equal changes are one change, except in a counter (two glasses of water are two). Without a
  // common base (a first sync, or sync switched off and on again) equal sides are the same data, never two changes
  // (review round 4: every kept day of water doubled).
  if (jsonEquals(local, remote) && (rules.isEmpty || local is! Map || identical(base, absent))) return local;
  if (local is Map && remote is Map) {
    return _mergeMaps(base is Map ? base : const {}, local, remote, rules);
  }
  if (local is List && remote is List && _isIdList(local) && _isIdList(remote)) {
    final baseList = base is List && _isIdList(base) ? base : const [];
    return _mergeIdLists(baseList, local, remote);
  }
  if (local is List && remote is List && base is List) {
    if (_bothOnlyAdded(base, local, remote) case final merged?) return merged;
  }
  return local;
}

Map<String, Object?> _mergeMaps(Map base, Map local, Map remote, [MergeRules rules = MergeRules.none]) {
  final out = <String, Object?>{};
  // Local order first, then keys only the remote has, in its order: deterministic and stable for the local side.
  final keys = <Object?>{...local.keys, ...remote.keys};
  for (final key in keys) {
    final b = _at(base, key), l = _at(local, key), r = _at(remote, key);
    final merged = rules.sets.contains(key)
        ? _mergeSets(b, l, r)
        : rules.counters.contains(key)
        ? _mergeCounters(b, l, r)
        : merge3(b, l, r);
    if (!identical(merged, absent)) out[key as String] = merged;
  }
  return out;
}

bool _isScalar(Object? v) => v == null || v is bool || v is num || v is String;

/// [MergeRules.sets]: falls back to [merge3] when a side is not a list of distinct values. Items compare by value
/// (canonical JSON), so a set may hold maps too (a profile's clinician limits, review round 3).
Object? _mergeSets(Object? base, Object? local, Object? remote) {
  bool isSet(Object? v) => v is List && v.map(_canonical).toSet().length == v.length;
  final b = identical(base, absent) ? const [] : base;
  if (!isSet(b) || !isSet(local) || !isSet(remote)) return merge3(base, local, remote);
  final bs = (b as List).map(_canonical).toSet();
  final ls = (local as List).map(_canonical).toSet();
  final rs = (remote as List).map(_canonical).toSet();
  return [
    for (final x in local)
      if (!(bs.contains(_canonical(x)) && !rs.contains(_canonical(x)))) x,
    for (final x in remote)
      if (!ls.contains(_canonical(x)) && !bs.contains(_canonical(x))) x,
  ];
}

/// [MergeRules.counters]: falls back to [merge3] when a side is not a map of numbers. Without a common base the
/// totals are not added: nothing says what each side changed, and the two sides are usually the same totals (a first
/// sync, sync switched off and on again), so the plain merge applies and a differing total takes the local side
/// (review round 4: adding them doubled every kept day of water on every device).
Object? _mergeCounters(Object? base, Object? local, Object? remote) {
  bool isCounters(Object? v) => v is Map && v.values.every((x) => x is num);
  if (identical(base, absent)) return merge3(base, local, remote);
  final b = base;
  if (!isCounters(b) || !isCounters(local) || !isCounters(remote)) return merge3(base, local, remote);
  final bm = b as Map, lm = local as Map, rm = remote as Map;
  final out = <String, Object?>{};
  for (final key in <Object?>{...lm.keys, ...rm.keys}) {
    final bv = bm[key] as num?, lv = lm[key] as num?, rv = rm[key] as num?;
    final Object? merged;
    if (lv == null || rv == null) {
      // Added or dropped (an old day pruned) on one side: the usual rules.
      merged = merge3(bv ?? absent, lv ?? absent, rv ?? absent);
    } else if (lv == bv) {
      merged = rv;
    } else if (rv == bv) {
      merged = lv;
    } else {
      final sum = (bv ?? 0) + (lv - (bv ?? 0)) + (rv - (bv ?? 0));
      merged = sum < 0 ? 0 : sum;
    }
    if (!identical(merged, absent)) out[key as String] = merged;
  }
  return out;
}

/// Both sides only added to [base] (as multisets, comparing items by value): the local list, then the remote's own
/// additions in its order; a scalar the local side already holds is not added again. Null otherwise.
List<Object?>? _bothOnlyAdded(List base, List local, List remote) {
  Map<String, int> counts(List list) {
    final out = <String, int>{};
    for (final e in list) {
      final k = _canonical(e);
      out[k] = (out[k] ?? 0) + 1;
    }
    return out;
  }

  final b = counts(base), l = counts(local), r = counts(remote);
  bool covers(Map<String, int> side) => b.entries.every((e) => (side[e.key] ?? 0) >= e.value);
  if (!covers(l) || !covers(r)) return null;
  final seen = <String, int>{};
  final out = [...local];
  for (final e in remote) {
    final k = _canonical(e);
    final n = seen[k] = (seen[k] ?? 0) + 1;
    if (n <= (b[k] ?? 0)) continue; // In the base: already on the local side.
    if (_isScalar(e) && (l[k] ?? 0) > 0) continue;
    out.add(e);
  }
  return out;
}

/// A text that is equal for [jsonEquals]-equal values (map keys sorted, `1` and `1.0` alike).
String _canonical(Object? v) {
  if (v is Map) {
    final keys = [for (final k in v.keys) '$k']..sort();
    return '{${[for (final k in keys) '${_quote(k)}:${_canonical(v[k])}'].join(',')}}';
  }
  if (v is List) return '[${v.map(_canonical).join(',')}]';
  if (v is num) return v == v.truncate() && v.isFinite ? '${v.toInt()}' : '$v';
  if (v is String) return _quote(v);
  return '$v';
}

String _quote(String s) => jsonEncode(s);

Object? _at(Map map, Object? key) => map.containsKey(key) ? map[key] : absent;

/// A list whose elements are all maps with a non-null `id`, each id once. An empty list qualifies (it carries no
/// evidence either way, and treating it as an id list lets an emptied list merge with additions on the other side).
bool _isIdList(List list) {
  final ids = <Object?>{};
  for (final e in list) {
    if (e is! Map || e['id'] == null || !ids.add(e['id'])) return false;
  }
  return true;
}

List<Object?> _mergeIdLists(List base, List local, List remote) {
  Map<Object?, Map> byId(List list) => {for (final e in list) (e as Map)['id']: e};
  final b = byId(base), l = byId(local), r = byId(remote);

  // Merge every id's item.
  final merged = <Object?, Object?>{};
  for (final id in <Object?>{...l.keys, ...r.keys, ...b.keys}) {
    final m = merge3(b[id] ?? absent, l[id] ?? absent, r[id] ?? absent);
    if (!identical(m, absent)) merged[id] = m;
  }

  // Order: the side that reordered (relative to the base) gives the skeleton; when both or neither did, the local
  // side does. Items only the other side has are inserted after their nearest preceding id in that side's order.
  List<Object?> order(List list) => [for (final e in list) (e as Map)['id']];
  final baseOrder = order(base);
  bool reordered(List<Object?> side) {
    final common = side.where(b.containsKey).toList();
    final baseCommon = baseOrder.where(side.contains).toList();
    return !_listEquals(common, baseCommon);
  }

  final localOrder = order(local), remoteOrder = order(remote);
  final remoteLeads = reordered(remoteOrder) && !reordered(localOrder);
  final skeleton = remoteLeads ? remoteOrder : localOrder;
  final other = remoteLeads ? localOrder : remoteOrder;

  final result = [
    for (final id in skeleton)
      if (merged.containsKey(id)) id,
  ];
  for (var i = 0; i < other.length; i++) {
    final id = other[i];
    if (!merged.containsKey(id) || result.contains(id)) continue;
    var at = 0;
    for (var j = i - 1; j >= 0; j--) {
      final p = result.indexOf(other[j]);
      if (p >= 0) {
        at = p + 1;
        break;
      }
    }
    // Past the skeleton side's own new items at that spot: two devices appending both keep their additions
    // together, the skeleton side's first.
    final otherIds = other.toSet();
    while (at < result.length && !b.containsKey(result[at]) && !otherIds.contains(result[at])) {
      at++;
    }
    result.insert(at, id);
  }
  // Ids merged but in neither order (cannot happen: merged ids come from local or remote) are not dropped.
  for (final id in merged.keys) {
    if (!result.contains(id)) result.add(id);
  }
  return [for (final id in result) merged[id]];
}

bool _listEquals(List a, List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!jsonEquals(a[i], b[i])) return false;
  }
  return true;
}

/// Deep equality of JSON-like values. Map key order does not matter; list order does. `1` equals `1.0`.
bool jsonEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !jsonEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) return _listEquals(a, b);
  if (a is num && b is num) return a == b;
  if (a is Map || b is Map || a is List || b is List) return false;
  return a == b;
}

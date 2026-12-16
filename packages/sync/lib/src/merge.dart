/// The 3-way JSON merge of the sync engine (phase 5 spec, "Sync (conflict rules)").
///
/// Given the last synced value ([base]), this device's value ([local]) and the server's value ([remote]):
/// - equal sides need no merge; a side equal to the base did not change, so the other side's value is taken;
/// - maps merge key by key, recursively; a key added, changed or removed on one side only takes that side;
/// - lists of maps that all carry a distinct `id` merge by id the same way, keeping order;
/// - any other value (scalars, other lists) is atomic;
/// - when both sides changed the same value differently, **the local side wins**. The engine merges on the device
///   that reaches the server last, so the winner is decided by server arrival, never by device clocks (0009's
///   premise). The result is deterministic: the same three inputs always give the same output.
///
/// Values are JSON-like: `null`, `bool`, `num`, `String`, `List` and `Map<String, …>`. [absent] stands for "no
/// value" (a missing map key, or no base at all) and is distinct from JSON `null`.
library;

/// Marks a missing value: a key that is not in a map, or a record with no base.
const Object absent = _Absent();

class _Absent {
  const _Absent();
  @override
  String toString() => 'absent';
}

/// Merges [local] and [remote] against their common ancestor [base]. Any argument may be [absent]; the result is
/// [absent] when the merge deletes the value.
Object? merge3(Object? base, Object? local, Object? remote) {
  if (jsonEquals(local, remote)) return local;
  if (jsonEquals(base, local)) return remote;
  if (jsonEquals(base, remote)) return local;
  // Both sides changed, differently.
  if (local is Map && remote is Map) {
    return _mergeMaps(base is Map ? base : const {}, local, remote);
  }
  if (local is List && remote is List && _isIdList(local) && _isIdList(remote)) {
    final baseList = base is List && _isIdList(base) ? base : const [];
    return _mergeIdLists(baseList, local, remote);
  }
  return local;
}

Map<String, Object?> _mergeMaps(Map base, Map local, Map remote) {
  final out = <String, Object?>{};
  // Local order first, then keys only the remote has, in its order: deterministic and stable for the local side.
  final keys = <Object?>{...local.keys, ...remote.keys};
  for (final key in keys) {
    final merged = merge3(_at(base, key), _at(local, key), _at(remote, key));
    if (!identical(merged, absent)) out[key as String] = merged;
  }
  return out;
}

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

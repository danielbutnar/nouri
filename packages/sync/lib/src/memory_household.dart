/// An in-memory household server with the same access rules as firebase/firestore.rules, for tests (the app's
/// included): membership, owner-only removal with a removed marker that blocks rejoining (F1), one household per
/// person, invites that expire and stop working when their maker leaves.
library;

import 'dart:math';

import 'household.dart';

class _Household {
  _Household(this.info);
  HouseholdInfo info;
  final Map<String, HouseholdMember> members = {};
  final Map<String, String?> memberInvite = {};
  final Map<String, EaterCardData> eaters = {};

  /// Who confirmed each eater card's consent (rules: consentBy == the writer).
  final Map<String, String> eaterConsentBy = {};
  final Map<String, SharedListItem> list = {};
  final Map<String, SharedPantryItem> pantry = {};

  /// Shared plan entries: id to the eater ids (members or eater cards) who eat it.
  final Map<String, List<String>> planEaters = {};

  /// People the owner removed (`households/{hid}/removed/{uid}`).
  final Set<String> removed = {};
}

/// The shared state; [as] gives one person's view of it.
class MemoryHouseholdServer {
  MemoryHouseholdServer({DateTime Function()? clock, Random? random})
    : now = clock ?? DateTime.now,
      random = random ?? Random(7);

  DateTime Function() now;
  final Random random;
  final Map<String, _Household> _households = {};
  final Map<String, HouseholdInvite> _invites = {};

  /// `users/{uid}.householdId`.
  final Map<String, String?> userHousehold = {};

  /// When set, every call throws it (e.g. offline).
  Object? failWith;

  /// Number of calls made (reads and writes), to check what a screen costs.
  int calls = 0;

  HouseholdService as(String uid) => _MemoryHousehold(this, uid);

  /// Test helper: every household id.
  Iterable<String> get householdIds => _households.keys;

  /// Test helper: the raw list of [hid] (as an admin would read it).
  Map<String, SharedListItem> listOf(String hid) => Map.unmodifiable(_households[hid]?.list ?? const {});

  /// Test helper: the eater cards of [hid].
  Map<String, EaterCardData> eatersOf(String hid) => Map.unmodifiable(_households[hid]?.eaters ?? const {});

  /// Test helper: the open invites.
  Map<String, HouseholdInvite> get invites => Map.unmodifiable(_invites);

  /// Test helper: the people removed from [hid].
  Set<String> removedFrom(String hid) => Set.unmodifiable(_households[hid]?.removed ?? const <String>{});

  /// Test helper: the members of [hid] (as an admin would read them).
  Set<String> membersOf(String hid) => Set.unmodifiable(_households[hid]?.members.keys ?? const <String>[]);

  /// Test helper: sets [uid]'s labels in [hid] as stored before review round 2 (any wording, e.g. "Fasting days").
  void putLegacyLabels(String hid, String uid, List<String> labels) {
    final m = _households[hid]!.members[uid]!;
    _households[hid]!.members[uid] = HouseholdMember(
      uid: m.uid,
      name: m.name,
      initials: m.initials,
      role: m.role,
      labels: [...labels],
    );
  }

  /// Test helper: puts a shared plan entry eaten by [eaters] (the client has no plan screen yet).
  void putPlanEntry(String hid, String id, List<String> eaters) => _households[hid]!.planEaters[id] = [...eaters];

  /// Test helper: the eaters of each plan entry of [hid].
  Map<String, List<String>> planOf(String hid) => Map.unmodifiable(_households[hid]?.planEaters ?? const {});
}

class _MemoryHousehold implements HouseholdService {
  _MemoryHousehold(this.server, this.uid);

  final MemoryHouseholdServer server;
  @override
  final String uid;

  void _tick() {
    server.calls++;
    if (server.failWith != null) throw server.failWith!;
  }

  _Household _member(String hid) {
    _tick();
    final h = server._households[hid];
    if (h == null || !h.members.containsKey(uid)) throw const HouseholdException(HouseholdErrorKind.refused);
    return h;
  }

  bool _isOwner(_Household h) => h.members[uid]?.role == HouseholdRole.owner;

  @override
  Future<String?> currentHouseholdId() async => (await currentHousehold()).id;

  @override
  Future<({String? id, bool removed})> currentHousehold() async {
    _tick();
    final hid = server.userHousehold[uid];
    if (hid == null) return (id: null, removed: false);
    final h = server._households[hid];
    if (h != null && h.members.containsKey(uid)) return (id: hid, removed: false);
    return (id: null, removed: h?.removed.contains(uid) ?? false);
  }

  @override
  Future<void> acknowledgeRemoval() async {
    _tick();
    final hid = server.userHousehold[uid];
    if (hid == null) return;
    final h = server._households[hid];
    if (h != null && h.members.containsKey(uid)) return;
    server.userHousehold[uid] = null;
  }

  @override
  Future<String> create({required String name, required MemberProfile me}) async {
    if (await currentHouseholdId() != null) throw const HouseholdException(HouseholdErrorKind.inOtherHousehold);
    final hid = newHouseholdId(uid, server.random);
    final h = _Household(HouseholdInfo(id: hid, name: name.trim().isEmpty ? 'Home' : name.trim(), createdBy: uid));
    h.members[uid] = HouseholdMember(
      uid: uid,
      name: me.name,
      initials: me.initials,
      role: HouseholdRole.owner,
      labels: me.sharedLabels,
    );
    server._households[hid] = h;
    server.userHousehold[uid] = hid;
    return hid;
  }

  @override
  Future<HouseholdInfo> household(String hid) async => _member(hid).info;

  @override
  Future<List<HouseholdMember>> members(String hid) async {
    final list = _member(hid).members.values.toList()
      ..sort((a, b) => a.role != b.role ? a.role.index - b.role.index : a.name.compareTo(b.name));
    return list;
  }

  @override
  Future<HouseholdInvite> invite(String hid, {Duration validFor = inviteLifetime}) async {
    _member(hid);
    final invite = HouseholdInvite(
      code: newInviteCode(server.random),
      householdId: hid,
      createdBy: uid,
      expiresAt: server.now().toUtc().add(validFor > inviteLifetime ? inviteLifetime : validFor),
    );
    server._invites[invite.code] = invite;
    return invite;
  }

  @override
  Future<List<HouseholdInvite>> invites(String hid) async {
    _member(hid);
    final now = server.now().toUtc();
    return [
      for (final i in server._invites.values)
        if (i.householdId == hid && i.expiresAt.isAfter(now)) i,
    ];
  }

  @override
  Future<HouseholdInvite?> lookupInvite(String code) async {
    _tick();
    final normal = normalizeInviteCode(code);
    final invite = normal == null ? null : server._invites[normal];
    if (invite == null || !invite.expiresAt.isAfter(server.now().toUtc())) return null;
    // The removed person reads their own marker (rules, review round 2).
    if (server._households[invite.householdId]?.removed.contains(uid) ?? false) {
      throw const HouseholdException(HouseholdErrorKind.removed);
    }
    return invite;
  }

  @override
  Future<void> revokeInvite(String code) async {
    _tick();
    final invite = server._invites[code];
    if (invite == null) return;
    final h = server._households[invite.householdId];
    if (invite.createdBy != uid && !(h != null && _isOwner(h))) {
      throw const HouseholdException(HouseholdErrorKind.refused);
    }
    server._invites.remove(code);
  }

  @override
  Future<String> join(String code, {required MemberProfile me}) async {
    final invite = await lookupInvite(code);
    if (invite == null) throw const HouseholdException(HouseholdErrorKind.inviteInvalid);
    final h = server._households[invite.householdId];
    if (h == null || !h.members.containsKey(invite.createdBy)) {
      throw const HouseholdException(HouseholdErrorKind.inviteInvalid);
    }
    if (h.members.containsKey(uid)) throw const HouseholdException(HouseholdErrorKind.alreadyMember);
    if (await currentHouseholdId() != null) throw const HouseholdException(HouseholdErrorKind.inOtherHousehold);
    if (h.removed.contains(uid)) throw const HouseholdException(HouseholdErrorKind.removed);
    h.members[uid] = HouseholdMember(
      uid: uid,
      name: me.name,
      initials: me.initials,
      role: HouseholdRole.adult,
      labels: me.sharedLabels,
    );
    h.memberInvite[uid] = invite.code;
    server.userHousehold[uid] = invite.householdId;
    return invite.householdId;
  }

  @override
  Future<void> leave(String hid) async {
    _tick();
    final h = server._households[hid];
    if (h == null || !h.members.containsKey(uid)) {
      server.userHousehold[uid] = null;
      return;
    }
    h.members.remove(uid);
    server._invites.removeWhere((_, i) => i.householdId == hid && (h.members.isEmpty || i.createdBy == uid));
    if (h.members.isEmpty) {
      server._households.remove(hid);
    } else {
      _dropTraces(h, uid);
    }
    server.userHousehold[uid] = null;
  }

  /// The eater cards [who] confirmed consent for go, and their id leaves the plan (household.dart `_dropTraces`).
  static void _dropTraces(_Household h, String who) {
    final theirs = {
      for (final e in h.eaterConsentBy.entries)
        if (e.value == who) e.key,
    };
    for (final id in theirs) {
      h.eaters.remove(id);
      h.eaterConsentBy.remove(id);
    }
    for (final entry in h.planEaters.entries) {
      entry.value.removeWhere((e) => e == who || theirs.contains(e));
    }
  }

  @override
  Future<void> remove(String hid, String memberUid) async {
    if (memberUid == uid) return leave(hid);
    final h = _member(hid);
    if (!_isOwner(h)) throw const HouseholdException(HouseholdErrorKind.refused);
    if (!h.members.containsKey(memberUid)) throw const HouseholdException(HouseholdErrorKind.notMember);
    server._invites.removeWhere((_, i) => i.householdId == hid && i.createdBy == memberUid);
    _dropTraces(h, memberUid);
    h.members.remove(memberUid);
    h.removed.add(memberUid);
  }

  /// The owner, or any member once the owner has left (rules: `ownerGone`).
  bool _mayManageRemoved(_Household h) => _isOwner(h) || !h.members.containsKey(h.info.createdBy);

  @override
  Future<List<String>> removedMembers(String hid) async {
    final h = _member(hid);
    if (!_mayManageRemoved(h)) throw const HouseholdException(HouseholdErrorKind.refused);
    return h.removed.toList();
  }

  @override
  Future<void> liftRemoval(String hid, String memberUid) async {
    final h = _member(hid);
    if (!_mayManageRemoved(h)) throw const HouseholdException(HouseholdErrorKind.refused);
    h.removed.remove(memberUid);
  }

  @override
  Future<void> revokeMyInvites() async {
    _tick();
    server._invites.removeWhere((_, i) => i.createdBy == uid);
  }

  @override
  Future<void> updateMe(String hid, MemberProfile me) async {
    final h = _member(hid);
    final old = h.members[uid]!;
    h.members[uid] = HouseholdMember(
      uid: uid,
      name: me.name,
      initials: me.initials,
      role: old.role,
      labels: me.sharedLabels,
    );
  }

  @override
  Future<void> setHidePrices(String hid, bool hide) async {
    final h = _member(hid);
    h.info = HouseholdInfo(id: hid, name: h.info.name, createdBy: h.info.createdBy, hidePrices: hide);
  }

  @override
  Future<List<EaterCardData>> eaters(String hid) async => _member(hid).eaters.values.toList();

  @override
  Future<void> shareEater(String hid, EaterCardData card) async {
    final h = _member(hid);
    // As the server stores it (household.dart shareEater and the rules): items cleaned, a known age band.
    if (!eaterAgeBands.contains(card.ageBand)) throw const HouseholdException(HouseholdErrorKind.refused);
    h.eaters[card.id] = EaterCardData(
      id: card.id,
      nickname: card.nickname,
      ageBand: card.ageBand,
      allergies: eaterItems(card.allergies),
      avoid: eaterItems(card.avoid),
      fasting: card.fasting,
    );
    h.eaterConsentBy[card.id] = uid;
  }

  @override
  Future<void> unshareEater(String hid, String id) async {
    final h = _member(hid);
    h.eaters.remove(id);
    h.eaterConsentBy.remove(id);
  }

  @override
  Future<List<SharedListItem>> listItems(String hid) async => _member(hid).list.values.toList();

  @override
  Future<void> putListItem(String hid, SharedListItem item) async => _member(hid).list[item.id] = item;

  @override
  Future<void> setTicked(String hid, String itemId, bool ticked) async {
    final h = _member(hid);
    final item = h.list[itemId];
    if (item == null) throw const HouseholdException(HouseholdErrorKind.failed);
    h.list[itemId] = item.copyWith(ticked: ticked);
  }

  @override
  Future<void> removeListItem(String hid, String itemId) async => _member(hid).list.remove(itemId);

  @override
  Future<List<SharedPantryItem>> pantryItems(String hid) async => _member(hid).pantry.values.toList();

  @override
  Future<void> putPantryItem(String hid, SharedPantryItem item) async => _member(hid).pantry[item.id] = item;

  @override
  Future<void> setPantryState(String hid, String itemId, PantryState state) async {
    final h = _member(hid);
    final item = h.pantry[itemId];
    if (item == null) throw const HouseholdException(HouseholdErrorKind.failed);
    h.pantry[itemId] = SharedPantryItem(
      id: itemId,
      name: item.name,
      category: item.category,
      state: state,
      deleted: item.deleted,
    );
  }

  @override
  Future<void> removePantryItem(String hid, String itemId) async => _member(hid).pantry.remove(itemId);
}

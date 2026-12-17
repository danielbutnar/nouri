/// Households (phase 5 spec, "Household"; decisions 0014 and 0013 Q11): create, invite, join with consent, leave,
/// remove a member, the members' chosen rule labels, eater cards, and the shared list and pantry.
///
/// Every document shape here is the one firebase/firestore.rules allow-lists, and nothing more: no intake number,
/// no "added by" or "ticked by" field ever reaches a household document (0013 Q11; 0014 decisions 3 and 8). Server
/// times (`createdAt`, `joinedAt`, `consentAt`, `updatedAt`) are always the REQUEST_TIME transform; no device clock
/// decides order (0009).
///
/// What the security rules enforce and this client writes accordingly (firebase/firestore.rules; F1):
/// - one household per person: `users/{uid}.householdId` names it, and is written in the same commit as the member
///   document on create and join, and cleared in the same commit as the member document on leave;
/// - a removal writes `households/{hid}/removed/{uid}` with it: the removed person cannot rejoin, with any invite,
///   until the owner lifts it ([HouseholdService.liftRemoval]).
///
/// Rules this client follows because the security rules cannot enforce them (phase 5 spec, B1 and its review):
/// - household ids are `{creator uid}_{20 random [A-Za-z0-9]}`;
/// - invite codes are 128-bit random, RFC 4648 base32, upper case, no padding (26 characters), valid 7 days;
/// - the last member out deletes the subcollections before the household document (Firestore keeps
///   subcollections of a deleted document);
/// - removing a member deletes the invites that member made (dead anyway: an invite stops working when its maker
///   leaves) and keeps the others: since F1 the removed marker, not revocation, keeps the person out, and the people
///   others invited are not turned away for it;
/// - leaving deletes the leaver's own invites, the eater cards they shared (their confirmation of consent was the
///   basis for sharing them, and they can no longer answer for it inside the household), and their id from the
///   shared plan's eater lists.
library;

import 'dart:math';
import 'dart:typed_data';

import 'firestore.dart';

/// What went wrong with a household action, in the terms the app explains.
enum HouseholdErrorKind {
  /// The invite code is wrong, expired, revoked, or its maker is no longer in the household. The rules answer all of
  /// these the same way, so nobody can probe codes.
  inviteInvalid,

  /// The person is already a member of that household.
  alreadyMember,

  /// The person is in another household (one household per person): they leave it first. Without this check a
  /// second create or join would overwrite `users/{uid}.householdId`, and the first household would keep their
  /// member document (name, labels) for good, even after account deletion (review of A4).
  inOtherHousehold,

  /// The person is not (or no longer) a member: removed by the owner, or the household was deleted.
  notMember,

  /// The owner of this household removed the person: no invite lets them back in until the owner lifts it (F1). Told
  /// apart from [inviteInvalid] so the app never says "ask for a new invite", which could not work (review round 2).
  removed,

  /// The rules refused (e.g. a non-owner removing someone).
  refused,

  /// No connection; try again later.
  offline,

  failed,
}

class HouseholdException implements Exception {
  final HouseholdErrorKind kind;
  final Object? cause;
  const HouseholdException(this.kind, [this.cause]);

  @override
  String toString() => 'HouseholdException(${kind.name}${cause == null ? '' : ': $cause'})';
}

/// `owner` (created the household) or `adult` (joined with an invite).
enum HouseholdRole { owner, adult }

/// The household document: `{name, createdBy, createdAt, hidePrices}`.
class HouseholdInfo {
  final String id;
  final String name;
  final String createdBy;

  /// "Hide prices on the shared list" (0013 Q11; any adult may switch it).
  final bool hidePrices;

  const HouseholdInfo({required this.id, required this.name, required this.createdBy, this.hidePrices = false});

  @override
  bool operator ==(Object other) =>
      other is HouseholdInfo &&
      other.id == id &&
      other.name == name &&
      other.createdBy == createdBy &&
      other.hidePrices == hidePrices;

  @override
  int get hashCode => Object.hash(id, name, createdBy, hidePrices);
}

/// A member as other members see them: name, initials, role and the rule labels they chose to share (0014 decision
/// 3; research/household §3.5). Never reasons, numbers, logs, weight or screening.
class HouseholdMember {
  final String uid;
  final String name;
  final String initials;
  final HouseholdRole role;
  final List<String> labels;

  const HouseholdMember({
    required this.uid,
    required this.name,
    required this.initials,
    required this.role,
    this.labels = const [],
  });

  static HouseholdMember fromFields(String uid, Map<String, Object?> f) => HouseholdMember(
    uid: uid,
    name: '${f['name'] ?? ''}',
    initials: '${f['initials'] ?? ''}',
    role: f['role'] == 'owner' ? HouseholdRole.owner : HouseholdRole.adult,
    // Strings only: anything else (a map or a number written by a modified client) is never shown as text.
    labels: [...(f['labels'] as List? ?? const []).whereType<String>()],
  );

  @override
  bool operator ==(Object other) =>
      other is HouseholdMember &&
      other.uid == uid &&
      other.name == name &&
      other.initials == initials &&
      other.role == role &&
      _sameList(other.labels, labels);

  @override
  int get hashCode => Object.hash(uid, name, initials, role, Object.hashAll(labels));

  @override
  String toString() => 'HouseholdMember($uid, $name, ${role.name}, $labels)';
}

/// How the person presents themself to the household when creating or joining.
/// The rule labels a member may share (research/household §3.5, R7): neutral options first, so a label never has to
/// say why. The member chooses; nothing is shared until they do. firestore.rules holds the same list
/// (`householdLabels()`, checked by firebase/test/elements.test.js) and refuses any other label (review round 2).
const neutralHouseholdLabels = ['Personal rule', "Can't eat some foods", 'Some dishes don\'t work for me'];

const specificHouseholdLabels = [
  'No peanuts',
  'No nuts',
  'No gluten',
  'No lactose',
  'No pork',
  'No fish',
  'No raw fish',
  'Vegetarian',
  // Neutral wording (research/household 3.4: "fasting" can reveal religious belief; review round 1).
  'Meat-free days',
  'Less salt',
  'Not spicy',
];

/// Every label the household accepts, in the order the app offers them.
const householdLabels = [...neutralHouseholdLabels, ...specificHouseholdLabels];

/// Age bands for eater cards (0014 decision 2: no exact ages needed). firestore.rules refuses any other value.
const eaterAgeBands = ['0-4', '5-9', '10-15', '16+'];

/// One allergy or skipped food on an eater card: one comma-free item of 1..[maxEaterItemLength] characters (rules).
const maxEaterItemLength = 60;

/// [items] as the rules accept them on an eater card: commas and line breaks made spaces, trimmed, each cut to
/// [maxEaterItemLength], at most 30; empty items and items that read as a bare number (the rules refuse those, so no
/// intake figure can ride in a food list) are dropped.
List<String> eaterItems(Iterable<String> items) => [
  for (final i in items)
    if (_clip(i.replaceAll(RegExp(r'[,\r\n]'), ' ').trim(), maxEaterItemLength).trim() case final t
        when t.isNotEmpty && !_numberText.hasMatch(t))
      t,
].take(30).toList();

/// The text of a finite number as the rules see it: starts with a digit, '+' or '-' and holds only digits, '.', 'E',
/// '+' and '-' (firestore.rules isFoodList).
final _numberText = RegExp(r'^[0-9+-][0-9.E+-]*$');

class MemberProfile {
  /// 1..40 characters.
  final String name;

  /// 1..3 characters.
  final String initials;

  /// At most [maxLabels], chosen by the person (research §3.5 R7).
  final List<String> labels;

  const MemberProfile({required this.name, required this.initials, this.labels = const []});

  static const maxLabels = 12;

  Map<String, Object?> fields() => {
    'name': _clip(name.trim(), 40),
    'initials': _clip(initials.trim(), 3),
    'labels': sharedLabels,
  };

  /// The labels as the household stores them: today's options only, each once, at most [maxLabels]. A label that is
  /// no longer offered (e.g. the pre-round-1 "Fasting days") is dropped at the next save, so the member can always
  /// take it back, and the rules would refuse it anyway (review round 2).
  List<String> get sharedLabels => [
    ...{...labels}.where(householdLabels.contains).take(maxLabels),
  ];
}

/// An invite: the code is the secret (128-bit random), valid until [expiresAt] (7 days).
class HouseholdInvite {
  final String code;
  final String householdId;
  final String createdBy;
  final DateTime expiresAt;

  const HouseholdInvite({
    required this.code,
    required this.householdId,
    required this.createdBy,
    required this.expiresAt,
  });

  /// The join link under the app's address [appBase] (e.g. `https://example.org/nouri/`): `…/nouri/#/join/{code}`.
  String link(String appBase) {
    final base = appBase.contains('#') ? appBase.substring(0, appBase.indexOf('#')) : appBase;
    return '${base.endsWith('/') ? base : '$base/'}#/join/$code';
  }
}

/// An eater card (0014 decisions 1 and 2): food facts only, for under-16s and people who don't use Nouri. It reaches
/// the household only with the writer's confirmation that the person or their parent agreed (consentBy, consentAt
/// are written by [HouseholdService.shareEater]).
class EaterCardData {
  final String id;

  /// 1..40 characters.
  final String nickname;

  /// For example "5-9" (1..16 characters).
  final String ageBand;
  final List<String> allergies;
  final List<String> avoid;
  final bool fasting;

  const EaterCardData({
    required this.id,
    required this.nickname,
    required this.ageBand,
    this.allergies = const [],
    this.avoid = const [],
    this.fasting = false,
  });

  static EaterCardData fromFields(String id, Map<String, Object?> f) => EaterCardData(
    id: id,
    nickname: '${f['nickname'] ?? ''}',
    ageBand: '${f['ageBand'] ?? ''}',
    allergies: [...(f['allergies'] as List? ?? const []).whereType<String>()],
    avoid: [...(f['avoid'] as List? ?? const []).whereType<String>()],
    fasting: f['fasting'] == true,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'nickname': nickname,
    'ageBand': ageBand,
    'allergies': allergies,
    'avoid': avoid,
    'fasting': fasting,
  };

  static EaterCardData fromJson(Map<String, Object?> json) => fromFields('${json['id']}', json);

  @override
  bool operator ==(Object other) =>
      other is EaterCardData &&
      other.id == id &&
      other.nickname == nickname &&
      other.ageBand == ageBand &&
      _sameList(other.allergies, allergies) &&
      _sameList(other.avoid, avoid) &&
      other.fasting == fasting;

  @override
  int get hashCode => Object.hash(id, nickname, ageBand, Object.hashAll(allergies), Object.hashAll(avoid), fasting);
}

/// A shared shopping-list item. No who-added or who-ticked field exists (0013 Q11). [deleted] is a tombstone, so a
/// device that cached the item learns it is gone.
class SharedListItem {
  final String id;
  final String name;
  final String amount;
  final String category;
  final bool ticked;

  /// Pack price in bani, or null.
  final int? price;
  final bool deleted;

  const SharedListItem({
    required this.id,
    required this.name,
    this.amount = '',
    required this.category,
    this.ticked = false,
    this.price,
    this.deleted = false,
  });

  static SharedListItem fromFields(String id, Map<String, Object?> f) => SharedListItem(
    id: id,
    name: '${f['name'] ?? ''}',
    amount: '${f['amount'] ?? ''}',
    category: '${f['category'] ?? ''}',
    ticked: f['ticked'] == true,
    price: f['price'] is int ? f['price'] as int : null,
    deleted: f['deleted'] == true,
  );

  Map<String, Object?> fields() => {
    'name': _clip(name, 80),
    'amount': _clip(amount, 40),
    'category': _clip(category, 40),
    'ticked': ticked,
    'price': price,
    'deleted': deleted,
  };

  SharedListItem copyWith({bool? ticked, bool? deleted}) => SharedListItem(
    id: id,
    name: name,
    amount: amount,
    category: category,
    ticked: ticked ?? this.ticked,
    price: price,
    deleted: deleted ?? this.deleted,
  );

  @override
  bool operator ==(Object other) =>
      other is SharedListItem &&
      other.id == id &&
      other.name == name &&
      other.amount == amount &&
      other.category == category &&
      other.ticked == ticked &&
      other.price == price &&
      other.deleted == deleted;

  @override
  int get hashCode => Object.hash(id, name, amount, category, ticked, price, deleted);

  @override
  String toString() => 'SharedListItem($id, $name, ticked: $ticked${deleted ? ', deleted' : ''})';
}

enum PantryState { have, low, out }

/// A shared pantry item: what the household has, never who used what (0013 Q11).
class SharedPantryItem {
  final String id;
  final String name;
  final String category;
  final PantryState state;
  final bool deleted;

  const SharedPantryItem({
    required this.id,
    required this.name,
    required this.category,
    this.state = PantryState.have,
    this.deleted = false,
  });

  static SharedPantryItem fromFields(String id, Map<String, Object?> f) => SharedPantryItem(
    id: id,
    name: '${f['name'] ?? ''}',
    category: '${f['category'] ?? ''}',
    state: PantryState.values.asNameMap()[f['state']] ?? PantryState.have,
    deleted: f['deleted'] == true,
  );

  Map<String, Object?> fields() => {
    'name': _clip(name, 80),
    'category': _clip(category, 40),
    'state': state.name,
    'deleted': deleted,
  };

  @override
  bool operator ==(Object other) =>
      other is SharedPantryItem &&
      other.id == id &&
      other.name == name &&
      other.category == category &&
      other.state == state &&
      other.deleted == deleted;

  @override
  int get hashCode => Object.hash(id, name, category, state, deleted);
}

/// The household actions of one signed-in person ([uid]). [HouseholdClient] over Firestore; app tests use
/// `MemoryHouseholdServer.as(uid)` with the same rules.
abstract interface class HouseholdService {
  String get uid;

  /// The household the person belongs to (from `users/{uid}.householdId`), or null. A stale id (removed by the owner,
  /// or the household is gone) answers null.
  Future<String?> currentHouseholdId();

  /// Like [currentHouseholdId], and also whether the person's account still names a household whose owner removed
  /// them ([HouseholdErrorKind.removed]; review round 3: a removed member was never told, their shared list just
  /// vanished). Stays true until [acknowledgeRemoval] or a new household.
  Future<({String? id, bool removed})> currentHousehold();

  /// The person has seen that they were removed: the account stops naming that household.
  Future<void> acknowledgeRemoval();

  /// Creates a household with the person as owner; returns its id. Throws [HouseholdErrorKind.inOtherHousehold]
  /// when the person is in one already.
  Future<String> create({required String name, required MemberProfile me});

  Future<HouseholdInfo> household(String hid);
  Future<List<HouseholdMember>> members(String hid);

  /// A new invite for [hid], valid [validFor] (at most 7 days).
  Future<HouseholdInvite> invite(String hid, {Duration validFor = inviteLifetime});

  /// The household's open invites (members only).
  Future<List<HouseholdInvite>> invites(String hid);

  /// Reads an invite by its code; null when it is wrong or expired (the rules answer both alike).
  Future<HouseholdInvite?> lookupInvite(String code);

  Future<void> revokeInvite(String code);

  /// Joins with [code] after the person's own consent (0014 decision 7): `consentAt` is stamped by the server.
  /// Returns the household id. Throws [HouseholdException] ([HouseholdErrorKind.inviteInvalid],
  /// [HouseholdErrorKind.alreadyMember], [HouseholdErrorKind.inOtherHousehold]).
  Future<String> join(String code, {required MemberProfile me});

  /// Leaves [hid]: deletes the person's member document; nobody is told why (research H6). The last one out
  /// deletes the household with everything in it.
  Future<void> leave(String hid);

  /// The owner removes [memberUid]: their member document goes, with a removed marker that keeps them from
  /// rejoining until [liftRemoval], and the invites they made.
  Future<void> remove(String hid, String memberUid);

  /// The people the owner removed from [hid] (owner only; ids, no names: the member document is gone).
  Future<List<String>> removedMembers(String hid);

  /// The owner lets [memberUid] join again with an invite.
  Future<void> liftRemoval(String hid, String memberUid);

  /// Deletes every invite this person made, in any household (account deletion).
  Future<void> revokeMyInvites();

  /// Changes the person's own name, initials and labels (role, joinedAt, consentAt and invite stay).
  Future<void> updateMe(String hid, MemberProfile me);

  Future<void> setHidePrices(String hid, bool hide);

  Future<List<EaterCardData>> eaters(String hid);

  /// Puts an eater card on the household, confirming (as this person, now) that the person or their parent agreed.
  Future<void> shareEater(String hid, EaterCardData card);
  Future<void> unshareEater(String hid, String id);

  /// Every list item, tombstones included.
  Future<List<SharedListItem>> listItems(String hid);
  Future<void> putListItem(String hid, SharedListItem item);

  /// Sets the tick of [itemId] to [ticked]: idempotent (ticking twice is ticking once), no name stored.
  Future<void> setTicked(String hid, String itemId, bool ticked);

  /// Takes [itemId] off the shared list: the document is deleted, nothing of it stays readable (review round 3).
  Future<void> removeListItem(String hid, String itemId);

  Future<List<SharedPantryItem>> pantryItems(String hid);
  Future<void> putPantryItem(String hid, SharedPantryItem item);
  Future<void> setPantryState(String hid, String itemId, PantryState state);
  Future<void> removePantryItem(String hid, String itemId);
}

/// Seven days (0014; phase 5 spec "Invite … 7-day expiry").
const inviteLifetime = Duration(days: 7);

/// A new invite code: 128 random bits as RFC 4648 base32, upper case, no padding (26 characters).
String newInviteCode([Random? random]) {
  final r = random ?? Random.secure();
  return base32(Uint8List.fromList(List.generate(16, (_) => r.nextInt(256))));
}

const _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

/// RFC 4648 base32 without padding.
String base32(List<int> bytes) {
  final out = StringBuffer();
  var buffer = 0;
  var bits = 0;
  for (final b in bytes) {
    buffer = (buffer << 8) | (b & 0xff);
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.write(_base32Alphabet[(buffer >> bits) & 31]);
    }
    buffer &= (1 << bits) - 1;
  }
  if (bits > 0) out.write(_base32Alphabet[(buffer << (5 - bits)) & 31]);
  return out.toString();
}

/// An invite code as typed or pasted (spaces, dashes, lower case, a whole link): the 26-character code, or null.
String? normalizeInviteCode(String input) {
  var text = input.trim();
  final join = text.lastIndexOf('/join/');
  if (join >= 0) text = text.substring(join + 6);
  final cleaned = text.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^[A-Z2-7]{26}$').hasMatch(cleaned) ? cleaned : null;
}

/// The code in groups for reading aloud or typing: `ABCD-EFGH-…`.
String groupedInviteCode(String code) {
  final parts = <String>[];
  for (var i = 0; i < code.length; i += 4) {
    parts.add(code.substring(i, i + 4 > code.length ? code.length : i + 4));
  }
  return parts.join('-');
}

/// A household id for [uid]: `{uid}_{20 random [A-Za-z0-9]}` (rules: only the creator can create at such an id).
String newHouseholdId(String uid, [Random? random]) {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final r = random ?? Random.secure();
  return '${uid}_${List.generate(20, (_) => chars[r.nextInt(chars.length)]).join()}';
}

/// [HouseholdService] over Firestore, as the person whose id token [client] sends.
class HouseholdClient implements HouseholdService {
  final FirestoreClient client;
  @override
  final String uid;
  final Random _random;
  final DateTime Function() _now;

  HouseholdClient(this.client, {required this.uid, Random? random, DateTime Function()? clock})
    : _random = random ?? Random.secure(),
      _now = clock ?? DateTime.now;

  String get _user => 'users/$uid';
  static String _hh(String hid) => 'households/$hid';

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirestoreException catch (e) {
      throw HouseholdException(switch (e.kind) {
        FirestoreErrorKind.permissionDenied => HouseholdErrorKind.refused,
        FirestoreErrorKind.network => HouseholdErrorKind.offline,
        FirestoreErrorKind.notFound => HouseholdErrorKind.notMember,
        _ => HouseholdErrorKind.failed,
      }, e);
    }
  }

  /// The write that sets `users/{uid}.householdId` to [hid] (creating the account document if [existing] is null).
  /// The rules accept it only in the commit that creates or deletes the matching member document (F1).
  FirestoreWrite _userWrite(String? hid, FirestoreDocument? existing) => FirestoreWrite.merge(
    _user,
    {'householdId': hid},
    serverTimestamps: [if (existing == null) 'createdAt'],
    precondition: Precondition.exists(existing != null),
  );

  /// Clears a `householdId` that still names [hid] although the person is out (removed by the owner).
  Future<void> _clearStale(String hid, FirestoreDocument? user) async {
    if (user == null || user.fields['householdId'] != hid) return;
    await client.commit([_userWrite(null, user)]);
  }

  @override
  Future<String?> currentHouseholdId() async => (await currentHousehold()).id;

  @override
  Future<({String? id, bool removed})> currentHousehold() => _guard(() async {
    final user = await client.get(_user);
    final hid = user?.fields['householdId'];
    if (hid is! String || hid.isEmpty) return (id: null, removed: false);
    try {
      // Reading the household needs membership: a removed member or a deleted household reads as refused or absent.
      final doc = await client.get(_hh(hid));
      if (doc == null) return (id: null, removed: false);
      return (id: hid, removed: false);
    } on FirestoreException catch (e) {
      if (e.kind != FirestoreErrorKind.permissionDenied) rethrow;
      // Refused: removed by the owner (their own marker says so) or the household is gone.
      return (id: null, removed: await _removedFrom(hid));
    }
  });

  @override
  Future<void> acknowledgeRemoval() => _guard(() async {
    final user = await client.get(_user);
    final hid = user?.fields['householdId'];
    if (hid is! String || hid.isEmpty) return;
    try {
      if (await client.get(_hh(hid)) != null) return; // Still a member: nothing to acknowledge.
    } on FirestoreException catch (e) {
      if (e.kind != FirestoreErrorKind.permissionDenied) rethrow;
    }
    await _clearStale(hid, user);
  });

  @override
  Future<String> create({required String name, required MemberProfile me}) => _guard(() async {
    if (await currentHouseholdId() != null) throw const HouseholdException(HouseholdErrorKind.inOtherHousehold);
    final user = await client.get(_user);
    final hid = newHouseholdId(uid, _random);
    await client.commit([
      FirestoreWrite.set(
        _hh(hid),
        {'name': _clip(name.trim().isEmpty ? 'Home' : name.trim(), 60), 'createdBy': uid, 'hidePrices': false},
        serverTimestamps: const ['createdAt'],
        precondition: const Precondition.exists(false),
      ),
      // Founded once (rules, review round 1): never deleted, so this id can never be founded again.
      FirestoreWrite.set('${_hh(hid)}/founded/once', const {}, precondition: const Precondition.exists(false)),
      FirestoreWrite.set(
        '${_hh(hid)}/members/$uid',
        {...me.fields(), 'role': 'owner'},
        serverTimestamps: const ['joinedAt', 'consentAt'],
        precondition: const Precondition.exists(false),
      ),
      _userWrite(hid, user),
    ]);
    return hid;
  });

  @override
  Future<HouseholdInfo> household(String hid) => _guard(() async {
    final doc = await client.get(_hh(hid));
    if (doc == null) throw const HouseholdException(HouseholdErrorKind.notMember);
    final f = doc.fields;
    return HouseholdInfo(
      id: hid,
      name: '${f['name'] ?? ''}',
      createdBy: '${f['createdBy'] ?? ''}',
      hidePrices: f['hidePrices'] == true,
    );
  });

  @override
  Future<List<HouseholdMember>> members(String hid) => _guard(() async {
    final docs = await client.listDocuments('${_hh(hid)}/members');
    final members = [for (final d in docs) HouseholdMember.fromFields(d.id, d.fields)];
    // Owner first, then by name: a stable order with no ranking in it.
    members.sort((a, b) => a.role != b.role ? a.role.index - b.role.index : a.name.compareTo(b.name));
    return members;
  });

  @override
  Future<HouseholdInvite> invite(String hid, {Duration validFor = inviteLifetime}) => _guard(() async {
    final lifetime = validFor > inviteLifetime ? inviteLifetime : validFor;
    final invite = HouseholdInvite(
      code: newInviteCode(_random),
      householdId: hid,
      createdBy: uid,
      expiresAt: _now().toUtc().add(lifetime),
    );
    await client.commit([
      FirestoreWrite.set('invites/${invite.code}', {
        'householdId': hid,
        'createdBy': uid,
        'expiresAt': invite.expiresAt,
      }, precondition: const Precondition.exists(false)),
    ]);
    return invite;
  });

  static HouseholdInvite _inviteOf(FirestoreDocument d) => HouseholdInvite(
    code: d.id,
    householdId: '${d.fields['householdId']}',
    createdBy: '${d.fields['createdBy']}',
    expiresAt: d.fields['expiresAt'] is DateTime ? d.fields['expiresAt'] as DateTime : DateTime.utc(1970),
  );

  Future<List<FirestoreDocument>> _inviteDocs(String hid) =>
      client.runQuery(collection: 'invites', where: FieldFilter('householdId', FilterOp.equal, hid));

  @override
  Future<List<HouseholdInvite>> invites(String hid) => _guard(() async {
    final now = _now().toUtc();
    return [
      for (final d in await _inviteDocs(hid))
        if (_inviteOf(d).expiresAt.isAfter(now)) _inviteOf(d),
    ];
  });

  @override
  Future<HouseholdInvite?> lookupInvite(String code) => _guard(() async {
    final normal = normalizeInviteCode(code);
    if (normal == null) return null;
    final HouseholdInvite invite;
    try {
      final doc = await client.get('invites/$normal');
      if (doc == null) return null;
      invite = _inviteOf(doc);
    } on FirestoreException catch (e) {
      // An expired invite reads as refused to non-members, like a wrong code (no oracle).
      if (e.kind == FirestoreErrorKind.permissionDenied) return null;
      rethrow;
    }
    if (await _removedFrom(invite.householdId)) throw const HouseholdException(HouseholdErrorKind.removed);
    return invite;
  });

  /// Whether the owner of [hid] removed this person (the rules let them read their own marker, review round 2). A
  /// refused read (rules before round 2) counts as no.
  Future<bool> _removedFrom(String hid) async {
    try {
      return await client.get('${_hh(hid)}/removed/$uid') != null;
    } on FirestoreException catch (e) {
      if (e.kind == FirestoreErrorKind.permissionDenied) return false;
      rethrow;
    }
  }

  @override
  Future<void> revokeInvite(String code) => _guard(() async {
    await client.commit([FirestoreWrite.delete('invites/$code')]);
  });

  @override
  Future<String> join(String code, {required MemberProfile me}) => _guard(() async {
    final invite = await lookupInvite(code);
    if (invite == null) throw const HouseholdException(HouseholdErrorKind.inviteInvalid);
    final hid = invite.householdId;
    final current = await currentHouseholdId();
    if (current == hid) throw const HouseholdException(HouseholdErrorKind.alreadyMember);
    if (current != null) throw const HouseholdException(HouseholdErrorKind.inOtherHousehold);
    final user = await client.get(_user);
    try {
      await client.commit([
        FirestoreWrite.set(
          '${_hh(hid)}/members/$uid',
          {...me.fields(), 'role': 'adult', 'invite': invite.code},
          serverTimestamps: const ['joinedAt', 'consentAt'],
          precondition: const Precondition.exists(false),
        ),
        _userWrite(hid, user),
      ]);
    } on FirestoreException catch (e) {
      if (e.kind == FirestoreErrorKind.conflict) throw HouseholdException(HouseholdErrorKind.alreadyMember, e);
      // Expired between the read and the write, revoked, its maker left, or the owner removed this person in the
      // meantime (the rules answer all of these alike; the person may read their own removal marker).
      if (e.kind == FirestoreErrorKind.permissionDenied) {
        if (await _removedFrom(hid)) throw HouseholdException(HouseholdErrorKind.removed, e);
        throw HouseholdException(HouseholdErrorKind.inviteInvalid, e);
      }
      rethrow;
    }
    return hid;
  });

  @override
  Future<void> leave(String hid) => _guard(() async {
    final self = '${_hh(hid)}/members/$uid';
    final user = await client.get(_user);
    final List<FirestoreDocument> members;
    try {
      members = await client.listDocuments('${_hh(hid)}/members');
    } on FirestoreException catch (e) {
      // Already out (removed by the owner): only the account document is left to tidy.
      if (e.kind != FirestoreErrorKind.permissionDenied) rethrow;
      await _clearStale(hid, user);
      return;
    }
    if (!members.any((m) => m.path == self)) {
      await _clearStale(hid, user);
      return;
    }
    final others = members.where((m) => m.path != self).toList();
    final invites = await _inviteDocs(hid);
    // The member document and the one-household index go together (rules, F1).
    final last = <FirestoreWrite>[
      FirestoreWrite.delete(self),
      if (user != null && user.fields['householdId'] == hid) _userWrite(null, user),
    ];
    if (others.isEmpty) {
      // The last one out: everything under the household first (subcollections outlive their parent), while this
      // person is still a member and may delete them; then the household, the member document and the index
      // together. Nobody else can create a household at this id (rules: ids start with the creator's uid).
      final deletes = <FirestoreWrite>[
        for (final d in invites) FirestoreWrite.delete(d.path),
        for (final c in const ['list', 'pantry', 'eaters', 'plan', 'removed'])
          for (final d in await client.listDocuments('${_hh(hid)}/$c')) FirestoreWrite.delete(d.path),
      ];
      await _commitAll(deletes);
      await client.commit([FirestoreWrite.delete(_hh(hid)), ...last]);
    } else {
      // This person's own open invites stop working anyway once they leave (rules); remove them too. The eater cards
      // they shared go (their confirmation of consent put them there), and their id leaves the shared plan.
      await _dropTraces(hid, uid, invites);
      await client.commit(last);
    }
  });

  /// Deletes what [who] leaves behind in [hid] while still a member's to delete: the open invites they made, the
  /// eater cards they confirmed consent for (that confirmation was the only basis for sharing, and once out they can
  /// no longer answer for it: F1), and their id and those cards' ids in the shared plan. Used by [leave] for oneself
  /// and by [remove] for the removed person (review round 1: after removal the rules no longer let them do it).
  Future<void> _dropTraces(String hid, String who, List<FirestoreDocument> invites) async {
    final eaters = await client.listDocuments('${_hh(hid)}/eaters');
    final theirs = {
      for (final d in eaters)
        if (d.fields['consentBy'] == who) d.id,
    };
    final plan = await client.listDocuments('${_hh(hid)}/plan');
    await _commitAll([
      for (final d in invites)
        if (d.fields['createdBy'] == who) FirestoreWrite.delete(d.path),
      for (final d in eaters)
        if (theirs.contains(d.id)) FirestoreWrite.delete(d.path),
      for (final d in plan)
        if (_withoutEaters(d, {who, ...theirs}) case final eaters?)
          FirestoreWrite.merge(d.path, {'eaters': eaters}, precondition: Precondition.updateTime(d.updateTime)),
    ]);
  }

  /// The plan entry's eater list without [gone], or null when none of them is in it.
  static List<Object?>? _withoutEaters(FirestoreDocument d, Set<String> gone) {
    final eaters = d.fields['eaters'];
    if (eaters is! List || !eaters.any(gone.contains)) return null;
    return [
      for (final e in eaters)
        if (!gone.contains(e)) e,
    ];
  }

  Future<void> _commitAll(List<FirestoreWrite> writes) async {
    for (var i = 0; i < writes.length; i += 400) {
      await client.commit(writes.sublist(i, min(i + 400, writes.length)));
    }
  }

  @override
  Future<void> remove(String hid, String memberUid) => _guard(() async {
    if (memberUid == uid) return leave(hid);
    // The removed marker goes with the removal (rules, F1): it keeps the person out whatever invite they hold, so the
    // invites others made stay open. The ones the removed person made are dead (their maker is out) and go too, as do
    // the eater cards they confirmed and their id in the plan: once removed, the rules no longer let them delete those,
    // not even when they delete their account (review round 1).
    await _dropTraces(hid, memberUid, await _inviteDocs(hid));
    await client.commit([
      FirestoreWrite.set('${_hh(hid)}/removed/$memberUid', const {}, serverTimestamps: const ['removedAt']),
      FirestoreWrite.delete('${_hh(hid)}/members/$memberUid', precondition: const Precondition.exists(true)),
    ]);
  });

  @override
  Future<List<String>> removedMembers(String hid) => _guard(() async {
    return [for (final d in await client.listDocuments('${_hh(hid)}/removed')) d.id];
  });

  @override
  Future<void> liftRemoval(String hid, String memberUid) => _guard(() async {
    await client.commit([FirestoreWrite.delete('${_hh(hid)}/removed/$memberUid')]);
  });

  @override
  Future<void> revokeMyInvites() => _guard(() async {
    final mine = await client.runQuery(collection: 'invites', where: FieldFilter('createdBy', FilterOp.equal, uid));
    await _commitAll([for (final d in mine) FirestoreWrite.delete(d.path)]);
  });

  @override
  Future<void> updateMe(String hid, MemberProfile me) => _guard(() async {
    await client.commit([
      FirestoreWrite.merge('${_hh(hid)}/members/$uid', me.fields(), precondition: const Precondition.exists(true)),
    ]);
  });

  @override
  Future<void> setHidePrices(String hid, bool hide) => _guard(() async {
    await client.commit([
      FirestoreWrite.merge(_hh(hid), {'hidePrices': hide}, precondition: const Precondition.exists(true)),
    ]);
  });

  @override
  Future<List<EaterCardData>> eaters(String hid) => _guard(() async {
    return [for (final d in await client.listDocuments('${_hh(hid)}/eaters')) EaterCardData.fromFields(d.id, d.fields)];
  });

  @override
  Future<void> shareEater(String hid, EaterCardData card) => _guard(() async {
    await client.commit([
      FirestoreWrite.set(
        '${_hh(hid)}/eaters/${card.id}',
        {
          'nickname': _clip(card.nickname.trim(), 40),
          'ageBand': card.ageBand,
          'allergies': eaterItems(card.allergies),
          'avoid': eaterItems(card.avoid),
          'fasting': card.fasting,
          'consentBy': uid,
        },
        serverTimestamps: const ['consentAt'],
      ),
    ]);
  });

  @override
  Future<void> unshareEater(String hid, String id) => _guard(() async {
    await client.commit([FirestoreWrite.delete('${_hh(hid)}/eaters/$id')]);
  });

  @override
  Future<List<SharedListItem>> listItems(String hid) => _guard(() async {
    return [for (final d in await client.listDocuments('${_hh(hid)}/list')) SharedListItem.fromFields(d.id, d.fields)];
  });

  @override
  Future<void> putListItem(String hid, SharedListItem item) => _guard(() async {
    final fields = item.fields();
    if (fields['price'] == null) fields.remove('price');
    await client.commit([
      FirestoreWrite.set('${_hh(hid)}/list/${item.id}', fields, serverTimestamps: const ['updatedAt']),
    ]);
  });

  @override
  Future<void> setTicked(String hid, String itemId, bool ticked) => _guard(() async {
    await client.commit([
      FirestoreWrite.merge(
        '${_hh(hid)}/list/$itemId',
        {'ticked': ticked},
        serverTimestamps: const ['updatedAt'],
        precondition: const Precondition.exists(true),
      ),
    ]);
  });

  /// Deletes the document (review round 3): a tombstone kept the item's name, amount, category and price readable by
  /// every member for the life of the household, though "Only for me" promises to take it back (an item can reveal a
  /// pregnancy or medicines, research/household §3.5). Every member reads the whole list each time, so an item that
  /// is gone simply drops off their list; deleting twice is harmless.
  @override
  Future<void> removeListItem(String hid, String itemId) => _guard(() async {
    await client.commit([FirestoreWrite.delete('${_hh(hid)}/list/$itemId')]);
  });

  @override
  Future<List<SharedPantryItem>> pantryItems(String hid) => _guard(() async {
    return [
      for (final d in await client.listDocuments('${_hh(hid)}/pantry')) SharedPantryItem.fromFields(d.id, d.fields),
    ];
  });

  @override
  Future<void> putPantryItem(String hid, SharedPantryItem item) => _guard(() async {
    await client.commit([
      FirestoreWrite.set('${_hh(hid)}/pantry/${item.id}', item.fields(), serverTimestamps: const ['updatedAt']),
    ]);
  });

  @override
  Future<void> setPantryState(String hid, String itemId, PantryState state) => _guard(() async {
    await client.commit([
      FirestoreWrite.merge(
        '${_hh(hid)}/pantry/$itemId',
        {'state': state.name},
        serverTimestamps: const ['updatedAt'],
        precondition: const Precondition.exists(true),
      ),
    ]);
  });

  /// Deletes the document, as [removeListItem] does (review round 3).
  @override
  Future<void> removePantryItem(String hid, String itemId) => _guard(() async {
    await client.commit([FirestoreWrite.delete('${_hh(hid)}/pantry/$itemId')]);
  });
}

String _clip(String s, int max) {
  final runes = s.runes.toList();
  return runes.length <= max ? s : String.fromCharCodes(runes.take(max));
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

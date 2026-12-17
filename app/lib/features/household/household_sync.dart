// A real household (phase 5 spec, "Household"; 0014; 0013 Q11) for people
// signed in to a build with a backend (`NOURI_FIREBASE` emulator or live).
// The default build (no backend) and the demo build never reach this file's
// network side: [householdServiceProvider] is null there and every screen
// keeps its old local-only behaviour.
//
// What lives where:
// - On the server, under households/{id}: the household's name and "hide
//   prices" switch, each member's name, initials and the rule labels they
//   chose, eater cards the cook confirmed may be shared, the shared list.
// - On this phone only: eater cards not (yet) shared ([localEatersProvider],
//   record `eaterCards`, device-only in the sync policy), the private
//   shelf: every line of the person's own list stays private until they
//   share it (0013 Q11: "items from a member's private plan default to
//   private"), and changes to the shared list made without a connection
//   (record `householdOutbox`, device-only), sent when Nouri is next open
//   and online.
//
// Nouri has no realtime listener (REST, phase 5 spec "Why REST"): the
// household is read when a household screen or the shop opens, when the app
// comes back to the front, after each change, and every
// [householdPollInterval] while such a screen is open.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../data/demo_mode.dart';
import '../../data/storage/records.dart';
import '../../data/sync/sync_config.dart';
import '../../data/sync/sync_storage.dart';
import '../account/account_state.dart';
import '../account/firebase_auth_repository.dart';

/// The signed-in person's household actions, or null when there is no
/// backend, nobody is signed in, or this is the demo build. Tests override it
/// with `MemoryHouseholdServer().as(uid)`.
final householdServiceProvider = Provider<HouseholdService?>((ref) {
  if (ref.watch(demoContentProvider)) return null;
  final config = ref.watch(firebaseConfigProvider);
  if (!config.enabled) return null;
  // Only the account matters: a change of the email's verified state right after sign-in must not rebuild the client,
  // whose close() aborts a read under way (seen in tool/sync_proof.mjs as an aborted GET users/{uid}; F2).
  final uid = ref.watch(accountStatusProvider.select((s) => s is SignedIn ? s.uid : ''));
  if (uid.isEmpty) return null;
  final auth = ref.watch(authRepositoryProvider);
  if (auth is! FirebaseAuthRepository) return null;
  final client = FirestoreClient(config, idToken: () => auth.client.idToken());
  ref.onDispose(client.close);
  return HouseholdClient(client, uid: uid);
});

/// How often an open household screen or shop reads the household again
/// (null: only on open, on return to the app and after a change; tests).
/// About 10 documents a read: 30 s on one open screen for an hour is about
/// 1,200 reads, against Spark's 50,000 a day.
final householdPollInterval = Provider<Duration?>((ref) => const Duration(seconds: 30));

/// While changes wait for a connection, how soon the phone tries to send them again (null: only at the next read;
/// tests). Without it a tick made offline waited for the next 30 s poll, or for none at all on a tab that stayed
/// open (review of A4). Offline tries cost no reads; the first one that gets through sends the changes and reads
/// once.
final householdRetryInterval = Provider<Duration?>((ref) => const Duration(seconds: 5));

/// Coming back to a screen that shows the household (the Shop tab) reads it again only when the last good read is
/// older than this: switching tabs back and forth costs no reads (Spark: 50,000 a day; F3).
final householdReturnReadGap = Provider<Duration>((ref) => const Duration(seconds: 15));

/// What this phone knows of the household.
@immutable
class HouseholdView {
  const HouseholdView({
    this.available = false,
    this.loaded = false,
    this.uid = '',
    this.id,
    this.info,
    this.members = const [],
    this.eaters = const [],
    this.list = const [],
    this.waiting = 0,
    this.problem,
    this.removedFrom,
  });

  /// Signed in to a build with a backend: households can be made and joined.
  final bool available;

  /// The household was read from the server at least once.
  final bool loaded;
  final String uid;

  /// The household id, or null when the person is in none.
  final String? id;
  final HouseholdInfo? info;
  final List<HouseholdMember> members;

  /// Eater cards shared with the household.
  final List<EaterCardData> eaters;

  /// The shared list, tombstones left out (changes made on this phone and not yet sent are shown as made).
  final List<SharedListItem> list;

  /// Changes to the shared list (ticks, shares, "stop sharing") made on this phone without a connection. They are
  /// kept on the phone, also when Nouri is closed, and sent at the next read that gets through (0013 Q11: every
  /// adult can tick and add offline).
  final int waiting;

  /// The last read or write that failed, in words.
  final String? problem;

  /// The owner removed this person from a household and they have not dismissed the note yet: the household's name,
  /// or '' when this phone does not know it (review round 3: a removed member was never told). Null otherwise.
  final String? removedFrom;

  bool get inHousehold => id != null;
  bool get isOwner => members.any((m) => m.uid == uid && m.role == HouseholdRole.owner);
  HouseholdMember? get me => members.where((m) => m.uid == uid).firstOrNull;
  bool get hidePrices => info?.hidePrices ?? false;

  /// The ids on the shared list.
  Set<String> get sharedIds => {for (final i in list) i.id};

  HouseholdView copyWith({
    bool? loaded,
    String? id,
    bool clearId = false,
    HouseholdInfo? info,
    List<HouseholdMember>? members,
    List<EaterCardData>? eaters,
    List<SharedListItem>? list,
    int? waiting,
    String? problem,
    bool clearProblem = false,
    String? removedFrom,
    bool clearRemoved = false,
  }) => HouseholdView(
    available: available,
    uid: uid,
    loaded: loaded ?? this.loaded,
    id: clearId ? null : (id ?? this.id),
    info: clearId ? null : (info ?? this.info),
    members: clearId ? const [] : (members ?? this.members),
    eaters: clearId ? const [] : (eaters ?? this.eaters),
    list: clearId ? const [] : (list ?? this.list),
    waiting: clearId ? 0 : (waiting ?? this.waiting),
    problem: clearProblem ? null : (problem ?? this.problem),
    removedFrom: clearRemoved ? null : (removedFrom ?? this.removedFrom),
  );
}

/// The note for a person the owner removed ([HouseholdView.removedFrom]); research/behaviour/05 S4 (say what
/// happened and what stays theirs, so a change is not left to guessing).
String removedNote(String name) =>
    '${name.isEmpty ? 'The owner of your household' : 'The owner of $name'} removed you from it. Its shared list and '
    'shared eater cards are no longer shown here. Your own list, your private shelf and your eater cards on this '
    'phone stay with you.';

/// One line for a household action that did not work.
String householdProblem(Object error) {
  final kind = error is HouseholdException ? error.kind : HouseholdErrorKind.failed;
  return switch (kind) {
    HouseholdErrorKind.offline => "No connection. Nothing changed; try again when you're online.",
    HouseholdErrorKind.inviteInvalid =>
      'This invite does not work any more: it expired, was cancelled, or the code is not complete. Ask for a new one.',
    HouseholdErrorKind.alreadyMember => 'You are already in this household.',
    HouseholdErrorKind.inOtherHousehold =>
      'You are already in a household. Nouri keeps one household per person: leave it first.',
    HouseholdErrorKind.notMember || HouseholdErrorKind.refused => 'You are no longer in this household.',
    // No "ask for a new invite": no invite to this household works for them (review round 2).
    HouseholdErrorKind.removed =>
      "You can't join this household again: you were removed from it. Other households are open to you.",
    HouseholdErrorKind.failed => "Couldn't reach the household. Try again.",
  };
}

/// A read of the household without a connection.
const householdReadOffline = "No connection. The household may have changed since; it's read again when you're online.";

/// Changes to the shared list made on this phone that wait for a connection. They are stored on the phone, so
/// closing Nouri does not lose them (F3; the A4 review's "Keep Nouri open" is no longer needed).
String waitingText(int n) =>
    '${n == 1 ? '1 change waits' : '$n changes wait'} for a connection. '
    '${n == 1 ? 'It is' : 'They are'} kept on this phone and ${n == 1 ? 'reaches' : 'reach'} the household the '
    'next time Nouri is open and online.';

/// One change to a shared-list item made on this phone and not yet sent. Each one sets a value rather than flipping
/// one, so sending it twice is the same as sending it once (0013 Q11: ticks idempotent per item); per item only the
/// last change waits.
@immutable
sealed class ListChange {
  const ListChange();

  Json toJson(String id);

  static ListChange? fromJson(Json json) => switch (json['op']) {
    'tick' => TickChange(json['ticked'] == true),
    'share' when json['item'] is Map => ShareChange(
      SharedListItem.fromFields('${json['id']}', (json['item'] as Map).cast<String, Object?>()),
    ),
    'unshare' => const UnshareChange(),
    _ => null,
  };
}

/// Sets the tick of an item already on the shared list.
final class TickChange extends ListChange {
  const TickChange(this.ticked);
  final bool ticked;

  @override
  Json toJson(String id) => {'id': id, 'op': 'tick', 'ticked': ticked};
}

/// Puts one of the person's own lines on the shared list (the whole item: name, pack, aisle, price, tick).
final class ShareChange extends ListChange {
  const ShareChange(this.item);
  final SharedListItem item;

  @override
  Json toJson(String id) => {'id': id, 'op': 'share', 'item': item.fields()};
}

/// Takes an item off the shared list.
final class UnshareChange extends ListChange {
  const UnshareChange();

  @override
  Json toJson(String id) => {'id': id, 'op': 'unshare'};
}

/// The change that waits after [next] follows [before] for the same item: a tick of an item whose share has not
/// gone out yet goes out with the share; otherwise the last change wins.
ListChange mergeListChange(ListChange? before, ListChange next) => switch ((before, next)) {
  (ShareChange(:final item), TickChange(:final ticked)) => ShareChange(item.copyWith(ticked: ticked)),
  _ => next,
};

/// Changes to the shared list waiting on this phone, for one person ([uid]) in one household ([hid]): another
/// account or another household on this phone never sends them.
@immutable
class HouseholdOutbox {
  const HouseholdOutbox({required this.uid, required this.hid, this.changes = const {}});

  final String uid;
  final String hid;

  /// By item id.
  final Map<String, ListChange> changes;
}

/// The waiting changes, version 1: `{"uid", "hid", "changes": [{"id", "op": "tick"|"share"|"unshare", "ticked"?,
/// "item"?}]}`. Device-only in the sync policy: it is this phone's queue for the household's own server copy, and
/// another device replaying it would send stale changes twice.
final householdOutboxRecord = RecordType<HouseholdOutbox>(
  key: 'householdOutbox',
  version: 1,
  encode: (o) => {
    'uid': o.uid,
    'hid': o.hid,
    'changes': [for (final e in o.changes.entries) e.value.toJson(e.key)],
  },
  decode: (data) => HouseholdOutbox(
    uid: '${data['uid']}',
    hid: '${data['hid']}',
    changes: {
      for (final c in (data['changes'] as List<Object?>).whereType<Map<Object?, Object?>>())
        '${c['id']}': ?ListChange.fromJson(c.cast<String, Object?>()),
    },
  ),
);

final householdSyncProvider = NotifierProvider<HouseholdSync, HouseholdView>(HouseholdSync.new);

/// The name of the household this phone's account was last read to be in, kept on the phone (under the account's
/// device keys, never synced) so that while signed out Me, Household and the sign-out sheet do not claim that nothing
/// is shared: the membership goes on on the server until the person leaves (review round 2). Null when not in one,
/// in a build without accounts, or after "Sign out and remove my data" or account deletion.
final lastHouseholdProvider = NotifierProvider<LastHousehold, String?>(LastHousehold.new);

class LastHousehold extends Notifier<String?> {
  static const _key = 'household';

  SyncStorage? get _storage => ref.read(firebaseConfigProvider).enabled ? ref.read(syncStorageProvider) : null;

  @override
  String? build() {
    try {
      return _storage?.readAccount(_key);
    } on StateError {
      return null;
    }
  }

  Future<void> set(String? name) async {
    if (name == state) return;
    state = name;
    try {
      await _storage?.writeAccount(_key, name);
    } on StateError {
      // No sync storage in this build.
    }
  }
}

class HouseholdSync extends Notifier<HouseholdView> {
  HouseholdService? _service;
  Future<void>? _refreshing;

  /// Changes to the shared list on their way to the household, or waiting for a connection, by item id (last change
  /// wins, [mergeListChange]). They are shown as made over every read until they are sent, so a read that was already
  /// under way cannot flick a tick back, and they are stored on the phone ([householdOutboxRecord]) so closing Nouri
  /// offline does not lose them.
  final Map<String, ListChange> _waiting = {};

  /// The household [_waiting] belongs to.
  String? _waitingHid;

  /// The next try at sending waiting changes ([householdRetryInterval]).
  Timer? _retry;

  /// When the household was last read without a problem ([refreshIfStale]).
  DateTime? _lastRead;

  @override
  HouseholdView build() {
    final service = _service = ref.watch(householdServiceProvider);
    _waiting.clear();
    _waitingHid = null;
    _lastRead = null;
    if (service == null) return const HouseholdView();
    // Changes left waiting when Nouri was closed, for this account only.
    final stored = ref.watch(userRecordsProvider).load(householdOutboxRecord);
    if (stored != null && stored.uid == service.uid && stored.changes.isNotEmpty) {
      _waiting.addAll(stored.changes);
      _waitingHid = stored.hid;
    }
    final lifecycle = AppLifecycleListener(onResume: _poke, onShow: _poke);
    ref.onDispose(lifecycle.dispose);
    ref.onDispose(() {
      _retry?.cancel();
      _retry = null;
    });
    scheduleMicrotask(_poke);
    // With changes waiting, the person was in that household when Nouri closed: the shop shows it (and what waits)
    // even when the first read finds no connection; the first good read corrects it.
    return HouseholdView(available: true, uid: service.uid, id: _waitingHid, waiting: _waiting.length);
  }

  void _poke() => unawaited(refresh());

  /// Stores [_waiting] on the phone (or removes the stored copy when nothing waits).
  void _saveWaiting() {
    final service = _service;
    final hid = _waitingHid;
    final records = ref.read(userRecordsProvider);
    final Future<void> write = _waiting.isEmpty || service == null || hid == null
        ? records.repository.delete(householdOutboxRecord.key)
        : records.save(householdOutboxRecord, HouseholdOutbox(uid: service.uid, hid: hid, changes: {..._waiting}));
    unawaited(write.catchError((Object e) => debugPrint('Nouri: could not store the waiting household changes ($e).')));
  }

  void _clearWaiting() {
    if (_waiting.isEmpty && _waitingHid == null) return;
    _waiting.clear();
    _waitingHid = null;
    _saveWaiting();
  }

  /// Removes [change] for [id] once sent, unless a newer change for the item came meanwhile.
  void _sent(String id, ListChange change) {
    if (!identical(_waiting[id], change)) return;
    _waiting.remove(id);
    _saveWaiting();
  }

  /// Tries again soon while changes wait for a connection (one try pending at a time).
  void _retryLater() {
    if (_waiting.isEmpty || _retry != null) return;
    final delay = ref.read(householdRetryInterval);
    if (delay == null) return;
    _retry = Timer(delay, () {
      _retry = null;
      _poke();
    });
  }

  /// The name of a household whose read was just refused (for [HouseholdView.removedFrom]).
  String? _lostName;

  /// The person dismissed the "removed" note: the account stops naming that household (review round 3).
  Future<void> acknowledgeRemoval() async {
    final service = _service;
    state = state.copyWith(clearRemoved: true);
    if (service == null) return;
    try {
      await service.acknowledgeRemoval();
    } on Object catch (e) {
      debugPrint('Nouri: could not clear the removed household ($e).');
    }
  }

  /// Reads the household again (one read at a time; a call during a read waits for it).
  Future<void> refresh() {
    final running = _refreshing;
    if (running != null) return running;
    final future = _refresh().whenComplete(() => _refreshing = null);
    return _refreshing = future;
  }

  /// Reads the household again unless the last good read is newer than [householdReturnReadGap]: for coming back to
  /// a screen, so switching tabs costs no reads.
  Future<void> refreshIfStale() {
    final last = _lastRead;
    if (last != null && DateTime.now().difference(last) < ref.read(householdReturnReadGap)) return Future.value();
    return refresh();
  }

  /// A read that starts after now (a read under way may predate a change just made).
  Future<void> _refreshAfterChange() async {
    final running = _refreshing;
    if (running != null) await running;
    await refresh();
  }

  Future<void> _refresh() async {
    final service = _service;
    if (service == null) return;
    try {
      final (:id, :removed) = await service.currentHousehold();
      final hid = id;
      if (_service != service) return;
      if (hid == null) {
        _clearWaiting();
        final name = state.info?.name ?? _lostName ?? ref.read(lastHouseholdProvider);
        _lostName = null;
        unawaited(ref.read(lastHouseholdProvider.notifier).set(null));
        // Removed by the owner: told once, until dismissed or a new household (review round 3); the "refused" note of
        // a read that failed on the removal is replaced by it, not wiped.
        final removedFrom = state.removedFrom ?? name ?? '';
        state = removed
            ? state.copyWith(loaded: true, clearId: true, clearProblem: true, removedFrom: removedFrom)
            : state.copyWith(loaded: true, clearId: true, clearProblem: true, clearRemoved: true);
        _lastRead = DateTime.now();
        return;
      }
      // Changes made in another household (left or removed since) never go to this one.
      if (_waitingHid != null && _waitingHid != hid) _clearWaiting();
      if (_waiting.isNotEmpty) await _sendWaiting(service, hid);
      final results = await Future.wait<Object>([
        service.household(hid),
        service.members(hid),
        service.eaters(hid),
        service.listItems(hid),
      ]);
      final info = results[0] as HouseholdInfo;
      final members = results[1] as List<HouseholdMember>;
      final eaters = results[2] as List<EaterCardData>;
      final list = results[3] as List<SharedListItem>;
      if (_service != service) return;
      unawaited(ref.read(lastHouseholdProvider.notifier).set(info.name));
      state = state.copyWith(
        loaded: true,
        id: hid,
        info: info,
        members: members,
        eaters: eaters,
        list: _withWaiting(_live(list)),
        waiting: _waiting.length,
        clearProblem: true,
        clearRemoved: true,
      );
      _lastRead = DateTime.now();
    } on Object catch (e) {
      _failed(e);
    }
  }

  /// Sends the changes made on this phone, in the order they were made. One that no longer has an item to land on
  /// (a tick of an item someone took off the list) is dropped; without a connection they all wait for the next read.
  Future<void> _sendWaiting(HouseholdService service, String hid) async {
    for (final (id, change) in [for (final e in _waiting.entries) (e.key, e.value)]) {
      try {
        await _send(service, hid, id, change);
      } on HouseholdException catch (e) {
        if (e.kind == HouseholdErrorKind.offline) rethrow;
        if (e.kind == HouseholdErrorKind.refused) rethrow;
      }
      _sent(id, change);
    }
  }

  static Future<void> _send(HouseholdService service, String hid, String id, ListChange change) => switch (change) {
    TickChange(:final ticked) => service.setTicked(hid, id, ticked),
    ShareChange(:final item) => service.putListItem(hid, item),
    UnshareChange() => service.removeListItem(hid, id),
  };

  /// [items] with the waiting changes shown as made.
  List<SharedListItem> _withWaiting(List<SharedListItem> items) {
    if (_waiting.isEmpty) return items;
    final byId = {for (final i in items) i.id: i};
    for (final MapEntry(key: id, value: change) in _waiting.entries) {
      switch (change) {
        case TickChange(:final ticked):
          if (byId[id] case final item?) byId[id] = item.copyWith(ticked: ticked);
        case ShareChange(:final item):
          byId[id] = item;
        case UnshareChange():
          byId.remove(id);
      }
    }
    return _live([...byId.values]);
  }

  void _failed(Object error) {
    final kind = error is HouseholdException ? error.kind : null;
    if (kind == HouseholdErrorKind.refused || kind == HouseholdErrorKind.notMember) {
      _lostName = state.info?.name ?? _lostName;
      _clearWaiting();
      unawaited(ref.read(lastHouseholdProvider.notifier).set(null));
      // Removed, or the household is gone: nothing of it stays on screen.
      state = state.copyWith(loaded: true, clearId: true, problem: householdProblem(error));
      return;
    }
    if (error is! HouseholdException) debugPrint('Nouri: household read failed ($error).');
    if (kind == HouseholdErrorKind.offline) _retryLater();
    state = state.copyWith(
      loaded: true,
      list: _withWaiting(state.list),
      waiting: _waiting.length,
      // A read changes nothing, so it does not say "nothing changed".
      problem: kind == HouseholdErrorKind.offline ? householdReadOffline : householdProblem(error),
    );
  }

  static List<SharedListItem> _live(List<SharedListItem> items) => [
    for (final i in items)
      if (!i.deleted) i,
  ]..sort((a, b) => a.name.compareTo(b.name));

  /// Runs [action] against the server, then reads again. Null on success, else the problem in words, which also
  /// stays on screen ([HouseholdView.problem]) until the next good read: a change that did not reach the household
  /// is never shown as made. [undo] takes back what was shown at once (it runs before the read, which cannot
  /// correct the screen without a connection).
  Future<String?> _act(Future<void> Function(HouseholdService service) action, {void Function()? undo}) async {
    final service = _service;
    if (service == null) return householdProblem(const HouseholdException(HouseholdErrorKind.failed));
    try {
      await action(service);
      await _refreshAfterChange();
      return null;
    } on Object catch (e) {
      if (e is! HouseholdException) debugPrint('Nouri: household action failed ($e).');
      undo?.call();
      await _refreshAfterChange();
      final problem = householdProblem(e);
      if (_service == service) state = state.copyWith(problem: problem);
      return problem;
    }
  }

  String? get _hid => state.id;

  /// Creates a household with the person as owner, after their consent (0014 decision 7).
  Future<String?> create({required String name, required MemberProfile me}) =>
      _act((s) => s.create(name: name, me: me));

  /// Joins with [code], after the consent screen.
  Future<String?> join(String code, {required MemberProfile me}) => _act((s) => s.join(code, me: me));

  Future<HouseholdInvite?> lookupInvite(String code) async {
    final service = _service;
    if (service == null) return null;
    return service.lookupInvite(code);
  }

  /// A new 7-day invite, or null with [HouseholdView.problem] set.
  Future<HouseholdInvite?> invite() async {
    final service = _service;
    final hid = _hid;
    if (service == null || hid == null) return null;
    try {
      return await service.invite(hid);
    } on Object catch (e) {
      state = state.copyWith(problem: householdProblem(e));
      return null;
    }
  }

  /// Leaves the household. Nobody is asked or told why (research H6).
  Future<String?> leave() async {
    final hid = _hid;
    if (hid == null) return null;
    return _act((s) => s.leave(hid));
  }

  /// The owner removes [uid] (and the household's open invites).
  Future<String?> remove(String uid) async {
    final hid = _hid;
    if (hid == null) return null;
    return _act((s) => s.remove(hid, uid));
  }

  Future<String?> setLabels(List<String> labels) async {
    final hid = _hid;
    final me = state.me;
    if (hid == null || me == null) return null;
    return _act((s) => s.updateMe(hid, MemberProfile(name: me.name, initials: me.initials, labels: labels)));
  }

  Future<String?> setHidePrices(bool hide) async {
    final hid = _hid;
    if (hid == null) return null;
    final info = state.info;
    if (info != null) {
      state = state.copyWith(
        info: HouseholdInfo(id: info.id, name: info.name, createdBy: info.createdBy, hidePrices: hide),
      );
    }
    return _act((s) => s.setHidePrices(hid, hide), undo: () => state = state.copyWith(info: info));
  }

  /// Shares an eater card after the cook confirmed the person (or their parent) agreed.
  Future<String?> shareEater(EaterCardData card) async {
    final hid = _hid;
    if (hid == null) return null;
    return _act((s) => s.shareEater(hid, card));
  }

  Future<String?> unshareEater(String id) async {
    final hid = _hid;
    if (hid == null) return null;
    return _act((s) => s.unshareEater(hid, id));
  }

  /// Puts one of the person's own lines on the shared list (off the private shelf). Without a connection the share
  /// waits on this phone like a tick ([change]).
  Future<String?> share(SharedListItem item) => change(item.id, ShareChange(item));

  /// Takes a line off the shared list: back to the private shelf for whoever has it in their own list. Without a
  /// connection it waits on this phone ([change]).
  Future<String?> unshare(String id) => change(id, const UnshareChange());

  /// Ticks [id] on the shared list (idempotent: it sets the tick, it does not flip a stored value). Nothing says
  /// who ticked (0013 Q11).
  Future<String?> tick(String id, bool ticked) => change(id, TickChange(ticked));

  /// Makes [next] to the shared item [id]: shown at once, stored on the phone, then sent. Without a connection it
  /// stays on this phone (also when Nouri is closed) and goes out at the next read that gets through (0013 Q11:
  /// every adult can tick and add offline); null then too, and [HouseholdView.waiting] says so. Any other failure
  /// takes the change back at once and returns the problem, which stays on screen until a good read.
  Future<String?> change(String id, ListChange next) async {
    final hid = _hid;
    final service = _service;
    if (hid == null || service == null) return null;
    if (_waitingHid != hid) {
      _waiting.clear();
      _waitingHid = hid;
    }
    final before = state.list;
    final queued = _waiting[id] = mergeListChange(_waiting[id], next);
    _saveWaiting();
    state = state.copyWith(list: _withWaiting(state.list));
    try {
      await _send(service, hid, id, queued);
    } on Object catch (e) {
      final kind = e is HouseholdException ? e.kind : HouseholdErrorKind.failed;
      if (kind == HouseholdErrorKind.offline) {
        if (_service == service) {
          state = state.copyWith(waiting: _waiting.length);
          _retryLater();
        }
        return null;
      }
      if (e is! HouseholdException) debugPrint('Nouri: household change failed ($e).');
      _sent(id, queued);
      if (_service == service) state = state.copyWith(list: before);
      await _refreshAfterChange();
      final problem = householdProblem(e);
      if (_service == service) state = state.copyWith(problem: problem);
      return problem;
    }
    _sent(id, queued);
    await _refreshAfterChange();
    return null;
  }
}

/// Keeps the household fresh while a screen that shows it is open: watch it
/// from that screen's build.
final householdLiveProvider = Provider.autoDispose<void>((ref) {
  final view = ref.watch(householdSyncProvider.select((v) => v.available));
  if (!view) return;
  final sync = ref.read(householdSyncProvider.notifier);
  // A screen coming back (the Shop tab stays built, F3) reads only when the last read is not recent.
  unawaited(sync.refreshIfStale());
  final interval = ref.watch(householdPollInterval);
  if (interval == null) return;
  final timer = Timer.periodic(interval, (_) => unawaited(sync.refresh()));
  ref.onDispose(timer.cancel);
});

// ---- eater cards on this phone ----

/// Eater cards, version 1: `{"cards": [{"id", "nickname", "ageBand", "allergies", "avoid", "fasting"}],
/// "shared": ["id"]}`. Device-only in the sync policy: allergies and fasting are Art. 9 data, kept on the cook's
/// phone unless the cook confirms the person or their parent agreed to share them with the household (0014 premise
/// correction; phase 5 spec "Eater cards").
/// The eater cards on this phone.
typedef EaterCards = List<EaterCardData>;

final eaterCardsRecord = RecordType<EaterCards>(
  key: 'eaterCards',
  version: 1,
  encode: (cards) => {
    'cards': [for (final c in cards) c.toJson()],
  },
  decode: (data) => [for (final c in data['cards'] as List<Object?>) EaterCardData.fromJson(c as Json)],
);

final localEatersProvider = NotifierProvider<LocalEaters, List<EaterCardData>>(LocalEaters.new);

class LocalEaters extends Notifier<List<EaterCardData>> with PersistedNotifier<List<EaterCardData>> {
  @override
  RecordType<EaterCards> get record => eaterCardsRecord;

  @override
  List<EaterCardData> build() => loadStored() ?? const [];

  void put(EaterCardData card) => state = [...state.where((c) => c.id != card.id), card];

  void remove(String id) => state = [...state.where((c) => c.id != id)];
}

/// The rule labels a member may share (research/household §3.5, R7) and the eater-card age bands (0014 decision 2):
/// one list each in packages/sync, which the Firestore rules repeat and enforce (review round 2).
const neutralLabels = neutralHouseholdLabels;

const specificLabels = specificHouseholdLabels;

const ageBands = eaterAgeBands;

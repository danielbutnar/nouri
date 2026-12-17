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
//   record `eaterCards`, device-only in the sync policy), and the private
//   shelf: every line of the person's own list stays private until they
//   share it (0013 Q11: "items from a member's private plan default to
//   private").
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
import '../account/account_state.dart';
import '../account/firebase_auth_repository.dart';

/// The signed-in person's household actions, or null when there is no
/// backend, nobody is signed in, or this is the demo build. Tests override it
/// with `MemoryHouseholdServer().as(uid)`.
final householdServiceProvider = Provider<HouseholdService?>((ref) {
  if (ref.watch(demoContentProvider)) return null;
  final config = ref.watch(firebaseConfigProvider);
  if (!config.enabled) return null;
  final status = ref.watch(accountStatusProvider);
  if (status is! SignedIn || status.uid.isEmpty) return null;
  final auth = ref.watch(authRepositoryProvider);
  if (auth is! FirebaseAuthRepository) return null;
  final client = FirestoreClient(config, idToken: () => auth.client.idToken());
  ref.onDispose(client.close);
  return HouseholdClient(client, uid: status.uid);
});

/// How often an open household screen or shop reads the household again
/// (null: only on open, on return to the app and after a change; tests).
/// About 10 documents a read: 30 s on one open screen for an hour is about
/// 1,200 reads, against Spark's 50,000 a day.
final householdPollInterval = Provider<Duration?>((ref) => const Duration(seconds: 30));

/// While ticks wait for a connection, how soon the phone tries to send them again (null: only at the next read;
/// tests). Without it a tick made offline waited for the next 30 s poll, or for none at all on a tab that stayed
/// open (review of A4). Offline tries cost no reads; the first one that gets through sends the ticks and reads once.
final householdRetryInterval = Provider<Duration?>((ref) => const Duration(seconds: 5));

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
    this.ticksWaiting = 0,
    this.problem,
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

  /// The shared list, tombstones left out (ticks made on this phone and not yet sent are shown as made).
  final List<SharedListItem> list;

  /// Ticks made on this phone without a connection, sent at the next read (0013 Q11: ticks work offline).
  final int ticksWaiting;

  /// The last read or write that failed, in words.
  final String? problem;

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
    int? ticksWaiting,
    String? problem,
    bool clearProblem = false,
  }) => HouseholdView(
    available: available,
    uid: uid,
    loaded: loaded ?? this.loaded,
    id: clearId ? null : (id ?? this.id),
    info: clearId ? null : (info ?? this.info),
    members: clearId ? const [] : (members ?? this.members),
    eaters: clearId ? const [] : (eaters ?? this.eaters),
    list: clearId ? const [] : (list ?? this.list),
    ticksWaiting: clearId ? 0 : (ticksWaiting ?? this.ticksWaiting),
    problem: clearProblem ? null : (problem ?? this.problem),
  );
}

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
    HouseholdErrorKind.failed => "Couldn't reach the household. Try again.",
  };
}

/// A read of the household without a connection.
const householdReadOffline = "No connection. The household may have changed since; it's read again when you're online.";

/// Ticks made on this phone that wait for a connection.
String ticksWaitingText(int n) =>
    '${n == 1 ? '1 tick waits' : '$n ticks wait'} for a connection. Keep Nouri open; '
    '${n == 1 ? 'it reaches' : 'they reach'} the household when you are back online.';

final householdSyncProvider = NotifierProvider<HouseholdSync, HouseholdView>(HouseholdSync.new);

class HouseholdSync extends Notifier<HouseholdView> {
  HouseholdService? _service;
  Future<void>? _refreshing;

  /// Ticks on their way to the household, or waiting for a connection, by item id (last value wins; a tick sets a
  /// value, so sending it twice is sending it once). They are shown as made over every read until they are sent, so
  /// a read that was already under way cannot flick a tick back. Kept in memory: closing Nouri offline loses them.
  final Map<String, bool> _ticks = {};

  /// The next try at sending waiting ticks ([householdRetryInterval]).
  Timer? _retry;

  @override
  HouseholdView build() {
    final service = _service = ref.watch(householdServiceProvider);
    if (service == null) return const HouseholdView();
    final lifecycle = AppLifecycleListener(onResume: _poke, onShow: _poke);
    ref.onDispose(lifecycle.dispose);
    ref.onDispose(() {
      _retry?.cancel();
      _retry = null;
    });
    scheduleMicrotask(_poke);
    return HouseholdView(available: true, uid: service.uid);
  }

  void _poke() => unawaited(refresh());

  /// Tries again soon while ticks wait for a connection (one try pending at a time).
  void _retryTicksLater() {
    if (_ticks.isEmpty || _retry != null) return;
    final delay = ref.read(householdRetryInterval);
    if (delay == null) return;
    _retry = Timer(delay, () {
      _retry = null;
      _poke();
    });
  }

  /// Reads the household again (one read at a time; a call during a read waits for it).
  Future<void> refresh() {
    final running = _refreshing;
    if (running != null) return running;
    final future = _refresh().whenComplete(() => _refreshing = null);
    return _refreshing = future;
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
      final hid = await service.currentHouseholdId();
      if (_service != service) return;
      if (hid == null) {
        _ticks.clear();
        state = state.copyWith(loaded: true, clearId: true, clearProblem: true);
        return;
      }
      if (_ticks.isNotEmpty) await _sendTicks(service, hid);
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
      state = state.copyWith(
        loaded: true,
        id: hid,
        info: info,
        members: members,
        eaters: eaters,
        list: _withTicks(_live(list)),
        ticksWaiting: _ticks.length,
        clearProblem: true,
      );
    } on Object catch (e) {
      _failed(e);
    }
  }

  /// Sends the ticks made on this phone. One that no longer has an item to land on is dropped; without a connection
  /// they all wait for the next read.
  Future<void> _sendTicks(HouseholdService service, String hid) async {
    for (final (id, ticked) in [for (final e in _ticks.entries) (e.key, e.value)]) {
      try {
        await service.setTicked(hid, id, ticked);
      } on HouseholdException catch (e) {
        if (e.kind == HouseholdErrorKind.offline) rethrow;
        if (e.kind == HouseholdErrorKind.refused) rethrow;
      }
      if (_ticks[id] == ticked) _ticks.remove(id);
    }
  }

  List<SharedListItem> _withTicks(List<SharedListItem> items) => _ticks.isEmpty
      ? items
      : [
          for (final i in items)
            if (_ticks[i.id] case final t? when t != i.ticked) i.copyWith(ticked: t) else i,
        ];

  void _failed(Object error) {
    final kind = error is HouseholdException ? error.kind : null;
    if (kind == HouseholdErrorKind.refused || kind == HouseholdErrorKind.notMember) {
      _ticks.clear();
      // Removed, or the household is gone: nothing of it stays on screen.
      state = state.copyWith(loaded: true, clearId: true, problem: householdProblem(error));
      return;
    }
    if (error is! HouseholdException) debugPrint('Nouri: household read failed ($error).');
    if (kind == HouseholdErrorKind.offline) _retryTicksLater();
    state = state.copyWith(
      loaded: true,
      list: _withTicks(state.list),
      ticksWaiting: _ticks.length,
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

  /// Puts one of the person's own lines on the shared list (off the private shelf).
  Future<String?> share(SharedListItem item) async {
    final hid = _hid;
    if (hid == null) return null;
    final before = state.list;
    state = state.copyWith(list: _live([...state.list.where((i) => i.id != item.id), item]));
    return _act((s) => s.putListItem(hid, item), undo: () => state = state.copyWith(list: before));
  }

  /// Takes a line off the shared list: back to the private shelf for whoever has it in their own list.
  Future<String?> unshare(String id) async {
    final hid = _hid;
    if (hid == null) return null;
    final before = state.list;
    state = state.copyWith(list: [...state.list.where((i) => i.id != id)]);
    return _act((s) => s.removeListItem(hid, id), undo: () => state = state.copyWith(list: before));
  }

  /// Ticks [id] on the shared list (idempotent: it sets the tick, it does not flip a stored value). Nothing says
  /// who ticked (0013 Q11). Without a connection the tick stays on this phone and goes out at the next read
  /// (0013 Q11: every adult can tick offline); null then too, and [HouseholdView.ticksWaiting] says so.
  Future<String?> tick(String id, bool ticked) async {
    final hid = _hid;
    final service = _service;
    if (hid == null || service == null) return null;
    _ticks[id] = ticked;
    state = state.copyWith(list: _withTicks(state.list));
    try {
      await service.setTicked(hid, id, ticked);
    } on HouseholdException catch (e) {
      if (e.kind == HouseholdErrorKind.offline) {
        if (_service == service) {
          state = state.copyWith(ticksWaiting: _ticks.length);
          _retryTicksLater();
        }
        return null;
      }
      if (_ticks[id] == ticked) _ticks.remove(id);
      await _refreshAfterChange();
      final problem = householdProblem(e);
      if (_service == service) state = state.copyWith(problem: problem);
      return problem;
    }
    if (_ticks[id] == ticked) _ticks.remove(id);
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
  unawaited(sync.refresh());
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

/// The rule labels a member may share (research/household §3.5, R7): neutral options first, so a label never has to
/// say why. The member chooses; nothing is shared until they do.
const neutralLabels = ['Personal rule', "Can't eat some foods", 'Some dishes don\'t work for me'];

const specificLabels = [
  'No peanuts',
  'No nuts',
  'No gluten',
  'No lactose',
  'No pork',
  'No fish',
  'No raw fish',
  'Vegetarian',
  'Fasting days',
  'Less salt',
  'Not spicy',
];

/// Age bands for eater cards (0014 decision 2: no exact ages needed).
const ageBands = ['0-4', '5-9', '10-15', '16+'];

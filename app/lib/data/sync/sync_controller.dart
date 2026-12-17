// Sync in the app (phase 5 spec, "Sync" and "Consent"): when the person is
// signed in and has switched sync on, the A2 engine pulls and pushes their
// records in the background. It runs on app start, a few seconds after each
// save (debounced), when the app comes back to the front, and on a slow
// timer; never on the UI's path, and never while sync is off.
//
// Each run first asks Firebase Auth whether the account still exists (a
// deleted account's id token keeps working for up to an hour, and a sync in
// that hour would write the person's data back under a deleted account),
// then reads the account's consent (so every device's switches agree; review
// of A2), then syncs. Withdrawing consent deletes the server copy; deleting
// the account deletes everything on the server first, then the sign-in.
//
// F2, account safety: the records on this phone belong to one account (its
// "owner", device-only). Another account signing in never gets them: sync
// stays off until the person removes them or signs in as the owner again.
// And a phone that has data of its own but has never synced with the account
// asks once, before its first sync, whose answers to keep when the two differ
// (the merge rule needs a common base to be fair).
import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../features/account/account_state.dart';
import '../../features/account/firebase_auth_repository.dart';
import '../../features/household/household_sync.dart';
import '../../design/design.dart';
import '../../platform/push/push_api.dart';
import '../../platform/push/push_controller.dart';
import '../storage/records.dart';
import 'record_versions.dart';
import 'sync_config.dart';
import 'sync_storage.dart';

/// What sync is doing on this device.
enum SyncPhase {
  /// Not signed in, or sync is switched off.
  off,

  /// In sync (as of [SyncState.lastSynced]).
  idle,
  syncing,

  /// No connection; it tries again by itself.
  offline,

  /// Something went wrong; [SyncState.problem] says what. It tries again.
  error,
}

/// Something the person should hear about once.
enum AccountNotice {
  /// The account was deleted from another device; the synced copy was removed from this phone.
  accountGone,

  /// The sign-in on this phone ended (signed out elsewhere, password changed); the data stays here.
  sessionEnded,

  /// Sync was switched off on another device; this phone keeps its copy.
  syncOffElsewhere,

  /// This phone deleted the account.
  accountDeleted,

  /// The account's deletion has started and not finished (review round 4): sync is paused; once the account is gone
  /// the synced copy is removed, and a deletion that stopped half-way is finished by trying again.
  deletionUnfinished,
}

/// Whose answers a phone's first sync keeps where this phone and the account differ (F2).
enum FirstSyncChoice {
  /// "Use my account's data": the account's records replace this phone's ([SyncEngine.syncPreferringRemote]).
  account,

  /// "Keep this phone's answers": the ordinary first sync (this phone's side wins where both differ).
  phone,
}

/// The consent this phone stored with its sync state, and whether it came from the single "Health answers" flag of
/// before S5 (S5.5 "Migration"): `health: true` maps to every kind, which is exactly what it covered; anything else
/// to none. Nobody shares more than before (D6).
(SyncConsent, bool) savedConsent(Map<String, Object?> saved) {
  final everyday = saved['everyday'] == true;
  if (saved['kinds'] is List) return (SyncConsent(everyday: everyday, health: HealthKind.parse(saved['kinds'])), false);
  final single = saved['health'] == true;
  return (SyncConsent(everyday: everyday, health: single ? HealthKind.all : const {}), single && everyday);
}

@immutable
class SyncState {
  const SyncState({
    this.configured = false,
    this.consent = SyncConsent.off,
    this.deviceOn = false,
    this.consentKnown = false,
    this.phase = SyncPhase.off,
    this.lastSynced,
    this.problem,
    this.notice,
    this.foreignData = false,
    this.kindsNoticeDue = false,
  });

  /// The build has a backend (`NOURI_FIREBASE` set).
  final bool configured;

  /// The account's sync choices, as last read from the server.
  final SyncConsent consent;

  /// The person said yes to syncing on this phone.
  final bool deviceOn;

  /// [consent] was read from the server at least once for the signed-in account.
  final bool consentKnown;
  final SyncPhase phase;
  final DateTime? lastSynced;
  final String? problem;
  final AccountNotice? notice;

  /// The records on this phone belong to another account than the one signed in (F2: a shared phone). Sync stays off
  /// until the person removes them ([SyncController.removeForeignData]) or the owner signs in again.
  final bool foreignData;

  /// The health choice reached this phone as the single "Health answers" switch of before S5, mapped to every kind
  /// (S5.5 "Migration", D6), and the person has not yet looked at the kinds on this phone. Persisted per device.
  final bool kindsNoticeDue;

  /// The one-time notice "Health answers are now chosen kind by kind" shows (S5.2): only while every kind is on.
  bool get showKindsNotice => kindsNoticeDue && active && consent.allHealth;

  /// This phone syncs.
  bool get active => deviceOn && consent.everyday && !foreignData;

  SyncState copyWith({
    SyncConsent? consent,
    bool? deviceOn,
    bool? consentKnown,
    SyncPhase? phase,
    DateTime? lastSynced,
    String? problem,
    bool clearProblem = false,
    AccountNotice? notice,
    bool clearNotice = false,
    bool? foreignData,
    bool? kindsNoticeDue,
  }) => SyncState(
    configured: configured,
    consent: consent ?? this.consent,
    deviceOn: deviceOn ?? this.deviceOn,
    consentKnown: consentKnown ?? this.consentKnown,
    phase: phase ?? this.phase,
    lastSynced: lastSynced ?? this.lastSynced,
    problem: clearProblem ? null : (problem ?? this.problem),
    notice: clearNotice ? null : (notice ?? this.notice),
    foreignData: foreignData ?? this.foreignData,
    kindsNoticeDue: kindsNoticeDue ?? this.kindsNoticeDue,
  );

  @override
  bool operator ==(Object other) =>
      other is SyncState &&
      other.configured == configured &&
      other.consent == consent &&
      other.deviceOn == deviceOn &&
      other.consentKnown == consentKnown &&
      other.phase == phase &&
      other.lastSynced == lastSynced &&
      other.problem == problem &&
      other.notice == notice &&
      other.foreignData == foreignData &&
      other.kindsNoticeDue == kindsNoticeDue;

  @override
  int get hashCode => Object.hash(
    configured,
    consent,
    deviceOn,
    consentKnown,
    phase,
    lastSynced,
    problem,
    notice,
    foreignData,
    kindsNoticeDue,
  );

  @override
  String toString() =>
      'SyncState(${phase.name}, consent: $consent, deviceOn: $deviceOn, last: $lastSynced, problem: $problem, '
      'notice: $notice${foreignData ? ', foreign data' : ''})';
}

/// Shown wherever the person is when another device deleted the account.
const accountGoneToast = 'Your account was deleted on another device, so its synced data is removed from this phone.';

/// Long enough to read a two-line message about the account.
const noticeToastDuration = Duration(seconds: 8);

/// Shown when the sign-in on this phone ended by itself.
const sessionEndedToast = 'You are signed out on this phone. Your data is still here; sign in again in Me.';

/// How an account action that needs the server ended.
/// What [SyncController.deleteIfEmpty] did.
enum EmptyAccountOutcome {
  /// The account held nothing on the server and is deleted, with this phone's records.
  deleted,

  /// The account holds data (synced from another device): not deleted.
  holdsData,

  /// The account holds nothing on the server but is kept: it was not created in this session, or it could not be
  /// read or deleted (offline).
  kept,
}

enum SyncActionResult {
  done,
  offline,
  failed,

  /// [SyncController.turnOn]: this phone has never synced with the account and both hold answers that differ; ask
  /// which to keep ([FirstSyncChoice]) and call it again with the choice. Nothing changed yet.
  needsChoice,
}

/// Opens the server side of an account: `users/{uid}` and its records.
typedef SyncAccountOpener = SyncAccount Function(String uid, String device);

/// The server side of the signed-in account. Tests override it with [MemorySyncAccount]s.
final syncAccountOpenerProvider = Provider<SyncAccountOpener>((ref) {
  final config = ref.watch(firebaseConfigProvider);
  final auth = ref.watch(authRepositoryProvider);
  return (uid, device) {
    if (auth is! FirebaseAuthRepository) throw StateError('Sync needs Firebase sign-in.');
    // The id token is read from the repository's current client at each request (re-authentication swaps it).
    final client = FirestoreClient(config, idToken: () => auth.client.idToken());
    return FirestoreSyncAccount(client, uid: uid, device: device);
  };
});

/// When sync runs. Tests replace the timers.
class SyncTiming {
  const SyncTiming({
    this.debounce = const Duration(seconds: 3),
    this.maxDelay = const Duration(seconds: 30),
    this.interval = const Duration(minutes: 15),
    this.retryDelay = const Duration(seconds: 10),
    this.timerFactory,
  });

  final Duration debounce;
  final Duration maxDelay;
  final Duration interval;
  final Duration retryDelay;
  final TimerFactory? timerFactory;
}

final syncTimingProvider = Provider<SyncTiming>((ref) => const SyncTiming());

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);

/// This phone syncs now: sync is on ([SyncState.active]) and someone is signed in. After "Sign out, keep my data here"
/// (or a session that ended) the choice stays for the next sign-in, but nothing syncs, so what the screens say and
/// what "Delete all my data" does are about this phone only (review round 1: the copy still said "synced" and the
/// delete always failed).
final syncingHereProvider = Provider<bool>(
  (ref) => ref.watch(syncControllerProvider.select((s) => s.active)) && ref.watch(accountStatusProvider) is SignedIn,
);

class SyncController extends Notifier<SyncState> {
  SyncStorage? _storage;
  AuthRepository? _auth;
  SyncEngine? _engine;
  SyncScheduler? _scheduler;
  SyncAccount? _account;
  String? _uid;
  AppLifecycleListener? _lifecycle;
  Future<void>? _opening;

  /// A deliberate sign-out or deletion is under way: the session ending is not news.
  bool _leaving = false;

  /// The account is being deleted: a run that is under way must not push anything any more.
  bool _deleting = false;

  /// The run under way, if any (the scheduler only says whether one is running).
  Future<SyncReport>? _running;

  /// The person chose "Use my account's data" for this phone's first sync (F2); kept until a first sync gets through.
  bool _startFromAccount = false;

  /// "Use my account's data" (or a restore at the start of setup, S5b) has not got through yet: the account's records
  /// are not on this phone.
  bool get accountFirstPending => _startFromAccount;

  @override
  SyncState build() {
    final config = ref.watch(firebaseConfigProvider);
    if (!config.enabled) return const SyncState();
    final storage = ref.watch(syncStorageProvider);
    final auth = ref.watch(authRepositoryProvider);
    _storage = storage;
    _auth = auth;
    ref.watch(syncAccountOpenerProvider);
    ref.watch(syncTimingProvider);
    final subscription = auth.changes.listen(_onAuthChange);
    _lifecycle = AppLifecycleListener(onResume: poke, onShow: poke);
    ref.onDispose(() {
      subscription.cancel();
      _lifecycle?.dispose();
      _close();
    });
    final saved = storage.readAccountJson('sync') ?? const {};
    final (consent, migrated) = savedConsent(saved);
    final initial = SyncState(
      configured: true,
      consent: consent,
      deviceOn: saved['deviceOn'] == true,
      lastSynced: DateTime.tryParse('${saved['lastSynced']}'),
      kindsNoticeDue: saved['kindsNotice'] == 'due' || (migrated && saved['kindsNotice'] != 'seen'),
    );
    _kindsNoticeSeen = saved['kindsNotice'] == 'seen';
    _startFromAccount = saved['startFromAccount'] == true;
    final status = auth.status;
    if (status is SignedIn) {
      // After build returns: the engine reads [state].
      final opened = Completer<void>();
      _opening = opened.future;
      scheduleMicrotask(() => opened.complete(_open(status.uid).catchError(_report)));
    }
    return initial;
  }

  // ---- lifecycle ----

  Future<void> _open(String uid) async {
    if (_uid == uid) return;
    _close();
    _uid = uid;
    final storage = _storage!;
    // F2: the records on this phone are the owner's. Records made before any sign-in (no owner yet) become the
    // account's that signs in first; another account's records are never synced into this one. Before F2 the owner
    // was the last account opened here (syncUid).
    final owner = storage.readAccount('dataOwner') ?? storage.readAccount('syncUid');
    final foreign = owner != null && owner != uid && storage.records.keys.isNotEmpty;
    if (!foreign) {
      if (storage.readAccount('dataOwner') != uid) await storage.writeAccount('dataOwner', uid);
      // Bases belong to one account: signing in as someone else starts from none. While another account's records
      // are here, their bases stay too, so that account carries on with a proper 3-way merge when it comes back.
      if (storage.readAccount('metaUid') != uid) {
        await clearStore(storage.meta);
        await storage.writeAccount('metaUid', uid);
      }
    }
    if (storage.readAccount('syncUid') != uid) {
      await storage.writeAccount('sync', null);
      await storage.writeAccount('syncEpoch', null);
      state = SyncState(configured: true, notice: state.notice);
    }
    await storage.writeAccount('syncUid', uid);
    _set(state.copyWith(foreignData: foreign));
    final device = await storage.deviceName();
    if (_uid != uid) return; // Signed out or switched while opening.
    final account = _account = ref.read(syncAccountOpenerProvider)(uid, device);
    _engine =
        SyncEngine(
            remote: account.records,
            store: storage.syncStore,
            policy: SyncPolicy.nouri(versions: appRecordVersions),
            consent: state.active ? state.consent : SyncConsent.off,
          )
          // Every persisted slice reloads from the device store as soon as the engine changes a record there, before the
          // run's push, so a save made meanwhile starts from the merged record (review round 1).
          ..onLocalChange = ((_) => ref.invalidate(userRecordsProvider))
          // A run still under way when the account is being deleted sends no further commit (review round 2; the
          // rules also refuse record writes once deleteEverything has switched the account's sync off).
          ..stopped = () => _deleting;
    final timing = ref.read(syncTimingProvider);
    _scheduler = SyncScheduler(
      run: _trackedTick,
      debounce: timing.debounce,
      maxDelay: timing.maxDelay,
      interval: timing.interval,
      retryDelay: timing.retryDelay,
      timerFactory: timing.timerFactory,
      onReport: _onReport,
    )..start();
  }

  void _close() {
    _scheduler?.stop();
    _scheduler = null;
    _engine = null;
    _account = null;
    _uid = null;
  }

  void _onAuthChange(AccountStatus status) {
    if (status is SignedIn) {
      if (status.uid != _uid) _opening = _open(status.uid).catchError(_report);
    } else if (_uid != null && !_leaving) {
      // The session ended by itself (a refresh failed): find out why.
      unawaited(_scheduler?.syncNow());
    }
  }

  /// Resolves once sync is set up for the account that just signed in.
  Future<void> ready() {
    final status = _auth?.status;
    if (status is SignedIn && status.uid != _uid) _opening = _open(status.uid).catchError(_report);
    return _opening ?? Future<void>.value();
  }

  /// A record was saved on this device ([SyncingUserDataRepository]).
  void onLocalWrite(String key) {
    final engine = _engine;
    if (engine == null || !state.active) return;
    unawaited(engine.markDirty(key).catchError((Object e) => debugPrint('Nouri: sync could not mark $key ($e)')));
    _scheduler?.poke();
  }

  /// App opened, focused or resumed.
  void poke() => _scheduler?.poke();

  // ---- one run ----

  Future<SyncReport> _trackedTick() {
    final run = _tick();
    _running = run;
    return run.whenComplete(() {
      if (identical(_running, run)) _running = null;
    });
  }

  /// Waits for the run under way to end (review of A3): an action that changes consent or deletes the account must
  /// not race a run that read the consent before it, or that pushes after the server copy was deleted. Bounded, so a
  /// hung request cannot block the person's action for ever.
  Future<void> _afterRun() async {
    final run = _running;
    if (run == null) return;
    try {
      await run.timeout(const Duration(seconds: 20));
    } on Object {
      // A failed or slow run: the action goes ahead.
    }
  }

  Future<SyncReport> _tick() async {
    final engine = _engine;
    final account = _account;
    final auth = _auth;
    if (engine == null || account == null || auth == null) return const SyncReport(SyncOutcome.signedOut);
    final uid = _uid;
    if (state.active) _set(state.copyWith(phase: SyncPhase.syncing));
    // The account check (accounts:lookup) is there so a run never pushes into an account deleted elsewhere whose id
    // token is still valid. While this phone's sync is off nothing is pushed, so the run skips it (review of A3: one
    // request per run for nothing) and asks only when reading the consent fails for want of a session. A session that
    // already ended is asked about at once, as before, with no request to Firestore.
    final checkFirst = state.deviceOn || auth.status is! SignedIn;
    if (checkFirst) {
      final checked = await _check(auth);
      if (checked != null) return checked;
      if (_uid != uid) return const SyncReport(SyncOutcome.signedOut);
    }

    final SyncConsent consent;
    try {
      consent = await account.readConsent();
    } on Object catch (e) {
      if (!checkFirst && _sessionProblem(e)) {
        final checked = await _check(auth);
        if (checked != null) return checked;
      }
      final offline = e is FirestoreException && e.kind == FirestoreErrorKind.network;
      _set(
        state.copyWith(
          phase: !state.active ? SyncPhase.off : (offline ? SyncPhase.offline : SyncPhase.error),
          problem: offline ? null : '$e',
        ),
      );
      return SyncReport(offline ? SyncOutcome.offline : SyncOutcome.failed, error: e);
    }
    if (_deleting || _uid != uid) return const SyncReport(SyncOutcome.signedOut);
    final wasActive = state.active;
    var next = state.copyWith(consent: consent, consentKnown: true, kindsNoticeDue: _kindsDue(account));
    if (!consent.everyday && account.deleting) {
      // The account is being deleted (on this phone or another), or a deletion stopped half-way. Not "switched off
      // elsewhere": the bases stay, so when the account is gone this phone can still tell its synced copy and remove
      // it (0003 part 6), and if the deletion is undone the next run carries on (review round 4). Sync pauses.
      engine.consent = SyncConsent.off;
      if (wasActive) next = next.copyWith(notice: AccountNotice.deletionUnfinished);
      _set(next.copyWith(phase: SyncPhase.off, clearProblem: true));
      return const SyncReport(SyncOutcome.ok);
    }
    if (!consent.everyday) {
      engine.consent = SyncConsent.off;
      if (wasActive) {
        // Switched off on another device: the server copy is gone; this phone keeps its own.
        next = next.copyWith(deviceOn: false, notice: AccountNotice.syncOffElsewhere);
      }
      // With the account's sync off the server holds none of its records, so this phone's bases (when they are this
      // account's, not another account's on a shared phone) describe nothing: forgotten, so switching sync on again
      // pushes everything back (review round 1: the account stayed empty while this phone said "in sync").
      if (!state.foreignData && !engine.neverSynced) await engine.forgetBases();
      _set(next.copyWith(phase: SyncPhase.off, clearProblem: true));
      await _save();
      // Keeps the schedule (an ok outcome), so a deletion of the account elsewhere is still noticed.
      return const SyncReport(SyncOutcome.ok);
    }
    if (!next.deviceOn || next.foreignData) {
      engine.consent = SyncConsent.off;
      _set(next.copyWith(phase: SyncPhase.off));
      await _save();
      return const SyncReport(SyncOutcome.ok);
    }
    engine.consent = consent;
    // Switched off and on again elsewhere since this phone's bases were made (a new consent time): the server copy
    // they describe was deleted, so they are detached and the run writes back what only this phone still holds
    // (review round 2: a phone that slept through the off/on never re-uploaded its unchanged records).
    final epoch = account.consentEpoch;
    final storage = _storage!;
    final knownEpoch = storage.readAccount('syncEpoch');
    if (epoch != null && epoch != knownEpoch) {
      if (knownEpoch != null && !engine.neverSynced) await engine.detachBases();
      await storage.writeAccount('syncEpoch', epoch);
    }
    _set(next.copyWith(phase: SyncPhase.syncing));
    // "Use my account's data" (F2) holds until a first sync gets through: a run after an offline turnOn keeps it.
    final fromAccount = _startFromAccount && engine.neverSynced;
    final report = fromAccount ? await engine.syncPreferringRemote(consent) : await engine.sync();
    if (_uid != uid) return report;
    if (_startFromAccount && report.outcome == SyncOutcome.ok) {
      _startFromAccount = false;
      await _save();
    }
    if (report.outcome == SyncOutcome.signedOut || report.outcome == SyncOutcome.accountGone) {
      // A request failed for want of a session: ask the server why.
      final checked = await _check(auth);
      if (checked != null) return checked;
      // The account is fine (a token that expired in flight, a session swapped by re-authentication, clock skew): a
      // failure to retry, not an end. Reporting signedOut would stop the scheduler for good and leave the status at
      // "Syncing…" (review round 1).
      final retry = SyncReport(SyncOutcome.failed, error: report.error ?? 'request refused for want of a session');
      _afterEngine(retry);
      return retry;
    }
    _afterEngine(report);
    return report;
  }

  /// Whether [error] (from a request) means the session ended: the token refresh failed (account deleted, session
  /// revoked), there is no session, or the server refused the token.
  static bool _sessionProblem(Object error) =>
      error is AuthException ||
      error is StateError ||
      (error is FirestoreException && error.kind == FirestoreErrorKind.unauthenticated);

  /// Asks Firebase Auth about the account. Null when it is fine; otherwise handles what it found and returns the
  /// run's report.
  Future<SyncReport?> _check(AuthRepository auth) async {
    switch (await auth.check()) {
      case AccountCheck.ok:
        return null;
      case AccountCheck.gone:
        await _accountGone();
        return const SyncReport(SyncOutcome.accountGone);
      case AccountCheck.signedOut:
        await _sessionEnded();
        return const SyncReport(SyncOutcome.signedOut);
      case AccountCheck.offline:
        _set(state.copyWith(phase: state.active ? SyncPhase.offline : SyncPhase.off));
        return const SyncReport(SyncOutcome.offline);
      case AccountCheck.failed:
        _set(state.copyWith(phase: state.active ? SyncPhase.error : SyncPhase.off, problem: 'sign-in check failed'));
        return const SyncReport(SyncOutcome.failed);
    }
  }

  void _afterEngine(SyncReport report) {
    if (report.changedLocally.isNotEmpty) {
      // Every persisted slice reloads from the device store, so its next save starts from the merged record.
      ref.invalidate(userRecordsProvider);
    }
    switch (report.outcome) {
      case SyncOutcome.ok || SyncOutcome.conflictsLeft:
        _set(
          state.copyWith(
            phase: report.outcome == SyncOutcome.ok ? SyncPhase.idle : SyncPhase.error,
            lastSynced: report.outcome == SyncOutcome.ok ? DateTime.now() : null,
            problem: report.outcome == SyncOutcome.ok ? null : 'changes from two devices still conflict',
            clearProblem: report.outcome == SyncOutcome.ok,
          ),
        );
      case SyncOutcome.offline:
        _set(state.copyWith(phase: SyncPhase.offline));
      case SyncOutcome.disabled:
        _set(state.copyWith(phase: SyncPhase.off));
      case SyncOutcome.signedOut || SyncOutcome.accountGone:
        // Handled by [_tick]'s check; from an action, the next run finds it.
        break;
      case SyncOutcome.failed:
        _set(state.copyWith(phase: SyncPhase.error, problem: '${report.error}'));
    }
    unawaited(_save());
  }

  /// A run that threw (the scheduler reports it as failed) must not leave the status at "Syncing…".
  void _onReport(SyncReport report) {
    if (report.outcome == SyncOutcome.failed && state.phase == SyncPhase.syncing) {
      _set(state.copyWith(phase: SyncPhase.error, problem: '${report.error}'));
    }
  }

  void _set(SyncState next) {
    if (next != state) state = next;
  }

  Future<void> _save() async {
    final storage = _storage;
    if (storage == null) return;
    await storage.writeAccount(
      'sync',
      jsonEncode({
        'deviceOn': state.deviceOn,
        'everyday': state.consent.everyday,
        // S5.5: the kinds, by name. The single 'health' flag of before S5 is read once (savedConsent) and not written.
        'kinds': HealthKind.names(state.consent.kinds),
        if (state.kindsNoticeDue) 'kindsNotice': 'due' else if (_kindsNoticeSeen) 'kindsNotice': 'seen',
        'lastSynced': ?state.lastSynced?.toIso8601String(),
        if (_startFromAccount) 'startFromAccount': true,
      }),
    );
  }

  // ---- account gone, session ended ----

  Future<void> _accountGone() async {
    final engine = _engine;
    _leaving = true;
    try {
      _scheduler?.stop();
      // The bases here are another account's while its records are on this phone (F2): they are not this account's
      // synced copy, so nothing is removed for this one.
      if (engine != null && !state.foreignData) {
        final report = await engine.forgetSyncedData();
        if (report.changedLocally.isNotEmpty) ref.invalidate(userRecordsProvider);
      }
      await _auth?.signOut();
      await _forgetAccount();
      _close();
      state = const SyncState(configured: true, notice: AccountNotice.accountGone);
      // Said wherever the person is: removing the synced profile sends them back to setup.
      ref.read(toastProvider.notifier).show(accountGoneToast, bottom: ToastOffset.page, duration: noticeToastDuration);
    } finally {
      _leaving = false;
    }
  }

  Future<void> _sessionEnded() async {
    _leaving = true;
    try {
      await _auth?.signOut();
      _close();
      // The bases stay (metaUid): signing in again as the same person carries on with a proper 3-way merge.
      state = state.copyWith(phase: SyncPhase.off, notice: AccountNotice.sessionEnded);
      ref.read(toastProvider.notifier).show(sessionEndedToast, duration: noticeToastDuration);
    } finally {
      _leaving = false;
    }
  }

  /// Forgets the signed-in account on this phone. While another account's records are here (F2), their bases and
  /// owner stay, unless [recordsGone]. Otherwise the records left here stay the gone account's (a deletion elsewhere:
  /// someone else signing in next must not get them) unless [recordsGone] or [releaseOwner] (the person deleted the
  /// account on this phone and kept the data: it is this phone's again, as before any sign-in).
  Future<void> _forgetAccount({bool recordsGone = false, bool releaseOwner = false}) async {
    final storage = _storage!;
    final keepOthers = state.foreignData && !recordsGone;
    if (!keepOthers) await clearStore(storage.meta);
    _startFromAccount = false;
    // Nothing of the account is left here: not even the name of its household (review round 2).
    if (!keepOthers) await ref.read(lastHouseholdProvider.notifier).set(null);
    for (final name in [
      'sync',
      'syncUid',
      'syncEpoch',
      if (!keepOthers) 'metaUid',
      if (!keepOthers && (recordsGone || releaseOwner)) 'dataOwner',
    ]) {
      await storage.writeAccount(name, null);
    }
  }

  // ---- what the person does ----

  /// The account's consent, read from the server (to pre-set the switches on a new device). Null when offline.
  Future<SyncConsent?> fetchConsent() async {
    final account = _account;
    if (account == null) return null;
    try {
      final consent = await account.readConsent();
      _set(state.copyWith(consent: consent, consentKnown: true, kindsNoticeDue: _kindsDue(account)));
      return consent;
    } on Object {
      return null;
    }
  }

  /// Switches sync on for this phone with [consent] (stored for the account), then syncs.
  ///
  /// F2: refused while another account's records are on this phone ([SyncState.foreignData]). A phone that has never
  /// synced with the account and holds answers that differ from the account's gets [SyncActionResult.needsChoice]
  /// (nothing changed) unless [start] says whose answers to keep: the merge rule lets this phone's side win conflicting
  /// fields when there is no common base, which is right only when the person says so. With [removeForeignData] (the
  /// person chose "Remove this phone's data"), the other account's records go once the consent is stored, and the
  /// account's data comes in their place.
  Future<SyncActionResult> turnOn(SyncConsent consent, {FirstSyncChoice? start, bool removeForeignData = false}) async {
    final account = _account;
    final engine = _engine;
    if (account == null || engine == null || !consent.everyday) return SyncActionResult.failed;
    if (state.foreignData && !removeForeignData) return SyncActionResult.failed;
    await _afterRun();
    final wanted = SyncConsent(everyday: true, health: consent.health);
    final before = state.consentKnown ? state.consent.kinds : const <HealthKind>{};
    if (start == null && !state.foreignData && engine.neverSynced && _storage!.records.keys.isNotEmpty) {
      final check = await engine.firstSyncDifferences(wanted);
      if (check.outcome != SyncOutcome.ok) return _outcomeFailure(check.outcome);
      if (check.conflicts.isNotEmpty) return SyncActionResult.needsChoice;
    }
    try {
      if (!state.consentKnown || state.consent != wanted) await account.writeConsent(wanted);
    } on Object catch (e) {
      return _actionFailure(e);
    }
    if (state.foreignData) await this.removeForeignData();
    // Switching a kind off here (the account had it on) also removes that kind from the server.
    final withdrawn = before.difference(wanted.kinds);
    _startFromAccount = start == FirstSyncChoice.account && engine.neverSynced;
    _set(state.copyWith(consent: wanted, consentKnown: true, deviceOn: true, clearNotice: true));
    engine.consent = wanted;
    await _save();
    // The account's records come first, before anything of this phone's is pushed (withdrawing health pushes too).
    if (_startFromAccount) await syncNow();
    if (withdrawn.isNotEmpty) _afterEngine(await engine.withdrawHealthConsent(withdrawn));
    _scheduler?.start();
    await syncNow();
    return SyncActionResult.done;
  }

  /// Sync off on this phone only (S5.3 "Set up this phone instead"): the account's consent and its server copy are
  /// not touched (unlike [turnOff]), and a pending "account first" sync is dropped, so nothing of the account later
  /// replaces what the person sets up here (S5 review: a restore that failed after its consent write left sync on,
  /// and the next scheduled run overwrote this phone's new answers). The scheduler keeps running: with sync off here
  /// a run only reads the consent, so a deletion of the account elsewhere is still noticed.
  Future<void> stopHere() async {
    if (!state.deviceOn && !_startFromAccount) return;
    await _afterRun();
    _startFromAccount = false;
    _engine?.consent = SyncConsent.off;
    _set(state.copyWith(deviceOn: false, phase: SyncPhase.off, clearProblem: true));
    await _save();
  }

  /// The health kinds that sync, with everyday sync on (S5.5). Kinds switched off are removed from the account (their
  /// records deleted, their fields stripped from the others); every device keeps its own. The account's consent is
  /// written first, so other devices stop pushing those kinds before they are removed (the rules refuse them then).
  Future<SyncActionResult> setHealthKinds(Set<HealthKind> kinds) async {
    final account = _account;
    final engine = _engine;
    if (account == null || engine == null || !state.active) return SyncActionResult.failed;
    await _afterRun();
    final wanted = SyncConsent(everyday: true, health: kinds);
    final removed = state.consent.kinds.difference(kinds);
    try {
      await account.writeConsent(wanted);
    } on Object catch (e) {
      return _actionFailure(e);
    }
    // Looking at the kinds and choosing is what the migration notice asked for.
    _kindsNoticeSeen = _kindsNoticeSeen || state.kindsNoticeDue;
    _set(state.copyWith(consent: wanted, kindsNoticeDue: false));
    await _save();
    if (removed.isEmpty) {
      engine.consent = wanted;
      await syncNow();
      return SyncActionResult.done;
    }
    engine.consent = SyncConsent(everyday: true, health: {...kinds, ...removed});
    final report = await engine.withdrawHealthConsent(removed);
    _afterEngine(report);
    return report.outcome == SyncOutcome.ok ? SyncActionResult.done : _outcomeFailure(report.outcome);
  }

  /// One health kind on or off ([setHealthKinds]).
  Future<SyncActionResult> setHealthKind(HealthKind kind, bool on) =>
      setHealthKinds({...state.consent.kinds.where((k) => k != kind), if (on) kind});

  /// Switches sync off for the account: the server copy is deleted, every device keeps its own.
  Future<SyncActionResult> turnOff() async {
    final account = _account;
    final engine = _engine;
    if (account == null || engine == null) return SyncActionResult.failed;
    await _afterRun();
    try {
      await account.writeConsent(SyncConsent.off);
    } on Object catch (e) {
      return _actionFailure(e);
    }
    _set(state.copyWith(consent: SyncConsent.off, deviceOn: false, phase: SyncPhase.off, clearProblem: true));
    await _save();
    final report = await engine.withdrawConsent();
    return report.outcome == SyncOutcome.ok ? SyncActionResult.done : _outcomeFailure(report.outcome);
  }

  /// "Sync now", and before an export (so the file covers every device). When a run is already under way, waits for
  /// it and runs again, so the caller gets a report of a run that started after it asked (the scheduler alone answers
  /// null then; review of A3: the export said "couldn't reach your account" while a run was merely under way).
  Future<SyncReport?> syncNow() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final scheduler = _scheduler;
      if (scheduler == null) return null;
      final report = await scheduler.syncNow();
      if (report != null) return report;
      await _afterRun();
    }
    return null;
  }

  /// "Delete all my data" while syncing (0003 part 6): tombstones on the server, so every device wipes its copy on
  /// its next sync, and everything on this phone is deleted.
  Future<SyncActionResult> deleteEverywhere() async {
    final engine = _engine;
    if (engine == null) return SyncActionResult.failed;
    final report = await engine.deleteEverywhere();
    if (report.outcome != SyncOutcome.ok) return _outcomeFailure(report.outcome);
    // Device-only records too: "delete all" means all.
    await _storage!.records.deleteAll();
    ref.invalidate(userRecordsProvider);
    return SyncActionResult.done;
  }

  /// "Delete all my data" on this phone only (signed in without sync, or signed out). The bases go too. Signed out,
  /// sync is off for this phone afterwards: signing in again asks before anything syncs (review round 1).
  Future<void> forgetBases() async {
    final storage = _storage;
    if (storage == null) return;
    await clearStore(storage.meta);
    if (_uid == null && state.deviceOn) {
      _set(state.copyWith(deviceOn: false, phase: SyncPhase.off));
      await _save();
    }
    // Nothing of anyone's is left here: the phone is the signed-in account's again (F2).
    final uid = _uid;
    await storage.writeAccount('dataOwner', uid);
    await storage.writeAccount('metaUid', uid);
    _set(state.copyWith(foreignData: false));
  }

  /// "Remove this phone's data" (F2, a shared phone): everything Nouri keeps on this phone, which belongs to another
  /// account, is deleted (that account's synced copy is not touched); the phone is the signed-in account's from here.
  Future<void> removeForeignData() async {
    final storage = _storage;
    final uid = _uid;
    if (storage == null || uid == null) return;
    await _afterRun();
    await storage.records.deleteAll();
    await clearStore(storage.meta);
    await storage.writeAccount('metaUid', uid);
    await storage.writeAccount('dataOwner', uid);
    _set(state.copyWith(foreignData: false));
    ref.invalidate(userRecordsProvider);
  }

  /// Signs out. With [removeData], everything Nouri keeps on this phone is deleted too (what was synced stays in
  /// the account); otherwise this phone keeps it all, no longer synced.
  Future<void> signOut({required bool removeData}) async {
    _leaving = true;
    try {
      if (state.active) {
        // Last changes out first, when there is a connection.
        await syncNow().timeout(const Duration(seconds: 10), onTimeout: () => null);
      }
      _close();
      await _auth?.signOut();
      final storage = _storage!;
      if (removeData) {
        await storage.records.deleteAll();
        await _forgetAccount(recordsGone: true);
        ref.invalidate(userRecordsProvider);
      }
      state = SyncState(
        configured: true,
        consent: removeData ? SyncConsent.off : state.consent,
        deviceOn: !removeData && state.deviceOn,
        lastSynced: removeData ? null : state.lastSynced,
      );
    } finally {
      _leaving = false;
    }
  }

  /// Deletes the account everywhere (0003 part 6; phase 5 spec, "Account deletion"), after the person confirmed it
  /// is them ([AuthRepository.reauthenticate]): every server document of theirs, then the sign-in account. Other
  /// devices learn of it on their next sync and remove the synced copy. This phone keeps its data unless
  /// [removeLocal].
  /// The last [deleteAccount] went ahead without reaching Nouri's reminder server (review round 4).
  bool reminderServerMissed = false;

  Future<SignInResult> deleteAccount({required bool removeLocal}) async {
    final account = _account;
    final auth = _auth;
    if (account == null || auth == null) return SignInResult.failed;
    _leaving = true;
    _deleting = true;
    try {
      _scheduler?.stop();
      // A run under way pushes nothing more (_deleting, checked by the engine before every commit) and is normally
      // over before the server copy is deleted. A run slower than the wait cannot write records back either:
      // deleteEverything switches the account's sync off first, and the rules then refuse record writes (review
      // round 2).
      await _afterRun();
      reminderServerMissed = false;
      final push = ref.read(pushBeforeDeleteProvider);
      try {
        // The push Worker's copy first (F4: docs/design/push-worker.md section 5), while the id token still works.
        // Best effort (review round 4): a Worker that cannot be reached or fails must not keep the account and its
        // synced health data on the server for good. What the Worker holds then goes by its own retention (no
        // authenticated call for 60 days deletes the person, push-worker.md section 5), every device drops its
        // browser subscription when it learns the account is gone, and the person is told.
        await account.deleteEverything(
          beforeDelete: push == null
              ? null
              : () async {
                  try {
                    await push();
                  } on PushException {
                    reminderServerMissed = true;
                  }
                },
        );
      } on Object catch (e) {
        _deleting = false;
        _scheduler?.start();
        return _actionFailure(e) == SyncActionResult.offline ? SignInResult.offline : SignInResult.failed;
      }
      final result = await auth.deleteAccount();
      if (result != SignInResult.done) {
        _deleting = false;
        // The server data is gone but the sign-in is not: sync is off for the account now (no account document).
        _set(state.copyWith(consent: SyncConsent.off, deviceOn: false, phase: SyncPhase.off));
        await _save();
        _scheduler?.start();
        return result;
      }
      // Another account's records on this phone are not this account's to delete (F2); the sheet does not offer it.
      final deleteLocal = removeLocal && !state.foreignData;
      await _forgetAccount(recordsGone: deleteLocal, releaseOwner: true);
      _close();
      if (deleteLocal) await _storage!.records.deleteAll();
      ref.invalidate(userRecordsProvider);
      state = const SyncState(configured: true, notice: AccountNotice.accountDeleted);
      return SignInResult.done;
    } finally {
      _leaving = false;
      _deleting = false;
    }
  }

  /// A person under 16 signed in during setup (S5.3 case j, design review R7): the signed-in account is deleted, with
  /// everything on this phone, when it was created in this session ([AuthRepository.createdInThisSession]) and Nouri
  /// holds nothing for it on the server (no account document: sync never on, no household). A person under 16 may not
  /// use Nouri at all, and the sign-in is all that is left of them. An account made earlier (perhaps someone else's,
  /// or used on another device) or one that holds data is not touched. The sign-in is seconds old, so no
  /// re-authentication is asked; when the deletion fails all the same (offline), the account is kept and the caller
  /// signs out.
  Future<EmptyAccountOutcome> deleteIfEmpty() async {
    await ready();
    final account = _account;
    if (account == null) return EmptyAccountOutcome.kept;
    try {
      await account.readConsent();
    } on Object {
      return EmptyAccountOutcome.kept;
    }
    if (account.found) return EmptyAccountOutcome.holdsData;
    if (!(_auth?.createdInThisSession ?? false)) return EmptyAccountOutcome.kept;
    return await deleteAccount(removeLocal: true) == SignInResult.done
        ? EmptyAccountOutcome.deleted
        : EmptyAccountOutcome.kept;
  }

  void _report(Object e) => debugPrint('Nouri: sync could not start ($e)');

  void dismissNotice() => _set(state.copyWith(clearNotice: true));

  /// The person saw the kinds after the migration notice (S5.2 "Check", or "Got it"): it does not show again on this
  /// phone.
  Future<void> dismissKindsNotice() async {
    _kindsNoticeSeen = true;
    _set(state.copyWith(kindsNoticeDue: false));
    await _save();
  }

  /// The migration notice has been seen on this phone (stored with the sync state).
  bool _kindsNoticeSeen = false;

  /// Whether the notice is due after reading [account]'s consent: the account still holds only the single switch
  /// (mapped to every kind), or it was already due, and this phone has not shown it yet.
  bool _kindsDue(SyncAccount account) => !_kindsNoticeSeen && (state.kindsNoticeDue || account.healthFromSingleSwitch);

  SyncActionResult _actionFailure(Object e) {
    final offline =
        (e is FirestoreException && e.kind == FirestoreErrorKind.network) ||
        (e is AuthException && e.kind == AuthErrorKind.network) ||
        (e is PushException && e.kind == PushErrorKind.network);
    return offline ? SyncActionResult.offline : SyncActionResult.failed;
  }

  SyncActionResult _outcomeFailure(SyncOutcome outcome) =>
      outcome == SyncOutcome.offline ? SyncActionResult.offline : SyncActionResult.failed;
}

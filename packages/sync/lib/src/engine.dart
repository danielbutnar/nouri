/// The sync engine (phase 5 spec, "Sync (conflict rules)").
///
/// A sync pulls what changed on the server since the last pull and merges it into this device's records (3-way,
/// [merge3]), then pushes every record that differs from its base in one batched commit, each write with a
/// precondition on the base's `updateTime` (or "must not exist" for a new record). When a precondition fails the
/// conflicting records are fetched, merged and pushed again, at most [SyncEngine.maxAttempts] times.
///
/// Spark's free tier allows 20,000 writes a day, so the engine never writes unchanged data: a record is pushed only
/// when what would be pushed differs from its base, and an idle sync writes nothing.
library;

import 'dart:async';
import 'dart:convert';

import 'auth.dart';
import 'firestore.dart';
import 'merge.dart';
import 'policy.dart';
import 'remote.dart';
import 'store.dart';

enum SyncOutcome {
  /// Everything is in sync.
  ok,

  /// Sync consent is off; nothing was read or written.
  disabled,

  /// No connection or the server is unavailable; try again later.
  offline,

  /// The session no longer works (signed out, refresh token revoked or expired). Sign in again. In the Auth emulator
  /// an account deleted elsewhere also lands here (docs/phases/phase-5-sync.md, A1 facts).
  signedOut,

  /// The account was deleted or disabled (from another device). The app tells the person and calls
  /// [SyncEngine.forgetSyncedData].
  accountGone,

  /// Some records still conflicted after [SyncEngine.maxAttempts] rounds; they stay dirty for the next sync.
  conflictsLeft,

  /// Anything else (e.g. the rules refused a write); [SyncReport.error] says what.
  failed,
}

/// What one engine operation did.
class SyncReport {
  final SyncOutcome outcome;

  /// Server documents written (each counts against Spark's daily write quota).
  final int writes;

  /// Server documents read (a query that returns nothing still costs one read).
  final int reads;

  /// Keys whose local record changed because of the server (merged, replaced or wiped).
  final List<String> changedLocally;

  /// Keys pushed.
  final List<String> pushed;

  /// Keys still conflicting ([SyncOutcome.conflictsLeft]).
  final List<String> conflicts;

  /// Keys the server holds in a format newer than this app knows; both copies are left alone.
  final List<String> newerRemote;

  /// Keys not pushed because the record is larger than the server accepts.
  final List<String> tooLarge;
  final Object? error;

  const SyncReport(
    this.outcome, {
    this.writes = 0,
    this.reads = 0,
    this.changedLocally = const [],
    this.pushed = const [],
    this.conflicts = const [],
    this.newerRemote = const [],
    this.tooLarge = const [],
    this.error,
  });

  @override
  String toString() =>
      'SyncReport(${outcome.name}, writes: $writes, reads: $reads, changed: $changedLocally, pushed: $pushed'
      '${conflicts.isEmpty ? '' : ', conflicts: $conflicts'}${newerRemote.isEmpty ? '' : ', newer: $newerRemote'}'
      '${error == null ? '' : ', error: $error'})';
}

class _Run {
  int writes = 0;
  int reads = 0;
  final changed = <String>{};
  final pushed = <String>{};
  final newer = <String>{};
  final tooLarge = <String>{};

  SyncReport report(SyncOutcome outcome, {List<String> conflicts = const [], Object? error}) => SyncReport(
    outcome,
    writes: writes,
    reads: reads,
    changedLocally: changed.toList(),
    pushed: pushed.toList(),
    conflicts: conflicts,
    newerRemote: newer.toList(),
    tooLarge: tooLarge.toList(),
    error: error,
  );
}

/// A record as the app stores it on the device.
class _Local {
  final int version;
  final String savedAt;
  final Map<String, Object?> data;
  const _Local(this.version, this.savedAt, this.data);
}

class SyncEngine {
  final SyncRemote remote;
  final SyncStore store;
  final SyncPolicy policy;

  /// The person's current choices. The app sets it when the switches change; withdrawing goes through
  /// [withdrawConsent] or [withdrawHealthConsent], which also clean the server.
  SyncConsent consent;

  /// Push rounds before giving up on conflicts (each round after the first follows a conflict).
  final int maxAttempts;

  /// How far before the last pull a pull looks again. A write's `serverUpdatedAt` is its request time, which can be
  /// a little before its commit becomes visible; looking back a little catches such a write. Records already in
  /// sync cost a read and nothing else.
  final Duration pullOverlap;

  /// The largest record `data` the server accepts (firebase/firestore.rules).
  static const maxDataLength = 900000;

  SyncEngine({
    required this.remote,
    required this.store,
    required this.policy,
    this.consent = SyncConsent.off,
    this.maxAttempts = 3,
    this.pullOverlap = const Duration(seconds: 30),
  }) : assert(maxAttempts >= 1);

  /// Called as soon as this engine changes or removes a record on the device, in the same synchronous step as the
  /// store write begins and before any later network wait, so the app can reload its in-memory copy right away. A
  /// save from a stale in-memory copy during the rest of the run would otherwise overwrite the merged record while the
  /// metadata already holds the server's base, and the next push would undo the other device's change (review
  /// round 1).
  void Function(String key)? onLocalChange;

  /// When it answers true, a sync run sends no further commit and ends as [SyncOutcome.disabled]. The app sets it for
  /// account deletion, so a run already under way cannot write records back under an account that is being deleted
  /// (review round 2). The rules refuse such writes too once the account's sync is off.
  bool Function()? stopped;

  bool get _stopped => stopped?.call() ?? false;

  /// Writes [text] as [key]'s record on the device (null removes it), notes it in [run] and tells [onLocalChange].
  Future<void> _writeLocal(_Run run, String key, String? text) {
    run.changed.add(key);
    final done = text == null ? store.deleteRecord(key) : store.writeRecord(key, text);
    onLocalChange?.call(key);
    return done;
  }

  Future<void> _queue = Future.value();

  /// Runs [op] after every earlier operation: one engine never runs two at once.
  Future<SyncReport> _serial(Future<SyncReport> Function(_Run run) op) {
    final result = _queue.then((_) => _guard(op));
    // An operation that throws must not stop every later one (a failed future would skip their bodies).
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<SyncReport> _guard(Future<SyncReport> Function(_Run run) op) async {
    final run = _Run();
    try {
      return await op(run);
    } on AuthException catch (e) {
      return run.report(switch (e.kind) {
        AuthErrorKind.accountGone => SyncOutcome.accountGone,
        AuthErrorKind.network => SyncOutcome.offline,
        AuthErrorKind.sessionExpired => SyncOutcome.signedOut,
        _ => SyncOutcome.failed,
      }, error: e);
    } on FirestoreException catch (e) {
      return run.report(switch (e.kind) {
        FirestoreErrorKind.network => SyncOutcome.offline,
        FirestoreErrorKind.unauthenticated => SyncOutcome.signedOut,
        _ => SyncOutcome.failed,
      }, error: e);
    } on StateError catch (e) {
      // AuthClient: not signed in, or the session changed during the call.
      return run.report(SyncOutcome.signedOut, error: e);
    } on SyncConflict catch (e) {
      // A conditional write outside the push loop (withdrawHealthConsent) lost a race: the next sync redoes it.
      return run.report(SyncOutcome.conflictsLeft, error: e);
    } on Exception catch (e) {
      // Anything else a remote may throw (a malformed answer, a timeout): reported, never thrown at the scheduler.
      return run.report(SyncOutcome.failed, error: e);
    }
  }

  /// Notes that the app saved [key] on this device. Advisory (see [SyncMeta.dirty]); the scheduler uses it to know
  /// a push is due.
  Future<void> markDirty(String key) async {
    if (key.isEmpty) return;
    await store.writeMeta(key, (store.readMeta(key) ?? SyncMeta.empty).copyWith(dirty: true));
  }

  /// Keys a push would write now under [consent].
  List<String> get pendingKeys => [for (final w in _pendingWrites(_Run())) w.key];

  /// Pull, merge, push. With sync consent off, does nothing.
  Future<SyncReport> sync() => _serial((run) async {
    if (!consent.everyday || _stopped) return run.report(SyncOutcome.disabled);
    await _pull(run);
    await _retract(run);
    return _push(run);
  });

  /// Whether this device has never synced with the account its store belongs to: no base for any record and no pull
  /// cursor. The 3-way merge needs a common base; without one, a conflicting field takes this device's side, so the
  /// app asks the person first (F2, "First sync") when [firstSyncDifferences] finds any.
  bool get neverSynced => store.lastPull == null && store.metaKeys.every((k) => !(store.readMeta(k)?.hasBase ?? false));

  /// Before a first sync ([neverSynced]) under [consent]: the keys where this device and the account both hold a live
  /// record and what they hold differs (as far as [consent] lets this device compare it), in
  /// [SyncReport.conflicts]. Reads the account's records once; writes nothing anywhere. Errors are reported like any
  /// other operation (offline, signed out, …).
  Future<SyncReport> firstSyncDifferences(SyncConsent consent) => _serial((run) async {
    final docs = await remote.all();
    run.reads += _readCost(docs.length);
    final differing = <String>[];
    for (final d in docs) {
      if (d.deleted || !policy.syncs(d.key, consent)) continue;
      final known = policy.knownVersion(d.key);
      if (known == null || d.version > known) continue;
      final text = store.readRecord(d.key);
      final local = text == null ? null : _parseLocal(text);
      if (local == null) continue;
      final rawRemote = _decodeData(d.data) ?? const <String, Object?>{};
      final mergeConsent = _mergeConsent(consent, rawRemote);
      final l = policy.redact(d.key, local.data, mergeConsent);
      final r = policy.redact(d.key, _withoutMarker(rawRemote), mergeConsent);
      if (local.version != d.version || !jsonEquals(l, r)) differing.add(d.key);
    }
    return run.report(SyncOutcome.ok, conflicts: differing);
  });

  /// A first sync where the account's copy wins (F2: "Use my account's data", for a phone that is new to the
  /// account). For every live record the account holds that this device may sync, the account's record replaces this
  /// device's whole (no field-by-field merge); this device's health fields stay as they are when it may not sync them
  /// (the account's copy has none). Records the account does not hold, or holds only as a tombstone, stay on this
  /// device and are pushed like any first sync. Records newer than this app knows are left alone, as in [sync].
  /// Sets [consent] first. Afterwards the device has bases, so later syncs are ordinary 3-way merges.
  Future<SyncReport> syncPreferringRemote(SyncConsent consent) => _serial((run) async {
    this.consent = consent;
    if (!consent.everyday) return run.report(SyncOutcome.disabled);
    final docs = await remote.all();
    run.reads += _readCost(docs.length);
    DateTime? newest;
    for (final d in docs) {
      final t = d.serverUpdatedAt;
      if (t != null && (newest == null || t.isAfter(newest))) newest = t;
      if (d.deleted || !policy.syncs(d.key, consent)) {
        // A tombstone (or a record this device does not sync) goes through the ordinary path: a record this device
        // never synced survives a tombstone and is pushed over it.
        await _apply(run, d);
        continue;
      }
      final known = policy.knownVersion(d.key)!;
      if (d.version > known) {
        await _apply(run, d);
        continue;
      }
      final text = store.readRecord(d.key);
      final local = text == null ? null : _parseLocal(text);
      if (text != null && local == null) continue; // Unreadable here: leave both copies alone, as _apply does.
      if (local != null && local.version > known) continue;
      final rawRemote = _decodeData(d.data) ?? const <String, Object?>{};
      final mergeConsent = _mergeConsent(consent, rawRemote);
      final result = policy.keepLocalHealth(
        d.key,
        _withoutMarker(rawRemote),
        local?.data ?? const <String, Object?>{},
        mergeConsent,
      );
      if (local == null || local.version != d.version || !jsonEquals(local.data, result)) {
        await _writeLocal(run, d.key, jsonEncode({'version': d.version, 'savedAt': d.savedAt, 'data': result}));
      }
      final pushNeeded = !jsonEquals(policy.payload(d.key, result, consent), rawRemote);
      await store.writeMeta(
        d.key,
        SyncMeta(baseData: d.data, baseUpdateTime: d.updateTime, baseVersion: d.version, dirty: pushNeeded),
      );
    }
    if (newest != null) await store.setLastPull(newest);
    await _retract(run);
    return _push(run);
  });

  /// "Delete all my data" while signed in (0003 part 6): every record on the server becomes a tombstone, so other
  /// devices wipe it on their next pull, and every record on this device is deleted. Works whatever the consent.
  /// This device keeps the tombstones as its bases, so what it saves afterwards syncs again.
  Future<SyncReport> deleteEverywhere() => _serial((run) async {
    final docs = await remote.all();
    run.reads += _readCost(docs.length);
    final writes = [
      for (final d in docs)
        if (!d.deleted)
          RemoteWrite.put(d.key, version: d.version < 1 ? 1 : d.version, savedAt: '', data: '', deleted: true),
    ];
    final results = await _commitAll(run, writes);
    final tombstoned = <String>{};
    for (final (i, w) in writes.indexed) {
      tombstoned.add(w.key);
      await store.writeMeta(
        w.key,
        SyncMeta(baseData: '', baseUpdateTime: results[i].updateTime, baseVersion: w.version, baseDeleted: true),
      );
    }
    for (final d in docs.where((d) => d.deleted)) {
      tombstoned.add(d.key);
      await store.writeMeta(
        d.key,
        SyncMeta(baseData: '', baseUpdateTime: d.updateTime, baseVersion: d.version, baseDeleted: true),
      );
    }
    for (final key in store.metaKeys.toList()) {
      if (!tombstoned.contains(key)) await store.writeMeta(key, null);
    }
    for (final key in store.recordKeys.toList()) {
      await _writeLocal(run, key, null);
    }
    return run.report(SyncOutcome.ok);
  });

  /// Sync consent withdrawn: the server copy is deleted (documents removed, not tombstoned, so other devices keep
  /// their own copies), this device keeps its records and forgets its bases. Consent becomes [SyncConsent.off].
  Future<SyncReport> withdrawConsent() => _serial((run) async {
    consent = SyncConsent.off;
    final docs = await remote.all();
    run.reads += _readCost(docs.length);
    await _commitAll(run, [for (final d in docs) RemoteWrite.remove(d.key)]);
    for (final key in store.metaKeys.toList()) {
      await store.writeMeta(key, null);
    }
    await store.setLastPull(null);
    return run.report(SyncOutcome.ok);
  });

  /// Sync was switched off for the account on another device, which deleted the server copy: this device keeps its
  /// records and forgets its bases and pull cursor, as [withdrawConsent] does on the device that switched it off.
  /// Without this, switching sync on again here would push nothing (every record still equals a base the server no
  /// longer holds) and the account would stay empty (review round 1). Consent becomes [SyncConsent.off].
  Future<SyncReport> forgetBases() => _serial((run) async {
    consent = SyncConsent.off;
    for (final key in store.metaKeys.toList()) {
      await store.writeMeta(key, null);
    }
    await store.setLastPull(null);
    return run.report(SyncOutcome.ok);
  });

  /// The account's sync was switched off and on again on another device since this device's bases were made (the
  /// app sees a new consent time): the server copy they describe was deleted and others may have put records back.
  /// Each base keeps its data but loses its server time, and the pull starts over, so the next sync merges what others
  /// put back against the old base (not "this device wins") and writes back every record only this device still
  /// holds, changed or not (review round 2: a phone that slept through the off/on never re-uploaded its unchanged
  /// records, and the account lost them).
  Future<SyncReport> detachBases() => _serial((run) async {
    for (final key in store.metaKeys.toList()) {
      final meta = store.readMeta(key);
      if (meta == null || !meta.hasBase) continue;
      await store.writeMeta(
        key,
        SyncMeta(
          baseData: meta.baseDeleted ? null : meta.baseData,
          baseVersion: meta.baseVersion,
          dirty: true,
          remoteNewer: meta.remoteNewer,
        ),
      );
    }
    await store.setLastPull(null);
    return run.report(SyncOutcome.ok);
  });

  /// Health kinds withdrawn ([removed]; every kind by default), everyday sync and the other kinds kept (S5.5): the
  /// records of those kinds are removed from the server, and their fields are stripped from the server's copies of the
  /// other records. Every device keeps what it holds. The app writes the account's new consent first, so other devices
  /// stop pushing the kinds before they are removed (the rules refuse them from then on).
  Future<SyncReport> withdrawHealthConsent([Set<HealthKind> removed = HealthKind.all]) => _serial((run) async {
    consent = consent.without(removed);
    final docs = await remote.all();
    run.reads += _readCost(docs.length);
    final writes = <RemoteWrite>[];
    for (final d in docs) {
      if (d.deleted) continue;
      final rule = policy.ruleFor(d.key);
      if (rule.syncClass == SyncClass.health) {
        if (!consent.has(rule.kind!)) writes.add(RemoteWrite.remove(d.key));
      } else if (_hasHealthFieldsBeyond(d, consent)) {
        if (consent.everyday && policy.syncs(d.key, consent) && store.readRecord(d.key) != null) {
          // Merged here (keeping this device's health fields); the push below sends the stripped record.
          await _apply(run, d);
        } else {
          // Not on this device, or everyday sync is off: strip the server copy without touching this device. Its
          // markers name only the kinds it still carries (what it sent before, less those withdrawn), never a kind it
          // did not hold, which another device would read as deleted.
          final raw = _decodeData(d.data)!;
          writes.add(
            RemoteWrite.put(
              d.key,
              version: d.version,
              savedAt: d.savedAt,
              data: jsonEncode(policy.payload(d.key, _withoutMarker(raw), _mergeConsent(consent, raw))),
              ifUpdateTime: d.updateTime,
            ),
          );
        }
      }
    }
    final results = await _commitAll(run, writes);
    for (final (i, w) in writes.indexed) {
      final keepBase = !w.remove && consent.everyday && (store.readMeta(w.key)?.hasBase ?? false);
      await store.writeMeta(
        w.key,
        keepBase ? SyncMeta(baseData: w.data, baseUpdateTime: results[i].updateTime, baseVersion: w.version) : null,
      );
    }
    if (!consent.everyday) return run.report(SyncOutcome.ok);
    return _push(run);
  });

  /// The account is gone (deleted from another device) or the person signed out for good: removes from this device
  /// every record that was synced, and all sync metadata. Consent becomes [SyncConsent.off].
  Future<SyncReport> forgetSyncedData() => _serial((run) async {
    consent = SyncConsent.off;
    for (final key in store.metaKeys.toList()) {
      final meta = store.readMeta(key);
      // Only what was synced: a record saved after a tombstone (tombstone base) never reached the server.
      if (meta != null && meta.hasLiveBase && store.readRecord(key) != null) {
        await _writeLocal(run, key, null);
      }
      await store.writeMeta(key, null);
    }
    await store.setLastPull(null);
    return run.report(SyncOutcome.ok);
  });

  // ---- pull ----

  /// A health record this device synced earlier but may no longer sync (health consent off), or a key that became
  /// device-only: its server copy is removed. Other devices keep their own copies.
  Future<void> _retract(_Run run) async {
    final removes = <RemoteWrite>[];
    for (final key in store.metaKeys) {
      final meta = store.readMeta(key);
      if (meta == null || !meta.hasLiveBase) continue;
      final rule = policy.ruleFor(key);
      final retract =
          rule.syncClass == SyncClass.deviceOnly || (rule.syncClass == SyncClass.health && !consent.has(rule.kind!));
      if (retract) removes.add(RemoteWrite.remove(key));
    }
    if (removes.isEmpty) return;
    await _commitAll(run, removes);
    for (final w in removes) {
      await store.writeMeta(w.key, null);
    }
  }

  Future<void> _pull(_Run run) async {
    final last = store.lastPull;
    final docs = await remote.changedSince(last?.subtract(pullOverlap));
    run.reads += _readCost(docs.length);
    var newest = last;
    DateTime? skipped;
    for (final d in docs) {
      await _apply(run, d);
      final t = d.serverUpdatedAt;
      if (t != null && (newest == null || t.isAfter(newest))) newest = t;
      // A record left out only because its health kind is off here: the cursor stays before it, so it arrives once
      // the kind is on (review of A2: it was never pulled again). With consistent switches the server holds
      // no health records while the switch is off, so this costs nothing in the steady state.
      if (t != null && !d.deleted && !policy.syncs(d.key, consent) && policy.syncs(d.key, _allConsent)) {
        if (skipped == null || t.isBefore(skipped)) skipped = t;
      }
    }
    if (skipped != null) {
      final cap = skipped.subtract(const Duration(microseconds: 1));
      if (newest == null || cap.isBefore(newest)) newest = cap;
    }
    // Records left alone earlier because they were newer than this app: fetch them again once it knows the version.
    for (final key in store.metaKeys.toList()) {
      final meta = store.readMeta(key);
      final known = policy.knownVersion(key);
      if (meta?.remoteNewer == null || known == null || meta!.remoteNewer! > known) continue;
      await store.writeMeta(key, meta.copyWith(clearRemoteNewer: true));
      final d = await remote.get(key);
      run.reads++;
      if (d != null) await _apply(run, d);
    }
    if (newest != last) await store.setLastPull(newest);
  }

  /// Applies one server record to this device: merge, replace, wipe (tombstone) or leave alone (newer version).
  Future<void> _apply(_Run run, RemoteRecord d) async {
    final key = d.key;
    if (!policy.syncs(key, consent)) {
      // "Delete all my data" reaches a record this device synced earlier even if it no longer syncs that key
      // (e.g. health sync switched off since).
      final meta = store.readMeta(key);
      if (d.deleted &&
          meta != null &&
          (meta.hasLiveBase || meta.hasDetachedBase) &&
          meta.baseUpdateTime != d.updateTime) {
        if (store.readRecord(key) != null) {
          await _writeLocal(run, key, null);
        }
        await store.writeMeta(key, null);
      }
      return;
    }
    final known = policy.knownVersion(key)!;
    final meta = store.readMeta(key) ?? SyncMeta.empty;
    if (d.version > known) {
      run.newer.add(key);
      if (meta.remoteNewer != d.version) await store.writeMeta(key, meta.copyWith(remoteNewer: d.version));
      return;
    }
    if (meta.baseUpdateTime == d.updateTime) return;

    final text = store.readRecord(key);
    final local = text == null ? null : _parseLocal(text);
    if (text != null && local == null) return; // Unreadable here: leave both copies alone.
    if (local != null && local.version > known) return;

    if (d.deleted) {
      // A tombstone wipes what this device had synced before. A record this device never synced (no base) was not
      // covered by the delete and survives; it is pushed over the tombstone. A detached base (sync switched off and on
      // elsewhere since, [detachBases]) was synced too: every tombstone on the server now was written after it, so the
      // delete covers it (review round 3: a phone that slept through an off/on and a "Delete all my data" pushed
      // every record back over the tombstones).
      final wipe = local != null && (meta.hasLiveBase || meta.hasDetachedBase);
      if (wipe) {
        await _writeLocal(run, key, null);
      }
      await store.writeMeta(
        key,
        SyncMeta(
          baseData: '',
          baseUpdateTime: d.updateTime,
          baseVersion: d.version,
          baseDeleted: true,
          dirty: local != null && !wipe,
        ),
      );
      return;
    }

    if (local == null && _deletedHere(meta)) {
      // Deleted on this device after it was synced (review round 3): the delete stands. The server's newer copy
      // becomes the base, so the push sends a tombstone over exactly that copy, and the record is not brought back.
      await store.writeMeta(
        key,
        SyncMeta(baseData: d.data, baseUpdateTime: d.updateTime, baseVersion: d.version, dirty: true),
      );
      return;
    }

    final rawRemote = _decodeData(d.data) ?? const <String, Object?>{};
    final remoteData = _withoutMarker(rawRemote);
    // The remote's health fields of a kind count only when this device syncs that kind and the remote sent it (a
    // device without that kind pushed a marked record); otherwise this device's own fields of the kind stay as they are.
    final mergeConsent = _mergeConsent(consent, rawRemote);
    final Map<String, Object?> result;
    final int version;
    String savedAt = d.savedAt;
    if (local == null) {
      // Without health consent, another device's health fields are not taken onto this one (review of A2).
      result = policy.keepLocalHealth(key, remoteData, const {}, mergeConsent);
      version = d.version;
    } else if (local.version != d.version) {
      // Different formats cannot be merged field by field: the newer format wins whole.
      if (local.version > d.version) {
        result = local.data;
        version = local.version;
        savedAt = local.savedAt;
      } else {
        result = policy.keepLocalHealth(key, remoteData, local.data, mergeConsent);
        version = d.version;
      }
    } else if (_otherDay(key, local.data, remoteData) case final localLater?) {
      // Two different days of a one-day record: the later day wins whole, the earlier one is dropped (as the app
      // drops an old day), never merged field by field into the other day (review round 1).
      if (localLater) {
        result = local.data;
        savedAt = local.savedAt;
      } else {
        result = policy.keepLocalHealth(key, remoteData, local.data, mergeConsent);
      }
      version = d.version;
    } else {
      // The server holds exactly what this device last sent but never heard back about: its own write, so the
      // server copy is the common base (review round 4: a lost answer counted the water added twice).
      final ownWrite = meta.pendingData != null && meta.pendingData == d.data;
      final baseData = ownWrite
          ? _decodeData(d.data)
          : (meta.hasLiveBase || meta.hasDetachedBase) && meta.baseVersion == d.version
          ? _decodeData(meta.baseData ?? '')
          : null;
      final b = baseData == null ? absent : policy.redact(key, _withoutMarker(baseData), mergeConsent);
      final l = policy.redact(key, local.data, mergeConsent);
      final r = policy.redact(key, remoteData, mergeConsent);
      final merged = merge3(b, l, r, policy.ruleFor(key).merge);
      result = policy.keepLocalHealth(
        key,
        merged is Map<String, Object?> ? merged : const <String, Object?>{},
        local.data,
        mergeConsent,
      );
      version = d.version;
      if (!jsonEquals(policy.redact(key, result, mergeConsent), r)) savedAt = local.savedAt;
    }

    if (local == null || local.version != version || !jsonEquals(local.data, result)) {
      await _writeLocal(run, key, jsonEncode({'version': version, 'savedAt': savedAt, 'data': result}));
    }
    final pushNeeded = !jsonEquals(policy.payload(key, result, consent), rawRemote) || version != d.version;
    await store.writeMeta(
      key,
      SyncMeta(baseData: d.data, baseUpdateTime: d.updateTime, baseVersion: d.version, dirty: pushNeeded),
    );
  }

  /// For a one-day record ([KeyRule.dayField]) whose local and remote copies hold different days: whether the local
  /// day is the later one. Null when the key has no day field, either copy lacks it, or both hold the same day.
  bool? _otherDay(String key, Map<String, Object?> local, Map<String, Object?> remote) {
    final field = policy.ruleFor(key).dayField;
    if (field == null) return null;
    final l = local[field], r = remote[field];
    if (l is! String || r is! String || l == r) return null;
    // ISO dates (YYYY-MM-DD) order as text.
    return l.compareTo(r) > 0;
  }

  // ---- push ----

  List<RemoteWrite> _pendingWrites(_Run run) {
    final writes = <RemoteWrite>[];
    for (final key in store.recordKeys) {
      if (!policy.syncs(key, consent)) continue;
      final known = policy.knownVersion(key)!;
      final meta = store.readMeta(key) ?? SyncMeta.empty;
      if (meta.remoteNewer != null && meta.remoteNewer! > known) continue;
      final text = store.readRecord(key);
      final local = text == null ? null : _parseLocal(text);
      if (local == null || local.version > known) continue;
      final payload = policy.payload(key, local.data, consent);
      if (meta.hasLiveBase && meta.baseVersion == local.version) {
        final base = _decodeData(meta.baseData ?? '');
        if (base != null && jsonEquals(base, payload)) continue;
      }
      final data = jsonEncode(payload);
      if (data.length > maxDataLength) {
        run.tooLarge.add(key);
        continue;
      }
      writes.add(
        RemoteWrite.put(
          key,
          version: local.version,
          savedAt: local.savedAt,
          data: data,
          ifUpdateTime: meta.baseUpdateTime,
          ifAbsent: meta.baseUpdateTime == null,
        ),
      );
    }
    // Records deleted on this device after they were synced (review round 3): a tombstone over the copy this device
    // last saw, so the other devices wipe theirs and the server keeps no data. Without it the server copy stayed for
    // good and came back onto this device and new ones (withdrawn condition approaches, Art. 9 data; 0003 part 6).
    for (final key in store.metaKeys) {
      if (store.readRecord(key) != null || !policy.syncs(key, consent)) continue;
      final meta = store.readMeta(key)!;
      if (!_deletedHere(meta)) continue;
      final known = policy.knownVersion(key)!;
      if (meta.remoteNewer != null && meta.remoteNewer! > known) continue;
      final version = meta.baseVersion;
      writes.add(
        RemoteWrite.put(
          key,
          version: version < 1 ? 1 : version,
          savedAt: '',
          data: '',
          deleted: true,
          ifUpdateTime: meta.baseUpdateTime,
          ifAbsent: meta.baseUpdateTime == null,
        ),
      );
    }
    return writes;
  }

  /// This device synced the record ([meta] holds a live or detached base) and no longer holds it: deleted here.
  static bool _deletedHere(SyncMeta meta) => meta.hasLiveBase || meta.hasDetachedBase;

  Future<SyncReport> _push(_Run run) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      final writes = _pendingWrites(run);
      if (writes.isEmpty) {
        await _clearDirtyFlags();
        return run.report(SyncOutcome.ok);
      }
      var conflicted = false;
      for (var i = 0; i < writes.length; i += remote.maxBatch) {
        final chunk = writes.sublist(i, i + remote.maxBatch > writes.length ? writes.length : i + remote.maxBatch);
        if (_stopped) return run.report(SyncOutcome.disabled);
        // Remember what is being sent: if the answer is lost after the server committed, the next pull recognises
        // this device's own write (review round 4).
        for (final w in chunk) {
          final meta = store.readMeta(w.key) ?? SyncMeta.empty;
          await store.writeMeta(w.key, meta.copyWith(pendingData: w.data));
        }
        try {
          final results = await remote.commit(chunk);
          run.writes += chunk.length;
          for (final (j, w) in chunk.indexed) {
            run.pushed.add(w.key);
            await store.writeMeta(
              w.key,
              SyncMeta(
                baseData: w.data,
                baseUpdateTime: results[j].updateTime,
                baseVersion: w.version,
                baseDeleted: w.deleted,
              ),
            );
          }
        } on SyncConflict {
          conflicted = true;
          // Find which records changed on the server and merge them; the next round pushes the result. The commit was
          // refused, so nothing of it reached the server: the pending text is forgotten first.
          for (final w in chunk) {
            final pending = store.readMeta(w.key);
            if (pending?.pendingData != null) await store.writeMeta(w.key, pending!.copyWith(clearPending: true));
            final d = await remote.get(w.key);
            run.reads++;
            if (d == null) {
              final meta = store.readMeta(w.key);
              if (meta != null && meta.hasBase) {
                await store.writeMeta(w.key, SyncMeta(dirty: true, remoteNewer: meta.remoteNewer));
              }
            } else {
              await _apply(run, d);
            }
          }
        }
      }
      // A round without conflicts leaves nothing pending; the next round sees that and returns.
      if (!conflicted) continue;
    }
    final left = [for (final w in _pendingWrites(run)) w.key];
    if (left.isEmpty) {
      await _clearDirtyFlags();
      return run.report(SyncOutcome.ok);
    }
    return run.report(SyncOutcome.conflictsLeft, conflicts: left);
  }

  Future<void> _clearDirtyFlags() async {
    for (final key in store.metaKeys.toList()) {
      final meta = store.readMeta(key);
      if (meta != null && meta.dirty) await store.writeMeta(key, meta.copyWith(dirty: false));
    }
  }

  Future<List<RemoteWriteResult>> _commitAll(_Run run, List<RemoteWrite> writes) async {
    final results = <RemoteWriteResult>[];
    for (var i = 0; i < writes.length; i += remote.maxBatch) {
      final end = i + remote.maxBatch > writes.length ? writes.length : i + remote.maxBatch;
      final chunk = writes.sublist(i, end);
      results.addAll(await remote.commit(chunk));
      run.writes += chunk.length;
    }
    return results;
  }

  // ---- helpers ----

  static const _allConsent = SyncConsent.all;

  static Map<String, Object?> _withoutMarker(Map<String, Object?> data) => withoutHealthMarkers(data);

  /// The consent a merge of [rawRemote] uses: [consent] narrowed to the kinds the remote sent ([healthKindsSent]).
  static SyncConsent _mergeConsent(SyncConsent consent, Map<String, Object?> rawRemote) {
    final sent = healthKindsSent(rawRemote);
    if (sent.length == HealthKind.all.length) return consent;
    return SyncConsent(everyday: consent.everyday, health: consent.health.intersection(sent));
  }

  static int _readCost(int docs) => docs == 0 ? 1 : docs;

  /// The server copy [d] holds a health field of a kind that [consent] does not sync.
  bool _hasHealthFieldsBeyond(RemoteRecord d, SyncConsent consent) {
    final fields = policy.ruleFor(d.key).healthFields;
    if (fields.isEmpty) return false;
    final data = _decodeData(d.data);
    return data != null && data.keys.any((f) => fields.containsKey(f) && !consent.has(fields[f]!));
  }

  static _Local? _parseLocal(String text) {
    try {
      final env = jsonDecode(text);
      if (env is! Map) return null;
      final version = env['version'];
      final data = env['data'];
      if (version is! int || data is! Map) return null;
      return _Local(version, env['savedAt'] as String? ?? '', data.cast<String, Object?>());
    } on Object {
      return null;
    }
  }

  static Map<String, Object?>? _decodeData(String text) {
    if (text.isEmpty) return null;
    try {
      final v = jsonDecode(text);
      return v is Map ? v.cast<String, Object?>() : null;
    } on Object {
      return null;
    }
  }
}

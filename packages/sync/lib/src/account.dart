/// The person's account document and the "delete my account everywhere" clean-up (phase 5 spec, "Firestore layout",
/// "Consent" and "Account deletion").
///
/// `users/{uid}` holds `{createdAt, syncConsentAt, healthSyncConsent, healthKinds, healthKindsAt, householdId?,
/// deleting?}` (firebase/firestore.rules allow-lists exactly these). Sync consent is the person's, not a device's: every
/// device reads it before each sync, so the switches agree on every device (review of A2: devices whose health
/// switches disagree push alternately).
///
/// Health consent per kind (S5.5): `healthKinds` lists the kinds switched on; `healthSyncConsent` (the single switch of
/// clients from before S5) is written `true` exactly when all four are on, so such a client syncs health only when the
/// person agreed to every kind. [consentOfFields] reads both, so nobody shares more than before (D6).
library;

import 'firestore.dart';
import 'household.dart';
import 'memory_remote.dart';
import 'policy.dart';
import 'remote.dart';

/// The server side of one person's account, beside their records ([records]).
abstract interface class SyncAccount {
  /// The person's records (`users/{uid}/records`).
  SyncRemote get records;

  /// The consent stored for the account: [SyncConsent.off] when there is no account document yet, or sync was
  /// switched off (`syncConsentAt == null`).
  Future<SyncConsent> readConsent();

  /// When the account's sync was last switched on (`syncConsentAt`), as text, from the last [readConsent]; null when
  /// it is off or not read yet. It changes only when sync goes from off to on, so a device that sees a value other
  /// than the one its bases were made under knows the server copy was deleted and remade meanwhile
  /// ([SyncEngine.detachBases], review round 2).
  String? get consentEpoch;

  /// Whether the account's deletion has started and not been undone (`users/{uid}.deleting`, from the last
  /// [readConsent]). Sync then reads as off, but other devices must not take it for "switched off elsewhere": they keep
  /// their bases, so that once the account is gone they can still remove its synced copy (review round 4).
  bool get deleting;

  /// Whether the last [readConsent] found the health choice only in the single switch of a client from before S5
  /// (`healthSyncConsent: true` with no current `healthKinds`), so every kind reads as on (S5.5 "Migration"). The app
  /// then asks the person once to check the kinds.
  bool get healthFromSingleSwitch;

  /// Whether the last [readConsent] found the account document (`users/{uid}`). False means Nouri holds nothing for
  /// the account on the server: sync was never switched on and it is in no household (X1: nothing is stored before
  /// the first consent). Used to delete an empty account made by a person under 16 at setup (S5.3 case j, R7).
  bool get found;

  /// Stores [consent] for the account (creating the account document on first use). [SyncConsent.off] clears
  /// `syncConsentAt`; the caller removes the server copy of the records ([SyncEngine.withdrawConsent]).
  Future<void> writeConsent(SyncConsent consent);

  /// Deletes everything the person has on the server, before the auth account itself is deleted (Spark has no Cloud
  /// Functions, 0009): every record; the household (their member document with the labels they shared, the eater
  /// cards they confirmed, their id in the shared plan; the whole household when they were its last member,
  /// subcollections first); every invite they made, in any household; then the account document.
  ///
  /// [beforeDelete] runs first, while the id token is still good: the push Worker's `/push/unsubscribe
  /// {everything: true}` (docs/design/push-worker.md section 11; B2: "account deletion must call it first"). When it
  /// throws, nothing is deleted and the error reaches the caller, so the person can try again; the auth account must
  /// not be deleted then either.
  Future<void> deleteEverything({Future<void> Function()? beforeDelete});
}

/// The consent the fields of an account document say (S5.5 "Migration"; D6: nobody shares more than before):
/// - no document, or `syncConsentAt` unset: [SyncConsent.off];
/// - `healthKinds` stamped (`healthKindsAt`) at or after the latest switch-on (`syncConsentAt`): those kinds; but all
///   four with `healthSyncConsent` false means a client from before S5 switched "Health answers" off since (new clients
///   write it true exactly with all four): none (S5.9 R3);
/// - otherwise (a document from before S5, or kinds from before sync was switched off and on again by such a client,
///   which never showed them): the single switch, `healthSyncConsent` true as all four kinds, anything else as none.
SyncConsent consentOfFields(Map<String, Object?>? fields) {
  if (fields == null || fields['syncConsentAt'] == null) return SyncConsent.off;
  final single = fields['healthSyncConsent'] == true;
  if (_kindsCurrent(fields)) {
    final kinds = HealthKind.parse(fields['healthKinds']);
    if (kinds.length == HealthKind.all.length && !single) return const SyncConsent(everyday: true);
    return SyncConsent(everyday: true, health: kinds);
  }
  return single ? SyncConsent.all : const SyncConsent(everyday: true);
}

/// Whether [fields] give every kind only through the single switch of a client from before S5 ([consentOfFields]'s
/// last case with `healthSyncConsent` true).
bool readsSingleSwitch(Map<String, Object?>? fields) =>
    fields != null && fields['syncConsentAt'] != null && fields['healthSyncConsent'] == true && !_kindsCurrent(fields);

/// `healthKinds` was written at or after sync was last switched on (`healthKindsAt` >= `syncConsentAt`). Kinds from
/// before a switch-on made by a client from before S5 (which keeps `healthKinds` as it was and never showed them) do
/// not count: that client asked only about the single switch (S5a; a tightening the design did not have).
bool _kindsCurrent(Map<String, Object?> fields) {
  final at = fields['healthKindsAt'];
  final on = fields['syncConsentAt'];
  return fields['healthKinds'] is List && at is DateTime && on is DateTime && !at.isBefore(on);
}

/// The consent fields a client from S5 on writes for [consent] (with `healthKindsAt` stamped by the server):
/// `healthKinds` and `healthSyncConsent`, true exactly when every kind is on.
Map<String, Object?> consentFields(SyncConsent consent) => {
  'healthSyncConsent': consent.allHealth,
  'healthKinds': HealthKind.names(consent.kinds),
};

/// [SyncAccount] over Firestore.
class FirestoreSyncAccount implements SyncAccount {
  final FirestoreClient client;
  final String uid;

  @override
  final SyncRemote records;

  FirestoreSyncAccount(this.client, {required this.uid, required String device})
    : records = FirestoreSyncRemote(client, uid: uid, device: device);

  String get _user => 'users/$uid';

  @override
  String? consentEpoch;

  @override
  bool deleting = false;

  @override
  bool found = false;

  @override
  Future<SyncConsent> readConsent() async {
    final doc = await client.get(_user);
    found = doc != null;
    deleting = doc?.fields['deleting'] == true;
    healthFromSingleSwitch = readsSingleSwitch(doc?.fields);
    final at = doc?.fields['syncConsentAt'];
    consentEpoch = at is DateTime ? at.toUtc().toIso8601String() : at?.toString();
    return consentOf(doc);
  }

  @override
  bool healthFromSingleSwitch = false;

  /// The consent an account document says (exposed for tests).
  static SyncConsent consentOf(FirestoreDocument? doc) => consentOfFields(doc?.fields);

  @override
  Future<void> writeConsent(SyncConsent consent) async {
    final existing = await client.get(_user);
    // Off for an account with no document is what no document already says: nothing is written, so nothing is stored
    // for an account before its first consent (X1; 0003 part 6). Before, it created one (`createdAt` alone), e.g. when
    // sync was switched off on a phone after the account's document was deleted from another.
    if (!consent.everyday && existing == null) return;
    final on = consent.everyday;
    // Switching sync on ends an unfinished deletion's pause (the person chose to keep the account).
    final fields = <String, Object?>{
      ...consentFields(consent),
      if (!on) 'syncConsentAt': null,
      if (on && existing?.fields['deleting'] == true) 'deleting': false,
    };
    // The consent time is the server's (REQUEST_TIME), never the device clock (0009); createdAt only on creation. It
    // is stamped only when sync goes from off to on (it is the epoch other devices compare, [consentEpoch]): changing
    // a health kind while sync stays on keeps it. `healthKindsAt` is stamped with every write of the kinds, so it is
    // never before `syncConsentAt` while they hold ([consentOfFields]).
    final wasOn = existing?.fields['syncConsentAt'] != null;
    await client.commit([
      FirestoreWrite.merge(
        _user,
        fields,
        serverTimestamps: ['healthKindsAt', if (on && !wasOn) 'syncConsentAt', if (existing == null) 'createdAt'],
        precondition: Precondition.exists(existing != null),
      ),
    ]);
  }

  @override
  Future<void> deleteEverything({Future<void> Function()? beforeDelete}) async {
    if (beforeDelete != null) await beforeDelete();
    final user = await client.get(_user);
    // Sync off for the account first: from here the rules refuse every record write, so a run still under way on
    // this phone or another cannot write records back after they are deleted (review round 2). `deleting` tells the
    // other devices this is the account going away, not sync switched off: they keep their bases, so they can remove
    // the synced copy once the account is gone (review round 4).
    final wasOn = user != null && user.fields['syncConsentAt'] != null;
    final had = consentOfFields(user?.fields);
    if (user != null) {
      await client.commit([
        FirestoreWrite.merge(_user, const {
          'syncConsentAt': null,
          'healthSyncConsent': false,
          'deleting': true,
        }, precondition: const Precondition.exists(true)),
      ]);
    }
    try {
      await _deleteData(user);
    } on Object {
      // A step failed (offline while leaving the household, …): what was switched off is switched back on, so sync
      // is not left off on every device with no word of why (review round 4). The records already deleted come back
      // from the devices: a new consent time makes each of them write back what it holds. If even this fails, the
      // `deleting` mark stays and every device shows the deletion as unfinished until it is tried again.
      if (user != null) {
        try {
          // The kinds are written again with the new consent time, so they still count (S5.5: kinds stamped before
          // the latest switch-on are not read).
          await client.commit([
            FirestoreWrite.merge(
              _user,
              {if (wasOn) ...consentFields(had), 'deleting': false},
              serverTimestamps: [
                if (wasOn) ...['syncConsentAt', 'healthKindsAt'],
              ],
              precondition: const Precondition.exists(true),
            ),
          ]);
        } on Object {
          // Best effort; the original error is what the person hears.
        }
      }
      rethrow;
    }
  }

  Future<void> _deleteData(FirestoreDocument? user) async {
    final docs = await client.listDocuments('$_user/records');
    final deletes = [for (final d in docs) FirestoreWrite.delete(d.path)];
    for (var i = 0; i < deletes.length; i += 500) {
      await client.commit(deletes.sublist(i, i + 500 > deletes.length ? deletes.length : i + 500));
    }
    final households = HouseholdClient(client, uid: uid);
    final household = user?.fields['householdId'];
    if (household is String && household.isNotEmpty) await _leaveHousehold(households, household);
    // Invites made in a household the person was removed from, or left with an older version (rules: each person
    // may list their own).
    await _household(households.revokeMyInvites);
    // Read again: leaving cleared householdId (the rules refuse deleting a doc that still names a household the
    // person is in).
    if (user != null && await client.get(_user) != null) await client.commit([FirestoreWrite.delete(_user)]);
  }

  /// Leaves the household ([HouseholdClient.leave]: the last member out also deletes everything under it, then the
  /// household document). A person the owner already removed is no longer a member and has nothing left to delete.
  Future<void> _leaveHousehold(HouseholdClient households, String hid) async {
    try {
      await households.leave(hid);
    } on HouseholdException catch (e) {
      if (e.kind == HouseholdErrorKind.refused || e.kind == HouseholdErrorKind.notMember) return;
      // The Firestore error itself, so the caller tells "offline" from "failed" as for the records (review of A4).
      if (e.cause case final FirestoreException cause) throw cause;
      rethrow;
    }
  }

  /// Runs a household step, passing a Firestore error through as itself (offline vs failed, as above).
  Future<void> _household(Future<void> Function() step) async {
    try {
      await step();
    } on HouseholdException catch (e) {
      if (e.cause case final FirestoreException cause) throw cause;
      rethrow;
    }
  }
}

/// An in-memory [SyncAccount] over a [MemorySyncRemote] (tests, the app's included). The account document is kept as
/// its fields ([doc]), read with the same [consentOfFields] as Firestore's, so a client from before S5 can be
/// simulated ([writeSingleSwitch]).
class MemorySyncAccount implements SyncAccount {
  @override
  final MemorySyncRemote records;

  /// The account document's fields; null when there is none. Times are [DateTime]s from a test clock.
  Map<String, Object?>? doc;

  /// Set by [deleteEverything].
  bool deleted = false;

  /// When set, every call throws it (e.g. offline).
  Object? failWith;

  MemorySyncAccount([MemorySyncRemote? records]) : records = records ?? MemorySyncRemote() {
    // As the rules: records are written only while the account's sync is on (review round 2).
    this.records.writesAllowed ??= () => stored?.everyday ?? false;
    // And health answers only of the kinds switched on (review round 3; S5.5).
    this.records.healthKindsAllowed ??= () => stored?.kinds ?? const {};
  }

  void _check() {
    if (failWith != null) throw failWith!;
  }

  int _clock = 0;

  /// The server's request time of one write (strictly increasing).
  DateTime _now() => DateTime.utc(2026, 12, 17).add(Duration(microseconds: ++_clock));

  /// The consent the account document says; null when there is none.
  SyncConsent? get stored => doc == null ? null : consentOfFields(doc);

  /// Writes [consent] as a client from S5 on does (tests set the account up with it).
  set stored(SyncConsent? consent) {
    if (consent == null) {
      doc = null;
      return;
    }
    _writeConsent(consent);
  }

  @override
  String? consentEpoch;

  @override
  bool healthFromSingleSwitch = false;

  @override
  bool found = false;

  @override
  Future<SyncConsent> readConsent() async {
    _check();
    found = doc != null;
    deleting = deletingStored;
    final at = doc?['syncConsentAt'];
    consentEpoch = at is DateTime ? at.toIso8601String() : null;
    healthFromSingleSwitch = readsSingleSwitch(doc);
    return stored ?? SyncConsent.off;
  }

  @override
  Future<void> writeConsent(SyncConsent consent) async {
    _check();
    // As over Firestore: off for an account with no document writes nothing (X1).
    if (!consent.everyday && stored == null) return;
    _writeConsent(consent);
  }

  void _writeConsent(SyncConsent consent) {
    final now = _now();
    final d = doc ??= {'createdAt': now};
    final wasOn = d['syncConsentAt'] != null;
    d.addAll({...consentFields(consent), 'healthKindsAt': now});
    if (!consent.everyday) d['syncConsentAt'] = null;
    if (consent.everyday && !wasOn) d['syncConsentAt'] = now;
    if (consent.everyday) {
      d.remove('deleting');
      deletingStored = false;
    }
  }

  /// What a client from before S5 writes: its two switches as `healthSyncConsent` and `syncConsentAt`, leaving
  /// `healthKinds` as it is. Refused as the rules refuse it (S5.9 R3): `healthSyncConsent: true` over a current choice
  /// of fewer than four kinds.
  void writeSingleSwitch({required bool everyday, required bool health}) {
    _check();
    final now = _now();
    final d = doc ??= {'createdAt': now};
    final next = {
      ...d,
      'healthSyncConsent': everyday && health,
      'syncConsentAt': everyday ? (d['syncConsentAt'] ?? now) : null,
    };
    if (next['healthSyncConsent'] == true &&
        next['healthKinds'] != null &&
        !readsSingleSwitch(next) &&
        HealthKind.parse(next['healthKinds']).length < HealthKind.all.length) {
      throw const FirestoreException(FirestoreErrorKind.permissionDenied, 'PERMISSION_DENIED', 'partial kinds');
    }
    doc = next;
  }

  /// Set by [deleteEverything] when its `beforeDelete` ran (and before anything was deleted).
  bool ranBeforeDelete = false;

  /// The `deleting` mark ([SyncAccount.deleting]) as stored; [deleting] is what the last [readConsent] saw.
  bool deletingStored = false;

  @override
  bool deleting = false;

  /// Runs inside [deleteEverything] after sync was switched off and the account marked `deleting`, before anything
  /// is deleted (the real client's later requests: records, household, invites, account document). A test runs
  /// another device here; when it throws, the deletion fails there, as a later step of the real one can, and what was
  /// switched off is switched back on.
  Future<void> Function()? midDelete;

  @override
  Future<void> deleteEverything({Future<void> Function()? beforeDelete}) async {
    _check();
    if (beforeDelete != null) {
      await beforeDelete();
      ranBeforeDelete = true;
    }
    final before = stored;
    if (before != null) {
      doc!.addAll({'syncConsentAt': null, 'healthSyncConsent': false});
      deletingStored = true;
    }
    try {
      await midDelete?.call();
    } on Object {
      if (before != null) {
        if (before.everyday) _writeConsent(before);
        deletingStored = false;
      }
      rethrow;
    }
    records.docs.clear();
    doc = null;
    deletingStored = false;
    deleted = true;
  }
}

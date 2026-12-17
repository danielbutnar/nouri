/// The person's account document and the "delete my account everywhere" clean-up (phase 5 spec, "Firestore layout",
/// "Consent" and "Account deletion").
///
/// `users/{uid}` holds `{createdAt, syncConsentAt, healthSyncConsent, householdId?}` (firebase/firestore.rules
/// allow-lists exactly these). Sync consent is the person's, not a device's: every device reads it before each sync,
/// so the switches agree on every device (review of A2: devices whose health switches disagree push alternately).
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
  Future<SyncConsent> readConsent() async => consentOf(await client.get(_user));

  /// The consent an account document says (exposed for tests).
  static SyncConsent consentOf(FirestoreDocument? doc) {
    if (doc == null || doc.fields['syncConsentAt'] == null) return SyncConsent.off;
    return SyncConsent(everyday: true, health: doc.fields['healthSyncConsent'] == true);
  }

  @override
  Future<void> writeConsent(SyncConsent consent) async {
    final existing = await client.get(_user);
    final on = consent.everyday;
    final fields = <String, Object?>{'healthSyncConsent': on && consent.health, if (!on) 'syncConsentAt': null};
    // The consent time is the server's (REQUEST_TIME), never the device clock (0009); createdAt only on creation.
    await client.commit([
      FirestoreWrite.merge(
        _user,
        fields,
        serverTimestamps: [if (on) 'syncConsentAt', if (existing == null) 'createdAt'],
        precondition: Precondition.exists(existing != null),
      ),
    ]);
  }

  @override
  Future<void> deleteEverything({Future<void> Function()? beforeDelete}) async {
    if (beforeDelete != null) await beforeDelete();
    final user = await client.get(_user);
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

/// An in-memory [SyncAccount] over a [MemorySyncRemote] (tests, the app's included).
class MemorySyncAccount implements SyncAccount {
  @override
  final MemorySyncRemote records;

  /// The account document; null when there is none.
  SyncConsent? stored;

  /// Set by [deleteEverything].
  bool deleted = false;

  /// When set, every call throws it (e.g. offline).
  Object? failWith;

  MemorySyncAccount([MemorySyncRemote? records]) : records = records ?? MemorySyncRemote();

  void _check() {
    if (failWith != null) throw failWith!;
  }

  @override
  Future<SyncConsent> readConsent() async {
    _check();
    return stored ?? SyncConsent.off;
  }

  @override
  Future<void> writeConsent(SyncConsent consent) async {
    _check();
    stored = SyncConsent(everyday: consent.everyday, health: consent.everyday && consent.health);
  }

  /// Set by [deleteEverything] when its `beforeDelete` ran (and before anything was deleted).
  bool ranBeforeDelete = false;

  @override
  Future<void> deleteEverything({Future<void> Function()? beforeDelete}) async {
    _check();
    if (beforeDelete != null) {
      await beforeDelete();
      ranBeforeDelete = true;
    }
    records.docs.clear();
    stored = null;
    deleted = true;
  }
}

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
  /// Functions, 0009): every record, their member document in a household (and the household when they were its
  /// last member), then the account document.
  Future<void> deleteEverything();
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
  Future<void> deleteEverything() async {
    final user = await client.get(_user);
    final docs = await client.listDocuments('$_user/records');
    final deletes = [for (final d in docs) FirestoreWrite.delete(d.path)];
    for (var i = 0; i < deletes.length; i += 500) {
      await client.commit(deletes.sublist(i, i + 500 > deletes.length ? deletes.length : i + 500));
    }
    final household = user?.fields['householdId'];
    if (household is String && household.isNotEmpty) await _leaveHousehold(household);
    if (user != null) await client.commit([FirestoreWrite.delete(_user)]);
  }

  /// Leaves the household ([HouseholdClient.leave]: the last member out also deletes everything under it, then the
  /// household document). A person the owner already removed is no longer a member and has nothing left to delete.
  Future<void> _leaveHousehold(String hid) async {
    try {
      await HouseholdClient(client, uid: uid).leave(hid);
    } on HouseholdException catch (e) {
      if (e.kind == HouseholdErrorKind.refused || e.kind == HouseholdErrorKind.notMember) return;
      // The Firestore error itself, so the caller tells "offline" from "failed" as for the records (review of A4).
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

  @override
  Future<void> deleteEverything() async {
    _check();
    records.docs.clear();
    stored = null;
    deleted = true;
  }
}

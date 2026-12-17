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

  /// When the account's sync was last switched on (`syncConsentAt`), as text, from the last [readConsent]; null when
  /// it is off or not read yet. It changes only when sync goes from off to on, so a device that sees a value other
  /// than the one its bases were made under knows the server copy was deleted and remade meanwhile
  /// ([SyncEngine.detachBases], review round 2).
  String? get consentEpoch;

  /// Whether the account's deletion has started and not been undone (`users/{uid}.deleting`, from the last
  /// [readConsent]). Sync then reads as off, but other devices must not take it for "switched off elsewhere": they keep
  /// their bases, so that once the account is gone they can still remove its synced copy (review round 4).
  bool get deleting;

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
  String? consentEpoch;

  @override
  bool deleting = false;

  @override
  Future<SyncConsent> readConsent() async {
    final doc = await client.get(_user);
    deleting = doc?.fields['deleting'] == true;
    final at = doc?.fields['syncConsentAt'];
    consentEpoch = at is DateTime ? at.toUtc().toIso8601String() : at?.toString();
    return consentOf(doc);
  }

  /// The consent an account document says (exposed for tests).
  static SyncConsent consentOf(FirestoreDocument? doc) {
    if (doc == null || doc.fields['syncConsentAt'] == null) return SyncConsent.off;
    return SyncConsent(everyday: true, health: doc.fields['healthSyncConsent'] == true);
  }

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
      'healthSyncConsent': on && consent.health,
      if (!on) 'syncConsentAt': null,
      if (on && existing?.fields['deleting'] == true) 'deleting': false,
    };
    // The consent time is the server's (REQUEST_TIME), never the device clock (0009); createdAt only on creation. It
    // is stamped only when sync goes from off to on (it is the epoch other devices compare, [consentEpoch]): changing
    // the health switch while sync stays on keeps it.
    final wasOn = existing?.fields['syncConsentAt'] != null;
    await client.commit([
      FirestoreWrite.merge(
        _user,
        fields,
        serverTimestamps: [if (on && !wasOn) 'syncConsentAt', if (existing == null) 'createdAt'],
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
    final hadHealth = user?.fields['healthSyncConsent'] == true;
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
          await client.commit([
            FirestoreWrite.merge(
              _user,
              {'healthSyncConsent': wasOn && hadHealth, 'deleting': false},
              serverTimestamps: [if (wasOn) 'syncConsentAt'],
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

  MemorySyncAccount([MemorySyncRemote? records]) : records = records ?? MemorySyncRemote() {
    // As the rules: records are written only while the account's sync is on (review round 2).
    this.records.writesAllowed ??= () => stored?.everyday ?? false;
    // And health answers only while its "Health answers" switch is on (review round 3).
    this.records.healthWritesAllowed ??= () => stored?.health ?? false;
  }

  void _check() {
    if (failWith != null) throw failWith!;
  }

  /// How many times sync went from off to on (the stand-in for `syncConsentAt`).
  int _epoch = 0;

  @override
  String? consentEpoch;

  @override
  Future<SyncConsent> readConsent() async {
    _check();
    deleting = deletingStored;
    consentEpoch = (stored?.everyday ?? false) ? 'epoch-$_epoch' : null;
    return stored ?? SyncConsent.off;
  }

  @override
  Future<void> writeConsent(SyncConsent consent) async {
    _check();
    // As over Firestore: off for an account with no document writes nothing (X1).
    if (!consent.everyday && stored == null) return;
    if (consent.everyday && !(stored?.everyday ?? false)) _epoch++;
    if (consent.everyday) deletingStored = false;
    stored = SyncConsent(everyday: consent.everyday, health: consent.everyday && consent.health);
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
      stored = SyncConsent.off;
      deletingStored = true;
    }
    try {
      await midDelete?.call();
    } on Object {
      if (before != null) {
        await writeConsent(before);
        deletingStored = false;
      }
      rethrow;
    }
    records.docs.clear();
    stored = null;
    deletingStored = false;
    deleted = true;
  }
}

// Setup with an account (slice S5b; phase 5 spec S5.1–S5.6): where this phone is in a setup that signed in at its
// start ("I already use Nouri on another device"), and when setup counts as done.
//
// The `setupRestore` record is device-only (packages/sync policy.dart): it describes this phone's setup and names an
// account. It exists from the sign-in at Start until this phone's own "Start using Nouri", so a restored profile,
// which carries the account's `completedOn`, never ends setup on this phone by itself (S5.6, design review R1): a
// reload, a join link or reopening the app goes back into setup until Consent, the asked steps and You're set are
// done here. Sign-out with removal and "Delete all my data" delete it with every other record.
//
// Behaviour evidence: D1 and D3 of S5.0 (research/behaviour/account-and-consent-timing.md K1–K3, grade C; 01 S11 a
// short, value-first onboarding: a returning person does not answer everything twice). No study tests restoring at
// the start of setup; the safety rules here (age, consent and the eating questions never skipped silently, D7) come
// from 0002 #4 and 0003 parts 4–6, not from behaviour evidence.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../data/storage/records.dart';
import '../../data/sync/sync_config.dart';
import '../../data/sync/sync_controller.dart';
import '../account/account_state.dart';
import '../chat_me/me_state.dart';
import 'profile_state.dart';

/// Where a setup that signed in at Start is (S5.3).
enum RestoreStage {
  /// Signed in; the person has not yet chosen to bring the account's data ("Bring your data to this phone?").
  consent,

  /// The account's records are being brought here.
  restoring,

  /// They are here: setup asks only what is missing (stepsAfterRestore), then You're set.
  restored,

  /// The restore could not reach the account (offline, failed or still conflicting): nothing on this phone changed.
  failed,

  /// The account has sync off, or is new (case b): nothing to bring.
  noData,

  /// "Set up this phone instead": signed in, sync off on this phone, setup runs as on a new phone.
  declined,
}

/// The `setupRestore` record, version 1.
@immutable
class SetupRestore {
  const SetupRestore({
    required this.uid,
    required this.stage,
    this.notSynced = const {},
    this.setupFromAccount = true,
    this.languageChanged = false,
  });

  /// The account signed in at Start.
  final String uid;
  final RestoreStage stage;

  /// The health kinds the account does not sync: their steps are asked on this phone (S5.4).
  final Set<HealthKind> notSynced;

  /// The account held a finished setup (case a). False (case c): this phone asks every setup question.
  final bool setupFromAccount;

  /// This phone's language or form of address differed from the account's and was written back (S5.2 "Language").
  final bool languageChanged;

  bool get restored => stage == RestoreStage.restored;

  SetupRestore copyWith({RestoreStage? stage}) => SetupRestore(
    uid: uid,
    stage: stage ?? this.stage,
    notSynced: notSynced,
    setupFromAccount: setupFromAccount,
    languageChanged: languageChanged,
  );

  Map<String, Object?> toJson() => {
    'uid': uid,
    'stage': stage.name,
    if (notSynced.isNotEmpty) 'notSynced': HealthKind.names(notSynced),
    if (!setupFromAccount) 'setupFromAccount': false,
    if (languageChanged) 'languageChanged': true,
  };

  static SetupRestore fromJson(Map<String, Object?> json) => SetupRestore(
    uid: json['uid']! as String,
    stage: RestoreStage.values.byName(json['stage']! as String),
    notSynced: HealthKind.parse(json['notSynced']),
    setupFromAccount: json['setupFromAccount'] != false,
    languageChanged: json['languageChanged'] == true,
  );

  @override
  bool operator ==(Object other) =>
      other is SetupRestore &&
      other.uid == uid &&
      other.stage == stage &&
      setEquals(other.notSynced, notSynced) &&
      other.setupFromAccount == setupFromAccount &&
      other.languageChanged == languageChanged;

  @override
  int get hashCode => Object.hash(uid, stage, Object.hashAllUnordered(notSynced), setupFromAccount, languageChanged);
}

final setupRestoreRecord = RecordType<SetupRestore>(
  key: 'setupRestore',
  version: 1,
  encode: (r) => r.toJson(),
  decode: SetupRestore.fromJson,
);

/// This build has accounts (`NOURI_FIREBASE` = emulator or live): the Start and Account steps exist (S5.0 D2). The
/// default and demo builds are unchanged, screen for screen.
final setupAccountsProvider = Provider<bool>((ref) => ref.watch(firebaseConfigProvider).enabled);

/// Setup is finished on this phone: the profile says so, it holds a birth date (audit pre-pass FSD-1: a profile that
/// ended setup without the age step, as the bypass left it, goes back to setup), and no setup with an account is under
/// way here (S5.6).
final setupDoneProvider = Provider<bool>(
  (ref) =>
      ref.watch(profileProvider.select((p) => p.isComplete && p.birthDate != null)) &&
      ref.watch(setupRestoreProvider) == null,
);

/// The setup with an account under way on this phone, or null.
final setupRestoreProvider = NotifierProvider<SetupRestoreController, SetupRestore?>(SetupRestoreController.new);

class SetupRestoreController extends Notifier<SetupRestore?> {
  @override
  SetupRestore? build() => ref.watch(userRecordsProvider).load(setupRestoreRecord);

  void _set(SetupRestore? next) {
    state = next;
    final records = ref.read(userRecordsProvider);
    final write = next == null
        ? records.repository.delete(setupRestoreRecord.key)
        : records.save(setupRestoreRecord, next);
    unawaited(write.catchError((Object e) => debugPrint('Nouri: could not store the setup state ($e).')));
  }

  /// Signed in at Start as [uid]: nothing is read or written yet (S5.3).
  void signedIn(String uid) => _set(SetupRestore(uid: uid, stage: RestoreStage.consent));

  /// Reads the account's sync choices: null when the account could not be reached (the stage is then
  /// [RestoreStage.failed]), and [RestoreStage.noData] when the account has sync off (case b).
  Future<SyncConsent?> readAccount() async {
    final current = state;
    if (current == null) return null;
    final controller = ref.read(syncControllerProvider.notifier);
    await controller.ready();
    final consent = await controller.fetchConsent();
    if (state?.uid != current.uid) return null;
    if (consent == null) {
      _set(current.copyWith(stage: RestoreStage.failed));
      return null;
    }
    if (!consent.everyday) {
      _set(current.copyWith(stage: RestoreStage.noData));
      return null;
    }
    if (current.stage != RestoreStage.consent) _set(current.copyWith(stage: RestoreStage.consent));
    return consent;
  }

  /// "Bring my data" with [consent] (the account's choices as the sheet shows them; D5). The account's records
  /// replace this phone's, except the language and form of address chosen here a moment ago, which are written back
  /// (S5.3). True once the account's data is here; false when the run did not get through (the stage is then
  /// [RestoreStage.failed] and nothing on this phone changed) or the restored birth date is under 16 (case j: this
  /// phone's records are deleted and the person signed out; the account is not touched).
  Future<bool> bring(SyncConsent consent) async {
    final current = state;
    if (current == null) return false;
    final settings = ref.read(settingsProvider);
    final (language, address) = (settings.language, settings.address);
    _set(current.copyWith(stage: RestoreStage.restoring));
    final controller = ref.read(syncControllerProvider.notifier);
    await controller.ready();
    final result = await controller.turnOn(consent, start: FirstSyncChoice.account);
    if (state?.uid != current.uid) return false;
    if (result != SyncActionResult.done || controller.accountFirstPending) {
      _set(current.copyWith(stage: RestoreStage.failed));
      return false;
    }
    final profile = ref.read(profileProvider);
    // Case j: the age is re-checked against today before any other step.
    if (profile.birthDate case final born? when ageOn(born, calendarDate(ref.read(clockProvider)())) < minimumAge) {
      await leaveUnderSixteen();
      return false;
    }
    final restored = ref.read(settingsProvider);
    final changed = restored.language != language || restored.address != address;
    if (changed) {
      final notifier = ref.read(settingsProvider.notifier);
      notifier.setLanguage(language);
      notifier.setAddress(address);
    }
    _set(
      SetupRestore(
        uid: current.uid,
        stage: RestoreStage.restored,
        notSynced: HealthKind.values.toSet().difference(consent.kinds),
        setupFromAccount: profile.isComplete,
        languageChanged: changed,
      ),
    );
    return true;
  }

  /// "Set up this phone instead": signed in, sync off on this phone; setup goes on as on a new phone (S5.3). After a
  /// restore that failed half-way (its consent write got through, its records did not), sync was already on here with
  /// the account's data set to win: it is switched off on this phone only ([SyncController.stopHere]; the account's
  /// own consent stays), so the answers given here are never replaced in the background (S5 review fixes).
  Future<void> decline() async {
    final current = state;
    if (current == null) return;
    _set(current.copyWith(stage: RestoreStage.declined));
    await ref.read(syncControllerProvider.notifier).stopHere();
  }

  /// "Sign out" during setup: sign-out with removal, as in Me (S5.2); setup starts again at Start. The language and
  /// form of address chosen on this phone a moment ago are kept (S5 review: they were lost silently, since setup
  /// resumes at Start, after the Language step).
  Future<void> signOut() async {
    final settings = ref.read(settingsProvider);
    final (language, address) = (settings.language, settings.address);
    await ref.read(syncControllerProvider.notifier).signOut(removeData: true);
    _set(null);
    final notifier = ref.read(settingsProvider.notifier);
    notifier.setLanguage(language);
    notifier.setAddress(address);
  }

  /// A person under 16 signed in during setup (S5.3 case j, design review R7): this phone's records are deleted and
  /// they are signed out. Nouri keeps nothing about them (0002 #4).
  ///
  /// The account signed in here is deleted too when it was made in this setup and Nouri holds nothing for it on the
  /// server (R7; S5 review fixes: the too-young screen said nothing was kept while the sign-in account with the
  /// child's email stayed). Otherwise the person is signed out and the too-young screen says what is left
  /// ([tooYoungAccountProvider]).
  Future<void> leaveUnderSixteen() async {
    final sync = ref.read(syncControllerProvider.notifier);
    TooYoungAccount? left;
    if (ref.read(authRepositoryProvider).status is SignedIn) {
      final outcome = await sync.deleteIfEmpty();
      if (outcome != EmptyAccountOutcome.deleted) {
        await sync.signOut(removeData: true);
        left = outcome == EmptyAccountOutcome.holdsData ? TooYoungAccount.holdsData : TooYoungAccount.kept;
      }
    }
    _set(null);
    ref.read(profileProvider.notifier).save(Profile.empty);
    ref.read(tooYoungAccountProvider.notifier).set(left);
  }

  /// This phone's "Start using Nouri": setup is done here.
  void finish() {
    if (state != null) _set(null);
  }
}

/// What is left of an account signed in during a setup that ended on the too-young screen (S5.3 case j). Kept in
/// memory only: this phone keeps nothing about the person, not even this.
enum TooYoungAccount {
  /// The account holds data synced from another device; it is not deleted from here.
  holdsData,

  /// The account holds nothing of Nouri's but was not deleted (made before this setup, or deleting it failed).
  kept,
}

final tooYoungAccountProvider = NotifierProvider<TooYoungAccountNotifier, TooYoungAccount?>(
  TooYoungAccountNotifier.new,
);

class TooYoungAccountNotifier extends Notifier<TooYoungAccount?> {
  @override
  TooYoungAccount? build() => null;

  void set(TooYoungAccount? value) => state = value;
}

/// The too-young screen's words when an account is left ([TooYoungAccount]).
String tooYoungAccountNote(TooYoungAccount left) => switch (left) {
  TooYoungAccount.holdsData =>
    'This phone has not kept your date of birth or anything else about you. Your account still holds what another '
        'device synced to it; it can be deleted there, in Me › Account › Delete my account.',
  TooYoungAccount.kept =>
    'This phone has not kept your date of birth or anything else about you. The sign-in account you used still '
        'exists, with your email and nothing else; it can be deleted in Me › Account › Delete my account on a device '
        'signed in with it.',
};

/// Consent's lead line. After a restore in which a health kind syncs, "Health answers stay on this phone" is false:
/// that kind's answers are in the account and came from it (S5 review fixes).
String consentLead(SetupRestore? restore) =>
    restore != null && restore.restored && restore.notSynced.length < HealthKind.values.length
    ? 'Health answers stay on your devices, and in your account only for the kinds it syncs. Switch on what you are '
          'happy to share with Nouri.'
    : 'Health answers stay on this phone. Switch on what you are happy to share with Nouri.';

/// Above Consent's switches after a restore (S5.2; design review R5: `profile.consent` syncs as everyday data, so it
/// is the person's on every device, not this phone's).
const consentFromAccountNote =
    'Set as in your account. If you change one here, it changes on your other devices too, and switching one off '
    'deletes what it covered.';

/// Under the title of a step asked again because its kind does not sync (S5.2).
const askedAgainNote =
    "Your account doesn't share this kind of answer, so this phone asks for it. It stays on this phone.";

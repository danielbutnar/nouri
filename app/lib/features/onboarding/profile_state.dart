// The person's first-run answers (0002 #5, Tier 0) and the protections that
// follow from them (engine profile/gates.dart). Setup saves each step as
// the person continues, so a reload resumes where they were; the app opens
// on Today only once setup is finished (router.dart).
//
// Behaviour evidence for how setup asks (research/behaviour/): one short
// question per screen, each saying why it asks (autonomy support: choice
// plus a rationale, 05 S1, grade A for motivation); everything not needed
// for safety can be skipped (05 S1 "real choices"; 01 S11 asks for a short,
// value-first onboarding); safety questions cannot be skipped (0003).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../chat_me/me_state.dart';

/// The profile, version 1: [Profile.toJson].
final profileRecord = RecordType<Profile>(
  key: 'profile',
  version: 1,
  encode: (profile) => profile.toJson(),
  decode: Profile.fromJson,
);

final profileProvider = NotifierProvider<ProfileController, Profile>(ProfileController.new);

class ProfileController extends Notifier<Profile> with PersistedNotifier<Profile> {
  @override
  RecordType<Profile> get record => profileRecord;

  @override
  Profile build() => loadStored() ?? Profile.empty;

  /// Saves [profile] (one step's answers). Withdrawn consent clears what it
  /// covered, and a pregnancy answer goes when it no longer applies, so
  /// nothing is kept that the person did not agree to.
  void save(Profile profile) {
    var next = profile;
    if (!next.consent.body) next = next.withoutBody();
    if (!next.consent.conditionsAndMedicines) next = next.withoutConditionsAndMedicines();
    if (!next.asksPregnancy) next = next.withoutPregnancy();
    state = next;
  }

  /// Setup is finished: the app opens on Today from now on.
  void complete() => state = state.copyWith(completedOn: calendarDate(ref.read(clockProvider)()));
}

/// The protections the answers switch on, as of today.
final gatesProvider = Provider<SafetyGates>(
  (ref) => SafetyGates.of(ref.watch(profileProvider), ref.watch(clockProvider)()),
);

/// Whether kcal and protein ranges may show: the person's choice, unless a
/// protection keeps them off (0002 #3, 0003 part 4.1).
final numbersShownProvider = Provider<bool>(
  (ref) => ref.watch(gatesProvider).numbersShown(ref.watch(settingsProvider.select((s) => s.numbers))),
);

/// Reminders a day in force: the person's choice, within the gate (0012).
final remindersProvider = Provider<int>((ref) {
  final chosen = ref.watch(settingsProvider.select((s) => s.reminders));
  final max = ref.watch(gatesProvider).maxReminders;
  return chosen > max ? max : chosen;
});

/// What Nouri calls the person: their name, or "You".
final displayNameProvider = Provider<String>((ref) {
  final name = ref.watch(profileProvider.select((p) => p.name)).trim();
  return name.isEmpty ? 'You' : name;
});

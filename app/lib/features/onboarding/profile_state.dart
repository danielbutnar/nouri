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
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../chat_me/eating_check_in_state.dart';
import '../chat_me/me_state.dart';
import '../conditions/approaches_state.dart';
import '../cut_down/cut_down_state.dart';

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
  /// nothing is kept that the person did not agree to. When a reported binge
  /// eating goes and the eating answers alone would not keep its
  /// protections ([Profile.asksAboutEatingProtections]), [bingeEating] is
  /// what the person chose on screen (saveAskingAboutEatingProtections);
  /// without a choice, 0003 part 4.1's declined-screen route applies, which
  /// keeps nothing derived from the condition (0003 part 6, 2026-12-17).
  void save(Profile profile, {BingeEatingRemoval bingeEating = BingeEatingRemoval.letGo}) {
    var next = profile.asksAboutEatingProtections(state)
        ? profile.resolvingBingeEatingRemoval(bingeEating, ref.read(clockProvider)())
        : profile;
    if (!next.consent.body) next = next.withoutBody();
    final withdrawn = !next.consent.conditionsAndMedicines;
    if (withdrawn) next = next.withoutConditionsAndMedicines();
    if (!next.asksPregnancy) next = next.withoutPregnancy();
    state = next;
    // The approaches chosen for a condition go with the consent (0003 part
    // 6; research/behaviour/conditions/README.md §8). Removed here, so they
    // go even when no screen has read them; approachesProvider watches the
    // consent and starts empty.
    // A choice for a condition the person no longer reports goes too, so
    // reporting it again later never switches the old approach back on
    // without a new Start (0015 decision 2; README §7.1–7.2).
    final records = ref.read(userRecordsProvider);
    void logged(Object error) => debugPrint('Nouri: could not update "approaches" ($error).');
    if (withdrawn) {
      unawaited(records.remove(approachesRecord).catchError(logged));
      // The caffeine medicine answer and "My doctor knows" are medicine data
      // the consent covers: they go with it (0003 part 6). Clearing them is
      // never less safe: the caffeine plan waits and asks again.
      ref.read(cutDownProvider.notifier).forgetMedicineAnswers();
      return;
    }
    final stored = records.load(approachesRecord);
    if (stored == null || stored.choices.keys.every(next.conditions.contains)) return;
    final kept = ApproachState({
      for (final e in stored.choices.entries)
        if (next.conditions.contains(e.key)) e.key: e.value,
    });
    unawaited(
      (kept.choices.isEmpty ? records.remove(approachesRecord) : records.save(approachesRecord, kept)).catchError(
        logged,
      ),
    );
  }

  /// Setup is finished: the app opens on Today from now on.
  void complete() => state = state.copyWith(completedOn: calendarDate(ref.read(clockProvider)()));
}

/// The binge-eating screen for weight goals (0003 part 4.1): the stored
/// answer to Nouri's own three questions (phase 6b's reconciled decision,
/// research/behaviour/conditions/binge-screen.md, one gate for both phases;
/// it superseded research/behaviour/binge-screen.md's BEDS-7). No screen, a
/// screen saved before the questions existed, "Not now" and "Rather not
/// say" all read as not cleared: only [BingeScreen.negative] lifts the
/// deficit block, so a weight-loss goal is offered only then (audit prepass
/// BC-1, SG-21). Phase 8 moves the read into gates.dart itself. Tests
/// override it.
final bingeScreenProvider = Provider<BingeScreen>(
  (ref) => ref.watch(profileProvider.select((p) => p.eatingScreen?.binge)) ?? BingeScreen.notAvailable,
);

/// The protections the answers switch on, as of today.
final gatesProvider = Provider<SafetyGates>(
  (ref) => SafetyGates.of(
    ref.watch(profileProvider),
    ref.watch(clockProvider)(),
    bingeScreen: ref.watch(bingeScreenProvider),
  ),
);

/// Whether kcal and protein ranges may show: the person's choice, unless a
/// protection keeps them off (0002 #3, 0003 part 4.1), or an approach the
/// person chose asks for words only (0015; README §4 D5). The gates decide
/// first; an approach can only hide numbers, never show them. While the 4.4
/// kind check-in is open (a typed eating-disorder signal), numbers hide too
/// (0003 part 4.4; round 3, finding F).
final numbersShownProvider = Provider<bool>(
  (ref) =>
      !ref.watch(eatingCheckInProvider.select((c) => c.open)) &&
      ref.watch(adaptationProvider).numbersShown(ref.watch(settingsProvider.select((s) => s.numbers))),
);

/// Reminders a day in force: the person's choice, within the gate (0012).
final remindersProvider = Provider<int>((ref) {
  final chosen = ref.watch(settingsProvider.select((s) => s.reminders));
  final max = ref.watch(gatesProvider).maxReminders;
  return chosen > max ? max : chosen;
});

/// The most reminders a day Nouri may offer the person: 1 by default
/// (0012), up to 3 only with an approach the person chose and a yes to "up
/// to 3", 1 in a low period, never above the gate (0015; README §4 D4).
/// It limits what Nouri suggests; the person's own choice in Me and setup,
/// within the gate, still rules.
final reminderOfferCapProvider = Provider<int>((ref) => ref.watch(adaptationProvider).reminderOfferUpTo);

/// The cap the reminder offers obey (ReminderContext.offerCap): set only
/// while an approach holds offers down (a low period, README §4 D4; mood
/// table, grade C), so no step-up goes above it. Otherwise null, and 0012's
/// step-up back to the person's own earlier choice is unchanged. It can
/// only take an offer away, never add one.
final reminderStepUpCapProvider = Provider<int?>((ref) {
  final adaptation = ref.watch(adaptationProvider);
  return adaptation.dimensions.reminderCount.lowPeriod ? adaptation.reminderOfferUpTo : null;
});

/// Extra quiet windows for reminders: the person's own sleep window, as
/// plain (start, end) minutes (ReminderContext.extraQuiet; rule
/// `sleep-window-quiet`, other-and-model A3, B6, grade C). Empty unless the
/// build switches on an approach that sets one and the person answered it,
/// so empty in the family build. The reminder code reads only these times,
/// never a condition (0015 decision 7). It can only hold a reminder back.
final reminderExtraQuietProvider = Provider<List<(int, int)>>(
  (ref) => extraQuietFrom(ref.watch(adaptationProvider).dimensions.reminderStyle.quietWindows),
);

/// What Nouri calls the person: their name, or "You".
final displayNameProvider = Provider<String>((ref) {
  final name = ref.watch(profileProvider.select((p) => p.name)).trim();
  return name.isEmpty ? 'You' : name;
});

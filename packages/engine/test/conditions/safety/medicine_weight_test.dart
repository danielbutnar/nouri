import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 17);
DateTime daysAgo(int n) => today.subtract(Duration(days: n));

const _noteMedicines = [
  'Lyrica 75 mg',
  'gabapentină',
  'Metadonă',
  'amitriptyline',
  'nortriptilină',
  'Cymbalta',
  'sertraline',
  'Cipralex',
  'mirtazapine',
  'Prednison',
  'Depakine',
];

const _noNoteMedicines = [
  'tramadol',
  'oxycodone',
  'morfină',
  'fentanyl patch',
  'codeine',
  'buprenorphine',
  'Suboxone',
  'lamotrigine',
  'metformin',
];

/// Every note text, English and Romanian, for both numbers settings.
Iterable<String> _texts(List<MedicineWeightNote> notes) sync* {
  for (final n in notes) {
    final copy = safetyCopy[n.messageKey]!;
    yield copy.en;
    yield copy.ro;
  }
}

void main() {
  group('neutral notes', () {
    test('one per class named in the spec, none for opioid painkillers, buprenorphine or lamotrigine', () {
      final notes = medicineWeightNotes(
        medicines: _noteMedicines,
        today: today,
        numbersShown: false,
        startedOn: {'Prednison': daysAgo(200)},
      );
      expect({for (final n in notes) n.note}, WeightNote.values.toSet());
      expect(medicineWeightNotes(medicines: _noNoteMedicines, today: today, numbersShown: true), isEmpty);
    });

    test('a steroid note only for long-term use (a known start at least 3 months ago)', () {
      List<MedicineWeightNote> steroid(DateTime? start) => medicineWeightNotes(
        medicines: ['prednisolone'],
        today: today,
        numbersShown: false,
        startedOn: {'prednisolone': ?start},
      );
      expect(steroid(null), isEmpty);
      expect(steroid(daysAgo(20)), isEmpty);
      expect(steroid(daysAgo(longTermSteroidDays)).single.note, WeightNote.longTermSteroid);
    });

    test('never a digit when numbers are off; the steroid amount only when numbers are on', () {
      final starts = {'Prednison': daysAgo(400)};
      final off = medicineWeightNotes(medicines: _noteMedicines, today: today, numbersShown: false, startedOn: starts);
      for (final text in _texts(off)) {
        expect(RegExp(r'\d').hasMatch(text), isFalse, reason: text);
      }
      final on = medicineWeightNotes(medicines: _noteMedicines, today: today, numbersShown: true, startedOn: starts);
      expect(
        on.where((n) => n.note == WeightNote.longTermSteroid).single.messageKey,
        SafetyMessages.weightNoteLongTermSteroidAmount,
      );
      for (final n in on.where((n) => n.note != WeightNote.longTermSteroid)) {
        expect(RegExp(r'\d').hasMatch(safetyCopy[n.messageKey]!.en), isFalse);
      }
    });

    test('every note carries the "don\'t change how you take it" line, in both languages', () {
      final line = safetyCopy[SafetyMessages.dontChangeMedicineLine]!;
      final notes = medicineWeightNotes(
        medicines: _noteMedicines,
        today: today,
        numbersShown: true,
        startedOn: {'Prednison': daysAgo(400)},
      );
      for (final key in {for (final n in notes) n.messageKey, SafetyMessages.weightNoteLongTermSteroid}) {
        expect(safetyCopy[key]!.en, endsWith(line.en), reason: key);
        expect(safetyCopy[key]!.ro, endsWith(line.ro), reason: key);
      }
    });

    test('no note names a medicine or advises a change', () {
      final keys = [
        SafetyMessages.weightNoteGabapentinoid,
        SafetyMessages.weightNoteMethadone,
        SafetyMessages.weightNoteTricyclic,
        SafetyMessages.weightNoteDuloxetine,
        SafetyMessages.weightNoteSsri,
        SafetyMessages.weightNoteMirtazapine,
        SafetyMessages.weightNoteLongTermSteroid,
        SafetyMessages.weightNoteLongTermSteroidAmount,
        SafetyMessages.weightNoteValproate,
      ];
      for (final key in keys) {
        final copy = safetyCopy[key]!;
        for (final text in [copy.en, copy.ro]) {
          final words = foldDiacritics(text).split(RegExp('[^a-z0-9]+'));
          for (final word in words) {
            expect(medicineNameStems.any(word.startsWith), isFalse, reason: '$key: $word');
          }
        }
        final en = copy.en.toLowerCase();
        for (final advice in ['stop', 'skip', 'switch', 'lower', 'reduce', 'dose ', 'instead', 'cure', 'blame']) {
          expect(en, isNot(contains(advice)), reason: '$key: $advice');
        }
      }
    });

    test('shown once per medicine, then only on tap', () {
      final notes = medicineWeightNotes(medicines: ['Lyrica', 'sertraline'], today: today, numbersShown: false);
      expect(notesDueOnce(notes, const {}), notes);
      final shown = {notes.first.key};
      expect(notesDueOnce(notes, shown), [notes.last]);
      expect(notesDueOnce(notes, {for (final n in notes) n.key}), isEmpty);
    });

    test('the medicine list deleted by withdrawal stops every note', () {
      const profile = Profile(medicines: _noteMedicines, consent: Consent(conditionsAndMedicines: true));
      expect(medicineWeightNotes(medicines: profile.medicines, today: today, numbersShown: false), isNotEmpty);
      final withdrawn = profile.withoutConditionsAndMedicines();
      expect(medicineWeightNotes(medicines: withdrawn.medicines, today: today, numbersShown: true), isEmpty);
      expect(
        medicineWeightFindings(
          medicines: withdrawn.medicines,
          answers: const MedicineWeightAnswers(appetiteOrWeightChanged: true),
        ),
        isEmpty,
      );
      expect(deficitOffersPaused(medicines: withdrawn.medicines, today: today), isFalse);
    });
  });

  group('prescriber triggers', () {
    List<SafetyFinding> f(List<String> meds, MedicineWeightAnswers a, [List<WeightLog> w = const []]) =>
        medicineWeightFindings(medicines: meds, answers: a, weights: w);

    test('(b) appetite or weight changed on any of these classes: level 1', () {
      for (final med in [..._noteMedicines, 'tramadol', 'buprenorphine', 'lamotrigine', 'prednisone']) {
        final found = f([med], const MedicineWeightAnswers(appetiteOrWeightChanged: true));
        expect(found.map((x) => x.trigger), contains('appetite-changed-on-medicine'), reason: med);
        expect(mostUrgent(found)!.level, Urgency.askDoctor);
      }
      expect(f(['metformin'], const MedicineWeightAnswers(appetiteOrWeightChanged: true)), isEmpty);
      expect(f(['Lyrica'], const MedicineWeightAnswers()), isEmpty);
    });

    test('(c) wants to stop or skip because of weight: level 1, talk before changing anything', () {
      final found = f(['metformin'], const MedicineWeightAnswers(wantsToStopOrSkipForWeight: true)).single;
      expect(found.level, Urgency.askDoctor);
      expect(found.messageKey, SafetyMessages.medicineStopForWeight);
      expect(safetyCopy[found.messageKey]!.en, contains('before changing anything'));
    });

    test('(d) fast gain with new swelling on a gabapentinoid or oral steroid: level 2', () {
      final weights = [WeightLog(daysAgo(10), 70), WeightLog(today, 71.5)];
      for (final med in ['pregabalin', 'Medrol']) {
        final found = f([med], const MedicineWeightAnswers(newLegOrAnkleSwelling: true), weights);
        final top = mostUrgent(found)!;
        expect(top.level, Urgency.seeDoctorSoon, reason: med);
        expect(top.trigger, 'fast-gain-with-swelling');
        expect(
          mostUrgent(f([med], const MedicineWeightAnswers(newLegOrAnkleSwelling: true, weightUpQuickly: true)))!.level,
          Urgency.seeDoctorSoon,
        );
      }
      // Swelling alone: level 1. Gain alone: nothing. Other medicines: nothing.
      expect(
        mostUrgent(f(['pregabalin'], const MedicineWeightAnswers(newLegOrAnkleSwelling: true)))!.level,
        Urgency.askDoctor,
      );
      expect(f(['pregabalin'], const MedicineWeightAnswers(weightUpQuickly: true)), isEmpty);
      expect(
        f(['sertraline'], const MedicineWeightAnswers(newLegOrAnkleSwelling: true, weightUpQuickly: true)),
        isEmpty,
      );
    });

    test('(e) swelling with breathlessness: see a doctor today, for everyone', () {
      for (final a in [
        const MedicineWeightAnswers(newLegOrAnkleSwelling: true, breathless: true),
        const MedicineWeightAnswers(newLegOrAnkleSwelling: true, breathlessLyingFlat: true),
      ]) {
        final top = mostUrgent(f(const [], a))!;
        expect(top.level, Urgency.seeDoctorSoon);
        expect(top.messageKey, SafetyMessages.swellingBreathlessToday);
      }
      expect(f(const [], const MedicineWeightAnswers(breathless: true)), isEmpty);
    });

    test('(f) weight falling with low appetite on an opioid: level 1; very low intake opens the check-in', () {
      const a = MedicineWeightAnswers(losingWeightWithoutTrying: true, lowAppetiteOrNausea: true);
      for (final med in ['tramadol', 'methadone', 'Suboxone']) {
        expect(f([med], a).single.trigger, 'weight-falling-on-opioid', reason: med);
        expect(medicineWeightOpensCheckIn(medicines: [med], answers: a), isFalse);
        expect(
          medicineWeightOpensCheckIn(
            medicines: [med],
            answers: const MedicineWeightAnswers(
              losingWeightWithoutTrying: true,
              lowAppetiteOrNausea: true,
              intakeVeryLow: true,
            ),
          ),
          isTrue,
        );
      }
      expect(f(['sertraline'], a), isEmpty);
    });

    test('fast gain: at least 1 kg within 14 days', () {
      expect(fastGain([WeightLog(daysAgo(14), 70), WeightLog(today, 71)]), isTrue);
      expect(fastGain([WeightLog(daysAgo(15), 70), WeightLog(today, 72)]), isFalse);
      expect(fastGain([WeightLog(daysAgo(3), 70), WeightLog(today, 70.9)]), isFalse);
      expect(fastGain([WeightLog(today, 70)]), isFalse);
    });

    test('no finding from silence: no taps, no findings', () {
      expect(f(_noteMedicines, const MedicineWeightAnswers()), isEmpty);
    });
  });

  group('deficit offers', () {
    test('first 3 months of an SSRI, methadone or opioid-dependence treatment: paused, switchable', () {
      for (final med in ['sertraline', 'methadone', 'buprenorphine']) {
        expect(medicineDeficitPauses(medicines: [med], today: today, startedOn: {med: daysAgo(30)}), {
          MedicineDeficitPause.recoveryStart,
        }, reason: med);
        expect(
          deficitOffersPaused(medicines: [med], today: today, startedOn: {med: daysAgo(recoveryPauseDays)}),
          isFalse,
        );
        expect(
          deficitOffersPaused(medicines: [med], today: today),
          isTrue,
          reason: 'unknown start: paused',
        );
        expect(deficitOffersPaused(medicines: [med], today: today, recoveryPauseOff: true), isFalse);
      }
    });

    test('mirtazapine or a steroid for low appetite: no deficit at all, not switchable', () {
      for (final med in ['mirtazapine', 'prednisone']) {
        final pauses = medicineDeficitPauses(
          medicines: [med],
          today: today,
          recoveryPauseOff: true,
          prescribedForLowAppetite: true,
        );
        expect(pauses, {MedicineDeficitPause.prescribedForLowAppetite}, reason: med);
      }
      expect(deficitOffersPaused(medicines: ['metformin'], today: today, prescribedForLowAppetite: true), isFalse);
      expect(deficitOffersPaused(medicines: ['mirtazapine'], today: today), isFalse);
    });

    test('a medicine never starts or speeds up a deficit: the only outputs are pauses', () {
      expect(deficitOffersPaused(medicines: ['pregabalin', 'valproate', 'Lyrica'], today: today), isFalse);
      expect(MedicineDeficitPause.values, hasLength(2));
    });
  });
}

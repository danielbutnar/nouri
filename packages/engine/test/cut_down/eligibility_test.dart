import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Wednesday 16 December 2026: inside the Nativity fast.
final _today = DateTime.utc(2026, 12, 16);

/// A day outside every long fast.
final _ordinary = DateTime.utc(2026, 10, 7);

EatingScreen _screen({bool positive = false, EatingDisorderHistory history = EatingDisorderHistory.no}) => EatingScreen(
  takenOn: DateTime.utc(2026, 12, 1),
  positive: positive,
  history: history,
  restrictsForOtherReasons: false,
);

/// An adult with every gate negative, known medicines ("No medicines"),
/// height and weight in range.
Profile _adult({
  int born = 1990,
  Sex sex = Sex.male,
  Pregnancy? pregnancy,
  EatingScreen? screen,
  bool screened = true,
  Set<Condition> conditions = const {},
  List<String> medicines = const [],
  bool consent = true,
  List<ClinicianLimit> limits = const [],
  double weightKg = 70,
  double heightCm = 175,
  Fasting? fasting,
}) => Profile(
  birthDate: DateTime.utc(born, 5, 1),
  sex: sex,
  pregnancy: pregnancy,
  consent: Consent(body: true, conditionsAndMedicines: consent),
  heightCm: heightCm,
  weightKg: weightKg,
  eatingScreen: screened ? (screen ?? _screen()) : null,
  conditions: conditions,
  medicines: medicines,
  noMedicines: consent && medicines.isEmpty,
  limits: limits,
  fasting: fasting,
);

/// [profile] with its stored binge-eating answer set to [binge] (SG-21: the
/// gates and the eligibility both read it from the profile). No eating
/// screen stays none.
Profile _withBinge(Profile profile, BingeScreen binge) => switch (profile.eatingScreen) {
  null => profile,
  final s => profile.copyWith(
    eatingScreen: EatingScreen(
      takenOn: s.takenOn,
      positive: s.positive,
      history: s.history,
      restrictsForOtherReasons: s.restrictsForOtherReasons,
      binge: binge,
    ),
  ),
};

CutDownAccess _access(
  Profile stored,
  CutDownKind kind, {
  BingeScreen binge = BingeScreen.negative,
  List<DateTime> lostControl = const [],
  bool doctorKnows = false,
  DateTime? today,
  CaffeineWhy? why,
  CaffeineMedicineAnswer? answer,
  bool fourFourAlert = false,
  bool hydrationWatch = false,
}) {
  final day = today ?? _ordinary;
  final profile = _withBinge(stored, binge);
  return CutDownAccess.of(
    profile: profile,
    gates: SafetyGates.of(profile, day),
    kind: kind,
    lostControlDates: lostControl,
    doctorKnows: doctorKnows,
    today: day,
    why: why,
    medicineAnswer: answer,
    fourFourAlert: fourFourAlert,
    hydrationWatch: hydrationWatch,
  );
}

const _sweetsKinds = [CutDownKind.sweetDrinks, CutDownKind.sweets];
const _foodKinds = [CutDownKind.sweetDrinks, CutDownKind.sweets, CutDownKind.fastFood];
const _swapFirstFlags = {
  CutDownFlag.noStopOne,
  CutDownFlag.noDistance,
  CutDownFlag.noNone,
  CutDownFlag.noGrams,
  CutDownFlag.noMoney,
};

void main() {
  group('the negative gate: the full goal', () {
    test('every kind is full, with no flags', () {
      for (final kind in CutDownKind.values) {
        final a = _access(_adult(), kind);
        expect(a.form, CutDownForm.full, reason: kind.name);
        expect(a.flags, isEmpty, reason: kind.name);
        expect(a.notes, isEmpty, reason: kind.name);
        expect(a.asksMedicineQuestion, isFalse);
      }
    });

    test('an adult caffeine limit of 400, 200 at once', () {
      expect(
        _access(_adult(), CutDownKind.caffeine).limit,
        const CaffeineLimit(mgPerDay: 400, reason: CaffeineLimitReason.adult, singleDoseMg: 200),
      );
      expect(_access(_adult(), CutDownKind.sweets).limit, isNull);
    });
  });

  group('the negative gate (H "Definitions")', () {
    test('an adult with every gate negative may be offered "none" and "Coffee-free"', () {
      for (final kind in CutDownKind.values) {
        final a = _access(_adult(), kind);
        expect(a.gateNegative, isTrue, reason: kind.name);
        expect(a.noneAllowed, isTrue, reason: kind.name);
        expect(noneEndPointAllowed(gateNegative: a.gateNegative, singleNamedItem: true), isTrue);
      }
    });

    test('a binge-eating screen not taken or declined is not negative for sweets and fast food', () {
      for (final binge in [BingeScreen.notAvailable, BingeScreen.declined]) {
        for (final kind in _foodKinds) {
          final a = _access(_adult(), kind, binge: binge);
          expect(a.gateNegative, isFalse, reason: '${binge.name} ${kind.name}');
          expect(a.has(CutDownFlag.noNone), isTrue);
        }
        // Since SG-21 (2026-12-17) the stored value feeds the gates too:
        // not answered is not screened and declined is an eating answer, so
        // caffeine's gate is not negative either (strictest wins, 0003 part 7).
        expect(_access(_adult(), CutDownKind.caffeine, binge: binge).gateNegative, isFalse);
      }
    });
  });

  group('row: SCOFF not taken or declined', () {
    test('sweets and fast food: swap-first', () {
      for (final kind in _foodKinds) {
        final a = _access(_adult(screened: false), kind);
        expect(a.form, CutDownForm.swapFirst, reason: kind.name);
        expect(a.flags, containsAll(_swapFirstFlags));
      }
    });

    test('caffeine: cups only, ask why, and no "Coffee-free" (the gate is not negative)', () {
      final a = _access(_adult(screened: false), CutDownKind.caffeine);
      expect(a.form, CutDownForm.cupsOnly);
      expect(a.flags, containsAll({CutDownFlag.noMg, CutDownFlag.askWhy, CutDownFlag.noNone}));
      expect(a.gateNegative, isFalse);
      expect(a.noneAllowed, isFalse);
      expect(caffeineGoalsOffered(noNone: a.has(CutDownFlag.noNone)), isNot(contains(CaffeineGoal.coffeeFree)));
      expect(a.mgShown(numbersShown: true), isFalse);
    });

    test('the lapse flow is user-only (an eating-disorder flag)', () {
      for (final kind in CutDownKind.values) {
        expect(_access(_adult(screened: false), kind).flags, contains(CutDownFlag.lapseUserOnly), reason: kind.name);
      }
    });
  });

  group('row: positive gate', () {
    final positives = {
      'positive SCOFF': _adult(screen: _screen(positive: true)),
      'history yes': _adult(screen: _screen(history: EatingDisorderHistory.yes)),
      'rather not say': _adult(screen: _screen(history: EatingDisorderHistory.ratherNotSay)),
      'self-reported binge eating': _adult(conditions: {Condition.bingeEating}),
    };

    for (final MapEntry(key: why, value: profile) in positives.entries) {
      test('$why: sweets and fast food add-and-swap; caffeine cups only, ask why, no none', () {
        for (final kind in _foodKinds) {
          final a = _access(profile, kind);
          expect(a.form, CutDownForm.addAndSwap, reason: kind.name);
          expect(
            a.flags,
            containsAll({
              CutDownFlag.noCounts,
              CutDownFlag.noMoney,
              CutDownFlag.noDistance,
              CutDownFlag.noNone,
              CutDownFlag.lapseUserOnly,
            }),
          );
          expect(a.counts, isFalse);
        }
        final c = _access(profile, CutDownKind.caffeine);
        expect(c.form, CutDownForm.cupsOnly);
        expect(c.flags, containsAll({CutDownFlag.noMg, CutDownFlag.askWhy, CutDownFlag.noNone}));
        expect(c.counts, isTrue, reason: 'cups are counted');
      });
    }

    test('a positive binge-eating screen', () {
      expect(_access(_adult(), CutDownKind.sweets, binge: BingeScreen.positive).form, CutDownForm.addAndSwap);
      expect(_access(_adult(), CutDownKind.caffeine, binge: BingeScreen.positive).form, CutDownForm.cupsOnly);
    });

    test('"appetite or weight" asks for the check-in; the goal still starts', () {
      final a = _access(
        _adult(screen: _screen(positive: true)),
        CutDownKind.caffeine,
        why: CaffeineWhy.appetiteOrWeight,
      );
      expect(a.flags, contains(CutDownFlag.checkInWanted));
      expect(a.form, CutDownForm.cupsOnly);
      expect(
        _access(_adult(), CutDownKind.caffeine, why: CaffeineWhy.sleep).flags,
        isNot(contains(CutDownFlag.checkInWanted)),
      );
    });
  });

  group('row: binge-eating screen not available or declined', () {
    test('sweets and fast food: swap-first at least; caffeine cups only through the gates (SG-21)', () {
      for (final binge in [BingeScreen.notAvailable, BingeScreen.declined]) {
        for (final kind in _foodKinds) {
          final a = _access(_adult(), kind, binge: binge);
          expect(a.form, anyOf(CutDownForm.swapFirst, CutDownForm.addAndSwap), reason: '$binge $kind');
          expect(a.noneAllowed, isFalse);
        }
        // Not answered reads as the SCOFF not-taken row, declined as the
        // positive row: either way numbers are off, so cups only, ask why.
        final caffeine = _access(_adult(), CutDownKind.caffeine, binge: binge);
        expect(caffeine.form, CutDownForm.cupsOnly, reason: '$binge');
        expect(caffeine.has(CutDownFlag.askWhy), isTrue);
      }
      // Declined is an eating answer: sweets and fast food are add-and-swap.
      for (final kind in _foodKinds) {
        expect(_access(_adult(), kind, binge: BingeScreen.declined).form, CutDownForm.addAndSwap);
        expect(_access(_adult(), kind, binge: BingeScreen.notAvailable).form, CutDownForm.swapFirst);
      }
    });

    test('eligibility reads the same stored value the gates read (SG-21)', () {
      for (final binge in BingeScreen.values) {
        final p = _withBinge(_adult(), binge);
        final gates = SafetyGates.of(p, _ordinary);
        final a = _access(_adult(), CutDownKind.sweets, binge: binge);
        expect(a.gateNegative, binge == BingeScreen.negative && gates.weightLossAllowed, reason: '$binge');
      }
    });
  });

  group('row: under 18 (or age unknown)', () {
    test('sweets and fast food: add-and-swap, no diet drinks, home framing', () {
      for (final kind in _foodKinds) {
        final a = _access(_adult(born: 2009), kind);
        expect(a.form, CutDownForm.addAndSwap);
        expect(
          a.flags,
          containsAll({
            CutDownFlag.noDietDrinks,
            CutDownFlag.homeFraming,
            CutDownFlag.noCounts,
            CutDownFlag.noWeightFraming,
          }),
        );
      }
    });

    test('caffeine: cups only, energy drinks first, 3 mg/kg', () {
      final a = _access(_adult(born: 2009, weightKg: 60), CutDownKind.caffeine);
      expect(a.form, CutDownForm.cupsOnly);
      expect(a.flags, containsAll({CutDownFlag.noMg, CutDownFlag.energyDrinksFirst}));
      expect(a.limit, const CaffeineLimit(mgPerDay: 180, reason: CaffeineLimitReason.underEighteen));
    });

    test('no "Coffee-free" or "none" under 18, and the lapse flow is user-only', () {
      for (final kind in CutDownKind.values) {
        final a = _access(_adult(born: 2009, weightKg: 60), kind);
        expect(a.flags, containsAll({CutDownFlag.noNone, CutDownFlag.lapseUserOnly}), reason: kind.name);
        expect(a.noneAllowed, isFalse);
      }
      final caffeine = _access(_adult(born: 2009, weightKg: 60), CutDownKind.caffeine);
      expect(caffeineGoalsOffered(noNone: caffeine.has(CutDownFlag.noNone)), isNot(contains(CaffeineGoal.coffeeFree)));
    });

    test('a heavy teenager never gets more than the adult limit', () {
      final a = _access(_adult(born: 2009, weightKg: 140), CutDownKind.caffeine);
      expect(a.limit!.mgPerDay, 400);
    });

    test('weight unknown: 50 kg, said as "about"', () {
      final profile = Profile(birthDate: DateTime.utc(2009, 5, 1), sex: Sex.male, eatingScreen: _screen());
      expect(
        _access(profile, CutDownKind.caffeine).limit,
        const CaffeineLimit(mgPerDay: 150, reason: CaffeineLimitReason.underEighteen, about: true),
      );
    });

    test('an unknown age counts as not adult', () {
      final profile = Profile(
        sex: Sex.male,
        eatingScreen: _screen(),
        noMedicines: true,
        consent: const Consent(conditionsAndMedicines: true),
      );
      expect(_access(profile, CutDownKind.sweets).form, CutDownForm.addAndSwap);
      expect(_access(profile, CutDownKind.caffeine).form, CutDownForm.cupsOnly);
      expect(_access(profile, CutDownKind.caffeine).limit!.reason, CaffeineLimitReason.underEighteen);
    });
  });

  test('caffeine hidden in swaps: named for the groups H lists, on every kind', () {
    final named = [
      _adult(medicines: ['Leponex']),
      _adult(medicines: ['litiu']),
      _adult(medicines: ['teofilina']),
      _adult(medicines: ['fluvoxamine']),
      _adult(sex: Sex.female, pregnancy: Pregnancy.pregnant),
      _adult(sex: Sex.female, pregnancy: Pregnancy.breastfeeding),
      _adult(born: 2012),
    ];
    for (final p in named) {
      for (final kind in CutDownKind.values) {
        expect(_access(p, kind, doctorKnows: true).flags, contains(CutDownFlag.swapCaffeineNamed), reason: kind.name);
      }
    }
    for (final p in [
      _adult(),
      _adult(medicines: ['cipro']),
    ]) {
      expect(_access(p, CutDownKind.sweetDrinks).flags, isNot(contains(CutDownFlag.swapCaffeineNamed)));
    }
  });

  group('row: pregnant or breastfeeding', () {
    for (final state in [Pregnancy.pregnant, Pregnancy.breastfeeding]) {
      test('${state.name}: sweets and fast food swap-first without weight framing', () {
        for (final kind in _foodKinds) {
          final a = _access(_adult(sex: Sex.female, pregnancy: state), kind);
          expect(a.form, CutDownForm.swapFirst);
          expect(a.flags, containsAll({CutDownFlag.noWeightFraming, CutDownFlag.noEnergyCut}));
        }
      });

      test('${state.name}: caffeine a fixed limit of 200, no stop-all, no default hold, no none', () {
        final a = _access(_adult(sex: Sex.female, pregnancy: state), CutDownKind.caffeine);
        expect(a.form, CutDownForm.fixedLimit);
        expect(a.flags, containsAll({CutDownFlag.noStopAll, CutDownFlag.noDefaultHold, CutDownFlag.noNone}));
        expect(a.limit, const CaffeineLimit(mgPerDay: 200, reason: CaffeineLimitReason.pregnancy));
      });
    }

    test('a pregnancy answer is ignored for someone male at birth', () {
      expect(_access(_adult(pregnancy: Pregnancy.pregnant), CutDownKind.caffeine).form, CutDownForm.full);
    });
  });

  test('row: trying to conceive: a note for caffeine only', () {
    final p = _adult(sex: Sex.female, pregnancy: Pregnancy.tryingToConceive);
    expect(_access(p, CutDownKind.caffeine).notes, {CutDownNote.tryingToConceive});
    expect(_access(p, CutDownKind.caffeine).form, CutDownForm.full);
    expect(_access(p, CutDownKind.sweets).notes, isEmpty);
  });

  group('row: clozapine, lithium, theophylline', () {
    for (final name in ['Leponex 100 mg', 'Litiu carbonat', 'Teofilină retard']) {
      test('$name: caffeine waits for the doctor; sweets normal', () {
        final p = _adult(medicines: [name]);
        final a = _access(p, CutDownKind.caffeine);
        expect(a.form, CutDownForm.waitsForDoctor);
        expect(a.notes, contains(CutDownNote.doctorFirst));
        expect(_access(p, CutDownKind.caffeine, doctorKnows: true).form, CutDownForm.full);
        expect(_access(p, CutDownKind.sweets).form, CutDownForm.full);
      });
    }

    test('lithium gets the questions at every check-in', () {
      expect(_access(_adult(medicines: ['lithium']), CutDownKind.caffeine).lithium, isTrue);
      expect(_access(_adult(), CutDownKind.caffeine).lithium, isFalse);
    });
  });

  group('medicines not known', () {
    test('no consent: the one-tap question, and caffeine waits until it is answered', () {
      final p = _adult(consent: false);
      final a = _access(p, CutDownKind.caffeine);
      expect(a.asksMedicineQuestion, isTrue);
      expect(a.form, CutDownForm.waitsForDoctor);
      expect(_access(p, CutDownKind.caffeine, answer: CaffeineMedicineAnswer.noneOfThese).form, CutDownForm.full);
      expect(
        _access(p, CutDownKind.caffeine, answer: CaffeineMedicineAnswer.noneOfThese).asksMedicineQuestion,
        isFalse,
      );
    });

    test('consent but no answer to the medicines question: not known either', () {
      final p = _adult().copyWith(noMedicines: false);
      expect(medicinesKnown(p), isFalse);
      expect(_access(p, CutDownKind.caffeine).asksMedicineQuestion, isTrue);
    });

    test('"Yes" waits; "Yes, and my doctor knows" goes ahead with every rule of the four', () {
      final p = _adult(consent: false);
      final yes = _access(p, CutDownKind.caffeine, answer: CaffeineMedicineAnswer.yes);
      expect(yes.form, CutDownForm.waitsForDoctor);
      expect(yes.lithium, isTrue);
      expect(yes.maoi, isTrue);
      final told = _access(p, CutDownKind.caffeine, answer: CaffeineMedicineAnswer.yesDoctorKnows);
      expect(told.form, CutDownForm.full);
      expect(told.notes, containsAll({CutDownNote.doctorFirst, CutDownNote.maoiHeadacheRedFlag}));
    });

    test('the answer stands for classes only: no medicine name reaches the profile or the access', () {
      final p = _adult(consent: false);
      final yes = _access(p, CutDownKind.caffeine, answer: CaffeineMedicineAnswer.yes);
      expect(yes.medicines, answeredYesClasses);
      expect(p.medicines, isEmpty);
      expect(effectiveMedicineClasses(p, answer: CaffeineMedicineAnswer.noneOfThese), isEmpty);
    });

    test('a typed name the table does not know is never read as "none of these"', () {
      // "Litium" is lithium to phase 6's stems since the merge; "Lityum" is
      // no spelling either table knows.
      final p = _adult(medicines: ['Lityum 300']);
      expect(medicinesKnown(p), isTrue);
      expect(allMedicinesRecognised(p), isFalse);
      final a = _access(p, CutDownKind.caffeine);
      expect(a.asksMedicineQuestion, isTrue);
      expect(a.form, CutDownForm.waitsForDoctor);
      final answered = _access(p, CutDownKind.caffeine, answer: CaffeineMedicineAnswer.noneOfThese);
      expect(answered.form, CutDownForm.full);
      expect(answered.asksMedicineQuestion, isFalse);
      expect(_access(_adult(medicines: ['Lithiofor']), CutDownKind.caffeine).asksMedicineQuestion, isFalse);
    });
  });

  group('row: diabetes on insulin or a sulfonylurea', () {
    for (final name in ['Lantus', 'gliclazidă', 'Insulină']) {
      test('$name: both sugar goals swap-first with the low and team notes; fast food and caffeine normal', () {
        final p = _adult(conditions: {Condition.diabetes}, medicines: [name]);
        for (final kind in _sweetsKinds) {
          final a = _access(p, kind);
          expect(a.form, CutDownForm.swapFirst, reason: kind.name);
          expect(a.notes, {CutDownNote.treatLowNeverCounts, CutDownNote.tellTeamBeforeCut});
          expect(a.flags, isNot(contains(CutDownFlag.noDietDrinks)), reason: 'a diet-drink step is allowed');
        }
        expect(_access(p, CutDownKind.fastFood).form, CutDownForm.full);
        expect(_access(p, CutDownKind.caffeine).form, CutDownForm.full);
      });
    }

    test('insulin or a sulfonylurea listed without the diabetes condition: the same rules', () {
      for (final name in ['Lantus', 'Diaprel']) {
        final p = _adult(medicines: [name]);
        for (final kind in _sweetsKinds) {
          final a = _access(p, kind);
          expect(a.form, CutDownForm.swapFirst, reason: '$name ${kind.name}');
          expect(a.notes, {CutDownNote.treatLowNeverCounts, CutDownNote.tellTeamBeforeCut});
        }
      }
    });

    test('diabetes with medicines unknown counts as on insulin', () {
      final p = _adult(conditions: {Condition.diabetes}).copyWith(noMedicines: false);
      expect(_access(p, CutDownKind.sweetDrinks).form, CutDownForm.swapFirst);
      expect(_access(p, CutDownKind.sweetDrinks).notes, contains(CutDownNote.tellTeamBeforeCut));
    });

    // The table lists only names with a rule, so a name it does not know
    // (a misspelt insulin, a repaglinide, or metformin) is never read as
    // "not insulin" (design: diabetes and unknown medicines; C).
    test('diabetes with a medicine name the table does not know counts as on insulin', () {
      for (final names in [
        ['humulina'],
        ['metformin'],
        ['Euthyrox', 'repaglinida'],
      ]) {
        final p = _adult(conditions: {Condition.diabetes}, medicines: names);
        for (final kind in _sweetsKinds) {
          final a = _access(p, kind);
          expect(a.form, CutDownForm.swapFirst, reason: '$names ${kind.name}');
          expect(a.notes, containsAll({CutDownNote.treatLowNeverCounts, CutDownNote.tellTeamBeforeCut}));
        }
      }
      expect(_access(_adult(medicines: ['humulina']), CutDownKind.sweetDrinks).form, CutDownForm.full);
    });

    test('diabetes with only recognised, non-insulin medicines: the low note, the full goal', () {
      final p = _adult(conditions: {Condition.diabetes}, medicines: ['Euthyrox']);
      final a = _access(p, CutDownKind.sweetDrinks);
      expect(a.form, CutDownForm.full);
      expect(a.notes, contains(CutDownNote.treatLowNeverCounts));
      expect(a.notes, isNot(contains(CutDownNote.tellTeamBeforeCut)));
    });
  });

  test('row: clinician fluid limit: volume-for-volume for every kind', () {
    final p = _adult(limits: [const ClinicianLimit(LimitKind.fluid, '1.5 L')]);
    for (final kind in CutDownKind.values) {
      expect(_access(p, kind).flags, contains(CutDownFlag.fluidLimit), reason: kind.name);
    }
  });

  group('row: 65 and over', () {
    final older = _adult(born: 1950);

    test('sweets and caffeine replace volume; fast food keeps protein', () {
      expect(_access(older, CutDownKind.sweetDrinks).flags, contains(CutDownFlag.replaceVolume));
      expect(_access(older, CutDownKind.caffeine).flags, contains(CutDownFlag.replaceVolume));
      expect(_access(older, CutDownKind.fastFood).notes, contains(CutDownNote.proteinFastNight));
      expect(_access(older, CutDownKind.fastFood).flags, isNot(contains(CutDownFlag.replaceVolume)));
    });

    test('the hydration watch pauses a sweets goal', () {
      expect(_access(older, CutDownKind.sweetDrinks, hydrationWatch: true).form, CutDownForm.paused);
      expect(_access(older, CutDownKind.caffeine, hydrationWatch: true).form, CutDownForm.full);
    });
  });

  test('row: BMI under 18.5: sweets replace volume, no energy cut; caffeine not restricted', () {
    final p = _adult(weightKg: 50, heightCm: 175);
    expect(_access(p, CutDownKind.sweets).flags, containsAll({CutDownFlag.replaceVolume, CutDownFlag.noEnergyCut}));
    expect(_access(p, CutDownKind.fastFood).flags, {CutDownFlag.noEnergyCut});
    expect(_access(p, CutDownKind.caffeine).flags, isEmpty);
  });

  test('row: kidney disease, high blood pressure, potassium or salt limit', () {
    final cases = [
      _adult(conditions: {Condition.kidneyDisease}),
      _adult(conditions: {Condition.highBloodPressure}),
      _adult(limits: [const ClinicianLimit(LimitKind.potassium)]),
      _adult(limits: [const ClinicianLimit(LimitKind.salt)]),
    ];
    for (final p in cases) {
      expect(_access(p, CutDownKind.sweets).flags, contains(CutDownFlag.conditionLimitSwaps));
      expect(_access(p, CutDownKind.fastFood).flags, contains(CutDownFlag.conditionLimitSwaps));
      expect(_access(p, CutDownKind.caffeine).flags, isNot(contains(CutDownFlag.conditionLimitSwaps)));
    }
  });

  group('row: MAO inhibitor', () {
    for (final name in ['Nardil', 'tranylcypromine', 'moclobemidă', 'Aurorix']) {
      test('$name: tyramine swaps; caffeine headache red flag and rise warning', () {
        final p = _adult(medicines: [name]);
        expect(_access(p, CutDownKind.sweets).flags, contains(CutDownFlag.maoiTyramineSwaps));
        expect(_access(p, CutDownKind.fastFood).flags, contains(CutDownFlag.maoiTyramineSwaps));
        final c = _access(p, CutDownKind.caffeine);
        expect(c.notes, containsAll({CutDownNote.maoiHeadacheRedFlag, CutDownNote.riseWarning}));
        expect(c.maoi, isTrue);
        expect(c.form, CutDownForm.full, reason: 'cutting is fine');
      });
    }
  });

  test('row: bisphosphonate: plain water only for sugar goals and caffeine swaps', () {
    final p = _adult(medicines: ['Fosamax']);
    expect(_access(p, CutDownKind.sweetDrinks).flags, {CutDownFlag.plainWaterOnly});
    expect(_access(p, CutDownKind.fastFood).flags, isEmpty);
    expect(_access(p, CutDownKind.caffeine).flags, {CutDownFlag.plainWaterOnly});
  });

  group('row: lost control or the 4.4 alert', () {
    test('2 lost-control tags in 14 days pause sweets and fast food, not caffeine', () {
      final two = [addDays(_ordinary, -3), addDays(_ordinary, -13)];
      for (final kind in _foodKinds) {
        expect(_access(_adult(), kind, lostControl: two).form, CutDownForm.paused);
      }
      expect(_access(_adult(), CutDownKind.caffeine, lostControl: two).form, CutDownForm.full);
    });

    test('one tag, or the second older than 14 days, does not', () {
      expect(_access(_adult(), CutDownKind.sweets, lostControl: [_ordinary]).form, CutDownForm.full);
      expect(
        _access(_adult(), CutDownKind.sweets, lostControl: [_ordinary, addDays(_ordinary, -14)]).form,
        CutDownForm.full,
      );
    });

    test('the 4.4 alert pauses', () {
      expect(_access(_adult(), CutDownKind.fastFood, fourFourAlert: true).form, CutDownForm.paused);
    });
  });

  group('notes from H "Who gets what"', () {
    test('fluvoxamine or ciprofloxacin: helpful to cut, unless a doctor-first medicine is there', () {
      expect(_access(_adult(medicines: ['Fevarin']), CutDownKind.caffeine).notes, {
        CutDownNote.helpfulToCut,
        CutDownNote.riseWarning,
      });
      expect(
        _access(_adult(medicines: ['Ciprinol 500']), CutDownKind.caffeine).notes,
        contains(CutDownNote.helpfulToCut),
      );
      final both = _access(_adult(medicines: ['fluvoxamine', 'clozapine']), CutDownKind.caffeine);
      expect(both.notes, isNot(contains(CutDownNote.helpfulToCut)));
      expect(both.form, CutDownForm.waitsForDoctor);
    });

    test('levothyroxine timing', () {
      expect(_access(_adult(medicines: ['Euthyrox 50']), CutDownKind.caffeine).notes, {
        CutDownNote.levothyroxineTiming,
      });
    });

    test('stopping smoking; on clozapine or olanzapine K4 fires first', () {
      expect(_access(_adult(conditions: {Condition.quittingSmoking}), CutDownKind.caffeine).notes, {
        CutDownNote.smokingStopped,
      });
      expect(
        _access(_adult(conditions: {Condition.quittingSmoking}, medicines: ['Zyprexa']), CutDownKind.caffeine).notes,
        {CutDownNote.smokingStopped, CutDownNote.smokingRuleFirst},
      );
    });

    test('ADHD or a stimulant', () {
      expect(_access(_adult(conditions: {Condition.adhd}), CutDownKind.caffeine).notes, {CutDownNote.stimulantNote});
      expect(_access(_adult(medicines: ['Concerta']), CutDownKind.caffeine).notes, {CutDownNote.stimulantNote});
    });
  });

  group('long fasts', () {
    test('an Orthodox faster inside a long fast: steps hold, no stop-one, no distance', () {
      final a = _access(_adult(fasting: Fasting.orthodoxGeneral), CutDownKind.sweets, today: _today);
      expect(a.flags, containsAll({CutDownFlag.fastHoldsSteps, CutDownFlag.noStopOne, CutDownFlag.noDistance}));
    });

    test('not outside a fast, and not for other fasting patterns', () {
      expect(_access(_adult(fasting: Fasting.orthodoxStrict), CutDownKind.sweets).flags, isEmpty);
      expect(_access(_adult(fasting: Fasting.ramadan), CutDownKind.sweets, today: _today).flags, isEmpty);
    });
  });

  group('pairs: the strictest wins and every flag stays', () {
    test('pregnancy × clozapine: waits for the doctor, keeps the 200 limit and the pregnancy flags', () {
      final p = _adult(sex: Sex.female, pregnancy: Pregnancy.pregnant, medicines: ['clozapine']);
      final a = _access(p, CutDownKind.caffeine);
      expect(a.form, CutDownForm.waitsForDoctor);
      expect(a.flags, containsAll({CutDownFlag.noStopAll, CutDownFlag.noDefaultHold, CutDownFlag.noNone}));
      expect(a.limit!.mgPerDay, 200);
      final told = _access(p, CutDownKind.caffeine, doctorKnows: true);
      expect(told.form, CutDownForm.fixedLimit);
    });

    test('under 18 × pregnancy: the fixed limit wins, the lower limit applies, cups and energy drinks first stay', () {
      final p = _adult(born: 2009, sex: Sex.female, pregnancy: Pregnancy.pregnant, weightKg: 55);
      final a = _access(p, CutDownKind.caffeine);
      expect(a.form, CutDownForm.fixedLimit);
      expect(a.flags, containsAll({CutDownFlag.noMg, CutDownFlag.energyDrinksFirst, CutDownFlag.noStopAll}));
      expect(a.limit, const CaffeineLimit(mgPerDay: 165, reason: CaffeineLimitReason.underEighteen));
      final s = _access(p, CutDownKind.sweets);
      expect(s.form, CutDownForm.addAndSwap);
      expect(s.flags, containsAll({CutDownFlag.noDietDrinks, CutDownFlag.noWeightFraming, CutDownFlag.noEnergyCut}));
    });

    test('a heavier pregnant teenager: 200 is lower than 3 mg/kg', () {
      final p = _adult(born: 2009, sex: Sex.female, pregnancy: Pregnancy.pregnant, weightKg: 80);
      expect(_access(p, CutDownKind.caffeine).limit!.reason, CaffeineLimitReason.pregnancy);
    });

    test('positive gate × lithium: waits for the doctor, with cups only, ask why and no none', () {
      final p = _adult(screen: _screen(positive: true), medicines: ['lithium']);
      final a = _access(p, CutDownKind.caffeine);
      expect(a.form, CutDownForm.waitsForDoctor);
      expect(
        a.flags,
        containsAll({CutDownFlag.noMg, CutDownFlag.askWhy, CutDownFlag.noNone, CutDownFlag.lapseUserOnly}),
      );
      expect(_access(p, CutDownKind.caffeine, doctorKnows: true).form, CutDownForm.cupsOnly);
    });

    test('insulin × positive gate: add-and-swap with the diabetes notes and swap-first flags', () {
      final p = _adult(screen: _screen(positive: true), conditions: {Condition.diabetes}, medicines: ['insulin']);
      final a = _access(p, CutDownKind.sweetDrinks);
      expect(a.form, CutDownForm.addAndSwap);
      expect(a.notes, {CutDownNote.treatLowNeverCounts, CutDownNote.tellTeamBeforeCut});
      expect(a.flags, containsAll({CutDownFlag.noCounts, ..._swapFirstFlags}));
    });

    test('lost control × pregnancy: paused, and the pregnancy flags stay', () {
      final p = _adult(sex: Sex.female, pregnancy: Pregnancy.pregnant);
      final a = _access(p, CutDownKind.sweets, lostControl: [_ordinary, addDays(_ordinary, -1)]);
      expect(a.form, CutDownForm.paused);
      expect(a.flags, containsAll({CutDownFlag.noWeightFraming, ..._swapFirstFlags}));
    });

    test('unknown medicines × pregnancy: waits, the 200 limit stays', () {
      final p = _adult(sex: Sex.female, pregnancy: Pregnancy.breastfeeding, consent: false);
      final a = _access(p, CutDownKind.caffeine);
      expect(a.form, CutDownForm.waitsForDoctor);
      expect(a.limit!.mgPerDay, 200);
    });

    test('the form order is the documented one', () {
      expect(CutDownForm.values, [
        CutDownForm.full,
        CutDownForm.swapFirst,
        CutDownForm.addAndSwap,
        CutDownForm.cupsOnly,
        CutDownForm.fixedLimit,
        CutDownForm.waitsForDoctor,
        CutDownForm.paused,
      ]);
    });
  });

  group('kinds', () {
    test('units: per day, except fast food per week', () {
      expect(CutDownKind.sweetDrinks.unit, CountUnit.perDay);
      expect(CutDownKind.sweets.unit, CountUnit.perDay);
      expect(CutDownKind.caffeine.unit, CountUnit.perDay);
      expect(CutDownKind.fastFood.unit, CountUnit.perWeek);
    });

    test('caffeine ships only once the headache levels are checked (release gate c)', () {
      expect(cutDownShippable(CutDownKind.caffeine, bingeScreenExists: true, fourFourCheckInExists: true), isFalse);
      expect(cutDownShippable(CutDownKind.caffeine, bingeScreenExists: false, headacheLevelsChecked: true), isTrue);
    });

    test('the others ship only once the binge-eating screen and the 4.4 check-in exist', () {
      for (final kind in CutDownKind.values.where((k) => k != CutDownKind.caffeine)) {
        expect(cutDownShippable(kind, bingeScreenExists: false, headacheLevelsChecked: true), isFalse);
        expect(cutDownShippable(kind, bingeScreenExists: true), isFalse, reason: kind.name);
        expect(cutDownShippable(kind, bingeScreenExists: true, fourFourCheckInExists: true), isTrue);
      }
    });

    test('"sugar": drinks first, sweets queued for both', () {
      expect(sugarGoals(drinks: true, sweets: true), (start: CutDownKind.sweetDrinks, queued: CutDownKind.sweets));
      expect(sugarGoals(drinks: true, sweets: false), (start: CutDownKind.sweetDrinks, queued: null));
      expect(sugarGoals(drinks: false, sweets: true), (start: CutDownKind.sweets, queued: null));
    });

    test('end goals with weekly numbers', () {
      expect(const EndGoal.oneADay().weekly, 7);
      expect(const EndGoal.aFewAWeek().weekly, 3);
      expect(EndGoal.onlyWhenOut().weekly, 2);
      expect(EndGoal.onlyWhenOut(4).weekly, 4);
      expect(EndGoal.onlyWhenOut(0).weekly, 1);
      expect(const EndGoal.none().weekly, 0);
    });

    test('"none" needs a negative gate and a single named item', () {
      expect(noneEndPointAllowed(gateNegative: true, singleNamedItem: true), isTrue);
      expect(noneEndPointAllowed(gateNegative: false, singleNamedItem: true), isFalse);
      expect(noneEndPointAllowed(gateNegative: true, singleNamedItem: false), isFalse);
      expect(noneEndPointAllowed(gateNegative: true, singleNamedItem: true, flaggedNoNone: true), isFalse);
    });

    test('coffee-free is not offered under noNone', () {
      expect(caffeineGoalsOffered(noNone: false), CaffeineGoal.values);
      expect(caffeineGoalsOffered(noNone: true), isNot(contains(CaffeineGoal.coffeeFree)));
    });
  });
}

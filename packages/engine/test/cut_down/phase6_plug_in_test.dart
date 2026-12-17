// Phase 8 plugged into phase 6 (docs/phases/phase-8-habits-design.md,
// "Plug-in to phase 6"): one medicine table, one fold, the 4.4 triggers,
// the urgency scale, the D8 banned words, the safety pause and the
// approaches' adaptation. Every connection has a test here.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _today = DateTime.utc(2026, 12, 17);

Profile _adult({
  List<String> medicines = const [],
  Set<Condition> conditions = const {},
  EatingScreen? screen,
  bool screened = true,
}) => Profile(
  birthDate: DateTime.utc(1990, 5, 1),
  sex: Sex.female,
  heightCm: 170,
  weightKg: 65,
  consent: const Consent(body: true, conditionsAndMedicines: true),
  conditions: conditions,
  medicines: medicines,
  noMedicines: medicines.isEmpty,
  eatingScreen: screened ? (screen ?? _screen()) : null,
);

EatingScreen _screen({bool positive = false, EatingDisorderHistory history = EatingDisorderHistory.no}) => EatingScreen(
  takenOn: DateTime.utc(2026, 12, 1),
  positive: positive,
  history: history,
  restrictsForOtherReasons: false,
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
  SafetyPause? safetyPause,
  Adaptation? adaptation,
  CaffeineWhy? why,
  BingeScreen binge = BingeScreen.negative,
}) {
  final profile = _withBinge(stored, binge);
  return CutDownAccess.of(
    profile: profile,
    gates: SafetyGates.of(profile, _today),
    kind: kind,
    lostControlDates: const [],
    doctorKnows: false,
    today: _today,
    why: why,
    safetyPause: safetyPause,
    adaptation: adaptation,
  );
}

void main() {
  group('1. one medicine table (conditions/safety/medicine_classes.dart)', () {
    const cases = <String, MedicineClass>{
      'Clozapină 100 mg': MedicineClass.clozapine,
      'Zaponex': MedicineClass.clozapine,
      'olanzapină': MedicineClass.olanzapine,
      'Egolanza': MedicineClass.olanzapine,
      'Teofilină retard': MedicineClass.theophylline,
      'Theophylline': MedicineClass.theophylline,
      'Teotard': MedicineClass.theophylline,
      'fluvoxamină': MedicineClass.fluvoxamine,
      'Luvox': MedicineClass.fluvoxamine,
      'ciprofloxacină': MedicineClass.ciprofloxacin,
      'Ciprinol 500': MedicineClass.ciprofloxacin,
      'levotiroxină': MedicineClass.levothyroxine,
      'Euthyrox': MedicineClass.levothyroxine,
      'acid alendronic': MedicineClass.bisphosphonate,
      'Bonviva': MedicineClass.bisphosphonate,
      'Nardil': MedicineClass.maoiIrreversible,
      'selegilină': MedicineClass.maoiIrreversible,
      'Moclobemidă': MedicineClass.maoiReversible,
      'Aurorix': MedicineClass.maoiReversible,
      'Insulină glargină': MedicineClass.insulin,
      'NovoRapid': MedicineClass.insulin,
      'gliclazidă': MedicineClass.sulfonylurea,
      'Amaryl 2': MedicineClass.sulfonylurea,
      'Eskalith': MedicineClass.lithium,
      'Litiul': MedicineClass.lithium,
      'Lithiumcarbonat': MedicineClass.lithium,
      'Attentin': MedicineClass.stimulant,
      'dextroamphetamine': MedicineClass.stimulant,
    };
    for (final MapEntry(key: name, value: cls) in cases.entries) {
      test('$name is ${cls.name}', () => expect(medicineClassesOf(name), contains(cls)));
    }

    test('whole words only for the phase 8 classes: no cyproheptadine, no magnesium aspartate', () {
      expect(medicineClassesOf('ciproheptadina'), isEmpty);
      expect(medicineClassesOf('Peritol (ciproheptadină)'), isEmpty);
      expect(medicineClassesOf('aspartat de magneziu'), isEmpty);
      expect(medicineClassesOf('Magnesium aspartate'), isEmpty);
    });

    test('psychiatric only for lithium, antipsychotics and antidepressants', () {
      for (final name in ['Lantus', 'Euthyrox', 'Teofilină', 'Diaprel', 'Fosamax', 'Ciprinol', 'Azilect']) {
        expect(medicineClassesOf(name), isNot(contains(MedicineClass.psychiatric)), reason: name);
      }
      expect(medicineClassesOf('Zyprexa'), {
        MedicineClass.olanzapine,
        MedicineClass.antipsychotic,
        MedicineClass.psychiatric,
      });
      expect(medicineClassesOf('Fevarin'), {
        MedicineClass.fluvoxamine,
        MedicineClass.antidepressant,
        MedicineClass.psychiatric,
      });
    });

    test('MAO inhibitors for depression are antidepressants; selegiline and rasagiline are not', () {
      for (final name in ['Nardil', 'Parnate', 'Marplan', 'Emsam', 'moclobemide', 'un IMAO']) {
        expect(classesOf(name), contains(MedicineClass.antidepressant), reason: name);
      }
      for (final name in ['Jumex', 'Azilect', 'rasagiline']) {
        expect(classesOf(name), isEmpty, reason: name);
        expect(medicineClassesOf(name), {MedicineClass.maoiIrreversible}, reason: name);
      }
    });

    test('classesOf stays wave 1 only; phase 6 exact sets unchanged', () {
      expect(classesOf('Olanzapină'), {MedicineClass.antipsychotic, MedicineClass.psychiatric});
      expect(classesOf('levothyroxine'), isEmpty);
      expect(classesOf('Lantus'), isEmpty);
      for (final name in ['Leponex', 'Fevarin', 'Lantus', 'Teofilină', 'Moclobemidă']) {
        expect(wave1MedicineClasses.containsAll(classesOf(name)), isTrue, reason: name);
      }
    });

    test('clozapine or olanzapine: one trigger for both phases (smokingRuleFirst and the prescriber note)', () {
      for (final name in ['Leponex', 'Zaponex', 'Egolanza', 'olanzapină']) {
        expect(isClozapineOrOlanzapine(name), isTrue, reason: name);
        expect(quitSmokingPrescriberNote(quitting: true, medicines: [name]), isNotNull, reason: name);
        final a = _access(_adult(medicines: [name], conditions: {Condition.quittingSmoking}), CutDownKind.caffeine);
        expect(a.notes, contains(CutDownNote.smokingRuleFirst), reason: name);
      }
    });

    test('lithium, clozapine and stimulants: both old tables agree now', () {
      // Every old phase 6 stem word and every old phase 8 name for these.
      const lithium = ['lithium', 'litiu', 'priadel', 'camcolit', 'liskonum', 'lithiofor', 'quilonum', 'eskalith'];
      const clozapine = ['clozapine', 'clozapina', 'leponex', 'clozaril', 'zaponex', 'denzapine'];
      const stimulants = ['methylphenidate', 'metilfenidat', 'ritalin', 'concerta', 'elvanse', 'adderall', 'attentin'];
      for (final n in lithium) {
        expect(medicineClassesOf(n), containsAll({MedicineClass.lithium, MedicineClass.psychiatric}), reason: n);
        expect(medicineClasses([n]), contains(MedicineClass.lithium), reason: n);
      }
      for (final n in clozapine) {
        expect(medicineClassesOf(n), containsAll({MedicineClass.clozapine, MedicineClass.antipsychotic}), reason: n);
      }
      for (final n in stimulants) {
        expect(medicineClassesOf(n), contains(MedicineClass.stimulant), reason: n);
        expect(classesOf(n), {MedicineClass.stimulant}, reason: n);
      }
    });
  });

  group('6. one fold', () {
    test('a combining breve or an invisible character never splits a word', () {
      expect(foldText('tra\u0306iesc'), 'traiesc');
      expect(wordsIn('inslin\u200Ba'), ['inslina']);
      expect(lostControlIn('nu m-am pute\u0301t opri'), isEmpty);
      expect(lostControlIn('nu ma pot abt\u0326ine'), isNotEmpty);
      expect(insulinOmissionIn('sar peste insulina\u0306'), isNotEmpty);
      expect(bannedIn('Ești dependent\u200B de zahăr', tone: _allWave1Tone()), isNotEmpty);
    });

    test('an invisible character between two words never joins them', () {
      expect(medicineClasses(['Teofilina\u200Bretard 200']), contains(MedicineClass.theophylline));
      expect(medicineClasses(['Teofilina\u2060retard']), contains(MedicineClass.theophylline));
      expect(medicineClassesOf('Leponex\u200Bclozapina'), contains(MedicineClass.clozapine));
      expect(insulinOmissionIn('sar\u200Binsulina azi'), isNotEmpty);
      expect(lostControlIn('nu\u200Bma pot opri'), isNotEmpty);
      expect(bannedIn('Ești\u200Bdependent de zahăr', tone: _allWave1Tone()), isNotEmpty);
      // Still read joined too, so a hidden character cannot split a name.
      expect(medicineClasses(['Teofi\u200Blina']), contains(MedicineClass.theophylline));
    });

    test('curly apostrophes still fold to straight ones', () {
      expect(wordsIn('don’t'), ["don't"]);
    });
  });

  group('2. D8 banned words', () {
    test('the neutral tone adds nothing; an approach tone adds its words', () {
      expect(bannedIn('A real challenge this week'), isEmpty);
      final tone = _allWave1Tone();
      expect(tone.words, isNotEmpty);
      expect(bannedIn('A real challenge this week', tone: tone), isNotEmpty);
      expect(cutDownBannedWith(ToneDimension.neutral), cutDownBannedWords.toSet());
      expect(cutDownBannedWith(tone), containsAll(tone.words));
    });

    test('the engine fixed copy passes every wave-1 banned word', () {
      for (final line in cutDownFixedCopy) {
        expect(bannedIn(line, tone: _allWave1Tone()), isEmpty, reason: line);
      }
    });
  });

  group('3. 0003 part 4.4 triggers (d) and (e)', () {
    test('each opens the check-in with a SCOFF re-screen, and labels never mask them', () {
      for (final inputs in [
        const CheckInInputs(insulinOmission: true, labels: {MaskingLabel.lighterDayOnMedicine}),
        const CheckInInputs(caffeineForAppetite: true, labels: {MaskingLabel.appetiteChanged}),
      ]) {
        final d = checkInTriggers(inputs);
        expect(d.opens, isTrue);
        expect(d.scoffRescreen, isTrue);
        expect(d.ruleId, SafetyRuleIds.checkIn);
      }
      expect(checkInTriggers(const CheckInInputs(insulinOmission: true)).triggers, {CheckInTrigger.insulinOmission});
      expect(checkInTriggers(const CheckInInputs(caffeineForAppetite: true)).triggers, {
        CheckInTrigger.caffeineForAppetite,
      });
      expect(checkInTriggers(const CheckInInputs()).opens, isFalse);
    });

    test("cut-down's checkInWanted is the 4.4 decision for every why", () {
      for (final why in CaffeineWhy.values) {
        final a = _access(_adult(), CutDownKind.caffeine, why: why);
        final opens = checkInTriggers(CheckInInputs(caffeineForAppetite: why == CaffeineWhy.appetiteOrWeight)).opens;
        expect(a.has(CutDownFlag.checkInWanted), opens, reason: why.name);
      }
    });
  });

  group('4a. the safety pause', () {
    final pause = SafetyPause(since: _today, trigger: 'test');

    test('every kind, caffeine included: paused, no counts, the reason named', () {
      for (final kind in CutDownKind.values) {
        final a = _access(_adult(), kind, safetyPause: pause);
        expect(a.form, CutDownForm.paused, reason: kind.name);
        expect(a.counts, isFalse, reason: kind.name);
        expect(a.pauseReasons, {CutDownPauseReason.safetyPause}, reason: kind.name);
        final free = _access(_adult(), kind);
        expect(free.form, isNot(CutDownForm.paused), reason: kind.name);
        expect(free.pauseReasons, isEmpty, reason: kind.name);
      }
    });

    test('a pause never drops a flag or a note (only tightens)', () {
      final p = _adult(medicines: ['Leponex']);
      for (final kind in CutDownKind.values) {
        final a = _access(p, kind);
        final paused = _access(p, kind, safetyPause: pause);
        expect(paused.flags, containsAll(a.flags), reason: kind.name);
        expect(paused.notes, containsAll(a.notes), reason: kind.name);
      }
    });

    test('a cue is never planned under a safety pause', () {
      const cue = CueReminder(minute: 15 * 60, weekdays: {1, 2, 3, 4, 5, 6, 7});
      final s = ReminderSchedule(
        settings: const ReminderSettings(cue: cue),
        state: ReminderState(occasions: {addDays(_today, -1): 1}),
        context: ReminderContext(startedOn: addDays(_today, -30), safetyPause: true),
      );
      expect(s.plannedFor(_today), isEmpty);
    });
  });

  group('4b. headache on the urgency scale', () {
    test('lithium: large, jerky shaking is 112, with or without vomiting; a bit more shaky is level 2', () {
      int level(Set<RedFlag> flags, {bool lithium = true}) => headacheLevel(
        answer: HeadacheAnswer.fine,
        redFlags: flags,
        pregnantOrPostpartum: false,
        maoi: false,
        lithium: lithium,
        age: 40,
        daysSinceLastStep: 2,
        inWindow: true,
      );
      expect(level({RedFlag.lithiumShaking, RedFlag.lithiumVomitingOrDiarrhoea}), 3);
      expect(level({RedFlag.lithiumShaking}), 3);
      expect(level({RedFlag.lithiumShakingMild}), 2);
      expect(level({RedFlag.lithiumVomitingOrDiarrhoea}), 0);
      expect(level({RedFlag.lithiumShaking, RedFlag.lithiumVomitingOrDiarrhoea}, lithium: false), 0);
    });

    test('the finding is always headacheLevel, for every answer, flag and context', () {
      for (final answer in HeadacheAnswer.values) {
        for (final flag in [null, ...RedFlag.values]) {
          for (final pregnant in [false, true]) {
            for (final maoi in [false, true]) {
              for (final lithium in [false, true]) {
                for (final age in [null, 30, 60]) {
                  for (final days in [2, 8]) {
                    for (final pain in [false, true]) {
                      for (final (inWindow, overAWeek) in [(true, false), (false, false), (true, true)]) {
                        for (final vomiting in [false, true]) {
                          final flags = {?flag, if (vomiting) RedFlag.lithiumVomitingOrDiarrhoea};
                          final level = headacheLevel(
                            answer: answer,
                            redFlags: flags,
                            pregnantOrPostpartum: pregnant,
                            maoi: maoi,
                            lithium: lithium,
                            age: age,
                            daysSinceLastStep: days,
                            inWindow: inWindow,
                            overAWeek: overAWeek,
                            painRelievers10Days: pain,
                          );
                          final finding = headacheFinding(
                            answer: answer,
                            redFlags: flags,
                            pregnantOrPostpartum: pregnant,
                            maoi: maoi,
                            lithium: lithium,
                            age: age,
                            daysSinceLastStep: days,
                            inWindow: inWindow,
                            overAWeek: overAWeek,
                            painRelievers10Days: pain,
                          );
                          final urgency = headacheUrgency(
                            answer: answer,
                            redFlags: flags,
                            pregnantOrPostpartum: pregnant,
                            maoi: maoi,
                            lithium: lithium,
                            age: age,
                            daysSinceLastStep: days,
                            inWindow: inWindow,
                            overAWeek: overAWeek,
                            painRelievers10Days: pain,
                          );
                          expect(urgency.index, level);
                          if (level == 0) {
                            expect(finding, isNull);
                            continue;
                          }
                          expect(finding!.level.index, level);
                          expect(pauses(finding), isFalse, reason: 'no pause-all from a headache finding');
                          expect(SafetyRuleIds.all, isNot(contains(finding.ruleId)));
                          if (level == 3) expect(finding.messageKey, SafetyMessages.call112);
                          if (level < 3) expect(cutDownSafetyCopy.keys, contains(finding.messageKey));
                          expect(finding.evidence, isNotEmpty);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    });

    test('level 2 names a non-lithium reason first, so "see a doctor soon" is never dropped', () {
      final f = headacheFinding(
        answer: HeadacheAnswer.hard,
        redFlags: {RedFlag.lithiumShakingMild, RedFlag.worseDayByDay},
        pregnantOrPostpartum: false,
        maoi: false,
        lithium: true,
        age: 40,
        daysSinceLastStep: 2,
        inWindow: true,
      )!;
      expect(f.messageKey, CutDownSafetyMessages.headacheSeeSoon);
      final alone = headacheFinding(
        answer: HeadacheAnswer.fine,
        redFlags: {RedFlag.lithiumShakingMild},
        pregnantOrPostpartum: false,
        maoi: false,
        lithium: true,
        age: 40,
        daysSinceLastStep: 2,
        inWindow: true,
      )!;
      expect(alone.ruleId, CutDownSafetyRuleIds.lithiumCaffeine);
      expect(alone.messageKey, CutDownSafetyMessages.lithiumShakingSeeSoon);
    });

    test('a bit more shaky after vomiting or diarrhoea on lithium is the lithium 112 rule', () {
      final f = headacheFinding(
        answer: HeadacheAnswer.fine,
        redFlags: {RedFlag.lithiumShakingMild, RedFlag.lithiumVomitingOrDiarrhoea},
        pregnantOrPostpartum: false,
        maoi: false,
        lithium: true,
        age: 40,
        daysSinceLastStep: 2,
        inWindow: true,
      )!;
      expect(f.level, Urgency.emergency);
      expect(f.ruleId, CutDownSafetyRuleIds.lithiumCaffeine);
      expect(f.trigger, 'lithium-shaking-after-vomiting');
    });

    test("mostUrgent picks phase 6's lithium-toxicity 112 over phase 8's lithium shaking", () {
      final shaking = headacheFinding(
        answer: HeadacheAnswer.fine,
        redFlags: {RedFlag.lithiumShakingMild},
        pregnantOrPostpartum: false,
        maoi: false,
        lithium: true,
        age: 40,
        daysSinceLastStep: 2,
        inWindow: true,
      )!;
      final phase6 = mentalHealthFindings(
        answers: const MentalHealthAnswers(vomitingOrDiarrhoea: true, coarseTremor: true),
        medicines: ['Priadel 400'],
      );
      final best = mostUrgent([shaking, ...phase6])!;
      expect(best.level, Urgency.emergency);
      expect(best.trigger, 'lithium-toxicity-signs');
    });

    test('every cut-down message has English and Romanian copy, and no number', () {
      for (final key in [
        CutDownSafetyMessages.headacheSeeSoon,
        CutDownSafetyMessages.lithiumShakingSeeSoon,
        CutDownSafetyMessages.headacheAskGp,
        CutDownSafetyMessages.headacheNotUsualPattern,
        CutDownSafetyMessages.headacheNewMedicine,
      ]) {
        final copy = cutDownSafetyCopy[key]!;
        for (final text in [copy.en, copy.ro]) {
          expect(text, isNotEmpty);
          // The one number allowed is ICHD-3 8.2's "10 or more days a month"
          // (headache-check.md L11): no dose, no percentage.
          final rest = text.replaceAll('10 or more days a month', '').replaceAll('10 sau mai multe zile pe lună', '');
          expect(RegExp(r'\d').hasMatch(rest), isFalse, reason: text);
        }
      }
    });
  });

  group('5. adaptation and cut-down', () {
    Adaptation lowPeriod(Profile p) => Adaptation.resolve(
      profile: p,
      gates: SafetyGates.of(p, _today),
      state: ApproachState({
        Condition.depression: ApproachChoice(
          startedOn: addDays(_today, -30),
          answers: InsideAnswers(appetite: Appetite.same, lowPeriodSince: addDays(_today, -2)),
        ),
      }),
      enabled: {Condition.depression},
      today: _today,
    );

    test('none (the family build) changes nothing', () {
      final p = _adult();
      for (final kind in CutDownKind.values) {
        final a = _access(p, kind);
        final none = _access(p, kind, adaptation: Adaptation.none(SafetyGates.of(p, _today)));
        expect(none.form, a.form);
        expect(none.flags, a.flags);
        expect(none.notes, a.notes);
      }
    });

    test('a low period (D1 noNewGoals) holds steps, never loosens', () {
      final p = _adult(conditions: {Condition.depression});
      final adaptation = lowPeriod(p);
      expect(adaptation.dimensions.goal.pace, GoalPace.noNewGoals);
      for (final kind in CutDownKind.values) {
        final a = _access(p, kind);
        final held = _access(p, kind, adaptation: adaptation);
        expect(held.has(CutDownFlag.approachHoldsSteps), isTrue, reason: kind.name);
        expect(held.has(CutDownFlag.noStopOne), isTrue, reason: kind.name);
        expect(held.stepsHeld, isTrue, reason: kind.name);
        expect(held.flags, containsAll(a.flags), reason: kind.name);
        expect(held.form.index, greaterThanOrEqualTo(a.form.index), reason: kind.name);
      }
    });

    test('foodRangeEffect: never trigger-food distance under the eating-disorder gate', () {
      final screens = <EatingScreen?>[
        null,
        _screen(),
        _screen(positive: true),
        _screen(history: EatingDisorderHistory.yes),
        _screen(history: EatingDisorderHistory.ratherNotSay),
      ];
      for (final screen in screens) {
        for (final binge in BingeScreen.values) {
          for (final conditions in [
            <Condition>{},
            {Condition.bingeEating},
          ]) {
            final p = _adult(screen: screen, screened: screen != null, conditions: conditions);
            // The stored value the gates and the eligibility both read (SG-21).
            final stored = _withBinge(p, binge);
            final gates = SafetyGates.of(stored, _today);
            for (final kind in CutDownKind.values) {
              final a = _access(p, kind, binge: binge);
              final ed =
                  eatingDisorderGateOn(gates) ||
                  conditions.isNotEmpty ||
                  stored.eatingScreen?.binge == BingeScreen.positive;
              if (ed) {
                expect(a.foodRangeEffect.triggerFoodDistance, isFalse, reason: '$screen $binge $kind');
                expect(a.eatingDisorderGate, isTrue);
              }
              if (kind == CutDownKind.caffeine) expect(a.foodRangeEffect.triggerFoodDistance, isFalse);
              final combined = FoodRangeDimension.combine([a.foodRangeEffect], eatingDisorderGate: ed);
              if (ed) expect(combined.triggerFoodDistance, isFalse);
            }
          }
        }
      }
    });

    test('a negative gate allows distance for sweets', () {
      final a = _access(_adult(), CutDownKind.sweets);
      expect(a.foodRangeEffect.triggerFoodDistance, isTrue);
    });
  });

  group('"Yes, and my doctor knows" covers only what it was given for (0003 part 6)', () {
    CutDownAccess caffeineAccess(Profile p, CaffeineMedicineAnswer? answer, {bool doctorKnows = false}) =>
        CutDownAccess.of(
          profile: _withBinge(p, BingeScreen.negative),
          gates: SafetyGates.of(_withBinge(p, BingeScreen.negative), _today),
          kind: CutDownKind.caffeine,
          lostControlDates: const [],
          doctorKnows: doctorKnows,
          today: _today,
          medicineAnswer: answer,
        );

    test('the answer alone covers the classes it stands for', () {
      final unknown = _adult().copyWith(noMedicines: false);
      expect(caffeineAccess(unknown, CaffeineMedicineAnswer.yes).form, CutDownForm.waitsForDoctor);
      expect(caffeineAccess(unknown, CaffeineMedicineAnswer.yesDoctorKnows).form, isNot(CutDownForm.waitsForDoctor));
    });

    test('a doctor-first medicine typed later waits again, whatever the answer', () {
      final theophylline = _adult(medicines: ['Teofilină']);
      expect(typedDoctorFirstClasses(theophylline), {MedicineClass.theophylline});
      for (final answer in CaffeineMedicineAnswer.values) {
        expect(caffeineAccess(theophylline, answer).form, CutDownForm.waitsForDoctor, reason: answer.name);
        expect(
          caffeineAccess(theophylline, answer, doctorKnows: true).form,
          isNot(CutDownForm.waitsForDoctor),
          reason: answer.name,
        );
      }
    });

    test('no consent: no typed class, so only the answer counts', () {
      final p = _adult(medicines: ['Lithium']).copyWith(consent: const Consent(body: true));
      expect(typedDoctorFirstClasses(p), isEmpty);
    });
  });

  group('lithium during a sudden rise (0003 part 2.1)', () {
    test('on lithium the rise warning is on', () {
      final a = _access(_adult(medicines: ['Priadel']), CutDownKind.caffeine);
      expect(a.notes, contains(CutDownNote.riseWarning));
      expect(a.lithium, isTrue);
    });
  });
}

/// The union of every wave-1 approach's banned words: every change effect
/// of every approach, combined as D8 combines them.
ToneDimension _allWave1Tone() => ToneDimension.combine([
  for (final approach in wave1Approaches)
    for (final change in approach.changes) change.effectFor(const InsideAnswers()).tone,
]);

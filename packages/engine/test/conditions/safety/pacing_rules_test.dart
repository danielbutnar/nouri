import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  const any = [
    DietitianNoteAnswers(losingWeightWithoutTrying: true),
    DietitianNoteAnswers(gainingWeight: true),
    DietitianNoteAnswers(restrictiveDiet: true),
    DietitianNoteAnswers(houseboundMostDays: true),
  ];

  test('level 1 "a dietitian who knows ME/CFS" for ME/CFS, both and unanswered', () {
    for (final which in [PainOrFatigue.meCfs, PainOrFatigue.both, null]) {
      for (final answers in any) {
        final f = mecfsDietitianNote(reportedChronicPainOrMeCfs: true, painOrFatigue: which, answers: answers);
        expect(f, isNotNull, reason: '$which');
        expect(f!.level, Urgency.askDoctor);
        expect(f.ruleId, SafetyRuleIds.mecfsDietitianNote);
        expect(f.messageKey, SafetyMessages.mecfsDietitian);
      }
    }
  });

  test('never for chronic pain only', () {
    for (final answers in any) {
      expect(
        mecfsDietitianNote(
          reportedChronicPainOrMeCfs: true,
          painOrFatigue: PainOrFatigue.chronicPain,
          answers: answers,
        ),
        isNull,
      );
    }
    expect(meCfsRulesApplyTo(PainOrFatigue.chronicPain), isFalse);
    expect(meCfsRulesApplyTo(null), isTrue);
  });

  test('nothing without the reported condition or without an answer', () {
    expect(
      mecfsDietitianNote(reportedChronicPainOrMeCfs: false, painOrFatigue: PainOrFatigue.meCfs, answers: any.first),
      isNull,
    );
    expect(mecfsDietitianNote(reportedChronicPainOrMeCfs: true, painOrFatigue: PainOrFatigue.meCfs), isNull);
  });

  // Review fix: unintended loss over the GLIM thresholds stays level 2 (the
  // spec's `mecfs-dietitian-note` row; pain-fatigue.md "ME/CFS approach"
  // rule 9). Before the fix the note took no weights and answered any
  // unintended loss with the level-1 dietitian line only.
  group('unintended loss over GLIM stays level 2', () {
    final today = DateTime.utc(2026, 12, 17);
    final overGlim = [WeightLog(today.subtract(const Duration(days: 60)), 70), WeightLog(today, 65)];
    final underGlim = [WeightLog(today.subtract(const Duration(days: 60)), 70), WeightLog(today, 68)];
    const losing = DietitianNoteAnswers(losingWeightWithoutTrying: true);

    test('the person says the loss is unintended and the logs pass GLIM: see a doctor soon', () {
      for (final which in [PainOrFatigue.meCfs, PainOrFatigue.both, null]) {
        final f = mecfsDietitianNote(
          reportedChronicPainOrMeCfs: true,
          painOrFatigue: which,
          answers: losing,
          weights: overGlim,
        )!;
        expect(f.level, Urgency.seeDoctorSoon, reason: '$which');
        expect(f.messageKey, SafetyMessages.unintendedLossSeeSoon);
        expect(f.trigger, 'unintended-loss-over-glim');
      }
    });

    test('under GLIM, or a loss the person did not call unintended: the level-1 note as before', () {
      expect(
        mecfsDietitianNote(
          reportedChronicPainOrMeCfs: true,
          painOrFatigue: PainOrFatigue.meCfs,
          answers: losing,
          weights: underGlim,
        )!.level,
        Urgency.askDoctor,
      );
      expect(
        mecfsDietitianNote(
          reportedChronicPainOrMeCfs: true,
          painOrFatigue: PainOrFatigue.meCfs,
          answers: const DietitianNoteAnswers(houseboundMostDays: true),
          weights: overGlim,
        )!.level,
        Urgency.askDoctor,
      );
    });
  });
}

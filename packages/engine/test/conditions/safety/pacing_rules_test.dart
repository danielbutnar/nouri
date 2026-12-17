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
}

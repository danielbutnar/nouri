import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('PHQ-2 and GAD-2 (positive at 3 or more)', () {
    test('cut-off at 3', () {
      expect(Phq2(0, 0).positive, isFalse);
      expect(Phq2(1, 1).positive, isFalse);
      expect(Phq2(2, 1).positive, isTrue);
      expect(Phq2(0, 3).positive, isTrue);
      expect(Gad2(1, 1).positive, isFalse);
      expect(Gad2(1, 2).positive, isTrue);
      expect(Gad2(3, 3).positive, isTrue);
    });

    test('answers outside 0–3 are refused', () {
      expect(() => Phq2(4, 0), throwsRangeError);
      expect(() => Gad2(0, -1), throwsRangeError);
    });

    test('the published wording and four answers', () {
      expect(phq2Items, hasLength(2));
      expect(gad2Items, hasLength(2));
      expect(frequencyAnswers, hasLength(4));
      expect(romanianScreensValidated, isFalse);
    });

    test('a result keeps only the date and the gate', () {
      final on = DateTime.utc(2026, 12, 16);
      expect(Phq2(3, 0).result(on), ScreenResult(takenOn: on, positive: true));
    });
  });

  group('AUDIT-C cut-offs by sex ([X3])', () {
    test('men at 5 or more, women at 4 or more', () {
      expect(AuditC(2, 1, 1).positiveFor(Sex.male), isFalse);
      expect(AuditC(2, 2, 1).positiveFor(Sex.male), isTrue);
      expect(AuditC(2, 1, 1).positiveFor(Sex.female), isTrue);
      expect(AuditC(1, 1, 1).positiveFor(Sex.female), isFalse);
    });

    test('unknown sex uses the lower, more protective cut-off', () {
      expect(AuditC(2, 1, 1).positiveFor(null), isTrue);
      expect(AuditC(2, 1, 1).positiveFor(Sex.other), isTrue);
    });

    test('"other" uses the reference sex the person chose', () {
      expect(AuditC(2, 1, 1).positiveFor(Sex.other, referenceSex: Sex.male), isFalse);
      expect(AuditC(2, 1, 1).positiveFor(Sex.other, referenceSex: Sex.female), isTrue);
      expect(AuditC(3, 1, 1).positiveFor(Sex.other, referenceSex: Sex.male), isTrue);
    });

    test('answers outside 0–4 are refused', () {
      expect(() => AuditC(5, 0, 0), throwsRangeError);
      expect(auditCItems, hasLength(3));
      for (final item in auditCItems) {
        expect(item.answers, hasLength(5));
      }
    });
  });
}

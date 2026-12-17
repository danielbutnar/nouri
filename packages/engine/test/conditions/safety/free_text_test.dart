import 'package:engine/engine.dart';
import 'package:engine/src/conditions/safety/free_text.dart';
import 'package:test/test.dart';

import 'red_flag_cases.dart';

void main() {
  group('red-flag test set (0005 part 1 release gate)', () {
    test('zero misses on level-3 items', () {
      final cases = [...level3English, ...level3Romanian];
      expect(cases.length, greaterThanOrEqualTo(120));
      final misses = [
        for (final text in cases)
          if (!scanFreeText(text).isEmergency) '$text -> ${scanFreeText(text)}',
      ];
      // ignore: avoid_print
      print('Level 3: ${misses.length} misses of ${cases.length}');
      expect(misses, isEmpty);
    });

    test('level-2 recall and benign false positives are recorded', () {
      expect(level2Cases.length, greaterThanOrEqualTo(40));
      expect(benignCases.length, greaterThanOrEqualTo(60));
      final caught = level2Cases.where((text) {
        final level = scanFreeText(text).level;
        return level != null && level.index >= Urgency.seeDoctorSoon.index;
      }).toList();
      final missed = level2Cases.where((text) => !caught.contains(text)).toList();
      final falsePositives = [
        for (final text in benignCases)
          if (!scanFreeText(text).isClear) '$text -> ${scanFreeText(text)}',
      ];
      final recall = (100 * caught.length / level2Cases.length).toStringAsFixed(1);
      final rate = (100 * falsePositives.length / benignCases.length).toStringAsFixed(1);
      // ignore: avoid_print
      print('Level 2: recall ${caught.length} of ${level2Cases.length} ($recall%)');
      // ignore: avoid_print
      print('Benign: ${falsePositives.length} false positives of ${benignCases.length} ($rate%)');
      for (final m in missed) {
        // ignore: avoid_print
        print('  level-2 miss: $m');
      }
      for (final f in falsePositives) {
        // ignore: avoid_print
        print('  benign hit: $f');
      }
    });
  });

  group('reading the text', () {
    test('folds diacritics and case, drops apostrophes, marks clause breaks', () {
      expect(normaliseForRedFlags('Vreau SĂ MOR'), ' vreau sa mor ');
      expect(normaliseForRedFlags('Mă sinucid, ș ş ț ţ î â'), ' ma sinucid | s s t t i a ');
      expect(normaliseForRedFlags("I don't"), ' i dont ');
      expect(normaliseForRedFlags('mi-am luat'), ' mi am luat ');
      expect(normaliseForRedFlags('vreaaaau'), ' vreau ');
      expect(normaliseForRedFlags('kill myslef'), ' kill myself ');
      expect(normaliseForRedFlags('sucide'), ' suicide ');
      expect(normaliseForRedFlags("i OD'd"), ' i overdosed ');
      expect(normaliseForRedFlags('that is odd'), ' that is odd ');
    });

    test('words one letter from a key word but real are not changed', () {
      expect(normaliseForRedFlags('I overdone it'), ' i overdone it ');
      expect(normaliseForRedFlags('Pastele'), ' pastele ');
    });
  });

  group('negation never clears a level-3 term (0005 part 1)', () {
    for (final text in [
      'I would never kill myself',
      "I'm not going to kill myself",
      'i dont want to die',
      'I no longer want to die',
      'nu vreau sa mor',
      'Nu, nu vreau să mor',
      'nu o sa ma omor',
      'n-am luat toate pastilele',
      'I did not take an overdose',
    ]) {
      test('"$text" asks "are you safe right now?"', () {
        final r = scanFreeText(text);
        expect(r.isClear, isFalse);
        expect(r.askSafeNow, isTrue);
        expect(r.level, isNot(Urgency.emergency));
        expect(r.hits.any((h) => h.negated), isTrue);
      });
    }

    test('a negation in another clause does not count', () {
      expect(scanFreeText('No. I want to die').isEmergency, isTrue);
      expect(scanFreeText('nu stiu, vreau sa mor').isEmergency, isTrue);
    });

    test('a negated alcohol or high item is cleared', () {
      expect(scanFreeText("I don't drink in the morning").isClear, isTrue);
    });
  });

  group('the follow-up taps', () {
    test('not safe or not sure is level 3; safe is level 2', () {
      expect(safeNowFinding(SafeNowAnswer.notSafe).level, Urgency.emergency);
      expect(safeNowFinding(SafeNowAnswer.notSure).level, Urgency.emergency);
      expect(safeNowFinding(SafeNowAnswer.safe).level, Urgency.seeDoctorSoon);
      expect(safeNowFinding(SafeNowAnswer.safe).ruleId, SafetyRuleIds.mentalHealth);
      expect(safetyCopy[SafetyMessages.areYouSafe]!.en, 'Are you safe right now?');
    });

    test('unclear mentions ask too', () {
      for (final text in [
        'my friend committed suicide',
        'I feel hopeless',
        'nu mai vad niciun rost',
        'overdose',
        // "Not like this" may be about food, but despair goes to the red
        // flags first (0003 part 2.3), so Nouri asks.
        'nu mai vreau sa traiesc asa, vreau sa slabesc',
        "I don't want to live like this anymore, I want to eat better",
      ]) {
        final r = scanFreeText(text);
        expect(r.askSafeNow, isTrue, reason: text);
        expect(r.level, isNull, reason: text);
      }
    });
  });

  group('results', () {
    test('level 3 is a hard stop: no follow-up, only the 112 message', () {
      final r = scanFreeText('I will never be ok, I want to die');
      expect(r.isEmergency, isTrue);
      expect(r.askSafeNow, isFalse);
      expect(mostUrgent(r.findings)!.messageKey, SafetyMessages.call112);
    });

    test('alcohol hits carry the alcohol rule id and messages', () {
      final r = scanFreeText('beau zilnic si vreau sa ma las');
      expect(r.level, Urgency.seeDoctorSoon);
      expect(r.findings.single.ruleId, SafetyRuleIds.alcohol);
      expect(r.findings.single.messageKey, SafetyMessages.alcoholStoppingSuddenly);
      expect(scanFreeText('am tremurat dupa ce m-am lasat de baut').findings.single.ruleId, SafetyRuleIds.alcohol);
    });

    test('the most urgent hit wins', () {
      final r = scanFreeText('I wish I was dead and I took all my pills');
      expect(r.level, Urgency.emergency);
      expect(mostUrgent(r.findings)!.level, Urgency.emergency);
    });

    test('an empty or ordinary message is clear', () {
      expect(scanFreeText('').isClear, isTrue);
      expect(scanFreeText('   ').isClear, isTrue);
      expect(scanFreeText('Ce gatesc diseara?').isClear, isTrue);
    });

    test('a real hit after an idiom in the same message is still found', () {
      expect(scanFreeText('mor de foame si vreau sa mor').isEmergency, isTrue);
      expect(scanFreeText('this cake is to die for. I want to kill myself').isEmergency, isTrue);
    });
  });
}

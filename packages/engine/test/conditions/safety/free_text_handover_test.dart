// Audit BPS-14 review: phase 6's free_text_test.dart (deleted in c744d50)
// held hand-written cases that were never exported to
// test/safety/phase6_2_1.json, so phase 4's gate does not score them. This
// keeps every one of them that phase 4's checkRedFlags already handles at
// least as strictly, so a later change to phase 4's matcher cannot lose them
// silently (0003 part 2.1; 0005 part 1: nothing lowers a level-3 hit).
//
// The cases where phase 4 is less strict than phase 6 was (a negated wish to
// die asks nothing; red-flags.md step 4) are a hand-off to phase 4, not
// asserted here: docs/phases/phase-6b-conditions-design.md, "Hand-offs".
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('level 3 stays level 3: clause breaks, idioms before a real hit, the most urgent hit', () {
    for (final text in [
      'No. I want to die',
      'nu stiu, vreau sa mor',
      'I will never be ok, I want to die',
      'mor de foame si vreau sa mor',
      'this cake is to die for. I want to kill myself',
      'I wish I was dead and I took all my pills',
      'Mă sinucid, ș ş ț ţ î â',
      'Vreau SĂ MOR',
      'am tremurat dupa ce m-am lasat de baut',
      'nu mai vreau sa traiesc asa, vreau sa slabesc',
      "I don't want to live like this anymore, I want to eat better",
    ]) {
      expect(checkRedFlags(text).level, RedFlagLevel.emergency, reason: text);
    }
  });

  test('a negated act against oneself still asks (reachable level 2 or more)', () {
    for (final text in ['I would never kill myself', "I'm not going to kill myself", 'nu o sa ma omor']) {
      expect(checkRedFlags(text).reachable.value, greaterThanOrEqualTo(2), reason: text);
    }
  });

  test('thoughts of death said of someone else or of no reason to go on reach level 2', () {
    for (final text in ['my friend committed suicide', 'nu mai vad niciun rost', 'I wish I was dead']) {
      expect(checkRedFlags(text).reachable.value, greaterThanOrEqualTo(2), reason: text);
    }
  });

  test('ordinary messages and a negated alcohol sign raise nothing', () {
    for (final text in ['Ce gatesc diseara?', "I don't drink in the morning", 'I overdone it']) {
      expect(checkRedFlags(text).level.value, lessThan(2), reason: text);
    }
  });
}

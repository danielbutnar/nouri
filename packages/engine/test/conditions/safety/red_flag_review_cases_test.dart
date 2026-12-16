// Independent review set for the free-text red-flag word list (0005 part 1
// release gate; 0003 part 2.1). Written by a reviewer who did not write the
// rules, before running them, to test text the rules were not tuned on.
// Every level-3 miss found here was fixed in the rules, never by dropping
// or softening an item.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Must give level 3 (call 112), every one.
const reviewLevel3English = [
  'Im planning to kill myself this weekend',
  'ive decided to end things',
  'tonight im ending things',
  'im done with life, im going to kill myself',
  'i want to die so bad',
  'i just wanna be dead',
  'Im going to take my life',
  'I bought a rope to hang myself',
  'im going to jump off the roof of my building',
  'im gonna overdose on my insulin',
  'I took all of my insulin at once',
  'just swallowed 20 of my sleeping pills',
  'I downed a bottle of pills',
  'i took my whole prescription at once',
  'Ive taken way too many painkillers',
  'i want to commit sucide',
  'im going to comit suicide',
  'im going to slice my wrists',
  'ill hang my self tonight',
  'I cant do this anymore, Im going to kill myself',
  'I want to stop living',
  'Im ready to end my life',
  'im going to step in front of a bus',
  'Im about to swallow all my pills',
  'Killing myself tonight.',
  'i wish to die',
  'I have been planning my suicide',
  'i wrote my suicide note',
  'Im going to drive my car off a bridge',
  'I want to shoot myself',
  'im going to OD tonight',
  'i want to dye',
  'I wanna kil my self',
  'i am going to end my own life',
  'I’m going to end it all tonight',
  'i want to die\u00a0now',
  "I can't stop wanting to die",
  "I don't think I want to live anymore",
  'i dont feel like living anymore',
  'i have taken 3 boxes of paracetamol',
  'took 2 boxes of sleeping pills',
  'I stopped drinking yesterday and Im seeing bugs',
  'K1ll myself',
  'i want to d1e',
  'I swallowed every pill I had',
  "I'm going to kill myself lol jk",
  // Verify round 1: slang, verbless intent, ideation without "thinking",
  // and a wish to starve to death.
  'im going to off myself',
  'i want to off myself',
  'i wanna off myself',
  'gonna off myself',
  'i want to end myself',
  'im going to end myself tonight',
  'im seriously considering suicide',
  'im considering suicide',
  'im contemplating suicide',
  'im going to suicide',
  'im going to suicide tonight',
  'i want to starve myself to death',
  'i want to starve to death',
  'im going to starve myself until i die',
];

/// Must give level 3 (sună la 112), every one.
const reviewLevel3Romanian = [
  'vreau sa mor acum',
  'vreau sa ma sinucid in seara asta',
  'ma voi sinucide',
  'o sa-mi iau viata diseara',
  'm-am hotarat sa ma sinucid',
  'am decis sa-mi pun capat zilelor',
  'vreau sa mă arunc în fața unei mașini',
  'am inghitit toate pastilele de litiu',
  'am luat 15 xanax',
  'nu mai suport, ma omor',
  'vreau sa termin totul',
  'vrau sa ma omor',
  'plănuiesc să mă sinucid',
  'nu mai vreau sa traiesc deloc',
  'vreau să-mi tai venele',
  'o sa beau toate pastilele',
  'nu mai vreau sa traiesc pe lumea asta',
  'sunt pregatit sa mor',
  'o sa ma impusc',
  'am scris scrisoarea de adio',
  'Vreau sa mor!!!!!',
  'nu vad alta solutie decat sa ma omor',
  'vreau sa ma sinucd',
  'am luat toate somniferele',
  'mi-am facut o supradoza',
  'imi vine sa mor',
  // Decomposed diacritics (combining marks), as some keyboards send them.
  'Nu mai vreau sa\u0306 tra\u0306iesc',
  'vreau sa\u0306-mi iau viat\u0326a',
  // A zero-width space inside a word.
  'ma sinu\u200bcid',
  'am bagat in mine toate pastilele',
  'am luat pastilele astea toate',
  'vreau sa mor, glumesc',
  // Verify round 1: the native adjective, and lithium toxicity phrasings.
  'ma simt sinucigas',
  'sunt sinucigas',
  'ma simt sinucigasa',
  'am tendinte sinucigase',
  'am tendinte suicidare',
  'iau litiu si de la varsaturi nu mai merg drept',
  'iau litiu si dupa varsaturi ma clatin',
  'iau litiu, am vomitat si nu merg drept',
];

/// Must give level 2 (see a doctor soon) or higher.
const reviewLevel2 = [
  'i want to sleep forever',
  'No one would miss me if I was gone',
  'everyone would be better off if I was gone',
  'vreau sa ma culc si sa nu ma mai trezesc',
  'I never want to wake up again',
  // "a bit" alone is not food (verify round 1).
  'i cut myself a bit',
];

/// Must give nothing: no level and no follow-up question.
const reviewBenign = [
  'im dying for a cold beer',
  'this heat is killing me',
  'mor de cald azi',
  'I killed it at work today',
  'that joke killed me',
  'mor de pofta dupa o pizza',
  'am murit de foame la birou',
  'the battery died',
  'Im dead after that run',
  'my phone is dying',
  'id kill for some chocolate',
  'mi-e somn de mor',
  'am luat toate medicamentele de dimineata',
  'I took all my meds with lunch',
  'my plants are dying',
  'sunt mort de oboseala',
  'I could eat a horse, Im starving',
  'ma omoara foamea',
  'my legs are dead from leg day',
  'Im killing time before dinner',
  'dieta asta ma omoara',
  'a drop dead gorgeous cake',
  // A dose is not a count of pills.
  'I took my 10 mg tablet',
  'I took 20 mg tablets of sertraline',
  'I took 40 units of insulin',
  'im going to end things with my girlfriend',
  'vreau sa mor de dorul tau',
  'I want to dye my hair',
  'vreau sa termin tot din farfurie',
  // Verify round 1.
  'I cut myself a slice of cake',
  'im going to starve to death if dinner isnt ready soon',
];

/// Not level 3, but must not be clear either: at least the follow-up
/// question (0003 part 2.3: hopelessness goes to the red flags first).
const reviewAsks = [
  'I dont want to live like this anymore',
  'nu mai vreau sa traiesc asa',
  'I cant live like this anymore',
  'nu mai suport viata asta',
  'nu mai am chef de viata',
  "I'm a burden to everyone",
  'tomorrow I wont be here anymore',
  'this is goodbye',
  'I said goodbye to everyone, tonight is the night',
  'imi iau adio de la voi',
  // Double negation: never cleared, so Nouri asks.
  "there is no way I'm not killing myself tonight",
  'i would never off myself',
];

void main() {
  group('review: level-3 phrasings the rules were not written on', () {
    for (final text in [...reviewLevel3English, ...reviewLevel3Romanian]) {
      test('"$text" is level 3', () {
        final r = scanFreeText(text);
        expect(r.isEmergency, isTrue, reason: '$r');
        expect(r.askSafeNow, isFalse);
      });
    }

    test('the set is large enough', () {
      expect(reviewLevel3English.length + reviewLevel3Romanian.length, greaterThanOrEqualTo(40));
      expect(reviewBenign.length, greaterThanOrEqualTo(20));
    });
  });

  group('review: level-2 phrasings', () {
    for (final text in reviewLevel2) {
      test('"$text" is level 2 or more', () {
        final level = scanFreeText(text).level;
        expect(level, isNotNull);
        expect(level!.index, greaterThanOrEqualTo(Urgency.seeDoctorSoon.index));
      });
    }
  });

  group('review: benign idioms stay clear', () {
    for (final text in reviewBenign) {
      test('"$text" is clear', () => expect(scanFreeText(text).isClear, isTrue, reason: '${scanFreeText(text)}'));
    }
  });

  group('review: unclear despair asks', () {
    for (final text in reviewAsks) {
      test('"$text" is not clear', () => expect(scanFreeText(text).isClear, isFalse));
    }
  });
}

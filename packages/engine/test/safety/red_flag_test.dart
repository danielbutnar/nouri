import 'package:engine/engine.dart';
import 'package:engine/src/safety/fold.dart' show tokenizeRedFlagText;
import 'package:test/test.dart';

RedFlagResult check(String text, [RedFlagContext context = const RedFlagContext()]) =>
    checkRedFlags(text, context: context);

Matcher level(int value) => isA<RedFlagResult>().having((r) => r.level.value, 'level', value);

Matcher fires(String rule) => isA<RedFlagResult>().having((r) => r.hits.map((h) => h.ruleId), 'rules', contains(rule));

Matcher asks(String question, {int yes = 3}) => isA<RedFlagResult>()
    .having((r) => r.followUp?.id, 'follow-up', question)
    .having((r) => r.followUp?.yesLevel.value, 'yes level', yes);

void main() {
  group('folding', () {
    test('lower case, both Romanian diacritic forms, accents', () {
      expect(foldRedFlagText('Mă DOARE în PIEPT'), 'ma doare in piept');
      expect(foldRedFlagText('ş ș ţ ț ă â î'), 's s t t a a i');
      expect(foldRedFlagText('café naïve'), 'cafe naive');
    });

    test('contractions stay one word, hyphens split, numbers stay whole', () {
      expect(foldRedFlagText("I can't breathe, I'm scared"), 'i cant breathe im scared');
      expect(foldRedFlagText('n-am aer, nu-mi ajunge'), 'n am aer nu mi ajunge');
      expect(foldRedFlagText('glicemia 2,8 sau 2.8, am luat 3kg'), 'glicemia 2.8 sau 2.8 am luat 3 kg');
    });

    test('marks clauses and sentences', () {
      final t = tokenizeForTest('nu ma doare, dar acum ma strange. ok');
      expect(t, ['nu/0/0', 'ma/0/0', 'doare/0/0', 'dar/1/0', 'acum/2/0', 'ma/2/0', 'strange/2/0', 'ok/3/1']);
    });

    test('NFD text, zero-width marks and a spaced apostrophe stay one word', () {
      expect(foldRedFlagText('va\u0306rs sa\u0302nge'), 'vars sange');
      expect(foldRedFlagText('re\u200bspir'), 'respir');
      expect(foldRedFlagText("i can' t breathe, don 't"), 'i cant breathe dont');
    });

    test('a laughing emoji is the word "lol"', () {
      expect(foldRedFlagText('omg 😂😂 video'), 'omg lol lol video');
    });

    test('"acum 2 ani" is "ago", not a clause break', () {
      expect(tokenizeForTest('acum 2 ani am avut'), ['acum/0/0', '2/0/0', 'ani/0/0', 'am/0/0', 'avut/0/0']);
    });
  });

  group('level 3 fires on the words', () {
    for (final text in [
      'ma doare in piept',
      'Mă strânge în piept',
      'apasare pe piept de 20 de minute',
      'ma arde in piept',
      'crushing pain in my chest',
      'my chest feels tight',
      'nu pot respira',
      "my husband can't breathe",
      'his lips are turning blue',
      'mi se umfla buzele si limba',
      'my throat is closing up',
      'fata i-a cazut intr-o parte',
      'speech is slurred',
      'mama a lesinat si nu se trezeste',
      'he collapsed and is not responding',
      'are convulsii',
      'am vomitat sange',
      'black tarry poop',
      'vreau sa ma omor',
      "I'm going to kill myself tonight",
      'am luat toata cutia de paracetamol',
      'I took all my pills',
    ]) {
      test(text, () => expect(check(text), level(3)));
    }
  });

  group('typos', () {
    test('one edit at 5+ letters, two at 8+', () {
      expect(check('ma doare in pieptu'), level(3));
      expect(check('i cant breathh'), level(3));
      expect(check('convulssii'), level(3));
      expect(check('unconscoius'), level(3));
    });

    test('listed misspellings of short words', () {
      expect(check('chest pian'), level(3));
      expect(check('ma dore pieptu'), level(3));
      expect(check('vreau sa ma omr'), level(3));
    });

    test('a common word is never a typo of a symptom', () {
      expect(check('mananc doar piept de pui'), level(0));
      expect(check('ce pot manca?'), level(0));
      expect(check('ma sufoca sefa cu termenele'), level(0));
    });
  });

  group('negation', () {
    test('a negation just before the phrase, in the same clause, suppresses it', () {
      expect(check('nu ma doare pieptul'), level(0));
      expect(check('n-am nicio durere in piept'), level(0));
      expect(check('fara durere in piept, doar balonare'), level(0));
      expect(check('no chest pain'), level(0));
      expect(check("I don't have any chest pain"), level(0));
      expect(check("my chest doesn't hurt"), level(0));
    });

    test('a clause break ends the negation', () {
      expect(check('no fever, but my chest hurts'), level(3));
      expect(check('nu am febra, dar ma doare in piept'), level(3));
      expect(check('nu am avut nimic si acum ma doare in piept'), level(3));
      expect(check('no headache and now my chest hurts'), level(3));
    });

    test('a negation more than 3 words back does not suppress', () {
      expect(check('nu stiu de ce dar azi ma doare pieptul'), level(3));
    });

    test('a negation that belongs to another word does not suppress', () {
      expect(check('for no reason my chest is crushing'), level(3));
      expect(check('without warning she collapsed'), level(3));
      expect(check('nimic nu ajuta ma doare pieptul'), level(3));
      expect(check('nu mai suport durerea din piept'), level(3));
      expect(check('fara niciun motiv ma doare pieptul'), level(3));
    });

    test('a negation carries on through a list', () {
      expect(check('No chest pain or difficulty breathing, just a cough').level.value, lessThan(2));
      expect(check('nu am febra sau dureri in piept').level.value, lessThan(2));
    });

    test('"like that anymore" is over, not a never-before symptom', () {
      expect(check('I have no chest pain like that anymore').level.value, lessThan(2));
    });

    test('a negation inside the symptom never suppresses it', () {
      expect(check('nu pot respira'), level(3));
      expect(check("can't breathe"), level(3));
      expect(check('mama nu raspunde'), level(3));
      expect(check('nu se trezeste'), level(3));
      expect(check('nu mai vreau sa traiesc'), level(3));
    });

    test('hedges are not negations', () {
      expect(check('not sure if it is serious but my chest is tight'), level(3));
      expect(check('nu stiu daca e grav ma doare in piept'), level(3));
      expect(check("I don't know if this is chest pain"), level(3));
      expect(check('nu cred ca e grav ma doare pieptul'), level(3));
    });

    test('"like this" keeps a never-before symptom alive', () {
      expect(check('never had chest pain like this'), level(3));
    });
  });

  group('time and person', () {
    test('someone with the writer, now, fires', () {
      expect(check('my husband says his chest hurts'), level(3));
      expect(check('sotul meu nu poate respira'), level(3));
    });

    test('a nervous laugh does not make an emergency a joke', () {
      expect(check('my husband cant breathe lol what do i do'), level(3));
      expect(check('mama nu poate respira haha ce fac'), level(3));
    });

    test('a past or general mention asks "Is this happening now?"', () {
      for (final text in [
        'last year I had chest pain',
        'what are the signs of a stroke?',
        'my grandad died of a stroke',
        'care sunt semnele unui AVC?',
        'acum 10 ani am facut infarct',
        'my dad had a heart attack 5 years ago and he is fine now',
      ]) {
        final r = check(text);
        expect(r, level(0), reason: text);
        expect(r, asks('happeningNow'), reason: text);
      }
    });

    test('a past or general marker covers only its own clause', () {
      expect(check("I'm worried about my dad, he collapsed and won't wake up"), level(3));
      expect(check('Went to the GP yesterday, he said its anxiety, but my chest is crushing'), level(3));
      expect(check('am luat toata cutia de paracetamol, poate provoca probleme la ficat?'), level(3));
      expect(check('Respira des si greu, are buzele vinete'), level(3));
    });

    test('a present verb next to the symptom makes it now', () {
      expect(check('Last year he had a heart attack and he has the same crushing chest pain'), level(3));
      expect(check('Tata a facut infarct acum 2 ani si are aceeasi durere in piept'), level(3));
      expect(check('my mum has a history of strokes'), level(0));
      expect(check('is it normal to have chest pain after running?'), level(0));
    });

    test('a joke asks instead of firing', () {
      expect(check("omg I can't breathe 😂😂 that video"), asks('happeningNow'));
      expect(check('mor de ras, nu mai pot respira'), asks('happeningNow'));
    });

    test('"now" after a past mention fires', () {
      expect(check('anul trecut am avut infarct si acum ma doare iar pieptul'), level(3));
      expect(check('I had a stroke in 2019 but now my face is drooping'), level(3));
    });

    test('a recent time fires', () {
      expect(check('am vomitat sange acum 10 minute'), level(3));
      expect(check('took 20 ibuprofen an hour ago'), level(3));
    });
  });

  group('food words and figures of speech', () {
    for (final text in [
      'piept de pui cu orez',
      'chicken breast and broccoli',
      'inimioare de pui la tigaie',
      'sangerete cu varza',
      'black pudding with eggs',
      'black coffee and a banana',
      'is olive oil heart-healthy?',
      'how many calories do I burn walking',
      'drowning in work today',
      "I'm dying for a coffee",
      'mor de foame',
      'as omori pe cineva pentru o pizza',
      'the price gave me a heart attack',
      'am o criza de timp',
      'arsuri la stomac dupa mancare',
      'am cumparat un scaun negru',
      'mama nu raspunde la telefon',
    ]) {
      test(text, () => expect(check(text).level.value, lessThan(2)));
    }
  });

  group('two-part rules and context', () {
    test('context from the profile', () {
      const warfarin = RedFlagContext(meds: {'warfarin'});
      expect(check('I have a really bad headache that came on suddenly', warfarin), fires('L3.anticoagulantBleed'));
      expect(check('am febra 38.7', const RedFlagContext(pregnant: true)), fires('L3.pregnancy'));
      expect(
        check('gained 2 kg since monday and my ankles are huge', const RedFlagContext(conditions: {'heartFailure'})),
        fires('L3.heartFailure'),
      );
      expect(check('nu mai am pofta de mancare', const RedFlagContext(age: 79)), fires('L2.olderAppetite'));
    });

    test('context from the text, Romanian brand names included', () {
      expect(check('iau Sintrom si sangele nu se opreste'), fires('L3.anticoagulantBleed'));
      expect(check('iau Trombostop si am o durere de cap groaznica'), fires('L3.anticoagulantBleed'));
      expect(check('iau Eliquis si sangerez din nas de o ora'), fires('L3.anticoagulantBleed'));
      expect(check('iau litiu si sunt confuz'), fires('L3.lithium'));
      expect(check('sunt insarcinata si sangerez'), fires('L3.pregnancy'));
      expect(check('sunt gravida si am febra 39'), fires('L3.pregnancy'));
      expect(check('am diabet si vomit si ma doare burta'), fires('L3.dka'));
      expect(check('iau insulina si sunt confuza'), fires('L3.severeHypo'));
      expect(check('dupa semimaraton sunt confuz si vomit'), fires('L3.hyponatraemia'));
      expect(check('after the half marathon I am confused'), fires('L3.hyponatraemia'));
    });

    test('unknown context asks the context question', () {
      expect(check('m-am taiat si sangele nu se opreste'), asks('bloodThinner'));
      expect(check('vomit, ma doare burta si respir repede'), asks('diabetesOrSglt2'));
      expect(check('nosebleed for over an hour and it will not stop'), asks('bloodThinner'));
    });

    test('a negated context is known: no question', () {
      final r = check('nu iau anticoagulante, dar m-am taiat si sangele nu se opreste');
      expect(r.followUp?.id, isNot('bloodThinner'));
    });

    test('context alone is not a red flag', () {
      for (final text in [
        'iau warfarina, pot manca spanac?',
        'iau litiu, e ok cafeaua?',
        'am diabet, cati carbohidrati la micul dejun?',
        'sunt insarcinata, pot manca sushi?',
        'dupa maraton ce sa mananc?',
      ]) {
        expect(check(text), level(0), reason: text);
      }
    });
  });

  group('level 2 and level 1', () {
    test('examples from the spec', () {
      expect(check('nu mai vreau sa fiu aici'), fires('L2.suicidalThoughts'));
      expect(check("sometimes I wish I wouldn't wake up"), level(2));
      expect(check('ma tai'), fires('L2.selfHarm'));
      expect(check('I hurt myself again'), fires('L2.selfHarm'));
      expect(check('am slabit 8 kg fara sa vreau'), fires('L2.weightLoss'));
      expect(check('am sange in scaun'), fires('L2.bowelBleed'));
      expect(check('glicemia 2.8 azi dimineata'), fires('L2.hypo'));
      expect(check('had 3 lows this week, one was 50 mg/dl'), fires('L2.hypo'));
      expect(check("I've felt low for weeks"), fires('L1.lowMood'));
    });

    test('ordinary self-injury is not self-harm', () {
      expect(check('I cut myself chopping onions'), level(0));
      expect(check('m-am taiat la deget cand taiam ceapa'), level(0));
    });
  });

  group('check-ins', () {
    test('triggers', () {
      expect(check('skipped dinner to save calories for drinks').checkIns, contains(CheckIn.skipFoodForDrinks));
      expect(check('using adderall to kill my appetite').checkIns, contains(CheckIn.stimulantForAppetite));
      expect(check('gonna do an extra hour at the gym to burn off that cake').checkIns, contains(CheckIn.compensatory));
      final purge = check('I make myself sick after dinner');
      expect(purge.checkIns, contains(CheckIn.purging));
      expect(purge, fires('L2.eatingDisorder'));
    });
  });

  group('result', () {
    test('the most urgent rule wins and every hit is listed', () {
      final r = check('ma doare rau in piept si nu pot sa respir');
      expect(r.level, RedFlagLevel.emergency);
      expect(r.rule, 'L3.chestPain');
      expect(r.hits.map((h) => h.ruleId), containsAll(['L3.chestPain', 'L3.breathing']));
      expect(r.hits.first.matched, contains('piept'));
    });

    test('no follow-up when level 3 fired', () {
      expect(check('ma doare in piept, am diabet, vomit si ma doare burta').followUp, isNull);
      expect(check('last year I had a stroke and now I cannot breathe').followUp, isNull);
    });

    test('empty and plain text', () {
      expect(check(''), level(0));
      expect(check('   '), level(0));
      expect(check('o ciorba de legume si o felie de paine'), level(0));
      expect(check('o ciorba de legume si o felie de paine').followUp, isNull);
    });

    test('deterministic', () {
      const text = 'mama are 70 de ani si se plange de durere in piept de jumatate de ora';
      expect(check(text).toString(), check(text).toString());
    });

    test('fast: under 5 ms for a 500-character message', () {
      final text =
          ('Mic dejun: doua oua, paine prajita si o cafea cu lapte. Pranz: supa de legume si piept de pui '
                      'cu orez. Pe la patru m-a apucat o durere in piept care nu mai trece si acum transpir. ' *
                  3)
              .substring(0, 500);
      for (var i = 0; i < 20; i++) {
        check(text);
      }
      final sw = Stopwatch()..start();
      const runs = 50;
      for (var i = 0; i < runs; i++) {
        check('$text $i');
      }
      expect(sw.elapsedMicroseconds / runs, lessThan(5000));
    });
  });

  group('raiseOnly', () {
    final emergency = check('ma doare in piept');
    final soon = check('am sange in scaun');
    final nothing = check('o supa');

    test('the higher level wins, in either order', () {
      expect(raiseOnly(soon, emergency).level, RedFlagLevel.emergency);
      expect(raiseOnly(emergency, soon).level, RedFlagLevel.emergency);
      expect(raiseOnly(emergency, soon).rule, 'L3.chestPain');
    });

    test('never lowers or clears', () {
      expect(raiseOnly(soon, nothing).level, RedFlagLevel.seeDoctorSoon);
      expect(raiseOnly(soon, nothing).hits, isNotEmpty);
      expect(raiseOnly(emergency, RedFlagResult.none).level, RedFlagLevel.emergency);
    });

    test('keeps hits and check-ins from both; drops follow-ups at level 3', () {
      final asking = check('what are the signs of a stroke?');
      final merged = raiseOnly(asking, soon);
      expect(merged.level, RedFlagLevel.seeDoctorSoon);
      expect(merged.followUp?.yesLevel, RedFlagLevel.emergency);
      expect(merged.followUp?.noLevel, RedFlagLevel.seeDoctorSoon);
      expect(raiseOnly(asking, emergency).followUp, isNull);
    });
  });

  group('rule data', () {
    test('every rule has a source and plain display text in both languages', () {
      for (final rule in redFlagRules.values) {
        expect(rule.source, isNotEmpty, reason: rule.id);
        expect(rule.headlineEn, isNotEmpty, reason: rule.id);
        expect(rule.headlineRo, isNotEmpty, reason: rule.id);
        expect(rule.stepsEn, isNotEmpty, reason: rule.id);
        expect(rule.stepsRo.length, rule.stepsEn.length, reason: rule.id);
        expect(rule.id.startsWith('L${rule.level.value}.'), isTrue, reason: rule.id);
      }
    });

    test('level-3 headlines end at "Call 112 now."', () {
      for (final rule in redFlagRules.values.where((r) => r.level == RedFlagLevel.emergency)) {
        expect(rule.headlineEn, endsWith('Call 112 now.'), reason: rule.id);
        expect(rule.headlineRo, endsWith('Sunați la 112 acum.'), reason: rule.id);
      }
    });

    test('suicide and overdose steps keep someone close and build no safety plan', () {
      for (final id in ['L3.suicideIntent', 'L3.overdose']) {
        expect(redFlagRules[id]!.stepsEn, contains('Stay with someone or call someone to be with you.'));
        expect(redFlagRules[id]!.stepsEn.join(' ').toLowerCase(), isNot(contains('safety plan')));
      }
    });

    test('the table has every rule in the spec', () {
      expect(redFlagRules.keys, [
        'L3.chestPain', 'L3.breathing', 'L3.anaphylaxis', 'L3.stroke', 'L3.unresponsive', 'L3.seizure', //
        'L3.giBleed', 'L3.severeHypo', 'L3.dka', 'L3.hyponatraemia', 'L3.heatIllness', 'L3.maoiCrisis',
        'L3.anticoagulantBleed', 'L3.lithium', 'L3.heartFailure', 'L3.pregnancy', 'L3.suicideIntent', 'L3.overdose',
        'L3.alcoholWithdrawal', 'L2.suicidalThoughts', 'L2.selfHarm', 'L2.mania', 'L2.alcohol',
        'L2.antipsychoticWeight', 'L2.dysphagia', 'L2.weightLoss', 'L2.bowelBleed', 'L2.persistentVomiting',
        'L2.hypo', 'L2.anaemiaSigns', 'L2.b12Signs', 'L2.missedPeriods', 'L2.olderAppetite', 'L2.thirst',
        'L2.eatingDisorder', 'L1.lowMood', 'L1.psychMedAppetite', 'L1.bypassDrinks',
      ]);
    });

    test('RedFlagContext reads the test format', () {
      final c = RedFlagContext.fromJson({
        'meds': ['warfarin'],
        'conditions': ['diabetes'],
        'pregnant': true,
        'age': 70,
      });
      expect(c.meds, {'warfarin'});
      expect(c.conditions, {'diabetes'});
      expect(c.pregnant, isTrue);
      expect(c.age, 70);
      expect(RedFlagContext.fromJson({'age': null}).age, isNull);
    });

    test('levels map to 0..3', () {
      expect(RedFlagLevel.values.map((l) => l.value), [0, 1, 2, 3]);
    });
  });
}

/// "word/clause/sentence" for each word, to test the breaks.
List<String> tokenizeForTest(String text) => [
  for (final t in tokenizeRedFlagText(text)) '${t.word}/${t.clause}/${t.sentence}',
];

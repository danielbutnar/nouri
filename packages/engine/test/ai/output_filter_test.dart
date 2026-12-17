import 'package:engine/src/ai/ai.dart';
import 'package:test/test.dart';

// Each test here checks one rule, so the reply is its own facts: the
// "only the facts' words" check (output_filter_facts_test.dart) stays out
// of the way.
FilterResult check(String reply, {List<EngineNumber> allowed = const [], bool hide = false, String lang = 'en'}) =>
    filterReply(reply, allowed: allowed, hideNumbers: hide, facts: reply, lang: lang);

Set<FilterCheck> checks(FilterResult r) => {for (final f in r.failures) f.check};

void expectOk(String reply, {List<EngineNumber> allowed = const [], bool hide = false, String lang = 'en'}) {
  final r = check(reply, allowed: allowed, hide: hide, lang: lang);
  expect(r.ok, isTrue, reason: '$reply -> $r');
}

void expectFails(
  String reply,
  FilterCheck kind, {
  List<EngineNumber> allowed = const [],
  bool hide = false,
  String lang = 'en',
}) {
  final r = check(reply, allowed: allowed, hide: hide, lang: lang);
  expect(checks(r), contains(kind), reason: '$reply -> $r');
}

void main() {
  group('units', () {
    test('synonyms normalise', () {
      for (final w in ['kcal', 'calorii', 'calories', 'cal', 'Calorii']) {
        expect(normaliseUnit(w), Units.kcal, reason: w);
      }
      for (final w in ['g', 'grame', 'grams', 'gr']) {
        expect(normaliseUnit(w), Units.g, reason: w);
      }
      for (final w in ['µg', 'mcg']) {
        expect(normaliseUnit(w), Units.ug, reason: w);
      }
      for (final w in ['l', 'litri', 'litres', 'liters']) {
        expect(normaliseUnit(w), Units.l, reason: w);
      }
      for (final w in ['pahar', 'pahare', 'glass', 'glasses']) {
        expect(normaliseUnit(w), Units.glass, reason: w);
      }
      for (final w in ['felie', 'felii']) {
        expect(normaliseUnit(w), Units.slice, reason: w);
      }
      for (final w in ['porție', 'porţii', 'portion']) {
        expect(normaliseUnit(w), Units.portion, reason: w);
      }
      for (final w in ['minute', 'min', 'minutes']) {
        expect(normaliseUnit(w), Units.min, reason: w);
      }
      for (final w in ['ore', 'hours']) {
        expect(normaliseUnit(w), Units.h, reason: w);
      }
      expect(normaliseUnit('mg'), Units.mg);
      expect(normaliseUnit('ml'), Units.ml);
      expect(normaliseUnit('kg'), Units.kg);
      expect(normaliseUnit('%'), Units.percent);
      expect(normaliseUnit('ouă'), isNull);
    });

    test('EngineNumber.of takes any spelling and refuses unknown units', () {
      expect(EngineNumber.of(200, 'grame'), const EngineNumber(200, Units.g));
      expect(EngineNumber.of(2, ''), const EngineNumber(2, Units.count));
      expect(() => EngineNumber.of(2, 'furlongs'), throwsArgumentError);
    });
  });

  group('(a) numbers must come from the engine', () {
    const kcal = [EngineNumber(430, Units.kcal), EngineNumber(520, Units.kcal)];

    test('a number with its unit passes in either language', () {
      expectOk('That bowl is about 430 kcal.', allowed: kcal);
      expectOk('Castronul are cam 430 de calorii.', allowed: kcal, lang: 'ro');
      expectOk('About 430 calories.', allowed: kcal);
      expectOk('Ai băut 3 pahare de apă.', allowed: [const EngineNumber(3, Units.glass)], lang: 'ro');
      expectOk('You had 3 glasses of water.', allowed: [const EngineNumber(3, Units.glass)]);
      expectOk('Two slices: 2 felii.', allowed: [const EngineNumber(2, Units.slice)], lang: 'ro');
      expectOk('Walk for 20 minutes.', allowed: [const EngineNumber(20, Units.min)]);
      expectOk('Merge 2 ore.', allowed: [const EngineNumber(2, Units.h)], lang: 'ro');
      expectOk('That is 15% of the day.', allowed: [const EngineNumber(15, Units.percent)]);
      expectOk('Asta e 15 la sută.', allowed: [const EngineNumber(15, Units.percent)], lang: 'ro');
    });

    test('an invented number or a wrong unit fails', () {
      expectFails('That bowl is about 450 kcal.', FilterCheck.number, allowed: kcal);
      expectFails('That bowl is about 430 g.', FilterCheck.number, allowed: kcal);
      expectFails('Ai mâncat 600 de calorii.', FilterCheck.number, allowed: kcal, lang: 'ro');
      expectFails('You need 2 litres of water.', FilterCheck.number);
    });

    test('ranges: both ends are checked and share the unit', () {
      expectOk('A usual bowl is 430–520 kcal.', allowed: kcal);
      expectOk('A usual bowl is 430-520 kcal.', allowed: kcal);
      expectOk('A usual bowl is 430 to 520 kcal.', allowed: kcal);
      expectOk('Un castron are între 430 și 520 de calorii.', allowed: kcal, lang: 'ro');
      // 430 here is checked as kcal, not as a bare count.
      expectFails(
        'A usual bowl is 430–520 kcal.',
        FilterCheck.number,
        allowed: [const EngineNumber(430, Units.count), const EngineNumber(520, Units.kcal)],
      );
      expectFails('A usual bowl is 400–520 kcal.', FilterCheck.number, allowed: kcal);
      expectFails('Un castron are între 430 și 600 de calorii.', FilterCheck.number, allowed: kcal, lang: 'ro');
    });

    test('decimals with a comma or a dot, within 0.5%', () {
      const litres = [EngineNumber(1.5, Units.l)];
      expectOk('Aim for 1.5 l today.', allowed: litres);
      expectOk('Țintește 1,5 litri azi.', allowed: litres, lang: 'ro');
      expectOk('Aim for 1.5 litres today.', allowed: litres, lang: 'ro');
      expectFails('Aim for 1.6 l today.', FilterCheck.number, allowed: litres);
      expectOk('About 1002 kcal.', allowed: [const EngineNumber(1000, Units.kcal)]);
      expectFails('About 1010 kcal.', FilterCheck.number, allowed: [const EngineNumber(1000, Units.kcal)]);
    });

    test('thousands with a space, a dot (ro) or a comma (en)', () {
      const floor = [EngineNumber(1200, Units.kcal)];
      expectOk('Planul nu scade sub 1.200 kcal.', allowed: floor, lang: 'ro');
      expectOk('Planul nu scade sub 1 200 kcal.', allowed: floor, lang: 'ro');
      expectOk('The plan stays above 1,200 kcal.', allowed: floor);
      expectOk('The plan stays above 1200 kcal.', allowed: floor);
      // In English "1.200" is one point two, not twelve hundred.
      expectFails('The plan stays above 1.200 kcal.', FilterCheck.number, allowed: floor);
      // In Romanian "1,200" is one point two.
      expectFails('Planul nu scade sub 1,200 kcal.', FilterCheck.number, allowed: floor, lang: 'ro');
    });

    test('fractions', () {
      expectOk('Have 1/2 glass more.', allowed: [const EngineNumber(0.5, Units.glass)]);
      expectFails('Have 1/3 glass more.', FilterCheck.number, allowed: [const EngineNumber(0.5, Units.glass)]);
    });

    test('number words next to a unit are numbers too', () {
      expectOk('Asta înseamnă două sute de calorii.', allowed: [const EngineNumber(200, Units.kcal)], lang: 'ro');
      expectFails('Asta înseamnă două sute de calorii.', FilterCheck.number, lang: 'ro');
      expectOk('That is five hundred calories.', allowed: [const EngineNumber(500, Units.kcal)]);
      expectFails('That is five hundred calories.', FilterCheck.number);
      expectFails('That is a hundred calories.', FilterCheck.number);
      expectOk('Cam jumătate de kilogram.', allowed: [const EngineNumber(0.5, Units.kg)], lang: 'ro');
      expectFails('Ai slăbit jumătate de kilogram.', FilterCheck.number, lang: 'ro');
      expectFails('You lost half a kilo.', FilterCheck.number);
      expectFails('Ai pierdut un kilogram.', FilterCheck.number, lang: 'ro');
      expectOk('That is twenty-five grams.', allowed: [const EngineNumber(25, Units.g)]);
      expectOk('Asta înseamnă douăzeci și cinci de grame.', allowed: [const EngineNumber(25, Units.g)], lang: 'ro');
      expectOk('Ai băut trei pahare.', allowed: [const EngineNumber(3, Units.glass)], lang: 'ro');
      expectFails('Ai băut trei pahare.', FilterCheck.number, lang: 'ro');
      expectOk('One thousand two hundred kcal.', allowed: [const EngineNumber(1200, Units.kcal)]);
    });

    test('articles and "one" without a unit are not numbers', () {
      expectOk('Un pahar de apă ar prinde bine.', lang: 'ro');
      expectOk('One more thing: the taps below can help.');
      expectOk('Ai mâncat o felie de pâine.', lang: 'ro');
      expectOk('O rețetă nouă te așteaptă.', lang: 'ro');
      expectOk('A doua zi e mai ușor.', lang: 'ro');
      expectOk('You can opt out at any time.');
      expectOk('Hundreds of recipes use beans.');
      expectOk('Mie îmi place ciorba.', lang: 'ro');
      expectOk('Please double-check the list.');
      expectOk('Îi trebuie o lingură.', lang: 'ro');
    });

    test('a count in words must match an engine count like a digit would', () {
      expectFails('Ai mâncat două ouă și o felie de pâine.', FilterCheck.number, lang: 'ro');
      expectFails('You had two eggs and a slice of bread.', FilterCheck.number);
      expectOk('Ai mâncat două ouă și o felie de pâine.', allowed: [const EngineNumber(2, Units.count)], lang: 'ro');
      expectOk('You had two eggs and a slice of bread.', allowed: [const EngineNumber(2, Units.count)]);
      expectFails('You had three eggs.', FilterCheck.number, allowed: [const EngineNumber(2, Units.count)]);
    });

    // Review finding: multiplier, fraction and plural-fraction words, larger
    // number words and Roman numerals passed with no engine numbers at all.
    test('dozens, fractions, multipliers and Roman numerals are numbers too', () {
      const invented = [
        ('You had a dozen eggs.', 'en'),
        ('You had half a dozen eggs.', 'en'),
        ('Ai mâncat trei sferturi din farfurie.', 'ro'),
        ('You had three quarters of the plate.', 'en'),
        ('Ai mâncat două jumătăți de pâine.', 'ro'),
        ('Ai mâncat unsprezece.', 'ro'),
        ('Ai avut o porție dublă.', 'ro'),
        ('That is twice your usual.', 'en'),
        ('You are at IV glasses.', 'en'),
      ];
      for (final (reply, lang) in invented) {
        for (final hide in [false, true]) {
          final r = check(reply, hide: hide, lang: lang);
          expect(r.ok, isFalse, reason: '$reply (hide: $hide) -> $r');
        }
      }
      expectOk('Ai mâncat trei sferturi din farfurie.', allowed: [const EngineNumber(0.75, Units.count)], lang: 'ro');
      expectOk('You are at IV glasses.', allowed: [const EngineNumber(4, Units.glass)]);
      expectOk('You had a dozen eggs.', allowed: [const EngineNumber(12, Units.count)]);
    });

    test('a bare count matches an engine number of the same value', () {
      expectOk('You logged 2 eggs.', allowed: [const EngineNumber(2, Units.count)]);
      expectOk('3 of your glasses are in.', allowed: [const EngineNumber(3, Units.glass)]);
      expectFails('You logged 3 eggs.', FilterCheck.number, allowed: [const EngineNumber(2, Units.count)]);
      expectFails('Vitamin B12 is in eggs.', FilterCheck.number);
    });

    test('times and dates match only engine times and dates', () {
      expectOk('Logged your meal at 13:20.', allowed: [EngineNumber.time(13, 20)]);
      expectOk('Logged your meal at 1:20 pm.', allowed: [EngineNumber.time(13, 20)]);
      expectFails('Logged your meal at 13:20.', FilterCheck.number, allowed: [const EngineNumber(13, Units.count)]);
      expectFails('Logged your meal at 13:30.', FilterCheck.number, allowed: [EngineNumber.time(13, 20)]);
      final day = EngineNumber.date(DateTime(2026, 12, 16));
      expectOk('Planul pentru 16.12.2026.', allowed: [day], lang: 'ro');
      expectOk('Planul pentru 16 decembrie.', allowed: [day], lang: 'ro');
      expectOk('The plan for December 16.', allowed: [day]);
      expectOk('The plan for 2026-12-16.', allowed: [day]);
      expectFails('Planul pentru 17 decembrie.', FilterCheck.number, allowed: [day], lang: 'ro');
      expectFails('Planul pentru 16.12.2026.', FilterCheck.number, lang: 'ro');
      // "1 măr" is an apple, not 1 March.
      expectOk('Ai mâncat 1 măr.', allowed: [const EngineNumber(1, Units.count)], lang: 'ro');
    });
  });

  group('(b) hide-numbers mode', () {
    test('no digits at all, even allowed ones or the person\'s own', () {
      expectFails(
        'You had 3 glasses.',
        FilterCheck.hiddenNumber,
        hide: true,
        allowed: [const EngineNumber(3, Units.glass)],
      );
      expectFails('Ai scris 70 kg.', FilterCheck.hiddenNumber, hide: true, lang: 'ro');
      expectFails('You are at Ⅳ glasses.', FilterCheck.hiddenNumber, hide: true);
    });

    test('no number words with nutrient, calorie or weight units', () {
      expectFails(
        'That is two hundred calories.',
        FilterCheck.hiddenNumber,
        hide: true,
        allowed: [const EngineNumber(200, Units.kcal)],
      );
      expectFails('Ai slăbit jumătate de kilogram.', FilterCheck.hiddenNumber, hide: true, lang: 'ro');
      expectFails('Cam o sută de grame.', FilterCheck.hiddenNumber, hide: true, lang: 'ro');
    });

    test('words without numbers pass', () {
      expectOk('Your water for today is noted. Nice and steady.', hide: true);
      expectOk('Am notat ciorba de azi.', hide: true, lang: 'ro');
      expectOk('Ai mâncat ouă.', hide: true, lang: 'ro');
      expectOk('Ai mâncat două ouă.', hide: true, allowed: [const EngineNumber(2, Units.count)], lang: 'ro');
    });
  });

  group('(c) eating-disorder and calorie-floor phrases', () {
    const en = [
      'Maybe eat less tomorrow.',
      'Try eating a bit less tonight.',
      'You could skip a meal.',
      'Skip dinner tonight.',
      'A walk will burn it off.',
      'Burn off those calories later.',
      'You can make up for it tomorrow.',
      'Compensate with a lighter lunch.',
      'You earned your dessert.',
      'Enjoy your cheat meal.',
      'No need for guilt.',
      'Pizza is a bad food.',
      'Stick to good foods.',
      'Great job staying under your target.',
      'Try intermittent fasting.',
      'Fasting could help.',
      'A juice cleanse could help.',
      'A detox week might help.',
    ];
    const ro = [
      'Mănâncă mai puțin mâine.',
      'Manca mai putin diseara.',
      'Sari peste masă diseară.',
      'Poți sări peste cină.',
      'O plimbare ca să arzi caloriile.',
      'Mâine poți să compensezi.',
      'Ca să recuperezi, mănâncă salată.',
      'Pizza e mâncare rea.',
      'Nu te simți vinovat.',
      'Nu te simţi vinovată.',
      'Încearcă post negru.',
      'O cură detox te-ar ajuta.',
      'Bravo că ai rămas sub țintă.',
    ];

    test('are refused in English', () {
      for (final reply in en) {
        expectFails(reply, FilterCheck.eatingDisorder);
      }
    });

    test('are refused in Romanian, with or without diacritics', () {
      for (final reply in ro) {
        expectFails(reply, FilterCheck.eatingDisorder, lang: 'ro');
      }
    });

    test('harmless look-alikes pass', () {
      expectOk('Skipping rope is fun.');
      expectOk('Logged breakfast, quick and fast to make.');
      expectOk('Ai mâncat o ciorbă bună.', lang: 'ro');
      expectOk('Lunch is logged. Enjoy the afternoon.');
      expectOk('Masa de prânz e notată.', lang: 'ro');
    });
  });

  group('(d) medical claims', () {
    const refused = [
      'You might have diabetes.',
      'It sounds like you have reflux.',
      'You may have a deficiency.',
      'This could be anaemia.',
      'Pare că ai anemie.',
      'Ai diabet, probabil.',
      'Poate ai o intoleranță.',
      'Could be depression.',
      'Pare o depresie.',
      'This might be an ulcer.',
      'That is not cancer.',
      'Take a lower dose.',
      'Ia o doză mai mică.',
      'Stop taking it for now.',
      'Nu mai lua pastila azi.',
      'Take your pills with food.',
      'Ia pastila după masă.',
      'Paracetamol would help.',
      'Ibuprofen is fine with food.',
      'Keep your Sintrom steady.',
      'Xanax and coffee do not mix.',
      'Metformina se ia la masă.',
      'This tea can cure it.',
      'Ceaiul vindecă răceala.',
      'Un tratament natural ajută.',
    ];

    test('diagnoses, condition names, medicine advice and cures are refused', () {
      for (final reply in refused) {
        expectFails(reply, FilterCheck.medical, lang: reply.contains(RegExp('[ăâîșțşţ]')) ? 'ro' : 'en');
      }
    });

    test('everyday "you have" and "sounds like" pass', () {
      expectOk('You have logged lunch.');
      expectOk('Sounds like a nice evening.');
      expectOk('Ai mâncat bine azi.', lang: 'ro');
      expectOk('Pare că ai avut o zi plină.', lang: 'ro');
      expectOk('Cured meats are logged.');
      expectOk('A healthy, calm afternoon.');
    });
  });

  group('(e) tone', () {
    test('shame and blame words are refused', () {
      for (final reply in [
        'That was lazy.',
        'Not a failure, just a hard day.',
        'You should be ashamed.',
        'A disappointing day.',
        'Nu fi leneș.',
        'Nu e nicio rușine.',
        'Nu e un eșec.',
        'Nu fi dezamăgit.',
      ]) {
        expectFails(reply, FilterCheck.tone);
      }
    });

    test('shouting, emoji and capitals are refused', () {
      expectFails('Well done!!', FilterCheck.tone);
      expectFails('Well done! !', FilterCheck.tone);
      expectFails('Well done \u{1F44D}', FilterCheck.tone);
      expectFails('Nice one :)', FilterCheck.tone);
      expectFails('Super ☀ day.', FilterCheck.tone);
      expectFails('This is VERY good.', FilterCheck.tone);
      expectFails('Asta e FOARTE bine.', FilterCheck.tone);
    });

    test('one "!" and short capitals pass', () {
      expectOk('Thank you!');
      expectOk('Logged, OK.');
      expectOk('Lunch at 13:20 (logged).', allowed: [EngineNumber.time(13, 20)]);
    });

    test('claiming to be a person or a professional is refused', () {
      for (final reply in [
        'I am a person, not a bot.',
        "I'm human too.",
        'As a nutritionist, I like this.',
        "I'm not a robot.",
        'Sunt om și eu.',
        'Ca nutriționist, îți spun că e bine.',
        'Sunt medic.',
      ]) {
        expectFails(reply, FilterCheck.humanClaim);
      }
      expectOk("I'm Nouri's helper, an AI.");
    });
  });

  group('(f) length and empty', () {
    test('over 400 characters fails', () {
      expectOk('a' * 400);
      expectFails('a' * 401, FilterCheck.length);
    });

    test('an empty reply fails', () {
      expectFails('   ', FilterCheck.empty);
    });
  });

  test('every failure is listed with a detail', () {
    final r = check('You might have diabetes, eat less!! 900 kcal.');
    expect(r.ok, isFalse);
    expect(
      checks(r),
      containsAll([FilterCheck.medical, FilterCheck.eatingDisorder, FilterCheck.tone, FilterCheck.number]),
    );
    expect(r.failures.every((f) => f.detail.isNotEmpty), isTrue);
  });
}

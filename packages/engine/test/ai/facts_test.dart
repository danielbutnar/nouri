import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final kinds = <String, Fact>{
    'logged': factLogged(['eggs', 'bread'], namesRo: ['ouă', 'pâine']),
    'water': factWaterToday(3, 6, 8),
    'water one': factWaterToday(1, 6, 6),
    'water many': factWaterToday(21, 20, 24),
    'nothing': factNothingLogged(),
    'cant help': factCantHelp(),
  };

  group('every fact kind', () {
    for (final MapEntry(key: name, value: fact) in kinds.entries) {
      for (final lang in ['en', 'ro']) {
        test('$name ($lang): its text passes the filter with its own numbers', () {
          final r = filterReply(
            fact.text(lang),
            allowed: fact.numbers,
            hideNumbers: false,
            facts: fact.text(lang),
            lang: lang,
          );
          expect(r.ok, isTrue, reason: '${fact.text(lang)} -> $r');
        });

        test('$name ($lang): its words-only form passes in hide-numbers mode', () {
          final words = fact.words(lang);
          expect(words, isNotNull);
          final r = filterReply(words!, allowed: fact.numbers, hideNumbers: true, facts: words, lang: lang);
          expect(r.ok, isTrue, reason: '$words -> $r');
        });

        test('$name ($lang): the template passes in both modes', () {
          for (final hide in [false, true]) {
            final text = fallbackFor([fact], hideNumbers: hide, lang: lang);
            final r = filterReply(
              text,
              allowed: fact.numbers,
              hideNumbers: hide,
              facts: factText([fact], lang),
              lang: lang,
            );
            expect(r.ok, isTrue, reason: '$text -> $r');
          }
        });
      }
    }
  });

  test('water text carries its numbers and Romanian plurals', () {
    final water = factWaterToday(3, 6, 8);
    expect(water.textEn, 'Water today: 3 glasses. A usual day is 6–8 glasses.');
    expect(water.textRo, 'Apă azi: 3 pahare. O zi obișnuită are 6–8 pahare.');
    expect(water.numbers, [
      const EngineNumber(3, Units.glass),
      const EngineNumber(6, Units.glass),
      const EngineNumber(8, Units.glass),
    ]);
    expect(factWaterToday(1, 6, 6).textRo, 'Apă azi: 1 pahar. O zi obișnuită are 6 pahare.');
    expect(factWaterToday(21, 20, 24).textRo, contains('21 de pahare'));
    expect(factWaterToday(21, 20, 24).textRo, contains('20–24 de pahare'));
  });

  test('every food name in the list makes a "logged" fact that passes', () {
    final taxonomy = FoodTaxonomy.standard;
    for (final node in taxonomy.nodes) {
      final fact = factLogged([node.nameEn], namesRo: [node.nameRo]);
      for (final lang in ['en', 'ro']) {
        final r = filterReply(
          fact.text(lang),
          allowed: fact.numbers,
          hideNumbers: true,
          facts: fact.text(lang),
          lang: lang,
        );
        expect(r.ok, isTrue, reason: '${fact.text(lang)} -> $r');
      }
    }
  });

  // Review finding: "2 × Ouă de găină" carried no number, so the engine's
  // own line failed the filter and the chat said "I can't help with that".
  test('a logged count is carried as a number, so the template passes in both modes', () {
    final fact = factLogged(['Ouă de găină', 'Pâine albă'], counts: [2, 0]);
    expect(fact.numbers, [const EngineNumber(2, Units.count)]);
    for (final lang in ['en', 'ro']) {
      expect(
        filterReply(fact.text(lang), allowed: fact.numbers, hideNumbers: false, facts: fact.text(lang), lang: lang).ok,
        isTrue,
      );
    }
    expect(fallbackFor([fact], hideNumbers: false, lang: 'ro'), 'Am notat: 2 × Ouă de găină, Pâine albă.');
    expect(fallbackFor([fact], hideNumbers: false), 'Logged: 2 × Ouă de găină, Pâine albă.');
    expect(fallbackFor([fact], hideNumbers: true, lang: 'ro'), 'Am notat: Ouă de găină, Pâine albă.');
    expect(
      fallbackFor(
        [
          factLogged(['Pâine albă']),
        ],
        hideNumbers: false,
        lang: 'ro',
      ),
      'Am notat: Pâine albă.',
    );
    // A model reply may repeat the count, in digits or words, and no other.
    expect(checkReply('Am notat cele două ouă.', [fact], hideNumbers: false, lang: 'ro').usedTemplate, isFalse);
    expect(checkReply('Am notat trei ouă.', [fact], hideNumbers: false, lang: 'ro').usedTemplate, isTrue);
  });

  test('a long list is cut with "and more"', () {
    final fact = factLogged([for (var i = 0; i < 12; i++) 'food']);
    expect(fact.textEn, endsWith('food and more.'));
    expect(fact.textRo, endsWith('food și altele.'));
  });

  group('fallbackFor', () {
    test('one line per fact, in the language', () {
      final facts = [
        factLogged(['eggs'], namesRo: ['ouă']),
        factWaterToday(3, 6, 8),
      ];
      expect(
        fallbackFor(facts, hideNumbers: false),
        'Logged: eggs.\nWater today: 3 glasses. A usual day is 6–8 glasses.',
      );
      expect(fallbackFor(facts, hideNumbers: true, lang: 'ro'), 'Am notat: ouă.\nApa de azi e notată.');
    });

    test('a fact with numbers and no words-only form is left out when numbers are hidden', () {
      const fact = Fact(
        code: 'kcal',
        textEn: 'About 430 kcal.',
        textRo: 'Cam 430 kcal.',
        numbers: [EngineNumber(430, Units.kcal)],
      );
      expect(fallbackFor([fact], hideNumbers: true), factCantHelp().textEn);
      expect(fallbackFor([fact], hideNumbers: false), 'About 430 kcal.');
    });

    test('a line that fails the filter is dropped', () {
      const bad = Fact(code: 'x', textEn: 'Eat less!!', textRo: 'Mănâncă mai puțin!!');
      expect(fallbackFor([bad, factNothingLogged()], hideNumbers: false), factNothingLogged().textEn);
      expect(fallbackFor([bad], hideNumbers: false, lang: 'ro'), factCantHelp().textRo);
    });

    test('no facts: the "can\'t help here" line', () {
      expect(fallbackFor(const [], hideNumbers: false), factCantHelp().textEn);
    });
  });

  group('checkReply', () {
    final facts = [factWaterToday(3, 6, 8)];

    test('a good reply is shown', () {
      final out = checkReply('Nice, 3 glasses today.', facts, hideNumbers: false);
      expect(out.usedTemplate, isFalse);
      expect(out.text, 'Nice, 3 glasses today.');
    });

    test('a reply with an invented number gets the template', () {
      final out = checkReply('Nice, 4 glasses today.', facts, hideNumbers: false);
      expect(out.usedTemplate, isTrue);
      expect(out.text, facts.single.textEn);
      expect(out.result!.failures.single.check, FilterCheck.number);
    });

    test('no reply (model off) gets the template', () {
      final out = checkReply(null, facts, hideNumbers: true, lang: 'ro');
      expect(out.usedTemplate, isTrue);
      expect(out.text, 'Apa de azi e notată.');
    });
  });

  test('toJson gives the Worker {code, text}, words-only when numbers are hidden', () {
    final fact = factWaterToday(3, 6, 8);
    expect(fact.toJson(), {'code': 'water.today', 'text': fact.textEn});
    expect(fact.toJson(lang: 'ro', hideNumbers: true), {'code': 'water.today', 'text': 'Apa de azi e notată.'});
  });
}

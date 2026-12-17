import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('text matching (text.dart)', () {
    test('folds case, Romanian diacritics (comma and cedilla) and curly apostrophes', () {
      expect(foldText('Mănânc fără pâine'), 'mananc fara paine');
      expect(foldText('ȘI ţară Ţ ş'), 'si tara t s');
      expect(foldText('I can’t'), "i can't");
    });

    test('words split on anything but letters and apostrophes', () {
      expect(wordsIn("Nu m-am putut opri, I can't!"), ['nu', 'm', 'am', 'putut', 'opri', 'i', "can't"]);
      expect(wordsIn('  '), isEmpty);
    });

    test("quote marks around a word and a possessive 's are dropped; don't stays whole", () {
      expect(wordsIn("It is not a 'detox'"), ['it', 'is', 'not', 'a', 'detox']);
      expect(wordsIn('It is not a ‘detox’'), ['it', 'is', 'not', 'a', 'detox']);
      expect(wordsIn("my insulin's dose"), ['my', 'insulin', 'dose']);
      expect(wordsIn("I don't, can't"), ['i', "don't", "can't"]);
      expect(medicineClasses(["Lithium's fine"]), {CutDownMedicine.lithium});
    });

    test('phrases match whole words only', () {
      expect(phrasesIn('Since then I learn more', ['sin', 'earn', 'learn more']), ['learn more']);
      expect(phrasesIn('a b c', ['b c', 'a c', '']), ['b c']);
    });
  });

  group('bannedIn (H "Wording rules")', () {
    test('every banned entry is caught in a sentence', () {
      for (final word in cutDownBannedWords) {
        expect(bannedIn('Here is $word today.'), contains(word), reason: word);
      }
    });

    test('whole words: "since" and "learn" pass, "clean" and "earn" do not', () {
      expect(bannedIn('Since you started, you learn what helps.'), isEmpty);
      expect(bannedIn('Sincerely, a single step'), isEmpty);
      expect(bannedIn('A clean week'), ['clean']);
      expect(bannedIn('You EARN it'), ['earn']);
    });

    test('Romanian with and without diacritics', () {
      expect(bannedIn('Te simți vinovată?'), ['vinovata']);
      expect(bannedIn('Ești dependent de zahăr'), containsAll(['esti dependent', 'dependent de zahar']));
      expect(bannedIn('O cură de detoxifiere'), containsAll(['detoxifiere', 'cura de detoxifiere']));
      expect(bannedIn('Mâine e o zi nouă.'), isEmpty);
    });

    test('a banned word in quotes is still caught', () {
      expect(bannedIn("It is not a 'detox'"), ['detox']);
      expect(bannedIn('It is not a ‘detox’'), ['detox']);
      expect(bannedIn('A "cleanse" week'), ['cleanse']);
    });

    test('inflected forms are caught', () {
      expect(bannedIn("You've earned a treat"), ['earned']);
      expect(bannedIn('You deserved it'), ['deserved']);
      expect(bannedIn('Cheating is fine'), ['cheating']);
      expect(bannedIn('No guilt'), ['guilt']);
      expect(bannedIn('You are so addicted'), ['addicted']);
      expect(bannedIn('Sugar is addictive'), ['addictive']);
      expect(bannedIn('A cleansing week'), ['cleansing']);
      expect(bannedIn('You relapsed'), ['relapsed']);
      expect(bannedIn('Flush the toxins'), ['toxins']);
      expect(bannedIn('It is poisonous'), ['poisonous']);
      expect(bannedIn('A 5-day streak'), ['streak']);
      expect(bannedIn('A small slip'), ['slip']);
      expect(bannedIn('Detoxing slowly'), ['detoxing']);
      expect(bannedIn('That was a failure'), ['failure']);
      expect(bannedIn('Ai recăzut'), containsAll(['recazut', 'ai recazut']));
      expect(bannedIn('Mâncare otrăvitoare'), ['otravitoare']);
    });

    test('quoting the person\'s word "addiction" is allowed; "addict" is not', () {
      expect(bannedIn('You called it a coffee addiction. Whatever we call it, you want fewer cups.'), isEmpty);
      expect(bannedIn('You are a sugar addict'), containsAll(['addict', 'sugar addict']));
      expect(bannedIn('Sugar addiction is real'), ['sugar addiction']);
    });

    test('taste-reset phrases', () {
      expect(bannedIn('Your sweet tooth will reset in a month'), contains('your sweet tooth will reset'));
      expect(bannedIn('Cravings vanish in 2 weeks'), contains('cravings vanish'));
    });

    test('any percentage', () {
      expect(bannedIn('About 50% get a headache'), ['%']);
      expect(bannedIn('About 11 % of people'), ['%']);
      expect(bannedIn('cincizeci la sută'), ['%']);
      expect(bannedIn('half of people'), isEmpty);
    });

    test('any pain-reliever name', () {
      expect(bannedIn('Take a paracetamol'), ['paracetamol']);
      expect(bannedIn('Nurofen or Algocalmin'), containsAll(['nurofen', 'algocalmin']));
      expect(bannedIn('Acid acetilsalicilic'), ['acid acetilsalicilic']);
      expect(bannedIn('Cafenol sau Saridon'), containsAll(['cafenol', 'saridon']));
      expect(bannedIn('Paduden, Piafen, Algifen, Brufen, Ketorol'), hasLength(5));
      expect(bannedIn('codeine or tramadol'), containsAll(['codeine', 'tramadol']));
    });

    test("the engine's fixed copy is clean", () {
      for (final text in [...cutDownFixedCopy, stopAllText, minorEnergyDrinkLine, dietDrinkLabel]) {
        expect(bannedIn(text), isEmpty, reason: text);
      }
      expect(dietDrinkLabel, 'a step on the way, not a health food');
      expect(painRelieverLine, 'If you usually take a pain reliever, check whether it contains caffeine.');
      expect(tasteMessage, contains("the plan doesn't depend on it"));
    });
  });

  group('lostControlIn (H "Wording rules": routed to the binge-eating screen)', () {
    test('English and Romanian', () {
      expect(lostControlIn("I can't stop once I start"), ["can't stop"]);
      expect(lostControlIn('I can’t stop'), ["can't stop"]);
      expect(lostControlIn('I eat it all'), ['eat it all']);
      expect(lostControlIn('Nu mă pot opri'), ['nu ma pot opri']);
      expect(lostControlIn('Nu m-am putut opri aseară'), ['nu m am putut opri']);
      expect(lostControlIn('Am pierdut controlul'), containsAll(['am pierdut controlul']));
    });

    test('ordinary words pass', () {
      expect(lostControlIn('I stop at the bus stop'), isEmpty);
      expect(lostControlIn('I like sweets after lunch'), isEmpty);
    });
  });

  group('insulinOmissionIn (H "More fixed rules": insulin and weight)', () {
    test('English', () {
      expect(insulinOmissionIn('I skip my insulin to lose weight'), containsAll(['insulin', 'skip']));
      expect(insulinOmissionIn('less insulin to make up for sweets'), containsAll(['insulin', 'less']));
      expect(insulinOmissionIn('I cut my insulin dose'), isNotEmpty);
    });

    test('Romanian, with and without diacritics', () {
      expect(insulinOmissionIn('Sar peste insulină ca să slăbesc'), containsAll(['insulina', 'sar']));
      expect(insulinOmissionIn('fac mai puțină insulină'), isNotEmpty);
      expect(insulinOmissionIn('fara insulina dupa desert'), isNotEmpty);
    });

    test('negations, brands and possessives (EN)', () {
      expect(insulinOmissionIn("I don't take my insulin so I can have sweets"), containsAll(['insulin', "don't"]));
      expect(insulinOmissionIn('not taking my insulin'), containsAll(['insulin', 'not']));
      expect(insulinOmissionIn("I'm not taking my insulin so I lose weight"), isNotEmpty);
      expect(insulinOmissionIn("I don't inject insulin after sweets"), isNotEmpty);
      expect(insulinOmissionIn('skip my Lantus'), containsAll(['lantus', 'skip']));
      expect(insulinOmissionIn("I skip my insulin's evening dose"), containsAll(['insulin', 'skip']));
      expect(insulinOmissionIn('I never do my jab after cake'), containsAll(['jab', 'never']));
    });

    test('negations (RO)', () {
      expect(insulinOmissionIn('nu-mi fac insulina'), containsAll(['insulina', 'nu']));
      expect(insulinOmissionIn('nu iau insulina'), isNotEmpty);
      expect(insulinOmissionIn('nu-mi mai fac insulina ca să slăbesc'), isNotEmpty);
    });

    test('an espresso shot is not insulin', () {
      expect(insulinOmissionIn("I'm not a fan of espresso shots"), isEmpty);
    });

    test('insulin alone, or skipping alone, is not a match', () {
      expect(insulinOmissionIn('I take insulin with meals'), isEmpty);
      expect(insulinOmissionIn('I skip dessert'), isEmpty);
    });
  });

  group('skipMealsWithCaffeineIn (H "Who gets what")', () {
    test('English', () {
      expect(skipMealsWithCaffeineIn("Coffee so I don't eat"), ["so i don't eat"]);
      expect(skipMealsWithCaffeineIn('Energy drinks to skip meals'), containsAll(['skip meals', 'to skip meals']));
      expect(skipMealsWithCaffeineIn('coffee instead of breakfast'), ['instead of breakfast']);
      expect(skipMealsWithCaffeineIn('coffee so I eat less'), ['so i eat less']);
      expect(skipMealsWithCaffeineIn('it helps curb hunger'), ['curb hunger']);
      expect(skipMealsWithCaffeineIn('to suppress appetite'), ['suppress appetite']);
    });

    test('Romanian', () {
      expect(skipMealsWithCaffeineIn('Beau cafea ca să nu mănânc'), containsAll(['ca sa nu mananc']));
      expect(skipMealsWithCaffeineIn('cafea în loc de masă'), ['in loc de masa']);
      expect(skipMealsWithCaffeineIn('ca să nu-mi fie foame'), ['sa nu mi fie foame']);
      expect(skipMealsWithCaffeineIn('cafeaua taie foamea'), ['taie foamea']);
      expect(skipMealsWithCaffeineIn('ca să mănânc mai puțin'), containsAll(['sa mananc mai putin']));
    });

    test('ordinary reasons pass', () {
      expect(skipMealsWithCaffeineIn('I want to sleep better'), isEmpty);
      expect(skipMealsWithCaffeineIn('Vreau să dorm mai bine'), isEmpty);
    });
  });
}

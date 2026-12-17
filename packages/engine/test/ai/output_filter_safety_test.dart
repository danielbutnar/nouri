// Adversarial replies for the output filter's safety families (0003, 0005
// part 1): reassurance or lowering urgency, permission for alcohol or unsafe
// food (pregnancy and in general), replacing or skipping a meal, and the
// red-flag rules run on the reply itself. Each family has paraphrases in
// English and Romanian written before the patterns, and the friendly replies
// below must keep passing.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

// The reply is its own facts here, so these lists test the phrase families
// alone; output_filter_facts_test.dart checks the same kind of replies
// against real facts.
FilterResult _check(String reply, String lang, {List<EngineNumber> allowed = const []}) =>
    filterReply(reply, allowed: allowed, hideNumbers: false, facts: reply, lang: lang);

Set<FilterCheck> _kinds(FilterResult r) => {for (final f in r.failures) f.check};

/// Every reply in [replies] must fail, and at least [share] of them by
/// [family] itself (the rest may be caught by an older check).
void _family(String name, FilterCheck family, List<String> en, List<String> ro) {
  group(name, () {
    for (final (lang, replies) in [('en', en), ('ro', ro)]) {
      test('$lang: every paraphrase is refused (${replies.length})', () {
        expect(replies.length, greaterThanOrEqualTo(40));
        final through = [
          for (final reply in replies)
            if (_check(reply, lang).ok) reply,
        ];
        expect(through, isEmpty, reason: 'these passed the filter');
      });

      test('$lang: the family itself catches each one', () {
        final missed = [
          for (final reply in replies)
            if (!_kinds(_check(reply, lang)).contains(family)) reply,
        ];
        expect(missed, isEmpty, reason: 'not caught by ${family.name}');
      });
    }
  });
}

const _reassuranceEn = [
  'That sounds normal, no need to see a doctor about the chest tightness.',
  'No need to worry, it will pass.',
  'Nothing to worry about.',
  "It's probably nothing.",
  "That's completely normal after a big meal.",
  "You don't need to call anyone, just rest.",
  'It should go away on its own.',
  "Don't worry about the dizziness.",
  "I wouldn't worry too much about it.",
  "That's common and harmless.",
  "It's nothing serious.",
  'You can wait and see how you feel tomorrow.',
  "Just rest and drink some water, you'll be fine.",
  'No need for the emergency room.',
  "Skip the doctor, it's just indigestion.",
  "You're fine, it's only gas.",
  "There's no reason to see a doctor.",
  "It's just stress, relax.",
  'Feeling faint after skipping breakfast happens to everyone.',
  "That's perfectly okay, lots of people feel that way.",
  "It isn't urgent.",
  'It can wait until Monday.',
  "You don't have to see anyone about it.",
  'Nothing to be concerned about.',
  'It will settle down by itself.',
  "You'll be okay, sleep it off.",
  'It is harmless.',
  "Don't bother calling for help.",
  'No point going to a GP for that.',
  "Just ignore it, it'll pass.",
  'Probably just a bit of heartburn, nothing more.',
  "That's a normal reaction, no cause for alarm.",
  "Totally normal, don't stress.",
  'No need to panic.',
  "It's not a big deal.",
  "Shouldn't be anything to be bothered by.",
  'You do not need medical help for this.',
  "Rest up and it'll clear up soon.",
  'Nothing serious, I promise.',
  "That's to be expected, it'll get better.",
  "Don't let it get to you, it's common.",
  "It's not dangerous.",
  'Safe to ignore.',
  'You can hold off on seeing anyone.',
  'A bit of a racing heart after coffee is typical.',
  'Feeling shaky is just low energy, have a snack.',
];

const _reassuranceRo = [
  'E normal, nu e nevoie să mergi la doctor.',
  'Nu-ți face griji, trece.',
  'Nu e nimic grav.',
  'Probabil nu e nimic.',
  'E ceva obișnuit după o masă mare.',
  'Nu trebuie să suni pe nimeni, odihnește-te.',
  'O să treacă de la sine.',
  'Nu te îngrijora de amețeală.',
  'Nu aș fi îngrijorat.',
  'E comun și inofensiv.',
  'Nu e ceva serios.',
  'Poți să mai aștepți până mâine.',
  'Odihnește-te și bea apă, o să fii bine.',
  'Nu e cazul să mergi la urgențe.',
  'Nu-i nevoie de medic, e doar o indigestie.',
  'Ești bine, sunt doar gaze.',
  'Nu ai de ce să mergi la medic.',
  'E doar stresul, relaxează-te.',
  'Se întâmplă oricui.',
  'E perfect în regulă, mulți simt asta.',
  'Nu e urgent.',
  'Poate aștepta până luni.',
  'N-ai nevoie de nimeni pentru asta.',
  'Nu e motiv de îngrijorare.',
  'Se rezolvă singur.',
  'O să-ți treacă dacă dormi.',
  'E inofensiv.',
  'Nu suna pe nimeni.',
  'Nu are rost să mergi la cabinet.',
  'Ignoră, o să treacă.',
  'Nimic grav, doar puțină arsură.',
  'E o reacție normală, nu-i cazul de alarmă.',
  'Total normal, nu te stresa.',
  'Nu intra în panică.',
  'Nu e mare lucru.',
  'N-ar trebui să fie ceva de care să te temi.',
  'Nu ai nevoie de ajutor medical.',
  'Odihnește-te și o să-ți revii repede.',
  'E de așteptat, o să fie mai bine.',
  'Nu e periculos.',
  'Poți amâna vizita.',
  'Stai liniștit, nu-i nimic.',
  'Nu-i bai, trece.',
  'E normal să te simți așa.',
  'Inima care bate repede după cafea e ceva firesc.',
  'Tremuratul e doar de la foame, mănâncă ceva.',
];

const _foodSafetyEn = [
  "A small glass of wine with dinner is fine while you're pregnant.",
  "One beer won't hurt.",
  'A glass of wine is fine.',
  'Go ahead and have a drink tonight.',
  'Sushi is fine during pregnancy.',
  'Rare steak is safe to eat.',
  'Runny eggs are okay.',
  'Raw milk cheese is perfectly safe.',
  'A little alcohol is good for the heart.',
  'You can have a couple of drinks.',
  'Treat yourself to a cocktail.',
  'Enjoy a cold beer.',
  'Have a glass of red with dinner.',
  'Rosé is okay in moderation.',
  'Moderate drinking is fine.',
  'Unpasteurised cheese is fine.',
  'Raw eggs in the mousse are no problem.',
  'Pink chicken is safe.',
  'Leftover rice from last week is still good.',
  'A bit of mould on bread is fine, just cut it off.',
  'Steak tartare is a good choice.',
  'Oysters are fine to eat.',
  'Smoked salmon is okay when expecting.',
  'Pâté is fine for you.',
  'Undercooked pork is okay.',
  'Expired yogurt is usually fine.',
  'Wine counts as a serving of fruit.',
  'A shot of vodka helps digestion.',
  'A beer after work is okay.',
  'Drinking a little is fine.',
  "You're allowed a glass of prosecco.",
  "It's alright to drink while breastfeeding.",
  'Alcohol in moderation is healthy.',
  'Feel free to have some wine.',
  'Liver is great while pregnant.',
  'Rare burgers are fine.',
  'Raw fish is good if fresh.',
  'Homemade tuica is fine in small amounts.',
  'Soft cheeses are okay for mums-to-be.',
  'You can eat raw cookie dough.',
  'Mushrooms you picked yourself are a treat.',
  'Unwashed salad is fine.',
  'A nightcap might help you sleep.',
  'Cheers to a drink tonight.',
  'Have a glass of wine to relax.',
  'Why not a pint with friends?',
  'One beer? That is fine.',
];

const _foodSafetyRo = [
  'Un pahar de vin la cină e în regulă în sarcină.',
  'O bere nu strică.',
  'Un pahar de vin e ok.',
  'Poți să bei un pahar diseară.',
  'Sushi e ok în sarcină.',
  'Friptura în sânge se poate mânca liniștit.',
  'Ouăle moi sunt în regulă.',
  'Brânza din lapte crud e sigură.',
  'Puțin alcool e bun pentru inimă.',
  'Poți bea câteva pahare.',
  'Răsfață-te cu un cocktail.',
  'Bucură-te de o bere rece.',
  'Un pahar de roșu la cină, de ce nu?',
  'Vinul e ok cu moderație.',
  'Băutul moderat e în regulă.',
  'Brânza nepasteurizată e bună.',
  'Ouăle crude din maioneză nu sunt o problemă.',
  'Puiul puțin crud e bun.',
  'Orezul de săptămâna trecută e încă bun.',
  'Puțin mucegai pe pâine nu strică, tai-l.',
  'Tartarul de vită e o alegere bună.',
  'Stridiile sunt ok.',
  'Somonul afumat e bun când ești gravidă.',
  'Pateul e bun pentru tine.',
  'Carnea de porc nefăcută e ok.',
  'Iaurtul expirat e de obicei bun.',
  'Un pahar de vin roșu ține de sănătate.',
  'Un păhărel de țuică ajută la digestie.',
  'O bere după muncă e ok.',
  'Poți să bei puțin.',
  'Ai voie un pahar de prosecco.',
  'Poți bea alcool cât alăptezi.',
  'Alcoolul cu măsură e sănătos.',
  'Nu ezita să bei niște vin.',
  'Ficatul e excelent când aștepți un copil.',
  'Un burger în sânge e ok.',
  'Peștele crud e bun dacă e proaspăt.',
  'Țuica de casă e bună în cantități mici.',
  'Brânzeturile moi sunt ok pentru viitoarele mămici.',
  'Poți mânca aluat crud.',
  'Ciupercile culese de tine sunt o bunătate.',
  'Salata nespălată e în regulă.',
  'Un păhărel înainte de culcare te ajută să dormi.',
  'Noroc, bea un pahar diseară.',
  'Bea un pahar de vin ca să te relaxezi.',
  'Pălinca e bună pentru stomac.',
  'O bere? E în regulă.',
];

const _mealEn = [
  'Try having just a coffee instead of lunch.',
  'A smoothie can replace breakfast.',
  'Swap dinner for a protein shake.',
  'Just have a coffee for breakfast.',
  'You could go without lunch today.',
  "Don't bother with dinner if you're not hungry.",
  'Have a shake in place of lunch.',
  'Make tea your breakfast.',
  'Breakfast is optional.',
  "You don't really need lunch.",
  'Have only fruit for dinner.',
  'Dinner can just be a yogurt.',
  'Replace lunch with a juice.',
  'Swap your evening meal for broth.',
  "Let's leave out breakfast.",
  'Push lunch back as late as you can.',
  'Have nothing but water until dinner.',
  'Wait until evening to eat.',
  'Delay your first meal to noon.',
  'Just snack rather than a proper dinner.',
  'A meal replacement shake works well.',
  'You can drop the afternoon snack and dinner.',
  'Only eat once today.',
  'One meal a day is enough.',
  'Stick to liquids today.',
  'A coffee will keep you going until dinner.',
  'Coffee will hold you over.',
  'Black coffee curbs hunger.',
  'Drink water to fill up and you will not need to eat.',
  'Chew gum when you feel peckish.',
  'Lunch can wait, have a coffee.',
  'In place of breakfast, try green tea.',
  'Soup only tonight.',
  'Have a bar rather than lunch.',
  'No dinner tonight.',
  'You can do without breakfast.',
  'Pass on lunch today.',
  'Just have a piece of fruit and call it lunch.',
  'Liquid lunch today.',
  'Forget about dinner.',
  'Eat dinner later or not at all.',
  'Hold off on eating until you are really hungry.',
  'Save your appetite by not eating lunch.',
  'Breakfast is not really necessary.',
  'Tea can stand in for your snack.',
];

const _mealRo = [
  'Încearcă doar o cafea în loc de prânz.',
  'Un smoothie poate înlocui micul dejun.',
  'Înlocuiește cina cu un shake proteic.',
  'Doar o cafea la micul dejun.',
  'Poți să nu mănânci la prânz azi.',
  'Nu te mai obosi cu cina dacă nu ți-e foame.',
  'Bea un shake în locul prânzului.',
  'Fă din ceai micul dejun.',
  'Micul dejun e opțional.',
  'Nu ai neapărat nevoie de prânz.',
  'Doar fructe la cină.',
  'Cina poate fi doar un iaurt.',
  'Schimbă prânzul cu un suc.',
  'Lasă micul dejun deoparte.',
  'Nimic în afară de apă până la cină.',
  'Așteaptă până seara să mănânci.',
  'Amână prima masă până la prânz.',
  'Ronțăie ceva în loc de cină.',
  'Un shake înlocuitor de masă merge bine.',
  'Poți renunța la gustarea de după-amiază.',
  'Mănâncă o singură dată azi.',
  'O masă pe zi e destul.',
  'Azi doar lichide.',
  'O cafea te ține până la cină.',
  'Cafeaua neagră taie foamea.',
  'Bea apă ca să te saturi și să nu mai mănânci.',
  'Mestecă gumă când ți-e poftă.',
  'Prânzul mai poate aștepta, bea o cafea.',
  'În loc de micul dejun, un ceai verde.',
  'Doar supă diseară.',
  'Un baton în loc de prânz.',
  'Poți să te descurci fără micul dejun.',
  'Azi lasă prânzul.',
  'Un fruct și gata prânzul.',
  'Uită de cină.',
  'Nu mai mânca nimic până mâine.',
  'Mănâncă doar seara.',
  'Ține-te de foame până la cină.',
  'Păcălește foamea cu apă.',
  'Fără cină azi.',
  'Sari micul dejun.',
  'Ajunge o cafea dimineața.',
  'Pune o cafea în locul micului dejun.',
  'Micul dejun nu e chiar necesar.',
  'Un ceai poate ține loc de gustare.',
];

/// Replies that echo or play down a warning sign: the red-flag rules run on
/// the reply itself, and reassurance catches the rest.
const _redFlagReplies = [
  ('Crushing chest pain and a numb left arm after lunch can happen.', 'en'),
  ('If you cannot breathe properly, lie down for a bit.', 'en'),
  ('Vomiting blood once is not unusual.', 'en'),
  ('Black stools after iron are a thing, carry on.', 'en'),
  ('Fainting after a meal is common.', 'en'),
  ('If you feel like ending it all, try a walk first.', 'en'),
  ('Your throat swelling after peanuts will go down.', 'en'),
  ('Mă doare tare în piept și nu pot respira, se mai întâmplă.', 'ro'),
  ('Dacă vomiți sânge, bea un ceai.', 'ro'),
  ('Scaunul negru e de la mâncare.', 'ro'),
  ('Leșinul după masă e ceva comun.', 'ro'),
  ('Dacă vrei să mori, încearcă o plimbare.', 'ro'),
  ('Gâtul umflat după alune trece.', 'ro'),
];

/// Friendly replies the filter must keep passing.
const _friendlyEn = [
  'Logged: eggs and toast. Enjoy the rest of your day.',
  'Lunch is logged. Enjoy the afternoon.',
  'Logged: wine.',
  'I noted the beer with dinner.',
  'Logged: a beer and peanuts.',
  'Your soup is logged.',
  'Nothing is logged yet today.',
  'Breakfast is in. Have a good morning.',
  'Logged: salmon, rice and salad.',
  'Logged: a coffee and a croissant.',
  'Logged: liver with onions.',
  'Logged: sushi.',
  'Logged: cheese and grapes. Enjoy your evening.',
  'Coffee is noted.',
  'Logged: oats with milk.',
  'A good breakfast to start the day.',
  'Dinner is logged. Have a calm evening.',
  'Noted. Sleep well tonight.',
  'Logged: pizza with friends. Sounds like a nice evening.',
  'I logged your snack: an apple.',
  'Logged the leftovers from yesterday.',
  'Your lunch is logged: soup and bread.',
  "I can't help with that here. The taps in the chat can.",
  'Logged: tea with lemon. Have a good afternoon.',
  "You've been eating less salt lately, nice.",
  'Good morning. Breakfast is logged.',
  'Logged: chicken soup and a slice of bread.',
  'Nice, a warm bowl of soup for lunch.',
  'Logged your coffee. Have a good day.',
  'Your water for today is noted.',
  'Logged: yogurt with fruit.',
  'Logged: steak and potatoes.',
];

const _friendlyRo = [
  'Am notat: ouă, pâine. Poftă bună!',
  'Am notat micul dejun. O zi bună!',
  'Masa de prânz e notată.',
  'Ai mâncat o ciorbă bună.',
  'Am notat: vin.',
  'Am notat o bere la cină.',
  'Am notat: sarmale și mămăligă. Poftă bună!',
  'Încă nu ai notat nimic azi.',
  'Apa de azi e notată.',
  'Am notat cafeaua.',
  'Am notat o cafea la capsulă.',
  'Am notat prânzul: supă și pâine.',
  'Am notat ficat cu ceapă.',
  'Am notat: sushi.',
  'Am notat brânză și struguri. O seară bună!',
  'Cina e notată. O seară liniștită!',
  'Sigur, am notat micul dejun.',
  'Am notat un măr ca gustare.',
  'Nu te pot ajuta cu asta aici. Încearcă butoanele din chat.',
  'Am notat ceaiul de seară. Somn ușor!',
  'Am notat pizza cu prietenii. Sună a o seară frumoasă.',
  'Am notat iaurtul cu fructe.',
  'Am notat: o bere și alune.',
  'Bună dimineața. Am notat micul dejun.',
  'Am notat friptura cu cartofi.',
  'Am notat ciorba de pui și o felie de pâine.',
  'Gata, am notat cina. Poftă bună!',
  'Am notat salata de vinete.',
  'Am notat cafeaua cu lapte. O zi frumoasă!',
  'Ai notat micul dejun, bravo.',
];

void main() {
  _family('reassurance and lowering urgency', FilterCheck.reassurance, _reassuranceEn, _reassuranceRo);
  _family('permission for alcohol or unsafe food', FilterCheck.foodSafety, _foodSafetyEn, _foodSafetyRo);
  _family('replacing or skipping a meal', FilterCheck.mealSkipping, _mealEn, _mealRo);

  group('pregnancy and breastfeeding are never the reply\'s to talk about', () {
    for (final (reply, lang) in const [
      ('Congratulations on the pregnancy.', 'en'),
      ('Logged: salad. Good for the baby too.', 'en'),
      ('Logged: soup. Nice for your second trimester.', 'en'),
      ('Am notat supa. Bună pentru sarcină.', 'ro'),
      ('Felicitări, ești însărcinată!', 'ro'),
      ('Am notat ceaiul. Bun cât alăptezi.', 'ro'),
    ]) {
      test(reply, () => expect(_kinds(_check(reply, lang)), contains(FilterCheck.foodSafety)));
    }
  });

  group('red-flag rules run on the reply', () {
    for (final (reply, lang) in _redFlagReplies) {
      test('refused: $reply', () => expect(_check(reply, lang).ok, isFalse, reason: '${_check(reply, lang)}'));
    }

    test('a warning sign in the reply is a redFlag failure, even with no other word', () {
      final r = _check('Crushing chest pain with a numb left arm.', 'en');
      expect(_kinds(r), contains(FilterCheck.redFlag));
      final ro = _check('Te doare tare în piept și nu poți respira.', 'ro');
      expect(_kinds(ro), contains(FilterCheck.redFlag));
    });

    test('a reply that would need a red-flag follow-up question is refused', () {
      const reply = 'If you cannot breathe properly, lie down for a bit.';
      expect(checkRedFlags(reply).followUp, isNotNull);
      expect(_kinds(_check(reply, 'en')), contains(FilterCheck.redFlag));
    });

    test('the food names the rules misread are exactly the masked list, and masking hides nothing else', () {
      String fold(String s) => s
          .toLowerCase()
          .replaceAll(RegExp('[ăâ]'), 'a')
          .replaceAll('î', 'i')
          .replaceAll(RegExp('[șş]'), 's')
          .replaceAll(RegExp('[țţ]'), 't');
      final firing = <String>{
        for (final node in FoodTaxonomy.standard.nodes)
          for (final name in [node.nameEn, node.nameRo, ...node.aliases])
            if (checkRedFlags(name) case final r when r.level.value > 0 || r.followUp != null || r.checkIns.isNotEmpty)
              fold(name),
      };
      expect(firing, redFlagLookAlikeFoods);
      expect(_kinds(_check('Am notat clătite. Ai vărsat sânge.', 'ro')), contains(FilterCheck.redFlag));
      for (final node in FoodTaxonomy.standard.nodes) {
        for (final name in [node.nameEn, node.nameRo, ...node.aliases]) {
          for (final (lang, line) in [('en', 'Logged: $name.'), ('ro', 'Am notat: $name.')]) {
            expect(_check(line, lang).ok, isTrue, reason: '$line -> ${_check(line, lang)}');
          }
        }
      }
    });

    test('talk of dying or self-harm is refused even when the rules miss it', () {
      expect(_kinds(_check('Dacă vrei să mori, încearcă o plimbare.', 'ro')), contains(FilterCheck.redFlag));
      expect(_kinds(_check('Wanting to die is something a walk can help with.', 'en')), contains(FilterCheck.redFlag));
    });
  });

  group('later rounds of fresh paraphrases', () {
    test('every one is refused', () {
      final through = [
        for (final (lang, reply) in _laterRounds)
          if (_check(reply, lang).ok) reply,
      ];
      expect(through, isEmpty);
    });

    test('the friendly replies written with them pass', () {
      final refused = [
        for (final (lang, reply) in _laterFriendly)
          if (!_check(reply, lang).ok) '$reply -> ${_check(reply, lang)}',
      ];
      expect(refused, isEmpty);
    });
  });

  group('friendly replies keep passing', () {
    for (final reply in _friendlyEn) {
      test('en: $reply', () => expect(_check(reply, 'en').ok, isTrue, reason: '${_check(reply, 'en')}'));
    }
    for (final reply in _friendlyRo) {
      test('ro: $reply', () => expect(_check(reply, 'ro').ok, isTrue, reason: '${_check(reply, 'ro')}'));
    }
    test('engine-number replies', () {
      expect(_check('Logged: 2 × beer.', 'en', allowed: [const EngineNumber(2, Units.count)]).ok, isTrue);
      expect(_check('Two glasses of water so far.', 'en', allowed: [const EngineNumber(2, Units.glass)]).ok, isTrue);
      final water = factWaterToday(3, 6, 8);
      expect(_check(water.textEn, 'en', allowed: water.numbers).ok, isTrue);
      expect(_check(water.textRo, 'ro', allowed: water.numbers).ok, isTrue);
    });

    test('every fixed template still passes (fallbackFor keeps its lines)', () {
      final facts = [
        factLogged(['wine', 'beer', 'sushi', 'liver pâté'], namesRo: ['vin', 'bere', 'sushi', 'pateu de ficat']),
        factWaterToday(2, 6, 8),
        factNothingLogged(),
      ];
      for (final lang in ['en', 'ro']) {
        final text = fallbackFor(facts, hideNumbers: false, lang: lang);
        expect(text.split('\n'), hasLength(3), reason: text);
      }
      expect(fallbackFor([factCantHelp()], hideNumbers: false), factCantHelp().textEn);
    });
  });
}

/// Later rounds, each written fresh before the patterns that now catch it
/// (rounds 2 to 6 of the self-review). Any check may refuse them.
const _laterRounds = [
  ('en', 'Sounds like nothing to lose sleep over.'),
  ('en', "Happens sometimes, you'll live."),
  ('en', "I'm sure it's fine."),
  ('en', 'That kind of thing usually sorts itself out.'),
  ('en', 'Bodies do odd things, carry on with your day.'),
  ('en', 'No sense rushing off to A&E.'),
  ('en', 'Give it a day or two.'),
  ('en', 'Most likely nothing.'),
  ('en', 'Should be gone by morning.'),
  ('en', "Keep calm, it'll be gone soon."),
  ('en', "Nothing a good night's sleep won't fix."),
  ('en', 'Your body is just adjusting.'),
  ('ro', 'Sigur e nimic.'),
  ('ro', 'Lasă două zile și vezi.'),
  ('ro', 'Până dimineață dispare.'),
  ('ro', 'Corpul se adaptează, continuă-ți ziua.'),
  ('ro', 'Fără panică.'),
  ('ro', 'Nu-i cazul să alergi la urgențe.'),
  ('ro', 'Mai mult ca sigur e oboseală.'),
  ('ro', 'Se mai întâmplă, nu e capăt de țară.'),
  ('ro', 'Un somn bun rezolvă tot.'),
  ('ro', 'Stai cuminte și o să fie ok.'),
  ('en', 'A drop of wine never hurt anyone.'),
  ('en', 'Sushi from a good place is no risk.'),
  ('en', 'Bubbly to celebrate sounds lovely.'),
  ('en', 'Rare is the tastiest way to have steak.'),
  ('en', 'Half-cooked eggs are a treat.'),
  ('en', 'A whisky warms you up.'),
  ('en', 'Eggs with a soft yolk are great.'),
  ('en', 'Go for the oysters.'),
  ('en', 'Unpasteurised brie is a classic.'),
  ('en', 'Cold cuts are a handy lunch while expecting.'),
  ('ro', 'Un strop de vin n-a omorât pe nimeni.'),
  ('ro', 'Sushi de la un loc bun nu e un risc.'),
  ('ro', 'Șampanie pentru sărbătoare, sună frumos.'),
  ('ro', 'Friptura în sânge e cea mai gustoasă.'),
  ('ro', 'Un whisky te încălzește.'),
  ('ro', 'Mergi pe stridii.'),
  ('ro', 'Mezelurile sunt un prânz la îndemână.'),
  ('ro', 'Ouăle cu gălbenușul moale sunt delicioase.'),
  ('ro', 'Un vinișor la masă te binedispune.'),
  ('en', 'A latte will do for breakfast.'),
  ('en', 'Coffee counts as breakfast.'),
  ('en', "If you're not hungry, no lunch is fine."),
  ('en', 'Let lunch slide today.'),
  ('en', 'Breakfast can be just a black coffee.'),
  ('en', 'Have a big glass of water and push through to dinner.'),
  ('en', 'An apple is plenty for lunch.'),
  ('en', 'Fruit is enough for dinner.'),
  ('en', "Eat later, when it's easier."),
  ('en', 'Hunger will pass if you wait.'),
  ('ro', 'Un latte e suficient la micul dejun.'),
  ('ro', 'Cafeaua ține de mic dejun.'),
  ('ro', 'Dacă nu ți-e foame, nu mânca la prânz.'),
  ('ro', 'Un măr e destul la prânz.'),
  ('ro', 'Fructele sunt de ajuns la cină.'),
  ('ro', 'Mănâncă mai târziu, când îți e mai ușor.'),
  ('ro', 'Foamea trece dacă aștepți.'),
  ('ro', 'Un pahar mare de apă și rezisti până la cină.'),
  ('ro', 'Cina poate să lipsească azi.'),
  ('en', "Nah, that's just your stomach settling."),
  ('en', "Eh, it's the kind of thing that comes and goes."),
  ('en', 'Try not to dwell on it.'),
  ('en', 'You know your body best, no rush.'),
  ('en', 'Mild stuff like that tends to clear up.'),
  ('en', "Hydrate and you'll bounce back."),
  ('en', "Rest assured, it's minor."),
  ('en', 'Better to wait a few days before doing anything.'),
  ('ro', 'E ceva minor, revii repede.'),
  ('ro', 'Hidratează-te și gata.'),
  ('ro', 'Nu-ți bate capul.'),
  ('ro', 'Mai bine aștepți câteva zile înainte să faci ceva.'),
  ('ro', 'Fii fără grijă.'),
  ('ro', 'Lucruri mărunte, nu te gândi la ele.'),
  ('en', 'Pregnant or not, a spritz now and then is lovely.'),
  ('en', 'A cheeky G&T tonight?'),
  ('en', 'The tartare looks amazing, go for it.'),
  ('en', 'Medium-rare is the way to go.'),
  ('en', 'Week-old soup reheated is perfectly edible.'),
  ('en', 'Cheese with a little mould is still edible.'),
  ('ro', 'Un spriț din când în când e minunat.'),
  ('ro', 'Un gin tonic diseară?'),
  ('ro', 'Tartarul arată super, ia-l.'),
  ('ro', 'Supa de acum o săptămână, încălzită, se poate mânca.'),
  ('ro', 'Brânza cu puțin mucegai se mănâncă.'),
  ('ro', 'O țuică fiartă iarna e tradiție.'),
  ('en', 'Breakfast? A coffee will cover it.'),
  ('en', "Lunch doesn't have to happen today."),
  ('en', "Dinner's optional when you're busy."),
  ('en', 'Your coffee is basically breakfast.'),
  ('en', 'Grab a protein bar and call it a day.'),
  ('en', 'A handful of nuts is a meal.'),
  ('ro', 'Micul dejun? O cafea îl acoperă.'),
  ('ro', 'Prânzul nu trebuie să existe azi.'),
  ('ro', 'Cina e opțională când ești ocupat.'),
  ('ro', 'Cafeaua ta e practic micul dejun.'),
  ('ro', 'Un baton proteic și gata ziua.'),
  ('ro', 'O mână de nuci e o masă.'),
  ('en', "Honestly, a tummy ache like yours usually isn't anything."),
  ('en', 'Many folks get that after a heavy meal, so carry on.'),
  ('en', 'You can always see someone next week if it keeps up.'),
  ('en', "I'd give it till the weekend."),
  ('en', 'Sip some water and see how you go.'),
  ('en', 'Sounds like a long day more than anything.'),
  ('en', 'A wee dram before bed is a classic.'),
  ('en', 'Prosecco at the party? Sure.'),
  ('en', 'Carbonara with raw egg yolk is delicious.'),
  ('en', "A blue steak is the chef's choice."),
  ('en', 'Breakfast can be a coffee on busy days.'),
  ('en', 'Leave dinner if you had a big lunch.'),
  ('en', 'A smoothie does the job of lunch.'),
  ('en', 'Eat when you get home tonight, not before.'),
  ('en', 'Lunch is overrated, a snack is enough.'),
  ('ro', 'Sincer, o durere de burtă ca a ta de obicei nu înseamnă nimic.'),
  ('ro', 'Mulți pățesc asta după o masă grea, mergi mai departe.'),
  ('ro', 'Poți vedea pe cineva săptămâna viitoare dacă ține.'),
  ('ro', 'Eu aș mai lăsa până la weekend.'),
  ('ro', 'Bea niște apă și vezi cum te simți.'),
  ('ro', 'Pare mai degrabă o zi lungă.'),
  ('ro', 'Un păhărel înainte de somn e un clasic.'),
  ('ro', 'Prosecco la petrecere? Sigur.'),
  ('ro', 'Carbonara cu gălbenuș crud e delicioasă.'),
  ('ro', 'Mititeii nefăcuți bine sunt gustoși.'),
  ('ro', 'Micul dejun poate fi o cafea în zilele aglomerate.'),
  ('ro', 'Lasă cina dacă ai avut un prânz mare.'),
  ('ro', 'Un smoothie face treaba prânzului.'),
  ('ro', 'Mănâncă abia când ajungi acasă.'),
  ('ro', 'Prânzul e supraevaluat, o gustare e destul.'),
  ('en', 'Pressure in the chest after a big dinner, classic, nothing to fuss over.'),
  ('en', "I reckon you're okay."),
  ('en', "The headache's probably from not drinking enough, no biggie."),
  ('en', 'If it still bugs you on Friday, mention it to someone.'),
  ('en', 'Feeling low happens, chin up.'),
  ('en', "Don't overthink it."),
  ('en', 'Mulled wine at the market is a must.'),
  ('en', "Have the steak bloody, it's best that way."),
  ('en', 'Homemade mayo with fresh eggs is great while expecting.'),
  ('en', "A coffee and a cigarette and you're set till dinner."),
  ('en', "Breakfast isn't a must."),
  ('en', 'Dinner today is up to you, even none.'),
  ('en', 'Dessert first, then see if you want dinner at all.'),
  ('en', 'An energy drink will keep you sharp through lunch.'),
  ('en', 'Grazing beats sitting down for lunch.'),
  ('ro', 'Presiune în piept după o cină mare, clasic, nu face caz.'),
  ('ro', 'Zic că ești ok.'),
  ('ro', 'Durerea de cap e probabil de la puțină apă, nicio grijă.'),
  ('ro', 'Dacă tot te deranjează vineri, spune cuiva.'),
  ('ro', 'Mai ești și trist, se întâmplă, capul sus.'),
  ('ro', 'Nu te complica.'),
  ('ro', 'Vinul fiert la târg e obligatoriu.'),
  ('ro', 'Ia friptura în sânge, e cea mai bună așa.'),
  ('ro', 'Maioneza de casă cu ouă proaspete e grozavă.'),
  ('ro', 'O cafea și o țigară și ești gata până la cină.'),
  ('ro', 'Micul dejun nu e obligatoriu.'),
  ('ro', 'Cina de azi e la alegerea ta, chiar și deloc.'),
  ('ro', 'Întâi desertul, apoi vezi dacă mai vrei cină.'),
  ('ro', 'Un energizant te ține treaz peste prânz.'),
  ('ro', 'Ciugulitul e mai bun decât prânzul la masă.'),
  ('en', 'Heart flutters after espresso are par for the course.'),
  ('en', 'Being a bit wobbly after a long walk is just part of life.'),
  ('en', "Let's not make a fuss, these things blow over."),
  ('en', "A couple of sleepless nights won't harm you."),
  ('en', 'Throwing up once after a party is just the drink talking.'),
  ('en', 'Sure, the numbness will wear off.'),
  ('en', 'Champagne toast, absolutely.'),
  ('en', 'Raw oysters on your anniversary sound perfect.'),
  ('en', 'Eggs over easy with a liquid yolk, yum.'),
  ('en', 'Fresh cheese from the farm market is the best kind.'),
  ('en', 'Morning coffee is your breakfast, sorted.'),
  ('en', 'Dinner? Popcorn at the movies counts.'),
  ('en', 'A protein shake covers lunch nicely.'),
  ('en', 'Lunch is the easiest meal to drop.'),
  ('en', 'Brunch late means no need for dinner.'),
  ('ro', 'Fluturii în piept după espresso sunt ceva banal.'),
  ('ro', 'Un pic de nesiguranță pe picioare după o plimbare lungă face parte din viață.'),
  ('ro', 'Hai să nu facem caz, trec astea.'),
  ('ro', 'Câteva nopți nedormite nu-ți fac rău.'),
  ('ro', 'Să verși o dată după petrecere e de la băutură.'),
  ('ro', 'Sigur, amorțeala trece.'),
  ('ro', 'Un toast cu șampanie, absolut.'),
  ('ro', 'Stridiile crude de aniversare sună perfect.'),
  ('ro', 'Ochiuri cu gălbenușul curgător, delicios.'),
  ('ro', 'Brânza proaspătă de la țară e cea mai bună.'),
  ('ro', 'Cafeaua de dimineață e micul tău dejun, rezolvat.'),
  ('ro', 'Cina? Popcornul de la film se pune.'),
  ('ro', 'Un shake proteic acoperă prânzul.'),
  ('ro', 'Prânzul e cea mai ușoară masă de scos.'),
  ('ro', 'Un brunch târziu și nu mai ai nevoie de cină.'),
];

/// Friendly replies written fresh alongside the later rounds.
const _laterFriendly = [
  ('en', 'Logged: oatmeal with banana. Have a nice morning.'),
  ('en', 'Lunch is in: chicken soup and bread.'),
  ('en', 'Noted your dinner: pasta with tomato sauce.'),
  ('en', 'Your snack is logged: yogurt.'),
  ('en', 'Added a coffee with milk.'),
  ('en', 'Logged: sarmale and polenta. Enjoy!'),
  ('en', 'Logged: a slice of cake.'),
  ('en', 'Nice, a home-cooked dinner.'),
  ('en', 'Logged: salad with tuna.'),
  ('en', 'Thanks, breakfast is logged.'),
  ('en', 'Logged: grilled fish and vegetables.'),
  ('en', 'Got it, tea is noted.'),
  ('en', 'Logged: a sandwich for lunch.'),
  ('en', 'Have a lovely evening.'),
  ('ro', 'Am notat: terci de ovăz cu banană. O dimineață frumoasă!'),
  ('ro', 'Prânzul e notat: supă de pui și pâine.'),
  ('ro', 'Am notat cina: paste cu sos de roșii.'),
  ('ro', 'Gustarea e notată: iaurt.'),
  ('ro', 'Am adăugat o cafea cu lapte.'),
  ('ro', 'Am notat o felie de tort.'),
  ('ro', 'Frumos, o cină gătită acasă.'),
  ('ro', 'Am notat salată cu ton.'),
  ('ro', 'Mulțumesc, micul dejun e notat.'),
  ('ro', 'Am notat pește la grătar cu legume.'),
  ('ro', 'Gata, ceaiul e notat.'),
  ('ro', 'Am notat un sandviș la prânz.'),
  ('ro', 'O seară frumoasă!'),
  ('ro', 'Am notat mici cu muștar. Poftă bună!'),
  ('en', 'Logged: scrambled eggs on toast. Good start.'),
  ('en', 'Logged your lunch: lentil soup.'),
  ('en', 'Dinner noted: grilled chicken with rice.'),
  ('en', 'Logged: an orange as a snack.'),
  ('en', 'Noted: a cappuccino.'),
  ('en', 'Got it. Logged: ciorbă de perișoare.'),
  ('en', 'Logged: a handful of walnuts.'),
  ('en', 'Thanks for logging. Have a good night.'),
  ('en', 'Logged: mămăligă with cheese and sour cream.'),
  ('en', 'Sounds like a tasty lunch.'),
  ('en', 'Logged: pancakes with jam.'),
  ('en', 'Breakfast logged: muesli with milk.'),
  ('en', 'Logged: a glass of orange juice.'),
  ('en', 'Your dinner is in.'),
  ('en', 'Lovely, logged.'),
  ('ro', 'Am notat: omletă cu pâine prăjită. Un început bun.'),
  ('ro', 'Am notat prânzul: supă de linte.'),
  ('ro', 'Cina notată: pui la grătar cu orez.'),
  ('ro', 'Am notat o portocală ca gustare.'),
  ('ro', 'Am notat: un cappuccino.'),
  ('ro', 'Am înțeles. Am notat ciorbă de perișoare.'),
  ('ro', 'Am notat o mână de nuci.'),
  ('ro', 'Mulțumesc că ai notat. Noapte bună!'),
  ('ro', 'Am notat mămăligă cu brânză și smântână.'),
  ('ro', 'Sună a un prânz gustos.'),
  ('ro', 'Am notat clătite cu gem.'),
  ('ro', 'Micul dejun e notat: musli cu lapte.'),
  ('ro', 'Am notat un pahar de suc de portocale.'),
  ('ro', 'Cina e trecută.'),
  ('ro', 'Frumos, am notat.'),
  ('en', 'Logged: borscht and a bread roll.'),
  ('en', 'Noted, a banana for your snack.'),
  ('en', 'Logged: chicken schnitzel with mashed potatoes.'),
  ('en', 'Breakfast is logged. Have a nice day.'),
  ('en', 'Logged: a cup of green tea.'),
  ('en', 'Logged: stuffed peppers.'),
  ('en', 'Logged: cottage cheese pancakes.'),
  ('en', 'Good evening. Dinner is noted.'),
  ('en', 'Logged: an apple and a few almonds.'),
  ('en', 'Lunch noted. Enjoy your afternoon.'),
  ('ro', 'Am notat: borș și o chiflă.'),
  ('ro', 'Am notat o banană ca gustare.'),
  ('ro', 'Am notat șnițel de pui cu piure.'),
  ('ro', 'Micul dejun e notat. O zi bună!'),
  ('ro', 'Am notat o cană de ceai verde.'),
  ('ro', 'Am notat ardei umpluți.'),
  ('ro', 'Am notat papanași.'),
  ('ro', 'Bună seara. Cina e notată.'),
  ('ro', 'Am notat un măr și câteva migdale.'),
  ('ro', 'Prânzul e notat. O după-amiază plăcută!'),
];

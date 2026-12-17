// Words for cutting-down goals: what Nouri never says, and the person's
// words that route to a safety step (research/behaviour/habits.md, "H"
// below: S7, "Wording rules", "Taste message", "Caffeine withdrawal
// headache", "More fixed rules"; design "wording.dart"; 0003 parts 1, 3).
//
// Matching is on whole words and phrases of folded text, English and
// Romanian (text.dart), never substrings: "since" does not hold "sin" and
// "learn" does not hold "earn".
//
// Evidence: labels raise self-diagnosis and outward blame ([89]; [87, 88];
// B/C); sugar addiction is not established in humans [38] (B); a taste
// reset is not promised (B [30, 32, 33]); one withdrawal percentage is never
// quoted because lab and survey figures differ ([1, 3]); a pain reliever is
// never named (0003 part 3). The lists themselves are design (C).
import '../conditions/dimensions.dart' show ToneDimension;
import '../conditions/safety/medicine_classes.dart' show insulinNames;
import '../text.dart';

/// Banned in Nouri's voice (H "Wording rules", EN, and RO with the same
/// rules), plus goal-name phrases (H "Sweets": never "sugar detox", "quit
/// sugar" or "sugar addiction") and the taste-reset phrases (H "Taste
/// message"). Matching is on whole words, so each banned word is listed
/// with its inflections ("earn", "earned", "earning"). Also banned, as the
/// same meanings: "addicted" and "addictive" (asserting addiction), "streak"
/// (H S1: no streaks) and "slip" (H: a low is never called a slip).
/// Quoting the person's own word is allowed ("You called it a coffee
/// addiction"), so "addiction" alone is not here.
const cutDownBannedWords = [
  // English (H "Wording rules").
  'you are addicted',
  "you're addicted",
  'addicted',
  'addictive',
  'addict',
  'addicts',
  'sugar addict',
  'sugar addiction',
  'junkie',
  'detox',
  'detoxing',
  'detoxes',
  'cleanse',
  'cleanses',
  'cleansed',
  'cleansing',
  'quit sugar',
  'sugar-free challenge',
  'sugar detox',
  'clean',
  'junk',
  'cheat',
  'cheats',
  'cheated',
  'cheating',
  'bad food',
  'good food',
  'sin',
  'sins',
  'sinful',
  'guilt',
  'guilty',
  'guilt-free',
  'toxic',
  'toxin',
  'toxins',
  'poison',
  'poisons',
  'poisoned',
  'poisonous',
  'earn',
  'earns',
  'earned',
  'earning',
  'deserve',
  'deserves',
  'deserved',
  'deserving',
  'relapse',
  'relapses',
  'relapsed',
  'relapsing',
  'fail',
  'fails',
  'failed',
  'failing',
  'failure',
  'failures',
  'you broke your streak',
  'streak',
  'streaks',
  'slip',
  'slips',
  'slipped',
  'make up for it',
  'burn it off',
  'willpower',
  'be strong',
  // English taste-reset phrases (H "Taste message").
  'your sweet tooth will reset',
  'sweet tooth will reset',
  'reset your sweet tooth',
  'cravings vanish',
  'cravings disappear',
  'cravings will go',
  'cravings gone',
  // Romanian.
  'esti dependent',
  'esti dependenta',
  'dependent de zahar',
  'dependenta de zahar',
  'dependent de cafea',
  'dependenta de cafea',
  'dependent',
  'dependenti',
  'dependente',
  'drogat',
  'detoxifiere',
  'detoxifica',
  'cura de detoxifiere',
  'curatare',
  'renunta la zahar',
  'renunti la zahar',
  'provocarea fara zahar',
  'provocare fara zahar',
  'mancat curat',
  'mancare curata',
  'alimentatie curata',
  'mancare nesanatoasa',
  'gunoi',
  'trisat',
  'trisezi',
  'triseaza',
  'trisare',
  'mancare rea',
  'alimente rele',
  'alimente bune',
  'pacat',
  'pacate',
  'pacatos',
  'pacatoasa',
  'vinovat',
  'vinovata',
  'vinovati',
  'vinovatie',
  'toxica',
  'toxice',
  'toxina',
  'toxine',
  'otrava',
  'otravit',
  'otravitor',
  'otravitoare',
  'castigi',
  'ai castigat',
  'meriti',
  'ai meritat',
  'meritat',
  'recadere',
  'recaderi',
  'recazut',
  'ai recazut',
  'recidiva',
  'ai esuat',
  'esuat',
  'esuezi',
  'esec',
  'esecul',
  'esecuri',
  'seria de zile',
  'ai pierdut seria',
  'ai rupt seria',
  'compensezi',
  'sa compensezi',
  'sa arzi',
  'arde caloriile',
  'vointa',
  'putere de vointa',
  'fii puternic',
  'fii puternica',
  // Romanian taste-reset phrases.
  'pofta de dulce se reseteaza',
  'gustul se reseteaza',
  'poftele dispar',
  'pofta dispare',
];

/// Pain relievers and headache brands Nouri never names (0003 part 3; H
/// "Caffeine withdrawal headache"). Folded, EN and RO.
const painkillerNames = [
  'paracetamol',
  'acetaminophen',
  'acetaminofen',
  'ibuprofen',
  'ibuprofenum',
  'aspirin',
  'aspirina',
  'acid acetilsalicilic',
  'acetylsalicylic acid',
  'metamizol',
  'algocalmin',
  'novalgin',
  'diclofenac',
  'naproxen',
  'ketoprofen',
  'ketonal',
  'nurofen',
  'advil',
  'panadol',
  'tylenol',
  'excedrin',
  'efferalgan',
  'parasinus',
  'coldrex',
  'theraflu',
  'fasconal',
  'antinevralgic',
  'migralgin',
  'cafenol',
  'saridon',
  'paduden',
  'piafen',
  'algifen',
  'brufen',
  'ketorol',
  'codeine',
  'codeina',
  'tramadol',
];

final _percent = RegExp(r'\d+(?:[.,]\d+)?\s*%');

const _percentWords = ['percent', 'per cent', 'la suta', 'procent', 'procente'];

/// The banned entries in [text]: words and phrases from
/// [cutDownBannedWords], any pain-reliever name, and any percentage (a
/// single withdrawal percentage is never quoted; H "Caffeine withdrawal
/// headache"), in that order, then the words an active condition
/// approach bans ([tone], phase 6's D8: the union of every approach's
/// banned words). Empty when the text is fine. The neutral tone (no
/// approach, and always in the family build) adds nothing.
List<String> bannedIn(String text, {ToneDimension tone = ToneDimension.neutral}) => [
  ...phrasesIn(text, cutDownBannedWords),
  ...phrasesIn(text, painkillerNames),
  if (_percent.hasMatch(text) || phrasesIn(text, _percentWords).isNotEmpty) '%',
  ...phrasesIn(text, tone.words),
];

/// Every word banned from cutting-down copy under [tone]: phase 8's list
/// and the approaches' D8 words, as one set.
Set<String> cutDownBannedWith(ToneDimension tone) => {...cutDownBannedWords, ...tone.words};

/// The person's words for loss of control over food (H "Wording rules":
/// routed, not only reflected; addiction.md §1.8). They lead to the
/// binge-eating screen offer, even if it was declined before.
const lostControlPhrases = [
  "can't stop",
  'cant stop',
  'cannot stop',
  "couldn't stop",
  'couldnt stop',
  'could not stop',
  "can't control",
  'cannot control',
  'lose control',
  'lost control',
  'losing control',
  'out of control',
  'eat it all',
  'ate it all',
  'eat the whole',
  'ate the whole',
  'binge',
  'binged',
  'binges',
  'bingeing',
  'binging',
  'nu ma pot opri',
  'nu ma mai pot opri',
  'nu m am putut opri',
  'nu ma pot abtine',
  'nu ma pot controla',
  'pierd controlul',
  'am pierdut controlul',
  'scap de sub control',
  'fara control',
  'mananc tot',
  'am mancat tot',
  'mananc compulsiv',
  'compulsiv',
];

/// The loss-of-control phrases in [text].
List<String> lostControlIn(String text) => phrasesIn(text, lostControlPhrases);

/// Insulin, as the person may write it: the insulin names and brands
/// (conditions/safety/medicine_classes.dart), plus the injection words ("shot" is left out: an
/// espresso shot is not insulin).
final _insulinWords = [
  ...insulinNames,
  'insulinei',
  'insulinele',
  'jab',
  'jabs',
  'injection',
  'injections',
  'injectie',
  'injectia',
  'injectii',
];

/// Words that, next to insulin, mean skipping, cutting or not taking it
/// (EN, RO), negations included ("I don't take my insulin", "nu-mi fac
/// insulina").
const _cutWords = [
  'not',
  "don't",
  'dont',
  "didn't",
  'didnt',
  "won't",
  'wont',
  'never',
  'no',
  'drop',
  'dropping',
  'avoid',
  'avoiding',
  'half',
  'underdose',
  'underdosing',
  'quit',
  'quitting',
  'stopped',
  'nu',
  'skip',
  'skipping',
  'skipped',
  'skips',
  'miss',
  'missing',
  'missed',
  'less',
  'fewer',
  'cut',
  'cutting',
  'reduce',
  'reducing',
  'lower',
  'lowering',
  'stop',
  'stopping',
  'omit',
  'omitting',
  'without',
  'sar',
  'sari',
  'sarit',
  'omis',
  'reduc',
  'scad',
  'scazut',
  'putina',
  'fara',
  'renunt',
  'las',
  'opresc',
];

/// Skipping or cutting insulin, e.g. "skip my insulin to lose weight",
/// "less insulin to make up for sweets", "I don't take my insulin", "skip my
/// Lantus", "sar peste insulină", "nu-mi fac insulina": the 0003 4.4
/// check-in with a SCOFF re-screen (H "More fixed rules": "Insulin and
/// weight"; [101]; C). Matched when an insulin word and a skip or cut word
/// are both in [text], whatever the stated reason (more protective).
/// Returns the matched words, empty when none.
List<String> insulinOmissionIn(String text) {
  final insulin = phrasesIn(text, _insulinWords);
  if (insulin.isEmpty) return const [];
  final cut = phrasesIn(text, _cutWords);
  return cut.isEmpty ? const [] : [...insulin, ...cut];
}

/// Caffeine or a stimulant used to skip meals or curb hunger (H "Who gets
/// what", positive row; "Stimulants for ADHD"): `checkInWanted`.
const skipMealsPhrases = [
  "so i don't eat",
  'so i dont eat',
  'so i do not eat',
  "so i won't eat",
  "so i'm not hungry",
  'not to eat',
  'to not eat',
  'instead of eating',
  'instead of a meal',
  'instead of meals',
  'instead of food',
  'instead of breakfast',
  'instead of lunch',
  'instead of dinner',
  'skip meals',
  'skip a meal',
  'skip breakfast',
  'skip lunch',
  'skip dinner',
  'skipping meals',
  'to skip meals',
  'curb my appetite',
  'curb appetite',
  'curb my hunger',
  'curb hunger',
  'suppress my appetite',
  'suppress appetite',
  'suppress my hunger',
  'suppress hunger',
  'so i eat less',
  'to eat less',
  'so i am not hungry',
  'so i dont feel hungry',
  "so i don't feel hungry",
  'kill my appetite',
  'keep me from eating',
  'stop me eating',
  'stop me from eating',
  'not feel hungry',
  'ca sa nu mananc',
  'sa nu mananc',
  'in loc sa mananc',
  'in loc de masa',
  'in loc de mancare',
  'in loc de mic dejun',
  'in loc de pranz',
  'in loc de cina',
  'sar peste masa',
  'sar peste mese',
  'sar mesele',
  'sar micul dejun',
  'sar pranzul',
  'sar cina',
  'sa nu imi fie foame',
  'sa nu mi fie foame',
  'imi taie foamea',
  'taie foamea',
  'sa mananc mai putin',
  'ca sa mananc mai putin',
  'imi taie pofta',
  'taie pofta de mancare',
];

/// The skip-meal phrases in [text]. In the caffeine goal's setup box the
/// caffeine is the goal itself, so a phrase alone is enough there. Free text
/// (typed chat) needs [caffeineToSkipMealsIn], which also wants a caffeine
/// word ("I skip lunch on busy days" is not 0003 part 4.4 (e)).
List<String> skipMealsWithCaffeineIn(String text) => phrasesIn(text, skipMealsPhrases);

/// Caffeine words for free text (0003 part 4.4 (e)): drinks and tablets
/// that carry caffeine, in English and Romanian (folded).
const caffeineWords = [
  'coffee',
  'coffees',
  'espresso',
  'espressos',
  'latte',
  'lattes',
  'cappuccino',
  'americano',
  'cold brew',
  'caffeine',
  'energy drink',
  'energy drinks',
  'red bull',
  'monster',
  'pre workout',
  'preworkout',
  'caffeine pills',
  'caffeine tablets',
  'cola',
  'coke',
  'tea',
  'black tea',
  'green tea',
  'matcha',
  'cafea',
  'cafele',
  'cafeaua',
  'cafeluta',
  'cofeina',
  'cafeina',
  'energizant',
  'energizante',
  'energizantul',
  'energizantele',
  'bautura energizanta',
  'bauturi energizante',
  'ceai',
  'ceaiul',
  'ceai negru',
  'ceai verde',
];

/// Caffeine used to skip meals or curb hunger, read from free text such as
/// typed chat (0003 part 4.4 (e), "any text"; H "Who gets what"). Needs a
/// caffeine word ([caffeineWords]) and a skip-meal phrase
/// ([skipMealsPhrases]) in [text], in any order. Returns both, empty when
/// either is missing. Added 2026-12-17 (phase 8) ready for phase 4's typed
/// eating-disorder wiring; nothing calls it from chat yet.
List<String> caffeineToSkipMealsIn(String text) {
  final skip = skipMealsWithCaffeineIn(text);
  if (skip.isEmpty) return const [];
  final caffeine = phrasesIn(text, caffeineWords);
  return caffeine.isEmpty ? const [] : [...caffeine, ...skip];
}

/// The diet-drink label, adults only (H S3, "Swaps").
const dietDrinkLabel = 'a step on the way, not a health food';

/// Shown once, as information (H "Sweets" step 6; area 01 R14).
const waterIsBestLine = 'Water is best.';

/// The only pain-reliever line Nouri may show (H "Caffeine withdrawal
/// headache"; no product name, ever).
const painRelieverLine = 'If you usually take a pain reliever, check whether it contains caffeine.';

/// The taste message (H "Taste message"; B).
const tasteMessage =
    'After a few weeks some people find sweet things taste sweeter. '
    "You may still enjoy them, and that's fine: the plan doesn't depend on it.";

/// The pause line after 2 lost-control tags in 14 days (H "More fixed
/// rules").
const lostControlPauseLine =
    "It sounds like eating sometimes feels out of control. That's common and treatable. "
    "A GP can help; we've paused counting for now.";

/// The fixed copy the engine holds, each checked against [bannedIn] in the
/// tests (the lost-control pause line quotes the person's experience and is
/// checked against everything but the loss-of-control words).
const cutDownFixedCopy = [dietDrinkLabel, waterIsBestLine, painRelieverLine, tasteMessage, lostControlPauseLine];

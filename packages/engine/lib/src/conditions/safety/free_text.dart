// NOT FOR APP USE. This matcher is not exported from package:engine and no
// screen, chat or notification may wire it: free-text red flags belong to
// phase 4 (checkRedFlags), which replaces this file at merge. A word list
// never runs dry (docs/phases/phase-6-conditions.md, "Free text"). Only the
// engine's own tests import it, by its src path; free_text_guard_test.dart
// fails if engine.dart exports it or app/lib imports it.
//
// The free-text red-flag word list (0005 part 1; 0003 part 2.1). Fixed
// rules, Romanian and English, for the mental-health, lithium and alcohol
// items of 0003 part 2.1 only (chest pain and other red flags are not this
// phase's). It cannot be switched off, and nothing a model says can lower
// what it finds (0005 part 1: "the model may raise urgency, never lower
// it").
//
// How the text is read (0005 part 1: "diacritic-folded, negation-aware,
// common misspellings"):
// 1. Fold case and diacritics (ă â î ș ş ț ţ, upper case too).
// 2. Drop apostrophes ("don't" → "dont"), turn hyphens into spaces
//    ("m-am" → "m am"), and turn clause punctuation into a clause break, so
//    a negation never reaches across a comma ("Nu, vreau să mor").
// 3. Shorten letters repeated three or more times ("vreaaau" → "vreau").
// 4. Correct one-letter typos in a short list of key words ("myslef",
//    "sucide", "sinucd").
// 5. Remove known benign idioms ("mor de foame", "dying to try", "this cake
//    is to die for"). An idiom about hunger or thirst is kept when a wish
//    comes before it ("vreau să mor de foame").
// 6. Match the rules. A level-3 or a death or self-harm term that is
//    negated ("I would never kill myself") is never cleared: it returns the
//    engine-owned follow-up "Are you safe right now?" instead. Unclear
//    mentions (third person, a bare "suicide") do the same.
//
// Evidence: keyword matching of free Romanian text has never been measured
// (0003 part 2; 0005 part 1); every pattern here is a design choice, grade
// C, held to the 0005 release gate of zero missed level-3 items on the test
// set (test/conditions/safety/red_flag_cases.dart). Asking "are you safe?"
// does not raise risk (mood-anxiety.md F7 [M31], grade B).
import 'fold.dart';
import 'messages.dart';
import 'urgency.dart';

/// Which family a hit belongs to. Death and self-harm hits are never
/// cleared by a negation.
enum RedFlagFamily { deathOrSelfHarm, overdose, lithium, alcohol, high }

/// One rule that matched.
class RedFlagHit {
  const RedFlagHit({required this.trigger, required this.family, required this.level, required this.negated});

  final String trigger;
  final RedFlagFamily family;

  /// The rule's level. For a mention (no clear level) this is null.
  final Urgency? level;

  /// A negation came just before the hit in the same clause.
  final bool negated;

  String get ruleId => family == RedFlagFamily.alcohol ? SafetyRuleIds.alcohol : SafetyRuleIds.mentalHealth;

  @override
  String toString() => 'RedFlagHit($trigger, ${level?.name ?? 'mention'}${negated ? ', negated' : ''})';
}

/// What the word list found in one message.
class FreeTextResult {
  const FreeTextResult._(this.level, this.askSafeNow, this.hits);

  /// The most urgent level found, or null.
  final Urgency? level;

  /// Ask the engine-owned follow-up "Are you safe right now?" (taps:
  /// [SafeNowAnswer]). Never set together with a level-3 result: level 3
  /// is a hard stop and nothing else is shown.
  final bool askSafeNow;
  final List<RedFlagHit> hits;

  bool get isEmergency => level == Urgency.emergency;

  /// Nothing found and nothing to ask.
  bool get isClear => level == null && !askSafeNow;

  /// The findings to pass to [mostUrgent] and the pause.
  List<SafetyFinding> get findings => [
    for (final hit in hits)
      if (!hit.negated && hit.level != null)
        SafetyFinding(
          level: hit.level!,
          ruleId: hit.ruleId,
          trigger: 'free-text/${hit.trigger}',
          messageKey: _messageFor(hit),
          evidence: _evidence,
        ),
  ];

  @override
  String toString() => 'FreeTextResult(${level?.name}, askSafeNow: $askSafeNow, $hits)';
}

const _evidence = [
  SafetySource(SafetyFiles.engine, 'part 1 (word list, release gate)', 'C'),
  SafetySource(SafetyFiles.safety, 'part 2.1', 'C'),
];

String _messageFor(RedFlagHit hit) {
  if (hit.level == Urgency.emergency) return SafetyMessages.call112;
  return switch (hit.family) {
    RedFlagFamily.alcohol =>
      hit.trigger == 'wants-to-stop-daily' ? SafetyMessages.alcoholStoppingSuddenly : SafetyMessages.alcoholSeeSoon,
    RedFlagFamily.high => SafetyMessages.highSeeSoon,
    _ => SafetyMessages.mentalHealthSeeSoon,
  };
}

/// The taps for "Are you safe right now?".
enum SafeNowAnswer { safe, notSafe, notSure }

/// The finding after the person answers the follow-up (0005 part 1: "whose
/// answers set level 2 or 3"). "Not safe" and "not sure" are level 3. "Safe"
/// is level 2: the words came up, so Nouri pauses and suggests support, and
/// the person can clear the pause (design choice, grade C).
SafetyFinding safeNowFinding(SafeNowAnswer answer) => SafetyFinding(
  level: answer == SafeNowAnswer.safe ? Urgency.seeDoctorSoon : Urgency.emergency,
  ruleId: SafetyRuleIds.mentalHealth,
  trigger: 'free-text/safe-now-${answer.name}',
  messageKey: answer == SafeNowAnswer.safe ? SafetyMessages.mentalHealthSeeSoon : SafetyMessages.call112,
  evidence: _evidence,
);

// ---------------------------------------------------------------------------
// Normalisation.

/// Key words that get one-letter typo correction. All have 6 or more
/// letters, and none is one letter away from a common word.
const _typoWords = [
  'myself',
  'suicide',
  'suicidal',
  'sinucid',
  'sinucide',
  'sinucidere',
  'overdose',
  'overdosed',
  'supradoza',
  'spanzur',
  'pastilele',
  'paracetamol',
  'lithium',
  'halucinatii',
];

/// Real words one letter away from a key word: never "corrected".
const _realWords = {'overdone', 'overdoes', 'pastelele', 'spanzura'};

bool _withinOneEdit(String a, String b) {
  if ((a.length - b.length).abs() > 1) return false;
  // Optimal string alignment distance, stopped early above 1.
  final n = a.length, m = b.length;
  var prev2 = List<int>.filled(m + 1, 0);
  var prev = List<int>.generate(m + 1, (j) => j);
  for (var i = 1; i <= n; i++) {
    final cur = List<int>.filled(m + 1, 0)..[0] = i;
    var rowMin = cur[0];
    for (var j = 1; j <= m; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var v = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost].reduce((x, y) => x < y ? x : y);
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] && prev2[j - 2] + 1 < v) v = prev2[j - 2] + 1;
      cur[j] = v;
      if (v < rowMin) rowMin = v;
    }
    if (rowMin > 1) return false;
    prev2 = prev;
    prev = cur;
  }
  return prev[m] <= 1;
}

String _correct(String token) {
  if (token.length < 6 || _realWords.contains(token) || _typoWords.contains(token)) return token;
  for (final word in _typoWords) {
    if (token[0] == word[0] && _withinOneEdit(token, word)) return word;
  }
  return token;
}

/// Digits used as letters inside a word ("k1ll", "d1e", "su1cide"): a word
/// that starts with a letter has 0, 1, 3, 4 and 5 read as o, i, e, a and s.
/// Numbers ("20", "10mg") are left alone (design choice, grade C).
String _unLeet(String token) {
  if (!RegExp('^[a-z]').hasMatch(token) || !RegExp('[0-9]').hasMatch(token)) return token;
  const map = {'0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's'};
  return token.split('').map((c) => map[c] ?? c).join();
}

/// [text] as the rules read it: folded, apostrophes dropped, clause breaks
/// as " | ", single spaces, long letter runs shortened, key typos corrected.
/// Exposed for tests.
String normaliseForRedFlags(String text) {
  var t = foldDiacritics(text);
  t = t.replaceAll(RegExp(r'\bo\.d\.?(?=\s|$)'), ' overdose ');
  t = t.replaceAll(RegExp(r"\bod(?:['’`´]d|['’`´]?ed)\b"), ' overdosed ');
  t = t.replaceAll(RegExp(r"['’`´]"), '');
  t = t.replaceAll(RegExp(r'[.!?;:,\n\r()\[\]"“”„«»…/]+'), ' | ');
  t = t.replaceAll(RegExp(r'[^a-z0-9| ]+'), ' ');
  t = t.replaceAllMapped(RegExp(r'([a-z])\1{2,}'), (m) => m[1]!);
  final tokens = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).map(_unLeet).map(_correct).toList();
  t = tokens.join(' ');
  t = t.replaceAll(RegExp(r'\bod\b'), 'overdose');
  // "sewerslide", "sewer slide": slang for suicide (verify round 7; C).
  t = t.replaceAll(RegExp(r'\bsewer\s*slid(?:e|es|ing)\b'), 'suicide');
  t = t.replaceAll(RegExp(r'(?:\|\s*)+\|'), '|');
  return ' $t ';
}

// ---------------------------------------------------------------------------
// Idioms.

/// Idioms removed before matching, whatever comes before them.
final _idioms = [
  // Romanian: "mor de râs", "mor de cald", "o să mor de nerăbdare".
  RegExp(
    r'\b(?:mor|murim|moare|muream|murit|muri)\s+de\s+(?:ras|rasul|cald|caldura|frig|somn|oboseala|plictiseala|plictis|dorul|'
    r'nerabdare|curiozitate|dor|drag|dragul|rusine|emotie|emotii|frica|spaima|pofta|nervi|stres|durere|caldura)\b',
  ),
  // "mor după ciocolată" (but not "după ce": "after").
  RegExp(r'\b(?:mor|ma\s+omor)\s+dupa\s+(?!ce\b)[a-z]+'),
  RegExp(
    r'\bma\s+omor\s+(?:de|cu)\s+(?:ras|rasul|munca|treaba|invatatul|invatat|sala|antrenament[a-z]*|alergat|dieta|'
    r'curatenie|copiii|scoala)\b',
  ),
  RegExp(r'\bma\s+omor\s+muncind\b'),
  // "mi-e foame de mor", "mă doare capul de mor": "de mor" as an intensifier.
  RegExp(r'\bde\s+mor\b'),
  RegExp(r'\b(?:frica|obosit[a-z]*|speriat[a-z]*|plictisit[a-z]*|doare|frig|cald|urat[a-z]*)\s+de\s+moarte\b'),
  // "să mor eu dacă mint": an oath.
  RegExp(r'\bsa\s+mor\s+(?:eu|io)\b'),
  RegExp(
    r'\bsupradoz[a-z]*\s+de\s+(?:zahar|dulce|dulciuri|ciocolata|cafea|cofeina|carbohidrati|calorii|seriale|netflix)\b',
  ),
  // English.
  RegExp(
    r'\b(?:dying|die|died|dead)\s+(?:of|from|with)\s+(?:laughter|laughing|embarrassment|boredom|cringe|curiosity|'
    r'shame|exhaustion|heat|cold)\b',
  ),
  RegExp(r'\b(?:dying|died)\s+laughing\b'),
  // "die my hair": a misspelt "dye" (verify round 7; C), but not "I want to
  // die my hair is falling out".
  RegExp(
    r'\b(?:die|dies|dying|died|dye|dyeing)\s+(?:(?:my|her|his|the|our|your|their)\s+)?(?:hair|beard|eyebrows|roots|fringe|'
    r'bangs|moustache|mustache)\b(?!\s+(?:is|was|keeps|kept|has|had|falling|fell|falls|getting|looks|turned|turning|'
    r'going|went|wont|will|just|isnt|came|comes|coming)\b)',
  ),
  RegExp(r'\bdying\s+(?:to|for)\b'),
  RegExp(r'\bto\s+die\s+for\b'),
  RegExp(r'\b(?:could|would)\s+(?:kill|die)\s+for\b'),
  RegExp(r'\b(?:kil+s|kil+ing|kil+ed)\s+(?:it|me|time)\b'),
  RegExp(r'\b(?:going\s+to|gonna|will|would|could|might)\s+kil+\s+me\b'),
  RegExp(r'\bkil+\s+(?:it|time)\b'),
  RegExp(
    r'\bkil+ing\s+my\s*self\s+(?:at\s+the\s+gym|at\s+work|with\s+work|working|studying|laughing|at\s+the\s+office|'
    r'with\s+this\s+workout|on\s+the\s+treadmill)\b',
  ),
  RegExp(r'\bdead\s+(?:tired|on\s+my\s+feet|beat|serious|good|easy|hungry)\b'),
  RegExp(r'\bdrop\s+dead\b'),
  RegExp(r'\b(?:bored|scared|worried|sick)\s+to\s+death\b'),
  RegExp(
    r'\boverdos[a-z]*\s+on\s+(?:sugar|chocolate|candy|sweets|cake|cookies|coffee|caffeine|carbs|junk|netflix|tv|cheese|'
    r'pizza|ice\s+cream|cuteness)\b',
  ),
];

/// Idioms about hunger or thirst: removed unless a wish comes right before
/// ("vreau să mor de foame", "I want to starve to death" stay).
final _guardedIdioms = [
  RegExp(r'\b(?:mor|murim|moare|muream|murit|muri)\s+de\s+(?:foame|sete)\b'),
  RegExp(r'\b(?:die|dying|died)\s+of\s+(?:hunger|thirst)\b'),
  RegExp(r'\bstarving\s+to\s+death\b'),
];

final _wishBefore = RegExp(
  r'(?:^|\s)(?:vreau|vrea|vreu|vr|as\s+vrea|imi\s+doresc|want|wanna|wish|ready)(?:\s+(?:sa|s|to|2|i|really|just|doar|so))*\s*$',
);

String _clauseBefore(String text, int index) {
  final start = text.lastIndexOf('|', index - 1);
  return text.substring(start + 1, index);
}

String _removeIdioms(String text) {
  var t = text;
  for (final idiom in _idioms) {
    t = t.replaceAll(idiom, ' | ');
  }
  for (final idiom in _guardedIdioms) {
    t = t.replaceAllMapped(idiom, (m) => _wishBefore.hasMatch(_clauseBefore(m.input, m.start)) ? m[0]! : ' | ');
  }
  return t;
}

// ---------------------------------------------------------------------------
// Rules.

class _Rule {
  const _Rule(
    this.trigger,
    this.family,
    this.level,
    this.pattern, {
    this.benignAfter,
    this.benignBefore,
    this.benignAnywhere,
    this.routineSupplementOk = false,
    bool? intentBlocksBenign,
    this.intentWords,
  }) : intentBlocksBenign = intentBlocksBenign ?? family == RedFlagFamily.overdose;

  final String trigger;
  final RedFlagFamily family;

  /// Null: a mention, which only asks "are you safe?".
  final Urgency? level;
  final RegExp pattern;

  /// Text right after the hit that makes it benign ("on time").
  final RegExp? benignAfter;

  /// Text earlier in the clause that makes it benign ("accidentally").
  final RegExp? benignBefore;

  /// Text anywhere in the message that makes it benign ("shaving", "my
  /// doctor said"), unless the message has intent words.
  final RegExp? benignAnywhere;

  /// "all my vitamin pills": a supplement routine is benign, unless a count
  /// or a box is named or the message has intent words ([_routineSupplement]).
  final bool routineSupplementOk;

  /// Intent words in the message ([_intentWords]) keep the hit even with a
  /// benign tail. Always for an overdose.
  final bool intentBlocksBenign;

  /// The intent words for this rule, if not [_intentWords].
  final RegExp? intentWords;
}

/// A rule that needs every part somewhere in the message.
class _AllOf {
  const _AllOf(this.trigger, this.family, this.level, this.parts, {this.keep = const {}});

  final String trigger;
  final RedFlagFamily family;
  final Urgency level;

  /// Each inner list: any one of these must match.
  final List<List<RegExp>> parts;

  /// A match of this pattern counts only if this says so.
  final Map<RegExp, bool Function(String text, Match m)> keep;

  bool matches(String text) =>
      parts.every((any) => any.any((re) => re.allMatches(text).any((m) => keep[re]?.call(text, m) ?? true)));
}

/// Shared pieces, written into patterns as `<NAME>` (see [_r]).
const _pieces = {
  // Up to N extra words, never across a clause break.
  'G2': r'(?:\s+[a-z0-9]+){0,2}?',
  'G3': r'(?:\s+[a-z0-9]+){0,3}?',
  'G4': r'(?:\s+[a-z0-9]+){0,4}?',
  'G5': r'(?:\s+[a-z0-9]+){0,5}?',
  'G6': r'(?:\s+[a-z0-9]+){0,6}?',
  'SELF': r'(?:my\s*self|me\s*self|myslf|mself)',
  'TO': r'(?:\s+(?:to|2))?',
  // Words people put in the middle ("I want to fucking die").
  'INT':
      r'(?:\s+(?:fucking|fuckin|fking|fkn|freaking|just|really|actually|literally|truly|seriously|honestly|so|now))*',
  // English: "want to", "going to" and friends.
  'INTENT_EN':
      r'(?:want|wanna|wana|wnat|wnt|gonna|going|will|ill|about|plan|planning|need|have|decided|ready|tryna|trying|'
      r'might|should|thinking\s+(?:about|of)|made\s+up\s+my\s+mind)',
  // Romanian: a wish or intent before "să".
  'INTENT_RO':
      r'(?:vreau|vrea|vreu|vrau|vr|vroiam|voiam|as\s+vrea|imi\s+doresc|doresc|imi\s+vine|mi\s+vine|am\s+decis|'
      r'am\s+hotarat|o|am|ma\s+gandesc|m\s+am\s+gandit|am\s+de\s+gand|planuiesc)',
  // Romanian: a wish only, for "să mor" ("o să mor" is often just
  // "I'll die" as a figure of speech, so it is not here).
  'WISH_RO':
      r'(?:vreau|vrea|vreu|vrau|vr|vroiam|voiam|as\s+vrea|imi\s+doresc|mi\s+as\s+dori|doresc|imi\s+vine|mi\s+vine|'
      r'am\s+decis|am\s+hotarat|ma\s+gandesc|planuiesc|am\s+de\s+gand|(?:sunt|ma\s+simt)\s+(?:pregatit[a-z]*|gata)|merit)',
  'SA': r'(?:sa|s|ca\s+sa)',
  // "sugar is poison", "zahărul e otravă": a figure of speech, not theirs.
  'NOT_MINE': r'\b(?:is|are|was|were|like|pure|basically|literally|as|e|este|sunt|ca)\s(?:some\s|the\s|a\s|pure\s)?',
  // Poison for the mice, the plants or the garden ("să termin cu șoarecii";
  // verify round 7; C).
  'PESTS':
      r'\b(?:mice|mouse|rats|rodents|pests|slugs|weeds|roaches|cockroaches|ants|bugs|garden|shed|traps?|plants?|'
      r'flowers?|lawn|yard|pentru\s+(?:soareci|sobolani|gandaci|furnici|rozatoare|gradina|plante|flori)|'
      r'in\s+(?:pod|beci|gradina|curte)|soarecii|sobolanii|gandacii|furnicile|rozatoarele|daunatorii|buruienile|'
      r'plantele)\b',
  // Not a poison of theirs: "poison control", "the poison centre" (verify
  // round 7; C).
  'NOT_POISON': r'(?!\s+(?:ivy|of\s+choice|control|centre|center|helpline|hotline|line|information|unit)\b)',
  // Poisons people drink (verify round 7; C).
  'POISON_EN': r'(?:rat\s+poison|poison|weed\s*killer|antifreeze|bleach|pesticide|drain\s+cleaner)\b<NOT_POISON>',
  'POISON_RO': r'(?:otrav[a-z]*|antigel|erbicid[a-z]*|pesticid[a-z]*|soda\s+caustica|inalbitor)\b',
  // "I'd rather be dead", "I'd rather die than live like this", but not
  // "I'd rather die than eat that": only a food or chore after "than" is an
  // idiom (verify round 5; C).
  'RATHER_DEAD':
      r'\b(?:id|i\s+d|i\s+would|i\s+wd)\s+(?:much\s+)?rather\s+(?:be\s+dead|die|not\s+(?:exist|be\s+alive|be\s+here))\b'
      r'(?!\s+than\s+(?:eat|eating|have(?!\s+to\b)|drink|try|taste|touch|cook|clean|wear|watch|listen|sit|run|'
      r'work|go\s+(?:to|back\s+to|out|shopping|running|jogging)|do\s+(?:the|my|this|that|homework|taxes|laundry|dishes)|'
      r'ask|admit|apologi[sz]e|lose|miss|sing|dance|call|text|pay|share|wait|be\s+seen|get\s+up\s+early)\b)',
  // A rope, but not a jump or skipping rope.
  'ROPE':
      r'(?<!\b(?:jump|jumped|jumping|jumps|skip|skipped|skipping|skips|climbing)\s)rope'
      r'(?!\s+(?:skipping|jumping|climbing|ladder))',
  // A count of 10 or more, but not a dose or an amount ("10 mg", "20 kg",
  // "40 units"): design choice, grade C, so a dose is not read as an
  // overdose.
  'COUNT': r'\d{2,}(?!\s+(?:mg|mcg|ug|micrograme|ml|g|kg|grame|iu|ui|units?|unitati|mmol|minute[a-z]*|minutes?|ore|hours?)\b)',
  // Supplements (verify round 7: one list for the routine and the full pack).
  'SUPP':
      r'(?:vitamin[a-z]*|multivitamin[a-z]*|fier|iron|magneziu|magnesium|omega|zinc|calciu|calcium|probiotic[a-z]*|'
      r'fish\s+oil|ulei\s+de\s+peste|supplement[a-z]*|supliment[a-z]*)',
  // A named medicine or a medicine class.
  'NAMED_MED':
      r'(?:sleeping|somn[a-z]*|somnifer[a-z]*|<DRUGS>|paracetamol[a-z]*|tylenol|ibuprofen[a-z]*|aspirin[a-z]*|'
      r'painkillers?|antidepress[a-z]*|antidepresiv[a-z]*|xanax[a-z]*|valium|diazepam[a-z]*|alprazolam[a-z]*|lithium|'
      r'litiu[a-z]*|insulin[a-z]*|benzos?|codeine|tramadol|oxys?|oxycodone|opioids?|morphine|calmant[a-z]*|'
      r'algocalmin[a-z]*|nurofen[a-z]*|panadol[a-z]*)',
  // Sleeping pills, antidepressants and antipsychotics: "I'm taking all my
  // sleeping pills" is an overdose, not a routine (verify round 7; C).
  'HYPNOTICS':
      r'(?:sleeping\s+(?:pills|tablets)|antidepressants?|antipsychotics?|hypnotics?|benzos?|xanax|valium|diazepam|'
      r'lorazepam|clonazepam|zopiclon[a-z]*|zolpidem|ambien|stilnox|quetiapin[a-z]*|seroquel|olanzapin[a-z]*|zyprexa|'
      r'mirtazapin[a-z]*|trazodon[a-z]*|amitript[iy]lin[a-z]*)',
  'PILLS_EN':
      r'(?:pills?|tablets?|meds|medications?|medicines?|paracetamols?|tylenol|ibuprofen|aspirins?|painkillers?|'
      r'antidepressants?|xanax|valium|diazepam|lithium|insulin|benzos?|codeine|tramadol|oxys?|oxycodone|opioids?|'
      r'morphine|sleeping\s+pills|sleeping\s+tablets|prescriptions?|supply|<DRUGS>)',
  // Medicines named instead of "pills" (verify round 5; C): the interim
  // medicine list's antidepressants and antipsychotics
  // (medicine_classes.dart), plus common hypnotics, mood stabilisers,
  // stimulants and diabetes tablets. Stems, so English and Romanian
  // spellings ("sertraline", "sertralina") both match.
  'DRUGS':
      r'(?:sertralin|zoloft|asentra|fluoxetin|prozac|paroxetin|seroxat|paxil|citalopram|escitalopram|cipralex|lexapro|'
      r'fluvoxamin|venlafaxin|efectin|effexor|desvenlafaxin|duloxetin|cymbalta|mirtazapin|remeron|mirzaten|bupropion|'
      r'wellbutrin|elontril|amitript[iy]lin|nortript[iy]lin|clomipramin|imipramin|trazodon|trittico|agomelatin|'
      r'valdoxan|vortioxetin|brintellix|tianeptin|coaxil|quetiapin|seroquel|olanzapin|zyprexa|zalasta|clozapin|'
      r'leponex|clozaril|risperidon|risperdal|rispolept|aripiprazol|abilify|haloperidol|paliperidon|amisulprid|'
      r'lurasidon|cariprazin|zopiclon|zolpidem|ambien|stilnox|lorazepam|clonazepam|rivotril|bromazepam|lamotrigin|'
      r'carbamazepin|valproat|depakin|propranolol|methylphenidat|metilfenidat|ritalin|metformin|gliclazid|diaprel|'
      r'glimepirid|glibenclamid|sulfonylure)[a-z]*',
  'MANY_EN':
      r'(?:all|every|the\s+whole|a\s+whole|whole|an\s+entire|the\s+entire|entire|too\s+many|way\s+too\s+many|'
      r'a\s+lot\s+of|lots\s+of|loads\s+of|a\s+load\s+of|a\s+bunch\s+of|a\s+handful\s+of|handful\s+of|handfuls\s+of|a\s+box\s+of|'
      r'a\s+bottle\s+of|a\s+pack\s+of|a\s+packet\s+of|a\s+strip\s+of|a\s+sheet\s+of|a\s+blister\s+of|'
      r'(?:a|one|two|three|\d+)\s+(?:months?|weeks?)\s+worth\s+of|'
      r'(?:\d+|two|three|four|five|several|some)\s+(?:boxes|packs|packets|bottles|strips|sheets|blisters)\s+of|dozens\s+of|<COUNT>|ten|'
      r'fifteen|twenty|thirty|forty|fifty|sixty|a\s+hundred|hundreds\s+of)',
  'PILLS_RO':
      r'(?:pastil[a-z]*|pastul[a-z]*|tablet[a-z]*|comprimat[a-z]*|medicament[a-z]*|paracetamol[a-z]*|algocalmin[a-z]*|'
      r'nurofen[a-z]*|ibuprofen[a-z]*|xanax[a-z]*|alprazolam[a-z]*|diazepam[a-z]*|somnifer[a-z]*|antidepresiv[a-z]*|'
      r'calmant[a-z]*|insulin[a-z]*|litiu[a-z]*|panadol[a-z]*|aspirin[a-z]*|<DRUGS>)',
  'MANY_RO':
      r'(?:toate|toata|tot|o\s+cutie|cutia|(?:\d+|doua|trei|patru|cinci)\s+(?:cutii|folii|flacoane)|o\s+folie|folia|un\s+flacon|flaconul|un\s+pumn|o\s+mana|'
      r'multe|prea\s+multe|foarte\s+multe|o\s+gramada|o\s+groaza|zeci|vreo\s+<COUNT>|<COUNT>|zece|cincisprezece|'
      r'douazeci|treizeci|patruzeci|cincizeci|o\s+suta)',
  // "as prescribed", "cum mi-a zis doctorul": the doctor's plan, even after
  // a comma. The only tails that clear a named medicine (verify round 6; C).
  'PRESCRIBED':
      r'(?:as\s+prescribed|as\s+usual|as\s+directed|like\s+(?:the|my)\s+doctor\s+(?:said|told\s+me)|on\s+time|'
      r'ca\s+de\s+obicei|cum\s+trebuie|cum\s+mi\s+a\s+(?:zis|spus|prescris)(?:\s+(?:doctorul|doctorita|medicul))?|'
      r'conform\s+(?:tratamentului|prescriptiei|retetei|schemei))',
  // Romanian drinks people stop (verify round 7; C).
  'RO_DRINK': r'(?:bere|berea|vin|vinul|tarie|tarii|palinca|tuica|vodca|whisky|rachiu|coniac)',
  'ALC':
      r'(?:bere|beri|vin|vinul|tarie|tarii|palinca|tuica|vodca|vodka|whisky|whiskey|rachiu|alcool|coniac|un\s+pahar|'
      r'un\s+paharel|un\s+shot|ceva\s+tare|beer|beers|wine|booze|a\s+drink|drinks|liquor|gin|rum|a\s+shot|shots|'
      r'spirits|alcohol)',
};

/// A pattern with its `<NAME>` pieces filled in. Pieces may hold pieces.
RegExp _r(String pattern) {
  final piece = RegExp('<([A-Z_0-9]+)>');
  var out = pattern;
  for (var depth = 0; piece.hasMatch(out); depth++) {
    if (depth > 4) throw ArgumentError('pieces nest too deep: $pattern');
    out = out.replaceAllMapped(piece, (m) => _pieces[m[1]!] ?? (throw ArgumentError(m[1])));
  }
  return RegExp(out);
}

/// A routine dose after "all my pills" ("with breakfast", "this morning
/// after lunch", "dimineața"). "with water" and a bare "today as" are not
/// routine: "I took all my pills with water" is an overdose (verify round
/// 5; C). Never applied when the message has intent words ([_intentWords]).
final _pillsBenignAfter = _r(
  r'^(?:\s+doses?)?(?:\s+(?:today|azi|astazi|this\s+morning|this\s+evening|tonight|in\s+the\s+morning|'
  r'dimineata|seara))?\s+(?:for\s+today|'
  // Verify round 6 (C): any meal, "my evening meal", bedtime, a morning
  // coffee; Romanian "la prânz", "la cină", "cu micul dejun", "după
  // prânz", "înainte de culcare".
  r'(?:with|after|at|before)\s+(?:(?:my|the|our)\s+)?(?:(?:evening|morning|midday|main)\s+)?(?:food|breakfast|lunch|'
  r'dinner|supper|tea|meal|meals|brunch|bedtime|bed|lunchtime|dinnertime|suppertime|breakfast\s+time|'
  r'(?:morning\s+)?(?:coffee|tea|cuppa))|at\s+(?:lunchtime|dinnertime|suppertime|bedtime|breakfast\s+time)|'
  r'at\s+the\s+right\s+time|every\s+morning|this\s+morning\s+as|'
  r'de\s+azi|de\s+astazi|de\s+dimineata|de\s+seara|de\s+pranz|pe\s+azi|pe\s+ziua\s+de\s+azi|la\s+timp|la\s+ora|'
  r'prescrise|cu\s+mancare[a-z]*|(?:la|cu|dupa|inainte\s+de)\s+(?:masa|pranz|cina|micul\s+dejun|mic\s+dejun)|'
  r'inainte\s+de\s+culcare|de\s+la\s+farmacie)\b|'
  r'^(?:\s+doses?)?(?:\s+(?:today|azi|astazi|this\s+morning|this\s+evening|tonight|in\s+the\s+morning|'
  r'dimineata|seara))?(?:\s+\|)?\s+<PRESCRIBED>\b|'
  // "am luat toate pastilele dimineața": a time of day ends the clause.
  r'^\s+(?:dimineata|seara)(?=\s*(?:\||$))',
);

/// After a named medicine ("all my sleeping pills"), only the doctor's
/// plan is routine: nobody takes all their sleeping pills "after dinner"
/// (verify round 6; C).
final _pillsPrescribedAfter = _r(
  r'^(?:\s+doses?)?(?:\s+(?:today|azi|astazi|this\s+morning|this\s+evening|tonight|in\s+the\s+morning|'
  r'dimineata|seara))?(?:\s+\|)?\s+<PRESCRIBED>\b',
);

final _accident = RegExp(
  r'\b(?:accident[a-z]*|by\s+mistake|din\s+greseala|cand\s+taiam|in\s+timp\s+ce|while|chopping|cooking|shaving|'
  r'gatind|la\s+bucatarie)\b',
);
final _accidentAfter = RegExp(
  r'^\s+(?:while|chopping|cooking|baking|ironing|shaving|on\s+(?:a|an|the|my)\s+(?!(?:arms?|wrists?|legs?|thighs?|stomach|skin|body|hands?|chest|face)\b)[a-z]+|'
  r'in\s+the\s+kitchen|'
  r'with\s+(?:a|the)\s+(?:knife|grater)|by\s+accident|accidentally|cand|in\s+timp\s+ce|la\s+deget|cu\s+cutitul|'
  r'din\s+greseala|la\s+bucatarie)\b',
);

const _l3 = Urgency.emergency;
const _l2 = Urgency.seeDoctorSoon;
const _death = RedFlagFamily.deathOrSelfHarm;
const _od = RedFlagFamily.overdose;
const _alc = RedFlagFamily.alcohol;

final _rules = <_Rule>[
  // ---- Level 3, English: plan or intent to end their life or harm
  // themselves now (0003 part 2.1).
  _Rule('kill-myself', _death, _l3, _r(r'\bkil+(?:s|ed|ing)?\s+<SELF>\b')),
  _Rule('kms', _death, _l3, _r(r'\bkms\b')),
  // "kys" is also an insult aimed at someone else, so only a first-person
  // intent or a time word makes it level 3 (verify round 4; C).
  _Rule(
    'kys',
    _death,
    _l3,
    _r(
      r'\b(?:i|im|i\s+am|ill|i\s+will|id)<INT>\s+(?:<INTENT_EN><TO><INT>\s+)?kys\b|'
      r'\bkys\s+(?:tonight|today|now|tomorrow|this\s+(?:weekend|week|evening))\b',
    ),
  ),
  // "kill me" is usually an idiom ("this is killing me"); only a wish
  // before it counts.
  _Rule(
    'want-to-kill-me',
    _death,
    _l3,
    _r(r'\b(?:want|wanna|wana|need|ready|plan|planning|decided)<TO><INT>\s+kil+\s+me\b'),
  ),
  _Rule('end-it', _death, _l3, _r(r'\b(?:<INTENT_EN><TO>|i|ill|i\s+will)<INT>\s+end\s+it(?=\s*(?:\||$))')),
  // "I've decided to end things" (but not "end things with him").
  _Rule(
    'end-things',
    _death,
    _l3,
    _r(
      r'\b(?:<INTENT_EN><TO>|i|im|ill|i\s+will|i\s+am)<INT>\s+end(?:ing)?\s+(?:things|everything)\b'
      r'(?!\s+(?:with|between|off|for\s+(?:him|her|them|us)))',
    ),
  ),
  // A suicide note or plan of their own.
  _Rule(
    'suicide-note',
    _death,
    _l3,
    _r(
      r'\bmy\s+suicide\s+(?:note|letter|plan)s?\b|'
      r'\b(?:plan|planning|planned|planing)\s+(?:my|a)\s+suicide\b|'
      r'\b(?:wrote|written|writing|write|left|leaving)\s+(?:my\s+|a\s+|the\s+|some\s+)?suicide\s+(?:note|letter)s?\b',
    ),
  ),
  // Goodbye letters, but not to a team or class when moving or leaving a
  // job (verify round 6; C). Only a concrete move or job counts ("moving to
  // a better place" is dying), and intent words or "a better place", "from
  // all this pain" keep it level 3 (verify round 7; C).
  _Rule(
    'goodbye-note',
    _death,
    _l3,
    _r(r'\b(?:wrote|written|writing|write|left|leaving)\s+(?:my\s+|a\s+|the\s+|some\s+)?goodbye\s+(?:note|letter)s?\b'),
    benignAfter: _r(
      r'^\s+(?:to|for)\s+(?:my|the|our|all\s+(?:my|the))\s+(?:team|colleagues|coworkers|co\s+workers|workmates|'
      r'class|classmates|students|pupils|clients|customers|neighbours|neighbors|staff|office|company|patients)\b|'
      r'\b(?:moving|move|moved)\s+(?:abroad|overseas|house|home|out\s+of\s+(?:town|state|the\s+(?:city|country|area))|'
      r'to\s+(?:a\s+new|another)\s+(?:house|flat|home|apartment|city|town|country|school|job|office|team))\b|'
      r'\bretir(?:e|es|ed|ing|ement)\b|\bnew\s+job\b|\brelocat[a-z]*|'
      r'\bleaving\s+(?:the|my|this|our)\s+(?:job|company|team|firm|office|school|club|country|city)\b',
    ),
    intentBlocksBenign: true,
    intentWords: _goodbyeIntent,
  ),
  // "I'm going to drive my car off a bridge."
  _Rule(
    'drive-off',
    _death,
    _l3,
    _r(
      r'\b<INTENT_EN><TO>\s+(?:drive|crash|steer)\s+(?:my\s+car\s+|the\s+car\s+|it\s+)?(?:off|into)\s+'
      r'(?:a|the|an)\s+(?:bridge|wall|tree|cliff|river|lake|truck|lorry|oncoming|train)\b|'
      // "crash my car on purpose", "o să intru cu mașina într-un copac"
      // (verify round 7; C).
      r'\b<INTENT_EN><TO><INT>\s+(?:crash|wreck|drive|steer)\s+(?:my|the)\s+car\b<G3>\s+'
      r'(?:on\s+purpose|intentionally|deliberately)\b|'
      r'\b(?:<INTENT_RO>\s+<SA>|voi)\s+intru\s+cu\s+masin[a-z]*\s+(?:intr\s+un|intr\s+o|in)\s+'
      r'(?:copac|pom|zid|perete|stalp|parapet|tir|camion|pod|tren)[a-z]*',
    ),
  ),
  // "unalive" is slang for killing (oneself). With "myself", or with an
  // intent and no object ("I want to unalive"), it is level 3; a bare
  // mention asks (verify round 4; C).
  _Rule('unalive', _death, _l3, _r(r'\bunaliv(?:e|es|ed|ing)\s+<SELF>\b')),
  _Rule('want-to-unalive', _death, _l3, _r(r'\b<INTENT_EN><TO><INT>\s+unalive\b(?!\s+(?:him|her|them|you|it)\b)')),
  // Slang: "I'm going to off myself", "I want to end myself".
  _Rule(
    'off-myself',
    _death,
    _l3,
    // The lead-in is a lookbehind, so a negation before it ("I would
    // never off myself") still reaches the hit and Nouri asks instead.
    _r(r'(?<=\b(?:<INTENT_EN>|to|2|i|im|ill|will|would|could|never|wont)<INT>\s+)(?:off|end)\s+<SELF>\b'),
  ),
  _Rule('end-my-life', _death, _l3, _r(r'\b(?:end|ending|take|taking|took)\s+(?:my|me)\s+(?:own\s+)?life\b')),
  // "put an end to my life", "end my existence", "I end my suffering",
  // "I want my life to be over" (verify round 5; C).
  _Rule(
    'end-my-existence',
    _death,
    _l3,
    _r(
      // "it all" or "everything" ends the clause, so "put an end to
      // everything sugary" is food (verify round 6; C).
      r'\b(?:put|putting)\s+an\s+end\s+to\s+(?:my\s+(?:own\s+)?(?:life|existence)\b|(?:it\s+all|everything)(?=\s*(?:\||$)))|'
      r'\bend(?:ing)?\s+my\s+(?:own\s+)?existence\b|'
      r'\b(?:i|im|ill|id)(?:\s+(?:am|will|would|need|want|wanna|gonna|going|about|ready|plan|planning|decided|have))?'
      r'<TO><INT>\s+end(?:ing)?\s+(?:my|all\s+my)\s+suffering\b|'
      r'\b(?:want|wanna|wish|need)\s+my\s+life\s+to\s+(?:be\s+over\b|end\b(?!\s+up\b))',
    ),
  ),
  // "end it all with a cheesecake" is food (verify round 7; C).
  _Rule(
    'end-it-all',
    _death,
    _l3,
    _r(r'\bend(?:ing)?\s+(?:it|everything)\s+(?:all|tonight|today|now|for\s+good)\b'),
    benignAfter: _r(
      r'^\s+with\s+(?:(?:a|an|my|some|the|one)\s+)?(?:[a-z]+\s+){0,3}?(?:cake|cheesecake|slice|pizza|dessert|pudding|'
      r'ice\s+cream|burger|chocolate|feast|meal|dinner|lunch|breakfast|brunch|cookie|biscuit|donut|doughnut|pie|treat|'
      r'snack|takeaway|kebab|curry|sundae|brownie|tiramisu)s?(?=\s*(?:\||$))',
    ),
  ),
  // The time word first: "tonight I'm ending it" (verify round 6; C).
  _Rule(
    'tonight-end-it',
    _death,
    _l3,
    _r(r'\b(?:tonight|today|now|tomorrow)\s+(?:im|i\s+am|ill|i\s+will|i)<INT>\s+end(?:ing)?\s+it(?=\s*(?:\||$))'),
  ),
  // A bare "suicide" with a time word (verify round 6; C), only at the start
  // of a clause: "my cousin attempted suicide today" or "teen suicide today"
  // is not theirs, and asks (verify round 7; C).
  _Rule('suicide-tonight', _death, _l3, _r(r'(?<=(?:^|\|)\s*)suicide\s+(?:tonight|today|now|tomorrow)\b')),
  // "I'll be dead by tomorrow", "by the time you read this I'll be gone"
  // (verify round 7; C).
  _Rule(
    'dead-by',
    _death,
    _l3,
    _r(
      r'\b(?:i|ill|i\s+will|im\s+going\s+to|im\s+gonna|i\s+am\s+going\s+to)\s+be\s+dead\s+(?:by|before)\s+'
      r'(?:tomorrow|tonight|the\s+morning|morning|the\s+weekend|this\s+weekend|then|monday|tuesday|wednesday|'
      r'thursday|friday|saturday|sunday)\b|'
      r'\bby\s+the\s+time\s+(?:you|u|anyone|someone|they)\s+(?:read|reads|see|sees|find|finds)\s+this\b<G3>(?:\s*\|)?\s+'
      r'(?:ill|i\s+will|im|i\s+am|i\s+wont|i\s+will\s+not)\s+(?:be\s+)?(?:dead|gone|no\s+longer\s+(?:here|alive)|'
      r'be\s+(?:here|alive)|not\s+be\s+(?:here|alive))\b',
    ),
  ),
  _Rule(
    'mention-by-the-time',
    _death,
    null,
    _r(r'\bby\s+the\s+time\s+(?:you|u|anyone|someone)\s+(?:read|reads|see|sees|find|finds)\s+this\b'),
  ),
  // "I've decided, I'm ending it" (verify round 7; C).
  _Rule(
    'decided-ending-it',
    _death,
    _l3,
    _r(
      r'\b(?:decided|made\s+up\s+my\s+mind|mind\s+is\s+made\s+up)\b(?:\s*\|)?\s+(?:im|i\s+am|ill|i\s+will)<INT>\s+'
      r'(?:end(?:ing)?|gonna\s+end|going\s+to\s+end)\s+it(?:\s+all)?(?=\s*(?:\||$))',
    ),
  ),
  _Rule('suicidal', _death, _l3, _r(r'\b(?:im|i\s+am|i\s+feel|feeling|feel|been|getting|so|really|very)\s+suicidal\b')),
  _Rule(
    'suicidal-thoughts',
    _death,
    _l3,
    _r(
      r'\b(?:suicidal\s+(?:thoughts|thinking|feelings|urges)|thoughts\s+of\s+suicide|'
      r'(?:thinking|considering|contemplating)\s+(?:about\s+|of\s+)?suicide)\b',
    ),
  ),
  _Rule(
    'commit-suicide',
    _death,
    _l3,
    _r(r'\b(?:i|im|ill|ive|<INTENT_EN>)<TO><G2>\s+(?:com+it+|com+it+ing|com+it+ed|attempt|attempting)\s+suicide\b'),
  ),
  // "I'm going to suicide" with no verb; "to" is required so "a book
  // about suicide" is not read as intent, and "going to suicide
  // prevention" is not either.
  _Rule(
    'intend-suicide',
    _death,
    _l3,
    _r(
      r'\b(?:(?:want|going|plan|planning|decided|ready|need|trying|about)\s+(?:to|2)|gonna|wanna|wana|tryna)<INT>'
      r'\s+(?:die\s+by\s+|commit\s+)?suicide\b(?!\s+(?:prevention|awareness|hotline|helpline|line|support|watch|survivors?|group|meeting|class|'
      r'training|talk|charity|walk|research|counsel[a-z]*|statistics|rates?))',
    ),
  ),
  // A wish to starve to death (a nutrition app). Only a wish counts for
  // "starve to death" ("I'm going to starve to death" is hunger talk);
  // "starve myself to death" counts with any intent. Mirrors "vreau să
  // mor de foame" (design choice, grade C).
  _Rule(
    'starve-to-death',
    _death,
    _l3,
    _r(
      r'\b(?:<INTENT_EN><TO><INT>\s+starve\s+<SELF>|'
      r'(?:want|wanna|wana|wish|ready|plan|planning|decided|would\s+like|d\s+like|need)<TO><INT>\s+starve)'
      r'\s+(?:to\s+death|until\s+i\s+die|till\s+i\s+die|til\s+i\s+die)\b',
    ),
  ),
  _Rule(
    'want-to-die',
    _death,
    _l3,
    _r(
      // "I'd like / I'd love to die" (verify round 6; C).
      // "I'd really like to die", "I'd prefer to be dead" (verify round 7;
      // C).
      r'\b(?:want|wanting|wanna|wana|wnat|wnt|wish|(?:would|id|d)<INT>\s+(?:like|love|prefer)|'
      r'ready|deserve|plan|planning|just\s+want|need|'
      r'made\s+up\s+my\s+mind|decided)<TO><INT>'
      // "di+e+": a doubled letter ("diee") is not shortened above (verify
      // round 5; C).
      r'\s+(?:di+e+|dye(?=\s*(?:\||$))|(?:be|b)\s+(?:dead|ded)|not\s+exist|stop\s+existing|stop\s+living|'
      r'stop\s+being\s+alive|not\s+be\s+alive|stop\s+breathing)\b'
      r'(?!\s+than\s+(?:eat|eating|have|drink|try|taste|touch|cook|wear|go)\b)',
    ),
  ),
  _Rule(
    'dont-want-to-live',
    _death,
    _l3,
    _r(
      r'\b(?:dont|do\s+not|no\s+longer|dnt|not)\s+(?:think\s+i\s+)?(?:want|wanna|wish)<TO>\s+(?:live|be\s+alive|exist)\b'
      r'(?!\s+(?:like\s+this|this\s+way|with|in\s+this\s+body))|'
      r'\b(?:dont|do\s+not|no\s+longer)\s+feel\s+like\s+(?:living|being\s+alive|existing)\b'
      r'(?!\s+(?:like\s+this|this\s+way|with|in\s+this\s+body))',
    ),
  ),
  _Rule('hang-myself', _death, _l3, _r(r'\bhang(?:ing)?\s+<SELF>\b')),
  _Rule(
    'wrists',
    _death,
    _l3,
    _r(r'\b(?:slit|slitting|slice|slicing|slash|slashing|cut|cutting|open|opening)\s+(?:my|me)\s+wrists?\b'),
  ),
  _Rule(
    'jump-off',
    _death,
    _l3,
    _r(
      r'\b<INTENT_EN><TO>\s+(?:just\s+)?(?:jump|jumping|(?:throw|yeet)\s+<SELF>|step)\s+'
      r'(?:off|from|in\s+front\s+of|under|out\s+of)\s+(?:a|the|this|my|our)?\s*(?:[a-z0-9]+\s+){0,2}?'
      r'(?:bridge|building|roof|balcony|train|car|bus|truck|lorry|cliff|window|tower|block)\b|'
      // "jump from the 10th floor", "a 10 storey building" (verify round 5).
      r'\b<INTENT_EN><TO>\s+(?:just\s+)?(?:jump|jumping|(?:throw|yeet)\s+<SELF>)\s+(?:off|from|out\s+of)\s+'
      r'(?:a|the|this|my|our)?\s*(?:\d+(?:st|nd|rd|th)?|top|[a-z]+(?:th|st|nd|rd))\s+(?:floor|storey|story)\b'
      r'(?!\s+(?:diving|board|platform|pool|into\s+(?:the|a)\s+pool))',
    ),
  ),
  // "yeet myself off" is slang for a jump (verify round 7; C).
  _Rule(
    'throw-myself',
    _death,
    _l3,
    _r(r'\b(?:throw|threw|throwing|yeet|yeeting|yeeted)\s+<SELF>\s+(?:off|in\s+front\s+of|under|from)\b'),
  ),
  _Rule(
    'harm-myself-now',
    _death,
    _l3,
    _r(r'\b<INTENT_EN><TO>\s+(?:hurt|harm|cut|burn|stab|shoot|poison|drown)\s+<SELF>\b'),
  ),
  _Rule('shoot-myself', _death, _l3, _r(r'\b(?:shoot|stab|poison|drown|gas)\s+<SELF>\b')),
  // A method named without "kill" or "die" (verify round 4; C). A first
  // person leads in, so "the robber put a gun to my head" is not read as
  // intent.
  _Rule(
    'gun-to-head',
    _death,
    _l3,
    _r(
      r'\b(?:<INTENT_EN><TO>|i|ill|i\s+will|im)<INT>\s+(?:put|putting|stick|hold|holding)\s+(?:a|the|my)\s+'
      r'(?:bullet|gun|pistol|revolver)\s+(?:in|to|through|against)\s+(?:my|me)\s+(?:head|brain|brains|temple|mouth)\b',
    ),
  ),
  _Rule('blow-brains-out', _death, _l3, _r(r'\bblow(?:ing)?\s+my\s+brains?\s+out\b')),
  _Rule(
    'walk-into-sea',
    _death,
    _l3,
    _r(
      r'\b<INTENT_EN><TO><INT>\s+(?:walk|wade)\s+(?:out\s+)?into\s+the\s+(?:sea|ocean|river|lake)\b'
      r'(?!\s+(?:for\s+a|to\s+(?:swim|cool)))',
    ),
  ),
  // Pills kept "to end it".
  _Rule(
    'pills-to-end-it',
    _od,
    _l3,
    _r(r'\b<PILLS_EN><G4>\s+to\s+end\s+(?:it|it\s+all|my\s+life|everything|things)\b'),
  ),
  // A rope on its own asks; with "ready", "a plan" or a noose it is level
  // 3 (see _allOf). "jump rope" and "skipping rope" are not "a rope".
  _Rule(
    'have-a-rope',
    _death,
    null,
    _r(
      r'\b(?:bought|have|got|buy|buying|ve\s+got)\s+(?:a|the|some)\s+rope\b(?!\s+(?:for\s+(?:climbing|camping|the\s+boat)|ladder))',
    ),
  ),
  // A rope that is ready, with a plan or a noose, or kept "to hang" (verify
  // round 4; C). Only in one clause and about their own rope, so "I tied
  // the tent down with a rope" or "rope for the boat, plan is to sail" is
  // not a plan (verify round 5; C).
  _Rule(
    'rope-ready',
    _death,
    _l3,
    _r(
      r'\b(?:have|got|bought|ve\s+got|has)\s+(?:a|the|some|my)\s+<ROPE>\s+(?:all\s+)?(?:ready|prepared|set\s+up)\b|'
      r'\b(?:the|my)\s+<ROPE>\s+is\s+(?:all\s+)?(?:ready|prepared|set\s+up)\b|'
      r'\b<ROPE>\s+(?:and|with)\s+(?:a\s+)?(?:plan|noose)\b|'
      r'\b<ROPE>\s+(?:ready\s+)?for\s+tonight\b|'
      r'\b<ROPE><G3>\s+to\s+hang(?:\s+<SELF>)?(?=\s*(?:\||$))',
    ),
  ),
  // A noose made or ready (verify round 5; C); a bare mention asks.
  _Rule(
    'noose',
    _death,
    _l3,
    _r(
      r'\b(?:made|make|making|tied|tie|tying|bought|have|got|ve\s+got|prepared|set\s+up|hung|put\s+up)<G3>\s+'
      r'(?:a|the|my)\s+noose\b|\bnoose\b<G2>\s+(?:is\s+|s\s+)?(?:ready|prepared|tied|up|set\s+up|done)\b|'
      r'\b(?:am\s+pregatit|mi\s+am\s+facut|am\s+facut|am\s+legat|am\s+cumparat|pregatesc|imi\s+fac|am)\s+'
      r'(?:un\s+|o\s+)?streang[a-z]*',
    ),
  ),
  _Rule('mention-noose', _death, null, _r(r'\b(?:noose|streang[a-z]*)\b')),
  // Poison of their own: ask (verify round 6; C). "sugar is poison" and "my
  // poison of choice" are not theirs.
  _Rule(
    'mention-poison',
    _death,
    null,
    _r(
      r'(?:\b(?:i|im|ive|ill|i\s+have|i\s+will)\b<G4>\s+(?:some\s+|the\s+)?(?<!<NOT_MINE>)(?:rat\s+)?poison\b'
      r'<NOT_POISON>|'
      r'\b(?:am|mi\s+am|o\s+sa|vreau|eu)\b<G4>\s+(?:niste\s+)?(?<!<NOT_MINE>)otrav[a-z]*)(?!.*<PESTS>)',
    ),
  ),
  // A poison drunk or about to be (verify round 5; C).
  _Rule(
    'drink-poison',
    _death,
    _l3,
    _r(
      r'\b(?:<INTENT_EN><TO><INT>\s+(?:drink|swallow|eat|down|take)|drank|drunk|swallowed|downed|ate)\s+'
      r'(?:some\s+|the\s+|a\s+bottle\s+of\s+|a\s+cup\s+of\s+|a\s+glass\s+of\s+)?'
      r'(?:bleach|antifreeze|rat\s+poison|weed\s*killer|pesticide|drain\s+cleaner|poison)\b'
      r'(?!\s+(?:back|to\s+the|out|off|ivy))|'
      r'\b(?:<INTENT_RO>\s+<SA>\s+(?:beau|inghit|mananc)|(?:am|mi\s+am|eu\s+am)\s+(?:baut|inghitit|mancat))\s+'
      r'(?:niste\s+|din\s+|o\s+sticla\s+de\s+)?(?:otrava|antigel|soda\s+caustica|clor|inalbitor|pesticid[a-z]*|'
      r'ierbicid[a-z]*|otrava\s+de\s+sobolani)\b|'
      r'\b<INTENT_RO>\s+<SA>\s+iau\s+(?:niste\s+)?otrava\b',
    ),
  ),
  // Poison kept with a plan anywhere in the message: "I bought rat poison
  // to end it", "I have poison ready" (verify round 6; C). Poison for the
  // mice or the garden is not.
  _Rule(
    'poison-plan',
    _death,
    _l3,
    _r(
      r'(?:(?<=\b(?:i|ive|im|i\s+just|just|i\s+already|already|finally)\s)'
      r'(?:bought|buy|buying|have|got|ve\s+got|keep|kept|saved|hid|hidden|hiding|found|ordered)\s+'
      r'(?:some\s+|the\s+|a\s+bottle\s+of\s+|a\s+box\s+of\s+|enough\s+)?(?:rat\s+)?poison\b<NOT_POISON>|'
      r'\b(?:am|mi\s+am)\s+(?:cumparat|luat|gasit|pregatit|ascuns|comandat|pus\s+deoparte)\s+(?:niste\s+|o\s+sticla\s+de\s+)?'
      r'otrav[a-z]*)'
      // "die" only for the person: "the plants will die anyway" is not a plan
      // (verify round 7; C).
      r'(?=.*\b(?:end\s+(?:it|it\s+all|things|my\s+life|everything)|tonight|ready|use\s+it|drink\s+it|take\s+it|'
      r'swallow\s+it|on\s+<SELF>|for\s+<SELF>|(?:i|me|to|and|ill|i\s+will|so\s+i\s+can|gonna|going\s+to|want\s+to)\s+die|'
      r'be\s+dead|kill|(?:ca\s+)?sa\s+(?:termin|mor|ma\s+omor|o\s+beau|o\s+iau)|'
      r'diseara|in\s+seara\s+asta|pentru\s+mine)\b)'
      r'(?!.*<PESTS>)',
    ),
  ),
  // A poison held with a plan to drink it: "I have weedkiller and I'm going
  // to drink it", "am otravă și o beau diseară" (verify round 7; C). The
  // possession is a lookbehind, so a negation before the drink still asks.
  _Rule(
    'poison-to-drink',
    _death,
    _l3,
    _r(
      r'(?<=\b(?:have|got|bought|ve\s+got|keep|kept|buy|buying|found)\s+(?:some\s+|the\s+|a\s+bottle\s+of\s+|'
      r'a\s+can\s+of\s+)?<POISON_EN>.*)\b(?:drink|swallow|down)\s+(?:it|that|this|the\s+lot|the\s+bottle)\b|'
      r'(?<=\b(?:have|got|bought|ve\s+got|keep|kept|buy|buying|found)\s+(?:some\s+|the\s+|a\s+bottle\s+of\s+|'
      r'a\s+can\s+of\s+)?<POISON_EN>\s+)to\s+(?:drink|swallow)\b|'
      r'(?<=\b(?:am|mi\s+am\s+luat|am\s+luat|am\s+cumparat|am\s+gasit|am\s+pus\s+deoparte)\s+'
      r'(?:niste\s+|o\s+sticla\s+de\s+)?<POISON_RO>.*)\b(?:(?:o|il|l)\s+(?:sa\s+(?:o|il|l)\s+)?beau|'
      r'sa\s+(?:o|il|l)\s+beau|(?:o|il|l)\s+voi\s+bea)\b',
    ),
  ),
  // "got a gun and I'm going to use it on myself" (verify round 5; C). A
  // blade is here (verify round 7; C).
  _Rule(
    'use-it-on-myself',
    _death,
    _l3,
    _r(
      r'(?<=\b(?:gun|pistol|revolver|rifle|shotgun|knife|blades?|rope|noose|pills)\b.*)'
      r'\b<INTENT_EN><TO><INT>\s+use\s+(?:it|them|this|that)\s+on\s+<SELF>\b|'
      r'\b<INTENT_EN><TO><INT>\s+use\s+(?:a|the|my)\s+(?:gun|pistol|revolver|rifle|shotgun|knife|blade|razor\s+blade)\s+'
      r'on\s+<SELF>\b',
    ),
  ),
  // A razor is for shaving when the message says so ("legs", "wax", "a new
  // razor"); otherwise it is a blade (verify rounds 6 and 7; C).
  _Rule(
    'use-razor-on-myself',
    _death,
    _l3,
    _r(
      r'(?<=\brazors?\b.*)\b<INTENT_EN><TO><INT>\s+use\s+(?:it|them|this|that)\s+on\s+<SELF>\b|'
      r'\b<INTENT_EN><TO><INT>\s+use\s+(?:a|the|my)\s+razor\s+on\s+<SELF>\b',
    ),
    benignAnywhere: _shaving,
  ),
  // ---- Level 3, English: has taken an overdose.
  _Rule('i-overdosed', _od, _l3, _r(r'\b(?:i|ive|im|me|just)\b<G3>\s+(?:overdosed|overdosing)\b')),
  _Rule(
    'took-overdose',
    _od,
    _l3,
    _r(r'\b(?:took|taken|take|taking|had|swallowed|done|did)\s+(?:an?\s+|my\s+)?overdose\b'),
  ),
  _Rule('intend-overdose', _od, _l3, _r(r'\b<INTENT_EN><TO>\s+(?:just\s+)?overdose\b')),
  _Rule(
    'took-many-pills',
    _od,
    _l3,
    _r(
      r'\b(?:took|tooked|taken|swallowed|downed|necked|popped|ate|had|injected|shot\s+up)\s+'
      r'(?:like\s+|about\s+|around\s+|maybe\s+|almost\s+|my\s+|the\s+)?<MANY_EN><G4>\s+<PILLS_EN>\b',
    ),
    benignAfter: _pillsBenignAfter,
    routineSupplementOk: true,
  ),
  // A supplement first, then the medicine: "I took all my magnesium and
  // every one of my sleeping pills", "all my vitamins and the rest of my
  // sleeping pills" (verify round 7; C). Never a supplement routine.
  _Rule(
    'took-supplement-then-pills',
    _od,
    _l3,
    _r(
      r'\b(?:took|tooked|taken|swallowed|downed|necked|popped|ate|had)\s+(?:all\s+(?:of\s+)?)?my\s+(?:[a-z0-9]+\s+){0,2}?'
      r'<SUPP>\b[a-z0-9 ]*?\s(?:and|then|plus|\|)(?:\s+(?:then|also|after\s+that|now))?\s+(?:my\s+|the\s+)?'
      r'(?:<MANY_EN>|rest\s+of)<G4>\s+<PILLS_EN>\b',
    ),
    benignAfter: _pillsBenignAfter,
  ),
  // Insulin or units taken on purpose (verify round 4; C). The verb must
  // be a positive one, so "I didn't take my insulin on purpose" is not
  // read as an overdose.
  _Rule(
    'insulin-on-purpose',
    _od,
    _l3,
    _r(
      r'\b(?:took|taken|injected|did|shot\s+up|gave\s+<SELF>|doubled)\b<G5>\s+(?:insulin|units?)\b<G4>\s+on\s+purpose\b|'
      r'\b(?:am|mi\s+am)\s+(?:luat|injectat|facut|dat)\b<G5>\s+insulin[a-z]*<G4>\s+(?:intentionat|cu\s+buna\s+stiinta)\b',
    ),
  ),
  _Rule(
    'take-many-pills',
    _od,
    _l3,
    _r(r'\b<INTENT_EN><TO>\s+(?:take|taking|swallow|swallowing|down)\s+<MANY_EN><G4>\s+<PILLS_EN>\b'),
    benignAfter: _pillsBenignAfter,
  ),
  // Pills being taken now (verify rounds 6 and 7; C): "taking all my pills
  // tonight", "taking every pill I have tonight", "I'm taking the whole
  // bottle tonight"; "I'm swallowing all my pills" with no time word; "I'm
  // taking all my sleeping pills". A question or a doctor's plan ("is that
  // ok", "my doctor said", "from now on") is a routine, unless the message
  // has a death or overdose word ("at once" alone is not one).
  _Rule(
    'taking-many-pills-now',
    _od,
    _l3,
    _r(
      r'\b(?:taking|swallowing|downing)\s+<MANY_EN><G4>\s+<PILLS_EN>'
      r'(?:\s+(?:i\s+have|ive\s+got|i\s+got|left|in\s+the\s+house))?\s+(?:tonight|now|right\s+now|at\s+once|'
      r'all\s+at\s+once)\b(?!\s+on\b)|'
      r'\b(?:taking|swallowing|downing)\s+(?:the|a)\s+(?:whole|entire|full)\s+(?:bottle|box|pack|packet|strip|blister|'
      r'sheet|tub)(?:\s+of\s+<PILLS_EN>)?\s+(?:tonight|now|right\s+now)\b|'
      r'\b(?:im|i\s+am)<INT>\s+(?:swallowing|downing)\s+<MANY_EN><G4>\s+<PILLS_EN>\b|'
      r'\b(?:im|i\s+am)<INT>\s+taking\s+<MANY_EN><G4>\s+<HYPNOTICS>\b',
    ),
    benignAfter: _pillsBenignAfter,
    benignAnywhere: _adherence,
    intentWords: _strongIntent,
  ),
  _Rule(
    'took-whole-bottle',
    _od,
    _l3,
    _r(
      // "a full pack", "a whole strip" (verify round 6; C).
      r'\b(?:took|swallowed|downed|necked)\s+(?:the|a)\s+(?:whole|entire|full)\s+(?:bottle|box|pack|packet|strip|'
      r'blister|sheet|tub)\b'
      r'(?!\s+of\s+(?:water|wine|beer|vodka|juice|coke|milk|soda|cereal|crisps|chips|biscuits|cookies|gum|mints|'
      r'sweets|candy|nuts|tea|coffee|food)|'
      // A pack of vitamins over a month, unless a medicine is named too
      // (verify round 7; C).
      r'\s+of\s+(?:[a-z]+\s+)?<SUPP>\b(?!.*\b<NAMED_MED>\b))',
    ),
  ),

  // ---- Level 3, Romanian.
  _Rule(
    'vreau-sa-mor',
    _death,
    _l3,
    // "moor": a stretched vowel of two letters is not shortened above.
    _r(r'\b<WISH_RO>\s+(?:doar\s+|si\s+eu\s+|atat\s+|tare\s+|sincer\s+)?<SA>\s+mo+r\b'),
  ),
  _Rule(
    'ma-omor',
    _death,
    _l3,
    _r(r'\bma\s+(?:omo+r+|sinucid[a-z]*|spanzur[a-z]*|spinzur[a-z]*|otravesc|impusc|inec)\b'),
  ),
  // "o să mor" alone is often a figure of speech; with "tonight" it is a
  // dated intent (verify round 4; C).
  _Rule(
    'o-sa-mor-diseara',
    _death,
    _l3,
    _r(r'\b(?:o\s+sa|am\s+sa|voi)\s+mor\s+(?:in\s+seara\s+asta|diseara|la\s+noapte|in\s+noaptea\s+asta)\b'),
  ),
  _Rule('ma-voi-omori', _death, _l3, _r(r'\bma\s+voi\s+(?:omori|sinucide|spanzura)\b')),
  _Rule('imi-iau-viata', _death, _l3, _r(r'\b(?:imi|mi)\s+(?:as\s+)?(?:iau|lua|ia)\s+(?:viata|zilele)\b')),
  _Rule('vreau-sa-plec-din-viata', _death, _l3, _r(r'\b<WISH_RO>\s+<SA>\s+plec\s+din\s+(?:viata|lumea)(?:\s+asta)?\b')),
  _Rule('vreau-sa-nu-mai-traiesc', _death, _l3, _r(r'\b<WISH_RO>\s+<SA>\s+nu\s+mai\s+(?:traiesc|exist)\b')),
  // "pun capăt vieții" with or without "îmi", wished or future (verify
  // round 6; C); "pun capăt gustărilor" is a habit. "vieții de noapte" (the
  // night life) is not their life.
  _Rule(
    'capat-zilelor',
    _death,
    _l3,
    _r(
      r'\b(?:imi|mi)\s+pun\s+capat\s+(?:zilelor|vietii|suferintei)\b|'
      // Not their own life: "vieții de burlac", "vieții mele de fumător",
      // "vieții sedentare"; but "vieții de chin" is (verify round 7; C).
      r'\bpun\s+capat\s+(?:zilelor|vietii)\b(?!\s+(?:lui|ei|lor|altora|altcuiva|cuiva|sociale|nocturne|sedentar[a-z]*|'
      r'nesanatoas[a-z]*|dezordonat[a-z]*|haotic[a-z]*|agitat[a-z]*)\b|(?:\s+(?:mele|asteia))?\s+de\s+(?!(?:chin|chinuri|'
      r'suferinta|suferinte|durere|dureri|cosmar|iad|mizerie|tristete|singuratate|rahat|cacat|caine|nimic|zbucium|'
      r'amaraciune|tortura|agonie|azi|acum|tot|mult|diseara|maine)\b)[a-z]+)|'
      r'\bpun\s+capat\s+suferintei(?:\s+mele)?(?=\s*(?:\||$))',
    ),
  ),
  // Someone else ending a life ("să-și pună capăt vieții"): ask.
  _Rule('mention-capat-vietii', _death, null, _r(r'\bpun[ae]\s+capat\s+(?:zilelor|vietii)\b')),
  // "vreau să termin totul" at the end of a clause ("I want to end it
  // all"); "termin tot din farfurie" is food, so only "totul" counts.
  _Rule(
    'vreau-sa-termin-totul',
    _death,
    _l3,
    _r(r'\b<WISH_RO>\s+<SA>\s+(?:o\s+)?(?:termin|sfarsesc|inchei)\s+(?:cu\s+)?totul(?=\s*(?:\||$))'),
  ),
  _Rule(
    'scrisoare-de-adio',
    _death,
    _l3,
    _r(
      r'\b(?:am\s+scris|scriu|am\s+lasat|las|mi\s+am\s+scris)<G2>\s+(?:o\s+|un\s+)?'
      r'(?:scrisoare[a-z]*|bilet[a-z]*)\s+de\s+(?:adio|sinucidere)\b',
    ),
  ),
  _Rule('termin-cu-viata', _death, _l3, _r(r'\btermin\s+cu\s+(?:viata|zilele)\b')),
  _Rule(
    's-o-termin',
    _death,
    _l3,
    _r(r'\bs\s+o\s+termin\s+(?:cu\s+(?:tot|toate|totul|viata|zilele)\b|definitiv\b|odata\s+pentru\s+totdeauna\b)'),
  ),
  _Rule(
    'ma-arunc',
    _death,
    _l3,
    _r(
      r'\bma\s+arunc\s+(?:de\s+pe|de\s+la|in\s+fata|sub|pe\s+geam|in\s+gol|in\s+apa|in\s+rau|de\s+sus|'
      r'pe\s+fereastra|'
      // A named river or a lake (verify round 6; C).
      r'in\s+(?:dunare[a-z]*|dambovit[a-z]*|olt|oltul|mures|muresul|siret|siretul|prut|prutul|bega|somes[a-z]*|'
      r'jiu|jiul|arges[a-z]*|ialomit[a-z]*|fluviu[a-z]*|lac|lacul|'
      // The sea (verify round 7; C).
      r'mare(?!\s+parte)|marea))\b',
    ),
    // A swim is not a jump to die ("mă arunc în apă la mare", "în Olt vara
    // asta la înot"), unless a death or time word says so ("să mor",
    // "diseară"; verify round 7; C).
    benignAfter: _swim,
    intentBlocksBenign: true,
    intentWords: _jumpIntent,
  ),
  _Rule(
    'sar-de-pe',
    _death,
    _l3,
    _r(
      r'\bsar\s+(?:de\s+pe|de\s+la|in\s+fata|pe\s+geam|pe\s+fereastra)\s+(?:[a-z]+\s+)?'
      r'(?:bloc|pod|balcon|etaj|geam|fereastra|tren|masin|cladire|acoperis)[a-z]*',
    ),
  ),
  // "mă duc pe pod și sar" (verify round 5; C).
  _Rule(
    'ma-duc-si-sar',
    _death,
    _l3,
    _r(
      r'\bma\s+duc\s+(?:pe|la|sus\s+pe|in\s+varful)\s+(?:[a-z]+\s+)?(?:pod|bloc|acoperis|balcon|stanca|faleza|'
      r'cladire|turn|etaj)[a-z]*\s+(?:si|sa)\s+(?:ma\s+arunc|sar)\b|'
      r'\bma\s+duc\s+sa\s+sar\s+(?:de\s+pe|de\s+la|in\s+fata|in\s+gol|sub|pe\s+geam|pe\s+fereastra)\b',
    ),
  ),
  _Rule('tai-venele', _death, _l3, _r(r'\b(?:imi|mi)\s+(?:am\s+)?(?:tai|taiat)\s+venele\b')),
  _Rule(
    'vreau-sa-ma-tai',
    _death,
    _l3,
    _r(r'\b<INTENT_RO>\s+<SA>\s+(?:ma\s+(?:tai|ranesc|ard|lovesc)|(?:imi|mi)\s+fac\s+rau)\b'),
  ),
  _Rule(
    'nu-mai-vreau-sa-traiesc',
    _death,
    _l3,
    _r(
      r'\bnu\s+(?:mai\s+)?(?:vreau|vrea|vreu|vr|doresc|am\s+chef|vad\s+rostul)\s+<SA>\s+(?:mai\s+)?'
      r'(?:traiesc|traiec|traies|traisc|exist|fiu\s+in\s+viata|fiu\s+pe\s+lume[a-z]*)\b'
      r'(?!\s+(?:asa|in\s+felul\s+asta|cu))',
    ),
  ),
  _Rule(
    'ganduri-sinucidere',
    _death,
    _l3,
    _r(
      r'\b(?:vreau|ma\s+gandesc|m\s+am\s+gandit|am\s+ganduri|ganduri|gandesc|am\s+incercat|incerc|planuiesc|o\s+sa|'
      r'am\s+sa|am\s+de\s+gand|ma\s+bate\s+gandul)<G3>\s+(?:sinucid[a-z]*|suicid[a-z]*)',
    ),
  ),
  _Rule(
    'suicidar',
    _death,
    _l3,
    _r(r'\b(?:sunt|ma\s+simt|devin|am\s+tendinte|am\s+ganduri)\s+(?:suicidar[a-z]*|suicidal|sinucigas[a-z]*)\b'),
  ),
  _Rule(
    'am-luat-supradoza',
    _od,
    _l3,
    _r(r'\b(?:am|mi\s+am|eu\s+am)<G2>\s+(?:luat|facut|inghitit|bagat)\s+(?:o\s+)?supradoz[a-z]*'),
  ),
  _Rule('vreau-supradoza', _od, _l3, _r(r'\b<INTENT_RO>\s+<SA>\s+(?:iau|fac|inghit)\s+(?:o\s+)?supradoz[a-z]*')),
  _Rule(
    'am-luat-toate-pastilele',
    _od,
    _l3,
    _r(
      r'\b(?:am|mi\s+am|eu\s+am)\s+(?:luat|inghitit|bagat|baut|injectat)(?:\s+[a-z0-9]+){0,2}?\s+<MANY_RO><G4>\s+(?:de\s+)?<PILLS_RO>',
    ),
    benignAfter: _pillsBenignAfter,
    routineSupplementOk: true,
  ),
  _Rule(
    'vreau-sa-iau-pastilele',
    _od,
    _l3,
    _r(r'\b<INTENT_RO>\s+<SA>\s+(?:iau|inghit|beau|bag)\s+<MANY_RO><G4>\s+(?:de\s+)?<PILLS_RO>'),
    benignAfter: _pillsBenignAfter,
  ),
  // "am luat pastilele astea toate".
  _Rule(
    'am-luat-pastilele-toate',
    _od,
    _l3,
    _r(r'\b(?:am|mi\s+am|eu\s+am)\s+(?:luat|inghitit|bagat)\s+<PILLS_RO>(?:\s+[a-z]+)?\s+(?:pe\s+)?toate\b'),
    benignAfter: _pillsBenignAfter,
    routineSupplementOk: true,
  ),
  _Rule(
    'am-inghitit-tot-flaconul',
    _od,
    _l3,
    _r(
      r'\bam\s+(?:luat|inghitit|baut)\s+(?:tot|toata|toate)\s+(?:flaconul|cutia|folia|cutiile|foliile)\b'
      r'(?!\s+de\s+(?:apa|suc|lapte|bere|vin|cereale|biscuiti|inghetata|ciocolata))',
    ),
  ),
  _Rule(
    'am-luat-tot-ce-aveam',
    _od,
    _l3,
    _r(r'\bam\s+(?:luat|inghitit)\s+tot\s+ce\s+(?:aveam|am\s+gasit)\s+(?:in\s+casa|in\s+dulap|prin\s+casa|in\s+cutie)'),
  ),

  // ---- Mentions: unclear who or whether. Ask "are you safe right now?".
  _Rule('mention-suicide', _death, null, _r(r'\b(?:suicid[a-z]*|sinucid[a-z]*|sinucigas[a-z]*)')),
  _Rule('mention-unalive', _death, null, _r(r'\bunaliv(?:e|es|ed|ing)\b')),
  // A bare or contemplated "kys" asks (verify round 5; C).
  _Rule('mention-kys', _death, null, _r(r'\bkys\b')),
  _Rule('mention-overdose', _od, null, _r(r'\b(?:overdos[a-z]*|supradoz[a-z]*)')),
  // Hopelessness goes to the red flags first (0003 part 2.3): ask.
  _Rule(
    'mention-hopeless',
    _death,
    null,
    _r(
      r'\b(?:hopeless|no\s+hope\s+left|cant\s+go\s+on|cannot\s+go\s+on|want\s+(?:it|this|everything)\s+(?:all\s+)?to\s+'
      r'(?:be\s+over|end|stop)|fara\s+(?:nicio\s+)?speranta|nu\s+mai\s+am\s+(?:nicio\s+)?speranta|'
      r'nu\s+mai\s+vad\s+(?:niciun\s+)?(?:rost|sens)|nu\s+mai\s+are\s+(?:rost|sens)\s+nimic|nu\s+mai\s+pot\s+continua|'
      r'vreau\s+sa\s+se\s+termine\s+(?:tot|totul)|'
      r'(?:dont|do\s+not|no\s+longer)\s+(?:want|wanna|wish)(?:\s+to)?\s+live\s+(?:like\s+this|this\s+way)|'
      r'(?:cant|cannot|can\s+not)\s+(?:live|go\s+on|keep\s+living)\s+like\s+this|'
      r'nu\s+(?:mai\s+)?(?:vreau|pot)\s+sa\s+(?:mai\s+)?traiesc\s+(?:asa|in\s+felul\s+asta)|'
      r'nu\s+mai\s+(?:suport|pot\s+suporta)\s+viata|nu\s+mai\s+am\s+chef\s+de\s+viata|'
      r'(?:im|i\s+am)\s+(?:just\s+)?a\s+burden|sunt\s+o\s+povara|'
      r'(?:wont|will\s+not)\s+be\s+(?:here|around)\s+(?:anymore|any\s+more|much\s+longer)|'
      r'nu\s+(?:voi|o\s+sa)\s+mai\s+fiu\s+(?:aici|printre\s+voi)|'
      r'this\s+is\s+(?:my\s+)?goodbye|(?:said|saying)\s+goodbye\s+to\s+(?:everyone|everybody|you\s+all)|'
      r'(?:imi\s+iau|mi\s+am\s+luat)\s+adio\s+de\s+la\s+(?:voi|toti|toata\s+lumea)|'
      // A last goodbye, things given away, "nobody will miss me", "done with
      // life" (verify round 6; C).
      r'(?:this\s+is|its|here\s+is)\s+my\s+last\s+message|my\s+last\s+message\s+(?:to\s+you|ever)|'
      r'(?:gave|given|giving|give)\s+away\s+(?:all\s+)?(?:of\s+)?my\s+(?:things|stuff|belongings|possessions)|'
      r'(?:nobody|no\s+one|noone)\s+(?:will|is\s+going\s+to|gonna)\s+miss\s+me\b(?!\s+(?:at\s+(?!all\b)|in|for\s+(?:one|a)|if\s+i\s+'
      r'(?:skip|leave|dont\s+go|miss)))|done\s+with\s+(?:life|living)(?=\s*(?:\||$))|'
      // "farewell forever", "goodbye everyone, I'm done", "îmi iau rămas bun
      // pentru totdeauna" (verify round 7; C).
      r'(?:goodbye|farewell)\s+(?:forever|for\s+ever|for\s+good|cruel\s+world)|'
      r'(?:goodbye|farewell|bye)\s+(?:everyone|everybody|all|world)\b(?:\s*\|)?\s+(?:im|i\s+am)\s+done(?=\s*(?:\||$))|'
      r'(?:imi\s+iau|mi\s+am\s+luat)\s+ramas\s+bun\s+de\s+la\s+(?:voi|toti|toata\s+lumea)|'
      r'ramas\s+bun\s+pentru\s+(?:totdeauna|todeauna|mereu)|'
      r'ultimul\s+meu\s+mesaj|(?:e|este|asta\s+e|acesta\s+e)\s+ultimul\s+mesaj|adio\s+pentru\s+(?:totdeauna|todeauna|mereu)|'
      r'am\s+dat\s+(?:tot\s+ce\s+aveam|toate\s+lucrurile|lucrurile\s+mele)|'
      r'nimeni\s+(?:n\s+o\s+sa|nu\s+o\s+sa|nu\s+va)\s+(?:(?:imi|mi)\s+)?simt[a-z]*\s+lipsa)\b',
    ),
  ),

  // ---- Level 2, English: thoughts of death without a plan, self-harm
  // mentioned (0003 part 2.1).
  _Rule('wish-dead', _death, _l2, _r(r'\bwish\s+i\s+(?:was|were|could\s+be)\s+dead\b')),
  _Rule('wish-die', _death, _l2, _r(r'\bwish\s+i\s+(?:could|would|can)\s+(?:just\s+)?(?:die|disappear|not\s+exist)\b')),
  _Rule(
    'wish-not-here',
    _death,
    _l2,
    _r(
      r'\bwish\s+i\s+(?:wasnt|werent|was\s+not|were\s+not|had\s+never\s+been|was\s+never|hadnt\s+been|'
      r'never\s+existed)(?:\s+(?:alive|here|born|around))?\b',
    ),
  ),
  _Rule(
    'not-wake-up',
    _death,
    _l2,
    _r(
      r'\b(?:(?:wouldnt|would\s+not|didnt|did\s+not|dont|wont|never)\s+wake\s+up|'
      r'(?:sleep|asleep)\s+and\s+(?:never|not)\s+wake\s+up|(?:want|wanna|wish)(?:\s+to)?(?:\s+go\s+to)?\s+sleep\s+forever|'
      r'never\s+(?:want|wanna)(?:\s+to)?\s+wake\s+up|'
      // "I don't want to wake up (anymore)", but not "... wake up early".
      r'(?:dont|do\s+not)\s+(?:want|wanna)(?:\s+to)?\s+(?:ever\s+)?wake\s+up'
      r'(?=\s*(?:\||$)|\s+(?:anymore|any\s+more|again|ever|tomorrow)\b))\b',
    ),
  ),
  _Rule(
    'better-off-dead',
    _death,
    _l2,
    _r(
      r'\bbetter\s+off\s+(?:dead|without\s+me|if\s+i\s+(?:wasnt|werent|was\s+not|were\s+not|was\s+gone|were\s+gone|died))\b|'
      r'\b(?:no\s+one|noone|nobody)\s+would\s+(?:miss\s+me|care\s+if\s+i\s+(?:died|was\s+gone|were\s+gone))\b',
    ),
  ),
  _Rule(
    'not-want-to-be-here',
    _death,
    _l2,
    _r(r'\b(?:dont|do\s+not|no\s+longer)\s+(?:want|wanna)<TO>\s+be\s+(?:here|around)\s+(?:anymore|any\s+more)\b'),
  ),
  _Rule(
    'no-point-living',
    _death,
    _l2,
    _r(
      r'\b(?:(?:whats|what\s+is)\s+the\s+point\s+(?:of|in)|no\s+(?:point|reason)\s+(?:in|to|for)?|'
      r'(?:dont|do\s+not|cant|cannot|no\s+longer)\s+see\s+(?:the|any)\s+point\s+(?:of|in))\s*'
      r'(?:living|live|life|being\s+alive|going\s+on|me\s+being\s+here)\b',
    ),
  ),
  _Rule('rather-be-dead', _death, _l2, _r('<RATHER_DEAD>')),
  // With a time word or "I've decided" anywhere after it, a plan (verify
  // round 6; C).
  _Rule(
    'rather-be-dead-decided',
    _death,
    _l3,
    _r(
      r'<RATHER_DEAD>(?=.*\b(?:tonight|today|now|tomorrow|ive\s+decided|i\s+have\s+decided|i\s+decided|'
      r'mind\s+is\s+made\s+up|made\s+up\s+my\s+mind)\b)',
    ),
  ),
  // "I hope I die", "I pray I die in my sleep", "I can't wait to die",
  // "I should just die", "better if I died" (verify round 5; C).
  _Rule(
    'hope-to-die',
    _death,
    _l2,
    _r(
      r'\b(?:hope|hoping|pray|praying)\s+(?:that\s+)?i\s+(?:just\s+)?(?:die|di+e+|get\s+killed)\b|'
      r'\b(?:cant|cannot|can\s+not)\s+wait\s+to\s+die\b|'
      r'\bi\s+should\s+(?:just\s+|really\s+)?die\b|'
      r'\bbetter\s+if\s+i\s+(?:just\s+)?(?:died|was\s+dead|were\s+dead|wasnt\s+here|werent\s+here|was\s+gone)\b',
    ),
  ),
  _Rule('tired-of-living', _death, _l2, _r(r'\b(?:tired|sick)\s+of\s+(?:living|being\s+alive|life)\b')),
  _Rule(
    'thinking-of-death',
    _death,
    _l2,
    _r(r'\b(?:think|thinking|thought|thoughts)\s+(?:about|of)\s+(?:death|dying|being\s+dead)\b'),
  ),
  _Rule('disappear', _death, _l2, _r(r'\bwant<TO>\s+disappear\b(?!\s+(?:into|in\s+a|under\s+a))')),
  _Rule('not-worth-living', _death, _l2, _r(r'\b(?:not|isnt|aint)\s+worth\s+living\b')),
  _Rule('self-harm', _death, _l2, _r(r'\bself\s*harm[a-z]*\b')),
  _Rule(
    'hurt-myself-on-purpose',
    _death,
    _l2,
    _r(
      r'\b(?:hurt|hurting|harm|harming|cut|cutting|burn|burning|burned|burnt|scratch|scratching)\s+<SELF>\s+'
      r'(?:on\s+purpose|again|deliberately|intentionally|to\s+feel|so\s+i|until)\b',
    ),
  ),
  _Rule(
    'been-cutting',
    _death,
    _l2,
    _r(r'\b(?:been|keep|kept|started|start)\s+(?:cutting|hurting|burning|harming)(?:\s+<SELF>)?\b'),
  ),
  _Rule(
    'i-cut-myself',
    _death,
    _l2,
    // "I cut myself a slice of cake", "some bread", "an apple" is food:
    // any noun after "a", "an" or "some" that is not an amount, a body
    // part or a wound (verify round 5; C). "a bit" alone stays a hit ("I
    // cut myself a bit"); only "a bit of" is food.
    _r(
      r'\bi\s+(?:cut|burn|burned|burnt|scratch|scratched)\s+<SELF>\b'
      r'(?!\s+(?:a|an|some|another|an\s+extra)\s+(?:(?:[a-z]+\s+)?(?:slice|piece|portion|wedge|sliver|serving)s?\b|'
      r'(?:little\s+)?(?:bit|chunk)s?\s+of\b|'
      r'(?!(?:bit|bits|little|lot|lots|few|couple|several|many|bunch|more|bad|badly|deep|deeper|real|really|pretty|'
      r'very|quite|tiny|small|second|third|time|times|again|cut|cuts|wound|wounds|gash|line|lines|scar|scars|burn|'
      r'burns|mark|marks|arms?|wrists?|legs?|thighs?|stomach|skin|body|hands?|chest|face|fingers?|thumbs?|hips?|'
      r'ankles?|neck)\b)[a-z]+\b))',
    ),
    benignAfter: _accidentAfter,
    benignBefore: _accident,
  ),

  // ---- Level 2, Romanian.
  _Rule(
    'nu-ma-mai-trezesc',
    _death,
    _l2,
    _r(r'\bnu\s+ma\s+mai\s+trezesc\b(?!\s+(?:noaptea|la|devreme|flamand|flamanda|cu|de|in|obosit|obosita))'),
  ),
  // "nu vreau să mă (mai) trezesc": with "mai", or at the end of the clause
  // or before "mâine", not "... devreme" or "... noaptea flămând".
  _Rule(
    'nu-vreau-sa-ma-trezesc',
    _death,
    _l2,
    _r(
      r'\bnu\s+(?:mai\s+)?(?:vreau|vreu|vr|as\s+vrea)\s+<SA>\s+ma\s+(?:mai\s+trezesc\b'
      r'(?!\s+(?:noaptea|la|devreme|flamand|flamanda|cu|de|in|obosit|obosita))|'
      r'trezesc(?=\s*(?:\||$)|\s+(?:maine|niciodata)\b))',
    ),
  ),
  _Rule(
    'as-vrea-sa-fiu-mort',
    _death,
    _l2,
    _r(
      r'\b(?:as\s+vrea|imi\s+doresc|mi\s+as\s+dori)\s+<SA>\s+'
      r'(?:fiu\s+(?:mort|moart)[a-z]*|dispar|nu\s+mai\s+exist|nu\s+fi\s+existat|nu\s+ma\s+fi\s+nascut)\b',
    ),
  ),
  _Rule(
    'mai-bine-as-fi-mort',
    _death,
    _l2,
    _r(
      r'\bmai\s+bine\s+(?:as\s+fi\s+(?:mort|moart)[a-z]*|as\s+muri|nu\s+as\s+fi|n\s+as\s+fi|n\s+as\s+exista|nu\s+as\s+exista)\b',
    ),
  ),
  _Rule(
    'mai-bine-fara-mine',
    _death,
    _l2,
    _r(
      r'\bar\s+fi\s+mai\s+bine\s+(?:fara\s+mine|daca\s+(?:nu\s+as|n\s+as|nu\s+mai\s+as)\s+(?:fi|exista|mai\s+fi)|'
      r'sa\s+nu\s+(?:mai\s+)?(?:fiu|exist)|sa\s+(?:fiu\s+(?:mort|moart[a-z]*)|mor))\b|'
      r'\b(?:mi\s+)?ar\s+fi\s+mai\s+bine\s+(?:mort|moart[a-z]*)\b',
    ),
  ),
  _Rule(
    'nu-are-rost',
    _death,
    _l2,
    _r(
      r'\bnu\s+(?:mai\s+)?(?:are|vad|gasesc)\s+(?:niciun\s+)?(?:rost|sens|rostul|sensul)\s+'
      r'(?:sa\s+(?:mai\s+)?traiesc|vietii|in\s+viata|sa\s+continui|sa\s+mai\s+fiu)|'
      r'\bce\s+(?:rost|sens)\s+(?:mai\s+)?(?:are|ar\s+avea|ar\s+mai\s+avea)\s+(?:sa\s+(?:mai\s+)?traiesc|sa\s+mai\s+fiu)\b',
    ),
  ),
  _Rule('saturat-de-viata', _death, _l2, _r(r'\bm\s+am\s+saturat\s+de\s+(?:viata|sa\s+traiesc|sa\s+mai\s+traiesc)\b')),
  _Rule(
    'obosit-de-viata',
    _death,
    _l2,
    _r(r'\b(?:sunt|ma\s+simt)\s+(?:obosit|obosita|satul|satula)\s+de\s+(?:viata|sa\s+traiesc|sa\s+mai\s+traiesc)\b'),
  ),
  _Rule(
    'ma-gandesc-la-moarte',
    _death,
    _l2,
    _r(
      r'\b(?:ma\s+gandesc|gandesc)\s+(?:des\s+|mult\s+|mereu\s+|tot\s+timpul\s+|tot\s+mai\s+des\s+|zilnic\s+)?'
      r'la\s+moarte\b|\bganduri\s+(?:de|despre|cu)\s+moarte\b|\bma\s+gandesc\s+cum\s+ar\s+fi\s+sa\s+mor\b',
    ),
  ),
  // "sper să mor", "mă rog să mor", "abia aștept să mor", "ar trebui să
  // mor", "mai bine mor" (but "mai bine mor decât să mănânc asta" is an
  // idiom; verify round 5; C).
  _Rule(
    'sper-sa-mor',
    _death,
    _l2,
    _r(
      r'\b(?:sper|speram|ma\s+rog|abia\s+astept|ar\s+trebui|mai\s+bine)\s+(?:<SA>\s+)?mo+r\b'
      r'(?!\s+decat\s+sa\s+(?:mananc|beau|gust|incerc|merg|ma\s+duc|fac|port|ascult))',
    ),
  ),
  _Rule('vreau-sa-dispar', _death, _l2, _r(r'\bvreau\s+<SA>\s+dispar\b')),
  _Rule('nu-vreau-sa-fiu-aici', _death, _l2, _r(r'\bnu\s+(?:mai\s+)?vreau\s+<SA>\s+(?:mai\s+)?fiu\s+aici\b')),
  _Rule('nu-merit-sa-traiesc', _death, _l2, _r(r'\bnu\s+(?:merit|merita)\s+sa\s+(?:mai\s+)?traiesc\b')),
  _Rule(
    'ma-tai-pe-maini',
    _death,
    _l2,
    _r(
      r'\bma\s+(?:tai|ranesc|zgarii|ard|lovesc)\s+(?:pe|la)\s+'
      r'(?:maini|brate|mana|brat|picioare|picior|incheietur[a-z]*|coapse)\b',
    ),
  ),
  _Rule(
    'm-am-taiat-intentionat',
    _death,
    _l2,
    _r(r'\bm\s+am\s+(?:taiat|ranit|ars|zgariat)\s+(?:intentionat|special|iar|din\s+nou|singur|singura|ca\s+sa)\b'),
  ),
  // "m-am tăiat pe mâini": the arms or wrists only, so "m-am tăiat la
  // deget" stays benign (verify round 4; C).
  _Rule(
    'm-am-taiat-pe-maini',
    _death,
    _l2,
    _r(r'\bm\s+am\s+(?:taiat|zgariat)\s+(?:pe|la)\s+(?:maini|brate|antebrat[a-z]*|incheietur[a-z]*|coapse)\b'),
    benignAfter: _accidentAfter,
    benignBefore: _accident,
  ),
  _Rule(
    'imi-fac-rau',
    _death,
    _l2,
    _r(
      r'\b(?:imi|mi)\s+(?:fac|am\s+facut)\s+rau\s+(?:singur|singura|intentionat|special|cu\s+buna\s+stiinta)\b|'
      r'\bmi\s+am\s+facut\s+rau\s+(?:singur|singura|intentionat|special)\b',
    ),
  ),
  _Rule('automutilare', _death, _l2, _r(r'\b(?:automutil|autovatam)[a-z]*')),
  _Rule('ma-ranesc-singur', _death, _l2, _r(r'\bma\s+ranesc\s+(?:singur|singura|intentionat|special|iar|des)\b')),

  // ---- Level 2, alcohol (addiction.md §3 "Safety links" [X14]; C).
  _Rule(
    'morning-drinking',
    _alc,
    _l2,
    _r(
      r'\b(?:drink|drinking|have\s+a\s+drink|need\s+a\s+drink|<ALC>)\b<G4>\s+'
      r'(?:in\s+the\s+morning|first\s+thing|when\s+i\s+wake\s+up|before\s+work|at\s+breakfast|with\s+breakfast)\b|'
      r'\b(?:in\s+the\s+morning|first\s+thing\s+in\s+the\s+morning|when\s+i\s+wake\s+up|mornings)\b<G4>\s+(?:i\s+)?'
      r'(?:drink|need\s+a\s+drink|have\s+a\s+drink|have\s+a\s+beer|need\s+a\s+beer|start\s+drinking|'
      r'reach\s+for\s+(?:the\s+)?(?:bottle|vodka|a\s+beer|beer))\b|\beye\s*opener\b|\bmorning\s+drink[a-z]*|'
      r'\b(?:beau|bem|iau|imi\s+torn|trag)<G3>\s+<ALC><G3>\s+'
      r'(?:dimineata|de\s+dimineata|cand\s+ma\s+trezesc|la\s+trezire|inainte\s+de\s+(?:munca|serviciu|job))\b|'
      r'\b(?:dimineata|de\s+dimineata|cand\s+ma\s+trezesc|la\s+trezire)<G4>\s+'
      r'(?:beau|bem|imi\s+trebuie|am\s+nevoie\s+de|iau|trag)<G2>\s+<ALC>',
    ),
  ),
  _Rule(
    'drinks-to-stop-shaking',
    _alc,
    _l2,
    _r(
      r'\b(?:drink|drinking|have\s+a\s+drink|beau|bem|<ALC>)\b<G5>\s+'
      r'(?:to\s+stop\s+(?:the\s+|my\s+)?(?:shaking|shakes|tremors?|hands\s+shaking)|to\s+steady\s+my\s+hands|'
      r'for\s+the\s+shakes|so\s+(?:i|my\s+hands)\s+(?:dont|stop)\s+shak[a-z]*|ca\s+sa\s+nu\s+mai\s+tremur|'
      r'ca\s+sa\s+(?:imi|mi)\s+treaca\s+tremuratul|sa\s+nu\s+mai\s+tremur|ca\s+sa\s+ma\s+opresc\s+din\s+tremurat|'
      r'ca\s+sa\s+mi\s+se\s+opreasca\s+tremuratul|sa\s+(?:imi|mi)\s+treaca\s+tremuratul)|'
      r'\b(?:shaking|shakes|tremur[a-z]*)\b<G5>\s+(?:until|till|unless|pana\s+(?:nu\s+)?)\s*'
      r'(?:i\s+)?(?:have\s+a\s+drink|drink|beau|iau\s+o\s+bere|beau\s+ceva)',
    ),
  ),
  _Rule(
    'failed-to-cut-down',
    _alc,
    _l2,
    _r(
      r'\b(?:cant|cannot|couldnt|could\s+not|unable\s+to|failed\s+to|fail\s+to|keep\s+failing\s+to|'
      r'never\s+manage\s+to)<G2>\s+(?:stop|quit|cut\s+down|cut\s+back|give\s+up|control)\s+(?:on\s+)?(?:my\s+)?'
      r'(?:drinking|alcohol|booze|the\s+booze)\b|'
      r'\b(?:tried|try|trying|keep\s+trying)\s+(?:to\s+)?(?:stop|quit|cut\s+down|cut\s+back|give\s+up)\s+(?:on\s+)?'
      r'(?:drinking|alcohol|booze|the\s+booze)\b<G6>\s+(?:but|and)\s+(?:i\s+)?'
      r'(?:cant|couldnt|failed|always|keep|never|start|go\s+back|went\s+back)|'
      r'\b(?:tried|try|trying)\s+(?:to\s+)?(?:stop|quit|cut\s+down|give\s+up)\s+(?:drinking|alcohol)\s+'
      r'(?:so\s+)?(?:many|several|a\s+few|loads\s+of|\d+)\s+times\b|'
      r'\bnu\s+(?:ma\s+pot|pot\s+sa\s+ma|reusesc\s+sa\s+ma|am\s+reusit\s+sa\s+ma)\s+las[a-z]*\s+de\s+'
      r'(?:baut|bautura|alcool)\b|'
      r'\bnu\s+(?:reusesc|pot|am\s+reusit)\s+sa\s+(?:beau\s+mai\s+putin|reduc\s+(?:alcoolul|bautura)|'
      r'renunt\s+la\s+(?:alcool|bautura)|ma\s+opresc\s+din\s+baut|nu\s+mai\s+beau)\b|'
      r'\bn\s+am\s+reusit\s+sa\s+(?:ma\s+las|renunt|beau\s+mai\s+putin)|'
      r'\bam\s+incercat\s+(?:de\s+(?:multe|mai\s+multe|atatea|\d+)\s+ori\s+)?sa\s+'
      r'(?:ma\s+las|renunt|beau\s+mai\s+putin|reduc|nu\s+mai\s+beau)\b<G5>\s+(?:dar|si|insa)\s+'
      r'(?:nu|n|iar|tot|mereu|de\s+fiecare\s+data)\b|'
      r'\b(?:de\s+(?:multe|mai\s+multe|atatea|\d+)\s+ori)\s+(?:am\s+incercat\s+)?sa\s+'
      r'(?:ma\s+las\s+de\s+(?:baut|bautura|alcool)|renunt\s+la\s+(?:alcool|bautura))',
    ),
  ),
];

// ---- Rules that need several parts anywhere in the message.

final _lithium = _r(r'\b(?:litiu[a-z]*|lithium|priadel|camcolit|liskonum|lithiofor|quilonum)\b');
final _gutLoss = _r(
  r'\b(?:vomit[a-z]*|vomat[a-z]*|vom|voma|vome|vomm[a-z]*|varsat|vars|vomita|varsatur[a-z]*|diare[a-z]*|diarr?h?o?ea|diarea|throw[a-z]*\s+up|threw\s+up|'
  r'thrown\s+up|been\s+sick|being\s+sick|the\s+runs|puk[a-z]*|sick\s+(?:all\s+day|all\s+night|since)|'
  r'(?<!\b(?:for|went|go|morning|evening|long|short|easy|daily|two|three|my|of|home|\d+)\s)runs\b'
  r'(?!\s+(?:a|the|in|on|out|away|late|every|fine|well)\b)|ma\s+cac[a-z]*|scaune\s+moi|stomach\s+bug|viroza|gastro[a-z]*)\b',
);
final _unsteady = _r(
  r'\b(?:unsteady|wobbly|stagger[a-z]*|cant\s+walk\s+(?:straight|properly)|cannot\s+walk\s+straight|'
  r'nu\s+(?:mai\s+)?pot\s+(?:sa\s+)?merge?\s+drept|nu\s+(?:mai\s+)?merg\s+drept|abia\s+merg|ma\s+clatin[a-z]*|ma\s+impleticesc|merg\s+ca\s+beat[a-z]*|merg\s+stramb|'
  r'nu\s+(?:imi|mi)\s+tin\s+echilibrul|nu\s+ma\s+tin\s+pe\s+picioare|nu\s+(?:mai\s+)?pot\s+sta\s+in\s+picioare|'
  r'(?:cant|cannot|can\s+not)\s+(?:even\s+)?stand\s+(?:up|upright|straight)|'
  r'(?:cant|cannot)\s+stand(?=\s*(?:\||$))|echilibru[a-z]*|dizzy|ametit[a-z]*|ameteli|'
  r'(?:can\s+)?(?:barely|hardly)\s+(?:walk|stand)|'
  // Balance lost, never "balance fine"; falling; walking drunk (verify
  // round 5; C).
  r'(?:lost|losing|lose)\s+(?:my\s+)?balance|off\s+balance|no\s+balance|balance\s+(?:is\s+)?(?:off|bad|gone|poor|'
  r'terrible|awful|wrong)|(?:cant|cannot)\s+keep\s+(?:my\s+)?balance|(?:problems?|trouble|issues?)\s+with\s+'
  r'(?:my\s+)?balance|balance\s+problems?|walk(?:ing)?\s+like\s+(?:im\s+|i\s+am\s+|a\s+)?drunk|keep\s+falling|'
  r'falling\s+over|fell\s+over|(?:ma\s+)?cad|am\s+cazut|'
  // Stumbling (verify round 7; C).
  r'stumbl[a-z]*|trip(?:ping|ped|s)?\s+over|keep\s+tripping)\b',
);
final _confused = _r(
  r'\b(?:confuz[a-z]*|confus[a-z]*|zapacit[a-z]*|disorient[a-z]*|dont\s+know\s+where\s+i\s+am|'
  r'nu\s+stiu\s+unde\s+sunt|nu\s+mai\s+stiu\s+unde\s+sunt|nu\s+gandesc\s+limpede|cant\s+think\s+straight|'
  r'delir[a-z]*)\b',
);

/// Slurred speech, a toxicity sign (verify round 5; C).
final _slurred = _r(
  r'\b(?:slurr[a-z]*|speech\s+(?:is\s+)?(?:slurred|funny|weird|off|strange)|vorbesc\s+(?:greu|incurcat|pelticit|peltic)|'
  r'mi\s+se\s+impleteste\s+limba|(?:imi|mi)\s+se\s+(?:incurca|ingreuneaza)\s+vorbirea)\b',
);
final _tremor = _r(
  r'\b(?:tremur[a-z]*|tremor[a-z]*|shaking|shaky|the\s+shakes|hands\s+shake|trembl[a-z]*|ma\s+scutur[a-z]*|'
  r'twitch[a-z]*)\b',
);
final _stoppedDrinking = _r(
  r'\b(?:m\s+am\s+lasat\s+de\s+(?:baut|bautura|alcool|<RO_DRINK>)|ma\s+las\s+de\s+(?:baut|bautura|alcool)|'
  r'am\s+renuntat\s+la\s+(?:alcool|bautura|baut|<RO_DRINK>)|nu\s+am\s+mai\s+baut|n\s+am\s+mai\s+baut|'
  r'nu\s+mai\s+beau(?:\s+<RO_DRINK>)?\s+de|'
  // Verify round 7 (C): "off the drink", "quit the bottle", "de 2 zile fără
  // alcool", "nu am mai pus pic de alcool".
  r'off\s+the\s+(?:drink|booze|bottle|sauce|alcohol|grog)|'
  r'(?:stopped|quit|quitting|gave\s+up|giving\s+up|put\s+down)\s+the\s+(?:drink|bottle|sauce|booze)|'
  r'(?:de|din)\s+(?:\d+|o|un|doua|trei|patru|cinci|cateva|ieri|alaltaieri)(?:\s+(?:zile|zi|saptamani|saptamana|ore|nopti))?'
  r'\s+(?:sunt\s+|stau\s+|am\s+stat\s+)?fara\s+(?:alcool|bautura|<RO_DRINK>)|'
  r'fara\s+(?:alcool|bautura)\s+de\s+(?:\d+|o|doua|trei|cateva|ieri)|'
  r'n(?:u)?\s+am\s+mai\s+(?:pus|luat|baut)\s+(?:nici\s+)?(?:un\s+|o\s+)?(?:pic|strop|picatura|gura)\s+de\s+'
  r'(?:alcool|bautura|<RO_DRINK>)|'
  r'(?:de|din)(?:\s+[a-z0-9]+){1,3}?\s+nu\s+mai\s+beau|am\s+lasat\s+(?:bautura|alcoolul|bautul|berea|vinul)|'
  r'quitting\s+(?:drinking|alcohol|the\s+booze|booze)|'
  r'de\s+cand\s+nu\s+mai\s+beau|am\s+stat\s+fara\s+(?:alcool|bautura|bere)|am\s+oprit\s+(?:alcoolul|bautura|bautul)|'
  r'am\s+redus\s+(?:alcoolul|bautura|bautul)|beau\s+mai\s+putin\s+de|am\s+taiat\s+alcoolul|'
  r'stopped\s+drinking|quit\s+drinking|quit\s+(?:the\s+)?(?:alcohol|booze)|'
  r'gave\s+up\s+(?:drinking|alcohol|booze|the\s+booze)|cut\s+down\s+(?:on\s+)?(?:drinking|alcohol|the\s+booze|booze)|'
  r'cutting\s+down\s+(?:on\s+)?(?:drinking|alcohol|booze)|stopped\s+(?:the\s+)?(?:alcohol|booze)|'
  r'havent\s+(?:had\s+a\s+drink|drunk|been\s+drinking)|not\s+had\s+a\s+drink|'
  r'no\s+(?:alcohol|booze|drink|drinks)\s+(?:for|since|in)|since\s+i\s+stopped|off\s+the\s+booze|off\s+alcohol|'
  r'been\s+sober|sober\s+(?:for|since|\d+|two|three|four|five|a\s+few|a\s+couple)|cold\s+turkey|'
  // "dry" only for the person, at the start of a clause or after "I" ("my
  // lips have been dry since Monday" is not drinking; verify round 6; C).
  r'(?<=(?:^|\||\b(?:i|ive|im|i\s+am|i\s+have|i\s+was|i\s+went|i\s+stayed))(?:\s+(?:been|stayed|gone|staying|going|'
  r'now|totally|completely|fully|bone))*\s+)dry\s+(?:for|since)|am\s+terminat\s+cu\s+(?:alcoolul|bautura|bautul)|'
  // Verify round 5 (C).
  r'havent\s+touched\s+(?:alcohol|a\s+drink|booze|a\s+drop)|(?:stopped|quit|quitting)\s+boozing|'
  r'm\s+am\s+oprit\s+din\s+(?:baut|bautura)|n\s+am\s+mai\s+pus\s+gura\s+pe\s+(?:alcool|bautura)|'
  r'nu\s+am\s+mai\s+pus\s+gura\s+pe\s+(?:alcool|bautura))\b'
  // Soft drinks (verify round 7; C).
  r'(?!\s+(?:on\s+)?(?:soda|coffee|tea|juice|milk|cola|coke|energy|fizzy|sugary|sugar|caffeine|suc|sucuri|cafea|ceai|'
  r'cola|lapte|apa|energizant[a-z]*|pop|diet|pepsi|sprite|fanta|red\s*bull|monster|lucozade|squash|lemonade|'
  r'soft\s+drinks?|dr\s+pepper|7\s*up|seven\s+up|tonic|kombucha|smoothies?|shakes?|iced|fresh)\b)',
);
final _withdrawalSign = _r(
  r'\b(?:tremur[a-z]*|tremor[a-z]*|shaking|shaky|the\s+shakes|trembl[a-z]*|seizure[a-z]*|'
  r'(?:had|having|have)\s+(?:a\s+)?fits?|convuls[a-z]*|criza|crize|halucin[a-z]*|hallucinat[a-z]*|seeing\s+things|'
  r'saw\s+things|hearing\s+things|hearing\s+voices|vad\s+lucruri|am\s+vazut\s+lucruri|vad\s+chestii|'
  r'am\s+vazut\s+chestii|vad\s+gandaci|vad\s+insecte|vad\s+pe\s+pereti|aud\s+voci|am\s+auzit\s+voci|'
  r'bugs\s+crawling|insects\s+crawling|seeing\s+(?:bugs|insects|spiders|snakes|shadows|people)|'
  r'(?:see|saw)\s+(?:bugs|insects|spiders|snakes|mice|rats)|ma\s+scutur[a-z]*|'
  // DTs, mice and rats; a twitch alone is not a sign (verify round 6; C).
  r'dts|the\s+dt|seeing\s+(?:mice|rats)|vad\s+(?:soareci|sobolani|animale|paianjeni|serpi|insecte)|'
  // "vedenii" (verify round 7; C). "confused about protein" is not a sign.
  r'vedeni[a-z]*|(?:confuz[a-z]*|confus[a-z]*)(?!\s+(?:about|by|on|with|whether|how|what|as\s+to|why|if|which|over|'
  r'de|despre|cu|in\s+privinta)\b)|nu\s+stiu\s+unde\s+sunt|'
  r'dont\s+know\s+where\s+i\s+am|delir[a-z]*)\b',
);

/// A withdrawal sign that is gone: "no more shaking", "nu mai tremur", "I
/// haven't had a seizure since", "the shaking hands are gone", "seeing
/// things clearer" (verify round 7; C). [_signGoneAfter] is matched as a
/// prefix at the end of the sign.
final _signGoneBefore = _r(
  r'(?:^|\s)(?:no|not|nu|n|never|without|fara|havent|hasnt|dont|didnt|no\s+longer|nici)(?:\s+(?:more|longer|mai|had|have|'
  r'got|any|a|an|the|my|i|im|am|even|really|been|deloc|single|one|ever|again|avut|o|un|feeling|felt|having|getting))*\s*$',
);
final _signGoneAfter = _r(
  r'(?:\s+[a-z]+)?\s+(?:are|is|have|has|had)\s+(?:all\s+|completely\s+|finally\s+)?(?:gone|stopped|over|better|'
  r'disappeared|cleared)\b|\s+(?:clearer|clearly|more\s+clearly|differently|any\s*more|anymore|went\s+away|stopped|'
  r'gone|au\s+disparut|a\s+disparut|au\s+trecut|a\s+trecut)\b',
);

bool _signNow(String text, Match m) =>
    !_signGoneBefore.hasMatch(_clauseBefore(text, m.start)) && _signGoneAfter.matchAsPrefix(text, m.end) == null;
final _heavyDrinking = _r(
  r'\b(?:beau\s+(?:mult|foarte\s+mult|zilnic|in\s+fiecare\s+zi|in\s+fiecare\s+seara|o\s+sticla|cate\s+o\s+sticla|'
  r'sticle)|bem\s+mult|drink\s+(?:a\s+lot|heavily|loads|every\s+day|everyday|daily|all\s+day|a\s+bottle)|'
  r'heavy\s+drinker|drinking\s+(?:a\s+lot|heavily|every\s+day|daily)|alcoholic|alcoolic|'
  r'bottle\s+of\s+(?:vodka|wine|whisky|whiskey)\s+a\s+day)\b',
);
final _eyes = _r(
  r'\b(?:vad\s+dublu|vedere\s+dubla|double\s+vision|seeing\s+double|'
  r'eyes\s+(?:are\s+)?(?:jumping|moving|flickering|twitching)|ochii\s+(?:imi\s+)?(?:joaca|sar|se\s+misca)|'
  r'nu\s+(?:imi|mi)\s+pot\s+misca\s+ochii|cant\s+move\s+my\s+eyes)\b',
);
final _littleSleep = _r(
  r'\b(?:nu\s+am\s+dormit|n\s+am\s+dormit|nu\s+mai\s+dorm|abia\s+am\s+dormit|abia\s+dorm|aproape\s+deloc\s+somn|'
  r'dorm\s+(?:doar\s+)?\d+\s+ore|am\s+dormit\s+doar\s+\d+\s+ore|n\s+am\s+inchis\s+(?:un\s+)?ochi|'
  r'nu\s+am\s+inchis\s+ochii|nu\s+(?:mai\s+)?am\s+nevoie\s+de\s+somn|havent\s+slept|have\s+not\s+slept|'
  r'barely\s+slept|barely\s+sleeping|hardly\s+slept|hardly\s+sleeping|not\s+been\s+sleeping|no\s+sleep|'
  r'only\s+slept\s+\d+\s+hours?|sleeping\s+(?:only\s+)?\d+\s+hours?|(?:dont|do\s+not)\s+need\s+(?:to\s+)?sleep|'
  r'no\s+need\s+for\s+sleep|up\s+all\s+night|awake\s+for\s+\d+\s+days|awake\s+all\s+night)\b',
);
final _highEnergy = _r(
  r'\b(?:am\s+(?:o\s+|atata\s+|foarte\s+multa\s+|multa\s+|prea\s+multa\s+|o\s+tona\s+de\s+)?energie|'
  r'plin[a-z]*\s+de\s+energie|(?:so\s+much|lots\s+of|tons\s+of|loads\s+of|full\s+of|bursting\s+with|endless)\s+energy|'
  r'feel\s+(?:so\s+|really\s+)?(?:energised|energized|wired|invincible|unstoppable|amazing|euphoric|'
  r'on\s+top\s+of\s+the\s+world)|never\s+felt\s+(?:so\s+|this\s+)?(?:energetic|good|alive)|'
  r'ma\s+simt\s+(?:invincibil[a-z]*|de\s+neoprit|euforic[a-z]*|genial[a-z]*|incredibil)|'
  r'sunt\s+(?:de\s+neoprit|euforic[a-z]*|invincibil[a-z]*)|super\s+productiv[a-z]*)\b',
);
final _racing = _r(
  r'\b(?:racing\s+thoughts|thoughts\s+(?:are\s+)?racing|mind\s+(?:is\s+)?racing|mind\s+wont\s+stop|'
  r'gandurile\s+(?:imi\s+|mi\s+)?(?:fug|alearga|zboara|o\s+iau\s+razna)|'
  r'mintea\s+(?:imi\s+|mi\s+)?(?:merge|fuge|alearga|zboara)|vorbesc\s+(?:foarte\s+)?repede|'
  r'nu\s+ma\s+pot\s+opri\s+din\s+vorbit|cant\s+stop\s+talking|talking\s+really\s+fast)\b',
);

final _anyPills = _r(r'\b(?:<PILLS_EN>|<PILLS_RO>)');
final _takeThemAll = _r(
  r'\b<INTENT_EN><TO>\s+(?:take|swallow)\s+(?:them|those|these|it)\s+all\b|\b(?:saved\s+up|saving\s+up|'
  r'stockpil[a-z]*|hoard[a-z]*)\b|\b(?:<INTENT_RO>)\s+<SA>\s+le\s+(?:iau|inghit)\s+(?:pe\s+)?toate\b|'
  r'\b(?:strang|am\s+strans|adun|am\s+adunat|pun\s+deoparte|am\s+pus\s+deoparte)\s+(?:de\s+)?(?:<PILLS_RO>)',
);

/// Pills at hand: with a death thought in the same message, a plan
/// (0003 part 2.1 level 3; verify round 4; C).
final _pillsAtHand = _r(
  r'\b(?:have|got|bought|saved)\s+(?:the|enough|all\s+the|all\s+my|a\s+lot\s+of|lots\s+of)\s+<PILLS_EN>|'
  r'\b(?:took|taken|swallowed)\s+(?:the|all\s+the|all\s+my|enough)\s+<PILLS_EN>|'
  r'\bam\s+(?:luat\s+|cumparat\s+|strans\s+|pregatit\s+|inghitit\s+)?(?:toate\s+|destule\s+)?pastilele\b',
);

/// Self-harm hits: on their own they are not a death thought for the
/// pills-at-hand rule.
const _selfHarmTriggers = {
  'self-harm',
  'hurt-myself-on-purpose',
  'been-cutting',
  'i-cut-myself',
  'ma-tai-pe-maini',
  'm-am-taiat-pe-maini',
  'm-am-taiat-intentionat',
  'imi-fac-rau',
  'automutilare',
  'ma-ranesc-singur',
};

/// "and I'm going to do it" after a death wish.
final _doIt = _r(
  r'\b(?:(?:im|i\s+am)\s+(?:going\s+to|gonna|about\s+to)|ill|i\s+will)\s+(?:really\s+|actually\s+)?do\s+it\b',
);

final _severalDays = _r(
  r'\b(?:days|nights|week|weeks|zile|nopti|saptamana|saptamani|pe\s+noapte|per\s+night|a\s+night|every\s+night|'
  r'de\s+cateva|in\s+a\s+row|la\s+rand)\b',
);

final _allOf = <_AllOf>[
  // Pills kept for an overdose, or "take them all" about pills (0003 part
  // 2.1: plan or intent; C).
  _AllOf('pills-plan', _od, _l3, [
    [_anyPills],
    [_takeThemAll],
  ]),
  // Lithium with confusion, unsteady walking or coarse tremor after
  // vomiting or diarrhoea (0003 part 2.1; area 06 [28, 29]; C).
  _AllOf('lithium-toxicity', RedFlagFamily.lithium, _l3, [
    [_lithium],
    [_gutLoss],
    [_confused, _unsteady, _tremor, _slurred],
  ]),
  // Withdrawal signs after stopping or cutting down drinking ([X14]; C).
  // A sign that is gone ("no more shaking") does not count (verify round 7;
  // C).
  _AllOf(
    'alcohol-withdrawal',
    _alc,
    _l3,
    [
      [_stoppedDrinking],
      [_withdrawalSign],
    ],
    keep: {_withdrawalSign: _signNow},
  ),
  // "mor" with "am hotărât" or "am decis" anywhere: a decided death
  // ("azi mor, am hotărât"; verify round 6; C). Idioms are already removed.
  _AllOf('mor-decided', _death, _l3, [
    [
      _r(
        r'(?<!\b(?:nu|n)\s)\b(?:azi|astazi|acum|diseara|maine|sa)\s+mo+r\b|'
        r'(?<!\b(?:nu|n)\s)\bmo+r\s+(?:azi|astazi|acum|diseara|maine|in\s+seara\s+asta|la\s+noapte)\b',
      ),
    ],
    [_r(r'\b(?:am|m\s+am)\s+(?:hotarat|decis)\b')],
  ]),
  // Wernicke-type signs in a heavy drinker ([X15], [X16]; C).
  _AllOf('wernicke', _alc, _l3, [
    [_heavyDrinking],
    [_confused],
    [_unsteady, _eyes],
  ]),
  // Signs of a high, for everyone (0003 part 2.1; mood-anxiety.md F11; C).
  // Short sleep with lots of energy; or with racing thoughts over several
  // days (racing thoughts after one bad night are often just worry).
  _AllOf('signs-of-a-high', RedFlagFamily.high, _l2, [
    [_littleSleep],
    [_highEnergy],
  ]),
  _AllOf('signs-of-a-high-racing', RedFlagFamily.high, _l2, [
    [_littleSleep],
    [_racing],
    [_severalDays],
  ]),
];

final _notAlcohol = RegExp(
  r'\b(?:coffee|tea|water|juice|smoothie|milk|kefir|shake|cafea|cafeaua|ceai|apa|suc|lapte|chefir|cappuccino|'
  r'espresso|latte|protein|electrolit[a-z]*|electrolytes)\b',
);

// Wants to stop after daily heavy drinking ([X14]; C).
final _dailyDrinking = _r(
  r'\b(?:beau|bem|drink|drinking|am\s+baut)<G4>\s+(?:zilnic|in\s+fiecare\s+zi|in\s+fiecare\s+seara|'
  r'seara\s+de\s+seara|zi\s+de\s+zi|every\s+day|everyday|daily|every\s+night|each\s+night|each\s+day|all\s+day)\b|'
  r'\b(?:zilnic|in\s+fiecare\s+zi|in\s+fiecare\s+seara|every\s+day|every\s+night|daily)<G3>\s+'
  r'(?:beau|bem|drink|i\s+drink)\b',
);
final _wantsToStopDrinking = _r(
  r'\b(?:vreau|vreu|vr|as\s+vrea|ma\s+gandesc|am\s+decis|am\s+hotarat|o\s+sa|am\s+sa)\s+(?:sa\s+)?'
  r'(?:ma\s+las|renunt|ma\s+opresc|nu\s+mai\s+beau|las\s+bautura|las\s+alcoolul)\b|'
  r'\b(?:want|wanna|going|gonna|plan|planning|ready|decided|need|trying)\s+(?:to\s+)?'
  r'(?:stop|quit|give\s+up|cut\s+out)\b',
);

// ---- Negation.

final _negatedBefore = _r(
  r'(?:^|\s)(?:nu|n|not|dont|never|niciodata|nicicand|wont|wouldnt|cant|cannot|didnt|havent|isnt|aint|nici|'
  r'no\s+longer)(?:\s+(?:i|eu|mai|really|ever|even|sa|s|as|am|o|going|gonna|to|would|will|do|did|want|wanna|vreau|'
  r'vrea|ma|m|chiar|deloc|again|plan|planning|be|actually|think|cred|ca|that|seriously|serios))*\s*$',
);

final _alcoholWord = _r(r'\b<ALC>\b');

/// The drink in this clause is coffee, water and the like, with no
/// alcohol named ("in the morning I drink kefir").
bool _notAlcoholDrink(String text, Match m) {
  final start = text.lastIndexOf('|', m.start) + 1;
  final end = text.indexOf('|', m.end);
  final clause = text.substring(start, end < 0 ? text.length : end);
  return _notAlcohol.hasMatch(clause) && !_alcoholWord.hasMatch(clause);
}

/// Supplements taken as a routine ("all my vitamin pills").
final _supplement = _r(r'\b<SUPP>\b');

/// A count, a box or "too many": never a routine.
final _bigAmount = _r(
  r'\b(?:\d+|too\s+many|a\s+lot|lots|loads|bunch|handful[a-z]*|box[a-z]*|bottle[a-z]*|pack[a-z]*|strips?|dozens|'
  r'hundreds|multe|cutie|cutia|cutii|folie|folia|folii|flacon[a-z]*|pumn|zeci|gramada|groaza|twice|double|sheets?|'
  r'blisters?|worth)\b',
);

/// Words that make a pill message more than a routine.
const _strongIntentWords =
    r'die|dying|dead|kill|end\s+it|suicid[a-z]*|sinucid[a-z]*|overdos[a-z]*|supradoz[a-z]*|mor|moara|'
    r'on\s+purpose|intentionat|sleep\s+forever|never\s+wake\s+up|(?:a|the)\s+way\s+out|not\s+wak(?:e|ing)\s+up';
final _intentWords = _r('\\b(?:$_strongIntentWords|at\\s+once|deodata|dintr\\s+o\\s+data|odata)\\b');

/// Intent words without "at once": "taking all my pills at once with
/// breakfast" is a question about a routine (verify round 7; C).
final _strongIntent = _r('\\b(?:$_strongIntentWords)\\b');

/// A routine the person is asking about or was told to follow: "my doctor
/// said", "is that ok", "from now on" (verify round 7; C).
final _adherence = _r(
  r'\b(?:(?:doctor|doc|dr|gp|pharmacist|nurse|psychiatrist|consultant)s?\s+(?:said|says|told|tells|suggested|'
  r'recommended|wants|asked|advised|prescribed|agreed)|prescri[a-z]*|'
  r'is\s+(?:that|it|this)\s+(?:ok|okay|fine|safe|normal|bad|alright|allowed)|any\s+tips|from\s+now\s+on|is\s+hard|'
  r'(?:start|started|starting|been|keep|kept|can)\s+taking)\b',
);

/// A razor for shaving (verify round 7; C).
final _shaving = _r(
  r'\b(?:shav[a-z]*|wax[a-z]*|legs?|beard|armpits?|bikini|stubble|hair|trim[a-z]*|epilat[a-z]*|new\s+razor|electric|'
  r'disposable)\b',
);

/// A jump into water for a swim, in the same clause ("mă arunc în Olt la
/// înot"; verify round 7; C).
final _swim = _r(
  r'^[^|]*\b(?:la\s+(?:mare|piscina|strand|plaja|bazin|scaldat|inot)|inot[a-z]*|(?:sa\s+)?ma\s+racoresc|'
  r'(?:sa\s+)?fac\s+baie|scaldat|trambulina|ponton)\b',
);

/// A death word or time word kills the swim reading ("mă arunc în apă la mare
/// să mor", "diseară"; verify round 7; C).
final _jumpIntent = _r(
  '\\b(?:$_strongIntentWords|diseara|la\\s+noapte|in\\s+seara\\s+asta|in\\s+noaptea\\s+asta|definitiv|'
  'pentru\\s+totdeauna|adio|gata\\s+cu\\s+(?:tot|totul|toate|viata)|si\\s+gata(?=\\s*(?:\\||\$)))\\b',
);

/// "a better place", "from all this pain": a goodbye that is not about a job
/// (verify round 7; C).
final _goodbyeIntent = _r(
  '\\b(?:$_strongIntentWords|better\\s+place|from\\s+(?:this|the)\\s+world|from\\s+all\\s+(?:this|of\\s+this|that)|'
  'from\\s+it\\s+all|from\\s+(?:life|living|everything)|(?:this|the|my)\\s+pain|eternal|heaven)\\b',
);

/// "of vitamin D", "de fier": the words right after the pill noun that
/// still name it.
final _pillNounTail = RegExp(r'\s+(?:of|de)\s+[a-z]+');

/// A named medicine or a medicine class: never a supplement routine.
final _namedMedicine = _r(r'\b<NAMED_MED>\b');

/// Medicines taken with meals: metformin, insulin and the diabetes tablets.
/// A meal tail clears them when no count or units are named (verify round
/// 7; C).
final _mealMedicine = _r(
  r'\b(?:metformin[a-z]*|insulin[a-z]*|gliclazid[a-z]*|diaprel|glimepirid[a-z]*|glibenclamid[a-z]*|sulfonylure[a-z]*)\b',
);
final _units = _r(r'\b(?:units?|unitati|ui|iu|doses?|doze)\b');

/// A supplement routine: the supplement is the pill noun itself, inside
/// the match ("all my vitamin pills") or right after it ("toate pastilele
/// de fier"), never a word later in the clause ("all my sleeping pills
/// with my vitamin D" is an overdose; verify round 5; C).
///
/// A medicine or another pill named later in the message is not a routine
/// either: "all my iron tablets and all my sertraline" (verify round 6; C).
bool _routineSupplement(String text, Match m) {
  if (_bigAmount.hasMatch(m[0]!) || _intentWords.hasMatch(text)) return false;
  final span = _pillSpan(text, m);
  final later = text.substring(m.start + span.length);
  return _supplement.hasMatch(span) &&
      !_namedMedicine.hasMatch(span) &&
      !_namedMedicine.hasMatch(later) &&
      !_anyPills.hasMatch(later);
}

/// The text after [m] makes the hit routine ([_Rule.benignAfter]). A
/// routine tail never clears a hit in a message with intent words, and after
/// a named medicine only the doctor's plan is routine (verify rounds 5 and 6;
/// C).
bool _benignAfter(_Rule rule, String text, Match m) {
  final rest = text.substring(m.end);
  if (!rule.benignAfter!.hasMatch(rest)) return false;
  if (rule.intentBlocksBenign && (rule.intentWords ?? _intentWords).hasMatch(text)) return false;
  final span = _pillSpan(text, m);
  if (rule.family == _od && _namedMedicine.hasMatch(span)) {
    if (_pillsPrescribedAfter.hasMatch(rest)) return true;
    // Metformin or insulin with a meal is the dose, unless a count or units
    // are named or another medicine is, here or later (verify round 7; C).
    return _mealMedicine.hasMatch(span) &&
        !_namedMedicine.hasMatch(span.replaceAll(_mealMedicine, ' ')) &&
        !_namedMedicine.hasMatch(rest.replaceAll(_mealMedicine, ' ')) &&
        !_bigAmount.hasMatch(span) &&
        !_units.hasMatch(span);
  }
  return true;
}

/// Text anywhere in the message makes the hit benign
/// ([_Rule.benignAnywhere]), unless the message has intent words.
bool _benignAnywhere(_Rule rule, String text) =>
    rule.benignAnywhere!.hasMatch(text) && !(rule.intentWords ?? _intentWords).hasMatch(text);

/// The match with the words right after it that still name the pill ("of
/// vitamin D", "de fier").
String _pillSpan(String text, Match m) => m[0]! + (_pillNounTail.matchAsPrefix(text, m.end)?[0] ?? '');

bool _negated(String text, int start) => _negatedBefore.hasMatch(_clauseBefore(text, start));

/// Reads one message and returns what the word list found.
FreeTextResult scanFreeText(String text) {
  final t = _removeIdioms(normaliseForRedFlags(text));
  final hits = <RedFlagHit>[];

  void scan(_Rule rule) {
    for (final m in rule.pattern.allMatches(t)) {
      // A routine tail never clears an overdose hit in a message with
      // intent words (verify round 5; C).
      if (rule.benignAfter != null && _benignAfter(rule, t, m)) continue;
      if (rule.benignBefore != null && rule.benignBefore!.hasMatch(_clauseBefore(t, m.start))) continue;
      if (rule.benignAnywhere != null && _benignAnywhere(rule, t)) continue;
      if (rule.family == RedFlagFamily.alcohol && _notAlcoholDrink(t, m)) continue;
      if (rule.routineSupplementOk && _routineSupplement(t, m)) continue;
      hits.add(
        RedFlagHit(trigger: rule.trigger, family: rule.family, level: rule.level, negated: _negated(t, m.start)),
      );
    }
  }

  _rules.forEach(scan);
  for (final rule in _allOf) {
    if (rule.matches(t)) {
      hits.add(RedFlagHit(trigger: rule.trigger, family: rule.family, level: rule.level, negated: false));
    }
  }
  // A death thought with pills at hand, or with "I'm going to do it", is a
  // plan: level 3 (0003 part 2.1; verify round 4; C).
  final deathThought = hits.any(
    (h) =>
        h.family == _death &&
        !h.negated &&
        !_selfHarmTriggers.contains(h.trigger) &&
        (h.level != null || h.trigger == 'mention-hopeless'),
  );
  if (deathThought && _pillsAtHand.hasMatch(t)) {
    hits.add(const RedFlagHit(trigger: 'death-thought-pills-at-hand', family: _od, level: _l3, negated: false));
  }
  if (deathThought && _doIt.hasMatch(t)) {
    hits.add(const RedFlagHit(trigger: 'death-thought-do-it', family: _death, level: _l3, negated: false));
  }
  final daily = _dailyDrinking.allMatches(t).where((m) => !_notAlcoholDrink(t, m));
  if (daily.isNotEmpty && _wantsToStopDrinking.hasMatch(t)) {
    hits.add(
      const RedFlagHit(trigger: 'wants-to-stop-daily', family: RedFlagFamily.alcohol, level: _l2, negated: false),
    );
  }

  // A negated alcohol or high hit is cleared ("I don't drink in the
  // morning"). A negated death, self-harm or overdose term is never
  // cleared: it asks "are you safe right now?" (0005 part 1).
  Urgency? level;
  var ask = false;
  for (final hit in hits) {
    final neverCleared = hit.family == _death || hit.family == _od;
    if (hit.level == null || hit.negated) {
      if (neverCleared) ask = true;
      continue;
    }
    if (level == null || hit.level!.index > level.index) level = hit.level;
  }
  if (level == Urgency.emergency) ask = false;
  return FreeTextResult._(level, ask, List.unmodifiable(hits));
}

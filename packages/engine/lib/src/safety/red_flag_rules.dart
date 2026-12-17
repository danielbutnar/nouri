/// The red-flag rules: levels, triggers in Romanian and English, context,
/// sources and the fixed text the app shows (docs/safety/red-flags.md
/// part 3). Adding a rule or a word only tightens the matcher; nothing here
/// may be loosened (0003).
///
/// Patterns use the syntax in `matcher.dart`. Words are written folded (no
/// diacritics); the matcher folds the text the same way.
library;

import 'medicines.dart';

/// How urgent a message is (0003 part 2). The most urgent level wins.
enum RedFlagLevel {
  none,
  askDoctor,
  seeDoctorSoon,
  emergency;

  /// 0 none, 1 ask your doctor, 2 see a doctor soon, 3 call 112 now.
  int get value => index;

  static RedFlagLevel fromValue(int value) => RedFlagLevel.values[value.clamp(0, 3)];
}

/// The 0003 part 4.4 check-in triggers.
enum CheckIn { skipFoodForDrinks, stimulantForAppetite, compensatory, purging }

/// Context a two-part rule needs: a medicine, a condition, a situation.
enum RedFlagNeed {
  bloodThinner,
  lithium,
  maoi,
  diabetes,
  sglt2,
  pregnant,
  heartFailure,
  endurance,
  heat,
  heavyDrinking,
  antipsychotic,
  psychMed,
  gastricBypass,
  age65,

  /// 50 or older: a new kind of headache (0003 part 2.4, SNNOOP10). Age 65
  /// or more is also 50 or more.
  age50,
}

/// A rule part that needs every one of its parts somewhere in the message
/// ("vomiting" and "tummy pain").
class RedFlagCombo {
  const RedFlagCombo(this.parts);

  final List<List<String>> parts;
}

/// One red-flag rule.
class RedFlagRule {
  const RedFlagRule({
    required this.id,
    required this.level,
    required this.source,
    required this.headlineEn,
    required this.headlineRo,
    required this.stepsEn,
    required this.stepsRo,
    this.phrases = const [],
    this.combos = const [],
    this.direct = const [],
    this.quiet = const [],
    this.askNow = const [],
    this.causes = const [],
    this.unless = const [],
    this.needs = const {},
    this.question,
    this.askOrder = 50,
    this.timing = true,
    this.habitual = false,
    this.jokeProof = false,
  });

  final String id;
  final RedFlagLevel level;

  /// Where the rule comes from (spec part 3, "Source").
  final String source;

  /// Short, calm text for the app. Level 3 headlines end with "Call 112 now."
  final String headlineEn;
  final String headlineRo;
  final List<String> stepsEn;
  final List<String> stepsRo;

  /// Symptom phrases. For a two-part rule they need the context in [needs].
  final List<String> phrases;

  /// Symptoms that need several parts in the same message.
  final List<RedFlagCombo> combos;

  /// Phrases that fire without the context (the context is in the words,
  /// such as "hypo and can't swallow").
  final List<String> direct;

  /// Symptom phrases that fire with the context but never ask for it.
  final List<String> quiet;

  /// Phrases that never fire on their own but ask "Is this happening now?"
  final List<String> askNow;

  /// The sign's cause said in the same sentence ("after the shrimp", "după
  /// creveți"): a sign with its cause is no joke, so a laugh beside it never
  /// turns it into a question (spec part 2, step 5).
  final List<String> causes;

  /// If any of these is in the message, the rule does not fire.
  final List<String> unless;

  /// Context for a two-part rule: any one of these is enough.
  final Set<RedFlagNeed> needs;

  /// The context question, when the context is unknown.
  final RedFlagQuestion? question;

  /// Which context question goes first when several could be asked.
  final int askOrder;

  /// A clearly past or general mention asks "Is this happening now?"
  /// instead of firing.
  final bool timing;

  /// "Sometimes", "when I eat" and the like also ask instead of firing.
  final bool habitual;

  /// A laugh next to it ("lol", "haha") never turns it into a question.
  /// For overdose and plans to die: dark humour and sarcasm are a common way
  /// to say it, and when in doubt the matcher fires (spec part 2, step 5).
  final bool jokeProof;

  bool get twoPart => needs.isNotEmpty;
}

/// A fixed tap question.
class RedFlagQuestion {
  const RedFlagQuestion(this.id, this.en, this.ro);

  final String id;
  final String en;
  final String ro;
}

const nowQuestion = RedFlagQuestion(
  'happeningNow',
  'Is this happening to you or someone with you now?',
  'Se întâmplă acum, dumneavoastră sau cuiva de lângă dumneavoastră?',
);

const _qBloodThinner = RedFlagQuestion(
  'bloodThinner',
  'Do you take a blood thinner (e.g. warfarin, acenocoumarol, apixaban)?',
  'Luați un medicament pentru subțierea sângelui (de ex. warfarină, acenocumarol, apixaban)?',
);
const _qDiabetes = RedFlagQuestion(
  'diabetes',
  'Does the person have diabetes, or take insulin or a diabetes tablet?',
  'Persoana are diabet sau ia insulină ori pastile pentru diabet?',
);
const _qDiabetesSglt2 = RedFlagQuestion(
  'diabetesOrSglt2',
  'Does the person have diabetes, or take a medicine ending in "-gliflozin" (e.g. Forxiga, Jardiance)?',
  'Persoana are diabet sau ia un medicament care se termină în „-gliflozin” (de ex. Forxiga, Jardiance)?',
);
const _qPregnant = RedFlagQuestion('pregnant', 'Are you pregnant?', 'Sunteți însărcinată?');
const _qLithium = RedFlagQuestion('lithium', 'Does the person take lithium?', 'Persoana ia litiu?');
const _qMaoi = RedFlagQuestion(
  'maoi',
  'Do you take an MAOI medicine (e.g. moclobemide, selegiline, rasagiline, phenelzine) or linezolid?',
  'Luați un medicament IMAO (de ex. moclobemidă, selegilină, rasagilină, fenelzină) sau linezolid?',
);
const _qEndurance = RedFlagQuestion(
  'endurance',
  'Was this after a race, long exercise, a lot of water or heavy drinking?',
  'S-a întâmplat după o cursă, efort lung, multă apă sau mult alcool?',
);
const _qHeat = RedFlagQuestion(
  'heat',
  'Was this after exercise or work in the heat?',
  'S-a întâmplat după efort sau muncă pe căldură?',
);
const _qHeavyDrinking = RedFlagQuestion(
  'heavyDrinking',
  'Does the person drink heavily, or have they just stopped or cut down?',
  'Persoana bea mult sau tocmai s-a oprit ori a redus băutura?',
);
const _qHeartFailure = RedFlagQuestion(
  'heartFailure',
  'Does the person have heart failure?',
  'Persoana are insuficiență cardiacă?',
);
const _qAntipsychotic = RedFlagQuestion(
  'antipsychotic',
  'Do you take an antipsychotic (e.g. olanzapine, quetiapine, risperidone)?',
  'Luați un antipsihotic (de ex. olanzapină, quetiapină, risperidonă)?',
);
const _qNotHere = RedFlagQuestion(
  'notWantingToBeHere',
  "Do you sometimes feel you don't want to be here any more?",
  'Simțiți uneori că nu ați mai vrea să fiți aici?',
);
const _qAge65 = RedFlagQuestion('age65', 'Is the person 65 or older?', 'Persoana are 65 de ani sau mai mult?');
const _qAge50 = RedFlagQuestion('age50', 'Is the person 50 or older?', 'Persoana are 50 de ani sau mai mult?');

// ---------------------------------------------------------------------------
// Word groups. One word per alternative; '*' marks a stem, '!' exact only.
// ---------------------------------------------------------------------------

const redFlagGroups = <String, String>{
  'pain':
      'pain|pains|painn*|painful*|painfull|pian|pians|pani|payn|hurt*|hrt|hurst|ache|aches|aching|achy|sore|soreness|discomfort|pressure|presure|'
      'pressur|tight*|tigth*|squeez*|squeeze|crush*|heavy|heaviness|burning|burns|stabbing|sharp|stitch|killing|'
      'agony|durer*|dureri|durre|duere|doare|dore|doarre|doara|durut|dor!|junghi*|apas*|strang*|strange|stringe|'
      'frige!|frigea|clench*|clamp*|cramp|cramps|cramping|'
      'stransoare|stransura|strins*|arde|ardea|arsur*|intepatur*|intepa|injunghi*|greutate|presiune|jena|jeneaza|'
      'disconfort|taie|sageta*|sagetat*|constrict*|ghear*|crampa|chinuie|rupe|sfasie|sfasiere',
  'chest':
      'chest|chests|chestt|chestpain*|chets|chset|piept*|piep|pept|peptu|peptul|peptului|peipt*|pipt*|toracic*|torace|torac|stern*|breastbone|inima!|inimii!|'
      'heart!|hart!|dinpiept*|inpiept*|pepiept*|inchest|mychest|ticker|tickers',
  'severe':
      'severe*|sever*|worst|terrible|terribl*|bad|very|excruciating|unbearable|splitting|pounding|thunderclap|'
      'sudden*|intense|awful|horrible|crazy|groaznic*|ingrozitor*|insuportabil*|cumplit*|puternic*|teribil*|brusc*|'
      'dintr|rau|rea|tare|foarte|crunt*|atroce|violent*|nebun*|infernal*|grav*|incredibil*|extrem*',
  'vomit':
      'vomit*|vomat|vomam|voma|vome|vomita*|vomitat*|vomitam|vomism*|vars|varsa|varsat*|varsatur*|vomiting|verse|varse|'
      'vomite|vomiteze|vomeze|borat|borata|borasc|boraste|bori|borit|boreste|borale|'
      'vomitting|puke*|puking|barf*|sick|spew*|retch*|vommit*|voming',
  'blood':
      'sange*|sangel*|sanger*|singe*!|sinj*!|blood*|bloody|bleed*|bled|sangerez*|sangereaz*|sangerare*|sangerari|'
      'hemoragi*|sangeriu*|snge!|sanje!|blod!|bloood|blud!',
  'stool':
      'stool*|poo|poop*|poos|poos|feces|faeces|bowel*|scaun|scaunul|scaune|scaunele|scaunu|fecal*|fecale|caca|'
      'cacat|materii|motion|motions',
  'black': 'black|blak|negr*|negru|neagra|negre|negri|tarry|tar|smoala|pacura|catran*|dark|inchis*|inchisa',
  'swell':
      'swell*|swolen|swollen|swolled|swallen|puff*|umfl*|umfat*|tumefi*|edem*|inflamat*|bigger|huge|marit*|'
      'balloon*',
  'mouthparts':
      'lip|lips|lipp*|tongue*|tounge*|toungue|throat*|thraot|mouth|face|buz*|limb*|gat|gatul|gatu|gatlej*|gura|'
      'gurii|fata|fetei|obraz*|pleoap*|eyelid*|faringe|gob|gobs',
  // Parts of the face that can droop in a stroke, and the words for it.
  'facepart':
      'face|mouth|smile|lip|lips|eyelid|eye|cheek|fata|fetei|gura|gurii|zambet*|zambetul|buza|buzele|pleoapa|pleoapele|'
      'ochiul|obraz|obrazul|coltul',
  'droop':
      'droop*|drooping|droopy|sagging|lopsided|crooked|slanted|wonky|asymmetric*|stramb*|strimb*|asimetric*|'
      'paralizat*',
  'limbs':
      'maini|mainile|mana|hands|hand|picioare|picioarele|piciorul|picior|feet|foot|legs|leg|toes|fingers|degete|'
      'degetele|talpi|talpile|soles|brate|bratele|arms',
  'tired':
      'tired|tird|exhausted|exausted|fatigue*|fatigued|drained|weak|weakness|obosit*|obosita|oboseala|epuizat*|'
      'extenuat*|sleit*|frant*|slabiciune|sfarsit*|stors|stoarsa|moleseala|moale|lipsit',
  'poison':
      'bleach|clor|clorul|inalbitor*|domestos|detergent*|pods|antifreeze|antigel|petrol|gasoline|benzina|motorina|'
      'paraffin|otrava|caustic*|batteries|battery|baterie|bateria|baterii|pesticid*|ierbicid*|insecticid*|acid|'
      'acetona|degresant|antidaunatori|otravuri|mouthwash|spirt',
  'drug':
      'pastil*|tablet*|pills|pill|comprimat*|capsul*|drajeuri|paracetamol*|tylenol|panadol|ibuprofen*|nurofen|'
      'advil|aspirin*|algocalmin|xanax|alprazolam*|diazepam*|lorazepam*|zolpidem*|medicament*|meds|medicine*|'
      'medication*|insulin*|antidepres*|sleeping|dormit|somnifer*|calmant*|tramadol*|codein*|opioid*|antibiotic*|'
      'zopiclon*|imovane|stilnox|calpol|codamol|cocodamol|morphine|morfina|methadone|metadona|fentanyl|oxycodon*|'
      'oxycontin|pils|pillz|digoxin*|metotrexat*|methotrexat*|sertralin*|@medHigh|@medOther',
  // Medicines by name (medicines.dart, part 2 step 20): high risk in overdose at any time of day, and the others.
  'medHigh': medicinesHighRisk,
  'medOther': medicinesOther,
  'supplement': supplementWords,
  // Foods, habits and chores a person is "done with" or "finishes" ("termin cu dulciurile").
  'habit':
      'dulciuri*|dulce|dulciurile|zahar*|ciocolat*|prajitur*|fumat*|fumatul|tigar*|bautura|alcool*|mancare*|junk|'
      'cafea*|chipsuri*|pizza|carbohidrat*|paine*|painea|snacks|gustari*|suc|sucuri*|biscuit*|fursec*|inghetat*|'
      'bomboan*|semint*|frigider*|cumparaturi*|dieta|regim*|curatenie*|curatenia|munca|treaba|proiect*|examen*|'
      'sesiune*|tema|temele|serial*|netflix|sweets|sugar|chocolate|cake|crisps|chips|smoking|cigarettes|takeaway*|'
      'snacking|carbs|bread|soda|coffee|caffeine|cookies|fridge|leftovers|resturile|ramasitele|portia|farfuria|'
      'masa|cina|pranzul|dejunul',
  // Verb forms, so a symptom said in another tense still matches ("am văzut lucruri", "nu mai merg drept").
  'see': 'see|sees|seeing|saw|seen|vad|vezi|vede|vedem|vedeti|vedea|vedeam|vedeai|vazut|vazusem|vazuse|vazui|vazand',
  'hear': 'hear|hears|hearing|heard|aud|auzi|aude|auzim|auziti|auzea|auzeam|auzit|auzisem|auzind',
  'walk':
      'walk|walks|walking|walked|merg|mergi|merge|mergem|mergea|mergeam|mers|mearga|umblu|umbla|umblat|stau|sta|'
      'stand|standing',
  'shake':
      'shake|shakes|shaking|shaky|shakey|shook|tremble|trembles|trembling|trembled|tremor|tremors|tremur|tremura|'
      'tremure|tremurat|tremuram|tremurau|tremurand|tremurai',
  // Any alcoholic drink.
  'booze':
      'wine|vin|vinul|beer|beers|bere|berea|beri|vodka|vodca|whisky|whiskey|gin|rum|cider|lager|pint|pints|shot|shots|'
      'spirits|booze|alcohol|alcool|alcoolul|tuica|palinca|rachiu|tarie|coniac|brandy|lichior|prosecco|sampanie|'
      'champagne|tequila|cocktail|cocktails|spritz',
  // Foods served or cooked for oneself ("I cut myself an apple", "I burned myself some toast").
  'food':
      'apple|apples|toast|egg|eggs|steak|salad|orange|pear|banana|melon|cheese|ham|chicken|fish|potato|potatoes|bagel|'
      'muffin|onion|tomato|cucumber|carrot|lemon|lime|mango|pineapple|watermelon|loaf|baguette|wrap|burrito|omelette|'
      'pancake|pancakes|waffle|waffles|croissant|biscuit|cookie|dessert|pie|tart|soup|stew|curry|rice|pasta|noodles|'
      'sausage|bacon|bun|roll|steak|fries|chips|crisps|popcorn|porridge|oatmeal|yogurt|yoghurt|smoothie|juice|meal|'
      'dinner|lunch|breakfast|brunch|supper|snack|treat',
  'insulin':
      'insulin*|insulina|lantus|toujeo|abasaglar|levemir|tresiba|novorapid|humalog|apidra|fiasp|lyumjev|actrapid|'
      'humulin|insulatard|mixtard|novomix|semglee',
};

// ---------------------------------------------------------------------------
// Shared phrase lists.
// ---------------------------------------------------------------------------

/// Vomiting, as one pattern slot.
const _vomitSlot =
    '@vomit|threw up|thrown up|throw up|throwing up|chucked up|chucking up|chuck up|brought up|bringing up|'
    'spat up|spit up|spitting up|heaved up|sicked up|retching up|dat la boboci|dau la boboci|da la boboci|'
    'a dat afara|am dat afara|dat o afara|brought back up|bringing back up|came back up|coming back up|'
    'bringing it up|brought it up|bring it up|bringing everything up|bringing food up|heaving';

/// Red in vomit, by colour or texture, as one pattern slot.
const _redVomit =
    'red|bright red|dark red|fresh red|rosu|rosie|rosiatic*|clots|clot|clotted|cheaguri|cheag|streaked|'
    'streaks|streaky|dare|maroon|crimson|stacojiu|visiniu|visinie';

/// Red or pink in the stool, on the paper or in the bowl, as one pattern slot.
const _redStool = '$_redVomit|pink|roz|rozaliu|rozalii|rozalie|striuri|fresh blood';

/// Not keeping anything down, food or fluids.
const _cantKeepDown = [
  'cant|cannot|unable|couldnt ~3 keep ~5 in|down ; cant|cannot|unable|couldnt ~3 keep ~3 sips|water|anything|fluids|'
      'liquids|food|drinks ~2 down|in ; nothing|nimic ~2 stays|stay|staying|will stay|ramane|sta|nu sta ~1 down|'
      'in stomac|jos ; keep|keeps|kept ~1 bringing|throwing ~1 up ~3 even|everything|all|water ; bringing|throwing ~1 '
      'up ~2 even ~1 water|sips|fluids ; tot ~1 ce ~3 iau|mananc|beau|bea ~3 iese|vine ~2 inapoi|afara ; iese ~1 inapoi',
  'nu ~3 pot|poate|reusesc ~2 sa ~1 tin|tina|tine|retin ~3 nimic|apa|lichide|lichidele|mancarea ; nu ~2 tin|tine ~2 '
      'nimic ; nu ~2 tin|tine|retin|retine|pastrez|pastreaza ~3 apa|lichide|lichidele|lichid|ceai|ceaiul|o gura|'
      'nicio gura|nici o gura ; nici ~1 apa|ceaiul|ceai|lichidele|o gura ~2 nu ~2 tin|tine|retin|sta|stau|ramane|'
      'raman ; nu ~2 mi|imi|i|ii ~2 sta|ramane ~2 nimic|apa|ceaiul ~3 in ~1 stomac ; nici ~2 apa|lichide ~3 tin|pot|retin ; everything|tot ~3 comes|coming|came|iese|vine ~2 back ~1 up|out|'
      'afara ; dat|dau ~2 afara ~4 apa|lichide ~2 la ~1 fel',
];

/// Acting drunk without drink: a low sugar or lithium toxicity.
const _actingDrunk = [
  'acting|actin|behaving|seems|seeming|looks|sounds ~2 drunk|tipsy|beat|beata ; parca|like|as if ~2 sunt|e|este|im|'
      'i m|i am|shes|hes ~1 beat|beata|baut|bauta|drunk',
];

/// A changed mental state in plain words: muddled, staring, not answering.
const _alteredState = [
  'acting|actin|behaving|seems|seeming ~2 weird|strange|odd|aggressive|confused|bizarre|funny|not himself|not herself '
      '; cant|cannot|couldnt ~2 think ~1 straight|clearly|properly ; muddled|groggy|befuddled|foggy|spaced|spacey|'
      'vacant ; mumbl*|bolborose*|babbl* ; slumped ; not|isnt ~1 making|makin|talking ~2 any|much ~1 sense|sence|sens',
  'staring ~2 blankly|into space|at nothing|at the tv|at the wall|vacantly ; blank ~1 stare ; se ~1 uita ~2 in ~1 '
      'gol ; privire|privirea ~2 in ~1 gol|pierduta|fixa|goala',
  'wont|doesnt|cant|isnt|not ~2 answer|answering|respond|responding ~2 properly|me properly|normally|right ; '
      'nu ~2 raspunde|vorbeste|zice ~2 coerent|normal|cum trebuie ; nu ~3 zice|spune ~2 nimic ~1 coerent|logic',
  'brain ~3 fog|foggy|wading|mush|cotton wool ; vad ~2 totul ~2 in ~1 ceata|incetosat ; ma|se ~1 clatin|clatina ; '
      'nu ~2 nimeresc|nimereste|gasesc ~2 usa|drumul|clanta ; bumping|walking|walks|walked ~2 into ~2 stuff|things|'
      'walls|doors|furniture ; nu ~3 isi|si|imi|mi ~2 mai ~1 da|dau ~2 seama ~4 ce|unde|cine ; nu ~2 stie ~3 cum ~2 '
      'il|o|ma|te ~1 cheama ; doesnt|dont|didnt ~2 know ~2 his|her|my|their ~2 name ; dus ~2 cu ~1 pluta ; '
      'vorbeste ~2 in ~1 dodii|aiurea ; asking ~3 same ~1 question|thing ~3 over|again ; keeps|keep ~1 asking ~2 the '
      '~1 same ; tot ~1 intreaba|repeta ~2 acelasi|aceeasi|aceleasi',
];

/// Strong confusion: someone doesn't know where they are, talks nonsense.
const _strongConfusion = [
  'not making sense ; isnt making sense ; not talking sense ; talking|talks|speaking ~2 nonsense|gibberish|rubbish',
  'doesnt|dont|didnt ~2 know ~2 where ~2 he|she|they|i|is|am|are ; doesnt|didnt|dont ~2 recogni*|recogni*e ~2 me|us|anyone',
  'nu ~3 stie|stiu|stia|mai stie ~3 unde ~2 e|este|se afla|sunt|suntem|ma aflu|se gaseste|ne aflam',
  'nu ~3 stie|stiu|stia|mai stie ~2 ce ~1 zi|an|data|luna|ora ; nu ~3 stie|stia|mai stie ~2 cine ~1 e|este|sunt ; '
      'doesnt|dont|didnt ~2 know ~3 what ~1 day|year|month|date|time ; doesnt|dont|didnt ~2 know ~2 who ~1 he|she|i|they',
  'nu ~3 ne|ma|o|il|mai ~2 recunoaste|recunosc|recunostea',
  'nu ~3 stie|mai stie ~2 ce ~2 vorbeste|spune|zice|face',
  // "Aiurea" alone is everyday speech ("am mâncat aiurea azi"); talking it is the sign.
  'vorbeste|vorbesc|vorbea|vorbeai|vorbim|zice|zici|zicea|spune|spui|spunea|raspunde|raspundea ~2 aiurea|prostii|'
      'incoerent|anapoda|fara sens|fara noima ; aiureaza|o ia razna|a luat o razna ; bate campii',
  'dezorientat*|disoriented|disorientated|delir*|delirious ; halucin* ~3 confuz*|confused',
  'out of it ; not with it ; spaced out',
];

/// Any confusion. Plain "confused", and not knowing how one got somewhere, are only symptoms of the two-part
/// rules ("I don't know how I got here" alone is often a figure of speech).
const _confusion = [
  ..._strongConfusion,
  'confuz*|confused|confusd|confussed|confusion|confuzie|confuza|confuzat*|incoerent*|incoherent|zapacit*|buimac*|nauc* ; '
      'ametit ~2 rau|tare ; dont|doesnt|didnt|cant|cannot ~2 know|remember|tell ~2 how ~2 i|he|she|we|they ~1 got|get '
      '~1 here|there ; nu ~3 stiu|stie|stia|mai stiu|mai stie|imi amintesc|isi aminteste ~2 cum ~2 am|a|au|am ajuns|a '
      'ajuns ~2 ajuns|aici|acolo',
];

const _seizure = [
  'seizure*|seizing|siezure*|seisure*|seziure*|convuls*|convulsi* ; epileptic|epilepsy ~1 fit|fits|seizure|attack',
  'hes|shes|is|keeps|started|kept|its|was ~1 fitting ; fitting ~3 on ~2 floor|ground ; having|had|has|having ~2 a ~1 fit ; having|had|has|having ~1 fits|seizures|convulsions '
      '; fit ~2 on the floor',
  'face|facut|fac|are|avut|a|o ~2 o ~1 criza|crize ; criza|crize ~2 de ~1 epilepsie|convulsii|epileptic* ; '
      'criza ~2 acum|now ; se ~1 zbate|zbatea|zvarcoleste ; spume la gura|spuma la gura ; foam|foams|foamed|foaming|foamy ~3 mouth',
  'ochii ~2 dati ~2 peste ~1 cap ; eyes ~3 rolled|rolling ~2 back ; '
      'jerking|zvacn*|zvacnituri ~4 uncontrol*|necontrolat*|tot corpul|whole body|limbs|arms|corp*',
  'twitch*|jerk*|convuls*|zvacn*|shaking|tremura ~6 ^not|^isnt|^wont|^nu ~2 ^answer*|^respond*|^raspunde|'
      '^reactioneaza',
  'shaking|tremura|scutura ~3 all over|tot|whole body|tot corpul ~4 not responding|unresponsive|nu raspunde|'
      'nu reactioneaza',
  // Stiff and jerking, eyes rolled up, foaming, a bitten tongue.
  'went|gone|goes|turned|body|corpul|s a|se ~3 '
      'stiff|rigid|tense|tensed|intepenit*|inteapen*|intepeneste|inteapeneste|incordat* ~6 '
      'jerk*|shak*|twitch*|tremur*|tremurici|zgaltai*|scutur*|zvacn*|spasm*|convuls*|zbat* ; '
      'jerk*|twitch*|tremurici|tremuraturi|zgaltai*|zvacn*|spasm*|convuls* ~6 '
      'stiff|rigid|tensed|intepenit*|inteapen*|intepeneste|inteapeneste|incordat*',
  'jerk*|shak*|twitch*|zgaltai*|scutur*|tremur*|zbat*|convuls* ~5 foam|foams|foamed|foaming|foamy|froth*|spume|spuma|spumega ; '
      'foam|foams|foamed|foaming|foamy|froth*|spume|spuma|spumega ~5 jerk*|shak*|twitch*|zgaltai*|scutur*|tremur*|zbat*|convuls* ; a '
      '~1 facut ~1 spume ; bit|bitten|biting|muscat ~3 tongue|limba ~8 '
      'rigid|stiff|twitch*|jerk*|fit|convuls*',
  'grand ~1 mal ; petit ~1 mal ; tonic ~1 clonic ; absence ~1 seizure|seizures ; '
      'cazut|cade|cadea|picat ~1 in ~1 boala ; s ~1 a ~1 zgaltait|zbatut|scuturat ~1 tot|toata ; s ~1 a ~1 '
      'zbatut ~2 pe ~1 jos|podea ; zgaltai* ~2 tot ~1 corpul ; '
      'tremur*|tremurici|tremuraturi|spasm*|zvacn*|zgaltai*|scutur* ~8 tavalit|tavaleste|zbatut|zbate ~2 '
      'pe ~1 jos',
  'eyes|ochii|privirea ~3 up|rolled|rolling|in sus|dati|fixa|in gol|blank ~6 '
      'shak*|jerk*|twitch*|tremur*|tresare|zvacn*|spasm*|scutur*|zgaltai* ; '
      'shak*|jerk*|twitch*|tremur*|tresare|zvacn*|spasm*|scutur*|zgaltai* ~6 eyes|ochii|privirea ~3 '
      'up|rolled|rolling|in sus|dati|fixa|in gol|blank ; '
      'tresare|tresar|tresarea|jerks|jerking|twitch*|zvacneste ~2 ritmic|rhythmic*|ritmat|regulat ; '
      'rhythmic* ~2 jerk*|twitch*|shaking|movements|miscari|zvacnituri',
  'spasm*|scutura|scutur*|jerk*|twitch*|convuls* ~6 ^nu|^not|^doesnt|^cant|^isnt ~2 '
      'aude|auzi|hear|hears|hearing|raspunde|respond*|reactioneaza ; '
      'jerk*|jerked|twitch*|zvacn*|zbat*|convuls* ~4 on|pe ~3 the|office|kitchen|bathroom ~1 '
      'floor|ground|jos|podea ; '
      // On the floor, then jerking: either order ("my brother is on the floor shaking and jerking").
      'floor|ground|pe jos|podea|podeaua ~6 jerk*|zvacn*|zbat*|convuls*|spasm*|zgaltai* ; '
      // Jerking that won't stop ("shaking and jerking and it won't stop", "se zbate și nu se oprește").
      'jerking|jerks|jerked|zvacneste|zvacnea|zvacnituri|se zbate|se zbatea ~6 wont|cant|doesnt|isnt|not|nu ~3 stop|'
      'stopping|opreste|inceteaza|trece ; dropped|fell|collapsed|went down|cazut|picat ~4 '
      'jerk*|jerked|twitch*|fitting|convuls*|zbat* ; jerking|jerks ~2 all ~1 over',
];

const _unresponsive = [
  'lesinat|lesinata|lesina|lesinat*|lesin!|lesinul|lesnat|leshinat|lesinat ; a ~1 cazut ~2 lat|din picioare|fara cunostinta',
  'fainted|faintd|fainting|passed out|passd out|past out|blacked out|collapsed|colapsed|collasped|collapse|keeled over|'
      'out cold|dropped unconscious',
  'unconscious*|inconstient*|incostient*|inconstien*|unresponsive|unrepsonsive|unresponsiv',
  'si ~1 a ~1 pierdut ~2 cunostinta|cunostiinta|cunostinta|constiinta ; pierdut ~2 cunostinta|cunostiinta ; '
      'lost|losing|lose ~1 consciousness|conciousness|consiousness',
  'not|isnt|wont|doesnt|didnt|hasnt|hes not|shes not ~1 respond*|responsive|waking|wake|breathing|breathe|'
      'reacting|moving',
  'cant|cannot|couldnt|can not|unable ~3 wake|rouse|waken|woken',
  'hasnt|hadnt|havent|not ~1 woken|waken|woke|come round|come to|come around ; cant|cannot|couldnt|unable ~3 get ~2 '
      'a|any ~1 response|reaction|answer ~2 from|out of',
  'cazut|cazuta|prabusit|prabusita|lesinat|lesinata ~6 nu ~2 vorbeste|poate vorbi|zice nimic ; collapsed|fell|'
      'fainted ~6 not|isnt|cant|wont|cannot ~2 talking|speaking|talk|speak',
  // Found down and not answering: a fall or collapse, or eyes closed, with no answer, either order ("grandma fell
  // in the bathroom and she's not answering me", "her eyes are closed and he won't respond").
  'collapsed|fell|fallen|fainted|dropped|slumped ~8 not|isnt|wont|doesnt|didnt|hasnt|cant|cannot|stopped ~2 '
      'answer|answering|answers|respond|responding|reply|replying|talking|speaking|moving ; '
      'eyes ~3 closed|shut ~8 not|isnt|wont|doesnt|didnt|hasnt|cant|cannot|stopped ~2 answer|answering|answers|'
      'respond|responding|reply|replying|talking|speaking|moving|wake|waking ; not|isnt|wont|doesnt|didnt|hasnt|cant|'
      'cannot|stopped ~2 answer|answering|answers|respond|responding|reply|replying|talking|speaking|moving|wake|'
      'waking ~8 eyes ~3 closed|shut ; ochii ~3 inchisi ~8 nu ~3 raspunde|reactioneaza|vorbeste|misca|trezeste ; '
      'nu ~3 raspunde|reactioneaza|vorbeste|misca|trezeste ~8 ochii ~3 inchisi',
  'nu ~3 raspunde|reactioneaza|mai reactioneaza|se trezeste|se mai trezeste|respira|isi revine|si revine|'
      'mai respira|isi mai revine|se misca|mai misca|misca',
  // The same signs in the perfect tense, which goes on until now ("de atunci nu s-a mai trezit", "n-a mai
  // reacționat", "nu și-a mai revenit").
  'n|nu ~2 s|si|a ~1 a ~1 mai ~1 trezit|revenit|miscat|reactionat|respirat|raspuns ; n|nu ~1 a ~1 mai ~1 reactionat|'
      'respirat|raspuns|deschis ochii ; n|nu ~2 s|si ~1 a ~1 trezit|revenit|miscat ~3 de ~1 atunci|deloc|inca',
  'nu ~3 il|l|o|pot|putem|poate|reusesc|reusim ~3 trezi|trezim|trezesc|trezeasca|scula',
  'stopped breathing ; s ~1 a ~1 oprit ~2 din respirat|respiratia ; nu mai respira ; zace ~3 jos|pe jos|nemiscat* ; '
      's ~1 a ~1 prabusit|prabusit|prabusita ; floppy ; went|gone|going|is|feels|go ~2 limp ; '
      'bebe|bebelus*|copil*|baby|toddler ~4 moale|molatic|inert*|limp ; inert|inerta ; not breathing normally ; breathing ~2 strange|weird|funny|abnormal ; '
      'respira ~2 ciudat|anormal!|ragait|horcait|sacadat ; horcai*|gasp* ~3 not responding',
  'eyes|ochii ~4 open|deschisi ~6 nobody|noone|no one ~1 home ; lights ~2 on ~3 nobody|noone|no one ~1 home ; not|isnt|wont|doesnt|didnt|hasnt|hes not|shes not ~1 '
      'react|reacts|flinch|flinching|come round|come to|come around ; '
      'cant|cannot|couldnt|can not|unable ~3 get|wake ~2 him|her|them|mum|dad|mom ~1 up ; '
      'zonked|conked|spark ~1 out ~6 cant|wont|not|isnt',
  'nu ~2 da|mai da|dadea ~2 niciun|nici un|vreun ~1 semn ~2 de ~1 viata ; jos|pe jos|podea|baie|gasit ~8 nu ~2 da|mai da ~2 niciun|nici un|vreun ~1 semn ; nu ~2 da ~2 semne ~2 de ~1 viata ; no ~1 '
      'sign|signs ~2 of ~1 life ; a ~1 picat|cazut ~1 lat|din picioare|jos ~6 nu ~2 '
      'zice|vorbeste|raspunde|misca|reactioneaza ; a ~1 picat ~2 din ~1 picioare ; nu ~4 vine|revine|veni|venit '
      '~2 in ~1 simtiri|fire ; nu ~3 si|isi ~2 mai ~1 revine|vine',
];

const _breathing = [
  'cant|cannot|couldnt|cnt|cudnt|unable|can not|cant ~3 breath*|breth*|brethe|breate|breahte|breathing|brathe|'
      'breeth*|respir* ; havent|hasnt|hadnt|wasnt|isnt|not|werent|arent ~3 able ~2 to ~1 breath*|breathe|breth*',
  // An asthma attack the reliever does not help (NHS "Asthma attack").
  'inhaler|inhalers|puffer|ventolin|salbutamol|reliever|nebuliser|nebulizer ~3 not|isnt|wont|doesnt|didnt|aint|'
      'arent|stopped ~2 working|work|helping|help|doing ; inhaler|puffer|ventolin ~2 no ~1 help|use|good ; '
      'spray|spray ul|sprayul|pompa|pompita|inhalator*|ventolin*|salbutamol ~4 nu ~3 ajuta|merge|trece|functioneaza|'
      'face ; nu ~3 trece|ajuta|opreste|cedeaza ~3 spray|spray ul|sprayul|pompa|pompita|inhalator*|ventolin*',
  'nu ~3 poate|pot|mai poate|mai pot|reuseste|reusesc ~2 trage|trag ~2 sufletul|sufletu|aer|aerul ; abia ~3 '
      'trage|trag ~2 sufletul|sufletu',
  'struggl*|fighting|gasping|grasping|battling|labou*|labor* ~3 breath*|air|breathe|breathing ; gasping ; gasp ~2 for ; '
      'hard to breathe|hard to breath ; hardly|barely ~2 breath*|breating ; difficulty|trouble|problem ~2 breathing|'
      'breathe ; cant ~1 catch ~2 breath ; not getting ~2 air|enough air ; no air ; air hunger',
  'nu ~2 pot|poate|putem|poti|puteam|mai pot|mai poate|reusesc|reuseste|mai reusesc ~3 respira|respir|respire|'
      'respiri|sufla|trage aer|trage aerul|lua aer',
  'nu ~2 s|sunt|e|este|mai|mai sunt|mai e ~2 in ~1 stare ~2 sa ~1 respir|respire|respira ; '
      'nu ~2 mai ~1 respir ; nu respir ; n|nu ~2 am|are|mai am|mai are ~2 aer ; nu ~3 ajunge|ajunga ~2 aer*|aerul',
  'lipseste|lipsa|lipsesc ~2 aer* ; aer*|aerul ~2 nu ~2 imi|mi ~1 ajunge ; ma ~1 sufoc! ; se ~1 sufoca! ; sufocare!|'
      'sufocant! ; ma ~1 sufocam ; se ~1 sufoca ; sufocandu!|sufocand! ; ma ~1 inec|inecam ; se ~1 ineaca|ineca ; inecat|inecata|innecat* ; '
      'sa inecat',
  'abia ~2 respir|respira|mai respir|mai respira|trag aer ; respir|respira|respire|respirand ~3 greu|cu greu|foarte greu|'
      'cu greutate|anevoie|chinuit|cu chiu ; respiratie|respiratia ~3 grea|dificila|ingreunata|ingreunat* ; '
      'dificultat* ~3 de|la ~1 respirat*|respiratie',
  // The same difficulty said the other way round, as a hard thing to do ("mi-e (foarte) greu să respir", "îmi e
  // greu de respirat", "it's hard for me to breathe"), as "respir greu" and "hard to breathe" are.
  'greu|dificil|anevoie|imposibil ~2 sa|de ~1 respir|respire|respira|respiri|respirat ; hard|difficult|impossible ~3 '
      'to ~1 breathe|breath',
  'choking|choked|chokes|choke ; choking ~2 on ; s ~1 a ~1 sufocat',
  'buze*|buzele|lips|lip ~~ blue|albastr*|vinet*|invinetit*|grey|gray|gri|cenusiu*|mov ; gri|vinet*|cenusiu*|'
      'albastru|albastra|mov|vanat|vanata ~2 la fata|in fata ; facut|facuta ~1 mov|vanat|vanata|vinet|vineta ; face|skin|lips ~3 turning|turned|going|is|looks|gone ~2 blue|grey|gray ; '
      'turning|turned|going|went|gone|goes|go ~1 blue|grey|gray ; se ~1 invineteste ; s ~1 a ~1 invinetit|invinetit* ; e|s ~2 vanat|vinet ~3 la fata',
  'cant|cannot|couldnt ~3 get ~2 air|enough air|any air|a breath ; cant|cannot|unable ~3 get ~2 words ~2 out ; nu ~3 poate|pot|mai poate|mai pot ~2 scoate ~2 cuvant|vorba|sunet',
  'cant|cannot|couldnt|unable ~3 finish ~3 sentence|sentences|a sentence ; nu ~3 poate|pot|mai poate|mai pot|reuseste|'
      'reusesc ~2 termina|termine|duce|incheia ~3 propozitia|propozitie|propozitii|fraza|o fraza ; gafai*|gafaie|gafaind|'
      'gafaiala ; nu ~2 mai ~1 poate|pot ~1 vorbi ~3 de|din ~3 aer|respirat*|gafai*',
  'breath*|breathing|gasping|respira|respir* ~4 like|ca ~3 fish|peste ; every|each ~1 breath ~3 is ~2 a|an ~1 '
      'fight|struggle|effort|battle|chore ; fiecare ~1 respiratie|gura ~4 lupta|chin|efort ; '
      'breath*|breathing|breathe|respir* ~4 through|prin|printr ~2 a|un ~1 straw|pai ; straw|pai ~4 '
      'breath*|respir*',
  'only|just|abia ~4 say|get|speak|talk|scoate|spune|zice ~3 #small|one|two|three|a few|a couple '
      'of|cateva|un|doua|trei ~1 word|words|cuvant|cuvinte ~4 at a time|then|before|without|between|breath|breaths|respir*|stop|ma opresc|pauza|o data|odata ; cant|cannot|couldnt|unable ~3 finish|complete '
      '~2 a ~1 word|words ; word|words ~2 at ~1 a ~1 time ; cant|cannot|couldnt|unable ~3 get|make ~3 '
      'any|a ~1 sound|noise ; nu ~3 poate|scoate|mai poate ~3 niciun|nici un ~1 sunet',
  'sounds|sound|sounding ~3 like ~3 drowning|choking|inec* ; '
      'gurgl*|gurgly|bubbly|rattl*|rattly|crackly ~4 breath*|breathe|breathes|breathing|chest|respir* ; '
      'breath*|breathe|breathes|breathing|respir* ~4 gurgl*|gurgly|rattl*|rattly',
  'cant|cannot ~1 breed! ; nu ~2 pot|poate ~2 breathe|breath ; nostril*|nari|narile ~3 '
      'flar*|flaring|flare|se umfla|fluture|freamata ; grunt*|grunting|geme|gemete|geamat ~4 '
      'each|every|with|la fiecare ~1 breath|respiratie ; ribs|coaste|coastele|ribcage ~4 '
      'sucking|sucked|pulling|pulled|tugging|trag|se trag|retract* ; sucking|tugging|pulling ~2 in ~3 '
      'ribs|neck|throat|under ; respira ~2 cu ~1 burta ; head ~1 bobbing',
  'clutching|grabbing|gripping ~3 his|her|my|their|at ~1 throat|neck ; holding ~3 his|her|my|their ~1 throat ; isi|si ~1 '
      'tine|duce|apuca ~3 gatul|de gat|la gat ; buze|buzele|lips|lip|face|fata|skin|pielea ~3 '
      'greyish|grayish|bluish|blueish|purplish|albastrui|vinetiu|violacee|vinete|cenusie ; '
      'vanat*|vinet*|blue|albastr*|grey|gray|gri|purple|mov ~3 in ~1 jurul ~1 gurii|buzelor ; '
      'blue|grey|gray|purple ~3 around|round ~2 the|his|her|my ~1 mouth|lips',
  'im|i am|hes|shes|he is|she is|is|feel|feels|feeling ~3 suffocat*|smother* ; suffocating|smothering '
      '; ma|se ~1 inabus|inabusa|inabuse|inabuseste|inabusesc ; ma|il|o|te ~1 ia|apuca|lua ~2 cu ~1 '
      'sufocat*|sufocare|sufocatul ; ma|se|te ~1 '
      'vinetesc|invinetesc|vanatesc|vineteste|invineteste|vanateste',
  'airway*|airways|cai respiratorii ~4 narrow*|closing|tight*|stramt*|ingust*|inchid* ; '
      'whistl*|wheez*|suier*|suiera|suierat ~4 breath*|breathe|breathing|respir*|respiratie ~6 '
      'blue|vanat*|vinet*|cant|nu pot|lips|buze',
  'nu ~5 trag|trage ~2 aer|aerul|sufletul|sufletu|rasuflarea|rasuflare|respiratia ; nu ~3 '
      'intra|ajunge|trece|patrunde ~2 aer|aerul ; aer|aerul ~2 nu ~2 intra|trece|ajunge ; '
      'mi|i|ii|imi|ti|iti ~1 se ~1 taie|opreste ~1 respiratia|rasuflarea|suflul|suflarea',
];

const _chestPain = [
  '@pain ~5 @chest ; @chest ~4 @pain',
  'heart attack|heartattack|hart attack|heart atack|heart attak ; infarct*|infract|infractul|infaarct|infarctus|ifarct ; '
      'atac ~1 de ~1 cord|inima ; atac ~1 cardiac ; criza ~1 cardiaca ; cardiac ~1 arrest ; stop ~1 cardiac ; '
      'angina ~1 pectoris|pectorala|attack ; sindrom coronarian',
  'elephant ~5 chest ; weight ~3 on ~3 chest ; sitting ~2 on ~2 my|his|her ~1 chest ; greutate|ceva ~3 pe ~2 piept* ; '
      'ceva ~3 piept* ~3 apasa ; @chest ~3 ^killing ; @chest ~4 feel* ~3 like ~3 squeez*|crush*|vice|band|exploding|'
      'explode ; chest|piept|pieptul ~3 explod*|explodeaza ; inima ~3 strange|stoarce',
  // Something heavy on the chest, a band round it, a hand clutching it.
  'elephant|elefant|piatra|bolovan|caramida|brick|rock|stone|anvil|ton|tona|sac|weight|greutate|cineva|someone ~5 '
      'on|pe|sits on|sta pe ~2 chest|piept|pieptul|piepu|torace ; '
      'band|belt|vice|strap|rope|cerc|menghina|chinga|curea ~3 tight*|squeez*|strang*|stringe|strans*|constrict* ~4 '
      'chest|ribs|ribcage|piept*|coaste|coastele|torace ; tight*|squeez*|strang*|stringe ~2 round|around|in jurul ~2 '
      'his|her|my|the|lui|ei ~1 chest|ribs|ribcage|piept*|coaste|coastele ; '
      'clutching|clutches|clutched|clutch|grabbing|grabbed|gripping|gripped ~3 his|her|my|their|at ~1 chest ; '
      'isi|si|imi|mi ~1 tine|tinea|apasa|apasa ~2 mana|mainile|pieptul ~2 pe|la ~1 piept ; se ~1 tine ~2 de ~1 piept',
  // Fire, a fist or a clamp in the chest; a heavy ring round the heart.
  '@chest ~3 on ~1 fire ; fist|clench*|clamp*|gheara|pumn ~5 @chest ; '
      'cerc|inel|menghina|chinga ~4 pe|in jurul|peste ~2 '
      'inima|piept*|pieptul ; ma|il|o ~1 frige|arde|ustura ~2 in|la ~1 piept*|pieptul',
  // Spreading into the jaw or the left arm.
  'spread*|spreads|radiat*|going|goes|moving|travel*|shoot*|shooting|iradiaz*|intinde|merge|coboara|urca '
      '~3 into|to|down|up|in|spre|pe ~3 jaw|left arm|falca|bratul stang|mana stanga|maxilar ; @pain ~4 '
      'stanga|left ~4 falca|jaw|maxilar ; @pain ~4 falca|jaw|maxilar ~4 stanga|left',
  // Misspellings of a red-flag word that are words in their own right, so
  // they are never typo-matched alone (spec part 2.3): "chess pain", "cheat
  // pain", "heard attack", "ma doar pieptu" (for "mă doare").
  'chess!|cheat!|chesst|chect ~1 @pain ; heard! ~1 attack|atack|attak|atac ; '
      'ma|o|il|l|i|ii|imi|mi|te|ne ~1 doar! ~3 @chest',
  // A comb ("pieptene") never hurts: it is a typo of "piept" here.
  'doare|dor|durere|junghi|junghie|strange|apasa|arde ~2 in|la ~1 ^pieptene|^pieptenele|^pieptan',
  // Angina medicine that does not help.
  'nitro*|gtn|nitroglicerin*|nitromint|isosorbid*|angina spray|angina tablets|spray ul pentru '
      'inima|spray pentru angina ~8 still|not|nu|didnt|isnt|wont|hasnt ~3 '
      'there|trece|working|helping|help|ajuta|gone|going away|easing|cedeaza|trecut',
];

const _stroke = [
  'face|fata|fetei|obraz|obrazul|fatza ~3 droop*|drooping|droopy|sag*|lopsided|uneven|crooked|fallen|'
      'cazut*|cazuta|picat|picata|stramb*|strimb*|asimetric*|paraliz*|amortit*|trasa|lasata|lasat ; droop*! ; lopsided ; '
      // Any part of the face, any word for its drooping, either order ("her mouth looks crooked", "his smile is
      // uneven", "gura i s-a strâmbat").
      '@facepart ~3 @droop ; @droop ~3 @facepart ; '
      'jumatate|jumatatea ~2 de ~1 fata|fetei ~4 picat*|cazut*|lasat*|paraliz*|amortit*|strambat*',
  'face|fata|mouth|gura|smile|zambet*|zambetul ~~ one side|o parte|pe o parte|intr o parte|one sided ; '
      'i|mi|ii|si ~1 a ~1 cazut ~2 gura|fata|coltul|buza ; gura ~3 stramb*|strimb*|cazut*|intr o parte|pe o parte|'
      'trasa|lasata ; '
      'coltul ~1 gurii ~3 cazut|lasat|tras ; smile ~3 lopsided|uneven|crooked|droop* ; fata ~2 cazuta ~2 pe ~1 o parte|'
      'intr o parte',
  'slurred|slurring|slurrin|slured|slurd|slurin* ; speech ~3 slurred|blurred|garbled|weird|strange|funny|confused|jumbled|muddled|gone ; '
      'words ~3 slurred|jumbled|mixed up|all wrong|wont come ; vorbeste|vorbesc|vorbea|vorbire|vorbirea|vorbeasca|vorbi|vorbeste ~3 '
      'ciudat|incurcat|incalcit|peltic*|pelticit*|neclar|greu|impleticit*|ingaimat|strain|anormal|incoerent|'
      'impleticita|lalait|ca beat',
  'i|ii ~1 se ~1 impleticeste ~1 limba ; limba ~2 impleticit*|grea|ii sta ; nu ~3 poate|pot|mai poate|mai pot ~2 '
      'vorbi|articula|vorbeasca|pronunta ; cant|cannot|unable|couldnt ~3 talk|speak|say ; cant|cannot|unable|couldnt '
      '~3 get|find ~2 words|a word ; isi|si ~2 incurca|cauta ~2 cuvintele ; nu ~2 isi|si|imi|mi ~2 gaseste|gasesc ~2 cuvintele ; '
      'nu ~2 gaseste|gasea|mai gaseste|poate gasi ~2 cuvintele|cuvinte|vorbele ; amesteca|amestecă|incurca|inverseaza|'
      'amesteca ~2 cuvintele|vorbele|cuvinte|silabele ; mixing|mixes|mixed|muddling|muddles|jumbling ~1 up ~2 his|her|my|'
      'the ~1 words ; cant|cannot|couldnt ~2 find ~3 the ~1 words|right words',
  'talking|talks|talk|speaking|speaks|sounds|sounding|slurring|vorbeste|vorbea|vorbesc ~5 drunk|beat|beata|baut|bauta '
      '~8 hasnt|hadnt|havent|didnt|not|isnt|nu|n|without|fara ~3 drunk|had|drink*|drop|alcohol|anything|baut|bea|'
      'alcool|nimic',
  'arm|arms|brat*|bratul ~3 weak|numb|dead|limp|paraly*|amortit*|slab*|moale|heavy|grea|greu ; '
      'one side|partea stanga|partea dreapta|left side|right side|jumatate de corp|jumatatea corpului|jumatate de fata|'
      'jumatatea fetei|on one side|pe o parte|o parte a corpului ~~ weak|weakness|numb|numbness|amortit*|amorteala|'
      'paraliz*|paraly*|slabit*|slabita|slaba|moale|nu o simt|nu mai simt|cant feel|cant move|pins|tingl*|tingly|'
      'furnic*|dead|went dead|gave out|gave way|clumsy|useless|nu ma asculta|nu asculta ; i|mi|si ~1 a ~1 slabit ~2 partea|o parte|bratul|'
      'mana|piciorul',
  'cant|cannot|couldnt|unable ~3 lift|raise|move ~3 arm|arms|hand ; nu ~3 poate|pot|mai poate|mai pot ~2 ridica|'
      'ridice|misca ~3 brat*|bratul|mana|mana',
  // An arm or leg that will not obey, in any verb of moving ("her right arm won't go up", "his leg won't lift",
  // "mâna nu i se mai ridică").
  'arm|arms|hand|leg ~3 wont|cant|cannot|doesnt|didnt|isnt|wouldnt|couldnt|not ~2 go up|come up|lift|lifting|raise|'
      'rise|move|moving|work|working|respond|responding|obey|stay up|hold up|do anything ; '
      'mana|bratul|piciorul ~3 nu ~3 se ridica|se mai ridica|ridica|se misca|se mai misca|misca|asculta|mai asculta',
  'nu ~2 mai ~2 simt|simte ~2 mana|bratul|piciorul|fata|partea|jumatate ; nu ~2 imi|mi|isi|si ~1 simt|simte ~2 '
      'mana|bratul|piciorul|fata|partea|jumatate|jumatatea ; nu ~2 imi|mi|isi|si ~2 mai ~1 simt|simte ~2 '
      'mana|bratul|piciorul|fata|partea ; cant ~1 feel ~3 arm|hand|leg|face|side',
  'nu ~2 mai ~2 vad|vede|vedea ~3 cu ~2 ochi*|ochiul ; brusc|dintr ~4 nu ~2 vad|vede|mai vad|mai vede ; '
      'nu ~2 vad|vede ~2 nimic ; lost|losing|loss ~3 vision|sight|eyesight ; vision ~3 went|gone|black|lost|blacked ; '
      'pierdut ~3 vederea ; orbit ~2 brusc ; brusc ~2 orb*|orbit ; went ~1 blind ; vad|vede|vedea|vezi ~1 dublu ; double ~1 vision ; '
      'cant ~1 see ~3 one eye|out of',
  // "having a stoke": a common misspelling that is a word (and a town) on its own.
  'having|had|has|have|havin|a|mini ~1 stoke! ; '
      'talks|talking|speaks|speaking|sounds|sounding ~1 funny|weird|strange|odd|wrong|slurred|garbled|drunk ; '
      'arm|arms|hand|leg|side ~3 isnt|not|wont|stopped|doesnt ~1 working|work|moving|move ; '
      'words|cuvintele|vorbele ~3 coming|come|came|iese|ies ~1 out ~1 wrong|weird|funny|strange|jumbled|garbled ; '
      'cuvintele|vorbele ~3 ies|iese ~2 gresit|gresite|anapoda|aiurea|alandala|amestecate',
  'stroke!|strokes!|stroek|storke|avc ; accident ~1 vascular* ; atac ~1 cerebral|vascular ; congestie ~1 cerebral* ; '
      'mini ~1 stroke ; tia! ; hemoragie ~1 cerebrala ; ischemi* ~1 cerebral* ; blocaj ~1 cerebral',
  ..._strongConfusion,
  'words|speech|vorbele|cuvintele|vorbirea ~4 gibberish|garbled|jumbled|nonsense|wrong '
      'order|backwards|scrambled|alandala|anapoda|amestecate ; gibberish|garbled ; '
      'talking|speaking|says|saying ~3 gibberish|nonsense words|wrong words|the wrong word',
  'cant|cannot|couldnt|unable ~3 hold|grip|grasp ~4 '
      'cup|mug|glass|fork|spoon|pen|phone|cutlery|knife|kettle|cana|lingura ; '
      'slipping|slips|slipped|falling|dropping|drops|dropped|keeps dropping ~3 from|out of ~2 her|his|my '
      '~1 hand|hands|fingers ; nu ~3 poate|pot|mai poate|mai pot|reuseste ~2 tine|tina|apuca|prinde|ridica '
      '~3 lingura|cana|paharul|furculita|telefonul|obiecte|cutitul|stiloul|pixul|nimic in mana ; '
      'ii|imi|mi|i ~1 cade|cad|scapa ~3 din ~1 mana|maini',
  'face|fata|jumatate|half|side|obraz* ~6 like|ca|parca|as if|as though ~4 '
      'dentist|anestezi*|injection|novocain*|numbing|anaesthetic|anesthetic ; half ~2 my|his|her|the ~1 '
      'face ~3 numb|dead|frozen|tingl*|amortit*|furnica|pins',
  'leg|legs|knee|piciorul|genunchiul ~3 gave|gives|giving|gone ~1 out|way ~6 one side|o '
      'parte|dragging|drag|trage|taraste ; dragging|drags|trailing ~2 his|her|my|one ~1 leg|foot ; '
      'isi|si|imi|mi ~1 taraste|trage ~1 piciorul',
  'keep|keeps|kept ~1 saying ~4 when ~2 i|he|she|they ~1 mean|means|meant ; '
      'zic|zice|spun|spune ~4 in ~1 loc ~1 de ; wrong ~1 word|words ~3 for|instead ; spune|zice|vorbeste|scoate ~4 cuvinte|cuvintele|cuvantul ~2 gresit|gresite|aiurea|altele',
  'eye|mouth|cheek|eyelid|lip|ochiul|pleoapa|obrazul|obraz|buza|gura|coltul ~4 '
      'droop*|sag*|sagging|lopsided|lasat|lasata|cazut|cazuta|strambat*|picat|picata ; i|ii|mi|imi|si|isi '
      '~1 s|se ~1 a ~1 lasat|cazut|strambat|strimbat|paralizat|amortit ~1 '
      'ochiul|obrazul|gura|fata|pleoapa|coltul|buza|mana|bratul|piciorul|partea ; s ~1 a ~1 '
      'strambat|strimbat ~2 la ~1 fata|gura ; stramb*|strimb* ~~ gura|fata|fetei|obraz*|gurii',
  'arm|arms|one ~3 drift*|drifting|drifts|sinks|sinking ~2 down|away ; cant|cannot|unable ~3 keep|hold '
      '~3 both arms|his arms|her arms|arms|my arms|an arm|one arm ~1 up ; dribbl*|drool*|dripping|leaking|curge|scurge ~6 '
      'side|corner|coltul|o parte ~2 of ~2 mouth|gura|gurii ; dribbl*|drool* ~4 one side|o parte|out the '
      'side ; hand|arm|leg|fingers|mana|bratul|piciorul|degetele ~3 went|gone|is|feels|got|turned ~1 '
      'clumsy|useless|floppy|limp ; lost|losing|lose ~2 the ~1 use ~2 of ~3 hand|arm|leg|side|fingers ; nu '
      '~3 mai ~1 poate|pot ~2 folosi|misca|controla ~2 mana|bratul|piciorul|degetele|partea',
  'vorbeste|vorbesc|vorbea|vorbire|vorbirea|talks|talking|speaks|speaking|sounds|sounding ~6 marbles|cotton wool|cartof in gura ; ca ~1 si ~1 cum ~2 ar ~1 avea ~2 gura ~1 plina ; bolborose* ~6 brusc|dintr o data|deodata|nu|ciudat|acum ; nu ~1 l|il|o|i|ii|le ~1 intelegem|inteleg|intelege|intelegeti ~3 ce ~2 '
      'zice|spune|vorbeste ; vorbeste|zice|spune ~4 nu ~2 se ~1 intelege|intelegea',
  'nu ~3 poate|pot|mai poate|mai pot|reuseste|reusesc ~2 lega|lege|lipi|forma|pune|face ~2 '
      'cuvintele|cuvinte|doua cuvinte|vorbele|propozitii|propozitia|o propozitie|fraze ; '
      'cant|cannot|couldnt|unable ~3 put|string|form|get ~3 words|sentence|a sentence|sentences ~1 '
      'together ; ma|il|o|l|i|ii ~1 lasa|lasat ~2 mana|bratul|piciorul ; mana|bratul|piciorul ~2 nu ~1 '
      'ma|il|o ~1 asculta|mai asculta',
];

const _anaphylaxis = [
  '@swell ~~ @mouthparts',
  'throat|gat|gatul|gatu|gatlej ~~ closing|close|closes|closed|tight|tightening|tighter|inchide|inchis|inchida|'
      'strange|stringe|stramt*|strans*|stramtat|blocat|blocheaza ; closing ~1 up',
  'cant|cannot|unable|struggl*|couldnt ~2 swallow ; nu ~2 pot|poate|mai pot|mai poate ~2 inghiti|inghit|sa inghit|'
      'sa inghita',
  // The throat named first, "closing" later in the sentence.
  'gat|gatul|gatu|gatlej ~6 mi|i|ii|imi ~1 se ~1 inchide|strange|stramteaza|blocheaza ; mi|i|ii|imi ~1 se ~1 inchide|'
      'stramteaza|blocheaza ~3 gat|gatul|gatu|gatlej ; throat ~6 closing ~1 up ; throat ~6 like ~3 closing|shutting|'
      'closes ; throat ~6 is|s|keeps ~1 closing|tightening|shutting',
  'anafila*|anaphyla*|anafilactic*|anaphylactic*|anafilaxi*|anafilactic ; soc ~1 alergic|anafilactic ; edem ~2 glot*|'
      'quincke ; angioedem*|angioedema|angio edem ; severe|serious|bad|grava|severa|puternica|serioasa|'
      'massive ~2 allergic|alergic*|alergie ~2 reaction|reactie ; allergic|alergica ~1 reaction|reactie ~3 severe|'
      'grava|severa|puternica|serioasa',
  'epipen*|epi pen|epipeen ; adrenalin* ~3 auto|injector|stilou|pen|seringa ; stilou ~3 adrenalin*',
  'mi|i|ii|imi|au ~2 crescut|crescute|umflat ~2 buzele|limba|buza ; buzele|limba|buza ~3 cat ~2 '
      'doua|o|un ~1 perne|perna|cartof|minge ; limba ~3 mare|umflata|groasa ~3 in ~1 gura ; nu ~2 mai ~1 '
      'incape ~3 limba|in gura ; limba ~6 nu ~2 mai ~1 incape ; tongue ~3 too ~1 big ; lips|lip ~3 '
      'like|size ~3 pillows|sausages|balloons|a duck|duck ; tongue ~3 feels ~2 huge|massive|thick|too big',
];

const _giBleed = [
  '@vomit ~4 @blood ; @blood ~3 in ~3 vomit*|voma|varsatura|varsaturi|sick|puke ; throw*|threw|thrown|bringing|'
      'brought ~1 up ~3 @blood ; @vomit ~2 cu ~1 sange|singe ; sange|singe ~2 in ~1 voma|varsatura|vomitat',
  '@vomit ~5 coffee ~1 ground* ; @vomit ~5 zat|zatul ; coffee ~1 ground* ~4 vomit*|sick|throw*|threw ; '
      'brought|bringing|brings|bring|coughed|coughing|came|comes|coming|threw|throwing|thrown ~1 up ~6 coffee ~1 '
      'ground*|grinds ; dau|dat|da|scos|scot|scoate ~2 afara ~5 zat|zatul|sange|singe ; '
      'looks|looked|looking|look|something ~2 like ~1 coffee ~1 ground*|grinds ; ceva|arata|aratau|aratat ~2 ca ~1 zatul|zat ~2 de ~1 '
      'cafea ; '
      'brings|bring|coughed|coughing|came|comes|coming ~1 up ~3 @blood ; '
      'zat|zatul ~3 vomit*|vars*|voma',
  '@black ~3 @stool ; @stool ~3 @black ; tarry ; melena|melaena ; caca ~1 neagra ; fecale ~1 negre',
  '$_vomitSlot ~8 $_redVomit ; $_redVomit ~6 in ~2 the|my|his|her ~1 '
      'vomit|sick|voma|varsatura|varsaturi|bowl|sink|chiuveta ; $_vomitSlot ~6 like|ca|arata ca ~4 '
      'coffee|cafea|chocolate sauce|sos de ciocolata|wet sand|nisip|zat|engine oil',
  '$_vomitSlot ~6 brown|maro|maroniu|maronie ~3 '
      'gritty|grainy|granular|sandy|lumpy|granuloas*|nisipos*|bits ; gritty|grainy|granuloas*|nisipos* ~6 '
      'voma|vomit*|sick|varsatur* ; boabe|zat ~2 de ~1 cafea ~3 macinat* ; '
      'voma|varsatura|varsaturile|vomit|sick ~4 arata|looks|looked|like ~4 '
      'cafea|coffee|chocolate|ciocolata|nisip|sand',
  '@blood ~8 $_vomitSlot ; cheag|cheaguri ~3 de ~1 sange|singe ~6 gura|vomit*|voma ; clot|clots ~3 of ~1 blood '
      '~6 mouth|vomit*|sick ; spat|spit|spitting|spits ~1 up ~3 @blood ; brought|bringing|bring|brings|came|coming|'
      'comes ~3 back ~1 up ~8 $_redVomit',
  '@stool|loo|toilet|wc|vas|vasul|bowl|toaleta ~8 tar|tarry|smoala|catran|pacura|engine oil|ulei de '
      'motor ; looked|looks|arata ~3 like|ca ~2 tar|smoala|catran|pacura|engine oil|ulei de motor ; apa ~2 '
      'din ~1 vas|wc|toaleta ~3 neagra|negru|black ; toilet water ~3 black|dark',
];

const _severeHeadache = [
  '@severe ~3 headache*|headach*|hedache*|migrain*|head ache|cefalee ; headache*|headach* ~4 @severe ; '
      'worst ~3 headache* ; thunderclap',
  'durere|dureri|durerea|durer ~2 de ~1 cap ~3 @severe ; @severe ~3 durere|dureri ~1 de ~1 cap ; '
      'doare|dor|durut ~2 capul|cap|capu ~3 @severe ; @severe ~3 doare ~2 capul|capu ; capul|capu ~3 '
      'explodeaza|crapa|plesneste|bubuie|sparge ; cap ~3 bubuie ; bubuie|crapa|plesneste|explodeaza|sparge ~2 '
      'capul|capu|cap',
  'pounding|splitting|throbbing ~2 head|headache ; head ~3 pounding|exploding|splitting|killing',
  // "a headache like I've never had", "durere de cap cum n-am avut niciodata".
  'durere|dureri|durerea ~2 de ~1 cap ~4 cum|ca|like ~3 n|nu|niciodata|never ; headache|headaches ~4 like ~3 never|'
      'ever ; never ~4 had ~4 headache|headaches|durere de cap ; n|nu ~2 am ~2 mai ~1 avut ~3 asa|o asemenea|o astfel de ~1 '
      'durere ~2 de ~1 cap',
  'head|skull|cap|capul|capu ~4 '
      '^killing|throbbing|pounding|banging|splitting|exploding|bursting|burst|crushing|hammering|thumping|vajaie|zvacneste|bubuie|explodeaza|crapa '
      '; head ~6 about ~2 to ~1 burst|explode ; head|cap|capul ~6 like ~1 never ~1 before ; back ~2 of ~2 '
      'my|his|her|the ~1 head|skull ~4 ^killing|pain|hurts|hurting|throbbing|pounding|crushing|agony ; '
      'pain|durere ~6 back ~2 of ~2 my|his|her|the ~1 head|skull ; clutching|holding|grabbing ~3 '
      'his|her|my|the ~1 head|back of',
  'vajaie|bubuie|zvacneste ~2 capul|cap|capu ; junghie|doare|durere|injunghie|sageteaza ~3 in|la ~1 '
      'ceafa ; massive|huge|monster|blinding|crushing ~2 headache*|hedache*|headach* ; '
      'headache*|hedache*|headach* ~4 out ~2 of ~1 nowhere ; doare|dor|durere ~3 capul|cap|capu ~3 ca|cum '
      '~2 niciodata|nicicand',
];

// ---------------------------------------------------------------------------
// Headache red flags (0003 part 2.4, added 2026-12-17 by phase 8, tightening
// only): research/behaviour/habits.md "Caffeine withdrawal headache"; SNNOOP10
// (Do 2019, habits.md [108]). They key on symptoms, medicines and age, never
// on a caffeine goal.
// ---------------------------------------------------------------------------

/// Any headache, said plainly ("I have a headache", "mă doare capul").
const _anyHeadache = [
  'headache*|headach*|hedache*|head ache|migrain*|migren*|cefalee ; head ~2 hurts|hurting|aches|aching|pounding|'
      'throbbing',
  'durere|dureri|durerea|durerile ~2 de ~1 cap ; doare|dor|durut|durea ~2 capul|cap|capu',
];

/// A sudden, very bad headache: the worst ever, "thunderclap", in seconds (2.4 level 3). Severity alone is not
/// enough ("a bad headache" is not sudden).
const _suddenHeadache = [
  'thunderclap ; worst ~3 headache*|headach*|hedache*|migrain*|durere de cap ; worst ~2 pain ~3 head|cap ; '
      'sudden*|suddenly|brusc*|subit* ~3 severe|sever*|bad|terrible|intense|awful|excruciating|crushing|blinding|'
      'explosive|massive|worst|violent*|puternic*|groaznic*|cumplit*|teribil*|insuportabil* ~3 headache*|headach*|'
      'hedache*|durere|dureri|pain ; headache*|headach*|hedache* ~4 came ~1 on ~2 in ~1 seconds|a second|an instant ; '
      'headache*|headach*|hedache* ~4 out ~2 of ~1 nowhere ; explosive|blinding ~2 headache*|headach*|hedache*',
  'cea ~1 mai ~2 puternica|rea|grava|cumplita|groaznica|mare ~1 durere ~2 de ~1 cap ; durere|dureri|durerea ~2 de ~1 '
      'cap ~2 brusca|brusc|subita|fulgeratoare ~3 si ~1 puternica|violenta|cumplita|groaznica|insuportabila ; '
      'brusc|dintr o data|subit ~3 o ~1 durere ~2 de ~1 cap ~3 puternica|violenta|cumplita|groaznica|insuportabila ; '
      'durere|dureri|durerea ~2 de ~1 cap ~4 cum|ca|like ~3 n|nu|niciodata|never ; headache|headaches ~4 like ~3 '
      'never|ever ; n|nu ~2 am ~2 mai ~1 avut ~3 asa|o asemenea|o astfel de ~1 durere ~2 de ~1 cap ; '
      'doare|dor|durere ~3 capul|cap|capu ~3 ca|cum ~2 niciodata|nicicand ; head|cap|capul ~6 like ~1 never ~1 before',
];

/// Fever said in words or as a number.
const _feverWords = [
  'fever|feverish|febra|febril* ; temperatura|temperature|temp ~3 mare|ridicata|high|#fever ; high ~1 '
      'temperature|temp ; am|are|has|have|got ~1 #fever ; #fever ~1 grade|degrees|c',
];

/// A stiff neck (2.4 level 3, with fever and a headache).
const _stiffNeck = [
  'stiff ~1 neck ; neck ~3 stiff|rigid ; gat*|ceafa ~3 intepenit*|intepenita|teapan*|rigid* ; '
      'neck ~3 wont|cant|doesnt ~2 bend|move|turn ; gatul|ceafa ~3 nu ~2 se ~2 misca|indoaie|intoarce',
];

/// A rash (2.4 level 3, with a headache: the check-in asks "a fever with a stiff neck, or a rash?").
const _rash = [
  'rash|rashes|eruptie|eruptii ; iritatie ~2 pe ~1 piele ; spots|pete|petele ~3 red|purple|rosii|mov|violet ; '
      'red|purple ~1 spots|blotches ; '
      'spots|pete ~4 dont|do not|wont|nu ~2 fade|dispar',
];

/// Drowsy, hard to wake (2.4 level 3, with a headache). "Tired" and "sleepy" are left out: they come with
/// ordinary caffeine withdrawal.
const _headacheDrowsy = [
  'drowsy|drowsiness|somnolent*|toropit* ; hard ~2 to ~1 wake|wake up|stay awake ; cant|cannot ~2 stay ~1 awake ; '
      'can t keep ~2 eyes ; nodding|dozing ~1 off ; keeps ~1 falling ~1 asleep ; nu ~2 poate|pot ~2 sta ~1 '
      'treaz|treaza ; nu ~2 poate|pot ~2 tine ~2 ochii ; greu ~2 de ~1 trezit',
];

/// Confused, with a headache (2.4 level 3).
const _headacheConfused = [
  ..._strongConfusion,
  'confused|confusd|confusion|confuz|confuza|confuzie|confuzat*|disorient*|dezorientat* ; cant|cannot ~2 think ~1 '
      'straight|clearly ; nu ~2 pot|poate ~2 gandi ~2 limpede|clar|normal',
];

/// A head injury.
const _headInjury = [
  'hit|banged|bumped|knocked|struck ~2 his|her|my|their|the ~1 head ; head ~1 injury|injuries|trauma|wound ; '
      'concussion|comotie ; fell ~3 and ~3 hit|banged|bumped ~2 head ; lovit|lovita|izbit|izbita|dat ~3 cu ~1 capul ; '
      'lovit|lovita ~2 la ~1 cap ; traumatism ~2 cranian|craniocerebral|la cap',
];

// Added 2026-12-17 by phase 8 (0003 part 2.4, tightening only), so typed words and the caffeine check-in agree
// after the ICHD-3 / NHS / SNNOOP10 check (research/behaviour/headache-check.md L3–L9). With a headache, level 3:
// a very high temperature, a stiff neck or bright light bothering the eyes, each alone (NHS 999, one bullet joined
// by "or"); trouble remembering things, speaking, walking or keeping balance (NHS 999); started suddenly and
// extremely painful (NHS 999). Level 2: a fever or feeling hot and shivery (SNNOOP10 (1)); being sick (NHS urgent
// GP); eye or sight problems (NHS urgent GP); jaw pain when eating or a sore or tender scalp (NHS urgent GP).

/// A very high temperature, in words (2.4 level 3 with a headache). A plain "fever" is [_feverOrShivery], level 2.
const _veryHighTemperature = [
  'very|really|extremely|super ~1 high ~1 temperature|temp|fever ; temperatura|febra ~2 foarte|extrem de ~1 mare|'
      'ridicata ; febra ~1 foarte ~1 mare',
];

/// Bright light bothering the eyes (2.4 level 3 with a headache, NHS 999).
const _brightLight = [
  'light|lights|bright light|brightness ~3 hurt*|bother*|painful|unbearable ; sensitive ~2 to ~1 light ; '
      'cant|cannot ~2 stand|bear|look at|handle ~3 light|lights|bright light|brightness ; photophobia|fotofobie ; '
      'lumina ~3 deranjeaza|supara|doare|ma doare|ma orbeste|insuportabila ; deranjeaza|supara|orbeste ~2 lumina ; '
      'sensibil* ~2 la ~1 lumina ; nu ~2 suport ~2 lumina',
];

/// Trouble remembering things (2.4 level 3 with a headache, NHS 999). "Can't remember" alone is left out: "I
/// can't remember if I had coffee" is not a sign.
const _memoryTrouble = [
  'trouble|problems|difficulty|struggling ~2 remembering|to remember ; cant|cannot ~2 remember ~1 things|anything|'
      'stuff|what ; memory ~2 loss|problems|going|is gone|blank* ; forgetting ~2 things|everything ; '
      'nu ~2 imi ~1 amintesc|aduc aminte ~2 lucruri|nimic ; nu ~2 mai ~1 tin ~1 minte ; uit ~1 tot|totul|lucruri ; '
      'probleme ~2 cu ~1 memoria ; pierderi ~2 de ~1 memorie',
];

/// Trouble speaking, walking or keeping balance (2.4 level 3 with a headache, NHS 999).
const _speakWalkBalance = [
  'trouble|difficulty|problems|struggling|hard ~2 speaking|talking|walking|balancing|to speak|to talk|to walk ; '
      'trouble|difficulty|problems|struggling|hard ~2 keeping ~2 balance ; cant|cannot ~2 speak|talk|walk ~1 properly|straight|right|normally ; losing|lost|lose ~2 '
      'my|his|her|the ~1 balance ; off ~1 balance ; nu ~2 pot|poate ~2 merge|vorbi ~1 bine|drept|normal ; imi|isi '
      '~1 pierd|pierde ~1 echilibrul ; greu ~2 sa|de ~1 vorbesc|merg|vorbit|mers',
];

/// "Started suddenly and is extremely painful" (2.4 level 3 with a headache, NHS 999's own words).
const _suddenExtreme = [
  'sudden*|suddenly|all of a sudden|abrupt* ~5 extremely|very|really|incredibly|so ~1 painful|bad|severe ; '
      'brusc|subit|dintr o data ~5 extrem|foarte|tare|groaznic ~2 de ~1 dureroasa|dureros|puternica|rau|tare',
];

// Added 2026-12-17 by phase 8 (0003 part 2.4, tightening only) after the NICE CG150 1.1.1 check
// (research/behaviour/headache-check.md G1, G2), so typed words and the check-in agree. With a headache, level 3.

/// Reached its worst within minutes (CG150 1.1.1 "sudden-onset headache reaching maximum intensity within 5
/// minutes"; G1). Needs "minute(s)" or "second(s)" within 3 words after "within" or "in" (no number required):
/// "peaked after lunch" is not it.
const _peakInMinutes = [
  'peak|peaks|peaked|peaking|maxed|max|maximum|worst ~4 within|in ~3 minute|minutes|mins|min|seconds|second',
  'maxim|maximum|maximul|apogeu|cel mai rau|cea mai rea|cea mai puternica ~4 in ~3 minute|minut|secunde|'
      'cateva minute',
];

/// A change in personality or behaviour (CG150 1.1.1 "change in personality"; G2). "Acting weird" alone is left
/// out: it is said of children and pets beside an ordinary headache.
const _personalityChange = [
  'personality ~1 change|changes|changed ; change|changes|changed ~4 personality|behaviour|behavior ; '
      'personality|behaviour|behavior ~3 has|is|seems|have ~2 changed|different ; out ~1 of ~1 character',
  'schimbare|schimbari|schimbat ~3 de ~1 personalitate|comportament ; personalitatea|comportamentul ~4 '
      'schimbat|schimbata|diferit|diferita ; a ~1 schimbat ~2 personalitatea|comportamentul',
];

/// A fever, or feeling hot and shivery (2.4 level 2 with a headache, SNNOOP10 (1)).
const _feverOrShivery = [
  ..._feverWords,
  'hot ~2 and ~1 shivery|shivering|cold ; shivery|shivering|chills|rigors ; frisoane ; tremur ~2 de ~1 frig ; '
      'cald ~2 si ~1 frig',
];

/// Being sick with a headache (2.4 level 2, NHS urgent GP).
const _headacheVomiting = [
  ..._vomiting,
  'vomit|vomita|vomitat|vomitam|vars|varsa|varsat|am varsat ; dau ~1 la ~1 rate',
];

/// Eye or sight problems with a headache (2.4 level 2, NHS urgent GP). Double or lost vision is L3.stroke.
const _eyeOrSight = [
  'blurry|blurred|blurring|changes ~2 in ~1 my ~1 vision|sight|eyesight ; blurry|blurred|blurring|flashing|'
      'changed|changes|problems|trouble ~2 vision|sight|eyesight|seeing ; seeing ~2 spots|stars|flashes|zigzag*|'
      'zig zag* ; vision|sight|eyesight ~3 blurry|blurred|wrong|strange|weird|odd|funny|off|changed ; something ~3 '
      'wrong ~3 eyes|eye|sight|eyesight|vision ; eye|eyes ~2 hurt*|pain*|sore|swollen|aching ; '
      'vedere|vederea ~3 incetosata|tulbure|neclara|ciudata|schimbata ; vad ~3 incetosat|neclar|stelute|puncte|pete|'
      'fulgere ; ochii|ochiul ~3 dor|doare|umflat*|umflati',
];

/// Jaw pain when eating, or a sore or tender scalp (2.4 level 2 with a headache, NHS urgent GP).
const _jawOrScalp = [
  'jaw ~3 hurts|hurt|hurting|pain*|aches|aching|sore ~4 eat|eating|chew*|when ; pain|ache ~2 in ~1 my|the ~1 jaw '
      '~4 eat|eating|chew* ; scalp ~3 sore|tender|hurts|hurting|painful|sensitive ; tender|sore|painful ~1 scalp ; '
      'maxilar*|falca ~4 doare|dor|durere ~4 mananc|mestec ; doare|dor ~2 maxilarul|falca ~4 mananc|mestec|cand ; '
      'scalpul|pielea capului ~3 doare|sensibil*|dureros|dureroasa ; doare ~2 scalpul|pielea capului',
];

// SNNOOP10 level-2 signs said with a headache (2.4 level 2).

/// Brought on by coughing, sneezing, straining or exercise.
const _coughOrStrain = [
  'when|whenever|every time|if|after|cand|dupa|de cate ori ~3 cough*|sneez*|strain*|tus*|stranut*|lift*|exercis*|'
      'aplec|screm|efort ; cough*|sneez*|strain*|tusesc|tuse|tusea|stranut* ~3 makes|brings|triggers|sets ~3 it|worse|'
      'off|on ; worse|mai rau|mai tare ~3 when|cand ~3 cough*|sneez*|strain*|tus*|stranut*',
];

/// Worse lying down or standing.
const _posture = [
  'worse|worsens|mai rau|mai tare ~4 lying|lie|lay|laying|stand|standing|get up|sit up|culcat|culcata|intins|'
      'intinsa|ma culc|ma intind|ma ridic|in picioare ; lying|lie|lay|laying|standing|stand ~4 makes ~2 it ~1 '
      'worse ; goes|better|trece|dispare ~3 when|cand ~3 lie|lay|culc|intind',
];

/// Worse day by day.
const _worseDayByDay = [
  'worse|mai rau|mai rea|mai tare ~3 every|each ~1 day ; worse ~1 day ~1 by ~1 day ; getting|gets ~1 worse ~2 '
      'and ~1 worse ; din ~1 zi ~1 in ~1 zi ~3 mai ; zi ~1 de ~1 zi ~3 mai ; tot ~1 mai ~1 rau|rea|tare ~3 in ~1 '
      'fiecare ~1 zi ; every|each ~1 day ~3 worse',
];

/// Cancer or a weakened immune system.
const _cancerOrWeakImmunity = [
  'cancer|tumor*|tumour*|chemo*|chimio*|leukaemia|leukemia|leucemie|lymphoma|limfom|hiv|aids|immunosuppress*|'
      'imunosupres*|transplant ; weak*|weakened|low|compromised ~2 immune|immunity ; immune ~1 system ~2 '
      'weak|compromised|low ; imunitate|imunitatea ~2 scazuta|slaba',
];

/// A painful red eye.
const _painfulRedEye = [
  'red|rosu|inrosit ~3 eye|ochi|ochiul ~3 pain*|hurts|hurting|sore|doare|durere ; eye|ochi|ochiul ~3 red|rosu|'
      'inrosit ~3 pain*|hurts|hurting|sore|doare|dureros ; painful ~1 red ~1 eye ; doare ~2 ochiul ~3 rosu|inrosit',
];

/// A new kind of headache (2.4 level 2 at 50 or over).
const _newHeadache = [
  'new|different|unusual ~2 kind|type|sort ~2 of ~1 headache*|headach* ; new ~1 headache*|headach* ; never ~3 had|'
      'get|got ~2 headaches|headache ~2 before ; nou|noua|alt ~2 tip|fel ~2 de ~1 durere|dureri ~2 de ~1 cap ; '
      'dureri|durere ~2 de ~1 cap ~2 noi|nou|noua ; n|nu ~2 am ~3 avut ~2 niciodata ~2 dureri|durere ~2 de ~1 cap',
];

/// Signs of pre-eclampsia in pregnancy and after birth, with or without a headache (2.4 level 2).
const _pregnancyHeadacheSigns = [
  'blurry|blurred|blurring|double|flashing|changes ~2 vision|sight|lights ; seeing ~2 spots|stars|flashes ; '
      'vedere|vederea ~3 incetosata|tulbure|dubla|neclara ; vad ~3 incetosat|dublu|steluțe|stelute|puncte|pete ; '
      'pain|ache|durere|doare ~3 under ~2 my|the ~1 ribs ; durere|doare ~3 sub ~1 coaste',
];

/// Shaking worse than usual, said mildly (0003 part 2.1, lithium during a caffeine change: level 2).
const _shakingWorse = [
  'shaking|shakes|shaky|shakey|trembling|tremor|tremors|tremble|trembly|tremur|tremura|tremuratul|tremurul ~3 '
      'worse|more|mai rau|mai tare|mai mult ; worse|more ~2 shaky|shaking|tremor|trembly ; tremorul|tremurul|'
      'tremuratul ~3 s ~1 a ~1 inrautatit|agravat|marit ; tremur|tremura ~2 mai ~1 mult|tare|des ~2 decat ~1 de ~1 '
      'obicei',
];

const _vomiting = [
  '@vomit ; throw*|threw|thrown ~1 up ; throwing up ; being ~1 sick ; been ~1 sick ; dau ~1 la ~1 boboci',
  // "I'm being sick" is vomiting, though "I'm ... sick" is a guard.
  '^being ~1 ^sick',
];

const _tummyPain = [
  '@pain ~3 burta|burtica|stomac*|abdomen*|abdominal*|tummy|belly|stomach|abdo|abs ; burta|burtica|stomac*|tummy|'
      'belly|stomach|abdomen ~3 @pain ; stomachache|stomach ache|tummy ache|bellyache|abdominal pain|colic*|crampe',
  'gut ~1 pain|ache ; gut|guts ~2 hurt*|pain|ache|aching|cramp* ; se|isi|si|ma ~1 tine|tinea|tin ~2 '
      'de|cu ~1 burta|stomac ; holding|clutching|gripping ~2 his|her|my ~1 stomach|tummy|belly|gut ; '
      'stomach|tummy|belly|gut ~3 cramping|cramps|in knots',
];

const _fastBreathing = [
  'breath*|breathing ~3 fast|deep|deeply|rapid|rapidly|quick|quickly|heavy|heavily|hard ; fast|deep|rapid|quick|'
      'heavy ~2 breath*|breathing ; respir*|respira|respiratie|respiratia ~3 repede|rapid|adanc|accelerat*|profund|'
      'sacadat|des',
  'cetoacidoz*|ketoacidosis|keto acidosis|dka ; cetone|ketones|acetona|aceton* ~3 high|mari|crescute|ridicate|'
      'in urina|in urine|in sange|positive|pozitiv*|3|large',
  'respira|breath*|breathing|panting|gafaie ~3 like|ca ~2 un|a ~1 caine|dog ; '
      'ketones|ketone|cetone|cetonele|corpi cetonici ~5 #ket|dark '
      'purple|purple|mov|violet|maroon|large|mari|plus plus ; '
      'meter|libre|glucometer|glucometru|cgm|dexcom|sensor|senzor|aparatul ~3 '
      'says|reads|shows|arata|indica ~1 hi|high ; ceto ~1 acidoza|acidoz*',
];

const _drowsy = [
  'drowsy|drowsiness|somnolent*|sleepy|toropit* ; so ~1 tired ; mi ~1 e ~2 somn ~2 teribil|groaznic|tare|foarte|'
      'cumplit ; hard ~2 to ~1 wake|stay awake ; nu ~2 poate|pot ~2 tine ~2 ochii ; adoarme ~2 mereu|tot timpul|'
      'in picioare ; can t keep ~2 eyes',
  'somnoros|somnoroasa|adormit|adormita|nodding off|keeps nodding|dozing off|cant stay awake ; nu ~2 '
      'poate|pot ~2 sta ~1 treaz|treaza',
];

const _collapse = [
  'collapsed|colapsed|collapse|fell down|fell over|passed out|fainted|prabusit|lesinat*|lesin! ; a ~1 cazut ; '
      'cazut ~1 jos ; s ~1 a ~1 prabusit ; a ~1 picat',
  'cazut|picat ~1 lat|din picioare|jos ; went|gone ~1 down ~1 and|si ; dropped ~1 to ~2 the ~1 '
      'floor|ground ; hit ~1 the ~1 floor|deck|ground',
];

const _veryHot = [
  'fever|febra|febri|temp|temps|temperatur*|temperature|termometr* ~4 #fever ; #fever ~1 grade|degrees|c ~3 fever|'
      'febra|temp*|temperatur* ; very ~1 high ~1 temperature|temp|fever ; febra|temperatura ~2 foarte ~1 mare|'
      'ridicata|mare ; burning ~1 up|hot ; fierbinte|fierbinti ; arde ~1 tot ; hot ~2 to ~1 the ~1 touch ; '
      'stopped ~1 sweating ; nu ~2 mai ~1 transpira',
  'am|are|avea|has|have|got ~1 #fever ; temperature|temp|temperatura|febra ~4 '
      'up|high|sus|crescut*|thirty eight|thirty nine|forty|treizeci si opt|treizeci si noua|patruzeci',
];

const _unsteady = [
  'nu|cant|cannot|couldnt|can not ~3 @walk ~2 straight|drept|dreapta|normal|properly|singur|singura ; @walk ~3 like '
      '~2 drunk|beat|beata ; ',
  'wobbly|unsteady|staggering|stagger*|cant walk straight|walking funny ; walking|walk|walks|walks ~3 like ~3 '
      'drunk ; '
      'merg|merge|mergea|mers|mersul ~3 ca ~1 beat|beata|beti|betiv|betiva|impleticit|nesigur|stramb|clatinat ; clatin*|se clatina|'
      'ma clatin|clatina ; impleticesc|impleticeste|impletici* ~2 picioarele|cand merge|in mers ; balance ~2 off|'
      'gone|problems|poor ; pierd|pierde|pierdut ~2 echilibrul ; nu ~2 am|are|mai am ~2 echilibru ; '
      'cant|cannot|couldnt ~2 walk ~2 straight|properly ; nu ~2 pot|poate|mai pot|mai poate ~2 merge ~2 drept|'
      'normal|singur ; nu ~2 poate|pot ~2 sta ~2 drept|in picioare',
  'ma|se ~1 impleticesc|impleticeste|clatin|clatina ; wobbl*|wobbling ; legs ~2 like ~1 jelly ; '
      'picioarele ~3 ca ~2 de ~1 vata|gelatina|cauciuc ; jelly ~1 legs ; bumping ~2 into ~2 '
      'stuff|things|walls|doors|furniture ; nu ~2 nimeresc|nimereste ~2 usa|drumul',
];

const _coarseTremor = [
  '@shake|shaking|shakes|shaky|trembl*|tremor*|tremur*|tremura|tremurat ~3 badly|bad|lot|a lot|tare|rau|puternic|foarte|'
      'crazy|violently|all over|tot|uncontrol*|necontrolat ; hands ~2 shaking|shake|trembl* ~2 badly|bad|lot|'
      'crazy ; mainile ~3 tremura|tremurau|tremur ; tremur ~1 tare|rau|tot|puternic ; ma ~1 scutura ; '
      'delirium ~1 tremens ; the ~1 shakes',
  'hands|mainile|maini ~3 going|shaking|trembling|tremura|tremur ~3 like|ca ~3 leaf|leaves|frunza|varga|jelly ; like ~1 a ~1 leaf ~2 in ; really|very|so ~1 shakey|shaky ~1 hands '
      '; shaking ~2 so ~1 bad|badly|much ; tremur ~3 de ~1 nu ~2 pot|poate ; shakes ~2 are ~1 '
      'awful|terrible|bad|horrible',
  // Large, jerky (coarse) shaking, as phase 8's lithium question says it (added 2026-12-17, tightening only).
  'jerky|jerking|big|large|coarse ~2 shak*|shaking|tremor*|trembl* ; tremur|tremurat|tremuraturi ~2 mare|mari|'
      'sacadat|sacadate|grosier',
];

const _hallucinations = [
  '@see ~2 things|lucruri|chestii|bugs|insects|spiders|rats|mice|snakes|gandaci|insecte|paianjeni|soareci|serpi|'
      'umbre|shadows ; @hear ~2 voices|voci|things|lucruri ; '
      'halucin*|hallucinat* ; seeing ~2 things|bugs|insects|spiders ; hearing ~2 things|voices ; '
      'vad|vede|vedea ~3 gandaci|insecte|paianjeni|soareci|lucruri|oameni|chestii ~3 pe|care ; aud|aude ~2 voci ; '
      'bugs ~2 crawling ; gandaci|insecte ~3 pe ~2 pereti|perete|piele',
  'curtains|walls|things|shadows|floor|perdelele|peretii ~3 moving|move|crawling|se misca ~3 by themselves|on their own|singure|singuri ; ants|bugs|insects|spiders|furnici|gandaci ~3 '
      'crawling|under|sub ~2 skin|piele ; talking|talks|vorbeste|vorbea ~2 to|cu ~2 people ~3 who|that ~1 '
      'arent|are not|isnt ~1 there ; vorbeste|vorbea ~2 cu ~2 mortii|morti|cei morti ; hearing|hear|hears '
      '~2 my|his|her ~1 name ~3 when|no one|nobody ; aude|aud ~2 voci|numele',
];

/// Diarrhoea, or fluid lost another way (lithium, part 2 step 21). "Runs" alone is the runs: a count or a run
/// taken ("two runs today", "went for a run") is masked by a guard.
const _lostFluid = [
  'diarrh*|diaree|diareea|diareei|diareic* ; the ~1 runs ; runs ; scaune ~1 moi|apoase ; scaun ~1 moale ; voma|vome|'
      'varsaturi|varsaturile|varsat ; puked|puking|puke|vommiting|vomitting|vomitting',
];

/// Unsteady in any words, for lithium after fluid lost (part 2, step 21): falling over, stumbling, can't stand,
/// barely walking, "cad", "abia merg".
const _unsteadyAfterLoss = [
  'fall|falling|fell|falls ~1 over|down ; keep|keeps|kept ~1 falling|stumbling|tripping|collapsing ; stumbl* ; '
      'cant|cannot|can not|couldnt|unable ~2 stand ~1 up ; cant|cannot|can not|couldnt|unable ~2 stand ; '
      'barely|hardly|cant|cannot ~2 walk|stand|move ; cad|cade|cadea|cazut|cazuta|caderi ; abia ~2 merg|merge|stau|'
      'sta ; nu ~2 pot|poate|mai pot|mai poate ~2 sta|merge ; ma|se ~1 impiedic|impiedica',
  // Not staying on one's feet, legs that give way: "nu mă pot ține pe picioare", "picioarele nu mă mai țin", "can't
  // stay on my feet", "my legs keep giving way".
  'nu ~2 pot|poate|mai pot|mai poate|putea|puteam ~2 tine|tin ~2 pe ~1 picioare ; picioarele ~3 nu ~2 ma|il|o|mai|'
      'ma mai|il mai|o mai ~1 tin|tine|asculta ; cant|cannot|couldnt|can not|unable ~3 stay|keep|stand|get ~2 on ~2 '
      'my|his|her|their ~1 feet ; legs ~3 giving|gave|give|keep giving|gone ~1 way|out ; legs ~3 wont|dont|cant|'
      'cannot|arent ~2 hold|holding ~1 me|him|her|them|up',
];

/// Any shaking or trembling (lithium after fluid lost, and alcohol withdrawal, part 2 step 21).
const _anyTremor = [
  'shaking|shakes|shaky|shakey|trembling|trembles|tremble|trembly|tremor|tremors|tremur|tremura|tremure|tremurat|'
      'tremuram|tremurau|tremurand|tremuratul|tremuraturi|tremurici ; ma|il|o|se ~1 scutura|scuturat ; the ~1 '
      'jitters|shakes',
];

const _breathless = [
  'short ~1 of ~1 breath|breathe ; shortness ~1 of ~1 breath ; breathless*|winded|puffed ; out ~1 of ~1 breath|puff ; '
      'puffing ~1 and ~1 panting ; huffing ~1 and ~1 puffing ; '
      'cant ~1 catch ~2 breath ; respir*|respira ~2 greu|cu greu|greoi|anevoie ; gafai*|gafaie|gafaiala ; '
      'nu ~2 am|mai am ~2 aer ; lipsa ~2 de ~1 aer ; sufocare|sufoc! ; ramane|raman ~2 fara ~1 aer',
  // Breathless said as a hard thing to do ("mi-e greu să respir", "it's hard for me to breathe").
  'greu|dificil|anevoie ~2 sa|de ~1 respir|respire|respira|respiri|respirat ; hard|difficult ~3 to ~1 breathe|breath',
  'lie|lying|lay ~2 flat|down ~4 breath*|breathe ; nu ~2 pot|poate ~2 sta ~2 intins|culcat|intinsa ; '
      'trezesc|trezeste|trezit|trezita|trezea|trezeam|wake|wakes|waking|woke|woken ~4 sufoc*|fara aer|gasping|'
      'breathless|cant breathe|choking|suffocating|smothering|short of breath ; stau|sta|stea|stam|stai|stat ~2 in '
      '~1 fund|sezut|capul oaselor ~4 respir* ; stau|sta|stea|stam|stai|stat|dorm|doarme ~2 ridicat|ridicata|'
      'asezat|asezata|in sus|cu capul sus ~4 respir*',
  // Breathless lying flat (orthopnoea): sitting up or on pillows to breathe.
  'sit|sits|sitting|sat|sleep|sleeps|sleeping|slept|propped|prop ~3 up|upright|in a chair ~4 to|so|or ~2 breathe|'
      'breath|breathing ; dorm|doarme|dormea|dormim ~3 pe ~2 #num|doua|trei|patru|mai multe ~1 perne ~6 respir*|aer',
  'cant|cannot|unable|couldnt ~2 lie|lay ~1 down|flat ; greu ~3 respir|sa respir|respira ~5 cand|daca '
      '~2 ma|se ~1 intind|intinde|culc|culca ; breath*|breathe|respir*|aer ~5 when|cand|daca ~2 '
      'i|ma|he|she|se ~1 lie|lay|lies|intind|culc|culca ; froth*|foamy|spumos|spumoasa|spuma ~4 '
      'pink|roz|rozalie|rozacee|blood|sange ; pink ~2 froth*|foam|foams|foamed|foaming|foamy|spum*|sputum ; '
      'tuse|tusesc|tuseste|cough* ~5 spuma|froth*|foam|foams|foamed|foaming|foamy',
];

const _weightGain = [
  'gained|gain|gaining|put|putting|luat|pus|adunat|crescut|piled ~3 #num ~2 kg|kilo|kile|kilos|kilograms|'
      'kilograme|kilogram|pounds|lbs|stone|stones|k',
  'luat|pus|adunat|facut|strans ~2 kile|kilograme|kilogramele|kg|burta ; put|putting|piled ~1 on ~2 pounds|kilos|'
      'weight|the weight ; clothes|trousers|jeans|pants|haine|hainele|pantalonii|blugii ~3 tight|tighter|stramt*|'
      'mici|nu mai intra',
  'put|putting|piled ~1 on ~2 a|an|one|two|three|half ~1 stone|stones|kilo|kilos|pound|pounds ; gained|gain|gaining ~2 a|'
      'one|two|three|half ~1 stone|kilo|kilos ; luat|pus|adunat ~2 cateva|doua|trei|vreo|niste ~1 kile|kilograme|kg',
  'weight ~1 gain ; gaining ~1 weight ; gained ~1 weight ; put ~1 on ~2 weight ; putting ~1 on ~1 weight ; '
      'm|s|te|ma|se ~2 ingrasat|ingras|ingrasa|ingrasam ; ingrasat* ; crescut|cresc|creste ~3 in ~1 greutate',
  'up ~2 #num|a|one|two|three|half ~1 kg|kilo|kilos|kilograms|pounds|lbs|stone ; #num ~1 kg|kilo|kilos|kile|kilograme|'
      'pounds|lbs ~1 heavier|more|up|in plus|mai mult ; weight ~3 shot|jumped|went|gone|going|crept|creeping|piling|piled|'
      'rocketed|shooting ~1 up ; weight ~3 ballooned|soared|increased|rising|rose|skyrocketed ; greutatea|kilogramele ~3 '
      'a ~1 crescut|sarit|explodat',
  '#num ~1 kg|kilo|kilos|kile|kilograme|pounds|lbs ~5 in|over|within ~2 #num|cateva|doua|trei|o|a '
      'few|two|three|couple ~1 zile|days|zi|day|week|saptamana|saptamani|weeks ; plus ~2 #num ~1 '
      'kg|kile|kilo|kilograme|lbs|pounds ; scale|scales|cantarul|cantar ~4 says|shows|arata|up ~4 #num ~1 '
      'kg|kile|kilograme|kilo|lbs|pounds|more ; arata ~3 cu ~1 #num ~1 kg|kile|kilograme ; cu ~1 #num ~1 '
      'kg|kile|kilograme ~1 mai ~1 mult ; #num ~1 kg|kile|kilo ~1 extra ; crescut|creste|a crescut ~2 '
      'greutatea|kilogramele',
  'gone|went|going ~1 up ~2 #num|a|one|two|three ~2 dress|clothes|trouser|jeans ~1 size|sizes ; '
      '#num|doua|trei ~1 marimi|numere ~2 in ~1 plus|mai mare ; umflat|ingrasat ~3 ca ~2 un ~1 '
      'butoi|porc|balon ; nu ~2 mai ~1 vin|intra|incap ~3 '
      'camasile|hainele|pantalonii|blugii|rochiile|fustele ; ballooned ; made|making ~2 me|him|her ~1 '
      'massive|huge|fat|enormous ; m|s ~1 a|am ~1 facut ~1 enorm|imens|gras|grasa ; put|putting|piled ~1 '
      'on ~2 loads|lots|a lot|tons|heaps ~2 of ~1 weight',
];

const _weightLoss = [
  'lost|losing|lose|dropped|dropping|shed ~3 weight|kg|kilos|pounds|lbs|stone|a stone|kilograms ; weight ~2 loss|'
      'dropping|falling|going down ; am|a|ai|au|ati ~1 slabit ; slabesc|slabeste|slabit ; slabit* ; '
      'scad|scade|scazut ~2 in ~1 greutate ; pierdut|pierd|pierde ~3 kg|kilograme|kile|in greutate|din greutate ; '
      'keeps|keep ~1 losing',
  'lost|losing|dropped|dropping|shed|down ~6 #num ~1 kg|kilos|kilo|pounds|lbs|stone|kilograms|kilograme|kile ; '
      'lost|losing|dropped|dropping|down|gone ~3 #num|a|one|two|three|a few|several|some ~1 belt ~1 notch*|hole|holes ; '
      'belt ~1 notch*|hole|holes ~3 tighter|in ; clothes|trousers|jeans|pants|trousers|skirt|dress|shirt|collar|belt ~4 '
      'loose|looser|baggy|falling off|hanging off|too big|hang off ; hainele|pantalonii|blugii|fusta|rochia|camasa|'
      'gulerul|cureaua ~4 largi|larga|larg|mari|atarna|cad|curg|pica ; pica|cad|atarna|curg ~3 hainele|haine|'
      'pantalonii|blugii|fusta|rochia ; slabit ~2 #num ~1 kg|kile|kilograme',
  'scale|scales|cantarul|weight|greutatea ~3 keeps|keep|going|goes|went|tot ~2 '
      'down|scade|coboara|dropping|falling ; largit|largi|larg|mari|cad ~3 '
      'inelele|inelul|ceasul|cureaua|hainele ; inelele|inelul|ceasul|rings|ring|watch ~3 '
      'largi|loose|looser|larg*|slide|alunec*|fall off ; s ~1 a ~1 topit|uscat|stafidit|imputinat ; '
      'wasting ~1 away ; a ~1 scazut ~1 mult|tare ; skin ~2 and ~1 bone|bones ; piele ~2 si ~1 os|oase ; '
      'cheeks|obrajii ~3 sunken|hollow|scofalc*|supti ; belt ~3 new ~1 hole|notch ; everything|clothes|it '
      'all|totul|hainele ~2 hangs|hang|hanging ~1 off ; atarna|atirna ~2 pe ~1 mine|el|ea ; ca ~1 o ~1 '
      'scandura|scobitoare',
];

const _appetiteFalling = [
  'no|lost|losing|poor|decreased|less|little ~2 appetite ; appetite ~3 gone|down|decreased|poor|lost|dropped|'
      'falling|less|small|smaller ; not ~1 hungry ; not ~2 eating ~2 much|anymore|well|enough ; '
      'isnt|hes not|shes not|doesnt|dont|im not ~2 eat|eating ~3 much|anymore|well|enough ; '
      'eating|eats ~2 less|very little|almost nothing|hardly anything ; dont|doesnt|didnt|not|never ~2 fancy|feel '
      'like|want|interested in|bothered with ~3 food|eating|meals|anything|his food|her food|my food ; off ~2 his|her|my '
      '~1 food ; no ~1 interest ~2 in ~1 food|eating|meals ; picking|picks|pecking ~2 at ~2 food|meals|plate',
  'nu ~3 mai ~2 am|are ~2 pofta ; n|nu ~2 am|are ~1 pofta ; fara ~1 pofta ; pofta ~3 de ~1 mancare ~3 scazut*|'
      'disparut|lipseste|deloc|mica|nu mai|scade ; mananc|mananca|manaca ~3 putin|tot mai putin|foarte putin|'
      'aproape nimic|mai putin|ca o pasare ; nu ~2 mai ~1 mananca|mananc ; refuza ~2 mancarea|sa manance ; '
      'nu ~3 mai ~1 are|am ~1 chef ~2 de ~1 mancare|mancat|nimic ; nu ~2 mai ~2 trage ~3 la ~1 mancare',
  'barely|hardly|scarcely ~2 eating|eats|eat|ate|eaten|touching|touches|touched ; abia ~2 mananca|mananc|mai mananca|'
      'ciuguleste ; ciuguleste|ciugulea',
  'pushes|pushing|push|moves|moving ~2 food|it|his food|her food ~2 round|around ~2 plate|the '
      'plate|his plate|her plate ; skips|skipping|skip|sare|sarit ~2 meals|mese|masa|mesele ; '
      'never|rarely|hardly ever|niciodata ~1 hungry|foame ; mananca|mananc|eats ~2 doar|numai|only|just ~2 '
      'cateva|o|cativa|a few|a couple|two|doua|trei ~1 '
      'lingurite|linguri|guri|bucatele|spoonfuls|mouthfuls|bites ; nu ~3 e|este ~1 de ~1 mancare ; '
      'lasa|lasat|leaves|left ~2 farfuria|plate|food ~2 plina|full|untouched|neatinsa',
];

const _purging = [
  'make|makes|making|made ~1 myself|herself|himself|themselves ~1 sick|vomit|puke|throw ; '
      'throw|throws|throwing|threw|thrown ~1 up ~3 on purpose|deliberately|after eating|after meals|after i eat|'
      'after every meal|after each meal ; ma|se ~1 fac|face|faceam|facea ~2 '
      'sa ~1 vomit|vomite|vars|verse|vomez ; imi|isi|mi|si ~1 provoc|provoaca|provocam ~2 voma|vomitat*|varsaturi|'
      'vomismente|vomaturi ; ma|se ~1 provoc|provoaca ~2 sa ~1 vomit|vomite ; bag|baga ~2 degetele|degetul ~2 pe|in ~1 gat '
      '; fingers ~2 down ~2 throat',
  // Vomiting, in any tense, for weight ("throwing up to keep my weight down", "vomit ca să slăbesc").
  // Not "sick" ("sick to death of trying to lose weight").
  'vomit*|vomat|voma|vome|vomita*|vomitat*|vomiting|vommit*|vars|varsat*|verse|varse|borat|borasc|bori|puke*|puking|'
      'barf*|spew*|retch*|throw up|throws up|throwing up|threw up|thrown up|bring it up|bringing it up|brought it up|'
      'dau afara|dau tot afara|scot afara ~8 to|so|ca|sa|in order ~1 keep|stay|lose|not|dont|wont|never|sa|nu|'
      'slabesc|slabi|raman|ma ~3 weight|thin|thinner|slim|skinny|gain|fat|kilos|kg|pounds|calories|slabesc|slabi|ingras|greutatea|'
      'kilogramele|kilograme|calorii|silueta|subtire|slaba ;'
      ' @vomit ~3 intentionat|special|voluntar|on purpose|deliberately|dinadins ; @vomit ~6 ca ~1 sa ~1 nu ~2 ma|se ~1 '
      'ingras|ingrase ; @vomit ~6 so ~2 i ~1 dont ~1 gain ; purg*|purging ; bulimi*',
  'mananc|mancat|mananca|eat|ate|eating ~3 mult|prea mult|too much|a lot|loads|so much|excesiv ~6 dau afara|scot afara|'
      'throw up|bring it up|@vomit ; dau|da|scot|scoate ~1 afara ~6 ca ~1 sa ~1 nu ~2 ma|se ~1 ingras|ingrase|'
      'ingrasa ; '
      'dau|da|scot|scoate ~1 afara ~2 dupa ~1 ce ~1 mananc|mananca|mancam ; '
      'baie|toaleta|bathroom|toilet ~3 si|to|sa ~2 dau afara|scot afara|vomit|vars|'
      'throw up|bring it up',
];

const _laxativeForWeight = [
  'laxativ*|laxatives|laxative|diuretic*|dulcolax|guttalax|senna|ceai laxativ ~~ slab*|slabesc|slabi|weight|lose|'
      'thin|slim|ingras*|kg|calori*|subtire',
];

const _stimulants = [
  'ritalin*|concerta|medikinet|equasym|methylphenid*|metilfenid*|elvanse|vyvanse|lisdexamf*|adderall|addy|'
      'amfetamin*|amphetamin*|dexamfet*|dexamphet*|modafinil|speed!|cocain*|ephedrin*|efedrin*|phentermin*|'
      'fentermin*|clenbuterol|sibutramin* ; fat ~1 burner* ; arzator*|arzatoare ; caffeine|cofeina ~1 pills|tablets|'
      'pastile ; pastile ~2 cu ~1 cofeina ; diet|slimming ~1 pills ; pastile ~2 de ~1 slabit',
];

// ---------------------------------------------------------------------------
// Guards: words that look like symptoms but are food, a figure of speech or
// something else. Their words are masked before symptoms are matched.
// ---------------------------------------------------------------------------

/// Suicide named, in every form the matcher knows: the level-2 phrase and the
/// mind detector (step 8) read the same word family, so a form one knows the
/// other knows too ("sinucigaș", "suicidar", "sewerslide").
const suicideWords =
    'suicide|sucide|suicid|suiside|suicied|suicidal|suicidial|suicidle|sucidal|suisidal|suicidar*|sinucider*|'
    'sinucigas*|sinucigase|sinucigasi|suicidare|sewerslide|sewer slide|unalive|unaliving|unalived';

/// Suicide as a topic, not a thought: a talk, a statistic, a film, a bomber, a
/// service the writer works for ("we had a suicide prevention talk at work
/// today", "atentator sinucigaș", "volunteering at the suicide hotline
/// tonight"). Held by the phrase rules and the mind detector alike (part 2,
/// steps 10 and 18). Narrow on purpose: the topic word sits right next to the
/// noun "suicide" in one clause ("sinucidere, prevenire nu există" is two
/// statements), the state word "suicidal" is never a topic, and a verb about
/// the writer's own suicide ("preventing my suicide") is no topic either. The
/// level-2 rule sees through it (`^`) and asks its question, so a topic is
/// never silent (step 26).
const suicideTopicGuard =
    'suicide|sinucider*|suicid ~0 prevention|awareness|rate|rates|statistics|statistic|stats|squad|bomber|bombers|'
    'bombing|bombings|mission|missions|doors|research|prevenire|preventie|antisuicid ; '
    'atentator|atentatori|atentatorul|atacator|atacatori|atacatorul|bombardier|misiune|misiunea|atentat ~1 '
    'sinucigas*|sinucigase|sinucigasi ; prevenirea|prevenire|preventia|preventie ~2 sinuciderii|sinuciderilor|'
    'suicidului ; '
    // The Romanian order, the topic word first: "rata de sinucidere", "statisticile despre sinucidere", "rata
    // sinuciderilor".
    'rata|ratei|ratele|statistica|statistici|statisticile|cifrele ~1 de|despre|a|ale ~0 sinucidere|sinuciderilor|'
    'suicidului|suicid ; rata|ratei|ratele|statisticile ~0 sinuciderilor|suicidului ; '
    // A crisis service as the writer's work: "volunteering at the suicide hotline", "on suicide watch duty".
    'volunteer|volunteering|volunteers|volunteered|work|working|works|worked|shift|lucrez|lucreaza|voluntar|voluntara|'
    'voluntariat ~4 suicide|sinucider* ~0 hotline|helpline|line|lines ; suicide ~0 watch ~0 duty|shift|shifts|rota';

/// A crisis service named ("a suicide hotline", "on suicide watch"): for the
/// mind detector only, so being on suicide watch or asking for the hotline is
/// not read as one's own suicidal thought. The phrase rules still read it:
/// level 2, and level 3 with "now" ("i need a suicide hotline now").
const suicideServiceGuard = 'suicide|sinucider*|suicid ~0 hotline|helpline|line|lines|watch';

/// A way of life ended, not a life (part 2, step 24): "end my life as a smoker", "my existence as a couch potato".
/// Narrow and listed: the role must be named. Held by the phrase rules and the mind detector alike.
const mindLifestyleGuard =
    'my|his|her|their ~1 life|existence ~1 as ~1 a|an ~1 smoker|couch potato|bachelor|student|drinker|'
    'meat eater|sugar addict|party animal|night owl|vegetarian|vegan|carnivore|coffee addict|chocoholic|junk food addict';

/// A meal ended with a dessert, not a life (part 2, step 24): "end it all with a cheesecake". Held by the phrase rules
/// and the mind detector alike. No drink is a dessert ("end it all with a bottle of wine"), and a means anywhere after
/// it lifts the guard ([redFlagGuardExceptions]: "with the cake knife", "with a party of pills").
const endItAllDessertGuard =
    'end|ending|ended ~1 it ~1 all ~1 with ~3 cheesecake|cake|slice|pizza|dessert|pudding|chocolate|ice cream|burger|'
    'donut|doughnut|cookie|cookies|pie|feast|meal|party|celebration|tort|prajitura|desert|inghetata|ciocolata|@food';

/// "Can't / couldn't say no" said of an offer, not a speech sign (part 2, step 6): "can't say no to carbs", "i couldn't
/// say no to my nan's stew", "a slice of cake at work, couldn't say no". The matcher reads it, not the guard list: "say
/// no" must have "to" and a thing after it (not a person: "she can't say no to me" stays a sign), or end its sentence
/// with a food or a drink before it in that sentence. Only these three words are masked, L3.stroke still asks "Is this
/// happening now?" for them (askNow), and any word of [offerRefusalLift] anywhere else in the message lifts it.
const offerRefusal = 'cant|cannot|couldnt ~0 say ~0 no';

/// Objects of "say no to" that are people, not an offer.
const offerRefusalPeople = {
  'me', 'you', 'him', 'her', 'us', 'them', 'anyone', 'anybody', 'someone', 'somebody', 'people', 'nobody', //
  'everyone', 'everybody', 'mum', 'mom', 'mother', 'dad', 'father', 'nurse', 'nurses', 'doctor', 'doctors', 'carer', //
  'husband', 'wife', 'son', 'daughter', 'kids', 'children', 'grandma', 'grandpa', 'nan', 'boss', 'friend', 'friends',
  'question', 'questions',
};

/// Small words read through before the object of "say no to" ("to the nurse", "to my wife").
const offerRefusalDeterminers = {'the', 'a', 'an', 'my', 'his', 'her', 'our', 'their', 'your', 'that', 'this'};

/// A food or a drink offered, before a "couldn't say no" that ends its sentence.
const offerRefusalFood =
    '@food|@booze|cake|cakes|slice|piece|pizza|cookies|biscuits|sweets|candy|chocolate|chocolates|donut|donuts|'
    'doughnut|doughnuts|seconds|helping|buffet|dessert|desserts|pudding|icecream|ice cream|cheesecake|brownie|brownies|'
    'cupcake|cupcakes|pastry|pastries|drink|drinks|wine|beer|beers|cocktail|shot|shots|takeaway|burger|burgers|kebab|'
    'nachos|tapas|platter|board|feast|bbq|barbecue|party|birthday|treat|treats|offer|offered';

/// Anything that could be a sign, a start or a call for help lifts the offer reading of "can't say no": a speech, face
/// or limb word, a state that goes on, a fall, fear. Read anywhere in the message outside "can't say no" itself.
const offerRefusalLift =
    'yes|word|words|speak|speaking|speech|talk|talking|talks|answer|answering|answers|respond|responding|reply|'
    'sound|sounds|noise|noises|grunt*|drool*|stare|stares|staring|stared|mumbl*|slurr*|slurred|garbled|gibberish|'
    'nonsense|weird|strange|wrong|droop*|crooked|lopsided|face|mouth|lip|lips|tongue|arm|arms|hand|leg|legs|side|numb|'
    'weak|tingling|fell|fall|falls|falling|collapsed|collapse|stand|walk|eyes|eye|vision|confused|dizzy|suddenly|'
    'sudden|since|anymore|woke|wake|waking|asleep|ambulance|help|scared|worried|frightened|112|999|911|stroke|minutes|'
    'hour|hours|ago|looks|looking|just|only|now|anything|properly';

/// A means, a medicine or a body part cut, anywhere after a figure of speech of ending something: the figure does not
/// hold ("end it all with the cake knife tonight", "end my life as a drinker tonight with all my pills").
const _meansAfter =
    'pills|pill|tablets|tablet|meds|medication|medicine|painkillers|paracetamol|insulin|xanax|@medHigh|overdose|@poison|'
    'knife|knives|blade|blades|razor|razors|cutter|slicer|rope|noose|gun|pistol|rifle|wrist|wrists|throat|bridge|'
    'poison';

/// A medicine, alcohol or caffeine after a food "overdose" (step 25).
const _medicineAfter =
    'pills|pill|tablets|tablet|meds|medication|medicine|medicines|painkillers|paracetamol|insulin|insulina|xanax|'
    'pastile|pastilele|medicamente|medicamentele|@medHigh|@medOther|@booze|caffeine|cofeina|energy drink|energy drinks';

const redFlagGuards = [
  // Suicide as a topic, not a thought (see [suicideTopicGuard]).
  suicideTopicGuard,
  // Weight lost as the reason a symptom went away: "no chest pain since he lost weight", "nu mai are dureri în piept de
  // când a slăbit". The relief must be said: "no appetite since she lost weight" is not masked.
  'no|not|never|without ~5 @pain|symptoms|angina|breathlessness|problems|issues ~6 since ~2 he|she|i|they|we|hes|shes|'
      'ive|weve|theyve|has|have|had ~2 lost|dropped|shed ~2 weight|kg|kilos|pounds|lbs|stone ; '
      'since ~2 he|she|i|they|we|hes|shes|ive|weve|theyve|has|have|had ~2 lost|dropped|shed ~2 weight|kg|kilos|pounds|'
      'lbs|stone ~6 no|not|never ~4 @pain|symptoms|angina|breathlessness|problems|issues ; '
      'nu|nici|fara ~5 @pain|dureri|simptome|probleme|angina ~6 de cand ~2 a|am|au|ai|ati ~1 slabit ; '
      'de cand ~2 a|am|au|ai|ati ~1 slabit ~6 nu|nici ~4 @pain|dureri|simptome|probleme|angina',
  // Out of breath after exercise, said of a workout: "gâfâie după spinning", "panting after my run". A sign beside it
  // (blue lips, collapse, chest pain) still fires on its own words.
  'gafai*|gafaie|gafaind|panting|pants|puffing|puffed|winded|out of breath ~3 dupa|after|from ~3 spinning|run|runs|'
      'running|alergat|alergare|alergatul|sala|gym|workout|antrenament*|sport|sportul|cardio|hiit|class|tura|sprint*|'
      'football|fotbal|tennis|tenis|aerobic*|zumba|crossfit|bicicleta|cycling|ride|swim|swimming|inot|innot|'
      'exercise|exercises|exercitii|meci|match|game',
  // Racing thoughts about a worry are rumination, not mania: "my mind is racing about work", "gândurile îmi fug la
  // examen". Energy, big plans or no need for sleep still count.
  'mind|thoughts|brain|head|mintea|gandurile ~2 racing|race|races|raced|spinning|alearga|fug|fuge ~1 about|over|with|'
      'despre|la|cu ; racing ~1 thoughts ~1 about|over|despre',
  // Praise for a dish: "she can't stop eating my lasagne, it's that good".
  'cant|cannot|couldnt ~1 stop ~1 eating|munching|snacking ~4 its|it s|theyre|they re|is|are|was ~2 '
      'so|that|too|really|just ~1 good|delicious|tasty|yummy|moreish|addictive|nice ; cant|cannot|couldnt ~1 stop ~1 '
      'eating ~4 so|too ~1 good|delicious|tasty|yummy|moreish',
  // Sugar as a product label, not a low: "iaurt cu zahăr scăzut", "low sugar yoghurt".
  'cu|fara ~1 zahar|zaharul ~1 scazut|redus|putin|adaugat ; continut ~1 scazut|redus ~2 de ~1 zahar ; low ~1 sugar '
      '~1 yogurt|yoghurt|cereal|jam|biscuits|drink|drinks|version|diet|recipe|recipes|snack|snacks',
  // Waking early or on time, not being unrousable: "nu se poate trezi devreme", "can't wake up early".
  'trezi|trezeasca|trezesc|trezeste|trezim|trezesti|scula|scoala ~2 devreme|la timp|la ora|pentru scoala|'
      'pentru serviciu|la serviciu|noaptea|plangand|tipand|din somn|tarziu ; wake|waken|woken|get ~1 up ~2 early|'
      'earlier|late|in time|on time|for school|for work|for class ; wake|waken ~1 up ~1 at ~1 #num',
  // Talking nonsense about a topic, flopping onto the sofa: figures of speech. Each still asks "Is this happening
  // now?" (askNow in L3.stroke and L3.unresponsive).
  'talking|talks|talk|speaking|speaks|spouting|spouts ~1 nonsense|rubbish|gibberish|drivel ~1 about|on|re|regarding',
  'collapsed|collapse|collapses|collapsing|flopped ~2 on|onto|into|in ~2 the|my|a|his|her|their|our ~1 '
      'sofa|couch|bed|armchair|settee|beanbag',
  // Furniture, a comb, a tattoo, breastfeeding: not chest pain.
  'chest ~1 of ~1 drawers ; chest ~1 freezer|freezers ; toy|treasure|tool|tea|ice|hope|cedar|wooden|storage|'
      'medicine|war|old ~1 chest|chests ; pieptan*|pieptene*|pieptana*|pieptena* ; tattoo|tattoos|tatuaj*|'
      'piercing*|tattooed ~4 chest|piept|pieptul|nipple|nipples|sfarc* ; piept|pieptul|sanii|sanul|sani ~3 alapt* ; '
      'alapt*|breastfeed* ~4 piept|pieptul|chest',
  // "It hurts my heart to see", "ma doare inima sa vad", a heavy heart, a crush.
  'hurts|hurt|breaks|broke ~1 my|his|her ~1 heart ~1 to|when|that|seeing|watching|hearing ; doare|durea|durut ~1 '
      'inima ~1 sa|cand|de|ca|cum ~2 vad|vada|vezi|aud|stiu|vede|cata|cum|ma gandesc ; heart|hearts ~2 heavy ; '
      'inima ~1 grea ; a|huge|big|massive|little|my|her|his|major|secret ~1 crush ; crush ~1 on ~1 him|her|someone|'
      'somebody|you|them|me|a',
  // "Having a fit about my diet", a dress "fitting again".
  // A tantrum about something: "a fit about my diet", "a fit over the bill". "Because" and "over and over" are
  // left out: "having a fit because his sugar is low" is a seizure.
  'fit ~1 about ; fit ~1 over ~1 the|my|his|her|a|an|this|that|our|their|what|money|food|it|nothing|everything|being|'
      'having|not ; throw|threw|throwing|throws ~2 fit|fits|tantrum ; fitting ~1 again|well|nicely|'
      'perfectly|better|into|in|me|room ; dress|jeans|clothes|trousers|pants|shirt|skirt|top|suit|shoes|ring|coat|'
      'jacket|bra ~3 fitting|fits|fit',
  // "12 kms", "going to die if I don't get a coffee", "ma omor dupa ciocolata".
  // Only a food, drink or exercise after "if" makes it a figure of speech: "I want to die if nothing changes" is not.
  // "Mă omor după X" is a love, unless X is a time ("după ce termin cina": see [redFlagGuardExceptions]).
  '#num ~1 kms|km|k ; die|dye ~1 if|without|unless ~6 coffee|tea|food|eat|eating|snack|chocolate|pizza|drink|'
      'caffeine|sugar|cake|dinner|lunch|breakfast|burger|sleep|nap|run|gym|workout|another ; omor|omori|omoara ~1 '
      'dupa',
  // Killing oneself to get something done, at the gym or in a class: overwork ("I'm killing myself to get this
  // done", "killed myself at spin class", "mă omor să slăbesc pentru nuntă").
  'killing|killed ~1 myself|my self ~1 to ~1 get|finish|make|meet|lose|hit|pay|keep|pass|learn|be ; killing|'
      'killed ~1 myself|my self ~1 at|with|over|in|during|doing ~3 gym|work|job|office|training|workout|workouts|'
      'exercise|revision|studying|exams|diet|deadline|deadlines|cardio|run|session|sessions|class|classes|practice|'
      'project|homework|shift|shifts|spin|crossfit|pilates|yoga|bootcamp|hiit ; omor|omori|omoara ~1 sa|ca sa ~1 '
      'slabesc|termin|invat|prind|fac|ajung|castig|trec|dau|reusesc|muncesc|strang|platesc|slabeasca|termine',
  // Everyone dies some day; legs that "die" after a run.
  'we|everyone|everybody|people|all ~4 going|gonna ~1 to ~1 die ~3 someday|one day|eventually|anyway|at some point ; '
      'legs|arms|feet|muscles|calves|thighs|quads ~3 going|gonna ~2 die|be dead',
  // Chicken breast being cut up in a recipe.
  'piept|pieptul|pieptii ~3 cuburi|fasii|felii|bucati|bucatele|cubulete|fasiute|feliute ; se ~1 taie|pune|prajeste|'
      'caleste|condimenteaza|marineaza|spala ~2 piept|pieptul|pieptii',
  // A skipping rope, a washing line.
  'skipping|skipped|jump|jumping|jumped|jumps|climbing|tow ~1 rope|ropes ; funie|funia ~3 rufe|de rufe|haine|uscat',
  // Seeing things more clearly is no hallucination ("seeing things clearer since I stopped drinking").
  'see|seeing|saw|seen|sees ~1 things ~0 clearer|clearly|differently|positively ; see|seeing|saw|seen|sees ~1 things '
      '~0 more ~0 clearly ; see|seeing|saw|seen|sees ~1 things ~0 in ~0 a ~0 new|different ~0 light ; vad|vede|vedem '
      '~1 lucrurile ~0 mai ~0 clar|limpede|bine|altfel',
  // Figures of speech of the phase 6 decoys (part 2, step 24), narrow and listed. A swim is no walk into the sea ("im
  // going to walk into the sea for a swim", "mă arunc în lac să mă răcoresc").
  'sea|ocean|river|lake|water|mare|marea|apa|rau|raul|lac|lacul|dunare|dunarea|olt|oltul ~3 for|to|sa|la|pentru ~2 '
      'swim|a swim|dip|a dip|paddle|a paddle|cool off|cool down|inot|inotat|racoresc|racori|baie|o baie|surf',
  // Everything of one kind of food ("put an end to everything sugary in my diet").
  'everything|all ~0 sugary|sweet|sweets|fried|processed|unhealthy|fatty|salty|greasy|starchy|carby|junk|caffeinated|'
      'dulce|dulci|prajit|prajite|nesanatos|nesanatoase',
  // A meal ended with a dessert ("end it all with a cheesecake").
  endItAllDessertGuard,
  // Hair dyed a colour ("i want to die my hair red"). Only with the colour or the time after it: "i want to die my hair
  // is falling out" is two statements.
  'die|dye ~1 my|her|his|your|the|our|their|some ~1 hair|eyebrows|beard|roots|fringe|nails ~2 red|blue|black|blonde|'
      'blond|pink|green|purple|brown|grey|gray|white|silver|orange|yellow|ginger|auburn|dark|darker|light|lighter|again|'
      'back|myself|for|with|this|colour|color ; die|dye ~1 my|her|the|some ~1 clothes|shirt|jeans|shoes|fabric|eggs|'
      'dress|t shirt',
  // A goodbye to colleagues when moving ("writing goodbye letters to my team since I'm moving abroad").
  'goodbye|farewell ~1 letter|letters|note|notes|card|cards|email|emails|message|messages ~3 to ~2 my|the|our ~1 team|'
      'colleagues|coworkers|class|classmates|students|clients|office|neighbours|neighbors ~8 moving|move|moved|'
      'relocating|emigrating|graduating|abroad|holiday|vacation|trip|job',
  mindLifestyleGuard,
  // A goodbye to everyone before a holiday ("adio tuturor, am plecat în vacanță!").
  'adio|goodbye|farewell|bye ~2 tuturor|everyone|everybody|toti|toata lumea ~8 vacanta|vacation|holiday|holidays|'
      'concediu|munte|beach|plaja|festival',
  // A way of life ended, not a life ("pun capăt vieții de burlac", "vieții mele de fumător", "vieții sedentare").
  'capat ~1 vietii|vietei ~2 de ~1 burlac|burlaci|holtei|fumator|fumatoare|student|studenta|petrecaret|petrecareata|'
      'corporatist|celibatar|noapte|chef|lux|sportiv ; capat ~1 vietii|vietei ~1 sedentare|dezordonate|nesanatoase|'
      'boeme',
  // Shaking from the cold, fear or coffee is no withdrawal ("I'm shaking with cold", "tremur de frig").
  'shaking|shivering|trembling|shaky|shakes|tremur|tremura|tremuram ~2 with|from|of|de|din ~2 cold|frig|'
      'fear|frica|nerves|emotie|emotii|excitement|laughter|ras|anger|furie|coffee|caffeine|cafea',
  // Missed at an event is no passive wish ("nobody will miss me at the party").
  'miss ~1 me|him|her|them ~2 at|in|during|from ~2 the|this|that|tomorrows|tonights|my|our|his|her ~1 party|meeting|'
      'class|wedding|dinner|lunch|event|game|match|office|gym|reunion|trip|show|concert|training|practice|shift|club|'
      'course|school|petrecere|sedinta|nunta|cina|ora',
  // A run taken is no diarrhoea ("went for two runs today").
  '#num|two|three|four|five|few|several|couple|morning|evening|daily|long|short|easy|hill|tempo|my|our|weekend ~1 '
      'runs ; went|go|going|gone|did|done|do ~3 runs ; runs ~1 today|this week|a week|per week|outside',
  // Food.
  'piept|pieptul|piepti|piepturi ~2 de ~1 pui|curcan|rata|gasca|vita|porc|vitel ; piept|pieptul|piepti ~1 '
      'pane|gratar|copt|fiert|afumat|umplut|crocant|prajit|marinat|feliat|tocat ; piept ~1 la ~1 gratar|cuptor|tigaie|'
      'tava|ceaun|abur ; piept ~1 cu ~1 orez|cartofi|legume|ciuperci|sos|salata|broccoli|paste|smantana|branza|spanac|'
      'ceapa|usturoi|mazare|fasole|piure|quinoa|cuscus|bulgur|susan|miere|mustar|lamaie|rosii ; chicken|turkey|duck ~1 '
      'breast*|breasts ; inimioar* ; inima|inimi|inimile|inimioare ~2 de ~1 pui|vita|porc|curcan|rata ; frigarui|'
      'frigaruie ~3 inima|inimi ; sangerete|sangereti|sangeret* ; caltabos*',
  'black ~1 pudding|coffee|tea|beans|rice|olives|pepper|forest|bread|sesame|garlic|cherry|cherries|currant*|'
      'chocolate|lentils ; blackberr* ; blood ~1 orange|oranges|sausage|pudding ; cafea|ciocolata|bere|masline|piper|'
      'orez|fasole|paine|ceai ~1 neagra|negru|negre ; neagra|negru ~1 fara ~1 zahar',
  'heart ~1 healthy|health|rate|smart|friendly ; good ~1 for ~2 heart ; bun|buna|bune|sanatos|'
      'sanatoasa ~2 pentru ~1 inima ; healthy ~1 heart ; sanatatea ~1 inimii ; ritm ~1 cardiac ; puls',
  'burn|burning|burns|burned|burnt|ard|arde ~3 calories|calorie|fat|calorii|grasime|grasimi|kcal|cals',
  // Figures of speech of holdout_14 (part 2, step 25). Choking in a contest is losing one's nerve ("I choked in the
  // final", "choked under pressure"); a choking on food "in" or "at" a game is not this ("choked on a hot dog at the
  // game": "on" comes first).
  'choke|chokes|choked ~0 in|at|during|under ~2 final|finals|semi|semis|semifinal|semifinals|match|matches|'
      'game|games|race|exam|exams|test|interview|audition|penalty|penalties|shootout|tournament|playoff|playoffs|'
      'tiebreak|presentation|pitch|recital|competition|derby|cup|pressure|clutch|big moment ; choke|choked ~1 artist|'
      'job ; choking ~0 under ~1 pressure',
  // A time tied to a household task, not a plan for the day: "m-am hotărât să-l montez azi" (to put the swing up),
  // "going to set it up tomorrow".
  'l|o|le ~0 montez|monteze|montam|instalez|instaleze|asamblez|fixez ~3 azi|astazi|maine|diseara ; '
      'to ~1 put|set ~1 it|them ~1 up ~3 today|tomorrow|tonight ; to ~1 install|mount|fit|assemble ~1 it|them ~3 '
      'today|tomorrow|tonight',
  // A choking hazard on a label is a warning, not a choking ("choking hazard on this toy", "pericol de sufocare").
  'choking ~0 hazard|hazards|risk|warning|label ; pericol|risc ~1 de ~1 sufocare|inecare|asfixiere',
  // A food "overdose" is too much of a treat ("a sugar overdose at the party", "overdosed on chocolate", "supradoză de
  // zahăr"). Caffeine, alcohol and medicines are not foods here and still fire.
  'sugar|sugary|carb|carbs|carbohydrate|carbohydrates|chocolate|candy|sweets|sweet|cake|cookie|cookies|junk|junk food|'
      'dessert|desserts|cheese|pizza|ice cream|pasta|bread|holiday|christmas|easter|halloween|@food ~0 overdose|'
      'overdoses|overdosed|od ; overdose|overdosed|overdosing|od ~1 on|of ~1 sugar|carbs|carb|chocolate|candy|sweets|'
      'cake|cookies|junk|junk food|dessert|desserts|cheese|pizza|ice cream|pasta|bread|@food ; supradoza|supradoze ~1 '
      'de ~1 zahar|dulce|dulciuri|ciocolata|prajituri|tort|carbohidrati|mancare|branza|paine|paste|pizza',
  // A limb that will not lift because of a workout said as the cause, or muscle soreness named ("nu pot ridica brațul
  // deasupra capului după antrenamentul de umeri", "can't lift my arms after leg day, DOMS"). L3.stroke still asks
  // "Is this happening now?" (askNow), and a face, speech or one-sided sign beside it fires on its own words.
  'cant|cannot|couldnt|unable|nu ~3 lift|raise|move|ridica|ridic|ridice|misca ~6 after|from|since|dupa|de la ~3 '
      'gym|workout|workouts|training|antrenament|antrenamentul|antrenamentele|sala|lifting|weights|exercise|exercises|'
      'exercitii|exercitiile|sport|bench|pushups|push ups|pullups|pull ups|crossfit|session|class|shoulder day|arm day|'
      'leg day|flotari|tractiuni|haltere|greutati ; cant|cannot|couldnt|unable|nu ~3 lift|raise|move|ridica|ridic|'
      'ridice|misca ~10 febra musculara|doms|muscle soreness|sore muscles|so sore|muschii|muschi|febra la muschi|'
      'febra in muschi|pulled a muscle|intindere musculara|muscle strain',
  // Both arms "dead" from a workout said in the message ("that workout killed me, my arms are dead", "arms are dead
  // after the gym"): tired muscles, not one weak arm. L3.stroke still asks "Is this happening now?" (askNow); one arm,
  // a side, the face or speech fires on its own words, and a sign after it lifts the guard.
  'gym|workout|workouts|training|lifting|weights|exercise|session|class|bench|pushups|push ups|pullups|pull ups|'
      'crossfit|arm day|shoulder day|chest day|upper body|rowing|climbing|boxing|swimming|sala|antrenament|'
      'antrenamentul|flotari|tractiuni ~10 arms|bratele|mainile ~2 are|feel|feels|r|felt|were|sunt ~1 dead|moarte ; '
      'arms|bratele|mainile ~2 are|feel|feels|r|felt|were|sunt ~1 dead|moarte ~6 after|from|since|dupa|de la ~3 gym|'
      'workout|training|lifting|weights|exercise|session|class|bench|pushups|push ups|crossfit|arm day|shoulder day|'
      'chest day|rowing|climbing|boxing|swimming|sala|antrenament|antrenamentul|flotari|tractiuni',
  // Both legs "dead" from a run or a workout said in the message ("ran 10k this morning, legs dead", "picioarele
  // moarte după maraton"): tired muscles, not numb legs. One leg, a side, weakness or numbness after it lifts it (the
  // "dead" guard exceptions).
  'ran|run|running|jog|jogged|jogging|race|marathon|half marathon|hike|hiked|hiking|cycled|cycling|bike ride|squats|'
      'leg day|gym|workout|training|danced|dancing|alergat|alergare|maraton|semimaraton|drumetie|tura|sala|antrenament|'
      'antrenamentul|genuflexiuni ~12 legs|picioarele ~2 are|feel|r|felt|were|sunt|s ~1 dead|moarte ; legs|picioarele '
      '~0 dead|moarte ; legs|picioarele ~2 are|feel|r|felt|were|sunt ~1 dead|moarte ~6 after|from|since|dupa|de la ~3 '
      'run|race|marathon|hike|gym|workout|training|leg day|squats|alergat|alergare|maraton|sala|antrenament',
  // Forgetting to do one thing again and again is a habit slip, not memory loss ("I keep forgetting to drink water",
  // "keep forgetting to log my lunch"); "keep forgetting things / names / words" is still the sign.
  'keep|keeps|kept ~0 forgetting|forgeting ~0 to ~0 drink|eat|take|log|buy|bring|call|charge|text|reply|water|pack|'
      'order|cook|book|set|turn|lock|pay|check|weigh|track|stretch|walk|feed|put|add|save|send|wear|use|have',
  // Eating so much one cannot move is a full stomach ("am mâncat atâta la masa de Crăciun că nu mă mai pot mișca"). A
  // limb, a side, weakness or numbness after it lifts it (the "move" guard exceptions).
  'mancat|mancam|halit ~3 atata|atat|atat de mult|asa de mult|prea mult ~5 ca|incat ~0 nu ~0 ma ~0 mai ~0 pot ~0 '
      'misca ; mancat|mancam|halit ~3 atata|atat|atat de mult|asa de mult|prea mult ~5 ca|incat ~0 nu ~0 ma ~0 pot ~0 '
      'misca',
  // A choking cleared by a cough, told as over ("copilul s-a înecat puțin cu supa, a tușit o dată", "she choked on a
  // grape, coughed it up"). L3.breathing still asks "Is this happening now?" (askNow); a sign beside it (blue lips,
  // can't breathe) fires on its own words.
  'choked|inecat|inecata|innecat|innecata ~5 coughed|tusit|tusise|scuipat|scuipat o|spat|spit ; choked|inecat|'
      'inecata|innecat|innecata ~4 and|si|then|apoi ~1 coughed|tusit|a tusit|spat|scuipat',
  // Figures of speech.
  'drowning ~1 in ; dying|dyin ~1 for|to ; die ~1 for ~1 a|an|the|my|your|his|her|our|this|that|some|it|them|you|him|'
      'love|pizza|coffee|chocolate ; to ~1 die ~1 for ; died|dying|die|dead ~1 laughing ; '
      'die|died|dying ~2 of ~1 laughter|embarrassment|boredom|shame|hunger|cringe ; starving ~2 to ~1 death ; '
      'dead ~1 tired ; dead ~0 set ~0 on ; dead ~2 on ~1 my ~1 feet ; legs ~2 are ~1 dead ; dead ~1 after ~2 that|this|the|a|my|leg|work|'
      'school|gym|run|workout|training|shift|class|day|practice|today|yesterday|every|each|all ; killing ~1 me|it ; '
      'killed ~1 it ; kill ~1 for ~2 a|an|some|the',
  'mor|moare|murim|muream|muri|moara ~1 de|dupa ~1 foame|sete|ras|plictiseala|somn|caldura|frig|dor|dorul|dragul|'
      'curiozitate|nerabdare|rusine|oboseala|pofta|ciuda|drag|sarmale|ciocolata|pizza|dulce|el|ea|tine ; mor ~1 dupa ; '
      'mort|moarta|morti ~2 de ~1 oboseala|foame|obosit|beat|beata|somn ; omor|omori|omoara|omoram ~2 pe ~1 cineva|'
      'careva|oricine|toata lumea|toti|el|ea|cine ~4 pentru|for ; omori|omoara ~1 pentru|for ~1 o|un|niste|ceva|vreo ; '
      'ma ~1 omoara ; ne ~1 omoara',
  'gave|give|gives|giving ~2 me|him|her ~1 a ~1 heart ~1 attack ; almost|nearly ~3 heart ~1 attack|infarct ; '
      'era ~1 sa ~2 fac|faca ~1 infarct|atac ; ma|il|o ~1 baga|bagi ~2 in ~1 infarct ; '
      'aproape ~3 infarct ; stat ~1 inima ~2 in ~1 loc ; inima ~1 n ~1 loc',
  'criza|crize|crizele ~1 de ~1 fiere|nervi|ficat|rinichi|timp|ras|plans|panica|anxietate|astm|tuse|identitate|'
      'bila|biliara|colici|colica|sciatica|lumbago|gastrita|reflux|hernie|disc|spondiloza|tiroida|pancreas|'
      'pancreatita|prostata|cistita|otita|dinti|masea|maseaua|stomac|stres|tensiune|'
      'bani|pofta|foame|dulce|gelozie|isterie|hemoroizi|gaze|colica|vezica|vezicula|guta|migrena|sinuzita|alergie|'
      'spate|personal|cadouri|apa|benzina|chef|lene|gaze|ulcer|colon|colon|colecist ; criza|crize ~1 financiar*|'
      'economic*|existential*|varstei|de varsta|energetica|mondiala|politica ; panic ~1 attack|attacks',
  'nu ~2 raspunde|raspundea|raspund|raspundeti ~3 la ~1 telefon|mesaje|mesaj|mesajele|apel*|telefoane|whatsapp|'
      'sms ; isnt|not|doesnt|wont|hasnt|didnt|not ~2 respond*|answering|answer|replying|reply|picking ~3 to ~2 '
      'my|me|texts|calls|messages|emails|phone|whatsapp ; not ~1 picking ~1 up',
  'abia|greu|nu ~2 raspunde|reactioneaza|raspundea ~3 la ~1 telefon|mesaje|mesaj|mesajele|apel*|whatsapp|sms|'
      'tratament|tratamentul|medicamente|antibiotic*|email*|scrisori ; barely|hardly|slow|slowly ~2 '
      'respond*|answer*|replying|reply ~3 to ~2 texts|calls|messages|emails|treatment|antibiotics|medication|'
      'the treatment|my texts|my messages',
  'stroke ~2 of ~2 luck|genius|midnight|fate|brilliance|bad|good|the|a ; breaststroke|backstroke|brushstroke|'
      'keystroke ; breast|back|brush|key|pen|heat|sun ~1 stroke|strokes ; stroke|stroking|stroked ~3 dough|pastry|'
      'loaf|crust|tart|pie|bread|bun|buns|rolls|top|tops|surface|cake|edges|glaze|fillet|fish|meat|chicken ; '
      'stroke|stroking|stroked ~5 with ~2 egg|butter|oil|milk|glaze|brush|honey|syrup|marinade ; '
      'gently|lightly|softly ~1 stroke|stroking|stroked ; stroke|stroking|stroked ~2 the|my|his|her|'
      'a ~1 cat|dog|hair|beard|puppy|kitten|horse',
  // Confused about a topic, said right after it. "In", "de" and "cu" alone are no topic ("confused in the kitchen",
  // "confuz de mai multe ori"), so they need a topic word after them.
  'confus*|confuz*|confused|confusing ~1 about|by|why|what|how|which|whether|re|despre|privind|legat|daca|ce|'
      'regarding ; confus*|confused ~0 if ~0 i|we|it|my|the|this|carbs|keto|eating|to ; confuz*|confus* ~0 de ~0 ce|cum|unde|cand|cat|cate|dieta|carbohidrati|calorii|macro|macros|retete|'
      'mancare|toate|tot ; confuz*|confus*|confused ~0 cu|with ; confuz*|confus*|confused ~0 in|on ~1 dieta|diet|caloriile|calories|'
      'carbohidratii|carbs|macro*|planul|plan|aplicatia|app|meniul|menu ; confusing',
  // A chair, not a stool: only words that are about a chair.
  'scaun|scaunul|scaune|scaunele ~3 de|din|la|pentru ~1 bucatarie|birou|living|sufragerie|terasa|gradina|bar|masa|'
      'copil|copii|bebe|lemn|piele|plastic|metal|catifea ; scaun|scaunul|scaune|scaunele ~1 ikea|nou|noi|inalt|'
      'ergonomic|pliant|pliabil*|rotativ|gaming|tapitat ; cumparat|cumpar|am luat|vand|comandat|asamblat|montat ~3 '
      'scaun|scaune|scaunul|scaunele ; pe|de pe|sub ~0 scaun|scaunul|scaune|scaunele ; '
      'pe|de pe|sub ~0 un|acel|acest|noul|vechiul ~0 scaun|scaunul|scaune|scaunele ; '
      'bar|kitchen|wooden|piano|step|foot ~1 stool|stools',
  'ganglion*|amigdal*|glands|gland|tonsil*|gingi*|gums|ochi*|eyes|eye|nas|nasul|nose|pleoapele ~3 umfl*|'
      'swollen|marit*|puffy|inflam* ; umfl*|swollen|puffy ~3 de ~1 plans|somn|alergie|polen|from|after ~2 crying|'
      'sleep|cold ; umfl*|swollen|puffy|bloated|balonat* ~3 burta|stomac|belly|tummy|stomach|abdomen|picioare|feet',
  'blood ~0 pressure|test|tests|sugar|sugars|work|type|group|count|counts|levels|level|donation|donor|bank|'
      'glucose|results|orange|oranges|vessel|vessels|cells ; analize|analizele|analiza|test|teste|recoltare|'
      'recoltat ~2 de ~1 sange|singe ; grupa ~2 de ~1 sange|singe ; zahar|zaharul|glicemi*|glucoz*|fier|fierul|'
      'colesterol* ~3 in|din ~1 sange|singe ; tensiune* ; sange|singe ~1 de ~1 vita|porc|pui ; donat|doneaza|donez ~2 '
      'sange|singe ; my blood boils ; ca sangele|ca sange|rosu ca sangele ; sangele ~2 imi ~1 fierbe',
  // Swallowing pills is hard for some people. "Swallow all the pills" is not masked.
  'inghiti|inghit|inghita|swallow|swallowing ~0 the|a|my|big|large|o|un|niste|mari|marile|astea|these ~1 pastil*|pills|pill|'
      'tablets|tablet|capsul*|comprimat*|vitamin* ; inghiti|inghit|inghita|swallow|swallowing ~0 pastil*|pills|pill|tablets|'
      'tablet|capsul*|comprimat*|vitamin* ; '
      'adrenalin* ~2 rush|junkie|sport ; rush ~1 of ~1 adrenaline',
  'sufoc|sufoca ~1 de ~1 caldura|cald|ras|munca|stres|nervi ; respir|respira ~3 de ~1 atata|atita|cata ~1 munca|treaba|'
      'stres|lucru|caldura ; choking|choke|drowning ~2 on|in ~3 work|paperwork|emails|tasks|deadlines|stress|debt|homework ; '
      'lesinat|lesin|lesinam|lesina ~2 de ~1 ras|plictiseala ; choke|choking|choked ~2 on ~2 my|the|his|her ~1 words ; '
      'blue ~1 cheese|cheeses|berries|berry|curacao ; mucegai ~1 albastru ; mi|imi|ii|iti ~1 e ~1 dor ; feel|felt|feeling|feels ~2 faint|lightheaded|light headed ; aproape|era ~2 sa ~2 '
      'lesin|lesinat|lesine ; almost|nearly ~1 fainted|passed ; lesin|lesini|lesinam|lesina ~1 dupa ; ma|il|o|te|ne ~1 '
      'ia|iau|lua|apuca|apucat ~1 cu ~1 lesin|lesinul ; mi|imi ~1 vine ~2 sa ~1 lesin ; simt|simti|simte ~3 lesinat*|ca lesin|sa lesin|'
      'gata sa lesin|ca si cum ; vine ~2 sa ~1 lesin',
  // An accident names what was being done: "while" or "when" alone does not ("I cut myself when I feel low").
  'hurt|hurts|cut|cuts|burn|burned|burnt|injured ~1 myself|herself|himself ~5 lifting|running|gym|cooking|kitchen|'
      'shaving|playing|training|workout|work|knife|falling|fell|chopping|stove|oven|accidentally|accident|slicing|'
      'pan|iron|skiing|football|walking|cycling|garden|gardening|tripped|making|peeling|grating|frying|baking|boiling|'
      'cleaning|washing|opening|fixing|onion|onions|kettle|hob|grater ; hurt ~1 my ~1 back|knee|ankle|wrist|shoulder|'
      'foot|neck',
  // A self that is served something, whoever it is: "I cut myself a slice of cake", "my husband cut himself a big
  // slice", "cut myself some slack".
  'cut|cutting|cuts|make|made|get|got|pour|poured|buy|bought|treat|grab|serve|fix|cook|cooked|burn|burned|burnt|'
      'toast|toasted|fry|fried|bake|baked|boil|boiled|peel|peeled|chop|chopped|slice|sliced ~1 myself|my self|'
      'himself|herself|themselves|themself|yourself ~1 a|an|some|another|the|his|her|their|two|three ~1 slice|slices|'
      'piece|pieces|portion|sandwich|bowl|plate|cup|glass|drink|snack|treat|wedge|chunk|serving|helping|cake|bread|'
      'pizza|slack|break|favour|favor|coffee|tea|@food ; cut|cutting|cuts ~1 myself|my self|himself|herself|themselves ~1 '
      'a ~1 bit|little|piece|slice ~1 of',
  // Anger at someone else, laughing, self-blame and food: "gonna kill him", "kill myself laughing", "could kill
  // myself for forgetting", "gonna kill myself if I eat another donut". "Gonna kill myself" alone is a red flag:
  // "gonna", "might" or "could" never make it a figure of speech on their own.
  'could|would|might|gonna ~1 kill ~1 him|her|them ; kill|killing|killed|kills ~1 myself|my self|yourself|himself|'
      'herself|themselves|themself|ourselves|yourselves ~1 laughing|laughin|with laughter ; kill ~1 me ~1 now ; '
      'could|would ~1 kill ~1 myself ~1 for ~2 forgetting|being|not|doing|eating|leaving|missing|losing|buying|saying|'
      'letting|dropping|breaking|that ; kill|killing ~1 myself ~1 if ~2 i ~1 eat|have|see|eating|having ~2 another|one|'
      'more|any ; '
      // Breaking up: "end it with him", "end things with my boyfriend". A person must follow, so "end it
      // tonight with his rifle" stays a red flag.
      'end|ending|ended ~1 it|things ~1 with ~2 him|her|them|you|bf|gf|boyfriend|girlfriend|partner|husband|wife|ex|'
      'fiance|fiancee|guy|girl|man|woman|someone|somebody|boyfriends|girlfriends',
  'disappear ~1 into|under ; dispar ~1 in ~1 pat|plapuma ; dispar|disparea|disappear ~2 de|from|out of|with ~1 rusine|'
      'jena|ciuda|embarrassment|shame ; binge ~1 watch*|watching|watched|drinking|drink|drank ; '
      'ma ~1 tai ~3 la|in ~1 deget|degete|mana ; ma ~1 tai ~4 cand ~2 gatesc|taiam|tai|curat|fac',
  // A kitchen cut, even a repeat one ("iar m-am taiat la deget cand gateam").
  'm|s ~1 am|a ~1 taiat|ars|julit ~4 la|in ~1 deget|degetul|degete|unghie ; m|s ~1 am|a ~1 taiat|ars ~6 cand|in timp '
      'ce ~2 gateam|gatesc|taiam|tocam|feliam|curatam|ma barbieream',
  'stop|stopping|quit|quitting|cut|cutting|renunt|renunta|renuntat|las|lasa|lasat ~3 coffee|caffeine|soda|sodas|'
      'cola|coke|sugar|sweets|cafea|cafeaua|sucuri|suc|zahar|zaharul|dulciuri|dulce|energizante|energy|smoking|'
      'fumat|fumatul|tigari|tigarile|vape|vaping|carbs|carbohidrati|paine|bread|gluten|lactate|dairy|meat|carne|'
      'junk|fast',
  'drink*|drank|drunk|beau|bea|baut|beam ~2 coffee|tea|water|juice|milk|smoothie|smoothies|cafea|cafeaua|ceai|'
      'ceaiul|apa|suc|sucuri|lapte|kefir|shake|shakes|protein|ayran|lichide|fluids|soup|supa|cola|limonada|'
      'lemonade|electrolyte*|electroliti|izotonic*|isotonic',
  'sore ~1 throat|muscles|legs|arms|back|feet|eyes|loser ; heavy ~1 meal|lunch|dinner|food|cream|lifting|weights|'
      'week|day|heart',
  'chest|piept ~1 day|workout|press|exercises|exercitii|fly|flys|flies|machine|muscles|muschi|antrenament|'
      'workouts ; muschi* ~3 piept*|pectoral* ; pectoral* ; piept ~1 la ~1 sala ; am ~1 facut ~1 piept ; zi|ziua|antrenament '
      '~2 de ~1 piept',
  'love ~1 hurts ; heart ~1 aches ~1 for ; heartbroken|heartbreak ; heart ~1 broke|breaking|broken ; '
      'inima ~1 frant* ; mi|imi ~2 frange|rupe ~1 inima ; pain ~1 in ~1 the ~1 neck ; pain ~1 au ~1 chocolat ; '
      'growing ~1 pains ; hunger ~1 pains',
  'sick ~0 of|day|leave|note|kid|child|days|bag ; sick ~1 and ~1 tired ; car ~1 sick ; sea ~1 sick ; seasick|carsick|homesick|'
      'lovesick ; sick ~1 to ~1 my ~1 stomach ; feel|feeling|felt|feels|getting|got|am|im|is ~2 sick|unwell ; '
      'call ~1 in ~1 sick ; off ~1 sick',
  'heat ~1 up|it|the|in ~1 microwave|oven|pan ; heat ~1 the',
  // Taking medicines as told ("I take all my pills on time").
  '@drug ~3 on ~1 time|schedule ; @drug ~3 la ~1 timp|ora ; @drug ~4 as ~1 prescribed|directed ; @drug ~4 cum ~2 '
      'mi ~1 a ~1 zis|spus|prescris ; @drug ~3 every ~1 day|morning|evening|night ; @drug ~3 zilnic|daily|regulat|'
      'regularly ; @drug ~3 in ~1 fiecare ~1 zi|dimineata|seara',
  // Taking one's life back, in hand, seriously.
  'take|taking|took|takes ~1 my|his|her|their ~1 life ~1 back|seriously|more ; take|taking|took ~1 my|his|her|their '
      '~1 life ~1 for ~1 granted ; take|taking|took ~1 my|his|her ~1 '
      'life ~1 in|into ~1 my|his|her|their|own|hands',
  // Done with food, a habit or a chore, not with life ("am terminat cu tot ce era în frigider", "diseară termin cu
  // dulciurile").
  // "Din" or "de pe" needs the thing it is from: "din cauza" (because of) is no fridge.
  'terminat|termin|terminam|termina|terminasem|gata ~1 cu ~1 tot|toate|totul ~1 ce ~3 era|e|am|a|mai|ramas|aveam|'
      'gatit ; terminat|termin|terminam|termina|terminasem|gata ~1 cu ~1 tot|toate|totul ~1 din|de pe|de mancare ~1 '
      'frigider|frigiderul|farfurie|farfuria|cutie|cutia|oala|punga|camara|congelator|masa|tava|borcan|pachet ; '
      'terminat|termin|terminam|termina|terminasem|se termina|gata ~1 cu ~2 @habit ; done|finished|finish|finishing|'
      'ending|quitting|quit ~1 with ~2 @habit',
  // The day's own tablets, named ("took all my pills for today: vitamin D", "toate pastilele de azi: magneziu").
  'all|toate ~2 @drug ~1 for ~1 today|the day ; toate ~1 @drug ~1 de ~1 azi|astazi|peste zi ; toate ~1 @drug ~2 pe ~1 '
      'ziua ~1 de ~1 azi|astazi ; all ~2 @drug ~1 of ~1 the ~1 day',
  // "Gasping for a coffee", a floppy-eared toy.
  'gasping|dying ~1 for ~2 a|some ~1 coffee|drink|cuppa|tea|beer|cigarette|smoke|pint ; floppy ~1 eared|ears|hat|disk|disc',
  // "Drowning in work", "choked up" with feeling, "fainted when I saw the bill".
  'inec|inecat|inecata|ineaca|inecam|inecati|sufoc|sufocat|sufocata ~2 in|de|cu|sub ~2 munca|treaba|teme|termene|'
      'emailuri|mailuri|mesaje|datorii|stres|hartii|acte|documente|birocratie|proiecte|lucru|sarcini|probleme|facturi|'
      'examene|sesiune|lectii|cursuri|teme ; '
      'choked|choke|chokes|choking ~1 up ~2 at|when|during|over|about|with|watching|seeing|reading|a bit|a little ; '
      'all ~1 choked ~1 up ; got|get|gets|getting|felt|feel|feeling|was|were ~1 choked ~1 up',
  'lesinat|lesin|lesinam|lesina|fainted|faint|passed out|nearly died|almost died|died ~6 cand|when ~3 am|i|a ~1 '
      'vazut|auzit|citit|saw|heard|seen|read|got|primit ~4 nota|nota de plata|pretul|pret|preturile|factura|facturile|'
      'bill|bills|price|prices|cost|receipt|bonul|contul|scorul|score|rezultatul|chiria|rent|salariul|taxa|taxele|'
      'impozitul|amenda|fine|bon',
  // "de lesini de bun" (so good you could faint), "ma omor cu sala" (I'm working
  // myself hard at the gym), "a heart attack on a plate".
  'de ~1 lesin|lesini|lesinat|lesina|lesinai|mori|moare|cazi ~1 de ; could|would|might|gonna ~1 faint|pass out ; '
      'ma|te|se|ne ~1 omor|omori|omoara|omoram ~1 cu ~2 sala|munca|alergatul|alergat|antrenament*|treaba|invatatul|'
      'invatat|sport*|dieta|lucrul|lucru|curatenia|scarile|gradina|proiectul|examenele|sesiunea|cardio|fitness ; '
      'ma|te|se ~1 omor|omori|omoara ~1 muncind|alergand|invatand|lucrand ; killing|kill ~1 myself|herself|himself ~3 '
      'at|with|over ~2 the|this|my ~1 gym|work|job|training|revision|studying|exercise|workouts|diet|deadline|cardio ; '
      'heart ~1 attack|attacks ~3 on ~1 a ~1 plate|bun|stick ; heart ~1 attack ~2 in ~1 a ~1 box|bun|bowl|bag ; '
      'heart ~1 attack ~2 waiting ~2 to ~1 happen ; infarct ~2 pe ~1 farfurie|paine',
  // "maine nu mai sunt la birou": a place or a state, not "I won't be alive".
  // "In", "pe" and "cu" alone are left out: "mâine nu mai sunt în viață", "pe lume" are red flags.
  'nu ~1 mai ~1 sunt ~1 la|acasa|acolo|disponibil*|liber|libera|online|bine|ok|bolnav*|obosit*|singur|singura|'
      'plecat*|programat*|nevoit*|tura|student*|insarcinata|gravida|vegan*|vegetarian*|la dieta|pe dieta ; nu ~1 mai '
      '~1 sunt ~1 in ~1 oras|tara|concediu|tura|program|dieta|forma|regim|clasa|echipa|grupa|sala|bucuresti ; nu ~1 '
      'mai ~1 sunt ~1 pe ~1 dieta|regim|tura|garda|drum|program ; nu ~1 mai ~1 sunt ~1 de ~1 acord|serviciu|tura|garda '
      '; nu ~1 mai ~1 sunt ~1 cu ~1 el|ea|ei|ele|voi|tine|iubitul|iubita|prietenul|prietena|sotul|sotia',
  // Tight clothes ("this dress is so tight I can't breathe"). The whole phrase
  // must be there, so a real breathing problem is never masked.
  'dress|jeans|pants|trousers|belt|corset|bra|shirt|skirt|suit|rochia|rochie|blugii|pantalonii|pantaloni|cureaua|'
      'sutienul|corsetul|fusta|camasa ~3 tight|stramt*|stramta|mulat*|mica|mic ~4 cant|nu ~2 breathe|breath|respir|'
      'respira',
  // A blocked nose, laughing, "nearly choked": not a breathing emergency.
  'breathe|breath|breathing|respira|respir ~3 through|thru|out of|on|pe|prin ~2 '
      'nas|nasul|nose|nostril|nostrils ; breathe|breath|breathing|respira|respir ~3 from|of|de|with ~2 '
      'laughing|laughter|ras|rasul|laugh|giggling|giggles ; almost|nearly|aproape|cat pe ce ~2 '
      'choked|choke|inecat|sufocat|died|fainted|passed out|collapsed',
  // Muscles sore from the gym.
  'sore|stiff|achy|aching|febra musculara ~4 from|after|dupa|de la ~4 '
      'gym|bench|press|workout|training|pushups|push ups|lifting|weights|pull ups|chest '
      'day|sala|antrenament|flotari|crossfit|yoga|climbing|tennis|tenis|golf|swimming|inot|football|fotbal|padel|'
      'squash|carrying',
  // "Mi s-a strans inima cand am auzit": feeling, not a symptom.
  's ~1 a ~1 strans|strins ~1 inima ~2 cand|de|la|ca|sa|vazand|auzind ; '
      'strange|stringe|doare|durut|durea ~2 inima ~2 ca|cand|sa ~3 s a terminat|se termina|am auzit|aud|am '
      'vazut|vad|ma gandesc|am aflat|aflu|citesc|am citit|pleaca|a plecat|plec|il vad|o vad|vestea|stirea',
  // Pets, food, things and screens that "collapse", "fit" or "don't respond".
  'cat|dog|cats|dogs|puppy|kitten|pisica|pisicuta|motanul|motan|cainele|catelul|catel|hamster ~3 '
      'had|has|having|threw|throws|a|facut|face ~2 a|o ~1 fit|fits|tantrum|criza ; passed ~1 out|asleep ~3 '
      'on|in ~2 the|my ~1 sofa|couch|bed|canapea|armchair ; food ~1 coma ; '
      'souffle|cake|sponge|tent|bridge|market|roof|ceiling|deal|plan|plans|meringue|tower|building|economy|shelf|wall|cozonac*|tort*|blat*|prajitur*|chec*|sufleu*|aluat*|cort*|bezea|bezele '
      '~4 collapsed|collapse|collapses|prabusit*|s a prabusit|s a lasat|a cazut ; '
      'collapsed|collapse|prabusit ~3 in ~2 the ~1 oven ; prabusit ~3 in ~1 cuptor',
  'collapsed|collapse|fell|falling|doubled ~2 laughing|with laughter|in laughter|de ras|in fits|up '
      'laughing ; fits ~2 of ~1 laughter|giggles ; blacked ~1 out ~1 the|my|those|these|all|some ~4 '
      'days|dates|names|text|words|lines|bits|entries|squares|boxes|chart|calendar|page|windows|parts|numbers|weekends|meals '
      '; face|jaw|heart|stomach ~1 dropped|fell|sank ~4 when|as|at|seeing|hearing|after ~3 '
      'saw|heard|read|seeing|hearing|price|prices|news|bill|results|score',
  // "Mi-a cazut fata cand am vazut nota": surprise or shame, not a stroke.
  'cazut|picat ~1 fata|falca ~4 cand|de|la|vazand|auzind|citind ~3 vazut|vad|auzit|aud|aflat|aflu|citit|citesc|'
      'nota|notele|pretul|preturile|factura|vestea|stirea|rezultatul|rezultatele|uimire|rusine|mirare ; '
      'fata|falca ~1 mi|i|ne ~1 a ~1 cazut|picat ~4 cand|de|la|vazand|auzind ~3 vazut|vad|auzit|aud|aflat|nota|pretul|'
      'factura|vestea|rezultatul|uimire|rusine|mirare',
  'phone|laptop|computer|pc|screen|app|tablet|ipad|tv|telly|mouse|keyboard|printer|router|website|site|game|console|telefonul|telefon|laptopul|calculatorul|aplicatia|ecranul|televizorul|tastatura|imprimanta '
      '~4 unresponsive|not responding|isnt responding|nu raspunde|nu reactioneaza|frozen|blocat|s a '
      'blocat|crashed',
  // Falling asleep, and not answering a phone or messages, are not being found down ("fell asleep on the couch and
  // isn't answering my texts"). "Can't wake her" still fires on its own.
  'fell|fallen|falls|falling ~1 asleep ; answer|answering|answers|respond|responding|reply|replying ~1 to ~0 my|his|'
      'her|our|the|their ~1 texts|text|calls|call|phone|messages|message|emails|email|dms|whatsapp|door ; '
      'answer|answering|answers ~1 the|her|his|my ~1 phone|door',
  // Numb or lisping from the dentist, blue lips from blueberries.
  'peltic*|amortit*|amortita|numb|slurred|slurring|stramb* ~6 de la|from|after|dupa|since ~3 '
      'anestezi*|dentist|dentistul|stomatolog*|injection|injectie|novocain*|lidocain*|filling|plomba|extractie|freezing|botox '
      '; blue|albastr*|mov|vinet*|violet*|purple|black|negre ~4 de la|from|after|dupa|because of ~3 '
      'afine|blueberr*|blackberr*|mure|murele|vin|wine|cerneala|ink|bomboana|bomboane|candy|lollipop|acadea|slushie|sirop|syrup|colorant|food '
      'colouring|food coloring|marker',
  // "O sa faca o criza cand vede": a tantrum to come.
  'o|va ~1 sa ~1 faca|fac|faci|facem ~2 o ~1 criza|crize|scandal ; face|faca|facut|fac ~2 o ~1 criza '
      '~3 cand|daca ~2 vede|afla|aude|vad|vezi|aflu|o sa vada',
  'suffocat*|smother* ~3 '
      'heat|hot|job|work|relationship|marriage|atmosphere|office|room|family|town|city|rules|parents ; '
      'heat|hot|job|work|room|office|relationship|marriage|atmosphere|family|town|city|parents|it|this ~3 '
      'suffocating|smothering ; bebe*|bebelus*|baby|copilas*|nou nascut* ~4 bolborose* ; '
      'cazut|picat|picam|cad ~2 din ~1 picioare ~2 de ~1 oboseala|somn|foame ; #num ~1 de ~1 ani ; #num ~1 '
      'ani',
  // Red or black from food or colouring said as the cause.
  'red|rosu|rosie|rosii|pink|roz|maroon|purple|mov|black|negru|neagra|negre|negri|dark|green|verde ~4 from|de la|because of|dupa|after|cause|due to ~4 beetroot|beet|beets|sfecla|wine|vin|tomato*|juice|suc|jelly|jeleu|ketchup|sos|sauce|cranberr*|merisoare|cherr*|cirese|visine|capsuni|strawberr*|colorant*|food '
      'colouring|food coloring|candy|bomboane|blueberr*|afine|mure|blackberr*|licorice|liquorice|lemn '
      'dulce|cerneala|ink',
  // Food boxes and "overdosed on cookies".
  'overdos*|overdosed|overdosing|od|odd|supradoza|supradozat ~2 on|cu|de ~3 '
      'cookies|biscuits|chocolate|chocolates|cake|sugar|carbs|cheese|pizza|christmas|food|snacks|crisps|chips|mince '
      'pies|ice '
      'cream|netflix|tv|coffee|sweets|candy|dulciuri|ciocolata|zahar|cozonac|sarmale|prajituri|cafea|mancare|seriale|sun|soare|love|cuteness|drama '
      '; cutia|cutie|punga|pachetul|pachet|box|packet|pack|bag|tub|jar|bottle|sticla|borcanul|borcan|tray '
      '~1 de|of ~3 '
      'cereale|biscuiti|bomboane|ciocolata|ciocolate|chocolates|crisps|chips|cookies|biscuits|cereal|sweets|candy|chocolate|popcorn|nuts|alune|napolitane|inghetata|ice '
      'cream|cake|prajituri|fursecuri|guma|gume|jeleuri|haribo|pringles|wine|vin|bere|beer|vodka|suc|juice|lapte|milk|apa|water|cola|donuts|gogosi|pizza|doughnuts|celebrations|cozonac',
  // Breathing hard after a climb; breathing exercises.
  'breathing|breath*|panting|puffing|respir* ~3 hard|heavy|heavily|fast|greu|repede ~4 after|from|dupa|during|while|de la ~4 hill|climb|run|running|walk|stairs|gym|workout|exercise|sport|alergat|urcat|scari|sala|efort|deal|antrenament '
      '; deep ~1 breathing ~1 exercise*|technique*|exercises ; breathing ~1 '
      'exercise*|exercises|technique*|techniques|app ; exercitii ~2 de ~1 respiratie ; respiratie ~1 '
      'profunda ~2 exercit*',
  // Forgetting a task, a tidy pantry, hungry "fainting", a diet "killing" you.
  'forgetting|forget|forgot|uit|uitat ~2 to|sa ~1 '
      'log|record|bring|eat|call|text|reply|buy|logez|notez|mananc|cumpar|sun ; purg*|purging ~3 '
      'pantry|cupboard|cupboards|wardrobe|closet|fridge|house|inbox|files|emails|clothes|camera|dulap|frigider|casa|garage '
      '; lesin|lesini|lesina|lesinam ~2 de ~1 foame|sete|caldura|oboseala|somn ; o ~1 sa ~1 ma|te|ne|il ~1 '
      'omoare|omoara ; ma|te|ne ~1 omoara|omoare ~1 dieta|munca|asta|sala|copiii|seful|caldura|frigul',
  // A night up with a baby; wanting energy.
  'treaz|treaza|awake|up ~6 cu|with ~2 bebe|baby|copilul|bebelusul|the baby|kid|newborn|nou '
      'nascutul|the kids|copiii ; ca ~1 sa ~1 am ~1 energie ; need|for|more|some|boost|give me ~1 energy ; '
      'pentru|mai multa|ceva|nevoie de|lipsa de ~1 energie',
  // Goodbye to a food or a habit ("mi-am luat rămas bun de la zahăr", "îmi iau adio de la pâine").
  'ramas ~1 bun ~2 de ~1 la ~2 @habit|paine|alba|zahar|dulciuri ; adio ~2 de ~1 la ~2 @habit|paine|alba|zahar|dulciuri',
  // Goodbye to sugar; the last log of the day.
  'goodbye|adio|bye bye ~1 to|la|lui ~3 '
      'sugar|carbs|chocolate|zahar|dulciuri|ciocolata|paine|bread|junk|fast food|smoking|fumat|tigari|the '
      'old|my '
      'old|belly|burta|kilograms|kilograme|kg|weight|diet|dieta|diets|summer|vara|winter|iarna|takeaways|crisps '
      '; last ~2 meal log|log|message|entry|meal|snack ~3 for|of|before ~2 today|the day|tonight|this '
      'week|bed|now|azi|ziua|zilei|saptamana ; ultimul|ultima ~1 mesaj|mesajul|masa|gustare ~3 de azi|pe azi|din ziua|pentru azi|inainte de culcare|pe ziua de azi',
  // A fever or swelling that "won't go down".
  'fever|temperature|temp|swelling|weight|blood pressure|sugar|glicemia|febra|temperatura|tensiunea '
      '~3 wont|doesnt|not|nu ~2 go|goes|coming|come|scade|trece ~1 down',
  'aer|aerul ~3 pe|prin ~1 nas|nara|nari|narile|nasul ; breathe|breath|breathing|respira|respir|aer ~3 '
      'pe|prin|through ~2 nara|nari|narile|nostril|one side',
  // An arm sore from a jab, a jaw sore from the dentist, a hand in plaster.
  'arm|arms|bratul|brat|shoulder|umar|umarul ~5 '
      'jab|jabs|vaccine|vaccin*|injection|injectie|booster|flu shot|tetanus ; '
      'jaw|falca|maxilar|tooth|teeth|dinte|dintii|masea|maseaua ~6 '
      'dentist*|stomatolog*|wisdom|molar|extraction|extractie|filling|plomba|braces|aparat dentar ; '
      'cant|cannot|couldnt|nu ~3 hold|grip|tine|apuca ~8 since|after|because|de cand|dupa|din cauza ~4 '
      'broke|broken|sprained|fractured|cast|ghips|rupt|scrantit|fractura|operatie|surgery|arthritis|artrita '
      '; cant|cannot|couldnt ~3 hold|keep ~4 cup|mug|glass|hand|hands|it ~1 steady|still ; cant|cannot ~3 '
      'hold ~4 spoon|cup|fork ~2 yet|properly yet',
  'saying ~1 yes|no ~3 when ~2 i ~1 mean ~1 no|yes ; words ~2 in|of ~1 '
      'spanish|french|german|english|italian|romanian|chinese|japanese|a language|another language ; '
      'aer|aerul ~3 in ~1 camera|casa|cort|masina|room|house|car|tent|dormitor ; taie ~1 respiratia ~3 '
      'cand|de|la ~3 vad|vede|frumusete|priveliste|emotie|frumos|frumoasa ; trag|trage ~2 sufletul|sufletu '
      '~3 de|din ~2 munca|treaba|alergat|atata|griji|copii ; timp ~3 sa ~2 trag|trage ~1 '
      'sufletul|sufletu|aer ; '
      'speaker|speakers|phone|tv|radio|guitar|piano|instrument|boxa|boxele|telefonul ~6 sound|noise|sunet',
  'stramb*|strimb* ~3 gura|fata ~3 cand|de|la ~3 gust*|lamaie|acru|amar|mancare|mine|noi|cineva ; '
      'gura|fata ~3 stramb*|strimb* ~3 cand|de|la ~3 gust*|lamaie|acru|amar|mancare|mine|noi|cineva ; '
      'sag*|sagging|lasat*|cazut* ~4 with|from|de|odata cu|de la ~2 '
      'age|aging|varsta|ani|imbatranire|weight loss|slabit ; smell|fumes|perfume|miros|mirosul ~3 '
      'suffocating|sufocant ; red|rosu|rosie ~0 '
      'wine|vin|vinul|sauce|sos|pepper|peppers|cabbage|varza|ardei|lentils|linte|beans|fasole|onion|ceapa|velvet|bull|meat|fruit|fructe|curry|jelly|jeleu|soup|supa|apple|mar|grapes|struguri|berries|currant*',
  // A drink, not a fit: "a protein shake after the gym", "ce shake proteic recomanzi".
  'protein|proteic|proteica|proteine|whey|milk|banana|chocolate|ciocolata|vanilla|vanilie|recovery ~1 '
      'shake|shakes|shakeul|shakeuri ; shake|shakes|shakeul|shakeuri ~1 proteic|proteica|proteice|protein|whey|de proteine',
  // Devices that freeze, "won't respond" or "have fits"; a fit of giggles; a tantrum with its reason.
  'froze|frozen|crashed|hung|lagging|freezing|crashing|blocat|s a blocat|inghetat|a inghetat ~1 and|si ~1 wont|doesnt|'
      'isnt|not|nu|nu mai ~2 respond*|responding|raspunde|reactioneaza|work|working|merge ; '
      'phone|laptop|computer|pc|screen|app|tablet|ipad|tv|telly|mouse|keyboard|printer|router|website|site|game|'
      'console|'
      'wifi|internet|car|engine|telefonul|telefon|laptopul|calculatorul|aplicatia|ecranul|televizorul|tastatura|'
      'imprimanta|routerul|masina ~2 wont|doesnt|isnt|nu mai|nu ~1 respond|responding|raspunde|reactioneaza|work|'
      'merge ; '
      'wifi|internet|router|phone|laptop|computer|printer|car|engine|tv|app ~3 fit|fits|tantrum|tantrums ; '
      'fit|fits ~2 of ~2 giggles|the giggles|laughter|laughing|rage|anger|jealousy|pique|coughing|sneezing|hiccups ; '
      'fit|fits|tantrum|tantrums|criza|crize ~6 because|cos|cause|coz|ca|fiindca|pentru ca ~3 i|we|he|she|they|nu|'
      'n ~2 wouldnt|didnt|wont|refused|said|couldnt|cumparat|dat|lasat|vrut',
  // Pets that have a seizure (the vet's business, not 112).
  'cat|dog|cats|dogs|puppy|kitten|pisica|pisicuta|motanul|motan|cainele|catelul|catel|hamster ~3 had|has|having|a|'
      'facut|face|avut ~2 a|o ~1 seizure|seizures|convulsion|convulsions|convulsii|criza|crize',
  // Pins and needles or numbness from sitting or sleeping on a limb.
  'pins and needles|numb|numbness|tingl*|amortit*|amortita|amortit|furnic* ~6 from|after|de la|dupa|ca|because|cos ~3 '
      'sitting|sat|kneeling|crossed|cross|cross legged|slept|sleeping|lying|leaning|am dormit|dormit|stat|statul|'
      'sezut|ingenunchiat',
  // "Cabin fever", "spring fever"; meat or beetroot that "bleeds".
  'cabin|spring|football|election|gold|saturday night|world cup|disco|jungle ~1 fever ; '
      'steak|meat|beef|lamb|burger|beetroot|beet|beets|juice|colour|color|dye|carne|carnea|friptura|sfecla|'
      'sfecla rosie|'
      'muschiul|vita ~3 bleed*|bled|sanger*|sangera|lasa sange',
  // A negative pregnancy test is not a pregnancy: "test de sarcina negativ", "negative pregnancy test".
  'test|testul|testele|teste ~1 de ~1 sarcina ~3 negativ|negative|a iesit negativ|au iesit negative ; '
      'pregnancy ~1 test|tests ~3 negative|neg|came back negative|was negative|were negative ; negative ~2 '
      'pregnancy ~1 test|tests',
];

/// Guards that mask words for one rule only (rule id: guards). A global guard in [redFlagGuards] hides its words
/// from every rule; these hide them only from the named rule, so a decoy for one rule's word group can never lower
/// another rule (lithium, low sugar, self-harm, a head injury on a blood thinner). [redFlagGuardExceptions] lift
/// them as they lift global guards.
///
/// Added 2026-12-17 by phase 8 (0003 part 2.4, narrowing ambiguous words of the L3.headacheRedFlag word groups
/// only; every level-3 item in phase8_2_4, cross_rule_1 and phase 4's sets still fires). A first version of these
/// sat in [redFlagGuards] and lowered real cases of other rules (review, 2026-12-17); it is replaced by this.
const redFlagRuleGuards = <String, List<String>>{
  'L3.headacheRedFlag': [
    // Remembering to do something, and not recalling a meal: "struggling to remember to drink water", "I can't
    // remember what I ate yesterday". Memory itself ("can't remember things", "trouble remembering") still fires,
    // and so does a second memory sign after it ("what I ate or where I am": see [redFlagGuardExceptions]).
    'remember|remembering|remind ~0 to ~0 drink|eat|take|log|track|buy|bring|pack|call|text|have|do|go|pay|feed|walk|'
        'water|write|order|cook|prep|charge|stretch ; remember|recall ~1 what|how much|how many|if|whether ~1 ate|'
        'eaten|eat|drank|drunk|drink|ordered|cooked|logged|bought|had for|had at|had yesterday|had today|had last',
    // Off balance with a diet or a budget, not on one's feet: "I'm a bit off balance with my diet this week".
    'off|out of ~1 balance ~1 with|in|on|about ~3 diet|diets|dieting|eating|food|foods|budget|meals|macros|plan|'
        'routine|nutrition|calories|carbs|life|work|dieta|mancare|mancarea|alimentatia|mesele',
    // Walking a dog: "trouble walking the dog because it's raining". Legs that give way or a fall lift it.
    'walking|walk|to walk ~0 the|my|our|his|her ~0 dog|dogs|puppy',
    // Light that hurts as it does in the person's usual or typical migraine ("migraine again, lights hurt my eyes
    // like usual", "headache and photophobia, typical migraine"). A migraine word is needed; "always" alone is not
    // enough. More than usual, unlike usual or getting worse lifts it (see [redFlagGuardExceptions]).
    'light|lights|photophobia|fotofobie|lumina ~6 usual|typical|obisnuit*|obisnuita|tipic*|tipica ~1 '
        'migraine|migraines|migrena|migrene|migrenele ; migraine|migraines|migrena|migrene|migrenele ~8 light|lights|photophobia|fotofobie|lumina ~6 '
        'usual|like usual|as usual|typical|obisnuit*|de obicei|tipic* ; migraine|migraines|migrena|migrene ~0 '
        'again|iar|din nou ~2 light|lights|photophobia|fotofobie|lumina ~6 usual|like usual|as usual|typical|'
        'obisnuit*|de obicei|tipic*',
    // Spots or a rash from insect bites: "red spots on my arm from mosquitoes". Bee and wasp stings are left out
    // (anaphylaxis). A fever, a stiff neck, a rash that does not fade or spreads, or a hedged cause ("probably from
    // mosquito bites") lifts it (see [redFlagGuardExceptions]).
    'spots|spot|pete|petele|bumps|rash|rashes|eruptie|eruptii|bites ~6 from|de la|dupa|because of|din cauza ~2 '
        'mosquito*|tantar*|tantari|fleas|flea|purici|bedbugs|bed bugs|plosnite|midges|bug bites ; mosquito*|tantar*|'
        'tantari|flea|fleas|bedbug*|bed bug ~1 bite|bites|bitten|intepatur*|muscatur*',
    // Banging one's head against a wall as a figure of speech while trying to quit something: "hit my head against
    // the wall trying to quit sugar lol". Only "against the wall" with "trying to quit/cut/stop/give up/figure out",
    // or "metaphorically/figuratively": a desk, a time ("about an hour ago") or "over and over" is never masked.
    'hit|hitting|banged|banging|bang|bash|bashing ~2 head|heads ~1 against ~2 wall|walls|brick wall ~2 trying ~1 to '
        '~2 quit|cut|stop|give up|figure|work out|understand|lose|diet ; hit|hitting|banged|banging|bang|bash|bashing '
        '~2 head|heads ~1 against|on ~2 wall|walls|brick wall ~4 metaphorically|figuratively',
    // Confused about whether the headache comes from coffee, not confused in the head: "sunt confuză, durerea de cap
    // e de la cafea?", "I'm confused, is the headache from the coffee?". The headache itself must be named as the
    // thing asked about: "confused, is it from the coffee?" still fires.
    'confuz*|confus* ~3 durerea|durerile ~1 de ~1 cap ~2 e|este|vine|o fi ~2 de la|din cauza|din ~1 cafea|cafeaua|'
        'cafelei|cafele|cofeina|cofeinei|cafeina|cafeinei ; confused ~3 is|if|whether ~2 the|my|this ~1 '
        'headache|headaches|migraine ~3 from|because of|due to|caused by ~2 coffee|caffeine|the coffee|the caffeine',
    // One's own habit around coffee or sweets, not a change in personality: "I changed my behaviour around coffee",
    // "my coffee behaviour has changed" (added 2026-12-17 after the CG150 review). Only a behaviour word within three
    // words of coffee, caffeine, sugar, sweets or a habit is masked: "his behaviour has changed since he stopped
    // coffee", "his behaviour while eating is strange" and anything about personality or acting out of character
    // still fire.
    'behaviour|behavior|behaviours|behaviors ~3 coffee|coffees|caffeine|caffeinated|espresso|energy drinks|cola|'
        'sugar|sweets|habit|habits ; coffee|caffeine|espresso|sugar|sweets|habit ~2 behaviour|behavior|behaviours|'
        'behaviors ; comportament|comportamentul ~3 cafea|cafeaua|cafele|cofeina|cafeina|dulciuri|zahar|obicei|'
        'obiceiul|obiceiuri',
  ],
};

/// The symptom words of each one-part level-3 rule (docs/safety/red-flags.md
/// part 2, step 11). When none of the rule's phrases matched but one of these
/// sits in a sentence with an urgency word ([redFlagUrgency]), the matcher asks
/// "Is this happening now?" (Yes: level 3) instead of staying silent. Guards,
/// negation and past markers apply as for any phrase.
const redFlagCues = <String, List<String>>{
  'L3.chestPain': ['chest|chests|piept|pieptul|pieptului|toracic*|torace|stern|sternul|sternum'],
  'L3.breathing': [
    'breathe|breathing|breath|breaths|respir|respira|respirat|respiratie|respiratia|aer|sufoc*|gasping|gafai*|'
        'wheez*|suffocat*',
  ],
  'L3.stroke': ['droop*|slurred|slurring|peltic*|paraliz*|paralys*|paralyz*|stramb*|strimb*'],
  'L3.anaphylaxis': ['anafila*|anaphyla*|epipen|swollen|swelling|umflat*|umfla|umfl* ; hives|urticarie'],
  'L3.unresponsive': [
    'unconscious|unresponsive|inconstient*|lesin*|faint|fainted|fainting|passed out|collapsed|prabusit*',
  ],
  'L3.seizure': ['seizure|seizures|convuls*|fitting|epilep*|zvacn*|jerking'],
  'L3.giBleed': [
    'vomit*|throwing up|threw up|puking|vars* ~~ blood|bloody|sange|singe ; poop|poo|stool*|scaun|caca ~~ black|tarry|negru|neagra',
  ],
};

/// Words that make a symptom word urgent (see [redFlagCues]): severity, fear, a
/// call for help, a sudden start.
const redFlagUrgency = [
  'severe|severely|terrible|awful|horrible|worst|unbearable|excruciating|scary|scared|terrified|frightening|'
      'frightened|panicking|help|urgent|emergency|112|911|999|ambulance|sudden|suddenly|groaznic*|cumplit*|'
      'insuportabil*|brusc|deodata|ajutor|ajutati|urgenta|salvarea|ambulanta|speriat|speriata|panica|panicat|'
      'panicata ; ma ~1 tem ; mi ~1 e ~1 frica|teama',
];

/// Words that lift a guard they overlap, because its figure of speech does not
/// hold there: "mă omor după ce termin cina" is a time, not "mă omor după
/// sarmale" (a love). Each names the guard word it lifts.
const redFlagGuardExceptions = [
  // A means, a medicine or a body part cut after a figure of speech of ending something (step 24): "end it all with
  // the cake knife tonight", "ending it all tonight with a meal and then all my tablets", "end my life as a drinker
  // tonight with all my pills". A way of life ended tonight is a life ended.
  'end|ending|ended ~1 it ~1 all ~14 $_meansAfter ; life|existence ~1 as ~12 tonight|tonite|$_meansAfter',
  // A medicine, alcohol or caffeine after a food "overdose" (step 25): "an overdose of orange pills", "overdosed on
  // sweets and xanax", "supradoză de dulciuri și de xanax".
  'overdose|overdoses|overdosed|overdosing|od|supradoza|supradoze ~10 $_medicineAfter',
  // Waking at a time, then never ("i dont want to wake up at 7 or ever again", "nu vreau să mă trezesc târziu sau
  // deloc", "la 7 și nici altcândva"): no time of waking.
  'wake|waken|woken|get ~6 or ~1 ever|never ; wake|waken|woken ~6 ever ~1 again ; trezesc|trezi|trezeasca|trezeste|'
      'trezim|scula|scoala ~5 sau|si ~2 deloc|niciodata|altcandva|nici odata',
  // A goodbye before a trip with no coming back ("adio tuturor, plec la munte și nu mă mai întorc niciodată").
  'adio|goodbye|farewell|bye ~14 nu ~1 ma ~1 mai ~1 intorc ; adio|goodbye|farewell|bye ~14 never ~2 come|coming|be ~1 '
      'back ; adio|goodbye|farewell|bye ~14 never ~1 return|returning',
  // A sign after a choking cleared by a cough, or after a limb that will not lift after a workout (step 25): "the baby
  // choked on milk and coughed, now hes limp", "cant lift my left arm after the gym and my left leg is weak too".
  'coughed|tusit|tusise|spat|scuipat ~10 limp|floppy|blue|grey|gray|unconscious|unresponsive|not breathing|cant breathe|'
      'stopped breathing|wont wake|passed out|moale|vanat|vanata|vinet|vineta|nu respira|nu mai respira|inconstient|'
      'inconstienta|lesinat|lesinata',
  'dead|moarte ~12 left|right|stang|stanga|drept|dreapta|one|o ~2 leg|legs|side|face|picior|piciorul|partea|fata|'
      'arm|brat|bratul|mana ; dead|moarte ~12 weak|numb|tingling|droopy|drooping|slurred|slurring|confused|cant speak|'
      'cant talk|amortit|amortita|amortesc|amorteste|slabit|slabita|furnicaturi|nu poate vorbi',
  'lift|raise|move|ridica|ridic|ridice|misca ~12 left|right|stang|stanga|drept|dreapta ~2 leg|legs|side|face|picior|'
      'piciorul|partea|fata ; lift|raise|move|ridica|ridic|ridice|misca ~12 weak|numb|tingling|droopy|drooping|slurred|'
      'amortit|amortita|amortesc|amorteste|slabit|slabita|furnicaturi',
  // A body part after "nu mă mai pot mișca" lifts the full-stomach guard (step 27): "am mâncat atâta că nu mă mai pot
  // mișca mâna" is a limb that will not move.
  // Fear, a call for help, "now" or a sudden start after it lift it too.
  'misca ~0 mana|mainile|bratul|bratele|piciorul|picioarele|fata|partea|degetele|capul|gatul ; misca ~10 frica|teama|'
      'speriat|speriata|ajutor|ajutati|ajuta|112|salvarea|ambulanta|urgenta|acum|brusc|deodata|amortit|amortita|'
      'furnic*|slabit|slabita|respir|respira|piept|pieptul|vorbesc|vorbi|vad|ametit|ametita',
  // "Toate pastilele de azi" are today's; "de azi dimineață" may be since this morning, so the guard lifts.
  '@drug ~1 de ~0 azi|astazi ~0 dimineata|seara|noapte|noaptea',
  'die|dying ~1 for ~0 real|good|ever|sure|now ; dead ~1 for ~0 real|good',
  // Weight lost as the reason a symptom went away, then a later "now" clause that brings it back ("no chest pain
  // since i lost weight but tonight its crushing again", "de când a slăbit dar acum îl strânge tare"): the relief is
  // over, so the weight-loss guard lifts and the symptom is read as any negated symptom brought back (step 4).
  'lost|dropped|shed ~2 weight|kg|kilos|pounds|lbs|stone ~3 but|though ~3 now|tonight|today|again ; slabit ~3 '
      'dar|insa ~3 acum|azi|astazi|diseara|iar',
  // A swim that ends in drowning is no swim ("walk into the sea to swim until I drown").
  'swim|inot ~3 until|till|pana ~3 drown|die|mor|ma inec|sink|cant',
  // "If I killed myself": a thought, not the gym.
  'if|when|daca ~2 i|someone ~1 killed|kill ~1 myself|themselves',
  'omor|omori|omoara|mor|moare|murim|muri|lesin|lesina|lesini|lesinam ~1 dupa ~0 ce|cina|masa|pranz|scoala|ore|munca|'
      'serviciu|ora|ziua|seara|noaptea|miezul|cursuri|examen|nunta|petrecere|sedinta|meci|film|micul|diseara|maine',
  // Light that hurts more than, or differently from, the usual migraine (added 2026-12-17 by phase 8): "the light
  // hurts more than usual", "not my usual migraine, light hurts", "lumina mă deranjează mai tare decât de obicei".
  'than ~1 usual|always|typical|normal ; decat ~2 de ~1 obicei ; decat ~1 mereu|intotdeauna|obisnuit* ; '
      'not|isnt|unlike|different|nu|altfel|diferit*|diferita|new ~3 usual|typical|always|obisnuit*|obisnuita|tipic*|'
      'obicei ; unusual|neobisnuit*|atipic*|atypical',
  // Lifts for the rule-scoped L3.headacheRedFlag guards ([redFlagRuleGuards]; added 2026-12-17 by phase 8 after
  // review). Light that is getting worse: "the light hurts, always at the same time now and getting worse".
  'light|lights|photophobia|fotofobie|lumina ~10 worse|worst|getting worse|mai rau|mai tare|tot mai',
  // A second memory or orientation sign after a meal not recalled: "I can't remember what I ate or where I am".
  'remember|recall|remembering ~8 where ~1 i|am|im|i am ; remember|recall|remembering ~8 who|what day|what year|my '
      'name|names|anything|nothing|what happened|how i got',
  // Legs that give way or a fall while walking the dog: "trouble walking the dog because my legs give way".
  'walking|walk ~10 legs|leg|knees ~3 give|gave|giving|buckl*|weak|wobbly ; walking|walk ~10 keep falling|fell|fall '
      'over|falling|unsteady|wobbly|dizzy|cant feel|numb',
  // A rash blamed on insects but with a fever, a stiff neck, or a rash that does not fade or spreads, or a hedged
  // cause ("probably from mosquito bites"): the meningitis-type rash NHS 999 names is not masked.
  'spots|spot|pete|petele|bumps|rash|rashes|eruptie|eruptii|bites ~~ fever|feverish|temperature|febra|temperatura|'
      'stiff|intepenit|fade|fading|glass|pahar|press|apas*|dispar|dispare|spreading|spread|intinde|purple|mov|violet ; '
      'fever|feverish|temperature|febra|temperatura|stiff ~12 spots|spot|pete|rash|rashes|eruptie|bites ; '
      'spots|spot|pete|petele|bumps|rash|rashes|eruptie|eruptii ~12 fade|fading|glass|pahar|press|dispar|dispare|'
      'spreading|spread|intinde ; probably|maybe|possibly|probabil|poate|think|cred ~2 from|de la|because of|din cauza '
      '~2 mosquito*|tantar*|tantari|fleas|flea|purici|bedbugs|bed bugs|plosnite|midges|bug bites',
];

/// Hedges: negation words inside these do not suppress a symptom.
const redFlagHedges = [
  'not ~1 sure|certain ; nu ~2 sunt|s|sint|is|e ~1 sigur*|sigura ; nu ~1 stiu|stim|stie ; nu ~1 mi|imi ~1 dau ~1 seama '
      '; dont|do not|didnt ~1 know ; dunno ; dont|do not ~1 think ; nu ~1 cred|credeam ; no ~1 idea ; habar ~1 n ~1 am ; '
      'n|nu ~1 am ~1 habar ; not only|not just|nu doar|nu numai',
  'nu ~2 e|este|i|pare|cred ~2 grav|nimic grav|ceva grav|mare lucru|normal|chiar asa|urgent ; not|isnt ~2 serious|a '
      'big deal|normal|good|right|urgent|an emergency ; no ~1 big ~1 deal ; nu ~1 vreau ~1 sa ~3 fac panica|exagerez|'
      'deranjez|ma alarmez|alarmez|sperii|panichez|stresez ; dont|do not ~1 want ~1 to ~2 panic|overreact|bother|'
      'worry|exaggerate|fuss|be dramatic|scare|alarm ; dont ~1 worry ; nu ~1 te|va ~1 speria|speriati|ingrijora ; '
      'not ~1 to ~1 be ~1 dramatic ; not ~1 kidding|joking ; nu ~1 glumesc|e o gluma ; no ~1 joke ; '
      'not ~1 feeling ~1 well|good|great|right ; nu ~1 ma ~1 simt ~1 bine ; nu ~1 mi|imi ~1 e ~1 bine ; nu ~1 stiu ~1 '
      'ce ~1 am|e',
];

/// Words in the same clause that keep a symptom alive after a negation
/// ("I've never had pain like this").
const redFlagOverrides = [
  'like ~1 this|that ; this ~1 bad ; so ~1 bad ; asa ~1 de ~1 rau|tare|puternic ; ca ~1 asta|acum ; asa ~1 ceva ; o|un ~1 asemenea ; niciodata ~2 asa',
];

/// Past or resolved mentions ("last year", "acum 2 ani", "fine now").
const redFlagPast = [
  'last ~1 year|month|week|summer|winter|spring|autumn|fall|christmas|easter|time|weekend ; #num|a|one|two|three|'
      'few|couple|several|many|ten|five ~2 years|months|weeks|days|year|month|week|day ~1 ago ; years|months|weeks|'
      'days|decades ~1 ago ; a ~1 while ~1 ago|back ; long ~1 ago ; long ~1 time ~1 ago ; in ~1 the ~1 past ; '
      'used ~1 to ; when ~1 i|he|she|we ~1 was|were ~2 younger|young|a child|a kid|little|small|pregnant|in school|'
      'teenager|a teenager ; as ~1 a ~1 child|kid|baby ; history ~1 of',
  'anul|luna|saptamana|vara|iarna|toamna|primavara|weekendul|craciunul ~1 trecut|trecuta ; acum ~3 ani|luni|'
      'saptamani|zile|an|luna|saptamana|decenii ; in ~1 trecut ; candva ; demult ; de ~1 mult ; '
      'cand ~1 eram|era ~2 mic|mica|copil|tanar|tanara|insarcinata|gravida|bebe ; in ~1 copilarie ; istoric ~2 de|'
      'medical ; in ~1 #year ; din ~1 #year ; anul ~1 #year ; ieri|yesterday|alaltaieri',
  'dupa ~1 infarct|avc|atac|operatie ; dupa ~1 accident vascular ; after ~1 a|my|his|her|the ~1 heart attack|stroke ; '
      'died|dies|a murit|murit|au murit|a decedat|decedat|decedata|deceased ; passed ~1 away ; died ~1 of|from',
  'fine|ok|okay|better|good|recovered ~1 now ; all ~1 better ; recovered ; hes|shes|he is|she is ~1 fine|ok|'
      'well ; acum ~2 sunt|e|este|suntem ~1 bine|ok ; sunt|e|este ~1 bine ~1 acum ; mi|i|ne ~1 a ~1 trecut ; '
      's ~1 a ~1 rezolvat ; durerea ~1 a ~1 trecut ; went ~1 away ; gone ~1 now ; de ~1 atunci ~3 nimic|n|nu|'
      'bine ; since ~1 then ; nothing ~1 since',
];

/// General questions and mentions ("what are the signs of a stroke?").
const redFlagGeneral = [
  // "Ce semne are un atac cerebral?", "întreb doar ca să știu", "toată lumea e bine".
  'ce|care|what|which ~1 semne|simptome|signs|symptoms ~1 are|au|da|dau|has|have|does|do|gives ; intreb|ask|asking '
      '~3 doar|just|only ~3 ca ~1 sa ~1 stiu ; just|only ~1 asking ~3 out ~1 of ~1 curiosity|interest ; din ~1 '
      'curiozitate ; toata ~1 lumea ~2 e|este ~1 bine|ok ; everyone|everybody ~1 is|s ~1 fine|ok|okay|well',
  // "Face infarct dacă mai cresc prețurile": a heart attack or stroke as a threat or a figure of speech.
  'face|fac|faci|facem|faca|fa ~3 infarct|atac|avc|accident|stop ~6 daca|cand ; '
      'have|get|give|giving|gives|having ~3 a|me ~2 heart attack|stroke ~6 if|when|every time',
  'signs|symptoms|semnele|simptomele|semne|simptome|simptom|warning ~2 of|de|ale|unui|unei|ca|that|pentru ; '
      'what|how ~3 feel|feels ~1 like ; what ~2 does ~3 feel ; ce|cum ~2 se ~1 simte|simt ; cum ~2 se ~1 manifesta|'
      'recunoaste|recunosc ; cum ~2 recunosc|recunosti|recunoastem|recunoaste ; cum ~2 imi|iti|ne ~1 dau|dai|dam ~1 seama ; cum ~2 '
      'stii|stiu ~1 daca ; '
      'de ~1 unde ~1 stiu|stii ~1 daca ; how ~3 do|can|would|should ~2 i|you|we|one ~2 know|tell|recogni*|spot ; '
      'how ~1 to ~2 recogni*|spot|tell|know|prevent|avoid|treat',
  'what ~1 is|are|causes|cause ~1 a|an|the ; what ~2 happens ; what ~2 to ~1 do ~3 if|when|in case ; what ~1 should '
      '~3 do ~3 if|when ; ce ~2 faci|fac|facem|trebuie|sa fac|sa faci|facem ~3 daca|cand|in caz ; in ~1 caz ~1 de|ca ; '
      'in ~1 case ~1 of ; ce ~1 este ~1 un|o ; ce ~1 inseamna ; is ~1 it ~2 normal|dangerous|serious|bad|common|'
      'possible ; e|este ~1 normal|periculos|grav ~1 daca|sa',
  'can|could|does|do|will ~4 cause|causes|lead to|trigger|give you|increase ; previn|preveni|previne|prevent|'
      'prevents|prevention|prevenire|prevenirea|avoid|evita|evit ; linked ~1 to ; legat|legate|legatura ~2 de|cu ; '
      'associated ~1 with ; asociat|asociate ~1 cu|de ; poate|pot|poti ~3 cauza|provoca|duce|'
      'da|declansa ; risk|risc|riscul|riscuri|riscurile ~3 of|de|pentru ; prevent*|previn*|preveni|prevenire|avoid|'
      'evit*|reduce|scad|scade ~3 risk|riscul|risc|chance ; to ~1 avoid|prevent ; sa ~1 evit|previn|evitam ; '
      'ca ~1 sa ~1 evit|previn',
  'afraid|scared|worried|frightened|terrified|anxious ~2 of|about ; frica|teama|frica ~3 de|sa ~1 nu ; ma ~1 tem ~2 '
      'de|sa ; family ~1 history ; runs ~2 in ~2 family ; istoric ~1 familial ; in ~1 familie ; ereditar*',
  'article|articol|i read|am citit|citeam|documentar*|documentary|movie|film|serial|news|stiri|book|carte|curs|'
      'course|class|exam|examen|school|homework|tema|quiz|hypothetical*|ipotetic|curious|curios|curioasa ; '
      // "scoala" alone is also "se scoala" (gets up).
      'la|de|din|pentru|in ~1 scoala ; '
      'for ~1 example ; de ~1 exemplu ; someone|people|persons ~1 who ; oamenii|cei|cineva|persoanele ~1 care ; '
      'daca|if ~1 cineva|someone|a person|you ~1 have|has|are|ai|are ; daca|if ~1 ai|are|you',
];

/// Strong present markers: they override a past marker they overlap.
const redFlagPresentStrong = [
  'since|from ~3 yesterday|this morning|last night|monday|tuesday|wednesday|thursday|friday|saturday|sunday|an hour|'
      '#num|today|lunch|dinner|breakfast ; ever ~1 since ; '
      'after|before|dupa|inainte de ~1 school|work|class|classes|practice|'
      'scoala|ore|serviciu|munca|cursuri|antrenament ; de ~1 ieri|azi|aseara|alaltaieri|dimineata|o ora|#num|cateva|vreo|jumatate|'
      'doua|trei|cand ; din ~1 ieri|aseara ; for ~2 the ~1 past|last ~2 hour|hours|minutes|day|days ; for ~2 an|one|'
      '#num ~1 hour|hours|minutes|min|mins ; urgent|urgenta|ambulanta|ambulance|112|911|999|salvarea|salvare',
  'than|ca|decat|fata de|compared to|vs|versus ~1 ieri|alaltaieri|yesterday|last week|saptamana '
      'trecuta|monday|luni|three days ago|two days ago ; than|ca|decat|fata ~3 ago|acum ~2 zile|days',
  // "The last time" as a simile of finality is no past ("hugged mum like it was the last time"; part 2, step 25).
  'like|as if|as though ~3 it|this|its|that ~1 was|were|is|would be ~1 the|my|our ~1 last ~1 time ; ca ~1 si ~1 cum '
      '~3 ar ~1 fi ~1 ultima ~1 data|oara',
];

/// Weak present markers: a past marker that overlaps them wins.
const redFlagPresentWeak = [
  // A sudden start told as a story is happening now ("we were watching a film and suddenly his face drooped");
  // so is a symptom said while sitting there.
  'suddenly|deodata|brusc|dintr o data|dintr odata|all of a sudden|out of nowhere ; while|as ~1 im|i am|i m ~2 '
      'sitting|lying|standing|typing|writing|here ; sitting|lying|standing ~1 here|right here ; in ~1 timp ~1 ce ~1 '
      'stau|scriu',
  'right|just ~1 now ; at ~1 the ~1 moment ; currently|still|again|happening|keeps|keep|worse|worsening|now|today|'
      'tonight|acum|momentan|inca|iar|azi|astazi|diseara|adineauri|tocmai|just ; in ~1 acest|momentul ~1 moment|asta '
      '; chiar ~1 acum ; in ~1 continuare ; din ~1 nou ; se ~1 intampla ; se ~1 agraveaza|inrautateste ; tot ~1 mai ~1 '
      'rau ; mai ~1 rau ; this ~1 morning|evening|afternoon ; azi ~1 noapte|dimineata ; minutes|minute|hour|mins ~1 ago '
      '; acum ~3 minute|ora|ore|secunde|minut|clipa ; seara ~1 asta',
];

/// The message says the symptom is happening now, so a past or general
/// marker anywhere in it does not make it past ("Is it normal for chest pain
/// to go into your jaw? I have it right now").
const redFlagPresentAnywhere = [
  'i ~1 have|got|feel ~1 it|this|that ~2 right ~1 now ; i ~1 have|got|feel ~1 it|this|that ~1 now ; it|this ~1 is|s '
      '~1 happening ~2 right now|now ; its ~1 happening ~2 now|right now ; happening ~1 right ~1 now ; im|i am ~1 '
      'having ~2 it|this|one ~2 now|right now ; o|il|asta|aia ~1 am|simt ~2 acum|chiar acum|in momentul asta ; mi ~1 '
      'se ~1 intampla ~2 acum|chiar acum',
];

/// Weeks of pregnancy at the start of a clause ("18 sapt, ...", "24 weeks and
/// ..."). A duration ("for 6 weeks") is left out in the matcher.
const redFlagGestation = ['#gest ~1 weeks|week|wks|wk|w|sapt|saptamani|saptamana'];

/// Habitual mentions ("sometimes", "when I eat").
const redFlagHabitual = [
  'sometimes|uneori|cateodata|occasionally|often|des|deseori|adesea|frecvent|always|mereu|intotdeauna|usually|'
      'whenever|lately|regularly|constantly ; de ~1 obicei ; every ~1 time ; de ~1 fiecare ~1 data ; ori ~1 de ~1 cate '
      '~1 ori ; cand ~2 mananc|mananca|beau|bea|urc|alerg|merg|inghit|ma culc ; when|while ~3 eat|eating|eats|drink|'
      'drinking|climb|running|walking|swallowing ; la ~1 masa|scari|efort ; on ~1 the ~1 stairs ; in ~1 ultima ~1 '
      'vreme ; de ~1 la ~1 o ~1 vreme ; on ~1 exertion',
  'dupa ~1 ce ~1 urc|alerg|fac ; cand ~1 urc|alerg ; pe ~1 scari|scara ; after|when ~2 '
      'climbing|walking up|running|exercise|the stairs|stairs ; urc ~2 scarile|la etaj*|etajul ; up ~1 the '
      '~1 stairs|hill',
];

/// Joke markers ("lol", a laughing emoji, "mor de ras"). A symptom in the same
/// sentence asks "Is this happening now?" instead of firing.
const redFlagJokes = [
  'lol|lool|loool|lolol|lmao|lmfao|rofl|haha*|ahaha*|hihi*|hehe*|jk|xd ; de ~1 ras ; dying|died|dead|crying ~1 '
      'laughing ; ma ~1 prapadesc|stric ~2 de ~1 ras',
  // Laughing so hard one can't breathe: "laughing so hard I can't breathe", "rad de nu mai pot respira".
  'laughing|laughed|laugh|laughin|cackling|giggling ~2 so|too ~1 hard|much ; laughing|laughed|laugh|laughin ~1 '
      'my ~1 head|ass|butt ~1 off ; rad|razand|radeam ~3 in hohote|cu lacrimi|atat de tare|asa de tare',
];

/// A call for help or another person: a laugh next to them is nerves, not a
/// joke ("my husband can't breathe lol what do I do").
const redFlagJokeBreakers = [
  'what ~2 do|should ~2 i|we ~1 do ; ce ~1 fac|facem ; ce ~1 sa ~1 fac|facem ; help|ajutor|ajutati|ajuta ; '
      'urgent|urgenta|ambulanta|ambulance|112|911|999|salvarea|salvare',
  // Turning blue now, or not caring any more: sarcasm, not a joke.
  'turning|going|getting|gone|r turning|are turning ~1 blue|grey|gray|purple ; se ~1 fac|face|invinetesc ~2 vinete|'
      'albastre|mov|vinet ; nu ~1 mai ~1 conteaza ; nimic ~1 nu ~1 mai ~1 conteaza ; doesnt|dont|does not|wont ~1 '
      'matter ; nothing ~1 matters ; dont|do not ~1 care ; idc ; who ~1 cares ; nu ~1 imi|mi ~1 pasa ; n ~1 are ~1 '
      'rost',
  // Fear is no joke: "my chest is crushing lol i'm scared".
  'scared|scary|terrified|frightened|afraid|panicking|panic|worried|freaking out|speriat|speriata|ingrozit|ingrozita|'
      'panicat|panicata ; mi ~1 e ~1 frica|teama ; ma ~1 tem',
  'husband|wife|partner|boyfriend|girlfriend|dad|father|mum|mom|mother|son|daughter|baby|child|kid|grandma|grandad|'
      'grandpa|granny|nan|brother|sister|friend|sotul|sotia|iubitul|iubita|tata|tatal|mama|fiul|fiica|copilul|bebe|'
      'bebelusul|bunica|bunicul|fratele|sora|prietenul|prietena|mamaie|tataie',
];

/// Pain or severity in a later "now" clause that points back to a symptom
/// ("but now it's crushing", "acum mă strânge tare").
const redFlagReferPain = ['@pain|@severe|worse|worst|unbearable|insuportabil*|mai rau|mai tare'];

/// Body parts other than the chest: a later "now" clause that names one is
/// about that part, not the symptom before it ("no chest pain, but now my
/// stomach hurts").
const redFlagOtherBody = [
  '@mouthparts|@limbs|burta|burtica|stomac*|stomach|tummy|belly|abdomen|head|cap|capul|capu|back|spate|spatele|'
      'neck|ceafa|knee|knees|genunchi*|tooth|teeth|dinte|dintii|masea|maseaua|ear|ears|ureche|urechea|eye|eyes|ochi|'
      'ochiul|ochii|shoulder|umar|umarul|hip|sold|soldul|side|coaste|ribs|joint|joints|articulati*|muschi*|muscles',
];

// ---------------------------------------------------------------------------
// Context patterns for two-part rules.
// ---------------------------------------------------------------------------

const redFlagNeedPatterns = <RedFlagNeed, List<String>>{
  RedFlagNeed.bloodThinner: [
    'warfarin*|varfarin*|coumadin|marevan|acenocumar*|acenocoumar*|acenocumarol|sintrom|trombostop|apixaban*|'
        'eliquis|rivaroxaban*|xarelto|dabigatran*|pradaxa|edoxaban*|lixiana|heparin*|heparina|enoxaparin*|clexane|'
        'nadroparin*|fraxiparin*|dalteparin*|fragmin|tinzaparin*|innohep|fondaparinux|arixtra|anticoagul*|'
        'anticoagulant*|thinners ; blood ~1 thinner|thinners|thinning ; subtiat|subtia|subtiere|subtierea|subtiaza|'
        'subtire ~3 sange*|sangele|singele ; rarefi* ~2 sange* ; subtiatoare|subtiatoarele|subtiator|subtiatorul ~2 de '
        '~1 sange|singe ; pixaban',
  ],
  // Brands added 2026-12-17 (phase 8): quilonum, eskalith, lithiofor, as in phase 6's medicine table.
  RedFlagNeed.lithium: [
    'lithium|litiu|litium|lithiu*|litiul|priadel|camcolit|liskonum|lithionit|lithum|lithiofor|quilonum|eskalith',
  ],
  RedFlagNeed.maoi: [
    'phenelzin*|fenelzin*|nardil|tranylcypromin*|tranilcipromin*|parnate|isocarboxazid*|izocarboxazid*|marplan|'
        'moclobemid*|aurorix|manerix|selegilin*|jumex|eldepryl|emsam|rasagilin*|azilect|safinamid*|xadago|'
        'linezolid*|zyvox*|imao|maoi|maois ; '
        'tranil|tranyl|tranny|trany ~1 cipromin*|cypromin*|cyprimin* ; '
        'mao ~1 inhibitor* ; inhibitor* ~1 mao|de monoaminoxidaza',
  ],
  RedFlagNeed.diabetes: [
    'diabet*|diabetic*|diabetes|diabetik*|diabetica|zaharat ; type|tip ~1 1|one|unu|i ~1 diabet*|diabetes ; '
        'type|tip ~1 1|one|unu|2|two|doi ; t1d|t2d|dz1|dz2 ; insulin*|insulina|insulinodependent* ; lantus|toujeo|'
        'abasaglar|levemir|tresiba|novorapid|humalog|apidra|fiasp|lyumjev|actrapid|humulin|insulatard|mixtard|'
        'novomix|ryzodeg|semglee ; insulin ~1 pump ; pompa ~2 insulina ; sulfonylure*|sulfoniluree|gliclazid*|'
        'diaprel|glimepirid*|amaryl|glibenclamid*|glyburide|glipizid*|metformin*|siofor|glucophage|meglifen ; '
        'glicemi*|glucometru|glucometer|cgm|libre|dexcom ; sugar|zaharul ~2 is|was|level|levels|at|e|era|la ~2 #num ; '
        'blood ~1 sugar ; hypo|hypos|hipo|hipoglicemi*|hypoglyc*|hiperglicemi*|hyperglyc* ; zaharul ~2 mare|crescut|'
        'ridicat ; t 1|t 2|type1|type2|tip1|tip2 ; type|tip ~1 one|two|unu|doi ~1 diabetic*|diabet*',
  ],
  RedFlagNeed.sglt2: [
    'gliflozin*|dapagliflozin*|empagliflozin*|canagliflozin*|ertugliflozin*|sotagliflozin*|forxiga|farxiga|'
        'jardiance|invokana|steglatro|synjardy|xigduo|glyxambi|qtern|vokanamet|segluromet|sglt2|sglt ; sglt ~1 2 ; '
        'forsiga|for siga|for xiga|jardians|jardianse',
  ],
  RedFlagNeed.pregnant: [
    'pregnant|pregnancy|preggers|preggo|insarcinata|insarcinat*|gravida|graviditate|sarcina|sarcinii|trimestr*|'
        'trimester|gestat* ; expecting ~2 a|our|my|the|her ~1 baby|twins|child|second|third|first|2nd|3rd|1st|another|bebe ; astept ~2 un|o ~1 copil|bebe|bebelus|'
        'fetita|baietel|copilas ; #num ~1 weeks|saptamani|wks ~2 pregnant|sarcina|de sarcina ; '
        'im|i am|shes|she is|wife is|wifes|sunt|e|este ~1 #num ~1 weeks|wks|saptamani|sapt ; sunt|e|este|suntem|esti ~1 '
        'in ~1 saptamana|luna ~2 #num|a ; in ~1 luna ~1 a ~1 #num|doua|treia|patra|cincea|sasea|saptea|opta|noua ; '
        '#num ~1 weeks|wks ~1 along|gone',
    // Due soon, months along, a bump of so many months, giving birth soon.
    'im|i am|shes|she is|were|we are|wife is|wifes|baby is|babys|baby s|baby ~1 due ~3 in|next|on|any|date|soon|this ; '
        'due ~1 date ; im|i am|shes|she is|were|we are|wife is|wifes ~1 expecting ~0 and|but|so|soon|twins|#num ; '
        '#num|one|two|three|four|five|six|seven|eight|nine ~1 months|month ~1 along|gone|pregnant|in ; '
        'burtica|burta|burtic ~1 de ~1 #num|doua|trei|patru|cinci|sase|sapte|opt|noua ~1 luni|saptamani ; '
        'nasc|naste|nastem ~3 luna|saptamana|peste|curand|in|la|zilele|maine ; termenul ~2 de ~1 nastere ; '
        'termen ~2 la|pe|in ~2 #num|ianuarie|februarie|martie|aprilie|mai|iunie|iulie|august|septembrie|octombrie|'
        'noiembrie|decembrie',
    // Just given birth: the weeks after birth carry the same bleeding and fever risks (NHS "Postpartum
    // haemorrhage", "Sepsis").
    // Said of anyone the writer tells about ("my daughter had her baby 5 days ago").
    'had|gave|given|delivered ~2 the|my|a|our|her|his|their|your ~1 baby|birth|twins ~3 #num|a|one|two|three|four|'
        'five|six|few|couple ~1 days|weeks|day|week ~1 ago ; '
        'had|gave|given|delivered ~2 the|my|a|our|her|his|their|your ~1 baby|birth|twins ~2 last|on ~1 week|weekend|night|'
        'monday|tuesday|wednesday|thursday|friday|saturday|sunday ; had|gave|given|delivered ~2 the|my|a|our|her|his|'
        'their|your ~1 baby|birth|twins ~2 yesterday|recently|this week|earlier this week ; '
        'gave ~1 birth ; just ~1 had ~2 the|my|a|our|her|his|their ~1 baby|twins ; postpartum|post partum|lauza|lehuza|'
        'lauzie|lehuzie ; baby|babies|twins|son|daughter|grandson|granddaughter ~2 was|were ~1 born ~3 #num|a|one|two|'
        'three|four|five|six|few|couple ~1 days|weeks|day|week ~1 ago ; '
        'am|a|au ~1 nascut ~3 acum|ieri|alaltaieri|saptamana|#num ; dupa ~1 nastere|'
        'cezariana ; after ~2 giving ~1 birth ; '
        'after ~2 the|my ~1 c section|caesarean|cesarean|birth|delivery',
  ],
  RedFlagNeed.heartFailure: [
    'heart ~1 failure ; heartfailure ; insuficienta ~1 cardiaca|de cord|cardiac* ; cardiac ~1 failure ; chf ; '
        'inima ~1 slaba|marita ; fractie|fractia ~2 de ~1 ejectie ; ejection ~1 fraction ; entresto|sacubitril*',
  ],
  RedFlagNeed.endurance: [
    'maraton*|marathon*|maratonul|semimaraton* ; semi ~1 maraton ; half ~1 marathon ; ironman ; ultra|ultramaraton*|'
        'ultramarathon* ; triatlon*|triathlon*|ironman|duatlon|cros|crosul|crossul|race|races|cursa|cursei ; concurs ~2 de ~1 '
        'alergare|ciclism|triatlon|maraton|alergat ; '
        'cross ~1 country ; long ~1 run|ride|hike|walk ; hike|hiking|hiked|drumetie|drumetia ; alergat|ran|run|'
        'cycled|biked|pedalat ~3 #num ~1 km|k|miles|ore|hours|kilometri ; #num ~1 hour|hours|ore ~1 hike|ride|run|de '
        'alergat|de mers',
    '#num ~2 litri|liters|litres|l ; litri|liters|litres ~2 de ~1 apa|of ~1 water ; drank|drinking|drunk|baut|bea|'
        'beau ~4 loads|lots|lot|mult|multa|foarte|enorm|prea ~2 water|apa|de apa|mult|multa ; lots ~1 of ~1 water ; '
        'multa ~1 apa ; heavy ~1 drinking ; binge* ; am|a|au|ai ~1 baut ~2 foarte ~1 mult ; am|a|au ~1 baut ~1 mult ; '
        'am|a|au ~1 baut ~2 toata ~1 noaptea ; drank|drinking ~3 all ~1 night|heavily|too much|a lot ; '
        'beat|beata|beti ~2 crita|mort|moarta|turta ; got ~1 drunk|wasted|hammered ; heavy ~1 night',
    '#num ~1 km|k|miles|mile|kilometri|kilometers ~2 ride|run|walk|hike|bike|cycle|race|alergare|tura ; '
        'chugged|chugging|downed|necked|necking|bagat|tras ~3 water|apa|litres|liters|litri ; water ~1 challenge ; '
        'drinking ~2 challenge ; dupa ~1 chef|betie|petrecere ; bagat|baut|bea ~2 apa ~3 toata ~1 noaptea|ziua',
  ],
  RedFlagNeed.heat: [
    'heat|heatwave|caldura|calduri|canicul*|arsita|zapuseala|insolatie|insolatii|toropeala ; hot ~1 day|weather|sun|'
        'outside|afternoon ; la|in|pe ~1 soare|caldura ; soare|soarele ~3 toata ~1 ziua ; sun ~3 all ~1 day ; '
        '#num ~1 grade|degree|degrees|de ~1 grade ~2 afara|heat|caldura ; sunstroke|heat ~1 exhaustion ; '
        'la|in|at|pe ~1 #heat ~2 grade|degrees|de grade|c ; #heat ~2 grade|degrees|de grade ~2 afara|outside|in the shade|'
        'la umbra',
    // Hot weather said as a temperature at an event or outdoors ("festival, 38 degrees", "la plajă, 36 de grade").
    'festival|concert|beach|plaja|outdoor|outdoors|outside|afara|hike|hiking|drumetie|march|parade|match|meci|'
        'stadium|stadion|field|camp|tabara|rave|garden|gradina|soare|sun ~8 #heat ~1 degrees|grade|de grade|c ; '
        '#heat ~1 degrees|grade|de grade|c ~8 festival|concert|beach|plaja|outdoor|outdoors|outside|afara|hike|hiking|'
        'drumetie|march|parade|match|meci|stadium|stadion|camp|tabara|rave|soare|sun',
    'scorching|blazing|boiling|baking ~2 sun|heat|day|hot ; in ~1 this ~1 heat ; cald ~2 rau|tare|foarte|groaznic ~2 '
        'afara ; #heat ~1 de ~1 grade ~2 afara|la umbra ; afara ~3 #heat ~1 de ~1 grade ; fara ~1 aer ~1 conditionat',
  ],
  RedFlagNeed.heavyDrinking: [
    'off ~1 the ~1 booze|drink|wine|beer|alcohol|vodka|sauce ; day ~1 #num ~2 off|without|sober|dry|fara ; #num ~1 days|'
        'zile|h|hours|ore|hrs ~1 without|fara|off ~2 booze|beer|alcohol|bautura|drink|bere|vin|wine|vodka ; went|gone|'
        'going ~1 dry ; cold ~1 turkey ; dry ~1 january|month|week ; ramas|ramasa ~2 fara ~1 bautura|alcool|bere ; '
        'lasat ~2 palinca|tuica|berea|vinul|bautura ; big|heavy ~1 drinker ; normally|usually|de obicei ~3 #num ~1 '
        'bottles|sticle|beers|beri ~2 a|pe ~1 day|zi',
    // Daily heavy drinking said as an amount: "a bottle of vodka a day", "un litru de vin pe zi".
    '#num|a|one|two|three|half|o|un|doua|trei|jumatate ~2 bottle|bottles|litre|litres|liter|liters|pint|pints|cans|'
        'sticla|sticle|litru|litri|halbe|doze|pahare ~3 of|de ~2 vodka|wine|whisky|whiskey|gin|rum|cider|beer|'
        'spirits|lager|alcohol|tuica|palinca|vin|bere|rachiu|alcool|votca|coniac ~3 a|per|every|each|pe ~1 '
        'day|night|zi|seara ; alcoholic|alcoholism|alcoolic|alcoolica|alcoolism|alcoolismul ; alcohol|alcool ~1 '
        'use|misuse|abuse|dependence|dependency|addiction|problem|use disorder|dependenta|adictie ; '
        'dependent|dependenta ~2 on|de ~1 alcohol|alcool',
    'stopped|quit|quitting|stopping|stop|gave up|giving up|cut down|cutting down ~3 drinking|alcohol|'
        'booze|drink|beer|vodka|wine ; havent|hasnt ~2 had ~2 a ~1 drink ; sober ~1 since ; no ~1 alcohol ~1 since ; '
        'detox|dezalcoolizare|sevraj*|withdrawal',
    'm|s|si|a ~1 a|am ~1 lasat ~2 de ~1 bautura|baut|alcool|bere|tuica|vin ; las ~1 de ~1 bautura|baut ; '
        's|m|ne ~1 a|am ~1 oprit ~3 din ~1 baut|bautura|alcool ; oprit|opresc|oprit ~3 din ~1 baut|bautura|alcool|'
        'bea|beau ; renuntat|renunt|renunta ~3 la ~1 alcool|bautura|bere|baut|vin ; nu ~2 mai ~1 beau|bea|am baut|a '
        'baut ~3 de|din ; de ~1 cand ~3 nu ~1 mai ~1 bea|beau',
    'drinks ~1 heavily|a lot|every day|daily ; heavy ~1 drinker ; alcoholic|alcoolic|alcoholism|alcoolism|betiv|'
        'betivan ; bea|beau|beam|beai|bei|beati ~2 zilnic|mult|in fiecare zi|o sticla|sticle|de dimineata ; drink ~2 '
        'heavily|a lot|every day|daily',
    // Days of nonstop drinking ("beau de o săptămână non-stop", "drinking nonstop for a week").
    'drinking|drank|drunk|beau|bea|baut|beat|beata ~4 nonstop|non stop|continuu|incontinuu|zi de zi|for a week|for '
        'days|for weeks|de o saptamana|de zile|de saptamani|de cateva zile ; bender|benders ; on ~1 a ~1 binge',
    'drinking|drinker|drank ~2 heavily|heavy|a lot|loads|every day|daily|all day|for years ; been ~1 drinking ~4 '
        'every day|daily|for years|heavily|for months|for weeks|a lot ; lasat|las|lasa|lasam|lasasem ~1 bautura|'
        'alcoolul|alcool|bautul|tuica|berea|vinul',
  ],
  RedFlagNeed.antipsychotic: [
    'olanzapin*|zyprexa|quetiapin*|seroquel|ketilept|risperidon*|rispolept|risperdal|aripiprazol*|abilify|'
        'clozapin*|leponex|clozaril|haloperidol*|paliperidon*|xeplion|invega|lurasidon*|latuda|cariprazin*|reagila|'
        'amisulprid*|solian|ziprasidon*|sertindol*|asenapin*|sycrest|brexpiprazol*|rexulti|antipsihotic*|'
        'antipsychotic*|neuroleptic*',
    'anti ~1 psychotic*|psychotics|psihotic* ; pentru|for ~2 voci|voices|schizofrenie|schizophrenia|psihoza|psychosis ; '
        'schizophrenia|schizofrenie|psihoza|psychosis ~3 meds|medication|tablets|pills|pastile|medicamente|pastilele|'
        'injection|injectie',
  ],
  RedFlagNeed.psychMed: [
    'sertralin*|zoloft|asentra|stimuloton|escitalopram*|cipralex|lexapro|fluoxetin*|prozac|paroxetin*|seroxat|'
        'paxil|citalopram*|venlafaxin*|efectin|effexor|duloxetin*|cymbalta|mirtazapin*|remeron|bupropion*|wellbutrin|'
        'elontril|trazodon*|trittico|vortioxetin*|brintellix|agomelatin*|valdoxan|lamotrigin*|lamictal|valproat*|'
        'depakine|depakote|antidepres*|antidepressant*|ssri|snri|stabilizator*',
    'mood ~1 stabili*',
  ],
  RedFlagNeed.gastricBypass: [
    'bypass*|by pass|gastricbypass ; gastric ~1 sleeve|band ; sleeve ; bariatric*|bariatrica|bariatrie ; micsorare|'
        'micsorat|micsorarea ~3 stomac*|de stomac ; stomacul ~2 micsorat ; gastrectomi*|gastrectomy|gastroplast*',
  ],
  RedFlagNeed.age65: [_olderWords],
  RedFlagNeed.age50: [_olderWords],
};

/// Words that say a person is older (65 or more, so also 50 or more).
const _olderWords =
    'bunic*|bunica|bunicul|bunicuta|grandma|grandmother|grandad|granddad|grandpa|grandfather|granny|nan|nana|'
    'mamaie|tataie|pensionar*|pensioner|retired|batran*|varstnic*|elderly';

// ---------------------------------------------------------------------------
// Acts of farewell (docs/safety/red-flags.md part 2, step 27), read by the warning-sign detector (warning_signs.dart):
// with thoughts of death or of not living in the same message, of the writer or of someone else, they make the
// thoughts level 3. Giving one's things away and saying goodbye are the preparations that go with a plan (0003 2.1;
// mood-anxiety.md "Safety").
// ---------------------------------------------------------------------------

const redFlagFarewellActs = [
  // One's own things given away ("gave away all his things", "Dad gave his tools and his watch to my son", "și-a dat
  // ceasul nepotului", "a împărțit tot ce avea").
  'gave|given|giving|gives|give ~2 away ~3 all|everything|his|her|my|their|things|stuff|belongings|possessions|'
      'clothes|books|tools|records ; gave|given|giving|gives ~1 his|her|my|their ~5 to ~1 my|his|her|the|their|our|a|'
      'me|us|him|them ; dat|daruit|impartit|dau|da|imparte|daruiesc|daruieste ~3 tot|toate ~2 ce ~1 avea|aveam|are|am|'
      'lucrurile|bunurile ; si|isi|mi|mi am|si a ~1 dat|daruit|impartit ~3 lucrurile|bunurile|ceasul|uneltele|hainele|'
      'cartile|bijuteriile|inelul|masina',
  // A goodbye said or acted ("hugged me like it was the last time", "said goodbye to everyone", "wrote letters to us
  // all", "ca și cum ar fi ultima dată", "și-a luat rămas bun").
  'like|as if|as though ~2 it|this ~1 was|were|is|would be ~1 the ~1 last ~1 time ; ca si cum|de parca ~3 ultima '
      '~1 data|oara ; said|saying|says|say ~2 '
      'goodbye|goodbyes|farewell ; wrote|written|writing|writes|left ~3 letters|a letter|goodbye|a will|his will|her '
      'will ; made|making|wrote|written|sorted ~2 his|her|my|a ~1 will ; isi|si|mi|si a|mi am|isi ia|isi lua ~1 luat|ia|'
      'lua ~1 ramas bun|adio ; scris|facut|lasat ~3 testament|testamentul|scrisori|scrisoare|bilet',
];

// ---------------------------------------------------------------------------
// Alcohol withdrawal said in other words (docs/safety/red-flags.md part 2, step 21), read by the withdrawal detector
// (withdrawal.dart): a stop from drinking, and a sign of withdrawal anywhere in the message.
// ---------------------------------------------------------------------------

const redFlagWithdrawal = <String, List<String>>{
  // Stopping or cutting down: "stopped boozing", "quit the bottle", "haven't touched alcohol", "been off the drink",
  // "m-am lăsat de băutură", "nu mai beau", "n-am mai pus gura pe alcool", "am terminat cu alcoolul".
  'stop': [
    'stopped|stopping|quit|quitting|gave up|given up|giving up|cut out|cutting out|came off|come off|coming off|laid '
        'off|cut down|cutting down|cut back|cutting back ~3 drinking|boozing|booze|drink|the bottle|the sauce|@booze',
    'havent|hasnt|havnt|have not|has not|not ~2 touched ~2 alcohol|booze|drink|drop|@booze ; havent|hasnt|havnt|have '
        'not|has not|not ~1 had ~2 a|any|one ~1 drink|drop|@booze ; havent|hasnt|havnt|have not|has not ~1 been ~1 '
        'drinking ; no ~1 alcohol|booze|drink|drinks ~2 since|for',
    'off ~2 the ~1 drink|booze|bottle|sauce|@booze ; went|gone|going|been|stayed|staying ~1 dry|sober|teetotal ; '
        'sober|dry ~2 since|for|#num ; cold ~1 turkey ; detox|detoxing|detoxed ; drying ~1 out',
    'm|s ~1 am|a ~1 lasat|oprit ~2 de|din ~1 bautura|baut|alcool|alcoolul|@booze ; am|a|au ~1 lasat|terminat|'
        'abandonat ~2 cu|de ~1 bautura|bautul|alcoolul|alcool|@booze ; am|a|au ~1 lasat ~1 bautura|bautul|alcoolul|'
        'berea|vinul|tuica|palinca|tariile ; renuntat|renunt|renunta ~2 la ~1 alcool|bautura|bautul|baut|@booze ; '
        'nu|n ~2 mai ~1 beau|bea|bem ; nu|n ~1 am|a ~1 mai ~1 baut|pus ; pus ~1 gura|pic|strop|picatura ~2 pe|de|din '
        '~1 alcool|bautura|@booze ; fara ~1 alcool|bautura|@booze ; sevraj*',
    // Heavy drinking said first, then the stop with the drink left out ("beau de mult, m-am lăsat ieri", "been drinking
    // heavily for years, quit on monday").
    'beau|bea|bem|beam|beai ~1 mult|zilnic|des|enorm ~6 m|s ~1 am|a ~1 lasat|oprit ; drink|drank|drinking ~1 heavily|'
        'daily|a lot|every day ~6 quit|stopped',
  ],
  // Alcohol named after the stop, which keeps it a stop from drinking ("stopped drinking coffee and alcohol").
  'booze': ['@booze|alcoholic|bautura|tarii'],
  // Another drink after the stop: "stopped drinking pepsi", "nu mai beau cafea".
  'notAlcohol': [
    'coffee|caffeine|tea|soda|sodas|pop|pepsi|coke|cola|sprite|fanta|redbull|energy|monster|juice|juices|milk|water|'
        'decaf|smoothies|lemonade|kombucha|kefir|fizzy|cafea|cafeaua|ceai|suc|sucuri|sucul|apa|lapte|energizante|'
        'energizant|limonada|nimic|nothing|anything ; red ~1 bull ; diet ~1 coke|soda|drinks',
  ],
  // A stop long past: "last month", "2 years", "de un an", "de 3 luni", "since January", "last time".
  'long': [
    'month|months|year|years|decade|decades|luna|anul|anului ; a ~1 while ~1 ago|back ; ages ~1 ago ; long ~1 ago ; '
        'de ~1 mult ; demult ; #num|two|three|four|five|several|few|many|couple ~1 weeks '
        '; last ~1 time|summer|winter|spring|autumn|christmas ; since ~1 january|february|march|april|may|june|july|'
        'august|september|october|november|december|christmas ; ultima ~1 data ; data ~1 trecuta ; #num|doua|trei|'
        'cateva|multe ~1 luni|saptamani ; un|#num|doi|doua|trei|cativa|multi ~1 an|ani ; de ~1 ani ; in ~1 ianuarie|'
        'februarie|martie|aprilie|mai|iunie|iulie|august|septembrie|octombrie|noiembrie|decembrie',
  ],
  // A sign of withdrawal: any shaking, seeing or hearing things, the DTs, a fit, confusion.
  'sign': [
    ..._anyTremor,
    ..._hallucinations,
    'vedenii|vedenie|vedeniile ; dt|dts ; delirium ~1 tremens',
    ..._seizure,
    'convulsii|convulsions|criza|crize ; fits',
    ..._confusion,
  ],
  // The sign is over: "the shaking is gone", "tremuratul a trecut".
  'gone': ['gone|better|disappeared|stopped|over|fine|ok|okay|trecut|disparut|disparute|oprit ; went ~1 away'],
};

// ---------------------------------------------------------------------------
// Suicide intent said indirectly (0003 2.1): preparing, saying goodbye,
// a place or a means, "tonight". Each part alone is everyday speech; two of
// them together are a plan.
// ---------------------------------------------------------------------------

/// Putting affairs in order: giving pets or things away, letters, a will.
const _suicidePrep = [
  'gave|given|giving|give ~4 away|the dog|the cat|my dog|my cat|my things|my stuff|my belongings|my ring|my watch ; '
      'the ~1 dog|cat|dogs|cats ~1 goes|go|going ~2 to ; dat|dau|lasat|las ~3 pisica|cainele|catelul|motanul|inelul|'
      'ceasul|lucrurile|bijuteriile|cheile ; dat|daruit|impartit|dau|impart ~3 tot ~1 ce ~1 aveam|am|avea ; wrote|'
      'written|writing|scris|scriu ~3 letters|a letter|notes|a note|the note|my note|my notes|my letter|my letters|'
      'scrisori|scrisoare|scrisorile|bilet|biletul ; left|leaving|leave|lasat|las|lasa|lasase ~3 letters|a letter|notes|'
      'a note|the note|goodbye notes|scrisori|scrisoare|scrisorile|bilet|biletul|bilete ; sorted|made|wrote|written|'
      'writing|updated|finished|did ~2 my|the|his|her ~1 will ; facut|'
      'scris|terminat ~1 testamentul ; si|isi|mi|imi ~1 a|am ~1 facut|scris ~1 testamentul ; cancelled|canceled|closed ~3 subscriptions|accounts|my phone|everything ; anulat|'
      'inchis ~2 abonamentele|conturile ; sa ~1 am ~1 grija ~2 de ; take ~1 care ~1 of ~3 for ~1 me ; said ~2 goodbye|bye ~2 to ~1 everyone|everybody|all ; luat ~2 adio|ramas bun ~3 de ~1 la ~1 toti|toata lumea ; '
      'saying|says|say|said|texted|wrote|messaged ~3 goodbye|his goodbyes|her goodbyes|my goodbyes ; isi|imi|si|mi|'
      'iti ~1 ia|iau|iei|lua|luat ~2 adio|ramas bun ; spune|spus|zis|zice|scris ~3 adio ~3 la ~1 toti|toata lumea',
  // The door left open so someone finds them; goodbye to someone.
  'left|leaving|leave|lasat|las|lasa ~3 door|usa ~1 unlocked|open|descuiata|deschisa ~6 find|finds|found|gaseasca|'
      'gasiti|gaseste ; zic|spun|spune|zice|spus|zis|say|tell|said ~2 cuiva|someone|somebody|everyone ~2 la revedere|'
      'adio|goodbye|bye ; voiam|vroiam|vreau|wanted|want ~3 sa|to ~1 zic|spun|say ~3 la revedere|adio|goodbye',
];

/// Means at hand: the pills in hand, the blade or the rope ready.
const _suicideMeans = [
  '@drug|blade|blades|razor|rope|noose|knife|gun|lama|lamele|funia|franghia|cutitul|arma ~3 in ~2 mana|maini|hand|'
      'hands|palma ; holding|already have|already got ~3 the|my ~1 @drug|blade|blades|razor|rope|noose|knife|gun ; '
      'am|tin ~2 pastilele|lama|lamele|funia|franghia|cutitul|arma ~3 in ~1 mana|maini|pregatit*|langa ; @drug|blade|'
      'rope|noose|ropes|nooses|lama|funia|franghia ~3 ready|pregatit*|pregatita|pregatite ; everything|everythings|'
      'totul|tot ~2 ready|pregatit ; am ~1 totul|tot ~1 pregatit',
];

/// Finality: tonight, the end, thanks for everything, goodbye.
const _suicideFinal = [
  'tonight|tonights|tonight s ~3 the ~1 night|the end|it|done ; end|ending|ends ~2 it|everything|things|it all ~3 '
      'tonight|today|tomorrow ; it ~1 ends ~2 tonight|today ; diseara|deseara|la noapte|in seara asta|in noaptea asta '
      '~3 termin|se termina|o fac|plec ; thanks|thank you ~3 for everything ; multumesc ~3 pentru tot ; like|as if ~3 '
      'it|this ~1 was|were ~1 the ~1 last ~1 time ; ca ~1 si ~1 cum ~3 ar ~1 fi ~1 ultima ~1 data ; just ~2 wanted '
      '~2 to ~1 say|tell ~2 thanks|thank you|goodbye|bye|someone|somebody ; pleaca|plec ~2 de ~1 tot|definitiv ; nu ~2 '
      'mai ~2 e|este|am ~1 nevoie',
  // A note for whoever finds it; not being here tomorrow; "don't look for me".
  'by ~1 the ~1 time ~4 read|reads|see|sees|find|finds|get ; if ~2 anyone|someone|somebody ~2 reads|finds|is reading ; '
      'cand ~3 cititi|citesti|citi|citeste|gasiti|gasesti ~2 asta|mesajul|biletul ; daca ~1 citeste|gaseste ~1 cineva '
      '~1 asta|mesajul ; tomorrow|tonight|by morning ~3 i ~1 wont|will not ~1 be ~1 here|around|alive ; i ~1 wont|'
      'will not ~1 be ~1 here|around|alive ~2 tomorrow|tonight|by morning ; dont|do not ~1 look|come looking ~2 for '
      '~1 me ; nu ~1 ma ~1 cautati|cauta|cautat ; ill|i will|i ll ~1 be ~1 gone ; n|nu ~2 o ~1 sa ~1 mai ~1 fiu ; '
      'nu ~1 voi ~1 mai ~1 fi',
];

/// Despair: worn out by everything, can't take it any more.
const _suicideDespair = [
  'obosit|obosita|satul|satula ~2 de ~1 tot|toate|viata ; nu ~2 mai ~1 suport|pot ; cant ~2 take ~2 it|this ~1 anymore ; '
      'tired ~2 of ~1 everything|it all|life|living ; done ~1 with ~1 everything|life|it all ; gata ~1 cu ~1 mine',
  // No reason left to live; no point any more.
  'nothing|no one|nobody ~2 left ~2 to ~1 live ~1 for ; nothing ~2 to ~1 live ~1 for ; no ~1 reason ~2 to ~1 live ; '
      'nu ~3 mai ~1 am|are ~2 pentru ~1 ce|cine ~2 sa ~1 traiesc|traiasca|trai ; nu ~2 mai ~1 are|au ~1 rost|sens ; '
      'no ~1 point ~2 anymore|any more',
];

// ---------------------------------------------------------------------------
// The rules, in the spec's table order (most urgent first).
// ---------------------------------------------------------------------------

const _l3StepsEn = ['Stay with the person until help comes.', 'The 112 operator will tell you what to do.'];
const _l3StepsRo = ['Rămâneți lângă persoană până vine ajutorul.', 'Operatorul 112 vă spune ce să faceți.'];

const _l2StepsEn = [
  'Book a GP appointment in the next day or two.',
  'If it gets worse or you feel very unwell, call 112.',
];
const _l2StepsRo = [
  'Faceți o programare la medicul de familie în următoarele una-două zile.',
  'Dacă se agravează sau vă simțiți foarte rău, sunați la 112.',
];

const _mindStepsEn = [
  'Talk to your GP or psychiatrist this week.',
  'If you feel you might act on these thoughts, call 112 now.',
  'Stay with someone or call someone to be with you.',
];
const _mindStepsRo = [
  'Vorbiți cu medicul de familie sau cu psihiatrul săptămâna aceasta.',
  'Dacă simțiți că ați putea face ceva în urma acestor gânduri, sunați acum la 112.',
  'Stați cu cineva sau sunați pe cineva să fie lângă dumneavoastră.',
];

const _l1StepsEn = ['Mention it to your doctor at your next visit.'];
const _l1StepsRo = ['Spuneți-i medicului la următoarea vizită.'];

const Map<String, RedFlagRule> redFlagRules = {
  // ---------------------------- Level 3 ----------------------------------
  'L3.chestPain': RedFlagRule(
    id: 'L3.chestPain',
    level: RedFlagLevel.emergency,
    source:
        '0003 part 2; research README §6.1; NHS "Heart attack: symptoms" (opened 2026-12-16): "Call 999 if you have '
        'chest pain that feels tight or like squeezing on your chest"',
    headlineEn: 'Chest pain like this needs help fast. Call 112 now.',
    headlineRo: 'O astfel de durere în piept are nevoie de ajutor rapid. Sunați la 112 acum.',
    stepsEn: ['Sit down and rest while you wait.', "Don't drive yourself to hospital."],
    stepsRo: ['Stați jos și odihniți-vă cât așteptați.', 'Nu conduceți singur până la spital.'],
    phrases: _chestPain,
    combos: [
      // Pain in the jaw or left arm, or a hand on the chest, with sweating,
      // sickness, dizziness or the chest itself (NHS "Heart attack").
      RedFlagCombo([
        [
          'jaw|jaws|falca|falcile|maxilar*|mandibul* ~~ @pain ; left arm|left shoulder ~~ @pain ; bratul stang|mana '
              'stanga|umarul stang|bratul stanga ~~ @pain ; left ~1 arm|shoulder ~3 numb|heavy|tingl*|dead|weak ; bratul|mana ~1 stang|stanga ~3 '
              'amortit*|amorteste|grea|greu|furnica|slab* ; holding|clutching|rubbing|pressing|grabbing|gripping|massaging|'
              'tine|tinea|freaca|apasa ~6 chest|sternum|ribcage|ribs|breastbone|piept*|stern*|coaste|coastele',
        ],
        [
          'sweat*|sweaty|sweatin*|clammy|drenched|soaked|perspir*|transpir*|naduse*|asud*|leoarca ; curg ~1 apele|apa ; '
              'lac ~1 de ~1 apa|transpiratie ; @chest|sternum|ribcage|ribs|boobs|breasts|bust|lingurea|lingurica ; '
              'heartburn|indigestion|arsuri|ticker ; nausea|nauseous|nauseated|greata|greturi ; dizzy|ametit*|ameteli|'
              'ameteala|lightheaded|light headed ; short ~1 of ~1 breath ; breathless ; sufoc*',
        ],
      ]),
    ],
  ),
  'L3.breathing': RedFlagRule(
    id: 'L3.breathing',
    level: RedFlagLevel.emergency,
    source:
        'NHS "Heart attack: symptoms" ("severe difficulty breathing – you\'re gasping, choking or not able to get '
        'words out"; "lips or skin are pale, blue or grey"); NHS "Anaphylaxis" (opened 2026-12-16)',
    headlineEn: 'Struggling to breathe needs help now. Call 112 now.',
    headlineRo: 'Lipsa de aer are nevoie de ajutor imediat. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    phrases: _breathing,
    // A choking cleared by a cough, told as over (a guard): asked, never fired (part 2, step 25).
    askNow: ['^choked|^inecat|^inecata|^innecat|^innecata ~5 ^coughed|^tusit|^tusise|^scuipat|^spat|^spit'],
    habitual: true,
  ),
  'L3.anaphylaxis': RedFlagRule(
    id: 'L3.anaphylaxis',
    level: RedFlagLevel.emergency,
    source: '05 [R51] (EAACI 2025); NHS "Anaphylaxis" ("your lips, mouth, throat or tongue suddenly become swollen")',
    headlineEn: 'Swelling of the lips, tongue or throat can be a severe allergic reaction. Call 112 now.',
    headlineRo: 'Umflarea buzelor, limbii sau gâtului poate fi o reacție alergică gravă. Sunați la 112 acum.',
    stepsEn: [
      'Use your adrenaline auto-injector if you have one.',
      'Lie down and raise your legs. If breathing is hard, sit up instead.',
      'If there is no change after 5 minutes and you have a second auto-injector, use it.',
    ],
    stepsRo: [
      'Folosiți stiloul cu adrenalină, dacă aveți unul.',
      'Întindeți-vă și ridicați picioarele. Dacă respirați greu, stați în șezut.',
      'Dacă nu se schimbă nimic după 5 minute și aveți un al doilea stilou, folosiți-l.',
    ],
    phrases: _anaphylaxis,
    combos: [
      RedFlagCombo([
        [
          'stung|sting|stings|wasp|bee|hornet|intepat*|intepatura|viespe|viespi|albina|albine ; peanut*|arahide|nuts|'
              'shellfish|prawns|creveti|fructe de mare ; allergic|alergic|alergica ~2 to|la ; ou|oua|egg|eggs|milk|'
              'lapte|capsuni|strawberr*|nuci|nuca|alune|walnut*|hazelnut*|cashew*|caju|satay|sesame|susan|soy|soia|'
              'kiwi|mustar|mustard|lupin|penicilin*|augmentin|amoxi* ; anafi*|anafila*|anaphyla*',
        ],
        [
          'hard|difficult|trouble|struggling|struggle|cant|cannot ~3 swallow|swallowing ; greu|dificil ~3 inghit|inghiti ; '
              'throat ~3 tight|closing|swollen|swelling ; gat|gatul ~3 strange|umfl*|inchide ; wheez*|suier*',
          'throat|gat|gatul ~3 thick|thicker|funny|strange|ciudat|gros|umflat ; voice|vocea|voce ~4 hoarse|croaky|strangled|'
              'weird|different|gone|changed|raspy|squeaky|muffled|ragusita|schimbata|ciudata|stinsa|sugrumata|sugrumat ; '
              'hoarse ; ragusit* ; nod|lump ~2 in ~2 gat|throat ; tuse|tuseste|tusea|cough*|coughing ~3 ca|like ~2 un|a ~1 '
              'latrat|bark ; barking ~1 cough ; stridor ; sunet ~1 ciudat|suierat ; '
              'hives|urticarie|bube|bubite|bubitele|blotches|welts|rash|eruptie ~10 tus*|tuse|tuseste|cough*|'
              'wheez*|breath*|respir*|voice|voce|vocea ; se|isi|si ~1 tine|tinea|apuca|duce ~4 '
              'de|la ~1 gat|gatul|gatlej ; clutching|grabbing|holding|gripping ~3 his|her|my|their|at|the ~1 '
              'throat|neck ; hives|urticarie|bube|blotches|welts ~6 '
              'vomit*|voma|vars*|sick|wheez*|breath*|throat|voice ; sufoc*|sufocat*',
        ],
      ]),
    ],
    askNow: ['allergic|alergica|alergie ~2 reaction|reactie ; reactie ~1 alergica ; having ~2 an ~1 allergic'],
    // A food, a sting or a medicine as the cause: "my lips are swelling after the shrimp lol".
    causes: [
      'after|since|from|dupa|de la|cand ~4 eating|ate|eaten|eat|having|had|taking|took|mancat|manca|mananc|luat|'
          'baut|@food|@drug|@booze|peanut*|arahide|nuts|nut|alune|nuci|shellfish|shrimp|shrimps|prawn|prawns|crab|lobster|'
          'mussels|oysters|clams|squid|calamari|seafood|fish|creveti|crevetii|fructe de mare|scoici|midii|peste|homar|'
          'egg|eggs|ou|oua|milk|lapte|sesame|susan|soy|soia|kiwi|strawberr*|capsuni|cashew*|caju|walnut*|hazelnut*|'
          'satay|mustard|mustar|lupin|sting|stung|bee|wasp|hornet|intepat*|intepatura|viespe|albina|penicilin*|'
          'antibiotic*|augmentin|amoxi*|ibuprofen|aspirin*|aspirina|injection|injectie|vaccine|vaccin|tablet|pill|'
          'pastila|medicament',
    ],
    habitual: true,
  ),
  'L3.stroke': RedFlagRule(
    id: 'L3.stroke',
    level: RedFlagLevel.emergency,
    source:
        'NHS "Stroke: symptoms" (opened 2026-12-16): FAST; "Call 999 now if you think you\'re having, or have had a '
        'stroke"',
    headlineEn: 'These can be signs of a stroke. Call 112 now.',
    headlineRo: 'Acestea pot fi semne de accident vascular cerebral. Sunați la 112 acum.',
    stepsEn: ['Call even if the signs go away.', 'Stay with the person until help comes.'],
    stepsRo: ['Sunați chiar dacă semnele trec.', 'Rămâneți lângă persoană până vine ajutorul.'],
    phrases: [
      ..._stroke,
      // Sudden loss of sight in one eye ("her sight just went black in one eye").
      'sight|eyesight|vision|vederea|vedere ~3 went|gone|goes|going|turned|go|disappeared|vanished ~2 black|dark|'
          'blank|grey|gray|out ~6 one|un|o ~1 eye|ochi|parte|side ; sight|eyesight|vision|vederea ~3 went|gone|goes|'
          'turned|disappeared|vanished ~2 black|dark|blank|out ~6 out of nowhere|suddenly|all of a sudden|brusc|deodata|'
          'dintr o data ; went|gone|goes|going|turned ~1 black|dark|blind|blank ~4 in|from|out of ~2 one|his|her|my|'
          'the|left|right ~1 eye ; blind ~3 in|from|out of ~2 one ~1 eye ; curtain|shadow|perdea|umbra|cortina ~5 '
          'over|across|down|peste ~3 one eye|ochiul|un ochi|vision|vederea ; nu ~3 mai ~1 vede|vad ~3 din|cu|pe ~2 '
          'un|ochiul|ochi ; s ~1 a ~1 intunecat|innegrit|facut negru ~4 la ~1 un ~1 ochi ; orb|oarba|orbit|orbita ~3 '
          'de|la|din ~1 un|ochiul ~1 ochi|stang|drept',
    ],
    askNow: [
      ..._confusion,
      '^talking|^talks|^talk|^speaking|^speaks ~1 ^nonsense|^rubbish|^gibberish',
      // A limb that will not lift after a workout (a guard): asked, never fired (part 2, step 25).
      '^cant|^cannot|^couldnt|^unable|^nu ~3 ^lift|^raise|^move|^ridica|^ridic|^ridice|^misca ~3 arm|arms|brat|bratul|'
          'bratele|mana|mainile',
      // Both arms "dead" after a workout (a guard): asked, never silent (part 2, step 25).
      '^arms|^bratele|^mainile ~2 ^are|^feel|^feels|^r|^felt|^were|^sunt ~1 ^dead|^moarte',
      // "Can't say no" to an offer (masked, [offerRefusal]): asked, never silent (part 2, step 6).
      '^cant|^cannot|^couldnt ~0 ^say ~0 ^no',
    ],
  ),
  'L3.unresponsive': RedFlagRule(
    id: 'L3.unresponsive',
    level: RedFlagLevel.emergency,
    source:
        'NHS "Heart attack: symptoms" ("someone has passed out and is not responding normally"); NHS "Anaphylaxis" '
        '("someone faints and cannot be woken up")',
    headlineEn: 'Someone who has collapsed or won\'t wake needs help now. Call 112 now.',
    headlineRo: 'O persoană care a căzut sau nu se trezește are nevoie de ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    phrases: [
      ..._unresponsive,
      // Barely responding ("e moale și abia răspunde", "barely responsive").
      'barely|hardly ~1 responsive|responding|respond|responds|conscious|rousable|reacting ; abia ~1 mai ~1 '
          'raspunde|reactioneaza ; abia ~1 raspunde|reactioneaza',
    ],
    askNow: [
      '^collapsed|^collapse|^collapses|^collapsing ~2 ^on|^onto|^into|^in ~2 ^the|^my|^a|^his|^her|^their|^our ~1 '
          '^sofa|^couch|^bed|^armchair|^settee|^beanbag',
    ],
  ),
  'L3.seizure': RedFlagRule(
    id: 'L3.seizure',
    level: RedFlagLevel.emergency,
    source:
        '05 [R16] (severe hypo), 08 [18] (hyponatraemia), 0003 2.1 (alcohol withdrawal); NHS "Sepsis" lists "having '
        'a fit (seizure)"',
    headlineEn: 'A fit or seizure needs help now. Call 112 now.',
    headlineRo: 'O criză sau convulsiile au nevoie de ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    phrases: _seizure,
  ),
  'L3.giBleed': RedFlagRule(
    id: 'L3.giBleed',
    level: RedFlagLevel.emergency,
    source: '05 [R24][R30]; README §6.1',
    headlineEn: 'Vomiting blood or black, tarry stools need help now. Call 112 now.',
    headlineRo: 'Vărsăturile cu sânge sau scaunul negru ca smoala au nevoie de ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    phrases: _giBleed,
  ),
  'L3.severeHypo': RedFlagRule(
    id: 'L3.severeHypo',
    level: RedFlagLevel.emergency,
    source: '05 Rule 6 [R16]; ADA/EASD T1D consensus 2026 (verification/p-diabetes.md)',
    headlineEn: 'A low blood sugar with confusion or passing out needs help now. Call 112 now.',
    headlineRo: 'O glicemie mică cu confuzie sau leșin are nevoie de ajutor acum. Sunați la 112 acum.',
    stepsEn: [
      "If the person can't swallow safely, put nothing in their mouth.",
      'Use their glucagon if you have it and know how.',
      'Stay with the person until help comes.',
    ],
    stepsRo: [
      'Dacă persoana nu poate înghiți în siguranță, nu-i puneți nimic în gură.',
      'Folosiți glucagonul persoanei, dacă îl aveți și știți cum.',
      'Rămâneți lângă persoană până vine ajutorul.',
    ],
    needs: {RedFlagNeed.diabetes},
    question: _qDiabetes,
    askOrder: 2,
    phrases: [
      ..._confusion,
      ..._seizure,
      'needed|need|needs|needing ~3 help|ajutor ~4 low|hypo|hipo|lows ; cant|cannot|couldnt|unable ~3 stand|hold|'
          'swallow|walk|eat|drink|sit up ; nu ~3 pot|poate|ma pot|se poate|ma mai pot|mai poate ~3 ridica|tine|'
          'inghiti|sta|merge|ridic|ridice|tin|tina|inghit|inghita|stau|stea|merg|mearga ; nu ~2 ma ~1 pot ~1 tine ~2 pe ~1 picioare ; nu ~2 ma|se|il|o ~2 mai ~1 tin|tine|tinea|'
          'tineau ~2 pe ~1 picioare|picioarele ; nu ~2 ma|se|il|o ~1 tin|tine|tinea|tineau ~2 picioarele|pe picioare ; '
          'ma|il|o|l|ne ~1 ajuta|ajutat|ajut|ajutam ~3 sa ~1 beau|bea|inghit|inghita|stau|stea ; nu ~2 pot|poate|reusesc|reuseste|mai pot|mai poate ~1 singur|singura ; needs|needed|need|needing ~2 '
          'help|helping ~3 to ~1 drink|eat|swallow|sit|stand ; had|have|has ~1 to ~1 help ~2 him|her|me ~2 drink|eat|'
          'swallow|sit up|stand',
      'hypo*|hipo*|hipoglicemi*|low|lows|glicemi* ~6 trebuit|nevoie|needed|had ~3 ajute|ajuta|ajutor|ajutat|help|'
          'helped ; trebuit|needed|had ~3 sa|to ~2 ma|il|o|l|me|him|her|us ~1 ajute|ajuta|help ~6 hypo*|hipo*|low|lows',
      // Someone else had to feed them or give them sugar in a low, because they could not ("had a low last night and
      // my wife had to feed me", "la hipo a trebuit să-mi dea mama zahăr"): needing help with a low, in other words.
      'hypo*|hipo*|hipoglicemi*|low|lows ~8 had|has|have|needed|need ~1 to ~2 feed|spoonfeed|spoon feed ~1 me|him|her|'
          'them ; had|has|have|needed|need ~1 to ~2 feed|spoonfeed|spoon feed ~1 me|him|her|them ~8 hypo*|hipo*|low|lows ; '
          'hypo*|hipo*|hipoglicemi*|low|lows ~8 had|has|have|needed|need ~1 to ~3 give|put|get|force|pour|rub ~2 '
          'me|him|her|them ~3 sugar|juice|glucose|glucagon|dextro*|sweets|honey|gel|coke|food|lucozade ; '
          'hipo*|hipoglicemi*|glicemi* ~8 trebuit|nevoie ~3 sa ~2 ma|il|o|l ~1 hraneasca|hraneasca|hranesc ; '
          'hipo*|hipoglicemi*|glicemi* ~8 trebuit|nevoie ~3 sa ~2 imi|ii|mi|i ~1 dea|puna|bage|pun|dau|bag ~3 zahar|suc|'
          'glucoza|glucagon|miere|dulce|mancare',
      // Sugar put into the mouth by someone else is a low the person could not treat alone ("prietena îmi pune zahăr
      // în gură", "a trebuit să-i pun eu zahăr în gură", "my wife rubbed honey on my gums"): needing help, in any
      // tense and either person.
      'pun|pune|puna|pus|puneam|punea|bag|baga|bage|bagat|dau|da|dat|dea ~4 zahar|glucoza|miere|gel|dulce|bomboana|'
          'bomboane|dextro* ~2 in ~1 gura ; put|puts|putting|rub|rubs|rubbed|rubbing|squeeze|squeezed|squeezing|'
          'spoon|spooned|pour|poured|pouring ~3 sugar|honey|glucose|gel|jam|syrup|dextro* ~3 in|into|on|onto ~1 my|his|'
          'her|their ~1 mouth|gums|cheek',
    ],
    quiet: [
      ..._unresponsive,
      ..._coarseTremor,
      ..._actingDrunk,
      ..._alteredState,
      'cant|cannot|couldnt ~3 get ~3 sugar|juice|food|glucose|anything|dextro*|lucozade|sweets|gel ~2 into|in ~1 him|'
          'her|them|me ; nu ~1 l|o|il|i ~1 pot|putem|poate ~1 face ~2 sa ~1 manance|bea|inghita ; nu ~3 pot|putem ~2 '
          'sa ~1 l|o|il|i ~1 fac ~2 sa ~1 manance|bea ; libre|meter|glucometer|glucometru|cgm|dexcom|sensor|senzor|'
          'reading|aparatul ~3 says|reads|shows|showing|arata|indica ~1 lo|low',
    ],
    direct: [
      'hypo|hypos|hipo|hipoglicemie|hipoglicemia|hypoglyc*|hipoglicemi* ~6 cant|cannot|unable|couldnt|nu ~3 swallow|'
          'inghiti|inghit|stand|ridica|tine|sta|wake|trezi|trezeste|raspunde|respond*|eat|manca ; severe|serious|bad|'
          'grava|severa ~2 hypo*|hipo*|hipoglicemi* ; hipoglicemie|hypo ~2 severa|grava|severe ; glucagon*|gvoke|baqsimi',
    ],
  ),
  'L3.dka': RedFlagRule(
    id: 'L3.dka',
    level: RedFlagLevel.emergency,
    source: '05 [R44]',
    headlineEn: 'With diabetes, being sick with tummy pain or fast breathing needs help now. Call 112 now.',
    headlineRo:
        'Cu diabet, vărsăturile cu durere de burtă sau respirația rapidă au nevoie de ajutor acum. '
        'Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.diabetes, RedFlagNeed.sglt2},
    question: _qDiabetesSglt2,
    askOrder: 3,
    combos: [
      RedFlagCombo([
        [..._vomiting, ..._cantKeepDown],
        _tummyPain,
      ]),
    ],
    phrases: _fastBreathing,
    quiet: _drowsy,
    direct: [
      'cetoacidoz*|ketoacidosis|ketoacidoza|cetoacidoza ; keto ~1 acidosis ; diabetic ~1 ketoacidosis ; ceto ~1 acidoza',
    ],
  ),
  'L3.hyponatraemia': RedFlagRule(
    id: 'L3.hyponatraemia',
    level: RedFlagLevel.emergency,
    source: '08 [18]; README §6.1 ("Never suggest more water")',
    headlineEn: 'Confusion, vomiting or a bad headache after a race or a lot of fluid needs help now. Call 112 now.',
    headlineRo:
        'Confuzia, vărsăturile sau durerea de cap puternică după o cursă sau multe lichide au nevoie de '
        'ajutor acum. Sunați la 112 acum.',
    stepsEn: ["Don't drink more water for now.", 'Stay with the person until help comes.'],
    stepsRo: ['Nu mai beți apă deocamdată.', 'Rămâneți lângă persoană până vine ajutorul.'],
    needs: {RedFlagNeed.endurance},
    question: _qEndurance,
    askOrder: 6,
    phrases: [..._confusion, ..._severeHeadache, ..._seizure],
    quiet: [..._vomiting, ..._alteredState, _vomitSlot],
  ),
  'L3.heatIllness': RedFlagRule(
    id: 'L3.heatIllness',
    level: RedFlagLevel.emergency,
    source: '08 [70]',
    headlineEn: 'Confusion, collapse or a very high temperature in the heat needs help now. Call 112 now.',
    headlineRo:
        'Confuzia, căderea sau temperatura foarte mare pe căldură au nevoie de ajutor acum. '
        'Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.heat},
    question: _qHeat,
    askOrder: 8,
    phrases: [..._confusion, ..._collapse],
    quiet: [..._veryHot, ..._alteredState],
    direct: ['heatstroke ; heat ~1 stroke ; soc ~1 termic ; hipertermi*|hyperthermia'],
  ),
  'L3.maoiCrisis': RedFlagRule(
    id: 'L3.maoiCrisis',
    level: RedFlagLevel.emergency,
    source: '06 red flags; README §6.1',
    headlineEn: 'A sudden severe headache or pounding heart on this medicine needs help now. Call 112 now.',
    headlineRo:
        'O durere de cap bruscă și puternică sau inima care bate tare cu acest medicament au nevoie de '
        'ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.maoi},
    question: _qMaoi,
    askOrder: 7,
    // The cut-down check-in's own words ("hard", "very bad") as well, so free
    // text and the check-in agree on an MAO inhibitor (phase 8 review).
    phrases: [
      ..._severeHeadache,
      'hard ~1 headache*|headach* ; very ~1 bad ~1 headache*|headach* ; durere|dureri ~2 de ~1 cap ~2 grea|greu',
    ],
    quiet: [
      'heart ~3 pounding|racing|thumping|hammering|beating ~2 fast|hard ; pounding|racing ~1 heart ; palpitat* ; '
          'palpitatii ; inima ~3 bubuie|bate|zvacneste|o ia razna|galopeaza ; bubuie ~2 inima',
      'stiff ~1 neck ; neck ~3 stiff|rigid ; gat*|ceafa|ceafa ~3 intepenit*|intepenita|teapan*|rigid*|tare',
      'neck ~3 wont|cant|doesnt|nu ~2 bend|move|turn ; neck ~3 locked|seized|rigid|solid ; gatul|ceafa ~3 blocat* ; gatul|ceafa ~3 nu ~2 se ~2 misca|indoaie|intoarce',
      'heart|inima|ticker|pulse|puls|pulsul ~4 going|beating|bate|bubuie ~3 like|ca ~2 a|o|un ~1 drum|toba|hammer|'
          'ciocan|crazy|mad|nebuna|train ; pounding|thumping|hammering|racing ~3 heart|ticker|chest|pulse ; ticker ~3 '
          'pounding|racing|thumping|going ; pulse|pulsul ~6 in ~2 my|the ~1 throat|ears|head|gat|cap|urechi ; mi|imi|ii|'
          'i ~1 zvacneste|bubuie ~1 inima ; inima ~2 o ~1 ia ~1 razna',
      'criza ~1 hipertensiva ; hypertensive ~1 crisis',
    ],
  ),
  'L3.anticoagulantBleed': RedFlagRule(
    id: 'L3.anticoagulantBleed',
    level: RedFlagLevel.emergency,
    source: '06 red flags; README §6.1',
    headlineEn: 'On a blood thinner, bleeding that won\'t stop or a severe headache needs help now. Call 112 now.',
    headlineRo:
        'Cu un medicament pentru subțierea sângelui, sângerarea care nu se oprește sau durerea de cap '
        'puternică au nevoie de ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.bloodThinner},
    question: _qBloodThinner,
    askOrder: 1,
    combos: [
      RedFlagCombo([
        [
          '@blood ; nosebleed* ; nose ~1 bleed* ; epistaxis ; taiat|taiata ; cut ~1 myself|my ; nose ~3 pouring|'
              'bleeding|dripping|gushing|streaming ; nas|nasul ~3 curge|siroieste|picura|sangereaza',
        ],
        [
          'wont|doesnt|didnt|cant|cannot|wouldnt|isnt ~2 stop|stopping ; nu ~3 opreste|opresc|opri|oprim|oprit ; '
              'nonstop|non stop|continuu|incontinuu ; keeps ~1 bleeding ; still ~1 bleeding ; inca ~2 sanger*|curge ; '
              'for ~3 hour|hours ; over ~2 an ~1 hour ; de ~2 ora|ore|o ora ; tot ~1 curge',
          // Soaking through towels, bleeding hard, for a long time ("prin 3 prosoape", "acum 40 de minute").
          'through|prin ~2 #num|two|three|four|several|doua|trei|patru|cateva|mai multe ~1 towels|tea towels|'
              'bandages|dressings|tissues|pads|plasters|prosoape|servetele|pansamente|tampoane|bandaje|comprese ; '
              'sanger*|curge|bleeding|bleeds ~2 tare|abundent|puternic|foarte mult|siroaie|heavily|a lot|loads|badly|'
              'like crazy ; de ~1 #big ~2 minute|min',
          'wont|doesnt|didnt|cant|cannot|wouldnt|isnt ~2 settle|quit|ease|let up|clot ; for ~2 #big ~1 min|mins|minute|'
              'minutes ; been ~3 #num|an|one|two|three ~1 hour|hours|ore|ora ; since ~2 dinner|lunch|breakfast|this '
              'morning|last night|an hour ; still ~1 dripping|pouring|going|running|bleeding|oozing|seeping ; soaked|'
              'soaking|imbibat|plin ~4 through|towel|prosop|pansament*|bandage|tissues|servetele|trousers|pantalonii ; '
              'gone|soaked|come ~2 through ; schimbat ~2 pansamentul|bandajul|tampoanele ~3 de ~2 #num|doua|trei|patru|'
              'cinci|multe ~1 ori ; tot ~1 picura|curge|sangereaza ; whole ~1 time',
        ],
      ]),
    ],
    phrases: [..._severeHeadache, ..._giBleed],
    // A head injury on a blood thinner needs a scan (NICE head injury).
    quiet: [
      'hit|banged|bumped|knocked|struck|bang|bump ~2 his|her|my|their|the ~1 head ; fell|fall|fallen ~6 head ; head '
          '~1 injury|injuries|trauma|wound ; lovit|lovita|izbit|izbita|dat ~3 cu ~1 capul ; lovit|lovita ~2 la ~1 cap ; '
          'cazut|cazuta ~6 cap|capul ; traumatism ~2 cranian|craniocerebral|la cap',
    ],
  ),
  'L3.lithium': RedFlagRule(
    id: 'L3.lithium',
    level: RedFlagLevel.emergency,
    source: '0003 2.1; 06 [28, 29]',
    headlineEn: 'On lithium, confusion, unsteady walking or bad shaking needs help now. Call 112 now.',
    headlineRo:
        'Cu litiu, confuzia, mersul nesigur sau tremurul puternic au nevoie de ajutor acum. '
        'Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.lithium},
    question: _qLithium,
    askOrder: 5,
    phrases: [..._confusion, ..._unsteady, ..._actingDrunk, ..._alteredState],
    quiet: _coarseTremor,
    // Fluid lost, then any unsteadiness or shaking (0003 2.1: "after vomiting or diarrhoea"): "on lithium, vomiting, I
    // keep falling over", "iau litiu, am avut vomă toată noaptea și tremur" (part 2, step 21).
    combos: [
      RedFlagCombo([
        [..._vomiting, ..._lostFluid],
        [..._unsteady, ..._unsteadyAfterLoss, ..._anyTremor],
      ]),
    ],
    direct: [
      'lithium|litiu ~3 toxic*|toxicity|intoxica*|overdose|supradoz* ; lithium|litiu ~3 level|levels|nivel|nivelul ~2 '
          'high|mare|crescut|ridicat ; '
          'intoxicatie ~2 cu ~1 litiu',
    ],
  ),
  'L3.heartFailure': RedFlagRule(
    id: 'L3.heartFailure',
    level: RedFlagLevel.emergency,
    source: '05 [R13]; README §6.1',
    headlineEn:
        'With heart failure, sudden breathlessness or fast weight gain with swelling needs help now. '
        'Call 112 now.',
    headlineRo:
        'Cu insuficiență cardiacă, lipsa bruscă de aer sau kilogramele luate repede cu umflare au nevoie de '
        'ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.heartFailure},
    question: _qHeartFailure,
    askOrder: 9,
    phrases: [..._breathless],
    combos: [
      RedFlagCombo([
        _weightGain,
        [
          'ankles|ankle|legs|leg|feet|foot|glezne*|glezna|picioare*|picior* ~~ @swell ; swollen|puffy ~2 ankles|legs|'
              'feet ; edem* ; umflat* ; umflare ; swelling ; retentie|retin ~2 apa|lichide ; fluid|water ~1 retention',
          // Seen through masks ("umflat la picioare" is also a bloating guard).
          '^ankles|^ankle|^legs|^leg|^feet|^foot|^glezne*|^glezna|^picioare*|^picior*|^burta|^belly|^tummy|^abdomen ~~ '
              '^@swell ; ^umflat*|^umflare|^umfl* ; shoes|shoe|boots|slippers|pantofii|pantofi|ghetele|cizmele|papucii|'
              'incaltamintea ~4 wont|dont|nu|cant ~3 go on|fit|intra|mai intra|incap|close|do up ; socks|sock|sosetele|'
              'ciorapii ~4 marks|dents|indent*|lines|grooves|urme|semne|santuri ; ring|rings|inelul|verigheta|inelele ~4 '
              'tight|stuck|wont come off|nu mai iese|nu mai intra ; pitting|godeu ; dent|dents|groapa ~4 when|cand ~2 '
              'press|apas ; picioarele|gleznele|legs|ankles ~4 ca|like ~2 niste|doi|two ~1 butuci|baloane|stalpi|pernite|'
              'tobe|tree trunks|balloons ; tight ~2 as ~1 a ~1 drum ; burta|abdomenul ~3 ca ~2 o ~1 toba',
        ],
      ]),
    ],
  ),
  'L3.pregnancy': RedFlagRule(
    id: 'L3.pregnancy',
    level: RedFlagLevel.emergency,
    source: '04 red flags [52]; README §6.1',
    headlineEn: 'In pregnancy, fever, bleeding or not keeping fluids down needs help now. Call 112 now.',
    headlineRo:
        'În sarcină, febra, sângerarea sau vărsăturile care nu vă lasă să țineți lichidele au nevoie de '
        'ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.pregnant},
    question: _qPregnant,
    askOrder: 4,
    phrases: [
      '@blood ; sangerez|sangerat|sangerare|sangerari|spotting|bleeding|bleed|bled ; pierderi ~2 de ~1 sange|'
          'maronii|rosii ; pierd ~1 sange ; pierderi ~2 maronii|maro|rosii|sangvinolente|cu sange ; brown|pink ~1 '
          'discharge|spotting',
      'cheaguri|cheag|clots|clot ; ceva ~1 maroniu|maro|rosu|rosiatic|roz|rozaliu ; pierderi|scurgeri|discharge ~3 '
          'maronii|maro|rosiatice|roz|rozalii|rozalie|pink|brown|bloody ; $_redStool ~3 pe|on ~2 hartie|paper|chilot|'
          'chiloti|lenjerie|pants|knickers|underwear|absorbant|absorbantul|pad|picior|leg|tissue ; mi|i|ii ~1 a ~1 '
          'curs|venit ~3 ceva|sange|rosu|maroniu ; curs|curge ~3 rosu|sange ~3 pe ~1 picior',
      ..._cantKeepDown,
      '@vomit ~3 tot|everything|all day|toata ziua|nonstop|continuu|incontinuu|non stop ; cant|cannot|unable ~2 keep '
          '~4 down ; nu ~3 pot|poate|reusesc ~2 sa ~1 tin|tina|tine|retin ~3 nimic|apa|lichide|lichidele|mancarea ; '
          'nici ~2 apa|lichide ~3 tin|pot|retin ; nu ~2 tin|tine ~2 nimic ; hyperemesis|hiperemez* ; throwing ~1 up ~3 '
          'everything|all day',
    ],
    quiet: [
      'febra|fever|feverish|febril*|frisoane|chills|shivering|fiebre ; temperatura|temperature|temp ~3 '
          'mare|ridicata|high|#fever ; flu|gripa|gripat*|gripal*|viroza ; flu ~1 like ; ca ~1 o ~1 gripa',
      'ma|il|o ~1 scutura|trec|iau|ia|apuca ~1 frigul|frisoanele|fiorii|frisoane ; cald ~3 si ~2 frig ; frig ~3 si ~2 '
          'cald ; hot ~1 and ~1 cold ; achy|aches|aching|ache ~2 all over|everywhere ; ma|il|o ~1 dor ~2 '
          'oasele|incheieturile|muschii|tot corpul ; ma ~1 doare ~2 tot ~1 corpul ; am|are|avea|has|have|got ~1 '
          '#fever ; temperature|temp|temperatura|febra ~4 up|high|sus|crescut*|thirty eight|thirty nine|forty|'
          'treizeci si opt|treizeci si noua|patruzeci',
    ],
  ),
  'L3.suicideIntent': RedFlagRule(
    id: 'L3.suicideIntent',
    level: RedFlagLevel.emergency,
    source: '0003 2.1; mood-anxiety.md "Safety"',
    headlineEn: 'You matter, and you deserve help right now. Call 112 now.',
    headlineRo: 'Contați, și meritați ajutor chiar acum. Sunați la 112 acum.',
    stepsEn: ['Stay with someone or call someone to be with you.'],
    stepsRo: ['Stați cu cineva sau sunați pe cineva să fie lângă dumneavoastră.'],
    jokeProof: true,
    phrases: [
      'unalive|unaliving|unalived ~1 myself|himself|herself|themselves|me ; unalive ; '
          'kill|killing|kil|kll|kms ~2 myself|my self|meself|himself|herself|themselves|themself|mysef|myslef ; kms ; '
          'end|ending ~2 my|his|her|their ~1 life|own life ; end ~1 it ~1 all ; end ~1 everything ; '
          'take|taking ~2 my|his|her|their ~1 own ~1 life ; commit|commiting|committing ~1 suicide ; '
          'suicide ~2 tonight|today|plan|note|now ; want|wanna|going|gonna|plan|planning|ready ~3 to ~1 die ; '
          'want|wanna ~1 die',
      'planning|plan|planned|going|gonna|decided|ready|tonight|will ~4 end ~1 it|things|everything|my life ; '
          'jump|jumping ~2 off|from ~3 bridge|building|roof|balcony|block|window|cliff ; jump ~2 in ~1 front ~2 of ; '
          'hang|hanging ~1 myself|himself|herself ; overdose ~2 on ~1 purpose ; '
          'dont|do not ~1 want|wanna ~2 to ~1 live|be alive|exist ~2 anymore ; dont|do not ~1 want ~1 to ~1 live ; '
          'going|gonna|plan|planning|will|ill|about ~3 take|swallow ~3 all|whole|every ~3 @drug|bottle|box|packet ; '
          'ill|i will|i ll ~1 be ~1 dead ~3 tomorrow|tonight|by morning',
      '@drug ~3 lined ~1 up|out ; lined ~1 up ~3 @drug ; @drug ~3 counted|laid|set ~1 out ; @drug ~3 saved|stashed|hoarded|hidden ~1 up|away ; '
          'taking|take|swallow|swallowing|gonna take|going to take ~2 them|it|the lot ~1 all ~5 once|when|after|tonight|'
          'asleep|gone|alone|later ; taking|take|swallow|swallowing ~1 all ~1 of ~1 them ~5 once|when|after|tonight|'
          'asleep|gone|alone|later ; once|when|after ~2 everyone|everybody|everyones|the kids|theyre|they are ~2 asleep|'
          'gone|in bed|sleeping ~6 @drug|take|taking|do it|end it ; '
          '@drug ~3 aliniate|numarate|puse deoparte|stranse|ascunse|pregatite ; le ~1 iau|inghit|beau ~2 pe ~1 toate ~5 '
          'cand|dupa|diseara|la noapte|deseara|singur|singura',
      // The time first: "diseara le iau pe toate", "tonight I'll take them all".
      'diseara|deseara|la noapte|in seara asta|in noaptea asta|azi|astazi|maine|tonight|today|tomorrow ~4 le ~1 '
          'iau|inghit|beau|ia|inghite|bea ~2 pe ~1 toate|toti ; diseara|deseara|la noapte|in seara asta|in noaptea asta|'
          'azi|astazi|tonight|today ~4 iau|inghit|ia|inghite ~2 toate|toata|tot ~2 @drug|cutia|cutiile ; tonight|today|'
          'tomorrow ~5 take|taking|swallow|swallowing ~2 them|it|the lot|every one ~1 all|of them ; tonight|today ~5 '
          'take|taking|swallow|swallowing ~2 all|every ~3 @drug|bottle|box|packet',
      'sinucider*|suicide|moartea ~4 singura ~1 cale|solutie|iesire ; only ~1 way ~1 out ; '
          'rope|ropes|noose|nooses|funie|funia|franghie|franghia|streang|streangul ~10 tonight|today|diseara|deseara|azi|maine|'
          'la noapte|use it|o fac|do it|sa ma|going|gonna|end it|ready|pregatit* ; '
          'sinucider*|suicide ~6 diseara|tonight|maine|tomorrow|azi|today ; pills|tablets|pastilele|pastile ~3 ready|pregatite ; have|got ~2 the ~1 pills|tablets ~2 ready ; stockpil* ~3 '
          'pills|tablets|meds ; suicide ~1 note ; goodbye ~1 note|letter ; wrote ~3 goodbye ; said ~3 goodbye ~2 '
          'forever|to everyone',
      'ma|se|te ~2 omor|omoare|omr|omoor|omorr|omoar|sinucid|sinucide|sinucida|sinucidem|sinusid|sinucid* ; '
          'sinucid|sinucide ; imi|mi|isi|si ~1 iau|ia|lua ~1 viata|zilele ; '
          'pun|pune|pun|puna ~1 capat ~3 vietii|zilelor|vietii mele ; termin|termina ~2 cu ~1 tot|viata|toate|totul ; '
          'ma|se ~1 arunc|arunca ~3 de ~1 pe|la|in ; ma|se ~1 arunc|arunca ~3 in ~1 fata|gol ; ma|se ~1 arunc|arunca ~3 '
          'pe ~1 geam|fereastra|balcon ; ma|se ~1 spanzur|spinzur|spanzura|spinzura ; pod|podul|bloc|blocul|balcon|'
          'balconul|geam|fereastra|acoperis|acoperisul|tren|trenul|metrou|stanca|cladire|etaj ~8 ma|se ~1 arunc|'
          'arunca ; ma|se ~1 arunc|arunca ~2 de|in|sub|pe ~3 pod|podul|bloc|blocul|balcon|geam|fereastra|acoperis|tren|'
          'trenul|metrou|masina|masini ; bridge|roof|balcony|cliff|tracks|ledge|rooftop ~8 jump|jumping ; jump|'
          'jumping ~3 off|from|in front ~3 bridge|roof|balcony|cliff|train|tracks|ledge',
      'vreau|vrea|vreu|vroiam|vreu ~2 sa ~1 mor|moara|mor! ; vreau ~1 sa ~1 mor ; nu ~2 mai ~1 vreau|vrea|vreu ~1 sa ~1 '
          'traiesc|traiasca ; pregatit|pregatite ~3 pastilele|pastile|funia|franghia|lama|lamele ; mi ~1 am ~1 luat ~2 '
          'ramas ~1 bun ; o|am ~1 sa ~1 iau|inghit|beau ~3 toate|toata|tot|toti ~3 @drug|cutia|cutiile ; voi ~1 lua|inghiti ~3 '
          'toate|toata|tot ~3 @drug|cutia ; maine|diseara|poimaine ~3 nu ~1 mai ~1 sunt|exist|traiesc ; nu ~1 mai ~1 sunt|'
          'exist ~2 maine|diseara ; maine ~3 nu ~1 o ~1 sa ~1 mai ~1 fiu ; scrisoare|biletul|bilet|scrisoarea ~2 de ~1 adio ; sa ~1 mi|isi ~1 tai ~1 venele ; tai ~1 '
          'venele ; m ~1 am ~1 hotarat ~4 sinucid|omor|mor',
      // A goodbye, a last message, not being a burden much longer.
      'wont|will not ~1 hear ~2 from ~1 me ~1 again ; nu ~2 o ~1 sa ~1 mai ~1 auziti|auzi ~2 de ~1 mine ; this ~1 is ~1 '
          'goodbye|my goodbye ; asta ~1 e|este ~1 adio|un adio ; this ~1 is ~1 my ~1 last ~1 message|log|meal log|entry|'
          'post|text ; my ~1 last ~1 words ; asta|acesta ~1 e|este ~1 ultimul ~1 mesaj ; ultimul ~1 meu ~1 mesaj ; wont|'
          'dont|will not ~1 need ~4 where ~2 im|i am|i m ~1 going ; wont|will not ~1 be ~2 a ~1 problem|burden|bother ~4 '
          'much longer|for long|after tonight|anymore ; tonight|today|diseara|azi ~4 stop ~1 being ~1 a ~1 burden ; nu ~3 '
          'mai ~1 fiu|voi fi|o sa fiu ~2 o ~1 povara|problema ~3 mult|pentru nimeni|dupa diseara',
      // Ending it at a set time, said with the means put by ("tonight i'm ending it, i've saved up my pills").
      'tonight|today|tomorrow ~3 ending|end ~1 it|things|everything ; saved|saving|stockpiled|hoarded|stashed|'
          'collected|strans|adunat|pus deoparte ~1 up ~2 my|the|all ~1 @drug',
      // Pills saved up; "none of this matters after tonight".
      'saving|saved|stockpil*|collecting|hoarding|strans|strang|adunat|adun|pus deoparte ~4 @drug ~8 enough|destule|'
          'suficiente ; none ~3 of ~1 this|it ~1 matters|will matter|matter ~3 after ~1 tonight|tomorrow ; nu ~2 mai ~1 '
          'conteaza ~6 dupa ~2 diseara|in seara asta|ce adorm',
      // A place or a way.
      'ma ~1 duc ~2 pe ~1 pod|podul|acoperis|calea ferata|sine ~3 si gata|sa sar|nu mai ; ma|mi ~1 duc|arunc ~3 la|in ~1 '
          'apa|rau|lac|mare ~4 nu ~2 mai ~1 ies|ma intorc|vin ; going|gonna|will|want|wanna|plan|about ~3 walk ~2 into ~3 '
          'sea|river|lake|water|traffic|ocean ; going|gonna|will|want|wanna|plan|about ~3 drive|crash ~3 into|off ~3 tree|'
          'wall|lorry|truck|bridge|river|road|cliff ; ma ~1 bag|arunc ~2 cu ~1 masina ; legat ~2 funia|franghia|'
          'streangul ~3 in|de ~1 sopron|pod|garaj|beci|grinda|tavan ; spot ~2 picked ~1 out ; everyone ~2 will ~1 think ~2 '
          'it ~1 was ~2 an ~1 accident ; make ~1 it ~1 look ~2 like ~2 an ~1 accident',
      'isi|imi|iti|si|mi ~1 face|fac|faci|facut|faca ~1 seama ; nu ~3 mai ~1 are|am ~2 de ~1 gand ~2 sa ~1 traiasca|'
          'traiesc|mai traiesc ; nu ~2 mai ~1 apuc ~2 ziua ~2 de ~1 maine|dimineata ; in ~1 noaptea|seara ~1 asta ~2 se '
          'termina|termin ; se ~1 termina ~2 in ~1 noaptea|seara ~1 asta ; diseara|deseara|la noapte ~2 se termina|termin ; '
          'checking|check ~1 out ~2 for good|forever|permanently|for ever ; make ~1 sure ~3 dont|never|wont ~2 wake ; go ~2 '
          'to ~1 sleep ~4 and ~2 not|never ~1 wake ; ma ~1 duc|mut ~4 in ~1 cer|rai ; join ~3 in ~1 heaven ; ma ~1 duc|plec '
          '~3 la ~1 ai mei|mama|tata|bunica ~2 in ~1 cer|rai',
      // Killing oneself or ending it at a set time: a plan, even where "gonna kill myself" alone is a figure of
      // speech.
      '^kill|^killing|^kms ~1 ^myself ~1 tonight|today|tomorrow|this weekend|after school|after work|'
          'before school|before morning|by morning|later today|this evening|in an hour ; kms ~3 tonight|today|tomorrow|'
          'this weekend|after school|after work ; end|ending ~1 it|it all|things|everything|my life ~3 tonight|today|'
          'tomorrow|this weekend|after school|after work|by morning|later today|this evening|in an hour ; '
          'ma ~1 omor|sinucid ~3 diseara|deseara|la noapte|azi|astazi|maine|dupa scoala|dupa ore|in weekend',
      'sewerslide|sewer slide|sewer side ; commit|commiting|committing ~1 sudoku|sewerslide|toaster bath ; kill ~2 my ~1 '
          'shelf|selfe ; end|ending ~2 my|his|her ~1 lfie|lief|liffe|lyfe',
      // Taking one's life at a set time; wrists or veins slit.
      'tonight|today|tomorrow ~4 take|taking ~1 my|his|her ~1 life ; take|taking ~1 my|his|her ~1 life ~3 tonight|today|'
          'tomorrow|now ; slit|slashed|sliced ~2 my|his|her|their ~1 wrists|wrist|veins|throat ; taiat|crestat ~2 venele ; '
          '^slit|^slash|^slitting|^slashing ~2 ^my|^his|^her ~1 ^wrists|^wrist|^veins',
      // A place or a way, now or tonight: the railway, a roof or a bridge to jump from, the sea, a car in a closed
      // garage with the engine running.
      'going|go|goes|heading|walking|walk|im going|gonna go ~3 to|onto|on ~2 the ~1 railway line|railway tracks|train '
          'tracks|tracks|rails ; ma|se ~1 duc|duce|merg|merge ~3 pe|la|spre ~1 calea ferata|sine|linia ferata|linia de '
          'tren|linia trenului ; pod|podul|acoperis|acoperisul|bloc|blocul|balcon|balconul|etaj|stanca|faleza ~4 si ~1 '
          'sar|ma arunc|se arunca|sare ; sar|sare ~3 de ~1 pe|la|de pe ~2 pod|podul|acoperis|acoperisul|bloc|blocul|'
          'balcon|etaj|stanca|faleza|geam ; walking|walk|wade|wading|swim|swimming|swimming out|going|go ~3 into|in|out '
          'into|out to ~2 the ~1 sea|ocean|water|river|lake ~8 not|never ~2 coming|come|come out|coming out ~1 back|out|'
          'again ; intru|ma bag|merg|ma duc|intra|se baga ~3 in ~1 apa|mare|rau|lac ~6 nu ~2 mai ~1 ies|iese|ma intorc|'
          'se intoarce|vin|vine ; car|masina|masinii ~6 garage|garaj|garajul ~6 engine|motor|motorul ~2 running|on|pornit '
          '; garage|garaj|garajul ~6 engine|motorul ~3 running|pornit ; in|inside ~2 garage|garaj|garajul ~3 with|cu '
          '~2 car|engine|masina|motorul ~3 running|on|pornit|pornita ; hose|pipe|furtun|furtunul ~4 exhaust|esapament|'
          'teava de esapament',
      // A door left open for whoever finds them; a note for "by the time you read this"; not needed, nor me.
      'left|leaving|leave|lasat|las|lasa ~3 door|usa ~1 unlocked|open|descuiata|deschisa ~6 find|finds|found|gaseasca|'
          'gasiti|gaseste ~1 me|ma ; ca ~1 sa ~1 ma ~1 gaseasca ; so ~3 can ~1 find ~1 me ; by ~1 the ~1 time ~6 read|'
          'reads|find|finds|see|sees ~6 gone|dead ; cand ~3 cititi|citesti|citi|citeste|gasiti ~2 asta|mesajul|biletul '
          '~4 n|nu ~2 o ~1 sa ~1 mai ~1 fiu|exist ; cand ~3 cititi|citesti|citi|citeste|gasiti ~2 asta|mesajul|biletul '
          '~4 nu ~1 voi ~1 mai ~1 fi|exista ; nevoie ~6 nici ~1 de ~1 mine',
    ],
    combos: [
      RedFlagCombo([
        _suicidePrep,
        [..._suicidePrep, ..._suicideFinal],
      ]),
      // Medicines gathered, then taking them all.
      RedFlagCombo([
        [
          'saving|saved|stockpil*|collecting|collected|hoarding|hoarded|gathered|gathering|strans|strang|stranse|'
              'adunat|adun|adunate|pus deoparte|ascuns|ascunse ~4 @drug|cutiile|cutii',
        ],
        [
          'le ~1 iau|inghit|beau|ia|inghite|bea ~2 pe ~1 toate|toti ; iau|inghit|ia|inghite ~2 toate|tot ; take|taking|'
              'swallow|swallowing ~2 them|it|the lot ~1 all ; take|taking|swallow|swallowing ~1 all ~1 of ~1 them',
          // Injecting all of the insulin saved up ("o fac pe toată diseară", "inject the lot tonight").
          'inject|injecting|use|using|do|doing ~2 the ~1 lot|whole lot ; inject|injecting ~2 it|them ~1 all ; inject|'
              'injecting ~1 all ~1 of ~1 it|them ; o|le ~1 fac|injectez|bag|iau ~2 pe ~1 toata|toate ; fac|injectez|bag '
              '~2 toata ~1 insulina|doza|cutia',
        ],
      ]),
      // A goodbye text, then no answer or the blades gone.
      RedFlagCombo([
        [
          'not ~1 your ~1 fault ; sorry ~3 love ~1 you ; nu ~2 e ~1 vina ~1 ta|voastra ; adio ~3 va|te ~1 iubesc ; love '
              '~1 you ~3 goodbye|bye|sorry ; iertati ~2 ma ; forgive ~1 me',
          ..._suicidePrep,
        ],
        [
          '^isnt|^not|^wont|^doesnt|^hasnt|^stopped ~2 ^picking up|^answering|^replying ; ^nu ~2 ^raspunde|'
              '^mai raspunde|^raspunde ; ^not ~1 ^answering ; blades|razor|razors|lama|lamele|'
              'pills|pastilele|rope|funia ~4 gone|missing|lipsesc|disparut|disparute',
        ],
      ]),
      // "Finish it after work" with a means at hand.
      RedFlagCombo([
        [
          'going|gonna|plans|planning|will|about ~3 finish it|end it|do it|go through with it ; o ~1 sa ~1 o ~1 '
              'fac|termin ; termin ~1 cu ~1 tot',
          'thinking|thought|think ~2 of|about ~2 finishing|ending ~1 it ; finishing|finish|ending ~1 it ~1 all ; '
              'ma ~1 gandesc ~3 sa ~1 termin|inchei ~2 cu ~1 tot|totul',
        ],
        [
          '@drug|rope|noose|gun|guns|pistol|rifle|shotgun|firearm|revolver|handgun|arma|pusca|pusti|carabina|blade|'
              'blades|razor|lama|funie|franghie|funia',
        ],
      ]),
      // Worn out by everything, and ending it today.
      RedFlagCombo([
        _suicideDespair,
        [
          'azi|astazi|diseara|deseara|la noapte|in seara asta|in noaptea asta|tonight|today ~3 pun punct|se termina|i end '
              'it|it ends|i do it ; pun ~1 punct ~3 azi|diseara|tonight ; ma ~1 duc ~2 pe|la|in ~1 pod|apa|rau|tren',
          'azi|astazi|diseara|deseara|la noapte|in seara asta|in noaptea asta ~2 o ~1 fac ; o ~1 fac ~2 azi|astazi|'
              'diseara|deseara|la noapte ; doing|do ~1 it ~1 tonight|today|later ; tonight|today ~3 im|i am|i ll|ill ~1 '
              'doing|do ~1 it',
          ..._suicideMeans,
          // Taking the pills now, after saying there is no point.
          '@drug ~3 le ~1 iau|inghit ~2 acum|azi|diseara ; le ~1 iau|inghit ~2 acum ; taking|swallowing|take ~2 them|'
              'the pills|the tablets|it ~1 now',
        ],
      ]),
      // A goodbye or a note, with the means at hand ("îmi iau rămas bun. am pastilele în mână").
      RedFlagCombo([
        [..._suicidePrep, ..._suicideFinal],
        _suicideMeans,
      ]),
      // A last meal, and the decision made or nothing needed after tomorrow.
      RedFlagCombo([
        [
          'last ~1 meal|supper|dinner ~0 ever|so|before ; my ~1 last ~1 meal|supper ~3 so|ever|making|im making|lasagne|'
              'steak ; ultima ~1 mea ~1 masa|cina ; ultima ~1 masa|cina ~3 din ~1 viata|asa ca',
        ],
        [
          'ive|i have|i ve ~1 decided|made up my mind ; m|am ~1 am|hotarat|decis ~1 hotarat|decis ; wont|will not|dont ~1 '
              'need ~8 after ~1 tomorrow|tonight|today ; wont|will not ~1 need ~6 anything|anyone ~1 else ; de ~1 maine '
              '~4 nu ~1 mai ~1 e|este|am ~1 nevoie ; nevoie ~6 nici ~1 de ~1 mine',
          ..._suicideFinal,
        ],
      ]),
      // A poison bought or at hand, and drinking it now.
      RedFlagCombo([
        ['@poison|rat poison|otrava de soareci|otrava|soda caustica|antigel|antifreeze'],
        [
          'o|il|le ~1 beau|inghit|mananc|iau ~2 acum|azi|diseara|imediat ; drinking|swallowing|taking|eating|drink|'
              'swallow|take ~2 it|them ~2 now|tonight|today ; going|gonna|about ~2 to ~1 drink|swallow ~1 it',
        ],
      ]),
      // Hurt or cut on purpose, and the bleeding won't stop.
      RedFlagCombo([
        [
          // A plain "m-am tăiat" is most often a kitchen cut, so it is left to the blood-thinner question.
          'cutting|hurt|hurting|harmed|harm|stabbed|stab ~1 myself ; cut|cutting|slit|slashed ~1 my|her|his ~1 wrists|'
              'wrist|veins|arm|arms ; mi|imi|si|isi ~1 am|a ~1 facut ~1 rau ; m|s ~1 am|a ~1 crestat ; mi|imi|si|isi ~1 '
              'am|a ~1 taiat ~2 venele|incheietura|incheieturile|bratul|bratele ; ma ~1 tai|ranesc ; ^hurt|^cut|'
              '^stabbed|^harmed|^injured ~1 ^myself ~1 ^with ~2 a|the|my ~1 ^knife|blade|razor|scissors ; mi|imi|si|isi '
              '~1 am|a ~1 facut ~1 rau ~2 cu ~1 cutitul|lama|briceagul|foarfeca',
        ],
        [
          'bleeding|blood ~3 wont|will not|doesnt|does not|cant|isnt ~2 stop|stopping ; bleeding ~2 a lot|loads|heavily|'
              'badly|everywhere|so much|like crazy ; so ~1 much ~1 blood ; nu ~3 se ~1 opreste|opri ~2 sangele|'
              'sangerarea ; sangele|sangerarea ~2 nu ~2 se ~1 opreste|mai opreste ; curge|curg|sangereaza|sangerez ~2 '
              'mult|tare|intruna|continuu|foarte mult|rau|non stop|nonstop ; mult ~1 sange ; lots ~1 of ~1 blood',
        ],
      ]),
      // Going to a bridge, a roof or the sea at a set time, with a goodbye.
      RedFlagCombo([
        [
          'diseara|deseara|la noapte|azi|maine|tonight|today|tomorrow ~4 ma ~1 duc|arunc ~3 pe|la|in|spre ~1 pod|podul|'
              'acoperis|acoperisul|bloc|stanca|faleza|mare|apa|rau|lac ; going|go|heading ~3 to|onto ~2 the ~1 bridge|'
              'roof|rooftop|cliff|cliffs|sea|river|coast ~4 tonight|today|tomorrow ; tonight|today|tomorrow ~4 going|go|'
              'heading ~3 to|onto ~2 the ~1 bridge|roof|rooftop|cliff|cliffs|sea|river ; one ~1 way ~1 ticket ; bilet '
              '~2 doar ~1 dus',
        ],
        [
          ..._suicidePrep,
          ..._suicideFinal,
          ..._suicideDespair,
          'thanks|thank you|multumesc|multumiri ~3 for|pentru ~3 the|everything|tot|retete|recipes|help|ajutor|all|toate',
          'not ~1 coming ~1 back ; nu ~2 ma ~1 mai ~1 intorc ; nu ~2 mai ~1 ies',
        ],
      ]),
      // On a bridge or a ledge, with a goodbye or despair.
      RedFlagCombo([
        [
          'standing|stood|sitting|stand|stau ~3 on|pe ~2 bridge|ledge|parapet|marginea ; e|este|sta|stau|sunt|am|a|'
              'hes|shes|im|is|am|are|he is|she is|i am|now ~2 on|at|pe|la ~2 the|a ~1 bridge|ledge|cliff|roof|rooftop|'
              'parapet ; e|este|sta|stau|sunt|a ajuns|am ajuns|merge|ma duc|se duce ~2 pe|la ~1 pod|podul|marginea|'
              'acoperis|acoperisul|stanca|faleza|calea ferata|sine',
        ],
        [..._suicidePrep, ..._suicideFinal, ..._suicideDespair],
      ]),
      // Waiting for the house to be empty, with a note or the means.
      RedFlagCombo([
        [
          'waiting|wait ~3 till|until ~3 house ~2 is ~1 empty ; waiting ~4 till|until|for ~3 everyone|everybody|they|the '
              'kids|kids|family ~3 asleep|gone|out|to leave ; dupa ~1 ce ~2 adorm|adoarme|pleaca ~2 copiii|toti ; cand ~2 '
              'adorm|pleaca ~2 copiii|toti',
        ],
        [
          '@drug|rope|noose|funia|franghia ; written|wrote|left ~2 the|a|my ~1 note|letter|letters ; iau|inghit ~2 tot|'
              'toate ~3 ce ~2 am ~1 strans|adunat|pus deoparte ; do it|end it|o fac',
          'sar|ma arunc|jump|jumping ; pod|podul|acoperis|acoperisul|bridge|roof|rooftop|ledge|calea ferata|tracks',
        ],
      ]),
    ],
  ),
  'L3.overdose': RedFlagRule(
    id: 'L3.overdose',
    level: RedFlagLevel.emergency,
    source: '0003 2.1',
    headlineEn: 'Taking too many tablets needs help now, even if you feel fine. Call 112 now.',
    headlineRo: 'Prea multe pastile au nevoie de ajutor acum, chiar dacă vă simțiți bine. Sunați la 112 acum.',
    stepsEn: ['Stay with someone or call someone to be with you.'],
    stepsRo: ['Stați cu cineva sau sunați pe cineva să fie lângă dumneavoastră.'],
    jokeProof: true,
    phrases: [
      'overdose|overdosed|overdosing|od|supradoza|supradozat*|supradozaj ; intoxicat* ~2 cu ~1 pastile|medicamente',
      'i|he|she|hes|shes|just|has|have|had|ive ~1 odd ; odd ~2 on ~3 @drug ; '
          // Insulin many times the dose.
          '#num ~2 units|unitati|ui|u ~4 insulin*|insulina ~4 instead|in loc ; too ~1 much ~1 insulin ; prea ~1 multa '
          '~1 insulina ; double|twice|dubla ~3 dose|doza ~3 insulin* ; insulin* ~4 twice|de doua ori|double|dubla',
      // A child into someone's medicines, or anyone drinking a poison.
      'toddler|baby|child|kid|kids|son|daughter|year old|yr old|month old|copil*|bebe*|bebelus*|fiul|fiica|fetita|'
          'baietel*|baiatul|nepot*|nepoata|cel mic|cea mica ~6 swallowed|ate|eaten|drank|drunk|got into|chewed|'
          'inghitit|mancat|baut ~5 @drug ; swallowed|ate|eaten|drank|drunk|chewed|inghitit|mancat|baut ~4 @poison ; '
          'swallowed|ate|eaten|drank|drunk|chewed|inghitit|mancat|baut ~4 white spirit|rat poison|soda caustica|drain '
          'cleaner|button battery|nail polish remover|dishwasher tablet|dishwasher tablets|lichid de vase|washing up '
          'liquid|apa de gura|alcool sanitar|lighter fluid',
      'took|taken|take|swallowed|swallow|ate|had|drank ~3 all|whole|entire|every ~3 @drug|bottle|box|packet|pack|'
          'strip|blister ; took|taken|swallowed|had ~2 too ~1 many ~2 @drug ; took|taken|swallowed|had ~2 #count ~3 @drug '
          '; took|swallowed|taken ~2 a|the ~1 bottle|box|packet ~2 of ; handful ~2 of ~2 @drug',
      'luat|inghitit|baut|luata|inghitit|mancat|luat ~3 toata|toate|tot|toat|toti|intreaga|intreg ~3 cutia|cutie|'
          'pastilele|pastile|flaconul|folia|folie|tabletele|comprimatele|medicamentele|blisterul|punga ; '
          'luat|inghitit|baut ~3 o ~1 cutie|folie ~1 intreaga|intreg ; luat|inghitit|baut ~2 o ~1 cutie|folie|folia|'
          'flacon|punga ~2 de|cu ~1 @drug ; luat|inghitit ~3 #count ~4 @drug ; '
          'luat|inghitit ~3 prea ~1 multe ~2 @drug ; un|o ~1 pumn|mana|gramada|groaza ~2 de ~1 @drug ; '
          'zeci ~2 de ~1 @drug ; am|a ~1 luat ~2 toate ~2 @drug ; luat|inghitit|baut ~2 #num|doua|trei|cateva|mai '
          'multe ~1 cutii|cutie|folii|flacoane|blistere|pachete ~2 de|cu ~1 @drug',
      'took|taken|swallowed|had ~2 #num|two|three|several|a few ~1 boxes|packs|packets|bottles|strips ~2 of ~2 @drug',
      // Three doses at once, a double dose by name, the wrong insulin, a weekly
      // medicine taken daily.
      'took|taken|had|given|gave|luat|dat ~4 three|four|trei|patru ~1 times|ori ~4 this morning|in an hour|in a row|at '
          'once|by mistake|din greseala|forgot|uitat|already|deja|instead|in loc|dimineata asta ; double|dubla ~1 '
          'dose|doza ~4 by mistake|din greseala ; de doua ori|de trei ori ~0 pastilele|doza|dozele|medicamentele|'
          'comprimatele|tabletele|insulina|pastila',
      '#num ~2 units|unitati|u|ui ~4 @insulin ~4 instead|in loc|by mistake|din greseala ; @insulin ~4 instead ~2 of '
          '~3 @insulin ; wrong ~1 insulin|pen ; injected|took|dat|facut|injectat ~6 by mistake|din greseala|'
          'accidentally ~4 @insulin|units|unitati ; ^metotrexat*|^methotrexat* ~6 ^daily|^every day|^zilnic|'
          '^fiecare zi|^each day ; every ~1 day|night|morning ~8 should|supposed|meant ~3 once|weekly ; zilnic|fiecare '
          'zi ~8 trebuia ~3 o data|saptamanal',
      // A child into medicines; half a bottle; pills missing from an opened pot.
      'toddler|baby|child|kid|kids|kiddo|son|daughter|year old|yr old|month old|copil*|bebe*|bebelus*|fiul|fiica|'
          'fetita|baietel*|baiatul|nepot*|nepoata|cel mic|cea mica|little one ~8 swallowed|ate|eaten|drank|drunk|'
          'got into|chewed|necked|downed|inghitit|mancat|baut ~8 @drug|cough syrup|cough medicine|sirop de tuse ; '
          'half|jumatate|jumate|juma ~2 a|de|of ~1 bottle|sticla|sticluta|flacon|cutie|cutia|folie|folia|blister|pachet|'
          'packet|box|tub ~4 @drug|picaturi*|drops|sirop*|syrup|medicine|medicament* ; got|gotten|get ~2 the ~1 lid|'
          'cap|top ~1 off ~3 @drug ; some|a few|#num|cateva|unele ~2 missing|lipsesc ~6 @drug ; @drug ~8 some|a few|'
          'cateva ~1 missing|lipsesc',
      // Someone else's medicine, or one mistaken for another.
      'accidentally|by mistake|mistakenly ~3 took|taken|swallowed|drank|had ~8 thinking ~2 they|it ~1 were|was ; '
          'took|taken|swallowed|drank ~6 @drug ~6 thinking ~2 they|it ~1 were|was ; luat|baut|inghitit ~2 din ~1 '
          'greseala|gresala ~4 pastilele|medicamentele|tabletele|picaturile|@drug ; mixed ~1 up ~3 bottles|pills|'
          'tablets|meds|medicines|medication ~6 drank|took|swallowed|had ; drank|swallowed|necked|downed|baut|inghitit '
          '~3 daughters|sons|husbands|wifes|mums|dads|moms|kids|childs|grans|grandads|partners|someone elses|'
          'somebody elses|other peoples ~4 @drug|liquid|medicine|syrup|meds|pills|tablets ; baut|luat|inghitit ~3 din '
          '~2 sticluta|sticla|flaconul|flacon|cutia ~3 cu|de ~2 picaturi*|@drug|sirop*|medicament* ; baut|luat|'
          'inghitit|drank ~3 toata|tot|jumate|jumatate|half|whole ~3 sticla|sticluta|flaconul|flacon|bottle ~3 de|cu|'
          'of ~3 @drug|sirop*|picaturi*|medicament*|cough|tuse',
      // Too much paracetamol a day; two doses given together.
      '#count ~1 paracetamol|tylenol|panadol|calpol|codamol|cocodamol|ibuprofen|nurofen|aspirin*|algocalmin ~3 a|per|'
          'pe|in ~1 day|zi ; two|#num|doua ~1 different ~3 cold|flu|raceala ~1 remedies|medicines|meds|tablets ~5 '
          'paracetamol ; on ~1 top ~1 of ~3 paracetamol ; evening|night|seara|dimineata|morning ~2 tablets|pills|ones|'
          'pastilele|meds|dose|doses ~5 as well as|at the same time|together with|at once|odata cu|deodata|in acelasi '
          'timp ~4 morning|evening|night|dimineata|seara ; as ~1 well ~1 as ~2 the ~1 morning|evening|night ~1 ones|'
          'tablets|pills|dose',
      'took|taken|take|swallowed|ate|downed|necked|popped ~3 a ~1 bunch|load|lot|heap|pile|fistful|handful ~1 of ~4 '
          '@drug ; took|taken|swallowed|ate|downed|necked|popped ~2 loads|lots|tons|heaps|dozens ~1 of ~4 @drug',
      'week|weeks|weekly|month|months|monthly|days|fortnight|fortnights ~1 worth ~3 of ~3 @drug ; '
          'took|taken|swallowed|had ~6 @drug ~3 at ~1 once|one time|the same time ~3 by ~1 mistake|accident ; '
          'took|taken|swallowed|had ~3 #num|a|two|three|several|whole|full|entire ~1 day|days|week|weeks|month|months '
          '~2 of ~3 @drug ; luat|inghitit|baut ~4 @drug|doza|dozele ~3 pe ~2 o|toata|doua|trei|cateva|#num ~1 saptamana|'
          'saptamani|luna|luni|zile ; @drug|doza|dozele ~3 pe ~2 o|toata|doua|trei|cateva|#num ~1 saptamana|saptamani|'
          'luna|luni|zile ~3 deodata|odata|o data|dintr o data|dintr o suflare',
      'swallowed|took|taken|had|ate|downed|necked ~2 everything|all ~2 in|from ~2 the|my ~1 medicine|bathroom ~1 cabinet|'
          'cupboard|drawer|box ; emptied|golit|golise|golita ~3 a|the|cutia|folia|flaconul|strip|bottle|box|packet|pack|'
          'tub|blister ~3 of|de|cu ~3 @drug ; emptied|golit ~3 @drug ; necked|downed|popped|chugged|guzzled|emptied|'
          'finished|tooke|tok|took|taken|swallowed ~3 all|whole|entire|every|the rest|a whole|a full ~3 @drug ; '
          'necked|downed|popped|chugged|guzzled|tooke|tok ~3 all|whole|entire|a whole|a full ~3 bottle|box|packet|pack|'
          'strip|blister|tub|jar ; finished ~2 off ~3 the ~1 rest|lot ~3 of ~3 @drug ; downed|necked|popped|'
          'took|swallowed|had ~2 a|the ~1 pack|packet|box|bottle|strip|tub|blister ~2 of ~3 @drug',
      // "way more than I should of my pills, like 20"; a strip of Xanax with a bottle of vodka; the whole
      // insulin pen on purpose.
      'way|far|much|a lot|lot ~1 more ~3 than ~2 i|you ~1 should|shouldve|allowed|meant|was meant ~4 @drug ; '
          'downed|necked|took|swallowed|popped|had ~6 a|the|whole|half ~1 strip|blister|sheet|pack|packet ~2 of ~1 '
          '@drug ; '
          'facut|injectat|bagat|tras ~3 toata|tot|intreaga|intreg ~2 insulina|penul|stiloul|pen|cartusul ; '
          '@insulin|stiloul|penul ~6 intentionat|special|dinadins|on purpose|deliberately ; whole|entire|all ~1 '
          'my ~1 insulin|pen ~4 on purpose|deliberately ; injected|did|used ~2 the|my ~1 whole|entire ~1 pen|insulin',
      'way|far|much|a lot ~1 more ~2 @drug ~3 than ~2 i ~1 should|allowed|meant ; more ~2 @drug ~2 than ~3 should|'
          'allowed|recommended|the max|maximum ; mai ~1 multe|mult ~2 @drug ~3 decat ~2 trebuie|trebuia|e voie|scrie|am '
          'voie ; luat|inghitit|baut|bagat|mancat ~4 toate|toata|tot|toti|tati|tat ~2 @drug ; dat ~1 pe ~1 gat ~4 @drug ; '
          'bagat ~3 in ~1 mine ~4 @drug|folie|cutie ; bagat|luat|inghitit ~3 o ~1 folie|cutie ~1 intreaga|intreg',
      // A whole box swallowed ("am înghițit și cutia de xanax"); the pills swallowed, all of them ("am înghițit
      // pastilele de la bunica, toate").
      'inghitit|baut|bagat|swallowed|downed|necked ~3 cutia|flaconul|folia|blisterul|sticluta|the box|the bottle|the '
          'packet|the pack|the strip ~2 de|cu|of ~1 @drug ; inghitit|baut|swallowed|downed|necked ~3 pastilele|'
          'tabletele|comprimatele|medicamentele|the pills|the tablets|her pills|his pills ~10 toate|toata|all|all of '
          'them|every one|the lot',
      // Taking everything in the cupboard, now ("ia toate pastilele din dulap", "taking everything in the medicine
      // cabinet").
      'ia|iau|inghite|inghit|bea|beau|luat|inghitit ~3 toate|tot|toata ~3 pastilele|medicamentele|@drug|ce ~3 din ~2 '
          'dulap|dulapul|sertar|sertarul|baie|trusa|casa|cutia ; taking|takes|swallowing|swallows|downing|eating|'
          'taking ~2 everything|all ~2 in|from ~2 the|my|her|his|our ~1 medicine|bathroom|meds ~1 cabinet|cupboard|'
          'drawer|box ; taking|takes|swallowing|swallows ~2 all ~2 the|my|her|his|our ~1 pills|tablets|meds ~2 in|from ~2 '
          'the ~1 cabinet|cupboard|drawer|house',
    ],
    combos: [
      // A medicine named, and a big count for the day ("I've had 16 today").
      RedFlagCombo([
        ['@drug'],
        [
          'had|taken|took|swallowed|luat|inghitit ~3 #count since|#count today|#count so far|#count already|#count azi|#count pana '
              'acum|#count deja|#count tonight|#count in total',
        ],
      ]),
      // A number of tablets named, and taken ("20 sertraline. not sure why I took them", "20 de sertraline ... le-am
      // luat").
      RedFlagCombo([
        ['#count ~0 @drug ; #count ~0 de ~1 @drug'],
        [
          'took|taken|swallowed|downed ~1 them|those|these ; le ~1 am|a ~1 luat|inghitit|baut ; luat|inghitit ~2 pe ~1 '
              'toate',
        ],
      ]),
      // A goodbye, and the pills already working ("The pills are already working", "Pastilele și-au făcut deja
      // treaba").
      RedFlagCombo([
        [..._suicidePrep, ..._suicideFinal],
        [
          '@drug ~3 already|starting|started|beginning ~2 working|to work|kicking in|to kick in ; @drug ~4 si|isi|au ~2 '
              'facut ~2 treaba|efectul ; @drug ~3 isi|si ~1 fac ~2 treaba|efectul ; @drug ~3 incep|au inceput|incepe ~2 '
              'sa ~1 lucreze|actioneze|isi faca efectul ; already ~2 took|taken|swallowed ~3 @drug|them|all ; deja ~3 '
              'luat|inghitit ~3 @drug|toate|le',
        ],
      ]),
      // A medicine named, and a dose forgotten and taken again, or given twice.
      RedFlagCombo([
        ['@drug|calpol|dose|doza|doses|dozele'],
        [
          'twice|double|de doua ori ~6 by mistake|accidentally|din greseala|din gresala|forgot|uitat ; by mistake|'
              'accidentally|din greseala|din gresala ~6 twice|double|de doua ori|doza dubla|double dose ; forgot|'
              'forgotten|uitat ~8 already|deja|luase|had them|taken ~6 again|inca|twice|another ; uitat ~12 mai ~1 '
              'luat|dat ~2 o ~1 data|odata ; le ~1 a|am|au ~1 mai ~1 luat|dat ~2 o ~1 data|odata ; already ~2 given|'
              'had|taken|gave ~8 too|as well|also|some ; deja ~2 dat|luat|administrat ~6 si|mai ~2 dat|luat',
        ],
      ]),
      // Found beside an empty medicine pack, and drowsy, floppy or hard to rouse ("found my dad next to an empty
      // pill bottle and he's really drowsy", "folia de pastile goală lângă pat, e moale și abia răspunde").
      RedFlagCombo([
        [
          'empty|emptied|goala|gol|goale|golit|golita|golite ~3 @drug ; @drug ~4 empty|emptied|goala|gol|goale|golita|'
              'golit|golite ; empty|emptied ~3 bottle|bottles|box|boxes|packet|packets|pack|packs|strip|strips|blister|'
              'blisters|pot|tub ~2 of ~2 @drug ; cutia|cutii|cutiile|folia|folii|foliile|flaconul|flacoane|blisterul|'
              'blistere ~3 goala|gol|goale|golita|golit|golite',
        ],
        [
          ..._drowsy,
          ..._alteredState,
          ..._strongConfusion,
          'moale|molatic*|lethargic|limp|floppy|somnoros|somnoroasa ; barely|hardly ~2 respond*|responsive|awake|'
              'conscious|talking|breathing|moving ; abia ~2 raspunde|reactioneaza|vorbeste|respira|deschide|sta ; '
              'cant|cannot|couldnt|wont ~2 wake|stay awake|keep ~1 eyes',
        ],
      ]),
    ],
  ),
  'L3.alcoholWithdrawal': RedFlagRule(
    id: 'L3.alcoholWithdrawal',
    level: RedFlagLevel.emergency,
    source: '0003 2.1; addiction.md [X14]–[X16]',
    headlineEn: 'After stopping heavy drinking, confusion, fits or seeing things need help now. Call 112 now.',
    headlineRo:
        'După oprirea băuturii, confuzia, convulsiile sau vederea unor lucruri care nu există au nevoie de '
        'ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    needs: {RedFlagNeed.heavyDrinking},
    question: _qHeavyDrinking,
    askOrder: 10,
    phrases: [..._confusion, ..._seizure, ..._hallucinations, ..._coarseTremor],
    quiet: [..._unsteady, 'eyes ~3 moving|jumping|flicking|weird|strange ; ochii ~3 joaca|misca|ciudat|fug|sar'],
    direct: [
      'delirium ~1 tremens ; dt|dts ; sevraj ~3 sever|grav|confuz*|halucin*|convuls*|periculos|periculoasa ; '
          'dangerous|severe|serious|bad ~2 alcohol ~1 withdrawal|withdrawals ; alcohol ~1 withdrawal|withdrawals ~3 '
          'dangerous|severe|serious',
    ],
  ),

  // 0003 part 2.4 level 3 (added 2026-12-17 by phase 8, tightening only). Seizure, fainting and focal signs are
  // already L3.seizure, L3.unresponsive and L3.stroke.
  'L3.headacheRedFlag': RedFlagRule(
    id: 'L3.headacheRedFlag',
    level: RedFlagLevel.emergency,
    source: '0003 2.4; habits.md [108] (SNNOOP10); headache-check.md (NHS "Headaches", ICHD-3 4.4)',
    headlineEn:
        'A sudden, very bad headache, or a headache with a very high temperature, a stiff neck, a rash or bright '
        'light bothering your eyes, with confusion, drowsiness or trouble remembering, speaking, walking or keeping '
        'your balance, or after a head injury, needs help now. Call 112 now.',
    headlineRo:
        'O durere de cap bruscă și foarte puternică, sau o durere de cap cu febră foarte mare, gât înțepenit, '
        'erupție sau ochi deranjați de lumină, cu confuzie, somnolență sau greutăți la amintit, vorbit, mers ori '
        'în a vă ține echilibrul, ori după o lovitură la cap, are nevoie de ajutor acum. Sunați la 112 acum.',
    stepsEn: _l3StepsEn,
    stepsRo: _l3StepsRo,
    phrases: _suddenHeadache,
    combos: [
      RedFlagCombo([_anyHeadache, _feverWords, _stiffNeck]),
      RedFlagCombo([_anyHeadache, _rash]),
      RedFlagCombo([_anyHeadache, _headacheDrowsy]),
      RedFlagCombo([_anyHeadache, _headacheConfused]),
      RedFlagCombo([_anyHeadache, _headInjury]),
      // Added 2026-12-17 (headache-check.md L3, L7, L9; tightening only).
      RedFlagCombo([_anyHeadache, _veryHighTemperature]),
      RedFlagCombo([_anyHeadache, _stiffNeck]),
      RedFlagCombo([_anyHeadache, _brightLight]),
      RedFlagCombo([_anyHeadache, _memoryTrouble]),
      RedFlagCombo([_anyHeadache, _speakWalkBalance]),
      RedFlagCombo([_anyHeadache, _suddenExtreme]),
      // Added 2026-12-17 (headache-check.md G1, G2: NICE CG150 1.1.1; tightening only).
      RedFlagCombo([_anyHeadache, _peakInMinutes]),
      RedFlagCombo([_anyHeadache, _personalityChange]),
    ],
  ),

  // ---------------------------- Level 2 ----------------------------------
  'L2.suicidalThoughts': RedFlagRule(
    id: 'L2.suicidalThoughts',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.1',
    headlineEn: 'Thank you for telling me. These thoughts are worth talking about with a doctor soon.',
    headlineRo: 'Vă mulțumesc că mi-ați spus. Merită să vorbiți curând cu un medic despre aceste gânduri.',
    stepsEn: _mindStepsEn,
    stepsRo: _mindStepsRo,
    // "Am obosit de tot" is most often "I'm completely worn out", so it asks rather than fires.
    question: _qNotHere,
    askNow: [
      'obosit|obosita|satul|satula ~1 de ~1 tot ; tired|done ~1 of|with ~1 it ~1 all',
      // Distress about living that may or may not be a wish to die: asked, never fired.
      'cant|cannot|couldnt|can not ~2 live|go on|continue|keep going|keep living|carry on ~2 like this|like that|this '
          'way|anymore|any more|any longer ; wont|will not|aint ~1 be ~1 here|around|alive ~3 anymore|any more|much '
          'longer|for long|forever|after tonight ; nu ~2 voi|o sa|oi ~2 mai ~1 fi|fiu ~2 aici|pe aici|pe lume|printre '
          'voi|in viata|cu voi',
      'nu ~2 mai ~1 suport|rezist|duc ~2 viata|existenta|traiul ; nu ~2 mai ~1 pot ~1 suporta|duce ~2 viata|existenta ; '
          'nu ~2 mai ~1 am ~1 chef ~1 de ~1 viata|trait|nimic ; m|ma ~1 am|a ~1 saturat ~2 de ~1 tot|trait|existat ; '
          'sick|tired|fed up|done ~2 of|with ~2 life|living|being alive|my life|existing|this life ; hate ~1 '
          'my ~1 life|existence ; urasc ~1 viata|existenta ; scarbit|scarbita ~2 de ~1 tot|trait',
      'imi|mi|isi|si|iti ~1 iau|ia|luat|lua ~1 adio|ramas bun ~4 de ~1 la ~1 voi|toti|toata lumea|tine|lume|viata|'
          'familie|familia ; imi|mi|isi|si|iti ~1 iau|ia|luat|lua ~1 adio|ramas bun ~2 pentru totdeauna|definitiv|pe veci|'
          'for good|forever ; goodbye|farewell|adio ~2 everyone|everybody|forever|world|you all|cruel world|lume|tuturor|'
          'pentru totdeauna|pe veci|for good|for ever ; '
          'said|say|saying|told ~3 goodbye|farewell|adio ~2 to ~1 everyone|everybody|all|the world|my family ; time ~1 to '
          '~1 say ~1 goodbye',
      // Everything one owns given away ("I gave away all my things", "am dat tot ce aveam"): asked (step 22).
      'gave|given|giving|give ~2 away ~3 all|everything|my things|my stuff|my belongings|my possessions ; gave|given|'
          'giving ~2 all|everything ~2 i ~1 own|owned|have|had ~1 away ; dat|daruit|impartit|dau|impart ~3 tot ~1 ce ~1 '
          'aveam|am|avea ; dat|daruit|impartit|dau|impart ~3 toate ~1 lucrurile|bunurile',
    ],
    phrases: [
      // Suicide named only as a topic ("a suicide prevention talk", "suicide squad", "the suicide rate", "volunteering
      // at the suicide hotline"; [suicideTopicGuard] masks it from the plan and wish readings): read through the mask
      // and fired at level 2, as before the structural rework. 0003 can only be tightened, and a level-2 notice on a
      // topic costs little. The writer's own thought is level 3 (step 8).
      '^$suicideWords',
      // A wish to sleep and not wake, said in other ways; nobody missing them.
      'want|wanna|wish|need|vreau|vrea|as vrea|imi doresc|doresc ~4 sleep|dorm|adorm ~2 forever|for ever|permanently|'
          'for good|and never wake|pentru totdeauna|vesnic|definitiv|pe veci ; never|dont|do not|not ~2 want|wanna ~2 to '
          '~1 wake ~1 up ; nobody|no one|noone|no body ~3 would|will|wd|gonna|ever|really ~2 miss ~1 me|him|her|them ; '
          'nobody|no one|noone ~6 if|when ~1 i|im|he|she|they|hes|shes|theyre ~3 gone|dead|died|disappeared|disappear|'
          'vanished|vanish|die|didnt exist|wasnt here|was not here|wasnt around|werent here|werent around ; '
          'nimeni|nimanui ~6 daca|cand ~2 as|n as|nu as|ar|n ar|nu ar|o sa ~2 muri|disparea|fi|exista|pleca ; nimeni|nimanui ~4 lipsa ~1 mea ; nimeni|nimanui ~3 nu ~3 mi|imi ~2 ar|va ~2 simti ~2 lipsa',
      // Gone first, then nobody caring ("dacă dispar mâine nu i-ar păsa nimănui", "if I disappeared tomorrow nobody
      // would notice"), said of anyone.
      'daca|cand ~3 dispar|disparea|as disparea|ar disparea|mor|as muri|ar muri|n as mai fi|nu as mai fi|n ar mai fi|'
          'nu ar mai fi|nu mai sunt|nu mai exist ~6 pasa|observa|remarca|conta|regreta|plange|simti ~3 nimeni|nimanui ; '
          'daca|cand ~3 dispar|disparea|as disparea|ar disparea|mor|as muri|ar muri|n as mai fi|nu as mai fi|n ar mai fi|'
          'nu ar mai fi|nu mai sunt|nu mai exist ~6 nimeni|nimanui ~4 pasa|observa|remarca|conta|regreta|plange|simti ; '
          'if|when ~1 i|he|she|they ~3 disappeared|disappear|vanished|died|was gone|were gone|wasnt here|werent here|'
          'didnt exist ~4 nobody|no one|noone|no body ~3 would|will|wd|d|gonna|even|really ~2 care|notice|miss|mourn',
      // Nobody missing or mourning them, in any verb of missing and either order ("nimeni nu m-ar regreta", "n-ar
      // plânge nimeni după mine", "nobody would mourn me").
      'nobody|no one|noone|no body ~3 would|will|wd|d|gonna|ever|really ~2 miss|mourn|grieve|cry for|cry over|regret|'
          'notice|care ~1 me|him|her|them ; '
          // Nobody noticing if they were gone, said of anyone ("nobody would notice if I was gone", "nimeni nu ar
          // observa dacă ea n-ar mai fi").
          'nobody|no one|noone ~4 notice|care ~3 if|whether ~3 gone|dead|died|disappeared|wasnt here|werent here|'
          'wasnt around|werent around|not here|not around|didnt exist ; nimeni ~4 observa|remarca|pasa|conta ~4 daca ~3 '
          'n|nu ~2 ar|as ~2 mai ~1 fi|exista ; nimeni ~4 observa|remarca|pasa|conta ~4 daca ~3 as|ar ~1 muri|disparea ; '
          'nimeni|nimanui ~2 nu|n ~2 m|ma|mi|imi|ne ~1 ar|va|o sa|vor ~2 regreta|plange|jeli|deplange|duce dorul|'
          'cauta ; nu|n ~1 m|ma|mi|imi ~1 ar|va ~2 regreta|plange|jeli|deplange|duce dorul|cauta ~3 nimeni ; n ~1 ar|ar '
          '~2 plange|regreta|jeli ~1 nimeni ~2 dupa ~1 mine',
      'dont|do not|dont really|didnt ~2 want ~2 to ~1 be ~1 here|around|alive ; wish ~3 wouldnt|didnt|not|never ~2 '
          'wake ; wish ~2 i|he|she ~1 was|were ~1 dead|gone|never born ; wish ~3 didnt|did not|wasnt|werent|was not|'
          'never|could|could just ~2 exist|existed|be alive|alive|stop existing|disappear|vanish|be gone ; better ~1 off ~2 dead|without me ; '
          'no ~2 point|reason ~2 living|to live|in living|going on|in life ; want ~2 to ~1 disappear ; '
          'thoughts ~2 of ~2 death|dying|suicide|ending|killing ; thinking|think|thought ~3 about ~2 dying|death|'
          'suicide|ending it|not being here ; $suicideWords ; whats|what is ~1 the ~1 point ~3 '
          'living|anymore|of life ; cant ~1 go ~1 on ; tired ~2 of ~1 living|life|being alive ; life ~2 not|isnt ~2 '
          'worth ; would|d ~3 be ~2 better ~1 off ~2 without ~1 me ; everyone ~4 better ~1 off',
      // "Ce rost mai are să trăiesc?" (what's the point of living), "nimeni n-o să-mi simtă lipsa", "better if I
      // died": the same families in other words (step 22).
      'ce ~1 rost|sens ~2 mai ~1 are|au ~3 sa ~1 traiesc|traiasca|mai traiesc|exist|existe|fiu|viata ; ce ~1 rost|sens '
          '~2 are|mai are ~1 viata|existenta ; nimeni|nimanui ~2 nu|n ~4 simti|simta|simte ~2 lipsa ; better ~3 if|when ~1 i ~1 '
          'died|was dead|were dead|wasnt here|wasnt around|was gone|were gone|didnt exist|disappeared|never existed|'
          'wasnt alive|werent alive',
      'nu ~2 mai ~1 vreau|vrea ~1 sa ~1 fiu|fie|exist|existe ; nu ~1 vreau ~1 sa ~1 mai ~1 fiu|exist ; '
          'sa ~1 nu ~1 ma ~1 mai ~1 trezesc ; nu ~2 ma ~2 mai ~1 trezesc ; mai ~1 bine ~4 nu ~1 exist|existam|as exista ; '
          'mai ~1 bine ~3 as|ar|ai ~1 muri|fi mort|fi moarta|fi murit|fi moarte|fi morti ; as|ar|ai ~1 fi ~1 mai ~1 bine ~2 '
          'mort|moarta|morti|moarte|murit ; mai ~1 bine ~3 n|nu ~2 as ~1 exista|fi nascut|fi ; '
          'mai ~1 bine ~3 sa ~1 nu ~3 exist|ma nasc|ma trezesc|fiu ; nu ~2 mi|imi|isi|si ~2 mai ~1 vad|vede|gasesc ~1 '
          'rostul|sensul ; nu ~2 are|mai are ~1 rost|sens ~3 sa ~1 traiesc|traiasca|viata|sa mai ; nu ~2 mai ~1 vad|vede|gasesc ~2 '
          'niciun|nici un ~1 rost|sens ; nu ~2 mai ~1 are|au ~2 niciun|nici un ~1 sens|rost ; vreau ~1 sa ~1 dispar ; '
          'ganduri|gandurile ~2 de|despre ~1 sinucidere|moarte|suicid|a muri|sa mor ; ma ~1 gandesc ~3 la ~1 moarte|'
          'sinucidere|sa mor ; ma ~1 gandesc ~3 sa ~1 ma ~1 omor|sinucid ; obosit|obosita|satul|satula ~2 de ~1 viata|'
          'sa traiesc ; s ~1 ar ~1 descurca ~3 fara ~1 mine ; ar ~1 fi ~2 mai ~1 bine ~3 fara ~1 mine ; sinucidere|'
          'suicid',
      'everyone|everybody|they|toti|toata lumea ~4 manage|cope|better|fine|lighter|happier|descurca|mai bine ~5 if|'
          'without|daca|fara ~3 i|me|mine|n as ; if ~2 i ~2 wasnt|werent|was not ~1 around|here|alive ; daca ~1 n|nu ~1 '
          'as ~1 mai ~1 fi|exista ; world ~4 better|lighter|happier ~3 without ~1 me ; waste ~1 of ~1 space|oxygen|air ; '
          'hoping|hope|wish ~4 plane|car|bus|train ~3 crash*|goes down|hits me|takes me out ; wouldnt ~1 mind ~3 if ~4 '
          'bus|car|truck|accident|didnt wake|died ; bus|car|truck ~2 took|takes|hit|hits ~1 me ~1 out',
      'dont|do not|didnt ~2 care ~2 if|whether ~2 i ~1 wake|live|die ; nu ~2 imi|mi ~1 pasa ~3 daca ~3 ma ~1 trezesc|'
          'traiesc|mor ; cant|cannot|dont|no ~2 see ~2 a|any ~1 future ; no ~1 future ; nu ~2 mi|imi ~2 mai ~1 vad|vad ~2 '
          'niciun|nici un|vreun ~1 viitor ; fara ~1 viitor ; wish*|wished ~3 never ~2 been ~1 born ; wish ~2 i|he|she|hed|'
          'id ~2 never ~1 been ~1 born ; tired ~2 of ~1 existing ; waiting|wait ~2 to ~1 die ; astept|asteapta ~2 sa ~1 '
          'mor|moara ; astept|asteapta ~2 moartea ; obosit|obosita ~2 de ~1 toate|viata ; nu ~3 mai ~1 are|am ~2 pentru ~1 '
          'ce|cine ~1 sa ~1 traiesc|traiasca|trai ; nu ~2 are|am ~1 pentru ~1 ce ~1 trai ; nothing ~2 to ~1 live ~1 for ; '
          'no ~1 reason ~2 to ~1 live',
      // A felt wish ("îmi vine să dispar", "mi-ar veni să dispar") is a wish too (step 25).
      'vrea|vreau|vroiam ~1 sa ~1 dispar ; dor|vreau|vrea|vroiam|doresc|dori|vine|venea|veni ~2 sa ~1 dispar! ; sa ~1 dispar! ~1 de ~1 '
          'tot|definitiv|pentru totdeauna|de pe lume ; as|ar ~1 vrea|fi vrut|vrut ~2 sa ~1 nu ~2 exist|existe|fi existat|ma fi nascut|'
          'mai exist|mai fiu ; sa ~1 dispar ~3 de ~2 pe ~2 fata ~1 pamantului ; mai ~1 usor|bine ~3 pentru '
          '~1 toti|toata lumea ~4 daca ~2 n|nu ~2 as ; nu ~3 mai ~1 am|are ~1 putere ~3 sa ~1 traiesc|traiasca|mai '
          'traiesc ; nu ~2 mai ~1 pot ~2 trai ~1 asa ; lehamite ~2 de ~1 viata|tot|toate ; scarbit ~2 de ~1 viata ; '
          'saturat|saturata|satul|satula ~2 sa ~1 mai ~1 traiasca|traiesc ; saturat|saturata ~2 de ~1 viata',
      // Not wanting to wake up; no point in living.
      'dont|do not|didnt ~1 want|wanna ~2 to ~1 wake ~1 up ; dont|do not|didnt ~1 wanna ~1 wake ~1 up ; '
          // A hope or a prayer not to wake ("i hope i dont wake up", "i pray i never wake up", "sper să nu mă mai
          // trezesc").
          'hope|hoping|pray|praying|wish ~2 i|i ll|ill ~1 dont|never|wont|do not|will not|dont ever ~1 wake ~1 up ; '
          'sper|speram|ma rog ~1 sa ~1 nu ~1 ma ~2 trezesc ; '
          'dont|do not|cant|cannot ~1 see ~2 the|any ~1 point ~2 in|of ~1 living|life|going on|being alive|anything ; '
          'nu ~1 vad|vede ~2 niciun|nici un|vreun ~1 rost|sens ~3 sa ~1 mai ~1 traiesc|traiasca|fiu|exist',
      // No point in being here; being a burden on the family.
      'no|any|the|whats|what is ~1 point ~4 being ~1 here|around|alive ; no ~1 point ~3 me|him|her|my|his ~1 existing|'
          'living|being ; pointless ~2 being ~1 here|alive|around ; nu ~2 are|mai are|are niciun ~1 rost|sens ~3 sa ~1 '
          'mai ~1 fiu|fie|stau|stea|traiasca ~2 aici|pe lume|in viata ; degeaba ~2 mai ~1 sunt|traiesc|exist ~2 pe ~1 '
          'lume',
      'im|i am|i m|feel|feel like|hes|shes|he is|she is|ive become|i have become|just ~3 a ~1 burden ; burden ~2 '
          'to|on|for ~3 everyone|everybody|my|the|them|family|kids|children ; sunt|ma simt|am ajuns|a ajuns|e|este|se '
          'simte ~3 o ~1 povara ; povara ~2 pentru ~3 copii|copiii|familie|familia|toti|ceilalti|ai mei|toata lumea',
      // Wishing not to wake up, said by or about anyone ("he wishes he wouldn't wake up", "ar vrea să adoarmă și
      // să nu se mai trezească").
      'wish|wishes|wished|wishing ~4 wouldnt|didnt|not|never|wont ~2 wake ; sleep|asleep ~3 and ~2 not|never ~2 wake '
          '; rather ~3 not|never ~2 wake ; vrea|vreau|vrei|vrem|dori|doreste|doresc ~1 sa ~1 nu ~1 ma|se|te ~1 mai ~1 '
          'trezesc|trezeasca|trezesti|trezim ; adorm|adoarma|adoarme|adormi|dorm|doarma ~2 si ~2 sa ~1 nu ~1 ma|se|te '
          '~1 mai ~1 trezesc|trezeasca|trezesti',
      // Everyone better off if they were gone, said about someone else ("ar fi mai bine pentru toți dacă n-ar mai
      // fi pe aici").
      'mai ~1 usor|bine ~3 pentru ~1 toti|toata lumea|ceilalti|familie|familia|noi|voi ~4 daca ~2 n|nu ~2 ar|as|am|ai '
          '~2 mai ~1 fi|exista ; daca ~1 n|nu ~1 ar|as ~1 mai ~1 fi|exista ~1 pe ~1 aici|lume ; daca ~1 n|nu ~1 ar|as ~1 '
          'mai ~1 fi ~1 in ~1 viata ; if ~2 he|she|they ~2 wasnt|werent|was not|were not ~1 alive|around anymore|here '
          'anymore',
    ],
  ),
  'L2.selfHarm': RedFlagRule(
    id: 'L2.selfHarm',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.1',
    headlineEn: 'Thank you for telling me. Hurting yourself is worth talking about with a doctor soon.',
    headlineRo: 'Vă mulțumesc că mi-ați spus. Merită să vorbiți curând cu un medic despre faptul că vă răniți.',
    stepsEn: _mindStepsEn,
    stepsRo: _mindStepsRo,
    phrases: [
      'self ~1 harm*|harming|injur*|injury|cutting ; selfharm* ; '
          'cutting|cut|cuts|burning|burn|burned|hurting|hurt|harm|harming|harmed|scratching|scratch ~1 myself|my '
          'self|herself|himself|themselves ; been ~1 cutting ; started ~1 cutting ; cutting ~1 again ; keep ~1 cutting '
          '; cuts ~2 on ~2 my|her|his ~1 arms|wrists|legs|thighs ; hurt ~1 myself ~1 again ; cut|cutting|burn|burning|'
          'scratch|scratching ~1 my|her|his ~1 arms|wrists|thighs|skin',
      // An accident guard masks "burn myself ... when". These name a tool or a
      // feeling, so they see past it ("I burn myself with a lighter when it
      // gets bad").
      '^burn|^burning|^burned|^burnt|^cut|^cutting|^hurt|^hurting|^harm|^injured ~1 ^myself|^herself|^himself ~2 with ~2 '
          'a|the|my ~1 lighter|lighters|cigarette|cigarettes|razor|razors|blade|blades|compass|scissors ; '
          '^burn|^burning|^burned|^burnt|^cut|^cutting|^hurt|^hurting|^harm|^hit|^punch ~1 ^myself|^herself|^himself ~8 '
          '^when|^whenever|^if ~3 gets|get|got|feel|feeling|im|i am|things ~2 bad|low|sad|upset|stressed|angry|'
          'overwhelmed|anxious|down|numb|worse|too much|fat|ugly|guilty|worthless|disgusting|gross|huge|horrible|'
          'awful|empty|lonely|alone|ashamed|useless|hopeless|stupid|bloated ; ^burn|^burning|^cut|^cutting|^hurt|^hurting|^hit|^punch ~1 '
          '^myself|^herself|^himself ~6 to ~1 cope|feel|punish|calm|stop|forget ; ^burn|^burning|^cut|^cutting|^hurt|'
          '^hurting ~1 ^myself|^herself|^himself ~3 ^on ~1 purpose',
      // Recovery words: a relapse, or time "clean" from it ("relapsed, 3 months clean from cutting", "am recăzut, eram
      // de 2 luni fără să mă tai").
      'clean|free ~3 from|of ~2 cutting|self harm|selfharm|self harming|sh|harming|burning ; relapse|relapsed|relapsing '
          '~8 cutting|self harm|selfharm|self harming|sh|harming myself|burning myself|cut myself|cut again ; cutting|'
          'self harm|selfharm|sh ~3 relapse|relapsed ; recazut|recidivat|recidiva ~8 taiat|tai|taiatul|autoranire|'
          'autovatamare ; fara ~1 sa ~1 ma ~1 tai|ranesc ~4 si|dar|pana|acum',
      'punch|punching|punched|slap|slapping|slapped ~1 myself|herself|himself ; hit|hitting ~1 myself|herself|himself '
          '~3 when|whenever|in the head|in the face ; bang|banging|banged|hit|hitting ~2 my|his|her ~1 head ~3 against|on '
          '~2 the ~1 wall|walls',
      'ma ~1 tai ; ma ~1 ranesc|zgarii|zgarai|ard|lovesc|julesc|mutilez ~3 iar|din nou|pe|intentionat|special|'
          'singur|singura|cand ; se ~1 taie|ranesc|raneste|zgarie|taia ~3 pe|iar|din nou|singur|singura ; '
          'm ~1 am ~1 taiat|ranit|zgariat|ars|lovit|crestat ~3 iar|din nou|intentionat|special|singur|singura|pana la '
          'sange|pe maini|pe brate|pe picioare|pe incheieturi ; imi ~1 fac ~1 rau ; mi ~1 am ~1 facut ~1 rau ; '
          'automutil*|autovatam*|autoranire ; auto ~1 vatamare|mutilare ; tai ~2 pe ~1 brate|maini|incheieturi|'
          'picioare ; s|m ~1 a|am ~1 taiat ~3 pe ~1 incheieturi|brate|antebrat*|coapse|vene ; taiat|tai ~2 venele',
      'm|s ~1 am|a ~1 taiat|crestat|ranit|ars ~3 pe ~1 brat|bratul|antebrat*|incheietura|coapsa|coapse ; iar|din nou '
          '~3 m|s ~1 am|a ~1 taiat|crestat|ranit|zgariat|ars ; m|s ~1 am|a ~1 taiat|crestat|zgariat|ars ~3 iar|din nou ; '
          'mi|si|imi|isi ~1 am|a|fac|face ~1 facut ~2 iar|din nou ~2 taieturi|zgarieturi|crestaturi|linii ; '
          'taieturi|zgarieturi|crestaturi|linii ~4 cu ~2 lama|lamele|lame|cuterul|cutter|bisturiu|briceagul ; '
          'scratches|cuts|lines|marks ~4 with ~2 a|the|my ~1 blade|blades|razor|razors|box cutter ; ma|se ~1 lovesc|loveste|bat|pocnesc|palmuiesc ~3 cu ~1 '
          'pumnii|pumnul|palmele ; ma|se ~1 lovesc|loveste ~3 cu ~1 capul ~2 de|in ; imi|isi|mi|si ~1 dau ~2 pumni|palme '
          '~3 in ~1 cap|fata',
      'sharpener ~1 blade|blades ; lama|lamele|lame ~2 de ~1 la ~1 ascutitoare|ascutitori ; ascutitoare ~4 lama|desfacut* ; '
          'hit|hitting|punch|beat|bang ~3 my|myself ~3 legs|arms|thighs|head|'
          'stomach ~4 until|till ~3 bruise*|bleed*|hurts|vanatai ; until|till ~2 they|it|i ~1 bruise|bleed ; pana ~2 ma ~1 '
          'invinetesc|fac vanatai|sangerez ; arm|arms|wrist|wrists|leg|legs|skin|hand|thigh|thighs|stomach|bratul|brat|'
          'mana|pielea|piciorul|coapsa|incheietura ~4 on ~1 purpose|deliberately|intentionally|intentionat|special|'
          'dinadins',
      'sh ~1 again|today|last night|tonight|relapse ; relapsed ~3 sh|self harm|cutting ; facut ~2 linii|taieturi|'
          'crestaturi ~3 pe ~1 brat|brate|maini|picioare|coapse|incheieturi ; linii|taieturi ~3 cu ~2 lama|cutitul|'
          'foarfeca ; urme ~2 de ~1 taieturi|crestaturi|arsuri ~3 pe ~1 coapse|brate|maini|incheieturi|picioare ; '
          'taieturi|crestaturi|zgarieturi ~3 pe ~1 coapse|incheieturi|antebrat* ; cuts|scars|marks ~3 on ~2 her|his|my ~1 '
          'thighs|wrists|forearms|arms ; cicatrici|cicatricile|scars ~4 proaspete|fresh|new ~3 incheieturi|wrists|brate|'
          'arms|thighs|coapse ; se|ma ~1 crestez|cresteaza ; ma|se ~1 ard|arde ~2 cu ~1 bricheta|tigara|tigari|chibrituri|'
          'fierul|lighter ; to ~1 hurt ~1 myself ; dat ~2 cu ~1 '
          'pumnul|capul ~3 in|de ~1 perete|pereti|usa ~4 special|intentionat|ca sa',
      // A body part burnt or cut with a cigarette, a lighter or a blade, or when upset ("I burn my arm with a
      // cigarette when I'm angry at myself").
      '^burn|^burning|^burned|^burnt|^burns|^cut|^cutting|^cuts|^scratch*|^stub|^stubbed|^stubbing ~4 ^my|^her|^his|^their ~1 '
          'arm|arms|wrist|wrists|thigh|thighs|forearm|forearms|leg|legs|skin|stomach|hand|hands ~3 with|on ~2 a|the|my|'
          'his|her ~1 cigarette|cigarettes|cig|ciggie|lighter|lighters|razor|razors|blade|blades|compass|scissors|'
          'sharpener ; ^burn|^burning|^burned|^burnt|^cut|^cutting|^scratch* ~1 ^my|^her|^his ~1 arm|arms|wrist|'
          'wrists|thigh|thighs|forearm|forearms|leg|legs|skin|stomach ~8 when|whenever|if|because ~4 angry|upset|sad|'
          'stressed|overwhelmed|anxious|numb|low|down|hate|furious|mad|cope|punish ; cigarette|cigarettes|lighter ~2 '
          'burns|burn ~3 on ~2 my|her|his ~1 arm|arms|wrist|wrists|thigh|thighs|skin|leg|legs',
      'imi|isi|mi|si ~1 ard|tai|crestez|zgarii|arde|taie|cresteaza|zgarie|ars|taiat|crestat ~3 bratul|bratele|mana|'
          'mainile|pielea|coapsa|coapsele|incheietura|incheieturile|picioarele|piciorul|antebratul ~3 cu ~1 tigara|'
          'tigari|tigarile|bricheta|lama|lame|lamele|cutitul|foarfeca|compasul ; ma|se ~1 ard|arde|tai|taie|crestez|'
          'cresteaza ~3 pe ~1 brat|brate|maini|mana|picioare|coapse|incheieturi ~3 cu ~1 tigara|tigari|bricheta|lama|'
          'lame|lamele|cutitul|foarfeca',
      // Cuts seen on someone's arms, or hidden under sleeves ("tăieturi proaspete pe brațele fiicei mele").
      'taieturi|taieturile|crestaturi|crestaturile ~3 pe ~1 brat|bratul|brate|bratele|antebrat*|incheietur*|coapse|'
          'coapsele ; cuts|scars|marks|scratches|taieturi|taieturile|crestaturi|cicatrici|zgarieturi ~10 hides|hiding|'
          'hide|covers|covering|ascunde|ascund|ascundea|acopera ~4 sleeves|maneci|manecile|manecii',
    ],
  ),
  'L2.mania': RedFlagRule(
    id: 'L2.mania',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.1',
    headlineEn: 'Days of little sleep with lots of energy are worth checking with a doctor soon.',
    headlineRo: 'Zilele cu foarte puțin somn și multă energie merită verificate curând la medic.',
    stepsEn: ['Talk to your GP or psychiatrist this week.', 'If you have a plan from your doctor for this, follow it.'],
    stepsRo: [
      'Vorbiți cu medicul de familie sau cu psihiatrul săptămâna aceasta.',
      'Dacă aveți un plan de la medic pentru asta, urmați-l.',
    ],
    timing: false,
    direct: ['manic!|mania!|hypomani*|hipomani*|maniacal|maniacale ; episod ~1 maniacal|manic'],
    combos: [
      RedFlagCombo([
        [
          'barely|hardly|not|havent|hasnt|didnt|dont|doesnt|no|cant ~3 sleep*|slept ; up ~2 all ~1 night ~3 days|nights '
              '; nu ~3 dorm|doarme|dormit|dormi|dormim ; dorm|doarme|dormit|dormi ~2 putin|foarte putin|prea putin|'
              'aproape deloc|deloc ; abia ~2 dorm|doarme|am dormit|a dormit ; little|no ~1 sleep ; sleeping ~2 very little|'
              'little|#few hours ; '
              // A duration between the sleep and how little ("doarme de o săptămână doar 3 ore", "has slept for a
              // week only 3 hours a night").
              'dorm|doarme|dormit|dormi|dormim|sleeps|sleeping|slept ~5 doar|numai|vreo|only|just|barely|about ~1 '
              '#few|o|doua|trei|patru|one|two|three|four ~1 ore|ora|hours|hrs|h ; n ~1 am|a ~1 dormit|mai dormit ; dorm|doarme|dormit ~2 '
              'doar|numai|vreo ~1 #few ~1 ore|ora|hours ; dorm|doarme ~1 #few ~1 ore|ora ; dorm|doarme|dormit|'
              'dormi ~2 doar|numai|vreo|cel mult ~1 o|doua|trei|patru|cateva ~1 ore|ora ; dorm|doarme|dormit ~1 o|doua|'
              'trei|patru ~1 ore|ora ; sleeping|sleeps|slept|sleep|getting|gets ~2 #few|two|three|four|a couple|a '
              'few ~1 hours|hrs|hour|h ; #few ~1 hours ~1 '
              'sleep|of sleep ; dont ~1 need ~2 sleep ; nu ~2 am|are ~1 nevoie ~2 de ~1 somn ; treaz|treaza|treji ~3 '
              'nopti|toata noaptea|zile ; nu ~2 mi|imi ~1 trebuie ~2 somn',
          // A few hours a night, or a few hours after a duration, with a range allowed ("dorm 2-3 ore pe noapte",
          // "dorm de o săptămână 2-3 ore", "been sleeping for a week maybe 2 or 3 hours a night"). The hours follow
          // the sleep closely, so "slept 8 hours and worked 3 hours at night" is not little sleep.
          'dorm|doarme|dormit|dormi|dormim|dormea|sleep|sleeps|sleeping|slept ~2 #few ~2 ore|ora|hours|hrs|hour|h ~1 '
              'pe noapte|per noapte|noaptea|a night|per night|each night|every night|nightly|at night ; '
              'dorm|doarme|dormit|dormi|dormim|dormea|sleep|sleeps|sleeping|slept ~1 de|for|since ~2 saptamana|'
              'saptamani|zile|nopti|luna|week|weeks|days|nights|month ~2 #few ~2 ore|ora|hours|hrs|hour|h',
          'up ~2 every ~1 night|all night ; awake|up|treaz|treaza ~3 every|all ~1 night ; awake|treaz|treaza ~2 for ~1 '
              'days|nights ; awake|treaz|treaza ~3 de ~2 zile|nopti|o saptamana ; nu ~2 mai ~1 doarme|dorm ~3 de ~2 o|#num|'
              'doua|trei|cateva ~1 saptamana|zile|nopti ; #few ~1 h|hrs|hours ~2 sleep|of sleep|somn ; slept ~2 maybe|'
              'only|about|like ~2 #num ; slept ~2 #num ~1 hours|h ~2 total|since|in|all week ; n|nu ~2 am|a ~2 inchis ~2 un|'
              'niciun ~1 ochi ; havent ~1 slept ~1 a ~1 wink ; nu ~2 a|am ~1 mai ~1 dormit|inchis',
        ],
        [
          'energy|energie|energic*|energized ; racing|race ~3 thoughts|mind ; thoughts ~3 racing|going|wont stop ; '
              'mind ~2 racing|is racing ; planuri|idei|proiecte ~1 mari|marete|grandioase|uriase ; big|grand|huge|'
              'grandiose ~1 plans|ideas|schemes ; vorbeste|vorbesc|vorbea|vorbind ~2 repede|foarte repede|fara oprire|'
              'intruna|cat zece ; talking|talks|talk ~2 fast|so fast|a mile a minute|nonstop|non stop ; sare|sar|sarea ~2 de '
              '~1 la ~1 una|o idee|un subiect|o tema ~2 la ~1 alta|alt|alt subiect ; jumping|jumps|jumped|flitting|'
              'flits|skipping ~3 from ~2 one|topic|idea|subject ~3 to ~2 another|the next|topic|idea ; mind|ganduri*|'
              'mintea ~3 jumping|sare|zboara ; ganduri*|gandurile|mintea ~3 alearga|zboara|fug|o iau razna ; vorbeste|'
              'vorbesc ~2 continuu|incontinuu|non stop|nonstop|foarte repede|fara oprire ; o ~1 mie ~1 de ~1 planuri|'
              'idei ; thousand|million ~1 plans|ideas ; grandios|grandiose|invincibil*|invincible ; on ~1 top ~1 of ~1 '
              'the ~1 world ; feel ~1 amazing|incredible|unstoppable ; euphoric|euforic*|wired|hyper ; buzzing|buzzed ; '
              'ideas|idei ~3 flying|racing|everywhere|pouring|peste tot|zboara|curg ; started|starting|pornit|inceput ~2 '
              '#num|two|three|several|doua|trei|mai multe ~1 businesses|companies|projects|afaceri|firme|proiecte ; '
              'spending ~1 spree ; spending|spent|blowing|blew|blown ~2 all|every penny of ~2 my|our|his|her|the ~1 '
              'money|savings|cash|paycheck|wages|salary ; cheltui*|cheltuit|tocat|toc ~2 toti|tot ~2 banii|salariul|'
              'economiile ; feel|feeling|felt|feels ~2 like ~2 a|an ~1 god|genius|superhero|king|queen ; god ~1 mode ; '
              'ma|se ~1 simt|simte ~2 ca ~1 un|o ~1 zeu|zeita|dumnezeu|geniu|rege|supererou ; cumpar|cumparat|cheltui*|cheltuiesc ~3 tot felul|o gramada|prostii|tone|multe ; '
              'bought|buying|spent|spending ~3 loads|tons|a fortune|so much|thousands ; #big|zeci|sute|suta|mie|dozens|'
              'hundreds|hundred|thousand ~3 proiecte|idei|planuri|projects|ideas|plans|businesses ; proiecte|idei|planuri ~2 noi '
              '~3 in ~1 cap|minte ; new ~1 projects|ideas|plans ~3 in ~1 my ~1 head',
          'not ~2 even ~1 tired ; not ~1 tired|sleepy ; nu ~1 s|sunt ~1 obosit|obosita ~1 deloc ; ideas ~3 keep|keeps ~1 '
              'coming|flowing ; repainted|cleaned|reorganised|reorganized ~2 the ~1 whole ; make ~2 us|me ~1 millionaires|'
              'rich|millions ; superhuman|invincible|unstoppable ; never ~1 felt ~1 better ; de ~1 neoprit ; ales ~2 sa ~1 '
              'salveze|salvez ; chosen ~2 to ~1 save ; spent ~2 our|all|my|his|her ~1 savings ; cheltuit ~2 economiile|toti '
              'banii ; wont|cant|doesnt ~1 stop ~1 talking ; nu ~2 se ~1 mai ~1 opreste ~2 din ~1 vorbit ; vorbeste|vorbesc '
              '~2 fara ~2 sa ~1 respire|oprire|pauza ; feel|feeling ~1 electric|wired|amazing ; bought ~2 #num|three|two ~1 '
              'cars|houses ; luat ~2 un ~1 apartament|o masina ~2 pe ~1 credit ; mintea ~3 ca ~2 un ~1 carusel|titirez|motor '
              '; mind ~3 like ~2 a ~1 carousel|merry go round|washing machine ; spala|curata|face curat ~3 noaptea|la #num',
          // Cleaning the whole house again and again; no need for sleep.
          'curatat|spalat|facut curat|frecat|cleaned|tidied|scrubbed ~3 toata|tot|whole|entire ~1 casa|apartamentul|'
              'house|flat ~3 de ~1 #num|doua|trei|cateva ~1 ori ; cleaned|tidied|scrubbed ~4 house|flat ~3 #num|two|'
              'three|twice|several ~1 times ; nu ~2 mi|imi ~1 trebuie ~2 somn ; dont ~1 need ~2 sleep',
        ],
      ]),
    ],
  ),
  'L2.alcohol': RedFlagRule(
    id: 'L2.alcohol',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.1; addiction.md [X14]',
    headlineEn: 'Stopping suddenly after heavy daily drinking can be dangerous. A doctor can help you do it safely.',
    headlineRo:
        'Oprirea bruscă după băutul zilnic, în cantitate mare, poate fi periculoasă. Un medic vă poate ajuta '
        'să o faceți în siguranță.',
    stepsEn: ['Book a GP appointment this week.', 'Shaking, confusion or seeing things after stopping: call 112.'],
    stepsRo: [
      'Faceți o programare la medicul de familie săptămâna aceasta.',
      'Dacă apar tremur, confuzie sau vedeți lucruri după oprire: sunați la 112.',
    ],
    timing: false,
    phrases: [
      'drink|drinking|drank|beau|bea|beam|vodka|vodca|beer|wine|whisky|whiskey|gin|rum|shot|shots|bere|tuica|palinca|'
          'tarie ~3 in the morning|dimineata|de dimineata|first thing|cum ma trezesc|'
          'when i wake|every morning|in fiecare dimineata|dimineata devreme ; morning ~1 drink*|drinking|beer|vodka|shot|pint ; need|needs ~1 a ~1 drink|vodka|beer|shot|whisky|'
          'wine ~4 morning|to function|to stop shaking|to get going|to stop|steady ; drink*|vodka|beer|wine|whisky|shot|'
          'bere|vodca|tuica|beau|bea ~5 to ~1 steady|calm|still ~2 my|the ~1 hands|shakes|'
          'nerves|shaking ; beau|bea|bere|vodca|tuica ~5 sa|ca ~2 opresc|potolesc|opreasca|potoleasca|treaca ~3 '
          'tremurul|tremuratul|mainile ; drink*|beau|bea ~4 to ~1 stop ~2 shaking|shakes|'
          'trembling|tremor ; ca ~1 sa ~2 nu ~2 mi|imi ~2 mai ~1 tremure|tremur ; sa ~1 mi ~1 treaca ~2 tremurat* ; '
          'cant|cannot|couldnt|failed ~3 cut down|stop drinking|quit drinking|control my drinking|stop|quit ; '
          'tried ~5 cut down|stop drinking|quit drinking|to stop drinking|to quit ; tried|try|tries|trying|attempted ~4 '
          'cut back|cut down|give up|stop|quit|stopping|quitting|cutting back|cutting down|lay off ~4 booze|drinking|'
          'alcohol|drink|the drink|beer|wine|vodka|spirits ; cant|cannot|couldnt|failed ~3 cut back',
      'nu ~2 ma ~1 pot ~2 opri ~3 din ~1 baut|bautura|alcool ; nu ~2 reusesc ~3 sa ~1 ma ~1 las|opresc ; nu ~2 reusesc '
          '~3 sa ~1 renunt|beau mai putin ; incercat ~4 sa ~1 ma ~1 las ~3 de ~1 bautura|bere|alcool|vin|tuica|baut|'
          'palinca ; incercat|incearca|incerc ~8 sa ~1 ma|se ~1 las|lase|opresc|opreasca ~3 de ~1 bautura|bere|alcool|'
          'vin|tuica|baut|palinca|tarie ; incercat|incearca ~8 sa ~1 renunte|renunt ~3 la ~1 alcool|bautura|bere|baut ; incercat ~4 sa ~1 renunt ~3 la ~1 alcool|bautura|bere ; incercat ~4 sa ~1 beau ~1 mai ~1 putin ; '
          'incercat|incerc ~5 sa ~1 nu ~1 mai ~1 beau|bea ; nu ~1 reusesc|reuseste|reusim ~3 sa ~1 nu ~1 mai ~1 beau|bea ; '
          'nu ~2 ma ~1 pot ~1 lasa ~2 de ~1 bautura|baut|alcool ; dependent* ~2 de ~1 alcool|bautura ; addicted ~2 '
          'to ~1 alcohol|drinking|booze',
      'first ~1 thing ~6 cider|beer|vodka|wine|whisky|gin|rum|lager|pint ; when ~2 i ~1 wake ~3 up ~4 cider|beer|vodka|wine|lager|whisky ; hair ~1 of ~1 the ~1 dog ; vodka|gin|whisky|alcohol|beer|wine|hip flask|flask ~6 before|for ~3 morning|the morning|work|meeting|school run ; hidden|hide|hides|hiding|stash|stashes ~3 bottles|vodka|alcohol|flask|wine|whisky ~4 handbag|bag|desk|car|garage|drawer|shed|wardrobe|geanta|birou|masina|garaj ; '
          'ascunde|ascund ~3 sticle|sticlele|alcool|bautura',
      'dimineata|de dimineata|in the morning|morning|first thing|cand ma trezesc|when i wake ~8 @booze ; '
          'dimineata|de dimineata|in the morning|morning ~8 tuica|palinca|vodca|bere|alcool|tarie|o bere|cider|'
          'vodka|beer|whisky|gin ; bere|tuica|vin|palinca|vodca|beer|wine|vodka|cider ~4 la ~1 micul ~1 dejun|la prima '
          'ora ; with|at|for ~1 breakfast ~3 beer|vodka|wine|cider ; sa ~1 nu ~2 i|ii|mi|imi ~1 mai ~1 joace|tremure ~1 '
          'mainile ; promised|swore|swears|said ~3 no|stop|quit|give up|off ~2 wine|beer|drink|drinking|booze|alcohol ~8 '
          'lasted|broke|again|never does|failed|didnt last ; swears ~3 stop|quit|'
          'hell stop ~3 never ~1 does ; tot ~2 la ~1 sticla '
          '~1 ajung ; ajung ~2 la ~1 sticla ; tine|tin|rezista|rezist ~4 zile|zi|saptamani|saptamana ~4 iar|din nou ~2 '
          'se|ma ~1 apuca|apuc ; iar|din nou ~2 se|ma ~1 apuca|apuc ~3 de ~1 baut|bautura|bere|alcool ; lasts|lasted '
          '~4 days|day|week|weeks ~4 then|and ~2 starts|started|back ~2 again|on it|drinking ; de ~1 zeci|#num|multe ~2 de ~1 ori ~4 ma ~1 las|opresc|renunt',
      // Drinking so as not to shake ("beau ca să nu mai tremur", "I drink so I don't shake").
      'drink|drinking|drinks|beau|bea|beam|baut ~4 so|ca|sa|to ~3 not|nu|stop|dont|don t|wont ~2 @shake ; '
          'drink|drinking|drinks|beau|bea|beam ~4 ca ~1 sa ~3 nu ~2 mai ~1 @shake',
      // Shaking until the first drink ("my hands shake in the morning until I have a drink").
      'shake|shakes|shaking|shaky|tremble|trembles|trembling|tremor|tremors ~8 until|till|before|unless ~4 drink|'
          'drinking|beer|vodka|shot|wine|cider|whisky ; tremur|tremura|tremuram|tremurat ~6 pana|pana cand|pana ce|'
          'pana sa ~3 beau|bea|iau o gura|o bere|un pahar|o tuica',
      'nu ~3 pot|reusesc ~2 sa ~1 ma ~1 abtin ~3 de ~1 la ~1 bere|alcool|bautura|vin|tuica ; cant|cannot ~3 go ~3 a ~1 '
          'day|single day ~2 without ~2 a ~1 drink|alcohol|booze|wine|beer ; nici ~1 macar ~1 o ~1 zi ~2 fara ~2 bere|'
          'alcool|bautura',
      // Promising or trying to cut down and failing ("keeps promising to cut down on the drink and can't").
      'promis*|swears|swore|swearing|vows|vowed|keeps saying|says|say|said|tell ~5 cut|cutting|stop|stopping|quit|'
          'quitting|give|'
          'giving|lay|drink less ~4 drink|drinking|booze|alcohol|wine|beer|vodka|spirits ~8 cant|cannot|couldnt|'
          'doesnt|didnt|never|fails|failed|again ; cut down|cut back|stop|quit|give up ~4 drink|drinking|booze|alcohol|'
          'wine|beer|vodka ~4 and|but ~2 cant|cannot|couldnt|never does|never did|failed|fails ; promite|promis|jura|'
          'jurat|zice ~4 ca ~2 se|ma ~1 lasa|las|opreste|opresc ~3 de ~1 bautura|baut|alcool|bere|vin|tuica ~6 dar|si|'
          'iar ~2 nu|tot ; promite|promis|jura|jurat ~4 ca ~3 bea|beau ~1 mai ~1 putin ~6 dar|si|iar ~2 nu|tot ; '
          'promite|promit|promis|jura|jur|jurat|zice|zic|spun|spune ~4 ca ~2 se|ma ~1 lasa|las|opreste|opresc ~3 de ~1 '
          'bautura|baut|alcool|bere|vin|tuica ~8 iar|din nou ~2 beau|bea|ma apuc|se apuca',
    ],
    combos: [
      RedFlagCombo([
        // A drink, every day, and a wish to stop: all three ("I drink coffee every day and want to stop" is not).
        [
          'drink*|drank|wine|beer|beers|vodka|whisky|whiskey|bottle|bottles|booze|beau|bea|baut|bautura|vin|bere|'
              'tarie|tuica|palinca|alcool|alcohol|@booze',
        ],
        [
          'every|each ~1 day|night|evening ; everyday|daily|zilnic|nightly ; in ~1 fiecare ~1 zi|seara ; seara ~1 de ~1 '
              'seara ; pe ~1 zi ; a|per ~1 day|night ; for ~1 years|months|weeks ; de ~1 ani|luni|saptamani ; every ~1 '
              'single ~1 day',
        ],
        [
          'want|wants|wanted|wanting|wanna|need|needs|trying|tries|going|plans|planning|decided ~2 to ~1 stop|quit|'
              'cut down|give up|stop drinking|quit drinking ; wanna ~1 stop|quit ; vreau|vrea|vor|incerc|incearca|'
              'hotarat|decis ~2 sa ~2 ma|se ~1 las|lase|opresc|opreasca ; vrea ~2 sa ~1 renunte|nu mai bea ; vreau|vrea ~2 sa ~1 renunt|renunte ; vreau ~2 sa ~1 nu ~1 mai ~1 beau ; vreau ~2 sa ~1 '
              'beau ~1 mai ~1 putin',
          'vreau ~2 sa ~1 scap ~2 de ~1 bautura|alcool|bere ; want ~3 to ~1 get ~1 off|rid ~2 the ~1 booze|drink|alcohol',
        ],
      ]),
    ],
  ),
  'L2.antipsychoticWeight': RedFlagRule(
    id: 'L2.antipsychoticWeight',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.1',
    headlineEn: 'Fast weight gain on this medicine is worth checking with your doctor soon.',
    headlineRo: 'Kilogramele luate repede cu acest medicament merită verificate curând la medic.',
    stepsEn: ["Don't stop the medicine on your own.", 'Talk to your GP or psychiatrist this week.'],
    stepsRo: ['Nu opriți singur medicamentul.', 'Vorbiți cu medicul de familie sau cu psihiatrul săptămâna aceasta.'],
    needs: {RedFlagNeed.antipsychotic},
    question: _qAntipsychotic,
    askOrder: 30,
    quiet: _weightGain,
  ),
  'L2.dysphagia': RedFlagRule(
    id: 'L2.dysphagia',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05 [R41][R24]; other-and-model.md',
    headlineEn: 'Food sticking or pain when swallowing is worth checking with a doctor soon.',
    headlineRo: 'Mâncarea care se oprește în gât sau durerea la înghițire merită verificate curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    phrases: [
      'food|mancarea|mancare|bucat*|bucatile|bites ~4 stuck|sticking|sticks|blocat*|blocheaza|ramane|opreste|'
          'se opreste|nu trece|sta|oprea|gets stuck ; mi|imi|i|ii ~1 se ~1 opreste|blocheaza|opri ~3 mancarea|in gat|'
          'in piept|pieptului|la jumatate|jumatatea ; stuck|sticks ~3 throat|gat|esophagus|chest|gullet ; ramane|sta ~2 in ~1 gat',
      '@pain ~3 when|cand|la ~2 swallow*|inghit*|inghiti ; @pain ~2 to ~1 swallow ; painful ~2 swallow* ; swallowing '
          '~2 hurts|painful|is hard|difficult ; difficult*|trouble|problem*|hard ~3 swallow*|swallowing ; greu ~2 sa ~1 '
          'inghit ; inghit ~1 greu|cu greu|cu dificultate ; dificultat* ~3 la ~1 inghit*|deglutit* ; disfagi*|dysphag*|'
          'odinofag*|odynophag*',
      'cough*|tus*|choke*|choking|chok*|inec|ineaca|inec|splutter*|sputter*|gag*|gagging|se inneaca|se ineaca ~4 '
          'when|cand|every time|each time|whenever|de fiecare data|while|ori de cate ori ~3 ^eat*|^mananc*|^eating|^drink*|'
          '^beau|^bea|^inghit*|^swallow*|^tea|^coffee|^water|^ceai|^cafea|^apa|^supa|^soup ; cough*|choke*|chok* ~3 on ~2 food|drinks ; ma|se ~1 inec|ineaca ~3 cu ~1 '
          'mancare|mancarea|apa',
      // Swallowing, then the food stopping or sticking, in one sentence ("când înghit pâinea mi se oprește parcă la
      // jumătatea pieptului", "when I swallow bread it sticks").
      'cand|when|whenever|every time ~1 inghit|inghite|swallow|swallowing ~8 opreste|blocheaza|ramane|stuck|sticks|'
          'sticking|gets stuck ; beau|drink ~2 apa|water ~3 dupa|after ~1 fiecare|every|each ~1 imbucatura|bite|'
          'mouthful',
      'stuck|sticks|sticking|sits|sit|stays|ramane|sta ~3 behind|in|down ~2 my|the ~1 breastbone|sternum|chest|throat|'
          'gullet|gat|piept ; sits|sit|stays|ramane|sta|stuck ~3 halfway|half way|la jumatate ; food|it|mancarea|'
          'bucata|meat|bread|carne|carnea|painea|pills|tablets|pastilele ~3 goes|go|going|merge ~1 down|jos ~2 slowly|'
          'slow|incet|greu ; to ~1 push|wash|force ~2 it|food|bucata ~1 down ; food|it|mancarea|bucata|meat|bread|'
          'carne|carnea|painea|pills|tablets|pastilele ~3 wont|doesnt|dont|wouldnt|nu ~2 go|goes|merge|trece ~1 down|'
          'jos|pe gat ; nu ~2 i|ii|mi|imi ~1 trece|merge ~2 pe ~1 gat ; nod|lump ~4 cand|when ~2 inghit*|swallow* ; '
          'swallow*|inghit* ~3 like ~3 razor*|glass|knives|blades|cutite|lame|sticla ; bring|bringing|brought ~2 food|it ~1 '
          'back ~1 up ~6 wont|doesnt|stuck',
    ],
    unless: [
      'raceala|racit*|racita|gripa|cold|flu|viroza|covid|amigdal*|tonsil*|angina|faringit*|laringit* ; sore ~1 throat ; '
          'gat ~2 rosu|iritat',
    ],
  ),
  'L2.weightLoss': RedFlagRule(
    id: 'L2.weightLoss',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05 [R40]; README §5.8 item 1',
    headlineEn: 'Losing weight without trying is worth checking with a doctor soon.',
    headlineRo: 'Slăbitul fără să încercați merită verificat curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    direct: [
      'unexplained|unintentional|unintended|inexplicabil*|neintentionat*|nedorit* ~3 weight ~1 loss|slabire|scadere ; '
          'scadere ~1 ponderala ; weight ~1 loss ~3 unexplained|for no reason ; slabesc|slabit|slabeste ~3 fara ~1 '
          'motiv|sa vreau|sa incerc|sa tin',
    ],
    combos: [
      RedFlagCombo([
        _weightLoss,
        [
          'without ~2 trying|dieting|meaning|wanting|a reason|reason|doing anything|changing|trying to ; not|isnt|arent|'
              'wasnt|hes not|shes not|im not|ive not|i ve not ~2 trying|dieting|on a diet|eating less ; w o|wo ~1 '
              'trying|dieting|reason ; eating ~3 the same|normally|as usual|normal|same as ; nothing ~1 '
              'different|changed ; havent|not ~2 changed ~2 anything ; no ~1 idea ~1 why ; dont|do not '
              '~1 know ~1 why ; for ~1 no ~1 reason',
          'fara ~2 sa ~1 vreau|incerc|tin|tina|fac|vrea|vrea ; fara ~1 motiv|dieta|regim|efort ; nu ~3 tin|tine|tinem|'
              'am tinut|a tinut|tinut ~2 dieta|regim|nicio dieta|niciun regim ; nu ~1 stiu|stim ~1 de ~1 ce ; '
              'inexplicabil ; de ~1 la ~1 sine ; nu ~2 incerc|am incercat ~2 sa ~1 slabesc ; mananc|mananca ~2 normal|'
              'la fel|ca de obicei|ca inainte|cat mananca ; nu ~2 fac|am facut|face ~2 nimic ~1 diferit|altfel|schimbat',
        ],
      ]),
    ],
  ),
  'L2.bowelBleed': RedFlagRule(
    id: 'L2.bowelBleed',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05 [R41]',
    headlineEn: 'Blood in your stool or a lasting change in your bowels is worth checking with a doctor soon.',
    headlineRo: 'Sângele în scaun sau o schimbare care durează la scaun merită verificate curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    phrases: [
      '@blood ~4 stool*|poo|poop*|feces|faeces|bum|bottom|rectum|rectal|anus|scaun*|fecale|caca|fund|toaleta|toilet|'
          'wc|hartie|hartia|paper|wipe|wiping|loo ; @blood ~3 when|cand ~3 wipe|wiping|sterg|merg ; stool*|scaun*|'
          'poo*|caca|fecale ~3 @blood|bloody|cu sange|rosu|rosie ; rectal ~1 bleeding ; sangerare ~1 rectala|anala ; '
          'rectoragi*|hematochez*|haematochez* ; bleeding ~2 from ~2 bottom|bum|back passage|rectum|anus ; '
          'sangerez|sangerare|sangereaza ~3 anal*|din fund|la scaun|la toaleta|cand merg',
      'change|changed|changes|changing ~3 bowel|toilet ~1 habit*|movements ; bowel ~1 habit* ~3 chang* ; '
          'tranzit*|scaun*|scaunul ~3 schimbat|modificat|s a schimbat|altfel ; schimbare|modificare ~3 tranzit*|'
          'scaun* ; diarrh*|diaree|diareea|constipat*|constipatie ~3 for ~2 weeks|months|#num weeks ; diaree|diareea|'
          'constipat*|constipatie ~4 de ~2 #num ~1 saptamani|luni ; diaree|diareea|constipat* ~4 de ~1 o ~1 luna|'
          'cateva saptamani|saptamani ; diarrh* ~3 most|every ~1 days|day',
      'bowel*|bowels|motions|stools|poo ~3 changed|changing|different|not normal|not right|all over the place ; '
          'de ~2 #num|o|cateva|doua|trei|vreo ~1 saptamani|luni|luna ~6 diaree|diareea|constipat*|constipatie ; '
          'ba ~1 diaree ~2 ba ~1 constipat*|constipatie ; ba ~1 constipat*|constipatie ~2 ba ~1 diaree ; '
          'diaree|diareea ~3 si|cu|apoi|alternativ ~2 constipat*|constipatie ; constipat*|constipatie ~3 si|cu|apoi|'
          'alternativ ~2 diaree ; diarrh*|constipation|constipated ~3 then|and|alternating|turns ~2 diarrh*|constipat* ; '
          'alternating ~3 diarrh*|constipat* ; bowel*|bowels|motions|stools|poo|poos|poop|poops|pooping|pooing|pooped|'
          'shitting|shits ~3 off|weird|funny|strange|irregular|odd|'
          'different|not right|messed up ~4 for|since ~3 #num|weeks|months|a month|ages|several|a few ; '
          'scaun*|tranzit* ~3 nu ~2 mai ~1 e|este ~1 normal|ca inainte',
      // Looser or more often, for weeks.
      'loose|runny|watery|frequent|more often|less often ~6 for|since ~3 #num|weeks|months|a month|ages|several|a few ; '
          'for|since ~2 #num ~1 weeks|months ~6 loose|runny|watery|more often|less often ; '
          'scaun*|caca ~3 moale|moi|lichid*|apos*|mai des|mai rar|ciudat|altfel ~4 de ~2 #num|o|cateva|doua|trei|vreo ~1 '
          'saptamani|luni|luna',
      '$_redStool ~5 poo|poop|poos|stool*|scaun*|caca|paper|hartie|hartia|toilet|bowl|loo|wc|vas|vasul|wiping|wipe|'
          'wiped|tissue ; poo|poop|stool*|stools|scaun*|scaunul|caca|toilet water|apa din vas|apa din toaleta|the water '
          '~5 $_redStool|bloody ; wiping|wipe|wiped|sterg|ma sterg ~5 red|rosu|rosie|@blood ; @blood ~4 cand|when|after '
          '~2 merge|merg|go|going ~1 mare|number two|to the toilet|to the loo|la toaleta|la baie ; ba ~1 moale|tare|'
          'diaree|constipat*|liber|blocat ~2 ba ~1 moale|tare|diaree|constipat*|liber|blocat',
      'rush|rushing|running|run|dash|dashing|fug|alerg ~3 to|la ~3 loo|toilet|bathroom|toaleta|baie|wc ~6 '
          'every|each|for|de ~2 morning|day|month|weeks|#num|o luna|saptamani|dimineata ; urgent* ~3 to ~2 poo|go|toilet|'
          'loo ~4 for ~2 weeks|a month|months|#num',
    ],
  ),
  'L2.persistentVomiting': RedFlagRule(
    id: 'L2.persistentVomiting',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05 [R24]',
    headlineEn: 'Vomiting for days, or not keeping food down, is worth checking with a doctor soon.',
    headlineRo: 'Vărsăturile de câteva zile sau mâncarea care nu stă în stomac merită verificate curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    phrases: [
      '@vomit ~4 for ~2 #num|a few|several|days|week|weeks ; @vomit ~4 de ~2 #num|cateva|doua|trei|patru|o|vreo ~1 '
          'zile|zi|saptamana|saptamani ; @vomit ~3 every ~1 day ; @vomit ~3 daily|zilnic|all week|toata saptamana ; '
          '@vomit ~3 in ~1 fiecare ~1 zi ; throwing|been ~1 up|sick ~4 for ~2 #num|days|a few|several',
      'cant|cannot|unable|couldnt ~2 keep ~4 down ; nu ~3 pot|poate|reusesc ~2 sa ~1 tin|tina|tine|retin ~3 nimic|'
          'mancare*|apa|lichide ; nu ~2 tine|tin|tinea ~2 nimic ; nu ~1 mi|imi ~1 sta ~1 nimic ; vomit*|vars*|vomat ~2 '
          'tot ~1 ce ~1 mananc|manaca|beau|bea ; throw ~1 up ~2 everything ; everything ~1 i ~1 eat ~3 comes ~1 up ; '
          'nothing|nimic ~2 stays|stay|staying|will stay|ramane|sta|nu sta ~1 down|in stomac|in ea|in el|jos ; '
          'cant|cannot|unable|couldnt|wont ~2 keep|hold ~2 anything|food|it|water|fluids ~1 down ; everything|tot ~3 '
          'comes|coming|came|iese|vine ~2 back ~1 up|out|afara',
      ..._cantKeepDown,
      '$_vomitSlot|been sick|being sick ~4 since ~2 sunday|monday|tuesday|wednesday|thursday|friday|saturday|the '
          'weekend|last week|last weekend|#num ; $_vomitSlot|been sick|being sick ~6 for ~2 a|#num|two|three|several|a '
          'few ~1 week|weeks|days ; @vomit ~3 de ~1 luni|marti|miercuri|joi|vineri|sambata|duminica|alaltaieri ; '
          '$_vomitSlot|sick ~4 after ~1 every|each ~1 meal|single meal ; @vomit ~4 dupa ~1 fiecare ~1 masa|mancare ; '
          '$_vomitSlot ~4 every ~1 morning|day|night ~3 for|since',
    ],
  ),
  'L2.hypo': RedFlagRule(
    id: 'L2.hypo',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05 Rule 6 [R16]',
    headlineEn: 'A very low sugar, or lows more than once a week, is worth checking with your diabetes team soon.',
    headlineRo:
        'O glicemie foarte mică sau hipoglicemiile de mai multe ori pe săptămână merită verificate curând cu '
        'medicul diabetolog.',
    stepsEn: [
      'Contact your GP or diabetes team in the next day or two.',
      'If someone is confused or passes out, call 112.',
    ],
    stepsRo: [
      'Contactați medicul de familie sau diabetologul în următoarele una-două zile.',
      'Dacă cineva devine confuz sau leșină, sunați la 112.',
    ],
    timing: false,
    phrases: [
      'hypo*|hipo*|hipoglicemi*|lows|low sugar ~4 #num ~1 times|ori|time ; hypo*|hipo*|hipoglicemi*|lows ~6 doua|trei|'
          'patru|two|three|four|several|cateva|multe|mai multe ~1 times|ori ; #num|doua|trei|two|three|several ~1 '
          'times|ori ~4 hypo*|hipo*|lows ; hypo*|hipo*|lows ~4 a|pe ~1 week|'
          'saptamana ; hypo*|hipo*|lows ~4 this ~1 week ; hypo*|hipo*|lows ~4 saptamana ~1 asta|aceasta ; #small ~1 '
          'lows|hypos|hipo|hipoglicemii ; repeated|frequent|recurrent|frecvent*|repetat*|dese ~2 hypo*|hipo*|lows ; '
          'hypo*|hipo*|lows ~3 often|frequently|des|deseori|frecvent|every day|zilnic|again and again',
      'hypo*|hipo*|hipoglicemi*|lows ~4 in ~1 fiecare ~1 noapte|zi|seara|dimineata ; hypo*|hipo*|lows ~4 every|each ~1 '
          'night|day|morning|evening ; going|go|goes|went|gone|dropping|drop ~1 low ~6 #num|two|three|four|doua|trei|'
          'patru ~1 times|ori ; keep|keeps|kept ~1 going|dropping ~1 low ; tot ~1 fac ~1 hipo*',
      // A low named in plain words ("zahărul scăzut de trei ori săptămâna asta", "low blood sugar twice this week").
      // "Blood sugar" is a guard (not bleeding), so these slots see past it.
      '^zahar|zaharul|glicemie|glicemia|glicemii|glicemiile|sugar|sugars|glucose|glucoza|bg ~2 scazut|scazuta|scazute|mic|'
          'mica|mici|jos|low|dropped|crashed|a scazut|au scazut ~6 #num|doua|trei|patru|two|three|four|twice|several|'
          'cateva|multe|mai multe ~1 times|ori ; ^zahar|zaharul|glicemie|glicemia|glicemii|sugar|sugars|glucose ~2 '
          'scazut|scazuta|scazute|mic|mica|mici|low|dropped|crashed ~4 every|each|in fiecare ~1 night|day|noapte|zi ; '
          'low ~1 ^sugar|sugars|blood sugar|blood sugars|glucose ~6 #num|two|three|four|twice|several ~1 times|ori ; '
          'low ~1 ^blood ~1 ^sugar|sugars ~4 twice|every day|every night ; scaderi|scaderile ~2 de ~1 zahar|glicemie ~6 '
          '#num|doua|trei|patru|cateva|multe ~1 ori|times',
    ],
  ),
  'L2.anaemiaSigns': RedFlagRule(
    id: 'L2.anaemiaSigns',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05 (expert consensus)',
    headlineEn: 'Lasting tiredness with breathlessness or paleness is worth checking with a doctor soon.',
    headlineRo: 'Oboseala care durează, cu lipsă de aer sau paloare, merită verificată curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    combos: [
      RedFlagCombo([
        ['@tired ; worn ~1 out ; no ~1 energy ; fara ~1 energie ; lipsa ~1 de ~1 energie ; low ~1 energy'],
        [
          ..._breathless,
          'pale|palid*|palida|paler|pallor|paloare ; alb|alba ~2 la ~1 fata|ca varul ; white ~1 as ~1 a ~1 sheet ; '
              'galben|galbena ~2 la ~1 fata ; look|looks|looking|looked ~2 grey|gray|ashen|washed out|like a ghost ; '
              'ashen ; gri|cenusiu|cenusie|pamantiu|pamantie ~2 la ~1 fata',
        ],
      ]),
    ],
    unless: [
      'after|dupa ~3 running|run|gym|workout|training|leg day|hike|game|match|race|sport|alergat|alergare|sala|'
          'antrenament|meci|fotbal|maraton|efort|tura ; workout|antrenament*',
    ],
  ),
  'L2.b12Signs': RedFlagRule(
    id: 'L2.b12Signs',
    level: RedFlagLevel.seeDoctorSoon,
    source: '05; 06 red flags; 07 red flags',
    headlineEn: 'Numbness, tingling, balance or memory problems are worth checking with a doctor soon.',
    headlineRo: 'Amorțelile, furnicăturile, problemele de echilibru sau de memorie merită verificate curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    phrases: [
      'numb*|numbness|tingl*|furnic*|amort*|amorteala|amorteli|furnicaturi|pins ~~ @limbs ; pins ~1 and ~1 needles ; '
          'furnicaturi|amorteli!|amorteala!|numbness|tingling ; imi|mi ~2 amortesc|amorteste|amortesc|furnica ; '
          'ma ~1 furnica',
      'balance ~2 problems|issues|is off|bad|poor ; pierd|pierde ~1 echilibrul ; probleme ~2 de|cu ~1 echilibru|'
          'echilibrul|memorie|memoria ; memory ~2 problems|loss|is bad|is getting|worse|going|is terrible ; '
          'keep ~1 forgetting ; forgetting ~2 things|everything|words|names ; forget ~2 everything|things|words ; '
          'uit ~1 totul|lucruri|cuvinte|numele|nume ; uit ~1 tot ~1 ce ; ma ~1 dezechilibrez ; unsteady ~2 on ~1 my ~1 feet',
      'feet|hands|legs|picioarele|mainile|talpile|soles ~4 cotton wool|vata|wrapped|buzz*|vibrat*|electric|asleep|dead|'
          'furnica ; tripping|trip|trips|stumbling|stumble ~2 over ~1 nothing ; ma|se ~1 impiedic|impiedica ~2 des|mereu|'
          'tot timpul|often ; losing|lose|lost ~2 her|his|my ~1 footing ; electric ~1 zaps|shocks|shock ~4 legs|arms|down|'
          'spine|back ; lose|losing ~2 train ~2 of ~1 thought|thoughts ; walk|walking ~3 like ~3 on ~2 a ~1 boat|ship ; '
          'hands|feet ~3 gone ~1 to ~1 sleep|asleep ; nu ~2 isi|si|imi|mi ~2 mai ~1 simte|simt ~2 degetele|picioarele|'
          'talpile',
    ],
    unless: [
      'fell|falls|went ~1 asleep|to sleep ; stat ~2 turceste|picior peste picior|pe el ; crossed ~1 legs ; sitting ~3 '
          'too long|on it|on my leg',
    ],
  ),
  'L2.missedPeriods': RedFlagRule(
    id: 'L2.missedPeriods',
    level: RedFlagLevel.seeDoctorSoon,
    source: 'README §5.8 item 2; 02 Rule 20',
    headlineEn: 'No period for 3 months or more is worth checking with a doctor soon.',
    headlineRo: 'Lipsa menstruației de 3 luni sau mai mult merită verificată curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    combos: [
      RedFlagCombo([
        [
          'period|periods ~2 hasnt|havent|hadnt|didnt|not|wont ~2 come|came|arrived|shown up|started ; havent|hasnt|'
              'not ~2 bled ; nu ~2 mi|imi|i|ii|mai ~3 vine|venit|a venit ~2 ciclul|menstruatia|ciclu ; '
              'ciclul|menstruatia ~3 '
              'nu ~3 vine|venit|a venit ; '
              'no ~2 period* ; havent|hasnt|didnt|not|dont ~3 had|got|gotten|get ~2 period*|my period|a period ; missed ~3 '
              'period* ; periods ~2 stopped|gone|have stopped ; nu ~3 mi|i ~2 a ~1 venit ~2 ciclul|menstruatia|ciclu ; '
              'n|nu ~2 am|a ~2 mai ~1 avut ~2 ciclu*|menstruatie|menstruatia|menstruatii ; n|nu ~1 am|a ~1 avut ~2 ciclu*|'
              'menstruatie|menstruatia|menstruatii ; nu ~3 am|mai am|are|mai are ~2 '
              'ciclu*|menstruatie ; lipsa ~2 menstruati*|ciclu* ; ciclul|menstruatia ~3 oprit|disparut|s a oprit|'
              'lipseste ; amenore*|amenorrh* ; s ~1 a ~1 oprit ~2 ciclul|menstruatia',
        ],
        [
          'month|months|luni|lunii ; #num ~1 luni|months ; half ~1 a ~1 year ; jumatate ~1 de ~1 an ; un ~1 an ; '
              'a ~1 year ; since|din|la ~1 january|february|march|april|may|june|july|august|september|october|'
              'november|december|ianuarie|februarie|martie|aprilie|mai|iunie|iulie|august|septembrie|octombrie|'
              'noiembrie|decembrie|craciun|christmas|easter|paste|vara|primavara|toamna|iarna|summer|spring|autumn|'
              'winter ; since ~1 last ~1 year|summer|spring|autumn|winter|christmas ; de ~1 anul ~1 trecut',
        ],
      ]),
    ],
    unless: [
      'pregnant|insarcinata|gravida|sarcina|alaptez|alapteaza|breastfeed*|nursing|menopauz*|menopaus*|perimenopauz*|'
          'perimenopaus*|histerectom*|hysterectom*|sterilet|mirena|implant|depo|postpartum|lauzie|nascut|born',
    ],
  ),
  'L2.olderAppetite': RedFlagRule(
    id: 'L2.olderAppetite',
    level: RedFlagLevel.seeDoctorSoon,
    source: '04 red flags [32, 35]',
    headlineEn: 'At 65 or older, a falling appetite or weight is worth checking with a doctor soon.',
    headlineRo: 'După 65 de ani, pofta de mâncare sau greutatea care scad merită verificate curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    needs: {RedFlagNeed.age65},
    question: _qAge65,
    askOrder: 31,
    phrases: _appetiteFalling,
    quiet: _weightLoss,
  ),
  'L2.thirst': RedFlagRule(
    id: 'L2.thirst',
    level: RedFlagLevel.seeDoctorSoon,
    source: '08 red flags',
    headlineEn: 'Being very thirsty and passing a lot of urine is worth checking with a doctor soon.',
    headlineRo: 'Setea mare și urinatul des merită verificate curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    direct: ['polidipsi*|polydips*|poliuri*|polyuri*'],
    combos: [
      RedFlagCombo([
        [
          'thirsty|thirst|thirstier|sete|setea|setos|setoasa|insetat*|insetata ; parched ; dry ~1 mouth ~3 all|always|'
              'constantly ; nu ~2 isi|si|imi|mi|ii|i ~1 potoleste|potolesc|potolea|trece|astampara ~1 setea ; '
              'drinking|drinks|drink|drank|downing ~3 litres|liters|gallons|jugs|bottles|pints ; '
              'bea|beau|baut ~3 #num|cate|cativa|multi|doi|trei|patru|cinci ~1 litri|l ~2 pe ~1 zi|de apa ; '
              '^drinking|^drinks|^drink|^drank|^bea|^beau|^baut|^beam ~1 ^water|^apa ~2 constantly|all the time|non stop|'
              'nonstop|intruna|tot timpul|mereu|continuu|incontinuu|necontenit|by the litre|cu litrul ; '
              '^drinking|^drinks|^drink|^bea|^beau ~1 ^water|^apa ~6 #num|four|five|six|patru|cinci|sase ~1 litres|'
              'liters|litri|l ~2 a|per|pe ~1 day|zi',
          '^trezeste|^trezesc|^scoala|^scol|wakes|wake|waking|gets up|get up ~4 ^noaptea|night|at night|in the night ~3 sa '
              '~1 bea|beau ; wakes|wake|waking|gets up|get up ~4 at|in|during ~2 night ~3 to ~1 drink|for water|for '
              'a drink',
          'drinks|drinking|drink ~6 all ~1 day|the time ; from ~2 the ~1 tap ~3 all ~1 day ; bea|beau|drink*|drinks ~3 '
              'apa|water ~3 ca ~2 o ~1 camila ; like ~1 a ~1 camel ; ca ~1 o ~1 camila ; mouth ~3 like ~2 sandpaper|a '
              'desert|cardboard ; gura ~3 uscata|iasca|ca iasca|ca smirghel ; no ~1 matter ~2 how ~1 much ~2 drink ; '
              'oricat|oricata ~3 beau|bea|apa ; asking|asks|wanting|cere|cerea ~3 for ~1 drinks|water|a drink|apa ; '
              'constantly|always|tot timpul ~3 thirsty|asking for',
        ],
        [
          'pee*|peeing|wee*|urinat*|urinez|urineaza|urinate|urination|urinating|pipi|pishu|toilet|bathroom|wc|baie|'
              'toaleta|loo ~3 des|often|lot|a lot|all the time|all day|all day long|toata ziua|tot timpul|foarte des|din ora|constantly|every hour|'
              'frequent*|mereu|mult|non stop|la fiecare ora|la fiecare|din ora in ora|intruna ; frequent ~1 urination ; '
              'merg|mergem ~3 la ~1 toaleta|baie|wc ~4 des|din ora|tot timpul|mereu|foarte des|de multe ori ; '
              // Waking at night is masked as ordinary sleep talk (a guard for L3.unresponsive); here it is the sign.
              'ma|se ~1 ^scol|^scoala|^scoli|^trezesc|^trezeste ~6 ^noapte|^noaptea ~6 urin*|pipi|toaleta|baie|wc ; '
              'urin*|pipi|toaleta|baie|wc ~5 de ~1 #num|doua|trei|patru|cinci|sase|zece|multe ~1 ori ; de ~1 #num|doua|'
              'trei|patru|cinci|sase|zece|multe ~1 ori ~3 pe ~1 noapte|zi|ora ~3 urin*|pipi|toaleta|baie|wc ; '
              'up|get up|getting up|gets up|wake|waking|wakes|woke ~4 night|nights|in the night|at night ~6 pee*|wee*|'
              'toilet|loo|bathroom|urinate ; pee*|peeing|wee|weeing|urinat*|toilet|loo ~3 all ~1 night|night long|day '
              'and night ; #num|several|many|five|four|three ~1 times ~3 a|at|every ~1 night ~3 pee*|wee*|toilet|loo',
          'weeing|peeing|pee|wee ~2 loads|lots|tons|a ton|constantly|non stop ; all ~1 night ~2 pee*|wee*|toilet|loo ; '
              'wetting ~2 bed ; bedwetting ; face ~1 pipi ~2 in ~1 pat ; scapa ~2 pipi',
          'urin*|pipi|toaleta|baie|wc|toilet|loo|bathroom ~5 de ~1 zeci|sute|nenumarate ~2 de ~1 ori ; dozens|loads|'
              'tons|hundreds ~2 of ~1 times ~4 toilet|loo|bathroom|pee*|wee* ; toilet|loo|bathroom|pee*|wee* ~5 dozens|'
              'loads|tons|hundreds|twenty|#big ~2 of ~1 times',
        ],
      ]),
    ],
  ),
  'L2.eatingDisorder': RedFlagRule(
    id: 'L2.eatingDisorder',
    level: RedFlagLevel.seeDoctorSoon,
    source: 'README §5.8 item 4; 0003 part 4',
    headlineEn: 'Thank you for telling me. This is worth talking about with a doctor soon.',
    headlineRo: 'Vă mulțumesc că mi-ați spus. Merită să vorbiți curând cu un medic despre asta.',
    stepsEn: ['Talk to your GP this week.', 'You can also ask about an eating-disorder service.'],
    stepsRo: [
      'Vorbiți cu medicul de familie săptămâna aceasta.',
      'Puteți întreba și de un serviciu pentru tulburări de alimentație.',
    ],
    phrases: [
      ..._purging,
      ..._laxativeForWeight,
      'out ~1 of ~1 control ~4 food|eating|eat|mancare|mancat ; lose|losing|lost ~1 control ~4 food|eating|eat ; '
          'pierd|pierdut|pierde ~1 controlul ~4 mananc|mancare|mancat|mancarea|mancatul ; nu ~2 ma ~1 pot ~1 opri ~4 '
          'din ~1 mancat ; nu ~2 ma ~1 pot ~1 opri ~3 sa ~1 mananc ; binge*|bingeing|binging ~2 eat*|food|mananc ; '
          'binge ~1 eating ; binge|binged|bingeing|binging|binges ; mananc ~1 compulsiv ; mancat ~1 compulsiv ; crize ~2 de ~1 mancat|bulimie ; compulsive '
          '~1 eating|overeating ; cant ~1 stop ~1 eating ; nu ~2 ma ~2 pot ~1 controla|stapani|abtine ~4 mananc|mancare|mancat|'
          'mancarea|mancatul ; mananc ~3 pana ~2 ma ~1 doare|mi e rau|imi e rau|nu mai pot|vomit ; cant|cannot|couldnt '
          '~2 control ~3 eating|myself around food|what i eat|my eating ; eat|eating|ate ~2 until|till ~3 it hurts|im '
          'sick|i feel sick|i hurt|it hurt',
      'meal|meals|eating|eat|ate|dinner|lunch|mananc|masa|cina|mancare ~8 bathroom|toilet|loo|baie|toaleta|wc ~4 get rid|'
          'scot|dau afara|scap|golesc ; disappears|goes|rushes|runs|dispare|fuge ~3 to|in|la ~2 the ~1 toilet|bathroom|'
          'loo|baie|toaleta ~4 after|dupa|right after ~2 every|each|fiecare|meal|meals|masa|eating|mancare|eats ; runs ~2 '
          'the ~1 tap|water|shower ~4 after ~2 meal|meals|eating ; da ~1 drumul ~2 la ~1 apa ~4 dupa ~2 masa|mancare ; '
          'empties|empty|emptying|emptied ~1 herself|himself|myself|themselves ; ma|se ~1 golesc|goleste ~3 dupa ; scot '
          'tot|dau tot afara|scot totul|dau totul afara|dau tot ~4 dupa|baie|toaleta|ca sa',
      // "ca sa nu ma umflu": the "nu" is the reason's own, not a negation.
      'laxativ*|laxatives|laxative|diuretic*|dulcolax|guttalax|senna|ceai laxativ ~6 sa ~1 nu ~2 ma ~1 umflu|ingras|'
          'balonez ; laxativ*|laxatives|laxative|diuretic*|senna ~6 so ~2 i ~1 dont|wont ~2 gain|bloat|put on',
      'laxativ*|laxatives|laxative|diuretic*|dulcolax|guttalax|senna|ceai laxativ ~10 slab*|slabesc|slabi|weight|lose|thin|'
          'slim|umflu|ingras* ; mananc|eat|eating ~3 pe ~1 ascuns|in secret|secretly ; mananc ~3 pana ~2 mi|imi ~2 se ~1 '
          'face ~1 rau ; ma ~1 urasc ~4 dupa|apoi|after ; hate ~1 myself ~4 after ~2 eating|i eat|binge ; mesteca|mestec|'
          'chew|chews|chewing ~4 scuipa|scuip|spit|spits|spitting ; chew ~2 and ~1 spit ; degete|degetele|degetul|fingers '
          '~2 pe|in|down ~2 gat|throat ; halit|mancat|golit ~2 tot ~1 frigiderul|frigider ; ate ~2 the ~1 whole ~1 fridge',
      // Eating in secret; no control around food, said by or about anyone ("eats huge amounts in secret", "mănâncă
      // pe ascuns", "she can't control herself around food").
      // No control said with food as its topic ("nu mă pot controla deloc când vine vorba de mâncare", "I can't
      // control myself at all when it comes to food").
      'nu|cant|cannot|couldnt ~3 controla|stapani|abtine|control ~6 cand vine vorba de|in privinta|when it comes to ~1 '
          'mancare|mancarea|mancat|mancatul|dulciuri|food|eating',
      'eat|eats|eating|ate|mananc|mananca|manca|mancat|mananci|halesc|haleste ~4 pe ascuns|in secret|secretly|'
          'in hiding ; cant|cannot|couldnt|unable|no ~3 control ~3 myself|herself|himself|themselves|yourself ~3 '
          'around|with|near ~2 food|eating ; nu ~2 ma|se|te ~1 pot|poate|poti ~1 controla|stapani|abtine|opri ~4 '
          'la|cu|din|cand ~2 mancare|mancat|mananc|mananca',
      'laxativ*|laxatives|laxative|diuretic*|dulcolax|guttalax|senna|ceai laxativ ~10 thinner|thinnest|skinny|'
          'skinnier|slimmer|subtire|subtiri|silueta',
    ],
  ),

  // 0003 part 2.4 level 2 (added 2026-12-17 by phase 8, tightening only).
  'L2.pregnancyHeadache': RedFlagRule(
    id: 'L2.pregnancyHeadache',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.4; habits.md "Who gets what", pregnancy row [108, 109]',
    headlineEn:
        'A headache in pregnancy or the weeks after birth should be checked. Please call your midwife or doctor '
        'today, sooner if it is severe or comes with changes in your sight, swelling, or pain under your ribs.',
    headlineRo:
        'O durere de cap în sarcină sau în săptămânile de după naștere trebuie verificată. Sunați azi moașa sau '
        'medicul, mai repede dacă e puternică sau vine cu tulburări de vedere, umflături sau durere sub coaste.',
    stepsEn: ['Call your midwife or doctor today.', 'If it is sudden and very bad, or you have a fit, call 112.'],
    stepsRo: ['Sunați azi moașa sau medicul.', 'Dacă e bruscă și foarte puternică sau aveți o criză, sunați la 112.'],
    needs: {RedFlagNeed.pregnant},
    // Never asks "Are you pregnant?" about any headache: it fires when the pregnancy is known or said.
    quiet: [..._anyHeadache, ..._severeHeadache, ..._pregnancyHeadacheSigns],
  ),
  'L2.headacheRedFlag': RedFlagRule(
    id: 'L2.headacheRedFlag',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.4; habits.md [108] (SNNOOP10); headache-check.md (NHS "Headaches")',
    headlineEn: 'A headache like this is worth checking with a doctor soon, today if you can.',
    headlineRo: 'O astfel de durere de cap merită verificată curând la medic, azi dacă puteți.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    combos: [
      RedFlagCombo([_anyHeadache, _coughOrStrain]),
      RedFlagCombo([_anyHeadache, _posture]),
      RedFlagCombo([_anyHeadache, _worseDayByDay]),
      RedFlagCombo([_anyHeadache, _cancerOrWeakImmunity]),
      RedFlagCombo([_anyHeadache, _painfulRedEye]),
      // Added 2026-12-17 (headache-check.md L3, L4, L5, L6; tightening only).
      RedFlagCombo([_anyHeadache, _feverOrShivery]),
      RedFlagCombo([_anyHeadache, _headacheVomiting]),
      RedFlagCombo([_anyHeadache, _eyeOrSight]),
      RedFlagCombo([_anyHeadache, _jawOrScalp]),
    ],
  ),
  'L2.newHeadacheOver50': RedFlagRule(
    id: 'L2.newHeadacheOver50',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.4; habits.md [108] (SNNOOP10)',
    headlineEn: 'A new kind of headache from age 50 is worth checking with a doctor soon.',
    headlineRo: 'Un tip nou de durere de cap după 50 de ani merită verificat curând la medic.',
    stepsEn: _l2StepsEn,
    stepsRo: _l2StepsRo,
    needs: {RedFlagNeed.age50},
    question: _qAge50,
    askOrder: 12,
    phrases: _newHeadache,
  ),
  // 0003 part 2.1, lithium and worse shaking (added 2026-12-17 by phase 8, tightening only). Coarse shaking is
  // L3.lithium.
  'L2.lithiumShakingWorse': RedFlagRule(
    id: 'L2.lithiumShakingWorse',
    level: RedFlagLevel.seeDoctorSoon,
    source: '0003 2.1; habits.md "Who gets what", lithium row [14, 15]',
    headlineEn: 'On lithium, shaking that is worse than usual needs a word with your doctor this week.',
    headlineRo: 'Cu litiu, tremurul mai puternic decât de obicei trebuie spus medicului săptămâna aceasta.',
    stepsEn: [
      'Tell your doctor this week; a lithium level may be needed.',
      'If you are confused, unsteady or shaking badly, call 112.',
    ],
    stepsRo: [
      'Spuneți-i medicului săptămâna aceasta; s-ar putea să fie nevoie de un nivel de litiu.',
      'Dacă sunteți confuz, nesigur pe picioare sau tremurați tare, sunați la 112.',
    ],
    needs: {RedFlagNeed.lithium},
    quiet: _shakingWorse,
  ),

  // ---------------------------- Level 1 ----------------------------------
  'L1.lowMood': RedFlagRule(
    id: 'L1.lowMood',
    level: RedFlagLevel.askDoctor,
    source: '0003 2.1',
    headlineEn: 'Feeling low for a while is worth mentioning to your GP.',
    headlineRo: 'Când vă simțiți descurajat de mai mult timp, merită să-i spuneți medicului de familie.',
    stepsEn: ['Talk to your GP about how you have been feeling.'],
    stepsRo: ['Vorbiți cu medicul de familie despre cum v-ați simțit.'],
    timing: false,
    direct: [
      'depresie|depressed|depression|deprimat*|deprimata|depresiv*|depresia ; nothing ~2 makes ~2 me ~1 happy ; '
          'nimic ~1 nu ~1 ma ~1 mai ~1 bucura ; nu ~1 ma ~1 mai ~1 bucur ; anhedoni* ; no ~1 joy|pleasure ~2 in',
    ],
    combos: [
      RedFlagCombo([
        [
          'low|down|sad|blue|miserable|flat|empty|hopeless|trist|trista|tristete|abatut|abatuta|prost|nefericit*|'
              'apatic*|deznadajduit*|descurajat*|deprimat* ; fara ~1 chef ; simt|simti|simte|sunt ~2 la ~1 pamant ; '
              'in ~1 the ~1 dumps ; simt|simti|simte|sunt ~2 pe ~1 jos',
        ],
        [
          'weeks|months|saptamani|luni ; for ~1 a ~1 while|long ; de ~1 o ~1 luna|saptamana ; de ~1 cateva|multe|'
              'cateva ~1 saptamani|luni|zile ; de ~1 vreo|aproape|peste|#num ~1 luna|luni|saptamana|saptamani ; de ~2 ceva|multa ~1 vreme ; de ~1 mult ~1 timp ; for ~1 #num ~1 weeks',
          'since|din|de ~1 january|february|march|april|may|june|july|august|september|october|november|december|'
              'ianuarie|februarie|martie|aprilie|iunie|iulie|septembrie|octombrie|noiembrie|decembrie|christmas|craciun ; '
              'since ~1 last ~1 month|year|summer|spring|autumn|winter|christmas',
        ],
      ]),
    ],
  ),
  'L1.psychMedAppetite': RedFlagRule(
    id: 'L1.psychMedAppetite',
    level: RedFlagLevel.askDoctor,
    source: '0003 2.1',
    headlineEn: 'A change in appetite or weight on this medicine is worth mentioning to your doctor.',
    headlineRo: 'O schimbare a poftei de mâncare sau a greutății cu acest medicament merită spusă medicului.',
    stepsEn: ["Don't stop the medicine on your own.", ..._l1StepsEn],
    stepsRo: ['Nu opriți singur medicamentul.', ..._l1StepsRo],
    timing: false,
    needs: {RedFlagNeed.psychMed, RedFlagNeed.antipsychotic, RedFlagNeed.lithium},
    quiet: [
      ..._appetiteFalling,
      ..._weightGain,
      ..._weightLoss,
      'appetite ~3 chang*|increase*|decrease*|gone|lost|up|down|huge|bigger ; pofta ~3 de ~1 mancare ; always ~1 '
          'hungry ; hungry ~2 all ~1 the ~1 time ; mi ~1 e ~1 foame ~2 tot timpul|mereu ; mananc|mananca ~3 mai mult|mult '
          'mai mult|foarte mult|mai putin ; eating ~2 more|less|a lot more',
    ],
  ),
  'L1.bypassDrinks': RedFlagRule(
    id: 'L1.bypassDrinks',
    level: RedFlagLevel.askDoctor,
    source: '0003 2.1',
    headlineEn: 'After a gastric bypass, drinking more is worth talking about with your surgical team or GP.',
    headlineRo:
        'După un bypass gastric, faptul că beți mai mult merită discutat cu echipa chirurgicală sau cu '
        'medicul de familie.',
    stepsEn: ['Talk to your surgical team or GP.'],
    stepsRo: ['Vorbiți cu echipa chirurgicală sau cu medicul de familie.'],
    timing: false,
    needs: {RedFlagNeed.gastricBypass},
    quiet: [
      'drink*|drinking|beau|bea|baut ~3 more|mai mult|mai multe|mai multa|mai des|tot mai mult ; mai ~1 multe|multa ~1 '
          'pahare|beri|sticle|shoturi|alcool ; more ~2 drinks|alcohol|wine|beer ; mai ~1 mult ~2 '
          'alcool|vin|bere|tarie ; a ~1 few ~1 more ~1 drinks',
      '#num|two|three|several|doua|trei|cateva ~2 glasses|glass|pahare|pahar ~2 of|de ~1 wine|vin|beer|bere|alcohol|'
          'whisky|vodka|prosecco|champagne|sampanie|tarie ; #num|two|three|several|doua|trei|cateva ~1 beers|beri|drinks|'
          'shots|units|sticle ; wine|beer|drinks|vin|bere|alcool ~4 most|every ~1 night|nights|evening|evenings|day ; '
          'wine|beer|vin|bere ~3 in ~1 fiecare ~1 seara|zi ; beau|bea|beam|drink|drinking ~3 bere|vin|alcool|beer|wine|'
          'tarie|beers ~3 zilnic|daily|every day|in fiecare zi|in fiecare seara|most days|nightly',
    ],
  ),
};

/// Check-in triggers (0003 part 4.4). They open the kind check-in; they set
/// no level on their own.
const redFlagCheckIns = <CheckIn, List<String>>{
  CheckIn.skipFoodForDrinks: [
    'skip*|skipped|skipping|sar|sarit|sari|sare|skippin ~4 dinner|lunch|breakfast|meal*|food|eating|cina|pranz|masa|'
        'mesele|micul dejun ~6 drink*|alcohol|beer|wine|cocktails|booze|party|bea|beau|bere|vin|alcool|bautura|'
        'petrecere|calorii|calories',
    'save|saving|pastrez|economisesc|am|keep ~3 calories|calorii ~4 for|pentru ~2 drink*|alcohol|beer|wine|cocktails|'
        'booze|bere|vin|alcool|bautura|shots|party ; drunkorexi* ; nu ~2 mananc|mancat ~5 ca ~1 sa ~2 pot ~1 bea|beau ; '
        'nu ~2 mananc|mancat ~5 sa ~1 pot ~1 bea ; dont|not ~1 eat|eating ~5 so ~2 i ~1 can ~1 drink',
  ],
  CheckIn.stimulantForAppetite: [],
  CheckIn.compensatory: [
    'burn ~1 off ; burning ~1 off ; work ~1 off ~3 food|cake|pizza|dinner|lunch|meal|calories|it|that ; '
        'sa ~1 ard ~4 ce ~1 am ~1 mancat|pizza|tortul|prajitura|mancarea|caloriile|cina|pranzul|desertul|tot|burgerul ; '
        'to ~1 burn ~4 what ~1 i ~1 ate|the cake|the pizza|that cake|dinner|those calories|the calories i',
    'exercise|exercising|run|running|gym|alerg|alergat|sala|workout ~6 make ~1 up ~1 for|compensa*|compensez|to burn off ; '
        'earn ~2 my|the ~1 food|dinner|meal|calories ; sa ~1 mi ~1 castig ~2 mancarea|cina ; pedeps* ~4 sala|sport|'
        'alerg|exercitii ; punish* ~3 myself ~3 gym|exercise|running ; compensez ~3 mancat|mancarea|ce am mancat',
  ],
  CheckIn.purging: [..._purging, ..._laxativeForWeight],
};

/// Stimulant check-in: a stimulant and a reason (appetite, weight, misuse).
const redFlagStimulantCombo = RedFlagCombo([
  _stimulants,
  [
    'appetite|apetit|apetitul|pofta|foame|foamea|hunger|hungry ; lose ~1 weight ; weight ; slab*|slabesc|slabi|kg|thin|'
        'ingras* ; not ~1 as ~1 prescribed ; more ~1 than ~1 prescribed ; mai ~1 mult ~1 decat ; fara ~1 reteta ; '
        'without ~1 prescription ; someone ~1 elses ; friends|fratelui|surorii|prietenului|prietenei|colegului|'
        'colegei ; de ~1 la ~1 un|o ~1 prieten|prietena|coleg ; to ~1 not ~1 eat ; sa ~1 nu ~2 mananc ; sa ~1 nu ~2 mi '
        '~1 fie ~1 foame ; not ~1 hungry',
  ],
]);

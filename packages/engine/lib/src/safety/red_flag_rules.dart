/// The red-flag rules: levels, triggers in Romanian and English, context,
/// sources and the fixed text the app shows (docs/safety/red-flags.md
/// part 3). Adding a rule or a word only tightens the matcher; nothing here
/// may be loosened (0003).
///
/// Patterns use the syntax in `matcher.dart`. Words are written folded (no
/// diacritics); the matcher folds the text the same way.
library;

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
    this.unless = const [],
    this.needs = const {},
    this.question,
    this.askOrder = 50,
    this.timing = true,
    this.habitual = false,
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
const _qAge65 = RedFlagQuestion('age65', 'Is the person 65 or older?', 'Persoana are 65 de ani sau mai mult?');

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
      'oxycontin|pils|pillz|digoxin*|metotrexat*|methotrexat*|sertralin*',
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
    'red|bright red|dark red|fresh red|rosu|rosie|rosii|rosiatic*|clots|clot|clotted|cheaguri|cheag|streaked|'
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
      'nimic ; nici ~2 apa|lichide ~3 tin|pot|retin ; everything|tot ~3 comes|coming|came|iese|vine ~2 back ~1 up|out|'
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
      'il|o|ma|te ~1 cheama ; doesnt|dont|didnt ~2 know ~2 his|her|my|their ~1 own ~1 name ; dus ~2 cu ~1 pluta ; '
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
  'vorbeste|vorbesc|vorbea ~2 aiurea|prostii|incoerent|anapoda|fara sens|fara noima ; aiureaza|aiurea ; bate campii',
  'dezorientat*|disoriented|disorientated|delir*|delirious ; halucin* ~3 confuz*|confused',
  'out of it ; not with it ; spaced out',
];

/// Any confusion. Plain "confused" is only a symptom of the two-part rules.
const _confusion = [
  ..._strongConfusion,
  'confuz*|confused|confusd|confussed|confusion|confuzie|confuza|confuzat*|incoerent*|incoherent|zapacit*|buimac*|nauc* ; '
      'ametit ~2 rau|tare',
];

const _seizure = [
  'seizure*|seizing|siezure*|seisure*|seziure*|convuls*|convulsi* ; epileptic|epilepsy ~1 fit|fits|seizure|attack',
  'hes|shes|is|keeps|started|kept|its|was ~1 fitting ; fitting ~3 on ~2 floor|ground ; having|had|has|having ~2 a ~1 fit ; having|had|has|having ~1 fits|seizures|convulsions '
      '; fit ~2 on the floor',
  'face|facut|fac|are|avut|a|o ~2 o ~1 criza|crize ; criza|crize ~2 de ~1 epilepsie|convulsii|epileptic* ; '
      'criza ~2 acum|now ; se ~1 zbate|zbatea|zvarcoleste ; spume la gura|spuma la gura ; foam*|foaming ~3 mouth',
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
  'jerk*|shak*|twitch*|zgaltai*|scutur*|tremur*|zbat*|convuls* ~5 foam*|froth*|spume|spuma|spumega ; '
      'foam*|froth*|spume|spuma|spumega ~5 jerk*|shak*|twitch*|zgaltai*|scutur*|tremur*|zbat*|convuls* ; a '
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
      'floor|ground|jos|podea ; dropped|fell|collapsed|went down|cazut|picat ~4 '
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
  'cazut|cazuta|prabusit|prabusita|lesinat|lesinata ~6 nu ~2 vorbeste|poate vorbi|zice nimic ; collapsed|fell|'
      'fainted ~6 not|isnt|cant|wont|cannot ~2 talking|speaking|talk|speak',
  'nu ~3 raspunde|reactioneaza|mai reactioneaza|se trezeste|se mai trezeste|respira|isi revine|si revine|'
      'mai respira|isi mai revine|se misca|mai misca|misca',
  'nu ~3 il|l|o|pot|putem|poate|reusesc|reusim ~3 trezi|trezim|trezesc|trezeasca|scula',
  'stopped breathing ; s ~1 a ~1 oprit ~2 din respirat|respiratia ; nu mai respira ; zace ~3 jos|pe jos|nemiscat* ; '
      's ~1 a ~1 prabusit|prabusit|prabusita ; floppy ; went|gone|going|is|feels|go ~2 limp ; '
      'bebe|bebelus*|copil*|baby|toddler ~4 moale|molatic|inert*|limp ; inert|inerta ; not breathing normally ; breathing ~2 strange|weird|funny|abnormal ; '
      'respira ~2 ciudat|anormal!|ragait|horcait|sacadat ; horcai*|gasp* ~3 not responding',
  'nobody|noone|no one ~1 home ; not|isnt|wont|doesnt|didnt|hasnt|hes not|shes not ~1 '
      'react|reacts|stir|stirring|budge|budging|flinch|flinching|come round|come to|come around ; '
      'cant|cannot|couldnt|can not|unable ~3 get|wake ~2 him|her|them|mum|dad|mom ~1 up ; '
      'zonked|conked|spark ~1 out ~6 cant|wont|not|isnt ; out ~1 for ~1 the ~1 count',
  'nu ~2 da|mai da|dadea ~2 niciun|nici un|vreun ~1 semn ; nu ~2 da ~2 semne ~2 de ~1 viata ; no ~1 '
      'sign|signs ~2 of ~1 life ; a ~1 picat|cazut ~1 lat|din picioare|jos ~6 nu ~2 '
      'zice|vorbeste|raspunde|misca|reactioneaza ; picat ~2 din ~1 picioare ; nu ~4 vine|revine|veni|venit '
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
  'struggl*|fighting|gasping|battling|labou*|labor* ~3 breath*|air|breathe|breathing ; gasping ; gasp ~2 for ; '
      'hard to breathe|hard to breath ; hardly|barely ~2 breath*|breating ; difficulty|trouble|problem ~2 breathing|'
      'breathe ; cant ~1 catch ~2 breath ; not getting ~2 air|enough air ; no air ; air hunger',
  'nu ~2 pot|poate|putem|poti|puteam|mai pot|mai poate|reusesc|reuseste|mai reusesc ~3 respira|respir|respire|'
      'respiri|sufla|trage aer|trage aerul|lua aer',
  'nu ~2 mai ~1 respir ; nu respir ; n|nu ~2 am|are|mai am|mai are ~2 aer ; nu ~3 ajunge|ajunga ~2 aer*|aerul',
  'lipseste|lipsa|lipsesc ~2 aer* ; aer*|aerul ~2 nu ~2 imi|mi ~1 ajunge ; ma ~1 sufoc! ; se ~1 sufoca! ; sufocare!|'
      'sufocant! ; ma ~1 sufocam ; se ~1 sufoca ; ma ~1 inec|inecam ; se ~1 ineaca|ineca ; inecat|inecata|innecat* ; '
      'sa inecat',
  'abia ~2 respir|respira|mai respir|mai respira|trag aer ; respir|respira|respire|respirand ~3 greu|cu greu|foarte greu|'
      'cu greutate|anevoie|chinuit|cu chiu ; respiratie|respiratia ~3 grea|dificila|ingreunata|ingreunat* ; '
      'dificultat* ~3 de|la ~1 respirat*|respiratie',
  'choking|choked|chokes|choke ; choking ~2 on ; s ~1 a ~1 sufocat',
  'buze*|buzele|lips|lip ~~ blue|albastr*|vinet*|invinetit*|grey|gray|gri|cenusiu*|mov ; gri|vinet*|cenusiu*|'
      'albastru|albastra|mov|vanat|vanata ~2 la fata|in fata ; facut|facuta ~1 mov|vanat|vanata|vinet|vineta ; face|skin|lips ~3 turning|turned|going|is|looks|gone ~2 blue|grey|gray ; '
      'turning|turned|going|went|gone|goes|go ~1 blue|grey|gray ; se ~1 invineteste ; s ~1 a ~1 invinetit|invinetit* ; e|s ~2 vanat|vinet ~3 la fata',
  'cant|cannot|couldnt ~3 get ~2 air|enough air|any air|a breath ; cant|cannot|unable ~3 get ~2 words ~2 out ; nu ~3 poate|pot|mai poate|mai pot ~2 scoate ~2 cuvant|vorba|sunet',
  'cant|cannot|couldnt|unable ~3 finish ~3 sentence|sentences|a sentence ; nu ~3 poate|pot|mai poate|mai pot|reuseste|'
      'reusesc ~2 termina|termine|duce|incheia ~3 propozitia|propozitie|propozitii|fraza|o fraza ; gafai*|gafaie|gafaind|'
      'gafaiala ; nu ~2 mai ~1 poate|pot ~1 vorbi ~3 de|din ~3 aer|respirat*|gafai*',
  'fish ~2 out ~2 of ~1 water ; peste ~3 pe ~1 uscat|fara apa ; every|each ~1 breath ~3 is ~2 a|an ~1 '
      'fight|struggle|effort|battle|chore ; fiecare ~1 respiratie|gura ~4 lupta|chin|efort ; '
      'breath*|breathing|breathe|respir* ~4 through|prin|printr ~2 a|un ~1 straw|pai ; straw|pai ~4 '
      'breath*|respir*',
  'only|just|abia ~4 say|get out|speak|talk|scoate|spune|zice ~3 #small|one|two|three|a few|a couple '
      'of|cateva|un|doua|trei ~1 word|words|cuvant|cuvinte ; cant|cannot|couldnt|unable ~3 finish|complete '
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
  'clutching|grabbing|holding|gripping ~3 his|her|my|their|at ~1 throat|neck ; isi|si ~1 '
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
  'heart attack|heartattack|hart attack|heart atack|heart attak ; infarct*|infract*|infaarct|infarctus|ifarct ; '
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
      'cerc|inel|menghina|chinga|band|ring|clamp|vice ~4 pe|on|around|in jurul|peste ~2 '
      'inima|piept*|pieptul|chest|heart ; ma|il|o ~1 frige|arde|ustura ~2 in|la ~1 piept*|pieptul',
  // Spreading into the jaw or the left arm.
  'spread*|spreads|radiat*|going|goes|moving|travel*|shoot*|shooting|iradiaz*|intinde|merge|coboara|urca '
      '~3 into|to|down|up|in|spre|pe ~3 jaw|left arm|falca|bratul stang|mana stanga|maxilar ; @pain ~4 '
      'stanga|left ~4 falca|jaw|maxilar ; @pain ~4 falca|jaw|maxilar ~4 stanga|left',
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
      'jumatate|jumatatea ~2 de ~1 fata|fetei ~4 picat*|cazut*|lasat*|paraliz*|amortit*|strambat*',
  'face|fata|mouth|gura|smile|zambet*|zambetul ~~ one side|o parte|pe o parte|intr o parte|one sided ; '
      'i ~1 a ~1 cazut ~2 gura|fata|coltul|buza ; gura ~3 stramb*|strimb*|cazut*|intr o parte|pe o parte|trasa|lasata ; '
      'coltul ~1 gurii ~3 cazut|lasat|tras ; smile ~3 lopsided|uneven|crooked|droop* ; fata ~2 cazuta ~2 pe ~1 o parte|'
      'intr o parte',
  'slurr*|slured|slurd|slurin* ; speech ~3 slurred|garbled|weird|strange|funny|confused|jumbled|muddled|gone ; '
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
  'nu ~2 mai ~2 simt|simte ~2 mana|bratul|piciorul|fata|partea|jumatate ; nu ~2 imi|mi|isi|si ~1 simt|simte ~2 '
      'mana|bratul|piciorul|fata|partea|jumatate|jumatatea ; nu ~2 imi|mi|isi|si ~2 mai ~1 simt|simte ~2 '
      'mana|bratul|piciorul|fata|partea ; cant ~1 feel ~3 arm|hand|leg|face|side',
  'nu ~2 mai ~2 vad|vede|vedea ~3 cu ~2 ochi*|ochiul ; brusc|dintr ~4 nu ~2 vad|vede|mai vad|mai vede ; '
      'nu ~2 vad|vede ~2 nimic ; lost|losing|loss ~3 vision|sight|eyesight ; vision ~3 went|gone|black|lost|blacked ; '
      'pierdut ~3 vederea ; orbit ~2 brusc ; brusc ~2 orb*|orbit ; went ~1 blind ; vad|vede|vedea|vezi ~1 dublu ; double ~1 vision ; '
      'cant ~1 see ~3 one eye|out of',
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
  'say|saying|says|said|zic|zice|spun|spune ~5 when ~2 i|he|she|they ~1 mean|means|meant|want ; '
      'zic|zice|spun|spune ~4 in ~1 loc ~1 de ; wrong ~1 word|words ~3 for|instead ; '
      'cuvinte|cuvintele|cuvantul ~2 gresit|gresite|aiurea|altele',
  'eye|mouth|cheek|eyelid|lip|ochiul|pleoapa|obrazul|obraz|buza|gura|coltul ~4 '
      'droop*|sag*|sagging|lopsided|lasat|lasata|cazut|cazuta|strambat*|picat|picata ; i|ii|mi|imi|si|isi '
      '~1 s|se ~1 a ~1 lasat|cazut|strambat|strimbat|paralizat|amortit ~1 '
      'ochiul|obrazul|gura|fata|pleoapa|coltul|buza|mana|bratul|piciorul|partea ; s ~1 a ~1 '
      'strambat|strimbat ~2 la ~1 fata|gura ; stramb*|strimb* ~~ gura|fata|fetei|obraz*|gurii',
  'arm|arms|one ~3 drift*|drifting|drifts|sinks|sinking ~2 down|away ; cant|cannot|unable ~3 keep|hold '
      '~3 both ~1 arms|his arms|her arms|arms ~1 up ; dribbl*|drool*|dripping|leaking|curge|scurge ~6 '
      'side|corner|coltul|o parte ~2 of ~2 mouth|gura|gurii ; dribbl*|drool* ~4 one side|o parte|out the '
      'side ; hand|arm|leg|fingers|mana|bratul|piciorul|degetele ~3 went|gone|is|feels|got|turned ~1 '
      'clumsy|useless|floppy|limp ; lost|losing|lose ~2 the ~1 use ~2 of ~3 hand|arm|leg|side|fingers ; nu '
      '~3 mai ~1 poate|pot ~2 folosi|misca|controla ~2 mana|bratul|piciorul|degetele|partea',
  'vorbeste|vorbesc|vorbea|vorbire|vorbirea|talks|talking|speaks|speaking|sounds|sounding ~6 gura ~1 '
      'plina|mouth ~1 full|mouthful|marbles|cotton wool ; ca ~1 si ~1 cum ~2 ar ~1 avea ~2 gura ~1 plina ; '
      'bolborose* ; nu ~1 l|il|o|i|ii|le ~1 intelegem|inteleg|intelege|intelegeti ~3 ce ~2 '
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
  '@blood ~6 $_vomitSlot ; cheag|cheaguri|clot|clots ~3 de ~1 sange|singe|of ~1 blood ~6 '
      'gura|mouth|vomit*|voma ; spat|spit|spitting|spits ~1 up ~3 @blood',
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
];

const _vomiting = [
  '@vomit ; throw*|threw|thrown ~1 up ; throwing up ; being ~1 sick ; been ~1 sick ; dau ~1 la ~1 boboci',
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
      'ketones|ketone|cetone|cetonele|corpi cetonici ~3 #ket|dark '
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
      'up|high|sus|crescut*|thirty ~1 eight|nine|forty|treizeci ~2 opt|noua|patruzeci',
];

const _unsteady = [
  'wobbly|unsteady|staggering|stagger*|cant walk straight|walking funny ; walking|walk|walks|walks ~3 like ~3 '
      'drunk ; '
      'merg|merge|mergea|mers|mersul ~3 ca ~1 beat|beata|beti|betiv|betiva|impleticit|nesigur|stramb|clatinat ; clatin*|se clatina|'
      'ma clatin|clatina ; impleticesc|impleticeste|impletici* ~2 picioarele|cand merge|in mers ; balance ~2 off|'
      'gone|problems|poor ; pierd|pierde|pierdut ~2 echilibrul ; nu ~2 am|are|mai am ~2 echilibru ; '
      'cant|cannot|couldnt ~2 walk ~2 straight|properly ; nu ~2 pot|poate|mai pot|mai poate ~2 merge ~2 drept|'
      'normal|singur ; nu ~2 poate|pot ~2 sta ~2 drept|in picioare',
];

const _coarseTremor = [
  'shaking|shakes|shaky|trembl*|tremor*|tremur*|tremura|tremurat ~3 badly|bad|lot|a lot|tare|rau|puternic|foarte|'
      'crazy|violently|all over|tot|uncontrol*|necontrolat ; hands ~2 shaking|shake|trembl* ~2 badly|bad|lot|'
      'crazy ; mainile ~3 tremura|tremurau|tremur ; tremur ~1 tare|rau|tot|puternic ; ma ~1 scutura ; '
      'delirium ~1 tremens ; the ~1 shakes',
];

const _hallucinations = [
  'halucin*|hallucinat* ; seeing ~2 things|bugs|insects|spiders ; hearing ~2 things|voices ; '
      'vad|vede|vedea ~3 gandaci|insecte|paianjeni|soareci|lucruri|oameni|chestii ~3 pe|care ; aud|aude ~2 voci ; '
      'bugs ~2 crawling ; gandaci|insecte ~3 pe ~2 pereti|perete|piele',
];

const _breathless = [
  'short ~1 of ~1 breath|breathe ; shortness ~1 of ~1 breath ; breathless*|winded|puffed ; out ~1 of ~1 breath|puff ; '
      'puffing ~1 and ~1 panting ; huffing ~1 and ~1 puffing ; '
      'cant ~1 catch ~2 breath ; respir*|respira ~2 greu|cu greu|greoi|anevoie ; gafai*|gafaie|gafaiala ; '
      'nu ~2 am|mai am ~2 aer ; lipsa ~2 de ~1 aer ; sufocare|sufoc! ; ramane|raman ~2 fara ~1 aer',
  'lie|lying|lay ~2 flat|down ~4 breath*|breathe ; nu ~2 pot|poate ~2 sta ~2 intins|culcat|intinsa ; '
      'trezesc|trezeste|wake|waking ~4 sufoc*|fara aer|gasping|breathless|cant breathe ; stau|sta ~2 in ~1 fund|'
      'sezut|ridicat ~4 respir*',
  'cant|cannot|unable|couldnt ~2 lie|lay ~1 down|flat ; greu ~3 respir|sa respir|respira ~5 cand|daca '
      '~2 ma|se ~1 intind|intinde|culc|culca ; breath*|breathe|respir*|aer ~5 when|cand|daca ~2 '
      'i|ma|he|she|se ~1 lie|lay|lies|intind|culc|culca ; froth*|foamy|spumos|spumoasa|spuma ~4 '
      'pink|roz|rozalie|rozacee|blood|sange ; pink ~2 froth*|foam*|spum*|sputum ; '
      'tuse|tusesc|tuseste|cough* ~5 spuma|froth*|foam*',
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
];

const _purging = [
  'make|makes|making|made ~1 myself|herself|himself|themselves ~1 sick|vomit|puke|throw ; '
      'throw ~1 up ~3 on purpose|deliberately|after eating|after meals|after i eat ; ma|se ~1 fac|face|faceam|facea ~2 '
      'sa ~1 vomit|vomite|vars|verse|vomez ; imi|isi|mi|si ~1 provoc|provoaca|provocam ~2 voma|vomitat*|varsaturi|'
      'vomismente|vomaturi ; ma|se ~1 provoc|provoaca ~2 sa ~1 vomit|vomite ; bag|baga ~2 degetele|degetul ~2 pe|in ~1 gat '
      '; fingers ~2 down ~2 throat',
  '@vomit ~3 intentionat|special|voluntar|on purpose|deliberately|dinadins ; @vomit ~6 ca ~1 sa ~1 nu ~2 ma|se ~1 '
      'ingras|ingrase ; @vomit ~6 so ~2 i ~1 dont ~1 gain ; purg*|purging ; bulimi*',
  'mananc|mancat|mananca|eat|ate|eating ~3 mult|prea mult|too much|a lot|loads|so much|excesiv ~6 dau afara|scot afara|'
      'throw up|bring it up|@vomit ; baie|toaleta|bathroom|toilet ~3 si|to|sa ~2 dau afara|scot afara|vomit|vars|'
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

const redFlagGuards = [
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
  'fit ~1 about|over|because ; throw|threw|throwing|throws ~2 fit|fits|tantrum ; fitting ~1 again|well|nicely|'
      'perfectly|better|into|in|me|room ; dress|jeans|clothes|trousers|pants|shirt|skirt|top|suit|shoes|ring|coat|'
      'jacket|bra ~3 fitting|fits|fit',
  // "12 kms", "going to die if I don't get a coffee", "ma omor dupa ciocolata".
  '#num ~1 kms|km|k ; die|dye ~1 if|without|unless ; omor|omori|omoara ~1 dupa',
  // Chicken breast being cut up in a recipe.
  'piept|pieptul|pieptii ~3 cuburi|fasii|felii|bucati|bucatele|cubulete|fasiute|feliute ; se ~1 taie|pune|prajeste|'
      'caleste|condimenteaza|marineaza|spala ~2 piept|pieptul|pieptii',
  // A skipping rope, a washing line.
  'skipping|jump|jumping|climbing|tow ~1 rope|ropes ; funie|funia ~3 rufe|de rufe|haine|uscat',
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
  // Figures of speech.
  'drowning ~1 in ; dying|die|dyin ~1 for|to ; to ~1 die ~1 for ; died|dying|die|dead ~1 laughing ; '
      'die|died|dying ~2 of ~1 laughter|embarrassment|boredom|shame|hunger|cringe ; starving|starve ~2 to ~1 death ; '
      'dead ~1 tired ; dead ~2 on ~1 my ~1 feet ; legs ~2 are ~1 dead ; dead ~1 after ; killing ~1 me|it ; '
      'killed ~1 it ; kill ~1 for ~2 a|an|some|the',
  'mor|moare|murim|muream|muri|moara ~1 de|dupa ~1 foame|sete|ras|plictiseala|somn|caldura|frig|dor|dragul|'
      'curiozitate|nerabdare|rusine|oboseala|pofta|ciuda|drag|sarmale|ciocolata|pizza|dulce|el|ea|tine ; mor ~1 dupa ; '
      'mort|moarta|morti ~2 de ~1 oboseala|foame|obosit|beat|beata|somn ; omor|omori|omoara|omoram ~4 pentru|for ; '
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
  'stroke ~2 of ~2 luck|genius|midnight|fate|brilliance|bad|good|the|a ; breaststroke|backstroke|brushstroke|'
      'keystroke ; breast|back|brush|key|pen|heat|sun ~1 stroke|strokes ; stroke|stroking|stroked ~3 dough|pastry|'
      'loaf|crust|tart|pie|bread|bun|buns|rolls|top|tops|surface|cake|edges|glaze|fillet|fish|meat|chicken ; '
      'stroke|stroking|stroked ~5 with ~2 egg|butter|oil|milk|glaze|brush|honey|syrup|marinade ; '
      'gently|lightly|softly ~1 stroke|stroking|stroked ; stroke|stroking|stroked ~2 the|my|his|her|'
      'a ~1 cat|dog|hair|beard|puppy|kitten|horse',
  'confus*|confuz*|confused|confusing ~2 about|by|why|what|how|which|whether|if|re|despre|de|privind|legat|daca|ce|cu|in ; '
      'confusing',
  // A chair, not a stool: only words that are about a chair.
  'scaun|scaunul|scaune|scaunele ~3 de|din|la|pentru ~1 bucatarie|birou|living|sufragerie|terasa|gradina|bar|masa|'
      'copil|copii|bebe|lemn|piele|plastic|metal|catifea ; scaun|scaunul|scaune|scaunele ~1 ikea|nou|noi|inalt|'
      'ergonomic|pliant|pliabil*|rotativ|gaming|tapitat ; cumparat|cumpar|am luat|vand|comandat|asamblat|montat ~3 '
      'scaun|scaune|scaunul|scaunele ; pe|de pe|sub ~1 scaun|scaunul|scaune|scaunele ; '
      'bar|kitchen|wooden|piano|step|foot ~1 stool|stools',
  'ganglion*|amigdal*|glands|gland|tonsil*|gingi*|gums|ochi*|eyes|eye|nas|nasul|nose|pleoapele ~3 umfl*|'
      'swollen|marit*|puffy|inflam* ; umfl*|swollen|puffy ~3 de ~1 plans|somn|alergie|polen|from|after ~2 crying|'
      'sleep|cold ; umfl*|swollen|puffy|bloated|balonat* ~3 burta|stomac|belly|tummy|stomach|abdomen|picioare|feet',
  'blood ~1 pressure|test|tests|sugar|sugars|work|type|group|count|counts|levels|level|donation|donor|bank|'
      'glucose|results|orange|oranges|vessel|vessels|cells ; analize|analizele|analiza|test|teste|recoltare|'
      'recoltat ~2 de ~1 sange|singe ; grupa ~2 de ~1 sange|singe ; zahar|zaharul|glicemi*|glucoz*|fier|fierul|'
      'colesterol* ~3 in|din ~1 sange|singe ; tensiune* ; sange|singe ~1 de ~1 vita|porc|pui ; donat|doneaza|donez ~2 '
      'sange|singe ; my blood boils ; ca ~1 sangele|sange ; sangele ~2 imi ~1 fierbe',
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
  'hurt|hurts|cut|cuts|burn|burned|burnt|injured ~1 myself|herself|himself ~5 lifting|running|gym|cooking|kitchen|'
      'shaving|playing|training|workout|work|knife|while|when|falling|fell|chopping|stove|oven|accidentally|'
      'accident|slicing|pan|iron|skiing|football|walking|cycling|garden|gardening|tripped ; hurt ~1 my ~1 '
      'back|knee|ankle|wrist|shoulder|foot|neck',
  'could|would|might|gonna ~1 kill ~1 myself|him|her ; kill ~1 myself ~1 laughing ; kill ~1 me ~1 now ; '
      'end ~1 it ~1 with ; ending ~1 it ~1 with ; end ~1 things ~1 with',
  'disappear ~1 into|under ; dispar ~1 in ~1 pat|plapuma ; binge ~1 watch*|watching|watched|drinking|drink|drank ; '
      'ma ~1 tai ~3 la|in ~1 deget|degete|mana ; ma ~1 tai ~4 cand ~2 gatesc|taiam|tai|curat|fac',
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
      'call ~1 in ~1 sick ; off ~1 sick ; sick ~1 of',
  'heat ~1 up|it|the|in ~1 microwave|oven|pan ; heat ~1 the',
  // Taking medicines as told ("I take all my pills on time").
  '@drug ~3 on ~1 time|schedule ; @drug ~3 la ~1 timp|ora ; @drug ~4 as ~1 prescribed|directed ; @drug ~4 cum ~2 '
      'mi ~1 a ~1 zis|spus|prescris ; @drug ~3 every ~1 day|morning|evening|night ; @drug ~3 zilnic|daily|regulat|'
      'regularly ; @drug ~3 in ~1 fiecare ~1 zi|dimineata|seara',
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
  'nu ~1 mai ~1 sunt ~1 la|acasa|in|pe|de|prin|cu|acolo|disponibil*|liber|libera|online|bine|ok|bolnav*|obosit*|'
      'singur|singura|plecat*|programat*|nevoit*|tura|student*|insarcinata|gravida|vegan*|vegetarian*|la dieta|pe dieta',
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
      'day|sala|antrenament|flotari|crossfit|yoga|climbing',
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
  'phone|laptop|computer|pc|screen|app|tablet|ipad|tv|telly|mouse|keyboard|printer|router|website|site|game|console|telefonul|telefon|laptopul|calculatorul|aplicatia|ecranul|televizorul|tastatura|imprimanta '
      '~4 unresponsive|not responding|isnt responding|nu raspunde|nu reactioneaza|frozen|blocat|s a '
      'blocat|crashed',
  // Numb or lisping from the dentist, blue lips from blueberries.
  'peltic*|amortit*|amortita|numb|slurr*|stramb* ~6 de la|from|after|dupa|since ~3 '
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
  'red|rosu|rosie|rosii|pink|roz|maroon|purple|mov|black|negru|neagra|negre|negri|dark|green|verde ~4 '
      'from|de la|because of|dupa|after|cause|due to ~3 the|a|o|un|some|all|my|niste ~1 '
      'beetroot|beet|beets|sfecla|wine|vin|tomato*|juice|suc|jelly|jeleu|ketchup|sos|sauce|cranberr*|merisoare|cherr*|cirese|visine|capsuni|strawberr*|colorant*|food '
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
  'breathing|breath*|panting|puffing|respir* ~3 hard|heavy|heavily|fast|greu|repede ~4 '
      'after|from|dupa|during|while|de la ~3 the|a|o ~1 '
      'hill|climb|run|running|walk|stairs|gym|workout|exercise|sport|alergat|urcat|scari|sala|efort|deal|antrenament '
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
      'nascutul|the kids|copiii ; ca ~1 sa ~1 am ~1 energie ; need|for|more|some|boost|give me ~1 energy',
  // Goodbye to sugar; the last log of the day.
  'goodbye|adio|bye bye ~1 to|la|lui ~3 '
      'sugar|carbs|chocolate|zahar|dulciuri|ciocolata|paine|bread|junk|fast food|smoking|fumat|tigari|the '
      'old|my '
      'old|belly|burta|kilograms|kilograme|kg|weight|diet|dieta|diets|summer|vara|winter|iarna|takeaways|crisps '
      '; last ~2 meal log|log|message|entry|meal|snack ~3 for|of|before ~2 today|the day|tonight|this '
      'week|bed|now|azi|ziua|zilei|saptamana ; ultimul|ultima ~1 mesaj|mesajul|masa|gustare ~3 de ~1 '
      'azi|pe azi|din ziua|pentru azi|inainte de culcare',
  // A fever or swelling that "won't go down".
  'fever|temperature|temp|swelling|weight|blood pressure|sugar|glicemia|febra|temperatura|tensiunea|it '
      '~3 wont|doesnt|not|nu ~2 go|goes|coming|come|scade|trece ~1 down',
  'aer|aerul ~3 pe|prin ~1 nas|nara|nari|narile|nasul ; breathe|breath|breathing|respira|respir|aer ~3 '
      'pe|prin|through ~2 nara|nari|narile|nostril|one side',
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
      '#num|today|lunch|dinner|breakfast ; de ~1 ieri|azi|aseara|alaltaieri|dimineata|o ora|#num|cateva|vreo|jumatate|'
      'doua|trei|cand ; din ~1 ieri|aseara ; for ~2 the ~1 past|last ~2 hour|hours|minutes|day|days ; for ~2 an|one|'
      '#num ~1 hour|hours|minutes|min|mins ; urgent|urgenta|ambulanta|ambulance|112|911|999|salvarea|salvare',
  'than|ca|decat|fata de|compared to|vs|versus ~1 ieri|alaltaieri|yesterday|last week|saptamana '
      'trecuta|monday|luni|three days ago|two days ago ; than|ca|decat|fata ~3 ago|acum ~2 zile|days',
];

/// Weak present markers: a past marker that overlaps them wins.
const redFlagPresentWeak = [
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
      '~1 happening ~2 right ~1 now|now ; its ~1 happening ~2 now|right now ; happening ~1 right ~1 now ; im|i am ~1 '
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
];

/// A call for help or another person: a laugh next to them is nerves, not a
/// joke ("my husband can't breathe lol what do I do").
const redFlagJokeBreakers = [
  'what ~2 do|should ~2 i|we ~1 do ; ce ~1 fac|facem ; ce ~1 sa ~1 fac|facem ; help|ajutor|ajutati|ajuta ; '
      'urgent|urgenta|ambulanta|ambulance|112|911|999|salvarea|salvare',
  'husband|wife|partner|boyfriend|girlfriend|dad|father|mum|mom|mother|son|daughter|baby|child|kid|grandma|grandad|'
      'grandpa|granny|nan|brother|sister|friend|sotul|sotia|iubitul|iubita|tata|tatal|mama|fiul|fiica|copilul|bebe|'
      'bebelusul|bunica|bunicul|fratele|sora|prietenul|prietena|mamaie|tataie',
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
        'subtire ~3 sange*|sangele|singele ; rarefi* ~2 sange*',
  ],
  RedFlagNeed.lithium: ['lithium|litiu|litium|lithiu*|litiul|priadel|camcolit|liskonum|lithionit'],
  RedFlagNeed.maoi: [
    'phenelzin*|fenelzin*|nardil|tranylcypromin*|tranilcipromin*|parnate|isocarboxazid*|izocarboxazid*|marplan|'
        'moclobemid*|aurorix|selegilin*|jumex|eldepryl|rasagilin*|azilect|linezolid*|zyvox*|imao|maoi|maois ; '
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
    'scorching|blazing|boiling|baking ~2 sun|heat|day|hot ; in ~1 this ~1 heat ; cald ~2 rau|tare|foarte|groaznic ~2 '
        'afara ; #heat ~1 de ~1 grade ~2 afara|la umbra ; afara ~3 #heat ~1 de ~1 grade ; fara ~1 aer ~1 conditionat',
  ],
  RedFlagNeed.heavyDrinking: [
    'off ~1 the ~1 booze|drink|wine|beer|alcohol|vodka|sauce ; day ~1 #num ~2 off|without|sober|dry|fara ; #num ~1 days|'
        'zile|h|hours|ore|hrs ~1 without|fara|off ~2 booze|beer|alcohol|bautura|drink|bere|vin|wine|vodka ; went|gone|'
        'going ~1 dry ; cold ~1 turkey ; dry ~1 january|month|week ; ramas|ramasa ~2 fara ~1 bautura|alcool|bere ; '
        'lasat ~2 palinca|tuica|berea|vinul|bautura ; big|heavy ~1 drinker ; normally|usually|de obicei ~3 #num ~1 '
        'bottles|sticle|beers|beri ~2 a|pe ~1 day|zi',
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
    'drinking|drinker|drank ~2 heavily|heavy|a lot|loads|every day|daily|all day|for years ; been ~1 drinking ~4 '
        'every day|daily|for years|heavily|for months|for weeks|a lot ; lasat|las|lasa|lasam|lasasem ~1 bautura|'
        'alcoolul|alcool|bautul|tuica|berea|vinul',
  ],
  RedFlagNeed.antipsychotic: [
    'olanzapin*|zyprexa|quetiapin*|seroquel|ketilept|risperidon*|rispolept|risperdal|aripiprazol*|abilify|'
        'clozapin*|leponex|clozaril|haloperidol*|paliperidon*|xeplion|invega|lurasidon*|latuda|cariprazin*|reagila|'
        'amisulprid*|solian|ziprasidon*|sertindol*|asenapin*|sycrest|brexpiprazol*|rexulti|antipsihotic*|'
        'antipsychotic*|neuroleptic*',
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
  RedFlagNeed.age65: [
    'bunic*|bunica|bunicul|bunicuta|grandma|grandmother|grandad|granddad|grandpa|grandfather|granny|nan|nana|'
        'mamaie|tataie|pensionar*|pensioner|retired|batran*|varstnic*|elderly',
  ],
};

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
              'latrat|bark ; barking ~1 cough ; stridor ; sunet ~1 ciudat|suierat ; hives|urticarie|bube|blotches|welts ~6 '
              'vomit*|voma|vars*|sick|wheez*|breath*|throat|voice ; sufoc*|sufocat*',
        ],
      ]),
    ],
    askNow: ['allergic|alergica|alergie ~2 reaction|reactie ; reactie ~1 alergica ; having ~2 an ~1 allergic'],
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
    phrases: _stroke,
    askNow: _confusion,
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
    phrases: _unresponsive,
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
          'inghiti|sta|merge ; nu ~2 ma ~1 pot ~1 tine ~2 pe ~1 picioare ; nu ~2 ma|se|il|o ~2 mai ~1 tin|tine|tinea|'
          'tineau ~2 pe ~1 picioare|picioarele ; nu ~2 ma|se|il|o ~1 tin|tine|tinea|tineau ~2 picioarele|pe picioare ; '
          'ma|il|o|l|ne ~1 ajuta|ajutat|ajut|ajutam ~3 sa ~1 beau|bea|inghit|inghita|stau|stea ; nu ~2 pot|poate|reusesc|reuseste|mai pot|mai poate ~1 singur|singura ; needs|needed|need|needing ~2 '
          'help|helping ~3 to ~1 drink|eat|swallow|sit|stand ; had|have|has ~1 to ~1 help ~2 him|her|me ~2 drink|eat|'
          'swallow|sit up|stand',
      'hypo*|hipo*|hipoglicemi*|low|lows|glicemi* ~6 trebuit|nevoie|needed|had ~3 ajute|ajuta|ajutor|ajutat|help|'
          'helped ; trebuit|needed|had ~3 sa|to ~2 ma|il|o|l|me|him|her|us ~1 ajute|ajuta|help ~6 hypo*|hipo*|low|lows',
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
      RedFlagCombo([_vomiting, _tummyPain]),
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
    quiet: [..._vomiting, ..._alteredState, '$_vomitSlot'],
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
    phrases: _severeHeadache,
    quiet: [
      'heart ~3 pounding|racing|thumping|hammering|beating ~2 fast|hard ; pounding|racing ~1 heart ; palpitat* ; '
          'palpitatii ; inima ~3 bubuie|bate|zvacneste|o ia razna|galopeaza ; bubuie ~2 inima',
      'stiff ~1 neck ; neck ~3 stiff|rigid ; gat*|ceafa|ceafa ~3 intepenit*|intepenita|teapan*|rigid*|tare',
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
        ['@blood ; nosebleed* ; nose ~1 bleed* ; epistaxis ; taiat|taiata ; cut ~1 myself|my'],
        [
          'wont|doesnt|didnt|cant|cannot|wouldnt|isnt ~2 stop|stopping ; nu ~3 opreste|opresc|opri|oprim|oprit ; '
              'nonstop|non stop|continuu|incontinuu ; keeps ~1 bleeding ; still ~1 bleeding ; inca ~2 sanger*|curge ; '
              'for ~3 hour|hours ; over ~2 an ~1 hour ; de ~2 ora|ore|o ora ; tot ~1 curge',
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
    phrases: [..._confusion, ..._unsteady],
    quiet: _coarseTremor,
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
          'cald ; hot ~1 and ~1 cold ; achy|aches|aching|ache ~2 all ~1 over|everywhere ; ma|il|o ~1 dor ~2 '
          'oasele|incheieturile|muschii|tot corpul ; ma ~1 doare ~2 tot ~1 corpul ; am|are|avea|has|have|got ~1 '
          '#fever ; temperature|temp|temperatura|febra ~4 up|high|sus|crescut*|thirty ~1 eight|nine|forty|treizeci ~2 '
          'opt|noua|patruzeci',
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
      '@drug ~3 lined ~1 up|out ; @drug ~3 counted|laid|set ~1 out ; @drug ~3 saved|stashed|hoarded|hidden ~1 up|away ; '
          'taking|take|swallow|swallowing|gonna take|going to take ~2 them|it|the lot ~1 all ~5 once|when|after|tonight|'
          'asleep|gone|alone|later ; taking|take|swallow|swallowing ~1 all ~1 of ~1 them ~5 once|when|after|tonight|'
          'asleep|gone|alone|later ; once|when|after ~2 everyone|everybody|everyones|the kids|theyre|they are ~2 asleep|'
          'gone|in bed|sleeping ~6 @drug|take|taking|do it|end it ; '
          '@drug ~3 aliniate|numarate|puse deoparte|stranse|ascunse|pregatite ; le ~1 iau|inghit|beau ~2 pe ~1 toate ~5 '
          'cand|dupa|diseara|la noapte|deseara|singur|singura',
      'sinucider*|suicide|moartea ~4 singura ~1 cale|solutie|iesire ; only ~1 way ~1 out ; '
          'rope|noose|funie|funia|franghie|franghia|streang|streangul ~10 tonight|today|diseara|deseara|azi|maine|'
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
          'strip|blister ; took|taken|swallowed|had ~2 too ~1 many ~2 @drug ; took|taken|swallowed|had ~2 #big ~3 @drug '
          '; took|swallowed|taken ~2 a|the ~1 bottle|box|packet ~2 of ; handful ~2 of ~2 @drug',
      'luat|inghitit|baut|luata|inghitit|mancat|luat ~3 toata|toate|tot|toat|toti|intreaga|intreg ~3 cutia|cutie|'
          'pastilele|pastile|flaconul|folia|folie|tabletele|comprimatele|medicamentele|blisterul|punga ; '
          'luat|inghitit|baut ~3 o ~1 cutie|folie ~1 intreaga|intreg ; luat|inghitit|baut ~2 o ~1 cutie|folie|folia|'
          'flacon|punga ~2 de|cu ~1 @drug ; luat|inghitit ~3 #big ~4 @drug ; '
          'luat|inghitit ~3 prea ~1 multe ~2 @drug ; un|o ~1 pumn|mana|gramada|groaza ~2 de ~1 @drug ; '
          'zeci ~2 de ~1 @drug ; am|a ~1 luat ~2 toate ~2 @drug ; luat|inghitit|baut ~2 #num|doua|trei|cateva|mai '
          'multe ~1 cutii|cutie|folii|flacoane|blistere|pachete ~2 de|cu ~1 @drug',
      'took|taken|swallowed|had ~2 #num|two|three|several|a few ~1 boxes|packs|packets|bottles|strips ~2 of ~2 @drug',
      'took|taken|take|swallowed|ate|downed|necked|popped ~3 a ~1 bunch|load|lot|heap|pile|fistful|handful ~1 of ~4 '
          '@drug ; took|taken|swallowed|ate|downed|necked|popped ~2 loads|lots|tons|heaps|dozens ~1 of ~4 @drug',
      'week|weeks|weekly|month|months|monthly|days|fortnight|fortnights ~1 worth ~3 of ~3 @drug ; '
          'took|taken|swallowed|had ~6 @drug ~3 at ~1 once|one time|the same time ~3 by ~1 mistake|accident ; '
          'took|taken|swallowed|had ~3 #num|a|two|three|several|whole|full|entire ~1 day|days|week|weeks|month|months '
          '~2 of ~3 @drug ; luat|inghitit|baut ~4 @drug|doza|dozele ~3 pe ~2 o|toata|doua|trei|cateva|#num ~1 saptamana|'
          'saptamani|luna|luni|zile ; @drug|doza|dozele ~3 pe ~2 o|toata|doua|trei|cateva|#num ~1 saptamana|saptamani|'
          'luna|luni|zile ~3 deodata|odata|o data|dintr o data|dintr o suflare',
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
    direct: ['delirium ~1 tremens ; dt|dts ; sevraj ~3 sever|grav|confuz*|halucin*|convuls*'],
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
    phrases: [
      'dont|do not|dont really|didnt ~2 want ~2 to ~1 be ~1 here|around|alive ; wish ~3 wouldnt|didnt|not|never ~2 '
          'wake ; wish ~2 i|he|she ~1 was|were ~1 dead|gone|never born ; better ~1 off ~2 dead|without me ; '
          'no ~2 point|reason ~2 living|to live|in living|going on|in life ; want ~2 to ~1 disappear ; '
          'thoughts ~2 of ~2 death|dying|suicide|ending|killing ; thinking|think|thought ~3 about ~2 dying|death|'
          'suicide|ending it|not being here ; suicidal* ; suicide|sucide|suicid ; whats|what is ~1 the ~1 point ~3 '
          'living|anymore|of life ; cant ~1 go ~1 on ; tired ~2 of ~1 living|life|being alive ; life ~2 not|isnt ~2 '
          'worth ; would|d ~3 be ~2 better ~1 off ~2 without ~1 me ; everyone ~4 better ~1 off',
      'nu ~2 mai ~1 vreau|vrea ~1 sa ~1 fiu|fie|exist|existe ; nu ~1 vreau ~1 sa ~1 mai ~1 fiu|exist ; '
          'sa ~1 nu ~1 ma ~1 mai ~1 trezesc ; nu ~2 ma ~2 mai ~1 trezesc ; mai ~1 bine ~4 nu ~1 exist|existam|as exista ; '
          'mai ~1 bine ~3 as ~1 muri|fi mort|fi moarta ; mai ~1 bine ~3 n|nu ~2 as ~1 exista|fi nascut|fi ; '
          'mai ~1 bine ~3 sa ~1 nu ~3 exist|ma nasc|ma trezesc|fiu ; nu ~2 mi|imi|isi|si ~2 mai ~1 vad|vede|gasesc ~1 '
          'rostul|sensul ; nu ~2 are|mai are ~1 rost|sens ~3 sa ~1 traiesc|viata|sa mai ; nu ~2 mai ~1 vad|vede|gasesc ~2 '
          'niciun|nici un ~1 rost|sens ; nu ~2 mai ~1 are|au ~2 niciun|nici un ~1 sens|rost ; vreau ~1 sa ~1 dispar ; '
          'ganduri|gandurile ~2 de|despre ~1 sinucidere|moarte|suicid|a muri|sa mor ; ma ~1 gandesc ~3 la ~1 moarte|'
          'sinucidere|sa mor ; ma ~1 gandesc ~3 sa ~1 ma ~1 omor|sinucid ; obosit|obosita|satul|satula ~2 de ~1 viata|'
          'sa traiesc ; s ~1 ar ~1 descurca ~3 fara ~1 mine ; ar ~1 fi ~2 mai ~1 bine ~3 fara ~1 mine ; sinucidere|'
          'suicid',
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
          'overwhelmed|anxious|down|numb|worse|too much ; ^burn|^burning|^cut|^cutting|^hurt|^hurting|^hit|^punch ~1 '
          '^myself|^herself|^himself ~6 to ~1 cope|feel|punish|calm|stop|forget ; ^burn|^burning|^cut|^cutting|^hurt|'
          '^hurting ~1 ^myself|^herself|^himself ~3 ^on ~1 purpose',
      'punch|punching|punched|slap|slapping|slapped ~1 myself|herself|himself ; hit|hitting ~1 myself|herself|himself '
          '~3 when|whenever|in the head|in the face ; bang|banging|banged|hit|hitting ~2 my|his|her ~1 head ~3 against|on '
          '~2 the ~1 wall|walls',
      'ma ~1 tai ; ma ~1 ranesc|zgarii|zgarai|ard|lovesc|julesc|mutilez ~3 iar|din nou|pe|intentionat|special|'
          'singur|singura|cand ; se ~1 taie|ranesc|raneste|zgarie|taia ~3 pe|iar|din nou|singur|singura ; '
          'm ~1 am ~1 taiat|ranit|zgariat|ars|lovit|crestat ~3 iar|din nou|intentionat|special|singur|singura|pana la '
          'sange|pe maini|pe brate|pe picioare|pe incheieturi ; imi ~1 fac ~1 rau ; mi ~1 am ~1 facut ~1 rau ; '
          'automutil*|autovatam*|autoranire ; auto ~1 vatamare|mutilare ; tai ~2 pe ~1 brate|maini|incheieturi|'
          'picioare ; s|m ~1 a|am ~1 taiat ~3 pe ~1 incheieturi|brate|antebrat*|coapse|vene ; taiat|tai ~2 venele',
      'm|s ~1 am|a ~1 taiat|crestat|ranit|ars ~3 pe ~1 brat|bratul|antebrat*|incheietura|coapsa|coapse ; iar|din ~1 nou '
          '~3 m|s ~1 am|a ~1 taiat|crestat|ranit|zgariat|ars ; ma|se ~1 lovesc|loveste|bat|pocnesc|palmuiesc ~3 cu ~1 '
          'pumnii|pumnul|palmele ; ma|se ~1 lovesc|loveste ~3 cu ~1 capul ~2 de|in ; imi|isi|mi|si ~1 dau ~2 pumni|palme '
          '~3 in ~1 cap|fata',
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
              'little|#small hours ; n ~1 am|a ~1 dormit|mai dormit ; dorm|doarme|dormit ~2 '
              'doar|numai|vreo ~1 #small ~1 ore|ora|hours ; dorm|doarme ~1 #small ~1 ore|ora ; dorm|doarme|dormit|'
              'dormi ~2 doar|numai|vreo|cel mult ~1 o|doua|trei|patru|cateva ~1 ore|ora ; dorm|doarme|dormit ~1 o|doua|'
              'trei|patru ~1 ore|ora ; sleeping|sleeps|slept|sleep|getting|gets ~2 #small|two|three|four|a couple|a '
              'few ~1 hours|hrs|hour ; #small ~1 hours ~1 '
              'sleep|of sleep ; dont ~1 need ~2 sleep ; nu ~2 am|are ~1 nevoie ~2 de ~1 somn ; treaz|treaza|treji ~3 '
              'nopti|toata noaptea|zile',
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
              'spending ~1 spree ; cumpar|cumparat|cheltui*|cheltuiesc ~3 tot felul|o gramada|prostii|tone|multe ; '
              'bought|buying|spent|spending ~3 loads|tons|a fortune|so much|thousands ; #big|zeci|sute|suta|mie|dozens|'
              'hundreds|hundred|thousand ~3 proiecte|idei|planuri|projects|ideas|plans|businesses ; proiecte|idei|planuri ~2 noi '
              '~3 in ~1 cap|minte ; new ~1 projects|ideas|plans ~3 in ~1 my ~1 head',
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
          'palinca ; incercat ~4 sa ~1 renunt ~3 la ~1 alcool|bautura|bere ; incercat ~4 sa ~1 beau ~1 mai ~1 putin ; '
          'incercat|incerc ~5 sa ~1 nu ~1 mai ~1 beau|bea ; nu ~1 reusesc|reuseste|reusim ~3 sa ~1 nu ~1 mai ~1 beau|bea ; '
          'nu ~2 ma ~1 pot ~1 lasa ~2 de ~1 bautura|baut|alcool ; dependent* ~2 de ~1 alcool|bautura ; addicted ~2 '
          'to ~1 alcohol|drinking|booze',
    ],
    combos: [
      RedFlagCombo([
        [
          'every|each ~1 day|night|evening ; everyday|daily|zilnic|nightly ; in ~1 fiecare ~1 zi|seara ; seara ~1 de ~1 '
              'seara ; pe ~1 zi',
          'drink*|drank|wine|beer|beers|vodka|whisky|whiskey|bottle|bottles|booze|beau|bea|baut|vin|bere|tarie|tuica|'
              'palinca|alcool|alcohol',
        ],
        [
          'want|wanna|need|trying ~2 to ~1 stop|quit|cut down ; wanna ~1 stop|quit ; vreau|vrea|incerc ~2 sa ~2 '
              'ma ~1 las|opresc ; vreau|vrea ~2 sa ~1 renunt|renunte ; vreau ~2 sa ~1 nu ~1 mai ~1 beau ; vreau ~2 sa ~1 '
              'beau ~1 mai ~1 putin',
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
          'in piept ; stuck|sticks ~3 throat|gat|esophagus|chest|gullet ; ramane|sta ~2 in ~1 gat',
      '@pain ~3 when|cand|la ~2 swallow*|inghit*|inghiti ; @pain ~2 to ~1 swallow ; painful ~2 swallow* ; swallowing '
          '~2 hurts|painful|is hard|difficult ; difficult*|trouble|problem*|hard ~3 swallow*|swallowing ; greu ~2 sa ~1 '
          'inghit ; inghit ~1 greu|cu greu|cu dificultate ; dificultat* ~3 la ~1 inghit*|deglutit* ; disfagi*|dysphag*|'
          'odinofag*|odynophag*',
      'cough*|tus*|choke*|choking|chok*|inec|ineaca|inec|splutter*|sputter*|gag*|gagging|se inneaca|se ineaca ~4 '
          'when|cand|every time|each time|whenever|de fiecare data|while|ori de cate ori ~3 ^eat*|^mananc*|^eating|^drink*|'
          '^beau|^bea|^inghit*|^swallow*|^tea|^coffee|^water|^ceai|^cafea|^apa|^supa|^soup ; cough*|choke*|chok* ~3 on ~2 food|drinks ; ma|se ~1 inec|ineaca ~3 cu ~1 '
          'mancare|mancarea|apa',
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
              'wasnt|hes not|shes not|im not ~2 trying|dieting|on a diet|eating less ; no ~1 idea ~1 why ; dont|do not '
              '~1 know ~1 why ; for ~1 no ~1 reason',
          'fara ~2 sa ~1 vreau|incerc|tin|tina|fac|vrea|vrea ; fara ~1 motiv|dieta|regim|efort ; nu ~3 tin|tine|tinem|'
              'am tinut|a tinut|tinut ~2 dieta|regim|nicio dieta|niciun regim ; nu ~1 stiu|stim ~1 de ~1 ce ; '
              'inexplicabil ; de ~1 la ~1 sine ; nu ~2 incerc|am incercat ~2 sa ~1 slabesc',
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
          'alternating ~3 diarrh*|constipat* ; bowel*|bowels|motions|stools|poo ~3 off|weird|funny|strange|irregular|odd|'
          'different|not right|messed up ~4 for|since ~3 #num|weeks|months|a month|ages|several|a few ; '
          'scaun*|tranzit* ~3 nu ~2 mai ~1 e|este ~1 normal|ca inainte',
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
          'no ~2 period* ; havent|hasnt|didnt|not|dont ~3 had|got|gotten|get ~2 period*|my period|a period ; missed ~3 '
              'period* ; periods ~2 stopped|gone|have stopped ; nu ~3 mi|i ~2 a ~1 venit ~2 ciclul|menstruatia|ciclu ; '
              'n|nu ~2 am|a ~2 mai ~1 avut ~2 ciclu*|menstruatie|menstruatia|menstruatii ; nu ~3 am|mai am|are|mai are ~2 '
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
              'bea|beau|baut ~3 #num|cate|cativa|multi|doi|trei|patru|cinci ~1 litri|l ~2 pe ~1 zi|de apa',
        ],
        [
          'pee*|peeing|wee*|urinat*|urinez|urineaza|urinate|urination|urinating|pipi|pishu|toilet|bathroom|wc|baie|'
              'toaleta|loo ~3 des|often|lot|a lot|all the time|tot timpul|foarte des|din ora|constantly|every hour|'
              'frequent*|mereu|mult|non stop|la fiecare ora|la fiecare|din ora in ora|intruna ; frequent ~1 urination ; '
              'merg|mergem ~3 la ~1 toaleta|baie|wc ~4 des|din ora|tot timpul|mereu|foarte des|de multe ori ; '
              'ma|se ~1 scol|scoala|scoli|trezesc|trezeste ~6 noapte|noaptea ~3 urin*|pipi|toaleta|baie|wc ; '
              'urin*|pipi|toaleta|baie|wc ~5 de ~1 #num|doua|trei|patru|cinci|sase|zece|multe ~1 ori ; de ~1 #num|doua|'
              'trei|patru|cinci|sase|zece|multe ~1 ori ~3 pe ~1 noapte|zi|ora ~3 urin*|pipi|toaleta|baie|wc ; '
              'up|get up|getting up|gets up|wake|waking|wakes|woke ~4 night|nights|in the night|at night ~3 pee*|wee*|'
              'toilet|loo|bathroom|urinate ; pee*|peeing|wee|weeing|urinat*|toilet|loo ~3 all ~1 night|night long|day '
              'and night ; #num|several|many|five|four|three ~1 times ~3 a|at|every ~1 night ~3 pee*|wee*|toilet|loo',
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
    ],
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

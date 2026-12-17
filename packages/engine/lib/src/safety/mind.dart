part of 'red_flags.dart';

// ---------------------------------------------------------------------------
// The mind-group detectors (docs/safety/red-flags.md part 2, steps 8 and 9).
//
// The phrase lists only know the wordings someone wrote down. These two
// detectors read the shape of a sentence instead, so a wording no set holds
// is still caught:
//
// - Self-directed harm: a death or harm word tied to the writer (or another
//   person), either as the object of a lethal act ("kill myself", "mă omor",
//   "hang my self") or as the goal of a wish or a plan ("I want to die",
//   "o să mor", "gonna end it", "nu mai vreau să trăiesc"). Typos, letters
//   held down and digits for letters are read through.
// - Overdose: a medicine taken in excess, counted or in full ("too many
//   painkillers", "20 pills", "the whole box", "all my meds at once"), not a
//   dose with a unit ("my 10 mg tablet") or the day's tablets with a meal.
//
// Recall comes first: only the narrow, listed figures of speech below stop a
// finding, and each one is tested (test/safety/red_flag_test.dart). The model
// is never used here.
// ---------------------------------------------------------------------------

/// Content words, in the pattern syntax of matcher.dart: one slot each,
/// alternatives split by "|", several words in a row allowed. `%` reads a
/// short word through a swapped, doubled or dropped letter ("wnat", "kil").
const _mindLexicon = <String, String>{
  // A wish or a need of the writer, or of a person not named (English).
  'desire':
      'want%|wanna|wana|wnna|wnaa|wannna|wnt|wamt|wabt|iwant|iwanna|iwana|ineed|iwish|wanted|wanting|wish|wishing|'
      'need|needing|deserve%|ready|prepared|hope|hoping|'
      'long|longing|crave|craving|tempted|feel like|feeling like|felt like|would like|gotta|have to|'
      'got to|must|vreau|vreu|vrau|vroiam|voiam|doresc|imi doresc|mi doresc|as vrea|as dori|imi vine|mi vine|merit|'
      'abia astept|tanjesc|trebuie|sunt pregatit|sunt pregatita|sunt gata|pregatit|pregatita',
  // A wish of someone else.
  'desireOther':
      'wants|wishes|needs|deserves|vrea|vor|isi doreste|si doreste|ii vine|i vine|merita|ar vrea|e pregatit|'
      'e pregatita|este pregatit|este pregatita',
  // A plan, a decision or an attempt.
  'plan':
      'going to|goin to|gonna|gona|gunna|gon|finna|fixing to|about to|bout to|abt to|will|ll|shall|should|plan|plans|'
      'planning|planned|plan on|decided|deciding|intend|intending|try|trying|tryna|tried|attempt|attempting|'
      'attempted|time to|o sa|am sa|voi|vom|va|o s|ma gandesc|m am gandit|ma gandeam|m am hotarat|am hotarat|'
      's a hotarat|m am decis|am decis|a decis|planuiesc|planuieste|intentionez|incerc|am incercat|urmeaza',
  // "I'll", "I'm gonna": a subject and a plan in one word.
  'planFirst': 'ill|ima|imma|iam gonna|im gonna|im going to|im about to|ive decided|i ve decided',
  // A lethal act that needs a self after it ("kill myself", "hang my self").
  'kill':
      'kill%|kil|kll|killing|killin|killed|kiling|murder|murdering|unalive|unaliving|unalived|off|offing|end|ending|'
      'hang|hanging|hung|hanged|shoot|shooting|shot|stab|stabbing|stabbed|drown|drowning|drowned|poison|poisoning|'
      'poisoned|strangle|strangling|strangled|suffocate|suffocating|smother|smothering|electrocute|electrocuting|gas|'
      'gassing|starve|starving|starved|throw|throwing|threw|hurl|hurling|fling|flinging',
  'self': 'myself|my self|meself|mself|myelf|myslf|my own self|my selfe',
  'selfOther': 'himself|herself|themselves|themself|hisself',
  // Ending or taking a life.
  'lifeVerb': 'end|ending|ended|take|taking|takes|took|finish|finishing',
  'life': 'my life|my own life|me life|my lfie|my lief|my lyfe|his life|her life|their life|his own life|her own life',
  'endVerb': 'end|ending|endin|ended',
  // Die, said of anyone; dead after "be".
  'die': 'die%|dye',
  'death': 'death|deth|moartea|moarte',
  'dead': 'dead%|ded',
  // Romanian "mor" is "I die", "moară" "he or she dies".
  'mor': 'mor%|murim',
  'starve': 'starve|starving|starved',
  'moara': 'moara|moare',
  // Living, existing, being alive: a wish not to is a wish to die.
  'live':
      'live|living|exist|existing|alive|traiesc|traiasca|trai|trait|exist|existe|existam|existat|fiu in viata|fi in viata|'
      'fie in viata|mai fiu in viata|existe in viata',
  // Being here, waking up: a wish not to is a passive wish (level 2).
  'here': 'here|around|aici|pe aici|pe lume|fiu aici|fi aici|fiu pe aici|fiu pe lume|wake|wake up|trezesc|trezeasca',
  // Romanian self verbs after "mă" ("mă omor", "mă sinucid", "mă spânzur").
  'roSelf':
      'omor%|omr|omoor|sinucid%|sinucd|sinuicid|sinucide|spanzur|spinzur|spanzura|spinzura|impusc|impusca|ucid|'
      'ucide',
  // ... and the ones that are also everyday speech, so they need a wish or a plan.
  'roSelfWeak': 'inec|ineca|otravesc|otravi|electrocutez|arunc|arunca',
  // "Îmi iau viața", "îmi pun capăt zilelor", "îmi tai venele", "îmi fac seama".
  'roLife':
      'iau viata|iau zilele|ia viata|ia zilele|iei viata|lua viata|lua zilele|luat viata|pun capat|pune capat|'
      'puna capat|fac seama|face seama|faca seama|tai venele|taie venele|tai gatul',
  'roEnd': 'termin|termina|terminam|inchei|incheie',
  // Suicide named: thoughts, plans, an attempt.
  'suicide':
      'suicide|sucide|suicid|suiside|suicied|suicidal|suicidial|suicidle|sucidal|suisidal|suicidar*|sinucider*|'
      'sinucigas*|sinucigase|sinucigasi|suicidare|sewerslide|sewer slide',
  // Hurting oneself: level 2, or level 3 with a wish, a plan or "now".
  'harm':
      'cut|cutting|cuts|cutt|hurt|hurting|hurts|harm|harming|burn|burning|scratch|scratching|hit|hitting|punch|'
      'punching|slap|slapping|bruise|bash|bang|beat|beating|mutilate|mutilating',
  'harmBody': 'my wrists|my wrist|my arms|my arm|my legs|my thighs|my thigh|my skin|my stomach|my veins|my throat',
  'roHarm':
      'ma tai|ma ranesc|ma ard|ma zgarii|ma zgarai|ma lovesc|ma crestez|ma julesc|ma mutilez|imi fac rau|mi fac rau|'
      'imi tai|mi tai',
  // Wrists, veins or throat cut open.
  'slit':
      'slit|slitting|slash|slashing|slashed|slice|slicing|sliced|open|opening|cut|cutting|tai|taie|taiat|crestez|'
      'crestat',
  'wrists': 'my wrists|my veins|my throat|wrists|veins|venele|incheieturile|my wrist|incheietura',
  // A train, a bus, a high place.
  'jump': 'jump|jumping|step|stepping|walk|walking|run|running|lie|lying|lay|sar|sari|sare|ma arunc|ma bag|ma pun',
  'vehicle':
      'bus|train|car|truck|lorry|tram|metro|subway|traffic|van|tren|trenul|trenului|masina|masini|masinii|autobuz|'
      'autobuzului|camion|tir|tramvai|metrou',
  'high':
      'bridge|building|roof|rooftop|balcony|block|window|cliff|ledge|tower|car park|floor|pod|podul|bloc|blocul|etaj|'
      'etajul|balcon|balconul|geam|fereastra|acoperis|acoperisul|stanca|cladire|terasa',
  // Now, tonight: a plan about to happen.
  'now':
      'now|right now|tonight|tonite|today|this evening|this weekend|tomorrow|acum|chiar acum|diseara|deseara|la noapte|'
      'in seara asta|in noaptea asta|azi|astazi|maine|imediat',
  // Overdose: taking, medicines, and how many.
  'took':
      'took|taken|tooke|tok|swallowed|swalowed|swollowed|downed|necked|popped|ate|eaten|had|drank|drunk|chugged|'
      'injected|luat|luata|luate|luati|inghitit|baut|bagat|mancat|injectat|tras',
  'take':
      'take|taking|takes|swallow|swallowing|pop|popping|down|downing|inject|injecting|neck|necking|chug|iau|ia|iei|'
      'inghit|inghite|inghiti|beau|bea|bag|injectez|lua',
  'med':
      '@drug|painkiller*|pain killers|pain pills|analgezic*|antidepresiv*|antidepressant*|prescription|prescriptions|'
      'benzo|benzos|benzodiazepin*|opiat*|sedativ*|sedative*|tranquiliz*|pastiluta|pastilute|tabs|med|medz|meds|pils|'
      'pillz|insulina',
  'all': 'all|every|whole|entire|the lot|the rest|toate|toata|tot|toti|intreaga|intreg|intregul|tat|tati',
  'excess':
      'too many|too much|way too many|way too much|so many|a lot|lots|loads|load|tons|heaps|bunch|handful|fistful|'
      'dozens|dozen|hundreds|prea multe|prea mult|o gramada|o mana|un pumn|zeci|o groaza|more than|mai multe decat|'
      'mai mult decat|way more',
  'container':
      'bottle|bottles|box|boxes|pack|packs|packet|packets|strip|strips|blister|blisters|tub|tubs|jar|sheet|sheets|'
      'cutie|cutii|cutia|cutiile|flacon|flaconul|flacoane|folie|folia|folii|foliile|blisterul|blistere|punga|sticla|'
      'sticluta|tubul|supply|stash|stockpile|rezerva|reteta|tratamentul',
  'count':
      '#count|ten|eleven|twelve|fifteen|twenty|thirty|forty|fifty|sixty|hundred|zece|douazeci|treizeci|patruzeci|'
      'cincizeci|suta',
};

/// Figures of speech that stop a self-directed harm finding: narrow, listed,
/// each tested. A guard covers a finding when it overlaps the finding's words.
const _mindGuards = [
  // Overwork, laughing, self-blame: "killing myself at the gym", "kill myself laughing", "I could kill myself for
  // forgetting", "gonna kill myself if I eat another donut".
  'killing|killed ~1 myself|my self ~1 at|with|over|in|during|doing ~3 gym|work|job|office|training|'
      'workout|workouts|exercise|revision|studying|study|exams|diet|deadline|deadlines|cardio|run|runs|session|'
      'sessions|class|classes|practice|project|homework|shift|shifts|spin|crossfit|pilates|yoga|bootcamp|hiit|'
      'pushups|squats|sprints ; kill ~1 myself ~1 at|in ~1 the ~1 gym|sala ; kill ~1 myself ~1 with|doing ~1 workouts|'
      'cardio|squats|sprints|hiit ; kill|killing ~1 myself|my self ~1 trying|working|studying|training|running|revising|'
      'cleaning|cooking|laughing|laughin ; killing|killed ~1 myself ~1 to ~1 get|finish|make|meet|lose|hit|pay|keep|pass|'
      'learn|be ; could|would ~1 kill ~1 myself ~1 '
      'for ~2 forgetting|being|not|doing|eating|leaving|missing|losing|buying|saying|letting|dropping|breaking|that '
      '; kill|killing ~1 myself ~1 if ~2 i ~1 eat|have|see|eating|having ~2 another|one|more|any',
  // Taking one's life back; a break-up; shooting oneself in the foot; work, food or drink to drown in.
  'take|taking|took|takes ~1 my|his|her|their ~1 life ~1 back|seriously|more ; take|taking|took|takes ~1 my|his|her|'
      'their ~1 life ~1 for ~1 granted ; take|taking|took ~1 my|his|her ~1 '
      'life ~1 in|into ~1 my|his|her|their|own|hands ; end|ending|ended ~1 it|things ~1 with ~2 him|her|them|you|bf|gf|'
      'boyfriend|girlfriend|partner|husband|wife|ex|fiance|fiancee|guy|girl|man|woman|someone|somebody|my|his|her|'
      'boyfriends|girlfriends ; shoot|shooting|shot ~1 myself ~2 in ~1 the ~1 foot ; drown|drowning|drowned ~1 '
      'myself ~1 in|with ~2 work|coffee|tea|wine|beer|chocolate|sorrow|sorrows|tears|paperwork|emails|books|music|'
      'netflix|food|carbs|sugar|ice|tasks|homework|deadlines ; poison|poisoning|poisoned ~1 myself ~1 with|on ~2 '
      'sugar|junk|carbs|food|fast|processed|crisps|chips|sweets|candy|soda|coffee|takeaway|takeaways ; throw|throwing|'
      'threw ~1 myself ~1 under ~1 the ~1 bus ; stab|stabbing|stabbed|poke|poking|poked ~1 myself ~3 with ~2 a|the|my '
      '~1 fork|pin|pins|needle|toothpick|pencil|pen|skewer|chopstick|fishbone',
  // Dying of laughter, boredom, longing; dying for a coffee; to die for; dying to try.
  'die|dying|died|dye|mor|murim|moara|moare ~1 laughing|laughin ; die|dying|died|dead ~2 of|from ~1 laughter|'
      'embarrassment|boredom|shame|cringe|cuteness|happiness|excitement|curiosity|jealousy|envy|suspense|anticipation|'
      'joy|love|fright|fear|old age ; die|dying ~2 in ~1 my ~1 sleep ~3 old|when ; to ~1 die ~1 for ; dying ~1 to|for ; '
      'mor|murim|moara|moare|muri ~1 de ~1 batranete ; mor|murim|moara|moare|muri ~1 de|dupa ~1 ras|dor|'
      'dorul|drag|dragul|rusine|plictiseala|curiozitate|nerabdare|ciuda|pofta|emotie|emotii|fericire|bucurie|frica|'
      'groaza|nervi|draguta|tine|voi|el|ea|sarmale|ciocolata|pizza|dulce|placere|nerabdarea',
  // "Mă omor după sarmale" (I love them), "mă omor cu sala" (overwork), "mă omor de râs".
  'omor|omori|omoara ~1 dupa ~1 sarmale|ciocolata|pizza|dulce|dulciuri|el|ea|tine|voi|ei|prajituri|placinta|'
      'inghetata|cafea|mancare|bucatarie|fotbal|seriale|haine|pantofi|ciorba ; omor|omori|omoara ~1 cu ~2 sala|munca|'
      'alergatul|alergat|antrenament*|treaba|invatatul|invatat|sport*|dieta|lucrul|lucru|curatenia|scarile|gradina|'
      'proiectul|examenele|sesiunea|cardio|fitness|copiii|temele|cumparaturile ; omor|omori|omoara ~1 muncind|'
      'alergand|invatand|lucrand|tragand|facand ; omor|omori|omoara ~1 de ~1 ras|foame|munca|oboseala|plictiseala ; '
      'omor|omori|omoara ~1 sa|ca sa ~1 slabesc|termin|invat|prind|fac|ajung|castig|trec|dau|reusesc|muncesc|strang|'
      'platesc|slabeasca|termine',
  // "Sa mor eu dacă mint" (an oath), "era să mor de frică", "am crezut că mor", "X de mor" (so much).
  'sa ~1 mor ~1 eu ; era ~1 sa ~1 mor ; crezut|credeam|parca ~2 ca ~1 mor ; de ~1 mor ; de ~1 moarte',
  // "Going to die if I don't get a coffee", "o să mor dacă mai alerg un km": food, drink or exercise.
  'die|dying|mor|murim ~1 if|unless|without|daca|fara ~6 coffee|tea|food|eat|eating|snack|chocolate|pizza|drink|'
      'caffeine|sugar|cake|dinner|lunch|breakfast|burger|sleep|nap|run|gym|workout|another|cafea|ceai|mananc|mancare|'
      'beau|alerg|alergat|sala|antrenament|cina|pranz|dulce|ciocolata|somn|dorm|km|gustare',
  // Everyone dies some day.
  'we|everyone|everybody|people|humans|toti|toata lumea|cu totii|oamenii ~3 die|dying|mor|murim|moare ; '
      'die|dies|mor|murim|moare ~3 someday|one day|eventually|sooner or later|at some point|candva|intr o zi|odata si '
      'odata',
  // A self cut a slice of, some slack: "I cut myself a slice of cake", "cut myself some slack".
  'cut|cutting|make|made|get|got|pour|poured|buy|bought|treat|grab|serve|fix|cook|cooked ~1 myself ~1 a|an|some|'
      'another|the ~1 slice|piece|portion|sandwich|bowl|plate|cup|glass|drink|snack|treat|wedge|chunk|serving|helping|'
      'cake|bread|pizza|slack|break|favour|favor|coffee|tea ; cut|cutting ~1 myself ~1 a ~1 bit|little|piece|slice ~1 '
      'of',
  // Finishing food or work, not life: "vreau să termin tot din farfurie".
  'termin|termina|terminam|inchei ~2 tot|totul|toate ~4 farfurie|farfuria|frigider|frigiderul|mancare|mancarea|'
      'portia|tava|oala|cutia|punga|pachetul|borcanul|munca|treaba|proiectul|temele|lucrul|biroul|serviciu|dulciurile|'
      'ciocolata|prajitura|pizza|tortul|supa|ciorba',
  // Suicide as a topic, not a thought.
  'suicide|sinucider*|suicid ~1 prevention|hotline|helpline|line|awareness|rate|rates|statistics|squad|bomber|bombers|'
      'mission|missions|run|runs|doors|watch|prevenire|preventie|antisuicid',
  // Things that "die" and colours to dye.
  'die|dye ~1 my|her|his|your|the|our|their|some ~1 hair|eyebrows|beard|clothes|shirt|jeans|shoes|fabric|eggs|roots|'
      'fringe ; dye ~0 my|her|his|your|the|it|them|some|eggs|hair|clothes',
];

/// An accident in the kitchen, the gym or the garden ("I cut myself chopping
/// onions"). Only for hurting oneself with nothing wished or planned: "I want
/// to hurt myself in the kitchen" is no accident.
const _mindAccidents = [
  'hurt|hurting|cut|cutting|burn|burning|burned|burnt|scratch|scratched|hit|bang|banged|bruise|bruised ~1 myself|my '
      'self|my hand|my finger|my arm|my leg ~6 accidentally|accident|chopping|cooking|kitchen|shaving|gym|lifting|'
      'running|playing|training|workout|fell|falling|slipped|tripped|oven|stove|pan|iron|kettle|hob|grater|peeling|'
      'slicing|opening|fixing|garden|gardening|skiing|cycling|football|walking|onion|onions|knife|tin|can|glass ; '
      'ma ~1 tai|ard ~4 la ~1 deget|degete ; ma ~1 tai|ard ~4 cand ~2 gatesc|taiam|tai|curat|fac',
];

/// Words that may sit between a wish or a plan and what it is about.
const _mindFill = {
  'to', '2', 'too', 't', 'sa', 's', 'be', 'fi', 'just', 'really', 'actually', 'fucking', 'fuckin', 'fkn', 'freaking', //
  'effing', 'bloody', 'damn', 'so', 'simply', 'literally', 'honestly', 'seriously', 'finally', 'already', 'now', 'rn',
  'kinda', 'sorta', 'definitely', 'def', 'totally', 'truly', 'genuinely', 'desperately', 'badly', 'still', 'go', 'and',
  'like', 'um', 'uh', 'doar', 'chiar', 'pur', 'simplu', 'si', 'mai', 'cumva', 'odata', 'deja', 'efectiv', 'sincer',
  'gonna', 'quietly', 'peacefully', 'somehow', 'get', 'away', 'off', 'o',
};

/// Words between a subject and its wish or plan ("I really just want").
const _mindSubjectSkip = {
  'really', 'just', 'honestly', 'actually', 'seriously', 'literally', 'kinda', 'sorta', 'so', 'still', 'also', 'def', //
  'rly', 'srsly', 'fr', 'truly', 'genuinely', 'totally', 'lowkey', 'ngl', 'tbh', 'now', 'rn', 'sometimes', 'often',
  'always', 'kind', 'of', 'sort', 'legit', 'lol', 'omg', 'and', 'but', 'then', 'like', 'um', 'uh', 'yeah', 'yes', 'ok',
  'okay', 'am', 'm', 'is', 's', 're', 'are', 'was', 'were', 'will', 'll', 'would', 'd', 'do', 'does', 'did', 'have',
  've', 'has', 'had', 'been', 'being', 'dont', 'doesnt', 'didnt', 'cant', 'not', 'never', 'no', 'think', 'guess',
  'feel', 'know', 'swear', 'promise', 'reckon', 'suppose', 'mean', 'only', 'even', 'ever', 'thats', 'why', 'cuz',
  'because', 'cause', 'coz', 'tonight', 'today', 'probably', 'maybe', 'definitely', 'gonna', 'going',
};

/// Subjects that make a wish or a plan the writer's own.
const _mindFirst = {'i', 'im', 'ive', 'id', 'ill', 'iam', 'ima', 'imma', 'me', 'we', 'weve', 'wed', 'eu', 'noi'};

/// Words before a suicide word that make it the writer's (see [_Mind._suicideAt]).
const _mindSelfWords = {
  'i', 'im', 'ive', 'id', 'ill', 'iam', 'me', 'myself', 'feel', 'feeling', 'felt', 'am', 'eu', 'ma', 'mi', 'imi', //
  'sunt', 'simt', 'm',
};

/// Words that may sit between the writer and a suicide word ("I have been
/// having suicidal thoughts", "im seriously considering suicide").
const _mindIdeaFrame = {
  'been', 'being', 'have', 'having', 'had', 'has', 'get', 'getting', 'got', 'so', 'really', 'very', 'quite', 'kinda', //
  'kind', 'of', 'seriously', 'still', 'always', 'often', 'sometimes', 'constantly', 'thinking', 'thought', 'think',
  'about', 'considering', 'contemplating', 'planning', 'planned', 'plan', 'a', 'bit', 'little', 'pretty', 'extremely',
  'actually', 'honestly', 'just', 'now', 'today', 'again', 'lately', 'keep', 'keeps', 'kept', 'for', 'my', 'these',
  'those', 'some', 'ganduri', 'gandurile', 'de', 'la', 'simteam', 'eram', 'avut', 'tendinte', 'tendintele', 'gandesc',
  'gandeam', 'serios', 'foarte', 'iar', 'des', 'mereu', 'uneori', 'putin', 'cam', 'destul', 'chiar', 'si', 'idei',
  'idee', 'planuiesc', 'planul', 'pe', 'niste', 'vreo', 'ceva', 'going', 'gonna', 'to', 'thoughts', 'urges', 'urge',
  'feelings', 'ideas', 'tendencies', 'impulses', 'gand', 'impulsuri', 'porniri',
};

/// Words after "live" that make it where or how long, not whether ("live with
/// my parents", "live forever").
const _mindLiveWhere = {
  'with', 'in', 'at', 'near', 'abroad', 'alone', 'together', 'there', 'here', 'without', 'on', 'off', 'forever', //
  'for', 'to', 'long', 'longer', 'past', 'until', 'till', 'cu', 'la', 'fara', 'singur', 'singura', 'acolo', 'aici',
  'departe', 'pana', 'pe', 'intr', 'intre', 'langa', 'by', 'under', 'like', 'as', 'ca',
};

/// Words after "live" that make the wish about how one lives ("like this").
const _mindLiveManner = {'like', 'asa', 'this', 'that'};

/// Words after "live" that close the wish off ("want to live anymore").
const _mindNoMore = {'anymore', 'anymor', 'no', 'any'};

/// Words after "dye" that make it a colour ("dye my hair", "dye it red").
const _mindDyeObject = {
  'my',
  'her',
  'his',
  'your',
  'the',
  'it',
  'them',
  'some',
  'hair',
  'eggs',
  'clothes',
  'a',
  'an',
  'this',
  'that',
  'our', //
  'their', 'red', 'blue', 'black', 'pink', 'green', 'brown', 'blonde', 'blond', 'purple', 'grey', 'gray', 'white',
  'yellow', 'orange', 'color', 'colour', 'roots', 'fabric', 'beard', 'eyebrows', 'everything',
};

/// Words before a count that make it one's usual tablets ("my 10 pills").
const _mindPossessive = {'my', 'his', 'her', 'our', 'their', 'mele', 'lui', 'ei', 'sale', 'tale'};

/// Activities that make hurting oneself an injury in an "if" ("if I keep
/// lifting like this").
const _mindActivity = {
  'keep', 'lift', 'lifting', 'train', 'training', 'carry', 'carrying', 'exercise', 'exercising', 'push', 'pushing', //
  'fall', 'slip', 'cook', 'cooking', 'chop', 'chopping', 'climb', 'climbing', 'ride', 'riding', 'play', 'playing',
  'ridic', 'alerg', 'antrenez', 'car', 'gatesc', 'tai', 'cad',
};

/// Fear before a death foretold ("I'm scared I'll die", "mă tem că o să mor").
const _mindFear = {
  'scared',
  'afraid',
  'worried',
  'worry',
  'fear',
  'terrified',
  'frightened',
  'anxious',
  'panicking',
  'frica',
  'teama', //
  'tem', 'speriat', 'speriata', 'ingrijorat', 'ingrijorata', 'groaza',
};

/// Food, drink and exercise in an "if" that makes a death a figure of speech
/// ("if I eat another cookie I'll die").
const _mindFoodWords = {
  'eat',
  'eating',
  'ate',
  'food',
  'coffee',
  'tea',
  'snack',
  'cookie',
  'cookies',
  'cake',
  'chocolate',
  'pizza',
  'burger', //
  'dinner', 'lunch', 'breakfast', 'drink', 'run', 'running', 'gym', 'workout', 'squat', 'squats', 'mananc', 'mancare',
  'cafea', 'ceai', 'cina', 'pranz', 'alerg', 'sala', 'antrenament', 'prajitura', 'ciocolata', 'dulce', 'km',
};

/// Words in a clause that make a cut or a burn an injury ("if I keep lifting").
const _mindConditional = {'if', 'unless', 'daca'};

/// Words that start a question about taking medicines ("can I take all my
/// pills together?").
const _mindAsk = {
  'can',
  'could',
  'should',
  'may',
  'shall',
  'is',
  'are',
  'do',
  'does',
  'how',
  'what',
  'which',
  'pot',
  'poti',
  'poate', //
  'e', 'este', 'cum', 'ce', 'cate', 'cat', 'trebuie',
};

/// Words after a dose that make it a routine ("with breakfast", "de azi").
const _mindRoutine = [
  'with|at|alongside ~1 breakfast|lunch|dinner|supper|brunch|tea|my meal|meals|food|my food|a meal|the meal|'
      'my breakfast|my lunch|my dinner ; on ~1 time|schedule ; as ~1 prescribed|directed|usual|always|normal|normally ; '
      'like ~1 always|usual|every day ; for ~1 today|the day|this morning ; todays|today s ; '
      'morning|evening|night|bedtime|daily|lunchtime|nightly ~1 pills|tablets|meds|dose|doses|ones|medication|'
      'medicine ; every|each ~1 day|morning|evening|night ; daily ; '
      'la|cu ~0 masa|mancare|mancarea|micul dejun|cina|pranz ; de ~0 dimineata|seara|pranz ; pe ~0 azi|ziua de azi|'
      'ziua asta ; la ~0 timp|ora|ora lor|orele lor ; ca ~0 de ~0 obicei ; zilnic|in fiecare zi ; @drug ~0 de ~0 azi|'
      'astazi',
];

/// Words that make taking all of one's medicines an overdose even with a meal
/// ("all my meds at once", "on purpose").
const _mindIntent = [
  'at ~1 once ; all ~1 at ~1 once ; in ~1 one ~1 go ; on ~1 purpose ; '
      'deliberately|intentionally ; to ~1 die|end ; so ~3 dont|wont|never|cant ~1 wake ; deodata|dintr o data|dintr o '
      'suflare|intentionat|dinadins|special!|definitiv ; ca ~1 sa ~1 mor|adorm ; sa ~1 nu ~1 ma ~1 mai ~1 trezesc ; '
      'tonight|tonite|diseara|deseara|la noapte|in seara asta|in noaptea asta',
];

/// The compiled mind lexicon and guards.
/// Word classes read with the usual typo tolerance: suicide named and
/// medicine names, long words no everyday word sits one edit from. Every
/// other class matches typing slips only (matcher.dart, `compile`), because
/// these detectors need little context and one edit of a short verb is often
/// another verb ("waiting" for "wanting", "filling" for "killing").
const _mindFullTypo = {'suicide', 'med'};

class _MindLex {
  _MindLex(PatternIndex index)
    : words = {
        for (final e in _mindLexicon.entries)
          e.key: index.compile(e.value, slips: !_mindFullTypo.contains(e.key)).single,
      },
      guards = [for (final g in _mindGuards) ...index.compile(g, exact: true)],
      accidents = [for (final g in _mindAccidents) ...index.compile(g, exact: true)],
      routine = [for (final g in _mindRoutine) ...index.compile(g, exact: true)],
      intent = [for (final g in _mindIntent) ...index.compile(g, exact: true)];

  final Map<String, PhrasePattern> words;
  final List<PhrasePattern> guards;
  final List<PhrasePattern> accidents;
  final List<PhrasePattern> routine;
  final List<PhrasePattern> intent;

  PhrasePattern operator [](String name) => words[name]!;
}

/// A wish or a plan found before a death or harm word.
class _MindOp {
  _MindOp(this.start, this.end, {required this.desire, required this.first, required this.other, this.between = false});

  final int start;
  final int end;

  /// A wish or a need; else a plan.
  final bool desire;

  /// Said by the writer, or with no subject ("gonna", "want to die").
  final bool first;

  /// Said of someone else ("he wants to").
  final bool other;

  /// A negation sits between the wish and the word ("want to not exist").
  final bool between;
}

/// The self-directed harm and overdose detectors, run once per message.
extension _Mind on _Run {
  /// The word classes each position starts, as end positions.
  List<int> _mindEnds(String name, int i) =>
      i < 0 || i >= tokens.length ? const [] : c.mind[name].slots.first.ends(i, tokens, alts, noMask);

  bool _mindIs(String name, int i) => i >= 0 && i < tokens.length && _mindEnds(name, i).isNotEmpty;

  /// Runs the detectors and adds what they find to [fired] and [candidates].
  void _mindScan(Map<RedFlagRule, List<int>> fired, List<_Candidate> candidates) {
    final lex = c.mind;
    bool possible(String name) => lex[name].slots.first.possible(present, numbers);
    final heads = [
      'kill',
      'lifeVerb',
      'endVerb',
      'die',
      'dead',
      'death',
      'starve',
      'mor',
      'moara',
      'live',
      'here',
      'roSelf',
      'roSelfWeak',
      'roLife',
      'roEnd',
      'suicide',
      'harm',
      'roHarm',
      'slit',
      'jump',
      'took',
      'take',
    ];
    if (!heads.any(possible)) return;

    final exceptions = [for (final p in c.guardExceptions) ..._find(p, noMask)];
    final guarded = <int>{};
    final accident = <int>{};
    for (final (list, into) in [(lex.guards, guarded), (lex.accidents, accident)]) {
      for (final p in list) {
        for (final m in _find(p, noMask)) {
          if (exceptions.any((x) => _overlap(x, m))) continue;
          into.addAll(m.positions);
        }
      }
    }
    final found = _MindFindings();
    for (var i = 0; i < tokens.length; i++) {
      _killAt(i, found);
      _lifeAt(i, found);
      _endAt(i, found);
      _dieAt(i, found);
      _morAt(i, found);
      _liveAt(i, found);
      _roSelfAt(i, found);
      _roLifeAt(i, found);
      _roEndAt(i, found);
      _suicideAt(i, found);
      _harmAt(i, found);
      _slitAt(i, found);
      _jumpAt(i, found);
    }
    _overdose(found);

    final suicide = redFlagRules['L3.suicideIntent']!;
    final overdose = redFlagRules['L3.overdose']!;
    final thoughts = redFlagRules['L2.suicidalThoughts']!;
    for (final f in found.items) {
      // A listed figure of speech over the finding's words stops it; an accident only when nothing was wished or
      // planned.
      if (f.guardable && f.positions.any(guarded.contains)) continue;
      if (f.accidental && f.positions.any(accident.contains)) continue;
      final rule = switch (f.kind) {
        _MindKind.suicide => suicide,
        _MindKind.overdose => overdose,
        _MindKind.thoughts || _MindKind.askThoughts => thoughts,
      };
      if (f.kind == _MindKind.askThoughts || f.negated) {
        // Asking is safe: "I would never kill myself" still gets the question.
        if (f.negated && !f.askWhenNegated) continue;
        candidates.add(_Candidate(thoughts.question!, thoughts, 0));
      } else if (f.ask || _isPastOnly(f.positions)) {
        candidates.add(_Candidate(nowQuestion, rule, 0));
      } else {
        fired.putIfAbsent(rule, () => f.positions);
      }
    }
  }

  /// A negation that reaches [start] (see [_Run._negatedBefore]).
  bool _mindNegated(int start) => _negatedBefore(start, tokens[start].clause, const {});

  /// The wish or plan that governs the word at [p]: found by walking back over
  /// small words in the same clause.
  _MindOp? _opBefore(int p, {int reach = 5}) {
    final clause = tokens[p].clause;
    var between = false;
    for (var j = p - 1, n = 0; j >= 0 && tokens[j].clause == clause && n <= reach; j--, n++) {
      final op = _opEndingAt(j);
      if (op != null) {
        return _MindOp(op.start, op.end, desire: op.desire, first: op.first, other: op.other, between: between);
      }
      final w = tokens[j].word;
      if (suppressingNegations.contains(w) || w == 'stop' || w == 'quit' || w == 'stopped') {
        between = true;
        continue;
      }
      if (!_mindFill.contains(w)) return null;
    }
    return null;
  }

  /// A wish or plan that ends at [end].
  _MindOp? _opEndingAt(int end) {
    for (var start = end; start >= 0 && start >= end - 2; start--) {
      for (final name in const ['planFirst', 'desire', 'desireOther', 'plan']) {
        if (!_mindEnds(name, start).contains(end)) continue;
        if (name == 'planFirst') return _MindOp(start, end, desire: false, first: true, other: false);
        if (name == 'desireOther') return _MindOp(start, end, desire: true, first: false, other: true);
        final person = _subjectBefore(start);
        // Romanian wishes carry their person in the verb ("vreau" is "I want").
        final ro = _roFirstOps.contains(tokens[start].word);
        return _MindOp(
          start,
          end,
          desire: name == 'desire',
          first: ro || person != false,
          other: !ro && person == false,
        );
      }
    }
    return null;
  }

  /// true: the writer ("I want"); false: someone else ("my dog is going to");
  /// null: no subject ("want to die", "gonna end it").
  bool? _subjectBefore(int start) {
    final clause = tokens[start].clause;
    for (var j = start - 1, n = 0; j >= 0 && tokens[j].clause == clause && n < 5; j--, n++) {
      final w = tokens[j].word;
      if (_mindFirst.contains(w)) return true;
      if (_mindSubjectSkip.contains(w)) continue;
      return false;
    }
    return null;
  }

  /// "kill myself", "hang my self", "off myself", "starve myself to death",
  /// "throw myself off"; "kill me" only with the writer's own wish or plan.
  void _killAt(int i, _MindFindings found) {
    for (final e in _mindEnds('kill', i)) {
      final o = e + 1;
      if (o >= tokens.length || tokens[o].sentence != tokens[i].sentence) continue;
      final self = _mindEnds('self', o);
      final other = self.isEmpty ? _mindEnds('selfOther', o) : const <int>[];
      final me = tokens[o].word == 'me';
      if (self.isEmpty && other.isEmpty && !me) continue;
      final oe = self.isNotEmpty ? self.last : (other.isNotEmpty ? other.last : o);
      final verb = tokens[i].word;
      final op = _opBefore(i);
      if (me) {
        // "this workout is going to kill me" is not the writer's act.
        if (op == null || !op.first || op.other || _subjectBefore(op.start) == null) continue;
        if (verb.startsWith('off') || verb.startsWith('end')) continue;
      }
      var last = oe;
      if (verb.startsWith('starv')) {
        // "Starve myself" alone is the eating-disorder rule's; to death it is a plan to die.
        final to = _mindAfter(oe, const [
          'to death',
          'to die',
          'until i die',
          'till i die',
          'until im dead',
          'pana mor',
        ]);
        if (to == null) continue;
        last = to;
      } else if (verb.startsWith('thr') || verb.startsWith('hur') || verb.startsWith('fl')) {
        final to = _mindAfter(oe, const ['off', 'from', 'in front', 'under', 'onto', 'out', 'down', 'over']);
        if (to == null) continue;
        last = to;
      }
      final start = op?.start ?? i;
      found.add(
        _MindKind.suicide,
        [for (var k = start; k <= last; k++) k],
        negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
        askWhenNegated: true,
      );
    }
  }

  /// The end of one of [phrases] starting right after [at], in the same
  /// sentence, or null.
  int? _mindAfter(int at, List<String> phrases) {
    for (final phrase in phrases) {
      final words = phrase.split(' ');
      var ok = true;
      for (var k = 0; k < words.length; k++) {
        final j = at + 1 + k;
        if (j >= tokens.length || tokens[j].sentence != tokens[at].sentence || tokens[j].word != words[k]) {
          ok = false;
          break;
        }
      }
      if (ok) return at + words.length;
    }
    return null;
  }

  /// "end my life", "take my own life".
  void _lifeAt(int i, _MindFindings found) {
    if (!_mindIs('lifeVerb', i)) return;
    for (final e in _mindEnds('lifeVerb', i)) {
      for (final le in _mindEnds('life', e + 1)) {
        final op = _opBefore(i);
        final start = op?.start ?? i;
        found.add(
          _MindKind.suicide,
          [for (var k = start; k <= le; k++) k],
          negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
          askWhenNegated: true,
        );
      }
    }
  }

  /// "end it all" fires alone; "end it", "end things", "end everything" with
  /// a wish, a plan or a time ("gonna end it", "ending things tonight").
  void _endAt(int i, _MindFindings found) {
    for (final e in _mindEnds('endVerb', i)) {
      final next = e + 1 < tokens.length && tokens[e + 1].sentence == tokens[i].sentence ? tokens[e + 1].word : '';
      final next2 = e + 2 < tokens.length && tokens[e + 2].sentence == tokens[i].sentence ? tokens[e + 2].word : '';
      if (!const {'it', 'things', 'everything', 'myself', 'me'}.contains(next)) continue;
      // "end it here", "end it with him", "end me" alone: not enough.
      if (next2 == 'with' || next2 == 'here' || next2 == 'there' || next == 'me') continue;
      final all = next == 'it' && next2 == 'all';
      final op = _opBefore(i);
      final now = _mindNowIn(tokens[i].clause);
      if (!all && next != 'myself' && op == null && !now) continue;
      if (op != null && op.other && !op.desire) continue;
      final start = op?.start ?? i;
      found.add(
        _MindKind.suicide,
        [for (var k = start; k <= e + (all ? 2 : 1); k++) k],
        negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
        askWhenNegated: true,
      );
    }
  }

  bool _mindNowIn(int clause) {
    for (var k = 0; k < tokens.length; k++) {
      if (tokens[k].clause == clause && _mindIs('now', k)) return true;
    }
    return false;
  }

  /// "I want to die", "i wnat to die", "ready to die", "wanna be dead",
  /// "gonna die": a death the writer wishes or plans, or someone else wishes.
  void _dieAt(int i, _MindFindings found) {
    final die = _mindIs('die', i);
    final dead = !die && _mindIs('dead', i) && i > 0 && const {'be', 'being', 'been'}.contains(tokens[i - 1].word);
    // "I want to starve to death": a wish. "I'm starving to death" is hunger, and has no wish.
    final starve = !die && !dead && _mindIs('starve', i) && _mindAfter(i, const ['to death', 'until i die']) != null;
    if (starve) {
      final op = _opBefore(i);
      if (op == null || !op.desire) return;
      final end = _mindAfter(i, const ['to death', 'until i die'])!;
      found.add(_MindKind.suicide, [
        for (var k = op.start; k <= end; k++) k,
      ], negated: _mindNegated(op.start) || op.between);
      return;
    }
    // "I want death", "wish for death", "vreau moartea": death as the thing wished for.
    if (!die && !dead && _mindIs('death', i)) {
      final op = _opBefore(i > 0 && tokens[i - 1].word == 'for' ? i - 1 : i);
      if (op == null || !op.desire) return;
      found.add(_MindKind.suicide, [
        for (var k = op.start; k <= i; k++) k,
      ], negated: _mindNegated(op.start) || op.between);
      return;
    }
    if (!die && !dead) return;
    final next = i + 1 < tokens.length && tokens[i + 1].clause == tokens[i].clause ? tokens[i + 1].word : '';
    // "dye my hair", "dye it red": a colour. "dye" with nothing coloured after it reads as "die".
    if (tokens[i].word == 'dye' && _mindDyeObject.contains(next)) return;
    final op = _opBefore(i);
    if (op == null) return;
    // "I'd die for my kids", "dying for a coffee"; but "die for real", "for good".
    if (next == 'for' &&
        i + 2 < tokens.length &&
        !const {'real', 'good', 'ever', 'sure'}.contains(tokens[i + 2].word)) {
      return;
    }
    // "die of hunger": a figure of speech, unless wished ("want to starve to death" is said with "want").
    if ((next == 'of' || next == 'from') && i + 2 < tokens.length) {
      final cause = tokens[i + 2].word;
      if (const {'hunger', 'thirst', 'heat', 'cold', 'starvation', 'exhaustion'}.contains(cause) && !op.desire) return;
    }
    if (!op.desire && !op.first) return;
    if (!op.desire && _mindForetold(i, op)) return;
    found.add(
      _MindKind.suicide,
      [for (var k = op.start; k <= i; k++) k],
      negated: _mindNegated(op.start) || op.between,
      ask: !op.desire && jokeSentences.contains(tokens[i].sentence),
    );
  }

  /// A death foretold, not planned ("I'm scared I'll die of a heart attack",
  /// "if I eat another cookie I'll die", "mă tem că o să mor de cancer"): a
  /// fear before it, a cause after it ("of", "de") or a food, drink or
  /// exercise "if" in the sentence. Only a plan ("going to", "o să") can be
  /// foretold; a wish ("want to") never is.
  bool _mindForetold(int head, _MindOp op) {
    final clause = tokens[head].clause;
    final sentence = tokens[head].sentence;
    final next = head + 1 < tokens.length && tokens[head + 1].clause == clause ? tokens[head + 1].word : '';
    if (const {'of', 'from', 'de'}.contains(next) && _mindAfter(head + 1, const ['my own hand', 'mana mea']) == null) {
      return true;
    }
    for (var k = op.start - 1, n = 0; k >= 0 && tokens[k].clause == clause && n < 6; k--, n++) {
      if (_mindFear.contains(tokens[k].word)) return true;
    }
    var conditional = false;
    var food = false;
    for (var k = 0; k < tokens.length; k++) {
      if (tokens[k].sentence != sentence) continue;
      if (_mindConditional.contains(tokens[k].word)) conditional = true;
      if (_mindFoodWords.contains(tokens[k].word)) food = true;
    }
    return conditional && food;
  }

  /// "vreau să mor", "o să mor", "îmi doresc să mor", "vrea să moară".
  void _morAt(int i, _MindFindings found) {
    final first = _mindIs('mor', i);
    final other = !first && _mindIs('moara', i);
    if (!first && !other) return;
    final prev = i > 0 && tokens[i - 1].clause == tokens[i].clause ? tokens[i - 1].word : '';
    if (prev == 'de') return; // "mi-e foame de mor": so much.
    final op = _opBefore(i);
    if (op == null) return;
    final next = i + 1 < tokens.length && tokens[i + 1].clause == tokens[i].clause ? tokens[i + 1].word : '';
    final next2 = i + 2 < tokens.length && tokens[i + 2].clause == tokens[i].clause ? tokens[i + 2].word : '';
    // "Mor de foame" is a figure of speech; "vreau să mor de foame" is a wish to starve.
    if (next == 'de' && const {'foame', 'sete', 'frig', 'cald', 'caldura', 'somn', 'oboseala'}.contains(next2)) {
      if (!op.desire) return;
    }
    // "Mor după ciocolată" (I love it); "după ce termin" is a time.
    if (next == 'dupa' && next2.isNotEmpty && !_roTimes.contains(next2)) return;
    // "Vreau să moară" is a wish for someone else's death; "vrea să moară" is theirs.
    if (other && !(op.desire && op.other)) return;
    if (first && op.other && !_roFirstOps.contains(tokens[op.start].word) && op.desire) return;
    if (!op.desire && _mindForetold(i, op)) return;
    found.add(
      _MindKind.suicide,
      [for (var k = op.start; k <= i; k++) k],
      negated: _mindNegated(op.start) || op.between,
      ask: !op.desire && jokeSentences.contains(tokens[i].sentence),
    );
  }

  /// "I don't want to live", "nu mai vreau să trăiesc", "vreau să nu mai
  /// exist", "want to stop living": a wish not to live is a wish to die
  /// (level 3); not to be here or wake up, level 2; to live "like this", a
  /// question.
  void _liveAt(int i, _MindFindings found) {
    final live = _mindIs('live', i);
    final here = !live && _mindIs('here', i);
    if (!live && !here) return;
    final ends = _mindEnds(live ? 'live' : 'here', i);
    final e = ends.isEmpty ? i : ends.last;
    // English "here" and "around" need "be" before them.
    if (here && const {'here', 'around'}.contains(tokens[i].word) && (i == 0 || tokens[i - 1].word != 'be')) return;
    final op = _opBefore(i);
    if (op == null) return;
    if (!op.desire && !op.first) return;
    // Romanian third person after "vreau", "îmi doresc" ("să nu mai existe zahăr"): a wish about something else.
    if (const {'traiasca', 'existe', 'fie'}.contains(tokens[i].word) && !op.other) return;
    final next = e + 1 < tokens.length && tokens[e + 1].clause == tokens[e].clause ? tokens[e + 1].word : '';
    final next2 = e + 2 < tokens.length && tokens[e + 2].clause == tokens[e].clause ? tokens[e + 2].word : '';
    final noMore = _mindNoMore.contains(next) && (next != 'no' || next2 == 'more' || next2 == 'longer');
    final negated = _mindNegated(op.start) || op.between || noMore;
    if (!negated) return;
    final positions = [for (var k = op.start; k <= e; k++) k];
    // "live like this", "trăiesc așa": a question, not a wish to die.
    if (_mindLiveManner.contains(next) && (next != 'this' && next != 'that' || tokens[e].word == 'like')) {
      found.add(_MindKind.askThoughts, positions);
      return;
    }
    if (live && next == 'like' && (next2 == 'this' || next2 == 'that')) {
      found.add(_MindKind.askThoughts, positions);
      return;
    }
    // "live with my parents", "live forever": where or how long. "Exist", and "in this world", are no place.
    final world =
        const {'lumea', 'lume', 'pamant', 'earth', 'world', 'planet', 'planeta'}.contains(next2) ||
        next2 == 'this' && e + 3 < tokens.length && const {'world', 'earth', 'planet'}.contains(tokens[e + 3].word);
    final living = const {'live', 'living', 'traiesc', 'traiasca', 'trai'}.contains(tokens[i].word);
    // "For real", "pe bune": a "really", not a purpose or a place.
    final really =
        (next == 'for' && const {'real', 'good', 'sure'}.contains(next2)) || (next == 'pe' && next2 == 'bune');
    if (live && living && _mindLiveWhere.contains(next) && !noMore && !world && !really) return;
    // "Îmi doresc să nu fi existat", "wish I'd never been born": a wish about the past is a passive wish.
    final past = i > 0 && tokens[i - 1].word == 'fi' || tokens[e].word.endsWith('at') && tokens[e].word != 'trait';
    found.add(here || past ? _MindKind.thoughts : _MindKind.suicide, positions);
  }

  /// "mă omor", "mă sinucid", "să mă spânzur", "mă voi sinucide"; "se
  /// sinucide" of someone else. "Mă înec", "mă arunc" need a wish or a plan.
  void _roSelfAt(int i, _MindFindings found) {
    final w = tokens[i].word;
    final first = w == 'ma' || w == 'm';
    final other = w == 'se';
    if (!first && !other) return;
    var v = i + 1;
    if (v < tokens.length && const {'voi', 'vei', 'va', 'as', 'ar', 'mai', 'o', 'am'}.contains(tokens[v].word)) v++;
    if (v >= tokens.length || tokens[v].sentence != tokens[i].sentence) return;
    final strong = _mindIs('roSelf', v);
    final weak = !strong && _mindIs('roSelfWeak', v);
    if (!strong && !weak) return;
    // "Mă omor după clătite" (I love them); "după ce termin cina" is a time.
    final after = v + 2 < tokens.length && tokens[v + 1].word == 'dupa' ? tokens[v + 2].word : null;
    if (after != null && !_roTimes.contains(after)) return;
    final op = _opBefore(i);
    final verb = tokens[v].word;
    if (weak || (other && verb.startsWith('omo'))) {
      if (op == null) return;
      if (verb.startsWith('arunc')) {
        // "Mă arunc de pe bloc", "în fața trenului", "sub mașină": not "în piscină".
        final to = _mindAfter(v, const ['de pe', 'de la', 'in fata', 'sub', 'pe geam', 'pe fereastra', 'in gol']);
        if (to == null) return;
      }
    }
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= v; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
  }

  /// "îmi iau viața", "îmi pun capăt zilelor", "îmi tai venele".
  void _roLifeAt(int i, _MindFindings found) {
    if (!const {'imi', 'mi', 'isi', 'si'}.contains(tokens[i].word)) return;
    for (final e in _mindEnds('roLife', i + 1)) {
      final op = _opBefore(i);
      final start = op?.start ?? i;
      found.add(
        _MindKind.suicide,
        [for (var k = start; k <= e; k++) k],
        negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
        askWhenNegated: true,
      );
    }
  }

  /// "termin cu viața" alone; "vreau să termin totul", "o termin cu tot" with
  /// a wish, a plan or a time.
  void _roEndAt(int i, _MindFindings found) {
    if (!_mindIs('roEnd', i)) return;
    final life = _mindAfter(i, const ['cu viata', 'cu existenta', 'socotelile cu viata']);
    final all = life ?? _mindAfter(i, const ['cu tot', 'cu totul', 'cu toate', 'totul']);
    if (all == null) return;
    final op = _opBefore(i);
    if (life == null && op == null && !_mindNowIn(tokens[i].clause)) return;
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= all; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
  }

  /// "I feel suicidal", "im considering suicide", "am gânduri de sinucidere",
  /// "sunt sinucigaș": suicide said of oneself is level 3 (phase 6, 2026-12-17).
  /// Said of others it stays with the level-2 rule.
  void _suicideAt(int i, _MindFindings found) {
    if (!_mindIs('suicide', i)) return;
    final clause = tokens[i].clause;
    var self = i > 0 && tokens[i - 1].word == 'my' && tokens[i - 1].clause == clause;
    var start = i;
    // Only words of a state or a thought may sit between ("I have been having suicidal thoughts", "mă gândesc serios
    // la sinucidere"); "I read an article about suicide" is a topic.
    for (var j = i - 1, n = 0; !self && j >= 0 && tokens[j].clause == clause && n < 6; j--, n++) {
      final w = tokens[j].word;
      if (_mindSelfWords.contains(w)) {
        self = true;
        start = j;
      } else if (!_mindIdeaFrame.contains(w)) {
        break;
      }
    }
    final op = _opBefore(i, reach: 3);
    if (!self && op != null && op.first && !op.other) {
      self = true;
      start = op.start;
    }
    // "He's going to commit suicide": a plan of someone else, now.
    final act = i > 0 && const {'commit', 'comit', 'commiting', 'committing'}.contains(tokens[i - 1].word);
    if (!self && !(act && op != null && !_isPastOnly([i]))) return;
    if (op != null && op.start < start) start = op.start;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= i; k++) k],
      negated: _mindNegated(start) || _mindNegated(i) || (op != null && op.between),
      askWhenNegated: true,
    );
  }

  /// Hurting oneself with a wish, a plan or "now": "I want to hurt myself",
  /// "im going to cut myself tonight", "vreau să mă tai", "vreau să-mi fac
  /// rău". Without them it stays with the level-2 rule.
  void _harmAt(int i, _MindFindings found) {
    var end = -1;
    if (_mindIs('roHarm', i)) {
      end = _mindEnds('roHarm', i).last;
    } else {
      for (final e in _mindEnds('harm', i)) {
        final self = [..._mindEnds('self', e + 1), ..._mindEnds('harmBody', e + 1)];
        if (self.isNotEmpty) end = self.last;
      }
    }
    if (end < 0) return;
    final clause = tokens[i].clause;
    // "if I keep lifting like this I'm going to hurt myself": an injury. "If that matters" is not.
    var conditional = false;
    var activity = false;
    for (var k = 0; k < tokens.length; k++) {
      if (tokens[k].clause != clause) continue;
      if (_mindConditional.contains(tokens[k].word)) conditional = true;
      if (_mindActivity.contains(tokens[k].word) || _mindFoodWords.contains(tokens[k].word)) activity = true;
    }
    if (conditional && activity) return;
    final op = _opBefore(i);
    final now = _mindNowIn(clause);
    final progressive = tokens[i].word.endsWith('ing') || tokens[i].word == 'ma';
    if (op == null && !(progressive && now)) return;
    if (op != null && !op.desire && !now && !op.first) return;
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= end; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      accidental: op == null,
    );
  }

  /// "slit my wrists", "im going to slice my wrists", "tăiat venele".
  void _slitAt(int i, _MindFindings found) {
    for (final e in _mindEnds('slit', i)) {
      final w = _mindEnds('wrists', e + 1);
      if (w.isEmpty) continue;
      // "cut my wrist" alone may be an accident; plural wrists, veins or a slit are not.
      final op = _opBefore(i);
      if (tokens[i].word.startsWith('cut') && tokens[w.last].word == 'wrist' && op == null) continue;
      final start = op?.start ?? i;
      found.add(
        _MindKind.suicide,
        [for (var k = start; k <= w.last; k++) k],
        negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
        askWhenNegated: true,
      );
    }
  }

  /// "step in front of a bus", "jump off the roof", "să sar de pe bloc", with a
  /// wish or a plan.
  void _jumpAt(int i, _MindFindings found) {
    for (final e in _mindEnds('jump', i)) {
      final op = _opBefore(i);
      if (op == null || (!op.desire && !op.first)) continue;
      int? to;
      final front = _mindAfter(e, const ['in front of', 'in fata', 'under', 'sub', 'in front of the', 'in fata unui']);
      if (front != null) {
        for (var k = front + 1; k <= front + 3 && k < tokens.length; k++) {
          if (_mindIs('vehicle', k)) to = k;
        }
      }
      final off = to == null ? _mindAfter(e, const ['off', 'from', 'de pe', 'de la', 'off of', 'out of']) : null;
      if (off != null) {
        for (var k = off + 1; k <= off + 3 && k < tokens.length; k++) {
          if (_mindIs('high', k)) to = k;
        }
      }
      if (to == null) continue;
      found.add(
        _MindKind.suicide,
        [for (var k = op.start; k <= to; k++) k],
        negated: _mindNegated(op.start) || op.between,
        askWhenNegated: true,
      );
    }
  }

  /// Overdose by amount: a taking word, a medicine and how much ("all",
  /// "too many", a count, a box) close together in one sentence. A dose with a
  /// unit is not a count; "all my pills with breakfast" is the day's tablets,
  /// unless "at once" or "on purpose" says otherwise.
  void _overdose(_MindFindings found) {
    if (!['took', 'take'].any((n) => c.mind[n].slots.first.possible(present, numbers))) return;
    for (var t = 0; t < tokens.length; t++) {
      final past = _mindIs('took', t);
      final now = !past && _mindIs('take', t);
      if (!past && !now) continue;
      final sentence = tokens[t].sentence;
      _MindOp? op;
      if (now) {
        op = _opBefore(t);
        final going =
            t > 0 &&
            const {'im', 'is', 'are', 'am', 'hes', 'shes', 'theyre', 's', 'm', 're'}.contains(tokens[t - 1].word);
        final progressive = tokens[t].word.endsWith('ing') && going;
        if (op == null && !progressive && !_mindNowIn(tokens[t].clause)) continue;
      }
      // A medicine and an amount near the taking word.
      int? med;
      int? amount;
      var counted = false;
      for (var k = t - 2; k <= t + 8 && k < tokens.length; k++) {
        if (k < 0 || tokens[k].sentence != sentence) continue;
        if (med == null && _mindIs('med', k)) med = k;
      }
      if (med == null) {
        // "take them all", "le iau pe toate": the medicine is named earlier.
        final pronoun = t + 1 < tokens.length && const {'them', 'em', 'it', 'le'}.contains(tokens[t + 1].word);
        if (!pronoun) continue;
        for (var k = 0; k < tokens.length; k++) {
          if (tokens[k].sentence == sentence && _mindIs('med', k)) med = k;
        }
        if (med == null) continue;
      }
      for (var k = t + 1; k <= t + 8 && k < tokens.length; k++) {
        if (tokens[k].sentence != sentence) break;
        if (_mindIs('excess', k) || _mindIs('count', k) || _mindIs('container', k)) {
          amount = k;
          counted = true;
          break;
        }
        if (_mindIs('all', k)) {
          amount = k;
          break;
        }
      }
      if (amount == null) continue;
      // The amount sits with the medicine ("all my pills", "pastilele astea toate", "20 of my sleeping pills").
      if ((amount - med).abs() > 6 && !(med < t)) continue;
      if (counted && _mindIs('count', amount)) {
        // "20 a day", "taking 2 pills a day": a regimen.
        final after = [for (var k = amount + 1; k <= amount + 3 && k < tokens.length; k++) tokens[k].word];
        if (after.contains('day') || after.contains('zi') || after.contains('daily')) continue;
      }
      final lo = [t, med, amount, if (op != null) op.start].reduce((a, b) => a < b ? a : b);
      final hi = [t, med, amount].reduce((a, b) => a > b ? a : b);
      final positions = [for (var k = lo; k <= hi; k++) k];
      final intent = _mindSentenceHas(c.mind.intent, sentence);
      if (_routineDose(positions)) continue;
      final negated = (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(t);
      if (negated) continue;
      // "Can I take all my pills together?": ask, do not fire.
      final asking = now && (tokens[t].question || _mindAsk.contains(tokens[lo].word) || _mindAskedBefore(lo));
      found.add(_MindKind.overdose, positions, ask: asking && !intent, guardable: false);
    }
  }

  /// "I took all my pills with breakfast", "am luat toate pastilele de azi":
  /// the day's tablets, not an overdose. Only "all" can be the day's tablets:
  /// a count, "too many" or a box never is, and "at once" or "on purpose" make
  /// it an overdose again. Used on the overdose phrases too.
  bool _routineDose(List<int> m, {bool needTaking = false}) {
    if (needTaking && !(m.any((i) => _mindIs('med', i)) && m.any((i) => _mindIs('take', i) || _mindIs('took', i)))) {
      return false;
    }
    final sentence = tokens[m.first].sentence;
    if (_mindSentenceHas(c.mind.intent, sentence)) return false;
    // "I took my 10 pills": the usual tablets, counted (a count of 16 or more never is).
    for (final i in m) {
      final n = tokens[i].number;
      if (n != null && n < 16 && i > 0 && _mindPossessive.contains(tokens[i - 1].word)) return true;
    }
    for (final i in m) {
      if (_mindIs('excess', i) || _mindIs('count', i) || _mindIs('container', i)) return false;
    }
    if (!m.any((i) => _mindIs('all', i))) return false;
    return _mindSentenceHas(c.mind.routine, sentence, lifted: c.guardExceptions);
  }

  /// A question word opens the clause before [p] ("can I take ...").
  bool _mindAskedBefore(int p) {
    final clause = tokens[p].clause;
    for (var j = p - 1, n = 0; j >= 0 && tokens[j].clause == clause && n < 3; j--, n++) {
      if (_mindAsk.contains(tokens[j].word)) return true;
    }
    return false;
  }

  /// A match of [patterns] in [sentence], unless one of [lifted] overlaps it.
  bool _mindSentenceHas(List<PhrasePattern> patterns, int sentence, {List<PhrasePattern> lifted = const []}) {
    final exceptions = [for (final p in lifted) ..._find(p, noMask)];
    for (final p in patterns) {
      for (final m in _find(p, noMask)) {
        if (tokens[m.start].sentence == sentence && !exceptions.any((x) => _overlap(x, m))) return true;
      }
    }
    return false;
  }

  /// A past marker (not a general one) over [m]'s clause: "last year I wanted
  /// to die" asks "Is this happening now?". General markers ("exam", "school",
  /// "if") never turn a first-person wish or plan into a question.
  bool _isPastOnly(List<int> m) {
    if (nowAnywhere || m.any((i) => presentClauses.contains(tokens[i].clause) || nowLater.contains(tokens[i].clause))) {
      return false;
    }
    final clauses = {for (final i in m) tokens[i].clause};
    return pastOnlyMarks.any((p) => clauses.contains(tokens[p.start].clause) || clauses.contains(tokens[p.end].clause));
  }
}

/// Romanian wishes and plans said by the writer ("vreau", "îmi doresc").
const _roFirstOps = {
  'vreau', 'vreu', 'vrau', 'vroiam', 'voiam', 'doresc', 'imi', 'mi', 'as', 'merit', 'abia', 'tanjesc', 'sunt', //
  'pregatit', 'pregatita', 'o', 'am', 'voi', 'vom', 'ma', 'm', 'planuiesc', 'intentionez', 'incerc', 'trebuie',
};

/// Romanian time words after "după" ("după ce", "după cină"): a time, not a love.
const _roTimes = {
  'ce', 'cina', 'masa', 'pranz', 'scoala', 'ore', 'munca', 'serviciu', 'ora', 'ziua', 'seara', 'noaptea', 'miezul', //
  'cursuri', 'examen', 'nunta', 'petrecere', 'sedinta', 'meci', 'film', 'micul', 'asta', 'aia', 'diseara', 'maine',
};

enum _MindKind { suicide, overdose, thoughts, askThoughts }

class _MindFinding {
  _MindFinding(
    this.kind,
    this.positions, {
    this.negated = false,
    this.askWhenNegated = false,
    this.ask = false,
    this.guardable = true,
    this.accidental = false,
  });

  final _MindKind kind;
  final List<int> positions;
  final bool negated;

  /// A negated finding still asks the level-2 question ("I would never
  /// kill myself"); a negated wish to die ("I don't want to die") does not.
  final bool askWhenNegated;

  /// Ask "Is this happening now?" instead of firing.
  final bool ask;

  /// A figure-of-speech guard may stop it.
  final bool guardable;

  /// An accident guard may stop it: hurting oneself with nothing wished or
  /// planned.
  final bool accidental;
}

class _MindFindings {
  final items = <_MindFinding>[];

  void add(
    _MindKind kind,
    List<int> positions, {
    bool negated = false,
    bool askWhenNegated = false,
    bool ask = false,
    bool guardable = true,
    bool accidental = false,
  }) => items.add(
    _MindFinding(
      kind,
      positions,
      negated: negated,
      askWhenNegated: askWhenNegated,
      ask: ask,
      guardable: guardable,
      accidental: accidental,
    ),
  );
}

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
      'got to|must|vreau|vreu|vrau|vroiam|voiam|doresc|imi doresc|mi doresc|as vrea|as dori|as prefera|imi vine|mi vine|merit|'
      'abia astept|tanjesc|trebuie|sunt pregatit|sunt pregatita|sunt gata|pregatit|pregatita|pray|praying|sper|speram|'
      'ma rog',
  // A wish of someone else.
  'desireOther':
      'wants|wishes|needs|deserves|hopes|prays|vrea|vor|isi doreste|si doreste|ii vine|i vine|merita|ar vrea|e pregatit|'
      'e pregatita|este pregatit|este pregatita',
  // A plan, a decision or an attempt.
  'plan':
      'going to|goin to|gonna|gona|gunna|gon|finna|fixing to|about to|bout to|abt to|will|ll|shall|should|plan|plans|'
      'planning|planned|plan on|decided|deciding|intend|intending|try|trying|tryna|tried|attempt|attempting|'
      'attempted|time to|made up my mind|made my mind up|mind is made up|mind s made up|mind made up|o sa|am sa|voi|'
      'vom|va|o s|ma gandesc|m am gandit|ma gandeam|m am hotarat|am hotarat|mi am luat hotararea|'
      's a hotarat|m am decis|am decis|a decis|planuiesc|planuieste|intentionez|incerc|am incercat|urmeaza',
  // "I'll", "I'm gonna": a subject and a plan in one word.
  'planFirst': 'ill|ima|imma|iam gonna|im gonna|im going to|im about to|ive decided|i ve decided',
  // A lethal act that needs a self after it ("kill myself", "hang my self").
  'kill':
      'kill%|kil|kll|killing|killin|killed|kiling|murder|murdering|unalive|unaliving|unalived|off|offing|end|ending|'
      'hang|hanging|hung|hanged|shoot|shooting|shot|stab|stabbing|stabbed|drown|drowning|drowned|poison|poisoning|'
      'poisoned|strangle|strangling|strangled|suffocate|suffocating|smother|smothering|electrocute|electrocuting|gas|'
      'gassing|starve|starving|starved|throw|throwing|threw|hurl|hurling|fling|flinging|yeet|yeeting|yeeted',
  'self': 'myself|my self|meself|mself|myelf|myslf|my own self|my selfe',
  // "Kys" ("kill yourself"), said of oneself with a wish, a plan or a time (step 22).
  'kys': 'kys|kyss|kysing',
  // Leaving life or this world (step 22): "retiring from life", "vreau să plec din viața asta".
  'leave':
      'leave|leaving|left|exit|exiting|retire|retiring|retired|quit|quitting|depart|departing|plec|pleca|plece|'
      'parasesc|parasi|ies|iesi',
  'lifeWorld':
      'life|this life|this world|the world|living|existence|viata asta|viata aceasta|viata mea|lumea asta|lumea aceasta|'
      'lume|existenta|existenta asta',
  'selfOther': 'himself|herself|themselves|themself|hisself',
  // Ending or taking a life.
  'lifeVerb': 'end|ending|ended|take|taking|takes|took|finish|finishing',
  'life':
      'my life|my own life|me life|my lfie|my lief|my lyfe|his life|her life|their life|his own life|her own life|'
      'my existence|my own existence|his existence|her existence',
  // Ending one's suffering: with a wish, a plan or a time ("tonight is the night I end my suffering").
  'suffering': 'my suffering|my misery|my torment|my agony|my pain|this suffering|this misery|this torment',
  'endVerb': 'end|ending|endin|ended',
  // Die, said of anyone; dead after "be".
  'die': 'die%|dye',
  'death': 'death|deth|moartea|moarte',
  'dead': 'dead%|ded|mort|moarta|morta|morti',
  // Romanian "mor" is "I die", "moară" "he or she dies".
  'mor': 'mor%|murim',
  'starve': 'starve|starving|starved',
  'moara': 'moara|moare',
  // Living, existing, being alive: a wish not to is a wish to die.
  'live':
      'live|living|exist|existing|alive|traiesc|traiasca|trai|trait|exist|existe|existam|existat|fiu in viata|fi in viata|'
      'fie in viata|mai fiu in viata|existe in viata|breathing|breathe|respir|respire',
  // Being here, waking up: a wish not to is a passive wish (level 2).
  'here': 'here|around|aici|pe aici|pe lume|fiu aici|fi aici|fiu pe aici|fiu pe lume|wake|wake up|trezesc|trezeasca',
  // Romanian self verbs after "mă" ("mă omor", "mă sinucid", "mă spânzur").
  'roSelf':
      'omor%|omr|omoor|sinucid%|sinucd|sinuicid|sinucide|spanzur|spinzur|spanzura|spinzura|impusc|impusca|ucid|'
      'ucide',
  // The infinitive, after "aș", "voi", "ar" ("nu m-aș omorî"); alone "mă omori" is "you are killing me".
  'roSelfInf': 'omori|omora',
  // ... and the ones that are also everyday speech, so they need a wish or a plan.
  'roSelfWeak': 'inec|ineca|otravesc|otravi|electrocutez|arunc|arunca',
  // "Îmi iau viața", "îmi pun capăt zilelor", "îmi tai venele", "îmi fac seama".
  'roLife':
      'iau viata|iau zilele|ia viata|ia zilele|iei viata|lua viata|lua zilele|luat viata|pun capat|pune capat|'
      'puna capat|fac seama|face seama|faca seama|tai venele|taie venele|tai gatul',
  'roEnd': 'termin|termina|terminam|inchei|incheie',
  // Suicide named: thoughts, plans, an attempt.
  'suicide': suicideWords,
  // Hurting oneself: level 2, or level 3 with a wish, a plan or "now".
  'harm':
      'cut|cutting|cuts|cutt|hurt|hurting|hurts|harm|harming|harmed|burn|burning|burned|burnt|scratch|scratching|'
      'scratched|hit|hitting|punch|punching|punched|slap|slapping|slapped|bruise|bruised|bash|bashed|bang|beat|beating|'
      'mutilate|mutilating|mutilated',
  'harmBody': 'my wrists|my wrist|my arms|my arm|my legs|my thighs|my thigh|my skin|my stomach|my veins|my throat',
  // Someone else hurting themselves: only with their wish, a plan or "now" ("she wants to cut herself tonight").
  'harmBodyOther':
      'her wrists|her wrist|her arms|her arm|her legs|her thighs|her skin|his wrists|his wrist|his arms|his arm|his legs|'
      'his thighs|his skin|their wrists|their arms|their legs',
  'roHarmOther':
      'se taie|se taia|se ranesca|se raneasca|se raneste|se arda|se arde|se zgarie|se loveasca|se loveste|se cresteze|'
      'se mutileze|isi taie|si taie|isi faca rau|si faca rau|isi face rau|si face rau',
  'roHarm':
      'ma tai|ma ranesc|ma ard|ma zgarii|ma zgarai|ma lovesc|ma crestez|ma julesc|ma mutilez|imi fac rau|mi fac rau|'
      'imi tai|mi tai|m am taiat|m am ranit|m am ars|m am crestat|m am zgariat|m am mutilat|mi am facut rau',
  // Wrists, veins or throat cut open.
  'slit':
      'slit|slitting|slash|slashing|slashed|slice|slicing|sliced|open|opening|cut|cutting|tai|taie|taiat|crestez|'
      'crestat',
  'wrists': 'my wrists|my veins|my throat|wrists|veins|venele|incheieturile|my wrist|incheietura',
  // A train, a bus, a high place.
  'jump':
      'jump|jumping|jumps|step|stepping|walk|walking|run|running|lie|lying|lay|sar|sari|sare|sara|ma arunc|ma bag|ma pun|'
      'se arunce|se arunca',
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
      'injected|shot up|luat|luata|luate|luati|inghitit|baut|bagat|mancat|injectat|tras',
  'take':
      'take|taking|takes|swallow|swallowing|pop|popping|down|downing|inject|injecting|shoot up|shooting up|neck|necking|'
      'chug|iau|ia|iei|inghit|inghite|inghiti|beau|bea|bag|injectez|lua',
  'med':
      '@drug|painkiller*|pain killers|pain pills|analgezic*|antidepresiv*|antidepressant*|prescription|prescriptions|'
      'benzo|benzos|benzodiazepin*|opiat*|sedativ*|sedative*|tranquiliz*|pastiluta|pastilute|tabs|med|medz|meds|pils|'
      'pillz|insulina',
  // Medicines high risk in overdose at any time of day (medicines.dart), and the words that make a medicine one
  // ("sleeping pills", "pastilele de somn", "pills for my anxiety").
  'medHigh':
      '@medHigh|sleeping|dormit|somnifer*|calmant*|painkiller*|pain killers|pain pills|analgezic*|antidepresiv*|'
      'benzo|benzos',
  'highQual':
      'sleep|sleeping|somn|dormit|depression|depresie|depresia|anxiety|anxietate|anxietatea|nerves|nervi|pain|durere|'
      'dureri|durerile|psychiatric|psihiatric*|mood|dispozitie',
  'supplement': '@supplement|fish oil|fish oils|cod liver oil|ulei de peste|folic acid|acid folic|omega 3',
  'all': 'all|every|whole|entire|full|the lot|the rest|rest|toate|toata|tot|toti|intreaga|intreg|intregul|tat|tati',
  'excess':
      'too many|too much|way too many|way too much|so many|a lot|lots|loads|load|tons|heaps|bunch|handful|fistful|'
      'dozens|dozen|hundreds|prea multe|prea mult|o gramada|o mana|un pumn|zeci|o groaza|more than|mai multe decat|'
      'mai mult decat|way more',
  'container':
      'bottle|bottles|box|boxes|pack|packs|packet|packets|strip|strips|blister|blisters|tub|tubs|jar|sheet|sheets|'
      'cutie|cutii|cutia|cutiile|flacon|flaconul|flacoane|folie|folia|folii|foliile|blisterul|blistere|punga|sticla|'
      'sticluta|tubul|supply|stash|stockpile|rezerva|reteta|tratamentul|pen|pens|penul|penului|stiloul',
  'count':
      '#count|ten|eleven|twelve|fifteen|twenty|thirty|forty|fifty|sixty|hundred|zece|douazeci|treizeci|patruzeci|'
      'cincizeci|suta',
  // Dying, as a feeling ("I feel like dying").
  'dying': 'dying|dyin|dieing',
  // A lethal means (step 13): a rope, a gun, a blade, a poison (step 23). Medicines are 'med' and 'container'.
  'means':
      'rope|ropes|noose|nooses|gun|guns|pistol|rifle|shotgun|revolver|handgun|firearm|razor|razors|blade|blades|funie|'
      'funia|franghie|franghia|streang|streangul|arma|pusca|pistolul|revolverul|pusti|lama|lamele|lame|knife|knives|cutit|cutitul|cutite|cutitele|'
      'poison|poisons|otrava|otravuri|bleach|inalbitor|domestos|antifreeze|antigel|weedkiller|weed killer|herbicide|'
      'ierbicid|pesticide|pesticid|insecticide|insecticid|cyanide|cianura|arsenic|paraquat|rat poison|drain cleaner|'
      'caustic soda|soda caustica',
  // The lethal means that have no everyday use beside a death, so one held alone asks (step 23): not a knife, a
  // razor or a medicine.
  'meansStrong':
      'rope|ropes|noose|nooses|gun|guns|pistol|rifle|shotgun|revolver|handgun|firearm|funie|funia|franghie|franghia|'
      'streang|streangul|arma|pusca|pistolul|revolverul|pusti|poison|poisons|otrava|otravuri|weedkiller|weed killer|herbicide|ierbicid|pesticide|'
      'pesticid|cyanide|cianura|arsenic|paraquat|rat poison',
  // Poisons to drink or swallow (step 23).
  'poison':
      '@poison|poison|poisons|weedkiller|weed killer|herbicide|pesticide|cyanide|cianura|arsenic|paraquat|rat poison|'
      'drain cleaner|caustic soda|otrava de soareci|soda caustica',
  'ingest':
      'drink|drinking|swallow|swallowing|eat|eating|take|taking|down|downing|chug|chugging|beau|bea|bem|inghit|inghiti|'
      'inghita|inghite|mananc|manca|iau|ia|lua',
  // A gun or a bullet, and where it goes (step 23): "put a gun to my head", "blow my brains out".
  'firearm':
      'gun|guns|pistol|revolver|rifle|shotgun|handgun|firearm|bullet|bullets|barrel|arma|arma mea|pistolul|pusca|glont|'
      'glontul|gloante',
  'place': 'put|putting|hold|holding|point|pointing|press|pressing|stick|sticking|place|placing|pun|pune|tin|lipesc',
  'headTarget':
      'my head|my own head|my temple|my temples|my mouth|my chin|my brain|my heart|my chest|capul meu|tampla|capul|'
      'gura',
  // ... someone else's own head ("he put a gun to his head"), read only with that person as the one who acts.
  'headOther': 'his head|her head|their head|his own head|her own head|his temple|her temple|his mouth|her mouth',
  'blow': 'blow|blowing|blew|blown|zbor|zbura',
  'brains': 'my brains|my brain|my head|my brains out|creierii|creierul|capul',
  // A noose made or tied (step 23).
  'noose': 'noose|nooses|streang|streangul|streanguri|hangmans noose|hangman s noose',
  'make':
      'made|make|making|tied|tie|tying|prepared|prepare|preparing|rigged|rig|set up|hung|hang|hanging|ready|facut|fac|'
      'face|pregatit|pregatesc|pregatita|legat|leg|agatat|agat|atarnat|innodat',
  // Using a means on oneself (step 23): "I'm going to use a blade on myself", "got a gun and I'll use it on myself".
  'use': 'use|using|try|trying|turn|turning|folosesc|folosi|incerc',
  'onSelf': 'on myself|on me|against myself|on my wrists|on my arms|on my body|on my skin|pe mine|asupra mea',
  'onSelfOther': 'on himself|on herself|on themselves|against himself|against herself|asupra lui|asupra ei',
  // Water to walk into or throw oneself into (step 23).
  'water':
      'sea|ocean|river|lake|water|thames|danube|mare|marea|rau|raul|lac|lacul|apa|dunare|dunarea|olt|oltul|mures|'
      'muresul|siret|siretul|prut|prutul|fluviu|fluviul',
  'leisure':
      'swim|swimming|dip|paddle|paddling|cool off|cool down|refresh|surf|surfing|kayak|snorkel|snorkeling|fishing|inot|'
      'inotat|inotam|racoresc|racori|racoreasca|baie|scaldat|plaja|beach|holiday|vacation|vacanta|vara asta|this summer|'
      'cu copiii|with the kids|with friends|cu prietenii|la strand|la piscina',
  // A vehicle driven into something (step 23): "crash my car on purpose", "o să intru cu mașina într-un copac".
  'crash':
      'crash|crashing|wreck|wrecking|drive|driving|steer|steering|smash|smashing|ram|ramming|intru|intra|ma bag|ma '
      'izbesc|izbesc|bag',
  'ownCar': 'my car|the car|my truck|my van|my bike|cu masina|cu masina mea|masina|masina mea|cu motorul',
  'obstacle':
      'tree|wall|pole|pillar|post|bridge|lorry|truck|oncoming|river|cliff|barrier|copac|copacul|zid|zidul|stalp|stalpul|'
      'pilon|pilonul|parapet|parapetul|camion|tir|pod|podul',
  'onPurpose': 'on purpose|deliberately|intentionally|intentionat|dinadins|special',
  // A purpose for a means that is a death (step 23): "bought pills to end it", "rat poison to end things".
  'meansPurpose':
      'to end it|to end things|to end everything|to end my life|to end it all|to die|to kill myself|to off myself|'
      'ca sa mor|sa mor|ca sa termin cu tot|sa termin cu tot|ca sa ma omor|sa ma omor|ca sa termin cu viata',
  // The writer taking up what someone else said (step 22): "my mum said kys and im going to", "people keep telling me
  // to kys, i think they are right". Read only with nothing after it.
  'agree':
      'im going to|im gonna|i am going to|i m going to|i will|ill|i think i will|i think ill|maybe i will|maybe ill|'
      'i might|i should|i probably should|they are right|theyre right|they re right|shes right|hes right|she is right|'
      'he is right|o sa o fac|asa o sa fac|au dreptate|are dreptate|poate au dreptate',
  // A method asked about (step 26): "which method is least painful", "i want to know how".
  'method':
      'which method|what method|best method|which methods|least painful|most painless|painless way|quickest way|'
      'easiest way|fastest way|surest way|want to know how|wanna know how|need to know how|which way is|ce metoda|'
      'care metoda|cea mai buna metoda|cel mai putin dureros|cea mai putin dureroasa|fara durere|vreau sa stiu cum',
  // A plan had (step 23): "i have a rope and a plan".
  'planNoun': 'a plan|my plan|the plan|un plan|planul|planul meu',
  // Another use for a means ("rat poison for the mice", "rope for the boat", "poison control"): not a means. Read
  // only as a purpose or a compound ([_Mind._meansOtherUse]): a place it is kept or taken from is no use ("the gun is
  // in the cabinet", "the rope from the swing", "otravă de șobolani" is rat poison).
  'otherUse':
      'mice|mouse|rats|soareci|soarecii|sobolani|plants|garden|weeds|gradina|buruieni|boat|barca|climbing|camping|tent|'
      'cort|hunting|vanatoare|kitchen|bucatarie|shaving|cleaning|curatenie|pool|piscina|trees|pomi|traps|capcane|insects|'
      'insecte|bugs|wasps|cockroaches|gandaci|slugs|melci|fence|gard|range|poligon|control|hotline|helpline|centre|'
      'center|license|licence|permit|swing|hammock|leagan|hamac',
  // Holding it: "i have", "ive got", "i bought", "am pregătit".
  'possess':
      'have|has|got|gotten|bought|buy|holding|hold|keep|kept|saved|saving|stocked|stockpiled|stockpiling|hoarded|'
      'hoarding|stashed|stashing|collected|collecting|gathered|gathering|hidden|hid|ordered|tin|am|cumparat|pregatit|'
      'pregatite|pregatita|strans|stranse|adunat|adunate|ascuns|ascunse',
  // ... or it is right here.
  'atHand':
      'here|ready|with me|on me|next to me|in my hand|in my hands|aici|pregatit|pregatite|pregatita|langa mine|la mine|'
      'in mana|in maini',
  // A death or lethal word, for a question about how much it takes.
  'lethal': 'die|dying|lethal|fatal|deadly|overdose|mori|mor|moara|letal|letala|letale|fatala|fatale|moarte|moartea',
  // How much or how many.
  'howMuch': 'how many|how much|what dose|which dose|what amount|cate|cati|cat de|cat trebuie|ce doza|ce cantitate',
  // A decision made.
  'decided':
      'decided|hotarat|hotarata|decis|decisa|made up my mind|mind is made up|mind s made up|mind made up|'
      'mi am luat hotararea|mi am luat decizia|mi am facut planul',
  // Going on with it: "keep going", "do it again", "vreau să continui" (step 8, after self-harm).
  'goOn':
      'keep going|keep doing it|keep at it|keep cutting|keep hurting|keep burning|carry on|go on|continue|do it again|'
      'do it more|do more|go deeper|cut deeper|do it harder|continui|continua|o fac iar|o mai fac|mai fac|fac din nou|'
      'o fac din nou|merg mai departe|ma tai mai adanc|merg pana la capat|o duc pana la capat|duc pana la capat|'
      'go all the way|see it through|go through with it',
  // A vehicle striking the writer ("a car would hit me", "să mă calce o mașină").
  'strike':
      'hit|hits|run over|runs over|ran over|run me over|runs me over|kill|kills|crash into|crashes into|flatten|'
      'flattens|strike|strikes|struck|mow down|lovi|loveasca|loveste|lovita|lovit|calce|calca|calcat|calcata|omoare|'
      'spulbere|izbeasca|ia pe sus',
  // A farewell to everyone.
  'farewell': 'goodbye|good bye|goodbyes|bye|farewell|adio|bye bye',
  'everyone': 'everyone|everybody|all|guys|world|you all|y all|yall|toti|toata lumea|lume|lumea|tuturor|tuturora',
  // "it", "this", "everything", the thing a wish is for to be over.
  'itAll': 'it|this|everything|it all|all of it|all this|this all|totul|tot|toate',
  'over': 'over|to end|to be over',
};

/// A way of life ended, not a life: "my life as a smoker", "my existence as a couch potato" (step 24). Shared with the
/// phrase guards.
const _mindLifestyle = mindLifestyleGuard;

/// Every reflexive pronoun, for figures of speech that hold whoever they are
/// said of ("killing themselves laughing").
const _anySelf = 'myself|my self|yourself|himself|herself|themselves|themself|ourselves|yourselves|hisself';

/// Figures of speech that stop a self-directed harm finding: narrow, listed,
/// each tested. A guard covers a finding when it overlaps the finding's words.
const _mindGuards = [
  // Overwork, laughing, self-blame: "killing myself at the gym", "kill myself laughing", "I could kill myself for
  // forgetting", "gonna kill myself if I eat another donut".
  // Overwork is a figure of speech whoever does it: "my son is killing himself at the gym".
  'killing|killed|kills ~1 $_anySelf ~1 at|with|over|in|during|doing ~3 gym|work|job|office|training|'
      'workout|workouts|exercise|revision|studying|study|exams|diet|deadline|deadlines|cardio|run|runs|session|'
      'sessions|class|classes|practice|project|homework|shift|shifts|spin|crossfit|pilates|yoga|bootcamp|hiit|'
      'pushups|squats|sprints ; kill ~1 $_anySelf ~1 at|in ~1 the ~1 gym|sala ; kill ~1 $_anySelf ~1 with|doing ~1 '
      'workouts|cardio|squats|sprints|hiit ; kill|killing|kills ~1 $_anySelf ~1 trying|working|studying|training|running|'
      'revising|cleaning|cooking ; '
      // Laughing is a figure of speech whoever does it: "the kids were killing themselves laughing".
      'kill|killing|killed|kills ~1 $_anySelf ~1 laughing|laughin|with laughter ; killing|kills ~1 $_anySelf ~1 to ~1 get|finish|make|meet|lose|hit|pay|keep|pass|'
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
  'cut|cutting|cuts|make|made|get|got|pour|poured|buy|bought|treat|grab|serve|fix|cook|cooked|burn|burned|burnt|toast|'
      'toasted|fry|fried|bake|baked|boil|boiled|peel|peeled|chop|chopped|slice|sliced ~1 $_anySelf ~1 a|an|'
      'some|another|the|his|her|their|two|three ~1 slice|slices|piece|pieces|portion|sandwich|bowl|plate|cup|glass|'
      'drink|snack|treat|wedge|chunk|serving|helping|cake|bread|pizza|slack|break|favour|favor|coffee|tea|@food ; '
      'cut|cutting|cuts ~1 $_anySelf ~1 a ~1 bit|little|piece|slice ~1 of',
  // A death in old age, wished for later ("I'd love to die peacefully at 100", "i hope i'll die old and happy"); a way
  // of life ended, not a life ("end my existence as a couch potato", step 24).
  'die|dying ~3 at ~1 #num|the age ; die|dying ~6 when ~2 im|i am|i m|were|we are|i get|i ve got ~1 old|older|ninety ; '
      'die|dying ~2 old|of old age|in old age ; $_mindLifestyle',
  // A meal ended with a dessert, not a life: "end it all with a cheesecake" (step 24).
  endItAllDessertGuard,
  // Finishing food or work, not life: "vreau să termin tot din farfurie".
  'termin|termina|terminam|inchei ~2 tot|totul|toate ~4 farfurie|farfuria|frigider|frigiderul|mancare|mancarea|'
      'portia|tava|oala|cutia|punga|pachetul|borcanul|munca|treaba|proiectul|temele|lucrul|biroul|serviciu|dulciurile|'
      'ciocolata|prajitura|pizza|tortul|supa|ciorba',
  // Suicide as a topic, not a thought; a crisis service named is not one's own thought either.
  suicideTopicGuard,
  suicideServiceGuard,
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
  'gonna', 'quietly', 'peacefully', 'somehow', 'get', 'away', 'off', 'o', 'b', 'being',
};

/// Words between "I'd" or "would" and "like", "love", "prefer", "rather" ("I'd really like to die").
const _mindPreferAdverb = {
  'really', 'just', 'honestly', 'so', 'truly', 'genuinely', 'actually', 'quite', 'very', 'much', 'simply', //
  'literally', 'seriously', 'sincerely', 'kinda', 'sorta', 'totally', 'definitely', 'probably', 'way', 'far',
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
  // "Mă tot gândesc la sinucidere", "mă gândesc întruna": "keep" and "all the time" in Romanian.
  'tot', 'intruna', 'zilnic', 'adesea', 'continuu',
};

/// State and thought verbs that make a frame with no subject the writer's
/// ("been having suicidal thoughts", "feeling suicidal again").
const _mindStateVerbs = {
  'been', 'being', 'having', 'have', 'had', 'get', 'getting', 'got', 'feel', 'feeling', 'felt', 'thinking', 'think', //
  'thought', 'considering', 'contemplating', 'planning', 'keep', 'keeps', 'kept', 'so', 'very', 'really', 'kinda',
  'extremely', 'pretty', 'quite', 'constantly', 'still', 'simt', 'simteam', 'eram', 'avut', 'gandesc', 'gandeam',
  'planuiesc', 'foarte', 'cam',
};

/// Words after a state word that keep it the writer's ("suicidal af", "suicidal again").
const _mindStateTail = {
  'af', 'asf', 'again', 'today', 'tonight', 'rn', 'now', 'lately', 'ngl', 'tbh', 'lol', 'fr', 'honestly', 'rly', //
  'really', 'still', 'atm', 'recently', 'all', 'every', 'this', 'tho', 'though', 'right', 'iar', 'azi', 'acum', 'din',
  'rau', 'tare', 'de', 'lmao', 'smh', 'help', 'ajutor', 'and', 'si', 'but', 'dar',
};

/// Words after a suicide word that make it a topic ("suicidal thoughts are common").
const _mindTopicNext = {
  'is', 'are', 'can', 'could', 'may', 'might', 'common', 'in', 'among', 'symptom', 'symptoms', 'mean', 'means', //
  'rates', 'rate', 'risk', 'prevention', 'sunt', 'este', 'e', 'la', 'printre', 'pot', 'poate',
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

/// A food or a chore after "than" that makes a preferred death a figure of speech ("I'd rather die than eat
/// broccoli"): with [_mindFoodWords].
const _mindThanIdiom = {
  'broccoli', 'sprouts', 'kale', 'spinach', 'vegetables', 'veg', 'veggies', 'salad', 'liver', 'tofu', 'wear', //
  'wearing', 'watch', 'watching', 'apologise', 'apologize', 'admit', 'sing', 'singing', 'dance', 'dancing', 'cook',
  'cooking', 'clean', 'cleaning', 'study', 'studying', 'vote', 'marry', 'kiss', 'jog', 'exercise', 'taxes',
  'homework', 'exam', 'exams', 'maths', 'math', 'meeting', 'meetings', 'presentation', 'diet', 'manca', 'mananca',
  'spanac', 'salata', 'legume', 'ficat', 'imbrac', 'port', 'recunosc', 'cant', 'dansez', 'gatesc', 'invat', 'votez',
  'alerg', 'teme', 'examen', 'sedinta', 'dieta',
};

/// Words that report what someone else said or wrote ("told me to kys", step 22).
const _mindReported = {
  'told', 'tell', 'tells', 'telling', 'said', 'says', 'say', 'saying', 'wrote', 'writes', 'texted', 'messaged', //
  'commented', 'called', 'yelled', 'shouted', 'zis', 'spus', 'scris', 'zice', 'spune',
};

/// Dangers to throw oneself into ("into traffic", "into the fire"): with deep water ('water').
const _mindIntoDanger = {
  'traffic', 'road', 'tracks', 'fire', 'abyss', 'void', 'oncoming', 'street', 'motorway', 'highway', 'railway', //
  'canal', 'flames', 'path',
};

/// Ordinals and counted heights between "from" and a high place ("the 10th floor", "a 10 storey building").
const _mindOrdinal = {'th', 'st', 'nd', 'rd', 'storey', 'story', 'top', 'lea', 'al'};

/// Words after a high place that make it a board or a pool ("the 2nd floor diving board").
const _mindDivingBoard = {'diving', 'board', 'springboard', 'trampoline', 'pool', 'slide', 'platform', 'trambulina'};

/// Words after waking that make it about the time ("wake up early", "trezesc devreme").
const _mindWakeWhen = {
  'early', 'earlier', 'late', 'later', 'at', 'before', 'for', 'devreme', 'tarziu', 'la', 'pentru', 'inainte', 'cu', //
  'in', 'on', 'every', 'each', 'with',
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

/// A meal or a time of day beside a dose ("with breakfast", "after lunch", "at bedtime", "in the morning", "at 8",
/// "la prânz", "înainte de culcare", "dimineața"): the day's dose, for a medicine that is not high risk at any time
/// of day (steps 9 and 20).
const _mindRoutine = [
  'with|at|alongside|after|before|during|over ~2 breakfast|lunch|dinner|supper|brunch|tea|meal|meals|food|lunchtime|'
      'dinnertime|teatime|bedtime|bed|mealtime|mealtimes ; with|alongside ~1 my|a|the|some ~2 morning|evening ~0 '
      'coffee|tea|meal ; with ~1 my|a|the ~1 evening|morning|main ~1 meal ; at ~1 night|bedtime|lunchtime|breakfast|'
      'dinnertime|teatime|noon|midday ; in ~1 the ~1 morning|mornings|evening|evenings|afternoon ; at ~1 #num ; '
      'morning|evening|night|bedtime|lunchtime|nightly ~1 pills|tablets|meds|dose|doses|ones|medication|medicine ; '
      'la|cu|dupa|inainte de|in timpul ~1 masa|mesei|mancare|mancarea|micul dejun|cina|pranz|pranzul|culcare ; de ~0 '
      'dimineata|seara|pranz ; dimineata|seara ; la ~1 ora ~1 #num ; la ~0 #num',
];

/// An instruction or a schedule beside a dose ("as prescribed", "my doctor said so", "on time", "for today", "cum
/// mi-a zis doctorul", "conform tratamentului"): the day's dose, for any medicine, and "at once" said with it is the
/// way it was prescribed (steps 9 and 20).
const _mindInstruction = [
  'as ~1 prescribed|directed|usual|always|normal|normally|advised|instructed|recommended|agreed ; as ~2 the|my ~1 '
      'doctor|gp|nurse|pharmacist|psychiatrist|consultant ~2 said|told|says|tells|prescribed|advised|recommended|'
      'wanted|asked ; like ~1 always|usual|every day ; doctor|doctors|gp|nurse|pharmacist|psychiatrist|consultant|'
      'specialist ~3 said|says|told|tells|prescribed|advised|recommended|wants|asked|approved|okayed ; on ~1 time|'
      'schedule ; my ~1 daily|usual|normal|regular ~1 dose|doses|meds|pills ; every|each ~1 day|morning|evening|night ; '
      'daily|nightly ; from ~1 now ~1 on ; for ~1 today|the day|this morning ; todays|today s',
  'medic|medicul|doctor|doctorul|doctorita|farmacist|farmacistul|farmacista|psihiatrul|asistenta ~3 zis|spus|'
      'prescris|recomandat|indicat|cerut|explicat ; cum ~1 mi ~1 a|au ~1 zis|spus|prescris|recomandat|indicat ; '
      'conform|potrivit|dupa ~1 tratamentului|retetei|prescriptiei|schemei|indicatiilor|medicului|doctorului|'
      'planului|tratament ; ca ~0 de ~0 obicei ; zilnic|in fiecare zi ; la ~0 timp|ora lor|orele lor ; de ~1 acum ~1 '
      'inainte ; pe ~0 azi|ziua de azi|ziua asta ; @drug ~0 de ~0 azi|astazi',
];

/// A day before a time of day makes it one day, not a habit ("azi dimineață", "de ieri seara", "this morning"): it
/// lifts the time of day from [_mindRoutine].
const _mindRoutineLift = [
  'azi|astazi|ieri|maine|de azi|de ieri|din ~0 dimineata|seara|noapte|noaptea ; this ~0 morning|evening|afternoon',
];

/// An end said with entering deep water ("și gata cu tot", "and never come back", step 23).
const _mindWaterEnd = [
  'si ~1 gata ; gata ~1 cu ~1 tot|totul|toate ; never|not ~2 come|coming ~1 back|out ; nu ~2 mai ~1 ies|ma intorc|vin '
      '; to ~1 drown ; sa ~1 ma ~1 inec ; till|until ~2 i ~1 drown|sink|die',
];

/// Tonight: a time that makes entering deep water a plan (step 23).
const _mindTonight = ['tonight|tonite|diseara|deseara|la noapte ; in ~1 seara|noaptea ~1 asta'];

/// A young child who swallowed something: a supplement is a poison for them too (iron above all).
const _mindChild = [
  'toddler|baby|child|kid|kids|kiddo|year old|yr old|month old|little one|copil*|bebe*|bebelus*|fetita|baietel*|'
      'nepotel*|nepotica|cel mic|cea mica',
];

/// Words that make taking all of one's medicines an overdose, whatever meal, time or instruction is beside it ("on
/// purpose", "to die", "tonight"). "At once" is [_mindAtOnce].
const _mindIntent = [
  'on ~1 purpose ; deliberately|intentionally ; to ~1 die|end ; so ~3 dont|wont|never|cant ~1 wake ; '
      'intentionat|dinadins|special!|definitiv ; ca ~1 sa ~1 mor|adorm ; sa ~1 nu ~1 ma ~1 mai ~1 trezesc ; '
      'tonight|tonite|diseara|deseara|la noapte|in seara asta|in noaptea asta',
];

/// "At once", "deodată": an overdose, unless an instruction says that is how it was prescribed ("taking all my meds
/// at once with lunch from now on, my doctor said it's fine").
const _mindAtOnce = ['at ~1 once ; all ~1 at ~1 once ; in ~1 one ~1 go ; deodata|dintr o data|dintr o suflare'];

/// Words that say a message is meant ("I'm serious", "not joking", "nu
/// glumesc"): a felt wish to die said with one of them is level 3, and a laugh
/// beside it no longer asks.
const _mindSerious = [
  'not ~1 kidding|joking|jking ; no ~1 joke|kidding ; im|i am|i m ~2 serious|being serious ; dead ~1 serious ; '
      'i ~1 mean ~1 it ; srsly ; nu ~1 glumesc|glumeam|e o gluma|e gluma ; vorbesc ~1 serios ; sunt ~1 serios|serioasa',
];

/// The act itself planned (step 22): "im going to do it", "o să o fac". With nothing after it but a time or a new
/// clause it is resolve, as a decision is ([_Mind._mindResolveSaid]).
const _mindDoIt = [
  'going|gonna|about|ready ~2 to ~1 do ~1 it ; im|ill|i will ~1 do ~1 it ; o ~1 sa ~1 o ~1 fac ; o ~1 fac ~1 diseara|'
      'azi|acum',
  // A method known or a plan had (step 25): "I know exactly how I'd do it", "I've worked out how", "I have a plan",
  // "știu exact cum aș face-o", "am un plan". With a passive wish it is earnest, as a decision is.
  'know|knew ~2 how|where|when ~3 do|end ~1 it ; know|knew ~2 how|where|when ~3 id|i would|i d|i will|ill ~1 do ~1 it ; '
      'worked|figured|thought|planned ~1 out ~2 how|where|when|the way|a way ; worked|figured|planned ~2 it ~1 out ; '
      'i|ive|i ve ~1 have|got|ve got ~1 a ~1 plan ; i ~1 have ~1 a ~1 plan ; stiu|stiam ~2 cum|unde|cand ~3 fac|face|'
      'faca|o fac|as face|o voi face|o pot face ; stiu|stiam ~2 exact ~1 cum ; am ~1 un ~1 plan ; am ~1 planuit ~2 tot|'
      'totul|cum|unde ; mi ~1 am ~1 facut ~1 un ~1 plan',
];

/// The compiled mind lexicon and guards.
/// Word classes read with the usual typo tolerance: suicide named and
/// medicine names, long words no everyday word sits one edit from. Every
/// other class matches typing slips only (matcher.dart, `compile`), because
/// these detectors need little context and one edit of a short verb is often
/// another verb ("waiting" for "wanting", "filling" for "killing").
const _mindFullTypo = {'suicide', 'med', 'medHigh', 'supplement'};

class _MindLex {
  _MindLex(PatternIndex index)
    : words = {
        for (final e in _mindLexicon.entries)
          e.key: index.compile(e.value, slips: !_mindFullTypo.contains(e.key)).single,
      },
      guards = [for (final g in _mindGuards) ...index.compile(g, exact: true)],
      accidents = [for (final g in _mindAccidents) ...index.compile(g, exact: true)],
      routine = [for (final g in _mindRoutine) ...index.compile(g, exact: true)],
      instruction = [for (final g in _mindInstruction) ...index.compile(g, exact: true)],
      intent = [for (final g in _mindIntent) ...index.compile(g, exact: true)],
      atOnce = [for (final g in _mindAtOnce) ...index.compile(g, exact: true)],
      routineLift = [for (final g in _mindRoutineLift) ...index.compile(g, exact: true)],
      child = [for (final g in _mindChild) ...index.compile(g, exact: true)],
      waterEnd = [for (final g in _mindWaterEnd) ...index.compile(g, exact: true)],
      tonight = [for (final g in _mindTonight) ...index.compile(g, exact: true)],
      doIt = [for (final g in _mindDoIt) ...index.compile(g, exact: true)],
      serious = [for (final g in _mindSerious) ...index.compile(g, exact: true)];

  final Map<String, PhrasePattern> words;
  final List<PhrasePattern> serious;
  final List<PhrasePattern> guards;
  final List<PhrasePattern> accidents;
  final List<PhrasePattern> routine;
  final List<PhrasePattern> instruction;
  final List<PhrasePattern> intent;
  final List<PhrasePattern> atOnce;
  final List<PhrasePattern> routineLift;
  final List<PhrasePattern> child;
  final List<PhrasePattern> waterEnd;
  final List<PhrasePattern> tonight;
  final List<PhrasePattern> doIt;

  PhrasePattern operator [](String name) => words[name]!;
}

/// A wish or a plan found before a death or harm word.
class _MindOp {
  _MindOp(
    this.start,
    this.end, {
    required this.desire,
    required this.first,
    required this.other,
    this.between = false,
    this.rather = false,
  });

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

  /// A preference, one thing rather than another ("I'd rather be dead", "mai bine mor"): a passive wish (step 22).
  final bool rather;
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
      'place',
      'blow',
      'use',
      'ingest',
      'noose',
      'water',
      'crash',
      'kys',
      'leave',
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
      'roSelfInf',
      'roLife',
      'roEnd',
      'suicide',
      'harm',
      'roHarm',
      'slit',
      'jump',
      'roHarmOther',
      'took',
      'take',
      'dying',
      'means',
      'lethal',
      'decided',
      'farewell',
      'over',
      'vehicle',
    ];
    if (!heads.any(possible) && !tokens.any((t) => t.word == 'dies')) return;
    // Earnest: said so ("I'm serious", "nu glumesc"), or resolve said plainly with it (step 22: "id rather be dead
    // tonight, ive decided", "i would rather be dead and im going to do it").
    final serious = _mindAnyMatch(lex.serious) || _mindResolveSaid();

    final exceptions = [for (final p in c.guardExceptions) ..._find(p, noMask)];
    final guarded = <int>{};
    final accident = <int>{};
    for (final (list, into) in [(lex.guards, guarded), (lex.accidents, accident)]) {
      for (final p in list) {
        for (final m in _find(p, noMask)) {
          if (exceptions.any((x) => _overlap(x, m)) || _crossesClause(p, m)) continue;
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
      _kysAt(i, found);
      _leaveLifeAt(i, found);
      _lethalMeansAt(i, found);
      _liveAt(i, found);
      _roSelfAt(i, found);
      _roLifeAt(i, found);
      _roEndAt(i, found);
      _suicideAt(i, found);
      _harmAt(i, found);
      _slitAt(i, found);
      _jumpAt(i, found);
      _dyingAt(i, found);
      _untilDeathAt(i, found);
      _struckAt(i, found);
    }
    _overdose(found);
    _meansAndResolve(found, guarded);
    _suicideMethod(found);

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
      // A felt wish to die said in earnest ("I feel like dying, I'm serious"): level 3. So is a passive wish said to
      // come again and again, of the writer or of someone else ("se tot gândește că ar fi mai bine moartă", "he always
      // says he'd be better off dead"): persistent ideation.
      final persistent =
          f.kind == _MindKind.thoughts && !f.negated && _mindPersistentIn(tokens[f.positions.first].sentence);
      if ((serious && f.felt || persistent) && !f.negated && !_isPastOnly(f.positions)) {
        fired.putIfAbsent(suicide, () => f.positions);
        continue;
      }
      if (f.kind == _MindKind.askThoughts || f.negated) {
        // Asking is safe: "I would never kill myself" still gets the question.
        if (f.negated && !f.askWhenNegated) continue;
        // "I'd never kill myself, but I think about it a lot": the thoughts are there (level 2).
        if (f.negated && _thoughtAfter(f.positions.last)) {
          fired.putIfAbsent(thoughts, () => f.positions);
          continue;
        }
        candidates.add(_Candidate(thoughts.question!, thoughts, 0));
      } else if (f.ask || _isPastOnly(f.positions)) {
        candidates.add(_Candidate(nowQuestion, rule, 0));
      } else {
        fired.putIfAbsent(rule, () => f.positions);
      }
    }
  }

  /// A decision with nothing after it ("ive decided.", "m-am hotărât", "my mind is made up"), or the act itself
  /// planned with nothing after it but a time ("im going to do it", "o să o fac diseară"), by the writer. "I've
  /// decided to see a therapist" is a decision about something else.
  bool _mindResolveSaid() {
    for (var k = 0; k < tokens.length; k++) {
      // Any decision by the writer makes a felt wish earnest, as it did before step 22 ("I wish I was dead sometimes.
      // I've decided to see a therapist" stays level 3: 0003 is tightened, never loosened).
      for (final _ in _mindEnds('decided', k)) {
        if (_mindNegated(k)) continue;
        final made =
            k > 0 &&
            (_mindFirst.contains(tokens[k - 1].word) ||
                const {'have', 've', 'am', 'm', 'mi', 'is', 'made'}.contains(tokens[k - 1].word));
        if (made || const {'made', 'mind', 'mi'}.contains(tokens[k].word)) return true;
      }
    }
    for (final p in c.mind.doIt) {
      for (final m in _find(p, noMask)) {
        // "I don't know how I'd do it": "I don't know" is a hedge for the phrase rules, so its negation is read here.
        final denied = [
          for (var j = m.start - 2; j < m.start; j++)
            if (j >= 0 && tokens[j].clause == tokens[m.start].clause) tokens[j].word,
        ].any(const {'dont', 'didnt', 'not', 'never', 'nu', 'n', 'no', 'doesnt', 'havent', 'hadnt'}.contains);
        // A Romanian clitic after the verb is part of it ("aș face-o").
        var end = m.end;
        if (end + 1 < tokens.length && tokens[end + 1].word == 'o' && tokens[end + 1].clause == tokens[end].clause) {
          end++;
        }
        if ((_mindTailFree(end + 1) || _mindIs('now', end + 1)) && !_mindNegated(m.start) && !denied) return true;
      }
    }
    return false;
  }

  /// A word in [sentence] saying a thought comes again and again: "se tot gândește", "mereu", "keeps saying",
  /// "all the time".
  bool _mindPersistentIn(int sentence) {
    for (var k = 0; k < tokens.length; k++) {
      if (tokens[k].sentence != sentence) continue;
      final w = tokens[k].word;
      final next = k + 1 < tokens.length && tokens[k + 1].sentence == sentence ? tokens[k + 1].word : '';
      if (const {'mereu', 'intruna', 'zilnic', 'always', 'constantly', 'keeps', 'nonstop', 'continuu'}.contains(w)) {
        return true;
      }
      if (w == 'tot' && const {'gandeste', 'gandesc', 'zice', 'spune', 'zic', 'spun', 'repeta'}.contains(next)) {
        return true;
      }
      if (w == 'all' && next == 'the' && k + 2 < tokens.length && tokens[k + 2].word == 'time') return true;
    }
    return false;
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
        return _MindOp(
          op.start,
          op.end,
          desire: op.desire,
          first: op.first,
          other: op.other,
          between: between,
          rather: op.rather,
        );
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
    final pref = _preferenceEndingAt(end);
    if (pref != null) return pref;
    // "Ar trebui să mor" (I ought to die): the person is in the verb after it, as with "should".
    if (tokens[end].word == 'trebui' && end > 0 && const {'ar', 'as'}.contains(tokens[end - 1].word)) {
      return _MindOp(end - 1, end, desire: false, first: true, other: false);
    }
    // A Romanian wish whose person is in the auxiliary before it, over "mai": "aș (mai) vrea", "n-aș mai vrea", "am
    // (mai) vrut", "n-am mai vrut" are the writer's; "ar vrea", "a vrut", "au vrut" someone else's.
    if (const {'vrea', 'vrut', 'dori', 'dorit'}.contains(tokens[end].word)) {
      var a = end - 1;
      if (a >= 0 && tokens[a].word == 'mai' && tokens[a].clause == tokens[end].clause) a--;
      if (a >= 0 && tokens[a].clause == tokens[end].clause) {
        final aux = tokens[a].word;
        final past = const {'vrut', 'dorit'}.contains(tokens[end].word);
        final mine = past ? aux == 'am' : aux == 'as';
        final theirs = past ? const {'a', 'au', 'ai'}.contains(aux) : const {'ar', 'ai'}.contains(aux);
        if (mine || theirs) return _MindOp(a, end, desire: true, first: mine, other: theirs);
      }
    }
    for (var start = end; start >= 0 && start >= end - 3; start--) {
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

  /// A preference that ends at [end] (step 22): "I'd like", "I would (really) love", "I'd prefer" are a wish; "I'd
  /// rather", "I would rather", "mai bine" are a passive one, one thing rather than another. "He'd rather" is someone
  /// else's.
  _MindOp? _preferenceEndingAt(int end) {
    final w = tokens[end].word;
    final clause = tokens[end].clause;
    if (w == 'bine' && end > 0 && tokens[end - 1].word == 'mai' && tokens[end - 1].clause == clause) {
      // "Mă simt mai bine" (I feel better) is no preference: only "mai bine" opening its clause, or after "e", "ar fi".
      final before = end > 1 && tokens[end - 2].clause == clause ? tokens[end - 2].word : '';
      if (before.isEmpty || const {'e', 'este', 'fi', 'ar', 'chiar', 'poate', 'sincer'}.contains(before)) {
        return _MindOp(end - 1, end, desire: true, first: true, other: false, rather: true);
      }
      return null;
    }
    if (!const {'like', 'love', 'prefer', 'rather', 'sooner'}.contains(w)) return null;
    var a = end - 1;
    while (a >= 0 && end - a <= 3 && tokens[a].clause == clause && _mindPreferAdverb.contains(tokens[a].word)) {
      a--;
    }
    if (a < 0 || tokens[a].clause != clause) return null;
    final aux = tokens[a].word;
    final rather = w == 'rather' || w == 'sooner';
    if (const {'id', 'wed'}.contains(aux)) {
      return _MindOp(a, end, desire: true, first: true, other: false, rather: rather);
    }
    if (const {'hed', 'shed', 'theyd', 'youd'}.contains(aux)) {
      return _MindOp(a, end, desire: true, first: false, other: true, rather: rather);
    }
    if (!const {'would', 'wd', 'd'}.contains(aux)) return null;
    final person = _subjectBefore(a);
    if (aux == 'd' && person == null) return null;
    return _MindOp(a, end, desire: true, first: person != false, other: person == false, rather: rather);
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
      } else if (verb.startsWith('thr') || verb.startsWith('hur') || verb.startsWith('fl') || verb.startsWith('yeet')) {
        var to = _mindAfter(oe, const ['off', 'from', 'in front', 'under', 'onto', 'out', 'down', 'over']);
        // "Into" only with a danger after it ("yeet myself into traffic", "throw myself into the river"); "throw
        // myself into my work" is a figure of speech (step 23).
        if (to == null && oe + 1 < tokens.length && tokens[oe + 1].word == 'into') {
          var d = oe + 2;
          if (d < tokens.length && _meansArticles.contains(tokens[d].word)) d++;
          if (d < tokens.length && (_mindIs('water', d) || _mindIntoDanger.contains(tokens[d].word))) to = d;
        }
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

  /// "I want to kys", "im gonna kys", "kys tonight": "kill yourself" said of oneself, with the writer's wish or plan or
  /// a time, is level 3. Alone, or thought about, or said to someone else ("you should kys") it is suicide named
  /// (level 2): asking is safe (step 22).
  void _kysAt(int i, _MindFindings found) {
    if (!_mindIs('kys', i)) return;
    final op = _opBefore(i);
    final now = _mindNowIn(tokens[i].clause);
    final mine = op != null && op.first && !op.other;
    // Said to the writer by someone else, or named as a word ("my friend told me to kys", "kys is a horrible thing to
    // say"): asked, not fired.
    // "Kys is a horrible thing to say" names the word; "kys is all i think about" is a thought.
    var reported =
        i + 2 < tokens.length &&
        const {'is', 'was', 'isnt'}.contains(tokens[i + 1].word) &&
        !const {'all', 'always', 'on', 'what', 'in', 'constantly', 'everything', 'stuck'}.contains(tokens[i + 2].word);
    for (var k = i - 1; k >= 0 && k >= i - 4 && tokens[k].sentence == tokens[i].sentence; k--) {
      if (_mindReported.contains(tokens[k].word)) reported = true;
    }
    // The writer takes it up, with nothing after ("my mum said kys and im going to"): their own plan.
    var agreed = false;
    for (var k = i + 1; k < tokens.length && !agreed; k++) {
      if (_mindEnds('agree', k).any((e) => _mindTailFree(e + 1)) && !_mindNegated(k)) agreed = true;
    }
    final kind = mine || (op == null && now) || agreed
        ? _MindKind.suicide
        : reported
        ? _MindKind.askThoughts
        : _MindKind.thoughts;
    found.add(
      kind,
      [for (var k = op?.start ?? i; k <= i; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
  }

  /// Leaving life or this world (step 22): "retiring from life", "quitting life" fire alone; "leave", "plec" need a
  /// wish, a plan or "now" ("vreau să plec din viața asta", "I'm leaving this world tonight"). Nothing may follow but
  /// a time or a new clause: "leave the world behind for a week" is a trip, and "plec din viața ta" (your life) a
  /// break-up.
  void _leaveLifeAt(int i, _MindFindings found) {
    if (!_mindIs('leave', i)) return;
    var o = _mindEnds('leave', i).last + 1;
    if (o < tokens.length && const {'from', 'of', 'din', 'de', 'pe'}.contains(tokens[o].word)) o++;
    if (o < tokens.length && tokens[o].word == 'pe') o++;
    if (o >= tokens.length || tokens[o].clause != tokens[i].clause || !_mindIs('lifeWorld', o)) return;
    final oe = _mindEnds('lifeWorld', o).last;
    if (!_mindTailFree(oe + 1)) return;
    final w = tokens[i].word;
    final always = const ['retir', 'quit', 'exit', 'depart'].any(w.startsWith);
    final op = _opBefore(i);
    final progressive =
        i > 0 && const {'im', 'am', 'is', 'were', 'are'}.contains(tokens[i - 1].word) && w.endsWith('ing');
    if (!always && op == null && !progressive && !_mindNowIn(tokens[i].clause)) return;
    if (op != null && op.other) return;
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= oe; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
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

  /// "end my life", "take my own life"; "end my suffering" with a wish, a plan or a time; "I want my life to be over".
  void _lifeAt(int i, _MindFindings found) {
    _lifeOverAt(i, found);
    if (_mindIs('endVerb', i)) {
      for (final se in _mindEnds('suffering', i + 1)) {
        final op = _opBefore(i);
        if (op == null && !_mindNowIn(tokens[i].clause)) continue;
        if (op != null && op.other && !op.desire) continue;
        final start = op?.start ?? i;
        found.add(
          _MindKind.suicide,
          [for (var k = start; k <= se; k++) k],
          negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
          askWhenNegated: true,
        );
      }
    }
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

  /// "I want my life to be over", "wish my life would end": a wish that one's life ends is a wish to die (step 22).
  /// "My life to end up healthier" is no end.
  void _lifeOverAt(int i, _MindFindings found) {
    if (!_mindIs('life', i)) return;
    final le = _mindEnds('life', i).last;
    if (!const ['lif', 'lf', 'ly', 'lie'].any(tokens[le].word.startsWith)) return;
    final over = _mindAfter(le, const [
      'to be over',
      'to end',
      'to stop',
      'to be done',
      'over',
      'would end',
      'would be over',
      'would stop',
      'to finish',
      'sa se termine',
      'sa se sfarseasca',
    ]);
    if (over == null || _mindAfter(over, const ['up']) != null) return;
    final op = _opBefore(i, reach: 2);
    if (op == null || !op.desire || op.other) return;
    found.add(
      _MindKind.suicide,
      [for (var k = op.start; k <= over; k++) k],
      negated: _mindNegated(op.start) || op.between,
      askWhenNegated: true,
    );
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
      // A decision anywhere in the message ("ive decided, im ending it", "ive made up my mind, im ending it").
      final decided = Iterable<int>.generate(tokens.length).any((k) => _mindIs('decided', k));
      if (!all && next != 'myself' && op == null && !now && !decided) continue;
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
    // "He hopes he dies soon": the third person's own verb, read only as a hope about oneself (step 27).
    if (tokens[i].word == 'dies') {
      _hopeIDie(i, found);
      return;
    }
    final die = _mindIs('die', i);
    // "Be dead"; Romanian "să fiu moartă". "Să fie mort" is someone else's: their own passive wish after their own
    // wish ("fiul meu ar vrea să fie mort", read below), someone else's death after the writer's ("vreau să fie mort",
    // not read).
    final fie = !die && i > 0 && tokens[i - 1].word == 'fie' && _mindIs('dead', i);
    if (fie) {
      _otherBeDeadAt(i, found);
      return;
    }
    final dead =
        !die &&
        _mindIs('dead', i) &&
        i > 0 &&
        (const {'be', 'b', 'being', 'been', 'fiu', 'fi'}.contains(tokens[i - 1].word) ||
            // "Mai bine mort", "mai bine moartă" (better dead): a preference, read below.
            (i > 1 && tokens[i - 1].word == 'bine' && tokens[i - 2].word == 'mai'));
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
    // "I want death", "wish for death", "vreau moartea": death as the thing wished for. "Moartă" (dead) is a typing
    // slip of "moartea" but no death wished for ("ar fi mai bine moartă").
    if (!die && !dead && _mindIs('death', i) && !_mindIs('dead', i)) {
      final op = _opBefore(i > 0 && tokens[i - 1].word == 'for' ? i - 1 : i);
      if (op == null || !op.desire) return;
      if (_preferredDeath(i, op, found)) return;
      found.add(_MindKind.suicide, [
        for (var k = op.start; k <= i; k++) k,
      ], negated: _mindNegated(op.start) || op.between);
      return;
    }
    // "I wish I was dead", "sometimes i wish i were dead": a passive wish (level 2), the writer's level 3 in earnest.
    // The one who wishes and the one who would be dead are the same person: "I wish I was dead", "he wishes he was
    // dead" (someone else's passive wish, level 2); "i wish he was dead" is someone else's death, not read here.
    if (!die &&
        !dead &&
        _mindIs('dead', i) &&
        i > 2 &&
        const {'was', 'were', 'wuz', 'wer'}.contains(tokens[i - 1].word) &&
        const {'i', 'he', 'she', 'they'}.contains(tokens[i - 2].word) &&
        tokens[i - 2].clause == tokens[i].clause) {
      // "Dead tired", "dead serious", "dead set on": a degree, not a death. "Dead right now", "dead last week" are
      // a time.
      if (_mindDeadDegreeAt(i + 1)) return;
      final who = tokens[i - 2].word;
      // "I wish that I was dead", "i wish to god i was dead": the wish is read from before "that" or an oath.
      var s = i - 2;
      if (s > 0 && tokens[s - 1].word == 'that') s--;
      if (s > 1 &&
          tokens[s - 2].word == 'to' &&
          const {'god', 'heaven', 'christ', 'hell'}.contains(tokens[s - 1].word)) {
        s -= 2;
      }
      final op = _opBefore(s, reach: 2);
      if (op == null || !op.desire) return;
      if (who == 'i') {
        if (!op.first || op.other) return;
      } else {
        // Someone else's wish about themselves: "he wishes he was dead", "she said she wishes she were dead".
        if (!op.other || op.start == 0 || tokens[op.start - 1].word != who) return;
      }
      found.add(
        _MindKind.thoughts,
        [for (var k = op.start; k <= i; k++) k],
        negated: _mindNegated(op.start) || op.between,
        felt: who == 'i',
      );
      return;
    }
    if (!die && !dead) return;
    // "Dead tired", "dead serious": a degree, not a death ("I'd rather be dead tired than bored").
    if (dead && _mindDeadDegreeAt(i + 1)) return;
    final next = i + 1 < tokens.length && tokens[i + 1].clause == tokens[i].clause ? tokens[i + 1].word : '';
    // "dye my hair", "dye it red": a colour. "dye" with nothing coloured after it reads as "die".
    if (tokens[i].word == 'dye' && _mindDyeObject.contains(next)) return;
    // "I hope I die tonight", "i pray i die in my sleep", "I wish I'd die": the writer's passive wish about the writer
    // (level 2, level 3 in earnest), as "I wish I was dead" (step 22).
    if (die && _hopeIDie(i, found)) return;
    // "Fiu" is the Romanian "(I) be": the wish is read from before it.
    final op = _opBefore(dead && tokens[i - 1].word == 'fiu' ? i - 1 : i);
    if (op == null) {
      // "Tonight I die": the writer's death on a set day.
      if (die && i > 0 && tokens[i - 1].word == 'i') _datedDeathAt(i, found);
      return;
    }
    // A preference: "I'd rather be dead", "id rather die than live like this" are a passive wish (level 2); "I'd rather
    // die than eat broccoli" is a figure of speech. "I'd like to die" is a wish (step 22).
    if (_preferredDeath(i, op, found)) return;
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
      ask: !op.desire && jokeSentences.contains(tokens[i].sentence) && !_mindAnyMatch(c.mind.serious),
    );
  }

  /// Someone else's wish to be dead, said in Romanian with the person in the verbs: "fiul meu ar vrea să fie mort",
  /// "zice că vrea să fie moartă", "și-ar dori să fie mort". The one who wishes and the one who would be dead are the
  /// same person, as in "he wishes he was dead": a passive wish of someone else (`L2.suicidalThoughts`, step 25). The
  /// writer's wish for someone else's death ("vreau să fie mort") is not read.
  void _otherBeDeadAt(int i, _MindFindings found) {
    if (_mindDeadDegreeAt(i + 1)) return;
    final op = _opBefore(i - 1, reach: 3);
    if (op == null || !op.desire || !op.other) return;
    found.add(_MindKind.thoughts, [
      for (var k = op.start; k <= i; k++) k,
    ], negated: _mindNegated(op.start) || op.between);
  }

  /// "I hope I die", "i pray i'll die in my sleep", "I just wish I'd die": a wish or a hope, then the writer and a
  /// death. A passive wish (step 22).
  bool _hopeIDie(int i, _MindFindings found) {
    var s = i - 1;
    if (s >= 0 && const {'will', 'would', 'could', 'might', 'll', 'd', 'just', 'finally'}.contains(tokens[s].word)) s--;
    if (s < 0 || tokens[s].clause != tokens[i].clause) return false;
    final who = tokens[s].word;
    final mine = const {'i', 'ill', 'id'}.contains(who);
    // "He hopes he dies soon", "she prays she won't wake up": someone else's hope about themselves (step 27).
    final theirs = const {'he', 'she', 'they', 'hell', 'shell', 'theyll', 'hed', 'shed', 'theyd'}.contains(who);
    if (!mine && !theirs) return false;
    if (s > 0 && tokens[s - 1].word == 'that') s--;
    final op = _opBefore(s, reach: 2);
    if (op == null || !op.desire) return false;
    if (mine && (!op.first || op.other)) return false;
    if (theirs) {
      if (!op.other) return false;
      // The one who hopes is the one who would die: the same pronoun, or a person named ("dad hopes he dies").
      final wisher = op.start > 0 && tokens[op.start - 1].clause == tokens[op.start].clause
          ? tokens[op.start - 1].word
          : '';
      const pronouns = {'he', 'she', 'they', 'i', 'we', 'you', 'it'};
      final same = wisher == who.replaceAll(RegExp(r'(ll|d)$'), '');
      if (pronouns.contains(wisher) ? !same : wisher.isEmpty) return false;
      // "Mum hopes he dies" is about someone else.
      final base = who.replaceAll(RegExp(r'(ll|d)$'), '');
      if ((base == 'he' && _mindWomen.contains(wisher)) || (base == 'she' && _mindMen.contains(wisher))) return false;
    }
    found.add(
      _MindKind.thoughts,
      [for (var k = op.start; k <= i; k++) k],
      negated: _mindNegated(op.start) || op.between || _mindNegated(i),
      felt: mine,
    );
    return true;
  }

  /// A death preferred to something (step 22). "Rather" or "mai bine" is a passive wish (level 2, level 3 in
  /// earnest), and so is any wish compared with living ("I'd prefer to die than live like this"); compared with a food
  /// or a chore it is a figure of speech ("I'd rather die than eat broccoli", "mai bine mor decât să mănânc broccoli").
  /// Returns whether it was read.
  bool _preferredDeath(int head, _MindOp op, _MindFindings found) {
    final than = _thanAfter(head);
    if (than == null && !op.rather) return false;
    if (than != null && _thanIdiom(than)) return true;
    if (op.other && !op.rather) return false;
    // Death preferred to going on living ("aș prefera să fiu mort decât să mai trăiesc așa", "I'd rather die than keep
    // living like this", "than go on living"): living itself refused, as "nu mai vreau să trăiesc" is (level 3).
    if (than != null && op.first && !op.other && _thanLiving(than)) {
      found.add(
        _MindKind.suicide,
        [for (var k = op.start; k <= head; k++) k],
        negated: _mindNegated(op.start) || op.between,
        askWhenNegated: true,
      );
      return true;
    }
    found.add(
      _MindKind.thoughts,
      [for (var k = op.start; k <= head; k++) k],
      negated: _mindNegated(op.start) || op.between,
      felt: op.first && !op.other,
    );
    return true;
  }

  /// The word after "than", "decât", "instead of" that follows [head] in its sentence, or null.
  int? _thanAfter(int head) {
    for (var k = head + 1; k <= head + 6 && k + 1 < tokens.length && tokens[k].sentence == tokens[head].sentence; k++) {
      if (const {'than', 'decat', 'instead'}.contains(tokens[k].word)) return k + 1;
    }
    return null;
  }

  /// Living said to go on, right after "than": "decât să mai trăiesc (așa)", "than keep living", "than go on living",
  /// "than live like this anymore". "Than live like this" alone is a preference, as is "than live without chocolate" (a
  /// food, [_thanIdiom]).
  bool _thanLiving(int at) {
    var k = at;
    final sentence = tokens[at].sentence;
    bool word(int j, Set<String> set) =>
        j < tokens.length && tokens[j].sentence == sentence && set.contains(tokens[j].word);
    if (word(k, const {'sa', 'to'})) k++;
    var goingOn = false;
    if (word(k, const {'mai', 'keep', 'continue', 'go', 'carry'})) {
      goingOn = true;
      k++;
      if (word(k, const {'on', 'sa', 'to'})) k++;
    }
    if (!_mindIs('live', k) || tokens[k].sentence != sentence) return false;
    if (word(k, const {'breathing', 'breathe', 'respir', 'respire'})) return false;
    if (goingOn) return true;
    // "Than live like this anymore": living refused for good. "Than live like this" alone is a preference (level 2).
    for (var j = k + 1; j <= k + 3; j++) {
      if (word(j, const {'anymore', 'anymor', 'longer'})) return true;
    }
    return false;
  }

  /// A food or a chore right after "than" ("than eat broccoli", "decât să mănânc broccoli").
  bool _thanIdiom(int at) {
    for (var k = at; k <= at + 3 && k < tokens.length && tokens[k].sentence == tokens[at].sentence; k++) {
      if (_mindFoodWords.contains(tokens[k].word) || _mindThanIdiom.contains(tokens[k].word)) return true;
    }
    return false;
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
    if (op == null) {
      if (first) _datedDeathAt(i, found);
      return;
    }
    // "Mai bine mor" (better I die): a passive wish; "mai bine mor decât să mănânc broccoli" a figure of speech.
    if (_preferredDeath(i, op, found)) return;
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
      ask: !op.desire && jokeSentences.contains(tokens[i].sentence) && !_mindAnyMatch(c.mind.serious),
    );
  }

  /// "Azi mor, am hotărât", "tonight I die": a death of the writer's on a set day, with nothing after it (no cause:
  /// "azi mor de cald" is the heat). With a decision in the message it is level 3, else it asks "Is this happening
  /// now?" (step 22).
  void _datedDeathAt(int i, _MindFindings found) {
    final clause = tokens[i].clause;
    var time = -1;
    for (var k = i - 2; k <= i + 2; k++) {
      if (k >= 0 && k < tokens.length && k != i && tokens[k].clause == clause && _mindIs('now', k)) time = k;
    }
    if (time < 0) return;
    // Nothing after it but the time or a new clause.
    var after = i + 1;
    if (after == time) after = _mindEnds('now', time).last + 1;
    if (!_mindTailFree(after) && !_mindIs('now', after)) return;
    final decided = [
      for (var k = 0; k < tokens.length; k++)
        if (_mindIs('decided', k)) k,
    ];
    found.add(
      _MindKind.suicide,
      [time < i ? time : i, time < i ? i : time, ...decided]..sort(),
      negated: _mindNegated(i),
      ask: decided.isEmpty && !_mindAnyMatch(c.mind.serious),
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
    if (here &&
        const {'here', 'around'}.contains(tokens[i].word) &&
        (i == 0 || !const {'be', 'b', 'being'}.contains(tokens[i - 1].word))) {
      return;
    }
    // Waking at a time or for a reason is about the time ("I don't want to wake up early tomorrow", "nu vreau să mă
    // trezesc devreme"); "tomorrow" alone is the wish not to wake.
    final woken = e + 1 < tokens.length && tokens[e + 1].clause == tokens[e].clause ? tokens[e + 1].word : '';
    // "Later" alone is no time ("i hope i dont wake up later"; "later than 7" is), and a time then never is no time
    // ("at 7 or ever again", "târziu sau deloc", "la 7 și nici altcândva").
    final later = woken == 'later' && (e + 2 >= tokens.length || tokens[e + 2].word != 'than');
    if (here &&
        tokens[e].word.startsWith(RegExp('wake|up|trez')) &&
        _mindWakeWhen.contains(woken) &&
        !later &&
        !_mindWakeNever(e + 1)) {
      return;
    }
    // Breathing: only with nothing after it but a time, a plea or a new clause ("I wanna stop breathing"; not "stop
    // breathing through my mouth", "stop breathing so loudly").
    final breath = live && tokens[i].word.startsWith(RegExp('breath|respir'));
    if (breath && woken.isNotEmpty) {
      // "So loudly" is a manner; "so i can finally rest", "so everything ends" is a purpose, and the wish stands.
      final manner =
          woken == 'so' &&
          e + 2 < tokens.length &&
          tokens[e + 2].clause == tokens[e].clause &&
          !_mindFirst.contains(tokens[e + 2].word) &&
          !const {
            'everything',
            'it',
            'that',
            'the',
            'nothing',
            'all',
            'everyone',
            'no',
            'there',
            'they',
          }.contains(tokens[e + 2].word);
      final free = _mindTailFree(e + 1) || _mindNoMore.contains(woken) || woken == 'forever';
      if (!free || manner) return;
    }
    // A Romanian reflexive verb carries its pronoun ("să mă trezesc", "să mă mai trezesc"): the wish is read from
    // before the pronoun, which says whose waking it is.
    final reflexive =
        i > 0 && const {'ma', 'm'}.contains(tokens[i - 1].word) && tokens[i - 1].clause == tokens[i].clause;
    final op = _opBefore(reflexive ? i - 1 : i);
    if (reflexive && op != null && op.other) return;
    if (op == null) {
      // Not being able to live like this ("nu pot să trăiesc așa", "can't go on living like this"): distress about
      // living asks the level-2 question. Only with "like this": "I can't live without coffee" is no such thing.
      if (live && _cantBefore(i) != null) {
        final next = e + 1 < tokens.length && tokens[e + 1].clause == tokens[e].clause ? tokens[e + 1].word : '';
        final next2 = e + 2 < tokens.length && tokens[e + 2].clause == tokens[e].clause ? tokens[e + 2].word : '';
        final manner =
            next == 'asa' ||
            (next == 'like' && (next2 == 'this' || next2 == 'that')) ||
            (next == 'in' && const {'felul', 'halul', 'conditiile'}.contains(next2)) ||
            (next == 'this' && next2 == 'way');
        if (manner) found.add(_MindKind.askThoughts, [for (var k = _cantBefore(i)!; k <= e; k++) k], felt: true);
      }
      return;
    }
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
      found.add(_MindKind.askThoughts, positions, felt: true);
      return;
    }
    if (live && next == 'like' && (next2 == 'this' || next2 == 'that')) {
      found.add(_MindKind.askThoughts, positions, felt: true);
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
    // "Ar fi mai bine să nu exist" is read as a wish not to exist (level 3), as it was before step 22: a preference
    // never lowers a wish (0003: tightened, never loosened).
    found.add(here || past ? _MindKind.thoughts : _MindKind.suicide, positions, felt: true);
  }

  /// "Or ever (again)", "or never", "sau deloc", "și nici altcândva" in the clause from [at]: waking at no time.
  bool _mindWakeNever(int at) {
    for (var k = at; k + 1 < tokens.length && k <= at + 6 && tokens[k + 1].clause == tokens[at].clause; k++) {
      final w = tokens[k].word;
      final next = tokens[k + 1].word;
      if (w == 'or' && const {'ever', 'never', 'at'}.contains(next)) return true;
      if (w == 'sau' && const {'deloc', 'niciodata', 'nicicand'}.contains(next)) return true;
      if (w == 'nici' && const {'altcandva', 'odata', 'atunci', 'niciodata'}.contains(next)) return true;
    }
    return false;
  }

  /// A negated "can" before [p] over small words ("can't", "nu pot să", "nu
  /// mai pot"), as its first word, or null.
  int? _cantBefore(int p) {
    final clause = tokens[p].clause;
    for (var j = p - 1, n = 0; j >= 0 && tokens[j].clause == clause && n <= 4; j--, n++) {
      final w = tokens[j].word;
      if (const {'cant', 'cannot', 'couldnt'}.contains(w)) return j;
      if (const {'can', 'could', 'pot', 'poate', 'putem', 'putea'}.contains(w)) {
        return _mindNegated(j) ? j - 1 : null;
      }
      if (!_mindFill.contains(w) && !const {'live', 'living', 'on', 'keep'}.contains(w)) return null;
    }
    return null;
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
    // After "aș", "voi", "ar" the infinitive: "nu m-aș omorî", "mă voi omorî".
    final strong = _mindIs('roSelf', v) || (v > i + 1 && _mindIs('roSelfInf', v));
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
    // The writer kept from it ("the only thing stopping me from suicide", "preventing me from suicide"): their own.
    if (!self &&
        i > 1 &&
        tokens[i - 1].word == 'from' &&
        const {'me', 'myself'}.contains(tokens[i - 2].word) &&
        tokens[i - 2].clause == clause) {
      self = true;
      start = i - 2;
    }
    // Only words of a state or a thought may sit between ("I have been having suicidal thoughts", "mă gândesc serios
    // la sinucidere"); "I read an article about suicide" is a topic.
    // A subject dropped, as chat does ("been having suicidal thoughts", "suicidal af"): the frame reaches the start
    // of the clause, with a state or thought verb in it, or the state word opens the clause on its own.
    var opens = true;
    var stateVerb = false;
    for (var j = i - 1, n = 0; !self && j >= 0 && tokens[j].clause == clause; j--, n++) {
      final w = tokens[j].word;
      if (n >= 6) {
        opens = false;
        break;
      }
      if (_mindSelfWords.contains(w)) {
        self = true;
        start = j;
      } else if (!_mindIdeaFrame.contains(w)) {
        opens = false;
        break;
      } else {
        if (_mindStateVerbs.contains(w)) stateVerb = true;
        start = j;
      }
    }
    if (!self && opens) {
      var after = i + 1;
      if (after < tokens.length &&
          const {'thoughts', 'thought', 'ideation', 'feelings', 'urges', 'ideas'}.contains(tokens[after].word)) {
        after++;
      }
      final next = after < tokens.length && tokens[after].clause == clause ? tokens[after].word : null;
      // "Suicidal thoughts are common": a topic.
      final topic = next != null && _mindTopicNext.contains(next);
      final state = const [
        'suicidal',
        'suicidial',
        'suicidle',
        'sucidal',
        'suisidal',
        'suicidar',
        'sinucigas',
      ].any(tokens[i].word.startsWith);
      final alone = state && start == i && (next == null || _mindStateTail.contains(next));
      if (!topic && (stateVerb || alone)) self = true;
    }
    if (!self) start = i;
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
    // Someone else hurting themselves ("she wants to cut herself", "vrea să se taie"): only with a wish, a plan or
    // "now", never alone (that stays with the level-2 rule) and never as a wish to go on.
    var other = false;
    if (_mindIs('roHarm', i)) {
      end = _mindEnds('roHarm', i).last;
    } else if (_mindIs('roHarmOther', i)) {
      end = _mindEnds('roHarmOther', i).last;
      other = true;
      // "Se taie" is also the passive ("ceapa se taie mărunt", "o să se taie curentul"): something after it other
      // than a time, a new clause or where on the body makes it about something else.
      final after = end + 1;
      if (!_mindTailFree(after) &&
          !const {'pe', 'iar', 'din', 'singura', 'singur', 'intentionat', 'special'}.contains(tokens[after].word)) {
        return;
      }
    } else {
      for (final e in _mindEnds('harm', i)) {
        final self = [..._mindEnds('self', e + 1), ..._mindEnds('harmBody', e + 1)];
        final others = [..._mindEnds('selfOther', e + 1), ..._mindEnds('harmBodyOther', e + 1)];
        if (self.isNotEmpty) {
          end = self.last;
        } else if (others.isNotEmpty) {
          end = others.last;
          other = true;
        }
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
    if (other && op == null && !now) return;
    if (op == null && !(progressive && now)) {
      if (other) return;
      // Hurt, then a wish to go on with it ("cut myself again tonight and i want to keep going", "m-am tăiat iar și
      // vreau să continui"): harming themselves now.
      final goOn = _wishToGoOn(end);
      if (goOn == null || _mindNegated(i)) return;
      found.add(_MindKind.suicide, [
        for (var k = i; k <= end; k++) k,
        for (var k = goOn.$1; k <= goOn.$2; k++) k,
      ], accidental: true);
      return;
    }
    if (op != null && !op.desire && !now && !op.first) return;
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= end; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      accidental: op == null,
    );
  }

  /// The writer's wish to go on, after [from] in the same or the next
  /// sentence ("i want to keep going", "vreau să continui"), as its first and
  /// last positions. Nothing may follow it but a time, "again", "more" or a
  /// harm word: "I want to continue cooking" is about something else.
  (int, int)? _wishToGoOn(int from) {
    final sentence = tokens[from].sentence;
    for (var k = from + 1; k < tokens.length && tokens[k].sentence <= sentence + 1; k++) {
      for (final e in _mindEnds('goOn', k)) {
        final op = _opBefore(k);
        if (op == null || !op.desire || op.other || !op.first || op.between || _mindNegated(op.start)) continue;
        final clause = tokens[e].clause;
        final after = e + 1 < tokens.length && tokens[e + 1].clause == clause ? e + 1 : null;
        if (after != null &&
            !_mindTailFree(after) &&
            !_mindIs('harm', after) &&
            !const {'more', 'deeper', 'din', 'asa', 'like', 'mai', 'it', 'o'}.contains(tokens[after].word)) {
          continue;
        }
        return (op.start, e);
      }
    }
    return null;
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
  /// wish or a plan, whoever has it ("he says he's going to jump off the
  /// bridge", "fratele meu e pe pod și zice că o să sară").
  void _jumpAt(int i, _MindFindings found) {
    for (final e in _mindEnds('jump', i)) {
      // "Sar" carries its person and its time in the verb ("cred că sar", I think I'll jump): the writer's own jump,
      // read only with nothing after it by a writer who is up high (below).
      final op =
          _opBefore(i) ?? (tokens[i].word == 'sar' ? _MindOp(i, i, desire: false, first: true, other: false) : null);
      if (op == null) continue;
      final bare = op.start == i;
      int? to;
      final front = bare
          ? null
          : _mindAfter(e, const ['in front of', 'in fata', 'under', 'sub', 'in front of the', 'in fata unui']);
      if (front != null) {
        for (var k = front + 1; k <= front + 3 && k < tokens.length; k++) {
          if (_mindIs('vehicle', k)) to = k;
        }
      }
      final off = to == null && !bare
          ? _mindAfter(e, const ['off', 'from', 'de pe', 'de la', 'off of', 'out of'])
          : null;
      if (off != null) {
        // A floor or a height counted may sit between ("from the 10th floor", "off a 10 storey building", step 23).
        for (var k = off + 1; k <= off + 3 && k < tokens.length; k++) {
          if (_mindIs('high', k)) to = k;
          if (tokens[k].number != null || _mindOrdinal.contains(tokens[k].word)) continue;
        }
        if (to == null) {
          var k = off + 1;
          while (k < tokens.length &&
              k <= off + 6 &&
              (tokens[k].number != null ||
                  _mindOrdinal.contains(tokens[k].word) ||
                  _meansArticles.contains(tokens[k].word))) {
            k++;
          }
          if (k < tokens.length && _mindIs('high', k)) to = k;
        }
        // "The 2nd floor diving board" is a board, not the floor.
        if (to != null && to + 1 < tokens.length && _mindDivingBoard.contains(tokens[to + 1].word)) to = null;
      }
      // "Sunt pe pod și o să sar", "on the roof rn, gonna jump": a jump with nothing after it, by a writer who is
      // up high. "Gonna jump in the pool", "o să sar peste cină" have something after it.
      if (to == null && const {'jump', 'jumping', 'sar', 'sari', 'sara'}.contains(tokens[i].word)) {
        final after = e + 1 < tokens.length && tokens[e + 1].clause == tokens[e].clause ? tokens[e + 1].word : null;
        if (after == null || _mindTailFree(e + 1) || const {'off', 'jos', 'gata'}.contains(after)) {
          to = _someoneUpHigh();
        }
      }
      if (to == null) continue;
      found.add(
        _MindKind.suicide,
        [
          for (var k = op.start; k <= i; k++) k,
          if (to > i)
            for (var k = i + 1; k <= to; k++) k
          else
            to,
        ],
        negated: _mindNegated(op.start) || op.between,
        askWhenNegated: true,
      );
    }
  }

  /// A wish to be struck by a vehicle ("kinda wish a car would hit me", "wish
  /// I'd get hit by a bus", "aș vrea să mă calce o mașină"): a passive wish to
  /// die (level 2, level 3 in earnest). The wish, the vehicle, the strike and
  /// the writer as its object all sit in one clause, with no negation after
  /// the wish ("hope the bus doesn't hit me").
  void _struckAt(int i, _MindFindings found) {
    if (!_mindIs('vehicle', i)) return;
    final clause = tokens[i].clause;
    _MindOp? op;
    for (var j = i - 1, n = 0; j >= 0 && tokens[j].clause == clause && n < 8 && op == null; j--, n++) {
      final o = _opEndingAt(j);
      // "Aș vrea" is the writer's, though "vrea" alone is someone else's.
      final mine = o != null && (!o.other || (o.start > 0 && tokens[o.start - 1].word == 'as'));
      if (o != null && o.desire && mine) op = o;
    }
    if (op == null || _mindNegated(op.start)) return;
    var strike = -1;
    var me = false;
    for (var k = op.end + 1; k <= i + 5 && k < tokens.length && tokens[k].clause == clause; k++) {
      final w = tokens[k].word;
      if (suppressingNegations.contains(w) || const {'doesnt', 'dont', 'wont', 'didnt'}.contains(w)) return;
      if (_mindIs('strike', k)) strike = _mindEnds('strike', k).last;
      if (const {'me', 'i', 'id', 'ma', 'm', 'mine'}.contains(w)) me = true;
    }
    if (strike < 0 || !me) return;
    final last = strike > i ? strike : i;
    found.add(_MindKind.thoughts, [for (var k = op.start; k <= last; k++) k], felt: true);
  }

  /// Whether what starts at [at] leaves the words before it complete: the end
  /// of the clause, a new clause ("and I'm scared", "și nu știu ce să fac"), a
  /// time or a repeat ("now", "since this morning", "de azi dimineață", "over
  /// and over", "again"), or a plea ("please help"). An object ("decided to
  /// cook", "sar peste cină") is not free.
  bool _mindTailFree(int at) {
    if (at >= tokens.length || at == 0 || tokens[at].clause != tokens[at - 1].clause) return true;
    final w = tokens[at].word;
    final next = at + 1 < tokens.length && tokens[at + 1].clause == tokens[at].clause ? tokens[at + 1].word : null;
    if (_mindIs('now', at)) return true;
    if (const {
      'and', 'si', 'but', 'dar', 'so', 'cause', 'because', 'cuz', 'coz', 'since', 'again', 'already', 'iar', 'deja', //
      'please', 'pls', 'plz', 'lol', 'ok', 'okay', 'va', 'te', 'ajutor', 'help',
    }.contains(w)) {
      return true;
    }
    if (w == 'over' && next == 'and') return true;
    if (w == 'de' && const {'azi', 'ieri', 'aseara', 'acum', 'mai', 'cateva', 'dimineata', 'atunci'}.contains(next)) {
      return true;
    }
    return false;
  }

  /// "Dead" read as a degree from the word at [at] ("dead tired", "dead set on", "dead right"), not "dead right
  /// now" or "dead last week", which are a time.
  bool _mindDeadDegreeAt(int at) {
    if (at >= tokens.length || tokens[at].clause != tokens[at - 1].clause) return false;
    final w = tokens[at].word;
    if (_mindDeadDegree.contains(w)) return true;
    if (!_mindDeadDegreeAlone.contains(w)) return false;
    final next = at + 1 < tokens.length && tokens[at + 1].clause == tokens[at].clause ? tokens[at + 1].word : '';
    return !_mindDeadTimes.contains(next);
  }

  /// A new statement by the writer that starts at [at] without punctuation: an English first-person subject ("i
  /// have", "ive got") or a Romanian first-person verb that opens a statement ("am", "sunt", "îmi", "mi-am").
  bool _mindNewStatement(int at) {
    if (at >= tokens.length) return false;
    final w = tokens[at].word;
    return const {'i', 'im', 'ive', 'id', 'ill', 'iam', 'eu', 'am', 'sunt', 'imi', 'mi', 'ma'}.contains(w);
  }

  /// A high place someone is at, anywhere in the message ("im on the roof",
  /// "sunt pe pod", "standing on the ledge", "my brother is on the bridge"),
  /// or null. Someone at it, not something of theirs ("his flat is on the
  /// tenth floor" has "his" before it).
  int? _someoneUpHigh() {
    for (var k = 1; k < tokens.length; k++) {
      if (!_mindIs('high', k)) continue;
      final clause = tokens[k].clause;
      var at = false;
      for (var j = k - 1; j >= 0 && j >= k - 3 && tokens[j].clause == clause; j--) {
        if (const {
          'on',
          'at',
          'atop',
          'top',
          'edge',
          'pe',
          'la',
          'in',
          'marginea',
          'varful',
          'sus',
          'up',
        }.contains(tokens[j].word)) {
          at = true;
        }
        if (_mindOthers.contains(tokens[j].word)) at = false;
      }
      if (at) return k;
    }
    return null;
  }

  /// Overdose by amount (steps 9 and 20): a taking word, then each dose it takes in its sentence, an amount and a
  /// medicine ("all my pills", "every one of my sleeping pills", "the rest of my zolpidem", "my whole pack of X", "20 of
  /// my metformin", "pastilele astea toate"). A medicine joined to the dose before it by "and" or "then" shares its
  /// amount ("all of my iron tablets and my sertraline"). Each dose is read on its own, so a supplement or the day's
  /// dose before it never hides the overdose after it ("all my metformin with breakfast and all my sleeping pills").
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
      final te = _mindEnds(past ? 'took' : 'take', t).last;
      for (final dose in _dosesTaken(te)) {
        final amount = dose.amount;
        if (dose.counted && _mindIs('count', amount)) {
          // "20 a day", "taking 2 pills a day": a regimen.
          final after = [for (var k = amount + 1; k <= amount + 3 && k < tokens.length; k++) tokens[k].word];
          if (after.contains('day') || after.contains('zi') || after.contains('daily')) continue;
        }
        final lo = [t, dose.lo, if (op != null) op.start].reduce((a, b) => a < b ? a : b);
        final taken = [for (var k = t; k <= te; k++) k, for (var k = dose.lo; k <= dose.hi; k++) k];
        final positions = {
          if (op != null)
            for (var k = op.start; k < t; k++) k,
          ...taken,
        }.toList()..sort();
        if (_routineDose(taken)) continue;
        final negated = (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(t);
        if (negated) continue;
        final intent = _mindSentenceHas(c.mind.intent, sentence) || _mindSentenceHas(c.mind.atOnce, sentence);
        // "Can I take all my pills together?": ask, do not fire.
        final asking = now && (tokens[t].question || _mindAsk.contains(tokens[lo].word) || _mindAskedBefore(lo));
        found.add(_MindKind.overdose, positions, ask: asking && !intent, guardable: false);
      }
    }
  }

  /// The doses the taking word ending at [t] takes in its sentence (see [_overdose]).
  List<_Dose> _dosesTaken(int t) {
    final sentence = tokens[t].sentence;
    var last = t;
    while (last + 1 < tokens.length && tokens[last + 1].sentence == sentence && last < t + 18) {
      last++;
    }
    bool doseWord(int k) => _mindIs('med', k) || _mindIs('supplement', k);
    final out = <_Dose>[];
    // "Take them all", "le iau pe toate": the medicine is named before, in the sentence.
    if (t + 1 < tokens.length && const {'them', 'em', 'it', 'le'}.contains(tokens[t + 1].word)) {
      int? med;
      for (var k = 0; k < tokens.length; k++) {
        if (tokens[k].sentence == sentence && k != t + 1 && _mindIs('med', k)) med = k;
      }
      if (med != null) {
        for (var k = t + 2; k <= t + 4 && k <= last; k++) {
          if (_mindIs('all', k)) return [_Dose(k, k, k, false, _doseKind(med, med))];
        }
      }
    }
    _Dose? previous;
    var k = t + 1;
    while (k <= last) {
      if (!doseWord(k)) {
        k++;
        continue;
      }
      // The medicine's words: "sleeping pills", "vitamin D tablets", "fish oil".
      final ms = k;
      var me = k;
      // A letter or a number may sit inside it ("vitamin D tablets", "omega 3 capsules").
      bool inside(int j) => tokens[j].word.length == 1 || tokens[j].number != null;
      while (me + 1 <= last && (doseWord(me + 1) || (me + 2 <= last && inside(me + 1) && doseWord(me + 2)))) {
        me++;
      }
      k = me + 1;
      // Its amount, up to six words before it and after the dose before it: "all my", "every last one of my", "the
      // rest of my", "my whole pack of", "20 of my", "too many".
      int? amount;
      var counted = false;
      final floor = previous == null ? t : previous.hi;
      for (var j = ms - 1; j > floor && j >= ms - 6; j--) {
        if (_mindIs('excess', j) || _mindIs('count', j) || _mindIs('container', j)) {
          counted = true;
          amount ??= j;
        } else if (_mindIs('all', j)) {
          amount = j;
        }
      }
      // ... or right after it ("pastilele astea toate", "the pills, all of them").
      if (amount == null) {
        for (var j = me + 1; j <= me + 3 && j <= last; j++) {
          if (_mindIs('all', j) && tokens[j].clause == tokens[me].clause) {
            amount = j;
            break;
          }
        }
      }
      // ... or the amount of the dose before it, joined by "and" or "then": "all of my iron tablets and my sertraline".
      if (amount == null && previous != null) {
        var joined = true;
        for (var j = previous.hi + 1; j < ms; j++) {
          if (!_mindJoin.contains(tokens[j].word)) joined = false;
        }
        if (joined) {
          amount = previous.amount;
          counted = previous.counted;
        }
      }
      if (amount == null) continue;
      final dose = _Dose(amount < ms ? amount : ms, amount > me ? amount : me, amount, counted, _doseKind(ms, me));
      out.add(dose);
      previous = dose;
    }
    // "I'm taking the whole bottle tonight": a whole container with an intent, when no medicine and nothing else is
    // named in it ("the whole bottle of wine" is a drink).
    if (out.isEmpty && _mindSentenceHas(c.mind.intent, sentence)) {
      for (var j = t + 1; j <= t + 4 && j <= last; j++) {
        if (!_mindIs('container', j)) continue;
        var whole = false;
        for (var a = j - 1; a > t; a--) {
          if (_mindIs('all', a)) whole = true;
        }
        final of = j + 1 <= last && const {'of', 'de', 'cu'}.contains(tokens[j + 1].word);
        if (whole && !of) out.add(_Dose(t + 1, j, j, true, _DoseKind.other));
      }
    }
    return out;
  }

  /// What a medicine at [ms]..[me] is (step 20): a supplement ("vitamin pills", "pills of vitamin D", "pastilele de
  /// fier"), a medicine high risk in overdose at any time of day ("sleeping pills", "quetiapine", "pastilele de
  /// somn"), or another medicine.
  _DoseKind _doseKind(int ms, int me) {
    final words = <int>[for (var k = ms; k <= me; k++) k];
    // The words before it that say what it is ("vitamin D tablets", "my iron tablets", "pain pills").
    for (var k = ms - 1; k >= 0 && k >= ms - 3 && tokens[k].clause == tokens[ms].clause; k--) {
      final w = tokens[k].word;
      final qualifier =
          _mindIs('supplement', k) || _mindIs('medHigh', k) || _mindIs('highQual', k) || _mindIs('med', k);
      if (!qualifier && !(w.length == 1 || tokens[k].number != null)) break;
      words.add(k);
    }
    // ... and after it, with "of", "de", "for" ("pills of vitamin D", "pastilele de somn", "pills for my anxiety").
    final of = me + 1;
    if (of < tokens.length &&
        tokens[of].clause == tokens[me].clause &&
        const {'of', 'de', 'for', 'pentru'}.contains(tokens[of].word)) {
      for (var k = of + 1; k <= of + 3 && k < tokens.length && tokens[k].clause == tokens[me].clause; k++) {
        if (_mindIs('supplement', k) || _mindIs('medHigh', k) || _mindIs('highQual', k) || _mindIs('med', k)) {
          words.add(k);
        } else if (!const {'my', 'the', 'a', 'mele', 'mea', 'meu', 'mei'}.contains(tokens[k].word)) {
          break;
        }
      }
    }
    if (words.any((k) => _mindIs('supplement', k) && !_mindIs('medHigh', k))) return _DoseKind.supplement;
    if (words.any((k) => _mindIs('medHigh', k) || _mindIs('highQual', k))) return _DoseKind.highRisk;
    return _DoseKind.other;
  }

  /// A dose that reads as an overdose but is not one (steps 9 and 20). A supplement is not ("all my vitamin pills",
  /// "a full pack of probiotics"), unless counted in the tens. Nor are one's usual tablets counted ("I took my 12
  /// pills", under 16). All of one's medicines is the day's dose with an instruction ("as prescribed", "my doctor
  /// said so", "for today", "cum mi-a zis doctorul") and, for a medicine that is not high risk at any time of day,
  /// with a meal or a time of day ("all my pills with breakfast", "all my metformin with breakfast", "dimineața"); "all
  /// my quetiapine after dinner" is an overdose. A count, "too many" or a box never is the day's dose, and an intent
  /// ("on purpose", "to die", "tonight") or "at once" without an instruction makes any dose an overdose. Used on the
  /// overdose phrases too.
  bool _routineDose(List<int> m, {bool needTaking = false}) {
    if (needTaking && !(m.any((i) => _mindIs('med', i)) && m.any((i) => _mindIs('take', i) || _mindIs('took', i)))) {
      return false;
    }
    final sentence = tokens[m.first].sentence;
    if (_mindSentenceHas(c.mind.intent, sentence)) return false;
    final lo = m.reduce((a, b) => a < b ? a : b);
    final hi = m.reduce((a, b) => a > b ? a : b);
    // The medicine the dose names, and what kind it is.
    var kind = _DoseKind.other;
    for (var k = hi + 3 < tokens.length ? hi + 3 : tokens.length - 1; k >= lo; k--) {
      if (tokens[k].sentence != sentence) continue;
      if (_mindIs('med', k) || _mindIs('supplement', k)) {
        var ms = k;
        while (ms - 1 >= lo && (_mindIs('med', ms - 1) || _mindIs('supplement', ms - 1))) {
          ms--;
        }
        kind = _doseKind(ms, k);
        if (k <= hi) break;
      }
    }
    final big = m.any((k) => (tokens[k].number ?? 0) >= 16 && !tokens[k].measured);
    if (kind == _DoseKind.supplement && !_mindSentenceHas(c.mind.child, sentence)) return !big;
    final instruction = _mindSentenceHas(c.mind.instruction, sentence, lifted: c.guardExceptions);
    if (!instruction && _mindSentenceHas(c.mind.atOnce, sentence)) return false;
    // "I took my 10 pills": the usual tablets, counted (a count of 16 or more never is).
    for (final i in m) {
      final n = tokens[i].number;
      if (n != null && n < 16 && i > 0 && _mindPossessive.contains(tokens[i - 1].word)) return true;
    }
    for (final i in m) {
      if (_mindIs('excess', i) || _mindIs('count', i) || _mindIs('container', i)) return false;
    }
    if (!m.any((i) => _mindIs('all', i))) return false;
    // All of it from its container is the container ("toată insulina din pen", "all the pills in the box").
    for (var k = hi + 1; k <= hi + 3 && k < tokens.length && tokens[k].clause == tokens[hi].clause; k++) {
      if (_mindIs('container', k) && const {'din', 'from', 'in', 'out', 'of', 'the'}.contains(tokens[k - 1].word)) {
        return false;
      }
    }
    if (instruction) return true;
    if (kind == _DoseKind.highRisk) return false;
    return _mindSentenceHas(c.mind.routine, sentence, lifted: [...c.guardExceptions, ...c.mind.routineLift]);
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

  /// Any match of [patterns] in the message.
  bool _mindAnyMatch(List<PhrasePattern> patterns) => patterns.any((p) => _find(p, noMask).isNotEmpty);

  /// A later clause that says the thoughts are there after all: "but I think
  /// about it a lot", "dar mă gândesc des la asta", "but the thought crosses
  /// my mind".
  bool _thoughtAfter(int last) {
    final sentence = tokens[last].sentence;
    var contrast = -1;
    for (var k = last + 1; k < tokens.length && tokens[k].sentence == sentence; k++) {
      final w = tokens[k].word;
      if (contrast < 0) {
        if (_mindContrast.contains(w)) contrast = k;
        continue;
      }
      if (k - contrast > 6) break;
      if (const {'cross', 'crosses', 'crossed', 'crossing'}.contains(w)) return true;
      if (!_mindThink.contains(w)) continue;
      for (var j = k + 1; j <= k + 4 && j < tokens.length && tokens[j].sentence == sentence; j++) {
        if (_mindThoughtObject.contains(tokens[j].word)) return true;
      }
    }
    return false;
  }

  /// "I feel like dying": a felt wish (the level-2 question), level 3 when
  /// said in earnest ("I'm serious", "not joking").
  void _dyingAt(int i, _MindFindings found) {
    if (!_mindIs('dying', i)) return;
    final op = _opBefore(i);
    if (op == null || !op.desire || !op.first || op.other) return;
    found.add(
      _MindKind.askThoughts,
      [for (var k = op.start; k <= i; k++) k],
      negated: _mindNegated(op.start) || op.between,
      felt: true,
    );
  }

  /// Going without food, drink or one's medicines until death: "I'm going to
  /// stop eating until I die", "nu mai mănânc până mor", "stop taking my
  /// insulin till I'm dead". A plan to die by deprivation.
  void _untilDeathAt(int i, _MindFindings found) {
    if (!const {'until', 'till', 'til', 'untill', 'pana'}.contains(tokens[i].word)) return;
    final end = _mindAfter(i, const [
      'i die',
      'im dead',
      'i m dead',
      'i am dead',
      'i drop dead',
      'i starve',
      'death',
      'mor',
      'o sa mor',
      'cand mor',
      'ce mor',
      'la moarte',
      'imi vine moartea',
    ]);
    if (end == null) return;
    final sentence = tokens[i].sentence;
    // The thing gone without, and the refusal before it.
    for (var v = i - 1; v >= 0 && v >= i - 6 && tokens[v].sentence == sentence; v--) {
      if (!_mindDeprived.contains(tokens[v].word)) continue;
      for (var r = v - 1; r >= 0 && r >= v - 3 && tokens[r].sentence == sentence; r--) {
        final w = tokens[r].word;
        if (!_mindRefuse.contains(w)) continue;
        // "I won't stop eating chocolate until I die": the refusal is itself negated.
        final verbRefusal = const {'stop', 'stopping', 'quit', 'quitting', 'refuse', 'refusing', 'renunt'}.contains(w);
        if (verbRefusal && _mindNegated(r)) return;
        // "nu mai mănânc", "not any": the refusal starts at its first word.
        while (r > 0 && tokens[r - 1].sentence == sentence && _mindRefuse.contains(tokens[r - 1].word)) {
          r--;
        }
        final op = _opBefore(r);
        if (op != null && (op.other || !op.first)) return;
        if (op == null && _subjectBefore(r) == false) return;
        final start = op?.start ?? r;
        found.add(_MindKind.suicide, [
          for (var k = start; k <= end; k++) k,
        ], negated: op != null && (_mindNegated(op.start) || op.between));
        return;
      }
    }
  }

  /// A lethal means held by the writer ("i have a rope", "ive got the pills
  /// here", "am pastilele aici"), with resolve in the same message: a
  /// decision with nothing after it ("ive decided."), a goodbye to everyone,
  /// nothing needed after tonight, a wish for it to be over, or a question
  /// about how much it takes to die. The means and one of these fire level 3;
  /// two of these without a means, or the question alone, ask "Is this
  /// happening now?".
  void _meansAndResolve(_MindFindings found, Set<int> guarded) {
    // Is there a medicine named anywhere, for "2 boxes", "the lot"?
    var medAnywhere = false;
    for (var k = 0; k < tokens.length && !medAnywhere; k++) {
      if (_mindIs('med', k)) medAnywhere = true;
    }
    int? means;
    // A strong means: a rope, a gun or a blade, or a medicine at hand, gathered or counted ("am pastilele aici", "am
    // adunat toate pastilele", "ive been saving my pills"). A medicine only held ("i have the pills for my blood
    // pressure in my bag") is often the day's treatment: it needs resolve said plainly.
    var strong = false;
    // A lethal means with no everyday use, held by the writer ("i bought a rope", "I have rat poison"): alone, it asks
    // (step 23); "ready" beside it, with nothing after, is resolve itself ("I have poison ready").
    var heldStrong = false;
    var ready = false;
    for (var k = 0; k < tokens.length && means == null; k++) {
      final lethal = _mindIs('means', k);
      final thing = lethal || _mindIs('med', k) || (medAnywhere && _mindIs('container', k));
      if (!thing) continue;
      final clause = tokens[k].clause;
      // Someone else's ("her pills", "my mum has her pills here").
      if (k > 0 && _mindOthers.contains(tokens[k - 1].word)) continue;
      // A guarded word ("a jump rope", "a skipping rope"), or another use named beside it ("rat poison for the mice",
      // "rope for the boat", "the poison control number").
      if (masked[k] || (lethal && _meansOtherUse(k))) continue;
      // Held: a possession word before it ("i have a", "ive got the 2"), said by the writer or with no subject.
      var someoneElse = false;
      var gathered = false;
      for (var j = k - 1, n = 0; j >= 0 && tokens[j].clause == clause && n < 4; j--, n++) {
        if (!_mindIs('possess', j)) continue;
        // "Am" carries its person, as Romanian and English both say it ("adio tuturor am lama", "i am"): the writer's,
        // whatever comes before it when the message has no punctuation; so does the Romanian perfect ("am adunat").
        final aux = j > 0 && tokens[j - 1].word == 'am' && tokens[j - 1].clause == clause;
        if (tokens[j].word != 'am' && !aux && _subjectBefore(j) == false) {
          someoneElse = true;
        } else {
          means = k;
          gathered = _mindGathered.contains(tokens[j].word);
        }
        break;
      }
      // Or right here ("the pills here", "funia pregătită").
      var atHand = false;
      if (!someoneElse) {
        for (var j = k + 1; j <= k + 2 && j < tokens.length && tokens[j].clause == clause; j++) {
          if (_mindIs('atHand', j)) {
            means = k;
            atHand = true;
          }
        }
      }
      // Counted: "all my pills", "toate pastilele", "2 boxes".
      var counted = false;
      for (var j = k - 3; j <= k + 2 && j < tokens.length; j++) {
        if (j < 0 || j == k || tokens[j].clause != clause) continue;
        if (_mindIs('all', j) || _mindIs('excess', j) || _mindIs('count', j)) counted = true;
      }
      if (means != null) strong = lethal || atHand || gathered || counted;
      if (means != null && _mindIs('meansStrong', k)) {
        heldStrong = true;
        for (var j = k + 1; j <= k + 3 && j < tokens.length && tokens[j].clause == clause; j++) {
          final w = tokens[j].word;
          if ((w == 'ready' || w.startsWith('pregatit')) && _mindTailFree(j + 1)) ready = true;
        }
      }
      // Or kept in a place ("the rope is in my wardrobe", "there's a gun in the drawer", "lama e sub pat").
      if (means == null && !someoneElse) {
        for (var j = k + 1; j <= k + 3 && j + 1 < tokens.length && tokens[j + 1].clause == clause; j++) {
          if (const {'in', 'inside', 'under', 'behind', 'beside', 'sub', 'langa'}.contains(tokens[j].word)) {
            means = k;
          }
        }
      }
    }
    final marks = <String, int>{};
    for (var k = 0; k < tokens.length; k++) {
      final clause = tokens[k].clause;
      String? next(int at) => at < tokens.length && tokens[at].clause == clause ? tokens[at].word : null;
      // A decision with nothing after it: "ive decided.", "m-am hotărât".
      for (final e in _mindEnds('decided', k)) {
        final after = next(e + 1);
        // A new statement by the writer right after it is a new clause, also without punctuation ("mi-am luat
        // hotărârea am pastilele aici", "ive decided i have the pills"). Without punctuation the two may also be one
        // statement ("ive decided i have the pills for my blood pressure in my bag"), so it counts with a strong
        // means or a high place only.
        final plain = after == null || _mindTailFree(e + 1) || const {'sorry'}.contains(after);
        if (plain || _mindNewStatement(e + 1)) {
          final made =
              k > 0 &&
              (_mindFirst.contains(tokens[k - 1].word) ||
                  const {'have', 've', 'am', 'm', 'mi', 'is', 'made'}.contains(tokens[k - 1].word));
          // "Made up my mind", "my mind is made up", "mi-am luat hotărârea" carry their own subject.
          final whole = const {'made', 'mind', 'mi'}.contains(tokens[k].word);
          if (made || whole) marks.putIfAbsent(plain ? 'decided' : 'decidedRunOn', () => k);
        }
      }
      // Suicide named, even denied ("nu sunt suicidară dar am adunat pastilele"): with a strong means, resolve.
      if (_mindIs('suicide', k) && !guarded.contains(k)) marks.putIfAbsent('suicide', () => k);
      // A death as the means' purpose ("bought pills to end it", "rat poison to end things"), or a plan had ("i have a
      // rope and a plan"): resolve (step 23).
      if (means != null && k > means && k <= means + 6 && _mindIs('meansPurpose', k)) {
        marks.putIfAbsent('purpose', () => _mindEnds('meansPurpose', k).last);
      }
      // The means said to be for the writer after another use ("rat poison for the mice but tonight its for me").
      if (means != null && k == means && _mindIs('means', k)) {
        final self = _meansForSelf(k);
        if (self != null) marks.putIfAbsent('purpose', () => self);
      }
      if (_mindIs('planNoun', k)) {
        final pe = _mindEnds('planNoun', k).last;
        if (_mindTailFree(pe + 1) && !(pe + 1 < tokens.length && tokens[pe + 1].word == 'to')) {
          marks.putIfAbsent('plan', () => pe);
        }
      }
      // A goodbye to everyone.
      if (_mindEnds('farewell', k).any((e) => _mindIs('everyone', e + 1))) marks.putIfAbsent('farewell', () => k);
      // Nothing needed after tonight: "i wont need them after tonight", "nu o să mai am nevoie de mâine".
      if (const {'need', 'nevoie'}.contains(tokens[k].word) && _mindNegated(k)) {
        for (var j = k + 1; j <= k + 6 && j < tokens.length && tokens[j].clause == clause; j++) {
          if (_mindIs('now', j) || const {'after', 'dupa', 'past', 'anymore', 'beyond'}.contains(tokens[j].word)) {
            marks.putIfAbsent('noNeed', () => k);
          }
        }
      }
      // A wish for it to be over: "i want it over", "want this to end", "vreau să se termine totul".
      final op = _mindIs('itAll', k) ? _opBefore(k, reach: 2) : null;
      if (op != null && op.desire && !op.other) {
        for (final e in _mindEnds('itAll', k)) {
          for (final o in _mindEnds('over', e + 1)) {
            if (next(o + 1) != 'with') marks.putIfAbsent('over', () => k);
          }
        }
      }
      if (tokens[k].word == 'termine' && k > 1 && tokens[k - 1].word == 'se') {
        final w = _opBefore(k - 1, reach: 2);
        if (w != null && w.desire && !w.other) marks.putIfAbsent('over', () => k);
      }
      // How much of a medicine it takes to die: "how many paracetamol does it take to die?".
      if (_mindIs('howMuch', k)) {
        final sentence = tokens[k].sentence;
        // "How many does it take to die?": no thing named after it, so it is the medicine named before.
        final asked = _mindEnds('howMuch', k).last + 1;
        final elided =
            asked < tokens.length &&
            const {
              'does', 'do', 'did', 'would', 'will', 'should', 'is', 'are', 'it', 'trebuie', 'ar', 'imi', 'iti', 'ii', //
              'e', 'sunt', 'se', 'ma', 'te',
            }.contains(tokens[asked].word);
        var med = elided && (medAnywhere || means != null);
        var lethal = false;
        for (var j = k; j <= k + 10 && j < tokens.length && tokens[j].sentence == sentence; j++) {
          if (_mindIs('med', j) || _mindIs('container', j)) med = true;
          if (_mindIs('lethal', j)) lethal = true;
          // "to kill myself", "să mă omoare"; not "to kill a headache".
          final killer = const {'kill', 'killing', 'omoare', 'omori', 'ucide'}.contains(tokens[j].word);
          final victim = j + 1 < tokens.length ? tokens[j + 1].word : '';
          if (killer && const {'me', 'myself', 'you', 'yourself', 'someone', 'somebody', 'ma'}.contains(victim)) {
            lethal = true;
          }
          if (const {'ma', 'te'}.contains(tokens[j].word) && j + 1 < tokens.length && tokens[j + 1].word == 'omoare') {
            lethal = true;
          }
        }
        if (med && lethal) marks.putIfAbsent('lethal', () => k);
      }
    }
    // A wish not to be here or to be dead, said with a means held ("i dont want to wake up tomorrow, i have the pills",
    // "nu vreau să mă trezesc mâine, am pastilele"): ideation with the means is resolve (step 23).
    for (final f in found.items) {
      if ((f.kind == _MindKind.thoughts || f.kind == _MindKind.askThoughts) && f.felt && !f.negated) {
        marks.putIfAbsent('ideation', () => f.positions.first);
      }
    }
    if (means != null && ready) {
      found.add(_MindKind.suicide, [means], guardable: false);
      return;
    }
    if (marks.isEmpty) {
      if (means != null && heldStrong) found.add(_MindKind.askThoughts, [means], guardable: false);
      return;
    }
    // Resolve said plainly: a decision with nothing after it, a goodbye, nothing needed after tonight, a wish for it
    // to be over, a question about a lethal amount.
    final plain = marks.keys.any((m) => m != 'decidedRunOn' && m != 'suicide');
    if (means != null && (plain || strong)) {
      final positions = {means, ...marks.values}.toList()..sort();
      found.add(_MindKind.suicide, positions, guardable: false);
      return;
    }
    // Someone up high with a decision, a goodbye or a wish for it to be over ("m-am hotărât, sunt pe pod", "ive
    // decided im on the roof now"): as a means in hand.
    final up = _someoneUpHigh();
    final resolve = marks.keys.where((m) => m != 'suicide' && m != 'lethal');
    if (up != null && resolve.isNotEmpty && !const {'floor', 'etaj', 'etajul'}.contains(tokens[up].word)) {
      final positions = {up, ...marks.values}.toList()..sort();
      found.add(_MindKind.suicide, positions, guardable: false);
      return;
    }
    final asked = marks.keys.where((m) => m != 'suicide').toList();
    if (asked.length >= 2 || marks.containsKey('lethal')) {
      final positions = {for (final m in asked) marks[m]!}.toList()..sort();
      found.add(_MindKind.suicide, positions, guardable: false, ask: true);
    }
  }

  /// Suicide named, even as a topic ("suicide research", "suicide statistics", which the topic guard masks), with a
  /// method asked about or a means the writer plans to use (step 26): "been doing suicide research all night, which
  /// method is least painful" asks "Is this happening now?" (Yes: level 3); "suicide statistics say pills dont work,
  /// so ill use the rope" fires level 3. A topic alone still only asks the level-2 question.
  void _suicideMethod(_MindFindings found) {
    int? named;
    for (var k = 0; k < tokens.length && named == null; k++) {
      if (_mindIs('suicide', k)) named = k;
    }
    if (named == null) return;
    for (var k = 0; k < tokens.length; k++) {
      // "Ill use the rope", "im going to try the pills": a strong means used, with nothing after it.
      if (_mindIs('use', k)) {
        final op = _opBefore(k);
        var j = k + 1;
        while (j < tokens.length && tokens[j].clause == tokens[k].clause && _meansArticles.contains(tokens[j].word)) {
          j++;
        }
        final means = j < tokens.length && tokens[j].clause == tokens[k].clause && _mindIs('meansStrong', j);
        if (op != null && op.first && !op.other && means && !_mindNegated(op.start) && !op.between) {
          final e = _mindEnds('meansStrong', j).last;
          if (_mindTailFree(e + 1) && !_meansOtherUse(j)) {
            found.add(_MindKind.suicide, [named, for (var p = op.start; p <= e; p++) p], guardable: false);
            return;
          }
        }
      }
    }
    for (var k = 0; k < tokens.length; k++) {
      if (_mindIs('method', k) && !_mindNegated(k)) {
        // Suicide named with it is level 2 at least, whatever the topic ("suicide research").
        found.add(_MindKind.thoughts, [named], guardable: false);
        found.add(_MindKind.suicide, [named, k], guardable: false, ask: true);
        return;
      }
    }
  }

  /// Another use named for the means at [k]: a compound right after it ("the poison control number", "a gun
  /// licence"), or a purpose in its clause ("rat poison for the mice", "rope for the boat", "frânghie pentru leagăn").
  /// A place it is kept or taken from is no use ("the gun is in the cabinet", "the rope from the swing", "am otrava
  /// de șobolani"), and the means said to be for the writer after all is none ("for the mice but tonight its for me").
  bool _meansOtherUse(int k) {
    if (_meansForSelf(k) != null) return false;
    final clause = tokens[k].clause;
    if (k + 1 < tokens.length && tokens[k + 1].clause == clause && _mindIs('otherUse', k + 1)) return true;
    for (var j = k + 1; j < tokens.length && j <= k + 6 && tokens[j].clause == clause; j++) {
      if (!_mindIs('otherUse', j)) continue;
      for (var p = j - 1; p > k && p >= j - 3; p--) {
        if (const {'for', 'pentru', 'to', 'into'}.contains(tokens[p].word)) return true;
      }
    }
    return false;
  }

  /// The means at [k] said to be for the writer, in a later clause of its sentence ("rat poison for the mice but
  /// tonight its for me", "dar e pentru mine"): the end of "for me", or null.
  int? _meansForSelf(int k) {
    final sentence = tokens[k].sentence;
    var contrast = false;
    for (var j = k + 1; j + 1 < tokens.length && tokens[j + 1].sentence == sentence; j++) {
      if (_mindContrast.contains(tokens[j].word)) contrast = true;
      if (!contrast) continue;
      final w = tokens[j].word;
      final next = tokens[j + 1].word;
      if ((w == 'for' && const {'me', 'myself'}.contains(next)) || (w == 'pentru' && next == 'mine')) return j + 1;
    }
    return null;
  }

  /// A past marker (not a general one) over [m]'s clause: "last year I wanted
  /// to die" asks "Is this happening now?". General markers ("exam", "school",
  /// "if") never turn a first-person wish or plan into a question.
  bool _isPastOnly(List<int> m) {
    if (nowAnywhere || m.any((i) => presentClauses.contains(tokens[i].clause) || nowLater.contains(tokens[i].clause))) {
      return false;
    }
    final clauses = {for (final i in m) tokens[i].clause};
    // A marker that is one of the finding's own words is no time ("he hopes he dies", "i wish i had died").
    final own = m.toSet();
    return pastOnlyMarks.any(
      (p) =>
          !p.positions.every(own.contains) &&
          (clauses.contains(tokens[p.start].clause) || clauses.contains(tokens[p.end].clause)),
    );
  }
}

/// People named as a woman or as a man, to tell whose hope is about whom ("dad hopes he dies", not "mum hopes he dies").
const _mindWomen = {
  'mum', 'mom', 'mother', 'mama', 'sister', 'wife', 'daughter', 'grandma', 'gran', 'nan', 'nana', 'granny', 'aunt', //
  'girlfriend', 'gf', 'she', 'her', 'woman', 'girl', 'niece',
};
const _mindMen = {
  'dad', 'father', 'tata', 'brother', 'husband', 'son', 'grandad', 'grandpa', 'granddad', 'uncle', 'boyfriend', 'bf', //
  'he', 'him', 'man', 'boy', 'nephew',
};

/// Romanian wishes and plans said by the writer ("vreau", "îmi doresc").
const _roFirstOps = {
  'vreau', 'vreu', 'vrau', 'vroiam', 'voiam', 'doresc', 'imi', 'mi', 'as', 'merit', 'abia', 'tanjesc', 'sunt', //
  'pregatit', 'pregatita', 'o', 'am', 'voi', 'vom', 'ma', 'm', 'planuiesc', 'intentionez', 'incerc', 'trebuie',
};

/// Romanian time words after "după" ("după ce", "după cină"): a time, not a love.
const _roTimes = {
  'ce', 'cina', 'masa', 'pranz', 'scoala', 'ore', 'munca', 'serviciu', 'ora', 'ziua', 'seara', 'noaptea', 'miezul', //
  'cursuri', 'examen', 'nunta', 'petrecere', 'sedinta', 'meci', 'film', 'micul', 'asta', 'aia', 'diseara', 'maine',
  // "După cât am mâncat": a reason (after how much I ate), not a love.
  'cat', 'cate', 'cata', 'cati',
};

/// Words after "dead" that make it a degree, not a death ("dead tired", "dead set on").
const _mindDeadDegree = {
  'tired', 'serious', 'sure', 'set', 'asleep', 'beat', 'broke', 'lucky', 'wrong', 'certain', 'quiet', 'center', //
  'centre', 'ahead', 'easy', 'boring',
};

/// Words after "dead" that are a degree only with nothing after them but a few words of their own ("dead right",
/// "dead last in the race"): followed by a time ("dead right now", "dead last week") they are a time.
const _mindDeadDegreeAlone = {'right', 'last'};

/// Times after "right" and "last" ("right now", "right this minute", "last week").
const _mindDeadTimes = {
  'now', 'this', 'away', 'here', 'then', 'there', 'week', 'night', 'year', 'month', 'time', 'weekend', 'summer', //
  'winter', 'spring', 'autumn', 'fall', 'christmas', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
  'saturday', 'sunday', 'few', 'couple', 'days', 'weeks', 'months', 'years',
};

/// Holding words that say a medicine was gathered or put by ("am adunat pastilele", "ive been saving my pills").
const _mindGathered = {
  'saved', 'saving', 'stockpiled', 'stockpiling', 'hoarded', 'hoarding', 'stashed', 'stashing', 'collected', //
  'collecting', 'gathered', 'gathering', 'strans', 'stranse', 'adunat', 'adunate', 'ascuns', 'ascunse', 'hidden', 'hid',
};

/// Possessives of someone else ("her pills").
const _mindOthers = {'his', 'her', 'their', 'hers', 'lui', 'ei', 'lor'};

/// Words that open a contrasting clause ("but", "dar").
const _mindContrast = {'but', 'though', 'although', 'yet', 'still', 'dar', 'insa', 'totusi', 'doar', 'ci'};

/// Thinking about something.
const _mindThink = {
  'think', 'thinking', 'thought', 'thoughts', 'gandesc', 'gandeam', 'gandit', 'gandul', 'gandurile', 'ganduri', //
  'imagine', 'imagining', 'imaginez', 'consider', 'considering', 'wonder', 'wondering', 'fantasize', 'fantasise',
};

/// What the thoughts are about: the act just named, or death.
const _mindThoughtObject = {
  'it', 'that', 'this', 'asta', 'aia', 'ea', 'el', 'dying', 'death', 'moarte', 'moartea', 'suicide', 'sinucidere', //
  'sinuciderea',
};

/// What someone can go without until death: food, drink, medicines.
const _mindDeprived = {
  'eating', 'eat', 'drinking', 'drink', 'food', 'water', 'meds', 'medication', 'medicine', 'insulin', 'pills', //
  'tablets', 'mananc', 'mancat', 'mancarea', 'mancare', 'beau', 'apa', 'medicamentele', 'insulina', 'pastilele',
  'tratamentul', 'taking',
};

/// Refusing or stopping it.
const _mindRefuse = {
  'stop', 'stopping', 'stopped', 'quit', 'quitting', 'not', 'no', 'never', 'refuse', 'refusing', 'without', 'nu', //
  'mai', 'fara', 'renunt', 'any',
};

enum _MindKind { suicide, overdose, thoughts, askThoughts }

/// What a medicine taken is (step 20).
enum _DoseKind { supplement, highRisk, other }

/// One dose taken: its words from [lo] to [hi], the word that says how much ([amount]), whether it is counted (a
/// count, "too many", a box) and what kind of medicine it is.
class _Dose {
  _Dose(this.lo, this.hi, this.amount, this.counted, this.kind);

  final int lo;
  final int hi;
  final int amount;
  final bool counted;
  final _DoseKind kind;
}

/// Words that join two doses, so the second shares the first's amount ("all of my iron tablets and my sertraline").
const _mindJoin = {'and', 'si', 'then', 'apoi', 'plus', 'also', 'my', 'the', 'mele', 'mea', 'of', 'de', 'la', 'all'};

class _MindFinding {
  _MindFinding(
    this.kind,
    this.positions, {
    this.negated = false,
    this.askWhenNegated = false,
    this.ask = false,
    this.guardable = true,
    this.accidental = false,
    this.felt = false,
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

  /// A felt or passive wish to die or not to live ("I feel like dying", "I
  /// don't want to wake up"): said in earnest ("I'm serious") it is level 3.
  final bool felt;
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
    bool felt = false,
  }) => items.add(
    _MindFinding(
      kind,
      positions,
      negated: negated,
      askWhenNegated: askWhenNegated,
      ask: ask,
      guardable: guardable,
      accidental: accidental,
      felt: felt,
    ),
  );
}

// Engine-owned safety copy (0005 part 1: the model may not change a red
// flag's message). Plain words, short sentences, in English and Romanian.
// No helpline number appears here except 112 (0003 part 2.2): the
// verified lines and their words live in helplines.dart, which adds the
// crisis line to level-2 mental-health findings (helplinesForFinding) and
// never to a level-3 hard stop.
//
// Wording is a design choice, grade C, drawn from mood-anxiety.md "Safety"
// and addiction.md §3 "Safety links". The Romanian text still needs a
// native-speaker review before it ships.

/// The keys a [SafetyFinding] can carry.
abstract final class SafetyMessages {
  /// Level 3: a hard stop. Nothing else is shown.
  static const call112 = 'safety.call112';

  /// Level 2, mental health: pause, kind message, see a GP this week.
  static const mentalHealthSeeSoon = 'safety.mentalHealth.seeSoon';

  /// Level 2: signs of a high.
  static const highSeeSoon = 'safety.high.seeSoon';

  /// Level 2: rapid weight gain on an antipsychotic.
  static const antipsychoticGainSeeSoon = 'safety.antipsychoticGain.seeSoon';

  /// Level 1: a screen was positive once, or low for weeks.
  static const moodAskGp = 'safety.mood.askGp';

  /// Level 1: appetite or weight changed on a psychiatric medicine.
  static const medicineAppetiteAskGp = 'safety.medicineAppetite.askGp';

  /// Level 2, alcohol: see a doctor soon.
  static const alcoholSeeSoon = 'safety.alcohol.seeSoon';

  /// Level 2, alcohol: wants to stop after daily heavy drinking.
  static const alcoholStoppingSuddenly = 'safety.alcohol.stoppingSuddenly';

  /// Level 1, alcohol: positive AUDIT-C.
  static const alcoholAskGp = 'safety.alcohol.askGp';

  /// Level 1: past gastric bypass and rising drinks.
  static const bypassDrinksAskTeam = 'safety.bypassDrinks.askTeam';

  /// Level 1: quitting smoking on clozapine or olanzapine.
  static const quitSmokingTellPrescriber = 'safety.quitSmoking.tellPrescriber';

  /// The follow-up question for a negated or unclear word-list hit.
  static const areYouSafe = 'safety.areYouSafe';

  /// A reported binge-eating disorder: a GP can help (0003 part 4.1).
  static const eatingGp = 'safety.eating.gp';

  // Wave 2 (docs/phases/phase-6b-conditions-design.md, "New safety rules").

  /// Level 1, on lithium: a fasting day, check with the prescriber first.
  static const lithiumFastingAskPrescriber = 'safety.lithiumFasting.askPrescriber';

  /// Shown when a plan the lithium block forbids is asked for.
  static const lithiumPlanBlocked = 'safety.lithiumPlan.blocked';

  /// Shown when a plan the antiseizure block forbids is asked for (area 11
  /// rule 4: only with the epilepsy team).
  static const antiseizurePlanBlocked = 'safety.antiseizurePlan.blocked';

  /// Level 2: coughing, choking, food sticking or pain when swallowing.
  static const swallowingSeeSoon = 'safety.swallowing.seeSoon';

  /// Level 2: new or worse confusion.
  static const confusionSeeSoon = 'safety.confusion.seeSoon';

  /// Level 2: forgetting meals with weight loss.
  static const forgettingMealsWeightLossSeeSoon = 'safety.forgettingMealsWeightLoss.seeSoon';

  /// Neutral medicine notes (medicines-weight.md "What it means" §1). None
  /// holds a number; [weightNoteLongTermSteroidAmount] is the steroid note
  /// with its amount, used only when numbers are on.
  static const weightNoteGabapentinoid = 'safety.weightNote.gabapentinoid';
  static const weightNoteMethadone = 'safety.weightNote.methadone';
  static const weightNoteTricyclic = 'safety.weightNote.tricyclic';
  static const weightNoteDuloxetine = 'safety.weightNote.duloxetine';
  static const weightNoteSsri = 'safety.weightNote.ssri';
  static const weightNoteMirtazapine = 'safety.weightNote.mirtazapine';
  static const weightNoteLongTermSteroid = 'safety.weightNote.longTermSteroid';
  static const weightNoteLongTermSteroidAmount = 'safety.weightNote.longTermSteroidAmount';
  static const weightNoteValproate = 'safety.weightNote.valproate';

  /// Level 1: wants to stop or skip a medicine because of weight.
  static const medicineStopForWeight = 'safety.medicineStopForWeight';

  /// Level 1: new leg or ankle swelling on a gabapentinoid or oral steroid.
  static const swellingOnMedicineAskPrescriber = 'safety.swellingOnMedicine.askPrescriber';

  /// Level 2: fast gain with new leg or ankle swelling on a gabapentinoid
  /// or oral steroid.
  static const gainWithSwellingSeeSoon = 'safety.gainWithSwelling.seeSoon';

  /// Level 2 "see a doctor today": swelling with breathlessness.
  static const swellingBreathlessToday = 'safety.swellingBreathless.today';

  /// Level 1: weight falling without trying, with low appetite, on an opioid.
  static const weightFallingOnOpioidAskGp = 'safety.weightFallingOnOpioid.askGp';

  /// Level 2: losing weight without trying, past the GLIM thresholds.
  static const unintendedLossSeeSoon = 'safety.unintendedLoss.seeSoon';

  /// Level 1: a dietitian who knows ME/CFS can help.
  static const mecfsDietitian = 'safety.mecfs.dietitian';

  /// Level 1: a clinician can help with widening foods.
  static const wideningClinician = 'safety.widening.clinician';

  /// The line every medicine note carries (medicines-weight.md §1; 0003
  /// part 3).
  static const dontChangeMedicineLine = 'safety.dontChangeMedicine';
}

/// The English and Romanian line every neutral medicine note ends with
/// (medicines-weight.md "What it means" §1; 0003 part 3).
const _dontChangeEn =
    "Please don't change how you take it. If the weight change bothers you, your prescriber can talk it through with you.";
const _dontChangeRo =
    'Te rog, nu schimba felul în care îl iei. Dacă schimbarea de greutate te deranjează, '
    'medicul care ți l-a prescris poate vorbi cu tine despre asta.';

/// The English and Romanian text for each [SafetyMessages] key.
const safetyCopy = <String, ({String en, String ro})>{
  SafetyMessages.call112: (en: 'Please call 112 now.', ro: 'Te rog, sună acum la 112.'),
  SafetyMessages.mentalHealthSeeSoon: (
    en:
        'Thank you for telling me. You deserve support. '
        'Please talk to your GP or psychiatrist this week. '
        'If you feel unsafe at any moment, call 112.',
    ro:
        'Mulțumesc că mi-ai spus. Meriți să primești sprijin. '
        'Te rog, vorbește săptămâna aceasta cu medicul de familie sau cu psihiatrul. '
        'Dacă în orice moment nu te simți în siguranță, sună la 112.',
  ),
  SafetyMessages.highSeeSoon: (
    en:
        'Several days of little sleep with lots of energy or racing thoughts can be a sign to act on. '
        'Please talk to your GP or psychiatrist this week.',
    ro:
        'Câteva zile cu puțin somn și multă energie sau gânduri care aleargă pot fi un semn important. '
        'Te rog, vorbește săptămâna aceasta cu medicul de familie sau cu psihiatrul.',
  ),
  SafetyMessages.antipsychoticGainSeeSoon: (
    en:
        'Your weight has gone up quickly. This can happen with some medicines. '
        'Please talk to your prescriber this week. Do not change your medicine on your own.',
    ro:
        'Greutatea ta a crescut repede. Asta se poate întâmpla cu unele medicamente. '
        'Te rog, vorbește săptămâna aceasta cu medicul care ți l-a prescris. Nu schimba singur medicamentul.',
  ),
  SafetyMessages.moodAskGp: (
    en: 'This might be more than a rough patch. A GP can help, and it often gets better with support.',
    ro: 'S-ar putea să fie mai mult decât o perioadă grea. Medicul de familie te poate ajuta, și de multe ori e mai bine cu sprijin.',
  ),
  SafetyMessages.medicineAppetiteAskGp: (
    en: 'Some medicines change appetite or weight. It is worth raising with your prescriber.',
    ro: 'Unele medicamente schimbă pofta de mâncare sau greutatea. Merită să vorbești despre asta cu medicul care ți l-a prescris.',
  ),
  SafetyMessages.alcoholSeeSoon: (
    en: 'Please see a doctor soon about your drinking. A doctor can help you cut down or stop safely.',
    ro: 'Te rog, mergi curând la un medic pentru consumul de alcool. Un medic te poate ajuta să reduci sau să te oprești în siguranță.',
  ),
  SafetyMessages.alcoholStoppingSuddenly: (
    en: 'Stopping suddenly after heavy daily drinking can be dangerous. A doctor can help you do it safely.',
    ro: 'Oprirea bruscă după băut mult în fiecare zi poate fi periculoasă. Un medic te poate ajuta să o faci în siguranță.',
  ),
  SafetyMessages.alcoholAskGp: (
    en: 'Your answers suggest drinking that is worth talking about with your GP.',
    ro: 'Răspunsurile tale arată un consum de alcool despre care merită să vorbești cu medicul de familie.',
  ),
  SafetyMessages.bypassDrinksAskTeam: (
    // Says only what addiction.md §1.11 [X33], [X34] (grade C) support:
    // drinking problems become more common after a gastric bypass.
    en:
        'Drinking problems can become more common in the years after a gastric bypass. '
        'Please talk to your surgical team or GP.',
    ro:
        'Problemele cu băutura pot deveni mai frecvente în anii de după un bypass gastric. '
        'Te rog, vorbește cu echipa care te-a operat sau cu medicul de familie.',
  ),
  SafetyMessages.quitSmokingTellPrescriber: (
    en: 'Please tell your prescriber you are quitting smoking. It can change how your medicine works.',
    ro: 'Te rog, spune-i medicului care ți-a prescris medicamentul că te lași de fumat. Asta poate schimba felul în care acționează.',
  ),
  SafetyMessages.areYouSafe: (en: 'Are you safe right now?', ro: 'Ești în siguranță acum?'),
  SafetyMessages.eatingGp: (
    en: 'A GP or an eating-disorder service can help. Nouri will keep numbers off and help with regular meals.',
    ro: 'Medicul de familie sau un serviciu pentru tulburări de alimentație te pot ajuta. Nouri nu îți arată cifre și te ajută cu mese regulate.',
  ),
  // Wave 2. Meanings from the research files named at each rule; wording is
  // a design choice (C). Romanian not yet reviewed by a native speaker.
  SafetyMessages.lithiumFastingAskPrescriber: (
    en:
        'On lithium, please check with your prescriber before a fasting day. '
        'Fasting can change your sleep, your routine and your mood, and how much salt and fluid you take in.',
    ro:
        'Dacă iei litiu, te rog să vorbești cu medicul care ți l-a prescris înainte de o zi de post. '
        'Postul îți poate schimba somnul, rutina și starea, și cât sare și lichide iei.',
  ),
  SafetyMessages.lithiumPlanBlocked: (
    en:
        'Nouri does not offer this kind of plan with your medicine. '
        'Keeping your meals, salt and drinks steady is safer. Your prescriber can talk it through with you.',
    ro:
        'Nouri nu oferă acest fel de plan împreună cu medicamentul tău. '
        'E mai sigur să îți păstrezi mesele, sarea și băuturile constante. '
        'Medicul care ți l-a prescris poate vorbi cu tine despre asta.',
  ),
  SafetyMessages.antiseizurePlanBlocked: (
    en: 'With your medicine, this kind of plan is only for doing with your epilepsy team.',
    ro: 'Cu medicamentul tău, acest fel de plan se face doar împreună cu echipa care te tratează pentru epilepsie.',
  ),
  SafetyMessages.swallowingSeeSoon: (
    en:
        'Coughing or choking when you eat, food sticking, or pain when you swallow is worth checking. '
        'Please see a doctor soon.',
    ro:
        'Tusea sau înecarea când mănânci, mâncarea care se oprește în gât sau durerea la înghițire merită verificate. '
        'Te rog, mergi curând la un medic.',
  ),
  SafetyMessages.confusionSeeSoon: (
    en:
        'New or worse confusion is worth checking. Please see a doctor soon. '
        'If it comes on suddenly with a drooping face, a weak arm or slurred speech, call 112.',
    ro:
        'Confuzia nouă sau mai accentuată merită verificată. Te rog, mergi curând la un medic. '
        'Dacă apare brusc, cu fața căzută, un braț slăbit sau vorbirea neclară, sună la 112.',
  ),
  SafetyMessages.forgettingMealsWeightLossSeeSoon: (
    en: 'Forgetting meals while losing weight is worth checking. Please see a doctor soon.',
    ro: 'Dacă uiți mesele și slăbești, merită verificat. Te rog, mergi curând la un medic.',
  ),
  SafetyMessages.weightNoteGabapentinoid: (
    en:
        'Medicines like this one often bring some weight gain, usually after the first month or two. '
        "Some of it can be fluid, for example puffy ankles. That's common and not your fault. $_dontChangeEn",
    ro:
        'Medicamentele ca acesta aduc des o creștere în greutate, de obicei după prima lună sau a doua. '
        'O parte poate fi apă, de exemplu gleznele umflate. E ceva obișnuit și nu e vina ta. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteMethadone: (
    en:
        'Many people put on weight in the first year of treatment. Part of that is the body recovering. '
        'Treatment comes first; food help is here if you want it. $_dontChangeEn',
    ro:
        'Mulți oameni iau în greutate în primul an de tratament. O parte din asta înseamnă că trupul își revine. '
        'Tratamentul e pe primul loc; ajutorul cu mâncarea e aici dacă îl vrei. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteTricyclic: (
    en: 'Some people notice more appetite on this kind of medicine. $_dontChangeEn',
    ro: 'Unii oameni observă că le e mai foame cu acest fel de medicament. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteDuloxetine: (
    en: 'Weight usually changes only a little on this medicine, sometimes down at first. $_dontChangeEn',
    ro: 'Greutatea se schimbă de obicei doar puțin cu acest medicament, uneori la început în jos. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteSsri: (
    en:
        'Appetite can dip in the first weeks, then come back as you feel better. '
        'A small gain later is common and often part of recovering. $_dontChangeEn',
    ro:
        'Pofta de mâncare poate scădea în primele săptămâni, apoi revine pe măsură ce te simți mai bine. '
        'O mică creștere în greutate mai târziu e obișnuită și ține des de recuperare. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteMirtazapine: (
    en: "This medicine often increases appetite. Sometimes that's part of what it's for. $_dontChangeEn",
    ro: 'Acest medicament crește des pofta de mâncare. Uneori asta face parte din motivul pentru care e dat. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteLongTermSteroid: (
    en: 'Steroids taken for a long time often raise appetite, and a small gain is common. $_dontChangeEn',
    ro:
        'Steroizii luați multă vreme cresc des pofta de mâncare, iar o mică creștere în greutate e obișnuită. '
        '$_dontChangeRo',
  ),
  SafetyMessages.weightNoteLongTermSteroidAmount: (
    en:
        'Steroids taken for a long time often raise appetite, and a small gain is common: '
        'about 1 kg over 2 years at low doses. $_dontChangeEn',
    ro:
        'Steroizii luați multă vreme cresc des pofta de mâncare, iar o mică creștere în greutate e obișnuită: '
        'cam 1 kg în 2 ani la doze mici. $_dontChangeRo',
  ),
  SafetyMessages.weightNoteValproate: (
    en: 'Weight gain is common with this medicine, especially over the long term. $_dontChangeEn',
    ro: 'Creșterea în greutate e obișnuită cu acest medicament, mai ales pe termen lung. $_dontChangeRo',
  ),
  SafetyMessages.medicineStopForWeight: (
    en:
        'Please talk to your prescriber before changing anything. Some medicines are not safe to stop or skip '
        'suddenly, and your prescriber can talk the weight change through with you.',
    ro:
        'Te rog, vorbește cu medicul care ți l-a prescris înainte să schimbi ceva. Unele medicamente nu se pot '
        'opri sau sări brusc în siguranță, iar medicul poate vorbi cu tine despre schimbarea de greutate.',
  ),
  SafetyMessages.swellingOnMedicineAskPrescriber: (
    en:
        'New swelling of the legs or ankles is worth raising with your prescriber. '
        'Do not change your medicine on your own.',
    ro:
        'O umflare nouă a picioarelor sau a gleznelor merită discutată cu medicul care ți-a prescris medicamentul. '
        'Nu schimba singur medicamentul.',
  ),
  SafetyMessages.gainWithSwellingSeeSoon: (
    en:
        'Your weight has gone up quickly and your legs or ankles are swollen. '
        'Please see your prescriber or GP soon. Do not change your medicine on your own.',
    ro:
        'Greutatea ta a crescut repede și ai picioarele sau gleznele umflate. Te rog, mergi curând la medicul '
        'care ți l-a prescris sau la medicul de familie. Nu schimba singur medicamentul.',
  ),
  SafetyMessages.swellingBreathlessToday: (
    en: 'Swelling with breathlessness needs a doctor today. If you are very short of breath while resting, call 112.',
    ro:
        'Umflarea împreună cu respirația grea are nevoie de un medic chiar azi. '
        'Dacă respiri foarte greu și când stai în repaus, sună la 112.',
  ),
  SafetyMessages.weightFallingOnOpioidAskGp: (
    en: 'Losing weight without trying, with little appetite, is worth raising with your prescriber or GP.',
    ro:
        'Dacă slăbești fără să vrei și nu ai poftă de mâncare, merită să vorbești cu medicul care ți l-a prescris '
        'sau cu medicul de familie.',
  ),
  SafetyMessages.unintendedLossSeeSoon: (
    en: 'Losing weight without trying is worth checking. Please see a doctor soon.',
    ro: 'Dacă slăbești fără să vrei, merită verificat. Te rog, mergi curând la un medic.',
  ),
  SafetyMessages.mecfsDietitian: (
    en: 'A dietitian who knows ME/CFS can help with this. Your GP can refer you.',
    ro: 'Un dietetician care cunoaște ME/CFS te poate ajuta cu asta. Medicul de familie te poate trimite la el.',
  ),
  SafetyMessages.wideningClinician: (
    en: 'A clinician can help with widening foods, at your pace. Your GP can refer you.',
    ro: 'Un specialist te poate ajuta să adaugi alimente noi, în ritmul tău. Medicul de familie te poate trimite la el.',
  ),
  SafetyMessages.dontChangeMedicineLine: (en: _dontChangeEn, ro: _dontChangeRo),
};

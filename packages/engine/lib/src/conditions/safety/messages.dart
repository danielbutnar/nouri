// Engine-owned safety copy (0005 part 1: the model may not change a red
// flag's message). Plain words, short sentences, in English and Romanian.
// No helpline number appears here except 112 (0003 part 2.2): a crisis
// line is named only once a person has phoned it (helplines.dart).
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
}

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
};

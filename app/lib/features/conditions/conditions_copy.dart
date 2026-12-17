// Words for the condition approach screens, in English and Romanian.
//
// Plain, short sentences that name what the person told Nouri, never a
// label Nouri gives (0003: Nouri never diagnoses; 0015 decision 2). The
// person stays in control: every change is theirs to keep or switch off
// (research/behaviour/conditions/other-and-model.md [O20], grade A for
// psychotherapy; README §7). Each change says why it is there ("because you
// told Nouri about …"), which gives a sense of control ([O24], grade C).
// Romanian uses comma-below ș and ț and still needs a native speaker's
// review, like the engine's approach copy.
import 'package:engine/engine.dart';

import '../chat_me/me_state.dart';

/// One piece of copy in both languages.
typedef Words = ({String en, String ro});

extension WordsIn on Words {
  String of(Language language) => language == Language.romanian ? ro : en;
}

abstract final class ConditionsCopy {
  static const group = (en: 'Adapted to you', ro: 'Adaptat pentru tine');
  static const title = (en: 'How Nouri adapts to you', ro: 'Cum se adaptează Nouri pentru tine');
  static const eyebrow = (en: 'Me', ro: 'Eu');
  static const nothingOn = (
    en: 'Nothing on yet. See what could change',
    ro: 'Nimic pornit încă. Vezi ce s-ar putea schimba',
  );

  static Words onFor(List<String> en, List<String> ro) =>
      (en: 'On for ${_join(en, 'and')}', ro: 'Pornit pentru ${_join(ro, 'și')}');

  static const intro = (
    en: 'You told Nouri about these. Each change is yours to keep or switch off. Nouri never switches one on by itself.',
    ro: 'I-ai spus lui Nouri despre acestea. Fiecare schimbare e a ta: o păstrezi sau o oprești. Nouri nu pornește nimic singur.',
  );
  static const activeGroup = (en: 'Adjusting now', ro: 'Se adaptează acum');
  static const availableGroup = (en: 'You can also choose', ro: 'Mai poți alege');

  static Words available(String en, String ro) => (
    en: 'You told Nouri about $en. See what Nouri could change.',
    ro: 'I-ai spus lui Nouri despre $ro. Vezi ce ar putea schimba Nouri.',
  );
  static const seeChanges = (en: 'See the changes', ro: 'Vezi schimbările');
  static const approachOn = (en: 'On', ro: 'Pornit');

  static Words because(String en, String ro) =>
      (en: 'Because you told Nouri about $en', ro: 'Pentru că i-ai spus lui Nouri despre $ro');

  static Words switchedOff(String en, String ro) =>
      (en: 'Switched off. Nouri works as before for $en.', ro: 'Oprit. Pentru $ro, Nouri lucrează ca înainte.');
  static const changeOff = (
    en: 'Switched off. You can switch it back on here.',
    ro: 'Oprit. Îl poți porni din nou aici.',
  );
  static const changeOn = (en: 'Switched on.', ro: 'Pornit.');

  // Where a change stands.
  static const inUse = (en: 'In use now', ro: 'Folosit acum');
  static const onWhenFits = (
    en: 'On. Used when your answers fit',
    ro: 'Pornit. Folosit când se potrivește cu răspunsurile tale',
  );
  static const heldBack = (
    en: 'On, but held back for now: a low period or a safety rule comes first',
    ro: 'Pornit, dar limitat deocamdată: o perioadă mai grea sau o regulă de siguranță are prioritate',
  );
  static const off = (en: 'Off', ro: 'Oprit');
  static const offByDefault = (en: 'Off unless you switch it on', ro: 'Oprit, dacă nu îl pornești tu');
  static const fixed = (en: 'Always part of this approach', ro: 'Face mereu parte din această abordare');
  // "What you told Nouri" covers the eating questions and a reported
  // binge-eating disorder alike (gates.dart), so the reason stays true when
  // the chip alone set the gate, as in setup_copy.dart's numbersLockReason
  // (0015 decision 2 and criterion 3; design choice, grade C).
  static const edGate = (
    en: 'Kept off: what you told Nouri about eating comes first',
    ro: 'Rămâne oprit: ce i-ai spus lui Nouri despre mâncare are prioritate',
  );

  // A safety rule settles the change (settledBySafety; 0003 part 7: a
  // level-1 rule outranks any approach; 0015 decision 2 and criterion 3;
  // design choice, grade C).
  static const safetyOn = (
    en: 'In use now: a safety rule asks for it',
    ro: 'Folosit acum: o regulă de siguranță o cere',
  );
  static const safetyOff = (
    en: 'Kept off: a safety rule comes first',
    ro: 'Rămâne oprit: o regulă de siguranță are prioritate',
  );

  /// The alcohol goal when alcohol must be zero ([ZeroAlcohol]: 0003 part 5
  /// for pregnancy and breastfeeding; area 01 rule 12, via addiction.md
  /// "Already covered", for under 18 and liver disease, applied as a
  /// tightening).
  static Words zeroAlcohol(ZeroAlcohol reason) {
    final (en, ro) = switch (reason) {
      ZeroAlcohol.pregnancy => ('in pregnancy', 'în sarcină'),
      ZeroAlcohol.breastfeeding => ('while breastfeeding', 'cât alăptezi'),
      ZeroAlcohol.age => ('under 18', 'sub 18 ani'),
      ZeroAlcohol.liverDisease => ('with liver disease', 'cu o boală de ficat'),
    };
    return (
      en: 'Not at all. "Drink less" is not offered $en: no amount of alcohol is advised then.',
      ro: 'Deloc. „Mai puțin” nu se oferă $ro: atunci nu se recomandă deloc alcool.',
    );
  }

  static const changeAnswers = (en: 'Change your answers', ro: 'Schimbă răspunsurile');
  static const stillUseful = (en: 'Is this still useful?', ro: 'Încă te ajută?');
  static const keep = (en: 'Keep it', ro: 'Îl păstrez');
  static const switchOff = (en: 'Switch off', ro: 'Oprește');
  static const lowPeriodStill = (en: 'Is this still a low period?', ro: 'Încă treci printr-o perioadă mai grea?');
  static const yesStill = (en: 'Yes, still', ro: 'Da, încă');
  static const hasPassed = (en: 'No, it has passed', ro: 'Nu, a trecut');
  static const lowPeriodEnded = (
    en: 'The low period ended, as you did not answer for a week. Mark a new one any time under Change your answers.',
    ro: 'Perioada mai grea s-a încheiat, pentru că nu ai răspuns o săptămână. Poți marca alta oricând, la Schimbă răspunsurile.',
  );
  static const ok = (en: 'OK', ro: 'OK');

  /// The only number Nouri shows until each helpline is phoned (0003 part
  /// 2.2). [number] comes from the engine's shippable lines.
  static Words safety(String number) => (
    en: 'Safety messages work the same with every approach. In an emergency, call $number.',
    ro: 'Mesajele de siguranță funcționează la fel cu orice abordare. În caz de urgență, sună la $number.',
  );

  static const testBuild = (
    en: 'Test build. This is not in the family app until its safety checks are ready.',
    ro: 'Versiune de test. Nu apare în aplicația pentru familie până nu sunt gata verificările de siguranță.',
  );

  // The preview.
  static Words previewIntro(String en, String ro) => (
    en:
        'Because you told Nouri about $en, here is what Nouri can change. Keep, change or switch off each one, then '
        'start. No proof is needed.',
    ro:
        'Pentru că i-ai spus lui Nouri despre $ro, iată ce poate schimba Nouri. Păstrează, schimbă sau oprește '
        'fiecare lucru, apoi începe. Nu e nevoie de nicio dovadă.',
  );
  static const questionsGroup = (en: 'A few questions', ro: 'Câteva întrebări');
  static const questionsNote = (
    en: 'Answer what you like. You can change it later.',
    ro: 'Răspunde la ce vrei. Poți schimba mai târziu.',
  );
  static const changesGroup = (en: 'What changes', ro: 'Ce se schimbă');
  static const notWithAnswers = (
    en: 'Not used with your answers above',
    ro: 'Nu se folosește cu răspunsurile de mai sus',
  );
  static const start = (en: 'Start', ro: 'Începe');
  static const save = (en: 'Save', ro: 'Salvează');
  static const notNow = (en: 'Not now', ro: 'Nu acum');
  static Words started(String en, String ro) => (
    en: 'Nouri now adapts to $en. Change it any time.',
    ro: 'Nouri se adaptează acum pentru $ro. Poți schimba oricând.',
  );
  static const saved = (en: 'Saved.', ro: 'Salvat.');

  // Answers.
  static const yes = (en: 'Yes', ro: 'Da');
  static const no = (en: 'No', ro: 'Nu');
  static const notSet = (en: 'Not set', ro: 'Nesetat');
  static const notSure = (en: 'Not sure yet', ro: 'Nu știu încă');
  static const startsAt = (en: 'Starts working', ro: 'Începe să acționeze');
  static const wearsOff = (en: 'Wears off', ro: 'Trece efectul');
  static const earlier = (en: 'Earlier', ro: 'Mai devreme');
  static const later = (en: 'Later', ro: 'Mai târziu');
  static const quitDate = (en: 'Quit date', ro: 'Data');

  static const appetite = {
    Appetite.less: (en: 'Less', ro: 'Mai puțină'),
    Appetite.more: (en: 'More', ro: 'Mai multă'),
    Appetite.same: (en: 'The same', ro: 'La fel'),
  };
  static const alcoholGoal = {
    AlcoholGoal.drinkLess: (en: 'Drink less', ro: 'Mai puțin'),
    AlcoholGoal.notAtAll: (en: 'Not at all', ro: 'Deloc'),
  };
}

String _join(List<String> items, String and) =>
    items.length < 2 ? items.join() : '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';

/// An approach's name as a heading: "ADHD", "Depression", "Binge eating".
String headingName(String name) => name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

/// "08:30" for minutes after midnight.
String clockTime(int minutes) {
  final m = minutes % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

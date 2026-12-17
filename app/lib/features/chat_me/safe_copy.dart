// The Safe screen's words and its note sheet's, in the emergency's language
// (audit pre-pass B6) and, in Romanian, the person's form of address (tu or
// dumneavoastră, Me › Language). Every Romanian string here: native review
// pending.
//
// What the first row says depends on what is really paused (audit pre-pass
// BPS-3): after a part 2.1 emergency (0003) the pause of reminders,
// welcome-back messages and goals has no end date and only the person ends
// it, in Me › Reminder times and pauses ("I'm OK now",
// SafetyController.endPause); after
// any other emergency only today is quiet (the emergency screen pauses
// today's prompts, as "Not today" does, 0012 §3).
import 'me_state.dart';

class SafeCopy {
  const SafeCopy({required this.lang, this.address = Address.informal, this.meTab = 'Me'});

  /// "ro" or "en": the emergency's own language.
  final String lang;

  /// How Nouri addresses the person in Romanian.
  final Address address;

  /// The Me tab's label as the tab bar shows it in the app's own language
  /// ("Me" or "Eu", shell/app_shell.dart), which can differ from the
  /// emergency's language.
  final String meTab;

  bool get _ro => lang == 'ro';
  bool get _formal => address == Address.formal;

  /// Romanian in the person's form of address, else English.
  String _pick(String en, {required String formal, required String informal}) =>
      _ro ? (_formal ? formal : informal) : en;

  String get headline =>
      _pick("Glad you're safe.", formal: 'Bine că sunteți în siguranță.', informal: 'Bine că ești în siguranță.');

  String get body => _pick(
    "If it comes back, call 112 straight away. It's worth telling your doctor this week, even if it has passed.",
    formal: 'Dacă revine, sunați imediat la 112. Merită să-i spuneți medicului săptămâna aceasta, chiar dacă a trecut.',
    informal: 'Dacă revine, sună imediat la 112. Merită să-i spui medicului săptămâna aceasta, chiar dacă a trecut.',
  );

  /// What is paused: today only, or (after a part 2.1 emergency, [paused])
  /// reminders, welcome-back messages and goals until the person turns them
  /// back on. The Me row ("Reminder times and pauses") and the Reminders
  /// screen are English only, so their names are quoted as they appear; the
  /// tab is named as the tab bar shows it ([meTab]).
  String quiet({required bool paused}) => paused
      ? _pick(
          'Reminders, welcome-back messages and goals stay paused until you turn them back on: '
          "$meTab › Reminder times and pauses › “I'm OK now”. Nothing to log today.",
          formal:
              'Mementourile, mesajele de revenire și obiectivele rămân oprite până le porniți din nou: '
              '$meTab › Reminder times and pauses › „I\'m OK now”. Nimic de notat azi.',
          informal:
              'Mementourile, mesajele de revenire și obiectivele rămân oprite până le pornești din nou: '
              '$meTab › Reminder times and pauses › „I\'m OK now”. Nimic de notat azi.',
        )
      : _pick(
          'No reminders until tomorrow. Nothing to log today.',
          formal: 'Niciun memento până mâine. Nimic de notat azi.',
          informal: 'Niciun memento până mâine. Nimic de notat azi.',
        );

  String ask(String? name) => name == null
      ? _pick(
          'Let someone you trust know?',
          formal: 'Să afle cineva în care aveți încredere?',
          informal: 'Să afle cineva în care ai încredere?',
        )
      : _pick('Let $name know?', formal: 'Să afle și $name?', informal: 'Să afle și $name?');

  String tell(String? name) => name == null
      ? _pick('Tell someone', formal: 'Spuneți cuiva', informal: 'Spune cuiva')
      : _pick('Tell $name', formal: 'Mesaj pentru $name', informal: 'Mesaj pentru $name');

  String told(String? name) => name == null
      ? _pick(
          'Your note is ready for you to send. Nouri sends nothing itself.',
          formal: 'Mesajul este gata să-l trimiteți. Nouri nu trimite nimic singur.',
          informal: 'Mesajul e gata să-l trimiți. Nouri nu trimite nimic singur.',
        )
      : _pick(
          'Your note to $name is ready for you to send. Nouri sends nothing itself.',
          formal: 'Mesajul pentru $name este gata să-l trimiteți. Nouri nu trimite nimic singur.',
          informal: 'Mesajul pentru $name e gata să-l trimiți. Nouri nu trimite nimic singur.',
        );

  String get kept => _pick(
    'What happened and the time are kept on this phone, so you can show your doctor.',
    formal: 'Ce s-a întâmplat și ora rămân pe acest telefon, ca să le puteți arăta medicului.',
    informal: 'Ce s-a întâmplat și ora rămân pe acest telefon, ca să le poți arăta medicului.',
  );

  String get backToToday => _pick('Back to Today', formal: 'Înapoi la Azi', informal: 'Înapoi la Azi');

  // The note sheet.

  String sheetTitle(String? name) => name == null
      ? _pick('A note to send', formal: 'Un mesaj de trimis', informal: 'Un mesaj de trimis')
      : _pick('A note for $name', formal: 'Un mesaj pentru $name', informal: 'Un mesaj pentru $name');

  String sheetSubtitle(String? name) => name == null
      ? _pick(
          'Send it to someone you trust, yourself. Nouri shares nothing.',
          formal: 'Trimiteți-l dumneavoastră cuiva în care aveți încredere. Nouri nu trimite nimic.',
          informal: 'Trimite-l tu cuiva în care ai încredere. Nouri nu trimite nimic.',
        )
      : _pick(
          'You send it yourself. Nouri shares nothing.',
          formal: 'Îl trimiteți dumneavoastră. Nouri nu trimite nimic.',
          informal: 'Îl trimiți tu. Nouri nu trimite nimic.',
        );

  String get openMessages => _pick('Open my messages', formal: 'Deschideți mesajele', informal: 'Deschide mesajele');

  String get openEmail => _pick('Open my email', formal: 'Deschideți e-mailul', informal: 'Deschide e-mailul');

  String get copyNote => _pick('Copy the note', formal: 'Copiați mesajul', informal: 'Copiază mesajul');

  String get couldNotOpen => _pick(
    "Your phone couldn't open it. Copy the note instead.",
    formal: 'Telefonul nu l-a putut deschide. Copiați mesajul.',
    informal: 'Telefonul nu l-a putut deschide. Copiază mesajul.',
  );

  String get couldNotCopy => _pick(
    "Your phone didn't allow the copy. Write the note yourself.",
    formal: 'Telefonul nu a permis copierea. Scrieți mesajul dumneavoastră.',
    informal: 'Telefonul nu a permis copierea. Scrie mesajul tu.',
  );

  String copied(String? name) => name == null
      ? _pick(
          'Copied. Paste it in a message to them.',
          formal: 'Copiat. Lipiți-l într-un mesaj.',
          informal: 'Copiat. Lipește-l într-un mesaj.',
        )
      : _pick(
          'Copied. Paste it in a message to $name.',
          formal: 'Copiat. Lipiți-l într-un mesaj pentru $name.',
          informal: 'Copiat. Lipește-l într-un mesaj pentru $name.',
        );
}

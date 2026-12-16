// Demo content for logging, from mockup A's prototype (DCLogic `vals()`):
// what the photo, voice and barcode recognisers "return", the usuals, and
// the fixed clock times of the demo day. Real recognisers and the clock
// replace it behind the same state (today_log_state.dart).
import 'package:engine/engine.dart';

/// A logged snack or small item ("Iaurt cu miere").
class LoggedItem {
  const LoggedItem({required this.name, required this.picture, required this.time});

  final String name;

  /// Illustration id, for example `iaurt`.
  final String picture;

  /// Local clock time, "HH:mm".
  final String time;

  Map<String, Object?> toJson() => {'name': name, 'picture': picture, 'time': time};

  static LoggedItem fromJson(Map<String, Object?> json) =>
      LoggedItem(name: json['name'] as String, picture: json['picture'] as String, time: json['time'] as String);
}

/// Something Nouri can add with one tap: a usual, or what a recogniser found.
class LogSuggestion {
  const LogSuggestion({required this.items, this.title = '', this.label = '', this.note = ''});

  /// What gets added, in order. The toast names the last one.
  final List<LoggedItem> items;

  /// Eyebrow over the result ("Heard you say").
  final String title;

  /// What Nouri understood ("Un iaurt și un măr").
  final String label;

  /// How it got there ("From the label, so this one is exact.").
  final String note;

  String get picture => items.first.picture;
}

/// The three quick ways to log besides the photo.
enum AddMode { say, scan, type }

abstract final class LogDemo {
  /// When the demo's lunch photo was taken and when items get added.
  static const lunchTime = '13:20';
  static const addTime = '13:40';

  /// Breakfast on the mockup's demo day: oats from the usuals (goldens and
  /// tests seed it; a real day starts empty).
  static const breakfastDishId = 'ovaz';
  static const breakfastTime = '08:10';

  /// What the photo shows: a bowl of ciorbă, about 540 ml.
  static const photoDishId = 'ciorba';
  static const photoVolumeMl = 540.0;

  /// The recogniser's best guess first, then the alternatives ("Or was it").
  /// All three are scored on the ciorbă card until the knowledge base has
  /// cards for the other two.
  static const guesses = ['Ciorbă de burtă', 'Ciorbă rădăuțeană', 'Ciorbă de perișoare'];

  /// Sides spotted next to the bowl, and whether the recogniser ticked them.
  static const sides = [
    (id: 'bread', label: 'Bread slice', name: 'bread', spotted: true),
    (id: 'pepper', label: 'Hot pepper', name: 'hot pepper', spotted: true),
    (id: 'smantana', label: 'Extra smântână', name: 'extra smântână', spotted: false),
  ];

  static const usuals = [
    LoggedItem(name: 'Iaurt cu miere', picture: 'iaurt', time: addTime),
    LoggedItem(name: 'Un măr', picture: 'mere', time: addTime),
    LoggedItem(name: 'Zacuscă pe pâine', picture: 'zacusca-paine', time: addTime),
  ];

  /// What typing starts with, so the demo has something to match.
  static const typedExample = 'omletă din 2 ouă';

  static const results = {
    AddMode.say: LogSuggestion(
      title: 'Heard you say',
      label: 'Un iaurt și un măr',
      note: 'Two items. Nouri splits them into two cards.',
      items: [
        LoggedItem(name: 'Iaurt', picture: 'iaurt', time: addTime),
        LoggedItem(name: 'Un măr', picture: 'mere', time: addTime),
      ],
    ),
    AddMode.scan: LogSuggestion(
      title: 'Barcode found',
      label: 'Iaurt grecesc 2%, 150 g cup',
      note: 'From the label, so this one is exact.',
      items: [LoggedItem(name: 'Iaurt grecesc, 150 g', picture: 'iaurt', time: addTime)],
    ),
    AddMode.type: LogSuggestion(
      title: 'Best match',
      label: 'Omletă cu legume, 2 eggs',
      note: 'Matched from your own recipes.',
      items: [LoggedItem(name: 'Omletă, 2 eggs', picture: 'omleta-legume', time: addTime)],
    ),
  };

  /// The week so far, Thursday to today: true is a good day, false is not,
  /// null is still open.
  static const week = <bool?>[true, true, false, true, true, true, null];

  /// Activity from Garmin (0011: shown only when connected).
  static const steps = '6 240';
  static const activityNote = '42 min walk. From Garmin, synced 12:55.';

  /// Glasses (250 ml) already drunk on the mockup's demo day (goldens and
  /// tests seed it; a real day starts at 0). The range is the engine's
  /// (water_state.dart), not a fixed goal.
  static const waterStart = 5;
}

/// Mockup A's bowl names for the repository's portions.
String bowlName(Portion portion) => switch (portion.id) {
  'small' => 'Small bowl',
  'large' => 'Large bowl',
  _ => 'Usual bowl',
};

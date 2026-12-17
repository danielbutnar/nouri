// Words for the spine screens (phase 10), in English and Romanian, in the
// person's form of address (tu or dumneavoastră, 0011 #9). Wording rules:
// offers, not commands; no "should", "must", "failed" or "missed" (0012
// §5); under the gate no counts and no completeness (0012 §1). Romanian
// uses comma-below ș and ț and still needs a native speaker's review, like
// the rest of the app's Romanian copy.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat_me/me_state.dart';

/// The compile-time flag for the unfinished spine screens. Off in the
/// family build; a test build turns them on with
/// `--dart-define=NOURI_SPINE=true`. The eating log itself is always kept
/// (it is data, not a screen).
const spineDefine = bool.fromEnvironment('NOURI_SPINE');

/// The spine's words in the app's language and form of address.
final spineCopyProvider = Provider<SpineCopy>((ref) {
  final settings = ref.watch(settingsProvider);
  return SpineCopy(romanian: settings.language == Language.romanian, formal: settings.address == Address.formal);
});

/// Every spine string. [romanian] picks the language; [formal] the
/// Romanian form of address.
class SpineCopy {
  const SpineCopy({this.romanian = false, this.formal = false});

  /// English, for code that has no settings.
  static const english = SpineCopy();

  final bool romanian;
  final bool formal;

  /// [en], or Romanian in the person's form of address ([roFormal] falls
  /// back to [ro] when the words do not change).
  String _w(String en, String ro, [String? roFormal]) => romanian ? (formal ? roFormal ?? ro : ro) : en;

  // "Where you are now" (setup).

  String get whereNowTitle => _w('Where you are now', 'Unde ești acum', 'Unde vă aflați acum');
  String get optional => _w('Optional', 'Opțional');
  String get whereNowLead => _w(
    'In the past 7 days, on how many days did you have these? A rough guess is fine.',
    'În câte dintre ultimele 7 zile ai avut fiecare dintre acestea? Ajunge și o estimare.',
    'În câte dintre ultimele 7 zile ați avut fiecare dintre acestea? Ajunge și o estimare.',
  );
  String get whereNowWhy => _w(
    'Nouri starts from how you eat now, not from a diet. Your answers set where the first steps begin, and what you '
        'log over the next two weeks fills in the rest. Days only, never amounts.',
    'Nouri pornește de la cum mănânci acum, nu de la o dietă. Răspunsurile tale arată de unde încep primii pași, iar ce '
        'notezi în următoarele două săptămâni completează restul. Doar zile, niciodată cantități.',
    'Nouri pornește de la cum mâncați acum, nu de la o dietă. Răspunsurile dumneavoastră arată de unde încep primii '
        'pași, iar ce notați în următoarele două săptămâni completează restul. Doar zile, niciodată cantități.',
  );
  String get mainMealQuestion => _w(
    'Your main meal is usually',
    'Masa ta principală este de obicei',
    'Masa dumneavoastră principală este de obicei',
  );

  /// The tile question for each item: about the past 7 days (03 S8).
  String question(BaselineItem item) => switch (item) {
    BaselineItem.breakfast => _w('Breakfast', 'Micul dejun'),
    BaselineItem.fruit => _w('Fruit', 'Fructe'),
    BaselineItem.vegetables => _w('Vegetables with a meal', 'Legume la o masă'),
    BaselineItem.homeCookedMains => _w('A main meal made at home', 'O masă principală gătită acasă'),
    BaselineItem.caffeine => _w('Coffee, or another caffeine drink', 'Cafea sau altă băutură cu cofeină'),
    BaselineItem.sugaryDrinks => _w(
      'Sweet drinks (fizzy drinks, juice, iced tea)',
      'Băuturi dulci (sucuri acidulate, suc de fructe, ceai rece la sticlă)',
    ),
    BaselineItem.sweets => _w('Sweets or pastries', 'Dulciuri sau patiserie'),
    BaselineItem.takeaway => _w('Fast food or takeaway', 'Fast-food sau mâncare la pachet'),
    BaselineItem.lateSnacks => _w('Eating late in the evening', 'Mâncatul seara târziu'),
    BaselineItem.alcohol => _w('Alcohol', 'Alcool'),
  };

  /// The band chips under a tile.
  String band(Days days) => switch ((days.low, days.high)) {
    (0, 0) => _w('None', 'Deloc'),
    (7, 7) => _w('Every day', 'În fiecare zi'),
    (final l, final h) when l == h => '$l',
    (final l, final h) => '$l–$h',
  };

  String mainMeal(MainMealAnswer answer) => switch (answer) {
    MainMealAnswer.lunch => _w('Lunch', 'Prânzul'),
    MainMealAnswer.dinner => _w('Dinner', 'Cina'),
    MainMealAnswer.both => _w('Both', 'Amândouă'),
    MainMealAnswer.varies => _w('It varies', 'Depinde'),
  };

  // Steps.

  /// A step's name, for every source.
  String stepTitle(StepCandidate step) => switch ((step.source, step.kind)) {
    (StepSource.habit, 'regularMeals') => _w(
      'Regular meals, with a planned snack',
      'Mese regulate, cu o gustare planificată',
    ),
    (StepSource.habit, 'homeBreakfast') => _w('A breakfast at home', 'Un mic dejun acasă'),
    (StepSource.habit, 'fruitDaily') => _w('A piece of fruit', 'Un fruct'),
    (StepSource.habit, 'vegetablesAtMeals') => _w('Vegetables with a main meal', 'Legume la o masă principală'),
    (StepSource.habit, 'waterForSweetDrink') => _w(
      'Water or sparkling water in place of a sweet drink',
      'Apă plată sau minerală în loc de o băutură dulce',
    ),
    (StepSource.habit, 'fruitFirstDessert') => _w(
      'Fruit first when you want something sweet after dinner',
      'Întâi un fruct când vrei ceva dulce după cină',
      'Întâi un fruct când doriți ceva dulce după cină',
    ),
    (StepSource.habit, 'plannedEveningSnack') => _w(
      'A planned evening snack, a little earlier',
      'O gustare de seară planificată, puțin mai devreme',
    ),
    (StepSource.habit, 'ifThen') => _w('Your own plan', 'Planul tău', 'Planul dumneavoastră'),
    (StepSource.planLoad, 'cooking') => _w(
      'One more evening cooking at home',
      'Încă o seară în care gătești acasă',
      'Încă o seară în care gătiți acasă',
    ),
    (StepSource.planLoad, 'lunchToo') => _w('Plan lunch as well', 'Planifică și prânzul', 'Planificați și prânzul'),
    (StepSource.planLoad, 'wholeDays') => _w('Plan whole days', 'Planifică zile întregi', 'Planificați zile întregi'),
    (StepSource.planLoad, 'defaultSnacks') => _w(
      'Three go-to snacks on the shopping list',
      'Trei gustări la îndemână pe lista de cumpărături',
    ),
    (StepSource.cutDown, 'sweetDrinks') => _w('Fewer sweet drinks', 'Mai puține băuturi dulci'),
    (StepSource.cutDown, 'sweets') => _w('Fewer sweets', 'Mai puține dulciuri'),
    (StepSource.cutDown, 'caffeine') => _w('Less caffeine', 'Mai puțină cofeină'),
    (StepSource.cutDown, 'fastFood') => _w('Fewer fast-food meals', 'Mai puține mese fast-food'),
    _ => _w('A step from your approach', 'Un pas din abordarea ta', 'Un pas din abordarea dumneavoastră'),
  };

  /// This week's goal in words. Words only: no number at all.
  String goalLine(ProcessGoal goal, {required bool wordsOnly}) {
    if (goal.open) {
      return _w('As many days as feels right', 'Câte zile ți se pare potrivit', 'Câte zile vi se pare potrivit');
    }
    if (wordsOnly) {
      return goal.atMost
          ? _w('A little less than before, this week', 'Puțin mai puțin decât înainte, săptămâna aceasta')
          : _w('On some days this week', 'În câteva zile săptămâna aceasta');
    }
    final n = goal.days!;
    if (goal.atMost) {
      return n == 0
          ? _w('None this week', 'Deloc săptămâna aceasta')
          : _w('$n or fewer this week', 'Cel mult $n săptămâna aceasta');
    }
    if (n == 7) return _w('Every day this week', 'În fiecare zi săptămâna aceasta');
    return _w('On $n days this week', n == 1 ? 'Într-o zi săptămâna aceasta' : 'În $n zile săptămâna aceasta');
  }

  // Today's cards.

  String get gettingToKnowYou => _w('First, getting to know you', 'Mai întâi, facem cunoștință');

  /// The observe-first expectation (SG-9; 01 S11). Under the gate nothing
  /// about how much to log.
  String observeLine({required bool quiet}) => quiet
      ? _w(
          'For about two weeks Nouri just learns how you eat. Log what is easy; there is nothing to complete. '
              'Then you can pick one small step, if you want.',
          'Timp de cam două săptămâni, Nouri doar învață cum mănânci. Notează ce îți vine ușor; nu e nimic de '
              'completat. Apoi poți alege un pas mic, dacă vrei.',
          'Timp de cam două săptămâni, Nouri doar învață cum mâncați. Notați ce vă vine ușor; nu e nimic de '
              'completat. Apoi puteți alege un pas mic, dacă doriți.',
        )
      : _w(
          'For about two weeks Nouri just learns how you eat. Logging two meals on most days is enough. Then you '
              'pick one small step at a time.',
          'Timp de cam două săptămâni, Nouri doar învață cum mănânci. E de ajuns să notezi două mese în cele mai '
              'multe zile. Apoi alegi câte un pas mic.',
          'Timp de cam două săptămâni, Nouri doar învață cum mâncați. E de ajuns să notați două mese în cele mai '
              'multe zile. Apoi alegeți câte un pas mic.',
        );

  String get noticed => _w('What Nouri has noticed', 'Ce a observat Nouri');
  String get looksRight => _w('Looks right', 'Așa e');
  String get changeAnswers => _w('Change my answers', 'Schimb răspunsurile');
  String get oneSmallStep => _w('One small step', 'Un pas mic');
  String get pickStepLead => _w(
    'Want to pick one thing to work on? Any of these is a good start.',
    'Vrei să alegi un lucru la care să lucrezi? Oricare dintre acestea e un început bun.',
    'Doriți să alegeți un lucru la care să lucrați? Oricare dintre acestea e un început bun.',
  );
  String get yourStep => _w('Your step', 'Pasul tău', 'Pasul dumneavoastră');
  String get makePlan => _w('Make a plan for it', 'Fă-ți un plan pentru el', 'Faceți-vă un plan pentru el');
  String get changePlan => _w('Change the plan', 'Schimbă planul', 'Schimbați planul');

  /// The person's own if-then plan, in their own words, in either language.
  String plan(String cue, String action) => '$cue → $action';
  String get didItHappen => _w('Did it happen today?', 'S-a întâmplat azi?');
  String tick(HabitTick tick) => switch (tick) {
    HabitTick.yes => _w('Yes', 'Da'),
    HabitTick.partly => _w('Partly', 'Parțial'),
    HabitTick.notToday => _w('Not today', 'Nu azi'),
  };
  String get makeItEasier => _w('Make it easier', 'Fă-l mai ușor', 'Faceți-l mai ușor');
  String get habitsTakeTime => _w(
    "Habits usually take about two months, sometimes more. A day off doesn't reset anything.",
    'Un obicei se formează de obicei în cam două luni, uneori mai mult. O zi de pauză nu anulează nimic.',
  );
  String get stepPaused => _w(
    'Your step is paused for now, after what you told Nouri. Nothing to tick today.',
    'Pasul tău e oprit deocamdată, pe baza a ce i-ai spus lui Nouri. Nimic de bifat azi.',
    'Pasul dumneavoastră e oprit deocamdată, pe baza a ce i-ați spus lui Nouri. Nimic de bifat azi.',
  );
  String get easierTitle => _w('Make it easier?', 'Îl facem mai ușor?');
  String get easierNextMeal => _w(
    'Whatever happened, the next step is your next regular meal.',
    'Orice s-ar fi întâmplat, următorul pas e următoarea ta masă obișnuită.',
    'Orice s-ar fi întâmplat, următorul pas e următoarea dumneavoastră masă obișnuită.',
  );
  String get easierHardPatch => _w(
    'A hard patch is part of every change. Pick what fits this week.',
    'O perioadă grea face parte din orice schimbare. Alege ce se potrivește săptămâna aceasta.',
    'O perioadă grea face parte din orice schimbare. Alegeți ce se potrivește săptămâna aceasta.',
  );
  String ease(EaseAction action) => switch (action) {
    EaseAction.keep => _w('Keep it as it is', 'Rămâne cum e'),
    EaseAction.smaller => _w('Make it a bit smaller', 'Puțin mai mic'),
    EaseAction.pause => _w('Put it aside for now', 'Îl las deoparte deocamdată'),
  };
  String get putAside => _w('Put aside for now', 'Lăsat deoparte deocamdată');
  String get pickUpAgain => _w('Pick it up again', 'Reiau pasul');

  // The weekly review.

  String get yourWeek =>
      _w('Your week · about a minute', 'Săptămâna ta · cam un minut', 'Săptămâna dumneavoastră · cam un minut');
  String get moreOften => _w(
    'More often than before you started. That is the step working.',
    'Mai des decât înainte să începi. Asta înseamnă că pasul funcționează.',
    'Mai des decât înainte să începeți. Asta înseamnă că pasul funcționează.',
  );
  String daysThisWeek(double done) {
    final whole = done == done.roundToDouble();
    final n = whole ? done.round().toString() : done.toStringAsFixed(1).replaceAll('.', romanian ? ',' : '.');
    if (done == 1) return _w('1 day this week.', 'O zi săptămâna aceasta.');
    return _w('$n days this week.', '$n zile săptămâna aceasta.');
  }

  String get cookingNextWeek => _w('Cooking evenings next week:', 'Seri de gătit săptămâna viitoare:');
  String get nextWeek => _w('Next week:', 'Săptămâna viitoare:');
  String next(NextWeek n) => switch (n) {
    NextWeek.lighter => _w('Lighter', 'Mai ușor'),
    NextWeek.same => _w('Same', 'La fel'),
    NextWeek.stretch => _w('One step more', 'Un pas în plus'),
  };
  String get fewerReminders => _w('Also one reminder fewer', 'Și un memento mai puțin');
  String get notNow => _w('Not now', 'Nu acum');
  String get done => _w('Done', 'Gata');

  // "Your path" in Me.

  String get yourPath => _w('Your path', 'Drumul tău', 'Drumul dumneavoastră');
  String stage(PathStage stage, {StepCandidate? active, bool changeElsewhere = false}) => switch (stage) {
    PathStage.observing => _w(
      'Nouri is still getting to know how you eat.',
      'Nouri încă învață cum mănânci.',
      'Nouri încă învață cum mâncați.',
    ),
    PathStage.choosing when changeElsewhere => _w(
      'Your cutting-down goal is your one step for now.',
      'Obiectivul tău de a consuma mai puțin e singurul pas deocamdată.',
      'Obiectivul dumneavoastră de a consuma mai puțin e singurul pas deocamdată.',
    ),
    PathStage.choosing => _w(
      'Ready when you are to pick one small step.',
      'Când vrei, alegi un pas mic.',
      'Când doriți, alegeți un pas mic.',
    ),
    PathStage.stepping => _w('Now: ${stepTitle(active!)}.', 'Acum: ${stepTitle(active)}.'),
    PathStage.held => _w('New steps wait for now. Nothing to do.', 'Pașii noi așteaptă deocamdată. Nimic de făcut.'),
  };
  String climbed(int count, {required bool wordsOnly}) => wordsOnly
      ? _w(
          'Steps you have made your own are kept here.',
          'Pașii care au devenit ai tăi rămân aici.',
          'Pașii care au devenit ai dumneavoastră rămân aici.',
        )
      : _w('Steps made your own: $count.', 'Pași deveniți obiceiuri: $count.');
  String whereNowButton({required bool answered}) => answered
      ? _w(
          'Change where you are now',
          'Schimbă răspunsurile de la „Unde ești acum”',
          'Schimbați răspunsurile de la „Unde vă aflați acum”',
        )
      : _w(
          'Tell Nouri where you are now',
          'Spune-i lui Nouri unde ești acum',
          'Spuneți-i lui Nouri unde vă aflați acum',
        );

  // The pattern mirror.

  String _slot(MealSlot slot) => switch (slot) {
    MealSlot.breakfast => _w('Breakfast', 'Micul dejun'),
    MealSlot.lunch => _w('Lunch', 'Prânzul'),
    MealSlot.dinner => _w('Dinner', 'Cina'),
    MealSlot.snack => _w('A snack', 'Gustarea'),
  };

  /// A slot after "one of your usual …" / "apare des …".
  String _usualIn(MealSlot slot) => switch (slot) {
    MealSlot.breakfast => _w('breakfasts', 'la micul dejun'),
    MealSlot.lunch => _w('lunches', 'la prânz'),
    MealSlot.dinner => _w('dinners', 'la cină'),
    MealSlot.snack => _w('snacks', 'ca gustare'),
  };

  String _part(DayPart part) => switch (part) {
    DayPart.morning => _w('in the morning', 'dimineața'),
    DayPart.midday => _w('around midday', 'pe la prânz'),
    DayPart.afternoon => _w('in the afternoon', 'după-amiaza'),
    DayPart.evening => _w('in the evening', 'seara'),
    DayPart.late => _w('late in the evening', 'seara târziu'),
  };

  String _cue(EatingCue cue) => switch (cue) {
    EatingCue.atHome => _w('at home', 'acasă'),
    EatingCue.atWork => _w('at work', 'la serviciu'),
    EatingCue.out => _w('when out', 'în oraș'),
    EatingCue.alone => _w('when alone', 'fără companie'),
    EatingCue.withOthers => _w('with others', 'cu alții'),
    EatingCue.tired => _w('when tired', 'pe fond de oboseală'),
    EatingCue.stressed => _w('when stressed', 'pe fond de stres'),
    EatingCue.bored => _w('when bored', 'din plictiseală'),
    EatingCue.treat => _w('as a treat', 'ca răsfăț'),
  };

  String _drink(DrinkKind kind) => switch (kind) {
    DrinkKind.water => _w('Water', 'Apa'),
    DrinkKind.coffee => _w('Coffee', 'Cafeaua'),
    DrinkKind.tea => _w('Tea', 'Ceaiul'),
    DrinkKind.sweetDrink => _w('A sweet drink', 'O băutură dulce'),
    DrinkKind.juice => _w('Juice', 'Sucul de fructe'),
    DrinkKind.energyDrink => _w('An energy drink', 'O băutură energizantă'),
    DrinkKind.alcohol => _w('A drink with alcohol', 'O băutură cu alcool'),
    DrinkKind.other => _w('A drink', 'O băutură'),
  };

  /// "every day" or "on 3–4 days a week".
  String _onDays(Days d) => d.low == 7
      ? _w('every day', 'în fiecare zi')
      : _w('on ${band(d)} days a week', 'în ${band(d)} zile pe săptămână');

  /// A Romanian count before a plural noun: "de" from 20 ("21 de mese").
  String _de(int n) => n % 100 >= 20 || (n % 100 == 0 && n > 0) ? '$n de' : '$n';

  /// One mirror line in plain words. [wordsOnly] leaves out every count.
  String noticing(Noticing n, {required bool wordsOnly}) => switch (n) {
    UsualTime(:final slot, :final minute) => _w(
      '${_slot(slot)} is usually around ${hhmmOf(minute)}.',
      '${_slot(slot)} e de obicei pe la ${hhmmOf(minute)}.',
    ),
    MainMealsMostly(:final home, :final count, :final of) =>
      wordsOnly
          ? (home
                ? _w(
                    'Most of your main meals were made at home.',
                    'Cele mai multe mese principale au fost gătite acasă.',
                  )
                : _w(
                    'Most of your main meals were eaten out or ready-made.',
                    'Cele mai multe mese principale au fost luate în oraș sau gata preparate.',
                  ))
          : (home
                ? _w(
                    '$count of $of main meals were made at home.',
                    '$count din ${_de(of)} mese principale au fost gătite acasă.',
                  )
                : _w(
                    '$count of $of main meals were eaten out or ready-made.',
                    '$count din ${_de(of)} mese principale au fost luate în oraș sau gata preparate.',
                  )),
    OftenEats(:final usual) => _w(
      '${usual.label} is one of your usual ${_usualIn(usual.slot)}.',
      '${usual.label} apare des ${_usualIn(usual.slot)}.',
    ),
    DrinkHabit(:final kind, :final days) =>
      wordsOnly
          ? _w('${_drink(kind)} is part of most days.', '${_drink(kind)} apare în cele mai multe zile.')
          : _w(
              '${_drink(kind)} on $days of the days you logged.',
              '${_drink(kind)} apare în $days dintre zilele notate.',
            ),
    HabitMoment(:final moment) => _w(
      'Sweet things and snacks come most often ${_part(moment.part)}'
          '${moment.cue == null ? '' : ', often ${_cue(moment.cue!)}'}.',
      'Dulciurile și gustările apar cel mai des ${_part(moment.part)}'
          '${moment.cue == null ? '' : ', adesea ${_cue(moment.cue!)}'}.',
    ),
    WhichIsCloser(:final item, :final said) =>
      wordsOnly
          ? _w(
              'The log shows ${question(item).toLowerCase()} on fewer days than you said. Which is closer?',
              'Notările arată „${question(item).toLowerCase()}” în mai puține zile decât ai spus. '
                  'Ce e mai aproape de adevăr?',
              'Notările arată „${question(item).toLowerCase()}” în mai puține zile decât ați spus. '
                  'Ce e mai aproape de adevăr?',
            )
          : _w(
              'You said ${question(item).toLowerCase()} ${_onDays(said)}; the log shows fewer. Which is closer?',
              'Ai spus „${question(item).toLowerCase()}” ${_onDays(said)}; notările arată mai puține zile. '
                  'Ce e mai aproape de adevăr?',
              'Ați spus „${question(item).toLowerCase()}” ${_onDays(said)}; notările arată mai puține zile. '
                  'Ce e mai aproape de adevăr?',
            ),
  };
}

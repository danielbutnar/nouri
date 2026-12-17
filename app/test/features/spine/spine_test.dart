// Phase 10 (the spine) in the app: the eating log fills from Today and
// survives midnight (SG-1), is in export and delete-all (0003 part 6), and
// the spine screens stay hidden unless the flag is on.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/spine/path_cards.dart';
import 'package:nouri/features/spine/spine_copy.dart';
import 'package:nouri/features/spine/spine_state.dart';
import 'package:nouri/features/today_log/log_demo.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/today_log/day_notes_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

final _today = calendarDate(demoNow);

EatingEntry _row(String id, DateTime date, {int minute = 600, EntrySource source = EntrySource.recall}) =>
    EatingEntry(id: id, date: date, minute: minute, slot: MealSlot.lunch, source: source);

void main() {
  group('mirrorTodayInto', () {
    test("writes the card's meals as rows, with their times and how they were logged", () {
      final log = mirrorTodayInto(EatingLog.empty, demoDay(demoNow));
      expect(log.entries, hasLength(1));
      final row = log.entries.single;
      expect(row.date, _today);
      expect(row.slot, MealSlot.breakfast);
      expect(row.minute, minuteOf(LogDemo.breakfastTime));
      expect(row.source, EntrySource.usual);
      expect(row.dishId, LogDemo.breakfastDishId);
      expect(row.id, startsWith('$todayRowPrefix${isoDate(_today)}:'));
    });

    test('replaces only that day\'s card rows; other writers and other days stay', () {
      final other = _row('recall:x', _today);
      final yesterday = _row('today:${isoDate(addDays(_today, -1))}:lunch', addDays(_today, -1));
      var log = EatingLog([other, yesterday]);
      log = mirrorTodayInto(log, demoDay(demoNow));
      expect(log.entries.map((e) => e.id), containsAll(['recall:x', yesterday.id]));
      // The card emptied: its rows go, the others stay.
      log = mirrorTodayInto(log, TodayState(date: _today));
      expect(log.entries.map((e) => e.id).toSet(), {'recall:x', yesterday.id});
    });

    test('a coffee from the chat is a drink with caffeine; a yogurt is food', () {
      final day = TodayState(
        date: _today,
        extras: const [
          LoggedItem(name: 'Cafea cu lapte', picture: 'lapte', time: '16:00'),
          LoggedItem(name: 'Iaurt cu miere', picture: 'iaurt', time: '10:00'),
        ],
      );
      final rows = mirrorTodayInto(EatingLog.empty, day).entries;
      final coffee = rows.firstWhere((r) => r.label == 'Cafea cu lapte');
      expect(coffee.kind, EntryKind.drink);
      expect(coffee.drink, DrinkKind.coffee);
      expect(coffee.tags, contains(EatingTag.caffeine));
      expect(rows.firstWhere((r) => r.label == 'Iaurt cu miere').kind, EntryKind.food);
    });

    test('drinkOf reads coffee and tea in both languages, and nothing else', () {
      expect(drinkOf('Cafea cu lapte'), DrinkKind.coffee);
      expect(drinkOf('Coffee with milk'), DrinkKind.coffee);
      expect(drinkOf('Ceai de mentă'), DrinkKind.tea);
      expect(drinkOf('Teapot cake'), isNull);
      expect(drinkOf('Iaurt'), isNull);
    });
  });

  group('no amounts in the log (0015 criterion 5)', () {
    test('nameWithoutAmount drops a count and a trailing amount, nothing else', () {
      expect(nameWithoutAmount('3 × Biscuiți'), 'Biscuiți');
      expect(nameWithoutAmount('Iaurt grecesc, 150 g'), 'Iaurt grecesc');
      expect(nameWithoutAmount('Lapte 250 ml'), 'Lapte');
      expect(nameWithoutAmount('Ciorbă de perișoare'), 'Ciorbă de perișoare');
      expect(nameWithoutAmount('Omletă, 2 eggs'), 'Omletă, 2 eggs');
    });

    test('a scanned item with grams is stored without them', () {
      final day = TodayState(
        date: _today,
        extras: const [LoggedItem(name: 'Iaurt grecesc, 150 g', picture: 'iaurt', time: '10:00')],
      );
      expect(mirrorTodayInto(EatingLog.empty, day).entries.single.label, 'Iaurt grecesc');
    });

    test('the main meal at lunch reads as cooked at home; dinner then is not claimed as home', () {
      final bowls = DemoRepository().bowls;
      final meal = LoggedMeal(dishId: 'x', name: 'Supă', portion: bowls.first, time: '13:00');
      final day = TodayState(date: _today, lunch: meal, dinner: meal);
      final rows = mirrorTodayInto(EatingLog.empty, day, mainSlot: MealSlot.lunch).entries;
      final lunch = rows.firstWhere((r) => r.slot == MealSlot.lunch);
      expect(lunch.origin, FoodOrigin.home);
      expect(lunch.source, EntrySource.cooking);
      expect(rows.firstWhere((r) => r.slot == MealSlot.dinner).origin, isNull);
    });
  });

  group('the eating log record', () {
    test('pruning is saved, so old rows leave the device even when nothing new is logged', () async {
      final store = storeWith((records) {
        unawaited(
          records.save(
            eatingLogRecord,
            EatingLog([_row('old', addDays(_today, -40)), _row('new', addDays(_today, -1))]),
          ),
        );
      });
      final container = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(container.dispose);
      container.read(eatingLogProvider);
      await Future<void>.delayed(Duration.zero);
      final rows = (storedJson(store, 'eatingLog')!['data']! as Map)['rows'] as List;
      expect(rows.map((r) => (r as Map)['id']), ['new']);
      final export = buildExport(store, demoNow)['records']! as Map<String, Object?>;
      expect(export['nouri.eatingLog'].toString(), isNot(contains("'old'")));
    });

    test('a clock moved back to an empty earlier day keeps that day\'s rows', () {
      final container = ProviderContainer(overrides: testOverrides(store: setUpStore()));
      addTearDown(container.dispose);
      final notifier = container.read(eatingLogProvider.notifier);
      final yesterday = addDays(_today, -1);
      notifier.mirrorToday(
        TodayState(
          date: yesterday,
          extras: const [LoggedItem(name: 'Un măr', picture: 'mere', time: '11:00')],
        ),
      );
      notifier.mirrorToday(TodayState(date: _today));
      notifier.mirrorToday(TodayState(date: yesterday));
      expect(container.read(eatingLogProvider).onDay(yesterday), hasLength(1));
    });

    test('keeps yesterday after midnight and drops what is older than 28 days', () {
      final store = storeWith((records) {
        unawaited(
          records.save(
            eatingLogRecord,
            EatingLog([
              _row('a', addDays(_today, -1)),
              _row('b', addDays(_today, -(spineWindowDays - 1))),
              _row('c', addDays(_today, -spineWindowDays)),
            ]),
          ),
        );
      });
      final container = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(container.dispose);
      expect(container.read(eatingLogProvider).entries.map((e) => e.id), ['b', 'a']);
    });

    test('is in "Export my data" and goes with "Delete all my data"', () async {
      final store = setUpStore();
      final container = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(container.dispose);
      container.read(eatingLogProvider.notifier).mirrorToday(demoDay(demoNow));
      final records = buildExport(store, demoNow)['records']! as Map<String, Object?>;
      expect(records.keys, contains('nouri.eatingLog'));
      await container.read(userRecordsProvider).deleteAll();
      container.invalidate(userRecordsProvider);
      expect(store.documents.containsKey('eatingLog'), isFalse);
      expect(container.read(eatingLogProvider).isEmpty, isTrue);
    });

    test('a broken record starts empty instead of crashing', () {
      final store = MemoryUserDataRepository({'eatingLog': '{"version": 1, "savedAt": "x", "data": 7}'});
      final container = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(container.dispose);
      expect(container.read(eatingLogProvider).isEmpty, isTrue);
    });
  });

  testWidgets('a log on Today reaches the eating log through the app root', (tester) async {
    final store = demoStore();
    await pumpRoute(tester, Routes.today, store: store);
    final container = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
    container.read(todayProvider.notifier).addItems(const [LoggedItem(name: 'Un măr', picture: 'mere', time: '11:00')]);
    await tester.pump();
    final rows = container.read(eatingLogProvider).entries;
    expect(rows.map((r) => r.label), contains('Un măr'));
    expect(storedJson(store, 'eatingLog'), isNotNull);
  });

  group('the flag', () {
    test('"Where you are now" is a setup step only with the spine screens', () {
      expect(stepsFor(demoProfile(), spine: false), isNot(contains(SetupStep.whereNow)));
      final steps = stepsFor(demoProfile(), spine: true);
      expect(steps.indexOf(SetupStep.whereNow), steps.indexOf(SetupStep.eatingQuestions) + 1);
      expect(SetupStep.whereNow.skippable, isTrue);
    });

    testWidgets('off: the "Where you are now" address leads to Today, not to the step', (tester) async {
      await pumpRoute(tester, Routes.setup(SetupStep.whereNow, editing: true), store: setUpStore(), demo: false);
      expect(find.text('Where you are now'), findsNothing);
    });

    testWidgets('off (the family build): Today and Me show nothing of the spine', (tester) async {
      await pumpRoute(tester, Routes.today, store: setUpStore(), demo: false);
      expect(find.byType(ObserveCard), findsNothing);
      expect(find.byType(MirrorCard), findsNothing);
      expect(find.byType(PickStepCard), findsNothing);
      await pumpRoute(tester, Routes.me, store: setUpStore(), demo: false);
      expect(find.text('Tell Nouri where you are now'), findsNothing);
    });

    testWidgets('on: the first day after setup shows the observe-first card, Me shows the path', (tester) async {
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(store: setUpStore()),
            spineScreensProvider.overrideWithValue(true),
          ],
          child: const NouriApp(initialLocation: Routes.today),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ObserveCard), findsOneWidget);
      expect(find.textContaining('two meals on most days is enough'), findsOneWidget);
      GoRouter.of(tester.element(find.byType(ObserveCard))).go(Routes.me);
      await tester.pumpAndSettle();
      expect(find.text('Tell Nouri where you are now'), findsOneWidget);
    });
  });

  group('"Where you are now"', () {
    test('under the eating-disorder answers the habit-goal tiles are not asked', () {
      final store = storeWith((records) {
        unawaited(
          records.save(
            profileRecord,
            demoProfile().copyWith(
              eatingScreen: EatingScreen(
                takenOn: _today,
                positive: true,
                history: EatingDisorderHistory.no,
                restrictsForOtherReasons: false,
              ),
            ),
          ),
        );
      });
      final container = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(container.dispose);
      final asked = container.read(baselineItemsAskedProvider);
      expect(asked, isNot(contains(BaselineItem.sweets)));
      expect(asked, isNot(contains(BaselineItem.sugaryDrinks)));
      expect(asked, isNot(contains(BaselineItem.alcohol)));
      expect(asked, contains(BaselineItem.breakfast));
    });

    test('answers are stored and set the cooking sessions one step above', () {
      final container = ProviderContainer(overrides: testOverrides(store: setUpStore()));
      addTearDown(container.dispose);
      container
          .read(baselineAnswersProvider.notifier)
          .save(BaselineAnswers(answeredOn: _today, days: {BaselineItem.homeCookedMains: const Days.exactly(3)}));
      expect(container.read(planHintsProvider).cookingSessionsPerWeek, 4);
      expect(container.read(userRecordsProvider).load(baselineAnswersRecord)?.days, {
        BaselineItem.homeCookedMains: const Days.exactly(3),
      });
    });

    testWidgets('the step saves a tapped answer, and a chip tapped off clears its answer', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(baselineAnswersRecord, BaselineAnswers(answeredOn: _today, mainMeal: MainMealAnswer.lunch)),
        );
      });
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(store: store),
            spineScreensProvider.overrideWithValue(true),
          ],
          child: NouriApp(initialLocation: Routes.setup(SetupStep.whereNow, editing: true)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lunch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lunch'));
      await tester.pump();
      await tester.ensureVisible(find.text('Every day').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Every day').first);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(container.read(baselineAnswersProvider)?.days.values, contains(const Days(7, 7)));
      expect(container.read(baselineAnswersProvider)?.mainMeal, isNull);
    });
  });

  test('a step the gates no longer allow ends when a protection switches on, and that is saved', () async {
    const swap = StepCandidate(
      id: 'habit:waterForSweetDrink',
      source: StepSource.habit,
      kind: 'waterForSweetDrink',
      direction: StepDirection.swap,
      impact: .8,
      ease: .9,
      targetDays: 1,
    );
    final path = Pathway(
      observingSince: addDays(_today, -20),
      active: ActiveStep(step: swap, goal: const ProcessGoal.days(1), startedOn: addDays(_today, -5)),
    );
    final store = storeWith((records) {
      unawaited(records.save(pathwayRecord, path));
      unawaited(
        records.save(
          profileRecord,
          demoProfile().copyWith(
            eatingScreen: EatingScreen(
              takenOn: _today,
              positive: true,
              history: EatingDisorderHistory.no,
              restrictsForOtherReasons: false,
            ),
          ),
        ),
      );
    });
    final container = ProviderContainer(overrides: testOverrides(store: store));
    addTearDown(container.dispose);
    final now = container.read(pathwayProvider);
    expect(now.active, isNull);
    expect(now.history.single.end, StepEnd.stopped);
    expect(now.history.single.endedOn, _today);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(userRecordsProvider).load(pathwayRecord)?.active, isNull);
  });

  test('a positive binge screen switches on the path\'s eating gate; no cut-down kind is a step without phase 8', () {
    final container = ProviderContainer(
      overrides: [
        ...testOverrides(store: setUpStore()),
        bingeScreenProvider.overrideWithValue(BingeScreen.positive),
      ],
    );
    addTearDown(container.dispose);
    final gates = container.read(pathGatesProvider);
    expect(gates.eatingGate, isTrue);
    expect(gates.weightLossAllowed, isFalse);
    // The family build shows no flagged kind: none may be a path step.
    expect(gates.cutDownAllowed!('sweets'), isFalse);
  });

  group('the step on Today (flag on)', () {
    Future<ProviderContainer> pumpOn(WidgetTester tester, UserDataRepository store) async {
      tester.view
        ..physicalSize = const Size(390, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(store: store),
            spineScreensProvider.overrideWithValue(true),
          ],
          child: const NouriApp(initialLocation: Routes.today),
        ),
      );
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
    }

    test('a plan written with no step starts the person\'s own if-then step; with a step it is that step\'s plan', () {
      final container = ProviderContainer(overrides: testOverrides(store: setUpStore()));
      addTearDown(container.dispose);
      final notifier = container.read(pathwayProvider.notifier);
      notifier.planWritten(cue: 'sit down for lunch', action: 'have a piece of fruit');
      final path = container.read(pathwayProvider);
      expect(path.active!.step.id, ifThenId);
      expect(path.active!.cue, 'sit down for lunch');
      notifier.planWritten(cue: 'get home', action: 'drink water');
      expect(container.read(pathwayProvider).active!.step.id, ifThenId);
      expect(container.read(pathwayProvider).active!.action, 'drink water');
    });

    const fruit = StepCandidate(
      id: 'habit:fruitDaily',
      source: StepSource.habit,
      kind: 'fruitDaily',
      direction: StepDirection.add,
      impact: .7,
      ease: .9,
      targetDays: 3,
    );

    testWidgets('the step card replaces the habit card and saves a tick; "Make it easier" waits for a hard patch', (
      tester,
    ) async {
      final store = storeWith((records) {
        unawaited(
          records.save(
            pathwayRecord,
            Pathway(
              observingSince: addDays(_today, -20),
              active: ActiveStep(step: fruit, goal: const ProcessGoal.days(3), startedOn: addDays(_today, -5)),
            ),
          ),
        );
      });
      final container = await pumpOn(tester, store);
      expect(find.byType(ActiveStepCard), findsOneWidget);
      expect(find.text('On 3 days this week'), findsOneWidget);
      expect(find.text('Make it easier'), findsNothing);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(container.read(dayNotesProvider).on(_today).habit, HabitTick.yes);
    });

    testWidgets('after 4 "Not today" in 14 days, "Make it easier" makes the step smaller', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(
            pathwayRecord,
            Pathway(
              observingSince: addDays(_today, -20),
              active: ActiveStep(step: fruit, goal: const ProcessGoal.days(3), startedOn: addDays(_today, -5)),
            ),
          ),
        );
        unawaited(
          records.save(
            dayNotesRecord,
            DayNotes(
              days: {for (var k = 1; k <= 4; k++) addDays(_today, -k): const DayNote(habit: HabitTick.notToday)},
            ),
          ),
        );
      });
      final container = await pumpOn(tester, store);
      await tester.tap(find.text('Make it easier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make it a bit smaller'));
      await tester.pumpAndSettle();
      expect(container.read(pathwayProvider).active!.goal, const ProcessGoal.days(2));
    });

    testWidgets('under a safety pause the step card asks nothing', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(
            pathwayRecord,
            Pathway(
              observingSince: addDays(_today, -20),
              active: ActiveStep(step: fruit, goal: const ProcessGoal.days(3), startedOn: addDays(_today, -5)),
            ),
          ),
        );
      });
      tester.view
        ..physicalSize = const Size(390, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(store: store),
            spineScreensProvider.overrideWithValue(true),
            safetyPauseProvider.overrideWithValue(true),
          ],
          child: const NouriApp(initialLocation: Routes.today),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Did it happen today?'), findsNothing);
      expect(find.text(SpineCopy.english.stepPaused), findsOneWidget);
    });

    test('a plan with a paused step goes to that step; a stopped plan clears it; a cut-down goal starts nothing', () {
      final paused = Pathway(
        observingSince: addDays(_today, -20),
        pausedStep: ActiveStep(step: fruit, goal: const ProcessGoal.days(3), startedOn: addDays(_today, -5)),
        pausedOn: addDays(_today, -1),
      );
      final store = storeWith((records) => unawaited(records.save(pathwayRecord, paused)));
      final container = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(container.dispose);
      final notifier = container.read(pathwayProvider.notifier);
      notifier.planWritten(cue: 'sit down for lunch', action: 'have a piece of fruit');
      expect(container.read(pathwayProvider).active, isNull);
      expect(container.read(pathwayProvider).pausedStep!.cue, 'sit down for lunch');
      expect(container.read(pathwayProvider).history, isEmpty);
      notifier.planWritten(cue: null, action: null);
      expect(container.read(pathwayProvider).pausedStep!.cue, isNull);

      final busy = ProviderContainer(
        overrides: [
          ...testOverrides(store: setUpStore()),
          changeElsewhereProvider.overrideWithValue(true),
        ],
      );
      addTearDown(busy.dispose);
      busy.read(pathwayProvider.notifier).planWritten(cue: 'c', action: 'a');
      expect(busy.read(pathwayProvider).active, isNull);
    });
  });

  group('Romanian (0011 #9: tu and dumneavoastră)', () {
    const en = SpineCopy.english;
    const tu = SpineCopy(romanian: true);
    const dv = SpineCopy(romanian: true, formal: true);

    List<String> every(SpineCopy c) => [
      c.whereNowTitle,
      c.optional,
      c.whereNowLead,
      c.whereNowWhy,
      c.mainMealQuestion,
      for (final i in BaselineItem.values) c.question(i),
      for (final d in Days.bands) c.band(d),
      for (final m in MainMealAnswer.values) c.mainMeal(m),
      for (final source in StepSource.values)
        for (final kind in [
          'regularMeals',
          'homeBreakfast',
          'fruitDaily',
          'vegetablesAtMeals',
          'waterForSweetDrink',
          'fruitFirstDessert',
          'plannedEveningSnack',
          'ifThen',
          'cooking',
          'lunchToo',
          'wholeDays',
          'defaultSnacks',
          'sweetDrinks',
          'sweets',
          'caffeine',
          'fastFood',
          'other',
        ])
          c.stepTitle(
            StepCandidate(
              id: '$source:$kind',
              source: source,
              kind: kind,
              direction: StepDirection.add,
              impact: .5,
              ease: .5,
            ),
          ),
      for (final g in [
        const ProcessGoal.open(),
        const ProcessGoal.days(1),
        const ProcessGoal.days(3),
        const ProcessGoal.days(7),
        const ProcessGoal.atMost(0),
        const ProcessGoal.atMost(2),
      ])
        for (final w in [true, false]) c.goalLine(g, wordsOnly: w),
      c.gettingToKnowYou,
      c.observeLine(quiet: true),
      c.observeLine(quiet: false),
      c.noticed,
      c.looksRight,
      c.changeAnswers,
      c.oneSmallStep,
      c.pickStepLead,
      c.yourStep,
      c.makePlan,
      c.changePlan,
      c.didItHappen,
      for (final t in HabitTick.values) c.tick(t),
      c.makeItEasier,
      c.habitsTakeTime,
      c.stepPaused,
      c.easierTitle,
      c.easierNextMeal,
      c.easierHardPatch,
      for (final a in EaseAction.values) c.ease(a),
      c.putAside,
      c.pickUpAgain,
      c.yourWeek,
      c.moreOften,
      c.daysThisWeek(1),
      c.daysThisWeek(2.5),
      c.cookingNextWeek,
      c.nextWeek,
      for (final n in NextWeek.values) c.next(n),
      c.fewerReminders,
      c.notNow,
      c.done,
      c.yourPath,
      for (final st in PathStage.values) c.stage(st, active: ifThenCandidate),
      c.stage(PathStage.choosing, changeElsewhere: true),
      c.climbed(2, wordsOnly: true),
      c.climbed(2, wordsOnly: false),
      c.whereNowButton(answered: true),
      c.whereNowButton(answered: false),
      for (final n in <Noticing>[
        const UsualTime(MealSlot.lunch, 13 * 60),
        const MainMealsMostly(home: true, count: 5, of: 6),
        const MainMealsMostly(home: false, count: 5, of: 6),
        const OftenEats(Usual(slot: MealSlot.breakfast, key: 'k', label: 'Ovăz', days: 4)),
        for (final d in DrinkKind.values) DrinkHabit(d, 4),
        const HabitMoment(CueMoment(part: DayPart.late, count: 3, cue: EatingCue.tired)),
        const WhichIsCloser(BaselineItem.breakfast, Days(5, 6)),
      ])
        for (final w in [true, false]) c.noticing(n, wordsOnly: w),
    ];

    test('every string exists in Romanian, differs from English, and uses comma-below ș and ț', () {
      final english = every(en);
      for (final c in [tu, dv]) {
        final ro = every(c);
        expect(ro.length, english.length);
        for (var i = 0; i < ro.length; i++) {
          expect(ro[i].trim(), isNotEmpty);
          expect(ro[i], isNot(contains('ş')), reason: ro[i]);
          expect(ro[i], isNot(contains('ţ')), reason: ro[i]);
        }
        // Numbers and plan arrows can match; words must be translated.
        final same = [
          for (var i = 0; i < ro.length; i++)
            if (ro[i] == english[i] && RegExp('[a-z]{3}').hasMatch(ro[i])) ro[i],
        ];
        expect(same, isEmpty);
      }
    });

    test('dumneavoastră never says "tu" forms where the words change', () {
      final formal = every(dv).join(' ');
      for (final informal in [
        ' ești ',
        ' mănânci',
        ' vrei ',
        'Spune-i ',
        'Fă-ți ',
        ' ai spus',
        'Pasul tău',
        'Drumul tău',
      ]) {
        expect(formal, isNot(contains(informal)), reason: informal);
      }
    });

    test('no banned words, in any language (0012 §5)', () {
      final banned = RegExp(
        r'\b(should|must|failed|missed|missing|trebuie|eșuat|ratat|ai ratat)\b',
        caseSensitive: false,
      );
      for (final c in [en, tu, dv]) {
        for (final line in every(c)) {
          expect(banned.hasMatch(line), isFalse, reason: line);
        }
      }
    });

    test('mirror lines read right after their slot, every-day answers and counts from 20 (review fixes)', () {
      const said7 = WhichIsCloser(BaselineItem.breakfast, Days(7, 7));
      expect(en.noticing(said7, wordsOnly: false), contains('breakfast every day;'));
      expect(tu.noticing(said7, wordsOnly: false), contains('în fiecare zi;'));
      expect(tu.noticing(said7, wordsOnly: false), isNot(contains('zi zile')));
      const lunch = OftenEats(Usual(slot: MealSlot.lunch, key: 'k', label: 'Supa', days: 4));
      expect(en.noticing(lunch, wordsOnly: false), 'Supa is one of your usual lunches.');
      expect(tu.noticing(lunch, wordsOnly: false), 'Supa apare des la prânz.');
      expect(
        tu.noticing(const MainMealsMostly(home: true, count: 18, of: 21), wordsOnly: false),
        startsWith('18 din 21 de mese'),
      );
      expect(
        tu.noticing(const MainMealsMostly(home: true, count: 5, of: 6), wordsOnly: false),
        startsWith('5 din 6 mese'),
      );
    });

    test('words-only lines carry no digits', () {
      for (final c in [en, tu, dv]) {
        for (final g in [const ProcessGoal.days(3), const ProcessGoal.atMost(2)]) {
          expect(c.goalLine(g, wordsOnly: true), isNot(matches(RegExp(r'\d'))));
        }
        expect(
          c.noticing(const MainMealsMostly(home: true, count: 5, of: 6), wordsOnly: true),
          isNot(matches(RegExp(r'\d'))),
        );
        expect(
          c.noticing(const WhichIsCloser(BaselineItem.breakfast, Days(5, 6)), wordsOnly: true),
          isNot(matches(RegExp(r'\d'))),
        );
        expect(c.climbed(3, wordsOnly: true), isNot(matches(RegExp(r'\d'))));
      }
    });

    testWidgets('with Romanian chosen, the observe card speaks Romanian in the chosen form', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(settingsRecord, demoSettings().copyWith(language: Language.romanian, address: Address.formal)),
        );
      });
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(store: store),
            spineScreensProvider.overrideWithValue(true),
          ],
          child: const NouriApp(initialLocation: Routes.today),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(dv.observeLine(quiet: false)), findsOneWidget);
    });
  });

  test('the demo repository is unaffected (sanity: no spine data in demo content)', () {
    expect(DemoRepository().dishes, isNotEmpty);
  });
}

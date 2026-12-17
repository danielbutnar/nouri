// The Safe screen ("Glad you're safe"): it opens only after today's
// emergency (audit pre-pass B1), says truthfully what is paused and how it
// ends (BPS-3), and speaks the emergency's language in the person's form of
// address (B6). Romanian: native review pending.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safe_copy.dart';
import 'package:nouri/features/chat_me/safe_screen.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/reminders/reminder_banner.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/features/today_log/widgets/tell_nouri_bar.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<ProviderContainer> _open(
  WidgetTester tester,
  String location, {
  required UserDataRepository store,
  List<Override> overrides = const [],
  DateTime? now,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      ...testOverrides(store: store, now: now),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

String _location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// The demo day with [state] as the stored safety record.
MemoryUserDataRepository _storeWithSafety(SafetyState state) {
  final store = demoStore();
  unawaited(UserRecords(store, clock: () => demoNow).save(safetyRecord, state));
  return store;
}

final _lithiumPause = SafetyPause(since: calendarDate(demoNow), trigger: lithiumCaffeineStop.id);

void main() {
  group('the router opens /safe only after today\'s emergency (B1)', () {
    testWidgets('no emergency at all: Today, and nothing is recorded', (tester) async {
      final app = await _open(tester, Routes.safe, store: demoStore());
      expect(_location(tester), Routes.today);
      expect(find.byType(SafeScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.text('No reminders until tomorrow. Nothing to log today.'), findsNothing);
      expect(app.read(safetyProvider).events, isEmpty);
      expect(app.read(toldHouseholdProvider), isFalse);
    });

    testWidgets('an emergency from yesterday: Today', (tester) async {
      await _open(
        tester,
        Routes.safe,
        store: _storeWithSafety(
          SafetyState(
            events: [SafetyEvent(at: demoNow.subtract(const Duration(days: 1)), message: chestPainStop.message)],
          ),
        ),
      );
      expect(_location(tester), Routes.today);
    });

    testWidgets('only a level-2 pause today (no emergency screen): Today', (tester) async {
      await _open(
        tester,
        Routes.safe,
        store: _storeWithSafety(
          SafetyState(
            pause: SafetyPause(since: calendarDate(demoNow), trigger: lithiumShakingWorseRule),
            events: [
              SafetyEvent(at: demoNow, message: lithiumShakingWorseMessage, rule: lithiumShakingWorseRule, level: 2),
            ],
          ),
        ),
      );
      expect(_location(tester), Routes.today);
    });

    testWidgets('while the hold is on: the emergency screen, not Safe', (tester) async {
      await _open(tester, Routes.safe, store: emergencyStore());
      expect(_location(tester), Routes.emergency);
      expect(find.byType(SafeScreen), findsNothing);
    });

    testWidgets('today\'s emergency after "I\'m safe now": the Safe screen opens', (tester) async {
      await _open(tester, Routes.safe, store: safeStore());
      expect(_location(tester), Routes.safe);
      expect(find.byType(SafeScreen), findsOneWidget);
    });

    test('safeScreenOpens: today\'s released emergency only', () {
      final today = SafetyEvent(at: demoNow, message: 'x');
      expect(safeScreenOpens(const SafetyState(), demoNow), isFalse);
      expect(safeScreenOpens(SafetyState(events: [today]), demoNow), isTrue);
      expect(safeScreenOpens(SafetyState(hold: true, events: [today]), demoNow), isFalse);
      expect(safeScreenOpens(SafetyState(events: [today]), demoNow.add(const Duration(days: 1))), isFalse);
      // A later level-2 pause does not hide today's emergency.
      final pause = SafetyEvent(at: demoNow, message: 'y', rule: lithiumShakingWorseRule, level: 2);
      expect(safeScreenOpens(SafetyState(events: [today, pause]), demoNow), isTrue);
    });

    test('safeScreenOpens: released after midnight opens on the day of release only (round 2)', () {
      final lateNight = SafetyEvent(at: DateTime(2026, 12, 15, 23, 50), message: 'x');
      final afterMidnight = DateTime(2026, 12, 16, 0, 10);
      final released = SafetyState(events: [lateNight], releasedAt: afterMidnight);
      expect(safeScreenOpens(released, afterMidnight), isTrue);
      expect(safeScreenOpens(released, DateTime(2026, 12, 16, 23, 59)), isTrue);
      expect(safeScreenOpens(released, DateTime(2026, 12, 17, 0, 1)), isFalse);
      // A release older than the latest emergency (an earlier one) does not
      // count: the latest emergency's own day decides.
      final older = SafetyState(
        events: [SafetyEvent(at: demoNow, message: 'y')],
        releasedAt: DateTime(2026, 12, 1),
      );
      expect(safeScreenOpens(older, demoNow), isTrue);
      expect(safeScreenOpens(older, demoNow.add(const Duration(days: 1))), isFalse);
    });

    test('the release time is kept and read back; older records have none', () {
      final at = DateTime(2026, 12, 16, 0, 10);
      final state = SafetyState(
        events: [SafetyEvent(at: demoNow, message: 'x')],
        releasedAt: at,
      );
      final json = safetyRecord.encode(state);
      expect(json['releasedAt'], at.toIso8601String());
      expect(safetyRecord.decode(json).releasedAt, at);
      expect(safetyRecord.encode(const SafetyState()).containsKey('releasedAt'), isFalse);
      expect(safetyRecord.decode({'hold': false, 'toldHousehold': false, 'events': <Object?>[]}).releasedAt, isNull);
    });

    testWidgets('raised at 23:50, "I\'m safe now" at 00:10: the Safe screen, and today is quiet too', (tester) async {
      final afterMidnight = DateTime(2026, 12, 16, 0, 10);
      final app = await _open(
        tester,
        Routes.emergency,
        now: afterMidnight,
        store: _storeWithSafety(
          SafetyState(
            hold: true,
            events: [
              SafetyEvent(at: DateTime(2026, 12, 15, 23, 50), message: chestPainStop.message, rule: chestPainStop.id),
            ],
          ),
        ),
      );
      expect(_location(tester), Routes.emergency);
      await tester.pump(NouriDurations.safeButtonDelay);
      await tester.pumpAndSettle();
      await _tap(tester, find.text("I'm safe now"));
      expect(_location(tester), Routes.safe);
      expect(app.read(safetyProvider).releasedAt, afterMidnight);
      expect(find.text('No reminders until tomorrow. Nothing to log today.'), findsOneWidget);
      // The new day is paused as well, so "until tomorrow" is true.
      expect(app.read(todayProvider).paused, isTrue);
      await _tap(tester, find.text('Back to Today'));
      expect(find.byType(PausedNotice), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
    });
  });

  group('what is paused, said truthfully (BPS-3)', () {
    testWidgets('no part 2.1 pause: quiet until tomorrow', (tester) async {
      await _open(tester, Routes.safe, store: safeStore());
      expect(find.text('No reminders until tomorrow. Nothing to log today.'), findsOneWidget);
      expect(find.textContaining('stay paused'), findsNothing);
    });

    testWidgets('a part 2.1 pause: paused until the person turns it back on, and where', (tester) async {
      await _open(
        tester,
        Routes.safe,
        store: safeStore(rule: lithiumCaffeineStop.id, message: lithiumCaffeineStop.message, pause: _lithiumPause),
      );
      expect(find.textContaining('until tomorrow'), findsNothing);
      expect(
        find.text(
          'Reminders, welcome-back messages and goals stay paused until you turn them back on: '
          "Me › Reminder times and pauses › “I'm OK now”. Nothing to log today.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('the place it names really ends the pause', (tester) async {
      final app = await _open(tester, Routes.reminders, store: safeStore(pause: _lithiumPause));
      await _tap(tester, find.text("I'm OK now"));
      expect(app.read(safetyProvider).pause, isNull);
    });
  });

  group('Today after an emergency (round 2)', () {
    testWidgets('control: on an ordinary evening the 19:30 check-in shows, with one "Not today"', (tester) async {
      await _open(tester, Routes.today, now: DateTime(2026, 12, 16, 19, 40), store: demoStore());
      expect(find.textContaining('19:30'), findsOneWidget);
      expect(find.text('Add a meal'), findsOneWidget);
      // The banner's own "Not today"; the header's is hidden meanwhile.
      expect(find.text('Not today'), findsOneWidget);
    });

    testWidgets('no Undo and no reminder banner, even at a reminder\'s time', (tester) async {
      // 19:40: the 19:30 check-in would be due on an ordinary day.
      final evening = DateTime(2026, 12, 16, 19, 40);
      final app = await _open(
        tester,
        Routes.emergency,
        now: evening,
        store: _storeWithSafety(
          SafetyState(
            hold: true,
            events: [SafetyEvent(at: evening, message: chestPainStop.message, rule: chestPainStop.id)],
          ),
        ),
      );
      await tester.pump(NouriDurations.safeButtonDelay);
      await tester.pumpAndSettle();
      await _tap(tester, find.text("I'm safe now"));
      await _tap(tester, find.text('Back to Today'));
      expect(_location(tester), Routes.today);
      expect(find.text('Prompts paused until tomorrow. Nouri stays quiet, nothing is lost.'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
      expect(find.byType(ReminderBanner), findsOneWidget);
      expect(find.textContaining('19:30'), findsNothing);
      expect(find.text('Add a meal'), findsNothing);
      expect(app.read(todayProvider).paused, isTrue);
    });

    testWidgets('after a part 2.1 emergency the notice says the pause lasts until "I\'m OK now"', (tester) async {
      final app = await _open(
        tester,
        Routes.emergency,
        store: _storeWithSafety(
          SafetyState(
            hold: true,
            pause: _lithiumPause,
            events: [SafetyEvent(at: demoNow, message: lithiumCaffeineStop.message, rule: lithiumCaffeineStop.id)],
          ),
        ),
      );
      await tester.pump(NouriDurations.safeButtonDelay);
      await tester.pumpAndSettle();
      await _tap(tester, find.text("I'm safe now"));
      await _tap(tester, find.text('Back to Today'));
      expect(app.read(safetyPauseRecordProvider), isNotNull);
      expect(
        find.text(
          'Reminders, welcome-back messages and goals are paused after what you told Nouri. Turn them back on '
          "in Me › Reminder times and pauses › “I'm OK now”.",
        ),
        findsOneWidget,
      );
      expect(find.textContaining('until tomorrow'), findsNothing);
      expect(find.text('Undo'), findsNothing);
      // The row it names is on Me.
      await _tap(tester, find.text('Me'));
      expect(find.text('Reminder times and pauses', skipOffstage: false), findsOneWidget);
    });
  });

  group('the emergency\'s language and the form of address (B6)', () {
    testWidgets('a Romanian emergency, formal: Safe screen, tell sheet and note in Romanian', (tester) async {
      final opened = <Uri>[];
      final app = await _open(
        tester,
        Routes.safe,
        store: safeStore(
          lang: 'ro',
          message: chestPainStopRo.message,
          settings: demoSettings().copyWith(language: Language.romanian, address: Address.formal),
        ),
        overrides: [
          dialerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
      const copy = SafeCopy(lang: 'ro', address: Address.formal);
      expect(find.text('Bine că sunteți în siguranță.'), findsOneWidget);
      expect(find.text(copy.body), findsOneWidget);
      expect(find.text('Niciun memento până mâine. Nimic de notat azi.'), findsOneWidget);
      expect(find.text(copy.kept), findsOneWidget);
      expect(find.text('Înapoi la Azi'), findsOneWidget);
      expect(find.text("Glad you're safe."), findsNothing);
      expect(find.text('Să afle și Ana?'), findsOneWidget);
      await _tap(tester, find.text('Mesaj pentru Ana'));
      expect(find.text('Un mesaj pentru Ana'), findsOneWidget);
      expect(find.text('Îl trimiteți dumneavoastră. Nouri nu trimite nimic.'), findsOneWidget);
      expect(find.text('„${householdNote('ro')}”'), findsOneWidget);
      await _tap(tester, find.text('Deschideți e-mailul'));
      expect(opened.single.queryParameters['body'], householdNote('ro'));
      expect(opened.single.queryParameters['subject'], 'Vești de la mine');
      expect(find.text(copy.told('Ana')), findsOneWidget);
      expect(app.read(toldHouseholdProvider), isTrue);
    });

    testWidgets('a Romanian emergency, informal, with a part 2.1 pause', (tester) async {
      await _open(
        tester,
        Routes.safe,
        store: safeStore(
          lang: 'ro',
          rule: lithiumCaffeineStopRo.id,
          message: lithiumCaffeineStopRo.message,
          pause: _lithiumPause,
          settings: demoSettings().copyWith(language: Language.romanian),
        ),
      );
      expect(find.text('Bine că ești în siguranță.'), findsOneWidget);
      expect(
        find.text(
          'Mementourile, mesajele de revenire și obiectivele rămân oprite până le pornești din nou: '
          'Eu › Reminder times and pauses › „I\'m OK now”. Nimic de notat azi.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('până mâine'), findsNothing);
    });

    testWidgets('the emergency\'s language wins over the app\'s: English emergency, Romanian app', (tester) async {
      await _open(
        tester,
        Routes.safe,
        store: safeStore(settings: demoSettings().copyWith(language: Language.romanian)),
      );
      expect(find.text("Glad you're safe."), findsOneWidget);
    });

    testWidgets('the Me tab is named as the tab bar shows it: Romanian emergency, English app', (tester) async {
      await _open(
        tester,
        Routes.safe,
        store: safeStore(
          lang: 'ro',
          rule: lithiumCaffeineStopRo.id,
          message: lithiumCaffeineStopRo.message,
          pause: _lithiumPause,
        ),
      );
      expect(find.textContaining('Me › Reminder times and pauses › „I\'m OK now”'), findsOneWidget);
      expect(find.textContaining('Eu ›'), findsNothing);
    });

    test('the household note in both languages', () {
      expect(householdNote(), "I had a health scare and I'm OK now. Can you check on me?");
      expect(householdNote('en'), householdNote());
      expect(
        householdNote('ro'),
        'Am avut o problemă de sănătate care m-a speriat și acum sunt bine. Poți să vezi ce fac?',
      );
      expect(mailLink(householdNote('ro'), 'ro').queryParameters['subject'], 'Vești de la mine');
      expect(mailLink(householdNote()).queryParameters['subject'], 'Checking in');
    });

    test('English never changes with the form of address', () {
      const informal = SafeCopy(lang: 'en');
      const formal = SafeCopy(lang: 'en', address: Address.formal);
      expect(formal.headline, informal.headline);
      expect(formal.quiet(paused: true), informal.quiet(paused: true));
      expect(formal.tell(null), 'Tell someone');
    });
  });
}

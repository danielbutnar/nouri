// Audit prepass BC-1 and BC-4 on the setup steps.
// BC-1: 0003 part 4.1 says the binge-eating screen for weight goals is
// always asked. It is not built yet, so "Lose body fat" is not offered and a
// stored weight-loss goal is withheld everywhere it would show.
// BC-4: the setup Reminders step says how reminders really arrive on this
// device, with the Reminders page's own words (reminder_copy.dart).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/reminders/reminder_copy.dart';
import 'package:nouri/platform/notifications/reminder_delivery.dart';
import 'package:nouri/platform/notifications/reminder_notifications.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// A device that delivers notifications (Android, iOS, macOS, Windows).
class _NativeNotifications implements ReminderNotifications {
  _NativeNotifications({this.schedulesAhead = true});

  @override
  bool get delivers => true;

  @override
  final bool schedulesAhead;

  @override
  Future<void> initialize({required void Function(NotificationAnswer) onAnswer, VoidCallback? onStoredAnswers}) async {}

  @override
  Future<List<NotificationAnswer>> takeBackgroundAnswers() async => const [];

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool?> isAllowed() async => true;

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<void> schedule(Reminder reminder, String message) async {}

  @override
  Future<void> cancel(Reminder reminder) async {}

  @override
  Future<void> cancelAllExcept(Iterable<Reminder> keep) async {}
}

/// A screened adult (negative SCOFF, "no" history) with a height and weight.
Profile screenedAdult({Set<Goal> goals = const {}}) =>
    demoProfile().copyWith(heightCm: 180, weightKg: 80, consent: const Consent(body: true), goals: goals);

Future<ProviderContainer> openAt(
  WidgetTester tester,
  String location, {
  Profile? profile,
  List<Override> overrides = const [],
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = storeWith((records) => records.save(profileRecord, profile ?? screenedAdult()));
  final container = ProviderContainer(
    overrides: [
      ...testOverrides(store: store),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

const bingeReason =
    'Weight-loss goals are off until the last questions about eating are answered (you can answer them in Me, '
    'Your answers). Nouri helps with everything else.';

void main() {
  group('BC-1: no weight-loss goal without the binge-eating screen (0003 part 4.1)', () {
    testWidgets('the goal step does not offer "Lose body fat" and says why, kindly', (tester) async {
      final c = await openAt(tester, Routes.setup(SetupStep.goals, editing: true));
      expect(find.text('What do you want from Nouri?'), findsOneWidget);
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.text('Everyday health'), findsOneWidget);
      expect(find.text(bingeReason), findsOneWidget);
      // The reason names no condition or result.
      for (final word in ['binge', 'disorder', 'BED', 'screen', 'diagnos']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      expect(c.read(gatesProvider).deficitBlocks, {DeficitBlock.bingeScreenMissing});
    });

    testWidgets('once a negative binge-eating screen exists, the goal is offered again', (tester) async {
      await openAt(
        tester,
        Routes.setup(SetupStep.goals, editing: true),
        overrides: [bingeScreenProvider.overrideWithValue(BingeScreen.negative)],
      );
      expect(find.text('Lose body fat'), findsOneWidget);
      expect(find.textContaining('Weight-loss goals are off'), findsNothing);
    });

    testWidgets('declined or positive keeps it off', (tester) async {
      for (final binge in [BingeScreen.declined, BingeScreen.positive]) {
        final c = await openAt(
          tester,
          Routes.setup(SetupStep.goals, editing: true),
          overrides: [bingeScreenProvider.overrideWithValue(binge)],
        );
        expect(find.text('Lose body fat'), findsNothing, reason: '$binge');
        expect(c.read(gatesProvider).weightLossAllowed, isFalse, reason: '$binge');
        await tester.pumpWidget(const SizedBox());
      }
    });

    // Phase 6b verify round 2 (EV2-1): a "Rather not say" was already asked,
    // so it is not told to answer the questions; no result is named.
    testWidgets('declined: the reason names no result and does not ask again', (tester) async {
      await openAt(
        tester,
        Routes.setup(SetupStep.goals, editing: true),
        overrides: [bingeScreenProvider.overrideWithValue(BingeScreen.declined)],
      );
      expect(
        find.textContaining('Weight-loss goals are off because of what you told Nouri about eating'),
        findsOneWidget,
      );
      expect(find.textContaining('last questions about eating'), findsNothing);
    });

    testWidgets('a stored weight-loss goal is withheld: not selected, not named back, kept in storage on save', (
      tester,
    ) async {
      final c = await openAt(
        tester,
        Routes.setup(SetupStep.goals, editing: true),
        profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}),
      );
      expect(c.read(gatesProvider).allowedGoals(c.read(profileProvider).goals), {Goal.everydayHealth});
      expect(find.text('Lose body fat'), findsNothing);
      await tester.ensureVisible(find.text('Save').first);
      await tester.tap(find.text('Save').first);
      await tester.pumpAndSettle();
      // Kept stored so it can come back once the binge-eating screen allows
      // it; still withheld from everything that reads goals.
      expect(c.read(profileProvider).goals, {Goal.loseWeight, Goal.everydayHealth});
      expect(c.read(gatesProvider).allowedGoals(c.read(profileProvider).goals), {Goal.everydayHealth});
    });

    testWidgets('no eating answers yet: the reason is still the binge-eating screen, not "until answered"', (
      tester,
    ) async {
      final c = await openAt(
        tester,
        Routes.setup(SetupStep.goals, editing: true),
        profile: Profile(
          birthDate: DateTime.utc(1990, 5, 1),
          sex: Sex.male,
          heightCm: 180,
          weightKg: 80,
          consent: const Consent(body: true),
          completedOn: DateTime.utc(2026, 12, 16),
        ),
      );
      expect(
        c.read(gatesProvider).deficitBlocks,
        containsAll({DeficitBlock.notScreened, DeficitBlock.bingeScreenMissing}),
      );
      expect(find.text(bingeReason), findsOneWidget);
      expect(find.textContaining('until the eating questions are answered'), findsNothing);
    });

    testWidgets('"Your answers" does not name a stored weight-loss goal, but says why it is off', (tester) async {
      await openAt(tester, Routes.me, profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}));
      await tester.ensureVisible(find.text('Your answers'));
      await tester.tap(find.text('Your answers'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Lose body fat'), findsNothing);
      expect(
        find.text(
          'Everyday health · weight-loss goal off until the last questions about eating are answered (you can answer '
          'them in Me, Your answers)',
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('BC-1: the habit plan does not name a stored weight-loss goal', (tester) async {
    await openAt(tester, Routes.habit(), profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}));
    expect(find.text('Make a plan'), findsOneWidget);
    expect(find.textContaining('You want: everyday health.'), findsOneWidget);
    expect(find.textContaining('lose body fat'), findsNothing);
  });

  group('BC-4: the setup Reminders step says how reminders really arrive', () {
    testWidgets('web and in-app only: the in-app wording, never "cannot send reminders"', (tester) async {
      await openAt(tester, Routes.setup(SetupStep.reminders, editing: true));
      expect(find.text('How many reminders a day?'), findsOneWidget);
      expect(find.text(deliveryNote(const InAppOnlyNotifications())), findsOneWidget);
      expect(find.textContaining('Reminders show inside Nouri: a short note on Today'), findsOneWidget);
      // True for the website only: the Android app notifies with no server.
      expect(find.textContaining('This website cannot send notifications'), findsOneWidget);
      expect(find.textContaining('Nouri server'), findsNothing);
      expect(find.textContaining('this time'), findsNothing);
      expect(find.textContaining('cannot send reminders'), findsNothing);
    });

    testWidgets('"No reminders": no delivery note, since nothing is delivered', (tester) async {
      await openAt(tester, Routes.setup(SetupStep.reminders, editing: true));
      await tester.tap(find.text('No reminders'));
      await tester.pumpAndSettle();
      expect(find.text(deliveryNote(const InAppOnlyNotifications())), findsNothing);
      await tester.tap(find.text('1 a day, at dinner'));
      await tester.pumpAndSettle();
      expect(find.text(deliveryNote(const InAppOnlyNotifications())), findsOneWidget);
    });

    testWidgets('a native device: notifications at their time', (tester) async {
      final native = _NativeNotifications();
      await openAt(
        tester,
        Routes.setup(SetupStep.reminders, editing: true),
        overrides: [reminderNotificationsProvider.overrideWithValue(native)],
      );
      expect(find.text(deliveryNote(native)), findsOneWidget);
      expect(find.textContaining('Reminders come as a notification at their time'), findsOneWidget);
      expect(find.textContaining('cannot send reminders'), findsNothing);
    });

    testWidgets('a device that notifies only while Nouri is open says so', (tester) async {
      final open = _NativeNotifications(schedulesAhead: false);
      await openAt(
        tester,
        Routes.setup(SetupStep.reminders, editing: true),
        overrides: [reminderNotificationsProvider.overrideWithValue(open)],
      );
      expect(find.text(deliveryNote(open)), findsOneWidget);
      expect(find.textContaining('while Nouri is open'), findsOneWidget);
    });
  });
}

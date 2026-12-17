// Audit prepass BC-1 and BC-4 on the setup steps.
// BC-1 and SG-21: 0003 part 4.1 says the binge-eating screen for weight
// goals is always asked. The gates read the stored answer
// (EatingScreen.binge): only a negative answer lets "Lose body fat" be
// offered; not answered, declined or positive withholds it, and a stored
// weight-loss goal is withheld everywhere it would show.
// BC-4: the setup Reminders step says how reminders really arrive on this
// device, with the Reminders page's own words (reminder_copy.dart).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/design/design.dart';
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

/// A screened adult (negative SCOFF, "no" history, binge-eating questions
/// answered [binge]) with a height and weight.
Profile screenedAdult({Set<Goal> goals = const {}, BingeScreen binge = BingeScreen.negative}) => demoProfile().copyWith(
  heightCm: 180,
  weightKg: 80,
  consent: const Consent(body: true),
  goals: goals,
  eatingScreen: EatingScreen(
    takenOn: DateTime.utc(2026, 12, 16),
    positive: false,
    history: EatingDisorderHistory.no,
    restrictsForOtherReasons: false,
    binge: binge,
  ),
);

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

/// "No" to the history question, the five SCOFF items, the ARFID question
/// and the first binge-eating question: eight chips in order.
Future<void> answerAllNo(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    final no = find.widgetWithText(NouriChoiceChip, 'No').at(i);
    await tester.ensureVisible(no);
    await tester.pumpAndSettle();
    await tester.tap(no);
    await tester.pumpAndSettle();
  }
}

const unansweredReason =
    'Weight-loss goals are off until all the eating questions are answered (you can answer them in Me, under '
    '"Your answers"). Nouri helps with everything else.';

void main() {
  group('BC-1 and SG-21: no weight-loss goal unless the stored binge-eating answer is negative (0003 part 4.1)', () {
    testWidgets('an existing user who never answered them: no "Lose body fat", and a true, kind why', (tester) async {
      final c = await openAt(
        tester,
        Routes.setup(SetupStep.goals, editing: true),
        profile: screenedAdult(binge: BingeScreen.notAvailable),
      );
      expect(find.text('What do you want from Nouri?'), findsOneWidget);
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.text('Everyday health'), findsOneWidget);
      expect(find.text(unansweredReason), findsOneWidget);
      // The reason names no condition or result.
      for (final word in ['binge', 'disorder', 'BED', 'screen', 'diagnos']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      expect(c.read(gatesProvider).deficitBlocks, {DeficitBlock.notScreened});
      expect(c.read(gatesProvider).numbersLocks, {NumbersLock.notScreened});
    });

    testWidgets('a negative answer offers the goal', (tester) async {
      await openAt(tester, Routes.setup(SetupStep.goals, editing: true));
      expect(find.text('Lose body fat'), findsOneWidget);
      expect(find.textContaining('Weight-loss goals are off'), findsNothing);
    });

    testWidgets('declined or positive keeps it off, as an eating answer', (tester) async {
      for (final binge in [BingeScreen.declined, BingeScreen.positive]) {
        final c = await openAt(
          tester,
          Routes.setup(SetupStep.goals, editing: true),
          profile: screenedAdult(binge: binge),
        );
        expect(find.text('Lose body fat'), findsNothing, reason: '$binge');
        expect(c.read(gatesProvider).weightLossAllowed, isFalse, reason: '$binge');
        expect(c.read(gatesProvider).deficitBlocks, {DeficitBlock.eatingAnswers}, reason: '$binge');
        expect(c.read(gatesProvider).suggestGp, binge == BingeScreen.positive, reason: '$binge');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a stored weight-loss goal is withheld: not selected, not named back, kept in storage on save', (
      tester,
    ) async {
      final c = await openAt(
        tester,
        Routes.setup(SetupStep.goals, editing: true),
        profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}, binge: BingeScreen.notAvailable),
      );
      expect(c.read(gatesProvider).allowedGoals(c.read(profileProvider).goals), {Goal.everydayHealth});
      expect(find.text('Lose body fat'), findsNothing);
      await tester.ensureVisible(find.text('Save').first);
      await tester.tap(find.text('Save').first);
      await tester.pumpAndSettle();
      // Kept stored so it can come back once the binge-eating questions are
      // answered negative; still withheld from everything that reads goals.
      expect(c.read(profileProvider).goals, {Goal.loseWeight, Goal.everydayHealth});
      expect(c.read(gatesProvider).allowedGoals(c.read(profileProvider).goals), {Goal.everydayHealth});
    });

    testWidgets('no eating answers at all: the same true reason', (tester) async {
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
      expect(c.read(gatesProvider).deficitBlocks, {DeficitBlock.notScreened});
      expect(find.text(unansweredReason), findsOneWidget);
    });

    testWidgets('"Your answers" does not name a stored weight-loss goal, says why, and offers the questions', (
      tester,
    ) async {
      await openAt(
        tester,
        Routes.me,
        profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}, binge: BingeScreen.notAvailable),
      );
      await tester.ensureVisible(find.text('Your answers'));
      await tester.tap(find.text('Your answers'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Lose body fat'), findsNothing);
      expect(
        find.text(
          'Everyday health · weight-loss goal off until all the eating questions are answered (you can answer them '
          'in Me, under "Your answers")',
        ),
        findsOneWidget,
      );
      expect(find.text('Answered 16 December 2026 · the last three are not answered yet'), findsOneWidget);
    });

    testWidgets('an existing user answers the binge-eating questions from Your answers; the goal comes back', (
      tester,
    ) async {
      final c = await openAt(
        tester,
        Routes.me,
        profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}, binge: BingeScreen.notAvailable),
      );
      await tester.ensureVisible(find.text('Your answers'));
      await tester.tap(find.text('Your answers'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Questions about eating'));
      await tester.tap(find.text('Questions about eating'));
      await tester.pumpAndSettle();
      expect(find.text(bingeLostControlQuestion), findsOneWidget);
      // Every "No": the history question, the five SCOFF, the ARFID and Q1.
      await answerAllNo(tester);
      await tester.ensureVisible(find.text('Save').first);
      await tester.tap(find.text('Save').first);
      await tester.pumpAndSettle();
      expect(c.read(profileProvider).eatingScreen!.binge, BingeScreen.negative);
      expect(c.read(gatesProvider).weightLossAllowed, isTrue);
      expect(c.read(gatesProvider).allowedGoals(c.read(profileProvider).goals), {Goal.loseWeight, Goal.everydayHealth});
    });

    testWidgets('a retake never relaxes: a declined answer stays declined after an all-"No" retake', (tester) async {
      final c = await openAt(
        tester,
        Routes.setup(SetupStep.eatingQuestions, editing: true),
        profile: screenedAdult(binge: BingeScreen.declined),
      );
      await answerAllNo(tester);
      await tester.ensureVisible(find.text('Save').first);
      await tester.tap(find.text('Save').first);
      await tester.pumpAndSettle();
      expect(c.read(profileProvider).eatingScreen!.binge, BingeScreen.declined);
      expect(c.read(gatesProvider).weightLossAllowed, isFalse);
    });
  });

  testWidgets('BC-1: the habit plan does not name a stored weight-loss goal', (tester) async {
    await openAt(
      tester,
      Routes.habit(),
      profile: screenedAdult(goals: {Goal.loseWeight, Goal.everydayHealth}, binge: BingeScreen.notAvailable),
    );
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

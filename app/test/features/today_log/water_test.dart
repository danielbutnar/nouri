// Today › Water: every control, the range and its reasons for each kind of
// answer, and the safety rules from research/areas/08-hydration.md (a
// clinician's limit wins, no target where a doctor decides or where the
// eating answers ask for neutral logging, a gentle note on very large days).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/onboarding/answers_screen.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/features/today_log/water_copy.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:nouri/features/today_log/widgets/week_cards.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NouriApp)), listen: false);

/// Opens the water page on [store] (default: the demo day, 5 glasses).
Future<void> _open(WidgetTester tester, {UserDataRepository? store, String location = Routes.water}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store),
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  // Today builds lazily; the water card sits under the week.
  if (location == Routes.today) {
    await tester.scrollUntilVisible(find.byType(WaterCard), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }
}

/// The demo store with [profile] in place of the demo profile.
UserDataRepository _withProfile(Profile profile) {
  final store = demoStore();
  unawaited(UserRecords(store, clock: () => demoNow).save(profileRecord, profile));
  return store;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

int _ml(WidgetTester tester) => _container(tester).read(todayWaterProvider);

void main() {
  testWidgets("shows today's drinks, the range and why", (tester) async {
    await _open(tester);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('1,25'), findsNWidgets(2), reason: 'the big number, and today in the week');
    expect(find.text('litres · 5 glasses'), findsOneWidget);
    expect(find.text('Your range: 1,75 to 2 l of drinks a day'), findsOneWidget);
    expect(find.text('WHY THIS RANGE'), findsOneWidget);
    expect(find.textContaining('The EU reference (EFSA) for men is about 2,5 litres'), findsOneWidget);
    expect(find.text(whyARange), findsOneWidget);
    await tester.ensureVisible(find.text('HOT DAYS AND EXERCISE'));
    expect(find.text(heatAndExercise.last), findsOneWidget);
    await tester.ensureVisible(find.text(whatCounts.first));
    await tester.ensureVisible(find.text(whenToGetHelp.first));
    expect(find.text(overdrinkingNote), findsNothing);
  });

  testWidgets('one more and one less change today by the chosen size; less stops at 0', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('One more glass'));
    expect(_ml(tester), 1500);
    expect(find.text('litres · 6 glasses'), findsOneWidget);
    await _tap(tester, find.text('One glass less'));
    expect(_ml(tester), 1250);

    // A bottle: + adds 500 ml, and the labels follow.
    await _tap(tester, find.text('Bottle 500'));
    expect(_container(tester).read(waterLogProvider).size, DrinkSize.bottle);
    expect(find.text('500 ml a tap'), findsOneWidget);
    await _tap(tester, find.text('One more bottle'));
    expect(_ml(tester), 1750);
    expect(find.text('litres · 3,5 bottles'), findsOneWidget);
    await _tap(tester, find.text('Cup 150'));
    expect(find.text('One more cup'), findsOneWidget);
    await _tap(tester, find.text('Glass 250'));

    for (var i = 0; i < 8; i++) {
      await _tap(tester, find.text('One glass less'));
    }
    expect(_ml(tester), 0);
    // At 0 the less button is off, not a button that does nothing.
    final less = tester.widget<Opacity>(
      find.ancestor(of: find.text('One glass less'), matching: find.byType(Opacity)).first,
    );
    expect(less.opacity, lessThan(1));
  });

  testWidgets('the week shows seven days, today last, empty days empty', (tester) async {
    await _open(tester);
    await tester.ensureVisible(find.text('THIS WEEK'));
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1,25'), findsNWidgets(2), reason: 'the big number and today in the week');
    expect(find.bySemanticsLabel('Wednesday: 1,25 l'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuesday: nothing added'), findsOneWidget);
    expect(find.text('$weekNote Litres a day; the band is your range.'), findsOneWidget);
  });

  testWidgets('a very large day gets the gentle note, never praise', (tester) async {
    await _open(tester);
    _container(tester).read(waterLogProvider.notifier).addMl(4000);
    await tester.pumpAndSettle();
    expect(find.text(overdrinkingNote), findsOneWidget);
  });

  testWidgets('a clinician fluid limit: their words, no range, no "drink more" advice', (tester) async {
    await _open(
      tester,
      store: _withProfile(
        demoProfile().copyWith(
          consent: const Consent(conditionsAndMedicines: true),
          conditions: const {Condition.heartFailure},
          limits: const [ClinicianLimit(LimitKind.fluid, '1.5 litres a day')],
        ),
      ),
    );
    expect(find.text('Counted against the limit your doctor set'), findsOneWidget);
    expect(find.text('WHY THERE IS NO TARGET'), findsOneWidget);
    expect(find.textContaining('“1.5 litres a day”'), findsOneWidget);
    expect(find.text('HOT DAYS AND EXERCISE'), findsNothing);
    expect(find.textContaining('Your range'), findsNothing);
    await _tap(tester, find.text('Your answers'));
    expect(find.byType(AnswersScreen), findsOneWidget);
  });

  testWidgets('heart, kidney or liver disease without a limit: no target, ask the doctor', (tester) async {
    await _open(
      tester,
      store: _withProfile(
        demoProfile().copyWith(
          consent: const Consent(conditionsAndMedicines: true),
          conditions: const {Condition.kidneyDisease},
        ),
      ),
      location: Routes.today,
    );
    expect(tester.widget<WaterCard>(find.byType(WaterCard)).unit, 'glasses today');
    expect(tester.widget<WaterCard>(find.byType(WaterCard)).drops, 0);
    await _tap(tester, find.text('WATER'));
    expect(find.text('Counted, with no target'), findsOneWidget);
    expect(find.textContaining('how much to drink is for your doctor to say'), findsOneWidget);
    expect(find.text('HOT DAYS AND EXERCISE'), findsNothing);
  });

  testWidgets('eating answers: neutral counting, no target, no band on the week', (tester) async {
    await _open(
      tester,
      store: _withProfile(
        demoProfile().copyWith(
          eatingScreen: EatingScreen(
            takenOn: DateTime.utc(2026, 12, 16),
            positive: false,
            history: EatingDisorderHistory.ratherNotSay,
            restrictsForOtherReasons: false,
          ),
        ),
      ),
    );
    expect(find.text('Counted, with no target'), findsOneWidget);
    expect(find.textContaining('Nouri counts drinks here without a target'), findsOneWidget);
    await tester.ensureVisible(find.text('THIS WEEK'));
    expect(find.text('$weekNote Litres a day.'), findsOneWidget);
    expect(find.text('Your answers'), findsNothing);
  });

  testWidgets('older adults: "at least", with the reason', (tester) async {
    await _open(tester, store: _withProfile(demoProfile().copyWith(birthDate: DateTime.utc(1950, 3, 1))));
    expect(find.text('Your range: at least 2 l of drinks a day'), findsOneWidget);
    expect(find.textContaining('From 65, thirst gets quieter'), findsOneWidget);
  });

  testWidgets('Back returns to Today', (tester) async {
    await _open(tester);
    await _tap(tester, find.bySemanticsLabel('Back'));
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('the week bars stand on the bottom, so a small day looks small', (tester) async {
    await _open(tester);
    await tester.ensureVisible(find.text('THIS WEEK'));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.bySemanticsLabel(RegExp(r': 1,25 l$')));
    final label = tester.getRect(find.text('Today'));
    expect(bar.bottom, closeTo(label.top - 8, 1), reason: 'the bar ends just above its day');
    expect(bar.height, lessThan(96 * 0.75), reason: '1,25 l of a 2 l scale is not a full bar');
  });

  testWidgets('on a 320 px phone the buttons stack and nothing overflows', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const NouriApp(initialLocation: Routes.water),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('One more glass')).dy,
      lessThan(tester.getTopLeft(find.text('One glass less')).dy),
    );
    await tester.ensureVisible(find.text('Today'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets("Today's card: one less is off at 0, not a dead button", (tester) async {
    await _open(tester, location: Routes.today);
    NouriTap less() =>
        tester.widget<NouriTap>(find.byWidgetPredicate((w) => w is NouriTap && w.semanticLabel == 'One glass less'));
    expect(less().onTap, isNotNull);
    _container(tester).read(waterLogProvider.notifier).addMl(-_ml(tester));
    await tester.pumpAndSettle();
    expect(_ml(tester), 0);
    expect(less().onTap, isNull);
    // A tap on the off button does nothing: it does not fall through to the
    // card and open the water page.
    await tester.tap(find.bySemanticsLabel('One glass less'));
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.text('So far today'.toUpperCase()), findsNothing);
  });
}

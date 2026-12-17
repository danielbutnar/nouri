// Goldens at 390 x 844 of the cutting-down screens (phase 8): the picker in
// the family build and with the flag, setup pages, the card on Today for
// caffeine and for sweets, the lapse sheet and the check-in's red-flag
// questions.
// Regenerate: flutter test --update-goldens test/features/cut_down
@Tags(['golden'])
library;

import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/cut_down/cut_down_card.dart';
import 'package:nouri/features/cut_down/cut_down_copy.dart';
import 'package:nouri/features/cut_down/cut_down_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

const _allKinds = {...CutDownKind.values};

final _today = DateTime.utc(2026, 12, 16);

Future<void> _golden(String name) => expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<void> _open(
  WidgetTester tester,
  String location, {
  UserDataRepository? store,
  Set<CutDownKind> cutDown = const {CutDownKind.caffeine},
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store ?? setUpStore(), cutDown: cutDown),
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// Medicines known as none, and [record]. With [bingeAnswered] false the
/// binge-eating questions are not answered ("Not now", or a profile saved
/// before they existed): the gates read that as not screened (SG-21), and
/// sweets, sweet drinks and fast food start swap-first, the state these
/// goldens were drawn in.
MemoryUserDataRepository _store(CutDownRecord record, {bool bingeAnswered = true}) => storeWith((records) {
  final base = demoProfile().copyWith(consent: const Consent(conditionsAndMedicines: true), noMedicines: true);
  final screen = base.eatingScreen!;
  unawaited(
    records.save(
      profileRecord,
      bingeAnswered
          ? base
          : base.copyWith(
              eatingScreen: EatingScreen(
                takenOn: screen.takenOn,
                positive: screen.positive,
                history: screen.history,
                restrictsForOtherReasons: screen.restrictsForOtherReasons,
              ),
            ),
    ),
  );
  unawaited(records.save(cutDownRecord, record));
});

final _caffeine = CutDownRecord(
  goal: CutDownGoal(
    kind: CutDownKind.caffeine,
    startedOn: addDays(_today, -10),
    baseline: [for (final slot in DaySlot.values) DrinkAt.atSlot(CaffeineDrink.filterCoffee, slot)],
    caffeineEnd: const CaffeineEndGoal.lessCoffee(2),
    week: 1,
    stepOn: addDays(_today, -1),
    swap: 'Decaf in the same cup',
  ),
);

final _sweets = CutDownRecord(
  goal: CutDownGoal(
    kind: CutDownKind.sweets,
    startedOn: addDays(_today, -3),
    usualPerWeek: 14,
    steps: [GoalStep(from: addDays(_today, -3), weekly: 11)],
    end: const EndGoal.oneADay(),
    swap: 'A hot drink',
  ),
  events: [
    CountedEvent(date: _today, minute: 8 * 60 + 30),
    CountedEvent(date: addDays(_today, -1), minute: 15 * 60, count: 2),
  ],
);

Future<void> _toCard(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(CutDownCard));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('picker, family build', (tester) async {
    await _open(tester, Routes.cutDown);
    await _golden('cut_down_picker');
  });

  testWidgets('picker, all goals, one running', (tester) async {
    await _open(tester, Routes.cutDown, cutDown: _allKinds, store: _store(_sweets, bingeAnswered: false));
    await _golden('cut_down_picker_all');
  });

  testWidgets('setup: in your words', (tester) async {
    await _open(tester, Routes.cutDownKind(CutDownKind.caffeine));
    await _golden('cut_down_setup_words');
  });

  testWidgets('setup: a usual day of coffee', (tester) async {
    await _open(tester, Routes.cutDownKind(CutDownKind.caffeine), store: _store(const CutDownRecord()));
    await _tap(tester, find.text(nextLabel));
    await _tap(tester, find.text(nextLabel));
    for (final slot in ['Morning', 'Midday', 'Afternoon', 'Evening']) {
      await _tap(tester, find.text(slot));
      await _tap(tester, find.text(addDrinkLabel));
    }
    await tester.ensureVisible(find.text(nextLabel));
    await tester.pumpAndSettle();
    await _golden('cut_down_setup_baseline');
    await _tap(tester, find.text(nextLabel));
    await _tap(tester, find.text('Less coffee'));
    await _tap(tester, find.text(nextLabel));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await _golden('cut_down_setup_taper');
  });

  testWidgets('setup: the sweet-drinks goal', (tester) async {
    await _open(
      tester,
      Routes.cutDownKind(CutDownKind.sweetDrinks),
      cutDown: _allKinds,
      store: _store(const CutDownRecord(), bingeAnswered: false),
    );
    for (var i = 0; i < 4; i++) {
      await _tap(tester, find.text(nextLabel));
    }
    await _golden('cut_down_setup_goal');
  });

  testWidgets('Today: the caffeine card', (tester) async {
    await _open(tester, Routes.today, store: _store(_caffeine));
    await _toCard(tester);
    await _golden('cut_down_card_caffeine');
  });

  testWidgets('Today: the sweets card', (tester) async {
    await _open(tester, Routes.today, cutDown: _allKinds, store: _store(_sweets));
    await _toCard(tester);
    await _golden('cut_down_card_sweets');
  });

  testWidgets('the lapse sheet', (tester) async {
    await _open(tester, Routes.today, cutDown: _allKinds, store: _store(_sweets));
    await _tap(tester, find.text(moreThanPlannedLabel));
    await _tap(tester, find.text(lostControlChip));
    await _golden('cut_down_lapse');
  });

  testWidgets('the check-in: red-flag questions first', (tester) async {
    await _open(tester, Routes.today, store: _store(_caffeine));
    await _tap(tester, find.text(somethingWrongLabel));
    await _tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.veryBad)));
    await _golden('cut_down_check_in');
  });
}

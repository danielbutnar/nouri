// Audit BPS-13: switching a whole approach off stays one tap, and the toast
// offers Undo for a few seconds that brings back the exact choice. After
// the toast ends the choice is gone (README §8 "Store the least"), and a
// consent withdrawal or "Delete all my data" during the toast never brings
// anything back (0003 part 6).

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart' show Navigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/conditions/conditions_flags.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';

import 'conditions_support.dart';

void main() {
  // Answers, switches and both dates, so "exact" is checked field by field
  // through ApproachChoice equality.
  final rich = ApproachChoice(
    startedOn: today.subtract(const Duration(days: 20)),
    offChanges: {'adhd.short-tone'},
    onChanges: {'adhd.up-to-three'},
    answers: const InsideAnswers(
      takesStimulant: true,
      doseMinute: 8 * 60,
      wearOffMinute: 14 * 60,
      wantsUpToThree: true,
    ),
    stillUsefulAskedOn: today.subtract(const Duration(days: 3)),
  );
  ApproachState richState() => ApproachState({Condition.adhd: rich});

  ApproachState saved(MemoryUserDataRepository store) {
    final json = storedApproaches(store);
    return json == null ? ApproachState.empty : ApproachState.fromJson(json['data']! as Map<String, Object?>);
  }

  group('on the screen', () {
    testWidgets('Undo brings back the exact choice, stored again', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('ADHD'));
      expect(app.read(approachesProvider).choices, isEmpty);
      expect(saved(store).choices, isEmpty, reason: 'deleted from the store at once');
      expect(anyText('Switched off. Nouri works as before for ADHD.'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tapOn(tester, find.text('Undo'));
      expect(app.read(approachesProvider).choices[Condition.adhd], rich);
      expect(saved(store).choices[Condition.adhd], rich);
      expect(anyText('Back on, as it was.'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
      expect(app.read(approachesProvider.notifier).holdsStopped, isFalse);
      expect(find.text('ADHD'), findsOneWidget);
    });

    testWidgets('after the toast ends the choice is gone and nothing is held', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('ADHD'));
      expect(app.read(approachesProvider.notifier).holdsStopped, isTrue);
      await tester.pump(ApproachesController.undoWindow);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(app.read(approachesProvider.notifier).holdsStopped, isFalse);
      expect(app.read(approachesProvider).choices, isEmpty);
      expect(saved(store).choices, isEmpty);
    });

    testWidgets('consent withdrawn during the toast: Undo brings nothing back', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('ADHD'));
      app
          .read(profileProvider.notifier)
          .save(app.read(profileProvider).copyWith(consent: const Consent(), conditions: const {}));
      await tester.pump();
      expect(app.read(approachesProvider.notifier).holdsStopped, isFalse);
      // The toast is still up: its Undo must bring nothing back.
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(anyText('Nothing to bring back'), findsOneWidget);
      expect(app.read(approachesProvider).choices, isEmpty);
      expect(storedApproaches(store), isNull);
    });

    testWidgets('leaving the screen ends the toast and lets the choice go', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('ADHD'));
      await tester.pump(const Duration(seconds: 1));
      GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.me);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(app.read(approachesProvider.notifier).holdsStopped, isFalse);
    });

    testWidgets('"Still useful?" Switch off offers the same Undo', (tester) async {
      final due = ApproachChoice(startedOn: today.subtract(const Duration(days: stillUsefulDays + 1)));
      final store = storeFor(reporting({Condition.adhd}), approaches: ApproachState({Condition.adhd: due}));
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('Switch off'));
      expect(app.read(approachesProvider).choices, isEmpty);
      await tapOn(tester, find.text('Undo'));
      expect(app.read(approachesProvider).choices[Condition.adhd], due);
    });
  });

  group('the controller', () {
    ProviderContainer containerFor(MemoryUserDataRepository store) {
      final c = ProviderContainer(
        overrides: [
          ...testOverrides(store: store, demo: false),
          enabledConditionsProvider.overrideWithValue(allWave1),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    testWidgets('a token works once, and only the latest one works', (tester) async {
      final both = ApproachState({Condition.adhd: rich, Condition.depression: ApproachChoice(startedOn: today)});
      final store = storeFor(reporting({Condition.adhd, Condition.depression}), approaches: both);
      final c = containerFor(store);
      final approaches = c.read(approachesProvider.notifier);
      final first = approaches.stop(Condition.adhd)!;
      final second = approaches.stop(Condition.depression)!;
      expect(approaches.undoStop(first), isFalse, reason: 'a later switch-off ends the earlier Undo');
      expect(approaches.undoStop(second), isTrue);
      expect(approaches.holdsStopped, isFalse, reason: 'Undo used: nothing held any more');
      expect(approaches.undoStop(second), isFalse);
      expect(c.read(approachesProvider).choices.keys, [Condition.depression]);
      expect(approaches.stop(Condition.adhd), isNull, reason: 'nothing on, nothing to undo');
    });

    testWidgets('the window ends on its own, toast or not', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final c = containerFor(store);
      final approaches = c.read(approachesProvider.notifier);
      final token = approaches.stop(Condition.adhd)!;
      await tester.pump(ApproachesController.undoWindow);
      expect(approaches.holdsStopped, isFalse);
      expect(approaches.undoStop(token), isFalse);
      expect(c.read(approachesProvider).choices, isEmpty);
    });

    testWidgets('forgetStopped lets go at once', (tester) async {
      final c = containerFor(storeFor(reporting({Condition.adhd}), approaches: richState()));
      final approaches = c.read(approachesProvider.notifier);
      final token = approaches.stop(Condition.adhd)!;
      approaches.forgetStopped(Object());
      expect(approaches.holdsStopped, isTrue, reason: 'another token changes nothing');
      approaches.forgetStopped(token);
      expect(approaches.holdsStopped, isFalse);
      expect(approaches.undoStop(token), isFalse);
    });

    testWidgets('consent withdrawn and given again within the window: nothing comes back', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final c = containerFor(store);
      final token = c.read(approachesProvider.notifier).stop(Condition.adhd)!;
      final profile = c.read(profileProvider);
      c.read(profileProvider.notifier).save(profile.copyWith(consent: const Consent(), conditions: const {}));
      expect(c.read(approachesProvider), ApproachState.empty);
      c.read(profileProvider.notifier).save(profile);
      expect(c.read(availableConditionsProvider), contains(Condition.adhd));
      expect(c.read(approachesProvider.notifier).undoStop(token), isFalse);
      expect(c.read(approachesProvider), ApproachState.empty);
      await tester.pump();
      expect(saved(store).choices, isEmpty);
    });

    testWidgets('consent withdrawn, Undo before anything reads the approaches again: nothing comes back', (
      tester,
    ) async {
      // The withdrawal marks the controller for a rebuild but does not run
      // it; Undo must still refuse, on the consent itself.
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final c = containerFor(store);
      final approaches = c.read(approachesProvider.notifier);
      final token = approaches.stop(Condition.adhd)!;
      final profile = c.read(profileProvider);
      c.read(profileProvider.notifier).save(profile.copyWith(consent: const Consent(), conditions: const {}));
      expect(approaches.undoStop(token), isFalse);
      expect(approaches.holdsStopped, isFalse);
      expect(c.read(approachesProvider), ApproachState.empty);
      await tester.pump();
      expect(storedApproaches(store), isNull);
    });

    testWidgets('"Delete all my data" within the window: nothing comes back', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final c = containerFor(store);
      final token = c.read(approachesProvider.notifier).stop(Condition.adhd)!;
      await c.read(userRecordsProvider).deleteAll();
      c.invalidate(userRecordsProvider);
      expect(c.read(approachesProvider.notifier).undoStop(token), isFalse);
      expect(c.read(approachesProvider.notifier).holdsStopped, isFalse);
      await tester.pump();
      expect(store.documents, isEmpty);
    });

    testWidgets('started again within the window: Undo does not overwrite it', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: richState());
      final c = containerFor(store);
      final approaches = c.read(approachesProvider.notifier);
      final token = approaches.stop(Condition.adhd)!;
      final fresh = ApproachChoice(startedOn: today);
      expect(approaches.start(Condition.adhd, fresh), isTrue);
      expect(approaches.undoStop(token), isFalse);
      expect(c.read(approachesProvider).choices[Condition.adhd], fresh);
    });
  });
}

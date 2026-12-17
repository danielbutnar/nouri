// The condition approach screens behind the NOURI_CONDITIONS flag (decision
// 0015; docs/phases/phase-6-conditions-design.md slice C): the Me entry,
// the preview, "How Nouri adapts to you", persistence, consent withdrawal,
// delete-all, and the protective wiring (numbers, reminder offer).

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/widgets/settings_rows.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/conditions/conditions_flags.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';

import 'conditions_support.dart';

void main() {
  group('the flag', () {
    test('tests and the family build define nothing', () {
      expect(conditionsDefine, isEmpty);
      expect(parseConditionsFlag(conditionsDefine), isEmpty);
    });

    test('a comma list of wave-1 condition names, trimmed, in the engine order', () {
      expect(parseConditionsFlag('depression, adhd'), {Condition.adhd, Condition.depression});
      expect(parseConditionsFlag('adhd,depression,alcohol,bingeEating,quittingSmoking'), allWave1);
      expect(parseConditionsFlag(' quittingSmoking ,, adhd ').toList(), [Condition.adhd, Condition.quittingSmoking]);
    });

    test('unknown names and conditions without an approach are ignored', () {
      // Wave 2 names are approaches now (phase 6b); the medical conditions
      // and wrong spellings are not.
      expect(parseConditionsFlag('diabetes,kidneyDisease,ADHD,Anxiety,nonsense'), isEmpty);
      expect(parseConditionsFlag('diabetes,anxiety,autism,ADHD,nonsense'), {Condition.anxiety, Condition.autism});
      expect(parseConditionsFlag(''), isEmpty);
    });

    test('available needs the flag, the report and the consent together', () {
      ProviderContainer containerFor(Profile profile, Set<Condition> enabled) {
        final c = ProviderContainer(
          overrides: [
            ...testOverrides(store: storeFor(profile), demo: false),
            enabledConditionsProvider.overrideWithValue(enabled),
          ],
        );
        addTearDown(c.dispose);
        return c;
      }

      final both = {Condition.adhd, Condition.depression};
      expect(containerFor(reporting(both), allWave1).read(availableConditionsProvider), [
        Condition.adhd,
        Condition.depression,
      ]);
      expect(containerFor(reporting(both), const {}).read(availableConditionsProvider), isEmpty);
      expect(containerFor(reporting(both, consented: false), allWave1).read(availableConditionsProvider), isEmpty);
      // The consent check alone: the report is still there.
      expect(containerFor(reportedWithoutConsent(both), allWave1).read(availableConditionsProvider), isEmpty);
      expect(containerFor(reporting(const {}), allWave1).read(availableConditionsProvider), isEmpty);
      expect(containerFor(reporting(both), {Condition.alcohol}).read(availableConditionsProvider), isEmpty);
      // A reported condition with no wave-1 approach never shows.
      expect(
        containerFor(reporting({Condition.anxiety, Condition.diabetes}), allWave1).read(availableConditionsProvider),
        isEmpty,
      );
    });
  });

  group('flag on: the Me entry', () {
    testWidgets('shows for a reported wave-1 condition under consent', (tester) async {
      await openApp(tester, Routes.me, store: storeFor(reporting({Condition.adhd})), enabled: allWave1);
      expect(anyText('ADAPTED TO YOU'), findsOneWidget);
      expect(anyText('How Nouri adapts to you'), findsOneWidget);
      expect(anyText('Nothing on yet. See what could change'), findsOneWidget);
    });

    testWidgets('hidden without consent, without a report, or for a condition the build does not enable', (
      tester,
    ) async {
      for (final (profile, enabled) in [
        (reporting({Condition.adhd}, consented: false), allWave1),
        (reportedWithoutConsent({Condition.adhd}), allWave1),
        (reporting(const {}), allWave1),
        (reporting({Condition.adhd}), {Condition.depression}),
        (reporting({Condition.anxiety}), allWave1),
      ]) {
        await openApp(tester, Routes.me, store: storeFor(profile), enabled: enabled);
        expect(anyText('How Nouri adapts to you'), findsNothing);
        expect(anyText('ADAPTED TO YOU'), findsNothing);
      }
    });

    testWidgets('names the approaches that are on', (tester) async {
      final state = ApproachState({
        Condition.adhd: ApproachChoice(startedOn: today),
        Condition.depression: ApproachChoice(startedOn: today),
      });
      await openApp(
        tester,
        Routes.me,
        store: storeFor(reporting({Condition.adhd, Condition.depression}), approaches: state),
        enabled: allWave1,
      );
      expect(anyText('On for ADHD and depression'), findsOneWidget);
    });
  });

  group('flag on: preview, start, adapts', () {
    testWidgets('Me › entry › preview › untick a change › Start › adapts › persisted after a reload', (tester) async {
      final store = storeFor(reporting({Condition.adhd, Condition.depression}));
      final app = await openApp(tester, Routes.me, store: store, enabled: allWave1);

      await tapOn(tester, find.text('How Nouri adapts to you'));
      expect(location(tester), Routes.adapts);
      expect(anyText('YOU CAN ALSO CHOOSE'), findsOneWidget);
      expect(anyText('You told Nouri about ADHD. See what Nouri could change.'), findsOneWidget);
      expect(anyText('You told Nouri about depression. See what Nouri could change.'), findsOneWidget);
      expect(anyText('In an emergency, call 112.'), findsOneWidget);

      await tapOn(tester, find.text('You told Nouri about ADHD. See what Nouri could change.'));
      expect(location(tester), Routes.adaptsPreview(Condition.adhd));
      expect(anyText('Because you told Nouri about ADHD, here is what Nouri can change.'), findsOneWidget);

      // Every change in plain words, each switchable one with its own switch.
      for (final change in adhdApproach.changes) {
        expect(find.text(change.summary, skipOffstage: false), findsOneWidget, reason: change.id);
      }
      // Every inside question.
      for (final question in adhdApproach.insideQuestions) {
        expect(find.text(question.text, skipOffstage: false), findsOneWidget, reason: question.id);
      }
      // Nothing is stored before Start.
      expect(storedApproaches(store), isNull);

      // Inside answers: on medicine, starting at 08:30, up to 3 reminders.
      await tapOn(tester, find.text('Yes').first);
      expect(anyText('Starts working'), findsOneWidget);
      await tapOn(tester, find.bySemanticsLabel('Starts working: Later'));
      await tapOn(tester, find.bySemanticsLabel('Starts working: Later'));
      expect(anyText('08:30'), findsOneWidget);
      await tapOn(tester, find.text('Yes').at(1));

      // Untick one change.
      final shortPlans = adhdApproach.change('adhd.short-plans')!;
      await tapOn(tester, find.text(shortPlans.summary));
      await tapOn(tester, find.text('Start'));

      expect(location(tester), Routes.adapts);
      final choice = app.read(approachesProvider).choices[Condition.adhd]!;
      expect(choice.startedOn, today);
      expect(choice.offChanges, {'adhd.short-plans'});
      expect(choice.answers.takesStimulant, isTrue);
      expect(choice.answers.doseMinute, 8 * 60 + 30);
      expect(choice.answers.wantsUpToThree, isTrue);
      expect(app.read(adaptationProvider).activeConditions, {Condition.adhd});
      expect(app.read(reminderOfferCapProvider), 3);

      expect(anyText('ADJUSTING NOW'), findsOneWidget);
      // Nothing in the app applies ADHD's changes yet (audit B4 / BPS-1).
      expect(
        anyText('Because you told Nouri about ADHD · On. Nouri will use this when the screen that needs it is built'),
        findsWidgets,
      );
      expect(anyText('In use now'), findsNothing);
      expect(anyText('Because you told Nouri about ADHD · Off'), findsOneWidget);

      // A new page load on the same phone: the choice is still there.
      final stored = storedApproaches(store)!;
      expect(stored['version'], approachesRecord.version);
      final reloaded = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      expect(reloaded.read(approachesProvider).choices[Condition.adhd], choice);
      expect(anyText('Because you told Nouri about ADHD · Off'), findsOneWidget);
    });

    testWidgets('Not now leaves without storing anything', (tester) async {
      final store = storeFor(reporting({Condition.adhd}));
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('You told Nouri about ADHD. See what Nouri could change.'));
      await tapOn(tester, find.text('Not now'));
      expect(location(tester), Routes.adapts);
      expect(app.read(approachesProvider).choices, isEmpty);
      expect(storedApproaches(store), isNull);
    });

    testWidgets('each change switches off and on in one tap, and it is saved', (tester) async {
      final store = storeFor(
        reporting({Condition.adhd}),
        approaches: ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}),
      );
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      final tone = adhdApproach.change('adhd.short-tone')!;
      await tapOn(tester, find.text(tone.summary));
      expect(app.read(approachesProvider).choices[Condition.adhd]!.offChanges, {tone.id});
      expect(anyText('Switched off. You can switch it back on here.'), findsOneWidget);
      final saved = ApproachState.fromJson(storedApproaches(store)!['data']! as Map<String, Object?>);
      expect(saved.choices[Condition.adhd]!.offChanges, {tone.id});
      expect(app.read(adaptationProvider).active.single.changes.map((c) => c.id), isNot(contains(tone.id)));

      await tapOn(tester, find.text(tone.summary));
      expect(app.read(approachesProvider).choices[Condition.adhd]!.offChanges, isEmpty);
    });

    testWidgets('the whole approach switches off in one tap', (tester) async {
      final store = storeFor(
        reporting({Condition.adhd}),
        approaches: ApproachState({
          Condition.adhd: ApproachChoice(startedOn: today, offChanges: {'adhd.short-tone'}),
        }),
      );
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      expect(find.text('ADHD'), findsOneWidget);
      await tapOn(tester, find.text('ADHD'));
      expect(app.read(approachesProvider).choices, isEmpty);
      expect(app.read(adaptationProvider).active, isEmpty);
      expect(anyText('Switched off. Nouri works as before for ADHD.'), findsOneWidget);
      expect(anyText('You told Nouri about ADHD. See what Nouri could change.'), findsOneWidget);
      final saved = ApproachState.fromJson(storedApproaches(store)!['data']! as Map<String, Object?>);
      expect(saved.choices, isEmpty);
    });

    testWidgets('Change your answers reopens the preview with the saved choice', (tester) async {
      final choice = ApproachChoice(
        startedOn: today,
        offChanges: {'alcohol.plain-words'},
        answers: const InsideAnswers(alcoholGoal: AlcoholGoal.notAtAll),
      );
      final store = storeFor(reporting({Condition.alcohol}), approaches: ApproachState({Condition.alcohol: choice}));
      final app = await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      await tapOn(tester, find.text('Change your answers'));
      expect(location(tester), Routes.adaptsPreview(Condition.alcohol));
      expect(find.text('Save', skipOffstage: false), findsOneWidget);
      await tapOn(tester, find.text('Drink less'));
      await tapOn(tester, find.text('Save'));
      final saved = app.read(approachesProvider).choices[Condition.alcohol]!;
      expect(saved.answers.alcoholGoal, AlcoholGoal.drinkLess);
      expect(saved.offChanges, {'alcohol.plain-words'});
      expect(saved.startedOn, today);
    });

    testWidgets('fixed changes have no switch and say so', (tester) async {
      await openApp(
        tester,
        Routes.adaptsPreview(Condition.depression),
        store: storeFor(reporting({Condition.depression})),
        enabled: allWave1,
      );
      final fixed = depressionApproach.changes.where((c) => !c.switchable).toList();
      expect(fixed, isNotEmpty);
      final switches = find.byType(SettingsSwitchRow, skipOffstage: false);
      expect(
        switches.evaluate().length,
        depressionApproach.changes.where((c) => c.switchable).length,
        reason: 'one switch per switchable change',
      );
      expect(anyText('Always part of this approach'), findsNWidgets(fixed.length));
    });

    testWidgets('alcohol in pregnancy: "Drink less" is not offered and alcohol stays out (verify round 3)', (
      tester,
    ) async {
      final pregnant = reporting({Condition.alcohol}).copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant);
      final state = ApproachState({
        Condition.alcohol: ApproachChoice(
          startedOn: today,
          answers: const InsideAnswers(alcoholGoal: AlcoholGoal.drinkLess),
        ),
      });
      final app = await openApp(
        tester,
        Routes.adaptsPreview(Condition.alcohol),
        store: storeFor(pregnant, approaches: state),
        enabled: allWave1,
      );
      expect(anyText('"Drink less" is not offered in pregnancy'), findsOneWidget);
      expect(find.text('Drink less', skipOffstage: false), findsNothing);
      expect(anyText('Kept off: a safety rule comes first'), findsNWidgets(2));
      // Held on by 0003 part 5, but no recipe, plan or chat code reads it
      // yet (audit B4 / BPS-1).
      expect(anyText('On: a safety rule asks for it. Nouri will use this when the screen'), findsOneWidget);
      final adaptation = app.read(adaptationProvider);
      expect(adaptation.dimensions.foodRange.alcoholAbsent, isTrue);
      expect(adaptation.dimensions.planning.foodBeforeDrinks, isFalse);

      // Control: an adult who is not pregnant still chooses.
      await openApp(
        tester,
        Routes.adaptsPreview(Condition.alcohol),
        store: storeFor(reporting({Condition.alcohol})),
        enabled: allWave1,
      );
      expect(find.text('Drink less', skipOffstage: false), findsOneWidget);
      expect(anyText('a safety rule'), findsNothing);
    });

    testWidgets('alcohol when trying to conceive or with no birth date: "Drink less" is not offered (0003 part 5)', (
      tester,
    ) async {
      final state = ApproachState({
        Condition.alcohol: ApproachChoice(
          startedOn: today,
          answers: const InsideAnswers(alcoholGoal: AlcoholGoal.drinkLess),
        ),
      });
      final trying = reporting({Condition.alcohol}).copyWith(sex: Sex.female, pregnancy: Pregnancy.tryingToConceive);
      // Unknown age fails closed as under 18 (design choice, C).
      final noBirthDate = Profile.fromJson(
        {
          ...reporting({Condition.alcohol}).toJson(),
        }..remove('birthDate'),
      );
      expect(noBirthDate.birthDate, isNull);
      for (final (profile, words) in [
        (trying, '"Drink less" is not offered while trying for a baby'),
        (noBirthDate, '"Drink less" is not offered until your birth date is filled in'),
      ]) {
        final app = await openApp(
          tester,
          Routes.adaptsPreview(Condition.alcohol),
          store: storeFor(profile, approaches: state),
          enabled: allWave1,
        );
        expect(anyText(words), findsOneWidget, reason: words);
        expect(find.text('Drink less', skipOffstage: false), findsNothing, reason: words);
        expect(
          anyText('On: a safety rule asks for it. Nouri will use this when the screen'),
          findsOneWidget,
          reason: words,
        );
        final adaptation = app.read(adaptationProvider);
        expect(adaptation.dimensions.foodRange.alcoholAbsent, isTrue, reason: words);
        expect(adaptation.dimensions.planning.foodBeforeDrinks, isFalse, reason: words);
      }
    });

    testWidgets('quitting smoking with reported binge eating claims no deficit and no weight trend (verify round 3)', (
      tester,
    ) async {
      final state = ApproachState({
        Condition.quittingSmoking: ApproachChoice(
          startedOn: today,
          answers: InsideAnswers(quitDate: addDays(today, -10)),
        ),
      });
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(reporting({Condition.quittingSmoking, Condition.bingeEating}), approaches: state),
        enabled: allWave1,
      );
      for (final id in ['smoking.protect-the-quit', 'smoking.weight-trend']) {
        final summary = quittingSmokingApproach.change(id)!.summary;
        expect(find.text(summary, skipOffstage: false), findsOneWidget, reason: id);
        expect(
          find.ancestor(of: find.text(summary, skipOffstage: false), matching: find.byType(SettingsSwitchRow)),
          findsNothing,
          reason: '$id: no switch that would do nothing',
        );
      }
      expect(anyText('Kept off: a safety rule comes first'), findsNWidgets(2));
    });

    testWidgets('ADHD: medicine without times is not "in use" (verify round 3)', (tester) async {
      await openApp(
        tester,
        Routes.adaptsPreview(Condition.adhd),
        store: storeFor(reporting({Condition.adhd})),
        enabled: allWave1,
      );
      await tapOn(tester, find.text('Yes').first);
      final row = find.ancestor(
        of: find.text(adhdApproach.change('adhd.dose-anchors')!.summary, skipOffstage: false),
        matching: find.byType(SettingsSwitchRow),
      );
      // No medicine times yet: not used with these answers, and never "On.
      // Nouri will use this" (verify round 1, R1-1).
      expect(find.descendant(of: row, matching: anyText('Not used with your answers above')), findsOneWidget);
      expect(
        find.descendant(of: row, matching: anyText('On. Nouri will use this when the screen that needs it is built')),
        findsNothing,
      );
      expect(find.descendant(of: row, matching: anyText('In use now')), findsNothing);
      await tapOn(tester, find.bySemanticsLabel('Starts working: Later'));
      // The answers fit now, but no meal or reminder code reads dose anchors
      // yet (audit B4 / BPS-1).
      expect(find.descendant(of: row, matching: anyText('Not used with your answers above')), findsNothing);
      expect(
        find.descendant(of: row, matching: anyText('On. Nouri will use this when the screen that needs it is built')),
        findsOneWidget,
      );
      expect(find.descendant(of: row, matching: anyText('In use now')), findsNothing);
    });

    testWidgets('the eating-disorder gate keeps trigger-food distance off, with no switch', (tester) async {
      final app = await openApp(
        tester,
        Routes.adaptsPreview(Condition.bingeEating),
        store: storeFor(reporting({Condition.bingeEating})),
        enabled: allWave1,
      );
      expect(app.read(adaptationProvider).eatingDisorderGate, isTrue);
      final distance = bingeEatingApproach.change('binge.trigger-food-distance')!;
      expect(find.text(distance.summary, skipOffstage: false), findsOneWidget);
      // Every eating answer was "No": the chip set the gate (verify round 2).
      expect(anyText('Kept off: what you told Nouri about eating comes first'), findsOneWidget);
      expect(anyText('your answers about eating'), findsNothing);
      // No question whose answer Nouri does not use yet (verify round 2).
      expect(anyText('doctor or therapist'), findsNothing);
      expect(anyText('A few questions'), findsNothing);
      // Tapping the words does nothing.
      await tapOn(tester, find.text(distance.summary));
      await tapOn(tester, find.text('Start'));
      final choice = app.read(approachesProvider).choices[Condition.bingeEating]!;
      expect(choice.onChanges, isEmpty);
      expect(app.read(adaptationProvider).active.single.changes.map((c) => c.id), isNot(contains(distance.id)));
      expect(app.read(numbersShownProvider), isFalse);
    });

    testWidgets('quit date: unanswered until set, one-day steps, and "Not sure yet" clears it', (tester) async {
      final app = await openApp(
        tester,
        Routes.adaptsPreview(Condition.quittingSmoking),
        store: storeFor(reporting({Condition.quittingSmoking})),
        enabled: allWave1,
      );
      expect(anyText('Not set'), findsOneWidget);
      await tapOn(tester, find.bySemanticsLabel('Quit date: Later'));
      await tapOn(tester, find.bySemanticsLabel('Quit date: Later'));
      await tapOn(tester, find.text('Not sure yet'));
      await tapOn(tester, find.bySemanticsLabel('Quit date: Later'));
      await tapOn(tester, find.bySemanticsLabel('Quit date: Later'));
      await tapOn(tester, find.text('Start'));
      expect(app.read(approachesProvider).choices[Condition.quittingSmoking]!.answers.quitDate, addDays(today, 1));
    });

    testWidgets('ADHD: a no to medicine keeps no dose times', (tester) async {
      final store = storeFor(reporting({Condition.adhd}));
      final app = await openApp(tester, Routes.adaptsPreview(Condition.adhd), store: store, enabled: allWave1);
      await tapOn(tester, find.text('Yes').first);
      await tapOn(tester, find.bySemanticsLabel('Starts working: Later'));
      await tapOn(tester, find.bySemanticsLabel('Wears off: Later'));
      await tapOn(tester, find.text('No').first);
      expect(anyText('Starts working'), findsNothing);
      await tapOn(tester, find.text('Start'));
      final answers = app.read(approachesProvider).choices[Condition.adhd]!.answers;
      expect(answers.takesStimulant, isFalse);
      expect(answers.doseMinute, isNull);
      expect(answers.wearOffMinute, isNull);
      expect(storedApproaches(store).toString(), isNot(contains('Minute')));
    });

    testWidgets('Me says why numbers are hidden while a low period asks for words', (tester) async {
      final store = storeFor(
        reporting({Condition.depression}),
        approaches: ApproachState({
          Condition.depression: ApproachChoice(
            startedOn: today,
            answers: InsideAnswers(lowPeriodSince: today),
          ),
        }),
      );
      final app = await openApp(tester, Routes.me, store: store, enabled: allWave1);
      expect(app.read(numbersShownProvider), isFalse);
      expect(anyText('Words only for now, as set in How Nouri adapts to you'), findsOneWidget);
      expect(anyText('kcal and protein as ranges, one tap down'), findsNothing);

      // Without the flag the same store changes nothing on Me.
      await openApp(tester, Routes.me, store: store);
      expect(anyText('Words only for now'), findsNothing);
      expect(anyText('kcal and protein as ranges, one tap down'), findsOneWidget);
    });

    testWidgets('depression: the answers it asks, and a low period hides numbers', (tester) async {
      final app = await openApp(
        tester,
        Routes.adaptsPreview(Condition.depression),
        store: storeFor(reporting({Condition.depression})),
        enabled: allWave1,
      );
      expect(app.read(numbersShownProvider), isTrue);
      await tapOn(tester, find.text('Less'));
      await tapOn(tester, find.text('Yes'));
      await tapOn(tester, find.text('Start'));
      final answers = app.read(approachesProvider).choices[Condition.depression]!.answers;
      expect(answers.appetite, Appetite.less);
      expect(answers.lowPeriodSince, today);
      expect(app.read(numbersShownProvider), isFalse);
      expect(app.read(reminderOfferCapProvider), 1);
      expect(app.read(adaptationProvider).deficitPaused, isNotNull);

      // Words-only feedback switched off: numbers come back.
      final words = depressionApproach.change('depression.words-in-low-period')!;
      await tapOn(tester, find.text(words.summary));
      expect(app.read(numbersShownProvider), isTrue);
    });

    testWidgets('unknown or unavailable approach addresses lead back', (tester) async {
      await openApp(tester, '/adapts/diabetes', store: storeFor(reporting({Condition.adhd})), enabled: allWave1);
      expect(location(tester), Routes.adapts);
      await openApp(tester, '/adapts/nonsense', store: storeFor(reporting({Condition.adhd})), enabled: allWave1);
      expect(location(tester), Routes.adapts);
      await openApp(
        tester,
        Routes.adaptsPreview(Condition.alcohol),
        store: storeFor(reporting({Condition.adhd})),
        enabled: allWave1,
      );
      expect(location(tester), Routes.adapts);
    });

    testWidgets('Romanian copy', (tester) async {
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(
          reporting({Condition.adhd}),
          approaches: ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}),
          settings: demoSettings().copyWith(language: Language.romanian),
        ),
        enabled: allWave1,
      );
      expect(anyText('Cum se adaptează Nouri pentru tine'), findsOneWidget);
      expect(find.text(adhdApproach.change('adhd.short-tone')!.summaryRo, skipOffstage: false), findsOneWidget);
      expect(anyText('Pentru că i-ai spus lui Nouri despre ADHD'), findsWidgets);
      expect(anyText('sună la 112'), findsOneWidget);
    });
  });

  group('periods', () {
    Future<ProviderContainer> openWith(WidgetTester tester, ApproachChoice choice) => openApp(
      tester,
      Routes.adapts,
      store: storeFor(reporting({Condition.depression}), approaches: ApproachState({Condition.depression: choice})),
      enabled: allWave1,
    );

    testWidgets('a low period asks "still?" after 7 days; yes carries it on', (tester) async {
      final app = await openWith(
        tester,
        ApproachChoice(
          startedOn: today,
          answers: InsideAnswers(lowPeriodSince: addDays(today, -7)),
        ),
      );
      expect(anyText('Is this still a low period?'), findsOneWidget);
      await tapOn(tester, find.text('Yes, still'));
      expect(app.read(approachesProvider).choices[Condition.depression]!.answers.lowPeriodConfirmedOn, today);
      expect(anyText('Is this still a low period?'), findsNothing);
    });

    testWidgets('"No, it has passed" ends the low period', (tester) async {
      final app = await openWith(
        tester,
        ApproachChoice(
          startedOn: today,
          answers: InsideAnswers(lowPeriodSince: addDays(today, -8)),
        ),
      );
      await tapOn(tester, find.text('No, it has passed'));
      final answers = app.read(approachesProvider).choices[Condition.depression]!.answers;
      expect(answers.lowPeriodSince, isNull);
      expect(answers.lowPeriodActive(today), isFalse);
    });

    testWidgets('without an answer it ends after 7 more days, with a note', (tester) async {
      final app = await openWith(
        tester,
        ApproachChoice(
          startedOn: today,
          answers: InsideAnswers(lowPeriodSince: addDays(today, -14)),
        ),
      );
      expect(anyText('The low period ended'), findsOneWidget);
      expect(app.read(adaptationProvider).dimensions.reminderCount.lowPeriod, isFalse);
      await tapOn(tester, find.text('OK'));
      expect(app.read(approachesProvider).choices[Condition.depression]!.answers.lowPeriodSince, isNull);
    });

    testWidgets('"Still useful?" after 3 months: keep asks again later', (tester) async {
      final app = await openWith(tester, ApproachChoice(startedOn: addDays(today, -91)));
      expect(anyText('Is this still useful?'), findsOneWidget);
      await tapOn(tester, find.text('Keep it'));
      expect(app.read(approachesProvider).choices[Condition.depression]!.stillUsefulAskedOn, today);
      expect(anyText('Is this still useful?'), findsNothing);
    });

    testWidgets('"Still useful?" switch off removes the approach', (tester) async {
      final app = await openWith(tester, ApproachChoice(startedOn: addDays(today, -100)));
      await tapOn(tester, find.text('Switch off'));
      expect(app.read(approachesProvider).choices, isEmpty);
    });
  });

  group('the record goes with the consent and with delete-all', () {
    final stored = ApproachState({
      Condition.adhd: ApproachChoice(startedOn: today, offChanges: {'adhd.short-tone'}),
    });

    testWidgets('withdrawing the conditions consent in Your answers deletes it', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: stored);
      final app = await openApp(
        tester,
        Routes.setup(SetupStep.consent, editing: true),
        store: store,
        enabled: allWave1,
      );
      expect(app.read(approachesProvider), stored);
      await tapOn(tester, find.text('Conditions, medicines and limits'));
      await tapOn(tester, find.text('Save'));
      expect(app.read(profileProvider).consent.conditionsAndMedicines, isFalse);
      expect(app.read(approachesProvider), ApproachState.empty);
      expect(store.documents.containsKey(approachesRecord.key), isFalse);
      expect(app.read(adaptationProvider).active, isEmpty);

      await openApp(tester, Routes.me, store: store, enabled: allWave1);
      expect(anyText('How Nouri adapts to you'), findsNothing);
      await openApp(tester, Routes.adapts, store: store, enabled: allWave1);
      expect(location(tester), Routes.me);
    });

    testWidgets('withdrawn even when the approaches were never opened this session', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: stored);
      final container = ProviderContainer(overrides: testOverrides(store: store, demo: false));
      addTearDown(container.dispose);
      final profile = container.read(profileProvider);
      container.read(profileProvider.notifier).save(profile.copyWith(consent: const Consent()));
      await tester.pump();
      expect(store.documents.containsKey(approachesRecord.key), isFalse);
    });

    testWidgets('a record kept from before the consent was off is deleted when read', (tester) async {
      final store = storeFor(reporting({Condition.adhd}, consented: false), approaches: stored);
      final app = await openApp(tester, Routes.me, store: store, enabled: allWave1);
      expect(app.read(approachesProvider), ApproachState.empty);
      await tester.pump();
      expect(store.documents.containsKey(approachesRecord.key), isFalse);
    });

    testWidgets('a condition no longer reported loses its choices', (tester) async {
      final both = ApproachState({
        Condition.adhd: ApproachChoice(startedOn: today),
        Condition.depression: ApproachChoice(startedOn: today),
      });
      final store = storeFor(reporting({Condition.adhd}), approaches: both);
      final app = await openApp(tester, Routes.me, store: store, enabled: allWave1);
      expect(app.read(approachesProvider).choices.keys, [Condition.adhd]);
      final saved = ApproachState.fromJson(storedApproaches(store)!['data']! as Map<String, Object?>);
      expect(saved.choices.keys, [Condition.adhd]);
    });

    testWidgets('unreported in setup: its choices go even when never read, and do not come back', (tester) async {
      final both = ApproachState({
        Condition.adhd: ApproachChoice(startedOn: today),
        Condition.depression: ApproachChoice(startedOn: today),
      });
      final store = storeFor(reporting({Condition.adhd, Condition.depression}), approaches: both);
      final container = ProviderContainer(
        overrides: [
          ...testOverrides(store: store, demo: false),
          enabledConditionsProvider.overrideWithValue(allWave1),
        ],
      );
      addTearDown(container.dispose);
      final profile = container.read(profileProvider);
      // The person unticks depression in Your answers; nothing read the
      // approaches this session.
      container.read(profileProvider.notifier).save(profile.copyWith(conditions: {Condition.adhd}));
      await tester.pump();
      final saved = ApproachState.fromJson(storedApproaches(store)!['data']! as Map<String, Object?>);
      expect(saved.choices.keys, [Condition.adhd]);
      // Reported again later: depression is offered, not switched back on.
      container
          .read(profileProvider.notifier)
          .save(container.read(profileProvider).copyWith(conditions: {Condition.adhd, Condition.depression}));
      expect(container.read(adaptationProvider).activeConditions, {Condition.adhd});

      // The last one unticked: the record goes.
      container.read(profileProvider.notifier).save(container.read(profileProvider).copyWith(conditions: const {}));
      await tester.pump();
      expect(store.documents.containsKey(approachesRecord.key), isFalse);
    });

    testWidgets('a profile save that keeps every condition leaves the record alone', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: stored);
      final before = store.documents[approachesRecord.key];
      final container = ProviderContainer(overrides: testOverrides(store: store, demo: false));
      addTearDown(container.dispose);
      container.read(profileProvider.notifier).save(container.read(profileProvider).copyWith(name: 'Ana'));
      await tester.pump();
      expect(store.documents[approachesRecord.key], before);
    });

    testWidgets('Start after the consent went stores nothing and claims nothing', (tester) async {
      final store = storeFor(reporting({Condition.adhd}));
      final app = await openApp(tester, Routes.adaptsPreview(Condition.adhd), store: store, enabled: allWave1);
      app
          .read(profileProvider.notifier)
          .save(app.read(profileProvider).copyWith(consent: const Consent(), conditions: const {}));
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('Start'));
      expect(storedApproaches(store), isNull);
      expect(anyText('Nouri now adapts'), findsNothing);
      expect(location(tester), Routes.me);
    });

    testWidgets('Delete all my data removes it', (tester) async {
      final store = storeFor(reporting({Condition.adhd}), approaches: stored);
      final app = await openApp(tester, Routes.me, store: store, enabled: allWave1);
      expect(app.read(approachesProvider), stored);
      await tapOn(tester, find.text('Delete all my data on this phone'));
      await tapOn(tester, find.text('Delete'));
      expect(store.documents, isEmpty);
      expect(app.read(approachesProvider), ApproachState.empty);
    });
  });

  group('protective wiring only', () {
    ProviderContainer containerFor({required ApproachState approaches, Set<Condition>? enabled, Profile? profile}) {
      final c = ProviderContainer(
        overrides: [
          ...testOverrides(
            store: storeFor(
              profile ?? reporting({Condition.adhd, Condition.depression, Condition.bingeEating}),
              approaches: approaches,
            ),
            demo: false,
          ),
          if (enabled != null) enabledConditionsProvider.overrideWithValue(enabled),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    final lowPeriod = ApproachState({
      Condition.depression: ApproachChoice(
        startedOn: today,
        answers: InsideAnswers(lowPeriodSince: today),
      ),
      Condition.adhd: ApproachChoice(startedOn: today, answers: const InsideAnswers(wantsUpToThree: true)),
    });

    test('flag off: stored choices change nothing', () {
      final c = containerFor(approaches: lowPeriod, profile: reporting({Condition.adhd, Condition.depression}));
      expect(c.read(adaptationProvider).active, isEmpty);
      expect(c.read(numbersShownProvider), isTrue);
      expect(c.read(reminderOfferCapProvider), 1);
      expect(c.read(adaptationProvider).gates, same(c.read(gatesProvider)));
    });

    test('a low period hides numbers and keeps the offer at 1, even with "up to 3"', () {
      final c = containerFor(
        approaches: lowPeriod,
        enabled: allWave1,
        profile: reporting(lowPeriod.choices.keys.toSet()),
      );
      expect(c.read(numbersShownProvider), isFalse);
      expect(c.read(reminderOfferCapProvider), 1);
    });

    test('the person\'s own reminder choice still rules, within the gate', () {
      final c = containerFor(
        approaches: lowPeriod,
        enabled: allWave1,
        profile: reporting(lowPeriod.choices.keys.toSet()),
      );
      c.read(settingsProvider.notifier).setReminders(3);
      expect(c.read(remindersProvider), 3);
    });

    testWidgets('a low period: Reminders offers no step back up above 1 a day (verify round 1)', (tester) async {
      // Stepped down from 3 a day, then two quiet weeks: 0012 would offer
      // the 3 back. During a low period the offer cap (1) holds.
      Future<MemoryUserDataRepository> store() async {
        final s = storeFor(
          reporting(lowPeriod.choices.keys.toSet()).copyWith(completedOn: DateTime.utc(2026, 11, 1)),
          approaches: lowPeriod,
        );
        await UserRecords(s).save(
          reminderRecord,
          ReminderRecord(
            state: ReminderState(beforeStepDown: ReminderSettings(slots: ReminderSettings.slotsFor(3))),
          ),
        );
        return s;
      }

      // Control: without the approaches, 0012's step-up shows.
      await openApp(tester, Routes.reminders, store: await store());
      expect(find.text('Reminders back as they were before?'), findsOneWidget);

      final app = await openApp(tester, Routes.reminders, store: await store(), enabled: allWave1);
      expect(app.read(reminderStepUpCapProvider), 1);
      expect(app.read(reminderScheduleProvider).offer(today)?.kind, isNot(ReminderOfferKind.stepUp));
      expect(find.text('Reminders back as they were before?'), findsNothing);
    });

    testWidgets('a low period: "up to 3" shows as held back, not in use (verify round 1)', (tester) async {
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(reporting(lowPeriod.choices.keys.toSet()), approaches: lowPeriod),
        enabled: allWave1,
      );
      final upToThree = adhdApproach.change('adhd.up-to-three')!;
      final row = find.ancestor(
        of: find.text(upToThree.summary, skipOffstage: false),
        matching: find.byType(SettingsSwitchRow),
      );
      expect(
        find.descendant(of: row, matching: anyText('ADHD · On, but held back for now'), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.descendant(of: row, matching: anyText('In use now'), skipOffstage: false), findsNothing);
      expect(
        changeStatus(
          upToThree,
          lowPeriod.choices[Condition.adhd]!,
          today: today,
          eatingDisorderGate: false,
          reminderOfferUpTo: 1,
        ),
        ChangeStatus.heldBack,
      );
      expect(
        changeStatus(
          upToThree,
          lowPeriod.choices[Condition.adhd]!,
          today: today,
          eatingDisorderGate: false,
          reminderOfferUpTo: 3,
        ),
        // Nothing offers 3 reminders yet (no reader of reminderOfferCapProvider).
        ChangeStatus.notBuilt,
      );
    });

    testWidgets('a low period holds back the ADHD goal and feedback rows too (verify round 4)', (tester) async {
      // Depression in a low period merges to "no new goals" and words only,
      // so ADHD's if-then goal and ranges feedback are not "in use".
      Future<void> expectHeldBack(String route) async {
        await openApp(
          tester,
          route,
          store: storeFor(reporting(lowPeriod.choices.keys.toSet()), approaches: lowPeriod),
          enabled: allWave1,
        );
        for (final id in ['adhd.process-goal', 'adhd.quick-feedback']) {
          final row = find.ancestor(
            of: find.text(adhdApproach.change(id)!.summary, skipOffstage: false),
            matching: find.byType(SettingsSwitchRow),
          );
          expect(row, findsOneWidget, reason: id);
          expect(
            find.descendant(of: row, matching: anyText('held back'), skipOffstage: false),
            findsOneWidget,
            reason: '$route $id',
          );
          expect(find.descendant(of: row, matching: anyText('In use now'), skipOffstage: false), findsNothing);
        }
      }

      await expectHeldBack(Routes.adapts);
      await expectHeldBack(Routes.adaptsPreview(Condition.adhd));

      // Control: ADHD alone, neither row is held back; nothing in the app
      // applies them yet, so they say so (audit B4 / BPS-1).
      final adhdOnly = ApproachState({Condition.adhd: lowPeriod.choices[Condition.adhd]!});
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(reporting({Condition.adhd}), approaches: adhdOnly),
        enabled: allWave1,
      );
      for (final id in ['adhd.process-goal', 'adhd.quick-feedback']) {
        final row = find.ancestor(
          of: find.text(adhdApproach.change(id)!.summary, skipOffstage: false),
          matching: find.byType(SettingsSwitchRow),
        );
        expect(
          find.descendant(
            of: row,
            matching: anyText('On. Nouri will use this when the screen that needs it is built'),
            skipOffstage: false,
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('only one lapse script is in force: the losing one is held back (verify round 5)', (tester) async {
      // Depression's "one kind line" outranks ADHD's "the plan didn't fit
      // the day" (D7 takes the max), so the ADHD row is not "in use".
      Finder lapseRow() => find.ancestor(
        of: find.text(adhdApproach.change('adhd.plan-did-not-fit')!.summary, skipOffstage: false),
        matching: find.byType(SettingsSwitchRow),
      );
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(reporting(lowPeriod.choices.keys.toSet()), approaches: lowPeriod),
        enabled: allWave1,
      );
      expect(find.descendant(of: lapseRow(), matching: anyText('held back'), skipOffstage: false), findsOneWidget);
      expect(find.descendant(of: lapseRow(), matching: anyText('In use now'), skipOffstage: false), findsNothing);

      // Control: ADHD alone, its lapse script is the one in force, though
      // no screen uses it yet (audit B4 / BPS-1).
      final adhdOnly = ApproachState({Condition.adhd: lowPeriod.choices[Condition.adhd]!});
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(reporting({Condition.adhd}), approaches: adhdOnly),
        enabled: allWave1,
      );
      expect(
        find.descendant(
          of: lapseRow(),
          matching: anyText('On. Nouri will use this when the screen that needs it is built'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );

      // Alcohol's "a lapse, not a relapse" under binge eating's "next
      // regular meal".
      final lapse = alcoholApproach.change('alcohol.lapse-not-relapse')!;
      ChangeStatus under(LapseScript script) => changeStatus(
        lapse,
        ApproachChoice(startedOn: today),
        today: today,
        eatingDisorderGate: false,
        merged: Dimensions(lapse: LapseDimension(script: script)),
      );
      expect(under(LapseScript.nextRegularMeal), ChangeStatus.heldBack);
      expect(under(LapseScript.lapseNotRelapse), ChangeStatus.notBuilt);
    });

    testWidgets('the ADHD preview shows "up to 3" held back too (verify round 2)', (tester) async {
      Future<void> expectUpToThree(ApproachState state, Set<Condition> reported, String words) async {
        await openApp(
          tester,
          Routes.adaptsPreview(Condition.adhd),
          store: storeFor(reporting(reported), approaches: state),
          enabled: allWave1,
        );
        final row = find.ancestor(
          of: find.text(adhdApproach.change('adhd.up-to-three')!.summary, skipOffstage: false),
          matching: find.byType(SettingsSwitchRow),
        );
        expect(find.descendant(of: row, matching: anyText(words), skipOffstage: false), findsOneWidget);
      }

      final adhdOnly = ApproachState({Condition.adhd: lowPeriod.choices[Condition.adhd]!});
      // Control: nothing holds the offer down.
      await expectUpToThree(adhdOnly, {
        Condition.adhd,
      }, 'On. Nouri will use this when the screen that needs it is built');
      // A depression low period holds the offer to 1.
      await expectUpToThree(lowPeriod, lowPeriod.choices.keys.toSet(), 'held back');
      // Reported binge eating: the eating-disorder gate holds it to 1.
      await expectUpToThree(adhdOnly, {Condition.adhd, Condition.bingeEating}, 'held back');
    });

    test('numbers switched off by the person stay off with any approach', () {
      final c = containerFor(
        approaches: ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}),
        enabled: allWave1,
        profile: reporting({Condition.adhd}),
      );
      expect(c.read(numbersShownProvider), isTrue);
      c.read(settingsProvider.notifier).toggleNumbers();
      expect(c.read(numbersShownProvider), isFalse);
    });

    test('approaches never change the gates, for every subset of wave 1', () {
      final conditions = allWave1.toList();
      for (var mask = 0; mask < 1 << conditions.length; mask++) {
        final chosen = {
          for (var i = 0; i < conditions.length; i++)
            if (mask & (1 << i) != 0) conditions[i],
        };
        final state = ApproachState({
          for (final c in chosen)
            c: ApproachChoice(
              startedOn: today,
              answers: InsideAnswers(lowPeriodSince: today, wantsUpToThree: true, appetite: Appetite.less),
            ),
        });
        final withFlag = containerFor(approaches: state, enabled: allWave1, profile: reporting(chosen));
        final without = containerFor(approaches: state, enabled: const {}, profile: reporting(chosen));
        final gates = withFlag.read(gatesProvider);
        expect(withFlag.read(adaptationProvider).gates, same(gates));
        expect(withFlag.read(adaptationProvider).activeConditions, chosen);
        // Never more numbers, never a higher offer than the gate allows, and
        // never more numbers than without the flag.
        if (!without.read(numbersShownProvider)) expect(withFlag.read(numbersShownProvider), isFalse);
        expect(withFlag.read(reminderOfferCapProvider), lessThanOrEqualTo(gates.maxReminders));
        expect(withFlag.read(gatesProvider).maxReminders, without.read(gatesProvider).maxReminders);
      }
    });
  });
}

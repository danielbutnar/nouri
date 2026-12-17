// What the family build must never show, and what no build may leak:
// - The GitHub Pages build passes no NOURI_CONDITIONS, and with the default
//   flag nothing condition-related is reachable from Me (0015 decision 6;
//   0003 part 2.3).
// - Household members and reminders never see a condition (0014; 0015 decision 7;
//   README §8).
// - 112 comes first; the only other numbers are the two lines verified from
//   official sources, beside their own approaches (0003 part 2.2).
// - Every screen file cites its behaviour evidence.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/conditions/conditions_flags.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_copy.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import 'conditions_support.dart';

/// Every condition with an approach (both waves), reported, under consent,
/// with every approach chosen, every wave-2 answer given, the opt-in
/// changes on and a low period on: the most there is to leak.
MemoryUserDataRepository everythingOn() => storeFor(
  reporting(allEleven),
  approaches: ApproachState({
    for (final c in allEleven)
      c: ApproachChoice(
        startedOn: today,
        onChanges: const {'autism.widening', 'insomnia.more-sleep-goal'},
        answers: InsideAnswers.limited(
          lowPeriodSince: today,
          takesStimulant: true,
          doseMinute: 8 * 60,
          wantsUpToThree: true,
          alcoholGoal: AlcoholGoal.notAtAll,
          quitDate: today,
          numbersFeel: NumbersFeel.makeWorried,
          possibleCausesWhen: PossibleCausesWhen.whenIAsk,
          wantsFixedMealTimes: true,
          safeFoods: const ['tuna'],
          sensoryAvoid: const {SensoryAvoid.textures},
          wantsWidening: true,
          sleepStartMinute: 23 * 60,
          sleepEndMinute: 7 * 60,
          painOrFatigue: PainOrFatigue.both,
          ownActivityLevel: 'two short walks',
          activityLevelByClinician: true,
        ),
      ),
  }),
);

/// Words that would tell someone a condition, in English and Romanian.
final conditionWords = <String>{
  for (final a in allApproaches) ...[a.name, a.nameRo],
  for (final c in allEleven) conditionLabels[c]!,
  // Wave 2 (phase 6b): the answers and states only an approach knows.
  'low energy',
  'energie puțină',
  'safe food',
  'alimentele tale sigure',
  'activity level',
  'two short walks',
  'clinician',
  'ME/CFS',
  'ARFID',
  'anxi',
  'bipolar',
  'insomn',
  'memory',
  'worth checking',
  'CBT',
  'adapts to you',
  'adaptează',
  'approach',
  'abordare',
  'low period',
  'stimulant',
  'smoking',
  'fumat',
  'binge',
  'depres',
};

List<String> leaks(Iterable<String> texts) => [
  for (final text in texts)
    for (final word in conditionWords)
      if (text.toLowerCase().contains(word.toLowerCase())) '"$word" in "$text"',
];

void main() {
  group('the family build', () {
    test('pages.yml never passes NOURI_CONDITIONS', () {
      final workflow = File('../.github/workflows/pages.yml').readAsStringSync();
      expect(workflow, contains('flutter build web'));
      expect(workflow, isNot(contains('NOURI_CONDITIONS')));
      expect(workflow, isNot(contains('dart-define')));
    });

    test('no workflow passes NOURI_CONDITIONS', () {
      for (final file in Directory('../.github/workflows').listSync().whereType<File>()) {
        expect(file.readAsStringSync(), isNot(contains('NOURI_CONDITIONS')), reason: file.path);
      }
    });

    testWidgets('with the default flag, nothing condition-related is reachable from Me', (tester) async {
      // No override: the build's own flag, as the family build has it.
      final app = await openApp(tester, Routes.me, store: everythingOn());
      expect(app.read(enabledConditionsProvider), isEmpty);
      expect(app.read(availableConditionsProvider), isEmpty);
      expect(app.read(adaptationProvider).active, isEmpty);
      expect(anyText('How Nouri adapts to you'), findsNothing);
      expect(anyText('ADAPTED TO YOU'), findsNothing);
      expect(allTexts(tester).where((t) => t.toLowerCase().contains('adapt')), isEmpty);

      // Typed addresses lead back to Me.
      for (final address in ['/adapts', for (final c in allEleven) Routes.adaptsPreview(c)]) {
        await openApp(tester, address, store: everythingOn());
        expect(location(tester), Routes.me, reason: address);
      }
    });

    testWidgets('with the default flag, stored choices change no number and no reminder offer', (tester) async {
      final app = await openApp(tester, Routes.today, store: everythingOn());
      final gates = app.read(gatesProvider);
      expect(app.read(adaptationProvider).gates, same(gates));
      // Binge eating reported: the gate itself keeps numbers off, as before.
      expect(app.read(numbersShownProvider), gates.numbersShown(true));
      expect(app.read(reminderOfferCapProvider), 1);
    });
  });

  group('never shown to household members or in reminders', () {
    testWidgets('Household shows no condition word, with every approach on', (tester) async {
      final app = await openApp(tester, Routes.household, store: everythingOn(), enabled: allEleven);
      expect(app.read(adaptationProvider).activeConditions, allEleven);
      expect(location(tester), Routes.household);
      expect(leaks(allTexts(tester)), isEmpty);
    });

    testWidgets('Reminders and Today show no condition word, with every approach on', (tester) async {
      for (final route in [Routes.reminders, Routes.today]) {
        await openApp(tester, route, store: everythingOn(), enabled: allEleven);
        expect(leaks(allTexts(tester)), isEmpty, reason: route);
      }
    });

    testWidgets('a reminder due on Today shows no condition word', (tester) async {
      // Evening, after the default dinner reminder time.
      final store = everythingOn();
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(store: store, demo: false, now: DateTime(2026, 12, 16, 20, 30)),
            enabledConditionsProvider.overrideWithValue(allEleven),
          ],
          child: const NouriApp(initialLocation: Routes.today),
        ),
      );
      await tester.pumpAndSettle();
      expect(anyText('Add a meal'), findsWidgets, reason: 'the reminder shows');
      expect(leaks(allTexts(tester)), isEmpty);
    });

    test('household and reminder code never reads conditions or approaches', () {
      final files = [
        File('lib/features/chat_me/household_screen.dart'),
        File('lib/features/chat_me/household_state.dart'),
        ...Directory('lib/features/reminders').listSync().whereType<File>(),
      ];
      for (final file in files) {
        final source = file.readAsStringSync();
        for (final banned in [
          'conditions/',
          'approachesProvider',
          'adaptationProvider',
          'availableConditionsProvider',
          '.conditions',
          'Condition.',
        ]) {
          expect(source, isNot(contains(banned)), reason: '${file.path} mentions $banned');
        }
      }
    });
  });

  group('helplines: 112 first, then only the two verified lines', () {
    // 0003 part 2.2; research/behaviour/conditions/helplines-ro.md.
    List<String> numbersIn(WidgetTester tester) => [
      for (final text in allTexts(tester))
        ...RegExp(r'\d{3,}').allMatches(text.replaceAll(RegExp(r'[\s.-]'), '')).map((m) => m[0]!),
    ];
    const crisis = '0800801200';
    const quit = '0800878673';
    // The day both lines were checked (helplines.dart); the demo day is
    // the day before, when only 112 shows.
    final checked = DateTime(2026, 12, 17, 9);

    testWidgets('the approach screens show no number but 112 and the verified lines', (tester) async {
      final numbers = <String>{};
      for (final route in ['/adapts', for (final c in allEleven) Routes.adaptsPreview(c)]) {
        await openApp(tester, route, store: everythingOn(), enabled: allEleven, now: checked);
        numbers.addAll(numbersIn(tester));
      }
      expect({'112', crisis, quit}.containsAll(numbers), isTrue, reason: '$numbers');
      expect(numbers, contains('112'));
    });

    testWidgets('each preview shows 112 first, then its own line with hours and check hours', (tester) async {
      final expected = {
        Condition.depression: [crisis],
        Condition.anxiety: [crisis],
        Condition.bipolarDisorder: [crisis],
        Condition.quittingSmoking: [quit],
      };
      for (final c in allEleven) {
        await openApp(tester, Routes.adaptsPreview(c), store: everythingOn(), enabled: allEleven, now: checked);
        final found = numbersIn(tester);
        expect(found, isNotEmpty, reason: c.name);
        expect(found.first, '112', reason: c.name);
        expect(found.toSet().difference({'112'}).toList(), expected[c] ?? const <String>[], reason: c.name);
        final texts = allTexts(tester).join('\n');
        if (expected.containsKey(c)) {
          expect(texts, contains('check hours'), reason: c.name);
        }
        if (expected[c]?.contains(crisis) ?? false) {
          expect(texts, contains('19:00–07:00'), reason: c.name);
          expect(texts, contains('At any other time, or if you are in danger now, call 112.'), reason: c.name);
        }
      }
    });

    test('no phone number or tel: link in the conditions code', () {
      for (final file in Directory('lib/features/conditions').listSync().whereType<File>()) {
        final source = file.readAsStringSync();
        expect(source, isNot(contains('tel:')), reason: file.path);
        // A string literal holding 3 or more digits in a row.
        final literals = RegExp(r"'[^'\n]*\d{3,}[^'\n]*'").allMatches(source).map((m) => m[0]);
        expect(literals, isEmpty, reason: file.path);
      }
    });
  });

  test('every conditions screen file cites its behaviour evidence', () {
    for (final name in ['adapts_entry.dart', 'adapts_screen.dart', 'approach_preview_screen.dart']) {
      final source = File('lib/features/conditions/$name').readAsStringSync();
      final header = source.split('\nimport ').first;
      for (final cite in ['0015 decision 2', 'README.md §7', '[O20]', '[O24]']) {
        expect(header, contains(cite), reason: '$name should cite $cite');
      }
    }
  });

  test('citations to 0015 name its criteria or decision items, never sections (verify round 2)', () {
    // 0015 has criteria 1-6 and decision items 1-9; "§n" and "ground rule n"
    // point at parts it does not have.
    final wrong = RegExp(r'0015 (§|ground\s*(//\s*)?rule)');
    for (final dir in ['lib', '../packages/engine/lib']) {
      for (final file in Directory(dir).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        expect(wrong.hasMatch(file.readAsStringSync()), isFalse, reason: file.path);
      }
    }
  });

  testWidgets('the model would see tags, never a condition (0015 decision 7)', (tester) async {
    final app = await openApp(tester, Routes.adapts, store: everythingOn(), enabled: allEleven);
    final tags = app.read(adaptationProvider).modelTags;
    expect(tags, isNotEmpty);
    // "no_alcohol" is the README §8 example of an allowed tag: it names what
    // to leave out, not the person's condition.
    for (final tag in tags) {
      for (final word in [
        'adhd',
        'depress',
        'binge',
        'smok',
        'fumat',
        'recovery',
        'disorder',
        // Wave 2 (phase 6b).
        'anxi',
        'bipolar',
        'autis',
        'arfid',
        'insomn',
        'memory',
        'pain',
        'mecfs',
        'me_cfs',
        'fatigue',
      ]) {
        expect(tag.toLowerCase(), isNot(contains(word)));
      }
    }
    for (final c in Condition.values) {
      expect(tags.map((t) => t.toLowerCase()), isNot(contains(c.name.toLowerCase())));
    }
  });

  testWidgets('a store from the flag-on build opened by the family build keeps working', (tester) async {
    final store = everythingOn();
    await openApp(tester, Routes.me, store: store);
    expect(anyText('How Nouri adapts to you'), findsNothing);
    await tapOn(tester, find.text('Your answers'));
    expect(location(tester), Routes.answers);
  });
}

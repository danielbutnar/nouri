// What the family build must never show, and what no build may leak:
// - The GitHub Pages build passes no NOURI_CONDITIONS, and with the default
//   flag nothing condition-related is reachable from Me (0015 decision 6;
//   0003 part 2.3).
// - Household members and reminders never see a condition (0014; 0015 decision 7;
//   README §8).
// - The only helpline number is 112 (0003 part 2.2).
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

/// Every wave-1 condition, reported, under consent, with every approach
/// chosen and a low period on: the most there is to leak.
MemoryUserDataRepository everythingOn() => storeFor(
  reporting(allWave1),
  approaches: ApproachState({
    for (final c in allWave1)
      c: ApproachChoice(
        startedOn: today,
        answers: InsideAnswers(
          lowPeriodSince: today,
          takesStimulant: true,
          doseMinute: 8 * 60,
          wantsUpToThree: true,
          alcoholGoal: AlcoholGoal.notAtAll,
          quitDate: today,
        ),
      ),
  }),
);

/// Words that would tell someone a condition, in English and Romanian.
final conditionWords = <String>{
  for (final a in wave1Approaches) ...[a.name, a.nameRo],
  for (final c in allWave1) conditionLabels[c]!,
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
      for (final address in ['/adapts', for (final c in allWave1) Routes.adaptsPreview(c)]) {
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
      final app = await openApp(tester, Routes.household, store: everythingOn(), enabled: allWave1);
      expect(app.read(adaptationProvider).activeConditions, allWave1);
      expect(location(tester), Routes.household);
      expect(leaks(allTexts(tester)), isEmpty);
    });

    testWidgets('Reminders and Today show no condition word, with every approach on', (tester) async {
      for (final route in [Routes.reminders, Routes.today]) {
        await openApp(tester, route, store: everythingOn(), enabled: allWave1);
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
            enabledConditionsProvider.overrideWithValue(allWave1),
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

  group('helplines: only 112', () {
    testWidgets('the approach screens show no number but 112', (tester) async {
      final numbers = <String>{};
      for (final route in ['/adapts', for (final c in allWave1) Routes.adaptsPreview(c)]) {
        await openApp(tester, route, store: everythingOn(), enabled: allWave1);
        for (final text in allTexts(tester)) {
          numbers.addAll(RegExp(r'\d{3,}').allMatches(text.replaceAll(RegExp(r'[\s.-]'), '')).map((m) => m[0]!));
        }
      }
      expect(numbers, {'112'});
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
    final app = await openApp(tester, Routes.adapts, store: everythingOn(), enabled: allWave1);
    final tags = app.read(adaptationProvider).modelTags;
    expect(tags, isNotEmpty);
    // "no_alcohol" is the README §8 example of an allowed tag: it names what
    // to leave out, not the person's condition.
    for (final tag in tags) {
      for (final word in ['adhd', 'depress', 'binge', 'smok', 'fumat', 'recovery', 'disorder']) {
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

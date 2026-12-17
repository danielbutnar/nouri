// "In use now" only for what the app applies (audit B4 / BPS-1). The one
// list is appliedEffectConsumers (approaches_state.dart); these tests fail
// when an effect is listed but nothing reads its provider, when a change
// says "In use now" without the app applying all it sets, and they check
// each status on the "How Nouri adapts to you" screen in English and
// Romanian.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/widgets/settings_rows.dart';
import 'package:nouri/features/conditions/adapts_screen.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/conditions/conditions_copy.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';
import 'conditions_support.dart';

/// Every Dart file in lib/, with its path.
Map<String, String> _libSources() => {
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.dart')) f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
};

/// The files outside the conditions screens that read [provider].
List<String> _readers(Map<String, String> sources, String provider) {
  final read = RegExp(r'ref\s*\.\s*(watch|read|listen)\(\s*' + RegExp.escape(provider) + r'\b');
  return [
    for (final e in sources.entries)
      if (!e.key.startsWith('lib/features/conditions/') && read.hasMatch(e.value)) e.key,
  ];
}

/// The body of `final [provider] = Provider…;`.
String? _definition(Map<String, String> sources, String provider) {
  final def = RegExp(r'final ' + RegExp.escape(provider) + r'\s*=\s*Provider[\s\S]*?\n\}?\);');
  for (final source in sources.values) {
    final match = def.firstMatch(source);
    if (match != null) return match.group(0);
  }
  return null;
}

/// What the provider's definition must read from the resolver for [effect].
String _engineRead(AppliedEffect effect) => switch (effect) {
  AppliedEffect.wordsOnlyFeedback => '.numbersShown(',
  AppliedEffect.lowPeriodReminderCap => 'reminderCount.lowPeriod',
  AppliedEffect.sleepQuietWindows => 'reminderStyle.quietWindows',
};

const _notBuilt = 'On. Nouri will use this when the screen that needs it is built';

void main() {
  group('the list of applied effects', () {
    final sources = _libSources();

    test('every listed effect has a provider that reads it and a reader outside the conditions screens', () {
      expect(appliedEffectConsumers, isNotEmpty);
      for (final MapEntry(key: effect, value: provider) in appliedEffectConsumers.entries) {
        final definition = _definition(sources, provider);
        expect(definition, isNotNull, reason: '$effect: no "final $provider = Provider" in lib/');
        expect(definition, contains('adaptationProvider'), reason: '$effect: $provider does not read the resolver');
        expect(definition, contains(_engineRead(effect)), reason: '$effect: $provider does not read its value');
        expect(_readers(sources, provider), isNotEmpty, reason: '$effect is listed, but nothing reads $provider');
      }
    });

    test('the "up to 3" offer is not listed because nothing reads it yet', () {
      // When a screen starts reading it, add it to appliedEffectConsumers
      // (and AppliedEffect), and this test will tell you to.
      expect(_readers(sources, 'reminderOfferCapProvider'), isEmpty);
    });
  });

  group('changeStatus', () {
    // Answers that set as much as the questions can.
    final answerSets = [
      const InsideAnswers(),
      InsideAnswers(
        takesStimulant: true,
        doseMinute: 8 * 60,
        wearOffMinute: 14 * 60,
        wantsUpToThree: true,
        appetite: Appetite.less,
        lowPeriodSince: today,
        alcoholGoal: AlcoholGoal.notAtAll,
        quitDate: today,
        sensoryAvoid: const {SensoryAvoid.textures},
        wantsWidening: true,
        sleepStartMinute: 23 * 60,
        sleepEndMinute: 7 * 60,
        ownActivityLevel: 'a short walk',
        numbersFeel: NumbersFeel.makeWorried,
      ),
    ];

    test('"In use now" only when the app applies everything the change sets', () {
      final inUse = <String>{};
      for (final approach in allApproaches) {
        for (final change in approach.changes) {
          for (final answers in answerSets) {
            final choice = ApproachChoice(startedOn: today, answers: answers, onChanges: {change.id});
            final status = changeStatus(change, choice, today: today, eatingDisorderGate: false);
            final wiring = wiringOf(change.effectFor(answers), appliedEffects);
            if (status == ChangeStatus.inUse || status == ChangeStatus.safetyOn) {
              expect(
                wiring == EffectWiring.all || (wiring == EffectWiring.setsNothing && change.displayOnly),
                isTrue,
                reason: '${change.id} says in use, but the app applies ${wiring.name}',
              );
              inUse.add(change.id);
            }
            if (wiring == EffectWiring.none && change.isOnFor(choice) && change.appliesTo(answers, today)) {
              expect(status, ChangeStatus.notBuilt, reason: change.id);
            }
          }
        }
      }
      // What the app really applies today (verified against lib/, not the
      // docs). A change joins this list only with its consumer.
      expect(inUse, {'depression.low-period-reminders', 'anxiety.numbers-worry', 'pacing.own-level'});
    });

    test('a change whose words promise an unbuilt part is only partly in use (review of B4)', () {
      final byId = {
        for (final a in allApproaches)
          for (final c in a.changes) c.id: c,
      };
      for (final MapEntry(key: id, value: words) in unbuiltPromises.entries) {
        final change = byId[id];
        expect(change, isNotNull, reason: id);
        // The entry stays tied to the words it quotes.
        expect(change!.summary, contains(words), reason: id);
        for (final answers in answerSets) {
          final choice = ApproachChoice(startedOn: today, answers: answers, onChanges: {id});
          final status = changeStatus(change, choice, today: today, eatingDisorderGate: false);
          expect(status, isNot(ChangeStatus.inUse), reason: id);
          expect(status, isNot(ChangeStatus.safetyOn), reason: id);
        }
      }
      final words = depressionApproach.change('depression.words-in-low-period')!;
      final low = ApproachChoice(
        startedOn: today,
        answers: InsideAnswers(lowPeriodSince: today),
      );
      expect(changeStatus(words, low, today: today, eatingDisorderGate: false), ChangeStatus.partlyInUse);
    });

    test('"used when your answers fit" only for a change the app could use (review of B4)', () {
      // Nothing reads the "up to 3" offer: unanswered, it is not built, not
      // "on when it fits".
      for (final change in [adhdApproach.change('adhd.up-to-three')!, memoryApproach.change('memory.up-to-three')!]) {
        final status = changeStatus(change, ApproachChoice(startedOn: today), today: today, eatingDisorderGate: false);
        expect(status, ChangeStatus.notBuiltNotFits, reason: change.id);
      }
      // Control: words only outside a low period can be used once it fits.
      expect(
        changeStatus(
          depressionApproach.change('depression.words-in-low-period')!,
          ApproachChoice(startedOn: today),
          today: today,
          eatingDisorderGate: false,
        ),
        ChangeStatus.onWhenFits,
      );
      for (final approach in allApproaches) {
        for (final change in approach.changes) {
          for (final answers in answerSets) {
            final choice = ApproachChoice(startedOn: today, answers: answers, onChanges: {change.id});
            final status = changeStatus(change, choice, today: today, eatingDisorderGate: false);
            if (status != ChangeStatus.onWhenFits) continue;
            final wiring = wiringOf(change.effectFor(answers), appliedEffects);
            expect(wiring, isNot(EffectWiring.none), reason: '${change.id} says "used when your answers fit"');
          }
        }
      }
    });

    test('with nothing applied, nothing is "in use" but the display-only line', () {
      for (final approach in allApproaches) {
        for (final change in approach.changes) {
          for (final answers in answerSets) {
            final choice = ApproachChoice(startedOn: today, answers: answers, onChanges: {change.id});
            final status = changeStatus(change, choice, today: today, eatingDisorderGate: false, applied: const {});
            if (!change.displayOnly) expect(status, isNot(ChangeStatus.inUse), reason: change.id);
          }
        }
      }
    });

    test('a safety rule holding on a change nothing applies does not say "in use"', () {
      final change = alcoholApproach.change('alcohol.not-at-all')!;
      final status = changeStatus(
        change,
        ApproachChoice(startedOn: today),
        today: today,
        eatingDisorderGate: false,
        settled: const {'alcohol.not-at-all': SafetySettles.keptOn},
      );
      expect(status, ChangeStatus.safetyOnNotBuilt);
    });

    test('every status has its own words in both languages, and only the applied ones say "in use"', () {
      for (final status in ChangeStatus.values) {
        final words = statusWords(status, fixed: false);
        expect(words.en.trim(), isNotEmpty, reason: '$status');
        expect(words.ro.trim(), isNotEmpty, reason: '$status');
        final claimsUse = status == ChangeStatus.inUse || status == ChangeStatus.safetyOn;
        expect(words.en.contains('In use now'), claimsUse, reason: '$status: ${words.en}');
        expect(words.ro.contains('Folosit acum'), claimsUse, reason: '$status: ${words.ro}');
      }
      expect({for (final s in ChangeStatus.values) statusWords(s, fixed: false).en}.length, ChangeStatus.values.length);
    });
  });

  group('each status on "How Nouri adapts to you"', () {
    /// The row of [change] on screen (a switch row, or a fixed one).
    Finder rowOf(ApproachChange change, Language language) => find
        .ancestor(
          of: find.text(language == Language.romanian ? change.summaryRo : change.summary, skipOffstage: false),
          matching: find.byWidgetPredicate((w) => w is SettingsSwitchRow || w is Column),
        )
        .first;

    Future<void> expectStatus(
      WidgetTester tester, {
      required Profile profile,
      required ApproachState approaches,
      required ApproachChange change,
      required Words words,
    }) async {
      for (final language in Language.values) {
        await openApp(
          tester,
          Routes.adapts,
          store: storeFor(
            profile,
            approaches: approaches,
            settings: demoSettings().copyWith(language: language),
          ),
          enabled: allEleven,
        );
        final text = words.of(language);
        expect(
          find.descendant(of: rowOf(change, language), matching: anyText(text), skipOffstage: false),
          findsOneWidget,
          reason: '${change.id} ($language): "$text"',
        );
        if (words != ConditionsCopy.inUse) {
          final inUse = ConditionsCopy.inUse.of(language);
          expect(
            find.descendant(of: rowOf(change, language), matching: anyText(inUse), skipOffstage: false),
            findsNothing,
            reason: '${change.id} ($language)',
          );
        }
      }
    }

    final lowPeriod = InsideAnswers(lowPeriodSince: today);

    testWidgets('in use: in a low period, no reminder step-up above 1', (tester) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.depression}),
        approaches: ApproachState({Condition.depression: ApproachChoice(startedOn: today, answers: lowPeriod)}),
        change: depressionApproach.change('depression.low-period-reminders')!,
        words: ConditionsCopy.inUse,
      );
    });

    testWidgets('partly in use: words only in a low period, but nothing names what went OK yet', (tester) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.depression}),
        approaches: ApproachState({Condition.depression: ApproachChoice(startedOn: today, answers: lowPeriod)}),
        change: depressionApproach.change('depression.words-in-low-period')!,
        words: ConditionsCopy.partlyInUse,
      );
    });

    testWidgets('not built yet, unanswered: "up to 3" is neither "used when your answers fit" nor "will use"', (
      tester,
    ) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.adhd}),
        approaches: ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}),
        change: adhdApproach.change('adhd.up-to-three')!,
        words: ConditionsCopy.notBuiltNotFits,
      );
    });

    // R1-1: an unbuilt change the answers rule out never says "On. Nouri
    // will use this", on the adapts screen or in the preview.
    final ruledOut = <(Condition, ApproachChange, InsideAnswers)>[
      (
        Condition.bipolarDisorder,
        bipolarApproach.change('bipolar.fixed-meal-times')!,
        const InsideAnswers(wantsFixedMealTimes: false),
      ),
      (
        Condition.anxiety,
        anxietyApproach.change('anxiety.worth-checking-list')!,
        const InsideAnswers(possibleCausesWhen: PossibleCausesWhen.straightAway),
      ),
    ];

    testWidgets('not built and ruled out by the answers: "not used with your answers"', (tester) async {
      for (final (condition, change, answers) in ruledOut) {
        await expectStatus(
          tester,
          profile: reporting({condition}),
          approaches: ApproachState({condition: ApproachChoice(startedOn: today, answers: answers)}),
          change: change,
          words: ConditionsCopy.notBuiltNotFits,
        );
        // expectStatus ends on the last language.
        final language = Language.values.last;
        final row = find.ancestor(
          of: find.text(language == Language.romanian ? change.summaryRo : change.summary, skipOffstage: false),
          matching: find.byType(SettingsSwitchRow),
        );
        expect(row, findsOneWidget, reason: change.id);
        expect(
          find.descendant(of: row, matching: anyText(ConditionsCopy.notBuilt.of(language))),
          findsNothing,
          reason: change.id,
        );
      }
    });

    testWidgets('not built and ruled out by the answers: the preview says "not used with your answers above"', (
      tester,
    ) async {
      for (final (condition, change, answers) in ruledOut) {
        await openApp(
          tester,
          Routes.adaptsPreview(condition),
          store: storeFor(
            reporting({condition}),
            approaches: ApproachState({condition: ApproachChoice(startedOn: today, answers: answers)}),
          ),
          enabled: allEleven,
        );
        final row = find.ancestor(
          of: find.text(change.summary, skipOffstage: false),
          matching: find.byType(SettingsSwitchRow),
        );
        expect(row, findsOneWidget, reason: change.id);
        expect(find.descendant(of: row, matching: anyText(ConditionsCopy.notWithAnswers.en)), findsOneWidget);
        // The title does not tell the person they gave the opposite answer
        // (phase 6b verify round 2, EV2-2).
        expect(find.descendant(of: row, matching: anyText(RegExp(r'^You (said|chose)'))), findsNothing);
        expect(
          find.descendant(of: row, matching: anyText(ConditionsCopy.notBuilt.en)),
          findsNothing,
          reason: change.id,
        );
      }
    });

    testWidgets('partly in use: "Low energy today" caps reminder step-ups, the rest waits', (tester) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.chronicPainOrMeCfs}),
        approaches: ApproachState({Condition.chronicPainOrMeCfs: ApproachChoice(startedOn: today, answers: lowPeriod)}),
        change: chronicPainOrMeCfsApproach.change('pacing.low-energy-day')!,
        words: ConditionsCopy.partlyInUse,
      );
    });

    testWidgets('not built yet: ADHD short plans (the plan is still 7 days)', (tester) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.adhd}),
        approaches: ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}),
        change: adhdApproach.change('adhd.short-plans')!,
        words: ConditionsCopy.notBuilt,
      );
      expect(ConditionsCopy.notBuilt.en, _notBuilt);
    });

    testWidgets('on when the answers fit: words only, outside a low period', (tester) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.depression}),
        approaches: ApproachState({Condition.depression: ApproachChoice(startedOn: today)}),
        change: depressionApproach.change('depression.words-in-low-period')!,
        words: ConditionsCopy.onWhenFits,
      );
    });

    testWidgets('held on by a safety rule, not built yet: no alcohol in pregnancy', (tester) async {
      await expectStatus(
        tester,
        profile: reporting({Condition.alcohol}).copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant),
        approaches: ApproachState({
          Condition.alcohol: ApproachChoice(
            startedOn: today,
            answers: const InsideAnswers(alcoholGoal: AlcoholGoal.notAtAll),
          ),
        }),
        change: alcoholApproach.change('alcohol.not-at-all')!,
        words: ConditionsCopy.safetyOnNotBuilt,
      );
    });
  });
}

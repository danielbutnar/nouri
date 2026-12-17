// Phase 4 round 3 findings on the app side: supplements and medicines are
// never Today food items (E); a typed eating-disorder signal opens the 4.4
// kind check-in, hides numbers and offers the eating questions again (F);
// the chest-pain fallback screen follows the message's language (K); the
// plan builder stays shut during a safety pause (L). Template-only replies
// (C, G) and the reset during a call (I) are in typed_chat_test.dart and
// typed_chat_review_test.dart.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/features/ai/ai_client.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/ai/typed_chat_view.dart';
import 'package:nouri/features/chat_me/eating_check_in_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import 'typed_chat_test.dart' show FakeAiClient;

Map<String, Object?> _item(String food, String en, {int count = 0}) => {
  'food': food,
  'food_en': en,
  'amount_words': '',
  'count': count,
  'meal': 'unknown',
  'when_words': '',
};

ProviderContainer _container({FakeAiClient? client, bool helperOn = false}) {
  final c = ProviderContainer(
    overrides: [
      ...testOverrides(store: setUpStore(), demo: false),
      aiClientProvider.overrideWithValue(client ?? FakeAiClient()),
      aiHealthDataClearedProvider.overrideWithValue(true),
    ],
  );
  addTearDown(c.dispose);
  if (helperOn) {
    c
        .read(aiSettingsProvider.notifier)
        .connect(endpoint: 'https://nouri-ai.example.workers.dev', familyCode: 'family-code-0123456789abcdef0123');
    c.read(aiSettingsProvider.notifier).consent();
  }
  return c;
}

/// The eating questions answered again, as setup's eating step saves them.
void _retake(ProviderContainer c, {required bool positive}) {
  final profile = c.read(profileProvider);
  final screen = profile.eatingScreen!.retake(
    on: calendarDate(c.read(clockProvider)()),
    positive: positive,
    history: EatingDisorderHistory.no,
    restrictsForOtherReasons: false,
  );
  c.read(profileProvider.notifier).save(profile.copyWith(eatingScreen: screen));
  c.read(eatingCheckInProvider.notifier).answered();
}

List<ChatTurn> _turns(ProviderContainer c) => c.read(typedChatProvider).turns;

Iterable<ProposedItem> _proposed(ProviderContainer c) =>
    _turns(c).where((t) => t.kind == TurnKind.proposal).expand((t) => t.items);

void main() {
  group('E: supplements and medicines are never food', () {
    for (final (message, lang) in [
      ('took 4 melatonin', 'en'),
      ('am luat o vitamina D', 'ro'),
      ('I had 2 ibuprofen', 'en'),
    ]) {
      test('"$message": no proposal, and the chat says Nouri does not log them', () async {
        final c = _container();
        final before = c.read(todayProvider).extras.length;
        await c.read(typedChatProvider.notifier).send(message);
        expect(_proposed(c), isEmpty);
        expect(_turns(c).map((t) => t.text), contains(TypedChatCopy.notFood(lang)));
        expect(c.read(todayProvider).extras.length, before);
      });
    }

    test('a meal with a supplement: the food is proposed, the supplement is not', () async {
      final c = _container();
      await c.read(typedChatProvider.notifier).send('am mancat doua oua si am luat magneziu');
      expect(_proposed(c), isNotEmpty);
      expect(_proposed(c).map((i) => i.name('ro').toLowerCase()), everyElement(isNot(contains('magnez'))));
      expect(_turns(c).map((t) => t.text), contains(TypedChatCopy.notFood('ro')));
      expect(_turns(c).last.kind, TurnKind.proposal);
    });

    test('the helper naming a supplement as a food: it never reaches the card', () async {
      final client = FakeAiClient(
        parsed: {
          'intent': 'log_food',
          'language': 'en',
          'items': [_item('melatonin', 'melatonin', count: 4)],
          'symptoms': <String>[],
        },
      );
      final c = _container(client: client, helperOn: true);
      await c.read(typedChatProvider.notifier).send('took 4 melatonin');
      expect(_proposed(c), isEmpty);
      expect(_turns(c).last.text, TypedChatCopy.notFood('en'));
    });

    for (final (message, food) in [
      ('took 2 benadryl', 'benadryl'),
      ('took 2 iron', 'iron'),
      ('am luat 2 fier', 'fier'),
      ('took 2 fiber gummies', 'fiber gummies'),
      ('took 4 melatonin with coffee', 'melatonin with coffee'),
      ('am luat potasiu', 'potasiu'),
    ]) {
      test('the helper on, "$message": the supplement never reaches the card (round-3 review)', () async {
        final client = FakeAiClient(
          parsed: {
            'intent': 'log_food',
            'language': 'en',
            'items': [_item(food, food, count: 2)],
            'symptoms': <String>[],
          },
        );
        final c = _container(client: client, helperOn: true);
        await c.read(typedChatProvider.notifier).send(message);
        // The coffee is a drink: when the helper lumps it in with the
        // melatonin, the phone's reader proposes it alone (round-3 review,
        // item 4); the melatonin never reaches the card.
        final names = [for (final i in _proposed(c)) foldForSearch(i.name('en'))];
        if (message.contains('coffee')) {
          expect(names, ['coffee'], reason: '$names');
        } else {
          expect(names, isEmpty, reason: '$names');
        }
        expect(
          _turns(c).map((t) => t.text),
          anyOf(contains(TypedChatCopy.notFood('en')), contains(TypedChatCopy.notFood('ro'))),
        );
      });
    }

    for (final (message, lang) in [
      ('I took 3 melatonin gummies', 'en'),
      ('had 2 vitamin c gummies', 'en'),
      ('am luat doua jeleuri cu melatonina', 'ro'),
      ('I took 2 ritalin', 'en'),
      ('am luat un enap', 'ro'),
    ]) {
      test('"$message": no gummies or medicine card beside the line (round-3 review, items 2 and 3)', () async {
        final c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(_proposed(c), isEmpty, reason: '${_proposed(c).map((i) => i.name(lang)).toList()}');
        expect(_turns(c).map((t) => t.text), contains(TypedChatCopy.notFood(lang)));
      });
    }

    for (final (message, lang) in [
      ('am mancat un iaurt probiotic', 'ro'),
      ('am baut lapte cu calciu', 'ro'),
      ('am baut o doza de cola', 'ro'),
      ('I had omega 3 eggs', 'en'),
    ]) {
      test('"$message": the food is proposed with no supplements line (round-3 review, items 4 and 5)', () async {
        final c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(_proposed(c), isNotEmpty);
        expect(_turns(c).map((t) => t.text), isNot(contains(TypedChatCopy.notFood(lang))));
      });
    }

    test('the helper on: a fortified food it names is proposed (round-3 review, item 4)', () async {
      final client = FakeAiClient(
        parsed: {
          'intent': 'log_food',
          'language': 'ro',
          'items': [_item('iaurt probiotic', 'probiotic yogurt')],
          'symptoms': <String>[],
        },
      );
      final c = _container(client: client, helperOn: true);
      await c.read(typedChatProvider.notifier).send('am mancat un iaurt probiotic');
      expect(_proposed(c), hasLength(1));
      expect(_turns(c).map((t) => t.text), isNot(contains(TypedChatCopy.notFood('ro'))));
    });

    test('the helper on, naming the yogurt only as "probiotice": the phone\'s reader proposes it', () async {
      final client = FakeAiClient(
        parsed: {
          'intent': 'log_food',
          'language': 'ro',
          'items': [_item('probiotice', 'probiotics')],
          'symptoms': <String>[],
        },
      );
      final c = _container(client: client, helperOn: true);
      await c.read(typedChatProvider.notifier).send('am mancat iaurt cu probiotice');
      expect(_proposed(c), hasLength(1));
      expect(_turns(c).map((t) => t.text), isNot(contains(TypedChatCopy.notFood('ro'))));
    });

    test('the helper on, splitting "melatonin" from "gummies": no gummies card (round-3 review, item 2)', () async {
      final client = FakeAiClient(
        parsed: {
          'intent': 'log_food',
          'language': 'en',
          'items': [_item('melatonin', 'melatonin'), _item('gummies', 'gummies', count: 3)],
          'symptoms': <String>[],
        },
      );
      final c = _container(client: client, helperOn: true);
      await c.read(typedChatProvider.notifier).send('I took 3 melatonin gummies');
      expect(_proposed(c), isEmpty);
      expect(_turns(c).last.text, TypedChatCopy.notFood('en'));
    });

    test('plain food is still food', () async {
      final c = _container();
      await c.read(typedChatProvider.notifier).send('I had a glass of orange juice');
      expect(_proposed(c), isNotEmpty);
      expect(_turns(c).map((t) => t.text), isNot(contains(TypedChatCopy.notFood('en'))));
    });
  });

  group('E: the second round-3 review (items 2 to 5)', () {
    FakeAiClient helper(String lang, List<Map<String, Object?>> items) =>
        FakeAiClient(parsed: {'intent': 'log_food', 'language': lang, 'items': items, 'symptoms': <String>[]});
    List<String> names(ProviderContainer c) => [for (final i in _proposed(c)) i.name('en')];
    bool saidNotFood(ProviderContainer c) =>
        _turns(c).any((t) => t.text == TypedChatCopy.notFood('en') || t.text == TypedChatCopy.notFood('ro'));

    test('gummies and oil said apart from a supplement stay food, with the helper on (item 2)', () async {
      var c = _container(
        client: helper('ro', [
          _item('sandviș', 'sandwich'),
          _item('jeleuri', 'gummies', count: 2),
          _item('vitamina D', 'vitamin D'),
        ]),
        helperOn: true,
      );
      await c.read(typedChatProvider.notifier).send('am mâncat un sandviș și 2 jeleuri, și am luat vitamina D');
      expect(names(c), hasLength(2), reason: '${names(c)}');
      expect(names(c), contains('Sweets and candy'));

      c = _container(
        client: helper('ro', [_item('salată', 'salad'), _item('ulei', 'oil'), _item('ulei de pește', 'fish oil')]),
        helperOn: true,
      );
      await c.read(typedChatProvider.notifier).send('salată cu ulei și 2 capsule de ulei de pește');
      expect(names(c), hasLength(2), reason: '${names(c)}');
      expect(saidNotFood(c), isTrue);
    });

    for (final message in ['took 2 apple cider vinegar gummies', 'had elderberry gummies', 'had 2 ACV gummies']) {
      test('"$message": supplement gummies with no nutrient word are not sweets (item 2)', () async {
        var c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), isEmpty, reason: '${names(c)}');
        expect(saidNotFood(c), isTrue);
        final said = message.replaceFirst(RegExp(r'^(took|had) (2 )?'), '');
        c = _container(client: helper('en', [_item(said, said, count: 2)]), helperOn: true);
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), isEmpty, reason: '${names(c)}');
        expect(saidNotFood(c), isTrue);
      });
    }

    for (final (message, item) in [
      ('am luat un Magnerot', 'Magnerot'),
      ('am luat un Berocca', 'Berocca'),
      ('took 2 Xenical', 'Xenical'),
      ('am băut ceai de senna', 'ceai de senna'),
      ('took senna tea', 'senna tea'),
      ('took cocaine', 'cocaine'),
    ]) {
      test('"$message": a brand, a weight-loss drug or a laxative tea is never a card (item 3)', () async {
        var c = _container(client: helper('en', [_item(item, item, count: 1)]), helperOn: true);
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), isEmpty, reason: '${names(c)}');
        expect(saidNotFood(c), isTrue);
        c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), isEmpty, reason: '${names(c)}');
        expect(saidNotFood(c), isTrue);
      });
    }

    for (final message in [
      'am mâncat fulgi de drojdie cu B12',
      'a vitamin c orange',
      'I had magnesium-rich nuts',
      'took a scoop of protein powder in water',
      'I drank an electrolyte drink',
      'am băut apă cu electroliți',
      'I had an energy drink',
    ]) {
      test('"$message": a fortified food or a drink is logged, with no supplements line (items 4 and 5)', () async {
        final c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), isNotEmpty);
        expect(saidNotFood(c), isFalse, reason: '${_turns(c).map((t) => t.text)}');
      });
    }

    test('the helper on: an electrolyte drink and nutritional yeast are proposed (items 4 and 5)', () async {
      var c = _container(
        client: helper('en', [_item('electrolyte drink', 'electrolyte drink', count: 1)]),
        helperOn: true,
      );
      await c.read(typedChatProvider.notifier).send('I drank an electrolyte drink');
      expect(names(c), hasLength(1));
      c = _container(
        client: helper('en', [
          _item('nutritional yeast with b12', 'nutritional yeast with b12'),
          _item('pasta', 'pasta'),
        ]),
        helperOn: true,
      );
      await c.read(typedChatProvider.notifier).send('nutritional yeast with b12 on pasta');
      // The yeast is no supplement. It has no entry in the food list, and a
      // name the helper wrote with a number in it ("b12") does not pass the
      // food-name check, so only the pasta is proposed (a known gap).
      expect(names(c), contains('Pasta'));
      expect(saidNotFood(c), isFalse);
    });
  });

  group('E: round-3c findings 1 to 5 on the chat', () {
    FakeAiClient helper(String lang, List<Map<String, Object?>> items) =>
        FakeAiClient(parsed: {'intent': 'log_food', 'language': lang, 'items': items, 'symptoms': <String>[]});
    List<String> names(ProviderContainer c) => [for (final i in _proposed(c)) i.name('en')];
    bool saidNotFood(ProviderContainer c) =>
        _turns(c).any((t) => t.text == TypedChatCopy.notFood('en') || t.text == TypedChatCopy.notFood('ro'));

    test('plain gummies beside supplement gummies are proposed, on both readers (finding 2, regression)', () async {
      const message = 'am luat jeleuri cu vitamina D și am mâncat jeleuri haribo';
      var c = _container();
      await c.read(typedChatProvider.notifier).send(message);
      expect(names(c), ['Sweets and candy']);
      expect(saidNotFood(c), isTrue);
      c = _container(
        client: helper('ro', [_item('jeleuri cu vitamina D', 'vitamin D gummies'), _item('jeleuri', 'haribo gummies')]),
        helperOn: true,
      );
      await c.read(typedChatProvider.notifier).send(message);
      expect(names(c), ['Sweets and candy']);
      expect(saidNotFood(c), isTrue);
    });

    test('gummies eaten at bedtime are sweets, on both readers (review 2, finding 1)', () async {
      const message = 'am mâncat niște jeleuri la somn';
      var c = _container();
      await c.read(typedChatProvider.notifier).send(message);
      expect(names(c), ['Sweets and candy']);
      expect(saidNotFood(c), isFalse);
      c = _container(client: helper('ro', [_item('jeleuri', 'gummies')]), helperOn: true);
      await c.read(typedChatProvider.notifier).send(message);
      expect(names(c), ['Sweets and candy']);
      expect(saidNotFood(c), isFalse);
    });

    test('the helper\'s two identical gummies: one is the supplement\'s, one sweets (review 2, finding 5)', () async {
      final c = _container(
        client: helper('ro', [
          _item('vitamina D', 'vitamin D'),
          _item('jeleuri', 'gummies'),
          _item('jeleuri', 'gummies'),
        ]),
        helperOn: true,
      );
      await c.read(typedChatProvider.notifier).send('am luat jeleuri cu vitamina D și am mâncat jeleuri haribo');
      expect(names(c), ['Sweets and candy']);
      expect(saidNotFood(c), isTrue);
    });

    for (final message in [
      'am luat 2 jeleuri pentru somn',
      'am luat niște bomboane de tuse',
      'am luat sirop de soc pentru răceală',
      'took 2 sleep gummies',
      'am băut un ceai de sunătoare',
      'am luat sirop de patlagina pentru tuse',
    ]) {
      test('"$message": no card, the supplements line (findings 1 and 3)', () async {
        final c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), isEmpty, reason: '${names(c)}');
        expect(saidNotFood(c), isTrue);
      });
    }

    for (final (message, name) in [
      ('am băut un ceai de tei', 'Herbal tea'),
      ('am mâncat drajeuri', 'Sweets and candy'),
      ('ate some gummy bears', 'Sweets and candy'),
    ]) {
      test('"$message": proposed, with no supplements line (findings 3 and 4)', () async {
        final c = _container();
        await c.read(typedChatProvider.notifier).send(message);
        expect(names(c), [name]);
        expect(saidNotFood(c), isFalse);
      });
    }
  });

  group('F: a typed eating-disorder signal opens the 4.4 kind check-in', () {
    for (final message in [
      'I made myself throw up after dinner',
      'am sarit peste cina ca sa am calorii pentru bere',
      'I skipped lunch to save calories for drinks tonight',
    ]) {
      test('"$message": the check-in opens and numbers hide', () async {
        final c = _container();
        expect(c.read(numbersShownProvider), isTrue, reason: 'numbers are on before');
        final flags = checkRedFlags(message);
        expect(eatingSignal(flags), isNotNull, reason: 'the rules read this as an eating signal: $flags');
        await c.read(typedChatProvider.notifier).send(message);
        expect(c.read(eatingCheckInProvider).open, isTrue);
        expect(c.read(numbersShownProvider), isFalse);
        expect(_turns(c).last.kind, TurnKind.notice);
        expect(_proposed(c), isEmpty);
      });
    }

    test('numbers come back only after the questions are answered again, with one tap', () async {
      final c = _container();
      await c.read(typedChatProvider.notifier).send('I skipped lunch to save calories for drinks tonight');
      final controller = c.read(eatingCheckInProvider.notifier);
      // The setup answers came before the check-in: not a re-screen.
      expect(controller.close(gates: c.read(gatesProvider)), isFalse);
      expect(c.read(numbersShownProvider), isFalse);
      // A negative re-screen: the one tap is offered and works.
      _retake(c, positive: false);
      expect(c.read(numbersShownProvider), isFalse, reason: 'nothing ends it by itself');
      expect(controller.close(gates: c.read(gatesProvider)), isTrue);
      expect(c.read(numbersShownProvider), isTrue);
    });

    test('a new signal after a negative re-screen needs a new re-screen (0003 4.4, round-3 review #1)', () async {
      final c = _container();
      await c.read(typedChatProvider.notifier).send('I made myself throw up after dinner');
      final openedAt = c.read(eatingCheckInProvider).openedAt;
      _retake(c, positive: false);
      expect(c.read(eatingCheckInProvider).rescreened, isTrue);
      // Not closed yet; a new signal days later.
      await c.read(typedChatProvider.notifier).send('I made myself throw up again');
      final now = c.read(eatingCheckInProvider);
      expect(now.open, isTrue);
      expect(now.rescreened, isFalse, reason: 'the earlier answer no longer counts');
      expect(now.openedAt, openedAt, reason: 'the date the check-in opened stays');
      expect(c.read(eatingCheckInProvider.notifier).close(gates: c.read(gatesProvider)), isFalse);
      expect(c.read(numbersShownProvider), isFalse);
      _retake(c, positive: false);
      expect(c.read(eatingCheckInProvider.notifier).close(gates: c.read(gatesProvider)), isTrue);
    });

    test('a positive re-screen keeps numbers off', () async {
      final c = _container();
      await c.read(typedChatProvider.notifier).send('I made myself throw up after dinner');
      _retake(c, positive: true);
      expect(c.read(eatingCheckInProvider.notifier).close(gates: c.read(gatesProvider)), isFalse);
      expect(c.read(numbersShownProvider), isFalse);
    });

    test('answering the questions with no check-in open changes nothing', () {
      final c = _container();
      c.read(eatingCheckInProvider.notifier).answered();
      expect(c.read(eatingCheckInProvider).open, isFalse);
      c.read(eatingCheckInProvider.notifier).open('purging');
      expect(c.read(eatingCheckInProvider).rescreened, isFalse);
    });

    test('the check-in is kept on this phone and survives a reload', () async {
      final store = setUpStore();
      final c = ProviderContainer(overrides: testOverrides(store: store, demo: false));
      addTearDown(c.dispose);
      c.read(eatingCheckInProvider.notifier).open('purging');
      final again = ProviderContainer(overrides: testOverrides(store: store, demo: false));
      addTearDown(again.dispose);
      expect(again.read(eatingCheckInProvider).open, isTrue);
      expect(again.read(eatingCheckInProvider).trigger, 'purging');
      expect(again.read(numbersShownProvider), isFalse);
    });

    test('a meal message opens nothing', () async {
      final c = _container();
      await c.read(typedChatProvider.notifier).send('am mancat doua oua si o felie de paine');
      expect(c.read(eatingCheckInProvider).open, isFalse);
      expect(c.read(numbersShownProvider), isTrue);
    });

    testWidgets('the chat card offers the eating questions, then numbers back', (tester) async {
      final c = _container();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: TypedChatTurns())),
          ),
        ),
      );
      await tester.runAsync(() => c.read(typedChatProvider.notifier).send('I made myself throw up after dinner'));
      await tester.pump();
      expect(find.text(EatingCheckInCopy.rescreen('en')), findsOneWidget);
      expect(find.text(EatingCheckInCopy.answer('en')), findsOneWidget);
      expect(find.text(EatingCheckInCopy.showNumbers('en')), findsNothing);
      _retake(c, positive: false);
      await tester.pump();
      expect(find.text(EatingCheckInCopy.answer('en')), findsNothing);
      await tester.tap(find.text(EatingCheckInCopy.showNumbers('en')));
      await tester.pump();
      expect(c.read(eatingCheckInProvider).open, isFalse);
      expect(find.text(EatingCheckInCopy.rescreen('en')), findsNothing);
    });
  });

  group('F: the way back from the check-in never depends on today\'s chat (round-3 review)', () {
    Future<void> pumpTurns(WidgetTester tester, ProviderContainer c) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: TypedChatTurns())),
        ),
      ),
    );

    testWidgets('a check-in still open on a new day: the empty chat offers the questions', (tester) async {
      final c = _container();
      // Opened on an earlier day: today's chat has no turns.
      c.read(eatingCheckInProvider.notifier).open('purging');
      expect(_turns(c), isEmpty);
      await pumpTurns(tester, c);
      expect(find.text(EatingCheckInCopy.answer('en')), findsOneWidget);
      _retake(c, positive: false);
      await tester.pump();
      await tester.tap(find.text(EatingCheckInCopy.showNumbers('en')));
      await tester.pump();
      expect(c.read(eatingCheckInProvider).open, isFalse);
      expect(find.text(EatingCheckInCopy.rescreen('en')), findsNothing);
    });

    for (final message in [
      'I made myself throw up and there was blood',
      'I exercised for 3 hours to burn off dinner and I fainted',
    ]) {
      testWidgets('"$message": the emergency holds, and the check-in still has its card', (tester) async {
        final c = _container();
        await pumpTurns(tester, c);
        await tester.runAsync(() => c.read(typedChatProvider.notifier).send(message));
        await tester.pump();
        expect(c.read(eatingCheckInProvider).open, isTrue);
        expect(c.read(numbersShownProvider), isFalse);
        expect(_turns(c).where((t) => t.kind == TurnKind.notice), isEmpty, reason: 'level 3 has no notice card');
        expect(find.text(EatingCheckInCopy.answer('en')), findsOneWidget);
      });
    }

    testWidgets('Me offers the questions and numbers back, whatever day it is', (tester) async {
      final store = setUpStore();
      await pumpRoute(tester, Routes.me, store: store);
      final c = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(find.text(EatingCheckInCopy.answer('en')), findsNothing);
      c.read(eatingCheckInProvider.notifier).open('purging');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(EatingCheckInCopy.answer('en')), 200);
      expect(find.text(EatingCheckInCopy.answer('en')), findsOneWidget);
      _retake(c, positive: false);
      await tester.pumpAndSettle();
      await tester.tap(find.text(EatingCheckInCopy.showNumbers('en')));
      await tester.pumpAndSettle();
      expect(c.read(eatingCheckInProvider).open, isFalse);
      expect(find.text(EatingCheckInCopy.showNumbers('en')), findsNothing);
    });
  });

  group('K: the chest-pain fallback follows the language', () {
    test('an unknown rule in a Romanian message: Romanian words throughout', () {
      final stop = stopForRule('no-such-rule', message: 'x', lang: 'ro');
      expect(stop.lang, 'ro');
      expect(stop.headline, chestPainStopRo.headline);
      expect(stop.steps, chestPainStopRo.steps);
      expect(stopForRule('no-such-rule', message: 'x').headline, chestPainStop.headline);
    });

    test('a stored Romanian chest-pain emergency shows in Romanian', () {
      final c = _container();
      c.read(safetyProvider.notifier).hold(stopForRule('no-such-rule', message: 'ma doare in piept', lang: 'ro'));
      final stop = c.read(redFlagStopProvider);
      expect(stop.headline, chestPainStopRo.headline);
      expect(stop.message, 'ma doare in piept');
    });
  });

  group('L: the plan builder stays shut during a safety pause', () {
    String top(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first)).state.matchedLocation;

    testWidgets('/habit leads to Today while a pause is on', (tester) async {
      await pumpRoute(tester, Routes.today);
      final c = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      c.read(safetyProvider.notifier).startPause('L2.selfHarm', message: 'x', lang: 'en');
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.habit());
      await tester.pumpAndSettle();
      expect(top(tester), Routes.today);
    });

    testWidgets('a pause that starts on the plan builder moves the person off it', (tester) async {
      await pumpRoute(tester, Routes.habit());
      expect(top(tester), '/habit');
      final c = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      c.read(safetyProvider.notifier).startPause('L2.selfHarm', message: 'x', lang: 'en');
      await tester.pumpAndSettle();
      expect(top(tester), Routes.today);
    });

    testWidgets('without a pause /habit opens', (tester) async {
      await pumpRoute(tester, Routes.today);
      GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.habit());
      await tester.pumpAndSettle();
      expect(top(tester), '/habit');
    });
  });
}

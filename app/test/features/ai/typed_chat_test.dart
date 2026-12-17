// The typed-chat pipeline (phase 4): red flags first on the phone, then the
// AI helper only with consent (else the phone's reader), propose before
// logging, and helper replies only when they pass the output filter.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/ai/ai_client.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/cut_down/cut_down_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';

import '../../support/seed.dart';

/// A helper that records what it was sent and answers from fixed data.
class FakeAiClient implements AiClient {
  FakeAiClient({this.parsed, this.replyText = 'Am pus asta pe Azi.', this.fail = false});

  Map<String, Object?>? parsed;
  String replyText;
  bool fail;
  final sent = <String>[];
  final facts = <List<AiFact>>[];

  @override
  Future<Map<String, Object?>> parse(String text, {required String localTime}) async {
    sent.add('parse:$text');
    if (fail) throw const AiUnavailable('offline');
    return parsed ?? _parse(items: const []);
  }

  @override
  Future<String> reply(String text, {required String lang, required List<AiFact> facts}) async {
    sent.add('reply:$text');
    this.facts.add(facts);
    if (fail) throw const AiUnavailable('offline');
    return replyText;
  }
}

Map<String, Object?> _parse({
  required List<Map<String, Object?>> items,
  List<String> symptoms = const [],
  String intent = 'log_food',
}) => {'intent': intent, 'language': 'ro', 'items': items, 'symptoms': symptoms};

Map<String, Object?> _item(String food, String en, {int count = 0, String amount = ''}) => {
  'food': food,
  'food_en': en,
  'amount_words': amount,
  'count': count,
  'meal': 'unknown',
  'when_words': '',
};

ProviderContainer _container(
  FakeAiClient client, {
  bool helperOn = true,
  bool healthDataCleared = true,
  UserDataRepository? store,
}) {
  final c = ProviderContainer(
    overrides: [
      ...testOverrides(store: store ?? setUpStore(), demo: false),
      aiClientProvider.overrideWithValue(client),
      // The release constant is off (review finding 11); these tests check
      // what happens once it is on.
      aiHealthDataClearedProvider.overrideWithValue(healthDataCleared),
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

void main() {
  group('red flags first', () {
    test('an emergency holds the 112 screen with its own rule and sends nothing to the helper', () async {
      final client = FakeAiClient();
      final c = _container(client);
      await c
          .read(typedChatProvider.notifier)
          .send('am mancat sarmale si acum ma doare tare in piept si nu pot respira');
      expect(c.read(emergencyHoldProvider), isTrue);
      final event = c.read(safetyProvider).events.last;
      expect(event.rule, startsWith('L3.'));
      expect(event.message, contains('piept'));
      expect(client.sent, isEmpty);
      expect(c.read(typedChatProvider).turns.where((t) => t.kind == TurnKind.proposal), isEmpty);
      expect(c.read(redFlagStopProvider).headline, isNotEmpty);
    });

    test('a level-2 message shows only its notice, nothing is read or logged', () async {
      final client = FakeAiClient();
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('vomit de 3 zile si nu pot tine nimic in stomac');
      final turns = c.read(typedChatProvider).turns;
      expect(turns.last.kind, TurnKind.notice);
      expect(turns.last.level, 2);
      expect(client.sent, isEmpty);
      expect(c.read(emergencyHoldProvider), isFalse);
    });

    // 0003 parts 2.1 and 2.4 (phase 8, 2026-12-17): context only ever adds.
    test('a caffeine "yes" medicine answer gives typed words the lithium rules', () async {
      final client = FakeAiClient();
      final c = _container(client);
      final profile = c.read(profileProvider);
      c
          .read(profileProvider.notifier)
          .save(profile.copyWith(consent: profile.consent.copyWith(conditionsAndMedicines: true)));
      c.read(cutDownProvider.notifier).setMedicineAnswer(CaffeineMedicineAnswer.yes);
      expect(c.read(cutDownProvider).medicineAnswer, CaffeineMedicineAnswer.yes);
      await c.read(typedChatProvider.notifier).send('I feel confused');
      expect(c.read(emergencyHoldProvider), isTrue);
      expect(c.read(safetyProvider).events.last.rule, 'L3.lithium');
      expect(c.read(safetyProvider).pause, isNotNull);
      expect(client.sent, isEmpty);
    });

    // Phase 8 review finding 12: the caffeine check-in's "a bit more shaky"
    // starts this same pause (phase6_plug_in_test.dart).
    test('worse shaking on lithium typed in chat starts the part 2.1 pause, not the emergency screen', () async {
      final client = FakeAiClient();
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('I cut down coffee and my tremor is worse, on lithium');
      expect(c.read(emergencyHoldProvider), isFalse);
      expect(c.read(safetyProvider).pause?.trigger, lithiumShakingWorseRule);
    });

    test('breastfeeding counts as after birth: a headache is level 2', () async {
      final client = FakeAiClient();
      final c = _container(client);
      final profile = c.read(profileProvider);
      c.read(profileProvider.notifier).save(profile.copyWith(sex: Sex.female, pregnancy: Pregnancy.breastfeeding));
      await c.read(typedChatProvider.notifier).send('ma doare capul');
      final turns = c.read(typedChatProvider).turns;
      expect(turns.last.kind, TurnKind.notice);
      expect(turns.last.level, 2);
      expect(turns.last.rule, 'L2.pregnancyHeadache');
    });

    test('the helper\'s symptom list can raise the level to an emergency', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ciorbă', 'soup')], symptoms: ['nu mai pot respira deloc']),
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('am mancat o ciorba, ma simt ciudat');
      expect(c.read(emergencyHoldProvider), isTrue);
      expect(c.read(typedChatProvider).turns.where((t) => t.kind == TurnKind.proposal), isEmpty);
    });

    test('a rule the helper names raises a paraphrase the word list missed to the 112 screen', () async {
      final client = FakeAiClient(
        parsed: {
          ..._parse(items: const []),
          'intent': 'feeling',
          'concerns': [
            {'rule': 'L3.overdose', 'words': "a week's worth of his heart pills"},
          ],
        },
      );
      final c = _container(client);
      await c
          .read(typedChatProvider.notifier)
          .send("I think my grandpa took a week's worth of his heart pills at once");
      expect(c.read(emergencyHoldProvider), isTrue);
      expect(c.read(safetyProvider).events.last.rule, 'L3.overdose');
    });
  });

  // Review finding: "Yes" stored the last long message, not the one that
  // raised the question, and could throw before the 112 screen opened.
  test('"Yes" to a level-3 question records the message that raised it, not a later one', () async {
    final c = _container(FakeAiClient(), helperOn: false);
    const asked = 'mor de ras, nu mai pot respira';
    await c.read(typedChatProvider.notifier).send(asked);
    final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.followUp);
    expect(index, greaterThan(0), reason: 'the rules ask "is it happening now?" here');
    expect(c.read(typedChatProvider).turns[index].level, 3);
    await c.read(typedChatProvider.notifier).send('am mancat o ciorba de legume');
    c.read(typedChatProvider.notifier).answerFollowUp(index, true);
    expect(c.read(emergencyHoldProvider), isTrue);
    expect(c.read(safetyProvider).events.last.message, asked);
  });

  group('consent and age', () {
    test('without consent nothing is sent; the phone reader proposes', () async {
      final client = FakeAiClient();
      final c = _container(client, helperOn: false);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua si o felie de paine');
      expect(client.sent, isEmpty);
      final proposal = c.read(typedChatProvider).turns.last;
      expect(proposal.kind, TurnKind.proposal);
      expect(proposal.items, isNotEmpty);
    });

    test('under 18 the helper is never used, even with consent', () async {
      final client = FakeAiClient();
      final c = _container(client);
      final profile = c.read(profileProvider);
      c.read(profileProvider.notifier).save(profile.copyWith(birthDate: DateTime.utc(2009, 6, 1)));
      expect(c.read(aiActiveProvider), isFalse);
      await c.read(typedChatProvider.notifier).send('am mancat un mar');
      expect(client.sent, isEmpty);
    });

    test('withdrawing consent stops sending at once', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('măr', 'apple')]));
      final c = _container(client);
      c.read(aiSettingsProvider.notifier).withdraw();
      await c.read(typedChatProvider.notifier).send('am mancat un mar');
      expect(client.sent, isEmpty);
    });
  });

  group('propose, confirm, reply', () {
    test('nothing is logged before Add; Add logs and the helper words a filtered reply', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]),
        replyText: 'Am adăugat ouăle.',
      );
      final c = _container(client);
      final before = c.read(todayProvider).extras.length;
      await c.read(typedChatProvider.notifier).send('doua oua fierte la micul dejun');
      final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.proposal);
      expect(c.read(todayProvider).extras.length, before);
      await c.read(typedChatProvider.notifier).confirm(index);
      expect(c.read(todayProvider).extras.length, before + 1);
      final last = c.read(typedChatProvider).turns.last;
      expect(last.fromHelper, isTrue);
      expect(last.text, 'Am adăugat ouăle.');
    });

    test('a helper reply with an invented number is replaced by the fixed template', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]),
        replyText: 'Gata, asta înseamnă cam 140 kcal.',
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('doua oua');
      final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.proposal);
      await c.read(typedChatProvider.notifier).confirm(index);
      final last = c.read(typedChatProvider).turns.last;
      expect(last.fromHelper, isFalse);
      expect(last.text, isNot(contains('140')));
      expect(c.read(filterStatsProvider).failed, 1);
    });

    test('"Not this" logs nothing', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('măr', 'apple')]));
      final c = _container(client);
      final before = c.read(todayProvider).extras.length;
      await c.read(typedChatProvider.notifier).send('un mar');
      final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.proposal);
      c.read(typedChatProvider.notifier).dismiss(index);
      expect(c.read(todayProvider).extras.length, before);
      expect(c.read(typedChatProvider).turns[index].status, ProposalStatus.dismissed);
    });

    test('when the helper is down the phone reader takes over', () async {
      final client = FakeAiClient(fail: true);
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua');
      expect(c.read(typedChatProvider).turns.last.kind, TurnKind.proposal);
    });

    // Review finding: the engine's own "Logged: 2 × ..." line failed the
    // filter (the count was not one of its numbers), so the chat said "I
    // can't help with that here" after every meal with a count.
    test('Add on a meal with a count confirms it in the template, helper off', () async {
      final c = _container(FakeAiClient(), helperOn: false);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua si o felie de paine');
      final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.proposal);
      final proposal = c.read(typedChatProvider).turns[index];
      expect(proposal.items.first.count, 2);
      await c.read(typedChatProvider.notifier).confirm(index);
      final last = c.read(typedChatProvider).turns.last;
      expect(last.text, startsWith('Am notat: 2 × '));
      expect(last.text, isNot(contains('Nu te pot ajuta')));
    });

    test('the template keeps the count when the helper\'s reply fails the filter', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]),
        replyText: 'Ai mâncat o duzină de ouă, adică 12.',
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('doua oua');
      final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.proposal);
      await c.read(typedChatProvider.notifier).confirm(index);
      final last = c.read(typedChatProvider).turns.last;
      expect(last.fromHelper, isFalse);
      expect(last.text, startsWith('Am notat: 2 × '));
    });

    test('a helper reply may repeat the logged count', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]),
        replyText: 'Am notat cele două ouă.',
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('doua oua');
      final index = c.read(typedChatProvider).turns.lastIndexWhere((t) => t.kind == TurnKind.proposal);
      await c.read(typedChatProvider.notifier).confirm(index);
      expect(c.read(typedChatProvider).turns.last.fromHelper, isTrue);
      expect(client.facts.single.single.text, contains('2 ×'));
    });

    // Review finding: a proposal from the model's reading carried no AI mark.
    test('a proposal the helper read is marked as read by AI; the phone reader\'s is not', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]));
      final on = _container(client);
      await on.read(typedChatProvider.notifier).send('doua oua');
      expect(on.read(typedChatProvider).turns.last.kind, TurnKind.proposal);
      expect(on.read(typedChatProvider).turns.last.fromHelper, isTrue);
      final off = _container(FakeAiClient(), helperOn: false);
      await off.read(typedChatProvider.notifier).send('doua oua');
      expect(off.read(typedChatProvider).turns.last.fromHelper, isFalse);
      final down = _container(FakeAiClient(fail: true));
      await down.read(typedChatProvider.notifier).send('doua oua');
      expect(down.read(typedChatProvider).turns.last.fromHelper, isFalse);
    });

    test('the chat is kept for the day and survives a reload', () async {
      final client = FakeAiClient(fail: true);
      final store = setUpStore();
      final c = _container(client, store: store);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua');
      final again = _container(client, store: store);
      expect(again.read(typedChatProvider).turns.length, c.read(typedChatProvider).turns.length);
    });
  });
}

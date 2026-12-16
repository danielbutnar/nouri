// The typed-chat pipeline (phase 4): red flags first on the phone, then the
// AI helper only with consent (else the phone's reader), propose before
// logging, and helper replies only when they pass the output filter.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/ai/ai_client.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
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

  @override
  Future<Map<String, Object?>> parse(String text, {required String localTime}) async {
    sent.add('parse:$text');
    if (fail) throw const AiUnavailable('offline');
    return parsed ?? _parse(items: const []);
  }

  @override
  Future<String> reply(
    String text, {
    required String lang,
    required bool hideNumbers,
    required List<AiFact> facts,
  }) async {
    sent.add('reply:$text');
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

ProviderContainer _container(FakeAiClient client, {bool helperOn = true, UserDataRepository? store}) {
  final c = ProviderContainer(
    overrides: [
      ...testOverrides(store: store ?? setUpStore(), demo: false),
      aiClientProvider.overrideWithValue(client),
    ],
  );
  addTearDown(c.dispose);
  if (helperOn) {
    c
        .read(aiSettingsProvider.notifier)
        .connect(endpoint: 'https://nouri-ai.example.workers.dev', familyCode: 'family-code-123456');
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

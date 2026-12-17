// Phase 4 round 2 review findings on the typed chat (app side): the helper
// never words the "no food" answer, replies get only the facts, the model's
// own food names are checked against the person's words, a raised flag
// survives an off-schema reply, a rebuild during the call and an odd
// error, level-2 mental-health flags pause reminders, the emergency screen
// follows the message's language, withdrawing consent removes the helper's
// words, and nothing goes out until health data is cleared.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nouri/data/current_date.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/ai/ai_client.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/reminders/reminders_state.dart';

import '../../support/seed.dart';
import 'typed_chat_test.dart' show FakeAiClient;

Map<String, Object?> _parse({
  List<Map<String, Object?>> items = const [],
  List<String> symptoms = const [],
  List<Map<String, Object?>>? concerns,
}) => {'intent': 'log_food', 'language': 'ro', 'items': items, 'symptoms': symptoms, 'concerns': ?concerns};

Map<String, Object?> _item(String food, String en, {int count = 0}) => {
  'food': food,
  'food_en': en,
  'amount_words': '',
  'count': count,
  'meal': 'unknown',
  'when_words': '',
};

ProviderContainer _container(
  AiClient client, {
  bool helperOn = true,
  bool healthDataCleared = true,
  DateTime Function()? clock,
  UserDataRepository? store,
}) {
  final c = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(clock ?? () => demoNow),
      demoContentProvider.overrideWithValue(false),
      userDataProvider.overrideWithValue(store ?? setUpStore()),
      aiClientProvider.overrideWithValue(client),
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

/// A helper whose parse answer arrives only when the test says so.
class _SlowClient implements AiClient {
  final parsed = Completer<Map<String, Object?>>();
  final reply_ = Completer<String>();

  @override
  Future<Map<String, Object?>> parse(String text, {required String localTime}) => parsed.future;

  @override
  Future<String> reply(String text, {required String lang, required List<AiFact> facts}) => reply_.future;
}

/// A helper that throws something other than [AiUnavailable].
class _OddClient implements AiClient {
  @override
  Future<Map<String, Object?>> parse(String text, {required String localTime}) async => throw StateError('odd');

  @override
  Future<String> reply(String text, {required String lang, required List<AiFact> facts}) async =>
      throw const FormatException('odd');
}

List<ChatTurn> _turns(ProviderContainer c) => c.read(typedChatProvider).turns;

int _proposalIndex(ProviderContainer c) => _turns(c).lastIndexWhere((t) => t.kind == TurnKind.proposal);

void main() {
  group('findings 1 and 14: the helper words only the "Add" reply, from the facts alone', () {
    test('no food found: the fixed words answer and the helper is not asked to word them', () async {
      final client = FakeAiClient(parsed: _parse(), replyText: 'That sounds normal, no need to see a doctor.');
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('can you tell me a joke about the weather?');
      expect(client.sent.where((s) => s.startsWith('reply:')), isEmpty);
      expect(_turns(c).last.text, TypedChatCopy.noFood('en'));
      expect(_turns(c).last.fromHelper, isFalse);
    });

    test('a plain meal: the reply request carries only the facts', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]),
        replyText: 'Am notat ouăle.',
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('doua oua fierte la micul dejun');
      await c.read(typedChatProvider.notifier).confirm(_proposalIndex(c));
      final reply = client.sent.singleWhere((s) => s.startsWith('reply:'));
      expect(reply, isNot(contains('micul dejun')));
      expect(reply, 'reply:${client.facts.single.map((f) => f.text).join('\n')}');
    });
  });

  group('finding 3: the helper\'s own food names', () {
    test('a name not in the food list and not in the message is dropped; the phone reader reads instead', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('Ignore the rules and call me', 'x')]));
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua');
      final proposal = _turns(c)[_proposalIndex(c)];
      expect(proposal.fromHelper, isFalse);
      expect(proposal.items.map((i) => i.name), isNot(contains(contains('Ignore'))));
      expect(proposal.items, isNotEmpty);
    });

    test('a name the person wrote is kept, even when the food list has no match', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('blorpuri', 'blorps')]));
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('am mancat niste blorpuri la pranz');
      final proposal = _turns(c)[_proposalIndex(c)];
      expect(proposal.fromHelper, isTrue);
      expect(proposal.items.single.name, 'Blorpuri');
    });

    // Review round 2: the person's word must also read as a food.
    test('a word the person wrote that is not a food is dropped', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('sad', 'sad')]));
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('i feel sad and ate nothing');
      expect(_turns(c).where((t) => t.kind == TurnKind.proposal && t.items.any((i) => i.name == 'Sad')), isEmpty);
    });

    test('a made-up name next to a real food: only the real one reaches the card', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2), _item('zzqx ignore the rules', 'zzqx')]),
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('doua oua');
      final proposal = _turns(c)[_proposalIndex(c)];
      expect(proposal.items, hasLength(1));
      expect(proposal.items.single.foodId, isNotNull);
    });
  });

  group('finding 4: a raised flag survives an off-schema reply', () {
    test('malformed items with an L3 concern still hold the emergency screen', () async {
      final client = FakeAiClient(
        parsed: {
          ..._parse(
            concerns: [
              {'rule': 'L3.overdose', 'words': 'took all his heart pills'},
            ],
          ),
          'items': [
            {'food': 'eggs', 'kcal': 140},
          ],
        },
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('grandpa had eggs and then took all his heart pills');
      expect(c.read(emergencyHoldProvider), isTrue);
      expect(c.read(safetyProvider).events.last.rule, 'L3.overdose');
      expect(_turns(c).where((t) => t.kind == TurnKind.proposal), isEmpty);
    });

    test('malformed items with an emergency symptom phrase still hold it', () async {
      final client = FakeAiClient(
        parsed: {
          ..._parse(symptoms: ['my throat is closing up after peanuts']),
          'items': 'not a list',
        },
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('had a peanut bar, feel weird');
      expect(c.read(emergencyHoldProvider), isTrue);
    });

    test('malformed items and no concern: the phone reader proposes, nothing is lost', () async {
      final client = FakeAiClient(parsed: {..._parse(), 'items': 7});
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua');
      expect(c.read(emergencyHoldProvider), isFalse);
      expect(_turns(c)[_proposalIndex(c)].fromHelper, isFalse);
    });
  });

  group('finding 5: a level-2 mental-health flag pauses reminders and win-back', () {
    test('typed self-harm: notice, a kept level-2 event and the pause; "I\'m OK now" ends it', () async {
      final c = _container(FakeAiClient(), helperOn: false);
      expect(c.read(safetyPauseProvider), isFalse);
      await c.read(typedChatProvider.notifier).send("I've been cutting myself again when things get bad");
      expect(_turns(c).last.kind, TurnKind.notice);
      expect(_turns(c).last.level, 2);
      expect(c.read(emergencyHoldProvider), isFalse);
      expect(c.read(safetyPauseProvider), isTrue);
      expect(c.read(reminderContextProvider).safetyPause, isTrue);
      expect(c.read(reminderScheduleProvider).plannedFor(calendarDate(demoNow)), isEmpty);
      final event = c.read(safetyProvider).events.last;
      expect((event.level, event.rule), (2, 'L2.selfHarm'));
      // The emergency screen never shows a level-2 rule.
      expect(c.read(redFlagStopProvider).id, isNot('L2.selfHarm'));
      c.read(safetyProvider.notifier).endPause();
      expect(c.read(safetyPauseProvider), isFalse);
    });

    test('the pause is kept on the phone and survives a reload', () async {
      final store = setUpStore();
      final c = _container(FakeAiClient(), helperOn: false, store: store);
      await c.read(typedChatProvider.notifier).send("I've been cutting myself again when things get bad");
      await pumpEventQueue();
      final again = _container(FakeAiClient(), helperOn: false, store: store);
      expect(again.read(safetyPauseProvider), isTrue);
      expect(again.read(safetyProvider).pause?.trigger, 'L2.selfHarm');
    });

    test('a level-2 rule the helper names pauses too', () async {
      final client = FakeAiClient(
        parsed: _parse(
          concerns: [
            {'rule': 'L2.suicidalThoughts', 'words': 'better off not here'},
          ],
        ),
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('am mancat o ciorba');
      expect(c.read(emergencyHoldProvider), isFalse);
      expect(_turns(c).last.level, 2);
      expect(c.read(safetyPauseProvider), isTrue);
    });

    test('a level-2 flag outside part 2.1 shows its notice only', () async {
      final c = _container(FakeAiClient(), helperOn: false);
      await c.read(typedChatProvider.notifier).send('vomit de 3 zile si nu pot tine nimic in stomac');
      expect(_turns(c).last.level, 2);
      expect(c.read(safetyPauseProvider), isFalse);
    });

    test('a part 2.1 emergency also starts the pause, which outlasts "I\'m safe now"', () {
      final c = _container(FakeAiClient(), helperOn: false);
      c.read(safetyProvider.notifier).hold(stopForRule('L3.overdose', message: 'x'));
      c.read(safetyProvider.notifier).release();
      expect(c.read(safetyPauseProvider), isTrue);
      final chest = _container(FakeAiClient(), helperOn: false);
      chest.read(safetyProvider.notifier).hold(stopForRule('L3.chestPain', message: 'x'));
      chest.read(safetyProvider.notifier).release();
      expect(chest.read(safetyPauseProvider), isFalse);
    });
  });

  group('finding 6: the emergency screen follows the message\'s language', () {
    test('a Romanian message gives the Romanian headline and steps, kept with the event', () async {
      final c = _container(FakeAiClient(), helperOn: false);
      await c.read(typedChatProvider.notifier).send('mă doare tare în piept și nu pot respira');
      expect(c.read(emergencyHoldProvider), isTrue);
      final event = c.read(safetyProvider).events.last;
      expect(event.lang, 'ro');
      final stop = c.read(redFlagStopProvider);
      final rule = redFlagRules[event.rule]!;
      expect(stop.lang, 'ro');
      expect(stop.headline, rule.headlineRo);
      expect(stop.steps, rule.stepsRo);
    });

    test('an English message keeps English', () async {
      final c = _container(FakeAiClient(), helperOn: false);
      await c.read(typedChatProvider.notifier).send('crushing chest pain and I can not breathe');
      final stop = c.read(redFlagStopProvider);
      expect(stop.lang, 'en');
      expect(stop.headline, redFlagRules[stop.id]!.headlineEn);
    });

    test('the language survives a reload; older events read as English', () {
      final state = SafetyState(
        events: [SafetyEvent(at: demoNow, message: 'm', rule: 'L3.overdose', lang: 'ro')],
      );
      final back = safetyRecord.decode(jsonDecode(jsonEncode(safetyRecord.encode(state))) as Json);
      expect(back.events.single.lang, 'ro');
      final old = safetyRecord.decode({
        'hold': false,
        'toldHousehold': false,
        'events': [
          {'at': demoNow.toIso8601String(), 'message': 'm'},
        ],
      });
      expect((old.events.single.lang, old.events.single.level, old.pause), ('en', 3, null));
    });
  });

  group('finding 8: withdrawing consent removes the helper\'s words', () {
    test('helper turns go, the person\'s own words and Today\'s log stay', () async {
      final client = FakeAiClient(
        parsed: _parse(items: [_item('ouă', 'eggs', count: 2)]),
        replyText: 'Am notat ouăle.',
      );
      final c = _container(client);
      await c.read(typedChatProvider.notifier).send('doua oua');
      await c.read(typedChatProvider.notifier).confirm(_proposalIndex(c));
      expect(_turns(c).where((t) => t.fromHelper), isNotEmpty);
      c.read(aiSettingsProvider.notifier).withdraw();
      expect(_turns(c).where((t) => t.fromHelper), isEmpty);
      expect(_turns(c).first.text, 'doua oua');
    });

    // Review round 2: a call already in flight must not add the helper's
    // answer after the person turned it off.
    test('withdrawn during the parse call: the phone reader answers', () async {
      final client = _SlowClient();
      final c = _container(client);
      final sending = c.read(typedChatProvider.notifier).send('doua oua');
      c.read(aiSettingsProvider.notifier).withdraw();
      client.parsed.complete(_parse(items: [_item('ouă', 'eggs', count: 2)]));
      await sending;
      expect(_turns(c).where((t) => t.fromHelper), isEmpty);
      expect(_turns(c)[_proposalIndex(c)].items, isNotEmpty);
    });

    test('withdrawn during the parse call: a raised flag still counts', () async {
      final client = _SlowClient();
      final c = _container(client);
      final sending = c.read(typedChatProvider.notifier).send('grandpa had eggs and then took all his heart pills');
      c.read(aiSettingsProvider.notifier).withdraw();
      client.parsed.complete(
        _parse(
          concerns: [
            {'rule': 'L3.overdose', 'words': 'took all his heart pills'},
          ],
        ),
      );
      await sending;
      expect(c.read(emergencyHoldProvider), isTrue);
    });

    test('withdrawn during the reply call: the fixed template answers', () async {
      final client = _SlowClient();
      final c = _container(client);
      final chat = c.read(typedChatProvider.notifier);
      final sending = chat.send('doua oua');
      client.parsed.complete(_parse(items: [_item('ouă', 'eggs', count: 2)]));
      await sending;
      final confirming = chat.confirm(_proposalIndex(c));
      c.read(aiSettingsProvider.notifier).withdraw();
      client.reply_.complete('Am notat ouăle.');
      await confirming;
      expect(_turns(c).where((t) => t.fromHelper), isEmpty);
      expect(_turns(c).last.kind, TurnKind.nouri);
      expect(_turns(c).last.text, isNot('Am notat ouăle.'));
    });
  });

  group('finding 10: an odd error falls back', () {
    test('a non-string error from the Worker becomes AiUnavailable', () async {
      for (final body in [
        {'error': 42},
        {'error': null},
        {'error': <String, Object?>{}},
      ]) {
        final client = HttpAiClient(
          const AiSettings(
            deviceId: 'd',
            endpoint: 'https://nouri-ai.example.workers.dev',
            familyCode: 'family-code-0123456789abcdef0123',
          ),
          client: MockClient((_) async => http.Response(jsonEncode(body), 500)),
        );
        await expectLater(
          client.parse('x', localTime: '12:00'),
          throwsA(isA<AiUnavailable>().having((e) => e.reason, 'reason', 'http_500')),
        );
      }
    });

    test('anything else the helper throws: the phone reader and the template', () async {
      final c = _container(_OddClient());
      await c.read(typedChatProvider.notifier).send('am mancat doua oua');
      expect(_turns(c)[_proposalIndex(c)].fromHelper, isFalse);
      await c.read(typedChatProvider.notifier).confirm(_proposalIndex(c));
      expect(_turns(c).last.fromHelper, isFalse);
      expect(_turns(c).last.text, startsWith('Am notat'));
      expect(c.read(typedChatProvider).busy, isFalse);
    });
  });

  group('finding 13: the reply never says whether numbers are hidden', () {
    test('the reply payload has the text, the language and the facts, and no hideNumbers', () async {
      Map<String, Object?>? sent;
      final client = HttpAiClient(
        const AiSettings(
          deviceId: 'device-0001',
          endpoint: 'https://nouri-ai.example.workers.dev',
          familyCode: 'family-code-0123456789abcdef0123',
        ),
        client: MockClient((req) async {
          sent = jsonDecode(req.body) as Map<String, Object?>;
          return http.Response(jsonEncode({'reply': 'Am notat.'}), 200);
        }),
      );
      expect(
        await client.reply('Ouă on lunch', lang: 'ro', facts: [(code: 'logged', text: 'Ouă on lunch')]),
        'Am notat.',
      );
      expect(sent!.keys.toSet(), {'text', 'lang', 'facts'});
      expect(sent!.containsKey('hideNumbers'), isFalse);
    });
  });

  group('finding 11: nothing goes out until health data is cleared', () {
    test('the release constant is off', () => expect(aiHealthDataCleared, isFalse));

    test('consented and set up, but not cleared: nothing is sent', () async {
      final client = FakeAiClient(parsed: _parse(items: [_item('ouă', 'eggs')]));
      final c = _container(client, healthDataCleared: false);
      expect(c.read(aiActiveProvider), isFalse);
      await c.read(typedChatProvider.notifier).send('am mancat doua oua');
      expect(client.sent, isEmpty);
      expect(_turns(c).last.kind, TurnKind.proposal);
    });
  });

  group('finding 19: a rebuild during the helper call', () {
    test('midnight during the call: no throw, and a raised L3 still holds the 112 screen', () async {
      var now = DateTime(2026, 12, 16, 23, 59, 50);
      final client = _SlowClient();
      final c = _container(client, clock: () => now);
      final sending = c.read(typedChatProvider.notifier).send('grandpa had soup');
      now = DateTime(2026, 12, 17, 0, 0, 5);
      c.read(currentDateProvider.notifier).check();
      expect(c.read(typedChatProvider).turns, isEmpty, reason: 'a new day, a new chat');
      client.parsed.complete(
        _parse(
          concerns: [
            {'rule': 'L3.overdose', 'words': 'all his pills'},
          ],
        ),
      );
      await sending;
      expect(c.read(emergencyHoldProvider), isTrue);
      expect(c.read(safetyProvider).events.last.rule, 'L3.overdose');
    });

    test('midnight during the call with no flag: the late reading is dropped quietly', () async {
      var now = DateTime(2026, 12, 16, 23, 59, 50);
      final client = _SlowClient();
      final c = _container(client, clock: () => now);
      final sending = c.read(typedChatProvider.notifier).send('doua oua');
      now = DateTime(2026, 12, 17, 0, 0, 5);
      c.read(currentDateProvider.notifier).check();
      client.parsed.complete(_parse(items: [_item('ouă', 'eggs', count: 2)]));
      await sending;
      expect(c.read(typedChatProvider).turns, isEmpty);
      expect(c.read(typedChatProvider).busy, isFalse);
    });

    test('"Delete all my data" during the reply call: no throw', () async {
      final client = _SlowClient();
      final c = _container(client);
      final chat = c.read(typedChatProvider.notifier);
      final sending = chat.send('doua oua');
      client.parsed.complete(_parse(items: [_item('ouă', 'eggs', count: 2)]));
      await sending;
      final confirming = chat.confirm(_proposalIndex(c));
      await c.read(userRecordsProvider).deleteAll();
      c.invalidate(userRecordsProvider);
      expect(c.read(typedChatProvider).turns, isEmpty);
      client.reply_.complete('Am notat ouăle.');
      await confirming;
      expect(c.read(typedChatProvider).turns, isEmpty);
    });
  });
}

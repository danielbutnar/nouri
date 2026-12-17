// AI disclosure in the typed chat (Anthropic's terms,
// research/engine-hosting/05-anthropic-terms.md): the start of the chat says
// when an AI reads the messages, and a proposal the helper read is marked.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/features/ai/ai_client.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/ai/typed_chat_view.dart';
import 'package:nouri/features/chat_me/chat_state.dart';

import '../../support/seed.dart';
import 'typed_chat_test.dart' show FakeAiClient;

Future<ProviderContainer> _pump(WidgetTester tester, {required bool helperOn}) async {
  final c = ProviderContainer(
    overrides: [
      ...testOverrides(store: setUpStore(), demo: false),
      aiClientProvider.overrideWithValue(
        FakeAiClient(
          parsed: {
            'intent': 'log_food',
            'language': 'ro',
            'items': [
              {'food': 'ouă', 'food_en': 'eggs', 'amount_words': '', 'count': 2, 'meal': 'unknown', 'when_words': ''},
            ],
            'symptoms': <String>[],
          },
        ),
      ),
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
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: [TypedChatIntro(), TypedChatTurns()])),
        ),
      ),
    ),
  );
  return c;
}

void main() {
  testWidgets('with the helper on, the chat starts by saying an AI reads the messages', (tester) async {
    await _pump(tester, helperOn: true);
    expect(find.text(ChatCopy.helperOnHeader), findsOneWidget);
    expect(ChatCopy.helperOnHeader, contains('AI'));
  });

  testWidgets('with the helper off, the old line stays', (tester) async {
    await _pump(tester, helperOn: false);
    expect(find.text(ChatCopy.helperOffHeader), findsOneWidget);
  });

  testWidgets('a proposal the helper read carries the AI mark; the phone reader\'s does not', (tester) async {
    final on = await _pump(tester, helperOn: true);
    await tester.runAsync(() => on.read(typedChatProvider.notifier).send('doua oua'));
    await tester.pump();
    expect(find.text('Citit de AI · verifică înainte să adaugi'), findsOneWidget);
  });

  testWidgets('no AI mark on a proposal from the phone reader', (tester) async {
    final off = await _pump(tester, helperOn: false);
    await tester.runAsync(() => off.read(typedChatProvider.notifier).send('doua oua'));
    await tester.pump();
    expect(find.textContaining('AI ·'), findsNothing);
    expect(find.text('Adaugă'), findsOneWidget);
  });
}

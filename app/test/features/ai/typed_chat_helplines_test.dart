// Review 2026-12-17 (helplines): a typed level-2 mental-health flag (0003
// part 2.1 row: self-harm, passing thoughts of death, rapid gain on an
// antipsychotic) shows the verified crisis line after 112, as part 2.1
// asks ("crisis line (once verified, 2.2)"). 112 stays first; a level-3
// message never reaches the chat (it is the emergency screen); the line is
// withdrawn before its check day and from its re-check day.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/features/ai/ai_client.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/ai/typed_chat_view.dart';
import 'package:nouri/features/chat_me/safety_state.dart';

import '../../support/seed.dart';
import 'typed_chat_test.dart' show FakeAiClient;

const _selfHarm = "I've been cutting myself again when things get bad";

Future<ProviderContainer> _pump(WidgetTester tester, DateTime now) async {
  final c = ProviderContainer(
    overrides: [
      ...testOverrides(store: setUpStore(), demo: false, now: now),
      aiClientProvider.overrideWithValue(FakeAiClient()),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: TypedChatTurns())),
      ),
    ),
  );
  return c;
}

void main() {
  testWidgets('typed self-harm on a checked day: 112 first, then the crisis line with its hours', (tester) async {
    final c = await _pump(tester, DateTime(2026, 12, 18, 10));
    await tester.runAsync(() => c.read(typedChatProvider.notifier).send(_selfHarm));
    await tester.pump();
    expect(c.read(safetyProvider).events.last.rule, 'L2.selfHarm');
    final call112 = find.text('If it gets worse, call 112');
    final crisis = find.textContaining(telVerdeAntisuicid.number);
    expect(call112, findsOneWidget);
    expect(crisis, findsOneWidget);
    expect(tester.getTopLeft(call112).dy, lessThan(tester.getTopLeft(crisis).dy));
    final words = tester.widget<Text>(crisis).data!;
    expect(words, helplineWords(telVerdeAntisuicid).en);
    expect(words, contains('check hours'));
    expect(words, endsWith('call 112.'));
    expect(find.textContaining(telVerdeStopFumat.number), findsNothing);
  });

  testWidgets('before the check day and from the re-check day, only 112', (tester) async {
    for (final now in [DateTime(2026, 12, 16, 10), DateTime(2027, 12, 17, 10)]) {
      final c = await _pump(tester, now);
      await tester.runAsync(() => c.read(typedChatProvider.notifier).send(_selfHarm));
      await tester.pump();
      expect(find.text('If it gets worse, call 112'), findsOneWidget, reason: '$now');
      expect(find.textContaining('0800'), findsNothing, reason: '$now');
    }
  });

  testWidgets('a level-3 message never shows the crisis line in the chat', (tester) async {
    final c = await _pump(tester, DateTime(2026, 12, 18, 10));
    await tester.runAsync(() => c.read(typedChatProvider.notifier).send('I want to kill myself tonight'));
    await tester.pump();
    expect(c.read(emergencyHoldProvider), isTrue);
    expect(find.textContaining('0800'), findsNothing);
  });

  test('only the part 2.1 mental-health level-2 rules add the crisis line', () {
    final day = DateTime(2026, 12, 18);
    for (final rule in crisisLineRedFlagRules) {
      expect(redFlagRules[rule]?.level, RedFlagLevel.seeDoctorSoon, reason: rule);
      expect(redFlagRules[rule]!.source, startsWith('0003 2.1'), reason: rule);
      expect(helplinesForRedFlag(rule, 2, day), [emergency112, telVerdeAntisuicid], reason: rule);
      expect(helplinesForRedFlag(rule, 3, day), [emergency112], reason: rule);
      expect(helplinesForRedFlag(rule, 1, day), [emergency112], reason: rule);
    }
    for (final rule in ['L2.mania', 'L2.alcohol', 'L2.eatingDisorder', 'L2.lithiumShakingWorse', null]) {
      expect(helplinesForRedFlag(rule, 2, day), [emergency112], reason: '$rule');
    }
  });
}

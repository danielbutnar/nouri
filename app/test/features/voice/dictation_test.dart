// Voice through the keyboard's microphone: a one-time hint on Tell Nouri
// and on the Add sheet's "Say it", and text fields that take dictated text.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/ai/typed_chat_state.dart';
import 'package:nouri/features/chat_me/chat_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/voice/dictation.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<ProviderContainer> _open(WidgetTester tester, String location, {MemoryUserDataRepository? store}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: testOverrides(store: store));
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Tell Nouri opens the chat with the hint and a field that takes dictation', (tester) async {
    await _open(tester, Routes.today);
    await _tap(tester, find.text('Tell Nouri what you ate…'));
    expect(find.text(dictationHintText), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.text);
    expect(field.autocorrect, isTrue);
    expect(field.enableSuggestions, isTrue);
    expect(field.inputFormatters, isEmpty);
    expect(field.obscureText, isFalse);
  });

  testWidgets('Got it hides the hint for good, on the Add sheet too', (tester) async {
    final store = demoStore();
    final c = await _open(tester, Routes.chat, store: store);
    await _tap(tester, find.text('Got it'));
    expect(find.text(dictationHintText), findsNothing);
    expect(c.read(dictationHintSeenProvider), isTrue);
    expect(storedJson(store, 'dictationHint')!['data'], {'seen': true});

    await tester.pumpWidget(const SizedBox());
    final again = await _open(tester, Routes.add(Routes.today), store: store);
    await _tap(tester, find.text('Say it'));
    expect(find.text(dictationHintText), findsNothing);
    expect(again.read(dictationHintSeenProvider), isTrue);
  });

  testWidgets('dictated words are sent like typed ones: red flags first, then a proposal, nothing logged yet', (
    tester,
  ) async {
    final c = await _open(tester, Routes.chat);
    final send = find.bySemanticsLabel('Send');
    await _tap(tester, send);
    expect(c.read(typedChatProvider).turns, isEmpty, reason: 'an empty field sends nothing');
    // Dictation arrives as text input, the same path as typing (phase 4).
    await tester.enterText(find.byType(TextField), 'Am mâncat două ouă și o felie de pâine');
    await tester.pump();
    await _tap(tester, send);
    expect(find.text('Am mâncat două ouă și o felie de pâine'), findsOneWidget);
    final turns = c.read(typedChatProvider).turns;
    expect(turns.first.kind, TurnKind.you);
    expect(turns.last.kind, TurnKind.proposal, reason: 'Nouri proposes what it understood');
    expect(find.text('Adaugă'), findsOneWidget);
    expect(c.read(todayProvider).extras, isEmpty, reason: 'nothing is logged before Add (0011 point 6)');
    expect(find.text(dictationHintText), findsNothing, reason: 'the hint did its job');
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('the keyboard send key sends too', (tester) async {
    final c = await _open(tester, Routes.chat);
    await tester.enterText(find.byType(TextField), 'Un măr');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(c.read(typedChatProvider).turns.first.text, 'Un măr');
  });

  testWidgets('Say it shows the hint and a field the keyboard microphone types into', (tester) async {
    await _open(tester, Routes.add(Routes.today));
    await _tap(tester, find.text('Say it'));
    expect(find.text(dictationHintText), findsOneWidget);
    expect(find.text('SAY WHAT YOU ATE'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Un iaurt și un măr');
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autocorrect, isTrue);
    expect(field.controller!.text, 'Un iaurt și un măr');
  });

  testWidgets('own words on Say it or Type it get no made-up match and add nothing', (tester) async {
    final c = await _open(tester, Routes.add(Routes.today));
    await _tap(tester, find.text('Say it'));
    expect(find.text('Add to today'), findsOneWidget, reason: "the demo's own words keep the demo match");
    await tester.enterText(find.byType(TextField), 'Pizza cu ciuperci');
    await tester.pump();
    expect(find.text('Add to today'), findsNothing);
    expect(find.text('EXAMPLE · HEARD YOU SAY'), findsNothing);
    expect(find.textContaining("Nouri can't read your own words yet"), findsOneWidget);
    await _tap(tester, find.text('Type it'));
    expect(find.text('Add to today'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Pizza');
    await tester.pump();
    expect(find.text('Add to today'), findsNothing);
    expect(c.read(todayProvider).extras, isEmpty);
  });

  // Review finding 22: the demo's dead typed path is gone; typed chat keeps
  // its own record (typed_chat_state.dart).
  test('the chat record no longer keeps typed messages; older records drop them', () {
    final v3 = chatRecord.migrate({
      'date': '2026-12-16',
      'lunch': 'notAMeal',
      'bread': 'oneSlice',
      'sentCoffee': false,
      'sentWater': false,
      'typed': ['Un măr'],
    }, 3);
    expect(v3.containsKey('typed'), isFalse);
    // Version 3 already kept the lunch answer apart from the bread one.
    expect(chatRecord.decode(v3).lunch, LunchAnswer.notAMeal);
    final v1 = chatRecord.migrate({
      'date': '2026-12-16',
      'bread': 'oneSlice',
      'sentCoffee': false,
      'sentWater': false,
    }, 1);
    expect(chatRecord.decode(v1).lunch, LunchAnswer.yes);
    final chat = ChatState(date: DateTime.utc(2026, 12, 16), sentCoffee: true);
    final encoded = chatRecord.encode(chat);
    expect(encoded.containsKey('typed'), isFalse);
    expect(chatRecord.decode(encoded).sentCoffee, isTrue);
  });

  test('the hint promises no language until the Romanian phrase test passes (l5)', () {
    expect(dictationHintText, 'Tap the microphone on your keyboard and say what you ate.');
    expect(dictationHintText.toLowerCase(), isNot(contains('roman')));
    expect(dictationHintText.toLowerCase(), isNot(contains('română')));
  });
}

// Chat runs on tap paths only until 0005 picks a model: Nouri asks two
// short questions and two messages can be sent. Answers log through Today's
// state, so the cards (not the chat) show every number.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_mode.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../ai/release.dart';
import '../today_log/log_demo.dart';
import '../today_log/log_feedback.dart';
import '../today_log/today_log_state.dart';
import '../today_log/water_state.dart';

/// Whether the chat offers a box to type or dictate in. Only the demo build
/// does: typed words are not checked for red flags yet (0003 part 2 needs
/// fixed rules on free Romanian and English text, and 0005's release gate
/// before the box is offered to the family). Until then the family chat
/// keeps its fixed, safe content and the "Call 112" line.
///
/// Phase 4 (docs/safety/red-flags.md): typed words are now checked by fixed
/// rules first. The box reaches the family only while [typedChatReleased]
/// is on, which is set only once the 0005 release gate passes; the Pages
/// deploy runs the gate again before every build.
final chatTypingProvider = Provider<bool>((ref) => ref.watch(demoContentProvider) || typedChatReleased);

/// Answers to "bread with the soup?".
enum BreadAnswer {
  oneSlice('1 slice'),
  twoSlices('2 slices'),
  none('No bread');

  const BreadAnswer(this.label);

  final String label;
}

/// Answers to "Put it on lunch?" (propose, then confirm: 0011 point 6;
/// research/behaviour/02 S5).
enum LunchAnswer { yes, somethingElse, notAMeal }

/// Answers to "cooking for all of you?".
enum CookingFor { everyone, justMe }

/// Today's chat: what was answered and sent. It belongs to one local date,
/// like Today's log, so a new day starts a new chat.
@immutable
class ChatState {
  const ChatState({
    required this.date,
    this.lunch,
    this.bread,
    this.cookingFor,
    this.sentCoffee = false,
    this.sentWater = false,
    this.typed = const [],
  });

  final DateTime date;

  /// Whether the photo goes on lunch. Asked first; nothing is logged before.
  final LunchAnswer? lunch;
  final BreadAnswer? bread;
  final CookingFor? cookingFor;
  final bool sentCoffee;
  final bool sentWater;

  /// Messages the person typed or dictated, in order. Nouri cannot read
  /// them yet (no language model until 0005 picks one), so each gets the
  /// same plain answer and nothing is logged from them.
  final List<String> typed;

  ChatState copyWith({
    LunchAnswer? lunch,
    BreadAnswer? bread,
    CookingFor? cookingFor,
    bool? sentCoffee,
    bool? sentWater,
    List<String>? typed,
  }) => ChatState(
    date: date,
    lunch: lunch ?? this.lunch,
    bread: bread ?? this.bread,
    cookingFor: cookingFor ?? this.cookingFor,
    sentCoffee: sentCoffee ?? this.sentCoffee,
    sentWater: sentWater ?? this.sentWater,
    typed: typed ?? this.typed,
  );
}

/// The family chat's fixed words (no typing box yet).
abstract final class ChatCopy {
  static const typingLater =
      "Typing to Nouri arrives later. Nouri can't yet check written messages for signs that you need help "
      'straight away, so there is no box to type in for now.';
  static const meanwhile =
      'To log food, use Add on Today. If you feel unwell or unsafe, call 112 with '
      'the line at the top. It is always there.';
  static const typingFooter = 'Typing to Nouri arrives later.';

  /// The line at the top of the typed chat, with the AI helper on or off.
  static const helperOnHeader =
      'The AI helper reads your messages here. It is an AI and can be wrong: check what it proposes before you '
      'add it. Calories and portion sizes come from Nouri\'s own rules, never from the AI.';
  static const helperOffHeader =
      'Nouri asks short questions. Every number comes from your meal cards, never from the AI.';
  static const typingNow =
      'Tell me what you ate or drank, in Romanian or English. I\'ll show what I understood before anything is '
      'added. If you feel unwell or unsafe, say so, or call 112 with the line at the top.';
}

/// The demo messages the composer offers, one after the other.
abstract final class ChatDemo {
  static const coffee = 'Coffee with milk at 16:00';
  static const water = 'Two glasses of water';
  static const coffeeItem = LoggedItem(name: 'Cafea cu lapte', picture: 'lapte', time: '16:00');
  static const waterGlasses = 2;

  /// Nouri's answer to a typed message while there is no language model.
  /// Free text cannot be checked for red flags yet either (0003, 0005), so
  /// it names 112.
  static const typedReply =
      "I can't read typed messages yet, so nothing was added. To log food, use Add on Today or tap a "
      'suggestion below. If you feel unwell or unsafe, call 112.';
}

/// Today's chat, version 3: `{"date": "2026-12-16", "lunch": "yes"?,
/// "bread": "oneSlice"?, "cookingFor": "everyone"?, "sentCoffee": false,
/// "sentWater": false, "typed": ["..."]}`. Version 1 had no typed
/// messages; versions 1 and 2 logged the lunch with the bread answer, so a
/// bread answer there means the lunch was put on.
final chatRecord = RecordType<ChatState>(
  key: 'chat',
  version: 3,
  migrate: (data, from) => {
    ...data,
    if (from < 2) 'typed': <Object?>[],
    if (data['bread'] != null) 'lunch': LunchAnswer.yes.name,
  },
  encode: (chat) => {
    'date': isoDate(chat.date),
    if (chat.lunch case final lunch?) 'lunch': lunch.name,
    if (chat.bread case final bread?) 'bread': bread.name,
    if (chat.cookingFor case final cookingFor?) 'cookingFor': cookingFor.name,
    'sentCoffee': chat.sentCoffee,
    'sentWater': chat.sentWater,
    'typed': chat.typed,
  },
  decode: (data) => ChatState(
    date: parseIsoDate(data['date'] as String),
    lunch: switch (data['lunch']) {
      final String name => LunchAnswer.values.byName(name),
      _ => null,
    },
    bread: switch (data['bread']) {
      final String name => BreadAnswer.values.byName(name),
      _ => null,
    },
    cookingFor: switch (data['cookingFor']) {
      final String name => CookingFor.values.byName(name),
      _ => null,
    },
    sentCoffee: data['sentCoffee'] as bool,
    sentWater: data['sentWater'] as bool,
    typed: [for (final text in data['typed'] as List<Object?>) text as String],
  ),
);

final chatProvider = NotifierProvider<ChatController, ChatState>(ChatController.new);

class ChatController extends Notifier<ChatState> with PersistedNotifier<ChatState> {
  @override
  RecordType<ChatState> get record => chatRecord;

  @override
  ChatState build() {
    final date = ref.watch(currentDateProvider);
    final stored = loadStored();
    return stored != null && stored.date == date ? stored : ChatState(date: date);
  }

  /// Answers "Put it on lunch?". Only "Yes" logs the photo's lunch (if it
  /// is not on Today yet), with Nouri's line back.
  void answerLunch(LunchAnswer answer) {
    if (answer == LunchAnswer.yes && ref.read(todayProvider).lunch == null) {
      final bowls = ref.read(repositoryProvider).bowls;
      final meal = LoggedMeal(
        dishId: LogDemo.photoDishId,
        name: LogDemo.guesses.first,
        portion: closestPortion(bowls, LogDemo.photoVolumeMl),
        time: LogDemo.lunchTime,
      );
      final feedback = ref.read(logFeedbackProvider);
      feedback.log(
        log: () => ref.read(todayProvider.notifier).logLunch(meal),
        added: 'Lunch added: ${meal.name}',
        groups: feedback.dishGroups(LogDemo.photoDishId),
        bottom: ToastOffset.page,
      );
    }
    state = state.copyWith(lunch: answer);
  }

  /// Answers the bread question (asked only once the lunch is on Today).
  void answerBread(BreadAnswer answer) => state = state.copyWith(bread: answer);

  void answerCookingFor(CookingFor answer) => state = state.copyWith(cookingFor: answer);

  void sendCoffee() {
    ref
        .read(logFeedbackProvider)
        .log(
          log: () => ref.read(todayProvider.notifier).addItems(const [ChatDemo.coffeeItem]),
          added: 'Added: ${ChatDemo.coffeeItem.name}',
          bottom: ToastOffset.page,
        );
    state = state.copyWith(sentCoffee: true);
  }

  /// Sends words the person typed or dictated. Blank text sends nothing.
  void sendTyped(String text) {
    final message = text.trim();
    if (message.isEmpty) return;
    state = state.copyWith(typed: [...state.typed, message]);
  }

  void sendWater() {
    ref.read(waterLogProvider.notifier).addMl(ChatDemo.waterGlasses * DrinkSize.glass.ml);
    state = state.copyWith(sentWater: true);
  }
}

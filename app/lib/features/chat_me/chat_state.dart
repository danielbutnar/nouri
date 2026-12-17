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
/// is on, which is set only under the release rule (a fresh blind set scored
/// clean on first sight, attested in release.dart); once it is on, the Pages
/// deploy runs the red-flag tests again before every build.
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
  });

  final DateTime date;

  /// Whether the photo goes on lunch. Asked first; nothing is logged before.
  final LunchAnswer? lunch;
  final BreadAnswer? bread;
  final CookingFor? cookingFor;
  final bool sentCoffee;
  final bool sentWater;

  ChatState copyWith({
    LunchAnswer? lunch,
    BreadAnswer? bread,
    CookingFor? cookingFor,
    bool? sentCoffee,
    bool? sentWater,
  }) => ChatState(
    date: date,
    lunch: lunch ?? this.lunch,
    bread: bread ?? this.bread,
    cookingFor: cookingFor ?? this.cookingFor,
    sentCoffee: sentCoffee ?? this.sentCoffee,
    sentWater: sentWater ?? this.sentWater,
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
}

/// Today's chat, version 4: `{"date": "2026-12-16", "lunch": "yes"?,
/// "bread": "oneSlice"?, "cookingFor": "everyone"?, "sentCoffee": false,
/// "sentWater": false}`. Versions 1 and 2 logged the lunch with the bread
/// answer, so a bread answer there means the lunch was put on. Versions 2
/// and 3 kept the demo's typed messages ("typed"), which typed chat
/// (typed_chat_state.dart) replaced; they are dropped.
final chatRecord = RecordType<ChatState>(
  key: 'chat',
  version: 4,
  migrate: (data, from) => {
    for (final e in data.entries)
      if (e.key != 'typed') e.key: e.value,
    if (from < 3 && data['bread'] != null) 'lunch': LunchAnswer.yes.name,
  },
  encode: (chat) => {
    'date': isoDate(chat.date),
    if (chat.lunch case final lunch?) 'lunch': lunch.name,
    if (chat.bread case final bread?) 'bread': bread.name,
    if (chat.cookingFor case final cookingFor?) 'cookingFor': cookingFor.name,
    'sentCoffee': chat.sentCoffee,
    'sentWater': chat.sentWater,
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

  void sendWater() {
    ref.read(waterLogProvider.notifier).addMl(ChatDemo.waterGlasses * DrinkSize.glass.ml);
    state = state.copyWith(sentWater: true);
  }
}

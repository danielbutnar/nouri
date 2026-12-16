// Chat runs on tap paths only until 0005 picks a model: Nouri asks two
// short questions and two messages can be sent. Answers log through Today's
// state, so the cards (not the chat) show every number.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../today_log/log_demo.dart';
import '../today_log/today_log_state.dart';
import '../today_log/water_state.dart';

/// Answers to "bread with the soup?".
enum BreadAnswer {
  oneSlice('1 slice'),
  twoSlices('2 slices'),
  none('No bread');

  const BreadAnswer(this.label);

  final String label;
}

/// Answers to "cooking for all of you?".
enum CookingFor { everyone, justMe }

/// Today's chat: what was answered and sent. It belongs to one local date,
/// like Today's log, so a new day starts a new chat.
@immutable
class ChatState {
  const ChatState({
    required this.date,
    this.bread,
    this.cookingFor,
    this.sentCoffee = false,
    this.sentWater = false,
    this.typed = const [],
  });

  final DateTime date;

  final BreadAnswer? bread;
  final CookingFor? cookingFor;
  final bool sentCoffee;
  final bool sentWater;

  /// Messages the person typed or dictated, in order. Nouri cannot read
  /// them yet (no language model until 0005 picks one), so each gets the
  /// same plain answer and nothing is logged from them.
  final List<String> typed;

  ChatState copyWith({
    BreadAnswer? bread,
    CookingFor? cookingFor,
    bool? sentCoffee,
    bool? sentWater,
    List<String>? typed,
  }) => ChatState(
    date: date,
    bread: bread ?? this.bread,
    cookingFor: cookingFor ?? this.cookingFor,
    sentCoffee: sentCoffee ?? this.sentCoffee,
    sentWater: sentWater ?? this.sentWater,
    typed: typed ?? this.typed,
  );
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

/// Today's chat, version 2: `{"date": "2026-12-16", "bread": "oneSlice"?,
/// "cookingFor": "everyone"?, "sentCoffee": false, "sentWater": false,
/// "typed": ["..."]}`. Version 1 had no typed messages.
final chatRecord = RecordType<ChatState>(
  key: 'chat',
  version: 2,
  migrate: (data, from) => {...data, 'typed': <Object?>[]},
  encode: (chat) => {
    'date': isoDate(chat.date),
    if (chat.bread case final bread?) 'bread': bread.name,
    if (chat.cookingFor case final cookingFor?) 'cookingFor': cookingFor.name,
    'sentCoffee': chat.sentCoffee,
    'sentWater': chat.sentWater,
    'typed': chat.typed,
  },
  decode: (data) => ChatState(
    date: parseIsoDate(data['date'] as String),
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

  /// Answers the bread question. The photo's lunch goes on Today if it is
  /// not there yet.
  void answerBread(BreadAnswer answer) {
    final today = ref.read(todayProvider.notifier);
    if (ref.read(todayProvider).lunch == null) {
      final bowls = ref.read(repositoryProvider).bowls;
      today.logLunch(
        LoggedMeal(
          dishId: LogDemo.photoDishId,
          name: LogDemo.guesses.first,
          portion: closestPortion(bowls, LogDemo.photoVolumeMl),
          time: LogDemo.lunchTime,
        ),
      );
    }
    state = state.copyWith(bread: answer);
  }

  void answerCookingFor(CookingFor answer) => state = state.copyWith(cookingFor: answer);

  void sendCoffee() {
    ref.read(todayProvider.notifier).addItems(const [ChatDemo.coffeeItem]);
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

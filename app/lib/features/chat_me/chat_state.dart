// Chat runs on tap paths only until 0005 picks a model: Nouri asks two
// short questions and two messages can be sent. Answers log through Today's
// state, so the cards (not the chat) show every number.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../today_log/log_demo.dart';
import '../today_log/today_log_state.dart';
import 'package:engine/engine.dart';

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

@immutable
class ChatState {
  const ChatState({this.bread, this.cookingFor, this.sentCoffee = false, this.sentWater = false});

  final BreadAnswer? bread;
  final CookingFor? cookingFor;
  final bool sentCoffee;
  final bool sentWater;

  ChatState copyWith({BreadAnswer? bread, CookingFor? cookingFor, bool? sentCoffee, bool? sentWater}) => ChatState(
    bread: bread ?? this.bread,
    cookingFor: cookingFor ?? this.cookingFor,
    sentCoffee: sentCoffee ?? this.sentCoffee,
    sentWater: sentWater ?? this.sentWater,
  );
}

/// The demo messages the composer offers, one after the other.
abstract final class ChatDemo {
  static const coffee = 'Coffee with milk at 16:00';
  static const water = 'Two glasses of water';
  static const coffeeItem = LoggedItem(name: 'Cafea cu lapte', picture: 'lapte', time: '16:00');
  static const waterGlasses = 2;
}

final chatProvider = NotifierProvider<ChatController, ChatState>(ChatController.new);

class ChatController extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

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

  void sendWater() {
    ref.read(todayProvider.notifier).addWater(ChatDemo.waterGlasses);
    state = state.copyWith(sentWater: true);
  }
}

/// Whether the person told Ana after an emergency (Safe screen).
final toldHouseholdProvider = NotifierProvider<ToldController, bool>(ToldController.new);

class ToldController extends Notifier<bool> {
  @override
  bool build() => false;

  void tell() => state = true;
}

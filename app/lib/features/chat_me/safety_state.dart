// After an emergency (0003): whether the person let the household's other
// adult know. Only a short note is shared, nothing more.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the person told Ana after an emergency (Safe screen).
final toldHouseholdProvider = NotifierProvider<ToldController, bool>(ToldController.new);

class ToldController extends Notifier<bool> {
  @override
  bool build() => false;

  void tell() => state = true;
}

// After an emergency (0003): whether the person let the household's other
// adult know. Only a short note is shared, nothing more.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Whether the person told Ana after an emergency (Safe screen).
final toldHouseholdProvider = NotifierProvider<ToldController, bool>(ToldController.new);

class ToldController extends Notifier<bool> {
  @override
  bool build() => false;

  void tell() => state = true;
}

/// Opens a phone link such as `tel:112`. Tests replace it to see the call.
final dialerProvider = Provider<Future<bool> Function(Uri number)>((ref) => launchUrl);

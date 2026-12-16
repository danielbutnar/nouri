// The emergency hard stop and what follows it (0003): whether the emergency
// screen holds the person, and whether they let the household's other adult
// know. Only a short note is shared, nothing more.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Whether the emergency screen is holding the person. While it is, the
/// router refuses every way out (browser back included) except "I'm safe now".
final emergencyHoldProvider = NotifierProvider<EmergencyHold, bool>(EmergencyHold.new);

class EmergencyHold extends Notifier<bool> {
  @override
  bool build() => false;

  void hold() => state = true;

  /// "I'm safe now": the only way off the emergency screen.
  void release() => state = false;
}

/// Whether the person told Ana after an emergency (Safe screen).
final toldHouseholdProvider = NotifierProvider<ToldController, bool>(ToldController.new);

class ToldController extends Notifier<bool> {
  @override
  bool build() => false;

  void tell() => state = true;
}

/// Opens a phone link such as `tel:112`. Tests replace it to see the call.
final dialerProvider = Provider<Future<bool> Function(Uri number)>((ref) => launchUrl);

// The depression copy ("Nouri does not check how much you eat yet") is
// pinned to what the app runs (audit BPS-2). The 0003 part 4.4 eating
// check-in opens only from typed signals in the typed chat, and the family
// build has no typing (typedChatReleased false; chatTypingProvider). Nothing
// opens it from the log. If a family-build caller is added, or typed chat
// is released, this test fails so the copy is revisited with it.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/ai/release.dart';

/// Every Dart file in lib/, with its path.
Map<String, String> _libSources() => {
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.dart')) f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
};

/// The typed chat: the only place allowed to open the check-in while the
/// copy says no intake check runs.
const _typedChat = 'lib/features/ai/typed_chat_state.dart';

void main() {
  test('the eating check-in opens only from the typed chat, which the family build does not have', () {
    // Every use of the controller, with the method called on it, if any. A
    // use with no method on it (the controller kept in a variable) could
    // open the check-in out of sight of this scan, so outside the typed
    // chat only a direct close() or answered() passes.
    final use = RegExp(r'eatingCheckInProvider\s*\.\s*notifier\s*\)(\s*\.\s*(\w+))?');
    final openers = <String>[];
    final unknown = <String>[];
    for (final e in _libSources().entries) {
      for (final m in use.allMatches(e.value)) {
        final method = m.group(2);
        if (method == 'open') {
          openers.add(e.key);
        } else if (e.key != _typedChat && method != 'close' && method != 'answered') {
          unknown.add('${e.key}: ${m.group(0)}');
        }
      }
      // Building the open state by hand outside its controller also opens it.
      if (!e.key.endsWith('eating_check_in_state.dart') && RegExp(r'EatingCheckIn\(\s*openedAt').hasMatch(e.value)) {
        unknown.add('${e.key}: builds an open EatingCheckIn');
      }
    }
    expect(openers.toSet(), {
      _typedChat,
    }, reason: 'a new caller opens the check-in: revisit the depression copy (BPS-2)');
    expect(unknown, isEmpty, reason: 'the check-in controller is used in a way this scan cannot read: revisit (BPS-2)');
    expect(typedChatReleased, isFalse, reason: 'typed chat is released: revisit the depression copy (BPS-2)');
  });

  test('so the depression copy promises no intake check, in English and Romanian', () {
    final c = depressionApproach.change('depression.no-deficit-low-appetite')!;
    expect(c.summary, isNot(contains('still runs')));
    expect(c.summary, contains('does not check how much you eat yet'));
    expect(c.summaryRo, isNot(contains('rămâne')));
    expect(c.summaryRo, contains('nu verifică încă cât mănânci'));
  });
}

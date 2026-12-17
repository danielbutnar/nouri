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
    final open = RegExp(r'eatingCheckInProvider\s*\.\s*notifier\s*\)\s*\.\s*open\(');
    final callers = [
      for (final e in _libSources().entries)
        if (open.hasMatch(e.value)) e.key,
    ];
    expect(callers, [_typedChat], reason: 'a new caller opens the check-in: revisit the depression copy (BPS-2)');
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

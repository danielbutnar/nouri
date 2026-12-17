// The toast's action and end (audit BPS-13): the end runs exactly once,
// whether the toast times out, is replaced, dismissed or acted on, and the
// action runs only while the toast shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/design.dart';

void main() {
  late ProviderContainer c;
  setUp(() => c = ProviderContainer());
  tearDown(() => c.dispose());

  testWidgets('times out after its duration, then ends once', (tester) async {
    var ends = 0;
    c.read(toastProvider.notifier).show('a', duration: const Duration(seconds: 5), onEnd: () => ends++);
    await tester.pump(NouriDurations.toast);
    expect(c.read(toastProvider), isNotNull, reason: 'its own duration, not the default');
    await tester.pump(const Duration(seconds: 3));
    expect(c.read(toastProvider), isNull);
    expect(ends, 1);
  });

  test('a later toast ends the earlier one', () {
    var ends = 0;
    final toast = c.read(toastProvider.notifier)..show('a', onEnd: () => ends++);
    toast.show('b');
    expect(ends, 1);
    toast.dismiss();
    expect(ends, 1);
  });

  test('the action runs, then the end; a toast the action shows stays', () {
    final calls = <String>[];
    final toast = c.read(toastProvider.notifier);
    toast.show(
      'a',
      action: ToastAction('Undo', () {
        calls.add('action');
        toast.show('back');
      }),
      onEnd: () => calls.add('end'),
    );
    toast.act();
    expect(calls, ['action', 'end']);
    expect(c.read(toastProvider)!.text, 'back');
    toast.act();
    expect(calls, ['action', 'end'], reason: 'no action on the new toast');
  });
}

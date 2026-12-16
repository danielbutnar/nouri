// Me › Account without a backend: every button answers honestly, nothing
// pretends to sign in, no password is asked for or stored, and the person
// can note their interest on this phone.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/account/account_card.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<ProviderContainer> _open(WidgetTester tester, MemoryUserDataRepository store) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: testOverrides(store: store));
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const NouriApp(initialLocation: Routes.me),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('stub repository', () {
    test('is never signed in and every sign-in is unavailable', () async {
      const auth = LocalOnlyAuthRepository();
      expect(auth.available, isFalse);
      expect(auth.status, isA<LocalOnly>());
      expect(await auth.signInWithGoogle('token'), SignInResult.unavailable);
      expect(await auth.signInWithEmail(email: 'a@b.c', password: 'x'), SignInResult.unavailable);
      await auth.signOut();
      expect(auth.status, isA<LocalOnly>());
    });
  });

  testWidgets('Me shows the account as on this phone only', (tester) async {
    await _open(tester, demoStore());
    await tester.ensureVisible(find.text('On this phone only'));
    expect(find.text('Not signed in. Nouri has no server yet, so your data stays on this phone.'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Sign in with email and password'), findsOneWidget);
  });

  for (final (label, method, name) in [
    ('Sign in with Google', SignInMethod.google, 'Google'),
    ('Sign in with email and password', SignInMethod.email, 'email and password'),
  ]) {
    testWidgets('$label opens the honest sheet; keep using closes it and stores nothing', (tester) async {
      final store = demoStore();
      final before = {...store.documents};
      await _open(tester, store);
      await _tap(tester, find.text(label));
      expect(find.byType(SignInLaterSheet), findsOneWidget);
      expect(find.text('Sign-in comes with sync'), findsOneWidget);
      expect(find.textContaining('you can sign in with $name'), findsOneWidget);
      // No field to type an email or a password into.
      expect(find.byType(EditableText), findsNothing);
      await _tap(tester, find.text('Keep using Nouri on this phone'));
      expect(find.byType(SignInLaterSheet), findsNothing);
      expect(store.documents, before);
    });

    testWidgets('$label: "Tell me" notes the interest on this phone', (tester) async {
      final store = demoStore();
      final c = await _open(tester, store);
      await _tap(tester, find.text(label));
      await _tap(tester, find.text('Tell me here when it is ready'));
      expect(find.text('Noted, on this phone only. Sign-in will show in Me when it is ready.'), findsOneWidget);
      expect(c.read(accountInterestProvider).methods.keys, [method]);
      expect(storedJson(store, 'account')!['data'], {
        'methods': {method.name: '2026-12-16'},
      });
      expect(find.textContaining('You asked to hear when sign-in is ready'), findsOneWidget);
      await _tap(tester, find.text(label));
      expect(
        find.text('You asked to hear about this on Wed 16 Dec. It will show in Me when it is ready.'),
        findsOneWidget,
      );
      expect(find.text('Tell me here when it is ready'), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Close'));
      expect(find.byType(SignInLaterSheet), findsNothing);
    });
  }
}

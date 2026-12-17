// The preview build (data/preview_build.dart): its banner, and its records
// kept apart from the family app's on the shared origin.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/preview_build.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/shell/preview_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('the family build keeps its records under nouri., unchanged', () {
    expect(previewBuild, isFalse);
    expect(LocalUserDataRepository.prefix, 'nouri.');
  });

  test("the preview's prefix is not inside the family app's, nor the other way round", () {
    expect(previewKeyPrefix.startsWith(LocalUserDataRepository.prefix), isFalse);
    expect(LocalUserDataRepository.prefix.startsWith(previewKeyPrefix), isFalse);
  });

  test("the family app neither sees, exports nor deletes the preview's records", () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'nouri.profile': '"family"',
      '${previewKeyPrefix}profile': '"preview"',
      '${previewKeyPrefix}today': '"preview"',
    });
    final family = await LocalUserDataRepository.open();
    expect(family.keys, {'profile'});
    expect(family.read('profile'), '"family"');
    await family.deleteAll();
    final after = await LocalUserDataRepository.open();
    expect(after.keys, isEmpty);
    final all = await SharedPreferencesAsync().getKeys();
    expect(all, {'${previewKeyPrefix}profile', '${previewKeyPrefix}today'});
  });

  for (final (romanian, words) in [
    (false, 'Preview: features still being checked'),
    (true, 'Previzualizare: funcții încă în verificare'),
  ]) {
    testWidgets('the banner says what it is (${romanian ? 'RO' : 'EN'}) and takes the status bar', (tester) async {
      late MediaQueryData inner;
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 47);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        PreviewBanner(
          romanian: romanian,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                inner = MediaQuery.of(context);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      expect(find.text(words), findsOneWidget);
      expect(tester.getTopLeft(find.text(words)).dy, greaterThanOrEqualTo(47));
      // The screen below starts under the banner, has no status bar to
      // avoid, and is told the size it really has (screens lay out by it).
      expect(inner.padding.top, 0);
      final below = tester.getRect(find.byType(SizedBox).last);
      expect(below.top, lessThan(47 + 40));
      expect(below.bottom, 844);
      expect(inner.size, below.size);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('screen readers hear the banner over the app, a dialog open included', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      PreviewBanner(
        romanian: false,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const AlertDialog(content: Text('A dialog')),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    final banner = find.bySemanticsLabel('Preview: features still being checked');
    expect(banner, findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('A dialog'), findsOneWidget);
    expect(banner, findsOneWidget);
    handle.dispose();
  });
}

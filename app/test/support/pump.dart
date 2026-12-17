import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nouri/app.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/user_data_repository.dart';

import 'seed.dart';

/// The mockup's phone: 390 x 844 at 1x.
const phone = Size(390, 844);

/// Opens the app on [location] at phone size (or [size]), waits for navigation and for
/// every picture on screen to decode, so goldens are complete.
/// [repository] replaces the demo content (for example with sourced numbers);
/// [store] replaces the demo day ([emergencyStore] for the emergency screen);
/// [size] sets the window (phone by default); [demo] false opens the
/// family build instead of the demo; [now] sets the clock (the demo's
/// 09:00 by default).
Future<void> pumpRoute(
  WidgetTester tester,
  String location, {
  DemoRepository? repository,
  UserDataRepository? store,
  Size size = phone,
  bool demo = true,
  DateTime? now,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(repository: repository, store: store, demo: demo, now: now),
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

/// Decodes all images in the tree (asset decoding needs real async work).
Future<void> precacheImages(WidgetTester tester) async {
  final images = find.byType(Image, skipOffstage: false).evaluate().toList();
  if (images.isEmpty) return;
  await tester.runAsync(() async {
    for (final element in images) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

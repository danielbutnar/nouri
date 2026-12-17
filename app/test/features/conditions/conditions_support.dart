// Shared fixtures for the condition approach tests: a store with a
// reported condition under consent, and an app opened with the
// NOURI_CONDITIONS flag overridden.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/conditions/conditions_flags.dart';
import 'package:nouri/features/onboarding/profile_state.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// Every wave-1 approach switched on, as the wave-1 flag-on test build did.
final allWave1 = {for (final a in wave1Approaches) a.condition};

/// Every wave-2 approach (phase 6b).
final allWave2 = {for (final a in wave2Approaches) a.condition};

/// All 11 approaches switched on, as the flag-on test build does.
final allEleven = {for (final a in allApproaches) a.condition};

/// The test build's flag, exactly as docs/phases/phase-6b-conditions-design.md
/// "App" gives it.
const testBuildFlag =
    'adhd,depression,alcohol,bingeEating,quittingSmoking,anxiety,bipolarDisorder,autism,insomnia,memoryProblems,'
    'chronicPainOrMeCfs';

final today = calendarDate(demoNow);

/// A finished setup that reported [conditions], with the conditions consent
/// [consented].
Profile reporting(Set<Condition> conditions, {bool consented = true}) => demoProfile().copyWith(
  consent: Consent(conditionsAndMedicines: consented),
  conditions: consented ? conditions : const {},
);

/// A stored profile with consent off that still holds [conditions]: only
/// the consent check stands between it and the approaches (ProfileController
/// would strip them, so this is stored directly).
Profile reportedWithoutConsent(Set<Condition> conditions) =>
    demoProfile().copyWith(consent: const Consent(conditionsAndMedicines: false), conditions: conditions);

/// A store with [profile], [approaches] and [settings] saved.
MemoryUserDataRepository storeFor(Profile profile, {ApproachState? approaches, Settings? settings}) {
  final store = MemoryUserDataRepository();
  final records = UserRecords(store, clock: () => demoNow);
  unawaited(records.save(profileRecord, profile));
  if (approaches != null) unawaited(records.save(approachesRecord, approaches));
  if (settings != null) unawaited(records.save(settingsRecord, settings));
  return store;
}

/// Opens the app on [location]. [enabled] overrides the flag; null keeps
/// the build's own value (nothing, in tests and the family build). [now]
/// overrides the clock (default: the demo day).
Future<ProviderContainer> openApp(
  WidgetTester tester,
  String location, {
  required UserDataRepository store,
  Set<Condition>? enabled,
  DateTime? now,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: <Override>[
      ...testOverrides(store: store, demo: false, now: now),
      if (enabled != null) enabledConditionsProvider.overrideWithValue(enabled),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

String location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

Finder anyText(Pattern pattern) => find.textContaining(pattern, skipOffstage: false);

/// Every piece of text on screen and off it.
List<String> allTexts(WidgetTester tester) => [
  for (final element in find.byType(RichText, skipOffstage: false).evaluate())
    (element.widget as RichText).text.toPlainText(),
];

Map<String, Object?>? storedApproaches(MemoryUserDataRepository store) => storedJson(store, approachesRecord.key);

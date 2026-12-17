// Golden screenshots at 390 x 844, one per mockup screen. Each feature agent
// regenerates its own goldens after building a screen:
//   flutter test --update-goldens test/goldens --plain-name "today"
// and compares them side by side with docs/design/v2/A/reference/boards-*.png.
@Tags(['golden'])
library;

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nouri/app.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart';
import '../support/seed.dart';

final screens = <String, String>{
  'today': Routes.today,
  'add': Routes.add(Routes.today),
  'camera': Routes.camera,
  'guess': Routes.guess,
  'portion': Routes.portion,
  'learned': Routes.learned,
  'plan': Routes.plan,
  'plan_length': Routes.planLength,
  'swap': Routes.swap(1, MealSlot.dinner),
  'recipe': Routes.recipe('fasole'),
  'cook': Routes.cook('fasole'),
  'shop': Routes.shop,
  'chat': Routes.chat,
  'emergency': Routes.emergency,
  'safe': Routes.safe,
  'me': Routes.me,
  'household': Routes.household,
  'habit': Routes.habit(),
  'recall': Routes.recall,
};

void main() {
  for (final MapEntry(key: name, value: location) in screens.entries) {
    testWidgets(name, (tester) async {
      await pumpRoute(
        tester,
        location,
        store: switch (location) {
          Routes.emergency => emergencyStore(),
          Routes.safe => safeStore(),
          _ => null,
        },
      );
      await expectLater(find.byType(NouriApp), matchesGoldenFile('$name.png'));
    });
  }
}

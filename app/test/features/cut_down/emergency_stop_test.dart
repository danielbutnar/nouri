// The caffeine goal's own 112 screens (0003 parts 2.1 and 2.4) keep their
// own words after the integration merge 7e87550: the emergency screen shows
// the headache or lithium stop, never the chest-pain words, and in Romanian
// only Romanian (round 3, finding K).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/chat_me/safety_state.dart';

import '../../support/seed.dart';

ProviderContainer _container() {
  final c = ProviderContainer(overrides: testOverrides(store: setUpStore(), demo: false));
  addTearDown(c.dispose);
  return c;
}

RedFlagStop _withLang(RedFlagStop s, String lang) =>
    RedFlagStop(id: s.id, message: s.message, headline: s.headline, steps: s.steps, lang: lang);

void main() {
  for (final (en, ro) in [(headacheRedFlagStop, headacheRedFlagStopRo), (lithiumCaffeineStop, lithiumCaffeineStopRo)]) {
    group(en.id, () {
      test('in English: its own headline and steps, its own id', () {
        final c = _container();
        c.read(safetyProvider.notifier).hold(en);
        final stop = c.read(redFlagStopProvider);
        expect(stop.id, en.id);
        expect(stop.headline, en.headline);
        expect(stop.steps, en.steps);
        expect(stop.headline, isNot(chestPainStop.headline));
      });

      test('in Romanian: the Romanian words, never English', () {
        final c = _container();
        c.read(safetyProvider.notifier).hold(_withLang(en, 'ro'));
        final stop = c.read(redFlagStopProvider);
        expect(stop.id, en.id);
        expect(stop.lang, 'ro');
        expect(stop.headline, ro.headline);
        expect(stop.steps, ro.steps);
      });

      test('appStopIn picks by id and language', () {
        expect(appStopIn(en.id, 'en').headline, en.headline);
        expect(appStopIn(en.id, 'ro').headline, ro.headline);
      });
    });
  }

  test('the lithium stop still starts the part 2.1 pause after the merge', () {
    expect(startsSafetyPause('lithium-caffeine'), isTrue);
    expect(startsSafetyPause('headache'), isFalse);
  });
}

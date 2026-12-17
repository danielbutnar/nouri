// The device store removes one record, and only that one, when the
// conditions consent is withdrawn (0003 part 6; research/behaviour/
// conditions/README.md §8). Checked on the real shared_preferences store the
// web build uses, not only on the in-memory one.

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/seed.dart';
import 'conditions_support.dart';

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({'other': 'kept'}));

  test('remove takes one Nouri key and leaves the rest', () async {
    final store = await LocalUserDataRepository.open();
    await store.write('approaches', '{}');
    await store.write('profile', '{}');
    await store.delete('approaches');
    await store.delete('never-stored');
    final reopened = await LocalUserDataRepository.open();
    expect(reopened.keys, {'profile'});
    expect(await SharedPreferencesAsync().getAll(), {'other': 'kept', 'nouri.profile': '{}'});
  });

  test('withdrawing the consent removes the approaches record from the device store', () async {
    final store = await LocalUserDataRepository.open();
    final records = UserRecords(store, clock: () => demoNow);
    await records.save(profileRecord, reporting({Condition.adhd}));
    await records.save(approachesRecord, ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}));
    final container = ProviderContainer(overrides: testOverrides(store: store, demo: false));
    addTearDown(container.dispose);
    final profile = container.read(profileProvider);
    container.read(profileProvider.notifier).save(profile.copyWith(consent: const Consent()));
    await pumpEventQueue();
    final reopened = await LocalUserDataRepository.open();
    expect(reopened.keys, isNot(contains('approaches')));
    expect(reopened.keys, contains('profile'));
  });
}

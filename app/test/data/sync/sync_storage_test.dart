// Sync keeps its own state beside the person's records, never among them:
// the device store under `nouri-sync.` and `nouri-account.`, outside the
// `nouri.` keys that the export and "Delete all my data on this phone" cover.
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/sync_storage.dart';
import 'package:nouri/data/sync/syncing_repository.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri_sync/nouri_sync.dart' show SyncMeta;
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  test('records, sync metadata and the session share one device store but not their keys', () async {
    final preferences = await LocalUserDataRepository.openDevicePreferences();
    final records = LocalUserDataRepository(preferences);
    final storage = SyncStorage.device(preferences, records);
    await records.write('today', '{"version":2,"data":{}}');
    await storage.syncStore.writeMeta('today', const SyncMeta(baseData: '{}', baseUpdateTime: 't'));
    await storage.writeAccount('session', '{"v":1}');

    expect(records.keys, {'today'});
    expect(storage.meta.keys, ['nouri-sync.today']);
    expect(storage.account.keys, ['nouri-account.session']);
    expect(buildExport(records, DateTime(2026, 12, 16))['records'], {
      'nouri.today': {'version': 2, 'data': <String, Object?>{}},
    });

    // "Delete all my data on this phone" removes the records; sync clears its own prefixes itself.
    await records.deleteAll();
    expect(preferences.keys, {'nouri-sync.today', 'nouri-account.session'});
    await clearStore(storage.meta);
    await storage.writeAccount('session', null);
    expect(preferences.keys, isEmpty);
  });

  test('a prefixed store refuses keys outside its prefix', () async {
    final preferences = await LocalUserDataRepository.openDevicePreferences();
    final store = PrefsKeyValueStore(preferences, 'nouri-sync.');
    expect(() => store.write('nouri.today', 'x'), throwsArgumentError);
    expect(() => store.read('today'), throwsArgumentError);
  });

  test('records delete one key', () async {
    final preferences = await LocalUserDataRepository.openDevicePreferences();
    final records = LocalUserDataRepository(preferences);
    await records.write('a', '1');
    await records.write('b', '2');
    await records.delete('a');
    expect(records.keys, {'b'});
    final memory = MemoryUserDataRepository({'a': '1'});
    await memory.delete('a');
    expect(memory.keys, isEmpty);
  });

  test('the device name is random, made once, and fits the rules (1 to 64 characters)', () async {
    final storage = SyncStorage.memory(MemoryUserDataRepository());
    final name = await storage.deviceName();
    expect(name, matches(RegExp(r'^device-[a-z0-9]{12}$')));
    expect(await storage.deviceName(), name);
    expect(await SyncStorage.memory(MemoryUserDataRepository()).deviceName(), isNot(name));
  });

  test('the syncing repository writes or deletes on the device first, then tells sync the key', () async {
    final inner = MemoryUserDataRepository();
    final told = <String>[];
    final repo = SyncingUserDataRepository(
      inner,
      onWrite: (key) {
        told.add('$key ${inner.read(key) == null ? 'gone' : 'stored'}');
      },
    );
    await repo.write('today', '{}');
    expect(told, ['today stored'], reason: 'stored before sync hears of it');
    expect(repo.read('today'), '{}');
    expect(repo.keys, {'today'});
    // A delete is a change sync carries too (review round 3: a record deleted here stayed on the server for good);
    // sync hears of it once it is gone from the device. "Delete all" goes through the sync controller instead.
    await repo.delete('today');
    expect(told, ['today stored', 'today gone']);
    await repo.write('plan', '{}');
    await repo.deleteAll();
    expect(told, ['today stored', 'today gone', 'plan stored']);
  });
}

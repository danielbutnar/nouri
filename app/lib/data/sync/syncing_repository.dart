// The person's records with sync behind them (phase 5 spec, "Sync"): every
// write goes to the device first, exactly as without sync, and then tells
// sync that the key changed. Sync marks it dirty and pushes it a few seconds
// later (debounced), in the background: a save never waits for the network.
import '../storage/user_data_repository.dart';

class SyncingUserDataRepository implements UserDataRepository {
  SyncingUserDataRepository(this.inner, {required this.onWrite});

  /// The device store.
  final UserDataRepository inner;

  /// Called after each local write or delete with its key (never awaited by the save).
  final void Function(String key) onWrite;

  @override
  String? read(String key) => inner.read(key);

  @override
  Set<String> get keys => inner.keys;

  @override
  Future<void> write(String key, String document) async {
    await inner.write(key, document);
    onWrite(key);
  }

  /// A record removed on the device (withdrawn condition approaches) is a change sync must carry too (review round 3):
  /// the engine pushes a tombstone over the copy it synced, so the server and the other devices drop it as well.
  @override
  Future<void> delete(String key) async {
    await inner.delete(key);
    onWrite(key);
  }

  /// The device copy only; "Delete all my data" while syncing goes through the sync controller, which also deletes
  /// the server copy (data/sync/sync_controller.dart).
  @override
  Future<void> deleteAll() => inner.deleteAll();
}

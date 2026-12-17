// X1 (docs/phases/phase-5-sync.md, "X1 pre-consent write"): nothing is stored for an account before its first
// consent (0003 part 6; 0009 "signing in syncs nothing"). Switching sync off for an account that has no document
// writes nothing: before X1 it created the document (`createdAt` alone). The Firestore half is in
// pre_consent_emulator_test.dart.
import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

void main() {
  test('off for an account with no document stores nothing', () async {
    final account = MemorySyncAccount();
    await account.writeConsent(SyncConsent.off);
    expect(account.stored, isNull);
    expect(await account.readConsent(), SyncConsent.off);
  });

  test('off after on keeps the document, sync off', () async {
    final account = MemorySyncAccount();
    await account.writeConsent(const SyncConsent(everyday: true));
    await account.writeConsent(SyncConsent.off);
    expect(account.stored, isNotNull);
    expect(account.stored!.everyday, isFalse);
  });
}

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

void main() {
  group('FirebaseConfig.parse', () {
    test('unset or unknown mode is off, and off refuses to build any URL', () {
      for (final mode in ['', 'OFF', 'nonsense', 'Live ']) {
        final c = FirebaseConfig.parse(mode: mode);
        expect(c.enabled, isFalse, reason: mode);
      }
      const off = FirebaseConfig.off();
      expect(() => off.identityToolkit('signUp'), throwsStateError);
      expect(() => off.secureToken, throwsStateError);
      expect(() => off.firestoreBase, throwsStateError);
    });

    test('the build default (no dart-define) is off', () {
      expect(FirebaseConfig.fromEnvironment().mode, FirebaseMode.off);
    });

    test('emulator uses demo-nouri, the demo key and the default ports', () {
      final c = FirebaseConfig.parse(mode: 'emulator');
      expect(c.mode, FirebaseMode.emulator);
      expect(c.projectId, 'demo-nouri');
      expect(c.apiKey, 'demo-key');
      expect(
        c.identityToolkit('signUp').toString(),
        'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key',
      );
      expect(c.secureToken.toString(), 'http://127.0.0.1:9099/securetoken.googleapis.com/v1/token?key=demo-key');
      expect(c.firestoreBase, 'http://127.0.0.1:8080/v1/');
      expect(c.documentsRoot, 'projects/demo-nouri/databases/(default)/documents');
      expect(
        c.emulatorAdmin('firestore', 'databases/(default)/documents').toString(),
        'http://127.0.0.1:8080/emulator/v1/projects/demo-nouri/databases/(default)/documents',
      );
    });

    test('emulator host is overridable (a phone reaching the laptop)', () {
      final c = FirebaseConfig.parse(mode: 'emulator', emulatorHost: '192.168.1.20');
      expect(c.identityToolkit('lookup').host, '192.168.1.20');
      expect(c.firestoreBase, 'http://192.168.1.20:8080/v1/');
      const v6 = FirebaseConfig.emulator(host: '::1', authPort: 9199, firestorePort: 8180);
      expect(v6.firestoreBase, 'http://[::1]:8180/v1/');
      expect(v6.secureToken.port, 9199);
    });

    test('live needs project and key, else it stays off', () {
      expect(FirebaseConfig.parse(mode: 'live', projectId: 'p').enabled, isFalse);
      expect(FirebaseConfig.parse(mode: 'live', apiKey: 'k').enabled, isFalse);
      final c = FirebaseConfig.parse(mode: 'live', projectId: 'nouri-x', apiKey: 'AIza1', googleClientId: 'cid');
      expect(c.mode, FirebaseMode.live);
      expect(c.googleClientId, 'cid');
      expect(
        c.identityToolkit('signInWithPassword').toString(),
        'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=AIza1',
      );
      expect(c.secureToken.toString(), 'https://securetoken.googleapis.com/v1/token?key=AIza1');
      expect(c.firestoreBase, 'https://firestore.googleapis.com/v1/');
      expect(() => c.emulatorAdmin('auth', 'accounts'), throwsStateError);
      expect(FirebaseConfig.parse(mode: 'live', projectId: 'p', apiKey: 'k').googleClientId, isNull);
    });
  });
}

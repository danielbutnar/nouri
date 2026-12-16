import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

const _config = FirebaseConfig.emulator();
const _root = 'projects/demo-nouri/databases/(default)/documents';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

http.Response _error(int code, String status, [String message = '']) => _json({
  'error': {'code': code, 'status': status, 'message': message},
}, code);

FirestoreClient _client(MockClientHandler handler, {String? token = 'tok'}) =>
    FirestoreClient(_config, idToken: () async => token, httpClient: MockClient(handler));

Map<String, Object?> _doc(String path, Map<String, Object?> fields, {String time = '2026-12-16T10:00:00.123456789Z'}) =>
    {'name': '$_root/$path', 'fields': encodeFields(fields), 'createTime': time, 'updateTime': time};

void main() {
  group('get', () {
    test('reads a document with its exact updateTime and the bearer token', () async {
      late http.Request seen;
      final fs = _client((r) async {
        seen = r;
        return _json(_doc('users/u1/records/today', {'version': 1, 'data': '{}'}));
      });
      final d = (await fs.get('users/u1/records/today'))!;
      expect(seen.method, 'GET');
      expect(seen.url.toString(), 'http://127.0.0.1:8080/v1/$_root/users/u1/records/today');
      expect(seen.headers['authorization'], 'Bearer tok');
      expect(d.path, 'users/u1/records/today');
      expect(d.id, 'today');
      expect(d.fields, {'version': 1, 'data': '{}'});
      expect(d.updateTime, '2026-12-16T10:00:00.123456789Z');
      expect(d.updated, DateTime.utc(2026, 12, 16, 10, 0, 0, 123, 456));
    });

    test('a missing document is null; no token means no header', () async {
      late http.Request seen;
      final fs = _client((r) async {
        seen = r;
        return _error(404, 'NOT_FOUND', 'no entity');
      }, token: null);
      expect(await fs.get('users/u1'), isNull);
      expect(seen.headers.containsKey('authorization'), isFalse);
    });

    test('path segments are percent-encoded', () async {
      late Uri seen;
      final fs = _client((r) async {
        seen = r.url;
        return _error(404, 'NOT_FOUND');
      });
      await fs.get('users/a b/records/x');
      expect(seen.path, endsWith('/users/a%20b/records/x'));
    });

    test('refuses malformed paths before any request', () {
      final fs = _client((_) async => fail('no request expected'));
      for (final bad in ['', 'users', '/users/u1', 'users/u1/', 'users//records/x', 'users/u1/records']) {
        expect(() => fs.get(bad), throwsArgumentError, reason: bad);
      }
    });

    test('refuses dot segments and reserved ids, which would address another document', () {
      // Uri.parse resolves `..` away: users/u1/records/.. would otherwise be sent as a request for users/u1/.
      final fs = _client((_) async => fail('no request expected'));
      for (final bad in ['users/u1/records/..', 'users/u1/records/.', 'users/../x/y', 'users/u1/records/__name__']) {
        expect(() => fs.get(bad), throwsArgumentError, reason: bad);
        expect(() => fs.commit([FirestoreWrite.delete(bad)]), throwsArgumentError, reason: bad);
      }
      expect(() => fs.listDocuments('users/u1/..'), throwsArgumentError);
      expect(() => fs.runQuery(parent: 'users/..', collection: 'records'), throwsArgumentError);
      // Dots inside an id are fine.
      expect(FirestoreClient.checkPath('users/u1/records/a.b', document: true), 'users/u1/records/a.b');
      expect(FirestoreClient.checkPath('users/u1/records/__x', document: true), 'users/u1/records/__x');
    });
  });

  group('commit', () {
    test('encodes set, merge, transforms, preconditions and deletes', () async {
      late Map body;
      final fs = _client((r) async {
        expect(r.method, 'POST');
        expect(r.url.toString(), 'http://127.0.0.1:8080/v1/$_root:commit');
        body = jsonDecode(r.body) as Map;
        return _json({
          'commitTime': '2026-12-16T10:00:01.5Z',
          'writeResults': [
            {
              'updateTime': '2026-12-16T10:00:01.5Z',
              'transformResults': [
                {'timestampValue': '2026-12-16T10:00:01.5Z'},
              ],
            },
            {'updateTime': '2026-12-16T10:00:01.5Z'},
            <String, Object?>{},
          ],
        });
      });
      final result = await fs.commit([
        const FirestoreWrite.set(
          'users/u1/records/today',
          {'version': 1, 'deleted': false},
          serverTimestamps: ['serverUpdatedAt'],
          precondition: Precondition.exists(false),
        ),
        FirestoreWrite.merge(
          'users/u1',
          {'healthSyncConsent': true, 'a-b': 1},
          alsoDelete: ['householdId'],
          precondition: const Precondition.updateTime('2026-12-16T09:00:00.000001Z'),
        ),
        const FirestoreWrite.delete('users/u1/records/old', precondition: Precondition.exists(true)),
      ]);
      expect(body['writes'], [
        {
          'update': {
            'name': '$_root/users/u1/records/today',
            'fields': {
              'version': {'integerValue': '1'},
              'deleted': {'booleanValue': false},
            },
          },
          'updateTransforms': [
            {'fieldPath': 'serverUpdatedAt', 'setToServerValue': 'REQUEST_TIME'},
          ],
          'currentDocument': {'exists': false},
        },
        {
          'update': {
            'name': '$_root/users/u1',
            'fields': {
              'healthSyncConsent': {'booleanValue': true},
              'a-b': {'integerValue': '1'},
            },
          },
          'updateMask': {
            'fieldPaths': ['healthSyncConsent', '`a-b`', 'householdId'],
          },
          'currentDocument': {'updateTime': '2026-12-16T09:00:00.000001Z'},
        },
        {
          'delete': '$_root/users/u1/records/old',
          'currentDocument': {'exists': true},
        },
      ]);
      expect(result.commitTime, '2026-12-16T10:00:01.5Z');
      expect(result.writeResults, hasLength(3));
      expect(result.writeResults[0].transformResults, [DateTime.utc(2026, 12, 16, 10, 0, 1, 500)]);
      expect(result.writeResults[2].updateTime, isNull);
    });

    test('refuses a collection path as a document', () {
      final fs = _client((_) async => fail('no request expected'));
      expect(() => fs.commit([const FirestoreWrite.delete('users')]), throwsArgumentError);
    });
  });

  group('runQuery', () {
    test('builds the structured query under the parent and returns only documents', () async {
      late http.Request seen;
      final fs = _client((r) async {
        seen = r;
        return _json([
          {
            'document': _doc('users/u1/records/a', {'k': 1}),
            'readTime': 't',
          },
          {
            'document': _doc('users/u1/records/b', {'k': 2}),
            'readTime': 't',
          },
          {'readTime': 't', 'skippedResults': 0},
        ]);
      });
      final since = DateTime.utc(2026, 12, 16, 9);
      final docs = await fs.runQuery(
        parent: 'users/u1',
        collection: 'records',
        where: FieldFilter('serverUpdatedAt', FilterOp.greaterThan, since),
        orderBy: const [OrderBy('serverUpdatedAt')],
        limit: 50,
      );
      expect(seen.url.toString(), 'http://127.0.0.1:8080/v1/$_root/users/u1:runQuery');
      expect(jsonDecode(seen.body), {
        'structuredQuery': {
          'from': [
            {'collectionId': 'records'},
          ],
          'where': {
            'fieldFilter': {
              'field': {'fieldPath': 'serverUpdatedAt'},
              'op': 'GREATER_THAN',
              'value': {'timestampValue': '2026-12-16T09:00:00.000Z'},
            },
          },
          'orderBy': [
            {
              'field': {'fieldPath': 'serverUpdatedAt'},
              'direction': 'ASCENDING',
            },
          ],
          'limit': 50,
        },
      });
      expect(docs.map((d) => d.id), ['a', 'b']);
    });

    test('root-level queries and an empty result', () async {
      late Uri seen;
      final fs = _client((r) async {
        seen = r.url;
        return _json([
          {'readTime': 't'},
        ]);
      });
      expect(await fs.runQuery(collection: 'invites'), isEmpty);
      expect(seen.toString(), 'http://127.0.0.1:8080/v1/$_root:runQuery');
    });

    test('an error inside the streamed array is raised; a missing index is invalid, not conflict', () async {
      final fs = _client(
        (_) async => _json([
          {
            'error': {'code': 400, 'status': 'FAILED_PRECONDITION', 'message': 'The query requires an index.'},
          },
        ], 400),
      );
      await expectLater(fs.runQuery(collection: 'x'), throwsA(_kind(FirestoreErrorKind.invalid)));
    });
  });

  group('listDocuments', () {
    test('follows page tokens', () async {
      final pages = <String?>[];
      final fs = _client((r) async {
        final token = r.url.queryParameters['pageToken'];
        pages.add(token);
        expect(r.url.queryParameters['pageSize'], '2');
        expect(r.url.path, '/v1/$_root/users/u1/records');
        return switch (token) {
          null => _json({
            'documents': [_doc('users/u1/records/a', {}), _doc('users/u1/records/b', {})],
            'nextPageToken': 'p2',
          }),
          'p2' => _json({
            'documents': [_doc('users/u1/records/c', {})],
          }),
          _ => fail('unexpected token $token'),
        };
      });
      final docs = await fs.listDocuments('users/u1/records', pageSize: 2);
      expect(docs.map((d) => d.id), ['a', 'b', 'c']);
      expect(pages, [null, 'p2']);
    });

    test('an empty collection is an empty list', () async {
      final fs = _client((_) async => _json(<String, Object?>{}));
      expect(await fs.listDocuments('users/u1/records'), isEmpty);
      expect(() => fs.listDocuments('users/u1'), throwsArgumentError);
    });
  });

  group('errors', () {
    Future<void> expectKind(http.Response response, FirestoreErrorKind kind) async {
      final fs = _client((_) async => response);
      await expectLater(fs.commit(const [FirestoreWrite.delete('a/b')]), throwsA(_kind(kind)));
    }

    test('statuses map to kinds', () async {
      await expectKind(_error(400, 'FAILED_PRECONDITION'), FirestoreErrorKind.conflict);
      await expectKind(_error(409, 'ALREADY_EXISTS'), FirestoreErrorKind.conflict);
      await expectKind(_error(409, 'ABORTED'), FirestoreErrorKind.conflict);
      await expectKind(_error(403, 'PERMISSION_DENIED'), FirestoreErrorKind.permissionDenied);
      await expectKind(_error(404, 'NOT_FOUND'), FirestoreErrorKind.notFound);
      await expectKind(_error(401, 'UNAUTHENTICATED'), FirestoreErrorKind.unauthenticated);
      await expectKind(_error(503, 'UNAVAILABLE'), FirestoreErrorKind.network);
      await expectKind(_error(400, 'INVALID_ARGUMENT'), FirestoreErrorKind.invalid);
      await expectKind(_error(429, 'RESOURCE_EXHAUSTED'), FirestoreErrorKind.unknown);
    });

    test('bodies without a status fall back to the HTTP code', () async {
      await expectKind(http.Response('', 401), FirestoreErrorKind.unauthenticated);
      await expectKind(http.Response('', 403), FirestoreErrorKind.permissionDenied);
      await expectKind(http.Response('', 404), FirestoreErrorKind.notFound);
      await expectKind(http.Response('', 409), FirestoreErrorKind.conflict);
      await expectKind(http.Response('<html>', 502), FirestoreErrorKind.network);
      await expectKind(http.Response('', 418), FirestoreErrorKind.unknown);
    });

    test('the exception keeps status and message', () async {
      final fs = _client((_) async => _error(403, 'PERMISSION_DENIED', 'Missing or insufficient permissions.'));
      await expectLater(
        fs.get('a/b'),
        throwsA(
          isA<FirestoreException>()
              .having((e) => e.status, 'status', 'PERMISSION_DENIED')
              .having((e) => e.message, 'message', 'Missing or insufficient permissions.'),
        ),
      );
    });

    test('dropped connection and timeout are network', () async {
      final dropped = _client((_) async => throw http.ClientException('reset'));
      await expectLater(dropped.get('a/b'), throwsA(_kind(FirestoreErrorKind.network)));
      final slow = FirestoreClient(
        _config,
        idToken: () async => null,
        timeout: const Duration(milliseconds: 20),
        httpClient: MockClient((_) => Future.delayed(const Duration(seconds: 1), () => _json({}))),
      );
      await expectLater(slow.get('a/b'), throwsA(_kind(FirestoreErrorKind.network)));
    });

    test('an unreachable server is network (real socket)', () async {
      final fs = FirestoreClient(const FirebaseConfig.emulator(firestorePort: 9), idToken: () async => null);
      await expectLater(fs.get('a/b'), throwsA(_kind(FirestoreErrorKind.network)));
      fs.close();
    });

    test('an auth failure while getting the token propagates unchanged', () async {
      final fs = FirestoreClient(
        _config,
        idToken: () async => throw const AuthException(AuthErrorKind.accountGone, 'USER_NOT_FOUND'),
        httpClient: MockClient((_) async => fail('no request expected')),
      );
      await expectLater(fs.get('a/b'), throwsA(isA<AuthException>()));
    });
  });
}

Matcher _kind(FirestoreErrorKind kind) => isA<FirestoreException>().having((e) => e.kind, 'kind', kind);

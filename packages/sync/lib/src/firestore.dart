/// Cloud Firestore over its REST API (v1), which the Firestore emulator also serves. No realtime listeners and no
/// offline cache: Nouri is local-first and pulls changes (phase 5 spec, "Why REST, not the FlutterFire plugins").
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'value.dart';

enum FirestoreErrorKind {
  /// A write precondition did not hold: the document changed since it was read (`updateTime` mismatch), it already
  /// exists (`exists: false`), or a transaction was aborted. The sync engine pulls, merges and retries.
  conflict,

  /// The security rules refused the request.
  permissionDenied,

  /// The document does not exist (e.g. an update with `exists: true` on a missing document).
  notFound,

  /// The id token is missing, malformed or expired.
  unauthenticated,

  /// No connection, a timeout, or the server is unavailable. Retry later.
  network,

  /// The request was malformed or needs something the database lacks (e.g. a composite index for a query).
  invalid,

  /// Anything else; [FirestoreException.status] holds the server's status.
  unknown,
}

class FirestoreException implements Exception {
  final FirestoreErrorKind kind;

  /// The gRPC status name the server gave (e.g. `FAILED_PRECONDITION`), or `HTTP <code>` / `network`.
  final String status;
  final String message;

  const FirestoreException(this.kind, this.status, [this.message = '']);

  @override
  String toString() => 'FirestoreException(${kind.name}: $status${message.isEmpty ? '' : ' $message'})';
}

/// A document as read from the server. [updateTime] is kept as the server's exact string (nanosecond precision):
/// a `DateTime` would round it (to milliseconds on the web), and an `updateTime` precondition must match exactly.
class FirestoreDocument {
  /// Full resource name: `projects/{p}/databases/(default)/documents/{path}`.
  final String name;

  /// Path relative to the documents root, e.g. `users/abc/records/today`.
  final String path;
  final Map<String, Object?> fields;
  final String createTime;
  final String updateTime;

  const FirestoreDocument({
    required this.name,
    required this.path,
    required this.fields,
    required this.createTime,
    required this.updateTime,
  });

  String get id => path.substring(path.lastIndexOf('/') + 1);

  DateTime get updated => DateTime.parse(updateTime).toUtc();

  static FirestoreDocument fromJson(Map json, String documentsRoot) {
    final name = json['name'] as String;
    final prefix = '$documentsRoot/';
    return FirestoreDocument(
      name: name,
      path: name.startsWith(prefix) ? name.substring(prefix.length) : name,
      fields: decodeFields(json['fields'] as Map? ?? const {}),
      createTime: json['createTime'] as String? ?? '',
      updateTime: json['updateTime'] as String? ?? '',
    );
  }

  @override
  String toString() => 'FirestoreDocument($path @ $updateTime)';
}

/// A write precondition (`currentDocument`).
class Precondition {
  final bool? exists;
  final String? updateTime;

  /// The document must (true) or must not (false) exist.
  const Precondition.exists(bool this.exists) : updateTime = null;

  /// The document's last update time must be exactly [updateTime] (as [FirestoreDocument.updateTime] gives it).
  const Precondition.updateTime(String this.updateTime) : exists = null;

  Map<String, Object?> toJson() => exists != null ? {'exists': exists} : {'updateTime': updateTime};
}

/// One write in a [FirestoreClient.commit].
class FirestoreWrite {
  final String path;

  /// Null for a delete.
  final Map<String, Object?>? fields;

  /// Top-level field names to update (merge); null replaces the whole document.
  final List<String>? mask;

  /// Fields set to the server's request time (`REQUEST_TIME` transform), after [fields] are applied.
  final List<String> serverTimestamps;
  final Precondition? precondition;

  const FirestoreWrite._(this.path, this.fields, this.mask, this.serverTimestamps, this.precondition);

  /// Replaces the document at [path] with [fields] (creating it if needed, unless [precondition] says otherwise).
  const FirestoreWrite.set(
    String path,
    Map<String, Object?> fields, {
    List<String> serverTimestamps = const [],
    Precondition? precondition,
  }) : this._(path, fields, null, serverTimestamps, precondition);

  /// Updates only the fields in [fields] (plus [alsoDelete]: names removed from the document), keeping the others.
  FirestoreWrite.merge(
    String path,
    Map<String, Object?> fields, {
    List<String> alsoDelete = const [],
    List<String> serverTimestamps = const [],
    Precondition? precondition,
  }) : this._(path, fields, [...fields.keys, ...alsoDelete], serverTimestamps, precondition);

  const FirestoreWrite.delete(String path, {Precondition? precondition})
    : this._(path, null, null, const [], precondition);

  bool get isDelete => fields == null;

  Map<String, Object?> toJson(String documentsRoot) {
    final name = '$documentsRoot/${FirestoreClient.checkPath(path, document: true)}';
    return {
      if (isDelete) 'delete': name else 'update': {'name': name, 'fields': encodeFields(fields!)},
      if (mask != null)
        'updateMask': {
          'fieldPaths': [for (final f in mask!) quoteFieldName(f)],
        },
      if (serverTimestamps.isNotEmpty)
        'updateTransforms': [
          for (final f in serverTimestamps) {'fieldPath': quoteFieldName(f), 'setToServerValue': 'REQUEST_TIME'},
        ],
      if (precondition != null) 'currentDocument': precondition!.toJson(),
    };
  }
}

/// A field name as a Firestore field path segment: simple names as they are, others in backticks.
String quoteFieldName(String name) {
  if (RegExp(r'^[A-Za-z_][A-Za-z_0-9]*$').hasMatch(name)) return name;
  return '`${name.replaceAll(r'\', r'\\').replaceAll('`', r'\`')}`';
}

class WriteResult {
  /// Null for a delete of a document that did not exist.
  final String? updateTime;

  /// Values produced by the write's transforms, in [FirestoreWrite.serverTimestamps] order.
  final List<Object?> transformResults;

  const WriteResult(this.updateTime, this.transformResults);
}

class CommitResult {
  final String commitTime;
  final List<WriteResult> writeResults;
  const CommitResult(this.commitTime, this.writeResults);
}

enum FilterOp {
  lessThan('LESS_THAN'),
  lessThanOrEqual('LESS_THAN_OR_EQUAL'),
  greaterThan('GREATER_THAN'),
  greaterThanOrEqual('GREATER_THAN_OR_EQUAL'),
  equal('EQUAL'),
  notEqual('NOT_EQUAL');

  final String wire;
  const FilterOp(this.wire);
}

class FieldFilter {
  final String field;
  final FilterOp op;
  final Object? value;
  const FieldFilter(this.field, this.op, this.value);

  Map<String, Object?> toJson() => {
    'fieldFilter': {
      'field': {'fieldPath': quoteFieldName(field)},
      'op': op.wire,
      'value': encodeValue(value),
    },
  };
}

class OrderBy {
  final String field;
  final bool descending;
  const OrderBy(this.field, {this.descending = false});

  Map<String, Object?> toJson() => {
    'field': {'fieldPath': quoteFieldName(field)},
    'direction': descending ? 'DESCENDING' : 'ASCENDING',
  };
}

/// Reads and writes documents as the signed-in person ([idToken] gives their current id token, or null to call
/// unauthenticated).
class FirestoreClient {
  final FirebaseConfig config;
  final http.Client _http;
  final Future<String?> Function() _idToken;
  final Duration timeout;

  FirestoreClient(
    this.config, {
    required this._idToken,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 30),
  }) : _http = httpClient ?? http.Client();

  String get _root => config.documentsRoot;

  /// Validates a relative path: no leading or trailing slash, no empty segment; documents have an even number of
  /// segments, collections an odd number. Segments Firestore reserves (`.`, `..`, `__name__`-style ids) are refused
  /// too: `.` and `..` would be resolved away in the request URL and address a different document.
  static String checkPath(String path, {required bool document}) {
    final segments = path.split('/');
    bool valid(String s) => s.isNotEmpty && s != '.' && s != '..' && !RegExp(r'^__.*__$').hasMatch(s);
    final ok = path.isNotEmpty && segments.every(valid) && segments.length.isEven == document;
    if (!ok) throw ArgumentError.value(path, 'path', document ? 'not a document path' : 'not a collection path');
    return path;
  }

  /// Reads one document; null when it does not exist.
  Future<FirestoreDocument?> get(String path) async {
    checkPath(path, document: true);
    try {
      final body = await _send('GET', _url('$_root/${_encodePath(path)}'));
      return FirestoreDocument.fromJson(body as Map, _root);
    } on FirestoreException catch (e) {
      if (e.kind == FirestoreErrorKind.notFound) return null;
      rethrow;
    }
  }

  /// Applies [writes] atomically: all or none.
  Future<CommitResult> commit(List<FirestoreWrite> writes) async {
    final body = await _send(
      'POST',
      _url('$_root:commit'),
      body: {
        'writes': [for (final w in writes) w.toJson(_root)],
      },
    );
    final map = body as Map;
    final results = map['writeResults'] as List? ?? const [];
    return CommitResult(map['commitTime'] as String? ?? '', [
      for (final r in results)
        WriteResult((r as Map)['updateTime'] as String?, [
          for (final t in (r['transformResults'] as List? ?? const [])) decodeValue(t),
        ]),
    ]);
  }

  /// Queries the collection [collection] directly under [parent] (a document path, or '' for the root).
  Future<List<FirestoreDocument>> runQuery({
    String parent = '',
    required String collection,
    FieldFilter? where,
    List<OrderBy> orderBy = const [],
    int? limit,
  }) async {
    if (parent.isNotEmpty) checkPath(parent, document: true);
    final parentName = parent.isEmpty ? _root : '$_root/${_encodePath(parent)}';
    final body = await _send(
      'POST',
      _url('$parentName:runQuery'),
      query: true,
      body: {
        'structuredQuery': {
          'from': [
            {'collectionId': collection},
          ],
          if (where != null) 'where': where.toJson(),
          if (orderBy.isNotEmpty) 'orderBy': [for (final o in orderBy) o.toJson()],
          'limit': ?limit,
        },
      },
    );
    return [
      for (final r in body as List)
        if (r is Map && r['document'] is Map) FirestoreDocument.fromJson(r['document'] as Map, _root),
    ];
  }

  /// Lists every document of the collection at [collectionPath] (e.g. `users/abc/records`), following pages.
  Future<List<FirestoreDocument>> listDocuments(String collectionPath, {int pageSize = 300}) async {
    checkPath(collectionPath, document: false);
    final docs = <FirestoreDocument>[];
    String? token;
    do {
      final params = {'pageSize': '$pageSize', 'pageToken': ?token};
      final body =
          await _send('GET', _url('$_root/${_encodePath(collectionPath)}').replace(queryParameters: params)) as Map;
      for (final d in (body['documents'] as List? ?? const [])) {
        docs.add(FirestoreDocument.fromJson(d as Map, _root));
      }
      final next = body['nextPageToken'];
      token = next is String && next.isNotEmpty ? next : null;
    } while (token != null);
    return docs;
  }

  Uri _url(String resource) => Uri.parse('${config.firestoreBase}$resource');

  static String _encodePath(String path) => path.split('/').map(Uri.encodeComponent).join('/');

  Future<Object?> _send(String method, Uri url, {Object? body, bool query = false}) async {
    final token = await _idToken();
    final request = http.Request(method, url);
    if (token != null && token.isNotEmpty) request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await _http.send(request).then(http.Response.fromStream).timeout(timeout);
    } on http.ClientException catch (e) {
      throw FirestoreException(FirestoreErrorKind.network, 'network', e.message);
    } on TimeoutException {
      throw const FirestoreException(FirestoreErrorKind.network, 'network', 'timeout');
    }
    Object? decoded;
    try {
      decoded = response.body.isEmpty ? <String, Object?>{} : jsonDecode(response.body);
    } on FormatException {
      decoded = null;
    }
    // runQuery streams an array; an error can arrive as one of its elements.
    if (decoded is List) {
      for (final r in decoded) {
        if (r is Map && r['error'] is Map) throw _error(response.statusCode, r['error'] as Map, query: query);
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded != null) return decoded;
    final error = decoded is Map && decoded['error'] is Map ? decoded['error'] as Map : const {};
    throw _error(response.statusCode, error, query: query);
  }

  static FirestoreException _error(int httpStatus, Map error, {bool query = false}) {
    final status = error['status'] is String ? error['status'] as String : 'HTTP $httpStatus';
    final message = '${error['message'] ?? ''}';
    final kind = switch (status) {
      // For a query, FAILED_PRECONDITION means a missing index, not a write conflict.
      'FAILED_PRECONDITION' => query ? FirestoreErrorKind.invalid : FirestoreErrorKind.conflict,
      'ABORTED' || 'ALREADY_EXISTS' => FirestoreErrorKind.conflict,
      'PERMISSION_DENIED' => FirestoreErrorKind.permissionDenied,
      'NOT_FOUND' => FirestoreErrorKind.notFound,
      'UNAUTHENTICATED' => FirestoreErrorKind.unauthenticated,
      'UNAVAILABLE' || 'DEADLINE_EXCEEDED' => FirestoreErrorKind.network,
      'INVALID_ARGUMENT' || 'OUT_OF_RANGE' => FirestoreErrorKind.invalid,
      _ => switch (httpStatus) {
        401 => FirestoreErrorKind.unauthenticated,
        403 => FirestoreErrorKind.permissionDenied,
        404 => FirestoreErrorKind.notFound,
        409 => FirestoreErrorKind.conflict,
        >= 500 => FirestoreErrorKind.network,
        _ => FirestoreErrorKind.unknown,
      },
    };
    return FirestoreException(kind, status, message);
  }

  void close() => _http.close();
}

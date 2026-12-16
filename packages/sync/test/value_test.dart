import 'dart:typed_data';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

void main() {
  group('encodeValue', () {
    test('scalars', () {
      expect(encodeValue(null), {'nullValue': null});
      expect(encodeValue(true), {'booleanValue': true});
      expect(encodeValue(42), {'integerValue': '42'});
      expect(encodeValue(-9007199254740991), {'integerValue': '-9007199254740991'});
      expect(encodeValue(1.5), {'doubleValue': 1.5});
      expect(encodeValue(double.nan), {'doubleValue': 'NaN'});
      expect(encodeValue(double.infinity), {'doubleValue': 'Infinity'});
      expect(encodeValue(double.negativeInfinity), {'doubleValue': '-Infinity'});
      expect(encodeValue('ș'), {'stringValue': 'ș'});
      expect(encodeValue(DateTime.utc(2026, 12, 16, 10, 0, 0, 123)), {'timestampValue': '2026-12-16T10:00:00.123Z'});
      expect(encodeValue(Uint8List.fromList([1, 2, 255])), {'bytesValue': 'AQL/'});
      expect(encodeValue(const FirestoreReference('projects/p/databases/(default)/documents/a/b')), {
        'referenceValue': 'projects/p/databases/(default)/documents/a/b',
      });
    });

    test('local times are sent as UTC', () {
      final local = DateTime(2026, 6, 1, 12);
      expect(encodeValue(local), {'timestampValue': local.toUtc().toIso8601String()});
    });

    test('lists and maps nest', () {
      expect(
        encodeValue({
          'a': [
            1,
            {'b': null},
          ],
        }),
        {
          'mapValue': {
            'fields': {
              'a': {
                'arrayValue': {
                  'values': [
                    {'integerValue': '1'},
                    {
                      'mapValue': {
                        'fields': {
                          'b': {'nullValue': null},
                        },
                      },
                    },
                  ],
                },
              },
            },
          },
        },
      );
      expect(encodeValue(<Object?>[]), {
        'arrayValue': {'values': <Object?>[]},
      });
      expect(encodeValue(<String, Object?>{}), {
        'mapValue': {'fields': <String, Object?>{}},
      });
    });

    test('refuses what Firestore cannot hold', () {
      expect(
        () => encodeValue([
          [1],
        ]),
        throwsArgumentError,
      );
      expect(() => encodeValue({1: 'x'}), throwsArgumentError);
      expect(() => encodeValue(Object()), throwsArgumentError);
      expect(
        () => encodeValue({
          's': <int>{1},
        }),
        throwsArgumentError,
      );
    });
  });

  group('decodeValue', () {
    test('round-trips every supported value', () {
      final value = <String, Object?>{
        'n': null,
        'b': false,
        'i': 7,
        'd': 0.25,
        's': 'text',
        't': DateTime.utc(2026, 1, 2, 3, 4, 5, 6),
        'bytes': Uint8List.fromList([0, 1, 2]),
        'ref': const FirestoreReference('projects/p/databases/(default)/documents/x/y'),
        'list': [
          'a',
          1,
          {'deep': true},
        ],
        'map': {
          'inner': {'x': 1.0},
        },
        'weird key.with-dots': 'ok',
      };
      expect(decodeValue(encodeValue(value)), value);
    });

    test('accepts the server forms', () {
      expect(decodeValue({'integerValue': 5}), 5);
      expect(decodeValue({'doubleValue': 3}), 3.0);
      expect(decodeValue({'doubleValue': 'NaN'}), isNaN);
      expect(decodeValue({'doubleValue': '-Infinity'}), double.negativeInfinity);
      expect(
        decodeValue({'timestampValue': '2026-12-16T20:01:02.123456789Z'}),
        DateTime.utc(2026, 12, 16, 20, 1, 2, 123, 456),
      );
      expect(decodeValue({'timestampValue': '2026-12-16T20:01:02Z'}).toString(), '2026-12-16 20:01:02.000Z');
      expect(decodeValue({'arrayValue': <String, Object?>{}}), <Object?>[]);
      expect(decodeValue({'mapValue': <String, Object?>{}}), <String, Object?>{});
      expect(
        decodeValue({
          'geoPointValue': {'latitude': 44.4, 'longitude': 26},
        }),
        {'latitude': 44.4, 'longitude': 26.0},
      );
    });

    test('refuses unknown shapes', () {
      expect(() => decodeValue('x'), throwsFormatException);
      expect(() => decodeValue({'mysteryValue': 1}), throwsFormatException);
    });
  });

  test('quoteFieldName backticks anything that is not a simple name', () {
    expect(quoteFieldName('serverUpdatedAt'), 'serverUpdatedAt');
    expect(quoteFieldName('_a1'), '_a1');
    expect(quoteFieldName('a-b'), '`a-b`');
    expect(quoteFieldName('x.y'), '`x.y`');
    expect(quoteFieldName('1a'), '`1a`');
    expect(quoteFieldName('a`b'), r'`a\`b`');
    expect(quoteFieldName(r'a\b'), r'`a\\b`');
  });
}

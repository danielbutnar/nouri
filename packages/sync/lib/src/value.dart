/// Firestore's typed `Value` JSON (REST v1) to and from JSON-like Dart values.
///
/// Dart → Firestore: `null`, `bool`, `int` (integerValue, sent as a decimal string), `double` (doubleValue; NaN and
/// infinities as their string names), `String`, `DateTime` (timestampValue, UTC), `Uint8List` (bytesValue),
/// [FirestoreReference] (referenceValue), `List` (arrayValue) and `Map<String, …>` (mapValue). Firestore →
/// Dart is the inverse; geoPointValue decodes to a `{'latitude': …, 'longitude': …}` map.
///
/// On the web, `2.0 is int` is true, so whole doubles travel as integers; JSON-like data is unaffected.
library;

import 'dart:convert';
import 'dart:typed_data';

/// A Firestore document reference value (a full document name).
class FirestoreReference {
  final String name;
  const FirestoreReference(this.name);

  @override
  bool operator ==(Object other) => other is FirestoreReference && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'FirestoreReference($name)';
}

/// Encodes one Dart value. Throws [ArgumentError] for anything not listed in the library doc (and arrays nested
/// directly inside arrays, which Firestore refuses).
Map<String, Object?> encodeValue(Object? value) {
  return switch (value) {
    null => {'nullValue': null},
    bool b => {'booleanValue': b},
    int i => {'integerValue': '$i'},
    double d =>
      d.isNaN
          ? {'doubleValue': 'NaN'}
          : d.isInfinite
          ? {'doubleValue': d > 0 ? 'Infinity' : '-Infinity'}
          : {'doubleValue': d},
    String s => {'stringValue': s},
    DateTime t => {'timestampValue': t.toUtc().toIso8601String()},
    Uint8List bytes => {'bytesValue': base64.encode(bytes)},
    FirestoreReference r => {'referenceValue': r.name},
    List list => {
      'arrayValue': {
        'values': [
          for (final v in list)
            if (v is List && v is! Uint8List)
              throw ArgumentError.value(value, 'value', 'Firestore arrays cannot directly contain arrays')
            else
              encodeValue(v),
        ],
      },
    },
    Map map => {
      'mapValue': {'fields': encodeFields(map)},
    },
    _ => throw ArgumentError.value(value, 'value', 'not a Firestore value (${value.runtimeType})'),
  };
}

/// Encodes a map of fields (a document body or a mapValue).
Map<String, Object?> encodeFields(Map map) {
  final out = <String, Object?>{};
  for (final MapEntry(:key, :value) in map.entries) {
    if (key is! String) throw ArgumentError.value(key, 'key', 'Firestore field names are strings');
    out[key] = encodeValue(value);
  }
  return out;
}

/// Decodes one Firestore Value. Throws [FormatException] for a shape it does not know.
Object? decodeValue(Object? json) {
  if (json is! Map) throw FormatException('Not a Firestore value: $json');
  if (json.containsKey('nullValue')) return null;
  if (json.containsKey('booleanValue')) return json['booleanValue'] == true;
  if (json.containsKey('integerValue')) {
    final raw = json['integerValue'];
    return raw is int ? raw : int.parse('$raw');
  }
  if (json.containsKey('doubleValue')) {
    final raw = json['doubleValue'];
    if (raw is num) return raw.toDouble();
    return switch (raw) {
      'NaN' => double.nan,
      'Infinity' => double.infinity,
      '-Infinity' => double.negativeInfinity,
      _ => double.parse('$raw'),
    };
  }
  if (json.containsKey('stringValue')) return json['stringValue'] as String;
  if (json.containsKey('timestampValue')) return DateTime.parse(json['timestampValue'] as String).toUtc();
  if (json.containsKey('bytesValue')) return base64.decode(json['bytesValue'] as String);
  if (json.containsKey('referenceValue')) return FirestoreReference(json['referenceValue'] as String);
  if (json.containsKey('geoPointValue')) {
    final g = json['geoPointValue'] as Map;
    return {
      'latitude': (g['latitude'] as num?)?.toDouble() ?? 0.0,
      'longitude': (g['longitude'] as num?)?.toDouble() ?? 0.0,
    };
  }
  if (json.containsKey('arrayValue')) {
    final values = (json['arrayValue'] as Map?)?['values'] as List? ?? const [];
    return [for (final v in values) decodeValue(v)];
  }
  if (json.containsKey('mapValue')) {
    return decodeFields((json['mapValue'] as Map?)?['fields'] as Map? ?? const {});
  }
  throw FormatException('Unknown Firestore value: $json');
}

/// Decodes a `fields` map.
Map<String, Object?> decodeFields(Map fields) => {
  for (final e in fields.entries) e.key as String: decodeValue(e.value),
};

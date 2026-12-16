/// Pack sizes read from a product's name and unit (0013 Q10): "Făină albă
/// 1 kg", "Ouă M 10 buc", "Lapte 1.5% 1L". The monitor has no size field,
/// only the name and a unit that is a hint (some chains write "500g", some
/// "BUC" for everything), so the name comes first. Parsing names is
/// unverified against the shops; CI checks it on hand-written names
/// (test/pack_size_test.dart) and a name that cannot be read gives null,
/// never a guess.
library;

/// The unit of a parsed pack size, normalised: kilograms become grams and
/// litres become millilitres.
enum SizeUnit { g, ml, piece }

/// One pack's contents.
class PackSize {
  const PackSize(this.value, this.unit, {this.loose = false}) : assert(value > 0);

  final double value;
  final SizeUnit unit;

  /// Sold loose and priced per kilogram, litre or piece: the name carries
  /// no size and the unit says "per kg" (or the class says it is sold by
  /// the piece).
  final bool loose;

  @override
  bool operator ==(Object other) =>
      other is PackSize && other.value == value && other.unit == unit && other.loose == loose;

  @override
  int get hashCode => Object.hash(value, unit, loose);

  @override
  String toString() => 'PackSize($value ${unit.name}${loose ? ', loose' : ''})';
}

/// Lower case, Romanian diacritics folded to ASCII (both the comma-below
/// and the older cedilla forms), runs of space collapsed. Monitor names
/// come in every spelling; the mapping regexes are written in this form.
String foldName(String name) {
  const fold = {
    'ă': 'a', 'â': 'a', 'î': 'i', 'ș': 's', 'ş': 's', 'ț': 't', 'ţ': 't', //
    'Ă': 'a', 'Â': 'a', 'Î': 'i', 'Ș': 's', 'Ş': 's', 'Ț': 't', 'Ţ': 't',
    'é': 'e', 'è': 'e', 'ö': 'o', 'ü': 'u', 'ä': 'a',
  };
  final out = StringBuffer();
  for (final rune in name.runes) {
    final ch = String.fromCharCode(rune);
    out.write(fold[ch] ?? ch.toLowerCase());
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

const _unitWords = {
  'kg': SizeUnit.g,
  'kgr': SizeUnit.g,
  'g': SizeUnit.g,
  'gr': SizeUnit.g,
  'grame': SizeUnit.g,
  'l': SizeUnit.ml,
  'litru': SizeUnit.ml,
  'litri': SizeUnit.ml,
  'ml': SizeUnit.ml,
  'cl': SizeUnit.ml,
  'buc': SizeUnit.piece,
  'bucati': SizeUnit.piece,
  'bucata': SizeUnit.piece,
  'pcs': SizeUnit.piece,
  'ou': SizeUnit.piece,
  'oua': SizeUnit.piece,
};

double _factor(String word) => switch (word) {
  'kg' || 'kgr' || 'l' || 'litru' || 'litri' => 1000,
  'cl' => 10,
  _ => 1,
};

// "2x140g", "2 x 140 g", "6 x 0,5 l", "1kg", "1.5 L", "10 buc". The number
// may not touch a letter or "%" before it ("1.5%" is fat, not a size),
// and the unit must end at a word boundary ("10 buc." and "1L," are fine).
final _sizePattern = RegExp(
  r'(?<![\w%.,])(?:(\d{1,3})\s*[x×*]\s*)?(\d+(?:[.,]\d+)?)\s*'
  r'(kgr|kg|grame|gr|g|litri|litru|ml|cl|l|bucati|bucata|buc|pcs|oua|ou)(?![a-z0-9%])',
);

/// The pack size in [name], with the monitor's [unit] as a hint. Returns
/// null when neither tells the size: the product is then left out of the
/// price pack (and counted), never sized by a guess.
///
/// Rules, in order:
/// 1. A size in the name wins. With several, the last one counts (brands
///    put the pack size at the end: "Iaurt 3.5% 140g"). A multipack
///    ("4x125g") is the whole pack (500 g).
/// 2. Otherwise a size written in the unit ("500g", "1l", "16buc").
/// 3. Otherwise a unit meaning "per kilogram" or "per litre" ("KG", "K",
///    "Litru") makes it loose: 1 kg or 1 l at the given price.
/// 4. Otherwise a piece unit ("BUC") is trusted only when [loosePiece] is
///    true, because some chains write "BUC" for every product, also for
///    tomatoes priced per kilogram. The shopping class says when its food
///    is sold by the piece (a bunch of dill, a lettuce).
PackSize? parsePackSize(String name, {String? unit, bool loosePiece = false}) {
  final fromName = _lastSize(foldName(name));
  if (fromName != null) return fromName;
  final hint = foldName(unit ?? '').replaceAll(RegExp(r'[.\s]+$'), '');
  if (hint.isEmpty) return null;
  final fromUnit = _lastSize(hint);
  if (fromUnit != null) return fromUnit;
  switch (hint) {
    case 'kg' || 'k' || 'kilogram' || 'kgr':
      return const PackSize(1000, SizeUnit.g, loose: true);
    case 'l' || 'litru' || 'litri':
      return const PackSize(1000, SizeUnit.ml, loose: true);
    case 'buc' || 'bucata' || 'bucati' || 'bu' || 'pc' || 'pcs':
      return loosePiece ? const PackSize(1, SizeUnit.piece, loose: true) : null;
  }
  return null;
}

PackSize? _lastSize(String folded) {
  PackSize? found;
  for (final m in _sizePattern.allMatches(folded)) {
    final count = m.group(1) == null ? 1 : int.parse(m.group(1)!);
    final value = double.parse(m.group(2)!.replaceAll(',', '.'));
    final word = m.group(3)!;
    final total = count * value * _factor(word);
    if (total <= 0 || count == 0) continue;
    found = PackSize(total, _unitWords[word]!);
  }
  return found;
}

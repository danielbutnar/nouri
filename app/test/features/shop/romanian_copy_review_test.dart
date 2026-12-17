// Independent review of the Romanian phase-3 copy (2026-12-17): Romanian
// counts take "de" from 20 on, kitchen units are Romanian words (never the
// English "tbsp" or "cloves"), the engine's decimal point in a loose pack's
// grams becomes a comma, and the list note's mixed case reads as Romanian
// with the right agreement.
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/common/format.dart';
import 'package:nouri/features/shop/shop_copy.dart';

void main() {
  test('romanianCount puts "de" before nouns from 20 on and after a round hundred', () {
    expect(romanianCount(0, 'zile'), '0 zile');
    expect(romanianCount(2, 'zile'), '2 zile');
    expect(romanianCount(19, 'zile'), '19 zile');
    expect(romanianCount(20, 'zile'), '20 de zile');
    expect(romanianCount(101, 'zile'), '101 zile');
    expect(romanianCount(119, 'zile'), '119 zile');
    expect(romanianCount(120, 'zile'), '120 de zile');
    expect(romanianCount(200, 'zile'), '200 de zile');
  });

  test('pieces and kitchen units are counted in Romanian', () {
    expect(formatAmountRo(const Amount.pieces(1)), '1 bucată');
    expect(formatAmountRo(const Amount.pieces(3)), '3 bucăți');
    expect(formatAmountRo(const Amount.pieces(21)), '21 de bucăți');
    expect(formatAmountRo(const Amount(2, Unit.tbsp)), '2 linguri');
    expect(formatAmountRo(const Amount(1, Unit.tsp)), '1 linguriță');
    expect(formatAmountRo(const Amount(3, Unit.clove)), '3 căței');
    expect(formatAmountRo(const Amount(2, Unit.bunch)), '2 legături');
    for (final unit in Unit.values.where((u) => u != Unit.g && u != Unit.ml)) {
      final text = formatAmountRo(Amount(2, unit));
      expect(text, isNot(contains(unit.name)), reason: '$unit is written in English: $text');
    }
    expect(formatAmountRo(const Amount.grams(750)), '750 g');
    expect(formatAmountRo(const Amount.grams(0.2)), 'un praf');
  });

  test('a loose pack label with fractional grams uses a decimal comma', () {
    expect(packLabelRo('Usturoi (loose, per piece ≈ 62.5 g)'), 'Usturoi (vrac, la bucată ≈ 62,5 g)');
    expect(packLabelRo('Morcovi (loose, per 100 g)'), 'Morcovi (vrac, câte 100 g)');
    expect(packLabelRo('jar (typical size)'), 'borcan (mărime obișnuită)');
  });

  test('the list note names the lines without a product there in plain Romanian', () {
    final one = realListNoteRo(3, lines: 5, typical: 1);
    expect(one, contains('un produs de pe listă nu se găsește acolo, așa că arată o mărime obișnuită, necitită'));
    final many = realListNoteRo(3, lines: 30, typical: 21);
    expect(many, contains('21 de produse de pe listă nu se găsesc acolo, așa că arată mărimi obișnuite, necitite'));
    expect(many, isNot(contains('oala')));
    expect(realListNoteRo(0, lines: 0, typical: 0), contains('nu e nimic de cumpărat'));
  });

  test('item and store counts agree in Romanian', () {
    expect(itemCountRo(1), '1 produs');
    expect(itemCountRo(4), '4 produse');
    expect(itemCountRo(20), '20 de produse');
    expect(storeCountRo(1), '1 magazin');
    expect(storeCountRo(8), '8 magazine');
  });
}

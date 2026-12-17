// The shopping list writes out the engine's rounding (listAmount); a small
// amount is never shown bigger than it is (phase 3 completeness review,
// 2026-12-17: 0.6 g of chilli flakes was shown as "Recipes need 5 g").
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/common/format.dart';
import 'package:nouri/features/shop/shop_copy.dart';

void main() {
  test('tiny amounts read as a pinch, small ones in whole grams', () {
    expect(formatAmount(const Amount.grams(0.6)), 'a pinch');
    expect(formatAmount(const Amount.millilitres(0.5)), 'a few drops');
    expect(formatAmount(const Amount.grams(2.2)), '2 g');
    expect(formatAmount(const Amount.grams(27.4)), '25 g');
  });

  test('larger amounts keep their rounding and kilos', () {
    expect(formatAmount(const Amount.grams(436)), '440 g');
    expect(formatAmount(const Amount.grams(1236)), '${formatDecimal(1.24)} kg');
    expect(formatAmount(const Amount.millilitres(1000)), '1 l');
    expect(formatAmount(const Amount(3, Unit.piece)), startsWith('3 '));
  });
}

// Phase 3 completeness review (2026-12-17): the shopping list's rounding is
// the engine's (it owns every number shown); a small amount is never shown
// bigger than it is (0.6 g of chilli flakes was shown as 5 g).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('under 1 g or 1 ml is a pinch, never a weighed amount', () {
    expect(listAmount(const Amount.grams(0.6)), const ListAmount(0, Unit.g, isPinch: true));
    expect(listAmount(const Amount.millilitres(0.2)), const ListAmount(0, Unit.ml, isPinch: true));
  });

  test('1 to under 5 rounds to the whole gram, not up to 5', () {
    expect(listAmount(const Amount.grams(1)), const ListAmount(1, Unit.g));
    expect(listAmount(const Amount.grams(2.2)), const ListAmount(2, Unit.g));
    expect(listAmount(const Amount.grams(3.6)), const ListAmount(4, Unit.g));
  });

  test('to 5 below 100, to 10 from 100 up', () {
    expect(listAmount(const Amount.grams(5)), const ListAmount(5, Unit.g));
    expect(listAmount(const Amount.grams(27.4)), const ListAmount(25, Unit.g));
    expect(listAmount(const Amount.grams(97.6)), const ListAmount(100, Unit.g));
    expect(listAmount(const Amount.millilitres(104)), const ListAmount(100, Unit.ml));
    expect(listAmount(const Amount.grams(1236)), const ListAmount(1240, Unit.g));
  });

  test('never shows more than twice, or under half, a weighed amount', () {
    for (var tenths = 10; tenths < 20000; tenths++) {
      final v = tenths / 10;
      final shown = listAmount(Amount.grams(v)).value;
      expect(shown, lessThanOrEqualTo(v * 1.5), reason: '$v g');
      expect(shown, greaterThanOrEqualTo(v * 0.5), reason: '$v g');
    }
  });

  test('zero stays zero; counted units are kept', () {
    expect(listAmount(const Amount.grams(0)), const ListAmount(0, Unit.g));
    expect(listAmount(const Amount(2.5, Unit.piece)), const ListAmount(2.5, Unit.piece));
  });
}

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

  test('the list note names where the packs come from (pack products or typical sizes)', () {
    expect(realListNote(0, lines: 0, typical: 0), startsWith('No cooking evening falls'));
    expect(realListNote(2, lines: 5, typical: 5), endsWith('Pack sizes are typical sizes, not read at a shop.'));
    expect(
      realListNote(2, lines: 5, typical: 0),
      endsWith('Packs are the products in your price pack, as read at the shop.'),
    );
    expect(realListNote(2, lines: 5, typical: 0), isNot(contains('typical')));
    expect(realListNote(2, lines: 5, typical: 2), contains('2 items have no product there and show typical sizes'));
    expect(realListNote(2, lines: 5, typical: 1), contains('1 item has no product there and shows a typical size'));
  });

  test('the price date is shown prominently only past 7 days', () {
    ShoppingSummary summary(DateTime? from) => ShoppingSummary(
      store: Store.lidl,
      toBuy: const [],
      covered: const [],
      inBasket: const {},
      totalBani: 0,
      leftBani: 0,
      pricesFrom: from,
    );
    final today = DateTime(2026, 12, 17);
    expect(summary(null).pricesAreStale(today), isFalse);
    expect(summary(DateTime.utc(2026, 12, 10)).priceAgeDays(today), 7);
    expect(summary(DateTime.utc(2026, 12, 10)).pricesAreStale(today), isFalse);
    expect(summary(DateTime.utc(2026, 12, 9)).pricesAreStale(today), isTrue);
    expect(summary(DateTime.utc(2026, 12, 20)).priceAgeDays(today), 0, reason: 'a date ahead is never negative');
    expect(stalePriceNote(DateTime.utc(2026, 12, 9), 8), startsWith('These prices are from 9 Dec, 8 days ago.'));
    expect(totalsDateNote(DateTime.utc(2026, 12, 14)), 'Prices of 14 Dec');
  });
}

// OWNER: shop feature agent. Remove the skips as the logic lands.
import 'package:test/test.dart';

void main() {
  group('choosePacks', () {
    test('rounds 750 g of tomatoes up to the 1 kg pack', () {},
        skip: 'TODO(shop)');
    test('subtracts what is at home: rice 1,2 kg minus 500 g is one 1 kg bag', () {},
        skip: 'TODO(shop)');
    test('returns null when home covers the need', () {}, skip: 'TODO(shop)');
    test('ignores home when the user ran out', () {}, skip: 'TODO(shop)');
  });
  group('totals', () {
    test('total at the till and left to buy are exact sums in bani', () {},
        skip: 'TODO(shop)');
  });
}

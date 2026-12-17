// Taps every control on the shopping list and checks what each one changes:
// the store switch, every tick box, "Ran out" and "I have it" on lines with
// something at home, and "Ran out" in "Covered at home". The list follows the
// plan's fixed days, so a swap there changes it.
import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/shop/shop_copy.dart';
import 'package:nouri/features/shop/widgets/shop_line.dart';
import 'package:nouri/features/shop/widgets/totals_bar.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import 'shop_tester.dart';

/// The 12 lines to buy at the start, in list order.
const _toBuy = [
  'Roșii',
  'Ceapă galbenă',
  'Vinete',
  'Mere',
  'Pâine de casă',
  'Ouă',
  'Iaurt grecesc',
  'Telemea de vacă',
  'Orez bob lung',
  'Zacuscă de legume',
  'Păstrăv proaspăt',
  'Pulpe inferioare de pui',
];

/// Text shown inside the list line called [name].
Finder _inLine(String name, String text) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(ShopLine)),
  matching: find.text(text),
);

Finder _toast(String text) => find.descendant(of: find.byType(NouriToast), matching: find.text(text));

/// "Left to buy" and the total in the bar, in the bar's order. Both are
/// estimates with the date of the prices (0013 Q8: "≈ total with date",
/// never "what you pay").
void _expectTotals({required int left, required String leftLei, required String total}) {
  final texts = find.descendant(of: find.byType(TotalsBar), matching: find.byType(Text));
  expect(
    [for (final e in texts.evaluate()) (e.widget as Text).data],
    ['LEFT TO BUY · $left', '≈ $leftLei', 'ESTIMATED TOTAL', '≈ $total', 'Prices of 14 Dec'],
  );
}

Future<void> _dismissToast(WidgetTester tester) async {
  await tester.pump(NouriDurations.toast);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the list for days 1 to 3, priced at Lidl', (tester) async {
    await pumpRoute(tester, Routes.shop);
    expect(find.text('DAYS 1 TO 3 · WED 16 TO FRI 18'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    // The list and its prices are examples, and say so first (no real list yet).
    expect(find.text(exampleListNote), findsOneWidget);
    expect(exampleListNote, startsWith('Example list'));
    expect(
      find.text('Example prices from 14 Dec at Lidl. Amounts rounded up to the packs on the shelf.'),
      findsOneWidget,
    );
    expect(find.text('0 of 12 in the basket'), findsOneWidget);
    expect(find.text('3 covered at home'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '152,67 lei', total: '152,67 lei');

    expect(find.text('Fruit and vegetables'), findsOneWidget);
    expect(find.text('4 items'), findsOneWidget);
    expect(_inLine('Roșii', '8,99 lei'), findsOneWidget);
    expect(_inLine('Roșii', '1 kg, loose'), findsOneWidget);
    expect(_inLine('Roșii', 'Recipes need 750 g'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', '2 loose onions, about 300 g'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', 'You have 2 onions at home, subtracted'), findsOneWidget);
    expect(_inLine('Mere', '6 apples for snacks'), findsOneWidget);

    await reveal(tester, find.text('Iaurt grecesc'));
    expect(_inLine('Iaurt grecesc', '2 × 400 g tub'), findsOneWidget);
    expect(_inLine('Iaurt grecesc', '13,98 lei'), findsOneWidget);
    await reveal(tester, find.text('Orez bob lung'));
    expect(_inLine('Orez bob lung', 'Recipes need 1,2 kg'), findsOneWidget);
    expect(_inLine('Orez bob lung', 'You have 500 g at home, subtracted'), findsOneWidget);

    // What Nouri only assumes is at home waits, folded, for a check.
    final check = find.text('Check at home (3) · up to +23,97 lei');
    await reveal(tester, check);
    expect(find.text('Need it'), findsNothing);
    await tapOn(tester, check);
    expect(find.text('Need it'), findsNWidgets(3));
    expect(find.text('You have 1 l; recipes need 300 ml'), findsOneWidget);
    expect(find.text('You have 1 kg; recipes need 400 g dry'), findsOneWidget);
    expect(find.text('You have 1 l; recipes need 150 ml'), findsOneWidget);
  });

  testWidgets('every tick box moves its line into the basket and back', (tester) async {
    await pumpRoute(tester, Routes.shop);

    await tapOn(tester, tickBox('Roșii'));
    expect(find.text('1 of 12 in the basket'), findsOneWidget);
    _expectTotals(left: 11, leftLei: '143,68 lei', total: '152,67 lei');
    final name = tester.widget<Text>(_inLine('Roșii', 'Roșii'));
    expect(name.style!.decoration, TextDecoration.lineThrough);
    expect(name.style!.color, NouriColors.textMuted);
    expect(tester.getSemantics(tickBox('Roșii')).flagsCollection.isSelected.toBoolOrNull(), isTrue);

    await tapOn(tester, tickBox('Roșii'));
    expect(find.text('0 of 12 in the basket'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '152,67 lei', total: '152,67 lei');
    expect(tester.widget<Text>(_inLine('Roșii', 'Roșii')).style!.decoration, isNot(TextDecoration.lineThrough));

    for (final (index, line) in _toBuy.indexed) {
      await tapOn(tester, tickBox(line));
      await reveal(tester, find.text('${index + 1} of 12 in the basket'));
    }
    _expectTotals(left: 0, leftLei: '0,00 lei', total: '152,67 lei');
    final bar = tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox));
    expect(bar.widthFactor, 1);
  });

  testWidgets('a swap on a fixed day of the plan changes the list', (tester) async {
    await pumpRoute(tester, Routes.swap(1, MealSlot.dinner));
    await tapOn(tester, find.text('Pui cu orez'));
    await tapOn(tester, find.bySemanticsLabel('Shop'));

    expect(find.text('Păstrăv proaspăt'), findsNothing);
    expect(find.text('0 of 11 in the basket'), findsOneWidget);
    _expectTotals(left: 11, leftLei: '113,78 lei', total: '113,78 lei');
  });

  testWidgets('the store switch reprices the list and says so', (tester) async {
    await pumpRoute(tester, Routes.shop);

    await tapOn(tester, find.text('Kaufland'));
    expect(_toast('Example prices from Kaufland, 14 Dec'), findsOneWidget);
    expect(
      find.text('Example prices from 14 Dec at Kaufland. Amounts rounded up to the packs on the shelf.'),
      findsOneWidget,
    );
    expect(_inLine('Roșii', '9,39 lei'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '162,27 lei', total: '162,27 lei');

    await tapOn(tester, find.text('Auchan'));
    expect(_toast('Example prices from Auchan, 14 Dec'), findsOneWidget);
    expect(_inLine('Roșii', '8,49 lei'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '147,17 lei', total: '147,17 lei');

    await tapOn(tester, find.text('Lidl'));
    expect(_toast('Example prices from Lidl, 14 Dec'), findsOneWidget);
    expect(_inLine('Roșii', '8,99 lei'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '152,67 lei', total: '152,67 lei');
  });

  testWidgets('"Ran out" on a partly covered line lists the full amount, "I have it" undoes it', (tester) async {
    await pumpRoute(tester, Routes.shop);

    await tapOn(tester, find.bySemanticsLabel('Ran out: Ceapă galbenă'));
    expect(_toast('Ceapă galbenă added to the list'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', 'Not at home, so the full amount is listed'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', '4 loose onions, about 600 g'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', '2,98 lei'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', 'I have it'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '154,16 lei', total: '154,16 lei');
    expect(find.text('3 covered at home'), findsOneWidget);

    await _dismissToast(tester);
    await tapOn(tester, find.bySemanticsLabel('I have it: Ceapă galbenă'));
    expect(_toast('Ceapă galbenă covered at home'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', 'You have 2 onions at home, subtracted'), findsOneWidget);
    expect(_inLine('Ceapă galbenă', '1,49 lei'), findsOneWidget);
    _expectTotals(left: 12, leftLei: '152,67 lei', total: '152,67 lei');

    await tapOn(tester, find.bySemanticsLabel('Ran out: Orez bob lung'));
    expect(_inLine('Orez bob lung', '2 × 1 kg bag'), findsOneWidget);
    expect(_inLine('Orez bob lung', '13,98 lei'), findsOneWidget);
    await tapOn(tester, find.bySemanticsLabel('I have it: Orez bob lung'));
    expect(_inLine('Orez bob lung', '1 kg bag'), findsOneWidget);
  });

  testWidgets('"Check at home": "Need it" puts a line on the list, "Have it" confirms it as covered', (tester) async {
    await pumpRoute(tester, Routes.shop);
    await tapOn(tester, find.text('Check at home (3) · up to +23,97 lei'));

    for (final (name, price, count, total) in [
      ('Lapte 1,5%', '6,49 lei', 13, '159,16 lei'),
      ('Fasole albă', '7,99 lei', 14, '167,15 lei'),
    ]) {
      await reveal(tester, find.textContaining('Check at home ('));
      await tapOn(tester, find.descendant(of: _checkRow(name), matching: find.text('Need it')));
      expect(_toast('$name added to the list'), findsOneWidget);
      await reveal(tester, _inLine(name, price));
      expect(_inLine(name, price), findsOneWidget);
      expect(_inLine(name, 'Not at home, so the full amount is listed'), findsOneWidget);
      _expectTotals(left: count, leftLei: total, total: total);
      await _dismissToast(tester);
    }
    await reveal(tester, find.text('Check at home (1) · up to +9,49 lei'));

    await tapOn(tester, find.descendant(of: _checkRow('Ulei de floarea-soarelui'), matching: find.text('Have it')));
    expect(_toast('Ulei de floarea-soarelui covered at home'), findsOneWidget);
    // Nothing is left to check, so the section goes; the confirmed line
    // stays under "Covered at home" with its "Ran out".
    expect(find.textContaining('Check at home'), findsNothing);
    await reveal(tester, find.text('Covered at home'));
    expect(find.bySemanticsLabel('Ran out: Ulei de floarea-soarelui'), findsOneWidget);
    _expectTotals(left: 14, leftLei: '167,15 lei', total: '167,15 lei');

    await tapOn(tester, find.bySemanticsLabel('I have it: Lapte 1,5%'));
    expect(_toast('Lapte 1,5% covered at home'), findsOneWidget);
    expect(
      find.byType(ShopLine).evaluate().where((e) => (e.widget as ShopLine).entry.line.name == 'Lapte 1,5%'),
      isEmpty,
    );
  });

  testWidgets('meets the 44 px tap target and label guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRoute(tester, Routes.shop);
    await tapOn(tester, tickBox('Roșii'));
    await _dismissToast(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await reveal(tester, find.text('Pâine de casă'));
    expect(tester.getSize(tickBox('Pâine de casă').first), const Size(44, 56));
    expect(tester.getSize(find.bySemanticsLabel('Ran out: Ceapă galbenă')).height, 44);
    handle.dispose();
  });
}

/// The row for [name] inside "Check at home".
Finder _checkRow(String name) => find.ancestor(of: find.text(name), matching: find.byType(Row)).first;

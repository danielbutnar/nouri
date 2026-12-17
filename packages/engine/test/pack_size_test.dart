// Pack sizes from product names and units (0013 Q10). The names are written
// by us in the style of Romanian shelf labels; none was collected.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('parsePackSize: sizes in the name', () {
    const cases = <(String, double, SizeUnit)>[
      ('Făină albă 1 kg', 1000, SizeUnit.g),
      ('Faina alba 000 1kg', 1000, SizeUnit.g),
      ('Ouă M 10 buc', 10, SizeUnit.piece),
      ('Oua L 6 bucati', 6, SizeUnit.piece),
      ('Ouă de găină 30 ouă', 30, SizeUnit.piece),
      ('Lapte 1.5% 1L', 1000, SizeUnit.ml),
      ('Lapte de vacă 3,5% grăsime 1.5 L', 1500, SizeUnit.ml),
      ('Iaurt natural 3,5% 140 g', 140, SizeUnit.g),
      ('Iaurt grecesc 10% 4x150g', 600, SizeUnit.g),
      ('Apă plată 6 x 2L', 12000, SizeUnit.ml),
      ('Bere blondă 0.5 L doză', 500, SizeUnit.ml),
      ('Vin alb sec 0,75 l', 750, SizeUnit.ml),
      ('Unt 82% 200 g', 200, SizeUnit.g),
      ('Smântână 20% 400g', 400, SizeUnit.g),
      ('Paste penne 500 gr', 500, SizeUnit.g),
      ('Orez bob lung 900G', 900, SizeUnit.g),
      ('Spaghete nr. 5 500 g', 500, SizeUnit.g),
      ('Ulei de floarea-soarelui 1L', 1000, SizeUnit.ml),
      ('Ulei de măsline extravirgin 500 ml', 500, SizeUnit.ml),
      ('Sos de soia 15 cl', 150, SizeUnit.ml),
      ('Ciocolată neagră 70% 100 g', 100, SizeUnit.g),
      ('Supă concentrată de pui 6 cuburi 60 g', 60, SizeUnit.g),
      ('Pastă de tomate 24% 140 g', 140, SizeUnit.g),
      ('Zahăr tos 1 KG', 1000, SizeUnit.g),
      ('Usturoi 3 buc.', 3, SizeUnit.piece),
      ('Cartofi albi 2 kg, plasă', 2000, SizeUnit.g),
      ('Piept de pui dezosat 0,5 kg', 500, SizeUnit.g),
      // A count after the size, or a count of sachets before it.
      ('Apă plată 2 l x 6', 12000, SizeUnit.ml),
      ('Pâine feliată 500g x 2', 1000, SizeUnit.g),
      ('Ceai de mentă 20 plicuri x 1.5 g', 30, SizeUnit.g),
      ('Bere 0,5 l x 6 doze', 3000, SizeUnit.ml),
    ];
    for (final (name, value, unit) in cases) {
      test(name, () {
        final size = parsePackSize(name, unit: 'BUC');
        expect(size, isNotNull, reason: name);
        expect(size!.value, closeTo(value, 1e-9), reason: name);
        expect(size.unit, unit, reason: name);
        expect(size.loose, isFalse);
      });
    }
  });

  group('parsePackSize: the unit as a hint', () {
    test('an inline size in the unit (some chains write "500g", "1l", "16buc")', () {
      expect(parsePackSize('Ciuperci champignon', unit: '500g'), const PackSize(500, SizeUnit.g));
      expect(parsePackSize('Lapte integral', unit: '1l'), const PackSize(1000, SizeUnit.ml));
      expect(parsePackSize('Ouă mărimea M', unit: '10buc'), const PackSize(10, SizeUnit.piece));
      expect(parsePackSize('Iaurt', unit: '4x125g'), const PackSize(500, SizeUnit.g));
    });

    test('a per-kilogram or per-litre unit makes it loose: 1 kg at the price', () {
      for (final unit in ['KG', 'Kg', 'K', 'kg.']) {
        expect(parsePackSize('Ceapă galbenă', unit: unit), const PackSize(1000, SizeUnit.g, loose: true), reason: unit);
      }
      expect(parsePackSize('Oțet la vrac', unit: 'Litru'), const PackSize(1000, SizeUnit.ml, loose: true));
    });

    test('a bare piece unit counts only where the class is sold by the piece', () {
      expect(parsePackSize('Roșii ciorchine', unit: 'BUC'), isNull, reason: 'some chains write BUC for everything');
      expect(
        parsePackSize('Mărar legătură', unit: 'BUC', loosePiece: true),
        const PackSize(1, SizeUnit.piece, loose: true),
      );
      expect(parsePackSize('Mărar legătură', unit: 'BUCATA', loosePiece: true), isNotNull);
    });

    test('the name wins over the unit', () {
      expect(parsePackSize('Cartofi 2 kg', unit: 'KG'), const PackSize(2000, SizeUnit.g));
    });
  });

  group('parsePackSize: never a guess', () {
    for (final (name, unit) in [
      ('Roșii ciorchine', null),
      ('Lapte 1.5%', 'BUC'),
      ('Ciocolată 70%', ''),
      ('Telemea de vacă', 'A'),
      ('Făină 000', null),
      ('Iaurt 0 g', null),
    ]) {
      test('$name / $unit', () => expect(parsePackSize(name, unit: unit), isNull));
    }
    test('sizes that disagree or a weight range give null, not the last number', () {
      expect(parsePackSize('Ulei de floarea-soarelui 1L + 0.5L gratis'), isNull);
      expect(parsePackSize('Pui întreg 1,2-1,4 kg'), isNull);
      expect(parsePackSize('Ceafă de porc 800 - 1000 g'), isNull);
      // The same size written twice is not a disagreement.
      expect(parsePackSize('Cașcaval 1 kg (4 x 250 g)'), const PackSize(1000, SizeUnit.g));
    });

    test('fat or alcohol percentages are not sizes', () {
      expect(parsePackSize('Lapte 1.5% 1L')!.value, 1000);
      expect(parsePackSize('Smântână 12% grăsime'), isNull);
      expect(parsePackSize('Bere 5,2% alc.'), isNull);
    });
  });

  test('foldName lowers case and folds both diacritic forms', () {
    expect(foldName('Ţelină  ŞI   Țelină și Ăă Îî Ââ'), 'telina si telina si aa ii aa');
  });
}

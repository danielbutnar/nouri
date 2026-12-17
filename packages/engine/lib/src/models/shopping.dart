import 'amount.dart';

/// The food chains in the Competition Council's Monitorul Prețurilor, the
/// one price source Daniel chose (research/prices/README.md, "Daniel's
/// direction"). The list is the chains named at the Monitor's launch
/// (Carrefour, Kaufland, Penny, Selgros, Mega Image, Lidl, Cora, Auchan,
/// Profi; press excerpts, section 1 of that note) without Cora, which has
/// since closed or become Carrefour. Metro is not in the Monitor. The
/// current list on the Monitor's own site is still marked "to check"
/// there; a chain is added here when it is confirmed.
///
/// A chain being listed does not mean Nouri has its prices: a pack without
/// a price for a chain says so (see [summarizeList]).
enum Store { auchan, carrefour, kaufland, lidl, megaImage, penny, profi, selgros }

/// A shelf price for one pack, in bani (1 leu = 100 bani), so sums are exact.
class Price {
  const Price(this.bani, {required this.seenOn}) : assert(bani >= 0);

  final int bani;

  /// The day the price was read at the shelf.
  final DateTime seenOn;

  @override
  bool operator ==(Object other) => other is Price && other.bani == bani && other.seenOn == seenOn;

  @override
  int get hashCode => Object.hash(bani, seenOn);
}

/// A pack as sold, with its price in each store.
class Pack {
  const Pack({required this.label, required this.size, required this.prices});

  /// Shelf description, for example "1 kg, loose" or "400 g tub".
  final String label;

  /// Contents of one pack, for example 400 g or 10 pieces.
  final Amount size;

  final Map<Store, Price> prices;
}

/// One product line of the shopping list: what the recipes need, what is at
/// home, and the packs it can be bought in.
class ShoppingLine {
  const ShoppingLine({
    required this.id,
    required this.aisle,
    required this.name,
    required this.nameEn,
    required this.picture,
    required this.need,
    required this.packs,
    this.atHome,
  });

  final String id;
  final String aisle;
  final String name;
  final String nameEn;

  /// Illustration id (file stem in `app/assets/img/`).
  final String picture;

  /// What the planned recipes need in total.
  final Amount need;

  /// What is already at home, if known.
  final Amount? atHome;

  /// Packs on the shelf, smallest first.
  final List<Pack> packs;

  /// The packs were read at a shop (they carry a price at some chain),
  /// rather than being typical sizes with no price.
  bool get packsSeenAtShop => packs.any((p) => p.prices.isNotEmpty);
}

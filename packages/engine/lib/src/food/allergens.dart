/// The allergens a food can carry: the 14 of EU Regulation 1169/2011
/// Annex II (the list 0008 tags recipes with), plus lactose.
///
/// Lactose is not one of the 14 (it is part of "milk" there); it is listed
/// on its own because a lactose intolerance is common and asks for less than
/// a milk allergy: lactose-free milk and yogurt stay in.
enum Allergen {
  gluten('Gluten', 'Cereals with gluten', 'Cereale cu gluten'),
  crustaceans('Crustaceans', 'Crustaceans', 'Crustacee'),
  eggs('Eggs', 'Eggs', 'Ouă'),
  fish('Fish', 'Fish', 'Pește'),
  peanuts('Peanuts', 'Peanuts', 'Arahide'),
  soy('Soy', 'Soybeans', 'Soia'),
  milk('Milk', 'Milk', 'Lapte'),
  treeNuts('Nuts', 'Tree nuts', 'Fructe cu coajă lemnoasă'),
  celery('Celery', 'Celery', 'Țelină'),
  mustard('Mustard', 'Mustard', 'Muștar'),
  sesame('Sesame', 'Sesame seeds', 'Susan'),
  sulphites('Sulphites', 'Sulphur dioxide and sulphites', 'Dioxid de sulf și sulfiți'),
  lupin('Lupin', 'Lupin', 'Lupin'),
  molluscs('Molluscs', 'Molluscs', 'Moluște'),
  lactose('Lactose', 'Lactose (intolerance)', 'Lactoză');

  const Allergen(this.shortName, this.nameEn, this.nameRo);

  /// A short English label ("Nuts").
  final String shortName;

  /// The English name as the regulation words it.
  final String nameEn;

  /// The Romanian name as the regulation words it.
  final String nameRo;

  /// One of the 14 allergens EU law requires on labels.
  bool get isEu14 => this != lactose;
}

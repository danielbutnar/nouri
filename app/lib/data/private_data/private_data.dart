// The private-data path (phase 3 contract; 0006 prices override; 0002
// audit answer C; 0008 Food.com): data the person keeps themselves and the
// public app never ships. Two kinds of pack:
//
// - prices (`nouri-prices/1`): the weekly Monitorul Prețurilor collection
//   made on the person's own machine (docs/data/prices.md);
// - private recipes (`nouri-recipes/1` with "private": true): share-alike
//   and private-use recipes.
//
// A pack comes from one of two places:
// 1. a file the person loads in Me › Private data: checked by the engine and
//    stored on this device under the storage key `privateData` (record
//    version 1: {"prices": <pack JSON or null>, "recipes": <pack JSON or
//    null>, "pricesLoadedAt", "recipesLoadedAt"}); "Delete all my data"
//    removes it with everything else, and "Export my data" writes only a
//    reference to it (it is in [localOnlyKeys]);
// 2. a JSON file in `app/assets/private/` of a build made on the person's
//    own machine (git ignores that folder except its README; the Pages build
//    never has one; tool/check_private.dart fails CI if one gets in).
// A loaded file wins over a bundled one of the same kind. With no pack, no
// price is shown anywhere (0013 Q8: never invented).
//
// `privateData` must stay on the device: it is in [localOnlyKeys], so when a
// synced store replaces the local one (0009) this key is never uploaded, and
// the export file holds a reference, not the packs (collected prices stay in
// the private store, 0006).
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/format.dart';
import '../preview_build.dart';
import '../storage/records.dart';

/// Where a loaded pack came from.
enum PackOrigin { device, bundled }

/// One loaded private pack, parsed by the engine.
@immutable
class PrivatePack {
  const PrivatePack._({required this.json, required this.origin, this.prices, this.recipes, this.loadedAt});

  /// Checks [json] as a private pack. Throws [FormatException] with a
  /// sentence the screen can show.
  factory PrivatePack.parse(Map<String, dynamic> json, {required PackOrigin origin, DateTime? loadedAt}) {
    switch (json['format']) {
      case pricePackFormat:
        return PrivatePack._(json: json, origin: origin, prices: PricePack.fromJson(json), loadedAt: loadedAt);
      case recipeFormat:
        if (json['private'] != true) {
          throw const FormatException('This is the public recipe file, not a private pack. Nothing to load.');
        }
        return PrivatePack._(json: json, origin: origin, recipes: RecipePack.fromJson(json), loadedAt: loadedAt);
      default:
        throw const FormatException('This is not a Nouri private data file (prices or private recipes).');
    }
  }

  /// The pack as stored.
  final Map<String, dynamic> json;
  final PackOrigin origin;
  final PricePack? prices;
  final RecipePack? recipes;

  /// When the person loaded it on this device (null for a bundled pack).
  final DateTime? loadedAt;

  bool get isPrices => prices != null;
}

/// The largest file the app stores (the web store holds about 5 MB in all).
const maxPrivatePackBytes = 3 * 1024 * 1024;

/// Reads [text] as a private pack file. Throws [FormatException] with a
/// sentence the screen can show.
PrivatePack parsePrivatePackText(String text, {required DateTime loadedAt}) {
  if (utf8.encode(text).length > maxPrivatePackBytes) {
    throw const FormatException('This file is too big to keep on the phone (over 3 MB).');
  }
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    throw const FormatException('This file is not JSON, so it is not a Nouri private data file.');
  }
  if (json is! Map<String, dynamic>) {
    throw const FormatException('This is not a Nouri private data file (prices or private recipes).');
  }
  try {
    return PrivatePack.parse(json, origin: PackOrigin.device, loadedAt: loadedAt);
  } on FormatException {
    rethrow;
  } on Object catch (e) {
    throw FormatException('This file could not be read: $e');
  }
}

/// The packs on this device, by kind.
@immutable
class StoredPrivatePacks {
  const StoredPrivatePacks({this.prices, this.recipes});

  final PrivatePack? prices;
  final PrivatePack? recipes;
}

DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;

PrivatePack? _decodePack(Object? json, Object? loadedAt) {
  if (json is! Map) return null;
  try {
    return PrivatePack.parse(json.cast<String, dynamic>(), origin: PackOrigin.device, loadedAt: _date(loadedAt));
  } on Object catch (e) {
    debugPrint('Nouri: a stored private pack could not be read ($e); left out.');
    return null;
  }
}

/// Storage key `privateData`, version 1.
final privateDataRecord = RecordType<StoredPrivatePacks>(
  key: 'privateData',
  version: 1,
  encode: (v) => {
    'prices': v.prices?.json,
    'pricesLoadedAt': v.prices?.loadedAt?.toIso8601String(),
    'recipes': v.recipes?.json,
    'recipesLoadedAt': v.recipes?.loadedAt?.toIso8601String(),
  },
  decode: (data) => StoredPrivatePacks(
    prices: _decodePack(data['prices'], data['pricesLoadedAt']),
    recipes: _decodePack(data['recipes'], data['recipesLoadedAt']),
  ),
);

/// The asset bundle the bundled packs are read from. Tests replace it.
final privateAssetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

/// The JSON packs bundled under `assets/private/` in a build made on the
/// person's own machine; none in the public build. A file that is not a
/// valid pack is skipped (and logged), never half-used.
final bundledPrivatePacksProvider = FutureProvider<List<PrivatePack>>((ref) async {
  // The preview build keeps no private packs (data/preview_build.dart).
  if (previewBuild) return const [];
  final bundle = ref.watch(privateAssetBundleProvider);
  final List<String> assets;
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    assets = [
      for (final a in manifest.listAssets())
        if (a.startsWith('assets/private/') && a.endsWith('.json')) a,
    ]..sort();
  } on Object catch (e) {
    debugPrint('Nouri: no asset manifest for private packs ($e).');
    return const [];
  }
  final packs = <PrivatePack>[];
  for (final asset in assets) {
    try {
      final json = jsonDecode(await bundle.loadString(asset)) as Map<String, dynamic>;
      packs.add(PrivatePack.parse(json, origin: PackOrigin.bundled));
    } on Object catch (e) {
      debugPrint('Nouri: $asset is not a valid private pack ($e); skipped.');
    }
  }
  return packs;
});

/// The packs in use: a loaded file wins over a bundled one of the same kind.
@immutable
class PrivateData {
  const PrivateData({this.prices, this.recipes});

  final PrivatePack? prices;
  final PrivatePack? recipes;

  bool get isEmpty => prices == null && recipes == null;

  /// The price pack in use, or null: then no price is shown anywhere.
  PricePack? get pricePack => prices?.prices;

  /// The private recipes in use, or null.
  RecipePack? get recipePack => recipes?.recipes;
}

/// Loads, stores and removes private packs on this device.
class PrivateDataController extends Notifier<PrivateData> {
  @override
  PrivateData build() {
    final stored = ref.watch(userRecordsProvider).load(privateDataRecord) ?? const StoredPrivatePacks();
    final bundled = ref.watch(bundledPrivatePacksProvider).value ?? const [];
    PrivatePack? firstBundled(bool prices) {
      for (final p in bundled) {
        if (p.isPrices == prices) return p;
      }
      return null;
    }

    return PrivateData(prices: stored.prices ?? firstBundled(true), recipes: stored.recipes ?? firstBundled(false));
  }

  StoredPrivatePacks get _stored => ref.read(userRecordsProvider).load(privateDataRecord) ?? const StoredPrivatePacks();

  /// Checks [text] and keeps it on this device. Returns the pack; throws
  /// [FormatException] with a sentence the screen can show.
  Future<PrivatePack> loadFile(String text) async {
    // The preview build keeps no private packs (data/preview_build.dart);
    // Me hides the row there, and this refuses anyway.
    if (previewBuild) throw const FormatException('The preview does not keep private data files.');
    final pack = parsePrivatePackText(text, loadedAt: ref.read(clockProvider)());
    final stored = _stored;
    final next = pack.isPrices
        ? StoredPrivatePacks(prices: pack, recipes: stored.recipes)
        : StoredPrivatePacks(prices: stored.prices, recipes: pack);
    final records = ref.read(userRecordsProvider);
    try {
      await records.save(privateDataRecord, next);
    } on Object catch (e) {
      // The device store can be full (the browser keeps about 5 MB for the
      // whole app). Put back what was there, so the screen never shows a
      // pack that would be gone after a restart, and say so plainly.
      debugPrint('Nouri: could not keep the private pack ($e).');
      try {
        await records.save(privateDataRecord, stored);
      } on Object catch (e) {
        debugPrint('Nouri: could not restore the private data record ($e).');
      }
      ref.invalidateSelf();
      throw const FormatException(
        'This file could not be kept on this phone (its storage may be full). Nothing was changed.',
      );
    }
    ref.invalidateSelf();
    return pack;
  }

  /// Removes the loaded pack of one kind from this device.
  Future<void> remove({required bool prices}) async {
    final stored = _stored;
    final next = prices ? StoredPrivatePacks(recipes: stored.recipes) : StoredPrivatePacks(prices: stored.prices);
    await ref.read(userRecordsProvider).save(privateDataRecord, next);
    ref.invalidateSelf();
  }
}

final privateDataProvider = NotifierProvider<PrivateDataController, PrivateData>(PrivateDataController.new);

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "14 Dec 2026".
String packDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// One line about a pack: its source and date (in Romanian with
/// [romanian]: "Prețuri · Monitorul Prețurilor · 14 decembrie 2026").
String describePack(PrivatePack pack, {bool romanian = false}) {
  if (romanian) {
    if (pack.prices case final p?) {
      return 'Prețuri · ${p.source.split(' (').first} · ${formatFullDate(p.collectedOn, romanian: true)}';
    }
    final count = pack.recipes!.recipes.length;
    final when = pack.loadedAt == null ? '' : ' · încărcate pe ${formatFullDate(pack.loadedAt!, romanian: true)}';
    return 'Rețete private · ${count == 1 ? '1 rețetă' : romanianCount(count, 'rețete')}$when';
  }
  if (pack.prices case final p?) {
    final source = p.source.split(' (').first;
    return 'Prices · $source · ${packDate(p.collectedOn)}';
  }
  final count = pack.recipes!.recipes.length;
  final when = pack.loadedAt == null ? '' : ' · loaded ${packDate(pack.loadedAt!)}';
  return 'Private recipes · $count ${count == 1 ? 'recipe' : 'recipes'}$when';
}

/// The app's own sentences about a file that cannot be loaded, in Romanian.
const _privateErrorsRo = {
  'This is the public recipe file, not a private pack. Nothing to load.':
      'Acesta e fișierul public de rețete, nu un fișier privat. Nu e nimic de încărcat.',
  'This is not a Nouri private data file (prices or private recipes).':
      'Acesta nu e un fișier de date private Nouri (prețuri sau rețete private).',
  'This file is too big to keep on the phone (over 3 MB).':
      'Acest fișier e prea mare ca să fie păstrat pe telefon (peste 3 MB).',
  'This file is not JSON, so it is not a Nouri private data file.':
      'Acest fișier nu e JSON, deci nu e un fișier de date private Nouri.',
  'This file could not be kept on this phone (its storage may be full). Nothing was changed.':
      'Acest fișier nu a putut fi păstrat pe acest telefon (spațiul poate fi plin). Nu s-a schimbat nimic.',
};

/// A load error as the sheet shows it. In Romanian, the app's own sentences
/// are translated; a check the engine reports (a missing date, an unknown
/// field) keeps its technical detail in English, said as such.
String privateErrorText(String message, {bool romanian = false}) {
  if (!romanian) return message;
  if (_privateErrorsRo[message] case final ro?) return ro;
  const prefix = 'This file could not be read: ';
  final detail = message.startsWith(prefix) ? message.substring(prefix.length) : message;
  return 'Acest fișier nu a putut fi citit (detaliu tehnic, în engleză: $detail).';
}

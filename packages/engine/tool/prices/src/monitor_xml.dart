/// Readers for the monitor's XML answers (`/pmonsvc/Retail/...`), in the
/// shape the third-party gov2-ro/monitorulpreturilor README and parsers
/// document (namespace `http://schemas.datacontract.org/2004/07/
/// pmonsvc.Models.Protos`). Elements are found by local name, so a change
/// of namespace does not silently drop everything. Nouri's own fixtures in
/// test/fixtures/monitor/ follow this shape; the live answers were never
/// seen from here (TLS), so this is a blind spot until the first live run.
library;

import 'package:xml/xml.dart';

/// A retail chain as the monitor lists it.
typedef MonitorNetwork = ({String id, String name});

/// A product category.
typedef MonitorCategory = ({int id, String name, int? parentId});

/// A catalogue product.
typedef MonitorProduct = ({int id, String name, int? categoryId});

/// An administrative unit (town or commune).
typedef MonitorUat = ({int id, String name});

/// One shelf price at one store.
typedef MonitorPrice = ({
  int storeId,
  String? networkId,
  String? networkName,
  int productId,
  int bani,
  DateTime date,
  bool promo,
  String unit,
});

XmlDocument _parse(String text) {
  // Some answers carry character references XML 1.0 forbids (control
  // characters); drop them rather than fail the whole answer.
  final cleaned = text.replaceAllMapped(RegExp(r'&#[xX]([0-9a-fA-F]{1,4});'), (m) {
    final v = int.parse(m.group(1)!, radix: 16);
    final bad = (v < 0x20 && v != 0x09 && v != 0x0A && v != 0x0D) || v == 0x7F;
    return bad ? '' : m.group(0)!;
  });
  return XmlDocument.parse(cleaned);
}

Iterable<XmlElement> _all(XmlNode node, String name) =>
    node.descendants.whereType<XmlElement>().where((e) => e.name.local == name);

XmlElement? _child(XmlElement el, String name) {
  for (final c in el.childElements) {
    if (c.name.local == name) return c;
  }
  return null;
}

String _text(XmlElement el, String name) => _child(el, name)?.innerText.trim() ?? '';

List<MonitorNetwork> parseNetworks(String xml) => [
  for (final el in _all(_parse(xml), 'RetailNetwork'))
    if (_text(el, 'Id').isNotEmpty) (id: _text(el, 'Id'), name: _text(el, 'Name')),
];

List<MonitorCategory> parseCategories(String xml) => [
  for (final el in _all(_parse(xml), 'CatalogProductCategory'))
    if (int.tryParse(_text(el, 'Id')) case final id?)
      (id: id, name: _text(el, 'Name'), parentId: int.tryParse(_text(el, 'ParentId'))),
];

List<MonitorProduct> parseProducts(String xml) => [
  for (final el in _all(_parse(xml), 'CatalogProduct'))
    if (int.tryParse(_text(el, 'Id')) case final id?)
      (
        id: id,
        name: _text(el, 'Name'),
        categoryId: switch (_child(el, 'Prodcateg')) {
          final c? => int.tryParse(_text(c, 'Id')),
          null => null,
        },
      ),
];

List<MonitorUat> parseUats(String xml) => [
  for (final el in _all(_parse(xml), 'UAT'))
    if (int.tryParse(_text(el, 'Id')) case final id?) (id: id, name: _text(el, 'Name')),
];

/// Prices per store. A product with no price, a price of 0 or no date is
/// not carried by that store and is skipped.
List<MonitorPrice> parseStorePrices(String xml) {
  final out = <MonitorPrice>[];
  for (final store in _all(_parse(xml), 'RetailStore')) {
    final storeId = int.tryParse(_text(store, 'Id'));
    if (storeId == null) continue;
    final network = _child(store, 'Retailnetwork');
    final networkId = network == null ? null : _text(network, 'Id');
    final networkName = network == null ? null : _text(network, 'Name');
    for (final p in _all(store, 'Product')) {
      final catprod = _child(p, 'Catprod');
      final productId = catprod == null ? null : int.tryParse(_text(catprod, 'Id'));
      final bani = parseBani(_text(p, 'Price'));
      final date = parseMonitorDate(_text(p, 'Pricedate'));
      if (productId == null || bani == null || bani <= 0 || date == null) continue;
      final productNetwork = _text(p, 'Networkid');
      out.add((
        storeId: storeId,
        networkId: (networkId == null || networkId.isEmpty)
            ? (productNetwork.isEmpty ? null : productNetwork)
            : networkId,
        networkName: (networkName == null || networkName.isEmpty) ? null : networkName,
        productId: productId,
        bani: bani,
        date: date,
        promo: _isPromo(_text(p, 'Promo')),
        unit: _text(p, 'Unit'),
      ));
    }
  }
  return out;
}

bool _isPromo(String value) {
  final v = value.trim().toLowerCase();
  return v.isNotEmpty && !const {'0', 'false', 'nu', 'no', 'null'}.contains(v);
}

/// "12.49", "12,49", "7" lei → bani, exactly (no floating point). Null for
/// anything else.
int? parseBani(String text) {
  final m = RegExp(r'^(\d{1,6})(?:[.,](\d{1,2}))?$').firstMatch(text.trim());
  if (m == null) return null;
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return int.parse(m.group(1)!) * 100 + int.parse(frac);
}

/// "14.12.2026 09:30", "14/12/2026" or "2026-12-14T09:30:00" → the UTC day.
DateTime? parseMonitorDate(String text) {
  final t = text.trim();
  var m = RegExp(r'^(\d{2})[./](\d{2})[./](\d{4})').firstMatch(t);
  if (m != null) return _day(int.parse(m.group(3)!), int.parse(m.group(2)!), int.parse(m.group(1)!));
  m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(t);
  if (m != null) return _day(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  return null;
}

DateTime? _day(int y, int mo, int d) {
  final date = DateTime.utc(y, mo, d);
  return date.year == y && date.month == mo && date.day == d ? date : null;
}

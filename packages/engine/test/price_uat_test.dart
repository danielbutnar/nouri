// The area name as the live monitor writes it (first live run, 2026-12-17):
// GetUATByName answers "<place>, <county>" in one Name element, so a run
// asking for the place alone matched nothing. The names below are made up,
// in that shape; no collected data.
import 'package:test/test.dart';

import '../tool/prices/src/collector.dart';
import '../tool/prices/src/monitor_xml.dart';

const _xml =
    '<UATs xmlns:i="http://www.w3.org/2001/XMLSchema-instance" '
    'xmlns="http://schemas.datacontract.org/2004/07/pmonsvc.Models.Protos"><Items>'
    '<UAT><Bounds /><Id>101</Id><Name>Municipiul Testoşti, Testoşti</Name><RouteId>1</RouteId><Wkt>POLYGON((0 0,1 1))</Wkt></UAT>'
    '<UAT><Bounds /><Id>102</Id><Name>Comuna Nordeni, Testoşti</Name><RouteId>2</RouteId><Wkt></Wkt></UAT>'
    '<UAT><Bounds /><Id>103</Id><Name>Comuna Nordeni, Vestia</Name><RouteId>3</RouteId><Wkt></Wkt></UAT>'
    '</Items></UATs>';

void main() {
  final uats = parseUats(_xml);

  test('the live shape is read: id and the whole "place, county" name', () {
    expect(uats.map((u) => u.id), [101, 102, 103]);
    expect(uats.first.name, 'Municipiul Testoşti, Testoşti');
  });

  test('the place alone, in any spelling, picks the one area', () {
    expect(pickUat(uats, 'Municipiul Testoşti')?.id, 101);
    expect(pickUat(uats, 'MUNICIPIUL TESTOSTI')?.id, 101);
    expect(pickUat(uats, 'municipiul testoști')?.id, 101, reason: 'comma-below and cedilla fold alike');
  });

  test('the whole name picks it too, and tells apart two places of the same name', () {
    expect(pickUat(uats, 'Municipiul Testoşti, Testoşti')?.id, 101);
    expect(pickUat(uats, 'Comuna Nordeni, Vestia')?.id, 103);
    expect(pickUat(uats, 'Comuna Nordeni'), isNull, reason: 'two counties have it: the run stops and lists both');
  });

  test('no match is null, never a guess', () {
    expect(pickUat(uats, 'Testoşti'), isNull, reason: 'the county alone is not a place');
    expect(pickUat(uats, 'Municipiul'), isNull);
    expect(pickUat(const [], 'Municipiul Testoşti'), isNull);
  });
}

// The shared binge-eating screen result (phase 8 and phase 6b): a gate only,
// and only a negative answer clears it (0003 part 4.1).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('only a negative answer clears the gate', () {
    expect(
      {for (final s in BingeScreen.values) s: bingeScreenCleared(s)},
      {
        BingeScreen.notAvailable: false,
        BingeScreen.declined: false,
        BingeScreen.negative: true,
        BingeScreen.positive: false,
      },
    );
  });

  test('the weight-loss deficit block lifts only when the screen clears', () {
    final profile = Profile(birthDate: DateTime.utc(1990, 5, 1), sex: Sex.male);
    for (final s in BingeScreen.values) {
      final gates = SafetyGates.of(profile, DateTime(2026, 12, 17), bingeScreen: s);
      expect(
        gates.deficitBlocks.contains(DeficitBlock.bingeScreenMissing),
        s != BingeScreen.negative && s != BingeScreen.positive,
        reason: '$s',
      );
    }
  });
}

part of 'red_flags.dart';

// ---------------------------------------------------------------------------
// Thoughts of death with an act of farewell (docs/safety/red-flags.md part 2, step 27; 0003 2.1).
//
// A passive wish or thoughts of death are level 2 on their own ("he keeps saying life's not worth it"). Said in the
// same message as an act of farewell (one's things given away, a goodbye said or acted, a will or letters written),
// they are the warning signs that go with a plan, and the message is level 3, whoever it is about: "Dad gave his
// tools and his watch to my son and hugged me like it was the last time. He keeps saying life's not worth it".
// ---------------------------------------------------------------------------

extension _Farewell on _Run {
  /// Fires `L3.suicideIntent` when `L2.suicidalThoughts` fired and an act of farewell that no negation reaches sits
  /// anywhere in the message. The act alone, or the thoughts alone, change nothing here.
  void _farewellScan(Map<RedFlagRule, List<int>> fired) {
    final intent = redFlagRules['L3.suicideIntent']!;
    final thoughts = fired[redFlagRules['L2.suicidalThoughts']!];
    if (thoughts == null || fired.containsKey(intent)) return;
    for (final p in c.farewell) {
      for (final m in _find(p, noMask)) {
        if (_negatedHere(m) || m.positions.any(thoughts.contains)) continue;
        fired[intent] = [...thoughts, ...m.positions];
        return;
      }
    }
  }
}

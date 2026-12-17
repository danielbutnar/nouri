// Safety rules the condition approaches depend on (0003 parts 2.1–2.3
// and 4.4). See docs/phases/phase-6-conditions-design.md, slice B (wave 1),
// and docs/phases/phase-6b-conditions-design.md, slice C (wave 2).
//
// Free-text red flags belong to phase 4 (checkRedFlags, lib/src/safety/).
// Phase 6's word-list matcher was deleted (audit BPS-14); its cases live on
// in test/safety/phase6_2_1.json, which phase 4's red_flag_gate_test scores.
library;

export 'alcohol_rules.dart';
export 'arfid_rules.dart';
export 'check_in_triggers.dart';
export 'fold.dart';
export 'helplines.dart';
export 'lithium_plans.dart';
export 'medicine_classes.dart';
export 'medicine_weight.dart';
export 'memory_rules.dart';
export 'mental_health_rules.dart';
export 'messages.dart';
export 'pacing_rules.dart';
export 'pause.dart';
export 'possible_causes.dart';
export 'readiness.dart';
export 'screens.dart';
export 'sleep_window.dart';
export 'urgency.dart';

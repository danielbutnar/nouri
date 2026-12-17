// Safety rules the condition approaches depend on (0003 parts 2.1–2.3
// and 4.4). See docs/phases/phase-6-conditions-design.md, slice B (wave 1),
// and docs/phases/phase-6b-conditions-design.md, slice C (wave 2).
//
// free_text.dart is deliberately NOT exported: it is a phase-6 word-list
// matcher kept only for its tests and the case export to phase 4, which owns
// free-text red flags (checkRedFlags). No screen or chat may use it
// (docs/phases/phase-6-conditions.md, "Free text"); a test enforces this.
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

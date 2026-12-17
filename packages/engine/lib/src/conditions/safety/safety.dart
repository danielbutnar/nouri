// Safety rules the wave-1 condition approaches depend on (0003 parts 2.1–2.3
// and 4.4). See docs/phases/phase-6-conditions-design.md, slice B.
//
// free_text.dart is deliberately NOT exported: it is a phase-6 word-list
// matcher kept only for its tests and the case export to phase 4, which owns
// free-text red flags (checkRedFlags). No screen or chat may use it
// (docs/phases/phase-6-conditions.md, "Free text"); a test enforces this.
library;

export 'alcohol_rules.dart';
export 'check_in_triggers.dart';
export 'fold.dart';
export 'helplines.dart';
export 'medicine_classes.dart';
export 'mental_health_rules.dart';
export 'messages.dart';
export 'pause.dart';
export 'readiness.dart';
export 'screens.dart';
export 'urgency.dart';

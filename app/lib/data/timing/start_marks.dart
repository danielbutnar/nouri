// Marks on the start-up timeline, so the cold start can be measured in a
// release build (phase 3 review finding 24; tool/cold_start.mjs): on the
// web a `performance.mark` (invisible, read by the measuring script), no-op
// elsewhere. Nothing is logged or sent anywhere.
export 'start_marks_stub.dart' if (dart.library.js_interop) 'start_marks_web.dart';

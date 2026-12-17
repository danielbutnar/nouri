// Picks a text file the person chooses: an <input type=file> in the
// browser (the iPhone PWA: Files, iCloud Drive, Downloads), nothing
// elsewhere yet (native builds are not shipped; 0001).
export 'file_picker_stub.dart' if (dart.library.js_interop) 'file_picker_web.dart';

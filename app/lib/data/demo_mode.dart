// Which content a build shows. The family build (the GitHub Pages site the
// family uses) shows only what is true for the person who set Nouri up. The
// demo build (`--dart-define=NOURI_DEMO=true`: the local web walk and
// design reviews) also shows mockup A's demo content: the household of
// three (Ana, Mihai), the typed chat with its suggested messages, and the
// red-flag demo link.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True only in a build made with `--dart-define=NOURI_DEMO=true`.
const demoBuild = bool.fromEnvironment('NOURI_DEMO');

/// Whether mockup A's demo content shows (see the file comment). Tests
/// choose it through their overrides; the app reads [demoBuild].
final demoContentProvider = Provider<bool>((ref) => demoBuild);

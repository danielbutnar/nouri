// The preview build: the family build with the features still being
// checked switched on by their own flags (NOURI_CONDITIONS, NOURI_CUT_DOWN),
// so Daniel can try them. GitHub Pages serves it at /nouri/preview/, next
// to the family app at /nouri/ (.github/workflows/pages.yml).
//
// - Every screen carries a thin "Preview: features still being checked"
//   banner (shell/preview_banner.dart), so it is never taken for the app.
// - It keeps its records under its own prefix ([previewKeyPrefix]): both
//   sites share one origin (danielbutnar.github.io) and so one browser
//   storage, and the family app must never read, export or delete the
//   preview's records, nor the preview the family app's.
// - Nothing else changes: every 0003 safety gate stands as in the family
//   build, and the flags only make features available as each feature's
//   own rules allow (consent, self-report, gates). It carries only the
//   approaches whose safety rules are at least written in the engine
//   (engine inPreview), and no private price or recipe packs: its browser
//   storage quota is shared with the family app's on the same site.
//
// Daniel's typed decision (2026-12-17, docs/directions.md; note under 0003
// part 2.3): a marked, unlisted, noindex test build for him, not a release.
//
// In the family build [previewBuild] is false and all of this compiles away.

/// True only in a build made with `--dart-define=NOURI_PREVIEW=true`.
const previewBuild = bool.fromEnvironment('NOURI_PREVIEW');

/// The preview's record prefix. It does not start with the family app's
/// `nouri.`, so neither app's "starts with" sees the other's records.
const previewKeyPrefix = 'nouriPreview.';

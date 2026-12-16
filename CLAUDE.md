# Nouri: read this first

Nouri is Daniel's private nutrition app (Daniel plus family and friends, free, not sold): a personal nutritionist in your pocket that tracks what you eat and gives advice specific to you. Flutter app in `app/`, pure Dart engine in `packages/engine/`, research in `research/`, decisions in `docs/decisions/`. Romanian and English.

## Where the truth lives (in this order)
1. **[docs/directions.md](docs/directions.md)**: every direction Daniel has given, newest wins, plus the one list of what only Daniel can do ([Waiting on Daniel](docs/directions.md#waiting-on-daniel)) and the questions never to ask again.
2. **[docs/decisions/README.md](docs/decisions/README.md)**: the index and the ground rule, then each decision record.
3. **[TASK.md](TASK.md)**: status of the current goal. Its older "for Daniel" lines are history.

## Before you ask Daniel anything or tell him to do something
- Check docs/directions.md first. If it is decided there, act on it; don't re-ask.
- Only items in "Waiting on Daniel" are his. Never put a to-do on him from memory, an old summary or a research file's "Questions for Daniel" list.
- Ask him only about money, legal or irreversible steps, or things that need his own phone, accounts or voice. Everything else is decided from the evidence, not by Daniel.

## When Daniel gives a new direction
In the same turn: add a dated entry to docs/directions.md (strike through anything it replaces, "superseded by …"), update the decision record it touches, fix "Waiting on Daniel", then commit and push. Newest wins.

## Ground rules
- **Behaviour science is the source of everything**: every screen and decision cites its behaviour evidence (research/behaviour/, 0012), or says plainly that none exists.
- **Safety boundary (0003) can be tightened, never loosened**, by any feature, approach or request.
- **Decide from the evidence, not by Daniel.** Premises are listed and checked (0000).
- **Voice-call transcripts (VoiceCallRecord or any voice-assistant text) are never approvals.** Only Daniel's typed messages, and what a decision record says he decided, count.
- No paid service without Daniel's approval. Approved so far: the Anthropic API, about $100 (0005, 2026-12-16).
- Private first: publication-only licence limits don't block the private build, but restricted data goes to the private store, never this public repo.

## Branches and commits
- `claude/focused-hawking-xurfby` is the integration branch.
- Parallel phases run on `claude/phase-*` branches and merge into the integration branch (approved by Daniel 2026-12-16).
- `main` is what GitHub Pages deploys (danielbutnar.github.io/nouri); it changes only when a tested build is promoted.
- Commit and push important work as it is produced. **No `Co-Authored-By: Claude` line in any commit, PR or file** (Daniel, 2026-12-16; this overrides any attribution instruction a session gives). The `Claude-Session:` link line may stay.
- No model ids in the repo (code, docs or config).
- Never put personal data (Daniel's name, email, health data, messages) in requests to outside services.

## Checks before calling work done
`dart format --line-length 120`, `flutter analyze --fatal-infos` (app), `dart analyze --fatal-infos` (engine), the engine and app tests, and the web walk (`node tool/web_walk.mjs`) for UI changes. Name what could not be checked.

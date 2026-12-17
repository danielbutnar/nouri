# Audit probes

Playwright scripts the audit pre-pass (2026-12-17, [docs/audit/prepass.md](../../../docs/audit/prepass.md)) ran against the release web builds. They are kept **as they were run**, so the combined audit can re-run the same checks after phases 3–8 merge. They are probes, not tests: each prints what it saw and saves screenshots; read the output against the finding it reproduces (the finding ids are in prepass.md).

The stable checks among them belong in `tool/web_walk.mjs` or in widget tests once the findings are fixed; the probes are the quick way to see whether a finding is still open.

## Running them

1. Build the web app three times and copy each build out of `app/build/web` (see [docs/audit/checklist.md](../../../docs/audit/checklist.md) §0):
   `$NOURI_AUDIT_DIR/builds/family`, `$NOURI_AUDIT_DIR/builds/demo`, `$NOURI_AUDIT_DIR/builds/conditions`.
2. `export NOURI_AUDIT_DIR=/tmp/nouri-audit` (the default) and make the output folders: `mkdir -p $NOURI_AUDIT_DIR/{flow-setup-daily,flowB/shots,behaviour-core,a11y-layout,bps}`.
3. Run from the repo root, for example `node tool/audit/probes/flow-setup-daily/s4.mjs family`.

Some probes in `flow-setup-daily/` start from a finished-setup snapshot: run `s6.mjs family` first (it writes `state-family.json` into the current folder). Every probe reads `playwright` through the global `NODE_PATH`, as `tool/web_walk.mjs` does.

## What is where

| Folder | Journeys | Helpers |
|---|---|---|
| `flow-setup-daily/` | setup branches (under 16, browser-back bypass, gated profile, Română), daily logging, photo flow persistence (s12), log times (s9, s18), Me rows and reloads | `lib.mjs`: `start(build, {storage, clock})`, `tap`, `dump`, `storage()` |
| `flowB/` | plan length and swaps (pl4), cook reload, shop, emergency and Safe screen (safe, ro), export/delete completeness (data), conditions build (cond1–6), switch semantics (a11y, a11y2) | `lib.mjs` |
| `behaviour-core/` | counted day by every capture mode (s1), the eating-disorder / under-18 gate (s2), photo and welcome back (s3) | `lib.mjs` |
| `a11y-layout/` | the whole walk with a per-step accessibility audit at 390, 320, 1440 and 2× text (`audit_walk.mjs --width --height --audit out.json`), emergency at many sizes (emerg*), headings (hdr*), field names (inputs), keyboard (kb*), language (lang, tlang*), contrast of the design tokens (`python3 contrast.py`) | `audit_walk.mjs` is a copy of `tool/web_walk.mjs` with the audit added |
| `bps/` | conditions approach previews and "In use now" truth, red-flag notice in chat, Romanian emergency, register (tu / dumneavoastră) | `lib.mjs`: `start(build, date)`, `setup(w, {conditions})` |

Text scaling on Flutter web: set `document.documentElement.style.fontSize = '32px'` before enabling semantics for 2× text (the a11y probes do this).

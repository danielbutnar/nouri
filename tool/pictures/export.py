#!/usr/bin/env python3
"""Export every drawing in tool/pictures/ to the app: WebP at 1x and 2x, and the Dart index (phase 3c).

    python3 tool/pictures/export.py [id ...]      (from the repo root; no ids: all)

1. Builds each dishes/<recipe-id>.py and groceries/<shop-class-id>.py to SVG in a temporary folder, with its focal
   point (a module may set FOCAL = (x, y) as fractions; default the centre).
2. Runs tool/pictures/export.mjs, which rasterises with Chromium (the engine that drew the accepted mockup) into
   app/assets/pictures/dish/ and app/assets/pictures/shop/ (2.0x/ variants beside them) and writes
   app/lib/design/drawn_pictures.g.dart from every WebP present (so a partial export keeps the others).

Sizes (phase 3c budget, docs/phases/phase-3c-pictures.md): dishes 400 px at quality 0.75 and 800 px at 0.72;
groceries 200 px at 0.86 and 400 px at 0.75. No 3x: on a 3x screen Flutter uses the 2x file.
"""

from __future__ import annotations

import json
import pathlib
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

from build import load  # noqa: E402


def main() -> None:
    wanted = set(sys.argv[1:])
    entries = []
    with tempfile.TemporaryDirectory() as tmp:
        for kind, folder in (('dish', 'dishes'), ('shop', 'groceries')):
            for path in sorted((HERE / folder).glob('*.py')):
                if wanted and path.stem not in wanted:
                    continue
                mod = load(path)
                svg = pathlib.Path(tmp) / f'{kind}-{path.stem}.svg'
                svg.write_text(mod.draw(), encoding='utf-8')
                fx, fy = getattr(mod, 'FOCAL', (0.5, 0.5))
                entries.append({'id': path.stem, 'kind': kind, 'svg': str(svg), 'focal': [fx, fy]})
        manifest = pathlib.Path(tmp) / 'manifest.json'
        manifest.write_text(json.dumps(entries), encoding='utf-8')
        subprocess.run(['node', str(HERE / 'export.mjs'), str(manifest), str(ROOT)], check=True)


if __name__ == '__main__':
    main()

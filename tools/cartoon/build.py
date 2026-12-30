#!/usr/bin/env python3
"""Draws the cartoon art and writes it to assets/cartoon.

usage: python3 tools/cartoon/build.py [name ...]     (needs node with playwright)
Give sheet names to rebuild only those. Sheets keep the pixel art's names and
frame layout, so Pix picks them up without further changes.
"""
import json, pathlib, subprocess, sys, tempfile
import lib, birds, enemies, props, icons, maps  # noqa: F401  (importing draws the sheets)

here = pathlib.Path(__file__).resolve().parent
out = here.parent.parent / 'assets' / 'cartoon'
out.mkdir(parents=True, exist_ok=True)
want = {k: v for k, v in lib.SHEETS.items() if not sys.argv[1:] or k in sys.argv[1:]}
with tempfile.NamedTemporaryFile('w', suffix='.json', delete=False) as f:
    json.dump(want, f)
subprocess.run(['node', str(here / 'render.js'), f.name, str(out)], check=True)
print(len(want), 'sheets')

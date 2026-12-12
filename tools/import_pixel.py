#!/usr/bin/env python3
"""Copy pixel sheets from the art pipeline into the game and register them in Pix.SHEETS.

usage: tools/import_pixel.py SRC_DIR DEST_SUBDIR
SRC_DIR has sheets/*.png and grids/*.txt (first line: "# name: N frames, WxH, MS ms ...").
"""
import re, shutil, sys, pathlib
src, sub = pathlib.Path(sys.argv[1]), sys.argv[2]
root = pathlib.Path(__file__).resolve().parent.parent
dest = root / "assets" / "pixel" / sub
dest.mkdir(parents=True, exist_ok=True)
pix = root / "scripts" / "autoload" / "pix.gd"
s = pix.read_text()
added = []
for g in sorted((src / "grids").glob("*.txt")):
    m = re.match(r"# (\w+): (\d+) frames?, (\d+)x(\d+), (\d+) ms", g.read_text().splitlines()[0])
    if not m:
        continue
    name, frames, w, h, ms = m.groups()
    png = src / "sheets" / f"{name}.png"
    if not png.exists():
        continue
    shutil.copy(png, dest / png.name)
    if f'\t"{name}": [' in s:
        continue
    line = f'\t"{name}": ["res://assets/pixel/{sub}/{name}.png", {frames}, {w}, {h}, {max(int(ms), 100)}],\n'
    i = s.index('\t"zip_idle"')
    s = s[:i] + line + s[i:]
    added.append(name)
pix.write_text(s)
print("added", len(added), added)

#!/usr/bin/env python3
"""Sets Godot's import options for assets/cartoon: small lossy textures, with mipmaps
for everything but the skies. Run after new sheets have been imported once, then import again."""
import pathlib, re
root = pathlib.Path(__file__).resolve().parent.parent.parent
for f in (root / 'assets' / 'cartoon').glob('*.png.import'):
    s = f.read_text()
    sky = f.name.startswith('bg_')
    for k, v in (('compress/mode', 1), ('compress/lossy_quality', .7 if sky else .75), ('mipmaps/generate', 'false' if sky else 'true')):
        s = re.sub(rf'^{re.escape(k)}=.*$', f'{k}={v}', s, flags=re.M)
    f.write_text(s)

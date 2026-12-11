#!/usr/bin/env bash
# Rebuilds templates/web_slim_release.zip: a 2D-only, size-optimized Godot 4.8
# web export template (about 5.6 MB gzipped instead of about 9.5 MB).
# Needs ~10 minutes on 4 cores. Usage: tools/build_web_template.sh /some/work/dir
set -e
WORK=${1:-/tmp/godot-web-build}
mkdir -p "$WORK" && cd "$WORK"
[ -d godot ] || git clone --depth 1 --branch 4.8-stable https://github.com/godotengine/godot.git
[ -d emsdk ] || git clone --depth 1 https://github.com/emscripten-core/emsdk.git
(cd emsdk && ./emsdk install 6.0.12 && ./emsdk activate 6.0.12)
source emsdk/emsdk_env.sh
pip install scons zstandard
cp "$(dirname "$0")/web_template_custom.py" godot/custom.py
cd godot && scons platform=web target=template_release profile=custom.py -j"$(nproc)"
echo "Built: $WORK/godot/bin/godot.web.template_release.wasm32.nothreads.zip"

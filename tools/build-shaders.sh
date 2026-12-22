#!/usr/bin/env bash
# Compiles the shaders of qml/Kante (*.frag) into *.frag.qsb with Qt's qsb; the .qsb files are
# committed, as apps copy qml/Kante as files. Skips with a note without qsb.
set -euo pipefail
cd "$(dirname "$0")/../qml/Kante"
QSB=""
for c in /usr/lib/qt6/bin/qsb qsb6 qsb; do
    if command -v "$c" >/dev/null 2>&1; then QSB=$(command -v "$c"); break; fi
done
if [ -z "$QSB" ]; then
    echo "build-shaders: qsb not found, the committed .qsb files stay"
    exit 0
fi
for f in *.frag; do
    "$QSB" --glsl "100es,120,150" --hlsl 50 --msl 12 -o "$f.qsb" "$f"
done

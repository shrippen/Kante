#!/usr/bin/env bash
# Kante's German words: brings qml/Kante/i18n/kante_de.ts up to the qsTr() texts with Qt's lupdate
# (new ones come in unfinished, tools/check-words.py fails on them) and compiles kante_de.qm with
# lrelease; both are committed, as apps copy qml/Kante as files. Skips with a note without them.
set -euo pipefail
cd "$(dirname "$0")/../qml"
find_tool() {
    for c in "/usr/lib/qt6/bin/$1" "$1-qt6" "$1"; do
        if command -v "$c" >/dev/null 2>&1; then command -v "$c"; return; fi
    done
}
LUPDATE=$(find_tool lupdate)
LRELEASE=$(find_tool lrelease)
if [ -z "$LUPDATE" ] || [ -z "$LRELEASE" ]; then
    echo "build-words: lupdate or lrelease not found, the committed .ts and .qm stay"
    exit 0
fi
TS=Kante/i18n/kante_de.ts
# No line numbers: an edit above a text would change the .ts.
"$LUPDATE" Kante/*.qml KantePlasma/*.qml -no-obsolete -locations none \
    -source-language en_US -target-language de_DE -ts "$TS"
"$LRELEASE" "$TS" -qm "${TS%.ts}.qm"

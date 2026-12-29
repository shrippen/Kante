#!/usr/bin/env bash
# Loads the Kante QML module and runs its tests (qml/tests) offscreen.
# Needs qmltestrunner (qt6-declarative) and Kirigami. Skips with a note if missing.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tools/check-words.py
python3 tools/check-plain-text.py
tools/check-plain-text.test.sh
RUNNER=""
for c in /usr/lib/qt6/bin/qmltestrunner qmltestrunner-qt6 qmltestrunner; do
    if command -v "$c" >/dev/null 2>&1; then RUNNER=$(command -v "$c"); break; fi
done
if [ -z "$RUNNER" ]; then
    echo "check-qml: qmltestrunner not found, skipped"
    exit 0
fi
# A zone with summer time, also on CI runners (UTC): the calendar tests cross its changes.
export TZ="${TZ:-Europe/Berlin}"
QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}" "$RUNNER" -import qml -input qml/tests 2>&1 \
    | grep -E "^(FAIL|PASS|Totals|QWARN|QDEBUG)|qml:|Error" | grep -vE "^PASS" || true
QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}" "$RUNNER" -import qml -input qml/tests >/dev/null 2>&1
# What a style draws of a text differs by style: this test runs in each.
for style in Basic Fusion Material; do
    echo "Style $style:"
    QT_QUICK_CONTROLS_STYLE=$style QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}" "$RUNNER" -import qml \
        -input qml/tests/tst_kante_plaintext.qml 2>&1 | grep -E "^(FAIL|Totals)|^ "
done
# The desktop's style turns combo and spin boxes by the wheel unless they say no: there.
if [ -d "${RUNNER%/bin/*}/qml/org/kde/desktop" ]; then
    echo "Style org.kde.desktop:"
    QT_QUICK_CONTROLS_STYLE=org.kde.desktop QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}" "$RUNNER" -import qml \
        -input qml/tests/tst_kante_wheel.qml 2>&1 | grep -E "^(FAIL|Totals)|^ "
else
    echo "check-qml: style org.kde.desktop not found, wheel test only in the default style"
fi
# The German words: their own run, as the translation holds for a whole process.
QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}" "$RUNNER" -import qml -input qml/tests-de \
    -translation qml/Kante/i18n/kante_de.qm 2>&1 | grep -E "^(FAIL|Totals)|^ "

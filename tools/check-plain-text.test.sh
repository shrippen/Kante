#!/usr/bin/env bash
# Every line of this example lets the platform read markup in a text; tools/check-plain-text.py
# has to name each of them. tools/check-qml.sh runs it.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/Kante"
cat > "$work/Kante/Bad.qml" <<'QML'
Text { text: a }
Controls.Label { text: a }
Kirigami.Heading { text: a }
ToolTip { text: a }
QQC2.ToolTip { visible: true; text: a }
QQC2.Button { text: a }
QQC2.CheckBox { text: a }
QQC2.ItemDelegate { text: a }
KanteText { textFormat: Text.StyledText; text: a }
Item { ToolTip.text: a }
QML
# One guard does not cover a second control in the same file.
cat > "$work/Kante/Half.qml" <<'QML'
QQC2.TextField { id: f; KantePlatformText { owner: f } }
QQC2.Button { text: a }
QML
report=$(python3 tools/check-plain-text.py "$work" || true)
if [[ "$report" != *Half.qml* ]]; then
    echo "check-plain-text.test: one guard passes for two controls"
    exit 1
fi
found=$(grep -o 'Bad.qml:[0-9]*' <<<"$report" | cut -d: -f2 | sort -nu | tr '\n' ' ')
want=$(seq -s ' ' "$(wc -l < "$work/Kante/Bad.qml")")
if [ "$found" != "$want " ]; then
    echo "check-plain-text.test: found lines $found, not $want"
    exit 1
fi
echo "check-plain-text.test: ok"

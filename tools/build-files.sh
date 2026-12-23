#!/usr/bin/env bash
# Writes every generated file that is checked in, from its source (steps 0 to 3 of build.sh, and
# the kit's template). CI runs it and fails when a file changes: then ./build.sh was forgotten.
# Without qsb the compiled shaders stay as they are, so CI does not see a stale one.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=docs/v1
mkdir -p "$OUT"
python3 tools/build-variables.py
# The order counts: a later rule wins over an earlier one of the same weight
SHEETS=(landing controls motion data app start kante-light talk kante-gold phone wall practice media)
python3 tools/build-css.py "$OUT/shrippen.css" tokens/variables.css css/base.css $(printf "css/%s.css " "${SHEETS[@]}")
cat js/shrippen.js js/shrippen-motion.js > "$OUT/shrippen.js"
# Vector maps: kante-map.js and the map libraries it loads on first use (map/)
cp js/kante-map.js "$OUT/kante-map.js"
# Wall display transitions (Kante.wall)
cp js/kante-wall.js "$OUT/kante-wall.js"
rm -rf "$OUT/map" "$OUT/fonts"      # a source that is gone leaves no copy
mkdir -p "$OUT/map"
cp js/map/* "$OUT/map/"
# Offline fonts: fonts.css plus the font files next to it (opt-in, apps that must work without Google Fonts)
mkdir -p "$OUT/fonts"
cp fonts/*.ttf fonts/*.woff2 fonts/OFL.txt "$OUT/fonts/"
cp css/fonts.css "$OUT/fonts.css"
echo "built $OUT/shrippen.css ($(wc -c < "$OUT/shrippen.css") bytes), shrippen.js"
python3 tools/build-qml.py
tools/build-shaders.sh
tools/build-words.sh
python3 tools/build-knust.py
cp "$OUT/knust-palette.css" kimai/knust/Resources/public/css/knust-palette.css
kimai/kit/bin/build-assets.sh >/dev/null

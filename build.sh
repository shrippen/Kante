#!/usr/bin/env bash
# Builds everything in Kante: the design system, Knust and the Kimai plugin kit.
#   0. tokens/variables.css: tokens/variables.src.css with the colours from tokens/palette.json (tools/build-variables.py)
#   1. Kante for the web: docs/v1/shrippen.css (without comments, tools/build-css.py), shrippen.js, kante-map.js and map/, kante-wall.js, fonts.css and fonts/
#      -> shrippen.github.io copies docs/v1/ (its build.sh), served at https://shrippen.github.io/v1/
#   2. Kante for apps: qml/Kante/KantePalette.qml, tokens/palette.qml and the bundled fonts,
#      generated from tokens/palette.json (tools/build-qml.py); the shaders qml/Kante/*.frag.qsb from
#      their .frag files when qsb is installed (tools/build-shaders.sh)
#   3. Knust palette: docs/v1/knust-palette.css (--shr-* for the Kimai theme), copied unchanged
#      into kimai/knust/Resources/public/css/ (tools/build-knust.py)
#   4. Token check: no raw colours or fonts outside tokens/, variables.css is current with palette.json
#      (tools/check-tokens.py); endless animations on the compositor only (tools/check-motion.py); the landing pages' release lists (tools/check-changes.py); the structure limits (tools/structure-check.py); Knust's palette check (kimai/knust/bin/check-palette.sh), Knust test (kimai/knust/tests/assets.php)
#   5. QML module test: qml/tests, if qmltestrunner is installed (tools/check-qml.sh)
#   6. Kimai plugin kit: assets.html.twig from kit.css and kit/js, self test (kimai/kit/bin/lint.sh)
#   7. Knust plugin zip: dist/KnustBundle-<version>.zip from the committed files (tools/knust-zip.sh, checked by tools/knust-zip.test.sh)
#   8. Claude Design upload: ds-bundle/ (.design-sync/make-bundle.py, gitignored)
#   9. Specimen: tools/specimen.html in dark, Leinen, Kante Light and Gold -> dist/specimen/
#      (tools/shoot-specimen.py; skipped when $KANTE_PY has no Playwright)
#  10. Cut corner: computed clip-path of tools/clip-fixture.html against tools/clip-expected.json
#      (tools/check-clip.py; skipped when $KANTE_PY has no Playwright); a progress bar
#      lets a mark stand over its edges (tools/check-overhang.py); nothing sticks out of a landing
#      page from phone to laptop (tools/check-narrow.py)
#  11. Script speed: chart read-out, teleprinter and scroll meter under their budgets
#      (tools/check-js-speed.py; skipped when $KANTE_PY has no Playwright); transitions, moving and
#      with reduced motion (tools/check-transitions.py)
#  12. Busy buttons keep their focus ring above the marching stripes, in four themes
#      (tools/check-busy-focus.py; skipped when $KANTE_PY has no Playwright or Pillow)
set -euo pipefail
cd "$(dirname "$0")"
OUT=docs/v1
mkdir -p "$OUT"
python3 tools/build-variables.py
python3 tools/build-css.py "$OUT/shrippen.css" tokens/variables.css css/base.css css/components.css
cat js/shrippen.js js/shrippen-motion.js > "$OUT/shrippen.js"
# Vector maps: kante-map.js and the map libraries it loads on first use (map/)
cp js/kante-map.js "$OUT/kante-map.js"
# Wall display transitions (Kante.wall)
cp js/kante-wall.js "$OUT/kante-wall.js"
mkdir -p "$OUT/map"
cp js/map/* "$OUT/map/"
# Offline fonts: fonts.css plus the font files next to it (opt-in, apps that must work without Google Fonts)
mkdir -p "$OUT/fonts"
cp fonts/*.ttf fonts/*.woff2 fonts/OFL.txt "$OUT/fonts/"
cp css/fonts.css "$OUT/fonts.css"
echo "built $OUT/shrippen.css ($(wc -c < "$OUT/shrippen.css") bytes), shrippen.js"
python3 tools/build-qml.py
tools/build-shaders.sh
python3 tools/build-knust.py
cp "$OUT/knust-palette.css" kimai/knust/Resources/public/css/knust-palette.css
python3 tools/check-tokens.py
python3 tools/check-motion.py
python3 tools/check-changes.py
pipx run tools/structure-check.py
kimai/knust/bin/check-palette.sh
if command -v php >/dev/null; then php kimai/knust/tests/assets.php; else echo "Knust test skipped (no php)"; fi
tools/check-qml.sh
kimai/kit/bin/build-assets.sh >/dev/null
kimai/kit/bin/lint.sh
tools/knust-zip.test.sh
python3 .design-sync/make-bundle.py
# -s keeps the venv's python link: resolved, it named the system Python, without Playwright
KANTE_PY="${KANTE_PY:-$(realpath -ms ../shrippen.github.io/demo/tools/.venv/bin/python)}"
if "$KANTE_PY" -c "import playwright" 2>/dev/null; then
  "$KANTE_PY" tools/shoot-specimen.py
  "$KANTE_PY" tools/check-clip.py
  "$KANTE_PY" tools/check-overhang.py
  "$KANTE_PY" tools/check-narrow.py
  "$KANTE_PY" tools/check-js-speed.py
  "$KANTE_PY" tools/check-transitions.py
else
  echo "specimen, clip, overhang, narrow page, script speed and transition checks skipped (no Playwright in \$KANTE_PY)"
fi
if "$KANTE_PY" -c "import playwright, PIL" 2>/dev/null; then
  "$KANTE_PY" tools/check-busy-focus.py
else
  echo "busy focus check skipped (no Playwright or Pillow in \$KANTE_PY)"
fi

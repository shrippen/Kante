#!/usr/bin/env bash
# Builds everything in Kante: the design system, Knust and the Kimai plugin kit.
#   0. tokens/variables.css: tokens/variables.src.css with the colours and motion values from tokens/palette.json (tools/build-variables.py)
#   1. Kante for the web: docs/v1/shrippen.css (without comments, tools/build-css.py), shrippen.js, kante-map.js and map/, kante-wall.js, fonts.css and fonts/
#      -> shrippen.github.io copies docs/v1/ (its build.sh), served at https://shrippen.github.io/v1/
#   2. Kante for apps: qml/Kante/KantePalette.qml, tokens/palette.qml and the bundled fonts,
#      generated from tokens/palette.json (tools/build-qml.py); the shaders qml/Kante/*.frag.qsb from
#      their .frag files when qsb is installed (tools/build-shaders.sh); the German words
#      qml/Kante/i18n/kante_de.ts and .qm when lupdate and lrelease are (tools/build-words.sh)
#   3. Knust palette: docs/v1/knust-palette.css (--shr-* for the Kimai theme), copied unchanged
#      into kimai/knust/Resources/public/css/ (tools/build-knust.py)
#   4. Token check: no raw colours or fonts outside tokens/, variables.css is current with palette.json
#      (tools/check-tokens.py); endless animations on the compositor only (tools/check-motion.py); the landing pages' release lists (tools/check-changes.py); the structure limits (tools/structure-check.py); Knust's palette check (kimai/knust/bin/check-palette.sh), Knust test (kimai/knust/tests/assets.php)
#   5. Built-in texts: English, in qsTr(), with German words (tools/check-words.py); texts shown as they are
#      (tools/check-plain-text.py); QML module
#      test: qml/tests, and qml/tests-de with kante_de.qm, if qmltestrunner is installed
#      (tools/check-qml.sh)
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
#      with reduced motion (tools/check-transitions.py); one action per behaviour of the script
#      (tools/check-behaviour.py)
#  12. Busy buttons keep their focus ring above the marching stripes, in four themes
#      (tools/check-busy-focus.py; skipped when $KANTE_PY has no Playwright or Pillow)
#
# The last lines name what did not run, e.g. without Playwright, PHP, Node or qmltestrunner.
set -euo pipefail
cd "$(dirname "$0")"
missing=()
tools/build-files.sh
python3 tools/check-tokens.py
python3 tools/check-motion.py
python3 tools/check-changes.py
pipx run tools/structure-check.py
kimai/knust/bin/check-palette.sh
if command -v php >/dev/null; then php kimai/knust/tests/assets.php; else missing+=("Knust test (no php)"); fi
tools/check-qml.sh
command -v /usr/lib/qt6/bin/qmltestrunner qmltestrunner-qt6 qmltestrunner >/dev/null || missing+=("QML tests (no qmltestrunner)")
kimai/kit/bin/lint.sh
command -v node >/dev/null || missing+=("Kimai kit scripts (no node)")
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
  "$KANTE_PY" tools/check-behaviour.py
else
  missing+=("specimen, clip, overhang, narrow page, script speed, transition and behaviour checks (no Playwright in \$KANTE_PY)")
fi
if "$KANTE_PY" -c "import playwright, PIL" 2>/dev/null; then
  "$KANTE_PY" tools/check-busy-focus.py
else
  missing+=("busy focus check (no Playwright or Pillow in \$KANTE_PY)")
fi
for check in "${missing[@]}"; do echo "NOT CHECKED: $check"; done

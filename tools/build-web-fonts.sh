#!/usr/bin/env bash
# Packs the offline fonts for the web: fonts/*.ttf -> fonts/*.woff2, the files css/fonts.css loads first.
# Run by hand when a .ttf changes; the results are committed, build.sh only copies them.
# JetBrains Mono keeps every glyph. Rajdhani leaves out Devanagari, three quarters of its size:
# no shrippen page uses it. The .ttf is the fallback only for an app that lacks the .woff2 file,
# not for a missing character.
# Usage: tools/build-web-fonts.sh   (needs pipx)
set -euo pipefail
cd "$(dirname "$0")/../fonts"
DEVANAGARI_FREE="U+0000-08FF,U+0980-1CCF,U+1D00-200B,U+200E-A8DF,U+A900-FFFF"

# pack <name> <code points>
pack() {
  pipx run --spec 'fonttools[woff]' pyftsubset "$1.ttf" --unicodes="$2" --layout-features='*' \
    --flavor=woff2 --output-file="$1.woff2"
  echo "$1: $(wc -c < "$1.ttf") -> $(wc -c < "$1.woff2") bytes"
}

for weight in 600 700; do pack "Rajdhani-$weight" "$DEVANAGARI_FREE"; done
for weight in 400 500; do pack "JetBrainsMono-$weight" '*'; done

#!/usr/bin/env python3
"""Checks that a busy button keeps its focus ring above its marching stripes.

The stripes run on a ::before below the content (tools/check-motion.py); the ring is the
button's inset box-shadow, which a child with a negative z-index covers. Each busy button
variant is focused with the keyboard in four themes and the pixel just inside its left border,
halfway down, must have the focus colour (within a small tolerance).

Usage: python3 tools/check-busy-focus.py [--css path/to/shrippen.css]
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 on a miss.
"""
import argparse
import sys
from io import BytesIO
from pathlib import Path

from PIL import Image

from playwright.sync_api import sync_playwright

KANTE = Path(__file__).resolve().parent.parent
DEFAULT_CSS = "docs/v1/shrippen.css"
VARIANTS = {"dark": (None, None), "leinen": ("light", None), "kante-light": (None, "light"), "gold": ("dark", "gold")}
BUTTONS = ("btn btn-accent", "btn btn-outline", "btn btn-ghost")
# Per channel, of 0..255: anti-aliasing at the ring's edge
TOLERANCE = 40

PAGE = """<!doctype html><html><head><style>{css}</style></head><body style="padding:20px">
<button class="{cls} is-busy" style="width:200px">Busy</button></body></html>"""

# The colour the ring's outer line has, read from the computed box-shadow
RING = """() => { const b = document.querySelector('button'); const s = getComputedStyle(b).boxShadow;
  const m = s.match(/rgba?\\([^)]*\\)/); return m ? m[0] : '' }"""


def rgb(css_color):
    """'rgb(1, 2, 3)' or 'rgba(1, 2, 3, 1)' -> (1, 2, 3)."""
    return tuple(int(float(v)) for v in css_color[css_color.index("(") + 1:-1].split(",")[:3])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--css", default=DEFAULT_CSS)
    css = (KANTE / ap.parse_args().css).read_text()
    bad = []
    with sync_playwright() as p:
        browser = p.chromium.launch()
        for variant, (theme, kante) in VARIANTS.items():
            for cls in BUTTONS:
                page = browser.new_page(reduced_motion="no-preference")
                page.set_content(PAGE.format(css=css, cls=cls))
                page.evaluate(f"""() => {{ const r = document.documentElement;
                  {'r.dataset.theme = "' + theme + '";' if theme else ''} {'r.dataset.kante = "' + kante + '";' if kante else ''} }}""")
                page.keyboard.press("Tab")
                page.evaluate("document.getAnimations().forEach(a => a.pause())")
                want = rgb(page.evaluate(RING) or "rgb(0, 0, 0)")
                box = page.locator("button").bounding_box()
                border = page.evaluate("parseFloat(getComputedStyle(document.querySelector('button')).borderLeftWidth)")
                shot = page.screenshot(clip={"x": box["x"] + border, "y": box["y"] + box["height"] / 2, "width": 4, "height": 1})
                page.close()
                got = Image.open(BytesIO(shot)).convert("RGB").getpixel((1, 0))
                if max(abs(a - b) for a, b in zip(got, want)) > TOLERANCE:
                    bad.append(f"{variant} .{cls.replace(' ', '.')}.is-busy: focus ring {want}, drawn {got}")
        browser.close()
    for line in bad:
        print("check-busy-focus: " + line)
    if bad:
        return 1
    print(f"check-busy-focus ok ({len(VARIANTS) * len(BUTTONS)} busy buttons)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

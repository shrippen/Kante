#!/usr/bin/env python3
"""Checks that a progress bar lets a mark stand over its edges.

Projects lay marks over a bar (Andon's target mark reaches 3 px above and below it). Only
the indeterminate bar clips, for its moving stripes; a plain bar must not, or the mark is cut
to the bar and vanishes at 100 %.

Usage: python3 tools/check-overhang.py [--css path/to/shrippen.css]
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 on a failure.
"""
import argparse
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

KANTE = Path(__file__).resolve().parent.parent
DEFAULT_CSS = "docs/v1/shrippen.css"

# A bar at 100 % with a mark at its end, reaching 3 px over the bar.
PAGE = """<!doctype html><html><head><link rel="stylesheet" href="{css}"></head><body>
<div class="progress-bar" id="plain" style="width:200px;margin:20px">
  <i style="--p:100%"></i><b id="mark" style="position:absolute;left:calc(100% - 2px);top:-3px;bottom:-3px;width:2px;background:red"></b>
</div>
<div class="progress-bar is-indeterminate" id="busy" style="width:200px;margin:20px"></div>
</body></html>"""

# What is drawn 2 px above the plain bar where the mark stands: the mark itself.
PROBE = """() => { const bar = document.getElementById('plain').getBoundingClientRect();
  return { plain: getComputedStyle(document.getElementById('plain')).overflow,
           busy: getComputedStyle(document.getElementById('busy')).overflow,
           above: document.elementFromPoint(bar.right - 1, bar.top - 2)?.id || '' }; }"""


def main():
    args = argparse.ArgumentParser()
    args.add_argument("--css", default=DEFAULT_CSS)
    css = (KANTE / args.parse_args().css).resolve().as_uri()

    page_file = KANTE / "dist" / "overhang.html"
    page_file.parent.mkdir(exist_ok=True)
    page_file.write_text(PAGE.format(css=css))

    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page()
        page.goto(page_file.as_uri())
        got = page.evaluate(PROBE)
        browser.close()

    failed = []
    if got["plain"] != "visible" or got["above"] != "mark":
        failed.append(f"plain bar clips its mark: overflow {got['plain']}, above the bar: {got['above'] or 'nothing'}")
    if got["busy"] != "hidden":
        failed.append(f"indeterminate bar does not clip its stripes: overflow {got['busy']}")
    for f in failed:
        print("check-overhang:", f)
    if failed:
        sys.exit(1)
    print("check-overhang: ok")


if __name__ == "__main__":
    main()

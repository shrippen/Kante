#!/usr/bin/env python3
"""Checks what shrippen.js does on a page: one action per behaviour, then its result.

  - Read-out of a line chart: label, value and unit are shown as the text they are. A name
    somebody typed, such as "<img ...>", stays text and makes no element.

Usage: python3 tools/check-behaviour.py [--js path/to/shrippen.js]
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 on a miss.
"""
import argparse
import html
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

KANTE = Path(__file__).resolve().parent.parent
DEFAULT_JS = "docs/v1/shrippen.js"
MARKUP = "<img alt=x>"


def show(page, js, body):
    """A page with the body and the script."""
    page.set_content(f"<!doctype html><html><body>{body}<script>{js}</script></body></html>")


def readout(page, js):
    """The pointer over a chart whose label, value and unit all hold markup."""
    text = html.escape(MARKUP, quote=True)
    show(page, js,
         f'<div class="chart-wrap" data-readout style="position:relative;width:200px">'
         f'<svg class="chart" viewBox="0 0 100 50" width="200" height="100" data-labels="{text}|b" data-unit="{text}">'
         f'<polyline class="line s1" points="0,10 100,20" data-values="{text}|2"/></svg>'
         f'<div class="readout"></div></div>')
    page.mouse.move(12, 30)
    page.mouse.move(14, 32)
    made = page.locator(".readout img").count()
    shown = page.locator(".readout").text_content().strip()
    if made or shown != MARKUP * 3:
        return f"{made} elements made from text, shown: {shown!r}"
    return ""


CHECKS = {"read-out": readout}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--js", default=DEFAULT_JS)
    js = (KANTE / ap.parse_args().js).read_text()
    bad = []
    with sync_playwright() as p:
        browser = p.chromium.launch()
        for name, check in CHECKS.items():
            page = browser.new_page()
            miss = check(page, js)
            if miss:
                bad.append(f"{name}: {miss}")
            page.close()
        browser.close()
    for line in bad:
        print(f"check-behaviour: {line}")
    if not bad:
        print(f"check-behaviour ok ({', '.join(CHECKS)})")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Checks what shrippen.js does on a page: one action per behaviour, then its result.

  - Read-out of a line chart: label, value and unit are shown as the text they are. A name
    somebody typed, such as "<img ...>", stays text and makes no element.
  - Content policy of the landing pages and their template: Kante's script runs, a script from
    another address or written into the page does not.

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
PAGES = ("docs/index.html", "docs/knust/index.html", "templates/landing.html")
HOST = "https://shrippen.github.io/"
FOREIGN = "https://example.org/foreign.js"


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


def serve(route):
    """The checkout's own files, a foreign script, nothing from anywhere else."""
    url = route.request.url
    if url == FOREIGN:
        route.fulfill(content_type="text/javascript", body="window.foreign = true")
        return
    path = KANTE / url.removeprefix(HOST).replace("v1/", "docs/v1/", 1)
    if url.startswith(HOST) and path.is_file():
        route.fulfill(path=path)
    else:
        route.abort()


ADD_SCRIPTS = """src => new Promise(done => {
  const inline = document.createElement('script'); inline.textContent = 'window.inline = true';
  const foreign = document.createElement('script'); foreign.src = src; foreign.onload = foreign.onerror = done;
  document.head.append(inline, foreign) })"""


def policy(page, _js):
    """Each page as built, then with a script written into it and one from elsewhere."""
    refused = []
    page.on("console", lambda m: refused.append(m.text) if "Content Security Policy" in m.text else None)
    page.route("**/*", serve)
    for name in PAGES:
        page.goto(HOST + name)
        if refused:
            return f"{name}: the page's own script is refused: {refused[0]}"
        if not page.evaluate("Boolean(window.Kante)"):
            return f"{name}: shrippen.js did not run"
        page.evaluate(ADD_SCRIPTS, FOREIGN)
        ran = page.evaluate("[window.inline && 'inline', window.foreign && 'foreign'].filter(Boolean).join()")
        if ran:
            return f"{name}: ran a script it should not: {ran}"
        refused.clear()
    return ""


CHECKS = {"read-out": readout, "content policy": policy}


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

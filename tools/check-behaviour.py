#!/usr/bin/env python3
"""Checks what shrippen.js does on a page: one action per behaviour, then its result.

  - Read-out of a line chart: label, value and unit are shown as the text they are. A name
    somebody typed, such as "<img ...>", stays text and makes no element.
  - Content policy of the landing pages and their template: Kante's script runs, a script from
    another address or written into the page does not.
  - Phone menu, filter panel, suggestions under a field, copy button, curve editor, explanation behind a "?", counting up,
    edit mode, folds kept by the app: behaviour_controls.py and behaviour_app.py.
  - Link tiles: their layout in every theme, behaviour_tiles.py.
  - Covers, segments of links, compared values on a phone: behaviour_collection.py.
  - Rows of a list (.hint-card.is-row): behaviour_rows.py.
  - Tables: number columns, a button in a row, a narrow column: behaviour_table.py.
  - Player bar with toasts, bars and phone menu, its signs and Gold: behaviour_player.py.
  - Command palette: groups, long names, touch, forced colours, in a dialog: behaviour_palette.py.
  - Slider rail and marked table row in forced colours: behaviour_forced.py.
  - Map (kante-map.js) and wall display (kante-wall.js): one each, in behaviour_app.py.

Usage: python3 tools/check-behaviour.py [--js path/to/shrippen.js]
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 on a miss.
"""
import argparse
import html
import sys

from playwright.sync_api import Error as PlaywrightError, sync_playwright

from behaviour_app import CHECKS as APP_CHECKS
from behaviour_collection import CHECKS as COLLECTION_CHECKS
from behaviour_controls import CHECKS as CONTROL_CHECKS
from behaviour_forced import CHECKS as FORCED_CHECKS
from behaviour_page import HOST, KANTE, WAIT_MS, Miss, serve, show
from behaviour_palette import CHECKS as PALETTE_CHECKS
from behaviour_player import CHECKS as PLAYER_CHECKS
from behaviour_rows import CHECKS as ROW_CHECKS
from behaviour_table import CHECKS as TABLE_CHECKS
from behaviour_tiles import CHECKS as TILE_CHECKS

DEFAULT_JS = "docs/v1/shrippen.js"
MARKUP = "<img alt=x>"
PAGES = ("docs/index.html", "docs/knust/index.html", "templates/landing.html")
FOREIGN = "https://example.org/foreign.js"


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


def serve_policy(route):
    """As serve, and a script from another address."""
    if route.request.url == FOREIGN:
        route.fulfill(content_type="text/javascript", body="window.foreign = true")
        return
    serve(route)


ADD_SCRIPTS = """src => new Promise(done => {
  const inline = document.createElement('script'); inline.textContent = 'window.inline = true';
  const foreign = document.createElement('script'); foreign.src = src; foreign.onload = foreign.onerror = done;
  document.head.append(inline, foreign) })"""


def policy(page, _js):
    """Each page as built, then with a script written into it and one from elsewhere."""
    refused = []
    page.on("console", lambda m: refused.append(m.text) if "Content Security Policy" in m.text else None)
    page.route("**/*", serve_policy)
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


CHECKS = {"read-out": readout, "content policy": policy, **CONTROL_CHECKS, **APP_CHECKS, **TILE_CHECKS, **COLLECTION_CHECKS, **ROW_CHECKS, **TABLE_CHECKS, **PLAYER_CHECKS, **PALETTE_CHECKS, **FORCED_CHECKS}


def run(browser, check, js):
    """One check on a page of its own: what it missed, empty when all is well."""
    page = browser.new_page()
    page.set_default_timeout(WAIT_MS)
    try:
        return check(page, js)
    except Miss as miss:
        return str(miss)
    except PlaywrightError as error:
        return error.message.splitlines()[0]
    finally:
        page.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--js", default=DEFAULT_JS)
    js = (KANTE / ap.parse_args().js).read_text()
    bad = []
    with sync_playwright() as p:
        browser = p.chromium.launch()
        for name, check in CHECKS.items():
            miss = run(browser, check, js)
            if miss:
                bad.append(f"{name}: {miss}")
        browser.close()
    for line in bad:
        print(f"check-behaviour: {line}")
    if not bad:
        print(f"check-behaviour ok ({', '.join(CHECKS)})")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Checks the main-thread cost of shrippen.js where a page can make it large.

  - Chart read-out: a pointer moving over a chart with three lines of 3000 points. Each move
    finds the nearest point; parsing every line's points again on each move took about
    1.4 ms a move; once per text, 0.1 ms.
  - Teleprinter: 60 [data-type] labels at load. Reading each label's height right after
    emptying the one before forced a layout per label.
  - Scroll meter: 60 frames of scrolling. The line under the nav changed its width, a layout
    in every frame; along the scroll timeline it takes none.

Usage: python3 tools/check-js-speed.py [--js path/to/shrippen.js] [--css path/to/shrippen.css]
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 over a budget.
"""
import argparse
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

KANTE = Path(__file__).resolve().parent.parent
DEFAULT_JS = "docs/v1/shrippen.js"
DEFAULT_CSS = "docs/v1/shrippen.css"
POINTS = 3000
MOVES = 200
LABELS = 60
MOVE_BUDGET_MS = 1.0
LAYOUT_BUDGET = 10
SCROLL_FRAMES = 60
SCROLL_BUDGET = 5
METER_TOLERANCE = 0.02


def chart_page(js):
    """A chart with three long lines and a read-out."""
    pts = " ".join(f"{i / 3},{50 + (i * 7919) % 40}" for i in range(POINTS))
    labels = ",".join(str(i) for i in range(POINTS))
    lines = "".join(f'<polyline class="line s{k}" points="{pts}" data-values="{labels}"/>' for k in range(1, 4))
    return (f'<!doctype html><html><body><div class="chart-wrap" data-readout style="position:relative;width:1000px">'
            f'<svg class="chart" viewBox="0 0 1000 100" width="1000" height="100" data-labels="{labels}">{lines}</svg>'
            f'<div class="readout"></div></div><script>{js}</script></body></html>')


def type_page(js):
    """Teleprinter labels, with motion allowed."""
    rows = "".join(f'<p data-type>Label number {i} types in</p>' for i in range(LABELS))
    return f'<!doctype html><html><body>{rows}<script>{js}</script></body></html>'


def scroll_page(js, css):
    """A nav over a page some screens long."""
    return (f'<!doctype html><html><head><style>{css}</style><script>{js}</script></head><body>'
            f'<nav class="nav"></nav><div style="height:6000px"></div></body></html>')


def layout_count(cdp):
    metrics = cdp.send("Performance.getMetrics")["metrics"]
    return next(m["value"] for m in metrics if m["name"] == "LayoutCount")


SCROLL = """n => new Promise(done => { let i = 0;
  const step = () => { scrollTo({ top: i * 20, behavior: 'instant' }); ++i < n ? requestAnimationFrame(step) : done() };
  step() })"""

METER = """() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(() => {
  const root = document.documentElement;
  done([document.querySelector('.nav-meter').getBoundingClientRect().width / root.clientWidth,
        scrollY / (root.scrollHeight - innerHeight)]) })))"""

MOVE = """n => { const svg = document.querySelector('svg'), r = svg.getBoundingClientRect();
  const t = performance.now();
  for (let i = 0; i < n; i++) {
    svg.dispatchEvent(new PointerEvent('pointermove', { bubbles: true, clientX: r.left + (i * 37) % r.width, clientY: r.top + 50 }));
    document.querySelector('.readout').offsetWidth;
  }
  return (performance.now() - t) / n }"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--js", default=DEFAULT_JS)
    ap.add_argument("--css", default=DEFAULT_CSS)
    args = ap.parse_args()
    js = (KANTE / args.js).read_text()
    css = (KANTE / args.css).read_text()
    bad = []
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(reduced_motion="no-preference")
        page.set_content(chart_page(js))
        page.evaluate(MOVE, 20)     # warm up
        ms = min(page.evaluate(MOVE, MOVES) for _ in range(3))
        print(f"check-js-speed: chart read-out {ms:.3f} ms a move (budget {MOVE_BUDGET_MS})")
        if ms > MOVE_BUDGET_MS:
            bad.append("chart read-out")

        page = browser.new_page(reduced_motion="no-preference")
        cdp = page.context.new_cdp_session(page)
        cdp.send("Performance.enable")
        page.set_content(type_page(js))
        page.wait_for_timeout(200)
        layouts = layout_count(cdp)
        print(f"check-js-speed: {LABELS} teleprinter labels, {layouts:.0f} layouts at load (budget {LAYOUT_BUDGET})")
        if layouts > LAYOUT_BUDGET:
            bad.append("teleprinter")

        page = browser.new_page()
        cdp = page.context.new_cdp_session(page)
        cdp.send("Performance.enable")
        page.set_content(scroll_page(js, css))
        page.wait_for_timeout(200)
        before = layout_count(cdp)
        page.evaluate(SCROLL, SCROLL_FRAMES)
        layouts = layout_count(cdp) - before
        print(f"check-js-speed: {SCROLL_FRAMES} frames of scrolling, {layouts:.0f} layouts (budget {SCROLL_BUDGET})")
        if layouts > SCROLL_BUDGET:
            bad.append("scroll meter")
        # The line must also move: no layouts is just as true of one that stands still.
        shown, scrolled = page.evaluate(METER)
        if abs(shown - scrolled) > METER_TOLERANCE:
            print(f"check-js-speed: the scroll meter shows {shown:.2f}, the page is at {scrolled:.2f}")
            bad.append("scroll meter position")
        browser.close()
    if bad:
        print("check-js-speed: over budget: " + ", ".join(bad))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

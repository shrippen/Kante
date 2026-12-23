#!/usr/bin/env python3
"""Checks the transitions of js/shrippen-motion.js and their CSS, moving and with reduced motion.

  - Kante.leave removes (or hides) the element, Kante.enter shows it, and nothing keeps an offset.
  - A tab's panel comes from the side of the tab; the mark is gone afterwards.
  - The nav line stands under the link of the section being read.
  - A chart in the page at load is whole once it has drawn itself; drawn anew it stands at once.
  - An open fold does not clip what stands over its edge.
  - A second wipe during the first keeps its edge.
  - With reduced motion no animation runs at all and every change is there at once.
  - The yellow surface of wrapped tabs covers the selected tab only, not every row.
  - Every surface with a bar around its corner is cut there (an uncut one would show a triangle).

Usage: python3 tools/check-transitions.py
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 on a failure.
"""
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

KANTE = Path(__file__).resolve().parent.parent
CSS = (KANTE / "docs/v1/shrippen.css").read_text()
JS = (KANTE / "docs/v1/shrippen.js").read_text()
SPECIMEN = (KANTE / "tools/specimen.html").as_uri()
SETTLED_MS = 1500       # longer than any single transition
FRAME_MS = 40
POSITION_TOLERANCE = 1  # px

PAGE = f"""<!doctype html><html lang="en"><head><style>{CSS}</style><script>{JS}</script></head><body>
<nav class="nav"><div class="nav-inner"><div class="nav-links"><a href="#one">One</a><a href="#two">The second</a><a href="x.html">Else</a></div></div></nav>
<section class="section" id="one" style="height:1500px"><h2>One</h2>
  <ul id="rows"><li>a</li><li id="b">b</li><li id="c">c</li></ul>
  <div class="toast" id="toast">Saved</div>
  <div class="scrim" id="scrim" style="position:static"><div class="dialog"><h3>Sure?</h3></div></div>
  <div class="tabs" role="tablist"><button role="tab" aria-selected="true" aria-controls="p1">A</button><button role="tab" id="t2" aria-selected="false" aria-controls="p2">B</button></div>
  <div id="p1">A</div><div id="p2">B</div>
  <details class="fold" id="fold"><summary>More</summary><p>Text</p></details>
  <svg class="chart" id="chart" viewBox="0 0 100 40" width="300"><rect class="bar" x="5" y="10" width="8" height="30"/><polyline class="line s1" points="20,30 90,5"/></svg>
</section>
<section class="section" id="two" style="height:2500px"><h2>Two</h2></section></body></html>"""

WRAPPED = f"""<!doctype html><html lang="en"><head><style>{CSS}</style><script>{JS}</script></head><body>
<div class="tabs" role="tablist"><button role="tab" id="first" aria-selected="true">Overview</button><button role="tab" aria-selected="false">Releases</button><button role="tab" id="last" aria-selected="false">Settings</button></div>
</body></html>"""

RUNNING = "() => document.getAnimations().filter(a => a.playState === 'running' && !(a.timeline instanceof ScrollTimeline)).length"
UNDER_LINK = """() => { const i = document.querySelector('.nav-ind').getBoundingClientRect(),
  a = document.querySelector('.nav-links a[aria-current="location"]'), r = a && a.getBoundingClientRect();
  return a ? [a.textContent, Math.abs(i.left - r.left), Math.abs(i.width - r.width)] : null }"""
UNCUT = """() => [...document.querySelectorAll('*')].filter(e => { const s = getComputedStyle(e);
  return s.getPropertyValue('--line') && s.backgroundImage.includes('to left bottom') | s.backgroundImage.includes('to bottom left')
    && s.clipPath === 'none' && e.offsetWidth }).map(e => e.className)"""


# The bar is the top border; only .feat draws it as ::before.
NO_BAR = """() => [...document.querySelectorAll('*')].filter(e => { const s = getComputedStyle(e);
  return s.backgroundImage.includes('to left bottom') | s.backgroundImage.includes('to bottom left')
    && s.borderTopWidth === '0px' && !e.matches('.feat') && e.offsetWidth }).map(e => e.className)"""


class Checks:
    def __init__(self, mode):
        self.mode = mode
        self.failed = 0

    def that(self, ok, what):
        if ok:
            return
        self.failed += 1
        print(f"check-transitions: {self.mode}: {what}")


def rows(page, check, moving):
    """A row goes and comes; the row below glides, then stands in its place."""
    top = "() => document.getElementById('c').getBoundingClientRect().top"
    page.evaluate("() => { window.gone = Kante.leave(document.getElementById('b')) }")
    check.that(page.locator("#b").count() == (1 if moving else 0), "the leaving row is out at the wrong time")
    page.evaluate("() => window.gone")
    check.that(page.locator("#b").count() == 0, "the row was not removed")
    page.wait_for_timeout(SETTLED_MS)

    before = page.evaluate(top)
    page.evaluate("() => { const li = document.createElement('li'); li.id = 'new'; li.textContent = 'new';"
                  " document.getElementById('c').before(li); Kante.enter(li) }")
    runs = page.evaluate(RUNNING)
    check.that(runs > 0 if moving else runs == 0, f"{runs} animations while a row enters")
    page.wait_for_timeout(SETTLED_MS)
    step = page.evaluate("() => document.getElementById('c').offsetTop - document.getElementById('new').offsetTop")
    check.that(abs(page.evaluate(top) - before - step) < POSITION_TOLERANCE, "the row below did not end one row further down")


def overlays(page, check):
    page.evaluate("() => Kante.leave(document.getElementById('scrim'), 'hide')")
    check.that(page.evaluate("() => document.getElementById('scrim').hidden"), "the dialog's scrim is not hidden")
    page.evaluate("() => { document.getElementById('scrim').hidden = false }")
    page.wait_for_timeout(SETTLED_MS)
    check.that(page.evaluate("() => getComputedStyle(document.getElementById('scrim')).opacity") == "1", "the scrim comes back faded")
    page.evaluate("() => Kante.leave(document.getElementById('toast'))")
    check.that(page.locator("#toast").count() == 0, "the toast was not removed")


def tabs(page, check, moving):
    page.click("#t2")
    page.wait_for_timeout(FRAME_MS)
    side = page.get_attribute("#p2", "data-from")
    check.that(side == "right" or not moving, f"the panel comes from {side}, not from the right")
    page.wait_for_timeout(SETTLED_MS)
    check.that(page.get_attribute("#p2", "data-from") is None or not moving, "the panel keeps data-from")


def fold(page, check):
    page.click("#fold summary")
    page.wait_for_timeout(SETTLED_MS)
    overflow = page.evaluate("() => getComputedStyle(document.getElementById('fold'), '::details-content').overflow")
    check.that(overflow == "visible", f"an open fold has overflow {overflow}")


def nav_line(page, check):
    page.evaluate("() => scrollTo({ top: 1700, behavior: 'instant' })")
    page.wait_for_timeout(SETTLED_MS)
    at = page.evaluate(UNDER_LINK)
    check.that(at and at[0] == "The second" and max(at[1:]) < POSITION_TOLERANCE, f"the nav line stands at {at}")


def section_edge(page, check):
    """The border of two sections crosses the read line and goes back: the one above is read again."""
    for top in (400, 324, 332, 600):
        page.evaluate("t => scrollTo({ top: document.getElementById('two').offsetTop - t, behavior: 'instant' })", top)
        page.wait_for_timeout(FRAME_MS * 3)
    link = page.evaluate("() => (document.querySelector('.nav-links a[aria-current]') || {}).textContent")
    check.that(link == "One", f"back in the first section the nav marks {link}")


def redrawn_chart(page, check):
    """New marks in a chart that has drawn itself stand at once."""
    page.evaluate("() => { const c = document.getElementById('chart'); c.innerHTML = c.innerHTML }")
    runs = page.evaluate("() => document.getElementById('chart').getAnimations({ subtree: true }).length")
    check.that(runs == 0, f"a redrawn chart runs {runs} animations")


def second_wipe(page, check, moving):
    """A wipe that replaces a running one keeps the 45 degree edge."""
    if not moving:
        return
    page.evaluate("() => { Kante.wipe(() => {}); setTimeout(() => Kante.wipe(() => {}), 150) }")
    page.wait_for_timeout(300)
    check.that(page.evaluate("() => document.documentElement.classList.contains('is-wiping')"), "the second wipe lost its edge")
    page.wait_for_timeout(SETTLED_MS)
    check.that(not page.evaluate("() => document.documentElement.classList.contains('is-wiping')"), "is-wiping stays")

    # Two at once: the first never starts. A rejection nobody handles would reach `pageerror`.
    page.evaluate("() => { Kante.wipe(() => {}); Kante.wipe(() => {}) }")
    page.wait_for_timeout(SETTLED_MS)


def run(browser, motion):
    moving = motion == "no-preference"
    check = Checks(motion)
    page = browser.new_page(reduced_motion=motion, viewport={"width": 1100, "height": 800})
    page.on("pageerror", lambda e: check.that(False, f"script error {e}"))
    page.set_content(PAGE)
    if not moving:
        check.that(page.evaluate(RUNNING) == 0, "something moves at load")
    page.wait_for_timeout(SETTLED_MS)
    clip = page.evaluate("() => getComputedStyle(document.querySelector('#chart .line')).clipPath")
    check.that(clip == "none", f"the chart's line stays clipped: {clip}")

    redrawn_chart(page, check)
    rows(page, check, moving)
    overlays(page, check)
    tabs(page, check, moving)
    fold(page, check)
    nav_line(page, check)
    section_edge(page, check)
    second_wipe(page, check, moving)
    page.close()
    return check.failed


def cuts(browser):
    check = Checks("surfaces")
    page = browser.new_page(viewport={"width": 1200, "height": 900})
    page.goto(SPECIMEN)
    uncut = page.evaluate(UNCUT)
    check.that(not uncut, f"a bar around a corner that is not cut: {uncut}")
    no_bar = page.evaluate(NO_BAR)
    check.that(not no_bar, f"a line around the corner without a bar on top: {no_bar}")
    page.close()
    return check.failed


def wrapped_tabs(browser):
    """On a narrow screen the tabs stand in rows; the yellow surface covers its tab only."""
    check = Checks("wrapped tabs")
    page = browser.new_page(viewport={"width": 300, "height": 600})
    page.set_content(WRAPPED)
    for kante in ("", "gold"):
        page.evaluate("k => { document.documentElement.dataset.kante = k }", kante)
        for tab in ("first", "last"):
            page.click(f"#{tab}")
            page.wait_for_timeout(SETTLED_MS)
            ind, box = page.locator(".tabs-ind").bounding_box(), page.locator(f"#{tab}").bounding_box()
            bottom = lambda b: b["y"] + b["height"]
            check.that(abs(bottom(ind) - bottom(box)) < POSITION_TOLERANCE and ind["y"] > box["y"] - POSITION_TOLERANCE,
                       f"{kante or 'kante'}: the surface spans {ind['y']:.0f} to {bottom(ind):.0f}, its tab {box['y']:.0f} to {bottom(box):.0f}")
    page.close()
    return check.failed


def main():
    with sync_playwright() as p:
        browser = p.chromium.launch()
        failed = run(browser, "no-preference") + run(browser, "reduce") + cuts(browser) + wrapped_tabs(browser)
        browser.close()
    if failed:
        return 1
    print("check-transitions ok (moving, reduced motion, cut corners)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

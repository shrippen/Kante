#!/usr/bin/env python3
"""Checks that a landing page never slides sideways, from a phone to a small laptop.

  - A menu with many entries stays in its row: it scrolls in itself. The language switch stays whole and in view,
    beside a long name too.
  - The entry of the section being read comes into view in that menu, also after a change of language.
    or of the window's width.
  - Nothing of the entries shows beside the language switch, but its focus ring does, on both sides.
  - A long path or address in the text wraps; a title and the words of a flow diagram stay whole.

Usage: python3 tools/check-narrow.py
Needs Python with Playwright (Chromium); build.sh runs it when $KANTE_PY has it. Exit 1 on a failure.
"""
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

KANTE = Path(__file__).resolve().parent.parent
WIDTHS = (320, 375, 641, 800, 1024, 1280)
MENU_FROM = 641  # below, the entries hide
CROOKED_SCALE = 1.11  # makes a 640 px window about 640.5 px wide
SETTLED_MS = 700
RING_PX = 2
STRIP_PX = 4  # the menu ends this far behind the language switch
ENTRIES = ("Funktionen", "Funktionsweise", "Nutzung", "Terminal", "Ziele", "Scan-Tipps", "Stand", "Installation",
           "Konfiguration", "Änderungen")
LONG = "~/.config/io.github.shrippen.Example/a/very/long/path/that/has/no/space/shared.json"

LINKS = "".join(f'<a href="#s{i}"><span lang="en">{name[:4]}</span><span lang="de">{name}</span></a>'
                for i, name in enumerate(ENTRIES))
SECTIONS = "".join(f'<section class="section" id="s{i}" style="min-height:900px"><h2>{name}</h2></section>'
                   for i, name in enumerate(ENTRIES))
FLOW = '<span class="flow-arrow"></span>'.join(
    f'<div class="flow-node"><b class="whole">{word}</b></div>' for word in ("Zwischenstand", "A", "B", "C"))
# The title's column is a little narrower than its word, as on some landing pages.
PAGE = f"""<!doctype html><html lang="de"><head><meta name="viewport" content="width=device-width">
<link rel="stylesheet" href="{(KANTE / 'docs/v1/shrippen.css').as_uri()}"></head><body>
<nav class="nav"><div class="nav-inner"><a class="nav-brand" href="#">Example with a Long Name</a><div class="nav-links">{LINKS}
<a class="nav-hl" href="https://example.org/">GitHub</a>
<div class="lang" role="group"><button data-lang="en">EN</button><button data-lang="de">DE</button></div></div></div></nav>
<header class="hero"><div class="hero-main" style="width:7rem"><h1 class="whole" style="font-size:2.2rem">Kladdebuch</h1></div></header>
<div class="section"><ul><li>Kept in <code>{LONG}</code></li><li>See (https://example.org/{LONG[2:]})</li></ul></div>
<div class="section" style="width:min(44rem,100%)"><div class="flow">{FLOW}</div></div>
{SECTIONS}<script src="{(KANTE / 'docs/v1/shrippen.js').as_uri()}"></script></body></html>"""

OVER = "() => document.documentElement.scrollWidth - document.documentElement.clientWidth"
READ_LAST = f"document.getElementById('s{len(ENTRIES) - 1}').scrollIntoView({{ block: 'center', behavior: 'instant' }})"
# How far an entry reaches under the language switch.
COVERED = """(a) => a.getBoundingClientRect().right
  - document.querySelector('.lang').getBoundingClientRect().left"""
# Words that are broken over two lines.
BROKEN = """() => [...document.querySelectorAll('.whole')].filter((e) => { const r = document.createRange();
  r.selectNodeContents(e); return new Set([...r.getClientRects()].map((c) => Math.round(c.top))).size > 1; }).map((e) => e.textContent)"""
# How far an element reaches out of the menu's visible part, 0 when it is in view.
OUT = """(el) => { const box = document.querySelector('.nav-links').getBoundingClientRect(), r = el.getBoundingClientRect();
  return Math.max(0, box.left - r.left, r.right - Math.min(box.right, innerWidth)); }"""


def problems(page, width):
    page.set_viewport_size({"width": width, "height": 800})
    page.evaluate("scrollTo({ top: 0, behavior: 'instant' })")
    page.wait_for_timeout(SETTLED_MS)
    found = []

    over = page.evaluate(OVER)
    if over > 0:
        found.append(f"{width} px: the page slides sideways by {over} px")
    out = page.locator(".lang").evaluate(OUT)
    if out > 1:
        return [*found, f"{width} px: the language switch is {out:.0f} px out of view"]
    broken = page.evaluate(BROKEN)
    if broken:
        found.append(f"{width} px: broken words: {', '.join(broken)}")
    if width < MENU_FROM:
        return found
    return found + menu_problems(page, width)


def menu_problems(page, width):
    page.click('[data-lang="en"]')
    page.evaluate(READ_LAST)
    page.wait_for_timeout(SETTLED_MS)
    page.click('[data-lang="de"]')
    page.wait_for_timeout(SETTLED_MS)
    out = page.locator(".lang").evaluate(OUT)
    if out > 1:
        return [f"{width} px: the language switch is {out:.0f} px out of view in German"]
    current = page.locator('.nav-links a[aria-current="location"]')
    if current.count() != 1:
        return [f"{width} px: no entry is marked"]
    covered = current.evaluate(COVERED)
    out = current.evaluate(OUT)
    found = []
    if out > 1 or covered > 0:
        found.append(f"{width} px: the entry being read is out of view ({out:.0f} px) or under the language switch ({covered:.0f} px)")

    # From the start of the menu, step by step: every letter passes behind the end of the row.
    if any(leaks(page, left) for left in range(0, 40, 3)):
        found.append(f"{width} px: entries show beside the language switch")
    return found + ring_problems(page, width)


def leaks(page, left):
    """Whether the strip right of the switch shows anything but the ground."""
    page.evaluate("(left) => document.querySelector('.nav-links').scrollTo({ left, behavior: 'instant' })", left)
    box = page.locator(".lang").bounding_box()
    strip = {"x": box["x"] + box["width"], "y": box["y"], "width": STRIP_PX, "height": box["height"]}
    page.evaluate("() => document.querySelector('.nav-links').style.setProperty('--fg3', '#f00')")
    marked = page.screenshot(clip=strip)
    page.evaluate("() => document.querySelector('.nav-links').style.setProperty('--fg3', 'transparent')")
    empty = page.screenshot(clip=strip)
    page.evaluate("() => document.querySelector('.nav-links').style.removeProperty('--fg3')")
    return marked != empty


def ring_problems(page, width):
    """The focus ring stands 2 px off the button and is 2 px wide: its outer sides must show."""
    found = []
    page.keyboard.press("Tab")  # the ring shows for the keyboard only
    for lang, side in (("en", "left"), ("de", "right")):
        button = page.locator(f'[data-lang="{lang}"]')
        button.focus()
        box = button.bounding_box()
        x = box["x"] - STRIP_PX if side == "left" else box["x"] + box["width"] + STRIP_PX - RING_PX
        ring = {"x": x, "y": box["y"] + 4, "width": RING_PX, "height": box["height"] - 8}
        # As it shows, and with nothing beside the switch that could cover it: the same picture.
        shown = page.screenshot(clip=ring)
        bare = page.add_style_tag(content=".lang::before,.lang::after{display:none!important}")
        if page.screenshot(clip=ring) != shown:
            found.append(f"{width} px: the focus ring of {lang.upper()} is covered on its {side}")
        bare.evaluate("(style) => style.remove()")
    return found


def shrink_problems(page):
    """The last entry is read in a wide window, which then gets narrow."""
    page.set_viewport_size({"width": 1920, "height": 800})
    page.evaluate(READ_LAST)
    page.wait_for_timeout(SETTLED_MS)
    page.set_viewport_size({"width": 1024, "height": 800})
    page.wait_for_timeout(SETTLED_MS)
    covered = page.locator('.nav-links a[aria-current="location"]').evaluate(COVERED)
    return [f"1920 to 1024 px: the entry being read is {covered:.0f} px under the language switch"] if covered > 0 else []


def between_problems(p, page_file):
    """A window between 640 and 641 px, as a crooked scale or zoom gives it, takes one of the two forms."""
    browser = p.chromium.launch(args=[f"--force-device-scale-factor={CROOKED_SCALE}"])
    page = browser.new_context(no_viewport=True).new_page()
    page.goto(page_file.as_uri())
    page.set_viewport_size({"width": 640, "height": 800})
    page.wait_for_timeout(SETTLED_MS)
    if page.evaluate("() => matchMedia('(max-width: 640px), (min-width: 641px)').matches"):
        return ["the window between 640 and 641 px did not come about; choose another CROOKED_SCALE"]
    out = page.locator(".lang").evaluate(OUT)
    browser.close()
    return [f"between 640 and 641 px: the language switch is {out:.0f} px out of view"] if out > 1 else []


def main():
    page_file = KANTE / "dist" / "narrow.html"
    page_file.parent.mkdir(exist_ok=True)
    page_file.write_text(PAGE)

    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page()
        page.goto(page_file.as_uri())
        failed = [found for width in WIDTHS for found in problems(page, width)] + shrink_problems(page)
        failed += between_problems(p, page_file)
        browser.close()

    for line in failed:
        print("check-narrow:", line)
    if failed:
        sys.exit(1)
    print(f"check-narrow ok ({', '.join(map(str, WIDTHS))} px)")


if __name__ == "__main__":
    main()

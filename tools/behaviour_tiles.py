"""Checks of check-behaviour.py for the link tiles of a start page: style only, but their layout needs a
browser."""
from itertools import product

from behaviour_page import expect, open_page
from variants import VARIANTS

ICON = '<svg viewBox="0 0 24 24"><rect width="20" height="20"/></svg>'
# Tiles as a page could hold them before figures, and the new ones; {w} is the tile's width.
TILE = '<div style="width:{w}px"><a class="link-tile" href="#" id="{id}">{body}</a></div>'
TILES_OLD = (
    ("wrapped", '<span><svg width="28" height="28"></svg></span><span class="name">Name</span><span class="hint">hint</span>'),
    ("plain", '<span class="name">Name</span><span class="hint">hint</span>'),
)
NAME, FIGURE = '<span class="name">Eingangsrechnungen</span>', '<b class="figure">{}</b>'
TEXT, PILL = '<span class="text">2 ready, 4 need you</span>', '<span class="pill">OK</span>'
FIGURES = tuple((f"f{w}-{n}", w, FIGURE.format(n) + NAME + TEXT) for w in (340, 240, 180) for n in ("6", "12345", "1.234.567"))
LINK_TILES = "".join(
    # Kante's own fonts, as a page has them: they set how much room a figure takes
    ['<link rel="stylesheet" href="v1/fonts.css">']
    + [TILE.format(w=320, id=i, body=b) for i, b in TILES_OLD]
    + [TILE.format(w=w, id=i, body=b) for i, w, b in FIGURES]
    + [TILE.format(w=320, id="state", body='<span class="name">Inbox</span>' + PILL + TEXT),
       TILE.format(w=240, id="figure-state", body=FIGURE.format("12345") + NAME + PILL + TEXT),
       TILE.format(w=240, id="icon", body=ICON + NAME + PILL + '<span class="hint">hint</span>'),
       '<div style="display:flex"><a class="link-tile" href="#" id="flex">' + FIGURE.format(6) + NAME + '</a></div>'])

# What is wrong with the tiles, one line each.
LAYOUT = """() => {
  const bad = [], box = e => e.getBoundingClientRect();
  const part = (id, name) => document.querySelector(`#${id}>.${name}`);
  const beside = (a, b) => box(b).left >= box(a).right - 1 && box(b).top < box(a).bottom;
  if (!beside(document.querySelector('#wrapped>span'), part('wrapped', 'name'))) bad.push('a wrapped icon lost its place');
  if (!beside(part('plain', 'name'), part('plain', 'hint'))) bad.push('a tile without icon and text moved its hint');
  if (!beside(part('state', 'name'), part('state', 'pill'))) bad.push('the state is not beside the name');
  if (box(part('state', 'text')).width < box(document.getElementById('state')).width - 40) bad.push('the text is not wide');
  for (const tile of document.querySelectorAll('[id^="f"]'))
    for (const e of tile.children) {
      if (e.scrollWidth > e.clientWidth + 1 || box(e).right > box(tile).right + 1) bad.push(`${tile.id}: .${e.className} is cut`);
      if (box(e).width < 48 && e.className !== 'figure') bad.push(`${tile.id}: .${e.className} has ${Math.round(box(e).width)}px`);
    }
  if (box(part('figure-state', 'name')).width < 90) bad.push('figure and state squeeze the name');
  return bad.join('; ') }"""
GOLD_FIGURE = """() => { document.documentElement.dataset.kante = 'gold';
  const s = getComputedStyle(document.querySelector('.figure'));
  return s.fontWeight === '500' && s.fontVariantNumeric.includes('lining-nums') }"""


# Every new kind of tile, in every place a page puts it, at three widths:
#   [ tile ][ tile ]   two in a grid or a flex row;   [ .launch [ tile ] ]
WIDTHS = (180, 240, 320)
MARKS = ("", FIGURE.format("6"), FIGURE.format("1.234.567"), ICON)
STATES = ("", PILL)
NAMES = (NAME, '<span class="name">Benachrichtigungen</span>')
PLACES = {
    "grid": '<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;width:{two}px">{tile}{tile}</div>',
    "flex": '<div style="display:flex;gap:12px;width:{two}px">{tile}{tile}</div>',
    ".launch": '<div class="launch" style="width:{w}px;padding:0">{tile}</div>',
}
GAP = 12
CROSS = "".join(
    ['<link rel="stylesheet" href="v1/fonts.css">']
    + [PLACES[place].format(w=w, two=2 * w + GAP,
                            tile=f'<a class="link-tile" href="#" data-case="{place} {w}px">{mark}{name}{state}{TEXT}</a>')
       for place, w, mark, state, name in product(PLACES, WIDTHS, MARKS, STATES, NAMES)])

# What a tile draws stays inside it and clear of the rest. Words are measured by their lines, so that
# one running out of its box counts.
CLEAR = """() => {
  const bad = new Set(), lines = e => {
    if (e.matches('.pill,svg')) return [e.getBoundingClientRect()];
    const range = document.createRange(); range.selectNodeContents(e); return [...range.getClientRects()] };
  // Line boxes of large figures reach a few pixels above and below their glyphs
  const meet = (a, b) => Math.min(a.right, b.right) - Math.max(a.left, b.left) > 1
    && Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top) > 4;
  for (const tile of document.querySelectorAll('[data-case]')) {
    const frame = tile.getBoundingClientRect(), parts = [...tile.children];
    const who = e => `${tile.dataset.case} "${tile.textContent.slice(0, 12)}": .${e.getAttribute('class') || e.tagName}`;
    parts.forEach((e, i) => {
      if (lines(e).some(r => r.left < frame.left - 1 || r.right > frame.right + 1)) bad.add(`${who(e)} sticks out`);
      for (const other of parts.slice(i + 1))
        if (lines(e).some(a => lines(other).some(b => meet(a, b)))) bad.add(`${who(e)} overlaps .${other.className}`);
    });
  }
  return [...bad] }"""
# Two tiles side by side on a phone, the way a page may lay them out
PAIR = '<a class="link-tile" href="#"><b class="figure">6</b><span class="name">Inbox</span></a>'
PHONES = (320, 360, 390)
PAIRS = {"grid 1fr 1fr": "display:grid;grid-template-columns:1fr 1fr", "flex": "display:flex"}
TOO_WIDE = "() => document.documentElement.scrollWidth - document.documentElement.clientWidth"


def phone_pairs(page, js):
    """Pages too wide for the phone."""
    open_page(page, js, "")
    for (name, style), width in product(PAIRS.items(), PHONES):
        page.set_viewport_size({"width": width, "height": 700})
        page.evaluate("html => document.body.innerHTML = html",
                      f'<div style="{style};gap:12px;margin:0 16px">{PAIR}{PAIR}</div>')
        if over := page.evaluate(TOO_WIDE):
            yield f"two tiles in {name} at {width}px: the page is {over}px too wide"


def crossed(page, js):
    """What sticks out or overlaps, per theme."""
    page.set_viewport_size({"width": 900, "height": 700})
    open_page(page, js, CROSS)
    for theme, (data_theme, kante) in VARIANTS.items():
        page.evaluate("([t, k]) => { const d = document.documentElement.dataset;"
                      " delete d.theme; delete d.kante; if (t) d.theme = t; if (k) d.kante = k }", [data_theme, kante])
        page.evaluate("() => document.fonts.ready")
        found = page.evaluate(CLEAR)
        if found:
            yield f"{theme}: {len(found)} faults, e.g. {', '.join(found[:3])}"


def link_tiles(page, js):
    """Old tiles keep their places; figures, names and states fit."""
    open_page(page, js, LINK_TILES)
    expect(page, "() => document.fonts.check('700 16px Rajdhani')", "Rajdhani did not load")
    bad = page.evaluate(LAYOUT)
    if not page.evaluate(GOLD_FIGURE):
        bad += "; Kante Gold draws the figure unlike its other big numbers"
    return "; ".join(filter(None, [bad.strip("; "), *phone_pairs(page, js), *crossed(page, js)]))


CHECKS = {"link tiles": link_tiles}

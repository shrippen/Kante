"""Checks of check-behaviour.py for what an app drives: counting up, edit mode, folds it keeps,
the map (kante-map.js) and the wall display (kante-wall.js). The link tiles of a start page are here
too: style only, but their layout needs a browser."""
import json

from behaviour_page import HOST, expect, open_page

COUNT = """<span data-live id="v">1 200 €</span>
<button onclick="Kante.tick(document.getElementById('v'), '9 876 €')">New data</button>"""

# Every text the value shows on its way.
RECORD = """() => { const v = document.getElementById('v'); window.seen = [];
  new MutationObserver(() => window.seen.push(v.textContent)).observe(v, { childList: true, characterData: true, subtree: true }) }"""
COUNTED = """() => { const on = window.seen.slice(0, -1), n = t => Number(t.replace(/\\D/g, ''));
  return on.length > 3 && on.every((t, i) => /^\\d( \\d{3})? €$/.test(t) && n(t) > 1200 && n(t) <= 9876
    && (!i || n(t) >= n(on[i - 1])))
    && on.some(t => n(t) < 9876) && window.seen.at(-1) === '9 876 €' }"""

EDIT = """<button onclick="Kante.edit(document.getElementById('g'))">Edit</button>
<div class="tiles" id="g"><div class="tile">One</div><div class="tile">Two</div></div>"""
# The tier bar of the first tile has the given colour token.
BAR = """token => { const probe = document.body.appendChild(document.createElement('i'));
  probe.style.color = 'var(' + token + ')'; const want = getComputedStyle(probe).color; probe.remove();
  return getComputedStyle(document.querySelector('.tile')).borderTopColor === want }"""

FOLD = """<details class="fold" data-key="a" data-open="{open}"><summary>More</summary><p id="text">Text</p></details>
<script>document.addEventListener('kante:fold', async e => {{
  await saveFold(e.detail); window.saved = e.detail.open }})</script>"""

# Two pins, the second east and north of the first; no tiles, so the ground stays empty.
MAP_DATA = {"route": [[9.9, 53.5], [10.1, 53.6]],
            "marks": [{"lon": 9.9, "lat": 53.5, "title": "Studio"}, {"lon": 10.1, "lat": 53.6, "title": "Depot", "state": "bad"}]}
TILES = {"tilejson": "2.2.0", "tiles": [HOST + "tiles/{z}/{x}/{y}.mvt"], "minzoom": 0, "maxzoom": 14}
MAP = f"""<div class="map-frame" style="width:600px;height:400px" data-map='{json.dumps(MAP_DATA)}'
data-map-source="{HOST}tiles.json"></div><script src="/v1/kante-map.js"></script>"""
MAP_WAIT_MS = 10000     # MapLibre is over a megabyte and draws in software here
PINNED = """() => { const f = document.querySelector('.map-frame').getBoundingClientRect(),
  at = title => document.querySelector('.map-pin[title=' + title + ']')?.getBoundingClientRect(),
  a = at('Studio'), b = at('Depot'), inside = r => r && r.width && r.left >= f.left && r.right <= f.right
    && r.top >= f.top && r.bottom <= f.bottom;
  return inside(a) && inside(b) && b.left - a.left > 100 && a.top - b.top > 50
    && document.querySelector('.map-pin[data-state=bad]').title === 'Depot' }"""

WALL = """<div class="wall-stage is-preview" style="width:640px"><div class="wall-set" id="a">Old</div>
<div class="wall-set" id="b" hidden>New</div></div><button>Next</button><script src="/v1/kante-wall.js"></script>
<script>document.querySelector('button').onclick = () => {
  const a = document.getElementById('a'), b = document.getElementById('b'); b.hidden = false;
  Kante.wall.run('cut', a, b).then(() => { a.hidden = true; window.ran = true }) }</script>"""
MIDWAY = """() => document.querySelector('.wall-blade')
  && getComputedStyle(document.getElementById('b')).clipPath.startsWith('polygon') && !window.ran"""
SWITCHED = """() => window.ran && !document.querySelector('.wall-blade') && !document.getAnimations().length
  && getComputedStyle(document.getElementById('b')).clipPath === 'none' && document.getElementById('b').offsetWidth
  && !document.getElementById('a').offsetWidth"""


DROP = """<div id="d" style="width:100px;height:40px">Tile</div>"""
# The furthest a tile glides past its place, in px, when it comes from 100 px to the left.
PAST = """() => { const d = document.getElementById('d'), at = d.getBoundingClientRect();
  Kante.settle(d, new DOMRect(at.x - 100, at.y, at.width, at.height));
  const run = d.getAnimations()[0], all = run.effect.getComputedTiming().duration; run.pause();
  const past = Math.max(...[...Array(40).keys()].map(i => { run.currentTime = all * i / 40; return d.getBoundingClientRect().x - at.x }));
  run.cancel(); return past }"""


def drop(page, js):
    """A dropped tile snaps into place a little past it; Kante Gold glides and never does."""
    open_page(page, js, DROP)
    if page.evaluate(PAST) < 1:
        return "a dropped tile does not snap"
    page.evaluate("() => { document.documentElement.dataset.kante = 'gold' }")
    past = page.evaluate(PAST)
    return f"in Gold a dropped tile went {past:.1f} px past its place" if past > .1 else ""


def counting(page, js):
    """A new value counts up and ends at exactly what the app sent."""
    open_page(page, js, COUNT)
    page.evaluate(RECORD)
    page.click("button")
    expect(page, "() => document.getElementById('v').textContent === '9 876 €'", "the value did not end at 9 876 €")
    expect(page, COUNTED, "the value did not count up from 1 200 € to 9 876 €")
    return ""


def edit_mode(page, js):
    """The app's edit button turns the tier bars cyan and back."""
    open_page(page, js, EDIT)
    expect(page, BAR, "the tile's tier bar is not aqua before editing", "--aqua")
    page.click("button")
    expect(page, BAR, "edit mode did not turn the tier bar cyan", "--cyan")
    page.click("button")
    expect(page, BAR, "leaving edit mode did not restore the tier bar", "--aqua")
    return ""


def folds(page, js):
    """What the user opens or closes reaches the app, which renders it so after a reload."""
    kept = {"a": False}

    def save(detail):
        kept[detail["key"]] = detail["open"]

    page.expose_function("saveFold", save)
    open_page(page, js, lambda: FOLD.format(open=str(kept["a"]).lower()))
    shown = "open => Boolean(document.getElementById('text').checkVisibility()) === open"
    expect(page, shown, "data-open=false did not leave the fold closed", False)

    for state, word in ((True, "open"), (False, "closed")):
        page.click("summary")
        expect(page, shown, f"a click did not leave the fold {word}", state)
        expect(page, "open => window.saved === open", f"the app was not told the fold is {word}", state)
        page.reload()
        expect(page, shown, f"the fold is not {word} after a reload", state)
    return ""


def vector_map(page, js):
    """The map draws its pins inside the frame, placed by their coordinates."""
    open_page(page, js, MAP, stubs=((HOST + "tiles.json", lambda r: r.fulfill(json=TILES)),
                                    (HOST + "tiles/**", lambda r: r.fulfill(body=b""))))
    expect(page, PINNED, "the pins are not framed by their coordinates", timeout=MAP_WAIT_MS)
    return ""


def wall(page, js):
    """The next set comes in behind the blade and then stands alone, with nothing left over."""
    open_page(page, js, WALL)
    page.click("button")
    expect(page, MIDWAY, "no transition ran between the sets")
    expect(page, SWITCHED, "the next set does not stand alone after the transition")
    return ""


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


def link_tiles(page, js):
    """Old tiles keep their places; figures, names and states fit."""
    open_page(page, js, LINK_TILES)
    expect(page, "() => document.fonts.check('700 16px Rajdhani')", "Rajdhani did not load")
    bad = page.evaluate(LAYOUT)
    if not page.evaluate(GOLD_FIGURE):
        bad += "; Kante Gold draws the figure unlike its other big numbers"
    return bad.strip("; ")


CHECKS = {"link tiles": link_tiles, "drop": drop, "counting up": counting, "edit mode": edit_mode, "folds": folds, "map": vector_map, "wall": wall}

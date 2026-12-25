"""Rows of a list: a .hint-card.is-row, and with a cover an item row (check box, cover, name and
line, state, one button). Part of check-behaviour.py. Each check takes (page, js) and returns what
it missed, empty when all is well; the rows need no script and get none."""
from itertools import product

from behaviour_collection import FAINT, HINTINGS, MIN_TEXT, SPACE_TEXT, SPACINGS, themes
from behaviour_page import KANTE, load_fonts, open_page

WIDTHS = (320, 360, 390, 640, 641, 1100)
# An item row goes by its own width: in a column of a wide window it is as narrow as on a phone
COLUMNS = (220, 300, 360, 434, 500)
COLUMN_WINDOWS = (641, 700, 768, 900, 1280)
FONTS = '<link rel="stylesheet" href="v1/fonts.css">'
PICTURE = '<svg viewBox="0 0 1 1"><rect width="1" height="1" fill="#888"/></svg>'
# The tick is drawn by the <svg>; without it a checked box is a filled square, and nothing in forced colours
TICK = '<svg viewBox="0 0 16 16"><path d="M2.5 8.5l3.5 3.5 7-8"/></svg>'
CHECK = f'<label class="check"><input type="checkbox" aria-label="Select"{{}}><span class="check-box">{TICK}</span></label>'
CHECKS_OF_ROW = ("", CHECK.format(""), CHECK.format(" checked"))
ARTS = ('<span class="cover-art is-row">' + PICTURE + "</span>", '<span class="cover-art is-row"></span>')
PATH = "incoming/Sunniva_Ekhorn_-_Die_Gaertnerin_von_Tolm_(2019)_[FLAC_24bit_96kHz]/CD1"
# name, line, state, its word, the button
TEXTS = (
    ("Lanterns", "Mira Solbakken · 2025 · 10 Titel", "ok", "Fertig", "Ansehen"),
    ("Die Gärtnerin von Tolm und der lange Winter im Norden", "Tin Harbour · 2014 · schon in der Bibliothek, hier in Hi-Res",
     "warn", "Autor fehlt", "Daten prüfen"),
    ("rip_2021_hoerbuch_07_unsortiert_vom_dachboden", PATH, "warn", "Vorschau wird noch gebaut", "Vergleichen"),
    # Words that offer no break: a folder's name, a state
    ("Aufnahme", "incoming/SunnivaEkhornDieGaertnerinVonTolmUnsortiertVomDachbodenInHiResAufgenommenImWinter",
     "warn", "Aufnahmedatumunvollständigerfasstundnichtgeprüft", "Daten prüfen"),
)
BUTTON = '<button type="button" class="btn btn-outline btn-sm">{}</button>'
ACTIONS = '<div class="actions">{}</div>'


def actions(words):
    return ACTIONS.format("".join(BUTTON.format(word) for word in words))


def row(check, art, text, tier=""):
    name, line, state, word, button = text
    return (f'<li class="hint-card is-row item"{tier}>{check}{art}'
            f'<div class="row-main"><span class="title">{name}</span><span class="meta">{line}</span></div>'
            f'<span class="pill" data-state="{state}">{word}</span>{actions([button])}</li>')


def hint(name, words=("Erledigt",), tier="Kritisch"):
    """A hint row without a cover, its tier written out: the title must not be squeezed beside it."""
    return (f'<li class="hint-card is-row hint" data-tier="red"><span class="tier">{tier}</span>'
            f'<div class="row-main"><span class="title">{name}</span><span class="meta">Borg · 3 T</span></div>'
            f'{actions(words)}</li>')


LONG_BUTTONS = (row("", ARTS[0], (*TEXTS[0][:4], "Angaben zu Autor und Verlag prüfen"))
                + row(CHECKS_OF_ROW[1], ARTS[1], (*TEXTS[1][:4], "Angaben zu Autor und Verlag prüfen"))
                + hint(TEXTS[0][0], ("Erledigt", "Pausieren", "Verlauf"))
                # Kontor's longest state: wider than a short cap, with a whole page to stand in
                + row("", ARTS[1], (*TEXTS[0][:2], "run", "Kommt als Nächstes", "Ansehen"))
                + row("", ARTS[0], (*TEXTS[0][:4], "Zusammenführungsergebnisüberprüfungsassistent"))
                # A link that looks like a button does not centre its words by itself
                + row("", ARTS[0], TEXTS[0]).replace(BUTTON.format("Ansehen"), '<a href="#" class="btn btn-outline btn-sm">Ansehen</a>')
                # A tier written as a sentence, or as one long word
                + hint(TEXTS[0][0], tier="Eine fertige m4b liegt neben anderen Audiodateien")
                + hint(TEXTS[0][0], tier="Hörbuchdateizusammenführungsergebniskonflikt"))
LIST = ('<ul class="feed">'
        + "".join(row(check, art, text) for check, art, text in product(CHECKS_OF_ROW, ARTS, TEXTS))
        + row("", ARTS[0], TEXTS[0], ' data-tier="red"') + LONG_BUTTONS + "".join(hint(text[0]) for text in TEXTS) + "</ul>")
CATALOGUE = "proposals/2026-12-kontor/bauteile.html"


def example():
    """The rows as the catalogue page shows them, to be copied."""
    page = (KANTE / CATALOGUE).read_text()
    start = page.index("<h2>Rows in a list</h2>")
    return page[page.index("<ul", start):page.index("</section>", start)].replace("<ul class=\"feed\">", '<ul class="feed" id="example">')


# Hint rows stand in a list of their own, too
ROWS = (FONTS + '<div style="padding:0 1rem">' + LIST
        + '<ul style="list-style:none;padding:0">' + "".join(hint(text[0]) for text in TEXTS) + "</ul>" + example() + "</div>")
# Columns of a set width, and Kante's own narrow one: beside a filter
IN_COLUMNS = (FONTS + "".join(f'<div style="width:{width}px">{LIST}</div>' for width in COLUMNS)
              + f'<div class="filter-layout"><aside class="filter-side"></aside><div class="filter-main">{LIST}</div></div>')
# What a row meets in a page. A hint row (no cover) must stand in every box as it did before there were item
# rows; an item row is for a list or column with a width of its own, 220px and more
HINTS = (hint("Neue Version"),
         hint("Backup seit drei Tagen nicht gelaufen", tier="").replace(actions(["Erledigt"]),
                '<div class="actions">' + BUTTON.format("Erledigt") + "<details><summary>⋯</summary></details></div>"),
         hint("Zertifikat läuft ab", ("Daten prüfen", "Ablehnen")),
         hint("Ordner aufräumen", ("Erledigt", "Pausieren", "Verlauf")),
         hint("Ordner", tier="Eine fertige m4b liegt neben anderen Audiodateien"),
         hint("Neue Version").replace(BUTTON.format("Erledigt"), '<a href="#" class="btn btn-outline btn-sm">Erledigt</a>'),
         hint("Neue Version", ("Benachrichtigungseinstellungen",)),
         hint("Neue Version").replace('<div class="actions">', '<div class="actions"><input class="input" aria-label="Note">'))
ICON = BUTTON.replace("btn-sm", "btn-sm btn-icon").format("⋯")
ITEMS = (row("", ARTS[1], TEXTS[0]), row("", ARTS[1], TEXTS[0]).replace(BUTTON.format("Ansehen"), ICON),
         row("", ARTS[1], TEXTS[0]).replace(BUTTON.format("Ansehen"), '<a href="#" class="btn btn-outline btn-sm">Ansehen</a>'))
# Each row alone: a neighbour would hold the list wide
UL = '<ul style="list-style:none;padding:0">{row}</ul>'
BESIDE = "<p>Ein Absatz daneben, mit so viel Text, dass er selbst jede Breite braucht, die er bekommen kann, und noch ein Stück mehr.</p>"
OWN_WIDTH = {
    "list": UL,
    "feed": '<ul class="feed">{row}</ul>',
    "compact feed": '<ul class="feed is-compact">{row}</ul>',
    "220px column": '<div style="width:220px">{ul}</div>',
    "300px column": '<div style="width:300px">{ul}</div>',
    "beside a filter": '<div class="filter-layout"><aside class="filter-side"></aside><div class="filter-main">{ul}</div></div>',
}
SHARED = {
    "flex, beside text": '<div style="display:flex;gap:1rem">{ul}{beside}</div>',
    "table cell": '<table class="table"><tbody><tr><td>{ul}</td><td>{beside}</td></tr></tbody></table>',
    "inline block": '<div style="display:inline-block">{ul}</div>',
    "bare dialog": '<dialog open style="position:static">{ul}</dialog>',
    "dialog": '<dialog open class="dialog" style="position:static">{ul}</dialog>',
    "panel grid": '<div class="panel-grid"><div class="panel">{ul}</div></div>',
    "grid, auto column": '<div style="display:grid;grid-template-columns:auto 1fr;gap:1rem">{ul}{beside}</div>',
    "two equal shares": '<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:1rem">{ul}{ul}</div>',
    "1fr 1fr": '<div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem">{ul}{ul}</div>',
    "bench pair": '<div class="bench-pair">{ul}{ul}</div>',
    "float": '<div style="display:flow-root"><div style="float:left">{ul}</div></div>',
    "column, at the start": '<div style="display:flex;flex-direction:column;align-items:flex-start">{ul}</div>',
}
CONTAINER_WIDTHS = (320, 390, 640, 641, 700, 768, 900, 1024, 1280)
# From this width on a hint row stands as before, unless in a .feed (a grid before) or with a tier that wraps
DESKTOP = 641
FEEDS = ("feed", "compact feed")
SHORT_TIER = "Kritisch"
# The rules of a hint row as they were without item rows, to measure against
BEFORE = """
.hint-card.is-row{flex-direction:row;flex-wrap:wrap;align-items:center;column-gap:.7rem;padding:.45rem .6rem .45rem .8rem;border-top:0;box-shadow:inset 3px 0 0 var(--tier)}
.hint-card.is-row>.tier{flex:none}
.hint-card.is-row>.row-main{flex:1 1 0;min-width:0;display:flex;flex-direction:column;gap:.1rem}
.hint-card.is-row>.row-main>.title{color:var(--fg0);font-weight:600;font-size:.9rem;line-height:1.3;overflow-wrap:anywhere}
.hint-card.is-row>.row-main>.meta{font-family:var(--font-mono);font-size:.66rem;letter-spacing:.04em;color:var(--fg3)}
.hint-card.is-row>.actions{flex:none;margin:0;flex-wrap:nowrap}
.hint-card.is-row>.actions:has(>details[open]){flex:1 1 100%;flex-wrap:wrap}
.hint-card.is-row>.actions>details[open]{flex:1 1 100%;order:1}
.hint-card.is-row>.actions>details>summary{list-style:none;cursor:pointer;padding:0 .3rem;font-family:var(--font-mono);color:var(--fg3)}
.hint-card.is-row>.actions>details>summary::-webkit-details-marker{display:none}
.hint-card.is-row>.actions>details>summary:focus-visible{outline:2px solid var(--focus);outline-offset:2px}
"""
TO_BEFORE = """css => { const style = document.querySelector('style');
  style.textContent = style.textContent.split('\\n').filter(line => !line.includes('hint-card.is-row')).join('\\n') + css }"""
# For each box: how far its contents reach, how much hangs out of the row, the row's size, the name's width, broken words
MEASURE = r"""() => [...document.querySelectorAll('[data-in]')].map(box => {
  const rows = [...box.querySelectorAll('.hint-card')], words = [];
  let far = 0, over = 0, width = 0;
  for (const row of rows) {
    const r = row.getBoundingClientRect();
    width = Math.max(width, r.width);
    over = Math.max(over, row.scrollWidth - row.clientWidth);
    for (const e of row.querySelectorAll('.tier, .title, .meta, .btn, summary')) {
      const b = e.getBoundingClientRect();
      far = Math.max(far, b.right);
      over = Math.max(over, b.right - r.right, r.left - b.left, e.scrollWidth - e.clientWidth);
    }
    for (const button of row.querySelectorAll('.btn')) for (const word of button.firstChild.data.matchAll(/\S+/g)) {
      const range = document.createRange();
      range.setStart(button.firstChild, word.index); range.setEnd(button.firstChild, word.index + word[0].length);
      if (new Set([...range.getClientRects()].map(line => Math.round(line.top))).size > 1) words.push(word[0]);
    }
  }
  const title = rows[0].querySelector('.title'), tier = rows[0].querySelector('.tier').textContent;
  const height = rows[0].getBoundingClientRect().height, name = title.getBoundingClientRect().width;
  return { in: box.dataset.in, title: title.textContent.slice(0, 10), far, over, width, height, name, tier, words } })"""
ITEM_FAULTS = r"""() => {
  const bad = [], box = e => e.getBoundingClientRect(), rem = parseFloat(getComputedStyle(document.documentElement).fontSize);
  for (const container of document.querySelectorAll('[data-in]')) {
    if (container.scrollWidth > container.clientWidth + 1) bad.push(`${container.dataset.in}: something hangs out of the box`);
    for (const row of container.querySelectorAll('.hint-card')) {
      const main = row.querySelector('.row-main'), title = row.querySelector('.title'), art = row.querySelector('.cover-art');
      const who = `${container.dataset.in}: item "${title.textContent.slice(0, 10)}"`, r = box(row);
      for (const e of row.querySelectorAll('.title, .meta, .pill, .btn, .cover-art'))
        if (box(e).left < r.left - .5 || box(e).right > r.right + .5) bad.push(`${who}: something leaves the row`);
      if (box(title).width < 4 * rem) bad.push(`${who}: the name has collapsed to ${Math.round(box(title).width)}px`);
      for (const button of row.querySelectorAll('.btn')) {
        const words = document.createRange(); words.selectNodeContents(button);
        const text = words.getBoundingClientRect(), b = box(button);
        if (Math.abs(text.top + text.height / 2 - b.top - b.height / 2) > 3 || Math.abs(text.left + text.width / 2 - b.left - b.width / 2) > 3)
          bad.push(`${who}: the button's words are not in its middle`);
        for (const word of button.firstChild.data.matchAll(/\S+/g)) {
          const range = document.createRange();
          range.setStart(button.firstChild, word.index); range.setEnd(button.firstChild, word.index + word[0].length);
          if (new Set([...range.getClientRects()].map(line => Math.round(line.top))).size > 1) bad.push(`${who}: "${word[0]}" breaks inside`);
        }
      }
      const middle = e => box(e).top + box(e).height / 2;
      if (Math.abs(middle(art) - middle(main)) > 2) bad.push(`${who}: cover and name do not stand level`);
    }
  }
  return bad }"""
# .feed>li is a grid of two columns; a hint row is a .hint-card first
TEXT = ".hint-card .title, .hint-card .meta, .hint-card .pill, .hint-card .tier"
FAULTS = """() => {
  const bad = [], box = e => e.getBoundingClientRect(), rem = parseFloat(getComputedStyle(document.documentElement).fontSize);
  const meet = (a, b) => a.right > b.left + .5 && a.left < b.right - .5 && a.bottom > b.top + .5 && a.top < b.bottom - .5;
  if (document.documentElement.scrollWidth > innerWidth) bad.push(`the page is ${document.documentElement.scrollWidth - innerWidth}px too wide`);
  for (const row of document.querySelectorAll('.hint-card')) {
    const item = !!row.querySelector(':scope>.cover-art'), check = row.querySelector('.check'), art = row.querySelector('.cover-art');
    const main = row.querySelector('.row-main'), title = row.querySelector('.title'), meta = row.querySelector('.meta');
    const pill = row.querySelector('.pill'), buttons = [...row.querySelectorAll('.btn')], button = buttons[0];
    const r = box(row), s = getComputedStyle(row), tier = row.querySelector('.tier');
    const who = `${item ? 'item' : 'hint'}${check ? (check.querySelector(':checked') ? ' checked' : ' +check') : ''} "${title.textContent.slice(0, 10)}"`;
    if (tier && getComputedStyle(tier, '::before').width !== '10px') bad.push(`${who}: the shape of the tier is squeezed`);
    const parts = { 'check box': check?.querySelector('.check-box'), cover: art, tier, title, line: meta, state: pill,
      ...Object.fromEntries(buttons.map((b, i) => [`button ${i + 1}`, b])) };
    // On a desktop a hint row stands as it did before (hint_rows), also where a column squeezes its name
    const there = Object.entries(parts).filter(([name, e]) => e && (item || innerWidth <= 640 || name === 'tier'));
    for (const [name, e] of there) {
      if (box(e).left < r.left - .5 || box(e).right > r.right + .5) bad.push(`${who}: the ${name} leaves the row`);
      if (e.scrollWidth > e.clientWidth + 1 && !e.matches('.cover-art')) bad.push(`${who}: the ${name} is cut`);
    }
    for (const [i, [a, x]] of there.entries()) for (const [b, y] of there.slice(i + 1))
      if (meet(box(x), box(y))) bad.push(`${who}: the ${a} and the ${b} overlap`);
    const room = r.width - parseFloat(s.paddingLeft) - parseFloat(s.paddingRight);
    // A narrow item row: the name takes what check box and cover leave. A wide one: 10rem at least, a hint row 11rem
    const narrow = room < 36 * rem, beside = item && narrow;
    const least = item ? 10 : innerWidth <= 640 ? 11 : 0;
    if (beside ? box(main).right < r.right - parseFloat(s.paddingRight) - 1.5 : box(main).width < Math.min(least * rem, room) - .5)
      bad.push(`${who}: name and line are squeezed to ${Math.round(box(main).width)}px`);
    for (const each of buttons) {
      if (!item && innerWidth > 640) break;
      each.scrollIntoView({ block: 'center', inline: 'center' });
      const b = box(each);
      if (document.elementFromPoint(b.left + b.width / 2, b.top + b.height / 2) !== each) bad.push(`${who}: the button is not reachable`);
    }
    if (!item) continue;
    // Wrapped buttons stand at the end, line by line
    const acts = box(row.querySelector('.actions'));
    for (const each of buttons) {
      const b = box(each), line = buttons.map(box).filter(o => Math.abs(o.top - b.top) < 1);
      if (Math.max(...line.map(o => o.right)) < acts.right - 1.5) bad.push(`${who}: the buttons are not at the end of their line`);
    }
    if (Math.abs(box(art).width - box(art).height) > 1) bad.push(`${who}: the cover is not square`);
    const [m, p] = [box(main), box(pill)];
    if (p.width < 5 * rem && p.height > 3 * rem) bad.push(`${who}: the state is a column of letters`);
    // With room to spare nothing is folded: not the state, not the button's words
    if (room >= 60 * rem && p.height > 2 * rem) bad.push(`${who}: the state takes two lines with room to spare`);
    if (room >= 60 * rem && box(button).height > 3 * rem) bad.push(`${who}: the button takes two lines with room to spare`);
    // In a wide row a long button may take a second line, the state never does; beside a short state nothing does
    const short = pill.textContent.length <= 6 || (pill.textContent.length <= 12 && button.textContent.length <= 14);
    if (pill.textContent.length <= 12 && p.height > 2 * rem) bad.push(`${who}: a short state takes two lines`);
    if (getComputedStyle(button).textAlign !== 'center') bad.push(`${who}: the button's words are not centred`);
    if (narrow) {
      if (p.top < m.bottom + .25 * rem) bad.push(`${who}: the state is not set off below the line`);
      if (room > 18 * rem && Math.abs(p.left - m.left) > 1) bad.push(`${who}: the state does not start where the name does`);
    } else if (p.left < m.right - .5 || p.top > m.bottom || p.bottom < m.top
        || (short && (box(button).left < p.right - .5 || box(button).top > m.bottom || box(button).bottom < m.top))) {
      bad.push(`${who}: the row is not one line`);
    }
    // As a list row reads: air around the cover, the name above a smaller line in the text face
    const [name, line] = [getComputedStyle(title), getComputedStyle(meta)];
    if (box(main).left - box(art).right < .6 * rem) bad.push(`${who}: cover and name touch`);
    if (box(check ?? art).left - r.left < .75 * rem || box(art).top - box(row).top < .6 * rem) bad.push(`${who}: the row has no inner edge`);
    if (parseFloat(name.fontSize) <= parseFloat(line.fontSize) || parseFloat(name.fontSize) < .92 * rem) bad.push(`${who}: the name is not the larger text`);
    if (parseFloat(line.fontSize) < .8 * rem) bad.push(`${who}: the line is too small to read`);
    if (line.fontFamily !== getComputedStyle(document.body).fontFamily) bad.push(`${who}: the line is not in the text face`);
    // The check sets letter-spacing on the element itself; what the styles give is read without it
    const set = meta.style.letterSpacing; meta.style.letterSpacing = '';
    if (getComputedStyle(meta).letterSpacing !== 'normal') bad.push(`${who}: the line is spaced out`);
    meta.style.letterSpacing = set;
    if (narrow && box(button).right < r.right - parseFloat(s.paddingRight) - 1.5) bad.push(`${who}: the button is not at the end`);
    if (!art.firstElementChild && !art.getAttribute('style')) {
      const probe = art.appendChild(document.createElement('i')); probe.style.background = 'var(--bg2)';
      if (getComputedStyle(art).backgroundColor !== getComputedStyle(probe).backgroundColor) bad.push(`${who}: the empty cover is not seen`);
      probe.remove();
    }
    const checked = !!check?.querySelector(':checked');
    const plain = document.querySelector('.hint-card:has(>.cover-art):not([data-tier]):not(:has(:checked))');
    if (checked && !s.boxShadow.includes('inset')) bad.push(`${who}: no mark of the selection`);
    if (checked && s.backgroundImage === getComputedStyle(plain).backgroundImage && s.backgroundColor === getComputedStyle(plain).backgroundColor)
      bad.push(`${who}: the selected row has the ground of the others`);
    if (!checked && !row.dataset.tier && s.boxShadow !== 'none') bad.push(`${who}: a stripe without a tier or a selection`);
    if (row.dataset.tier && !s.boxShadow.includes('inset')) bad.push(`${who}: no stripe for its tier`);
  }
  return bad }"""
# The ring of the focused control, and the cut of the row's corner that must not take a piece of it.
# On a check box the ring is drawn by the box beside the input; a cut button draws it inside, as a shadow
RING = """() => { const at = document.activeElement, row = at.closest('.hint-card'), bad = [];
  if (!row) return ['the focus left the rows'];
  const e = at.matches('input') ? at.nextElementSibling : at, s = getComputedStyle(e);
  const outline = s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) >= 1;
  const who = at.matches('input') ? 'check box' : 'button';
  if (!outline && !s.boxShadow.includes('inset')) bad.push(`no focus ring on a ${who}`);
  const out = outline ? parseFloat(s.outlineOffset) + parseFloat(s.outlineWidth) : 0;
  const b = e.getBoundingClientRect(), r = row.getBoundingClientRect(), cut = parseFloat(getComputedStyle(row).getPropertyValue('--cut')) || 0;
  const [left, top, right, bottom] = [b.left - out, b.top - out, b.right + out, b.bottom + out];
  if (left < r.left || top < r.top || right > r.right || bottom > r.bottom || (r.right - right) + (top - r.top) < cut - .5)
    bad.push(`the row's clip takes a piece of the ring of a ${who}`);
  return bad }"""


def rings(page, width):
    """Tab through every control of the list."""
    page.set_viewport_size({"width": width, "height": 800})
    open_page(page, "", FONTS + '<div style="padding:0 1rem">' + LIST + "</div>")
    load_fonts(page)
    bad, boxes = [], 0
    for _ in range(page.locator(".feed :is(input, button)").count()):
        page.keyboard.press("Tab")
        bad += [f"keyboard {width}px: {fault}" for fault in page.evaluate(RING)]
        boxes += page.evaluate("document.activeElement.matches('input')")
    if boxes != page.locator(".feed input").count():
        bad.append(f"keyboard {width}px: Tab reached {boxes} check boxes")
    return bad


def forced_colors(page):
    """With the system's colours tint and stripe are gone: the tick still tells a checked box."""
    open_page(page, "", ROWS)
    bad = []
    for scheme in ("dark", "light"):
        page.emulate_media(forced_colors="active", color_scheme=scheme, reduced_motion="reduce")
        # The same box both ways: two boxes stand at other fractions of a pixel and differ for that alone
        box = page.locator("#example .check-box").first
        unchecked = box.screenshot()
        box.click()
        page.mouse.move(0, 0)
        checked = box.screenshot()
        box.click()
        page.mouse.move(0, 0)
        if unchecked == checked:
            bad.append(f"forced {scheme}: a checked box of the catalogue's example looks unchecked")
    page.emulate_media(forced_colors="none")
    return bad


def boxed(browser, boxes, rows):
    """A page with each row alone in each box."""
    own = browser.new_page()
    page = FONTS
    for (name, box), each in product(boxes.items(), rows):
        inside = box.replace("{ul}", UL).replace("{row}", each).replace("{beside}", BESIDE)
        page += f'<div data-in="{name}" style="padding:0 1rem">{inside}</div>'
    open_page(own, "", page)
    load_fonts(own)
    return own


def worse(now, before, window):
    """What a box with a hint row lost against its state before."""
    who = f'{now["in"]}: hint "{now["title"]}"'
    if now["far"] > max(before["far"], window) + .5:
        yield f"{who}: reaches further out"
    wraps = len(now["tier"]) > len(SHORT_TIER)
    # On a desktop a tier that wraps lets a table cell give its row some px less, its name a letter wide as before
    if now["over"] > before["over"] + 1 and not (wraps and window >= DESKTOP):
        yield f"{who}: more hangs out of the row"
    if now["width"] > before["width"] + .5:
        yield f"{who}: the row is wider"
    for word in set(now["words"]) - set(before["words"]):
        yield f'{who}: "{word}" breaks inside'
    if window < DESKTOP:
        # A box sized by its content counts wrapped buttons with one button's width: the name may be narrower there
        if now["in"] in OWN_WIDTH and now["in"] not in FEEDS and now["name"] < before["name"] - .5:
            yield f"{who}: the name is narrower"
        return
    if now["in"] in FEEDS or wraps:
        return
    for size in ("name", "height"):
        if abs(now[size] - before[size]) > 1:
            yield f"{who}: the {size} is not as before on a desktop"


def hint_rows(browser):
    """Hint rows in every box, against the same page with the rules of before."""
    now, before = (boxed(browser, {**OWN_WIDTH, **SHARED}, HINTS) for _ in range(2))
    before.evaluate(TO_BEFORE, BEFORE)
    bad = []
    for theme, _ in zip(themes(now), themes(before)):
        for width in CONTAINER_WIDTHS:
            for own in (now, before):
                own.set_viewport_size({"width": width, "height": 800})
            for pair in zip(now.evaluate(MEASURE), before.evaluate(MEASURE)):
                bad += [f"{theme} {width}px: {fault}" for fault in worse(*pair, width)]
    now.close()
    before.close()
    return bad


def containers(browser):
    """Item rows in the boxes they are meant for, and hint rows everywhere."""
    own = boxed(browser, OWN_WIDTH, ITEMS)
    bad = []
    for theme in themes(own):
        for width in CONTAINER_WIDTHS:
            own.set_viewport_size({"width": width, "height": 800})
            bad += [f"{theme} {width}px: {fault}" for fault in own.evaluate(ITEM_FAULTS)]
    own.close()
    return bad + hint_rows(browser)


def layout(browser):
    """FAULTS in every theme: the whole page at each window width, then columns in wide windows."""
    bad = []
    for body, widths in ((ROWS, WIDTHS), (IN_COLUMNS, COLUMN_WINDOWS)):
        own = browser.new_page()
        open_page(own, "", body)
        load_fonts(own)
        for theme in themes(own):
            for width, spacing in product(widths, SPACINGS):
                own.set_viewport_size({"width": width, "height": 800})
                own.evaluate(SPACE_TEXT, [spacing, TEXT])
                where = f"{theme} {width}px{' in a column' if body == IN_COLUMNS else ''} {spacing}"
                bad += [f"{where}: {fault}" for fault in own.evaluate(FAULTS)]
            bad += [f"{theme}: {fault}" for fault in own.evaluate(FAINT, [MIN_TEXT, TEXT])]
        own.close()
    return bad


def item_rows(page, _js):
    """Nothing leaves a row or hides another part, at any width; selection, focus and text are visible."""
    bad = []
    for hinting in HINTINGS:
        browser = page.context.browser.browser_type.launch(args=[f"--font-render-hinting={hinting}"])
        bad += [f"{hinting} {fault}" for fault in layout(browser) + containers(browser)]
        browser.close()
    bad += forced_colors(page)
    for width in (320, 1100):
        bad += rings(page, width)
    kinds = sorted({fault.split(": ", 1)[1] for fault in bad})
    return f"{len(bad)} faults, e.g. {'; '.join(kinds[:8])}" if bad else ""


CHECKS = {"item rows": item_rows}

"""Checks of check-behaviour.py for the parts of a collection: covers, segments made of links and the
compared values of a table on a phone. Style only, but their layout needs a browser."""
from itertools import product

from behaviour_page import load_fonts, open_page
from variants import VARIANTS

FONTS = '<link rel="stylesheet" href="v1/fonts.css">'
# Kante Light follows the system, so it is drawn light and dark
SCHEMES = ("light", "dark")
PHONE_WIDTHS = (320, 360, 390)
WIDTHS = (*PHONE_WIDTHS, 768, 1100)
SET_THEME = ("([t, k]) => { const d = document.documentElement.dataset;"
             " delete d.theme; delete d.kante; if (t) d.theme = t; if (k) d.kante = k }")

# The same choices as buttons and as links
CHOICES = (("Alle", "Offen"), ("Alle Aufnahmen", "Nur ohne Titelbild", "Offen"))
SEG_WIDTHS = ("22rem", "14rem")
SEG_KINDS = ("seg seg-fill", "seg")


def segment(kind, names, tag):
    """One .seg with the first choice chosen, of <button>s or of <a>s."""
    chosen = {"button": ' aria-pressed="true"', "a": ' href="#" aria-current="true"'}[tag]
    plain = {"button": "", "a": ' href="#"'}[tag]
    items = "".join(f"<{tag}{chosen if i == 0 else plain}>{name}</{tag}>" for i, name in enumerate(names))
    return f'<div class="{kind}">{items}</div>'


def themes(page):
    """Draws the open page in each theme and scheme; yields its name."""
    for theme, attrs in VARIANTS.items():
        for scheme in SCHEMES if theme == "kante-light" else ("dark",):
            page.emulate_media(color_scheme=scheme, reduced_motion="reduce")
            page.evaluate(SET_THEME, list(attrs))
            yield f"{theme} {scheme}"


def segment_links(page, js):
    """Links look to the pixel like the buttons with the same words."""
    # Square corners: Kante Light's rounded one is smoothed differently from run to run, by one shade
    open_page(page, js, FONTS + '<style>.seg{border-radius:0!important}</style><div id="stage" style="margin:10px"></div>')
    load_fonts(page)
    bad = []
    for theme in themes(page):
        for kind, width, names in product(SEG_KINDS, SEG_WIDTHS, CHOICES):
            shots = []
            for tag in ("button", "a"):
                page.evaluate("html => document.getElementById('stage').innerHTML = html",
                              f'<div style="width:{width}">{segment(kind, names, tag)}</div>')
                shots.append(page.locator("#stage").screenshot())
            if shots[0] != shots[1]:
                bad.append(f"{theme}, .{kind.replace(' ', '.')} {width} {len(names)} choices: links differ from buttons")
    return f"{len(bad)} faults, e.g. {'; '.join(bad[:3])}" if bad else ""


MIN_TEXT = 4.5  # WCAG 1.4.3, small text
LIFT_MS = 300  # longer than --dur-fast, the lift of a cover under the mouse
SHORT, LONG = "Nebel", "Die Gärtnerin von Tolm und der lange Winter"
ART = '<span class="cover-art{row}"><span class="cover-title" aria-hidden="true">{title}</span></span>'
PICTURE = '<span class="cover-art"><svg viewBox="0 0 1 1"><rect width="1" height="1" fill="#888"/></svg></span>'
CHECK = '<label class="check"><input type="checkbox" aria-label="Select"{}><span class="check-box"></span></label>'
CHECKS_OF_CELL = ("", CHECK.format(""), CHECK.format(" checked"))
# The longer ones need two lines beside a check box on a phone
LABELS = ("", *(f"<em>{t}</em>" for t in ("fehlt", "angekündigt", "unvollständig", "nicht erschienen",
                                          "limited edition, 2 discs")))
KINDS = ("cover", "cover is-missing")


def covers():
    """Every combination of check box, label, missing and picture or title."""
    cells = ""
    for check, label, kind in product(CHECKS_OF_CELL, LABELS, KINDS):
        for title in (SHORT, LONG, "Containerhafen"):
            for art in (ART.format(row="", title=title), PICTURE)[:1 if title != SHORT else 2]:
                cells += (f'<div class="cover-cell">{check}<a class="{kind}" href="#">{art}{label}'
                          f"<b>{title}</b><small>Nora Feldkamp</small></a></div>")
    return cells


CELLS = covers()
ROW_ART = "".join(ART.format(row=" is-row", title=title) for title in (SHORT, LONG))
ROW_COVERS = "".join(f'<a class="{kind}" href="#">{ART.format(row=" is-row", title=LONG)}{label}<b>{LONG}</b></a>'
                     for kind, label in product(KINDS, LABELS))
NARROW_ROWS = "".join(f'<tr><td style="width:2.6rem"><a class="cover is-missing" href="#">{ART.format(row=" is-row", title=LONG)}'
                      f"{label}</a></td><td>{LONG}</td></tr>" for label in LABELS[1:])
STRIP = "".join(f'<a class="{kind}" href="#">{ART.format(row="", title=LONG)}{label}</a>'
                for kind, label in product(KINDS, LABELS))
# Page wide: four covers on a 320px phone (288px and less), eight from 641px of window (569px), 54 to 64px each
STRIPS = (("", 256), ("", 288), (" is-wide", 569))
COVERS = (
    FONTS
    + f'<div class="cover-wall">{CELLS}</div><div class="cover-wall has-two-lines">{CELLS}</div>'
    # The covers of a 320px phone with --gutter as the page margin
    + f'<div style="display:grid;grid-template-columns:repeat(auto-fill,134px);gap:1rem">{CELLS}</div>'
    # Narrower than a wall ever gets: the label may end in …, but covers nothing
    + f'<div data-narrow style="display:grid;grid-template-columns:repeat(auto-fill,90px);gap:1rem">{CELLS}</div>'
    # Strips, whose covers get smaller still: four and eight beside each other
    + "".join(f'<div data-narrow style="width:{width}px"><div class="strip-covers{wide}">{STRIP}</div></div>'
              for wide, width in STRIPS)
    # Too small for any title: the area stays square all the same
    + f'<div data-narrow data-tiny style="display:grid;grid-template-columns:repeat(8,40px)">{STRIP}</div>'
    # In rows higher than the picture, which would stretch it
    + f'<div style="display:flex;height:5rem">{ROW_ART}<b>{LONG}</b></div>'
    + f'<div style="display:grid;grid-template-columns:auto auto 1fr;height:5rem">{ROW_ART}<b>{LONG}</b></div>'
    + f'<table class="table"><tbody><tr><td>{ROW_ART}</td><td>{LONG}</td></tr><tr><td>{ROW_COVERS}</td><td></td></tr></tbody></table>'
    # As the catalogue page has it: a missing cover as narrow as its picture, the name beside it
    + f'<table class="table"><tbody id="rows">{NARROW_ROWS}</tbody></table>'
)
# Covers that are not square, and parts of a cover that hide each other
COVER_FAULTS = """() => {
  const bad = [], box = e => e.getBoundingClientRect();
  const meet = (a, b) => a.right > b.left + .5 && a.left < b.right - .5 && a.bottom > b.top + .5 && a.top < b.bottom - .5;
  // The words, not the box: a label may stand beside the end of a line. Lines a clamp hides are not drawn
  const lines = e => { const r = document.createRange(); r.selectNodeContents(e);
    const hides = getComputedStyle(e).overflow !== 'visible';
    return [...r.getClientRects()].filter(line => !hides || (line.top + line.bottom) / 2 < box(e).bottom) };
  const count = e => Math.round(box(e).height / parseFloat(getComputedStyle(e).lineHeight));
  for (const art of document.querySelectorAll('.cover-art')) {
    const cover = art.closest('.cover'), check = art.closest('.cover-cell')?.querySelector(':scope>.check');
    const title = art.querySelector('.cover-title'), label = cover?.querySelector('em'), a = box(art);
    const who = `${cover?.className ?? ''} ${art.className}${check ? ' +check' : ''}${label ? ' +' + label.textContent : ''}`
      + ` "${title?.textContent.slice(0, 10) ?? 'picture'}"`;
    if (Math.abs(a.width - a.height) > 1) bad.push(`${who} is ${Math.round(a.width)}x${Math.round(a.height)}`);
    if (title && !art.closest('[data-tiny]')) {
      const t = box(title);
      if (t.bottom > a.bottom + .5 || t.right > a.right + .5 || !t.height || title.scrollWidth > title.clientWidth + 1)
        bad.push(`${who}: the title leaves the area`);
      if (check && meet(box(check), t)) bad.push(`${who}: the check box covers the title`);
      if (label && !art.matches('.is-row') && count(title) > 3) bad.push(`${who}: the title takes over three lines`);
      if (cover?.matches('.is-missing')) {
        const s = getComputedStyle(art);
        if (s.outlineStyle !== 'dashed' && !check?.querySelector(':checked')) bad.push(`${who}: no dashed frame`);
        if (parseFloat(s.outlineOffset) >= 0 && !check?.querySelector(':checked')) bad.push(`${who}: the frame is not inside`);
        if (s.backgroundColor !== 'rgba(0, 0, 0, 0)' || s.opacity !== '1') bad.push(`${who}: the area is not empty`);
        const present = document.querySelector('.cover:not(.is-missing) .cover-title');
        if (getComputedStyle(title).color === getComputedStyle(present).color) bad.push(`${who}: the title is not quieter`);
      }
    }
    if (!label) continue;
    const l = box(label), c = box(cover);
    if (l.left < c.left - .5 || l.right > c.right + .5) bad.push(`${who}: the label leaves the cover`);
    if (label.scrollWidth > label.clientWidth) bad.push(`${who}: the label is wider than its box`);
    // Two lines beside a title; only the longest label may need a third, beside a check box on a narrow cover
    const long = check && label.textContent.startsWith('limited') && c.width < 155;
    const words = document.createRange();
    words.selectNodeContents(label);
    if (!label.textContent.includes(' ') && words.getClientRects().length > 1 && !art.closest('[data-narrow]'))
      bad.push(`${who}: the label breaks inside its word`);
    if (label.scrollHeight > label.clientHeight + 1 && !long && !art.closest('[data-narrow]')) bad.push(`${who}: the label is cut`);
    if (art.matches('.is-row')) {
      if (l.top < a.bottom + 4) bad.push(`${who}: the label is not set off below`);
      if (label.getClientRects().length > 1) bad.push(`${who}: the label falls into pieces`);
    } else if (label.scrollHeight > label.clientHeight + 1 && getComputedStyle(label).overflow !== 'hidden') {
      bad.push(`${who}: a cut line of the label spills out`);
    }
    if (check && meet(box(check), l)) bad.push(`${who}: the check box covers the label`);
    if (title && lines(title).some(t => meet(l, t))) bad.push(`${who}: the label covers the title`);
    if (art.matches('.is-row') && [art, cover.querySelector('b')].some(e => e && meet(l, box(e))))
      bad.push(`${who}: the label covers the row`);
  }
  return bad }"""
# Text below the contrast, whatever fades around it
FAINT = """([min, what]) => {
  const bad = [], pen = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
  const ink = c => { pen.clearRect(0, 0, 1, 1); pen.fillStyle = c; pen.fillRect(0, 0, 1, 1); return [...pen.getImageData(0, 0, 1, 1).data] };
  const lum = rgb => { const [r, g, b] = rgb.map(v => (v /= 255) <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4);
    return .2126 * r + .7152 * g + .0722 * b };
  const over = (top, under, alpha) => under.map((v, i) => top[i] * alpha + v * (1 - alpha));
  for (const text of document.querySelectorAll(what)) {
    const up = []; for (let e = text; e; e = e.parentElement) up.unshift(e);
    let ground = [255, 255, 255], fade = 1;
    for (const e of up) { const s = getComputedStyle(e), c = ink(s.backgroundColor);
      fade *= +s.opacity; ground = over(c, ground, c[3] / 255 * fade) }
    const [low, high] = [lum(ground), lum(over(ink(getComputedStyle(text).color), ground, fade))].sort((x, y) => x - y);
    const ratio = (high + .05) / (low + .05);
    if (ratio < min) bad.push(`${text.closest('.cover')?.className ?? 'row'} ${text.className || text.tagName}: ${ratio.toFixed(2)}:1`);
  }
  return bad }"""
COVER_TEXT = ".cover-title, .cover em, .cover b, .cover small"
# One cover of each kind, and the table row with the small one, for the mouse
HOVERED = ".cover-wall:first-of-type .cover:has(.cover-title):has(em)"
# Selected covers side by side: present, missing with a picture, missing with a title
SELECTED = "".join(
    f'<div class="cover-cell" style="width:10rem">{CHECK.format(" checked")}<a class="{kind}" href="#">{art}<b>x</b></a></div>'
    for kind, art in (("cover", PICTURE), ("cover is-missing", PICTURE),
                      ("cover is-missing", ART.format(row="", title=SHORT)))) + "".join(
    # The same three as buttons
    f'<div class="cover-cell" style="width:10rem"><button class="{kind}" aria-pressed="true">{art}<span class="check-box"></span><b>x</b></button></div>'
    for kind, art in (("cover", PICTURE), ("cover is-missing", PICTURE),
                      ("cover is-missing", ART.format(row="", title=SHORT))))
FRAME_OUT = 2  # px outside the area, in the middle of the frame of --line-edge


APART = """() => [...document.querySelectorAll('#picks .is-missing')].filter(cover =>
  getComputedStyle(cover, '::after').transition !== getComputedStyle(cover.querySelector('.cover-art')).transition
).map(() => 'the frame of a missing cover does not move as its area')"""


def frame(page, cover):
    """What is painted just outside the four sides of a cover's area."""
    box = page.locator(cover).locator(".cover-art").bounding_box()
    mid_x, mid_y = box["x"] + box["width"] / 2, box["y"] + box["height"] / 2
    points = ((box["x"] - FRAME_OUT, mid_y), (box["x"] + box["width"] + FRAME_OUT - 1, mid_y),
              (mid_x, box["y"] - FRAME_OUT), (mid_x, box["y"] + box["height"] + FRAME_OUT - 1))
    return [page.screenshot(clip={"x": x, "y": y, "width": 1, "height": 1}) for x, y in points]


def selection(page, js):
    """A selected missing album has the same whole frame as a present one, also lifted by the mouse."""
    open_page(page, js, FONTS + f'<div id="picks" style="display:flex;gap:2rem;padding:1rem">{SELECTED}</div>')
    load_fonts(page)
    bad = set()
    cover = "#picks>div:nth-child({}) .cover"
    for theme in themes(page):
        for motion in ("reduce", "no-preference"):
            page.emulate_media(color_scheme=theme.split()[1], reduced_motion=motion)
            # The frame of a missing cover moves as its area does
            if motion == "no-preference":
                bad |= set(page.evaluate(APART))
            seen = []
            for at in range(1, 7):
                if motion == "no-preference":
                    page.hover(cover.format(at))
                    page.wait_for_timeout(LIFT_MS)
                seen.append(frame(page, cover.format(at)))
                page.mouse.move(0, 0)
                page.wait_for_timeout(LIFT_MS if motion == "no-preference" else 0)
            for at, what in ((1, "with a picture"), (2, "with a title"), (3, "that is a button"), (4, "as a button with a picture"),
                             (5, "as a button with a title")):
                if seen[at] != seen[0]:
                    bad.add(f"{theme.split()[0]}{' under the mouse' if motion == 'no-preference' else ''}: "
                            f"a selected album {what} lacks the frame")
    return "; ".join(sorted(bad))


TICK = '<span class="check-box"><svg viewBox="0 0 24 24"><path d="M4 12l5 5L20 6"/></svg></span>'
BUTTONS = '<div class="cover-wall" style="width:44rem">' + "".join(
    f'<div class="cover-cell"><{tag} class="cover"{more}>{ART.format(row="", title=LONG)}{tick}{label}<b>{LONG}</b><small>Nora Feldkamp</small></{tag}></div>'
    for tag, more, tick, label in (("a", ' href="#"', "", ""), ("button", ' aria-pressed="false"', TICK, ""),
                                   ("button", ' aria-pressed="true"', TICK, ""), ("button", ' aria-pressed="false"', TICK, LABELS[4]))) + "</div>" + (
    # Straight in the wall, beside one with a longer name; and a word that fits beside the box of a 320px phone
    f'<div class="cover-wall has-two-lines" id="uneven" style="width:24rem"><button class="cover" aria-pressed="false">{PICTURE}{TICK}<b>x</b></button>'
    f'<button class="cover" aria-pressed="false">{PICTURE}{TICK}<b>{LONG}</b></button></div>'
    f'<div style="width:134px"><button class="cover" id="narrow" aria-pressed="false">{ART.format(row="", title=SHORT)}{TICK}{LABELS[3]}<b>x</b></button></div>')
# A cover that is a button looks like one that is a link, with a box at its corner
BUTTON_FAULTS = """() => { const bad = [], [link, off, on, label] = document.querySelectorAll('.cover'), box = e => e.getBoundingClientRect();
  const css = (e, what) => getComputedStyle(e)[what];
  if (Math.abs(box(link).width - box(off).width) > .5 || Math.abs(box(link.querySelector('b')).top - box(off.querySelector('b')).top) > .5) bad.push('another size than a link');
  for (const [part, what] of [['b', 'textAlign'], ['b', 'fontFamily'], ['b', 'color'], ['small', 'color']])
    if (css(link.querySelector(part), what) !== css(off.querySelector(part), what)) bad.push(`${part}: another ${what}`);
  if (css(off, 'backgroundColor') !== 'rgba(0, 0, 0, 0)') bad.push('a ground');
  if (css(off.querySelector('.cover-art'), 'outlineStyle') !== 'none' || css(on.querySelector('.cover-art'), 'outlineStyle') !== 'solid') bad.push('the frame does not tell the picked');
  if (css(on.querySelector('svg'), 'strokeDashoffset') !== '0px' || css(off.querySelector('svg'), 'strokeDashoffset') === '0px') bad.push('the tick does not tell the picked');
  for (const one of [off, label]) {
    const tick = box(one.querySelector('.check-box')), art = box(one.querySelector('.cover-art'));
    if (tick.left < art.left || tick.top < art.top || tick.bottom > art.bottom) bad.push('the box is not on the picture');
    if (box(one.querySelector('.cover-title')).top < tick.bottom) bad.push('the box covers the title');
    const word = one.querySelector('em'); if (word && box(word).left < tick.right) bad.push('the box covers the label'); }
  const [short, tall] = document.querySelectorAll('#uneven .cover-art');
  if (Math.abs(box(short).top - box(tall).top) > .5) bad.push('a short name moves the cover down');
  const word = document.querySelector('#narrow em'); if (box(word).height > parseFloat(css(word, 'lineHeight')) * 1.6) bad.push('a word is broken beside the box');
  const tick = off.querySelector('path'); if (tick.getTotalLength() > parseFloat(css(off.querySelector('svg'), 'strokeDasharray'))) bad.push('a rest of the tick shows');
  return bad }"""


def buttons(page, js):
    """A cover as a button that picks it."""
    open_page(page, js, FONTS + BUTTONS)
    load_fonts(page)
    bad = set()
    for theme in themes(page):
        bad |= {f"{theme.split()[0]}: {fault}" for fault in page.evaluate(BUTTON_FAULTS)}
    return "; ".join(sorted(bad))


# Text runs wider elsewhere (another rasteriser, a fallback face): all holds with 3 % more, too.
# A letter of the mono face is .6em wide, so .018em more
SPACINGS = ("normal", ".018em")
SPACE_TEXT = """([spacing, what]) => { for (const text of document.querySelectorAll(what))
  text.style.letterSpacing = spacing }"""


# Glyph widths as fractions, and rounded to whole pixels: a letter of the mono face is 6.53px or 7px.
# Chromium hints "full" where no flag says otherwise, as on a Linux desktop or a CI runner; a wrapper may
# turn it off, so each is asked for by name
HINTINGS = ("none", "full")


def cover_layout(page, js):
    """COVER_FAULTS in every theme and width, with both kinds of glyph widths."""
    bad = []
    for hinting in HINTINGS:
        browser = page.context.browser.browser_type.launch(args=[f"--font-render-hinting={hinting}"])
        own = browser.new_page()
        open_page(own, js, COVERS)
        load_fonts(own)
        for theme in themes(own):
            for width, spacing in product(WIDTHS, SPACINGS):
                own.set_viewport_size({"width": width, "height": 800})
                own.evaluate(SPACE_TEXT, [spacing, COVER_TEXT])
                bad += [f"{theme} {width}px {hinting} {spacing}: {fault}" for fault in own.evaluate(COVER_FAULTS)]
        browser.close()
    return bad


def cover_titles(page, js):
    """Title, label and check box stand clear of each other and are readable, the small cover stays square."""
    bad = cover_layout(page, js)
    open_page(page, js, COVERS)
    load_fonts(page)
    for theme in themes(page):
        bad += [f"{theme}: {fault}" for fault in page.evaluate(FAINT, [MIN_TEXT, COVER_TEXT])]
        for over in (HOVERED + ":not(.is-missing)", HOVERED + ".is-missing", "#rows td"):
            page.locator(over).first.hover()
            bad += [f"{theme}: hovered {fault}" for fault in page.evaluate(FAINT, [MIN_TEXT, COVER_TEXT])]
        page.mouse.move(0, 0)
    kinds = sorted({fault.split(": ", 1)[1] for fault in bad})
    return f"{len(bad)} faults, e.g. {'; '.join(kinds[:6])}" if bad else ""


VALUES = '<td class="was" data-label="{was}">alt</td><td class="now" data-label="{now}">prüfen</td>'
DIFF = (FONTS + '<table class="table diff cards-sm"><thead><tr><th>Feld</th><th>Bisher</th><th>Jetzt</th></tr></thead><tbody>'
        + "".join(f"<tr><td>Name</td>{VALUES.format(was=was, now=now)}</tr>"
                  for was, now in (("Bisher", "Jetzt"), ("Bisheriger Wert", "Vorgeschlagener neuer Wert")))
        # The new value as the key of its card: the label stands above it
        + "".join(f'<tr><td data-card="title">Name</td><td class="now" data-card="key" data-label="{now}">7 €</td></tr>'
                  for now in ("Neu", "Vorgeschlagener neuer Wert"))
        + "</tbody></table>")
BAR_PX, GAP_PX = 3, 8  # the bar of the new value; the least space between a label and its value
LABEL_FAULTS = """([bar, gap]) => [...document.querySelectorAll('td[data-label]')].flatMap(cell => {
  const label = getComputedStyle(cell, '::before'), left = parseFloat(label.left);
  if (cell.matches('[data-card="key"]')) {
    const whole = document.body.appendChild(document.createElement('span'));
    // One by one: the computed "font" shorthand is empty
    whole.style.cssText = 'position:absolute;white-space:nowrap';
    for (const p of ['fontFamily', 'fontSize', 'fontWeight', 'letterSpacing', 'textTransform']) whole.style[p] = label[p];
    whole.textContent = cell.dataset.label;
    const need = whole.getBoundingClientRect().width;
    whole.remove();
    const faults = [];
    if (parseFloat(label.width) < need - .5) faults.push(`the key's label "${cell.dataset.label}" is cut`);
    if (parseFloat(getComputedStyle(cell).paddingLeft) < bar) faults.push('the bar covers the key of the new value');
    return faults }
  const end = left + parseFloat(label.width), value = parseFloat(getComputedStyle(cell).paddingLeft);
  const bad = [];
  if (cell.matches('.now') && left < bar) bad.push('the bar covers the label of the new value');
  if (end > value - gap) bad.push(`.${cell.className}: the label ends ${Math.round(value - end)}px before its value`);
  return bad })"""


def diff_cards(page, js):
    """On a phone the labels stand clear of the bar and of their values."""
    open_page(page, js, DIFF)
    load_fonts(page)
    bad = set()
    for theme, width in product(themes(page), PHONE_WIDTHS):
        page.set_viewport_size({"width": width, "height": 800})
        bad |= set(page.evaluate(LABEL_FAULTS, [BAR_PX, GAP_PX]))
    return "; ".join(sorted(bad))


SPINES = 400
SHELF = '<div class="shelf is-wrapping">' + "".join(
    f'<div class="shelf-board"><a href="#">{group}</a><div class="spines" style="--n:{count}">'
    + f'<a href="#" style="--c:#c33;--h:.8{width}"></a>' * count + f'</div><span class="num">{count}</span></div>'
    for group, count, width in (("1970", 7, ";--w:14.285%"), ("1980", SPINES, ""))) + "</div>"
# The boards: lines of spines, the narrowest, and whether a click reaches the tip of one under the mouse
SHELF_FAULTS = """(count) => { const bad = [], [few, many] = document.querySelectorAll('.spines');
  const lines = (board) => new Set([...board.children].map((a) => Math.round(a.getBoundingClientRect().bottom))).size;
  if (lines(few) !== 1) bad.push(`few spines stand in ${lines(few)} lines`);
  if (lines(many) < count * 5 / many.clientWidth - .01) bad.push('spines run over the board');
  const width = Math.min(...[...many.children].map((a) => a.getBoundingClientRect().width)); if (width < 5) bad.push(`a spine is ${width}px wide`);
  const head = many.parentElement.children[0].getBoundingClientRect(); if (innerWidth < 640 && head.height > 40) bad.push(`the group takes ${head.height}px above its boards`);
  if (getComputedStyle(many).backgroundImage === 'none') bad.push('no floor');
  if (getComputedStyle(many.children[0]).backgroundColor !== 'rgb(204, 51, 51)') bad.push('a spine lost its colour');
  const spine = many.children[3]; spine.style.transform = 'translateY(-9px)'; const box = spine.getBoundingClientRect();
  if (document.elementFromPoint(box.x + 2, box.y + 2) !== spine) bad.push('a raised spine is cut off');
  spine.style.transform = '';
  // The ring has the system's text colour, strong on its ground
  if (matchMedia('(forced-colors: active)').matches) { spine.focus({ focusVisible: true });
    if (getComputedStyle(spine).outlineColor !== getComputedStyle(document.body).color) bad.push(`the ring is ${getComputedStyle(spine).outlineColor}`); }
  return bad }"""


def shelf_boards(page, js):
    """A large shelf goes on to further boards."""
    bad = set()
    for forced, width in product(("none", "active"), (390, 1280)):
        open_page(page, js, SHELF)
        page.emulate_media(forced_colors=forced, reduced_motion="reduce")
        page.set_viewport_size({"width": width, "height": 900})
        bad |= {f"{width}px, forced colours {forced}: {fault}" for fault in page.evaluate(SHELF_FAULTS, SPINES)}
    return "; ".join(sorted(bad))


CHECKS = {"shelf boards": shelf_boards, "segment links": segment_links, "cover titles": cover_titles, "cover selection": selection, "cover buttons": buttons,
          "diff cards": diff_cards}

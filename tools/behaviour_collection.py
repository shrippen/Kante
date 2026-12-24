"""Checks of check-behaviour.py for the parts of a collection: covers, segments made of links and the
compared values of a table on a phone. Style only, but their layout needs a browser."""
from itertools import product

from behaviour_page import expect, open_page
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
            page.evaluate("() => document.fonts.ready")
            yield f"{theme} {scheme}"


def segment_links(page, js):
    """Links look to the pixel like the buttons with the same words."""
    # Square corners: Kante Light's rounded one is smoothed differently from run to run, by one shade
    open_page(page, js, FONTS + '<style>.seg{border-radius:0!important}</style><div id="stage" style="margin:10px"></div>')
    expect(page, "() => document.fonts.check('500 12px \"JetBrains Mono\"')", "the mono font did not load")
    bad = []
    for theme in themes(page):
        for kind, width, names in product(SEG_KINDS, SEG_WIDTHS, CHOICES):
            shots = []
            for tag in ("button", "a"):
                page.evaluate("html => document.getElementById('stage').innerHTML = html",
                              f'<div style="width:{width}">{segment(kind, names, tag)}</div>')
                page.evaluate("() => document.fonts.ready")
                shots.append(page.locator("#stage").screenshot())
            if shots[0] != shots[1]:
                bad.append(f"{theme}, .{kind.replace(' ', '.')} {width} {len(names)} choices: links differ from buttons")
    return f"{len(bad)} faults, e.g. {'; '.join(bad[:3])}" if bad else ""


MIN_TEXT = 4.5  # WCAG 1.4.3, small text
SHORT, LONG = "Nebel", "Die Gärtnerin von Tolm und der lange Winter"
ART = '<span class="cover-art{row}"><span class="cover-title" aria-hidden="true">{title}</span></span>'
PICTURE = '<span class="cover-art"><svg viewBox="0 0 1 1"><rect width="1" height="1" fill="#888"/></svg></span>'
CHECK = '<label class="check"><input type="checkbox" aria-label="Select"><span class="check-box"></span></label>'
LABELS = ("", "<em>fehlt</em>", "<em>angekündigt</em>")
KINDS = ("cover", "cover is-missing")


def covers():
    """Every combination of check box, label, missing and picture or title."""
    cells = ""
    for check, label, kind in product(("", CHECK), LABELS, KINDS):
        for title in (SHORT, LONG, "Containerhafen"):
            for art in (ART.format(row="", title=title), PICTURE)[:1 if title != SHORT else 2]:
                cells += (f'<div class="cover-cell">{check}<a class="{kind}" href="#">{art}{label}'
                          f"<b>{title}</b><small>Nora Feldkamp</small></a></div>")
    return cells


CELLS = covers()
ROW_ART = "".join(ART.format(row=" is-row", title=title) for title in (SHORT, LONG))
ROW_COVERS = "".join(f'<a class="{kind}" href="#">{ART.format(row=" is-row", title=LONG)}{label}<b>{LONG}</b></a>'
                     for kind, label in product(KINDS, LABELS))
COVERS = (
    FONTS
    + f'<div class="cover-wall">{CELLS}</div><div class="cover-wall has-two-lines">{CELLS}</div>'
    # Narrower than a wall ever gets: the label may end in …, but covers nothing
    + f'<div data-narrow style="display:grid;grid-template-columns:repeat(auto-fill,90px);gap:1rem">{CELLS}</div>'
    # In rows higher than the picture, which would stretch it
    + f'<div style="display:flex;height:5rem">{ROW_ART}<b>{LONG}</b></div>'
    + f'<div style="display:grid;grid-template-columns:auto auto 1fr;height:5rem">{ROW_ART}<b>{LONG}</b></div>'
    + f'<table class="table"><tbody><tr><td>{ROW_ART}</td><td>{LONG}</td></tr><tr><td>{ROW_COVERS}</td><td></td></tr></tbody></table>'
)
# Covers that are not square, and parts of a cover that hide each other
COVER_FAULTS = """() => {
  const bad = [], box = e => e.getBoundingClientRect();
  const meet = (a, b) => a.right > b.left + .5 && a.left < b.right - .5 && a.bottom > b.top + .5 && a.top < b.bottom - .5;
  // The words, not the box: a label may stand beside the end of a line. Lines past the clamp are not drawn
  const lines = e => { const r = document.createRange(); r.selectNodeContents(e);
    return [...r.getClientRects()].filter(line => (line.top + line.bottom) / 2 < box(e).bottom) };
  for (const art of document.querySelectorAll('.cover-art')) {
    const cover = art.closest('.cover'), check = art.closest('.cover-cell')?.querySelector(':scope>.check');
    const title = art.querySelector('.cover-title'), label = cover?.querySelector('em'), a = box(art);
    const who = `${cover?.className ?? ''} ${art.className}${check ? ' +check' : ''}${label ? ' +' + label.textContent : ''}`
      + ` "${title?.textContent.slice(0, 10) ?? 'picture'}"`;
    if (Math.abs(a.width - a.height) > 1) bad.push(`${who} is ${Math.round(a.width)}x${Math.round(a.height)}`);
    if (title) {
      const t = box(title);
      if (t.bottom > a.bottom + .5 || t.right > a.right + .5 || !t.height || title.scrollWidth > title.clientWidth + 1)
        bad.push(`${who}: the title leaves the area`);
      if (check && meet(box(check), t)) bad.push(`${who}: the check box covers the title`);
    }
    if (!label) continue;
    const l = box(label), c = box(cover);
    if (l.left < c.left - .5 || l.right > c.right + .5) bad.push(`${who}: the label leaves the cover`);
    if (label.scrollWidth > label.clientWidth && !art.closest('[data-narrow]')) bad.push(`${who}: the label is cut`);
    if (check && meet(box(check), l)) bad.push(`${who}: the check box covers the label`);
    if (title && lines(title).some(t => meet(l, t))) bad.push(`${who}: the label covers the title`);
    if (art.matches('.is-row') && [a, box(cover.querySelector('b'))].some(e => meet(l, e)))
      bad.push(`${who}: the label covers the row`);
  }
  return bad }"""
# Text below the contrast, whatever fades around it
FAINT = """min => {
  const bad = [], pen = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
  const ink = c => { pen.clearRect(0, 0, 1, 1); pen.fillStyle = c; pen.fillRect(0, 0, 1, 1); return [...pen.getImageData(0, 0, 1, 1).data] };
  const lum = rgb => { const [r, g, b] = rgb.map(v => (v /= 255) <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4);
    return .2126 * r + .7152 * g + .0722 * b };
  const over = (top, under, alpha) => under.map((v, i) => top[i] * alpha + v * (1 - alpha));
  for (const text of document.querySelectorAll('.cover-title, .cover em, .cover b, .cover small')) {
    const up = []; for (let e = text; e; e = e.parentElement) up.unshift(e);
    let ground = [255, 255, 255], fade = 1;
    for (const e of up) { const s = getComputedStyle(e), c = ink(s.backgroundColor);
      fade *= +s.opacity; ground = over(c, ground, c[3] / 255 * fade) }
    const [low, high] = [lum(ground), lum(over(ink(getComputedStyle(text).color), ground, fade))].sort((x, y) => x - y);
    const ratio = (high + .05) / (low + .05);
    if (ratio < min) bad.push(`${text.closest('.cover')?.className ?? 'row'} ${text.className || text.tagName}: ${ratio.toFixed(2)}:1`);
  }
  return bad }"""
# One cover of each kind, for the mouse
HOVERED = ".cover-wall:first-of-type .cover:has(.cover-title):has(em)"


def cover_titles(page, js):
    """Title, label and check box stand clear of each other and are readable, the small cover stays square."""
    open_page(page, js, COVERS)
    # Every face by name: fonts.ready does not wait for one no text has asked for yet
    page.evaluate("() => Promise.all([...document.fonts].map(face => face.load()))")
    bad = []
    for theme in themes(page):
        for width in WIDTHS:
            page.set_viewport_size({"width": width, "height": 800})
            bad += [f"{theme} {width}px: {fault}" for fault in page.evaluate(COVER_FAULTS)]
        bad += [f"{theme}: {fault}" for fault in page.evaluate(FAINT, MIN_TEXT)]
        for kind in (":not(.is-missing)", ".is-missing"):
            page.locator(HOVERED + kind).first.hover()
            bad += [f"{theme}: hovered {fault}" for fault in page.evaluate(FAINT, MIN_TEXT)]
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
    bad = set()
    for theme, width in product(themes(page), PHONE_WIDTHS):
        page.set_viewport_size({"width": width, "height": 800})
        bad |= set(page.evaluate(LABEL_FAULTS, [BAR_PX, GAP_PX]))
    return "; ".join(sorted(bad))


CHECKS = {"segment links": segment_links, "cover titles": cover_titles, "diff cards": diff_cards}

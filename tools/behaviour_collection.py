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


SHORT, LONG = "Nebel", "Die Gärtnerin von Tolm und der lange Winter"
ART = '<span class="cover-art{row}"><span class="cover-title" aria-hidden="true">{title}</span></span>'
CHECK = '<label class="check"><input type="checkbox" aria-label="Select"><span class="check-box"></span></label>'
COVER = '<a class="cover" href="#">' + ART + "<b>{title}</b><small>Nora Feldkamp</small></a>"
CELLS = "".join(f'<div class="cover-cell">{check}{COVER.format(row="", title=title)}</div>'
                for check, title in product(("", CHECK), (SHORT, LONG, "Containerhafen")))
ROW_ART = "".join(ART.format(row=" is-row", title=title) for title in (SHORT, LONG))
COVERS = (
    FONTS
    + f'<div class="cover-wall">{CELLS}</div><div class="cover-wall has-two-lines">{CELLS}</div>'
    # In rows higher than the picture, which would stretch it
    + f'<div style="display:flex;height:5rem">{ROW_ART}<b>{LONG}</b></div>'
    + f'<div style="display:grid;grid-template-columns:auto auto 1fr;height:5rem">{ROW_ART}<b>{LONG}</b></div>'
    + f'<table class="table"><tbody><tr><td>{ROW_ART}</td><td>{LONG}</td></tr></tbody></table>'
)
# Covers that are not square, titles outside their area or under the check box
COVER_FAULTS = """() => {
  const bad = [], box = e => e.getBoundingClientRect();
  for (const art of document.querySelectorAll('.cover-art')) {
    const title = art.querySelector('.cover-title'), a = box(art), t = box(title);
    const who = `${art.className} "${title.textContent.slice(0, 10)}"`;
    if (Math.abs(a.width - a.height) > 1) bad.push(`${who} is ${Math.round(a.width)}x${Math.round(a.height)}`);
    if (t.bottom > a.bottom + .5 || t.right > a.right + .5 || !t.height || title.scrollWidth > title.clientWidth + 1)
      bad.push(`${who}: the title leaves the area`);
    const check = art.closest('.cover-cell')?.querySelector(':scope>.check');
    if (!check) continue;
    const c = box(check);
    if (c.right > t.left && c.left < t.right && c.bottom > t.top && c.top < t.bottom)
      bad.push(`${who}: the check box covers the title`);
  }
  return bad }"""


def cover_titles(page, js):
    """Titles stand clear of the check box, the small cover stays square."""
    open_page(page, js, COVERS)
    bad = []
    for theme, width in product(themes(page), WIDTHS):
        page.set_viewport_size({"width": width, "height": 800})
        bad += [f"{theme} {width}px: {fault}" for fault in page.evaluate(COVER_FAULTS)]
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

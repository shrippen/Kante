"""Rows of a list: a .hint-card.is-row, and with a cover an item row (check box, cover, name and
line, state, one button). Part of check-behaviour.py. Each check takes (page, js) and returns what
it missed, empty when all is well; the rows need no script and get none."""
from itertools import product

from behaviour_collection import FAINT, HINTINGS, MIN_TEXT, SPACE_TEXT, SPACINGS, themes
from behaviour_page import load_fonts, open_page

# The break between the one-line row and the phone's is at 640px
WIDTHS = (320, 360, 390, 640, 641, 1100)
FONTS = '<link rel="stylesheet" href="v1/fonts.css">'
PICTURE = '<svg viewBox="0 0 1 1"><rect width="1" height="1" fill="#888"/></svg>'
CHECK = '<label class="check"><input type="checkbox" aria-label="Select"{}><span class="check-box"></span></label>'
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
ACTIONS = '<div class="actions"><button type="button" class="btn btn-outline btn-sm">{}</button></div>'


def row(check, art, text, tier=""):
    name, line, state, word, button = text
    return (f'<li class="hint-card is-row item"{tier}>{check}{art}'
            f'<div class="row-main"><span class="title">{name}</span><span class="meta">{line}</span></div>'
            f'<span class="pill" data-state="{state}">{word}</span>{ACTIONS.format(button)}</li>')


def hint(name):
    """A hint row without a cover, its tier written out: the title must not be squeezed beside it."""
    return (f'<li class="hint-card is-row hint" data-tier="red"><span class="tier">Kritisch</span>'
            f'<div class="row-main"><span class="title">{name}</span><span class="meta">Borg · 3 T</span></div>'
            f'{ACTIONS.format("Erledigt")}</li>')


ROWS = (FONTS + '<div style="padding:0 1rem"><ul class="feed">'
        + "".join(row(check, art, text) for check, art, text in product(CHECKS_OF_ROW, ARTS, TEXTS))
        + row("", ARTS[0], TEXTS[0], ' data-tier="red"') + "".join(hint(text[0]) for text in TEXTS)
        # Hint rows stand in a list of their own, too
        + '</ul><ul style="list-style:none;padding:0">' + "".join(hint(text[0]) for text in TEXTS) + "</ul></div>")
# .feed>li is a grid of two columns; a hint row is a .hint-card first
TEXT = ".hint-card .title, .hint-card .meta, .hint-card .pill, .hint-card .tier"
FAULTS = """() => {
  const bad = [], box = e => e.getBoundingClientRect(), rem = parseFloat(getComputedStyle(document.documentElement).fontSize);
  const meet = (a, b) => a.right > b.left + .5 && a.left < b.right - .5 && a.bottom > b.top + .5 && a.top < b.bottom - .5;
  if (document.documentElement.scrollWidth > innerWidth) bad.push(`the page is ${document.documentElement.scrollWidth - innerWidth}px too wide`);
  for (const row of document.querySelectorAll('.hint-card')) {
    const item = row.matches('.item'), check = row.querySelector('.check'), art = row.querySelector('.cover-art');
    const main = row.querySelector('.row-main'), title = row.querySelector('.title'), meta = row.querySelector('.meta');
    const pill = row.querySelector('.pill'), button = row.querySelector('button'), r = box(row), s = getComputedStyle(row);
    const who = `${item ? 'item' : 'hint'}${check ? (check.querySelector(':checked') ? ' checked' : ' +check') : ''} "${title.textContent.slice(0, 10)}"`;
    const parts = { 'check box': check?.querySelector('.check-box'), cover: art, title, line: meta, state: pill, button };
    const there = Object.entries(parts).filter(([, e]) => e);
    for (const [name, e] of there) {
      if (box(e).left < r.left - .5 || box(e).right > r.right + .5) bad.push(`${who}: the ${name} leaves the row`);
      if (e.scrollWidth > e.clientWidth + 1 && !e.matches('.cover-art, button')) bad.push(`${who}: the ${name} is cut`);
    }
    for (const [i, [a, x]] of there.entries()) for (const [b, y] of there.slice(i + 1))
      if (meet(box(x), box(y))) bad.push(`${who}: the ${a} and the ${b} overlap`);
    const room = r.width - parseFloat(s.paddingLeft) - parseFloat(s.paddingRight);
    // On a phone the name of an item row takes what check box and cover leave; elsewhere 11rem at least
    const beside = item && innerWidth <= 640;
    if (beside ? box(main).right < r.right - parseFloat(s.paddingRight) - 1.5 : box(main).width < Math.min(11 * rem, room) - .5)
      bad.push(`${who}: name and line are squeezed to ${Math.round(box(main).width)}px`);
    button.scrollIntoView({ block: 'center' });
    const b = box(button);
    if (document.elementFromPoint(b.left + b.width / 2, b.top + b.height / 2) !== button) bad.push(`${who}: the button is not reachable`);
    if (!item) continue;
    if (Math.abs(box(art).width - box(art).height) > 1) bad.push(`${who}: the cover is not square`);
    const [m, p] = [box(main), box(pill)];
    if (innerWidth <= 640) {
      if (p.top < m.bottom + .25 * rem) bad.push(`${who}: the state is not set off below the line`);
      if (Math.abs(p.left - m.left) > 1) bad.push(`${who}: the state does not start where the name does`);
    } else if (p.left < m.right - .5 || box(button).left < p.right - .5 || box(button).top > m.bottom || box(button).bottom < m.top) {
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
    if (innerWidth <= 640 && box(button).right < r.right - parseFloat(s.paddingRight) - 1.5) bad.push(`${who}: the button is not at the end`);
    if (!art.firstElementChild) {
      const probe = art.appendChild(document.createElement('i')); probe.style.background = 'var(--bg2)';
      if (getComputedStyle(art).backgroundColor !== getComputedStyle(probe).backgroundColor) bad.push(`${who}: the empty cover is not seen`);
      probe.remove();
    }
    const checked = !!check?.querySelector(':checked');
    const plain = document.querySelector('.item:not([data-tier]):not(:has(:checked))');
    if (checked && !s.boxShadow.includes('inset')) bad.push(`${who}: no mark of the selection`);
    if (checked && s.backgroundImage === getComputedStyle(plain).backgroundImage && s.backgroundColor === getComputedStyle(plain).backgroundColor)
      bad.push(`${who}: the selected row has the ground of the others`);
    if (!checked && !row.dataset.tier && s.boxShadow !== 'none') bad.push(`${who}: a stripe without a tier or a selection`);
    if (row.dataset.tier && !s.boxShadow.includes('inset')) bad.push(`${who}: no stripe for its tier`);
  }
  return bad }"""
# The ring of the focused control: on a check box it is drawn by the box beside the input
RING = """() => { const at = document.activeElement, e = at.matches('input') ? at.nextElementSibling : at;
  const s = getComputedStyle(e), outline = s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) >= 1;
  // A cut button draws its ring inside, as a shadow
  return at === document.body || !(outline || s.boxShadow.includes('inset')) ? `no focus ring on ${at.tagName}` : '' }"""
TABS = 8  # through a row with a check box and on into the next ones


def item_rows(page, _js):
    """Nothing leaves a row or hides another part, at any width; selection, focus and text are visible."""
    bad = []
    for hinting in HINTINGS:
        browser = page.context.browser.browser_type.launch(args=[f"--font-render-hinting={hinting}"])
        own = browser.new_page()
        open_page(own, "", ROWS)
        load_fonts(own)
        for theme in themes(own):
            for width, spacing in product(WIDTHS, SPACINGS):
                own.set_viewport_size({"width": width, "height": 800})
                own.evaluate(SPACE_TEXT, [spacing, TEXT])
                bad += [f"{theme} {width}px {hinting} {spacing}: {fault}" for fault in own.evaluate(FAULTS)]
            bad += [f"{theme}: {fault}" for fault in own.evaluate(FAINT, [MIN_TEXT, TEXT])]
        browser.close()
    open_page(page, "", ROWS)
    for _ in range(TABS):
        page.keyboard.press("Tab")
        if page.evaluate(RING):
            bad.append(f"keyboard: {page.evaluate(RING)}")
    kinds = sorted({fault.split(": ", 1)[1] for fault in bad})
    return f"{len(bad)} faults, e.g. {'; '.join(kinds[:8])}" if bad else ""


CHECKS = {"item rows": item_rows}

"""Checks of check-behaviour.py for covers: style only, but what covers what needs a browser."""
from behaviour_page import open_page
from variants import VARIANTS

MIN_TEXT = 4.5  # WCAG 1.4.3, small text
TITLE = "Die Gärtnerin von Tolm und der lange Winter"
AREA = f'<span class="cover-art"><span class="cover-title" aria-hidden="true">{TITLE}</span></span>'
COVER = '<a class="cover{kind}" href="#" data-case="{kind} {w}px" style="width:{w}px">' + AREA + '{mark}<b>' + TITLE + '</b></a>'
WIDTHS = (90, 168, 260)
COVERS = '<link rel="stylesheet" href="v1/fonts.css">' + "".join(
    COVER.format(kind=kind, w=w, mark=mark) for w in WIDTHS
    for kind, mark in (("", ""), ("", "<em>angekündigt</em>"), (" is-missing", "<em>angekündigt</em>")))

# The title on the area is text: readable, whatever fades around it, and clear of the corner label.
READ = """min => {
  const bad = [], ink = c => { const p = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
    p.fillStyle = c; p.fillRect(0, 0, 1, 1); return [...p.getImageData(0, 0, 1, 1).data] };
  const lum = rgb => { const [r, g, b] = rgb.map(v => (v /= 255) <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4);
    return .2126 * r + .7152 * g + .0722 * b };
  const mix = (top, under, a) => top.map((v, i) => v * a + under[i] * (1 - a));
  const page = ink(getComputedStyle(document.body).backgroundColor).slice(0, 3);
  for (const cover of document.querySelectorAll('[data-case]')) {
    const area = cover.querySelector('.cover-art'), title = area.firstElementChild, label = cover.querySelector('em');
    const fade = +getComputedStyle(area).opacity, [r, g, b, a] = ink(getComputedStyle(area).backgroundColor);
    const ground = mix([r, g, b], page, a / 255 * fade);
    const text = mix(ink(getComputedStyle(title).color).slice(0, 3), ground, fade);
    const [low, high] = [lum(ground), lum(text)].sort((x, y) => x - y), ratio = (high + .05) / (low + .05);
    if (ratio < min) bad.push(`${cover.dataset.case}: the title has ${ratio.toFixed(2)}:1`);
    if (!label) continue;
    const range = document.createRange(); range.selectNodeContents(title);
    const l = label.getBoundingClientRect();
    if ([...range.getClientRects()].some(t => t.right > l.left && t.top < l.bottom - 1 && t.bottom > l.top))
      bad.push(`${cover.dataset.case}: the label covers the title`);
  }
  return bad }"""


def cover_titles(page, js):
    """What is hard to read, per theme."""
    page.set_viewport_size({"width": 900, "height": 900})
    open_page(page, js, COVERS)
    bad = []
    for theme, (data_theme, kante) in VARIANTS.items():
        page.evaluate("([t, k]) => { const d = document.documentElement.dataset;"
                      " delete d.theme; delete d.kante; if (t) d.theme = t; if (k) d.kante = k }", [data_theme, kante])
        page.evaluate("() => document.fonts.ready")
        if found := page.evaluate(READ, MIN_TEXT):
            bad.append(f"{theme}: {len(found)} faults, e.g. {', '.join(found[:3])}")
    return "; ".join(bad)


CHECKS = {"cover titles": cover_titles}

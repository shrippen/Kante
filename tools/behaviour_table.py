"""Tables: heads of number columns, a row with a button, a narrow column, plain check boxes and
radios. Part of check-behaviour.py. Each check takes (page, js) and returns what it missed, empty
when all is well."""
from behaviour_page import DESKTOP, PHONE, open_page

NARROW = 90  # px a column marked .is-tight may take for "12" and its button
TABLE = """<div style="width:900px"><table class="table"><thead><tr><th class="num is-tight">No.</th>
<th>Title</th><th class="num">Length</th></tr></thead><tbody><tr class="group-row"><td colspan="3">Disc 1</td></tr><tr><td class="num is-tight">12
<button type="button" class="btn btn-quiet btn-sm btn-icon">x</button></td><td>Tide</td>
<td class="num">4:12</td></tr></tbody></table></div><input type="radio" checked><progress></progress>"""
CARD, ONE_LINE = 200, 40  # px: a cell of a card has the width of the card and one line
CARDS = """<table class="table cards-sm"><tbody><tr class="group-row"><td colspan="2">Disc 1</td></tr><tr><td class="num is-tight">1234</td>
<td class="num is-tight" data-label="Length">4:12</td></tr></tbody></table>"""
SEEN = """() => {
  const style = (at, what) => getComputedStyle(document.querySelector(at))[what];
  const middle = cell => { const range = document.createRange(); range.selectNodeContents(cell);
    const box = range.getBoundingClientRect(); return box.top + box.height / 2 };
  const [first, title, length] = document.querySelectorAll('tr:last-child>td');
  return { heads: [style('th:nth-child(2)', 'fontFamily'), style('th:last-child', 'fontFamily')],
    align: style('th:last-child', 'textAlign'), width: first.offsetWidth,
    off: Math.max(Math.abs(middle(title) - middle(first)), Math.abs(middle(length) - middle(first))),
    accent: style('input', 'accentColor'), other: style('progress', 'accentColor'),
    line: style('.group-row td', 'borderTopColor'), ground: style('.group-row td', 'backgroundColor') } }"""


def tables(page, js):
    open_page(page, js, TABLE)
    seen = page.evaluate(SEEN)
    missed = []
    if seen["heads"][0] != seen["heads"][1] or seen["align"] != "right":
        missed.append(f"the head of a number column: {seen['heads']}, {seen['align']}")
    if seen["off"] > 2:
        missed.append(f"text stands {seen['off']} px off the button of its row")
    if seen["width"] > NARROW:
        missed.append(f"the narrow column is {seen['width']} px wide")
    if seen["accent"] == "auto":
        missed.append("a plain radio has the colour of the browser")
    if seen["other"] != "auto":
        missed.append("a plain progress bar lost the contrast to its rail")
    if seen["line"] == seen["ground"]:
        missed.append("no line between the head and a group row")
    return "; ".join(missed)


def cards(page, js):
    """On a phone a row is a card: a narrow column has the room of the others there."""
    page.set_viewport_size(PHONE)
    try:
        open_page(page, js, CARDS)
        bar = page.evaluate("getComputedStyle(document.querySelector('.group-row td')).boxShadow")
        widths = page.evaluate("[...document.querySelectorAll('td')].map(td => td.offsetWidth)")
        lines = page.evaluate("[...document.querySelectorAll('td')].map(td => td.offsetHeight)")
    finally:
        page.set_viewport_size(DESKTOP)
    if bar != "none":
        return "the bar of a group row lies on its text"
    if min(widths) < CARD or max(lines) > ONE_LINE:
        return f"cells {widths} px wide, {lines} px high"
    return ""


CHECKS = {"tables": tables, "table cards": cards}

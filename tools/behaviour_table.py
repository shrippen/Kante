"""Tables: heads of number columns, a row with a button, a narrow column, plain check boxes and
radios. Part of check-behaviour.py. Each check takes (page, js) and returns what it missed, empty
when all is well."""
from behaviour_page import open_page

NARROW = 90  # px a column marked .is-tight may take for "12" and its button
TABLE = """<div style="width:900px"><table class="table"><thead><tr><th class="num is-tight">No.</th>
<th>Title</th><th class="num">Length</th></tr></thead><tbody><tr><td class="num is-tight">12
<button type="button" class="btn btn-quiet btn-sm btn-icon">x</button></td><td>Tide</td>
<td class="num">4:12</td></tr></tbody></table></div><input type="radio" checked>"""
SEEN = """() => {
  const style = (at, what) => getComputedStyle(document.querySelector(at))[what];
  const middle = cell => { const range = document.createRange(); range.selectNodeContents(cell);
    const box = range.getBoundingClientRect(); return box.top + box.height / 2 };
  const [first, title, length] = document.querySelectorAll('td');
  return { heads: [style('th:nth-child(2)', 'fontFamily'), style('th:last-child', 'fontFamily')],
    align: style('th:last-child', 'textAlign'), width: first.offsetWidth,
    off: Math.max(Math.abs(middle(title) - middle(first)), Math.abs(middle(length) - middle(first))),
    accent: style('input', 'accentColor') } }"""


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
    return "; ".join(missed)


CHECKS = {"tables": tables}

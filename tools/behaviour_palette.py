"""The command palette: groups and long names, rows under a finger, forced colours, and in a
dialog. Part of check-behaviour.py. Each check takes (page, js) and returns what it missed, empty
when all is well; the palette needs no script of Kante's."""
from behaviour_page import PHONE, open_page
from variants import VARIANTS

FINGER = 44             # px, the least height of a row under a finger
CLEAR = "rgba(0, 0, 0, 0)"
ROW = ('<a class="r" href="#r"{}><span>{}</span><small>{}</small></a>')
LONG = "A title that goes on and on about the harbour and the sea beyond it, and on"
ROWS = ROW.format(' aria-selected="true"', "Short", "Ann") + ROW.format("", LONG, "Oda Brink of the North")
GROUPS = f'<div class="g" role="group" aria-label="Albums"><p class="h">Albums</p>{ROWS}{ROWS * 8}</div>'
PALETTE = f'<div class="palette"><div class="q"><input class="input" aria-label="Search"></div><div class="l">{GROUPS}</div></div>'
DIALOG = f'<dialog class="dialog">{PALETTE}<div class="dialog-actions"><button class="btn">Close</button></div></dialog>'
# Set the variant's root attributes, open the dialog.
OPEN = """([theme, kante]) => { const root = document.documentElement
  if (theme) root.dataset.theme = theme
  if (kante) root.dataset.kante = kante
  document.querySelector('dialog')?.showModal() }"""


def opened(page, body, variant=(None, None), **context):
    """A page of its own with the body, in the variant; context for the browser."""
    own = page.context.browser.new_page(viewport=PHONE, **context)
    open_page(own, "", body)
    own.evaluate(OPEN, list(variant))
    own.wait_for_timeout(400)  # entrances
    return own


def rows(page, _js):
    """Rows of a group are rows, a long name keeps the small text whole, and a finger has room."""
    own = opened(page, PALETTE, has_touch=True, is_mobile=True)
    found = own.evaluate("""() => [...document.querySelectorAll('.r')].slice(0, 2).map((row) => {
      const small = row.querySelector('small'), name = row.querySelector('span')
      return { display: getComputedStyle(row).display, height: row.offsetHeight,
        lines: small.getClientRects().length, tall: small.offsetHeight,
        below: small.getBoundingClientRect().top >= name.getBoundingClientRect().bottom,
        wide: row.scrollWidth > row.clientWidth } })""")
    own.close()
    short, long = found
    bad = [f"a row in a group is {short['display']}"] if short["display"] != "flex" else []
    bad += [f"a row of {row['height']} px under a finger" for row in found if row["height"] < FINGER]
    if short["below"]:
        bad.append("beside a short name the small text goes below")
    if not long["below"] or long["tall"] > short["tall"] or long["wide"]:
        bad.append(f"beside a long name the small text breaks or sticks out: {long}")
    return "; ".join(bad)


def in_dialog(page, _js):
    """In a dialog: no second frame, the field stays while the list scrolls, in every variant."""
    bad = []
    for name, variant in VARIANTS.items():
        own = opened(page, DIALOG, variant)
        found = own.evaluate("""() => { const dialog = document.querySelector('dialog'), list = dialog.querySelector('.l')
          const style = getComputedStyle(dialog.querySelector('.palette'))
          list.scrollTop = 1000
          return { ground: style.backgroundColor, bar: style.borderTopWidth, cut: style.clipPath, scrolled: list.scrollTop, whole: dialog.scrollHeight - dialog.clientHeight,
            field: dialog.querySelector('input').getBoundingClientRect().top >= dialog.getBoundingClientRect().top } }""")
        own.close()
        if found["bar"] != "0px" or found["cut"] != "none":
            bad.append(f"{name}: a second frame, bar {found['bar']}, cut {found['cut']}")
        if found["ground"] != CLEAR:
            bad.append(f"{name}: the palette covers the dialog's frame with {found['ground']}")
        if not found["scrolled"] or found["whole"] > 1 or not found["field"]:
            bad.append(f"{name}: not the list alone scrolls: {found}")
    return "; ".join(bad)


def in_detail(page, _js):
    """A detail dialog has no padding to span: the palette ends at its edges."""
    own = opened(page, DIALOG.replace('class="dialog"', 'class="dialog detail"'))
    over = own.evaluate("() => { const d = document.querySelector('dialog'); return d.scrollWidth - d.clientWidth }")
    own.close()
    return f"the palette sticks out of a detail dialog by {over} px" if over else ""


def forced(page, _js):
    """With forced colours the marked row and the focused field still show."""
    own = opened(page, PALETTE, forced_colors="active")
    own.keyboard.press("Tab")
    found = own.evaluate("""() => ['.input', '.r[aria-selected="true"]', '.r:not([aria-selected])']
      .map((s) => getComputedStyle(document.querySelector(s)).outlineStyle)""")
    own.close()
    if found != ["solid", "solid", "none"]:
        return f"outlines of field, marked and other row: {found}"
    return ""


CHECKS = {"palette rows": rows, "palette in a dialog": in_dialog, "palette in a detail dialog": in_detail,
          "palette forced": forced}

"""Checks of check-behaviour.py for the controls of shrippen.js: phone menu, filter panel,
suggestions under a field, copy button, curve editor."""
from behaviour_page import DESKTOP, HOST, PHONE, WAIT_MS, Miss, expect, open_page

COMMAND = "pipx install shrippen-tool"

MENU = """<nav class="nav"><button class="nav-burger" aria-controls="menu" aria-expanded="false">Menu</button></nav>
<dialog class="nav-drawer" id="menu"><div class="nav-drawer-head">Brand <button data-drawer-close>Close</button></div>
<nav class="nav-drawer-list"><a href="#one">One</a></nav></dialog>"""

FILTER = """<div class="filter-layout"><aside class="filter-side" id="f"><input class="input" id="q"></aside>
<div class="filter-main"><div class="filter-head">
<button class="btn filter-toggle" aria-controls="f" aria-expanded="false">Filter</button></div></div></div>"""

# The button in the head of the page, away from the panel
FILTER_AWAY = """<div class="page-head"><button class="btn filter-toggle" aria-controls="f" aria-expanded="false">Filter</button></div>
<div class="filter-layout"><aside class="filter-side" id="f"><input class="input" id="q"></aside><div class="filter-main"></div></div>
<div class="filter-layout"><aside class="filter-side" id="other">x</aside><div class="filter-main"></div></div>"""

FIELDS = """<input class="input" id="sup"><p class="field-suggest" data-suggest-for="sup">
<button type="button" class="field-suggest-pick">Kabelwerk</button>
<button type="button" class="field-suggest-pick">Netzhafen</button></p>
<select class="select" id="cat"><option value="">-</option><option value="c1">Technik</option>
<option value="c2">Hosting</option></select><p class="field-suggest" data-suggest-for="cat">
<button type="button" class="field-suggest-pick" data-value="c2">Hosting</button></p>
<input class="input" id="off" disabled><p class="field-suggest" data-suggest-for="off">
<button type="button" class="field-suggest-pick">Never</button></p>"""

LONG = "A short explanation that takes a few lines on a phone, so its box is as wide as it may be. " * 2
HELP = "".join(f"""<div style="padding-left:{left}">Term
<details class="help {side}"><summary aria-label="Help">?</summary><span class="help-text">{LONG}</span></details></div>"""
               for left, side in (("0", ""), ("60vw", ""), ("85vw", ""), ("0", "is-right"), ("85vw", "is-right")))

# What the app's own handlers hear, e.g. "input:sup=Kabelwerk".
HEAR = """() => { window.heard = []; ['input', 'change'].forEach(type =>
  document.addEventListener(type, e => window.heard.push(type + ':' + e.target.id + '=' + e.target.value))) }"""
TAKEN = """([field, pick, value, pressed]) => document.getElementById(field).value === value &&
  document.querySelectorAll('[data-suggest-for="' + field + '"] button')[pick].getAttribute('aria-pressed') === pressed"""

CURVE = """<div style="width:400px"><svg class="curve" data-editable viewBox="0 0 200 100"
data-x-min="0" data-x-max="100" data-y-min="0" data-y-max="100" data-step="5">
<rect class="frame" x="0" y="0" width="200" height="100"/><polyline class="line"/>
<rect class="pt" width="10" height="10" data-x="20" data-y="20"/>
<rect class="pt" width="10" height="10" data-x="50" data-y="40"/>
<rect class="pt" width="10" height="10" data-x="80" data-y="80"/></svg></div>"""

# The middle point: its values, what a screen reader hears, the line through it and the app's event.
POINT = """([x, y]) => { const svg = document.querySelector('svg.curve'), pt = svg.querySelectorAll('.pt')[1];
  return pt.dataset.x === String(x) && pt.dataset.y === String(y) && pt.getAttribute('aria-valuetext') === x + ' → ' + y
    && svg.querySelector('.line').getAttribute('points').split(' ')[2] === (2 * x) + ',' + (100 - y)
    && JSON.stringify(window.changed && window.changed[1]) === JSON.stringify({ x, y }) }"""


def menu_shut(page, how):
    """The drawer is gone, the button says so and has the focus."""
    expect(page, """() => !document.getElementById('menu').open && !document.getElementById('menu').offsetWidth
      && document.querySelector('.nav-burger').getAttribute('aria-expanded') === 'false'
      && document.activeElement.matches('.nav-burger')""", f"{how} did not close the menu and return to its button")


def menu_open(page):
    page.click(".nav-burger")
    expect(page, """() => document.getElementById('menu').matches(':modal') && document.getElementById('menu').offsetWidth
      && document.querySelector('.nav-burger').getAttribute('aria-expanded') === 'true'""", "the menu button did not open the menu")


def menu(page, js):
    """Open the phone menu; close it by its button, Escape, a click beside it and a wider window."""
    page.set_viewport_size(PHONE)
    open_page(page, js, MENU)

    menu_open(page)
    page.click("[data-drawer-close]")
    menu_shut(page, "the close button")

    menu_open(page)
    page.keyboard.press("Escape")
    menu_shut(page, "Escape")

    menu_open(page)
    page.click(".nav-drawer-head", position={"x": 5, "y": 5})
    expect(page, "() => document.getElementById('menu').open", "a click inside closed the menu")
    page.mouse.click(PHONE["width"] - 10, PHONE["height"] / 2)
    menu_shut(page, "a click beside it")

    menu_open(page)
    page.set_viewport_size(DESKTOP)
    expect(page, "() => !document.getElementById('menu').open", "the menu stayed open in a wide window")
    return ""


def panel(page, shown, what):
    expect(page, """shown => Boolean(document.getElementById('f').offsetWidth) === shown
      && document.querySelector('.filter-toggle').getAttribute('aria-expanded') === String(shown)""", what, shown)


def filters(page, js):
    """The filter button shows the panel and hides it again; Escape in the panel closes it."""
    page.set_viewport_size(PHONE)
    open_page(page, js, FILTER_AWAY)
    page.click(".filter-toggle")
    panel(page, True, "a filter button away from the panel did not show it")
    expect(page, "() => !document.getElementById('other').offsetWidth", "it showed another panel too")
    page.keyboard.press("Escape")
    panel(page, False, "Escape did not close the panel of a button away from it")
    page.click(".filter-toggle")
    page.click(".filter-toggle")
    panel(page, False, "a second click did not close the panel of a button away from it")

    open_page(page, js, FILTER)
    panel(page, False, "the panel shows before a click")

    page.click(".filter-toggle")
    panel(page, True, "the filter button did not show the panel")
    expect(page, "() => document.activeElement.id === 'q'", "the focus did not move into the panel")

    page.keyboard.press("Escape")
    panel(page, False, "Escape did not close the panel")
    expect(page, "() => document.activeElement.matches('.filter-toggle')", "Escape did not return to the button")

    page.click(".filter-toggle")
    page.click(".filter-toggle")
    panel(page, False, "a second click did not close the panel")
    return ""


def suggestions(page, js):
    """A pick fills its field as if typed; the picks follow what is typed or chosen."""
    open_page(page, js, FIELDS)
    page.evaluate(HEAR)

    page.click("text=Kabelwerk")
    expect(page, TAKEN, "a click on a suggestion did not fill the field and mark the pick", ["sup", 0, "Kabelwerk", "true"])
    expect(page, "() => window.heard.join() === 'input:sup=Kabelwerk,change:sup=Kabelwerk'",
           "the app did not hear input and change")

    page.fill("#sup", "Kabel")
    expect(page, TAKEN, "typing over a taken value left it taken", ["sup", 0, "Kabel", "false"])
    page.fill("#sup", "Netzhafen")
    expect(page, TAKEN, "typing a suggested value did not mark it", ["sup", 1, "Netzhafen", "true"])

    page.fill("#sup", "")
    page.press("#sup", "Tab")
    page.keyboard.press("Enter")
    expect(page, TAKEN, "Tab and Enter did not take the suggestion", ["sup", 0, "Kabelwerk", "true"])

    page.click("[data-suggest-for=cat] button")
    expect(page, TAKEN, "a suggestion did not choose the option", ["cat", 0, "c2", "true"])
    page.press("#cat", "ArrowUp")
    expect(page, TAKEN, "the arrow key in the list left the pick taken", ["cat", 0, "c1", "false"])

    page.click("text=Never")
    expect(page, "() => document.getElementById('off').value === ''", "a disabled field was filled")
    return ""


def copy(page, js):
    """The command is in the clipboard, the button shows the tick and loses it again."""
    page.context.grant_permissions(["clipboard-read", "clipboard-write"], origin=HOST.rstrip("/"))
    open_page(page, js, f'<div class="cmd-row"><div class="cmd-box"> {COMMAND} </div>'
                        '<button class="copy-btn" type="button" aria-label="Copy"><svg></svg></button></div>')
    page.evaluate("() => navigator.clipboard.writeText('')")

    page.click(".copy-btn")
    ticked = "() => getComputedStyle(document.querySelector('.copy-btn'), '::after').borderRightStyle === 'solid'"
    expect(page, ticked, "no tick after the click")
    held = page.evaluate("navigator.clipboard.readText()")
    if held != COMMAND:
        raise Miss(f"the clipboard does not hold the command: {held!r}")
    expect(page, "() => !document.querySelector('.copy-btn.copied')", "the tick stayed")
    return ""


def glide(page, x, y, at_point=lambda: None):
    """Move the mouse from the middle point to the values x, y; at_point runs on the point."""
    box = page.locator("svg.curve").bounding_box()
    page.locator(".pt").nth(1).hover()
    at_point()
    page.mouse.move(box["x"] + x / 100 * box["width"], box["y"] + (100 - y) / 100 * box["height"], steps=4)


def drag(page, x, y):
    """Drag the middle point to the values x, y."""
    glide(page, x, y, page.mouse.down)
    page.mouse.up()


def curve(page, js):
    """A dragged point takes the new value in steps, between its neighbours; arrows move it."""
    open_page(page, js, CURVE)
    page.evaluate("() => document.querySelector('svg.curve').addEventListener('change', e => { window.changed = e.detail })")

    drag(page, 61, 69)
    expect(page, POINT, "dragging did not set the value to 60, 70", [60, 70])
    drag(page, 100, 100)
    expect(page, POINT, "a point passed its neighbour (expected 75, 80)", [75, 80])

    page.keyboard.press("ArrowLeft")
    page.keyboard.press("ArrowDown")
    expect(page, POINT, "the arrow keys did not move the point to 70, 75", [70, 75])
    glide(page, 70, 71)  # still on the point: off it, no event reaches it
    expect(page, POINT, "the point followed the released pointer", [70, 75])
    return ""


def help_text(page, js):
    """An explanation stays inside the window wherever its "?" stands, also after turning the phone.
    The page stays as wide as the phone: a wider one zooms out and carries fixed bars out of sight."""
    inside = """n => { const r = document.querySelectorAll('.help-text')[n].getBoundingClientRect();
      return r.width > 0 && r.left >= 0 && r.right <= document.documentElement.clientWidth }"""
    turned = {"width": PHONE["height"], "height": PHONE["width"]}
    phone = page.context.browser.new_context(viewport=PHONE, is_mobile=True, has_touch=True).new_page()
    phone.set_default_timeout(WAIT_MS)
    marks = phone.locator("details.help > summary")
    try:
        # before any turning: after it innerWidth no longer shows a page that is too wide
        open_page(phone, js, HELP)
        for n in range(marks.count()):
            marks.nth(n).click()
            expect(phone, inside, f"explanation {n + 1} sticks out of the window", n)
            expect(phone, "width => innerWidth === width", f"explanation {n + 1} widens the page", PHONE["width"])
            marks.nth(n).click()

        # opened on its side, then upright: there is less room than it was moved for
        phone.reload()
        for n in range(marks.count()):
            phone.set_viewport_size(turned)
            marks.nth(n).click()
            expect(phone, inside, f"explanation {n + 1} sticks out of the phone on its side", n)
            phone.set_viewport_size(PHONE)
            expect(phone, inside, f"explanation {n + 1} sticks out after turning the phone", n)
            marks.nth(n).click()
    finally:
        phone.context.close()
    return ""


CHECKS = {"phone menu": menu, "filter panel": filters, "suggestions": suggestions,
          "copy button": copy, "curve editor": curve, "explanation": help_text}

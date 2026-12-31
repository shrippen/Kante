"""The player bar with the other things at the lower edge: toasts, fixed and sticky bars, the phone
menu; its signs in forced colours and its bar in Gold. Part of check-behaviour.py. Each check takes
(page, js) and returns what it missed, empty when all is well; the bar needs no script of Kante's."""
import re
from itertools import product

from behaviour_page import DESKTOP, PHONE, open_page

NAV = '<nav class="bottom-nav"><a href="#a">A</a><a href="#b">B</a></nav>'
BARS = ("bulk-bar", "editbar")
BUTTON = '<button type="button" class="btn btn-sm btn-icon"{}><span class="media-icon" data-icon="{}"></span></button>'
PLAYER = ('<div class="player-bar"><a class="player-title" href="#a">Title</a><div class="btn-row">'
          + BUTTON.format("", "back") + BUTTON.format(" disabled", "next") + "</div></div>")
TOAST = '<div class="toast-stack"><div class="toast">Saved</div></div>'
COVER = "<div data-covers-bar></div>"
# What an app does: it tells the height of the player bar.
MEASURE = """() => document.documentElement.style.setProperty('--player-h',
  document.querySelector('.player-bar').offsetHeight + 'px')"""
# Top and bottom of each thing at the lower edge, and the window's height.
BOXES = """() => Object.fromEntries(['.bulk-bar', '.editbar', '.player-bar', '.bottom-nav', '.toast', 'html']
  .map((s) => [s, document.querySelector(s)?.getBoundingClientRect()]).filter(([, r]) => r)
  .map(([s, r]) => [s.slice(1) || s, { top: r.top, bottom: r.bottom }]).concat([['window', innerHeight]]))"""
SAFE = 34  # px a phone keeps free at its lower edge
COVERED_MAX = 24  # px between a toast held down and the window's edge


def laid(page, size, body, measured=True, safe=0):
    own = page.context.browser.new_page(viewport=size)
    if safe:
        own.context.new_cdp_session(own).send("Emulation.setSafeAreaInsetsOverride", {"insets": {"bottom": safe}})
    open_page(own, "", body)
    if measured:
        own.evaluate(MEASURE)
    own.wait_for_timeout(400)  # entrances
    boxes = own.evaluate(BOXES)
    own.close()
    return boxes


def stacked(boxes, names):
    """Each of the named things, top to bottom, ends above the next one."""
    found = [name for name in names if name in boxes]
    return [f"{upper} ({boxes[upper]['bottom']:.0f}) covers {lower} ({boxes[lower]['top']:.0f})"
            for upper, lower in zip(found, found[1:]) if boxes[upper]["bottom"] > boxes[lower]["top"] + .5]


def stack(page, _js):
    """Toast, fixed bar, player bar and phone menu stand one above the other."""
    bad = []
    for bar, size, nav in product(BARS, (PHONE, DESKTOP), (NAV, "")):
        body = f'{nav}<div class="{bar} is-fixed"><span>Bar</span></div>{PLAYER}{TOAST}'
        boxes = laid(page, size, body)
        where = f"{bar} {size['width']}px{' with menu' if nav else ''}"
        menu = ["bottom-nav"] if nav and size == PHONE else []
        bad += [f"{where}: {fault}" for fault in stacked(boxes, ["toast", bar, "player-bar", *menu])]

        covered = laid(page, size, body + COVER)
        if covered["window"] - covered["toast"]["bottom"] > COVERED_MAX:
            bad.append(f"{where}: under a cover the toast stays up")
    return "; ".join(bad)


def without_player(page, _js):
    """A phone with its menu: a fixed bar stands above it, the toast above the bar."""
    bad = []
    for bar in BARS:
        boxes = laid(page, PHONE, f'{NAV}<div class="{bar} is-fixed"><span>Bar</span></div>{TOAST}', measured=False)
        bad += stacked(boxes, ["toast", bar, "bottom-nav"])
    return "; ".join(bad)


def sticky_and_unmeasured(page, _js):
    """An edit bar that sticks to the top is not pulled to the player; before the app has measured, a
    phone keeps two rows free."""
    bad = []
    below = laid(page, DESKTOP, f'<p style="height:3000px"></p><div class="editbar is-sticky"><span>Bar</span></div>{PLAYER}')
    if below["editbar"]["top"] < below["window"]:
        bad.append(f"the sticky edit bar is pulled up to {below['editbar']['top']:.0f} px")
    free = laid(page, PHONE, f'<div class="bulk-bar is-fixed"><span>Bar</span></div>{PLAYER}', measured=False)
    bad += stacked(free, ["bulk-bar", "player-bar"])
    return "; ".join(bad)


def safe_edge(page, _js):
    """With a safe lower edge nothing covers another either, measured or not."""
    bad = []
    for bar, size, nav, measured in product(BARS, (PHONE, DESKTOP), (NAV, ""), (True, False)):
        boxes = laid(page, size, f'{nav}<div class="{bar} is-fixed"><span>Bar</span></div>{PLAYER}{TOAST}', measured, SAFE)
        where = f"{bar} {size['width']}px{' with menu' if nav else ''}{'' if measured else ' unmeasured'}"
        bad += [f"{where}: {fault}" for fault in stacked(boxes, ["toast", bar, "player-bar"])]
    return "; ".join(bad)


NOW = ('<a class="player-now" href="#a"><span class="cover-art is-row"></span>'
       '<span><b>A title far too long for the room there is</b><small>Artist</small></span></a>')
FULL = ('<div class="player-bar">' + NOW + '<div class="btn-row">' + BUTTON.format("", "back")
        + BUTTON.format("", "play") + BUTTON.format("", "next")
        + '</div><div class="range"><div class="range-row"><input type="range"><output class="range-out">'
        '1:23:45 / 10:00:00</output></div></div><div class="player-volume">' + BUTTON.format("", "volume")
        + '<div class="range"><input type="range" max="100"></div></div>'
        '<button type="button" class="btn btn-quiet btn-sm btn-icon player-close">x</button></div>')
PARTS = """() => [...document.querySelector('.player-bar').children].map((e) => e.getBoundingClientRect())
  .map((r) => [r.left, r.top, r.right, r.bottom])"""
ROW_WIDTHS = (641, 800, 900, 1280)
PHONE_MAX = 640
SLIDER_MIN = 901  # below it the room goes to the time, the button stays
TIME_MIN = 90


def cover_and_volume(page, _js):
    """With cover and volume the bar is one row from 641px, nothing on another, as high as the cover
    asks; a phone has no volume, a narrow window only its button."""
    bad = []
    for width in (390, *ROW_WIDTHS):
        open_page(page, "", FULL)
        page.set_viewport_size({"width": width, "height": 700})
        boxes = page.evaluate(PARTS)
        for i, a in enumerate(boxes):
            for b in boxes[i + 1:]:
                if a[0] < b[2] - .5 and b[0] < a[2] - .5 and a[1] < b[3] - .5 and b[1] < a[3] - .5:
                    bad.append(f"{width}px: parts overlap")
        if page.locator(".player-volume>.range").is_visible() != (width >= SLIDER_MIN):
            bad.append(f"{width}px: volume slider")
        if page.locator(".player-volume").is_visible() != (width > PHONE_MAX):
            bad.append(f"{width}px: mute button")
        if page.locator(".player-bar>.range input").bounding_box()["width"] < TIME_MIN:
            bad.append(f"{width}px: the time slider is too short to use")
        if width <= PHONE_MAX:
            now = page.locator(".player-now").bounding_box()["height"]
            close = page.locator(".player-close").bounding_box()["height"]
            if now > close + .5:
                bad.append(f"{width}px: the title row is {now:.0f}px, the close button {close:.0f}px")
            continue
        over = page.evaluate("""() => { const h = (s) => document.querySelector(s).getBoundingClientRect().height;
          return h('.player-bar') - h('.player-now>.cover-art') }""")
        if over > 24:
            bad.append(f"{width}px: the bar is {over:.0f}px higher than the cover")
    return "; ".join(bad)


def title_alone(page, _js):
    """A bar without volume keeps the size of its time in a narrow window."""
    size = "() => { const s = getComputedStyle(document.querySelector('.range-out')); return s.fontSize }"
    open_page(page, "", re.sub('<div class="player-volume">.*?</div></div>', "", FULL))
    sizes = set()
    for width in (390, *ROW_WIDTHS):
        page.set_viewport_size({"width": width, "height": 700})
        sizes.add(page.evaluate(size))
    return "" if len(sizes) == 1 else f"the time is {sorted(sizes)} high"


def signs_forced(page, _js):
    """In forced colours the signs of the buttons show, of a disabled one too; the buttons and the bar
    have an edge."""
    open_page(page, "", PLAYER)
    page.emulate_media(forced_colors="active")
    bad = []
    for icon in page.locator(".media-icon").all():
        box = icon.bounding_box()
        shown = page.screenshot(clip=box)
        icon.evaluate("(e) => e.style.visibility = 'hidden'")
        if shown == page.screenshot(clip=box):
            bad.append(f"{icon.get_attribute('data-icon')} is not seen")
    for edged in page.locator(".player-bar, .player-bar .btn").all():
        if edged.evaluate("(e) => getComputedStyle(e).borderTopWidth") == "0px":
            bad.append(f"no edge: {edged.get_attribute('class')}")
    return "; ".join(bad)


def gold_bar(page, _js):
    """Gold takes the player bar's line as thin as that of the bulk bar."""
    open_page(page, "", f'<div class="bulk-bar">x</div>{PLAYER}')
    page.evaluate("document.documentElement.dataset.kante = 'gold'")
    bulk, player = (page.locator(s).evaluate("(e) => getComputedStyle(e).borderTopWidth")
                    for s in (".bulk-bar", ".player-bar"))
    return "" if bulk == player else f"player bar {player}, bulk bar {bulk}"


def wrapped_bulk(page, _js):
    """On a phone every button of a wrapped bulk bar lies inside it; without the class the bar scrolls."""
    buttons = "".join(f'<button class="btn btn-sm">Action number {n}</button>' for n in range(5))
    bad = []
    for name, scrolls in (("bulk-bar is-fixed is-wrapped", False), ("bulk-bar is-fixed", True)):
        open_page(page, "", f'<div class="{name}"><span class="n">3</span>{buttons}</div>')
        page.set_viewport_size(PHONE)
        wide = page.locator(".bulk-bar").evaluate("(e) => e.scrollWidth > e.clientWidth")
        if wide != scrolls:
            bad.append(f"{name}: {'scrolls' if wide else 'does not scroll'}")
    # An app that wraps its bar by a class of its own still does.
    open_page(page, "", '<style>.own{flex-wrap:wrap}</style><div class="bulk-bar own">x</div>')
    page.set_viewport_size(PHONE)
    if page.locator(".own").evaluate("(e) => getComputedStyle(e).flexWrap") != "wrap":
        bad.append("a class of the app no longer wraps the bar")
    return "; ".join(bad)


CHECKS = {"bulk bar wrapped": wrapped_bulk, "player stack": stack, "bars over phone menu": without_player, "player sticky and fallback": sticky_and_unmeasured,
          "player safe edge": safe_edge, "player cover and volume": cover_and_volume, "player title alone": title_alone,
          "media signs forced": signs_forced, "player gold": gold_bar}

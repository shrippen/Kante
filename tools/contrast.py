"""Text contrast of parts that were too faint before, computed from the sources without a browser.

Cascades every rule of css/ that matches the part, resolves its colour in every theme of
tokens/variables.css and lays translucent tints over their ground. A rule that asks for more
around the part (".sheet .pill") is measured there too, if it names the part. check-tokens.py
runs it.
"""
import re
from pathlib import Path

from css_selectors import compounds, fits, simples, specificity, unfold

KANTE = Path(__file__).resolve().parent.parent
MIN_TEXT = 4.5  # WCAG 1.4.3, small text
LIGHT, KANTE_LIGHT, GOLD = ':root[data-theme="light"]', ':root[data-kante="light"]', ':root[data-kante="gold"]'
DARK_MEDIA = "@media (prefers-color-scheme: dark)"
# name -> (attributes of <html>, the theme's token blocks on top of :root)
THEMES = {
    "dark": ({}, ()),
    "Leinen": ({"data-theme": "light"}, (LIGHT,)),
    "Kante Light, light": ({"data-kante": "light"}, (KANTE_LIGHT,)),
    "Kante Light, dark": ({"data-kante": "light"}, (KANTE_LIGHT, DARK_MEDIA)),
    "Kante Gold": ({"data-kante": "gold"}, (GOLD,)),
}
# A compound that names one of these and does not fit <html> belongs to another theme
THEME_MARKS = (":root", "data-theme", "data-kante")
STATES = ((), (":hover",), (":focus", ":focus-visible"))
PAGE, CARD = "var(--bg-void)", "var(--bg-panel)"  # .tile, .sheet, .status, .dialog, .menu
# What a label lies on, bottom layer first: ground, hovered and selected table row
LABEL_GROUNDS = ((PAGE,), (CARD,), (PAGE, "var(--tint-1)"), (CARD, "var(--tint-1)"), ("var(--cyan-tint)",))
CUSTOM = re.compile(r"(--[\w-]+)\s*:\s*([^;{}]+);")
VAR = re.compile(r"var\((--[\w-]+)\)")
MIX = re.compile(r"color-mix\(in srgb,\s*(.+?)\s+(\d+)%,\s*transparent\)")


def tokens(text, blocks):
    """Custom properties of :root with the theme's blocks on top: {"--fg2": "#d5c4a1", ...}."""
    found = {}
    for block in (":root", *blocks):
        # The first rule of the block; in the media query that is Kante Light's dark one
        start = text.index(":root", text.index(block if block == DARK_MEDIA else block + " {"))
        body = text[text.index("{", start) + 1:text.index("}", start)]
        found.update(CUSTOM.findall(re.sub(r"/\*.*?\*/", "", body, flags=re.S)))
    return found


def colour(value, names):
    """(r, g, b, alpha) of a hex value, var(), transparent or color-mix() with transparent."""
    value = value.strip()
    if value == "transparent":
        return 0, 0, 0, 0.0
    if found := VAR.fullmatch(value):
        return colour(names[found.group(1)], names)
    if found := MIX.fullmatch(value):
        r, g, b, alpha = colour(found.group(1), names)
        return r, g, b, alpha * int(found.group(2)) / 100
    return *(int(value[i:i + 2], 16) for i in (1, 3, 5)), 1.0


def flatten(layers, names):
    """The colour seen through the layers, the first one opaque."""
    seen = colour(layers[0], names)[:3]
    for layer in layers[1:]:
        *top, alpha = colour(layer, names)
        seen = tuple(t * alpha + s * (1 - alpha) for t, s in zip(top, seen))
    return seen


def ratio(one, other):
    """WCAG contrast of two opaque colours."""
    def luminance(rgb):
        parts = [c / 255 for c in rgb]
        r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in parts]
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    low, high = sorted((luminance(one), luminance(other)))
    return (high + 0.05) / (low + 0.05)


def element(tag, classes="", **attrs):
    return {"tag": tag, "classes": set(classes.split()), "attrs": {k.replace("_", "-"): v for k, v in attrs.items()}}


TABS = element("nav", "tabs")
# (name, what a selector names it by, the elements around it, the element, what may lie under it)
PARTS = (
    ("closed .tabs button", (".tabs",), (TABS,), element("button", type="button", aria_selected="false"), ((PAGE,), (CARD,))),
    ("closed .tabs a", (".tabs",), (TABS,), element("a", href=""), ((PAGE,), (CARD,))),
    ('.pill[data-state="failed"]', (".pill", '[data-state="failed"]'), (),
     element("span", "pill", data_state="failed"), LABEL_GROUNDS),
)


def context(selector, chain):
    """What a selector asks for around the part beyond its chain; None if it is for another theme."""
    extra = []
    for compound, joint in compounds(selector)[:-1]:
        if joint not in ("+", "~") and any(fits(compound, around, ()) for around in chain):
            continue
        if any(mark in compound for mark in THEME_MARKS):
            return None
        extra.append(compound)
    return " ".join(extra)


def names_part(selector, marks):
    return any(name in marks for compound, _ in compounds(selector) for name, _ in simples(compound))


def matching(rules, chain, marks, part, states):
    """(context, weight, {property: value}) of every selector that means the part."""
    every = ((plain, specificity(selector), own) for _, selectors, own in rules
             for selector in selectors for plain in unfold(selector))
    for plain, weight, own in every:
        if not fits(compounds(plain)[-1][0], part, states):
            continue
        # "nav a" reaches the part as it stands, ".strip button" only somewhere it is not known to be
        around = context(plain, chain)
        if around is not None and (not around or names_part(plain, marks)):
            yield around, weight, own


def cascade(found):
    """{property: values of the heaviest rules}; equal weights all count, whatever their order."""
    best = {}
    for weight, own in found:
        for prop, value in own.items():
            name = "background" if prop == "background-color" else prop
            rank = (value.endswith("!important"), weight)
            if name not in best or rank > best[name][0]:
                best[name] = (rank, [])
            if rank == best[name][0]:
                best[name][1].append(value.removesuffix("!important").strip())
    return {name: values for name, (_, values) in best.items()}


def styles(rules, chain, marks, part):
    """(context, cascaded properties) for every context and state a rule speaks of."""
    for states in STATES:
        found = list(matching(rules, chain, marks, part, states))
        for place in sorted({c for c, _, _ in found}):
            yield place, cascade((weight, own) for c, weight, own in found if c in ("", place))


def measure(own, names, grounds):
    """(text value, lowest ratio) for every colour the cascade may give the text."""
    for text in own.get("color", ["inherit"]):
        var = VAR.fullmatch(text)
        for value in own.get(var.group(1), [text]) if var else [text]:
            own_grounds = [g.replace("none", "transparent") for g in own.get("background", ["transparent"])]
            seen = [flatten((*layers, ground), names) for layers in grounds for ground in own_grounds]
            yield value, min(ratio(colour(value, names)[:3], ground) for ground in seen)


def faint(rules, theme):
    """(part, context, text value, ratio) below the minimum; ratio None if it cannot be computed."""
    attrs, blocks = THEMES[theme]
    html = {"tag": "html", "classes": set(), "attrs": attrs}
    names = tokens((KANTE / "tokens/variables.css").read_text(), blocks)
    for label, marks, around, part, grounds in PARTS:
        for place, own in styles(rules, (html, *around), marks, part):
            try:
                measured = list(measure(own, names, grounds))
            except (KeyError, ValueError):
                yield label, place, f"{own.get('color')} on {own.get('background')}", None
                continue
            yield from ((label, place, value, low) for value, low in measured if low < MIN_TEXT)


# Other spellings than css/ uses today; a faint colour set with them has to be found.
# The border colour stands for it: no part has it as text, so the finding is the rule's own.
SPELLINGS = ('.tabs :is(button,a)', '.pill[data-state="failed"]')
FAINT = {"color": "var(--bg2)"}


def check_spellings(rules):
    """The check's own test: a rule that reads over the part is measured however it is written."""
    clean = set(check_contrast(rules))
    for selector in SPELLINGS:
        if not set(check_contrast([*rules, ("self-test", [selector], FAINT)])) - clean:
            yield f"tools/contrast.py misses {selector}"


def check_contrast(rules):
    """rules: (sheet, selectors, {property: value}) of every rule in css/."""
    for theme in THEMES:
        seen = set()
        for label, place, value, low in faint(rules, theme):
            if (label, value) in seen:
                continue
            seen.add((label, value))
            where = f" in {place}" if place else ""
            found = "cannot be computed" if low is None else f"{low:.2f}:1, needs {MIN_TEXT}:1"
            yield f"contrast, {theme}: {label}{where} ({value}) {found}"

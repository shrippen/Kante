"""Text contrast of parts that were too faint before, computed from the sources without a browser.

Takes the colour each rule in css/ gives the part, resolves it in every theme of
tokens/variables.css and lays translucent tints over their ground. check-tokens.py runs it.
"""
import re
from pathlib import Path

KANTE = Path(__file__).resolve().parent.parent
MIN_TEXT = 4.5  # WCAG 1.4.3, small text
LIGHT, KANTE_LIGHT, GOLD = ':root[data-theme="light"]', ':root[data-kante="light"]', ':root[data-kante="gold"]'
DARK_MEDIA = "@media (prefers-color-scheme: dark)"
# name -> (selector prefix of the theme's own rules, its token blocks on top of :root)
THEMES = {
    "dark": ("", ()),
    "Leinen": (LIGHT, (LIGHT,)),
    "Kante Light, light": (KANTE_LIGHT, (KANTE_LIGHT,)),
    "Kante Light, dark": (KANTE_LIGHT, (KANTE_LIGHT, DARK_MEDIA)),
    "Kante Gold": (GOLD, (GOLD,)),
}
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


def declared(rules, prop, selectors):
    """The property's value from the last of the selectors (weakest first) that sets it."""
    value = None
    for selector in selectors:
        for _, found, own in rules:
            if selector in found and prop in own:
                value = own[prop]
    return value


def texts(rules, prefix):
    """(part, text colour, grounds) as css/ sets them in the theme with this selector prefix."""
    for element in ("button", "a"):
        selectors = [f".tabs {element}", f"{prefix} :where(.tabs button,.tabs a)",
                     f"{prefix} .tabs :is(button,a)", f"{prefix} .tabs {element}"]
        ground = declared(rules, "background", selectors)
        grounds = ((PAGE,), (CARD,)) if ground == "transparent" else ((ground,),)
        yield f"closed .tabs {element}", declared(rules, "color", selectors), grounds

    pill = '.pill[data-state="failed"]'
    yield pill, declared(rules, "--c", [pill, f"{prefix} {pill}"]), LABEL_GROUNDS


def check_contrast(rules):
    """rules: (sheet, selectors, {property: value}) of every rule in css/."""
    built = (KANTE / "tokens/variables.css").read_text()
    for theme, (prefix, blocks) in THEMES.items():
        names = tokens(built, blocks)
        for part, text, grounds in texts(rules, prefix):
            seen = [flatten(layers, names) for layers in grounds]
            worst = min(ratio(colour(text, names)[:3], ground) for ground in seen)
            if worst < MIN_TEXT:
                yield f"contrast, {theme}: {part} ({text}) {worst:.2f}:1, needs {MIN_TEXT}:1"

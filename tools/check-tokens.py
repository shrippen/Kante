#!/usr/bin/env python3
"""Checks that the design system's sources use tokens instead of raw values.

  - No raw hex colours outside tokens/variables.css. The only exception is a custom
    property that a page re-sets locally (HTML only, e.g. `.x{--bg1:#3c3836}`), and its value
    must be one of the hex values defined in tokens/variables.css. In css/ such a property
    writes out no colour, rgba() included: surfaces that stay dark use var(--dark-…).
  - Every colour of a family (revision, strip) has its rule wherever a sheet in css/ lists
    them one by one, and every family role the QML asks for is in KantePalette.
  - Every var(--name) without a second value names something that is defined.
  - font-family always comes from a token: var(--font-heading|--font-sans|--font-mono|--font-control) or inherit.
  - A fill that marks "active / chosen / working" uses --primary, never --yellow: in Leinen and
    Kante Light --yellow is a text colour (ochre, orange). Only the brand marks in YELLOW_FILL_OK
    may fill with --yellow.
  - The surfaces that stay dark in every theme (SURFACES) set what SURFACE_SETS names, in all
    their rules: :root resolves the roles in the page's theme. No other rule draws a ground from
    --dark-…, and the main button reads no colour a surface changes (--on-primary stays).
  - The tabs that are not open and the pill of a failed state reach 4.5:1 in every theme
    (tools/contrast.py), and the summary of a .bottom-nav is marked like a link.
  - tokens/variables.css is what tools/build-variables.py writes from the palette now (the colours
    cannot be stale), and lines and levels in tokens/palette.json equal their custom property.

Scans css/*.css, templates/*.html, the landing pages in docs/ and any HTML file given as argument (in HTML only <style>, style="…"
and fill/stroke/color attributes). Exits 1 on any finding.
Usage: python3 tools/check-tokens.py [page.html ...]   (build.sh runs it; shrippen.github.io passes its overview)
"""
import importlib.util
import json
import re
import sys
from pathlib import Path

from contrast import check_contrast, check_spellings
from families import strips, themed
from css_selectors import split_list, unfold

KANTE = Path(__file__).resolve().parent.parent
REPO = KANTE
HEX = re.compile(r"#(?:[0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})\b")
TOKEN_HEX = {h.lower() for h in HEX.findall((KANTE / "tokens/variables.css").read_text())}
FONT = re.compile(r"font-family\s*:\s*([^;}\"]+)", re.I)
FONT_OK = re.compile(r"^(var\(--font-(heading|sans|mono|control)\)|inherit)$")
CUSTOM_PROP = re.compile(r"\s*--[\w-]+\s*:")
CUSTOM_RGB = re.compile(r"--[\w-]+\s*:[^;{}]*\brgba?\(")
# One rule per colour, e.g. `.x[data-strip="int-day"]{background:var(--strip-int-day)}`
FAMILY_RULE = re.compile(r'([^{}\n]*)\[data-(revision|strip)="([\w-]+)"\]\{[^}]*?var\(--(?:rev|strip)-([\w-]+)\)')
DARK_REV = re.compile(r"--rev-([\w-]+):var\(--rev-dark-\1\)")  # the stage takes the dark revisions
COMMENT = re.compile(r"/\*.*?\*/", re.S)
# var(--x) without a second value: --x has to stand somewhere. With one, the page may set it.
NEEDED_VAR = re.compile(r"var\(\s*(--[\w-]+)\s*\)")
# Surfaces that are dark in every theme, and what each has to set: colours from the dark tokens,
# then the roles that read them
SURFACES = (".stage", ".tile-img", ".strip button", ".hero-album")
SURFACE_COLOURS = ("bg-void", "bg-hard", "bg-panel", "bg0", "bg1", "bg2", "fg0", "fg1", "fg2", "fg3", "aqua", "yellow", "red",
                   "red-text", "blue", "purple", "orange", "cyan", "cyan-tint", "scrim", "grid")
REVISIONS = themed(json.loads((KANTE / "tokens/palette.json").read_text()), "revision", "dark")
SURFACE_SETS = {
    **{f"--{c}": f"var(--dark-{c})" for c in SURFACE_COLOURS},
    **{f"--rev-{c}": f"var(--rev-dark-{c})" for c in REVISIONS},
    **{f"--{r}": f"var(--{c})" for r, c in (("link", "cyan"), ("focus", "cyan"), ("info", "cyan"), ("warn", "orange"),
       ("danger", "red"), ("danger-text", "red-text"), ("on-state", "bg-void"), ("field", "bg-hard"))},
    "color": "var(--fg1)",
}
# What Kante Gold alone has, read only by its own rules
GOLD_ONLY = {"gold-line", "gild", "bar"}
# What Kante Gold alone has, read only by its own rules
GOLD_ONLY = {"gold-line", "gild", "bar"}
RULE = re.compile(r"([^{}]+)\{([^{}]*)\}")
DECLARATION = re.compile(r"(?:^|;)\s*([\w-]+)\s*:\s*([^;]+)")
# These the page sets on the element, always: place on a bar, columns and rows of a grid
PAGE_VARS = {"--t", "--b", "--at", "--cols", "--from", "--to", "--p", "--rows"}
SET_VAR = re.compile(r"(--[\w-]+)\s*:|setProperty\(\s*['\"](--[\w-]+)")
FAMILY_ROLE = re.compile(r"\b(?:dark|light|palette)\.((?:revision|strip|exposure)[A-Z]\w*)")
YELLOW_FILL = re.compile(r"background(?:-color)?\s*:\s*var\(--yellow\)")
# Brand marks on the landing page, the "today" mark (a data colour, as its yellow text), the crop
# handles on the always-dark image stage, and Kante Gold
YELLOW_FILL_OK = re.compile(r'\.nav-brand|\.foot-meta|\.install-card|\.showcase|\.today|\.handle|\.seam|data-kante="gold"')


def blank(m):
    """Replaces a match with spaces but keeps newlines, so line numbers stay right."""
    return re.sub(r"[^\n]", " ", m.group(0))


def css_regions(path, text):
    """Returns the text with comments and everything that is not CSS blanked out."""
    text = re.sub(r"/\*.*?\*/", blank, text, flags=re.S)
    if path.suffix == ".css":
        return text
    text = re.sub(r"<!--.*?-->", blank, text, flags=re.S)
    keep = [m.span(1) for m in re.finditer(r"<style[^>]*>(.*?)</style>", text, re.S | re.I)]
    keep += [m.span(1) for m in re.finditer(r'\s(?:style|fill|stroke|color|stop-color)="([^"]*)"', text, re.I)]
    out = [c if c == "\n" else " " for c in text]
    for a, b in keep:
        out[a:b] = text[a:b]
    return "".join(out)


def check(path):
    text = css_regions(path, path.read_text())
    rel = path.relative_to(REPO) if path.is_relative_to(REPO) else path
    line = lambda pos: text.count("\n", 0, pos) + 1
    for m in HEX.finditer(text):
        before = text[max(0, text.rfind(";", 0, m.start()), text.rfind("{", 0, m.start())) + 1:m.start()]
        if CUSTOM_PROP.match(before):
            if path.suffix == ".css":
                yield f"{rel}:{line(m.start())}: {m.group(0)} written out, use var() (dark surfaces: --dark-…)"
            elif m.group(0).lower() not in TOKEN_HEX:
                yield f"{rel}:{line(m.start())}: {m.group(0)} is not a value from tokens/variables.css"
        else:
            yield f"{rel}:{line(m.start())}: raw colour {m.group(0)}, use a token via var()"
    for m in CUSTOM_RGB.finditer(text) if path.suffix == ".css" else ():
        yield f"{rel}:{line(m.start())}: rgba() written out, use var() (dark surfaces: --dark-…)"
    for m in YELLOW_FILL.finditer(text):
        selector = text[max(text.rfind("}", 0, m.start()), 0):m.start()]
        if not YELLOW_FILL_OK.search(selector):
            yield f"{rel}:{line(m.start())}: fill with var(--yellow), use var(--primary) (and --on-primary for its text)"
    for m in FONT.finditer(text):
        value = " ".join(m.group(1).split())
        if not FONT_OK.match(value):
            yield f"{rel}:{line(m.start())}: font-family {value!r}, use var(--font-heading|sans|mono|control)"


def css_block(text, selector):
    """Custom properties of the first block with this selector: {name: value}."""
    start = text.index(selector)
    body = text[text.index("{", start) + 1:text.index("}", start)]
    body = re.sub(r"/\*.*?\*/", "", body, flags=re.S)
    return {m.group(1): m.group(2).strip().lower() for m in re.finditer(r"--([\w-]+)\s*:\s*([^;]+);", body)}


def check_shared_palette():
    """palette.json (apps, QML) and variables.css (web) must not drift apart in lines and levels."""
    palette = json.loads((KANTE / "tokens/palette.json").read_text())
    built = (KANTE / "tokens/variables.css").read_text()
    if built != render_variables():
        yield "tokens/variables.css is out of date: run ./build.sh (tools/build-variables.py)"
    dark = css_block(built, ":root {")
    # Lines and levels: px and percentages on the web, plain numbers in palette.json.
    lines, levels = palette["shape"]["lines"], palette["levels"]
    expected = [(f"line-{k}", f"{v}px") for k, v in lines.items() if k != "note"]
    expected += [(f"level-{k}", f"{round(levels[n] * 100)}%")
                 for k, n in (("wash", "wash"), ("fill", "fill"), ("strong", "strongFill"), ("edge", "edge"))]
    expected += [(f"level-{k}", str(levels[k]).lstrip("0")) for k in ("done", "dim")]
    for name, value in expected:
        if dark.get(name) != value.lower():
            yield f"tokens/palette.json {name} = {value} but tokens/variables.css has {dark.get(name)}"


def check_families():
    """A family colour missing in a place that names them one by one would show nothing there."""
    palette = json.loads((KANTE / "tokens/palette.json").read_text())
    names = {"revision": set(themed(palette, "revision", "dark")), "strip": set(strips(palette))}
    css = "".join(css_regions(sheet, sheet.read_text()) for sheet in sorted(KANTE.glob("css/*.css")))
    places = {("revision", "--rev-…:var(--rev-dark-…)"): set(DARK_REV.findall(css))}
    for selector, family, name, prop in FAMILY_RULE.findall(css):
        places.setdefault((family, f"{selector}[data-{family}]"), set())
        if name == prop:
            places[(family, f"{selector}[data-{family}]")].add(name)
    for (family, place), found in places.items():
        for name in sorted(names[family] ^ found):
            yield f"css/ {place}: {family} colour {name} is missing or not in the palette"

    roles = set(re.findall(r"property color (\w+):", (KANTE / "qml/Kante/KantePalette.qml").read_text()))
    for path in sorted(KANTE.glob("qml/**/*.qml")):
        for role in sorted(set(FAMILY_ROLE.findall(path.read_text())) - roles):
            yield f"{path.relative_to(KANTE)}: {role} is not in KantePalette"


def check_names():
    """A misspelt name draws nothing, or what the element inherits, without an error."""
    sources = [KANTE / "tokens/variables.css", *KANTE.glob("css/*.css"), *KANTE.glob("js/*.js")]
    names = PAGE_VARS | {a or b for f in sources for a, b in SET_VAR.findall(COMMENT.sub("", f.read_text()))}
    for path in files:
        text = css_regions(path, path.read_text())
        rel = path.relative_to(REPO) if path.is_relative_to(REPO) else path
        own = names | {a or b for a, b in SET_VAR.findall(path.read_text())}
        for m in NEEDED_VAR.finditer(text):
            if m.group(1) not in own:
                yield f"{rel}:{text.count(chr(10), 0, m.start()) + 1}: {m.group(1)} is defined nowhere"


def css_rules():
    """(sheet, selectors, {property: value}) of every rule in css/."""
    for sheet in sorted(KANTE.glob("css/*.css")):
        for m in RULE.finditer(css_regions(sheet, sheet.read_text())):
            selectors = [" ".join(s.split()) for s in split_list(m.group(1))]
            yield sheet.relative_to(KANTE), selectors, {k: v.strip() for k, v in DECLARATION.findall(m.group(2))}


def surface_of(selector):
    """(surface, qualifiers) a selector styles, e.g. ".x .stage.big:hover" -> (".stage", ".big:hover").
    (None, "") for anything else, also a child or pseudo-element of a surface."""
    for surface in SURFACES:
        found = re.search(re.escape(surface) + r"((?:\.[\w-]+|\[[^\]]*\]|:[\w-]+(?:\([^)]*\))?)*)$", selector)
        if found:
            return surface, found.group(1)
    return None, ""


def surface_rules(rules):
    """(sheet, surface, qualifiers, selector, own) per selector; surface is None for any other rule."""
    for sheet, selectors, own in rules:
        for selector in selectors:
            # :is(.stage,.hero-album) styles both surfaces
            for plain in unfold(selector):
                yield sheet, *surface_of(plain), plain, own


def check_surfaces():
    """A role left to :root is the light one inside a dark surface, e.g. a link in Leinen."""
    missing = {surface: set(SURFACE_SETS) for surface in SURFACES}
    for sheet, surface, state, selector, own in surface_rules(css_rules()):
        if not surface:
            if any("var(--dark-" in v for k, v in own.items() if k.startswith(("--", "background"))):
                yield f"{sheet}: {selector}: draws on --dark-…, add it to SURFACES"
            continue

        # Only the plain surface counts as setting it: a state or a class adds nothing to the others
        if not state:
            missing[surface] -= own.keys()
        for name in sorted(SURFACE_SETS.keys() & own.keys()):
            if own[name] != SURFACE_SETS[name]:
                yield f"{sheet}: {selector}: {name} has to be {SURFACE_SETS[name]}, not {own[name]}"

    for surface, names in missing.items():
        for name in sorted(names):
            yield f"css/: {surface}: {name} is not set to {SURFACE_SETS[name]}"


def check_main_button():
    """The main button's fill and text belong together: its fill may not read what a surface changes."""
    rules = list(css_rules())
    changed = {k for _, surface, _, _, own in surface_rules(rules) if surface for k in own if k.startswith("--")}
    for sheet, selectors, own in rules:
        if not any(".btn-accent" in s for s in selectors):
            continue
        for name in sorted(changed & set(NEEDED_VAR.findall(" ".join(own.values())))):
            yield f"{sheet}: {selectors[0]}: reads {name}, which dark surfaces change while --on-primary stays"


def check_current_page():
    """The pager's current page is filled: its text stays --on-primary under the mouse."""
    selector = '.pager [aria-current="page"]:hover'
    if not any(selector in selectors and own.get("color") == "var(--on-primary)" for _, selectors, own in css_rules()):
        yield f"css/: {selector} does not keep color:var(--on-primary)"


def check_menu_mark():
    """The "more" item of a .bottom-nav shows that the current page is behind it."""
    marked = {s for _, selectors, own in css_rules() if "box-shadow" in own for s in selectors}
    for selector in ('.bottom-nav :is(a,button,summary)[aria-current="page"]', '.bottom-nav summary[aria-current="true"]'):
        if selector not in marked:
            yield f"css/: {selector} is not marked"


def check_selectors():
    """The check's own test: selector lists with brackets are read as a browser reads them."""
    nested = ":is(a,d:not(.b,.c)) e,f"
    if split_list(nested) != [":is(a,d:not(.b,.c)) e", "f"]:
        yield f"tools/check-tokens.py splits {nested} wrongly"

    rule = ("self-test", [":is(.stage,.hero-album)"], {"--link": "var(--blue)"})
    if {surface for _, surface, *_ in surface_rules([rule])} != {".stage", ".hero-album"}:
        yield f"tools/check-tokens.py does not see the surfaces in {rule[1][0]}"


def check_variants():
    """A token only one variant defines draws nothing in the others, and check_names finds it defined."""
    built = (KANTE / "tokens/variables.css").read_text()
    everywhere = css_block(built, ":root {")
    for variant in ('[data-theme="light"]', '[data-kante="light"]', '[data-kante="gold"]'):
        for name in sorted(css_block(built, f":root{variant} {{").keys() - everywhere.keys() - GOLD_ONLY):
            yield f"tokens/variables.css: --{name} of {variant} is not defined in :root"


def render_variables():
    """variables.css as tools/build-variables.py would write it now, without writing it."""
    spec = importlib.util.spec_from_file_location("build_variables", KANTE / "tools/build-variables.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.render()


# fonts.css declares the font families themselves: it is the one place that names them
files = sorted(f for f in KANTE.glob("css/*.css") if f.name != "fonts.css") + sorted(KANTE.glob("templates/*.html")) + sorted(KANTE.glob("docs/**/index.html")) + [Path(a).resolve() for a in sys.argv[1:]]
problems = [p for f in files if f.exists() for p in check(f)] + list(check_shared_palette()) + list(check_families()) + list(check_names()) + list(check_surfaces()) + list(check_main_button()) + list(check_current_page()) + list(check_menu_mark()) + list(check_contrast(list(css_rules()))) + list(check_variants()) + list(check_selectors()) + list(check_spellings(list(css_rules())))
print("\n".join(problems) or f"token check ok ({len(files)} files)")
sys.exit(1 if problems else 0)

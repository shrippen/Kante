#!/usr/bin/env python3
"""Generates tokens/variables.css (the web's custom properties) from tokens/palette.json.

  tokens/variables.src.css   hand-written: roles, tints, sizes, motion, type; every colour
                             value is a placeholder {{theme.name}}
  tokens/variables.css       generated: the placeholders replaced by the palette's values

Themes: dark, light (Leinen), kanteLight, kanteLightDark (Kante Light under
prefers-color-scheme: dark), gold. The name is the custom property's name without "--".
A line {{theme.family-*}} becomes one property per colour of a family (rev, rev-dark, strip).

Edit the colours in tokens/palette.json, the rest in tokens/variables.src.css; never
tokens/variables.css. Usage: python3 tools/build-variables.py   (build.sh runs it)
"""
import json
import re
import sys
from pathlib import Path

from families import themed

KANTE = Path(__file__).resolve().parent.parent
SRC = KANTE / "tokens/variables.src.css"
OUT = KANTE / "tokens/variables.css"
PLACEHOLDER = re.compile(r"\{\{(\w+)\.([\w-]+)\}\}")
# A whole family on its own line, e.g. "  {{light.rev-*}}" -> "  --rev-white: #717171;" and so on
FAMILY = re.compile(r"^( *)\{\{(\w+)\.([\w-]+)-\*\}\}$", re.M)
OPEN = re.compile(r"\{\{[^}\n]*\}*")
GROUPS = ("backgrounds", "foregrounds", "semantic", "extra")


def flat(theme):
    """Custom property name -> hex of a theme block of palette.json (light, gold, ...)."""
    colours = {"accent": theme["accent"]}
    for group in GROUPS:
        colours.update(theme[group])
    return colours


def dark(palette):
    """The default theme: bright and neutral (-n) semantic colours, plus the extras."""
    colours = {"accent": palette["accent"]}
    colours.update(palette["backgrounds"])
    colours.update(palette["foregrounds"])
    colours.update(palette["extra"])
    for name, shades in palette["semantic"].items():
        colours[name] = shades["bright"]
        colours[name + "-n"] = shades["neutral"]
    colours["blue-hover"] = palette["semantic"]["blue"]["hover"]
    return colours


def themes(palette):
    kante_light = palette["kanteLight"]
    return {
        "dark": dark(palette),
        "light": flat(palette["light"]),
        "kanteLight": flat(kante_light["light"]),
        "kanteLightDark": flat(kante_light["dark"]),
        "gold": flat(palette["gold"]),
    }


def families(palette):
    """Theme -> family -> {name: hex}; Kante Light takes the colours of Leinen or dark, Gold none."""
    schemes = {s: {"rev": themed(palette, "revision", s), "strip": themed(palette, "strip", s)}
               for s in ("dark", "light")}
    return {
        # rev-dark stays for the surfaces that are dark in every theme
        "dark": {**schemes["dark"], "rev-dark": schemes["dark"]["rev"]},
        "light": schemes["light"],
        "kanteLight": schemes["light"],
        "kanteLightDark": schemes["dark"],
    }


def render():
    """The text of variables.css: the source with the palette's values; exits on an unknown placeholder."""
    palette = json.loads((KANTE / "tokens/palette.json").read_text())
    values = themes(palette)
    groups = families(palette)
    missing = []

    def value(match):
        theme, name = match.groups()
        found = values.get(theme, {}).get(name)
        if found is None:
            missing.append(match.group(0))
            return match.group(0)
        return found

    def lines(match):
        indent, theme, family = match.groups()
        found = groups.get(theme, {}).get(family)
        if found is None:
            missing.append(match.group(0).strip())
            return match.group(0)
        return "\n".join(f"{indent}--{family}-{n}: {v};" for n, v in found.items())

    text = PLACEHOLDER.sub(value, FAMILY.sub(lines, SRC.read_text()))
    # Neither form, e.g. a family line with a comment behind it
    missing += [m for m in OPEN.findall(text) if m not in missing]
    if missing:
        sys.exit("tokens/variables.src.css: not in tokens/palette.json: " + ", ".join(missing))
    return text


if __name__ == "__main__":
    OUT.write_text(render())
    print(f"built {OUT.relative_to(KANTE)}")

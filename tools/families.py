"""The colour families of tokens/palette.json, whose names stand only there.

build-variables.py writes the web's lines and build-qml.py the apps' roles from them;
check-tokens.py holds the rules of css/components.css against them.
"""
import sys

INK = "ink"  # strip colours with this prefix are written on the strips, the others are surfaces


def themed(palette, family, scheme):
    """Name -> hex of "revision" or "strip" in dark or light; exits when a theme lacks a colour."""
    colours = palette[family]
    odd = colours["dark"].keys() ^ colours["light"].keys()
    if odd:
        sys.exit(f"tokens/palette.json {family}: not in both dark and light: {', '.join(sorted(odd))}")
    return colours[scheme]


def strips(palette):
    """The names of the strip surfaces, in their order."""
    return [n for n in themed(palette, "strip", "dark") if not n.startswith(INK)]


def exposure(palette):
    """Name -> hex of the exposure colours, the same in every theme."""
    return {n: v for n, v in palette["exposure"].items() if n != "usage"}

"""The colour themes of tokens/palette.json, put together in one place.

build-variables.py, build-qml.py and build-knust.py each name and pick from them in their own way.
"""


def dark(palette):
    """Name -> hex of the default theme: bright and neutral (-n) semantic colours, plus the extras."""
    colours = dict(palette["backgrounds"])
    colours.update(palette["foregrounds"])
    colours.update({n: v["bright"] for n, v in palette["semantic"].items()})
    colours.update({n + "-n": v["neutral"] for n, v in palette["semantic"].items()})
    colours.update(palette["extra"])
    colours["blue-hover"] = palette["semantic"]["blue"]["hover"]
    colours["accent"] = palette["accent"]
    return colours


def flat(block):
    """Name -> hex of a theme block of palette.json (light, gold, ...)."""
    colours = {"accent": block["accent"]}
    for group in ("backgrounds", "foregrounds", "semantic", "extra"):
        colours.update(block[group])
    return colours

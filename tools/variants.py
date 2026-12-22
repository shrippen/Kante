"""The four themes every web element is drawn and checked in.

Name -> root attributes (data-theme, data-kante), None where the attribute is not set.
"""
VARIANTS = {
    "dark": (None, None),
    "leinen": ("light", None),
    "kante-light": (None, "light"),
    "gold": ("dark", "gold"),
}

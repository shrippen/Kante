#!/usr/bin/env python3
"""Checks that every endless CSS animation runs on the compositor.

An animation that loops forever (`infinite`) may only change transform, translate, rotate,
scale and opacity. Anything else (background-position, a custom property, top) repaints the
element in every frame: one marching stripe or running light cost 80 to 95 ms of main thread
per second in Chromium (tools/specimen.html, 2026-12), the compositor ones almost nothing.

Usage: python3 tools/check-motion.py   (build.sh runs it). Exits 1 on any finding.
"""
import re
import sys
from pathlib import Path

KANTE = Path(__file__).resolve().parent.parent
SHEETS = sorted(KANTE.glob("css/*.css"))
COMPOSITED = {"transform", "translate", "rotate", "scale", "opacity"}

# Endless animations allowed to repaint, with the reason.
#   k-run: .is-pending::after, the light around a clicked link while the next page loads
#          (seconds at most); a pseudo-element cannot hold the rotating child it would need.
REPAINT_OK = {"k-run"}

KEYFRAMES = re.compile(r"@keyframes\s+([\w-]+)\s*\{((?:[^{}]*\{[^{}]*\})*)\s*\}")
PROPERTY = re.compile(r"([\w-]+)\s*:")
ANIMATION = re.compile(r"animation\s*:([^;}]*)")
ANIMATION_NAME = re.compile(r"animation-name\s*:([^;}]*)")


def props(body):
    """Properties set in a @keyframes body: 'from{top:0;opacity:1}' -> {'top', 'opacity'}."""
    found = set()
    for block in re.findall(r"\{([^{}]*)\}", body):
        found |= set(PROPERTY.findall(block))
    return found


def parts(value):
    """Splits an animation shorthand at top-level commas: 'a 1s steps(1,end) infinite,b 2s' -> 2 parts."""
    out, depth, cur = [], 0, ""
    for ch in value:
        depth += (ch == "(") - (ch == ")")
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
            continue
        cur += ch
    return out + [cur]


def endless(css):
    """Names of the keyframes that may loop forever.

    A shorthand part with `infinite` names its keyframes. A name set by `animation-name` counts too:
    its loop may come from another rule (`.btn.is-busy::before` takes the shorthand of a shared rule).
    """
    names = set()
    for value in ANIMATION.findall(css):
        for one in parts(value):
            if "infinite" in one.split():
                names |= {w for w in one.split() if w.startswith("k-")}
    for value in ANIMATION_NAME.findall(css):
        names |= {w.strip() for w in value.split(",") if w.strip().startswith("k-")}
    return names


def main():
    css = re.sub(r"/\*.*?\*/", "", "".join(sheet.read_text() for sheet in SHEETS), flags=re.S)
    frames = {name: props(body) for name, body in KEYFRAMES.findall(css)}
    bad = []
    for name in sorted(endless(css) - REPAINT_OK):
        slow = frames.get(name, set()) - COMPOSITED
        if slow:
            bad.append(f"css/: @keyframes {name} loops forever and animates {', '.join(sorted(slow))}")
    for line in bad:
        print(line)
    if bad:
        print("check-motion: endless animations must use transform or opacity only")
        return 1
    print(f"check-motion: {len(endless(css))} endless animations, all on the compositor")
    return 0


if __name__ == "__main__":
    sys.exit(main())

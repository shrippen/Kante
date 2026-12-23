#!/usr/bin/env python3
"""Joins the stylesheets into docs/v1/shrippen.css, without their comments.

The comments are for whoever edits css/ and tokens/; they made up a third of what every page
downloads (57 KB gzipped, 35 KB without). Rules, order and lines stay as they are.

Stops at a sheet that is too long, or is in css/ but not in the list. fonts.css is served on its own.

Usage: python3 tools/build-css.py <out> <source.css>...   (build.sh runs it)
"""
import re
import sys
from pathlib import Path

BANNER = "/* Kante v1 — https://github.com/shrippen/Kante (commented sources: css/, tokens/) */\n"
# A quoted string or an unquoted url() is matched first, so a "/*" inside it is no comment.
TOKEN = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|url\([^"\')]*\)|/\*.*?\*/', re.S)


# As tools/structure-check.py, which does not measure stylesheets
MAX_LINES = 800


def strip(css):
    """Removes comments, then indentation and the lines left empty."""
    bare = TOKEN.sub(lambda m: "" if m.group(0).startswith("/*") else m.group(0), css)
    lines = (line.strip() for line in bare.splitlines())
    return "\n".join(line for line in lines if line) + "\n"


def problems(sources):
    """A sheet over the limit, or one beside the sources that nobody listed."""
    for sheet in sources:
        count = len(sheet.read_text().splitlines())
        if sheet.parent.name == "css" and count > MAX_LINES:
            yield f"{sheet}: {count} lines, at most {MAX_LINES}; split it"
    for sheet in sorted(Path("css").glob("*.css")):
        if sheet not in sources and sheet.name != "fonts.css":
            yield f"{sheet}: not in the list in tools/build-files.sh"


def main():
    out, *sources = map(Path, sys.argv[1:])
    bad = list(problems(sources))
    if bad:
        sys.exit("\n".join(bad))
    out.write_text(BANNER + "".join(strip(src.read_text()) for src in sources))


if __name__ == "__main__":
    main()

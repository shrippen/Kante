#!/usr/bin/env python3
"""Joins the stylesheets into docs/v1/shrippen.css, without their comments.

The comments are for whoever edits css/ and tokens/; they made up a third of what every page
downloads (57 KB gzipped, 36 KB without). Rules, order and lines stay as they are.

Usage: python3 tools/build-css.py <out> <source.css>...   (build.sh runs it)
"""
import re
import sys
from pathlib import Path

BANNER = "/* Kante v1 — https://github.com/shrippen/Kante (commented sources: css/, tokens/) */\n"
# A quoted string or an unquoted url() is matched first, so a "/*" inside it is no comment.
TOKEN = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|url\([^"\')]*\)|/\*.*?\*/', re.S)


def strip(css):
    """Removes comments, then indentation and the lines left empty."""
    bare = TOKEN.sub(lambda m: "" if m.group(0).startswith("/*") else m.group(0), css)
    lines = (line.strip() for line in bare.splitlines())
    return "\n".join(line for line in lines if line) + "\n"


def main():
    out, *sources = map(Path, sys.argv[1:])
    out.write_text(BANNER + "".join(strip(src.read_text()) for src in sources))


if __name__ == "__main__":
    main()

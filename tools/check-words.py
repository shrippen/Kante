#!/usr/bin/env python3
"""Checks Kante's built-in texts: English, through qsTr(), with a German translation.

  - Every qsTr() text of qml/Kante and qml/KantePlasma has a finished translation in
    qml/Kante/i18n/kante_de.ts, and the file holds no text that is gone.
  - The compiled kante_de.qm holds every text of the .ts, English and German.
  - No string with an umlaut outside the .ts: built-in texts are English.
  - A property that shows or reads out words (…Text, …Name, title, hint, …) holds no words
    outside qsTr(): `property string playText: "Play"` fails, `qsTr("Play")` passes.

Usage: python3 tools/check-words.py (build.sh and tools/check-qml.sh run it). Exits 1 on any
finding.
"""
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
QML = ROOT / "qml"
TS = QML / "Kante/i18n/kante_de.ts"
QM = TS.with_suffix(".qm")
FOLDERS = ("Kante", "KantePlasma")

LITERAL = r'"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\''
# Strings are matched too, so that "//" inside one does not start a comment.
TOKEN = re.compile(rf"//[^\n]*|/\*.*?\*/|{LITERAL}", re.S)
CALL = re.compile(rf"qsTr\(\s*({LITERAL})(?:\s*,\s*({LITERAL}))?\s*\)")
# Keys whose value is shown or read out.
WORDS_KEY = re.compile(
    r"\b(\w*(?:Text|Label|Labels|Name|Names|Title|Word|Hint|Summary|Tip)|titles|hints|title|text|label|hint|tip|tips|tooltip|tooltips|summary|"
    r"accessibleDescription|Accessible\.(?:name|description))\s*:(?!:)")
# Keys of that shape that name things for code.
CODE_KEYS = {"objectName", "iconName", "scopeName", "fontName"}
COMPARED = re.compile(rf"[=!]==?\s*(?:{LITERAL})")
# A lower-case word handed to a function is a key: stateWord("current").
KEY_ARGUMENT = re.compile(r"\b\w+\(\s*\"[a-z]+\"\s*\)")
# No words: colours, units, the locale's fallbacks and the letters a height is measured with.
NO_WORDS = re.compile(r"#\w+|\btransparent\b|\b(?:dB|px|ct|ms|AM|PM|Ag)\b")
# Two letters in a row: units and axis letters like "H" or "x " are no words.
WORD = re.compile(r"[^\W\d_]{2}")
UMLAUT = re.compile("[äöüÄÖÜß]")
# In a block of code, a bare lower-case word is a key or a state, not a text.
CODE_WORD = re.compile(r"[a-z]+")
# A line that goes on with the expression above it.
CONTINUES = re.compile(r"^\s*[:?+|&]")


def strip_comments(source):
    return TOKEN.sub(lambda m: "\n" * m[0].count("\n") if m[0].startswith("/") else m[0], source)


def unquote(literal):
    body = literal[1:-1].replace("\\'", "'")
    return json.loads(f'"{body}"') if literal[0] == '"' else body


def cut(code):
    """(part of `code` that belongs to the value, brackets it leaves open): a value ends at a
    comma or semicolon outside brackets, or where a surrounding bracket closes."""
    depth = 0
    for i, c in enumerate(code):
        depth += (c in "([{") - (c in ")]}")
        if depth < 0 or (depth == 0 and c in ",;"):
            return code[:i], -1
    return code, depth


def expression(lines, at, start):
    """The value that starts at column `start` of line `at`, over as many lines as it takes."""
    text = ""
    for i in range(at, len(lines)):
        text += lines[i][start:] if i == at else "\n" + lines[i]
        # Literals keep their length, so that brackets inside them do not count.
        value, depth = cut(re.sub(LITERAL, lambda m: "_" * len(m[0]), text))
        if depth < 0 or (depth == 0 and not (i + 1 < len(lines) and CONTINUES.match(lines[i + 1]))):
            break
    return text[:len(value)]


def plain_words(lines):
    """Findings (line number, literal) for words outside qsTr()."""
    for at, line in enumerate(lines):
        for literal in re.findall(LITERAL, line):
            if UMLAUT.search(literal) and "replace(/" not in line:
                yield at + 1, literal
        for key in WORDS_KEY.finditer(line):
            if key[1] in CODE_KEYS or line[:key.start()].endswith("icon."):
                continue
            value = expression(lines, at, key.end()).lstrip()
            block = value.startswith("{")
            for literal in re.findall(LITERAL, KEY_ARGUMENT.sub("", COMPARED.sub("", CALL.sub("", value)))):
                if block and CODE_WORD.fullmatch(literal[1:-1]):
                    continue
                if WORD.search(NO_WORDS.sub("", literal[1:-1])) and not UMLAUT.search(literal):
                    yield at + 1, literal


def translations():
    """{(context, text, comment): the finished German, or ""}."""
    out = {}
    for context in ET.parse(TS).getroot().iter("context"):
        for message in context.iter("message"):
            german = message.find("translation")
            done = german.text or "" if german is not None and german.get("type") is None else ""
            key = (context.findtext("name"), message.findtext("source"),
                   message.findtext("comment") or "")
            out[key] = done
    return out


def not_compiled(german):
    """The texts of the .ts that kante_de.qm lacks. lrelease writes them as they are, the English
    in UTF-8, the German in UTF-16; no Qt tools are needed to find them."""
    compiled = QM.read_bytes()
    texts = {(text, text.encode()) for _, text, _ in german}
    texts |= {(text, text.encode("utf-16-be")) for text in german.values()}
    return [text for text, stored in sorted(texts) if stored not in compiled]


def main():
    findings = []
    used = set()
    for path in sorted(p for f in FOLDERS for p in (QML / f).glob("*.qml")):
        code = strip_comments(path.read_text(encoding="utf-8"))
        name = path.relative_to(ROOT)
        for call in CALL.finditer(code):
            comment = unquote(call[2]) if call[2] else ""
            used.add((path.stem, unquote(call[1]), comment))
        if len(CALL.findall(code)) != len(re.findall(r"\bqsTr\(", code)):
            findings.append(f"{name}: qsTr() takes literal texts only")
        for line, literal in plain_words(code.split("\n")):
            findings.append(f"{name}:{line}: {literal} is not an English text in qsTr()")

    german = translations()
    for context, text, comment in sorted(used):
        if not german.get((context, text, comment)):
            findings.append(f"{TS.name}: {context}: no finished translation of \"{text}\"")
    for text in not_compiled(german):
        findings.append(f"{QM.name}: \"{text}\" is missing, run tools/build-words.sh")
    for context, text, _ in sorted(set(german) - used):
        findings.append(f"{TS.name}: {context}: \"{text}\" is in no qsTr() any more")

    for finding in findings:
        print(f"check-words: {finding}")
    if findings:
        return 1
    print(f"check-words: {len(used)} texts, all translated")
    return 0


if __name__ == "__main__":
    sys.exit(main())

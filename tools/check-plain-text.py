#!/usr/bin/env python3
"""Checks that Kante's components show text as it is, not as HTML.

Qt guesses the format of a text; a name with "<img src=…>" in it would load that address. So
  - qml/Kante draws text with KanteText or KanteLabel, never with a bare Text or Label;
  - a tool tip, which the app's style draws, gets its text through KanteStyle.tipText();
  - a heading or label of Kirigami or Plasma names its textFormat;
  - a file has a KantePlatformText for each control whose text the style draws;
  - markup is switched on only in the files of MARKUP.

Usage: python3 tools/check-plain-text.py [folder with Kante/ and KantePlasma/] (default qml;
tools/check-qml.sh runs it). Exits 1 on any finding.
"""
import re
import sys
from pathlib import Path

QML = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "qml"
FOLDERS = ("Kante", "KantePlasma")
# The two that set the format for all others
OWN = {"KanteText.qml", "KanteLabel.qml"}
# An app may ask these for markup; text of others is not theirs to draw without that
MARKUP = {"KanteMessage.qml", "KanteSectionLabel.qml"}
# Draw their text themselves: the menu item has its own content, the combo box's rows go through platformText()
SELF_DRAWN = {"KanteMenuItem.qml", "KanteComboBox.qml"}

COMMENT = re.compile(r"/\*.*?\*/|//[^\n]*", re.S)
BARE = re.compile(r"(?<![\w.])(?:(?!PlasmaComponents3)\w+\.)?(?:Text|Label)\s*\{")
PLATFORM = re.compile(r"\b(?:Kirigami\.Heading|PlasmaExtras\.Heading|PlasmaComponents3\.Label)\s*\{(?!\s*(?:id: \w+\s*)?textFormat:)")
TIP = re.compile(r"\bToolTip\.text:(?!\s*KanteStyle\.tipText\()|\bToolTip\.show\((?!KanteStyle\.tipText\()")
TIP_ITEM = re.compile(r"\bToolTip\s*\{(?!(?:[^{}]|\{[^{}]*\})*?\btext:\s*(?:KanteStyle\.tipText\(|\{[^{}]*KanteStyle\.tipText\())")
CONTROL = re.compile(
    r"\b\w+\.(?:Button|RoundButton|DelayButton|ToolButton|TabButton|CheckBox|RadioButton|Switch|TextField|TextArea"
    r"|MenuItem|\w*Delegate|GroupBox)\s*\{"
)
GUARD = re.compile(r"\bKantePlatformText\s*\{")
FORMAT = re.compile(r"\btextFormat:(?!\s*Text\.PlainText)")
RULES = (
    (BARE, "use KanteText or KanteLabel"),
    (PLATFORM, "name the textFormat first"),
    (TIP, "pass the text through KanteStyle.tipText()"),
    (TIP_ITEM, "pass the text through KanteStyle.tipText()"),
)


def blank(match):
    """A comment as empty lines, so line numbers stay."""
    return "\n" * match.group(0).count("\n")


def findings(path):
    code = COMMENT.sub(blank, path.read_text())
    rules = list(RULES)
    controls = len(CONTROL.findall(code))
    if path.name not in SELF_DRAWN and len(GUARD.findall(code)) < controls:
        rules.append((CONTROL, "guard the style's label with a KantePlatformText, one per control"))
    if path.name not in MARKUP:
        rules.append((FORMAT, "text is plain; an app's switch for markup belongs into MARKUP"))
    for rule, advice in rules:
        for hit in rule.finditer(code):
            yield f"{path.relative_to(QML.parent)}:{code.count(chr(10), 0, hit.start()) + 1}: {advice}"


def main():
    files = [f for folder in FOLDERS for f in sorted((QML / folder).glob("*.qml")) if f.name not in OWN]
    bad = [line for f in files for line in findings(f)]
    for line in bad:
        print(f"check-plain-text: {line}")
    if not bad:
        print(f"check-plain-text: {len(files)} files ok")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

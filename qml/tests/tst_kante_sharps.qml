import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante

/** Capital labels write ß as SS (Q3-11). Run: tools/check-qml.sh (qmltestrunner, offscreen). */
TestCase {
    id: tc
    name: "KanteSharpS"
    width: 500
    height: 400
    when: windowShown

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    Component {
        id: labelComponent
        KanteSectionLabel { text: "Größe" }
    }

    Component {
        id: refComponent
        Text { text: "GRÖSSE"; font: KanteStyle.labelFont() }
    }

    // The painted width of "Größe" equals that of "GRÖSSE" in the same font.
    function test_labelShowsSS() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        var label = createTemporaryObject(labelComponent, tc)
        var ref = createTemporaryObject(refComponent, tc)
        verify(label && ref)
        compare(label.font.capitalization, Font.AllUppercase)
        compare(label.contentWidth, ref.contentWidth)
        compare(label.text, "Größe")
        compare(label.Accessible.name, "Größe")
    }

    Component {
        id: paddedComponent
        KanteSectionLabel {
            text: "Gruppe"; topPadding: 4; leftPadding: 6; rightPadding: 8; bottomPadding: 3
            verticalAlignment: Text.AlignBottom; wrapMode: Text.WordWrap; maximumLineCount: 2
            lineHeight: 1.2; textFormat: Text.PlainText
        }
    }

    Component {
        id: paddedRefComponent
        QQC2.Label {
            text: "Gruppe"; topPadding: 4; leftPadding: 6; rightPadding: 8; bottomPadding: 3
            verticalAlignment: Text.AlignBottom; wrapMode: Text.WordWrap; maximumLineCount: 2
            lineHeight: 1.2; textFormat: Text.PlainText
        }
    }

    Component {
        id: paddingComponent
        KanteSectionLabel { text: "Gruppe"; padding: 5 }
    }

    Component {
        id: plainComponent
        KanteSectionLabel { text: "Gruppe" }
    }

    // The properties apps set on the Label still load and lay out like a plain Label.
    function test_labelProperties() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        var label = createTemporaryObject(paddedComponent, tc)
        var ref = createTemporaryObject(paddedRefComponent, tc, { font: label.font })
        verify(label && ref)
        compare(label.implicitWidth, ref.implicitWidth)
        compare(label.implicitHeight, ref.implicitHeight)
        compare(label.baselineOffset, ref.baselineOffset)
        var padded = createTemporaryObject(paddingComponent, tc)
        compare(padded.padding, 5)
        var plain = createTemporaryObject(plainComponent, tc)
        compare(padded.implicitWidth, plain.implicitWidth + 10)
        compare(padded.topPadding, 5)
    }

    Component { id: pillComponent; KantePill { text: "Maße" } }
    Component { id: stickerComponent; KanteSticker { text: "Maße" } }
    Component { id: emptyComponent; KanteEmptyState { title: "Maße" } }
    Component { id: bannerComponent; KanteBanner { title: "Maße" } }
    Component { id: lightComponent; KanteStatusLight { name: "Maße" } }
    Component { id: buttonComponent; KanteButton { text: "Maße" } }

    // Names of the items below `item` whose text is "MaSSe" (drawn as MASSE).
    function paintedNames(item) {
        var found = []
        function walk(it) {
            if (it.text === "MaSSe") {
                found.push(it.Accessible.name)
            }
            for (var i = 0; i < it.children.length; i++) {
                walk(it.children[i])
            }
        }
        walk(item)
        return found
    }

    // The painted text says SS; its accessible name stays the original.
    function test_accessibleNames() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        var components = [pillComponent, stickerComponent, emptyComponent, bannerComponent,
                          lightComponent, buttonComponent]
        for (var i = 0; i < components.length; i++) {
            var item = createTemporaryObject(components[i], tc)
            verify(item, "component " + i)
            var names = paintedNames(item)
            verify(names.length > 0, "component " + i + " shows SS")
            for (var j = 0; j < names.length; j++) {
                compare(names[j], "Maße")
            }
        }
    }

    // The label's own text is hidden from screen readers; the label speaks once.
    function test_labelSpeaksOnce() {
        var label = createTemporaryObject(labelComponent, tc)
        compare(label.Accessible.name, "Größe")
        compare(label.children[0].Accessible.ignored, true)
    }
}

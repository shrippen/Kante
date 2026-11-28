import QtQuick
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
}

import QtQuick
import QtTest
import Kante

/** KanteReadout: the box grows around its lines. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteReadout"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component {
        id: readout
        KanteReadout {
            KanteReadout.Caption { text: "MO" }
            KanteReadout.Line { swatch: "#458588"; value: "2 h" }
        }
    }

    function initTestCase() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function test_boxAroundItsLines() {
        const box = createTemporaryObject(readout, tc)
        const content = box.children[0]
        compare(content.children.length, 2)
        tryCompare(box, "width", content.implicitWidth + KanteStyle.unit(16))
        compare(box.height, content.implicitHeight + KanteStyle.unit(10))
        compare(content.x, KanteStyle.unit(8))
        compare(content.y, KanteStyle.unit(5))
        compare(box.border.width, 1)
        verify(Qt.colorEqual(box.border.color, KanteStyle.frameColor))
    }

    function test_captionAndLine() {
        const box = createTemporaryObject(readout, tc)
        const caption = box.children[0].children[0]
        const line = box.children[0].children[1]
        verify(Qt.colorEqual(caption.color, KanteStyle.mutedTextColor))
        verify(Qt.colorEqual(line.children[0].color, "#458588"))
        compare(line.children[0].width, KanteStyle.unit(8))
        compare(line.children[1].text, "2 h")
        verify(Qt.colorEqual(line.children[1].color, KanteStyle.strongTextColor))
    }
}

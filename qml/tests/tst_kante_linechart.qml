import QtQuick
import QtTest
import Kante

/** KanteLineChart: its read-out under the pointer. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteLineChart"
    width: 800
    height: 600
    visible: true
    when: windowShown

    Component {
        id: lineChart
        KanteLineChart {
            width: 300
            height: 150
            series: [[1, 3, 2], [2, 2, 4]]
            labels: ["MO", "TU", "WE"]
            unit: " h"
        }
    }

    function initTestCase() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    // The first visible item showing `text`.
    function shown(item, text) {
        if (!item.visible) {
            return null
        }
        if (item.text === text) {
            return item
        }
        for (let i = 0; i < item.children.length; i++) {
            const hit = shown(item.children[i], text)
            if (hit !== null) {
                return hit
            }
        }
        return null
    }

    function test_noReadoutWithoutAPoint() {
        const c = createTemporaryObject(lineChart, tc)
        compare(shown(c, "MO"), null)
    }

    function test_readoutShowsLabelAndValues() {
        const c = createTemporaryObject(lineChart, tc)
        mouseMove(c, c.width - 2, c.height / 2)
        tryCompare(c, "hoverIndex", 2)

        const label = shown(c, "WE")
        const first = shown(c, "2 h")
        const second = shown(c, "4 h")
        verify(label !== null && first !== null && second !== null)
        verify(Qt.colorEqual(label.color, KanteStyle.mutedTextColor))
        verify(Qt.colorEqual(first.color, KanteStyle.strongTextColor))

        // The colour square before each value.
        const squares = [first, second].map(t => t.parent.children[0])
        verify(Qt.colorEqual(squares[0].color, KanteStyle.dataColor(0)))
        verify(Qt.colorEqual(squares[1].color, KanteStyle.dataColor(1)))
        compare(squares[0].width, KanteStyle.unit(8))
        // The row lays out with the next frame.
        tryCompare(first, "x", KanteStyle.unit(8) + KanteStyle.unit(5))
    }

    // Ground, border and padding of the box, which opens left of the rule in the right half.
    function test_readoutBox() {
        const c = createTemporaryObject(lineChart, tc)
        c.hoverIndex = 2
        const content = shown(c, "WE").parent
        const box = content.parent
        tryCompare(box, "width", content.implicitWidth + KanteStyle.unit(16))
        compare(box.height, content.implicitHeight + KanteStyle.unit(10))
        compare(content.x, KanteStyle.unit(8))
        compare(content.y, KanteStyle.unit(5))
        compare(box.border.width, 1)
        verify(Qt.colorEqual(box.border.color, KanteStyle.frameColor))
        verify(Qt.colorEqual(box.color, Qt.alpha(KanteStyle.dialogColor, 0.92)))
        compare(box.y, c.padTop + KanteStyle.unit(4))
        verify(box.x + box.width < c.width - KanteStyle.unit(4))
    }
}

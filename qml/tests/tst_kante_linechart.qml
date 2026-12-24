import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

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
        const hits = Parts.allShown(item, c => c.text === text)
        return hits.length > 0 ? hits[0] : null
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

    // A value that was not measured: no line across, no part in the scale, "–" in the read-out.
    function test_gapStaysOpen_data() {
        return [
            { tag: "NaN", none: NaN },
            { tag: "null", none: null },
            { tag: "undefined", none: undefined },
        ]
    }
    function test_gapStaysOpen(data) {
        const c = createTemporaryObject(lineChart, tc, { series: [[1, 3, data.none, data.none, 5, 4, data.none, 2, data.none]], unit: "", axis: true })
        compare(c.scaleTop, 8)
        compare(c.runsOf(c.series[0]).map(run => run.length), [2, 2, 1])

        // One mark: at the end.
        const marks = Parts.allShown(c, m => m.objectName === "kanteLineMark")
        compare(marks.length, 1)
        compare(marks[0].x + marks[0].width / 2, c.pointsOf(c.series[0])[7].x)

        c.hoverIndex = 2
        compare(Parts.allShown(c, m => m.objectName === "kanteHoverMark").length, 0)
        verify(shown(c, "–") !== null)
        c.hoverIndex = 4
        compare(shown(c, "–"), null)
        verify(shown(c, "5") !== null)
        compare(Parts.allShown(c, m => m.objectName === "kanteHoverMark").length, 1)
    }

    // It has no line: without a mark it would not be seen.
    function test_loneValueHasAMark() {
        const c = createTemporaryObject(lineChart, tc, { series: [[1, NaN, 3, NaN, 5, 4]] })
        compare(Parts.allShown(c, m => m.objectName === "kanteLineMark").length, 3)
    }

    function test_onlyGaps() {
        const c = createTemporaryObject(lineChart, tc, { series: [[NaN, NaN]] })
        compare(c.scaleTop, 1)
        compare(Parts.allShown(c, m => m.objectName === "kanteLineMark").length, 0)
    }
}

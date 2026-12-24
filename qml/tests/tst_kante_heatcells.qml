import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante
import "Parts.js" as Parts

/**
 * What a cell of KanteHeatGrid says and where the focus may go, as far as the grid's other tests
 * leave it open: values as given, the default number text, flat and empty scales, the nearest and
 * the outermost drawn cell, and that the bindings follow what these rules read.
 */
TestCase {
    id: tc
    name: "KanteHeatCells"
    width: 800
    height: 600
    visible: true
    when: windowShown

    Component {
        id: gridComponent
        KanteHeatGrid {
            width: 600
            locale: Qt.locale("en_US")
        }
    }

    function make(properties) {
        const g = createTemporaryObject(gridComponent, tc, properties)
        verify(g)
        return g
    }

    function test_valuesAsGiven() {
        const g = make({ cells: [[2, "3", "", null, undefined, { value: 4 }, { label: "x" }, { value: "" }]] })
        compare([0, 1, 5].map(c => g.valueOf(0, c)), [2, 3, 4])
        for (const c of [2, 3, 4, 6, 7, 8]) {
            verify(isNaN(g.valueOf(0, c)), "no value in column " + c)
        }
        verify(isNaN(g.valueOf(1, 0)), "no such row")
        compare(g.entryOf(0, 8), null)
        compare([g.hasLabel(0, 6), g.hasLabel(0, 5)], [true, false])
        compare([g.isEmpty(0, 2), g.isEmpty(0, 6)], [true, false])
    }

    function test_defaultNumberText() {
        const g = make({ unit: " %", cells: [[1.25, 2, 0.04]] })
        compare([0, 1, 2].map(c => g.textOf(0, c)), ["1.3 %", "2 %", "0 %"])
    }

    // The decimal point is the language's; thousands stay ungrouped. A formatter writes as it likes.
    function test_numberLocale() {
        const g = make({ unit: " %", locale: Qt.locale("de_DE"), cells: [[1.25, -2.5, 1200.5, -0.04]] })
        compare([0, 1, 2, 3].map(c => g.textOf(0, c)), ["1,3 %", "-2,5 %", "1200,5 %", "0 %"])
        verify(g.nameOf(0, 0).indexOf("1,3 %") >= 0, g.nameOf(0, 0))
        verify(g.legendModel.some(e => e.text === "298,3 %"), g.legendModel.map(e => e.text).join("|"))
        g.locale = Qt.locale("en_US")
        compare(g.textOf(0, 0), "1.3 %")
        g.formatter = v => v + "!"
        compare(g.textOf(0, 0), "1.25!")
    }

    function test_scales() {
        const flat = make({ cells: [[5, 5]] })
        verify(flat.flat)
        compare(flat.levelAt(0, 0), 0)
        compare(flat.legendModel.map(e => e.text), ["5"])

        const none = make({ cells: [[null]] })
        compare(none.dataRange, [0, 1])
        verify(!none.hasData)
        verify(none.hasEmpty)

        const fixed = make({ minValue: 0, maxValue: 4, cells: [[-3, 9]] })
        compare([fixed.levelOf(-3), fixed.levelOf(9), fixed.levelOf(NaN)], [0, 4, -1])
    }

    function test_nearestAndEnds() {
        // Drawn: (0, 0) and (3, 3); neither row nor column of (1, 2) has one.
        const g = make({ showEmpty: false, cells: [[1, null, null, null], [null, null, null, null],
                                                   [null, null, null, null], [null, null, null, 1]] })
        compare(g.nearestOf(1, 1), [0, 0])
        compare(g.nearestOf(2, 2), [3, 3])
        compare(g.endOf(-1, false), [0, 0])
        compare(g.endOf(-1, true), [3, 3])
        compare(g.endOf(3, false), [3, 3])
        compare(g.endOf(1, false), null)
        compare([g.focusable(0, 0), g.focusable(0, 1), g.focusable(-1, 0), g.focusable(0, 4)], [true, false, false, false])

        g.cells = [[null]]
        compare(g.nearestOf(0, 0), null)
    }

    function test_colours() {
        const g = make({ cells: [[1]] })
        verify(Qt.colorEqual(g.over(Qt.rgba(1, 1, 1, 0), Qt.rgba(0, 0, 0, 1)), "black"))
        verify(Qt.colorEqual(g.over(Qt.rgba(1, 1, 1, 1), Qt.rgba(0, 0, 0, 1)), "white"))
        verify(Qt.colorEqual(g.fillOf(-1), KanteStyle.backgroundColor))
        verify(Qt.colorEqual(g.ringInnerOf(2), KanteStyle.inkOn(g.fillOf(2))))
    }

    // What the names, texts and legend read, they follow.
    function test_bindingsFollow() {
        const g = make({ rowLabels: ["G"], columnLabels: ["1", "2"], cells: [[1, 2]] })
        const cursor = Parts.firstNamed(g, "kanteHeatCell")
        compare(cursor.Accessible.name, "G, 1: 1")

        g.unit = " s"
        compare(cursor.Accessible.name, "G, 1: 1 s")
        compare(cursor.QQC2.ToolTip.text, "G, 1: 1 s")
        compare(g.legendModel[4].text, "2 s")

        g.rowNames = ["G-Saite"]
        compare(cursor.Accessible.name, "G-Saite, 1: 1 s")
        g.columnNames = ["Bund 1"]
        compare(cursor.Accessible.name, "G-Saite, Bund 1: 1 s")

        g.cells = [[3, 7]]
        compare(g.dataRange, [3, 7])
        compare(cursor.Accessible.name, "G-Saite, Bund 1: 3 s")
        compare(g.legendModel[0].text, "3 s")

        g.formatter = v => "#" + v
        compare(cursor.Accessible.name, "G-Saite, Bund 1: #3")
        compare(g.legendModel[4].text, "#7")
    }

    // For apps only: the grid itself does not call these any more.
    function test_functionsForApps() {
        const g = make({ rowLabels: ["G", "D"], columnLabels: ["1", "2"], cells: [[0, 4], [8, 2]] })
        g.moveTo(0, 0)
        g.step(0, 0, 1, 0)
        compare([g.currentRow, g.currentColumn], [1, 0])
        g.step(1, 0, 1, 0)
        compare([g.currentRow, g.currentColumn], [1, 0], "no row below")

        compare([g.pick(["Eins"], ["1", "2"], 0), g.pick(["Eins"], ["1", "2"], 1), g.pick([], [], 0)], ["Eins", "2", ""])
        compare([g.legendText(0), g.legendText(4)], ["0", "8"])

        for (const level of [0, 4]) {
            const fill = g.fillOf(level)
            verify(KanteStyle.contrastOf(g.inkOf(fill), fill) >= 4.5, "text on level " + level)
        }
    }
}

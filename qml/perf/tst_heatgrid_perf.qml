import QtQuick
import QtTest
import Kante

/**
 * Create and update time of KanteHeatGrid at Mitori's size (25 rows, 40 columns, 1000 cells).
 * Not in the normal suite (timings flicker). Run:
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -import qml -input qml/perf/tst_heatgrid_perf.qml
 * Prints ms to create (with and without a first frame, drawn by grabImage) and, over 60 new `cells`, the median
 * ms of the assignment and of assignment plus frame. The budgets are about three times what a
 * loaded machine needs now; with an item per cell the grid needed about 300 and 80 ms.
 */
TestCase {
    id: tc
    name: "HeatGridPerf"
    width: 1600
    height: 800
    when: windowShown

    readonly property int rows: 25
    readonly property int columns: 40
    readonly property int updates: 60
    readonly property real createBudget: 150
    readonly property real updateBudget: 35

    function labels(n, prefix) {
        const out = []
        for (let i = 0; i < n; i++) {
            out.push(prefix + i)
        }
        return out
    }
    // Values 0..100, some cells without data, shifted by `d` so that every set differs.
    function cellsOf(d) {
        const out = []
        for (let r = 0; r < rows; r++) {
            const row = []
            for (let c = 0; c < columns; c++) {
                row.push((r * 7 + c * 3 + d * 11) % 17 === 0 ? null : (r * 31 + c * 17 + d * 13) % 101)
            }
            out.push(row)
        }
        return out
    }
    function median(a) {
        const b = a.slice().sort((x, y) => x - y)
        return b[Math.floor(b.length / 2)]
    }
    function count(item) {
        let n = 1
        for (let i = 0; i < item.children.length; i++) {
            n += count(item.children[i])
        }
        return n
    }

    Component {
        id: gridComponent
        KanteHeatGrid {
            width: 1500
            rowLabels: tc.labels(tc.rows, "R")
            columnLabels: tc.labels(tc.columns, "")
            cells: tc.cellsOf(0)
            scrollable: false
        }
    }

    function test_createAndUpdate() {
        KanteStyle.motion = false
        const t0 = Date.now()
        const g = createTemporaryObject(gridComponent, tc.Window.contentItem)
        const create = Date.now() - t0
        verify(g)
        grabImage(g)
        const first = Date.now() - t0

        const sets = []
        for (let i = 0; i < updates + 3; i++) {
            sets.push(cellsOf(i + 1))
        }
        const steps = []
        const frames = []
        for (let i = 0; i < updates + 3; i++) {
            const a = Date.now()
            g.cells = sets[i]
            const b = Date.now()
            grabImage(g)
            if (i >= 3) {
                steps.push(b - a)
                frames.push(Date.now() - a)
            }
        }
        const step = median(steps)
        const frame = median(frames)
        console.log("HEATGRID " + JSON.stringify({ create: create, first: first, step: step, frame: frame, items: count(g) }))
        verify(create < createBudget, "create " + create + " ms, budget " + createBudget)
        verify(step < updateBudget, "update " + step + " ms, budget " + updateBudget)
    }
}

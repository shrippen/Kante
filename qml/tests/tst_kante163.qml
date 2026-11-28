import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window
import QtTest
import Kante

/**
 * Kante 1.63, from Kontra's fretboard quiz and Mitori's technique map: KanteHeatGrid, a heat
 * grid with row and column labels, a number per cell, a legend, a tooltip and keyboard focus
 * per cell, and an accessible name per cell; wide grids scroll under standing row labels,
 * column labels stand upright, levels 0..4 as KanteStyle.levelColor, a focus ring on every level.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "Kante163"
    width: 800
    height: 600
    when: windowShown

    // KanteStyle is one for all test files: give the next one back the style it had.
    property int kindBefore: KanteStyle.Kind.System
    property bool darkBefore: false
    function init() {
        kindBefore = KanteStyle.kind
        darkBefore = KanteStyle.preferDark
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
        KanteStyle.preferDark = darkBefore
    }

    Component {
        id: gridComponent
        KanteHeatGrid {
            rowLabels: ["G", "D", "A", "E"]
            columnLabels: ["0", "1", "2", "3"]
            rowTitle: "Saite"
            columnTitle: "Bund"
            unit: " %"
            cells: [
                [100, 75, null, 0],
                [50, { value: 25, tip: "D, Bund 1: 1 von 4" }, 80, 60],
                [0, 100, { value: 40, label: "40!" }, 20],
                [10, 20, 30, { value: 90, accessibleName: "E, Bund 3: 90 Prozent" }]
            ]
        }
    }
    Component {
        id: chainComponent
        Column {
            property alias before: before
            property alias after: after
            property alias grid: chainGrid
            Item { id: before; objectName: "before"; width: 20; height: 20; activeFocusOnTab: true }
            KanteHeatGrid {
                id: chainGrid
                rowLabels: ["G", "D", "A", "E"]
                columnLabels: ["0", "1", "2", "3"]
                cells: [[1, 2, 3, 4], [1, 2, 3, 4], [1, 2, 3, 4], [1, 2, 3, 4]]
                onActivated: (r, c) => tc.onActivated(r, c)
            }
            Item { id: after; objectName: "after"; width: 20; height: 20; activeFocusOnTab: true }
        }
    }
    Component {
        id: heatmapComponent
        KanteHeatmap { levels: [0, 1, 2, 3, 4] }
    }
    // Mitori's technique map: long technique names, 24 attacks with a suffix, levels 0..4,
    // blank where a technique does not answer an attack.
    Component {
        id: mapComponent
        Column {
            property alias before: mapBefore
            property alias grid: mapGrid
            width: 320
            Item { id: mapBefore; width: 20; height: 20; activeFocusOnTab: true }
            KanteHeatGrid {
                id: mapGrid
                width: parent.width
                minValue: 0
                maxValue: 4
                showEmpty: false
                columnLabelsVertical: true
                rowLabelWidth: 90
                cellSize: KanteStyle.unit(26)
                rowLabels: ["Ikkyo (Ude-osae)", "Irimi-nage", "Shiho-nage omote und ura", "Kote-gaeshi"]
                columnLabels: {
                    const out = []
                    for (let c = 0; c < 24; c++) {
                        out.push((c % 2 ? "Katate-dori" : "Shomen-uchi") + " · " + (c + 1))
                    }
                    return out
                }
                cells: {
                    const out = []
                    for (let r = 0; r < 4; r++) {
                        const row = []
                        for (let c = 0; c < 24; c++) {
                            const l = (r + c) % 6
                            row.push(l === 5 ? null : { value: l, label: l > 0 ? String(l) : "" })
                        }
                        out.push(row)
                    }
                    return out
                }
                legendLevels: [1, 2, 3, 4]
                legendLabels: ["", "1 gesehen", "2 geübt", "3 sicher", "4 prüfungsreif"]
                noDataText: "keine Kombination"
                onActivated: (r, c) => tc.onActivated(r, c)
            }
        }
    }

    property int activations: 0
    property int lastRow: -1
    property int lastColumn: -1
    function onActivated(r, c) {
        activations++
        lastRow = r
        lastColumn = c
    }

    function make() {
        activations = 0
        const g = createTemporaryObject(gridComponent, tc.Window.contentItem)
        verify(g)
        g.activated.connect(onActivated)
        waitForRendering(g)
        return g
    }
    function findAll(item, pred) {
        let out = []
        for (let i = 0; i < item.children.length; i++) {
            const c = item.children[i]
            if (pred(c)) {
                out.push(c)
            }
            out = out.concat(findAll(c, pred))
        }
        return out
    }
    function named(item, name) {
        return findAll(item, c => c.objectName === name)
    }

    // The cells are drawn, not items: where a cell stands comes from cellRect, what it is from
    // the grid's functions. `cellBox` is a stand-in with an item's geometry.
    function cellBox(g, r, c) {
        return {
            get width() { return g.cellRect(r, c).width },
            get height() { return g.cellRect(r, c).height },
            mapToItem: (to, x, y) => g.mapToItem(to, g.cellRect(r, c).x + x, g.cellRect(r, c).y + y)
        }
    }
    function focused(g, r, c) {
        return g.currentRow === r && g.currentColumn === c && named(g, "kanteHeatCell")[0].activeFocus
    }
    function clickCell(g, r, c, dx, dy) {
        const p = g.cellRect(r, c)
        mouseClick(g, p.x + (dx === undefined ? p.width / 2 : dx), p.y + (dy === undefined ? p.height / 2 : dy))
    }

    function test_labelsAndCells() {
        const g = make()
        compare(g.rowCount, 4)
        compare(g.columnCount, 4)
        compare(named(g, "kanteHeatRowLabel").map(t => t.text), ["G", "D", "A", "E"])
        compare(named(g, "kanteHeatColumnLabel").map(t => t.text), ["0", "1", "2", "3"])
        compare(named(g, "kanteHeatCell").length, 1, "one focus item, not an item per cell")
        // Column labels stand over their cells, row labels left of them.
        const col = named(g, "kanteHeatColumnLabel")[2]
        const cell = cellBox(g, 0, 2)
        fuzzyCompare(col.mapToItem(g, col.width / 2, 0).x, cell.mapToItem(g, cell.width / 2, 0).x, 1)
        const label = named(g, "kanteHeatRowLabel")[1]
        verify(label.mapToItem(g, label.width, 0).x <= cellBox(g, 1, 0).mapToItem(g, 0, 0).x)
    }

    function test_numbersInCells() {
        const g = make()
        compare(g.textOf(0, 0), "100 %")
        compare(g.textOf(0, 2), "–", "no data")
        compare(g.textOf(2, 2), "40!", "label replaces the number")
        g.formatter = v => Math.round(v) + "/100"
        compare(g.textOf(0, 1), "75/100")
        // The number is drawn in the cell, unless showValues is off.
        compare(g.lookOf(0, 1).text, "75/100")
        verify(g.lookOf(0, 1).numbered)
        g.showValues = false
        verify(!g.lookOf(0, 1).numbered)
    }

    function test_levels() {
        const g = make()
        compare(g.scaleMin, 0)
        compare(g.scaleMax, 100)
        compare(g.levelAt(0, 0), 4)
        compare(g.levelAt(0, 3), 0)
        compare(g.levelAt(1, 1), 1)
        compare(g.levelAt(1, 0), 2)
        compare(g.levelAt(0, 2), -1, "no data")
        // Fixed ends: values outside clamp.
        g.minValue = 50
        g.maxValue = 90
        compare(g.levelAt(0, 0), 4)
        compare(g.levelAt(0, 3), 0)
        compare(g.levelAt(1, 2), 3)
    }

    function test_legend() {
        const g = make()
        compare(g.legendModel.map(e => e.text), ["0 %", "25 %", "50 %", "75 %", "100 %", "– Keine Daten"])
        verify(g.hasEmpty)
        const legend = named(g, "kanteHeatLegend")[0]
        const keys = named(g, "kanteHeatLegendKeys")[0]
        verify(findAll(keys, c => c.Accessible.name === "– Keine Daten").length === 1, "screen readers hear each key")
        g.legendLabels = ["wenig", undefined, undefined, undefined, "viel"]
        compare(g.legendModel[4].text, "viel")
        compare(g.legendModel[1].text, "25 %", "an undefined label keeps the value")
        g.legend = false
        verify(!legend.visible)
    }

    function test_accessibleNamesAndTips() {
        const g = make()
        // The focus item names the current cell.
        g.moveTo(0, 1)
        const focus = named(g, "kanteHeatCell")[0]
        compare(focus.Accessible.role, Accessible.Cell)
        compare(focus.Accessible.name, "G, 1: 75 %")
        compare(focus.QQC2.ToolTip.text, "G, 1: 75 %", "tooltip defaults to the name")
        compare(g.rowSummary(0), "G, 0: 100 %; G, 1: 75 %; G, 2: –; G, 3: 0 %", "a screen reader hears a row at a time")
        compare(g.tipOf(1, 1), "D, Bund 1: 1 von 4")
        compare(g.nameOf(3, 3), "E, Bund 3: 90 Prozent")
        compare(g.nameOf(0, 2), "G, 2: –")
    }

    function test_keyboard() {
        activations = 0
        const chain = createTemporaryObject(chainComponent, tc.Window.contentItem)
        const g = chain.grid
        waitForRendering(chain)
        chain.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        tryVerify(() => focused(g, 0, 0), 1000, "Tab focuses the current cell")
        verify(named(g, "kanteHeatCell")[0].QQC2.ToolTip.visible, "focus shows the tooltip")
        keyClick(Qt.Key_Right)
        verify(focused(g, 0, 1))
        keyClick(Qt.Key_Down)
        verify(focused(g, 1, 1))
        compare([g.currentRow, g.currentColumn], [1, 1])
        keyClick(Qt.Key_End)
        verify(focused(g, 1, 3))
        keyClick(Qt.Key_Home, Qt.ControlModifier)
        verify(focused(g, 0, 0))
        keyClick(Qt.Key_Up)
        verify(focused(g, 0, 0), "stays at the edge")
        keyClick(Qt.Key_End, Qt.ControlModifier)
        verify(focused(g, 3, 3))
        keyClick(Qt.Key_Return)
        compare(activations, 1)
        compare([lastRow, lastColumn], [3, 3])
        // Tab leaves the grid; Shift+Tab comes back to the current cell.
        keyClick(Qt.Key_Tab)
        verify(chain.after.activeFocus, "Tab leaves")
        keyClick(Qt.Key_Backtab)
        tryVerify(() => focused(g, 3, 3), 1000, "back at the current cell")
    }

    function test_click() {
        const g = make()
        clickCell(g, 2, 1)
        compare(activations, 1)
        compare([lastRow, lastColumn], [2, 1])
        verify(focused(g, 2, 1))
        g.interactive = false
        clickCell(g, 2, 1)
        compare(activations, 1, "not interactive: no activation")
        verify(!g.activeFocusOnTab)
    }

    // The pointer over a cell shows that cell's tooltip, after the delay; off the cells, none.
    function test_hoverTooltip() {
        const g = make()
        const tip = named(g, "kanteHeatHover")[0]
        verify(!tip.QQC2.ToolTip.visible)
        const p = g.cellRect(1, 1)
        mouseMove(g, p.x + p.width / 2, p.y + p.height / 2)
        tryVerify(() => tip.QQC2.ToolTip.visible, 2000, "tooltip on hover")
        compare(tip.QQC2.ToolTip.text, "D, Bund 1: 1 von 4")
        const q = g.cellRect(3, 3)
        mouseMove(g, q.x + q.width / 2, q.y + q.height / 2)
        tryCompare(tip.QQC2.ToolTip, "text", "E, Bund 3: 90 Prozent")
        // The gap between two cells is no cell.
        mouseMove(g, q.x - g.spacing / 2, q.y + q.height / 2)
        tryVerify(() => !tip.QQC2.ToolTip.visible, 2000, "none between cells")
    }

    // A click on the middle of any cell lands on that cell, and none between two cells.
    function test_clickFindsEveryCell() {
        const g = make()
        for (let r = 0; r < g.rowCount; r++) {
            for (let c = 0; c < g.columnCount; c++) {
                activations = 0
                clickCell(g, r, c)
                compare(activations, 1)
                compare([lastRow, lastColumn], [r, c])
            }
        }
        activations = 0
        const p = g.cellRect(0, 0)
        mouseClick(g, p.x + p.width + g.spacing / 2, p.y + p.height / 2)
        compare(activations, 0, "between two cells")
    }

    // The picture: per level the fill, the frame (level 0 and no data only) and the number are
    // in the pixels. The grid is on the ground so that a fill with alpha reads as it is shown.
    Component {
        id: pictureComponent
        Rectangle {
            property alias grid: pictureGrid
            width: 400
            height: 120
            color: KanteStyle.backgroundColor
            KanteHeatGrid {
                id: pictureGrid
                x: 10
                y: 10
                width: 380
                legend: false
                minValue: 0
                maxValue: 4
                formatter: v => "88"
                emptyText: "88"
                cells: [[0, 1, 2, 3, 4, null]]
            }
        }
    }
    function near(a, b, tolerance) {
        return Math.abs(a.r - b.r) <= tolerance && Math.abs(a.g - b.g) <= tolerance && Math.abs(a.b - b.b) <= tolerance
    }
    function dist(a, b) {
        return Math.abs(a.r - b.r) + Math.abs(a.g - b.g) + Math.abs(a.b - b.b)
    }
    // Pixels of the cell's inner part nearer to `ink` than halfway from `base`.
    function inked(img, box, ink, base) {
        const half = dist(ink, base) / 2
        let n = 0
        for (let y = box.y + 3; y < box.y + box.height - 3; y++) {
            for (let x = box.x + 3; x < box.x + box.width - 3; x++) {
                if (dist(img.pixel(x, y), ink) < half) {
                    n++
                }
            }
        }
        return n
    }
    function test_pictureOfEveryLevel() {
        for (const dark of [true, false]) {
            KanteStyle.preferDark = dark
            if (!dark && !KanteStyle.light) {
                skip("the platform theme is dark: no Leinen here")
            }
            const o = createTemporaryObject(pictureComponent, tc.Window.contentItem)
            const g = o.grid
            waitForRendering(o)
            const ground = g.fillOf(-1)
            // The canvas paints with the next frame: wait for the last level's fill.
            const last = g.cellRect(0, 4)
            tryVerify(() => !near(grabImage(o).pixel(g.x + last.x + 6, g.y + last.y + last.height / 2), ground, 0.03), 2000, "painted")
            const img = grabImage(o)
            for (let c = 0; c < 6; c++) {
                const level = g.levelAt(0, c)
                const look = g.lookOf(0, c)
                const where = (dark ? "dark" : "light") + " level " + level + ": "
                const box = g.cellRect(0, c)
                const px = (dx, dy) => img.pixel(g.x + box.x + dx, g.y + box.y + dy)
                const fill = level < 0 ? ground : g.fillOf(level)
                // Fill, between the frame and the number.
                verify(near(px(6, box.height / 2), fill, 0.03), where + "fill " + px(6, box.height / 2) + " want " + fill)
                // The frame lies on the ground, on the very edge; no other level has one.
                const edge = look.framed ? g.over(KanteStyle.frameColor, ground) : fill
                verify(near(px(0, box.height / 2), edge, 0.03), where + "edge " + px(0, box.height / 2) + " want " + edge)
                // The number, in its ink, on its plate where it needs one.
                const base = look.plate ? ground : fill
                const area = { x: g.x + box.x, y: g.y + box.y, width: box.width, height: box.height }
                verify(inked(img, area, look.ink, base) >= 4, where + "number")
            }
            // Without numbers no ink.
            g.showValues = false
            wait(100)
            const bare = grabImage(o)
            const look = g.lookOf(0, 1)
            const box = g.cellRect(0, 1)
            compare(inked(bare, { x: g.x + box.x, y: g.y + box.y, width: box.width, height: box.height },
                          look.ink, look.plate ? ground : g.fillOf(1)), 0, "no number without showValues")
        }
    }

    // A formatter reads what lives outside the grid (a language, a unit): when that changes,
    // the numbers are drawn anew.
    property bool noNumbers: false
    Component {
        id: formatterComponent
        Rectangle {
            property alias grid: formatterGrid
            width: 200
            height: 80
            color: KanteStyle.backgroundColor
            KanteHeatGrid {
                id: formatterGrid
                x: 10
                y: 10
                width: 180
                legend: false
                minValue: 0
                maxValue: 4
                formatter: v => tc.noNumbers ? "" : "88"
                cells: [[1, 2]]
            }
        }
    }
    function test_formatterDependenciesRepaint() {
        noNumbers = false
        const o = createTemporaryObject(formatterComponent, tc.Window.contentItem)
        const g = o.grid
        waitForRendering(o)
        const box = g.cellRect(0, 0)
        const area = { x: g.x + box.x, y: g.y + box.y, width: box.width, height: box.height }
        const look = g.lookOf(0, 0)
        const base = look.plate ? g.fillOf(-1) : g.fillOf(look.level)
        tryVerify(() => inked(grabImage(o), area, look.ink, base) >= 4, 2000, "numbers drawn")
        noNumbers = true
        tryVerify(() => inked(grabImage(o), area, look.ink, base) === 0, 2000, "numbers gone with the formatter's input")
        noNumbers = false
    }

    // Apps hang things on a cell (Mitori parents a marker ring to the tapped one) and read its
    // state: cellAt gives every cell an item that lies over it, follows the scroll and the data.
    Component {
        id: markComponent
        Rectangle {
            objectName: "mark"
            anchors.fill: parent
            color: "transparent"
        }
    }
    function test_cellAtGivesEveryCellAnItem() {
        const m = makeMap()
        const g = m.grid
        verify(g.cellAt(-1, 0) === null)
        verify(g.cellAt(0, 24) === null)
        verify(g.cellAt(4, 0) === null)
        // A gap is an item too, not drawn.
        const gap = g.cellAt(0, 5)
        verify(gap)
        verify(!gap.shown)
        compare([gap.row, gap.column], [0, 5])
        const cell = g.cellAt(1, 3)
        verify(cell.shown)
        compare(cell.level, g.levelAt(1, 3))
        compare(cell.value, g.valueOf(1, 3))
        compare(cell.text, g.textOf(1, 3))
        compare(g.cellAt(1, 3), cell, "the same item each time")
        // Exactly over its cell, and after a scroll.
        const view = named(g, "kanteHeatView")[0]
        function same() {
            const p = g.cellRect(1, 3)
            const q = cell.mapToItem(g, 0, 0)
            fuzzyCompare(q.x, p.x, 0.5)
            fuzzyCompare(q.y, p.y, 0.5)
            fuzzyCompare(cell.width, p.width, 0.5)
            fuzzyCompare(cell.height, p.height, 0.5)
        }
        same()
        view.contentX = 120
        same()
        // A mark on a cell stays there while the focus moves.
        const mark = markComponent.createObject(cell)
        g.moveTo(0, 0)
        g.moveTo(2, 1)
        compare(mark.parent, cell)
        fuzzyCompare(mark.mapToItem(g, 0, 0).x, g.cellRect(1, 3).x, 0.5)
        // The state follows the data.
        const cells = g.cells.map(row => row.slice())
        cells[1][3] = { value: 4, label: "4" }
        g.cells = cells
        tryCompare(cell, "level", 4)
        compare(cell.text, "4")
        // A tap on the item lands on the cell.
        activations = 0
        view.contentX = 0
        // The focus tooltip of the cell moved to would lie over it: take the focus away first.
        m.before.forceActiveFocus()
        wait(50)
        mouseClick(cell)
        compare(activations, 1)
        compare([lastRow, lastColumn], [1, 3])
        verify(cell.current)
        verify(focused(g, 1, 3))
        verify(!g.cellAt(0, 0).current)
        // Fewer columns: the item of a cell that is gone goes with it.
        g.columnLabels = []
        g.cells = cells.map(row => row.slice(0, 4))
        verify(g.cellAt(1, 3))
        verify(g.cellAt(1, 4) === null)
    }

    // Gapped column labels (only every third fret written): the name says the real fret.
    function test_gappedLabelsKeepTheRealName() {
        const g = make()
        g.columnLabels = ["0", "", "", "3"]
        compare(g.nameOf(0, 1), "G: 75 %", "no invented index")
        compare(g.tipOf(0, 1), "G: 75 %")
        g.columnNames = ["Bund 0", "Bund 1", "Bund 2", "Bund 3"]
        compare(g.nameOf(0, 1), "G, Bund 1: 75 %")
        compare(g.nameOf(0, 3), "G, Bund 3: 0 %")
        g.rowNames = ["G-Saite"]
        compare(g.nameOf(0, 1), "G-Saite, Bund 1: 75 %")
        compare(g.nameOf(1, 1), "D, Bund 1: 25 %", "label where no name")
    }

    // Cells shrink while the focus sat on a cell that goes away: Tab still lands on a cell.
    function test_shrinkKeepsAFocusedCell() {
        activations = 0
        const chain = createTemporaryObject(chainComponent, tc.Window.contentItem)
        const g = chain.grid
        g.columnLabels = []
        g.cells = [[1, 2, 3, 4, 5, 6], [1, 2, 3, 4, 5, 6], [1, 2, 3, 4, 5, 6], [1, 2, 3, 4, 5, 6]]
        waitForRendering(chain)
        chain.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        keyClick(Qt.Key_End, Qt.ControlModifier)
        compare([g.currentRow, g.currentColumn], [3, 5])
        keyClick(Qt.Key_Tab)
        verify(chain.after.activeFocus)
        g.rowLabels = ["G", "D"]
        g.cells = [[1, 2, 3], [1, 2, 3]]
        waitForRendering(chain)
        compare([g.currentRow, g.currentColumn], [1, 2], "clamped")
        keyClick(Qt.Key_Backtab)
        tryVerify(() => focused(g, 1, 2), 1000, "focus on a valid cell")
        keyClick(Qt.Key_Left)
        verify(focused(g, 1, 1), "arrows work")
        // Shrink while a cell that goes away holds the focus: it moves on, arrows still work.
        keyClick(Qt.Key_End)
        verify(focused(g, 1, 2))
        g.cells = [[1, 2], [1, 2]]
        tryVerify(() => focused(g, 1, 1), 1000, "focus moves to a valid cell")
        keyClick(Qt.Key_Up)
        verify(focused(g, 0, 1))
    }

    // Row title and column labels share one baseline.
    function test_headerBaseline() {
        const g = make()
        const title = named(g, "kanteHeatRowTitle")[0]
        const col = named(g, "kanteHeatColumnLabel")[0]
        fuzzyCompare(title.mapToItem(g, 0, title.baselineOffset).y, col.mapToItem(g, 0, col.baselineOffset).y, 1)
    }

    // The number reads on every level, dark and Leinen: in its ink or on its plate.
    function test_textReadsOnEveryLevel() {
        for (const dark of [true, false]) {
            KanteStyle.preferDark = dark
            if (!dark && !KanteStyle.light) {
                skip("the platform theme is dark: no Leinen here")
            }
            const g = make()
            for (let r = 0; r < g.rowCount; r++) {
                for (let c = 0; c < g.columnCount; c++) {
                    const look = g.lookOf(r, c)
                    const bg = look.plate ? g.fillOf(-1) : g.fillOf(look.level)
                    const ratio = KanteStyle.contrastOf(g.over(look.ink, bg), bg)
                    verify(ratio >= 4.5, (dark ? "dark" : "light") + " level " + look.level + ": " + ratio)
                }
            }
        }
    }

    // KanteHeatmap and KanteHeatGrid draw one scale: KanteStyle.levelColor(level, 4).
    function test_heatmapKeepsItsScale() {
        const h = createTemporaryObject(heatmapComponent, tc)
        for (let l = 0; l <= 4; l++) {
            compare(String(h.levelColor(l)), String(KanteStyle.levelColor(l, 4)))
        }
    }

    /** Bounding box of a (turned) item in `to`'s coordinates: [left, top, right, bottom]. */
    function boxIn(item, to) {
        const pts = [item.mapToItem(to, 0, 0), item.mapToItem(to, item.width, 0),
                     item.mapToItem(to, 0, item.height), item.mapToItem(to, item.width, item.height)]
        return [Math.min(...pts.map(p => p.x)), Math.min(...pts.map(p => p.y)),
                Math.max(...pts.map(p => p.x)), Math.max(...pts.map(p => p.y))]
    }
    function makeMap() {
        activations = 0
        const m = createTemporaryObject(mapComponent, tc.Window.contentItem)
        verify(m)
        waitForRendering(m)
        return m
    }

    // Whole values on 0..4 are the levels themselves, in KanteStyle.levelColor's colours.
    function test_discreteLevels() {
        const g = makeMap().grid
        for (let r = 0; r < 4; r++) {
            for (let c = 0; c < 24; c++) {
                const want = (r + c) % 6
                if (want === 5) {
                    compare(g.levelAt(r, c), -1)
                    continue
                }
                compare(g.levelAt(r, c), want, "value " + want + " is level " + want)
                compare(String(g.lookOf(r, c).color), String(KanteStyle.levelColor(want, 4)))
                compare(g.textOf(r, c), want > 0 ? String(want) : "", "level 0 without a number")
            }
        }
        verify(!g.lookOf(0, 0).numbered, "no number for an empty label")
        compare(g.nameOf(0, 0), "Ikkyo (Ude-osae), Shomen-uchi · 1: 0", "a blank cell still says its value")
        // The legend: the levels asked for with their words, then the blank places.
        compare(g.legendModel.map(e => e.text), ["1 gesehen", "2 geübt", "3 sicher", "4 prüfungsreif", "keine Kombination"])
        compare(String(g.legendModel[3].color), String(KanteStyle.levelColor(4, 4)))
    }

    // showEmpty false: no data is a blank gap, not drawn, not focusable, skipped by the keys.
    function test_blankGaps() {
        const m = makeMap()
        const g = m.grid
        verify(!g.lookOf(0, 5).shown)
        verify(!g.rowSummary(0).includes(g.nameOf(0, 5)), "screen readers skip the gap")
        m.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        tryVerify(() => focused(g, 0, 0), 1000)
        keyClick(Qt.Key_End)
        compare([g.currentRow, g.currentColumn], [0, 22], "End: the last drawn cell of the row")
        keyClick(Qt.Key_Right)
        compare([g.currentRow, g.currentColumn], [0, 22], "no drawn cell further on: stays")
        keyClick(Qt.Key_Home)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Right)
        compare(g.currentColumn, 4)
        keyClick(Qt.Key_Right)
        compare(g.currentColumn, 6, "the gap at 5 is skipped")
        keyClick(Qt.Key_Left)
        compare(g.currentColumn, 4, "back over the gap")
        keyClick(Qt.Key_Left)
        compare(g.currentColumn, 3)
        keyClick(Qt.Key_Down)
        compare([g.currentRow, g.currentColumn], [1, 3])
        keyClick(Qt.Key_Down)
        compare([g.currentRow, g.currentColumn], [3, 3], "the gap at (2, 3) is skipped")
        // A tap on a gap does nothing.
        const before = activations
        clickCell(g, 1, 4, 3, 3)
        compare(activations, before)
        // Cells change so that the current cell becomes a gap: it moves to a drawn one.
        g.currentRow = 0
        g.currentColumn = 5
        g.cells = g.cells.slice()
        verify(g.focusable(g.currentRow, g.currentColumn))
    }

    // A wide grid on a narrow screen: the cells scroll, the row labels stay, a scroll bar shows.
    function test_scrollKeepsRowLabels() {
        const m = makeMap()
        const g = m.grid
        verify(g.scrolling, "24 columns do not fit 320 px")
        const view = named(g, "kanteHeatView")[0]
        const bar = named(g, "kanteHeatScrollBar")[0]
        verify(bar.visible)
        verify(bar.height > 0)
        verify(view.width <= g.width - g.labelWidth)
        const label = named(g, "kanteHeatRowLabel")[2]
        const xBefore = label.mapToItem(g, 0, 0).x
        const cell = cellBox(g, 2, 0)
        const cellBefore = cell.mapToItem(g, 0, 0).x
        view.contentX = 200
        waitForRendering(g)
        compare(label.mapToItem(g, 0, 0).x, xBefore, "row label stays")
        fuzzyCompare(cell.mapToItem(g, 0, 0).x, cellBefore - 200, 1, "cells move")
        verify(label.visible)
        // Not scrollable: no scroll bar, the view as wide as the cells.
        g.scrollable = false
        verify(!g.scrolling)
        verify(!bar.visible)
    }

    // Arrow keys move the view along so the focused cell, ring included, stays in sight.
    function test_focusStaysInView() {
        const m = makeMap()
        const g = m.grid
        const view = named(g, "kanteHeatView")[0]
        function inView(r, c) {
            const cell = cellBox(g, r, c)
            const x = cell.mapToItem(view, 0, 0).x
            return x - g.ringRoom >= -0.5 && x + cell.width + g.ringRoom <= view.width + 0.5
        }
        m.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        tryVerify(() => focused(g, 0, 0), 1000)
        compare(view.contentX, 0)
        for (let i = 0; i < 12; i++) {
            keyClick(Qt.Key_Right)
            verify(inView(g.currentRow, g.currentColumn), "column " + g.currentColumn + " in view")
        }
        verify(view.contentX > 0, "the view moved")
        keyClick(Qt.Key_End, Qt.ControlModifier)
        verify(inView(g.currentRow, g.currentColumn), "last cell in view")
        fuzzyCompare(view.contentX, view.contentWidth - view.width, 1)
        keyClick(Qt.Key_Home, Qt.ControlModifier)
        verify(inView(0, 0))
        compare(view.contentX, 0)
    }

    // Upright column labels: whole, inside the header, all starting on one line above the
    // cells (the row title stands on it), and the columns narrower than the names are long.
    function test_verticalLabelsWhole() {
        const g = makeMap().grid
        g.rowTitle = "Technik"
        waitForRendering(g)
        const labels = named(g, "kanteHeatColumnLabel")
        compare(labels.length, 24)
        const first = cellBox(g, 0, 0).mapToItem(g, 0, 0).y
        const starts = []
        for (let i = 0; i < labels.length; i++) {
            const t = labels[i]
            verify(!t.truncated, "label " + i + " whole")
            compare(t.rotation, -90)
            verify(t.implicitWidth <= t.width + 0.5, "label " + i + " fits its length")
            const box = boxIn(t, g)
            verify(box[1] >= -0.5, "label " + i + " not above the grid")
            verify(box[3] <= first + 0.5, "label " + i + " ends above the cells")
            const cell = cellBox(g, 0, i)
            const cx = cell.mapToItem(g, cell.width / 2, 0).x
            verify(box[0] >= cx - cell.width / 2 - 0.5 && box[2] <= cx + cell.width / 2 + 0.5, "label " + i + " over its column")
            starts.push(box[3])
        }
        for (const y of starts) {
            fuzzyCompare(y, starts[0], 0.5, "one start line")
        }
        verify(g.cellWidth < labels[0].implicitWidth, "columns narrower than their names")
        const title = named(g, "kanteHeatRowTitle")[0]
        fuzzyCompare(title.mapToItem(g, 0, title.baselineOffset).y, starts[0], 1, "row title on the start line")
        // Capped: the labels elide and the full name is the tooltip.
        g.columnLabelMaxLength = 40
        waitForRendering(g)
        const t = labels[3]
        verify(t.truncated)
        verify(boxIn(t, g)[3] <= first + 0.5)
        compare(t.parent.tip, "Katate-dori · 4")
        g.columnTips = ["", "", "", "片手取り"]
        compare(t.parent.tip, "片手取り")
    }

    // Long row names: capped by rowLabelWidth, elided, the full name as a tooltip.
    function test_longRowLabels() {
        const g = makeMap().grid
        compare(g.labelWidth, 90)
        verify(g.naturalLabelWidth > 90)
        const label = named(g, "kanteHeatRowLabel")[2]
        compare(label.width, 90)
        verify(label.truncated)
        compare(label.QQC2.ToolTip.text, "Shiho-nage omote und ura")
        verify(cellBox(g, 2, 0).mapToItem(g, 0, 0).x >= label.mapToItem(g, label.width, 0).x)
        verify(!named(g, "kanteHeatRowLabel")[1].truncated, "a short name stays whole")
        g.rowLabelWidth = 0
        compare(g.labelWidth, g.naturalLabelWidth)
        verify(!label.truncated)
    }

    // The focus ring shows on every level, the full focus colour of level 4 too: its outer
    // line stands out from the ground, its inner line from the fill (3:1, WCAG non-text), dark and light.
    function test_focusRingOnEveryLevel() {
        for (const dark of [true, false]) {
            KanteStyle.preferDark = dark
            if (!dark && !KanteStyle.light) {
                skip("the platform theme is dark: no Leinen here")
            }
            const m = makeMap()
            const g = m.grid
            const ground = g.fillOf(-1)
            for (let l = 0; l <= 4; l++) {
                compare(g.levelAt(0, l), l)
                g.moveTo(0, l)
                verify(focused(g, 0, l))
                const cell = named(g, "kanteHeatCell")[0]
                const ring = named(cell, "kanteHeatRing")[0]
                const inner = named(cell, "kanteHeatRingInner")[0]
                verify(ring.visible)
                const fill = g.fillOf(l)
                const outer = KanteStyle.contrastOf(g.over(ring.border.color, ground), ground)
                const inside = KanteStyle.contrastOf(g.over(inner.border.color, fill), fill)
                verify(outer >= 3, (dark ? "dark" : "light") + " level " + l + " outer " + outer)
                verify(inside >= 3, (dark ? "dark" : "light") + " level " + l + " inner " + inside)
                verify(inner.border.width >= KanteStyle.lineWidth)
            }
        }
    }

    // Right to left the first column is on the right: the view starts at the right end.
    Component {
        id: rtlComponent
        Item {
            property alias grid: rtlGrid
            width: 320
            height: 300
            LayoutMirroring.enabled: true
            LayoutMirroring.childrenInherit: true
            KanteHeatGrid {
                id: rtlGrid
                width: parent.width
                rowLabels: ["A", "B"]
                cells: [[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]]
            }
        }
    }
    function test_rightToLeftStartsAtTheFirstColumn() {
        const o = createTemporaryObject(rtlComponent, tc.Window.contentItem)
        const g = o.grid
        waitForRendering(o)
        verify(g.scrolling)
        const view = named(g, "kanteHeatView")[0]
        tryVerify(() => Math.abs(view.contentX - (view.contentWidth - view.width)) < 1, 1000, "at the right end")
        const cell = cellBox(g, 0, 0)
        const x = cell.mapToItem(view, 0, 0).x
        verify(x >= 0 && x + cell.width <= view.width + 0.5, "first column in view")
        const label = named(g, "kanteHeatRowLabel")[0]
        verify(label.mapToItem(o, 0, 0).x > view.mapToItem(o, 0, 0).x, "row labels on the right")
        // A click lands on the cell standing there: the first column is on the right.
        g.activated.connect(onActivated)
        activations = 0
        clickCell(g, 1, 0)
        compare(activations, 1)
        compare([lastRow, lastColumn], [1, 0])
    }

    // showEmpty false and no cell drawn: no Tab stop that shows nothing.
    function test_allGapsTakeNoTab() {
        const chain = createTemporaryObject(chainComponent, tc.Window.contentItem)
        const g = chain.grid
        g.showEmpty = false
        g.cells = [[null, null], [null, null]]
        waitForRendering(chain)
        verify(!g.activeFocusOnTab, "nothing to focus")
        chain.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        verify(chain.after.activeFocus, "Tab goes past the grid")
        // Focus forced onto the grid: still no gap takes it.
        g.forceActiveFocus()
        wait(50)
        verify(named(g, "kanteHeatCell").every(c => !c.activeFocus))
    }

    // The current cell set from outside onto a gap: Tab lands on a drawn cell with its ring.
    function test_currentOnAGapFromOutside() {
        const chain = createTemporaryObject(chainComponent, tc.Window.contentItem)
        const g = chain.grid
        g.showEmpty = false
        g.cells = [[1, null, 2, 4], [3, 4, null, 1], [1, 1, 1, 1], [1, 1, 1, 1]]
        waitForRendering(chain)
        g.currentRow = 0
        g.currentColumn = 1
        chain.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        tryVerify(() => named(g, "kanteHeatCell").some(c => c.activeFocus), 1000, "a cell has the focus")
        const cell = named(g, "kanteHeatCell").filter(c => c.activeFocus)[0]
        verify(cell.shown, "not a gap")
        verify(named(cell, "kanteHeatRing")[0].visible, "its ring shows")
        verify(g.focusable(g.currentRow, g.currentColumn))
        // moveTo onto a gap does not take the focus there either.
        g.moveTo(1, 2)
        verify(!focused(g, 1, 2))
        verify(g.focusable(g.currentRow, g.currentColumn))
    }

    // Level 0 stands apart from a gap: a rule frame; a gap is not framed, nor its legend key.
    function test_levelZeroApartFromAGap() {
        const g = makeMap().grid
        compare(g.levelAt(0, 0), 0)
        verify(g.lookOf(0, 0).framed, "level 0 framed")
        verify(!g.lookOf(0, 1).framed, "level 1 not")
        const gapEntry = g.legendModel[g.legendModel.length - 1]
        compare(gapEntry.text, "keine Kombination")
        compare(gapEntry.frame, false)
        const keys = named(g, "kanteHeatLegendKeys")[0]
        const key = findAll(keys, c => c.objectName === "kanteLegendKey" && c.parent.Accessible.name === "keine Kombination")[0]
        verify(key)
        compare(key.border.width, 0, "a blank key like the blank place")
        g.showEmpty = true
        compare(g.legendModel[g.legendModel.length - 1].frame, true)
    }

    // All values alike on a scale from the cells: level 0, one legend key.
    function test_flatScale() {
        const g = make()
        g.cells = [[0, 0, 0], [0, 0, 0]]
        compare(g.levelAt(0, 0), 0)
        compare(g.legendModel.map(e => e.text), ["0 %", "– Keine Daten"])
        g.cells = [[5, 5], [5, 5]]
        compare(g.levelAt(1, 1), 0)
        compare(g.legendModel.map(e => e.text), ["5 %", "– Keine Daten"])
    }

    // The app sets the current cell onto a gap while a cell has the focus: a drawn cell takes it.
    function test_currentOntoAGapWhileFocused() {
        const chain = createTemporaryObject(chainComponent, tc.Window.contentItem)
        const g = chain.grid
        g.showEmpty = false
        g.cells = [[1, null, 2, 4], [3, 4, null, 1], [1, 1, 1, 1], [1, 1, 1, 1]]
        waitForRendering(chain)
        chain.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        tryVerify(() => focused(g, 0, 0), 1000)
        g.currentColumn = 1
        tryVerify(() => named(g, "kanteHeatCell").some(c => c.activeFocus), 1000, "a cell has the focus again")
        const cell = named(g, "kanteHeatCell").filter(c => c.activeFocus)[0]
        verify(cell.shown, "not a gap")
        verify(named(cell, "kanteHeatRing")[0].visible, "its ring shows")
        verify(g.focusable(g.currentRow, g.currentColumn))
        // 1.64: the nearest drawn cell of the row, the one further on.
        compare([g.currentRow, g.currentColumn], [0, 2])
        keyClick(Qt.Key_Right)
        verify(focused(g, 0, 3), "the next key moves on")
    }

    // Focus moves to a cell whose row with the old column would be a gap: it stays there.
    function test_focusThroughAGapOnTheWay() {
        const chain = createTemporaryObject(chainComponent, tc.Window.contentItem)
        const g = chain.grid
        g.showEmpty = false
        g.cells = [[1, null, 2, 4], [3, 4, null, 1], [1, 1, 1, 1], [1, 1, 1, 1]]
        waitForRendering(chain)
        chain.before.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        g.moveTo(0, 2)
        verify(focused(g, 0, 2))
        // Row 1 with column 2 is a gap on the way to (1, 1).
        g.currentRow = 1
        g.currentColumn = 1
        wait(50)
        verify(focused(g, 1, 1), "focused cell keeps the focus")
        compare([g.currentRow, g.currentColumn], [1, 1])
        // The same by a click.
        g.moveTo(0, 2)
        verify(focused(g, 0, 2))
        clickCell(g, 1, 1)
        wait(50)
        verify(focused(g, 1, 1), "clicked cell keeps the focus")
        compare([g.currentRow, g.currentColumn], [1, 1])
    }
}

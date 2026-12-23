import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window
import QtTest
import Kante

/**
 * KanteHeatGrid draws its cells in one canvas (perf-heatgrid): the picture per level, a formatter
 * that reads from outside, and cellAt, which gives every cell an item an app can hang a mark on
 * (Mitori's marker ring and its tests).
 */
TestCase {
    id: tc
    name: "KanteHeatCanvas"
    width: 800
    height: 600
    when: windowShown

    property int activations: 0
    property int lastRow: -1
    property int lastColumn: -1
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
    function onActivated(r, c) {
        activations++
        lastRow = r
        lastColumn = c
    }

    // Mitori's technique map: 24 columns on 320 px, so the cells scroll; blank where nothing fits.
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
                rowLabelWidth: 90
                cellSize: KanteStyle.unit(26)
                rowLabels: ["Ikkyo", "Irimi-nage", "Shiho-nage", "Kote-gaeshi"]
                columnLabels: {
                    const out = []
                    for (let c = 0; c < 24; c++) {
                        out.push("A " + (c + 1))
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
                onActivated: (r, c) => tc.onActivated(r, c)
            }
        }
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
    function focused(g, r, c) {
        return g.currentRow === r && g.currentColumn === c && named(g, "kanteHeatCell")[0].activeFocus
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

    // The canvas is as large as the view: after a scroll it paints the cells that came into view.
    Component {
        id: scrollComponent
        Rectangle {
            property alias grid: scrollGrid
            width: 220
            height: 80
            color: KanteStyle.backgroundColor
            KanteHeatGrid {
                id: scrollGrid
                width: 200
                legend: false
                showValues: false
                minValue: 0
                maxValue: 4
                cells: [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4]]
            }
        }
    }
    function test_scrollRepaints() {
        const o = createTemporaryObject(scrollComponent, tc.Window.contentItem)
        const g = o.grid
        waitForRendering(o)
        const view = named(g, "kanteHeatView")[0]
        verify(g.scrolling)
        view.contentX = view.contentWidth - view.width
        const box = g.cellRect(0, 11)
        const fill = g.fillOf(4)
        tryVerify(() => near(grabImage(o).pixel(box.x + 6, box.y + box.height / 2), fill, 0.03), 2000, "last cell painted")
    }

    // New cells that are more than the old ones: no binding reads a row that is not there yet.
    Component {
        id: plainComponent
        KanteHeatGrid {
            width: 300
            cells: [[1, 2], [3, 4]]
        }
    }
    function test_cellsGrow() {
        failOnWarning(/TypeError/)
        const g = createTemporaryObject(plainComponent, tc.Window.contentItem)
        const big = []
        for (let r = 0; r < 6; r++) {
            big.push([1, 2, 3, 4, 5, 6])
        }
        g.cells = big
        compare([g.rowCount, g.columnCount], [6, 6])
        compare(g.textOf(5, 5), "6")
        g.cells = [[1, 2, 3, 4], [1, 2, 3, 4]]
        g.cells = [[1, 2, 3, 4, 5]]
        compare([g.rowCount, g.columnCount], [1, 5])
        waitForRendering(g)
    }

    // Mitori's keys test: the item of a cell takes the focus, the next key moves from that cell.
    function test_focusOnACellItem() {
        activations = 0
        const m = createTemporaryObject(mapComponent, tc.Window.contentItem)
        waitForRendering(m)
        const g = m.grid
        const cell = g.cellAt(1, 2)
        cell.forceActiveFocus(Qt.TabFocusReason)
        compare([g.currentRow, g.currentColumn], [1, 2])
        verify(focused(g, 1, 2), "the focus item stands on it")
        keyClick(Qt.Key_Right)
        compare([g.currentRow, g.currentColumn], [1, 3])
        keyClick(Qt.Key_Return)
        compare(activations, 1)
        compare([lastRow, lastColumn], [1, 3])
        // A gap takes no focus.
        g.cellAt(0, 5).forceActiveFocus(Qt.TabFocusReason)
        compare(g.currentColumn, 3)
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
        const m = createTemporaryObject(mapComponent, tc.Window.contentItem)
        waitForRendering(m)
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
}

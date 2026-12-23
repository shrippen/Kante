pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * Heat grid, song map and search field scroll with Kante's bar, not the style's: the flat bar
 * follows contentX, its handle drags and its track pages; rows of the search field end before
 * the bar. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteScrollBars"
    width: 420
    height: 420
    visible: true
    when: windowShown

    Component {
        id: mapComponent
        KanteSongMap {
            width: 300
            values: Array.from({ length: 120 }, (_, i) => (i % 5) / 4)
        }
    }

    Component {
        id: gridComponent
        KanteHeatGrid {
            width: 300
            scrollable: true
            columnLabels: Array.from({ length: 40 }, (_, i) => String(i))
            rowLabels: ["A", "B"]
            cells: [0, 1].map(() => Array.from({ length: 40 }, () => ({ level: 1 })))
        }
    }

    Component {
        id: comboComponent
        KanteSearchCombo {
            width: 240
            model: Array.from({ length: 40 }, (_, i) => "Row " + i)
        }
    }

    Component {
        id: pageComponent
        Item {
            property alias map: hiddenMap
            KanteSongMap {
                id: hiddenMap
                width: 300
                values: Array.from({ length: 120 }, () => 0.5)
            }
        }
    }

    Component {
        id: mirroredComponent
        Item {
            property alias list: mirroredList
            width: 300
            height: 200
            LayoutMirroring.enabled: true
            LayoutMirroring.childrenInherit: true
            KanteListView {
                id: mirroredList
                anchors.fill: parent
                model: 20
                delegate: Rectangle {
                    width: ListView.view.rowWidth
                    height: 50
                }
            }
        }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function make(component) {
        const item = createTemporaryObject(component, tc)
        verify(item)
        wait(50)
        return item
    }

    // Drag the handle to the end, page back by the track, scroll from outside.
    function checkFlat(bar) {
        const view = bar.sideways
        const handle = findChild(bar, "kanteScrollHandle")
        const end = view.contentWidth - view.width
        verify(bar.visible)
        verify(end > 0)
        compare(bar.handleY, 0)
        verify(handle.width < bar.width)
        verify(handle.height < bar.height)

        const y = bar.height / 2
        mousePress(bar, 4, y)
        mouseMove(bar, 40, y)
        mouseMove(bar, bar.width + 50, y)
        mouseRelease(bar, bar.width + 50, y)
        fuzzyCompare(view.contentX, end, 0.5, "dragged to the end")
        fuzzyCompare(handle.x + handle.width, bar.width, 1)

        mouseClick(bar, 1, y)
        fuzzyCompare(view.contentX, Math.max(0, end - 0.9 * view.width), 0.5, "one page back")

        view.contentX = end / 2
        fuzzyCompare(bar.handleY, bar.room / 2, 0.5, "the handle follows")
    }

    function test_songMap() {
        const map = make(mapComponent)
        const bar = findChild(map, "kanteSongMapScrollBar")
        verify(bar)
        verify(bar.y >= map.barHeight + map.labelHeight, "below the bar numbers")
        checkFlat(bar)
        map.values = [1, 0.5]
        tryVerify(() => !bar.visible)
        compare(map.implicitHeight, map.barHeight + map.labelHeight)
    }

    // A page behind another tab: hiding it changes no height, or what lies below jumps.
    function test_songMapHidden() {
        const page = make(pageComponent)
        const high = page.map.implicitHeight
        verify(high > page.map.barHeight + page.map.labelHeight)
        page.visible = false
        compare(page.map.implicitHeight, high)
    }

    // Right to left the rows still lie beside the bar.
    function test_mirroredList() {
        const list = make(mirroredComponent).list
        tryVerify(() => list.scrollable)
        const bar = findChild(list, "kanteScrollBar")
        const row = list.itemAtIndex(0)
        verify(row.x + row.width <= bar.x || bar.x + bar.width <= row.x, "row " + row.x + ".." + (row.x + row.width) + ", bar at " + bar.x)
    }

    function test_heatGrid() {
        const grid = make(gridComponent)
        const bar = findChild(grid, "kanteHeatScrollBar")
        verify(bar.sideways, "Kante's bar")
        checkFlat(bar)
    }

    function test_searchField() {
        const combo = make(comboComponent)
        combo.openList()
        const list = findChild(combo, "popup").contentItem
        tryVerify(() => list.scrollable)
        const bar = findChild(list, "kanteScrollBar")
        verify(bar.visible)
        tryVerify(() => list.itemAtIndex(0) !== null)
        verify(list.itemAtIndex(0).width <= bar.x, "rows end before the bar")

        const popup = findChild(combo, "popup")
        verify(popup.topPadding + bar.y > KanteStyle.chamferSmall, "clear of the cut corner")

        mouseClick(bar, bar.width / 2, bar.height - 2)
        verify(list.contentY > 0, "the track pages")
        verify(popup.visible, "the list stays open")

        combo.model = ["Row 1", "Row 2"]
        tryVerify(() => !list.scrollable)
    }
}

import QtQuick
import QtTest
import Kante

/**
 * Kante 1.86: `KanteTableHeader` sorts. It asks (`sortRequested`) and shows the sort; the
 * app owns it. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteSortHeader"
    width: 600
    height: 200
    visible: true
    when: windowShown

    Component {
        id: headerComponent
        KanteTableHeader {
            width: 400
            columns: [{ title: "Name", width: 0 }, { title: "Zahl", width: 80, align: 2 }, { title: "Fix", width: 60, sortable: false }]
        }
    }

    property var asked: []

    function make(props) {
        const h = createTemporaryObject(headerComponent, tc, props)
        asked = []
        h.sortRequested.connect(c => asked.push(c))
        return h
    }

    function test_clickAndKeys() {
        const h = make({ sortable: true })
        const c = h.children.filter(i => i.objectName === "head.1")[0]
        mouseClick(c)
        compare(asked.length, 1)
        compare(asked[0], 1)
        verify(c.activeFocus)

        keyClick(Qt.Key_Space)
        keyClick(Qt.Key_Return)
        keyClick(Qt.Key_Enter)
        compare(asked.length, 4)
        keyClick(Qt.Key_A)
        compare(asked.length, 4)
    }

    function test_arrowAndName() {
        const h = make({ sortable: true, sortColumn: 1, sortOrder: Qt.DescendingOrder })
        const cells = h.children.filter(i => i.objectName.startsWith("head."))
        verify(!cells[0].sorted)
        verify(cells[1].sorted)
        compare(cells[1].Accessible.name, "Zahl, absteigend")
        compare(cells[0].Accessible.name, "Name")
        h.sortOrder = Qt.AscendingOrder
        compare(cells[1].Accessible.name, "Zahl, aufsteigend")
        compare(h.sortColumn, 1)
        h.sortColumn = -1
        compare(cells[1].Accessible.name, "Zahl")
    }

    function test_columnOptOut() {
        const h = make({ sortable: true })
        const c = h.children.filter(i => i.objectName === "head.2")[0]
        verify(!c.activeFocusOnTab)
        mouseClick(c)
        c.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(asked.length, 0)
    }

    function cellsOf(h) {
        return h.children.filter(i => i.objectName.startsWith("head."))
    }

    // Klappe's shot list reads text, truncated and contentWidth of the ColumnHeader children.
    function test_columnHeaderChildrenKeepTitleProperties() {
        const h = make({ width: 200 })
        const heads = h.children.filter(i => i.Accessible.role === Accessible.ColumnHeader)
        compare(heads.length, 3)
        compare(heads[0].text, "Name")
        compare(heads[1].text, "Zahl")
        verify(!heads[0].truncated)
        verify(heads[0].contentWidth > 0)
        compare(heads[0].width, h.columnWidth(0))
    }

    // Without sortable the screen reader hears what it heard before: one column header per
    // title, no press action, no second text node.
    function test_screenReaderUnchangedWithoutSortable() {
        const h = make({})
        const cells = cellsOf(h)
        for (let i = 0; i < cells.length; i++) {
            cells[i].Accessible.pressAction()
            const title = cellsOf(h)[i].children.filter(c => c.objectName === "title." + i)[0]
            verify(title.Accessible.ignored)
            compare(cells[i].Accessible.name, h.columns[i].title)
        }
        compare(asked.length, 0)
    }

    function test_pressActionOnlyWhereSortable() {
        const h = make({ sortable: true })
        const cells = cellsOf(h)
        cells[2].Accessible.pressAction()
        compare(asked.length, 0)
        cells[0].Accessible.pressAction()
        compare(asked.length, 1)
        compare(asked[0], 0)
    }

    function test_layoutWithoutSortable() {
        const h = make({ spacing: 10 })
        const cells = cellsOf(h)
        compare(h.columnWidth(0), 400 - 80 - 60 - 20)
        for (let i = 0; i < 3; i++) {
            compare(cells[i].x, h.columnX(i))
            compare(cells[i].width, h.columnWidth(i))
            const title = cellsOf(h)[i].children.filter(c => c.objectName === "title." + i)[0]
            compare(title.x, 0)
            compare(title.width, h.columnWidth(i))
        }
    }

    function test_arrowSidesAndRoom() {
        const h = make({ sortable: true, spacing: 10, sortColumn: 1 })
        const cells = cellsOf(h)
        const title = i => cells[i].children.filter(c => c.objectName === "title." + i)[0]
        const arrow = i => cells[i].children.filter(c => c.objectName === "arrow." + i)[0]
        // Right-aligned column: the arrow at the left edge, the title after it.
        verify(arrow(1).visible)
        compare(arrow(1).x, 0)
        verify(title(1).x >= arrow(1).width)
        verify(title(1).x + title(1).width <= cells[1].width)
        // Left-aligned column: the arrow at the right edge, the title before it.
        h.sortColumn = 0
        compare(arrow(0).x + arrow(0).width, cells[0].width)
        verify(title(0).x + title(0).width <= arrow(0).x)
        // A column narrower than the arrow gives the title no negative width.
        h.columns = [{ title: "A", width: 4 }]
        verify(title(0).width >= 0)
    }

    function test_focusFrameOnKeyboardOnly() {
        const h = make({ sortable: true })
        const c = cellsOf(h)[0]
        mouseClick(c)
        verify(c.activeFocus)
        verify(!c.visualFocus)
        c.focus = false
        h.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        verify(c.visualFocus)
    }

    function test_notSortableByDefault() {
        const h = make({})
        const cells = h.children.filter(i => i.objectName.startsWith("head."))
        compare(cells.length, 3)
        for (const c of cells) {
            verify(!c.activeFocusOnTab)
            verify(c.Accessible.role === Accessible.ColumnHeader)
            mouseClick(c)
        }
        compare(asked.length, 0)
    }
}

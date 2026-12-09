import QtQuick
import QtTest
import Kante

/**
 * Kante 1.87: `KanteTableHeader` sorts. It asks (`sortRequested`) and shows the sort; the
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

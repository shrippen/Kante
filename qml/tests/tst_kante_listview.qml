pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * KanteListView: rowWidth is the full width while nothing scrolls and the width less the bar's
 * gutter while it does, a delegate bound to it ends left of the bar, the handle drags and the
 * track pages. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteListView"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Component {
        id: scene
        Item {
            width: 300
            height: 200
            property alias list: lv
            KanteListView {
                id: lv
                anchors.fill: parent
                model: 20
                delegate: Rectangle {
                    required property int index
                    objectName: "row" + index
                    width: ListView.view.rowWidth
                    height: 50
                    color: "gray"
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

    function make() {
        const s = createTemporaryObject(scene, tc)
        verify(s)
        wait(20)
        return s
    }

    function test_rowWidthScrollable() {
        const s = make()
        verify(s.list.scrollable)
        const gutter = s.list.barWidth + KanteStyle.unit(4)
        compare(s.list.rowWidth, s.list.width - gutter)
        const bar = findChild(s.list, "kanteScrollBar")
        verify(bar.visible)
        const row = findChild(s.list.contentItem, "row0")
        verify(row)
        compare(row.width, s.list.rowWidth)
        verify(row.x + row.width <= bar.x)
    }

    function test_rowWidthShort() {
        const s = make()
        s.list.model = 2
        wait(20)
        verify(!s.list.scrollable)
        compare(s.list.rowWidth, s.list.width)
        verify(!findChild(s.list, "kanteScrollBar").visible)
        compare(findChild(s.list.contentItem, "row0").width, s.list.width)
    }

    function test_handleDrag() {
        const s = make()
        const handle = findChild(s.list, "kanteScrollHandle")
        const bar = findChild(s.list, "kanteScrollBar")
        compare(s.list.contentY, 0)
        const x = bar.x + bar.width / 2
        mousePress(s.list, x, handle.height / 2)
        mouseMove(s.list, x, handle.height / 2 + 40)
        mouseRelease(s.list, x, handle.height / 2 + 40)
        verify(s.list.contentY > 0)
        compare(handle.y, 40)
    }

    // A real mouse drags in small steps; the list must not take the drag over.
    function test_handleDragInSteps() {
        const s = make()
        const handle = findChild(s.list, "kanteScrollHandle")
        const bar = findChild(s.list, "kanteScrollBar")
        const x = bar.x + bar.width / 2
        let y = handle.height / 2
        mousePress(s.list, x, y)
        for (let i = 0; i < 20; i++) {
            y += 4
            mouseMove(s.list, x, y)
        }
        mouseRelease(s.list, x, y)
        compare(handle.y, 80)
    }

    function test_trackPages() {
        const s = make()
        const bar = findChild(s.list, "kanteScrollBar")
        mouseClick(s.list, bar.x + bar.width / 2, s.list.height - 4)
        compare(s.list.contentY, 180)
    }

    // The track above the handle pages back; a drag past the ends stops there.
    function test_pageUpAndEnds() {
        const s = make()
        const handle = findChild(s.list, "kanteScrollHandle")
        const bar = findChild(s.list, "kanteScrollBar")
        const x = bar.x + bar.width / 2
        mouseClick(s.list, x, s.list.height - 4)
        mouseClick(s.list, x, s.list.height - 4)
        compare(s.list.contentY, 360)
        mouseClick(s.list, x, 2)
        compare(s.list.contentY, 180)
        mousePress(s.list, x, handle.y + 2)
        mouseMove(s.list, x, 1000)
        compare(s.list.contentY, 800)
        mouseMove(s.list, x, -100)
        compare(s.list.contentY, 0)
        mouseRelease(s.list, x, -100)
    }

    // Content as high as the view needs no bar, one pixel more does.
    function test_barFromOnePixelMore() {
        const s = make()
        s.list.model = 4
        tryVerify(() => !s.list.scrollable)
        compare(s.list.contentHeight, s.list.height)
        s.list.parent.height = 199
        tryVerify(() => s.list.scrollable)
    }
}

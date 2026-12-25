import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/** KanteHandle: size, colours by state, too small to draw, lets the mouse through; and the curve
 *  editor's points, which are handles. Run: tools/check-qml.sh. */
TestCase {
    id: tc
    name: "KanteHandle"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component { id: handleComponent; KanteHandle {} }
    Component {
        id: overArea
        MouseArea {
            property int clicks: 0
            width: 100
            height: 100
            hoverEnabled: true
            onClicked: clicks++
            KanteHandle { anchors.centerIn: parent; size: 40 }
        }
    }
    Component {
        id: curve
        KanteCurveEditor { width: 300; height: 200; points: [{ x: 10, y: 10 }, { x: 90, y: 90 }]; current: 1 }
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function square(item) {
        return findChild(item, "handleSquare")
    }

    function test_size() {
        const handle = createTemporaryObject(handleComponent, tc)
        compare([handle.width, handle.height], [KanteStyle.unit(14), KanteStyle.unit(14)])
        handle.size = 20
        compare([square(handle).width, square(handle).height], [20, 20])
    }

    function test_selectedSwapsTheColours_data() {
        return ["System", "Kante", "KanteLight"].map(k => ({ tag: k, kind: KanteStyle.Kind[k] }))
    }
    function test_selectedSwapsTheColours(data) {
        KanteStyle.kind = data.kind
        const handle = createTemporaryObject(handleComponent, tc)
        const drawn = square(handle)
        compare(drawn.color, handle.ground)
        compare(drawn.color.a, 1, "no picture shows through")
        compare(drawn.border.color, KanteStyle.strongTextColor)

        handle.selected = true
        compare(drawn.color, KanteStyle.strongTextColor)
        compare(drawn.border.color, KanteStyle.focusColor)
    }

    // Two edges of 2 px and at least as much fill between them.
    function test_tooSmallIsNotDrawn_data() {
        return [{ tag: "0", size: 0, shown: false }, { tag: "5", size: 5, shown: false }, { tag: "6", size: 6, shown: true }]
    }
    function test_tooSmallIsNotDrawn(data) {
        const handle = createTemporaryObject(handleComponent, tc, { size: data.size })
        compare(square(handle).visible, data.shown)
    }

    function test_mousePassesThrough() {
        const area = createTemporaryObject(overArea, tc)
        mouseMove(area, 50, 50)
        verify(area.containsMouse)
        mouseClick(area, 50, 50)
        compare(area.clicks, 1)
    }

    function test_theCurveEditorUsesIt() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const editor = createTemporaryObject(curve, tc)
        const handles = Parts.all(editor, c => c instanceof KanteHandle)
        compare(handles.map(h => h.selected), [false, true])
        compare(square(handles[0]).color, KanteStyle.cardColor)
        compare(handles[0].width, editor.handle)
        compare(handles[0].x + handles[0].width / 2, editor.px(10))
        compare(handles[0].y + handles[0].height / 2, editor.py(10))
    }
}

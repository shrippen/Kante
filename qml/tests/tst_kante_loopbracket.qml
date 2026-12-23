import QtQuick
import QtTest
import Kante

/** KanteLoopBracket: an edge where the loop starts and ends, across or up. Run: tools/check-qml.sh. */
TestCase {
    id: tc
    name: "KanteLoopBracket"
    width: 200
    height: 200
    when: windowShown

    Component { id: bracket; KanteLoopBracket { width: 100; height: 60 } }

    // The two edges in order, start first.
    function edges(item) {
        return Array.from(item.children).filter(function (c) { return c.index !== undefined })
    }

    function test_acrossEdgesLeftAndRight() {
        const b = createTemporaryObject(bracket, tc.Window.contentItem)
        const e = edges(b)
        compare(e.length, 2)
        compare([e[0].x, e[0].y, e[0].height].join(), "0,0,60")
        compare(e[1].x + e[1].width, 100)
    }

    function test_upEdgesBottomAndTop() {
        const b = createTemporaryObject(bracket, tc.Window.contentItem, { flow: KanteLoopBracket.Flow.Up })
        const e = edges(b)
        compare(e[0].y + e[0].height, 60)
        compare([e[1].x, e[1].y, e[1].width].join(), "0,0,100")
    }

    function test_openEdge() {
        const b = createTemporaryObject(bracket, tc.Window.contentItem, { atStart: false })
        const e = edges(b)
        verify(!e[0].visible)
        verify(e[1].visible)
    }
}

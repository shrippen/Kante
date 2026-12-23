import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/** KanteLoopBracket: an edge where the loop starts and ends, across or up. Run: tools/check-qml.sh. */
TestCase {
    id: tc
    name: "KanteLoopBracket"
    width: 200
    height: 200
    when: windowShown

    readonly property var notes: [{ time: 0.5, midi: 40, string: 3, fret: 0, beats: 1, duration: 0.5 },
                                  { time: 6.5, midi: 43, string: 2, fret: 0, beats: 1, duration: 0.5 }]
    Component { id: bassStaff; KanteBassStaff { width: 900; barsPerSystem: 2; systems: 2; notes: tc.notes; bars: [0, 2, 4, 6, 8] } }
    Component { id: tabStaff; KanteTabStaff { width: 900; barsPerSystem: 2; systems: 2; notes: tc.notes; bars: [0, 2, 4, 6, 8] } }
    Component { id: tabLane; KanteTabLane { width: 600; height: 200; notes: tc.notes } }
    Component { id: keyLane; KanteKeyLane { width: 400; height: 400; notes: tc.notes } }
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

    function brackets(view) {
        waitForRendering(view)
        return Parts.all(view, c => c instanceof KanteLoopBracket && c.visible)
    }

    // A loop over two lines is open where it runs on.
    function test_staffsLeaveTheirEdgesOpen_data() {
        return [{ tag: "bass", component: bassStaff }, { tag: "tab", component: tabStaff }]
    }
    function test_staffsLeaveTheirEdgesOpen(data) {
        const staff = createTemporaryObject(data.component, tc.Window.contentItem, { loopStart: 2, loopEnd: 6 })
        const found = brackets(staff)
        compare(found.map(b => [b.atStart, b.atEnd].join()), ["true,false", "false,true"])
        verify(found.every(b => b.flow === KanteLoopBracket.Flow.Across && b.width > 0))
    }

    // Time runs to the right in the tab lane and upwards in the key lane.
    function test_lanesFlowWithTheirTime() {
        const across = brackets(createTemporaryObject(tabLane, tc.Window.contentItem, { loopStart: 1, loopEnd: 3 }))
        compare(across.map(b => b.flow), [KanteLoopBracket.Flow.Across])
        const up = brackets(createTemporaryObject(keyLane, tc.Window.contentItem, { loopStart: 1, loopEnd: 3 }))
        compare(up.map(b => b.flow), [KanteLoopBracket.Flow.Up])
    }
}

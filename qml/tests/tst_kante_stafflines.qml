import QtQuick
import QtTest
import Kante

/** KanteStaffLines: the lines the staffs draw with it. Run: tools/check-qml.sh. */
TestCase {
    id: tc
    name: "KanteStaffLines"
    width: 900
    height: 700
    when: windowShown

    Component { id: tabComponent; KanteTabStaff { width: 900; barsPerSystem: 2; systems: 2; bars: [0, 2, 4, 6, 8, 10] } }

    function linesOf(staff) {
        const view = Array.from(staff.children).find(function (c) { return c.objectName === "staffLines" })
        view.forceLayout()
        return Array.from(view.contentItem.children).filter(function (c) { return c.lineIndex !== undefined })
            .sort(function (a, b) { return a.lineIndex - b.lineIndex })
    }

    function test_oneLinePerSystem() {
        const s = createTemporaryObject(tabComponent, tc)
        waitForRendering(s)
        const lines = linesOf(s)
        compare(lines.map(function (l) { return l.lineIndex }).join(), "0,1")
        compare(lines[0].height, s.systemHeight)
        verify(lines[0].holdsBar && !lines[1].holdsBar, "the current bar is on the top line")
    }

    function test_loopSplitOverLines() {
        const s = createTemporaryObject(tabComponent, tc, { loopStart: 2, loopEnd: 6 })
        waitForRendering(s)
        compare(linesOf(s).map(function (l) { return l.loops.length }).join(), "1,1")
    }
}

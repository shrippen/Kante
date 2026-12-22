import QtQuick
import QtTest
import Kante

/**
 * KanteTrackTimeline: picking a marker and stepping it with the keys (for Klappe: moving a
 * mark of a figure or camera in time without the mouse). Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteTimelinePick"
    width: 800
    height: 600
    when: windowShown

    SignalSpy { id: picks; signalName: "markerPicked" }
    SignalSpy { id: steps; signalName: "markerStepped" }
    SignalSpy { id: seeks; signalName: "seek" }

    Component {
        id: timelineComponent
        KanteTrackTimeline {
            width: 700
            height: 200
            duration: 20
            position: 7
            labelWidth: 100
            draggable: true
            tracks: [
                { name: "Spur 1", label: "blue", shown: true,
                  segments: [{ from: 2, to: 6, text: "Gehen" }],
                  markers: [{ at: 3, text: "A 1" }, { at: 7, text: "A 2" }] },
                { name: "Spur 2", label: "green", shown: true, segments: [],
                  markers: [{ at: 7, text: "B 1" }] }
            ]
        }
    }

    function make() {
        const t = createTemporaryObject(timelineComponent, tc.Window.contentItem)
        for (const spy of [picks, steps, seeks]) {
            spy.target = t
            spy.clear()
        }
        return t
    }

    // Signal arguments are no JS array: compared one by one.
    function args(spy, call, expected) {
        const got = spy.signalArguments[call]
        compare(got.length, expected.length)
        for (let i = 0; i < expected.length; i++) {
            compare(got[i], expected[i], "argument " + i)
        }
    }

    function lane(t, row) {
        return t.rulerHeight + (row + 0.5) * t.trackHeight
    }

    // The tracks with marker `index` of row `track` picked; -1: none.
    function pick(t, track, index) {
        const next = JSON.parse(JSON.stringify(t.tracks))
        next.forEach((tr, r) => tr.markers.forEach((m, i) => { m.selected = r === track && i === index }))
        t.tracks = next
    }

    function test_clickPicksAMarker() {
        const t = make()
        mouseClick(t, t.xAt(3), lane(t, 0))
        compare(picks.count, 1)
        args(picks, 0, [0, 0])
        compare(seeks.count, 1)
    }

    function test_clickBesideMarkersPicksNone() {
        const t = make()
        mouseClick(t, t.xAt(12), lane(t, 1))
        args(picks, 0, [-1, -1])
        mouseClick(t, t.xAt(12), 5)
        args(picks, 1, [-1, -1])
    }

    function test_pickedMarkerIsDrawnLargerInTheFocusColour() {
        const t = make()
        const plain = findChild(t, "marker0_1")
        const width = plain.width
        compare(t.pickedMarker(), null)
        pick(t, 0, 1)
        compare(t.pickedMarker(), { track: 0, index: 1 })
        const picked = findChild(t, "marker0_1")
        fuzzyCompare(picked.width, 1.5 * width, 0.01)
        compare(picked.border.color, KanteStyle.focusColor)
        verify(t.Accessible.description.indexOf("A 2") >= 0)
    }

    function test_arrowsStepThePickedMarker() {
        const t = make()
        pick(t, 1, 0)
        t.forceActiveFocus()
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Left, Qt.ShiftModifier)
        compare(steps.count, 2)
        args(steps, 0, [1, 0, 1, false])
        args(steps, 1, [1, 0, -1, true])
        compare(seeks.count, 0)
    }

    function test_arrowsSeekWithoutAMovablePick() {
        const t = make()
        t.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(seeks.signalArguments[0][0], 8)

        // A locked or hidden row, or a timeline without dragging, keeps seeking.
        pick(t, 0, 0)
        const locked = JSON.parse(JSON.stringify(t.tracks))
        locked[0].locked = true
        t.tracks = locked
        keyClick(Qt.Key_Right)
        locked[0].locked = false
        locked[0].shown = false
        t.tracks = locked
        keyClick(Qt.Key_Right)
        locked[0].shown = true
        t.tracks = locked
        t.draggable = false
        keyClick(Qt.Key_Right)
        compare(steps.count, 0)
        compare(seeks.count, 4)
    }

    function test_enterPicksUnderThePlayheadInTurn() {
        const t = make()
        t.forceActiveFocus()
        keyClick(Qt.Key_Return)
        args(picks, 0, [0, 1])
        pick(t, 0, 1)
        keyClick(Qt.Key_Enter)
        args(picks, 1, [1, 0])
        pick(t, 1, 0)
        keyClick(Qt.Key_Return)
        args(picks, 2, [0, 1])

        // No marker under the playhead: nothing.
        t.position = 12
        keyClick(Qt.Key_Return)
        compare(picks.count, 3)
    }

    function test_escapeDropsThePick() {
        const t = make()
        t.forceActiveFocus()
        keyClick(Qt.Key_Escape)
        compare(picks.count, 0)
        pick(t, 0, 0)
        keyClick(Qt.Key_Escape)
        args(picks, 0, [-1, -1])
    }
}

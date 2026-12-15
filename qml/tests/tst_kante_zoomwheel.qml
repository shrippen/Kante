import QtQuick
import QtTest
import Kante

TestCase {
    id: suite

    name: "KanteZoomWheel"
    when: windowShown
    visible: true
    width: 400
    height: 400

    Component {
        id: maker

        KanteZoomWheel {
            from: 20
            to: 80
            value: 40
            marks: [20, 40, 80, 200]
            octave: 100
            height: 300
        }
    }
    SignalSpy { id: moved; signalName: "moved" }
    SignalSpy { id: grain; signalName: "grain" }
    SignalSpy { id: detent; signalName: "detent" }
    SignalSpy { id: stopped; signalName: "stopped" }

    function make(props) {
        const wheel = createTemporaryObject(maker, suite, props ?? {})
        for (const spy of [moved, grain, detent, stopped]) {
            spy.target = wheel
            spy.clear()
        }
        return wheel
    }

    function marks(item) {
        let found = item.objectName === "kanteZoomMark" ? [item] : []
        for (const child of item.children) {
            found = found.concat(marks(child))
        }
        return found
    }

    function test_drag_follows_the_finger_in_octaves() {
        const wheel = make()
        mousePress(wheel, 30, 150)
        mouseMove(wheel, 30, 140)
        compare(wheel.value, 40, "the slack does not turn it")
        mouseMove(wheel, 30, 90)
        fuzzyCompare(wheel.value, 40 * Math.sqrt(2), 0.01)
        mouseRelease(wheel, 30, 90)
        fuzzyCompare(wheel.value, 40 * Math.sqrt(2), 0.01, "it stays where it is let go")
        verify(moved.count > 0)
        verify(grain.count > 0)
    }

    function test_flat_it_turns_sideways() {
        const wheel = make({ orientation: Qt.Horizontal, width: 300, height: 48 })
        mousePress(wheel, 150, 20)
        mouseMove(wheel, 160, 20)
        mouseMove(wheel, 210, 20)
        mouseRelease(wheel, 210, 20)
        fuzzyCompare(wheel.value, 40 / Math.sqrt(2), 0.01)
    }

    function test_it_stops_once_at_its_end() {
        const wheel = make()
        mousePress(wheel, 30, 280)
        mouseMove(wheel, 30, 270)
        mouseMove(wheel, 30, 150)
        mouseMove(wheel, 30, 100)
        mouseRelease(wheel, 30, 100)
        compare(wheel.value, 80)
        compare(stopped.count, 1)
        verify(detent.count >= 1, "80 is a mark")
    }

    function test_a_tap_goes_there_also_past_the_end() {
        const wheel = make()
        mouseClick(wheel, 30, 200)
        fuzzyCompare(wheel.value, 40 * Math.sqrt(2), 0.01)
        mouseClick(wheel, 30, 295)
        compare(wheel.value, 80)
        compare(stopped.count, 0)
    }

    function test_keys_and_mouse_wheel() {
        const wheel = make()
        wheel.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Down)
        fuzzyCompare(wheel.value, 40 * Math.pow(2, 1 / 12), 0.01)
        compare(grain.count, 1)
        keyClick(Qt.Key_PageUp)
        fuzzyCompare(wheel.value, 40, 0.001)
        keyClick(Qt.Key_PageDown)
        compare(wheel.value, 80, "a mark past the end is none")
        keyClick(Qt.Key_Home)
        compare(wheel.value, 20)
        mouseWheel(wheel, 30, 150, 0, -120)
        fuzzyCompare(wheel.value, 20 * Math.pow(2, 1 / 12), 0.01)
    }

    function test_the_mark_of_its_value_is_at_the_index() {
        const wheel = make()
        const shown = marks(wheel)
        compare(shown.length, 3, "marks past the ends are not engraved")
        compare(shown[1].mapToItem(wheel, 0, 0).y, 150)
        compare(wheel.Accessible.name, "40")
        wheel.value = 20
        compare(shown[0].mapToItem(wheel, 0, 0).y, 150)
        compare(moved.count, 0, "the app's own change is not told")
    }

    function test_without_a_range_it_stands_still() {
        const wheel = make({ from: 0, to: 0, value: 0 })
        mouseClick(wheel, 30, 200)
        compare(moved.count, 0)
        compare(wheel.position, 0)
    }
}

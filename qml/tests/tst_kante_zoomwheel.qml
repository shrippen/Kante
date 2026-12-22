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

    // Pixels before a press becomes a turn.
    readonly property real touchSlack: KanteStyle.unit(6)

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
        mouseMove(wheel, 30, 150 - touchSlack)
        compare(wheel.value, 40, "the slack does not turn it")
        mouseMove(wheel, 30, 100 - touchSlack)
        fuzzyCompare(wheel.value, 40 * Math.sqrt(2), 0.01)
        mouseRelease(wheel, 30, 100 - touchSlack)
        fuzzyCompare(wheel.value, 40 * Math.sqrt(2), 0.01, "it stays where it is let go")
        verify(moved.count > 0)
        verify(grain.count > 0)
    }

    function test_flat_it_turns_sideways() {
        const wheel = make({ orientation: Qt.Horizontal, width: 300, height: 48 })
        mousePress(wheel, 150, 20)
        mouseMove(wheel, 200 + touchSlack, 20)
        mouseRelease(wheel, 200 + touchSlack, 20)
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

    // A finger that rests and trembles must not make the phone tick on and on (review of #261).
    function test_a_trembling_finger_feels_one_tick() {
        for (const at of [{ way: 15, name: "a notch" }, { way: 100, name: "a mark" }]) {
            const wheel = make({ from: 20, to: 320, value: 40, octave: 180, marks: [20, 40 * Math.pow(2, 100 / 180), 320] })
            mousePress(wheel, 30, 250)
            mouseMove(wheel, 30, 240)
            const start = 250 - touchSlack
            for (let y = 235; y > start - at.way + 1; y -= 4) {
                mouseMove(wheel, 30, y)
            }
            grain.clear()
            detent.clear()
            for (let i = 0; i < 20; i++) {
                mouseMove(wheel, 30, start - at.way + (i % 2 === 0 ? -1 : 1))
            }
            verify(grain.count + detent.count <= 2, at.name + ": " + grain.count + " grains, " + detent.count + " detents")
            mouseRelease(wheel, 30, 200)
        }
    }

    function test_turned_by_key_or_mouse_wheel_it_says_its_end() {
        const wheel = make({ value: 80 })
        wheel.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Down)
        compare(stopped.count, 1)
        keyClick(Qt.Key_PageDown)
        compare(stopped.count, 2)
        keyClick(Qt.Key_Home)
        compare(stopped.count, 2)
        keyClick(Qt.Key_Up)
        compare(stopped.count, 3)
        stopped.clear()
        mouseWheel(wheel, 30, 150, 0, 120)
        mouseWheel(wheel, 30, 150, 0, 120)
        compare(stopped.count, 1, "once, until it left the end: a touchpad sends many")
        mouseWheel(wheel, 30, 150, 0, -120)
        mouseWheel(wheel, 30, 150, 0, 120)
        mouseWheel(wheel, 30, 150, 0, 120)
        compare(stopped.count, 2)
    }

    function test_a_value_outside_is_read_as_its_end() {
        const wheel = make({ from: 50, to: 135, value: 35 })
        compare(wheel.Accessible.name, "50")
        wheel.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Home)
        compare(wheel.value, 50)
        compare(moved.count, 1)
        wheel.value = 35
        keyClick(Qt.Key_PageUp)
        compare(wheel.value, 50)
        compare(stopped.count, 0)
    }

    function test_a_quick_swipe_keeps_its_start() {
        const wheel = make()
        mousePress(wheel, 30, 150)
        mouseMove(wheel, 30, 90)
        mouseRelease(wheel, 30, 90)
        fuzzyCompare(wheel.value, 40 * Math.pow(2, (60 - touchSlack) / 100), 0.01)
    }

    function test_without_a_range_it_stands_still() {
        // Before the app has its lens, and with a lens of one focal length.
        for (const range of [{ from: 0, to: 0, value: 40 }, { from: 50, to: 50, value: 35 }]) {
            const wheel = make(range)
            mouseClick(wheel, 30, 200)
            mousePress(wheel, 30, 200)
            mouseMove(wheel, 30, 100)
            mouseRelease(wheel, 30, 100)
            mouseWheel(wheel, 30, 150, 0, -120)
            compare(wheel.value, range.value)
            compare(moved.count + stopped.count, 0)
            compare(wheel.position, 0)
        }
    }

    function test_scrolled_in_small_steps_it_says_its_end() {
        const wheel = make({ value: 80 })
        for (let i = 0; i < 40; i++) {
            mouseWheel(wheel, 30, 150, 0, -15)
        }
        compare(stopped.count, 1)
        mouseWheel(wheel, 30, 150, 0, 120)
        fuzzyCompare(wheel.value, 80 * Math.pow(2, -1 / 12), 0.01, "back at once")
        // Steps that add up to a hair before the end.
        stopped.clear()
        wheel.value = 40
        for (let i = 0; i < 600; i++) {
            mouseWheel(wheel, 30, 150, 0, -30)
        }
        compare([wheel.value, stopped.count], [80, 1])
        wheel.value = 80
        mouseWheel(wheel, 30, 150, 0, -120)
        wheel.value = 40
        mouseWheel(wheel, 30, 150, 0, -120)
        fuzzyCompare(wheel.value, 40 * Math.pow(2, 1 / 12), 0.01, "no jump after the app turned it")
    }

    // The app set it back meanwhile: the mark ticks again.
    function test_a_mark_left_by_the_app_ticks_again() {
        const wheel = make({ value: 30 })
        wheel.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_PageDown)
        wheel.value = 30
        keyClick(Qt.Key_PageDown)
        compare(detent.count, 2)
    }
}

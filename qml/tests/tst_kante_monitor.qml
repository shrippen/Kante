import QtQuick
import QtTest
import Kante

/** The controls of a camera monitor: detent wheel, shutter, gear on an overlay button. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteMonitor"
    width: 400
    height: 400
    visible: true
    when: windowShown

    readonly property int step: 40

    Component { id: uprightComponent; KanteDetentWheel { width: 80; height: 200; stepSize: tc.step; names: ["IMG", "FLSCLR", "WVFRM", "VCTSCP", "B/W"] } }
    Component { id: flatComponent; KanteDetentWheel { width: 200; height: 48; stepSize: tc.step; orientation: Qt.Horizontal; names: ["18", "25", "35"] } }
    Component { id: shutterComponent; KanteShutterButton { text: "Festhalten" } }
    Component { id: thirdComponent; KanteDetentWheel { width: 80; height: 200; names: ["A", "B", "C", "D"]; currentIndex: 3 } }
    Component {
        id: appComponent

        Item {
            id: app

            property var names: ["A", "B", "C", "D"]
            property int index: 3
            readonly property alias wheel: bound

            width: 80
            height: 200

            KanteDetentWheel { id: bound; anchors.fill: parent; names: app.names; currentIndex: app.index }
        }
    }
    Component { id: gearComponent; Component { KanteGear { objectName: "gear" } } }
    Component { id: buttonComponent; KanteOverlayButton { text: "Einstellungen" } }
    Component { id: spyComponent; SignalSpy {} }

    function initTestCase() { KanteStyle.kind = KanteStyle.Kind.Kante }
    function cleanupTestCase() { KanteStyle.kind = KanteStyle.Kind.System }

    function spy(target, signalName) { return createTemporaryObject(spyComponent, tc, { target: target, signalName: signalName }) }

    function child(root, name) {
        for (const c of root.children) {
            const found = c.objectName === name ? c : child(c, name)
            if (found) {
                return found
            }
        }
        return null
    }

    function all(root, name) {
        const found = []
        for (const c of root.children) {
            if (c.objectName === name) {
                found.push(c)
            }
            found.push(...all(c, name))
        }
        return found
    }

    function test_a_drag_clicks_into_each_option() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const ticks = spy(wheel, "detent")
        mousePress(wheel, 40, 150)
        mouseMove(wheel, 40, 150 - tc.step)
        compare(wheel.currentIndex, 1)
        mouseMove(wheel, 40, 150 - 2 * tc.step)
        compare(wheel.currentIndex, 2)
        compare(ticks.count, 2)
        mouseRelease(wheel, 40, 150 - 2 * tc.step)
        tryCompare(wheel, "position", 2)
        compare(wheel.currentIndex, 2, "letting go chooses nothing else")
    }

    function test_it_clings_to_an_option() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        mousePress(wheel, 40, 150)
        mouseMove(wheel, 40, 150 - tc.step * 0.3)
        verify(wheel.position > 0 && wheel.position < 0.2, "behind the finger: " + wheel.position)
        mouseRelease(wheel, 40, 150 - tc.step * 0.3)
        tryCompare(wheel, "position", 0)
        wheel.grip = 0
        fuzzyCompare(wheel.clung(1.3), 1.3, 0.001, "without grip it follows the finger")
    }

    function test_a_tap_takes_the_option_under_it() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const chosen = spy(wheel, "activated")
        mouseClick(wheel, 40, 100 + 2 * tc.step)
        compare(wheel.currentIndex, 2)
        compare(chosen.count, 1)
        tryCompare(wheel, "position", 2)
        mouseClick(wheel, 40, 100)
        compare(chosen.count, 1, "the chosen one again is no choice")
    }

    function test_it_stops_at_its_ends() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const stops = spy(wheel, "stopped")
        mousePress(wheel, 40, 60)
        mouseMove(wheel, 40, 60 + tc.step)
        mouseMove(wheel, 40, 60 + 2 * tc.step)
        compare(stops.count, 1, "once for one push")
        verify(wheel.position >= -0.18 && wheel.position < 0, "it gives a little")
        mouseRelease(wheel, 40, 60 + 2 * tc.step)
        tryCompare(wheel, "position", 0)
        compare(wheel.currentIndex, 0)
    }

    function test_it_stands_at_its_option_from_the_start() {
        const wheel = createTemporaryObject(thirdComponent, tc)
        for (let i = 0; i < 10; ++i) {
            compare(wheel.position, 3)
            wait(15)
        }
    }

    function test_a_trembling_finger_ticks_once() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const ticks = spy(wheel, "detent")
        const stops = spy(wheel, "stopped")
        mousePress(wheel, 40, 150)
        for (let i = 0; i < 5; ++i) {
            mouseMove(wheel, 40, 150 - tc.step * 0.65)
            mouseMove(wheel, 40, 150 - tc.step * 0.45)
        }
        compare(ticks.count, 1, "between two options")
        for (let i = 0; i < 5; ++i) {
            mouseMove(wheel, 40, 150 + tc.step * 0.4)
            mouseMove(wheel, 40, 150 + tc.step * 0.3)
        }
        compare(stops.count, 1, "at the end")
        mouseRelease(wheel, 40, 150)
    }

    // Between two options the hand feels the wheel run: a fine grain after each quarter of the
    // way, none where it clicks, trembles on the spot or stands at its end.
    function test_it_runs_with_a_grain_between_options() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const grains = spy(wheel, "grain")
        const ticks = spy(wheel, "detent")
        mousePress(wheel, 40, 150)
        // Slowly, pixel by pixel: two grains, then the click, and nothing right after it.
        for (let way = 1; way <= tc.step; ++way) {
            mouseMove(wheel, 40, 150 - way)
            compare(ticks.count, way > tc.step * 0.6 ? 1 : 0, "at " + way)
        }
        compare(grains.count, 2)
        for (let way = tc.step; way >= 0; --way) {
            mouseMove(wheel, 40, 150 - way)
        }
        compare(ticks.count, 2)
        compare(grains.count, 4, "the same on the way back")

        mouseMove(wheel, 40, 150 - tc.step * 0.3)
        const before = grains.count
        for (let i = 0; i < 5; ++i) {
            mouseMove(wheel, 40, 150 - tc.step * 0.45)
            mouseMove(wheel, 40, 150 - tc.step * 0.3)
        }
        compare(grains.count, before, "it does not flutter")
        mouseRelease(wheel, 40, 150 - tc.step * 0.3)
        wheel.turnTo(1)

        const still = grains.count
        wheel.turnTo(0)
        compare(grains.count, still, "a tap only clicks")
        tryCompare(wheel, "position", 0)
        mousePress(wheel, 40, 100)
        for (const way of [0.2, 0.5, 0.8, 1.2]) {
            mouseMove(wheel, 40, 100 + tc.step * way)
        }
        compare(grains.count, still, "nothing runs past the end")
        mouseRelease(wheel, 40, 100)
    }

    function test_caught_while_falling_it_does_not_jump() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        wheel.turnTo(4)
        tryVerify(() => wheel.position > 1 && wheel.position < 3.9, 1000, "on its way")
        mousePress(wheel, 40, 100)
        const at = wheel.position
        mouseMove(wheel, 40, 100 - tc.step * 0.2)
        verify(Math.abs(wheel.position - at) < 0.5, at + " to " + wheel.position)
        mouseRelease(wheel, 40, 100 - tc.step * 0.2)
    }

    function test_a_shorter_list_keeps_an_option_at_the_mark() {
        const app = createTemporaryObject(appComponent, tc)
        const wheel = app.wheel
        app.names = ["A", "B"]
        tryCompare(wheel, "position", 1)
        compare(wheel.Accessible.name, "B")
        // The app still leads: its binding was not written over.
        app.index = 0
        tryCompare(wheel, "position", 0)
        app.names = ["A", "B", "C", "D"]
        app.index = 3
        tryCompare(wheel, "position", 3)
    }

    // A phone names its lenses only once its camera is open.
    function test_a_late_list_finds_it_in_place() {
        const wheel = createTemporaryObject(thirdComponent, tc)
        for (const names of [[], ["A", "B", "C", "D"]]) {
            wheel.names = names
            for (let i = 0; i < 5; ++i) {
                compare(wheel.position, 3)
                wait(15)
            }
        }
    }

    // On the phone the focus ring stayed after every touch; it is for the keys.
    function test_the_ring_is_for_the_keys() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const ground = child(wheel, "kanteWheelGround")
        mouseClick(wheel, 40, 100)
        verify(wheel.activeFocus)
        verify(!Qt.colorEqual(ground.strokeColor, KanteStyle.focusColor))
        keyClick(Qt.Key_Down)
        verify(Qt.colorEqual(ground.strokeColor, KanteStyle.focusColor))
        mouseClick(wheel, 40, 100)
        verify(!Qt.colorEqual(ground.strokeColor, KanteStyle.focusColor))

        // Another key, and the focus gone and back (another app, a popup): still none.
        keyClick(Qt.Key_VolumeUp)
        verify(!Qt.colorEqual(ground.strokeColor, KanteStyle.focusColor), "a key that does not turn it")
        for (const reason of [Qt.ActiveWindowFocusReason, Qt.PopupFocusReason, Qt.OtherFocusReason]) {
            wheel.focus = false
            wheel.forceActiveFocus(reason)
            verify(wheel.activeFocus)
            verify(!Qt.colorEqual(ground.strokeColor, KanteStyle.focusColor), "reason " + reason)
        }
        wheel.focus = false
        wheel.forceActiveFocus(Qt.TabFocusReason)
        verify(Qt.colorEqual(ground.strokeColor, KanteStyle.focusColor), "reached by Tab")
    }

    // An app looks its option up in the list (indexOf): -1 while that is empty.
    function test_an_option_looked_up_late_is_in_place() {
        const wheel = createTemporaryObject(thirdComponent, tc, { names: [], currentIndex: -1 })
        wheel.currentIndex = Qt.binding(() => wheel.names.indexOf("C"))
        wheel.names = ["A", "B", "C", "D"]
        for (let i = 0; i < 5; ++i) {
            compare(wheel.position, 2)
            wait(15)
        }
    }

    function test_let_go_it_falls_into_the_nearest() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        mousePress(wheel, 40, 150)
        mouseMove(wheel, 40, 150 - tc.step * 0.55)
        compare(wheel.currentIndex, 0, "not yet chosen")
        mouseRelease(wheel, 40, 150 - tc.step * 0.55)
        compare(wheel.currentIndex, 1)
        tryCompare(wheel, "position", 1)
    }

    function test_a_quick_mouse_wheel_loses_no_step() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        mouseWheel(wheel, 40, 100, 0, -360)
        compare(wheel.currentIndex, 3)
    }

    // The chosen option is read in every kind, also where the picture beneath is white.
    function test_the_chosen_option_is_readable() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        for (const kind of [KanteStyle.Kind.Kante, KanteStyle.Kind.KanteLight, KanteStyle.Kind.System]) {
            KanteStyle.kind = kind
            const ground = Qt.tint("#ffffff", child(wheel, "kanteWheelGround").fillColor)
            const option = all(wheel, "kanteWheelOption").find(o => o.chosen)
            const ratio = KanteStyle.contrastOf(option.ink, ground)
            compare(option.opacity, 1)
            verify(ratio >= 4.5, "kind " + kind + ": " + ratio)
            // The mark on the bars beside the picture.
            verify(KanteStyle.contrastOf(child(wheel, "kanteWheelMark").color, KanteStyle.stageColor) >= 4.5, "mark, kind " + kind)
        }
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function test_keys_and_mouse_wheel() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        wheel.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(wheel.currentIndex, 1)
        keyClick(Qt.Key_End)
        compare(wheel.currentIndex, 4)
        keyClick(Qt.Key_Home)
        compare(wheel.currentIndex, 0)
        mouseWheel(wheel, 40, 100, 0, -120)
        compare(wheel.currentIndex, 1)
    }

    function test_the_app_sets_it_quietly() {
        const wheel = createTemporaryObject(uprightComponent, tc)
        const ticks = spy(wheel, "detent")
        wheel.currentIndex = 3
        tryCompare(wheel, "position", 3)
        compare(ticks.count, 0)
    }

    function test_flat_it_runs_left_to_right() {
        const wheel = createTemporaryObject(flatComponent, tc)
        mouseClick(wheel, 100 + tc.step, 24)
        compare(wheel.currentIndex, 1)
    }

    function test_shutter() {
        const shutter = createTemporaryObject(shutterComponent, tc)
        const clicks = spy(shutter, "clicked")
        verify(shutter.width >= 64)
        compare(shutter.Accessible.name, "Festhalten")
        const disc = child(shutter, "kanteShutterDisc")
        mousePress(shutter)
        tryVerify(() => disc.scale < 0.9)
        mouseRelease(shutter)
        compare(clicks.count, 1)
        tryCompare(disc, "scale", 1)
        shutter.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(clicks, "count", 2)
    }

    function test_a_sign_takes_the_words_place() {
        const button = createTemporaryObject(buttonComponent, tc)
        const wide = button.implicitWidth
        button.sign = gearComponent.createObject(tc)
        compare(button.implicitWidth, button.minHeight)
        verify(wide > button.implicitWidth)
        compare(button.Accessible.name, "Einstellungen")
        const gear = child(button, "gear")
        verify(gear !== null, "the gear is drawn")
        compare(gear.color, button.ink)
        button.checked = true
        compare(gear.color, button.ink, "in the button's ink")
    }
}

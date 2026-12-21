import QtQuick
import QtTest
import Kante

/** The round talk button: states, words, press and release, keys. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteTalkRound"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component { id: maker; KanteTalkRound { } }
    SignalSpy { id: started; signalName: "talkStarted" }
    SignalSpy { id: ended; signalName: "talkEnded" }
    SignalSpy { id: interrupted; signalName: "interruptRequested" }
    SignalSpy { id: asked; signalName: "errorActionRequested" }

    function make() {
        const t = createTemporaryObject(maker, tc, { x: 10, y: 10 })
        for (const s of [started, ended, interrupted, asked]) {
            s.target = t
            s.clear()
        }
        return t
    }

    function test_the_disc_is_round_and_large() {
        const t = make()
        verify(t.height > t.diameter)
        verify(t.diameter >= KanteStyle.unit(84))
    }

    function test_every_state_has_its_own_words() {
        const t = make()
        t.readyText = "Hold to speak"
        t.titles = ["A", "B", "C", "D", "E"]
        t.hints = ["", "b", "", "d", "e"]
        const seen = []
        for (let s = 0; s < 5; s++) {
            t.talkState = s
            verify(t.line.length > 0, "state " + s)
            verify(seen.indexOf(t.line) < 0, "same words twice: " + t.line)
            seen.push(t.line)
        }
        t.talkState = KanteTalkButton.State.Ready
        compare(t.line, "Hold to speak")
        t.talkState = KanteTalkButton.State.Listening
        compare(t.line, "B · b")
    }

    function test_press_and_release_hold_a_turn() {
        const t = make()
        mousePress(t, t.width / 2, t.diameter / 2)
        compare(started.count, 1)
        t.talkState = KanteTalkButton.State.Listening
        mouseRelease(t, t.width / 2, t.diameter / 2)
        compare(ended.count, 1)
    }

    function test_space_holds_a_turn_when_focused() {
        const t = make()
        t.forceActiveFocus()
        keyPress(Qt.Key_Space)
        compare(started.count, 1)
        t.talkState = KanteTalkButton.State.Listening
        keyRelease(Qt.Key_Space)
        compare(ended.count, 1)
    }

    function test_speaking_interrupts_and_error_asks_for_the_remedy() {
        const t = make()
        t.talkState = KanteTalkButton.State.Speaking
        t.press()
        compare(interrupted.count, 1)
        t.talkState = KanteTalkButton.State.Error
        t.press()
        compare(asked.count, 1)
    }

    function test_thinking_does_nothing() {
        const t = make()
        t.talkState = KanteTalkButton.State.Thinking
        t.press()
        compare(started.count + interrupted.count + asked.count, 0)
    }

    // The one accessible element is the button itself, shown and named by the visible line.
    function test_the_button_is_the_accessible_element() {
        const t = make()
        verify(t.visible)
        verify(!t.Accessible.ignored)
        compare(t.Accessible.role, Accessible.Button)
        compare(t.Accessible.name, t.line)
        t.readyText = "Hold to speak"
        compare(t.Accessible.name, "Hold to speak")
        t.talkState = KanteTalkButton.State.Speaking
        compare(t.Accessible.name, t.line)
        verify(t.activeFocusOnTab)
    }

    function test_a_screen_reader_press_toggles() {
        const t = make()
        t.Accessible.pressAction()
        compare(started.count, 1)
    }

    function test_the_words_follow_the_mode_and_hint() {
        const t = make()
        compare(t.line, t.hints[0])
        t.mode = KanteTalkButton.Mode.Toggle
        compare(t.line, "Leertaste")
        t.hint = "1,2 s"
        compare(t.line, "1,2 s")
    }

    function test_room_for_the_level_ring() {
        const t = make()
        t.talkState = KanteTalkButton.State.Listening
        t.level = 1
        t.width = t.implicitWidth
        t.height = t.implicitHeight
        const ring = t.children.find(c => c.scale !== undefined && c.radius !== undefined && c.visible && c.border && c.border.width > 0 && c.opacity === 0.6)
        verify(ring !== undefined)
        const box = { x: ring.x, y: ring.y }
        const grown = ring.width * (ring.scale - 1) / 2
        verify(box.x - grown >= 0, "ring leaves the left edge")
        verify(box.x + ring.width + grown <= t.width, "ring leaves the right edge")
        verify(box.y - grown >= 0, "ring leaves the top")
        const text = t.children.find(c => c.text !== undefined && c.text === t.line)
        verify(box.y + ring.height + grown <= text.y, "ring overlaps the words")
    }
}

import QtQuick
import QtQuick.Window
import QtTest
import Kante

/** KanteRunningText: a line too long for its place runs to and fro. Run: tools/check-qml.sh. */
Item {
    id: root
    width: 400
    height: 300

    readonly property string long_: "The quite long name of a song that will never fit this narrow place"
    // Hebrew, written right to left.
    readonly property string hebrew: "שיר ארוך מאוד על הים ועל הרוח ועל הדרך הביתה בלילה"
    property int frames: 0

    Connections {
        target: root.Window.window
        function onFrameSwapped() { root.frames++ }
    }

    Component {
        id: maker
        KanteRunningText {
            width: 200
            pauseMs: 300
            // Milliseconds a pixel.
            pace: 2
        }
    }

    TestCase {
        name: "KanteRunningText"
        when: windowShown

        function open(text, props) {
            const item = createTemporaryObject(maker, root, Object.assign({ text: text }, props))
            verify(item, maker.errorString())
            waitForRendering(item)
            return item
        }
        function cleanup() {
            KanteStyle.motion = true
            // Off every item of the next test.
            mouseMove(root, root.width - 1, root.height - 1)
        }
        // The frames drawn in `ms`, once what is under way has settled.
        function drawn(ms) {
            wait(100)
            const before = root.frames
            wait(ms)
            return root.frames - before
        }

        function test_defaultsAreKantes() {
            const t = createTemporaryQmlObject("import Kante; KanteRunningText {}", root)
            compare(t.pauseMs, KanteStyle.runPause)
            compare(t.pace, KanteStyle.runPace)
        }

        function test_aNameThatFitsStands() {
            const t = open("Short")
            verify(!t.cut)
            verify(!t.running)
            compare(drawn(800), 0)
            compare(t.offset, 0)
        }

        function test_aLongNameRunsToItsEndAndBack() {
            const t = open(root.long_)
            verify(t.cut)
            compare(t.offset, 0)
            tryVerify(() => t.offset > 0, 2000, "never moved")
            tryVerify(() => t.offset === t.overflow, 4000, "never at its end")
            tryVerify(() => t.offset === 0, 4000, "never back")
        }

        function test_atAnEndItDrawsNothing() {
            const t = open(root.long_, { pauseMs: 3000 })
            compare(drawn(600), 0)
            compare(t.offset, 0)
        }

        function test_aScreenReaderHasTheWholeName() {
            const t = open(root.long_)
            compare(t.Accessible.name, root.long_)
        }

        function test_anotherNameStartsFromTheFront() {
            const t = open(root.long_)
            tryVerify(() => t.offset > 0)
            t.text = root.long_ + " again"
            compare(t.offset, 0)
        }

        function test_withoutMotionItIsCutAndToldOnHover() {
            KanteStyle.motion = false
            const t = open(root.long_)
            verify(!t.running)
            verify(t.elided)
            verify(!t.hint)
            compare(drawn(600), 0)
            mouseMove(t, t.width / 2, t.height / 2)
            tryCompare(t, "hint", true)
        }

        function test_underThePointerItStands() {
            const t = open(root.long_)
            tryVerify(() => t.offset > 0)
            mouseMove(t, t.width / 2, t.height / 2)
            wait(100)
            const at = t.offset
            wait(500)
            compare(t.offset, at)
            mouseMove(root, root.width - 1, root.height - 1)
            tryVerify(() => t.offset !== at, 2000, "stayed stopped")
        }

        // The next song comes while the pointer rests on the title.
        function test_underThePointerAChangeWaitsAtTheStart_data() {
            return [{ tag: "text, under way", under: true, name: "text", to: root.long_ + " again" },
                    { tag: "width, under way", under: true, name: "width", to: 180 },
                    { tag: "text, waiting", under: false, name: "text", to: root.long_ + " again" }]
        }
        function test_underThePointerAChangeWaitsAtTheStart(data) {
            const t = open(root.long_)
            if (data.under) {
                tryVerify(() => t.offset > 0)
            }
            mouseMove(t, t.width / 2, t.height / 2)
            wait(100)
            t[data.name] = data.to
            for (let i = 0; i < 20; i++) {
                compare(t.offset, 0)
                wait(40)
            }
            mouseMove(root, root.width - 1, root.height - 1)
            tryVerify(() => t.offset > 0, 2000, "never ran")
        }

        // A layout with a greedy neighbour leaves it no width: nothing may lie over that one.
        function test_atNoWidthNothingIsDrawn() {
            const t = open(root.long_, { width: 0, color: "#ff0000" })
            const picture = grabImage(root)
            let red = 0
            for (let x = 0; x < picture.width; x++) {
                for (let y = 0; y < Math.ceil(t.implicitHeight); y++) {
                    if (picture.red(x, y) > 150 && picture.green(x, y) < 80) {
                        red++
                    }
                }
            }
            compare(red, 0)
        }

        function test_outOfSightItStands_data() {
            return [{ tag: "scrolled away", name: "inSight" }, { tag: "another's turn", name: "allowed" },
                    { tag: "hidden", name: "visible" }]
        }
        function test_outOfSightItStands(data) {
            const t = open(root.long_)
            tryVerify(() => t.offset > 0)
            t[data.name] = false
            verify(!t.running)
            compare(t.offset, 0)
        }

        // Started anew while it runs (another width), then told to stop as it comes back.
        // An endless loop went on after that in klang's player page (`tst_head.qml` there holds
        // the proof); this small scene never showed it.
        function test_stoppedAtItsRestItStays() {
            const t = open(root.long_)
            tryVerify(() => t.offset > 0)
            t.width = 150
            t.rested.connect(() => t.allowed = false)
            tryVerify(() => !t.allowed, 8000, "never back")
            for (let i = 0; i < 40; i++) {
                wait(40)
                compare(t.offset, 0)
            }
        }

        // Written right to left, its beginning is at the right: that is shown first.
        function test_aRightToLeftNameStartsAtItsBeginning() {
            const t = open(root.hebrew + " " + root.hebrew, { pauseMs: 1000 })
            const label = findChild(t, "runningLabel")
            verify(t.cut)
            compare(t.offset, 0)
            fuzzyCompare(label.x + label.width, t.width, 1)
            tryVerify(() => t.offset === t.overflow, 6000, "never at its end")
            fuzzyCompare(label.x, 0, 1)
        }

        function test_aLineBreakStaysOneLine() {
            const one = open("One Two")
            const two = open("One\nTwo")
            compare(findChild(two, "runningLabel").lineCount, 1)
            compare(two.implicitHeight, one.implicitHeight)
        }
    }
}

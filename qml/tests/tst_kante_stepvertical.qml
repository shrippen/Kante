import QtQuick
import QtQuick.Layouts
import QtTest
import Kante

/** KanteSteps.orientation: the steps one below the other. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteStepVertical"
    width: 600
    height: 800
    visible: true
    when: windowShown

    readonly property real column: 260
    readonly property var goals: ["Gruß", "Nach der Donaudampfschifffahrtsgesellschaftskapitänsmütze fragen und dich freundlich verabschieden", "Zahlen", "Dank"]

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    Component {
        id: vertical
        KanteSteps { width: tc.column; orientation: Qt.Vertical; model: tc.goals; current: 2 }
    }
    Component { id: spyComponent; SignalSpy { } }

    function make(props) {
        const s = createTemporaryObject(vertical, tc, props || {})
        waitForRendering(s)
        return s
    }
    function step(s, i) { return findChild(s, "step" + i) }
    function parts(s, i) {
        const it = step(s, i)
        const kids = [].slice.call(it.children)
        return {
            item: it,
            label: kids.find(c => c.wrapMode !== undefined),
            sign: findChild(it, "stepSign"),
            bar: findChild(it, "stepBar")
        }
    }

    // Horizontal is the default and keeps its geometry.
    function test_horizontalUnchanged() {
        const s = createTemporaryObject(vertical, tc, { orientation: Qt.Horizontal, width: 600, model: ["A", "B", "C"], current: 1 })
        waitForRendering(s)
        compare(createTemporaryQmlObject("import Kante; KanteSteps {}", tc).orientation, Qt.Horizontal)
        const p = parts(s, 1)
        compare(p.item.y, 0)
        compare(p.item.x, step(s, 0).width + 2)
        compare(p.item.width, KanteStyle.unit(110))
        compare(p.item.height, Math.max(KanteStyle.unit(60), p.label.y + p.label.implicitHeight + KanteStyle.unit(8)))
        compare(p.sign.x, KanteStyle.unit(10))
        compare(p.sign.y, KanteStyle.unit(12))
        compare(p.label.x, KanteStyle.unit(10))
        compare(p.label.y, p.sign.y + p.sign.height + KanteStyle.unit(2))
        compare(p.label.wrapMode, Text.NoWrap)
        compare(p.bar.width, p.item.width)
    }

    function test_stacked() {
        const s = make()
        let y = 0
        for (let i = 0; i < 4; i++) {
            compare(step(s, i).x, 0)
            compare(step(s, i).y, y)
            compare(step(s, i).width, column)
            y += step(s, i).height + s.spacing
        }
        compare(s.implicitHeight, y - s.spacing)
        compare(s.height, s.implicitHeight)
    }

    // The bar stands at the left edge, sign and label beside each other.
    function test_positions() {
        const s = make()
        const thick = [4, 4, 6, 2]
        for (let i = 0; i < 4; i++) {
            const p = parts(s, i)
            compare(p.bar.x, 0)
            compare(p.bar.width, KanteStyle.unit(thick[i]))
            compare(p.bar.height, p.item.height)
            verify(p.sign.x >= KanteStyle.unit(6))
            verify(p.label.x >= p.sign.x + p.sign.width)
            verify(p.label.x + p.label.width <= p.item.width)
        }
        const one = parts(s, 0)
        fuzzyCompare(one.label.y + one.label.height / 2, one.sign.y + one.sign.height / 2, 1)
    }

    function test_wrapAndHeight() {
        const s = make()
        const long = parts(s, 1)
        const short = parts(s, 0)
        verify(long.label.lineCount > 2, "lines: " + long.label.lineCount)
        verify(!long.label.truncated)
        verify(long.label.contentWidth <= long.label.width + 0.5, long.label.contentWidth + " > " + long.label.width)
        verify(long.label.y + long.label.height <= long.item.height)
        compare(short.label.lineCount, 1)
        verify(short.item.height < KanteStyle.unit(44), short.item.height)
        verify(short.item.height >= KanteStyle.unit(30), short.item.height)
        // Wider: fewer lines, lower.
        const before = s.implicitHeight
        s.width = 600
        tryVerify(() => s.implicitHeight < before)
    }

    // One line: the widest label with its sign and padding.
    function test_implicitSize() {
        const s = createTemporaryObject(vertical, tc, { width: undefined })
        waitForRendering(s)
        let widest = 0
        for (let i = 0; i < 4; i++) {
            const p = parts(s, i)
            widest = Math.max(widest, p.label.x + p.label.implicitWidth)
            compare(p.label.lineCount, 1)
        }
        verify(s.implicitWidth > widest)
        verify(s.implicitWidth <= widest + KanteStyle.unit(16))
        compare(s.width, s.implicitWidth)
    }

    function test_neverCompact() {
        const s = make({ width: 80 })
        verify(!s.compact)
        for (let i = 0; i < 4; i++) {
            verify(parts(s, i).label.visible)
        }
    }

    Component {
        id: inLayout
        ColumnLayout {
            width: 240
            property alias steps: inner
            KanteSteps { id: inner; Layout.fillWidth: true; orientation: Qt.Vertical; model: tc.goals }
            Item { Layout.preferredHeight: 10 }
        }
    }
    Component {
        id: inColumn
        Column {
            property alias steps: inner
            KanteSteps { id: inner; orientation: Qt.Vertical; model: tc.goals }
        }
    }

    // No binding loop (a warning fails the test) in a layout, a column or with no width.
    function test_noBindingLoop() {
        failOnWarning(/.*/)
        const l = createTemporaryObject(inLayout, tc)
        waitForRendering(l)
        tryCompare(l.steps, "width", 240)
        tryVerify(() => parts(l.steps, 1).label.lineCount > 2)
        const c = createTemporaryObject(inColumn, tc)
        waitForRendering(c)
        compare(c.steps.width, c.steps.implicitWidth)
        const z = make({ width: 0 })
        compare(parts(z, 1).label.lineCount, 1)
    }

    // A layout may turn the steps while they show.
    function test_turnedAtRunTime() {
        failOnWarning(/.*/)
        const s = make({ width: 230 })
        const tall = s.implicitHeight
        s.orientation = Qt.Horizontal
        waitForRendering(s)
        compare(step(s, 1).y, 0)
        verify(s.implicitHeight < tall)
        s.orientation = Qt.Vertical
        tryCompare(s, "implicitHeight", tall)
    }

    function test_statesAndOutline() {
        const s = make({ current: 2, skipped: [1], errors: [3], reached: [] })
        const names = ["erledigt", "übersprungen", "aktuell", "Fehler"]
        for (let i = 0; i < 4; i++) {
            verify(step(s, i).Accessible.name.endsWith(names[i]), step(s, i).Accessible.name)
            const frame = [].slice.call(step(s, i).children).find(c => c.radius !== undefined && c.border.width === 2)
            compare(frame.visible, i === 2)
        }
        compare(parts(s, 0).sign.color, KanteStyle.positiveTextColor)
        compare(parts(s, 2).sign.color, KanteStyle.primaryColor)
        compare(parts(s, 3).bar.color, KanteStyle.negativeTextColor)
    }

    function test_celebrate() {
        const s = make({ cheerTime: 200 })
        const spy = createTemporaryObject(spyComponent, tc, { target: s, signalName: "celebrated" })
        const before = s.implicitHeight
        s.celebrate(1, "Sugoi!", "Tanaka")
        compare(spy.count, 1)
        compare(s.implicitHeight, before)
        const card = findChild(s, "cheerCard")
        tryVerify(() => card.visible, 1000)
        verify(card.y >= s.height, "under the steps: " + card.y)
        tryCompare(s, "cheer", "", 2000)
    }

    // Qt sends the press action to a disabled item too.
    function test_aDisabledStepIsNotPressed() {
        const s = make({ clickable: true, enabled: false })
        let presses = 0
        s.activated.connect(() => presses++)
        const first = step(s, 0)
        first.Accessible.pressAction()
        compare(presses, 0)
        s.enabled = true
        first.Accessible.pressAction()
        compare(presses, 1)
    }

    function test_clickableByKeyAndMouse() {
        const s = make({ clickable: true })
        const spy = createTemporaryObject(spyComponent, tc, { target: s, signalName: "activated" })
        for (let i = 0; i < 4; i++) {
            verify(step(s, i).height >= KanteStyle.unit(44))
        }
        const p = parts(s, 0)
        fuzzyCompare(p.sign.y + p.sign.height / 2, p.item.height / 2, 1)
        mouseClick(step(s, 3))
        compare(spy.signalArguments[0][0], 3)
        step(s, 1).forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(spy.signalArguments[1][0], 1)
        keyClick(Qt.Key_Space)
        compare(spy.count, 3)
    }
}

import QtQuick
import QtQuick.Window
import QtTest
import Kante

/**
 * What marks a control stands out at 3:1 (WCAG 1.4.11) in every theme: an unpicked level, an open
 * dot, the rest of a progress bar, the keyboard focus.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteControlContrast"
    width: 800
    height: 600
    when: windowShown

    readonly property real needed: 3
    property int kindBefore: KanteStyle.Kind.System
    function init() {
        kindBefore = KanteStyle.kind
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
        KanteStyle.preferDark = false
    }
    function stage() {
        return tc.Window.contentItem
    }

    Component {
        id: dotsComponent
        KanteLevelDots { value: 1 }
    }
    Component {
        id: pickerComponent
        KanteLevelPicker { width: 400; value: 1 }
    }
    Component {
        id: barComponent
        KanteProgressBar { width: 200; value: 0.3 }
    }

    function check(color, what) {
        const page = KanteStyle.backgroundColor
        for (const ground of [page, Qt.tint(page, KanteStyle.cardColor)]) {
            const ratio = KanteStyle.contrastOf(Qt.tint(ground, color), ground)
            verify(ratio >= needed, what + ": " + ratio.toFixed(2) + ":1 on " + ground)
        }
    }
    function framed(item) {
        let all = []
        for (const child of item.children) {
            if (!child.visible) {
                continue
            }
            if (child.border !== undefined && child.border.width > 0) {
                all.push(child)
            }
            all = all.concat(framed(child))
        }
        return all
    }

    function test_marks_data() {
        return [
            { tag: "Kante", kind: KanteStyle.Kind.Kante, dark: true },
            { tag: "Leinen", kind: KanteStyle.Kind.Kante, dark: false },
            { tag: "Kante Light", kind: KanteStyle.Kind.KanteLight, dark: false },
            { tag: "System", kind: KanteStyle.Kind.System, dark: false }
        ]
    }
    function test_marks(data) {
        KanteStyle.kind = data.kind
        KanteStyle.preferDark = data.dark
        const picker = createTemporaryObject(pickerComponent, stage())
        const open = framed(picker).filter(c => c.level > 1)
        compare(open.length, 3)
        check(open[0].border.color, "an unpicked level")

        const dots = createTemporaryObject(dotsComponent, stage())
        const empty = framed(dots).filter(d => !d.filled)
        compare(empty.length, 3)
        check(empty[0].border.color, "an open dot")
        const filled = framed(dots).filter(d => d.filled)
        compare(filled.length, 1)
        check(filled[0].border.color, "a filled dot")

        const bar = createTemporaryObject(barComponent, stage())
        compare(framed(bar)[0].width, bar.width)
        check(framed(bar)[0].border.color, "the rest of the bar")
        bar.segments = 4
        const dark = framed(bar).filter(s => s.lit === false)
        compare(dark.length, 3)
        check(dark[0].border.color, "a dark segment")

        check(KanteStyle.focusColor, "the focus")
    }

    // Breeze's highlight on its light grounds reads at 2.2:1: moved until it stands out.
    function test_focusMoves() {
        const blue = Qt.color("#3daee9")
        for (const ground of ["#eff0f1", "#ffffff", "#202326"]) {
            verify(KanteStyle.contrastOf(KanteStyle.readable(blue, Qt.color(ground), needed), Qt.color(ground)) >= needed, ground)
        }
        compare(String(KanteStyle.readable(blue, Qt.color("#202326"), needed)), String(blue), "one that reads stays")
    }
}

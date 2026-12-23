import QtQuick
import QtTest
import Kante

/** KanteTunerGauge: the brackets round the note name never reach the cents line. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteTunerBrackets"
    width: 1100
    height: 900
    visible: true
    when: windowShown

    Component {
        id: gaugeComponent
        KanteTunerGauge { noteName: "E"; octave: 1; active: true; cents: 20 }
    }

    function initTestCase() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        verify(KanteStyle.animate, "the brackets travel only with motion")
    }

    function cleanupTestCase() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    // The lowest edge of the two lower corners, in the gauge; -1 while none are built.
    function lowest(g) {
        const box = findChild(g, "noteName").parent.parent
        const brackets = Array.from(box.children).find(c => c.restInset !== undefined)
        let low = -1
        for (let i = 0; i < brackets.children.length; i++) {
            const corner = brackets.children[i]
            if (corner.atBottom) {
                low = Math.max(low, corner.mapToItem(g, 0, corner.height).y)
            }
        }
        return low
    }

    function test_clearOfCents_data() {
        return [{ tag: "340x260", w: 340, h: 260 }, { tag: "1100x260", w: 1100, h: 260 },
                { tag: "200x260", w: 200, h: 260 }, { tag: "340x200", w: 340, h: 200 },
                { tag: "340x400", w: 340, h: 400 }, { tag: "900x900", w: 900, h: 900 }]
    }

    function test_clearOfCents(data) {
        const g = createTemporaryObject(gaugeComponent, tc, { width: data.w, height: data.h })
        waitForRendering(g)
        const value = findChild(g, "centsText")

        // Into tune: the corners lock on; out of tune they leave. Every step of both stays clear.
        for (const cents of [0, 20]) {
            g.cents = cents
            for (let step = 0; step < 20; step++) {
                const low = lowest(g)
                const top = value.mapToItem(g, 0, 0).y
                verify(low <= top, "corner to " + low + ", cents from " + top + " (step " + step + ", cents " + cents + ")")
                wait(16)
            }
        }
    }
}

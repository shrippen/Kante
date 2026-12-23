import QtQuick
import QtTest
import Kante

/** KanteTunerGauge.centsEnd: where an app puts a "?" next to the cents. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteCentsEnd"
    width: 900
    height: 900
    visible: true
    when: windowShown

    Component {
        id: gaugeComponent
        KanteTunerGauge { noteName: "E"; octave: 1; cents: -50; active: true }
    }

    // The point sits level with the cents text and at or just past its right end.
    function check(g) {
        const value = findChild(g, "centsText")
        const right = value.mapToItem(g, value.width, value.height / 2)
        fuzzyCompare(g.centsEnd.y, right.y, 0.5)
        verify(g.centsEnd.x >= right.x - 1, "right of the text: " + g.centsEnd.x + " / " + right.x)
        verify(g.centsEnd.x <= g.width && g.centsEnd.y <= g.height && g.centsEnd.y >= 0, "inside the gauge")
    }

    function test_centsEnd_data() {
        return [{ tag: "340x250", w: 340, h: 250 }, { tag: "340x700", w: 340, h: 700 },
                { tag: "900x900", w: 900, h: 900 }, { tag: "480x260", w: 480, h: 260 }]
    }

    function test_centsEnd(data) {
        const g = createTemporaryObject(gaugeComponent, tc, { width: data.w, height: data.h })
        waitForRendering(g)
        compare(findChild(g, "centsText").text, "−50 ct")
        check(g)
        // At the widest value the point is at the text, not far off.
        const value = findChild(g, "centsText")
        verify(g.centsEnd.x - value.mapToItem(g, value.width, 0).x <= 1.5)

        const x = g.centsEnd.x
        g.cents = 0
        waitForRendering(g)
        compare(findChild(g, "centsText").text, "0 ct")
        compare(g.centsEnd.x, x)
        check(g)
    }

    function test_followsSizeAndNameGrow() {
        const g = createTemporaryObject(gaugeComponent, tc, { width: 900, height: 900 })
        waitForRendering(g)
        const grown = g.centsEnd.y
        g.maxNameGrow = 1
        tryVerify(() => g.centsEnd.y < grown)
        check(g)
        g.width = 340
        g.height = 250
        waitForRendering(g)
        check(g)
    }
}

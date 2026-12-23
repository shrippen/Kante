import QtQuick
import QtTest
import Kante

/**
 * KanteHazard: the march moves one track, not each stripe. Before, each stripe's x was a binding
 * on the offset, and a 1200 px banner edge re-evaluated about 80 of them per frame (25 % of a
 * core, offscreen). Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteHazard"
    width: 400
    height: 100
    visible: true
    when: windowShown

    Component {
        id: hazardComponent
        KanteHazard { width: 300; height: 8; running: false }
    }

    function stripes(item) {
        const found = []
        for (const child of item.children) {
            if (child.rotation === 45) {
                found.push(child)
            }
            found.push(...stripes(child))
        }
        return found
    }

    function test_marchKeepsStripesStill() {
        const h = createTemporaryObject(hazardComponent, tc)
        const before = stripes(h).map(s => s.x)
        verify(before.length > 0)

        h.offset = h.period / 2
        compare(stripes(h).map(s => s.x), before, "the stripes keep their place, their track moves")
    }

    function test_marchMovesPattern() {
        const h = createTemporaryObject(hazardComponent, tc)
        const first = stripes(h)[0]
        const at = first.mapToItem(h, 0, 0).x

        h.offset = 4
        compare(first.mapToItem(h, 0, 0).x, at + 4)
    }

    Component {
        id: barComponent
        KanteProgressBar { width: 300; value: 0.4 }
    }

    // A bar that knows its value, or a tile that is not stale, carries no stripes.
    function test_hiddenBuildsNoStripes() {
        const bar = createTemporaryObject(barComponent, tc)
        compare(stripes(bar).length, 0)
        bar.indeterminate = true
        verify(stripes(bar).length > 0)
        bar.indeterminate = false
        compare(stripes(bar).length, 0)
    }
}

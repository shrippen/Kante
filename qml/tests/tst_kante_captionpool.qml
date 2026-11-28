import QtQuick
import QtTest
import Kante

/**
 * KanteShapeCanvas: the caption items are a pool. A frame that changes the number of captions
 * keeps the existing items, adds the difference and hides the surplus; a new plan (also through an
 * empty one) reuses them. Recreating all of them (about 270 in a big plan) made such a frame 45 ms
 * against 22 ms. Each item is marked by its objectName; one that survives the change was not
 * recreated.
 */
TestCase {
    id: tc
    name: "KanteCaptionPool"
    width: 800
    height: 600
    when: windowShown

    // A delegate left over for a moment must not read a caption that is gone.
    function init() {
        failOnWarning(/TypeError/)
    }

    Component {
        id: canvasComponent
        KanteShapeCanvas {
            width: 400
            height: 300
            contentWidth: 20
            contentHeight: 15
            fitOnLoad: false
            zoom: 20
            panX: 0
            panY: 0
        }
    }

    function texts(item) {
        const found = []
        const walk = function (it) {
            for (let i = 0; i < it.children.length; i++) {
                const child = it.children[i]
                if (child.lineHeightMode !== undefined) {
                    found.push(child)
                }
                walk(child)
            }
        }
        walk(item)
        return found
    }

    function captioned(n) {
        const list = []
        for (let i = 0; i < n; i++) {
            list.push({ kind: "circle", points: [1 + i, 5], radius: 0.4, label: "red", text: "T" + i })
        }
        return list
    }

    // The caption items that show.
    function shown(c) {
        return texts(c).filter(t => t.visible)
    }

    function marked(c) {
        const t = texts(c)
        for (let i = 0; i < t.length; i++) {
            t[i].objectName = "mark" + i
        }
        return t.length
    }

    function survivors(c) {
        return texts(c).filter(t => t.objectName !== "").length
    }

    function test_keepsItemsOnMoreCaptions() {
        const c = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        c.shapes = captioned(5)
        wait(20)
        compare(marked(c), 5)

        c.shapes = captioned(8)
        wait(50)
        compare(texts(c).length, 8)
        compare(survivors(c), 5)
    }

    function test_keepsItemsOnFewerCaptions() {
        const c = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        c.shapes = captioned(8)
        wait(20)
        compare(marked(c), 8)

        c.shapes = captioned(6)
        wait(50)
        compare(survivors(c), 8)
        compare(shown(c).length, 6)
        compare(shown(c)[5].text, "T5")
    }

    function test_newPlanReusesItems() {
        const c = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        c.shapes = captioned(8)
        wait(20)
        compare(marked(c), 8)

        c.shapes = []
        wait(50)
        compare(shown(c).length, 0)

        const plan = captioned(5)
        plan[3].text = "Other"
        c.shapes = plan
        wait(50)
        compare(texts(c).length, 8)
        compare(survivors(c), 8)
        compare(shown(c).length, 5)
        compare(shown(c)[3].text, "Other")
        compare(shown(c)[4].text, "T4")
    }

    // A pooled item that comes back stands where its new caption is.
    function test_reusedItemStandsAtItsCaption() {
        const c = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        c.shapes = captioned(4)
        wait(20)
        c.shapes = []
        wait(20)
        c.shapes = [{ kind: "circle", points: [3, 7], radius: 0, label: "red", text: "Back" }]
        wait(50)
        compare(shown(c).length, 1)
        const t = shown(c)[0]
        compare(t.text, "Back")
        compare(t.parent.x, 3 * c.zoom + KanteStyle.unit(4))
        compare(t.parent.y, 7 * c.zoom)
    }

    // Moving the points changes where a caption stands, nothing else of it.
    function test_movedPointsMoveTheItems() {
        const c = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        c.shapes = captioned(3)
        wait(20)
        compare(marked(c), 3)
        const before = shown(c)[1].parent.x

        const list = captioned(3)
        list[1].points = [4, 5]
        c.shapes = list
        wait(50)
        compare(survivors(c), 3)
        compare(shown(c)[1].parent.x, before + 2 * c.zoom)
        compare(shown(c)[1].text, "T1")
    }

    // Pooled items without a caption read no view property: a pan after a big plan costs what it
    // does on a fresh canvas. Compared as a ratio (same pans, runs interleaved, medians), so
    // machine load cancels out.
    function msPans(c) {
        const t0 = Date.now()
        for (let i = 0; i < pans; i++) {
            c.panX += 1
            c.zoom *= 1.001
        }
        return Date.now() - t0
    }

    function median(list) {
        list.sort(function (a, b) { return a - b })
        return list[Math.floor(list.length / 2)]
    }

    readonly property int pans: 100
    readonly property real maxPoolRatio: 3

    function test_pooledItemsCostNothingOnPan() {
        const fresh = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        const pooled = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        fresh.shapes = captioned(10)
        pooled.shapes = captioned(300)
        wait(20)
        pooled.shapes = captioned(10)
        wait(20)
        msPans(fresh)
        msPans(pooled)

        const a = []
        const b = []
        for (let r = 0; r < 7; r++) {
            a.push(msPans(fresh))
            b.push(msPans(pooled))
        }
        const ratio = median(b) / Math.max(1, median(a))
        console.log("pans ms: fresh " + median(a) + ", pooled " + median(b))
        verify(ratio <= maxPoolRatio, "pan after a big plan " + ratio.toFixed(1) + "x a fresh canvas (max " + maxPoolRatio + "x)")
    }
}

import QtQuick
import QtTest
import Kante

/**
 * KanteShapeCanvas: captions must not slow a pan. Drawn with fillText (about 45 us each) 272
 * captions on 610 shapes quadrupled the canvas paint; as Text items they cost the drawing nothing,
 * and since the shapes are in the scene graph a pan only moves layers. Each caption still checked
 * whether it was in view on every pan step (three bindings); now it checks against a box that moves
 * only when the view leaves it. Compared as a ratio (a pan step with captions over one without,
 * same shapes, runs interleaved, medians), so machine load cancels out.
 */
TestCase {
    id: tc
    name: "KanteCaptionPaint"
    width: 1000
    height: 700
    when: windowShown

    readonly property int paints: 200
    readonly property int rounds: 7
    readonly property real maxRatio: 2.0

    // 50 rooms, 300 walls, 260 discs; with captions on about 270 of them.
    function plan(captions) {
        const list = []
        for (let i = 0; i < 610; i++) {
            const x = (i % 40) * 2.2
            const y = Math.floor(i / 40) * 2.2
            const s = { key: "k" + i, label: "red" }
            if (i < 50) {
                s.kind = "polygon"
                s.points = [x, y, x + 2, y, x + 2, y + 2, x, y + 2]
                s.fill = "tint"
            } else if (i < 350) {
                s.kind = "line"
                s.points = [x, y, x + 1.5, y + 0.5]
                s.width = 0.1
            } else {
                s.kind = "circle"
                s.points = [x + 1, y + 1]
                s.radius = 0.4
            }
            if (captions && (i % 7 < 3 && i % 40 !== 0 || i < 30)) {
                s.text = "Obj " + i
            }
            list.push(s)
        }
        return list
    }

    // Ms per pan step: the bindings a pan sets off, without rendering.
    function msPan(view) {
        const t0 = Date.now()
        for (let i = 0; i < paints; i++) {
            view.panX += 1
        }
        return (Date.now() - t0) / paints
    }

    function median(list) {
        list.sort(function (a, b) { return a - b })
        return list[Math.floor(list.length / 2)]
    }

    Component {
        id: viewComponent
        KanteShapeCanvas {
            width: 900
            height: 600
            contentWidth: 90
            contentHeight: 40
            gridStep: 1
            fitOnLoad: false
            zoom: 10
        }
    }

    function test_captionsKeepPanCheap() {
        const plain = createTemporaryObject(viewComponent, tc)
        const texted = createTemporaryObject(viewComponent, tc)
        plain.shapes = plan(false)
        texted.shapes = plan(true)
        msPan(plain)
        msPan(texted)

        const without = []
        const withText = []
        for (let r = 0; r < rounds; r++) {
            without.push(msPan(plain))
            withText.push(msPan(texted))
        }
        const ratio = median(withText) / median(without)
        console.log("pan ms: plain " + median(without).toFixed(3) + ", captions "
                    + median(withText).toFixed(3) + ", ratio " + ratio.toFixed(2))
        verify(ratio <= maxRatio, "pan with captions " + ratio.toFixed(2) + "x the pan without (max "
               + maxRatio + "x)")
    }
}

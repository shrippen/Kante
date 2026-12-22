import QtQuick
import QtTest
import Kante

/**
 * Draw time of KanteShapeCanvas at Klappe's size (610 shapes, 272 captions). Not in the normal
 * suite (timings flicker). Run:
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -import qml -input qml/perf
 * Prints ms to write the shapes into their paths, and ms per whole frame while panning, zooming,
 * replacing the shapes and building a new plan. Offscreen the scene graph renders in software (each
 * path drawn again per frame); run it in an Xvfb with OpenGL to see what a graphics card does.
 */
TestCase {
    id: tc
    name: "ShapeCanvasPerf"
    width: 1000
    height: 700
    when: windowShown

    readonly property int rooms: 50

    // 50 rooms, 300 walls, 250 discs; about 270 of them carry a caption.
    function plan() {
        const list = []
        const labels = ["red", "green", "blue", "accent", "muted", "orange"]
        for (let i = 0; i < 610; i++) {
            const x = (i % 40) * 2.2
            const y = Math.floor(i / 40) * 2.2
            const s = { key: "k" + i, label: labels[i % labels.length] }
            if (i < rooms) {
                s.kind = "polygon"
                s.points = [x, y, x + 2, y, x + 2, y + 2, x, y + 2]
                s.fill = "tint"
            } else if (i < 350) {
                s.kind = "line"
                s.points = [x, y, x + 1.5, y + 0.5]
                s.width = 0.1
                s.stroke = i % 3 === 0 ? "dashed" : "solid"
            } else {
                s.kind = "circle"
                s.points = [x + 1, y + 1]
                s.radius = 0.4
                s.fill = i % 2 === 0 ? "solid" : "none"
            }
            if (i % 7 < 3 && i % 40 !== 0 || i < 30) {
                s.text = "Obj " + i
            }
            list.push(s)
        }
        return list
    }

    // A circle with a caption, off the plan's grid.
    function captioned(n) {
        return { key: "extra" + n, kind: "circle", points: [1 + n, 25], radius: 0.4, label: "red", text: "Extra " + n }
    }

    // Ms per frame, all of it: change, polish, scene graph sync and render.
    // Fastest of 5 rounds of 20 frames; `step` moves the view for every frame.
    function msFrame(view, step) {
        let best = Infinity
        for (let round = 0; round < 5; round++) {
            const t0 = Date.now()
            for (let i = 0; i < 20; i++) {
                step(view)
                tc.grabImage(view)
            }
            best = Math.min(best, (Date.now() - t0) / 20)
        }
        return best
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

    function test_drawTime() {
        const view = createTemporaryObject(viewComponent, tc)
        const shapes = plan()
        let captions = 0
        for (const s of shapes) {
            captions += s.text ? 1 : 0
        }
        compare(shapes.length, 610)

        // Writing the shapes into their paths: the first time, then the same shapes again.
        let t0 = Date.now()
        view.shapes = shapes
        const first = Date.now() - t0
        t0 = Date.now()
        view.shapes = shapes.slice()
        console.log("PERF shapes=610 captions=" + captions + " write=" + first + " ms, again=" + (Date.now() - t0) + " ms")

        // Whole frames, with the plan back in full view: panning, then zooming.
        view.zoom = 10
        view.panX = 0
        view.panY = 0
        waitForRendering(view, 1000)
        console.log("PERF frame pan=" + msFrame(view, v => { v.panX += 1 }).toFixed(1) + " ms")
        // Replacing the shapes (an edit, a selection): the same count, then the plan built anew.
        console.log("PERF frame shapes=" + msFrame(view, v => { v.shapes = v.shapes.slice() }).toFixed(1) + " ms")
        // Frames that change the caption count: every other frame one captioned shape fewer and two
        // more, as in Klappe.
        const base = plan()
        view.shapes = base
        waitForRendering(view, 1000)
        let flip = false
        const countStep = v => {
            flip = !flip
            v.shapes = flip ? base.slice(0, 609).concat([captioned(1), captioned(2)]) : base
        }
        console.log("PERF frame count change=" + msFrame(view, countStep).toFixed(1) + " ms")
        view.shapes = base
        t0 = Date.now()
        view.shapes = []
        view.shapes = plan()
        waitForRendering(view, 1000)
        console.log("PERF frame new plan=" + (Date.now() - t0) + " ms")
        console.log("PERF frame zoom=" + msFrame(view, v => { v.zoom *= 1.001 }).toFixed(1) + " ms")
    }
}

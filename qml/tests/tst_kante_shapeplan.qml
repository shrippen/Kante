import QtQuick
import QtTest
import Kante

/**
 * KanteShapePlan: the canvas' shapes in the scene graph. A pan moves one layer and writes no path
 * (the Canvas drew the whole plan again: 19.5 ms a frame for 610 shapes, now 1.5 ms); a shape
 * object written before is skipped; the path pool only grows; a run holds at most 25 shapes.
 * Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteShapePlan"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component {
        id: planComponent
        KanteShapePlan { width: 400; height: 300; contentWidth: 40; contentHeight: 30; zoom: 10 }
    }

    function runs(plan) {
        const layer = findChild(plan, "plan")
        return layer.children.filter(c => c.objectName === "run")
    }

    function dot(x, label) {
        return { kind: "circle", points: [x, 5], radius: 1, label: label, key: "d" + x }
    }

    function test_panMovesTheLayer() {
        const plan = createTemporaryObject(planComponent, tc, { shapes: [dot(2, "red")] })
        const layer = findChild(plan, "plan")
        const path = runs(plan)[0].pool[2]
        const svg = path.svg
        plan.panX = 37
        plan.panY = -12
        compare(layer.x, 37)
        compare(layer.y, -12)
        compare(layer.scale, 10)
        compare(path.svg, svg, "the path stays in model units")
    }

    // Only a new object is written: the same objects again change nothing.
    function test_skipsShapesWrittenBefore() {
        const a = dot(2, "red")
        const b = dot(6, "red")
        const plan = createTemporaryObject(planComponent, tc)
        plan.shapes = [a, b]
        const pool = runs(plan)[0].pool
        const red = pool[2].strokeColor

        b.label = "green"
        plan.shapes = [a, b]
        compare(pool[5].strokeColor, red, "changed in place: not written")

        plan.shapes = [a, Object.assign({}, b)]
        verify(pool[5].strokeColor !== red, "a new object is written")
        compare(pool[2].strokeColor, red)
    }

    function test_poolOnlyGrows() {
        const plan = createTemporaryObject(planComponent, tc, { shapes: [dot(1, "red"), dot(3, "red"), dot(5, "red")] })
        const run = runs(plan)[0]
        const paths = run.shape.data
        compare(run.pool.length, 9)
        compare(paths.length, 9)

        plan.shapes = [dot(1, "red")]
        compare(run.pool.length, 9)
        compare(run.pool[5].svg, "", "a path left over draws nothing")

        plan.shapes = [dot(1, "red"), dot(3, "red"), dot(5, "red"), dot(7, "red")]
        compare(run.pool.length, 12)
        compare(run.shape.data.length, 12)
        compare(run.shape.data[0], paths[0], "the first paths stay")
    }

    function test_runsAreShort() {
        const list = []
        for (let i = 0; i < 60; i++) {
            list.push(dot(i % 40, "red"))
        }
        list.splice(30, 0, { kind: "image", source: "", points: [0, 0], width: 1, height: 1, key: "img" })
        const plan = createTemporaryObject(planComponent, tc, { shapes: list })
        const spans = plan._runs.map(r => r.image !== undefined ? "i" + r.image : r.from + "-" + r.to)
        compare(spans.join(" "), "0-25 25-30 i30 31-56 56-61")
        compare(runs(plan).length, 5)
    }
}

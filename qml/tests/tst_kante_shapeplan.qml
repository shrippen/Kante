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

    // Zoomed into a part, the shapes beyond the plan's own area are not drawn over the app around it.
    Component {
        id: boxedComponent
        Rectangle {
            width: 300
            height: 200
            color: "white"
            property alias plan: inner
            KanteShapePlan { id: inner; x: 100; y: 50; width: 100; height: 100; contentWidth: 40; contentHeight: 30; zoom: 10 }
        }
    }
    function test_drawsInsideItsArea() {
        const box = createTemporaryObject(boxedComponent, tc)
        box.plan.shapes = [{ kind: "polygon", points: [-5, -5, 25, -5, 25, 25, -5, 25], label: "red", fill: "solid", key: "big" }]
        const img = grabImage(box)
        compare(img.pixel(50, 20).toString(), "#ffffff", "left of and above the plan")
        compare(img.pixel(250, 180).toString(), "#ffffff", "right of and below the plan")
        verify(img.pixel(150, 100).toString() !== "#ffffff", "inside it")
    }

    // A run that held an image while the view zoomed writes its shapes again when they come back:
    // their widths are set for the zoom they come back at.
    function test_runBackFromImageTakesTheZoom() {
        const plan = createTemporaryObject(planComponent, tc)
        const list = []
        for (let i = 0; i < 50; i++) {
            list.push({ kind: "line", points: [i % 40, 1, i % 40, 9], width: 0.05, label: "red", key: "l" + i })
        }
        const image = { kind: "image", source: "", points: [0, 0], width: 1, height: 1, key: "img" }
        plan.shapes = list
        compare(runs(plan)[1].pool[2].cosmeticStroke, true, "half a pixel wide: cosmetic")

        plan.shapes = list.slice(0, 25).concat([image], list.slice(25))
        plan.zoom = 100
        plan.shapes = list
        const line = runs(plan)[1].pool[2]
        compare(line.cosmeticStroke, false, "five pixels wide: in model units")
        compare(line.strokeWidth, 0.05)
    }

    // A new run leaves the others as they are: the 26th shape does not build the first 25 again.
    function test_runsStayWhenMoreCome() {
        const plan = createTemporaryObject(planComponent, tc)
        const list = []
        for (let i = 0; i < 26; i++) {
            list.push(dot(i % 40, "red"))
        }
        plan.shapes = list.slice(0, 25)
        const first = runs(plan)[0]
        plan.shapes = list
        compare(runs(plan).length, 2)
        verify(runs(plan)[0] === first, "the first run is kept")
    }

    // A plan on a hidden page keeps its images: hiding it does not drop and load them again.
    function test_hiddenPlanKeepsImages() {
        const plan = createTemporaryObject(planComponent, tc)
        plan.shapes = [{ kind: "image", source: Qt.resolvedUrl("klappe-red.png"), points: [1, 1], width: 2, height: 2, key: "bg" }]
        const image = runs(plan)[0].children.find(c => c.sourceSize !== undefined)
        tryVerify(() => image.status === Image.Ready)
        plan.visible = false
        compare(image.status, Image.Ready, "still loaded while hidden")
        compare(image.x, 1)
    }

    // The grid going away (zoomed out below its gap, or panned off) leaves no binding reading a
    // grid that is no more.
    function test_gridGoesQuietly() {
        failOnWarning(/TypeError/)
        const plan = createTemporaryObject(planComponent, tc, { gridStep: 1 })
        plan.zoom = 0.5
        plan.zoom = 10
        plan.panX = -10000
        plan.panX = 0
        verify(true)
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

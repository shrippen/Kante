import QtQuick
import QtTest
import Kante

/**
 * KanteShapeCanvas: the picture of the shapes and the grid is the one the plain drawing gives.
 * `Reference` below draws a view the plain way with a Canvas (every grid line stroked whole, every
 * shape traced and stroked on its own, the code the canvas had before it was made fast); each
 * scene is grabbed from both and compared pixel by pixel. Since the shapes are drawn in Qt's scene
 * graph, edges are smoothed by another rasteriser: a pixel may differ by up to `worstAllowed`, and
 * up to `looseShare` of the drawn pixels by more than `tolerance`. Captions are Text items and have
 * their own tests: the scenes carry none.
 */
TestCase {
    id: tc
    name: "KanteCanvasPicture"
    width: 1000
    height: 700
    when: windowShown

    // Per channel, of 0..1: an edge smoothed another way.
    readonly property real tolerance: 24 / 255
    // Share of the drawn pixels allowed to differ by more than the tolerance (edges, dash ends).
    readonly property real looseShare: 0.04
    // No pixel differs by more: a missing or misplaced shape, a wrong colour or width does.
    readonly property real worstAllowed: 64 / 255

    property int kindBefore: KanteStyle.Kind.System
    function init() {
        kindBefore = KanteStyle.kind
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
    }

    Component {
        id: viewComponent
        KanteShapeCanvas {
            width: 400
            height: 300
            fitOnLoad: false
        }
    }

    Component {
        id: referenceComponent
        Canvas {
            id: ref
            property var view
            // The drawing's constants live in the canvas' KanteShapePlan (the parent of its layer).
            readonly property var plan: view ? tc.findChild(view, "plan").parent : null

            function color(name) {
                return KanteStyle.namedColor(name)
            }

            function onScreen(s, lineW) {
                const pts = s.points || []
                let x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity
                for (let i = 0; i + 1 < pts.length; i += 2) {
                    x0 = Math.min(x0, pts[i])
                    x1 = Math.max(x1, pts[i])
                    y0 = Math.min(y0, pts[i + 1])
                    y1 = Math.max(y1, pts[i + 1])
                }
                const r = s.kind === "circle" ? s.radius || 0 : 0
                const reach = lineW / 2 + KanteStyle.unit(2) + 1
                return view.panX + (x1 + r) * view.zoom + reach >= 0
                    && view.panX + (x0 - r) * view.zoom - reach <= width
                    && view.panY + (y1 + r) * view.zoom + reach >= 0
                    && view.panY + (y0 - r) * view.zoom - reach <= height
            }

            function trace(ctx, s) {
                const pts = s.points || []
                if (s.kind === "circle") {
                    if (pts.length < 2) {
                        return false
                    }
                    ctx.beginPath()
                    ctx.arc(view.panX + pts[0] * view.zoom, view.panY + pts[1] * view.zoom, (s.radius || 0) * view.zoom, 0, 2 * Math.PI)
                    return true
                }
                if (pts.length < 4) {
                    return false
                }
                ctx.beginPath()
                for (let i = 0; i + 1 < pts.length; i += 2) {
                    const x = view.panX + pts[i] * view.zoom
                    const y = view.panY + pts[i + 1] * view.zoom
                    if (i === 0) {
                        ctx.moveTo(x, y)
                    } else {
                        ctx.lineTo(x, y)
                    }
                }
                if (s.kind === "polygon") {
                    ctx.closePath()
                }
                return true
            }

            function dash(ctx, stroke) {
                switch (stroke) {
                case "dashed":
                    ctx.setLineDash([KanteStyle.unit(8), KanteStyle.unit(5)])
                    return
                case "dotted":
                    ctx.setLineDash([KanteStyle.unit(2), KanteStyle.unit(4)])
                    return
                }
                ctx.setLineDash([])
            }

            function grid(ctx) {
                const step = view.gridStep * view.zoom
                if (view.gridStep <= 0 || step < plan._minGridGap) {
                    return
                }
                const w = view.contentWidth * view.zoom
                const h = view.contentHeight * view.zoom
                ctx.strokeStyle = Qt.alpha(KanteStyle.ruleColor, plan._gridAlpha)
                ctx.lineWidth = 1
                ctx.setLineDash([])
                ctx.beginPath()
                for (let gx = 0; gx <= view.contentWidth + 1e-9; gx += view.gridStep) {
                    const x = Math.round(view.panX + gx * view.zoom) + 0.5
                    ctx.moveTo(x, view.panY)
                    ctx.lineTo(x, view.panY + h)
                }
                for (let gy = 0; gy <= view.contentHeight + 1e-9; gy += view.gridStep) {
                    const y = Math.round(view.panY + gy * view.zoom) + 0.5
                    ctx.moveTo(view.panX, y)
                    ctx.lineTo(view.panX + w, y)
                }
                ctx.stroke()
            }

            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = KanteStyle.backgroundColor
                ctx.fillRect(0, 0, width, height)
                grid(ctx)
                ctx.strokeStyle = KanteStyle.ruleColor
                ctx.lineWidth = 1
                ctx.setLineDash([])
                ctx.strokeRect(view.panX, view.panY, view.contentWidth * view.zoom, view.contentHeight * view.zoom)
                ctx.lineJoin = "round"
                ctx.lineCap = "round"

                const frame = KanteStyle.unit(2)
                for (const s of view.shapes) {
                    const lineW = Math.max(1, (s.width || 0) * view.zoom)
                    if (!onScreen(s, s.selected === true ? lineW + 2 * frame : lineW) || !trace(ctx, s)) {
                        continue
                    }
                    ctx.globalAlpha = Number.isFinite(s.opacity) ? Math.max(0, Math.min(1, s.opacity)) : 1
                    if (s.fill === "solid" || s.fill === "tint") {
                        ctx.fillStyle = s.fill === "solid" ? color(s.label) : Qt.alpha(color(s.label), plan._tintAlpha)
                        ctx.fill()
                    }
                    if (s.selected === true) {
                        ctx.setLineDash([])
                        ctx.strokeStyle = KanteStyle.focusColor
                        ctx.lineWidth = lineW + 2 * frame
                        ctx.stroke()
                    }
                    dash(ctx, s.stroke)
                    ctx.strokeStyle = color(s.label)
                    ctx.lineWidth = lineW
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
        }
    }

    function stage() {
        return tc.Window.contentItem
    }

    // The reference stands beside the view: a grab takes what the window shows there.
    // Pixels of the view that differ from the plain drawing by more than the tolerance, and the
    // largest difference of any channel.
    function compareScene(props, shapes) {
        const view = createTemporaryObject(viewComponent, stage(), props)
        view.shapes = shapes
        const ref = createTemporaryObject(referenceComponent, stage(), { x: view.width + 10, width: view.width, height: view.height, view: view })
        tryVerify(function () { return ref.available })
        ref.requestPaint()
        wait(100)

        const a = tc.grabImage(view)
        const b = tc.grabImage(ref)
        let loose = 0
        let worst = 0
        let ink = 0
        const ground = b.pixel(0, 0)
        for (let y = 0; y < a.height; y++) {
            for (let x = 0; x < a.width; x++) {
                const p = a.pixel(x, y)
                const q = b.pixel(x, y)
                const d = Math.max(Math.abs(p.r - q.r), Math.abs(p.g - q.g), Math.abs(p.b - q.b))
                worst = Math.max(worst, d)
                loose += d > tolerance ? 1 : 0
                ink += Math.abs(q.r - ground.r) > tolerance ? 1 : 0
            }
        }
        return { loose: loose, worst: worst, ink: ink }
    }

    function check(name, props, shapes) {
        const r = compareScene(props, shapes)
        console.log(name + ": ink " + r.ink + ", loose " + r.loose + ", worst " + (r.worst * 255).toFixed(1))
        verify(r.ink > 100, name + ": the scene draws something (" + r.ink + " pixels)")
        verify(r.loose <= looseShare * r.ink, name + ": " + r.loose + " of " + r.ink + " pixels differ")
        verify(r.worst <= worstAllowed, name + ": a pixel differs by " + (r.worst * 255).toFixed(1) + "/255")
    }

    readonly property var mixed: [
        { kind: "polygon", points: [2, 2, 12, 2, 12, 8, 2, 8], label: "blue", fill: "tint", key: "room" },
        { kind: "polygon", points: [14, 2, 20, 2, 17, 8], label: "green", fill: "solid", key: "tri", opacity: 0.5 },
        { kind: "line", points: [1, 10, 19, 11], width: 0.2, label: "red", stroke: "dashed", key: "wall" },
        { kind: "line", points: [1, 12, 19, 12.5], label: "orange", stroke: "dotted", key: "thin" },
        { kind: "polyline", points: [1, 14, 5, 13, 9, 14.5, 13, 13], width: 0.3, label: "accent", key: "path" },
        { kind: "circle", points: [4, 5], radius: 1.2, label: "red", fill: "solid", selected: true, key: "dot" },
        { kind: "circle", points: [10, 5], radius: 0.8, label: "text", fill: "none", key: "ring" },
        { kind: "circle", points: [16, 14], radius: 0.5, label: "muted", fill: "tint", opacity: 0.3, key: "faint" },
        { kind: "polygon", points: [30, 2, 34, 2, 34, 6, 30, 6], label: "red", fill: "tint", selected: true, key: "far" }
    ]

    function test_gridOnly() {
        check("grid in view", { contentWidth: 20, contentHeight: 15, gridStep: 1, zoom: 18, panX: 10, panY: 10 }, [])
    }

    function test_gridFractional() {
        check("grid fractional", { contentWidth: 20, contentHeight: 15, gridStep: 0.5, zoom: 13.3, panX: 12.4, panY: 7.7 }, [])
    }

    function test_gridCutByView() {
        check("grid cut", { contentWidth: 200, contentHeight: 150, gridStep: 2, zoom: 14, panX: -310.6, panY: -120.2 }, [])
    }

    function test_gridPlanLargerThanView() {
        check("grid large", { contentWidth: 2000, contentHeight: 1500, gridStep: 1, zoom: 9, panX: -4000, panY: -3000 }, [])
    }

    function test_gridPlanOutOfView() {
        const r = compareScene({ contentWidth: 20, contentHeight: 15, gridStep: 1, zoom: 10, panX: 900, panY: -500 }, [])
        verify(r.loose === 0, "plan out of view: " + r.loose + " pixels differ")
    }

    function test_gridTooDense() {
        const r = compareScene({ contentWidth: 20, contentHeight: 15, gridStep: 1, zoom: 2, panX: 10, panY: 10 }, [])
        verify(r.loose === 0, "grid too dense: " + r.loose + " pixels differ")
    }

    function test_shapes() {
        check("shapes", { contentWidth: 40, contentHeight: 20, gridStep: 1, zoom: 9, panX: 8, panY: 5 }, mixed)
    }

    function test_shapesZoomedAndCut() {
        check("shapes cut", { contentWidth: 40, contentHeight: 20, gridStep: 2, zoom: 31.7, panX: -60.3, panY: -20.9 }, mixed)
    }

    function test_shapesOutOfView() {
        const r = compareScene({ contentWidth: 40, contentHeight: 20, gridStep: 1, zoom: 9, panX: -1200, panY: 400 }, mixed)
        verify(r.loose === 0, "shapes out of view: " + r.loose + " pixels differ")
    }

    // Many strokes of one style, on top of each other and crossing.
    function test_manyAlike() {
        const list = []
        for (let i = 0; i < 60; i++) {
            list.push({ kind: "line", points: [i * 0.6, 0, 20 - i * 0.2, 15], width: 0.15, label: "red", key: "l" + i })
        }
        for (let i = 0; i < 30; i++) {
            list.push({ kind: "circle", points: [i * 0.7, 7], radius: 1.3, label: "red", key: "c" + i })
        }
        check("many alike", { contentWidth: 20, contentHeight: 15, gridStep: 0, zoom: 19, panX: 10, panY: 10 }, list)
    }

    // Runs of one style with other shapes between: the order of the picture holds.
    function test_runsAndInterruptions() {
        const list = []
        for (let i = 0; i < 12; i++) {
            list.push({ kind: "line", points: [1, 1 + i, 19, 2 + i * 0.7], width: 0.1, label: "blue", stroke: "dashed", key: "d" + i })
        }
        for (let i = 0; i < 12; i++) {
            list.push({ kind: "polyline", points: [i, 0, i + 3, 6, i + 1, 13], width: 0.12, label: "blue", stroke: "dotted", key: "p" + i })
        }
        list.push({ kind: "circle", points: [10, 7], radius: 4, label: "blue", fill: "tint", key: "tint" })
        for (let i = 0; i < 12; i++) {
            list.push({ kind: "polygon", points: [i, 1, i + 4, 3, i + 2, 9], width: 0.1, label: "blue", stroke: "dashed", key: "g" + i })
        }
        list.push({ kind: "line", points: [0, 7, 20, 8], width: 0.4, label: "green", opacity: 0.5, key: "half" })
        list.push({ kind: "line", points: [0, 9, 20, 6], width: 0.4, label: "green", opacity: 0.5, key: "half2" })
        list.push({ kind: "line", points: [0, 3, 20, 12], width: 0.4, label: "green", key: "g1" })
        check("runs", { contentWidth: 20, contentHeight: 15, gridStep: 1, zoom: 19, panX: 10, panY: 10 }, list)
    }

    // A circle whose centre lies left of the view but whose rim reaches in: it is drawn.
    function test_circleRimReachesIn() {
        const list = [{ kind: "circle", points: [-1, 7], radius: 3, label: "red", fill: "none", width: 0.1, key: "rim" }]
        check("rim", { contentWidth: 20, contentHeight: 15, gridStep: 0, zoom: 19, panX: 0, panY: 10 }, list)
    }
}

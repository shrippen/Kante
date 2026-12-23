import QtQuick
import QtTest
import Kante

/**
 * From Klappe (floor plans for a film shoot): KanteTrackTimeline and KanteShapeCanvas.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteKlappe"
    width: 800
    height: 600
    when: windowShown

    property int kindBefore: KanteStyle.Kind.System
    function init() {
        kindBefore = KanteStyle.kind
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
    }

    SignalSpy { id: spy }

    function stage() {
        return tc.Window.contentItem
    }

    function watch(target, name) {
        spy.signalName = ""
        spy.target = target
        spy.signalName = name
        spy.clear()
    }

    Component {
        id: timelineComponent
        KanteTrackTimeline {
            width: 700
            height: 200
            duration: 20
            position: 5
            labelWidth: 100
            hideText: "Ausblenden"
            showText: "Einblenden"
            tracks: [
                { name: "Spur 1", label: "blue", shown: true,
                  segments: [{ from: 2, to: 6, text: "Gehen", selected: false }, { from: 8, to: 12, text: "Halt", selected: true }],
                  markers: [{ at: 7, text: "Schnitt" }] },
                { name: "Spur 2", label: "", shown: false, segments: [{ from: 0, to: 20, text: "Ton" }], markers: [] }
            ]
        }
    }

    Component {
        id: canvasComponent
        KanteShapeCanvas {
            width: 400
            height: 300
            contentWidth: 10
            contentHeight: 8
            gridStep: 1
            fitOnLoad: false
            zoom: 20
            shapes: [
                { kind: "polygon", points: [0, 0, 10, 0, 10, 8, 0, 8], label: "muted", fill: "tint", key: "room" },
                { kind: "circle", points: [5, 4], radius: 1, label: "red", fill: "solid", key: "disc", text: "A" },
                { kind: "line", points: [1, 1, 4, 1], width: 0.1, label: "accent", stroke: "dashed", key: "wall" },
                { kind: "polyline", points: [1, 6, 3, 6, 3, 7], label: "green", stroke: "dotted", key: "path", selected: true },
                { kind: "polygon", points: [6, 1, 9, 1, 9, 3, 6, 3], label: "blue", fill: "none", key: "frame" }
            ]
        }
    }

    // --- Timeline

    function test_timelineMapsTime() {
        const t = createTemporaryObject(timelineComponent, stage())
        // 600 px for 20 s.
        compare(t.pixelsPerSecond, 30)
        compare(t.xAt(10), 100 + 300)
        compare(t.timeAt(t.xAt(7.5)), 7.5)
        compare(t.timeAt(-50), 0)
        compare(t.timeAt(5000), 20)
    }

    function test_timelineTickStep() {
        const t = createTemporaryObject(timelineComponent, stage())
        verify(t.tickStep * t.pixelsPerSecond >= KanteStyle.unit(56))
        t.duration = 600
        verify(t.tickStep >= 30)
        t.duration = 4
        compare(t.tickStep, 1)
    }

    function test_timelineClickSeeks() {
        const t = createTemporaryObject(timelineComponent, stage())
        watch(t, "seek")
        // On the ruler, 10 s in.
        mouseClick(t, t.xAt(10), 5)
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 10)
    }

    function test_timelineDragSeeks() {
        const t = createTemporaryObject(timelineComponent, stage())
        watch(t, "seek")
        mousePress(t, t.xAt(4), 5)
        mouseMove(t, t.xAt(9), 5)
        mouseRelease(t, t.xAt(9), 5)
        verify(spy.count >= 2)
        compare(spy.signalArguments[spy.count - 1][0], 9)
    }

    function test_timelineHitsSegmentAndMarker() {
        const t = createTemporaryObject(timelineComponent, stage())
        const y0 = t.rulerHeight + t.trackHeight / 2
        const y1 = y0 + t.trackHeight
        compare(t.segmentAt(t.xAt(10), y0).index, 1)
        compare(t.segmentAt(t.xAt(10), y0).track, 0)
        compare(t.segmentAt(t.xAt(7), y0), null)
        compare(t.segmentAt(t.xAt(3), y1).track, 1)
        compare(t.segmentAt(t.xAt(3), 5), null)
        compare(t.segmentAt(t.xAt(3), y1 + t.trackHeight), null)
        compare(t.markerAt(t.xAt(7), y0).index, 0)
        compare(t.markerAt(t.xAt(9), y0), null)
    }

    function test_timelineSegmentClick() {
        const t = createTemporaryObject(timelineComponent, stage())
        watch(t, "segmentClicked")
        mouseClick(t, t.xAt(4), t.rulerHeight + t.trackHeight / 2)
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 0)
        compare(spy.signalArguments[0][1], 0)
    }

    function test_timelineToggle() {
        const t = createTemporaryObject(timelineComponent, stage())
        const b = findChild(t, "toggle1")
        verify(b)
        compare(b.text, "Einblenden: Spur 2")
        compare(findChild(t, "toggle0").text, "Ausblenden: Spur 1")
        watch(t, "toggleShown")
        mouseClick(b)
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 1)
    }

    function test_timelineKeyboard() {
        const t = createTemporaryObject(timelineComponent, stage())
        t.forceActiveFocus()
        watch(t, "seek")
        keyClick(Qt.Key_Right)
        compare(spy.signalArguments[0][0], 6)
        keyClick(Qt.Key_Left)
        compare(spy.signalArguments[1][0], 4)
        keyClick(Qt.Key_Home)
        compare(spy.signalArguments[2][0], 0)
        keyClick(Qt.Key_End)
        compare(spy.signalArguments[3][0], 20)
        t.position = 0
        keyClick(Qt.Key_Left)
        compare(spy.signalArguments[4][0], 0)
    }

    // --- Shape canvas

    function test_canvasMapping() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.panX = 30
        c.panY = 10
        const p = c.mapFromModel(2, 3)
        compare(p.x, 30 + 40)
        compare(p.y, 10 + 60)
        const m = c.mapToModel(p.x, p.y)
        compare(m.x, 2)
        compare(m.y, 3)
    }

    function test_canvasFit() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.fit()
        const a = c.mapFromModel(0, 0)
        const b = c.mapFromModel(10, 8)
        // Whole plan inside, centred.
        verify(a.x >= 0 && a.y >= 0 && b.x <= c.width && b.y <= c.height)
        fuzzyCompare(a.x + b.x, c.width, 0.001)
        fuzzyCompare(a.y + b.y, c.height, 0.001)
    }

    function test_canvasFitOnLoad() {
        const c = createTemporaryObject(canvasComponent, stage(), { fitOnLoad: true })
        const b = c.mapFromModel(10, 8)
        verify(b.x <= c.width && b.y <= c.height)
        verify(c.zoom !== 20)
    }

    function test_canvasFitFollowsLayoutUntilTouched() {
        const c = createTemporaryObject(canvasComponent, stage(), { fitOnLoad: true })
        c.width = 800
        const b = c.mapFromModel(10, 8)
        const a = c.mapFromModel(0, 0)
        fuzzyCompare(a.x + b.x, 800, 0.001)
        // Once moved by the user, a resize leaves the view alone.
        mouseWheel(c, 100, 100, 0, 120)
        const z = c.zoom
        c.width = 500
        compare(c.zoom, z)
    }

    function test_canvasHitTest() {
        const c = createTemporaryObject(canvasComponent, stage())
        const at = function (x, y) {
            const p = c.mapFromModel(x, y)
            return c.keyAt(p.x, p.y)
        }
        // Circle over the room: topmost wins.
        compare(at(5, 4), "disc")
        compare(at(5.9, 4), "disc")
        compare(at(7, 6), "room")
        // Unfilled polygon is hit at its edge only; the room (filled) lies below it.
        compare(at(7.5, 2), "room")
        compare(at(7.5, 1), "frame")
        // Line and polyline within a few pixels, not far from it.
        compare(at(2, 1), "wall")
        compare(at(2, 1.1), "wall")
        compare(at(2, 1.5), "room")
        compare(at(3, 6.5), "path")
        // Outside everything.
        compare(at(-1, -1), "")
        compare(at(11, 4), "")
    }

    function test_canvasClickAndHover() {
        const c = createTemporaryObject(canvasComponent, stage())
        const p = c.mapFromModel(5, 4)
        watch(c, "shapeClicked")
        mouseClick(c, p.x, p.y)
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], "disc")
        fuzzyCompare(spy.signalArguments[0][1], 5, 0.001)
        fuzzyCompare(spy.signalArguments[0][2], 4, 0.001)

        watch(c, "shapeHovered")
        mouseMove(c, p.x, p.y)
        verify(spy.count >= 1)
        compare(spy.signalArguments[spy.count - 1][0], "disc")
        const n = spy.count
        mouseMove(c, 390, 290)
        compare(spy.count, n + 1)
        compare(spy.signalArguments[n][0], "")
    }

    function test_canvasDragPansFromEmptyGround() {
        const c = createTemporaryObject(canvasComponent, stage())
        watch(c, "shapeClicked")
        const x0 = c.panX
        mousePress(c, 390, 290)
        mouseMove(c, 370, 280)
        mouseMove(c, 350, 270)
        mouseRelease(c, 350, 270)
        compare(c.panX, x0 - 40)
        compare(c.panY, 0 - 20)
        // A drag is not a click.
        compare(spy.count, 0)
    }

    function test_canvasDragOnShapeDoesNotPan() {
        const c = createTemporaryObject(canvasComponent, stage())
        const p = c.mapFromModel(5, 4)
        mousePress(c, p.x, p.y)
        mouseMove(c, p.x + 30, p.y + 30)
        mouseRelease(c, p.x + 30, p.y + 30)
        compare(c.panX, 0)
    }

    function test_canvasEditingDragsAShape() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.editing = true
        watch(c, "shapeDragged")
        const p = c.mapFromModel(5, 4)
        mousePress(c, p.x, p.y)
        mouseMove(c, p.x + 20, p.y)
        mouseMove(c, p.x + 40, p.y + 20)
        mouseRelease(c, p.x + 40, p.y + 20)

        verify(spy.count >= 2)
        const last = spy.signalArguments[spy.count - 1]
        compare(last[0], "disc")
        fuzzyCompare(last[1], 5, 1e-9)
        fuzzyCompare(last[2], 4, 1e-9)
        fuzzyCompare(last[3], 7, 1e-9)
        fuzzyCompare(last[4], 5, 1e-9)
        compare(last[5], true)
        compare(spy.signalArguments[0][5], false)
        compare(c.panX, 0)
    }

    // Review of PR 175: panning with the keys mid-drag moved the reported start.
    function test_canvasEditingKeepsTheStartWhenTheViewMoves() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.editing = true
        watch(c, "shapeDragged")
        const p = c.mapFromModel(5, 4)
        mousePress(c, p.x, p.y)
        mouseMove(c, p.x + 20, p.y)
        keyClick(Qt.Key_Right)
        mouseMove(c, p.x + 30, p.y)
        mouseRelease(c, p.x + 30, p.y)

        const last = spy.signalArguments[spy.count - 1]
        compare(last[5], true)
        fuzzyCompare(last[1], 5, 1e-9)
        fuzzyCompare(last[2], 4, 1e-9)
    }

    // Review of PR 175: a second finger took the drag over and the app never got done.
    function test_canvasEditingEndsWhenAPinchTakesOver() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.editing = true
        watch(c, "shapeDragged")
        const p = c.mapFromModel(5, 4)
        const touch = touchEvent(c)
        touch.press(0, c, p.x, p.y).commit()
        touch.move(0, c, p.x + 30, p.y).commit()
        touch.stationary(0).press(1, c, p.x + 80, p.y).commit()
        touch.move(0, c, p.x - 20, p.y).move(1, c, p.x + 140, p.y).commit()
        touch.release(0, c, p.x - 20, p.y).release(1, c, p.x + 140, p.y).commit()

        verify(spy.count > 0)
        compare(spy.signalArguments[spy.count - 1][5], true)
    }

    function test_canvasEditingDrawsFromEmptyGround() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.editing = true
        watch(c, "shapeDragged")
        mousePress(c, 390, 290)
        mouseMove(c, 370, 280)
        mouseRelease(c, 350, 270)

        compare(c.panX, 0)
        compare(c.panY, 0)
        const last = spy.signalArguments[spy.count - 1]
        compare(last[0], "")
        compare(last[5], true)
    }

    function test_canvasEditingStillPansWithMiddleButton() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.editing = true
        watch(c, "shapeDragged")
        mousePress(c, 390, 290, Qt.MiddleButton)
        mouseMove(c, 370, 280, -1, Qt.MiddleButton)
        mouseRelease(c, 370, 280, Qt.MiddleButton)

        compare(c.panX, -20)
        compare(spy.count, 0)
    }

    function test_canvasWithoutEditingReportsNoDrag() {
        const c = createTemporaryObject(canvasComponent, stage())
        watch(c, "shapeDragged")
        const p = c.mapFromModel(5, 4)
        mousePress(c, p.x, p.y)
        mouseMove(c, p.x + 30, p.y + 30)
        mouseRelease(c, p.x + 30, p.y + 30)

        compare(spy.count, 0)
    }

    function test_canvasWheelZoomsAboutPointer() {
        const c = createTemporaryObject(canvasComponent, stage())
        const before = c.mapToModel(150, 100)
        mouseWheel(c, 150, 100, 0, 120)
        verify(c.zoom > 20)
        const after = c.mapToModel(150, 100)
        fuzzyCompare(after.x, before.x, 0.0001)
        fuzzyCompare(after.y, before.y, 0.0001)
        mouseWheel(c, 150, 100, 0, -240)
        verify(c.zoom < 20 * Math.pow(1.0015, 120))
    }

    function test_canvasZoomWriteKeepsCentre() {
        const c = createTemporaryObject(canvasComponent, stage())
        const before = c.mapToModel(c.width / 2, c.height / 2)
        c.zoom = 40
        const after = c.mapToModel(c.width / 2, c.height / 2)
        fuzzyCompare(after.x, before.x, 0.0001)
        fuzzyCompare(after.y, before.y, 0.0001)
    }

    function test_canvasKeyboard() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.forceActiveFocus()
        keyClick(Qt.Key_Plus)
        compare(c.zoom, 25)
        keyClick(Qt.Key_Minus)
        fuzzyCompare(c.zoom, 20, 0.0001)
        keyClick(Qt.Key_0)
        verify(c.zoom !== 20)
    }

    function test_canvasPaintsManyShapes() {
        const list = []
        for (let i = 0; i < 500; i++) {
            list.push({ kind: "circle", points: [i % 25, Math.floor(i / 25)], radius: 0.3, label: "cyan", fill: "tint", key: "s" + i, text: "s" + i })
        }
        const c = createTemporaryObject(canvasComponent, stage(), { shapes: list })
        wait(50)
        compare(c.keyAt(c.mapFromModel(3, 2).x, c.mapFromModel(3, 2).y), "s53")
    }

    // --- Review fixes

    function test_canvasKeyZeroIsAKey() {
        const c = createTemporaryObject(canvasComponent, stage(),
            { shapes: [{ kind: "circle", points: [5, 4], radius: 1, fill: "solid", key: 0 }] })
        const p = c.mapFromModel(5, 4)
        compare(c.keyAt(p.x, p.y), "0")
    }

    Component { id: otherItem; Item { width: 10; height: 10; focus: true } }

    function test_canvasSpaceResetsOnFocusLoss() {
        const c = createTemporaryObject(canvasComponent, stage())
        c.forceActiveFocus()
        keyPress(Qt.Key_Space)
        verify(c._spaceDown)
        const o = createTemporaryObject(otherItem, stage())
        o.forceActiveFocus()
        verify(!c.activeFocus)
        verify(!c._spaceDown)
    }

    // --- Image shape

    readonly property url redImage: Qt.resolvedUrl("klappe-red.png")

    Component {
        id: imageCanvasComponent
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

    function isRed(px) {
        return px.r > 0.9 && px.g < 0.1 && px.b < 0.1
    }

    function test_canvasImageDrawn() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        c.shapes = [{ kind: "image", source: redImage, points: [1, 1], width: 2, height: 2, key: "bg" }]
        tryVerify(function () { return isRed(grabImage(c).pixel(40, 40)) })
        verify(!isRed(grabImage(c).pixel(100, 100)))
        verify(!isRed(grabImage(c).pixel(10, 10)))
    }

    function test_canvasImageRotated() {
        const c = createTemporaryObject(imageCanvasComponent, stage())

        // 2 x 1 about (5, 1), clockwise 90 degrees: covers x 4..5, y 1..3.
        c.shapes = [{ kind: "image", source: redImage, points: [5, 1], width: 2, height: 1, rotation: 90 }]
        tryVerify(function () { return isRed(grabImage(c).pixel(90, 40)) })
        verify(!isRed(grabImage(c).pixel(110, 30)))
        verify(!isRed(grabImage(c).pixel(70, 40)))
    }

    function test_canvasImageOpacity() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        c.shapes = [{ kind: "image", source: redImage, points: [1, 1], width: 2, height: 2, opacity: 0.5 }]
        tryVerify(function () {
            const px = grabImage(c).pixel(40, 40)
            return px.r > px.g && px.g > 0.2
        })
    }

    function sq(x, y, opacity) {
        return { kind: "polygon", points: [x, y, x + 2, y, x + 2, y + 2, x, y + 2], label: "red",
                 fill: "solid", opacity: opacity }
    }

    // Every shape kind fades: a half-faded fill sits between the ground and the full colour,
    // 0 shows the ground, a shape right after a faded one is not faded, and an opacity that is
    // no number (NaN, null) counts as the default 1.
    function test_canvasShapeOpacity() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        c.shapes = [sq(1, 1, undefined), sq(5, 1, 0.5), sq(1, 6, undefined), sq(9, 1, 0),
                    sq(5, 6, NaN), sq(13, 1, 7), sq(13, 6, 0), sq(9, 6, null)]
        tryVerify(function () { return !Qt.colorEqual(grabImage(c).pixel(40, 40), grabImage(c).pixel(200, 200)) })
        const img = grabImage(c)
        const full = img.pixel(40, 40)
        const half = img.pixel(120, 40)
        const none = img.pixel(200, 40)
        const over = img.pixel(280, 40)
        const ground = img.pixel(200, 200)
        const lo = Math.min(full.g, ground.g)
        const hi = Math.max(full.g, ground.g)
        verify(half.g > lo + 0.05 && half.g < hi - 0.05, "half " + half.g + " full " + full.g + " ground " + ground.g)
        compare(Qt.colorEqual(none, ground), true)
        compare(Qt.colorEqual(over, full), true, "opacity above 1 is clamped")
        compare(Qt.colorEqual(img.pixel(40, 140), full), true, "a shape after a faded one is not faded")
        compare(Qt.colorEqual(img.pixel(120, 140), full), true, "NaN is the default")
        compare(Qt.colorEqual(img.pixel(200, 140), full), true, "null is the default")
    }

    // The caption and the selection frame fade with their shape: at opacity 0 neither leaves a
    // pixel. A full square drawn last tells when the canvas has painted.
    function test_canvasShapeOpacityCaption() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        c.shapes = [{ kind: "circle", points: [10, 7], radius: 3, width: 0.5, label: "red",
                      fill: "none", selected: true, opacity: 0, text: "WWWW" }, sq(16, 11, undefined)]
        tryVerify(() => !Qt.colorEqual(grabImage(c).pixel(340, 240), grabImage(c).pixel(380, 280)))
        const img = grabImage(c)
        const ground = img.pixel(380, 280)
        // On the frame, at the circle's right edge.
        compare(Qt.colorEqual(img.pixel(260, 140), ground), true, "no frame")
        let inked = 0
        for (let x = 120; x < 300; x += 2) {
            for (let y = 100; y < 190; y += 2) {
                inked += Qt.colorEqual(img.pixel(x, y), ground) ? 0 : 1
            }
        }
        compare(inked, 0, "no caption")
    }

    function test_canvasImageOrder() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        const image = { kind: "image", source: redImage, points: [1, 1], width: 2, height: 2 }
        // The image alone draws first, so the cover below is shown to hide a loaded image.
        c.shapes = [image]
        tryVerify(() => isRed(grabImage(c).pixel(40, 40)))
        c.shapes = [image, { kind: "polygon", points: [1, 1, 3, 1, 3, 3, 1, 3], label: "blue", fill: "solid" }]
        tryVerify(() => !isRed(grabImage(c).pixel(40, 40)))
    }

    function test_canvasImageMissing() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        c.shapes = [
            { kind: "image", source: Qt.resolvedUrl("nope.png"), points: [1, 1], width: 2, height: 2 },
            { kind: "image", points: [1, 1], width: 2, height: 2 },
            { kind: "image", source: redImage },
            { kind: "line", points: [5, 5, 8, 5], width: 0.2, label: "red" }
        ]
        wait(100)
        verify(!isRed(grabImage(c).pixel(40, 40)))
        verify(c.shapes.length === 4)
    }

    function test_canvasImageNotHit() {
        const c = createTemporaryObject(imageCanvasComponent, stage())
        c.shapes = [{ kind: "image", source: redImage, points: [1, 1], width: 2, height: 2, key: "bg" }]
        compare(c.keyAt(40, 40), "")
        compare(c.shapeAt(40, 40), -1)

        // Shapes beneath and above are still found.
        c.shapes = [
            { kind: "polygon", points: [0, 0, 10, 0, 10, 8, 0, 8], fill: "tint", key: "room" },
            { kind: "image", source: redImage, points: [1, 1], width: 2, height: 2, key: "bg" }
        ]
        compare(c.keyAt(40, 40), "room")
    }

    function test_timelineLabelRoles() {
        compare(KanteStyle.namedColor("accent"), KanteStyle.accentColor)
        compare(KanteStyle.namedColor("focus"), KanteStyle.focusColor)
        compare(KanteStyle.namedColor("warning"), KanteStyle.warningColor)
        compare(KanteStyle.namedColor("muted"), KanteStyle.mutedTextColor)
        compare(KanteStyle.namedColor("text"), KanteStyle.textColor)
        compare(KanteStyle.namedColor("unknown"), KanteStyle.textColor)
        compare(KanteStyle.namedColor(""), KanteStyle.textColor)
        compare(KanteStyle.namedColor("blue"), KanteStyle.labelColor("blue"))
    }

    function test_canvasGroundColour() {
        compare(KanteStyle.namedColor("ground"), KanteStyle.backgroundColor)
        for (const name of KanteStyle.labels) {
            verify(KanteStyle.namedColor("ground") !== KanteStyle.namedColor(name), "ground differs from " + name)
        }
    }

    function test_timelineHoverResetsWithTracks() {
        const t = createTemporaryObject(timelineComponent, stage())
        t.hovered = { track: 1, index: 0 }
        t.tracks = [t.tracks[0]]
        compare(t.hovered, null)
    }

    // --- Timeline dragging

    function dragTimeline(props) {
        const t = createTemporaryObject(timelineComponent, stage(), props || {})
        t.draggable = true
        return t
    }

    function lane(t, row) {
        return t.rulerHeight + (row + 0.5) * t.trackHeight
    }

    function test_dragIsOffByDefault() {
        const t = createTemporaryObject(timelineComponent, stage())
        compare(t.grabAt(t.xAt(7), lane(t, 0)), null)
        watch(t, "markDragged")
        mousePress(t, t.xAt(7), lane(t, 0))
        mouseMove(t, t.xAt(9), lane(t, 0))
        mouseRelease(t, t.xAt(9), lane(t, 0))
        compare(spy.count, 0)
    }

    function test_dragGrabsMarkersAndEdges() {
        const t = dragTimeline()
        const mark = t.grabAt(t.xAt(7), lane(t, 0))
        compare(mark.edge, "")
        compare(mark.index, 0)
        compare(mark.seconds, 7)
        const edge = t.grabAt(t.xAt(12) - 2, lane(t, 0))
        compare(edge.edge, "to")
        compare(edge.index, 1)
        compare(t.grabAt(t.xAt(10), lane(t, 0)), null)
        // A hidden row is not grabbed.
        compare(t.grabAt(t.xAt(20) - 1, lane(t, 1)), null)
    }

    // Review of #191: where two segments touch, the pointer inside the first grabs its end,
    // not the start of the next.
    function test_dragTouchingSegmentsGrabTheEdgeUnderThePointer() {
        const t = dragTimeline()
        const tracks = JSON.parse(JSON.stringify(t.tracks))
        tracks[0].segments = [{ from: 2, to: 6, text: "A" }, { from: 6, to: 10, text: "B" }]
        tracks[0].markers = []
        t.tracks = tracks
        const before = t.grabAt(t.xAt(6) - 3, lane(t, 0))
        compare(before.index, 0)
        compare(before.edge, "to")
        const after = t.grabAt(t.xAt(6) + 3, lane(t, 0))
        compare(after.index, 1)
        compare(after.edge, "from")
    }

    function test_dragLockedTakesNothing() {
        const t = dragTimeline()
        const locked = JSON.parse(JSON.stringify(t.tracks))
        locked[0].locked = true
        t.tracks = locked
        compare(t.grabAt(t.xAt(7), lane(t, 0)), null)

        const some = JSON.parse(JSON.stringify(locked))
        some[0].locked = false
        some[0].segments[1].locked = true
        t.tracks = some
        compare(t.grabAt(t.xAt(12), lane(t, 0)), null)
        compare(t.grabAt(t.xAt(6), lane(t, 0)).index, 0)
        some[0].markers[0].locked = true
        t.tracks = some
        compare(t.grabAt(t.xAt(7), lane(t, 0)), null)
    }

    function test_dragMarkerSignalsMoveAndDone() {
        const t = dragTimeline()
        watch(t, "markDragged")
        const y = lane(t, 0)
        mousePress(t, t.xAt(7), y)
        mouseMove(t, t.xAt(8), y)
        verify(t.dragging)
        mouseMove(t, t.xAt(9), y)
        mouseRelease(t, t.xAt(9), y)
        verify(!t.dragging)
        verify(spy.count >= 2)
        const first = spy.signalArguments[0]
        compare(first[0], 0)
        compare(first[1], 0)
        compare(first[3], false)
        const last = spy.signalArguments[spy.count - 1]
        compare(last[3], true)
        fuzzyCompare(last[2], 9, 0.1)
    }

    function test_dragEdgeSignals() {
        const t = dragTimeline()
        watch(t, "edgeDragged")
        const y = lane(t, 0)
        mousePress(t, t.xAt(8), y)
        mouseMove(t, t.xAt(9), y)
        mouseRelease(t, t.xAt(9), y)
        const last = spy.signalArguments[spy.count - 1]
        compare(last[0], 0)
        compare(last[1], 1)
        compare(last[2], "from")
        compare(last[4], true)
        fuzzyCompare(last[3], 9, 0.1)
    }

    function test_dragReportsShift() {
        const t = dragTimeline()
        watch(t, "markDragged")
        const y = lane(t, 0)
        mousePress(t, t.xAt(7), y)
        mouseMove(t, t.xAt(8), y, -1, Qt.LeftButton, Qt.ShiftModifier)
        compare(spy.signalArguments[0][4], true)
        mouseMove(t, t.xAt(9), y, -1, Qt.LeftButton, Qt.NoModifier)
        compare(spy.signalArguments[spy.count - 1][4], false)
        mouseRelease(t, t.xAt(9), y)
    }

    function test_dragLineShowsTheTime() {
        const t = dragTimeline()
        t.locale = Qt.locale("en_US")
        const y = lane(t, 0)
        const line = findChild(t, "dragLine")
        const text = findChild(t, "dragText")
        verify(!line.visible)
        mousePress(t, t.xAt(7), y)
        mouseMove(t, t.xAt(10), y)
        verify(line.visible)
        compare(text.text, "0:10.0")
        t.formatTime = s => "at " + s
        compare(text.text, "at " + t.dragSeconds)
        mouseRelease(t, t.xAt(10), y)
        verify(!line.visible)
    }

    function test_dragTimeCanBeSnappedByTheApp() {
        const t = dragTimeline()
        const y = lane(t, 0)
        t.markDragged.connect((track, marker, seconds) => { t.dragSeconds = Math.round(seconds) })
        mousePress(t, t.xAt(7), y)
        mouseMove(t, t.xAt(9.4), y)
        compare(t.dragSeconds, 9)
        mouseRelease(t, t.xAt(9.4), y)
    }

    function test_pressWithoutMoveIsAClickOnAMarker() {
        const t = dragTimeline()
        watch(t, "markDragged")
        const seeks = []
        t.seek.connect(s => seeks.push(s))
        mouseClick(t, t.xAt(7), lane(t, 0))
        compare(spy.count, 0)
        compare(seeks.length, 1)
        fuzzyCompare(seeks[0], 7, 0.1)
    }

    function test_smallMoveStaysAClick() {
        const t = dragTimeline()
        watch(t, "markDragged")
        const y = lane(t, 0)
        mousePress(t, t.xAt(7), y)
        mouseMove(t, t.xAt(7) + t.dragStart / 2, y)
        verify(!t.dragging)
        mouseRelease(t, t.xAt(7) + t.dragStart / 2, y)
        compare(spy.count, 0)
    }

    function test_narrowSegmentIsSelectedByClick() {
        const t = dragTimeline()
        const narrow = JSON.parse(JSON.stringify(t.tracks))
        narrow[0].segments = [{ from: 14, to: 14.2, text: "x", selected: false }]
        t.tracks = narrow
        watch(t, "segmentClicked")
        mouseClick(t, t.xAt(14.1), lane(t, 0))
        compare(spy.count, 1)
        compare(spy.signalArguments[0][1], 0)
    }

    function test_dragDoesNotSelectOrSeek() {
        const t = dragTimeline()
        const y = lane(t, 0)
        watch(t, "segmentClicked")
        const seeks = []
        t.seek.connect(s => seeks.push(s))
        mousePress(t, t.xAt(12), y)
        mouseMove(t, t.xAt(13), y)
        mouseRelease(t, t.xAt(13), y)
        compare(spy.count, 0)
        compare(seeks.length, 0)
    }

    function test_hoverTooltipSurvivesDragging() {
        const t = dragTimeline()
        mouseMove(t, t.xAt(7), lane(t, 0))
        compare(t.hovered, { track: 0, index: 0 })
    }
}

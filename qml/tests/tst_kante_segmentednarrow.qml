import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/**
 * KanteSegmented in less room than its segments need (Klecks: of five in 246 px the last could
 * not be reached with the mouse): it scrolls like KanteTabBar. With room it stays as it was.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteSegmentedNarrow"
    width: 700
    height: 200
    visible: true
    when: windowShown

    readonly property var labels: ["Kamera", "Punkte", "Fehler", "Abdeckung", "Zeitachse"]

    Component { id: narrow; KanteSegmented { model: tc.labels; width: 246 } }
    Component { id: natural; KanteSegmented { model: tc.labels } }
    Component { id: spyComponent; SignalSpy {} }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.corners = KanteStyle.Corners.Cut
    }

    function segments(seg) {
        return Parts.all(seg, c => c.off !== undefined && c.modelData !== undefined)
    }

    // Left and right end of segment i, in the control's coordinates.
    function span(seg, i) {
        const item = segments(seg)[i]
        const left = item.mapToItem(seg, 0, 0).x
        return { left: left, right: left + item.width }
    }

    function inView(seg, i) {
        const at = span(seg, i)
        return at.left >= 0 && at.right <= seg.width
    }

    function test_mouseReachesTheLast() {
        const seg = createTemporaryObject(narrow, tc)
        const spy = createTemporaryObject(spyComponent, tc, { target: seg, signalName: "activated" })
        waitForRendering(seg)
        const last = labels.length - 1
        verify(!inView(seg, last), "the row is wider than its room")

        const after = findChild(seg, "moreAfter")
        verify(after, "nothing leads to the hidden segments")
        for (let i = 0; i < labels.length && after.visible; i++) {
            mouseClick(after)
            wait(KanteStyle.duration + 100)
        }
        compare(spy.count, 0, "an arrow only scrolls")
        verify(inView(seg, last), JSON.stringify(span(seg, last)))

        mouseClick(segments(seg)[last])
        compare(seg.currentIndex, last)
        compare(spy.count, 1)
    }

    function test_keysKeepTheChoiceClearOfTheArrows() {
        const seg = createTemporaryObject(narrow, tc)
        seg.forceActiveFocus()
        const before = findChild(seg, "moreBefore"), after = findChild(seg, "moreAfter")
        verify(before && after)
        for (const key of [Qt.Key_Right, Qt.Key_Left]) {
            for (let i = 1; i < labels.length; i++) {
                keyClick(key)
                wait(KanteStyle.duration + 100)
                const at = span(seg, seg.currentIndex)
                verify(at.left >= (before.visible ? before.x + before.width : 0) - 1, seg.currentIndex + ": " + at.left)
                verify(at.right <= (after.visible ? after.x : seg.width) + 1, seg.currentIndex + ": " + at.right)
            }
        }
        compare(seg.currentIndex, 0)
    }

    function test_theChoiceShowsFromTheStart() {
        const seg = createTemporaryObject(narrow, tc, { currentIndex: 4 })
        waitForRendering(seg)
        verify(inView(seg, 4), JSON.stringify(span(seg, 4)))
    }

    function test_resizing() {
        const seg = createTemporaryObject(natural, tc, { currentIndex: 4 })
        waitForRendering(seg)
        const wide = seg.implicitWidth
        seg.width = 246
        waitForRendering(seg)
        verify(inView(seg, 4), "narrower: " + JSON.stringify(span(seg, 4)))

        seg.width = wide
        waitForRendering(seg)
        compare(span(seg, 0).left, 1, "room again: back at the start")
        verify(!findChild(seg, "moreBefore").visible)
        verify(!findChild(seg, "moreAfter").visible)
    }

    function test_resizedWhileSliding_data() {
        const rows = []
        for (const wait of [0, 40]) {
            rows.push({ tag: "room for all, after " + wait + " ms", wait: wait, width: 600 })
            rows.push({ tag: "wider, after " + wait + " ms", wait: wait, width: 330 })
            rows.push({ tag: "narrower, after " + wait + " ms", wait: wait, width: 180 })
        }
        return rows
    }
    // Review #377: the slide went on to a place the new width no longer has.
    function test_resizedWhileSliding(data) {
        const seg = createTemporaryObject(narrow, tc)
        waitForRendering(seg)
        seg.currentIndex = 4
        if (data.wait > 0) {
            wait(data.wait)
        }
        seg.width = data.width
        wait(KanteStyle.duration + 300)

        const side = Parts.first(seg, c => c.moreAfter !== undefined)
        const most = Math.max(0, side.contentWidth - side.width)
        verify(side.contentX >= 0 && side.contentX <= most, "at " + side.contentX + " of " + most)
        verify(inView(seg, 4), JSON.stringify(span(seg, 4)))
    }

    // A new choice still slides there, it does not jump.
    function test_aNewChoiceSlides() {
        const seg = createTemporaryObject(narrow, tc)
        waitForRendering(seg)
        const side = Parts.first(seg, c => c.moreAfter !== undefined)
        seg.currentIndex = 4
        compare(side.contentX, 0)
        verify(side.scrollTarget() > 0)
        tryCompare(side, "contentX", side.scrollTarget())
    }

    function test_longerWordsKeepTheChoiceInView() {
        const seg = createTemporaryObject(natural, tc, { width: 246, model: ["A", "B", "C"], currentIndex: 2 })
        waitForRendering(seg)
        verify(!findChild(seg, "moreAfter").visible)
        seg.model = labels.slice(0, 3)
        waitForRendering(seg)
        verify(inView(seg, 2), JSON.stringify(span(seg, 2)))
    }

    function test_enoughRoomScrollsNothing_data() {
        return [{ tag: "natural", more: 0 }, { tag: "wider", more: 100 }]
    }
    function test_enoughRoomScrollsNothing(data) {
        const seg = createTemporaryObject(natural, tc)
        waitForRendering(seg)
        seg.width = seg.implicitWidth + data.more
        const before = span(seg, 0).left
        for (let i = 0; i < labels.length; i++) {
            seg.select(i)
            wait(KanteStyle.duration + 50)
            compare(span(seg, 0).left, before)
        }
        verify(!findChild(seg, "moreBefore").visible)
        verify(!findChild(seg, "moreAfter").visible)
    }

    function test_nothingIsDrawnBeside_data() {
        return [{ tag: "cut", corners: KanteStyle.Corners.Cut }, { tag: "stepped", corners: KanteStyle.Corners.Stepped }]
    }
    // The chosen segment, scrolled half out, ends at the frame; on a stepped frame the notches stay free.
    function test_nothingIsDrawnBeside(data) {
        KanteStyle.corners = data.corners
        const box = createTemporaryObject(boxComponent, tc)
        waitForRendering(box)
        const ground = String(box.color)
        for (const index of [0, 2, 4]) {
            box.inner.currentIndex = index
            wait(KanteStyle.duration + 100)
            const image = grabImage(box)
            const y = box.inner.y + box.inner.height / 2
            compare(String(image.pixel(box.inner.x - 2, y)), ground, "left of it, " + index)
            compare(String(image.pixel(box.inner.x + box.inner.width + 1, y)), ground, "right of it, " + index)
            if (data.corners === KanteStyle.Corners.Stepped) {
                compare(String(image.pixel(box.inner.x + 1, box.inner.y + 1)), ground, "left notch, " + index)
                compare(String(image.pixel(box.inner.x + box.inner.width - 2, box.inner.y + 1)), ground, "right notch, " + index)
            }
        }
    }
    Component {
        id: boxComponent
        Rectangle {
            property alias inner: control
            width: 400
            height: 80
            color: "#ff00ff"
            KanteSegmented { id: control; x: 60; y: 20; width: 246; model: tc.labels }
        }
    }

    // The fade ends opaque: the word below would run through the arrow.
    function test_theArrowsGroundIsOpaque() {
        for (const kind of [KanteStyle.Kind.System, KanteStyle.Kind.Kante, KanteStyle.Kind.KanteLight]) {
            KanteStyle.kind = kind
            const seg = createTemporaryObject(narrow, tc)
            const side = Parts.first(seg, c => c.moreAfter !== undefined)
            compare(side.edgeColor.a, 1)
        }
    }

    function test_screenReaderPicksAHiddenOne() {
        const seg = createTemporaryObject(narrow, tc)
        waitForRendering(seg)
        const radios = Parts.all(seg, c => c.Accessible.role === Accessible.RadioButton)
        compare(radios.map(r => r.Accessible.name), labels)
        radios[4].Accessible.pressAction()
        compare(seg.currentIndex, 4)
        tryVerify(() => inView(seg, 4))
    }
}

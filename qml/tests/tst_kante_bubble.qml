import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante

/** KanteSpeechBubble: a card with a tail towards the speaker. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteSpeechBubble"
    width: 400
    height: 300
    visible: true
    when: windowShown

    readonly property string ground: "#ffffff"
    readonly property string fill: "#0000ff"
    readonly property int pad: KanteStyle.unit(12)
    readonly property int step: KanteStyle.cornerStep

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }

    function cleanup() {
        KanteStyle.corners = KanteStyle.Corners.Cut
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    // A white page with a bubble, `inner`, at (0, 0).
    function page(source) {
        const box = createTemporaryQmlObject("import QtQuick; import QtQuick.Controls as QQC2; "
            + "import QtQuick.Layouts; import Kante; "
            + "Rectangle { width: 400; height: 300; color: '#ffffff'; property alias inner: inner; "
            + source + " }", tc)
        waitForRendering(box)
        return box
    }

    function bubble(side, extra) {
        return page("KanteSpeechBubble { id: inner; side: KanteSpeechBubble.Side." + side
            + "; color: '#0000ff'; " + (extra || "")
            + " Item { implicitWidth: 100; implicitHeight: 40 } }")
    }

    function test_theSizeHoldsContentPaddingAndTail_data() {
        return [{ tag: "Left", w: 1, h: 0 }, { tag: "Right", w: 1, h: 0 },
                { tag: "Top", w: 0, h: 1 }, { tag: "Bottom", w: 0, h: 1 }]
    }

    function test_theSizeHoldsContentPaddingAndTail(d) {
        const b = bubble(d.tag).inner
        compare(b.implicitWidth, 100 + 2 * pad + d.w * 2 * step)
        compare(b.implicitHeight, 40 + 2 * pad + d.h * 2 * step)
        compare(b.width, b.implicitWidth)
        compare(b.height, b.implicitHeight)
    }

    // `tip` is a pixel at the tail's end, `beside` one on the same line outside the tail.
    function test_theTail_data() {
        const rows = []
        for (const corners of ["Cut", "Stepped"]) {
            for (const side of ["Left", "Right", "Top", "Bottom"]) {
                rows.push({ tag: corners + " " + side, corners: corners, side: side })
            }
        }
        return rows
    }

    function test_theTail(d) {
        KanteStyle.corners = KanteStyle.Corners[d.corners]
        const b = bubble(d.side).inner
        const start = d.side === "Right" ? KanteStyle.chamfer + 2 * step : pad
        const middle = start + 2 * step
        const image = grabImage(b.parent)
        const at = {
            Left: [[1, middle], [1, b.height - 2]],
            Right: [[b.width - 2, middle], [b.width - 2, b.height - 2]],
            Top: [[middle, 1], [b.width / 2 + 20, 1]],
            Bottom: [[middle, b.height - 2], [b.width / 2 + 20, b.height - 2]]
        }[d.side]
        compare(String(image.pixel(at[0][0], at[0][1])), fill, "tip")
        compare(String(image.pixel(at[1][0], at[1][1])), ground, "beside the tail")
    }

    // Cut and tail are both at 45 degrees: a piece of straight edge keeps them apart.
    function test_theCutEndsBeforeTheTail() {
        const b = bubble("Right").inner
        const image = grabImage(b.parent)
        const edge = b.width - 2 * step
        const y = KanteStyle.chamfer + step
        compare(String(image.pixel(edge - 1, y)), fill, "card")
        compare(String(image.pixel(edge + 1, y)), ground, "beside it")
    }

    // The narrowest card, a single letter: the tail on top ends before the cut, too.
    function test_theTailEndsBeforeTheCut() {
        const b = createTemporaryQmlObject("import QtQuick; import Kante; "
            + "KanteSpeechBubble { side: KanteSpeechBubble.Side.Top; Item { implicitWidth: 6; implicitHeight: 20 } }", tc)
        waitForRendering(b)
        const flat = b._outline().filter(p => p.y === 2 * step).map(p => p.x)
        const tail = pad + 4 * step
        verify(Math.max(...flat) - tail >= step, "edge between " + tail + " and " + Math.max(...flat))
    }

    function test_cutCutsTopRightOnly() {
        const b = bubble("Left").inner
        const image = grabImage(b.parent)
        compare(String(image.pixel(b.width - 2, 1)), ground)
        compare(String(image.pixel(2 * step + 1, 1)), fill)
        compare(String(image.pixel(b.width - 2, b.height - 2)), fill)
    }

    function test_theSteppedTailIsAStair() {
        KanteStyle.corners = KanteStyle.Corners.Stepped
        const b = bubble("Left").inner
        const image = grabImage(b.parent)
        // Two steps of straight edge below the corner stair.
        const start = 4 * step
        const tip = start + step
        // Base column x = step..2 step spans four steps, the tip x = 0..step the middle two.
        compare(String(image.pixel(0, tip)), fill)
        compare(String(image.pixel(0, tip - 1)), ground)
        compare(String(image.pixel(step, start)), fill)
        compare(String(image.pixel(step, start - 1)), ground)
        compare(String(image.pixel(step, start + 4 * step - 1)), fill)
        compare(String(image.pixel(step, start + 4 * step)), ground)
        for (let x = 0; x < b.width; x++) {
            for (let y = 0; y < b.height; y++) {
                const c = String(image.pixel(x, y))
                verify(c === ground || c === fill, "blended at " + x + "," + y + ": " + c)
            }
        }
    }

    // As KanteCard: square in System, stepped in Kante Light.
    function test_theOtherKinds_data() {
        return [{ tag: "System", kind: KanteStyle.Kind.System, corner: fill },
                { tag: "Light", kind: KanteStyle.Kind.KanteLight, corner: ground }]
    }

    function test_theOtherKinds(d) {
        KanteStyle.kind = d.kind
        KanteStyle.corners = KanteStyle.Corners.Stepped
        const b = bubble("Left").inner
        const image = grabImage(b.parent)
        compare(String(image.pixel(2 * step, 0)), d.corner)
        compare(String(image.pixel(b.width - 1, 0)), d.corner)
        compare(String(image.pixel(b.width - 1, b.height - 1)), d.corner)
        compare(String(image.pixel(1, pad + 2 * step)), fill, "tail")
    }

    function test_theCardColourIsTheDefault() {
        const box = page("KanteSpeechBubble { id: inner }")
        compare(box.inner.color, KanteStyle.cardColor)
    }

    function test_aWiderItemIsNotFilled_data() {
        return [{ tag: "Left", filled: 20, empty: 280 }, { tag: "Right", filled: 280, empty: 20 },
                { tag: "Top", filled: 20, empty: 280 }]
    }

    function test_aWiderItemIsNotFilled(d) {
        const b = bubble(d.tag, "width: 300;").inner
        const image = grabImage(b.parent)
        const middle = b.height / 2
        compare(String(image.pixel(d.filled, middle)), fill)
        compare(String(image.pixel(d.empty, middle)), ground)
    }

    function test_longTextWrapsInTheGivenWidth() {
        const box = page("KanteSpeechBubble { id: inner; width: 160; color: '#0000ff'; "
            + "QQC2.Label { objectName: 'words'; Layout.fillWidth: true; wrapMode: Text.Wrap; "
            + "text: 'Guten Abend, was darf es heute sein? Wir haben frische Spiesse.' } }")
        const b = box.inner
        const words = findChild(b, "words")
        verify(words.lineCount > 1)
        compare(words.width, 160 - 2 * pad - 2 * step)
        verify(b.implicitHeight >= words.height + 2 * pad)
        compare(b.height, b.implicitHeight)
        compare(String(grabImage(box).pixel(161, b.height / 2)), ground)
    }

    // A Flow reports the width it wrapped to; the bubble must grow again with its room.
    function test_rubyTextGrowsAgain() {
        const box = page("KanteSpeechBubble { id: inner; width: 390; "
            + "KanteRubyText { objectName: 'words'; Layout.fillWidth: true; Layout.preferredWidth: lineWidth(); "
            + "markup: '今日はいい天気ですね。散歩に行きませんか。' } }")
        const b = box.inner
        const words = findChild(b, "words")
        waitForRendering(box)
        const oneLine = words.height
        b.width = 140
        tryVerify(() => words.height > oneLine)
        verify(words.width <= 140 - 2 * pad)
        b.width = 390
        tryCompare(words, "height", oneLine)
    }

    function test_rubyTextGrowsWithLongerWords() {
        const box = page("KanteSpeechBubble { id: inner; width: 390; "
            + "KanteRubyText { objectName: 'words'; Layout.fillWidth: true; Layout.preferredWidth: lineWidth(); markup: 'はい' } }")
        const words = findChild(box.inner, "words")
        waitForRendering(box)
        const oneLine = words.height
        words.markup = "今日はいい天気ですね。散歩に行きませんか。"
        waitForRendering(box)
        compare(words.height, oneLine)
        tryVerify(() => box.inner.implicitWidth > 200)
    }

    // In a wider item, aligned and filling content stays on the card.
    function test_contentStaysOnTheCard_data() {
        return [{ tag: "right", inner: "QQC2.Label { text: 'Hallo'; Layout.alignment: Qt.AlignRight }" },
                { tag: "centre", inner: "QQC2.Label { text: 'Hallo'; Layout.alignment: Qt.AlignHCenter }" },
                { tag: "button", inner: "KanteButton { text: 'Ja'; Layout.fillWidth: true }" },
                { tag: "line", inner: "Rectangle { implicitHeight: 1; Layout.fillWidth: true }" }]
    }

    function test_contentStaysOnTheCard(d) {
        for (const side of ["Left", "Right"]) {
            const box = page("KanteSpeechBubble { id: inner; width: 300; side: KanteSpeechBubble.Side." + side
                + "; QQC2.Label { text: 'Guten Abend' } " + d.inner + " }")
            waitForRendering(box)
            const b = box.inner
            const stack = b.content[1].parent
            const start = side === "Left" ? 2 * step + pad : 300 - b.implicitWidth + pad
            const last = b.content[1]
            compare(stack.x, start)
            verify(last.width > 0)
            verify(stack.x + last.x + last.width <= start + b.implicitWidth - 2 * step - 2 * pad, side)
        }
    }

    function test_contentStacks() {
        const box = page("KanteSpeechBubble { id: inner; Item { implicitWidth: 50; implicitHeight: 20 } "
            + "Item { implicitWidth: 80; implicitHeight: 30 } }")
        verify(box.inner.implicitHeight >= 50 + 2 * pad)
        compare(box.inner.implicitWidth, 80 + 2 * pad + 2 * step)
    }

    // A stepped tail stands clear of the corner stairs: straight edge between them, even on
    // the lowest card.
    function test_theTailClearsTheStairs_data() {
        return [{ tag: "Left" }, { tag: "Right" }, { tag: "Top" }, { tag: "Bottom" }]
    }

    function test_theTailClearsTheStairs(d) {
        KanteStyle.corners = KanteStyle.Corners.Stepped
        const b = createTemporaryQmlObject("import QtQuick; import Kante; "
            + "KanteSpeechBubble { side: KanteSpeechBubble.Side." + d.tag
            + "; Item { implicitWidth: 6; implicitHeight: 6 } }", tc)
        waitForRendering(b)
        const reach = 2 * step, depth = 2 * step
        const sideways = d.tag === "Left" || d.tag === "Right"
        const along = p => sideways ? p.y : p.x
        const length = sideways ? b.height : b.width
        const edge = d.tag === "Left" ? depth : d.tag === "Right" ? b.width - depth
            : d.tag === "Top" ? depth : b.height - depth
        const away = p => sideways ? p.x : p.y
        // The tail: every point beyond the card's edge.
        const tail = b._outline().filter(p => d.tag === "Left" || d.tag === "Top" ? away(p) < edge : away(p) > edge)
            .map(along)
        verify(tail.length > 0)
        verify(Math.min(...tail) - reach >= depth, "edge before the tail: " + (Math.min(...tail) - reach))
        verify(length - reach - Math.max(...tail) >= step, "edge after the tail: " + (length - reach - Math.max(...tail)))
    }
}

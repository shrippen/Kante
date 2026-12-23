import QtQuick
import QtTest
import QtQuick.Controls as QQC2
import Kante

/** KanteStyle.corners: the stepped pixel corners of cut surfaces. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteStepped"
    width: 300
    height: 200
    visible: true
    when: windowShown

    readonly property string ground: "#ffffff"
    readonly property string fill: "#0000ff"

    Component {
        id: cardBox
        Rectangle {
            property alias card: card
            width: 100
            height: 60
            color: "#ffffff"
            KanteCard { id: card; anchors.fill: parent; color: "#0000ff" }
        }
    }

    Component {
        id: tabBox
        Rectangle {
            width: 100
            height: 60
            color: "#ffffff"
            KantePolygon {
                anchors.fill: parent
                fillColor: "#0000ff"
                steppedSides: KanteOutline.Stepped.Upper
            }
        }
    }

    Component {
        id: talkBox
        Rectangle {
            width: 240
            height: talk.implicitHeight
            color: "#ffffff"
            KanteTalkButton { id: talk; width: 240; talkState: KanteTalkButton.State.Error }
        }
    }

    Component {
        id: tileBox
        Rectangle {
            width: 180
            height: tile.implicitHeight
            color: "#ffffff"
            KanteTile { id: tile; width: 180; height: implicitHeight }
        }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
        KanteStyle.corners = KanteStyle.Corners.Stepped
    }

    function cleanup() {
        KanteStyle.corners = KanteStyle.Corners.Cut
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    // The pixel at (x, y) from a corner, for each of the four corners.
    function corners(image, x, y, expected, note) {
        const right = image.width - 1 - x, bottom = image.height - 1 - y
        compare(image.pixel(x, y), expected, "top left " + note)
        compare(image.pixel(right, y), expected, "top right " + note)
        compare(image.pixel(x, bottom), expected, "bottom left " + note)
        compare(image.pixel(right, bottom), expected, "bottom right " + note)
    }

    function test_cutIsTheDefault() {
        cleanup()
        compare(KanteStyle.corners, KanteStyle.Corners.Cut)
    }

    function test_twoStepsOnAllFourCorners() {
        const s = KanteStyle.cornerStep
        const image = grabImage(createTemporaryObject(cardBox, tc))
        corners(image, 2 * s - 1, 0, ground, "beside the first step")
        corners(image, 2 * s, 0, fill, "first step")
        corners(image, s - 1, s, ground, "beside the second step")
        corners(image, s, s, fill, "second step")
        corners(image, 0, 2 * s - 1, ground, "above the edge")
        corners(image, 0, 2 * s, fill, "edge")
    }

    function test_noBlendedPixels() {
        const image = grabImage(createTemporaryObject(cardBox, tc))
        for (let x = 0; x < 20; x++) {
            for (let y = 0; y < 20; y++) {
                const c = String(image.pixel(x, y))
                verify(c === ground || c === fill, "blended at " + x + "," + y + ": " + c)
            }
        }
    }

    function test_oneStepOnALowSurface() {
        const s = KanteStyle.cornerStep
        const box = createTemporaryObject(cardBox, tc, { height: KanteStyle.unit(24) })
        const image = grabImage(box)
        corners(image, s - 1, 0, ground, "beside the step")
        corners(image, s, 0, fill, "step")
        corners(image, 0, s, fill, "edge")
    }

    function test_aSquareSurfaceStaysSquare() {
        const box = createTemporaryObject(cardBox, tc)
        box.card.chamfer = 0
        corners(grabImage(box), 0, 0, fill, "corner")
    }

    function test_theCutDoesNotGrow() {
        const s = KanteStyle.cornerStep
        const box = createTemporaryObject(cardBox, tc)
        box.card.chamfer = KanteStyle.chamfer + 12
        const image = grabImage(box)
        corners(image, 2 * s, 0, fill, "first step")
        corners(image, 0, 2 * s, fill, "edge")
    }

    function test_barAndBorderFollowTheSteps() {
        const s = KanteStyle.cornerStep
        const box = createTemporaryObject(cardBox, tc)
        box.card.barColor = "#ff0000"
        box.card.borderColor = "#00ff00"
        const image = grabImage(box)
        compare(image.pixel(2 * s - 1, 1), ground)
        compare(image.pixel(50, 1), "#ff0000")
        compare(image.pixel(50, image.height - 1), "#00ff00")
        compare(image.pixel(0, 30), "#00ff00")
        compare(image.pixel(0, 0), ground)
    }

    function test_aTabStepsOnlyItsUpperCorners() {
        const image = grabImage(createTemporaryObject(tabBox, tc))
        compare(image.pixel(0, 0), ground)
        compare(image.pixel(99, 0), ground)
        compare(image.pixel(0, 59), fill)
        compare(image.pixel(99, 59), fill)
    }

    function test_theErrorBarStaysInside() {
        const box = createTemporaryObject(talkBox, tc)
        const image = grabImage(box)
        compare(image.pixel(box.width - 1, box.height - 1), ground)
        compare(image.pixel(0, box.height - 1), ground)
    }

    function test_theTilePictureLeavesTheStairs() {
        const s = KanteStyle.cornerStep
        const image = grabImage(createTemporaryObject(tileBox, tc))
        compare(image.pixel(s - 1, s), ground)
        compare(image.pixel(image.width - s, s), ground)
    }

    Component {
        id: optionBox
        Rectangle {
            width: tile.width
            height: tile.height
            color: "#ffffff"
            KanteOptionTile { id: tile; text: "Camera"; checked: true }
        }
    }

    function test_theChosenOutlineSteps() {
        const s = KanteStyle.cornerStep
        const image = grabImage(createTemporaryObject(optionBox, tc))
        compare(image.pixel(0, 0), ground)
        compare(image.pixel(2 * s, 0), KanteStyle.focusColor)
        compare(image.pixel(0, 2 * s), KanteStyle.focusColor)
    }

    // Every pixel outside the stair of the given corners of the w x h surface at (x0, y0)
    // is the ground behind it, or what `behind` (a grab of the same page) showed there.
    function notches(image, x0, y0, w, h, which, behind) {
        const s = KanteStyle.cornerStep
        for (const corner of which) {
            for (let y = 0; y < 2 * s; y++) {
                const wide = y < s ? 2 * s : s
                for (let x = 0; x < wide; x++) {
                    const px = x0 + (corner[1] === "l" ? x : w - 1 - x)
                    const py = y0 + (corner[0] === "t" ? y : h - 1 - y)
                    compare(String(image.pixel(px, py)), behind ? String(behind.pixel(px, py)) : ground,
                            corner + " at " + x + "," + y)
                }
            }
        }
    }

    // A white page with one component on it, `inner`.
    function page(source, height) {
        const box = createTemporaryQmlObject("import QtQuick; import QtQuick.Controls as QQC2; import Kante; "
            + "Rectangle { width: 300; height: " + (height || 200) + "; color: '#ffffff'; property alias inner: inner; "
            + source + " }", tc)
        waitForRendering(box)
        return box
    }

    function test_comboRows_data() {
        return [{ tag: "first", row: 0, which: ["tl", "tr"] }, { tag: "last", row: 1, which: ["bl", "br"] }]
    }

    function test_comboRows(d) {
        const box = page("KanteComboBox { id: inner; width: 200; model: ['Eins', 'Zwei'] }")
        box.inner.currentIndex = d.row
        // Some styles open the list over the box: only the page is left behind it.
        box.inner.opacity = 0
        box.inner.popup.open()
        tryVerify(() => box.inner.popup.opened)
        const list = box.inner.popup.contentItem
        const card = list.parent
        const at = card.mapToItem(box, 0, 0)
        const image = grabImage(box)
        notches(image, at.x, at.y, card.width, card.height, d.which)
        verify(list.height >= list.contentHeight, "no row is cut off: " + list.height + " / " + list.contentHeight)
        box.inner.popup.close()
    }

    function test_menuRows_data() {
        return test_comboRows_data()
    }

    function test_menuRows(d) {
        // The skin last: as a child of a menu it takes a place among the items.
        const box = page("QQC2.Menu { id: inner; KanteMenuItem { text: 'Eins' } "
            + "KanteMenuItem { text: 'Zwei' } KantePopupSkin { popup: inner } }")
        box.inner.popup(20, 20)
        tryVerify(() => box.inner.opened)
        box.inner.currentIndex = d.row
        verify(box.inner.itemAt(d.row).highlighted)
        const card = box.inner.contentItem.parent
        const at = card.mapToItem(box, 0, 0)
        notches(grabImage(box), at.x, at.y, card.width, card.height, d.which)
        box.inner.close()
    }

    // A menu fits its items again after the corners change, also with one more item.
    function test_menuHeightFollowsTheCorners() {
        const box = page("QQC2.Menu { id: inner; property Component more: KanteMenuItem { text: 'Drei' } "
            + "KanteMenuItem { text: 'Eins' } KanteMenuItem { text: 'Zwei' } KantePopupSkin { popup: inner } }", 400)
        const open = () => {
            box.inner.popup(20, 20)
            tryVerify(() => box.inner.opened)
            const height = box.inner.height
            box.inner.close()
            tryVerify(() => !box.inner.visible)
            return height
        }
        KanteStyle.corners = KanteStyle.Corners.Cut
        const cut = open()
        KanteStyle.corners = KanteStyle.Corners.Stepped
        // Some styles have room for the stair already.
        verify(open() >= cut)
        KanteStyle.corners = KanteStyle.Corners.Cut
        compare(open(), cut)
        box.inner.addItem(box.inner.more.createObject(box.inner.contentItem))
        verify(open() > cut, "the third item has room")
    }

    function test_theFloatingHeadFrame_data() {
        return [{ tag: "open", collapsed: false, which: ["tl", "tr"] },
                { tag: "folded", collapsed: true, which: ["tl", "tr", "bl"] }]
    }

    function test_theFloatingHeadFrame(d) {
        const box = page("KanteFloatingPanel { id: inner; width: 200; title: 'Werkzeug'; "
            + "Rectangle { width: 40; height: 40 } }")
        box.inner.collapsed = d.collapsed
        waitForRendering(box)
        const unfocused = grabImage(box)
        const head = box.inner.children.find(c => c.activeFocusOnTab)
        head.forceActiveFocus(Qt.TabFocusReason)
        waitForRendering(box)
        notches(grabImage(box), 0, 0, box.inner.width, box.inner.height, d.which, unfocused)
    }

    function test_theTileFrames_data() {
        return [{ tag: "hover" }, { tag: "selected" }, { tag: "picked" }, { tag: "stale" }]
    }

    function test_theTileFrames(d) {
        const box = page("KanteTile { id: inner; width: 180; height: implicitHeight; name: 'Bild' }")
        const tile = box.inner
        tile.selected = d.tag === "selected"
        tile.picked = d.tag === "picked"
        tile.stale = d.tag === "stale"
        if (d.tag === "hover") {
            mouseMove(tile, 90, 60)
        }
        waitForRendering(box)
        notches(grabImage(box), 0, 0, tile.width, tile.height, ["tl", "tr", "bl", "br"])
        mouseMove(box, 299, 199)
    }

    function test_theButtonAndItsRing() {
        const s = KanteStyle.cornerStep
        const box = page("KanteButton { id: inner; width: 160; text: 'Los'; emphasis: KanteButton.Emphasis.Primary }")
        box.inner.forceActiveFocus(Qt.TabFocusReason)
        verify(box.inner.visualFocus)
        waitForRendering(box)
        const image = grabImage(box)
        notches(image, 0, 0, box.inner.width, box.inner.height, ["tl", "tr", "bl", "br"])

        // The ring, 3 px in: along the top stair, not down a straight left side.
        compare(String(image.pixel(2 * s + 3, 3)), String(box.inner.kanteInk))
        compare(String(image.pixel(5, 5)), String(box.inner.kanteFill))
    }

    function test_theRunningLight() {
        const box = page("Item { id: inner; width: 100; height: 60; "
            + "KanteRunner { anchors.fill: parent; running: false; color: '#ff0000' } }")
        const image = grabImage(box)
        notches(image, 0, 0, 100, 60, ["tl"])
        compare(image.pixel(20, 0), "#ff0000")
    }

    function test_theToastLifeLine() {
        KanteStyle.motion = true
        const box = page("KanteToast { id: inner; width: 280; title: 'Fertig'; text: 'Ja'; life: 600000 }")
        box.inner.show()
        wait(700)
        const toast = box.inner
        const image = grabImage(box)
        compare(String(image.pixel(toast.x + 20, toast.y + toast.height - 1)), String(toast.tone))
        notches(image, toast.x, toast.y, toast.width, toast.height, ["bl", "br"])
    }

    function test_theCompactHintBar() {
        const box = page("KanteHintCard { id: inner; width: 280; compact: true; titleText: 'Tipp'; text: 'Ja' }")
        const card = box.inner
        const image = grabImage(box)
        compare(String(image.pixel(0, card.height / 2)), String(card.tone))
        notches(image, 0, 0, card.width, card.height, ["tl", "bl"])
    }

    function test_thePageMarker() {
        const s = KanteStyle.cornerStep
        const box = page("KantePageBar { id: inner; width: 300; model: ['Eins', 'Zwei'] }")
        const marker = findChild(box.inner, "kantePageMarker")
        const at = marker.parent.mapToItem(box, 0, 0)
        const image = grabImage(box)
        const focus = String(KanteStyle.focusColor)
        compare(String(image.pixel(at.x + 2 * s + 1, at.y)), focus)
        verify(String(image.pixel(at.x, at.y)) !== focus, "left notch")
        verify(String(image.pixel(at.x + marker.parent.width - 1, at.y)) !== focus, "right notch")
    }

    function test_insetOutlineRunsParallel() {
        const s = KanteStyle.cornerStep
        const points = KanteOutline.points(100, 60, 3, 16, 0, KanteOutline.Stepped.All)
        compare(points[0], Qt.point(3, 3 + 2 * s))
        compare(points[4], Qt.point(3 + 2 * s, 3))
    }

    // Controls that are square with Cut: corner pixels of `inner` (or of its item `part`).
    function test_boxes_data() {
        return [
            { tag: "textField", source: "KanteTextField { id: inner; width: 200 }" },
            { tag: "textArea", source: "KanteTextArea { id: inner; width: 200 }" },
            { tag: "comboBox", source: "KanteComboBox { id: inner; width: 200; model: ['Eins'] }" },
            { tag: "spinBox", source: "KanteSpinBox { id: inner; width: 200 }" },
            { tag: "dateField", source: "KanteDateField { id: inner; width: 200 }", part: "field" },
            { tag: "tagPicker", source: "KanteTagPicker { id: inner; width: 200 }" },
            { tag: "segmented first", source: "KanteSegmented { id: inner; model: ['Eins', 'Zwei'] }" },
            { tag: "segmented last", source: "KanteSegmented { id: inner; model: ['Eins', 'Zwei']; currentIndex: 1 }" },
            { tag: "message", source: "KanteMessage { id: inner; width: 280; text: 'Ja' }", bar: "left" },
            { tag: "own message", source: "KanteMessage { id: inner; width: 280; from: KanteMessage.From.Own; text: 'Ja' }" },
            { tag: "chip", source: "KanteChip { id: inner; text: 'Laut'; checkable: true }" },
            { tag: "checked chip", source: "KanteChip { id: inner; text: 'Laut'; checkable: true; checked: true }" },
            { tag: "steps", source: "KanteSteps { id: inner; width: 280; model: ['Eins'] }", part: "step" },
            { tag: "vertical steps", source: "KanteSteps { id: inner; width: 280; orientation: Qt.Vertical; model: ['Eins'] }" },
            { tag: "callout", source: "KanteCallout { id: inner; width: 280; text: 'Ja' }", cut: "topRight" }
        ]
    }

    // The pixels at the four corners of `item`, and the size of `inner`.
    function cornersOf(box, d) {
        waitForRendering(box)
        let item = box.inner
        if (d.part === "field") {
            item = findType(box.inner, "KanteTextField")
        }
        if (d.part === "step") {
            item = findChild(box.inner, "step0")
        }
        const at = item.mapToItem(box, 0, 0)
        const own = item === box.inner && d.tag.indexOf("message") >= 0
        const left = at.x + (own ? item.children[0].x : 0)
        const image = grabImage(box)
        const right = at.x + item.width - 1, bottom = at.y + item.height - 1
        return { size: [box.inner.implicitWidth, box.inner.implicitHeight, box.inner.width, box.inner.height],
                 pixels: [[left, at.y], [right, at.y], [left, bottom], [right, bottom]]
                     .map(p => String(image.pixel(p[0], p[1]))) }
    }

    function findType(item, name) {
        if (String(item).indexOf(name) === 0) {
            return item
        }
        for (const child of item.children) {
            const found = findType(child, name)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_boxes(d) {
        const box = page(d.source)
        KanteStyle.corners = KanteStyle.Corners.Cut
        const cut = cornersOf(box, d)
        KanteStyle.corners = KanteStyle.Corners.Stepped
        const stepped = cornersOf(box, d)

        // Cut: square, but for the callout's slant at the top right.
        cut.pixels.forEach((c, i) => verify(d.cut && i === 1 ? c === ground : c !== ground, "cut corner " + i + ": " + c))
        stepped.pixels.forEach((c, i) => compare(c, ground, "stepped corner " + i))
        compare(stepped.size, cut.size)
    }

    function test_systemBoxesStaySquare() {
        KanteStyle.kind = KanteStyle.Kind.System
        const box = page("KanteSegmented { id: inner; model: ['Eins', 'Zwei'] }")
        verify(cornersOf(box, { tag: "" }).pixels.every(c => c !== ground))
    }

    function test_theEndSegmentFillFollowsTheStairs() {
        const s = KanteStyle.cornerStep
        const box = page("KanteSegmented { id: inner; model: ['Eins', 'Zwei'] }")
        const image = grabImage(box)
        compare(String(image.pixel(2 * s + 1, 1)), String(KanteStyle.accentColor))
        compare(String(image.pixel(1, 2 * s + 1)), String(KanteStyle.accentColor))
        // The frame's own stair stays in its colour.
        const frame = String(image.pixel(0, 2 * s + 1))
        verify(frame !== String(KanteStyle.accentColor) && frame !== ground, frame)
        verify(String(image.pixel(1, 1)) !== String(KanteStyle.accentColor))
    }

    function test_theSideBarEndsBetweenTheStairs() {
        const s = KanteStyle.cornerStep
        const box = page("KanteMessage { id: inner; width: 280; text: 'Ja' }")
        const image = grabImage(box)
        compare(String(image.pixel(0, 2 * s)), String(KanteStyle.infoColor))
        compare(String(image.pixel(0, box.inner.height - 2 * s - 1)), String(KanteStyle.infoColor))
        verify(String(image.pixel(s, s)) !== String(KanteStyle.infoColor))
    }
}

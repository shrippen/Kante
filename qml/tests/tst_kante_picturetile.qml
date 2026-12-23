import QtQuick
import QtTest
import Kante

/** KantePictureTile: a framed picture with words below, selectable. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KantePictureTile"
    width: 400
    height: 500
    visible: true
    when: windowShown

    readonly property color ground: "#ffffff"
    readonly property color picture: "#0000ff"
    readonly property color frame: "#ff0000"
    readonly property int border: KanteStyle.unit(4)
    readonly property int pad: KanteStyle.unit(8)

    Component {
        id: box
        Rectangle {
            property alias tile: tile
            width: 300
            height: tile.height + 40
            color: "#ffffff"
            KantePictureTile {
                id: tile
                x: 20
                y: 20
                width: 216
                tone: "#ff0000"
                title: "An der Konbini"
                meta: "N5-04 · You are here"
                Rectangle { objectName: "picture"; anchors.fill: parent; color: "#0000ff" }
            }
        }
    }

    SignalSpy { id: clicked; signalName: "clicked" }
    SignalSpy { id: doubleClicked; signalName: "doubleClicked" }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }

    function cleanup() {
        KanteStyle.corners = KanteStyle.Corners.Cut
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function make() {
        const page = createTemporaryObject(box, tc)
        waitForRendering(page)
        clicked.target = page.tile
        doubleClicked.target = page.tile
        clicked.clear()
        doubleClicked.clear()
        return page
    }

    function named(item, name) {
        if (item.objectName === name) {
            return item
        }
        for (let i = 0; i < item.children.length; i++) {
            const found = named(item.children[i], name)
            if (found) {
                return found
            }
        }
        return null
    }

    function part(tile, name) {
        const found = named(tile, name)
        verify(found !== null, name)
        return found
    }

    // The pixel at (x, y) of the picture's frame, as a colour name.
    function framePixel(page, x, y) {
        const at = part(page.tile, "pictureFrame").mapToItem(page, 0, 0)
        return String(grabImage(page).pixel(at.x + x, at.y + y))
    }

    function test_thePictureIsTwoToOneInsideTheFrame() {
        const tile = make().tile
        const pic = part(tile, "picture")
        compare(pic.width, 216 - 2 * pad - 2 * border)
        compare(pic.height, Math.round(pic.width / 2))
        tile.aspect = 1
        tryCompare(pic, "height", pic.width)
    }

    function test_theWordsStandBelowAtThePicturesLeftEdge() {
        const tile = make().tile
        const shot = part(tile, "pictureFrame")
        const title = part(tile, "title")
        const meta = part(tile, "meta")
        const at = shot.mapToItem(tile, 0, 0)
        compare(title.mapToItem(tile, 0, 0).x, at.x)
        compare(meta.mapToItem(tile, 0, 0).x, at.x)
        verify(title.mapToItem(tile, 0, 0).y >= at.y + shot.height)
        verify(meta.mapToItem(tile, 0, 0).y >= title.mapToItem(tile, 0, 0).y + title.height)
        compare(tile.implicitHeight, meta.mapToItem(tile, 0, 0).y + meta.height + pad)
    }

    function test_aLongTitleWrapsAndTheTileGrows() {
        const tile = make().tile
        const before = tile.implicitHeight
        tile.title = "Beim Gemüsehändler an der Ecke nach dem Preis fragen"
        tryVerify(() => part(tile, "title").lineCount > 1)
        // The column lays out with the next frame.
        tryVerify(() => tile.implicitHeight > before)
    }

    function test_stretchedTheWordsStayAtTheTop() {
        const tile = make().tile
        const title = part(tile, "title")
        const y = title.mapToItem(tile, 0, 0).y
        tile.height = tile.implicitHeight + 80
        waitForRendering(tile)
        compare(title.mapToItem(tile, 0, 0).y, y)
    }

    function test_theCornersOfTheFrame_data() {
        return [{ tag: "Stepped", corners: "Stepped", kind: "Kante" },
                { tag: "Cut", corners: "Cut", kind: "Kante" },
                { tag: "System", corners: "Stepped", kind: "System" }]
    }

    function test_theCornersOfTheFrame(d) {
        KanteStyle.kind = KanteStyle.Kind[d.kind]
        KanteStyle.corners = KanteStyle.Corners[d.corners]
        const page = make()
        const shot = part(page.tile, "pictureFrame")
        const w = shot.width, h = shot.height
        const white = String(ground), red = String(frame)
        const topRight = d.tag === "System" ? red : white
        const others = d.tag === "Stepped" ? white : red

        compare(framePixel(page, w - 2, 1), topRight)
        compare(framePixel(page, 1, 1), others)
        compare(framePixel(page, 1, h - 2), others)
        compare(framePixel(page, w - 2, h - 2), others)
        // The frame's sides, and the picture inside them.
        compare(framePixel(page, Math.floor(w / 2), 1), red)
        compare(framePixel(page, 1, Math.floor(h / 2)), red)
        compare(framePixel(page, Math.floor(w / 2), Math.floor(h / 2)), String(picture))
    }

    // Outside the frame's outline there is only ground: the picture fills no notch and no cut.
    function test_noPictureOutsideTheOutline_data() {
        return [{ tag: "Stepped", corners: "Stepped" }, { tag: "Cut", corners: "Cut" }]
    }

    function test_noPictureOutsideTheOutline(d) {
        KanteStyle.corners = KanteStyle.Corners[d.corners]
        const page = make()
        const shot = part(page.tile, "pictureFrame")
        const at = shot.mapToItem(page, 0, 0)
        const image = grabImage(page)
        const size = 3 * border
        for (let dx = 0; dx < size; dx++) {
            for (let dy = 0; dy < size; dy++) {
                const corners = [[dx, dy], [shot.width - 1 - dx, dy], [dx, shot.height - 1 - dy],
                                 [shot.width - 1 - dx, shot.height - 1 - dy]]
                for (const c of corners) {
                    const color = image.pixel(at.x + c[0], at.y + c[1])
                    // Picture pixels may only lie inside the 4 px frame.
                    const inside = c[0] >= border && c[0] < shot.width - border
                        && c[1] >= border && c[1] < shot.height - border
                    verify(inside || !Qt.colorEqual(color, picture), "picture at " + c)
                }
            }
        }
    }

    // The default tone is translucent: at a corner the frame looks as on its sides.
    function test_theDefaultFrameHidesThePictureAtTheCorners_data() {
        return [{ tag: "Stepped", corners: "Stepped", at: border + 1 }, { tag: "Cut", corners: "Cut", at: border + 1 }]
    }

    function test_theDefaultFrameHidesThePictureAtTheCorners(d) {
        KanteStyle.corners = KanteStyle.Corners[d.corners]
        const page = make()
        page.color = KanteStyle.backgroundColor
        page.tile.tone = KanteStyle.frameColor
        const shot = part(page.tile, "pictureFrame")
        waitForRendering(page)
        const side = framePixel(page, Math.floor(shot.width / 2), 1)
        compare(framePixel(page, shot.width - 1 - d.at, d.at), side)
    }

    function test_theInnerFocusFrameKeepsOffTheWords() {
        KanteStyle.corners = KanteStyle.Corners.Stepped
        const tile = make().tile
        tile.selected = true
        tile.forceActiveFocus(Qt.TabFocusReason)
        const ring = part(tile, "innerRing")
        // A stair of two steps reaches one step plus the band into both directions at once.
        const reach = ring.x + KanteStyle.cornerStep + ring.thickness
        verify(reach <= pad, reach + " into " + pad)
    }

    function test_theBadgeShowsOnlyWithText() {
        const tile = make().tile
        const badge = part(tile, "badge")
        verify(!badge.visible)
        tile.badge = "2 fällig"
        verify(badge.visible)
        const shot = part(tile, "pictureFrame")
        const at = badge.mapToItem(shot, 0, 0)
        verify(at.x + badge.width <= shot.width - border)
        verify(at.y >= border)
    }

    function test_dimmedPutsAScrimOverThePictureAndMutesTheTitle() {
        const tile = make().tile
        const scrim = part(tile, "scrim")
        const title = part(tile, "title")
        verify(!scrim.visible)
        compare(title.color, KanteStyle.strongTextColor)
        tile.dimmed = true
        verify(scrim.visible)
        compare(title.color, KanteStyle.mutedTextColor)
    }

    function test_theSelectionFrame() {
        const page = make()
        const tile = page.tile
        const ring = part(tile, "ring")
        verify(!ring.visible)
        tile.selected = true
        verify(ring.visible)
        compare(ring.color, KanteStyle.mutedTextColor)
        tile.selected = false
        tile.forceActiveFocus(Qt.TabFocusReason)
        verify(ring.visible)
        compare(ring.color, KanteStyle.focusColor)
    }

    // Tabbing along, the learner still sees which one is chosen.
    function test_focusDoesNotHideTheSelection() {
        const tile = make().tile
        tile.selected = true
        tile.forceActiveFocus(Qt.TabFocusReason)
        const ring = part(tile, "ring")
        const inner = part(tile, "innerRing")
        compare(ring.color, KanteStyle.mutedTextColor)
        verify(inner.visible)
        compare(inner.color, KanteStyle.focusColor)
        const shot = part(tile, "pictureFrame").mapToItem(tile, 0, 0)
        verify(inner.mapToItem(tile, 0, 0).x + inner.thickness <= shot.x, "clear of the picture")
        tile.selected = false
        verify(!inner.visible)
    }

    function test_hoverShowsAFrame() {
        const tile = make().tile
        const ring = part(tile, "ring")
        mouseMove(tile, tile.width / 2, 20)
        tryCompare(ring, "visible", true)
        compare(ring.color, KanteStyle.frameColor)
        mouseMove(tc, tc.width - 1, tc.height - 1)
        tryCompare(ring, "visible", false)
    }

    function test_aLongBadgeStaysOnThePicture() {
        const tile = make().tile
        tile.width = 160
        tile.badge = "12 Wiederholungen fällig"
        waitForRendering(tile)
        tryVerify(() => part(tile, "pictureFrame").width < 160)
        const badge = part(tile, "badge")
        const shot = part(tile, "pictureFrame")
        tryVerify(() => badge.mapToItem(shot, 0, 0).x >= border)
        verify(badge.mapToItem(shot, 0, 0).x + badge.width <= shot.width - border)
        verify(badgeText(tile).truncated)
    }

    function test_keysAndMouseClickWithoutSelecting_data() {
        return [{ tag: "Space", key: Qt.Key_Space }, { tag: "Return", key: Qt.Key_Return },
                { tag: "Enter", key: Qt.Key_Enter }]
    }

    function test_keysAndMouseClickWithoutSelecting(d) {
        const tile = make().tile
        tile.forceActiveFocus(Qt.TabFocusReason)
        keyClick(d.key)
        tryCompare(clicked, "count", 1)
        verify(!tile.selected)
    }

    function test_aDoubleClick() {
        const tile = make().tile
        mouseDoubleClickSequence(tile, tile.width / 2, 20)
        compare(doubleClicked.count, 1)
        verify(clicked.count >= 1)
        verify(!tile.selected)
    }

    // A house of Kaiwa's way: Enter on the selected one also confirms, by a handler of the app's own.
    function test_anAppsOwnReturnHandlerRunsToo() {
        const page = createTemporaryQmlObject("import QtQuick; import Kante; "
            + "KantePictureTile { property int confirmed: 0; width: 200; title: 'a'; "
            + "onClicked: selected = true; Keys.onReturnPressed: if (selected) confirmed++ }", tc)
        page.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Return)
        tryCompare(page, "selected", true)
        compare(page.confirmed, 0)
        keyClick(Qt.Key_Return)
        compare(page.confirmed, 1)
    }

    function test_oneReading() {
        const tile = make().tile
        compare(tile.Accessible.role, Accessible.Button)
        compare(tile.Accessible.name, "An der Konbini, N5-04 · You are here")
        tile.badge = "2 fällig"
        compare(tile.Accessible.name, "An der Konbini, N5-04 · You are here, 2 fällig")
        tile.reading = "N5-04, An der Konbini"
        compare(tile.Accessible.name, "N5-04, An der Konbini")
        verify(tile.Accessible.selectable)
        verify(!tile.Accessible.selected)
        tile.selected = true
        verify(tile.Accessible.selected)
        verify(part(tile, "title").Accessible.ignored)
        verify(part(tile, "meta").Accessible.ignored)
        verify(badgeText(tile).Accessible.ignored, "the badge is in the reading already")
    }

    function badgeText(tile) {
        return allTexts(part(tile, "badge")).find(t => t.text === KanteStyle.caps(tile.badge, t.font))
    }

    function allTexts(item) {
        const own = item instanceof Text ? [item] : []
        return own.concat(...Array.from(item.children).map(allTexts))
    }

    function test_aDisabledTileIsNotPressed() {
        const tile = make().tile
        tile.enabled = false
        tile.Accessible.pressAction()
        compare(clicked.count, 0)
    }
}

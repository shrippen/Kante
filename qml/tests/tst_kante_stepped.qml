import QtQuick
import QtTest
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

    function test_insetOutlineRunsParallel() {
        const s = KanteStyle.cornerStep
        const points = KanteOutline.points(100, 60, 3, 16, 0, KanteOutline.Stepped.All)
        compare(points[0], Qt.point(3, 3 + 2 * s))
        compare(points[4], Qt.point(3 + 2 * s, 3))
    }
}

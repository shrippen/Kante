import QtQuick
import QtQuick.Layouts
import QtTest
import Kante

/**
 * KanteOptionTile.media: items shown above the name and hint, which keep the tile's label
 * styling; without media the tile is as before.
 */
TestCase {
    id: tc
    name: "KanteOptionTileMedia"
    width: 400
    height: 400
    when: windowShown

    Component {
        id: plain
        KanteOptionTile { width: 160; text: "Video"; hint: "File" }
    }
    Component {
        id: withMedia
        KanteOptionTile {
            width: 160
            text: "+4,5 EV"
            hint: "2 % ausgebrannt"
            media: [
                Rectangle { objectName: "pic1"; Layout.fillWidth: true; Layout.preferredHeight: 40; color: "red" },
                Rectangle { objectName: "pic2"; Layout.fillWidth: true; Layout.preferredHeight: 40; color: "blue" }
            ]
        }
    }

    Component {
        id: lateMedia
        KanteOptionTile {
            id: lateTile
            property real picHeight: 0
            width: 160
            text: "+4,5 EV"
            // As a picture that loads after the tile is made: no height at first.
            media: Rectangle { objectName: "late"; Layout.fillWidth: true; implicitHeight: lateTile.picHeight }
        }
    }

    // findChild follows the QObject tree; the slot's items hang in the visual tree.
    function itemNamed(item, name) {
        if (item.objectName === name) {
            return item
        }
        for (let i = 0; i < item.children.length; i++) {
            const found = itemNamed(item.children[i], name)
            if (found) {
                return found
            }
        }
        return null
    }

    function labelNamed(item, str) {
        const kids = item.contentItem.children
        for (let i = 0; i < kids.length; i++) {
            if (kids[i].text === str) {
                return kids[i]
            }
        }
        return null
    }

    function test_withoutMediaUnchanged() {
        const t = createTemporaryObject(plain, tc.Window.contentItem)
        compare(t.media.length, 0)
        // The empty slot is hidden: no extra gap, the tile keeps its minimum height.
        compare(t.implicitHeight, Math.max(84, t.implicitContentHeight + t.topPadding + t.bottomPadding))
        compare(t.implicitHeight, 84)
    }

    function test_mediaAboveLabelWithKanteFont() {
        const t = createTemporaryObject(withMedia, tc.Window.contentItem)
        const pic = itemNamed(t, "pic1")
        const pic2 = itemNamed(t, "pic2")
        verify(pic !== null && pic2 !== null)
        verify(pic.visible)

        const label = labelNamed(t, "+4,5 EV")
        verify(label !== null)
        compare(label.font.weight, Font.DemiBold)

        const top = pic.mapToItem(t, 0, 0).y
        const labelTop = label.mapToItem(t, 0, 0).y
        verify(top < labelTop, "media sits above the label")
        verify(pic2.mapToItem(t, 0, 0).y > top)
        compare(t.Accessible.name, "+4,5 EV")
    }

    function test_mediaThatGetsItsHeightLaterShows() {
        const t = createTemporaryObject(lateMedia, tc.Window.contentItem)
        compare(t.implicitHeight, 84)
        t.picHeight = 60
        const pic = itemNamed(t, "late")
        tryVerify(() => pic.visible && pic.height === 60)
        verify(t.implicitHeight > 84, "the tile grows with its media")
    }
}

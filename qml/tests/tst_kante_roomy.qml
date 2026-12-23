import QtQuick
import QtTest
import Kante

/** Nothing sticks out or is cut: a row is as high as what stands in it, a switch's label wraps. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteRoomy"
    width: 400
    height: 300
    visible: true
    when: windowShown

    readonly property int tall: 70

    Component {
        id: trailingRow
        KanteListRow { width: 300; text: "Row"; trailing: Rectangle { width: 40; height: tc.tall } }
    }
    Component {
        id: markerRow
        KanteListRow { width: 300; text: "Row"; Rectangle { width: 40; height: tc.tall } }
    }
    Component {
        id: stackedRow
        KanteListRow {
            width: 260
            minTextWidth: 200
            text: "Row"
            Rectangle { objectName: "mark"; width: 40; height: 70 }
            trailing: Rectangle { objectName: "end"; width: 80; height: 40 }
        }
    }
    Component { id: plainRow; KanteListRow { width: 300; text: "Row" } }
    Component { id: switches; KanteSwitch { text: "Keep the screen on while practising with a video" } }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function test_a_row_holds_its_items() {
        const plain = createTemporaryObject(plainRow, tc)
        compare(plain.implicitHeight, KanteStyle.heightMedium, "without items as before")
        for (const c of [trailingRow, markerRow]) {
            const row = createTemporaryObject(c, tc)
            tryVerify(() => row.implicitHeight >= tc.tall, 1000, "" + row.implicitHeight)
        }
    }

    // Under the texts the item starts below the marker, not below the shorter text.
    function test_a_stacked_row_holds_its_items() {
        const row = createTemporaryObject(stackedRow, tc)
        verify(row.stacked)
        row.height = Qt.binding(() => row.implicitHeight)
        const end = findChild(row, "end")
        tryVerify(() => end.mapToItem(row, 0, end.height).y <= row.height, 1000, "in the row: " + row.height)
        verify(findChild(row, "mark").mapToItem(row, 0, 0).y >= 0)
    }

    // One word wider than its room breaks instead of running out of the switch.
    function test_a_long_word_stays_inside() {
        const narrow = createTemporaryObject(switches, tc, { width: 160, text: "Bildschirmhelligkeitsanpassung" })
        const label = narrow.contentItem
        tryVerify(() => label.contentWidth <= label.width - label.leftPadding - label.rightPadding, 1000, "" + label.contentWidth)
    }

    function test_a_label_wraps_data() {
        return [{ tag: "Kante", kind: KanteStyle.Kind.Kante }, { tag: "Kante Light", kind: KanteStyle.Kind.KanteLight },
                { tag: "System", kind: KanteStyle.Kind.System }]
    }
    function test_a_label_wraps(row) {
        KanteStyle.kind = row.kind
        const wide = createTemporaryObject(switches, tc)
        const height = wide.implicitHeight
        verify(!wide.contentItem.truncated)
        compare(wide.contentItem.lineCount, 1, "one line where it fits")

        const narrow = createTemporaryObject(switches, tc, { width: 206 })
        tryVerify(() => narrow.contentItem.lineCount > 1, 1000, "wraps")
        verify(!narrow.contentItem.truncated, "not cut")
        tryVerify(() => narrow.implicitHeight > height, 1000, "and is higher")
        verify(narrow.contentItem.height >= narrow.contentItem.contentHeight)
    }
}

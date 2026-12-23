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

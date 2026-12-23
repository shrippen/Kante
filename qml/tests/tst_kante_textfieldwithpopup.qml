pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante

/**
 * KanteTextFieldWithPopup: the button opens or closes `popup`, Escape closes it and says so, and is left
 * to the parent while the popup is closed. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteTextFieldWithPopup"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Component {
        id: component
        Item {
            id: host
            property alias field: input
            property alias popup: card
            property int escapes: 0
            width: 200
            height: 40
            Keys.onEscapePressed: ++host.escapes
            KanteTextFieldWithPopup {
                id: input
                anchors.fill: parent
                popup: card
                onOpenByButton: card.open()
                onOpenByKey: card.open()
            }
            QQC2.Popup { id: card; width: 50; height: 50; closePolicy: QQC2.Popup.NoAutoClose }
        }
    }

    SignalSpy { id: dismissals; signalName: "dismissed" }

    function test_buttonAndEscape() {
        const s = createTemporaryObject(component, tc)
        verify(s)
        dismissals.target = s.field
        dismissals.clear()
        s.field.forceActiveFocus()

        keyClick(Qt.Key_Escape)
        compare(s.escapes, 1, "nothing to close: the parent gets it")
        compare(dismissals.count, 0)

        keyClick(Qt.Key_Down)
        tryVerify(() => s.popup.visible)
        keyClick(Qt.Key_Escape)
        tryVerify(() => !s.popup.visible)
        compare(s.escapes, 1)
        compare(dismissals.count, 1)

        mouseClick(s.field, s.field.width - 10, s.field.height / 2)
        tryVerify(() => s.popup.visible)
        mouseClick(s.field, s.field.width - 10, s.field.height / 2)
        tryVerify(() => !s.popup.visible)
    }
}

import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import "../Kante"

// The standard buttons of a dialog dressed by KanteDialogSkin act on the dialog.
TestCase {
    id: testCase
    name: "KanteDialogButtons"
    when: windowShown
    width: 500
    height: 400
    visible: true

    Component {
        id: dialogComponent
        QQC2.Dialog {
            id: dlg
            standardButtons: QQC2.Dialog.Save | QQC2.Dialog.Cancel | QQC2.Dialog.Apply | QQC2.Dialog.Reset
            QQC2.Label { text: "Name" }
            KanteDialogSkin { dialog: dlg }
        }
    }

    SignalSpy { id: spy }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function button(item, role) {
        if (item instanceof KanteButton && item.QQC2.DialogButtonBox.buttonRole === role) {
            return item
        }
        for (let i = 0; i < item.children.length; i++) {
            const found = button(item.children[i], role)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_button_acts_data() {
        return [
            { tag: "save", role: QQC2.DialogButtonBox.AcceptRole, signal: "accepted", closes: true },
            { tag: "cancel", role: QQC2.DialogButtonBox.RejectRole, signal: "rejected", closes: true },
            { tag: "apply", role: QQC2.DialogButtonBox.ApplyRole, signal: "applied", closes: false },
            { tag: "reset", role: QQC2.DialogButtonBox.ResetRole, signal: "reset", closes: false }
        ]
    }

    function test_button_acts(row) {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const dialog = createTemporaryObject(dialogComponent, testCase)
        spy.target = dialog
        spy.signalName = row.signal
        spy.clear()
        dialog.open()
        tryCompare(dialog, "opened", true)

        const pressed = button(dialog.footer, row.role)
        verify(pressed, "button")
        waitForRendering(pressed)
        mouseClick(pressed)
        compare(spy.count, 1)
        tryCompare(dialog, "visible", !row.closes)
    }
}

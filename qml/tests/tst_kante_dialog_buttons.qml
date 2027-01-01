import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import org.kde.kirigami as Kirigami
import "../Kante"

// The standard buttons of a dialog dressed by KanteDialogSkin act on the dialog,
// as Qt's own do in the System style.
TestCase {
    id: testCase
    name: "KanteDialogButtons"
    when: windowShown
    width: 900
    height: 400
    visible: true

    Component {
        id: dialogComponent
        QQC2.Dialog {
            id: dlg
            standardButtons: QQC2.Dialog.Save | QQC2.Dialog.Cancel | QQC2.Dialog.Apply
                | QQC2.Dialog.Reset | QQC2.Dialog.Discard | QQC2.Dialog.Help
            QQC2.Label { text: "Name" }
            KanteDialogSkin { dialog: dlg }
        }
    }

    Component {
        id: kirigamiComponent
        Kirigami.Dialog {
            id: kdlg
            standardButtons: Kirigami.Dialog.Save | Kirigami.Dialog.Cancel | Kirigami.Dialog.Discard
            QQC2.Label { text: "Name" }
            KanteDialogSkin { dialog: kdlg }
        }
    }

    SignalSpy { id: spy }
    SignalSpy { id: rejectedSpy; signalName: "rejected" }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function button(item, role) {
        if (item.clicked !== undefined && item.QQC2.DialogButtonBox.buttonRole === role) {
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
        const buttons = [
            { tag: "save", role: QQC2.DialogButtonBox.AcceptRole, signal: "accepted", closes: true },
            { tag: "cancel", role: QQC2.DialogButtonBox.RejectRole, signal: "rejected", closes: true, rejects: true },
            { tag: "apply", role: QQC2.DialogButtonBox.ApplyRole, signal: "applied", closes: false },
            { tag: "reset", role: QQC2.DialogButtonBox.ResetRole, signal: "reset", closes: false },
            { tag: "discard", role: QQC2.DialogButtonBox.DestructiveRole, signal: "discarded", closes: true },
            { tag: "help", role: QQC2.DialogButtonBox.HelpRole, signal: "helpRequested", closes: false }
        ]
        const rows = []
        for (const kind of [KanteStyle.Kind.System, KanteStyle.Kind.Kante]) {
            const style = kind === KanteStyle.Kind.System ? "system " : "kante "
            buttons.forEach(b => rows.push(Object.assign({}, b, { tag: style + b.tag, kind: kind })))
        }

        // Kirigami leaves a discarded dialog open.
        for (const kind of [KanteStyle.Kind.System, KanteStyle.Kind.Kante]) {
            rows.push({ tag: "kirigami discard " + kind, role: QQC2.DialogButtonBox.DestructiveRole,
                        signal: "discarded", closes: false, kind: kind, kirigami: true })
        }
        return rows
    }

    function test_button_acts(row) {
        KanteStyle.kind = row.kind
        const dialog = createTemporaryObject(row.kirigami ? kirigamiComponent : dialogComponent, testCase)
        spy.target = dialog
        spy.signalName = row.signal
        spy.clear()
        rejectedSpy.target = dialog
        rejectedSpy.clear()
        dialog.open()
        tryCompare(dialog, "opened", true)

        const pressed = button(dialog.footer, row.role)
        verify(pressed, "button")
        waitForRendering(pressed)
        mouseClick(pressed)
        compare(spy.count, 1)
        compare(rejectedSpy.count, row.rejects ? 1 : 0)
        // `opened` goes at once, `visible` after the exit transition.
        compare(dialog.opened, !row.closes)
        tryCompare(dialog, "visible", !row.closes)
    }
}

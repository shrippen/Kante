import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtTest
import org.kde.kirigami as Kirigami
import Kante

/**
 * Kante 1.70 and 1.71, from Mitori's dialogs: a KanteDialog of the content's size (Fit) measures its
 * content. The scope sat as a second child of the content, so the dialog's implicit content
 * size was 0 (Fit 0 wide, a text without contentHeight ran into the buttons). The dialog takes
 * its content size from the app's item now.
 * The scope stays in the content: a disabled item in an open dialog keeps Kante's colours (1.51).
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "Kante170"
    width: 400
    height: 300
    when: windowShown

    Component {
        id: dialogs
        KanteDialog {
            Label { text: "Hello" }
        }
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.preferDark = false
    }

    Component {
        id: disabledDialogs
        KanteDialog {
            property alias off: off
            Rectangle {
                id: off
                width: 40
                height: 20
                enabled: false
                property color ink: Kirigami.Theme.textColor
            }
        }
    }

    function test_disabledInDialogKeepsKante() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const dialog = createTemporaryObject(disabledDialogs, tc)
        dialog.open()
        tryVerify(() => dialog.opened)
        tryVerify(() => Qt.colorEqual(dialog.off.ink, KanteStyle.disabledTextColor), 2000,
                  "disabled text " + dialog.off.ink + ", not " + KanteStyle.disabledTextColor)
        dialog.close()
    }

    // A dialog with its own content item (a form as a layout): the layout's size, all of it.
    Component {
        id: formDialogs
        KanteDialog {
            contentItem: ColumnLayout {
                Label { text: "A" }
                Label { text: "A much longer line than the first one" }
                Label { text: "B" }
            }
        }
    }

    // Material's button box has a vertical padding of 2, which wins over `padding`: the buttons
    // stood on the dialog's lower edge (Klappe Companion on a phone).
    function test_buttonsKeepOffTheLowerEdge() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const dialog = createTemporaryObject(dialogs, tc, { standardButtons: Dialog.Ok, padding: 24 })
        dialog.footer.verticalPadding = 2
        compare(dialog.footer.bottomPadding, 24)
    }

    Component {
        id: startDialogs
        KanteDialog {
            padding: 24
            standardButtons: Dialog.Close
            footerStart: KanteButton { text: "Own" }
            Label { text: "Hello" }
        }
    }

    function test_ownButtonsStandBesideTheStandardOnes() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const dialog = createTemporaryObject(startDialogs, tc)
        dialog.footer.verticalPadding = 2
        dialog.open()
        tryVerify(() => dialog.opened)
        const middle = item => item.mapToItem(dialog.footer, 0, item.height / 2).y
        tryCompare(dialog.standardButton(Dialog.Close), "visible", true)
        fuzzyCompare(middle(dialog.footerStart[0]), middle(dialog.standardButton(Dialog.Close)), 1)
        dialog.close()
    }

    function test_fitMeasuresOwnContentItem() {
        const dialog = createTemporaryObject(formDialogs, tc)
        compare(dialog.contentWidth, dialog.contentItem.implicitWidth)
        tryCompare(dialog, "contentHeight", dialog.contentItem.implicitHeight)
    }

    function test_fitMeasuresContent() {
        const dialog = createTemporaryObject(dialogs, tc)
        verify(dialog.contentWidth > 0, "content width " + dialog.contentWidth)
        tryVerify(() => dialog.contentHeight > 0, 1000, "content height " + dialog.contentHeight)
    }
}

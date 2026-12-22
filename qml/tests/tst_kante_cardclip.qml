import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls as QQC2
import QtTest
import Kante

/**
 * From klang: a KanteCard (a Shape) inside a KanteScrollArea is clipped with it. A card that lies
 * below the visible area must not draw over what sits under the area.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteCardClip"
    width: 300
    height: 300
    visible: true
    when: windowShown

    Component {
        id: scene
        Rectangle {
            width: 200
            height: 300
            color: "white"
            KanteScrollArea {
                width: parent.width
                height: 100
                ColumnLayout {
                    width: parent.width
                    spacing: 0
                    Repeater {
                        model: 4
                        KanteCard {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 100
                            color: "red"
                            chamfer: 0
                        }
                    }
                }
            }
        }
    }

    function test_cardBelowAreaIsNotDrawn() {
        const host = createTemporaryObject(scene, tc)
        wait(100)
        const img = grabImage(host)

        // Inside the area the first card shows; below it only the white ground.
        compare(img.pixel(50, 50), Qt.rgba(1, 0, 0, 1))
        // Card 3 lies at y 200..300, completely outside the area (0..100).
        compare(img.pixel(50, 250), Qt.rgba(1, 1, 1, 1))
        compare(img.pixel(50, 150), Qt.rgba(1, 1, 1, 1))
    }

    Component {
        id: backdropWindow
        Window {
            width: 200
            height: 300
            color: "blue"
            visible: true
            KanteScrollArea {
                anchors.fill: parent
                Rectangle {
                    width: parent.width
                    height: 300
                    color: "transparent"
                    Text { text: "x"; color: "white"; font.underline: true }
                }
            }
        }
    }

    // Transparent content (here underlined text) shows what lies behind the area: a layer around
    // the scroll content rendered it black on the software renderer.
    function test_transparentContentShowsBackdrop() {
        const win = createTemporaryObject(backdropWindow, tc)
        wait(200)
        const img = grabImage(win.contentItem)
        compare(img.pixel(50, 50), Qt.rgba(0, 0, 1, 1))
    }

    Component {
        id: single
        KanteCard {
            width: 100
            height: 100
        }
    }

    // A hidden card (`visible: false`, also through a parent) keeps no layer, and has it again when
    // shown. Hidden ones held an image; Mitori's change of style warned about them (Kirigami's
    // Material theme read null while the window went).
    function test_hiddenCardHasNoLayer() {
        const card = createTemporaryObject(single, tc)
        const shape = Array.from(card.children).find(c => String(c).startsWith("QQuickShape"))
        verify(shape, "the card's shape")
        tryVerify(() => shape.layer.enabled === (shape.GraphicsInfo.api === GraphicsInfo.Software))
        card.visible = false
        compare(shape.layer.enabled, false)
        card.visible = true
        compare(shape.layer.enabled, shape.GraphicsInfo.api === GraphicsInfo.Software)
    }
}

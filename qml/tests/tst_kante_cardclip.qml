import QtQuick
import QtQuick.Layouts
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
}

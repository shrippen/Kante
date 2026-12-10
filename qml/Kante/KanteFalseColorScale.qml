pragma ComponentBehavior: Bound
import QtQuick
import "."

/**
 * The scale of a KanteFalseColor: five patches with their stops, the brightest on top, as beside a
 * monitor. The words are the app's.
 *
 *   labels    five texts from under to over, e.g. ["< −1", "−1", "±⅓", "+1", "> +1"]
 *   title     what the numbers are, e.g. "Blenden"; always set one
 */
Item {
    id: scale

    property var labels: ["< −1", "−1", "±⅓", "+1", "> +1"]
    property string title: ""

    implicitWidth: Math.max(KanteStyle.unit(72), heading.visible ? heading.implicitWidth : 0)
    implicitHeight: stack.implicitHeight
    Accessible.role: Accessible.Grouping
    Accessible.name: scale.title

    Column {
        id: stack

        width: parent.width

        KanteSectionLabel {
            id: heading

            visible: scale.title !== ""
            width: parent.width
            bottomPadding: KanteStyle.unit(4)
            text: scale.title
        }
        Repeater {
            model: 5

            Rectangle {
                required property int index
                readonly property int level: 4 - index

                objectName: "kanteFalseColorPatch"
                width: stack.width
                height: text.implicitHeight + 2 * KanteStyle.unit(3)
                color: KanteStyle.falseColor(level)

                Text {
                    id: text

                    anchors.centerIn: parent
                    text: scale.labels[parent.level] ?? ""
                    color: KanteStyle.falseColorInk
                    font: KanteStyle.monoFont(KanteStyle.defaultFont.pointSize, true)
                }
            }
        }
    }
}

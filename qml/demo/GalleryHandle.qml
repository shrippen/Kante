import QtQuick
import QtQuick.Layouts
import Kante

// The gallery's handles: a rectangle to pull and points over a picture; beside it a segmented control and a track timeline in little room.
RowLayout {
    spacing: KanteStyle.unit(24)

    Item {
        Layout.preferredWidth: KanteStyle.unit(240)
        Layout.preferredHeight: KanteStyle.unit(160)

        // A grey ramp stands for the photo.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: KanteStyle.exposureColor("darkGrey") }
                GradientStop { position: 1; color: KanteStyle.exposureColor("lightGrey") }
            }
        }
        Rectangle {
            id: area

            x: KanteStyle.unit(30)
            y: KanteStyle.unit(30)
            width: KanteStyle.unit(110)
            height: KanteStyle.unit(90)
            color: "transparent"
            border.width: KanteStyle.lineWidth
            border.color: KanteStyle.focusColor

            Repeater {
                model: 4
                delegate: KanteHandle {
                    required property int index
                    x: (index % 2) * area.width - width / 2
                    y: Math.floor(index / 2) * area.height - height / 2
                    selected: index === 3
                }
            }
        }
        Repeater {
            model: [{ x: 170, y: 40 }, { x: 205, y: 75 }, { x: 180, y: 125 }]
            delegate: KanteHandle {
                required property var modelData
                x: KanteStyle.unit(modelData.x) - width / 2
                y: KanteStyle.unit(modelData.y) - height / 2
            }
        }
    }
    ColumnLayout {
        spacing: KanteStyle.unit(12)

        KanteSegmented {
            Layout.preferredWidth: KanteStyle.unit(246)
            model: ["Kamera", "Punkte", "Fehler", "Abdeckung", "Zeitachse"]
            currentIndex: 2
        }
        KanteTrackTimeline {
            Layout.preferredWidth: KanteStyle.unit(320)
            rowToggle: false
            labelWidth: KanteStyle.unit(90)
            duration: 20
            position: 6
            accessibleName: "Aufnahmen"
            tracks: [{ name: "Kamera 1", label: "blue", segments: [{ from: 1, to: 9, text: "Fahrt" }] },
                     { name: "Kamera 2 (Kran)", label: "green", segments: [{ from: 5, to: 18, text: "Schwenk" }] }]
        }
    }
}

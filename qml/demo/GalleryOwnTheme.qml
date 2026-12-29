pragma ComponentBehavior: Bound
import QtQuick
import Kante

// The gallery's own palettes: one tile per accent, tones and brightness in turn, each painted with what makePalette gives.
Flow {
    spacing: KanteStyle.unit(10)

    Repeater {
        model: KanteStyle.accentNames.length * 2

        Rectangle {
            id: tile

            required property int index
            readonly property string accent: KanteStyle.accentNames[index % KanteStyle.accentNames.length]
            readonly property string tone: KanteStyle.toneNames[index % KanteStyle.toneNames.length]
            readonly property var p: KanteStyle.makePalette(
                index < KanteStyle.accentNames.length ? KanteStyle.Brightness.Dark : KanteStyle.Brightness.Light, accent, tone)

            width: KanteStyle.unit(140)
            height: column.implicitHeight + KanteStyle.unit(16)
            color: p.ground
            border.color: p.frame

            Column {
                id: column
                x: KanteStyle.unit(8)
                y: KanteStyle.unit(8)
                width: parent.width - 2 * x
                spacing: KanteStyle.unit(4)

                KanteText { text: tile.accent + " · " + tile.tone; color: tile.p.text }
                KanteText { text: "3:42"; color: tile.p.mutedText }
                KanteText { text: "Album"; color: tile.p.accentText }
                Rectangle {
                    width: parent.width
                    height: KanteStyle.heightSmall
                    color: tile.p.accent
                    KanteText { anchors.centerIn: parent; text: "Play"; color: tile.p.accentForeground }
                }
                Rectangle {
                    width: parent.width
                    height: KanteStyle.heightSmall
                    color: tile.p.selection
                    border.color: tile.p.focus
                    border.width: KanteStyle.lineWidth
                    KanteText { anchors.centerIn: parent; text: "Selected"; color: tile.p.text }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import Kante

// The gallery's false colour and waveform: a green wall lit too hot on the right and too dark in the corners.
RowLayout {
    id: demo

    readonly property int columns: 16
    readonly property int rows: 9
    readonly property var stops: Array.from({ length: columns * rows }, (_, i) => {
        const x = (i % columns + 0.5) / columns
        const y = (Math.floor(i / columns) + 0.5) / rows
        // Someone stands in front of the wall: not measured.
        if (Math.abs(x - 0.4) < 0.08 && y > 0.5) {
            return null
        }
        return 1.5 * Math.exp(-(Math.pow(x - 0.75, 2) / 0.03 + Math.pow(y - 0.3, 2) / 0.06)) - 2.6 * (Math.pow(x - 0.5, 2) + Math.pow(y - 0.5, 2)) + 0.2
    })

    spacing: KanteStyle.unit(24)

    // The same scale on its side, as a line under the picture.
    ColumnLayout {
        spacing: KanteStyle.unit(8)

        Rectangle {
            Layout.preferredWidth: KanteStyle.unit(400)
            Layout.preferredHeight: KanteStyle.unit(225)
            color: KantePalette.dark.revisionGreen

            KanteFalseColor {
                anchors.fill: parent
                values: demo.stops
                columns: demo.columns
                accessibleName: "Wand, Abweichung in Blenden"
                current: 40
            }
        }
        KanteFalseColorScale {
            Layout.fillWidth: true
            Layout.maximumWidth: KanteStyle.unit(400)
            title: "Blenden"
            orientation: Qt.Horizontal
        }
    }
    KanteFalseColorScale { title: "Blenden" }
    KanteWaveform {
        Layout.preferredWidth: KanteStyle.unit(400)
        Layout.preferredHeight: KanteStyle.unit(225)
        bandFrom: -1 / 3
        bandTo: 1 / 3
        yTitle: "Blenden gegen die Mitte der Wand"
        xTitle: "links bis rechts im Bild"
        model: Array.from({ length: demo.columns }, (_, c) => {
            const cells = demo.stops.filter((v, i) => i % demo.columns === c && v !== null).sort((a, b) => a - b)
            return { low: cells[0], mid: cells[Math.floor(cells.length / 2)], high: cells[cells.length - 1] }
        })
    }
}

import QtQuick
import QtQuick.Layouts
import Kante

// The gallery's camera monitor parts: a picture with false colour, frame lines and floating tools, next to a vectorscope, an RGB parade and page dots.
ColumnLayout {
    id: demo

    property int page: 0
    property bool falseOn: true
    property int monoChannel: 0
    property int lutStrength: 1
    readonly property var monoWeights: [[0.2126, 0.7152, 0.0722], [1, 0, 0], [0, 1, 0], [0, 0, 1]]
    // Not yellow: the frame guide's border is the accent colour.
    readonly property var bands: [
        { from: 0, to: 0.08, color: KanteStyle.falseColor(0), name: "unter 8 %" },
        { from: 0.4, to: 0.5, color: KanteStyle.falseColor(2), name: "40 bis 50 %" },
        { from: 0.92, to: 1, color: KanteStyle.falseColor(4), name: "über 92 %" }
    ]

    spacing: KanteStyle.unit(16)

    RowLayout {
        spacing: KanteStyle.unit(24)

        ColumnLayout {
            Layout.preferredWidth: KanteStyle.unit(400)
            spacing: KanteStyle.unit(8)

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: KanteStyle.unit(300)

            // A grey ramp stands for the live picture.
            Rectangle {
                id: picture

                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#000000" }
                    GradientStop { position: 1; color: "#ffffff" }
                }
            }
            KanteFalseColorLayer {
                anchors.fill: parent
                visible: demo.falseOn
                source: picture
                bands: demo.bands
            }
            KanteFrameGuide {
                anchors.fill: parent
                ratio: 2.39
                label: "2,39 : 1"
            }
            KanteOverlayButton {
                x: KanteStyle.unit(8)
                y: parent.height - height - KanteStyle.unit(8)
                text: "Falschfarbe"
                checkable: true
                checked: demo.falseOn
                onToggled: demo.falseOn = checked
            }
            KanteOverlayButton {
                x: KanteStyle.unit(140)
                y: parent.height - height - KanteStyle.unit(8)
                text: "Raster"
            }
        }
        KanteLegend {
            Layout.fillWidth: true
            visible: demo.falseOn
            model: demo.bands.map(b => ({ color: b.color, text: b.name }))
        }
        // The picture in black and white, from luma or one channel.
        RowLayout {
            Layout.fillWidth: true
            spacing: KanteStyle.unit(8)

            Item {
                Layout.preferredWidth: KanteStyle.unit(160)
                Layout.preferredHeight: KanteStyle.unit(90)

                Rectangle {
                    id: colorful

                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: KanteStyle.exposureColor("red") }
                        GradientStop { position: 0.5; color: KanteStyle.exposureColor("green") }
                        GradientStop { position: 1; color: KanteStyle.exposureColor("blue") }
                    }
                }
                KanteMonoLayer {
                    anchors.fill: parent
                    source: colorful
                    weights: demo.monoWeights[demo.monoChannel]
                }
            }
            KanteSegmented {
                model: ["Luma", "R", "G", "B"]
                currentIndex: demo.monoChannel
                onActivated: index => demo.monoChannel = index
            }
        }
        // The picture through a colour chain: sRGB to LogC3, without a LUT file; strength mixes it back.
        RowLayout {
            Layout.fillWidth: true
            spacing: KanteStyle.unit(8)

            Item {
                Layout.preferredWidth: KanteStyle.unit(160)
                Layout.preferredHeight: KanteStyle.unit(90)

                Rectangle {
                    id: ramp

                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: KanteStyle.exposureColor("darkGrey") }
                        GradientStop { position: 1; color: KanteStyle.exposureColor("lightGrey") }
                    }
                }
                KanteLutLayer {
                    anchors.fill: parent
                    source: ramp
                    encode: "logc3"
                    strength: demo.lutStrength
                }
            }
            KanteSegmented {
                model: ["Bild", "LogC3"]
                currentIndex: demo.lutStrength
                onActivated: index => demo.lutStrength = index
            }
        }
        // A camera template's legend, in the colours of the exposure scales.
        KanteFalseColorScale {
            Layout.preferredWidth: KanteStyle.unit(160)
            title: "Vorlage"
            entries: ["red", "orange", "yellow", "straw", "green", "teal", "blue", "purple"].map(n => ({ color: KanteStyle.exposureColor(n), text: n }))
        }
        }
        KanteVectorscope {
            Layout.preferredWidth: KanteStyle.unit(300)
            Layout.preferredHeight: KanteStyle.unit(300)
            skinLine: true
            targets: [{ name: "Wand", angle: 241, radius: 0.35, color: KanteStyle.scopeColor("G") }]
        }
        KanteVectorscope {
            Layout.preferredWidth: KanteStyle.unit(300)
            Layout.preferredHeight: KanteStyle.unit(300)
            gain: 2
            title: "Vektorskop 2×"
        }
    }
    RowLayout {
        spacing: KanteStyle.unit(24)

        KanteWaveform {
            Layout.preferredWidth: KanteStyle.unit(400)
            Layout.preferredHeight: KanteStyle.unit(225)
            panes: ["R", "G", "B"]
            groundOpacity: 0.6
            minValue: 0
            maxValue: 1
            ticks: [0, 0.5, 1]
            yTitle: "Pegel"
            xTitle: "Kanal, links bis rechts im Bild"
            model: Array.from({ length: 60 }, (_, c) => ({ low: 0.1 + 0.3 * (c % 20) / 20, mid: 0.4 + 0.2 * (c % 20) / 20, high: 0.8 }))
        }
        KantePageDots {
            count: 4
            currentIndex: demo.page
            names: ["Bild", "Wellenform", "Vektorskop", "Rahmen"]
            onActivated: index => demo.page = index
        }
    }
    GalleryHandle {}
}

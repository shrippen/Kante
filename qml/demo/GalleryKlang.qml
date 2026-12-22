import QtQuick
import QtQuick.Layouts
import Kante

/** Gallery section 1.87 (from klang): choice text, hatch, legend markers, hover tip, stage labels, canvas, card in a scroll area. */
ColumnLayout {
    Layout.fillWidth: true
    spacing: KanteStyle.unit(10)
    KanteHud { fullText: "// 1.87 · klang: schraffur, hover-tipp, wahltext, legende, canvas"; color: KanteStyle.accentTextColor }

    KanteChoiceText {
        Layout.preferredWidth: KanteStyle.unit(360)
        model: [{ text: "Es ist " }, { choices: ["früh", "spät"], index: 1 }, { text: ". Ich bin " },
                { choices: ["müde", "wach", "hungrig"] }, { text: " und möchte nach Hause gehen, weil der Tag lang war." }]
    }
    RowLayout {
        spacing: KanteStyle.unit(12)
        KanteHatch { Layout.preferredWidth: KanteStyle.unit(160); Layout.preferredHeight: KanteStyle.unit(14); framed: true }
        KanteHatch { Layout.preferredWidth: KanteStyle.unit(160); Layout.preferredHeight: KanteStyle.unit(14); color: KanteStyle.focusColor }
    }
    KanteLegend {
        Layout.preferredWidth: KanteStyle.unit(420)
        model: [{ color: KanteStyle.focusColor, text: "Punkt" },
                { color: KanteStyle.focusColor, text: "dein Bereich", marker: "ring" },
                { color: KanteStyle.focusColor, text: "Verlauf", marker: "line" },
                { text: "unbekannt", marker: "hatch" }]
    }
    RowLayout {
        spacing: KanteStyle.unit(12)
        Rectangle {
            id: tipBand
            Layout.preferredWidth: KanteStyle.unit(200)
            Layout.preferredHeight: KanteStyle.unit(40)
            color: KanteStyle.sunkenColor
            activeFocusOnTab: true
            Text { anchors.centerIn: parent; text: "Bass (Hover oder Tab)"; color: KanteStyle.mutedTextColor; font: KanteStyle.smallFont }
            KanteHoverTip { text: "Bass, 60 bis 250 Hz" }
        }
        Rectangle {
            Layout.preferredWidth: KanteStyle.unit(220)
            Layout.preferredHeight: KanteStyle.unit(40)
            color: KanteStyle.stageColor
            Row {
                anchors.centerIn: parent
                spacing: KanteStyle.unit(6)
                Repeater {
                    model: KanteStyle.labels
                    Rectangle { required property string modelData; width: KanteStyle.unit(24); height: KanteStyle.unit(14); color: KanteStyle.stageLabelColor(modelData) }
                }
            }
        }
        KanteCanvas {
            Layout.preferredWidth: KanteStyle.unit(80)
            Layout.preferredHeight: KanteStyle.unit(40)
            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = KanteStyle.focusColor
                ctx.fillRect(0, 0, width / 2, height)
                ctx.fillStyle = KanteStyle.accentColor
                ctx.fillRect(width / 2, 0, width / 2, height)
            }
        }
    }
    KanteScrollArea {
        Layout.preferredWidth: KanteStyle.unit(240)
        Layout.preferredHeight: KanteStyle.unit(80)
        ColumnLayout {
            width: parent.width
            spacing: KanteStyle.unit(6)
            Repeater {
                model: 4
                KanteCard { Layout.fillWidth: true; Layout.preferredHeight: KanteStyle.unit(50); barColor: KanteStyle.accentColor }
            }
        }
    }
}

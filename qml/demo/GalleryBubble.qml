import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import Kante

/** The gallery's speech bubbles (part of Gallery.qml): one per side, Japanese with furigana on the first. */
Flow {
    width: KanteStyle.unit(560)
    spacing: KanteStyle.unit(14)

    KanteSpeechBubble {
        width: KanteStyle.unit(260)
        KanteRubyText { Layout.fillWidth: true; Layout.preferredWidth: lineWidth(); markup: "{今日|きょう}は{何|なに}にしますか。" }
    }
    Repeater {
        model: [{ side: KanteSpeechBubble.Side.Right, text: "Zipfel rechts" },
                { side: KanteSpeechBubble.Side.Top, text: "Zipfel oben" },
                { side: KanteSpeechBubble.Side.Bottom, text: "Zipfel unten" }]
        delegate: KanteSpeechBubble {
            id: sample
            required property var modelData
            side: modelData.side
            QQC2.Label { text: sample.modelData.text; color: KanteStyle.textColor }
        }
    }
}

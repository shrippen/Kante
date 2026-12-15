import QtQuick
import Kante

// The gallery's camera monitor in landscape: the detent wheel and the gear on the left, the shutter on the right.
Rectangle {
    id: demo

    property string taken: ""

    width: KanteStyle.unit(640)
    height: KanteStyle.unit(300)
    color: KanteStyle.stageColor

    Rectangle {
        anchors.centerIn: parent
        width: KanteStyle.unit(400)
        height: parent.height
        color: KanteStyle.exposureColor("darkGrey")

        Text {
            anchors.centerIn: parent
            text: wheel.spoken[wheel.currentIndex] + demo.taken
            font: KanteStyle.defaultFont
            color: KanteStyle.stageTextColor
        }
    }
    KanteOverlayButton {
        x: KanteStyle.unit(8)
        y: KanteStyle.unit(8)
        text: "Einstellungen"
        sign: Component { KanteGear {} }
    }
    KanteDetentWheel {
        id: wheel

        x: KanteStyle.unit(8)
        y: KanteStyle.unit(64)
        width: KanteStyle.unit(84)
        names: ["IMG", "FLSCLR", "WVFRM", "VCTSCP", "B/W"]
        spoken: ["Bild", "Falschfarbe", "Wellenform", "Vektorskop", "Schwarzweiß"]
        currentIndex: 1
        onActivated: demo.taken = ""
    }
    KanteZoomWheel {
        id: zoom

        x: KanteStyle.unit(100)
        y: KanteStyle.unit(64)
        height: KanteStyle.unit(220)
        from: 18
        to: 135
        marks: [18, 25, 35, 50, 85, 135]
        value: 35
    }
    KanteShutterButton {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: KanteStyle.unit(16)
        text: "Aufnehmen"
        onClicked: demo.taken = ": aufgenommen"
    }
    KanteDetentWheel {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: KanteStyle.unit(8)
        width: KanteStyle.unit(240)
        orientation: Qt.Horizontal
        names: ["18", "25", "35", "50", "85", "135"]
        spoken: names.map(n => n + " mm")
        currentIndex: 3
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import Kante

/** Gallery section (part of Gallery.qml): page title, entrance, settle, pull to refresh. */
ColumnLayout {
    id: section

    /** The scrolling page around this section; it holds still while the pull demo is pressed. */
    property Flickable page: null

    Layout.fillWidth: true
    spacing: KanteStyle.unit(10)
    KanteHud { fullText: "// seitentitel, auftritt, einrasten, ziehen zum neuladen"; color: KanteStyle.accentTextColor }

    // The gallery is no Kirigami page: a stand-in with its title and title delegate.
    QtObject {
        id: demoPage
        property string title: "Einstellungen"
        property Component titleDelegate: QQC2.Label { text: demoPage.title }
    }
    KantePageTitle { page: demoPage }
    Loader { sourceComponent: demoPage.titleDelegate }

    RowLayout {
        spacing: KanteStyle.unit(10)
        Repeater {
            id: lamps
            model: ["Andon", "Kader", "Kimai"]
            KanteAppear {
                index: model.index
                KanteButton { text: modelData }
            }
        }
        KanteButton {
            text: "Nochmal"
            emphasis: KanteButton.Emphasis.Quiet
            onClicked: {
                for (let i = 0; i < lamps.count; i++) {
                    lamps.itemAt(i).replay()
                }
            }
        }
    }

    // Drag the tile and let go: it settles back into its place.
    Item {
        Layout.preferredWidth: KanteStyle.unit(320)
        Layout.preferredHeight: KanteStyle.unit(80)
        Rectangle {
            id: tile
            readonly property real home: KanteStyle.unit(8)
            x: home
            y: home
            width: KanteStyle.unit(120)
            height: KanteStyle.unit(48)
            color: KanteStyle.dataColor(0)
            QQC2.Label { anchors.centerIn: parent; text: "Ziehen"; color: KanteStyle.backgroundColor }
            MouseArea {
                anchors.fill: parent
                drag.target: tile
                onReleased: {
                    const fromX = tile.x
                    const fromY = tile.y
                    tile.x = tile.home
                    tile.y = tile.home
                    drop.settle(fromX, fromY)
                }
            }
        }
        KanteSettle { id: drop; target: tile }
    }

    Item {
        Layout.preferredWidth: KanteStyle.unit(320)
        Layout.preferredHeight: KanteStyle.unit(140)
        clip: true
        Flickable {
            id: news
            anchors.fill: parent
            contentWidth: width
            contentHeight: height
            flickableDirection: Flickable.VerticalFlick
            PointHandler { id: press }
            QQC2.Label { anchors.centerIn: parent; text: "Nach unten ziehen" }
        }
        KantePullToRefresh {
            anchors.fill: parent
            flickable: news
            busy: reload.running
            onRefreshRequested: reload.restart()
        }
        Timer { id: reload; interval: 1500 }

        // A page that scrolls takes a drag over from what lies on it.
        Binding { target: section.page; property: "interactive"; value: !press.active; when: section.page !== null }
    }
}

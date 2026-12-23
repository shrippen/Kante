import QtQuick
import Kante

/** The gallery's picture tiles (part of Gallery.qml): plain, selected with a badge, dimmed. */
Flow {
    width: KanteStyle.unit(700)
    spacing: KanteStyle.unit(14)

    Repeater {
        model: [{ title: "An der Konbini", meta: "N5-04 · Offen" },
                { title: "Im Zug", meta: "N5-05 · Du bist hier", badge: "2 fällig", selected: true },
                { title: "Beim Arzt in der Sprechstunde", meta: "N5-06 · Geschlossen", dimmed: true }]
        delegate: KantePictureTile {
            required property var modelData
            width: KanteStyle.unit(220)
            title: modelData.title
            meta: modelData.meta
            badge: modelData.badge || ""
            badgeState: KantePill.State.Review
            selected: modelData.selected || false
            dimmed: modelData.dimmed || false
            Rectangle { anchors.fill: parent; color: KanteStyle.sunkenColor }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import Kante

/** The gallery's corner switch (part of Gallery.qml): it turns the whole gallery's cuts into stairs. */
ColumnLayout {
    spacing: KanteStyle.unit(10)

    // One setting for the app (KanteStyle.corners), not one per component.
    KanteSwitch {
        text: "Stufenecken"
        checked: KanteStyle.corners === KanteStyle.Corners.Stepped
        onToggled: KanteStyle.corners = checked ? KanteStyle.Corners.Stepped : KanteStyle.Corners.Cut
    }
    RowLayout {
        spacing: KanteStyle.unit(10)
        KanteCard { Layout.preferredWidth: KanteStyle.unit(200); Layout.preferredHeight: KanteStyle.unit(80); barColor: KanteStyle.accentColor }
        KanteButton { text: "Hineingehen"; emphasis: KanteButton.Emphasis.Primary }
        KanteButton { text: "Post öffnen" }
    }
}

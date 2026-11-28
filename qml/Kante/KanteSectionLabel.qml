import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "."

/**
 * Section label (web: `.h-label`): the small heading over a group of fields, a tile's
 * caption, "Findings from checks". Kante and Kante Light: small mono capitals in the
 * muted text colour; System: the platform's small font, bold, in the text colour.
 * `rule` adds the thin line under it, as on the web. Capitals write ß as SS
 * (`KanteStyle.caps`); `text` and the screen reader name keep the original.
 */
Item {
    id: label

    property string text
    property bool rule: false
    property alias font: shown.font
    property alias color: shown.color
    property alias elide: shown.elide
    property alias horizontalAlignment: shown.horizontalAlignment
    property alias contentWidth: shown.contentWidth
    property alias contentHeight: shown.contentHeight
    property alias truncated: shown.truncated
    property real bottomPadding: rule ? KanteStyle.unit(6) : 0

    implicitWidth: shown.implicitWidth
    implicitHeight: shown.implicitHeight + bottomPadding
    opacity: KanteStyle.active ? 1 : 0.85

    Accessible.role: Accessible.StaticText
    Accessible.name: text

    QQC2.Label {
        id: shown
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        text: KanteStyle.caps(label.text, font)
        font: KanteStyle.active ? KanteStyle.labelFont() : Qt.font({ family: KanteStyle.smallFont.family, pointSize: KanteStyle.smallFont.pointSize, bold: true })
        color: KanteStyle.active ? KanteStyle.mutedTextColor : Kirigami.Theme.textColor
        elide: Text.ElideRight
    }

    Rectangle {
        visible: label.rule
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: KanteStyle.ruleColor
    }
}

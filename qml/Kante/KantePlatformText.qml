import QtQuick
import QtQuick.Controls.impl
import "."

/**
 * Keeps what the app's style draws of a control's text from being read as markup: the style
 * guesses the format, so a picture in the text would be loaded, and in a button it crashes the
 * app (Qt 6.12).
 *
 *   KantePlatformText { owner: button }
 *   KantePlatformText { owner: field; text: field.placeholderText }
 *
 * A button's label (IconLabel) has no format to set, its text is made harmless; any other label
 * that shows `text` gets the plain format. A contentItem of the app's own stays as it is.
 */
QtObject {
    id: guard

    required property Item owner
    property string text: owner.text

    readonly property IconLabel _iconLabel: owner.contentItem instanceof IconLabel ? owner.contentItem : null

    readonly property Binding _harmless: Binding {
        target: guard._iconLabel
        property: "text"
        value: KanteStyle.platformText(guard.text)
        when: guard._iconLabel !== null
    }
    // The format stays when the label shows another text for a moment, on its way to a new one.
    readonly property Binding _plain: Binding {
        target: KanteStyle.labelShowing(guard.owner, guard.text)
        property: "textFormat"
        value: Text.PlainText
        when: guard._iconLabel === null
        restoreMode: Binding.RestoreNone
    }
}

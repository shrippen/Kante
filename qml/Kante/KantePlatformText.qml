import QtQuick
import QtQuick.Controls.impl
import "."

/**
 * Keeps what the app's style draws of a control's text from being read as markup: the style
 * guesses the format, so a picture in the text would be loaded, and in a button it crashes the
 * app (Qt 6.12).
 *
 *   KantePlatformText { owner: button }
 *   KantePlatformText { owner: field }     guards the placeholder; what is typed is plain anyway
 *
 * A button's label (IconLabel) has no format to set, its text is made harmless; any other label
 * that shows `text` and leaves its format to a guess gets the plain one. A contentItem of the
 * app's own keeps a text of its own and a format it names.
 */
QtObject {
    id: guard

    required property Item owner
    property string text: owner.placeholderText !== undefined ? owner.placeholderText : owner.text

    readonly property Item _content: owner.contentItem ?? null
    // The style's own label of a button: told by its text, before the guard changes that.
    property IconLabel _iconLabel: null

    readonly property Binding _harmless: Binding {
        target: guard._iconLabel
        property: "text"
        value: KanteStyle.platformText(guard.text)
        when: guard._iconLabel !== null
    }

    Component.onCompleted: _find()
    on_ContentChanged: _find()
    // A style may build its label only once there is a text.
    onTextChanged: Qt.callLater(_find)

    function _find() {
        if (_content !== null && _content === _iconLabel) {
            return
        }
        _iconLabel = _content instanceof IconLabel && _content.text === text ? _content : null
        if (!(_content instanceof IconLabel)) {
            _makePlain(owner)
        }
    }

    function _makePlain(item) {
        if (item instanceof Text && item.text === text && item.textFormat === Text.AutoText) {
            item.textFormat = Text.PlainText
        }
        for (const child of item.children) {
            _makePlain(child)
        }
    }
}

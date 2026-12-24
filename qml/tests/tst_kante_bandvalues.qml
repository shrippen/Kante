import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/** KanteBandEditor: its fields show the language's decimal point and take both when typed. Run: tools/check-qml.sh. */
TestCase {
    id: tc
    name: "KanteBandValues"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component {
        id: component
        KanteBandEditor {
            width: 300
            max: 2000
            bands: [{ value: 2.5, color: "red" }, { value: 1200, color: "green" }]
            onEdited: changed => bands = changed
        }
    }

    function fields(editor) {
        return Parts.all(editor, c => c.inputMethodHints === Qt.ImhFormattedNumbersOnly && c.placeholderText !== undefined)
    }

    function test_shownValues() {
        const editor = createTemporaryObject(component, tc, { locale: Qt.locale("de_DE") })
        compare(fields(editor).map(f => f.text), ["2,5", "1200"])
        editor.locale = Qt.locale("en_US")
        compare(fields(editor).map(f => f.text), ["2.5", "1200"])
    }

    function test_typedValues_data() {
        return [
            { tag: "comma", typed: "7,25" },
            { tag: "point", typed: "7.25" }
        ]
    }
    function test_typedValues(data) {
        const editor = createTemporaryObject(component, tc, { locale: Qt.locale("de_DE") })
        const field = fields(editor)[0]
        field.forceActiveFocus()
        field.selectAll()
        for (const key of data.typed) {
            keyClick(key)
        }
        keyClick(Qt.Key_Return)
        compare(editor.bands[0].value, 7.25)
        compare(fields(editor)[0].text, "7,25")
    }
}

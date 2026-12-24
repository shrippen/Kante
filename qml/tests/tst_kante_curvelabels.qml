import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/** KanteCurveEditor: the labels of its axes in the language's number format. Run: tools/check-qml.sh. */
TestCase {
    id: tc
    name: "KanteCurveLabels"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component {
        id: component
        KanteCurveEditor { xMax: 10; yMax: 2000; xUnit: " V"; yUnit: " rpm" }
    }

    function texts(item) {
        return Parts.all(item, c => typeof c.text === "string" && c.text !== "").map(c => c.text)
    }

    function test_axisLabels_data() {
        return [
            { tag: "German", locale: "de_DE", quarter: "2,5 V" },
            { tag: "English", locale: "en_US", quarter: "2.5 V" }
        ]
    }
    function test_axisLabels(data) {
        const editor = createTemporaryObject(component, tc, { locale: Qt.locale(data.locale) })
        const shown = texts(editor)
        verify(shown.indexOf(data.quarter) >= 0, shown.join("|"))
        // whole numbers without a decimal, thousands ungrouped
        verify(shown.indexOf("5 V") >= 0, shown.join("|"))
        verify(shown.indexOf("2000 rpm") >= 0, shown.join("|"))
    }

    // The point that is moved, on screen and for screen readers: its value as given.
    function test_pointText() {
        const editor = createTemporaryObject(component, tc, { locale: Qt.locale("de_DE"), points: [{ x: 1.25, y: 800 }, { x: 9, y: 1500.5 }], current: 0 })
        const shown = texts(editor)
        verify(shown.indexOf("1,25 V  →  800 rpm") >= 0, shown.join("|"))
        const names = Parts.all(editor, c => c.Accessible.role === Accessible.Slider).map(c => c.Accessible.name)
        compare(names, ["1,25 V 800 rpm", "9 V 1500,5 rpm"])
    }
}

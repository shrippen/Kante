import QtQuick
import QtTest
import Kante

/** An app's words, set once at KanteStyle, reach every text built from them. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteNoteWords"

    readonly property var names: ["noteStateNames", "centsUnit", "techniqueNames", "techniqueResultNames", "partText"]
    readonly property string shown: KanteStyle.noteStateName("hit")
    property var before: ({})

    function init() {
        for (const n of names) {
            before[n] = KanteStyle[n]
        }
    }
    function cleanup() {
        for (const n of names) {
            KanteStyle[n] = before[n]
        }
    }

    function test_an_app_sets_its_words() {
        KanteStyle.noteStateNames = { pending: "to come", hit: "right" }
        KanteStyle.centsUnit = "cents"
        KanteStyle.techniqueNames = { slide: "Slide!" }
        KanteStyle.techniqueResultNames = { played: "played!" }
        KanteStyle.partText = "Part %1"

        compare(KanteStyle.noteStateName("hit"), "right")
        compare(shown, "right", "a binding follows")
        compare(KanteStyle.noteStateName("unknown"), "to come")
        compare(KanteStyle.centsText(12), "+12 cents")
        compare(KanteStyle.techniqueName("slide"), "Slide!")
        compare(KanteStyle.techniqueCountsText({ played: 3 }), "played! 3")
        compare(KanteStyle.partText.arg("B"), "Part B")
    }
}

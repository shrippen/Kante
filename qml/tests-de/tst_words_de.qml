import QtQuick
import QtTest
import "../Kante"

// The German words, as an app gets them with kante_de.qm loaded. Runs on its own, with
// `qmltestrunner -translation` (tools/check-qml.sh); without it the words are English.
TestCase {
    name: "KanteWordsGerman"

    Component { id: bulk; KanteBulkBar {} }
    Component { id: steps; KanteSteps {} }
    Component { id: staff; KanteBassStaff {} }
    Component { id: talk; KanteTalkButton {} }
    Component { id: dates; KanteDateField {} }

    function test_words() {
        compare(createTemporaryObject(bulk, this).clearText, "Aufheben")
        compare(createTemporaryObject(steps, this).stateNames.skipped, "übersprungen")
        compare(createTemporaryObject(talk, this).spaceHint, "Leertaste")
        compare(createTemporaryObject(dates, this).previousMonthText, "voriger Monat")
        compare(KanteStyle.noteStateName("late"), "Zu spät")
        compare(KanteStyle.partText, "Teil %1")
    }
    function test_note_names() {
        const s = createTemporaryObject(staff, this)
        compare(s.pitchName(35, 0), "H1")
        compare(s.pitchName(37, 7), "Cis2")
    }
}

import QtQuick
import QtQuick.Layouts
import Kante

/** The gallery's process steps (part of Gallery.qml). */
ColumnLayout {
    spacing: KanteStyle.unit(10)

    KanteSteps { model: ["Einlesen", "Erkennen", "Prüfen", "Übergeben"]; current: 2 }
    // A skipped step shows a dash, not the check (1.49).
    KanteSteps { model: ["Instrument", "Eingang", "Latenz", "Fertig"]; current: 3; skipped: [2] }
    KanteSteps { model: ["Name", "Herkunft", "Beruf"]; current: 0; reached: [1]; Component.onCompleted: celebrate(1, "すごい!", "Tanaka") }
    // Clickable steps, one failed (an error shows in shape and colour).
    KanteSteps { model: ["Einlesen", "Erkennen", "Prüfen", "Übergeben"]; current: 2; clickable: true; errors: [1] }
    // One below the other, for a narrow column: the labels wrap, all stay readable.
    KanteSteps {
        Layout.preferredWidth: KanteStyle.unit(260)
        orientation: Qt.Vertical
        model: ["Begrüßen", "Nach dem Weg zum Bahnhof fragen und dich für die Auskunft bedanken", "Verabschieden"]
        current: 1
    }
}

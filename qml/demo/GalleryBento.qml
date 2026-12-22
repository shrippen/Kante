import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import Kante

// The gallery's bento and thumb bar: a phone's start page whose tiles move, and a fixed one on four columns.
RowLayout {
    spacing: KanteStyle.unit(24)
    // A phone's start page: press and hold a tile to move it.
    ColumnLayout {
        Layout.preferredWidth: KanteStyle.unit(360)
        Layout.alignment: Qt.AlignTop
        spacing: KanteStyle.unit(8)
        KanteBento {
            Layout.fillWidth: true
            arrangeable: true
            onArranged: keys => order = keys
            KanteBentoTile { key: "vfx"; icon.name: "view-list-details"; text: "VFX-Datenblatt"; figure: "41"; unit: "Takes"; hint: "3 offen"; tier: KanteBentoTile.Tier.Check }
            KanteBentoTile { key: "finder"; icon.name: "camera-photo"; text: "Sucher"; figure: "9"; unit: "Shots heute" }
            KanteBentoTile { key: "recce"; icon.name: "mark-location"; text: "Begehung"; figure: "4"; unit: "Orte"; hint: "1 offen"; tier: KanteBentoTile.Tier.Check }
            KanteBentoTile { key: "light"; icon.name: "brightness-high"; text: "Licht"; figure: "84 %"; unit: "Wand"; hint: "gleichmäßig"; tier: KanteBentoTile.Tier.Good }
            KanteBentoTile { key: "day"; columnSpan: 2; icon.name: "view-calendar-day"; text: "Drehtag 3 von 5"; hint: "Szene 12 läuft · +7 min" }
        }
        KanteThumbBar {
            Layout.fillWidth: true
            startAction: QQC2.Action { text: "Foto" }
            mainAction: QQC2.Action { text: "Take" }
            endAction: QQC2.Action { text: "Notiz" }
        }
    }
    // Four columns, a big tile with its own content, one whose values are still to come.
    KanteBento {
        Layout.preferredWidth: KanteStyle.unit(700)
        Layout.alignment: Qt.AlignTop
        KanteBentoTile {
            key: "programme"; columnSpan: 2; rowSpan: 2; titleOnTop: true; stretch: true
            glyph: "技"; text: "Programm"; subtitle: "Aikido"; figure: "42"; unit: "von 96 sicher"
            Item { Layout.fillHeight: true }
            KanteProgressBar { Layout.fillWidth: true; value: 0.44 }
        }
        KanteBentoTile {
            key: "today"; columnSpan: 2; glyph: "稽"; text: "Heute üben"; figure: "10"; unit: "8 unsicher · 2 neu"
            corner: KanteButton { text: "Training starten"; emphasis: KanteButton.Emphasis.Primary }
        }
        KanteBentoTile { key: "exam"; glyph: "試"; text: "Prüfung"; hint: "in 14 Tagen" }
        KanteBentoTile { key: "stats"; glyph: "記"; text: "Statistik"; filled: false }
    }
}

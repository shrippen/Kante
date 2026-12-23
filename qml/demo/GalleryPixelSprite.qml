import QtQuick
import Kante

/** The gallery's pixel sprites (part of Gallery.qml): a lantern lit and dark, a letter. */
Row {
    id: sprites

    readonly property var lantern: ["..ff..", ".gggg.", "gggggg", "gggggg", ".gggg.", "..ff.."]
    readonly property var letter: ["pppppppp", "pp....pp", "p.p..p.p", "p..pp..p", "pppppppp"]

    spacing: KanteStyle.unit(14)

    KantePixelSprite {
        rows: sprites.lantern
        colors: ({ f: KanteStyle.frameColor, g: KanteStyle.accentColor })
        dot: KanteStyle.unit(6)
        reading: "Laterne, brennt"
    }
    KantePixelSprite {
        rows: sprites.lantern
        colors: ({ f: KanteStyle.frameColor, g: KanteStyle.sunkenColor })
        dot: KanteStyle.unit(6)
        reading: "Laterne, aus"
    }
    KantePixelSprite {
        rows: sprites.letter
        colors: ({ p: KanteStyle.textColor })
        dot: KanteStyle.unit(6)
    }
}

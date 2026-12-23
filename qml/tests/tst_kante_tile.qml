import QtQuick
import QtTest
import Kante

// `KanteTile`: a picture nobody judges, what a screen reader hears, its height in a grid.
TestCase {
    id: tc

    name: "KanteTile"
    width: 400
    height: 400
    when: windowShown

    Component {
        id: goodTileComponent
        KanteTile { name: "Nextcloud"; figure: "OK"; width: 180 }
    }

    Component {
        id: plainTileComponent
        KanteTile { name: "Burghof"; figure: "50 mm"; tier: KanteTile.Tier.None; width: 180 }
    }

    // A picture nobody judges: no green bar, and the tile says what it shows.
    function test_tileWithoutATier() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const plain = createTemporaryObject(plainTileComponent, tc)
        verify(Qt.colorEqual(plain.tone, KanteStyle.mutedTextColor))
        const good = createTemporaryObject(goodTileComponent, tc)
        verify(Qt.colorEqual(good.tone, KanteStyle.positiveTextColor))
        verify(Qt.colorEqual(findChild(plain, "kanteTileCard").barColor, KanteStyle.frameColor))
        verify(Qt.colorEqual(findChild(good, "kanteTileCard").barColor, KanteStyle.positiveTextColor))
        compare(plain.Accessible.name, "Burghof, 50 mm")
        compare(plain.Accessible.role, Accessible.Button)
    }

    Component {
        id: wideTileComponent
        KanteTile { name: "Burghof"; width: 360 }
    }

    // A tile stretched by a grid is as high as its stage then is, so the caption stays under it.
    function test_tileHeightFollowsItsWidth() {
        const tile = createTemporaryObject(wideTileComponent, tc)
        compare(tile.implicitHeight, 360 / 1.5 + KanteStyle.unit(34))
    }

    // Qt sends the press action to a disabled item too.
    function test_aDisabledTileIsNotPressed() {
        const tile = createTemporaryObject(goodTileComponent, tc, { enabled: false })
        let presses = 0
        tile.clicked.connect(() => presses++)
        tile.Accessible.pressAction()
        compare(presses, 0)
    }
}

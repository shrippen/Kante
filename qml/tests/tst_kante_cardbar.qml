import QtQuick
import QtTest
import Kante

/** KanteCard: the accent bar of a card without a cut corner. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteCardBar"
    width: 200
    height: 100
    visible: true
    when: windowShown

    // A card without a cut corner (System): the bar ends with the card.
    Component {
        id: barCard
        Rectangle {
            width: 120
            height: 60
            color: "white"
            KanteCard { width: 100; height: 60; chamfer: 0; color: "white"; barColor: "#ff0000" }
        }
    }

    function test_barEndsWithTheCard() {
        const image = grabImage(createTemporaryObject(barCard, tc))
        compare(image.pixel(90, 1), "#ff0000")
        for (let y = 0; y < 5; y++) {
            compare(image.pixel(102, y), "#ffffff", "beside the card, y " + y)
        }
    }
}

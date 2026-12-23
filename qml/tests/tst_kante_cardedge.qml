import QtQuick
import QtTest
import Kante

/**
 * The accent bar of a card runs on down the cut corner, and the stripe of a list row stands at a
 * row under the pointer. Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteCardEdge"
    width: 300; height: 200
    visible: true
    when: windowShown

    Component {
        id: ground
        Rectangle {
            width: 160; height: 90
            color: "blue"
            property alias card: inner
            KanteCard { id: inner; width: 100; height: 60; chamfer: 20; color: "white"; barColor: "#ff0000" }
        }
    }
    Component { id: rowPart; KanteListRow { width: 200; text: "Row" } }

    property int kindBefore
    function init() {
        kindBefore = KanteStyle.kind
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() { KanteStyle.kind = kindBefore }

    function test_barFollowsTheCut() {
        const g = createTemporaryObject(ground, tc)
        const bar = g.card.barHeight
        const image = grabImage(g)

        // Halfway down the cut, half the bar's height inside the diagonal, then well past it.
        const middle = 90
        const inside = Math.round(bar * Math.SQRT2 / 2)
        verify(image.red(middle, 10 + inside) > 200 && image.green(middle, 10 + inside) < 90, "the bar runs down the cut")
        verify(image.green(middle, 10 + Math.ceil(bar * Math.SQRT2) + 2) > 200, "below the bar lies the card")
        verify(image.blue(97, 5) > 200 && image.red(97, 5) < 60, "the cut stays open")
    }

    function test_mirrored() {
        const g = createTemporaryObject(ground, tc)
        g.card.mirrored = true
        const image = grabImage(g)
        const inside = Math.round(g.card.barHeight * Math.SQRT2 / 2)
        verify(image.red(10, 10 + inside) > 200 && image.green(10, 10 + inside) < 90, "the bar runs down the mirrored cut")
    }

    function test_stripeUnderThePointer() {
        const row = createTemporaryObject(rowPart, tc)
        const stripe = findChild(row, "listRowStripe")
        compare(stripe.height, 0)
        mouseMove(row, 50, 10)
        tryCompare(stripe, "height", row.height)
        mouseMove(tc, 280, 190)
        tryCompare(stripe, "height", 0)
        row.selected = true
        compare(stripe.height, row.height)
    }

    // System looks like a plain Kirigami view: hover is the tint only.
    function test_noStripeOnHoverInSystem() {
        KanteStyle.kind = KanteStyle.Kind.System
        const row = createTemporaryObject(rowPart, tc)
        const stripe = findChild(row, "listRowStripe")
        mouseMove(row, 50, 10)
        wait(50)
        compare(stripe.height, 0)
        row.selected = true
        compare(stripe.height, row.height)
        mouseMove(tc, 280, 190)
    }
}

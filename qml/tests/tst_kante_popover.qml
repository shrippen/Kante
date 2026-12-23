pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * KantePopover.openAt: below the item, above without room below, inside the window.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KantePopover"
    width: 600
    height: 500
    visible: true
    when: windowShown

    Component {
        id: component
        Item {
            property alias popover: card
            property alias button: anchor
            width: 40
            height: 30
            Item { id: anchor; anchors.fill: parent }
            KantePopover {
                id: card
                Rectangle { width: 200; height: 120 }
            }
        }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function open(x, y, scale) {
        const o = createTemporaryObject(component, tc, { x: x, y: y, scale: scale === undefined ? 1 : scale })
        verify(o)
        o.popover.openAt(o.button)
        tryVerify(() => o.popover.opened)
        return o
    }

    // The card's place in the window.
    function cardAt(o) {
        return o.popover.background.mapToItem(null, 0, 0)
    }

    function test_below() {
        const o = open(50, 40)
        compare(cardAt(o).x, 50)
        compare(cardAt(o).y, 40 + 30 + KanteStyle.unit(2))
        o.popover.close()
    }

    function test_aboveAndShifted() {
        const o = open(tc.width - 50, tc.height - 40)
        compare(cardAt(o).x, tc.width - KanteStyle.unit(4) - o.popover.width)
        compare(cardAt(o).y, tc.height - 40 - KanteStyle.unit(2) - o.popover.height)
        compare(o.popover.pointerSide, "")
        o.popover.close()
    }

    // A scaled item: the card still starts at the item's corner in the window.
    function test_scaledItem() {
        const o = open(100, 100, 2)
        const p = o.button.mapToItem(null, 0, 0)
        fuzzyCompare(cardAt(o).x, p.x, 1)
        fuzzyCompare(o.popover.y, (30 + KanteStyle.unit(2)) / 2, 1)
        o.popover.close()
    }
}

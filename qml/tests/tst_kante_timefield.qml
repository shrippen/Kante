pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * KanteTimeField as a field with a popup: the button and the room for it, the popup below or above
 * the field, Down and Escape. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteTimeField"
    width: 600
    height: 500
    visible: true
    when: windowShown

    Component { id: component; KanteTimeField { width: 120; twelveHour: false } }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function make(x, y) {
        const f = createTemporaryObject(component, tc, { x: x, y: y })
        verify(f)
        wait(20)
        return f
    }

    function find(item, test) {
        if (test(item)) {
            return item
        }
        for (const child of item.children) {
            const hit = find(child, test)
            if (hit) {
                return hit
            }
        }
        return null
    }

    function test_buttonAndRoom() {
        const f = make(10, 10)
        const input = find(f, i => i.rightPadding !== undefined && i.placeholderText !== undefined && i.invalid !== undefined && i !== f)
        const button = find(f, i => i.fillChecked !== undefined)
        const size = Math.max(KanteStyle.unit(20), input.height - KanteStyle.unit(4))
        compare(input.height, f.height)
        compare(button.width, size)
        compare(button.height, size)
        compare(input.rightPadding, size + KanteStyle.unit(6))
        const at = button.mapToItem(f, 0, 0)
        compare(at.x, f.width - size - KanteStyle.unit(2))
        fuzzyCompare(at.y, (f.height - size) / 2, 0.5)
        compare(button.Accessible.name, f.placeholderText)

        mouseClick(button)
        tryVerify(() => f.popupOpen)
        mouseClick(button)
        tryVerify(() => !f.popupOpen)
    }

    function test_keys() {
        const f = make(10, 10)
        f.forceActiveFocus()
        keyClick(Qt.Key_Down)
        tryVerify(() => f.popupOpen)
        keyClick(Qt.Key_Escape)
        tryVerify(() => !f.popupOpen)
    }

    function test_below() {
        const f = make(10, 10)
        f.open()
        const popup = findChild(f, "popup")
        tryVerify(() => popup.opened)
        compare(popup.x, 0)
        compare(popup.y, f.height + KanteStyle.unit(2))
    }

    function test_aboveAtTheCorner() {
        const f = make(tc.width - 125, tc.height - 40)
        f.open()
        const popup = findChild(f, "popup")
        tryVerify(() => popup.opened && popup.height > 100)
        verify(popup.place.above)
        compare(popup.y, -popup.implicitHeight - KanteStyle.unit(2))
        compare(popup.x, tc.width - KanteStyle.unit(4) - popup.width - f.x)
    }

    function test_forcedSide() {
        const f = make(10, tc.height - 40)
        f.popupAbove = false
        f.open()
        const popup = findChild(f, "popup")
        tryVerify(() => popup.opened)
        compare(popup.y, f.height + KanteStyle.unit(2))
    }
}

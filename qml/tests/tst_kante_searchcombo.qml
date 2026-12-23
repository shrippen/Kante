pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * KanteSearchCombo as a field with a popup: the button and the room for it, the list below or above
 * the field, Down, Escape and Backspace. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteSearchCombo"
    width: 600
    height: 500
    visible: true
    when: windowShown

    Component { id: component; KanteSearchCombo { width: 220; model: ["Ahorn", "Birke", "Buche"] } }
    SignalSpy { id: backspaces; signalName: "backspaceOnEmpty" }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function make(x, y) {
        const c = createTemporaryObject(component, tc, { x: x, y: y })
        verify(c)
        wait(20)
        return c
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
        const c = make(10, 10)
        const input = find(c, i => i.cursorPosition !== undefined)
        const button = find(c, i => i.fillChecked !== undefined)
        const size = Math.max(KanteStyle.unit(20), input.height - KanteStyle.unit(4))
        compare(button.width, size)
        compare(button.height, size)
        compare(input.rightPadding, size + KanteStyle.unit(6))
        compare(button.mapToItem(c, 0, 0).x, c.width - size - KanteStyle.unit(2))

        mouseClick(button)
        tryVerify(() => c.popupOpen)
        verify(input.activeFocus)
        mouseClick(button)
        tryVerify(() => !c.popupOpen)
    }

    function test_keys() {
        const c = make(10, 10)
        backspaces.target = c
        backspaces.clear()
        c.currentIndex = 1
        c.forceActiveFocus()
        keyClick(Qt.Key_Down)
        tryVerify(() => c.popupOpen)
        compare(c.highlighted, 1)
        keyClick(Qt.Key_Down)
        compare(c.highlighted, 2)
        keyClick(Qt.Key_Up)
        compare(c.highlighted, 1)
        keyClick(Qt.Key_Escape)
        tryVerify(() => !c.popupOpen)

        keyClick("a")
        tryVerify(() => c.popupOpen && c.filtering)
        keyClick(Qt.Key_Escape)
        tryVerify(() => !c.popupOpen)
        verify(!c.filtering)
        compare(c.editText, "Birke")

        compare(backspaces.count, 0)
        c.currentIndex = -1
        keyClick(Qt.Key_Backspace)
        compare(backspaces.count, 1)
    }

    function test_listSide() {
        const c = make(10, 10)
        c.openList()
        const popup = findChild(c, "popup")
        tryVerify(() => popup.opened)
        compare(popup.x, 0)
        compare(popup.y, c.height + KanteStyle.unit(2))
        compare(popup.width, c.width)
        c.close()

        const low = make(tc.width - 100, tc.height - 40)
        low.openList()
        const up = findChild(low, "popup")
        tryVerify(() => up.opened)
        verify(up.place.above)
        compare(up.y, -up.height - KanteStyle.unit(2))
        compare(up.x, tc.width - KanteStyle.unit(4) - up.width - low.x)
    }
}

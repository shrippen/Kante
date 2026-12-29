import QtQuick
import QtTest
import Kante

/**
 * The wheel over a combo or spin box scrolls the page; the keyboard still steps them.
 * The desktop's style turns both by the wheel unless told: tools/check-qml.sh runs this under it.
 */
Item {
    id: root
    width: 300
    height: 200

    Component {
        id: combo
        KanteComboBox { width: 200; model: ["one", "two", "three"]; currentIndex: 1 }
    }
    Component {
        id: spin
        KanteSpinBox { width: 200; from: 0; to: 10; value: 5; editable: true }
    }
    // A page higher than its view, with the box at its top.
    Component {
        id: page
        KanteScrollArea {
            width: 300
            height: 200
            Item { objectName: "content"; width: 200; height: 2000 }
        }
    }

    TestCase {
        name: "KanteWheel"
        when: windowShown

        function make(component, parent) {
            KanteStyle.kind = KanteStyle.Kind.Kante
            const item = createTemporaryObject(component, parent || root)
            verify(item)
            waitForRendering(item)
            return item
        }
        // One notch down over the box: the page goes on, the box keeps its value.
        function wheel(component, name, value) {
            const area = createTemporaryObject(page, root)
            const item = make(component, findChild(area, "content"))
            tryVerify(() => area.scrollable)
            mouseWheel(item, item.width / 2, item.height / 2, 0, -120)
            tryVerify(() => area.contentY > 0, 2000, "the page stayed")
            compare(item[name], value)
        }

        function test_theWheelLeavesTheComboBox() {
            wheel(combo, "currentIndex", 1)
        }
        function test_theWheelLeavesTheSpinBox() {
            wheel(spin, "value", 5)
        }

        function test_theKeysStillStepTheComboBox() {
            const box = make(combo)
            box.forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(box.currentIndex, 2)
            keyClick(Qt.Key_Up)
            compare(box.currentIndex, 1)
        }
        function test_theKeysStillStepTheSpinBox() {
            const box = make(spin)
            box.forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(box.value, 6)
            keyClick(Qt.Key_Down)
            compare(box.value, 5)
        }
    }
}

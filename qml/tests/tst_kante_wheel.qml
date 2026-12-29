import QtQuick
import QtTest
import Kante

/**
 * The wheel over a combo or spin box belongs to the page; the keyboard still steps them.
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

    TestCase {
        name: "KanteWheel"
        when: windowShown

        function make(component) {
            KanteStyle.kind = KanteStyle.Kind.Kante
            const item = createTemporaryObject(component, root)
            verify(item)
            waitForRendering(item)
            return item
        }
        function wheel(item) {
            for (const step of [-120, -120, 120, 120, 120]) {
                mouseWheel(item, item.width / 2, item.height / 2, 0, step)
                compare(item.currentIndex !== undefined ? item.currentIndex : item.value,
                        item.currentIndex !== undefined ? 1 : 5)
            }
        }

        function test_theWheelLeavesTheComboBox() {
            wheel(make(combo))
        }
        function test_theWheelLeavesTheSpinBox() {
            wheel(make(spin))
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

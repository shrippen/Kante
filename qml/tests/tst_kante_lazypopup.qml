import QtQuick
import QtTest
import Kante

/**
 * KanteDateField, KanteTimeField: the popup's content is built on the first open, not with the
 * field. A closed date field built its month grid (10.3 ms a field, offscreen; now 1.2 ms), a
 * closed time field its 36 cells (4.9 ms, now 1.2 ms). Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteLazyPopup"
    width: 600
    height: 500
    visible: true
    when: windowShown

    Component { id: dateComponent; KanteDateField { x: 10; y: 10; width: 200 } }
    Component { id: timeComponent; KanteTimeField { x: 10; y: 10; width: 200 } }

    function content(field) {
        const popup = findChild(field, "popup")
        verify(popup !== null, "popup found")
        return findChild(popup, "popupContent")
    }

    function test_builtOnFirstOpen_data() {
        return [{ tag: "date", component: dateComponent }, { tag: "time", component: timeComponent }]
    }

    function test_builtOnFirstOpen(data) {
        const f = createTemporaryObject(data.component, tc)
        const loader = content(f)
        verify(loader !== null, "the content sits in a Loader")
        compare(loader.item, null, "nothing built while closed")

        f.open()
        tryVerify(() => f.popupOpen)
        verify(loader.item !== null, "built on open")
        f.close()
        tryVerify(() => !f.popupOpen)
        verify(loader.item !== null, "kept for the next open")
    }
}

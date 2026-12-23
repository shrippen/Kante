import QtQuick
import QtTest
import Kante
import "../demo" as Demo
import "Parts.js" as Parts

/**
 * KantePullToRefresh as the gallery shows it: pulling the demo's content down reloads it, and the
 * gallery around it, which scrolls too, stays where it is.
 */
TestCase {
    id: tc
    name: "KantePullToRefresh"
    width: 600
    height: 500
    visible: true
    when: windowShown

    Flickable {
        id: outer
        anchors.fill: parent
        contentWidth: width
        contentHeight: part.implicitHeight + 800
        Demo.GalleryPageMotion { id: part; width: outer.width; page: outer }
    }

    function test_pullInTheGallery() {
        const pull = Parts.first(part, c => c.pullDistance !== undefined)
        verify(pull)
        const x = pull.width / 2
        const from = 20

        mousePress(pull.parent, x, from)
        for (let y = from; y <= from + 240; y += 8) {
            mouseMove(pull.parent, x, y)
        }
        verify(pull.armed, "pulled " + pull.pullDistance + " of " + pull.threshold)
        compare(outer.contentY, 0)
        mouseRelease(pull.parent, x, from + 240)

        verify(pull.refreshing)
        verify(pull.busy, "the demo reloads")
        tryVerify(() => !pull.refreshing, 5000)
        verify(outer.interactive, "the gallery scrolls again")
    }
}

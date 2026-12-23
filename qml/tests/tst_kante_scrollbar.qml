pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * KanteScrollBar: upright it reports what the user wants (drag, page, grab) and moves nothing,
 * flat with `sideways` it scrolls that Flickable; the handle shows the share in view.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteScrollBar"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Component {
        id: upright
        KanteScrollBar {
            width: 10
            height: 200
            viewHeight: 100
            contentHeight: 400
        }
    }

    Component {
        id: flat
        Item {
            width: 200
            height: 60
            property alias view: flick
            property alias bar: scrollBar
            Flickable {
                id: flick
                width: 200
                height: 40
                contentWidth: 800
                contentHeight: 40
                interactive: false
            }
            KanteScrollBar {
                id: scrollBar
                y: 40
                width: 200
                height: 10
                sideways: flick
            }
        }
    }

    SignalSpy { id: drags; signalName: "dragTo" }
    SignalSpy { id: pages; signalName: "page" }
    SignalSpy { id: grabs; signalName: "grabbed" }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function watch(bar) {
        for (const spy of [drags, pages, grabs]) {
            spy.target = bar
            spy.clear()
        }
    }

    function make(component) {
        const item = createTemporaryObject(component, tc)
        verify(item)
        wait(20)
        return item
    }

    function test_uprightOnlyReports() {
        const bar = make(upright)
        watch(bar)
        const handle = findChild(bar, "kanteScrollHandle")
        compare(handle.height, 50)
        compare(handle.y, 0)

        mouseClick(bar, 5, 190)
        compare(pages.count, 1)
        compare(pages.signalArguments[0][0], 1)
        compare(bar.position, 0, "the owner moves")

        mousePress(bar, 5, 10)
        compare(grabs.count, 1)
        mouseMove(bar, 5, 40)
        mouseRelease(bar, 5, 40)
        compare(drags.signalArguments[0][0], 60)
        compare(bar.position, 0)

        bar.position = 300
        compare(handle.y, 150)
        mouseClick(bar, 5, 10)
        compare(pages.signalArguments[1][0], -1)
        compare(bar.position, 300)
    }

    function test_flatScrollsBothWays() {
        const s = make(flat)
        watch(s.bar)
        const handle = findChild(s.bar, "kanteScrollHandle")
        compare(handle.width, 50)

        mouseClick(s.bar, 190, 5)
        compare(pages.signalArguments[0][0], 1)
        compare(s.view.contentX, 180, "a page is 90 % of the view")
        mouseClick(s.bar, 195, 5)
        compare(s.view.contentX, 360)
        mouseClick(s.bar, 1, 5)
        compare(s.view.contentX, 180)

        mousePress(s.bar, handle.x + 2, 5)
        compare(grabs.count, 1)
        mouseMove(s.bar, 1000, 5)
        compare(s.view.contentX, 600, "stops at the end")
        mouseMove(s.bar, -100, 5)
        compare(s.view.contentX, 0)
        mouseRelease(s.bar, -100, 5)
        compare(drags.count, 2)
    }
}

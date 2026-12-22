import QtQuick
import QtTest
import QtQuick.Controls as QQC2
import Kante

/** KanteSteps.reached and celebrate, KanteBanner.slim. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteStepCheer"
    width: 600
    height: 400
    visible: true
    when: windowShown

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    Component {
        id: stepsComponent
        KanteSteps {
            width: 600
            model: ["Name", "Origin", "Job"]
            current: 0
        }
    }
    Component { id: spyComponent; SignalSpy { } }

    // Unused, the steps are as before: as high as their first step, no card, nothing reached.
    function test_unusedChangesNothing() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const s = createTemporaryObject(stepsComponent, tc)
        compare(s.implicitHeight, findChild(s, "step0").height)
        compare(s.cheer, "")
        compare(s.reached.length, 0)
        const names = [0, 1, 2].map(i => findChild(s, "step" + i).Accessible.name)
        compare(names[0], "Schritt 1 von 3: Name, aktuell")
        compare(names[1], "Schritt 2 von 3: Origin, offen")
    }

    // A banner without slim keeps its stripes and shows no link.
    function test_plainBannerUnchanged() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const b = createTemporaryObject(bannerComponent, tc, { linkText: "x" })
        verify(!b.slim)
        verify(!findChild(b, "bannerLink").visible)
        verify(b.implicitHeight > KanteStyle.unit(40))
    }

    // The card is laid over: the steps keep their height during a cheer (nothing below moves).
    function test_cheerTakesNoRoom() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const s = createTemporaryObject(stepsComponent, tc, { cheerTime: 300 })
        const before = s.implicitHeight
        s.celebrate(1, "Sugoi!", "Tanaka")
        compare(s.implicitHeight, before)
        compare(s.height, before)
        tryCompare(s, "cheer", "", 2000)
    }

    function onOverlay(item) {
        for (let p = item; p; p = p.parent) {
            if (p === QQC2.Overlay.overlay) {
                return true
            }
        }
        return false
    }

    Component {
        id: laterSibling
        Column {
            width: 600
            property alias steps: inner
            KanteSteps { id: inner; width: 600; model: ["Name", "Origin"]; current: 0 }
            Rectangle { width: 600; height: 200; color: "red" }
        }
    }
    Component {
        id: clipped
        Flickable {
            width: 600
            height: 80
            clip: true
            property alias steps: inner
            contentHeight: 400
            KanteSteps { id: inner; width: 600; model: ["Name", "Origin"]; current: 0 }
        }
    }

    // The card is a popup on the window's overlay: over a later sibling, and not cut by a
    // clipping Flickable.
    function test_cardIsOverTheLaterSiblingAndNotClipped() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        for (const comp of [laterSibling, clipped]) {
            const host = createTemporaryObject(comp, tc)
            host.steps.celebrate(0, "Sugoi!", "Tanaka")
            const card = findChild(host.steps, "cheerCard")
            tryVerify(() => card.visible, 1000)
            verify(onOverlay(card.contentItem), "card is on the overlay")
            verify(card.contentItem.height > 0)
            // Its place is under the steps, outside the clipping parent's 80 px.
            const at = card.contentItem.mapToItem(host, 0, 0)
            verify(at.y >= host.steps.height - 1, "under the steps: " + at.y)
            compare(host.steps.implicitHeight, findChild(host.steps, "step0").height)
        }
    }

    // Steps at the window's right edge: the card is pushed back inside the window, not cut.
    function test_cardStaysInTheWindow() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const s = createTemporaryObject(stepsComponent, tc, { x: tc.width - 80, width: 80 })
        s.celebrate(0, "Sugoi! Sugoi! Sugoi!", "Tanaka")
        const card = findChild(s, "cheerCard")
        tryVerify(() => card.visible, 1000)
        const at = card.contentItem.mapToItem(null, 0, 0)
        verify(at.x + card.contentItem.width <= tc.Window.width + 0.5,
               "right edge " + (at.x + card.contentItem.width) + " > " + tc.Window.width)
    }

    // A reached step that is also the current one says both.
    function test_reachedCurrentSaysBoth() {
        const s = createTemporaryObject(stepsComponent, tc, { reached: [0] })
        compare(findChild(s, "step0").Accessible.name, "Schritt 1 von 3: Name, aktuell, erledigt")
    }

    // A step later in the list is done while an earlier one is open, and is heard as done.
    function test_reachedOutOfOrder() {
        const s = createTemporaryObject(stepsComponent, tc, { reached: [1] })
        verify(findChild(s, "step1").Accessible.name.indexOf("erledigt") >= 0, findChild(s, "step1").Accessible.name)
        verify(findChild(s, "step0").Accessible.name.indexOf("aktuell") >= 0)
        verify(findChild(s, "step2").Accessible.name.indexOf("offen") >= 0)
    }

    // The pulse goes to the step named, whatever its place, and the text shows and goes.
    function test_celebrateOutOfOrder() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const s = createTemporaryObject(stepsComponent, tc, { cheerTime: 100 })
        const spy = createTemporaryObject(spyComponent, tc, { target: s, signalName: "celebrated" })
        const before = s.implicitHeight
        s.celebrate(1, "Sugoi!", "Tanaka")
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 1)
        compare(s.cheer, "Sugoi!")
        compare(s.cheerAuthor, "Tanaka")
        compare(s.implicitHeight, before)
        s.celebrate(0, "Yatta!")
        compare(spy.count, 2)
        compare(spy.signalArguments[1][0], 0)
        tryCompare(s, "cheer", "", 2000)
        compare(s.implicitHeight, before)
    }

    function test_sameStepPulsesTwice() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const s = createTemporaryObject(stepsComponent, tc)
        const halo = findChild(s, "step1").children.filter(c => c.opacity !== undefined && c.border !== undefined && c.border.width === 3)[0]
        verify(halo !== undefined)
        s.celebrate(1, "a")
        tryVerify(() => halo.opacity > 0.1, 1000, "first pulse")
        tryCompare(halo, "opacity", 0, 2000)
        s.celebrate(1, "b")
        tryVerify(() => halo.opacity > 0.1, 1000, "second pulse")
    }

    // Motion off: the text shows, nothing pulses.
    function test_noPulseWithoutMotion() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
        const s = createTemporaryObject(stepsComponent, tc)
        const spy = createTemporaryObject(spyComponent, tc, { target: s, signalName: "celebrated" })
        s.celebrate(1, "Sugoi!")
        compare(spy.count, 0)
        compare(s.cheer, "Sugoi!")
    }

    Component {
        id: bannerComponent
        KanteBanner {
            width: 500
            title: "Demo"
            text: "recorded answers ·"
        }
    }

    // The slim banner is one line without stripes, lower than the full one.
    function test_slimBanner() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const full = createTemporaryObject(bannerComponent, tc)
        const slim = createTemporaryObject(bannerComponent, tc, { slim: true, linkText: "Choose a tutor →" })
        verify(slim.implicitHeight < full.implicitHeight, slim.implicitHeight + " vs " + full.implicitHeight)
        verify(findChild(slim, "bannerLink").visible)
    }

    function test_noLinkWithoutText() {
        const slim = createTemporaryObject(bannerComponent, tc, { slim: true })
        verify(!findChild(slim, "bannerLink").visible)
    }

    // Click and Return fire linkActivated.
    function test_linkActivates() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const slim = createTemporaryObject(bannerComponent, tc, { slim: true, linkText: "Choose a tutor →" })
        const spy = createTemporaryObject(spyComponent, tc, { target: slim, signalName: "linkActivated" })
        const link = findChild(slim, "bannerLink")
        mouseClick(link)
        compare(spy.count, 1)
        link.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(spy, "count", 2)
    }
}

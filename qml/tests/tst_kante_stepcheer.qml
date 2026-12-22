import QtQuick
import QtTest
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

    // Without the new properties the steps are as before: same height, no card.
    function test_unusedChangesNothing() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const s = createTemporaryObject(stepsComponent, tc)
        const plain = createTemporaryObject(stepsComponent, tc)
        compare(s.implicitHeight, plain.implicitHeight)
        compare(s.cheer, "")
        verify(s.implicitHeight > 0)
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
        verify(s.implicitHeight > before)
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

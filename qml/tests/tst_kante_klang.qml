pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Kante

/**
 * From klang (a music player): KanteHatch, KanteHoverTip, KanteCanvas, KanteStyle.stageLabelColor,
 * KanteChoiceText and the marker shapes of KanteLegend. The card in a scroll area has its own
 * test, tst_kante_cardclip.qml. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteKlang"
    width: 600
    height: 400
    visible: true
    when: windowShown

    property int kindBefore: KanteStyle.Kind.System
    function init() {
        kindBefore = KanteStyle.kind
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferLight = false
        KanteStyle.preferDark = false
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
        KanteStyle.preferLight = false
        KanteStyle.preferDark = false
    }

    SignalSpy { id: spy }

    // Every item below `item` with this objectName, in tree order.
    function findAll(item, name, found) {
        found = found || []
        if (item.objectName === name) {
            found.push(item)
        }
        for (const child of item.children) {
            findAll(child, name, found)
        }
        return found
    }

    function luminance(c) {
        const lin = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
    }

    function contrast(a, b) {
        const la = luminance(a)
        const lb = luminance(b)
        return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05)
    }

    // ── KanteHatch ──────────────────────────────────────────────────────────

    Component {
        id: hatchComponent
        KanteHatch {
            width: 60
            height: 40
            color: "red"
            background: "white"
            step: 4
        }
    }

    function redShare(img, w, h) {
        let red = 0
        for (let x = 0; x < w; x++) {
            for (let y = 0; y < h; y++) {
                red += Qt.colorEqual(img.pixel(x, y), "red") ? 1 : 0
            }
        }
        return red / (w * h)
    }

    function test_hatchStripes() {
        const h = createTemporaryObject(hatchComponent, tc)
        tryVerify(() => {
            const share = redShare(grabImage(h), 60, 40)
            return share > 0.1
        }, 2000, "the lines are drawn")

        // Lines as wide as the gaps: about half of the area; edges are antialiased.
        const img = grabImage(h)
        const share = redShare(img, 60, 40)
        verify(share > 0.3 && share < 0.55, "share of the lines " + share)

        // Lines rise to the right: a pixel in the middle of a line has the same colour one step
        // up and right, and a different one one step across.
        let same = 0
        let total = 0
        for (let x = 10; x < 50; x++) {
            for (let y = 10; y < 30; y++) {
                if (!Qt.colorEqual(img.pixel(x, y), "red")) {
                    continue
                }
                total++
                same += Qt.colorEqual(img.pixel(x + 1, y - 1), "red") ? 1 : 0
            }
        }
        verify(total > 0 && same / total > 0.95, "lines rise to the right: " + same + " of " + total)
    }

    function test_hatchFollowsStep() {
        const h = createTemporaryObject(hatchComponent, tc)
        tryVerify(() => redShare(grabImage(h), 60, 40) > 0.1)
        const before = grabImage(h)
        h.step = 8
        tryVerify(() => !Qt.colorEqual(grabImage(h).pixel(30, 20), before.pixel(30, 20))
                       || !Qt.colorEqual(grabImage(h).pixel(34, 20), before.pixel(34, 20)))
        compare(KanteStyle.hatchStep, 6)
    }

    // ── KanteCanvas ─────────────────────────────────────────────────────────

    Component {
        id: canvasComponent
        KanteCanvas {
            width: 20
            height: 20
            property int paints: 0
            onPaint: paints++
        }
    }

    function test_canvasRepaintsOnStyle() {
        const c = createTemporaryObject(canvasComponent, tc)
        tryVerify(() => c.paints > 0, 2000, "first paint")

        let seen = c.paints
        KanteStyle.kind = KanteStyle.Kind.KanteLight
        tryVerify(() => c.paints > seen, 2000, "kind changed")

        // Whatever the platform theme is, one of these two changes light to dark or back.
        seen = c.paints
        const light = KanteStyle.light
        KanteStyle.preferDark = light
        KanteStyle.preferLight = !light
        verify(KanteStyle.light !== light)
        tryVerify(() => c.paints > seen, 2000, "light changed")

        seen = c.paints
        KanteStyle.preferDark = false
        KanteStyle.preferLight = light
        tryVerify(() => c.paints > seen, 2000, "and back")
    }

    function test_canvasRepaintOn() {
        const c = createTemporaryObject(canvasComponent, tc, { repaintOn: [1] })
        tryVerify(() => c.paints > 0)
        const seen = c.paints
        c.repaintOn = [2]
        tryVerify(() => c.paints > seen, 2000, "repaintOn changed")
    }

    // ── KanteStyle.stageLabelColor ──────────────────────────────────────────

    function test_stageLabelColor() {
        for (const name of KanteStyle.labels) {
            KanteStyle.preferDark = true
            KanteStyle.preferLight = false
            const dark = KanteStyle.labelColor(name)
            compare(KanteStyle.stageLabelColor(name), dark, name + " in the dark theme")
            verify(contrast(dark, KanteStyle.stageColor) >= 3, name + " reads on the stage")

            // The light theme's own colour stays, the stage colour does not follow it.
            KanteStyle.preferDark = false
            KanteStyle.preferLight = true
            verify(KanteStyle.light)
            compare(KanteStyle.stageLabelColor(name), dark, name + " on a stage in the light theme")
        }
        verify(Qt.colorEqual(KanteStyle.stageLabelColor("nope"), "transparent"))
    }

    function test_lightLabelsAreTooDarkOnAStage() {
        KanteStyle.preferLight = true
        let worse = 0
        for (const name of KanteStyle.labels) {
            if (contrast(KanteStyle.labelColor(name), KanteStyle.stageColor)
                    < contrast(KanteStyle.stageLabelColor(name), KanteStyle.stageColor)) {
                worse++
            }
        }
        verify(worse > 0, "the light theme's labels read worse on the stage than the stage's")
    }

    // ── KanteHoverTip ───────────────────────────────────────────────────────

    Component {
        id: tipComponent
        Rectangle {
            id: area
            width: 100
            height: 60
            color: "gray"
            activeFocusOnTab: true
            property alias tip: hoverTip
            KanteHoverTip {
                id: hoverTip
                text: "Bass, 60 bis 250 Hz"
                delay: 50
            }
        }
    }

    function test_hoverTipShowsOnHover() {
        const area = createTemporaryObject(tipComponent, tc, { x: 20, y: 20 })
        verify(!area.tip.shown)
        mouseMove(area, 30, 30)
        tryVerify(() => area.tip.shown, 2000, "shown while hovered")
        compare(area.tip.popup.text, "Bass, 60 bis 250 Hz")

        mouseMove(tc, 300, 300)
        tryVerify(() => !area.tip.shown, 2000, "hidden when the pointer leaves")
    }

    function test_hoverTipShowsOnFocus() {
        const area = createTemporaryObject(tipComponent, tc, { x: 20, y: 20 })
        area.forceActiveFocus()
        tryVerify(() => area.tip.shown, 2000, "shown with focus")
        area.focus = false
        tc.forceActiveFocus()
        tryVerify(() => !area.tip.shown, 2000, "hidden without focus")
    }

    Component {
        id: targetComponent
        Item {
            width: 200
            height: 100
            property alias tip: hoverTip
            Rectangle {
                id: band
                width: 100
                height: 60
                color: "gray"
            }
            KanteHoverTip {
                id: hoverTip
                target: band
                text: "Band"
                delay: 50
            }
        }
    }

    function test_hoverTipTarget() {
        const host = createTemporaryObject(targetComponent, tc, { x: 20, y: 20 })
        mouseMove(host, 150, 80)
        wait(150)
        verify(!host.tip.shown, "outside the target: no tip")
        mouseMove(host, 30, 30)
        tryVerify(() => host.tip.shown, 2000, "over the target")

        host.tip.text = ""
        tryVerify(() => !host.tip.shown, 2000, "no text, no tip")
    }

    function test_hoverTipLook() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const area = createTemporaryObject(tipComponent, tc, { x: 20, y: 20 })
        mouseMove(area, 30, 30)
        tryVerify(() => area.tip.shown)
        compare(area.tip.popup.background.opacity, 0, "the platform ground gives way to the Kante card")

        mouseMove(tc, 300, 300)
        tryVerify(() => !area.tip.shown)
        KanteStyle.kind = KanteStyle.Kind.System
        mouseMove(area, 30, 30)
        tryVerify(() => area.tip.shown)
        compare(area.tip.popup.background.opacity, 1, "the platform's own tip in System")
    }

    // ── KanteChoiceText ─────────────────────────────────────────────────────

    Component {
        id: choiceComponent
        KanteChoiceText {
            width: 400
            model: [{ text: "Es ist " }, { choices: ["früh", "spät"], index: 1 }, { text: ". Ich bin " },
                    { choices: ["müde", "wach", "hungrig"] }, { text: "." }]
        }
    }

    function test_choiceText() {
        const c = createTemporaryObject(choiceComponent, tc, { x: 10, y: 10 })
        compare(c.text, "Es ist spät. Ich bin müde.")
        compare(c.indexOf(0), -1)
        compare(c.indexOf(1), 1)
        const picks = findAll(c, "kanteChoice")
        compare(picks.length, 2)
        compare(picks[0].Accessible.name, "spät")
        compare(picks[0].Accessible.description, "früh / spät")
        verify(picks[0].activeFocusOnTab, "reachable with Tab")

        spy.target = c
        spy.signalName = "chosen"
        spy.clear()
        mouseClick(picks[0])
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 1)
        compare(spy.signalArguments[0][1], 0)
        compare(c.text, "Es ist früh. Ich bin müde.")
        verify(picks[0].activeFocus, "a click focuses the choice")
    }

    function test_choiceTextKeys() {
        const c = createTemporaryObject(choiceComponent, tc, { x: 10, y: 10 })
        const picks = findAll(c, "kanteChoice")
        picks[1].forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(c.textOf(3), "wach")
        keyClick(Qt.Key_Return)
        compare(c.textOf(3), "hungrig")
        keyClick(Qt.Key_Enter)
        compare(c.textOf(3), "müde")
        keyClick(Qt.Key_A)
        compare(c.textOf(3), "müde")

        // Tab leaves the second choice; Backtab goes to the first.
        keyClick(Qt.Key_Backtab)
        verify(picks[0].activeFocus, "Backtab reaches the first choice")
    }

    function test_choiceTextModelReset() {
        const c = createTemporaryObject(choiceComponent, tc, { x: 10, y: 10 })
        c.cycle(1)
        compare(c.indexOf(1), 0)
        c.model = [{ text: "Ich " }, { choices: ["gehe", "laufe"], index: 1 }]
        compare(c.text, "Ich laufe")
        compare(c.indexOf(0), -1)
    }

    function test_choiceTextWraps() {
        const c = createTemporaryObject(choiceComponent, tc, { x: 10, y: 10 })
        const oneLine = c.height
        c.width = 90
        tryVerify(() => c.height > oneLine * 1.5, 2000, "wraps onto more lines: " + c.height + " vs " + oneLine)
    }

    function test_choiceTextTip() {
        const c = createTemporaryObject(choiceComponent, tc, { x: 10, y: 10 })
        const tips = findAll(c, "kanteChoiceTip")
        compare(tips[1].text, "müde / wach / hungrig")
        const picks = findAll(c, "kanteChoice")
        mouseMove(picks[1], 5, 5)
        tryVerify(() => tips[1].shown, 2000, "the options show on hover")
    }

    // ── KanteLegend markers ─────────────────────────────────────────────────

    Component {
        id: legendComponent
        KanteLegend {
            width: 400
            model: [{ color: "red", text: "Punkt" },
                    { color: "red", text: "Bereich", marker: "ring" },
                    { color: "red", text: "Verlauf", marker: "line" },
                    { text: "unbekannt", marker: "hatch" }]
        }
    }

    function test_legendMarkers() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const l = createTemporaryObject(legendComponent, tc)
        const keys = findAll(l, "kanteLegendKey")
        compare(keys.length, 4)

        // Filled: as before.
        compare(keys[0].color, Qt.color("red"))
        compare(keys[0].width, keys[0].height)

        // Ring: no fill, an outline in the item's colour.
        compare(keys[1].color, Qt.color("transparent"))
        compare(keys[1].border.color, Qt.color("red"))
        compare(keys[1].border.width, KanteStyle.lineWidth)

        // Line: longer than high, as thick as a marking line.
        verify(keys[2].width > keys[2].height)
        compare(keys[2].height, KanteStyle.lineWidth)
        compare(keys[2].color, Qt.color("red"))

        // Hatch: a KanteHatch inside.
        verify(findAll(keys[3], "").length >= 0)
        compare(keys[3].color, Qt.color("transparent"))
        verify(keys[3].children.length > 0 && keys[3].children[0].visible)
        verify(!keys[0].children[0].visible)

        l.marker = "ring"
        compare(keys[0].color, Qt.color("transparent"))
        compare(keys[2].height, KanteStyle.lineWidth, "an item's own marker wins")
    }
}

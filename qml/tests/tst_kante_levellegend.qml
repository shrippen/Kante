import QtQuick
import QtTest
import Kante

/** KanteLevelMeter says which mark counts: legend, tooltip, description. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteLevelLegend"
    width: 500
    height: 400
    visible: true
    when: windowShown

    Component {
        id: meterComponent
        KanteLevelMeter { width: 400; height: implicitHeight; peakDb: -12; rmsDb: -30 }
    }

    function entries(legend) {
        const out = []
        for (let i = 0; i < legend.children.length; i++) {
            if (legend.children[i].words !== undefined) {
                out.push(legend.children[i])
            }
        }
        return out
    }

    function test_defaultUnchanged() {
        const m = createTemporaryObject(meterComponent, tc)
        compare(m.showLegend, false)
        verify(!findChild(m, "levelLegend").visible)
        const zones = findChild(m, "levelZones")
        compare(m.implicitHeight, zones.y + zones.height + KanteStyle.unit(2))
    }

    function test_legendAddsHeight() {
        const m = createTemporaryObject(meterComponent, tc)
        const before = m.implicitHeight
        m.showLegend = true
        const legend = findChild(m, "levelLegend")
        verify(legend.visible)
        tryVerify(() => m.implicitHeight >= before + legend.height && legend.height > 0)
        m.showLegend = false
        compare(m.implicitHeight, before)
    }

    function test_entriesReadableAndInside_data() {
        return [{ tag: "wide", width: 400 }, { tag: "narrow", width: 160 }]
    }

    function test_entriesReadableAndInside(data) {
        const m = createTemporaryObject(meterComponent, tc, { width: data.width, showLegend: true })
        const legend = findChild(m, "levelLegend")
        const zones = findChild(m, "levelZones")
        waitForRendering(m)
        const items = entries(legend)
        compare(items.length, 2)
        compare(items[0].words, "Average")
        compare(items[1].words, "Peak, this counts")
        verify(legend.y >= zones.y + zones.height, "under the zone labels")
        for (const item of items) {
            const at = item.mapToItem(m, 0, 0)
            verify(at.x >= 0 && at.x + item.width <= m.width + 0.5, item.words + " inside the width")
            verify(at.y >= 0 && at.y + item.height <= m.height + 0.5, item.words + " inside the height")
        }
        const a = items[0]
        const b = items[1]
        verify(a.x + a.width <= b.x || a.y + a.height <= b.y, "entries do not overlap")
    }

    // The keys look like the marks: a flat bar, an upright tick, in the marks' colours.
    function test_keysLookLikeTheMarks() {
        const m = createTemporaryObject(meterComponent, tc, { showLegend: true })
        const items = entries(findChild(m, "levelLegend"))
        const bar = findChild(items[0], "kanteLegendKey")
        const tick = findChild(items[1], "kanteLegendKey")
        verify(bar.width > bar.height)
        verify(tick.height > tick.width)
        compare(String(bar.color), String(KanteStyle.focusColor))
        compare(String(tick.color), String(KanteStyle.strongTextColor))
    }

    function test_tooltip() {
        const m = createTemporaryObject(meterComponent, tc)
        const tip = findChild(m, "levelTip")
        compare(tip.text, "The bar shows the average, the line the peak; the peak counts.")
        tip.delay = 0
        mouseMove(m, 20, 20)
        tryVerify(() => tip.shown)
    }

    function test_description() {
        const m = createTemporaryObject(meterComponent, tc)
        compare(m.Accessible.description, "−12 dB, good by the peak")
    }
}

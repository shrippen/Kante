import QtQuick
import QtTest
import Kante

/** KanteLevelMeter narrow and right to left: no labels on each other. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteLevelNarrow"
    width: 500
    height: 400
    visible: true
    when: windowShown

    Component {
        id: meterComponent
        KanteLevelMeter { height: implicitHeight; rmsDb: -30 }
    }

    Component {
        id: mirroredComponent
        Item {
            LayoutMirroring.enabled: true
            LayoutMirroring.childrenInherit: true
            property alias meter: inner
            KanteLevelMeter { id: inner; width: 400; height: implicitHeight; peakDb: -12; rmsDb: -30 }
        }
    }

    readonly property var words: ["too quiet", "good", "too loud"]

    function initTestCase() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function cleanupTestCase() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    // The zone labels drawn now, left to right, with their place in the meter.
    function labels(m) {
        const out = []
        const walk = function (item) {
            if (item.text !== undefined && item.visible) {
                const at = item.mapToItem(m, 0, 0)
                out.push({ text: item.text, x: at.x, right: at.x + item.width })
                return
            }
            for (let i = 0; i < item.children.length; i++) {
                walk(item.children[i])
            }
        }
        walk(findChild(m, "levelZones"))
        return out.sort((a, b) => a.x - b.x)
    }

    function test_labelsApart_data() {
        const rows = []
        const peaks = [{ zone: "quiet", db: -50, word: "too quiet" }, { zone: "good", db: -12, word: "good" },
                       { zone: "loud", db: -2, word: "too loud" }]
        for (const w of [600, 420, 320, 260, 220, 190, 160, 120]) {
            for (const p of peaks) {
                rows.push({ tag: w + " " + p.zone, width: w, db: p.db, word: p.word })
            }
        }
        return rows
    }

    function test_labelsApart(data) {
        const m = createTemporaryObject(meterComponent, tc, { width: data.width, peakDb: data.db })
        waitForRendering(m)
        const shown = labels(m)
        verify(shown.some(l => l.text === data.word), "the active zone stays: " + data.word)

        for (let i = 0; i < shown.length; i++) {
            verify(shown[i].x >= -0.5 && shown[i].right <= m.width + 0.5, shown[i].text + " inside the meter")
            if (i > 0) {
                verify(shown[i - 1].right <= shown[i].x,
                       shown[i - 1].text + " to " + shown[i - 1].right + " over " + shown[i].text + " from " + shown[i].x)
            }
        }

        // What is left out is still named: screen reader and tooltip.
        const tip = findChild(m, "levelTip").text
        verify(tip.startsWith(m.hintText))
        if (shown.length === words.length) {
            compare(m.Accessible.name, "Input level")
            compare(tip, m.hintText)
            return
        }
        for (const word of words) {
            verify(m.Accessible.name.indexOf(word) >= 0, word + " in the name: " + m.Accessible.name)
            verify(tip.indexOf(word) >= 0, word + " in the tooltip: " + tip)
        }
    }

    function test_wideShowsAll() {
        const m = createTemporaryObject(meterComponent, tc, { width: 420, peakDb: -12 })
        waitForRendering(m)
        compare(labels(m).length, 3)
    }

    function test_labelsComeBack() {
        const m = createTemporaryObject(meterComponent, tc, { width: 160, peakDb: -12 })
        waitForRendering(m)
        verify(labels(m).length < 3)
        m.width = 420
        tryVerify(() => labels(m).length === 3)
        compare(m.Accessible.name, "Input level")
    }

    function test_rightToLeft() {
        const holder = createTemporaryObject(mirroredComponent, tc, { width: 400, height: 100 })
        const m = holder.meter
        waitForRendering(holder)
        const value = findChild(m, "levelValue")
        const title = Array.from(value.parent.children).find(c => c !== value)
        const v = value.mapToItem(m, 0, 0).x
        const t = title.mapToItem(m, 0, 0).x
        verify(v + value.width <= t, "value " + v + ".." + (v + value.width) + ", title from " + t)
        verify(Math.abs(t + title.width - m.width) <= 0.5, "title at the right end")
        verify(Math.abs(v) <= 0.5, "value at the left end")
    }
}

import QtQuick
import QtTest
import Kante

/**
 * Notation over tablature on one grid: with `alignTo` set on both staffs, a time lies at the
 * same x in both, so bar lines, notes and cursors stand above each other (Kontra 22.12.2026).
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteStaffAlign"
    width: 1400
    height: 700
    when: windowShown

    // Two bars of quarters, then a new key and a new time signature: the wider start of that
    // bar moves its notes in both staffs.
    readonly property var bars: [{ time: 0, keyFifths: 2 }, { time: 2 }, { time: 4, keyFifths: -3, numerator: 3, denominator: 4 }, { time: 5.5 }]
    readonly property var times: [0, 0.5, 1, 1.5, 2, 3, 4, 4.5, 5, 5.5, 6.5]

    function notes() {
        return times.map(function (t) { return { time: t, duration: 0.5, beats: 1, midi: 40, string: 1, fret: 2 } })
    }

    Component {
        id: pair
        Column {
            property alias bass: bassStaff
            property alias tab: tabStaff
            property real space: 10
            width: 1300
            KanteBassStaff {
                id: bassStaff
                width: parent.width
                staffSpace: parent.space
                barsPerSystem: 4
                alignTo: tabStaff
                bars: tc.bars
                notes: tc.notes()
            }
            KanteTabStaff {
                id: tabStaff
                width: parent.width
                barsPerSystem: 4
                alignTo: bassStaff
                bars: tc.bars
                notes: tc.notes()
            }
        }
    }

    // A small staff space makes the tablature's header the wider one.
    function test_sameXForSameTime_data() {
        return [{ tag: "wide staff", space: 10 }, { tag: "small staff", space: 4 }]
    }
    function test_sameXForSameTime(row) {
        const p = createTemporaryObject(pair, tc, { space: row.space })
        waitForRendering(p)
        compare(p.tab.headerWidth, p.bass.headerWidth)
        compare(p.tab.barWidth, p.bass.barWidth)
        for (const t of times) {
            const b = p.tab.barList.reduce(function (at, bar, i) { return bar.time <= t ? i : at }, 0)
            compare(p.tab.xOf(t, b), p.bass.xOf(t, b), "time " + t)
        }
    }

    // The drawn notes follow when only the other staff changes its spacing.
    function test_drawnNotesFollow() {
        const p = createTemporaryObject(pair, tc, { space: 10 })
        waitForRendering(p)
        p.space = 13
        tryVerify(function () {
            const lay = p.tab.lineCache[0]
            return lay && Math.abs(lay.boxes[1].x - p.bass.xOf(0.5, 0)) < 0.01
        })
    }

    // A new key on the notation moves its notes in a bar; the tablature's follow, also when the
    // shared header stays as wide.
    function test_drawnNotesFollowTheKey() {
        const p = createTemporaryObject(pair, tc, {})
        const plain = [{ time: 0 }, { time: 2 }, { time: 4, keyFifths: -3 }, { time: 6 }]
        p.bass.bars = plain
        p.tab.bars = plain
        waitForRendering(p)
        p.bass.keyFifths = -3
        tryVerify(function () {
            const lay = p.tab.lineCache[0]
            return Math.abs(lay.boxes[6].x - p.bass.xOf(4, 2)) < 0.01
        })
    }

    // The tablature grows in its room; the notation's notes follow its wider padding.
    function test_drawnNotesFollowAGrownTab() {
        const p = createTemporaryObject(pair, tc, {})
        p.bass.keyFifths = 4
        p.tab.maxGrow = 3
        p.tab.fill = true
        p.tab.height = 190
        waitForRendering(p)
        p.tab.height = 270
        tryVerify(function () {
            const lay = p.bass.lineCache[0]
            return Math.abs(lay.marks[1].x - p.tab.xOf(0.5, 0)) < 0.01
        })
    }

    // Notes past the length of the bar before, as in a slow ending: one last bar in both.
    function test_slowEnding() {
        const p = createTemporaryObject(pair, tc, {})
        const slow = [0, 1, 2, 3, 4, 4.75, 5.5, 6.25].map(function (at, i) {
            return { time: at, duration: i < 4 ? 1 : 0.75, beats: 1, midi: 40, string: 1, fret: 2 }
        })
        for (const s of [p.bass, p.tab]) {
            s.bars = [{ time: 0 }, { time: 2 }, { time: 4 }]
            s.notes = slow
        }
        waitForRendering(p)
        compare(p.bass.barList.length, p.tab.barList.length)
        for (const n of slow) {
            const b = Math.min(2, Math.floor(n.time / 2))
            compare(p.tab.xOf(n.time, b), p.bass.xOf(n.time, b), "time " + n.time)
        }
    }

    function eighths(lastBeats) {
        const list = []
        for (let i = 0; i < 24; i++) {
            list.push({ time: i * 0.25, duration: i < 23 ? 0.25 : lastBeats / 2, beats: i < 23 ? 0.5 : lastBeats,
                        midi: 40, string: 1, fret: 2 })
        }
        return list
    }
    // Review #287: a last note a little too long made the last bar twice as long in the staff;
    // its notes stood in the left half, four to a beam.
    function test_longLastNoteKeepsTheBar() {
        const p = createTemporaryObject(pair, tc, {})
        const seen = [0.5, 0.7].map(function (beats) {
            for (const s of [p.bass, p.tab]) {
                s.bars = [{ time: 0 }, { time: 2 }, { time: 4 }]
                s.notes = eighths(beats)
            }
            waitForRendering(p)
            compare(p.bass.barList.length, 3)
            compare(p.tab.xOf(5.75, 2), p.bass.xOf(5.75, 2))
            return { x: p.bass.xOf(5.75, 2), bar: p.bass.barList[2].end }
        })
        compare(seen[1].bar, seen[0].bar)
        // A loop up to the bar's end reaches the bar line in both.
        const [low, high] = [p.tab, p.bass].map(s => s.loopLayout(0, 4, 1, s.barWidth, s.barList, 4, 6)[0])
        verify(high.w > 0)
        compare(low.w, high.w)
        verify(Math.abs(seen[1].x - seen[0].x) < p.bass.barWidth * 0.06, seen[1].x + " against " + seen[0].x)
    }
    // Without given bars there is no common grid: each staff keeps its own.
    function test_withoutBarsEachKeepsItsOwn() {
        const p = createTemporaryObject(pair, tc, {})
        for (const s of [p.bass, p.tab]) {
            s.bars = []
            s.notes = eighths(0.5)
        }
        waitForRendering(p)
        compare(p.bass.barList.length, 3)
        const joined = p.bass.xOf(1.75, 0)
        p.bass.alignTo = null
        p.tab.alignTo = null
        verify(Math.abs(p.bass.xOf(1.75, 0) - joined) < p.bass.barWidth * 0.1)
    }

    // Alone each staff keeps its own narrow header.
    function test_aloneKeepsItsHeader() {
        const p = createTemporaryObject(pair, tc, {})
        p.tab.alignTo = null
        p.bass.alignTo = null
        verify(p.tab.headerWidth < p.bass.headerWidth)
    }
}

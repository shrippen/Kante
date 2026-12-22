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

    // Alone each staff keeps its own narrow header.
    function test_aloneKeepsItsHeader() {
        const p = createTemporaryObject(pair, tc, {})
        p.tab.alignTo = null
        p.bass.alignTo = null
        verify(p.tab.headerWidth < p.bass.headerWidth)
    }
}

import QtQuick
import QtTest
import Kante

/**
 * KanteBarTimes: the bar and part rules of the two lanes and the two staffs, and the staffs'
 * line transitions. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteBarTimes"
    width: 800
    height: 600
    when: windowShown

    // A lead-in before the first bar; the first bar opens a part.
    readonly property var sectionBars: [
        { time: 2, section: "Intro" },
        { time: 4, number: 7 },
        { time: 6, section: "A" },
        { time: 8 }
    ]
    readonly property var notes: [
        { time: 2, duration: 0.5, beats: 1, string: 0, fret: 3, midi: 40 },
        { time: 8, duration: 0.5, beats: 1, string: 1, fret: 5, midi: 45 }
    ]

    Component { id: timesComp; KanteBarTimes {} }
    Component { id: tabLane; KanteTabLane { width: 700; height: 220 } }
    Component { id: keyLane; KanteKeyLane { width: 600; height: 400 } }
    Component { id: tabStaff; KanteTabStaff { width: 760; barsPerSystem: 2; systems: 2 } }
    Component { id: bassStaff; KanteBassStaff { width: 760; barsPerSystem: 2; systems: 2 } }

    function lineItems(item) {
        let out = []
        for (let i = 0; i < item.children.length; i++) {
            const c = item.children[i]
            if (c.lineIndex !== undefined) {
                out.push(c)
            }
            out = out.concat(lineItems(c))
        }
        return out
    }

    property int kind
    function initTestCase() {
        kind = KanteStyle.kind
    }
    function cleanup() {
        KanteStyle.kind = kind
    }

    function test_times() {
        const t = createTemporaryObject(timesComp, tc)
        compare(t.timeOf({ time: "4" }), 4)
        compare(t.timeOf(3), 3)
        compare(t.labelOf({ number: "" }, 2), "3")
        compare(t.lastAtOrBefore([2, 4], 1), -1, "plain times")
        compare(t.lastAtOrBefore([2, 4], 4), 1)
        compare(t.lastAtOrBefore(undefined, 4), -1)
        compare(t.partAt([], 0, ""), "")
        compare(t.partAt([{ part: "A" }], 1, ""), "A")
        compare(t.partAt([{ part: "A" }], 1, "B"), "B")
        compare(t.partOf([{ part: "A" }], -1), "")
        compare(t.partOf([{ part: "A" }], 0), "A")
        compare(t.marks(undefined).length, 0)
    }

    function test_lanes_data() {
        return [{ tag: "tab", view: tabLane }, { tag: "key", view: keyLane }]
    }
    function test_lanes(data) {
        const lane = createTemporaryObject(data.view, tc, { notes: notes, bars: sectionBars })
        compare(lane.barTime({ time: "4" }), 4)
        compare(lane.barTime(3), 3, "a plain time")
        compare(lane.barLabel(sectionBars[1], 1), "7")
        compare(lane.barLabel(3, 3), "4")

        compare(lane.barIndexAt(0), -1, "before the first bar")
        compare(lane.barIndexAt(3.99), 0)
        compare(lane.barIndexAt(4), 1)
        compare(lane.barIndexAt(99), 3)

        compare(lane.sectionList.map(function (o) { return o.part }).join(), "Intro,Intro,A,A")
        compare(lane.sectionList.map(function (o) { return o.text }).join(), "Intro,,A,")

        lane.position = 0
        compare(lane.currentBarIndex, -1)
        compare(lane.currentPart, "", "no part before the first bar")
        lane.position = 4
        compare(lane.currentPart, "Intro")

        lane.bars = [2, 4]
        compare(lane.currentBarIndex, -1, "no sections: no search")
        compare(lane.currentPart, "")
    }

    function test_tabNext() {
        const lane = createTemporaryObject(tabLane, tc, { bars: sectionBars })
        compare(lane.sectionList[0].next, 6, "start of the next mark")
        compare(lane.sectionList[2].next, Infinity)
    }

    function test_staffs_data() {
        return [{ tag: "tab", view: tabStaff }, { tag: "bass", view: bassStaff }]
    }
    function test_staffs(data) {
        const staff = createTemporaryObject(data.view, tc, { notes: notes, bars: sectionBars })
        // The bass staff adds bars for notes after the last one.
        compare(staff.barList.slice(0, 4).map(function (b) { return b.part }).join(), "Intro,Intro,A,A")
        compare(staff.barList[1].number, "7")

        staff.position = 0
        compare(staff.currentBar, 0)
        verify(staff.Accessible.description.indexOf("Part Intro") >= 0, "the first bar's part before the start")
        staff.position = 6
        verify(staff.Accessible.description.indexOf("Part A") >= 0)
    }

    function test_lineFades_data() {
        return test_staffs_data()
    }
    function test_lineFades(data) {
        const bars = []
        for (let i = 0; i < 12; i++) {
            bars.push({ time: i * 2 })
        }
        KanteStyle.kind = KanteStyle.Kind.Kante
        const staff = createTemporaryObject(data.view, tc.Window.contentItem, { notes: notes, bars: bars })
        tryVerify(function () { return staff.grown })

        // A page on: the lines come in faded and end up whole.
        staff.position = 8
        tryVerify(function () {
            return lineItems(staff).some(function (l) { return l.lineIndex === 2 && l.opacity < 1 })
        })
        tryVerify(function () {
            const lines = lineItems(staff)
            return lines.length === 2 && lines.every(function (l) { return l.opacity === 1 })
        })
    }
}

import QtQuick
import QtTest
import Kante
import "DrawnLines.js" as Drawn
import "Parts.js" as Parts

/**
 * The written note in the note views: spelling, fingering, hammer-on and pull-off, dead and
 * ghost heads, the "not heard" box and label sizes (Kontra QA 2). Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteNotation"
    width: 900
    height: 900
    when: windowShown

    readonly property string flatGlyph: String.fromCharCode(0xE260)
    readonly property string sharpGlyph: String.fromCharCode(0xE262)
    readonly property string doubleSharpGlyph: String.fromCharCode(0xE263)
    readonly property string doubleFlatGlyph: String.fromCharCode(0xE264)
    readonly property string crossHead: String.fromCharCode(0xE0A9)
    readonly property string parenLeft: String.fromCharCode(0xE0F5)
    readonly property string parenRight: String.fromCharCode(0xE0F6)

    Component { id: bassComponent; KanteBassStaff { width: 800; barsPerSystem: 2; systems: 1 } }
    Component { id: tabComponent; KanteTabStaff { width: 800; barsPerSystem: 2; systems: 1 } }
    Component { id: fillComponent; KanteTabStaff { width: 800; barsPerSystem: 2; fill: true; maxGrow: 2 } }
    Component { id: laneComponent; KanteTabLane { width: 800; pixelsPerSecond: 200 } }
    Component { id: markComponent; KanteTechniqueMark { height: 20; width: implicitWidth } }

    function stage() {
        return tc.Window.contentItem
    }
    function make(component, props) {
        const item = createTemporaryObject(component, stage(), props)
        waitForRendering(item)
        return item
    }
    function glyphsOf(staff, index) {
        return Drawn.page(tc, staff).glyphs.filter(function (g) { return g.index === index })
    }
    function textsOf(item, text) {
        return Parts.all(item, function (c) { return c.text === text && c.font !== undefined && c.visible })
    }
    function marksOf(item, technique) {
        return Parts.all(item, function (c) { return c.sign !== undefined && c.technique === technique && c.drawn })
    }

    function test_writtenSpelling() {
        // F♯ in F major, B♯3 and C♭4 (the octave follows the letter), C𝄪4 and B𝄫3.
        const notes = [
            { time: 0, beats: 1, midi: 42, letter: 3, alter: 1 },
            { time: 0.5, beats: 1, midi: 60, letter: 6, alter: 1 },
            { time: 1, beats: 1, midi: 59, letter: 0, alter: -1 },
            { time: 1.5, beats: 1, midi: 62, letter: 0, alter: 2 },
            { time: 2, beats: 1, midi: 57, letter: 6, alter: -2 }
        ]
        const s = make(bassComponent, { notes: notes, bars: [0, 2], keyFifths: -1 })
        const sign = function (i) { return glyphsOf(s, i)[0].g }
        compare(sign(0), sharpGlyph, "F sharp, not G flat")
        compare(sign(1), sharpGlyph)
        compare(sign(2), flatGlyph)
        compare(sign(3), doubleSharpGlyph)
        compare(sign(4), doubleFlatGlyph)

        const head = function (i) { const g = glyphsOf(s, i); return g[g.length - 1].y }
        const at = function (pos) { return s.yOf(pos) }
        compare(head(0), at(2 * 7 + 3 - 18), "F2")
        compare(head(1), at(3 * 7 + 6 - 18), "B sharp 3")
        compare(head(2), at(4 * 7 + 0 - 18), "C flat 4")

        compare(s.pitchName(42, -1, notes[0]), "F♯2")
        compare(s.pitchName(60, -1, notes[1]), "B♯3")
        compare(s.pitchName(59, -1, notes[2]), "C♭4")
        compare(s.pitchName(62, -1, notes[3]), "C♯♯4")
        compare(s.pitchName(42, -1), "G♭2", "without the fields as before")
        s.position = 0
        tryVerify(function () { return s.Accessible.description.indexOf("F♯2") >= 0 })
    }

    function test_fingerOnStaff() {
        const s = make(bassComponent, { notes: [{ time: 0, beats: 1, midi: 31, finger: "4" },
                                                { time: 0.5, beats: 1, midi: 50, finger: "T" }], bars: [0, 2] })
        for (const n of [[0, "4"], [1, "T"]]) {
            const found = textsOf(s, n[1])
            compare(found.length, 1, "finger " + n[1])
            const box = Drawn.page(tc, s).boxes[n[0]]
            const digit = found[0]
            fuzzyCompare(digit.x + digit.width / 2, box.x + box.w / 2, 1)
            verify(digit.y >= s.staffTop + s.sp * 4, "below the staff: " + digit.y)
        }
    }

    function test_fingerOnTab() {
        const s = make(tabComponent, { notes: [{ time: 0, duration: 0.5, beats: 1, string: 1, fret: 3, finger: "4" }],
                                       bars: [0, 2] })
        const digit = textsOf(s, "4")
        compare(digit.length, 1)
        const fret = textsOf(s, "3")[0]
        const d = digit[0].mapToItem(s, 0, 0)
        const f = fret.mapToItem(s, 0, 0)
        verify(d.x >= f.x + fret.width - 1, "right of the fret number")
        verify(d.y >= f.y + fret.height / 2 - 1, "below its middle")
    }

    function test_fingerOnLane() {
        const l = make(laneComponent, { notes: [{ time: 0.5, duration: 0.5, string: 1, fret: 3, finger: "4" }],
                                        height: 200, position: 0.4 })
        tryVerify(function () { return textsOf(l, "4").length === 1 })
    }

    // E string 0 → 2 (h), then A string, then E string 2 → 0 (p).
    function slurNotes() {
        return [
            { time: 0, duration: 0.5, beats: 1, string: 0, fret: 0, midi: 28 },
            { time: 0.5, duration: 0.5, beats: 1, string: 1, fret: 7, midi: 40 },
            { time: 1, duration: 0.5, beats: 1, string: 0, fret: 2, midi: 30, technique: "hammer" },
            { time: 1.5, duration: 0.5, beats: 1, string: 0, fret: 1, midi: 29, technique: "pull" }
        ]
    }

    function test_hammerBetweenOnTab() {
        const s = make(tabComponent, { notes: slurNotes(), bars: [0, 2] })
        const x = Drawn.page(tc, s).frets.map(function (f) { return f.x })
        for (const t of [["hammer", 0, 2], ["pull", 2, 3]]) {
            const m = marksOf(s, t[0])[0]
            const centre = m.mapToItem(s, m.signWidth / 2, 0).x
            fuzzyCompare(centre, (x[t[1]] + x[t[2]]) / 2, 2)
        }
    }

    function test_hammerBetweenOnLane() {
        const l = make(laneComponent, { notes: slurNotes(), height: 240, position: 0.5 })
        tryVerify(function () { return marksOf(l, "hammer").length === 1 })
        const m = marksOf(l, "hammer")[0]
        // Relative to the target head at x 0 in its note: halfway back to the note at time 0.
        fuzzyCompare(m.x + m.signWidth / 2, -(1 - 0) * 200 / 2, 1)
    }

    // The slide sign right of its fret must not lie under the "p" that follows.
    function test_pullClearOfSlideOnTab() {
        const s = make(tabComponent, { width: 420, notes: [{ time: 0, duration: 0.5, beats: 1, string: 1, fret: 7, technique: "slide", techniqueResult: "unheard" },
                                               { time: 0.5, duration: 0.5, beats: 1, string: 1, fret: 5, technique: "pull" }],
                                       bars: [0, 2] })
        const slide = marksOf(s, "slide")[0], pull = marksOf(s, "pull")[0]
        const a = slide.mapToItem(s, 0, 0), b = pull.mapToItem(s, 0, 0)
        verify(b.x >= a.x + slide.width || b.y + pull.height <= a.y + 0.5, a + " " + slide.width + " / " + b)
    }

    function test_slurOnStaff() {
        const s = make(bassComponent, { notes: slurNotes(), bars: [0, 2] })
        const page = Drawn.page(tc, s)
        const centre = function (i) { return page.boxes[i].x + page.boxes[i].w / 2 }
        const slur = page.ties.filter(function (t) { return t.index === 2 })
        compare(slur.length, 1, "a slur to the hammer-on")
        const p = slur[0].path.split(" ")
        fuzzyCompare(Number(p[1]), centre(0), 1, "from the note before on that string")
        verify(slur[0].path.indexOf(" " + centre(2) + " ") >= 0, slur[0].path)
        compare(page.ties.filter(function (t) { return t.index === 3 }).length, 1, "and to the pull-off")
    }

    function test_deadAndGhostHeads() {
        const s = make(bassComponent, { notes: [{ time: 0, beats: 1, midi: 33, technique: "dead" },
                                                { time: 0.5, beats: 1, midi: 33, technique: "ghost" }], bars: [0, 2] })
        const drawn = function (i) { return glyphsOf(s, i).map(function (g) { return g.g }) }
        verify(drawn(0).indexOf(crossHead) >= 0, "cross head")
        verify(drawn(1).indexOf(parenLeft) >= 0 && drawn(1).indexOf(parenRight) >= 0, "parentheses")
        compare(marksOf(s, "dead").length, 0, "the head says it")
        compare(marksOf(s, "ghost").length, 0)
        s.setTechniqueResult(0, "other")
        compare(marksOf(s, "dead").length, 1, "a result shows above")
    }

    function test_notHeardBoxClearOfSign() {
        for (const technique of ["hammer", "pull", "slide"]) {
            const m = make(markComponent, { technique: technique, result: "unheard" })
            const label = Parts.all(m, function (c) { return c.text === m.sign })[0]
            const frames = Parts.all(m, function (c) { return c.objectName === "resultFrame" })
            compare(frames.length, 1)
            const frame = frames[0].mapToItem(m, 0, 0)
            verify(frame.x >= label.x + label.width, technique + ": box beside the sign")
            verify(frame.x + frames[0].width <= m.width + 0.5, "inside the mark")
        }
    }

    function test_labelsGrowInFilledTab() {
        const notes = [{ time: 0, duration: 0.5, beats: 1, string: 0, fret: 3 }]
        const low = make(fillComponent, { notes: notes, bars: [0, 2], height: 120 })
        const high = make(fillComponent, { notes: notes, bars: [0, 2], height: 240 })
        verify(high.ls > low.ls * 1.5, high.ls + " " + low.ls)
        const size = function (s, name) {
            return Parts.all(s, function (c) { return c.objectName === name && c.visible })[0].font.pointSize
        }
        verify(size(high, "barNumber") > size(low, "barNumber") * 1.3, "bar numbers grow")
        verify(size(high, "stringName") > size(low, "stringName") * 1.3, "string names grow")
    }

    function test_labelsGrowOnTallLane() {
        const size = function (height) {
            const l = make(laneComponent, { height: height, bars: [0, 2] })
            return [textsOf(l, "G")[0].font.pointSize, textsOf(l, "1")[0].font.pointSize]
        }
        const normal = size(180), tall = size(400)
        verify(tall[0] > normal[0] * 1.3, "string names: " + normal[0] + " " + tall[0])
        verify(tall[1] > normal[1] * 1.3, "bar numbers: " + normal[1] + " " + tall[1])
    }
}

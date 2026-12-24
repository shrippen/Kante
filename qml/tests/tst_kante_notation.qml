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
        const centre = function (technique) {
            const m = marksOf(s, technique)[0]
            return m.mapToItem(s, m.signWidth / 2, 0).x
        }
        // The A string's number stands halfway: the "h" moves on towards its note.
        verify(centre("hammer") > x[1] && centre("hammer") < x[2], centre("hammer") + " " + x)
        fuzzyCompare(centre("pull"), (x[2] + x[3]) / 2, 2)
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
        const slide = inkOf(marksOf(s, "slide")[0], s), pull = inkOf(marksOf(s, "pull")[0], s)
        for (const p of pull) {
            verify(!slide.some(function (o) { return cuts(p, o) }), JSON.stringify(p) + " " + JSON.stringify(slide))
        }
    }

    function rectIn(item, ref) {
        const r = item.mapToItem(ref, Qt.rect(0, 0, item.width, item.height))
        return { x: r.x, y: r.y, w: r.width, h: r.height }
    }
    function cuts(a, b) {
        return a.x < b.x + b.w - 0.5 && b.x < a.x + a.w - 0.5 && a.y < b.y + b.h - 0.5 && b.y < a.y + a.h - 0.5
    }
    // What a mark paints: its sign and, with a result, its frame or box.
    function inkOf(mark, ref) {
        const parts = Parts.all(mark, function (c) {
            return (c.text === mark.sign && c.visible) || (c.objectName === "resultFrame" && c.visible)
        })
        return parts.map(function (c) { return rectIn(c, ref) })
    }

    function test_techniqueClearOfChords_data() {
        return [{ tag: "4", sp: 4 }, { tag: "6", sp: 6 }, { tag: "10", sp: 10 }, { tag: "15", sp: 15 }, { tag: "22", sp: 22 }]
    }
    function test_techniqueClearOfChords(data) {
        const s = make(bassComponent, { staffSpace: data.sp, bars: [0, 4], barsPerSystem: 1,
            chords: [{ time: 0, text: "Am7" }, { time: 1, text: "G" }, { time: 2, text: "C" }],
            notes: [{ time: 0, beats: 2, midi: 33, technique: "slide", state: "missed" },
                    { time: 1, beats: 2, midi: 33, technique: "dead", techniqueResult: "unheard", state: "missed" },
                    { time: 2, beats: 2, midi: 35, technique: "slide", state: "wrong" }] })
        const chords = ["Am7", "G", "C"].map(function (t) { return rectIn(textsOf(s, t)[0], s) })
        const marks = Parts.all(s, function (c) { return c.sign !== undefined && c.drawn })
        compare(marks.length, 3)
        for (const mark of marks) {
            for (const ink of inkOf(mark, s)) {
                for (const chord of chords) {
                    verify(!cuts(ink, chord), mark.sign + " at " + JSON.stringify(ink) + " cuts " + JSON.stringify(chord))
                }
            }
        }
    }

    function eighths(frets, technique, string) {
        const notes = []
        for (let i = 0; i < 16; i++) {
            const n = { time: i * 0.25, duration: 0.25, beats: 0.5, string: string, fret: frets[i % frets.length], state: "missed" }
            if (i % 2 === 0) {
                n.technique = technique
                n.techniqueResult = "unheard"
            }
            notes.push(n)
        }
        return notes
    }
    function test_tabSignsClearOfFrets_data() {
        const rows = []
        for (const width of [700, 900]) {
            for (const t of ["slide", "slap", "hammer", "pull"]) {
                rows.push({ tag: t + " " + width, width: width, technique: t, frets: [5, 7] })
                rows.push({ tag: t + " " + width + " top string", width: width, technique: t, frets: [5, 7], string: 3 })
                rows.push({ tag: t + " " + width + " two digits", width: width, technique: t, frets: [12, 14] })
            }
        }
        return rows
    }
    function test_tabSignsClearOfFrets(data) {
        const s = make(tabComponent, { width: data.width, lineSpacing: 20, bars: [0, 2],
                                       notes: eighths(data.frets, data.technique, data.string || 1) })
        const frets = Parts.all(s, function (c) { return c.modelData !== undefined && c.current !== undefined && c.radius !== undefined })
        compare(frets.length, 16)
        const marks = Parts.all(s, function (c) { return c.sign !== undefined && c.drawn })
        compare(marks.length, 8)
        const states = Parts.all(s, function (c) { return c.noteState !== undefined && c.visible })
        compare(states.length, 16)
        const inks = marks.map(function (m) { return inkOf(m, s) })
        for (let i = 0; i < inks.length; i++) {
            compare(inks[i].length, 2, "sign and box")
            for (const ink of inks[i]) {
                for (const fret of frets) {
                    verify(!cuts(ink, rectIn(fret, s)), "mark " + i + " " + JSON.stringify(ink) + " cuts " + JSON.stringify(rectIn(fret, s)))
                }
                for (const state of states) {
                    // Half a pixel more: a state sign's strokes keep inside its square.
                    const r = rectIn(state, s)
                    verify(!cuts(ink, { x: r.x + 0.5, y: r.y + 0.5, w: r.w - 1, h: r.h - 1 }), "mark " + i + " on a state sign")
                }
                for (let k = i + 1; k < inks.length; k++) {
                    verify(!inks[k].some(function (o) { return cuts(ink, o) }), "marks " + i + " and " + k)
                }
            }
        }
    }

    // What the signs of a tab line must keep clear of: every number, finger and state sign.
    function tabProblems(s, notes) {
        const lines = Drawn.lines(tc, s)
        const problems = []
        const step = function (what, a, b) {
            if (cuts(a, b)) {
                problems.push(what + " " + Math.round(a.x) + "," + Math.round(a.y) + " / " + Math.round(b.x) + "," + Math.round(b.y))
            }
        }
        const boxes = Parts.all(s, function (c) { return c.modelData !== undefined && c.current !== undefined && c.radius !== undefined })
        const fixed = boxes.map(function (b) { return rectIn(b, s) })
        for (const c of Parts.all(s, function (c) { return c.noteState !== undefined && c.visible })) {
            const r = rectIn(c, s)
            fixed.push({ x: r.x + 0.5, y: r.y + 0.5, w: r.w - 1, h: r.h - 1 })
        }
        const marks = Parts.all(s, function (c) { return c.sign !== undefined && c.drawn && c.signVisible })
        const inks = marks.map(function (m) { return inkOf(m, s) })
        for (let i = 0; i < inks.length; i++) {
            for (const ink of inks[i]) {
                for (const f of fixed) {
                    step("mark " + i + " " + marks[i].sign, ink, f)
                }
                for (let k = i + 1; k < inks.length; k++) {
                    for (const other of inks[k]) {
                        step("marks " + i + " " + k, ink, other)
                    }
                }
                if (ink.x < 0 || ink.x + ink.w > s.width || ink.y < 0) {
                    problems.push("outside " + marks[i].sign + " " + JSON.stringify(ink))
                }
            }
        }
        return problems.concat(lostLinks(s, notes, boxes))
    }
    // "h" and "p" stay between the note before on the string and their own, or over that one.
    function lostLinks(s, notes, boxes) {
        const frets = Drawn.page(tc, s).frets
        const problems = []
        for (const box of boxes) {
            const i = box.modelData.index, t = notes[i].technique
            if (t !== "hammer" && t !== "pull") {
                continue
            }
            const mark = Parts.all(box, function (c) { return c.sign !== undefined })[0]
            const centre = mark.mapToItem(s, mark.signWidth / 2, 0).x
            const before = notes.slice(0, i).map(function (n) { return n.string }).lastIndexOf(notes[i].string)
            const from = Math.min(frets[i].x - s.ls * 1.5, before >= 0 ? frets[before].x : Infinity)
            if (centre < from - 1 || centre > frets[i].x + 1) {
                problems.push("lost " + mark.sign + " of note " + i + ": " + centre + " not in " + from + ".." + frets[i].x)
            }
        }
        return problems
    }
    function line(spec) {
        return spec.map(function (n, i) {
            return { time: i * 0.25, duration: 0.25, beats: 0.5, string: n[0], fret: n[1], technique: n[2],
                     techniqueResult: n[2] ? "unheard" : "", state: "missed" }
        })
    }

    function test_tabSignsOnOtherStrings_data() {
        return [
            { tag: "hammer under pop", width: 515, ls: 14, spec: [[0, 5, "slap"], [2, 7, "pop"], [0, 7, "hammer"], [2, 7, "pop"]] },
            { tag: "pull under high number", width: 515, ls: 14, spec: [[0, 5, "slide"], [3, 7], [0, 7, "pull"], [3, 7]] },
            { tag: "slide before two digits above", width: 700, ls: 20, spec: [[1, 5, "slide"], [2, 12], [1, 5, "slide"], [2, 12]] }
        ]
    }
    function test_tabSignsOnOtherStrings(data) {
        const notes = line(data.spec.concat(data.spec, data.spec, data.spec))
        const s = make(tabComponent, { width: data.width, lineSpacing: data.ls, bars: [0, 2], notes: notes })
        compare(tabProblems(s, notes).slice(0, 3), [])
    }

    // Every pair of strings and techniques, one and two digits, 1.7 to 3 spacings apart, and
    // mixed lines from a fixed seed.
    function test_tabSignsAnySequence_data() {
        return [{ tag: "1.7", width: 515 }, { tag: "2", width: 570 }, { tag: "2.4", width: 670 }, { tag: "3", width: 800 }]
    }
    function test_tabSignsAnySequence(data) {
        const s = make(tabComponent, { width: data.width, lineSpacing: 14, bars: [0, 2] })
        const techniques = ["slide", "pop", "hammer", "pull", ""]
        const lines = []
        for (let a = 0; a < 4; a++) {
            for (let b = 0; b < 4; b++) {
                for (let t = 0; t < 25; t += (a + b) % 2 === 0 ? 1 : 3) {
                    const fret = (t + a) % 2 === 0 ? 5 : 12
                    const four = [[a, fret, techniques[t % 5]], [b, 17 - fret, techniques[Math.floor(t / 5)]],
                                  [a, 7, techniques[(t + 2) % 5]], [b, fret, techniques[t % 5]]]
                    lines.push(four.concat(four, four, four))
                }
            }
        }
        let seed = 1
        const next = function (n) {
            seed = (seed * 48271) % 2147483647
            return seed % n
        }
        for (let m = 0; m < 100; m++) {
            const mixed = []
            for (let i = 0; i < 16; i++) {
                mixed.push([next(4), [0, 7, 12, 24][next(4)], techniques[next(5)]])
            }
            lines.push(mixed)
        }
        for (const spec of lines) {
            const notes = line(spec)
            s.notes = notes
            const found = tabProblems(s, notes)
            if (found.length > 0) {
                fail(JSON.stringify(spec.slice(0, 4)) + " " + found.slice(0, 3).join("; "))
            }
        }
    }

    function test_techniqueClearOfState_data() {
        return [{ tag: "4", sp: 4 }, { tag: "5", sp: 5 }, { tag: "6", sp: 6 }, { tag: "10", sp: 10 }]
    }
    function test_techniqueClearOfState(data) {
        const s = make(bassComponent, { staffSpace: data.sp, bars: [0, 4], barsPerSystem: 1, chords: [{ time: 0, text: "Am7" }],
            notes: [{ time: 0, beats: 2, midi: 33, technique: "hammer", state: "missed", techniqueResult: "unheard" }] })
        const mark = Parts.all(s, function (c) { return c.sign !== undefined && c.drawn })[0]
        const state = Parts.all(s, function (c) { return c.noteState === "missed" && c.visible })[0]
        const chord = textsOf(s, "Am7")[0]
        for (const ink of inkOf(mark, s)) {
            verify(!cuts(ink, rectIn(state, s)), JSON.stringify(ink) + " " + JSON.stringify(rectIn(state, s)))
            verify(!cuts(ink, rectIn(chord, s)), "chord")
        }
    }

    // A lane at its implicit height, with a rehearsal mark: no binding loop, default labels.
    function test_laneImplicitHeight() {
        failOnWarning(/Binding loop/)
        for (const strings of [4, 6]) {
            const l = make(laneComponent, { strings: strings, bars: [{ time: 0, section: "Refrain" }, { time: 2 }] })
            compare(l.labelScale, 1, strings + " strings")
            l.bars = [0, 2]
            compare(l.labelScale, 1)
        }
    }

    // `onsets`: per time a list of [string, fret, technique, result].
    function chords(onsets) {
        const notes = []
        onsets.forEach(function (onset, i) {
            for (const n of onset) {
                notes.push({ time: i * 0.25, duration: 0.25, beats: 0.5, string: n[0], fret: n[1], technique: n[2],
                             techniqueResult: n[3] !== undefined ? n[3] : n[2] ? "unheard" : "", state: "missed" })
            }
        })
        return notes
    }
    // Sixteen eighths, two strings each, a sign on both every other time.
    function doubleStops(first, second) {
        const onsets = []
        for (let i = 0; i < 16; i++) {
            const fret = i % 2 === 0 ? 12 : 14, sign = i % 2 === 0
            onsets.push([[3, fret, sign ? second : "", sign ? "played" : ""], [2, fret, sign ? first : ""]])
        }
        return chords(onsets)
    }
    function test_tabSignsOnChords_data() {
        const rows = []
        for (const width of [515, 570, 670]) {
            for (const pair of [["slide", "hammer"], ["hammer", "pull"], ["slap", "pop"], ["slide", "slide"]]) {
                for (const low of [false, true]) {
                    rows.push({ tag: pair.join("+") + " " + width + (low ? " low on top" : ""), width: width,
                                first: pair[0], second: pair[1], low: low })
                }
            }
        }
        return rows
    }
    function test_tabSignsOnChords(data) {
        const notes = doubleStops(data.first, data.second)
        const s = make(tabComponent, { width: data.width, lineSpacing: 14, bars: [0, 2], lowStringOnTop: data.low,
                                       notes: notes })
        compare(tabProblems(s, notes).slice(0, 3), [])
    }

    // One to four notes at a time.
    function test_tabSignsOnAnyChord_data() {
        return [{ tag: "1.7", width: 515 }, { tag: "2", width: 570 }, { tag: "2.4", width: 670 }, { tag: "3", width: 800 }]
    }
    function test_tabSignsOnAnyChord(data) {
        const s = make(tabComponent, { width: data.width, lineSpacing: 14, bars: [0, 2] })
        const techniques = ["slide", "pop", "hammer", "pull", "dead", ""]
        let seed = 7
        const next = function (n) {
            seed = (seed * 48271) % 2147483647
            return seed % n
        }
        for (let m = 0; m < 60; m++) {
            const onsets = []
            for (let i = 0; i < 16; i++) {
                const first = next(4)
                const onset = []
                for (let k = next(4); k >= 0; k--) {
                    onset.push([(first + k) % 4, [0, 7, 12, 24][next(4)], techniques[next(6)]])
                }
                onsets.push(onset)
            }
            const notes = chords(onsets)
            s.lowStringOnTop = m % 2 === 1
            s.notes = notes
            const found = tabProblems(s, notes)
            if (found.length > 0) {
                fail(JSON.stringify(onsets.slice(0, 3)) + " " + found.slice(0, 3).join("; "))
            }
        }
    }
    // Of two signs stacked above the staff, the one of the string drawn higher stands higher.
    function test_stackFollowsStrings_data() {
        return [{ tag: "high on top", low: false, upper: "hammer", lower: "slap" },
                { tag: "low on top", low: true, upper: "slap", lower: "hammer" }]
    }
    function test_stackFollowsStrings(data) {
        const onsets = []
        for (let i = 0; i < 16; i++) {
            const sign = i % 2 === 0
            onsets.push([[0, 12, sign ? "slap" : "", sign ? "played" : ""], [1, 12, sign ? "hammer" : ""]])
        }
        // Narrow enough that no font leaves room between the notes: both signs of a time go up.
        const s = make(tabComponent, { width: 260, lineSpacing: 14, bars: [0, 2], lowStringOnTop: data.low,
                                       notes: chords(onsets) })
        const tops = function (t) { return marksOf(s, t).map(function (m) { return m.mapToItem(s, 0, 0).y }) }
        const upper = tops(data.upper), lower = tops(data.lower)
        compare(upper.length, 8)
        // Stacked: clear of the state signs, over the first staff line.
        const above = s.staffTop - s.ls * 1.8
        let stacked = 0
        for (let i = 0; i < 8; i++) {
            if (upper[i] < above && lower[i] < above) {
                stacked++
                verify(upper[i] < lower[i], i + ": " + upper[i] + " " + lower[i])
            }
        }
        verify(stacked > 0, "none stacked: " + upper + " / " + lower)
    }
    // A dead strum says it with its x, no signs and no row above.
    function test_deadStrum() {
        const strum = [0, 1, 2, 3].map(function (string) { return [string, 0, "dead", ""] })
        const s = make(tabComponent, { bars: [0, 2], notes: chords([strum]) })
        const plain = make(tabComponent, { bars: [0, 2], notes: chords([[[0, 0, ""]]]) })
        compare(s.implicitHeight, plain.implicitHeight)
        compare(Parts.all(s, function (c) { return c.sign === "x" && c.drawn }).length, 0)
        s.setTechniqueResult(1, "played")
        compare(Parts.all(s, function (c) { return c.sign === "x" && c.drawn }).length, 1, "framed")
    }
    // Only signs that are drawn make room, and no list is no error.
    function test_rowOnlyForSigns() {
        const note = function (t) { return chords([[[0, 3, t, ""]]]) }
        const s = make(tabComponent, { bars: [0, 2], notes: note("") })
        const height = s.implicitHeight
        s.notes = note("bend")
        compare(s.implicitHeight, height, "unknown technique")
        s.notes = note("hammer")
        verify(s.implicitHeight > height)
        failOnWarning(/TypeError/)
        s.notes = null
        compare(s.implicitHeight, height)
        s.notes = undefined
        compare(s.implicitHeight, height)
    }
    function test_tabTriplets() {
        const s = make(tabComponent, { bars: [0, 2], notes: [] })
        compare(s.rhythmOf(1 / 3).level, 1, "an eighth triplet has one beam")
        compare(s.rhythmOf(2 / 3).level, 0)
        compare(s.rhythmOf(1 / 6).level, 2)
        compare(s.rhythmOf(0.25).level, 2)
        const notes = [0, 1, 2].map(function (i) {
            return { time: i / 6, duration: 1 / 6, beats: 1 / 3, string: 0, fret: 3 }
        })
        s.notes = notes
        const flags = Drawn.page(tc, s).flags
        compare(flags.map(function (f) { return f.glyph }), [String.fromCharCode(0xE883)], "one 3 over the beam")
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

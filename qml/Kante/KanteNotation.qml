import QtQuick

/**
 * What the note views ask of a written note (KanteBassStaff, KanteTabStaff, KanteTabLane):
 * spelling, note value, rhythm, tempo, the fret as written, endings, the note before on the
 * same string, the shape of a bow and the path of a tablature line's ink.
 * Has no look of its own.
 */
QtObject {
    readonly property var letterPc: [0, 2, 4, 5, 7, 9, 11]

    /** -1, 0 or 1: what the key signature `fifths` does to `letter` (0..6, C..B). */
    function keyAlter(letter, fifths) {
        const sharps = [3, 0, 4, 1, 5, 2, 6], flats = [6, 2, 5, 1, 4, 0, 3]
        const f = Math.max(-7, Math.min(7, fifths))
        const signs = f > 0 ? sharps : flats
        if (signs.slice(0, Math.abs(f)).indexOf(letter) < 0) {
            return 0
        }
        return f > 0 ? 1 : -1
    }

    /**
     * {letter 0..6 (C..B), alter -2..2, octave, pos} of a MIDI pitch; pos 0 = bottom line (G2).
     * A `note` with `letter` and `alter` is spelled as written, else the key `fifths` decides.
     */
    function spell(midi, fifths, note) {
        const best = written(note) || guess(midi, fifths)
        // The octave is the letter's: MIDI 60 as B♯ is B♯3, MIDI 59 as C♭ is C♭4.
        best.octave = Math.floor((midi - best.alter) / 12) - 1
        best.pos = best.octave * 7 + best.letter - 18
        return best
    }
    /** The written spelling of a note, null without both fields. */
    function written(note) {
        if (!note || note.letter === undefined || note.letter === null || note.alter === undefined || note.alter === null) {
            return null
        }
        return { letter: Number(note.letter), alter: Number(note.alter) }
    }
    /** A spelling in the key, else a natural, else a sharp or flat as the key leans. */
    function guess(midi, fifths) {
        const pc = ((midi % 12) + 12) % 12
        const found = []
        for (let l = 0; l < 7; l++) {
            // The nearest way round the octave: -6..6.
            const a = (pc - letterPc[l] + 18) % 12 - 6
            if (Math.abs(a) <= 1) {
                found.push({ letter: l, alter: a })
            }
        }
        const lean = fifths < 0 ? -1 : 1
        return found.find(function (s) { return s.alter === keyAlter(s.letter, fifths) })
            || found.find(function (s) { return s.alter === 0 })
            || found.find(function (s) { return s.alter === lean })
            || { letter: 0, alter: 0 }
    }

    /** Note value of a duration in quarters: {type 0 whole .. 5 32nd, dots, triplet}. */
    function valueOf(beats) {
        const b = Number(beats) || 0
        const bases = [4, 2, 1, 0.5, 0.25, 0.125]
        for (let i = 0; i < bases.length; i++) {
            if (Math.abs(b - bases[i]) < 1e-3) { return { type: i, dots: 0, triplet: false } }
            if (Math.abs(b - bases[i] * 1.5) < 1e-3) { return { type: i, dots: 1, triplet: false } }
            if (Math.abs(b - bases[i] * 1.75) < 1e-3) { return { type: i, dots: 2, triplet: false } }
            if (Math.abs(b - bases[i] * 2 / 3) < 1e-3) { return { type: i, dots: 0, triplet: true } }
        }
        for (let k = 0; k < bases.length; k++) {
            if (b >= bases[k]) { return { type: k, dots: 0, triplet: false } }
        }
        return { type: 5, dots: 0, triplet: false }
    }

    /** Rhythm of a duration in quarters: {level: beams/flags (0 none), stem: 0 none / 1 short / 2 full, dot}. */
    function rhythmOf(beats) {
        const b = Number(beats) || 0
        const bases = [[4, 0, 0], [2, 0, 1], [1, 0, 2], [0.5, 1, 2], [0.25, 2, 2], [0.125, 3, 2]]
        for (let i = 0; i < bases.length; i++) {
            const base = bases[i][0]
            if (Math.abs(b - base * 1.5) < 1e-3) {
                return { level: bases[i][1], stem: bases[i][2], dot: true }
            }
            if (b >= base - 1e-3) {
                return { level: bases[i][1], stem: bases[i][2], dot: false }
            }
        }
        return { level: 3, stem: 2, dot: false }
    }

    /** The fret as written: a ghost note's in parentheses (1.31), a dead note's as x (1.32). */
    function fretText(fret, technique) {
        if (technique === "dead") {
            return "x"
        }
        const text = fret !== undefined ? String(fret) : ""
        return technique === "ghost" && text !== "" ? "(" + text + ")" : text
    }

    /**
     * Per note the index of the one before it on the same string, -1 for none: where a
     * hammer-on or pull-off comes from. Notes without `string` count as one string.
     */
    function previousOnString(notes) {
        const last = ({})
        const before = []
        for (let i = 0; notes && i < notes.length; i++) {
            const s = String(notes[i].string)
            before.push(last[s] !== undefined ? last[s] : -1)
            last[s] = i
        }
        return before
    }
    /** Hammer-on and pull-off link a note to the one before. */
    function isLinked(technique) {
        return technique === "hammer" || technique === "pull"
    }
    /**
     * Where the hammer-on or pull-off of note i comes from, `boxes` holding the notes of the
     * line so far: {fromX, the x of that note, NaN when it is not on the line; crowded, a sign
     * right of its fret ("sl", "S", "P") reaches into the middle between the two}.
     */
    function linkOf(notes, before, i, boxes) {
        const p = isLinked(notes[i].technique) ? before[i] : -1
        return { fromX: p >= 0 && boxes[p] ? boxes[p].x : NaN,
                 crowded: p >= 0 && ["slide", "slap", "pop"].indexOf(String(notes[p].technique)) >= 0 }
    }

    /**
     * Seconds per quarter, from the notes (median of time step / beats; 0.5 without): sizes a
     * bar when none or only the start of the last one is given.
     */
    function guessTempo(ns) {
        const steps = []
        for (let k = 0; ns && k + 1 < ns.length; k++) {
            const beats = Number(ns[k].beats) || 0
            if (beats > 0 && Number(ns[k + 1].time) > Number(ns[k].time)) {
                steps.push((Number(ns[k + 1].time) - Number(ns[k].time)) / beats)
            }
        }
        steps.sort(function (a, b) { return a - b })
        return steps.length ? steps[Math.floor(steps.length / 2)] : 0.5
    }
    /** When the last note or rest ends, at `spq` seconds per quarter. */
    function lastSound(ns, rs, spq) {
        let end = 0
        for (let k = 0; ns && k < ns.length; k++) {
            end = Math.max(end, Number(ns[k].time) + (Number(ns[k].beats) || 0) * spq)
        }
        for (let r = 0; rs && r < rs.length; r++) {
            end = Math.max(end, Number(rs[r].time) + (Number(rs[r].beats) || 0) * spq)
        }
        return end
    }
    /** A note's rhythm, with its x and bar: one onset (more notes at the same time join it). */
    function onsetOf(n, i, t, x, b, bar) {
        const dur = Math.max(0, Number(n.duration) || 0)
        const beats = Number(n.beats) || 0
        const spq = dur > 0 && beats > 0 ? dur / beats : (bar.end - bar.time) / 4
        return { t: t, x: x, bar: b, beat: Math.floor((t - bar.time) / spq + 1e-3),
                 r: rhythmOf(beats > 0 ? beats : dur / spq), indices: [i] }
    }

    /** Endings of a bar as a sorted list of numbers ≥ 1: [1, 2] stays, 2 becomes [2], none []. */
    function endingsOf(e) {
        // A list from QML or C++ is not always a JS Array: test for a length.
        const list = e === undefined || e === null ? [] : (typeof e === "object" && e.length !== undefined ? e : [e])
        const out = []
        for (let i = 0; i < list.length; i++) {
            const n = Math.round(Number(list[i]))
            if (n >= 1 && out.indexOf(n) < 0) {
                out.push(n)
            }
        }
        return out.sort(function (a, b) { return a - b })
    }

    /** A filled bow from (x0, y0) to (x1, y1), `hgt` deep and `th` thick (both negative: upwards). */
    function curve(x0, y0, x1, y1, hgt, th) {
        const dx = (x1 - x0) / 3
        return "M " + x0 + " " + y0
            + " C " + (x0 + dx) + " " + (y0 + hgt) + " " + (x1 - dx) + " " + (y1 + hgt) + " " + x1 + " " + y1
            + " C " + (x1 - dx) + " " + (y1 + hgt - th) + " " + (x0 + dx) + " " + (y0 + hgt - th) + " " + x0 + " " + y0 + " Z"
    }

    /**
     * The signs of a key signature going from key `from` to `to`, left to right.
     * [{pos, sign: 1 sharp, -1 flat, 0 natural}], pos as in spell() (0 = bottom line).
     * Naturals never mix with new signs (owner's rule, 1.27): only a change to C shows
     * naturals, for all of the old key; every other change shows just the new key.
     */
    function keySigns(from, to) {
        const sharpPos = [6, 3, 7, 4, 1, 5, 2], flatPos = [2, 5, 1, 4, 0, 3, -1]
        const out = []
        if (from !== to && from !== 0 && to === 0) {
            for (let c = 0; c < Math.abs(from); c++) {
                out.push({ pos: (from > 0 ? sharpPos : flatPos)[c], sign: 0 })
            }
        }
        for (let k = 0; k < Math.abs(to); k++) {
            out.push({ pos: (to > 0 ? sharpPos : flatPos)[k], sign: to > 0 ? 1 : -1 })
        }
        return out
    }

    /** SVG path of the bar lines, stems and beams of a layout: one shape instead of hundreds of rectangles. */
    function inkPath(lines) {
        let d = ""
        for (const r of lines) {
            if (r.kind === "line") {
                continue
            }
            const w = Math.max(1, r.w), h = Math.max(1, r.h)
            d += "M" + Math.round(r.x) + " " + Math.round(r.y) + "h" + w + "v" + h + "h" + (-w) + "z"
        }
        return d
    }

    /**
     * Sets on each fret of a tab line what stands to its right: `step`, the way to the next
     * onset, and `edge`, the left side of its widest number; both end at `end` on the last.
     */
    function setRoom(frets, end, ls) {
        // The box of a fret number: mono digits at 0.9 ls (0.54 ls each) and 0.3 ls around.
        const half = function (f) { return (f.text.length * 0.54 + 0.3) * ls / 2 }

        let edge = end, nextX = end, widest = 0
        for (let i = frets.length - 1; i >= 0; i--) {
            const f = frets[i]
            f.edge = edge
            f.step = nextX - f.x
            widest = Math.max(widest, half(f))
            if (i === 0 || f.time - frets[i - 1].time > 1e-3) {
                nextX = f.x
                edge = f.x - widest
                widest = 0
            }
        }
    }
    /**
     * Where the technique sign of fret `f` stands so that it covers no number: {x from the
     * left of its number's box (`own` wide), row: 0 beside the number, else that many sign
     * heights above the box, above: the box of "unheard" (`box` wide) over the sign}.
     * "h" and "p" stand between the two notes, the others right of their number.
     */
    function markPlace(f, own, sign, box, ls) {
        if (!isLinked(f.technique)) {
            const room = f.edge - f.x - own / 2
            if (sign <= room) {
                return { x: own, row: 0, above: sign + box > room }
            }
            return { x: (own + f.step - sign) / 2, row: 1, above: true }
        }

        const back = f.x - f.fromX
        // Clear of the state sign over this note.
        const before = { x: -sign - ls * 0.1, row: 0, above: true }
        if (isNaN(back)) {
            return before
        }
        // A sign right of the number before takes up to 2.1 ls of the way; over it is its box.
        const mid = (own - back - sign) / 2
        if (back - own < sign + (f.crowded ? 2.1 * ls : 0)) {
            return { x: mid, row: f.crowded ? 2.8 : 1, above: !f.crowded }
        }
        return f.crowded ? before : { x: mid, row: 0, above: mid + sign + box > 0 }
    }
}

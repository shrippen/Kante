import QtQuick

/**
 * The words of the note views, without a look: note states, playing techniques and their results,
 * deviations in cents, rehearsal marks. KanteStyle holds the one instance and hands every name on
 * (`KanteStyle.noteStateNames`), so an app sets its translations and reads the texts there.
 */
QtObject {
    /** Words for the note states (screen readers, legends); an app sets its translations once. */
    property var noteStateNames: ({
        pending: "Offen", hit: "Getroffen", wrong: "Falscher Ton",
        missed: "Verpasst", early: "Zu früh", late: "Zu spät", offpitch: "Unsauber"
    })
    /** Unit after a cents value ("+32 ct"); an app may translate it. */
    property string centsUnit: "ct"
    /** A deviation in cents as text: "+32 ct", "−18 ct" (true minus), "0 ct"; "" when not a number. */
    function centsText(cents) {
        var c = Number(cents)
        if (cents === undefined || cents === null || cents === "" || !isFinite(c)) {
            return ""
        }
        var r = Math.round(c)
        return (r < 0 ? "\u2212" : r > 0 ? "+" : "") + Math.abs(r) + " " + centsUnit
    }
    function noteStateName(state) {
        var n = noteStateNames && noteStateNames[state]
        return n !== undefined ? String(n) : String(noteStateNames && noteStateNames.pending || "")
    }
    /**
     * Words for playing techniques (Kante 1.31, KanteTechniqueMark): keys slide, hammer, pull,
     * slap, pop, ghost, dead (1.32, a dead note). An app sets its translations once, like
     * noteStateNames.
     */
    property var techniqueNames: ({
        slide: "Slide", hammer: "Hammer-on", pull: "Pull-off", slap: "Slap", pop: "Pop", ghost: "Ghost Note",
        dead: "Dead Note"
    })
    /** Name of a technique key; "" for an unknown key. */
    function techniqueName(key) {
        var n = techniqueNames && techniqueNames[key]
        return n !== undefined ? String(n) : ""
    }
    /** Words for how a technique was played (1.31): played, other, unheard. */
    property var techniqueResultNames: ({
        played: "Technik gespielt", other: "Andere Technik", unheard: "Technik nicht gehört"
    })
    /** Name of a technique result; "" for none or an unknown one. */
    function techniqueResultName(r) {
        var n = techniqueResultNames && techniqueResultNames[r]
        return n !== undefined ? String(n) : ""
    }
    /**
     * Screen-reader text of technique results (1.31): "Technik gespielt 3, Andere Technik 1"
     * from counts by result; "" when there are none.
     */
    function techniqueCountsText(counts) {
        var parts = []
        ;["played", "other", "unheard"].forEach(function (r) {
            if (counts && counts[r]) {
                parts.push(techniqueResultName(r) + " " + counts[r])
            }
        })
        return parts.join(", ")
    }
    /**
     * Rehearsal marks (Kante 1.50): the part names of one bar as one label. A name or a list
     * of names; blanks and repeats are left out, the rest joined with " · ":
     *   "Intro"                 "Intro"
     *   ["Refrain", "B"]        "Refrain · B"
     *   undefined, [], [""]     ""
     */
    function rehearsalText(names) {
        if (names === undefined || names === null) {
            return ""
        }
        // A list from QML or C++ is not always a JS Array: test for a length.
        const list = typeof names === "string" || names.length === undefined ? [names] : names
        const out = []
        for (let i = 0; i < list.length; i++) {
            const n = list[i] === undefined || list[i] === null ? "" : String(list[i]).trim()
            if (n !== "" && out.indexOf(n) < 0) {
                out.push(n)
            }
        }
        return out.join(" \u00b7 ")
    }
    /** A rehearsal mark for screen readers (1.50), %1 the label: "Teil Refrain · B". An app translates it once. */
    property string partText: "Teil %1"
}

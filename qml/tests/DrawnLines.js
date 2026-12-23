// What the two staffs draw, for their tests: the lines on show, read from the delegates.
// Positions count within their line. Example: page(tc, staff).frets, lines(tc, staff)[1].lay

/** The delegates of the lines on show, top first; lays out what a change left pending. */
function lines(tc, staff) {
    tc.wait(0)
    // Not tc.findChild: some test files have one of their own.
    const view = Array.from(staff.children).find(function (c) { return c.objectName === "staffLines" })
    view.forceLayout()

    const first = Math.floor(staff.firstBar / staff.perSystem)
    const count = staff.shownSystems !== undefined ? staff.shownSystems : Math.max(1, staff.systems)
    const out = []
    for (let i = 0; i < view.contentItem.children.length; i++) {
        const c = view.contentItem.children[i]
        if (c.lineIndex >= first && c.lineIndex < first + count && c.lineIndex * staff.perSystem < staff.barList.length) {
            out.push(c)
        }
    }
    return out.sort(function (a, b) { return a.lineIndex - b.lineIndex })
}

/** The layouts of all lines on show as one: lists in line order, `boxes` by note. */
function page(tc, staff) {
    const out = {}
    for (const line of lines(tc, staff)) {
        for (const key in line.lay) {
            if (key === "boxes") {
                out[key] = Object.assign(out[key] || {}, line.lay[key])
                continue
            }
            out[key] = (out[key] || []).concat(line.lay[key])
        }
    }
    return out
}

/** The loop parts of all lines on show, top first. */
function loops(tc, staff) {
    return lines(tc, staff).reduce(function (all, line) { return all.concat(line.loops) }, [])
}

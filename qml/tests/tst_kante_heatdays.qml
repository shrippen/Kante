import QtQuick
import QtTest
import Kante

/**
 * KanteCalendarHeatmap counts its days without a JS Date per day: the days, which are shown and
 * the month names must equal what Date gives, across leap days, summer time and new year, for
 * either first weekday. Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteHeatDays"
    width: 1600
    height: 300
    visible: true
    when: windowShown

    Component { id: heatComponent; KanteCalendarHeatmap { locale: Qt.locale("de_DE") } }

    function iso(d) {
        const p = n => (n < 10 ? "0" : "") + n
        return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate())
    }

    function test_days_data() {
        const rows = []
        const ends = [[2024, 1, 29], [2024, 2, 31], [2026, 2, 29], [2026, 9, 25], [2026, 11, 31], [2027, 0, 1], [2028, 1, 29]]
        for (const e of ends) {
            for (const weeks of [1, 3, 26, 261]) {
                for (const first of [Locale.Monday, Locale.Sunday]) {
                    rows.push({ tag: e.join("-") + " w" + weeks + " f" + first, end: e, weeks: weeks, first: first })
                }
            }
        }
        return rows
    }

    function test_days(data) {
        const end = new Date(data.end[0], data.end[1], data.end[2], 9)
        const h = createTemporaryObject(heatComponent, tc, { endDate: end, weeks: data.weeks, firstDayOfWeek: data.first })
        compare(h.cells.length, data.weeks * 7)

        // Reference: a Date per day, as before
        const months = []
        for (let w = 0; w < data.weeks; w++) {
            for (let r = 0; r < 7; r++) {
                const d = h.dayAt(w, r)
                const c = h.cells[w * 7 + r]
                compare(c.iso, iso(d), "day " + (w * 7 + r))
                compare(c.shown, h.shown(w, r), "shown " + c.iso)
                if (d.getDate() === 1 && d <= h.lastDay) {
                    months.push(w + ":" + d.getMonth())
                }
            }
        }
        if (months.length === 0 || Number(months[0].split(":")[0]) >= 3) {
            const last = h.dayAt(0, 6) > h.lastDay ? h.lastDay : h.dayAt(0, 6)
            months.unshift("0:" + last.getMonth())
        }
        compare(h.monthLabels().map(l => l.week + ":" + l.month), months)
    }
}

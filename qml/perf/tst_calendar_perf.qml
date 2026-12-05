import QtQuick
import QtTest
import Kante

/**
 * Create time of KanteCalendarHeatmap, half a year (the default) and Mitori's "All years" (five
 * years, 261 weeks), and of a KanteCalendarGrid month (the date field's popup). Not in the
 * normal suite (timings flicker). Run:
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -import qml -input qml/perf/tst_calendar_perf.qml
 * Prints ms per instance (fastest of five rounds). With a JS Date per day (twice: the days and
 * the month names) half a year took about 18 ms and five years about 180 ms; the month grid,
 * with its fonts per cell and dot and bar rows in every cell, about 6.2 ms. The budgets sit
 * between that and what is needed now.
 */
TestCase {
    id: tc
    name: "CalendarPerf"
    width: 1600
    height: 400
    when: windowShown

    readonly property int rounds: 5
    readonly property int count: 20

    Component { id: heatComponent; KanteCalendarHeatmap { endDate: new Date(2026, 11, 5) } }
    Component { id: gridComponent; KanteCalendarGrid { width: 300; year: 2026; month: 12; holidays: [24, 25]; dots: ({ 3: ["accent"] }) } }

    function fastest(component, props) {
        let best = Infinity
        for (let r = 0; r < rounds; r++) {
            const t = Date.now()
            for (let i = 0; i < count; i++) {
                component.createObject(tc, props).destroy()
            }
            best = Math.min(best, (Date.now() - t) / count)
        }
        return best
    }

    function test_create_data() {
        return [
            { tag: "heatmap half year", component: heatComponent, props: { weeks: 26 }, budget: 13 },
            { tag: "heatmap five years", component: heatComponent, props: { weeks: 261 }, budget: 125 },
            { tag: "month grid", component: gridComponent, props: {}, budget: 5.5 }
        ]
    }

    function test_create(data) {
        fastest(data.component, data.props)     // compile and warm up
        const ms = fastest(data.component, data.props)
        console.log(data.tag, "create", ms.toFixed(2), "ms")
        verify(ms < data.budget, data.tag + ": " + ms.toFixed(2) + " ms, budget " + data.budget)
    }
}

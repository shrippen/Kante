import QtQuick
import QtTest
import Kante

/** KanteCalendarGrid.sweepable: a drag over days picks a stretch of them. */
Item {
    id: stage
    width: 400
    height: 400

    Component {
        id: calendar
        KanteCalendarGrid { year: 2026; month: 10 }
    }

    TestCase {
        name: "CalendarSweep"
        when: windowShown

        function cleanup() {
            KanteStyle.kind = KanteStyle.Kind.System
        }

        Component {
            id: sweepSpy
            SignalSpy { }
        }

        function test_calendarGridSweepsDays() {
            KanteStyle.kind = KanteStyle.Kind.Kante
            const c = createTemporaryObject(calendar, stage, { width: 280, sweepable: true })
            const swept = createTemporaryObject(sweepSpy, stage, { target: c, signalName: "daysSwept" })
            const clicked = createTemporaryObject(sweepSpy, stage, { target: c, signalName: "dayClicked" })
            // offset 3: day 6 is cell 8, day 15 is cell 17
            const from = findChild(c, "calendarCell17")
            const to = findChild(c, "calendarCell8")
            const middle = item => item.mapToItem(c, item.width / 2, item.height / 2)
            const [start, end] = [middle(from), middle(to)]

            // Backwards, across weeks: the days between are tinted while it runs.
            mousePress(c, start.x, start.y)
            mouseMove(c, (start.x + end.x) / 2, (start.y + end.y) / 2, -1, Qt.LeftButton)
            mouseMove(c, end.x, end.y, -1, Qt.LeftButton)
            verify(findChild(c, "calendarCell12").inRange)
            verify(!findChild(c, "calendarCell18").inRange)
            mouseRelease(c, end.x, end.y)
            compare(swept.count, 1)
            compare(swept.signalArguments[0][0], 6)
            compare(swept.signalArguments[0][1], 15)
            compare(clicked.count, 0)
            verify(!findChild(c, "calendarCell12").inRange)

            // Off the month it ends at its last day.
            mousePress(c, start.x, start.y)
            mouseMove(c, start.x + 20, start.y + 20, -1, Qt.LeftButton)
            mouseMove(c, 275, c.height + 40, -1, Qt.LeftButton)
            mouseRelease(c, 275, c.height + 40)
            compare(swept.count, 2)
            compare(swept.signalArguments[1][0], 15)
            compare(swept.signalArguments[1][1], 31)

            // A tap stays a tap.
            mouseClick(c, end.x, end.y)
            compare(clicked.count, 1)
            compare(swept.count, 2)
        }

        function test_calendarGridSweepsOnlyWhenAsked() {
            const c = createTemporaryObject(calendar, stage, { width: 280 })
            const swept = createTemporaryObject(sweepSpy, stage, { target: c, signalName: "daysSwept" })
            mousePress(c, 60, 60)
            mouseMove(c, 120, 90, -1, Qt.LeftButton)
            mouseMove(c, 180, 120, -1, Qt.LeftButton)
            mouseRelease(c, 180, 120)
            compare(swept.count, 0)
        }
    }
}

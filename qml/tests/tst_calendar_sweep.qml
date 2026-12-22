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

    Component {
        id: otherWindow
        // Of its own: a child window leaves the focus with its parent.
        Window { width: 100; height: 100; transientParent: null }
    }

    // A page that takes a longer drag for itself.
    Component {
        id: greedyPage
        Item {
            property alias grid: inner
            width: 280
            height: 300
            KanteCalendarGrid { id: inner; width: 280; year: 2026; month: 10; sweepable: true }
            DragHandler {
                target: null
                dragThreshold: 60
                grabPermissions: PointerHandler.CanTakeOverFromAnything
            }
        }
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

        function test_aTakenSweepPicksNothing() {
            const page = createTemporaryObject(greedyPage, stage)
            const swept = createTemporaryObject(sweepSpy, stage, { target: page.grid, signalName: "daysSwept" })
            mousePress(page, 60, 80)
            for (let x = 70; x <= 170; x += 5) {
                mouseMove(page, x, 80 + (x - 60) / 2, -1, Qt.LeftButton)
            }
            compare(swept.count, 0)
            mouseRelease(page, 170, 135)
            compare(swept.count, 0)
            verify(!findChild(page.grid, "calendarCell10").inRange)
        }

        function test_anotherMonthEndsTheSweep() {
            const c = createTemporaryObject(calendar, stage, { width: 280, sweepable: true })
            const swept = createTemporaryObject(sweepSpy, stage, { target: c, signalName: "daysSwept" })
            mousePress(c, 60, 80)
            mouseMove(c, 90, 100, -1, Qt.LeftButton)
            mouseMove(c, 120, 120, -1, Qt.LeftButton)
            c.month = 11
            mouseMove(c, 130, 120, -1, Qt.LeftButton)
            mouseRelease(c, 130, 120)
            compare(swept.count, 0)
        }

        // Begins a sweep, lets `interrupt` happen, lets go; then a whole one counts once.
        function interrupted(interrupt) {
            const c = createTemporaryObject(calendar, stage, { width: 280, sweepable: true })
            const swept = createTemporaryObject(sweepSpy, stage, { target: c, signalName: "daysSwept" })
            const drag = () => {
                mousePress(c, 60, 80)
                mouseMove(c, 90, 100, -1, Qt.LeftButton)
                mouseMove(c, 120, 120, -1, Qt.LeftButton)
            }
            drag()
            verify(findChild(c, "calendarCell10").inRange)
            interrupt(c)
            compare(swept.count, 0)
            verify(!findChild(c, "calendarCell10").inRange)
            mouseRelease(c, 120, 120)
            compare(swept.count, 0)

            c.sweepable = true
            drag()
            mouseRelease(c, 120, 120)
            compare(swept.count, 1)
        }

        function test_losingTheWindowEndsTheSweep() {
            // Only a window that has the focus can lose it.
            stage.Window.window.requestActivate()
            tryCompare(stage.Window.window, "active", true)
            interrupted(() => {
                const other = createTemporaryObject(otherWindow, stage)
                other.show()
                other.requestActivate()
                tryCompare(other, "active", true)
                other.close()
            })
        }

        function test_switchedOffEndsTheSweep() {
            interrupted(c => c.sweepable = false)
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

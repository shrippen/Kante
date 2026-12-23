import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/** The time texts of the bar chart, the week timeline, the transport bar and the track timeline. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteTimeText"
    width: 800
    height: 600
    visible: true
    when: windowShown

    Component { id: barChart; KanteBarChart { width: 300; height: 150; valueFormat: KanteBarChart.ValueFormat.Hours } }
    Component { id: week; KanteWeekTimeline { width: 500 } }
    Component { id: transport; KanteTransportBar { width: 900 } }
    Component { id: tracks; KanteTrackTimeline { width: 700; height: 200; labelWidth: 100 } }

    function make(component, props) {
        return createTemporaryObject(component, tc, props)
    }
    // Every text of an item and its children.
    function texts(item) {
        return Parts.allWithSelf(item, c => typeof c.text === "string" && c.text.length > 0).map(c => c.text)
    }

    // Hours and minutes, rounded to the minute; `value` in hours.
    function test_hourTexts_data() {
        return [
            { tag: "zero", value: 0, text: "0:00" },
            { tag: "below a minute", value: 59.94 / 3600, text: "0:01" },
            { tag: "nearly a minute", value: 59.96 / 3600, text: "0:01" },
            { tag: "nearly an hour", value: 3599.99 / 3600, text: "1:00" },
            { tag: "59.94 h", value: 59.94, text: "59:56" },
            { tag: "59.96 h", value: 59.96, text: "59:58" },
            { tag: "3599.99 h", value: 3599.99, text: "3599:59" },
            { tag: "negative", value: -1.5, text: "-2:-30" },
            { tag: "negative half hour", value: -0.5, text: "-1:-30" }
        ]
    }
    function test_hourTexts(data) {
        compare(make(barChart).format(data.value), data.text)
        compare(make(barChart, { unit: " h" }).format(data.value), data.text + " h")
        compare(make(week).hoursText(data.value), data.text)
    }

    // Minutes and seconds: whole ones, and with tenths for a cut, both cut off.
    function test_transportTexts_data() {
        return [
            { tag: "zero", seconds: 0, whole: "0:00", tenths: "00:00,0" },
            { tag: "59.94", seconds: 59.94, whole: "0:59", tenths: "00:59,9" },
            { tag: "59.96", seconds: 59.96, whole: "0:59", tenths: "00:59,9" },
            { tag: "3599.99", seconds: 3599.99, whole: "59:59", tenths: "59:59,9" },
            { tag: "over an hour", seconds: 6000.3, whole: "100:00", tenths: "100:00,3" },
            { tag: "negative", seconds: -3, whole: "0:00", tenths: "00:00,0" }
        ]
    }
    function test_transportTexts(data) {
        const bar = make(transport, { position: data.seconds, duration: 60, locale: Qt.locale("de_DE") })
        compare(bar.positionText, data.whole + " / 1:00")
        bar.timeFormat = "mm:ss,d"
        compare(bar.positionText, data.tenths + " / 01:00,0")
        bar.locale = Qt.locale("en_US")
        compare(bar.positionText, data.tenths.replace(",", ".") + " / 01:00.0")
    }

    function test_dragTexts_data() {
        return [
            { tag: "zero", seconds: 0, text: "0:00.0" },
            { tag: "9.99", seconds: 9.99, text: "0:09.9" },
            { tag: "59.94", seconds: 59.94, text: "0:59.9" },
            { tag: "59.96", seconds: 59.96, text: "0:59.9" },
            { tag: "3599.99", seconds: 3599.99, text: "59:59.9" },
            { tag: "over an hour", seconds: 6000.3, text: "100:00.3" },
            { tag: "negative", seconds: -3, text: "0:00.0" }
        ]
    }
    function test_dragTexts(data) {
        const t = make(tracks, { duration: 60, locale: Qt.locale("en_US") })
        t.dragSeconds = data.seconds
        compare(findChild(t, "dragText").text, data.text)
        t.locale = Qt.locale("de_DE")
        compare(findChild(t, "dragText").text, data.text.replace(".", ","))
    }

    // Without a locale of their own both follow the system's.
    function test_tenthsFollowTheSystem() {
        const point = Qt.locale().decimalPoint
        compare(make(transport, { timeFormat: "mm:ss,d" }).time(1.2), "00:01" + point + "2")
        const t = make(tracks, { duration: 60, dragSeconds: 1.2 })
        compare(findChild(t, "dragText").text, "0:01" + point + "2")
    }

    // The ruler: bare seconds below a minute, m:ss above.
    function test_rulerTexts_data() {
        return [
            { tag: "seconds", duration: 75, labels: ["0", "10", "50", "1:00", "1:10"] },
            { tag: "hours", duration: 7200, labels: ["0", "30:00", "60:00", "120:00"] }
        ]
    }
    function test_rulerTexts(data) {
        const t = make(tracks, { duration: data.duration })
        tryVerify(() => texts(t).indexOf(data.labels[data.labels.length - 1]) >= 0)
        const shown = texts(t)
        for (const label of data.labels) {
            verify(shown.indexOf(label) >= 0, label + " in " + shown.join(" "))
        }
    }
}

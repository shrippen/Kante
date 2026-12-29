import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/**
 * A choice on KanteSegmented or KanteTabBar keeps the caller's binding of `currentIndex`
 * (Klecks #641: the bar showed the wrong entry, and a tap on the shown one did nothing).
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteBarBinding"
    width: 600
    height: 200
    visible: true
    when: windowShown

    readonly property string bound: "currentIndex: host.page"
    readonly property var bars: ["KanteSegmented", "KanteTabBar"]

    function init() {
        failOnWarning(/TypeError|ReferenceError/)
    }

    // A bar in a host with a page: `line` is the caller's `currentIndex`, `answer(bar, i)`
    // its onActivated, `follow(i)` its onCurrentIndexChanged.
    function host(type, line, extra) {
        const source = `import QtQuick
            import Kante
            Item {
                id: host
                width: 500
                height: 60
                property int page: 0
                property var answer: null
                property var follow: null
                property var seen: []
                property var changes: []
                property alias bar: bar
                ${type} {
                    id: bar
                    width: 500
                    model: ["A", "B", "C"]
                    ${line}
                    onCurrentIndexChanged: {
                        host.changes.push(currentIndex)
                        if (host.follow) {
                            host.follow(currentIndex)
                        }
                    }
                    onActivated: function (i) {
                        host.seen.push(currentIndex)
                        if (host.answer) {
                            host.answer(bar, i)
                        }
                    }
                }
                ${extra ?? ""}
            }`
        const made = createTemporaryQmlObject(source, tc)
        waitForRendering(made)
        made.changes = []
        return made
    }

    function entry(bar, i) {
        if (bar.tabAt !== undefined) {
            return bar.tabAt(i)
        }
        return Parts.all(bar, c => c.off !== undefined && c.modelData !== undefined)[i]
    }

    function tap(bar, i) {
        mouseClick(entry(bar, i))
    }

    function each_data() {
        return bars.map(type => ({ tag: type, type: type }))
    }

    function test_adopted_data() { return each_data() }
    function test_adopted(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => h.page = i
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 1)
        compare(h.seen, [1], "the new value during activated")
        compare(h.changes, [1], "one change: no jump back and forth")

        h.page = 2
        compare(h.bar.currentIndex, 2, "the binding is gone")
    }

    function test_refused_data() { return each_data() }
    function test_refused(data) {
        const h = host(data.type, bound)
        tap(h.bar, 1)
        compare(h.seen, [1])
        compare(h.bar.currentIndex, 0, "not the true value")

        tap(h.bar, 1)
        compare(h.seen, [1, 1], "asks again")
        h.page = 2
        compare(h.bar.currentIndex, 2)
    }

    // The Klecks case: the page changes by another way, a tap on the shown entry is none.
    function test_changedElsewhere_data() { return each_data() }
    function test_changedElsewhere(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => h.page = i
        tap(h.bar, 1)
        h.page = 0
        compare(h.bar.currentIndex, 0)

        tap(h.bar, 0)
        compare(h.seen, [1], "the chosen entry activates nothing")
        tap(h.bar, 1)
        compare(h.page, 1)
        compare(h.seen, [1, 1])
    }

    function test_twoInARow_data() { return each_data() }
    function test_twoInARow(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => h.page = i
        tap(h.bar, 1)
        tap(h.bar, 2)
        compare(h.seen, [1, 2])
        compare(h.changes, [1, 2])
        h.page = 0
        compare(h.bar.currentIndex, 0)
    }

    function test_unbound_data() {
        const rows = []
        for (const type of bars) {
            rows.push({ tag: type + ", nothing", type: type, line: "" })
            rows.push({ tag: type + ", literal", type: type, line: "currentIndex: 0" })
        }
        return rows
    }
    function test_unbound(data) {
        const h = host(data.type, data.line)
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 1)
        compare(h.seen, [1])
        tap(h.bar, 2)
        tap(h.bar, 2)
        compare(h.bar.currentIndex, 2)
        compare(h.seen, [1, 2])
        compare(h.changes, [1, 2])
    }

    // What callers do today to get round the lost binding.
    function test_workaroundRebind_data() { return each_data() }
    function test_workaroundRebind(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => bar.currentIndex = Qt.binding(() => h.page)
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 0)
        h.page = 2
        compare(h.bar.currentIndex, 2)
    }

    // A new binding made in onActivated holds, not the old one.
    function test_newBindingWins_data() { return each_data() }
    function test_newBindingWins(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => bar.currentIndex = Qt.binding(() => 2 - h.page)
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 2)
        h.page = 2
        compare(h.bar.currentIndex, 0)
    }

    function test_workaroundAssign_data() {
        const rows = []
        for (const type of bars) {
            rows.push({ tag: type + ", bound, adopted", type: type, line: bound })
            rows.push({ tag: type + ", unbound", type: type, line: "" })
        }
        return rows
    }
    function test_workaroundAssign(data) {
        const h = host(data.type, data.line)
        h.answer = (bar, i) => {
            h.page = i
            bar.currentIndex = i
        }
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 1)
        compare(h.changes, [1])
    }

    // Another value than the tapped one, written in onActivated, stays.
    function test_callerOverrules_data() { return each_data() }
    function test_callerOverrules(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => bar.currentIndex = 2
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 2)
    }

    function test_workaroundBinding_data() { return each_data() }
    function test_workaroundBinding(data) {
        const h = host(data.type, "", `Binding {
            target: bar
            property: "currentIndex"
            value: host.page
            restoreMode: Binding.RestoreNone
        }`)
        h.answer = (bar, i) => h.page = i
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 1)
        h.page = 2
        compare(h.bar.currentIndex, 2)
        compare(h.changes, [1, 2])
    }

    function test_adoptedOnChange_data() { return each_data() }
    function test_adoptedOnChange(data) {
        const h = host(data.type, bound)
        h.follow = i => h.page = i
        tap(h.bar, 1)
        compare(h.bar.currentIndex, 1)
        compare(h.page, 1)
        h.page = 2
        compare(h.bar.currentIndex, 2)
    }

    function test_keys_data() { return each_data() }
    function test_keys(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => h.page = i
        h.bar.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(h.bar.currentIndex, 1)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Left)
        compare(h.seen, [1, 2, 1])
        h.page = 0
        compare(h.bar.currentIndex, 0)
    }

    function test_screenReader_data() { return each_data() }
    function test_screenReader(data) {
        const h = host(data.type, bound)
        h.answer = (bar, i) => h.page = i
        const role = data.type === "KanteTabBar" ? Accessible.PageTab : Accessible.RadioButton
        Parts.all(h.bar, c => c.Accessible.role === role)[1].Accessible.pressAction()
        compare(h.bar.currentIndex, 1)
        h.page = 2
        compare(h.bar.currentIndex, 2)
    }

    // A caller may drop the bar while it answers.
    function test_goneWhileAnswering_data() { return each_data() }
    function test_goneWhileAnswering(data) {
        const loader = createTemporaryQmlObject(`import QtQuick
            import Kante
            Loader {
                width: 500
                height: 60
                sourceComponent: ${data.type} {
                    model: ["A", "B"]
                    onActivated: active = false
                }
            }`, tc)
        waitForRendering(loader)
        tap(loader.item, 1)
        tryVerify(() => loader.item === null)
    }

    // Manual arrows only move: the moved choice stays until it is activated or the caller
    // changes the value.
    function manual() {
        const h = host("KanteTabBar", bound + "\nactivation: KanteTabBar.Activation.Manual",
                       "Item { id: other; objectName: 'other' }")
        h.bar.forceActiveFocus()
        return h
    }

    function test_manualActivated() {
        const h = manual()
        h.answer = (bar, i) => h.page = i
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Right)
        compare(h.bar.currentIndex, 2)
        compare(h.seen, [])
        keyClick(Qt.Key_Return)
        compare(h.seen, [2])
        h.page = 0
        compare(h.bar.currentIndex, 0)
    }

    function test_manualRefused() {
        const h = manual()
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Return)
        compare(h.seen, [1])
        compare(h.bar.currentIndex, 0)
    }

    function test_manualLeft() {
        const h = manual()
        keyClick(Qt.Key_Right)
        findChild(h, "other").forceActiveFocus()
        compare(h.bar.currentIndex, 1, "moved, not activated: it stays")
        compare(h.seen, [])
        h.page = 2
        compare(h.bar.currentIndex, 2)
    }

    function test_manualChangedElsewhere() {
        const h = manual()
        keyClick(Qt.Key_Right)
        h.page = 2
        compare(h.bar.currentIndex, 2, "the caller's change")
        compare(h.changes, [1, 2])
        compare(h.seen, [])
    }

    // At the end of the row an arrow moves nowhere and the binding stays.
    function test_manualAtTheEnd() {
        const h = manual()
        keyClick(Qt.Key_Left)
        h.page = 2
        compare(h.bar.currentIndex, 2)
    }

    function test_manualUnbound() {
        const h = host("KanteTabBar", "activation: KanteTabBar.Activation.Manual", "Item { objectName: 'other' }")
        h.bar.forceActiveFocus()
        keyClick(Qt.Key_Right)
        findChild(h, "other").forceActiveFocus()
        compare(h.bar.currentIndex, 1)
    }

    // The header's bar follows the header, before and after a tap or an arrow.
    function test_stickyHeader() {
        const header = createTemporaryQmlObject(`import QtQuick
            import Kante
            KanteStickyHeader {
                width: 500
                model: ["A", "B", "C"]
            }`, tc)
        waitForRendering(header)
        const bar = findChild(header, "headerTabs")
        tap(bar, 1)
        compare(header.currentIndex, 1)
        header.currentIndex = 2
        compare(bar.currentIndex, 2)

        bar.forceActiveFocus()
        keyClick(Qt.Key_Left)
        compare(header.currentIndex, 1)
        header.currentIndex = 0
        compare(bar.currentIndex, 0)
    }

    // The transport bar's tempo row shows the app's tempo, whether it takes the request or not.
    function test_transportTempo() {
        const bar = createTemporaryQmlObject(`import QtQuick
            import Kante
            KanteTransportBar {
                width: 600
                speedSteps: [0.5, 0.75, 1]
            }`, tc)
        waitForRendering(bar)
        const row = Parts.first(bar, c => c.disabledIndexes !== undefined)
        tap(row, 0)
        compare(row.currentIndex, 2, "refused")
        bar.speed = 0.75
        compare(row.currentIndex, 1)
    }
}

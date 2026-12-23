import QtQuick
import QtTest
import Kante

/**
 * KantePath as a way (1.86): cards with badge, image and buttons, a connected bar, and the
 * folded nodes as one row that opens. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KantePathWay"
    width: 900
    height: 700
    when: windowShown

    Component { id: pathComponent; KantePath { width: 400 } }
    SignalSpy { id: spy }

    readonly property var model: [
        { title: "Grüßen", meta: "N5-01", state: "done" },
        { title: "Konbini", meta: "N5-03", state: "current", badge: "2 fällig", text: "Ich kann bezahlen.",
          actions: [{ id: "a", text: "Kasse", emphasis: "primary" }, { id: "b", text: "Preis" }] },
        { title: "Café", meta: "N5-04", state: "locked", folded: true },
        { title: "Bahnhof", meta: "N5-05", state: "locked", folded: true }]

    function make(props) {
        const p = createTemporaryObject(pathComponent, tc.Window.contentItem, props)
        waitForRendering(p)
        return p
    }

    // The nodes that show, in the order they stand.
    function nodes(p) {
        const all = []
        for (let i = 0; i < p.children.length; i++) {
            if (p.children[i].st !== undefined && p.children[i].visible) { all.push(p.children[i]) }
        }
        return all
    }

    function indexes(p) {
        return nodes(p).map(n => n.index)
    }

    function fold(p) {
        for (let i = 0; i < p.children.length; i++) {
            if (p.children[i].Accessible.role === Accessible.Button) { return p.children[i] }
        }
        return null
    }

    // Qt 6.10 has neither `expandable` nor `expanded`.
    function compareIfKnown(item, property, value) {
        if (item.Accessible[property] !== undefined) {
            compare(item.Accessible[property], value, property)
        }
    }

    function test_folded_nodes_hide_behind_a_row_that_toggles_and_stays() {
        const p = make({ model: model, foldedText: "+ 2 gesperrt: Café, Bahnhof", foldedOpenText: "Weniger" })
        compare(indexes(p), [0, 1])
        const f = fold(p)
        verify(f.visible)
        compare(f.Accessible.name, "+ 2 gesperrt: Café, Bahnhof")
        compareIfKnown(f, "expandable", true)
        compareIfKnown(f, "expanded", false)

        mouseClick(f)
        compare(p.foldedOpen, true)
        compare(indexes(p), [0, 1, 2, 3])
        verify(f.visible, "the row stays")
        compareIfKnown(f, "expandable", true)
        compareIfKnown(f, "expanded", true)
        compare(f.Accessible.name, "Weniger")
        verify(nodes(p)[2].Accessible.name.indexOf("gesperrt") > 0)

        mouseClick(f)
        compare(p.foldedOpen, false)
        compare(indexes(p), [0, 1])
        compareIfKnown(f, "expanded", false)
        compare(f.Accessible.name, "+ 2 gesperrt: Café, Bahnhof")
    }

    // A connected line runs on from the open row to the first opened node, without a gap.
    function test_open_row_line_reaches_the_next_node() {
        const p = make({ model: model, connected: true, foldedText: "+ 2", foldedOpen: true })
        const f = fold(p)
        let bar = null
        for (let i = 0; i < f.children.length; i++) {
            if (f.children[i].width === KanteStyle.unit(4)) { bar = f.children[i] }
        }
        verify(bar !== null)
        const next = nodes(p)[2]
        compare(f.y + bar.y + bar.height, next.y)
    }

    function test_focus_stays_on_the_row_and_tab_reaches_the_first_opened_node() {
        const p = make({ model: [
            { title: "A", state: "current" },
            { title: "B", state: "open", folded: true },
            { title: "C", state: "open", folded: true }], foldedText: "+ 2" })
        const f = fold(p)
        f.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(p.foldedOpen, true)
        compare(f.activeFocus, true)
        keyClick(Qt.Key_Tab)
        const focused = nodes(p).filter(n => n.activeFocus)
        compare(focused.length, 1)
        compare(focused[0].index, 1)
        keyClick(Qt.Key_Backtab)
        compare(f.activeFocus, true)
        keyClick(Qt.Key_Space)
        compare(p.foldedOpen, false)
        compare(f.activeFocus, true)
    }

    function test_without_foldedText_nothing_folds() {
        const p = make({ model: model })
        compare(indexes(p), [0, 1, 2, 3])
        verify(!fold(p).visible)
    }

    function test_a_card_has_buttons_badge_and_a_taller_node() {
        const p = make({ model: model, foldedText: "x" })
        const n = nodes(p)
        verify(n[1].height > n[0].height)
        verify(n[1].Accessible.description.indexOf("2 fällig") >= 0)
        spy.clear(); spy.target = p; spy.signalName = "actionTriggered"
        const buttons = []
        const walk = it => {
            if (it.hasOwnProperty("emphasis") && it.visible) { buttons.push(it) }
            for (let i = 0; i < it.children.length; i++) { walk(it.children[i]) }
        }
        walk(n[1])
        compare(buttons.length, 2)
        buttons[1].clicked()
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 1)
        compare(spy.signalArguments[0][1], "b")
    }

    function test_defaults_draw_as_before() {
        const p = make({ model: [{ title: "A", state: "done" }, { title: "B", state: "open" }] })
        const n = nodes(p)
        compare(n[0].height, n[1].height)
        verify(!fold(p).visible)
        compare(p.connected, false)
    }

    // The node's description says the badge; its pill must not say it again.
    function test_aBadgeIsReadOnce() {
        const path = createTemporaryQmlObject("import Kante; KantePath { "
            + "model: [{ title: 'A', state: 'current', badge: '2 due' }] }", tc)
        const texts = item => (item.text !== undefined && item.Accessible.name === "2 due" ? [item] : [])
            .concat(...Array.from(item.children).map(texts))
        const badge = texts(path).filter(t => t.font !== undefined)
        verify(badge.length > 0)
        verify(badge.every(t => t.Accessible.ignored), "the badge is read twice")
    }
}

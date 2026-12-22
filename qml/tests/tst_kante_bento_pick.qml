import QtQuick
import QtTest
import Kante

/**
 * KanteBento while its tiles are picked by a tap, and KanteBentoPanel: move by two taps, size,
 * hide and show again. Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteBentoPick"
    width: 440
    height: 900
    visible: true
    when: windowShown

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    // Kladde's start page: the app keeps order, sizes and what is hidden.
    Component {
        id: page
        Column {
            id: home
            property alias bento: bento
            property alias panel: panel
            property var opened: []
            property var sizes: ({ sleep: KanteBento.Size.Big })
            property var hidden: ["pulse"]
            width: 420

            KanteBento {
                id: bento
                width: parent.width
                arrangeable: true
                picking: true
                order: ["sleep", "steps", "weight", "mood", "pulse"]
                onArranged: keys => order = keys
                Repeater {
                    model: ["sleep", "steps", "weight", "mood", "pulse"]
                    KanteBentoTile {
                        required property string modelData
                        readonly property int size: home.sizes[key] ?? KanteBento.Size.Small
                        key: modelData
                        text: modelData.toUpperCase()
                        columnSpan: size === KanteBento.Size.Small ? 1 : 2
                        rowSpan: size === KanteBento.Size.Big ? 2 : 1
                        shown: !home.hidden.includes(key)
                        onClicked: home.opened.push(key)
                    }
                }
            }
            KanteBentoPanel {
                id: panel
                width: parent.width
                bento: bento
                onSizeAsked: (key, size) => home.sizes = Object.assign({}, home.sizes, { [key]: size })
                onHideAsked: key => home.hidden = [...home.hidden, key]
                onShowAsked: key => home.hidden = home.hidden.filter(k => k !== key)
            }
        }
    }

    function tap(bento, key) {
        const t = bento._tiles.find(t => t.key === key)
        mouseClick(t, t.width / 2, t.height / 2)
    }

    // The buttons of the panel that show a hidden tile again.
    function offers(panel) {
        return texts(panel).filter(t => t.startsWith("+ "))
    }

    function texts(item) {
        return Array.from(item.children).filter(c => c.visible)
            .reduce((all, c) => [...all, ...(c instanceof KanteButton ? [c.text] : texts(c))], [])
    }

    function test_twoTapsMove() {
        const p = createTemporaryObject(page, tc)
        tap(p.bento, "steps")
        compare(p.bento.pickedKey, "steps")
        tap(p.bento, "mood")
        compare(p.bento.shownKeys.join(), "sleep,weight,mood,steps", "to the place tapped")
        compare(p.bento.order.join(), "sleep,weight,mood,steps,pulse")
        compare(p.bento.pickedKey, "steps", "still picked, for the next step")
        tap(p.bento, "steps")
        compare(p.bento.pickedKey, "")
        compare(p.opened.length, 0, "no tile was opened")
        p.bento.picking = false
        tap(p.bento, "mood")
        compare(p.opened.join(), "mood")
        compare(p.bento.pickedKey, "")
    }

    function test_pickingNeedsArrangeable() {
        const p = createTemporaryObject(page, tc)
        tap(p.bento, "steps")
        p.bento.arrangeable = false
        compare(p.bento.pickedKey, "")
        tap(p.bento, "steps")
        compare(p.opened.join(), "steps")
    }

    function test_dragStillWorks() {
        const p = createTemporaryObject(page, tc)
        const t = p.bento._tiles.find(t => t.key === "steps")
        const from = t.mapToItem(tc, t.width / 2, t.height / 2)
        mousePress(tc, from.x, from.y)
        tryCompare(p.bento, "liftedKey", "steps", 3000)
        mouseMove(tc, from.x + 5, from.y + 60)
        mouseMove(tc, from.x, from.y + 130)
        mouseRelease(tc, from.x, from.y + 130)
        tryCompare(p.bento, "liftedKey", "")
        verify(p.bento.shownKeys.indexOf("steps") > 1, p.bento.shownKeys.join())
        compare(p.bento.pickedKey, "", "a drag picks nothing")
    }

    function test_size() {
        const p = createTemporaryObject(page, tc)
        const sizes = findChild(p.panel, "panelSizes")
        verify(!sizes.visible)
        tap(p.bento, "sleep")
        verify(sizes.visible)
        compare(findChild(p.panel, "panelName").text, "SLEEP")
        compare(sizes.currentIndex, KanteBento.Size.Big)
        sizes.activated(KanteBento.Size.Wide)
        compare(p.bento.sizeOf("sleep"), KanteBento.Size.Wide)
        compare(sizes.currentIndex, KanteBento.Size.Wide)
        sizes.activated(KanteBento.Size.Small)
        compare(sizes.currentIndex, KanteBento.Size.Small)
        compare(p.bento.rows, 2)
    }

    // Choosing a size writes the index of the segments; the next tile still shows its own.
    function test_sizeFollowsTheTile() {
        const p = createTemporaryObject(page, tc)
        const sizes = findChild(p.panel, "panelSizes")
        tap(p.bento, "steps")
        sizes.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(p.bento.sizeOf("steps"), KanteBento.Size.Wide)
        tap(p.bento, "steps")
        tap(p.bento, "weight")
        compare(sizes.currentIndex, KanteBento.Size.Small)
        tap(p.bento, "weight")
        tap(p.bento, "sleep")
        compare(sizes.currentIndex, KanteBento.Size.Big)
    }

    function test_hideAndShow() {
        const p = createTemporaryObject(page, tc)
        compare(offers(p.panel).join(), "+ PULSE")
        tap(p.bento, "weight")
        compare(offers(p.panel).length, 0)
        waitForItemPolished(p.panel.children[1])
        waitForItemPolished(p)
        mouseClick(findChild(p.panel, "panelHide"))
        compare(p.bento.pickedKey, "", "a hidden tile is not picked")
        compare(p.bento.shownKeys.join(), "sleep,steps,mood")
        compare(offers(p.panel).join(), "+ WEIGHT,+ PULSE")
        p.panel.showAsked("weight")
        compare(p.bento.shownKeys.join(), "sleep,steps,weight,mood", "back at its place")
    }

    // Enter and Space pick too, arrows move the focus, and no tile below takes it.
    function test_keys() {
        const p = createTemporaryObject(page, tc)
        const b = p.bento
        b._focusable(b._tiles.find(t => t.key === "steps")).forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Space)
        compare(b.pickedKey, "weight")
        keyClick(Qt.Key_Left)
        keyClick(Qt.Key_Space)
        compare(b.shownKeys.join(), "sleep,weight,steps,mood")
        verify(b._tiles.every(t => !t.activeFocus && !t.enabled))
        compare(p.opened.length, 0)
        b.picking = false
        verify(b._tiles.every(t => t.enabled))
    }

    // A page whose mode begins while a tile has the focus, with a button of its own in a tile.
    Component {
        id: plain
        KanteBento {
            id: b
            property var opened: []
            property alias list: list
            width: 420
            arrangeable: true
            ListModel {
                id: list
                ListElement { name: "a" }
                ListElement { name: "b" }
            }
            Repeater {
                model: list
                KanteBentoTile {
                    id: t
                    required property string name
                    key: name
                    text: name
                    onClicked: b.opened.push(key)
                    corner: KanteButton { text: "go"; onClicked: b.opened.push(t.key + "!") }
                }
            }
        }
    }

    function test_focusMovesWithTheMode() {
        failOnWarning(/activeFocusOnTab|Binding loop/)
        const b = createTemporaryObject(plain, tc)
        b._tiles[1].forceActiveFocus(Qt.TabFocusReason)
        b.picking = true
        keyClick(Qt.Key_Space)
        compare(b.pickedKey, "b")
        keyClick(Qt.Key_Left)
        b.picking = false
        verify(b._tiles[0].activeFocus, "back on the tile")
        keyClick(Qt.Key_Space)
        compare(b.opened.join(), "a")
    }

    function test_tabReachesNoTile() {
        const b = createTemporaryObject(plain, tc, { picking: true })
        b.list.append({ name: "c" })
        wait(50)
        b._focusable(b._tiles[0]).forceActiveFocus(Qt.TabFocusReason)
        for (let i = 0; i < 8; i++) {
            keyClick(i < 4 ? Qt.Key_Tab : Qt.Key_Backtab)
            keyClick(Qt.Key_Space)
        }
        compare(b.opened.length, 0)
        b.picking = false
        wait(50)
        verify(b._tiles.every(t => t.enabled))
        tap(b, "a")
        compare(b.opened.join(), "a")
    }

    function test_enterPicks_data() { return [{ tag: "Return", key: Qt.Key_Return }, { tag: "Enter", key: Qt.Key_Enter }] }
    function test_enterPicks(data) {
        const b = createTemporaryObject(plain, tc, { picking: true })
        b._focusable(b._tiles[0]).forceActiveFocus(Qt.TabFocusReason)
        keyClick(data.key)
        compare(b.pickedKey, "a")
    }

    // Shown where it was shown: a focus by key keeps its ring, one by a tap has none.
    function test_ringMovesWithTheMode_data() {
        return [{ tag: "key", reason: Qt.TabFocusReason, ring: true }, { tag: "tap", reason: Qt.MouseFocusReason, ring: false }]
    }
    function test_ringMovesWithTheMode(data) {
        const b = createTemporaryObject(plain, tc)
        b._tiles[1].forceActiveFocus(data.reason)
        b.picking = true
        compare(b._focusable(b._tiles[1]).visualFocus, data.ring)
        b.picking = false
        compare(b._tiles[1].visualFocus, data.ring)
    }

    function test_focusStaysWhenATileComes() {
        const b = createTemporaryObject(plain, tc, { picking: true })
        b._focusable(b._tiles[0]).forceActiveFocus(Qt.TabFocusReason)
        b.list.append({ name: "c" })
        wait(50)
        verify(b._focusable(b._tiles[0]).visualFocus)
        // Gone elsewhere by itself: a further tile does not call it back.
        createTemporaryObject(plain, tc)._tiles[0].forceActiveFocus()
        wait(50)
        b.list.append({ name: "d" })
        wait(50)
        verify(!b._tiles.some(t => b._hasFocus(t)))
    }

    // "Arrange" pressed a second time keeps the focus it has.
    function test_modeTakesNoFocus() {
        const b = createTemporaryObject(plain, tc, { picking: true })
        const button = createTemporaryObject(plain, tc)._tiles[0]
        b._focusable(b._tiles[0]).forceActiveFocus(Qt.TabFocusReason)
        b.picking = false
        button.forceActiveFocus(Qt.TabFocusReason)
        b.picking = true
        verify(button.activeFocus)
    }

    // The app's own `enabled` counts again afterwards.
    function test_enabledStaysTheApps() {
        const b = createTemporaryObject(plain, tc)
        b._tiles[0].enabled = false
        b.picking = true
        b.picking = false
        compare(b._tiles.map(t => t.enabled).join(), "false,true")
    }

    function test_focusShowsOnThePicked() {
        const p = createTemporaryObject(page, tc)
        const b = p.bento
        b._focusable(b._tiles.find(t => t.key === "steps")).forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        const ring = findChild(b._focusable(b._tiles.find(t => t.key === "steps")), "coverRing")
        verify(ring.visible)
        const frame = 2
        verify(ring.x > frame && ring.y > frame, "inside the picked frame")
    }

    function test_refusedSizeIsNotShown() {
        const b = createTemporaryObject(plain, tc, { picking: true })
        const panel = createTemporaryObject(lone, tc, { bento: b })
        tap(b, "a")
        const sizes = findChild(panel, "panelSizes")
        sizes.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(sizes.currentIndex, KanteBento.Size.Small)
    }
    Component { id: lone; KanteBentoPanel { y: 500; width: 420 } }
}

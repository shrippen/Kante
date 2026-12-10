import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante

/**
 * KanteBento and KanteBentoTile: where the tiles lie (Mitori's start page on two and four
 * columns, Klappe Companion's modules), the height of a cell, arranging by drag and by key, a
 * foreign tile. Run: tools/check-qml.sh (offscreen).
 */
TestCase {
    id: tc
    name: "KanteBento"
    width: 800
    height: 900
    visible: true
    when: windowShown

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
        KanteStyle.motion = true
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.motion = false
    }

    function tileOf(bento, key) {
        return bento._tiles.find(t => t.key === key)
    }

    // "key column,row" of every tile shown, by its place on the screen.
    function places(bento) {
        const stepX = bento.cellWidth + bento.spacing
        const stepY = bento.cellHeight + bento.spacing
        return bento.shownKeys.map(k => {
            const t = tileOf(bento, k)
            return k + " " + Math.round(t.x / stepX) + "," + Math.round(t.y / stepY)
        }).join(" | ")
    }

    // Mitori's start page: programme 2 × 2, today 2 × 1, the others 1 × 1; the videos only with a
    // package, and wide when they would be alone in the last row.
    Component {
        id: mitori
        KanteBento {
            width: 420
            KanteBentoTile { key: "programme"; columnSpan: 2; rowSpan: 2; titleOnTop: true; stretch: true; glyph: "技"; text: "Programm"; figure: "42" }
            KanteBentoTile { key: "today"; columnSpan: 2; glyph: "稽"; text: "Heute üben"; figure: "10"; unit: "8 unsicher"; showHint: false }
            KanteBentoTile { key: "exam"; glyph: "試"; text: "Prüfung" }
            KanteBentoTile { key: "stats"; glyph: "記"; text: "Statistik" }
            KanteBentoTile { key: "courses"; glyph: "講"; text: "Lehrgänge" }
            KanteBentoTile { key: "map"; glyph: "図"; text: "Landkarte"; stretch: true }
            KanteBentoTile { key: "glossary"; glyph: "辞"; text: "Glossar" }
            KanteBentoTile { key: "notes"; glyph: "帳"; text: "Notizen" }
            KanteBentoTile { key: "lessons"; shown: false; glyph: "学"; text: "Lernvideos"; columnSpan: 2 }
        }
    }

    function test_mitoriPhone() {
        const b = createTemporaryObject(mitori, tc)
        compare(b.columns, 2)
        compare(places(b), "programme 0,0 | today 0,2 | exam 0,3 | stats 1,3 | courses 0,4 | map 1,4 | glossary 0,5 | notes 1,5")
        compare(b.rows, 6)
        verify(!tileOf(b, "lessons").visible, "not shown")
        tileOf(b, "lessons").shown = true
        compare(b.rows, 7)
        compare(tileOf(b, "lessons").width, b.width)
    }

    function test_mitoriTablet() {
        const b = createTemporaryObject(mitori, tc, { width: 800 })
        compare(b.columns, 4)
        compare(places(b), "programme 0,0 | today 2,0 | exam 2,1 | stats 3,1 | courses 0,2 | map 1,2 | glossary 2,2 | notes 3,2")
    }

    function test_spansWithGaps() {
        const b = createTemporaryObject(mitori, tc)
        const big = tileOf(b, "programme")
        const small = tileOf(b, "exam")
        compare(big.width, b.width)
        fuzzyCompare(big.width, 2 * small.width + b.spacing, 0.01)
        fuzzyCompare(big.height, 2 * small.height + b.spacing, 0.01)
        fuzzyCompare(b.implicitHeight, 6 * b.cellHeight + 5 * b.spacing, 0.01)
    }

    function test_cellHeight() {
        const b = createTemporaryObject(mitori, tc, { minCellHeight: 10 })
        const need = b.cellHeight
        for (const t of b._tiles.filter(t => t.shown)) {
            verify(t.implicitHeight <= t.height + 0.01, t.key + " has the room it needs")
        }
        b.minCellHeight = need + 30
        compare(b.cellHeight, need + 30)
        // The page gives more: the cells fill it, not above the maximum, and never shrink below the need.
        b.maxCellHeight = 400
        b.fillHeight = 6 * 300 + 5 * b.spacing
        fuzzyCompare(b.cellHeight, 300, 0.01)
        b.maxCellHeight = 250
        compare(b.cellHeight, 250)
        b.fillHeight = 50
        compare(b.cellHeight, need + 30)
    }

    function test_noColumnsNoHang() {
        const b = createTemporaryObject(mitori, tc, { columns: 0 })
        compare(b.rows, 9)
    }

    // --- Arranging

    Component {
        id: companion
        KanteBento {
            property var asked: []
            property var clicked: []
            width: 420
            arrangeable: true
            order: ["vfx", "finder", "recce", "light", "day"]
            onArranged: keys => {
                asked.push(keys.join())
                order = keys
            }
            KanteBentoTile { key: "vfx"; text: "VFX"; figure: "41"; unit: "Takes"; hint: "3 offen"; tier: KanteBentoTile.Tier.Check; onClicked: parent.clicked.push(key) }
            KanteBentoTile { key: "finder"; text: "Sucher"; figure: "9" }
            KanteBentoTile { key: "recce"; text: "Begehung"; figure: "4" }
            KanteBentoTile { key: "light"; text: "Licht"; figure: "84 %" }
            KanteBentoTile { key: "day"; text: "Drehtag"; columnSpan: 2 }
        }
    }

    function middle(bento, key) {
        const t = tileOf(bento, key)
        return t.mapToItem(tc, t.width / 2, t.height / 2)
    }

    function lift(bento, key) {
        const at = middle(bento, key)
        mousePress(tc, at.x, at.y)
        tryCompare(bento, "liftedKey", key, 3000)
        return at
    }

    function test_order() {
        const b = createTemporaryObject(companion, tc)
        compare(places(b), "vfx 0,0 | finder 1,0 | recce 0,1 | light 1,1 | day 0,2")
        b.order = ["day", "light"]
        compare(places(b), "day 0,0 | light 0,1 | vfx 1,1 | finder 0,2 | recce 1,2", "unnamed after, as declared")
        // A wide tile leaves no hole: the next small one moves up beside the first.
        b.order = ["vfx", "day", "finder", "recce", "light"]
        compare(places(b), "vfx 0,0 | finder 1,0 | day 0,1 | recce 0,2 | light 1,2")
    }

    function test_dragMoves() {
        const b = createTemporaryObject(companion, tc)
        const from = lift(b, "light")
        const to = middle(b, "vfx")
        verify(findChild(b, "bentoGap").visible)
        for (let i = 1; i <= 8; i++) {
            mouseMove(tc, from.x + (to.x - from.x) * i / 8, from.y + (to.y - from.y) * i / 8)
        }
        compare(b.shownKeys.join(), "light,vfx,finder,recce,day", "the others make room")
        compare(b.asked.length, 0, "only the drop asks")
        fuzzyCompare(middle(b, "light").x, to.x, 2)
        mouseRelease(tc, to.x, to.y)
        tryCompare(b, "liftedKey", "")
        compare(b.asked.join(";"), "light,vfx,finder,recce,day")
        compare(places(b), "light 0,0 | vfx 1,0 | finder 0,1 | recce 1,1 | day 0,2")
        compare(b.clicked.length, 0)
    }

    function test_dragOutAndBackAsksNothing() {
        const b = createTemporaryObject(companion, tc)
        const from = lift(b, "vfx")
        mouseMove(tc, from.x + 60, from.y + 300)
        mouseMove(tc, from.x + 40, from.y + 320)
        verify(b.shownKeys.join() !== "vfx,finder,recce,light,day")
        mouseMove(tc, from.x, from.y)
        mouseRelease(tc, from.x, from.y)
        tryCompare(b, "liftedKey", "")
        compare(b.asked.length, 0)
        compare(places(b), "vfx 0,0 | finder 1,0 | recce 0,1 | light 1,1 | day 0,2")
    }

    function test_holdAndLetGo() {
        const b = createTemporaryObject(companion, tc)
        const at = lift(b, "vfx")
        mouseRelease(tc, at.x, at.y)
        tryCompare(b, "liftedKey", "")
        compare(b.asked.length, 0)
        compare(b.clicked.length, 0, "a long press opens nothing")
        mouseClick(tc, at.x, at.y)
        compare(b.clicked.join(), "vfx", "a tap does")
    }

    function test_escapePutsBack() {
        const b = createTemporaryObject(companion, tc)
        tileOf(b, "day").forceActiveFocus()
        const from = lift(b, "light")
        const to = middle(b, "vfx")
        mouseMove(tc, to.x + 5, to.y)
        mouseMove(tc, to.x, to.y)
        verify(b.shownKeys[0] === "light")
        keyClick(Qt.Key_Escape)
        compare(b.liftedKey, "")
        compare(b.shownKeys.join(), "vfx,finder,recce,light,day")
        mouseRelease(tc, to.x, to.y)
        compare(b.asked.length, 0)
        compare(b.clicked.length, 0)
    }

    // The system takes the finger over (a gesture of its own): no order is asked for. QtTest cannot
    // send a TouchCancel; on a real one Qt emits this signal, then ends the press.
    function test_cancelledPressPutsBack() {
        const b = createTemporaryObject(companion, tc)
        const drag = findChild(b, "bentoDrag")
        grabs.target = drag
        grabs.clear()
        lift(b, "light")
        const to = middle(b, "vfx")
        mouseMove(tc, to.x + 5, to.y)
        mouseMove(tc, to.x, to.y)
        compare(b.shownKeys[0], "light")
        drag.canceled(grabs.signalArguments[0][1])
        mouseRelease(tc, to.x, to.y)
        compare(b.liftedKey, "")
        compare(b.asked.length, 0)
        compare(b.shownKeys.join(), "vfx,finder,recce,light,day")
    }

    // Packing fills a hole again, so one place on can look as before: a step goes on until the tile
    // has moved, and nothing is asked when there is no way on.
    function test_stepsPastWideTiles() {
        const b = createTemporaryObject(companion, tc, { order: ["vfx", "finder", "day", "recce", "light"] })
        b.moveTile("day", -1)
        compare(b.shownKeys.join(), "day,vfx,finder,recce,light")
        b.moveTile("day", -1)
        compare(b.asked.length, 1, "first already")
        b.order = ["vfx", "finder", "day", "recce", "light"]
        b.moveTile("finder", 1)
        verify(b.shownKeys.indexOf("finder") > 1, "past the wide one: " + b.shownKeys)
        compare(b.asked.length, 2)
    }

    // "All the way to the front" from a menu: more steps than there are places go to the end.
    function test_stepsPastTheEnd() {
        const b = createTemporaryObject(companion, tc, { order: ["vfx", "finder", "recce", "light", "day"] })
        b.moveTile("recce", -99)
        compare(b.shownKeys.join(), "recce,vfx,finder,light,day")
        b.moveTile("recce", 99)
        verify(b.shownKeys.indexOf("recce") > 2, b.shownKeys.join())
    }

    // What the grid costs does not grow with what its tiles can do. With the tiles as its Repeater's
    // model Qt copied every property of each: Mitori's change of style cost a tenth more.
    component Plain: Item {
        required property int index
        readonly property string key: "t" + index
    }
    component Rich: Plain {
        property int p00; property int p01; property int p02; property int p03; property int p04; property int p05; property int p06; property int p07
        property int p10; property int p11; property int p12; property int p13; property int p14; property int p15; property int p16; property int p17
        property int p20; property int p21; property int p22; property int p23; property int p24; property int p25; property int p26; property int p27
        property int p30; property int p31; property int p32; property int p33; property int p34; property int p35; property int p36; property int p37
        property int p40; property int p41; property int p42; property int p43; property int p44; property int p45; property int p46; property int p47
        property int p50; property int p51; property int p52; property int p53; property int p54; property int p55; property int p56; property int p57
        property int p60; property int p61; property int p62; property int p63; property int p64; property int p65; property int p66; property int p67
        property int p70; property int p71; property int p72; property int p73; property int p74; property int p75; property int p76; property int p77
    }
    Component {
        id: plainTiles
        KanteBento {
            width: 420
            Repeater { model: 9; Plain {} }
        }
    }
    Component {
        id: richTiles
        KanteBento {
            width: 420
            Repeater { model: 9; Rich {} }
        }
    }

    function timeOf(component) {
        const start = Date.now()
        for (let n = 0; n < 20; n++) {
            component.createObject(tc).destroy()
        }
        const took = Date.now() - start
        wait(0)
        return took
    }

    // The fastest of some rounds each, in turn: the machine's other work only adds, and to both.
    function test_gridIsCheap() {
        let plain = Infinity
        let rich = Infinity
        for (let i = 0; i < 25; i++) {
            plain = Math.min(plain, timeOf(plainTiles))
            rich = Math.min(rich, timeOf(richTiles))
        }
        console.log("20 x 9 tiles, ms: plain", plain, "rich", rich)
        verify(rich < plain * 1.4, rich + " ms, plain " + plain)
    }

    // Tiles made from a list: one goes or comes, the others move up.
    Component {
        id: fromList
        KanteBento {
            property alias list: list
            width: 420
            ListModel {
                id: list
                ListElement { name: "a" }
                ListElement { name: "b" }
                ListElement { name: "c" }
                ListElement { name: "d" }
            }
            Repeater {
                model: list
                KanteBentoTile { required property string name; key: name; text: name }
            }
        }
    }

    function test_tilesComeAndGo() {
        const b = createTemporaryObject(fromList, tc)
        compare(places(b), "a 0,0 | b 1,0 | c 0,1 | d 1,1")
        b.list.remove(0)
        // Qt deletes the old slots later; what they leave behind counts.
        wait(50)
        compare(b.shownKeys, ["b", "c", "d"])
        compare(places(b), "b 0,0 | c 1,0 | d 0,1")
        verify(b._tiles.every(t => t.width === b.cellWidth && t.height === b.cellHeight))
        b.list.insert(0, { name: "e" })
        wait(50)
        compare(b.shownKeys.length, 4)
        compare(places(b), b.shownKeys.map((k, i) => k + " " + i % 2 + "," + Math.floor(i / 2)).join(" | "))
        verify(b._tiles.every(t => t.width === b.cellWidth && t.height === b.cellHeight))
    }

    function test_hiddenKeepTheirPlace() {
        const b = createTemporaryObject(companion, tc)
        tileOf(b, "vfx").shown = false
        b.moveTile("light", -1)
        compare(b.asked.join(";"), "vfx,finder,light,recce,day")
        tileOf(b, "vfx").shown = true
        compare(b.shownKeys[0], "vfx")
    }

    function test_hiddenWhileLifted() {
        failOnWarning(/TypeError|Binding loop/)
        const b = createTemporaryObject(companion, tc)
        const from = lift(b, "light")
        mouseMove(tc, from.x - 20, from.y)
        tileOf(b, "light").shown = false
        tryCompare(b, "liftedKey", "")
        mouseMove(tc, from.x - 60, from.y - 60)
        mouseRelease(tc, from.x - 60, from.y - 60)
        wait(50)
        compare(b.asked.length, 0)
        compare(b.shownKeys.join(), "vfx,finder,recce,day")
    }

    // The app does not take the order over: the tiles go back.
    function test_orderIsTheApps() {
        const b = createTemporaryObject(mitori, tc, { arrangeable: true })
        const before = places(b)
        spy.target = b
        spy.clear()
        b.moveTile("stats", -1)
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0].join(), "programme,today,stats,exam,courses,map,glossary,notes,lessons", "the hidden one too")
        compare(places(b), before)
    }
    SignalSpy { id: spy; signalName: "arranged" }
    SignalSpy { id: grabs; signalName: "grabChanged" }

    function test_notArrangeable() {
        const b = createTemporaryObject(companion, tc, { arrangeable: false })
        const at = middle(b, "vfx")
        mousePress(tc, at.x, at.y)
        wait(1000)
        compare(b.liftedKey, "")
        mouseRelease(tc, at.x, at.y)
        compare(b.clicked.join(), "vfx", "a long press is a click as on any button")
    }

    // On a page that scrolls: the drag is the tile's, by mouse and by finger.
    Component {
        id: scrolling
        Flickable {
            property alias bento: loader.item
            width: 420
            height: 300
            contentHeight: loader.height
            Loader { id: loader; sourceComponent: companion }
        }
    }

    function test_pageDoesNotScroll_data() {
        return [{ tag: "mouse" }, { tag: "touch" }]
    }
    function test_pageDoesNotScroll(data) {
        const page = createTemporaryObject(scrolling, tc)
        const b = page.bento
        const at = middle(b, "vfx")
        const touch = data.tag === "touch" ? touchEvent(tc) : null
        const send = (kind, x, y) => {
            if (!touch) {
                return kind === "press" ? mousePress(tc, x, y) : kind === "move" ? mouseMove(tc, x, y) : mouseRelease(tc, x, y)
            }
            touch[kind](1, tc, x, y).commit()
            // Qt gathers moves of a finger until the next frame.
            wait(16)
        }
        send("press", at.x, at.y)
        tryCompare(b, "liftedKey", "vfx", 3000)
        for (let i = 1; i <= 10; i++) {
            send("move", at.x, at.y + i * 14)
        }
        compare(page.contentY, 0)
        compare(b.liftedKey, "vfx")
        verify(b.shownKeys.indexOf("vfx") > 1, "a row down: " + b.shownKeys)
        send("release", at.x, at.y + 140)
        tryCompare(b, "liftedKey", "")
        compare(b.asked.length, 1)
        // Without a long press the page scrolls as always.
        send("press", at.x, at.y + 100)
        for (let i = 1; i <= 10; i++) {
            send("move", at.x, at.y + 100 - i * 14)
        }
        verify(page.contentY > 0, "scrolls")
        send("release", at.x, at.y - 40)
        compare(b.liftedKey, "")
    }

    // --- Keys

    function test_keys() {
        const b = createTemporaryObject(companion, tc)
        tileOf(b, "vfx").forceActiveFocus()
        keyClick(Qt.Key_Right)
        verify(tileOf(b, "finder").activeFocus)
        keyClick(Qt.Key_Down)
        verify(tileOf(b, "light").activeFocus)
        keyClick(Qt.Key_Down)
        verify(tileOf(b, "day").activeFocus)
        keyClick(Qt.Key_Up)
        keyClick(Qt.Key_Left)
        keyClick(Qt.Key_Up, Qt.ControlModifier)
        verify(b.asked.length === 1, "Ctrl and an arrow moves: " + b.asked)
        const moved = b._tiles.find(t => t.activeFocus)
        verify(moved !== undefined, "the focus goes with the tile")
        b.arrangeable = false
        keyClick(Qt.Key_Down, Qt.ControlModifier)
        compare(b.asked.length, 1)
    }

    // --- Tiles

    // A tile in another look needs only the properties, no Kante tile.
    Component {
        id: foreign
        KanteBento {
            width: 420
            Repeater {
                model: ["a", "b"]
                QQC2.Button {
                    required property string modelData
                    property string key: modelData
                }
            }
            Item { property string key: "c"; property int columnSpan: 2 }
        }
    }

    function test_foreignTiles() {
        const b = createTemporaryObject(foreign, tc)
        compare(b.shownKeys.slice().sort().join(), "a,b,c", "the Repeater is no tile")
        b.order = ["c", "a", "b"]
        compare(places(b), "c 0,0 | a 0,1 | b 1,1")
    }

    function test_tileStates() {
        const b = createTemporaryObject(companion, tc)
        const t = tileOf(b, "vfx")
        compare(t.Accessible.role, Accessible.Button)
        compare(t.Accessible.description, "41, Takes, 3 offen")
        compare(t.background.barColor, KanteStyle.warningColor)
        const placeholder = findChild(t, "bentoPlaceholder")
        verify(!placeholder.visible)
        t.filled = false
        verify(placeholder.visible)
        verify(!findChild(t, "bentoFigure").visible)
        compare(t.Accessible.description, "3 offen")
    }

    // The bars that stand for values still to come have a size one sees.
    function test_placeholderBars() {
        const b = createTemporaryObject(companion, tc)
        const t = tileOf(b, "vfx")
        t.filled = false
        waitForRendering(b)
        const bars = Array.from(findChild(t, "bentoPlaceholder").children).filter(c => c instanceof Rectangle)
        compare(bars.length, 2)
        for (const bar of bars) {
            verify(bar.width > t.width / 4 && bar.height >= 4, "bar " + bar.width + " x " + bar.height)
        }
    }

    // Kante's cards are see-through: a lifted tile hides what it passes over all the same.
    function test_liftedIsOpaque() {
        const b = createTemporaryObject(companion, tc)
        const from = lift(b, "vfx")
        mouseMove(tc, from.x + 60, from.y + 30)
        mouseMove(tc, from.x + 100, from.y + 5)
        const ground = findChild(b, "bentoLiftedGround")
        const t = tileOf(b, "vfx")
        verify(ground.visible)
        compare(ground.color.a, 1)
        compare(Qt.rect(ground.x, ground.y, ground.width, ground.height), Qt.rect(t.x, t.y, t.width, t.height))
        verify(ground.z < t.z && ground.z > tileOf(b, "finder").z, "between the tile and the others")
        mouseRelease(tc, from.x + 100, from.y + 5)
        tryCompare(ground, "visible", false)
    }

    // Items of one's own at the top right, also without a figure beside them.
    Component {
        id: withAside
        KanteBentoTile {
            width: 400
            height: 160
            glyph: "稽"
            text: "Heute üben"
            aside: Rectangle { objectName: "own"; implicitWidth: 60; implicitHeight: 20 }
        }
    }

    function test_asideStandsRight_data() {
        return [{ tag: "alone", figure: "" }, { tag: "figure", figure: "10" }]
    }
    function test_asideStandsRight(data) {
        const t = createTemporaryObject(withAside, tc, { figure: data.figure })
        waitForRendering(t)
        const own = findChild(t, "own")
        fuzzyCompare(own.mapToItem(t, own.width, 0).x, t.width - t.rightPadding, 1)
    }

    // A control in the tile's corner is its own: pressing it does not open the tile.
    Component {
        id: withCorner
        KanteBentoTile {
            property int opened: 0
            property int started: 0
            width: 300
            height: 160
            text: "Heute üben"
            corner: KanteButton { objectName: "start"; text: "Start"; onClicked: parent.parent.parent.parent.started++ }
            onClicked: opened++
        }
    }

    function test_corner() {
        const t = createTemporaryObject(withCorner, tc)
        const start = findChild(t, "start")
        const at = start.mapToItem(t, start.width, start.height)
        verify(Math.abs(at.x - t.width + t.rightPadding) < 1 && Math.abs(at.y - t.height + t.bottomPadding) < 1, "bottom right: " + at)
        mouseClick(start)
        compare(t.started, 1)
        compare(t.opened, 0)
    }
}

import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante

/** KanteThumbBar: size of the buttons, the main one, actions left out or disabled. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteThumbBar"
    width: 420
    height: 300
    visible: true
    when: windowShown

    Component {
        id: barComponent
        KanteThumbBar {
            property string done: ""
            width: 360
            startAction: QQC2.Action { text: "Foto"; onTriggered: done += "f" }
            mainAction: QQC2.Action { text: "Take"; onTriggered: done += "t" }
            endAction: QQC2.Action { text: "Notiz"; onTriggered: done += "n" }
        }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function buttons(item) {
        return item instanceof KanteButton ? [item]
            : Array.from(item.children).reduce((all, child) => all.concat(buttons(child)), [])
    }

    function test_three_data() {
        return [{ tag: "system", kind: KanteStyle.Kind.System }, { tag: "kante", kind: KanteStyle.Kind.Kante },
                { tag: "light", kind: KanteStyle.Kind.KanteLight }]
    }
    function test_three(data) {
        KanteStyle.kind = data.kind
        const bar = createTemporaryObject(barComponent, tc)
        waitForRendering(bar)
        const all = buttons(bar)
        compare(all.map(b => b.text).join(), "Foto,Take,Notiz")
        for (const b of all) {
            verify(b.height >= 56, "for gloves: " + b.height)
            fuzzyCompare(b.width, all[0].width, 1)
        }
        compare(all.map(b => b.emphasis === KanteButton.Emphasis.Primary).join(), "false,true,false")
        all.forEach(b => mouseClick(b))
        compare(bar.done, "ftn")
    }

    QQC2.Action { id: longAction; text: "Sprachnotiz lang" }

    // A label wider than a third of the bar takes room from the short ones (seen in Klappe
    // Companion on a phone, once "Notiz" was renamed: "Sprachn…" beside "Foto").
    function test_longLabelIsWhole() {
        const bar = createTemporaryObject(barComponent, tc, { endAction: longAction })
        waitForRendering(bar)
        const all = buttons(bar)

        const needed = all.reduce((sum, b) => sum + b.implicitWidth, 0)
        const widest = Math.max(...all.map(b => b.implicitWidth))
        bar.width = Math.max(needed + 60, widest * 2)
        verify(widest > bar.width / 3, "the case: wider than a third")
        waitForRendering(bar)

        for (const b of all) {
            verify(b.width >= b.implicitWidth, b.text + ": " + b.width + " of " + b.implicitWidth)
        }

        const last = all[2]
        verify(last.mapToItem(bar, last.width, 0).x <= bar.width, "inside the bar")
    }

    // Not room enough for all: no button loses its label to a longer one.
    function test_tooLittleRoomStaysEqual() {
        const bar = createTemporaryObject(barComponent, tc, { endAction: longAction })
        waitForRendering(bar)
        const all = buttons(bar)
        bar.width = all.reduce((sum, b) => sum + b.implicitWidth, 0)
        waitForRendering(bar)

        for (const b of all) {
            fuzzyCompare(b.width, all[0].width, 1)
        }
    }

    function test_leftOutAndDisabled() {
        const bar = createTemporaryObject(barComponent, tc, { startAction: null })
        waitForRendering(bar)
        compare(buttons(bar).length, 2)
        bar.mainAction.enabled = false
        verify(!buttons(bar)[0].enabled)
    }

    function test_bottomInset() {
        const bar = createTemporaryObject(barComponent, tc)
        const before = bar.implicitHeight
        bar.bottomInset = 24
        compare(bar.implicitHeight, before + 24)
    }
}

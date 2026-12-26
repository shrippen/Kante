import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/**
 * KanteTrackTimeline's name column: the row's name and the eye button stay in it, also when the
 * icon theme lacks "view-visible" and the button shows its words instead (Klecks: they ran over
 * the track); without the button (`rowToggle: false`) the name stands alone. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteTimelineNames"
    width: 700
    height: 300
    visible: true
    when: windowShown

    readonly property string longName: "Kamera 2 mit einem sehr langen Namen"

    Component {
        id: timeline
        KanteTrackTimeline {
            width: 320
            labelWidth: 100
            hideText: "Ausblenden"
            showText: "Einblenden"
            tracks: [{ name: tc.longName, label: "blue", segments: [{ from: 0, to: 8, text: "Aufnahme" }] },
                     { name: "Ton", label: "", shown: false, segments: [] }]
        }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    // The right end of what is painted of each shown text left of the lane.
    function textEnds(line) {
        const texts = Parts.allShown(line, c => c.paintedWidth > 0 && c.opacity > 0 && c.elide !== undefined)
        return texts.map(t => ({ text: t.text, left: t.mapToItem(line, 0, 0).x, right: t.mapToItem(line, t.contentWidth, 0).x }))
            .filter(t => t.left < line.labelWidth - 1)
    }

    function nameLabel(line, name) {
        return Parts.first(line, c => c.text === name && c.elide !== undefined)
    }

    function test_missingIconStaysInTheColumn_data() {
        const rows = []
        for (const kind of ["System", "Kante"]) {
            for (const labelWidth of [60, 100, 150]) {
                rows.push({ tag: kind + " " + labelWidth, kind: KanteStyle.Kind[kind], labelWidth: labelWidth })
            }
        }
        return rows
    }
    function test_missingIconStaysInTheColumn(data) {
        KanteStyle.kind = data.kind
        const line = createTemporaryObject(timeline, tc, { labelWidth: data.labelWidth })
        const toggle = findChild(line, "toggle0")
        toggle.icon.name = "kante-no-such-icon"
        tryVerify(() => toggle.iconMissing)
        waitForRendering(line)

        const end = toggle.mapToItem(line, toggle.width, 0).x
        verify(end <= line.labelWidth, "the button ends at " + end)
        for (const t of textEnds(line)) {
            verify(t.right <= line.labelWidth, t.text + " ends at " + t.right)
        }
        const name = nameLabel(line, longName)
        verify(name.visible && name.width > 0, "the name keeps room beside the words")
        compare(toggle.Accessible.name, "Ausblenden: " + longName)
    }

    function test_iconButtonKeepsItsSize() {
        const line = createTemporaryObject(timeline, tc)
        const toggle = findChild(line, "toggle0")
        verify(toggle.visible)
        toggle.icon.name = ""
        toggle.icon.source = "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='8' height='8'><rect width='8' height='8'/></svg>"
        tryVerify(() => !toggle.iconMissing)
        compare(toggle.width, toggle.implicitWidth)
    }

    function test_withoutTheButton() {
        const line = createTemporaryObject(timeline, tc, { rowToggle: false })
        waitForRendering(line)
        verify(!findChild(line, "toggle0"), "no button")

        const name = nameLabel(line, longName)
        compare(name.mapToItem(line, 0, 0).x, KanteStyle.unit(4))
        verify(name.truncated, "a long name is shortened")
        for (const t of textEnds(line)) {
            verify(t.right <= line.labelWidth, t.text + " ends at " + t.right)
        }
        compare(nameLabel(line, "Ton").opacity, 0.4, "a hidden row stays dimmed")

        line.rowToggle = true
        verify(findChild(line, "toggle0"), "the button comes back")
    }

    function test_noRoomForNames_data() {
        const rows = []
        for (const kind of ["System", "Kante"]) {
            for (const rowToggle of [true, false]) {
                for (const labelWidth of [0, 10, 20, 30]) {
                    rows.push({ tag: [kind, rowToggle ? "button" : "name", labelWidth].join(" "),
                                kind: KanteStyle.Kind[kind], rowToggle: rowToggle, labelWidth: labelWidth })
                }
            }
        }
        return rows
    }
    // An empty lane shows its ground alone, whatever the name column has no room for. By pixel:
    // the platform's button draws its words in full when it has no room at all.
    function test_noRoomForNames(data) {
        KanteStyle.kind = data.kind
        const line = createTemporaryObject(timeline, tc, { rowToggle: data.rowToggle, labelWidth: data.labelWidth,
            tracks: [{ name: longName, label: "", segments: [] }], position: 10 })
        if (data.rowToggle) {
            const toggle = findChild(line, "toggle0")
            toggle.icon.name = "kante-no-such-icon"
            tryVerify(() => toggle.iconMissing)
        }
        waitForRendering(line)

        const image = grabImage(line)
        const top = line.rulerHeight + 1, bottom = line.rulerHeight + line.trackHeight - 2
        const ground = String(image.pixel(290, top))
        for (let y = top; y < bottom; y++) {
            for (let x = line.labelWidth; x < 290; x++) {
                if (String(image.pixel(x, y)) !== ground) {
                    fail("drawn over the lane at " + x + "," + y)
                }
            }
        }
    }
}

import QtQuick
import QtTest
import Kante

/** KanteFalseColor, its scale and KanteWaveform: levels, cells, the value of a cell, the band. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteFalseColor"
    width: 480
    height: 300
    visible: true
    when: windowShown

    Component {
        id: fieldComponent
        KanteFalseColor {
            width: 400
            height: 200
            columns: 4
            strength: 1
            locale: Qt.locale("en_US")
            values: [-1.5, -0.5, 0, 0.5, 1.5, null, 1 / 3, -1]
        }
    }
    Component {
        id: runningComponent
        Rectangle {
            y: 220
            width: 20
            height: 20
            NumberAnimation on x { from: 0; to: 400; duration: 1000; loops: Animation.Infinite }
        }
    }
    Component { id: scaleComponent; KanteFalseColorScale { title: "Blenden" } }
    Component {
        id: waveComponent
        KanteWaveform {
            width: 300
            height: 200
            minValue: -2
            maxValue: 2
            bandFrom: -0.5
            bandTo: 0.5
            model: [{ low: -1, mid: 0, high: 1 }, null, { low: -9, mid: -2, high: 0 }]
        }
    }

    function initTestCase() { KanteStyle.kind = KanteStyle.Kind.Kante }
    function cleanupTestCase() { KanteStyle.kind = KanteStyle.Kind.System }

    function test_levels() {
        const field = createTemporaryObject(fieldComponent, tc)
        compare(field.values.map(v => field.levelOf(v)).join(), "0,1,2,3,4,-1,2,1", "a bound belongs to the inner level")
        compare(field.levelOf(0.1 + 0.2 - 0.3 + 1 / 3), 2, "a rounding error is not over")
        field.tolerance = 0.5
        compare(field.levelOf(0.5), 2)
    }

    // The colours really drawn: one flat colour per cell, the picture where nothing is measured.
    function test_paint() {
        const field = createTemporaryObject(fieldComponent, tc)
        waitForRendering(field)
        const image = grabImage(field)
        const colours = [0, 1, 2, 3, 4].map(l => KanteStyle.falseColor(l).toString())
        compare(new Set(colours).size, 5)
        const at = (c, r) => image.pixel(c * 100 + 50, r * 100 + 50).toString()
        compare(at(0, 0), colours[0])
        compare(at(1, 0), colours[1])
        compare(at(2, 0), colours[2])
        compare(at(3, 0), colours[3])
        compare(at(0, 1), colours[4])
        verify(!colours.includes(at(1, 1)), "not measured: no colour")
    }

    function test_sameInEveryTheme() {
        const dark = [0, 1, 2, 3, 4].map(l => KanteStyle.falseColor(l).toString()).join()
        KanteStyle.kind = KanteStyle.Kind.KanteLight
        compare([0, 1, 2, 3, 4].map(l => KanteStyle.falseColor(l).toString()).join(), dark)
        KanteStyle.kind = KanteStyle.Kind.Kante
        for (let level = 0; level < 5; level++) {
            verify(KanteStyle.contrastOf(KanteStyle.falseColorInk, KanteStyle.falseColor(level)) >= 4.5, "text on level " + level)
        }
    }

    function test_cellAt() {
        const field = createTemporaryObject(fieldComponent, tc)
        compare(field.cellAt(10, 10), 0)
        compare(field.cellAt(399, 199), 7)
        compare(field.cellAt(-1, 10), -1)
        compare(field.cellAt(400, 10), -1)
        field.values = [0, 0, 0, 0, 0]
        compare(field.cellAt(250, 150), -1, "the last row is short")
    }

    // The value stands in the picture also for the cells at its edges.
    function test_value() {
        const field = createTemporaryObject(fieldComponent, tc)
        const mark = findChild(field, "kanteFalseColorMark")
        const label = findChild(field, "kanteFalseColorValue")
        verify(!mark.visible)
        field.values = field.values.concat([-0.04])
        for (const [cell, text] of [[0, "−1.5"], [2, "±0.0"], [3, "+0.5"], [4, "+1.5"], [7, "−1.0"], [8, "±0.0"]]) {
            field.current = cell
            verify(mark.visible)
            compare(label.text, text)
            compare(field.Accessible.description, text)
            const at = label.parent.mapToItem(field, 0, 0)
            verify(at.x >= 0 && at.x + label.parent.width <= field.width, "beside the picture: " + at.x)
            verify(at.y >= 0 && at.y + label.parent.height <= field.height, "beside the picture: " + at.y)
        }
        field.current = 5
        verify(!mark.visible, "nothing measured there")
        field.current = 99
        verify(!mark.visible)
    }

    // The decimal point is the language's, the sign stays.
    function test_valueLocale() {
        const field = createTemporaryObject(fieldComponent, tc, { current: 0 })
        const label = findChild(field, "kanteFalseColorValue")
        field.locale = Qt.locale("de_DE")
        compare(label.text, "−1,5")
        field.current = 3
        compare(label.text, "+0,5")
        field.locale = Qt.locale("en_US")
        compare(label.text, "+0.5")
    }

    function test_touch() {
        const field = createTemporaryObject(fieldComponent, tc)
        const finger = touchEvent(field)
        finger.press(0, field, 350, 50).commit()
        finger.release(0, field, 350, 50).commit()
        compare(field.current, 3)
        finger.press(0, field, 350, 50).commit()
        finger.release(0, field, 350, 50).commit()
        compare(field.current, -1, "a second tap takes the mark away")
    }

    // As on a phone: the picture runs, so frames are drawn while the finger is down, and Qt sends a
    // hover for the finger with each.
    function test_touchOverARunningPicture() {
        const field = createTemporaryObject(fieldComponent, tc)
        createTemporaryObject(runningComponent, tc)
        const tap = (x, y) => {
            const finger = touchEvent(field)
            finger.press(0, field, x, y).commit()
            wait(90)
            finger.release(0, field, x, y).commit()
            wait(50)
        }
        tap(350, 50)
        compare(field.current, 3)
        compare(field.shown, 3)
        tap(150, 50)
        compare(field.shown, 1)
        tap(150, 50)
        compare(field.shown, -1)
    }

    function test_hover() {
        const field = createTemporaryObject(fieldComponent, tc)
        mouseMove(field, 150, 50)
        tryCompare(field, "shown", 1)
        compare(field.current, -1, "a hover picks nothing")
        mouseMove(tc, 470, 290)
        tryCompare(field, "shown", -1)
    }

    function test_scale() {
        const scale = createTemporaryObject(scaleComponent, tc)
        const patches = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(patches.map(p => p.level).join(), "4,3,2,1,0", "bright on top")
        verify(Qt.colorEqual(patches[0].color, KanteStyle.falseColor(4)))
        verify(scale.implicitHeight > 0)
    }

    function test_scale_entries() {
        const entries = [
            { color: KanteStyle.exposureColor("red"), text: "Clip" },
            { color: KanteStyle.exposureColor("straw"), text: "Haut" },
            { color: KanteStyle.exposureColor("purple"), text: "Schwarz" }
        ]
        const scale = createTemporaryObject(scaleComponent, tc, { entries: entries })
        const patches = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(patches.length, 3)
        compare(patches.map(p => p.children[0].text).join(), "Clip,Haut,Schwarz", "first on top")
        verify(Qt.colorEqual(patches[1].color, KanteStyle.exposureColor("straw")))
        verify(Qt.colorEqual(patches[1].children[0].color, KanteStyle.exposureInk("straw")))
        scale.entries = []
        const own = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(own.length, 5, "empty: the five levels again")
    }

    // A line under a picture: one row, from under to over, the words whole.
    function test_scaleFlat() {
        const scale = createTemporaryObject(scaleComponent, tc, { orientation: Qt.Horizontal })
        waitForRendering(scale)
        const patches = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(patches.map(p => p.level).join(), "0,1,2,3,4", "under on the left")
        for (let i = 1; i < patches.length; i++) {
            compare(patches[i].y, patches[0].y, "one row")
            compare(patches[i].x, patches[i - 1].x + patches[i - 1].width, "side by side")
        }
        for (const p of patches) {
            verify(!p.children[0].truncated, p.children[0].text)
        }
        scale.entries = [{ color: "#000000", text: "0" }, { color: "#ffffff", text: "99" }]
        waitForRendering(scale)
        const own = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(own.map(p => p.children[0].text).join(), "0,99", "the first on the left")
        compare(own[0].y, own[1].y)

        // As wide as the picture above: no gap on the right, whatever the width divides into.
        scale.entries = Array.from({ length: 10 }, (_, i) => ({ color: "#000000", text: String(i) }))
        scale.width = 328
        waitForRendering(scale)
        const ten = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(ten[9].x + ten[9].width, 328, "flush on the right")
        compare(ten[9].y, ten[0].y, "still one row")

        // A width from a share or a ratio is no whole number: the last one must not wrap.
        scale.width = 328.5
        waitForRendering(scale)
        compare(ten[9].y, ten[0].y, "one row at 328.5 too")
    }

    // The words stay on their patch: the scale grows with them, or they shrink with the scale.
    function test_scaleLabels() {
        const scale = createTemporaryObject(scaleComponent, tc, { labels: ["viel zu dunkel", "zu dunkel", "passt", "zu hell", "viel zu hell"] })
        waitForRendering(scale)
        const texts = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch").map(p => p.children[0])
        for (const t of texts) {
            verify(t.contentWidth <= t.parent.width, t.text + ": " + t.contentWidth + " on " + t.parent.width)
            verify(!t.truncated, t.text)
        }
        scale.width = 60
        waitForRendering(scale)
        for (const t of texts) {
            verify(t.contentWidth <= t.parent.width, t.text + ": " + t.contentWidth + " on " + t.parent.width)
        }
    }

    function test_nothingYet() {
        failOnWarning(/TypeError/)
        const field = createTemporaryObject(fieldComponent, tc, { values: null })
        compare(field.rows, 0)
        field.values = undefined
        const wave = createTemporaryObject(waveComponent, tc, { model: null })
        compare(columns(wave).length, 0)
    }

    function columns(wave) {
        return Array.from(findChild(wave, "kanteWaveformPlot").children).filter(c => c.objectName === "kanteWaveformColumn")
    }

    function test_waveform() {
        const wave = createTemporaryObject(waveComponent, tc)
        const plot = findChild(wave, "kanteWaveformPlot")
        compare(wave.yOf(2), 0)
        compare(wave.yOf(-2), plot.height)
        compare(wave.yOf(-9), plot.height, "cut at the axis")
        const band = findChild(wave, "kanteWaveformBand")
        fuzzyCompare(band.y, plot.height * 3 / 8, 0.01)
        fuzzyCompare(band.height, plot.height / 4, 0.01)
        const all = columns(wave)
        compare(all.length, 3)
        compare(all.map(c => c.visible).join(), "true,false,true")
        fuzzyCompare(all[0].children[0].y, plot.height / 4, 0.01)
        fuzzyCompare(all[0].children[0].height, plot.height / 2, 0.01)
        compare(Math.round(all[2].x + all[2].width), Math.round(plot.width))
        wave.bandTo = wave.bandFrom
        verify(!band.visible)
    }

    // Labels stand where their value is: one outside the axis is not squeezed onto its end.
    function test_ticks() {
        const wave = createTemporaryObject(waveComponent, tc, { minValue: -0.5, maxValue: 0.5, ticks: [-1, -0.5, 0, 0.5, 1] })
        const plot = findChild(wave, "kanteWaveformPlot")
        const labels = Array.from(plot.children).filter(c => c.modelData !== undefined)
        compare(labels.map(l => l.modelData).join(), "-0.5,0,0.5")
        compare(labels.map(l => Math.round(l.y * 10)).join(), [plot.height, plot.height / 2, 0].map(y => Math.round(y * 10)).join())
    }

    function test_outsideTheAxis() {
        const wave = createTemporaryObject(waveComponent, tc, { minValue: -0.5, maxValue: 0.5,
            model: [{ low: -3, mid: -3, high: -3 }, { low: 3, mid: 3, high: 3 }] })
        const plot = findChild(wave, "kanteWaveformPlot")
        for (const column of columns(wave)) {
            for (const bar of column.children) {
                verify(bar.y >= 0 && bar.y + bar.height <= plot.height, "in the plot: " + bar.y + " + " + bar.height)
            }
        }
    }
}

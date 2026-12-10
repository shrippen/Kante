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
            values: [-1.5, -0.5, 0, 0.5, 1.5, null, 1 / 3, -1]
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
        for (const [cell, text] of [[0, "−1.5"], [2, "±0.0"], [3, "+0.5"], [4, "+1.5"], [7, "−1.0"]]) {
            field.current = cell
            verify(mark.visible)
            compare(label.text, text)
            const at = label.parent.mapToItem(field, 0, 0)
            verify(at.x >= 0 && at.x + label.parent.width <= field.width, "beside the picture: " + at.x)
            verify(at.y >= 0 && at.y + label.parent.height <= field.height, "beside the picture: " + at.y)
        }
        field.current = 5
        verify(!mark.visible, "nothing measured there")
        field.current = 99
        verify(!mark.visible)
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

    function test_hover() {
        const field = createTemporaryObject(fieldComponent, tc)
        mouseMove(field, 150, 50)
        tryCompare(field, "current", 1)
        mouseMove(tc, 470, 290)
        tryCompare(field, "current", -1)
    }

    function test_scale() {
        const scale = createTemporaryObject(scaleComponent, tc)
        const patches = Array.from(scale.children[0].children).filter(c => c.objectName === "kanteFalseColorPatch")
        compare(patches.map(p => p.level).join(), "4,3,2,1,0", "bright on top")
        verify(Qt.colorEqual(patches[0].color, KanteStyle.falseColor(4)))
        verify(scale.implicitWidth > 0 && scale.implicitHeight > 0)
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
}

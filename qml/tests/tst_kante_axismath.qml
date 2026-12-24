import QtQuick
import QtTest
import Kante
import "Parts.js" as Parts

/** KanteAxisMath: its steps, decimals and ends, and the labels the charts and the scale bar build on it. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteAxisMath"
    width: 800
    height: 600
    visible: true
    when: windowShown

    readonly property var german: Qt.locale("de_DE")

    Component { id: lineChart; KanteLineChart { width: 300; height: 150; axis: true; locale: tc.german } }
    Component { id: scatterChart; KanteScatterChart { width: 400; height: 300 } }
    Component { id: scaleBar; KanteScaleBar { targetWidth: 100; locale: tc.german } }
    Component { id: barChart; KanteBarChart { width: 300; height: 150; axis: true; locale: Qt.locale("en_US") } }

    function make(component, props) {
        return createTemporaryObject(component, tc, props)
    }
    // The scatter chart writes in the application's locale.
    function num(v, digits) {
        return Number(v).toLocaleString(Qt.locale(), 'f', digits)
    }
    function labels(items) {
        return items.map(i => i.label)
    }

    function test_steps() {
        compare(KanteAxisMath.niceStep(2.2), 2.5)
        compare(KanteAxisMath.niceStepBelow(2.4), 2)
        compare(KanteAxisMath.wholeStep(2.2), 5)
        compare(KanteAxisMath.wholeStep(0.1), 1)
        compare(KanteAxisMath.hourStep(3), 4)
        compare(KanteAxisMath.hourStep(200), 216)
    }

    function test_decimals() {
        compare(KanteAxisMath.decimalsOf(0.1 + 0.2), 1)
        compare(KanteAxisMath.decimalsOf(5e-7), KanteAxisMath.maxDecimals)
        compare(KanteAxisMath.decimalsOf(5e-7, KanteAxisMath.coarseTolerance), 0)
    }

    function test_axisAndTicks() {
        const a = KanteAxisMath.axis(NaN, NaN, 0.3, 9.2, 4)
        compare([a.lo, a.hi, a.step].join(" "), "0 10 2.5")
        compare(KanteAxisMath.ticks(a.lo, a.hi, a.step).join(" "), "0 2.5 5 7.5 10")
        // One value, both ends free: half a unit on each side.
        const one = KanteAxisMath.axis(NaN, NaN, 3, 3, 4)
        compare([one.lo, one.hi].join(" "), "2.5 3.5")
        // A fixed end beyond the data stays; the free side grows by one.
        const past = KanteAxisMath.axis(5, NaN, 0, 3, 4)
        compare([past.lo, past.hi].join(" "), "5 6")
    }

    function test_lineLabels() {
        const c = make(lineChart, { maxValue: 1 })
        compare([0, 1, 2, 3, 4].map(i => c.tickText(i)).join(" "), "0,00 0,25 0,50 0,75 1,00")
        c.maxValue = 0.1 + 0.2
        compare(c.tickText(1), "0,075")
        c.maxValue = 10
        compare(c.tickText(1), "2,5")
        compare(c.valueText(0.1 + 0.2), "0,3")
        compare(c.valueText(7 * 0.1), "0,7")
        compare(c.valueText(1 / 3), "0,333333")
        compare(c.valueText(2.675), "2,675")
        compare(c.valueText(1234567.1), "1.234.567,1")
        compare(c.valueText(16384.006), "16.384,006")
    }

    function test_scatterLabels_data() {
        return [
            { tag: "tens", x: 10, ends: [0, 2.5, 5, 7.5, 10], digits: 1 },
            { tag: "residue", x: 0.1 + 0.2, ends: [0, 0.1, 0.2, 0.3], digits: 1 },
            { tag: "quarters", x: 1, ends: [0, 0.25, 0.5, 0.75, 1], digits: 2 },
            // A step below 1e-6 is within the coarse tolerance: no decimals.
            { tag: "tiny", x: 2e-6, ends: [0, 5e-7, 1e-6, 1.5e-6, 2e-6], digits: 0 }
        ]
    }
    function test_scatterLabels(data) {
        const c = make(scatterChart, { xMin: 0, xMax: data.x, points: [{ x: 0, y: 0 }, { x: data.x, y: 1 }] })
        const shown = data.ends.filter(v => v <= data.x)
        compare(labels(c.xTickItems).join("|"), shown.map(v => num(v, data.digits)).join("|"))
        compare(c.tipOf(1).split("\n")[0].split(" · ")[0], "x " + num(data.x, data.digits + 1))
    }

    function test_scatterLevelKeys() {
        const c = make(scatterChart, { valueKey: "v", points: [{ x: 0, y: 0, v: 0 }, { x: 1, y: 1, v: 0.1 + 0.2 }] })
        compare(c.legendModel[0].text, num(0, 1) + "–" + num(0.1, 1))
    }

    function test_scaleBarLabels_data() {
        return [
            { tag: "half", length: 0.5, label: "0,5 m" },
            { tag: "eighth", length: 0.125, label: "0,125 m" },
            { tag: "residue", length: 0.1 + 0.2, label: "0,3 m" },
            { tag: "product", length: 7 * 0.1, label: "0,7 m" },
            { tag: "third", length: 1 / 3, label: "0,333333 m" },
            { tag: "large", length: 50, label: "50 m" },
            // From here the rest of length * 10^d is over 1e-9 although nothing follows.
            { tag: "far", length: 16384.006, label: "16.384,006 m" }
        ]
    }
    function test_scaleBarLabels(data) {
        const b = make(scaleBar, { pixelsPerUnit: 1, lengths: [data.length] })
        compare(b.label, data.label)
    }

    function test_barLabels() {
        const c = make(barChart, { values: [0.1 + 0.2] })
        compare(c.axisStep, 0.1)
        compare(c.format(c.scaleMax), "0.3")
        c.values = [7]
        compare(c.axisStep, 2)
        c.wholeSteps = true
        c.values = [9]
        compare(c.axisStep, 5)
        c.values = [1]
        compare(c.axisStep, 1)
    }

    // The decimal point is the language's, on the axis too; thousands stay ungrouped.
    function test_barLocale() {
        const c = make(barChart, { values: [7.5], unit: " h", locale: Qt.locale("de_DE") })
        compare([7.5, 0.25, -1.5, 1200.5, 3].map(v => c.format(v)), ["7,5 h", "0,25 h", "-1,5 h", "1200,5 h", "3 h"])
        c.values = [0.4]
        const shown = Parts.all(c, i => typeof i.text === "string").map(i => i.text)
        verify(shown.indexOf("0,1 h") >= 0, shown.join("|"))
        c.formatter = v => v + "!"
        compare(c.format(7.5), "7.5!", "the app's own text")
    }
}

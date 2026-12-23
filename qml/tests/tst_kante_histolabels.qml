import QtQuick
import QtTest
import Kante

/**
 * The labels of the timing histogram stand apart from each other and from the bars (Kontra,
 * QA Q1-11): "0" and "Mittel −5 ms" touched and lay on a bar.
 */
TestCase {
    id: tc
    name: "KanteHistogramLabels"
    width: 600
    height: 300
    visible: true
    when: windowShown

    Component {
        id: histComponent
        KanteTimingHistogram { width: 500; height: 220; counts: [0, 0, 1, 0, 1, 1, 1, 0, 0, 1]; firstBinMs: -50; binMs: 10; meanText: "Mittel"; bandText: "Ziel" }
    }

    // Every visible text that starts with `start`, as a rectangle in `hist`.
    function rects(item, start, hist) {
        const own = item.text !== undefined && String(item.text).indexOf(start) === 0 && item.visible && item.width > 0
            ? [item.mapToItem(hist, 0, 0, item.width, item.height)] : []
        return Array.from(item.children).reduce(function (all, child) { return all.concat(rects(child, start, hist)) }, own)
    }

    function test_bandBeyondTheBinsHasNoName() {
        const hist = createTemporaryObject(histComponent, tc, { bandMinMs: 80, bandMaxMs: 90 })
        waitForRendering(hist)
        compare(rects(hist, "Ziel", hist).length, 0)
    }

    // Zero in the middle of a bin has no edge label below it: the line keeps its name.
    function test_zeroInsideABinIsNamed() {
        const hist = createTemporaryObject(histComponent, tc, { counts: [1, 2, 1], firstBinMs: -15, meanMs: 0 })
        waitForRendering(hist)
        const zero = rects(hist, "0", hist).filter(function (r) { return r.x > hist.chart.padLeft })
        compare(zero.length, 1)
        verify(zero[0].y + zero[0].height <= hist.chart.y)
    }

    function test_longNameStaysInside() {
        const hist = createTemporaryObject(histComponent, tc, { width: 110, meanMs: 0, meanText: "Mittelwert aller Noten" })
        waitForRendering(hist)
        const name = rects(hist, "Mittelwert", hist)[0]
        verify(name.x + name.width <= hist.width, name.x + " + " + name.width)
    }

    // The chart's own labels, which the histogram no longer uses: only with their band.
    Component {
        id: chartComponent
        KanteBarChart { width: 300; height: 150; values: [1, 2, 1] }
    }
    function test_chartNamesOnlyAShownBand() {
        const chart = createTemporaryObject(chartComponent, tc, {
            ranges: [{ from: 1, to: 2, label: "Ziel" }, { from: 5, to: 7, label: "Ziel weg" }],
            markers: [{ at: 1, label: "Marke" }]
        })
        waitForRendering(chart)
        compare(rects(chart, "Ziel", chart).length, 1)
        compare(rects(chart, "Marke", chart).length, 1)
    }

    function test_labels_data() {
        return [
            { tag: "near zero", mean: -5, from: NaN, to: NaN },
            { tag: "at the left edge", mean: -50, from: NaN, to: NaN },
            { tag: "at the right edge", mean: 50, from: NaN, to: NaN },
            { tag: "band under the mean", mean: -5, from: -10, to: 10 },
            { tag: "band only", mean: NaN, from: 10, to: 30 }
        ]
    }

    function test_labels(row) {
        const hist = createTemporaryObject(histComponent, tc, { meanMs: row.mean, bandMinMs: row.from, bandMaxMs: row.to })
        waitForRendering(hist)
        const plotTop = hist.chart.mapToItem(hist, 0, 0).y
        const labels = rects(hist, "Mittel", hist).concat(rects(hist, "Ziel", hist))
        compare(labels.length, (isNaN(row.mean) ? 0 : 1) + (isNaN(row.from) ? 0 : 1))
        for (const label of labels) {
            verify(label.y + label.height <= plotTop, "above the bars: " + label.y + " + " + label.height + " <= " + plotTop)
            verify(label.x >= 0 && label.x + label.width <= hist.width, "inside")
        }
        if (labels.length === 2) {
            verify(labels[0].y + labels[0].height <= labels[1].y || labels[0].x + labels[0].width < labels[1].x
                   || labels[1].x + labels[1].width < labels[0].x, "apart")
        }
        compare(rects(hist, "0", hist).filter(function (r) { return r.y < plotTop + hist.chart.plotHeight - 1 && r.x > hist.chart.padLeft }).length, 0,
                "zero is said by the axis alone")
    }
}

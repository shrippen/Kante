import QtQuick
import QtTest
import Kante

/**
 * Cost of an app's own palette while its accent fades, once per frame. Not in the normal suite
 * (timings flicker). Run:
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -import qml -input qml/perf/tst_owntheme_perf.qml
 * Prints ms per derivation alone and per derivation put into KanteStyle with components bound.
 */
TestCase {
    id: tc
    name: "OwnThemePerf"
    width: 600
    height: 600
    when: windowShown

    readonly property int frames: 500

    Flow {
        anchors.fill: parent
        Repeater {
            model: 40
            Row {
                KanteButton { text: "Go"; emphasis: KanteButton.Emphasis.Primary }
                KanteChip { text: "label" }
            }
        }
    }

    function accent(i) {
        return Qt.hsla((i % 100) / 100, 0.8, 0.5, 1)
    }
    function perFrame(run) {
        let best = Infinity
        for (let round = 0; round < 5; round++) {
            const start = Date.now()
            for (let i = 0; i < frames; i++) {
                run(i)
            }
            best = Math.min(best, Date.now() - start)
        }
        return (best / frames).toFixed(3)
    }

    function test_fade() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        console.log("derive:", perFrame(i => KanteStyle.makePalette(KanteStyle.Brightness.Dark, accent(i), "cool")), "ms")
        console.log("derive and apply:", perFrame(i => {
            KanteStyle.ownPalette = KanteStyle.makePalette(KanteStyle.Brightness.Dark, accent(i), "cool")
        }), "ms")
        KanteStyle.ownPalette = null
        KanteStyle.kind = KanteStyle.Kind.System
    }
}

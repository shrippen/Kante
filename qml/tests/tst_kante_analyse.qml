import QtQuick
import QtTest
import Kante

/** The building blocks of a camera monitor: vectorscope, waveform panes and trace, page dots, frame guide, overlay button, false colour layer. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteAnalyse"
    width: 500
    height: 400
    visible: true
    when: windowShown

    Component { id: scopeComponent; KanteVectorscope { width: 300; height: 300 } }
    Component { id: waveComponent; KanteWaveform { width: 300; height: 200 } }
    Component { id: dotsComponent; KantePageDots { count: 3; names: ["Bild", "Wellenform", "Vektorskop"] } }
    Component { id: guideComponent; KanteFrameGuide { width: 400; height: 300 } }
    Component { id: buttonComponent; KanteOverlayButton { text: "Falschfarbe" } }
    Component { id: layerComponent; KanteFalseColorLayer { width: 100; height: 100 } }
    Component { id: signalSpyComponent; SignalSpy {} }
    Component { id: sourceComponent; Rectangle { width: 100; height: 100; color: "#808080" } }

    function initTestCase() { KanteStyle.kind = KanteStyle.Kind.Kante }
    function cleanupTestCase() { KanteStyle.kind = KanteStyle.Kind.System }

    function all(root, name) {
        const found = []
        const walk = item => {
            for (const child of item.children) {
                if (child.objectName === name) {
                    found.push(child)
                }
                walk(child)
            }
        }
        walk(root)
        return found
    }

    // Vectorscope

    function test_scope_targets_at_their_angles() {
        const scope = createTemporaryObject(scopeComponent, tc)
        const r = scope.radius100
        const targets = all(scope, "kanteVectorscopeTarget")
        compare(targets.length, 6)
        // Rec. 709 Cb/Cr of the 75 % bars, as the formula gives them.
        const want = { R: [102.9, 0.769], Mg: [49.7, 0.893], B: [354.8, 0.753], Cy: [282.9, 0.769], G: [229.7, 0.893], Yl: [174.8, 0.753] }
        for (const bar of scope.bars) {
            fuzzyCompare(bar.angle, want[bar.name][0], 0.1, bar.name + " angle")
            fuzzyCompare(bar.radius, want[bar.name][1], 0.005, bar.name + " radius")
        }
        // Red: a little left of the top; its box lies there.
        const red = scope.pointOf(scope.bars[0].angle, scope.bars[0].radius)
        compare(targets[0].x, red.x)
        verify(red.x < scope.center.x && red.y < scope.center.y)
        // Blue: right, a little below the middle, further than half the circle.
        const blue = scope.pointOf(scope.bars[2].angle, scope.bars[2].radius)
        verify(blue.x > scope.center.x + 0.7 * r && blue.y > scope.center.y)
        fuzzyCompare(Math.hypot(blue.x - scope.center.x, blue.y - scope.center.y), scope.bars[2].radius * r, 1e-6)
    }

    function test_scope_gain_hides_targets_that_leave_the_circle() {
        const scope = createTemporaryObject(scopeComponent, tc, { targets: [{ name: "Haut", angle: 123, radius: 0.4, color: "red" }, { name: "Weit", angle: 10, radius: 0.6, color: "red" }] })
        compare(all(scope, "kanteVectorscopeTarget").length, 6)
        compare(all(scope, "kanteVectorscopeOwn").length, 2)
        verify(!findChild(scope, "kanteVectorscopeGain").visible)
        scope.gain = 2
        compare(all(scope, "kanteVectorscopeTarget").length, 0, "every radius x 2 leaves the circle")
        compare(all(scope, "kanteVectorscopeOwn").length, 1, "0.4 x 2 stays, 0.6 x 2 leaves")
        const gain = findChild(scope, "kanteVectorscopeGain")
        verify(gain.visible)
        compare(gain.text, "2×")
        compare(scope.accessibleDescription, "")
        verify(scope.Accessible.description.indexOf("2×") >= 0)
    }

    function test_scope_skin_line_and_trace() {
        const scope = createTemporaryObject(scopeComponent, tc)
        verify(!findChild(scope, "kanteVectorscopeSkin").visible)
        verify(!findChild(scope, "kanteVectorscopeTrace").visible)
        scope.skinLine = true
        scope.traceSource = Qt.resolvedUrl("klappe-red.png")
        verify(findChild(scope, "kanteVectorscopeSkin").visible)
        const trace = findChild(scope, "kanteVectorscopeTrace")
        verify(trace.visible)
        compare(trace.width, scope.radius100 * 2)
        compare(trace.height, trace.width)
        compare(scope.Accessible.name, "Vektorskop")
    }

    // Waveform

    function test_wave_panes_split_the_plot() {
        const wave = createTemporaryObject(waveComponent, tc, { panes: ["R", "G", "B"] })
        const plot = findChild(wave, "kanteWaveformPlot")
        const panes = all(wave, "kanteWaveformPane")
        compare(panes.length, 3)
        compare(panes[0].x, 0)
        fuzzyCompare(panes[1].x, plot.width / 3, 1)
        fuzzyCompare(panes[0].width + panes[1].width + panes[2].width, plot.width, 1)
        // Each name in its role colour, every pane another.
        const colours = [wave.paneColor("R"), wave.paneColor("G"), wave.paneColor("B")].map(c => String(c))
        compare(new Set(colours).size, 3)
        compare(String(wave.paneColor("Y")), String(KanteStyle.stageTextColor))
        compare(all(wave, "kanteWaveformPane").length, 3)
        wave.panes = []
        compare(all(wave, "kanteWaveformPane").length, 0, "default: one pane")
    }

    function test_wave_trace_replaces_model_and_keeps_band() {
        const wave = createTemporaryObject(waveComponent, tc, { model: [{ low: -1, mid: 0, high: 1 }], bandFrom: -0.5, bandTo: 0.5 })
        const plot = findChild(wave, "kanteWaveformPlot")
        const columns = () => all(wave, "kanteWaveformColumn").length
        compare(columns(), 1)
        verify(!findChild(wave, "kanteWaveformTrace").visible)
        wave.traceSource = Qt.resolvedUrl("klappe-red.png")
        verify(findChild(wave, "kanteWaveformTrace").visible)
        compare(findChild(wave, "kanteWaveformTrace").width, plot.width)
        compare(columns(), 0, "the trace stands in place of the model")
        verify(findChild(wave, "kanteWaveformBand").visible)
    }

    function test_wave_ground_opacity() {
        const wave = createTemporaryObject(waveComponent, tc)
        compare(wave.color.a, 1)
        wave.groundOpacity = 0.4
        fuzzyCompare(wave.color.a, 0.4, 1e-3)
        compare(wave.color.r, KanteStyle.stageColor.r)
        wave.groundOpacity = 7
        compare(wave.color.a, 1, "cut to 0..1")
    }

    // Page dots

    function test_dots_current_wide_and_tap_target() {
        const dots = createTemporaryObject(dotsComponent, tc, { currentIndex: 1 })
        const slots = all(dots, "kantePageDot")
        const marks = all(dots, "kantePageDotMark")
        compare(slots.length, 3)
        tryCompare(marks[1], "width", dots.currentWidth)
        compare(marks[0].width, dots.dotSize)
        verify(marks[1].width > marks[0].width)
        compare(String(marks[1].color), String(KanteStyle.primaryColor))
        verify(String(marks[0].color) !== String(KanteStyle.primaryColor))
        for (const s of slots) {
            verify(s.width >= 44 && s.height >= 44, "tap area at least 44 px")
        }
        compare(slots[0].Accessible.name, "Bild")
        verify(slots[1].Accessible.selected)
    }

    function test_dots_tap_emits_activated() {
        const dots = createTemporaryObject(dotsComponent, tc)
        const spy = createTemporaryObject(signalSpyComponent, tc, { target: dots, signalName: "activated" })
        const slots = all(dots, "kantePageDot")
        mouseClick(slots[2], slots[2].width / 2, slots[2].height / 2)
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], 2)
        compare(dots.currentIndex, 0, "the app sets the page")
        // A tap on the padding beside the dot counts.
        mouseClick(slots[1], 2, 2)
        compare(spy.count, 2)
        compare(spy.signalArguments[1][0], 1)
    }

    function test_dots_names_and_keys() {
        const dots = createTemporaryObject(dotsComponent, tc, { names: [], currentIndex: 1 })
        compare(dots.nameOf(0), "1 / 3")
        const spy = createTemporaryObject(signalSpyComponent, tc, { target: dots, signalName: "activated" })
        dots.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(spy.signalArguments[0][0], 2)
        dots.currentIndex = 2
        keyClick(Qt.Key_Right)
        compare(spy.count, 1, "no page after the last")
    }

    // Frame guide

    function test_guide_wide_frame_on_4_3() {
        const guide = createTemporaryObject(guideComponent, tc, { ratio: 2.39, label: "2,39 : 1" })
        compare(guide.picture.width, 400)
        compare(guide.picture.height, 300)
        compare(guide.frame.width, 400)
        fuzzyCompare(guide.frame.height, 400 / 2.39, 1e-6)
        fuzzyCompare(guide.frame.y, (300 - 400 / 2.39) / 2, 1e-6)
        const label = findChild(guide, "kanteFrameGuideLabel")
        verify(label.visible)
        verify(label.x + label.width <= guide.frame.x + guide.frame.width)
        verify(label.y >= guide.frame.y)
        compare(label.text, "2,39 : 1")
    }

    function test_guide_narrow_frame_and_source_ratio() {
        const guide = createTemporaryObject(guideComponent, tc, { ratio: 1 })
        compare(guide.frame.width, 300)
        compare(guide.frame.height, 300)
        compare(guide.frame.x, 50, "pillarbox")
        guide.sourceRatio = 16 / 9
        fuzzyCompare(guide.picture.height, 225, 1e-6)
        compare(guide.frame.width, 225, "the frame lies in the picture")
        guide.ratio = 0
        verify(!findChild(guide, "kanteFrameGuideBorder").visible)
    }

    // Overlay button

    function test_overlay_button_toggles_and_is_tall_enough() {
        const button = createTemporaryObject(buttonComponent, tc, { checkable: true })
        verify(button.height >= 44)
        verify(button.implicitHeight >= 44)
        const spy = createTemporaryObject(signalSpyComponent, tc, { target: button, signalName: "toggled" })
        verify(!button.checked)
        mouseClick(button)
        verify(button.checked)
        compare(spy.count, 1)
        compare(String(button.ink), String(KanteStyle.primaryTextColor))
        mouseClick(button)
        verify(!button.checked)
        compare(String(button.ink), String(KanteStyle.stageTextColor))
        compare(button.Accessible.name, "Falschfarbe")
    }

    function test_overlay_button_plain_click() {
        const button = createTemporaryObject(buttonComponent, tc)
        const spy = createTemporaryObject(signalSpyComponent, tc, { target: button, signalName: "clicked" })
        mouseClick(button)
        compare(spy.count, 1)
        verify(!button.checked)
    }

    // False colour layer

    function test_layer_bands() {
        const layer = createTemporaryObject(layerComponent, tc, {
            bands: [{ from: 0, to: 0.1, color: "#0000ff" }, { from: 0.9, to: 1, color: "#ff0000" }]
        })
        compare(String(layer.colorAt(0.05)), String(Qt.color("#0000ff")))
        compare(String(layer.colorAt(0.95)), String(Qt.color("#ff0000")))
        compare(String(layer.colorAt(0.5)), String(Qt.rgba(0.5, 0.5, 0.5, 1)), "outside every band: grey luma")
        compare(String(layer.colorAt(0.1)), String(Qt.color("#0000ff")), "a bound belongs to the band")
        // The uniforms the shader reads.
        compare(layer.range0, Qt.vector4d(0, 0.1, 0, 0))
        compare(layer.tone1, Qt.vector4d(1, 0, 0, 1))
        compare(layer.range2, Qt.vector4d(2, -1, 0, 0), "no band: an empty range")
    }

    function test_layer_takes_six_bands_and_uses_the_shader() {
        const bands = Array.from({ length: 8 }, (_, i) => ({ from: i / 8, to: (i + 1) / 8, color: "white" }))
        const layer = createTemporaryObject(layerComponent, tc, { bands: bands, strength: 0.5 })
        compare(layer._bands.length, layer.maxBands)
        compare(layer.strength, 0.5)
        verify(String(layer.fragmentShader).indexOf("KanteFalseColorLayer.frag.qsb") >= 0)
    }

    function test_layer_paints_the_band() {
        const source = createTemporaryObject(sourceComponent, tc)
        const layer = createTemporaryObject(layerComponent, tc, {
            source: source,
            bands: [{ from: 0.4, to: 0.6, color: "#ff0000" }]
        })
        // Mid grey (0.5 luma) lies in the band. Needs a GPU path: the software renderer has no shaders.
        waitForRendering(layer)
        if (layer.GraphicsInfo.api === GraphicsInfo.Software) {
            skip("software renderer: no shaders")
        }
        const colorAt = () => {
            wait(200)
            return String(grabImage(layer).pixel(50, 50))
        }
        compare(colorAt(), String(Qt.color("#ff0000")), "in the band")
        layer.bands = [{ from: 0.7, to: 0.9, color: "#ff0000" }]
        compare(colorAt(), String(Qt.color("#808080")), "in no band: grey luma")
        layer.bands = [{ from: 0, to: 1, color: "#00ff00" }]
        layer.strength = 0
        compare(colorAt(), String(Qt.color("#808080")), "strength 0: the picture")
        layer.strength = 1
        compare(colorAt(), String(Qt.color("#00ff00")))
    }
}

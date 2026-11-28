import QtQuick
import QtTest
import Kante

/**
 * KanteShapeCanvas.captionHalo: off by default; on, every caption is outlined in the theme's
 * ground, in the dark and the light theme.
 */
TestCase {
    id: tc
    name: "KanteCaptionHalo"
    width: 800
    height: 600
    when: windowShown

    property int kindBefore: KanteStyle.Kind.System
    function init() {
        kindBefore = KanteStyle.kind
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
        KanteStyle.preferDark = false
        KanteStyle.preferLight = false
    }

    Component {
        id: canvasComponent
        KanteShapeCanvas {
            width: 400
            height: 300
            contentWidth: 20
            contentHeight: 15
            fitOnLoad: false
            zoom: 20
            shapes: [{ kind: "circle", points: [5, 5], radius: 1, label: "red", text: "A" },
                     { kind: "line", points: [1, 10, 4, 10], label: "red", text: "B" }]
        }
    }

    function texts(item) {
        const found = []
        const walk = function (it) {
            for (let i = 0; i < it.children.length; i++) {
                const child = it.children[i]
                if (child.lineHeightMode !== undefined) {
                    found.push(child)
                }
                walk(child)
            }
        }
        walk(item)
        return found
    }

    function make() {
        const c = createTemporaryObject(canvasComponent, tc.Window.contentItem)
        wait(20)
        return c
    }

    function test_offByDefault() {
        const c = make()
        compare(c.captionHalo, false)
        const t = texts(c)
        compare(t.length, 2)
        for (const text of t) {
            compare(text.style, Text.Normal)
        }
    }

    function test_onOutlinesEveryCaptionInTheGround() {
        const c = make()
        c.captionHalo = true
        const t = texts(c)
        compare(t.length, 2)
        for (const text of t) {
            compare(text.style, Text.Outline)
            compare(text.styleColor, KanteStyle.backgroundColor)
        }
    }

    // The ground follows the theme: the halo changes with it.
    function test_followsTheTheme() {
        const c = make()
        c.captionHalo = true
        KanteStyle.preferDark = true
        wait(20)
        const dark = texts(c)[0].styleColor.toString()
        compare(dark, KanteStyle.backgroundColor.toString())
        KanteStyle.preferDark = false
        KanteStyle.preferLight = true
        wait(20)
        const light = texts(c)[0].styleColor.toString()
        compare(light, KanteStyle.backgroundColor.toString())
        verify(light !== dark)
    }
}

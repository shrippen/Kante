import QtQuick
import QtTest
import Kante

/**
 * Stripboard colours: four surfaces with two inks. Data colours: the same in System; the light
 * theme has its own values.
 */
TestCase {
    id: tc
    name: "KanteStrip"
    width: 200
    height: 100
    when: windowShown

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferDark = false
        KanteStyle.preferLight = false
    }

    function test_names() {
        compare(KanteStyle.strips.join(), "int-day,ext-day,int-night,ext-night")
        compare(String(KanteStyle.stripColor("nope")), "transparent")
    }

    function test_themes() {
        KanteStyle.preferDark = true
        compare(String(KanteStyle.stripColor("int-night")), "#8da9c9")
        KanteStyle.kind = KanteStyle.Kind.System
        compare(String(KanteStyle.stripColor("int-night")), "#8da9c9")

        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferDark = false
        KanteStyle.preferLight = true
        compare(String(KanteStyle.stripColor("int-night")), "#aac4e0")
    }

    function test_contrast_data() {
        return [{ tag: "dark", light: false }, { tag: "light", light: true }]
    }

    // Both lines of text read on every strip (WCAG 1.4.3).
    function test_contrast(data) {
        KanteStyle.preferDark = !data.light
        KanteStyle.preferLight = data.light

        for (const name of KanteStyle.strips) {
            const ground = KanteStyle.stripColor(name)
            for (const ink of [KanteStyle.stripInk, KanteStyle.stripInkDim]) {
                const ratio = KanteStyle.contrastOf(ink, ground)
                verify(ratio >= 4.5, name + " " + ink + " reads " + ratio)
            }
        }
    }
}

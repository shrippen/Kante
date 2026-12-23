import QtQuick
import QtTest
import Kante

/**
 * Revision colours: the nine page colours of screenplay revisions in their fixed order. Data
 * colours like the labels: the same in System; light theme has the darker reading.
 */
TestCase {
    id: tc
    name: "KanteRevision"
    width: 200
    height: 100
    when: windowShown

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferDark = false
    }

    function test_order() {
        compare(KanteStyle.revisions.join(), "white,blue,pink,yellow,green,goldenrod,buff,salmon,cherry")
        for (let i = 0; i < KanteStyle.revisions.length; i++) {
            verify(KanteStyle.revisionColor(KanteStyle.revisions[i]).a > 0)
        }
        compare(String(KanteStyle.revisionColor("nope")), "transparent")
    }

    function test_every_value_data() {
        return [
            { tag: "dark", light: false, values: { white: "#f2efe6", blue: "#6e9df0", pink: "#f58fb5", yellow: "#f2dc4a", green: "#6fd072", goldenrod: "#e0a21a", buff: "#d4b483", salmon: "#f78670", cherry: "#ee5a72" } },
            { tag: "light", light: true, values: { white: "#717171", blue: "#2b66c0", pink: "#c03d7c", yellow: "#8f7400", green: "#2f7f35", goldenrod: "#9a6500", buff: "#8a6f3f", salmon: "#bf4c36", cherry: "#a3122f" } }
        ]
    }

    function test_every_value(data) {
        KanteStyle.preferDark = !data.light
        KanteStyle.preferLight = data.light
        for (const name in data.values) {
            compare(String(KanteStyle.revisionColor(name)), data.values[name], name)
        }
        KanteStyle.preferLight = false
    }

    function test_unknown_names() {
        for (const name of ["Blue", "white ", "", undefined]) {
            compare(String(KanteStyle.revisionColor(name)), "transparent", String(name))
        }
    }

    function test_dark() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferDark = true
        compare(String(KanteStyle.revisionColor("blue")), "#6e9df0")
        KanteStyle.kind = KanteStyle.Kind.System
        compare(String(KanteStyle.revisionColor("blue")), "#6e9df0")
    }

    function test_light() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferDark = false
        KanteStyle.preferLight = true
        compare(String(KanteStyle.revisionColor("white")), "#717171")
        KanteStyle.preferLight = false
    }
}

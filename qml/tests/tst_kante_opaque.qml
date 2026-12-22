import QtQuick
import QtTest
import Kante

/**
 * KanteStyle.opaqueSurfaces: dialog, toast and popup surfaces get alpha 1 (same RGB) for phones
 * in daylight; off by default. Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteOpaque"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Component {
        id: toastComponent
        KanteToast { title: "x"; width: 200 }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
    }

    function cleanup() {
        KanteStyle.opaqueSurfaces = false
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function test_default_translucent() {
        verify(!KanteStyle.opaqueSurfaces)
        verify(KanteStyle.dialogColor.a < 1)
    }

    function test_opaque_keeps_rgb() {
        var before = KanteStyle.dialogColor
        KanteStyle.opaqueSurfaces = true
        compare(KanteStyle.dialogColor.a, 1)
        compare(KanteStyle.dialogColor.r, before.r)
        compare(KanteStyle.dialogColor.g, before.g)
        compare(KanteStyle.dialogColor.b, before.b)
    }

    function test_toggle_back() {
        var before = KanteStyle.dialogColor.a
        KanteStyle.opaqueSurfaces = true
        KanteStyle.opaqueSurfaces = false
        compare(KanteStyle.dialogColor.a, before)
    }

    function test_toast_follows() {
        var toast = createTemporaryObject(toastComponent, tc)
        verify(toast)
        var card = null
        for (var i = 0; i < toast.data.length; i++) {
            if (toast.data[i].barColor !== undefined) {
                card = toast.data[i]
                break
            }
        }
        verify(card)
        verify(card.color.a < 1)
        KanteStyle.opaqueSurfaces = true
        compare(card.color.a, 1)
    }

    function test_dialog_follows() {
        var dlg = createTemporaryObject(dialogComponent, tc)
        verify(dlg)
        verify(dlg.kanteBackground.color.a < 1)
        KanteStyle.opaqueSurfaces = true
        compare(dlg.kanteBackground.color.a, 1)
    }

    Component {
        id: dialogComponent
        KanteDialog { title: "x" }
    }
}

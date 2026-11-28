import QtQuick
import QtQuick.Controls as QQC2
import QtTest
import Kante

/** KanteEdgeGrip: size, turned name, toggled by click and keys, accessibility. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteEdgeGrip"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Component {
        id: gripComponent
        KanteEdgeGrip {
            property int count: 0
            title: "Drehbuch"
            iconSource: "view-list-text"
            expandText: "Öffnen"
            collapseText: "Zuklappen"
            onToggled: count++
        }
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function labelOf(g) {
        return g.children.find(c => c instanceof Item && c.children.length > 0 && c.children[0] instanceof KanteSectionLabel).children[0]
    }

    function test_sizeAndTurn() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const g = createTemporaryObject(gripComponent, tc, { edge: Qt.LeftEdge })
        compare(g.width, KanteStyle.heightMedium)
        verify(g.height > g.pad * 2 + g.iconSize, "high enough for symbol and name")
        compare(labelOf(g).rotation, -90)

        g.edge = Qt.RightEdge
        compare(labelOf(g).rotation, 90)
    }

    function test_clickToggles() {
        const g = createTemporaryObject(gripComponent, tc, { x: 10, y: 10 })
        mouseClick(g)
        compare(g.count, 1)
        verify(g.activeFocus, "click focuses")
    }

    function test_keysToggle() {
        const g = createTemporaryObject(gripComponent, tc)
        g.forceActiveFocus()
        keyClick(Qt.Key_Space)
        keyClick(Qt.Key_Return)
        keyClick(Qt.Key_Enter)
        compare(g.count, 3)
        keyClick(Qt.Key_A)
        compare(g.count, 3)
    }

    function test_accessibleAndExpanded() {
        const g = createTemporaryObject(gripComponent, tc)
        compare(g.Accessible.name, "Drehbuch")
        compare(g.Accessible.description, "Öffnen")
        compare(g.QQC2.ToolTip.text, "Öffnen")
        g.expanded = true
        compare(g.Accessible.description, "Zuklappen")
        compare(g.ink, KanteStyle.focusColor)
    }

    function test_noIconIsShorter() {
        const g = createTemporaryObject(gripComponent, tc)
        const withIcon = g.implicitHeight
        g.iconSource = ""
        verify(g.implicitHeight < withIcon)
    }

    // A set height: the symbol over the name, centred as one group; too short, the name is cut.
    function test_tallStripCentresTheGroup() {
        const g = createTemporaryObject(gripComponent, tc, { height: 400 })
        const icon = g.children.find(c => c instanceof KanteIcon)
        const turned = labelOf(g).parent
        const top = icon.y
        const bottom = turned.y + turned.height
        verify(top > g.pad + 1, "icon is not pushed to the top: " + top)
        verify(Math.abs(top - (g.height - bottom)) <= 1, "group centred: " + top + " / " + (g.height - bottom))
        verify(turned.y >= icon.y + icon.height, "name under the icon")
        compare(labelOf(g).truncated, false)
    }

    function test_shortStripElidesTheName() {
        const g = createTemporaryObject(gripComponent, tc, { height: 60, title: "Ein sehr langer Name der Spalte" })
        const icon = g.children.find(c => c instanceof KanteIcon)
        const turned = labelOf(g).parent
        verify(labelOf(g).truncated, "name is elided")
        verify(turned.y >= icon.y + icon.height - 0.5, "name does not run over the icon")
        verify(turned.y + turned.height <= g.height - g.pad + 0.5, "name ends inside the strip")
        verify(icon.y >= g.pad - 0.5, "icon inside the strip")
    }
}

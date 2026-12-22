import QtQuick
import QtTest
import QtQuick.Controls as QQC2
import Kante

/**
 * `names` on a tab bar: the accessible name of each tab, and the tooltip of an icon-only tab.
 * Without names a tab is named by its label, else by its icon. Run: tools/check-qml.sh.
 */
Item {
    id: stage
    width: 600
    height: 120

    TestCase {
        id: tc
        name: "KanteTabNames"
        when: windowShown

        Component {
            id: barComponent
            KanteTabBar {
                model: ["Heute", ""]
                icons: ["", "configure"]
            }
        }

        function test_withoutNamesTheLabelOrTheIconNamesTheTab() {
            var bar = createTemporaryObject(barComponent, stage, { width: 500 })
            waitForRendering(bar)
            compare(bar.tabAt(0).Accessible.name, "Heute")
            compare(bar.tabAt(1).Accessible.name, "configure")
        }

        function test_aNameIsWhatAScreenReaderHears() {
            var bar = createTemporaryObject(barComponent, stage, { width: 500, names: ["Heute", "Einstellungen"] })
            waitForRendering(bar)
            compare(bar.tabAt(0).Accessible.name, "Heute")
            compare(bar.tabAt(1).Accessible.name, "Einstellungen")
        }

        Component { id: gearComponent; KanteGear { } }

        function test_aSignIsDrawnInTheTabsInk() {
            var bar = createTemporaryObject(barComponent, stage, { width: 500, model: ["Heute", ""], icons: [], signs: [null, gearComponent], names: ["Heute", "Einstellungen"] })
            waitForRendering(bar)
            var tab = bar.tabAt(1)
            var gear = findChild(tab, "tabSign")
            verify(gear, "the sign is there")
            verify(gear.visible)
            verify(gear.item, "loaded")
            compare(gear.item.color, tab.ink)
            verify(!findChild(bar.tabAt(0), "tabSign").visible, "no sign on a tab without one")
            compare(tab.Accessible.name, "Einstellungen")
        }

        function test_anIconOnlyTabHasItsNameAsTooltip() {
            var bar = createTemporaryObject(barComponent, stage, { width: 500, names: ["Heute", "Einstellungen"] })
            waitForRendering(bar)
            compare(bar.tabAt(1).QQC2.ToolTip.text, "Einstellungen")
            mouseMove(bar.tabAt(1))
            tryVerify(function () { return bar.tabAt(1).QQC2.ToolTip.visible })
        }

        // Without names an icon-only tab shows no tooltip, as before (not its icon's id).
        function test_withoutNamesNoTooltip() {
            var bar = createTemporaryObject(barComponent, stage, { width: 500 })
            waitForRendering(bar)
            mouseMove(bar.tabAt(1))
            wait(50)
            verify(!bar.tabAt(1).QQC2.ToolTip.visible)
        }
    }
}

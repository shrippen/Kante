import QtQuick
import QtTest
import Kante

/** KanteBarChart.goalColor and goalLabel: the goal line's colour and its name. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteBarChartGoal"
    width: 400
    height: 300
    visible: true
    when: windowShown

    Component {
        id: chartComponent
        KanteBarChart {
            width: 300
            height: 150
            values: [3, 5, 2]
            labels: ["A", "B", "C"]
        }
    }

    function named(item, name) {
        let out = []
        for (let i = 0; i < item.children.length; i++) {
            const c = item.children[i]
            if (c.objectName === name) {
                out.push(c)
            }
            out = out.concat(named(c, name))
        }
        return out
    }

    function test_defaultsStayAsBefore() {
        const c = createTemporaryObject(chartComponent, tc, { goal: 4 })
        compare(c.goalColor, KanteStyle.accentColor)
        compare(c.goalLabel, "")
        verify(!named(c, "kanteGoalLabel")[0].visible, "no label without text")
    }

    function test_labelSitsAboveTheLineAtTheRightEnd() {
        const c = createTemporaryObject(chartComponent, tc, { goal: 4, goalLabel: "Ziel 4", goalColor: "#888888" })
        const label = named(c, "kanteGoalLabel")[0]
        verify(label.visible)
        compare(label.x + label.width, c.width)
        verify(label.y + label.height <= c.yOf(4), "above the line")
        compare(named(c, "kanteGoal")[0].data[0].strokeColor, Qt.color("#888888"))
    }

    function test_noLabelWithoutAGoal() {
        const c = createTemporaryObject(chartComponent, tc, { goalLabel: "Ziel" })
        verify(!named(c, "kanteGoalLabel")[0].visible)
    }
}

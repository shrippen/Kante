import QtQuick
import QtTest
import Kante

/** KanteSteps.labelRoom: the room a named step keeps beside its label. */
TestCase {
    name: "KanteStepsLabelRoom"

    Component {
        id: stepsComponent
        KanteSteps { model: ["Analyse", "Auswahl", "Training", "Blender"]; current: 1; minStepWidth: 0 }
    }

    function test_default() {
        const s = createTemporaryObject(stepsComponent, this)
        compare(s.labelRoom, KanteStyle.unit(24))
    }

    function test_lessRoomNarrowsEveryStep() {
        const s = createTemporaryObject(stepsComponent, this)
        const wide = s.fullWidth
        s.labelRoom = KanteStyle.unit(18)
        fuzzyCompare(s.fullWidth, wide - 4 * KanteStyle.unit(6), 0.5)
    }
}

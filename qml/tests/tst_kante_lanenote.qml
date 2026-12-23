import QtQuick
import QtTest
import Kante

/** KanteLaneNote: its mark moves for a state changed while it exists. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteLaneNote"
    width: 200
    height: 200
    when: windowShown

    Component { id: laneNote; KanteLaneNote {} }

    function test_builtWithAStateStaysStill() {
        const n = createTemporaryObject(laneNote, tc, { st: "hit" })
        verify(!n.fresh)
    }

    function test_changeIsFreshForAWhile() {
        const n = createTemporaryObject(laneNote, tc)
        n.st = "wrong"
        verify(n.fresh)
        tryCompare(n, "fresh", false, KanteStyle.durationSlow + 1000)
    }
}

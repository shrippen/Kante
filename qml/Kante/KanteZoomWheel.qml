import QtQuick
import QtQuick.Templates as T
import "."

/**
 * A wheel that turns freely between a smallest and a largest value, as the zoom ring of a lens. It
 * lies over a live picture (stage colours), beside or in place of a KanteDetentWheel.
 *
 *   from, to      the ends, both above 0
 *   value         where it stands; set by the wheel, and by the app
 *   marks         the values engraved with their number ([18, 25, 35, 50])
 *   format        value => text, for the engraving and a screen reader
 *   orientation   Qt.Vertical (default, a side bar) or Qt.Horizontal (above a shutter)
 *   octave        pixels from a value to its double: equal ways change the picture equally
 *
 * Drag it, tap a place on it, turn the mouse wheel, or use the arrow keys (a notch), Page Up and
 * Page Down (the next mark), Home and End. Let go, it stays where it is.
 *
 *   moved(value)  the person turned it
 *   grain()       it ran over a notch: a fine tick
 *   detent()      it ran over a mark
 *   stopped()     it was turned against its end
 */
T.Control {
    id: ring

    property real from: 1
    property real to: 2
    property real value: from
    property var marks: []
    property var format: v => String(Math.round(v))
    property int orientation: Qt.Vertical
    property real octave: KanteStyle.unit(180)
    readonly property bool upright: orientation === Qt.Vertical
    readonly property bool usable: from > 0 && to > from
    /** Where it stands, in octaves above `from`. */
    readonly property real position: place(value)
    /** Its whole way, in octaves. */
    readonly property real way: usable ? Math.log2(to / from) : 0

    signal moved(real value)
    signal grain()
    signal detent()
    signal stopped()

    function place(v) {
        return usable && v > 0 ? Math.max(0, Math.min(way, Math.log2(v / from))) : 0
    }

    /** Turns to a place as the person does: ticks for what it ran over, stops at an end. */
    function turnTo(at) {
        if (!usable) {
            return
        }
        const before = position
        const next = Math.max(0, Math.min(way, at))
        if (next !== before) {
            // The exact ends: a power gives them back a hair off.
            value = next === 0 ? from : next === way ? to : from * Math.pow(2, next)
            moved(value)
            feel(before, next)
        }
        touch.mind(at)
    }

    function feel(a, b) {
        // What it arrives at counts, what it leaves does not.
        const eps = 1e-6
        const over = p => b > a ? p > a + eps && p <= b + eps : p < a - eps && p >= b - eps
        if (marks.some(m => over(place(m)))) {
            detent()
        } else if (Math.floor(a * notches.perOctave + eps) !== Math.floor(b * notches.perOctave + eps)) {
            grain()
        }
    }

    /** To the next mark in a direction, or the end. */
    function toMark(direction) {
        const eps = 1e-4
        const ahead = marks.filter(m => m >= from && m <= to).map(m => place(m)).filter(p => (p - position) * direction > eps)
        turnTo(ahead.length > 0 ? (direction > 0 ? Math.min(...ahead) : Math.max(...ahead)) : direction > 0 ? way : 0)
    }

    implicitWidth: upright ? KanteStyle.unit(72) : KanteStyle.unit(320)
    implicitHeight: upright ? KanteStyle.unit(320) : Math.max(48, KanteStyle.unit(48))
    focusPolicy: Qt.StrongFocus
    clip: true

    Keys.onPressed: event => {
        const notch = 1 / notches.perOctave
        const steps = { [Qt.Key_Down]: notch, [Qt.Key_Right]: notch, [Qt.Key_Up]: -notch, [Qt.Key_Left]: -notch }
        if (steps[event.key] !== undefined) {
            ring.turnTo(ring.position + steps[event.key])
        } else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            ring.toMark(event.key === Qt.Key_PageDown ? 1 : -1)
        } else if (event.key === Qt.Key_Home) {
            ring.turnTo(0)
        } else if (event.key === Qt.Key_End) {
            ring.turnTo(ring.way)
        } else {
            return
        }
        event.accepted = true
        ring.focusReason = Qt.TabFocusReason
    }

    Accessible.role: Accessible.Slider
    Accessible.name: format(value)
    Accessible.focusable: true
    Accessible.onIncreaseAction: turnTo(position + 1 / notches.perOctave)
    Accessible.onDecreaseAction: turnTo(position - 1 / notches.perOctave)

    // Dark enough that the engraving is read over a white picture.
    KantePolygon {
        objectName: "kanteZoomGround"
        anchors.fill: parent
        fillColor: Qt.alpha(KanteStyle.stageColor, 0.75)
        strokeColor: ring.visualFocus ? KanteStyle.focusColor : Qt.alpha(KanteStyle.stageTextColor, 0.4)
        strokeWidth: ring.visualFocus ? 2 : KanteStyle.borderWidth
        cutTopRight: KanteStyle.cutSmall
    }

    // The ring: it moves as one, its notches and numbers keep their place on it.
    Item {
        id: reel

        x: ring.upright ? 0 : ring.width / 2 - ring.position * ring.octave
        y: ring.upright ? ring.height / 2 - ring.position * ring.octave : 0

        Repeater {
            id: notches

            readonly property int perOctave: 12

            model: ring.usable ? Math.floor(ring.way * perOctave + 1e-6) + 1 : 0

            Rectangle {
                required property int index
                readonly property real at: index / notches.perOctave * ring.octave

                width: ring.upright ? KanteStyle.unit(6) : KanteStyle.borderWidth
                height: ring.upright ? KanteStyle.borderWidth : KanteStyle.unit(6)
                x: ring.upright ? ring.width - width : at - width / 2
                y: ring.upright ? at - height / 2 : 0
                color: Qt.alpha(KanteStyle.stageTextColor, 0.6)
            }
        }
        Repeater {
            model: ring.marks.filter(m => m >= ring.from && m <= ring.to)

            Item {
                id: mark

                required property real modelData
                readonly property real at: ring.place(modelData) * ring.octave

                objectName: "kanteZoomMark"
                x: ring.upright ? 0 : at
                y: ring.upright ? at : 0

                Rectangle {
                    width: ring.upright ? KanteStyle.unit(12) : KanteStyle.unit(2)
                    height: ring.upright ? KanteStyle.unit(2) : KanteStyle.unit(12)
                    x: ring.upright ? ring.width - width : -width / 2
                    y: ring.upright ? -height / 2 : 0
                    color: KanteStyle.stageTextColor
                }
                Text {
                    x: ((ring.upright ? ring.width - KanteStyle.unit(12) : 0) - width) / 2
                    y: ((ring.upright ? 0 : ring.height + KanteStyle.unit(8)) - height) / 2
                    text: ring.format(mark.modelData)
                    font: KanteStyle.headingFont(KanteStyle.defaultFont.pointSize)
                    color: KanteStyle.stageTextColor
                }
            }
        }
    }

    // Where the value is read: on the notches' side, clear of the number.
    Rectangle {
        objectName: "kanteZoomIndex"
        width: ring.upright ? KanteStyle.unit(18) : KanteStyle.unit(3)
        height: ring.upright ? KanteStyle.unit(3) : KanteStyle.unit(18)
        x: ring.upright ? ring.width - width : (ring.width - width) / 2
        y: ring.upright ? (ring.height - height) / 2 : 0
        color: KanteStyle.readable(KanteStyle.primaryColor, KanteStyle.stageColor)
    }

    MouseArea {
        id: touch

        readonly property real slack: KanteStyle.unit(6)
        readonly property int notch: 120
        // How far past an end it says stop, and where it forgets, in octaves.
        readonly property real endHit: 0.1
        readonly property real endFree: 0.05
        property bool turning: false
        property bool atEnd: false
        property real begun: 0
        property real start: 0

        function along(mouse) { return ring.upright ? mouse.y : mouse.x }

        /** Says once that the end is reached, until it was left. */
        function mind(asked) {
            const over = Math.max(-asked, asked - ring.way)
            if (over > endHit && !atEnd) {
                atEnd = true
                ring.stopped()
            } else if (over < endFree) {
                atEnd = false
            }
        }

        anchors.fill: parent
        preventStealing: true
        onPressed: mouse => {
            ring.forceActiveFocus(Qt.MouseFocusReason)
            ring.focusReason = Qt.MouseFocusReason
            turning = false
            atEnd = false
            start = along(mouse)
            begun = ring.position
        }
        onPositionChanged: mouse => {
            const way = along(mouse) - start
            if (!turning && Math.abs(way) > slack) {
                turning = true
                // From here on it follows the finger, without a jump over the slack.
                start = along(mouse)
                return
            }
            if (turning) {
                ring.turnTo(begun - way / ring.octave)
            }
        }
        onReleased: mouse => {
            if (!turning) {
                const middle = (ring.upright ? height : width) / 2
                // A tap past an end goes to it.
                ring.turnTo(Math.max(0, Math.min(ring.way, ring.position + (along(mouse) - middle) / ring.octave)))
            }
            turning = false
        }
        onCanceled: turning = false
        onWheel: event => ring.turnTo(ring.position - event.angleDelta.y / notch / notches.perOctave)
    }
}

import QtQuick
import QtQuick.Controls as QQC2
import "."

/**
 * Keeps the keyboard focus in view (1.49, WCAG 2.4.7 / 2.4.11): a long page in a Flickable
 * (a ScrollView's, a Kirigami.ScrollablePage's) did not move when Tab went below its edge,
 * so the focus ring sat off screen (Kontra: settings, lessons at 200 %).
 *
 *   KanteFocusFollow { flickable: page.flickable }
 *
 * Whenever the window's focus moves to an item inside `flickable.contentItem`, the view
 * scrolls the least it can so that item, plus `margin`, is visible; an item taller than the
 * view shows its top. Focus taken by the mouse never moves the view: a button takes the focus on
 * press, and a scroll then would move it away from the pointer and lose the click. Rows and tiles
 * focus themselves from a tap and have no focusReason, so a pointer press in the flickable counts
 * too, until its release has been handled.
 * Focus that returns because a page or dialog over this one closed does not move the view either:
 * it stays where the person left it. Tab or a call that brings the focus back from a neighbour does.
 * `topInset`: height of something that covers the view's top (a sticky header over the
 * content); the focused item is kept below it, not under it.
 */
QtObject {
    id: follow

    property Flickable flickable: null
    /** Room kept between the focused item and the view's edge. */
    property real margin: KanteStyle.unit(16)
    property bool enabled: true
    property real topInset: 0

    readonly property Item focusItem: flickable && flickable.Window.window
                                      ? flickable.Window.activeFocusItem : null

    onFocusItemChanged: {
        // Nothing has it for a moment: the window's root or another item around the flickable.
        if (!focusItem || !flickable || _lies(flickable, focusItem)) {
            return
        }
        if (!contains(focusItem)) {
            _covered = _covered && (_lies(focusItem, flickable.QQC2.Overlay.overlay) || _holders.every(item => item && item.focus))
            return
        }
        const back = _covered && focusItem === _last && !_byTab(focusItem)
        _last = focusItem
        _holders = _focused(focusItem)
        _covered = true
        if (!back) {
            reveal(focusItem)
        }
    }

    // The item in the content that had the focus last, and the items that hold it there: itself and
    // the focus scopes around it.
    property Item _last: null
    property var _holders: []
    // Only something over the page is active: a popup, or another page, and then they hold the focus
    // still. A neighbour takes it from one of them.
    property bool _covered: false

    // True when `item` is `outer` or lies in it.
    function _lies(item, outer) {
        for (let p = item; p; p = p.parent) {
            if (p === outer) {
                return true
            }
        }
        return false
    }

    function _focused(item) {
        const holders = []
        for (let p = item; p && p !== flickable; p = p.parent) {
            if (p.focus) {
                holders.push(p)
            }
        }
        return holders
    }

    // Rows and tiles have no focusReason; Controls from another focus scope do.
    function _byTab(item) {
        return item.focusReason === Qt.TabFocusReason || item.focusReason === Qt.BacktabFocusReason
    }

    /** True from a press in the flickable until the events of its release are handled. */
    property bool pointing: false

    // Watches without grabbing, so taps and drags still reach the content. Made per flickable:
    // a handler declared here has no item to belong to.
    property Component pointerComponent: Component {
        PointHandler {
            acceptedButtons: Qt.AllButtons
            onActiveChanged: {
                if (active) {
                    follow.pointing = true
                } else {
                    // A row focuses itself on release; that focus change comes before this call.
                    Qt.callLater(function () { follow.pointing = false })
                }
            }
        }
    }
    property PointHandler pointer: null

    onFlickableChanged: {
        if (pointer) {
            pointer.destroy()
        }
        pointer = flickable ? pointerComponent.createObject(flickable) : null
    }
    Component.onCompleted: {
        if (flickable && !pointer) {
            pointer = pointerComponent.createObject(flickable)
        }
    }

    /** True when `item` lies in the flickable's content. */
    function contains(item) {
        return _lies(item, flickable.contentItem)
    }

    /** contentY that shows `top`..`bottom` (content coordinates) with the least move. */
    function targetY(top, bottom) {
        const view = flickable.height - topInset
        const y = flickable.contentY
        let next = y
        if (bottom - top + 2 * margin > view || top - margin - topInset < y) {
            next = top - margin - topInset
        } else if (bottom + margin > y + flickable.height) {
            next = bottom + margin - flickable.height
        }
        const low = flickable.originY - flickable.topMargin
        const high = Math.max(low, flickable.originY + flickable.contentHeight + flickable.bottomMargin - flickable.height)
        return Math.max(low, Math.min(high, next))
    }

    function reveal(item) {
        if (!enabled || !item || !flickable || !contains(item)) {
            return
        }
        if (pointing || item.focusReason === Qt.MouseFocusReason) {
            return
        }
        const p = item.mapToItem(flickable.contentItem, 0, 0)
        flickable.contentY = targetY(p.y, p.y + item.height)
    }
}

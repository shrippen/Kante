import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import Kante

// A dressed item's text colour follows its own `enabled`, also once a shallow scope let go of
// the items (its target is enabled again).
TestCase {
    id: tc
    name: "ScopeShallow"
    width: 300
    height: 200
    when: windowShown

    Component {
        id: shallowTree
        Item {
            id: tgt
            property alias leaf: leafItem
            KanteScope {
                target: tgt
                shallow: true
            }
            Item { id: leafItem }
        }
    }

    Component {
        id: windowTree
        Item {
            id: content
            property Item bar: null
            property Item leaf: bar ? bar.children[0] : null
            KanteScope { target: content }
        }
    }

    Component {
        id: barComponent
        Item {
            enabled: false
            Item {}
        }
    }

    Component {
        id: barScopeComponent
        KanteBarScope {}
    }

    function cleanup() {
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function text(item) {
        return item.Kirigami.Theme.textColor
    }

    function test_shallow_leaf_off_after_target_on() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const o = createTemporaryObject(shallowTree, tc.Window.contentItem)
        wait(50)
        o.enabled = false
        // Swept once it stayed disabled for the scope's `disabledDelay`.
        tryVerify(() => Qt.colorEqual(text(o.leaf), KanteStyle.disabledTextColor), 2000, "dressed " + text(o.leaf))
        o.enabled = true
        wait(20)
        verify(Qt.colorEqual(text(o.leaf), KanteStyle.textColor), "target on " + text(o.leaf))
        o.leaf.enabled = false
        wait(20)
        verify(Qt.colorEqual(text(o.leaf), KanteStyle.disabledTextColor),
               "leaf off, text " + text(o.leaf) + ", not " + KanteStyle.disabledTextColor)
    }

    // A bar made while disabled (a page off view), its scope shallow, in a window with its own scope.
    function test_bar_item_off_after_bar_on() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const o = createTemporaryObject(windowTree, tc.Window.contentItem)
        wait(50)
        o.bar = barComponent.createObject(o)
        barScopeComponent.createObject(o.bar, { target: o.bar })
        wait(50)
        o.bar.enabled = true
        wait(20)
        o.leaf.enabled = false
        wait(20)
        verify(Qt.colorEqual(text(o.leaf), KanteStyle.disabledTextColor),
               "bar item off, text " + text(o.leaf) + ", not " + KanteStyle.disabledTextColor)
    }

    // A page that is disabled while it slides in and enabled again is never swept.
    function test_shallow_short_disable_sweeps_nothing() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const o = createTemporaryObject(shallowTree, tc.Window.contentItem)
        wait(50)
        const scope = o.children.find(c => c.shallow === true)
        verify(scope, "scope")
        o.enabled = false
        wait(scope.disabledDelay / 4)
        o.enabled = true
        wait(scope.disabledDelay * 2)
        compare(scope.watchedCount, 0, "watched")
        verify(!Qt.colorEqual(text(o.leaf), KanteStyle.disabledTextColor), "leaf not dressed " + text(o.leaf))
        compare(Object.keys(scope.dressed).length, 0, "dressed")
    }

    // Disabled for longer than the delay: swept; before that, not yet.
    function test_shallow_long_disable_sweeps_after_delay() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        const o = createTemporaryObject(shallowTree, tc.Window.contentItem)
        wait(50)
        const scope = o.children.find(c => c.shallow === true)
        o.enabled = false
        wait(scope.disabledDelay / 4)
        compare(scope.watchedCount, 0, "not swept yet")
        tryVerify(() => scope.watchedCount > 0, 2000, "swept")
    }
}

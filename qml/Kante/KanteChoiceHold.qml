import QtQuick

/**
 * The user's choice in KanteSegmented and KanteTabBar (not for apps). It lies on top of the
 * caller's binding of `currentIndex`; a plain write would destroy that binding.
 *
 *   hold(i)     currentIndex = i:       binding aside    [ A ][*B*]
 *   activated   the caller reads i and takes it, or not
 *   when=false  binding back:           the true value   [*A*][ B ]
 *
 * Without a binding the choice stays. A value or binding the caller sets meanwhile wins.
 */
Binding {
    id: choice

    property int picked

    property: "currentIndex"
    value: picked
    when: false
    restoreMode: Binding.RestoreBinding

    // The caller ends the hold with `when = false`, not through a function: an app may drop
    // the bar in `activated`, and its functions can no longer run then.
    function hold(i) {
        picked = i
        when = true
    }
}

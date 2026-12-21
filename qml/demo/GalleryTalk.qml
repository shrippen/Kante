import QtQuick
import QtQuick.Layouts
import Kante

// The round talk button walks through its states on click, as an app would drive it: a press
// listens, the release makes it think, then it speaks and is ready again by itself.
RowLayout {
    spacing: KanteStyle.unit(14)
    KanteTalkRound {
        id: walker
        level: 0.6
        onTalkStarted: talkState = KanteTalkButton.State.Listening
        onTalkEnded: { talkState = KanteTalkButton.State.Thinking; next.restart() }
        onInterruptRequested: talkState = KanteTalkButton.State.Ready
        onErrorActionRequested: talkState = KanteTalkButton.State.Ready
        Timer {
            id: next
            interval: 1200
            onTriggered: {
                if (walker.talkState === KanteTalkButton.State.Thinking) {
                    walker.talkState = KanteTalkButton.State.Speaking
                    restart()
                } else if (walker.talkState === KanteTalkButton.State.Speaking) {
                    walker.talkState = KanteTalkButton.State.Ready
                }
            }
        }
    }
    KanteTalkRound { talkState: KanteTalkButton.State.Speaking }
    KanteTalkRound { talkState: KanteTalkButton.State.Error }
}

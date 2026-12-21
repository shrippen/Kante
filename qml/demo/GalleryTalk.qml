import QtQuick
import QtQuick.Layouts
import Kante

// The round talk button walks through its states on click, as an app would drive it.
RowLayout {
    spacing: KanteStyle.unit(14)
    KanteTalkRound {
        level: 0.6
        onTalkStarted: talkState = KanteTalkButton.State.Listening
        onTalkEnded: talkState = KanteTalkButton.State.Thinking
        onInterruptRequested: talkState = KanteTalkButton.State.Ready
        onErrorActionRequested: talkState = KanteTalkButton.State.Ready
    }
    KanteTalkRound { talkState: KanteTalkButton.State.Speaking }
    KanteTalkRound { talkState: KanteTalkButton.State.Error }
}

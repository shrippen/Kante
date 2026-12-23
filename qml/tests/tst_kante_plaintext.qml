import QtQuick
import QtTest
import Kante

/**
 * Text from outside (a title, a message, a file name) is shown as the text it is: markup in it
 * loads no picture and changes no look.
 */
TestCase {
    id: tc

    name: "KantePlainText"
    width: 600
    height: 400
    visible: true
    when: windowShown

    readonly property string markup: "<img src='file:///none.png'><b>x</b>"

    Component { id: callout; KanteCallout { width: 400; title: tc.markup; text: tc.markup } }
    Component { id: toast; KanteToast { width: 400; title: tc.markup; text: tc.markup } }
    Component { id: row; KanteListRow { width: 400; text: tc.markup } }
    Component { id: chip; KanteChip { text: tc.markup } }
    Component { id: heard; KanteHeardLine { width: 400; text: tc.markup } }
    Component { id: dialog; KanteDialog { title: tc.markup } }
    Component {
        id: ownHeader
        KanteDialog { title: "Settings"; header: Text { textFormat: Text.RichText; text: "<b>Own</b>" } }
    }
    Component { id: message; KanteMessage { width: 400; author: tc.markup; text: tc.markup } }
    Component { id: automatic; Text { textFormat: Text.AutoText } }
    Component { id: update; KanteUpdateCheck { project: "kante"; version: "1.0.0"; enabled: false } }

    // Every text item below `item` that shows the markup.
    function shown(item) {
        let found = []
        for (const child of item.children) {
            if (child instanceof Text && /img/i.test(child.text)) {
                found.push(child)
            }
            found = found.concat(shown(child))
        }
        return found
    }

    function test_components_data() {
        return [
            { tag: "callout", part: callout }, { tag: "row", part: row }, { tag: "chip", part: chip },
            { tag: "heard", part: heard }, { tag: "message", part: message }, { tag: "toast", part: toast }
        ]
    }

    function test_components(data) {
        const item = createTemporaryObject(data.part, tc)
        const texts = shown(item)
        verify(texts.length > 0, "shows the text")
        for (const text of texts) {
            compare(text.textFormat, Text.PlainText)
        }
    }

    // The style draws the title in System; asking for the picture would leave a warning.
    function test_dialogTitle() {
        failOnWarning(/none\.png|Binding loop/)
        const item = createTemporaryObject(dialog, tc)
        item.open()
        tryCompare(item, "opened", true)
        for (const text of shown(item.header)) {
            compare(text.textFormat, Text.PlainText)
        }
        item.close()
    }

    // An app's own header keeps the format it asks for.
    function test_dialogOwnHeader() {
        failOnWarning(/Binding loop/)
        const item = createTemporaryObject(ownHeader, tc)
        compare(item.header.textFormat, Text.RichText)
    }

    // A tool tip belongs to the app's style, which guesses the format: no "<" starts a tag, and
    // no "&" a character of its own.
    function test_toolTip_data() {
        return ["<b>x</b>", "&lt;< b>x", "a &lt; b", "3 < 4 & 5"].map(text => ({ tag: text, text: text }))
    }

    function test_toolTip(data) {
        const plain = createTemporaryObject(automatic, tc, { textFormat: Text.PlainText, text: data.text })
        const guess = createTemporaryObject(automatic, tc, { text: KanteStyle.tipText(data.text) })
        fuzzyCompare(guess.contentWidth, plain.contentWidth, 0.5)
    }

    // Nor does one that an older Kante has put into the app's settings.
    function test_storedVersion() {
        const memory = JSON.stringify({ at: Date.now(), from: "1.0.0", latest: { version: "2.0.0<b>", url: "https://example.org/" } })
        const check = createTemporaryObject(update, tc, { enabled: true, memory: memory })
        check.check(false)
        compare(check.latestVersion, "")
    }

    function test_updateVersion_data() {
        return [
            { tag: "plain", version: "1.2.0", takes: true }, { tag: "extra", version: "v2.0.0-rc.1", takes: true },
            { tag: "markup", version: "2.0.0<img src='x'>", takes: false }, { tag: "words", version: "new one", takes: false }
        ]
    }

    function test_updateVersion(data) {
        const check = createTemporaryObject(update, tc)
        check.receive(JSON.stringify({ format: 1, projects: { kante: { version: data.version, url: "https://example.org/" } } }))
        compare(check.latestVersion !== "", data.takes)
    }
}

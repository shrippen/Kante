import QtQuick
import QtTest
import QtQuick.Controls as QQC2
import QtQuick.Controls.impl
import Kante
import "Parts.js" as Parts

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
        return Parts.all(item, c => c instanceof Text && /img/i.test(c.text))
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

    Component { id: button; KanteButton { } }
    Component { id: toolButton; KanteToolButton { } }
    Component { id: toggle; KanteSwitch { } }
    Component { id: combo; KanteComboBox { model: ["a", tc.markup] } }
    Component { id: field; KanteTextField { } }
    Component { id: area; KanteTextArea { width: 200 } }
    Component { id: ownLabel; KanteButton { text: "Save"; contentItem: Text { text: "<b>Own</b>" } } }

    // What the app's style draws, shown or hidden under Kante's look: before, the buttons and the
    // combo box's list crashed the app, the others asked for the picture.
    function test_platformLabels_data() {
        const parts = [
            { name: "button", part: button, key: "text" }, { name: "tool button", part: toolButton, key: "text" },
            { name: "switch", part: toggle, key: "text" }, { name: "field", part: field, key: "placeholderText" },
            { name: "area", part: area, key: "placeholderText" }
        ]
        const rows = []
        for (const p of parts) {
            for (const kind of [KanteStyle.Kind.System, KanteStyle.Kind.Kante]) {
                rows.push({ tag: p.name + " " + kind, part: p.part, key: p.key, kind: kind })
            }
        }
        return rows
    }

    function test_platformLabels(data) {
        failOnWarning(/none\.png|Binding loop/)
        KanteStyle.kind = data.kind
        const made = createTemporaryObject(data.part, tc, { [data.key]: tc.markup })
        waitForRendering(made)
        compare(made[data.key], tc.markup)

        const changed = createTemporaryObject(data.part, tc, { [data.key]: "plain" })
        waitForRendering(changed)
        changed[data.key] = tc.markup
        wait(50)
        changed[data.key] = "plain"
        wait(50)
        compare(changed[data.key], "plain")
        KanteStyle.kind = KanteStyle.Kind.System
    }

    // The guard in controls of the app's own, as the README says: nothing but the owner to name.
    Component { id: ownField; QQC2.TextField { id: f; placeholderText: tc.markup; KantePlatformText { owner: f } } }
    Component { id: ownArea; QQC2.TextArea { id: a; placeholderText: tc.markup; KantePlatformText { owner: a } } }
    Component { id: ownButton; QQC2.Button { id: b; text: tc.markup; KantePlatformText { owner: b } } }
    Component { id: ownCheck; QQC2.CheckBox { id: c; text: tc.markup; KantePlatformText { owner: c } } }
    Component { id: ownRow; QQC2.ItemDelegate { id: d; text: tc.markup; KantePlatformText { owner: d } } }

    function test_ownControls_data() {
        return [
            { tag: "field", part: ownField }, { tag: "area", part: ownArea }, { tag: "button", part: ownButton },
            { tag: "check box", part: ownCheck }, { tag: "list row", part: ownRow }
        ]
    }

    function test_ownControls(data) {
        failOnWarning(/none\.png|Binding loop/)
        waitForRendering(createTemporaryObject(data.part, tc))
    }

    function test_comboRows() {
        failOnWarning(/none\.png|Binding loop/)
        const box = createTemporaryObject(combo, tc)
        box.popup.open()
        tryCompare(box.popup, "opened", true)
        compare(box.popup.contentItem.itemAtIndex(1).Accessible.name, tc.markup)
        box.popup.close()
    }

    Component { id: ownIcon; KanteButton { text: tc.markup; contentItem: IconLabel { text: "Own" } } }
    Component { id: ownStyled; KanteSwitch { id: s; text: "<b>x</b>"; contentItem: Text { text: s.text; textFormat: Text.StyledText } } }

    // An app's own content keeps its text and the format it names, also after a change.
    function test_ownContent() {
        const icon = createTemporaryObject(ownIcon, tc)
        compare(icon.contentItem.text, "Own")
        icon.text = "Name"
        wait(20)
        compare(icon.contentItem.text, "Own")

        const styled = createTemporaryObject(ownStyled, tc)
        styled.text = "<i>y</i>"
        wait(20)
        compare(styled.contentItem.textFormat, Text.StyledText)
    }

    Component {
        id: ownLater
        KanteButton {
            id: k
            property bool saving: false
            text: "Save"
            contentItem: IconLabel { text: k.saving ? "Saving" : k.text }
        }
    }
    Component { id: ownEmpty; KanteToolButton { property string shown: ""; contentItem: IconLabel { text: parent ? parent.shown : "" } } }
    Component { id: ownInField; KanteTextField { property alias note: note; Text { id: note } } }
    Component { id: other; IconLabel { text: "Other" } }

    // Also one that starts with the control's text, or with none, and changes later.
    function test_ownContentLater() {
        const save = createTemporaryObject(ownLater, tc)
        save.saving = true
        compare(save.contentItem.text, "Saving")

        const empty = createTemporaryObject(ownEmpty, tc)
        empty.shown = "Later"
        compare(empty.contentItem.text, "Later")

        compare(createTemporaryObject(ownInField, tc).note.textFormat, Text.AutoText)
    }

    Component { id: ownCheckText; QQC2.CheckBox { id: q; KantePlatformText { owner: q } } }
    Component { id: ownRadioText; QQC2.RadioButton { id: r; KantePlatformText { owner: r } } }
    Component { id: ownSwitch; KanteSwitch { property alias own: own; contentItem: Text { id: own } } }

    // Fusion and Material draw these with a bare Text: also from no text to markup, and back.
    function test_startsEmpty_data() {
        const rows = []
        const parts = { "switch": toggle, "check box": ownCheckText, "radio button": ownRadioText, "button": button, "tool button": toolButton }
        for (const name in parts) {
            for (const kind of [KanteStyle.Kind.System, KanteStyle.Kind.Kante]) {
                rows.push({ tag: name + " " + kind, part: parts[name], kind: kind })
            }
        }
        return rows
    }

    function test_startsEmpty(data) {
        failOnWarning(/none\.png|Binding loop/)
        KanteStyle.kind = data.kind
        const item = createTemporaryObject(data.part, tc)
        waitForRendering(item)
        for (const text of [tc.markup, "", tc.markup]) {
            item.text = text
            wait(30)
        }
        KanteStyle.kind = KanteStyle.Kind.System
    }

    function test_ownSwitchText() {
        const item = createTemporaryObject(ownSwitch, tc)
        item.text = "Name"
        item.own.text = "<b>Own</b>"
        compare(item.own.textFormat, Text.AutoText)
    }

    // Back from markup the label shows the new text; an exchanged one gets no markup back.
    function test_labelExchanged() {
        const item = createTemporaryObject(button, tc, { text: tc.markup })
        waitForRendering(item)
        item.text = "plain"
        compare(item.contentItem.text, "plain")
        item.text = tc.markup
        const old = item.contentItem
        item.contentItem = other.createObject(item)
        verify(old.text.indexOf("<img") < 0)
        wait(50)
        compare(item.contentItem.text, "Other")
    }

    // A label of the app's own, and a text without markup, stay as they are.
    function test_ownLabel() {
        const own = createTemporaryObject(ownLabel, tc)
        compare(own.contentItem.text, "<b>Own</b>")
        compare(createTemporaryObject(button, tc, { text: "&Save & go" }).contentItem.text, "&Save & go")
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

    function test_updateDate_data() {
        return [
            { tag: "date", date: "2026-12-23", shown: "2026-12-23" },
            { tag: "markup", date: "<img src='x'>", shown: "" }, { tag: "none", date: undefined, shown: "" }
        ]
    }

    function test_updateDate(data) {
        const entry = { version: "2.0.0", date: data.date, url: "https://example.org/" }
        const asked = createTemporaryObject(update, tc)
        asked.receive(JSON.stringify({ format: 1, projects: { kante: entry } }))
        compare(asked.latestDate, data.shown)

        const stored = JSON.stringify({ at: Date.now(), from: "1.0.0", latest: entry })
        const kept = createTemporaryObject(update, tc, { enabled: true, memory: stored })
        kept.check(false)
        compare(kept.latestDate, data.shown)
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

import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import Kante

/**
 * An app's own palette (KanteOwnTheme): brightness, accent and tone. Every combination and any
 * accent colour (a record cover's) stays readable; without one nothing changes.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KanteOwnTheme"
    width: 400
    height: 300
    when: windowShown

    readonly property real textRatio: 4.5
    readonly property real markRatio: 3
    // What rounding to 8 bit may move a ratio that is only carried over from Kante.
    readonly property real slack: 0.1
    readonly property var brightnesses: [KanteStyle.Brightness.Dark, KanteStyle.Brightness.Light]

    Item {
        id: scoped
        KanteScope { target: scoped }
    }

    function init() {
        KanteStyle.kind = KanteStyle.Kind.Kante
        KanteStyle.preferDark = true
    }
    function cleanup() {
        KanteStyle.ownPalette = null
        KanteStyle.preferDark = false
        KanteStyle.kind = KanteStyle.Kind.System
    }

    // As a screen shows it.
    function shown(c) {
        const v = Qt.color(c)
        const q = x => Math.round(x * 255) / 255
        return Qt.rgba(q(v.r), q(v.g), q(v.b), q(v.a))
    }
    function over(top, ground) {
        return shown(Qt.tint(shown(ground), shown(top)))
    }
    function ratio(a, b) {
        return KanteStyle.contrastOf(shown(a), shown(b))
    }
    function surfaces(p) {
        const dialog = over(p.dialog, p.ground)
        return {
            ground: shown(p.ground), card: over(p.card, p.ground), sunken: over(p.sunken, p.ground),
            dialog: dialog, dialogCard: over(p.card, dialog), glass: over(p.glass, p.ground),
            selection: shown(p.selection)
        }
    }
    function baseOf(brightness) {
        return brightness === KanteStyle.Brightness.Light ? KantePalette.light : KantePalette.dark
    }

    // Returns what fails, so one run shows every miss.
    function misses(brightness, accent, tone) {
        const p = KanteStyle.makePalette(brightness, accent, tone)
        const base = baseOf(brightness)
        const found = []
        const need = (what, a, b, min) => {
            const r = ratio(a, b)
            if (r < min) {
                found.push(brightness + " " + accent + " " + tone + " " + what + " " + r.toFixed(2) + " < " + min)
            }
            return r
        }
        const own = surfaces(p), kante = surfaces(base)
        for (const name in own) {
            for (const role of ["text", "strongText", "mutedText", "accentText", "focus"]) {
                const r = need(role + " on " + name, p[role], own[name], textRatio)
                smallest.text = Math.min(smallest.text, r)
            }
            const carried = ["positive", "negative", "warning", "info", "tag"]
                .concat(KantePalette.revisions.map(n => "revision" + n[0].toUpperCase() + n.slice(1)))
            for (const role of carried) {
                const max = role.startsWith("revision") ? markRatio : textRatio
                need(role + " on " + name, p[role], own[name], Math.min(max, ratio(base[role], kante[name])) - slack)
            }
        }
        for (const fill of ["accent", "accentHover", "accentPressed"]) {
            smallest.ink = Math.min(smallest.ink, need("ink on " + fill, p.accentForeground, p[fill], textRatio))
        }
        const light = brightness === KanteStyle.Brightness.Light
        for (const name of fillGrounds) {
            if (!light) {
                smallest.mark = Math.min(smallest.mark, need("accent on " + name, p.accent, own[name], markRatio))
                continue
            }
            // On a light ground each fill stands out as far as Kante's own yellow does in that state.
            for (const fill of ["accent", "accentHover", "accentPressed"]) {
                const r = need(fill + " on " + name, p[fill], own[name], kanteStands(fill) - slack / 5)
                smallest.lightMark = Math.min(smallest.lightMark, r)
            }
        }
        // A state is seen: half of what Kante's hover differs from its fill, or more.
        const seen = 1 + (ratio(KantePalette.light.accentHover, KantePalette.light.accent) - 1) / 2
        for (const fill of ["accentHover", "accentPressed"]) {
            need(fill + " against accent", p[fill], p.accent, seen)
        }
        need("pressed against hover", p.accentPressed, p.accentHover, seen)
        if (!light) {
            for (const name of fillGrounds) {
                need("accentHover on " + name, p.accentHover, own[name], markRatio)
                need("accentPressed on " + name, p.accentPressed, own[name], markRatio)
            }
        }
        return found
    }
    readonly property var fillGrounds: ["ground", "card", "sunken", "dialog"]
    // The least Kante's own light fill stands out from one of its grounds.
    function kanteStands(fill) {
        const grounds = surfaces(KantePalette.light)
        return Math.min(...fillGrounds.map(name => ratio(KantePalette.light[fill], grounds[name])))
    }
    property var smallest: ({ text: 21, ink: 21, mark: 21, lightMark: 21 })

    function check(accents, tones) {
        let found = []
        for (const brightness of brightnesses) {
            for (const accent of accents) {
                for (const tone of tones) {
                    found = found.concat(misses(brightness, accent, tone))
                }
            }
        }
        compare(found.slice(0, 20).join("\n"), "")
        compare(found.length, 0)
    }

    function test_namedChoices() {
        verify(KanteStyle.accentNames.length >= 7)
        verify(KanteStyle.toneNames.length >= 4)
        check(KanteStyle.accentNames, KanteStyle.toneNames)
    }

    function test_anyColour() {
        const colours = ["#000000", "#ffffff", "#808080", "#ff0000", "#00ff00", "#0000ff", "#ffff00",
            "#00ffff", "#ff00ff", "#000080", "#1d2021", "#f0e9d6", "#282828", "#fbf8ee", "#777777", "#767676"]
        // A fixed sequence, so a miss can be run again.
        let seed = 203
        const next = () => { seed = (seed * 48271) % 2147483647; return seed % 256 }
        for (let i = 0; i < 120; i++) {
            colours.push("#" + [next(), next(), next()].map(v => v.toString(16).padStart(2, "0")).join(""))
        }
        check(colours, KanteStyle.toneNames)
        console.log("smallest text", smallest.text.toFixed(2), "ink", smallest.ink.toFixed(2),
                    "mark", smallest.mark.toFixed(2), "light mark", smallest.lightMark.toFixed(2),
                    "Kante", kanteStands("accent").toFixed(2), kanteStands("accentHover").toFixed(2),
                    kanteStands("accentPressed").toFixed(2))
    }

    function test_lightYellowStaysKantes() {
        for (const tone of KanteStyle.toneNames) {
            compare(String(KanteStyle.makePalette(KanteStyle.Brightness.Light, "yellow", tone).accent),
                    String(KantePalette.light.accent), tone)
        }
    }

    // The stage (a picture area) is dark in every theme: what stands on it reads there.
    function test_onTheStage() {
        const accents = KanteStyle.accentNames.concat(["", "#000080", "#5a1010", "#000000", "#ffffff", "#ffff00", "#0000ff"])
        const found = []
        for (const brightness of brightnesses) {
            for (const accent of accents) {
                KanteStyle.ownPalette = KanteStyle.makePalette(brightness, accent, "warm")
                missesOnStage(brightness + " " + accent, found)
            }
        }
        KanteStyle.ownPalette = null
        KanteStyle.preferDark = false
        KanteStyle.preferLight = true
        missesOnStage("Leinen", found)
        KanteStyle.preferLight = false
        compare(found.slice(0, 20).join("\n"), "")
    }
    function missesOnStage(what, found) {
        const stage = KanteStyle.stageColor
        const need = (role, a, b, min) => {
            const r = ratio(a, b)
            if (r < min) {
                found.push(what + " " + role + " " + r.toFixed(2) + " < " + min)
            }
        }
        need("accent on stage", KanteStyle.stageAccentColor, stage, textRatio)
        need("focus on stage", KanteStyle.stageFocusColor, stage, textRatio)
        for (const fill of ["stagePrimaryColor", "stagePrimaryHoverColor", "stagePrimaryPressedColor"]) {
            need(fill + " on stage", KanteStyle[fill], stage, markRatio)
            need("ink on " + fill, KanteStyle.stagePrimaryTextColor, KanteStyle[fill], textRatio)
        }
    }

    // Dark themes and the other styles keep the colours the stage had.
    function test_theStageWithoutOwnPalette() {
        for (const role of [["stageAccentColor", "accentColor"], ["stageFocusColor", "focusColor"],
                            ["stagePrimaryColor", "primaryColor"], ["stagePrimaryHoverColor", "primaryHoverColor"],
                            ["stagePrimaryPressedColor", "primaryPressedColor"],
                            ["stagePrimaryTextColor", "primaryTextColor"]]) {
            for (const kind of [KanteStyle.Kind.Kante, KanteStyle.Kind.KanteLight, KanteStyle.Kind.System]) {
                KanteStyle.kind = kind
                compare(String(KanteStyle[role[0]]), String(KanteStyle[role[1]]), role[0] + " " + kind)
            }
        }
    }

    Component { id: guide; KanteFrameGuide { width: 300; height: 200; label: "16:9"; ratio: 16 / 9 } }
    Component { id: shutter; KanteShutterButton { text: "Go" } }
    Component { id: overlay; KanteOverlayButton { text: "Go" } }
    Component { id: wheel; KanteWheelGround { width: 100; height: 100; focused: true } }

    function test_componentsOnTheStage() {
        KanteStyle.ownPalette = KanteStyle.makePalette(KanteStyle.Brightness.Light, "#000080", "cool")
        const lines = createTemporaryObject(guide, tc)
        compare(String(findChild(lines, "kanteFrameGuideLabel").color), String(KanteStyle.stageAccentColor))
        compare(String(findChild(lines, "kanteFrameGuideBorder").border.color), String(KanteStyle.stageAccentColor))
        for (const maker of [shutter, overlay]) {
            const button = createTemporaryObject(maker, tc)
            button.forceActiveFocus(Qt.TabFocusReason)
            tryCompare(button, "visualFocus", true)
            const ring = button.background.strokeColor !== undefined ? button.background.strokeColor
                                                                     : button.background.border.color
            compare(String(ring), String(KanteStyle.stageFocusColor))
        }
        const checked = createTemporaryObject(overlay, tc, { checkable: true, checked: true })
        compare(String(checked.background.fillColor), String(KanteStyle.stagePrimaryColor))
        compare(String(checked.ink), String(KanteStyle.stagePrimaryTextColor))
        compare(String(createTemporaryObject(wheel, tc).strokeColor), String(KanteStyle.stageFocusColor))
    }

    Component {
        id: fretboard
        KanteFretboard { width: 600; height: 200; markers: [{ string: 0, fret: 3, role: "current", label: "Gx" }] }
    }

    function findText(item, text) {
        if (item.text === text && item.font !== undefined) {
            return item
        }
        for (const child of item.children) {
            const found = findText(child, text)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_inkOnTheAccentMark() {
        const found = []
        for (const brightness of brightnesses) {
            for (const accent of KanteStyle.accentNames.concat(["#777777", "#ff0000", "#0000ff", "#5a1010"])) {
                KanteStyle.ownPalette = KanteStyle.makePalette(brightness, accent, "warm")
                const r = ratio(KanteStyle.inkOn(KanteStyle.accentColor), KanteStyle.accentColor)
                if (r < textRatio) {
                    found.push(brightness + " " + accent + " " + r.toFixed(2))
                }
            }
        }
        compare(found.join("\n"), "")
        const board = createTemporaryObject(fretboard, tc)
        compare(String(findText(board, "Gx").color), String(KanteStyle.accentForegroundColor))
    }

    function test_undefinedPaletteIsNone() {
        failOnWarning(/TypeError/)
        KanteStyle.ownPalette = undefined
        compare(KanteStyle.palette, KantePalette.dark)
        compare(String(KanteStyle.accentColor), String(KantePalette.dark.accent))
    }

    function test_colourValueAsAccent() {
        compare(String(KanteStyle.makePalette(KanteStyle.Brightness.Dark, Qt.color("#ff0000"), "cool").accent),
                String(KanteStyle.makePalette(KanteStyle.Brightness.Dark, "#ff0000", "cool").accent))
    }

    function test_unknownChoiceKeepsKante() {
        for (const brightness of brightnesses) {
            const base = baseOf(brightness)
            for (const choice of [["", ""], ["mauve", "loud"], [undefined, undefined], ["#zzz", ""],
                                  [Qt.rgba(1, 0, 0, 0), ""]]) {
                const p = KanteStyle.makePalette(brightness, choice[0], choice[1])
                for (const role in p) {
                    if (role !== "light" && role !== "onStage") {
                        compare(String(p[role]), String(base[role]), role)
                    }
                }
            }
        }
    }

    function test_withoutOwnPaletteNothingChanges() {
        for (const dark of [true, false]) {
            KanteStyle.preferDark = dark
            KanteStyle.preferLight = !dark
            const base = dark ? KantePalette.dark : KantePalette.light
            compare(KanteStyle.palette, base)
            compare(KanteStyle.light, !dark)
            compare(KanteStyle.accentColor, base.accent)
            compare(KanteStyle.focusColor, base.focus)
            compare(KanteStyle.backgroundColor, base.ground)
            compare(KanteStyle.dataColor(0), base.focus)
            compare(KanteStyle.dataColor(1), base.accentText)
        }
        KanteStyle.preferLight = false
    }

    function test_appliesToKanteOnly() {
        const p = KanteStyle.makePalette(KanteStyle.Brightness.Light, "violet", "cool")
        const data = KanteStyle.dataColor(0)
        KanteStyle.ownPalette = p
        // The palette's brightness holds, also against preferDark.
        compare(KanteStyle.light, true)
        compare(KanteStyle.accentColor, p.accent)
        compare(KanteStyle.backgroundColor, p.ground)
        compare(KanteStyle.stageColor, KantePalette.light.stage)
        verify(!Qt.colorEqual(KanteStyle.dataColor(0), data))
        compare(KanteStyle.dataColor(0), KantePalette.light.focus)

        for (const kind of [KanteStyle.Kind.System, KanteStyle.Kind.KanteLight]) {
            KanteStyle.kind = kind
            compare(KanteStyle.light, false)
            compare(KanteStyle.accentColor, Kirigami.Theme.highlightColor)
        }
    }

    function test_scopeFollowsAFadingAccent() {
        for (const accent of ["#ff0000", "#0000ff"]) {
            KanteStyle.ownPalette = KanteStyle.makePalette(KanteStyle.Brightness.Dark, accent, "green")
            compare(scoped.Kirigami.Theme.highlightColor, KanteStyle.accentColor)
            compare(scoped.Kirigami.Theme.focusColor, KanteStyle.focusColor)
        }
        KanteStyle.ownPalette = null
        compare(scoped.Kirigami.Theme.focusColor, KantePalette.dark.focus)
    }
}

import QtQuick
import QtTest
import Kante

/**
 * KantePageTitle: the title of a page header in uppercase Rajdhani, nothing in the System
 * style. A stand-in with a page's two properties, so no Kirigami is needed.
 * Run: tools/check-qml.sh.
 */
TestCase {
    id: tc
    name: "KantePageTitle"
    width: 400
    height: 200
    when: windowShown

    // KanteStyle is one for all test files: give the next one back the style it had.
    property int kindBefore: KanteStyle.Kind.System
    function init() {
        kindBefore = KanteStyle.kind
        KanteStyle.kind = KanteStyle.Kind.Kante
    }
    function cleanup() {
        KanteStyle.kind = kindBefore
    }

    Component {
        id: pageComponent
        QtObject {
            property string title: "Straße"
            property Component titleDelegate: null
        }
    }

    Component {
        id: ownDelegate
        Item {}
    }

    Component {
        id: skinComponent
        KantePageTitle {}
    }

    function makePage(props) {
        const page = createTemporaryObject(pageComponent, tc, props || {})
        const skin = createTemporaryObject(skinComponent, tc, { page: page })
        verify(skin)
        return page
    }

    function makeTitle(page) {
        verify(page.titleDelegate, "a title delegate")
        return createTemporaryObject(page.titleDelegate, tc)
    }

    function test_uppercase_rajdhani() {
        const title = makeTitle(makePage())
        const font = KanteStyle.titleFont(KanteStyle.defaultFont.pointSize * 1.35)
        compare(title.font.family, font.family)
        compare(title.font.capitalization, Font.AllUppercase)
        compare(title.font.pointSize, font.pointSize)
        compare(title.color, KanteStyle.strongTextColor)
        // ß would stay lowercase among the capitals; screen readers keep the word as written.
        compare(title.text, "StraSSe")
        compare(title.Accessible.name, "Straße")
    }

    function test_follows_the_page_title() {
        const page = makePage()
        const title = makeTitle(page)
        page.title = "Konto"
        compare(title.text, "Konto")
        compare(title.Accessible.name, "Konto")
    }

    function test_kante_light_too() {
        KanteStyle.kind = KanteStyle.Kind.KanteLight
        const title = makeTitle(makePage())
        compare(title.font.capitalization, Font.AllUppercase)
    }

    function test_nothing_in_system() {
        KanteStyle.kind = KanteStyle.Kind.System
        compare(makePage().titleDelegate, null)
        compare(makePage({ titleDelegate: ownDelegate }).titleDelegate, ownDelegate)
    }

    function test_system_gives_the_delegate_back() {
        const page = makePage({ titleDelegate: ownDelegate })
        verify(page.titleDelegate !== ownDelegate)
        KanteStyle.kind = KanteStyle.Kind.System
        compare(page.titleDelegate, ownDelegate)
    }

    // It sits inside the page and takes no place there.
    function test_takes_no_place() {
        const skin = createTemporaryObject(skinComponent, tc, { page: createTemporaryObject(pageComponent, tc) })
        verify(!skin.visible)
    }
}

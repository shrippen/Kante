import QtQuick
import QtTest
import Kante

/** KantePixelSprite: a small drawing of dots from rows of letters. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KantePixelSprite"
    width: 200
    height: 200
    visible: true
    when: windowShown

    readonly property string ground: "#ffffff"
    readonly property string red: "#ff0000"
    readonly property string blue: "#0000ff"
    readonly property int dot: 6

    Component {
        id: box
        Rectangle {
            property alias sprite: sprite
            width: 100
            height: 100
            color: "#ffffff"
            KantePixelSprite {
                id: sprite
                dot: 6
                rows: ["aa.b", ".b", "a..a"]
                colors: ({ a: "#ff0000", b: "#0000ff" })
            }
        }
    }

    function make() {
        const page = createTemporaryObject(box, tc)
        verify(page !== null)
        waitForRendering(page)
        return page
    }

    // The colours at the middle of every dot, one list per row.
    function drawn(page, columns, rows) {
        const image = grabImage(page)
        const all = []
        for (let y = 0; y < rows; y++) {
            const line = []
            for (let x = 0; x < columns; x++) {
                line.push(String(image.pixel((x + 0.5) * dot, (y + 0.5) * dot)))
            }
            all.push(line)
        }
        return all
    }

    function rectangles(sprite) {
        let count = 0
        for (let i = 0; i < sprite.children.length; i++) {
            if (sprite.children[i] instanceof Rectangle) {
                count++
            }
        }
        return count
    }

    function test_lettersDrawDotsAndTheRestStaysEmpty() {
        const o = ground, r = red, b = blue
        compare(drawn(make(), 4, 3), [[r, r, o, b], [o, b, o, o], [r, o, o, r]])
    }

    function test_theEdgesAreCrisp() {
        const image = grabImage(make())
        compare(String(image.pixel(0, 0)), red)
        compare(String(image.pixel(2 * dot - 1, dot - 1)), red)
        compare(String(image.pixel(2 * dot, 0)), ground)
        compare(String(image.pixel(0, dot)), ground)
    }

    function test_theSizeComesFromTheWidestRow() {
        const sprite = make().sprite
        compare(sprite.implicitWidth, 4 * dot)
        compare(sprite.implicitHeight, 3 * dot)
        sprite.rows = ["a", "aaaaaa"]
        compare(sprite.implicitWidth, 6 * dot)
        compare(sprite.implicitHeight, 2 * dot)
        sprite.dot = 3
        compare(sprite.implicitWidth, 18)
        compare(sprite.implicitHeight, 6)
        sprite.rows = []
        compare(sprite.implicitWidth, 0)
        compare(sprite.implicitHeight, 0)
    }

    function test_aRunOfOneLetterIsOneRectangle() {
        const sprite = make().sprite
        compare(rectangles(sprite), 5)
        sprite.rows = ["aaaabbbb", "........", "aa..aa"]
        compare(rectangles(sprite), 4)
    }

    function test_anUnknownLetterDrawsNothingAndWarnsNot() {
        failOnWarning(/.*/)
        const page = make()
        page.sprite.rows = ["azb"]
        waitForRendering(page)
        compare(drawn(page, 3, 1), [[red, ground, blue]])
        page.sprite.colors = ({})
        waitForRendering(page)
        compare(drawn(page, 3, 1), [[ground, ground, ground]])
    }

    function test_newRowsAndColorsAreDrawn() {
        const page = make()
        page.sprite.rows = [".a"]
        waitForRendering(page)
        compare(drawn(page, 2, 2), [[ground, red], [ground, ground]])
        page.sprite.colors = ({ a: blue })
        waitForRendering(page)
        compare(drawn(page, 2, 1), [[ground, blue]])
    }

    function test_withoutReadingItIsDecoration() {
        const sprite = make().sprite
        verify(sprite.Accessible.ignored)
        sprite.reading = "Laterne, brennt"
        verify(!sprite.Accessible.ignored)
        compare(sprite.Accessible.role, Accessible.Graphic)
        compare(sprite.Accessible.name, "Laterne, brennt")
    }
}

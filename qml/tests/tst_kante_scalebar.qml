import QtQuick
import QtTest
import Kante

/** KanteScaleBar: the round length picked for a scale, the label, hidden without a scale. Run: tools/check-qml.sh (offscreen). */
TestCase {
    id: tc
    name: "KanteScaleBar"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Component {
        id: barComponent
        KanteScaleBar {
            targetWidth: 100
            locale: Qt.locale("de_DE")
        }
    }

    function test_picksLongestThatFits() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 87 })
        compare(b.length, 1)
        compare(b.barWidth, 87)
        compare(b.label, "1 m")

        b.pixelsPerUnit = 250
        compare(b.length, 0.2)
        compare(b.label, "0,2 m")

        b.pixelsPerUnit = 10
        compare(b.length, 10)
        compare(b.label, "10 m")
    }

    function test_onTheBoundary() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 100 })
        compare(b.length, 1)
        b.pixelsPerUnit = 200
        compare(b.length, 0.5)
        compare(b.label, "0,5 m")
    }

    function test_tooCloseStillShowsSmallest() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 5000 })
        compare(b.length, 0.1)
        verify(b.barWidth > b.targetWidth)
        b.pixelsPerUnit = 0.1
        compare(b.length, 50)
    }

    function test_hiddenWithoutScale() {
        const b = createTemporaryObject(barComponent, tc)
        compare(b.length, 0)
        verify(!b.visible)
        compare(b.label, "")
    }

    function test_formatterAndUnit() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 87, unit: "ft", formatter: (l, u) => l + "|" + u })
        compare(b.label, "1|ft")
    }

    function test_englishLocale() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 250, locale: Qt.locale("en_US") })
        compare(b.label, "0.2 m")
    }

    // Digits and separator of the locale; no "٫٠٠" tail, no rounding of 0.125 to 0.13.
    function test_arabicLocaleHasNoTrailingZeros() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 87, locale: Qt.locale("ar_EG") })
        compare(b.label, Number(1).toLocaleString(b.locale, "f", 0) + " m")
        verify(b.label.indexOf(b.locale.decimalPoint) < 0, b.label)
    }

    function test_fineLengthsKeepTheirDecimals() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 800, lengths: [0.125, 0.25], locale: Qt.locale("en_US") })
        compare(b.length, 0.125)
        compare(b.label, "0.125 m")
        b.pixelsPerUnit = 400
        compare(b.length, 0.25)
        compare(b.label, "0.25 m")
    }

    function test_accessibleNameIsTheLabel() {
        const b = createTemporaryObject(barComponent, tc, { pixelsPerUnit: 250 })
        compare(b.Accessible.role, Accessible.StaticText)
        compare(b.Accessible.name, "0,2 m")
    }
}

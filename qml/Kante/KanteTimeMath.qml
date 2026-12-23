pragma Singleton
import QtQuick
import "."

/**
 * The arithmetic of time texts, without a look. The bar chart, the week timeline, the
 * transport bar and the track timeline use it.
 *
 *   hoursMinutes(7.5)   -> "7:30"      hours, rounded to the minute
 *   minutesSeconds(65)  -> "1:05"      cut off
 *   paddedTenths(59.99) -> "00:59,9"   cut off
 *   dottedTenths(59.99) -> "0:59.9"    cut off
 *   rulerTime(45)       -> "45", rulerTime(65) -> "1:05"
 */
QtObject {
    id: math

    readonly property int secondsPerMinute: 60
    readonly property int minutesPerHour: 60

    /** Hours as h:mm: 7.5 -> "7:30". */
    function hoursMinutes(hours) {
        const total = Math.round(hours * minutesPerHour)
        return Math.floor(total / minutesPerHour) + ":" + _two(total % minutesPerHour)
    }
    /** Seconds as m:ss, whole ones; negative counts as 0. */
    function minutesSeconds(seconds) {
        const whole = Math.floor(Math.max(0, seconds))
        return Math.floor(whole / secondsPerMinute) + ":" + _two(whole % secondsPerMinute)
    }
    /**
     * Seconds as mm:ss,d. All parts come from one count of whole tenths:
     * 59.99 s is 00:59,9, never 01:00,0 early.
     */
    function paddedTenths(seconds) {
        const tenths = KanteStyle.wholeTenths(seconds)
        const whole = Math.floor(tenths / KanteStyle.tenthsPerSecond)
        return _two(Math.floor(whole / secondsPerMinute)) + ":" + _two(whole % secondsPerMinute)
            + "," + tenths % KanteStyle.tenthsPerSecond
    }
    /** Seconds as m:ss.d, cut off like a timecode (59.96 -> 0:59.9). */
    function dottedTenths(seconds) {
        const tenths = KanteStyle.wholeTenths(seconds)
        const perMinute = secondsPerMinute * KanteStyle.tenthsPerSecond
        const rest = (tenths % perMinute) / KanteStyle.tenthsPerSecond
        return Math.floor(tenths / perMinute) + ":" + (rest < 10 ? "0" : "") + rest.toFixed(1)
    }
    /** A mark of a time ruler: bare seconds below a minute, else m:ss. */
    function rulerTime(seconds) {
        const m = Math.floor(seconds / secondsPerMinute)
        const rest = seconds % secondsPerMinute
        return m > 0 ? m + ":" + (rest < 10 ? "0" : "") + rest : String(rest)
    }
    function _two(n) {
        return String(n).padStart(2, "0")
    }
}

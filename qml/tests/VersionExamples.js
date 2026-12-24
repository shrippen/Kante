// What an update check takes from versions.json, one list for both readers of that file:
// KanteUpdateCheck (qml/tests/tst_kante_update.qml) and the Kimai kit (kimai/kit/tests/kit.test.js).

// Digits and dots, an optional v, the usual suffixes; it may be shown as it is.
var goodVersions = ["9", "9.0.0", "v9.0", "9.0.0-rc.1", "9.0.0+build-5"]
var badVersions = ["", null, "9 any text", "9.0 <img src=x>", "9.", "x9.0", "9.0\n", "9.0.0-"]

// A day as 2026-12-23. The version counts without one too.
var goodDates = ["2026-12-23"]
var badDates = ["", null, "23.12.2026", "2026-12-23 <img src=x>", "soon"]

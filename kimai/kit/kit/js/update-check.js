/*
 * kimai-plugin-ui kit – Update-Hinweis (seit 0.8, kit.update_hint)
 *
 *   [data-kpu-update="<projekt>"][data-kpu-version="<installiert>"][data-kpu-update-url] (kit.update_hint, seit 0.8)
 *        – fragt höchstens einmal am Tag versions.json (Standard https://shrippen.github.io/versions.json) ohne
 *          Parameter, Cookies und Referrer; ist dort eine höhere Version, wird der Hinweis
 *          sichtbar (Link, Version, "Ausblenden" bis zur nächsten Version). Fehler bleiben still.
 *
 * Ergänzt window.KimaiPluginUi um compareVersions() und checkUpdates().
 */
// Block statt Funktion: alles darin bleibt privat; eine schon geladene Fassung (anderes Plugin) bleibt
if (!window.KimaiPluginUi.checkUpdates) {
    const UPDATE_URL = 'https://shrippen.github.io/versions.json';
    const UPDATE_STORAGE = 'kpu.update.';
    const UPDATE_INTERVAL = 24 * 60 * 60 * 1000;

    // Dieselbe Regel wie KanteUpdateCheck: nur eine Version (1.2.0, v2.0.0-rc.1) und ein Tag (2026-12-23), kein anderer Text.
    const VERSION_FORM = /^v?\d+(\.\d+)*([-+][\w.+-]+)?$/;
    const DATE_FORM = /^\d{4}-\d{2}-\d{2}$/;

    /** Eintrag aus versions.json oder dem Speicher als {version, date, url}; null ohne Version oder https-Link */
    const readEntry = function (entry) {
        if (!entry || !VERSION_FORM.test(entry.version || '') || !/^https:\/\//.test(entry.url || '')) {
            return null;
        }
        return {
            version: String(entry.version),
            date: DATE_FORM.test(entry.date || '') ? String(entry.date) : '',
            url: String(entry.url)
        };
    };

    /** Versionen vergleichen: Teile an "." als Zahlen, fehlende = 0, alles ab "-" oder "+" ignoriert. -1, 0, 1 */
    const compareVersions = function (a, b) {
        function parts(v) {
            return String(v).replace(/^v/, '').split(/[-+]/)[0].split('.').map(function (p) { return parseInt(p, 10) || 0; });
        }
        var x = parts(a);
        var y = parts(b);
        for (var i = 0; i < Math.max(x.length, y.length); i++) {
            var d = (x[i] || 0) - (y[i] || 0);
            if (d !== 0) { return d < 0 ? -1 : 1; }
        }
        return 0;
    };

    const storageGet = function (key) {
        try {
            var raw = window.localStorage.getItem(key);
            return raw ? JSON.parse(raw) : null;
        } catch (e) {
            return null;
        }
    };

    const storageSet = function (key, value) {
        try {
            window.localStorage.setItem(key, JSON.stringify(value));
        } catch (e) {
            // privates Fenster, Speicher gesperrt: dann eben ohne Zwischenspeicher
        }
    };

    /** neueste Version {version, date, url} oder null; höchstens eine Anfrage pro Projekt und Tag, vorab gemerkt: auch gescheitert oder abgebrochen zählt sie */
    const latestVersion = function (project, current, url) {
        var key = UPDATE_STORAGE + project;
        var cached = storageGet(key) || {};
        cached.latest = readEntry(cached.latest); // ein älteres Kit hat es ungeprüft gemerkt
        if (cached.from === current && Date.now() - cached.at < UPDATE_INTERVAL) {
            return Promise.resolve(cached.latest);
        }
        if (typeof window.fetch !== 'function') {
            return Promise.resolve(null);
        }
        storageSet(key, { at: Date.now(), from: current, latest: cached.latest });
        return window.fetch(url, { credentials: 'omit', referrerPolicy: 'no-referrer' }).then(function (response) {
            return response.ok ? response.json() : Promise.reject(response);
        }).then(function (data) {
            var entry = data && data.format === 1 && data.projects ? data.projects[project] : null;
            var latest = readEntry(entry);
            storageSet(key, { at: Date.now(), from: current, latest: latest });
            return latest;
        }).catch(function () {
            return cached.latest; // offline, gesperrt, kaputte Datei: was schon bekannt war, kein Fehler
        });
    };

    const checkUpdate = function (box) {
        box.setAttribute('data-kpu-update-done', '');
        var project = box.getAttribute('data-kpu-update');
        var current = box.getAttribute('data-kpu-version');
        if (!project || !current) { return Promise.resolve(); }
        return latestVersion(project, current, box.getAttribute('data-kpu-update-url') || UPDATE_URL).then(function (latest) {
            if (!latest || compareVersions(latest.version, current) <= 0) { return; }
            if (storageGet(UPDATE_STORAGE + project + '.dismissed') === latest.version) { return; }
            var link = box.querySelector('[data-kpu-update-link]');
            var label = box.querySelector('[data-kpu-update-latest]');
            var dismiss = box.querySelector('[data-kpu-update-dismiss]');
            if (link) { link.href = latest.url; }
            if (label) { label.textContent = latest.version + (latest.date ? ' · ' + latest.date : ''); }
            if (dismiss) {
                dismiss.addEventListener('click', function () {
                    storageSet(UPDATE_STORAGE + project + '.dismissed', latest.version);
                    box.hidden = true;
                });
            }
            box.hidden = false;
        });
    };

    const checkUpdates = function () {
        Array.prototype.slice.call(document.querySelectorAll('[data-kpu-update]:not([data-kpu-update-done])')).forEach(checkUpdate);
    };

    window.KimaiPluginUi.compareVersions = compareVersions;
    window.KimaiPluginUi.checkUpdates = checkUpdates;

    // kit.js hat schon gestartet; sonst prüft sein Start (DOMContentLoaded, kimai.initialized). Ein kit.js vor 0.8,
    // das ein anderes Plugin zuerst geladen hat, startet die Prüfung nicht: lädt die Seite noch, bleibt der Hinweis aus.
    if (document.readyState !== 'loading') {
        checkUpdates();
    }
}

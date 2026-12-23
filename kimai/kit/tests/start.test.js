// Selbsttest für den Start des Skripts, wie es die Plugins bekommen (aus assets.html.twig, läuft in bin/lint.sh):
// der Update-Hinweis wird beim Start geprüft, ob das Dokument noch lädt oder schon fertig ist.
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');

const assets = fs.readFileSync(path.join(__dirname, '../kit/templates/_kit/assets.html.twig'), 'utf8');
const source = assets.match(/<script data-kpu-version="[^"]*">\n\{% verbatim %\}\n([\s\S]*?)\{% endverbatim %\}/)[1];

for (const readyState of ['complete', 'loading']) {
    const handlers = {};
    let checked = 0;
    const box = {
        setAttribute() { checked++; },
        getAttribute: () => null,
    };
    const document = {
        readyState,
        addEventListener(name, fn) { handlers[name] = fn; },
        getElementById: () => null,
        querySelectorAll: (sel) => (sel.indexOf('data-kpu-update') !== -1 && checked === 0 ? [box] : []),
    };
    const window = { sessionStorage: { getItem: () => null, removeItem() {}, setItem() {} } };
    const context = { window, document, JSON, String, Object, Array, Error, Promise };

    vm.runInNewContext(source, context);
    if (readyState === 'loading') {
        assert.strictEqual(checked, 0, 'Prüfung vor dem Start');
        handlers.DOMContentLoaded();
    }
    assert.strictEqual(checked, 1, readyState + ': keine Prüfung beim Start');
    assert.strictEqual(typeof window.KimaiPluginUi.compareVersions, 'function');
    assert.strictEqual(typeof window.KimaiPluginUi.checkUpdates, 'function');
}
console.log('ok   Kit-Skript Start (Update-Hinweis bei fertigem und ladendem Dokument)');

// Selbsttest für die Hinweise in kit/js/kit.js ohne Browser (läuft in bin/lint.sh): mit oder ohne "Rückgängig" nach
// Sofort-Aktion, Sammelaktion und Neuladen.
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');

const source = fs.readFileSync(path.join(__dirname, '../kit/js/kit.js'), 'utf8');

class CustomEvent { constructor(type, init) { this.type = type; Object.assign(this, init); } }
class FormData { append() {} }

function element(attrs) {
    const el = {
        attrs: Object.assign({}, attrs), children: [], className: '', textContent: '',
        classList: { add() {}, remove() {}, contains: () => false },
        getAttribute: (n) => (n in el.attrs ? el.attrs[n] : null),
        hasAttribute: (n) => n in el.attrs,
        setAttribute(n, v) { el.attrs[n] = String(v); },
        removeAttribute(n) { delete el.attrs[n]; },
        appendChild(child) { el.children.push(child); child.parentNode = el; },
        removeChild(child) { el.children.splice(el.children.indexOf(child), 1); },
        addEventListener() {},
        closest: (sel) => (sel === '[data-kpu-post]' ? el : null),
        querySelector: () => null,
        querySelectorAll: () => [],
        // die kpu:*-done-Ereignisse abbrechen: die Seite bleibt, der Hinweis erscheint sofort
        dispatchEvent: () => false,
    };
    return el;
}

// Seite mit kit.js; data = JSON-Antwort des Servers, pending = vor dem Neuladen gemerkter Hinweis
function page(data, pending) {
    const handlers = {};
    const toasts = element();
    const form = element({ 'data-kpu-bulk': '' });
    form.id = 'bulk';
    const row = { value: '1', checked: true, disabled: false };
    const document = {
        readyState: 'complete',
        addEventListener(name, fn) { handlers[name] = fn; },
        createElement: () => element(),
        getElementById: (id) => (id === 'toast-container' ? toasts : null),
        querySelectorAll: (sel) => (sel.indexOf('input.kpu-select[') === 0 ? [row] : []),
    };
    const window = {
        sessionStorage: { getItem: () => (pending ? JSON.stringify(pending) : null), removeItem() {}, setItem() {} },
        location: { reload() { throw new Error('unerwartetes Neuladen'); } },
        setTimeout: () => 0, clearTimeout() {},
        fetch: () => Promise.resolve({
            ok: true, status: 200,
            headers: { has: () => false, get: () => 'application/json' },
            text: () => Promise.resolve(JSON.stringify(data)),
        }),
    };
    vm.runInNewContext(source, { window, document, CustomEvent, FormData, JSON, String, Object, Array, Error, Promise });

    return { handlers, toasts, form };
}

const paths = {
    'Sofort-Aktion': (data) => {
        const p = page(data);
        p.handlers.click({ target: element({ 'data-kpu-post': '/lock' }), preventDefault() {} });
        return p;
    },
    'Sammelaktion': (data) => {
        const p = page(data);
        const submitter = element({ 'data-kpu-ajax': '' });
        p.handlers.submit({ target: p.form, submitter, preventDefault() {} });
        return p;
    },
    'nach Neuladen': (data) => page({}, data),
};

const find = (el, cls) => (el.className.indexOf(cls) !== -1 ? el : el.children.map((c) => find(c, cls)).find(Boolean));
// je Hinweis: Text, Aufschrift des Knopfs "Rückgängig" oder null
const shown = (p) => p.toasts.children.map((toast) => {
    const undo = find(toast, 'kpu-toast-undo');
    return [find(toast, 'kpu-toast-message').textContent, undo ? undo.textContent : null];
});

const cases = [
    { data: { message: 'gesperrt', undo: { url: '/unlock', token: 't' } }, expected: [['gesperrt', 'Undo']] },
    { data: { message: 'gesperrt', undo: { url: '/unlock', label: 'Zurück' } }, expected: [['gesperrt', 'Zurück']] },
    { data: { message: 'gesperrt', undo: {} }, expected: [['gesperrt', null]] },
    { data: { message: 'gesperrt' }, expected: [['gesperrt', null]] },
    { data: { undo: { url: '/unlock' } }, expected: [] },
];

async function run() {
    for (const [name, act] of Object.entries(paths)) {
        for (const { data, expected } of cases) {
            const p = act(data);
            await new Promise((resolve) => setTimeout(resolve, 5));
            assert.deepStrictEqual(shown(p), expected, name + ': ' + JSON.stringify(data));
        }
    }
    console.log('ok   kit.js Tests (Hinweis mit oder ohne Rückgängig: Sofort-Aktion, Sammelaktion, nach Neuladen)');
}

run().catch((err) => { console.error(err); process.exitCode = 1; });

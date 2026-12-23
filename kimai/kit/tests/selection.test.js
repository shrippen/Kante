// Selbsttest für die Gruppen-Auswahl in kit/js/kit.js ohne Browser (läuft in bin/lint.sh).
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');

const source = fs.readFileSync(path.join(__dirname, '../kit/js/kit.js'), 'utf8');

class CustomEvent { constructor(type, init) { this.type = type; Object.assign(this, init); } }

function box(cls, attrs, value) {
    return {
        value: String(value || ''), checked: false, defaultChecked: false, indeterminate: false, disabled: false,
        classList: { contains: (c) => c === cls },
        getAttribute: (n) => (n in attrs ? attrs[n] : null),
    };
}
const row = (id, groups) => box('kpu-select', { 'data-kpu-form': 'bulk', 'data-kpu-groups': groups }, id);
const group = (attrs) => box('kpu-select-group', Object.assign({ 'data-kpu-form': 'bulk' }, attrs));

// Kunde c1 mit Projekt c1-p1; c10 darf nicht als c1 zählen; Zeile 4 ist gesperrt
const rows = [row(1, 'c1 c1-p1'), row(2, 'c1'), row(3, 'c10'), row(4, 'c1')];
rows[3].disabled = true;
const customer = group({ 'data-kpu-group': 'c1' });
const project = group({ 'data-kpu-group': 'c1-p1' });
const listed = group({ 'data-kpu-ids': '[2,3]' });
const empty = group({ 'data-kpu-group': 'c9' });
const groups = [customer, project, listed, empty];
const all = box('kpu-select-all', { 'data-kpu-form': 'bulk' });

const events = [];
const count = { textContent: '' };
const submit = { disabled: false };
const form = {
    id: 'bulk', hidden: false,
    getAttribute: () => null, hasAttribute: (n) => n === 'data-kpu-bulk',
    querySelector: (sel) => (sel === '.kpu-bulk-count' ? count : null),
    querySelectorAll: () => [submit],
    dispatchEvent(event) { events.push(event.detail); return true; },
};
const handlers = {};
const document = {
    readyState: 'complete',
    addEventListener(name, fn) { handlers[name] = fn; },
    getElementById: (id) => (id === 'bulk' ? form : null),
    querySelectorAll(sel) {
        if (sel.indexOf('form[data-kpu-bulk]') === 0) { return [form]; }
        if (sel.indexOf('input.kpu-select[') === 0) { return rows; }
        if (sel.indexOf('input.kpu-select-group[') === 0) { return groups; }
        if (sel.indexOf('input.kpu-select-all') === 0) { return [all]; }
        return [];
    },
};
const window = { sessionStorage: { getItem: () => null, removeItem() {}, setItem() {} } };
vm.runInNewContext(source, { window, document, CustomEvent, JSON, String, Object, Array, Error, Promise });

const checked = () => rows.map((r) => Number(r.checked));
const state = (b) => (b.indeterminate ? 'some' : b.checked ? 'all' : 'none');
function change(target, value) {
    target.checked = value;
    handlers.change({ target });
}

assert.strictEqual(empty.disabled, true, 'Gruppe ohne Zeilen bleibt bedienbar');
assert.strictEqual(customer.disabled, false);

change(customer, true);
assert.deepStrictEqual(checked(), [1, 1, 0, 0], 'Gruppe wählt falsche Zeilen');
assert.deepStrictEqual([customer, project, listed, all].map(state), ['all', 'all', 'some', 'some']);
assert.strictEqual(count.textContent, '2 selected');
assert.strictEqual(form.hidden, false);
assert.strictEqual(submit.disabled, false);
assert.deepStrictEqual(Array.from(events.at(-1).ids), ['1', '2']);
assert.strictEqual(events.at(-1).count, 2);

change(rows[0], false);
assert.deepStrictEqual([customer, project].map(state), ['some', 'none'], 'Gruppe folgt der Zeile nicht');

// ID-Liste statt Schlüssel
change(listed, true);
assert.deepStrictEqual(checked(), [0, 1, 1, 0]);
assert.strictEqual(state(listed), 'all');
change(listed, false);
assert.deepStrictEqual(checked(), [0, 0, 0, 0], 'Gruppe wählt nicht ab');
assert.strictEqual(form.hidden, true, 'Leiste ohne Auswahl sichtbar');
assert.strictEqual(submit.disabled, true);

const before = events.length;
change(project, false);
assert.strictEqual(events.length, before, 'Ereignis ohne Änderung der Auswahl');
console.log('ok   kit.js Tests (Gruppen-Auswahl: Schlüssel, ID-Liste, teilweise, gesperrte Zeilen, Ereignis)');

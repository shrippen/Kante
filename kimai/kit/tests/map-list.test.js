// Selbsttest für kit/js/map-list.js ohne Browser (läuft in bin/lint.sh): Verknüpfung von Liste und Karte.
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');

const source = fs.readFileSync(path.join(__dirname, '../kit/js/map-list.js'), 'utf8');

function element(id) {
    const el = {
        id, on: {}, flags: new Set(), style: { vars: {}, setProperty(k, v) { this.vars[k] = v; } }, clicks: 0, scrolls: [],
        addEventListener(name, fn) { el.on[name] = fn; },
        toggleAttribute(name, on) { if (on) { el.flags.add(name); } else { el.flags.delete(name); } },
        getAttribute: () => id,
        closest: () => (id ? el : null),
        contains: (other) => other === el,
        matches: () => true, // :focus-visible
        top: 500, getBoundingClientRect() { return { top: this.top }; },
        click() { el.clicks++; },
        scrollIntoView(options) { el.scrolls.push(options); },
    };
    return el;
}

const rows = { 1: element('1'), 2: element('2') };
const list = element('');
const table = { offsetWidth: 500 };
list.clientWidth = 600;
list.querySelector = (selector) => (selector === 'table' ? table : rows[selector.match(/"(.*)"/)[1]] || null);
const container = element('');
container.closest = () => ({ querySelector: () => list });
const map = { on(name, fn) { container.on['map:' + name] = fn; }, getContainer: () => container };

const drawn = [];
const groups = {};
const layer = (kind, options) => ({ kind, options, node: element(kind), getElement() { return this.node; }, tooltip: null, open: false,
    bindTooltip(label) { this.tooltip = label; }, setZIndexOffset() {}, openTooltip() { this.open = true; }, closeTooltip() { this.open = false; } });
const L = {
    divIcon: (o) => o,
    marker: (at, o) => layer('pin', o),
    circle: (at, o) => layer('area', o),
    featureGroup(layers) {
        const group = { layers, on(name, fn) { this[name] = fn; return this; }, addTo() { drawn.push(this); return this; } };
        return group;
    },
};
let timers = [];
let resized = null;
const page = {
    createElement: () => ({}), move: null,
    addEventListener(name, fn) { this.move = fn; }, removeEventListener() { this.move = null; },
};
class ResizeObserver {
    constructor(fn) { resized = fn; }

    observe() {}
}
const window = { L, KimaiPluginUi: {}, matchMedia: () => ({ matches: true }), getComputedStyle: () => ({ scrollMarginTop: '288px' }) };
vm.runInNewContext(source, {
    window, document: page, ResizeObserver, CSS: { escape: (s) => s }, Map, String, Boolean,
    setTimeout: (fn, ms) => timers.push({ fn, ms }), clearTimeout: () => { timers = []; },
});

new window.KimaiPluginUi.MapList(map, [
    { id: 1, lat: 52, lng: 13, radius: 100, label: '<b>A</b>', color: 'var(--x)' },
    { id: 2, lat: 52, lng: 13, radius: 500, provisional: true },
]);
[groups[2], groups[1]] = drawn; // die große Fläche zuerst
const [area, pin] = groups[1].layers;
const active = (el) => el.flags.has('data-kpu-active');

assert.strictEqual(area.options.radius, 100, 'kleine Fläche nicht zuletzt gezeichnet');
assert.strictEqual(pin.tooltip.textContent, '<b>A</b>', 'Beschriftung nicht als Text');
assert.strictEqual(groups[2].layers[1].tooltip, null, 'leerer Tooltip ohne Beschriftung');
assert.strictEqual(rows[1].style.vars['--kpu-area-color'], 'var(--x)');
assert.ok(groups[2].layers[0].node.flags.has('data-kpu-provisional'));

// Zeile -> Fläche, ohne zu scrollen
list.on.mouseover({ target: rows[1] });
assert.ok(active(area.node) && active(rows[1]) && pin.open, 'Zeile hebt die Fläche nicht hervor');
assert.strictEqual(timers.length, 0, 'Maus in der Liste scrollt');
list.on.focusin({ target: rows[2] });
assert.strictEqual(rows[2].scrolls.pop()?.block, 'nearest', 'Tastaturfokus holt nicht in Sicht');
rows[2].top = 100; // hinter der klebenden Karte
list.on.focusin({ target: rows[2] });
assert.strictEqual(rows[2].scrolls.pop()?.block, 'start', 'Tastaturfokus bleibt hinter der Karte');
assert.ok(!active(area.node) && active(groups[2].layers[0].node), 'Fokus wechselt die Fläche nicht');
list.on.mouseleave();
assert.ok(!active(rows[2]), 'Verlassen der Liste hebt nicht auf');

// Fläche -> Zeile, verzögert in Sicht; wer nur darüberwischt, scrollt nicht
groups[1].mouseover();
assert.ok(active(rows[1]));
assert.strictEqual(timers[0].ms, 150);
timers[0].fn();
assert.strictEqual(rows[1].scrolls[0].block, 'nearest');
assert.strictEqual(rows[1].scrolls[0].behavior, 'auto', 'scrollt weich trotz prefers-reduced-motion');

// die Karte rutscht beim Scrollen unter der stehenden Maus weg: bleibt hervorgehoben bis zur nächsten Bewegung
groups[1].mouseout();
groups[2].mouseover();
page.move({ movementX: 0, movementY: 0 });
assert.ok(active(rows[1]) && !active(rows[2]), 'Hervorhebung geht beim Scrollen verloren');
page.move({ movementX: 1, movementY: 0, target: {} });
assert.ok(!active(rows[1]) && page.move === null, 'Bewegung hebt nicht auf');

groups[2].mouseover();
groups[2].mouseout();
assert.strictEqual(timers.length, 0, 'Darüberwischen scrollt');
groups[1].click();
assert.strictEqual(rows[1].clicks, 1, 'Klick öffnet nicht');

// zu breite Tabelle: behält ihren Rollbalken
assert.ok(list.flags.has('data-kpu-fits'));
table.offsetWidth = 900;
resized();
assert.ok(!list.flags.has('data-kpu-fits'), 'zu breite Tabelle gilt als passend');

// Tippen: der erste Tipp hebt hervor, der zweite öffnet, ein Tipp daneben hebt auf
container.on.pointerdown({ pointerType: 'touch' });
groups[2].mouseover();
groups[2].click();
assert.ok(active(rows[2]) && rows[2].clicks === 0 && rows[2].scrolls.length === 1, 'erster Tipp öffnet');
groups[2].click();
assert.strictEqual(rows[2].clicks, 1, 'zweiter Tipp öffnet nicht');
container.on['map:click']();
assert.ok(!active(rows[2]));
console.log('ok   map-list.js Tests (Hervorheben in beide Richtungen, in Sicht holen, Klick, Tippen)');

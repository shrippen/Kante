/*
 * kimai-plugin-ui kit – Liste mit Karte (seit 0.10, kit.split)
 *
 * new KimaiPluginUi.MapList(map, items)
 *   map    Leaflet-Karte in .kpu-split-map; ihr Ausschnitt muss gesetzt sein (setView oder
 *          map.fitBounds(KimaiPluginUi.MapList.bounds(items))), sonst zeichnet Leaflet nichts
 *   items  [{id, lat, lng, radius?, label?, color?, provisional?}]
 *          radius in Metern (ohne: nur der Pin), color z. B. 'var(--knust-d3, var(--tblr-purple))'
 *
 * Zeichnet je Eintrag eine Fläche (.kpu-map-area) mit Pin und verknüpft sie mit der Zeile
 * [data-kpu-map-id="<id>"] in .kpu-split-list: Maus oder Fokus auf der Zeile hebt die Fläche hervor, Maus auf der
 * Fläche die Zeile und holt sie in Sicht. Klick auf die Fläche = Klick auf die Zeile; beim Tippen hebt der erste Tipp
 * hervor, der zweite öffnet. Hervorgehobenes trägt data-kpu-active.
 *
 * Die Pins sind keine Tabstopps: Die Liste daneben enthält dasselbe und ist mit der Tastatur bedienbar.
 */
window.KimaiPluginUi.MapList = window.KimaiPluginUi.MapList || class {
    static bounds(items) {
        const bounds = window.L.latLngBounds([]);
        // toBounds() nimmt die Kantenlänge, nicht den Radius
        items.forEach((item) => bounds.extend(window.L.latLng(item.lat, item.lng).toBounds(2 * (item.radius || 1))));

        return bounds;
    }

    constructor(map, items) {
        this.scrollDelay = 150; // ms: Darüberwischen soll die Liste nicht ruckeln lassen
        this.map = map;
        this.list = map.getContainer().closest('.kpu-split').querySelector('.kpu-split-list');
        this.shapes = new Map();
        this.active = null;
        this.touch = false;
        this.timer = null;
        this.held = false; // eine Fläche hat die Liste gescrollt, die Maus stand seither still

        // große Flächen zuerst, damit kleine darüber liegen und erreichbar bleiben
        [...items].sort((a, b) => (b.radius || 0) - (a.radius || 0)).forEach((item) => this.draw(item));
        this.bindList();
        this.bindMap();
        this.watchWidth();
    }

    draw(item) {
        const id = String(item.id);
        const at = [item.lat, item.lng];
        const icon = window.L.divIcon({ className: 'kpu-map-pin', iconSize: [14, 14] });
        const pin = window.L.marker(at, { icon, keyboard: false });
        // Beschriftung ist Nutzertext: als Textknoten, Leaflet setzt Strings als HTML ein
        if (item.label) {
            const label = document.createElement('span');
            label.textContent = item.label;
            pin.bindTooltip(label);
        }

        const layers = [pin];
        if (item.radius > 0) {
            layers.unshift(window.L.circle(at, { radius: item.radius, className: 'kpu-map-area', bubblingMouseEvents: false }));
        }
        window.L.featureGroup(layers)
            .on('mouseover', () => this.fromArea(id))
            .on('mouseout', () => this.leaveArea())
            .on('click', () => this.clickArea(id))
            .addTo(this.map);

        const elements = layers.map((layer) => layer.getElement()).filter(Boolean);
        elements.forEach((element) => element.toggleAttribute('data-kpu-provisional', Boolean(item.provisional)));
        this.shapes.set(id, { pin, elements });
        [...elements, this.row(id)].filter(Boolean).forEach((element) => {
            if (item.color) { element.style.setProperty('--kpu-area-color', item.color); }
        });
        // Knust bis 1.5 färbt Pins nur über --kpu-pin-color
        const mark = pin.getElement();
        if (item.color && mark) { mark.style.setProperty('--kpu-pin-color', item.color); }
    }

    bindList() {
        const enter = (event) => {
            const row = event.target.closest('[data-kpu-map-id]');
            this.activate(row ? row.getAttribute('data-kpu-map-id') : null);
        };
        this.list.addEventListener('mouseover', enter);
        this.list.addEventListener('focusin', (event) => {
            enter(event);
            // nicht jeder Browser holt den Fokus hinter der klebenden Karte hervor, siehe show()
            if (event.target.matches(':focus-visible')) { this.show(event.target); }
        });
        this.list.addEventListener('mouseleave', () => this.activate(null));
        this.list.addEventListener('focusout', (event) => {
            if (!this.list.contains(event.relatedTarget)) { this.activate(null); }
        });
    }

    bindMap() {
        const pointer = (event) => { this.touch = event.pointerType === 'touch'; };
        // vor dem Klick bekannt; Browser ahmen beim Tippen auch mouseover nach
        this.map.getContainer().addEventListener('pointerdown', pointer, true);
        this.map.getContainer().addEventListener('pointerover', pointer, true);
        this.map.on('click', () => this.activate(null));
    }

    // Eine zu breite Tabelle braucht ihren waagerechten Rollbalken; nur ohne ihn kann der Tabellenkopf an der Seite kleben.
    watchWidth() {
        const table = this.list.querySelector('table');
        if (!table) { return; }
        const measure = () => this.list.toggleAttribute('data-kpu-fits', table.offsetWidth <= this.list.clientWidth);
        const observer = new ResizeObserver(measure);
        observer.observe(this.list);
        observer.observe(table);
        measure();
    }

    fromArea(id) {
        if (this.touch || this.held) { return; }
        this.activate(id);
        this.timer = setTimeout(() => {
            this.hold();
            this.reveal(id);
        }, this.scrollDelay);
    }

    // Klebt die Karte noch nicht, scrollt sie mit der Liste unter der stehenden Maus weg. Das ist kein Verlassen der
    // Fläche: Erst die nächste Bewegung zählt wieder.
    hold() {
        this.held = true;
        const release = (event) => {
            if (!event.movementX && !event.movementY) { return; } // vom Scrollen ausgelöst
            document.removeEventListener('mousemove', release);
            this.held = false;
            if (this.list.contains(event.target)) { return; } // die Zeile hat sich schon gemeldet
            const under = [...this.shapes].find(([, shape]) => shape.elements.some((element) => element.contains(event.target)));
            if (!under) {
                this.activate(null);
            } else if (under[0] !== this.active) {
                this.fromArea(under[0]);
            }
        };
        document.addEventListener('mousemove', release);
    }

    leaveArea() {
        if (!this.touch && !this.held) { this.activate(null); }
    }

    clickArea(id) {
        if (this.touch && this.active !== id) {
            this.activate(id);
            this.reveal(id);

            return;
        }
        const row = this.row(id);
        if (row) { row.click(); }
    }

    row(id) {
        return this.list.querySelector('[data-kpu-map-id="' + CSS.escape(id) + '"]');
    }

    reveal(id) {
        const row = this.row(id);
        if (row) { this.show(row); }
    }

    show(element) {
        const calm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        // nearest: was sichtbar ist, bleibt, wo es ist. Was hinter der klebenden Karte liegt, gilt älteren
        // Chromium-Versionen (z. B. 141) als sichtbar; start beachtet scroll-margin auch dort.
        const covered = element.getBoundingClientRect().top < parseFloat(window.getComputedStyle(element).scrollMarginTop);
        element.scrollIntoView({ block: covered ? 'start' : 'nearest', behavior: calm ? 'auto' : 'smooth' });
    }

    activate(id) {
        clearTimeout(this.timer);
        if (id === this.active) { return; }
        this.mark(this.active, false);
        this.active = this.shapes.has(id) ? id : null;
        this.mark(this.active, true);
    }

    mark(id, on) {
        const shape = this.shapes.get(id);
        if (!shape) { return; }
        [...shape.elements, this.row(id)].filter(Boolean).forEach((element) => element.toggleAttribute('data-kpu-active', on));
        shape.pin.setZIndexOffset(on ? 1000 : 0);
        shape.pin[on ? 'openTooltip' : 'closeTooltip']();
    }
};

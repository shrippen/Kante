/* Andon as a click dummy: the hints are the one state; overview, list, count and wall follow from it. */
"use strict";

(() => {
  const { $, $$, euro, jog, ghost, say, screens, line, drawTags } = Look;
  const LEVELS = [["all", "Alle"], ["bad", "Kritisch"], ["warn", "Warnung"], ["info", "Info"]];
  const RANK = { bad: 0, warn: 1, info: 2 };
  const DONE = "Erledigt";
  const SNOOZE = "7 Tage pausieren";

  const state = {
    gone: new Set(), picked: "nas", level: "all", service: "", find: "",
    running: true, seconds: DATA.timer.seconds, draft: "northlight", booked: new Set(), travel: new Set(),
  };

  const open = () => DATA.hints.filter((h) => !state.gone.has(h.id));
  const byRank = (a, b) => RANK[a.level] - RANK[b.level];
  const two = (n) => String(n).padStart(2, "0");
  const clock = (s) => `${two(Math.floor(s / 3600))}:${two(Math.floor(s / 60) % 60)}:${two(s % 60)}`;
  const wallTime = () => new Date().toLocaleTimeString("de-DE", { hour: "2-digit", minute: "2-digit" });

  /** The worst open level of a service, or "" when all is well. */
  function levelOf(service) {
    const worst = open().filter((h) => h.service === service).sort(byRank)[0];

    return worst ? worst.level : "";
  }

  // ── Lage ──

  /** The one loud surface: the most urgent hint, or calm. */
  function leadPart() {
    const urgent = open().filter((h) => h.level === "bad");

    if (!urgent.length) {
      return `<article class="plate is-loud lead" data-s="ok" data-v="S4"><p class="when"><i class="g-mk" data-s="ok"></i>Nichts Kritisches offen</p>
        <h1>Alles ruhig</h1><div class="act"><button class="btn btn-outline" data-go="hinweise">${open().length} weitere Hinweise</button></div></article>`;
    }

    const first = urgent[0];

    return `<article class="plate is-loud lead" data-s="bad" data-v="S4"><p class="when"><i class="g-mk" data-s="bad"></i>${first.service}, ${first.since}</p>
      <div><h1>${first.title}</h1><p style="margin-top:14px">${first.text}</p></div>
      <div class="act"><button class="btn btn-accent" data-show="${first.id}">Ansehen</button>
      <button class="btn btn-outline" data-done="${first.id}">${DONE}</button>
      ${urgent.length > 1 ? `<span class="mute">danach noch ${urgent.length - 1} kritische</span>` : ""}</div></article>`;
  }

  function dayPart() {
    return `<article class="plate g-day"><h3>${DATA.day}</h3>
      <div class="run" ${state.running ? "" : "data-off"}><div id="timer" style="--gs:clamp(34px,3.6vw,46px)">${ghost(clock(state.seconds))}</div>
      <button class="btn btn-outline btn-sm" id="stop">${state.running ? "Stopp" : "Weiter"}</button></div>
      <p class="small">${DATA.timer.what}, ${DATA.timer.project}</p>
      <ul>${DATA.today.map((t) => `<li><span class="fig mute">${t.at}</span><span>${t.what}</span></li>`).join("")}</ul></article>`;
  }

  function servicePart(service) {
    const level = levelOf(service.name);
    const count = open().filter((h) => h.service === service.name).length;

    return `<button class="plate" ${level ? `data-s="${level}" data-v="D1"` : ""} data-service="${service.name}" ${count ? "" : "disabled"}>
      <h3>${level ? `<i class="g-mk" data-s="${level}"></i>` : ""}${service.name}</h3>
      <p><span>${service.fact}</span><span>${count ? `${count} ${count === 1 ? "Hinweis" : "Hinweise"}` : "in Ordnung"}</span></p></button>`;
  }

  function drawLage() {
    $("#lage").innerHTML = `<div class="first">${leadPart()}${dayPart()}</div>
      <div class="part">${jog("Dienste", "Licht nur, wo etwas ist")}<div class="srv">${DATA.services.map(servicePart).join("")}</div></div>
      <div class="part">${jog("Umsatz 2026: 141.900 €", "Tausend Euro je Monat")}<div class="money">
        <svg class="g-line" id="revenue" data-v="D12" role="img" aria-label="Umsatz je Monat in Tausend Euro"></svg>
        <dl>${DATA.figures.map((f) => `<div><dt>${f.value}</dt><dd>${f.what}</dd></div>`).join("")}</dl></div></div>`;
    line($("#revenue"), DATA.revenue);
    $("#stop").onclick = () => { state.running = !state.running; drawLage(); };
  }

  // ── Hinweise ──

  const inLevel = (h) => state.level === "all" || h.level === state.level;
  const inService = (h) => !state.service || h.service === state.service;
  const inFind = (h) => `${h.title} ${h.service}`.toLowerCase().includes(state.find);

  function filterRows(entries, key, test) {
    return entries.map(([value, name]) => {
      const count = open().filter((h) => test(h, value)).length;

      return `<button class="g-row" data-v="D11" data-filter="${key}" data-value="${value}" aria-pressed="${state[key] === value}">
        <span>${name}</span><span class="fig">${count}</span></button>`;
    }).join("");
  }

  function sidePart() {
    const services = [...new Set(DATA.hints.map((h) => h.service))].sort();

    return `<h2>Stufe</h2>${filterRows(LEVELS, "level", (h, v) => v === "all" || h.level === v)}
      <h2>Dienst</h2>${filterRows([["", "Alle Dienste"], ...services.map((s) => [s, s])], "service", (h, v) => !v || h.service === v)}`;
  }

  function detailPart(hint) {
    const chart = hint.chart ? `<div class="pit" data-v="D12"><p>${hint.chart.name} (${hint.chart.unit})</p>
      <svg class="g-line" data-chart="${hint.id}" role="img" aria-label="${hint.chart.name}"></svg></div>` : "";

    return `<article class="plate det" data-s="${hint.level}"><p class="when"><i class="g-mk" data-s="${hint.level}"></i>${hint.service}, ${hint.since}</p>
      <h2>${hint.title}</h2><p>${hint.text}</p>${chart}
      <div class="act"><button class="btn btn-accent" data-done="${hint.id}">${DONE}</button>
      <button class="btn btn-outline" data-snooze="${hint.id}">${SNOOZE}</button></div></article>`;
  }

  function hintPart(hint) {
    const picked = hint.id === state.picked;

    return `<button class="plate g-hint" data-s="${hint.level}" data-v="D1" data-pick="${hint.id}" aria-pressed="${picked}">
      <b><i class="g-mk" data-s="${hint.level}"></i>${hint.title}</b><small>${hint.service}, ${hint.since}</small></button>
      ${picked ? `<div class="in">${detailPart(hint)}</div>` : ""}`;
  }

  function listPart(shown) {
    if (!shown.length) {
      return `<div class="void" data-v="D14"><h3>Keine Hinweise</h3><p>Hier ist nichts offen. Andere Filter zeigen vielleicht mehr.</p>
        <button class="btn btn-outline btn-sm" id="clear">Filter zurücksetzen</button></div>`;
    }

    const groups = [...new Set(shown.map((h) => h.group))];

    return groups.map((name) => {
      const rows = shown.filter((h) => h.group === name).sort(byRank);

      return `<div class="grp">${jog(name, rows.length)}${rows.map(hintPart).join("")}</div>`;
    }).join("");
  }

  function drawList() {
    const shown = open().filter((h) => inLevel(h) && inService(h) && inFind(h));
    const picked = shown.find((h) => h.id === state.picked) || shown[0];
    state.picked = picked ? picked.id : "";

    $("#side").innerHTML = sidePart();
    $("#list").innerHTML = listPart(shown);
    $("#detail").innerHTML = picked ? detailPart(picked) : "";
    $$("[data-chart]").forEach((svg) => line(svg, DATA.hints.find((h) => h.id === svg.dataset.chart).chart));
    drawTags();
  }

  function drawHinweise() {
    $("#hinweise").innerHTML = `<h1>Hinweise</h1><div class="desk"><div><label class="fld" data-v="D4"><span>Suchen</span><b><input id="find" type="search" placeholder="NAS, Rechnung"></b></label>
      <div class="side" id="side"></div></div><div id="list"></div><div id="detail"></div></div>`;
    $("#find").value = state.find;
    $("#find").oninput = (event) => { state.find = event.target.value.trim().toLowerCase(); drawList(); };
    drawList();
  }

  // ── Abrechnung ──

  const net = (draft) => draft.rows.reduce((sum, r) => sum + r.hours * r.rate, 0);
  const trip = (draft) => (state.travel.has(draft.id) ? draft.km * draft.kmRate : 0);
  const unbilled = () => DATA.drafts.filter((d) => !state.booked.has(d.id));

  function draftPart(draft) {
    const booked = state.booked.has(draft.id);
    const rows = draft.rows.map((r) => `<tr><td>${r.what}</td><td class="fig">${r.hours.toLocaleString("de-DE", { minimumFractionDigits: 2 })}</td>
      <td class="fig">${euro(r.rate)}</td><td class="fig">${euro(r.hours * r.rate)}</td></tr>`).join("");
    const km = trip(draft) ? `<tr><td>Fahrtkosten, ${draft.trips} Fahrten</td><td class="fig">${draft.km} km</td><td class="fig">${euro(draft.kmRate)}</td><td class="fig">${euro(trip(draft))}</td></tr>` : "";
    const act = booked ? `<p class="g-done" data-s="ok"><i class="g-mk"></i>Entwurf liegt in Invoice Ninja</p>`
      : `<label class="check"><input type="checkbox" id="travel" ${trip(draft) ? "checked" : ""}><span class="check-box"><svg viewBox="0 0 16 16"><path d="M3 8l3 3 7-7"/></svg></span>Fahrtkosten mitberechnen</label>
        <button class="btn btn-accent" id="book">Entwurf anlegen</button>`;

    return `<div class="g-wide"><table><thead><tr><th>Leistung</th><th>Stunden</th><th>Satz</th><th>Betrag</th></tr></thead>
      <tbody>${rows}${km}</tbody><tfoot><tr><td>Summe netto</td><td></td><td></td><td class="fig">${euro(net(draft) + trip(draft))}</td></tr></tfoot></table></div>
      <div class="act">${act}</div>`;
  }

  function drawAbrechnung() {
    const left = unbilled();
    const total = left.reduce((sum, d) => sum + net(d) + trip(d), 0);
    const draft = DATA.drafts.find((d) => d.id === state.draft);

    $("#abrechnung").innerHTML = `<h1>Abrechnung</h1>
      <article class="plate is-loud bill" data-s="${left.length ? "pri" : "ok"}" data-v="S4"><div><b>${euro(total)}</b>
      <span>${left.length ? `noch nicht abgerechnet, ${left.length} ${left.length === 1 ? "Kunde" : "Kunden"}` : "Alles ist abgerechnet"}</span></div></article>
      ${jog("Rechnungsentwürfe", "aus Kimai-Zeiten")}
      <div class="tabs2" role="tablist" data-v="D6">${DATA.drafts.map((d) => `<button role="tab" aria-selected="${d === draft}" data-draft="${d.id}">${d.name}</button>`).join("")}</div>
      <div class="draft" role="tabpanel">${draftPart(draft)}</div>`;

    if (!state.booked.has(draft.id)) {
      $("#travel").onchange = () => { toggle(state.travel, draft.id); drawAbrechnung(); };
      $("#book").onclick = () => askBooking(draft);
    }
    drawTags();
  }

  function toggle(set, value) {
    if (!set.delete(value)) {
      set.add(value);
    }
  }

  function askBooking(draft) {
    const box = $("#ask");
    box.innerHTML = `<h2>Entwurf anlegen?</h2><p style="margin-top:10px">${draft.name}, ${euro(net(draft) + trip(draft))} netto. Die Zeiten gelten danach in Kimai als exportiert.</p>
      <div class="act"><button class="btn btn-accent" id="yes">Anlegen</button><button class="btn btn-outline" id="no">Abbrechen</button></div>`;
    box.showModal();
    $("#no").onclick = () => box.close();
    $("#yes").onclick = () => {
      box.close();
      state.booked.add(draft.id);
      refresh();
      say("Entwurf angelegt.", () => { state.booked.delete(draft.id); refresh(); });
    };
  }

  // ── Wandanzeige: Signal, and only loud when there is a reason ──

  function drawWand() {
    const urgent = open().filter((h) => h.level === "bad");
    const first = urgent[0];
    const field = first ? `<div class="loud" data-s="bad" data-v="R4"><p>${first.service}, ${first.since}</p><h1>${first.title}</h1>
      <p>${urgent.length > 1 ? `Und ${urgent.length - 1} weitere kritische` : "Sonst ist alles in Ordnung"}</p></div>` : "";
    const next = DATA.today[0];

    $("#wand").innerHTML = `<div class="wall ${first ? "" : "is-calm"}"><div class="duo">${field}
      <div class="g-now"><div class="time" id="walltime">${wallTime()}</div><p class="next">${first ? "" : "Alles ruhig. "}Als Nächstes um ${next.at}<b>${next.what}</b></p></div></div>
      <div class="g-strip">${DATA.services.map((s) => `<div data-s="${levelOf(s.name) || "ok"}"><i class="g-mk"></i>${s.name}</div>`).join("")}</div>
      <footer><button class="btn btn-outline btn-sm" data-go="lage">Zurück</button>
      ${first ? `<button class="btn btn-outline btn-sm" data-done="${first.id}">Störung beheben</button>` : '<button class="btn btn-outline btn-sm" id="again">Störungen wieder zeigen</button>'}
      <span>Zum Durchspielen: laut wird die Wand nur bei einer Störung.</span></footer></div>`;

    if (!first) {
      $("#again").onclick = () => { state.gone.clear(); refresh(); };
    }
  }

  // ── Frame ──

  const DRAW = { lage: drawLage, hinweise: drawHinweise, abrechnung: drawAbrechnung, wand: drawWand };

  function draw(name) {
    document.body.classList.toggle("is-wall", name === "wand");
    $("#n-hints").textContent = open().length;
    $("#n-drafts").textContent = unbilled().length;
    $("#n-drafts").hidden = !unbilled().length;
    DRAW[name]();
  }

  function refresh() {
    draw($$("[data-screen]").find((el) => !el.hidden).dataset.screen);
    drawTags();
  }

  function finish(id, text) {
    state.gone.add(id);
    refresh();
    say(text, () => { state.gone.delete(id); state.picked = id; refresh(); });
  }

  const CLICKS = {
    done: (id) => finish(id, "Erledigt."),
    snooze: (id) => finish(id, "Pausiert bis 18. Dezember."),
    pick: (id) => { state.picked = id; drawList(); $(`[data-pick="${id}"]`).focus(); },
    show: (id) => { Object.assign(state, { picked: id, level: "all", service: "", find: "" }); location.hash = "hinweise"; },
    service: (name) => { Object.assign(state, { service: name, level: "all", find: "" }); location.hash = "hinweise"; },
    draft: (id) => { state.draft = id; drawAbrechnung(); },
    none: (name) => say(`„${name}“ ist im Klickdummy nicht enthalten.`),
  };

  document.addEventListener("click", (event) => {
    const el = event.target.closest("button");

    if (!$(".more").contains(event.target) || el) {
      $(".more").open = false;
    }

    if (!el) {
      return;
    }

    if (el.dataset.filter) {
      state[el.dataset.filter] = el.dataset.value;
      drawList();
      return;
    }

    if (el.id === "clear") {
      Object.assign(state, { level: "all", service: "", find: "" });
      drawHinweise();
      return;
    }

    const key = Object.keys(CLICKS).find((k) => el.dataset[k]);

    if (key) {
      CLICKS[key](el.dataset[key]);
    }
  });

  setInterval(() => {
    if (state.running) {
      state.seconds += 1;
    }
    const timer = $("#timer");

    if (timer && state.running) {
      timer.innerHTML = ghost(clock(state.seconds));
    }
    const wall = $("#walltime");

    if (wall) {
      wall.textContent = wallTime();
    }
  }, 1000);

  $("#more").innerHTML = DATA.more.map((name) => `<button data-none="${name}">${name}</button>`).join("");
  screens(Object.keys(DRAW), draw);
})();

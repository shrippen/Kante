/* Kontra as a click dummy: a simulated player on a running lane. No audio in, no audio out. */
"use strict";

(() => {
  const { $, $$, jog, ghost, say, screens, drawTags } = Look;
  const MODES = [["play", "Spielen"], ["wait", "Warten"], ["loop", "Werkstatt"]];
  const BEATS_SEEN = 6;
  const HEAD_SHARE = 0.2;
  const COUNT_IN = 4;
  const TEMPO = { min: 40, max: 120, step: 5, loopStart: 60 };
  const IN_TUNE = 5;
  const FRETS = 12;
  const MARKED = [3, 5, 7, 9, 12];
  const PER_BAR = DATA.piece.beats * DATA.piece.perBeat;
  const NOTES = parse(DATA.bars);
  const LENGTH = DATA.bars.length * DATA.piece.beats;

  const state = {
    mode: "play", on: false, beat: -COUNT_IN, tempo: 100, last: 0, countIn: true,
    loopBar: 6, round: 1, held: false, next: -1, string: "E", cents: -18,
  };

  // ── The piece ──

  /** "E0 E3 -" per bar -> notes with index, beat, string and fret */
  function parse(bars) {
    return bars.flatMap((bar, b) => bar.split(" ").map((cell, i) => ({
      index: b * PER_BAR + i, bar: b, beat: b * DATA.piece.beats + i / DATA.piece.perBeat,
      string: cell[0], fret: Number(cell.slice(1)), rest: cell === "-",
    }))).filter((note) => !note.rest);
  }

  const stringOf = (id) => DATA.strings.find((s) => s.id === id);
  const noteName = (note) => DATA.names[(stringOf(note.string).midi + note.fret) % 12];
  const missed = NOTES.filter((n) => DATA.misses[n.index]);
  const hitShare = Math.round(100 * (NOTES.length - missed.length) / NOTES.length);

  /** Bars with the most misses, hardest first */
  function hardBars() {
    const count = (bar) => missed.filter((n) => n.bar === bar).length;

    return DATA.bars.map((_, bar) => ({ bar, count: count(bar) })).filter((b) => b.count).sort((a, b) => b.count - a.count).slice(0, 3);
  }

  const hardButtons = () => hardBars().map((b) =>
    `<button class="btn btn-outline" data-bar="${b.bar}">Takt ${b.bar + 1}</button>`).join("");

  // ── Start ──

  function drawStart() {
    const { goal, days } = DATA.week;
    const bars = days.map(([day, min], i) =>
      `<div class="d ${i === 4 ? "is-today" : ""}" style="--v:${min}" data-t="${min} min"><i></i>${day}</div>`).join("");

    $("#start").innerHTML = `<div class="duo"><div class="loud" data-v="R4"><p class="lead">Weiter, wo du gestern warst</p>
      <div><h1>${DATA.piece.title}</h1><p class="lead mute" style="margin-top:16px">${DATA.piece.from}. Zuletzt ${hitShare} % getroffen.</p></div>
      <div class="act"><button class="btn btn-ink btn-lg" data-play="play">Spielen</button><button class="btn btn-ghost btn-lg" data-go="stimmen">Erst stimmen</button></div></div>
      <div class="next todo"><div>${jog("Schwere Stellen", "langsam üben")}<div class="bars">${hardButtons()}</div></div>
      <div>${jog("Nächste Lektion", `${DATA.lesson.minutes} min`)}<h3>${DATA.lesson.title}</h3><p class="mute">${DATA.lesson.text}</p>
        <div class="act"><button class="btn btn-outline" data-none="Lektion">Öffnen</button></div></div>
      <div>${jog("Diese Woche", `Ziel ${goal} min am Tag`)}<div class="wk"><div class="ax"><span>30</span><span>15</span><span>0</span></div>${bars}</div></div></div></div>`;
  }

  // ── Üben ──

  const rowOf = (id) => 17 + DATA.strings.findIndex((s) => s.id === id) * 22;
  const bpm = () => DATA.piece.bpm * state.tempo / 100;
  const range = () => (state.mode === "loop" ? [state.loopBar * DATA.piece.beats, (state.loopBar + 1) * DATA.piece.beats] : [0, LENGTH]);
  const played = () => { const [from, to] = range(); return NOTES.filter((n) => n.beat >= from && n.beat < to); };

  function lanePart() {
    const at = (beat) => `calc(${beat}*var(--beat))`;
    const strings = DATA.strings.map((s, i) => `<div class="str" style="top:${rowOf(s.id)}%;--w:${i + 1}px;--sc:var(${s.color})"></div>`).join("");
    const bars = DATA.bars.map((_, b) => `<div class="barline" style="left:${at(b * DATA.piece.beats)}"><span>${b + 1}</span></div>`).join("");
    const notes = played().map((n) => `<div class="note" data-n="${n.index}" style="left:${at(n.beat)};top:${rowOf(n.string)}%;width:calc(var(--beat)/${DATA.piece.perBeat} - 4px);--sc:var(${stringOf(n.string).color})">${n.fret}<u></u></div>`).join("");

    return `<div class="next lane" id="lane" data-v="S3">${strings}<div class="run" id="run">${bars}${notes}</div><div class="head"></div></div>`;
  }

  function drawUeben() {
    const seg = MODES.map(([id, name]) => `<button data-mode="${id}" aria-pressed="${state.mode === id}">${name}</button>`).join("");

    $("#ueben").innerHTML = `<div class="modes"><div><h2>${DATA.piece.title}</h2><span class="mute small" id="where"></span></div><div class="seg" role="group" aria-label="Übungsart">${seg}</div></div>
      <div class="duo g-stage"><div class="loud" data-v="S4"><div><p class="lead" id="name"></p><b class="big" id="fret"></b><p class="lead mute then" id="then"></p></div>
        <div><p class="verdict" id="verdict" aria-live="polite"></p><div class="act"><button class="btn btn-ink btn-lg" id="toggle"></button></div></div></div>${lanePart()}</div>
      <div class="g-foot"><div><svg class="neck" id="neck" role="img" aria-label="Griffbrett mit dem nächsten Ton"></svg></div>
        <div class="trans"><div><span id="time"></span><button class="btn btn-outline btn-sm" id="back">Von vorn</button></div>
        <div><div class="tempo"><button class="btn btn-outline btn-sm btn-icon" data-tempo="-1" aria-label="Langsamer">−</button><span class="fig" id="tempo"></span><button class="btn btn-outline btn-sm btn-icon" data-tempo="1" aria-label="Schneller">+</button></div>
        <label class="check"><input type="checkbox" id="countin" ${state.countIn ? "checked" : ""}><span class="check-box"><svg viewBox="0 0 16 16"><path d="M3 8l3 3 7-7"/></svg></span>Einzähler</label></div></div></div>`;
    $("#toggle").onclick = toggle;
    $("#back").onclick = () => { rewind(); paint(); };
    $("#countin").onchange = (event) => { state.countIn = event.target.checked; };
    measure();
    state.next = -1;
    paint();
  }

  /** The width of a beat follows the lane */
  function measure() {
    const lane = $("#lane");

    if (lane) {
      lane.style.setProperty("--beat", `${lane.clientWidth / BEATS_SEEN}px`);
      lane.style.setProperty("--head", `${lane.clientWidth * HEAD_SHARE}px`);
    }
  }

  function rewind() {
    const [from] = range();
    state.beat = from - (state.countIn ? COUNT_IN : 0.5);
    state.held = false;
    state.round = 1;
    state.next = -1;
    $$(".note").forEach((el) => judge(el, ""));
  }

  function judge(el, how) {
    el.classList.toggle("is-hit", how === "getroffen");
    el.classList.toggle("is-miss", how !== "" && how !== "getroffen");
    $("u", el).textContent = how === "getroffen" ? "✓" : how;
  }

  function toggle() {
    if (state.held) {
      state.held = false;
      pass(upcoming());
      state.beat += 0.01;
      return;
    }
    state.on = !state.on;

    if (state.on && state.beat >= range()[1]) {
      rewind();
    }
    state.last = 0;
    paint();

    if (state.on) {
      requestAnimationFrame(frame);
    }
  }

  const upcoming = () => played().find((n) => n.beat >= state.beat);

  /** A note went past the playhead: the simulated player hit it or not */
  function pass(note) {
    if (!note) {
      return;
    }
    const how = state.mode === "wait" ? "getroffen" : DATA.misses[note.index] || "getroffen";
    judge($(`[data-n="${note.index}"]`), how);
    const words = { getroffen: ["ok", "Getroffen"], früh: ["warn", "Zu früh"], spät: ["warn", "Zu spät"], falsch: ["bad", "Falscher Ton"] };
    const [mark, text] = words[how];
    $("#verdict").innerHTML = `<span data-s="${mark}" style="--c:var(--on-loud);display:contents"><i class="g-mk"></i></span>${text}`;
  }

  function frame(now) {
    const shown = !$("#ueben").hidden;

    if (!state.on || !shown) {
      state.on = false;
      return;
    }
    const step = state.last ? (now - state.last) / 1000 * bpm() / 60 : 0;
    state.last = now;

    if (!state.held) {
      advance(Math.min(step, 0.25));
    }
    paint();
    requestAnimationFrame(frame);
  }

  function advance(step) {
    const due = upcoming();

    if (due && state.beat + step > due.beat) {
      if (state.mode === "wait") {
        state.beat = due.beat;
        state.held = true;
        return;
      }
      pass(due);
    }
    state.beat += step;

    if (state.beat >= range()[1]) {
      finish();
    }
  }

  /** The end: the workshop goes round again a little faster, a piece leads to its result */
  function finish() {
    if (state.mode !== "loop") {
      state.on = false;
      location.hash = "auswertung";
      return;
    }
    const round = state.round + 1;
    const [from] = range();
    state.tempo = Math.min(100, state.tempo + TEMPO.step);
    rewind();
    state.beat = from - 1;
    state.round = round;
  }

  function paint() {
    const run = $("#run");

    if (!run) {
      return;
    }
    const lane = $("#lane");
    run.style.transform = `translateX(${lane.clientWidth * (HEAD_SHARE - state.beat / BEATS_SEEN)}px)`;
    paintField();
    paintWords();
  }

  function paintField() {
    const [from] = range();
    const counting = state.on && state.countIn && state.round === 1 && state.beat < from;
    const note = upcoming();
    const key = counting ? `c${Math.floor(state.beat)}` : note && note.index;

    if (key === state.next) {
      return;
    }
    state.next = key;
    const list = played();
    const after = note && list[list.indexOf(note) + 1];
    $("#name").textContent = counting ? "Einzählen" : note ? `${stringOf(note.string).name}, Ton ${noteName(note)}` : "Fertig";
    $("#fret").textContent = counting ? Math.floor(state.beat - from) + COUNT_IN + 1 : note ? note.fret : "✓";
    $("#then").textContent = after ? `dann ${after.fret} auf ${after.string}` : "";
    $$(".note").forEach((el) => el.classList.toggle("is-next", Boolean(note) && Number(el.dataset.n) === note.index));
    paintNeck(note);
  }

  function paintWords() {
    const [from, to] = range();
    const bar = Math.max(0, Math.min(DATA.bars.length - 1, Math.floor(state.beat / DATA.piece.beats)));
    const seconds = Math.max(0, Math.min(to, state.beat) - from) * 60 / bpm();
    const time = `${Math.floor(seconds / 60)}:${String(Math.floor(seconds % 60)).padStart(2, "0")}`.padStart(5, "0");
    const loop = state.mode === "loop" ? `Takt ${state.loopBar + 1} im Kreis, Runde ${state.round}` : `Takt ${bar + 1} von ${DATA.bars.length}`;
    setText("#where", loop);
    setText("#tempo", `${state.tempo} %`);
    setText("#toggle", state.held ? "Ton spielen" : state.on ? "Pause" : "Abspielen");

    if ($("#time").dataset.now !== time) {
      $("#time").dataset.now = time;
      $("#time").innerHTML = ghost(time);
    }
  }

  function setText(sel, text) {
    if ($(sel).textContent !== text) {
      $(sel).textContent = text;
    }
  }

  /** The fretboard: strings from G to E, the next place to press in yellow */
  function paintNeck(note) {
    const svg = $("#neck");
    const width = svg.clientWidth;
    const left = 44;
    const step = (width - left - 4) / FRETS;
    const yOf = (i) => 12 + i * 29;
    const strings = DATA.strings.map((s, i) => `<path d="M${left} ${yOf(i)}H${width - 4}" stroke="var(${s.color})" stroke-opacity=".7" stroke-width="${i + 1}"/>
      <text x="0" y="${yOf(i) + 5}">${s.id}</text>`).join("");
    const frets = Array.from({ length: FRETS + 1 }, (_, f) => `<path d="M${left + f * step} 8V${yOf(3) + 4}" stroke="var(${f ? "--bg2" : "--fg0"})" stroke-width="${f ? 2 : 5}"/>
      ${MARKED.includes(f) ? `<text x="${left + (f - 0.5) * step}" y="125" text-anchor="middle">${f}</text>` : ""}`).join("");
    const x = note && left + (note.fret ? (note.fret - 0.5) * step : -14);
    const y = note && yOf(DATA.strings.findIndex((s) => s.id === note.string));
    const spot = note ? `<rect x="${x - 12}" y="${y - 12}" width="24" height="24" fill="var(--primary)"/><text x="${x}" y="${y + 5}" text-anchor="middle" style="fill:var(--on-primary);font-weight:700;font-size:15px">${note.fret}</text>` : "";
    svg.innerHTML = frets + strings + spot;
  }

  function setMode(mode) {
    state.on = false;
    state.mode = mode;
    state.tempo = mode === "loop" ? TEMPO.loopStart : 100;
    drawUeben();
    rewind();
    paint();
    drawTags();
  }

  // ── Auswertung ──

  function paintHist() {
    const svg = $("#hist");
    const { values, labels } = DATA.timing;
    const [width, height] = [svg.clientWidth, svg.clientHeight];
    const [left, bottom, top, max] = [34, 44, 26, 20];
    const step = (width - left) / values.length;
    const yOf = (v) => height - bottom - (height - bottom - top) * v / max;
    const best = values.indexOf(Math.max(...values));
    const grid = [0, 10, 20].map((v) => `<path d="M${left} ${yOf(v)}H${width}" stroke="var(--bg2)"/><text x="${left - 8}" y="${yOf(v) + 4}" text-anchor="end">${v}</text>`).join("");
    const bars = values.map((v, i) => `<path d="M${left + i * step + 2} ${yOf(0)}V${yOf(v)}H${left + (i + 1) * step - 2}V${yOf(0)}z" fill="var(${i === best ? "--fg0" : "--fg3"})"><title>${labels[i]} ms: ${v} Töne</title></path>
      ${i % 2 && i < values.length - 1 ? `<text x="${left + i * step + step / 2}" y="${height - 26}" text-anchor="middle">${labels[i]}</text>` : ""}`).join("");
    svg.innerHTML = `${grid}${bars}<text class="hot" x="${width}" y="13" text-anchor="end">meist 10 ms zu früh</text>
      <text x="${left}" y="${height - 6}">zu früh</text><text x="${width}" y="${height - 6}" text-anchor="end">zu spät, in ms</text><text x="0" y="13">Töne</text>`;
  }

  function drawAuswertung() {
    const hits = NOTES.length - missed.length;
    const first = hardBars()[0];

    $("#auswertung").innerHTML = `<div class="duo res"><div class="loud" data-s="${hitShare >= 80 ? "ok" : "pri"}" data-v="S4"><p class="lead">${DATA.piece.title}</p>
      <b class="big">${hitShare}<small>%</small></b><div><p class="lead">${hits} von ${NOTES.length} Tönen getroffen</p>
      <div class="act" style="margin-top:16px"><button class="btn btn-ink btn-lg" data-bar="${first.bar}">Takt ${first.bar + 1} üben</button><button class="btn btn-ghost btn-lg" data-play="play">Noch einmal</button></div></div></div>
      <div class="next"><div>${jog("Timing", "getroffene Töne")}<svg class="hist" id="hist" role="img" aria-label="Verteilung der Töne um den Schlag, meist 10 Millisekunden zu früh"></svg></div>
      <div>${jog("Schwerste Takte", "in der Werkstatt")}<div class="bars">${hardButtons()}</div></div>
      <p class="mute">Du spielst vor dem Schlag. Das ist gleichmäßig, also keine Frage der Finger: Zähl laut mit.</p></div></div>`;
    paintHist();
  }

  // ── Stimmen ──

  function drawStimmen() {
    const seg = [...DATA.strings].reverse().map((s) => `<button data-string="${s.id}" aria-pressed="${s.id === state.string}">${s.id}</button>`).join("");

    $("#stimmen").innerHTML = `<div class="duo tune"><div class="loud" id="tunefield" data-v="R4"><p class="lead" id="tunesay"></p><b class="big" style="font-size:clamp(170px,34vw,470px)">${state.string}</b><p class="lead mute" id="tunehz"></p></div>
      <div class="next"><div>${jog("Saite", "leer anschlagen")}<div class="seg" role="group" aria-label="Saite">${seg}</div></div>
      <div><svg class="cents" id="cents" role="img" aria-label="Abweichung in Cent"></svg></div>
      <label><span class="mute">Im Klickdummy drehst du hier am Wirbel</span><input type="range" id="peg" min="-50" max="50" value="${state.cents}"></label></div></div>`;
    $("#peg").oninput = (event) => { state.cents = Number(event.target.value); paintTune(); };
    paintTune();
  }

  function paintTune() {
    const string = stringOf(state.string);
    const fits = Math.abs(state.cents) <= IN_TUNE;
    const hz = string.hz * 2 ** (state.cents / 1200);
    $("#tunefield").dataset.s = fits ? "ok" : "pri";
    $("#tunesay").textContent = fits ? "Stimmt" : state.cents < 0 ? "Zu tief, fester drehen" : "Zu hoch, lockerer drehen";
    $("#tunehz").textContent = `${hz.toLocaleString("de-DE", { minimumFractionDigits: 1, maximumFractionDigits: 1 })} Hz, ${state.cents > 0 ? "+" : ""}${state.cents} Cent`;
    const svg = $("#cents");
    const width = svg.clientWidth;
    const xOf = (c) => 16 + (width - 32) * (c + 50) / 100;
    const ticks = [-50, -25, 0, 25, 50].map((c) => `<path d="M${xOf(c)} 34V${c ? 58 : 70}" stroke="var(--fg3)" stroke-width="2"/><text x="${xOf(c)}" y="96" text-anchor="middle">${c > 0 ? "+" : ""}${c}</text>`).join("");
    svg.innerHTML = `<rect x="${xOf(-IN_TUNE)}" y="34" width="${xOf(IN_TUNE) - xOf(-IN_TUNE)}" height="24" fill="var(--aqua)" opacity=".5"/>${ticks}
      <path d="M${xOf(state.cents)} 58V10" stroke="var(--fg0)" stroke-width="5"/><text x="16" y="14" text-anchor="start">Cent</text>`;
  }

  // ── Frame ──

  const DRAW = { start: drawStart, ueben: () => { drawUeben(); rewind(); paint(); }, auswertung: drawAuswertung, stimmen: drawStimmen };

  const CLICKS = {
    mode: setMode,
    bar: (bar) => { state.loopBar = Number(bar); state.mode = "loop"; state.tempo = TEMPO.loopStart; location.hash = "ueben"; },
    play: () => { state.mode = "play"; state.tempo = 100; location.hash = "ueben"; },
    tempo: (dir) => { state.tempo = Math.max(TEMPO.min, Math.min(TEMPO.max, state.tempo + dir * TEMPO.step)); paint(); },
    string: (id) => { state.string = id; state.cents = -18; drawStimmen(); },
    none: (what) => say(`Die ${what} ist im Klickdummy nicht enthalten.`),
  };

  document.addEventListener("click", (event) => {
    const el = event.target.closest("button");
    const key = el && Object.keys(CLICKS).find((k) => el.dataset[k]);

    if (key) {
      CLICKS[key](el.dataset[key]);
    }
  });

  // Space plays and pauses from anywhere, as in the app
  addEventListener("keydown", (event) => {
    if (event.code === "Space" && !$("#ueben").hidden && !event.target.closest("button,input")) {
      event.preventDefault();
      toggle();
    }
  });

  addEventListener("resize", () => {
    measure();
    state.next = -1;

    if (!$("#ueben").hidden) {
      paint();
    } else if (!$("#auswertung").hidden) {
      paintHist();
    } else if (!$("#stimmen").hidden) {
      paintTune();
    }
  });

  screens(Object.keys(DRAW), (name) => DRAW[name]());
})();

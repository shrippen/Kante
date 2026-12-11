/*
 * Shared behaviour of the two click dummies: settings from the bench, screens by hash,
 * feedback, proposal tags and the line chart with a drawn leader.
 * The bench (index.html) and a dummy talk by postMessage, which also works from file://.
 */
"use strict";

const Look = (() => {
  const root = document.documentElement;
  const SETTINGS = { ground: "warm", mark: "cut" };
  const SAY_MS = 6000;
  const CHART = { left: 44, right: 12, top: 44, bottom: 26, leader: 18, label: 74, textUp: 24, textDown: 20 };

  const $ = (sel, from = document) => from.querySelector(sel);
  const $$ = (sel, from = document) => [...from.querySelectorAll(sel)];

  let sayTimer = 0;
  let tagsOn = false;

  /** 1234.5 -> "1.234,50 €" */
  function euro(value) {
    return value.toLocaleString("de-DE", { minimumFractionDigits: 2, maximumFractionDigits: 2 }) + " €";
  }

  /** The section title on a line that steps up; right is a count or an action. */
  function jog(title, right = "") {
    return `<div class="jog" data-v="D10"><h3>${title}</h3><i></i><span>${right}</span></div>`;
  }

  /** Running figures; leading zeros are dim, the unlit segments stand behind. */
  function ghost(text) {
    const lead = text.match(/^[0:]*(?=\d)/)[0];

    return `<span class="ghost" data-v="D8" data-g="${text.replace(/\d/g, "8")}"><em>${lead}</em>${text.slice(lead.length)}</span>`;
  }

  /** A short confirmation, optionally with a way back. */
  function say(text, undo) {
    const box = $("#say");
    box.innerHTML = `<span>${text}</span>${undo ? '<button class="btn btn-outline btn-sm">Rückgängig</button>' : ""}`;
    box.hidden = false;
    clearTimeout(sayTimer);
    sayTimer = setTimeout(() => { box.hidden = true; }, SAY_MS);

    if (undo) {
      $("button", box).onclick = () => { box.hidden = true; undo(); };
    }
  }

  /** Names each proposal at the first visible element that uses it. */
  function drawTags() {
    $$(".tag").forEach((tag) => tag.remove());

    if (!tagsOn) {
      return;
    }

    const seen = new Set();

    $$("[data-v]").forEach((el) => {
      const box = el.getBoundingClientRect();

      if (seen.has(el.dataset.v) || !el.checkVisibility()) {
        return;
      }

      seen.add(el.dataset.v);
      const tag = document.createElement("span");
      tag.className = "tag";
      tag.textContent = el.dataset.v;
      tag.style.left = `${Math.max(0, box.left + scrollX)}px`;
      tag.style.top = `${Math.max(0, box.top + scrollY - 10)}px`;
      document.body.append(tag);
    });
  }

  /** One setting from the bench: theme, ground, mark or tags. */
  function set(key, value) {
    if (key === "tags") {
      tagsOn = value === "on";
      drawTags();
      return;
    }

    root.dataset[key] = value;
  }

  /** Shows the screen named in the hash, else the first one; draw(name) fills it. */
  function screens(names, draw) {
    const show = () => {
      const asked = location.hash.slice(1);
      const name = names.includes(asked) ? asked : names[0];
      $$("[data-screen]").forEach((el) => { el.hidden = el.dataset.screen !== name; });
      $$("[data-go]").forEach((el) => {
        el.toggleAttribute("aria-current", false);

        if (el.dataset.go === name) {
          el.setAttribute("aria-current", "page");
        }
      });
      draw(name);
      scrollTo(0, 0);
      drawTags();
    };
    addEventListener("hashchange", show);
    document.addEventListener("click", (event) => {
      const link = event.target.closest("[data-go]");

      if (link) {
        location.hash = link.dataset.go;
      }
    });
    show();
  }

  /** How much of the curve runs through the label of a leader that leaves towards dir, up. */
  function covered(points, x, y, dir, up) {
    const near = x + dir * CHART.leader;
    const far = near + dir * CHART.label;
    const ky = y + up * CHART.leader;

    return points.filter((p) => (p.x - near) * (p.x - far) <= 0 && p.y > ky - CHART.textUp && p.y < ky + CHART.textDown).length;
  }

  /** The curve as close points, so a steep line between two values counts too. */
  function trace(points) {
    return points.slice(1).flatMap((end, i) => [0, 0.2, 0.4, 0.6, 0.8, 1].map((t) => ({
      x: points[i].x + (end.x - points[i].x) * t, y: points[i].y + (end.y - points[i].y) * t,
    })));
  }

  /** The way to leave that stays inside the chart and covers the least of the curve. */
  function freeSide(points, x, y, box) {
    const ways = [[1, -1], [-1, -1], [1, 1], [-1, 1]].filter(([dir, up]) => {
      const far = x + dir * (CHART.leader + CHART.label);
      const ky = y + up * CHART.leader;

      return far > CHART.left && far < box.width && ky > CHART.textUp && ky < box.height - CHART.bottom - CHART.textDown;
    });
    const cost = ([dir, up]) => covered(trace(points), x, y, dir, up);

    return ways.sort((a, b) => cost(a) - cost(b))[0] || [x > box.width / 2 ? -1 : 1, 1];
  }

  /** The leader: a point, a 45 degree step, the value on a line. */
  function leader(points, at, value, label, box) {
    const { x, y } = points[at];
    const [dir, up] = freeSide(points, x, y, box);
    const kx = x + dir * CHART.leader;
    const ky = y + up * CHART.leader;
    const mid = kx + dir * CHART.label / 2;

    return `<path d="M${x} ${y}L${kx} ${ky}h${dir * CHART.label}" fill="none" stroke="var(--cyan)" stroke-width="2"/>
      <rect x="${x - 4}" y="${y - 4}" width="8" height="8" fill="var(--cyan)"/>
      <text class="hot" x="${mid}" y="${ky - 6}" text-anchor="middle">${value}</text>
      <text x="${mid}" y="${ky + 16}" text-anchor="middle">${label}</text>`;
  }

  /** Grid lines with their values at 0, half and the top. */
  function grid(chart, yOf, width) {
    return [0, chart.max / 2, chart.max].map((v) =>
      `<path d="M${CHART.left} ${yOf(v)}H${width - CHART.right}" stroke="var(--bg2)"/>
       <text x="${CHART.left - 8}" y="${yOf(v) + 4}" text-anchor="end">${v.toLocaleString("de-DE")}</text>`).join("");
  }

  /** chart: {values, labels, max, unit, at}; at is the point that is read out. */
  function paintLine(svg, chart) {
    const width = svg.clientWidth;
    const height = svg.clientHeight;

    if (!width) {
      return;
    }

    const last = chart.values.length - 1;
    const xOf = (i) => CHART.left + (width - CHART.left - CHART.right) * i / last;
    const yOf = (v) => height - CHART.bottom - (height - CHART.bottom - CHART.top) * v / chart.max;
    const points = chart.values.map((v, i) => ({ x: xOf(i), y: yOf(v) }));
    const path = points.map((p, i) => `${i ? "L" : "M"}${p.x} ${p.y}`).join("");
    const value = `${chart.values[chart.at].toLocaleString("de-DE")} ${chart.unit}`;

    svg.innerHTML = `${grid(chart, yOf, width)}
      <text x="${CHART.left}" y="${height - 6}">${chart.labels[0]}</text>
      <text x="${width - CHART.right}" y="${height - 6}" text-anchor="end">${chart.labels[last]}</text>
      <path d="${path}" fill="none" stroke="var(--fg2)" stroke-width="2"/>
      ${leader(points, chart.at, value, chart.labels[chart.at], { width, height })}`;
  }

  /** Draws a line chart that follows the pointer and its box. */
  function line(svg, chart) {
    const last = chart.values.length - 1;
    const watch = new ResizeObserver(() => paintLine(svg, chart));
    watch.observe(svg);
    svg.onpointermove = (event) => {
      const box = svg.getBoundingClientRect();
      const part = (event.clientX - box.left - CHART.left) / (box.width - CHART.left - CHART.right);
      chart.at = Math.max(0, Math.min(last, Math.round(part * last)));
      paintLine(svg, chart);
    };
  }

  Object.entries(SETTINGS).forEach(([key, value]) => { root.dataset[key] ??= value; });
  addEventListener("message", (event) => {
    if (event.source === parent && event.data && event.data.look) {
      Object.entries(event.data.look).forEach(([key, value]) => set(key, value));
    }
  });
  addEventListener("resize", drawTags);
  addEventListener("load", () => {
    if (parent !== window) {
      parent.postMessage({ lookReady: true }, "*");
    }
  });

  return { $, $$, euro, jog, ghost, say, screens, line, drawTags };
})();

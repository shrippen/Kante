/* Kante v1 — transitions. build.sh appends this file to docs/v1/shrippen.js.
 * window.Kante.leave / enter   a row, toast or dialog goes or comes, its neighbours glide
 * window.Kante.wipe            a change of the whole page behind a 45 degree edge
 * Automatic: tab panels, the section marker in the nav, bars of a chart.
 * With reduced motion every change is there at once. */
(function () {
  var d = document, h = d.documentElement;
  var K = window.Kante = window.Kante || {};
  var LEAVE_MS = 160, GLIDE_MS = 240, wipes = 0;

  // From the theme that is on
  function easeOut() { return getComputedStyle(h).getPropertyValue('--ease-out').trim() || 'ease'; }

  function moving() { return h.classList.contains('motion'); }

  function onScreen(r) { return r.bottom > 0 && r.top < innerHeight; }

  function glide(el, dx, dy) {
    if (!dx && !dy) { return; }
    el.animate([{ transform: 'translate(' + dx + 'px,' + dy + 'px)' }, { transform: 'none' }], { duration: GLIDE_MS, easing: easeOut() });
  }

  function others(el) {
    return [].filter.call(el.parentNode ? el.parentNode.children : [], function (x) { return x !== el; });
  }

  // Takes the element out ('hide' sets hidden, else it is removed); what stood around it glides
  // from its old place. All places are read before and after, so it costs two layouts.
  function takeOut(el, how) {
    var rest = moving() ? others(el) : [];
    var was = rest.map(function (x) { return x.getBoundingClientRect(); });
    if (how === 'hide') { el.hidden = true; } else { el.remove(); }
    var now = rest.map(function (x) { return x.getBoundingClientRect(); });
    rest.forEach(function (x, i) {
      if (!onScreen(was[i]) && !onScreen(now[i])) { return; }
      glide(x, was[i].left - now[i].left, was[i].top - now[i].top);
    });
  }

  // leave(el)          a toast slides out to the right, anything else fades; then it is removed
  // leave(el, 'hide')  the same for what comes back, such as a .scrim with its dialog
  // Returns a promise that resolves once the element is out.
  K.leave = function (el, how) {
    if (!el) { return Promise.resolve(); }
    if (!moving() || !el.animate) { takeOut(el, how); return Promise.resolve(); }
    var end = el.classList.contains('toast') ? { opacity: 0, transform: 'translateX(60%)' } : { opacity: 0 };
    var out = el.animate([{}, end], { duration: LEAVE_MS, easing: 'ease-in', fill: 'forwards' });
    var gone = function () { takeOut(el, how); out.cancel(); };
    return out.finished.then(gone, gone);
  };

  // enter(el): call it right after inserting a row; the rows below make room, the new one fades in.
  K.enter = function (el) {
    if (!moving() || !el || !el.animate || !el.parentNode) { return; }
    var below = [], x = el;
    while ((x = x.nextElementSibling)) { below.push(x); }
    var top = el.getBoundingClientRect().top;
    var places = below.map(function (b) { return b.getBoundingClientRect(); });
    var step = below.length ? places[0].top - top : 0;
    below.forEach(function (b, i) { if (onScreen(places[i])) { glide(b, 0, -step); } });
    el.animate([{ opacity: 0 }, { opacity: 1 }], { duration: GLIDE_MS, easing: easeOut() });
  };

  // wipe(change): runs change (e.g. switches data-theme); the new look moves in behind the edge.
  K.wipe = function (change) {
    if (!moving() || !d.startViewTransition) { change(); return; }
    wipes += 1;
    h.classList.add('is-wiping');
    // A second wipe ends the first; the class stays until the last is through.
    var end = function () {
      wipes -= 1;
      if (!wipes) { h.classList.remove('is-wiping'); }
    };
    var turn = d.startViewTransition(change);
    turn.ready.catch(function () {}); // ended before it began: nothing to report
    turn.finished.then(end, end);
  };

})();

/* What the page does by itself: tab panels and the section marker. */
(function () {
  var d = document;
  var READ_LINE = '-40% 0px -59% 0px'; // the line across the window that says which section is read

  // A tab with aria-controls: its panel comes from the side the tab lies on.
  function initPanels() {
    d.addEventListener('click', function (e) {
      var tab = e.target.closest && e.target.closest('.tabs [role="tab"][aria-controls]');
      if (!tab) { return; }
      var all = [].slice.call(tab.closest('.tabs').querySelectorAll('[role="tab"]'));
      var from = all.findIndex(function (t) { return t.getAttribute('aria-selected') === 'true'; });
      var panel = d.getElementById(tab.getAttribute('aria-controls'));
      if (!panel || from < 0 || all[from] === tab) { return; }
      panel.removeAttribute('data-from');
      // One frame later the app has shown the panel, and an animation still running has ended.
      requestAnimationFrame(function () { panel.setAttribute('data-from', all.indexOf(tab) > from ? 'right' : 'left'); });
    }, true); // before shrippen.js marks the new tab
    d.addEventListener('animationend', function (e) {
      if (/^k-from-/.test(e.animationName)) { e.target.removeAttribute('data-from'); }
    });
  }

  // The yellow line in the nav glides to the section that is being read.
  function initSpy() {
    var box = d.querySelector('.nav .nav-links');
    if (!box || !('IntersectionObserver' in window) || !('ResizeObserver' in window)) { return; }
    var links = [].filter.call(box.querySelectorAll('a[href^="#"]'), function (a) { return a.hash.length > 1 && d.getElementById(a.hash.slice(1)); });
    if (!links.length) { return; }
    var ind = d.createElement('span'), cur = null, onLine = [];
    ind.className = 'nav-ind';
    ind.setAttribute('aria-hidden', 'true');
    box.appendChild(ind);
    var place = function () {
      if (!cur) { ind.style.opacity = 0; return; }
      ind.style.opacity = 1;
      ind.style.transform = 'translate(' + cur.offsetLeft + 'px,' + (cur.offsetTop + cur.offsetHeight) + 'px) scaleX(' + cur.offsetWidth + ')';
      // A menu wider than its row: bring the entry to its middle.
      box.scrollTo({ left: cur.offsetLeft - (box.clientWidth - cur.offsetWidth) / 2, behavior: d.documentElement.classList.contains('motion') ? 'smooth' : 'auto' });
    };
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        onLine = onLine.filter(function (s) { return s !== en.target; });
        if (en.isIntersecting) { onLine.push(en.target); }
      });
      // Two sections meet on the line: the one that came last is read, until it leaves again.
      var read = onLine[onLine.length - 1];
      cur = read ? links.find(function (a) { return a.hash.slice(1) === read.id; }) : null;
      links.forEach(function (a) {
        if (a === cur) { a.setAttribute('aria-current', 'location'); } else if (a.getAttribute('aria-current') === 'location') { a.removeAttribute('aria-current'); }
      });
      place();
    }, { rootMargin: READ_LINE });
    links.forEach(function (a) { io.observe(d.getElementById(a.hash.slice(1))); });
    // The language switch, a late font and the window change the widths.
    var ro = new ResizeObserver(place);
    ro.observe(box);
    links.forEach(function (a) { ro.observe(a); });
  }

  d.addEventListener('DOMContentLoaded', function () {
    initPanels();
    initSpy();
  });
})();

(function () {
  var d = document;

  // A chart in the page at load draws itself once in view; charts and data that come later stand at once.
  function initCharts() {
    if (!d.documentElement.classList.contains('motion')) { return; }
    // Drawn (or replaced meanwhile), it gives the marks back: what is put in later stands at once.
    var draw = function (svg) {
      svg.classList.add('is-in');
      var runs = svg.getAnimations ? svg.getAnimations({ subtree: true }) : [];
      Promise.allSettled(runs.map(function (a) { return a.finished; })).then(function () {
        svg.removeAttribute('data-entrance');
        svg.classList.remove('is-in');
      });
    };
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (!en.isIntersecting) { return; }
        io.unobserve(en.target);
        draw(en.target);
      });
    }, { rootMargin: '0px 0px -8% 0px' });
    [].forEach.call(d.querySelectorAll('svg.chart:not(.curve)'), function (svg) {
      [].forEach.call(svg.querySelectorAll('.bar'), function (b, i) { b.style.setProperty('--i', i % 12); });
      svg.setAttribute('data-entrance', '');
      io.observe(svg);
    });
  }

  d.addEventListener('DOMContentLoaded', initCharts);
})();

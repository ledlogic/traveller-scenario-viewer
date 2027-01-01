/* Scenario Library: sort keys (A-Z, Z-A, Y+, Y-) and filter knobs.
   Load on the index page after app.js. Pressing the lit key again
   returns to the viewer's own order (start date). Knob counts come from
   the --counts values in style.css, the same ones the equalizers show. */
(function () {
  'use strict';
  var grid = document.querySelector('.index-page .scenario-grid');
  var header = document.querySelector('.index-page .index-header');
  if (!grid || !header) return;

  var KEY = 'tv-index-sort';
  var original = Array.prototype.slice.call(grid.querySelectorAll('.scenario-card'));
  var items = original.map(function (card) {
    var title = card.querySelector('.card-title');
    var place = card.querySelector('.card-setting');
    // the year as displayed (Y1117 from style.css), otherwise "Imperial Year 1117" from meta.json
    var text = place ? window.getComputedStyle(place, '::after').content + ' ' + place.textContent : '';
    var m = text.match(/(?:\bY|Imperial Year )(\d{1,4})\b/);
    return { card: card, title: title ? title.textContent.trim() : '', year: m ? Number(m[1]) : null };
  });

  function byTitle(a, b) { return a.title.localeCompare(b.title, undefined, { sensitivity: 'base', numeric: true }); }
  function byYear(dir) {
    return function (a, b) {
      if (a.year === null || b.year === null) return (a.year === null) - (b.year === null) || byTitle(a, b); // no year: last
      return dir * (a.year - b.year) || byTitle(a, b);
    };
  }
  var MODES = [
    { id: 'az', label: 'A\u2192Z', name: 'Sort by title, A to Z', cmp: byTitle },
    { id: 'za', label: 'Z\u2192A', name: 'Sort by title, Z to A', cmp: function (a, b) { return byTitle(b, a); } },
    { id: 'y+', label: 'Y+', name: 'Sort by year, earliest first', cmp: byYear(1) },
    { id: 'y-', label: 'Y\u2212', name: 'Sort by year, latest first', cmp: byYear(-1) }
  ];

  var bar = document.createElement('div');
  bar.className = 'sort-keys';
  bar.setAttribute('role', 'group');
  bar.setAttribute('aria-label', 'Sort scenarios');
  var current = '';

  function apply(id) {
    var mode = MODES.filter(function (m) { return m.id === id; })[0];
    current = mode ? id : '';
    var order = mode ? items.slice().sort(mode.cmp).map(function (i) { return i.card; }) : original;
    order.forEach(function (card) { grid.appendChild(card); });
    MODES.forEach(function (m) { m.button.setAttribute('aria-pressed', String(m.id === current)); });
    try { localStorage.setItem(KEY, current); } catch (e) { /* storage blocked: sorting still works */ }
  }

  MODES.forEach(function (m) {
    var b = document.createElement('button');
    b.type = 'button';
    b.textContent = m.label;
    b.title = m.name;
    b.setAttribute('aria-label', m.name);
    b.addEventListener('click', function () { apply(current === m.id ? '' : m.id); });
    m.button = b;
    bar.appendChild(b);
  });
  header.insertBefore(bar, header.querySelector('.index-hint'));

  var saved = '';
  try { saved = localStorage.getItem(KEY) || ''; } catch (e) { /* ignore */ }
  apply(saved);

  // ── Filter knobs ──────────────────────────────────────────────
  var NAMES = ['Systems', 'Characters', 'NPCs', 'Ships', 'Locations'];
  var FKEY = 'tv-index-minimum';
  items.forEach(function (i) {
    var v = window.getComputedStyle(i.card).getPropertyValue('--counts').trim();
    i.counts = v ? v.split(/\s+/).map(Number) : null;
  });
  var counted = items.filter(function (i) { return i.counts; });
  if (!counted.length) return;

  var row = document.createElement('div');
  row.className = 'knob-row';
  row.setAttribute('role', 'group');
  row.setAttribute('aria-label', 'Filter scenarios');
  var tally = document.createElement('div');
  tally.className = 'knob-tally';
  tally.setAttribute('role', 'status');
  var reset = document.createElement('button');
  reset.type = 'button';
  reset.textContent = 'Reset';
  var empty = document.createElement('div');
  empty.className = 'rack-empty';
  empty.hidden = true;
  empty.textContent = 'No scenario matches these settings. Turn a knob down or press Reset.';
  grid.parentNode.insertBefore(empty, grid);

  var knobs = NAMES.map(function (name, n) {
    // an even scale from 0 to the next round number above the highest count
    var top = Math.max.apply(null, counted.map(function (i) { return i.counts[n]; }));
    var step = top <= 10 ? 2 : top <= 15 ? 3 : Math.ceil(top / 20) * 5;
    var max = Math.ceil(top / step) * step;
    var box = document.createElement('div');
    box.className = 'knob';
    var label = document.createElement('div');
    label.textContent = name;
    var dial = document.createElement('div');
    dial.className = 'knob-dial';
    dial.tabIndex = 0;
    dial.title = 'Drag up or down, or click the scale. Double-click to clear.';
    dial.setAttribute('role', 'slider');
    dial.setAttribute('aria-label', 'Fewest ' + name);
    dial.setAttribute('aria-valuemin', '0');
    dial.setAttribute('aria-valuemax', String(max));
    var value = document.createElement('div');
    value.className = 'knob-value';
    var face = document.createElement('div');
    face.className = 'knob-face';
    box.appendChild(label); box.appendChild(face); box.appendChild(value);
    row.appendChild(box);

    // ticks all the way round, longer and numbered at each step
    var nums = [];
    var fine = max > 20 ? 2 : 1;
    for (var t = 0; t <= max; t += 1) {
      var major = t % step === 0;
      if (!major && t % fine) continue;
      var deg = t / max * 270 - 135, rad = deg * Math.PI / 180;
      var tick = document.createElement('div');
      tick.className = 'knob-tick' + (major ? ' major' : '');
      tick.style.transform = 'rotate(' + deg + 'deg) translateY(-' + (major ? 35.5 : 34) + 'px)';
      face.appendChild(tick);
      if (!major) continue;
      var num = document.createElement('div');
      num.className = 'knob-num';
      num.setAttribute('aria-hidden', 'true');
      num.textContent = String(t);
      num.style.left = 53 + 46 * Math.sin(rad) + 'px';
      num.style.top = 49 - 45 * Math.cos(rad) + 'px';
      face.appendChild(num);
      nums.push({ at: t, el: num });
    }
    // clicking the scale, on a number or between two, turns the knob to that point
    face.addEventListener('click', function (e) {
      if (dial.contains(e.target)) return;
      var r = face.getBoundingClientRect();
      var a = Math.atan2(e.clientX - r.left - 53, -(e.clientY - r.top - 49)) * 180 / Math.PI;
      turn((a + 135) / 270 * max);
    });
    face.appendChild(dial);

    var k = { at: 0 };
    k.set = function (at) {
      at = Math.max(0, Math.min(max, Math.round(at) || 0));
      k.at = at;
      dial.style.setProperty('--turn', at / max * 270 + 'deg');
      nums.forEach(function (m) { m.el.classList.toggle('on', m.at === at); });
      value.textContent = at ? at + '+' : 'All';
      dial.setAttribute('aria-valuenow', String(at));
      dial.setAttribute('aria-valuetext', at ? at + ' or more' : 'All');
    };
    function turn(at) { var was = k.at; k.set(at); if (k.at !== was) filter(); }

    var from = null;
    dial.addEventListener('pointerdown', function (e) {
      if (e.button) return;
      e.preventDefault(); dial.focus({ preventScroll: true });
      dial.setPointerCapture(e.pointerId);
      from = { x: e.clientX, y: e.clientY, at: k.at };
    });
    dial.addEventListener('pointermove', function (e) {
      if (from) turn(from.at + ((e.clientX - from.x) - (e.clientY - from.y)) / 180 * max);
    });
    ['pointerup', 'pointercancel'].forEach(function (t) { dial.addEventListener(t, function () { from = null; }); });
    dial.addEventListener('dblclick', function () { turn(0); });
    dial.addEventListener('wheel', function (e) {
      if (document.activeElement !== dial) return; // the page still scrolls until the knob is picked
      e.preventDefault(); turn(k.at + (e.deltaY < 0 ? 1 : -1));
    }, { passive: false });
    dial.addEventListener('keydown', function (e) {
      var to = { ArrowUp: k.at + 1, ArrowRight: k.at + 1, ArrowDown: k.at - 1, ArrowLeft: k.at - 1, PageUp: k.at + step, PageDown: k.at - step, Home: 0, End: max }[e.key];
      if (to === undefined) return;
      e.preventDefault(); turn(to);
    });
    return k;
  });

  function filter() {
    var on = knobs.some(function (k) { return k.at > 0; });
    var shown = 0;
    items.forEach(function (i) {
      var ok = !on || (i.counts !== null && knobs.every(function (k, n) { return i.counts[n] >= k.at; }));
      i.card.hidden = !ok;
      if (ok) shown++;
    });
    tally.textContent = shown + ' of ' + items.length + ' scenarios';
    empty.hidden = shown > 0;
    reset.disabled = !on;
    try { sessionStorage.setItem(FKEY, knobs.map(function (k) { return k.at; }).join()); } catch (e) { /* ignore */ }
  }
  reset.addEventListener('click', function () { knobs.forEach(function (k) { k.set(0); }); filter(); });

  var side = document.createElement('div');
  side.className = 'knob-side';
  var key = document.createElement('div');
  key.className = 'sort-keys';
  key.appendChild(reset);
  side.appendChild(tally); side.appendChild(key);
  row.appendChild(side);
  header.appendChild(row);

  var was = [];
  try { was = (sessionStorage.getItem(FKEY) || '').split(','); } catch (e) { /* ignore */ }
  knobs.forEach(function (k, n) { k.set(Number(was[n]) || 0); });
  filter();
})();

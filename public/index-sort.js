/* Scenario Library: sort keys (A-Z, Z-A, Y+, Y-).
   Load on the index page after app.js. Pressing the lit key again
   returns to the viewer's own order (start date). */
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
})();

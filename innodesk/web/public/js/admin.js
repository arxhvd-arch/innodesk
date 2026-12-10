// InnoDesk staff portal: confirmations, mobile menu, live sessions refresh. (CSP: no inline JS.)
(function () {
  document.addEventListener('submit', function (e) {
    var msg = e.target.getAttribute('data-confirm');
    if (msg && !window.confirm(msg)) e.preventDefault();
  });

  var toggle = document.querySelector('[data-menu]');
  var side = document.querySelector('.side');
  if (toggle && side) toggle.addEventListener('click', function () { side.classList.toggle('open'); });

  document.querySelectorAll('[data-auto-submit]').forEach(function (el) {
    el.addEventListener('change', function () { el.form.submit(); });
  });

  // Live sessions: refresh every 15 s while the tab is visible.
  var live = document.querySelector('[data-live]');
  if (live) {
    var body = live.querySelector('tbody');
    var empty = live.querySelector('[data-live-empty]');
    var count = document.querySelector('[data-live-count]');
    var stamp = document.querySelector('[data-live-time]');
    var esc = function (s) { var d = document.createElement('div'); d.textContent = s == null ? '' : String(s); return d.innerHTML; };
    var refresh = function () {
      if (document.hidden) return;
      fetch(live.getAttribute('data-live'), { headers: { 'Accept': 'application/json' }, credentials: 'same-origin' })
        .then(function (r) { return r.ok ? r.json() : null; })
        .then(function (d) {
          if (!d) return;
          body.innerHTML = d.sessions.map(function (s) {
            return '<tr><td><a href="' + esc(s.url) + '"><b>' + esc(s.technician) + '</b></a></td>' +
              '<td>' + (s.customer ? esc(s.customer) + '<br>' : '') + '<span class="mono small muted">' + esc(s.peer_id) + '</span></td>' +
              '<td>' + esc(s.mode) + '</td><td><span class="badge ' + (s.connection === 'direct' ? 'green' : 'blue') + '">' + esc(s.connection) + '</span></td>' +
              '<td class="num">' + esc(s.since) + '</td><td class="num"><b>' + esc(s.duration) + '</b></td></tr>';
          }).join('');
          if (empty) empty.classList.toggle('hidden', d.sessions.length > 0);
          if (count) count.textContent = d.sessions.length;
          if (stamp) stamp.textContent = d.time;
        })
        .catch(function () {});
    };
    setInterval(refresh, 15000);
  }
})();

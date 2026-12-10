// InnoDesk website: mobile menu and download details (version, size, SHA-256) from the
// latest.json manifest the deploy step writes next to the files.
(function () {
  var toggle = document.querySelector('.menu-toggle');
  var nav = document.getElementById('nav');
  if (toggle && nav) {
    toggle.addEventListener('click', function () {
      var open = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
  }

  function fmtSize(bytes) {
    return (bytes / 1048576).toFixed(1) + ' MB';
  }

  document.querySelectorAll('[data-manifest]').forEach(function (box) {
    fetch(box.getAttribute('data-manifest'), { cache: 'no-store' })
      .then(function (r) { return r.ok ? r.json() : null; })
      .then(function (m) {
        if (!m || !m.files) return;
        box.querySelectorAll('[data-meta]').forEach(function (dl) {
          var f = m.files[dl.getAttribute('data-meta')];
          if (!f) return;
          var set = function (k, v) {
            var el = dl.querySelector('[data-k="' + k + '"]');
            if (el) el.textContent = v;
          };
          set('version', m.version + (m.environment === 'production' ? '' : ' (' + m.environment + ')'));
          set('size', fmtSize(f.size));
          set('built', m.built);
          set('sha256', f.sha256);
        });
        box.querySelectorAll('[data-file]').forEach(function (a) {
          var f = m.files[a.getAttribute('data-file')];
          if (f && f.url) a.setAttribute('href', f.url);
        });
      })
      .catch(function () { /* links still work without details */ });
  });
})();

// InnoDesk website: mobile menu, dropdown menus (click/keyboard), product tabs.
(function () {
  var toggle = document.querySelector('.menu-toggle');
  var nav = document.getElementById('nav');
  if (toggle && nav) {
    toggle.addEventListener('click', function () {
      var open = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
  }

  document.querySelectorAll('.nav-item.has-menu > .nav-link').forEach(function (btn) {
    btn.addEventListener('click', function (e) {
      e.preventDefault();
      var item = btn.parentElement;
      var open = !item.classList.contains('open');
      document.querySelectorAll('.nav-item.open').forEach(function (o) {
        o.classList.remove('open');
        o.querySelector('.nav-link').setAttribute('aria-expanded', 'false');
      });
      item.classList.toggle('open', open);
      btn.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
  });
  document.addEventListener('click', function (e) {
    if (!e.target.closest('.nav-item')) {
      document.querySelectorAll('.nav-item.open').forEach(function (o) { o.classList.remove('open'); });
    }
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') {
      document.querySelectorAll('.nav-item.open').forEach(function (o) { o.classList.remove('open'); });
    }
  });

  document.querySelectorAll('[data-tabs]').forEach(function (root) {
    var tabs = root.querySelectorAll('[role="tab"]');
    tabs.forEach(function (tab, i) {
      tab.addEventListener('click', function () { select(i); });
      tab.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowRight') { select((i + 1) % tabs.length); tabs[(i + 1) % tabs.length].focus(); }
        if (e.key === 'ArrowLeft') { var j = (i - 1 + tabs.length) % tabs.length; select(j); tabs[j].focus(); }
      });
    });
    function select(idx) {
      tabs.forEach(function (t, k) {
        var on = k === idx;
        t.classList.toggle('active', on);
        t.setAttribute('aria-selected', on ? 'true' : 'false');
        t.tabIndex = on ? 0 : -1;
        document.getElementById(t.getAttribute('aria-controls')).hidden = !on;
      });
    }
  });
})();

// Download feedback: show that the download started (it can be slow on some connections).
(function () {
  document.querySelectorAll('a[data-dl-size]').forEach(function (a) {
    a.addEventListener('click', function () {
      var box = a.parentElement.querySelector('.dl-status');
      if (!box) box = a.closest('.dl-option') && a.closest('.dl-option').querySelector('.dl-status');
      if (!box) return;
      box.hidden = false;
      var msg = box.querySelector('[data-dl-msg]');
      if (msg) msg.textContent = (a.getAttribute('data-dl-name') || 'InnoDesk Quick Support') + ', ' + a.getAttribute('data-dl-size') + '.';
      a.classList.add('is-started');
      a.lastChild.textContent = ' Downloading…';
    });
  });
})();

// Download page: an iPad reports a Mac user agent. Treat a touch "Mac" as a tablet: explain that
// Quick Support runs on the computer that needs help, and do not push the Mac download.
(function () {
  var main = document.querySelector('.dl-main[data-platform="mac"]');
  if (!main || !(navigator.maxTouchPoints > 1)) return;
  var phone = main.querySelector('.dl-phone');
  if (phone) phone.hidden = false;
  main.querySelectorAll('.dl-option.is-main').forEach(function (o) {
    o.classList.replace('is-main', 'is-alt');
    var b = o.querySelector('.btn');
    if (b) { b.classList.remove('btn-primary', 'btn-xl'); b.classList.add('btn-outline', 'btn-lg'); }
  });
  var other = main.querySelector('.dl-other');
  if (other) other.hidden = true;
})();

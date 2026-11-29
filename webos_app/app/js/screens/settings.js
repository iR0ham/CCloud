/* Settings: appearance, font scale, playback, content hiding, data management. */
(function () {
  CC.screens.settings = {
    render: function (container) {
      var s = CC.settings.all();
      container.innerHTML =
        CC.ui.pageHead('تنظیمات', 'شخصی‌سازی CCloud') +
        '<div class="settings">' +
          section('ظاهر',
            chipRow('حالت ظاهر', 'appearance', CC.settings.appearanceOptions, s.appearance) +
            stepperRow('اندازهٔ قلم', 'fontScale', s.fontScale)) +
          section('پخش',
            chipRow('کیفیت ترجیحی', 'preferredQuality', CC.settings.qualityOptions, s.preferredQuality) +
            toggleRow('پخش خودکار بهترین کیفیت', 'autoPlayBest', s.autoPlayBest) +
            toggleRow('پخش خودکار قسمت بعدی', 'autoPlayNextEpisode', s.autoPlayNextEpisode)) +
          section('نمایش محتوا',
            toggleRow('پنهان‌سازی محتوای منطقه‌ای', 'hideRegionalOrigins', s.hideRegionalOrigins, 'فیلم‌ها و سریال‌های کشورهای منطقه و ژانرهای مرتبط را در فیدها نشان نده.') +
            toggleRow('پنهان‌سازی انیمه', 'hideAnime', s.hideAnime, 'انیمه‌های ژاپنی را در فیدها نشان نده.') +
            // Title and subtitle are the Flutter tile's own strings (`settings_screen.dart:235-237`), so a
            // rewording cannot leave the two ports describing the same switch in different words.
            toggleRow('فهرست چندمنبعی شبکه‌های زنده', 'liveMultiSource', s.liveMultiSource, 'شبکه‌های پلی‌لیست‌های ذخیره‌شده هم به فهرست افزوده می‌شوند؛ فقط در صفحهٔ تلویزیون زنده و فقط برای ایران. خاموش‌کردن فقط نمایش فهرست را عوض می‌کند و پلی‌لیست‌ها، شبکه‌ها یا منبع‌های ذخیره‌شده را پاک نمی‌کند')) +
          section('داده‌ها',
            actionRow('پاک‌کردن علاقه‌مندی‌ها', 'clear-fav', CC.faDigits(CC.favorites.count()) + ' مورد') +
            actionRow('پاک‌کردن تاریخچه', 'clear-hist', CC.faDigits(CC.history.entries().length) + ' مورد') +
            actionRow('بازنشانی تنظیمات', 'reset', 'بازگشت به پیش‌فرض')) +
          section('درباره',
            '<div class="about-row"><span>نسخه</span><span class="about-val">' + versionLabel() + '</span></div>' +
            '<div class="about-row"><span>میزبان فعال</span><span class="about-val" id="about-host">' + CC.esc(CC.api.activeHost) + '</span></div>' +
            '<p class="about-note">پورت غیررسمی CCloud برای تلویزیون‌های LG webOS. همان کاتالوگ و منابع نسخهٔ اندروید.</p>') +
        '</div>';

      // chips
      Array.prototype.forEach.call(container.querySelectorAll('[data-chipset]'), function (group) {
        var key = group.getAttribute('data-chipset');
        Array.prototype.forEach.call(group.querySelectorAll('[data-val]'), function (chip) {
          chip.addEventListener('click', function () {
            CC.settings.set(key, chip.getAttribute('data-val'));
            CC.ui.toastWriteFault();
            // The active class follows the stored value, not the click: on a device that refused the write the
            // store rolled back, and re-reading is what puts the chip back where storage still is.
            var stored = String(CC.settings.get(key));
            Array.prototype.forEach.call(group.querySelectorAll('[data-val]'), function (c) {
              c.classList.toggle('is-active', c.getAttribute('data-val') === stored);
            });
          });
        });
      });

      // toggles
      Array.prototype.forEach.call(container.querySelectorAll('[data-toggle]'), function (row) {
        var key = row.getAttribute('data-toggle');
        row.addEventListener('click', function () {
          CC.settings.set(key, !CC.settings.get(key));
          CC.ui.toastWriteFault();
          // Re-read rather than reuse the clicked value: a refused write rolled the store back, and the pill
          // and its label have to describe the setting the device actually holds.
          var on = !!CC.settings.get(key);
          row.classList.toggle('is-on', on);
          row.querySelector('.toggle-state').textContent = on ? 'روشن' : 'خاموش';
        });
      });

      // font scale stepper
      var fsVal = container.querySelector('[data-fs-val]');
      function setFs(v) {
        v = Math.round(CC.clamp(v, 0.85, 1.3) * 100) / 100;
        CC.settings.set('fontScale', v);
        CC.ui.toastWriteFault();
        // The stepper prints the stored scale; `CC.applyAppearance` has already put the same number in
        // --font-scale, so a refused step leaves both the text and the CSS variable where storage is.
        if (fsVal) fsVal.textContent = CC.faDigits(Math.round(CC.settings.get('fontScale') * 100)) + '٪';
      }
      var minus = container.querySelector('[data-fs-minus]');
      var plus = container.querySelector('[data-fs-plus]');
      if (minus) minus.addEventListener('click', function () { setFs(CC.settings.get('fontScale') - 0.05); });
      if (plus) plus.addEventListener('click', function () { setFs(CC.settings.get('fontScale') + 0.05); });

      // actions. Each one announces success only when the device proved the write; `CC.ui.toastWriteFault`
      // carries the refusal instead, and the counts below are re-read from the stores, which hold what storage
      // holds after a rollback.
      bind(container, 'clear-fav', function () { CC.favorites.clear(); if (!CC.ui.toastWriteFault()) CC.ui.toast('علاقه‌مندی‌ها پاک شد'); refreshCounts(); });
      bind(container, 'clear-hist', function () { CC.history.clear(); if (!CC.ui.toastWriteFault()) CC.ui.toast('تاریخچه پاک شد'); refreshCounts(); });
      bind(container, 'reset', function () { CC.settings.reset(); if (!CC.ui.toastWriteFault()) CC.ui.toast('تنظیمات بازنشانی شد'); CC.nav.replace('settings'); });

      function refreshCounts() {
        var f = container.querySelector('[data-count="clear-fav"]'); if (f) f.textContent = CC.faDigits(CC.favorites.count()) + ' مورد';
        var h = container.querySelector('[data-count="clear-hist"]'); if (h) h.textContent = CC.faDigits(CC.history.entries().length) + ' مورد';
      }
    },
    focusFirst: function (container) { CC.focus.first(container); }
  };

  // Version and build come from js/version.js, generated from version.json by
  // scripts/version.py. webOS metadata (appinfo.json, package.json) carries no
  // separate build field, so the build number reaches the UI through here.
  function versionLabel() {
    var version = window.CCLOUD_VERSION ? CC.faDigits(window.CCLOUD_VERSION) : '—';
    var build = window.CCLOUD_BUILD ? CC.faDigits(window.CCLOUD_BUILD) : '';
    return version + (build ? ' (' + build + ')' : '') + ' · webOS';
  }
  function bind(scope, action, fn) {
    var el = scope.querySelector('[data-action="' + action + '"]');
    if (el) el.addEventListener('click', fn);
  }
  function section(title, inner) {
    return '<section class="settings-section"><h2 class="section-title">' + CC.esc(title) + '</h2>' + inner + '</section>';
  }
  function chipRow(label, key, options, active) {
    return '<div class="setting-row setting-row-stack"><span class="setting-label">' + CC.esc(label) + '</span>' +
      '<div class="chips" data-chipset="' + key + '">' + options.map(function (o) {
        return '<button class="chip focusable' + (String(o.key) === String(active) ? ' is-active' : '') + '" data-val="' + CC.esc(o.key) + '" type="button">' + CC.esc(o.title) + '</button>';
      }).join('') + '</div></div>';
  }
  function toggleRow(label, key, on, hint) {
    return '<button class="setting-row setting-toggle focusable' + (on ? ' is-on' : '') + '" data-toggle="' + key + '" type="button">' +
      '<span class="setting-text"><span class="setting-label">' + CC.esc(label) + '</span>' +
        (hint ? '<span class="setting-hint">' + CC.esc(hint) + '</span>' : '') + '</span>' +
      '<span class="toggle-pill"><i></i></span><span class="toggle-state">' + (on ? 'روشن' : 'خاموش') + '</span></button>';
  }
  function stepperRow(label, key, value) {
    return '<div class="setting-row"><span class="setting-label">' + CC.esc(label) + '</span>' +
      '<span class="stepper">' +
        '<button class="step-btn focusable" data-fs-minus type="button" aria-label="کوچک‌تر">−</button>' +
        '<span class="step-val" data-fs-val>' + CC.faDigits(Math.round(value * 100)) + '٪' + '</span>' +
        '<button class="step-btn focusable" data-fs-plus type="button" aria-label="بزرگ‌تر">+</button>' +
      '</span></div>';
  }
  function actionRow(label, action, count) {
    return '<button class="setting-row setting-action focusable" data-action="' + action + '" type="button">' +
      '<span class="setting-label">' + CC.esc(label) + '</span>' +
      '<span class="setting-count" data-count="' + action + '">' + CC.esc(count) + '</span></button>';
  }
})();
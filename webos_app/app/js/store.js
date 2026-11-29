/* Persistent settings, favorites and watch history (localStorage). */
(function () {
  function listeners() {
    var fns = [];
    return {
      add: function (fn) { fns.push(fn); },
      fire: function () { fns.forEach(function (fn) { try { fn(); } catch (e) {} }); }
    };
  }

  // ---- write verdicts ----
  // `CC.store.set` reports whether the bytes landed, and these three stores are the only writers that mutate
  // in-memory state before asking, so the answer needs somewhere to live. The recorder describes only the most
  // recent write attempt: a screen that acts, checks and toasts can therefore never re-show an older failure,
  // and a reader cannot mistake "no attempt yet" for "everything saved".
  var MESSAGE_WRITE_FAILED = 'این تغییر روی دستگاه ذخیره نشد؛ مقادیر به حالت قبل برگشتند';
  var lastWrite = null;

  function persist(key, value) {
    var landed = CC.store.set(key, value) === true;
    lastWrite = { key: key, landed: landed };
    return landed;
  }

  CC.writes = {
    message: MESSAGE_WRITE_FAILED,
    last: function () { return lastWrite ? { key: lastWrite.key, landed: lastWrite.landed } : null; },
    failed: function () { return lastWrite !== null && lastWrite.landed === false; }
  };

  // ---- settings ----
  var DEFAULTS = {
    appearance: 'dark', fontScale: 1.0, preferredQuality: 'auto',
    autoPlayBest: true, autoPlayNextEpisode: true,
    hideRegionalOrigins: false, hideAnime: false,
    // Multi-source live rows (task #66): on by default, the owner ratifying that webOS default on 2026-11-29 as the
    // parity reading of the owner-approved Flutter default (§31). `screens/live.js:97` repeats it at the read with
    // `!== false`, so an explicit off still wins; reversing it is one line: `false` below, which `reset` restores.
    liveMultiSource: true
  };
  var settings = Object.assign({}, DEFAULTS, CC.store.get('settings', {}));
  settings.fontScale = CC.clamp(Number(settings.fontScale) || 1, 0.85, 1.3);
  var settingsChanged = listeners();

  CC.settings = {
    qualityOptions: [
      { key: 'auto', title: 'خودکار (بهترین)' },
      { key: '1080', title: '۱۰۸۰p' },
      { key: '720', title: '۷۲۰p' },
      { key: '480', title: '۴۸۰p' }
    ],
    appearanceOptions: [
      { key: 'system', title: 'هماهنگ با سیستم' },
      { key: 'dark', title: 'تیره' },
      { key: 'light', title: 'روشن' }
    ],
    get: function (k) { return settings[k]; },
    all: function () { return Object.assign({}, settings); },
    // Both writers answer with whether the device recorded the change, and both undo their own edit when it
    // did not: re-applying the appearance after the rollback is what keeps the theme attribute and the
    // --font-scale variable describing the value that is actually stored rather than the one that was refused.
    set: function (k, v) {
      if (k === 'fontScale') v = CC.clamp(Number(v) || 1, 0.85, 1.3);
      var had = Object.prototype.hasOwnProperty.call(settings, k);
      var prev = settings[k];
      settings[k] = v;
      if (!persist('settings', settings)) {
        if (had) settings[k] = prev; else delete settings[k];
        CC.applyAppearance();
        return false;
      }
      CC.applyAppearance(); settingsChanged.fire();
      return true;
    },
    reset: function () {
      var prev = Object.assign({}, settings);
      settings = Object.assign({}, DEFAULTS);
      if (!persist('settings', settings)) {
        settings = prev; CC.applyAppearance();
        return false;
      }
      CC.applyAppearance(); settingsChanged.fire();
      return true;
    },
    onChange: function (fn) { settingsChanged.add(fn); }
  };

  CC.applyAppearance = function () {
    var mode = settings.appearance;
    if (mode === 'system') {
      mode = (window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches) ? 'light' : 'dark';
    }
    document.documentElement.setAttribute('data-theme', mode === 'light' ? 'light' : 'dark');
    document.documentElement.style.setProperty('--font-scale', String(settings.fontScale));
  };

  // ---- favorites ----
  var favEntries = (CC.store.get('favorites', []) || []).filter(function (e) { return e && e.item; });
  var favChanged = listeners();
  function sameItem(a, b) { return a.id === b.id && !!a.isSeries === !!b.isSeries; }

  // Every favourites mutation goes through here with a *candidate* array, never by editing the live one first.
  // The candidate becomes the store's state only when the device proves it holds those bytes; a refusal leaves
  // the array that was already there, fires no listener, and records the fault, so no screen can show a
  // decision the TV lost. Nothing here deletes another key to make room.
  function commitFav(next) {
    if (!persist('favorites', next)) return false;
    favEntries = next; favChanged.fire();
    return true;
  }

  CC.favorites = {
    entries: function () { return favEntries.slice(); },
    movies: function () { return favEntries.filter(function (e) { return !e.item.isSeries; }); },
    series: function () { return favEntries.filter(function (e) { return e.item.isSeries; }); },
    count: function () { return favEntries.length; },
    isFavorite: function (item) { return favEntries.some(function (e) { return sameItem(e.item, item); }); },
    // Answers «is it a favourite now?» rather than «did I add it», which is what the caller has to render and
    // what stays true on a device that refused the write: the rollback leaves the item in its prior state, so
    // the label and the history of the row agree with storage. Callers that speak of success must ask
    // `CC.writes.failed()` first - see `CC.ui.toastWriteFault`.
    toggle: function (item) {
      var idx = -1;
      for (var i = 0; i < favEntries.length; i++) if (sameItem(favEntries[i].item, item)) { idx = i; break; }
      var next = favEntries.slice();
      if (idx < 0) next.unshift({ item: item, addedAt: new Date().toISOString() });
      else next.splice(idx, 1);
      commitFav(next);
      return CC.favorites.isFavorite(item);
    },
    remove: function (item) {
      return commitFav(favEntries.filter(function (e) { return !sameItem(e.item, item); }));
    },
    clear: function () { return commitFav([]); },
    onChange: function (fn) { favChanged.add(fn); }
  };

  // ---- history ----
  var histEntries = (CC.store.get('history', []) || []).filter(function (e) { return e && e.item; });
  histEntries.forEach(function (e) { if (!Array.isArray(e.episodes)) e.episodes = []; });
  histEntries.sort(function (a, b) { return new Date(b.lastWatchedAt) - new Date(a.lastWatchedAt); });
  var histChanged = listeners();
  var MAX = 80;

  // The entry and its episode rows are copied before they are stamped. The favourites contract is only honest
  // if `record` never edits the object the previous stored document describes, because after a refused write
  // that object is still what `entryFor` has to report.
  function cloneEntry(e) {
    var copy = Object.assign({}, e);
    copy.episodes = (e.episodes || []).map(function (ep) { return Object.assign({}, ep); });
    return copy;
  }

  // Same candidate-array rule as `commitFav` above: storage first, then memory, then the listeners.
  function commitHist(next) {
    if (!persist('history', next)) return false;
    histEntries = next; histChanged.fire();
    return true;
  }

  CC.history = {
    entries: function () { return histEntries.slice(); },
    // Returns whether the device recorded the watch. The player calls this on every progress tick
    // (`player.js:205`), so the answer is for the store's own honesty rather than for a toast: a tick the TV
    // refused simply never shows, instead of showing until the next launch and then vanishing.
    record: function (item, opt) {
      opt = opt || {};
      if (!item || item.id === 0) return false;
      var now = new Date().toISOString();
      var idx = -1;
      for (var i = 0; i < histEntries.length; i++) if (sameItem(histEntries[i].item, item)) { idx = i; break; }
      var next = histEntries.slice();
      var entry;
      if (idx >= 0) {
        entry = cloneEntry(next[idx]);
        entry.lastWatchedAt = now;
        if (typeof opt.progress === 'number') entry.progress = CC.clamp(opt.progress, 0, 1);
        if (item.isSeries && opt.episodeId != null) {
          var ep = null;
          for (var j = 0; j < entry.episodes.length; j++) if (entry.episodes[j].id === opt.episodeId) { ep = entry.episodes[j]; break; }
          if (ep) {
            if (opt.seasonTitle != null) ep.seasonTitle = opt.seasonTitle;
            if (opt.episodeLabel != null) ep.label = opt.episodeLabel;
            ep.watchedAt = now;
            if (typeof opt.progress === 'number') ep.progress = CC.clamp(opt.progress, 0, 1);
          } else {
            entry.episodes.push({
              id: opt.episodeId, seasonTitle: opt.seasonTitle || '', label: opt.episodeLabel || '',
              watchedAt: now, progress: typeof opt.progress === 'number' ? CC.clamp(opt.progress, 0, 1) : 0
            });
          }
        }
        next.splice(idx, 1);
        next.unshift(entry);
      } else {
        entry = {
          item: item, lastWatchedAt: now,
          progress: typeof opt.progress === 'number' ? CC.clamp(opt.progress, 0, 1) : 0,
          episodes: (item.isSeries && opt.episodeId != null) ? [{
            id: opt.episodeId, seasonTitle: opt.seasonTitle || '', label: opt.episodeLabel || '',
            watchedAt: now, progress: typeof opt.progress === 'number' ? CC.clamp(opt.progress, 0, 1) : 0
          }] : []
        };
        next.unshift(entry);
      }
      if (next.length > MAX) next.length = MAX;
      return commitHist(next);
    },
    entryFor: function (item) {
      for (var i = 0; i < histEntries.length; i++) if (sameItem(histEntries[i].item, item)) return histEntries[i];
      return null;
    },
    watchedEpisodeIds: function (seriesId) {
      for (var i = 0; i < histEntries.length; i++) {
        var e = histEntries[i];
        if (e.item.isSeries && e.item.id === seriesId) return e.episodes.map(function (ep) { return ep.id; });
      }
      return [];
    },
    remove: function (item) {
      return commitHist(histEntries.filter(function (e) { return !sameItem(e.item, item); }));
    },
    clear: function () { return commitHist([]); },
    onChange: function (fn) { histChanged.add(fn); }
  };
})();
/* Shared helpers + global namespace. Plain ES2017 (webOS 4+ / Chromium 68). */
window.CC = window.CC || {};

(function () {
  var FA = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

  CC.faDigits = function (value) {
    return String(value).replace(/[0-9]/g, function (d) { return FA[+d]; });
  };

  CC.esc = function (s) {
    if (s === null || s === undefined) return '';
    return String(s)
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  };

  CC.clamp = function (v, lo, hi) { return v < lo ? lo : (v > hi ? hi : v); };

  CC.fmtTime = function (sec) {
    if (!isFinite(sec) || sec < 0) sec = 0;
    sec = Math.floor(sec);
    var h = Math.floor(sec / 3600);
    var m = Math.floor((sec % 3600) / 60);
    var s = sec % 60;
    var mm = (m < 10 && h > 0 ? '0' : '') + m;
    var ss = (s < 10 ? '0' : '') + s;
    return CC.faDigits(h > 0 ? h + ':' + mm + ':' + ss : m + ':' + ss);
  };

  CC.debounce = function (fn, ms) {
    var t = null;
    return function () {
      var args = arguments, self = this;
      if (t) clearTimeout(t);
      t = setTimeout(function () { t = null; fn.apply(self, args); }, ms);
    };
  };

  // ---- persistent storage (localStorage; survives app relaunch on webOS) ----
  var PREFIX = 'ccloud.';
  CC.store = {
    get: function (key, fallback) {
      try {
        var raw = localStorage.getItem(PREFIX + key);
        if (raw === null) return fallback;
        return JSON.parse(raw);
      } catch (e) { return fallback; }
    },
    set: function (key, value) {
      // The seam reports whether the document is provably in storage afterwards, because `setItem` returning
      // without an exception is not that proof: a full device throws (`QuotaExceededError`), and a device that
      // accepts the call can still hold different bytes. Callers that persist a user's decision have to be able
      // to tell the difference between "recorded" and "not recorded", so this returns true only when a read-back
      // gives exactly what it sent, and false for every other outcome - including a value it cannot serialise.
      // A false is non-destructive by construction: nothing here deletes the key that was already stored, and
      // nothing here evicts another key to make room.
      //
      // "Cannot serialise" has two shapes, and only one of them throws. `JSON.stringify` raises for a cyclic
      // value, but for a value with no JSON form at all - `undefined`, a bare function, a symbol - it *returns*
      // `undefined`. Passing that on would break the promise above: `setItem` coerces its argument to a string,
      // so the call stores the four characters "undefined" over whatever document was there, and the read-back
      // then correctly reports false. The seam would both deny the write and destroy the data. So a non-string
      // result is refused here, before any write is attempted, which is the only way this function can be
      // non-destructive for that input.
      var text;
      try { text = JSON.stringify(value); } catch (e) { return false; }
      if (typeof text !== 'string') return false;
      try { localStorage.setItem(PREFIX + key, text); } catch (e) { return false; }
      try { return localStorage.getItem(PREFIX + key) === text; } catch (e) { return false; }
    },
    remove: function (key) {
      try { localStorage.removeItem(PREFIX + key); } catch (e) {}
    },
    // Raw presence: does storage hold anything under the prefixed key, whatever the bytes are? `get` cannot
    // answer this because a parse failure and an absent key both come back as the fallback, and a caller that
    // has to protect a document it cannot read needs the difference. Keeping the question here means the
    // `ccloud.` prefix and the storage handle still live in this one file.
    has: function (key) {
      try { return localStorage.getItem(PREFIX + key) !== null; } catch (e) { return false; }
    }
  };

  CC.normalizeSearch = function (raw) {
    var text = String(raw || '')
      .replace(/\u064A/g, '\u06CC').replace(/\u0643/g, '\u06A9')
      .replace(/\u200E/g, '').replace(/\u200F/g, '')
      .replace(/[\/\\]/g, ' ').replace(/\u0000/g, '');
    text = text.split(/\s+/).filter(function (e) { return e.length; }).join(' ');
    return text.length > 120 ? text.substring(0, 120) : text;
  };

  CC.uid = function () { return Date.now().toString(36) + Math.random().toString(36).slice(2, 7); };

  // True when running inside a packaged webOS app (vs. desktop browser dev).
  CC.isWebOS = function () {
    return !!(window.webOS && window.webOS.service) ||
      /Web0S|webOS|WebAppManager/i.test(navigator.userAgent) ||
      window.location.protocol === 'file:';
  };
})();
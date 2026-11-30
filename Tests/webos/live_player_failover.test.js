/* Task #94 P2 acceptance: the webOS player fails over across the row's own address ladder.
 *
 * §49.2 recorded the gap this slice closes: the composer joined every address into `row.streams`, `screens/live.js:74`
 * handed the player the single `primaryStream`, and `player.js` had no reader for the list at all — so a dead primary
 * was a dead channel while the row was holding working alternates, and the failure overlay's retry reloaded exactly the
 * dead address that had just failed. P1 landed the ordering rule (`live_attempt_order.test.js`); this suite lands the
 * consumer, in the shape the leader closed on 2026-11-29: `player.js` derives the ladder itself through
 * `CC.liveSourceComposer.attemptOrderOf(ch.streams, ch.primaryStream)`, so no screen changed and the composer file
 * stayed byte-stable.
 *
 * What is real here and what is not. The module stack is booted exactly as `live_attempt_order.test.js:96-125` boots
 * it — the same `MODULES` in `index.html` order (`webos_app/app/index.html:16`, `:29-36`, `:40`), so the ladder is
 * exercised on the shipping `player.js` against the shipping `attemptOrderOf`, on a `CC` namespace the modules built
 * themselves. The seam that is doubled is the host: a fake `document` whose `innerHTML` is parsed into a queryable
 * tree (a tokenizer, not a browser), a video element that records `src`/`load`/`play`/`pause` and lets a case fire
 * media events, and `setTimeout`/`clearTimeout`/`Date.now` replaced by recording doubles so that no real timer and no
 * wall clock is anywhere in the path. `CC.ui`, `CC.history`, `CC.focus`, `CC.settings` and `CC.preferredSource` are
 * doubles too: they belong to modules this slice does not touch, and installing them after boot keeps boot order
 * honest. So the claim is logic-level. Nothing here is a TV — no webOS device, emulator or browser is involved, no
 * playback is proven, and the hardware pipeline's behaviour on a real stream is precisely what stays NOT VERIFIED.
 *
 * Style is not re-probed here on purpose. `language_ceiling.test.js` walks `webos_app/app/js` and already owns the
 * Chromium-68 and host-API gate for this file, comment-stripped; re-implementing that tokenizer in a second suite
 * would pin the comments rather than the code. What case 12 pins instead is the contract: one namespaced call to the
 * helper, no clock, no timer, no health or preference substrate, and no write into `P.sources`.
 *
 * Falsifiability, per case, argued from source (the GitHub-only mandate means no mutation run happens here):
 *  * 1-5: drop the ladder and the player answers with one address, an overlay mid-pass, and a retry that reloads the
 *    address that just failed;
 *  * 2, 4: show the overlay before advancing and case 2 finds `show` on the failure box mid-pass;
 *  * 4: touch the copy at all and case 4 fails on a byte comparison of the whole block;
 *  * 1, 3, 7: resolve the anchor outside the helper, or skip its dedupe, and the pinned sequence changes;
 *  * 6: change the no-ladder fallback, or let the ladder into `P.sources`, and case 6 or case 10 changes shape;
 *  * 7: keep the old queue across a channel change and an address of the previous row comes back;
 *  * 8, 9: widen or remove the generation guard and case 8 fails in one direction (a stale event drives the current
 *    row) while case 2 or case 8 fails in the other (a current event stops advancing);
 *  * 9: leak the controls timer past teardown and a second pending timer is found;
 *  * 11: interpolate an address into any string the host could show, including a toast, and the walk catches it;
 *  * 12: reach for a watchdog, a clock or a health input, or reimplement the rule, and the pinned region fails;
 *  * 13: delete either `P.currentSource === source` identity guard and the superseded arm writes its position into
 *    the row that is loaded now, which the positive control in the same case proves is a reachable write.
 */
'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const ROOT = path.resolve(__dirname, '../..');
const JS_DIR = path.join(ROOT, 'webos_app', 'app', 'js');

// `util.js` is first and `player.js` last, matching the device's own script order; the seven between are the modules
// `live_source_composer.js` resolves through at boot.
const MODULES = [
  'util.js',
  'playlist_contracts.js',
  'playlist_parser.js',
  'channel_identity.js',
  'unified_catalog.js',
  'builtin_catalog_adapter.js',
  'live_catalog_store.js',
  'live_source_composer.js',
  'player.js'
];

// The eighteen globals `live_attempt_order.test.js:58-77` seals, plus the three the player reaches for that its
// modules never did: `document` for the overlay, and the timer and clock handles the controls hide on. Sealing them is
// what makes the timer assertions in case 9 measurable instead of racy.
const SEALED_GLOBALS = [
  'window',
  'localStorage',
  'sessionStorage',
  'indexedDB',
  'document',
  'navigator',
  'location',
  'fetch',
  'XMLHttpRequest',
  'WebSocket',
  'TextEncoder',
  'URL',
  'URLSearchParams',
  'require',
  'process',
  'Buffer',
  'global',
  'globalThis',
  'setTimeout',
  'clearTimeout',
  'Date'
];

// Fixture addresses in the house shape `channel_identity.test.js:1341` and `playlist_parser.test.js:472` already use.
// `TOKENED` is the credential-bearing one case 11 hunts for in every string the TV could show.
const A = 'https://cdn.example/a.m3u8';
const B = 'https://cdn.example/b.m3u8';
const C = 'https://cdn.example/c.m3u8';
const D = 'https://cdn.example/d.m3u8';
const E = 'https://cdn.example/e.m3u8';
const TOKENED = 'https://cdn.example/p.m3u8?token=supersecretvalue';
const MARKERS = ['https://', '.m3u8', 'cdn.example', 'token=', 'supersecretvalue'];

// The failure overlay's static copy, transcribed from `player.js:304-310` and split the way the source splits it, so a
// case reads as the sentence it pins rather than as one opaque blob.
const ERR_HEAD = '<div class="state-icon">⚠️</div><p class="state-msg">پخش این منبع ممکن نشد</p>';
const ERR_HINT = '<p class="state-hint">ممکن است کدک پشتیبانی نشود یا منبع در دسترس نباشد.</p>';
const ERR_OPEN = '<div class="error-actions">';
const ERR_RETRY = '<button class="btn btn-primary focusable" data-err="retry" type="button">تلاش دوباره</button>';
const ERR_QUALITY = '<button class="btn btn-ghost focusable" data-err="quality" type="button">کیفیت دیگر</button>';
const ERR_BACK = '<button class="btn btn-ghost focusable" data-err="back" type="button">بازگشت</button>';
const ERR_NO_ALT = ERR_HEAD + ERR_HINT + ERR_OPEN + ERR_RETRY + ERR_BACK + '</div>';
const ERR_WITH_ALT = ERR_HEAD + ERR_HINT + ERR_OPEN + ERR_RETRY + ERR_QUALITY + ERR_BACK + '</div>';

function fakeStorage() {
  const data = {};
  return {
    data: data,
    getItem: function (key) {
      return Object.prototype.hasOwnProperty.call(data, key) ? data[key] : null;
    },
    setItem: function (key, value) {
      data[key] = String(value);
    },
    removeItem: function (key) {
      delete data[key];
    }
  };
}

// ---- the host seam -------------------------------------------------------------------------
//
// A tokenizer for the restricted markup `player.js` writes: quoted and bare attributes, explicit close tags, nesting.
// Text runs stay on the assigned `innerHTML` string, which is what the copy and leak assertions read, and are not
// turned into child nodes, because nothing in the player selects through text. Every element carries the media
// properties a `<video>` has, so the video needs no special case and no property exists on one node but not another.

function hasClass(e, name) {
  return e.className.split(/\s+/).indexOf(name) !== -1;
}

function selectorParts(sel) {
  const parts = { tag: '', id: '', classes: [], attrs: [] };
  const re = /#([-.\w]+)|\.([-.\w]+)|\[([-.\w]+)(?:="([^"]*)")?\]|([-.\w]+)/g;
  let m;
  while ((m = re.exec(String(sel)))) {
    if (m[1]) parts.id = m[1];
    else if (m[2]) parts.classes.push(m[2]);
    else if (m[3]) parts.attrs.push([m[3], m[4]]);
    else if (m[5]) parts.tag = m[5].toLowerCase();
  }
  return parts;
}

const MATCH_ALL = { tag: '', id: '', classes: [], attrs: [] };

function matches(e, parts) {
  if (parts.tag && e.tagName !== parts.tag) return false;
  if (parts.id && e.attributes.id !== parts.id) return false;
  for (const cls of parts.classes) if (!hasClass(e, cls)) return false;
  for (const attr of parts.attrs) {
    if (attr[1] === undefined) {
      if (!Object.prototype.hasOwnProperty.call(e.attributes, attr[0])) return false;
    } else if (e.attributes[attr[0]] !== attr[1]) return false;
  }
  return true;
}

function descendants(root, parts) {
  const out = [];
  (function walk(node) {
    for (let i = 0; i < node.childNodes.length; i++) {
      const child = node.childNodes[i];
      if (matches(child, parts)) out.push(child);
      walk(child);
    }
  })(root);
  return out;
}

function parseInto(root, html, dom) {
  const stack = [root];
  let i = 0;
  while (i < html.length) {
    const lt = html.indexOf('<', i);
    if (lt === -1) { stack[stack.length - 1].textContent += html.slice(i); break; } // text after the last tag
    const gt = html.indexOf('>', lt);
    if (gt === -1) break;
    let inner = html.slice(lt + 1, gt);
    stack[stack.length - 1].textContent += html.slice(i, lt); i = gt + 1; // text belongs to the element open on the stack
    if (inner.charAt(0) === '/') {
      if (stack.length > 1) stack.pop();
      continue;
    }
    let selfClosing = false;
    if (inner.charAt(inner.length - 1) === '/') {
      inner = inner.slice(0, -1);
      selfClosing = true;
    }
    const name = /^([A-Za-z][-\w]*)/.exec(inner);
    const e = dom.document.createElement(name ? name[1] : 'div');
    const after = name ? inner.slice(name[1].length) : inner;
    const attrRe = /([-\w:@]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'))?/g;
    let m;
    while ((m = attrRe.exec(after))) {
      e.setAttribute(m[1], m[2] !== undefined ? m[2] : m[3] !== undefined ? m[3] : '');
    }
    stack[stack.length - 1].appendChild(e);
    if (!selfClosing) stack.push(e);
  }
}

function makeElement(tag, dom) {
  const e = {
    tagName: String(tag || 'div').toLowerCase(),
    childNodes: [],
    parentNode: null,
    attributes: {},
    style: {},
    listeners: {},
    className: '',
    textContent: '',
    raw: '',
    offsetParent: {},
    src: '',
    paused: true,
    currentTime: 0,
    duration: 0,
    playbackRate: 1,
    buffered: { length: 0, end: function () { return 0; } },
    calls: { load: 0, play: 0, pause: 0, focus: 0 },
    playHandles: []
  };
  e.classList = {
    add: function (c) { if (!hasClass(e, c)) e.className = (e.className ? e.className + ' ' : '') + c; },
    remove: function (c) {
      e.className = e.className.split(/\s+/).filter(function (w) { return w && w !== c; }).join(' ');
    },
    toggle: function (c, on) { if (on) e.classList.add(c); else e.classList.remove(c); },
    contains: function (c) { return hasClass(e, c); }
  };
  Object.defineProperty(e, 'innerHTML', {
    get: function () { return e.raw; },
    set: function (html) {
      e.raw = String(html);
      for (const child of e.childNodes) child.parentNode = null;
      e.childNodes = []; e.textContent = ''; // §60.4: a re-parse starts from no text, because parseInto appends
      parseInto(e, e.raw, dom);
    }
  });
  e.setAttribute = function (name, value) {
    e.attributes[name] = String(value);
    if (name === 'class') e.className = String(value);
  };
  e.getAttribute = function (name) {
    return Object.prototype.hasOwnProperty.call(e.attributes, name) ? e.attributes[name] : null;
  };
  e.removeAttribute = function (name) {
    delete e.attributes[name];
    if (name === 'class') e.className = '';
    // A real element reflects the attribute into the property of the same name. The teardown assertion in case 9
    // depends on that, because `teardown` clears the source by removing the attribute rather than the property.
    if (typeof e[name] === 'string') e[name] = '';
  };
  e.appendChild = function (child) { child.parentNode = e; e.childNodes.push(child); return child; };
  e.removeChild = function (child) {
    const at = e.childNodes.indexOf(child);
    if (at !== -1) e.childNodes.splice(at, 1);
    child.parentNode = null;
    return child;
  };
  e.contains = function (other) {
    for (let n = other; n; n = n.parentNode) if (n === e) return true;
    return false;
  };
  e.getBoundingClientRect = function () { return { left: 0, top: 0, width: 0, height: 0, right: 0, bottom: 0 }; };
  e.querySelector = function (sel) { return descendants(e, selectorParts(sel))[0] || null; };
  e.querySelectorAll = function (sel) { return descendants(e, selectorParts(sel)); };
  e.addEventListener = function (type, fn) { (e.listeners[type] = e.listeners[type] || []).push(fn); };
  e.removeEventListener = function (type, fn) {
    const list = e.listeners[type] || [];
    const at = list.indexOf(fn);
    if (at !== -1) list.splice(at, 1);
  };
  e.fire = function (type, extra) {
    const list = (e.listeners[type] || []).slice();
    const event = { type: type, target: e };
    for (const key in extra) {
      if (Object.prototype.hasOwnProperty.call(extra, key)) event[key] = extra[key];
    }
    for (const fn of list) fn(event);
    return list.length;
  };
  e.click = function () { return e.fire('click'); };
  e.focus = function () { e.calls.focus += 1; dom.document.activeElement = e; };
  e.load = function () { e.calls.load += 1; };
  e.play = function () {
    e.calls.play += 1;
    e.paused = false;
    // A catch-able stub rather than a real promise: the suite stays synchronous, and `rejectPlay()` below can still
    // walk the path where `play()` settles late — after the build that started it has been replaced.
    const handle = { catch: function (fn) { e.playHandles.push(fn); return handle; } };
    return handle;
  };
  e.pause = function () { e.calls.pause += 1; e.paused = true; };
  e.rejectPlay = function () {
    const list = e.playHandles.slice();
    e.playHandles = [];
    for (const fn of list) fn(new Error('play rejected'));
    return list.length;
  };
  return e;
}

function makeDom() {
  const created = [];
  const dom = {
    created: created,
    document: {
      activeElement: null,
      createElement: function (tag) {
        const e = makeElement(tag, dom);
        created.push(e);
        return e;
      },
      getElementById: function (id) {
        const hits = descendants(dom.document.body, selectorParts('#' + id));
        return hits[0] || null;
      },
      body: null
    }
  };
  dom.document.body = dom.document.createElement('div');
  dom.document.body.setAttribute('id', 'page');
  const content = dom.document.createElement('div');
  content.setAttribute('id', 'content');
  dom.document.body.appendChild(content);
  return dom;
}

function makeTimers() {
  let next = 1;
  const pending = {};
  const state = {
    pending: pending,
    cancelled: [],
    setTimeout: function (fn, ms) {
      const id = next++;
      pending[id] = { fn: fn, ms: ms };
      return id;
    },
    clearTimeout: function (id) {
      if (id && pending[id]) {
        delete pending[id];
        state.cancelled.push(id);
      }
    },
    scheduled: function () {
      return Object.keys(pending).map(function (id) { return pending[id].ms; });
    }
  };
  return state;
}

// ---- boot ----------------------------------------------------------------------------------

function loadInto(scope, seam, moduleName) {
  const file = path.join(JS_DIR, moduleName);
  assert.ok(fs.existsSync(file), moduleName + ' is missing; task #94 P2 owns no other runtime file');
  const source = fs.readFileSync(file, 'utf8');
  const body = '"use strict";\nvar CC = window.CC = window.CC || {};\n' + source;
  const factory = Function.apply(null, SEALED_GLOBALS.concat([body]));
  const values = SEALED_GLOBALS.map(function (key) {
    if (key === 'window') return scope;
    if (key === 'localStorage') return seam.storage;
    if (key === 'document') return seam.dom.document;
    if (key === 'setTimeout') return seam.timers.setTimeout;
    if (key === 'clearTimeout') return seam.timers.clearTimeout;
    if (key === 'Date') return seam.clock;
    return undefined;
  });
  try {
    factory.apply(null, values);
  } catch (error) {
    assert.fail(moduleName + ' could not be evaluated inertly: ' + error.message);
  }
  return scope;
}

// One device per case: a fresh sealed scope, DOM, timer ledger and clock, so no case can inherit another case's player
// state. That isolation is part of the claim, because the slice is about a queue that must not outlive its build.
function boot() {
  const seam = {
    storage: fakeStorage(),
    dom: makeDom(),
    timers: makeTimers(),
    clock: { now: function () { return 1730000000000; } }
  };
  const scope = {};
  for (const name of MODULES) loadInto(scope, seam, name);
  assert.ok(scope.CC, 'the modules attached no CC namespace to window');
  assert.ok(scope.CC.player && typeof scope.CC.player.open === 'function', 'player.js attached no CC.player');
  assert.equal(typeof scope.CC.liveSourceComposer.attemptOrderOf, 'function',
    'the helper P2 derives the ladder from is no longer exported');

  const device = {
    CC: scope.CC,
    dom: seam.dom,
    timers: seam.timers,
    toasts: [],
    records: [],
    focuses: [],
    orderCalls: [],
    preferredCalls: []
  };
  // Doubles for the seams this slice does not own, installed after boot so the boot order stays the device's own.
  scope.CC.ui = { toast: function (t) { device.toasts.push(String(t)); } };
  scope.CC.history = { record: function (item, patch) { device.records.push({ item: item, patch: patch }); } };
  scope.CC.focus = { first: function (node) { device.focuses.push(node); } };
  scope.CC.settings = { get: function () { return undefined; } };
  scope.CC.preferredSource = function () { device.preferredCalls.push(1); return null; };

  // The helper stays real; only its call site is observed, so the sequence the player walks is the sequence the
  // webOS-local rule of §51.2 produces and not one the fixture could have invented.
  const real = scope.CC.liveSourceComposer.attemptOrderOf;
  scope.CC.liveSourceComposer.attemptOrderOf = function (streams, anchor) {
    const out = real(streams, anchor);
    device.orderCalls.push({ streams: streams, anchor: anchor, out: out });
    return out;
  };
  return device;
}

// `screens/live.js:72-75` in shape and in every field: the row's primary is the source, the whole filtered list
// travels with it, and the index is the row's position in that list.
function liveOpts(ch, list, index) {
  const channels = list || [ch];
  return {
    live: true,
    title: ch.name,
    source: { url: ch.primaryStream, kind: 'hls', qualityLabel: 'پخش زنده' },
    channels: channels,
    index: index === undefined ? channels.indexOf(ch) : index
  };
}

function row(id, name, streams, primary) {
  return {
    nanoid: id, name: name, streams: streams, languages: [], country: 'IR', isGeoBlocked: false,
    stringId: id, primaryStream: primary, languageLabel: 'فارسی'
  };
}

// Opens a live row the way the screen does and hands back the overlay the build attached, so the case reads the DOM
// the player wrote rather than any of the player's own fields.
function openLive(device, ch, list, index) {
  const opts = liveOpts(ch, list, index);
  device.CC.player.open(opts);
  const children = device.dom.document.body.childNodes;
  const overlay = children[children.length - 1];
  assert.ok(overlay && overlay.classList.contains('player'), 'open() attached no player overlay');
  return { opts: opts, overlay: overlay, video: overlay.querySelector('#pv') };
}

function openVod(device, opts) {
  device.CC.player.open(opts);
  const children = device.dom.document.body.childNodes;
  const overlay = children[children.length - 1];
  assert.ok(overlay && overlay.classList.contains('player'), 'open() attached no player overlay');
  return { opts: opts, overlay: overlay, video: overlay.querySelector('#pv') };
}

function errorBox(view) { return view.overlay.querySelector('#p-error'); }
function spinner(view) { return view.overlay.querySelector('#p-buffer'); }

// The addresses the element was pointed at: the one it opened on, then one per media error fired.
function attemptSequence(view, errors) {
  const seen = [view.video.src];
  for (let i = 0; i < errors; i++) {
    view.video.fire('error');
    seen.push(view.video.src);
  }
  return seen;
}

function press(view, selector) {
  const btn = view.overlay.querySelector(selector);
  assert.ok(btn, 'no control matched the selector this case presses: ' + selector);
  btn.click();
  return btn;
}

// Compact visible-state dump, so a hosted RED names the state it found instead of only failing. It runs through
// `redact` first: a failure message must not become the leak it is reporting, because a credential-bearing address
// may never reach a log, and the app's own disclosure rule for withheld material is a count rather than a value.
function redact(text) {
  let out = String(text);
  for (const marker of MARKERS) out = out.split(marker).join('⟨address⟩');
  return out;
}

function visibleDump(overlay) {
  const nodes = [overlay].concat(descendants(overlay, MATCH_ALL));
  return redact(nodes.map(function (e) {
    return e.tagName + '[' + e.className + '] text=' + e.textContent + ' html=' + String(e.raw).slice(0, 140);
  }).join(' | '));
}

// Every string the host could show or log, across every element the device ever created, plus every toast. The video's
// own `src` is deliberately not in this list: carrying the address there is the requirement, and case 11 proves the
// scan is not vacuous by asserting the element really was pointed at the tokened address.
function visibleStrings(device) {
  const out = [];
  for (const e of device.dom.created) {
    out.push(e.textContent);
    out.push(e.raw);
    out.push(e.className);
    for (const key of Object.keys(e.attributes)) {
      out.push(key);
      out.push(e.attributes[key]);
    }
    for (const key of Object.keys(e.style)) out.push(String(e.style[key]));
  }
  return out.concat(device.toasts);
}

// ---- the ladder ----------------------------------------------------------------------------

test('the first attempt is the address the live screen already hands the player, and the ladder is the helper answer', function () {
  const device = boot();
  const streams = [A, B, C];
  const ch = row('n1', 'one', streams, B);
  const view = openLive(device, ch);

  assert.equal(view.video.src, ch.primaryStream,
    'the row starts on the address the screen would have played anyway, so a working primary is untouched by P2');
  assert.equal(view.overlay.querySelector('#p-live').style.display, '',
    'the live badge and the hidden seek row are the build the slice inherited, not a new shape');
  assert.equal(view.overlay.querySelector('#p-seekrow').style.display, 'none', 'still no seek row on a live row');
  assert.equal(view.video.src, B, 'the row still starts on its primary');
  assert.equal(device.orderCalls.length, 1, 'one build derives one ladder, not two');
  assert.equal(device.orderCalls[0].streams, streams, 'the ladder is derived from the row’s own list, by identity');
  assert.equal(device.orderCalls[0].anchor, B, 'anchored on the address the screen picked');
  assert.deepEqual(device.orderCalls[0].out, [B, A, C], 'in the webOS-local order of §51.2: anchor first, then row order');
  assert.deepEqual(ch.streams, [A, B, C], 'and the row’s list is neither reordered nor shortened by the call');
  assert.equal(device.preferredCalls.length, 0, 'no saved preference is consulted: webOS has no such substrate');
});

test('each media error advances to the next address the row lists, without opening the failure overlay', function () {
  const device = boot();
  const ch = row('n1', 'one', [A, B, C], B);
  const view = openLive(device, ch);

  assert.equal(spinner(view).classList.contains('show'), true, 'the first attempt is buffering');
  view.video.fire('error');
  assert.equal(view.video.src, A, 'a dead primary moves to the next address the row carries');
  assert.equal(errorBox(view).classList.contains('show'), false, 'and does not interrupt a switch that can still succeed');
  assert.equal(spinner(view).classList.contains('show'), true, 'the spinner stays up while the row is still trying');

  view.video.fire('error');
  assert.equal(view.video.src, C, 'then to the last address');
  assert.equal(errorBox(view).classList.contains('show'), false, 'still no failure screen');

  view.video.fire('error');
  assert.equal(errorBox(view).classList.contains('show'), true, 'the screen appears only once the row is out of addresses');
  assert.equal(spinner(view).classList.contains('show'), false, 'and the spinner is gone with it');
  assert.equal(view.video.src, C, 'the address that failed last is the one still loaded');
});

test('no address is re-tried within one pass, and the pass ends where the row ends', function () {
  const device = boot();
  const ch = row('n1', 'one', [A, B, C, D], C);
  const view = openLive(device, ch);
  const seen = attemptSequence(view, 3);

  assert.deepEqual(seen, [C, A, B, D], 'four distinct addresses buy exactly four attempts, anchor first, then row order');
  assert.equal(new Set(seen).size, 4, 'nothing repeated itself');
  assert.equal(errorBox(view).classList.contains('show'), false, 'the last address is still an attempt, not a failure');

  view.video.fire('error');
  assert.equal(errorBox(view).classList.contains('show'), true, 'the fifth error has no address left to try');
  assert.equal(view.video.src, D, 'and it neither invents a fifth address nor falls back to the first');
  const loads = view.video.calls.load;
  view.video.fire('error');
  assert.equal(view.video.src, D, 'a later error on the failure screen reloads nothing');
  assert.equal(view.video.calls.load, loads, 'not even through a load call');
});

test('exhausting the ladder keeps the failure copy byte-identical and adds no alternate button', function () {
  const device = boot();
  const ch = row('n1', 'one', [A, B], A);
  const view = openLive(device, ch);
  view.video.fire('error');
  view.video.fire('error');

  const box = errorBox(view);
  assert.equal(box.innerHTML, ERR_NO_ALT,
    'the static Persian copy is the copy that shipped before this slice, byte for byte, and a row that has run out of ' +
    'addresses has no alternate quality to offer: ' + visibleDump(view.overlay));
  assert.equal(box.querySelector('[data-err="quality"]'), null, 'the alternate button is absent, not merely hidden');
  assert.equal(device.CC.player.active(), true, 'the row failed but the player stayed open, which is what makes the ' +
    'retry control reachable at all');
  assert.equal(device.dom.document.activeElement, box.querySelector('[data-err="retry"]'),
    'focus lands on the first action, as it did before the ladder existed');
});

test('the retry control restarts the pass at the row anchor instead of reloading the dead address', function () {
  const device = boot();
  const ch = row('n1', 'one', [A, B, C], B);
  const view = openLive(device, ch);
  attemptSequence(view, 3);
  assert.equal(view.video.src, C, 'the pass ended on the last address');
  assert.equal(errorBox(view).classList.contains('show'), true, 'with the failure screen up');

  press(view, '[data-err="retry"]');
  assert.equal(errorBox(view).classList.contains('show'), false, 'the screen closes on the press');
  assert.equal(view.video.src, B, 'and the row restarts at its anchor, not on the address that just failed');

  view.video.fire('error');
  assert.equal(view.video.src, A, 'the fresh pass advances again, so the press bought a pass and not one reload');
  view.video.fire('error');
  assert.equal(view.video.src, C, 'through to the end of the ladder');
  view.video.fire('error');
  assert.equal(errorBox(view).classList.contains('show'), true, 'and it fails the same honest way the second time');
});

test('a live open whose row cannot be found keeps the single-address path it had before this slice', function () {
  const device = boot();
  const ch = row('n1', 'one', [A, B], A);
  const missing = openLive(device, ch, [ch], 7);
  assert.equal(missing.video.src, A, 'an index outside the list starts on the source the caller named');
  assert.equal(device.orderCalls.length, 0, 'and derives no ladder from a row it cannot resolve');
  missing.video.fire('error');
  assert.equal(errorBox(missing).classList.contains('show'), true, 'one failure is the whole story, as before');
  assert.equal(errorBox(missing).innerHTML, ERR_NO_ALT, 'with no alternate offered that was not there before either');
  press(missing, '[data-err="retry"]');
  assert.equal(missing.video.src, A, 'retry reloads the loaded source, which is exactly what it meant before P2');

  const bare = row('n2', 'two', undefined, A);
  const noList = openLive(device, bare);
  assert.equal(noList.video.src, A, 'a row with no stream list still plays the address the screen picked');
  assert.equal(device.orderCalls.length, 1, 'the helper is asked once and answers with nothing usable');
  assert.deepEqual(device.orderCalls[0].out, [], 'and a degenerate list is its empty answer, not a throw');
  noList.video.fire('error');
  assert.equal(errorBox(noList).classList.contains('show'), true, 'so the failure screen is reached directly');
  assert.equal(errorBox(noList).innerHTML, ERR_NO_ALT, 'with the same copy and the same single button set');
});

test('switching channel rebuilds the queue from the new row and drops every address of the old one', function () {
  const device = boot();
  const first = row('n1', 'one', [A, B], A);
  const second = row('n2', 'two', [D, E], E);
  const list = [first, second];
  const view = openLive(device, first, list, 0);
  const started = attemptSequence(view, 1);
  assert.deepEqual(started, [A, B], 'the first row is mid-pass when the viewer changes channel');

  press(view, '[data-act="quality"]');
  const menu = view.overlay.querySelector('#p-menu');
  assert.equal(menu.querySelectorAll('[data-mi]').length, 2, 'the channel list the screen passed is what the menu offers');
  menu.querySelector('[data-mi="1"]').click();

  assert.equal(view.video.src, E, 'the new row starts on its own anchor');
  assert.equal(view.overlay.querySelector('#p-title').textContent, 'two', 'and the title moved with it');
  assert.equal(device.orderCalls.length, 2, 'one ladder per row, built from the row that is loaded now');
  assert.equal(device.orderCalls[1].streams, second.streams, 'the second call is the second row’s list');
  assert.equal(menu.classList.contains('show'), false, 'the switch closes the menu, as it did before');

  const after = attemptSequence(view, 1);
  assert.deepEqual(after, [E, D], 'the new pass walks the new row only');
  assert.equal(after.indexOf(A), -1, 'and never returns to an address the previous row carried');
  assert.equal(after.indexOf(B), -1, 'in either direction');
  view.video.fire('error');
  assert.equal(errorBox(view).innerHTML, ERR_NO_ALT, 'exhausted again, same copy, no alternate button');

  press(view, '[data-err="retry"]');
  assert.equal(view.video.src, E, 'retry belongs to the current row, not to the row the player was opened on');
});

test('a superseded build cannot drive the live row, and the current build still can', function () {
  const device = boot();
  const first = row('n1', 'one', [A, B, C], B);
  const second = row('n2', 'two', [D, E], E);
  const list = [first, second];
  const stale = openLive(device, first, list, 0);
  stale.video.duration = 42;
  stale.video.fire('error');
  assert.equal(stale.video.src, A, 'the old build was mid-pass when it was replaced');

  device.CC.player.open(liveOpts(second, list, 1));
  const children = device.dom.document.body.childNodes;
  const overlay = children[children.length - 1];
  const view = { overlay: overlay, video: overlay.querySelector('#pv') };
  assert.equal(view.video.src, E, 'open() over an active player rebuilt the row');
  assert.equal(spinner(view).classList.contains('show'), true, 'the new build is buffering its first attempt');

  // Every callback the build bound to the media element, fired on the element the replaced build had bound.
  stale.video.fire('error');
  stale.video.fire('waiting');
  stale.video.fire('canplay');
  stale.video.fire('playing');
  view.video.currentTime = 20; stale.video.fire('timeupdate'); // load-bearing, not decoration: a non-default currentTime is what makes the current row’s #p-cur slot differ from its markup seed, so the #p-cur assertion below can see a stale write; deleting this write would silently turn that assertion into pass-by-construction
  stale.video.fire('progress');
  stale.video.fire('loadedmetadata');
  stale.video.fire('ended');
  assert.ok(stale.video.rejectPlay() > 0, 'the replaced build had a play rejection in flight, so this is not vacuous');

  assert.equal(view.video.src, E, 'no stale callback moved the current row off its address');
  assert.equal(errorBox(view).classList.contains('show'), false, 'none opened the failure screen');
  assert.equal(spinner(view).classList.contains('show'), true, 'none cleared the current spinner');
  assert.equal(view.overlay.querySelector('#p-dur').textContent, '۰:۰۰', 'none wrote a duration into the current row'); assert.equal(view.overlay.querySelector('#p-cur').textContent, '۰:۰۰', 'and none wrote a time, which is the guard’s own job: every time write goes through P.overlay');
  assert.equal(stale.overlay.querySelector('#p-dur').textContent, '۰:۰۰', 'and none reached the detached overlay');
  assert.equal(device.CC.player.active(), true, 'the player is still the live row the viewer is watching');
  assert.equal(device.orderCalls.length, 2, 'the stale events derived no replacement ladder');
  assert.equal(device.timers.scheduled().length, 1,
    'the stale ended event tore nothing down either: the current row still holds its own controls timer and nothing ' +
    'else, where a leaked close() would have replaced it with the 30 ms focus restore');
  assert.deepEqual(device.timers.scheduled(), [4000], 'which is the controls hide, not a teardown timer');

  view.video.fire('error');
  assert.equal(view.video.src, D, 'the current build’s own error still advances, so the guard is not swallowing it'); view.video.duration = 42; view.video.fire('loadedmetadata'); assert.equal(view.overlay.querySelector('#p-dur').textContent, 'زنده', 'and its own metadata still renders the live word, the same slot the closing seek case pins on its live tail');
});

test('teardown leaves no controls timer, no source reference and no live player behind', function () {
  const device = boot();
  const ch = row('n1', 'one', [A, B, C], A);
  const view = openLive(device, ch);
  view.video.fire('error');
  assert.equal(view.video.src, B, 'mid-pass, with a queue that exists');
  assert.equal(view.video.calls.load, 2, 'the build loaded once and the advance loaded again');
  assert.deepEqual(device.timers.scheduled(), [4000], 'the only timer a live build holds is the controls hide');

  press(view, '[data-act="back"]');
  assert.equal(device.CC.player.active(), false, 'the player is gone, not merely hidden');
  assert.equal(view.overlay.parentNode, null, 'the overlay is off the document');
  assert.equal(view.video.src, '', 'the detached element no longer names the address it was trying');
  assert.ok(view.video.calls.pause >= 1, 'and it was paused before it was dropped');
  assert.equal(view.video.calls.load, 3, 'teardown reloaded the element after clearing its source');
  assert.deepEqual(device.timers.scheduled(), [30],
    'the controls timer is cancelled, leaving only the focus-restore timer close() has always scheduled');
  assert.equal(device.focuses.length, 0, 'which this case never runs, because nothing may depend on wall-clock order');

  const loads = view.video.calls.load;
  view.video.fire('error');
  view.video.fire('waiting');
  view.video.fire('loadedmetadata');
  view.video.rejectPlay();
  assert.equal(view.video.calls.load, loads, 'an event on a torn-down element starts nothing, not even a reload');
  assert.equal(device.CC.player.active(), false, 'and no player state is resurrected');

  device.CC.player.open(liveOpts(ch));
  const children = device.dom.document.body.childNodes;
  const again = children[children.length - 1];
  assert.equal(again.querySelector('#p-error').classList.contains('show'), false,
    'reopening starts with no failure screen left over');
  assert.equal(device.orderCalls.length, 2, 'and a fresh queue rather than the old one’s remainder');
  assert.equal(device.orderCalls[1].anchor, A, 'rebuilt from the same row’s anchor');
});

test('a video-on-demand row builds no ladder and keeps its alternate-quality hint', function () {
  const device = boot();
  const sd = { url: A, kind: 'mp4', qualityLabel: 'sd' };
  const hd = { url: B, kind: 'mp4', qualityLabel: 'hd' };
  const view = openVod(device, { title: 'show', item: { title: 'show', playableSources: [sd, hd] }, source: sd });

  assert.equal(device.orderCalls.length, 0, 'the ladder is a live-row concept and the VOD path never builds one');
  assert.equal(view.video.src, A, 'the source the caller picked is still what loads');
  assert.equal(view.overlay.querySelector('#p-seekrow').style.display, '', 'the seek row stays for a seekable item');
  assert.equal(view.overlay.querySelector('#p-live').style.display, 'none', 'and the live badge stays hidden');

  view.video.fire('error');
  assert.equal(errorBox(view).innerHTML, ERR_WITH_ALT,
    'a VOD row with two qualities still offers the alternate button, which is the pre-P2 behaviour: ' +
    visibleDump(view.overlay));
  assert.equal(device.orderCalls.length, 0, 'the hint comes from the source list, not from a queue');
  press(view, '[data-err="quality"]');
  const menu = view.overlay.querySelector('#p-menu');
  assert.equal(menu.querySelectorAll('[data-mi]').length, 2, 'and it opens the quality menu over both sources');
  assert.equal(errorBox(view).classList.contains('show'), false, 'the menu replaced the failure screen');
});

test('no address, query key or host reaches any string the TV could show', function () {
  const device = boot();
  const tokened = row('n1', 'one', [A, TOKENED], A);
  const plain = row('n2', 'two', [B], B);
  const view = openLive(device, tokened, [tokened, plain], 0);

  const seen = attemptSequence(view, 2);
  assert.ok(seen.indexOf(TOKENED) !== -1,
    'this case is not vacuous: the credential-bearing address really was handed to the element');
  press(view, '[data-err="retry"]');
  view.video.fire('error');
  press(view, '[data-act="quality"]');
  view.overlay.querySelector('#p-menu').querySelector('[data-mi="1"]').click();
  view.video.fire('error');
  press(view, '[data-act="back"]');

  const strings = visibleStrings(device);
  assert.ok(strings.length > 40, 'the walk inspected the whole tree the device built, not a near-empty list');
  const leaked = [];
  for (const value of strings) {
    const text = String(value);
    for (const marker of MARKERS) {
      // Count only, never the offending string: reporting a leak by printing it would be the same defect.
      if (text.indexOf(marker) !== -1) leaked.push(marker + ' in a ' + text.length + '-character field');
    }
  }
  assert.deepEqual(leaked, [], 'every element the device ever created, every attribute, style value and toast is ' +
    'free of address material:\n' + leaked.join('\n'));
  assert.deepEqual(device.toasts, [], 'the walk raised no toast, so no diagnostic text was emitted at all');
});

test('the ladder is reached through the composer and takes no clock, timer or health input of its own', function () {
  const source = fs.readFileSync(path.join(JS_DIR, 'player.js'), 'utf8');
  const from = source.indexOf('  function currentRow(');
  assert.notEqual(from, -1, 'the ladder block is no longer where P2 landed it, so this region has no anchor');
  assert.equal(source.indexOf('  function currentRow(', from + 1), -1, 'one row lookup, or the region is ambiguous');
  const end = source.lastIndexOf('})();');
  assert.ok(end > from, 'the module no longer closes the way this suite reads it');
  const block = source.slice(from, end);

  assert.equal(block.split('function attemptOrderOf(').length - 1, 0,
    'player.js must not reimplement the ordering rule it already has a name for: §51.2 lives in the composer');
  assert.equal(block.split('liveSourceComposer').length - 1, 1,
    'it reaches the rule through exactly one namespaced call site');
  assert.equal(block.split('attemptOrderOf(').length - 1, 1, 'one call, with the row’s list and its anchor');
  assert.notEqual(block.indexOf('composer.attemptOrderOf(ch.streams, ch.primaryStream)'), -1,
    'the arguments are the row’s own pair, in the order the helper documents');

  for (const forbidden of ['setTimeout', 'setInterval', 'Date', 'LinkHealth', 'preferredSource', 'document.',
    'localStorage', 'sessionStorage', 'indexedDB', 'CC.store', 'fetch(', 'XMLHttpRequest', 'navigator']) {
    assert.equal(block.indexOf(forbidden), -1,
      'the ladder block must not reach for ' + forbidden + ': failover is error-driven, so there is no watchdog ' +
      'timer and no new constant, and webOS has no health or preference substrate to consult');
  }
  for (const write of ['P.sources =', 'sources.push', 'concat(', '.splice(']) {
    assert.equal(block.indexOf(write), -1,
      'the queue must stay a queue: writing it into ' + write + ' would put ladder addresses where the quality menu ' +
      'and preferredSource read the source list');
  }
  assert.ok(block.indexOf('P.ladder') !== -1 && block.indexOf('P.ladderPos') !== -1,
    'the pinned region is the one that owns the queue, not a coincidental slice');

  const device = boot();
  const ch = row('n1', 'one', [A, B], B);
  const view = openLive(device, ch);
  assert.deepEqual(attemptSequence(view, 1), [B, A], 'and the pinned shape is the shape that advances');
});

// Requirement 4's non-live half. `retryAttempt` and the ladder both call `loadMedia` again on an element that may
// still carry a listener armed by the previous load, and the two seek arms (`seekOnce` for a resume fraction,
// `once` for a quality switch) are exactly that shape. Case 8 covers the generation guard for a replaced build;
// this case covers the identity guard inside one build, which the ladder is the first thing to make reachable.
test('an armed seek belongs to the source that armed it, so a second load in one build cannot be driven by the first', function () {
  const device = boot();
  const sd = { url: A, kind: 'mp4', qualityLabel: 'sd' };
  const hd = { url: B, kind: 'mp4', qualityLabel: 'hd' };
  const vod = function (extra) {
    return Object.assign({ title: 'show', item: { title: 'show', playableSources: [sd, hd] }, source: sd }, extra);
  };
  const toQuality = function (view, mi) {
    press(view, '[data-act="quality"]');
    view.overlay.querySelector('#p-menu').querySelector('[data-mi="' + mi + '"]').click();
  };

  // Positive controls first: an assertion that a seek never happens would be satisfied by a harness that cannot
  // write `currentTime`, so the same seam has to prove the write lands when nothing superseded it.
  const resumed = openVod(device, vod({ startFraction: 0.5 }));
  resumed.video.duration = 100;
  resumed.video.fire('loadedmetadata');
  assert.equal(resumed.video.currentTime, 50, 'a resume fraction the caller passed is honoured by its own load');

  const switched = openVod(device, vod({}));
  switched.video.duration = 100;
  switched.video.currentTime = 7;
  toQuality(switched, 1);
  assert.equal(switched.video.src, B, 'the switch loaded the second quality');
  switched.video.currentTime = 0;
  toQuality(switched, 0);
  assert.equal(switched.video.src, A, 'and then a third load superseded that arm before any metadata arrived');
  switched.video.fire('loadedmetadata');
  assert.equal(switched.video.currentTime, 0,
    'the position the first switch armed cannot be written onto the source that is loaded now');

  const moved = openVod(device, vod({ startFraction: 0.5 }));
  moved.video.duration = 100;
  toQuality(moved, 1);
  moved.video.fire('loadedmetadata');
  assert.equal(moved.video.currentTime, 0,
    'and the resume seek the opening load armed cannot drive the quality that replaced it either');

  // The live row is the shape P2 actually creates: repeated loads with no resume fraction at all.
  const live = openLive(device, row('n1', 'one', [A, B, C], A));
  live.video.duration = 100;
  live.video.fire('loadedmetadata');
  assert.equal(live.video.currentTime, 0, 'a live ladder carries no seek, so failover cannot jump a timeline');
  assert.equal(live.overlay.querySelector('#p-dur').textContent, 'زنده',
    'while the live duration slot still reads the live word rather than a time');
});

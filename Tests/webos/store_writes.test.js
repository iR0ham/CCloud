/* Task #60: a refused local write on webOS must be seen, not swallowed.
 *
 * `webos_app/app/js/util.js:50` used to be `try { localStorage.setItem(...) } catch (e) {}`, which means the
 * storage seam could not answer the one question its three callers depend on: did the user's decision actually
 * reach the device? `store.js` mutates its in-memory arrays first and then fires change listeners
 * (`store.js:21`, `:57`, `:85`), so on a TV that refuses a write (quota, private mode, a full storage
 * partition) the favourites list, the history list and the settings all *look* saved until the next launch
 * resurrects them. The owner's standing rule is «Do not silently truncate or lose user data», and a phantom
 * favourite is exactly that: the app told the viewer something the device never stored.
 *
 * What these cases pin, in order:
 *   1. the seam answers the truth (read-back proven, not "no exception thrown");
 *   2. the three stores keep the state storage actually holds when a write is refused (rollback, not
 *      in-place mutation plus hope);
 *   3. refusing a write evicts nothing else (no deleting other keys to "make room");
 *   4. the fault is *disclosed* through one accessor that describes only the most recent attempt, so a screen
 *      can say so without guessing.
 *
 * Task #62 adds two cases to section 1 (finding F-2 of the review of `c798b59..74d5e17`): a value that
 * `JSON.stringify` answers with `undefined` instead of throwing — `undefined` itself, a bare function — fell
 * through to `setItem`, whose WebIDL coercion stored the four characters "undefined" over the document that was
 * there, so the seam reported a failed write and destroyed the user's data in one call. `util.js` now refuses a
 * non-string serialisation *before* any write, and those cases pin that a refusal moves no byte.
 *
 * Falsifiability, observed rather than claimed. Each mutation below was applied to a scratch copy of these two
 * modules, the suite run against it, and the source restored; the per-mutation failure lists are recorded in
 * `EXECUTION_LOG.md` for this slice:
 *   - MU1 seam answers nothing (the pre-fix `catch (e) {}`) ......... 9 cases, including all four seam cases
 *   - MU2 seam skips the read-back proof ............................ the lying-device case alone
 *   - MU3 writer evicts another key to make room .................... the byte-identity case plus the two
 *                                                                     history cases that read the evicted key back
 *   - MU4 favourites mutate before they ask ......................... the phantom-add and phantom-removal cases
 *   - MU5 history mutates before it asks ............................ the three phantom-history cases
 *   - MU6 settings keep an edit a refusal undid ..................... the value- and font-scale-rollback cases
 *   - MU7 a fault stays recorded after a later success .............. the "most recent attempt" case alone
 * MU3 is why `fakeStorage.removeItem` answers even when writes are refused: a device that is full still deletes,
 * and a double that refused removal as well made an evicting writer unobservable, which would have left the
 * no-data-loss property pinned by a test that could not fail.
 *
 * Not covered here, and deliberately not claimed: the quota a real webOS TV grants. Nothing in this suite runs
 * on a device, an emulator or the TV browser, so the sizes at which a real `setItem` throws are NOT VERIFIED.
 * This slice makes a refusal visible and non-destructive; it does not measure a device, and it sets no byte
 * ceiling for favourites or history, because no worst-case measurement exists for those documents (the shared
 * 512 KiB ceiling belongs to the live-catalog document only, see `live_catalog_store.js`).
 */
'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const ROOT = path.resolve(__dirname, '../..');
const JS_DIR = path.join(ROOT, 'webos_app', 'app', 'js');

// `util.js` owns the storage seam, `store.js` owns the three persisted stores. Loaded in the order the shipped
// page uses them (`webos_app/app/index.html:16`, `:19`).
const MODULES = ['util.js', 'store.js'];

const SEALED_GLOBALS = [
  'window', 'localStorage', 'sessionStorage', 'indexedDB', 'document', 'navigator', 'location',
  'fetch', 'XMLHttpRequest', 'WebSocket', 'TextEncoder', 'URL', 'URLSearchParams',
  'require', 'process', 'Buffer', 'global', 'globalThis'
];

// A storage double with the real thing's failure modes, and the one mode this slice specifically needs: a write
// that comes back looking fine while the bytes are not what was sent. The flags live on the returned object so
// a test can put a device that already holds data into a refusing state, which is the realistic shape of a
// catalogue that filled up between launches.
function fakeStorage(options) {
  const settings = options || {};
  const api = {
    data: {},
    refuseWrites: !!settings.refuseWrites,
    refuseRemoval: !!settings.refuseRemoval,
    lieTruncate: !!settings.lieTruncate,
    getItem: function (key) {
      return Object.prototype.hasOwnProperty.call(api.data, key) ? api.data[key] : null;
    },
    setItem: function (key, value) {
      if (api.refuseWrites) throw new Error('QuotaExceededError');
      // `lieTruncate` models what an exception-only check cannot see: the call returns normally, but the
      // stored document is not the one that was sent.
      api.data[key] = api.lieTruncate ? String(value).slice(0, 8) : String(value);
    },
    removeItem: function (key) {
      // A full device refuses `setItem` and still answers `removeItem` - that asymmetry is exactly why an
      // evicting writer is a real possibility rather than a straw man, and why the two failure flags are
      // separate: `refuseRemoval` models storage that will not even delete, `refuseWrites` does not.
      if (api.refuseRemoval) throw new Error('QuotaExceededError');
      delete api.data[key];
    }
  };
  return api;
}

// `store.js` reaches the page for one thing: `CC.applyAppearance` writes the theme attribute and the font
// scale (`store.js:45-52`). A minimal element double keeps that reachable without pretending to be a browser,
// and records what was applied so a rollback can be checked against what the viewer would actually see.
function fakeDocument() {
  const root = {
    attributes: {},
    style: { props: {}, setProperty: function (name, value) { this.props[name] = value; } },
    setAttribute: function (name, value) { this.attributes[name] = value; }
  };
  return {
    documentElement: root,
    getElementById: function () { return null; },
    createElement: function () { return { classList: { add: function () {}, remove: function () {} } }; },
    body: { appendChild: function () {} }
  };
}

function loadInto(scope, storage, doc, moduleName) {
  const file = path.join(JS_DIR, moduleName);
  assert.ok(fs.existsSync(file), moduleName + ' is missing');
  const source = fs.readFileSync(file, 'utf8');
  // Same bare-`CC` aliasing shim the catalog suite uses (`Tests/webos/live_catalog_store.test.js:100-106`):
  // sealing `window` as a parameter would break the `window.CC = window.CC || {}` aliasing a browser gets free.
  const body = '"use strict";\nvar CC = window.CC = window.CC || {};\n' + source;
  const factory = Function.apply(null, SEALED_GLOBALS.concat([body]));
  const values = SEALED_GLOBALS.map(function (key) {
    if (key === 'window') return scope;
    if (key === 'localStorage') return storage;
    if (key === 'document') return doc;
    return undefined;
  });
  try {
    factory.apply(null, values);
  } catch (error) {
    assert.fail(moduleName + ' could not be evaluated inertly: ' + error.message);
  }
  return scope;
}

// A fresh "device" per boot: a sealed scope over a storage double, modules in page order. Booting a *second*
// scope over the *same* double is what an app relaunch is — the same bytes, no shared memory.
function bootOnto(scope, storage, doc) {
  for (const name of MODULES) loadInto(scope, storage, doc, name);
  assert.ok(scope.CC, 'the modules attached no CC namespace to window');
  assert.ok(scope.CC.store, 'the storage seam never attached');
  assert.ok(scope.CC.favorites, 'the favourites store never attached');
  assert.ok(scope.CC.history, 'the history store never attached');
  assert.ok(scope.CC.settings, 'the settings store never attached');
  scope.CC.__storage = storage;
  return scope.CC;
}

function boot(options) {
  const storage = fakeStorage(options);
  return bootOnto({}, storage, fakeDocument());
}

// This launch cannot write any more; the bytes already stored stay where they are.
function refuseWrites(CC) {
  CC.__storage.refuseWrites = true;
  return CC;
}

// A relaunch of that same device, which is how a fill-up between launches actually presents.
function relaunch(CC) {
  return bootOnto({}, CC.__storage, fakeDocument());
}

function movie(id) {
  return { id: id, title: 'فیلم ' + id, isSeries: false };
}

function series(id) {
  return { id: id, title: 'سریال ' + id, isSeries: true };
}

// Every byte on the fake device, in one string. Used by the refusal cases: a write the seam reports as false may
// not change any of it — not the targeted key, not another key, not by creating one.
function rawStorage(CC) {
  const keys = Object.keys(CC.__storage.data).sort();
  return keys.map(function (key) { return key + ' ' + String(CC.__storage.data[key]); }).join('\n');
}

// ---------------------------------------------------------------------------
// 1. the seam answers the truth
// ---------------------------------------------------------------------------

test('a write that lands is proven by read-back, not assumed', function () {
  const CC = boot();
  const value = { appearance: 'dark', fontScale: 1 };
  assert.equal(CC.store.set('probe', value), true, 'a successful write must report true');
  assert.equal(CC.__storage.data['ccloud.probe'], JSON.stringify(value),
    'the seam must store exactly the JSON it was handed, under the ccloud. prefix');
});

test('a write the device refused reports false and leaves the previous document alone', function () {
  const CC = boot();
  assert.equal(CC.store.set('probe', { appearance: 'dark' }), true);
  const before = CC.__storage.data['ccloud.probe'];
  refuseWrites(CC);
  assert.equal(CC.store.set('probe', { appearance: 'light' }), false,
    'a throwing setItem must be reported, not swallowed');
  assert.equal(CC.__storage.data['ccloud.probe'], before,
    'a refused write must leave the bytes that were already stored untouched');
});

test('a write that stores different bytes than it was sent is not trusted', function () {
  const CC = boot({ lieTruncate: true });
  assert.equal(CC.store.set('probe', [{ item: movie(7) }]), false,
    'returning without an exception is not proof: the read-back is');
});

test('a value that cannot be serialised is reported instead of throwing', function () {
  const CC = boot();
  const cyclic = {};
  cyclic.self = cyclic;
  assert.doesNotThrow(function () {
    assert.equal(CC.store.set('probe', cyclic), false,
      'a document this build cannot describe must fail as a verdict, not as an exception escaping the seam');
  });
});

// Task #62 (finding F-2). `JSON.stringify` answers *throw* for a cyclic value, which the seam above already
// handles, and *undefined* for a value that has no JSON form at all — `undefined`, a bare function, a symbol.
// Those used to fall through to `setItem`, where the WebIDL coercion turned them into the four-character string
// "undefined": the seam reported false (its read-back compared `"undefined"` with `undefined`) and, in the same
// breath, replaced the document the user had. So the promise in `util.js` that "a false is non-destructive by
// construction" was false for exactly this input, and no case reached it, because every caller hands the seam an
// object, an array or a string. These two cases are the reason the guard refuses a non-string *before* any write.
test('a value that serialises to nothing is refused before it can overwrite the stored document', function () {
  const CC = boot();
  assert.equal(CC.store.set('probe', { appearance: 'dark', fontScale: 1 }), true, 'setup: a real document is stored');
  assert.equal(CC.store.set('other', [movie(5)]), true, 'setup: so is a second key, which must not be touched');
  const before = rawStorage(CC);
  const previous = CC.__storage.data['ccloud.probe'];

  assert.equal(CC.store.set('probe', undefined), false,
    'a value with no JSON form is not a recorded write, whatever the device did with it');
  assert.equal(CC.__storage.data['ccloud.probe'], previous,
    'and refusing it must leave the previous raw bytes: "undefined" is not a document');
  assert.deepEqual(CC.store.get('probe', null), { appearance: 'dark', fontScale: 1 },
    'the stored document must still read back as the value it was');
  assert.equal(rawStorage(CC), before,
    'no key is created, evicted or rewritten by a value the seam refuses to serialise');
});

test('a bare function is refused the same way, not stored as text', function () {
  const CC = boot();
  assert.equal(CC.store.set('probe', { appearance: 'dark' }), true, 'setup: a real document is stored');
  const before = rawStorage(CC);
  const previous = CC.__storage.data['ccloud.probe'];

  assert.equal(CC.store.set('probe', function () { return 1; }), false,
    'a function has no JSON form either, so the seam owes a verdict and no write');
  assert.equal(CC.__storage.data['ccloud.probe'], previous, 'the previous document stays byte-for-byte');
  assert.equal(rawStorage(CC), before, 'and nothing else on the device moved');
});

// ---------------------------------------------------------------------------
// 2. the stores keep what storage actually holds
// ---------------------------------------------------------------------------

test('a successful favourite toggle still persists and notifies', function () {
  const CC = boot();
  let fired = 0;
  CC.favorites.onChange(function () { fired++; });
  assert.equal(CC.favorites.toggle(movie(11)), true);
  assert.equal(fired, 1, 'a landed write must still fire the change listener exactly once');
  assert.equal(CC.favorites.count(), 1);
  assert.ok(CC.favorites.isFavorite(movie(11)));
  assert.equal(CC.writes.failed(), false, 'a landed write must not leave a fault behind');
  assert.equal(relaunch(CC).favorites.count(), 1, 'the favourite must survive a relaunch');
});

test('a refused favourite add leaves no phantom entry and says so', function () {
  const CC = refuseWrites(boot());
  let fired = 0;
  CC.favorites.onChange(function () { fired++; });
  CC.favorites.toggle(movie(21));
  assert.equal(CC.favorites.count(), 0, 'a favourite the device refused must not stay in memory');
  assert.equal(CC.favorites.isFavorite(movie(21)), false);
  assert.equal(fired, 0, 'nothing changed, so no listener may be told something changed');
  assert.equal(CC.__storage.data['ccloud.favorites'], undefined, 'a refused add must not create the key');
  assert.equal(CC.writes.failed(), true, 'the refusal must be visible to the screen');
  assert.equal(CC.writes.last().key, 'favorites');
  assert.equal(CC.writes.last().landed, false);
  assert.match(CC.writes.message, /ذخیره نشد/, 'the disclosure copy must exist and be Persian');
});

test('a refused favourite removal keeps the favourite that storage still holds', function () {
  const CC = boot();
  CC.favorites.toggle(movie(31));
  const raw = CC.__storage.data['ccloud.favorites'];
  const device = refuseWrites(relaunch(CC));
  assert.equal(device.favorites.isFavorite(movie(31)), true, 'the relaunch sees the stored favourite');
  device.favorites.toggle(movie(31));
  assert.equal(device.favorites.count(), 1, 'a removal the device refused must not drop the entry');
  assert.equal(device.__storage.data['ccloud.favorites'], raw, 'and must not rewrite the document');
  assert.equal(device.writes.failed(), true);
});

test('a refused history record leaves no phantom entry', function () {
  const CC = refuseWrites(boot());
  CC.history.record(series(41), { progress: 0.5, episodeId: 'e1', seasonTitle: 'فصل ۱', episodeLabel: '۱' });
  assert.equal(CC.history.entries().length, 0, 'a history entry the device refused must not stay in memory');
  assert.equal(CC.history.entryFor(series(41)), null);
  assert.equal(CC.history.watchedEpisodeIds(41).length, 0);
  assert.equal(CC.writes.failed(), true);
  assert.equal(CC.writes.last().key, 'history');
});

test('a refused progress write keeps the entry storage holds and reverts the marker', function () {
  const CC = boot();
  CC.history.record(series(44), { progress: 0.2, episodeId: 'e1' });
  const raw = CC.__storage.data['ccloud.history'];
  refuseWrites(CC);
  CC.history.record(series(44), { progress: 0.9, episodeId: 'e1' });
  assert.equal(CC.history.entryFor(series(44)).progress, 0.2,
    'the in-memory progress must match what the device kept, not the tick that was refused');
  assert.equal(CC.__storage.data['ccloud.history'], raw, 'the stored document must be untouched');
  assert.equal(CC.writes.failed(), true);
});

test('a refused history clear restores the entries it was about to forget', function () {
  const CC = boot();
  CC.history.record(movie(51), { progress: 0.2 });
  CC.history.record(movie(52), { progress: 0.4 });
  const raw = CC.__storage.data['ccloud.history'];
  assert.equal(CC.history.entries().length, 2);
  refuseWrites(CC);
  CC.history.clear();
  assert.equal(CC.history.entries().length, 2,
    'a clear the device refused must not leave the UI empty over a history a relaunch would refill');
  assert.equal(CC.__storage.data['ccloud.history'], raw, 'and the stored history must be intact');
  assert.equal(CC.writes.failed(), true);
});

test('a refused settings change reverts the value and notifies nobody', function () {
  const CC = refuseWrites(boot());
  assert.equal(CC.settings.get('appearance'), 'dark', 'the shipped default');
  let fired = 0;
  CC.settings.onChange(function () { fired++; });
  CC.settings.set('appearance', 'light');
  assert.equal(CC.settings.get('appearance'), 'dark', 'a refused change must not survive in memory');
  assert.equal(fired, 0, 'a reverted value must not be broadcast as a change');
  assert.equal(CC.writes.last().key, 'settings');
  assert.equal(CC.writes.last().landed, false);
});

test('a refused font scale does not leave the applied scale changed', function () {
  const storage = fakeStorage({ refuseWrites: true });
  const doc = fakeDocument();
  const CC = bootOnto({}, storage, doc);
  CC.settings.set('fontScale', 1.2);
  assert.equal(CC.settings.get('fontScale'), 1, 'the refused value must roll back');
  assert.equal(doc.documentElement.style.props['--font-scale'], '1',
    'the CSS variable must describe the value that is actually stored, not the one that was refused');
});

test('a refused reset keeps the settings the device holds', function () {
  const CC = boot();
  CC.settings.set('hideAnime', true);
  const raw = CC.__storage.data['ccloud.settings'];
  const device = refuseWrites(relaunch(CC));
  device.settings.reset();
  assert.equal(device.settings.get('hideAnime'), true, 'a reset the device refused must not pretend');
  assert.equal(device.__storage.data['ccloud.settings'], raw, 'and must not rewrite the stored document');
  assert.equal(device.writes.failed(), true);
});

// ---------------------------------------------------------------------------
// 3. refusing a write costs nothing that was already there
// ---------------------------------------------------------------------------

test('a refused favourites write leaves every other stored key byte-identical', function () {
  const CC = boot();
  CC.settings.set('appearance', 'light');
  CC.history.record(movie(61), { progress: 0.3 });
  CC.store.set('liveCatalog', 'a-document');
  const snapshot = Object.assign({}, CC.__storage.data);
  const device = refuseWrites(boot());
  device.__storage.data = Object.assign({}, snapshot);
  device.favorites.toggle(movie(62));
  assert.deepEqual(device.__storage.data, snapshot,
    'no key may be dropped, trimmed or rewritten to make room for a write the device refused');
  assert.equal(device.favorites.count(), 0);
});

// ---------------------------------------------------------------------------
// 4. the recorder describes the attempt, not the last disaster
// ---------------------------------------------------------------------------

test('the write recorder describes only the most recent attempt', function () {
  const CC = boot();
  assert.equal(CC.writes.failed(), false, 'a store that has never written yet reports no fault');
  CC.settings.set('fontScale', 1.1);
  assert.equal(CC.writes.last().landed, true);
  refuseWrites(CC);
  CC.favorites.toggle(movie(71));
  assert.equal(CC.writes.failed(), true);
  assert.equal(CC.writes.last().key, 'favorites');
  CC.__storage.refuseWrites = false;
  CC.settings.set('fontScale', 1.2);
  assert.equal(CC.writes.failed(), false,
    'a later landed write must clear the fault, or a screen would keep reporting a stale failure');
  assert.equal(CC.writes.last().key, 'settings');
});

test('history keeps trimming to eighty entries and reports the trimmed write as landed', function () {
  const CC = boot();
  for (let i = 1; i <= 85; i++) CC.history.record(movie(100 + i), { progress: 0.1 });
  assert.equal(CC.history.entries().length, 80, 'the existing history cap is unchanged by this slice');
  assert.equal(CC.writes.failed(), false, 'a write this size still lands');
  assert.equal(CC.history.entries()[0].item.id, 185, 'and the newest entry still leads');
});

// ---------------------------------------------------------------------------
// 5. the fault reaches the viewer
// ---------------------------------------------------------------------------

// These three are static wiring assertions, in the same style as the module-registration checks in
// `Tests/webos/live_catalog_store.test.js`: no webOS screen can be booted inertly here (each one needs the
// whole page and a focus manager), so what is pinned is that the disclosure exists and that every screen with
// an explicit write action routes through it. Whether the toast actually renders on a TV is NOT VERIFIED and
// stays with the device pass.
test('the disclosure exists in one place and names the rollback truthfully', function () {
  const ui = fs.readFileSync(path.join(JS_DIR, 'ui.js'), 'utf8');
  assert.match(ui, /toastWriteFault:\s*function/, 'ui.js must own the one toast for a refused write');
  assert.match(ui, /CC\.writes\.failed\(\)/, 'the toast must be gated on the recorder, not on a guess');
  assert.match(ui, /CC\.writes\.message/, 'and must speak the copy the stores produced');
});

test('every screen with an explicit write action asks the recorder before claiming success', function () {
  const screens = {
    'screens/detail.js': ['CC.favorites.toggle'],
    'screens/library.js': ['opts.clear()'],
    'screens/settings.js': ['CC.favorites.clear()', 'CC.history.clear()', 'CC.settings.reset()']
  };
  for (const file of Object.keys(screens)) {
    const src = fs.readFileSync(path.join(JS_DIR, file), 'utf8');
    for (const call of screens[file]) {
      assert.ok(src.indexOf(call) !== -1, file + ' no longer performs ' + call + '; update this list');
    }
    assert.ok(src.indexOf('CC.ui.toastWriteFault()') !== -1,
      file + ' writes through a store it never asks about, so a refusal would stay silent');
  }
});

test('the settings screen re-reads stored values instead of trusting the click', function () {
  const src = fs.readFileSync(path.join(JS_DIR, 'screens/settings.js'), 'utf8');
  assert.match(src, /CC\.settings\.get\(key\)/,
    'chips and toggles must follow the store after a write, or a rollback leaves the screen lying');
  assert.match(src, /CC\.settings\.get\('fontScale'\)/,
    'the font-scale stepper must print the stored scale, not the requested one');
});

// ---- the multi-source toggle is a stored setting, not a screen state (task #68, W3) ----

// Every settings case above this line is about a write the device refused. None of them says that a write the
// device *accepted* can outlive the process that made it, which is the half a viewer actually depends on: turn
// the catalog join off in the living room, switch the TV off, and it must still be off tomorrow. `screens/live.js`
// reads this key at call time, so a flag that lived only in memory would silently return on every relaunch.
//
// Three separable claims are checked, because each has its own way of passing for the wrong reason. A `set` and a
// `get` inside one boot would pass with the value held only in the in-memory object, so the bytes under
// `ccloud.settings` are parsed and compared. A `get` after `relaunch` would pass on a document that stored the
// four characters `true` or the string `'false'`, so the parsed type is asserted too. And `Object.assign` in
// `store.js` puts `DEFAULTS` underneath the stored document, which means a stored `false` beating the default
// `true` is a property of that merge order rather than of this test — so the default half is read from a boot
// with no document at all, where the key exists in memory and nowhere in storage, and the persisted half is read
// back from a relaunch over the same storage double.
//
// The key name is written literally here, which the three-site contract in
// `Tests/webos/live_multi_source.test.js` exists to avoid: this file owns the persistence seam, and the shared-name
// assertions live there so a rename reddens one named contract rather than every file that spells the key.
test('a stored multi-source off survives a relaunch and beats the default on', function () {
  const fresh = boot();
  assert.equal(
    fresh.settings.get('liveMultiSource'),
    true,
    'with no stored document at all the flag reads on: the default-on the owner ratified on 2026-11-29 is a ' +
    'property of this merge, and §52 repeats it at the live screen read rather than relying on it alone'
  );
  assert.equal(
    fresh.__storage.data['ccloud.settings'],
    undefined,
    'and that reading is the default, not a document this boot wrote to look like one'
  );

  const CC = boot();
  assert.equal(
    CC.settings.set('liveMultiSource', false),
    true,
    'the device has to accept the change before anything can persist through it'
  );
  assert.equal(CC.writes.failed(), false, 'and the recorder must say the write landed');

  const stored = CC.__storage.data['ccloud.settings'];
  assert.equal(typeof stored, 'string',
    'a write the store reports as landed has to leave a document behind, not only a new in-memory value');
  assert.equal(typeof JSON.parse(stored).liveMultiSource, 'boolean',
    'the document must hold a boolean, because `screens/live.js:97` compares with `!== false` and a stored string "false" would switch the join on');
  assert.equal(JSON.parse(stored).liveMultiSource, false, 'the bytes under ccloud.settings say off');

  const relaunched = relaunch(CC);
  assert.equal(relaunched.settings.get('liveMultiSource'), false,
    'a relaunch reads the stored off, so DEFAULTS did not shadow the viewer\'s choice');
  assert.equal(relaunched.writes.failed(), false, 'reading is not writing: a clean relaunch records no fault');

  // The other direction, so the case is about persistence rather than about one value happening to stick.
  assert.equal(relaunched.settings.set('liveMultiSource', true), true);
  assert.equal(JSON.parse(relaunched.__storage.data['ccloud.settings']).liveMultiSource, true);
  assert.equal(
    relaunch(relaunched).settings.get('liveMultiSource'),
    true,
    'and on survives a relaunch exactly the way off does'
  );
});

// ---- the settings broadcast reports storage, never the click (task #79, R2) ------------------------------

// Two halves of this rule are already pinned in this file and are not restated: `:259` proves that a favourite
// write that lands still notifies, and `:334` proves that a refused settings change notifies nobody. What neither
// one says is *what a settings listener is allowed to read when it is told*, and that is the part a subscriber
// depends on. `store.js:72` fires after `persist` has accepted the bytes, and `store.js:82` does the same for a
// reset; a writer that flipped back to the older order (mutate, broadcast, then ask) would keep both cases above
// green while handing every subscriber a number the device had not agreed to hold. So the assertions below read
// the store and the write recorder from *inside* the callback, which is the only place that can tell those two
// orders apart.
//
// The clamp at `store.js:63` gets used as the witness rather than tested again: a caller that asks for `2` gets
// `1.3` stored, so a broadcast that reported the requested value would be a promise about a number no document
// contains. That is the difference between notifying "settings changed" and notifying "this is what changed to",
// and a subscriber that re-reads inside the callback is the only shape that can be checked for it here.
//
// The last two assertions are about a shape, not a behavior, and they exist because nothing in the shipped app
// registers a settings subscriber at all: `grep -rn "settings\.onChange" webos_app/app` answers nothing, the
// definition being `onChange:` at `store.js:85`. `listeners()` at `store.js:3-9` is push-only: `add` appends and
// no API removes, so a screen that subscribed from inside its own `render` would keep one closure per visit for
// the life of the page. That is what the two live subscribers already do — `screens/library.js:34` subscribes
// from inside the `render` at `:6`, once for favourites (`:48`) and once for history (`:57`) — and it costs only
// redundant repaints, because the callback re-checks the current route at `library.js:35-36` before painting.
// The assertion here is that no removal seam exists, so whoever registers the first settings subscriber has to
// read this paragraph instead of copying that idiom blind. Whether a screen should re-render on a settings change
// at all is a UI question this suite cannot answer and does not claim: NOT VERIFIED. §46 of the plan records why
// the live screen needs no subscriber today, which is that it re-reads the flag at call time.

test('a settings listener hears the value that landed, and never hears one that rolled back', function () {
  const CC = boot();
  const heard = [];
  let fired = 0;
  CC.settings.onChange(function () {
    fired += 1;
    heard.push({ scale: CC.settings.get('fontScale'), last: CC.writes.last(), failed: CC.writes.failed() });
  });

  assert.equal(CC.settings.set('fontScale', 1.2), true, 'the device accepts the first write');
  assert.equal(fired, 1, 'a landed settings write notifies exactly once');
  assert.deepEqual(heard[0], { scale: 1.2, last: { key: 'settings', landed: true }, failed: false },
    'inside the callback the store and the recorder must already describe the write that just landed');

  // The clamped ask: the broadcast must carry the stored reconciliation, not the request.
  CC.settings.set('fontScale', 2);
  assert.equal(fired, 2, 'a clamped value that still lands is still one notified change');
  assert.equal(heard[1].scale, 1.3, 'a listener must not be told about a scale the device cannot hold');
  assert.equal(CC.__storage.data['ccloud.settings'].includes('"fontScale":1.3'), true,
    'and the stored document is what the callback reported, not the requested 2');

  // `reset` fires from its own site (`store.js:82`), so a subscriber cannot be notified about only half of the
  // ways the settings document changes.
  let late = 0;
  CC.settings.onChange(function () { late += 1; });
  assert.equal(late, 0, 'a listener registered after two writes hears neither of them');
  CC.settings.reset();
  assert.equal(fired, 3, 'a landed reset notifies the same way a landed set does');
  assert.equal(heard[2].scale, 1, 'and the subscriber reads the defaults the reset actually stored');
  assert.equal(late, 1, 'both registrants hear it: the broadcast fans out, it does not hand off');

  // Now the rollback half, in a session that already has notified listeners: the refused edit may not reach them.
  refuseWrites(CC);
  assert.equal(CC.settings.set('fontScale', 1.15), false);
  assert.equal(fired, 3, 'a write the device refused adds no notification');
  assert.equal(heard.length, 3, 'no listener is invoked, so no rolled-back value can be observed as a change');
  assert.equal(late, 1);
  assert.equal(CC.settings.get('fontScale'), 1, 'the in-memory setting matches the document again');
  assert.equal(CC.__storage.data['ccloud.settings'].includes('"fontScale":1.15'), false,
    'the refused number is in neither the memory nor the bytes');
  assert.equal(CC.writes.failed(), true, 'the refusal is still recorded for a caller that asks');

  // The shape a future subscriber has to design around.
  assert.equal(CC.settings.removeOnChange, undefined,
    'listeners are push-only: there is no unsubscribe, so a per-render subscribe would leak');
  assert.equal(typeof CC.settings.onChange, 'function', 'the seam itself stays available');
});

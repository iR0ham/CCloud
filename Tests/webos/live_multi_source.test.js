/* Task #66 (backlog item #57): the webOS read-path parity slice.
 *
 * `flutter_app/lib/core/live_multi_source.dart` has had a production call site since slice S2; this port had the
 * two halves and nothing joining them — `git grep -n liveCatalogStore liveSourceComposer -- webos_app` returns
 * only the two definitions, so no webOS screen could compose a stored catalog into the Iranian live list. This
 * suite pins the join (`webos_app/app/js/live_multi_source.js`) against the same ten shared fixture bytes the
 * Dart and Swift suites read, and it pins them at the *read-path* boundary: what a screen may ask for, what it
 * gets back, and what it may say out loud.
 *
 * Three things this suite deliberately does not do:
 *
 *  * It writes nothing. The slice is a read path, so there is no save case, no clear case, and no success toast;
 *    instead, one test proves the whole read leaves storage byte-identical, which is the property a save-capable
 *    screen would need and this one does not have.
 *  * It stubs only the seam. `CC.liveCatalogStore`, `CC.liveSourceComposer`, `CC.playlistContracts` and
 *    `CC.faDigits` are the shipping implementations, booted in `index.html` order into a sealed scope, exactly
 *    as `Tests/webos/live_catalog_store.test.js` and `Tests/webos/live_source_composer.test.js` do. A fake store
 *    appears in exactly two kinds of case — the gate cases, where the point is that `load` is never reached, and
 *    a read or join that throws, which no real seam can be asked to produce on demand.
 *  * It does not pretend to render a screen. The committed harness seals `document`, and its DOM double has
 *    `documentElement` and `createElement` only (`Tests/webos/store_writes.test.js:100-112`), so no test here
 *    boots `screens/live.js`. What the two glue cases check instead is the shipped source text: that the wrapper
 *    runs in the success path before the list is adopted, that the catch clears both note fields and repaints,
 *    and that the note paragraph sits between the search bar and the grid and is not focusable. Those are the
 *    lines a later edit can silently delete; what they *look like* on a 1280x720 TV is device-only and stays
 *    recorded as NOT VERIFIED in `EXECUTION_LOG.md`.
 *
 * The Persian copy is never retyped here, and that is deliberate: the three sentences are read out of
 * `flutter_app/lib/core/live_multi_source.dart` at run time and compared to the module's own constants, so the
 * test states the contract it is named for («identical code points») instead of restating one port's wording in
 * another port's file. A rewording of both files together stays green, which is correct; a rewording of one
 * goes red. The ZWNJ and Arabic-form checks are the residual shape guards that comparison alone cannot make.
 *
 * Falsifiability, per group (each mutation applied, run, and reverted; literal RED output and revert proofs are
 * in the `EXECUTION_LOG.md` entry for task #66): moving `store.load()` above the flag gate reddens the two gate
 * cases; comparing `outcome.message` with a literal instead of the mirrored constant reddens the size case;
 * returning a copy of the caller's list instead of the array itself reddens the three identity cases; summing
 * every issue code instead of the refusal word reddens the count case *and* the fold-gap case, which is why both
 * are here; deleting either clearing line in the `catch` reddens the glue case; and rewriting one Persian code
 * point in the module reddens the cross-port copy case.
 */
'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const ROOT = path.resolve(__dirname, '../..');
const JS_DIR = path.join(ROOT, 'webos_app', 'app', 'js');
const INDEX_HTML = path.join(ROOT, 'webos_app', 'app', 'index.html');
const FIXTURE_PATH = path.join(ROOT, 'Tests', 'fixtures', 'live-composer', 'composer_cases.json');
const DART_WRAPPER = path.join(ROOT, 'flutter_app', 'lib', 'core', 'live_multi_source.dart');
const CEILING_SUITE = path.join(__dirname, 'language_ceiling.test.js');

const STORE_MODULE = 'live_catalog_store.js';
const COMPOSER_MODULE = 'live_source_composer.js';
const MODULE = 'live_multi_source.js';
const LIVE_SCREEN = 'screens/live.js';

// Task #68 (W2): the one name the three webOS sites share. Before this round the file asserted each site with its
// own copy of the string, so a rename at one site could still read as «present» because the same text survived
// somewhere else in the same file. Everything that compares keys now goes through this constant, and the literal
// only ever appears here.
const MULTI_SOURCE_KEY = 'liveMultiSource';

// The exact `enabled` initializer the live screen has to hand the wrapper (task #68, W1). `=== true` rather than a
// truthiness test is §26.4 D3's rule: a stored value that is not the boolean true must not switch the join on.
const ENABLED_ARGUMENT = "CC.settings.get('" + MULTI_SOURCE_KEY + "') === true";

// The modules this slice needs, in `index.html` order: the eight the two seam suites already boot, plus the
// wrapper on top. Keeping the list identical to `Tests/webos/live_catalog_store.test.js:37-46` is the point —
// a device that boots one of these suites boots the same stack.
const MODULES = [
  'util.js',
  'playlist_contracts.js',
  'playlist_parser.js',
  'channel_identity.js',
  'unified_catalog.js',
  'builtin_catalog_adapter.js',
  STORE_MODULE,
  COMPOSER_MODULE,
  MODULE
];

const SEALED_GLOBALS = [
  'window', 'localStorage', 'sessionStorage', 'indexedDB', 'document', 'navigator', 'location',
  'fetch', 'XMLHttpRequest', 'WebSocket', 'TextEncoder', 'URL', 'URLSearchParams',
  'require', 'process', 'Buffer', 'global', 'globalThis'
];

function fakeStorage() {
  const data = {};
  return {
    data: data,
    getItem: function (key) {
      return Object.prototype.hasOwnProperty.call(data, key) ? data[key] : null;
    },
    setItem: function (key, value) { data[key] = String(value); },
    removeItem: function (key) { delete data[key]; }
  };
}

function loadInto(scope, storage, moduleName) {
  const file = path.join(JS_DIR, moduleName);
  assert.ok(fs.existsSync(file), moduleName + ' is missing; task #66 owns this file or its dependency');
  const source = fs.readFileSync(file, 'utf8');
  // See `Tests/webos/live_catalog_store.test.js:94-103`: sealing `window` as a parameter breaks the bare-`CC`
  // aliasing `util.js` relies on, so the shim recreates it above each module body.
  const body = '"use strict";\nvar CC = window.CC = window.CC || {};\n' + source;
  const factory = Function.apply(null, SEALED_GLOBALS.concat([body]));
  const values = SEALED_GLOBALS.map(function (key) {
    if (key === 'window') return scope;
    if (key === 'localStorage') return storage;
    return undefined;
  });
  try {
    factory.apply(null, values);
  } catch (error) {
    assert.fail(moduleName + ' could not be evaluated inertly: ' + error.message);
  }
  return scope;
}

function boot() {
  const storage = fakeStorage();
  const scope = {};
  for (const name of MODULES) loadInto(scope, storage, name);
  assert.ok(scope.CC, 'the modules attached no CC namespace to window');
  assert.ok(scope.CC.liveMultiSource, 'the wrapper never attached itself');
  assert.equal(typeof scope.CC.liveMultiSource.read, 'function', 'the wrapper exports no read()');
  return {
    CC: scope.CC,
    storage: storage,
    multi: scope.CC.liveMultiSource,
    store: scope.CC.liveCatalogStore,
    composer: scope.CC.liveSourceComposer,
    contracts: scope.CC.playlistContracts,
    parser: scope.CC.playlistParser,
    rawKey: 'ccloud.' + scope.CC.liveCatalogStore.key
  };
}

function fixture() {
  assert.ok(fs.existsSync(FIXTURE_PATH), 'the shared composer fixture is missing');
  return JSON.parse(fs.readFileSync(FIXTURE_PATH, 'utf8'));
}

const SHARED = fixture();
const ROW_GROUPS = SHARED.rows;
const cases = SHARED.cases.filter(function (entry) { return entry && typeof entry === 'object'; });

function strings(value) {
  return Array.isArray(value) ? value.filter(function (entry) { return typeof entry === 'string'; }) : [];
}

/** A built-in row in `api.js`'s `normChannel` shape — the same builder `live_source_composer.test.js:189` uses. */
function hostRow(json) {
  const urls = strings(json.streams).map(function (entry) { return entry.trim(); })
    .filter(function (entry) { return entry.length > 0; });
  let primary = '';
  for (const url of urls) {
    if (url.toLowerCase().indexOf('.m3u8') >= 0) { primary = url; break; }
  }
  if (!primary && urls.length) primary = urls[0];
  const name = typeof json.name === 'string' ? json.name : '';
  const nanoid = typeof json.nanoid === 'string' ? json.nanoid : '';
  const country = typeof json.country === 'string' ? json.country : '';
  return {
    nanoid: nanoid,
    name: name,
    streams: urls,
    languages: strings(json.languages),
    country: country,
    isGeoBlocked: json.isGeoBlocked === true,
    stringId: nanoid || (name + '-' + country),
    primaryStream: primary,
    languageLabel: 'label:' + name
  };
}

function rowsFor(groupNames) {
  const out = [];
  for (const groupName of strings(groupNames)) {
    const group = ROW_GROUPS[groupName];
    assert.ok(Array.isArray(group), 'the fixture names a row group that does not exist: ' + groupName);
    for (const json of group) out.push(hostRow(json));
  }
  return out;
}

function rowShape(row) {
  return JSON.stringify({
    nanoid: row.nanoid, name: row.name, streams: row.streams, languages: row.languages,
    country: row.country, isGeoBlocked: row.isGeoBlocked, stringId: row.stringId,
    primaryStream: row.primaryStream, languageLabel: row.languageLabel
  });
}

function shapes(rows) {
  return rows.map(rowShape);
}

function rowNames(rows) {
  return rows.map(function (row) { return row.name; });
}

function caseById(id) {
  const found = cases.filter(function (entry) { return entry.id === id; })[0];
  assert.ok(found, 'the shared fixture no longer carries the ' + id + ' case this suite reads');
  return found;
}

/**
 * Seeds one storage slot the way the shipped app leaves it: `CC.store.set` writes JSON text, so the codec
 * document reaches the raw slot double-encoded. `putRaw` in `live_catalog_store.test.js:219` is the same move.
 */
function putRaw(device, value) {
  device.storage.setItem(device.rawKey, JSON.stringify(value));
}

/** Plants a fixture case's document, in whichever of its three forms the case uses. */
function seedCase(device, caseJson) {
  if (Object.prototype.hasOwnProperty.call(caseJson, 'rawDocument')) {
    putRaw(device, caseJson.rawDocument);
    return;
  }
  if (caseJson.document === null || caseJson.document === undefined) return;
  putRaw(device, device.contracts.encodeState(device.contracts.migrate(JSON.stringify(caseJson.document))));
}

function addressesIn(value) {
  const found = [];
  function walk(node) {
    if (typeof node === 'string') {
      if (node.indexOf('://') !== -1) found.push(node);
      return;
    }
    if (node && typeof node === 'object') {
      for (const key of Object.keys(node)) walk(node[key]);
    }
  }
  walk(value);
  return found;
}

function repeat(unit, times) {
  let out = '';
  for (let i = 0; i < times; i += 1) out += unit;
  return out;
}

// ---- the module's own surface --------------------------------------------------

test('the wrapper attaches to the shared namespace and exports the three stage words and three sentences', function () {
  const device = boot();
  const multi = device.multi;
  assert.deepEqual(
    Object.keys(multi).sort(),
    [
      'countryCode', 'credentialNote', 'messageOversized', 'messageUnavailable', 'noteText',
      'oversizeDiagnostic', 'read', 'stageDegraded', 'stageJoined', 'stageOff'
    ].sort(),
    'the surface is the gate constant, the three stage words, the fixed sentences, the joiner and read, no more'
  );
  const stages = [multi.stageOff, multi.stageJoined, multi.stageDegraded];
  assert.equal(new Set(stages).size, 3, 'a screen branches on the stage, so two stages may not share a word');
  assert.deepEqual(stages, ['off', 'joined', 'degraded'], 'the stage words are the Dart enum\'s own names');
  assert.equal(multi.countryCode, 'IR', 'the gate country is Iran, as D4 ruled');
  assert.notEqual(multi.messageUnavailable, multi.messageOversized, 'the two disclosure reasons are two sentences');
  for (const name of ['read', 'noteText', 'credentialNote']) {
    assert.equal(typeof multi[name], 'function', name + ' is not callable');
  }
  const source = fs.readFileSync(path.join(JS_DIR, MODULE), 'utf8');
  assert.ok(/^window\.CC = window\.CC \|\| \{\};$/m.test(source), 'the wrapper attaches to CC instead of replacing it');
});

// ---- the copy contract (interface item 7) --------------------------------------

test('the webOS sentences are the Flutter sentences, code point for code point', function () {
  const device = boot();
  const dart = fs.readFileSync(DART_WRAPPER, 'utf8');
  const unavailable = dartLiteral(dart, 'liveMultiSourceUnavailableMessage');
  const oversized = dartLiteral(dart, 'liveCatalogOversizedMessage');
  const template = dartNoteTemplate(dart);

  assert.ok(unavailable.length > 0 && oversized.length > 0 && template.length > 0, 'a Dart extraction came back empty');
  assert.equal(device.multi.messageUnavailable, unavailable, 'the generic unreadable sentence drifted from Flutter');
  assert.equal(device.multi.messageOversized, oversized, 'the size sentence drifted from Flutter');
  assert.equal(
    device.multi.credentialNote(2),
    template.split('${faDigits(refusals)}').join(device.CC.faDigits(2)),
    'the withheld-address line drifted from Flutter, digit prefix and spacing included'
  );
  assert.equal(
    device.multi.credentialNote(0),
    template.split('${faDigits(refusals)}').join(device.CC.faDigits(0)),
    'the sentence builder itself is total; only the view decides that zero is never shown'
  );

  // Shape guards the comparison cannot make: the file's own text, not just the three constants. Written with
  // escapes on purpose — an invisible ZWNJ or RTL mark inside a test source line is unauditable.
  const source = fs.readFileSync(path.join(JS_DIR, MODULE), 'utf8');
  assert.equal(source.match(/[\u064A\u0643]/g), null, 'Arabic-form yeh/keheh are not this app\'s letters');
  assert.ok((source.match(/\u200C/g) || []).length > 0, 'the approved copy is built on ZWNJ, so a retyped copy would lose it');
  assert.equal(source.indexOf('\u200F'), -1, 'no right-to-left mark is smuggled into the copy');
  assert.equal(source.indexOf('\u202B'), -1, 'and no directional embedding either');
});

test('the mirrored seam diagnostic is the literal the seam really emits', function () {
  const device = boot();
  const storeSource = fs.readFileSync(path.join(JS_DIR, STORE_MODULE), 'utf8');
  const anchor = 'var MESSAGE_OVERSIZE =';
  const from = storeSource.indexOf(anchor);
  assert.notEqual(from, -1, 'the seam no longer names its oversized diagnostic where this comparison reads it');
  const literals = storeSource.slice(from, storeSource.indexOf(';', from)).match(/'([^']*)'/g);
  assert.ok(literals && literals.length === 1, 'the seam diagnostic extraction found ' + (literals || []).length + ' literals');
  assert.equal(
    device.multi.oversizeDiagnostic,
    literals[0].slice(1, -1),
    'the wrapper compares the seam\'s fixed diagnostic symbol to symbol, so if the seam rewords it this mirror has to move with it'
  );
  assert.equal(device.multi.oversizeDiagnostic.indexOf('http'), -1, 'the seam diagnostic carries no document text');
});

// ---- A1, A2: the gates close before storage ------------------------------------

test('A1 an off flag hands back the caller list untouched and reaches no storage', function () {
  const device = boot();
  const reads = { load: 0 };
  const fake = {
    load: function () { reads.load += 1; return { status: device.store.statusOk, state: {}, message: null }; }
  };
  const built = rowsFor(['builtIn']);
  const view = device.multi.read({ countryCode: 'IR', enabled: false, channels: built, store: fake });
  assert.equal(view.stage, device.multi.stageOff, 'an off flag is not a join and not a failure');
  assert.strictEqual(view.rows, built, 'the caller\'s own array is what the screen renders');
  assert.equal(view.status, null, 'nothing was read, so the wrapper has no verdict to report');
  assert.equal(view.message, null, 'an off flag owes the user no sentence');
  assert.equal(view.credentialNote, null, 'and no count line either');
  assert.equal(reads.load, 0, 'the gate has to close before the seam is asked for anything');
});

test('A2 a non-Iran country hands back the caller list untouched and reaches no storage', function () {
  const device = boot();
  const reads = { load: 0 };
  const fake = {
    load: function () { reads.load += 1; return { status: device.store.statusOk, state: {}, message: null }; }
  };
  const built = rowsFor(['builtIn']);
  for (const code of ['GB', 'gb', 'us', '']) {
    const view = device.multi.read({ countryCode: code, enabled: true, channels: built, store: fake });
    assert.equal(view.stage, device.multi.stageOff, (code || '(empty)') + ' is not the Iranian pane');
    assert.strictEqual(view.rows, built, 'the caller\'s array survives an inapplicable country');
  }
  assert.equal(reads.load, 0, 'no country other than Iran may cost a storage read');
  const ir = device.multi.read({ countryCode: 'ir', enabled: true, channels: built, store: fake });
  assert.equal(ir.stage, device.multi.stageJoined, 'the country code is case-folded, like the Dart gate');
  assert.equal(reads.load, 1, 'and that fold is what let the Iranian pane through to exactly one read');
});

// ---- A3: the empty device -----------------------------------------------------

test('A3 a device that never stored a catalog joins to the same list and owes no sentence', function () {
  const device = boot();
  const built = rowsFor(['builtIn']);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
  assert.equal(view.stage, device.multi.stageJoined, 'an absent document is the designed normal case, not a failure');
  assert.equal(view.status, device.store.statusAbsent, 'the seam\'s own word is passed through, not re-derived');
  assert.equal(view.message, null, 'a user whose setup is fine is not warned');
  assert.equal(view.credentialRefusals, 0, 'nothing was withheld from an empty catalog');
  assert.equal(view.credentialNote, null, 'and the count line is absent, not empty');
  assert.deepEqual(rowNames(view.rows), rowNames(built), 'the built-in rows are the whole list');
  assert.equal(device.store.hasStored(), false, 'reading a fresh device wrote nothing');
});

// ---- A4, A5, A6: the fail-open paths ------------------------------------------

test('A4 undecodable bytes degrade to the caller list, disclosed, with the document left where it is', function () {
  const device = boot();
  const corrupt = caseById('corrupt-document');
  seedCase(device, corrupt);
  const bytesBefore = device.storage.getItem(device.rawKey);
  const built = rowsFor(corrupt.rows);
  const snapshot = shapes(built);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
  assert.equal(view.stage, device.multi.stageDegraded, 'a document this build cannot read is a degradation');
  assert.equal(view.status, device.store.statusCorrupt, 'and the seam\'s word, not a wrapper-invented one');
  assert.equal(view.message, device.multi.messageUnavailable, 'the generic unreadable sentence');
  assert.deepEqual(shapes(view.rows), snapshot, 'the rows on screen are identical to the caller\'s list');
  assert.strictEqual(view.rows, built, 'and they are the caller\'s array, so no screen can be handed a rebuilt list');
  assert.equal(device.store.hasStored(), true, 'rule 2: an unreadable document is reported, never cleared');
  assert.equal(device.storage.getItem(device.rawKey), bytesBefore, 'the stored bytes survived the read unchanged');
});

test('A5 a document over the ceiling gets the size sentence, not the generic one', function () {
  const device = boot();
  const base = caseById('user-only-row');
  const state = device.contracts.migrate(JSON.stringify(base.document));
  assert.equal(state.members.length, 1, 'the fixture document this case inflates has one member');
  // 'گ' costs two UTF-8 bytes, so this clears the ceiling without building a megabyte of text.
  state.members[0].displayName = state.members[0].displayName + repeat('گ', Math.floor(device.store.maxDocumentBytes / 2) + 64);
  const text = device.contracts.encodeState(state);
  assert.ok(
    Buffer.byteLength(text, 'utf8') > device.store.maxDocumentBytes,
    'the planted document is over the ceiling the seam publishes, or the gate was never exercised'
  );
  putRaw(device, text);
  const built = rowsFor(base.rows);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
  assert.equal(view.stage, device.multi.stageDegraded);
  assert.equal(view.status, device.store.statusCorrupt, 'the ceiling verdict is the seam\'s existing corrupt word');
  assert.equal(view.message, device.multi.messageOversized, 'the size reason, chosen from the seam\'s own diagnostic');
  assert.notEqual(view.message, device.multi.messageUnavailable, 'the two reasons are not the same sentence');
  assert.strictEqual(view.rows, built, 'the oversized document cost the viewer nothing but the merge');
  assert.equal(device.store.hasStored(), true, 'the bytes stay for the build that can read them');
  for (const address of addressesIn(base.document)) {
    assert.equal(view.message.indexOf(address), -1, 'the sentence does not name the stored address ' + address);
  }
  assert.equal(view.message.indexOf('://'), -1, 'and carries no authority of its own');
});

test('A6 a throwing read degrades with no verdict, and no exception reaches the screen', function () {
  const device = boot();
  const built = rowsFor(['builtIn']);
  const fake = { load: function () { throw new Error('storage answered a different shape'); } };
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built, store: fake });
  assert.equal(view.stage, device.multi.stageDegraded);
  assert.equal(view.status, null, 'the seam reached no verdict, so none is invented');
  assert.equal(view.message, device.multi.messageUnavailable);
  assert.strictEqual(view.rows, built, 'a crashing read costs the viewer their list nothing');
});

test('a throwing join degrades too, and keeps the verdict the read did reach', function () {
  const device = boot();
  const built = rowsFor(['builtIn']);
  const fakeComposer = {
    compose: function () { throw new Error('the composer met a document shape it did not expect'); }
  };
  const fake = {
    load: function () { return { status: device.store.statusOk, state: device.contracts.emptyState(), message: null }; }
  };
  const view = device.multi.read({
    countryCode: 'IR', enabled: true, channels: built, store: fake, composer: fakeComposer
  });
  assert.equal(view.stage, device.multi.stageDegraded, 'a join that cannot run is disclosed, not swallowed');
  assert.equal(view.status, device.store.statusOk, 'the read itself did succeed, and the view says so');
  assert.equal(view.message, device.multi.messageUnavailable);
  assert.strictEqual(view.rows, built);
});

// The last fail-open guard in the wrapper is about a *result*, not an exception, and no committed input reaches
// it: the composer starts its output from the caller's rows and only ever adds to them
// (`live_source_composer.js:522-538`). So it is exercised against a composer double, which is what proves the
// wrapper would survive such a result, and stated here as what it is not: a proof that the real join can
// produce one. The Dart port carries the same label at `live_multi_source.dart:219-226`.
test('a join that answers with nothing over a non-empty list is refused, not shown', function () {
  const device = boot();
  const built = rowsFor(['builtIn']);
  assert.ok(built.length > 0, 'the guard needs a non-empty caller list to protect');
  const fake = {
    load: function () { return { status: device.store.statusOk, state: device.contracts.emptyState(), message: null }; }
  };
  const fakeComposer = { compose: function () { return { rows: [], issues: [] }; } };
  const view = device.multi.read({
    countryCode: 'IR', enabled: true, channels: built, store: fake, composer: fakeComposer
  });
  assert.equal(view.stage, device.multi.stageDegraded, 'an empty answer over a real list is the empty screen D3 forbids');
  assert.strictEqual(view.rows, built, 'and the caller\'s own list is what comes back instead');
  assert.equal(view.message, device.multi.messageUnavailable, 'stated, not swallowed');
});

test('the read path writes nothing: a composed list leaves the stored document byte-identical', function () {
  const device = boot();
  const stored = caseById('duplicate-name-merged');
  seedCase(device, stored);
  const bytesBefore = device.storage.getItem(device.rawKey);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: rowsFor(stored.rows) });
  assert.equal(view.stage, device.multi.stageJoined, 'the join ran, so this is not a vacuous pass');
  assert.equal(device.storage.getItem(device.rawKey), bytesBefore, 'composing for a display pass must not persist');
  assert.equal(Object.keys(device.storage.data).length, 1, 'and it must not create a second key either');
});

// ---- A7, A8, A9: what the join produced ---------------------------------------

test('A7 a stored row the built-in list lacks lands in the composed list', function () {
  const device = boot();
  const stored = caseById('user-only-row');
  seedCase(device, stored);
  const built = rowsFor(stored.rows);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
  assert.equal(view.stage, device.multi.stageJoined);
  assert.equal(view.status, device.store.statusOk, 'a readable document reports the seam\'s ok verdict');
  assert.notEqual(rowNames(view.rows).indexOf('BBC Persian'), -1, 'the fixture\'s own user-only row reached the list');
  assert.equal(view.rows.length, stored.expect.rowCount, 'and the shared fixture\'s row count is what the screen sees');
  assert.notEqual(view.rows, built, 'a real join is a new list, not the caller\'s array');
  assert.equal(view.message, null, 'a join that added a channel is not a degradation');
});

test('A8 the count line counts withheld addresses and carries no address text', function () {
  const device = boot();
  const stored = caseById('sole-credential-url');
  seedCase(device, stored);
  const built = rowsFor(stored.rows);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
  assert.equal(view.stage, device.multi.stageJoined);
  assert.equal(view.credentialRefusals, 1, 'the fixture withholds exactly one stored address');
  assert.equal(view.credentialNote, device.multi.credentialNote(1), 'the view\'s line is the module\'s own sentence');
  assert.equal(
    view.credentialNote.indexOf(device.CC.faDigits(1)),
    0,
    'the line leads with the count in the app\'s digit convention'
  );
  assert.equal(view.credentialNote.indexOf('http'), -1, 'no scheme');
  assert.equal(view.credentialNote.indexOf('://'), -1, 'no authority');
  assert.equal(view.credentialNote.indexOf('SECRETVALUE'), -1, 'and never the credential marker itself');
  for (const address of addressesIn(stored.document)) {
    assert.equal(view.credentialNote.indexOf(address), -1, 'the withheld address must not be named');
  }
  assert.equal(view.message, null, 'a join that withheld an address still ran');
});

test('A9 a join that withheld nothing has no count line at all', function () {
  const device = boot();
  const stored = caseById('duplicate-name-merged');
  seedCase(device, stored);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: rowsFor(stored.rows) });
  assert.equal(view.credentialRefusals, 0);
  assert.equal(view.credentialNote, null, 'zero is not rendered as «۰ نشانی», it is not rendered');
  assert.equal(device.multi.noteText(view.message, view.credentialNote), '', 'and the screen shows an empty note');
});

test('the count sums only refusals, so a fold-gap diagnostic never inflates it', function () {
  const device = boot();
  const stored = caseById('fold-gap-diagnostic');
  seedCase(device, stored);
  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: rowsFor(stored.rows) });
  assert.equal(view.stage, device.multi.stageJoined);
  assert.ok(
    stored.expect.issueCounts[device.composer.issueFoldGap] > 0,
    'the case has to carry a non-refusal issue, or this test pins nothing'
  );
  assert.equal(view.credentialRefusals, 0, 'a measured normalisation gap is not a withheld address');
  assert.equal(view.credentialNote, null, 'so the user is owed no line about addresses');
});

test('a secret-ref exclusion is recorded, and the count never reads it as a refusal', function () {
  // The tenth fixture case drops a whole source for carrying `streamSecretRef` while its stored address stays clean,
  // so the exclusion happens before the sensitive-URL branch can run: an address the document never held was not
  // withheld from anyone. `refusalCount` filters on `issueSecretRefusal`, read from the composer at call time
  // (`live_multi_source.js:99-108`), so the new code has to leave that count at zero while still being visible in
  // the issue list. Both halves are checked against this port's own composer, not against the fixture's numbers.
  const device = boot();
  const stored = caseById('sole-secret-ref-source');
  seedCase(device, stored);
  const composed = device.composer.compose({
    channels: rowsFor(stored.rows),
    state: device.contracts.migrate(JSON.stringify(stored.document))
  });
  const ofCode = function (code) {
    return composed.issues.filter(function (issue) { return issue.code === code; }).length;
  };
  assert.equal(ofCode(device.composer.issueCredentialExcluded), 1, 'the dropped source leaves exactly one exclusion behind');
  assert.equal(ofCode(device.composer.issueSecretRefusal), 0, 'and not one refusal, which is the whole distinction');

  const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: rowsFor(stored.rows) });
  assert.equal(view.stage, device.multi.stageJoined, 'the join ran, so a zero below is a measured zero');
  assert.equal(rowNames(view.rows).indexOf('BBC Persian'), -1, 'the secret-backed source is genuinely absent');
  assert.equal(view.credentialRefusals, 0, 'yet the disclosure count stays where it was');
  assert.equal(view.credentialNote, null, 'and an exclusion owes the user no address line');
});

// ---- A10, A11: the sweep ------------------------------------------------------

test('A10 no fixture case ever shortens the built-in list', function () {
  for (const caseJson of cases) {
    const device = boot();
    seedCase(device, caseJson);
    const built = rowsFor(caseJson.rows);
    const snapshot = shapes(built);
    const view = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
    const builtNames = rowNames(built);
    const composedNames = rowNames(view.rows);
    assert.ok(
      view.rows.length >= built.length,
      caseJson.id + ': the composed list is shorter than the list it was handed'
    );
    for (const name of builtNames) {
      assert.notEqual(composedNames.indexOf(name), -1, caseJson.id + ': the built-in row ' + name + ' vanished');
    }
    assert.equal(
      view.rows.length === 0 && built.length > 0,
      false,
      caseJson.id + ': the empty screen D3 forbids'
    );
    assert.ok(
      view.stage === device.multi.stageJoined || view.message !== null,
      caseJson.id + ': a degraded list without a sentence is a silent failure'
    );
    assert.equal(
      view.message === null || view.credentialNote === null,
      true,
      caseJson.id + ': one read cannot be both degraded and a join that withheld an address'
    );
    if (caseJson.expect.neutral === true) {
      assert.deepEqual(shapes(view.rows), snapshot, caseJson.id + ': a neutral case must not rewrite rows');
    }
  }
});

test('A11 every path that adds nothing returns the caller array itself', function () {
  const device = boot();
  const built = rowsFor(['builtIn']);
  const off = device.multi.read({ countryCode: 'IR', enabled: false, channels: built });
  assert.strictEqual(off.rows, built, 'off');
  const other = device.multi.read({ countryCode: 'US', enabled: true, channels: built });
  assert.strictEqual(other.rows, built, 'a country the feature does not cover');
  putRaw(device, '{oops');
  const corrupt = device.multi.read({ countryCode: 'IR', enabled: true, channels: built });
  assert.strictEqual(corrupt.rows, built, 'an unreadable document');
  assert.equal(corrupt.stage, device.multi.stageDegraded);
  const fake = { load: function () { throw new Error('device answered nothing at all'); } };
  const crashed = device.multi.read({ countryCode: 'IR', enabled: true, channels: built, store: fake });
  assert.strictEqual(crashed.rows, built, 'a read that never returned');
});

// ---- the note a screen is allowed to show -------------------------------------

test('noteText joins at most the two lines, degradation first, and never a third', function () {
  const device = boot();
  const multi = device.multi;
  assert.equal(multi.noteText(null, null), '', 'nothing to say is an empty paragraph, not the word null');
  assert.equal(multi.noteText(undefined, undefined), '');
  assert.equal(multi.noteText('', ''), '');
  assert.equal(multi.noteText(multi.messageUnavailable, null), multi.messageUnavailable);
  const line = multi.credentialNote(2);
  assert.equal(multi.noteText(null, line), line);
  const both = multi.noteText(multi.messageOversized, line);
  assert.equal(both, multi.messageOversized + ' ' + line, 'the degradation line leads, because it explains the list');
  assert.equal(both.indexOf('http'), -1, 'joining two clean lines cannot introduce an address');
  assert.equal(multi.noteText(line, null), line, 'either half alone still renders, in either argument slot');
  assert.equal(multi.noteText(undefined, line), line, 'a missing argument is not a third state');
});

// ---- A12: no new ceiling debt, so no new LEDGER entry --------------------------

test('A12 the new module and the patched screen are clean under the ceiling union without a LEDGER entry', function () {
  const ceiling = fs.readFileSync(CEILING_SUITE, 'utf8');
  for (const rel of [MODULE, LIVE_SCREEN]) {
    assert.equal(
      new RegExp("'" + rel + "':\\s*\\{").test(ceiling),
      false,
      rel + ' has grown a LEDGER entry, which is the debt this case exists to refuse'
    );
  }
  assert.notEqual(expectedFiles(ceiling).indexOf(MODULE), -1, 'the ceiling walk does not name the new module yet');
  const probes = [
    ['optional chaining', /\?\./], ['nullish coalescing', /\?\?/], ['Array.prototype.flat', /\.flat\(/],
    ['Array.prototype.flatMap', /\.flatMap\(/], ['Array.prototype.includes', /\.includes\(/],
    ['Object.fromEntries', /Object\.fromEntries/], ['Object.entries', /Object\.entries/],
    ['Object.assign', /Object\.assign/], ['globalThis', /\bglobalThis\b/], ['BigInt', /\bBigInt\b/],
    ['logical assignment', /(\|\||&&|\?\?)=/], ['Number.isInteger', /Number\.isInteger/],
    ['String.prototype.padStart', /\.padStart\(/], ['String.prototype.trimStart', /\.trimStart\(/],
    ['arrow function', /=>/], ['template literal', /`/], ['const declaration', /(^|[^\w$.])const\s/],
    ['let declaration', /(^|[^\w$.])let\s/], ['class declaration', /(^|[^\w$.])class\s/],
    ['async function', /(^|[^\w$.])async\s+function/], ['await expression', /(^|[^\w$.])await\s/],
    ['spread or rest operator', /\.\.\./]
  ];
  const hostTokens = [
    'localStorage', 'sessionStorage', 'indexedDB', 'fetch(', 'XMLHttpRequest', 'require(', 'document.',
    'WebSocket', 'new URL(', 'URLSearchParams', 'TextEncoder', 'Date.now(', 'CC.store'
  ];
  for (const rel of [MODULE, LIVE_SCREEN]) {
    const code = codeOnly(fs.readFileSync(path.join(JS_DIR, rel), 'utf8'));
    for (const probe of probes) {
      assert.equal(probe[1].test(code), false, rel + ' uses ' + probe[0] + ', which the bundle-wide walk forbids');
    }
    assert.equal(stringsBlanked(code).match(/#[A-Za-z]/), null, rel + ' declares a private class field');
    for (const token of hostTokens) {
      assert.equal(code.indexOf(token), -1, rel + ' reaches ' + token + ', which belongs to another file');
    }
  }
  const moduleCode = codeOnly(fs.readFileSync(path.join(JS_DIR, MODULE), 'utf8'));
  assert.ok(/\bfor\s*\(/.test(moduleCode), 'the wrapper walks its lists with explicit index loops, like the bundle');
  assert.equal(
    moduleCode.indexOf("'secretStorageUnavailable'"),
    -1,
    'the refusal code is read from the composer\'s exported constant, never restated as a literal here'
  );
  assert.notEqual(moduleCode.indexOf('issueSecretRefusal'), -1, 'and that constant is what the count filters on');
  assert.equal(
    /CC\.(liveCatalogStore|liveSourceComposer|playlistContracts|channelIdentity|unifiedCatalog|playlistParser|faDigits|settings)\s*=/.test(moduleCode),
    false,
    'the wrapper reads its siblings and never rebinds them'
  );
});

// ---- the screen glue (source text; the rendering itself is device-only) --------

test('live.js runs the wrapper in the success path and clears both note fields in its catch', function () {
  const source = fs.readFileSync(path.join(JS_DIR, LIVE_SCREEN), 'utf8');
  const successStart = source.indexOf('.then(function (channels) {');
  const successEnd = source.indexOf('.catch(function (err) {');
  assert.notEqual(successStart, -1, 'the live screen no longer has the fetch callback this slice attaches to');
  assert.ok(successEnd > successStart, 'the read-through has to run before the error path exists');
  const success = source.slice(successStart, successEnd);

  assert.equal(countOccurrences(success, 'CC.liveMultiSource.read('), 1, 'one read per loaded list, not one per repaint');
  assert.notEqual(success.indexOf('CC.liveMultiSource.read('), -1, 'the wrapper is not called at all');
  assert.ok(
    success.indexOf('CC.liveMultiSource.read(') < success.indexOf('allChannels = view.rows'),
    'the screen must adopt the wrapper\'s rows, or the join is computed and thrown away'
  );
  assert.ok(
    success.indexOf('allChannels = view.rows') < success.indexOf('paintChannels();'),
    'the list is composed before it is painted'
  );
  assert.notEqual(success.indexOf('countryCode: selected.code'), -1, 'the gate country is the pane the viewer chose');
  // Task #68 (W1): scraped out of the wrapper call's own argument list, not searched for in the file. The check
  // this replaces was `success.indexOf("CC.settings.get('liveMultiSource')") !== -1`, which a decoy survived: the
  // string could live in the catch path or in an unused local while the call passed `enabled: true`, and the
  // screen would then join a stored catalog for every viewer regardless of the setting.
  const enabled = scrapeReadEnabled(source);
  assert.equal(
    enabled.value,
    ENABLED_ARGUMENT,
    'the flag is read at call time, by the very call that asks the wrapper to join'
  );
  assert.ok(
    enabled.at > enabled.from && enabled.at < enabled.to && enabled.from > enabled.call,
    'and that read sits inside the argument list of the call this suite anchors on, not merely in the same file'
  );
  assert.notEqual(success.indexOf('sourceNote = view.message'), -1, 'the F-a line comes from the view');
  assert.notEqual(success.indexOf('credentialNote = view.credentialNote'), -1, 'and so does the F-b line');

  const failure = source.slice(successEnd, source.indexOf('}', source.indexOf('bindRetry')));
  assert.notEqual(failure.indexOf('sourceNote = null'), -1, 'a degradation sentence must not survive above an error view');
  assert.notEqual(failure.indexOf('credentialNote = null'), -1, 'and neither may the withheld-address line (F-a rule)');
  assert.notEqual(failure.indexOf('paintNote();'), -1, 'clearing the fields has to clear the paragraph too');

  assert.equal(countOccurrences(source, 'id="live-note"'), 1, 'the note is one paragraph, not a growing stack');
  const bar = source.indexOf('class="live-bar"');
  const note = source.indexOf('id="live-note"');
  const grid = source.indexOf('id="live-channels"');
  assert.ok(bar !== -1 && note > bar && note < grid, 'the paragraph sits between the search bar and the grid');
  assert.notEqual(source.indexOf('<p class="about-note" id="live-note"></p>'), -1, 'it is a plain about-note');
  const noteLine = source.slice(source.lastIndexOf('\n', note) + 1, source.indexOf('\n', note));
  assert.equal(noteLine.indexOf('focusable'), -1, 'a paragraph is not a focus stop on a TV');
  assert.equal(noteLine.indexOf('tabindex'), -1, 'and it carries no focus index either');
  assert.notEqual(source.indexOf('channels: list'), -1, 'the player still gets the list that was painted');
  assert.equal(countOccurrences(source, 'paintNote();'), 2, 'the success repaint and the error path are its two callers');
});

test('the flag ships on and the settings screen can turn it back off', function () {
  const store = fs.readFileSync(path.join(JS_DIR, 'store.js'), 'utf8');
  const from = store.indexOf('var DEFAULTS = {');
  assert.notEqual(from, -1, 'store.js no longer declares its defaults where this check reads them');
  const defaults = store.slice(from, store.indexOf('};', from));
  assert.notEqual(defaults.indexOf('liveMultiSource: true'), -1, 'default on is a team leader decision of 2026-11-29 awaiting owner ratification, not an owner ruling');

  const settings = fs.readFileSync(path.join(JS_DIR, 'screens', 'settings.js'), 'utf8');
  assert.notEqual(settings.indexOf("toggleRow('"), -1, 'the settings screen no longer builds toggles');
  assert.equal(
    countOccurrences(settings, "'liveMultiSource'"),
    1,
    'one row for one key, so two switches cannot disagree'
  );
  assert.ok(
    /toggleRow\([^)]*'liveMultiSource'/.test(settings),
    'a default-on feature the user cannot disable is the decision only half implemented'
  );

  const live = fs.readFileSync(path.join(JS_DIR, LIVE_SCREEN), 'utf8');
  // Task #68 (W1), second site: the key the screen reads is compared as the extracted name of the settings call
  // inside the scraped argument list, so a presence check elsewhere in the file can no longer carry this claim.
  const enabled = scrapeReadEnabled(live);
  assert.equal(readKeyOf(enabled.value), MULTI_SOURCE_KEY, 'the screen reads the key the toggle writes');
  assert.ok(
    enabled.at > enabled.from && enabled.at < enabled.to,
    'and it reads it from the wrapper call, which is the only read whose result can change what is painted'
  );
});

// ---- the one key, three sites (task #68, W2) ----------------------------------

// `store.js` defaults it, `screens/settings.js` writes it, `screens/live.js` reads it. Each of the three used to be
// asserted with its own literal in its own test, which proved three files contain a string and proved nothing
// about them agreeing: the copy could be identical while the wiring named different keys. Here each site is located
// without its neighbours (the read by its call argument, the row by its title copy, the default by the DEFAULTS
// key list), the name is extracted from that location, and only then are the three compared — to each other and
// to the one constant this file names. Rename any single site and a different assertion goes red each time,
// which is the point of writing it as a contract instead of three presence checks.
test('one settings key is shared by the default, the row that writes it and the screen that reads it', function () {
  const store = fs.readFileSync(path.join(JS_DIR, 'store.js'), 'utf8');
  const settings = fs.readFileSync(path.join(JS_DIR, 'screens', 'settings.js'), 'utf8');
  const live = fs.readFileSync(path.join(JS_DIR, LIVE_SCREEN), 'utf8');

  const readKey = readKeyOf(scrapeReadEnabled(live).value);
  const rows = toggleRowKeys(settings).filter(function (row) {
    return row.title.indexOf('چندمنبعی') !== -1;
  });
  assert.equal(rows.length, 1, 'exactly one settings toggle carries the multi-source title copy');
  const entries = defaultsEntries(store).filter(function (entry) { return entry.key === readKey; });
  assert.equal(entries.length, 1, 'the key the screen reads has exactly one declared default to fall back on');

  assert.equal(readKey, MULTI_SOURCE_KEY, 'the read moved to its own key name');
  assert.equal(rows[0].key, MULTI_SOURCE_KEY, 'the settings row writes a different key than the screen reads');
  assert.equal(entries[0].key, MULTI_SOURCE_KEY, 'the store defaults a different key than the screen reads');
  assert.equal(
    entries[0].value,
    'true',
    'and the shared key is the one the 2026-11-29 team leader decision defaults on, awaiting owner ratification'
  );
});

// ---- shared fixture guard: this suite reads what the other two ports read ------

test('the fixture this suite sweeps is still the eleven shared cases', function () {
  assert.equal(cases.length, 11, 'this suite\'s sweep is defined by that number');
  const ids = cases.map(function (entry) { return entry.id; });
  for (const id of ['absent-document', 'corrupt-document', 'sole-credential-url', 'sole-secret-ref-source', 'user-only-row', 'fold-gap-diagnostic']) {
    assert.notEqual(ids.indexOf(id), -1, 'the read path needs the ' + id + ' case and it is gone');
  }
});

// ---- registration (index.html) ------------------------------------------------

test('index.html registers the wrapper after the modules it calls and before the screens', function () {
  assert.ok(fs.existsSync(INDEX_HTML), 'the shipped page must exist for a registration check to mean anything');
  const tags = scriptTags(fs.readFileSync(INDEX_HTML, 'utf8'));
  const position = tags.indexOf('js/' + MODULE);
  assert.notEqual(position, -1, MODULE + ' is never loaded by index.html, so the device cannot use it');
  assert.equal(tags.lastIndexOf('js/' + MODULE), position, MODULE + ' must be registered once');
  for (const dependency of [STORE_MODULE, COMPOSER_MODULE, 'playlist_contracts.js']) {
    assert.ok(
      tags.indexOf('js/' + dependency) < position,
      dependency + ' must load before ' + MODULE + ', which calls into it'
    );
  }
  assert.ok(tags.indexOf('js/' + LIVE_SCREEN) > position, 'the live screen reads a wrapper that already exists');
  assert.ok(tags.indexOf('js/app.js') > position, 'screens run after the wrapper exists');
});

// ---- statelessness is a contract, not an implementation detail (task #79, R1) ----------------

// Task #74 found the Swift stack dead, task #76 gave that port a wrapper, and both rounds recorded that the webOS
// wrapper has a caller. Neither round pinned the one property every caller of `read` silently depends on: the read
// keeps no state of its own. The shipped wrapper is stateless by construction today — `live_multi_source.js:129-138`
// takes every input from its argument, the seam is resolved per call at `:140` (`var seam = settings.store ||
// store()`), and `store()` reads `CC.liveCatalogStore` at that moment rather than at load. So this case asks for no
// new behaviour; it closes a hole that a later "optimisation" would walk through. A module-level memo of the last
// view, or a screen that samples the toggle once at module scope instead of per call, would keep every committed
// case above green, because each of them boots a fresh device and reads exactly once. Here one device reads five
// times, and each read changes exactly one thing: the flag off, the flag back, the bytes unreadable, the bytes back.
//
// The flag reaches `read` through the live screen's own spelling, scraped from the shipped file rather than copied:
// `scrapeReadEnabled(live).value` is the text the only call site (`live.js:95-99`) hands the `enabled` field, so the
// case tracks the screen's semantics and not merely its characters — a truthiness read, a cached boolean or a
// different key all land here as well as in the text cases at `:700` and `:793`. What that expression reads is a
// two-line settings double, stated here rather than hidden: `store.js` is not one of the modules this boot loads
// (`:74-84`) and the suite seals `document` on purpose (see the header), while the flag's *persistence* is already
// pinned by the relaunch case at `Tests/webos/store_writes.test.js:472`. That is a division of labour, not a gap.
test('nothing is remembered between reads: the flag, the stored bytes and the note each answer for this call', function () {
  const device = boot();
  assert.equal(device.CC.settings, undefined, 'the booted stack already carries a settings namespace, so the double below would be hiding it');
  const flags = { liveMultiSource: true };
  device.CC.settings = { get: function (key) { return flags[key]; } };
  const enabledExpression = scrapeReadEnabled(fs.readFileSync(path.join(JS_DIR, LIVE_SCREEN), 'utf8')).value;
  const enabledAsScreenComputesIt = function () {
    return Function('CC', 'return (' + enabledExpression + ')')(device.CC);
  };

  const stored = caseById('sole-credential-url');
  seedCase(device, stored);
  const built = rowsFor(stored.rows);

  // Read 1 — toggle on, a stored catalog that joins and withholds one address. Everything below is measured
  // against this, so the case first proves it started from a real join rather than an empty pass.
  assert.equal(enabledAsScreenComputesIt(), true, 'the scraped expression reads the flag the screen holds');
  const on = device.multi.read({ countryCode: 'IR', enabled: enabledAsScreenComputesIt(), channels: built });
  assert.equal(on.stage, device.multi.stageJoined, 'read 1 joined, which is what the next four reads depart from');
  assert.equal(on.status, device.store.statusOk, 'the seam was asked, and answered for this call');
  assert.equal(on.credentialRefusals, 1, 'and one stored address was withheld, so there is a note to lose');
  assert.equal(on.credentialNote, device.multi.credentialNote(1), 'the view carries the count line, not a bare number');
  assert.notEqual(on.rows, built, 'a join is a new array, which is exactly what a cache could hand back later');
  const joinedNames = rowNames(on.rows);

  // Read 2 — the viewer turns the toggle off, then the screen asks again.
  flags.liveMultiSource = false;
  assert.equal(enabledAsScreenComputesIt(), false, 'the same expression now answers off, with nothing else changed');
  const off = device.multi.read({ countryCode: 'IR', enabled: enabledAsScreenComputesIt(), channels: built });
  assert.equal(off.stage, device.multi.stageOff, 'the flag is read for this call, not for the first one');
  assert.strictEqual(off.rows, built, 'and the caller gets its own list, not the remembered joined rows');
  assert.deepEqual(rowNames(off.rows), rowNames(built), 'no remembered row survives the toggle');
  assert.equal(off.credentialNote, null, 'the count line goes with the join it described');
  assert.equal(off.message, null, 'off is not a degradation, so no sentence is owed');
  assert.equal(device.multi.noteText(off.message, off.credentialNote), '', 'and the note paragraph is empty rather than stale');
  assert.equal(off.status, null, 'an unasked read invents no seam verdict');

  // Read 3 — the flag back on, inputs identical to read 1. A memo would be indistinguishable here in *result*, so
  // what this read buys is the proof that read 2's answer was a choice about the flag rather than a one-way latch.
  flags.liveMultiSource = true;
  const again = device.multi.read({ countryCode: 'IR', enabled: enabledAsScreenComputesIt(), channels: built });
  assert.equal(again.stage, device.multi.stageJoined, 'turning the toggle back on joins again, because nothing was spent');
  assert.deepEqual(rowNames(again.rows), joinedNames, 'and the same inputs give the same list, in the same order');
  assert.equal(again.credentialRefusals, 1, 'the count is recomputed from this join, not replayed from the last one');

  // Read 4 — every argument identical, only the bytes changed: the device now holds a document this build cannot
  // read. This is the cache case in its purest form, because nothing a caller could memoize has moved. The seam's
  // own corrupt verdict has to reach the view, and the caller's array has to come back whole (`A4` at `:379` proves
  // the same shape from a cold boot; nothing before this line proves it *after* a real join).
  seedCase(device, caseById('corrupt-document'));
  const broken = device.multi.read({ countryCode: 'IR', enabled: enabledAsScreenComputesIt(), channels: built });
  assert.equal(broken.stage, device.multi.stageDegraded, 'the answer follows the bytes this call reads');
  assert.equal(broken.status, device.store.statusCorrupt, 'with this read\'s verdict, not read 3\'s');
  assert.strictEqual(broken.rows, built, 'the caller\'s own array, not the joined one it last built');
  assert.equal(broken.message, device.multi.messageUnavailable, 'and the note states the fault it can prove');
  assert.equal(broken.credentialRefusals, 0, 'no join ran, so this call withheld no address');
  assert.equal(broken.credentialNote, null);
  assert.equal(device.multi.noteText(broken.message, broken.credentialNote), device.multi.messageUnavailable,
    'one sentence, with no leftover count line from read 3 welded to it');

  // Read 5 — the readable document goes back, flag and arguments untouched. A latch that only moves forward would
  // still be degraded here, and a memo of the *view* would answer without the seam's `ok`.
  seedCase(device, stored);
  const restored = device.multi.read({ countryCode: 'IR', enabled: enabledAsScreenComputesIt(), channels: built });
  assert.equal(restored.stage, device.multi.stageJoined, 'the join is available again the moment the bytes are');
  assert.equal(restored.status, device.store.statusOk, 'the seam was asked again, and answered again');
  assert.deepEqual(rowNames(restored.rows), joinedNames, 'the same list read 1 built, rebuilt from this call\'s read');
  assert.equal(restored.credentialRefusals, 1, 'and the withheld count came back with the document, not from memory');
});

// ---- helpers that read another file's literals --------------------------------

// Same two-step removal `language_ceiling.test.js:52-110` uses, copied rather than imported because the suites
// each carry their own and this one has to probe the same bytes the ceiling walk will see: block comments go
// globally, then each line is cut at a `//` that is not inside a quoted literal. Cutting per line at the first
// `//` without the quote scan would cut too much on a line like `'://'`, and losing text can hide debt.
function codeOnly(source) {
  var lines = source.replace(/\/\*[\s\S]*?\*\//g, ' ').split('\n');
  for (var i = 0; i < lines.length; i += 1) {
    var line = lines[i];
    var quote = '';
    var escaped = false;
    for (var j = 0; j < line.length; j += 1) {
      var character = line.charAt(j);
      if (quote) {
        if (escaped) {
          escaped = false;
        } else if (character === '\\') {
          escaped = true;
        } else if (character === quote) {
          quote = '';
        }
        continue;
      }
      if (character === '"' || character === "'") {
        quote = character;
      } else if (character === '/' && line.charAt(j + 1) === '/') {
        line = line.slice(0, j);
        break;
      }
    }
    lines[i] = line;
  }
  return lines.join('\n');
}

function stringsBlanked(code) {
  return code.replace(/"[^"]*"/g, '""').replace(/'[^']*'/g, "''");
}

function countOccurrences(haystack, needle) {
  let n = 0;
  let at = haystack.indexOf(needle);
  while (at !== -1) {
    n += 1;
    at = haystack.indexOf(needle, at + needle.length);
  }
  return n;
}

function scriptTags(html) {
  const names = [];
  const pattern = /<script[^>]*src="([^"]*)"/g;
  let match = pattern.exec(html);
  while (match !== null) {
    names.push(match[1]);
    match = pattern.exec(html);
  }
  return names;
}

function expectedFiles(ceilingSource) {
  const from = ceilingSource.indexOf('const EXPECTED_FILES = [');
  assert.notEqual(from, -1, 'the ceiling suite no longer pins its walked file list');
  const body = ceilingSource.slice(from, ceilingSource.indexOf('];', from));
  return (body.match(/'([^']*)'/g) || []).map(function (entry) { return entry.slice(1, -1); });
}

/** One `const String NAME = '...';`, joining Dart's adjacent string literals the way the compiler does. */
function dartLiteral(source, name) {
  const anchor = 'const String ' + name + ' =';
  const from = source.indexOf(anchor);
  assert.notEqual(from, -1, 'the Flutter wrapper no longer declares ' + name);
  const body = source.slice(from + anchor.length, source.indexOf(';', from));
  const parts = body.match(/'([^']*)'/g);
  assert.ok(parts && parts.length > 0, name + ' has no string literal left to compare against');
  return parts.map(function (part) { return part.slice(1, -1); }).join('');
}

// ---- structural scrapes (task #68, W1 and W2) ---------------------------------

// These four read a call or an object literal out of a source file instead of searching it for a string, and the
// difference is the whole reason they exist: a presence check cannot tell «the screen reads the flag where the
// join is asked for» from «the file mentions reading the flag somewhere». All of them work on `codeOnly` output,
// the same comment-removed text `language_ceiling.test.js` walks, so a commented-out call can no longer satisfy a
// check either. Offsets are positions in that comment-stripped text, never in the file as bytes, and they are only
// ever compared to each other.

/** Index past the run of whitespace starting at `at`. */
function skipSpace(text, at) {
  while (at < text.length && /\s/.test(text.charAt(at))) at += 1;
  return at;
}

/** Index of the `}` that closes the `{` at `open`, or -1. Quotes are skipped so `'{'` cannot end a literal early. */
function matchBrace(text, open) {
  let depth = 0;
  for (let i = open; i < text.length; i += 1) {
    const character = text.charAt(i);
    if (character === "'" || character === '"') {
      i = endOfString(text, i, character);
      continue;
    }
    if (character === '{') depth += 1;
    else if (character === '}') {
      depth -= 1;
      if (depth === 0) return i;
    }
  }
  return -1;
}

/** Index of the quote closing the string that opens at `open`. An unterminated string ends at the file's end. */
function endOfString(text, open, quote) {
  for (let i = open + 1; i < text.length; i += 1) {
    const character = text.charAt(i);
    if (character === '\\') {
      i += 1;
      continue;
    }
    if (character === quote) return i;
  }
  return text.length;
}

/**
 * The comma-separated top level of an object literal body, as `{ start, text }` with absolute `start` offsets.
 * Commas inside nested braces, brackets, parentheses or strings do not split, so a property's own text is
 * whatever the object passes under that name and nothing deeper.
 */
function splitTopLevel(body, base) {
  const parts = [];
  let depth = 0;
  let start = 0;
  for (let i = 0; i < body.length; i += 1) {
    const character = body.charAt(i);
    if (character === "'" || character === '"') {
      i = endOfString(body, i, character);
      continue;
    }
    if (character === '{' || character === '[' || character === '(') depth += 1;
    else if (character === '}' || character === ']' || character === ')') depth -= 1;
    else if (character === ',' && depth === 0) {
      parts.push({ start: base + start, text: body.slice(start, i) });
      start = i + 1;
    }
  }
  parts.push({ start: base + start, text: body.slice(start) });
  return parts;
}

/**
 * The `enabled` argument of the live screen's single `CC.liveMultiSource.read({ ... })` call: its initializer text
 * plus the offsets that place it inside that call. One call site is asserted because two would make «the» read
 * ambiguous, and an unquoted-`enabled`-key shape change fails with a stated reason rather than returning a
 * silently different property.
 */
function scrapeReadEnabled(source) {
  const code = codeOnly(source);
  const marker = 'CC.liveMultiSource.read(';
  const call = code.indexOf(marker);
  assert.notEqual(call, -1, 'the live screen no longer asks the wrapper to join, so there is no argument list left');
  assert.equal(code.lastIndexOf(marker), call, 'the wrapper must be called from one place, or this scrape has no anchor');

  const open = skipSpace(code, call + marker.length);
  assert.equal(code.charAt(open), '{', 'the wrapper is no longer called with an object literal, so this scrape needs rewriting');
  const close = matchBrace(code, open);
  assert.notEqual(close, -1, 'the read call\'s object literal never closes');

  let found = null;
  const parts = splitTopLevel(code.slice(open + 1, close), open + 1);
  for (const part of parts) {
    const key = /^\s*([A-Za-z_$][A-Za-z0-9_$]*)\s*:/.exec(part.text);
    if (!key || key[1] !== 'enabled') continue;
    assert.equal(found, null, 'the read call passes `enabled` twice, so the screen gates the join twice');
    found = { at: part.start + key[0].length, value: part.text.slice(key[0].length).trim() };
  }
  assert.notEqual(found, null, 'the read call no longer passes an `enabled` argument at all');
  return { call: call, from: open, to: close, at: found.at, value: found.value };
}

/** The storage key an `enabled` initializer names, and nothing else: the strict read is part of the contract. */
function readKeyOf(expression) {
  const match = /^CC\.settings\.get\('([^']*)'\)\s*===\s*true$/.exec(expression);
  assert.ok(match, 'the `enabled` argument is no longer a strict settings read of one key, so there is no key to ' +
    'compare: ' + expression);
  return match[1];
}

/** Every `toggleRow(title, key, ...)` pair in the settings screen, in source order. */
function toggleRowKeys(source) {
  const code = codeOnly(source);
  const rows = [];
  const pattern = /toggleRow\(\s*'([^']*)'\s*,\s*'([^']*)'/g;
  let match = pattern.exec(code);
  while (match !== null) {
    rows.push({ title: match[1], key: match[2] });
    match = pattern.exec(code);
  }
  assert.ok(rows.length > 0, 'the settings screen no longer builds toggles this contract can name');
  return rows;
}

/** Every `key: literal` pair in `store.js`'s `DEFAULTS` object, with the literal kept as written. */
function defaultsEntries(source) {
  const code = codeOnly(source);
  const anchor = 'var DEFAULTS = {';
  const from = code.indexOf(anchor);
  assert.notEqual(from, -1, 'store.js no longer declares its defaults where this contract reads them');
  const open = from + anchor.length - 1;
  const close = matchBrace(code, open);
  assert.notEqual(close, -1, 'the DEFAULTS object literal never closes');
  const entries = [];
  const parts = splitTopLevel(code.slice(open + 1, close), open + 1);
  for (const part of parts) {
    const key = /^\s*([A-Za-z_$][A-Za-z0-9_$]*)\s*:/.exec(part.text);
    if (!key) continue;
    entries.push({ key: key[1], value: part.text.slice(key[0].length).replace(/\s+/g, '') });
  }
  assert.ok(entries.length > 0, 'DEFAULTS no longer declares any key this contract can read');
  return entries;
}

/** The credential sentence as Dart writes it, interpolation marker still in front of the literal tail. */
function dartNoteTemplate(source) {
  const anchor = 'String liveMultiSourceCredentialNote(int refusals) {';
  const from = source.indexOf(anchor);
  assert.notEqual(from, -1, 'the Flutter wrapper no longer builds the count sentence in one place');
  const ret = source.indexOf('return', from);
  assert.ok(ret > from, 'the count sentence function has no return statement');
  const body = source.slice(ret, source.indexOf(';', ret));
  const parts = body.match(/'([^']*)'/g);
  assert.ok(parts && parts.length > 0, 'the count sentence has no literal tail');
  const template = parts.map(function (part) { return part.slice(1, -1); }).join('');
  assert.notEqual(
    template.indexOf('${faDigits(refusals)}'),
    -1,
    'the count sentence no longer leads with the app\'s digit convention, so this comparison would be lying'
  );
  return template;
}

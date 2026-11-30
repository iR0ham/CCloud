/* Task #85 P1 acceptance: the webOS per-row attempt-order helper.
 *
 * `live_source_composer.js` joins every contributed address into `row.streams`, and §49.2 recorded that nothing on
 * webOS read that list at P1 time: `grep -n streams webos_app/app/js/player.js` was 0 hits then and both entry
 * points handed the player the single `primaryStream`. P1 landed the ordering rule with no wiring, so this suite was
 * the helper's only consumer and the evidence here is logic-level only (§55: task #94 P2 wires `player.js` to the
 * rule and adds `live_player_failover.test.js` as a second consumer). The `14ffb1e` write-proof precedent holds.
 *
 * The rule is deliberately NOT the Swift or Dart ordering, and that asymmetry is the point of testing it in a
 * webOS-local suite instead of a twelfth shared fixture case (the leader's refinement of 2026-11-29, recorded in
 * plan §50.3): `Sources/Player/PlaybackController.swift:212-221` puts a saved preference first and pushes unhealthy
 * addresses last through `LinkHealth`, and `flutter_app/lib/screens/player_screen.dart:282-305` rotates over
 * preference plus health. webOS has neither substrate, and the owner closed that request on 2026-11-29, so
 * `attemptOrderOf` orders by position only.
 *
 * The modules boot into a sealed scope exactly as `Tests/webos/live_source_composer.test.js:97-137` does it, through
 * the same `MODULES` list in `index.html` order (`:44-53`), so the helper is exercised on the shipping module and not
 * on a paraphrase of it. (`Tests/webos/transport.test.js:76-93` is the `vm.runInNewContext` form of the same idea;
 * this suite uses the loader its own module's existing suite uses.) `vm.runInNewContext` aside, everything asserted
 * is Node-level: no webOS device, emulator or TV browser is involved, and none is claimed.
 *
 * Falsifiability, per group, argued from source (the GitHub-only mandate means no mutation run happens here — the
 * reasoning is recorded instead of observed):
 *  * drop the anchor move and cases 2, 3 and 10 answer in array order, which their assertions reject;
 *  * dedupe after placing the anchor instead of resolving the anchor against the caller's array moves case 4;
 *  * delete the dedupe and case 5 returns a repeated address;
 *  * add a fixed cap and case 6 stops returning the distinct count;
 *  * honour an anchor the row does not carry and case 7 gains an address that no row listed;
 *  * let degenerate input throw, or let an empty cell through, and case 8 fails;
 *  * return the caller's array, or reorder it in place, and case 9 fails on identity and on the preserved copy;
 *  * read a health, preference or clock input, or take a third parameter, and case 11 fails on `Function.length`
 *    and on the parameter list it pins.
 *
 * Round C (§59.6) added a twelfth case for the seam between this rule and the parser — a rendition-bearing document
 * must produce a ladder of addresses only — and turned two review findings into executed assertions instead of
 * comments: the anchor index is now resolved against the caller's array rather than the string-filtered copy (NB-1),
 * and the seen-set is a null-prototype map so an address spelled `__proto__` is deduped like any other (NB-7). The
 * first case's opening assertion duplicated `boot()`'s own type check, which no production change could fail (NB-4);
 * it pins the exported surface instead.
 */
'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const ROOT = path.resolve(__dirname, '../..');
const JS_DIR = path.join(ROOT, 'webos_app', 'app', 'js');
const MODULE = 'live_source_composer.js';
// Round C: the same shared bytes the Swift and Dart parser suites read, so the non-carriage claim below runs on
// production-shaped rows built by the real parser instead of on a stream list invented here. Placeholder hosts only.
const RENDITION_FIXTURE = path.join(ROOT, 'Tests', 'fixtures', 'multi-source', 'subtitle-renditions.m3u');
// The slash-free path segments that file puts inside its `#EXT-X-MEDIA` URIs. They are not addresses a port may
// name in a test title and they carry no channel text; they exist so an absence check survives JSON escaping
// (Foundation writes `/` as `\/`) and needs no host literal anywhere in the assertion.
const RENDITION_SENTINELS = ['qsubrendition8', 'qaudio9', 'qnotype7', 'qsubrendition3'];

function fixtureBytes() {
  assert.ok(fs.existsSync(RENDITION_FIXTURE), 'the shared rendition fixture is missing; three suites read these bytes');
  return fs.readFileSync(RENDITION_FIXTURE, 'utf8');
}

function withoutSentinels(values) {
  const joined = values.join(' ');
  for (const token of RENDITION_SENTINELS) {
    assert.equal(joined.indexOf(token), -1, 'a rendition reference reached the playable list: ' + token);
  }
  return joined;
}

// Identical to `Tests/webos/live_source_composer.test.js:44-53`: a device that boots one of these suites boots the
// same stack in the same order, so a helper proven here is proven in the module the TV actually loads.
const MODULES = [
  'util.js',
  'playlist_contracts.js',
  'playlist_parser.js',
  'channel_identity.js',
  'unified_catalog.js',
  'builtin_catalog_adapter.js',
  'live_catalog_store.js',
  MODULE
];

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
  'globalThis'
];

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

function loadInto(scope, storage, moduleName) {
  const file = path.join(JS_DIR, moduleName);
  assert.ok(fs.existsSync(file), moduleName + ' is missing; task #85 P1 owns no other file');
  const source = fs.readFileSync(file, 'utf8');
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

// Each test boots its own device: a fresh sealed scope over a fresh storage double, so no case can inherit another
// case's module state — which matters here because the whole claim is that the helper keeps no state of its own.
function boot() {
  const storage = fakeStorage();
  const scope = {};
  for (const name of MODULES) loadInto(scope, storage, name);
  assert.ok(scope.CC, 'the modules attached no CC namespace to window');
  const composer = scope.CC.liveSourceComposer;
  assert.ok(composer, 'the composer never attached itself');
  assert.equal(typeof composer.attemptOrderOf, 'function', 'the composer exports no attemptOrderOf()');
  return { CC: scope.CC, composer: composer, order: composer.attemptOrderOf };
}

test('the composer exports the attempt order next to the compose it belongs to', function () {
  const device = boot();
  assert.deepEqual(Object.keys(device.composer), [
    'builtInPlaylistId',
    'builtInProviderNamespace',
    'issueSecretRefusal',
    'issueFoldGap',
    'issueCredentialExcluded',
    'compose',
    'attemptOrderOf'
  ], 'the exported surface is the contract, in declaration order: boot() proves `attemptOrderOf` is callable, ' +
    'and this is what fails if a key is renamed, dropped or added beside it');
  assert.equal(typeof device.composer.compose, 'function', 'adding a key must not displace the joined list');
  assert.notEqual(device.composer.attemptOrderOf, device.composer.compose, 'two names, two jobs');
});

test('an index anchor leads the list and the rest keeps array order', function () {
  const device = boot();
  const streams = ['https://cdn.example/a.m3u8', 'https://cdn.example/b.m3u8', 'https://cdn.example/c.m3u8'];
  assert.deepEqual(
    device.order(streams, 1),
    [streams[1], streams[0], streams[2]],
    'the second address is tried first, then the rest in the order the row lists them'
  );
  assert.deepEqual(device.order(streams, 0), streams, 'an index of zero is already the array order');
  assert.deepEqual(
    device.order(streams, 2),
    [streams[2], streams[0], streams[1]],
    'and the last address leads without the tail being reversed'
  );
  // NB-1, fixed in Round C. `stringList` drops non-string cells, so resolving the index against its
  // output made a row with a hole anchor a different address than the caller named — index 2 below
  // became index 1's value. The index is now read off the caller's array and the cell must still be a
  // usable string, which is the one behaviour the paragraph above had been claiming all along.
  const holed = ['https://cdn.example/a.m3u8', null, 'https://cdn.example/c.m3u8'];
  assert.deepEqual(
    device.order(holed, 2),
    [holed[2], holed[0]],
    'index 2 is the third cell of the row even though the second cell is not an address'
  );
  assert.deepEqual(
    device.order(holed, 1),
    [holed[0], holed[2]],
    'an index onto a cell that is not an address names no anchor, so the array order stands'
  );
});

test('a stream value anchors the same way an index does', function () {
  const device = boot();
  const streams = ['https://cdn.example/a.m3u8', 'https://cdn.example/b.m3u8', 'https://cdn.example/c.m3u8'];
  assert.deepEqual(
    device.order(streams, streams[2]),
    [streams[2], streams[0], streams[1]],
    'the caller may hand the address it is playing instead of its position'
  );
  assert.deepEqual(device.order(streams, streams[0]), streams, 'anchoring the first entry changes nothing');
});

test('an index addresses the caller array, not a list the helper shortened first', function () {
  const device = boot();
  const streams = [
    'https://cdn.example/a.m3u8',
    'https://cdn.example/a.m3u8',
    'https://cdn.example/b.m3u8'
  ];
  assert.deepEqual(
    device.order(streams, 2),
    [streams[2], streams[0]],
    'index 2 is the third address the row carries; shortening the list before indexing would answer with index 2 ' +
      'missing and lead with the duplicate instead'
  );
});

test('identical addresses are tried once, at their first position', function () {
  const device = boot();
  const streams = [
    'https://cdn.example/a.m3u8',
    'https://cdn.example/b.m3u8',
    'https://cdn.example/a.m3u8',
    'https://cdn.example/c.m3u8',
    'https://cdn.example/b.m3u8'
  ];
  assert.deepEqual(
    device.order(streams, 0),
    [streams[0], streams[1], streams[3]],
    'the repeated halves disappear and the surviving order is first-occurrence order'
  );
  assert.deepEqual(
    device.order(streams, 2),
    device.order(streams, 0),
    'anchoring the second copy of the same address is the same attempt order, not a different one'
  );
  // NB-7, fixed in Round C: the seen-set is now a null-prototype map, the same way `playlist_parser.js`
  // already builds its row maps. On a plain `{}` the write `seen['__proto__'] = true` re-targets the object's
  // prototype instead of creating a key, so an address spelled that way never registered as seen and the loop
  // tried it again. The fix is `Object.create(null)`; the assertion below is what proves it.
  const proto = ['__proto__', 'https://cdn.example/a.m3u8', '__proto__'];
  assert.deepEqual(
    device.order(proto, 0),
    ['__proto__', proto[1]],
    'an address that looks like an internal key is an ordinary string here, and is still tried exactly once'
  );
});

test('the cap is the row’s distinct address count, never a fixed number', function () {
  const device = boot();
  const many = [];
  for (let i = 0; i < 30; i++) many.push('https://cdn.example/n' + i + '.m3u8');
  for (let d = 0; d < 6; d++) many.push(many[d]);
  const out = device.order(many, 0);
  assert.equal(out.length, 30, 'thirty distinct addresses buy thirty attempts, so no constant is hiding here');
  assert.equal(new Set(out).size, out.length, 'and nothing repeated itself into the list');
  assert.deepEqual(out, many.slice(0, 30), 'the answer is the row in array order with the anchor already leading, ' +
    'so the six repeats appended past the thirtieth address disappeared from the tail rather than from the head');

  const one = device.order(['https://cdn.example/solo.m3u8'], 0);
  assert.deepEqual(one, ['https://cdn.example/solo.m3u8'], 'a single row still answers with one attempt');
});

test('an anchor the row does not carry is ignored rather than invented', function () {
  const device = boot();
  const streams = ['https://cdn.example/a.m3u8', 'https://cdn.example/b.m3u8'];
  assert.deepEqual(device.order(streams, 'https://cdn.example/absent.m3u8'), streams,
    'a value the row never listed must not become an attempt');
  assert.deepEqual(device.order(streams, 99), streams, 'an index past the end is no anchor');
  assert.deepEqual(device.order(streams, -1), streams, 'and neither is a negative one');
  assert.deepEqual(device.order(streams, 1.5), streams, 'a fractional index names no address');
  assert.deepEqual(device.order(streams, NaN), streams, 'NaN is not a position');
  assert.equal(device.order(streams, 'https://cdn.example/absent.m3u8').length, 2, 'no address was added');
});

test('degenerate input answers with a safe list instead of throwing', function () {
  const device = boot();
  const order = device.order;
  assert.deepEqual(order(undefined, 0), [], 'no list is no attempts');
  assert.deepEqual(order(null, 0), [], 'and a null list is the same answer');
  assert.deepEqual(order('https://cdn.example/a.m3u8', 0), [], 'a bare string is not a streams array');
  assert.deepEqual(order({}, 0), [], 'an object is not a streams array');
  assert.deepEqual(order([], 0), [], 'an empty array is empty, not undefined');
  assert.deepEqual(order(['a', null, 7, undefined, 'b'], 0), ['a', 'b'], 'non-string entries name no address');
  assert.deepEqual(order([' ', '', 'a'], 0), ['a'], 'an empty cell is not an attempt');
  assert.deepEqual(order(['', 'a'], ''), ['a'], 'and an empty anchor is not one either');
  assert.deepEqual(order(['a', 'b'], undefined), ['a', 'b'], 'a missing anchor leaves the array order');
  assert.deepEqual(order(['a', 'b'], true), ['a', 'b'], 'a boolean is not an anchor');
  assert.deepEqual(order(['a', 'b'], { url: 'a' }), ['a', 'b'], 'an object is not an anchor');
  assert.deepEqual(order([null, null], 0), [], 'a row of nothing usable is an empty list, not an error');
});

test('the caller array and the row that holds it survive the call', function () {
  const device = boot();
  const streams = ['https://cdn.example/a.m3u8', 'https://cdn.example/b.m3u8', 'https://cdn.example/a.m3u8'];
  const before = streams.slice();
  const out = device.order(streams, 1);
  assert.notEqual(out, streams, 'the helper hands back a fresh array, never the caller’s');
  assert.deepEqual(streams, before, 'and the caller’s array is untouched, in place and in order');
  out.push('https://cdn.example/extra.m3u8');
  assert.equal(streams.length, 3, 'writing to the result cannot reach the row that produced it');
  assert.equal(device.order(streams, 1).length, 2, 'the next call still sees the row it was given');
});

test('a composed row’s own stream list is what the helper orders', function () {
  const device = boot();
  // `compose` with no stored state is the identity path, so these are `api.js`-shaped rows arriving unchanged — and
  // `api.js:329` builds `streams` by mapping, trimming and filtering without deduplicating. Duplicates therefore
  // reach the helper from production data, not from a fixture invented to need them.
  const rows = [
    {
      nanoid: 'n1',
      name: 'one',
      streams: ['https://cdn.example/a.mp4', 'https://cdn.example/a.mp4', 'https://cdn.example/b.m3u8'],
      languages: [],
      country: 'IR',
      isGeoBlocked: false,
      stringId: 'n1',
      primaryStream: 'https://cdn.example/a.mp4',
      languageLabel: 'نامشخص'
    },
    {
      nanoid: 'n2',
      name: 'two',
      streams: ['', 'https://cdn.example/c.m3u8'],
      languages: [],
      country: 'IR',
      isGeoBlocked: false,
      stringId: 'n2',
      primaryStream: '',
      languageLabel: 'نامشخص'
    }
  ];
  const composed = device.composer.compose({ channels: rows, state: null });
  assert.equal(composed.rows.length, 2, 'the identity path hands both rows back, which is what this case feeds on');

  const first = composed.rows[0];
  const order = device.order(first.streams, first.primaryStream);
  assert.deepEqual(order, [first.streams[0], first.streams[2]],
    'the row’s primary leads and the duplicate of it is not a second attempt');
  assert.deepEqual(first.streams, ['https://cdn.example/a.mp4', 'https://cdn.example/a.mp4', 'https://cdn.example/b.m3u8'],
    'and composing plus ordering left the row’s own list exactly as the fetch built it');

  const second = composed.rows[1];
  assert.deepEqual(device.order(second.streams, second.primaryStream), [second.streams[1]],
    'a row with no usable primary and an empty cell still answers: its one real address, and nothing invented');
});

test('the helper consumes only the row list and the anchor, and takes nothing else', function () {
  const device = boot();
  assert.equal(device.composer.attemptOrderOf.length, 2,
    'two parameters: the address list and the start anchor — a third input would be health, preference or a clock');
  const source = fs.readFileSync(path.join(JS_DIR, MODULE), 'utf8');
  const from = source.indexOf('function attemptOrderOf(');
  assert.notEqual(from, -1, 'the helper is no longer in the module this suite boots');
  assert.equal(source.indexOf('function attemptOrderOf(', from + 1), -1,
    'one definition, or this scrape has no anchor');
  const params = /^\s*function attemptOrderOf\(([^)]*)\)/.exec(source.slice(from))[1];
  assert.equal(params.replace(/\s+/g, ''), 'streams,anchor',
    'the names are the contract: a row’s stream list and one anchor, in that order');
  const body = source.slice(from, source.indexOf('\n  }', from) + 4);
  assert.ok(body.length > 0 && body.indexOf('streams') !== -1 && body.indexOf('anchor') !== -1,
    'the pinned definition is the one whose body this scrape read');
  for (const forbidden of ['LinkHealth', 'preference', 'Date', 'store', 'fetch', 'document', 'setTimeout']) {
    assert.equal(body.indexOf(forbidden), -1, 'the helper must not reach for ' + forbidden);
  }
  assert.deepEqual(device.order(['a', 'b'], 1), ['b', 'a'], 'and the pinned shape is the shape that answers');
});

// Round C, §59.6: the one place the two slices meet. `player.js:457` builds the ladder from the row's own address
// list, so a subtitle reference that leaked out of the parser would be tried as a stream on a real TV. This case is
// the negative-carriage proof on the *failover* side of that seam: the same shared bytes the parser suites read, run
// through the real parse and the real registry, then handed to the real ordering rule. Recognition is asserted in the
// same breath as absence, because "counted nothing" and "carried nothing" are different claims and only the pair of
// them is the contract. No device runs here, so what a TV does with the ladder stays unverified.
test('the ladder a rendition-bearing row walks is addresses and nothing else', function () {
  const device = boot();
  const parser = device.CC.playlistParser;
  assert.equal(typeof parser.parsePlaylist, 'function', 'this suite boots the parser, so the fixture is real bytes');

  const parsed = parser.parsePlaylist('playlist:renditions', fixtureBytes(), null);
  assert.equal(parsed.subtitleRenditionCount, 2,
    'two lines in the shared fixture spelled the subtitle enum, and those two are all the parser took from them');
  assert.equal(parsed.channels.length, 3, 'the same document is three ordinary rows, not a manifest');

  const rowUrls = parsed.channels.map(function (channel) {
    return channel.streamUrls;
  });
  assert.deepEqual(rowUrls, [
    ['https://sub.example/live.m3u8'],
    ['https://plain.example/live.m3u8'],
    ['https://bare.example/qbarestem.m3u8']
  ], 'each row keeps exactly the address the document wrote under it, and a tag line between header and address ' +
    'neither becomes one nor blocks the real one');

  const registry = parser.registerParsedPlaylist(parsed, 'playlist:renditions', 'fixture:provider');
  const sources = registry.sources.map(function (source) {
    return source.streamUrl;
  });
  assert.equal(sources.length, 3, 'the registry minted one source per row, so the list the player consumes is short');
  withoutSentinels(sources);

  for (const anchor of [sources[0], sources[1], sources[2], 0, 2]) {
    const ladder = device.order(sources, anchor);
    assert.equal(ladder.length, 3, 'whichever address or position anchors the row, the walk is its three addresses');
    withoutSentinels(ladder);
    assert.deepEqual(ladder.slice().sort(), sources.slice().sort(),
      'and the ladder is a permutation of the row’s addresses, so no attempt was invented from a tag');
  }
});

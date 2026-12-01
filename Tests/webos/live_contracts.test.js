'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const ROOT = path.resolve(__dirname, '../..');
const JS_DIR = 'webos_app/app/js';
const MODULE_NAME = 'playlist_contracts.js';
const MIGRATION_DIR = path.join(ROOT, 'Tests/fixtures/migration');
const V1_FIXTURE_PATH = path.join(MIGRATION_DIR, 'catalog-v1.json');
const LEGACY_FIXTURE_PATH = path.join(MIGRATION_DIR, 'webos-legacy-storage.json');

// The exact surface the specification requires from this layer. Checking the names rather
// than only the behaviour matters because two implementations of one contract can each pass
// every behavioural test below while exposing differently-named entry points, at which point
// the next task has nothing to call.
const REQUIRED_API = [
  'migrate',
  'decodeState',
  'encodeState',
  'liveContext',
  'attemptContext',
  'issue',
  'snapshot',
  'emptyState',
  'standardSourcePolicy',
  'rendererSupportValues'
];

// Same contract, different loader than `Tests/webos/transport.test.js`: the module is
// evaluated in *this* realm with every browser and host I/O global sealed as a parameter,
// rather than inside `vm.runInNewContext`. The reason is measurable rather than stylistic.
// A value built inside a VM context carries that context's `Array.prototype` and
// `Object.prototype`, so `node:assert/strict` refuses it as "Values have same structure but
// are not reference-equal" even when every element matches. Ten of the checks below compare
// whole decoded documents, so a sandboxed realm would have the harness grade its own loader
// instead of the contract (that is exactly what the first hosted run of this suite showed).
// The inertness the sandbox was bought for is stated explicitly instead: `localStorage`,
// `fetch`, `XMLHttpRequest`, `document`, `require` and `process` are shadowed by parameters,
// so a module that reached for one throws here rather than passing on a development machine
// and failing on a TV.
//
// `moduleName` is a parameter, not the constant above, because task B3 runs this file against
// a second implementation of the same contract in the same directory. A harness that
// hardcoded one path would silently test that file twice and report agreement between two
// modules that were never both loaded; the parent session passes each name explicitly.
const SEALED_GLOBALS = [
  'window',
  'localStorage',
  'sessionStorage',
  'document',
  'navigator',
  'location',
  'fetch',
  'XMLHttpRequest',
  'WebSocket',
  'require',
  'process',
  'Buffer',
  'global',
  'globalThis'
];

function loadContracts(moduleName) {
  const name = moduleName || MODULE_NAME;
  const modulePath = path.join(ROOT, JS_DIR, name);
  const scope = {};
  const values = SEALED_GLOBALS.map(function (key) {
    return key === 'window' ? scope : undefined;
  });
  // The body is prefixed with the directive so a stray global write throws instead of
  // landing on the test process. `Function` compiles in this realm, which is the whole
  // point; `modulePath` stays in the thrown message because a same-realm load has no
  // filename channel of its own.
  // `Function.apply` builds the factory; `new Function.apply(…)` would not. The `new`
  // expression binds tighter than the member call, so it reads the constructor as
  // `Function.apply` itself and the runner answers "Function.apply is not a constructor" —
  // which is what the first attempt at this loader did on every one of the 20 tests below.
  // Calling `Function` without `new` is the same construction, and the parenthesised form
  // below makes the intended parse visible to a reader instead of leaving it to precedence.
  const factory = Function.apply(
    null,
    SEALED_GLOBALS.concat(['"use strict";\n' + fs.readFileSync(modulePath, 'utf8')])
  );
  try {
    factory.apply(null, values);
  } catch (error) {
    assert.fail(name + ' could not be evaluated inertly: ' + error.message);
  }
  const namespace = scope.CC;
  if (!namespace) {
    assert.fail(name + ' did not attach a CC namespace to window');
  }
  const keys = Object.keys(namespace);
  // Resolving the export as "whichever namespace the module attached", instead of a
  // hardcoded `CC.playlistContracts`, is what makes the parameter above useful. The
  // single-key rule is the honest part: a module that attached two namespaces would let a
  // test assert a method on one while the bundle reads the other, and no failing diff would
  // explain it.
  if (keys.length !== 1) {
    assert.fail(
      name + ' must attach exactly one CC namespace, found: ' + JSON.stringify(keys)
    );
  }
  const contracts = namespace[keys[0]];
  for (const required of REQUIRED_API) {
    if (contracts && contracts[required] !== undefined) {
      continue;
    }
    assert.fail(
      name + ' must expose `' + required + '` on CC.' + keys[0] +
        ', because the specification requires the module to migrate, encode, decode and ' +
        'build the runtime objects of the catalog contract'
    );
  }
  return contracts;
}

function moduleSource(moduleName) {
  return fs.readFileSync(path.join(ROOT, JS_DIR, moduleName || MODULE_NAME), 'utf8');
}

function readFixture(name) {
  return fs.readFileSync(path.join(MIGRATION_DIR, name), 'utf8');
}

// Every mutation below asserts the target text occurs before it is applied.
// `String.prototype.replace` with a string needle silently returns the input unchanged,
// so an unverified mutation would turn a rejection test into a tautology that passes
// because the document was never damaged — the failure mode task B1's review caught in
// the Swift harness, which is why `mutated()` exists there too.
function mutate(label, source, target, replacement) {
  if (source.indexOf(target) === -1) {
    assert.fail("mutation '" + label + "' found no occurrence of " + target);
  }
  return source.replace(target, replacement);
}

function throwsMessage(pattern, run, label) {
  let message = null;
  try {
    run();
  } catch (error) {
    message = error && error.message ? error.message : String(error);
  }
  if (message === null) assert.fail(label + ' did not throw');
  if (pattern instanceof RegExp) {
    assert.match(message, pattern, label + ' threw the wrong error: ' + message);
  } else {
    assert.ok(
      message.indexOf(pattern) !== -1,
      label + ' threw the wrong error: ' + message
    );
  }
  return message;
}

const PINNED_EPOCH_MS = 1767225600000; // 2026-01-01T00:00:00Z
const ADDITIVE_V1 = `{
  "schemaVersion": 1,
  "playlists": [
    {
      "playlistId": "builtin:live",
      "name": "CCloud",
      "sourceType": "builtIn",
      "locationRef": "builtin:live",
      "enabled": true,
      "createdAt": "2026-01-01T00:00:00Z",
      "lastUpdatedAt": "2026-01-02T03:04:05.123Z",
      "lastSuccessfulRefresh": null,
      "refreshStatus": "ready",
      "lastErrorCode": null,
      "channelCount": 62,
      "parsingVersion": 1
    },
    {
      "playlistId": "pl-remote",
      "name": "Remote List",
      "sourceType": "remoteUrl",
      "locationRef": "https://example.test/list.m3u",
      "enabled": false,
      "createdAt": "2026-02-01T00:00:00.500Z",
      "lastUpdatedAt": null,
      "lastSuccessfulRefresh": "2026-02-02T00:00:00.000Z",
      "refreshStatus": "error",
      "lastErrorCode": "refresh_timeout",
      "channelCount": 0,
      "parsingVersion": 2
    }
  ],
  "members": [
    {
      "memberId": "m-1",
      "playlistId": "builtin:live",
      "providerNamespace": "famelack",
      "providerChannelId": "IRIB1",
      "displayName": "IRIB 1",
      "normalizedName": "irib 1",
      "logoUrl": "https://img.example/irib1.png",
      "group": "General",
      "countryCode": "IR",
      "languages": ["fa"],
      "tvgId": "irib1.example",
      "ordinal": 0
    },
    {
      "memberId": "m-2",
      "playlistId": "pl-remote",
      "providerNamespace": "iptv-org",
      "providerChannelId": "IRIB1.IR",
      "displayName": "IRIB 1 HD",
      "normalizedName": "irib 1 hd",
      "logoUrl": null,
      "group": null,
      "countryCode": null,
      "languages": [],
      "tvgId": null,
      "ordinal": 1
    }
  ],
  "sources": [
    {
      "sourceId": "s-1",
      "channelId": "ch-1",
      "memberId": "m-1",
      "playlistId": "builtin:live",
      "providerNamespace": "famelack",
      "label": "Famelack",
      "streamUrl": "https://stream.example/irib1.m3u8",
      "streamSecretRef": null,
      "protocolHint": "hls",
      "rendererCapability": "Supported",
      "origin": "playlist",
      "priority": 0,
      "enabled": true,
      "health": "available",
      "lastSuccessfulPlaybackAt": "2026-03-01T12:00:00.000Z",
      "lastFailedPlaybackAt": null,
      "lastErrorCode": null
    },
    {
      "sourceId": "s-2",
      "channelId": "ch-1",
      "memberId": "m-2",
      "playlistId": "pl-remote",
      "providerNamespace": "iptv-org",
      "label": "Backup (signed)",
      "streamSecretRef": "secret:ccloud-live-s-2",
      "protocolHint": "hls",
      "origin": "user",
      "priority": 1,
      "enabled": true,
      "health": "unverified"
    }
  ],
  "associations": [
    { "memberIds": ["m-1", "m-2"] }
  ],
  "preferences": [
    {
      "channelId": "ch-1",
      "favorite": true,
      "hidden": false,
      "category": null,
      "userOrder": 3,
      "automaticFailoverEnabled": true,
      "lastSuccessfulSourceId": "s-1"
    },
    {
      "channelId": "ch-2",
      "favorite": false,
      "hidden": true,
      "category": "News",
      "userOrder": null,
      "automaticFailoverEnabled": false,
      "sourcePolicy": {
        "maxAutomaticAttempts": 5,
        "sameSourceRetries": 1,
        "connectTimeoutMs": 9000,
        "backoffMs": [250, 750],
        "failedCooldownSeconds": 30,
        "bufferingThresholdMs": 1500
      },
      "lastSuccessfulSourceId": null,
      "subtitlesEnabled": false,
      "selectedSubtitleTrackId": "s-2:sub:1"
    }
  ],
  "logicalIdByMemberId": {
    "m-1": "ch-1",
    "m-2": "ch-1"
  }
}`;

// Byte-identical to `minimalV1JSON` in Tests/live-foundation/main.swift, the document that
// omits every field the contract defaults. Same text on both ports is what makes the two
// readers' tolerance a measured agreement instead of two separate opinions.
const MINIMAL_V1 = '{"schemaVersion":1,"playlists":[{"playlistId":"pl-1","name":"Minimal","sourceType":"remoteUrl","locationRef":"https://example.test/list.m3u","enabled":true,"createdAt":"2026-01-01T00:00:00Z"}],"members":[{"memberId":"m-1","playlistId":"pl-1","providerNamespace":"iptv-org","providerChannelId":"IR.IRIB1","displayName":"IRIB 1","normalizedName":"irib 1","ordinal":0}],"sources":[{"sourceId":"s-1","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"iptv-org","label":"Primary","streamUrl":"https://stream.example/irib1.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified"}],"associations":[],"preferences":[{"channelId":"ch-1","sourcePolicy":{"backoffMs":[100],"connectTimeoutMs":8000}}],"logicalIdByMemberId":{"m-1":"ch-1"}}';

const ADDRESSLESS_SOURCE =
  '{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-broken","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"manual","label":"Nothing","protocolHint":"hls","origin":"user","priority":0,"enabled":true,"health":"unverified"}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}';

// ---- 1. surface, empty state and the standard policy ------------------------------

test('module is inert and exposes the contract version', function () {
  const CC = loadContracts();
  assert.equal(CC.supportedSchemaVersion, 1);
  assert.deepEqual(
    CC.rendererSupportValues,
    ['Supported', 'Partially Supported', 'Unsupported', 'Not Yet Verified']
  );
  // A caller that edited the exported vocabulary must not be able to widen validation.
  CC.rendererSupportValues.push('Probably');
  assert.equal(CC.rendererSupportValues.length, 5);
  throwsMessage('RendererSupport', function () {
    CC.decodeState(mutate('unknown capability', ADDITIVE_V1, '"Supported"', '"Probably"'));
  }, 'a caller-pushed capability label');
  assert.deepEqual(loadContracts().rendererSupportValues, [
    'Supported',
    'Partially Supported',
    'Unsupported',
    'Not Yet Verified'
  ]);
});

test('absent stored data is the canonical empty v1 state', function () {
  const CC = loadContracts();
  const expected = {
    schemaVersion: 1,
    playlists: [],
    members: [],
    sources: [],
    associations: [],
    preferences: [],
    recentWatches: [],
    logicalIdByMemberId: {}
  };
  assert.deepEqual(CC.migrate(null), expected);
  assert.deepEqual(CC.migrate(undefined), expected);
  assert.deepEqual(CC.migrate(''), expected);
  assert.deepEqual(CC.emptyState(), expected);
  // Distinct objects, or two catalogs would share one array and one user's edit would
  // appear inside another state.
  const first = CC.emptyState();
  first.playlists.push({ playlistId: 'x' });
  assert.deepEqual(CC.emptyState().playlists, []);
});

test('standard policy values are the ones the specification settled on', function () {
  const CC = loadContracts();
  assert.deepEqual(CC.standardSourcePolicy(), {
    maxAutomaticAttempts: 3,
    sameSourceRetries: 2,
    connectTimeoutMs: 15000,
    backoffMs: [500, 1500, 4000],
    failedCooldownSeconds: 600,
    bufferingThresholdMs: 30000
  });
  assert.notEqual(CC.standardSourcePolicy(), CC.standardSourcePolicy());
  const policy = CC.standardSourcePolicy();
  policy.backoffMs.push(9999);
  assert.deepEqual(CC.standardSourcePolicy().backoffMs, [500, 1500, 4000]);
});

// ---- 2. the frozen fixtures -------------------------------------------------------

test('catalog-v1.json decodes with its real values and canonical times', function () {
  const CC = loadContracts();
  const text = readFixture('catalog-v1.json');
  const state = CC.decodeState(text);
  assert.equal(state.schemaVersion, 1);
  assert.equal(state.playlists.length, 1);
  const playlist = state.playlists[0];
  assert.equal(playlist.playlistId, 'builtin:live');
  assert.equal(playlist.name, 'CCloud');
  assert.equal(playlist.sourceType, 'builtIn');
  assert.equal(playlist.locationRef, 'builtin:live');
  assert.equal(playlist.enabled, true);
  assert.equal(playlist.refreshStatus, 'ready');
  assert.equal(playlist.channelCount, 0);
  assert.equal(playlist.parsingVersion, 1);
  assert.equal(playlist.lastErrorCode, null);
  // The seconds-precision text the fixture stores is normalized on read, so every later
  // comparison in the app works on one shape.
  assert.equal(playlist.createdAt, '2026-01-01T00:00:00.000Z');
  assert.equal(playlist.lastUpdatedAt, '2026-01-01T00:00:00.000Z');
  assert.equal(playlist.lastSuccessfulRefresh, '2026-01-01T00:00:00.000Z');
  assert.equal(Date.parse(playlist.createdAt), PINNED_EPOCH_MS);
  assert.deepEqual(state.members, []);
  assert.deepEqual(state.sources, []);
  assert.deepEqual(state.associations, []);
  assert.deepEqual(state.preferences, []);
  assert.deepEqual(state.recentWatches, []);
  assert.deepEqual(state.logicalIdByMemberId, {});
  assert.deepEqual(CC.migrate(text), state, 'decodeState and migrate must not diverge');
  const encoded = CC.encodeState(state);
  assert.deepEqual(JSON.parse(encoded), state, 'the frozen fixture round-trips');
  assert.ok(encoded.indexOf('"createdAt":"2026-01-01T00:00:00.000Z"') !== -1);
});

test('the additive document decodes, and only the additive keys are filled', function () {
  const CC = loadContracts();
  const state = CC.decodeState(ADDITIVE_V1);
  assert.deepEqual(state.recentWatches, [], 'an absent recentWatches decodes as empty');
  assert.equal(state.playlists.length, 2);
  assert.equal(state.members.length, 2);
  assert.equal(state.sources.length, 2);
  assert.equal(state.associations.length, 1);
  assert.equal(state.preferences.length, 2);
  assert.deepEqual(state.logicalIdByMemberId, { 'm-1': 'ch-1', 'm-2': 'ch-1' });
  assert.equal(state.members[1].ordinal, 1);
  assert.deepEqual(state.members[0].languages, ['fa']);
  assert.equal(state.members[1].logoUrl, null);
  assert.deepEqual(state.associations[0].memberIds, ['m-1', 'm-2']);
  assert.equal(state.playlists[1].enabled, false);
  assert.equal(state.playlists[1].refreshStatus, 'error');
  assert.equal(state.playlists[1].lastErrorCode, 'refresh_timeout');
  assert.equal(state.playlists[0].createdAt, '2026-01-01T00:00:00.000Z');
  assert.equal(state.playlists[0].lastUpdatedAt, '2026-01-02T03:04:05.123Z');
  assert.equal(state.playlists[1].createdAt, '2026-02-01T00:00:00.500Z');
  assert.equal(state.playlists[1].lastSuccessfulRefresh, '2026-02-02T00:00:00.000Z');

  const first = state.preferences[0];
  assert.deepEqual(first.sourcePolicy, CC.standardSourcePolicy());
  assert.equal(first.favorite, true);
  assert.equal(first.hidden, false);
  assert.equal(first.userOrder, 3);
  assert.equal(first.automaticFailoverEnabled, true);
  assert.equal(first.category, null);
  assert.equal(first.lastSuccessfulSourceId, 's-1');
  // Subtitle keys are the newest additive pair, so the same document proves both halves
  // of the rule: `ch-1` never mentions them and takes the defaults, `ch-2` says them and
  // keeps them.
  assert.equal(first.subtitlesEnabled, true, 'an absent subtitlesEnabled means not yet expressed');
  assert.equal(first.selectedSubtitleTrackId, null, 'an absent track id is no preference');
  assert.equal(state.preferences[1].subtitlesEnabled, false, 'an explicit subtitlesEnabled survives');
  assert.equal(
    state.preferences[1].selectedSubtitleTrackId,
    's-2:sub:1',
    'an explicit track id survives as the opaque string it is'
  );
  assert.deepEqual(state.preferences[1].sourcePolicy, {
    maxAutomaticAttempts: 5,
    sameSourceRetries: 1,
    connectTimeoutMs: 9000,
    backoffMs: [250, 750],
    failedCooldownSeconds: 30,
    bufferingThresholdMs: 1500
  });

  const plain = state.sources[0];
  assert.equal(plain.rendererCapability, 'Supported');
  assert.equal(plain.streamUrl, 'https://stream.example/irib1.m3u8');
  assert.equal(plain.streamSecretRef, null);
  assert.equal(plain.origin, 'playlist');
  assert.equal(plain.health, 'available');
  assert.equal(plain.lastSuccessfulPlaybackAt, '2026-03-01T12:00:00.000Z');
  assert.equal(Date.parse(plain.lastSuccessfulPlaybackAt), 1772366400000);
  assert.equal(plain.lastFailedPlaybackAt, null);
  assert.equal(plain.lastErrorCode, null);
  const secret = state.sources[1];
  assert.equal(secret.rendererCapability, 'Not Yet Verified');
  assert.equal(secret.streamUrl, '', 'a secret-backed source holds no address in memory');
  assert.equal(secret.streamSecretRef, 'secret:ccloud-live-s-2');
  assert.equal(secret.origin, 'user');
  assert.equal(secret.priority, 1);
});

test('a minimal document takes every default the contract allows', function () {
  const CC = loadContracts();
  const state = CC.decodeState(MINIMAL_V1);
  const playlist = state.playlists[0];
  assert.equal(playlist.refreshStatus, 'idle');
  assert.equal(playlist.channelCount, 0);
  assert.equal(playlist.parsingVersion, 1);
  assert.equal(playlist.lastUpdatedAt, null);
  assert.deepEqual(state.members[0].languages, []);
  assert.equal(state.members[0].ordinal, 0);
  assert.equal(state.sources[0].rendererCapability, 'Not Yet Verified');
  assert.equal(state.sources[0].lastSuccessfulPlaybackAt, null);
  const preference = state.preferences[0];
  assert.equal(preference.favorite, false);
  assert.equal(preference.hidden, false);
  assert.equal(preference.automaticFailoverEnabled, true);
  assert.equal(preference.category, null);
  assert.equal(preference.userOrder, null);
  assert.equal(preference.lastSuccessfulSourceId, null);
  assert.equal(preference.subtitlesEnabled, true, 'a pre-subtitle preference reads as subtitles on');
  assert.equal(preference.selectedSubtitleTrackId, null, 'and as no chosen track');
  assert.deepEqual(preference.sourcePolicy, {
    maxAutomaticAttempts: 3,
    sameSourceRetries: 2,
    connectTimeoutMs: 8000,
    backoffMs: [100],
    failedCooldownSeconds: 600,
    bufferingThresholdMs: 30000
  });
  // Defaults are a read tolerance, not a rewrite: what the document did say survives.
  const encoded = CC.encodeState(state);
  assert.ok(encoded.indexOf('"refreshStatus":"idle"') !== -1);
  assert.ok(encoded.indexOf('"languages":[]') !== -1);
  assert.ok(encoded.indexOf('"recentWatches":[]') !== -1);
  assert.deepEqual(JSON.parse(encoded), state, 'the upgrade is loss-free');
});

// ---- 3. canonical text on write ---------------------------------------------------

test('a written document always includes the three additive keys', function () {
  const CC = loadContracts();
  const encoded = CC.encodeState(CC.decodeState(ADDITIVE_V1));
  assert.ok(encoded.indexOf('"recentWatches":[]') !== -1);
  assert.ok(encoded.indexOf('"sourcePolicy"') !== -1);
  assert.ok(encoded.indexOf('"rendererCapability":"Not Yet Verified"') !== -1);
  assert.ok(encoded.indexOf('"watchedAt"') === -1, 'no watch record is invented');
  // The strict half of the date contract: no timestamp leaves as a bare number. A float
  // value would appear as `:1767225600.0` — the pattern is anchored on the value
  // boundary so it cannot fire inside `T00:00:00.000Z`.
  const DATE_FIELDS = [
    'createdAt',
    'lastUpdatedAt',
    'lastSuccessfulRefresh',
    'lastSuccessfulPlaybackAt',
    'lastFailedPlaybackAt'
  ];
  for (const field of DATE_FIELDS) {
    const numeric = new RegExp('"' + field + '":[-0-9]');
    assert.equal(
      encoded.search(numeric),
      -1,
      'the ' + field + ' field must never be written as a bare epoch number'
    );
  }
  for (const field of ['createdAt', 'lastUpdatedAt', 'lastSuccessfulRefresh', 'lastSuccessfulPlaybackAt']) {
    const quoted = new RegExp('"' + field + '":"');
    assert.ok(quoted.test(encoded), 'the ' + field + ' field is written as canonical text');
  }
  assert.ok(!/:[0-9]+\.[0-9]+[,}\]]/.test(encoded), 'no numeric field carries a fraction');
  assert.ok(encoded.startsWith('{"schemaVersion":1'), 'the version is the first key written');
});

// ---- 3b. the subtitle pair: null is absence, and the writer always states both keys ----

test('an explicit null subtitle field is absence, so the default still applies', function () {
  const CC = loadContracts();
  // A v1 document may spell a key with a null value instead of leaving it out. On all three
  // ports those two writings are the same statement, because a null here means "the user never
  // chose", exactly like a missing key. Reading null as a mistyped value would refuse a catalog
  // an older build legitimately saved, and reading it as false would mute someone's captions
  // during a storage upgrade.
  const NULLS =
    '{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],' +
    '"preferences":[{"channelId":"ch-1","subtitlesEnabled":null,"selectedSubtitleTrackId":null}],' +
    '"recentWatches":[],"logicalIdByMemberId":{}}';
  const preference = CC.decodeState(NULLS).preferences[0];
  assert.equal(preference.subtitlesEnabled, true, 'a null subtitle flag reads as the default, not as an error');
  assert.equal(preference.selectedSubtitleTrackId, null, 'a null track id stays absent instead of becoming index 0');
  const encoded = CC.encodeState(CC.decodeState(NULLS));
  assert.ok(
    encoded.indexOf('"subtitlesEnabled":true') !== -1,
    'the resolved default is written on the next save, so the document stops being ambiguous'
  );
  assert.ok(
    encoded.indexOf('"selectedSubtitleTrackId":null') !== -1,
    'and the unmade choice is written as an explicit null, which is this port\'s documented form'
  );
});

test('the writer spells both subtitle keys for every preference row', function () {
  const CC = loadContracts();
  const state = CC.decodeState(ADDITIVE_V1);
  const encoded = CC.encodeState(state);
  const json = JSON.parse(encoded);
  assert.equal(json.preferences.length, 2, 'both preference rows are written');
  for (const row of json.preferences) {
    assert.ok(
      Object.prototype.hasOwnProperty.call(row, 'subtitlesEnabled'),
      'no preference is written without its subtitle flag, whatever the document said'
    );
    assert.ok(
      Object.prototype.hasOwnProperty.call(row, 'selectedSubtitleTrackId'),
      'and none is written without its track id key, so a later reader never has to guess'
    );
  }
  // The row that never mentioned subtitles is upgraded to the default; the row that did is
  // written back unchanged rather than normalized away.
  assert.equal(json.preferences[0].subtitlesEnabled, true, 'an absent flag becomes the default on write');
  assert.equal(json.preferences[0].selectedSubtitleTrackId, null, 'an absent track id stays absent in value');
  assert.equal(json.preferences[1].subtitlesEnabled, false, 'a flag the user turned off stays off');
  assert.equal(json.preferences[1].selectedSubtitleTrackId, 's-2:sub:1', 'a chosen track id survives verbatim');
  // Row-level equality is enough here and carries no date-normalisation question: a
  // preference holds only strings, numbers, booleans and nulls, so the written row and the
  // decoded row must be the same object graph.
  assert.deepEqual(json.preferences, state.preferences, 'both rows survive the read/write cycle unchanged');
});

// ---- 3c. the source's caption track list -----------------------------------------

// One document holds the whole read-side shape: a first track with all seven keys spelled and
// a second that states only an id. Those are the two forms a manifest line can legitimately
// produce, and the second is what makes the descriptor's defaults observable instead of
// assumed. The suite's contract loader evaluates a single module in a sealed scope, so no
// `subtitleTrackId` call appears here - the ids are the opaque strings a reader would find in
// storage, and the derivation itself is guarded in `channel_identity.test.js`.
const TRACK_SOURCE_DOC =
  '{"schemaVersion":1,"playlists":[],"members":[],"sources":[' +
  '{"sourceId":"s-tracks","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture","label":"Tracks","streamUrl":"https://stream.example/tracks.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified",' +
  '"subtitleTracks":[{"trackId":"sub:one","groupId":"g1","language":"fas","name":"زیرنویس فارسی","autoSelect":true,"defaultOn":true,"forced":false},' +
  '{"trackId":"sub:two"}]}],' +
  '"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}';

// Two halves of a source record split around the `subtitleTracks` value, so a malformed list
// can be written without repeating the twelve fields a valid record needs. Neither half is a
// document on its own; only the four rows below, once the halves close around them.
const TRACK_REFUSAL_HEAD =
  '{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-refuse","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture","label":"Refused","streamUrl":"https://stream.example/refuse.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified","subtitleTracks":';
const TRACK_REFUSAL_TAIL = '}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}';

test('a source reads the caption tracks it states, and the ones it does not', function () {
  const CC = loadContracts();
  const source = CC.decodeState(TRACK_SOURCE_DOC).sources[0];
  assert.equal(source.subtitleTracks.length, 2, 'both tracks the source states are read, not just the first');
  assert.equal(source.subtitleTracks[0].trackId, 'sub:one', 'the first id is kept verbatim, because it is opaque');
  assert.equal(source.subtitleTracks[0].groupId, 'g1', 'a stated group is carried, so the parser round need not reopen this shape');
  assert.equal(source.subtitleTracks[0].language, 'fas', 'a stated language is carried');
  assert.equal(source.subtitleTracks[0].name, 'زیرنویس فارسی', 'a stated name is carried');
  assert.equal(source.subtitleTracks[0].autoSelect, true, 'auto-select survives as the boolean it is');
  assert.equal(source.subtitleTracks[0].defaultOn, true, 'default survives as the boolean it is');
  assert.equal(source.subtitleTracks[0].forced, false, 'a spelled false reads false rather than becoming absent');
  // The sparse descriptor is the whole point of reading the list leniently: a manifest that
  // says nothing about flags must not arrive as a forced or default caption the viewer cannot
  // turn off, and it must not fail the document either.
  assert.equal(source.subtitleTracks[1].groupId, null, 'a descriptor that states no group reads as absent, not as an empty string');
  assert.equal(source.subtitleTracks[1].language, null, 'and so does its language');
  assert.equal(source.subtitleTracks[1].name, null, 'and its name');
  assert.equal(source.subtitleTracks[1].autoSelect, false, 'while the three flags read as false, which is the only honest answer to silence');
  assert.equal(source.subtitleTracks[1].defaultOn, false, 'a track nobody asked for is not the default track');
  assert.equal(source.subtitleTracks[1].forced, false, 'and it is not burned in either');
  const written = JSON.parse(CC.encodeState(CC.decodeState(TRACK_SOURCE_DOC)));
  assert.deepEqual(
    written.sources[0].subtitleTracks,
    source.subtitleTracks,
    'every key a descriptor reads is written back, so the list survives a save on this port alone'
  );
  assert.equal(
    Object.keys(written.sources[0].subtitleTracks[1]).length,
    7,
    'the writer spells all seven keys of a sparse descriptor, including the three flags it just resolved'
  );
});

test('an absent caption list and a null one are the same empty list, and the writer always states it', function () {
  const CC = loadContracts();
  // The document predates the key entirely. Refusing it would make every catalog on this port
  // unreadable after an update, which is the one thing an additive v1 key may never do.
  const state = CC.decodeState(ADDITIVE_V1);
  assert.equal(state.sources.length, 2, 'both pre-key source rows decode');
  for (const row of state.sources) {
    assert.deepEqual(row.subtitleTracks, [], 'a source that never listed captions reads as the empty list');
  }
  // Same answer from the other spelling, so a reader never has to tell "said no" from "said nothing".
  const nulled = ADDITIVE_V1.replace('"sourceId": "s-1"', '"sourceId": "s-1", "subtitleTracks": null');
  assert.notEqual(nulled, ADDITIVE_V1, 'the null-caption mutation found its source row');
  assert.deepEqual(
    CC.decodeState(nulled).sources[0].subtitleTracks,
    [],
    'an explicit JSON null list reads as the same empty list the absent key gives'
  );
  const written = JSON.parse(CC.encodeState(state));
  for (const row of written.sources) {
    assert.ok(
      Object.prototype.hasOwnProperty.call(row, 'subtitleTracks'),
      'no source is written without its caption list, whatever the document said'
    );
    assert.deepEqual(row.subtitleTracks, [], 'and the empty list is written as an empty list, not as null');
  }
  // Only the plain row is compared whole: the secret-backed sibling loses `streamUrl` on write
  // under another rule of this codec, which section 4 guards on its own.
  assert.deepEqual(
    written.sources[0],
    state.sources[0],
    'the pre-key row round-trips as the same object graph, so reading the empty list costs nothing on write-back'
  );
});

test('a malformed caption list is refused rather than repaired', function () {
  const CC = loadContracts();
  // Each document is valid JSON whose only defect sits inside the list, so the refusal below
  // comes from the track contract and nothing else. Accepting any of these would put a caption
  // on screen that no manifest stated, or invent an id for a track that never had one - the
  // same fail-closed rule `sourcePolicy` follows one test above.
  const refusals = [
    ['a caption list that is not a list', '"sub:one"'],
    ['a caption track that is not an object', '["sub:one"]'],
    ['a caption track with no id', '[{"language":"fas"}]'],
    ['a non-boolean caption flag', '[{"trackId":"sub:one","autoSelect":"yes"}]'],
    ['a caption id that is not a string', '[{"trackId":7}]']
  ];
  for (const row of refusals) {
    throwsMessage('live catalog', (function (value) {
      return function () {
        CC.decodeState(TRACK_REFUSAL_HEAD + value + TRACK_REFUSAL_TAIL);
      };
    })(row[1]), row[0]);
  }
});

test('the writer refuses a descriptor whose flags were never stated', function () {
  const CC = loadContracts();
  // The read side defaults a flag; the write side may not, because on this port a producer that
  // leaves one out is a bug rather than an old document. Without this pair the writer's
  // `requireBoolean` calls are mutation-blind: everything that reaches `encodeState` through
  // `decodeState` already has its flags filled, so relaxing them would keep every round-trip
  // green while a future parser round wrote a track whose FORCED answer was never computed.
  const state = CC.decodeState(TRACK_SOURCE_DOC);
  state.sources[0].subtitleTracks = [{ trackId: 'sub:stated' }];
  throwsMessage('live catalog', function () {
    CC.encodeState(state);
  }, 'a descriptor with no flags at all');
  state.sources[0].subtitleTracks = [{ trackId: 'sub:stated', autoSelect: true, defaultOn: false }];
  throwsMessage('live catalog', function () {
    CC.encodeState(state);
  }, 'a descriptor that states only two of its three flags');
  state.sources[0].subtitleTracks = [{ trackId: 'sub:stated', autoSelect: true, defaultOn: false, forced: false }];
  assert.deepEqual(
    JSON.parse(CC.encodeState(state)).sources[0].subtitleTracks,
    [{ trackId: 'sub:stated', groupId: null, language: null, name: null, autoSelect: true, defaultOn: false, forced: false }],
    'a fully stated descriptor writes all seven keys in order, which is what the refusal above is protecting'
  );
});

// ---- 4. the secret-omission rule --------------------------------------------------

test('encoding omits streamUrl for a secret-backed source and keeps the reference', function () {
  const CC = loadContracts();
  const state = CC.decodeState(ADDITIVE_V1);
  const encoded = CC.encodeState(state);
  const json = JSON.parse(encoded);
  assert.equal(Object.prototype.hasOwnProperty.call(json.sources[1], 'streamUrl'), false);
  assert.equal(json.sources[1].streamSecretRef, 'secret:ccloud-live-s-2');
  assert.equal(json.sources[0].streamUrl, 'https://stream.example/irib1.m3u8');
  assert.ok(
    encoded.indexOf('secret:ccloud-live-s-2') !== -1,
    'the secret reference itself is written, so omitting the address cannot also drop the reference'
  );
  assert.deepEqual(CC.migrate(encoded), state, 'a secret-backed source round-trips');
});

test('a source with neither an address nor a secret reference is rejected', function () {
  const CC = loadContracts();
  throwsMessage(
    'streamUrl is required unless the address is held in a streamSecretRef',
    function () {
      CC.decodeState(ADDRESSLESS_SOURCE);
    },
    'an addressless source'
  );
  throwsMessage(
    'streamUrl is required unless the address is held in a streamSecretRef',
    function () {
      CC.decodeState(mutate('null streamUrl', ADDRESSLESS_SOURCE, '"protocolHint":"hls",', '"streamUrl":null,"protocolHint":"hls",'));
    },
    'a null streamUrl without a secret reference'
  );
});

// ---- 5. fail-closed on malformed input --------------------------------------------

test('an unsupported schema version is refused on read and on write', function () {
  const CC = loadContracts();
  const future = mutate('schemaVersion 2', ADDITIVE_V1, '"schemaVersion": 1,', '"schemaVersion": 2,');
  throwsMessage('Unsupported live catalog schema', function () {
    CC.decodeState(future);
  }, 'a future schema version on read');
  throwsMessage('Unsupported live catalog schema', function () {
    CC.migrate(future);
  }, 'a future schema version on migrate');
  const state = CC.decodeState(ADDITIVE_V1);
  state.schemaVersion = 2;
  throwsMessage('Unsupported live catalog schema', function () {
    CC.encodeState(state);
  }, 'a future schema version on write');
  state.schemaVersion = 0;
  throwsMessage('Unsupported live catalog schema', function () {
    CC.encodeState(state);
  }, 'a zero schema version on write');
});

test('a malformed schema version is malformed data, not a version problem', function () {
  const CC = loadContracts();
  const cases = [
    ['string schemaVersion', '"schemaVersion": "1",'],
    ['boolean schemaVersion', '"schemaVersion": true,'],
    ['fractional schemaVersion', '"schemaVersion": 1.5,'],
    ['absent schemaVersion', '']
  ];
  for (const entry of cases) {
    throwsMessage(
      /schemaVersion must be an integer|Unsupported live catalog schema/,
      (function (replacement) {
        return function () {
          CC.decodeState(mutate('schemaVersion shape', ADDITIVE_V1, '"schemaVersion": 1,', replacement));
        };
      })(entry[1]),
      entry[0]
    );
  }
});

test('malformed documents fail closed instead of clearing the catalog', function () {
  const CC = loadContracts();
  // Malformed text throws rather than returning an empty state: a caught parse error
  // would be indistinguishable from "the user has no playlists", and the next save would
  // then persist an empty catalog over the real one.
  assert.throws(function () {
    CC.decodeState('{ not json');
  }, 'malformed JSON text must throw');
  assert.throws(function () {
    CC.decodeState('');
  }, 'an empty document straight to decodeState must throw');
  throwsMessage('must be', function () {
    CC.decodeState('[1,2,3]');
  }, 'a top-level array');
  throwsMessage('must be', function () {
    CC.decodeState('"2026-01-01"');
  }, 'a top-level string');
  throwsMessage('must be', function () {
    CC.decodeState(null);
  }, 'a null document straight to decodeState');
  throwsMessage('must be', function () {
    CC.decodeState(7);
  }, 'a numeric document');
  throwsMessage('must be', function () {
    CC.encodeState(null);
  }, 'encoding a null state');
  throwsMessage('must be', function () {
    CC.encodeState('{"schemaVersion":1}');
  }, 'encoding a JSON string instead of a state');
});

test('a present-but-invalid field is never replaced by a default', function () {
  const CC = loadContracts();
  const cases = [
    ['unknown rendererCapability', '"rendererCapability": "Supported",', '"rendererCapability": "Probably",'],
    ['non-string rendererCapability', '"rendererCapability": "Supported",', '"rendererCapability": 3,'],
    ['unknown sourceType', '"sourceType": "builtIn"', '"sourceType": "torrent"'],
    ['unknown health', '"health": "available"', '"health": "weird"'],
    ['unknown origin', '"origin": "playlist"', '"origin": "magic"'],
    ['non-list playlists', '"playlists": [', '"playlists": 7, "ignored": ['],
    ['non-list recentWatches', '"logicalIdByMemberId": {', '"recentWatches": 7,\n  "logicalIdByMemberId": {'],
    ['non-timestamp createdAt', '"createdAt": "2026-01-01T00:00:00Z",', '"createdAt": "yesterday",'],
    ['non-string playlist name', '"name": "CCloud",', '"name": 7,'],
    ['non-object sourcePolicy', '"sourcePolicy": {', '"sourcePolicy": 5, "policyBody": {'],
    ['non-string preference flag', '"favorite": true,', '"favorite": "yes",'],
    ['non-boolean subtitlesEnabled', '"subtitlesEnabled": false,', '"subtitlesEnabled": "yes",'],
    ['non-string selectedSubtitleTrackId', '"selectedSubtitleTrackId": "s-2:sub:1"', '"selectedSubtitleTrackId": 7'],
    ['non-integer member ordinal', '"ordinal": 0', '"ordinal": "first"'],
    ['fractional priority', '"priority": 0,', '"priority": 0.5,']
  ];
  for (const entry of cases) {
    throwsMessage('live catalog', (function (target, replacement) {
      return function () {
        CC.decodeState(mutate(entry[0], ADDITIVE_V1, target, replacement));
      };
    })(entry[1], entry[2]), entry[0]);
  }
  // `true` is not a number in JS, so an unknown enum label cannot sneak in as 1 either.
  throwsMessage('live catalog', function () {
    CC.decodeState(mutate('boolean channelCount', ADDITIVE_V1, '"channelCount": 62,', '"channelCount": true,'));
  }, 'a boolean channelCount');
});

test('a non-RFC3339 timestamp is refused rather than parsed loosely', function () {
  const CC = loadContracts();
  // `new Date(text)` would happily accept "2026-01-01", "2026/01/01" and vendor
  // spellings that the Dart and Swift readers reject, so the shape is checked first.
  // The rejected spellings are the ones `new Date` accepts, plus two the shape rule
  // catches on its own: a one-digit component and hour 24, both of which the Dart and
  // Swift readers refuse.
  const rejected = [
    '2026-01-01',
    '2026-01-01T00:00:00',
    'not a timestamp',
    '2026-01-01T00:00:00+0500',
    '2026-1-01T00:00:00Z',
    '2026-01-01T00:00:00.1Z',
    '2026-01-01T24:00:00Z'
  ];
  for (const value of rejected) {
    throwsMessage(
      'is not an RFC 3339 timestamp',
      (function (text) {
        return function () {
          CC.decodeState(mutate('createdAt shape', ADDITIVE_V1, '"createdAt": "2026-01-01T00:00:00Z",', '"createdAt": "' + text + '",'));
        };
      })(value),
      'a ' + value + ' timestamp'
    );
  }
  // Calendar validity is a separate rule from the shape and carries its own message, and it
  // is the part a delegated parser cannot be trusted with: `new Date` answers each value
  // below with a real day further into the year instead of refusing it, which would store a
  // different date than the user wrote.
  const calendarRejected = [
    '2026-02-31T00:00:00Z',
    '2026-02-29T00:00:00Z',
    '2026-04-31T00:00:00Z',
    '2026-13-01T00:00:00Z',
    '2026-00-10T00:00:00Z',
    '2026-01-00T00:00:00Z'
  ];
  for (const value of calendarRejected) {
    throwsMessage(
      'is not a real calendar instant',
      (function (text) {
        return function () {
          CC.decodeState(mutate('calendar ' + text, ADDITIVE_V1, '"createdAt": "2026-01-01T00:00:00Z",', '"createdAt": "' + text + '",'));
        };
      })(value),
      'a ' + value + ' calendar day'
    );
  }
  // The accepted spellings are exactly the two the format clause allows, plus an offset,
  // and each normalizes to canonical UTC text. `2026-01-01T00:00:00Z` with no fraction is
  // the form the frozen `catalog-v1.json` fixture carries, so refusing it would make this
  // port unable to read the document all three ports agree on.
  const accepted = [
    ['2026-01-01T00:00:00Z', '2026-01-01T00:00:00.000Z'],
    ['2026-01-01T00:00:00.123Z', '2026-01-01T00:00:00.123Z'],
    ['2026-01-01T05:30:00.000+05:30', '2026-01-01T00:00:00.000Z'],
    ['2026-01-01T21:00:00.000-03:00', '2026-01-02T00:00:00.000Z'],
    // The leap rule has to be a rule and not a blanket "February stops at 28", so the pair
    // sits in the same table as the refusals above.
    ['2028-02-29T00:00:00Z', '2028-02-29T00:00:00.000Z']
  ];
  for (const entry of accepted) {
    const normalized = CC.decodeState(
      mutate('accepted ' + entry[0], ADDITIVE_V1, '"createdAt": "2026-01-01T00:00:00Z",', '"createdAt": ' + '"' + entry[0] + '",')
    );
    assert.equal(
      normalized.playlists[0].createdAt,
      entry[1],
      'a ' + entry[0] + ' timestamp must normalize to ' + entry[1]
    );
  }
  const offset = CC.decodeState(
    mutate('offset instant', ADDITIVE_V1, '"createdAt": "2026-01-01T00:00:00Z",', '"createdAt": "2026-01-01T05:00:00+05:00",')
  );
  assert.equal(offset.playlists[0].createdAt, '2026-01-01T00:00:00.000Z');
  assert.equal(Date.parse(offset.playlists[0].createdAt), PINNED_EPOCH_MS);
});

// ---- 6. runtime-only shapes -------------------------------------------------------

test('attempt context is identity only, validated and never persisted', function () {
  const CC = loadContracts();
  const attempt = CC.attemptContext('gen-1', 'builtin:live', 'ch-1', 's-1', 1, 'identity-1');
  assert.deepEqual(attempt, {
    requestGeneration: 'gen-1',
    playlistId: 'builtin:live',
    logicalChannelId: 'ch-1',
    sourceId: 's-1',
    attemptNumber: 1,
    stableMediaIdentity: 'identity-1'
  });
  assert.deepEqual(Object.keys(attempt), [
    'requestGeneration',
    'playlistId',
    'logicalChannelId',
    'sourceId',
    'attemptNumber',
    'stableMediaIdentity'
  ]);
  throwsMessage('live catalog', function () {
    CC.attemptContext('gen-1', 'pl', 'ch', 's', 'first', 'id');
  }, 'a non-integer attempt number');
  throwsMessage('live catalog', function () {
    CC.attemptContext('gen-1', 'pl', 'ch', 's', 1, undefined);
  }, 'a missing media identity');
  // A stale generation must be distinguishable, or a callback from a superseded player
  // session could commit state for a channel the user already left.
  const stale = CC.attemptContext('gen-0', 'builtin:live', 'ch-1', 's-1', 1, 'identity-1');
  assert.notEqual(JSON.stringify(stale), JSON.stringify(attempt));
  const encoded = CC.encodeState(CC.emptyState());
  assert.ok(encoded.indexOf('requestGeneration') === -1, 'an attempt is not part of stored state');
});

test('playback context copies the candidate order it is given', function () {
  const CC = loadContracts();
  const sourceIds = ['s-1', 's-2'];
  const policy = CC.standardSourcePolicy();
  const context = CC.liveContext('builtin:live', 'ch-1', sourceIds, true, policy);
  assert.deepEqual(context.sourceIds, ['s-1', 's-2']);
  sourceIds.push('s-3');
  policy.maxAutomaticAttempts = 99;
  policy.backoffMs = [];
  // Candidate order is the failover specification, and a policy edited after the attempt
  // started must not change a running attempt.
  assert.deepEqual(context.sourceIds, ['s-1', 's-2']);
  assert.equal(context.sourcePolicy.maxAutomaticAttempts, 3);
  assert.deepEqual(context.sourcePolicy.backoffMs, [500, 1500, 4000]);
  throwsMessage('live catalog', function () {
    CC.liveContext('pl', 'ch', 's-1', true, CC.standardSourcePolicy());
  }, 'a non-array candidate list');
  throwsMessage('live catalog', function () {
    CC.liveContext('pl', 'ch', ['s-1'], 'yes', CC.standardSourcePolicy());
  }, 'a non-boolean failover flag');
});

test('catalog issues normalize an absent line to null', function () {
  const CC = loadContracts();
  assert.deepEqual(CC.issue('playlist_unreachable', 'Playlist unreachable', 12), {
    code: 'playlist_unreachable',
    message: 'Playlist unreachable',
    line: 12
  });
  assert.deepEqual(CC.issue('no_tvg', 'No TVG id'), {
    code: 'no_tvg',
    message: 'No TVG id',
    line: null
  });
  throwsMessage('live catalog', function () {
    CC.issue('a', 'b', '12');
  }, 'a non-integer line');
  throwsMessage('live catalog', function () {
    CC.issue(null, 'b');
  }, 'a missing issue code');
});

test('a unified snapshot is timestamped canonically and leaks no secret address', function () {
  const CC = loadContracts();
  const state = CC.decodeState(ADDITIVE_V1);
  const channel = {
    channelId: 'ch-1',
    displayName: 'IRIB 1',
    normalizedName: 'irib 1',
    logoUrl: null,
    category: 'General',
    countryCode: 'IR',
    languages: ['fa'],
    memberIds: ['m-1', 'm-2'],
    sources: [state.sources[1], state.sources[0]],
    favorite: true,
    hidden: false,
    userOrder: null,
    automaticFailoverEnabled: true,
    sourcePolicy: CC.standardSourcePolicy(),
    lastSuccessfulSourceId: 's-2'
  };
  const snapshot = CC.snapshot(
    4,
    '2026-01-01T00:00:00Z',
    state.playlists,
    [channel],
    [CC.issue('playlist_unreachable', 'Playlist unreachable', 12)]
  );
  assert.equal(snapshot.revision, 4);
  assert.equal(snapshot.generatedAt, '2026-01-01T00:00:00.000Z');
  assert.equal(snapshot.playlists.length, 2);
  assert.equal(snapshot.channels.length, 1);
  assert.equal(snapshot.channels[0].sources.length, 2);
  assert.deepEqual(snapshot.channels[0].memberIds, ['m-1', 'm-2']);
  assert.deepEqual(snapshot.issues[0], {
    code: 'playlist_unreachable',
    message: 'Playlist unreachable',
    line: 12
  });
  // Two sources, one addressed and one secret-backed: the omission rule has to hold for
  // the second while the first keeps its address, which a blanket "no streamUrl text"
  // assertion could not tell apart.
  assert.equal(snapshot.channels[0].sources[1].streamUrl, 'https://stream.example/irib1.m3u8');
  assert.equal(
    Object.prototype.hasOwnProperty.call(snapshot.channels[0].sources[0], 'streamUrl'),
    false
  );
  const text = JSON.stringify(snapshot);
  assert.ok(text.indexOf('"streamUrl":"https://stream.example/irib1.m3u8"') !== -1);
  assert.equal(text.split('"streamUrl"').length - 1, 1, 'one address key for two sources');
  assert.ok(text.indexOf('"generatedAt":"2026-01-01T00:00:00.000Z"') !== -1);
  throwsMessage('live catalog', function () {
    CC.snapshot(1, 'yesterday', [], [], []);
  }, 'a snapshot with an unparseable generation time');
  throwsMessage('live catalog', function () {
    CC.snapshot(1, '2026-01-01T00:00:00Z', [], [{}], []);
  }, 'a snapshot with an empty channel');
});

// ---- 7. the legacy stores and the language ceiling --------------------------------

test('the legacy webOS document is still the shape B4 must migrate from', function () {
  const bytes = fs.readFileSync(LEGACY_FIXTURE_PATH);
  const text = bytes.toString('utf8');
  // Pinned byte for byte: B4-J's migration reads this shape, and a fixture quietly
  // edited to look like the new contract would make that test prove nothing.
  assert.equal(
    text,
    '{"ccloud.favorites":[{"item":{"id":7,"title":"Legacy Movie"},"addedAt":"2026-01-02T03:04:05Z"}],' +
      '"ccloud.history":[{"item":{"id":7,"title":"Legacy Movie"},"lastWatchedAt":"2026-01-03T03:04:05Z","progress":0.5,"episodes":[]}],' +
      '"ccloud.settings":{"appearance":"dark","preferredQuality":"auto"}}'
  );
  assert.equal(Buffer.compare(Buffer.from(text, 'utf8'), bytes), 0);
  const parsed = JSON.parse(text);
  assert.deepEqual(Object.keys(parsed), [
    'ccloud.favorites',
    'ccloud.history',
    'ccloud.settings'
  ]);
  assert.equal(parsed['ccloud.favorites'][0].item.title, 'Legacy Movie');
  assert.equal(parsed['ccloud.history'][0].progress, 0.5);

  // The contract layer does not read those keys, and refuses to treat the legacy document
  // as a catalog: silently returning an empty state here would let B4's first save erase
  // the user's favorites.
  const CC = loadContracts();
  throwsMessage('live catalog', function () {
    CC.decodeState(text);
  }, 'the legacy storage document');
  throwsMessage('live catalog', function () {
    CC.migrate(text);
  }, 'the legacy storage document through migrate');
});

// A crude slice is enough here and is deliberately not a JavaScript tokenizer: the module
// this scans is one IIFE of plain ES5-style code, so the only comment markers in the file
// are the ones this removes, and every string literal in it is quoted on one line.
function codeOnly(source) {
  var out = '';
  var i = 0;
  while (i < source.length) {
    if (source[i] === '/' && source[i + 1] === '/') {
      while (i < source.length && source[i] !== '\n') {
        i += 1;
      }
      continue;
    }
    if (source[i] === '/' && source[i + 1] === '*') {
      i += 2;
      while (i < source.length && !(source[i] === '*' && source[i + 1] === '/')) {
        if (source[i] === '\n') {
          out += '\n';
        }
        i += 1;
      }
      i += 2;
      continue;
    }
    if (source[i] === '"' || source[i] === "'") {
      var quote = source[i];
      out += quote;
      i += 1;
      while (i < source.length && source[i] !== quote) {
        if (source[i] === '\\') {
          out += source[i];
          i += 1;
        }
        out += source[i];
        i += 1;
      }
      out += quote;
      i += 1;
      continue;
    }
    out += source[i];
    i += 1;
  }
  return out;
}

test('the module stays inside the language ceiling the webOS build is checked against', function () {
  const code = codeOnly(moduleSource());
  // Split into two lists, because the two reasons are different and a single list would
  // misreport both. The first group is the runtime ceiling: `webos_app` ships to webOS 4,
  // whose Chromium 68 has no optional chaining, nullish coalescing, `flat`, `flatMap`,
  // `globalThis` or `Object.fromEntries`, so one of those is a TypeError on the TV that no
  // laptop run reproduces. `node --check`, which is what CI actually executes, accepts all
  // of them, so the ceiling has to be enforced by text.
  const runtimeCeiling = [
    ['optional chaining', /\?\./],
    ['nullish coalescing', /\?\?/],
    ['Array.prototype.flat', /\.flat\(/],
    ['Array.prototype.flatMap', /\.flatMap\(/],
    ['Object.fromEntries', /Object\.fromEntries/],
    ['Object.entries', /Object\.entries/],
    ['globalThis', /\bglobalThis\b/],
    ['BigInt', /\bBigInt\b/],
    ['logical assignment', /(\|\||&&|\?\?)=/],
    ['private class field', /#[A-Za-z]/]
  ];
  for (const entry of runtimeCeiling) {
    assert.equal(
      entry[1].test(code),
      false,
      MODULE_NAME + ' must not use ' + entry[0] + ' (Chromium 68 ceiling)'
    );
  }
  // The second group is the repository's style ceiling, not a runtime requirement: every
  // other file in `webos_app/app/js` is ES5-shaped (`var`, function expressions, string
  // concatenation), and `store.js:70` is the timestamp idiom this codec pins. Keeping one
  // idiom across the bundle is what lets a reader audit the whole file without wondering
  // which constructs the oldest device in the field supports.
  const repoStyle = [
    ['arrow function', /=>/],
    ['template literal', /`/],
    ['const declaration', /(^|[^\w$.])const\s/],
    ['let declaration', /(^|[^\w$.])let\s/],
    ['class declaration', /(^|[^\w$.])class\s/],
    ['async function', /(^|[^\w$.])async\s+function/],
    ['await expression', /(^|[^\w$.])await\s/],
    ['spread or rest operator', /\.\.\./]
  ];
  for (const entry of repoStyle) {
    assert.equal(
      entry[1].test(code),
      false,
      MODULE_NAME + ' should stay in the ES5-shaped idiom of webos_app/app/js: ' + entry[0]
    );
  }
  assert.ok(/\bfor\s*\(/.test(code), 'the module walks its lists with explicit index loops');
  assert.ok(
    /^window\.CC = window\.CC \|\| \{\};$/m.test(code),
    'the module attaches to the existing CC namespace instead of replacing it'
  );
  // A contract layer that reached for storage or the network could not be tested without a
  // device, and device runs are not available here.
  for (const forbidden of [
    'localStorage',
    'sessionStorage',
    'indexedDB',
    'fetch(',
    'XMLHttpRequest',
    'require(',
    'document.',
    'WebSocket'
  ]) {
    assert.ok(code.indexOf(forbidden) === -1, MODULE_NAME + ' must not touch ' + forbidden);
  }
});

// ---- 8. the caption-bearing shared document (task #130, item I-2) ----------------------

// Section 3c pinned what this port does with a caption list it was handed. What was missing is the
// interop claim: the same *document* has to survive on all three ports, and the only way to say that
// without a developer machine in the loop is one fixture that all three read byte for byte.
// `Tests/fixtures/migration/catalog-subtitles-v1.json` is that file. Cross-port agreement is asserted
// from the three runner logs, never from byte equality of serialized output - this port spells every
// optional key as null in insertion order, Swift sorts keys and omits nil optionals, and Dart keeps
// insertion order while spelling nulls, so the emitted texts cannot match while the parsed states must.
const SUBTITLE_DOC_FIXTURE = 'catalog-subtitles-v1.json';

function keyCount(list) {
  var out = [];
  for (var i = 0; i < list.length; i += 1) {
    out.push(Object.keys(list[i]).length);
  }
  return out;
}

test('the caption-bearing shared document round-trips through this port without losing a case', function () {
  const CC = loadContracts();
  const text = readFixture(SUBTITLE_DOC_FIXTURE);
  const raw = JSON.parse(text);
  // The fixture's own counts first, straight from the bytes. Every port asserts these against what it
  // actually read, so a row added for one port cannot go unread by the other two - the same discipline
  // `recipe_vectors.json` states for `vectorCount`.
  assert.equal(raw.sources.length, raw.caseCount, 'every caption case is present in the document');
  assert.equal(raw.preferences.length, raw.preferenceCount, 'every caption preference case is present too');
  var flattened = [];
  var total = 0;
  for (var s = 0; s < raw.sources.length; s += 1) {
    var rows = raw.sources[s].subtitleTracks || [];
    total += rows.length;
    for (var t = 0; t < rows.length; t += 1) {
      flattened.push(Object.keys(rows[t]).length);
    }
  }
  assert.equal(total, raw.trackTotal, 'the declared track total matches the lists in document order');
  assert.deepEqual(keyCount(raw.sources), raw.sourceKeyCounts, 'each source row holds the keys the fixture says it holds');
  assert.deepEqual(flattened, raw.trackKeyCounts, 'each descriptor row holds the keys the fixture says it holds');
  // Eighteen fields is the source record's contract, and it is pinned from the document rather than
  // from any port's encoder: `subtitleTracks` joined the record in §71 without a schema bump, and the
  // write sides differ on purpose, so only the input bytes state the full field count.
  assert.equal(raw.sourceKeyCounts[0], 18, 'a stated caption list is the eighteenth field of a source record');
  assert.equal(raw.trackKeyCounts[0], 7, 'a descriptor is seven keys and never more');

  const first = CC.decodeState(text);
  const second = CC.decodeState(CC.encodeState(first));
  assert.deepEqual(
    second,
    first,
    'every caption the document stated, and every caption it did not state, comes back through this port alone'
  );
  const third = CC.decodeState(CC.encodeState(second));
  assert.deepEqual(
    third,
    second,
    'the round trip is a fixed point, so a second save cannot drift a caption the first save already wrote'
  );

  assert.equal(first.sources.length, 6, 'the decoded state carries all six caption cases');
  assert.deepEqual(
    first.sources[0].subtitleTracks[1],
    { trackId: 'sub:migfull2', groupId: 'gmigalpha', language: 'ara', name: 'Migcaptwo', autoSelect: false, defaultOn: true, forced: true },
    'a full descriptor keeps all seven keys verbatim, including the three flags a caller must not guess'
  );
  assert.deepEqual(
    first.sources[1].subtitleTracks[0],
    { trackId: 'sub:migsparse1', groupId: null, language: null, name: null, autoSelect: false, defaultOn: false, forced: false },
    'a descriptor that states nothing but its id reads as silence, never as a forced or default caption'
  );
  assert.equal(first.sources[1].subtitleTracks[1].language, 'fas', 'the one stated field of a partial descriptor survives');
  assert.equal(first.sources[1].subtitleTracks[1].name, null, 'and the unstated one stays null rather than becoming empty');
  assert.equal(first.sources[2].subtitleTracks[0].language, '', 'a present-but-empty language is the empty string, which is a different statement from silence');
  assert.equal(first.sources[2].subtitleTracks[0].groupId, '', 'and so is an empty group');
  assert.deepEqual(first.sources[3].subtitleTracks, [], 'a row with no caption key at all reads as an empty list');
  assert.deepEqual(first.sources[4].subtitleTracks, [], 'and is indistinguishable from a row that spelled the empty list');
  assert.ok(
    Object.prototype.hasOwnProperty.call(first.sources[3], 'subtitleTracks'),
    'the reader fills the absent key rather than leaving it undefined, so a caller never has to branch on it'
  );
  // The two rules this round must not blur into each other: captions survive, the address does not.
  assert.equal(first.sources[5].streamUrl, '', 'a secret-backed source decodes with an empty address');
  assert.equal(first.sources[5].streamSecretRef, 'secret:ccloud-mig-s-6', 'and keeps only the reference');
  assert.equal(first.sources[5].subtitleTracks.length, 1, 'while its caption list survives untouched');
  const rewritten = JSON.parse(CC.encodeState(first));
  assert.equal(
    Object.prototype.hasOwnProperty.call(rewritten.sources[5], 'streamUrl'),
    false,
    're-encoding a caption-bearing catalog still omits the secret-backed address'
  );
  assert.equal(rewritten.sources[5].subtitleTracks[0].trackId, 'sub:migsecret1', 'and still writes that source captions');

  assert.deepEqual(
    first.preferences.map(function (row) {
      return [row.subtitlesEnabled, row.selectedSubtitleTrackId];
    }),
    [
      [true, 'sub:migfull2'],
      [true, null],
      [false, 'sub:migempty1'],
      [true, null],
      [true, null],
      [false, 'sub:migmissing']
    ],
    'the six preference spellings of a caption choice - stated, key absent, off with an id, both null, on with no id, off with a foreign id - read as one table on this port'
  );
});

test('the resolver answers "no preference" for every miss the shared document can express', function () {
  const CC = loadContracts();
  const state = CC.decodeState(readFixture(SUBTITLE_DOC_FIXTURE));
  const hit = CC.resolveSubtitleTrack(state.sources[0], 'sub:migfull2');
  assert.ok(hit, 'a stored id that the source states is found');
  assert.equal(hit.trackId, 'sub:migfull2', 'and the found track is the one the user picked, not the list head');
  assert.equal(state.sources[0].subtitleTracks[0].trackId, 'sub:migfull1', 'which is a different track from the first entry');
  // Each miss below is a different reason to have nothing, and all four answer the same way.
  assert.equal(CC.resolveSubtitleTrack(state.sources[4], 'sub:migfull1'), null, 'an empty list holds nothing for any id');
  assert.equal(CC.resolveSubtitleTrack(state.sources[3], 'sub:migfull1'), null, 'and neither does a list the document never stated');
  assert.equal(CC.resolveSubtitleTrack(state.sources[5], 'sub:migfull1'), null, 'an id minted for another source cannot resolve here');
  assert.equal(CC.resolveSubtitleTrack(state.sources[0], null), null, 'a null selection is a preference the user never made');
  assert.equal(CC.resolveSubtitleTrack(state.sources[0], 'sub:migempty1'), null, 'a caption that exists on a sibling source is still a miss on this one');
  // The stored case in the fixture that has a preference and no matching track, read through the
  // preference it actually arrived with.
  const orphan = CC.resolveSubtitleTrack(state.sources[5], state.preferences[5].selectedSubtitleTrackId);
  assert.equal(orphan, null, 'a caption choice orphaned by a relabel resolves to nothing rather than to whatever the list starts with');
  assert.equal(state.sources[5].subtitleTracks.length, 1, 'even though that list is not empty, so the refusal is the rule and not the absence of a candidate');
  // Port-specific by construction: on this port the selection arrives untyped, so a non-string is a
  // malformed document and throws. Dart and Swift type the field at compile time and cannot express
  // the case, so no cross-port expectation is claimed for it anywhere in this round.
  throwsMessage('live catalog', function () {
    CC.resolveSubtitleTrack(state.sources[0], 0);
  }, 'a selection that is not a string');
});

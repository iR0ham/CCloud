/* Task B4-3 S1-H (review finding G6): the language ceiling over the whole webOS bundle.
 *
 * Five suites check a language ceiling today — `live_contracts.test.js:971`, `playlist_parser.test.js:877`,
 * `channel_identity.test.js:1600`, `live_catalog_store.test.js:484`, `live_source_composer.test.js:622` — and
 * together they name seven modules. `webos_app/app/js` holds twenty-five `.js` files, so eighteen sat outside
 * every ceiling check, including the only production line the reviewed range added (`api.js:372`). A rule that
 * covers the newest files by accident is not a rule: `node --check`, which is what CI runs for syntax, accepts
 * optional chaining, `Object.fromEntries`, private fields and template literals alike, so one of them reaching
 * a webOS 4 TV is a runtime TypeError that no laptop run reproduces.
 *
 * This suite closes the gap by walking the directory recursively and applying the *strictest union* of the five
 * lists — twenty-three category probes and thirteen host-API tokens — so a construct any suite forbids is
 * forbidden everywhere. It does not replace those suites: each still pins its own module list plus the
 * module-specific rules (namespace attachment, explicit index loops, sibling reassignment) a generic walk cannot
 * express. The union is guarded from the other side by the last test below, which reads those suites' own token
 * lists out of their sources and fails if one of them gains a probe this file does not carry.
 *
 * Two things are ratcheted, both in the direction that keeps debt visible:
 *
 *  * the walked file set must equal `EXPECTED_FILES`, so a module cannot leave the gate by being renamed,
 *    deleted or moved, and a new one enters it unforgiven;
 *  * every `LEDGER` entry must still be exercised by the walk, so fixing a violation means deleting its line —
 *    the allowlist can only shrink, never quietly accrete.
 *
 * `LEDGER` is the pre-existing debt, obtained by reading the bundle. `Object.assign` is the only ceiling-category
 * construct outside the gated modules (one call at `player.js:229`, three at `store.js:17,36,41`), and the
 * host-API tokens are the app's own owners: storage in `util.js`, network in `net.js`, DOM in `app.js`,
 * `nav.js`, `ui.js`, `player.js`, `store.js` and `screens/home.js`, cache timestamps in `api.js`, and the
 * `CC.store` namespace definition plus the two modules that call it. Nothing is weakened by this list: a file
 * that is not named in it is checked against all thirty-six probes at once.
 *
 * The counts quoted above come from static reading of the sources, not from this run; the tightness test is what
 * turns them into a measured fact. If the runner disagrees, the ledger line and the dated `EXECUTION_LOG.md`
 * addendum are corrected in their own commit, the way any other finding is handled.
 *
 * That correction was not needed, and the sentence above stands as it was written at `b174257`. The run at
 * `ac3abc6` executed this file for the first time and measured the two figures it leans on: hosted job
 * `141141810172` (run `46197465362`) shows this suite's six tests as `ok 68` through `ok 73` at log lines
 * 505-546 and the walk's own totals at lines 1076-1081 — `# tests 178`, `# pass 178`, `# fail 0`, `# skipped 0`.
 * So the twenty-five-module bundle count is a runner measurement now (`ok 68` is exactly that equality), the
 * `LEDGER` was neither short nor stale (`ok 70` and `ok 71`), and the probe set is not vacuous (`ok 72`).
 *
 * Addendum, task #66 (2026-11-29): `live_multi_source.js` joined the bundle, so the set equality now measures
 * twenty-six files and the sentence above, which counted twenty-five, stands as the measurement it was written
 * from. Nothing was added to the `LEDGER`, which is the point of that sentence rather than a fortunate side
 * effect: the new module and the `screens/live.js` call site clear the union of all three probe lists untouched,
 * and `Tests/webos/live_multi_source.test.js` pins that as its own case so a future edit has to either stay
 * clean or record the debt it is knowingly taking on.
 */
'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const ROOT = path.resolve(__dirname, '../..');
const JS_DIR = path.join(ROOT, 'webos_app', 'app', 'js');
const SUITE_DIR = __dirname;

// Comment removal that can only lose text on the line it cuts, never invent it on another. That property is the
// whole requirement here: an invented hit would put phantom debt into `LEDGER`, and the ratchet below only lets
// entries go away, so a phantom would outlive the construct it was blamed on.
//
// Two existing idioms were measured against this bundle and neither holds. The global `//`-to-end-of-line slice
// that `live_catalog_store.test.js:478` and `live_source_composer.test.js:616` use is quote-blind, so on the three
// lines that carry a `//` inside a string literal — `playlist_parser.js:338` (`hasPrefix(path, '//')`), `:362` and
// `:521` (`'://'`) — it deletes an odd number of quotes and leaves the file's apostrophes mis-paired. The next
// blanking pass then treats a real M3U tag such as `'#EXTM3U'` as code, and the file is reported as using a
// private class field, which it does not. The quote-aware scanner at `channel_identity.test.js:1452` is better
// inside one library module and worse across the bundle: it carries string state across lines, so the apostrophe
// inside the regular-expression literal at `util.js:15` (`.replace(/'/g, '&#39;')`) desynchronises the rest of
// that file and hands doc-comment prose, backticks included, to the probes as code.
//
// What this does instead: block comments go first and globally, which is safe because no `/*` in the walked set
// sits inside a string literal (a quote followed by `/*` returns zero matches across `webos_app/app/js`); line
// comments then go per line, cut only at a `//` that is not inside a quoted literal, with the quote scan
// restarting on every line so an unterminated literal cannot corrupt the next one. Two residual costs, both
// measured rather than assumed. One cuts too much: `\/\/` at `api.js:211,212,213` opens a quote on the regex's
// own characters, so the tail of those three lines is dropped — losing text can only hide debt, never invent it.
// The other keeps too much: an apostrophe inside a regular-expression literal leaves the rest of that line
// "inside a string", so a genuine `//` comment later on the same line would reach the probes as code. No line in
// the walked set has that shape (a scan for a regex-literal apostrophe followed by `//` on one line returns zero
// matches under `webos_app/app/js`; `util.js:15` is the only such apostrophe and has no trailing comment), and
// the ledger-shrink ratchet is what fails if that stops being true, because a hidden hit strands the entry that
// named it and an invented one strands a token no source still uses.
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

// String literals blanked, exactly as `channel_identity.test.js:1495` and `playlist_parser.test.js:870` do it,
// for the one probe the bundle's own vocabulary would defeat: `querySelector('#p-seek')` and the `'#EXTM3U'` tag
// are strings, not class fields, and the field probe has to be able to tell the two apart. The whole bundle
// contains only CSS selectors (`#p`, `#hero`, `#feed`, …) and M3U tags (`#EXTINF`, `#EXTM3U`) in that shape, all
// inside quotes, which is why the blanked probe reports zero and can be trusted to report a real field.
function stringsBlanked(code) {
  return code.replace(/"[^"]*"/g, '""').replace(/'[^']*'/g, "''");
}

// The union of the five suites' runtime lists: Chromium 68 genuinely lacks these or shapes them differently, so
// one is a TypeError or a silently different result on the oldest device in the field.
const RUNTIME_CEILING = [
  ['optional chaining', /\?\./],
  ['nullish coalescing', /\?\?/],
  ['Array.prototype.flat', /\.flat\(/],
  ['Array.prototype.flatMap', /\.flatMap\(/],
  ['Array.prototype.includes', /\.includes\(/],
  ['Object.fromEntries', /Object\.fromEntries/],
  ['Object.entries', /Object\.entries/],
  ['Object.assign', /Object\.assign/],
  ['globalThis', /\bglobalThis\b/],
  ['BigInt', /\bBigInt\b/],
  ['logical assignment', /(\|\||&&|\?\?)=/],
  ['Number.isInteger', /Number\.isInteger/],
  ['String.prototype.padStart', /\.padStart\(/],
  ['String.prototype.trimStart', /\.trimStart\(/]
];

// The private-class-field probe is kept apart because it runs on `stringsBlanked`, not on the raw slice.
const PRIVATE_FIELD = ['private class field', /#[A-Za-z]/];

// The union of the five suites' style lists: not a runtime requirement but the repository's own idiom for
// `webos_app/app/js`, which is what lets a reader audit a file without guessing which constructs the TV supports.
const REPO_STYLE = [
  ['arrow function', /=>/],
  ['template literal', /`/],
  ['const declaration', /(^|[^\w$.])const\s/],
  ['let declaration', /(^|[^\w$.])let\s/],
  ['class declaration', /(^|[^\w$.])class\s/],
  ['async function', /(^|[^\w$.])async\s+function/],
  ['await expression', /(^|[^\w$.])await\s/],
  ['spread or rest operator', /\.\.\./]
];

// The union of the five suites' host-API lists, as plain substrings, because these are calls a bundle module may
// not reach on its own: `util.js` owns storage, `net.js` owns the network, and the DOM belongs to the shell and
// the screens. `CC.store` is listed because the seam suites forbid a second storage handle anywhere but `util.js`.
const HOST_APIS = [
  'localStorage',
  'sessionStorage',
  'indexedDB',
  'fetch(',
  'XMLHttpRequest',
  'require(',
  'document.',
  'WebSocket',
  'new URL(',
  'URLSearchParams',
  'TextEncoder',
  'Date.now(',
  'CC.store'
];

// Measured pre-existing debt. Keys are bundle-relative paths, values the exact probe names the walk hits. Adding
// to this list is a decision rather than a fix: the entry records that the ceiling was knowingly broken here.
const LEDGER = {
  'api.js': { 'Date.now(': true },
  'app.js': { 'document.': true },
  'live_catalog_store.js': { 'CC.store': true },
  'nav.js': { 'document.': true },
  'net.js': { 'fetch(': true },
  'player.js': { 'Object.assign': true, 'document.': true, 'Date.now(': true },
  'screens/home.js': { 'document.': true },
  'store.js': { 'Object.assign': true, 'document.': true, 'CC.store': true },
  'ui.js': { 'document.': true },
  'util.js': { 'CC.store': true, 'localStorage': true, 'Date.now(': true }
};

// The eighteen top-level modules and the eight screens, pinned rather than discovered: a file that leaves this
// set by being renamed or deleted has to be noticed, because the ceiling it escaped was the point.
const EXPECTED_FILES = [
  'api.js',
  'app.js',
  'builtin_catalog_adapter.js',
  'channel_identity.js',
  'feed.js',
  'live_catalog_store.js',
  'live_multi_source.js',
  'live_source_composer.js',
  'nav.js',
  'net.js',
  'player.js',
  'playlist_contracts.js',
  'playlist_parser.js',
  'screens/browse.js',
  'screens/countries.js',
  'screens/detail.js',
  'screens/home.js',
  'screens/library.js',
  'screens/live.js',
  'screens/search.js',
  'screens/settings.js',
  'store.js',
  'ui.js',
  'unified_catalog.js',
  'util.js',
  'version.js'
];

// The modules the five per-suite ceiling checks name today, spelled out so the coverage claim is testable rather
// than a sentence in a comment.
const ALREADY_GATED = [
  'playlist_contracts.js',
  'playlist_parser.js',
  'live_catalog_store.js',
  'live_source_composer.js',
  'channel_identity.js',
  'unified_catalog.js',
  'builtin_catalog_adapter.js'
];

const CEILING_SUITES = [
  'live_contracts.test.js',
  'playlist_parser.test.js',
  'channel_identity.test.js',
  'live_catalog_store.test.js',
  'live_source_composer.test.js'
];

function walk(dir, prefix) {
  var found = [];
  var entries = fs.readdirSync(dir, { withFileTypes: true });
  for (var i = 0; i < entries.length; i += 1) {
    var name = entries[i].name;
    var rel = prefix ? prefix + '/' + name : name;
    if (entries[i].isDirectory()) {
      found = found.concat(walk(path.join(dir, name), rel));
    } else if (/\.js$/.test(name)) {
      found.push(rel);
    }
  }
  return found.sort();
}

// Every probe, applied to one bundle file's text. Returns the names that fired.
function violations(source) {
  var code = codeOnly(source);
  var blanked = stringsBlanked(code);
  var hit = [];
  var lists = [RUNTIME_CEILING, REPO_STYLE];
  for (var list = 0; list < lists.length; list += 1) {
    for (var i = 0; i < lists[list].length; i += 1) {
      if (lists[list][i][1].test(code)) {
        hit.push(lists[list][i][0]);
      }
    }
  }
  if (PRIVATE_FIELD[1].test(blanked)) {
    hit.push(PRIVATE_FIELD[0]);
  }
  for (var h = 0; h < HOST_APIS.length; h += 1) {
    if (code.indexOf(HOST_APIS[h]) !== -1) {
      hit.push(HOST_APIS[h]);
    }
  }
  return hit;
}

function readBundle(rel) {
  return fs.readFileSync(path.join(JS_DIR, rel), 'utf8');
}

// The quoted first elements of each category list in a suite's source, e.g. `['optional chaining', /\?\./]`.
function categoryNames(source) {
  var out = [];
  var anchors = ['runtimeCeiling = [', 'repoStyle = [', 'const ceiling = ['];
  for (var a = 0; a < anchors.length; a += 1) {
    var from = source.indexOf(anchors[a]);
    while (from !== -1) {
      var end = source.indexOf('];', from);
      var body = source.slice(from, end === -1 ? source.length : end);
      var rows = body.match(/^\s*\['([^']+)'/gm);
      for (var r = 0; rows && r < rows.length; r += 1) {
        out.push(rows[r].trim().slice(2, -1));
      }
      from = source.indexOf(anchors[a], from + anchors[a].length);
    }
  }
  return out;
}

// The quoted entries of each host-API list in a suite's source. These lists hold only plain strings, so the
// first `]` after the anchor is the close of the array in both shapes the suites use — one line in
// `live_catalog_store.test.js:507`, several lines in `channel_identity.test.js:1626`.
function hostTokens(source) {
  var out = [];
  var anchors = ['forbidden of [', 'hostApis = ['];
  for (var a = 0; a < anchors.length; a += 1) {
    var from = source.indexOf(anchors[a]);
    while (from !== -1) {
      var start = from + anchors[a].length;
      var end = source.indexOf(']', start);
      var body = source.slice(start, end === -1 ? source.length : end);
      var quoted = body.match(/'([^']*)'/g);
      for (var q = 0; quoted && q < quoted.length; q += 1) {
        out.push(quoted[q].slice(1, -1));
      }
      from = source.indexOf(anchors[a], from + anchors[a].length);
    }
  }
  return out;
}

test('the walk covers exactly the modules of webos_app/app/js, and no module escapes it', function () {
  assert.ok(fs.existsSync(JS_DIR), 'the bundle directory is where this suite expects it');
  const walked = walk(JS_DIR, '');
  assert.equal(
    walked.length,
    EXPECTED_FILES.length,
    'a renamed, deleted or added module changes the set this ceiling guards; the next assertion names which'
  );
  assert.deepEqual(
    walked,
    EXPECTED_FILES.slice().sort(),
    'EXPECTED_FILES has to be updated to match the directory, because a file leaving the walk silently leaves the ceiling'
  );
});

test('the seven modules the per-suite ceilings guard are inside this walk too', function () {
  const walked = walk(JS_DIR, '');
  for (var i = 0; i < ALREADY_GATED.length; i += 1) {
    assert.ok(
      walked.indexOf(ALREADY_GATED[i]) !== -1,
      ALREADY_GATED[i] + ' is gated by its own suite, so it has to be in this walk as well'
    );
  }
  assert.ok(
    ALREADY_GATED.length < walked.length,
    'this suite exists for the modules the per-suite checks do not reach; a walk that covered only those seven would be the finding unfixed'
  );
});

test('every module is inside the ceiling union, or the construct it uses is named in the ledger', function () {
  const walked = walk(JS_DIR, '');
  const unexpected = [];
  for (var i = 0; i < walked.length; i += 1) {
    const rel = walked[i];
    const allowed = LEDGER[rel];
    const hits = violations(readBundle(rel));
    for (var h = 0; h < hits.length; h += 1) {
      if (!allowed || allowed[hits[h]] !== true) {
        unexpected.push(rel + ': ' + hits[h]);
      }
    }
  }
  const paste = unexpected.map(function (line) {
    const parts = line.split(': ');
    return "  '" + parts[0] + "': { '" + parts[1] + "': true },";
  });
  assert.deepEqual(
    unexpected,
    [],
    'new ceiling debt appeared. Fix the module, or — only for a construct that genuinely belongs there — add one ' +
      'entry per pair to LEDGER in this file and record the reason in the dated EXECUTION_LOG.md addendum:\n' +
      paste.join('\n')
  );
});

test('the ledger describes only debt the walk can still see, so it can only shrink', function () {
  const walked = walk(JS_DIR, '');
  const stale = [];
  for (const rel of Object.keys(LEDGER)) {
    assert.ok(walked.indexOf(rel) !== -1, 'LEDGER names ' + rel + ', which the walk no longer finds');
    const hits = violations(readBundle(rel));
    for (const name of Object.keys(LEDGER[rel])) {
      if (hits.indexOf(name) === -1) {
        stale.push(rel + ': ' + name);
      }
    }
  }
  assert.deepEqual(
    stale,
    [],
    'these LEDGER entries are no longer violated, so delete them — leaving them would forgive the construct ' +
      'again without anyone noticing: ' + stale.join(', ')
  );
});

test('each probe can actually fire, so a clean bundle is evidence and not a typo', function () {
  // A pattern that matches nothing reads as a passing ceiling. Every probe is therefore run against a snippet
  // that does contain the construct and must report it, and the private-field probe is additionally checked
  // against the two string forms the bundle uses, which is why it runs on `stringsBlanked`.
  const samples = {
    'optional chaining': 'var a = b?.c;',
    'nullish coalescing': 'var a = b ?? c;',
    'Array.prototype.flat': 'var a = b.flat();',
    'Array.prototype.flatMap': 'var a = b.flatMap(f);',
    'Array.prototype.includes': 'var a = b.includes(c);',
    'Object.fromEntries': 'var a = Object.fromEntries(b);',
    'Object.entries': 'var a = Object.entries(b);',
    'Object.assign': 'var a = Object.assign({}, b);',
    'globalThis': 'var a = globalThis.b;',
    'BigInt': 'var a = BigInt(1);',
    'logical assignment': 'a ||= b;',
    'Number.isInteger': 'var a = Number.isInteger(b);',
    'String.prototype.padStart': 'var a = b.padStart(2);',
    'String.prototype.trimStart': 'var a = b.trimStart();',
    'private class field': 'class A { #x = 1; }',
    'arrow function': 'var c = function (d) { return d; }; var e = (d) => d;',
    'template literal': 'var a = `b`;',
    'const declaration': 'const a = 1;',
    'let declaration': 'let a = 1;',
    'class declaration': 'class A {}',
    'async function': 'async function a() {}',
    'await expression': 'await a;',
    'spread or rest operator': 'var a = [...b];'
  };
  const lists = [RUNTIME_CEILING, REPO_STYLE];
  for (var l = 0; l < lists.length; l += 1) {
    for (var i = 0; i < lists[l].length; i += 1) {
      const name = lists[l][i][0];
      assert.ok(samples[name], 'no sample was written for ' + name);
      assert.equal(
        lists[l][i][1].test(codeOnly(samples[name])),
        true,
        name + ' cannot fire, so it proves nothing about the bundle'
      );
    }
  }
  assert.equal(
    PRIVATE_FIELD[1].test(stringsBlanked(codeOnly(samples['private class field']))),
    true,
    'the private-field probe must fire on a real class field even after strings are blanked'
  );
  assert.equal(
    PRIVATE_FIELD[1].test(
      stringsBlanked(codeOnly("var a = el.querySelector('#p-seek'); var t = '#EXTM3U';"))
    ),
    false,
    'and it must not fire on a CSS selector or an M3U tag, which is the reason it runs on blanked strings'
  );
  for (var h = 0; h < HOST_APIS.length; h += 1) {
    const token = HOST_APIS[h];
    assert.equal(
      codeOnly('var a = ' + token + ');').indexOf(token) !== -1,
      true,
      token + ' is in the host list but no bundle text could ever be found to contain it'
    );
  }
});

test('the union here is at least as strict as the five per-module ceiling suites', function () {
  // Reads each suite's own lists out of its source, so the "strictest union" claim is checked rather than
  // asserted: a probe added to one of the five without adding it here goes red, which is the direction a shared
  // ceiling has to fail in.
  const mine = {};
  for (var r = 0; r < RUNTIME_CEILING.length; r += 1) {
    mine[RUNTIME_CEILING[r][0]] = true;
  }
  for (var s = 0; s < REPO_STYLE.length; s += 1) {
    mine[REPO_STYLE[s][0]] = true;
  }
  mine[PRIVATE_FIELD[0]] = true;
  for (var h = 0; h < HOST_APIS.length; h += 1) {
    mine[HOST_APIS[h]] = true;
  }
  for (var c = 0; c < CEILING_SUITES.length; c += 1) {
    const suite = CEILING_SUITES[c];
    const source = fs.readFileSync(path.join(SUITE_DIR, suite), 'utf8');
    const named = categoryNames(source).concat(hostTokens(source));
    assert.ok(
      categoryNames(source).length > 0 && hostTokens(source).length > 0,
      suite + ' no longer has a ceiling list this suite can read, so the union claim was not checked'
    );
    const missing = named.filter(function (entry) {
      return !mine[entry];
    });
    assert.deepEqual(
      missing,
      [],
      suite + ' forbids entries this union does not carry, which would make the bundle-wide gate looser than a ' +
        'single module: ' + missing.join(', ')
    );
  }
});

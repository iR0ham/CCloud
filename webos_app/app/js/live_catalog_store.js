/* Live catalog persistence seam (webOS, task B4-2).
 *
 * `playlist_contracts.js` encodes and decodes a catalog document but deliberately touches no storage
 * (`playlist_contracts.js:21` records that split), and `channel_identity.js` seeds a logical-id map but
 * deliberately decides no load-time policy (`channel_identity.js:392`). This module is where those two
 * halves meet: it owns the storage key, turns text into a mergeable state, and refuses to destroy a
 * document it cannot read.
 *
 * Three rules carry the whole design, and each one exists because breaking it loses user data:
 *
 * 1. **A load never writes.** Reading is what the app does on every start, so if it also saved, a bug in
 *    seeding or a downgraded build would rewrite the user's document on launch. Seeding is applied to the
 *    returned state only; the stored text stays exactly as it was until a user action causes a save.
 * 2. **An unreadable document is reported, not cleared.** `decodeState` throws for malformed text, a wrong
 *    root type, or a `schemaVersion` this build does not understand (`playlist_contracts.js:600-624`).
 *    Returning an empty state in that case would look like "the user has no playlists", and the next save
 *    would persist that emptiness over the real catalog. So `load` answers `status: 'corrupt'` with
 *    `state: null`, and the caller keeps its existing list.
 * 3. **A save proves the write took.** `CC.store.set` swallows a `localStorage` failure, including quota
 *    (`util.js:50-52`), so a caller cannot tell success from a silently dropped write. This module reads the
 *    value back and reports what it saw, which is the only evidence available without a device.
 *
 * Plain ES2017 (`var`, function expressions, explicit index loops) because the runtime is webOS 4 /
 * Chromium 68, and `Tests/webos/live_catalog_store.test.js` enforces that ceiling by scanning this file's
 * text; `node --check` alone would accept newer syntax. This module also goes through `CC.store` rather than
 * touching `localStorage` itself, so the storage binding stays in one file that a suite can exercise with a
 * fake, exactly as the other four B3 modules keep host APIs out of the library layer.
 */
window.CC = window.CC || {};

(function () {
  var CC = window.CC;

  // The key within the app's own namespace: `CC.store` prefixes it with `ccloud.` (`util.js:41`), so the
  // document lands at `ccloud.liveCatalog`, beside `ccloud.settings`, `ccloud.favorites` and
  // `ccloud.history`. A new key rather than a reuse is what keeps a catalog document from ever being read as
  // a favorites list on a build that predates it.
  var KEY = 'liveCatalog';

  // Task B4-3 S3: the shared document ceiling, mirrored from `Tests/fixtures/live-composer/store_limits.json`
  // (`"liveCatalogMaxDocumentBytes": 524288`), the same number the Dart seam mirrors
  // (`flutter_app/lib/core/live_catalog_store.dart`, `liveCatalogMaxDocumentBytes`) and the Swift seam mirrors
  // (`Sources/Core/LiveCatalogStore.swift`, `liveCatalogMaxDocumentBytes`). The unit is UTF-8 **bytes of the
  // encoded document**, never characters: the storage layers behind this seam (webOS `localStorage`, Android
  // `SharedPreferences`, a file on the other ports) all budget bytes, and a ceiling defined in characters
  // would admit documents three to four times the byte budget on Persian-heavy catalogs. 512 KiB is roughly
  // ten times the real 62-channel Iran catalogue, so the gate is a corruption guard, not a feature limit.
  // Each suite asserts its port's constant against the fixture file, so a divergence turns hosted CI red on
  // that port instead of silently letting one build write documents the other two cannot read. The ceiling is
  // one shared number for both directions: read gate == write gate, so nothing this build writes can be a
  // document this build refuses to read, and a document refused by the write gate never lands to be read.
  var MAX_DOCUMENT_BYTES = 512 * 1024;

  // The fixed diagnostic both gates emit, byte-identical to the Dart and Swift constants. It carries no
  // number, no key and no document text: a catalog holds the user's playlist addresses, and a diagnostic
  // that echoed a fragment would put them in a support log. Callers that owe the user a sentence substitute
  // this value's *meaning* into their own fixed string — they never forward a codec message verbatim.
  var MESSAGE_OVERSIZE = 'live catalog document exceeds the storage size limit';

  // UTF-8 byte length of a JS string, in plain ES2017 and without any host API. `TextEncoder` would be the
  // obvious tool but is sealed to `undefined` inside these modules by the test harness (`SEALED_GLOBALS` in
  // `Tests/webos/live_catalog_store.test.js`) and does not exist on the webOS 4 / Chromium 68 runtime either,
  // so the counter is arithmetic over `charCodeAt`. Well-formed input (what `encodeState` and a real
  // `localStorage` read-back produce) is exact: U+0000-U+007F cost 1 byte, U+0080-U+07FF cost 2, U+0800-U+FFFF
  // cost 3, and an astral character travels as a surrogate pair costing 4. A lone surrogate has no UTF-8
  // representation at all; it is counted as 3 bytes (what a U+FFFD replacement costs, and what `TextEncoder`
  // would emit) so the gate still answers a number instead of trusting such a string past it. No fixture or
  // real document contains one; the branch exists so the counter is total, not so it is exercised.
  function utf8ByteLength(text) {
    var total = 0;
    for (var i = 0; i < text.length; i += 1) {
      var code = text.charCodeAt(i);
      if (code >= 0xd800 && code <= 0xdbff && i + 1 < text.length) {
        var next = text.charCodeAt(i + 1);
        if (next >= 0xdc00 && next <= 0xdfff) {
          total += 4;
          i += 1;
          continue;
        }
      }
      if (code >= 0xd800 && code <= 0xdfff) {
        total += 3;
        continue;
      }
      if (code <= 0x7f) {
        total += 1;
      } else if (code <= 0x7ff) {
        total += 2;
      } else {
        total += 3;
      }
    }
    return total;
  }

  // Raw existence, asked of `CC.store` rather than of `localStorage`: the prefix and the storage handle belong
  // to `util.js`, and a second binding here would put the `ccloud.` convention in two files that can drift. The
  // question still has to be asked, because `CC.store.get` turns a JSON parse failure into its fallback
  // (`util.js:43-49`), so on its own it cannot tell "nothing is stored" apart from "storage holds text this
  // build cannot read" — and answering the second case with `absent` is exactly how a catalog would be silently
  // replaced by the next save. `Tests/webos/live_catalog_store.test.js` pins that the two views agree by
  // writing through `CC.store.set` and reading the raw slot behind it.
  function storageHoldsText() {
    return CC.store.has(KEY);
  }

  // The five verdicts a caller branches on: `absent` and `ok` are the load verdicts that hand back a state,
  // `saved` hands back the state it wrote, and `corrupt` and `refused` deliberately hand back none. They are
  // strings rather than an enum because a screen renders
  // text from them and the suite compares them literally on all three ports.
  var STATUS_OK = 'ok';
  var STATUS_ABSENT = 'absent';
  var STATUS_CORRUPT = 'corrupt';
  var STATUS_SAVED = 'saved';
  var STATUS_REFUSED = 'refused';

  function verdict(status, state, message) {
    return { status: status, state: state, message: message === undefined ? null : message };
  }

  // Sibling modules are read at call time, not captured at load time: `index.html` decides the real load
  // order on a TV, and a stale local binding here would make that order a second thing to get right.
  function contracts() {
    return CC.playlistContracts;
  }

  function identity() {
    return CC.channelIdentity;
  }

  // Seeding turns a freshly registered catalog into a mergeable one, because `associate` names a preferred
  // channel by a key of `logicalIdByMemberId` and registration does not populate that map. A state that
  // already carries a mapping is returned untouched by the same call, so this is safe on every load.
  function seedMergeable(state) {
    return identity().seedSingletonChannels(state);
  }

  // The error text is what a diagnostic log needs; `decodeState` throws `Error('...')` with the message the
  // Dart and Swift codecs use, so the string is compared rather than the object type.
  function messageOf(error) {
    return error && error.message ? String(error.message) : 'unreadable live catalog document';
  }

  /**
   * Reads the persisted catalog without writing anything.
   *
   * `absent` and `ok` both return a state a screen may use; only `corrupt` returns `state: null`, and the
   * stored bytes are left in place in that case so a later build that understands the document can still
   * recover the user's playlists and associations.
   */
  function load() {
    var raw = CC.store.get(KEY, null);
    if (raw === null || raw === undefined) {
      // `CC.store.get` answers `null` for two different worlds, so the seam asks storage which one it is
      // before it is allowed to say the device is empty.
      if (!storageHoldsText()) {
        return verdict(STATUS_ABSENT, seedMergeable(contracts().emptyState()), null);
      }
      return verdict(STATUS_CORRUPT, null, 'live catalog document is not readable as text');
    }
    // A JSON object stored under this key is a different shape than the codec contract, and decoding it
    // would either throw or invent data; reporting it is the honest answer.
    if (typeof raw !== 'string') {
      return verdict(STATUS_CORRUPT, null, 'live catalog document is not JSON text');
    }
    // S3 read gate, before decode: a document over the shared ceiling is reported, never decoded and never
    // cleared. `corrupt` is the verdict that already means "storage holds bytes this build will not read"
    // (rule 2), so no sixth state is added, and the bytes stay for the build that can read them. The gate
    // sits before `migrate` because decoding an oversized document spends exactly the effort the ceiling
    // exists to avoid, and the ceiling is the same number the write gate answers to (see MAX_DOCUMENT_BYTES).
    if (utf8ByteLength(raw) > MAX_DOCUMENT_BYTES) {
      return verdict(STATUS_CORRUPT, null, MESSAGE_OVERSIZE);
    }
    var state;
    try {
      // `migrate` rather than `decodeState` because it is the port's own stored-document entry point: it
      // maps an empty string to the canonical v1 state and forwards everything else to the decoder, so a
      // build that later learns a v1-to-v2 upgrade changes one function instead of every caller.
      state = contracts().migrate(raw);
    } catch (error) {
      return verdict(STATUS_CORRUPT, null, messageOf(error));
    }
    return verdict(STATUS_OK, seedMergeable(state), null);
  }

  /**
   * Persists one catalog state and reports whether the document in storage is now exactly that state.
   *
   * Encoding is validated before the write, so a state this build cannot describe never replaces a readable
   * document. A write that `localStorage` refused (quota, private mode) is detected by the read-back and
   * reported as `refused`, which is the caller's signal to keep the previous in-memory state rather than
   * assume the user's decision was recorded.
   */
  function save(state) {
    var text;
    try {
      text = contracts().encodeState(state);
    } catch (error) {
      return verdict(STATUS_REFUSED, null, messageOf(error));
    }
    // S3 write gate, before any write: a document over the shared ceiling is refused, and refusing here is
    // non-destructive by construction — this return happens before `CC.store.set`, so a previously stored
    // document is exactly where it was. The ceiling is the same number the read gate answers to, so nothing
    // this build writes can be unreadable to it.
    if (utf8ByteLength(text) > MAX_DOCUMENT_BYTES) {
      return verdict(STATUS_REFUSED, null, MESSAGE_OVERSIZE);
    }
    CC.store.set(KEY, text);
    // The read-back is the proof, and it is repeated here rather than trusted from `CC.store.set`'s return
    // value because this seam has to name the failure in its own vocabulary (`refused` plus the catalog
    // message) and that message belongs to this file. The two checks agree by construction: `set` reports the
    // same comparison over the same prefixed key.
    //
    // What that costs, and what task #57 owes (finding F-3): calling `set` directly also skips `CC.writes`,
    // which `store.js`'s `persist` is the only writer of. So a catalog refusal lands in this verdict and
    // nowhere else — `CC.ui.toastWriteFault()` (`ui.js:103-107`) can never describe it, because from the
    // recorder's point of view nothing was attempted. Harmless while this seam has no toast of its own; the
    // moment #57 puts a save action on a screen, that action must either go through `persist`/record into
    // `CC.writes` or branch explicitly on `status === 'refused'`, otherwise it will report success on a write
    // this file just proved did not reach storage.
    if (CC.store.get(KEY, null) !== text) {
      return verdict(STATUS_REFUSED, null, 'live catalog write did not reach storage');
    }
    return verdict(STATUS_SAVED, state, null);
  }

  /**
   * Removes the persisted document, which is what an explicit "forget this catalog" action means.
   *
   * Unlike an implicit clear-on-read-corruption, this is a user decision: it returns whether storage now
   * really holds nothing under the key, so a caller cannot report success on a TV that rejected the write.
   */
  function clear() {
    CC.store.remove(KEY);
    return !storageHoldsText();
  }

  /** True when a document exists, without decoding it. Lets a screen distinguish "empty" from "unreadable". */
  function hasStored() {
    return storageHoldsText();
  }

  CC.liveCatalogStore = {
    key: KEY,
    statusOk: STATUS_OK,
    statusAbsent: STATUS_ABSENT,
    statusCorrupt: STATUS_CORRUPT,
    statusSaved: STATUS_SAVED,
    statusRefused: STATUS_REFUSED,
    maxDocumentBytes: MAX_DOCUMENT_BYTES,
    load: load,
    save: save,
    clear: clear,
    hasStored: hasStored
  };
})();

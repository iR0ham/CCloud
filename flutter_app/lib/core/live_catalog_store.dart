import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'channel_identity.dart';
import 'live_contracts.dart';

/// What one [LiveCatalogStore] call concluded.
///
/// The five verdicts are the same five words the webOS seam exports
/// (`webos_app/app/js/live_catalog_store.js`) and the Swift mirror declares
/// (`Sources/Core/LiveCatalogStore.swift`), because a support log or a translation should not have to learn
/// three vocabularies for one behaviour. `absent` and `ok` are the load verdicts that hand back a state, `saved`
/// hands back the state it wrote, and `corrupt` and `refused` deliberately hand back none, so a screen cannot
/// render a cleared catalog by forgetting to check.
enum LiveCatalogStoreStatus { ok, absent, corrupt, saved, refused }

/// Outcome of a single read or write: a status, the state when there is a trustworthy one, and a message that
/// is safe to show or log. The message never embeds stored document content, because a catalog holds the
/// user's playlist URLs and a diagnostic that echoed a fragment would put those into logs and artefacts.
class LiveCatalogStoreOutcome {
  const LiveCatalogStoreOutcome(this.status, {this.state, this.message});

  final LiveCatalogStoreStatus status;
  final LiveCatalogState? state;
  final String? message;

  bool get isUsable => state != null;
}

/// `SharedPreferences`-backed persistence for the schema-v1 live catalog on this port's real targets —
/// Android (phone, tablet and TV) and Windows, the two platforms the Flutter app ships to — the Dart half of
/// task B4-2. iOS and Linux are not product targets and were never claimed truthfully here; macOS stays on
/// the Swift seam (`Sources/Core/LiveCatalogStore.swift`).
///
/// `LiveCatalogMigration` (`live_contracts.dart:412`) has owned the document rules since task B1-D with no
/// production caller and no storage key, so nothing on this port could persist a catalog. This class is that
/// key and those three rules, mirrored from `webos_app/app/js/live_catalog_store.js` and
/// `Sources/Core/LiveCatalogStore.swift`:
///
///  1. **A load never writes.** Reading happens on every start, so a read that also saved would let a seeding
///     bug or a downgraded build rewrite the user's document. The logical-id seed is applied in memory only.
///  2. **An unreadable document is reported, never cleared.** A corrupt or future-version document yields
///     `corrupt` with the stored text left exactly where it is. The tempting shortcut — decode failures return
///     an empty state — is what `LinkHealthStore._load` does at `link_health.dart:105` for a cache it can
///     afford to lose; a live catalog is not that, because an empty state followed by the next save destroys
///     playlists, associations and preferences that were fine all along.
///  3. **A write is proven, not assumed.** `SharedPreferences.setString` resolves to a bool and can throw on a
///     platform whose storage is full or blocked, and a caller that ignores that shows the user a catalog that
///     vanishes on relaunch. So the value is re-read and compared, and a mismatch is `refused`.
///
/// Each port uses the most honest primitive its storage layer offers for rule 2: Swift asks the filesystem
/// whether a file exists, webOS asks `CC.store` whether the raw prefixed slot is occupied (`util.js:56-62`),
/// and Dart asks `containsKey` — because `getString` would *throw* rather than answer `null` for a key holding
/// an int (`shared_preferences_legacy.dart:127` casts with `as String?`), so presence and type have to be two
/// separate questions here.
///
/// Reads are synchronous and writes are not, which is a platform fact rather than a style choice:
/// `SharedPreferences.getInstance()` is awaited once at startup (`startup_bootstrap.dart:42`), after which
/// reads are in-memory, while every mutation goes back through the plugin. This class holds no mutable state,
/// so it needs no lock, and it decides no policy about *when* to read or write — that is task B4-3's caller.
class LiveCatalogStore {
  LiveCatalogStore(this._prefs);

  /// The document slot, named the way every other persisted value on this port is named
  /// (`ccloud.linkHealth` at `link_health.dart:59`, `ccloud.recentSearchQueries` at `recent_searches.dart:5`).
  /// The plugin adds its own `flutter.` namespace in front of it, so this literal is the app-visible key and
  /// matches the webOS seam's suffix exactly.
  static const String storageKey = 'ccloud.liveCatalog';

  /// The extra note a `saved` verdict carries when the write boolean was the only evidence available, because
  /// the storage round trip that would have confirmed the write failed. Dart-only: the webOS seam
  /// (`webos_app/app/js/live_catalog_store.js:139`) and the Swift mirror
  /// (`Sources/Core/LiveCatalogStore.swift:126`) read back from real storage synchronously and so have no
  /// unverified path to name. The status stays `saved`, so no caller branches differently and the five verdicts
  /// are untouched; only the message gains the truth a support log needs.
  static const String unverifiedSaveMessage = 'live catalog saved without a storage read-back';

  /// The extra note a `clear` verdict carries when the platform accepted the removal but the round trip that
  /// would have confirmed it failed. Dart-only for the same reason as [unverifiedSaveMessage]: the webOS seam
  /// asks `CC.store.has` (`webos_app/app/js/live_catalog_store.js:48`, reached from `clear()` at `:152`) and Swift asks the filesystem
  /// (`Sources/Core/LiveCatalogStore.swift:146-153`), and both answers are storage rather than a cache this
  /// process emptied, so neither port has an unverified path to name. The status stays `absent`, which is what
  /// keeps the five verdicts and every caller's branching untouched; only the message records that the proof is
  /// missing, so a support log can tell "wiped" apart from "wiped as far as this platform would say".
  static const String unverifiedClearMessage = 'live catalog cleared without a storage read-back';

  /// The one ceiling the persisted document has, on this port and every other one: **UTF-8 bytes of the
  /// encoded document**, never characters — `text.length` counts UTF-16 code units and Persian text costs
  /// about 1.5 bytes per character, so a character-based gate would admit documents up to 50% over the
  /// stated limit. The value is a data-policy choice bounded by measurement (`Tests/fixtures/live-composer/
  /// store_limits.json` is the single source of truth; the mirrored literals follow the
  /// `playlist_parser.dart:32-36` convention), roughly ten times the real 62-channel Iran catalogue
  /// (~54 KiB). Read and write ceilings are this one constant on purpose: a read ceiling below the write
  /// ceiling would let this build write a document it can never read again, which is the data loss this
  /// seam exists to prevent. Raising it later is the fixture value plus these three literals, in one commit.
  static const int liveCatalogMaxDocumentBytes = 512 * 1024;

  /// The fixed diagnostic both size gates emit. It carries no number, no key and no document text, because
  /// a catalog holds the user's playlist addresses and the [LiveCatalogStoreOutcome.message] contract above
  /// keeps them out of logs and artefacts. The Flutter view maps this constant — by constant comparison,
  /// never by parsing — to a fixed Persian sentence at the read that surfaced it, the same
  /// constant-substitution pattern the pane's other disclosures follow.
  static const String oversizedDocumentMessage = 'live catalog document exceeds the storage size limit';

  final SharedPreferences _prefs;

  /// True when *something* is stored under the key, without decoding it. Lets a screen tell "this device has
  /// no catalog" apart from "this device has a catalog this build cannot read", which is the distinction
  /// rule 2 exists to preserve.
  bool get hasStoredDocument => _prefs.containsKey(storageKey);

  /// Reads and migrates the stored document, then seeds the logical-id map so the result is mergeable.
  /// Never writes, never removes, and never returns a cleared state for a document it could not read.
  LiveCatalogStoreOutcome load() {
    if (!hasStoredDocument) {
      return LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.absent,
        state: _seeded(const LiveCatalogState()),
      );
    }
    // `get` returns whatever type is cached and never casts, which is what makes the next question answerable:
    // a bool, an int or a list under this key is a different shape than the codec contract. Decoding it would
    // either throw or invent data, and ignoring it silently would be rule 2 failing quietly.
    final Object? raw = _prefs.get(storageKey);
    if (raw is! String) {
      return const LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.corrupt,
        message: 'live catalog document is not JSON text',
      );
    }
    // S3 read gate, before decode: a document over the shared ceiling is reported, never decoded and never
    // cleared. `corrupt` is the verdict that already means "storage holds bytes this build will not read",
    // so no sixth state is added, and rule 2 does the rest — the bytes stay for the build that can read them.
    // The gate sits before `migrate` because decoding an oversized document spends exactly the effort the
    // ceiling exists to avoid.
    if (utf8.encode(raw).length > liveCatalogMaxDocumentBytes) {
      return LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.corrupt,
        message: oversizedDocumentMessage,
      );
    }
    try {
      return LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.ok,
        state: _seeded(LiveCatalogMigration.migrate(raw)),
      );
    } on FormatException catch (error) {
      // The codec's own refusal, which carries the shared `Unsupported live catalog schema` text for a
      // version this build does not know and a precise reason for malformed fields.
      return LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.corrupt,
        message: error.message,
      );
    } catch (_) {
      return const LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.corrupt,
        message: 'live catalog document could not be decoded',
      );
    }
  }

  /// Encodes, writes, then asks storage what it holds now. Returns `refused` — with no state handed back, so a
  /// caller cannot assume its decision was recorded — if the codec refuses the state or the document does not
  /// land.
  ///
  /// The re-read goes through `reload()` rather than `get()`, because the plugin updates its in-memory cache
  /// *before* the platform answers (`shared_preferences_legacy.dart:202-210`): a write the storage layer
  /// rejected would still read back perfectly from the cache, and rule 3 would be testing the wrong thing. The
  /// boolean the plugin returns is the other half of the evidence, and the cache is re-synced before answering
  /// either way so a caller that inspects `load()` after a refusal learns what storage really holds.
  ///
  /// When that round trip is the part that fails, verification is impossible rather than merely negative, so the
  /// verdict degrades to the plugin boolean and says so through [unverifiedSaveMessage]. Reporting `refused`
  /// instead would lose the user's action on a storage layer that can be read but not listed, and reporting a
  /// bare `saved` would claim evidence this call does not have.
  Future<LiveCatalogStoreOutcome> save(LiveCatalogState state) async {
    final String text;
    try {
      text = LiveCatalogMigration.encode(state);
    } on FormatException catch (error) {
      return LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.refused,
        message: error.message,
      );
    }
    // S3 write gate, before any write: a document over the shared ceiling is refused, and refusing here is
    // non-destructive by construction — this return happens before `setString`, so a previously stored
    // document is exactly where it was and the caller keeps its own state. The unit is UTF-8 bytes, never
    // characters (see [liveCatalogMaxDocumentBytes]), and the ceiling is the same number the read gate
    // answers to, so nothing this build writes can be unreadable to it.
    if (utf8.encode(text).length > liveCatalogMaxDocumentBytes) {
      return LiveCatalogStoreOutcome(
        LiveCatalogStoreStatus.refused,
        message: oversizedDocumentMessage,
      );
    }
    bool wrote = false;
    try {
      wrote = await _prefs.setString(storageKey, text);
    } catch (_) {
      wrote = false;
    }
    final bool resynced = await _resync();
    // D1, decided 2026-11-29 (rationale in the decision record): when the listing itself fails, the plugin
    // boolean is the only evidence this call has, so the honest verdict is `saved` carrying
    // [unverifiedSaveMessage] — the pair "written, unverified" plus a visible disclosure. Reporting
    // `refused` here would be an equally false claim, because Android documents `commit()` returning
    // `false` after a write that landed, so nothing true distinguishes the two; and the old spelling of
    // this branch, `landed = resynced ? … : true`, asserted a comparison that never ran. Spelling the
    // unverified path out is the same behavior with the pretend-proof removed.
    if (!resynced) {
      return wrote
          ? LiveCatalogStoreOutcome(
            LiveCatalogStoreStatus.saved,
            state: state,
            message: unverifiedSaveMessage,
          )
          : _writeRefused();
    }
    final bool landed = _prefs.get(storageKey) == text;
    if (!wrote || !landed) {
      return _writeRefused();
    }
    return LiveCatalogStoreOutcome(
      LiveCatalogStoreStatus.saved,
      state: state,
    );
  }

  /// Removes the document, which is what an explicit "forget this catalog" action means. Returns what storage
  /// can be shown to hold, so a caller cannot report a wipe the platform refused. An already-absent document
  /// counts as success, because the caller's goal holds either way.
  ///
  /// The verdict is an outcome rather than a boolean because the two ways this call can fail to prove anything
  /// are not the same failure. `remove` reports a boolean *and* empties the cache before the platform answers
  /// (`shared_preferences_legacy.dart:196-200`), so `hasStoredDocument` afterwards is only evidence about real
  /// storage when the re-sync below succeeded: on a platform that answers the removal and refuses the listing, a
  /// bare `true` would claim a proof this call does not have. That case is reported as `absent` carrying
  /// [unverifiedClearMessage] — the same degradation `save()` makes, for the same reason — while a document the
  /// re-sync can still see is `refused` with no state, exactly as a refused write is.
  ///
  /// Nothing here may consult the cache first. `containsKey` only knows what *this* instance was handed at
  /// `getInstance()`, so a document another process wrote, or one the platform restored, would answer "nothing
  /// to remove" and report success while leaving the bytes in storage — a wipe that silently does nothing. Swift
  /// asks the filesystem (`LiveCatalogStore.swift:81`) and webOS asks `CC.store.has` (`live_catalog_store.js:48`),
  /// both of which are storage, so the removal attempt is unconditional here and storage decides the result. The
  /// "already absent is success" rule survives because no supported platform reports a missing key as a failed
  /// removal — per the pinned plugin sources, not a device run: `SharedPreferencesAndroid.remove` forwards
  /// `edit().remove(key).commit()`, which answers whether the write landed; foundation's `remove` is a void
  /// pigeon call; and the Linux and Windows stores return the result of rewriting their JSON file. The existing
  /// `clearing a device that never stored anything is success` test is what pins that here.
  Future<LiveCatalogStoreOutcome> clear() async {
    bool removed = false;
    try {
      removed = await _prefs.remove(storageKey);
    } catch (_) {
      removed = false;
    }
    final bool resynced = await _resync();
    if (!removed) return _clearRefused();
    if (resynced) {
      // Storage was re-read, so its answer is the verdict: still present means the platform lied about the
      // removal, and the user's decision did not land.
      if (hasStoredDocument) return _clearRefused();
      return const LiveCatalogStoreOutcome(LiveCatalogStoreStatus.absent);
    }
    // The listing is the part that failed. Reporting `refused` here would tell the user their catalog survived a
    // wipe the platform accepted, and reporting a bare `absent` would claim evidence this call does not have, so
    // the verdict is the plugin's answer with the missing proof stated in the message.
    return const LiveCatalogStoreOutcome(
      LiveCatalogStoreStatus.absent,
      message: unverifiedClearMessage,
    );
  }

  static LiveCatalogStoreOutcome _writeRefused() => const LiveCatalogStoreOutcome(
    LiveCatalogStoreStatus.refused,
    message: 'live catalog write did not reach storage',
  );

  static LiveCatalogStoreOutcome _clearRefused() => const LiveCatalogStoreOutcome(
    LiveCatalogStoreStatus.refused,
    message: 'live catalog clear did not reach storage',
  );

  /// Asks the platform for the current contents so the in-memory cache reflects storage. Returns whether that
  /// round trip worked; a false answer means this build could not verify, and the callers above degrade to the
  /// plugin's own boolean instead of inventing evidence.
  Future<bool> _resync() async {
    try {
      await _prefs.reload();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Seeding happens on read rather than on registration, so every existing document — including one written
  /// by a build that predates task B4-1 — becomes mergeable without a migration step or a write. It is the
  /// library's own rule (`seedSingletonChannels`, `channel_identity.dart:311`), not a copy made here.
  static LiveCatalogState _seeded(LiveCatalogState state) => seedSingletonChannels(state);
}

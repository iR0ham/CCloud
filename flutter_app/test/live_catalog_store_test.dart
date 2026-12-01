import 'dart:convert';
import 'dart:io';

import 'package:ccloud/core/channel_identity.dart';
import 'package:ccloud/core/live_catalog.dart' show liveNameKey;
import 'package:ccloud/core/live_catalog_store.dart';
import 'package:ccloud/core/live_contracts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

// Task B4-2D: the Dart half of the live catalog persistence seam.
//
// `test/live_contracts_test.dart` proves the codec reads and writes a document, and
// `test/channel_identity_test.dart` proves `seedSingletonChannels` makes a catalog mergeable. Neither proves
// the two can be joined without losing user data, which is what `LiveCatalogStore` exists for. The
// expectations below are therefore about the boundaries a device hits and a library test cannot see: an empty
// preferences store, a value that is not text at all, truncated JSON, a document from a newer build, and a
// storage layer that refuses a write or a removal.
//
// Three rules carry the suite, because breaking any of them loses a user's playlists:
//
//  * a load never writes (reading happens on every start, so a read that persisted would rewrite the document
//    before the user does anything);
//  * an unreadable document is reported and left exactly where it is (`LinkHealthStore` may reset its cache at
//    `link_health.dart:105`, a catalog may not);
//  * a write is proven by asking storage afterwards, so `refused` means the caller keeps its own state instead
//    of showing a catalog that vanishes on relaunch.
//
// These are the same three rules `Tests/webos/live_catalog_store.test.js` and the Swift block in
// `Tests/live-foundation/main.swift` pin, with the same five status words and the same write-refusal sentence
// (`live catalog write did not reach storage`, which `Sources/Core/LiveCatalogStore.swift:126` and
// `webos_app/app/js/live_catalog_store.js:139` also emit), so one bug report describes any platform. The
// clear-side text and the two `without a storage read-back` disclosures are Dart-only: both other ports ask
// storage synchronously (`live_catalog_store.js:150-153`, `LiveCatalogStore.swift:146-153`) and so always have an
// answer to report, whereas this port's listing is a round trip that can itself fail. Verdicts are checked
// against the *real* codec and identity functions
// rather than a stub — a seam that agreed with a fake codec would prove nothing about the schema preflight it
// is supposed to inherit.
//
// Two Dart-specific facts shape the tests and are worth stating, because they are the reason this port cannot
// copy the webOS or Swift test bodies verbatim. `SharedPreferences` caches in memory and updates that cache
// *before* the platform answers, so a refused write still looks present locally; the seam therefore re-syncs
// through `reload()`, and the `_RefusingStore` below is what makes that rule observable. And `getString` casts
// (`shared_preferences_legacy.dart:127`), so a key holding an int throws rather than returning null; the seam
// asks `containsKey` and then the untyped `get`, and the non-string test pins that combination.
//
// Everything here runs in the Dart VM against an in-memory storage implementation. No Android emulator, iOS
// simulator or Windows host is involved, so the suite cannot show that a real device's storage survives an app
// update, a full data partition, or process death; that stays unverified and is recorded as such in
// `EXECUTION_LOG.md`.
final DateTime _at = DateTime.utc(2026, 11, 25, 12, 0, 0);

PlaylistRecord _playlist(String id, {PlaylistSourceType sourceType = PlaylistSourceType.remoteUrl}) =>
    PlaylistRecord(
      playlistId: id,
      name: id,
      sourceType: sourceType,
      locationRef: 'https://cdn.example/$id.m3u',
      enabled: true,
      createdAt: _at,
    );

ChannelMember _member({
  required String memberId,
  required String name,
  String playlistId = 'playlist:a',
  String providerId = '',
  String? country,
}) => ChannelMember(
  memberId: memberId,
  playlistId: playlistId,
  providerNamespace: 'famelack',
  providerChannelId: providerId,
  displayName: name,
  normalizedName: liveNameKey(name),
  ordinal: 0,
  countryCode: country,
);

ChannelSourceRecord _source({
  required String sourceId,
  required String memberId,
  String playlistId = 'playlist:a',
  int priority = 0,
}) => ChannelSourceRecord(
  sourceId: sourceId,
  channelId: memberId,
  memberId: memberId,
  playlistId: playlistId,
  providerNamespace: 'famelack',
  label: priority == 0 ? 'منبع اصلی' : 'منبع $priority',
  protocolHint: 'hls',
  origin: SourceOrigin.playlist,
  priority: priority,
  enabled: true,
  health: SourceHealth.unverified,
  streamUrl: 'https://cdn.example/$sourceId.m3u8',
);

/// A registered-looking catalog: rows and sources, and no logical ids at all, which is exactly what
/// `registerParsedPlaylist` produces and what makes the load-time seed observable.
LiveCatalogState _catalog() => LiveCatalogState(
  playlists: [_playlist('playlist:a'), _playlist('playlist:b')],
  members: [
    _member(memberId: 'member:c1', name: 'IRIB 1', providerId: 'IRIB1', country: 'IR'),
    _member(memberId: 'member:c2', name: 'پرس تی‌وی', playlistId: 'playlist:b', providerId: 'PressTV', country: 'IR'),
    _member(memberId: 'member:c3', name: 'Press TV', playlistId: 'playlist:b', providerId: 'PressTV2', country: 'IR'),
  ],
  sources: [
    _source(sourceId: 'source:c1', memberId: 'member:c1'),
    _source(sourceId: 'source:c2', memberId: 'member:c2', playlistId: 'playlist:b'),
    _source(sourceId: 'source:c3', memberId: 'member:c3', playlistId: 'playlist:b', priority: 1),
  ],
);

/// A one-member catalog whose encoded document is exactly [target] UTF-8 bytes long, built by padding the
/// member's display name with ASCII filler. The encoded length is asserted here, before any caller saves or
/// reads the result, so the boundary tests sit on the exact byte rather than an approximation. Two details
/// make the arithmetic exact on the first iteration: the filler is ASCII, so it costs one byte per character
/// with no JSON escaping and no multi-byte encoding, and it goes in `displayName` only — `normalizedName`
/// keeps the base name's fold, because a fold of the padded name would put every filler character into the
/// document a second time and double the cost.
LiveCatalogState _catalogPaddedTo(int target) {
  final LiveCatalogState base = LiveCatalogState(
    playlists: <PlaylistRecord>[_playlist('playlist:a')],
    members: <ChannelMember>[_member(memberId: 'member:ceiling', name: 'IRIB 1', country: 'IR')],
  );
  final int deficit = target - utf8.encode(LiveCatalogMigration.encode(base)).length;
  expect(deficit, greaterThanOrEqualTo(0), reason: 'the base document must fit under the requested target');
  final LiveCatalogState padded = LiveCatalogState(
    playlists: base.playlists,
    members: <ChannelMember>[
      ChannelMember(
        memberId: 'member:ceiling',
        playlistId: 'playlist:a',
        providerNamespace: 'famelack',
        providerChannelId: '',
        displayName: 'IRIB 1${'a' * deficit}',
        normalizedName: liveNameKey('IRIB 1'),
        ordinal: 0,
        countryCode: 'IR',
      ),
    ],
  );
  final String text = LiveCatalogMigration.encode(padded);
  expect(
    utf8.encode(text).length,
    target,
    reason: 'the padded document is exactly the requested size, or the boundary being tested is not the boundary',
  );
  return padded;
}

Matcher _identityError(String code) => isA<ArgumentError>().having(
  (ArgumentError error) => error.message,
  'message',
  'ChannelIdentityError.$code',
);

/// A storage implementation that answers every mutation with failure while still reporting its own contents.
///
/// The plugin's built-in `InMemorySharedPreferencesStore` always succeeds, so without this the two branches the
/// seam exists for — a write the platform refused and a removal it refused — could not be exercised at all on
/// this port, while webOS (`refuseWrites`) and Swift (a planted blocker file) do exercise them. `extends` rather
/// than `implements`, as the platform interface requires, so the un-overridden members keep their defaults.
class _RefusingStore extends SharedPreferencesStorePlatform {
  _RefusingStore(Map<String, Object> appKeyed)
    : stored = <String, Object>{
        for (final MapEntry<String, Object> entry in appKeyed.entries) _pluginPrefix + entry.key: entry.value,
      };

  /// The namespace `SharedPreferences` adds in front of every key, so this fake hands the plugin the same
  /// shape a real platform does and `getAll` results strip cleanly.
  static const String _pluginPrefix = 'flutter.';

  /// Keys as the platform holds them, that is with the plugin's own namespace included.
  final Map<String, Object> stored;

  int writeAttempts = 0;
  int removalAttempts = 0;

  /// Whether storage still holds `value` under an app-visible key.
  bool holds(String appKey, Object value) => stored[_pluginPrefix + appKey] == value;

  /// Whether the app-visible key is still present at all.
  bool holdsKey(String appKey) => stored.containsKey(_pluginPrefix + appKey);

  @override
  Future<Map<String, Object>> getAll() async => Map<String, Object>.from(stored);

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    writeAttempts += 1;
    return false;
  }

  @override
  Future<bool> remove(String key) async {
    removalAttempts += 1;
    return false;
  }

  @override
  Future<bool> clear() async => false;
}

/// A storage double that answers every call *optimistically* while its backing map does whatever the flags say.
///
/// The plugin's own in-memory double always succeeds and always agrees with itself, so the four shapes this
/// seam has to survive cannot be produced with it: a write that is accepted and then dropped, a removal that is
/// accepted and then discarded, a listing that throws so the read-back cannot run at all, and a document that
/// exists in storage but not in the cache this instance was built with. `_RefusingStore` above covers the blunt
/// case (every mutation says no); this covers the ones where a mutation *says yes*, which is where a seam that
/// trusts the boolean would go wrong.
///
/// Each test below sets exactly one flag and asserts the counters, so a verdict can only come from the shape
/// that test claims to exercise.
class _OptimisticStore extends SharedPreferencesStorePlatform {
  _OptimisticStore(Map<String, Object> appKeyed)
    : stored = <String, Object>{
        for (final MapEntry<String, Object> entry in appKeyed.entries) _pluginPrefix + entry.key: entry.value,
      };

  static const String _pluginPrefix = 'flutter.';

  /// Keys as the platform holds them, that is with the plugin's own namespace included.
  final Map<String, Object> stored;

  /// Report a successful write while keeping nothing, which is what a quota-limited or private-mode layer does
  /// when it accepts the call and discards the bytes.
  bool dropsWrittenValues = false;

  /// Fail every listing, so `reload()` cannot reach storage and the read-back is impossible rather than merely
  /// negative. Set this *after* `getInstance()`, because the first listing is what builds the instance.
  bool refusesToList = false;

  /// Report an empty world on the listing `getInstance()` makes, then answer truthfully. That is the shape a
  /// document has when another process wrote it after this instance cached its keys.
  bool hidesFirstListing = false;

  /// Answer a removal with success while leaving the bytes in place. That is the shape a storage layer has when
  /// it accepts the call and discards it, which is the case `clear` must not turn into a reported wipe — and,
  /// combined with [refusesToList], the only way to reach a verdict this seam cannot prove.
  bool keepsBytesOnRemove = false;

  int writeAttempts = 0;
  int removalAttempts = 0;
  int listings = 0;

  /// Whether storage still holds `value` under an app-visible key.
  bool holds(String appKey, Object value) => stored[_pluginPrefix + appKey] == value;

  /// Whether the app-visible key is still present at all.
  bool holdsKey(String appKey) => stored.containsKey(_pluginPrefix + appKey);

  @override
  Future<Map<String, Object>> getAll() async {
    listings += 1;
    if (refusesToList) {
      throw Exception('storage listing refused');
    }
    if (hidesFirstListing && listings == 1) {
      return <String, Object>{};
    }
    return Map<String, Object>.from(stored);
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    writeAttempts += 1;
    if (!dropsWrittenValues) {
      stored[key] = value;
    }
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    removalAttempts += 1;
    if (!keepsBytesOnRemove) {
      stored.remove(key);
    }
    return true;
  }

  @override
  Future<bool> clear() async {
    stored.clear();
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Opens preferences over the ordinary succeeding in-memory store, with `initial` under app-visible keys.
  Future<SharedPreferences> open([Map<String, Object> initial = const <String, Object>{}]) async {
    SharedPreferences.setMockInitialValues(initial);
    return SharedPreferences.getInstance();
  }

  /// Opens preferences over [_RefusingStore], which still serves reads but reports failure for every mutation.
  Future<SharedPreferences> openRefusing([Map<String, Object> initial = const <String, Object>{}]) async {
    // `setMockInitialValues` first, because it also clears the cached singleton; the instance is replaced
    // afterwards so `getInstance()` loads through the fake rather than the always-succeeding in-memory double.
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    SharedPreferencesStorePlatform.instance = _RefusingStore(initial);
    return SharedPreferences.getInstance();
  }

  /// Opens preferences over a caller-built [_OptimisticStore], whose flags a test may change after the instance
  /// exists — the only way to model storage that changes, or stops answering, between startup and the call.
  Future<SharedPreferences> openOptimistic(_OptimisticStore platform) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    SharedPreferencesStorePlatform.instance = platform;
    return SharedPreferences.getInstance();
  }

  group('surface', () {
    test('the seam reports five distinct verdicts on one documented key', () {
      expect(LiveCatalogStoreStatus.values, hasLength(5));
      expect(
        LiveCatalogStoreStatus.values.map((LiveCatalogStoreStatus s) => s.name).toSet(),
        <String>{'ok', 'absent', 'corrupt', 'saved', 'refused'},
        reason: 'the webOS and Swift ports use these words, so a rename here splits one behaviour into three vocabularies',
      );
      expect(
        LiveCatalogStore.storageKey,
        'ccloud.liveCatalog',
        reason: 'the flat app-visible naming every persisted value on this port uses, beside ccloud.linkHealth',
      );
    });

    test('only corrupt and refused withhold the state a caller renders', () async {
      // Two halves, because either one alone hides a bug. The property is pinned on hand-built outcomes: a
      // verdict is usable exactly when it carries a state, whatever its label says. The mapping is pinned on
      // the paths the seam really takes, because a `corrupt` result that quietly carried an empty state would
      // still satisfy the property while letting a screen paint nothing over unreadable bytes.
      const LiveCatalogState state = LiveCatalogState();
      expect(LiveCatalogStoreOutcome(LiveCatalogStoreStatus.ok, state: state).isUsable, isTrue);
      expect(LiveCatalogStoreOutcome(LiveCatalogStoreStatus.absent, state: state).isUsable, isTrue);
      expect(LiveCatalogStoreOutcome(LiveCatalogStoreStatus.saved, state: state).isUsable, isTrue);
      expect(LiveCatalogStoreOutcome(LiveCatalogStoreStatus.corrupt).isUsable, isFalse);
      expect(LiveCatalogStoreOutcome(LiveCatalogStoreStatus.refused).isUsable, isFalse);
      expect(
        LiveCatalogStoreOutcome(LiveCatalogStoreStatus.corrupt, state: state).isUsable,
        isTrue,
        reason: 'isUsable answers about the state, not the label — so the seam, not the caller, must withhold it',
      );

      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      expect(store.load().isUsable, isTrue, reason: 'an absent device still hands back a seeded empty state');
      final LiveCatalogStoreOutcome saved = await store.save(_catalog());
      expect(saved.status, LiveCatalogStoreStatus.saved);
      expect(saved.isUsable, isTrue, reason: 'a write that landed returns the state it wrote');
      final LiveCatalogStoreOutcome refused = await store.save(const LiveCatalogState(schemaVersion: 2));
      expect(refused.status, LiveCatalogStoreStatus.refused);
      expect(refused.isUsable, isFalse, reason: 'a refused write may not leave the caller holding a state');
      final LiveCatalogStoreOutcome corrupt = LiveCatalogStore(
        await open(<String, Object>{LiveCatalogStore.storageKey: '{oops'}),
      ).load();
      expect(corrupt.status, LiveCatalogStoreStatus.corrupt);
      expect(corrupt.isUsable, isFalse, reason: 'nothing may be rendered over bytes this build cannot read');
    });
  });

  group('an empty device', () {
    test('reads as absent, hands back a seeded empty state, and creates no key', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.absent);
      expect(read.message, isNull, reason: 'an empty device is not a failure and must not look like one');
      expect(read.isUsable, isTrue);
      expect(read.state!.schemaVersion, 1);
      expect(read.state!.members, isEmpty);
      expect(read.state!.logicalIdByMemberId, isEmpty);
      expect(prefs.getKeys(), isEmpty, reason: 'rule 1: a load that persisted would write before the user acts');
      expect(store.hasStoredDocument, isFalse);
    });

    test('an empty string is the canonical empty document, not a corrupt one', () async {
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: ''});
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.ok);
      expect(read.state!.schemaVersion, 1);
      expect(read.state!.members, isEmpty);
      expect(prefs.getString(LiveCatalogStore.storageKey), '', reason: 'and it is still found exactly as it was');
    });
  });

  group('a real round trip', () {
    test('a saved catalog stores codec text and reads back without losing a row', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogState state = _catalog();
      final LiveCatalogStoreOutcome written = await store.save(state);
      expect(written.status, LiveCatalogStoreStatus.saved);
      expect(identical(written.state, state), isTrue, reason: 'the caller keeps the state it handed in');
      expect(store.hasStoredDocument, isTrue);

      final String? text = prefs.getString(LiveCatalogStore.storageKey);
      expect(text, isNotNull);
      final Map<String, Object?> json = jsonDecode(text!) as Map<String, Object?>;
      expect(json['schemaVersion'], 1);
      expect((json['members'] as List<Object?>).length, 3);
      expect(
        json['logicalIdByMemberId'],
        isEmpty,
        reason: 'the file holds what the caller had: seeding is a read-side rule, so a save cannot rewrite '
            'stored data behind the user',
      );

      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.ok);
      expect(read.state!.playlists.length, 2);
      expect(read.state!.sources.length, 3);
      expect(
        read.state!.members.map((ChannelMember m) => m.memberId).toList(),
        <String>['member:c1', 'member:c2', 'member:c3'],
        reason: 'row order is identity input, so a store that reordered members would change the catalog',
      );
    });

    test('loading seeds the map, so the first merge a user attempts works', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogState state = _catalog();
      expect(state.logicalIdByMemberId, isEmpty, reason: 'registration produces exactly this shape');
      await store.save(state);

      final LiveCatalogState loaded = store.load().state!;
      expect(
        loaded.logicalIdByMemberId,
        seedSingletonChannels(state).logicalIdByMemberId,
        reason: 'the seam applies the library rule from task B4-1, not a store-side copy of it',
      );
      expect(loaded.logicalIdByMemberId['member:c1'], 'member:c1');

      final LiveCatalogState merged = associateChannels(
        state: loaded,
        memberIds: const <String>['member:c1', 'member:c2'],
        preferredLogicalId: 'member:c1',
      );
      expect(merged.logicalIdByMemberId['member:c2'], 'member:c1');
      expect(
        () => associateChannels(
          state: state,
          memberIds: const <String>['member:c1', 'member:c2'],
          preferredLogicalId: 'member:c1',
        ),
        throwsA(_identityError('unknownPreferredLogicalChannel')),
        reason: 'without the load step the same document is still unmergeable, which is the gap this slice closes',
      );
    });

    test('a load never rewrites the stored bytes', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      await store.save(_catalog());
      final String before = prefs.getString(LiveCatalogStore.storageKey)!;
      store.load();
      store.load();
      expect(
        prefs.getString(LiveCatalogStore.storageKey),
        before,
        reason: 'rule 1, second half: reading a readable document changes nothing',
      );
    });
  });

  group('unreadable documents', () {
    test('truncated JSON is corrupt, reported, and left where it is', () async {
      const String broken = '{"schemaVersion":1,"members":';
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: broken});
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.corrupt);
      expect(read.state, isNull, reason: 'a document this build cannot read must never arrive as an empty catalog');
      expect((read.message ?? '').isEmpty, isFalse, reason: 'the caller needs something to log, not a bare status');
      expect(read.isUsable, isFalse);
      expect(prefs.getString(LiveCatalogStore.storageKey), broken, reason: 'the truncated write survives this read');
      expect(store.hasStoredDocument, isTrue);
    });

    test('a stored value that is not text is corrupt, not empty', () async {
      // The plugin would *throw* on `getString` here, which is why the seam asks `containsKey` first and then
      // the untyped `get`. Without that, a foreign value under this key would either crash the screen or read
      // as an empty device that the next save overwrites.
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: 7});
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.corrupt);
      expect(read.message, 'live catalog document is not JSON text');
      expect(read.state, isNull);
      expect(store.hasStoredDocument, isTrue);
    });

    test('a newer schema refuses instead of clearing the user catalog', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      await store.save(_catalog());
      final Map<String, Object?> json = jsonDecode(prefs.getString(LiveCatalogStore.storageKey)!) as Map<String, Object?>;
      json['schemaVersion'] = 2;
      final String future = jsonEncode(json);
      // A fresh instance over a document this build cannot read, which is what a downgraded app finds on disk.
      final LiveCatalogStore reloaded = LiveCatalogStore(await open(<String, Object>{
        LiveCatalogStore.storageKey: future,
      }));

      final LiveCatalogStoreOutcome read = reloaded.load();
      expect(read.status, LiveCatalogStoreStatus.corrupt);
      expect(
        read.message,
        'Unsupported live catalog schema',
        reason: 'the refusal text is the cross-port codec message, so one diagnostic means one thing everywhere',
      );
      expect(read.state, isNull);
      expect(reloaded.hasStoredDocument, isTrue);
      expect(reloaded.load().message, read.message, reason: 'reading a v2 document repeatedly never consumes it');
    });

    test('a corrupt document does not stop an explicit save from replacing it', () async {
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: '{oops'});
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      expect(store.load().status, LiveCatalogStoreStatus.corrupt);
      final LiveCatalogStoreOutcome written = await store.save(_catalog());
      expect(
        written.status,
        LiveCatalogStoreStatus.saved,
        reason: 'fail-closed protects a read, not a decision: when the user acts, the new document is the answer',
      );
      expect(store.load().status, LiveCatalogStoreStatus.ok);
    });
  });

  group('refused writes', () {
    test('a state the codec rejects is refused before anything is written', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogState broken = LiveCatalogState(
        schemaVersion: 2,
        playlists: <PlaylistRecord>[_playlist('playlist:a')],
        members: <ChannelMember>[_member(memberId: 'member:c1', name: 'IRIB 1')],
      );
      final LiveCatalogStoreOutcome written = await store.save(broken);
      expect(written.status, LiveCatalogStoreStatus.refused);
      expect(
        written.message,
        'Unsupported live catalog schema',
        reason: 'the refusal comes from the codec, so the seam cannot invent a second version rule',
      );
      expect(written.state, isNull);
      expect(
        prefs.containsKey(LiveCatalogStore.storageKey),
        isFalse,
        reason: 'an unencodable state must not leave a half-written document behind',
      );
    });

    test('a platform that refuses the write is refused, and storage keeps the old document', () async {
      // The branch the plugin's own double cannot produce: the cache is updated before the platform is asked,
      // so `!wrote` plus a re-sync is what stops the seam from reporting a save that never reached storage.
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      await store.save(_catalog());
      final String oldText = prefs.getString(LiveCatalogStore.storageKey)!;

      final SharedPreferences stuck = await openRefusing(<String, Object>{
        LiveCatalogStore.storageKey: oldText,
      });
      final _RefusingStore platform = SharedPreferencesStorePlatform.instance as _RefusingStore;
      final LiveCatalogStore refusingStore = LiveCatalogStore(stuck);
      expect(refusingStore.load().status, LiveCatalogStoreStatus.ok, reason: 'the document is readable at first');

      // Deliberately a different catalog, so "still three rows" below can only come from storage, not the cache.
      final LiveCatalogState replacement = LiveCatalogState(
        playlists: <PlaylistRecord>[_playlist('playlist:a')],
        members: <ChannelMember>[_member(memberId: 'member:only', name: 'IRIB 1')],
      );
      final LiveCatalogStoreOutcome written = await refusingStore.save(replacement);
      expect(written.status, LiveCatalogStoreStatus.refused);
      expect(written.message, 'live catalog write did not reach storage');
      expect(written.state, isNull);
      expect(
        written.isUsable,
        isFalse,
        reason: 'a caller must not mark the user decision recorded on a storage layer that said no',
      );
      expect(platform.writeAttempts, 1, reason: 'the seam asked once, so the refusal is the platform answer, not a skipped write');
      expect(
        platform.holds(LiveCatalogStore.storageKey, oldText),
        isTrue,
        reason: 'the document the platform holds is untouched by the refused write',
      );
      final LiveCatalogStoreOutcome after = refusingStore.load();
      expect(after.status, LiveCatalogStoreStatus.ok);
      expect(
        after.state!.members.map((ChannelMember m) => m.memberId).toList(),
        <String>['member:c1', 'member:c2', 'member:c3'],
        reason: 'the cache was re-synced, so a later read describes storage rather than what this process hoped',
      );
    });
  });

  group('storage that answers yes without meaning it', () {
    test('a write the platform accepts but does not keep is refused, not saved', () async {
      // Rule 3's whole reason for existing, on the branch `_RefusingStore` cannot reach: a platform that says
      // `true` and stores nothing. Dropping the read-back comparison from `save` turns this red, because the
      // plugin boolean alone would report a save the device never got.
      final _OptimisticStore platform = _OptimisticStore(<String, Object>{});
      platform.dropsWrittenValues = true;
      final SharedPreferences prefs = await openOptimistic(platform);
      final LiveCatalogStore store = LiveCatalogStore(prefs);

      final LiveCatalogStoreOutcome written = await store.save(_catalog());
      expect(written.status, LiveCatalogStoreStatus.refused);
      expect(written.message, 'live catalog write did not reach storage');
      expect(written.state, isNull, reason: 'a save that cannot be shown to exist may not be handed to a caller');
      expect(written.isUsable, isFalse);
      expect(platform.writeAttempts, 1, reason: 'the seam asked once, and the refusal is the read-back, not the answer');
      expect(
        platform.holdsKey(LiveCatalogStore.storageKey),
        isFalse,
        reason: 'nothing reached storage, which is the fact the verdict has to describe',
      );
      expect(
        store.hasStoredDocument,
        isFalse,
        reason: 'the cache was re-synced, so the instance no longer believes its own optimistic write',
      );
    });

    test('a save whose verification cannot run is saved, disclosed, and the catalog still loads', () async {
      // Defect D1, decided 2026-11-29 (PM rationale recorded in the ledger): when the resync itself throws,
      // the plugin boolean is the only evidence, so the honest pair is "written, unverified" — `saved`
      // carrying [LiveCatalogStore.unverifiedSaveMessage]. Refusing there would be an equally false claim,
      // because Android documents `commit()` returning `false` after a write that landed, so nothing true
      // separates "not saved" from "saved without proof". The old spelling asserted the missing comparison
      // as `landed = resynced ? … : true`; deleting that pretend-proof (the `:163` `true` branch) must not
      // change the verdict, and this test is what holds that: turning the unverified path into a refusal
      // turns the status below red, and the load at the end pins that nothing wedged — the catalog the
      // user saved still reads back, on the evidence the cache could honestly offer.
      final _OptimisticStore platform = _OptimisticStore(<String, Object>{});
      final SharedPreferences prefs = await openOptimistic(platform);
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogState prior = _catalog();
      expect((await store.save(prior)).status, LiveCatalogStoreStatus.saved, reason: 'setup: a verified save first');

      platform.refusesToList = true;
      final LiveCatalogState replacement = LiveCatalogState(
        playlists: <PlaylistRecord>[_playlist('playlist:a')],
        members: <ChannelMember>[_member(memberId: 'member:only', name: 'IRIB 1')],
      );
      final LiveCatalogStoreOutcome written = await store.save(replacement);
      expect(
        written.status,
        LiveCatalogStoreStatus.saved,
        reason: 'an unrunnable listing is not evidence of a failed write, so it may not become a refusal',
      );
      expect(written.message, LiveCatalogStore.unverifiedSaveMessage, reason: 'the missing proof is disclosed, never hidden');
      expect(written.isUsable, isTrue);

      final LiveCatalogStoreOutcome after = store.load();
      expect(after.status, LiveCatalogStoreStatus.ok, reason: 'the catalog still loads after the unverified save');
      expect(after.state!.members.single.memberId, 'member:only');
      expect(
        platform.holds(LiveCatalogStore.storageKey, LiveCatalogMigration.encode(replacement)),
        isTrue,
        reason: 'storage really does hold the document, which is why refusing would have been the wrong verdict',
      );
    });

    test('a save whose read-back cannot run is saved, and says it was unverified', () async {
      // The other degraded edge: not a storage layer that lied, but one that cannot be asked. `refused` here
      // would lose the user's action on a device whose write did land; a bare `saved` would claim evidence this
      // call does not have. The status vocabulary stays at five, and only the message carries the difference.
      final _OptimisticStore platform = _OptimisticStore(<String, Object>{});
      final SharedPreferences prefs = await openOptimistic(platform);
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      expect(store.load().message, isNull, reason: 'setup: the ordinary verdict carries no note');

      platform.refusesToList = true;
      final LiveCatalogState state = _catalog();
      final LiveCatalogStoreOutcome written = await store.save(state);
      expect(
        written.status,
        LiveCatalogStoreStatus.saved,
        reason: 'an unrunnable listing is not evidence of a failed write, so it may not become a refusal',
      );
      expect(identical(written.state, state), isTrue);
      expect(
        written.message,
        LiveCatalogStore.unverifiedSaveMessage,
        reason: 'the caller has to be able to log that this save rests on the plugin boolean alone',
      );
      expect(written.isUsable, isTrue);
      expect(platform.writeAttempts, 1);
      expect(
        platform.holds(LiveCatalogStore.storageKey, LiveCatalogMigration.encode(state)),
        isTrue,
        reason: 'storage really does hold the document, which is why refusing would have been the wrong verdict',
      );
    });

    test('clear deletes a document the plugin cache never saw', () async {
      // The review finding this closes: `clear` used to answer from `containsKey`, which only knows what this
      // instance cached at startup. A document another process wrote would read as "nothing to remove", so the
      // wipe would report success while the bytes stayed — a user who asked to forget their playlists keeping
      // them silently. Restoring that early return turns the two storage assertions below red.
      final String text = LiveCatalogMigration.encode(_catalog());
      final _OptimisticStore platform = _OptimisticStore(<String, Object>{LiveCatalogStore.storageKey: text});
      platform.hidesFirstListing = true;
      final SharedPreferences prefs = await openOptimistic(platform);
      final LiveCatalogStore store = LiveCatalogStore(prefs);

      expect(store.hasStoredDocument, isFalse, reason: 'setup: the cache really is blind to the document');
      expect(platform.holdsKey(LiveCatalogStore.storageKey), isTrue, reason: 'setup: storage holds it');

      final LiveCatalogStoreOutcome cleared = await store.clear();
      expect(
        cleared.status,
        LiveCatalogStoreStatus.absent,
        reason: 'storage ends up holding nothing, which is the only thing the caller asked about',
      );
      expect(cleared.state, isNull, reason: 'a wipe hands back no catalog to render');
      expect(
        cleared.message,
        isNull,
        reason: 'the listing answered after the removal, so this absence is proven and has nothing to disclose',
      );
      expect(platform.removalAttempts, 1, reason: 'the platform was asked even though this instance saw no key');
      expect(
        platform.holdsKey(LiveCatalogStore.storageKey),
        isFalse,
        reason: 'and the document is gone, rather than merely unlisted by a stale cache',
      );
      expect(store.hasStoredDocument, isFalse);
    });
  });

  group('clearing', () {
    test('clear reports whether storage really holds nothing', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      await store.save(_catalog());
      expect(store.hasStoredDocument, isTrue);
      final LiveCatalogStoreOutcome cleared = await store.clear();
      expect(cleared.status, LiveCatalogStoreStatus.absent);
      expect(cleared.message, isNull, reason: 'the in-memory store lists, so there is no missing proof to name');
      expect(store.hasStoredDocument, isFalse);
      expect(store.load().status, LiveCatalogStoreStatus.absent);
    });

    test('clearing a device that never stored anything is success', () async {
      final LiveCatalogStore store = LiveCatalogStore(await open());
      final LiveCatalogStoreOutcome cleared = await store.clear();
      expect(
        cleared.status,
        LiveCatalogStoreStatus.absent,
        reason: 'the caller goal, no stored catalog, already holds',
      );
      expect(cleared.message, isNull, reason: 'storage answered the listing, so this is a proven absence');
      expect(store.hasStoredDocument, isFalse);
    });

    test('clearing unreadable bytes removes them, so a user can recover', () async {
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: '{oops'});
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      expect(store.load().status, LiveCatalogStoreStatus.corrupt);
      expect((await store.clear()).status, LiveCatalogStoreStatus.absent);
      expect(store.load().status, LiveCatalogStoreStatus.absent);
    });

    test('a removal the platform refused is not reported as a wipe', () async {
      final String text = LiveCatalogMigration.encode(_catalog());
      final SharedPreferences stuck = await openRefusing(<String, Object>{
        LiveCatalogStore.storageKey: text,
      });
      final _RefusingStore platform = SharedPreferencesStorePlatform.instance as _RefusingStore;
      final LiveCatalogStore store = LiveCatalogStore(stuck);
      expect(store.load().status, LiveCatalogStoreStatus.ok);
      final LiveCatalogStoreOutcome cleared = await store.clear();
      expect(
        cleared.status,
        LiveCatalogStoreStatus.refused,
        reason: 'the plugin empties its cache before the platform answers, so the boolean is the only truth here',
      );
      expect(cleared.state, isNull, reason: 'a refused wipe hands back nothing a caller could render');
      expect(cleared.message, 'live catalog clear did not reach storage');
      expect(platform.removalAttempts, 1, reason: 'the seam asked once and was told no');
      expect(
        platform.holdsKey(LiveCatalogStore.storageKey),
        isTrue,
        reason: 'the document is still on the platform, which is the whole reason clear answers with a verdict',
      );
      expect(
        store.hasStoredDocument,
        isTrue,
        reason: 'and the re-sync leaves the object describing real storage, not this process intentions',
      );
      expect(
        store.load().status,
        LiveCatalogStoreStatus.ok,
        reason: 'the catalog the user asked to forget is still readable',
      );
    });

    test('a removal the platform lied about is refused while the listing still answers', () async {
      // The `refused` verdict on the shape `_RefusingStore` cannot reach: `remove` says yes while the bytes stay.
      // The old boolean implementation reaches the same answer here by accident, because a listing that works
      // re-reads the surviving key — which is what makes the next test, where the listing is the part that
      // fails, the one that closes the finding. This case is what stops that disclosure from being widened into
      // every key this instance cannot see.
      final String text = LiveCatalogMigration.encode(_catalog());
      final _OptimisticStore platform = _OptimisticStore(<String, Object>{LiveCatalogStore.storageKey: text});
      final SharedPreferences prefs = await openOptimistic(platform);
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      expect(store.hasStoredDocument, isTrue, reason: 'setup: this instance can see the document before the wipe');
      platform.keepsBytesOnRemove = true;

      final LiveCatalogStoreOutcome cleared = await store.clear();
      expect(
        cleared.status,
        LiveCatalogStoreStatus.refused,
        reason: 'storage was re-read and still lists the key, so the plugin answer was a lie about a real document',
      );
      expect(cleared.state, isNull);
      expect(cleared.message, 'live catalog clear did not reach storage');
      expect(cleared.isUsable, isFalse);
      expect(platform.removalAttempts, 1, reason: 'the seam asked once, and the refusal is the read-back, not the answer');
      expect(
        platform.holdsKey(LiveCatalogStore.storageKey),
        isTrue,
        reason: 'the playlists survived the removal the platform accepted',
      );
      expect(
        store.hasStoredDocument,
        isTrue,
        reason: 'the re-read puts the surviving document back in the cache, which is what a refusal can point at',
      );
    });

    test('a clear whose read-back cannot run is absent, and says it was unverified', () async {
      // G1's exact shape: the platform answers the removal with `true` while keeping the bytes, *and* refuses the
      // listing, so the only signal left is that the cache this seam consults was emptied by its own lie. Before
      // this change the resync boolean was discarded and the call reported a plain success; dropping the
      // `resynced` capture from `clear` turns the message assertion below red, and collapsing the unproven case
      // into `refused` turns the status assertion red while changing what the five verdicts mean for a caller.
      final String text = LiveCatalogMigration.encode(_catalog());
      final _OptimisticStore platform = _OptimisticStore(<String, Object>{LiveCatalogStore.storageKey: text});
      final SharedPreferences prefs = await openOptimistic(platform);
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      platform.keepsBytesOnRemove = true;
      platform.refusesToList = true;

      final LiveCatalogStoreOutcome cleared = await store.clear();
      expect(
        cleared.status,
        LiveCatalogStoreStatus.absent,
        reason: 'a listing that never answered cannot testify that the document survived either, so this is not a refusal',
      );
      expect(
        cleared.message,
        LiveCatalogStore.unverifiedClearMessage,
        reason: 'the verdict rests on the plugin boolean alone, and a support log has to be able to see that',
      );
      expect(cleared.state, isNull);
      expect(cleared.isUsable, isFalse);
      expect(platform.removalAttempts, 1, reason: 'the removal was attempted rather than short-circuited by the cache');
      expect(
        platform.holdsKey(LiveCatalogStore.storageKey),
        isTrue,
        reason: 'storage still holds the catalog, which is the risk the disclosure exists to record',
      );
      expect(
        store.hasStoredDocument,
        isFalse,
        reason: 'and this instance cannot see it, because the accepted removal emptied the cache it reads',
      );
    });
  });

  group('a document another build wrote', () {
    test('the frozen v1 fixture loads through the seam and stays readable', () async {
      // `Tests/fixtures/migration/catalog-v1.json` is the byte-level contract all three ports read, written by
      // neither this seam nor this codec's writer. Storing it verbatim proves the seam neither requires a
      // document of its own making nor rejects one it did not write.
      final File fixture = File('../Tests/fixtures/migration/catalog-v1.json');
      expect(
        fixture.existsSync(),
        isTrue,
        reason: 'a missing fixture must fail loudly rather than skip and still report green',
      );
      final String raw = fixture.readAsStringSync();
      final LiveCatalogStore store = LiveCatalogStore(await open(<String, Object>{
        LiveCatalogStore.storageKey: raw,
      }));
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.ok);
      expect(read.state!.schemaVersion, 1);
      expect(
        read.state!.playlists.map((PlaylistRecord p) => p.playlistId).toList(),
        <String>['builtin:live'],
        reason: 'the fixture playlist survives the seam untouched',
      );
      expect(read.state!.logicalIdByMemberId, isEmpty, reason: 'the fixture has no members to seed');
    });
  });

  group('the shared document ceiling (S3)', () {
    test('the seam and the shared fixture agree on one number', () {
      // The whole point of the contract: the number lives in `Tests/fixtures/live-composer/store_limits.json`
      // and each port's literal must equal it. A port that raises or lowers its own ceiling drifts from the
      // other two, and one of the three ceilings that allows is the "never write a catalog the same build
      // cannot read" rule broken — so the divergence fails here instead of drifting silently.
      final File limits = File('../Tests/fixtures/live-composer/store_limits.json');
      expect(
        limits.existsSync(),
        isTrue,
        reason: 'a missing fixture must fail loudly rather than skip and still report green',
      );
      final Map<String, Object?> limitsJson = jsonDecode(limits.readAsStringSync()) as Map<String, Object?>;
      expect(
        limitsJson['liveCatalogMaxDocumentBytes'],
        LiveCatalogStore.liveCatalogMaxDocumentBytes,
        reason: 'one shared cross-platform number, asserted per port against the fixture all three read',
      );
    });

    test('a document exactly at the ceiling is saved and reads back ok on a fresh store', () async {
      // The boundary itself, in both directions: a build must write and must read a document of exactly the
      // ceiling. An off-by-one in either gate (`>=` instead of `>`) turns this red — the write refuses, or
      // the fresh load answers corrupt, and "never write a catalog the same build cannot read" is broken at
      // the one size the contract draws its line on.
      final LiveCatalogState state = _catalogPaddedTo(LiveCatalogStore.liveCatalogMaxDocumentBytes);
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome written = await store.save(state);
      expect(written.status, LiveCatalogStoreStatus.saved);
      expect(written.isUsable, isTrue);

      // A fresh instance over the stored text, which is what the next launch is: the same build, no cache.
      final LiveCatalogStoreOutcome read = LiveCatalogStore(await open(<String, Object>{
        LiveCatalogStore.storageKey: prefs.getString(LiveCatalogStore.storageKey)!,
      })).load();
      expect(read.status, LiveCatalogStoreStatus.ok, reason: 'the same build reads what it wrote, at the boundary itself');
      expect(read.state!.members.single.memberId, 'member:ceiling');
    });

    test('one byte over the ceiling is refused, writes nothing, and the prior catalog still loads', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogState prior = _catalogPaddedTo(LiveCatalogStore.liveCatalogMaxDocumentBytes);
      expect((await store.save(prior)).status, LiveCatalogStoreStatus.saved);
      final String priorText = prefs.getString(LiveCatalogStore.storageKey)!;

      final LiveCatalogState oneOver = _catalogPaddedTo(LiveCatalogStore.liveCatalogMaxDocumentBytes + 1);
      final LiveCatalogStoreOutcome refused = await store.save(oneOver);
      expect(refused.status, LiveCatalogStoreStatus.refused);
      expect(refused.message, LiveCatalogStore.oversizedDocumentMessage, reason: 'the fixed diagnostic, with no document text in it');
      expect(refused.state, isNull, reason: 'a refused save hands back nothing to believe in');
      expect(refused.isUsable, isFalse);
      expect(
        prefs.getString(LiveCatalogStore.storageKey),
        priorText,
        reason: 'the refusal happened before any write, so the prior document survives byte for byte',
      );

      final LiveCatalogStoreOutcome after = store.load();
      expect(after.status, LiveCatalogStoreStatus.ok, reason: 'refusing must never cost the user their catalog');
      expect(after.state!.members.single.memberId, 'member:ceiling');
    });

    test('a stored document over the ceiling is corrupt, disclosed, and left where it is', () async {
      // A legitimate document one byte over the ceiling, planted directly in storage — the shape a build
      // with a higher ceiling, or a hand-copied document, leaves behind. The read gate answers corrupt
      // before decoding, and rule 2 does the rest: the bytes are never cleared, so the build that can read
      // them still can.
      final LiveCatalogState oversized = _catalogPaddedTo(LiveCatalogStore.liveCatalogMaxDocumentBytes + 1);
      final String text = LiveCatalogMigration.encode(oversized);
      expect(utf8.encode(text).length, LiveCatalogStore.liveCatalogMaxDocumentBytes + 1);
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: text});
      final LiveCatalogStore store = LiveCatalogStore(prefs);

      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.corrupt);
      expect(read.message, LiveCatalogStore.oversizedDocumentMessage);
      expect(read.state, isNull, reason: 'an oversized document may not arrive as a readable catalog');
      expect(read.isUsable, isFalse);
      expect(prefs.getString(LiveCatalogStore.storageKey), text, reason: 'the oversized bytes survive the read');
      expect(store.hasStoredDocument, isTrue);

      // And the user's recovery path stays open: an explicit save replaces what the build cannot read,
      // exactly as it does for every other corrupt document.
      final LiveCatalogStoreOutcome written = await store.save(_catalog());
      expect(written.status, LiveCatalogStoreStatus.saved);
      expect(store.load().status, LiveCatalogStoreStatus.ok);
    });
  });

  // §72 item I-3 — the caption-bearing shared document through this seam.
  //
  // `test/live_contracts_test.dart` proves this port can round-trip `catalog-subtitles-v1.json` in memory. This
  // group asks the question a viewer hits: does a caption choice survive the write, the process exit, and the
  // next launch — and does a device that cannot take the write say so instead of pretending? The fixture is used
  // rather than a locally-built state because a caption catalog the seam did not write is the case a store test
  // owes: a user's document arrives from a playlist refresh, not from this codec's writer.
  //
  // The whole-state comparison is made on the canonical documents rather than on the states, because this port's
  // contract classes carry no `operator ==` (see the note in `test/live_contracts_test.dart`); it is still a
  // within-one-port claim, which is the only shape the three-port contract allows.
  group('the caption-bearing shared document', () {
    test('a caption catalog survives a save, a second launch, and a write storage refuses', () async {
      const String docPath = '../Tests/fixtures/migration/catalog-subtitles-v1.json';
      expect(File(docPath).existsSync(), isTrue,
          reason: 'a caption contract silently skipped is still no contract, so a missing fixture must fail loudly');
      final LiveCatalogState state = LiveCatalogMigration.migrate(
        File(docPath).readAsStringSync(encoding: utf8),
      );
      expect(state.logicalIdByMemberId, hasLength(6),
          reason: 'the fixture seeds its own member map, so a load hands back the catalog the user saved instead '
              'of one the seam re-seeded and this comparison could not tell apart');

      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome written = await store.save(state);
      expect(written.status, LiveCatalogStoreStatus.saved);
      expect(identical(written.state, state), isTrue, reason: 'a save that lands hands back the state it wrote');
      expect(store.hasStoredDocument, isTrue);

      // The stored text, read back as bytes rather than through this instance's cache: a caption list that only
      // survived in memory would still satisfy every reload below if this step were missing.
      final Map<String, Object?> onDisk = jsonDecode(
        prefs.getString(LiveCatalogStore.storageKey)!,
      ) as Map<String, Object?>;
      final List<Object?> diskSources = onDisk['sources']! as List<Object?>;
      int diskTracks = 0;
      for (final Object? rawSource in diskSources) {
        final Map<String, Object?> row = rawSource! as Map<String, Object?>;
        diskTracks += ((row['subtitleTracks'] as List<Object?>?) ?? <Object?>[]).length;
      }
      expect(diskTracks, 6,
          reason: 'all six caption descriptors are in the stored text, so nothing was dropped between the state '
              'and the file');
      final Map<String, Object?> secretRow = diskSources[5]! as Map<String, Object?>;
      expect(secretRow.containsKey('streamUrl'), isFalse,
          reason: 'the address-omission rule still holds for a document that also carries captions');
      expect((secretRow['subtitleTracks'] as List<Object?>), hasLength(1),
          reason: 'and omitting the address did not take the caption list with it');
      final List<Object?> diskPreferences = onDisk['preferences']! as List<Object?>;
      expect(
        diskPreferences.map<Object?>((Object? raw) => (raw! as Map<String, Object?>)['subtitlesEnabled']).toList(),
        <Object?>[true, true, false, true, true, false],
        reason: 'the caption switch reaches storage as the six stated answers, with the unstated rows normalized '
            'on the way out',
      );

      // A second launch: the same build, a fresh instance, no cache carried over.
      final LiveCatalogStoreOutcome read = LiveCatalogStore(await open(<String, Object>{
        LiveCatalogStore.storageKey: prefs.getString(LiveCatalogStore.storageKey)!,
      })).load();
      expect(read.status, LiveCatalogStoreStatus.ok);
      expect(read.isUsable, isTrue);
      expect(jsonDecode(LiveCatalogMigration.encode(read.state!)), jsonDecode(LiveCatalogMigration.encode(state)),
          reason: 'nothing about the catalog - captions included - changes on the way to storage and back');
      expect(read.state!.sources[0].subtitleTracks[1].defaultOn, isTrue,
          reason: 'the provider\'s default statement survives a restart, so the track a viewer expects is the one they get');
      expect(read.state!.sources[0].subtitleTracks[1].name, 'Migcaptwo');
      expect(read.state!.sources[1].subtitleTracks[0].trackId, 'sub:migsparse1',
          reason: 'the sparsest case survives the disk trip rather than only memory');
      expect(read.state!.sources[1].subtitleTracks[0].language, isNull,
          reason: 'and an unstated option comes back unstated instead of becoming an empty label on screen');
      expect(read.state!.sources[2].subtitleTracks[0].language, '',
          reason: 'a stated empty string stays empty, so a rewrite cannot invent text the provider never gave');
      expect(read.state!.sources[3].subtitleTracks, isEmpty);
      expect(read.state!.sources[4].subtitleTracks, isEmpty,
          reason: 'both no-caption shapes stay no-caption shapes across a launch');
      expect(read.state!.preferences[5].selectedSubtitleTrackId, 'sub:migmissing',
          reason: 'an orphaned choice is preserved as the user left it rather than silently cleared by a reload');
      expect(resolveSubtitleTrack(read.state!.sources[0], read.state!.preferences[0].selectedSubtitleTrackId)!.trackId,
          'sub:migfull2',
          reason: 'end to end: the id the user chose before a restart still resolves to a track of the right row after it');

      // The refusal, on the fake that answers every mutation with failure. A caption choice the device never got
      // must not be reported as recorded, and must not leave a half-catalog behind for the next launch.
      final SharedPreferences stuck = await openRefusing();
      final _RefusingStore refusingPlatform = SharedPreferencesStorePlatform.instance as _RefusingStore;
      final LiveCatalogStore refusingStore = LiveCatalogStore(stuck);
      final LiveCatalogStoreOutcome refused = await refusingStore.save(state);
      expect(refused.status, LiveCatalogStoreStatus.refused,
          reason: 'the shared verdict vocabulary, on the caption case as on every other');
      expect(refused.message, 'live catalog write did not reach storage');
      expect(refused.state, isNull, reason: 'a refused save hands back nothing to believe in');
      expect(refused.isUsable, isFalse,
          reason: 'a caller must not mark the user\'s caption choice recorded on a storage layer that said no');
      expect(refusingPlatform.writeAttempts, 1, reason: 'the seam asked once, so the refusal is the platform answer');
      expect(refusingPlatform.holdsKey(LiveCatalogStore.storageKey), isFalse,
          reason: 'nothing reached storage, which is the fact the verdict has to describe');
      expect(refusingStore.hasStoredDocument, isFalse,
          reason: 'and the instance stops believing its own write, so a restart cannot half-restore captions');
      expect(refusingStore.load().status, LiveCatalogStoreStatus.absent,
          reason: 'the device reads as empty rather than as holding the catalog the write was trying to create');
    });
  });
}

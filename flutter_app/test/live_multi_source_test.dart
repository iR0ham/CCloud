import 'dart:convert';
import 'dart:io';

import 'package:ccloud/core/live_catalog_store.dart';
import 'package:ccloud/core/live_contracts.dart';
import 'package:ccloud/core/live_multi_source.dart';
import 'package:ccloud/core/live_source_composer.dart' show LiveSourceComposer;
import 'package:ccloud/core/models.dart' show LiveTvChannel, faDigits;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Task B4-3 slice S2, Flutter port: the read-through that puts the pinned composer behind
// `ccloud.liveMultiSource`, and the only production call site the composer has on any port.
//
// `test/live_source_composer_test.dart` already proves what the join *does* for a given document — that suite and
// this one read the same fixture for the same reason, so a case pinned here cannot mean something different from
// the same case pinned there. What that suite cannot see, and what this one is for, is the wrapper: what the
// screen gets when the flag is off, when the device has nothing stored, when the bytes are unreadable, and when
// the storage layer throws. Those four shapes are the difference between a tested pure function and a shipped
// list, and three of them are only reachable through the real persistence seam, so they are exercised through it.
//
// The rules being pinned are the decisions in `docs/reports/PENDING_WORK_COMPLETION_PLAN.md` §24.3:
//
//  * D1 — an off flag was inert and still is: the seam is not even opened, so a disabled feature cannot add a
//    storage read, a write, or a row to what the user has always seen. "Off" was the default when §24.3 was
//    written; the owner's 2026-11-29 ruling (§31) made it default ON, which is why the cases below set the flag
//    explicitly instead of trusting a default, and why the shipped default is pinned where `AppSettings` is
//    constructed (`test/live_channels_pane_test.dart`, the construction group at the end);
//  * D2 — the composed rows are a view. No path in the wrapper reaches `save()` or `clear()`, and the document
//    survives the join byte-identically, which is what keeps the composer's ephemeral built-in registration out
//    of the user's catalog;
//  * D3 — every failure is fail-open. Whatever the seam answers, the returned rows are renderable rows, and a
//    degradation costs one line of disclosure rather than the list;
//  * D4 — only Iran. The gate is on the country the caller asked for, not on the rows, so a non-IR pane reads no
//    catalog at all.
//
// Falsifiability, per assertion group (a green suite that cannot fail proves nothing):
//
//  * the off group goes red if the flag stops gating the read, if an off verdict ever starts a storage read, or
//    if the wrapper begins reporting a degradation for a feature nobody asked for. It is paired with a test that
//    turns the same document on and requires the list to *change*, so the off assertions cannot be passing
//    because the document is inert;
//  * the absent / stored-empty / corrupt groups go red if a wrapper branch starts inventing rows, if `absent`
//    or a stored empty document begins to look like a failure to the user, or if the corrupt case loses its
//    verdict, its disclosure, or its bytes;
//  * the throwing-read group goes red if the wrapper lets the exception reach the screen — which is the empty
//    screen D3 forbids — or if it claims a `status` the seam never returned;
//  * the D2 group goes red if a save or clear is ever attempted during a read-through, if the stored text
//    changes, or if the state the seam handed back is mutated, since the next real save would then write the
//    composer's ephemeral `builtin:live` record into a catalog that never had one;
//  * the D4 group goes red if the gate becomes case-sensitive in a way the host's own country codes do not
//    match, or if a non-IR pane starts spending a storage read;
//  * the sweep goes red if any documented case drops, reorders-with-loss, or empties the caller's own rows, and
//    it runs over every storable case in the fixture rather than the two that happen to be convenient.
//
// The one branch of `readLiveMultiSource` no test reaches is the "join produced nothing from a non-empty list"
// guard. It is unreachable by construction: the composer starts its output from the caller's rows, and the sweep
// below asserts that property for every case in the fixture, so the guard is defence against a future composer
// that filters instead of merges. It is left stated rather than dressed up as coverage.
//
// Everything here runs in the Dart VM against the plugin's in-memory store. No emulator, simulator or device is
// involved, so what a real device's storage does under process death or a full partition stays unverified and is
// recorded as such in `EXECUTION_LOG.md`.
const String _fixturePath = '../Tests/fixtures/live-composer/composer_cases.json';

Map<String, Object?> _object(Object? value) => value! as Map<String, Object?>;

List<Object?> _list(Object? value) => value! as List<Object?>;

List<String> _strings(Object? value) =>
    <String>[for (final Object? item in value! as List<Object?>) item! as String];

/// One row as the six fields the host type carries, in a fixed key order.
///
/// Same reason as in `test/live_source_composer_test.dart:58`: `LiveTvChannel` has identity equality only
/// (`models.dart:356`), so an `==` on lists would pass on a wrapper that returned the caller's objects without
/// looking at them and fail on a wrapper that rebuilt an identical row.
Map<String, Object?> _shape(LiveTvChannel row) => <String, Object?>{
  'nanoid': row.nanoid,
  'name': row.name,
  'streams': <String>[...row.streams],
  'languages': <String>[...row.languages],
  'country': row.country,
  'isGeoBlocked': row.isGeoBlocked,
};

List<Map<String, Object?>> _shapes(List<LiveTvChannel> rows) =>
    <Map<String, Object?>>[for (final LiveTvChannel row in rows) _shape(row)];

bool _sameRows(List<LiveTvChannel> left, List<LiveTvChannel> right) =>
    jsonEncode(_shapes(left)) == jsonEncode(_shapes(right));

final Map<String, Object?> _fixture =
    jsonDecode(File(_fixturePath).readAsStringSync(encoding: utf8))
        as Map<String, Object?>;

/// Today's built-in rows, from the fixture's `rows.builtIn` group — the same three rows the composer suite joins.
List<LiveTvChannel> _builtRows() {
  final List<LiveTvChannel> out = <LiveTvChannel>[];
  for (final Object? rowJson in _list(_object(_fixture['rows'])['builtIn'])) {
    final Map<String, Object?> json = _object(rowJson);
    out.add(
      LiveTvChannel(
        nanoid: json['nanoid']! as String,
        name: json['name']! as String,
        streams: _strings(json['streams']),
        languages: _strings(json['languages']),
        country: json['country']! as String,
        isGeoBlocked: json['isGeoBlocked']! as bool,
      ),
    );
  }
  return out;
}

/// The fixture's fold-gap row, so a test can compose the same row groups `fold-gap-diagnostic`
/// does (`builtIn` + `foldGap`) without inventing a name the fixture no longer produces.
List<LiveTvChannel> _foldGapRows() {
  final List<LiveTvChannel> out = <LiveTvChannel>[];
  for (final Object? rowJson in _list(_object(_fixture['rows'])['foldGap'])) {
    final Map<String, Object?> json = _object(rowJson);
    out.add(
      LiveTvChannel(
        nanoid: json['nanoid']! as String,
        name: json['name']! as String,
        streams: _strings(json['streams']),
        languages: _strings(json['languages']),
        country: json['country']! as String,
        isGeoBlocked: json['isGeoBlocked']! as bool,
      ),
    );
  }
  return out;
}

Map<String, Object?> _case(String id) => _object(
  _list(_fixture['cases']).firstWhere(
    (Object? value) => _object(value)['id'] == id,
  ),
);

/// A document that genuinely changes the list: one extra member and source, no association, no built-in
/// playlist record of its own (`composer_cases.json:470`), so any `builtin:live` reaching storage after the join
/// came from the wrapper rather than from the input.
LiveCatalogState _meaningfulStoredState() => LiveCatalogMigration.migrate(
  jsonEncode(_case('user-only-row')['document']),
);

/// The stored text of a document exactly one byte over the S3 ceiling, so a wrapper test can plant the shape a
/// build with a higher ceiling (or a hand-copied document) leaves behind without duplicating the store suite's
/// padded-catalog helper. Same exactness rule as `test/live_catalog_store_test.dart:_catalogPaddedTo`: ASCII
/// filler in `displayName` only, `normalizedName` keeping the base name's fold, and the encoded byte length
/// asserted before anything is planted.
String _oversizedStoredText() {
  final LiveCatalogState base = _meaningfulStoredState();
  final ChannelMember member = base.members.single;
  final LiveCatalogState stripped = LiveCatalogState(
    playlists: base.playlists,
    members: <ChannelMember>[member],
  );
  final int deficit = LiveCatalogStore.liveCatalogMaxDocumentBytes + 1 -
      utf8.encode(LiveCatalogMigration.encode(stripped)).length;
  final LiveCatalogState padded = LiveCatalogState(
    playlists: stripped.playlists,
    members: <ChannelMember>[
      // Every field carried verbatim: a dropped optional field (`logoUrl`, `group`, `languages`, `tvgId`)
      // silently changes the byte arithmetic, and the exactness assert below is what catches it — it fired on
      // exactly that mistake (5 bytes of fixture fields lost) before this test ever ran green.
      ChannelMember(
        memberId: member.memberId,
        playlistId: member.playlistId,
        providerNamespace: member.providerNamespace,
        providerChannelId: member.providerChannelId,
        displayName: '${member.displayName}${'a' * deficit}',
        normalizedName: member.normalizedName,
        ordinal: member.ordinal,
        logoUrl: member.logoUrl,
        group: member.group,
        countryCode: member.countryCode,
        languages: member.languages,
        tvgId: member.tvgId,
      ),
    ],
  );
  final String text = LiveCatalogMigration.encode(padded);
  expect(
    utf8.encode(text).length,
    LiveCatalogStore.liveCatalogMaxDocumentBytes + 1,
    reason:
        'the planted document is exactly one byte over the ceiling, or the boundary under test is not the boundary',
  );
  return text;
}

Future<SharedPreferences> _open([Map<String, Object> initial = const <String, Object>{}]) async {
  // `setMockInitialValues` also clears the plugin's cached singleton, so each test gets its own storage world.
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

/// The real seam, with the three things a wrapper must never do counted instead of asserted away.
///
/// Subclassing rather than replacing the seam is deliberate: `load()` still runs the real codec over the real
/// preferences cache, so a verdict asserted here is the verdict a device produces. Only the counters and the
/// one forced-throw flag are test-owned.
class _RecordingStore extends LiveCatalogStore {
  _RecordingStore(super.prefs);

  int loads = 0;
  int saves = 0;
  int clears = 0;

  /// Set after construction: the seam's read is replaced by the exception a broken storage layer raises, which
  /// no in-memory double throws on its own.
  bool throwOnLoad = false;

  @override
  LiveCatalogStoreOutcome load() {
    loads += 1;
    if (throwOnLoad) throw StateError('storage is unreachable');
    return super.load();
  }

  @override
  Future<LiveCatalogStoreOutcome> save(LiveCatalogState state) async {
    saves += 1;
    return super.save(state);
  }

  @override
  Future<LiveCatalogStoreOutcome> clear() {
    clears += 1;
    return super.clear();
  }
}

void main() {
  group('D1: an off flag is an inert flag', () {
    test('off returns today\'s list and never opens the stored catalog', () async {
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      expect((await store.save(_meaningfulStoredState())).status,
          LiveCatalogStoreStatus.saved,
          reason: 'setup: the document has to be in storage for the off path to avoid it');
      final String storedBefore = prefs.getString(LiveCatalogStore.storageKey)!;
      store.loads = 0;
      store.saves = 0;
      store.clears = 0;

      final List<LiveTvChannel> built = _builtRows();
      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: false,
        built: built,
        store: store,
      );

      expect(view.stage, LiveMultiSourceStage.off);
      expect(_sameRows(view.rows, built), isTrue,
          reason: 'a disabled feature may not touch what the user sees');
      expect(view.message, isNull,
          reason: 'nothing was asked for, so nothing is wrong and nothing may be disclosed');
      expect(view.status, isNull, reason: 'off is not a read verdict');
      expect(view.disclosed, isFalse);
      expect(store.loads, 0, reason: 'off must not even read storage');
      expect(store.saves, 0);
      expect(store.clears, 0);
      expect(prefs.getString(LiveCatalogStore.storageKey), storedBefore,
          reason: 'the document is byte-identical after an off read-through');
      expect(prefs.getKeys(), <String>{LiveCatalogStore.storageKey},
          reason: 'an off read-through creates and removes no key');
    });

    test('the same document does change the list once the flag is on', () async {
      // The non-vacuity half of the test above: identical inputs, one flipped boolean. If this list did not
      // change, "off returns today's list" would be true of any wrapper and prove nothing.
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(_meaningfulStoredState());
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.stage, LiveMultiSourceStage.joined);
      expect(view.status, LiveCatalogStoreStatus.ok);
      expect(store.loads, 1, reason: 'one read per requested join');
      expect(_sameRows(view.rows, built), isFalse,
          reason: 'the fixture mints a fourth row for this document');
      expect(view.rows.map((LiveTvChannel row) => row.name),
          containsAll(<String>['BBC Persian', 'IRIB 1', 'Jam TV', 'Manoto']));
      expect(view.message, isNull, reason: 'a join that worked owes the user no apology');
    });
  });

  group('D3: an unusable catalog is a fallback, never a different list', () {
    test('a device that never stored anything keeps today\'s list and gains no key', () async {
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.absent,
          reason: 'the seam\'s own word for this device, passed through rather than re-derived');
      expect(view.stage, LiveMultiSourceStage.joined,
          reason: 'nothing was stored is not "something broke": the join ran and had nothing to add');
      expect(view.message, isNull, reason: 'a first-run device must not show a warning');
      expect(_sameRows(view.rows, built), isTrue);
      expect(prefs.getKeys(), isEmpty, reason: 'D3 rule 1: reading a live catalog never writes one');
      expect(store.saves, 0);
      expect(store.clears, 0);
    });

    test('a stored empty document keeps today\'s list', () async {
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(const LiveCatalogState());
      final String storedBefore = prefs.getString(LiveCatalogStore.storageKey)!;
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.ok, reason: 'an empty document is a readable one');
      expect(view.stage, LiveMultiSourceStage.joined);
      expect(view.message, isNull);
      expect(_sameRows(view.rows, built), isTrue,
          reason: 'a user who cleared every playlist should see exactly the old list');
      expect(prefs.getString(LiveCatalogStore.storageKey), storedBefore);
    });

    test('unreadable bytes fall back, disclose, and stay where they are', () async {
      const String raw = '{oops';
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: raw,
      });
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.corrupt);
      expect(view.stage, LiveMultiSourceStage.degraded,
          reason: 'this is the one shape where the user asked for more and got the old list');
      expect(view.message, liveMultiSourceUnavailableMessage,
          reason: 'and it is the shape the screen has to say something about');
      expect(view.disclosed, isTrue);
      expect(_sameRows(view.rows, built), isTrue);
      expect(prefs.getString(LiveCatalogStore.storageKey), raw,
          reason: 'rule 2: a document this build cannot read is reported, not cleared');
      expect(store.saves, 0);
      expect(store.clears, 0);
    });

    test('a document over the ceiling discloses the size reason and stays where it is', () async {
      // S3's read gate answers `corrupt` for a stored document over the ceiling before it ever decodes, so from
      // the wrapper's seat this is the same fail-open shape as unreadable bytes — but the seam's fixed
      // diagnostic names the reason, and the pane owes the user that reason rather than the generic unreadable
      // line: "your stored list is bigger than this build can read" and "your stored list is damaged" are
      // different sentences about different situations. The wrapper branch compares the seam's message
      // constant-to-constant, so no size, fragment, address or codec text is ever substituted, and this test
      // pins the *sentence itself*, byte for byte — the same discipline as the composer fixture's
      // `issueMessages` — because a user-visible string that silently rewords itself is a support-log lie.
      final String text = _oversizedStoredText();
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: text,
      });
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.corrupt);
      expect(view.stage, LiveMultiSourceStage.degraded,
          reason: 'the user asked for more and got the old list — the one shape that must be explained');
      // The wrapper chooses this sentence by comparing the seam's diagnostic to its own constant
      // (`live_multi_source.dart:179`), so the contract that breaks when either side is reworded is the pair of
      // production constants — pinning that pair is what the claim in the library comment actually needs.
      expect(view.message, liveCatalogOversizedMessage,
          reason: 'the branch returns the sentence constant, not a copy of it kept in the test');
      expect(view.message, isNot(LiveCatalogStore.oversizedDocumentMessage),
          reason: 'the seam diagnostic is a log string; the pane never shows it, so the two must stay different '
              'strings or the comparison at live_multi_source.dart:179 stops meaning anything');
      expect(liveCatalogOversizedMessage,
          'فهرست ذخیره‌شدهٔ شبکه‌ها بزرگ‌تر از حد مجاز است و خوانده نشد؛ فهرست پیش‌فرض نمایش داده می‌شود',
          reason: 'and this is the sentence the user reads, frozen here rather than derived from the code that '
              'prints it');
      expect(view.disclosed, isTrue);
      expect(_sameRows(view.rows, built), isTrue);
      expect(prefs.getString(LiveCatalogStore.storageKey), text,
          reason: 'rule 2 again: the oversized bytes are reported, not cleared');
      expect(store.saves, 0);
      expect(store.clears, 0);
    });

    test('a read that throws yields today\'s list and no invented verdict', () async {
      // No branch above covers this one: a throwing `load()` reaches no status at all, and the screen's ordinary
      // error path would replace the whole pane — which is the empty screen D3 forbids.
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs)..throwOnLoad = true;
      final List<LiveTvChannel> built = _builtRows();

      LiveMultiSourceView? read;
      expect(() => read = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      ), returnsNormally, reason: 'the exception must stop here, not reach the widget');
      final LiveMultiSourceView view = read!;
      expect(view.stage, LiveMultiSourceStage.degraded);
      expect(view.status, isNull, reason: 'the seam answered nothing, so the wrapper invents nothing');
      expect(view.message, liveMultiSourceUnavailableMessage);
      expect(_sameRows(view.rows, built), isTrue);
      expect(store.loads, 1);
      expect(prefs.getKeys(), isEmpty, reason: 'a failed read leaves no trace in storage either');
    });

    test('the disclosure text carries no stored content', () async {
      // A catalog holds the user's playlist addresses, and the seam's own refusal sentences can quote what they
      // were parsing — `live_catalog_codec.dart:477` puts the rejected timestamp text into its message. The
      // wrapper substitutes a fixed Persian sentence instead of forwarding that, which is what keeps the same
      // text out of a screenshot and a support log, so this case plants a marker in the field the codec echoes.
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey:
            '{"schemaVersion":1,"playlists":[{"playlistId":"p1","name":"ن","sourceType":"remoteUrl",'
            '"locationRef":"https://cdn.example/token=SECRETVALUE.m3u8","createdAt":"2026-01-01SECRETVALUE",'
            '"enabled":true}]}',
      });
      final _RecordingStore store = _RecordingStore(prefs);

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: _builtRows(),
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.corrupt,
          reason: 'setup: this document is one the codec refuses');
      expect(store.load().message, contains('SECRETVALUE'),
          reason: 'setup: the seam does quote the text it failed on, so the substitution below has to happen');
      expect(view.stage, LiveMultiSourceStage.degraded);
      expect(view.message, isNotNull);
      expect(view.message, isNot(contains('SECRETVALUE')));
      expect(view.message, isNot(contains('cdn.example')));
    });
  });

  group('D2: the composed view never reaches the user document', () {
    test('a join that changes the list leaves the seam untouched and unmutated', () async {
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(_meaningfulStoredState());
      final String storedBefore = prefs.getString(LiveCatalogStore.storageKey)!;
      final LiveCatalogStoreOutcome before = store.load();
      expect(before.isUsable, isTrue, reason: 'setup: a readable document');
      final String encodedBefore = LiveCatalogMigration.encode(before.state!);
      store.saves = 0;
      store.clears = 0;
      final List<LiveTvChannel> built = _builtRows();
      expect(built, isNotEmpty, reason: 'setup: a non-empty list makes "never emptied" assertable');

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );
      expect(_sameRows(view.rows, built), isFalse,
          reason: 'setup: the join really did produce something new, so the checks below have a subject');

      expect(store.saves, 0, reason: 'a view is read-only: the wrapper may not persist what it rendered');
      expect(store.clears, 0, reason: 'and it may not erase what it read');
      expect(prefs.getString(LiveCatalogStore.storageKey), storedBefore,
          reason: 'the stored document is byte-identical after a join');

      final LiveCatalogStoreOutcome after = store.load();
      expect(LiveCatalogMigration.encode(after.state!), encodedBefore,
          reason: 'the state object handed to the composer is not mutated, so the next real save '
              'writes what was already there');
      expect(encodedBefore, isNot(contains(LiveSourceComposer.builtInPlaylistId)),
          reason: 'setup: this fixture document has no built-in playlist record of its own, so any hit below is a leak');

      // The user's next ordinary save goes through the same seam with the same state. Proving the ephemeral
      // built-in record stays out of it is the actual D2 requirement — a wrapper that persisted the composed
      // view would show up here as a `builtin:live` playlist in the document.
      final LiveCatalogStoreOutcome write = await store.save(after.state!);
      expect(write.status, LiveCatalogStoreStatus.saved);
      expect(prefs.getString(LiveCatalogStore.storageKey),
          isNot(contains(LiveSourceComposer.builtInPlaylistId)));
    });

    test('the wrapper never mutates the caller\'s own list', () async {
      // G7: the screen keeps `_built` for the next join, so a wrapper that sorted or appended in place would
      // corrupt the list it is supposed to fall back to, and the second refresh would compound the first.
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(_meaningfulStoredState());
      final List<LiveTvChannel> built = _builtRows();
      final List<LiveTvChannel> instances = List<LiveTvChannel>.of(built);
      final List<Map<String, Object?>> shapesBefore = _shapes(built);

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(_shapes(built), shapesBefore, reason: 'the caller\'s list still holds its own rows in order');
      expect(built.length, instances.length);
      for (int index = 0; index < instances.length; index += 1) {
        expect(identical(built[index], instances[index]), isTrue,
            reason: 'index $index still holds the row the caller handed in');
      }
      expect(identical(view.rows, built), isFalse,
          reason: 'the joined list is a new list, not the caller\'s own under another name');
    });

    test('joining twice from the same base list gives the same rows', () async {
      // The property that makes `_onSettingsChanged` safe: re-applying the join re-derives it from the untouched
      // network list, so a toggle cannot grow the list or duplicate a minted row.
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(_meaningfulStoredState());
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView first = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );
      final LiveMultiSourceView second = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(_shapes(second.rows), _shapes(first.rows));
      expect(second.rows.length, first.rows.length);
    });
  });

  group('D4: only the Iranian pane reads a catalog', () {
    test('a non-IR country with the flag on reads nothing and changes nothing', () async {
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(_meaningfulStoredState());
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'GB',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.stage, LiveMultiSourceStage.off);
      expect(store.loads, 0, reason: 'the pane the user is looking at has no stored catalog to join');
      expect(_sameRows(view.rows, built), isTrue);
      expect(view.message, isNull);
    });

    test('the gate folds case, so a host code spelled either way still joins', () async {
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      await store.save(_meaningfulStoredState());
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'ir',
        enabled: true,
        built: built,
        store: store,
      );

      expect(store.loads, 1, reason: 'a spelled-differently match is still a match');
      expect(view.stage, LiveMultiSourceStage.joined);
      expect(_sameRows(view.rows, built), isFalse);
    });
  });

  group('F-b: the view counts what the join withheld', () {
    // The wrapper is the only production reader of the composer's issue list, and `sole-credential-url` is the
    // fixture case whose row vanishes entirely (`live_source_composer.dart:359-361`): the member stays in the
    // document, the address stays withheld, and the only thing a build may tell the user is how many. These
    // tests pin the count's existence, its digit convention, and — harder than either — that nothing else
    // travels with it.
    //
    // `frozenCredentialNote` is the sentence itself, written here rather than read from
    // [liveMultiSourceCredentialNote]: the derived assertions below (`view.credentialNote ==
    // liveMultiSourceCredentialNote(1)`) pin the plumbing and would follow any rewording silently, which is
    // exactly the gap the independent review of `c798b59..74d5e17` recorded as F-1. These bytes say *addresses*,
    // one per source record, because that is the unit the composer withholds (`live_source_composer.dart:407-415`
    // emits per URL, while `_rowFor:359-361` drops a row only when nothing is left).
    const String frozenCredentialNote =
        '۱ نشانی از فهرست ذخیره‌شده به‌دلیل داشتن نشان ورود استفاده نشد؛ '
        'شبکه‌ای که نشانی سالم دیگری نداشت در این فهرست نیست';

    test('the credential sentence counts addresses, not channels', () {
      expect(liveMultiSourceCredentialNote(1), frozenCredentialNote,
          reason: 'the words are frozen here, not derived from the function that prints them');
      expect(liveMultiSourceCredentialNote(1), contains('نشانی'),
          reason: 'the unit the composer withholds is an address, and the sentence must name it');
      expect(liveMultiSourceCredentialNote(1), isNot(contains('شبکه از فهرست')),
          reason: 'the old wording reported one withheld address as one missing channel, which a merged row '
              'contradicts');
    });

    test('a sole credential-bearing channel is counted, never described', () async {
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: jsonEncode(_case('sole-credential-url')['document']),
      });
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.ok, reason: 'setup: the document is a readable one');
      expect(view.stage, LiveMultiSourceStage.joined);
      expect(_sameRows(view.rows, built), isTrue,
          reason: 'the channel whose only address was refused is not on the pane');
      expect(view.rows.map((LiveTvChannel row) => row.name), isNot(contains('BBC Persian')),
          reason: 'setup: the withheld row is genuinely gone, so the count below has a subject');
      expect(view.credentialRefusals, 1,
          reason: 'one source was withheld, and a count is the only thing that travels');
      expect(view.credentialNote, liveMultiSourceCredentialNote(1),
          reason: 'the pane renders the fixed sentence, not an ad-hoc one');
      expect(view.credentialNote, frozenCredentialNote,
          reason: 'and this case is the one where the sentence is literally true — the channel did vanish');
      expect(view.message, isNull,
          reason: 'the join worked, so the degraded sentence would be untrue');
      expect(view.disclosed, isFalse,
          reason: '`disclosed` means degraded; the credential line is a separate surface');
    });

    test('a merged row keeps its channel and still costs an address', () async {
      // F-1's shape, and the reason the sentence may not say "channel": in `sensitive-merged-url` the stored
      // address is withheld from a row the built-in half already fills, so every channel the pane showed before
      // is still there (`rowCount: 3`, `_sameRows` below) while the composer withheld one address. A count
      // derived from dropped rows would read zero here and hide a real refusal; a sentence about vanished
      // channels would report a channel that did not vanish. Both wrong answers are pinned by this case.
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: jsonEncode(_case('sensitive-merged-url')['document']),
      });
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.ok, reason: 'setup: the document is a readable one');
      expect(view.stage, LiveMultiSourceStage.joined);
      expect(view.rows.length, built.length,
          reason: 'setup: no channel disappeared, so the visible list is the length it always was');
      expect(_sameRows(view.rows, built), isTrue,
          reason: 'and it is the same list row for row, not a shorter one that happens to match in length');
      // Task #64: the row the withheld address was meant for, named from the document rather than hardcoded.
      // `_sameRows` above already proves the whole list survived, so this says *which* channel survived and with
      // what, and the load count is the only line here that separates a real merge from a no-op join — a refused
      // address leaves `rows` equal to `built` either way, which is the weak half the §35 acceptance named.
      final String mergedName = _object(
        _list(_object(_case('sensitive-merged-url')['document'])['members']).firstWhere(
          (Object? value) => _object(value)['playlistId'] == 'builtin:live',
        ),
      )['displayName']! as String;
      expect(
        view.rows.firstWhere((LiveTvChannel row) => row.name == mergedName).streams,
        built.firstWhere((LiveTvChannel row) => row.name == mergedName).streams,
        reason: '"$mergedName" kept its clean built-in address, so the credential-bearing one was dropped from a '
            'row the composer actually composed',
      );
      expect(store.loads, greaterThan(0),
          reason: 'the read-through opened the stored document, without which the case cannot tell a merge from a no-op');
      expect(view.credentialRefusals, 1,
          reason: 'yet one address was withheld, and that is what the line must count');
      expect(view.credentialNote, isNotNull,
          reason: 'a withheld address is disclosed even when no channel was lost');
      expect(view.credentialNote, frozenCredentialNote,
          reason: 'the same frozen sentence, naming the address rather than a channel');
      expect(view.message, isNull,
          reason: 'the join worked, so the degraded sentence would be untrue');
    });

    test('the credential line carries a count and no document text', () async {
      // The same four prohibitions the degraded disclosure is pinned against, applied to the second surface:
      // no credential value, no query-key name, no host, no channel name. A count is the whole payload.
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: jsonEncode(_case('sole-credential-url')['document']),
      });
      final _RecordingStore store = _RecordingStore(prefs);

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: _builtRows(),
        store: store,
      );

      final String note = view.credentialNote!;
      for (final String forbidden in <String>[
        'SECRETVALUE',
        'token',
        'cdn.example',
        'stream.example',
        'user-a',
        'BBC Persian',
      ]) {
        expect(note, isNot(contains(forbidden)),
            reason: 'the count line may not carry "$forbidden" from the document');
      }
      expect(note, contains(faDigits(1)),
          reason: 'the count uses the pane\'s own digit convention, never a raw Latin digit');
    });

    test('a fold gap is measured, not refused, and is not counted as a credential', () async {
      // The discriminating form of "the count is not any issue": the caller's list carries the fixture's
      // `(720p)` row exactly as `fold-gap-diagnostic` composes it (`rows.builtIn` + `rows.foldGap`), so the
      // composer measures one real `builtinFoldGap` issue here, and the test asserts the credential count
      // still reads zero. With only the three clean built-in rows the composer measures nothing, and this
      // test would pass for the wrong reason — the first mutation run proved exactly that.
      final SharedPreferences prefs = await _open();
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = <LiveTvChannel>[..._builtRows(), ..._foldGapRows()];

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.stage, LiveMultiSourceStage.joined);
      expect(view.rows.length, built.length,
          reason: 'setup: the fold-gap row is still on the pane, so nothing was withheld');
      expect(view.credentialRefusals, 0,
          reason: 'a measured fold gap is not a withheld address');
      expect(view.credentialNote, isNull,
          reason: 'and a measurement is not something the pane owes the user');
    });

    test('a source the document kept in a secret reference costs no address', () async {
      // In the tenth fixture case the stored address is clean: the composer dropped the whole *source* because it
      // carries `streamSecretRef`, which is a different code and a different fact. `test/live_source_composer_test.dart`
      // pins that emission (one `credentialSourceExcluded`, no refusal issue); what is pinned here is the half only
      // the wrapper can see — the count filters on the refusal code alone, so an address the document never disclosed
      // leaves the pane silent. Mutating the filter to `issues.length` reddens this test while the two cases above it
      // would still pass, which is exactly the inflation F-b must not produce.
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: jsonEncode(_case('sole-secret-ref-source')['document']),
      });
      final _RecordingStore store = _RecordingStore(prefs);
      final List<LiveTvChannel> built = _builtRows();

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: built,
        store: store,
      );

      expect(view.status, LiveCatalogStoreStatus.ok, reason: 'setup: the document is a readable one');
      expect(view.stage, LiveMultiSourceStage.joined);
      expect(store.loads, greaterThan(0), reason: 'setup: the join ran, so a zero here is a measured zero');
      expect(view.rows.map((LiveTvChannel row) => row.name), isNot(contains('BBC Persian')),
          reason: 'the secret-backed source really is absent, so this is not a case of nothing having happened');
      expect(view.credentialRefusals, 0,
          reason: 'an exclusion is not a withheld address, so the count stays zero');
      expect(view.credentialNote, isNull,
          reason: 'and zero is never rendered: the user is owed no line about addresses');
    });

    test('a degraded read reports no credential count', () async {
      // On every degraded path the composer never ran, so inventing a count there would report evidence the
      // wrapper does not have — the same rule the `status` passthrough already follows.
      const String raw = '{oops';
      final SharedPreferences prefs = await _open(<String, Object>{
        LiveCatalogStore.storageKey: raw,
      });
      final _RecordingStore store = _RecordingStore(prefs);

      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: 'IR',
        enabled: true,
        built: _builtRows(),
        store: store,
      );

      expect(view.stage, LiveMultiSourceStage.degraded);
      expect(view.credentialRefusals, 0, reason: 'no composer pass, no count');
      expect(view.credentialNote, isNull);
      expect(view.message, liveMultiSourceUnavailableMessage);
    });
  });

  group('every pinned document leaves the built-in rows intact', () {
    test('no storable case drops, empties, or hides a row the user already had', () async {
      // The sweep is D3 stated as an invariant over the whole fixture rather than over the two cases that were
      // convenient: for every document the seam can read, the joined list still holds each built-in row, by
      // name. It is also the reachable form of the wrapper's last guard, which no single case can trigger.
      final List<LiveTvChannel> built = _builtRows();
      expect(built, isNotEmpty, reason: 'setup: the fixture rows the three other ports join');

      for (final Object? rawCase in _list(_fixture['cases'])) {
        final Map<String, Object?> caseJson = _object(rawCase);
        final Object? document = caseJson['document'];
        if (document == null) continue; // `absent-document` is covered by the absent test above.
        final String id = caseJson['id']! as String;
        final SharedPreferences prefs = await _open(<String, Object>{
          LiveCatalogStore.storageKey: jsonEncode(document),
        });
        final _RecordingStore store = _RecordingStore(prefs);

        final LiveMultiSourceView view = readLiveMultiSource(
          countryCode: 'IR',
          enabled: true,
          built: built,
          store: store,
        );

        expect(view.status, LiveCatalogStoreStatus.ok, reason: '$id: a fixture document is a readable one');
        expect(view.stage, LiveMultiSourceStage.joined, reason: '$id: a readable document is never a degradation');
        expect(view.message, isNull, reason: '$id: nothing went wrong');
        expect(view.rows, isNotEmpty, reason: '$id: a join may not empty the pane');
        expect(view.rows.length, greaterThanOrEqualTo(built.length),
            reason: '$id: rows may be added by a catalog, never removed by it');
        expect(view.rows.map((LiveTvChannel row) => row.name),
            containsAll(<String>[for (final LiveTvChannel row in built) row.name]),
            reason: '$id: every built-in row is still on screen');
        expect(store.saves, 0, reason: '$id: reading and joining never writes');
        expect(store.clears, 0, reason: '$id: reading and joining never erases');
      }
    });
  });
}

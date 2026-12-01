import 'dart:convert';
import 'dart:io';

import 'package:ccloud/core/live_catalog_store.dart';
import 'package:ccloud/core/live_contracts.dart';
import 'package:ccloud/core/live_source_composer.dart';
import 'package:ccloud/core/models.dart' show LiveTvChannel;
import 'package:ccloud/core/playlist_parser.dart';
import 'package:ccloud/core/source_registry.dart';
import 'package:ccloud/core/unified_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Task B4-3 slice S1: the Dart half of the behaviour-neutral live row composer.
//
// `Sources/Core/LiveSourceComposer.swift`, `webos_app/app/js/live_source_composer.js` and this port's
// `lib/core/live_source_composer.dart` all read the same bytes from
// `Tests/fixtures/live-composer/composer_cases.json`, so a value pinned here is pinned on three platforms at
// once and cannot drift into three different behaviours. What the suites are for is not the merge — it is the
// claim that S1 changes nothing: with an absent, empty, or unreadable document the composed row list is today's
// row list. S2 owns the call sites; nothing in the shipping app imports the composer yet.
//
// `LiveTvChannel` has no `==` (identity equality only, `models.dart:356`), so every row comparison here goes
// through `_shape`, which reads the six persisted fields. That is deliberate rather than incidental: an
// identity check would pass on a composer that returned the caller's objects without looking at them, and a
// `name`-only comparison would pass on a composer that rewrote a row's stream list.
//
// Falsifiability, per assertion group, because a green suite that cannot fail proves nothing:
//
//  * the surface group goes red if either built-in identity literal drifts from the fixture, or the issue-code
//    words change, or `composeLiveRows(built, null)` stops being a total function on an empty input;
//  * a case's `rowCount`/`names` go red if the composer appends instead of merging, re-sorts the built-in
//    prefix, or mints a row for a channel with no playable address;
//  * `rowStreams` goes red if an anchored row is rebuilt instead of extended, if the association's member order
//    is ignored, or if the canonicalized address replaces the provider's text;
//  * `rowCountry`/`rowLanguages`/`rowGeoBlocked` go red if a minted row inherits a claim the catalog does not
//    state — `isGeoBlocked: true` for a catalog row, or `country: null` rendered as absent;
//  * `mintedNanoid` goes red if a new row is keyed on a member id or a random value instead of the logical
//    channel id, which is the key favourites and the player's `stringId` use;
//  * the secret scan goes red if a credential-bearing catalog address is copied into a row *or into the
//    sentence that refuses it*, and it runs on every case rather than only the refusal case;
//  * the built-in id loop goes red if a "merge" replaces an existing row, because the survivor would arrive
//    under the catalog's logical id instead of `irib1`;
//  * `issueCounts` goes red if the fold-gap diagnostic is dropped, if it is emitted per member instead of per
//    row, if a refused credential stops being reported, or if any new code appears;
//  * `issueMessages` goes red on a Dart-only rewording of either sentence, and `issueLines` on a port that
//    starts blaming a line number a composed row does not have; both are pinned per code, and the three
//    fixture maps are asserted to carry the same key set so a pin under a misspelled code cannot sit unread;
//  * the input-order block goes red if the composer sorts, truncates, or swaps the caller's own list, which a
//    shape comparison alone would survive;
//  * the symmetric neutrality check goes red in both directions: a `neutral` case whose rows change, and a
//    non-`neutral` case whose rows do not — the second is what catches a fixture whose document quietly stopped
//    meaning anything;
//  * `unifiedMemberCount` goes red if the association or the logical-id map is renamed, since it reads the
//    decoded document through `buildUnifiedChannels` and not through the composer;
//  * the seam group goes red if a refused load ever hands a caller a state, if reading writes, or if a seeded
//    empty state stops composing to the same list.
const String _fixturePath = '../Tests/fixtures/live-composer/composer_cases.json';

/// One row as the six fields the host type carries, in a fixed key order.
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

List<String> _strings(Object? value) =>
    <String>[for (final Object? item in value! as List<Object?>) item! as String];

Map<String, Object?> _object(Object? value) => value! as Map<String, Object?>;

List<Object?> _list(Object? value) => value! as List<Object?>;

/// A `{name: [...]}` expectation object, or empty when the fixture omits the key.
Map<String, List<String>> _stringsByName(Object? value) {
  final Map<String, List<String>> out = <String, List<String>>{};
  if (value is Map<Object?, Object?>) {
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      out[entry.key! as String] = _strings(entry.value);
    }
  }
  return out;
}

Map<String, String> _stringByName(Object? value) {
  final Map<String, String> out = <String, String>{};
  if (value is Map<Object?, Object?>) {
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      out[entry.key! as String] = entry.value! as String;
    }
  }
  return out;
}

Map<String, bool> _flagsByName(Object? value) {
  final Map<String, bool> out = <String, bool>{};
  if (value is Map<Object?, Object?>) {
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      out[entry.key! as String] = entry.value! as bool;
    }
  }
  return out;
}

Map<String, int> _countsByName(Object? value) {
  final Map<String, int> out = <String, int>{};
  if (value is Map<Object?, Object?>) {
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      out[entry.key! as String] = entry.value! as int;
    }
  }
  return out;
}

Map<String, int> _codeCounts(List<CatalogIssue> issues) {
  final Map<String, int> out = <String, int>{};
  for (final CatalogIssue issue in issues) {
    out[issue.code] = (out[issue.code] ?? 0) + 1;
  }
  return out;
}

/// The code keys of a per-issue expectation map, sorted.
///
/// Comparing sorted key sets is what stops a pin written under a misspelled code from sitting in the fixture
/// unread: an entry nobody looks up cannot fail a suite, so the shape of the three maps is asserted directly.
List<String> _pinCodes(Object? value) {
  if (value is! Map<Object?, Object?>) return <String>[];
  return <String>[for (final MapEntry<Object?, Object?> entry in value.entries) entry.key! as String]..sort();
}

final Map<String, Object?> _fixture =
    jsonDecode(File(_fixturePath).readAsStringSync(encoding: utf8))
        as Map<String, Object?>;

/// Rows for a case, from the named groups in the fixture's `rows` object.
///
/// Built by hand rather than through `LiveTvChannel.fromJson`, because that factory reads the *network* shape
/// (`sources.streams`) while this fixture documents the runtime row shape. Reusing the factory would make a
/// wire-format change look like a composer change.
List<LiveTvChannel> _rows(List<Object?> groupNames) {
  final Map<String, Object?> groups = _object(_fixture['rows']);
  final List<LiveTvChannel> out = <LiveTvChannel>[];
  for (final Object? groupName in groupNames) {
    for (final Object? rowJson in _list(groups[groupName! as String])) {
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
  }
  return out;
}

/// The synthetic token the fixture plants in one catalog address. It appears in no legitimate row text, so
/// finding it anywhere in an output list is a leak rather than a formatting difference.
const String _secretMarker = 'SECRETVALUE';

/// True when the fixture's synthetic credential probe reaches *any* output of the composer.
///
/// Both halves have to be scanned: an address can survive the join inside a row, and it can survive inside the
/// sentence that explains why it was dropped. The refusal message is written without address text on purpose
/// (`lib/core/live_source_composer.dart:410-413`), and this is the assertion that keeps it that way. Scanning
/// the rendered shape rather than `streams` alone also catches a leak that moved into `name` or `nanoid`.
bool _carriesSecret(List<LiveTvChannel> rows, List<CatalogIssue> issues) {
  final List<String> haystack = <String>[
    ..._shapes(rows).map((Map<String, Object?> shape) => jsonEncode(shape)),
    ...issues.map((CatalogIssue issue) => '${issue.code} ${issue.message}'),
  ];
  return haystack.any((String text) => text.contains(_secretMarker));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('shared fixture surface', () {
    test('the contract file is present and readable', () {
      // Loud, not skipped: a missing fixture would otherwise let every case below vanish while the suite still
      // reported green.
      expect(File(_fixturePath).existsSync(), isTrue, reason: '$_fixturePath must exist for this suite to mean anything');
    });

    test('the fixture and this port name the built-in identity identically', () {
      expect(_fixture['builtInPlaylistId'], LiveSourceComposer.builtInPlaylistId);
      expect(
        _fixture['builtInProviderNamespace'],
        LiveSourceComposer.builtInProviderNamespace,
        reason: 'the adapter call site uses these two literals, so a drift here would silently un-anchor every row',
      );
    });

    test('the issue codes are the words the fixture counts', () {
      expect(LiveComposerIssueCode.secretRefusal, 'secretStorageUnavailable');
      expect(LiveComposerIssueCode.foldGap, 'builtinFoldGap');
      expect(LiveComposerIssueCode.credentialExcluded, 'credentialSourceExcluded',
          reason: 'three ports count this literal by name, so no port may rename it alone');
    });

    test('the pinned entry point is total on an empty built-in list', () {
      expect(composeLiveRows(<LiveTvChannel>[], null), isEmpty);
      expect(composeLiveRows(<LiveTvChannel>[], const LiveCatalogState()), isEmpty);
    });
  });

  final List<Object?> cases = _list(_fixture['cases']);

  group('shared composer cases', () {
    test('the fixture carries exactly eleven cases', () {
      expect(cases.length, 11, reason: 'this suite and the other two ports read one file, so its size is a contract');
    });

    for (final Object? rawCase in cases) {
      final Map<String, Object?> caseJson = _object(rawCase);
      final String id = caseJson['id']! as String;
      final Map<String, Object?> expectJson = _object(caseJson['expect']);
      final List<LiveTvChannel> built = _rows(_list(caseJson['rows']));
      final Map<String, Object?>? document = caseJson['document'] is Map<Object?, Object?>
          ? _object(caseJson['document'])
          : null;
      final String? rawDocument = caseJson['rawDocument'] is String ? caseJson['rawDocument']! as String : null;

      test(id, () {
        // Three ways to reach "no usable document": a real object, an explicit JSON null, or raw bytes the seam
        // refuses. Exactly one form must be present, or a fixture typo would quietly downgrade a merge case
        // into a no-op case while every expectation below still matched. `containsKey` matters: an absent
        // `document` key reads back as `null` in Dart, so testing only the value would count the raw-bytes case
        // as two forms and the assertion would be red for the wrong reason.
        final bool hasDocumentKey = caseJson.containsKey('document');
        final int forms = <bool>[
              hasDocumentKey && document != null,
              hasDocumentKey && document == null,
              rawDocument != null,
            ].where((bool value) => value)
            .length;
        expect(forms, 1, reason: '$id: states exactly one document form — an object, a null, or raw text');

        LiveCatalogState? state;
        if (document != null) {
          final String text = jsonEncode(document);
          state = LiveCatalogMigration.migrate(text);
          // Pinned against the codec's own output: a mistyped collection key would decode to an empty state and
          // every merge assertion below would pass for the wrong reason.
          expect(state.playlists.length, _list(document['playlists'] ?? <Object?>[]).length,
              reason: '$id: every fixture playlist survived the codec');
          expect(state.members.length, _list(document['members'] ?? <Object?>[]).length,
              reason: '$id: every fixture member survived the codec');
          expect(state.sources.length, _list(document['sources'] ?? <Object?>[]).length,
              reason: '$id: every fixture source survived the codec');
        } else if (rawDocument != null) {
          expect(() => LiveCatalogMigration.migrate(rawDocument), throwsFormatException,
              reason: '$id: the raw fixture document must be undecodable by this build');
          expect(expectJson['neutral'], isTrue, reason: '$id: refused bytes are pinned as a neutrality case');
        }

        // Copied before the call, because `built` is the caller's own list and the composer's no-document path
        // hands that very list back. Without this record there is no way to tell an untouched input from one the
        // composer reordered and then re-derived.
        final List<LiveTvChannel> inputInstances = List<LiveTvChannel>.of(built);
        final ComposedLiveRows composed = composeLiveRowsWithIssues(built, state);
        final List<String> expectedNames = _strings(expectJson['names']);

        expect(composed.rows.length, expectJson['rowCount'],
            reason: '$id: the composer returns exactly the expected number of rows');
        expect(composed.rows.map((LiveTvChannel row) => row.name).toList(), expectedNames,
            reason: '$id: the rows come back in the expected order');

        final Map<String, List<String>> expectedStreams = _stringsByName(expectJson['rowStreams']);
        final Map<String, String> expectedCountries = _stringByName(expectJson['rowCountry']);
        final Map<String, List<String>> expectedLanguages = _stringsByName(expectJson['rowLanguages']);
        final Map<String, bool> expectedGeo = _flagsByName(expectJson['rowGeoBlocked']);
        final Map<String, String> expectedMinted = _stringByName(expectJson['mintedNanoid']);
        for (final String name in expectedNames) {
          final LiveTvChannel row = composed.rows.firstWhere(
            (LiveTvChannel candidate) => candidate.name == name,
            orElse: () => throw StateError('$id: no composed row named $name'),
          );
          expect(row.streams, expectedStreams[name], reason: '$id: $name carries exactly its expected addresses');
          expect(row.country, expectedCountries[name], reason: '$id: $name carries the expected country');
          expect(row.languages, expectedLanguages[name], reason: '$id: $name carries the expected languages');
          expect(row.isGeoBlocked, expectedGeo[name], reason: '$id: $name carries the expected geo-block');
          if (expectedMinted.containsKey(name)) {
            expect(row.nanoid, expectedMinted[name],
                reason: '$id: $name is identified by the catalog logical channel id');
          }
        }

        // The one security property this file owns outright, on every case rather than only the refusal case.
        expect(_carriesSecret(composed.rows, composed.issues), isFalse,
            reason: '$id: no credential-bearing text reaches a composed row or an issue message');

        // A built-in row keeps its own identity through the join, because `stringId` and the favourites document
        // key on it. This is what catches a composer that "merges" by replacing the row.
        for (final LiveTvChannel input in built) {
          expect(
            composed.rows.firstWhere((LiveTvChannel row) => row.name == input.name).nanoid,
            input.nanoid,
            reason: '$id: ${input.name} keeps its built-in row id',
          );
        }

        final Map<String, int> codes = _codeCounts(composed.issues);
        final Map<String, int> expectedIssues = _countsByName(expectJson['issueCounts']);
        int expectedTotal = 0;
        for (final MapEntry<String, int> entry in expectedIssues.entries) {
          expectedTotal += entry.value;
          expect(codes[entry.key], entry.value,
              reason: '$id: exactly ${entry.value} ${entry.key} issue(s) reported');
        }
        expect(composed.issues.length, expectedTotal,
            reason: '$id: the composer reports no issue codes the fixture did not name');

        // The sentence and the line are contract, not prose. `issueMessages` holds a byte-for-byte copy of the
        // literal this port ships, so a rewording that leaves the counts alone goes red here rather than
        // reaching a support log with three different wordings for one condition.
        final Map<String, String> expectedMessages = _stringByName(expectJson['issueMessages']);
        final Map<Object?, Object?> expectedLines = expectJson['issueLines'] is Map<Object?, Object?>
            ? expectJson['issueLines']! as Map<Object?, Object?>
            : <Object?, Object?>{};
        final List<String> pinnedCodes = _pinCodes(expectJson['issueCounts']);
        expect(_pinCodes(expectJson['issueMessages']), pinnedCodes,
            reason: '$id: issueMessages pins exactly the codes issueCounts names');
        expect(_pinCodes(expectJson['issueLines']), pinnedCodes,
            reason: '$id: issueLines pins exactly the codes issueCounts names');
        for (final CatalogIssue issue in composed.issues) {
          expect(expectedMessages.containsKey(issue.code), isTrue,
              reason: '$id: no message pin for ${issue.code}');
          expect(issue.message, expectedMessages[issue.code],
              reason: '$id: ${issue.code} states the shared sentence rather than a Dart-only rewording');
          expect(expectedLines.containsKey(issue.code), isTrue,
              reason: '$id: no line pin for ${issue.code}');
          expect(issue.line, expectedLines[issue.code],
              reason: '$id: ${issue.code} carries the line the fixture says it has');
        }

        // Neutrality pinned both ways: a flagged case must be unchanged, an unflagged case must have changed.
        final bool wantsNeutral = expectJson['neutral'] == true;
        final bool isNeutralOutput = _sameRows(composed.rows, built);
        if (wantsNeutral) {
          expect(isNeutralOutput, isTrue,
              reason: "$id: neutrality — the rows are the caller's own rows, element for element");
        } else {
          expect(isNeutralOutput, isFalse,
              reason: '$id: this case is not flagged neutral, so its rows must differ from its input');
        }

        expect(_shapes(built), _shapes(_rows(_list(caseJson['rows']))),
            reason: "$id: composing never mutates the caller's list");
        // The same rule in its explicit form. The check above compares shapes, so it survives a composer that
        // replaced a row with an indistinguishable one; `identical` does not, and length-plus-order survives
        // nothing at all. Minimal mutation that turns this red: sorting `rows` in place on the composer's
        // nil-state path instead of returning it untouched.
        expect(built.length, inputInstances.length, reason: "$id: the caller's list keeps its length");
        for (int index = 0; index < inputInstances.length; index += 1) {
          expect(identical(built[index], inputInstances[index]), isTrue,
              reason: '$id: index $index still holds the row the caller handed in');
        }
        expect(_shapes(composeLiveRows(built, state)), _shapes(composed.rows),
            reason: '$id: the same inputs compose to the same rows, so a refresh cannot shuffle the list');

        if (caseJson.containsKey('unifiedMemberCount')) {
          expect(state, isNotNull, reason: '$id: a unified-member pin needs a document');
          final Map<String, Object?> pin = _object(caseJson['unifiedMemberCount']);
          final String member = pin['channelOfMember']! as String;
          final LogicalChannel channel = buildUnifiedChannels(state!).firstWhere(
            (LogicalChannel candidate) => candidate.memberIds.contains(member),
          );
          expect(channel.memberIds.length, pin['count'],
              reason: '$id: the unified layer holds ${pin['count']} members for that channel');
        }
      });
    }

    test('a secret-reference drop is recorded under its own code, never as a refusal', () {
      // The sweep above pins `credentialSourceExcluded: 1` for this case and its total-length check makes that
      // count exact, so what is pinned *here* is the other half of the rule: the exclusion must not also read as
      // a refusal. `_contributedUrls` drops a source carrying `streamSecretRef` before the sensitive-URL branch can
      // see it (`lib/core/live_source_composer.dart:396-402`), so the address was never in the document to be
      // withheld, and the disclosure sentence would claim a concealment that did not happen. The filter below is
      // the one `live_multi_source.dart` counts with, applied to the same issue list; the sibling test in
      // `test/live_multi_source_test.dart` pins the resulting count at the wrapper.
      final Map<String, Object?> excludedCase = cases
          .map((Object? value) => _object(value))
          .firstWhere((Map<String, Object?> value) => value['id'] == 'sole-secret-ref-source');
      final List<LiveTvChannel> built = _rows(_list(excludedCase['rows']));
      final LiveCatalogState state = LiveCatalogMigration.migrate(jsonEncode(_object(excludedCase['document'])));
      final ComposedLiveRows composed = composeLiveRowsWithIssues(built, state);
      final Map<String, int> codes = _codeCounts(composed.issues);
      expect(codes[LiveComposerIssueCode.credentialExcluded], 1,
          reason: 'the dropped source leaves exactly one exclusion behind');
      expect(codes.containsKey(LiveComposerIssueCode.secretRefusal), isFalse,
          reason: 'and no refusal issue, so a count filtered on the refusal code reads zero for this case');
    });
  });

  group('a rendition document cannot carry a reference into the composed rows', () {
    test('both the minted and the anchored path return only the playlist addresses', () {
      // NB-1 (task #133), the Dart half of the seam the Swift block pins in `Tests/live-foundation/main.swift`.
      // The document is not bytes hand-edited for this test: the shared subtitle-renditions fixture goes through
      // the real parser and the real registry, so a sentinel URI would reach the composer exactly the way a stored
      // playlist would — as a `ChannelSourceRecord.streamUrl`. The playlist record is a precondition, not
      // decoration: `buildUnifiedChannels` drops a member whose playlist is absent or disabled
      // (`lib/core/unified_catalog.dart`), so a state with no record composes to nothing and every line below
      // would pass vacuously.
      final PlaylistParseResult parsed = parsePlaylist(
        playlistId: 'playlist:renditions',
        text: File('../Tests/fixtures/multi-source/subtitle-renditions.m3u')
            .readAsStringSync(encoding: utf8),
      );
      final SourceRegistryResult registered = registerParsedPlaylist(
        parsed: parsed,
        playlistId: 'playlist:renditions',
        providerNamespace: 'fixture:provider',
      );
      final LiveCatalogState renditionState = LiveCatalogState(
        playlists: <PlaylistRecord>[
          PlaylistRecord(
            playlistId: 'playlist:renditions',
            name: 'playlist:renditions',
            sourceType: PlaylistSourceType.remoteUrl,
            locationRef: 'https://cdn.example/playlist-renditions.m3u',
            enabled: true,
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        ],
        members: registered.members,
        sources: registered.sources,
      );

      const List<String> sentinels = <String>[
        'qsubrendition8',
        'qaudio9',
        'qnotype7',
        'qsubrendition3',
      ];
      final List<String> parsedUrls = <String>[
        for (final ParsedChannel channel in parsed.channels) ...channel.streamUrls,
      ];
      expect(parsedUrls.length, 3, reason: 'the fixture states three playable addresses');

      final ComposedLiveRows minted = composeLiveRowsWithIssues(<LiveTvChannel>[], renditionState);
      final List<String> mintedUrls = <String>[for (final LiveTvChannel row in minted.rows) ...row.streams];
      expect(minted.rows.length, 3,
          reason: 'the rendition document composes to its three rows, so the seam is exercised rather than empty');
      expect(mintedUrls.length, 3, reason: 'one address per row, and the composer invented no fourth');
      for (final String token in sentinels) {
        expect(mintedUrls.any((String url) => url.contains(token)), isFalse,
            reason: 'a minted row carries a rendition reference: $token');
      }
      expect(mintedUrls.toSet(), parsedUrls.toSet(),
          reason: 'closed world: the minted addresses are exactly the ones the parse accepted');
      expect(<String>[for (final LiveTvChannel row in minted.rows) row.name],
          <String>['Bare TV', 'Plain TV', 'Sub TV'],
          reason: 'the minted rows arrive in the composer order, and no rendition attribute became a name');
      expect(minted.issues, isEmpty,
          reason: 'a rendition document is no composer event at all: not a gap, not an exclusion, not a refusal');

      // The anchored half of the same seam: when a built-in row claims the station the addresses come back through
      // the union rather than the mint, which is the path that would smuggle a URL into a row the user already has.
      // Only absence and closed-world membership are pinned, because which rows fold and in what order is the join's
      // own contract, already pinned by the eleven shared fixture cases above.
      final LiveTvChannel anchor = LiveTvChannel(
        nanoid: 'SubTV.ir',
        name: 'Sub TV',
        streams: <String>['https://sub.example/live.m3u8'],
        languages: <String>[],
        country: 'IR',
        isGeoBlocked: false,
      );
      final ComposedLiveRows joined = composeLiveRowsWithIssues(<LiveTvChannel>[anchor], renditionState);
      final List<String> joinedUrls = <String>[for (final LiveTvChannel row in joined.rows) ...row.streams];
      expect(joinedUrls, contains('https://sub.example/live.m3u8'),
          reason: 'the anchored row keeps its own address, so the closed-world check below is not vacuous');
      for (final String token in sentinels) {
        expect(joinedUrls.any((String url) => url.contains(token)), isFalse,
            reason: 'an anchored row carries a rendition reference: $token');
      }
      expect(joinedUrls.every((String url) => parsedUrls.contains(url)), isTrue,
          reason: 'closed world on the union path: nothing reaches a joined row that the playlist did not state');
    });
  });

  group('the persistence seam cannot smuggle a document into the row list', () {
    /// Opens preferences over the ordinary in-memory store, mirroring
    /// `test/live_catalog_store_test.dart`'s helper rather than inventing a second one.
    Future<SharedPreferences> open([Map<String, Object> initial = const <String, Object>{}]) async {
      SharedPreferences.setMockInitialValues(initial);
      return SharedPreferences.getInstance();
    }

    test('unreadable bytes reach no state, leave the list identical, and are not rewritten', () async {
      // I16, through the real seam and the real codec rather than a hand-built verdict: the caller sees
      // `corrupt` with no state, composes with null, and gets today's list.
      const String raw = '{oops';
      final SharedPreferences prefs = await open(<String, Object>{LiveCatalogStore.storageKey: raw});
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.corrupt);
      expect(read.state, isNull, reason: 'a document this build cannot read may not arrive as an empty catalog');
      expect(read.isUsable, isFalse);

      final List<LiveTvChannel> built = _rows(<Object?>['builtIn']);
      final ComposedLiveRows composed = composeLiveRowsWithIssues(built, read.state);
      expect(_shapes(composed.rows), _shapes(built), reason: "a refused load composes to the caller's own rows");
      expect(composed.issues, isEmpty, reason: 'a refusal is not a fold gap and must not be counted as one');
      expect(prefs.getString(LiveCatalogStore.storageKey), raw,
          reason: 'I16: the unreadable bytes are exactly where they were');
      expect(prefs.getKeys(), <String>{LiveCatalogStore.storageKey},
          reason: 'I16: a load that writes would rewrite the user document before they act');
    });

    test('an absent device seeds an empty state, and the empty state is still neutral', () async {
      // The seam hands back a *seeded empty state* for `absent`, not null, so neutrality has to survive the
      // whole path — the empty-document case above only proves the pure function.
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.absent);
      expect(read.state, isNotNull, reason: 'setup: the seam resolves absent to a seeded state, not to null');

      final List<LiveTvChannel> built = _rows(<Object?>['builtIn']);
      final ComposedLiveRows composed = composeLiveRowsWithIssues(built, read.state);
      expect(_shapes(composed.rows), _shapes(built), reason: "a never-written device composes to today's list");
      expect(composed.issues, isEmpty);
      expect(prefs.getKeys(), isEmpty, reason: 'and reading that device created no key at all');
    });

    test('a stored empty document round-trips and stays neutral, then a real merge stops being neutral', () async {
      final SharedPreferences prefs = await open();
      final LiveCatalogStore store = LiveCatalogStore(prefs);
      expect((await store.save(const LiveCatalogState())).status, LiveCatalogStoreStatus.saved);
      final List<LiveTvChannel> built = _rows(<Object?>['builtIn']);

      final LiveCatalogStoreOutcome read = store.load();
      expect(read.status, LiveCatalogStoreStatus.ok);
      expect(_shapes(composeLiveRowsWithIssues(built, read.state).rows), _shapes(built),
          reason: 'an empty stored document changes nothing about the list a user sees');

      final Map<String, Object?> mergedCase = cases
          .map((Object? value) => _object(value))
          .firstWhere((Map<String, Object?> value) => value['id'] == 'duplicate-name-merged');
      final LiveCatalogState merged = LiveCatalogMigration.migrate(jsonEncode(_object(mergedCase['document'])));
      expect(_shapes(composeLiveRowsWithIssues(built, merged).rows), isNot(_shapes(built)),
          reason: 'the same seam over a document that does say something changes the list, so the check above '
              'cannot be passing because nothing ever changes');
    });
  });

  test('the re-parenting copy carries every persisted field, including the caption list', () {
    // §70 G1 — `_retarget` is the only place this port rebuilds a source record when a merge moves it to
    // another logical channel, and a field it forgets is a value silently dropped while the row keeps playing.
    //
    // The requested drive was: build a source with a non-empty `subtitleTracks`, run the real re-parenting
    // merge, assert the re-parented record still carries the list. That path is not reachable from a test in
    // this round, and the reason is structural rather than a missing helper: `_retarget` and `_mergeState` are
    // library-private (`live_source_composer.dart:314`, `:225`), the only public surface is
    // `composeLiveRows`/`composeLiveRowsWithIssues` (`:90`, `:100`), and what they return is `LiveTvChannel`
    // rows — a host type with no caption field at all, so the merged record never leaves the library. The
    // input side is equally closed: `builtin_catalog_adapter.dart:96-110` builds every built-in source with the
    // default empty list and no producer on any port mints a track yet, so there is no document that could
    // reach the branch with a non-empty list. Reaching it would mean adding a `@visibleForTesting` seam to
    // production code, which is an owner decision and not this round's to make.
    //
    // So the guard reads the field set from the component that defines what persistence means — the codec —
    // and requires the copy to cover it exactly. It goes red on both mutations that matter: deleting the
    // `subtitleTracks: source.subtitleTracks,` line drops a carried name out of the set, and keeping the name
    // but substituting a fresh empty list stops the pair from being a copy of the record. Task #135 executes both
    // mutations below, on in-memory copies of this file, so the two levers are witnessed rather than argued; what
    // stays unexecuted is a runtime re-parent of a non-empty caption list, on this port and on the other two.
    //
    // Why this port alone needs it: `webos_app/app/js/live_source_composer.js:224` retargets with
    // `shallowCopy(source)`, which carries every own property whatever the field count, and
    // `Sources/Core/LiveSourceComposer.swift:232` mutates `memberId`/`channelId` on a whole-record `var` copy.
    // Neither can drop one field while naming the others; Dart is the port that has to enumerate.
    expect(File(_composerPath).existsSync(), isTrue,
        reason: '$_composerPath must exist for the carried-field guard to mean anything');
    final Map<String, String> carried = _retargetCarriedFields();
    final Set<String> persisted = _persistedSourceFieldNames();

    expect(carried.keys.toSet(), persisted,
        reason: '_retarget must copy exactly the fields a source record persists: a name it omits is a value '
            'that stops existing when a user merges two rows, and a name it invents is a field the codec will '
            'later refuse');
    expect(persisted.length, 18,
        reason: 'the source record states eighteen fields, which is the count §54.4 grew additively and this '
            'round keeps');
    expect(carried.containsKey('subtitleTracks'), isTrue,
        reason: 'a caption list dropped by a re-parent is a track the user chose that silently stops existing '
            'while the address keeps playing, which nothing downstream can report');
    const Set<String> retargetOverrides = <String>{'channelId', 'memberId'};
    for (final MapEntry<String, String> entry in carried.entries) {
      if (retargetOverrides.contains(entry.key)) continue;
      expect(entry.value, 'source.${entry.key}',
          reason: 'the copy has to read ${entry.key} off the record it is copying rather than restate it, '
              'because a carried name with a fresh value fails exactly as quietly as a dropped one');
    }

    // §74 item 4 (task #135) — the levers the comment above claims are executed here, against in-memory copies of this
    // port's own composer text. Two mutations matter and both have to be *seen*: deleting the caption pair outright,
    // and keeping the name while substituting a fresh empty list. The second is the case a field-set guard cannot
    // notice, which is exactly the objection this round answers. Nothing is written to disk; only the reader's input
    // is synthetic, so the real pair list compared above still comes from the file on the runner.
    final String composerText = File(_composerPath).readAsStringSync(encoding: utf8);
    const String captionPair = 'subtitleTracks: source.subtitleTracks,';
    final List<String> composerLines = composerText.split('\n');
    final List<int> pairLines = <int>[];
    for (int index = 0; index < composerLines.length; index++) {
      if (composerLines[index].trim() == captionPair) pairLines.add(index);
    }
    expect(pairLines.length, 1,
        reason: 'the caption pair is stated exactly once in $_composerPath, so each mutation below changes one thing '
            'rather than a random amount');
    // §75 finding F4: the cut target is the line the trim scan located, not a literal carrying six spaces of
    // indentation. A reformat that re-indents the copy line changes what is deleted by nothing at all, so the witness
    // measures the pair rather than the whitespace around it.
    final List<String> deletedLines = List<String>.of(composerLines)..removeAt(pairLines.single);
    final Map<String, String> pairDeleted = _carriedFieldsFrom(
      deletedLines.join('\n'),
      '$_composerPath (caption pair deleted)',
    );
    expect(pairDeleted.containsKey('subtitleTracks'), isFalse,
        reason: 'deleting the copy line removes the carried name, which is what makes the set comparison above a '
            'lever rather than a description');
    expect(pairDeleted.keys.toSet(), persisted.difference(<String>{'subtitleTracks'}),
        reason: 'the shape is read before any count: the survivors are exactly the persisted field set minus the '
            'caption list, so a parse that lost or renamed something else cannot be reported as the single drop this '
            'lever is for');
    expect(pairDeleted.length, carried.length - 1,
        reason: 'and the count agrees one step later, which is the only way to tell a missing field apart from a '
            'reader that stopped early');
    final Map<String, String> pairSubstituted = _carriedFieldsFrom(
      composerText.replaceFirst(captionPair, 'subtitleTracks: const <SubtitleTrackDescriptor>[],'),
      '$_composerPath (caption pair substituted)',
    );
    expect(pairSubstituted.keys.toSet(), persisted,
        reason: 'shape again before counting: a fresh empty list keeps every carried name, so the field-set guards '
            'above are blind to it and the per-pair value rule is the only thing standing between that edit and a '
            'green run');
    expect(pairSubstituted.length, carried.length,
        reason: 'the count matches the shape, so the substitution really is one line edited rather than a parse that '
            'returned a different set for an unrelated reason');
    expect(pairSubstituted['subtitleTracks'], isNot('source.subtitleTracks'),
        reason: 'and that rule is the lever: the name is still carried while the value stops being a copy of the '
            'record it is retargeting');

    // The sample the field names came from has to be a real document, not a paper one: encoding and reading it
    // back is the public path that proves a non-empty caption list survives persistence, which is the only
    // half of the brief's claim this port can execute.
    final LiveCatalogState roundTrip =
        LiveCatalogMigration.migrate(LiveCatalogMigration.encode(_captionedState()));
    expect(roundTrip.sources.single.subtitleTracks.length, 1,
        reason: 'the guard derives its field names from a record whose caption list is non-empty, so a codec '
            'that lost the list would make the comparison vacuous');
    expect(roundTrip.sources.single.subtitleTracks.single.language, 'vec-lang');
    expect(roundTrip.sources.single.subtitleTracks.single.name, 'vec-name');
  });
}

/// This port's own composer, read as text so the field list is taken from the code that copies it.
const String _composerPath = 'lib/core/live_source_composer.dart';

/// The `key: expression` pairs `_retarget` hands to the source constructor, read from this port's own source.
///
/// The extraction is deliberately strict. Every non-comment line inside the constructor's argument list has to
/// read as one `key: value,` pair, so a rewrite that hides a field in a helper, a conditional or a reformat
/// makes this throw rather than quietly return a shorter list — which is the failure mode a field-completeness
/// guard must not have.
Map<String, String> _retargetCarriedFields() =>
    _carriedFieldsFrom(File(_composerPath).readAsStringSync(encoding: utf8), _composerPath);

/// The same reader, run over text the runner never wrote.
///
/// Task #135 item 4: the field-set and per-pair value rules below were argued in prose as the reason a deleted
/// `subtitleTracks:` line cannot pass this guard. Splitting the read from the file read lets that argument execute —
/// a copy of this port's composer text with the pair deleted, and one with the pair replaced by a fresh empty list,
/// go through the identical rules and must come back visibly different from the real text. Without that, a rewrite of
/// the reader could make the whole guard vacuous and still report eighteen fields.
Map<String, String> _carriedFieldsFrom(String text, String label) {
  final int signature = text.indexOf('ChannelSourceRecord _retarget(');
  if (signature < 0) {
    throw StateError('_retarget no longer exists in $label, so the carried-field guard has nothing to read');
  }
  // §72 must-fix 2. The search below started at the signature but had no upper bound, so a
  // `ChannelSourceRecord(` anywhere later in the file — a second builder, a reformat that moved the copy into a
  // helper, a doc comment — was read as this function's own argument list, and the field-completeness guard
  // would then have been checking someone else's constructor call while still reporting eighteen fields.
  // `_retarget` is arrow-bodied, so brace-matching cannot locate its end; the bound is the next top-level member,
  // which is also where an indented brace-bodied version would end, so the rule survives a reformat.
  final int bodyEnd = _nextTopLevelMember(text, signature);
  if (bodyEnd < 0) {
    throw StateError('no member follows _retarget in $label, so its body has no upper bound this guard '
        'can read and the carried-field list cannot be located');
  }
  final int open = text.indexOf('ChannelSourceRecord(', signature);
  if (open < 0) throw StateError('_retarget no longer builds a ChannelSourceRecord in $label');
  if (open >= bodyEnd) {
    throw StateError('the ChannelSourceRecord( found at offset $open lies past _retarget\'s own body, which ends '
        'at $bodyEnd, so this guard would be reading a different function\'s copy list');
  }
  int depth = 0;
  int close = -1;
  for (int index = open; index < text.length; index++) {
    final String char = text[index];
    if (char == '(') {
      depth += 1;
    } else if (char == ')') {
      depth -= 1;
      if (depth == 0) {
        close = index;
        break;
      }
    }
  }
  if (close < 0) throw StateError('the constructor call in _retarget is unbalanced, so its argument list cannot be read');
  if (close >= bodyEnd) {
    throw StateError('the constructor call that opens at $open runs past the end of _retarget\'s body at '
        '$bodyEnd, so it is not the copy list this guard is for');
  }

  // §75 finding F4. The span used to start at `open + 'ChannelSourceRecord('.length`, an offset built from the length
  // of the spelled type name: it silently moves if the constructor is renamed, wrapped, or reflowed, and a reader whose
  // start depends on a name it also asserts about is not independent evidence. The argument list now starts on the line
  // after the constructor's opening line, found by the same newline scan that already bounds the body, so indentation
  // and the length of the type name are both out of the picture. A call that keeps its first field on the opening line
  // is refused rather than read short.
  final int argsStart = text.indexOf('\n', open) + 1;
  if (argsStart <= 0 || argsStart > close) {
    throw StateError('the ChannelSourceRecord( at offset $open in $label keeps its first field on the same line as the '
        'constructor name, so this guard has no line to begin reading from and refuses to guess one');
  }
  final Map<String, String> out = <String, String>{};
  for (final String rawLine in text.substring(argsStart, close).split('\n')) {
    final String line = rawLine.trim();
    if (line.isEmpty || line.startsWith('//')) continue;
    final int colon = line.indexOf(':');
    if (colon <= 0) {
      throw StateError('the copy list has a line this guard cannot read as a field pair: "$line"');
    }
    final String key = line.substring(0, colon).trim();
    String value = line.substring(colon + 1).trim();
    if (value.endsWith(',')) value = value.substring(0, value.length - 1).trim();
    out[key] = value;
  }
  return out;
}

/// The offset of the first top-level member declaration after [from], or -1 when nothing follows.
///
/// In a Dart library file every nested line is indented and every doc comment starts with `///`, so a line whose
/// first character begins an identifier is the start of the next member — hence the end of the one that starts at
/// [from]. Reading the bound this way rather than by brace-matching is what makes it correct for an arrow-bodied
/// member, and it stays correct if that member is later rewritten with a braced body.
int _nextTopLevelMember(String text, int from) {
  final RegExp declaration = RegExp(r'^[A-Za-z_$]');
  int lineStart = text.indexOf('\n', from);
  while (lineStart >= 0 && lineStart + 1 < text.length) {
    lineStart += 1;
    final int lineEnd = text.indexOf('\n', lineStart);
    if (declaration.hasMatch(text.substring(lineStart, lineEnd < 0 ? text.length : lineEnd))) {
      return lineStart;
    }
    if (lineEnd < 0) break;
    lineStart = lineEnd;
  }
  return -1;
}

/// One source record with every field stated and a non-empty caption list, as this port persists it.
///
/// The names come from `LiveCatalogMigration.encode`, not from a hand-written list, so the guard follows the
/// contract instead of a copy of it: a field added to the record without being carried by `_retarget` appears
/// here and fails the comparison, which is precisely the drift the §54.4 addition could have caused.
final ChannelSourceRecord _captionedSource = ChannelSourceRecord(
  sourceId: 'src:g1',
  channelId: 'chan:g1',
  memberId: 'mem:g1',
  playlistId: 'pl:g1',
  providerNamespace: 'ns:g1',
  label: 'label:g1',
  protocolHint: 'hls',
  origin: SourceOrigin.playlist,
  priority: 0,
  enabled: true,
  health: SourceHealth.unverified,
  streamUrl: 'https://cdn.example/g1.m3u8',
  lastSuccessfulPlaybackAt: DateTime.utc(2026, 1, 1),
  lastFailedPlaybackAt: DateTime.utc(2026, 1, 2),
  lastErrorCode: 'g1',
  subtitleTracks: <SubtitleTrackDescriptor>[
    SubtitleTrackDescriptor(
      trackId: subtitleTrackId('src:g1', language: 'vec-lang', name: 'vec-name'),
      language: 'vec-lang',
      name: 'vec-name',
    ),
  ],
);

LiveCatalogState _captionedState() =>
    LiveCatalogState(schemaVersion: 1, sources: <ChannelSourceRecord>[_captionedSource]);

/// The persisted field names of one source record, read from the codec rather than hand-listed.
Set<String> _persistedSourceFieldNames() {
  final Map<String, Object?> doc =
      _object(jsonDecode(LiveCatalogMigration.encode(_captionedState())));
  return _object(_list(doc['sources']!)[0]).keys.toSet();
}

/// Element-for-element equality of two row lists, as a plain boolean.
///
/// The neutrality rule has to be assertable in both directions — equal when the case is flagged, unequal when
/// it is not — and a boolean predicate keeps the two branches comparing the same thing. The comparison runs on
/// the shape trees, whose key order `_shape` fixes, so `jsonEncode` is a deterministic rendering rather than a
/// text-level coincidence; `_shape` exists precisely so nothing here compares objects that lack `==`.
bool _sameRows(List<LiveTvChannel> left, List<LiveTvChannel> right) =>
    jsonEncode(_shapes(left)) == jsonEncode(_shapes(right));

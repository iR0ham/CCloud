import 'dart:convert';
import 'dart:io';

import 'package:ccloud/core/live_catalog_codec.dart';
import 'package:ccloud/core/live_contracts.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';

// Most of this file drives the codec through `LiveCatalogMigration`, which is the entry
// point its callers use. One test below reaches `LiveCatalogStateCodec` directly, on
// purpose: the cross-port contract names `supportedSchemaVersion` as a symbol the Swift and
// webOS ports must mirror by that exact name, and a claim about an interface is only proven
// where the interface is spelled. Indirection through the migration facade would keep
// compiling if the constant were renamed, made private, or given a different home.
void main() {
  test('the codec publishes the schema-version interface the other ports mirror', () {
    // Spelled against the symbol, not the number: B1-S (`Sources/Core/
    // LiveTVCatalogCodec.swift`) and B1-J (`webos_app/app/js/playlist_contracts.js`) are
    // specified to expose `supportedSchemaVersion`, and an interface claim that only the
    // migration facade exercises would still pass if this port renamed it, made it private
    // or moved it. The decode/encode pair is called directly for the same reason — the
    // preflight lives on the codec, and a facade-only test could not tell which object
    // actually owns it.
    expect(LiveCatalogStateCodec.supportedSchemaVersion, 1);
    final raw = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],"preferences":[],"logicalIdByMemberId":{}}';
    final decoded = LiveCatalogStateCodec.decode(raw);
    expect(decoded.schemaVersion, LiveCatalogStateCodec.supportedSchemaVersion);
    final reEncoded = jsonDecode(LiveCatalogStateCodec.encode(decoded));
    expect(reEncoded['schemaVersion'], LiveCatalogStateCodec.supportedSchemaVersion);
  });

  test('absent state migrates to an empty v1 state', () {
    final state = LiveCatalogMigration.migrate(null);
    expect(state.schemaVersion, 1);
    expect(state.playlists, isEmpty);
    expect(state.members, isEmpty);
    expect(state.sources, isEmpty);
  });

  test('v1 fixture round-trips and secret URLs are not serialized', () {
    final raw = File('../Tests/fixtures/migration/catalog-v1.json')
        .readAsStringSync();
    final state = LiveCatalogMigration.migrate(raw);
    final withSecret = LiveCatalogState(
      playlists: state.playlists,
      sources: const [
        ChannelSourceRecord(
          sourceId: 'source:test',
          channelId: 'member:test',
          memberId: 'member:test',
          playlistId: 'builtin:live',
          providerNamespace: 'builtin:ccloud',
          label: 'منبع تست',
          streamSecretRef: 'secret:test',
          protocolHint: 'hls',
          origin: SourceOrigin.playlist,
          priority: 0,
          enabled: true,
          health: SourceHealth.unverified,
        ),
      ],
    );
    final encoded = LiveCatalogMigration.encode(withSecret);
    expect(jsonDecode(encoded)['schemaVersion'], 1);
    // The canonical wire text form is pinned: RFC 3339 UTC with exactly three
    // fractional digits, which is what DateTime.toIso8601String() emits and what
    // the webOS store already writes. Without this assertion,
    // encode(migrate(fixture)) would not be textually stable and no test would
    // notice, while the Swift and JavaScript ports must emit byte-comparable
    // documents.
    expect((jsonDecode(encoded)['playlists'] as List).first['createdAt'],
        '2026-01-01T00:00:00.000Z');
    // Decoding stays lenient about the seconds-precision form the frozen fixture
    // uses: both accepted spellings normalize to the same UTC instant. The
    // payload is rebuilt from the fixture's own decoded map so no schema field
    // is hand-copied here.
    final Map<String, dynamic> lenient =
        jsonDecode(raw) as Map<String, dynamic>;
    final Map<String, dynamic> lenientPlaylist =
        (lenient['playlists'] as List<dynamic>).first as Map<String, dynamic>;
    lenientPlaylist['createdAt'] = '2026-01-01T00:00:00Z';
    final String secondsForm = jsonEncode(lenient);
    lenientPlaylist['createdAt'] = '2026-01-01T00:00:00.000Z';
    final String millisecondForm = jsonEncode(lenient);
    final secondsInstant =
        LiveCatalogMigration.migrate(secondsForm).playlists.single.createdAt;
    final millisecondInstant = LiveCatalogMigration.migrate(millisecondForm)
        .playlists
        .single
        .createdAt;
    expect(secondsInstant, millisecondInstant);
    expect(secondsInstant.isUtc, isTrue);
    expect(millisecondInstant.isUtc, isTrue);
    expect(state.playlists.single.createdAt.isUtc, isTrue);
    expect(encoded, isNot(contains('https://')));
    expect(encoded, isNot(contains('streamUrl')));
    final decoded = LiveCatalogMigration.migrate(encoded);
    expect(decoded.sources.single.streamSecretRef, 'secret:test');
    expect(decoded.sources.single.streamUrl, isEmpty);
    expect(decoded.sources.single.rendererCapability, 'Not Yet Verified');
    final invalidCapability = jsonDecode(encoded) as Map<String, dynamic>;
    (invalidCapability['sources'] as List).first['rendererCapability'] = 'maybe';
    expect(
      () => LiveCatalogMigration.migrate(jsonEncode(invalidCapability)),
      throwsFormatException,
    );
  });

  test('additive v1 preference defaults to the standard source policy', () {
    final raw = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],"preferences":[{"channelId":"member:test"}],"logicalIdByMemberId":{}}';
    final state = LiveCatalogMigration.migrate(raw);
    final policy = state.preferences.single.sourcePolicy;
    expect(policy.maxAutomaticAttempts, 3);
    expect(policy.sameSourceRetries, 2);
    expect(policy.connectTimeoutMs, 15000);
    expect(policy.backoffMs, [500, 1500, 4000]);
    expect(policy.failedCooldownSeconds, 600);
    expect(policy.bufferingThresholdMs, 30000);
    // Subtitles join the same tolerance family, for the same reason the policy does: a catalog
    // saved before this field existed has to stay readable, and reading it as "off" would mute
    // someone's captions as a side effect of an upgrade. An absent track id is no preference,
    // never position zero.
    expect(state.preferences.single.subtitlesEnabled, isTrue);
    expect(state.preferences.single.selectedSubtitleTrackId, isNull);
    // And this port's writer states both keys, so the next save resolves the ambiguity in the
    // document instead of leaving every reader to default it again.
    final written = LiveCatalogMigration.encode(state);
    expect(written, contains('"subtitlesEnabled":true'));
    expect(written, contains('"selectedSubtitleTrackId":null'));
  });

  test('an explicit null subtitle field is absence, and a real choice survives', () {
    // JSON null and a missing key are one statement on all three ports; treating null as a
    // mistyped value would refuse a document an older build legitimately saved.
    final raw = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],"preferences":[{"channelId":"member:test","subtitlesEnabled":null,"selectedSubtitleTrackId":null}],"logicalIdByMemberId":{}}';
    final state = LiveCatalogMigration.migrate(raw);
    expect(
      state.preferences.single.subtitlesEnabled,
      isTrue,
      reason: 'an explicit null reads as "not yet expressed", which is the default',
    );
    expect(state.preferences.single.selectedSubtitleTrackId, isNull);
    final roundTrip =
        LiveCatalogMigration.migrate(LiveCatalogMigration.encode(state));
    expect(roundTrip.preferences.single.subtitlesEnabled, isTrue);
    expect(roundTrip.preferences.single.selectedSubtitleTrackId, isNull);
    // A choice the user actually made is written back unchanged, in both directions.
    final chosen = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],"preferences":[{"channelId":"member:test","subtitlesEnabled":false,"selectedSubtitleTrackId":"s-1:sub-2"}],"logicalIdByMemberId":{}}';
    final chosenState = LiveCatalogMigration.migrate(chosen);
    expect(chosenState.preferences.single.subtitlesEnabled, isFalse);
    expect(
      chosenState.preferences.single.selectedSubtitleTrackId,
      's-1:sub-2',
      reason: 'the track id is an opaque label, so the codec must not reinterpret it',
    );
    final chosenText = LiveCatalogMigration.encode(chosenState);
    expect(chosenText, contains('"subtitlesEnabled":false'));
    expect(chosenText, contains('"selectedSubtitleTrackId":"s-1:sub-2"'));
    // Present but the wrong type is corrupt data, not an unmade choice: defaulting it would
    // invent a subtitle setting nobody asked for.
    final Map<String, dynamic> mistyped =
        jsonDecode(raw) as Map<String, dynamic>;
    (mistyped['preferences'] as List<dynamic>).first['subtitlesEnabled'] = 'yes';
    expect(
      () => LiveCatalogMigration.migrate(jsonEncode(mistyped)),
      throwsFormatException,
    );
    (mistyped['preferences'] as List<dynamic>).first['subtitlesEnabled'] = null;
    (mistyped['preferences'] as List<dynamic>).first['selectedSubtitleTrackId'] = 7;
    expect(
      () => LiveCatalogMigration.migrate(jsonEncode(mistyped)),
      throwsFormatException,
    );
  });

  // ---- the source's caption track list: §54.4's third key ----

  test('a source reads the caption tracks it states, and the ones it does not', () {
    const raw = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-1","channelId":"member:test","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture","label":"Tracks","streamUrl":"https://stream.example/tracks.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified","subtitleTracks":[{"trackId":"sub:one","groupId":"g1","language":"fas","name":"زیرنویس فارسی","autoSelect":true,"defaultOn":true,"forced":false},{"trackId":"sub:two"}]}],"associations":[],"preferences":[],"logicalIdByMemberId":{}}';
    final source = LiveCatalogMigration.migrate(raw).sources.single;
    final tracks = source.subtitleTracks;
    expect(tracks, hasLength(2), reason: 'both tracks the source states are read, not just the first');
    expect(tracks[0].trackId, 'sub:one', reason: 'the id is kept verbatim, because it is opaque');
    expect(tracks[0].groupId, 'g1', reason: 'a stated group is carried, so the parser round need not reopen this shape');
    expect(tracks[0].language, 'fas');
    expect(tracks[0].name, 'زیرنویس فارسی');
    expect(tracks[0].autoSelect, isTrue, reason: 'auto-select survives as the boolean it is');
    expect(tracks[0].defaultOn, isTrue);
    expect(tracks[0].forced, isFalse, reason: 'a spelled false reads false rather than becoming absent');
    // The sparse descriptor is the whole point of reading the list leniently: a manifest that
    // says nothing about flags must not arrive as a forced or default caption the viewer
    // cannot turn off, and it must not fail the document either.
    expect(tracks[1].groupId, isNull, reason: 'a descriptor that states no group reads as absent, not as an empty string');
    expect(tracks[1].language, isNull);
    expect(tracks[1].name, isNull);
    expect(tracks[1].autoSelect, isFalse, reason: 'while the three flags read as false, which is the only honest answer to silence');
    expect(tracks[1].defaultOn, isFalse, reason: 'a track nobody asked for is not the default track');
    expect(tracks[1].forced, isFalse, reason: 'and it is not burned in either');
    final text = LiveCatalogMigration.encode(LiveCatalogMigration.migrate(raw));
    expect(
      text,
      contains('"trackId":"sub:two","groupId":null,"language":null,"name":null,"autoSelect":false,"defaultOn":false,"forced":false'),
      reason: 'the writer spells all seven keys of a sparse descriptor, which is this port\'s documented form and the shape the other two ports read back',
    );
    final again = LiveCatalogMigration.migrate(text).sources.single.subtitleTracks;
    expect(again[1].trackId, 'sub:two', reason: 'the list survives a write/read cycle on this port');
    expect(again[0].name, 'زیرنویس فارسی');
    expect(again[0].defaultOn, isTrue);
  });

  test('an absent caption list and a null one are the same empty list, and the writer always states it', () {
    // The document predates the key entirely. Refusing it would make every catalog on this port
    // unreadable after an update, which is the one thing an additive v1 key may never do.
    const bare = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-1","channelId":"member:test","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture","label":"Bare","streamUrl":"https://stream.example/bare.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified"}],"associations":[],"preferences":[],"logicalIdByMemberId":{}}';
    final state = LiveCatalogMigration.migrate(bare);
    expect(state.sources.single.subtitleTracks, isEmpty,
        reason: 'a source that never listed captions reads as the empty list');
    // Same answer from the other spelling, so a reader never has to tell "said no" from "said nothing".
    final Map<String, dynamic> nulled = jsonDecode(bare) as Map<String, dynamic>;
    (nulled['sources'] as List<dynamic>).first['subtitleTracks'] = null;
    expect(
      LiveCatalogMigration.migrate(jsonEncode(nulled)).sources.single.subtitleTracks,
      isEmpty,
      reason: 'an explicit JSON null list reads as the same empty list the absent key gives',
    );
    final written = jsonDecode(LiveCatalogMigration.encode(state)) as Map<String, dynamic>;
    final row = (written['sources'] as List<dynamic>).first as Map<String, dynamic>;
    expect(row.containsKey('subtitleTracks'), isTrue,
        reason: 'no source is written without its caption list, whatever the document said');
    expect(row['subtitleTracks'], <dynamic>[],
        reason: 'and the empty list is written as an empty list, not as null and not omitted');
    expect(row.keys.length, 18,
        reason: 'the whole field set survives the upgrade, so the new key joined a complete record rather than replacing one');
  });

  test('a malformed caption list is refused rather than repaired', () {
    // Each document is valid JSON whose only defect sits inside the list, so the refusal comes
    // from the track contract and nothing else. Accepting any of them would put a caption on
    // screen that no manifest stated, or invent an id for a track that never had one - the same
    // fail-closed rule `sourcePolicy` follows above.
    const head = '{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-1","channelId":"member:test","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture","label":"Refused","streamUrl":"https://stream.example/refuse.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified","subtitleTracks":';
    const tail = '}],"associations":[],"preferences":[],"logicalIdByMemberId":{}}';
    const refusals = <String, String>{
      'a caption list that is not a list': '"sub:one"',
      'a caption track that is not an object': '["sub:one"]',
      'a caption track with no id': '[{"language":"fas"}]',
      'a non-boolean caption flag': '[{"trackId":"sub:one","autoSelect":"yes"}]',
      'a caption id that is not a string': '[{"trackId":7}]',
    };
    refusals.forEach((String label, String value) {
      expect(
        () => LiveCatalogMigration.migrate('$head$value$tail'),
        throwsFormatException,
        reason: label,
      );
    });
    // The webOS writer refuses a descriptor whose flags were never stated; this port cannot
    // express that mistake, because `SubtitleTrackDescriptor` gives the three flags a default in
    // its constructor and a required `trackId`, so every instance a producer can build already
    // answers all three. The consequence is recorded rather than tested: the Dart guard for that
    // mutation is the type system, and `flutter analyze` is what would notice if it weakened.
    final read = LiveCatalogMigration.migrate('$head[{"trackId":"sub:one"}]$tail');
    expect(read.sources.single.subtitleTracks.single.autoSelect, isFalse,
        reason: 'a flagless descriptor reads as false here exactly as it does on the other two ports');
  });

  test('future and corrupt states fail closed', () {
    expect(
      () => LiveCatalogMigration.migrate('{"schemaVersion":2}'),
      throwsFormatException,
    );
    expect(
      () => LiveCatalogMigration.migrate('{not-json'),
      throwsFormatException,
    );
  });

  test('encode rejects a schema version the codec cannot decode', () {
    expect(
      () => LiveCatalogMigration.encode(
        const LiveCatalogState(schemaVersion: 2),
      ),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          startsWith('Unsupported live catalog schema'),
        ),
      ),
    );
  });

  test('legacy preference keys are not rewritten by migration', () {
    final raw = File('../Tests/fixtures/migration/flutter-legacy-prefs.json')
        .readAsStringSync();
    final before = jsonDecode(raw) as Map<String, dynamic>;
    LiveCatalogMigration.migrate(null);
    final after = jsonDecode(raw) as Map<String, dynamic>;
    expect(after, before);
    expect(after.keys, containsAll([
      'ccloud.favorites',
      'ccloud.history',
      'ccloud.appearance',
      'ccloud.preferredQuality',
    ]));
  });

  // §70 item I-1, phase 1 — the shared caption recipe vectors.
  //
  // `Tests/fixtures/subtitle-tracks/recipe_vectors.json` holds inputs only: six named (source, language, name)
  // triples and five equality or distinctness rules over them. All three ports read the same bytes and mint the
  // digests with their own `subtitleTrackId`, so the fixture — not a copy of the recipe written three times — is
  // what a cross-port identity claim rests on. Phase 1 deliberately stated no expected digest: the repository
  // policy is hosted-only verification, so a value computed on a developer machine and frozen into a suite would
  // be inadmissible rather than pinned. Phase 1 therefore printed the runner's values through `debugPrint`, and
  // §71 phase 2 pinned those printed strings, exactly as the `golden stableKeyHash` lines in
  // `Tests/live-foundation/main.swift` supplied the literals now asserted in `Tests/webos/playlist_parser.test.js`.
  // The prints stay: they are what a future round transcribes, and they are the lines a pinned value can be
  // compared against in the job log instead of trusted from a commit message.
  // This is the suite that reads it, not `channel_identity_test.dart`, because this is the file that already
  // reaches `Tests/fixtures/**` through `dart:io` and already owns the caption refusal rows; adding a second
  // loader to the identity suite would put the same fixture behind two different path idioms for no gain.
  test('the shared caption recipe vectors mint a pure, namespaced digest on this port', () {
    const String vectorPath = '../Tests/fixtures/subtitle-tracks/recipe_vectors.json';
    expect(File(vectorPath).existsSync(), isTrue,
        reason: '$vectorPath must exist for this suite to mean anything: a silently skipped vector group '
            'reports green while guarding nothing');
    final Map<String, Object?> doc =
        jsonDecode(File(vectorPath).readAsStringSync(encoding: utf8)) as Map<String, Object?>;

    final String namespace = doc['namespace']! as String;
    final int digestWidth = doc['digestHexDigits']! as int;
    expect(namespace, 'sub:',
        reason: 'the fixture names the caption namespace so a port cannot silently rename the prefix the other two write');
    expect(digestWidth, 32,
        reason: 'and it names the digest width, which is the shared stableKeyHash output and not a per-port choice');
    final List<Object?> vectors = doc['vectors']! as List<Object?>;
    final List<Object?> rules = doc['rules']! as List<Object?>;
    expect(vectors.length, doc['vectorCount'],
        reason: 'the vector file states its own vector count, so a case added for one port cannot sit unread by another');
    expect(rules.length, doc['ruleCount'], reason: 'and it states its own rule count for the same reason');
    expect(doc['vectorCount'], 6, reason: 'this port reads the same six vectors the Swift harness and the webOS suite read');
    expect(doc['ruleCount'], 5, reason: 'and the same five rules');

    final Map<String, String> digests = <String, String>{};
    // §71 phase 2 — the ids the §70 hosted run printed for these six vectors, transcribed out of that run's own
    // log lines. Nothing below was computed on a developer machine; the §70 job output is the provenance, which is
    // the same reason phase 1 only printed the values. `absent-optionals` and `empty-spelling` stay two separate
    // pins that happen to share one string — that equality is itself the contract being pinned, so collapsing them
    // would delete the case. `non-ascii-name` is the UTF-8-bytes proof: its name is the file's only non-ASCII
    // field, so this value is the digest of the multi-byte spelling and would move under code-unit hashing.
    const Map<String, String> recipeVectorPins = <String, String>{
      'absent-optionals': 'sub:33d62033d9f8c49fe13b744966e30083',
      'empty-spelling': 'sub:33d62033d9f8c49fe13b744966e30083',
      'language-only': 'sub:b8cc4d603d796c1c0f1b1de63bcde650',
      'language-and-name': 'sub:191f926e6f03680aec3355708db84f3e',
      'non-ascii-name': 'sub:5bb3315c13eeb838a3d8b8e66c1c47cc',
      'other-source': 'sub:91b2d6a75fb3f3737a8604ed1289f5b7',
    };
    // Task #135, reviewer F2 (supersedes the task #130 must-fix 3 note, which this file's own code did not honour).
    // The record used to hold only the vector's name, so the guards below degenerated into a census: delete the
    // `expect` in the helper and six names were still added, six was still six, and the leg stayed green while pinning
    // nothing. The record now holds the *compared digest*, and the last guard compares recorded digests against the
    // table's values, so either deletion is seen — the assertion goes and the values are still compared, the record goes
    // and the count drops.
    final List<List<String>> pinnedVectors = <List<String>>[];
    void pinRecipeVector(String id, String actual, String expected, String reason) {
      pinnedVectors.add(<String>[id, actual]);
      expect(actual, expected, reason: reason);
    }
    for (final Object? rawVector in vectors) {
      final Map<String, Object?> vector = rawVector! as Map<String, Object?>;
      final Object? idValue = vector['id'];
      final Object? sourceValue = vector['sourceId'];
      final String id = '$idValue';
      final String sourceId = '$sourceValue';
      final String? language = vector['language'] as String?;
      final String? name = vector['name'] as String?;
      final String once = subtitleTrackId(sourceId, language: language, name: name);
      expect(once, subtitleTrackId(sourceId, language: language, name: name),
          reason: 'recipe vector $id is pure, so a refresh rebuilds the id a stored preference uses');
      expect(once.startsWith(namespace), isTrue,
          reason: 'recipe vector $id carries the caption namespace, so it can never be read as a source or member id');
      expect(RegExp(r'^[0-9a-f]+$').hasMatch(once.substring(namespace.length)), isTrue,
          reason: 'recipe vector $id is the caption namespace over lowercase hex digits');
      expect(once.length - namespace.length, digestWidth,
          reason: 'and exactly thirty-two of them, which is what makes it the shared digest rather than a port-local one');
      // A vector this table never heard of lands on the sentinel and fails rather than being skipped, so a digest
      // that is printed but unpinned cannot slip past a pinning round.
      pinRecipeVector(id, once, recipeVectorPins[id] ?? 'unpinned vector $id',
          'recipe vector $id mints the exact id the §70 hosted run printed, so the recipe is fixed and not merely cross-port');
      digests[id] = once;
      debugPrint('caption recipe vector $id -> $once');
    }
    // The count guards above prove the file was read and the table was sized; they cannot see this loop's pin being
    // deleted, because the digest is computed, stored in `digests` and printed either way. So the names are checked for
    // coverage here and the recorded digests are compared against the table's own values in the guard after it: a
    // deleted in-loop `expect` still has to pass a comparison of the digests this loop actually minted.
    expect(pinnedVectors.length, recipeVectorPins.length,
        reason: 'every table entry was pinned against a vector this loop read, and no vector was pinned that the '
            'table does not name: ${pinnedVectors.join(", ")}');
    expect(pinnedVectors.map((List<String> pair) => pair.first).toSet(), recipeVectorPins.keys.toSet(),
        reason: 'the set of vectors this loop pinned equals the set the table declares, so the pin cannot be '
            'narrowed to a subset and still pass');
    expect(<String, String>{for (final List<String> pair in pinnedVectors) pair.first: pair.last}, recipeVectorPins,
        reason: 'the digest recorded beside each name is the digest the table pins, which is the half a name-only '
            'record could never check: a moved recipe would change a value here, not just a count');

    for (final Object? rawRule in rules) {
      final Map<String, Object?> rule = rawRule! as Map<String, Object?>;
      final List<Object?> rawPair = (rule['pair'] as List<Object?>?) ?? <Object?>[];
      final List<String> pair = rawPair.map((Object? value) => '$value').toList();
      expect(pair.length, 2,
          reason: 'a caption recipe rule names exactly two vectors, and this one names ${pair.length}');
      final Object? kindValue = rule['kind'];
      final String kind = '$kindValue';
      final String? left = pair.length == 2 ? digests[pair[0]] : null;
      final String? right = pair.length == 2 ? digests[pair[1]] : null;
      expect(left, isNotNull, reason: 'a caption recipe rule names the vector "${pair[0]}", which this port never read');
      expect(right, isNotNull, reason: 'a caption recipe rule names the vector "${pair[1]}", which this port never read');
      if (kind == 'equal') {
        expect(left, right, reason: 'the shared equality rule holds on this port: the two vectors it names mint one id');
      } else if (kind == 'distinct') {
        expect(left, isNot(right),
            reason: 'the shared distinctness rule holds on this port: the two vectors it names cannot share an id');
      } else {
        fail('caption recipe rule kind "$kind" is not one of the two kinds the three ports agree on');
      }
    }
  });

  // §72 item I-2 — the caption-bearing shared document.
  //
  // `Tests/fixtures/migration/catalog-subtitles-v1.json` is one v1 document that all three ports read as the same
  // bytes, and it is what turns "each port round-trips its own output" into "each port round-trips the same
  // catalog". Two things about this port are stated rather than assumed below.
  //
  // First, the round trip is compared through `jsonDecode(encode(state))`. This port's contract classes are
  // `@immutable` value holders *without* `operator ==`, so two parses of one document are never Dart-equal and an
  // `expect(second, first)` would compare identity and fail for a reason that has nothing to do with the
  // contract. The written document is the port's own canonical rendering of the parsed state, so comparing it is
  // comparing the parses — and it stays a within-one-port claim, which is the only shape the interface contract
  // allows: the serialized bytes of Swift, Dart and JavaScript writers are never compared with each other,
  // because the three write sides deliberately disagree.
  //
  // Second, no digest is pinned in this round. The track ids in this fixture are opaque sentinels, which the
  // resolver accepts because it only compares strings; `recipe_vectors.json` above owns the derivation contract.
  test('the caption-bearing shared document round-trips through this port without losing a case', () {
    const String docPath = '../Tests/fixtures/migration/catalog-subtitles-v1.json';
    expect(File(docPath).existsSync(), isTrue,
        reason: '$docPath must exist for this suite to mean anything: a caption contract silently skipped is '
            'still no contract');
    final String text = File(docPath).readAsStringSync(encoding: utf8);
    final Map<String, Object?> doc = jsonDecode(text) as Map<String, Object?>;
    final List<Object?> rawSources = doc['sources']! as List<Object?>;
    final List<Object?> rawPreferences = doc['preferences']! as List<Object?>;
    // The declared counts are the fixture's own contract, the same way `vectorCount` is in the recipe file, so a
    // row added for one port cannot end up read by only part of the team.
    expect(rawSources.length, doc['caseCount'],
        reason: 'the caption-bearing document holds exactly the number of source cases it declares');
    expect(rawPreferences.length, doc['preferenceCount'],
        reason: 'and exactly the number of preference rows it declares');
    final List<int> trackKeyCounts = <int>[];
    for (final Object? rawSource in rawSources) {
      final Map<String, Object?> row = rawSource! as Map<String, Object?>;
      for (final Object? rawTrack in (row['subtitleTracks'] as List<Object?>?) ?? <Object?>[]) {
        trackKeyCounts.add((rawTrack! as Map<String, Object?>).length);
      }
    }
    expect(trackKeyCounts.length, doc['trackTotal'],
        reason: 'every descriptor the document counts was walked here, so no caption row hides behind a key this '
            'port never read');
    expect(
      rawSources.map<int>((Object? raw) => (raw! as Map<String, Object?>).length).toList(),
      doc['sourceKeyCounts'],
      reason: 'the per-row field census holds on these bytes, so a stated caption list really is the eighteenth '
          'field of a source record',
    );
    expect(trackKeyCounts, doc['trackKeyCounts'],
        reason: 'and the descriptor census is the input-side counterpart of the seven-key shape: a full track is '
            'seven keys, a sparse one can be one');

    final LiveCatalogState first = LiveCatalogMigration.migrate(text);
    final Object? once = jsonDecode(LiveCatalogMigration.encode(first));
    final LiveCatalogState second = LiveCatalogMigration.migrate(jsonEncode(once));
    expect(jsonDecode(LiveCatalogMigration.encode(second)), once,
        reason: 'decode then encode then decode lands on the same document, so this port\'s writer cannot lose a '
            'caption case and cannot drift one step per launch');
    expect(second.sources, hasLength(6),
        reason: 'the typed view holds all six caption cases, including the two rows that state no captions at all');
    expect(second.preferences, hasLength(6));

    // The six cases, each stated against what this port's decoder produces for it.
    final SubtitleTrackDescriptor full = second.sources[0].subtitleTracks[1];
    expect(
      <String, Object?>{
        'trackId': full.trackId,
        'groupId': full.groupId,
        'language': full.language,
        'name': full.name,
        'autoSelect': full.autoSelect,
        'defaultOn': full.defaultOn,
        'forced': full.forced,
      },
      <String, Object?>{
        'trackId': 'sub:migfull2',
        'groupId': 'gmigalpha',
        'language': 'ara',
        'name': 'Migcaptwo',
        'autoSelect': false,
        'defaultOn': true,
        'forced': true,
      },
      reason: 'a full descriptor keeps all seven members, so the default and forced statements a provider made '
          'survive decoding',
    );
    final SubtitleTrackDescriptor bare = second.sources[1].subtitleTracks[0];
    expect(
      <String, Object?>{
        'trackId': bare.trackId,
        'groupId': bare.groupId,
        'language': bare.language,
        'name': bare.name,
        'autoSelect': bare.autoSelect,
        'defaultOn': bare.defaultOn,
        'forced': bare.forced,
      },
      <String, Object?>{
        'trackId': 'sub:migsparse1',
        'groupId': null,
        'language': null,
        'name': null,
        'autoSelect': false,
        'defaultOn': false,
        'forced': false,
      },
      reason: 'a descriptor stating only its id decodes to null optionals over false flags, which is silence '
          'rather than a guess',
    );
    expect(second.sources[1].subtitleTracks[1].language, 'fas',
        reason: 'stating one optional member leaves the other two unstated rather than empty');
    expect(second.sources[1].subtitleTracks[1].name, isNull,
        reason: 'so a display name is never invented on the user\'s behalf');
    expect(second.sources[2].subtitleTracks[0].language, '',
        reason: 'a present-but-empty string is a stated value and stays the empty string, the input side of the '
            'recipe\'s null-equals-empty rule');
    expect(second.sources[2].subtitleTracks[0].groupId, '');
    expect(second.sources[3].subtitleTracks, isEmpty,
        reason: 'a row that omitted the key reads as no captions, so an older document still loads');
    expect(second.sources[4].subtitleTracks, isEmpty,
        reason: 'and a row that spelled an empty list reads the same way, which is the answer all three ports agree on');
    expect(second.sources[5].streamUrl, '',
        reason: 'the secret-backed row carries no address, which is the write-side omission rule seen from the read side');
    expect(second.sources[5].streamSecretRef, 'secret:ccloud-mig-s-6');
    expect(second.sources[5].subtitleTracks, hasLength(1),
        reason: 'and it keeps its captions, so the address rule and this field are independent of each other');

    expect(second.preferences.map<bool>((ChannelPreference p) => p.subtitlesEnabled).toList(),
        <bool>[true, true, false, true, true, false],
        reason: 'the caption switch reads exactly as the six rows state it, with an absent key and an explicit '
            'null both meaning the documented default');
    expect(second.preferences.map<String?>((ChannelPreference p) => p.selectedSubtitleTrackId).toList(),
        <String?>['sub:migfull2', null, 'sub:migempty1', null, null, 'sub:migmissing'],
        reason: 'and a stored choice survives as an opaque id, including the row whose choice points at nothing '
            'this catalog lists');
  });

  test('the resolver answers "no preference" for every miss the shared document can express', () {
    final LiveCatalogState state = LiveCatalogMigration.migrate(
      File('../Tests/fixtures/migration/catalog-subtitles-v1.json').readAsStringSync(encoding: utf8),
    );
    final SubtitleTrackDescriptor? hit = resolveSubtitleTrack(state.sources[0], 'sub:migfull2');
    expect(hit, isNotNull, reason: 'a stored id that exists in its own source\'s list resolves');
    expect(hit!.trackId, 'sub:migfull2', reason: 'and resolves to that descriptor, not to a neighbour');
    expect(state.sources[0].subtitleTracks[0].trackId, 'sub:migfull1',
        reason: 'the first entry of this very list is a different track, so every miss below proves the fallback '
            'is absent rather than index zero');
    expect(resolveSubtitleTrack(state.sources[4], 'sub:migfull1'), isNull,
        reason: 'a source that spelled an empty caption list has no track to pick');
    expect(resolveSubtitleTrack(state.sources[3], 'sub:migfull1'), isNull,
        reason: 'and a source that never mentioned captions answers the same way, whatever id was stored');
    expect(resolveSubtitleTrack(state.sources[5], 'sub:migfull1'), isNull,
        reason: 'an id minted for another source cannot appear in this list, which is what makes the miss structural');
    expect(resolveSubtitleTrack(state.sources[0], null), isNull,
        reason: 'no stored selection is no selection, never the provider\'s first track');
    expect(resolveSubtitleTrack(state.sources[0], 'sub:migempty1'), isNull,
        reason: 'an id belonging to another row of the same channel is not this source\'s track');
    expect(resolveSubtitleTrack(state.sources[5], state.preferences[5].selectedSubtitleTrackId), isNull,
        reason: 'the orphaned choice in this document reads as no preference');
    expect(state.sources[5].subtitleTracks, hasLength(1),
        reason: 'while the row keeps its real track, so a rename cannot silently pick a caption for the viewer');
    // The webOS resolver additionally throws on a selection that is not a string. This port cannot represent that
    // input — `resolveSubtitleTrack` takes a `String?`, so a non-string never reaches it — and Swift shares the
    // typed signature. Per the interface contract nothing is asserted here, because a cross-port expectation
    // would be a claim about code that does not exist on two of the three ports.
  });
}

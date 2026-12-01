import 'dart:convert';
import 'dart:io';

import 'package:ccloud/core/live_catalog_codec.dart';
import 'package:ccloud/core/live_contracts.dart';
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
}

import Foundation

// Hosted regression harness for the Swift half of the schema-v1 live catalog
// contract (multi-source foundation, task B1-S).
//
// `Tests/live-foundation/run.sh` compiles this file together with the *production*
// `Sources/Core/LiveTVContracts.swift` and `Sources/Core/LiveTVCatalogCodec.swift`,
// so the binary under test is the code the app ships, not a copy of it. Deliberately
// no XCTest: the CI step judges this run by exactly two things — the process exit
// status and the final `assertions: <n>` line, which `run.sh` greps and floors, so a
// harness that silently executed zero checks cannot pass.
//
// Everything here is deterministic and offline: fixed documents, fixed timestamps, no network, no device and
// no `UserDefaults`. Task B4-2S adds the one exception: the persistence-seam block below writes inside a
// single `mktemp`-style directory under the system temp folder and removes it before exiting, because a store
// that cannot be pointed at a throwaway path could not be tested at all. Nothing in the harness writes into
// the repository or into the real Application Support directory.

var assertionsRun = 0

func fail(_ message: String, line: Int = #line) -> Never {
    FileHandle.standardError.write(
        Data("FAIL (Tests/live-foundation/main.swift:\(line)): \(message)\n".utf8)
    )
    exit(1)
}

func check(_ condition: Bool, _ label: String, line: Int = #line) {
    assertionsRun += 1
    if !condition { fail(label, line: line) }
}

/// A call that must succeed; an unexpected throw becomes a named failure instead of
/// an unhandled error that hides which contract broke.
func must<T>(_ label: String, line: Int = #line, _ body: () throws -> T) -> T {
    do {
        return try body()
    } catch {
        fail("\(label) threw unexpectedly: \(error)", line: line)
    }
}

func expectThrows(_ label: String, line: Int = #line, _ body: () throws -> Any?) {
    assertionsRun += 1
    do {
        _ = try body()
    } catch {
        return
    }
    fail("\(label) did not throw", line: line)
}

func expectSchemaError(_ label: String, line: Int = #line, _ body: () throws -> Any?) {
    assertionsRun += 1
    do {
        _ = try body()
    } catch let error as LiveCatalogSchemaError where error == .unsupportedVersion {
        return
    } catch {
        fail("\(label) threw \(error) instead of LiveCatalogSchemaError.unsupportedVersion", line: line)
    }
    fail("\(label) did not throw", line: line)
}

/// For the rejections this codec raises itself, whose message is part of the value:
/// a malformed document that somehow reached typed decoding still throws, but as a
/// different case, which means the preflight silently stopped existing.
func expectDataCorrupted(_ label: String, line: Int = #line, _ body: () throws -> Any?) {
    assertionsRun += 1
    do {
        _ = try body()
    } catch let error as DecodingError {
        switch error {
        case .dataCorrupted:
            return
        default:
            fail("\(label) threw \(error) instead of DecodingError.dataCorrupted", line: line)
        }
    } catch {
        fail("\(label) threw \(error) instead of DecodingError.dataCorrupted", line: line)
    }
    fail("\(label) did not throw", line: line)
}

/// Substring surgery on a document fixture.
///
/// A negative test whose mutation silently fails to match is a tautology: the
/// unmutated document decodes fine, nothing throws, and the case passes for the
/// wrong reason. Every mutation therefore asserts it found its target first.
func mutated(
    _ label: String,
    from source: String,
    _ target: String,
    to replacement: String,
    line: Int = #line
) -> Data {
    let result = source.replacingOccurrences(of: target, with: replacement)
    assertionsRun += 1
    if result == source { fail("mutation '\(label)' found no occurrence of \(target)", line: line) }
    return Data(result.utf8)
}

// MARK: - Fixture location

// `run.sh` passes the repository root as argv[1]; `#filePath` keeps the harness
// runnable by a human reading the checkout, including when it is built into a
// temporary directory. A missing fixture is a hard failure, never a skip: a silently
// skipped group is exactly how a contract test stops protecting anything.
let repoRoot: String = {
    let argument = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ""
    if !argument.isEmpty { return argument }
    return URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .path
}()

let fixtureDirectory = "\(repoRoot)/Tests/fixtures/migration"

func fixtureText(_ name: String) -> String {
    let path = "\(fixtureDirectory)/\(name)"
    guard let data = FileManager.default.contents(atPath: path) else {
        fail("missing fixture \(path)")
    }
    guard let text = String(data: data, encoding: .utf8) else {
        fail("fixture \(path) is not UTF-8")
    }
    return text
}

func decoded(_ json: String, _ label: String, line: Int = #line) -> LiveCatalogState {
    must(label, line: line) { try LiveCatalogStateCodec.decode(Data(json.utf8)) }
}

func encodedText(_ state: LiveCatalogState, _ label: String, line: Int = #line) -> String {
    let data = must(label, line: line) { try LiveCatalogStateCodec.encode(state) }
    return String(decoding: data, as: UTF8.self)
}

// MARK: - Documents

/// A v1 document written before the three additive keys existed: no
/// `recentWatches`, no `sourcePolicy` on the first preference, and no
/// `rendererCapability` on the secret-backed source. Optional timestamps appear in
/// both the seconds-precision and the canonical fractional form, and one source
/// carries only a secret reference.
let additiveV1JSON = #"""
{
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
}
"""#

let secretBackedSourceJSON = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-secret","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"manual","label":"Signed","streamSecretRef":"secret:ccloud-live-s-secret","protocolHint":"hls","rendererCapability":"Not Yet Verified","origin":"user","priority":0,"enabled":true,"health":"unverified"}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// No address and no secret reference: nobody could ever play this source, so it has
/// to be rejected rather than defaulted to an empty string.
let addresslessSourceJSON = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-broken","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"manual","label":"Nothing","protocolHint":"hls","origin":"user","priority":0,"enabled":true,"health":"unverified"}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// Present-but-mistyped additive keys must survive normalization and fail in typed
/// decoding; replacing them with defaults would invent user intent.
let mistypedPolicyJSON = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],"preferences":[{"channelId":"ch-1","favorite":true,"hidden":false,"category":null,"userOrder":null,"automaticFailoverEnabled":true,"sourcePolicy":5,"lastSuccessfulSourceId":null}],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

let mistypedCollectionsJSON = #"""
{"schemaVersion":1,"playlists":7,"members":[],"sources":[],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// Both subtitle keys present and spelled as JSON null — the document a build writes when it
/// knows the keys but the user has expressed nothing. `LiveTVCatalogCodec.isMissing`'s
/// `value is NSNull` clause is the only thing between this document and a decoding failure,
/// and until this round nothing tested it: every other `: null` in these fixtures sits on an
/// Optional field read by `decodeIfPresent`, where Foundation already treats null as absent,
/// so only a non-optional field with a normalization default can prove the clause exists.
let nullSubtitleFieldsJSON = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[],"associations":[],"preferences":[{"channelId":"ch-1","favorite":true,"hidden":false,"category":null,"userOrder":null,"automaticFailoverEnabled":true,"lastSuccessfulSourceId":null,"subtitlesEnabled":null,"selectedSubtitleTrackId":null}],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// A source that states two caption tracks: one with every member spelled, one with only an
/// id. Those are the two shapes a manifest line can legitimately produce, and the second is
/// what makes the descriptor's own defaults observable rather than assumed.
let subtitleTrackSourceJSON = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-tracks","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture:provider","label":"Tracks","streamUrl":"https://stream.example/tracks.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified","subtitleTracks":[{"trackId":"sub:fa-one","groupId":"grp","language":"fas","name":"زیرنویس فارسی","autoSelect":true,"defaultOn":true,"forced":false},{"trackId":"sub:ar-two"}]}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// The same source with the list spelled as null instead of omitted, so the two spellings of
/// "no captions" are tested against each other rather than assumed equivalent.
let nullTrackListJSON = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-null","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture:provider","label":"Null list","streamUrl":"https://stream.example/null.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified","subtitleTracks":null}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// Two halves of one source record, split around the `subtitleTracks` value so a malformed
/// list can be written without repeating the twelve fields a valid record needs. Neither half
/// is a document on its own; only the `malformedTrackLists` rows below, each of which is a
/// complete document once the two halves close around it.
let trackRefusalHead = #"""
{"schemaVersion":1,"playlists":[],"members":[],"sources":[{"sourceId":"s-refuse","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"fixture:provider","label":"Refused","streamUrl":"https://stream.example/refuse.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified","subtitleTracks":
"""#

let trackRefusalTail = #"""
}],"associations":[],"preferences":[],"recentWatches":[],"logicalIdByMemberId":{}}
"""#

/// Five ways a caption list can be malformed. Every one is valid JSON whose only defect sits
/// inside the list, so the refusal comes from the track contract and nothing else: a list that
/// is not a list, an entry that is not an object, an entry with no id, a flag spelled as text,
/// and an id spelled as a number. Accepting any of them would put a caption menu on screen that
/// no manifest stated, or invent an id for a track that never had one. The webOS suite
/// (`Tests/webos/live_contracts.test.js`) and the Dart suite (`flutter_app/test/live_contracts_test.dart`)
/// name these same five, so the fifth row is what §70 G3 restores rather than a Swift-only addition.
let malformedTrackLists: [(value: String, label: String)] = [
    ("\"sub:one\"", "a caption list that is not a list"),
    ("[\"sub:one\"]", "a caption track that is not an object"),
    ("[{\"language\":\"fas\"}]", "a caption track with no id"),
    ("[{\"trackId\":\"sub:one\",\"autoSelect\":\"yes\"}]", "a non-boolean caption flag"),
    ("[{\"trackId\":7}]", "a caption id that is not a string")
]

/// The shortest document the contract accepts: every field the Dart reader defaults is
/// left out, and the one `sourcePolicy` that is present carries only the two keys an
/// early build wrote. Task B1-J feeds the webOS port the identical text, so this is the
/// document on which the two readers' tolerance must agree — a port that required any of
/// these keys would reject a catalog an older Android or macOS build legitimately saved.
let minimalV1JSON = #"""
{"schemaVersion":1,"playlists":[{"playlistId":"pl-1","name":"Minimal","sourceType":"remoteUrl","locationRef":"https://example.test/list.m3u","enabled":true,"createdAt":"2026-01-01T00:00:00Z"}],"members":[{"memberId":"m-1","playlistId":"pl-1","providerNamespace":"iptv-org","providerChannelId":"IR.IRIB1","displayName":"IRIB 1","normalizedName":"irib 1","ordinal":0}],"sources":[{"sourceId":"s-1","channelId":"ch-1","memberId":"m-1","playlistId":"pl-1","providerNamespace":"iptv-org","label":"Primary","streamUrl":"https://stream.example/irib1.m3u8","protocolHint":"hls","origin":"playlist","priority":0,"enabled":true,"health":"unverified"}],"associations":[],"preferences":[{"channelId":"ch-1","sourcePolicy":{"backoffMs":[100],"connectTimeoutMs":8000}}],"logicalIdByMemberId":{"m-1":"ch-1"}}
"""#

/// Byte-for-byte the legacy macOS documents the plan pins in
/// `Tests/fixtures/migration/macos-favorites.json` and `macos-history.json`. Pinning
/// the text here is what makes "migration never rewrites the legacy stores" a real
/// assertion: a fixture that a later change quietly edited would stop describing the
/// legacy shape at all, and the before/after comparison would still pass.
let legacyFavoritesJSON = #"""
[{"kind":"movie","movie":{"id":7,"type":"movie","title":"Legacy Movie","description":"","year":2020,"imdb":7.1,"rating":7.1,"duration":null,"image":"https://img.example/poster.jpg","cover":"https://img.example/cover.jpg","genres":[],"sources":[],"country":[]},"series":null,"addedAt":"2026-01-02T03:04:05Z"}]
"""#

let legacyHistoryJSON = #"""
[{"kind":"movie","movie":{"id":7,"type":"movie","title":"Legacy Movie","description":"","year":2020,"imdb":7.1,"rating":7.1,"duration":null,"image":"https://img.example/poster.jpg","cover":"https://img.example/cover.jpg","genres":[],"sources":[],"country":[]},"series":null,"lastWatchedAt":"2026-01-03T03:04:05Z","progress":0.5,"episodes":[],"position":120.0,"duration":240.0}]
"""#

// MARK: - 1. Supported version, empty state, and the standard policy

check(
    LiveCatalogStateCodec.supportedSchemaVersion == 1,
    "supportedSchemaVersion is 1, the version the frozen fixture and the Dart codec use"
)
check(
    LiveCatalogStateCodec.supportedSchemaVersion == LiveCatalogState.empty.schemaVersion,
    "the empty state is written in the version this codec can read back"
)
check(LiveCatalogState.empty.playlists.isEmpty, "empty state has no playlists")
check(LiveCatalogState.empty.members.isEmpty, "empty state has no members")
check(LiveCatalogState.empty.sources.isEmpty, "empty state has no sources")
check(LiveCatalogState.empty.associations.isEmpty, "empty state has no associations")
check(LiveCatalogState.empty.preferences.isEmpty, "empty state has no preferences")
check(LiveCatalogState.empty.recentWatches.isEmpty, "empty state has no recent watches")
check(LiveCatalogState.empty.logicalIdByMemberId.isEmpty, "empty state has no member mapping")

let standardPolicy = SourcePolicy.standard
check(standardPolicy.maxAutomaticAttempts == 3, "standard policy allows three automatic attempts")
check(standardPolicy.sameSourceRetries == 2, "standard policy retries one source twice")
check(standardPolicy.connectTimeoutMs == 15000, "standard policy connects within 15000 ms")
check(standardPolicy.backoffMs == [500, 1500, 4000], "standard policy backs off 500/1500/4000")
check(standardPolicy.failedCooldownSeconds == 600, "standard policy cools a failed source for 600 s")
check(standardPolicy.bufferingThresholdMs == 30000, "standard policy buffers up to 30000 ms")

check(
    must("migrate(nil)") { try LiveCatalogMigration.migrate(nil) } == .empty,
    "absent stored data migrates to the canonical empty state"
)
check(
    must("migrate(empty data)") { try LiveCatalogMigration.migrate(Data()) } == .empty,
    "empty stored data migrates to the canonical empty state, as the Dart port does"
)

// MARK: - 2. Timestamp text is canonical on write and lenient on read

check(
    LiveCatalogDate.date(from: "2026-01-01T00:00:00Z")
        == LiveCatalogDate.date(from: "2026-01-01T00:00:00.000Z"),
    "the seconds-precision and canonical forms name the same instant"
)
check(
    LiveCatalogDate.date(from: "2026-01-01T00:00:00.001Z")
        != LiveCatalogDate.date(from: "2026-01-01T00:00:00.002Z"),
    "millisecond resolution is not discarded while parsing"
)
check(LiveCatalogDate.date(from: "yesterday") == nil, "an unparseable timestamp is rejected, not defaulted")
check(LiveCatalogDate.date(from: "") == nil, "an empty timestamp is rejected")
check(
    LiveCatalogDate.text(for: Date(timeIntervalSince1970: 1_767_225_600)) == "2026-01-01T00:00:00.000Z",
    "the canonical text form is RFC 3339 UTC with three fractional digits and a Z"
)
check(
    LiveCatalogDate.text(for: Date(timeIntervalSince1970: 1_767_225_600.999)) == "2026-01-01T00:00:00.999Z",
    "999 ms renders as 999 rather than rounding up to the next second"
)
let offsetInstant = LiveCatalogDate.date(from: "2026-01-01T05:00:00+05:00")
check(offsetInstant != nil, "an explicit non-UTC offset parses")
check(
    offsetInstant.map(LiveCatalogDate.text(for:)) == "2026-01-01T00:00:00.000Z",
    "a non-UTC offset normalizes to canonical UTC on write, matching DateTime.parse().toUtc()"
)

// A day the month does not have is refused rather than rolled forward. The webOS port
// states this rule as an explicit calendar check (`requireTimestamp` in
// `playlist_contracts.js`), and this port may not depend on `ISO8601DateFormatter`'s
// undocumented range behaviour to reach the same verdict: a value that one reader stores as
// 3 March and another refuses is a persistence split, not a rounding detail. The leap-year
// pair below is what makes the check a calendar rule rather than a blanket "day <= 28".
check(
    LiveCatalogDate.date(from: "2026-02-31T00:00:00.000Z") == nil,
    "a 31 February instant is refused instead of rolling into March"
)
check(
    LiveCatalogDate.date(from: "2026-02-29T00:00:00.000Z") == nil,
    "29 February in a common year is refused"
)
check(
    LiveCatalogDate.date(from: "2028-02-29T00:00:00.000Z") != nil,
    "29 February in a leap year parses"
)
check(
    LiveCatalogDate.date(from: "2026-13-01T00:00:00.000Z") == nil,
    "month 13 is refused"
)
check(
    LiveCatalogDate.date(from: "2026-04-31T00:00:00.000Z") == nil,
    "a 31st day in a 30-day month is refused"
)
check(
    LiveCatalogDate.date(from: "2026-01-01T00:00:00.000Z") != nil,
    "an ordinary canonical instant still parses, so the calendar rule is not a blanket refusal"
)
expectDataCorrupted("a stored document carrying a 31 February date") {
    try LiveCatalogStateCodec.decode(mutated(
        "impossible day",
        from: additiveV1JSON,
        "\"createdAt\": \"2026-01-01T00:00:00Z\"",
        to: "\"createdAt\": \"2026-02-31T00:00:00Z\""
    ))
}

// MARK: - 3. The frozen v1 fixture decodes, including its seconds-precision dates

let v1FixtureText = fixtureText("catalog-v1.json")
let v1State = must("the frozen v1 fixture") { try LiveCatalogMigration.migrate(Data(v1FixtureText.utf8)) }
check(v1State.schemaVersion == 1, "v1 fixture declares schema 1")
check(v1State.playlists.count == 1, "v1 fixture has one playlist")
let v1Playlist = v1State.playlists[0]
check(v1Playlist.playlistId == "builtin:live", "v1 fixture playlist id is builtin:live")
check(v1Playlist.name == "CCloud", "v1 fixture playlist name is CCloud")
check(v1Playlist.sourceType == .builtIn, "v1 fixture playlist is builtIn")
check(v1Playlist.locationRef == "builtin:live", "v1 fixture locationRef is the builtin token")
check(v1Playlist.enabled, "v1 fixture playlist is enabled")
check(v1Playlist.refreshStatus == .ready, "v1 fixture refresh status is ready")
check(v1Playlist.lastErrorCode == nil, "v1 fixture has no error code")
check(v1Playlist.channelCount == 0, "v1 fixture channel count is zero")
check(v1Playlist.parsingVersion == 1, "v1 fixture parsing version is 1")
check(v1Playlist.lastUpdatedAt == v1Playlist.createdAt, "v1 fixture lastUpdatedAt equals createdAt")
check(v1Playlist.lastSuccessfulRefresh == v1Playlist.createdAt, "v1 fixture refresh time equals createdAt")
// The absolute instant, not just a self-consistent round trip: the runner clock zone
// is UTC, so only a pinned epoch catches a parser that ignored the trailing Z.
check(
    v1Playlist.createdAt == Date(timeIntervalSince1970: 1_767_225_600),
    "the seconds-precision form parsed to the right instant"
)
check(v1State.members.isEmpty, "v1 fixture has no members")
check(v1State.sources.isEmpty, "v1 fixture has no sources")
check(v1State.associations.isEmpty, "v1 fixture has no associations")
check(v1State.preferences.isEmpty, "v1 fixture has no preferences")
check(v1State.recentWatches.isEmpty, "v1 fixture has no recent watches")
check(v1State.logicalIdByMemberId.isEmpty, "v1 fixture has no member mapping")
check(
    decoded(v1FixtureText, "v1 fixture re-decode") == v1State,
    "decode and migrate agree on the frozen fixture, so B4 cannot get two behaviours"
)
check(
    encodedText(v1State, "v1 fixture re-encode").contains("\"createdAt\":\"2026-01-01T00:00:00.000Z\""),
    "the fixture's seconds-precision timestamp is rewritten in the canonical form"
)
check(
    decoded(encodedText(v1State, "v1 round trip"), "v1 round trip re-decode") == v1State,
    "the frozen fixture survives a write/read cycle unchanged"
)

// MARK: - 4. Additive v1 omissions normalize, and only those omissions

let additive = decoded(additiveV1JSON, "additive v1 document")
check(additive.recentWatches.isEmpty, "an absent recentWatches key decodes as an empty history")
check(additive.playlists.count == 2, "both playlists decoded")
check(additive.members.count == 2, "both members decoded")
check(additive.sources.count == 2, "both sources decoded")
check(additive.associations.count == 1, "the association decoded")
check(additive.preferences.count == 2, "both preferences decoded")
check(
    additive.logicalIdByMemberId == ["m-1": "ch-1", "m-2": "ch-1"],
    "the member mapping decoded"
)
check(additive.members[1].ordinal == 1, "member ordinal survived")
check(additive.members[0].languages == ["fa"], "member languages survived")
check(additive.members[0].normalizedName == "irib 1", "member normalized name survived")
check(additive.members[1].logoUrl == nil, "a null logoUrl decodes as absent")
check(additive.associations[0].memberIds == ["m-1", "m-2"], "association member order survived")
check(!additive.playlists[1].enabled, "a disabled playlist stays disabled")
check(additive.playlists[1].refreshStatus == .error, "playlist error status decoded")
check(additive.playlists[1].lastErrorCode == "refresh_timeout", "playlist error code decoded")

let firstPreference = additive.preferences[0]
check(
    firstPreference.sourcePolicy == SourcePolicy.standard,
    "a preference without sourcePolicy receives the standard policy"
)
check(firstPreference.sourcePolicy.maxAutomaticAttempts == 3, "the defaulted policy attempts three times")
check(firstPreference.sourcePolicy.backoffMs == [500, 1500, 4000], "the defaulted policy backs off 500/1500/4000")
check(firstPreference.favorite, "preference favorite survived")
check(!firstPreference.hidden, "preference hidden survived")
check(firstPreference.userOrder == 3, "preference userOrder survived")
check(firstPreference.automaticFailoverEnabled, "preference failover flag survived")
check(firstPreference.lastSuccessfulSourceId == "s-1", "preference last successful source survived")
// Subtitles are the same kind of user intent as failover, so a document that predates them
// reads as "on" rather than "off": silently muting a user's captions on the next launch
// would be a behaviour change caused by a storage upgrade.
check(firstPreference.subtitlesEnabled, "a preference that never mentioned subtitles reads as on")
check(firstPreference.selectedSubtitleTrackId == nil, "an absent track id stays absent instead of becoming an index")
let secondPreference = additive.preferences[1]
check(secondPreference.sourcePolicy.maxAutomaticAttempts == 5, "an explicit sourcePolicy is not replaced")
check(secondPreference.sourcePolicy.sameSourceRetries == 1, "explicit sameSourceRetries preserved")
check(secondPreference.sourcePolicy.connectTimeoutMs == 9000, "explicit connectTimeoutMs preserved")
check(secondPreference.sourcePolicy.backoffMs == [250, 750], "explicit backoffMs preserved")
check(secondPreference.sourcePolicy.failedCooldownSeconds == 30, "explicit failedCooldownSeconds preserved")
check(secondPreference.sourcePolicy.bufferingThresholdMs == 1500, "explicit bufferingThresholdMs preserved")
check(secondPreference.category == "News", "explicit preference category preserved")
check(secondPreference.userOrder == nil, "a null userOrder decodes as absent")
check(!secondPreference.automaticFailoverEnabled, "a preference can turn automatic failover off")
check(!secondPreference.subtitlesEnabled, "a preference can turn subtitles off, and the setting survives")
check(secondPreference.selectedSubtitleTrackId == "s-2:sub:1",
      "an explicit subtitle track id is kept verbatim, because it is an opaque label rather than a position")

// The `isMissing` clause that reads an explicit JSON null as "not stated" is load-bearing for
// `subtitlesEnabled` in a way it is not for any other field in these fixtures: every other
// `: null` sits on an Optional that `decodeIfPresent` already treats as absent, so removing
// `|| value is NSNull` from `isMissing` changes nothing observable anywhere else in this
// harness. A non-optional field with a normalization default is the only place the clause can
// be seen, and `subtitlesEnabled` is the first one this suite had. Without these two checks the
// clause was untested code that a refactor could delete silently.
let nullSubtitlePreference = decoded(
    nullSubtitleFieldsJSON, "a document whose subtitle keys are explicit nulls"
).preferences[0]
check(nullSubtitlePreference.subtitlesEnabled,
      "an explicit JSON null on the non-optional subtitle flag reaches the default true, not false")
check(nullSubtitlePreference.selectedSubtitleTrackId == nil,
      "and the nullable sibling of the same document reads as absent, so a null is never a track id")

let firstSource = additive.sources[0]
check(firstSource.rendererCapability == .supported, "an explicit rendererCapability is preserved")
check(firstSource.streamUrl == "https://stream.example/irib1.m3u8", "a plain source keeps its address")
check(firstSource.streamSecretRef == nil, "a plain source has no secret reference")
check(firstSource.origin == .playlist, "playlist-origin source decoded")
check(firstSource.health == .available, "available health decoded")
check(firstSource.lastErrorCode == nil, "a null error code decodes as absent")
check(
    firstSource.lastSuccessfulPlaybackAt.map(LiveCatalogDate.text(for:)) == "2026-03-01T12:00:00.000Z",
    "source playback timestamp kept its wall-clock instant"
)
check(
    firstSource.lastSuccessfulPlaybackAt == Date(timeIntervalSince1970: 1_772_366_400),
    "source playback timestamp parsed to the pinned epoch instant"
)
check(firstSource.lastFailedPlaybackAt == nil, "a null failure timestamp decodes as absent")
check(
    additive.playlists[0].lastUpdatedAt.map(LiveCatalogDate.text(for:)) == "2026-01-02T03:04:05.123Z",
    "millisecond precision survived parse and canonical re-render"
)
check(
    LiveCatalogDate.text(for: additive.playlists[1].createdAt) == "2026-02-01T00:00:00.500Z",
    "a half-second canonical timestamp survived parse and canonical re-render"
)

let secondSource = additive.sources[1]
check(
    secondSource.rendererCapability == .notYetVerified,
    "a source without rendererCapability decodes as Not Yet Verified"
)
check(
    secondSource.streamUrl.isEmpty,
    "a secret-backed source has no address in the document to read into memory"
)
check(secondSource.streamSecretRef == "secret:ccloud-live-s-2", "the secret reference survived")
check(secondSource.origin == .user, "user-origin source decoded")
check(secondSource.health == .unverified, "unverified health decoded")
check(secondSource.priority == 1, "source priority decoded")
// §54.4's third key follows the same additive rule as the preference pair above: a document
// written before `subtitleTracks` existed has to read as "this source states no captions".
// Both sources in this fixture omit the key, so this is the shape every catalog in the field
// actually has today — the parser still drops `#EXT-X-MEDIA` and mints no track.
check(firstSource.subtitleTracks.isEmpty, "a source that never listed captions decodes with no caption tracks")
check(secondSource.subtitleTracks.isEmpty, "the same omission reads empty on a secret-backed source too")

// MARK: - 4a. A source's caption track list

let trackSource = decoded(
    subtitleTrackSourceJSON, "a source that lists caption tracks"
).sources[0]
check(trackSource.subtitleTracks.count == 2, "both caption tracks a source states are read, not just the first")
check(trackSource.subtitleTracks[0].trackId == "sub:fa-one", "the first track keeps its opaque id verbatim")
check(trackSource.subtitleTracks[0].groupId == "grp", "a stated group id is carried, so the later parser round does not have to reopen this record shape")
check(trackSource.subtitleTracks[0].language == "fas", "a stated language is carried")
check(trackSource.subtitleTracks[0].name == "زیرنویس فارسی", "a stated display name is carried")
check(trackSource.subtitleTracks[0].autoSelect, "auto-select survives as the boolean it is")
check(trackSource.subtitleTracks[0].defaultOn, "default survives as the boolean it is")
check(!trackSource.subtitleTracks[0].forced, "a spelled false reads false rather than becoming absent")
check(
    trackSource.subtitleTracks[1].groupId == nil && trackSource.subtitleTracks[1].language == nil
        && trackSource.subtitleTracks[1].name == nil,
    "a descriptor that states only an id leaves the three optional members absent rather than empty strings"
)
check(
    !trackSource.subtitleTracks[1].autoSelect && !trackSource.subtitleTracks[1].defaultOn
        && !trackSource.subtitleTracks[1].forced,
    "and its three flags read as false, so silence is never a default or a forced track"
)
let nullListSource = decoded(nullTrackListJSON, "a source whose caption list is spelled null").sources[0]
check(
    nullListSource.subtitleTracks.isEmpty,
    "an explicit JSON null list reads as the empty list, the same answer the absent key gives"
)
// Five malformed lists, each a complete document whose only defect is inside the list. The
// labels are the contract: no port may turn a corrupt entry into a caption the user can pick.
for defect in malformedTrackLists {
    expectThrows(defect.label) {
        try LiveCatalogStateCodec.decode(Data((trackRefusalHead + defect.value + trackRefusalTail).utf8))
    }
}
// The writer's half of the same rule, stated as text because that is what the other ports
// read back: `subtitleTracks` is always spelled, and an empty list is written as `[]` rather
// than omitted — which keeps "this source states no captions" a positive statement instead of
// an absence a later reader has to guess about.
let emptyTrackText = encodedText(additive, "additive state re-encoded")
check(
    emptyTrackText.contains("\"subtitleTracks\":[]"),
    "a source that states no captions still writes the key, so the empty list is a statement rather than an omission"
)
let trackText = encodedText(
    decoded(subtitleTrackSourceJSON, "caption track re-decode"), "state with a caption list"
)
// Key order is `JSONEncoder`'s `.sortedKeys`, which is why this pin lists the members
// alphabetically instead of in declaration order: the pin is about which keys exist, and a
// re-run must not depend on the encoder's dictionary iteration order.
check(
    trackText.contains("{\"autoSelect\":false,\"defaultOn\":false,\"forced\":false,\"trackId\":\"sub:ar-two\"}"),
    "a sparse descriptor omits its three absent members but always spells its three flags, so a re-read cannot lose a NO"
)
check(
    decoded(trackText, "caption list round trip").sources[0].subtitleTracks
        == trackSource.subtitleTracks,
    "a caption list survives a write/read cycle on this port"
)

// The id recipe, checked structurally and, from §70 G2 below, against a derived layout pin — never a
// frozen digest: this port owns `StableKeyHash`, and freezing a hex string here would turn a deliberate
// change to the shared digest into a subtitle-suite failure. What must not change is the *shape* — a `sub:`
// namespace over thirty-two lowercase hex digits — and the two properties the resolver's
// guarantee rests on: identical inputs give identical ids, and the owning source id is part of
// the input, so two sources saying the same thing mint two different ids.
let builtTrackId = subtitleTrackId(sourceId: "s-tracks", language: "fas", name: "زیرنویس فارسی")
check(builtTrackId.hasPrefix("sub:"), "a caption id is namespaced, so it cannot be read as a source or member id")
check(
    builtTrackId.count == 36 && builtTrackId.dropFirst(4).allSatisfy({ $0.isHexDigit && !$0.isUppercase }),
    "and the rest of it is the thirty-two lowercase hex digits the shared digest produces"
)
check(
    builtTrackId == subtitleTrackId(sourceId: "s-tracks", language: "fas", name: "زیرنویس فارسی"),
    "the derivation is pure, so a refresh can rebuild an id and still find the stored preference"
)
check(
    subtitleTrackId(sourceId: "s-tracks") == subtitleTrackId(sourceId: "s-tracks", language: "", name: ""),
    "an unstated language or name contributes the empty string, so nil and \"\" cannot make two ids for one track"
)
check(
    builtTrackId != subtitleTrackId(sourceId: "s-sibling", language: "fas", name: "زیرنویس فارسی"),
    "the same words under another source id make another id, which is what makes a stored id resolve in one list only"
)
check(
    subtitleTrackId(sourceId: "s-tracks", language: "fas", name: "eng")
        != subtitleTrackId(sourceId: "s-tracks", language: "eng", name: "fas"),
    "and the two fields are hashed in order, so a language and a name cannot trade places into one id"
)
// The resolver's five cases, stated against ids this port's own builder mints rather than
// against the fixture's literal strings, so none of the negative cases can pass by accident.
var derivedSource = trackSource
derivedSource.subtitleTracks[0].trackId = builtTrackId
check(
    resolveSubtitleTrack(derivedSource, builtTrackId)?.name == "زیرنویس فارسی",
    "(i) an id the owning source's own list carries resolves to that track"
)
check(
    resolveSubtitleTrack(derivedSource, subtitleTrackId(sourceId: "s-sibling", language: "fas", name: "زیرنویس فارسی")) == nil,
    "(ii) the same language and name minted for another source does not resolve here, without the function having to check whose id it is"
)
check(resolveSubtitleTrack(derivedSource, nil) == nil, "(iii) a choice the user never made resolves to nothing")
check(
    resolveSubtitleTrack(firstSource, builtTrackId) == nil,
    "(iv) a source with no caption list resolves nothing, so an empty list is a miss rather than an error"
)
check(
    resolveSubtitleTrack(derivedSource, "sub:unknown-id") != derivedSource.subtitleTracks.first,
    "(v) a miss is never the first entry, because the provider's order is not the user's choice"
)

// §70 G2 — the recipe's *layout*, not only its properties. The checks above establish that the id is
// namespaced, pure, source-scoped and hashed in field order, and leave one hole: any digest that happens to
// be deterministic, 128-bit and lowercase satisfies all of them. Stating the id as `sub:` over the shared
// digest of the three fields joined by one newline each closes it, and it is the same pin the other two ports
// already hold (`Tests/webos/channel_identity.test.js` and `flutter_app/test/channel_identity_test.dart` both
// re-derive against their own `stableKeyHash`). The expected value is derived rather than transcribed, which
// keeps the reason this file declines a frozen hex string intact: a deliberate change to the shared recipe is
// still one reviewed edit here rather than a subtitle suite going red on a number.
check(
    builtTrackId == "sub:" + StableKeyHash.hash("s-tracks\nfas\nزیرنویس فارسی"),
    "the caption id is exactly the shared catalog digest of the documented key, so the separator and the field order are both load-bearing"
)
check(
    builtTrackId != "sub:" + StableKeyHash.hash("s-tracksfasزیرنویس فارسی"),
    "withdrawing the separators folds three fields into one run of text, and this port would then mint ids the other two cannot reproduce"
)
check(
    subtitleTrackId(sourceId: "s-tracks", language: "fas\nز", name: "یرنویس فارسی") != builtTrackId,
    "a newline inside one value cannot impersonate the separator, so a stated language can never steal the name's bytes into the key"
)

// MARK: - Shared caption recipe vectors (task #126, §70 item I-1 phase 1; task #127, §71 phase 2)

// The same bytes `Tests/webos/channel_identity.test.js` and `flutter_app/test/live_contracts_test.dart` read
// from `Tests/fixtures/subtitle-tracks/recipe_vectors.json`. Phase 1 asserted only what a port can know without
// a transcribed value — that the recipe is pure, that its output is `sub:` over thirty-two lowercase hex digits,
// and that the fixture's own equality and distinctness rules hold on this port — and then PRINTED each digest it
// computed. It stated no expected digest, because the repository policy is hosted-only verification: a value
// produced on a developer machine and frozen into a suite would be inadmissible rather than pinned. Phase 2 pins
// the strings those printed lines produced, transcribed from the §70 job log, so the pins' provenance is the
// hosted round rather than this checkout — exactly as the `golden stableKeyHash` lines above supplied the
// literals now pinned in the webOS parser suite. The prints stay for the same reason: they are the lines a pin can
// be checked against in a log instead of trusted from a commit message. A missing vector file is a hard
// failure on all three suites, never a skip: the group whose precondition vanished would otherwise report
// green while guarding nothing.
let subtitleRecipePath = "\(repoRoot)/Tests/fixtures/subtitle-tracks/recipe_vectors.json"
check(FileManager.default.fileExists(atPath: subtitleRecipePath),
      "the shared caption recipe vector file is present, because a silently skipped vector group guards nothing")
let subtitleRecipeText = must("read the shared caption recipe vectors") {
    try String(contentsOf: URL(fileURLWithPath: subtitleRecipePath), encoding: .utf8)
}
let subtitleRecipeRoot = must("decode the shared caption recipe vectors") { () -> [String: Any] in
    guard let object = try JSONSerialization.jsonObject(with: Data(subtitleRecipeText.utf8)) as? [String: Any] else {
        fail("the shared caption recipe vector file is not a JSON object")
    }
    return object
}
let subtitleVectors = (subtitleRecipeRoot["vectors"] as? [[String: Any]]) ?? []
let subtitleRules = (subtitleRecipeRoot["rules"] as? [[String: Any]]) ?? []
check(subtitleVectors.count == subtitleRecipeRoot["vectorCount"] as? Int,
      "the vector file states its own vector count, so a case added for one port cannot sit unread by another")
check(subtitleRules.count == subtitleRecipeRoot["ruleCount"] as? Int,
      "and it states its own rule count for the same reason")
check(subtitleVectors.count == 6 && subtitleRules.count == 5,
      "this port reads the six vectors and the five rules the other two ports read")

var recipeDigests: [String: String] = [:]

/// The digest this port computed for one named vector, refusing a rule that names a vector it never read.
/// Written as a lookup rather than an optional compare so a renamed vector id fails loudly instead of
/// matching `nil == nil` and passing.
func recipeDigest(_ id: String) -> String {
    guard let value = recipeDigests[id] else {
        fail("a caption recipe rule names the vector '\(id)', which this port never read from the shared file")
    }
    return value
}

/// §71 phase 2 — the six ids the §70 hosted run printed for these vectors, transcribed from that run's log lines.
/// Every literal below was read out of the §70 Build/CI output; none of it was computed here, because the
/// GitHub-only mandate forbids a local digest workload. Provenance therefore stays a property of the pinned values
/// and is stated per round rather than per line.
///
/// Pinning the strings, and not only the relations between them, is what turns the recipe into a fixed contract: a
/// change to the hash lanes, to the join byte, to the namespace or to the UTF-8 spelling would now move a stored
/// `selectedSubtitleTrackId` away from an id a user already chose, and this table says so instead of following the
/// new formula. `absent-optionals` and `empty-spelling` are kept as two separate pins that happen to share one
/// value — that equality is itself the rule the fixture records, namely that a persisted caption choice cannot
/// split by nil-versus-empty spelling, and collapsing them into one literal would delete the case. `non-ascii-name`
/// is the UTF-8-bytes proof: its `name` is the only non-ASCII field in the file, so the pinned value is the digest
/// of the multi-byte spelling and would change under code-unit hashing.
let recipeVectorPins: [String: String] = [
    "absent-optionals": "sub:33d62033d9f8c49fe13b744966e30083",
    "empty-spelling": "sub:33d62033d9f8c49fe13b744966e30083",
    "language-only": "sub:b8cc4d603d796c1c0f1b1de63bcde650",
    "language-and-name": "sub:191f926e6f03680aec3355708db84f3e",
    "non-ascii-name": "sub:5bb3315c13eeb838a3d8b8e66c1c47cc",
    "other-source": "sub:91b2d6a75fb3f3737a8604ed1289f5b7",
]

// §72 must-fix 3 — filled by the pin statement inside the loop below, never by a separate walk of the table.
// A size guard alone proves only that the fixture was read: delete the in-loop pin and the leg still prints the
// same assertion floor, because the loop's other two checks keep running. Coupling the record to the assertion
// means the deleted statement takes its name with it, so the post-loop comparison below loses a member.
var recipeVectorPinsSeen: [String] = []

for vector in subtitleVectors {
    let vectorId = (vector["id"] as? String) ?? "?"
    let sourceId = (vector["sourceId"] as? String) ?? "?"
    let language = vector["language"] as? String
    let name = vector["name"] as? String
    let once = subtitleTrackId(sourceId: sourceId, language: language, name: name)
    check(once == subtitleTrackId(sourceId: sourceId, language: language, name: name),
          "recipe vector \(vectorId) is pure, so a refresh rebuilds the id a stored preference uses")
    check(once.hasPrefix("sub:") && once.count == 36
              && once.dropFirst(4).allSatisfy { $0.isHexDigit && !$0.isUppercase },
          "recipe vector \(vectorId) is the caption namespace over thirty-two lowercase hex digits")
    // A vector this table never heard of lands on the sentinel and fails, rather than being skipped: an
    // unpinned-but-printed digest is exactly how a formula change would slip through a pinning round.
    let pinned = recipeVectorPins[vectorId] ?? "unpinned vector '\(vectorId)'"
    // One statement, not two: the record happens inside the condition the assertion evaluates, so it cannot
    // outlive the pin it is meant to witness. Counting is unchanged - `check` still runs once per vector.
    check({ () -> Bool in
        let matched = once == pinned
        if matched { recipeVectorPinsSeen.append(vectorId) }
        return matched
    }(),
          "recipe vector \(vectorId) mints the exact id the §70 hosted run printed, so the recipe is fixed and not merely cross-port")
    recipeDigests[vectorId] = once
    print("caption recipe vector \(vectorId) -> \(once)")
}
check(Set(recipeVectorPinsSeen) == Set(recipeVectorPins.keys)
          && recipeVectorPinsSeen.count == recipeVectorPins.count,
      "every table entry was pinned by the loop above, and no vector outside the table was pinned as if it were")
for rule in subtitleRules {
    let pair = (rule["pair"] as? [String]) ?? []
    let kind = (rule["kind"] as? String) ?? "?"
    check(pair.count == 2, "a caption recipe rule names exactly two vectors, and this one names \(pair.count)")
    if pair.count != 2 { continue }
    if kind == "equal" {
        check(recipeDigest(pair[0]) == recipeDigest(pair[1]),
              "the shared equality rule holds on this port: the two vectors it names mint one id")
    } else if kind == "distinct" {
        check(recipeDigest(pair[0]) != recipeDigest(pair[1]),
              "the shared distinctness rule holds on this port: the two vectors it names cannot share an id")
    } else {
        fail("caption recipe rule kind '\(kind)' is not one of the two kinds the three ports agree on")
    }
}

// The capability vocabulary is closed. An unknown label or a non-string value must
// throw rather than default to Not Yet Verified: silently downgrading a capability is
// how an unverified renderer later gets described as supported.
expectThrows("an unknown rendererCapability label") {
    try LiveCatalogStateCodec.decode(mutated(
        "unknown rendererCapability",
        from: additiveV1JSON,
        "\"rendererCapability\": \"Supported\",",
        to: "\"rendererCapability\": \"Probably\","
    ))
}
expectThrows("a non-string rendererCapability") {
    try LiveCatalogStateCodec.decode(mutated(
        "non-string rendererCapability",
        from: additiveV1JSON,
        "\"rendererCapability\": \"Supported\",",
        to: "\"rendererCapability\": 3,"
    ))
}
expectThrows("an unknown playlist sourceType") {
    try LiveCatalogStateCodec.decode(mutated(
        "unknown sourceType",
        from: additiveV1JSON,
        "\"sourceType\": \"builtIn\"",
        to: "\"sourceType\": \"torrent\""
    ))
}
expectThrows("an unknown source health") {
    try LiveCatalogStateCodec.decode(mutated(
        "unknown source health",
        from: additiveV1JSON,
        "\"health\": \"available\"",
        to: "\"health\": \"weird\""
    ))
}
expectThrows("a non-object sourcePolicy") {
    try LiveCatalogStateCodec.decode(Data(mistypedPolicyJSON.utf8))
}
// The same rule as a mistyped `sourcePolicy`: normalization only fills keys that are absent
// or null, so a present-but-wrong subtitle value reaches typed decoding and throws. Silently
// coercing `"yes"` to true, or 7 to a track id, would turn corrupt data into a subtitle
// setting the user never made.
expectThrows("a non-boolean subtitlesEnabled") {
    try LiveCatalogStateCodec.decode(mutated(
        "non-boolean subtitlesEnabled",
        from: additiveV1JSON,
        "\"subtitlesEnabled\": false,",
        to: "\"subtitlesEnabled\": \"yes\","
    ))
}
expectThrows("a non-string selectedSubtitleTrackId") {
    try LiveCatalogStateCodec.decode(mutated(
        "non-string selectedSubtitleTrackId",
        from: additiveV1JSON,
        "\"selectedSubtitleTrackId\": \"s-2:sub:1\"",
        to: "\"selectedSubtitleTrackId\": 7"
    ))
}
expectThrows("a non-list playlists collection") {
    try LiveCatalogStateCodec.decode(Data(mistypedCollectionsJSON.utf8))
}
expectThrows("a non-list recentWatches") {
    try LiveCatalogStateCodec.decode(mutated(
        "non-list recentWatches",
        from: additiveV1JSON,
        "\"logicalIdByMemberId\": {",
        to: "\"recentWatches\": 7,\n  \"logicalIdByMemberId\": {"
    ))
}
expectThrows("a non-timestamp playlist date") {
    try LiveCatalogStateCodec.decode(mutated(
        "non-timestamp createdAt",
        from: additiveV1JSON,
        "\"createdAt\": \"2026-01-01T00:00:00Z\",",
        to: "\"createdAt\": \"not a timestamp\","
    ))
}
expectThrows("a non-string required identifier") {
    try LiveCatalogStateCodec.decode(mutated(
        "non-string playlist name",
        from: additiveV1JSON,
        "\"name\": \"CCloud\",",
        to: "\"name\": 7,"
    ))
}

// MARK: - 4b. Dart's optional-with-default fields stay optional here too

// The document above omits every field `_optEnum`, `_optInt`, `_optBool` and
// `_optStringList` cover in the Dart codec. Required here, those omissions would throw,
// which means a catalog an older build saved would be unreadable after an update — the
// user would lose playlists, associations and preferences on next launch.
let minimal = decoded(minimalV1JSON, "minimal v1 document")
let minimalPlaylist = minimal.playlists[0]
check(minimalPlaylist.refreshStatus == .idle, "an absent refreshStatus decodes as idle")
check(minimalPlaylist.channelCount == 0, "an absent channelCount decodes as zero")
check(minimalPlaylist.parsingVersion == 1, "an absent parsingVersion decodes as version 1")
check(minimalPlaylist.lastUpdatedAt == nil, "an absent optional date stays absent, it is not invented")
check(minimal.members[0].languages.isEmpty, "an absent member languages list decodes as empty")
check(minimal.members[0].ordinal == 0, "the member ordinal decoded")
let minimalSource = minimal.sources[0]
check(minimalSource.rendererCapability == .notYetVerified, "a minimal source is not yet verified")
check(minimalSource.streamUrl == "https://stream.example/irib1.m3u8", "a minimal source keeps its address")
check(minimalSource.lastSuccessfulPlaybackAt == nil, "no playback history is invented for a minimal source")
let minimalPreference = minimal.preferences[0]
check(!minimalPreference.favorite, "an absent favorite decodes as not favourited")
check(!minimalPreference.hidden, "an absent hidden flag decodes as visible")
check(minimalPreference.automaticFailoverEnabled, "failover is on unless the user turned it off")
check(minimalPreference.category == nil, "an absent category stays absent")
check(minimalPreference.userOrder == nil, "an absent user order stays absent")
check(minimalPreference.lastSuccessfulSourceId == nil, "no last source is invented")
check(minimalPreference.subtitlesEnabled, "subtitles are on unless the user turned them off")
check(minimalPreference.selectedSubtitleTrackId == nil,
      "no subtitle track is invented for a document that never chose one")
let minimalPolicy = minimalPreference.sourcePolicy
check(minimalPolicy.backoffMs == [100], "the backoff schedule an old document did write is kept")
check(minimalPolicy.connectTimeoutMs == 8000, "a timeout an old document did write is kept")
check(minimalPolicy.maxAutomaticAttempts == 3, "an absent policy integer takes the standard value")
check(minimalPolicy.sameSourceRetries == 2, "absent sameSourceRetries takes the standard value")
check(minimalPolicy.failedCooldownSeconds == 600, "absent failedCooldownSeconds takes the standard value")
check(minimalPolicy.bufferingThresholdMs == 30000, "absent bufferingThresholdMs takes the standard value")
// The defaults are only a read-side tolerance. A schedule is never invented, because
// deciding when to retry again is the user's or the standard policy's, not a decoder's.
expectThrows("a sourcePolicy with no backoffMs") {
    try LiveCatalogStateCodec.decode(mutated(
        "policy without backoffMs",
        from: minimalV1JSON,
        "\"backoffMs\":[100],",
        to: ""
    ))
}
let minimalText = encodedText(minimal, "minimal state")
check(
    minimalText.contains("\"refreshStatus\":\"idle\""),
    "a defaulted field is written on the next save, so the document is upgraded once and only once"
)
check(
    minimalText.contains("\"languages\":[]"),
    "a defaulted member list is written as the empty list it decoded to"
)
// The subtitle pair is the writer's asymmetry made visible. `subtitlesEnabled` is a plain
// non-optional Bool, so it is always spelled, and the next save upgrades an old document.
// `selectedSubtitleTrackId` goes through the synthesized `encodeIfPresent`, so a nil choice
// leaves no key at all - the documented difference from the Dart writer, which emits an
// explicit null. This assertion is what makes that difference a recorded contract instead of
// an unnoticed accident: if the Swift writer ever starts emitting the key, this fails.
check(
    minimalText.contains("\"subtitlesEnabled\":true"),
    "a defaulted subtitle preference is written on the next save, so the upgrade covers it too"
)
check(
    !minimalText.contains("\"selectedSubtitleTrackId\""),
    "an unmade subtitle choice writes no key here, which is the documented Swift/Dart text asymmetry"
)
check(
    decoded(minimalText, "minimal round trip") == minimal,
    "a minimal document survives a write/read cycle, so the upgrade is loss-free"
)

// MARK: - 5. Canonical text on write, including optional dates

let additiveText = encodedText(additive, "additive state")
check(
    additiveText.contains("\"createdAt\":\"2026-01-01T00:00:00.000Z\""),
    "a required date read from the seconds form is written with three fractional digits"
)
check(
    additiveText.contains("\"lastUpdatedAt\":\"2026-01-02T03:04:05.123Z\""),
    "an optional date is written through the canonical formatter, not as an epoch number"
)
check(
    additiveText.contains("\"lastSuccessfulRefresh\":\"2026-02-02T00:00:00.000Z\""),
    "the second optional playlist date is canonical too"
)
check(
    additiveText.contains("\"recentWatches\":[]"),
    "a newly written document always includes recentWatches"
)
check(
    additiveText.contains("\"sourcePolicy\""),
    "a newly written document always includes sourcePolicy"
)
check(
    additiveText.contains("\"rendererCapability\":\"Not Yet Verified\""),
    "a newly written document always includes rendererCapability"
)
check(
    additiveText.contains("\"subtitlesEnabled\":false"),
    "a subtitle choice the user made is written as the value it holds, not as the default"
)
check(
    additiveText.contains("\"selectedSubtitleTrackId\":\"s-2:sub:1\""),
    "an opaque track id round-trips through the document as text"
)
check(
    !additiveText.contains("\"watchedAt\""),
    "no watch records are invented for a document that had none"
)
// The strict half of the date contract: no timestamp may leave this codec as a bare
// number, because Dart writes text and task B3 compares the two ports' documents.
// Two guards, because each catches a different regression. The per-key guard is what a
// date-strategy mistake actually produces (`JSONEncoder`'s default writes a Double
// seconds-since-2001 for every `Date`), and it cannot be fooled by the document's other
// numbers. The fractional scan additionally catches an integer field that became a
// float, but must anchor on a value boundary: the naive `:[0-9]+\.[0-9]+` matches
// *inside* every canonical timestamp, because `T00:00:00.000` contains `:00.000`.
//
// Only fields this document holds a real value for are listed. `lastFailedPlaybackAt`
// is null in both sources and this encoder omits null keys (the Dart writer emits an
// explicit null; both decode to the same value, which is why B3 compares parsed values
// rather than text), so asserting its presence here would be a tautology.
let dateFieldNames = [
    "createdAt",
    "lastUpdatedAt",
    "lastSuccessfulRefresh",
    "lastSuccessfulPlaybackAt"
]
for name in dateFieldNames {
    check(
        additiveText.range(of: "\"\(name)\":[0-9]", options: .regularExpression) == nil,
        "the \(name) field is never written as a bare epoch number"
    )
    check(
        additiveText.contains("\"\(name)\":\""),
        "the \(name) field is written as canonical text"
    )
}
check(
    additiveText.range(of: #":[0-9]+\.[0-9]+[,}\]]"#, options: .regularExpression) == nil,
    "no numeric field in the document carries a fractional part"
)

let watchState = LiveCatalogState(
    schemaVersion: 1,
    playlists: [],
    members: [],
    sources: [],
    associations: [],
    preferences: [],
    recentWatches: [ChannelWatchRecord(channelId: "ch-1", watchedAt: Date(timeIntervalSince1970: 1_767_225_600))],
    logicalIdByMemberId: [:]
)
check(
    encodedText(watchState, "watch state").contains("\"watchedAt\":\"2026-01-01T00:00:00.000Z\""),
    "a watch record's timestamp is written canonically"
)
check(
    decoded(encodedText(watchState, "watch state round trip"), "watch state round trip") == watchState,
    "watch records survive a write/read cycle"
)
check(
    encodedText(LiveCatalogState.empty, "empty state").contains("\"schemaVersion\":1"),
    "the empty state writes the version it declares"
)

// MARK: - 6. Round trip preserves every record

let roundTrip = decoded(additiveText, "additive round trip")
check(roundTrip == additive, "encode then decode preserves the whole state")
check(roundTrip.playlists.count == additive.playlists.count, "playlist count preserved")
check(roundTrip.members == additive.members, "members preserved")
check(roundTrip.sources == additive.sources, "sources preserved")
check(roundTrip.associations == additive.associations, "associations preserved")
check(roundTrip.preferences == additive.preferences, "preferences preserved")
check(roundTrip.recentWatches == additive.recentWatches, "recent watches preserved")
check(roundTrip.logicalIdByMemberId == additive.logicalIdByMemberId, "member mapping preserved")

// MARK: - 7. A secret-backed address never reaches the document

let secretState = decoded(secretBackedSourceJSON, "secret-backed document")
check(secretState.sources.count == 1, "the secret-backed source decoded")
check(secretState.sources[0].streamUrl.isEmpty, "the secret-backed source holds no address")
let secretText = encodedText(secretState, "secret-backed state")
check(!secretText.contains("streamUrl"), "encoding omits streamUrl entirely when a secret reference exists")
check(
    secretText.contains("\"streamSecretRef\":\"secret:ccloud-live-s-secret\""),
    "encoding keeps the reference that replaces the address"
)
check(decoded(secretText, "secret-backed round trip") == secretState, "a secret-backed source round-trips")
expectDataCorrupted("a source with neither streamUrl nor streamSecretRef") {
    try LiveCatalogStateCodec.decode(Data(addresslessSourceJSON.utf8))
}
expectDataCorrupted("a null streamUrl without a secret reference") {
    try LiveCatalogStateCodec.decode(mutated(
        "null streamUrl",
        from: addresslessSourceJSON,
        "\"protocolHint\":\"hls\",",
        to: "\"streamUrl\":null,\"protocolHint\":\"hls\","
    ))
}

// MARK: - 8. Unknown or malformed documents fail closed, on read and on write

let schemaTwoData = mutated(
    "schemaVersion 2",
    from: additiveV1JSON,
    "\"schemaVersion\": 1,",
    to: "\"schemaVersion\": 2,"
)
expectSchemaError("a future schema version on read") {
    try LiveCatalogStateCodec.decode(schemaTwoData)
}
expectSchemaError("a future schema version on migrate") {
    try LiveCatalogMigration.migrate(schemaTwoData)
}
var futureState = additive
futureState.schemaVersion = 2
expectSchemaError("a future schema version on encode") {
    try LiveCatalogStateCodec.encode(futureState)
}
futureState.schemaVersion = 0
expectSchemaError("a zero schema version on encode") {
    try LiveCatalogStateCodec.encode(futureState)
}
check(
    LiveCatalogSchemaError.unsupportedVersion.message == "Unsupported live catalog schema",
    "the typed Swift error carries the exact text the Dart codec and the webOS port throw"
)
expectDataCorrupted("a string schemaVersion") {
    try LiveCatalogStateCodec.decode(mutated(
        "string schemaVersion",
        from: additiveV1JSON,
        "\"schemaVersion\": 1,",
        to: "\"schemaVersion\": \"1\","
    ))
}
expectDataCorrupted("a boolean schemaVersion") {
    try LiveCatalogStateCodec.decode(mutated(
        "boolean schemaVersion",
        from: additiveV1JSON,
        "\"schemaVersion\": 1,",
        to: "\"schemaVersion\": true,"
    ))
}
expectDataCorrupted("a fractional schemaVersion") {
    try LiveCatalogStateCodec.decode(mutated(
        "fractional schemaVersion",
        from: additiveV1JSON,
        "\"schemaVersion\": 1,",
        to: "\"schemaVersion\": 1.5,"
    ))
}
expectDataCorrupted("an absent schemaVersion") {
    try LiveCatalogStateCodec.decode(mutated(
        "absent schemaVersion",
        from: additiveV1JSON,
        "\"schemaVersion\": 1,",
        to: ""
    ))
}
expectDataCorrupted("malformed JSON text") {
    try LiveCatalogStateCodec.decode(Data("{ not json".utf8))
}
expectDataCorrupted("an empty document passed straight to decode") {
    try LiveCatalogStateCodec.decode(Data("".utf8))
}
expectDataCorrupted("a top-level array instead of an object") {
    try LiveCatalogStateCodec.decode(Data("[1,2,3]".utf8))
}
expectDataCorrupted("a top-level string instead of an object") {
    try LiveCatalogStateCodec.decode(Data("\"2026-01-01\"".utf8))
}

// MARK: - 9. The legacy media stores are never opened or rewritten

let favoritesPath = "\(fixtureDirectory)/macos-favorites.json"
let historyPath = "\(fixtureDirectory)/macos-history.json"
guard let favoritesBefore = FileManager.default.contents(atPath: favoritesPath),
      let historyBefore = FileManager.default.contents(atPath: historyPath) else {
    fail("the legacy migration fixtures must exist for this task to prove they stay untouched")
}
check(
    String(decoding: favoritesBefore, as: UTF8.self) == legacyFavoritesJSON,
    "macos-favorites.json still holds the legacy FavoriteEntry shape the plan pinned"
)
check(
    String(decoding: historyBefore, as: UTF8.self) == legacyHistoryJSON,
    "macos-history.json still holds the legacy HistoryEntry shape the plan pinned"
)
let legacyFavoritesArray = must("legacy favourites parse") {
    try JSONSerialization.jsonObject(with: favoritesBefore)
} as? [Any]
check(legacyFavoritesArray?.count == 1, "the legacy favourites document is still a one-entry array")
let legacyHistoryArray = must("legacy history parse") {
    try JSONSerialization.jsonObject(with: historyBefore)
} as? [Any]
check(legacyHistoryArray?.count == 1, "the legacy history document is still a one-entry array")
// Exercise every read and write path this task ships, then prove the legacy bytes are
// untouched. This harness performs no write, so a difference could only come from
// migration growing side effects into the catalog codec — which is precisely the
// behaviour task B4 must not acquire silently.
_ = must("migrate v1 after reading legacy fixtures") { try LiveCatalogMigration.migrate(Data(v1FixtureText.utf8)) }
_ = must("migrate additive") { try LiveCatalogMigration.migrate(Data(additiveV1JSON.utf8)) }
_ = must("encode additive after reading legacy fixtures") { try LiveCatalogMigration.encode(additive) }
check(
    FileManager.default.contents(atPath: favoritesPath) == favoritesBefore,
    "migration did not rewrite macos-favorites.json"
)
check(
    FileManager.default.contents(atPath: historyPath) == historyBefore,
    "migration did not rewrite macos-history.json"
)

// MARK: - 10. Snapshot and playback-context types serialize as declared

let logicalChannel = LogicalChannel(
    channelId: "ch-1",
    displayName: "IRIB 1",
    normalizedName: "irib 1",
    logoUrl: nil,
    category: "General",
    countryCode: "IR",
    languages: ["fa"],
    memberIds: ["m-1", "m-2"],
    sources: [firstSource, secondSource],
    favorite: true,
    hidden: false,
    userOrder: nil,
    automaticFailoverEnabled: true,
    sourcePolicy: SourcePolicy.standard,
    lastSuccessfulSourceId: "s-2"
)
let snapshot = UnifiedCatalogSnapshot(
    revision: 4,
    generatedAt: Date(timeIntervalSince1970: 1_767_225_600),
    playlists: additive.playlists,
    channels: [logicalChannel],
    issues: [CatalogIssue(code: "playlist_unreachable", message: "Playlist unreachable", line: 12)]
)
let snapshotData = must("snapshot encode") { try LiveCatalogStateCodec.makeEncoder().encode(snapshot) }
let snapshotText = String(decoding: snapshotData, as: UTF8.self)
check(
    snapshotText.contains("\"generatedAt\":\"2026-01-01T00:00:00.000Z\""),
    "a snapshot timestamp uses the same canonical text as persisted state"
)
check(
    snapshotText.contains("\"streamSecretRef\":\"secret:ccloud-live-s-2\""),
    "a snapshot carries the reference instead of the address"
)
// Two sources, one with an address and one held in a secret reference: a snapshot that
// only ever carried the secret-backed source would pass a blanket "no streamUrl text"
// check for the wrong reason. Here the plain sibling proves the key is written when it
// may be, so the count below measures the omission rule rather than its absence.
let streamUrlKeys = snapshotText.components(separatedBy: "\"streamUrl\"").count - 1
// The address is read back out of the parsed document instead of searching `snapshotText`
// for the URL: Foundation's JSON writer escapes forward slashes on Apple platforms — the
// same behaviour the API layer already strips at `Sources/Core/APIClient.swift:206` — so the
// encoded text holds `https:\/\/stream.example\/irib1.m3u8`. A substring test there would be
// measuring the writer's escaping rather than the contract, and a future Foundation that
// stops escaping would turn this red for a reason no user cares about. The parsed value is
// the contract; the escaping is encoding noise both readers undo.
let snapshotDocument = must("snapshot document parses") {
    try JSONSerialization.jsonObject(with: snapshotData)
}
let snapshotChannels = (snapshotDocument as? [String: Any])?["channels"] as? [[String: Any]]
let snapshotSources = snapshotChannels?.first?["sources"] as? [[String: Any]]
check(snapshotSources?.count == 2, "the persisted snapshot document carries both sources")
check(
    snapshotSources?[0]["streamUrl"] as? String == "https://stream.example/irib1.m3u8",
    "the snapshot keeps the address of the source that stores one"
)
check(
    snapshotSources?[1]["streamUrl"] == nil,
    "the snapshot writes no address value at all for the secret-backed source"
)
check(
    snapshotSources?[1]["streamSecretRef"] as? String == "secret:ccloud-live-s-2",
    "the secret-backed source keeps its reference in the persisted document"
)
check(
    streamUrlKeys == 1,
    "the snapshot writes one address key for its two sources, so the secret-backed one is omitted"
)
let snapshotRoundTrip = must("snapshot decode") {
    try LiveCatalogStateCodec.makeDecoder().decode(UnifiedCatalogSnapshot.self, from: snapshotData)
}
check(snapshotRoundTrip.revision == 4, "snapshot revision survived")
check(snapshotRoundTrip.channels.count == 1, "snapshot channel survived")
check(snapshotRoundTrip.channels[0].sources.count == 2, "snapshot source list survived")
check(snapshotRoundTrip.channels[0].memberIds == ["m-1", "m-2"], "snapshot member order survived")
check(snapshotRoundTrip.playlists.count == 2, "snapshot playlist list survived")
check(snapshotRoundTrip.issues[0].line == 12, "issue line number survived")
check(snapshotRoundTrip == snapshot, "a snapshot round-trips through the shared codec configuration")

let context = LivePlaybackContext(
    playlistId: "builtin:live",
    logicalChannelId: "ch-1",
    sourceIds: ["s-1", "s-2"],
    automaticFailoverEnabled: true,
    sourcePolicy: SourcePolicy.standard
)
let contextData = must("playback context encode") { try JSONEncoder().encode(context) }
check(
    must("playback context decode") { try JSONDecoder().decode(LivePlaybackContext.self, from: contextData) } == context,
    "the playback context round-trips"
)
check(context.sourceIds == ["s-1", "s-2"], "candidate order is preserved, which is how failover is specified")

let attempt = PlaybackAttemptContext(
    requestGeneration: "gen-1",
    playlistId: "builtin:live",
    logicalChannelId: "ch-1",
    sourceId: "s-1",
    attemptNumber: 1,
    stableMediaIdentity: "identity-1"
)
let staleAttempt = PlaybackAttemptContext(
    requestGeneration: "gen-0",
    playlistId: "builtin:live",
    logicalChannelId: "ch-1",
    sourceId: "s-1",
    attemptNumber: 1,
    stableMediaIdentity: "identity-1"
)
check(attempt != staleAttempt, "a superseded generation is distinguishable, so a stale player callback cannot commit state")
check(RendererSupport.supported.rawValue == "Supported", "the persisted capability labels are the contract's exact strings")
check(RendererSupport.partiallySupported.rawValue == "Partially Supported", "Partially Supported persists verbatim")
check(RendererSupport.unsupported.rawValue == "Unsupported", "Unsupported persists verbatim")
check(RendererSupport.notYetVerified.rawValue == "Not Yet Verified", "Not Yet Verified persists verbatim")

// MARK: - Multi-source playlist parser (task B2-S)

// The same bytes the Dart suite (B2-D) reads, so a difference in verdict is a difference in the
// platforms a user can actually move a catalog between. Everything below is pinned against the
// parsed object rather than encoded text: Foundation escapes `/` as `\/` in JSON, so a raw
// substring comparison could never be port-neutral (proof: `Sources/Core/APIClient.swift:206`).
let playlistFixtureDirectory = "\(repoRoot)/Tests/fixtures/multi-source"

func playlistFixture(_ name: String) -> String {
    let path = "\(playlistFixtureDirectory)/\(name)"
    guard let data = FileManager.default.contents(atPath: path) else {
        fail("missing fixture \(path)")
    }
    guard let text = String(data: data, encoding: .utf8) else {
        fail("fixture \(path) is not UTF-8")
    }
    return text
}

func issueCodes(_ issues: [CatalogIssue]) -> [String] {
    issues.map(\.code)
}

// MARK: identity hash

check(StableKeyHash.hash("same") == StableKeyHash.hash("same"),
      "stableKeyHash is deterministic across calls")
check(StableKeyHash.hash("same") != StableKeyHash.hash("different"),
      "stableKeyHash separates distinct inputs")
check(StableKeyHash.hash("same").count == 32, "the identity digest is 128 bits, rendered as 32 digits")
check(StableKeyHash.hash("same") == StableKeyHash.hash("same").lowercased(),
      "identity digits are lowercase, so a persisted id never depends on a platform's case rules")
check(StableKeyHash.hash("").count == 32, "the empty input still yields a full 32-digit value")
check(StableKeyHash.hash("") != StableKeyHash.hash("same"),
      "an unseeded accumulator cannot masquerade as the empty-input hash")
check(StableKeyHash.hash("پرس").count == 32, "non-ASCII input hashes over UTF-8 bytes")
check(StableKeyHash.hash("پرس") != StableKeyHash.hash("press"),
      "Persian and Latin spellings are distinct identities, not one folded key")

let hashSegments = stride(from: 0, to: 32, by: 8).map {
    String(Array(StableKeyHash.hash("segment-check"))[$0..<$0 + 8])
}
check(hashSegments.count == 4, "the digest is four eight-digit passes")
check(Set(hashSegments).count == 4,
      "all four FNV passes contribute, so a single-pass bug is visible: \(hashSegments)")

// Golden vectors. These lines exist so the webOS and Dart ports can pin the *same literals* rather
// than trusting that three independent implementations of one recipe agree; the values are printed
// from the runner, never transcribed from a developer machine.
for golden in ["", "playlist:valid", "پرس"] {
    print("golden stableKeyHash(\"\(golden)\") = \(StableKeyHash.hash(golden))")
}

// MARK: match key

check(LiveMatchKey.key("پرس تی‌وی") == LiveMatchKey.key("پرس تی وی"),
      "the match key folds ZWNJ into a separator")
check(LiveMatchKey.key("IRIB ۱") == LiveMatchKey.key("irib 1"),
      "the match key folds Persian digits, which Foundation's folding does not")
check(LiveMatchKey.key("  Press-TV  ") == "press tv", "the match key drops punctuation and edges")
check(LiveMatchKey.key("Press TV (720p)") == "press tv 720p",
      "the match key folds separators but deliberately does not strip quality noise")
check(LiveMatchKey.key(LiveTVM3UText.displayName("Press TV (720p)")) == "press tv",
      "so the shared display-name rule is what removes the quality token before matching")

// MARK: parsePlaylist

let validText = playlistFixture("valid.m3u")
let valid = LivePlaylistParser.parse(playlistID: "playlist:valid", text: validText, baseURL: nil)
check(valid.contentHash == StableKeyHash.hash(validText),
      "contentHash is the identity of the exact decoded bytes")
check(valid.inputBytes == validText.utf8.count, "inputBytes counts UTF-8 bytes, not characters")

// §64.4 item 5 (task #133), this port's half. No astral-plane vector is added to
// `Tests/fixtures/subtitle-tracks/recipe_vectors.json`, because a shared four-byte pin would freeze one port's byte
// model as the other two's bug: the webOS encoder spells a lone surrogate as the CESU-8 three-byte form
// (`webos_app/app/js/playlist_parser.js:124-126`), Dart's `utf8.encode` refuses unpaired surrogates outright
// (`flutter_app/lib/core/identity_hash.dart:34`), and this port hashes whatever its `String` ended up holding — the
// "defined Swift-side byte form but no defined contractual one" §71 recorded above. Well-formed astral scalars are
// not in dispute (all three encoders cost them four bytes), so what each port pins is the invariant that actually
// holds everywhere: the digest is a pure function of that port's own encoded bytes.
let astralText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"Astro.ir\",Astro TV \u{1F600}\nhttps://astral.example/one.m3u8\n"
let astralOnce = LivePlaylistParser.parse(playlistID: "playlist:astral", text: astralText, baseURL: nil)
let astralTwice = LivePlaylistParser.parse(playlistID: "playlist:astral", text: astralText, baseURL: nil)
check(astralOnce.contentHash == StableKeyHash.hash(astralText),
      "the digest is this port hashing these exact bytes, not a re-encoding of them")
check(astralOnce.contentHash == astralTwice.contentHash, "the same bytes digest the same way twice")
check(astralOnce.inputBytes == astralText.utf8.count, "the byte cost is the encoder this port uses")
check(astralOnce.format == .m3uChannelList && astralOnce.channels.count == 1,
      "the astral document really parsed, so the digest claim is not about a refused payload")
let astralShifted = LivePlaylistParser.parse(
    playlistID: "playlist:astral",
    text: astralText.replacingOccurrences(of: "\u{1F600}", with: "\u{1F601}"),
    baseURL: nil
)
check(astralShifted.contentHash != astralOnce.contentHash, "bytes that differ are a different digest")
check(astralShifted.inputBytes == astralOnce.inputBytes,
      "and the digest moved without the byte count, so length is not the identity doing the work")
check(valid.format == .m3uChannelList, "a headed channel list is classified as one")
check(!valid.truncated, "a fixture inside every ceiling is not reported as partial")
check(valid.channels.count == 3, "the valid fixture yields three channels")
check(valid.channels.first?.providerChannelId == "PressTV",
      "the `@quality` marker and the country suffix are stripped from provider identity")
check(valid.channels.first?.countryCode == "IR", "the country comes from the tvg-id suffix")
check(valid.channels.first?.streamUrls.count == 2, "quality variants stay two separate addresses")
check(valid.channels.first?.logoUrl == "https://img.example/press.png", "tvg-logo survives")
check(valid.channels.last?.languages.isEmpty == true,
      "a row without tvg-language invents no language")
check(valid.channels.first?.displayName == "Press TV", "the display name drops the quality token")
check(valid.channels.first?.tvgId == "PressTV.ir",
      "the untouched tvg-id survives for identity review")
check(valid.channels.first?.line == 2, "line numbers are 1-based physical lines")
check(valid.channels.last?.providerChannelId == "MusicTV", "the third row keeps its own id")
check(valid.channels.last?.streamUrls == ["https://music.example/live.m3u8"],
      "a single address stays single")
check(valid.channels.first?.languages == ["English"], "tvg-language is parsed, not guessed")
check(valid.channels.map { $0.countryCode ?? "" } == ["IR", "IR", "IR"],
      "every fixture row states Iran in its own tvg-id")
check(valid.issues.isEmpty, "a clean playlist reports no issues")

let empty = LivePlaylistParser.parse(
    playlistID: "playlist:empty", text: playlistFixture("empty.m3u"), baseURL: nil
)
check(empty.format == .empty, "a header-only document is empty rather than invalid")
check(empty.channels.isEmpty && empty.issues.isEmpty,
      "an empty catalog is invented from nothing, with no phantom issues")
check(!empty.truncated, "eight bytes cross no ceiling")

let hls = LivePlaylistParser.parse(
    playlistID: "playlist:hls", text: playlistFixture("hls-master.m3u8"), baseURL: nil
)
check(hls.format == .hlsMediaManifest,
      "an HLS master manifest is classified, not imported as channels")
check(hls.issues.first?.code == "unsupportedMediaManifest" && hls.issues.count == 1,
      "the manifest refusal is one named issue, not a silent empty list")
check(hls.channels.isEmpty, "no channel is invented from a media manifest")
// Round C pinned the refusal's remaining shape on all three ports, because any change to it is a change to what a
// user reads when they hand the app a master playlist. The message literal is byte-identical across Swift, Dart and
// webOS — that identity is the contract — and the last line says the new recognition branch touches the refusal path
// not at all: a document with no subtitle line still reports none, and one classified as a manifest still reports
// nothing else.
check(hls.issues.first?.line == 1, "the refusal is about the whole document, so it is charged to line 1")
check(hls.issues.first?.message == "playlist for playlist:hls is an HLS media manifest, not an M3U channel list, "
      + "so no channels were imported", "the refusal text is the shared literal, not a per-port paraphrase")
check(hls.subtitleRenditionCount == 0, "the master fixture spells no subtitle line, and classification invents none")

// §64.4 defect 1, pinned at the seam the defect lived at: the header gate is evaluated first on all three ports,
// so a document that spells `#EXT-X-STREAM-INF` without ever spelling `#EXTM3U` answers `.invalid`. Before the fix
// the manifest refusal ran first and reported a media-manifest format for a file that claims no M3U format at all.
// Both documents below are inline literals, because no byte under Tests/fixtures/** may move to serve a test.
let headerlessMaster = LivePlaylistParser.parse(
    playlistID: "playlist:none",
    text: "#EXT-X-STREAM-INF:BANDWIDTH=1000\nhttps://master.example/only.m3u8\n",
    baseURL: nil
)
check(headerlessMaster.format == .invalid, "an unheaded document is invalid, not a manifest")
check(issueCodes(headerlessMaster.issues) == ["malformedEntry"],
      "and it reports the header defect and nothing else")
check(headerlessMaster.issues.first?.line == 1, "charged to the document, not to the variant line")
check(headerlessMaster.channels.isEmpty, "nothing is imported from a file that is not an M3U list")
check(headerlessMaster.subtitleRenditionCount == 0, "the reorder invents no rendition count")

// §64.4 defect 2: the refusal is appended to what the scan already collected instead of replacing it. The line
// ceiling is the only issue a master can acquire before the refusal — every other code needs an `#EXTINF` row open,
// and an `#EXTINF` row would make the document a channel list rather than a manifest — so this is the pair the old
// `issues: [unsupportedMediaManifest]` return literally could not express.
let dirtyMaster = "#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1000\nhttps://master.example/only.m3u8\n"
    + String(repeating: "filler\n", count: 200_000)
let refusedMaster = LivePlaylistParser.parse(
    playlistID: "playlist:dirty", text: dirtyMaster, baseURL: nil
)
check(refusedMaster.format == .hlsMediaManifest,
      "the manifest answer still stands, it is just no longer alone")
check(issueCodes(refusedMaster.issues) == ["limitExceeded", "unsupportedMediaManifest"],
      "the ceiling trip survives the refusal instead of being discarded by it")
check(refusedMaster.issues.first?.line == 200_000,
      "the collected issue keeps its own line rather than the document-level one")
check(refusedMaster.issues.last?.line == 1, "and the refusal stays the document-level issue")
check(refusedMaster.issues.last?.message == "playlist for playlist:dirty is an HLS media manifest, "
      + "not an M3U channel list, so no channels were imported",
      "the appended refusal still states the shared literal, with the case playlist id in it")
check(refusedMaster.truncated, "a refusal after a truncation is still a partial parse")
check(refusedMaster.channels.isEmpty, "and nothing is imported either way")

let malformed = LivePlaylistParser.parse(
    playlistID: "playlist:malformed", text: playlistFixture("malformed.m3u"), baseURL: nil
)
check(malformed.format == .m3uChannelList, "one good row keeps the document a channel list")
check(malformed.channels.count == 1, "exactly one channel survives the malformed fixture")
check(malformed.channels.first?.displayName == "Good TV", "the surviving row is the well-formed one")
for code in ["missingName", "missingStream", "malformedEntry", "invalidUrl"] {
    check(issueCodes(malformed.issues).contains(code),
          "the malformed fixture reports \(code)")
}
check(malformed.issues.allSatisfy { ($0.line ?? 0) > 0 },
      "every issue names a physical line, because the UI has to say which row broke")

let twinText = "#EXTM3U\n"
    + "#EXTINF:-1 ,Twin TV\nhttps://twin.example/a.m3u8\n"
    + "#EXTINF:-1 ,Twin TV\nhttps://twin.example/b.m3u8\n"
let twin = LivePlaylistParser.parse(playlistID: "playlist:twin", text: twinText, baseURL: nil)
check(twin.channels.count == 2,
      "identity rule 2: two id-less rows of one name stay two channels")
check(twin.channels.first?.providerChannelId != twin.channels.last?.providerChannelId,
      "the fallback key carries an occurrence index, so twins cannot collapse")
check(twin.channels.first?.providerChannelId.hasPrefix("fallback:") == true,
      "a fallback identity is visibly a fallback")
let twinRegistry = LiveSourceRegistry.register(
    parsed: twin, playlistId: "playlist:twin", providerNamespace: "fixture:provider"
)
check(twinRegistry.members.count == 2 && twinRegistry.sources.count == 2,
      "the registry keeps the twins separate all the way to sources")
check(twinRegistry.members.first?.memberId != twinRegistry.members.last?.memberId,
      "two fallback members never share an id")

let relText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"Rel.ir\",Rel TV\nstream.m3u8\n"
let relNoBase = LivePlaylistParser.parse(playlistID: "playlist:rel", text: relText, baseURL: nil)
check(relNoBase.channels.isEmpty, "a relative address without a base is not a channel")
check(issueCodes(relNoBase.issues).contains("invalidUrl"),
      "and the refusal is named rather than dropped")
let relWithBase = LivePlaylistParser.parse(
    playlistID: "playlist:rel", text: relText,
    baseURL: URL(string: "https://cdn.example/live/index.m3u8")
)
check(relWithBase.channels.first?.streamUrls == ["https://cdn.example/live/stream.m3u8"],
      "a relative address resolves against the HTTP(S) base the playlist was fetched from")
check(relWithBase.issues.isEmpty, "resolution is not an error")
let relFileBase = LivePlaylistParser.parse(
    playlistID: "playlist:rel", text: relText, baseURL: URL(string: "file:///tmp/index.m3u8")
)
check(relFileBase.channels.isEmpty,
      "a local base must not smuggle a relative path into a playable URL")
check(issueCodes(relFileBase.issues).contains("invalidUrl"), "and it says so")

let bigRows = (0..<50_001).map {
    "#EXTINF:-1 tvg-id=\"C\($0).ir\",Channel \($0)\nhttps://cdn.example/\($0).m3u8\n"
}.joined()
let memberCeiling = LivePlaylistParser.parse(
    playlistID: "playlist:large", text: "#EXTM3U\n\(bigRows)", baseURL: nil
)
check(memberCeiling.channels.count == 50_000,
      "the member ceiling keeps the permitted prefix instead of failing the playlist")
check(memberCeiling.truncated, "a truncated parse always says so")
check(issueCodes(memberCeiling.issues).contains("limitExceeded"),
      "the ceiling is reported as limitExceeded")

let manyURLs = (0..<101).map { "https://cdn.example/\($0).m3u8" }.joined(separator: "\n")
let urlCeiling = LivePlaylistParser.parse(
    playlistID: "playlist:many",
    text: "#EXTM3U\n#EXTINF:-1 tvg-id=\"Many.ir\",Many TV\n\(manyURLs)\n",
    baseURL: nil
)
check(urlCeiling.channels.first?.streamUrls.count == 100,
      "the per-member URL ceiling keeps the first hundred addresses")
check(urlCeiling.truncated && issueCodes(urlCeiling.issues).contains("limitExceeded"),
      "the dropped hundred-and-first address is visible")

let padding = (0..<200_001).map { "# pad \($0)" }.joined(separator: "\n")
let lineCeiling = LivePlaylistParser.parse(
    playlistID: "playlist:lines",
    text: "#EXTM3U\n\(padding)\n#EXTINF:-1 tvg-id=\"Late.ir\",Late TV\n"
        + "https://cdn.example/late.m3u8\n",
    baseURL: nil
)
check(lineCeiling.truncated && issueCodes(lineCeiling.issues).contains("limitExceeded"),
      "the physical-line ceiling stops the scan and reports it")
check(lineCeiling.channels.isEmpty,
      "a row past the line ceiling is not imported, because its line number would be a lie")

let filler = String(repeating: "x", count: 10 * 1024 * 1024 + 16)
let oversized = LivePlaylistParser.parse(
    playlistID: "playlist:huge", text: "#EXTM3U\n\(filler)", baseURL: nil
)
check(oversized.channels.isEmpty, "a ten-mebibyte payload is refused, not parsed")
check(issueCodes(oversized.issues).contains("oversizedInput"),
      "oversizedInput is its own code, so a size problem never looks like a limit trip")
check(oversized.truncated && oversized.contentHash.isEmpty,
      "refused bytes are not hashed, because there is no imported content to key")

let headerless = LivePlaylistParser.parse(
    playlistID: "playlist:none", text: "https://cdn.example/orphan.m3u8\n", baseURL: nil
)
check(headerless.format == .invalid, "a document without #EXTM3U is not a channel list")
check(headerless.channels.isEmpty, "no orphan address becomes a channel")
check(issueCodes(headerless.issues).contains("malformedEntry"), "the header is a content issue")

// MARK: subtitle rendition recognition (task #106 Round C)

// Round C is a contract round, not a feature. `#EXT-X-MEDIA` now has its own branch inside the comment skip instead
// of being invisible, and the only thing that leaves the parser is a document-level count. Nothing here should be
// read as subtitles becoming playable: `parse` has no production call site on any port — Swift production code uses
// only this module's URL helpers — and the live M3U entry remains `LiveTVM3U.parse` at
// `Sources/Core/LiveTVM3UClient.swift:66`. So no playlist a user can reach changed behaviour. The bytes are the
// shared fixture the Dart and webOS suites read, so a verdict difference is still a platform difference, and every
// assertion is against the parsed object rather than encoded text for the `\/` reason stated at the top of this
// section.
let renditionText = playlistFixture("subtitle-renditions.m3u")
let renditions = LivePlaylistParser.parse(
    playlistID: "playlist:renditions", text: renditionText, baseURL: nil
)
// The load-bearing half of the new branch: counting a subtitle tag must not read as a variant stream. Only
// `#EXT-X-STREAM-INF` classifies a document, and this fixture spells none, so a parser that conflated the two would
// answer `.hlsMediaManifest` here and the three rows would vanish from the catalog.
check(renditions.format == .m3uChannelList, "a rendition tag does not turn a channel list into a master manifest")
check(renditions.issues.isEmpty, "three complete rows leave nothing to report: \(issueCodes(renditions.issues))")
check(renditions.channels.count == 3, "the rendition fixture parses to three channels, tags notwithstanding")
check(renditions.channels.map { $0.providerChannelId } == ["SubTV", "PlainTV", "BareTV"],
      "each tvg-id is identity on its own, and no rendition group contributes to one")
check(renditions.channels.map { $0.line } == [2, 7, 9],
      "a skipped tag line moves no row's physical line, which is the number the UI quotes back")
check(!renditions.truncated, "nothing in the rendition fixture crosses a ceiling")
// Two lines spell `TYPE=SUBTITLES`. The `AUDIO` line and the line with no `TYPE` are not subtitles, so a parser that
// counted every `#EXT-X-MEDIA` would answer three and one that matched the enum loosely would answer more.
check(renditions.subtitleRenditionCount == 2, "only the spelled subtitle enum is counted, not the whole tag family")

// Non-carriage. The sentinels are slash-free path segments the fixture puts inside its rendition URIs, so an absence
// check here is exact without naming a host or a channel in the message, and it survives JSON escaping downstream.
let renditionSentinels = ["qsubrendition8", "qaudio9", "qnotype7", "qsubrendition3"]
let renditionTagText = ["Untyped", "Persian", "Arabic"]
let renditionURLs = renditions.channels.flatMap { $0.streamUrls }
check(renditionURLs.count == 3, "one address per row, so the playable list gained nothing from the tags")
for token in renditionSentinels {
    check(!renditionURLs.contains(where: { $0.contains(token) }),
          "a parsed row carries a rendition reference: \(token)")
}
check(renditionURLs == [
    "https://sub.example/live.m3u8",
    "https://plain.example/live.m3u8",
    "https://bare.example/qbarestem.m3u8"
], "the accepted-EXTINF behavior is unchanged: a tag between a header and its address is neither a stream nor a block")

let renditionRegistry = LiveSourceRegistry.register(
    parsed: renditions, playlistId: "playlist:renditions", providerNamespace: "fixture:provider"
)
check(renditionRegistry.members.count == 3, "the rendition rows mint three members")
check(renditionRegistry.sources.count == 3, "and three sources, so the registry invented no fourth address")
check(renditionRegistry.issues.isEmpty, "and nothing to report at the registry layer")
for token in renditionSentinels {
    check(!renditionRegistry.sources.contains(where: { $0.streamUrl.contains(token) }),
          "a registered source carries a rendition reference: \(token)")
}

// The persisted seam: a document written from this parse is what a restart reads back, so a rendition reference that
// reached it would outlive the playlist fetch. The tag's own attribute text is checked with the URIs because a member
// record is built from `#EXTINF` alone, and any of those words in the document means a rendition line was read as a
// row. The count is deliberately *not* a persisted field: no schema key was reserved for it, because inventing one
// would be a schema change inside a contract round.
let renditionState = LiveCatalogState(
    schemaVersion: 1,
    playlists: [],
    members: renditionRegistry.members,
    sources: renditionRegistry.sources,
    associations: [],
    preferences: [],
    recentWatches: [],
    logicalIdByMemberId: [:]
)
let renditionDocument = encodedText(renditionState, "rendition state")
for token in renditionSentinels + renditionTagText {
    check(!renditionDocument.contains(token), "the saved document holds \(token)")
}
check(!renditionDocument.contains("subtitleRenditionCount"),
      "no persisted field was invented for a parse-time figure")
// NB-2 (task #133): the round trip used to be judged by `sources.count == 3`, which a decode could satisfy while
// returning three *different* addresses, or the same three in another order. `LiveCatalogStateCodec.normalize` maps
// arrays in place and synthesized `Codable` decoding preserves JSON array order, so position is part of the contract
// being asserted here — and the Dart seam already pins the same list form (`channels.map` of `streamUrls` in
// `playlist_parser_test.dart`), so
// the two ports now refuse the same defect. The count claim is not lost: a list of the same addresses in the same
// order is necessarily the same length.
let renditionRoundTrip = decoded(renditionDocument, "rendition document round trip")
check(renditionRoundTrip.sources.map(\.streamUrl) == renditionRegistry.sources.map(\.streamUrl),
      "each address survives a write and read cycle in its own position, so a reordering or substituting decode is red")

// MARK: registerParsedPlaylist

let duplicatesRegistry = LiveSourceRegistry.register(
    parsed: LivePlaylistParser.parse(
        playlistID: "playlist:duplicates",
        text: playlistFixture("duplicates.m3u"),
        baseURL: nil
    ),
    playlistId: "playlist:duplicates",
    providerNamespace: "fixture:provider"
)
check(duplicatesRegistry.members.count == 2, "two ids are two members")
check(duplicatesRegistry.sources.count == 3, "three addresses are three sources")
check(duplicatesRegistry.sources.map(\.priority) == [0, 1, 0],
      "priority restarts for each member, so the second channel still has a primary")
check(duplicatesRegistry.sources.allSatisfy { $0.health == .unverified },
      "parsing a playlist is not evidence that a stream plays")
check(duplicatesRegistry.sources.allSatisfy { $0.rendererCapability == .notYetVerified },
      "no renderer capability is claimed without recorded playback evidence")
check(duplicatesRegistry.sources.allSatisfy { !$0.sourceId.contains("https://") },
      "an identifier never embeds the raw address it was built from")
let dupFirstMemberId = "member:" + StableKeyHash.hash(
    "playlist:duplicates\nprovider\nfixture:provider\nDup"
)
check(duplicatesRegistry.members.first?.memberId == dupFirstMemberId,
      "identity rule 1 is spelled out, because the ports paste these exact seeds")
check(duplicatesRegistry.sources.first?.sourceId
    == "source:" + StableKeyHash.hash(
        "\(dupFirstMemberId)\nurl\nhttps://dup.example/a.m3u8"
    ),
    "identity rule 3 keys on the canonical address")
check(duplicatesRegistry.sources.first?.channelId == dupFirstMemberId,
      "identity rule 4: a new logical channel uses its member id")
check(duplicatesRegistry.sources.first?.memberId == dupFirstMemberId,
      "the source records the member it came from")
check(duplicatesRegistry.sources.first?.playlistId == "playlist:duplicates"
    && duplicatesRegistry.sources.first?.providerNamespace == "fixture:provider",
    "a source keeps its real playlist and namespace ownership")
check(duplicatesRegistry.sources.first?.origin == .playlist,
      "a parsed address is a playlist origin, not a user addition")
check(duplicatesRegistry.sources.first?.enabled == true,
      "a fresh source is enabled but unverified")
check(duplicatesRegistry.sources.first?.streamUrl == "https://dup.example/a.m3u8"
    && duplicatesRegistry.sources.first?.streamSecretRef == nil,
    "a plaintext address is stored in streamUrl and never in a secret reference")
check(duplicatesRegistry.sources.first?.lastSuccessfulPlaybackAt == nil
    && duplicatesRegistry.sources.first?.lastFailedPlaybackAt == nil,
    "no playback history is invented at parse time")
check(duplicatesRegistry.members.first?.normalizedName == "dup tv",
      "the match key is stored beside the display name")
check(duplicatesRegistry.members.first?.displayName == "Dup TV"
    && duplicatesRegistry.members.first?.group == "News"
    && duplicatesRegistry.members.first?.countryCode == "IR",
    "the member keeps what the playlist stated")
check(duplicatesRegistry.members.first?.ordinal == 0
    && duplicatesRegistry.members.last?.ordinal == 1,
    "ordinals preserve source position so user order survives a refresh")
check(duplicatesRegistry.members.first?.providerChannelId == "Dup",
      "identity keys on the stripped provider id")
check(duplicatesRegistry.members.first?.tvgId == "Dup.ir",
      "while the member still records the raw attribute, so an `@SD` feed is recognisable")
check(duplicatesRegistry.sources.first?.label == "منبع اصلی",
      "the first source of a member is named in Persian")
check(duplicatesRegistry.sources[1].label == "منبع ۲",
      "later sources are counted with Persian digits")
check(duplicatesRegistry.sources.last?.label == "منبع اصلی",
      "counting restarts per member")
check(duplicatesRegistry.issues.isEmpty, "a clean registration reports no issues")

let hintText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"Hints.ir\",Hints TV\n"
    + "https://cdn.example/a.m3u8\nhttps://cdn.example/b.mpd\n"
    + "https://cdn.example/c.MP4?x=M3U8\nhttps://cdn.example/d.m3u8?sig=1\n"
    + "https://cdn.example/stream\n"
let hintRegistry = LiveSourceRegistry.register(
    parsed: LivePlaylistParser.parse(playlistID: "playlist:hint", text: hintText, baseURL: nil),
    playlistId: "playlist:hint",
    providerNamespace: "fixture:provider"
)
check(hintRegistry.sources.map(\.protocolHint) == ["hls", "dash", "mp4", "hls", "unknown"],
      "the hint comes from the canonical path extension only, never from the query")

check(LivePlaylistParser.canonicalStreamURL("HTTPS://CDN.Example:443/Live.A.m3u8?Q=1")
    == "https://cdn.example/Live.A.m3u8?Q=1",
    "canonicalization folds scheme and host only: path case is case-sensitive on CDNs")
check(LivePlaylistParser.canonicalStreamURL("http://cdn.example:80/a.m3u8")
    == "http://cdn.example/a.m3u8",
    "a default port is the same origin as no port, so keeping both would double every list")
check(LivePlaylistParser.canonicalStreamURL("https://cdn.example/a.m3u8#top") == nil,
    "a fragment is refused rather than stripped, because two rows would silently merge")
check(LivePlaylistParser.canonicalStreamURL("ftp://cdn.example/a.m3u8") == nil,
    "only HTTP(S) is playable on this build")
check(LivePlaylistParser.canonicalStreamURL("not a url") == nil,
    "an unparseable address is refused, not stored")
check(LivePlaylistParser.canonicalStreamURL("https://cdn.example") == nil,
    "no path means no manifest to play")
check(LivePlaylistParser.canonicalStreamURL("https://user:pass@cdn.example/a.m3u8") == nil,
    "userinfo is a credential, not part of a canonical address")

check(LivePlaylistParser.isSensitiveURL("https://user:pass@cdn.example/a.m3u8"),
      "userinfo makes an address sensitive")
check(LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?token=abc")
    && LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?Key=abc"),
      "credential query keys are matched case-insensitively")
check(LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?x=1&Signature=abc"),
      "any credential-looking key in the query marks the address")
check(!LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8;Signature=abc"),
      "a query only begins at `?`, so a path parameter is not a credential")
check(LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?auth=1")
    && LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?credential=x")
    && LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?password=x"),
      "the whole canonical key set is recognised")
check(!LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?quality=720")
    && !LivePlaylistParser.isSensitiveURL("https://cdn.example/monkey.m3u8")
    && !LivePlaylistParser.isSensitiveURL("https://cdn.example/a.m3u8?monkey=1"),
      "matching is on exact keys, or a legitimate `monkey` channel would silently disappear")

let credentialText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"Secret.ir\",Secret TV\n"
    + "https://cdn.example/a.m3u8?token=abc\nhttps://cdn.example/b.m3u8\n"
let secretRegistry = LiveSourceRegistry.register(
    parsed: LivePlaylistParser.parse(playlistID: "playlist:secret", text: credentialText, baseURL: nil),
    playlistId: "playlist:secret",
    providerNamespace: "fixture:provider"
)
check(secretRegistry.sources.count == 1
    && secretRegistry.sources.first?.streamUrl == "https://cdn.example/b.m3u8"
    && secretRegistry.sources.first?.priority == 0,
    "a credential-bearing address never becomes a plaintext stream URL")
check(issueCodes(secretRegistry.issues).contains("secretStorageUnavailable"),
      "and it is refused with the honest code: the row parsed fine, only the store is missing")

let caseText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"Same.ir\",Same TV\n"
    + "https://cdn.example/a.m3u8\nHTTPS://CDN.Example/a.m3u8\n"
let caseRegistry = LiveSourceRegistry.register(
    parsed: LivePlaylistParser.parse(playlistID: "playlist:case", text: caseText, baseURL: nil),
    playlistId: "playlist:case",
    providerNamespace: "fixture:provider"
)
check(caseRegistry.members.count == 1 && caseRegistry.sources.count == 1,
      "two spellings of one origin are one source")
check(caseRegistry.issues.isEmpty,
      "deduplicating is not an error and not a ceiling, so it must report nothing")
check(caseRegistry.sources.first?.streamUrl == "https://cdn.example/a.m3u8"
    && LivePlaylistParser.canonicalStreamURL(caseRegistry.sources.first!.streamUrl)
        == caseRegistry.sources.first?.streamUrl,
      "canonicalization is idempotent, or a refresh would mint a new sourceId and lose history")
check(caseRegistry.sources.first?.sourceId
    == "source:" + StableKeyHash.hash(
        "\(caseRegistry.members.first!.memberId)\nurl\nhttps://cdn.example/a.m3u8"
    ),
    "the deduplicated source keeps the canonical identity")

let longURL = "https://cdn.example/" + String(repeating: "a", count: 8_193) + ".m3u8"
let longText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"Long.ir\",Long TV\n\(longURL)\n"
    + "https://cdn.example/ok.m3u8\n"
let longParsed = LivePlaylistParser.parse(playlistID: "playlist:urltoolong", text: longText, baseURL: nil)
let longRegistry = LiveSourceRegistry.register(
    parsed: longParsed, playlistId: "playlist:urltoolong", providerNamespace: "fixture:provider"
)
check(longRegistry.sources.count == 1
    && longRegistry.sources.first?.streamUrl == "https://cdn.example/ok.m3u8",
    "an over-long URL is dropped whole, never truncated into a plausible wrong address")
check(longParsed.truncated && issueCodes(longParsed.issues).contains("limitExceeded"),
      "and dropping it makes the parse partial, which the result must admit")

let pureFirst = LiveSourceRegistry.register(
    parsed: valid, playlistId: "playlist:valid", providerNamespace: "builtin:ccloud"
)
let pureSecond = LiveSourceRegistry.register(
    parsed: valid, playlistId: "playlist:valid", providerNamespace: "builtin:ccloud"
)
check(pureFirst.members.map(\.memberId) == pureSecond.members.map(\.memberId)
    && pureFirst.sources.map(\.sourceId) == pureSecond.sources.map(\.sourceId),
    "the registry is a pure function of one parse result, so a refresh cannot reshuffle identity")
let otherNamespace = LiveSourceRegistry.register(
    parsed: valid, playlistId: "playlist:valid", providerNamespace: "builtin:other"
)
check(otherNamespace.members.first?.memberId != pureFirst.members.first?.memberId,
    "a different namespace must not merge its identically-named channels")
check(!pureFirst.sources.isEmpty
    && pureFirst.sources.allSatisfy { $0.streamSecretRef == nil }
    && pureFirst.sources.allSatisfy { $0.health != .available }
    && pureFirst.members.allSatisfy { $0.providerNamespace == "builtin:ccloud" },
    "no secret reference, no capability claim and no ownership leak on a clean parse")

let emptyRegistry = LiveSourceRegistry.register(
    parsed: empty, playlistId: "playlist:empty", providerNamespace: "fixture:provider"
)
check(emptyRegistry.members.isEmpty && emptyRegistry.sources.isEmpty
    && emptyRegistry.issues.isEmpty,
    "a playlist with no usable row registers nothing at all")

// MARK: - Task B3-S: logical channel identity, unified view, built-in adapter
//
// B3-D established that a logical channel, its candidate scoring and its unified view are wire-visible
// behaviour, so the Swift port has to agree with `flutter_app/lib/core/` on *outcomes* rather than on
// implementation shape. Every case below mirrors a case the Dart suite pins — the same ladder scores,
// the same evidence tags, the same refusal order, the same projections — while the Swift-only
// differences (a value copy instead of Dart's `copyWith`, plain arrays instead of
// `List.unmodifiable`) are asserted through their observable consequence instead of their mechanism.

/// The Dart suite distinguishes five refusal reasons; one shared catch-all would let a wrong validation
/// order pass quietly, so this helper names the expected code the way `expectSchemaError` names the
/// schema error above.
func expectIdentityError(
    _ label: String,
    _ code: ChannelIdentityError,
    line: Int = #line,
    _ body: () throws -> Any?
) {
    assertionsRun += 1
    do {
        _ = try body()
    } catch let error as ChannelIdentityError {
        if error == code { return }
        fail("\(label) threw \(error.message) instead of \(code.message)", line: line)
    } catch {
        fail("\(label) threw \(error) instead of ChannelIdentityError", line: line)
    }
    fail("\(label) did not throw", line: line)
}

let identityNow = Date(timeIntervalSince1970: 1_767_225_600)

func identityPlaylist(_ id: String, enabled: Bool = true) -> PlaylistRecord {
    PlaylistRecord(
        playlistId: id,
        name: id,
        sourceType: .remoteUrl,
        locationRef: "https://cdn.example/\(id).m3u",
        enabled: enabled,
        createdAt: identityNow,
        lastUpdatedAt: nil,
        lastSuccessfulRefresh: nil,
        refreshStatus: .ready,
        lastErrorCode: nil,
        channelCount: 0,
        parsingVersion: 1
    )
}

/// Member rows are built with `normalizedName` from the same fold the production catalog uses, so these
/// checks exercise the scoring rules rather than a hand-written guess at what the fold produces.
func identityMember(
    _ id: String,
    name: String,
    playlistId: String = "playlist:a",
    namespace: String = "famelack",
    providerId: String = "",
    country: String? = nil,
    logo: String? = nil,
    group: String? = nil,
    ordinal: Int = 0
) -> ChannelMember {
    ChannelMember(
        memberId: id,
        playlistId: playlistId,
        providerNamespace: namespace,
        providerChannelId: providerId,
        displayName: name,
        normalizedName: LiveMatchKey.key(name),
        logoUrl: logo,
        group: group,
        countryCode: country,
        languages: ["fas"],
        tvgId: providerId.isEmpty ? nil : providerId,
        ordinal: ordinal
    )
}

func identitySource(
    _ id: String,
    channelId: String,
    memberId: String,
    playlistId: String = "playlist:a",
    namespace: String = "famelack",
    priority: Int = 0,
    url: String? = nil,
    enabled: Bool = true,
    tracks: [SubtitleTrackDescriptor] = []
) -> ChannelSourceRecord {
    ChannelSourceRecord(
        sourceId: id,
        channelId: channelId,
        memberId: memberId,
        playlistId: playlistId,
        providerNamespace: namespace,
        label: "منبع \(PersianNumber.string(priority + 1))",
        streamUrl: url ?? "https://cdn.example/\(id).m3u8",
        streamSecretRef: nil,
        protocolHint: "m3u8",
        rendererCapability: .notYetVerified,
        origin: .playlist,
        priority: priority,
        enabled: enabled,
        health: .unverified,
        lastSuccessfulPlaybackAt: nil,
        lastFailedPlaybackAt: nil,
        lastErrorCode: nil,
        subtitleTracks: tracks
    )
}

func identityMapping(_ members: [ChannelMember]) -> [String: String] {
    var mapping: [String: String] = [:]
    for member in members { mapping[member.memberId] = member.memberId }
    return mapping
}

/// Every fixture state is unmixed by default: one member is its own logical channel until a case says
/// otherwise, which is exactly the Phase B rule that nothing associates itself.
func identityState(
    playlists: [PlaylistRecord],
    members: [ChannelMember],
    sources: [ChannelSourceRecord] = [],
    associations: [ChannelAssociation] = [],
    preferences: [ChannelPreference] = [],
    mapping: [String: String]? = nil
) -> LiveCatalogState {
    LiveCatalogState(
        schemaVersion: 1,
        playlists: playlists,
        members: members,
        sources: sources,
        associations: associations,
        preferences: preferences,
        recentWatches: [],
        logicalIdByMemberId: mapping ?? identityMapping(members)
    )
}

let identityAllPlaylists = [identityPlaylist("playlist:a"), identityPlaylist("playlist:b"), identityPlaylist("playlist:c")]

// --- The candidate ladder, tier by tier -------------------------------------------------------------

let idnTop = findChannelCandidate(
    identityMember("member:press-a", name: "Press TV", providerId: "PressTV", country: "IR", logo: "https://img.example/press.png"),
    identityMember("member:press-b", name: "Press TV", playlistId: "playlist:b", providerId: "PressTV", country: "IR", logo: "https://img.example/press.png")
)
check(idnTop?.score == 95 && idnTop?.evidence == .exactProviderId && idnTop?.ambiguous == false,
      "equal namespaced provider IDs plus a matching name and country score 95 and clear the ambiguity floor")

let idnNoCountry = findChannelCandidate(
    identityMember("member:gold-a", name: "Golden", namespace: "iptv-org", providerId: "GOLD"),
    identityMember("member:gold-b", name: "Golden", playlistId: "playlist:b", namespace: "iptv-org", providerId: "GOLD")
)
check(idnNoCountry?.score == 90 && idnNoCountry?.evidence == .exactProviderId && idnNoCountry?.ambiguous == false,
      "a provider match with no country on either side is still the top tier, because nothing contradicts it")

let idnSoft = findChannelCandidate(
    identityMember("member:soft-a", name: "Namayesh", country: "ir", logo: " https://img.example/n.png "),
    identityMember("member:soft-b", name: "Namayesh", playlistId: "playlist:b", country: "IR", logo: "https://img.example/n.png")
)
check(idnSoft?.score == 85 && idnSoft?.evidence == .exactNameCountryLogo && idnSoft?.ambiguous == false,
      "name, country and logo reach the floor exactly, and padded or lowercase values still compare")

let idnCountryOnly = findChannelCandidate(
    identityMember("member:c75-a", name: "Share", country: "IR"),
    identityMember("member:c75-b", name: "Share", playlistId: "playlist:b", country: "IR")
)
check(idnCountryOnly?.score == 75 && idnCountryOnly?.evidence == .exactNameCountry && idnCountryOnly?.ambiguous == true,
      "without a logo the same pair drops under the floor, so it is a suggestion the user must confirm")

let idnLogoOnly = findChannelCandidate(
    identityMember("member:l70-a", name: "Barsa", logo: "https://img.example/b.png"),
    identityMember("member:l70-b", name: "Barsa", playlistId: "playlist:b", logo: "https://img.example/b.png")
)
check(idnLogoOnly?.score == 70 && idnLogoOnly?.evidence == .exactNameLogo && idnLogoOnly?.ambiguous == true,
      "a shared logo never substitutes for a missing country")

let idnNameOnly = findChannelCandidate(
    identityMember("member:n50-a", name: "Generic"),
    identityMember("member:n50-b", name: "Generic", playlistId: "playlist:b")
)
check(idnNameOnly?.score == 50 && idnNameOnly?.evidence == .exactNameOnly && idnNameOnly?.ambiguous == true,
      "an identical name alone is the weakest evidence the ladder will still report")

check(findChannelCandidate(identityMember("member:same", name: "Self"), identityMember("member:same", name: "Self")) == nil,
      "a member is never a candidate for itself, so a list cannot propose merging a channel with itself")
check(findChannelCandidate(identityMember("member:x1", name: "Alpha"), identityMember("member:x2", name: "Beta")) == nil,
      "different names produce no candidate at all rather than a low score")
check(findChannelCandidate(
    identityMember("member:x3", name: "—"),
    identityMember("member:x4", name: "—", playlistId: "playlist:b")
) == nil, "a name that folds to nothing is not evidence, however many rows share it")

let idnCrossNamespace = findChannelCandidate(
    identityMember("member:xn-a", name: "Press TV", namespace: "famelack", providerId: "PressTV", country: "IR", logo: "https://img.example/p.png"),
    identityMember("member:xn-b", name: "Press TV", playlistId: "playlist:b", namespace: "iptv-org", providerId: "PressTV", country: "IR", logo: "https://img.example/p.png")
)
check(idnCrossNamespace?.score == 85 && idnCrossNamespace?.ambiguous == false,
      "equal raw provider IDs under different namespaces are two unrelated strings, so the name tiers decide")

let idnIdConflict = findChannelCandidate(
    identityMember("member:ic-a", name: "Press TV", namespace: "iptv-org", providerId: "PRESS-A", country: "IR", logo: "https://img.example/p.png"),
    identityMember("member:ic-b", name: "Press TV", playlistId: "playlist:b", namespace: "iptv-org", providerId: "PRESS-B", country: "IR", logo: "https://img.example/p.png")
)
check(idnIdConflict?.score == 85 && idnIdConflict?.ambiguous == true,
      "two different provider IDs in one namespace are a conflict that no amount of matching text can clear")

let idnCountryConflict = findChannelCandidate(
    identityMember("member:cc-a", name: "Press TV", namespace: "iptv-org", providerId: "PressTV", country: "IR"),
    identityMember("member:cc-b", name: "Press TV", playlistId: "playlist:b", namespace: "iptv-org", providerId: "PressTV", country: "GB")
)
check(idnCountryConflict?.score == 90 && idnCountryConflict?.ambiguous == true,
      "and the same contradiction on country demotes even the 90 tier, because one provider ID cannot be two countries")

// --- The fold seam B3-D found ----------------------------------------------------------------------

check(findChannelCandidate(
    identityMember("member:raw-a", name: "Press TV (720p)"),
    identityMember("member:raw-b", name: "Press TV", playlistId: "playlist:b")
) == nil, "the identity layer invents no folding the parser did not perform, so a raw quality token breaks the match")
let idnParsedPress = pureFirst.members.first { $0.displayName == "Press TV" }
check(idnParsedPress != nil, "the production parser is what strips the quality token from the real fixture row")
check(findChannelCandidate(identityMember("member:raw-b", name: "Press TV", playlistId: "playlist:b"), idnParsedPress!)?.score == 50
    && findChannelCandidate(identityMember("member:raw-b", name: "Press TV", playlistId: "playlist:b"), idnParsedPress!)?.evidence == .exactNameOnly,
    "through the parser the two rows are one station at the weakest tier, which is what makes candidate scoring a decision about stored `normalizedName` values")
check(findChannelCandidate(
    identityMember("member:fold-a", name: "كورد TV"),
    identityMember("member:fold-b", name: "کورد TV", playlistId: "playlist:b")
)?.score == 50, "the shared script fold makes the two spellings of one station comparable")

// --- Association ----------------------------------------------------------------------------------

let idnAssocMembers = [
    identityMember("member:k1", name: "One"),
    identityMember("member:k2", name: "Two", playlistId: "playlist:b"),
    identityMember("member:k3", name: "Three", playlistId: "playlist:c"),
]
let idnAssocState = identityState(
    playlists: identityAllPlaylists,
    members: idnAssocMembers,
    sources: [
        identitySource("s1", channelId: "member:k1", memberId: "member:k1", priority: 0),
        identitySource("s2", channelId: "member:k1", memberId: "member:k1", priority: 1),
        identitySource("s3", channelId: "member:k2", memberId: "member:k2", playlistId: "playlist:b"),
        identitySource("s4", channelId: "member:k3", memberId: "member:k3", playlistId: "playlist:c"),
    ]
)
let idnMerged = must("associating three singleton members") {
    try associateChannels(idnAssocState, memberIds: ["member:k2", "member:k3"], preferredLogicalId: "member:k1")
}
check(idnMerged.sources.map(\.sourceId) == ["s1", "s2", "s3", "s4"]
    && idnMerged.sources.map(\.priority) == [0, 1, 0, 0],
    "an association moves ownership only: source IDs, priorities and their stored order survive verbatim")
check(Set(idnMerged.sources.map(\.channelId)) == ["member:k1"],
      "every source of every joined member now names the preferred channel")
check(idnMerged.associations.last?.memberIds == ["member:k1", "member:k2", "member:k3"],
      "the preferred channel's own member comes first, then the newcomers in the order the user gave")
check(idnMerged.associations.count == 1 && idnMerged.members == idnAssocState.members,
      "one association records the merge, member rows are untouched, and nothing else is added")
check(idnMerged.logicalIdByMemberId == [
    "member:k1": "member:k1", "member:k2": "member:k1", "member:k3": "member:k1",
], "the mapping covers every combined member, which is the only place the merge is recorded")

// The field half of the pin the webOS suite states in JS as `no field is dropped when a
// source is re-parented` (`Tests/webos/channel_identity.test.js`, its association section), and
// Swift cannot lose a field through `moveSource` because it copies the struct — that is exactly
// why nothing here proved it either: the row-count pin above covers how many sources survive,
// not what each of them still holds. Both halves now stay pinned, so a later refactor from a
// value copy to a field-by-field rebuild fails here instead of orphaning a user's caption list
// on the first accidental merge.
let idnTrackedSource = identitySource(
    "s3", channelId: "member:k2", memberId: "member:k2", playlistId: "playlist:b",
    tracks: [
        SubtitleTrackDescriptor(
            trackId: subtitleTrackId(sourceId: "s3", language: "fas", name: "زیرنویس فارسی"),
            language: "fas", name: "زیرنویس فارسی", defaultOn: true
        )
    ]
)
let idnTrackState = identityState(
    playlists: identityAllPlaylists,
    members: idnAssocMembers,
    sources: [
        identitySource("s1", channelId: "member:k1", memberId: "member:k1"),
        idnTrackedSource,
        identitySource("s4", channelId: "member:k3", memberId: "member:k3", playlistId: "playlist:c"),
    ]
)
let idnTrackedMerged = must("merging a channel whose source lists captions") {
    try associateChannels(idnTrackState, memberIds: ["member:k2", "member:k3"], preferredLogicalId: "member:k1")
}
let idnMovedTrack = idnTrackedMerged.sources.first { $0.sourceId == "s3" }
check(
    idnMovedTrack?.subtitleTracks == idnTrackedSource.subtitleTracks
        && idnMovedTrack?.subtitleTracks.first?.defaultOn == true,
    "a merge carries the source's caption list with the address, because the tracks belong to the endpoint and not to the association"
)
check(
    idnMovedTrack.map { Mirror(reflecting: $0).children.count } == 18,
    "and the re-parented record still holds eighteen fields, so a field added to the contract cannot fall out of a rebuild-style re-parent unnoticed"
)

let idnPreference = ChannelPreference(
    channelId: "member:k2",
    favorite: true,
    hidden: false,
    category: "Special",
    userOrder: 7,
    automaticFailoverEnabled: false,
    sourcePolicy: .standard,
    lastSuccessfulSourceId: "s3",
    subtitlesEnabled: false,
    selectedSubtitleTrackId: "s3:sub:1"
)
let idnPreferredState = identityState(
    playlists: identityAllPlaylists,
    members: idnAssocMembers,
    sources: [
        identitySource("s1", channelId: "member:k1", memberId: "member:k1"),
        identitySource("s3", channelId: "member:k2", memberId: "member:k2", playlistId: "playlist:b"),
        identitySource("s4", channelId: "member:k3", memberId: "member:k3", playlistId: "playlist:c"),
    ],
    preferences: [idnPreference]
)
let idnPreferredMerged = must("merging a channel that carries the user's settings") {
    try associateChannels(idnPreferredState, memberIds: ["member:k2", "member:k3"], preferredLogicalId: "member:k1")
}
check(idnPreferredMerged.preferences == [idnPreference],
      "a merge never rewrites the user's own rows, which is what makes the action reversible")
let idnSplitBack = must("taking member:k2 out of that merge again") {
    try separateChannel(idnPreferredMerged, memberId: "member:k2")
}
let idnRestoredChannel = buildUnifiedChannels(idnSplitBack).first { $0.channelId == "member:k2" }
check(idnRestoredChannel?.favorite == true && idnRestoredChannel?.userOrder == 7
    && idnRestoredChannel?.category == "Special" && idnRestoredChannel?.lastSuccessfulSourceId == "s3",
    "a member that leaves a merge needs nothing rebuilt: its own settings were always keyed on its own ID")
check(idnSplitBack.associations.last?.memberIds == ["member:k1", "member:k3"],
      "the members that stayed are still one channel, so undoing one join is one action rather than a rebuild")

let idnPairState = identityState(
    playlists: [identityPlaylist("playlist:a"), identityPlaylist("playlist:b")],
    members: [identityMember("member:p1", name: "One"), identityMember("member:p2", name: "Two", playlistId: "playlist:b")],
    sources: [
        identitySource("p1s", channelId: "member:p1", memberId: "member:p1"),
        identitySource("p2s", channelId: "member:p1", memberId: "member:p2", playlistId: "playlist:b"),
    ],
    associations: [ChannelAssociation(memberIds: ["member:p1", "member:p2"])],
    mapping: ["member:p1": "member:p1", "member:p2": "member:p1"]
)
let idnSplitPair = must("separating one member of a two-member channel") {
    try separateChannel(idnPairState, memberId: "member:p2")
}
check(idnSplitPair.associations.isEmpty,
      "two members merged only with each other leave no association behind once one of them goes")
check(idnSplitPair.logicalIdByMemberId["member:p2"] == "member:p2",
      "the leaving branch takes the canonical ID, which is its own member ID")
check(idnSplitPair.sources.map(\.sourceId) == ["p1s", "p2s"]
    && idnSplitPair.sources.map(\.channelId) == ["member:p1", "member:p2"],
      "separation re-parents only the leaving member's rows and mints no new source ID")
check(idnPairState.associations.count == 1 && idnPairState.sources.count == 2,
      "and because every transformation returns a new value, the original state is still what it was")

let idnEditText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"EditTV.ir\",Edit TV\nhttps://cdn.example/old.m3u8\n"
let idnMovedText = "#EXTM3U\n#EXTINF:-1 tvg-id=\"EditTV.ir\",Edit TV\nhttps://cdn.example/new.m3u8\n"
let idnEdited = LiveSourceRegistry.register(
    parsed: LivePlaylistParser.parse(playlistID: "playlist:edit", text: idnEditText, baseURL: nil),
    playlistId: "playlist:edit",
    providerNamespace: "iptv-org"
)
let idnMoved = LiveSourceRegistry.register(
    parsed: LivePlaylistParser.parse(playlistID: "playlist:edit", text: idnMovedText, baseURL: nil),
    playlistId: "playlist:edit",
    providerNamespace: "iptv-org"
)
check(idnEdited.members.map(\.memberId) == idnMoved.members.map(\.memberId)
    && idnEdited.sources.map(\.sourceId) != idnMoved.sources.map(\.sourceId)
    && idnMoved.sources.first?.streamUrl == "https://cdn.example/new.m3u8",
    "editing an address keeps the member and mints a new source, so per-source history stops applying on purpose")

// --- Refusals and their order ---------------------------------------------------------------------

let idnInvalidState = identityState(
    playlists: identityAllPlaylists,
    members: [
        identityMember("member:v1", name: "One"),
        identityMember("member:v2", name: "Two", playlistId: "playlist:b"),
        identityMember("member:v3", name: "Three", playlistId: "playlist:c"),
    ],
    associations: [ChannelAssociation(memberIds: ["member:v2", "member:v3"])],
    mapping: ["member:v1": "member:v1", "member:v2": "member:v2", "member:v3": "member:v2"]
)
expectIdentityError("one member is not an association", .fewerThanTwoMembers) {
    try associateChannels(idnInvalidState, memberIds: ["member:v1"], preferredLogicalId: "member:v1")
}
expectIdentityError("an empty selection is not an association", .fewerThanTwoMembers) {
    try associateChannels(idnInvalidState, memberIds: [], preferredLogicalId: "member:v1")
}
expectIdentityError("a repeated member is the caller's bug", .duplicateMember) {
    try associateChannels(idnInvalidState, memberIds: ["member:v1", "member:v1"], preferredLogicalId: "member:v1")
}
expectIdentityError("an unknown member cannot be associated", .unknownMember) {
    try associateChannels(idnInvalidState, memberIds: ["member:v1", "member:ghost"], preferredLogicalId: "member:v1")
}
expectIdentityError("a preferred channel that does not exist cannot own anything", .unknownPreferredLogicalChannel) {
    try associateChannels(idnInvalidState, memberIds: ["member:v1", "member:v2"], preferredLogicalId: "member:nowhere")
}
expectIdentityError("a member already inside another channel is not free to join", .memberAssociatedElsewhere) {
    try associateChannels(idnInvalidState, memberIds: ["member:v1", "member:v3"], preferredLogicalId: "member:v1")
}
expectIdentityError("the whole-map check runs before the per-member loop", .unknownPreferredLogicalChannel) {
    try associateChannels(idnInvalidState, memberIds: ["member:v1", "member:v3"], preferredLogicalId: "member:nowhere")
}
expectIdentityError("separating an unknown member is refused", .unknownMember) {
    try separateChannel(idnInvalidState, memberId: "member:ghost")
}
expectIdentityError("separating the last member of a channel is refused", .fewerThanTwoMembers) {
    try separateChannel(idnInvalidState, memberId: "member:v1")
}
let idnRefusedText = encodedText(idnInvalidState, "state after five refusals")
check(decoded(idnRefusedText, "refused state round-trips") == idnInvalidState
    && idnInvalidState.associations == [ChannelAssociation(memberIds: ["member:v2", "member:v3"])]
    && idnInvalidState.logicalIdByMemberId == [
        "member:v1": "member:v1", "member:v2": "member:v2", "member:v3": "member:v2",
    ],
    "every refusal leaves the stored document untouched and re-encodable, because validation finishes before anything is built")
do {
    _ = try associateChannels(idnInvalidState, memberIds: ["member:v1", "member:v3"], preferredLogicalId: "member:v1")
    fail("a member inside another channel must be refused")
} catch let error as ChannelIdentityError {
    check(error.message == "ChannelIdentityError.memberAssociatedElsewhere",
          "the refusal carries the wire-visible code string the other two ports carry")
} catch {
    fail("unexpected error type from the association guard")
}
let idnScanBefore = encodedText(idnInvalidState, "state before scanning pairs")
for idnLeft in idnInvalidState.members {
    for idnRight in idnInvalidState.members {
        _ = findChannelCandidate(idnLeft, idnRight)
    }
}
let idnScanAfter = encodedText(idnInvalidState, "state after scanning pairs")
check(idnScanAfter == idnScanBefore,
      "scanning every pair for the suggestion screen cannot change stored state")
// The byte comparison above is the strict one, and it is only honest because `makeEncoder()` sorts keys
// (`LiveTVCatalogCodec.swift`): before that, an unmutated document could still come back in another key order
// and redden this line on some builds. These two carry the same claim in the vocabulary the label uses, so the
// check survives any future change to layout while still noticing a change in content - and the length is what
// the S3 ceiling counts, so a scan that could not alter the document also cannot alter its size.
check(decoded(idnScanAfter, "state after scanning pairs, read back") == idnInvalidState,
      "read back as a value, the document the scan touched is the document that was stored")
check(idnScanAfter.utf8.count == idnScanBefore.utf8.count,
      "and the UTF-8 length the size gates measure is unchanged by scanning")

// --- The unified view -----------------------------------------------------------------------------

let idnViewMembers = [
    identityMember("member:u1", name: "Alpha", providerId: "A1", country: "IR", logo: "https://img.example/a.png", group: "General"),
    identityMember("member:u2", name: "Beta", playlistId: "playlist:b", providerId: "B1", group: "Kids"),
    identityMember("member:u3", name: "Gamma", playlistId: "playlist:c", providerId: "C1"),
    identityMember("member:u4", name: "Delta", playlistId: "playlist:c"),
]
let idnViewSources = [
    identitySource("u2-zeta", channelId: "member:u2", memberId: "member:u2", playlistId: "playlist:b", priority: 0),
    identitySource("u2-alpha", channelId: "member:u2", memberId: "member:u2", playlistId: "playlist:b", priority: 0),
    identitySource("u2-first", channelId: "member:u2", memberId: "member:u2", playlistId: "playlist:b", priority: 1),
    identitySource("u1-second", channelId: "member:u1", memberId: "member:u1", priority: 1),
    identitySource("u1-first", channelId: "member:u1", memberId: "member:u1", priority: 0),
    identitySource("u3-off", channelId: "member:u3", memberId: "member:u3", playlistId: "playlist:c", priority: 0, enabled: false),
    identitySource("u3-stale", channelId: "member:u3", memberId: "member:u3", playlistId: "playlist:c", priority: 1),
    identitySource("ghost-row", channelId: "member:u1", memberId: "member:gone"),
]
let idnViewState = identityState(
    playlists: identityAllPlaylists,
    members: idnViewMembers,
    sources: idnViewSources,
    preferences: [ChannelPreference(
        channelId: "member:u1",
        favorite: true,
        hidden: true,
        category: "News",
        userOrder: 2,
        automaticFailoverEnabled: false,
        sourcePolicy: .standard,
        lastSuccessfulSourceId: "u1-second",
        subtitlesEnabled: true,
        selectedSubtitleTrackId: "u1-second:sub:2"
    )]
)
let idnChannels = buildUnifiedChannels(idnViewState)
check(idnChannels.map(\.channelId) == ["member:u1", "member:u2", "member:u3", "member:u4"],
      "the placed channel sorts first and the rest keep catalog appearance order, so editing one channel cannot reorder another")
let idnPlaced = idnChannels.first { $0.channelId == "member:u1" }
check(idnPlaced?.favorite == true && idnPlaced?.hidden == true && idnPlaced?.category == "News"
    && idnPlaced?.userOrder == 2 && idnPlaced?.automaticFailoverEnabled == false
    && idnPlaced?.lastSuccessfulSourceId == "u1-second",
    "the view applies the user's own settings to the logical channel, including the hidden flag the list filters on")
check(idnPlaced?.displayName == "Alpha" && idnPlaced?.normalizedName == LiveMatchKey.key("Alpha")
    && idnPlaced?.logoUrl == "https://img.example/a.png" && idnPlaced?.countryCode == "IR",
    "metadata comes from the channel's first member")
check(idnPlaced?.sources.map(\.sourceId) == ["u1-first", "u1-second"],
      "sources follow priority order")
check(idnChannels.first { $0.channelId == "member:u2" }?.sources.map(\.sourceId) == ["u2-alpha", "u2-zeta", "u2-first"],
      "equal priorities break on the source ID, so the order is total and stable across refreshes")
check(idnChannels.count == 4 && idnChannels.allSatisfy { !$0.memberIds.isEmpty },
      "every reported channel has at least one member")
check(idnChannels.first { $0.channelId == "member:u2" }?.category == "Kids",
      "where the user set no category, the provider's own group is what the channel carries")
check(idnChannels.first { $0.channelId == "member:u4" }?.sources.isEmpty == true,
      "a member with no source rows is still a channel, which is what an empty list must render as")
check(idnChannels.allSatisfy { channel in !channel.sources.contains { $0.memberId == "member:gone" } },
      "a source whose member row is gone is dropped rather than attached to a plausible channel")
check(idnViewState.members.count == 4 && idnViewState.sources.count == idnViewSources.count,
      "building the view mutates nothing, so the rows a disabled playlist hides are still there to restore")

let idnDisabledState = identityState(
    playlists: [identityPlaylist("playlist:a"), identityPlaylist("playlist:b", enabled: false), identityPlaylist("playlist:c")],
    members: idnViewMembers,
    sources: idnViewSources,
    preferences: idnViewState.preferences
)
let idnDisabledChannels = buildUnifiedChannels(idnDisabledState)
check(idnDisabledChannels.map(\.channelId) == ["member:u1", "member:u3", "member:u4"],
      "a disabled playlist disappears from the view while every other channel stays in place")
let idnGamma = idnDisabledChannels.first { $0.channelId == "member:u3" }
check(idnGamma?.sources.map(\.sourceId) == ["u3-off", "u3-stale"]
    && idnGamma?.sources.filter { !$0.enabled }.count == 1,
      "a disabled source stays in its channel because the user manages it, while playback eligibility belongs to Phase C")
check(buildUnifiedChannels(identityState(
    playlists: identityAllPlaylists,
    members: idnViewMembers,
    sources: idnViewSources,
    preferences: idnViewState.preferences
)).count == 4, "re-enabling the playlist restores exactly the same four identities rather than new ones")

let idnStaleChannelIdState = identityState(
    playlists: identityAllPlaylists,
    members: [identityMember("member:w1", name: "First"), identityMember("member:w2", name: "Second", playlistId: "playlist:b")],
    sources: [identitySource("w2-row", channelId: "member:w2", memberId: "member:w2", playlistId: "playlist:b")],
    associations: [ChannelAssociation(memberIds: ["member:w1", "member:w2"])],
    mapping: ["member:w1": "member:w1", "member:w2": "member:w1"]
)
let idnJoined = buildUnifiedChannels(idnStaleChannelIdState)
check(idnJoined.count == 1 && idnJoined.first?.sources.map(\.sourceId) == ["w2-row"]
    && idnJoined.first?.memberIds == ["member:w1", "member:w2"],
    "sources follow their member's logical channel, so a row whose stored channel ID is stale still lands correctly")

let idnOrderedState = identityState(
    playlists: [identityPlaylist("playlist:a"), identityPlaylist("playlist:b")],
    members: [identityMember("member:o1", name: "One"), identityMember("member:o2", name: "Two", playlistId: "playlist:b")],
    sources: [
        identitySource("o2s", channelId: "member:o1", memberId: "member:o2", playlistId: "playlist:b"),
        identitySource("o1s", channelId: "member:o1", memberId: "member:o1"),
    ],
    associations: [ChannelAssociation(memberIds: ["member:o2", "member:o1"])],
    mapping: ["member:o1": "member:o1", "member:o2": "member:o1"]
)
let idnOrdered = buildUnifiedChannels(idnOrderedState)
check(idnOrdered.first?.memberIds == ["member:o2", "member:o1"] && idnOrdered.first?.displayName == "Two",
      "the association records the user's own member order and the first member is the one whose metadata the channel shows")

let idnTwinState = identityState(
    playlists: [identityPlaylist("playlist:a"), identityPlaylist("playlist:b")],
    members: [
        identityMember("member:t1", name: "Twin", namespace: "iptv-org", providerId: "TWIN", country: "IR"),
        identityMember("member:t2", name: "Twin", playlistId: "playlist:b", namespace: "iptv-org", providerId: "TWIN", country: "IR"),
    ],
    sources: [
        identitySource("t1s", channelId: "member:t1", memberId: "member:t1"),
        identitySource("t2s", channelId: "member:t2", memberId: "member:t2", playlistId: "playlist:b"),
    ]
)
check(findChannelCandidate(idnTwinState.members[0], idnTwinState.members[1])?.score == 95
    && buildUnifiedChannels(idnTwinState).count == 2,
      "a 95 candidate is still only a suggestion: nothing merges itself without the user, so the view keeps two channels")

// --- The built-in adapter -------------------------------------------------------------------------

let idnBuiltInRows = [
    LiveTVChannel(nanoid: "fam1", name: "IRIB 1", sources: LiveTVStreams(streams: ["https://irib.example/1.m3u8", "https://backup.example/1.m3u8"]), languages: ["fas"], country: "IR", isGeoBlocked: false),
    LiveTVChannel(nanoid: "fam2", name: "Press TV", sources: LiveTVStreams(streams: ["https://press.example/a.m3u8", "https://press.example/a.m3u8"]), languages: ["fas"], country: "IR", isGeoBlocked: false),
    LiveTVChannel(nanoid: "  ", name: "بی بی سی فارسی", sources: LiveTVStreams(streams: []), languages: ["fas"], country: " gb ", isGeoBlocked: true),
]
let idnBuiltIn = registerBuiltInChannels(idnBuiltInRows, playlistId: "builtin:ccloud", providerNamespace: "famelack")
check(idnBuiltIn.members.count == 3 && idnBuiltIn.members.map(\.ordinal) == [0, 1, 2],
      "the adapter registers exactly the rows it was given, in provider order")
check(idnBuiltIn.channels == idnBuiltInRows,
      "the runtime row list comes back untouched, so the player keeps the list it already renders")
check(idnBuiltIn.members.allSatisfy { $0.logoUrl == nil && $0.group == nil },
      "the built-in dataset carries no logo or group, so none is invented")
check(idnBuiltIn.members[0].memberId
    == "member:" + StableKeyHash.hash("builtin:ccloud\nprovider\nfamelack\nfam1"),
    "the member recipe is the parse path's recipe, so a station that later appears in a playlist can be recognised")
check(idnBuiltIn.members[2].providerChannelId == "name:\(LiveMatchKey.key("بی بی سی فارسی"))"
    && idnBuiltIn.members[2].tvgId == nil && idnBuiltIn.members[2].countryCode == "GB",
    "a row the provider gave no ID for gets a name-fold instead, and its padded country is normalised")
let idnFirstBuiltInMember = idnBuiltIn.members[0].memberId
check(idnBuiltIn.sources.count == 3
    && idnBuiltIn.sources[0].sourceId == "source:" + StableKeyHash.hash("\(idnFirstBuiltInMember)\nurl\nhttps://irib.example/1.m3u8")
    && idnBuiltIn.sources[1].streamUrl == "https://backup.example/1.m3u8"
    && idnBuiltIn.sources[0].priority == 0 && idnBuiltIn.sources[1].priority == 1,
    "the source recipe and the gapless priority sequence are both the parse path's, and a duplicate URL registers one source")
check(idnBuiltIn.sources[0].label == "منبع اصلی" && idnBuiltIn.sources[1].label == "منبع ۲",
      "the labels use the shared Persian strings, including the Persian-Indic digit")
check(idnBuiltIn.sources.allSatisfy { $0.rendererCapability == .notYetVerified && $0.health == .unverified
        && $0.enabled && $0.origin == .playlist && $0.channelId == $0.memberId && $0.streamSecretRef == nil },
      "nothing is claimed, proved, secret-backed or pre-associated by a built-in row")
check(Set(idnBuiltIn.members.map(\.memberId)).count == idnBuiltIn.members.count
    && Set(idnBuiltIn.sources.map(\.sourceId)).count == idnBuiltIn.sources.count,
    "identity stays unique across the whole dataset, so two stations can never share one row")

let idnDuplicateRows = [
    LiveTVChannel(nanoid: "fam3", name: "Gem TV", sources: LiveTVStreams(streams: ["https://gem.example/a.m3u8"]), languages: ["fas"], country: "IR", isGeoBlocked: false),
    LiveTVChannel(nanoid: "fam3", name: "Gem TV", sources: LiveTVStreams(streams: ["https://gem.example/b.m3u8"]), languages: ["fas"], country: "IR", isGeoBlocked: false),
]
let idnDuplicated = registerBuiltInChannels(idnDuplicateRows, playlistId: "builtin:ccloud", providerNamespace: "famelack")
check(idnDuplicated.members.count == 1 && idnDuplicated.sources.map(\.priority) == [0, 1]
    && idnDuplicated.sources.allSatisfy { $0.memberId == idnDuplicated.members[0].memberId },
    "two provider rows for one station merge into one member with gapless priorities rather than doubling the list")

let idnCredentialRows = [
    LiveTVChannel(nanoid: "fam4", name: "Secret TV", sources: LiveTVStreams(streams: ["https://cdn.example/live.m3u8?token=supersecretvalue"]), languages: ["fas"], country: "IR", isGeoBlocked: false),
    LiveTVChannel(nanoid: "fam5", name: "Plain TV", sources: LiveTVStreams(streams: ["https://cdn.example/plain.m3u8"]), languages: ["fas"], country: "IR", isGeoBlocked: false),
]
let idnCredential = registerBuiltInChannels(idnCredentialRows, playlistId: "builtin:ccloud", providerNamespace: "famelack")
check(idnCredential.members.count == 2 && idnCredential.sources.count == 1
    && idnCredential.sources[0].streamUrl == "https://cdn.example/plain.m3u8",
    "a credential-bearing address is refused silently while the clean sibling survives")
check(idnCredential.sources.allSatisfy { $0.streamSecretRef == nil },
      "refusing a credential does not invent a secret reference to stand in for it")
let idnCredentialState = identityState(
    playlists: [identityPlaylist("builtin:ccloud")],
    members: idnCredential.members + [idnBuiltIn.members[0]],
    sources: idnCredential.sources + [idnBuiltIn.sources[0]]
)
check(!encodedText(idnCredentialState, "credential-bearing fixture state").contains("supersecretvalue"),
      "the refused address never reaches the persisted document, which is the property the adapter exists to guarantee")
check(findChannelCandidate(
    identityMember("member:b1", name: "IRIB 1", providerId: "fam1", country: "IR"),
    identityMember("member:b2", name: "IRIB 1", playlistId: "playlist:b", namespace: "iptv-org", providerId: "IRIB1.ir", country: "IR")
)?.score == 75,
      "with no logo to compare, a built-in row and a parsed twin meet at the name-and-country tier rather than 85")
let idnBuiltInView = buildUnifiedChannels(identityState(
    playlists: [identityPlaylist("builtin:ccloud")],
    members: idnBuiltIn.members,
    sources: idnBuiltIn.sources
))
check(idnBuiltInView.count == 3 && idnBuiltInView.allSatisfy { $0.automaticFailoverEnabled && $0.sourcePolicy == .standard },
      "the built-in catalog projects into three independent channels with the standard recovery defaults")

// MARK: - Task B4 precondition: seeding the logical-id map

// Every fixture state above is built with `identityMapping`, which is the same rule `seedSingletonChannels`
// now implements. A real catalog comes from `LiveSourceRegistry.register` and carries no map at all, so the
// first merge a user attempts is refused on all three ports until something seeds it. These checks are the
// conditions under which that helper is allowed to exist: it reproduces the fixture rule exactly, never
// rewrites a recorded decision, and does not change what a screen displays.

let idnSeedMembers = [
    identityMember("member:sd1", name: "One"),
    identityMember("member:sd2", name: "Two", playlistId: "playlist:b"),
    identityMember("member:sd3", name: "Three", playlistId: "playlist:c"),
]
let idnUnseeded = identityState(
    playlists: identityAllPlaylists,
    members: idnSeedMembers,
    mapping: [:]
)
expectIdentityError("a fresh catalog has no key to name a preferred channel", .unknownPreferredLogicalChannel) {
    try associateChannels(idnUnseeded, memberIds: ["member:sd1", "member:sd2"], preferredLogicalId: "member:sd1")
}
check(idnUnseeded.logicalIdByMemberId.isEmpty,
      "the refusal comes from an empty map rather than from the member rows, so it is a real contract consequence")
check(logicalIdOf(idnUnseeded, "member:sd1") == "member:sd1",
      "reading already treats an unmapped member as its own channel, which is why seeding is a formality and not a policy change")

let idnSeeded = seedSingletonChannels(idnUnseeded)
check(idnSeeded.logicalIdByMemberId == identityMapping(idnSeedMembers),
      "the library produces exactly what every suite hand-built, so no port can drift on the recipe")
check(idnSeeded.members == idnUnseeded.members && idnSeeded.sources == idnUnseeded.sources
    && idnSeeded.playlists == idnUnseeded.playlists && idnSeeded.associations == idnUnseeded.associations
    && idnSeeded.preferences == idnUnseeded.preferences && idnSeeded.schemaVersion == idnUnseeded.schemaVersion,
      "seeding adds map entries and carries every other collection over untouched")
check(idnUnseeded.logicalIdByMemberId.isEmpty, "seeding never edits the state it was given")
check(membersOfLogicalChannel(idnSeeded, "member:sd1") == ["member:sd1"],
      "a seeded singleton holds one member, so the memberAssociatedElsewhere rule still lets it join a merge")

let idnSeedOnce = seedSingletonChannels(idnUnseeded)
check(seedSingletonChannels(idnSeedOnce) == idnSeedOnce,
      "seeding an already-seeded state is the same state, so a load-time call costs nothing and cannot loop")
let idnSeedMerged = must("associating two seeded singletons") {
    try associateChannels(idnSeedOnce, memberIds: ["member:sd2", "member:sd3"], preferredLogicalId: "member:sd2")
}
check(idnSeedMerged.logicalIdByMemberId["member:sd3"] == "member:sd2", "the merge is recorded on the map")
check(seedSingletonChannels(idnSeedMerged).logicalIdByMemberId == idnSeedMerged.logicalIdByMemberId,
      "a recorded user decision is never revisited by a load-time helper, even when it points elsewhere than the key")

let idnSeedHand = identityState(playlists: identityAllPlaylists, members: idnSeedMembers)
let idnSeedMerge = must("merging seeded singletons") {
    try associateChannels(idnSeeded, memberIds: ["member:sd2", "member:sd3"], preferredLogicalId: "member:sd2")
}
let idnHandMerge = must("merging hand-mapped singletons") {
    try associateChannels(idnSeedHand, memberIds: ["member:sd2", "member:sd3"], preferredLogicalId: "member:sd2")
}
check(idnSeedMerge == idnHandMerge,
      "a seeded merge lands on exactly the state the hand-mapped fixtures produce, so B4 adds no second merge semantics")
check(buildUnifiedChannels(idnSeeded).map(\.channelId) == buildUnifiedChannels(idnUnseeded).map(\.channelId),
      "seeding changes what may be merged, not what the screen shows: three rows stay three rows in the same order")

// MARK: - Task B4-2S: the persistence seam
//
// `LiveCatalogStore` is the first Swift type that owns a *path*, so this block is the first in the harness that
// writes. Everything it touches lives inside one temporary directory it removes at the end, and the checks are
// the same three rules the webOS suite pins in `Tests/webos/live_catalog_store.test.js`: a load never writes,
// an unreadable document is reported rather than cleared, and a save proves the bytes landed.
let storeRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    .appendingPathComponent("ccloud-live-foundation-\(ProcessInfo.processInfo.processIdentifier)", isDirectory: true)
let storeFM = FileManager.default
must("creating the harness scratch directory") { try storeFM.createDirectory(at: storeRoot, withIntermediateDirectories: true) }
let storeURL = storeRoot.appendingPathComponent(LiveCatalogStore.fileName)
let store = LiveCatalogStore(fileURL: storeURL)

// Rule 1, first half: nothing stored is a real answer, and reading it must not create a document.
let absent = store.load()
check(absent.status == .absent, "a device with no live catalog reads as absent, not as an error")
check(absent.state == LiveCatalogStore.seeded(LiveCatalogState.empty), "the absent load hands back the canonical empty state, seeded")
check(absent.state?.logicalIdByMemberId.isEmpty == true, "an empty catalog seeds to an empty map")
check(absent.message == nil, "absent is not a failure, so it carries no diagnostic")
check(!storeFM.fileExists(atPath: storeURL.path), "a load with nothing stored creates no document")
check(store.hasStoredDocument == false, "and the store still reports nothing stored")

// A catalog shaped like a real pre-B4 document: two playlists, three members, no logical ids at all.
let storeMembers = [
    identityMember("member:st1", name: "Press TV", providerId: "PressTV", country: "IR"),
    identityMember("member:st2", name: "پرس تی‌وی", playlistId: "playlist:b", providerId: "PressTV", country: "IR"),
    identityMember("member:st3", name: "IRIB 1", providerId: "IRIB1", country: "IR")
]
let storeState = identityState(
    playlists: [identityPlaylist("playlist:a"), identityPlaylist("playlist:b")],
    members: storeMembers,
    mapping: [:]
)
check(storeState.logicalIdByMemberId.isEmpty, "the fixture starts unseeded, which is what every stored document looks like today")

let saved = store.save(storeState)
check(saved.status == .saved, "saving a valid state reports saved")
check(saved.state == storeState, "and returns the caller's own state, not a re-derived one")
check(storeFM.fileExists(atPath: storeURL.path), "a save puts a document on disk")
let onDisk = must("re-reading the stored document through the codec") {
    try LiveCatalogMigration.migrate(Data(contentsOf: storeURL))
}
check(onDisk.logicalIdByMemberId.isEmpty,
      "the file holds what the caller had: seeding is a read-side rule, so a load cannot rewrite stored user data")

let loaded = store.load()
check(loaded.status == .ok, "a readable stored document loads as ok")
check(loaded.state?.logicalIdByMemberId == [
    "member:st1": "member:st1", "member:st2": "member:st2", "member:st3": "member:st3"
], "loading seeds the map, which is what makes a restored catalog mergeable at all")
check(loaded.state == seedSingletonChannels(storeState), "and it applies exactly the library's own seed, once")

let storeBytesBefore = must("capturing the stored bytes") { try Data(contentsOf: storeURL) }
_ = store.load()
let storeBytesAfter = must("re-reading after a second load") { try Data(contentsOf: storeURL) }
check(storeBytesBefore == storeBytesAfter, "rule 1: a load leaves the stored bytes untouched")

// The reason the seed belongs on the read path: the merge B4 needs succeeds afterwards.
let loadedForMerge = loaded.state ?? LiveCatalogState.empty
let storeMerge = must("merging the loaded catalog") {
    try associateChannels(loadedForMerge, memberIds: ["member:st1", "member:st2"], preferredLogicalId: "member:st1")
}
check(storeMerge.logicalIdByMemberId["member:st2"] == "member:st1", "the merge is recorded after a plain load")
expectIdentityError("the same merge on the unseeded document is still refused", .unknownPreferredLogicalChannel) {
    try associateChannels(storeState, memberIds: ["member:st1", "member:st2"], preferredLogicalId: "member:st1")
}

// Rule 2: a corrupt document is reported, and it survives being read.
let corruptText = Data("{not json".utf8)
must("planting a corrupt document") { try corruptText.write(to: storeURL, options: .atomic) }
let corrupt = store.load()
check(corrupt.status == .corrupt, "undecodable text is reported as corrupt")
check(corrupt.state == nil, "and yields no state, so a screen cannot render a cleared catalog as a real one")
check((corrupt.message ?? "").isEmpty == false, "with a reason attached")
let corruptBytesAfter = must("re-reading the corrupt bytes") { try Data(contentsOf: storeURL) }
check(corruptBytesAfter == corruptText, "reading a corrupt document does not clear it")
let recovered = store.save(storeState)
check(recovered.status == .saved, "a corrupt document does not wedge the store: an explicit save still writes")

// A newer schema is the same refusal, with the message the other two ports use.
let futureRoot = must("parsing the stored document") {
    try JSONSerialization.jsonObject(with: Data(contentsOf: storeURL))
}
var futureJSON: [String: Any] = (futureRoot as? [String: Any]) ?? [:]
check(!futureJSON.isEmpty, "the document the store just wrote parses back as an object")
futureJSON["schemaVersion"] = 2
let futureData = must("re-encoding it as v2") { try JSONSerialization.data(withJSONObject: futureJSON) }
must("planting the v2 document") { try futureData.write(to: storeURL, options: .atomic) }
let future = store.load()
check(future.status == .corrupt, "a document from a newer build is refused rather than half-read")
check(future.message == LiveCatalogSchemaError.unsupportedVersion.message,
      "and it carries the one refusal text all three ports share, so a log line is portable")
let v2BytesAfter = must("re-reading the v2 document") { try Data(contentsOf: storeURL) }
check(v2BytesAfter == futureData, "the newer document is left byte-for-byte intact for the build that can read it")

// Rule 3: a write that cannot land is refused, never reported as saved.
let unencodable = LiveCatalogState(
    schemaVersion: 2, playlists: storeState.playlists, members: storeState.members, sources: [],
    associations: [], preferences: [], recentWatches: [], logicalIdByMemberId: [:]
)
let refusedEncode = store.save(unencodable)
check(refusedEncode.status == .refused, "a state this build must not write is refused before any file is touched")
check(refusedEncode.message == LiveCatalogSchemaError.unsupportedVersion.message, "with the shared schema refusal")
let refusalBytesAfter = must("confirming the refusal wrote nothing") { try Data(contentsOf: storeURL) }
check(refusalBytesAfter == futureData, "a refused save leaves the stored document exactly as it was")

let blockerURL = storeRoot.appendingPathComponent("blocker", isDirectory: false)
must("planting a file where a directory must be") { try Data("x".utf8).write(to: blockerURL) }
let blocked = LiveCatalogStore(fileURL: blockerURL.appendingPathComponent(LiveCatalogStore.fileName))
let refusedWrite = blocked.save(storeState)
check(refusedWrite.status == .refused, "a write that cannot reach storage is refused, not reported as saved")
check(refusedWrite.message == "live catalog write did not reach storage", "and says why in the same words webOS uses")
check(blocked.hasStoredDocument == false, "nothing pretends the document exists")
check(blocked.load().status == .absent, "so the store still reads as empty rather than as holding a catalog")

// clear()
check(store.clear(), "clearing a stored document reports success")
check(!storeFM.fileExists(atPath: storeURL.path), "and the document is gone")
check(store.load().status == .absent, "after a clear the store reads as absent, not corrupt")
check(LiveCatalogStore(fileURL: storeRoot.appendingPathComponent("never-written.json")).clear(),
      "clearing a document that was never stored is success, because the caller's goal holds either way")
let productionStore = LiveCatalogStore.standard()
check(productionStore.fileURL.lastPathComponent == LiveCatalogStore.fileName,
      "the production seam points at the shared document name, not a second one")
check(productionStore.fileURL.deletingLastPathComponent().lastPathComponent == "CCloudMac",
      "and at the directory the favorites and history documents already use, not a new data home")

try? storeFM.removeItem(at: storeRoot)

// MARK: - Task B4-3 S1: built-in live row composer
//
// Neutrality is the deliverable of this slice, so the checks below read the same bytes as the Dart and
// JavaScript suites — `Tests/fixtures/live-composer/composer_cases.json` — instead of restating cases as Swift
// literals. A case one port can express and the others cannot is not a contract, and the brief's claim ("with an
// absent or empty document the output is unchanged") is only worth anything if all three suites are pinned by one
// source of truth. Nothing in the shipping app calls `composeLiveRows` yet; S2 adds the call sites.
//
// Falsifiability, per group: dropping the nil guard in `composeLiveRows` reddens every `neutral` case; sorting the
// whole result instead of inserting reddens `user-only-row` and `user-only-row-mid-list` in opposite directions;
// omitting the `builtin:live` record injection reddens `empty-document`; letting a credential-bearing address
// through reddens `sensitive-merged-url`'s stream list, its issue count and its refusal message; folding a
// built-in name in the composer reddens `fold-gap-diagnostic`; rewording either diagnostic sentence on this port
// alone reddens `issueMessages`, and inventing a line number reddens `issueLines`; and minting a row for a
// streamless channel reddens `rowCount` on the cases whose documents hold an addressless member — there is none
// today, which is exactly why the seam block below, not a fixture case, carries the refused-document proof.

let composerFixturePath = "\(repoRoot)/Tests/fixtures/live-composer/composer_cases.json"

func composerJSONObject(_ path: String) -> [String: Any] {
    guard let data = FileManager.default.contents(atPath: path) else { fail("missing fixture \(path)") }
    guard let object = try? JSONSerialization.jsonObject(with: data), let json = object as? [String: Any] else {
        fail("fixture \(path) is not a JSON object")
    }
    return json
}

let composerFixture = composerJSONObject(composerFixturePath)

/// Required-by-contract reads. A shape the fixture was supposed to pin but does not is a harness bug, so these
/// fail loudly instead of skipping the checks that would have depended on them.
func composerRequired<T>(_ value: Any?, _ label: String, line: Int = #line) -> T {
    guard let typed = value as? T else { fail("\(label) is missing or not of the expected shape", line: line) }
    return typed
}

func composerStrings(_ value: Any?) -> [String] {
    (value as? [Any])?.compactMap { $0 as? String } ?? []
}

func composerObjects(_ value: Any?) -> [[String: Any]] {
    (value as? [Any])?.compactMap { $0 as? [String: Any] } ?? []
}

func composerLists(_ value: Any?) -> [String: [String]] {
    guard let object = value as? [String: Any] else { return [:] }
    var out: [String: [String]] = [:]
    for (key, raw) in object { out[key] = composerStrings(raw) }
    return out
}

func composerStringsByName(_ value: Any?) -> [String: String] {
    guard let object = value as? [String: Any] else { return [:] }
    var out: [String: String] = [:]
    for (key, raw) in object { out[key] = (raw as? String) ?? "\u{0}missing" }
    return out
}

func composerFlagsByName(_ value: Any?) -> [String: Bool] {
    guard let object = value as? [String: Any] else { return [:] }
    var out: [String: Bool] = [:]
    for (key, raw) in object { out[key] = (raw as? Bool) ?? false }
    return out
}

func composerCountsByName(_ value: Any?) -> [String: Int] {
    guard let object = value as? [String: Any] else { return [:] }
    var out: [String: Int] = [:]
    for (key, raw) in object { out[key] = (raw as? NSNumber)?.intValue ?? -1 }
    return out
}

/// A built-in row, built the way the network client builds one.
///
/// The runtime decoder is deliberately not used here: `LiveTVChannel.init(from:)` fills a missing `nanoid` with
/// a fresh UUID, so decoding the fixture would turn every identity check below into a comparison against a
/// random value and quietly make them unfalsifiable.
func composerBuiltIn(_ json: [String: Any]) -> LiveTVChannel {
    LiveTVChannel(nanoid: (json["nanoid"] as? String) ?? "",
                  name: (json["name"] as? String) ?? "",
                  sources: LiveTVStreams(streams: composerStrings(json["streams"])),
                  languages: composerStrings(json["languages"]),
                  country: (json["country"] as? String) ?? "",
                  isGeoBlocked: (json["isGeoBlocked"] as? Bool) ?? false)
}

let composerRowGroups = composerFixture["rows"] as? [String: Any] ?? [:]

func composerRows(_ groupNames: [String]) -> [LiveTVChannel] {
    groupNames.flatMap { composerObjects(composerRowGroups[$0]).map(composerBuiltIn) }
}

func composerNamed(_ rows: [LiveTVChannel], _ name: String, _ label: String, line: Int = #line) -> LiveTVChannel {
    guard let found = rows.first(where: { $0.name == name }) else { fail("\(label): no returned row named \(name)", line: line) }
    return found
}

/// True when the fixture's synthetic credential probe reaches *any* output of the composer.
///
/// `SECRETVALUE` appears in no built-in row, so this is a leak detector rather than a name filter: it catches the
/// whole family of ways a refused address could come back — an unfiltered copy, a canonicalization that kept the
/// query, or a row minted from the member that holds it. Both halves of the output are scanned, because an
/// address can survive the join inside a row *or inside the sentence that refuses it*: the refusal at
/// `LiveSourceComposer.swift:357` is written without address text on purpose, and this is the check that keeps it
/// that way. The fields are listed rather than rendered because `LiveTVChannel` has no test-visible description.
func composerOutputCarriesSecret(_ rows: [LiveTVChannel], _ issues: [CatalogIssue]) -> Bool {
    var texts: [String] = issues.map { "\($0.code) \($0.message)" }
    for row in rows {
        texts.append(contentsOf: [row.nanoid, row.name, row.country] + row.streams + row.languages)
    }
    return texts.contains { $0.contains("SECRETVALUE") }
}

/// The code keys a per-issue expectation map pins, sorted, so two maps can be compared as sets.
///
/// Comparing key sets is what stops a pin written under a misspelled issue code from sitting in the fixture
/// unread: an entry no port looks up cannot fail a suite, so the shape of the three expectation maps is asserted
/// instead of assumed.
func composerKeys(_ value: Any?) -> [String] {
    ((value as? [String: Any])?.keys.sorted()) ?? []
}

// The built-in identity is part of the cross-language contract: three ports that name the built-in playlist
// differently would be pinning three different behaviours while reading one fixture.
check(composerFixture["builtInPlaylistId"] as? String == LiveSourceComposer.builtInPlaylistId,
      "the fixture and the Swift composer name the built-in playlist identically")
check(composerFixture["builtInProviderNamespace"] as? String == LiveSourceComposer.builtInProviderNamespace,
      "and the built-in provider namespace identically")

let composerCases = composerObjects(composerFixture["cases"])
check(composerCases.count == 11, "the shared composer fixture carries exactly eleven cases")

for caseJSON in composerCases {
    let id: String = composerRequired(caseJSON["id"], "a composer case's id")
    let expect: [String: Any] = composerRequired(caseJSON["expect"], "\(id): expect")
    let built = composerRows(composerStrings(caseJSON["rows"]))
    let builtSnapshot = built

    // Three documented ways to reach "no usable document": a real object, an explicit JSON null, or
    // `rawDocument` bytes the seam refuses. Exactly one form must be present, or a fixture typo would silently
    // downgrade a merge case into a no-op case while every expectation below still matched.
    var state: LiveCatalogState?
    let documentForms = [caseJSON["document"] is [String: Any],
                         caseJSON["document"] is NSNull,
                         caseJSON["rawDocument"] is String]
    check(documentForms.filter { $0 }.count == 1,
          "\(id): states exactly one document form — an object, a null, or raw text")
    if let document = caseJSON["document"] as? [String: Any] {
        let text = must("\(id): fixture document re-serialises") {
            String(decoding: try JSONSerialization.data(withJSONObject: document), as: UTF8.self)
        }
        let decodedState = decoded(text, "\(id): fixture document decodes through the real codec")
        // Pinned against the codec's own output so a mistyped collection key cannot turn this case into a
        // different case: an ignored key would decode to an empty state and every merge assertion would pass
        // for the wrong reason.
        check(decodedState.playlists.count == composerObjects(document["playlists"]).count,
              "\(id): every fixture playlist survived the codec")
        check(decodedState.members.count == composerObjects(document["members"]).count,
              "\(id): every fixture member survived the codec")
        check(decodedState.sources.count == composerObjects(document["sources"]).count,
              "\(id): every fixture source survived the codec")
        state = decodedState
    } else if let raw = caseJSON["rawDocument"] as? String {
        expectThrows("\(id): the raw fixture document is undecodable by this build") {
            try LiveCatalogStateCodec.decode(Data(raw.utf8))
        }
        let refusedIsNeutral: Bool = composerRequired(expect["neutral"], "\(id): expect.neutral")
        check(refusedIsNeutral, "\(id): refused bytes are pinned as a neutrality case")
    }

    let composed = composeLiveRows(built, state)
    let expectedNames: [String] = composerRequired(expect["names"], "\(id): expect.names")

    let expectedRowCount: Int = composerRequired(expect["rowCount"], "\(id): expect.rowCount")
    check(composed.rows.count == expectedRowCount,
          "\(id): the composer returns exactly the expected number of rows")
    check(composed.rows.map(\.name) == expectedNames,
          "\(id): the rows come back in the expected order")

    let expectedStreams = composerLists(expect["rowStreams"])
    let expectedCountries = composerStringsByName(expect["rowCountry"])
    let expectedLanguages = composerLists(expect["rowLanguages"])
    let expectedGeo = composerFlagsByName(expect["rowGeoBlocked"])
    let expectedMinted = composerStringsByName(expect["mintedNanoid"])
    for name in expectedNames {
        let row = composerNamed(composed.rows, name, "\(id)")
        check(row.streams == composerRequired(expectedStreams[name], "\(id): rowStreams for \(name)"),
              "\(id): \(name) carries exactly its expected addresses")
        check(row.country == composerRequired(expectedCountries[name], "\(id): rowCountry for \(name)"),
              "\(id): \(name) carries the expected country")
        check(row.languages == composerRequired(expectedLanguages[name], "\(id): rowLanguages for \(name)"),
              "\(id): \(name) carries the expected languages")
        check(row.isGeoBlocked == composerRequired(expectedGeo[name], "\(id): rowGeoBlocked for \(name)"),
              "\(id): \(name) carries the expected geo-block")
        if let wanted = expectedMinted[name] {
            check(row.nanoid == wanted, "\(id): \(name) is identified by the catalog's logical channel id")
        }
    }

    // The one security property this file owns outright, checked on every case rather than only where the
    // fixture names it: the synthetic token in `sensitive-merged-url` is chosen so that no legitimate row text
    // can contain it, so a leak anywhere in the join shows up here too — including in a diagnostic message.
    check(!composerOutputCarriesSecret(composed.rows, composed.issues),
          "\(id): no credential-bearing text reaches a composed row or an issue message")

    // A built-in row keeps its own identity through the join, because the player's `stringId` and the favorites
    // document key on it. This is the check that catches a composer which "merges" by replacing the row.
    for input in builtSnapshot {
        check(composerNamed(composed.rows, input.name, "\(id): preserved").nanoid == input.nanoid,
              "\(id): \(input.name) keeps its built-in row id")
    }

    let codes = issueCodes(composed.issues)
    let expectedIssues = composerCountsByName(expect["issueCounts"])
    var expectedIssueTotal = 0
    for (code, count) in expectedIssues {
        expectedIssueTotal += count
        check(codes.filter { $0 == code }.count == count, "\(id): exactly \(count) \(code) issue(s) reported")
    }
    check(codes.count == expectedIssueTotal,
          "\(id): the composer reports no issue codes the fixture did not name")

    // The sentence and the line are contract, not prose. `issueMessages` carries a byte-for-byte copy of the
    // literal this port ships (`LiveSourceComposer.swift:104,345,357`), so a rewording that leaves the counts alone
    // goes red here instead of reaching a support log with three wordings for one condition. `issueLines` pins
    // `line`, which every composer issue leaves nil: a composed row is a join over catalog state, not a line of
    // a document, so a port that began reporting a line number would be claiming evidence it does not have.
    let expectedMessages = composerStringsByName(expect["issueMessages"])
    let expectedLines = expect["issueLines"] as? [String: Any] ?? [:]
    let pinnedIssueCodes = composerKeys(expect["issueCounts"])
    check(composerKeys(expect["issueMessages"]) == pinnedIssueCodes,
          "\(id): issueMessages pins exactly the codes issueCounts names")
    check(composerKeys(expect["issueLines"]) == pinnedIssueCodes,
          "\(id): issueLines pins exactly the codes issueCounts names")
    for issue in composed.issues {
        let wantedMessage: String = composerRequired(expectedMessages[issue.code], "\(id): issueMessages for \(issue.code)")
        check(issue.message == wantedMessage,
              "\(id): \(issue.code) states the shared sentence rather than a Swift-only rewording")
        guard let pinnedLine = expectedLines[issue.code] else {
            fail("\(id): issueLines has no pin for \(issue.code)")
        }
        if pinnedLine is NSNull {
            check(issue.line == nil, "\(id): \(issue.code) carries no source line, as the fixture states")
        } else if let number = pinnedLine as? NSNumber {
            check(issue.line == number.intValue, "\(id): \(issue.code) carries the line the fixture says it has")
        } else {
            fail("\(id): issueLines for \(issue.code) is neither null nor a number")
        }
    }

    // Neutrality is pinned both ways. A case flagged `neutral` must return the caller's own array element for
    // element; a case not flagged must *change* something, so a fixture whose document quietly stopped meaning
    // anything (a renamed key, a dropped association) fails here instead of passing its own merge assertions
    // while doing nothing in the app.
    let wantsNeutral = (expect["neutral"] as? Bool) ?? false
    let isNeutralOutput = composed.rows == builtSnapshot
    if wantsNeutral {
        check(isNeutralOutput, "\(id): neutrality — the rows are the caller's own rows, element for element")
    } else {
        check(!isNeutralOutput, "\(id): this case is not flagged neutral, so its rows must differ from its input")
    }
    // Stated explicitly rather than left to the line below it: the list the caller handed over is the same list,
    // same length, same rows, in the same order, after composing. This is the port where the rule is hardest to
    // break by accident — `LiveTVChannel` is a struct, its fields are `let`, and the parameter is not `inout`,
    // so a callee cannot reach the caller's storage at all. That is the point of pinning it: if the row type
    // ever becomes a class, or the signature takes `inout`, or a sort is applied to the parameter, this pair of
    // checks is what fails instead of the claim quietly becoming false. Minimal mutation that turns it red:
    // declare `composeLiveRows(_ rows: inout [LiveTVChannel], …)` and sort `rows` in place.
    check(built.count == builtSnapshot.count, "\(id): the caller's list keeps its length")
    check(built == builtSnapshot, "\(id): composing never mutates the caller's list")
    check(composeLiveRows(built, state).rows == composed.rows,
          "\(id): the same inputs compose to the same rows, so a refresh cannot shuffle the list")

    if let pin = caseJSON["unifiedMemberCount"] as? [String: Any] {
        guard let mergedState = state else { fail("\(id): a unified-member pin needs a document") }
        let memberID: String = composerRequired(pin["channelOfMember"], "\(id): unifiedMemberCount.channelOfMember")
        let wanted: Int = composerRequired(pin["count"], "\(id): unifiedMemberCount.count")
        let channel = buildUnifiedChannels(mergedState).first { $0.memberIds.contains(memberID) }
        check(channel?.memberIds.count == wanted,
              "\(id): the unified layer holds \(wanted) members for that channel")
    }
}

// MARK: The secret-reference drop is recorded, and it is not a refusal
//
// The sweep above already pins `credentialSourceExcluded: 1` for `sole-secret-ref-source`, and its "no issue codes
// the fixture did not name" check makes that count exact — but the rule the disclosure seam depends on is about the
// *other* code. `_contributedUrls` drops a source carrying `streamSecretRef` before the sensitive-URL branch can see
// it, so an address the document never held must not read as an address withheld from the user: the two codes have
// to stay separate or a Persian sentence would claim a concealment that never happened. This port does have a
// disclosure count now — `liveMultiSourceCredentialRefusalCount` at `Sources/Core/LiveMultiSource.swift:153-155`,
// reached from `:141` since task #76's A-slice composed at `:132` — but still no sentence for it (`:100-101`). The
// filter below is that count's harness twin, and it is the same expression Dart and webOS use in theirs:
// select on the refusal code, count, require zero. Each of the other two ports pins its own count at that count's
// real site, in `test/live_multi_source_test.dart` and `Tests/webos/live_multi_source.test.js`.
check(LiveComposerIssueCode.credentialExcluded == "credentialSourceExcluded",
      "the Swift exclusion code is the literal the fixture counts, not a port-only spelling")
guard let excludedCase = composerCases.first(where: { ($0["id"] as? String) == "sole-secret-ref-source" }),
      let excludedDocument = excludedCase["document"] as? [String: Any] else {
    fail("the shared fixture must carry a `sole-secret-ref-source` case with a document")
}
let excludedText = must("the exclusion case re-serialises") {
    String(decoding: try JSONSerialization.data(withJSONObject: excludedDocument), as: UTF8.self)
}
let excludedIssues = composeLiveRows(
    composerRows(composerStrings(excludedCase["rows"])),
    decoded(excludedText, "sole-secret-ref-source: the document decodes through the real codec")
).issues
let excludedCodes = issueCodes(excludedIssues)
check(excludedCodes.filter { $0 == LiveComposerIssueCode.credentialExcluded }.count == 1,
      "sole-secret-ref-source: the dropped source leaves exactly one exclusion behind")
check(excludedCodes.filter { $0 == LiveComposerIssueCode.secretRefusal }.isEmpty,
      "sole-secret-ref-source: and no refusal, so a count filtered on the refusal code stays zero")

// MARK: B4-3 S1 seam: a refused document cannot reach the row list

let composerRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    .appendingPathComponent("ccloud-live-composer-\(ProcessInfo.processInfo.processIdentifier)", isDirectory: true)
let composerFM = FileManager.default
must("creating the composer scratch directory") { try composerFM.createDirectory(at: composerRoot, withIntermediateDirectories: true) }

guard let corruptCase = composerCases.first(where: { ($0["id"] as? String) == "corrupt-document" }),
      let rawText = corruptCase["rawDocument"] as? String else {
    fail("the shared fixture must carry a `corrupt-document` case with `rawDocument`")
}
let seamRows = composerRows(composerStrings(corruptCase["rows"]))
let seamURL = composerRoot.appendingPathComponent("corrupt.json")
let seamStore = LiveCatalogStore(fileURL: seamURL)
must("planting the corrupt fixture document") { try Data(rawText.utf8).write(to: seamURL, options: .atomic) }

let seamLoad = seamStore.load()
check(seamLoad.status == .corrupt, "the seam reports the fixture's undecodable bytes as corrupt")
check(seamLoad.state == nil, "and hands back no state, which is what makes the composer's nil path the real path")
let seamBytesBefore = must("capturing the corrupt bytes") { try Data(contentsOf: seamURL) }
let seamComposed = composeLiveRows(seamRows, seamLoad.state)
let seamBytesAfter = must("re-reading after composing") { try Data(contentsOf: seamURL) }
check(seamComposed.rows == seamRows, "I16: a refused document leaves today's row list identical")
check(seamComposed.issues.isEmpty, "and a refused document is not a composer failure")
check(seamBytesBefore == seamBytesAfter, "I16: reading and composing write nothing — the document survives byte for byte")

// The seam's `absent` answer is the seeded empty state, not nil, so a device that never stored a catalog reaches
// the composer through the full path. Only the real store can show that.
let freshURL = composerRoot.appendingPathComponent("fresh.json")
let freshStore = LiveCatalogStore(fileURL: freshURL)
let freshLoad = freshStore.load()
check(freshLoad.status == .absent, "a device with no live catalog reads as absent")
check(freshLoad.state == LiveCatalogStore.seeded(LiveCatalogState.empty),
      "and the seam hands back the canonical empty state, not nil")
check(composeLiveRows(seamRows, freshLoad.state).rows == seamRows,
      "I16: an absent catalog composes to today's list through the real seam")
check(!composerFM.fileExists(atPath: freshURL.path), "and asking for it created no document")

must("storing an empty catalog") { _ = freshStore.save(LiveCatalogState.empty) }
let emptyLoad = freshStore.load()
check(emptyLoad.status == .ok, "the empty catalog the seam just wrote reads back as ok")
check(composeLiveRows(seamRows, emptyLoad.state).rows == seamRows,
      "I16: an empty stored catalog composes to today's list through the real seam")
check(composerFM.fileExists(atPath: freshURL.path), "the only document that exists is the one an explicit save wrote")

try? composerFM.removeItem(at: composerRoot)

// MARK: Task #133 NB-1: the composer seam cannot carry a rendition reference into the row list
//
// The parser-side non-carriage proof pins that a `#EXT-X-MEDIA` URI never becomes a *row* while parsing. This is the
// other half of the claim: the same document, read back from the persisted seam and composed, still cannot put a
// rendition reference into the list a user sees, because `contributedURLs` reads `ChannelSourceRecord.streamUrl` and
// nothing else. `built: []` is deliberate — with no anchor rows every catalog channel is minted through `row(for:)`,
// which the composer sorts by host name, so the expected membership below is closed-world rather than a proxy. The
// playlist record is required rather than decorative: `buildUnifiedChannels` skips a member whose playlist is absent
// or disabled (`Sources/Core/UnifiedLiveCatalog.swift:24,36`), so a state with no record contributes nothing and every
// check here would pass vacuously.
let renditionComposition = LiveCatalogState(
    schemaVersion: 1,
    playlists: [identityPlaylist("playlist:renditions")],
    members: renditionRegistry.members,
    sources: renditionRegistry.sources,
    associations: [],
    preferences: [],
    recentWatches: [],
    logicalIdByMemberId: [:]
)
let renditionComposed = composeLiveRows([], renditionComposition)
let renditionRowURLs = renditionComposed.rows.flatMap { $0.sources.streams }
check(renditionComposed.rows.count == 3,
      "the rendition document composes to its three rows, so the seam is exercised rather than empty")
check(renditionRowURLs.count == 3, "one address per row, and the composer invented no fourth")
for token in renditionSentinels {
    check(!renditionRowURLs.contains(where: { $0.contains(token) }),
          "a minted row carries a rendition reference: \(token)")
}
check(Set(renditionRowURLs) == Set(renditionURLs),
      "closed world: the minted addresses are exactly the ones the parse accepted")
check(renditionComposed.rows.map(\.name) == ["Bare TV", "Plain TV", "Sub TV"],
      "the minted rows arrive in the composer's own order, and no rendition attribute became a name")
check(renditionComposed.issues.isEmpty,
      "a rendition document is no composer event at all: not a gap, not an exclusion, not a refusal")

// The anchored half of the same seam: when a built-in row claims the station, the addresses come back through
// `union` rather than `row(for:)`, which is the path that would carry a smuggled URL into a row the user already has.
// Only absence and closed-world membership are pinned here, because which rows fold and in what order is the join's
// own contract, already pinned by the eleven shared fixture cases.
let anchoredComposed = composeLiveRows(
    [
        LiveTVChannel(
            nanoid: "SubTV.ir",
            name: "Sub TV",
            sources: LiveTVStreams(streams: ["https://sub.example/live.m3u8"]),
            languages: [],
            country: "IR",
            isGeoBlocked: false
        )
    ],
    renditionComposition
)
let anchoredRowURLs = anchoredComposed.rows.flatMap { $0.sources.streams }
check(anchoredRowURLs.contains("https://sub.example/live.m3u8"),
      "the anchored row keeps its own address, so the closed-world check below is not vacuous")
for token in renditionSentinels {
    check(!anchoredRowURLs.contains(where: { $0.contains(token) }),
          "an anchored row carries a rendition reference: \(token)")
}
check(anchoredRowURLs.allSatisfy { renditionURLs.contains($0) },
      "closed world on the union path: nothing reaches a joined row that the playlist did not state")

// MARK: - Task B4-3 S3: the shared document ceiling
//
// The three ports share one ceiling for the stored live-catalog document, frozen in
// `Tests/fixtures/live-composer/store_limits.json` and mirrored by a named literal in each port's store seam.
// The boundary checks below are the Swift half of the same four shapes the Dart suite pins in
// `test/live_catalog_store_test.dart` and the webOS suite pins in `Tests/webos/live_catalog_store.test.js`:
// exactly at the ceiling saves and reads back, one byte over is refused without touching the prior document, a
// planted oversized document is corrupt without being cleared, and every port's constant equals the fixture's
// number. The unit is UTF-8 bytes of the encoded document (`Data.count`), asserted on the encoded bytes before
// anything is saved or planted, so the tests sit on the exact byte rather than an approximation.
//
// Falsifiability: raising the ceiling by one reddens the fixture-agreement check; deleting the write gate
// reddens the one-byte-over check; moving the read gate after `migrate` reddens the planted-oversized check;
// making the refused path destructive reddens the prior-document-intact check; and turning the read gate
// into `>=` reddens the exactly-at-the-ceiling read-back. Each is run and its literal failure text recorded
// before this block shipped, per plan §29.7.

let ceilingRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    .appendingPathComponent("ccloud-live-foundation-ceiling-\(ProcessInfo.processInfo.processIdentifier)", isDirectory: true)
let ceilingFM = FileManager.default
must("creating the ceiling scratch directory") { try ceilingFM.createDirectory(at: ceilingRoot, withIntermediateDirectories: true) }
let ceilingURL = ceilingRoot.appendingPathComponent(LiveCatalogStore.fileName)
let ceilingStore = LiveCatalogStore(fileURL: ceilingURL)

let ceilingLimits = composerJSONObject("\(repoRoot)/Tests/fixtures/live-composer/store_limits.json")
check(ceilingLimits["constant"] as? String == "liveCatalogMaxDocumentBytes",
      "the ceiling fixture names the literal every port mirrors")
check(ceilingLimits["unit"] as? String == "UTF-8 bytes of the encoded document",
      "the ceiling unit is bytes of the encoded document, never characters")
check(ceilingLimits["liveCatalogMaxDocumentBytes"] as? Int == LiveCatalogStore.liveCatalogMaxDocumentBytes,
      "the Swift ceiling equals the shared fixture value, so a drift turns this harness red instead of writing documents the other ports cannot read")

/// A member whose display name carries the ASCII filler while `normalizedName` keeps the base name's fold:
/// padding the name itself would push every filler character into the fold a second time and double the cost.
/// Every other field is carried verbatim from the base member, so a dropped optional field cannot silently
/// move the byte arithmetic.
func ceilingMember(filler: String) -> ChannelMember {
    let base = identityMember("member:ceiling", name: "IRIB 1", country: "IR")
    return ChannelMember(
        memberId: base.memberId,
        playlistId: base.playlistId,
        providerNamespace: base.providerNamespace,
        providerChannelId: base.providerChannelId,
        displayName: base.displayName + filler,
        normalizedName: base.normalizedName,
        logoUrl: base.logoUrl,
        group: base.group,
        countryCode: base.countryCode,
        languages: base.languages,
        tvgId: base.tvgId,
        ordinal: base.ordinal
    )
}

/// A one-playlist, one-member state whose encoded document is exactly [target] UTF-8 bytes long, padded in
/// `displayName` with ASCII filler. The encoded length is asserted here, before any caller saves or plants the
/// result, so the boundary tests sit on the exact byte.
func ceilingState(paddedTo target: Int) -> LiveCatalogState {
    let base = identityState(
        playlists: [identityPlaylist("playlist:a")],
        members: [identityMember("member:ceiling", name: "IRIB 1", country: "IR")],
        mapping: [:]
    )
    let baseData = (try? LiveCatalogMigration.encode(base)) ?? Data()
    check(!baseData.isEmpty, "ceiling fixture: the base document encodes")
    let deficit = target - baseData.count
    check(deficit >= 0, "ceiling fixture: the base document fits under the requested target")
    let padded = identityState(
        playlists: base.playlists,
        members: [ceilingMember(filler: String(repeating: "a", count: deficit))],
        mapping: [:]
    )
    let paddedData = (try? LiveCatalogMigration.encode(padded)) ?? Data()
    check(paddedData.count == target,
          "ceiling fixture: the padded document is exactly the requested size, or the boundary under test is not the boundary")
    return padded
}

// Exactly at the ceiling: saved, and readable by a fresh store over the same file.
let ceilingAt = ceilingState(paddedTo: LiveCatalogStore.liveCatalogMaxDocumentBytes)
let ceilingSaved = ceilingStore.save(ceilingAt)
check(ceilingSaved.status == .saved, "a document exactly at the ceiling is saved")
check(ceilingSaved.isUsable, "and a saved boundary document hands back the state it wrote")

let ceilingReopened = LiveCatalogStore(fileURL: ceilingURL)
let ceilingRead = ceilingReopened.load()
check(ceilingRead.status == .ok, "the same build reads what it wrote, at the boundary itself")
check(ceilingRead.state?.members.first?.memberId == "member:ceiling",
      "and the boundary document is the one that loads")

// One byte over: refused before any write, the prior document intact and loadable.
let ceilingOver = ceilingState(paddedTo: LiveCatalogStore.liveCatalogMaxDocumentBytes + 1)
let ceilingRefused = ceilingStore.save(ceilingOver)
check(ceilingRefused.status == .refused, "one byte over the ceiling is refused")
check(ceilingRefused.message == LiveCatalogStore.oversizedDocumentMessage,
      "with the fixed diagnostic, carrying no document text")
check(ceilingRefused.state == nil, "a refused save hands back nothing to believe in")
check(ceilingRefused.isUsable == false, "and is not usable")
let refusedPriorBytes = must("re-reading the stored bytes after the refusal") { try Data(contentsOf: ceilingURL) }
check(refusedPriorBytes.count == LiveCatalogStore.liveCatalogMaxDocumentBytes,
      "the refusal happened before any write: the file still holds the at-ceiling document")
let ceilingAfterRefusal = ceilingStore.load()
check(ceilingAfterRefusal.status == .ok, "refusing must never cost the user their catalog")
check(ceilingAfterRefusal.state?.members.first?.memberId == "member:ceiling",
      "and it is the prior document that loads")

// Planted oversized: corrupt before decode, disclosed, bytes preserved, explicit save still replaces.
let plantedOver = ceilingState(paddedTo: LiveCatalogStore.liveCatalogMaxDocumentBytes + 1)
let plantedData = (try? LiveCatalogMigration.encode(plantedOver)) ?? Data()
must("planting an oversized document") { try plantedData.write(to: ceilingURL, options: .atomic) }
let plantedRead = ceilingStore.load()
check(plantedRead.status == .corrupt, "a stored document over the ceiling is corrupt")
check(plantedRead.message == LiveCatalogStore.oversizedDocumentMessage,
      "and the diagnostic names the size, not the decode")
check(plantedRead.state == nil, "an oversized document may not arrive as a readable catalog")
check(plantedRead.isUsable == false, "so no caller can render it")
let plantedBytesAfter = must("re-reading the oversized bytes") { try Data(contentsOf: ceilingURL) }
check(plantedBytesAfter == plantedData, "the oversized bytes survive the read")
check(ceilingStore.hasStoredDocument, "presence is still reported without decoding")
let ceilingRecovered = ceilingStore.save(ceilingAt)
check(ceilingRecovered.status == .saved, "an explicit save replaces what the build cannot read")
check(ceilingStore.load().status == .ok, "and the store reads normally again")

try? ceilingFM.removeItem(at: ceilingRoot)

// MARK: A-slice phase 1: the Swift wrapper is a view builder, not a second composer
//
// `Sources/Core/LiveMultiSource.swift` is the Swift half of `flutter_app/lib/core/live_multi_source.dart` and
// `webos_app/app/js/live_multi_source.js`, and until this commit this port had no wrapper at all: the composer had
// zero call sites, so the gate, the stage vocabulary and the refusal filter existed only as prose in a header comment.
// Nothing under `Sources/UI/**` calls the new function — `Sources/UI/Live/LiveTVView.swift:85` still fills its list
// from `LiveTVCatalog.shared.channels(for:)` — so every check below is a *contract* check on a pure function, which is
// the only kind of Swift evidence this repository is allowed to claim under the GitHub-only mandate.
//
// Each input is a shared fixture case read the way the sweep above reads it, never a hand-built row list: an invented
// input would let the wrapper pass while the composer it delegates to disagreed, and the whole point of the wrapper is
// that it adds no rule of its own. `expect.neutral` in the fixture is not consulted here — these checks pin the
// wrapper's *stage* and *count*, which is the half the fixture cannot express.
func wrapperCase(_ caseID: String) -> (id: String, built: [LiveTVChannel], state: LiveCatalogState?) {
    guard let caseJSON = composerCases.first(where: { ($0["id"] as? String) == caseID }) else {
        fail("the shared fixture must carry a `\(caseID)` case for the wrapper to read")
    }
    var state: LiveCatalogState?
    if let document = caseJSON["document"] as? [String: Any] {
        let text = must("\(caseID): the wrapper's fixture document re-serialises") {
            String(decoding: try JSONSerialization.data(withJSONObject: document), as: UTF8.self)
        }
        state = decoded(text, "\(caseID): the wrapper's document decodes through the real codec")
    }
    return (caseID, composerRows(composerStrings(caseJSON["rows"])), state)
}

// (a) — brief item 3(a). The toggle is a parameter, and off means off: Dart `:168`'s first clause. `user-only-row` is
// the case used here because its document really does add a row: if the `!enabled` clause were deleted, the stage below
// would become `.joined`, the row count would grow by one, and all three checks would go red together.
let wrapperAdditive = wrapperCase("user-only-row")
let wrapperToggleOff = readLiveMultiSource(
    countryCode: "IR", enabled: false, built: wrapperAdditive.built, state: wrapperAdditive.state
)
check(wrapperToggleOff.stage == .off,
      "LiveMultiSource: an off toggle reports the off stage rather than a join that never ran")
check(wrapperToggleOff.rows == wrapperAdditive.built,
      "and hands back the caller's list element for element, even when a document was available")
check(wrapperToggleOff.credentialRefusals == 0,
      "with no count at all, because the composer was never asked to run")

// (b) — brief item 3(b). The Iran gate: Dart `:33` applied at `:168-170`. Both halves are pinned: a foreign country
// must not join, and a lowercase code must, because the Dart expression uppercases its input. Drop `uppercased()` and
// the third check goes red; drop the comparison and the first two do.
let wrapperForeign = readLiveMultiSource(
    countryCode: "DE", enabled: true, built: wrapperAdditive.built, state: wrapperAdditive.state
)
check(wrapperForeign.stage == .off,
      "LiveMultiSource: a non-Iranian list is never joined, however usable the stored document is")
check(wrapperForeign.rows == wrapperAdditive.built,
      "and that list is the caller's own, untouched")
let wrapperLowerCased = readLiveMultiSource(
    countryCode: "ir", enabled: true, built: wrapperAdditive.built, state: wrapperAdditive.state
)
check(wrapperLowerCased.stage == .joined,
      "the gate uppercases its input, exactly like Dart's countryCode.toUpperCase(), so 'ir' is not a silent off")
check(wrapperLowerCased.rows.count == wrapperAdditive.built.count + 1
      && wrapperLowerCased.rows.contains { $0.name == "BBC Persian" },
      "and that join really merged: the stored-only row arrived through the wrapper")
check(liveMultiSourceCountryCode == "IR",
      "the Swift gate names the same country as `liveMultiSourceCountryCode = 'IR'` in the Dart port, not a fourth spelling")

// (c) — brief item 3(e), the degraded half. The gate's other input: a nil state is the wrapper's single "the stored
// catalog could not take part" value, and it must fall back rather than empty the screen — Dart `:192-202`.
// `absent-document` is the fixture's own no-document case. Delete this branch and the composer's nil path still
// returns the caller's list, so only the first check tells a degraded read from a join — which is exactly why it exists.
let wrapperNoDocument = wrapperCase("absent-document")
let wrapperDegraded = readLiveMultiSource(
    countryCode: "IR", enabled: true, built: wrapperNoDocument.built, state: nil
)
check(wrapperDegraded.stage == .degraded,
      "LiveMultiSource: an unusable document degrades instead of pretending a join happened")
check(wrapperDegraded.rows == wrapperNoDocument.built,
      "and the disclosure path is today's list, never an empty screen")
check(wrapperDegraded.credentialRefusals == 0,
      "with no invented count: a composer that never ran leaves nothing to report, which is the rule `status` follows in Dart")

// (d) — brief items 3(c) and 3(d), plus the positive control and the other half of 3(e). The count is filtered on the
// refusal code alone, so neither of the two non-refusal codes reaches it. Three fixture inputs are used, in the order
// that makes each claim falsifiable on its own:
//
//   * `fold-gap-diagnostic`'s row groups over an empty-but-usable state produce exactly one `builtinFoldGap` and no
//     refusal (fixture `:805`), so a wrapper that counted issues by total would return 1 here. The first check pins
//     that the input really carries the gap — without it the zero below would be vacuous.
//   * `sensitive-merged-url` withholds one clean-but-credential-bearing address (fixture `'secretStorageUnavailable': 1`),
//     so the count must be 1. This is the positive control: a filter written to always return zero would pass every
//     other check in this section and fail this one.
//   * `sole-secret-ref-source` carries the task #75 exclusion and no refusal, so the count must stay 0. Widen the
//     filter to include `credentialSourceExcluded` and the last check goes red — that is the exact drift that would
//     make a Persian sentence claim a concealment the document never contained.
//
// The `joined` stage on the fold-gap case is the second half of item 3(e): an empty stored document that adds nothing is
// the designed outcome, not a degradation (Dart `:104-111`), so a change that reported "nothing to add" as `degraded`
// would warn a user whose setup is fine and turn these checks red.
let wrapperFold = wrapperCase("fold-gap-diagnostic")
let wrapperFoldIssues = composeLiveRows(wrapperFold.built, LiveCatalogState.empty)
check(issueCodes(wrapperFoldIssues.issues).filter { $0 == LiveComposerIssueCode.foldGap }.count == 1,
      "the fold-gap input really reaches the composer once, so the zero below is a filter result and not an empty list")
let wrapperEmptyDocument = wrapperCase("empty-document")
check(wrapperEmptyDocument.state == LiveCatalogState.empty,
      "the empty state used below is the fixture's own valid-but-empty document, not a hand-built stand-in for it")
let wrapperFoldView = readLiveMultiSource(
    countryCode: "IR", enabled: true, built: wrapperFold.built, state: LiveCatalogState.empty
)
check(wrapperFoldView.stage == .joined,
      "a usable document with nothing to add is a join, not a warning the user cannot act on")
check(wrapperFoldView.rows == wrapperFold.built,
      "and joining with nothing changes nothing about the list")
check(wrapperFoldView.credentialRefusals == 0,
      "so a measured normalisation gap never reaches a count a user could read")

let wrapperSensitive = wrapperCase("sensitive-merged-url")
let wrapperSensitiveView = readLiveMultiSource(
    countryCode: "IR", enabled: true, built: wrapperSensitive.built, state: wrapperSensitive.state
)
check(wrapperSensitiveView.stage == .joined,
      "LiveMultiSource: the refusal case is a join, because the composer ran and chose to withhold")
check(wrapperSensitiveView.credentialRefusals == 1,
      "and one withheld address reads as exactly one refusal — the count is not hardwired to zero")

let wrapperExcluded = wrapperCase("sole-secret-ref-source")
let wrapperExcludedCodes = issueCodes(composeLiveRows(wrapperExcluded.built, wrapperExcluded.state).issues)
check(wrapperExcludedCodes.filter { $0 == LiveComposerIssueCode.credentialExcluded }.count == 1,
      "the exclusion input really carries one credentialSourceExcluded issue for the wrapper to look past")
check(wrapperExcludedCodes.filter { $0 == LiveComposerIssueCode.secretRefusal }.isEmpty,
      "and no refusal, which is what makes the count below a filter result rather than a coincidence")
let wrapperExcludedView = readLiveMultiSource(
    countryCode: "IR", enabled: true, built: wrapperExcluded.built, state: wrapperExcluded.state
)
check(wrapperExcludedView.stage == .joined,
      "the excluded source still composes over a usable document")
check(wrapperExcludedView.credentialRefusals == 0,
      "and an address the document never held is not counted as an address withheld from the user")

// (e) — beyond the brief's five items: the caller's list survives the read, and its order survives inside the result.
// Dart states the same rule at `:159-161` (G7). Swift arrays are value types, so this pins the observable property
// rather than trusting the type system: a wrapper that sorted or filtered `built` in place would still compile and
// would fail here, and so would one that handed the catalog's `userOrder` sort back to the screen.
let wrapperBuiltBefore = wrapperAdditive.built
let wrapperJoined = readLiveMultiSource(
    countryCode: "IR", enabled: true, built: wrapperAdditive.built, state: wrapperAdditive.state
)
check(wrapperAdditive.built == wrapperBuiltBefore,
      "LiveMultiSource: reading through the wrapper never mutates the caller's list")
check(wrapperJoined.rows != wrapperAdditive.built,
      "LiveMultiSource: a real join is observable in the rows, so the order check below is not comparing a list with itself")
// The order claim compares **names**, not rows: a merged built row is a `union` of the caller's row and the member,
// so full-row equality would test the composer's merge semantics instead of the property here, which is only that the
// caller's rows keep their relative sequence whatever the join inserted around them.
let wrapperBuiltNames = wrapperAdditive.built.map(\.name)
check(wrapperJoined.rows.filter { wrapperBuiltNames.contains($0.name) }.map(\.name) == wrapperBuiltNames,
      "and the caller's rows keep their relative order inside the joined list — the built-in prefix is never re-sorted, "
      + "so a refresh cannot swap two rows the user already counted")

// MARK: - Task #130 item I-2: the caption-bearing shared document
//
// §71 pinned this port's caption contract three ways: against inline JSON written above, against the recipe
// vectors in `Tests/fixtures/subtitle-tracks/recipe_vectors.json`, and against the relations the other two ports
// claim. What no port had was one caption-bearing *document* that all three decode. `catalog-subtitles-v1.json`
// is those bytes, and the checks below are this port's half of item I-2: within one port, decode → encode → decode
// deep-equality is the assertion. The serialized output of three writers is never compared, because the write
// sides deliberately disagree (this port sorts keys and omits nil optionals, `playlist_contracts.js` spells every
// member, and no cross-port byte claim is part of the contract recorded in §72.0).
//
// Scope note for item G, recorded here because this is where the caption contract is now read end to end: the
// recipe vectors cover BMP text only. Lone-surrogate input — a dangling UTF-16 half, which is what an astral-plane
// name becomes if a provider splits it — is neither specified nor tested on any port, and this round adds no
// four-byte case. `StableKeyHash` hashes UTF-8 bytes of whatever `String` it is handed, so a lone surrogate has a
// defined Swift-side byte form but no defined *contractual* one; a later round that wants that guarantee has to
// write the rule first, on all three ports, before a vector can pin it.
let subtitleDocText = fixtureText("catalog-subtitles-v1.json")
let subtitleDocRoot = (must("parsing the caption-bearing shared document") {
    try JSONSerialization.jsonObject(with: Data(subtitleDocText.utf8))
} as? [String: Any]) ?? [:]
let subtitleDocSources = (subtitleDocRoot["sources"] as? [[String: Any]]) ?? []
let subtitleDocPreferences = (subtitleDocRoot["preferences"] as? [[String: Any]]) ?? []
// The counts the document declares are part of its contract, the same way `vectorCount` is in the recipe file:
// every port asserts them against the arrays it actually walked, so a row added here cannot end up read by one
// port and missed by another.
check(subtitleDocSources.count == ((subtitleDocRoot["caseCount"] as? Int) ?? -1),
      "the caption-bearing document holds exactly the number of source cases it declares")
check(subtitleDocPreferences.count == ((subtitleDocRoot["preferenceCount"] as? Int) ?? -1),
      "and exactly the number of preference rows it declares")
var subtitleDocTrackCounts: [Int] = []
for row in subtitleDocSources {
    for track in (row["subtitleTracks"] as? [[String: Any]]) ?? [] {
        subtitleDocTrackCounts.append(track.keys.count)
    }
}
check(subtitleDocTrackCounts.count == ((subtitleDocRoot["trackTotal"] as? Int) ?? -1),
      "every descriptor the document counts was walked here, so no caption row hides behind a key this port never read")
check(subtitleDocSources.map { $0.keys.count } == ((subtitleDocRoot["sourceKeyCounts"] as? [Int]) ?? []),
      "the per-row field census holds on these bytes, so a stated caption list really is the eighteenth field of a source record")
check(subtitleDocTrackCounts == ((subtitleDocRoot["trackKeyCounts"] as? [Int]) ?? []),
      "and the descriptor census is the input-side counterpart of the seven-key shape: a full track is seven keys, a sparse one can be one")
let subtitleDocState = decoded(subtitleDocText, "caption-bearing shared document decode")
let subtitleDocOnce = decoded(
    encodedText(subtitleDocState, "caption-bearing shared document encode"),
    "caption-bearing shared document re-decode"
)
check(subtitleDocOnce == subtitleDocState,
      "decode then encode then decode gives back the same state, so this port's writer cannot lose a caption case")
let subtitleDocTwice = decoded(
    encodedText(subtitleDocOnce, "second caption-bearing encode"),
    "second caption-bearing re-decode"
)
check(subtitleDocTwice == subtitleDocOnce,
      "and the round trip is a fixed point rather than a rewrite that drifts one step at a time")
check(subtitleDocState.sources.count == 6 && subtitleDocState.preferences.count == 6,
      "the typed view holds all six caption cases, including the two rows that state no captions at all")
check(subtitleDocState.sources[0].subtitleTracks.count == 2
          && subtitleDocState.sources[0].subtitleTracks[1]
              == SubtitleTrackDescriptor(trackId: "sub:migfull2", groupId: "gmigalpha", language: "ara",
                                         name: "Migcaptwo", autoSelect: false, defaultOn: true, forced: true),
      "a full descriptor keeps all seven members, so the default and forced statements a provider made survive decoding")
check(subtitleDocState.sources[1].subtitleTracks[0] == SubtitleTrackDescriptor(trackId: "sub:migsparse1"),
      "a descriptor stating only its id decodes to nil optionals over false flags, which is silence rather than a guess")
check(subtitleDocState.sources[1].subtitleTracks[1].language == "fas"
          && subtitleDocState.sources[1].subtitleTracks[1].name == nil
          && subtitleDocState.sources[1].subtitleTracks[1].groupId == nil,
      "stating one optional member leaves the other two unstated rather than empty, so a name is never invented here")
check(subtitleDocState.sources[2].subtitleTracks[0].language == ""
          && subtitleDocState.sources[2].subtitleTracks[0].groupId == "",
      "a present-but-empty string is a stated value and stays the empty string, the input side of the recipe's nil-equals-empty rule")
check(subtitleDocState.sources[3].subtitleTracks.isEmpty && subtitleDocState.sources[4].subtitleTracks.isEmpty,
      "a row that omitted the key and a row that spelled an empty list answer the same question, so an older document still loads")
check(subtitleDocState.sources[5].streamUrl == ""
          && subtitleDocState.sources[5].streamSecretRef == "secret:ccloud-mig-s-6"
          && subtitleDocState.sources[5].subtitleTracks.count == 1,
      "a secret-backed row keeps its captions without carrying an address, so the address-omission rule and this field are independent")
let subtitleDocEnabled: [Bool] = [true, true, false, true, true, false]
let subtitleDocSelections: [String?] = ["sub:migfull2", nil, "sub:migempty1", nil, nil, "sub:migmissing"]
check(subtitleDocState.preferences.map(\.subtitlesEnabled) == subtitleDocEnabled,
      "the caption switch reads exactly as the six rows state it, with an absent key and an explicit null both meaning the documented default")
check(subtitleDocState.preferences.map(\.selectedSubtitleTrackId) == subtitleDocSelections,
      "and a stored choice survives as an opaque id, including the row whose choice points at nothing this catalog lists")
check(resolveSubtitleTrack(subtitleDocState.sources[0], "sub:migfull2")?.trackId == "sub:migfull2",
      "a stored id that exists in its own source's list resolves to that descriptor")
check(resolveSubtitleTrack(subtitleDocState.sources[0], nil) == nil,
      "no stored selection is no selection, and never the first entry of the provider list")
check(resolveSubtitleTrack(subtitleDocState.sources[4], "sub:migfull1") == nil
          && resolveSubtitleTrack(subtitleDocState.sources[3], "sub:migfull1") == nil,
      "an empty caption list and an absent one both answer no preference, whatever id was stored")
check(resolveSubtitleTrack(subtitleDocState.sources[0], "sub:migempty1") == nil,
      "an id belonging to another source of the same channel is not this source's track")
check(resolveSubtitleTrack(subtitleDocState.sources[5], subtitleDocState.preferences[5].selectedSubtitleTrackId) == nil
          && subtitleDocState.sources[5].subtitleTracks.count == 1,
      "the orphaned choice in this document reads as no preference while the row keeps its real track, so a rename cannot silently pick a caption")

// MARK: - Task #130 item I-3: the same document through the persistence seam
//
// Item I-2 proves the codec round-trips in memory. I-3 asks the question a user actually experiences: does a
// caption choice survive the write to disk and the next launch? `LiveCatalogStore` owns the only path in this
// contract, so the block below writes inside the harness scratch directory the B4-2S section already uses the
// same way, and removes it before exiting. The refusal case uses the same "file where a directory must be" trick,
// because a store that reported a write it could not make would silently discard the user's captions.
let captionRoot = storeRoot.appendingPathComponent("captions", isDirectory: true)
must("creating the caption scratch directory") { try storeFM.createDirectory(at: captionRoot, withIntermediateDirectories: true) }
let captionURL = captionRoot.appendingPathComponent(LiveCatalogStore.fileName)
let captionStore = LiveCatalogStore(fileURL: captionURL)
let captionState = decoded(subtitleDocText, "caption state for the store seam")
let captionSaved = captionStore.save(captionState)
check(captionSaved.status == .saved && captionSaved.state == captionState,
      "saving a caption-bearing catalog reports saved and hands back the caller's own state")
check(storeFM.fileExists(atPath: captionURL.path), "and a document really landed on disk")
let captionDiskRoot = (must("parsing the stored caption document") {
    try JSONSerialization.jsonObject(with: Data(contentsOf: captionURL))
} as? [String: Any]) ?? [:]
let captionDiskSources = (captionDiskRoot["sources"] as? [[String: Any]]) ?? []
let captionDiskPreferences = (captionDiskRoot["preferences"] as? [[String: Any]]) ?? []
var captionDiskTracks = 0
for row in captionDiskSources {
    for track in (row["subtitleTracks"] as? [[String: Any]]) ?? [] { captionDiskTracks += 1 }
}
check(captionDiskTracks == 6,
      "all six caption descriptors are in the stored bytes, so nothing was dropped between the state and the file")
check(captionDiskSources.count == 6
          && captionDiskSources[3]["subtitleTracks"] != nil
          && ((captionDiskSources[3]["subtitleTracks"] as? [[String: Any]]) ?? []).isEmpty,
      "this port's writer spells the key even for an empty list, so a later reader never has to guess what an omission meant")
check(captionDiskSources[5]["streamUrl"] == nil
          && ((captionDiskSources[5]["subtitleTracks"] as? [[String: Any]]) ?? []).count == 1,
      "the secret-backed row persists its caption while still persisting no address")
check(captionDiskPreferences.count == 6
          && captionDiskPreferences.map { (($0["subtitlesEnabled"] as? Bool) ?? false) } == subtitleDocEnabled,
      "both caption keys a preference can carry reach the document, with the unstated rows normalized on the way out")
let captionReopened = LiveCatalogStore(fileURL: captionURL).load()
check(captionReopened.status == .ok, "a second launch reads the stored caption catalog as ok")
check(captionReopened.state == captionState,
      "and the whole catalog - captions included - comes back identical, so a save is not lossy at the seam")
check(captionReopened.state?.sources[1].subtitleTracks
          == [SubtitleTrackDescriptor(trackId: "sub:migsparse1"),
              SubtitleTrackDescriptor(trackId: "sub:migsparse2", language: "fas")],
      "the sparsest case survives the disk trip rather than only memory: an unstated option stays unstated after a write")
check(captionReopened.state?.preferences.map(\.selectedSubtitleTrackId) == subtitleDocSelections,
      "and every stored caption choice, including the orphaned one, is what the user left there")
// Written as one unconditional statement on purpose: a harness `check` inside an `if let` only counts when the
// binding succeeds, and an assertion that can silently stop running is not a contract. On a state that came back
// empty the row census fails first and short-circuits, so nothing here can trap instead of reporting.
let captionRelaunched = captionReopened.state ?? LiveCatalogState.empty
check(captionRelaunched.sources.count == 6
          && resolveSubtitleTrack(captionRelaunched.sources[0],
                                  captionRelaunched.preferences[0].selectedSubtitleTrackId)?.trackId
              == "sub:migfull2",
      "end to end: the id the user chose before a restart still resolves to a track of the right row after it")
let captionBlockerURL = captionRoot.appendingPathComponent("blocker")
must("planting a file where the caption store needs a directory") { try Data("x".utf8).write(to: captionBlockerURL) }
let captionBlocked = LiveCatalogStore(fileURL: captionBlockerURL.appendingPathComponent(LiveCatalogStore.fileName))
let captionRefused = captionBlocked.save(captionState)
check(captionRefused.status == .refused
          && captionRefused.message == "live catalog write did not reach storage",
      "a caption write that cannot reach storage is refused with the shared vocabulary, not reported as saved")
check(captionBlocked.hasStoredDocument == false && captionBlocked.load().status == .absent,
      "and the refused catalog leaves nothing pretending to exist, so a restart cannot half-restore someone's captions")
try? storeFM.removeItem(at: captionRoot)
try? storeFM.removeItem(at: storeRoot)

// MARK: - Result

print("live foundation fixtures: \(fixtureDirectory)")
print("assertions: \(assertionsRun)")

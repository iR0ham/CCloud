import Foundation

// Schema-v1 live catalog contracts (multi-source foundation, task B1-S).
//
// These types are the Swift half of a three-port contract: the Dart originals
// live in `flutter_app/lib/core/live_contracts.dart`, the ES2017 half arrives in
// `webos_app/app/js/playlist_contracts.js`, and the frozen document both ports
// must read is `Tests/fixtures/migration/catalog-v1.json`. Field names, JSON
// keys and enum raw values therefore are not free choices here — they are copied
// from "Canonical Contract" in
// `docs/superpowers/plans/2026-11-25-multi-source-subtitles.md`, and a rename on
// one port is a persistence break on the other two.
//
// Deliberately dependency-free: no AVFoundation, no UI, no networking. That is
// what lets `Tests/live-foundation/run.sh` compile these two core files with
// `xcrun swiftc` into a standalone hosted test binary, while
// `scripts/typecheck.sh` and `build.sh` compile them into the app module
// unchanged. Nothing in this file is read by the current Live TV screens yet —
// wiring a consumer and the on-disk migration trigger belong to tasks B2/B4, so
// shipping these declarations cannot change today's playback behaviour.

// MARK: - Enumerations

/// How a playlist's channel list is obtained.
enum PlaylistSourceType: String, Codable, Sendable {
    /// The built-in Famelack/iptv-org composition, which is not user-deletable.
    case builtIn
    /// An HTTP(S) M3U address the user supplied.
    case remoteUrl
    /// A file the user explicitly picked.
    case localFile
}

/// Lifecycle of the most recent (or in-flight) refresh of a playlist.
enum PlaylistRefreshStatus: String, Codable, Sendable {
    case idle
    case refreshing
    case ready
    case error
}

/// Playback history of a single source, used to order failover candidates.
enum SourceHealth: String, Codable, Sendable {
    case unverified
    case available
    case failed
    case disabled
}

/// Whether a source came from a playlist parse or from the user directly.
enum SourceOrigin: String, Codable, Sendable {
    case playlist
    case user
}

/// Subtitle and codec capability of this source on this platform.
///
/// The raw values are the user-facing labels, because they are persisted. A
/// source is only ever marked `supported` from real renderer/device evidence —
/// compiling successfully never proves support, so the default is
/// `notYetVerified`.
enum RendererSupport: String, Codable, Sendable {
    case supported = "Supported"
    case partiallySupported = "Partially Supported"
    case unsupported = "Unsupported"
    case notYetVerified = "Not Yet Verified"
}

// MARK: - Playlist and channel records

/// One playlist the user (or the built-in adapter) owns.
struct PlaylistRecord: Codable, Hashable, Sendable {
    var playlistId: String
    var name: String
    var sourceType: PlaylistSourceType
    /// File reference, URL, or `builtin:` token — never a credential.
    var locationRef: String
    var enabled: Bool
    var createdAt: Date
    var lastUpdatedAt: Date?
    var lastSuccessfulRefresh: Date?
    var refreshStatus: PlaylistRefreshStatus
    var lastErrorCode: String?
    var channelCount: Int
    var parsingVersion: Int
}

/// A channel as one playlist reported it, before any user association.
struct ChannelMember: Codable, Hashable, Sendable {
    var memberId: String
    var playlistId: String
    /// Provider identity namespace, so two playlists can describe one channel.
    var providerNamespace: String
    var providerChannelId: String
    var displayName: String
    var normalizedName: String
    var logoUrl: String?
    var group: String?
    var countryCode: String?
    var languages: [String]
    var tvgId: String?
    /// Position within the playlist, preserved so user order survives a refresh.
    var ordinal: Int
}

/// One caption track a source states it offers.
///
/// The Dart half is `SubtitleTrackDescriptor` in `live_contracts.dart` and the JavaScript
/// half is the descriptor `CC.playlistContracts` accepts; all three carry the same seven
/// keys with the same defaults. `trackId` is opaque and derived per source (see
/// `subtitleTrackId(sourceId:language:name:)`), never an index and never a position in a
/// provider's list. `groupId` is carried because a manifest names the group a track belongs
/// to, but it is not hashed into the id and the resolver never reads it: matching on a
/// provider's group label is guessing. There is no URI member — a caption location is a
/// secret-bearing address like a stream URL, and no transport path opens in this slice.
struct SubtitleTrackDescriptor: Codable, Hashable, Sendable {
    var trackId: String
    var groupId: String?
    var language: String?
    var name: String?
    /// The manifest's `AUTOSELECT=YES`: a preference for this track when nothing else was
    /// chosen, never an instruction to ignore what the user did choose.
    var autoSelect: Bool = false
    /// `DEFAULT=YES` — the track to start with among the candidates.
    var defaultOn: Bool = false
    /// `FORCED=YES` — burned-in captions the viewer cannot turn off.
    var forced: Bool = false
}

// Hand-written rather than synthesized, for two reasons. The decoder treats an absent key and
// an explicit JSON null as the same statement, which is what makes an older document and a
// document that said "no" load alike; and the encoder keeps the asymmetry the rest of this
// file has — an optional member that was never stated is omitted, while the three flags are
// always spelled, because a stored descriptor must not leave "did the provider say NO" open.
//
// The pair lives in an extension for the same reason `ChannelSourceRecord`'s does above: an
// `init(from:)` declared in the type's own body would remove the synthesized memberwise
// initializer that every producer of a descriptor uses, and the compiler decides synthesis
// from the members in the type's declaration file, so the extension stays in this file.
extension SubtitleTrackDescriptor {
    enum CodingKeys: String, CodingKey {
        case trackId
        case groupId
        case language
        case name
        case autoSelect
        case defaultOn
        case forced
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            trackId: try container.decode(String.self, forKey: .trackId),
            groupId: try container.decodeIfPresent(String.self, forKey: .groupId),
            language: try container.decodeIfPresent(String.self, forKey: .language),
            name: try container.decodeIfPresent(String.self, forKey: .name),
            autoSelect: try container.decodeIfPresent(Bool.self, forKey: .autoSelect) ?? false,
            defaultOn: try container.decodeIfPresent(Bool.self, forKey: .defaultOn) ?? false,
            forced: try container.decodeIfPresent(Bool.self, forKey: .forced) ?? false
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(trackId, forKey: .trackId)
        try container.encodeIfPresent(groupId, forKey: .groupId)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encode(autoSelect, forKey: .autoSelect)
        try container.encode(defaultOn, forKey: .defaultOn)
        try container.encode(forced, forKey: .forced)
    }
}

/// Derives the stable id of one caption track of one source.
///
/// `"sub:"` plus the shared `StableKeyHash` digest of the owning source id, the language and
/// the name, newline-separated — the same recipe on all three ports, spelled per port because
/// each port already has the digest and a second one would give one catalog two incompatible
/// id spaces. `sourceId` rather than `playlistId` because a track is resolved inside one
/// source's own list, so a per-source key is the claim the resolver can actually keep. A nil
/// language or name contributes the empty string, not a placeholder, so `nil` and `""` mint
/// the same id.
///
/// Consequence, stated once: `(language, name)` *is* the track identity within one source, so
/// a producer must deduplicate and a later rename of either value orphans the stored
/// preference — which then reads as "no preference", never as a different track.
func subtitleTrackId(sourceId: String, language: String? = nil, name: String? = nil) -> String {
    "sub:" + StableKeyHash.hash("\(sourceId)\n\(language ?? "")\n\(name ?? "")")
}

/// Resolves a stored `selectedSubtitleTrackId` against one source's track list.
///
/// Returns nil for every miss — absent id, empty or absent list, an id minted for another
/// source, an id orphaned by a language or name change — so playback continues without
/// captions instead of handing the viewer the list's first entry. Index zero is never a
/// fallback: the first track a provider emitted is not the track the user asked for. A miss
/// for a foreign id is structural, not a rule this function enforces: the digest is taken
/// over the owning `sourceId`, so an id made elsewhere cannot appear in this list.
func resolveSubtitleTrack(
    _ source: ChannelSourceRecord,
    _ selectedTrackId: String?
) -> SubtitleTrackDescriptor? {
    guard let selectedTrackId else { return nil }
    return source.subtitleTracks.first { $0.trackId == selectedTrackId }
}

/// A playable endpoint. `streamUrl` and `streamSecretRef` are mutually
/// authoritative: an address held in a secret reference is never persisted.
struct ChannelSourceRecord: Codable, Hashable, Sendable {
    var sourceId: String
    var channelId: String
    var memberId: String
    var playlistId: String
    var providerNamespace: String
    var label: String
    var streamUrl: String
    var streamSecretRef: String?
    var protocolHint: String
    var rendererCapability: RendererSupport = .notYetVerified
    var origin: SourceOrigin
    var priority: Int
    var enabled: Bool
    var health: SourceHealth
    var lastSuccessfulPlaybackAt: Date?
    var lastFailedPlaybackAt: Date?
    var lastErrorCode: String?
    /// Caption tracks this source states it offers, in provider order. Empty is the normal
    /// value today — no producer mints a track yet, and the parser still drops
    /// `#EXT-X-MEDIA` — so the field exists to be filled by a later round without a schema
    /// version change. Unlike `ChannelPreference.subtitlesEnabled`, whose default lives only
    /// in the codec's normalization so a producer must state it, an empty list is the honest
    /// value for every producer that exists today, which is why the type carries it.
    var subtitleTracks: [SubtitleTrackDescriptor] = []
}

// The only coding surface that knows the secret-omission rule. This lives in the
// type's own file on purpose: the compiler decides whether to synthesize
// `init(from:)` and `encode(to:)` from the members declared in the type's
// declaration file, so the same extension placed in `LiveTVCatalogCodec.swift`
// would compile as a redeclaration of the synthesized members instead of replacing
// them. A silently synthesized pair here would persist `streamUrl` for a
// secret-backed source, which is the leak this code exists to prevent.
extension ChannelSourceRecord {
    enum CodingKeys: String, CodingKey {
        case sourceId
        case channelId
        case memberId
        case playlistId
        case providerNamespace
        case label
        case streamUrl
        case streamSecretRef
        case protocolHint
        case rendererCapability
        case origin
        case priority
        case enabled
        case health
        case lastSuccessfulPlaybackAt
        case lastFailedPlaybackAt
        case lastErrorCode
        case subtitleTracks
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let secretRef = try container.decodeIfPresent(String.self, forKey: .streamSecretRef)
        let address = try container.decodeIfPresent(String.self, forKey: .streamUrl)
        let streamUrl: String
        if let address {
            streamUrl = address
        } else if secretRef != nil {
            // The address lives in a secret store; the document only carries the
            // reference, so decoding to an empty string is honest, not a default.
            streamUrl = ""
        } else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: decoder.codingPath,
                debugDescription: """
                live catalog source.streamUrl is required unless the address is \
                held in a streamSecretRef
                """
            ))
        }
        self.init(
            sourceId: try container.decode(String.self, forKey: .sourceId),
            channelId: try container.decode(String.self, forKey: .channelId),
            memberId: try container.decode(String.self, forKey: .memberId),
            playlistId: try container.decode(String.self, forKey: .playlistId),
            providerNamespace: try container.decode(String.self, forKey: .providerNamespace),
            label: try container.decode(String.self, forKey: .label),
            streamUrl: streamUrl,
            streamSecretRef: secretRef,
            protocolHint: try container.decode(String.self, forKey: .protocolHint),
            rendererCapability: try container.decodeIfPresent(
                RendererSupport.self,
                forKey: .rendererCapability
            ) ?? .notYetVerified,
            origin: try container.decode(SourceOrigin.self, forKey: .origin),
            priority: try container.decode(Int.self, forKey: .priority),
            enabled: try container.decode(Bool.self, forKey: .enabled),
            health: try container.decode(SourceHealth.self, forKey: .health),
            lastSuccessfulPlaybackAt: try container.decodeIfPresent(
                Date.self,
                forKey: .lastSuccessfulPlaybackAt
            ),
            lastFailedPlaybackAt: try container.decodeIfPresent(
                Date.self,
                forKey: .lastFailedPlaybackAt
            ),
            lastErrorCode: try container.decodeIfPresent(String.self, forKey: .lastErrorCode),
            // Absent key, JSON null and an empty list are the same statement here, exactly as
            // on the other two ports, so a document written before the key existed still loads.
            subtitleTracks: try container.decodeIfPresent(
                [SubtitleTrackDescriptor].self,
                forKey: .subtitleTracks
            ) ?? []
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sourceId, forKey: .sourceId)
        try container.encode(channelId, forKey: .channelId)
        try container.encode(memberId, forKey: .memberId)
        try container.encode(playlistId, forKey: .playlistId)
        try container.encode(providerNamespace, forKey: .providerNamespace)
        try container.encode(label, forKey: .label)
        // The omission rule: a secret-backed source persists only the reference,
        // never the address it points at, so a signed URL can never reach a shared
        // preferences file or a diagnostic dump.
        if streamSecretRef == nil {
            try container.encode(streamUrl, forKey: .streamUrl)
        }
        try container.encodeIfPresent(streamSecretRef, forKey: .streamSecretRef)
        try container.encode(protocolHint, forKey: .protocolHint)
        try container.encode(rendererCapability, forKey: .rendererCapability)
        try container.encode(origin, forKey: .origin)
        try container.encode(priority, forKey: .priority)
        try container.encode(enabled, forKey: .enabled)
        try container.encode(health, forKey: .health)
        try container.encodeIfPresent(lastSuccessfulPlaybackAt, forKey: .lastSuccessfulPlaybackAt)
        try container.encodeIfPresent(lastFailedPlaybackAt, forKey: .lastFailedPlaybackAt)
        try container.encodeIfPresent(lastErrorCode, forKey: .lastErrorCode)
        // Always spelled, empty as `[]`: the write side states the absence rather than leaving
        // a later reader to guess whether an omitted key meant "no captions" or "not written".
        try container.encode(subtitleTracks, forKey: .subtitleTracks)
    }
}

// MARK: - Policy and playback context

/// Bounded retry/failover policy carried with each logical channel.
///
/// Values are the defaults the specification settled on; they are persisted so a
/// future change cannot silently rewrite a user's tuned behaviour, and so an
/// older v1 document without the key still decodes (see `LiveCatalogStateCodec`).
struct SourcePolicy: Codable, Hashable, Sendable {
    var maxAutomaticAttempts: Int
    var sameSourceRetries: Int
    var connectTimeoutMs: Int
    var backoffMs: [Int]
    var failedCooldownSeconds: Int
    var bufferingThresholdMs: Int

    static let standard = SourcePolicy(
        maxAutomaticAttempts: 3,
        sameSourceRetries: 2,
        connectTimeoutMs: 15000,
        backoffMs: [500, 1500, 4000],
        failedCooldownSeconds: 600,
        bufferingThresholdMs: 30000
    )
}

/// What the player is asked to start: a logical channel plus its ordered
/// candidate sources. Persisted indirectly (through the channel), never mutated
/// by the player.
struct LivePlaybackContext: Codable, Hashable, Sendable {
    var playlistId: String
    var logicalChannelId: String
    var sourceIds: [String]
    var automaticFailoverEnabled: Bool
    var sourcePolicy: SourcePolicy
}

/// Runtime-only identity of one attempt, used to discard callbacks from a
/// superseded player session. Never encoded: an attempt must not outlive its
/// process, and a stale attempt must never be able to rewrite catalog state.
struct PlaybackAttemptContext: Hashable, Sendable {
    var requestGeneration: String
    var playlistId: String
    var logicalChannelId: String
    var sourceId: String
    var attemptNumber: Int
    var stableMediaIdentity: String
}

// MARK: - Aggregated catalog

/// The channel the user sees: members from one or more playlists, merged only
/// through an explicit association, plus the user's own preferences.
struct LogicalChannel: Codable, Hashable, Sendable {
    var channelId: String
    var displayName: String
    var normalizedName: String
    var logoUrl: String?
    var category: String?
    var countryCode: String?
    var languages: [String]
    var memberIds: [String]
    var sources: [ChannelSourceRecord]
    var favorite: Bool
    var hidden: Bool
    var userOrder: Int?
    var automaticFailoverEnabled: Bool
    var sourcePolicy: SourcePolicy
    var lastSuccessfulSourceId: String?
}

/// An explicit user statement that these members are one channel.
struct ChannelAssociation: Codable, Hashable, Sendable {
    var memberIds: [String]
}

/// Per-channel user state, kept separate from provider data so a refresh cannot
/// erase favourites, order or tuning.
struct ChannelPreference: Codable, Hashable, Sendable {
    var channelId: String
    var favorite: Bool
    var hidden: Bool
    var category: String?
    var userOrder: Int?
    var automaticFailoverEnabled: Bool
    var sourcePolicy: SourcePolicy
    var lastSuccessfulSourceId: String?
    /// Non-optional and without a struct default on purpose: the typed decode would then
    /// fail closed on a document that never mentioned subtitles, and the leniency lives in
    /// exactly one place — `LiveTVCatalogCodec.normalize`, the preference branch — so the
    /// three ports agree through one mechanism instead of three.
    var subtitlesEnabled: Bool
    /// An opaque track identifier, never a track index: an id that cannot be resolved
    /// reads as "no preference", while index 0 would silently pick the first subtitle
    /// track of whatever source is playing. Nil is omitted from the document by the
    /// synthesized `encodeIfPresent`, the documented asymmetry against the Dart writer.
    var selectedSubtitleTrackId: String?
}

/// One entry of the live watch history.
struct ChannelWatchRecord: Codable, Hashable, Sendable {
    var channelId: String
    var watchedAt: Date
}

/// The whole persisted live catalog under one schema version.
struct LiveCatalogState: Codable, Hashable, Sendable {
    var schemaVersion: Int
    var playlists: [PlaylistRecord]
    var members: [ChannelMember]
    var sources: [ChannelSourceRecord]
    var associations: [ChannelAssociation]
    var preferences: [ChannelPreference]
    var recentWatches: [ChannelWatchRecord]
    var logicalIdByMemberId: [String: String]

    static let empty = LiveCatalogState(
        schemaVersion: 1,
        playlists: [],
        members: [],
        sources: [],
        associations: [],
        preferences: [],
        recentWatches: [],
        logicalIdByMemberId: [:]
    )
}

// MARK: - Parse and snapshot output

/// A non-fatal problem found while parsing a playlist or building a snapshot.
struct CatalogIssue: Codable, Hashable, Sendable {
    var code: String
    var message: String
    var line: Int?
}

/// Point-in-time view the UI renders, so a refresh cannot mutate a list mid-scroll.
struct UnifiedCatalogSnapshot: Codable, Hashable, Sendable {
    var revision: Int
    var generatedAt: Date
    var playlists: [PlaylistRecord]
    var channels: [LogicalChannel]
    var issues: [CatalogIssue]
}

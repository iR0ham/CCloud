import Foundation

// A-slice phase 1 (task #76, 2026-11-29): the Swift mirror of the multi-source wrapper.
//
// The other two ports already have this file — `flutter_app/lib/core/live_multi_source.dart` and
// `webos_app/app/js/live_multi_source.js` — and `Sources/Core/LiveSourceComposer.swift` had no caller at all, which is
// the parity gap `docs/audits/MULTISOURCE_SUBTITLE_ARCHITECTURE_AUDIT.md` / the task #74 brief records as "the whole
// Swift multi-source stack is dead code". This file narrows that gap; it does not close it. **Nothing under
// `Sources/UI/**` calls this function**: `Sources/UI/Live/LiveTVView.swift:85` is unchanged, the macOS pane still
// renders today's built-in list, and no persisted key was added to `Sources/Core/Stores.swift`, because macOS
// persistence and the disclosure sentence are open owner decisions (see the two "not mirrored" headings below).
// Being unreferenced is therefore the intended state of this file at this head, exactly as it was the intended state
// of `LiveSourceComposer.swift` for its whole life until now — a production file whose contract is proven by the
// shared harness rather than by a screen.
//
// ## What is mirrored, and from which Dart lines
//
// Every shape below is read out of `flutter_app/lib/core/live_multi_source.dart` rather than invented here:
//
//  * The country gate: the constant `liveMultiSourceCountryCode = 'IR'` at `:33`, applied as
//    `if (!enabled || countryCode.toUpperCase() != liveMultiSourceCountryCode)` at `:168-170`. So the gate is
//    case-insensitive on input and exact on the code, and the toggle arrives as a **parameter** — Dart reads it from
//    `stores.dart`, and this port deliberately does not, because a settings read here would couple a pure view
//    builder to macOS persistence that the owner has not authorized. `enabled` is the caller's decision, tested at
//    `:168`.
//  * The stage vocabulary: `enum LiveMultiSourceStage { off, joined, degraded }` at `:100-115`, including the two
//    readings that must not be conflated — `joined` covers a document that contributed rows *and* one that had
//    nothing to add (`:104-111`), because reporting the second as a failure warns a user whose setup is fine.
//  * The read-through, `:162-242`, as far as a no-I/O form can express it: unusable document → `degraded` over the
//    caller's own list (`:192-202`), a join that produced nothing from a non-empty list → `degraded` (`:227-234`),
//    otherwise `joined` carrying the count (`:236-241`).
//  * The refusal count: `_credentialRefusalCount` at `:249-251` is the same expression used here — select on the
//    refusal code, count, and nothing else. The doc comment at `:141-145` is the rule: only `secretRefusal` entries,
//    never a total, because `builtinFoldGap` is a measured normalisation gap that would invent a problem the user
//    cannot act on. Since task #75 there is a third code in that list, and it is excluded for the same reason:
//    `credentialSourceExcluded` (`Sources/Core/LiveSourceComposer.swift:342-349`) records an address the document
//    never held, so counting it would claim a concealment that never happened.
//  * Never mutating the caller's list (Dart G7, `:159-161`): Swift arrays are value types, and the harness still
//    pins the observable property rather than trusting the type system.
//
// ## What is deliberately NOT mirrored, and why
//
//  * **No user-visible string of any kind.** Dart's `liveMultiSourceUnavailableMessage` (`:39-40`),
//    `liveCatalogOversizedMessage` (`:59-60`), `liveMultiSourceCredentialNote` (`:88-91`) and the
//    `credentialNote` getter (`:151-152`) are Persian UI copy. Whether the macOS pane renders the F-b line at all is
//    an open owner decision, so this view exposes a **count** and a **stage** only. A caller that later decides to
//    disclose can add the sentence in the slice that decides it, in the language that decision picks — adding a
//    string here would be a user-visible change made by a commit that promises none.
//  * **No store read, and therefore no seam verdict pass-through.** Dart takes a `LiveCatalogStore` and calls
//    `load()` (`:172-183`), passes `outcome.status` through untouched (`:120-122`, `:192-202`), and distinguishes the
//    oversized-document reason from the generic one (`:198-200`). This form takes the already-read
//    `LiveCatalogState?` instead: `nil` is the single "the stored catalog could not take part" input, which is what
//    `LiveCatalogStoreOutcome.isUsable` (`Sources/Core/LiveCatalogStore.swift:50`) already collapses `absent`,
//    `corrupt` and `refused` to. The status vocabulary, the two Dart `try`/`catch` fallbacks (`:174-183`,
//    `:205-214`) and the message split arrive with the call site that reads a store — a slice that needs the owner's
//    persistence decision first.
//  * **The empty-result guard stays analysed, not tested.** Dart says the same about its own half (`:219-226`):
//    the composer starts its output from the caller's rows and only ever *adds* minted rows to them
//    (`Sources/Core/LiveSourceComposer.swift:135-142`, the `rows` loop over `built.enumerated()`, ending at
//    `insert(minted:into:)` at `:150`; the Dart half of the same rule is `live_source_composer.dart:159-164`). An
//    empty result over a non-empty `built` would therefore need a composer that filters instead of merges. The guard
//    is kept because a future composer could change that, and this comment is honest about never having executed it.
//
// Behaviour-neutral by construction: with `enabled == false`, or a non-Iranian country, or a nil state, the caller's
// list comes back element for element.

/// The country the multi-source view applies to — the Dart constant `liveMultiSourceCountryCode`
/// (`flutter_app/lib/core/live_multi_source.dart:33`) spelled the same way, so one condition has one name across the
/// three ports rather than a fourth spelling of the gate.
let liveMultiSourceCountryCode = "IR"

/// Why the returned list is what it is (`flutter_app/lib/core/live_multi_source.dart:100-115`).
enum LiveMultiSourceStage: Equatable, Sendable {
    /// No join was attempted: the toggle is off, or this is not the Iranian list. The caller's rows come back as they
    /// went in, which is how a caller tells "off" from "the stored catalog could not take part".
    case off

    /// The join ran. Both readings are intended and stay in one stage: the stored document contributed rows the
    /// caller's list did not have, or it had nothing to add. A caller that needs to tell them apart compares
    /// `rows` with the list it passed in.
    case joined

    /// The join could not run, or ran and produced nothing from a non-empty list: the caller's list, plus the stage
    /// that says so.
    case degraded
}

/// What one read-through produced: the rows to render, the stage that explains them, and how many stored addresses
/// the composer withheld for carrying a credential marker.
struct LiveMultiSourceView: Equatable, Sendable {
    let rows: [LiveTVChannel]
    let stage: LiveMultiSourceStage

    /// How many stored addresses `composeLiveRows` refused for carrying a credential marker.
    ///
    /// Filtered on `LiveComposerIssueCode.secretRefusal` alone — `builtinFoldGap` is a normalisation measurement and
    /// `credentialSourceExcluded` describes an address the document never held, so neither may reach a count that a
    /// user could read as "your address was hidden". Degraded paths keep the zero default: the composer never ran
    /// successfully, so any number there would be evidence this view does not have.
    ///
    /// There is no note, sentence, or getter for this number on this port. The disclosure decision is the owner's.
    let credentialRefusals: Int

    init(
        rows: [LiveTVChannel],
        stage: LiveMultiSourceStage,
        credentialRefusals: Int = 0
    ) {
        self.rows = rows
        self.stage = stage
        self.credentialRefusals = credentialRefusals
    }
}

/// Today's built-in Iran rows, joined with what [state] contributes when [enabled] says so.
///
/// [built] is the list the caller already has and is never mutated; when nothing applies it comes back as it went in.
func readLiveMultiSource(
    countryCode: String,
    enabled: Bool,
    built: [LiveTVChannel],
    state: LiveCatalogState?
) -> LiveMultiSourceView {
    if !enabled || countryCode.uppercased() != liveMultiSourceCountryCode {
        return LiveMultiSourceView(rows: built, stage: .off)
    }

    guard let state else {
        return LiveMultiSourceView(rows: built, stage: .degraded)
    }

    let composed = composeLiveRows(built, state)

    if composed.rows.isEmpty && !built.isEmpty {
        return LiveMultiSourceView(rows: built, stage: .degraded)
    }

    return LiveMultiSourceView(
        rows: composed.rows,
        stage: .joined,
        credentialRefusals: liveMultiSourceCredentialRefusalCount(composed.issues)
    )
}

/// The credential slice of the composer's issue list — the Swift form of Dart's private `_credentialRefusalCount`
/// (`flutter_app/lib/core/live_multi_source.dart:249-251`), and the only part a user-facing count may summarise.
///
/// Counting by code rather than by position or total is what keeps a future disclosure honest if the composer grows
/// more diagnostics: a new measurement can join the list without changing what the count says, and a new *refusal*
/// code joins this filter deliberately, with the harness pinning it
/// (`Tests/live-foundation/main.swift`, the `A-slice phase 1: the Swift wrapper is a view builder, not a second
/// composer` section: its `fold-gap-diagnostic`, `sensitive-merged-url` and `sole-secret-ref-source` blocks).
private func liveMultiSourceCredentialRefusalCount(_ issues: [CatalogIssue]) -> Int {
    issues.filter { $0.code == LiveComposerIssueCode.secretRefusal }.count
}

import 'live_catalog_store.dart';
import 'live_contracts.dart' show CatalogIssue, LiveCatalogState;
import 'live_source_composer.dart';
import 'models.dart' show LiveTvChannel, faDigits;

// Task B4-3 slice S2, Flutter port only: the first production call site for the row composer.
//
// The design decisions are recorded in `docs/reports/PENDING_WORK_COMPLETION_PLAN.md` §24.3 (D1-D4) and are not
// re-argued here:
//
//  * D1 — the feature is behind the per-port boolean `ccloud.liveMultiSource` (`stores.dart`). §24.3 shipped it
//    default **off**; the owner's 2026-11-29 ruling (recorded in `docs/reports/PENDING_WORK_COMPLETION_PLAN.md`
//    §31) supersedes that and it is now default **on** and user-disableable, with disabling proven to delete
//    nothing (`test/live_channels_pane_test.dart`, "disabling the flag removes nothing"). D2-D4 below are
//    unchanged by that ruling: this file still returns only views, still runs after the `_iranCache` fill, and
//    still fails open.
//  * D2 — everything this file returns is a *view*. The composed rows are row objects for the screen only; no
//    path here builds a `LiveCatalogState` from them and no path here calls `save()` or `clear()`, so the
//    composer's ephemeral `builtin:live` playlist record can never reach the user's document.
//  * D3 — this runs **after** `LiveCatalog`'s `_iranCache` is filled (`live_catalog.dart:322-337`), on the list the
//    cache handed back, and never writes to that cache. The cache therefore keeps holding the pure network list,
//    the TTL tests in `test/live_catalog_test.dart` stay about the network, and a refresh cannot compound a join.
//    Every failure mode is fail-open: an unusable document, a throwing read, a throwing join, or a join that
//    produced nothing from a non-empty list yields **today's list plus a disclosure**, never an empty screen.
//  * D4 — Iranian rows only. No attribution surface is added, no new dependency, and a credential-bearing address
//    is still refused by the composer itself (`live_source_composer.dart:407-415`), so this file adds no rule.
//
// The other two ports are deliberately untouched: `Sources/Core/LiveSourceComposer.swift` and
// `webos_app/app/js/live_source_composer.js` still have zero call sites, which keeps S2 a single-port slice.

/// The country the multi-source view applies to (D4). `LiveScreen` hands every country here, so the gate lives in
/// one tested place rather than in the widget that reads the flag.
const String liveMultiSourceCountryCode = 'IR';

/// Shown when the user turned the feature on and the stored catalog could not take part. Persian, like every other
/// user-visible string on this port, and free of document content for the same reason `LiveCatalogStore`'s own
/// messages are: a catalog holds the user's playlist addresses, and a diagnostic that echoed a fragment would put
/// them in a screenshot or a log.
const String liveMultiSourceUnavailableMessage =
    'فهرست ذخیره‌شدهٔ شبکه‌ها خوانده نشد؛ فهرست پیش‌فرض نمایش داده می‌شود';

/// Shown when the stored catalog could not take part because it is over the S3 document ceiling — the seam's
/// `corrupt` verdict carrying [LiveCatalogStore.oversizedDocumentMessage] (`live_catalog_store.dart`). The pane
/// names that reason with a sentence of its own instead of the generic unreadable line, because the two answer
/// different user questions: «بزرگ‌تر از حد مجاز» says the stored list is intact but bigger than this build can
/// ever read, while [liveMultiSourceUnavailableMessage] says it could not be understood. Both fall back to the
/// same list, so the difference is only ever the sentence.
///
/// Like every sentence here it is one fixed Persian string, chosen by comparing the seam's diagnostic as a
/// symbol rather than parsing it — no size, no fragment, no address, no codec text is ever substituted into it,
/// so a screenshot or a support log can never carry a piece of the user's playlist addresses. The suite pins the
/// two links that can actually rot (`test/live_multi_source_test.dart`, «a document over the ceiling discloses
/// the size reason»): the view carries this constant rather than a copy of it, this constant's exact bytes, and
/// the fact that it is not the seam's log string. A rewording of this sentence therefore fails there; a
/// rewording of [LiveCatalogStore.oversizedDocumentMessage] cannot, because it moves both sides of a symbolic
/// comparison together — which is the point of comparing it as a symbol. What that comparison does guard is the
/// store's own drift: if the read gate ever stops naming the size reason for a `corrupt` verdict, the pane
/// silently reverts to the generic unreadable line and that case goes red.
const String liveCatalogOversizedMessage =
    'فهرست ذخیره‌شدهٔ شبکه‌ها بزرگ‌تر از حد مجاز است و خوانده نشد؛ فهرست پیش‌فرض نمایش داده می‌شود';

/// The pane's F-b line: how many stored **source addresses** the join withheld for carrying a credential
/// marker, in the pane's own digit convention ([faDigits]).
///
/// The unit is the address, not the channel, because that is what the composer actually withholds:
/// `_contributedUrls` emits one `secretRefusal` issue per URL it refuses
/// (`live_source_composer.dart:407-415`), and a row disappears only when that refusal leaves nothing behind it
/// (`live_source_composer.dart:359-361`, `_unionRow:339-352`). So the two shapes the same count can describe are
/// genuinely different — `sole-credential-url` loses a channel, `sensitive-merged-url` loses an address and keeps
/// the channel — and a sentence about channels tells the user something false for the second one. Because the
/// count is per source record, the same address written in two playlists counts twice; that is the composer's
/// existing measure, pinned rather than changed by `test/live_multi_source_test.dart`.
///
/// The second clause is what rescues the case the first clause cannot see: when a channel really is absent, it
/// is absent because no clean address remained, and the user is told that rather than left to diff the pane
/// against their stored list.
///
/// The sentence carries a **count and nothing else** — no address, no query-key name, no host, no channel
/// name, no document or codec text. A catalog holds the user's playlist addresses and the same discipline that
/// keeps [liveMultiSourceUnavailableMessage] free of document content applies here with one stricter reading:
/// neither the withheld address nor the row it belonged to is named, because the one thing the user learns is
/// «چند نشانی», never «کدام نشانی». The Persian digits matter for the same reason every other count on this pane
/// uses [faDigits] — a raw Latin digit inside the Persian sentence would be the only mixed-system value on the
/// screen.
///
/// Zero is never rendered: [LiveMultiSourceView.credentialNote] returns null for it, so a join with nothing
/// withheld owes the user no line at all.
String liveMultiSourceCredentialNote(int refusals) {
  return '${faDigits(refusals)} نشانی از فهرست ذخیره‌شده به‌دلیل داشتن نشان ورود استفاده نشد؛ '
      'شبکه‌ای که نشانی سالم دیگری نداشت در این فهرست نیست';
}

/// Why the returned list is what it is.
///
/// Three stages, because the caller has three genuinely different things to report: the feature was not asked for,
/// the join ran, or the join could not run and the list fell back. `joined` covers a document that contributed
/// nothing as well as one that added rows — the S1 suites pin that an absent, empty or unreadable document composes
/// to today's list, so "it ran and changed nothing" is the designed outcome rather than a degradation, and calling
/// it degraded would tell the user something is broken when nothing is.
enum LiveMultiSourceStage {
  /// No read was attempted: the flag is off, or this is not the Iranian pane. [LiveMultiSourceView.status]
  /// stays null, which is how a caller tells "off" from "read and found nothing".
  off,

  /// The join ran, and the two readings of that are both intended and must not be conflated in a message:
  /// **something was added** (the stored document contributed rows the network list did not have), or **the
  /// join ran with nothing to add** (an absent, empty, or already-satisfied document composing to today's
  /// list). Plan §26.4 keeps them in one stage because reporting the second as a failure would warn a user
  /// whose setup is fine; a caller that needs to tell them apart compares [LiveMultiSourceView.rows] with the
  /// list it passed in, which is what the tests do.
  joined,

  /// The join could not run, or ran and produced nothing from a non-empty list: today's list plus a disclosure.
  degraded,
}

/// What one read-through produced: the rows to render, the stage that explains them, and the persistence seam's
/// own verdict when a read was attempted.
///
/// [status] is the seam's verdict (`ok` / `absent` / `corrupt`) passed through untouched rather than re-derived, so
/// a support log names the same five words on every port. It is null whenever no read happened, which is how a
/// caller tells "off" from "read and found nothing".
class LiveMultiSourceView {
  const LiveMultiSourceView({
    required this.rows,
    required this.stage,
    this.status,
    this.message,
    this.credentialRefusals = 0,
  });

  final List<LiveTvChannel> rows;
  final LiveMultiSourceStage stage;
  final LiveCatalogStoreStatus? status;

  /// Non-null exactly when the screen owes the user an explanation, i.e. `stage == degraded`.
  final String? message;

  /// How many stored addresses the composer withheld for carrying a credential marker (F-b).
  ///
  /// The count is taken from the composer's own issue list — [LiveComposerIssueCode.secretRefusal] entries
  /// only, never a total, because `builtinFoldGap` is a measured normalisation gap and reporting it here
  /// would invent a problem the user cannot act on. Degraded paths keep the zero default: the composer never
  /// ran, so any number would be evidence the wrapper does not have — the same rule [status] follows.
  final int credentialRefusals;

  /// The one user-visible line about withheld addresses, or null when nothing was withheld.
  ///
  /// A getter rather than a stored string so the wording lives in exactly one place
  /// ([liveMultiSourceCredentialNote]) and the view stays a verdict, not a renderer.
  String? get credentialNote =>
      credentialRefusals == 0 ? null : liveMultiSourceCredentialNote(credentialRefusals);

  bool get disclosed => message != null;
}

/// Today's built-in Iran rows, joined with the user's stored catalog when the flag says so.
///
/// [built] is the list the caller already has — it is never mutated (G7), and when nothing applies it is returned
/// as-is. A throwing read is caught here rather than at the screen because the screen's error path replaces the
/// whole list with an error view, which is precisely the empty screen D3 forbids.
LiveMultiSourceView readLiveMultiSource({
  required String countryCode,
  required bool enabled,
  required List<LiveTvChannel> built,
  required LiveCatalogStore store,
}) {
  if (!enabled || countryCode.toUpperCase() != liveMultiSourceCountryCode) {
    return LiveMultiSourceView(rows: built, stage: LiveMultiSourceStage.off);
  }

  final LiveCatalogStoreOutcome outcome;
  try {
    outcome = store.load();
  } catch (_) {
    // The seam reached no verdict at all, so none is invented: `status` stays null, the caller's own list is what
    // the screen renders, and the missing proof is stated instead.
    return LiveMultiSourceView(
      rows: built,
      stage: LiveMultiSourceStage.degraded,
      message: liveMultiSourceUnavailableMessage,
    );
  }

  // `corrupt` and `refused` carry no state by design (`live_catalog_store.dart:6-13`), and the composer's null
  // branch is the identity case, so an unreadable document falls back here without this file restating why.
  // The one distinction worth keeping is the S3 ceiling: the seam already said *why* the document is unusable
  // through its fixed diagnostic, and the pane repeats that reason constant-to-constant — an oversized stored
  // document gets the size sentence, every other unreadable shape gets the generic one. The comparison is
  // between two named constants, never a substring of a codec message, so nothing parsed from the document can
  // reach the screen through it.
  final LiveCatalogState? state = outcome.isUsable ? outcome.state : null;
  if (state == null) {
    return LiveMultiSourceView(
      rows: built,
      stage: LiveMultiSourceStage.degraded,
      status: outcome.status,
      message: outcome.message == LiveCatalogStore.oversizedDocumentMessage
          ? liveCatalogOversizedMessage
          : liveMultiSourceUnavailableMessage,
    );
  }

  final ComposedLiveRows composed;
  try {
    composed = composeLiveRowsWithIssues(built, state);
  } catch (_) {
    return LiveMultiSourceView(
      rows: built,
      stage: LiveMultiSourceStage.degraded,
      status: outcome.status,
      message: liveMultiSourceUnavailableMessage,
    );
  }

  // The last fail-open guard is about a result, not an exception: a join that hands back nothing while the caller
  // had a list would be the empty screen no diagnostic can excuse.
  //
  // Reachability, stated rather than dressed up as coverage (2026-11-29): no committed input can reach this
  // branch, and the composer's shape is why — `_composeRows` starts its output from the caller's rows
  // (`live_source_composer.dart:159-164`) and only ever *adds* minted rows to them, so an empty result over a
  // non-empty `built` would need a composer that filters instead of merges (or an empty `built`, which the
  // `built.isNotEmpty` half already excludes). The wrapper-level sweep (`test/live_multi_source_test.dart`,
  // «every pinned document leaves the built-in rows intact») pins the rows-never-shrink property over every
  // fixture case — that is the tested half — while this branch stays as defence for an uncommitted future
  // composer. The honest label for it is *analysed, not tested*.
  if (composed.rows.isEmpty && built.isNotEmpty) {
    return LiveMultiSourceView(
      rows: built,
      stage: LiveMultiSourceStage.degraded,
      status: outcome.status,
      message: liveMultiSourceUnavailableMessage,
    );
  }

  return LiveMultiSourceView(
    rows: composed.rows,
    stage: LiveMultiSourceStage.joined,
    status: outcome.status,
    credentialRefusals: _credentialRefusalCount(composed.issues),
  );
}

/// The credential slice of the composer's issue list — the only part a user-facing count may summarise.
///
/// Counting by code rather than by position or total is what keeps [liveMultiSourceCredentialNote] honest if
/// the composer grows more diagnostics: a new measurement can join the list without changing what the pane
/// says, and a new *refusal* code joins this filter deliberately, with the fixture pinning it.
int _credentialRefusalCount(List<CatalogIssue> issues) => issues
    .where((CatalogIssue issue) => issue.code == LiveComposerIssueCode.secretRefusal)
    .length;

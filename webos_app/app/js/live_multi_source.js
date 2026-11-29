/* Live multi-source read-through (webOS, task #66, which closes backlog item #57).
 *
 * The Dart half is `flutter_app/lib/core/live_multi_source.dart`, which has had a production call site since that
 * port's slice S2; this file is that rule for the TV build: ask the persistence seam for the stored
 * catalog, hand it to the composer with the built-in rows the screen already has, and report which of three things
 * happened. There is no Swift sibling of this wrapper. The Swift port has the composer at
 * `Sources/Core/LiveSourceComposer.swift`, but nothing in the shipping app calls `composeLiveRows` yet — the
 * harness states that itself at `Tests/live-foundation/main.swift:2234` — and the view-model path an earlier
 * revision of this header named has never existed in the repository. `live_catalog_store.js` and
 * `live_source_composer.js` are deliberately unaware of each other; this file is the only place that connects them,
 * which is why the connective tissue gets its own module instead of growing inside a screen.
 *
 * Scope, stated because the seam exports a `save` this file never calls: this is a read path. Nothing here
 * writes, clears, or persists anything. No webOS screen could produce a stored catalog before this slice landed
 * (`git grep -n liveCatalogStore liveSourceComposer -- webos_app` answered only the two definitions), so a save
 * would be a call site with no caller and its success toast would describe an action nobody took. Import owns its
 * own write verdict, in its own slice, with its own tests.
 *
 * Fail-open is the design, not a fallback (§26.4, decision D3): whatever goes wrong, the built-in list stays
 * on screen and the reason is disclosed in one fixed sentence. Two consequences are pinned by
 * `Tests/webos/live_multi_source.test.js` because they are the ones a later edit can quietly delete: a view that
 * added nothing hands back the caller's own array (not a copy), and a read never rewrites the stored document, so
 * a device that cannot read its catalog today may read one after an update.
 *
 * The two unreadable reasons stay two sentences. The oversized case is selected by comparing the seam's own fixed
 * diagnostic symbol to symbol, never by looking for text inside a document the user supplied: this slice may not
 * edit `live_catalog_store.js`, where `MESSAGE_OVERSIZE` is private, so the string is mirrored as
 * `oversizeDiagnostic` and the mirror is pinned twice — behaviourally, by reading a genuinely over-ceiling
 * document through the real seam, and statically, by extracting the seam's literal in the suite. If the seam
 * rewords its diagnostic, this port turns red instead of silently collapsing the size reason into the generic one.
 *
 * The `store` and `composer` inputs exist for the two cases no real seam can be asked to raise on demand: a read
 * that throws, and a join that throws. The shipped caller passes neither, and both fall through to the sibling
 * namespaces, read at call time so `index.html` stays the only statement about load order.
 */
window.CC = window.CC || {};

(function () {
  var CC = window.CC;

  // The pane this feature covers, mirroring `liveMultiSourceCountryCode` in Dart: the Iranian live list and
  // nothing else. Comparing upper-cased keeps a caller that stores `'ir'` on the same path as `'IR'`.
  var COUNTRY_CODE = 'IR';

  // Three stages because the screen has three genuinely different things to report: not asked for, joined, or
  // could not join. `joined` includes a document that contributed nothing, which is the designed outcome for a
  // fresh device and must not be reported to the user as a problem.
  var STAGE_OFF = 'off';
  var STAGE_JOINED = 'joined';
  var STAGE_DEGRADED = 'degraded';

  // Owner-approved Persian, code point for code point the constants of the same name in the Dart port. One
  // sentence explains that the stored list could not be read, the other that it was too large to read; a
  // generic paraphrase would drop the reason the user can act on. Do not reword this port alone.
  var MESSAGE_UNAVAILABLE = 'فهرست ذخیره‌شدهٔ شبکه‌ها خوانده نشد؛ فهرست پیش‌فرض نمایش داده می‌شود';
  var MESSAGE_OVERSIZED = 'فهرست ذخیره‌شدهٔ شبکه‌ها بزرگ‌تر از حد مجاز است و خوانده نشد؛ فهرست پیش‌فرض نمایش داده می‌شود';

  // The withheld-address line: the count first, in the app's own digit convention, then this tail. Fixed
  // wording carrying a number and nothing else, so no address, query key, host or codec text can reach it.
  var NOTE_TAIL = ' نشانی از فهرست ذخیره‌شده به‌دلیل داشتن نشان ورود استفاده نشد؛ شبکه‌ای که نشانی سالم دیگری نداشت در این فهرست نیست';

  // Mirror of `live_catalog_store.js`'s private `MESSAGE_OVERSIZE`, compared as a symbol with the seam's own
  // `verdict.message`. See the header for why it is mirrored here and how the mirror is pinned.
  var OVERSIZE_DIAGNOSTIC = 'live catalog document exceeds the storage size limit';

  function store() {
    return CC.liveCatalogStore;
  }

  function composer() {
    return CC.liveSourceComposer;
  }

  /** The one line about withheld addresses. `refusals` is a count of stored addresses, never of channels. */
  function credentialNote(refusals) {
    return CC.faDigits(refusals) + NOTE_TAIL;
  }

  /**
   * The text a screen may put in its note paragraph: at most the degradation sentence and the count line,
   * degradation first, joined by one space. A view already keeps the two mutually exclusive (a join that ran is
   * never a degradation), so the joiner exists for a caller that has both and for no other reason.
   */
  function noteText(sourceNote, withheld) {
    var parts = [];
    if (sourceNote) parts.push(sourceNote);
    if (withheld) parts.push(withheld);
    return parts.join(' ');
  }

  /**
   * How many stored addresses the composer refused for carrying a credential marker (F-b).
   *
   * Filtered on the composer's own refusal code, read at call time rather than spelled out here: `builtinFoldGap`
   * shares the issue list and counts a normalisation gap the user can neither see nor fix, so a total would
   * invent a problem. Degraded paths keep zero, because the composer never ran and any number would be evidence
   * this file does not have — the same rule `status` follows.
   */
  function refusalCount(issues) {
    if (!Array.isArray(issues)) return 0;
    var refusal = composer().issueSecretRefusal;
    var count = 0;
    for (var i = 0; i < issues.length; i += 1) {
      var issue = issues[i];
      if (issue && issue.code === refusal) count += 1;
    }
    return count;
  }

  function view(rows, stage, status, message, refusals) {
    var count = refusals > 0 ? refusals : 0;
    return {
      rows: rows,
      stage: stage,
      status: status === undefined ? null : status,
      message: message === undefined ? null : message,
      credentialRefusals: count,
      credentialNote: count === 0 ? null : credentialNote(count)
    };
  }

  /**
   * One read-through: `{ countryCode, enabled, channels, store, composer }` in, the rows to render and the
   * verdict that explains them out.
   *
   * `channels` is the list the caller already has. It is never mutated (G7), and every path that adds nothing
   * returns that same array, so the screen cannot end up with a rebuilt list it has to re-anchor.
   */
  function read(input) {
    var settings = input || {};
    var built = Array.isArray(settings.channels) ? settings.channels : [];
    var country = typeof settings.countryCode === 'string' ? settings.countryCode.toUpperCase() : '';

    // Both gates close before storage is asked for anything: an off flag or a non-Iranian pane costs no read,
    // and `status` stays null so a caller can tell "not asked" from "asked and found nothing".
    if (settings.enabled !== true || country !== COUNTRY_CODE) {
      return view(built, STAGE_OFF, null, null, 0);
    }

    var seam = settings.store || store();
    var outcome;
    try {
      outcome = seam.load();
    } catch (readError) {
      // The seam reached no verdict at all, so none is invented: the caller's own list is what the screen
      // renders and the missing proof is stated instead.
      return view(built, STAGE_DEGRADED, null, MESSAGE_UNAVAILABLE, 0);
    }

    // `corrupt` is the seam's own word for "storage holds bytes this build will not read", and it carries no
    // state by design. Rule 2 says those bytes stay: reporting them is not permission to delete a user's catalog.
    var state = outcome && outcome.state ? outcome.state : null;
    if (state === null) {
      var reason = outcome && outcome.message === OVERSIZE_DIAGNOSTIC ? MESSAGE_OVERSIZED : MESSAGE_UNAVAILABLE;
      return view(built, STAGE_DEGRADED, outcome ? outcome.status : null, reason, 0);
    }

    var join = settings.composer || composer();
    var composed;
    try {
      composed = join.compose({ channels: built, state: state });
    } catch (composeError) {
      return view(built, STAGE_DEGRADED, outcome.status, MESSAGE_UNAVAILABLE, 0);
    }

    var rows = composed && Array.isArray(composed.rows) ? composed.rows : null;
    if (rows === null) return view(built, STAGE_DEGRADED, outcome.status, MESSAGE_UNAVAILABLE, 0);

    // The last fail-open guard is about a result, not an exception: a join that answers with nothing while the
    // caller had a list would be the empty screen no diagnostic can excuse. Reachability is stated rather than
    // dressed up as coverage, exactly as Dart does it: the composer builds its output from the caller's rows and
    // only ever adds to them, so no committed input reaches this branch. The sweep in the suite pins the
    // rows-never-shrink property over every fixture case; this guard stays for a future composer that filters.
    if (rows.length === 0 && built.length > 0) {
      return view(built, STAGE_DEGRADED, outcome.status, MESSAGE_UNAVAILABLE, 0);
    }

    return view(rows, STAGE_JOINED, outcome.status, null, refusalCount(composed.issues));
  }

  CC.liveMultiSource = {
    countryCode: COUNTRY_CODE,
    stageOff: STAGE_OFF,
    stageJoined: STAGE_JOINED,
    stageDegraded: STAGE_DEGRADED,
    messageUnavailable: MESSAGE_UNAVAILABLE,
    messageOversized: MESSAGE_OVERSIZED,
    oversizeDiagnostic: OVERSIZE_DIAGNOSTIC,
    credentialNote: credentialNote,
    noteText: noteText,
    read: read
  };
})();

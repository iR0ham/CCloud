# CCloud Overnight Execution State (recovery checkpoint)

Append-oriented operational checkpoint. Rewrite the "current" sections when they change;
dated evidence below is a ledger and must not be restated as history that did not happen.

## Snapshot

- Repository: `/Users/roham/Documents/CCloudMac`, remote `iR0ham/CCloud` (public).
- Working branch: `ci/github-first-foundation`.
- HEAD and pushed remote branch head were both
  `3001cfa2029dbd02336a8aa82f00840b66a79e22` when the previous sentence was written; that was true at
  the time and is superseded here. As of this refresh, `git ls-remote origin ci/github-first-foundation` returned
  `586aa23d7e73991e77b56556b8b4fbf6d5f2ded6`; then `f034bc268a295bdb6f8790bd2ac87099d43cf70c` was pushed and its
  three runs (`46223267542` Quality / `46223267634` CI / `46223267574` Build all platforms) all completed success,
  which is §31's toggle slice closed on hosted. This session then pushed `14ffb1e` + `0d938b0` + `9602901` +
  `74d5e17` in one go and all three runs at `74d5e1770ed7cf9851e6b7097c724d20ff21af9f` (`46226712704` Quality /
  `46226712740` CI / `46226712695` Build all platforms) completed success, with webOS `203`, Swift `798`,
  `typecheck OK (53 files)` and Flutter unchanged — every predicted count matched. That closure ledger became
  `e311f7d`, committed in `/private/tmp/ccloud-pm-webos-writes` on `pm/webos-write-guards` and **not pushed**;
  task #62 (the review's F-1 and F-2 remediations, plan §35) then added `1aa6992` + `cef4cbe` + the ledger commit
  carrying this sentence on the same branch. `74d5e17` is therefore still the pushed head with four commits
  unpushed above it, and no hosted run has seen any of them — every count in §35.10 is a local number plus a
  prediction. This task ran no remote operation at all, so even `74d5e17` as the remote head is the PM's
  recorded value rather than something re-read here; on resume, re-run `git ls-remote` rather than trusting any
  head written here.
- Commit order on the branch, continuing the previous list at `3001cfa`: `1c1c7c1` (B2-J ledger) →
  `985dea1`…`df8aa20` (**B3-D/B3-S/B3-J**: logical channel resolution on all three ports, the
  Swift argument-order fix `3767d3b`, the two hosted-caught suite corrections `522b49b`, the Swift
  floor 150→420 `0415769`) → `45bcf65` (**B4-1** singleton seeding) → `39846d4`…`0ab9e44` (**B4-2**:
  fail-closed catalog persistence on three ports, the webOS corrupt-boot fix `c298648`, the Swift
  seam `61fcf2b`, the Dart seam `9f3ad2c` with its usability pins `0ab9e44`, floor 471 `0baf9bf`) →
  `6ef1592`…`1a572c7` (**B4-3 S1**: the shared composer fixture and three composers, the
  host-caught binding fixes `cbc04d7`/`9e3de2e`, floor 705 `2b0eb79`) → `644b7d5`…`ac3abc6`
  (**S1-H**: verdict-bearing `clear()`, the issue-sentence/line/caller-rows pins, ceiling ratchet
  733 `6c18b5b`, plan §24's D1–D4 decisions) → `e3e4a54` (S1-H's first hosted green) → `e7a665d` +
  `58238b9` (**B4-3 S2**: the `ccloud.liveMultiSource` setting and the fail-open join) →
  `0c85d41`…`cd4780f` (**S2-R**: the F-a disclosure untruth fix `bccbf81`, the repository's first
  widget tests `635d163`, both `joined` readings named `738f425`) → `c798b59` (**overnight task
  #59**: F-b's count disclosure on three ports, the ninth shared fixture case
  `sole-credential-url`, the flag-wiring and empty-join falsifiability gaps closed, floor
  733→765) → `d9dd2b9` (§26.4 resolved, F-b's ledger) → `2449c4f` + `a0c27ae` (**overnight task #54**: the S3
  shared 512 KiB catalog ceiling on all three ports, `MIN_ASSERTIONS` 765→796, hosted-green at `a0c27ae` with the
  floor confirmed by the hosted macOS job) → `586aa23` (S3 hosted evidence closed) → `8a4e289` + `f034bc2`
  (**overnight task #55 / plan §31**: `ccloud.liveMultiSource` default ON, the non-destructive disable pinned by
  three new Flutter cases; hosted-green at `f034bc2`) → `14ffb1e` + `0d938b0` + `9602901` + `74d5e17`
  (**overnight tasks #60 and #61 plus plan §34**: webOS writes proven by read-back with `node --test Tests/webos/`
  184→203, the Swift catalog encoder canonicalised with `MIN_ASSERTIONS` 796→798, and the two review should-fixes
  from the local review of `8a4e289` closed) — hosted-green at `74d5e17`, the floor confirmed by the hosted job
  → `e311f7d` (that hosted closure ledger) → `1aa6992` + `cef4cbe` + ledger (**task #62 / plan §35**: the F-b
  disclosure says نشانی where it said شبکه, with the sentence frozen byte-for-byte and a merged-shape case added;
  `CC.store.set` refuses a value that serialises to nothing before it can overwrite storage, with two new
  store-write cases; the review's F-3 recorded as a binding constraint on #57) — **local only, unpushed** when
  that sentence was written. **Superseded 2026-11-29 (tasks #63 and #64, the current state):** that range went to
  the remote as one fast-forward push (`git push origin 0c8a703:refs/heads/ci/github-first-foundation`, no force,
  no amend, no rebase) and `git ls-remote` re-read `0c8a7030751e9e9fad9a01e5f930bef041f12fa9`; the trio
  `46230305522` Quality / `46230305551` CI / `46230305529` Build all platforms all completed **success** at that
  head, with webOS `# tests 205 / # pass 205 / # fail 0 / # skipped 0`, Flutter `No issues found!` + `275 tests
  passed, 1 skipped`, macOS `typecheck OK (53 files)` + `==> live foundation assertions: 798 (floor 798)`, the
  Windows installer install-and-smoke proof intact and `Live API verification` still `completed/skipped` — every
  §35.10 prediction matched verbatim, so §35 became hosted evidence. Task #64 then landed the two acceptance
  follow-ups on top of it in the same worktree: `0b31e31` plus this ledger commit. `main` remains
  `6dfd925095b0090b623443f396388fd4d552db63`, untouched. Any head written here is a snapshot; on resume re-run
  `git ls-remote` rather than trusting it.
  **Superseded 2026-11-29 (task #66, the current state):** four commits sit above `af7180f` in
  `/private/tmp/ccloud-pm-webos-writes` on `pm/webos-write-guards` - `24d4b74` (§36.8), `4815366` (§36.9
  closure), `4fe717c` (the worktree that fails its own removal test) and `152513f`, the webOS read-path slice
  plan §37 describes. `git ls-remote origin ci/github-first-foundation` re-read
  `af7180f5cbfafcfda80c4f8200e9d690c8d30597` and `main` `6dfd925095b0090b623443f396388fd4d552db63` at the start
  of this task, so none of the four has been seen by any hosted run yet. Task #66's single authorized push
  carries the whole range `af7180f..<new head>`; the hosted numbers it must print are in the dated section
  below, and the closure of that round belongs to the next ledger commit.
  **Superseded 2026-11-29 (task #67, the current state):** that push happened and landed as `45ad3b2` (one
  fast-forward, `af7180f..45ad3b2`, six paths), and its hosted round is now closed rather than predicted -
  `Quality` `46238003152` / `CI` `46238003150` / `Build all platforms` `46238003196` all `completed/success`,
  attempt 1, with webOS `# tests 229 / # pass 229 / # fail 0 / # cancelled 0 / # skipped 0` exactly as §37.8
  predicted and the installer proof intact. The numbers, the job ids and the Windows/Android literals are in
  plan §37.10.3. Task #67 then repaired three documentary defects in that round and nothing else: `M31` had been
  recorded as one red when it reddened two (§37.10.1), five committed places attributed the webOS default-ON to
  an owner ruling that only ever named the Flutter toggle (§37.10.2), and the head's hosted record had not been
  written back. This ledger commit is that repair; the range is `45ad3b2..<this head>`, one fast-forward push,
  and the new head's webOS bundle must still print `# tests 229 / # pass 229 / # fail 0` because no case,
  condition or fixture moved - only two assertion *messages* and two comments. The closure of that round belongs
  to the next ledger commit, not to this one.

- `main`: `6dfd925095b0090b623443f396388fd4d552db63` — untouched, never developed on.
- Worktree: leader-authored slices keep running in isolated git worktrees because member agents share the primary
  checkout at `/Users/roham/Documents/CCloudMac`. `#55` used `/private/tmp/ccloud-pm-toggle`
  (`pm/toggle-default`, rebased onto `586aa23`, merged as `8a4e289`/`f034bc2`); `#60`, `#61` and `§34` used
  `/private/tmp/ccloud-pm-webos-writes` branched from `f034bc2`; **task #62 continued in that same worktree and
  branch** (`e311f7d` → `1aa6992` → `cef4cbe` → ledger), still unmerged and unpushed, and it created no new
  worktree or branch. Task #62 read and wrote only that worktree: `/Users/roham/Documents/CCloudMac` was never
  opened by it, and its state is therefore not claimed here either way. No member's uncommitted work was ever
  exposed to another member's restore. **Superseded 2026-11-29 (task #64 housekeeping):** after `0c8a703` was
  pushed and verified, `/private/tmp/ccloud-pm-toggle` (head `f034bc2`) and `/private/tmp/ccloud-acc-62` (detached
  at `0c8a703`) were each proved to hold nothing unpushed - `git status --porcelain` empty and `git merge-base
  --is-ancestor <head> 0b31e31` true - and then removed with `git worktree remove`; both were accepted without
  `--force`, so no untracked file existed in either, and roughly 238 MB of regenerable `flutter_app/build/` cache
  went with them. `git worktree list` now shows exactly two entries: the primary checkout at
  `/Users/roham/Documents/CCloudMac` and `/private/tmp/ccloud-pm-webos-writes`, which is this task's own tree and
  stays until the hosted round it triggers settles. The branches `pm/toggle-default` and `pm/webos-write-guards`
  were not deleted. Task #63 ff'd the primary checkout from `74d5e17` to `0c8a703` (10 files, +470/−17) after
  proving it was on `ci/github-first-foundation` with empty porcelain; task #64 repeats that step for its own
  head, and neither ever used `reset` or `stash`.
- Open pull requests: none. Release tags: none (`v2.0.0` was never tagged).
- Canonical identity: version `2.0.0`, global build `22` (Android `versionCode 22`).
  The next release identity (expected `2.1.0` + build `23`) is still an undecided task.

## Hosted ledger (GitHub Actions is the only execution evidence permitted)

### At `8a1ef3f` (Android assertion fix)

| Workflow | Run | Result |
| --- | --- | --- |
| Quality | `46087125801` | **success** |
| CI | `46087125795` | **success** |
| Build all platforms | `46087125808` | **success** — Android job `140799202503`, 23 steps, 0 failed, **0 skipped**, so the assertion gate passed and the artifacts were named, checksummed and uploaded |

Runner log proof: `merged manifest artifact:
build/app/intermediates/merged_manifest/release/outputReleaseAppLinkSettings/AndroidManifest.xml`
(resolved through the bounded `find` fallback — promoting that path into the explicit candidate list
is a known hardening, not worth a lone Android cycle), `ok:` for all eight decoded-APK tokens, `ok:`
for all four merged-manifest literals, `ok:` for the three badging tokens, and
`APK/AAB legal assertions passed: 14 files per package`. Artifacts:
`CCloud-Android-2.0.0-22-internal-debug-signed.apk` SHA-256
`df075103357a5e5eaf91b83bea0f46cc197cd9ecd143ef47442ab55d56e19609`, AAB SHA-256
`9f911f0137da40e3de57c9bc4143ef9801604af413ee5f9a578a42b7cc4cb36c`, `SIGNING-Android.txt` =
`internal-debug-signed`, `DISTRIBUTION-Android.txt` = `INTERNAL-ONLY-BLOCKED-RELINKING`. The earlier
Android failure (`46085379924` step 15,
`::error::APK manifest is missing the expected token: @drawable/tv_banner`) was an assertion-target
defect: `apkanalyzer manifest print` renders references and flag enums opaquely
(`@ref/0x7f070077`, `launchMode="1"`, `configChanges="0x40003fb4"`, `windowSoftInputMode="0x10"`).

### At `2a244aa` (evidence-gap slice: Windows byte-equality, provenance digests, webOS dev proxy)

| Workflow | Run | Result and specific proof |
| --- | --- | --- |
| Quality | `46087990020` | **success**; `Required NOTICE files` ran `scripts/verify_provenance.py` and printed `provenance: 10 retained files verified against SOURCES.md (offline, recomputed SHA-256, no network fetch)` |
| CI | `46087990047` | **success**; webOS job printed `# tests 10 / # pass 10 / # fail 0`, including the two new dev-proxy cap regressions, with the eight earlier tests unchanged |
| Build all platforms | `46087990039` | **success** on all eight jobs; both Windows packages printed `Legal files are SHA-256 byte-equal to the canonical repository copies (14 compared)` |

`18dec96` carries the Android addendum to `EXECUTION_LOG.md` and was **held locally, not yet
pushed** when this section was written: members share this checkout and append to the same ledger
tail, so appends are serialized to avoid two competing sections. Superseded 2026-11-28: that hold
ended, and `18dec96` / `709d9ed` reached the remote inside `cbc48ee`.

### At `cbc48ee` (independent review and hosted-evidence audit)

| Item | Result |
| --- | --- |
| Quality `46089580613` | **success** |
| CI `46089580608` | **success** |
| Build all platforms `46089580637` | **success** on all eight jobs (Android job `140807097206`) — the ledger commit is hosted green too, so no claim here rests on an unfinished run |
| Code Reviewer verdict, `6fb03bf..cbc48ee` | **ACCEPT WITH NOTES** — all four earlier blockers closed; five notes N1–N5, none blocking; Phase B1 declared safe to start |
| Test Engineer hosted-evidence audit | **all six claims VERIFIED**, nothing refuted; `net.js@2a244aa` confirmed to route the dev proxy through the shared bounded reader with the 8 MiB cap and `response-too-large` intact, and confirmed ES2017-syntax-clean for the Chromium 68 target |

Reviewer notes and how they are triaged:

- **N1 (Low/Medium)** `.github/workflows/build-android.yml:207-209` — the `find` fallback picks the
  first `*release*` manifest by sort order, so the four literal assertions are not provably bound to
  the bytes inside *this* APK. The resolved path in both green runs was
  `build/app/intermediates/merged_manifest/release/outputReleaseAppLinkSettings/AndroidManifest.xml`
  (log line `merged manifest artifact: …`), which is the app module's merged manifest — but the
  binding is circumstantial, not enforced. Fix: narrow the fallback to `*/merged_manifest/release/*`,
  fail if more than one candidate remains, and add an identity token such as
  `require_token "merged manifest" "$MERGED" 'com.ccloud.ccloud'`.
- **N2 (Low)** `build-android.yml:267-268` — the comment claims the optional-touchscreen contract is
  asserted on the shipped package, but only the feature name is checked; `android:required="false"` is
  provably rendered faithfully by `apkanalyzer` (visible in the `6fb03bf` failure dump), so the token
  can simply be added.
- **N3 (Low)** `scripts/verify_provenance.py:190-195` — `_resolve_within` rejects absolute paths and
  `..` lexically but never canonicalizes, so a committed symlink inside `Legal/licenses/` would be
  followed outside the checkout at `:237` while the directory sweep at `:255-260` still counts it as
  documented.
- **N4 (Low)** this file's own Snapshot and "not yet pushed" lines were stale at `cbc48ee` — closed by
  the two edits above.
- **N5 (Informational)** the new chain proves internal consistency (package bytes == canonical repo
  bytes == `SOURCES.md` digests), not upstream authenticity of a license text. No network fetch is
  done on purpose; the claim must never be widened in later reports.

### At `5a9ad4a` (gate-hardening slice H1 + H2 + H3) and `eb052b2` (Task B1-D head)

| Head | Workflow | Run | Result and specific proof |
| --- | --- | --- | --- |
| `5a9ad4a` | Quality | `46093092478` | **success**; `provenance: 10 retained files verified against SOURCES.md (offline, recomputed SHA-256, no network fetch)` and `Ran 14 tests in 0.011s` / `OK` — the fourteenth test is the new `test_documented_symlink_cannot_leave_the_checkout` |
| `5a9ad4a` | CI | `46093092487` | **success** |
| `5a9ad4a` | Build all platforms | `46093092524` | **success**, 8/8 jobs; Android job `140818355917` printed `ok: merged manifest contains com.ccloud.ccloud`, `ok: APK manifest contains package="com.ccloud.ccloud"`, `ok: APK manifest contains android:required="false"` and `ok: APK manifest pairs android.hardware.touchscreen with android:required="false"` |
| `eb052b2` | Quality | `46094277018` | **success**; same provenance line, `Ran 14 tests in 0.007s` / `OK` |
| `eb052b2` | CI | `46094276971` | **success**; Flutter job `140821955659`: `No issues found! (ran in 15.3s)` and `🎉 133 tests passed, 1 skipped`, with all five `live_contracts_test.dart` cases green by name; webOS job `140821955598` on `node: v20.20.2`: `# tests 10 / # pass 10 / # fail 0`; the one skip is the pre-existing macOS-host-only `platform_identity_test.dart` case |
| `eb052b2` | Build all platforms | `46094276974` | **success**, completed `2026-11-28T02:00:31Z`; eight jobs all `completed success`; Android job `140824185335` has **0 failed and 0 skipped steps** with `20` `ok:` lines, `0` `##[error]` annotations and `APK/AAB legal assertions passed: 14 files per package`; Windows installer job `140825644700` reprinted `Legal files are SHA-256 byte-equal to the canonical repository copies (14 compared)` against `C:\Program Files\CCloud` |

Hosted RED for the test-first order: CI `46093489869` at `4570277` is **failure** in job
`140819528805`, step `Analyze`, with `Target of URI doesn't exist:
'package:ccloud/core/live_catalog_codec.dart'` (and `live_contracts.dart`) — the exact Step 2
prediction. Build `46093489864` at that SHA is **cancelled with zero jobs started** (a queued run
replaced by the next push), so it is evidence about nothing. `ea28b29` stayed red for a diagnosed
non-gate reason: CI `46093928877` job `140820881485` and Build `46093928922` jobs `140821258518` /
`140821258527` all failed only in step `Analyze` on `warning • Unused import …`, which is why `Test`
showed `skipped` there; `eb052b2` fixed the warning without touching an assertion.

Gate integrity across `1382a93..eb052b2`, re-derived by the project manager rather than copied:
`require_token` call sites went **15 → 18**; `build-android.yml` is `+55/−4`; the only added `|| true`
is the touchscreen context-window dump that feeds a hard `::error::` + `exit 1` check; no
`continue-on-error`, `set +`, test `skip`/`only`/`todo` or dropped required token appears in the range;
`set -euo pipefail` is intact in all four Android script blocks; the standing macOS skips (sign,
temporary keychain removal, hosted UI smoke, UI evidence upload) and the CI `Live API verification`
skip are unchanged.

### At `fcd456c` (scoped independent review of `1382a93..597b4db` and its two blocking notes)

**Verdict: ACCEPT WITH NOTES** for `1382a93..597b4db`. Provenance of the verdict, stated plainly: the
team's Code Reviewer member was unreachable — `team_delegate` returned
`COLLABORATION_MCP_TEAM_LEADER_REQUIRED` for two different member ids in this session shape — so the
review was commissioned as a **separate strictly read-only review by a local agent with no role in the
implementation**, which is the fallback the owner's directive authorizes. It is **not** a team-member
verdict and must not be cited as one. The reviewer confirmed no write, stage, stash, reset, clean,
commit or push, and no local execution workload of any kind.

What that review independently re-derived, rather than accepted from this report: the eight-file
numstat of `1382a93..eb052b2`; `require_token` **15 → 18** with no call site removed; `release.yml`,
`quality.yml`, `ci.yml`, `build-windows.yml`, `build-macos.yml` and `build-webos.yml` **byte-identical**
across the whole range (only `build-android.yml` changed), so `RELEASE_PRODUCTION_READY`, the macOS
signing/notarization skips and the `Live API verification` skip are unchanged in the strongest possible
sense; `1382a93` baseline Android job `140815355943` had **16** `ok:` lines and **no**
`android:required="false"` line, so the +4 delta is exactly H1(2)+H2(2); both fixtures
`cmp`-identical to the plan block including the trailing `0a` (`catalog-v1.json` 454 bytes,
`443a57bd…`; `flutter-legacy-prefs.json` 317 bytes, `c85168a5…`); B1-D declaration-for-declaration
faithful to the plan's `Interfaces produced` block with `LiveCatalogMigration.migrate/encode`
byte-identical to it; and `EXECUTION_LOG.md` append-only (`git log -p … | grep '^-[^-]'` empty).
It also found the Dart test at `4570277` RED is a valid historical gate because
`live_contracts.dart:3` imports the codec transitively.

Ten findings; the ones that changed state here:

| Note | Severity | Disposition |
| --- | --- | --- |
| Persisted timestamp **text form was never pinned**; Dart emits `.000Z`, the frozen fixture is seconds-precision, and the repo's existing Swift `.iso8601` strategy cannot parse Dart's output | **High** | **Closed by decision + test** in `28019c8`. Canonical form is RFC 3339 UTC with exactly three fractional digits; decoding accepts both forms; frozen with a committed `expect(... '2026-01-01T00:00:00.000Z')` plus a lenient-decode pair |
| `encode` accepted a schema version `decode` refuses, so it could write an unreadable document | Low | **Closed** in `28019c8`: `encode` now throws `FormatException('Unsupported live catalog schema')` (same prefix as `decode`) and writes the constant; new test `encode rejects a schema version the codec cannot decode` |
| The new whole-manifest `require_token "APK manifest" "$MANIFEST" 'android:required="false"'` is **provably non-binding** — four matches exist (`leanback`, `touchscreen`, `androidx.window.extensions`, `androidx.window.sidecar`) so `required="true"` passes | Medium | **Closed** in `fcd456c`: re-pointed at the element window, so the count stays **18** while binding power increases |
| H2 pairing was positional (`grep -A2`), fragile to an `apkanalyzer` reflow in both directions | Medium | **Closed** in `fcd456c`: window bounded by the element's own `/>` with `awk`, plus a hard failure when the window declares `android:required="true"`. The reviewer confirmed the `|| true` cannot mask a missing entry and that `set -euo pipefail` behaves correctly; only the *reason* in the old comment was wrong (no SIGPIPE exists in that statement) and it was rewritten |
| The log could not distinguish explicit-candidate selection from the narrowed fallback | Low | **Closed** in `fcd456c` by `merged manifest selected by:`; first run printed **`explicit candidate`** |
| `supportedSchemaVersion` is a public Dart symbol absent from the plan | Low | **Open → lands as a plan edit before B1-S** (recorded in the plan addendum) so the Swift/JS ports mirror a stated contract instead of inventing one |
| Non-recursive `Legal/licenses/` sweep; `documented.add(key)` runs before the containment rejection; `sha256_of` does not re-check containment itself; `_optDateText` null-aware rewrite | Low | Latent, not live (no symlink is tracked anywhere in the repo, `stage_legal.py` copies from a hardcoded tuple). Deferred to a hardening item, listed under Remaining tasks |
| `PENDING_WORK_COMPLETION_PLAN.md` §11.1 attributed the H3 `Ran 14 tests` / `OK` evidence to CI `46094276971`, which contains no such line | Medium | **Rejected after checking the document.** The committed H3 row (`:452`, added at `41039b2`) already cites Quality `46094277018`, which is where the provenance suite runs (`.github/workflows/quality.yml:131-133`); the only `46094276971` reference in that file is the correct B1-D GREEN row (`:453`). No correction was made. The other baseline-occurrence finding *was* confirmed, by re-fetching the logs: `provenance: 10 retained files verified…` really does appear at Quality job `140815355485:164` on `1382a93`, and `merged manifest artifact: …outputReleaseAppLinkSettings…` at Android job `140815355943:1943`, while both baseline logs contain **zero** `android:required="false"` lines |
| Two `EXECUTION_LOG.md` evidence rows quote lines that already existed at the baseline | Low | **Corrected by dated addendum**; the `Ran 14 tests` row is the one that evidences H3 |
| H2 falsifiability table predicted the wrong error for the `required="true"` mutation | Medium | **Corrected by dated addendum**; still **stated, not executed** |

| Head | Workflow | Run | Result and specific proof |
| --- | --- | --- | --- |
| `597b4db` | Quality | `46096515368` | **success** |
| `597b4db` | CI | `46096515292` | **success**; `macOS arm64 typecheck` `140828979218` printed only `typecheck OK (44 files)` — **no Swift test has ever run on a hosted runner**, which is what B1-S creates |
| `597b4db` | Build all platforms | `46096515354` | **success**, completed `2026-11-28T02:24:25Z` (still `in_progress` when the review reported it, so the review's own record of that row was correct at its timestamp) |
| `7124c28` | — | none | **NO RUNS EXIST**; it was pushed in a multi-commit push so only the tip triggered. A docs commit is not verified evidence and must not be described as verified |
| `28019c8` + `fcd456c` | Quality | `46098424061` | **success**; `Required NOTICE files` job `140835074353`: `Ran 14 tests in 0.009s` / `OK`, 9 steps / 0 skipped |
| `28019c8` + `fcd456c` | CI | `46098424212` | **success**; Flutter job `140835074852`: `No issues found! (ran in 14.6s)` and `🎉 134 tests passed, 1 skipped` — one more than the `597b4db` baseline's `133`, which is exactly the single added `test(...)`; both touched cases green by name (`v1 fixture round-trips and secret URLs are not serialized`, `encode rejects a schema version the codec cannot decode`); the one skip is still the pre-existing `platform_identity_test.dart` macOS-host case. `Live API verification` `140835076043` remains job-level `skipped` |
| `28019c8` + `fcd456c` | Build all platforms | `46098424038` | **success**, 8/8 jobs; Android job `140835074730` printed `applicationId=com.ccloud.ccloud versionName=2.0.0 versionCode=22`, `merged manifest selected by: explicit candidate`, `ok: merged manifest contains com.ccloud.ccloud`, `ok: APK manifest contains package="com.ccloud.ccloud"`, `ok: APK touchscreen element contains android:required="false"` and `ok: APK manifest pairs android.hardware.touchscreen with android:required="false"`, with **20** real `ok:` lines (baseline count unchanged), **0** `##[error]` and **23 steps / 0 skipped** |

Gate integrity across `597b4db..fcd456c`, counted by the project manager on the pushed diff: three
files, `+32/−19`, `+18/−5`, `+45/−0`; added lines matching
`continue-on-error|set +|.skip(|.only|todo(|if-no-files-found: warn` = **0**; `require_token` call
sites still **18**; no candidate path, no ambiguity `exit 1`, no artifact, no upload and no release
condition changed. The removed `grep -Fq` branch duplicates nothing: the same token against the same
window file is now asserted through `require_token`, which is the stricter and more diagnostic form.

### At `aab31be` (B1-S and B1-J landed to hosted RED) and the corrective slice on top

Per-commit hosted truth, taken from the runner APIs at this head rather than from earlier reports:

- `10a1986` — B1-S harness/fixtures, intended RED: CI `46101769870` **failure**, Quality `46101769917`
  success, Build `46101769890` success.
- `78830ca` — Swift port: CI `46103129293` **failure** (`macOS arm64 typecheck`), Build `46103129306`
  **failure** (`macos / macOS arm64 build`), Quality `46103129323` success. Both failures were the same
  compile errors in the new Swift files, seen from two jobs.
- `809964a`, `5922626` — **zero runs each** (`total_count: 0`): pushed inside a batch, and
  `cancel-in-progress` leaves only the tip's runs. Their content is carried by later tips; the commits
  themselves are unverified.
- `aef55e1` — B1-J suite before its port, intended RED: CI `46103926430` **failure** (webOS +
  `macOS arm64 typecheck`), Quality `46103926409` success, Build `46103926434` success.
- `aab31be` — webOS port: CI `46104459953` **failure**, Quality `46104460135` success, Build
  `46104460101` success. Failing jobs `140853973038` (step `Run webOS regressions`,
  `# tests 30 / # pass 18 / # fail 12`) and `140853973103` (step `Run Live TV foundation tests`, one Swift
  failure at `Tests/live-foundation/main.swift:913`). `Flutter analyze and tests` and
  `Version and canonical metadata` were green; `Live API verification` skipped.

Root causes, four distinct ones — one source defect and three test/harness defects:
`node:assert/strict` versus a `vm.runInNewContext` realm (10 failures), a single-argument
`assert.equal` (1), a calendar-rollover gap the module's own comment denied (1, the only source defect),
and Foundation escaping `/` as `\/` inside an encoded-text substring test (1 Swift). Escaping evidence is
in-repo at `Sources/Core/APIClient.swift:206`; the Dart overflow-acceptance evidence is the dart:core
`DateTime.parse` documentation, quoted in the plan addendum's item 11.

The corrective slice (11 assertions added, none removed or relaxed) is **implemented, NOT VERIFIED** — no
runner has executed it. Phase B still lacks a review by the team Code Reviewer: `team_delegate` refuses with
`COLLABORATION_MCP_TEAM_LEADER_REQUIRED`, so §3's fallback read-only review applies and is labelled as such.

### At `c798b59` (overnight task #59: F-b count disclosure, the ninth fixture case, two falsifiability gaps closed)

This is also the first head whose local verification is admissible evidence, under the overnight
mission's §1 authorization for this session only — the local numbers below are "tested locally
only", and the runner numbers remain the acceptance record.

| Workflow | Run | Result and specific proof |
| --- | --- | --- |
| Quality | `46215178240` | **success** — Workflow lint `141197541360`, Repository hygiene `141197541516`, Version consistency `141197541530`, Required NOTICE files `141197541538`, Secret scan `141197541557`, Dependency vulnerability scan `141197541735` |
| CI | `46215178370` | **success** — Flutter job `141197541432`: `No issues found! (ran in 16.1s)` (log line 1099) and `🎉 264 tests passed, 1 skipped.` (line 1417; total 265 matches the local run's 265 passed — the one skip is the CI-skipped Live API step, which the local run exercised); webOS job `141197541606`: `# tests 179 / # pass 179 / # fail 0` (lines 1081–1084); macOS job `141197541636`: `typecheck OK (53 files)` (line 293) and `assertions: 765` / `==> live foundation assertions: 765 (floor 765)` / `live foundation OK` (lines 325–327) — the raised floor was measured hosted and matches the local measurement, so no floor move was needed |
| Build all platforms | `46215178224` | **success**, all eight jobs success — the Windows installer job `141198954853` printed line 136 `Installer under test: …CCloud-Windows-2.0.0-22-setup.exe (26646914 bytes)`, line 265 the pre-existing `cnativeapi.dll was not loaded by the running process` warning (same offset as §28.6's job) and line 268 `OK: setup.exe installed CCloud and the installed binary passed the launch smoke test.` |

Local at the same bytes ("tested locally only", NOT device acceptance): `flutter analyze` →
`No issues found! (ran in 3.0s)`; `flutter test` → `00:12 +265: All tests passed!` (255 baseline +
10 new); `node --test Tests/webos/` → `# tests 179 / # pass 179 / # fail 0` plus `typecheck OK (53
files)`; `bash Tests/live-foundation/run.sh` → `assertions: 765 / ==> live foundation assertions:
765 (floor 765) / live foundation OK`.

### At `f034bc2` (overnight task #55 / plan §31: the owner's default-ON toggle ruling)

| Workflow | Run | Result |
| --- | --- | --- |
| Quality | `46223267542` | **success** — six jobs, all completed/success (Workflow lint `141222506476`, Required NOTICE files `141222506632`, Dependency vulnerability scan `141222506642`, Repository hygiene `141222506651`, Version consistency `141222506725`, Secret scan `141222506730`) |
| CI | `46223267634` | **success** — `macOS arm64 typecheck` `141222507151` prints `typecheck OK (53 files)` and `==> live foundation assertions: 796 (floor 796)`; `webOS static JS/JSON/service validation` `141222506956` prints `# tests 184 / # pass 184 / # fail 0`; `Flutter analyze and tests` `141222507087` prints `No issues found!` and `🎉 273 tests passed, 1 skipped.`; `Live API verification` `141222508509` is completed/**skipped**, which is the intended behaviour off pull-request events |
| Build all platforms | `46223267574` | **success** — `windows / Windows release build` `141222507312`, `macos / macOS arm64 build` `141222507513`, `webos / webOS IPK` `141222507522`, `windows / Dart analyze` `141222507590`, `android / Android/TV universal APK + AAB` `141222507621`, plus the four Windows proof jobs `141223866571` install + smoke, `141223866595` runtime smoke, `141223866640` compatibility package (Skia) |

**Why these three numbers matter for the next slice.** The hosted counts at this head are the baselines the pushed
#60/#61 slices must move: webOS `184 → 203` (nineteen new write-proof cases), Swift assertions `796 → 798` (the
floor in `Tests/live-foundation/run.sh` was raised from the runner's own printed count, and the hosted job is what
closes that provenance note), Flutter `273 passed, 1 skipped` unchanged in count because §34 touched only a comment
and three assertions inside existing cases. The single hosted skip is
`platform_identity_test.dart: this macOS host produces the macOS label through the real path`, which is skipped on
the `ubuntu-latest` runner and therefore does run locally on this Mac - that is the whole difference between hosted
`273 passed, 1 skipped` and local `+274 All tests passed`. Both describe a 274-case suite.

### At `74d5e17` (overnight tasks #60, #61 and §34: the webOS write proof, the canonical encoder, the closed should-fixes)

| Workflow | Run | Result |
| --- | --- | --- |
| Quality | `46226712704` | **success** |
| CI | `46226712740` | **success** — `macOS arm64 typecheck` `141233301113` prints `typecheck OK (53 files)` and `==> live foundation assertions: 798 (floor 798)`; `webOS static JS/JSON/service validation` `141233301163` prints `# tests 203 / # pass 203 / # fail 0`; `Flutter analyze and tests` `141233300964` prints `No issues found! (ran in 14.7s)` and `🎉 273 tests passed, 1 skipped.`; `Live API verification` `141233302180` completed/**skipped** (intended off pull-request events) |
| Build all platforms | `46226712695` | **success** — `webos / webOS IPK` `141233301111`, `android / Android/TV universal APK + AAB` `141233301198`, `macos / macOS arm64 build` `141233301236`, `windows / Dart analyze` `141233301238`, `windows / Windows release build` `141233301274`, and the three Windows proofs `141234445214` install + smoke, `141234445267` compatibility package (Skia), `141234445331` runtime smoke |

**Every predicted hosted number matched exactly.** The baselines recorded at `f034bc2` moved precisely as
§32/§33 forecast: webOS `184 → 203` (the nineteen write-proof cases), Swift assertions `796 → 798` (the two new
value- and length-equality checks), Flutter unchanged in count. That closes the provenance caveat written into
`Tests/live-foundation/run.sh`'s `MIN_ASSERTIONS` comment: the floor figure is no longer a local-only measurement,
the hosted macOS job at this head printed 798 itself. It does **not** convert any device claim - the Windows
installer proof is a hosted install of the desktop bundle, not a TV, and no webOS launcher or Android hardware ran.

### Earlier heads, for continuity

- `6fb03bf`: Quality `46085379874` success, CI `46085379959` success (first hosted proof of the
  `node:url` harness fix), Build Platforms `46085379924` failed only the Android assertion step.

- `7b2db7b`: Quality success; CI failed only `webOS static` (3 of 8, harness `url` mock defect);
  Build Platforms failed only the Android identity-assertion step.
- `3d6e876`: Quality failed (missing canonical notices); CI success; Build Platforms failed
  (Android assertion + a Windows runner communications loss).

Local build/test/analyze/package/runtime status: **NOT VERIFIED by mandate**, intentionally.
The owner's Mac is not used for project execution workloads.

## Completed and verified (evidence-backed)

1. Canonical legal packaging: root `NOTICE`, `THIRD_PARTY_NOTICES.md`, `SOURCES.md`, `Legal/`
   tree, `scripts/stage_legal.py`, six `Tests/test_stage_legal.py` regressions, and nested
   package assertions for macOS, Windows, Android and webOS — hosted Quality + Build evidence
   at `6fb03bf`.
2. webOS bounded transport: service and browser transports enforce `response-too-large`,
   destroy redirect responses/requests, use a bounded byte-counting reader, and suppress direct
   fallback only for that policy code — hosted `node --test` at `6fb03bf`.
3. Test-harness fidelity: `Tests/webos/transport.test.js` now injects the whole `node:url`
   module (production calls legacy `url.parse`/`url.resolve`) and fails loudly if those members
   disappear.
4. Android assertion diagnosability: `.github/workflows/build-android.yml` checks
   `apkanalyzer manifest print` and `aapt dump badging` exit status, labels every required token
   through `require_token`, and dumps the decoded manifest/badging on failure. No token was
   removed and the gate stays hard.
5. Windows mpv provenance wording: `SOURCES.md` / `THIRD_PARTY_NOTICES.md` now separate the
   upstream-attested mpv git commit `652a1dd90711839acdccc08004056d25514ef2d8` (40-hex SHA-1),
   the wrapper-published MD5 download check `a832ef24b3a6ff97cd2560b5b9d04cd8`, and the verified
   pub.dev archive SHA-256 `dff76da2778729ab650229e6b4ec6ec111eb5151431002cbd7ea304ff1f112ab`.
6. Phase A architecture audit (`docs/audits/MULTISOURCE_SUBTITLE_ARCHITECTURE_AUDIT.md`) and
   Phase B–G plan (`docs/superpowers/plans/2026-11-25-multi-source-subtitles.md`).
7. Pending-work inventory: `docs/reports/PENDING_WORK_COMPLETION_PLAN.md`, including the dated
   correction section for the `7b2db7b` hosted run.
8. Independent review closed: **ACCEPT WITH NOTES** for `6fb03bf..cbc48ee`, with all four earlier
   blockers confirmed resolved and the gate-integrity question answered mechanically — required
   `require_token` count went from 12 to 15, the orientation prohibition from 1 grep to 2, no literal
   was dropped (the four moved from the decoded manifest to the merged manifest, with attribute-
   presence checks left in their place), `set -euo pipefail` unchanged in all four Android script
   blocks, and no `continue-on-error`, `if-no-files-found: warn`, `skip` or `set +…` added anywhere
   in the range.
9. Gate integrity, stated precisely: the only `continue-on-error: true` in the repository is
   pre-existing at `.github/workflows/build-windows.yml:167` on **Build installer (Inno Setup)**, a
   best-effort artifact-production step. Every verification step is hard-failing: the package assert
   at `:141`, the compatibility assert at `:292`, the installer install+launch smoke job, and both
   new Quality provenance steps.
10. Hosted-evidence audit by the Test Engineer: all six claims VERIFIED from fresh runner logs,
    nothing refuted; all 26 branch runs are `run_attempt=1` with at most one run per workflow per SHA,
    and the failures at `3d6e876`, `7b2db7b`, `6fb03bf` and `28869df` remain recorded as failures —
    no red was converted to green.
11. Reviewer notes H1/H2/H3 closed on runners: `.github/workflows/build-android.yml` now selects the
    merged manifest from four explicit candidates, hard-fails on an ambiguous narrowed fallback, and
    binds `$APP_ID` (read from the APK under test) into both manifest assertions; the optional-
    touchscreen contract is asserted as a value and as a feature pairing; `_resolve_within` in
    `scripts/verify_provenance.py` canonicalizes both sides and re-checks containment, with a committed
    symlink regression that runs in Quality (`Ran 14 tests` / `OK`). Hosted green at `5a9ad4a` and
    `eb052b2`.
12. Phase B1-D is the first Phase B code in the repository: `flutter_app/lib/core/live_contracts.dart`
    (420 lines), `flutter_app/lib/core/live_catalog_codec.dart` (507 lines),
    `flutter_app/test/live_contracts_test.dart` (93 lines) and the two frozen fixtures
    `Tests/fixtures/migration/catalog-v1.json` / `flutter-legacy-prefs.json`, which match the plan's
    Shared Fixtures block byte-for-byte. Hosted RED `46093489869` → hosted GREEN `46094276971` with all
    five cases green by name inside `133 tests passed, 1 skipped` (the skip is pre-existing and
    macOS-host-only). `Tests/fixtures/multi-source/*` remains unauthored because B2 owns it.
13. **Read-only review of `1382a93..597b4db` returned ACCEPT WITH NOTES and its two blocking notes are
    closed on runners** at `fcd456c` (Quality `46098424061`, CI `46098424212`, Build `46098424038`).
    This item supersedes two earlier sentences in this section: item 11's "asserted as a value and as a
    feature pairing" described, at the time it was written, an assertion whose whole-manifest token was
    in fact non-binding (four `android:required="false"` matches exist), and the review's own count
    correction applies here too — `|| true` occurrences across `1382a93..eb052b2` are **3 → 3**, not
    "+1 added", because H1 removed the baseline's `… | head -1 || true` fallback at
    `1382a93:208`; that phrasing understated a strengthening. The canonical wire date form
    (RFC 3339 UTC, three fractional digits, both forms accepted on read), the symmetric
    schema-version gate with its shared `Unsupported live catalog schema` message, the element-scoped
    touchscreen window with its `required="true"` hard failure, and the
    `merged manifest selected by: explicit candidate` observability line are all hosted-verified as
    build-time evidence. Device and runtime behaviour remains **NOT VERIFIED**.

## Current task

- **Checkpoint 2026-11-28 (B3-J hosted-verified; B4 is the open slice).** Head
  `98365c10a94d57918df2853839fabf949a7a8337` is green on all three workflows: `CI` `46123225680`,
  `Quality` `46123225686`, `Build all platforms` `46123225702`. The decisive lines are webOS job
  `140912035382` → `# tests 131 / # pass 131 / # fail 0` (the two `0415769` failures were suite-side and are
  fixed with one extra assertion rather than a relaxed one), Swift job `140912035377` →
  `assertions: 420 (floor 420)` — the first run where the raised ratchet binds — Dart job `140912035400` →
  `192 tests passed, 1 skipped`, and `140912035153` → `ok: CCloud 2.0.0 (build 22)`. **Task B3-J is therefore
  hosted-verified for the webOS port, and B1/B2/B3 are now closed as hosted-verified libraries on all three
  ports.** Nothing changed for a user: `index.html` still loads none of the five new modules, so there is no
  webOS runtime consumer. Active work is now **B4** (plan §19.4–§19.5 and §20.2): five script tags plus a
  live-path swap at `webos_app/app/js/api.js:308-323` / `screens/live.js:74-84` and a CI-checkable registration
  assertion; `LiveCatalogState` persistence for Swift and Dart, which does not exist at all today; and the
  first-merge seeding of `logicalIdByMemberId` that all three ports currently lack. The bullets below are
  earlier checkpoints, kept for continuity and not corrected.
- **Checkpoint 2026-11-28 (B3-J corrective pushed, hosted re-verification pending).** Task B3-J (webOS
  logical channel resolution) landed as `ac71bbe` with the `MIN_ASSERTIONS` 150 → 420 ratchet in `0415769`;
  the first hosted run of that head was red in exactly one job, `webOS static JS/JSON/service validation`
  `140907951796`, reporting `# tests 131 / # pass 129 / # fail 2` — the new suite contributed 61 tests and 59
  of them passed, so both failures were suite defects rather than port defects. `Quality` `46121873875` and
  `Build all platforms` `46121873802` succeeded and `macOS arm64 typecheck` `140907951595` succeeded at that
  head. The two corrections are `522b49b` (the surface loop no longer demands that the contract *value*
  `ambiguityFloor` be callable; the timestamp anchor now uses the canonical
  `2026-11-25T00:00:00.000Z` spelling that `requireTimestamp` emits, with a new assertion pinning that a
  second-precision stamp is normalized on read) and `98365c1` (the B3-S ledger section). Both are pushed;
  `ci/github-first-foundation` head is `98365c10a94d57918df2853839fabf949a7a8337`, `main` untouched.
  **B3-J is not yet marked verified**: the gate is a hosted `# fail 0` at this head. A breach is also
  recorded rather than omitted — a `swiftc` compile and harness run were executed on the owner's Mac during
  this slice, against the GitHub-hosted-only mandate; its `assertions: 168` output is discarded as
  inadmissible (the admissible count for this tree is the hosted `420`), and acting on it would have pointed
  at lowering the ratchet that `0415769` raised. See the `2026-11-28` B3-S section of `EXECUTION_LOG.md`.
  Next: read the hosted webOS job at `98365c1`, then start B4 (wiring plus the unpopulated
  `logicalIdByMemberId` seeding gap) — B4-J must add the `index.html` script tags, which B3-J deliberately did
  not touch.
- **Checkpoint 2026-11-28 (latest): Phase B2 is closed as a hosted-verified library on all three ports, and
  B3-D is the active task.** Remote head `3001cfa2029dbd02336a8aa82f00840b66a79e22`, worktree clean, no open
  pull request. See addendum 11 below for the job-by-job numbers. B2-D, B2-S and B2-J have no production
  consumer yet — `playlist_parser`/`parsePlaylist` is imported only by its own suite on each port — so B4 is
  still what turns this into behaviour, `streamSecretRef` still has no verified secret store, and no device or
  OS shell has executed any port. Active work is now B3-D (plan `:1441-1543`), whose gate is the same hosted
  RED→GREEN pair plus `flutter analyze`, and which must not change playback behaviour anywhere. The bullets
  below are earlier checkpoints and are kept for continuity, not corrected.
- **Checkpoint 2026-11-28 (later): B1-S and B1-J are implemented but not yet hosted-green.** The ports
  landed across `10a1986` → `aab31be`; the last run at `aab31be` (CI `46104459953`) is red for four
  attributed causes, and the corrective slice that answers them is in the working tree at the time of this
  edit. Active work is therefore: push that slice as one focused commit, read the CI run at the new head, and
  mark B1-S/B1-J verified only on `live foundation OK` + the `assertions: <n>` line plus `# fail 0`. Task B2
  (parsers/registries and `Tests/fixtures/multi-source/*`) must not start before that, because B2 consumes the
  catalog interfaces these two tasks are supposed to prove. The bullets below are the state as of `fcd456c`
  and are kept for continuity, not corrected.
- The remediation slice and the reviewer's hardening notes are both **closed with hosted evidence**:
  H1 = `4c80ad3`, H2 = `e1eb4db`, H3 = `5a9ad4a`, all green at `5a9ad4a` and again at `eb052b2`.
- Phase B has started: **Task B1-D** (Dart contracts, codec, five contract tests, two frozen migration
  fixtures) is implemented and hosted-verified at unit level, with its own RED (`46093489869`) and
  GREEN (`46094276971`) pair. Nothing outside `flutter_app/lib/core`, `flutter_app/test` and
  `Tests/fixtures/migration` was touched, so no Swift, JavaScript, UI or playback file is in scope yet.
- Active work is now **Task B1-S** (Swift contracts + codec + the first hosted Swift test runner). The
  scoped independent review of `1382a93..597b4db` is **back** (ACCEPT WITH NOTES, and it explicitly
  answered "B1-S may start on top of the current Dart contracts"), and the two notes it required to
  land *before* B1-S — the canonical wire date form and the schema-version interface statements — are
  committed and green at `fcd456c`. Nothing is held locally beyond this checkpoint edit: local `HEAD`
  equals the remote head at `fcd456c`.
- Still true from the previous entry, unchanged: no Swift, JavaScript, UI or playback file has been
  modified by any of this work, and `Tests/fixtures/multi-source/*` remains unauthored because B2 owns
  it. `live_contracts.dart` and `live_catalog_codec.dart` have **no production consumer** — they are
  imported only by each other and by their test, so caller behaviour on a `FormatException` (must
  surface, must never clear the catalog) is still unproven and unowned by any test. That belongs to
  B4-S/B4-D, not B1.

## Remaining tasks (ordered, with the real gate for each)

1. ~~Independent re-review~~ — **closed**: ACCEPT WITH NOTES for `6fb03bf..cbc48ee`, notes N1–N5
   triaged into the work items below. The Android assertion commit `88bc7ea` and the evidence-gap
   slice `221ce95`/`9b55536`/`2a244aa` were folded into it, as this section previously required.
2. ~~Gate-hardening slice~~ — **closed with hosted evidence**: H1 added the runner-resolved
   `outputReleaseAppLinkSettings` path as an explicit candidate, narrowed the fallback glob to
   `*/merged_manifest/release/*`, made an ambiguous remainder `exit 1`, and asserts `$APP_ID` (read
   from the APK at `:179`, pinned at `:183`) inside both the merged manifest and the decoded shipped
   manifest; H2 asserts `android:required="false"` *and* pairs it with
   `android.hardware.touchscreen`; H3 canonicalizes both sides in `_resolve_within` and re-checks
   containment, proven by a committed symlink vector that runs on the runner (`Ran 14 tests`).
   Residual, stated precisely: H1 proves the selected manifest declares the APK's `applicationId`, not
   that those exact bytes were compiled into the APK. The RED halves of H1/H2 are **stated, not
   executed**, because no intentionally broken commit was pushed.
3. ~~Scoped re-review of `1382a93..41039b2`~~ — **closed**: ACCEPT WITH NOTES over
   `1382a93..597b4db`, delivered by a local read-only reviewer because the team's Code Reviewer member
   was unreachable, and the macOS-skip set plus the `Live API verification` skip were confirmed
   unchanged by byte-identical workflow files across the range. Deferred residuals from its Low
   findings, which change no shipped behaviour and belong to a later hardening pass rather than to
   B1: make the `Legal/licenses/` documentation sweep recursive (`rglob`) so nested retained text
   cannot escape the "undocumented file" invariant; move `documented.add(key)` after the containment
   rejection in `verify_provenance.py:246` so one rejected entry cannot mask a second signal; state the
   containment contract at the interface so callers other than the current one cannot pass an
   uncanonicalized path to `sha256_of`; restore a direct symbol reference in the Dart test
   (`LiveCatalogStateCodec.supportedSchemaVersion`) so the importability guarantee B1-S/B1-J are
   specified against is proven, not inferred.
4. **Phase B1 continuation — B1-S (Swift) in flight, then B1-J (JavaScript), then B2
   parsers/registries**, all sharing the frozen fixtures. `Tests/fixtures/multi-source/*` is still
   unauthored by design (B2 owns it); verified by search. The binding interface decisions B1-S and
   B1-J must honour are recorded in the plan's dated addendum
   (`docs/superpowers/plans/2026-11-25-multi-source-subtitles.md`), because the plan's own text left
   five things unspecified: the Swift runner used a bare `swiftc` with no `-sdk`/`-target` while every
   hosted Swift compile in this repo pins both, no fixture-path anchor was named for a `mktemp -d`
   binary, nothing made the Swift step's assertions *countable* (so a `try?`-and-return on a missing
   fixture would be a silently passing step), the date strategy was unspecified between the repo's
   existing `.iso8601` and Dart's millisecond output, and B1-J's test location contradicted the repo's
   `Tests/webos/` convention.
5. ~~Windows package byte-equality evidence gap~~ — **closed and hosted verified**: both Windows
   packages print `Legal files are SHA-256 byte-equal to the canonical repository copies
   (14 compared)` at run `46087990039`, and the installer job repeats it against
   `C:\Program Files\CCloud` at run `46094276974`.
6. ~~Provenance hash enforcement~~ — **closed and hosted verified**: `scripts/verify_provenance.py`
   recomputes every retained-text digest recorded in `SOURCES.md` offline as a blocking Quality step
   (`provenance: 10 retained files verified…`). Deliberately no network re-fetch comparison; that
   would make the gate depend on upstream availability.
7. ~~webOS dev-proxy unbounded read~~ — **closed and hosted verified**: `proxyFetch` now uses the
   same bounded byte-counting reader and the `response-too-large` policy code, covered by two new
   deterministic regressions (10/10 green in CI `46087990047` and again `46094276971`).
8. ~~Remaining security and packaging review~~ — **done**: the re-scan of `verify_provenance.py`, the
   Windows digest loop and `net.js` produced only N3 above (now fixed by H3), and the
   `bundle-msvc-runtime.ps1` question is answered **no** — its 14 outputs are always hash-compared by
   the paired assert script, so a separate digest list would only duplicate the set and risk drift.
9. **Phase C failover, Phase D/E/F subtitles, Phase G full matrix** — after B is hosted-green.
10. **Unified versioning decision + release manifest** — canonical `2.0.0+22` today; the release
    bump and manifest generation are not implemented.
11. **Docs synchronization** — `OVERNIGHT_RELEASE_EXECUTION_REPORT.md` at the end, per mission.

## Open blockers (production release)

- Android: no verified relinking material for statically linked FFmpeg inside `libmpv.so`.
- Windows: GPL/nonfree native-media posture plus incomplete build/source provenance.
- macOS: FFmpeg provenance is not pinned (hosted job uses unpinned `brew install ffmpeg`).
- webOS: no device installation/runtime acceptance.
- Signing/notarization: no verified `developer-id-notarized` macOS or `release-signed` Android
  evidence; all four platforms carry `INTERNAL-ONLY-*` labels and none has
  `production-approved`, and `RELEASE_PRODUCTION_READY` is not `true`.
- EPG: no licensed Iran-covering feed verified; the XMLTV mapping/no-data seam must stay explicit
  and no programme data may be invented.

None of these may be cleared by changing a label, a flag, or a document claim.

## Exact next action

1. ~~Land the gate-hardening slice~~ — **done**: `4c80ad3` (H1) + `e1eb4db` (H2) + `5a9ad4a` (H3), one
   concern per commit, hosted green at `5a9ad4a` (Quality `46093092478`, CI `46093092487`, Build
   `46093092524`) and green again at the head.
2. ~~Start Phase B1-D~~ — **done**: `4570277` (fixtures + failing tests, hosted RED
   `46093489869`) → `ea28b29` (contracts) → `eb052b2` (analyzer-clean, hosted GREEN `46094276971`
   inside a fully green Build `46094276974`).
3. ~~Get the scoped independent review back, then start B1-S~~ — the review landed (ACCEPT WITH
   NOTES, local read-only reviewer) and its two blocking notes are committed and green at `fcd456c`, so
   the review-in-flight push freeze is lifted. **Current exact next action: land Task B1-S** from
   `docs/superpowers/plans/2026-11-25-multi-source-subtitles.md` — Swift contracts and codec against
   the same frozen `Tests/fixtures/migration/catalog-v1.json`, `Tests/live-foundation/{main.swift,run.sh}`
   created from scratch, one added step in `ci.yml`'s `macos-typecheck` job — with the plan's hosted
   **RED before** implementation (that run is the first time any Swift test executes on a runner, so
   there is no prior baseline to compare against) and hosted **GREEN after**, on the same branch. B1-S
   must not touch a Dart, webOS or existing Swift app file, must not wire any consumer, and must not
   read or rewrite `UserDefaults`/Application Support: the migration trigger and disk I/O are B4-S.
   Then B1-J, then the item-3 deferred hardening.
4. Keep `EXECUTION_LOG.md` appends serialized, and re-check `git ls-remote` immediately before writing
   the tail: in this slice the engineer's `7124c28` landed while the project manager was composing an
   overlapping section, and the duplicate draft was discarded rather than committed.
5. Do not report or tag anything as release-ready: `INTERNAL-ONLY-*` labels, the absent
   `RELEASE_PRODUCTION_READY=true`, the four skipped macOS release steps and the skipped
   `Live API verification` all still close publication at `eb052b2`, and green CI is build-time
   evidence only.
6. Superseded instructions that used to be here: extend the review to `88bc7ea..2a244aa` (done); and
   the claim that promoting the discovered merged-manifest path into the explicit candidate list was
   the *wrong* framing. Landed H1 does both the path promotion **and** the narrowed fallback plus the
   `$APP_ID` identity token, which is strictly better than either alone — the earlier sentence was
   written before anyone knew the fourth candidate would be a legitimate explicit entry.
7. **Current exact next action (supersedes the "land Task B1-S" sentence in item 3, which is done through
   implementation but not through green evidence):** commit the corrective slice in the working tree —
   `Sources/Core/LiveTVCatalogCodec.swift`, `Tests/live-foundation/main.swift`,
   `Tests/webos/live_contracts.test.js`, `webos_app/app/js/playlist_contracts.js` and the three ledger/plan
   documents — as one focused commit, push once (item 3's `cancel-in-progress` lesson), then read the CI run
   at that head for `live foundation OK` and `# fail 0` and record the numbers here. Only after that: B2,
   then the deferred provenance/test hardening residuals, then B3 cross-port agreement — where the Dart
   `DateTime.parse` leniency documented in plan item 11 is closed against the same frozen fixture.
8. **Item 7's gate is satisfied; this supersedes it.** The head `4c98e97` is hosted green: CI `46106921574`
   all jobs `success`, webOS job `140861641671` prints `# tests 30 / # pass 30 / # fail 0`, macOS job
   `140861641921` retains `typecheck OK (46 files)` + `assertions: 227 (floor 150)` + `live foundation OK`,
   Flutter job `140861641881` prints `No issues found!` and `🎉 135 tests passed, 1 skipped.`, Quality
   `46106921571` passes six jobs including `Ran 15 tests … OK` / `10 retained files verified` in the
   Required NOTICE files job. **B1-J is therefore hosted-verified as a contract** (first time the module's
   assertions ever executed on a runner) and the provenance hardening slice is hosted-verified. Device and OS
   acceptance remain NOT VERIFIED, so nothing about release protection changed. **Current exact next action:
   Task B2-D** — the Dart M3U parser, `stableKeyHash` and source registry over
   `Tests/fixtures/multi-source/*.m3u*`, following the corrected task map in
   `docs/reports/PENDING_WORK_COMPLETION_PLAN.md` §13; B2 must not carry the Dart date-reading tightening,
   which belongs to B3.

9. **Item 8's next action is done; this supersedes it.** Task B2-D is **hosted-verified for the Dart port** at
   `09f826c7dd3ee75b63d5de4f68f201e6a8f75b7e`: CI `46108921477` job `140867853277` prints
   `No issues found! (ran in 16.4s)` and `🎉 159 tests passed, 1 skipped.` (was 135 before B2-D), Quality
   `46108921454` six jobs `success`, `Build all platforms` `46108921457` eight jobs `success` — including
   `Windows compatibility package (Skia)`, which closes §14.2's open build note — and the macOS job
   `140867853323` still prints `assertions: 227 (floor 150)` / `live foundation OK`. The intermediate head
   `0186c62` is a recorded fact worth keeping: it failed on six
   `prefer_interpolation_to_compose_strings` **infos** in `flutter analyze`, so `flutter test` never ran and
   produced no assertion evidence. Repository consequence: treat `flutter analyze` as fatal-on-info and never
   buy green with `--no-fatal-infos` or an `analysis_options` exclusion.

   Task B2-S is **implemented and pushed as `e2400e3cdc58132e9cf139681ee210282b5ad540`, hosted outcome NOT YET
   READ** (local builds/tests are forbidden by policy, so the Swift mirror has no runtime evidence until the
   macOS job log is read). It adds `Sources/Core/LivePlaylistParser.swift`, moves the unchanged display-name
   rule into `Sources/Core/LiveTVM3UText.swift`, and extends `Tests/live-foundation/run.sh`'s compile list.
   **Current exact next action:** read CI `…?head_sha=e2400e3…` — specifically the `macOS arm64 typecheck` job
   log for `typecheck OK (48 files)`, the new `assertions:` count over the 227 baseline, and the three printed
   `golden stableKeyHash` digests; then append that evidence to `EXECUTION_LOG.md` and start **B2-J**
   (`webos_app/app/js/playlist_parser.js` + `Tests/webos/playlist_parser.test.js`, ES2017 syntax ceiling),
   pinning the golden literals the Swift job printed. Device/OS acceptance is still NOT VERIFIED for every
   port, `streamSecretRef` still has no verified secret store, no Phase B library is consumed by a Live TV
   screen yet (that is B4), and production release stays blocked.

10. **Item 9's next action is done; this supersedes it.** Task B2-S is **hosted-verified for the Swift port**
    at `e2400e3cdc58132e9cf139681ee210282b5ad540`, read from CI `46109951234` job `140871026873`
    (`macOS arm64 typecheck`): `typecheck OK (48 files)`, `assertions: 348` /
    `==> live foundation assertions: 348 (floor 150)` / `live foundation OK`, i.e. **121** new contract checks
    over the `227` baseline with none removed. The three runner-printed golden vectors are now the literals
    B2-J and B3 must pin: `811c9dc59e3779b985ebca6bc2b2ae35` for `""`, `981a29df6c39c1531339e5c1aef7688f`
    for `"playlist:valid"`, `e724bb8086a3208c85ff01962c8b8030` for `"پرس"`. The empty-input vector is the
    structural one — it reveals the four FNV-1a seeds, which is why three ports can be pinned rather than
    trusted. Same head: `Flutter analyze and tests`, `webOS static …`, `Version and canonical metadata` and all
    six Quality jobs `success`; in `Build all platforms` the macOS, webOS IPK and `windows / Dart analyze`
    jobs `success`, while `android / Android/TV universal APK + AAB` and `windows / Windows release build` were
    still `in_progress` at reading time and are **not** claimed.
    **Current exact next action:** **B2-J** — add `webos_app/app/js/playlist_parser.js` plus
    `Tests/webos/playlist_parser.test.js`, plain ES2017 only (`var`, function expressions, no arrow functions,
    template literals, `let`/`const`, optional chaining or nullish coalescing, because the syntax ceiling is
    enforced by a text scan of the file, not by `node --check`), no `new URL()` (it normalizes dot-segments,
    default ports and percent-encoding, which would diverge from Dart `Uri.tryParse` and Swift
    `URLComponents`), manual authority split with the userinfo boundary at the **last** `@`, same five ceilings
    and issue codes, pinning the three golden literals above and the same fixture verdicts as the Dart and
    Swift suites.

11. **Item 10's next action is done; this supersedes it.** Task B2-J is **hosted-verified for the webOS port**.
    Remote head `3001cfa2029dbd02336a8aa82f00840b66a79e22` on `ci/github-first-foundation`, worktree clean;
    commits `de61b5a6304b0e3d5b77174e03b6ff605294f983` (the ES2017 parser/registry port plus
    `Tests/webos/playlist_parser.test.js`, 40 blocks) and `3001cfa` (review correction). CI `46112735700`:
    `webOS static …` `140879671978` → `# tests 70 / # pass 70 / # fail 0 / # cancelled 0 / # skipped 0` (up from
    `30` at `46d74e5` job `140872896571`, with no workflow edit, because the step discovers a directory);
    `macOS arm64 typecheck` `140879672087` → `typecheck OK (48 files)` and `assertions: 348 (floor 150)`;
    `Flutter analyze and tests` `140879672103` → `No issues found! (ran in 12.5s)` and
    `🎉 159 tests passed, 1 skipped.`; `Version and canonical metadata` `140879671862` →
    `ok: CCloud 2.0.0 (build 22)`. Quality `46112735678` → six jobs `success`; `Live API verification`
    `skipped`. The port pins the three runner-printed golden digests, so Dart, Swift and ES2017 now agree by
    execution. **B2-D, B2-S and B2-J are therefore hosted-verified *libraries* — not verified features:** nothing
    in the shipping apps parses a playlist with them until B4.
    Two process facts are recorded in `EXECUTION_LOG.md` rather than dropped: the read-only independent review
    (team `Code Reviewer` still unreachable, `team_delegate` → `COLLABORATION_MCP_TEAM_LEADER_REQUIRED`) found a
    real cross-port divergence — a scheme-only base such as `https:` resolved to a host named `null` on webOS
    where Dart refuses — fixed in `3001cfa` with an `authoritylessBase` regression case; and one forbidden local
    `node --check` was run on the owner's Mac during iteration (violation count `1`, no claim depends on it, the
    hosted sweep in `140879671978` is the evidence). §16.3's two unread build jobs are now green:
    `android / Android/TV universal APK + AAB` and `windows / Windows release build` are `completed success` in
    runs `46109944427` (`e2400e3`) and `46110554692` (`46d74e5`, 8/8 jobs); run `46112735764` (`3001cfa`) was
    still pending when this item was written and is not claimed.
    **Current exact next action:** **Task B3-D** — plan `:1441-1543`. Create
    `flutter_app/lib/core/channel_identity.dart`, `flutter_app/lib/core/unified_catalog.dart`,
    `flutter_app/lib/core/builtin_catalog_adapter.dart` and `flutter_app/test/channel_identity_test.dart` over
    B1-D's state shape and B2-D's members/sources: candidate scoring `95/90/85/75/70/50` with namespace-qualified
    provider-ID equality, `ambiguous` below 85 or on conflicting provider IDs/countries, the five
    `ChannelIdentityError.*` codes thrown as `ArgumentError` before any mutation, `buildUnifiedChannels`
    excluding disabled playlists while retaining disabled source records, and `registerBuiltInChannels` returning
    exactly the Famelack rows supplied (never an iptv-org-only row). Hosted RED first (`flutter test
    test/channel_identity_test.dart -r expanded`), then GREEN via push to `ci/github-first-foundation`; no local
    `flutter` invocation. Phase B's documented debt — the `LiveTVCatalogCodec` null-key omission,
    `ChannelMember.ordinal` position, and the Dart `DateTime.parse` leniency — closes in the B3 slices. Device and
    OS acceptance remain NOT VERIFIED for every port, `streamSecretRef` has no verified secret store, and
    production release stays blocked.

12. **Item 11's next action is done; this supersedes it.** Task B3-D is **hosted-verified for the Dart port**.
    Remote head `34efcc78859da1178b17d00714e5696749402c7e` on `ci/github-first-foundation` (verified with
    `git ls-remote`), worktree clean. Commits: `985dea1` (the 33-case `channel_identity_test.dart`, hosted RED),
    `136a580` (the three libraries, hosted RED for one test-side mismatch), `34efcc7` (contract correction on the
    test side only, hosted GREEN).
    Hosted evidence at `34efcc7`: CI `46116709289` — `Flutter analyze and tests` `140892069057` →
    `No issues found! (ran in 13.0s)` and `🎉 192 tests passed, 1 skipped.` (up from `159` at `3001cfa`, no gate
    touched); `Version and canonical metadata` `140892069071`, `macOS arm64 typecheck` `140892068871`,
    `webOS static JS/JSON/service validation` `140892069044` all `success`, `Live API verification` `skipped`.
    Quality `46116709393` success. Build all platforms `46116709333` is green on all eight jobs
    (`140892068940`, `140892069093`, `140892069098`, `140892069139`, `140892069172`, `140893523490`,
    `140893523510`, `140893523544`).
    Two substantive findings, both ledgered in `EXECUTION_LOG.md`: the RED at `136a580` came from my own test
    attributing `(720p)` noise-stripping to the identity layer when the repository owns that rule in the parser
    (`m3uDisplayName`, `flutter_app/lib/core/live_catalog.dart:109`/`:148`) — the fix corrected the test and
    pinned the seam in both directions instead of relaxing the implementation; and a known B4 gap is that
    built-in Famelack rows enter through `LiveTvChannel.name` and bypass `m3uDisplayName`, so a provider row
    carrying its own quality suffix yields no merge candidate (under-suggests only; candidates never decide
    identity). Validation order in `associateChannels` is now fewerThanTwo → duplicateMember → unknownMember →
    unknownPreferredLogicalChannel → memberAssociatedElsewhere.
    **Still hosted-verified as *libraries* only:** no device or OS shell has executed any port, no shipping
    screen consumes B3 (B4 is the first consumer), and the Swift B3-S and JavaScript B3-J mirrors do not exist
    yet, so the scoring table, the five error codes and the two identity recipes are today enforced on one port.
    **Current exact next action:** **Task B3-S** — plan `:1544-1613`. Create
    `Sources/Core/LiveTVChannelIdentity.swift`, `Sources/Core/UnifiedLiveCatalog.swift`,
    `Sources/Core/BuiltInLiveCatalogAdapter.swift`; add the assertions to `Tests/live-foundation/main.swift` and
    the three files to the explicit `xcrun swiftc` list in `Tests/live-foundation/run.sh` (the harness compiles a
    named list, so an unwired file cannot be reached). Evidence to quote from the runner: `typecheck OK (<n> files)`,
    a new `assertions: <n>` (baseline `348`, floor `150`) and `live foundation OK`. Then **B3-J** — plan
    `:1614-1646`, with the test file at `Tests/webos/channel_identity.test.js` rather than the plan's
    `webos_app/test/`, because the hosted step runs `node --test Tests/webos/`; baseline there is `# tests 70`.
    Note for the owner: `team_delegate` still refuses with `COLLABORATION_MCP_TEAM_LEADER_REQUIRED`, so these
    slices are executed by the project manager directly, and any review in this session is the §3 read-only
    independent review — not a review by the team Code Reviewer. Device and OS acceptance remain NOT VERIFIED,
    `streamSecretRef` has no verified secret store, and production release stays blocked.

## Dated addendum — 2026-11-28 (supersedes the "Current exact next action" paragraph above, which stops at B3-S)

The checkpoint above was written when B3-S was the next action and is left untouched as history. What has since
closed, all on `ci/github-first-foundation` and all hosted-verified:

- **B3-S** — `Sources/Core/LiveTVChannelIdentity.swift`, `UnifiedLiveCatalog.swift`,
  `BuiltInLiveCatalogAdapter.swift` wired into the explicit `run.sh` compile list; hosted green.
- **B3-J** — `webos_app/app/js/channel_identity.js`, `unified_catalog.js`, `builtin_catalog_adapter.js` plus
  `Tests/webos/channel_identity.test.js` (61 tests); the two REDs at `0415769` were fixed by correcting the
  implementation and the test seam, never by relaxing an assertion.
- **B4-1** — `seedSingletonChannels` on all three ports, so the first playlist merge no longer dies with
  `unknownPreferredLogicalChannel` (the map is keyed by member id and nothing used to seed it). Hosted at
  `45bcf65`: CI `46125210421`, webOS `# tests 137 / # pass 137 / # fail 0`, Swift
  `==> live foundation assertions: 432 (floor 420)` + `live foundation OK`, Dart `🎉 197 tests passed, 1 skipped`;
  Quality `46125210414` success; Build all platforms `46125210425` success on all eight jobs.
  `Tests/live-foundation/run.sh` floor is now 432, read off the runner's log.

**Working tree at the time of this addendum** (uncommitted, therefore NOT hosted-verified): B4-2 for webOS —
`webos_app/app/js/live_catalog_store.js` (a fail-closed seam: a load never writes, an unreadable document is
reported rather than cleared, a save re-reads to prove the write), `Tests/webos/live_catalog_store.test.js`
(14 top-level tests), and six `<script>` tags in `webos_app/app/index.html` in dependency order. Validation for
that slice is static reading only, because this machine executes nothing for the project.

**Exact next action, in order.** (1) Commit and push B4-2 — a docs/ledger commit for the ratchet plus the B4-1
entry, then the webOS slice — then read the hosted result at the new head and expect webOS `# tests 151`
(137 committed top-level `test()` calls plus 14 new ones; that arithmetic matched the hosted count exactly at
`45bcf65`, which is why it is usable as a prediction here) with
`# fail 0`, Swift `assertions: 432 (floor 432)`, Dart `197 tests passed, 1 skipped`. (2) **B4-2S**: a Swift
`LiveCatalogStore` over Application Support/`CCloudMac/live_catalog.json` following the `Stores.swift:30-52`
convention, added to the explicit file list in `Tests/live-foundation/run.sh:49-59` with harness checks for the
same three rules. (3) **B4-2D**: the Dart mirror over SharedPreferences `ccloud.liveCatalog`, wired through
`startup_bootstrap.dart`'s composition root. (4) **B4-3**: the live-path swap at `webos_app/app/js/api.js:308-323`
/ `screens/live.js:74-84` (and the Swift/Dart equivalents), re-testing the §18.5 built-in-row fold gap. Nothing
before step (4) changes user-visible behaviour.

**Standing limits, restated because they bind every step above:** GitHub-hosted runners only, so local runtime is
NOT VERIFIED by design; `team_delegate` still returns `COLLABORATION_MCP_TEAM_LEADER_REQUIRED` for the current
roster, so this session's reviews are the directive-§3 read-only project-manager reviews and not the Code
Reviewer member's; no device, emulator, TV console, Windows shell or Mac GUI acceptance exists for any Phase B
or B4 code; production release remains **BLOCKED**, and no gate has been weakened to obtain green.

## 2026-11-28 (project manager) — checkpoint refresh at `0ab9e44`: B4-2 hosted-green on three ports

**State at this addendum.** Local `HEAD` and `git ls-remote origin refs/heads/ci/github-first-foundation` both
`0ab9e44c1a5af20eb120a8d87f56c201fbc9789b`; `main` untouched at `6dfd925`. Canonical identity still CCloud
`2.0.0` / global build `22`; the `2.1.0`+23 decision remains the owner's. Commit order continues: `597b4db` →
`df8aa20` → `45bcf65` (**B4-1** seeded logical-id map, hosted-green on three ports) → `f82acc6` → `f314f3a`
(B1/B2 review ledger) → `dba8b97` → `39846d4` (**B4-2** webOS seam, hosted RED) → `c298648` (test-boot fix) →
`61fcf2b` (**B4-2S** Swift seam) → `e620890` (webOS raw-presence fix) → `9f3ad2c` (**B4-2D** Dart seam, one
hosted RED) → `0ab9e44` (the Dart usability-test fix) → the batch that carries this addendum
(`EXECUTION_LOG.md`, `PENDING_WORK_COMPLETION_PLAN.md` §22, this file, and `Tests/live-foundation/run.sh`
`MIN_ASSERTIONS` 432 → 471).

**Hosted evidence at `0ab9e44`.** CI `46148035283` `success`, Quality `46148035339` `success`, jobs: Flutter
`140988277072` `🎉 216 tests passed, 1 skipped`; webOS `140988276725` `# tests 154 / # pass 154 / # fail 0 /
# skipped 0` on `node: v20.20.2`; macOS `140988276618` `typecheck OK (52 files)` +
`==> live foundation assertions: 471 (floor 432)` + `live foundation OK`; `Live API verification` skipped as
always. All three counts were predicted from source before the push and matched after it, which is the property
that makes the next run checkable: the batch containing this addendum must print `(floor 471)` and keep
`# tests 154` / `216 tests passed`. `Build all platforms 46148035317` was still `in_progress` at write time;
build workflows do not carry `cancel-in-progress`, so the push below could not have destroyed it, and its
conclusion belongs to the next entry rather than to this one.

**Correction to the standing-limits paragraph above.** It says `team_delegate` still returns
`COLLABORATION_MCP_TEAM_LEADER_REQUIRED`; that was true in the turns that wrote it and is no longer current. The
owner-supplied roster ids are now accepted, so member delegation is available again — but availability is not
the same as coverage, and at this checkpoint no member has reviewed the B4-1/B4-2 range: the B4-3 research
assignment came back with "The delegated Agent could not complete this task", and the reviewer verdicts that did
arrive cover the older legal/CI-hardening range through `cbc48ee`, not B4. Until a member review lands for
`45bcf65..HEAD`, every assessment in these ledgers is the project manager's own read-only review and must be
labelled that way, per directive §3.

**Exact next action, in order.** (1) Push this batch, read the resulting CI run, and confirm the ratchet line
`(floor 471)`. (2) Request a scoped member Code Reviewer review of `45bcf65..HEAD` (the B4-1 + B4-2 range) with
the exact files, baseline, diff and the hosted numbers above. (3) Inventory B4-3 from source before touching it:
`webos_app/app/js/api.js:308-344` + `screens/live.js:45-90`,
`Sources/UI/Live/LiveTVView.swift:74-92` via `LiveTVCatalog.swift:37-75` + `LiveTVM3UClient.swift:41-48,136-157`,
`flutter_app/lib/screens/live_screen.dart:275-299` via `live_catalog.dart:315-364`. (4) Only then plan the
live-path swap, keeping every existing fetch/fallback/geo-block/attribution behaviour intact, and re-test the
§18.5 built-in-row fold gap once `m3uDisplayName` is really on that path. Nothing in steps (1)–(2) changes
user-visible behaviour; step (4) is the first place in the plan where Live TV can regress.

**Still binding:** GitHub-hosted runners only, so local runtime is NOT VERIFIED by design; no device, emulator,
TV console, Windows shell or Mac GUI acceptance exists for any Phase B or B4 code; the three persistence seams
still have no production caller; release remains **BLOCKED** and no gate has been weakened to obtain green.

## 2026-11-28 (project manager) — checkpoint refresh at `0baf9bf`: B4 reviewed by the member reviewer, all six runs green

**This section replaces the "current" state lines of every section above it.** The historical text above is left as
written, per the append-only rule; only the pointers move.

**State.** Branch `ci/github-first-foundation`, local `HEAD` = remote = `0baf9bf72d2be6295c0ccd3233f1d2a73795d22e`,
worktree clean (`git status --porcelain` empty), `main` untouched at `6dfd925095b0090b623443f396388fd4d552db63`.
Canonical identity still `2.0.0` / global build `22`.

**Hosted evidence at this head, re-read from runner logs in this turn.** CI `46149018277` completed success at
attempt 1: `typecheck OK (52 files)` then `==> live foundation assertions: 471 (floor 471)` then
`live foundation OK` (job `140991256556`); `# tests 154 / # pass 154 / # fail 0 / # cancelled 0 / # skipped 0 /
# todo 0` on `node: v20.20.2` (job `140991257085`); `🎉 216 tests passed, 1 skipped.` (job `140991256835`);
`Live API verification` skipped by design. Quality `46149018257` completed success. Build all platforms
`46149018242` completed success with all **eight** jobs green (macOS `140991508419`, Android/TV `140991508662`,
webOS IPK `140991508704`, Windows Dart analyze `140991508638`, Windows release `140991508766`, Windows installer
install+smoke `140993156251`, Windows compatibility Skia `140993156262`, Windows runtime smoke `140993156267`).
Build all platforms `46148035317` at `0ab9e44` also completed success on the same eight jobs, which closes the
"still in progress" caveat the previous section left open. The `MIN_ASSERTIONS` ratchet is therefore proven
executed, not merely written.

**Review state.** The Code Reviewer delivered the missing independent verdict for `df8aa20..0baf9bf`:
**ACCEPT WITH NOTES**, twelve commits / twenty files / `+2612/−8`, five claims confirmed from committed blobs, no
blocking finding, B4-3 explicitly cleared to start. Notes F1–F7 are recorded in `EXECUTION_LOG.md`; F1 (Dart
`clear()` asking the plugin cache instead of the store, `live_catalog_store.dart:156`) and F2 (the untested and
unreported "platform said yes but wrote nothing" path at `:141`) are mandatory inside B4-3, F3 constrains wording
(a non-falsifiable defensive branch is uncovered, not covered), and F6 constrains design (no port may assume
another port's stored document is readable — Dart's physical key is `flutter.ccloud.liveCatalog`).

**Inventory state.** The B4-3 read-only inventory now exists, produced by the Full-stack Engineer because both
Researcher assignments returned "The delegated Agent could not complete this task." It maps the three live paths,
names the only three legal store-read points, states seventeen invariants with their creating lines, and proposes
S0 → S1 → S2 → S3. Two of its own references are wrong and were corrected before planning on them: there is no
`Tests/webos/run.sh` (the webOS gate is `node --test Tests/webos/` at `.github/workflows/ci.yml:178` with a printed
TAP summary and no numeric floor) and the live-foundation floor at this head is 471 at line 46, not 432 at line 59.
The delivered message is truncated mid-sentence, so S3's evidence list, its §6 inference labels and its gating
switch section do not exist yet.

**Three decisions now belong to the owner** and gate S0, not S1: default-off versus default-on for the
user-playlist path; whether any in-app attribution/notices surface is created at all (none exists on any port, and
adding one touches the distribution gates); whether `flutter_secure_storage` and `file_picker` may be added, which
is also what decides whether `streamSecretRef` can ever resolve.

**Exact next action, in order.** (1) Implement B4-3 S1: three pure composer files, no call site, each proving an
empty or absent stored state leaves the row list unchanged, with F1 closed and the two F2 doubles added, the new
webOS file registered in `app/index.html`, and the ceiling scan widened to every `app/js/*.js`. (2) Run the hosted
verification, read the logs, and get a scoped review. (3) Only then S2 read-through wiring at
`api.js:314`, `LiveTVCatalog.swift:59-61`, `live_catalog.dart:320`. (4) §18.5's built-in-row fold asymmetry stays
open and must be measured diagnostically, not silently normalised, because folding in the composer would invent
identity evidence.

**Still binding:** GitHub-hosted runners only, so local runtime is NOT VERIFIED by design; no device, emulator,
TV console, Windows shell or Mac GUI acceptance exists for any Phase B or B4 code; the three persistence seams
still have no production caller, so no user-visible Live TV behaviour has changed; release remains **BLOCKED** and
no gate has been weakened to obtain green.

## 2026-11-29 (full-stack engineer) — checkpoint refresh at `2449c4f`: overnight task #54 lands the S3 shared catalog ceiling on all three ports

**This section replaces the "current" state lines of every section above it.** The historical text above is left as
written, per the append-only rule; only the pointers move.

**State.** Branch `ci/github-first-foundation`, local `HEAD` = `2449c4f` (code commit), worktree carries the three
ledger files whose docs-only commit supersedes the head value the moment it is created; `main` untouched.
Canonical identity still `2.0.0` / global build `22`; no release tag, no open pull request; no push yet.

**Authorization shape of this slice.** The overnight mission (§1) again suspended the GitHub-only build ban for
this session only; local suites ran under "tested locally only" and hosted runners remain the acceptance record.
§8's falsifiability protocol stayed binding: every new assertion was observed RED by a named mutation first, with
literal failure text in plan-ledger §30.5. §1's closures (no signing, notarization, publication, deployment,
version/tag change) stayed binding, and the multi-source default flip stays approved-and-pending and untouched.

**Completed since the last refresh (`c798b59`):** overnight task #54 — the S3 bounded catalog read/write contract
on all three ports in one commit (`2449c4f`): shared fixture `Tests/fixtures/live-composer/store_limits.json`
(`liveCatalogMaxDocumentBytes: 524288`), write gate in `save` after encode before any write (`refused`, bytes
untouched), read gate in `load` before decode (`corrupt`, bytes untouched), one number and one fixed diagnostic
per unit on Dart (`live_catalog_store.dart:97/:104/:137/:192`), webOS (`live_catalog_store.js:52/:58/:171/:205`,
with a pure-ES2017 UTF-8 byte counter at :69), and Swift (`LiveCatalogStore.swift:71/:77/:127/:157`); the D1
unverified-save/clear restructure on the Dart port with its disclosure test; the wrapper's fixed Persian
oversized sentence selected constant-to-constant (`live_multi_source.dart:51/:175`); `MIN_ASSERTIONS` rose
765 → 796 from the runner's own local count with dated provenance at `run.sh:66`.

**Current task.** Task #54's hosted verification is the only remaining item: push `2449c4f` plus the docs-only
ledger commit, then wait for Quality / CI / Build all platforms (cancel-in-progress means one serialized push).
Nothing is held locally; no device or runtime acceptance exists for anything in this slice.

**CI workflow ids/results at this head.** None yet — no hosted run has seen `2449c4f`. The previous head's
results (Quality `46215178240`, CI `46215178370`, Build all platforms `46215178224`, all success at `c798b59`)
are the last hosted evidence on record.

**Tests/analysis results.** Local (mission-authorized, session-only): `flutter analyze` → `No issues found!
(ran in 2.8s)`; `flutter test` → `00:15 +271: All tests passed!` (265 baseline + 6 new); `node --test
Tests/webos/` → 184 tests / 184 pass / 0 fail; `bash Tests/live-foundation/run.sh` → `assertions: 796 /
==> live foundation assertions: 796 (floor 796) / live foundation OK`. All mutations reverted; the final sweep
ran on the reverted tree. Hosted: pending.

**Open engineering observations.** The pre-existing `main.swift:1833` per-process flake measured further this
slice: ~5 failures in ~15 processes, always the same check, never reproducible on demand, probe never caught a
failing process; not weakened, not skipped (plan-ledger §30.6). The production `channelsLoader == null` branch
remains exercised only by reading and the app's own runs; the decode stays synchronous, uncapped and un-memoized
(§28.5's F-d contract, owner product decisions); §18.5's built-in-row fold asymmetry stays open.


## How to resume after an interruption

- `cd /Users/roham/Documents/CCloudMac && git status --short && git log --oneline -8`
- `git ls-remote origin ci/github-first-foundation`
- `gh api "repos/iR0ham/CCloud/actions/runs?head_sha=<SHA>&per_page=10" --jq '.workflow_runs[] | "\(.id)|\(.name)|\(.status)|\(.conclusion // "-")"'`
  (use `.id`; `.databaseId` returns null on this API version)
- Job logs need `--allow-escape-sequences` plus ANSI stripping:
  `gh api repos/iR0ham/CCloud/actions/jobs/<job>/logs --allow-escape-sequences | sed -r 's/\x1b\[[0-9;]*[A-Za-z]//g'`
- Constraints that still apply: GitHub-hosted execution only; never weaken a quality, legal or
  distribution gate to obtain green; never invent legal documents, source archives, signing
  evidence, device acceptance, or EPG data; never force-push; never develop on `main`; keep
  `EXECUTION_LOG.md` append-only; serialize ledger appends because members share this checkout;
  replies to the owner are in Persian.

## 2026-11-29 (full-stack engineer) — addendum to the `2449c4f` refresh: the three runs settled green

Quality `46221183473` success; CI `46221183561` success (Flutter `141216019047`: `No issues found!` + `270 tests
passed, 1 skipped` = 271 total, matching local; webOS `141216019134`: 184/184/0; macOS `141216019086`:
`typecheck OK (53 files)` + `assertions: 796 (floor 796)` — hosted measured the local 796 exactly, so the floor
stands); Build all platforms `46221183542` success (all eight jobs, Windows installer install + launch smoke OK).
The "CI workflow ids/results: none yet" line of the refresh above is superseded by this addendum. Remote head =
`a0c27ae`, confirmed by `git ls-remote`. The `:1833` flake did not appear in the hosted macOS job. Runtime on any
device remains NOT VERIFIED; verdict unchanged: DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.

## 2026-11-29 (project manager, leader-implemented) — checkpoint refresh at `8a4e289`: the mission §3 toggle ruling lands

**This section replaces the "current" state lines of every section above it.** Text above stays as written; only
the pointers move.

**State.** Branch `ci/github-first-foundation`. `git ls-remote origin ci/github-first-foundation` =
`586aa23d7e73991e77b56556b8b4fbf6d5f2ded6` at the moment this slice began, that head's three runs
(`46222133708` Quality / `46222133711` CI / `46222133758` Build all platforms) all completed success, and no run
in flight — which is what made a push safe under `cancel-in-progress: true`. This session's commits: code
`8a4e289` (rebased from `5147632` onto `586aa23`), then the ledger docs commit carrying this section. `main`
untouched; version `2.0.0` / global build `22` unchanged; no tag, no pull request, nothing installed on the
owner's running app.

**Authorization shape.** The mission suspended the local-run ban for this session only, so §31's suites ran in the
Dart VM and are labelled "tested locally only"; hosted runners remain the acceptance record. §24.3 D1's original
default is superseded by the owner's ruling; the §1 closures (no signing, notarization, publication, deployment,
version or tag change) stayed binding throughout.

**Completed since the last refresh (`586aa23`):** overnight task #55 — `ccloud.liveMultiSource` default ON
(`stores.dart:34`), `reset()` restoring the shipped default (`:123`, persisted `:133`), three comment/copy repairs
so no file still describes the off default, a non-destructive-disable sentence in the settings row
(`settings_screen.dart:237`), and three new Flutter cases (`live_channels_pane_test.dart:372`, `:385`, `:410`).
Decision record, sequencing rationale (why the flip followed S3 rather than the mission's raw order), anchor table,
observed-RED table and the four user-visible consequences: plan-ledger §31.

**Current task.** #55's hosted verification: push both commits, then wait for Quality / CI / Build all platforms at
the new head. Then #56 — the scoped independent review must now cover `cd4780f..HEAD` *including* these four files,
because this slice has no member implementation pass: the delegation was refused by the collaboration layer
(`COLLABORATION_MCP_TEAM_LEADER_REQUIRED`) and the mission's fallback clause is why the work continued rather than
stopped. #61 (the `:1833` flake) is still outstanding from the researcher.

**Tests/analysis results.** Local only: `flutter test test/live_channels_pane_test.dart` → `+12 All tests passed`;
`flutter test` → `+274 All tests passed` (271 baseline, which §30.9 now confirms hosted as `270 passed, 1 skipped`,
plus 3 new); `flutter analyze` → the three pre-existing `assets/legal/` warnings and nothing else. Untouched by this
slice, therefore unchanged: webOS `184/184/0`, Swift `assertions: 796 (floor 796)`, `typecheck` — no file in
`Sources/`, `webos_app/`, `Tests/` or `.github/` was modified, and `Tests/fixtures/` is byte-identical.

**Open observations carried forward.** The ceiling's data-policy consequence is now user-visible by default: an
oversized stored catalog discloses «بزرگ‌تر از حد مجاز» on a first-run Iran pane instead of on an opted-in one
(§31.7.2) — an owner decision item, not a defect. The `:1833` per-process flake, the uncapped synchronous decode,
`channelsLoader == null` being exercised only by reading, and §18.5's built-in-row fold asymmetry all remain open
exactly as §30.6/§30.8 recorded them. Runtime on Android, TV, Windows, webOS or Mac is NOT VERIFIED.
Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (project manager, leader-implemented) — checkpoint refresh for the `#60` / `#61` / `§34` slices

**This section replaces the "current" state lines of every section above it.** Text above stays as written; only
the pointers move.

**State.** Remote head `f034bc268a295bdb6f8790bd2ac87099d43cf70c`, all three of its runs completed success (see the
`f034bc2` hosted ledger above). Nothing was in flight when this slice was prepared, which is what made a single
push safe under `cancel-in-progress: true`; on resume, re-run `git ls-remote` and `gh run list` before pushing
anything else. `main` untouched; version `2.0.0` / global build `22` unchanged; no tag, no pull request, nothing
installed on the owner's running app.

**Completed since the last refresh (`f034bc2`).** Three slices, landed as three code commits on
`/private/tmp/ccloud-pm-webos-writes` branched from `f034bc2`, plus this ledger commit:
- **#60**, `14ffb1e` — webOS store writes are proven by read-back; a refused write costs nothing that was
  already stored. Contract, files, nineteen cases, seven observed mutations: plan §32, `EXECUTION_LOG.md` task #60.
- **#61**, `0d938b0` — the `:1833` flake is per-*build* `JSONEncoder` key order; `makeEncoder()` is now `[.sortedKeys]` and the
  harness check compares value and UTF-8 length as well as bytes. `MIN_ASSERTIONS` 796 → 798. Root cause, refuted
  alternatives, blast radius, 50/50 closure probe: plan §33, `EXECUTION_LOG.md` task #61. This section also
  **corrects** §30.6 and the `2449c4f` refresh, which called the flake per-process; those texts stay, the correction
  is dated here.
- **#55 should-fixes (§34)**, `9602901` — the stale "off is the default" header in `live_multi_source_test.dart` and the
  half-true falsifiability claim in `live_multi_source.dart`, both closed against three observed probes. Plan §34.

**Authorization shape.** Unchanged from the previous refresh: the mission suspended the local-run ban for this
session only, so `node --test`, `bash Tests/live-foundation/run.sh`, `flutter test`, `flutter analyze`,
`./scripts/typecheck.sh` all ran here and every figure is "Tested locally only". Closed gates stayed closed: no
signing, notarization, packaging, publication, deployment, version or tag change, no touch of the installed Mac
app. The webOS delegation was refused again (`COLLABORATION_MCP_TEAM_LEADER_REQUIRED`), which is why #60 is
leader-implemented; the review #55 consumed is an independent local review, not the Team Code Reviewer's verdict.

**Current task.** Push the four commits, then watch Quality / CI / Build all platforms at the new head and confirm
the hosted numbers move exactly as predicted: webOS `# tests 203 / # pass 203 / # fail 0`, Swift
`==> live foundation assertions: 798 (floor 798)`, `typecheck OK (53 files)`, Flutter unchanged at
`273 tests passed, 1 skipped`. If the hosted macOS job prints a different assertion count than 798, the floor entry
in `Tests/live-foundation/run.sh` gets a dated correction rather than a silent edit.

**Next after that, in mission priority order.** §26.4's remaining seam, then #57's cross-port wiring (the pane test
seeding item from §34.4 belongs there), then the playlist-manager UI and URL budget; Phase C failover and the
subtitle phases follow only behind verified shared contracts. #56's scoped review must now cover
`c798b59..HEAD`, i.e. S3, the toggle flip and these three slices - the member route keeps being refused per turn,
so the honest fallback remains a read-only local pass, labelled as such.

**Open observations carried forward, unchanged except where noted.** The 512 KiB ceiling's data-policy consequence
(a large stored import is refused by default with a Persian sentence) is an owner decision item, not a defect. The
longer Persian settings subtitle has never been rendered on a device. §18.5's built-in-row fold asymmetry, the
uncapped synchronous decode and the read-only `channelsLoader == null` path remain open as recorded. New from #60:
`player.js`'s per-tick `CC.history.record` now rolls progress back silently on a device that starts refusing
mid-session - by design, because no claim is made to the viewer - and that behaviour is untested on hardware.
Runtime on Android, TV, Windows, webOS or Mac is NOT VERIFIED. Verdict unchanged:
**DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (project manager) — addendum to the `#60` / `#61` / `§34` refresh: all three hosted runs settled green, and every predicted count matched

**What this closes.** The previous section's "Current task" was: push, then confirm webOS `203`, Swift `798`,
`typecheck OK (53 files)` and unchanged Flutter counts. All four happened. Runs at `74d5e17`: Quality
`46226712704`, CI `46226712740`, Build all platforms `46226712695`, all completed **success**, with the job-level
numbers in the `74d5e17` hosted ledger above.

**Consequences for the record.** (1) The `MIN_ASSERTIONS` 798 floor is now hosted-confirmed, so §33's provenance
caveat ("a local measurement, closed by the hosted macOS job") is satisfied rather than still open; the comment in
`Tests/live-foundation/run.sh` is left as written because it correctly describes how the number was chosen.
(2) §32's nineteen webOS cases run on the hosted runner too, so the webOS write-proof contract is hosted-green, not
merely locally green. (3) §33's closure probe is *indication*, and remains labelled that way: the hosted job runs
one compile, so it confirms the floor and cannot measure the per-build distribution - which is why the fix is
structural (canonical ordering) rather than a bet on a favourable seed. (4) The Windows installer install + smoke
proof (`141234445214`) survived this range, which is one of the standing requirements for refactors.

**What is still NOT verified after these greens.** Real webOS quota behaviour, the write-fault toast rendering on
a 1280×720 focus row, `player.js` mid-session refusal behaviour, Android/TV runtime, the longer Persian settings
subtitle on a device, and every release gate (signing, notarization, distribution). Green CI is execution evidence,
not device acceptance, and not release readiness.

**Next action, in order.** (1) Consume the scoped independent review of `c798b59..74d5e17` now running, and land
whatever it establishes as blocking or should-fix in the same worktree (`/private/tmp/ccloud-pm-webos-writes`,
branch `pm/webos-write-guards`) rather than starting new surfaces over an unreviewed contract. (2) Then #57:
cross-port wiring - the §34.4 pane-test seeding, the playlist-manager UI path, the URL budget, §18.5's
built-in-row fold asymmetry, and the uncapped synchronous decode. (3) Keep the ledger commit and any review fixes
in one push so a single hosted round covers both, given `cancel-in-progress: true`. Verdict unchanged:
**DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #62) — the review's F-1 and F-2 landed locally, F-3 recorded

**What came in.** Step (1) of the section above: the independent review of `c798b59..74d5e17` confirmed two
findings and recorded one constraint. Both fixes are in `/private/tmp/ccloud-pm-webos-writes` on
`pm/webos-write-guards`, on top of the ledger commit `e311f7d`, as `1aa6992` (F-1) and `cef4cbe` (F-2) plus the
ledger commit that carries this section. Nothing was pushed, tagged, signed, packaged or installed; no remote
operation was run, and `74d5e17` remains the last pushed, hosted-green head.

**F-1, stated.** The disclosure counted composer issues emitted per withheld *address*
(`live_source_composer.dart:396-404`) and printed the word *channel*, which `sensitive-merged-url` disproves
directly: one address withheld, no row lost. Wording only — the count, the emission, the fixture and the
pane-side guard all stay. The sentence is now frozen byte-for-byte in `test/live_multi_source_test.dart:623`
because both previous call sites derived their expectation from the function that prints it, so the words had no
test at all. See §35.2-§35.5 for the mechanism, the three mutations (M-a, M-b, M-c) and their observed RED text.

**F-2, stated.** `CC.store.set` caught the *throwing* shape of an unserialisable value and not the
`JSON.stringify → undefined` shape, so `setItem`'s WebIDL coercion wrote the literal string `"undefined"` over
the user's stored document while the seam answered `false`: a reported failure that destroyed data, contradicting
its own comment. `if (typeof text !== 'string') return false;` (`util.js:68`) refuses before any write. Both new
cases ran RED against the unguarded seam first (`tests 21 / pass 19 / fail 2`, `+ actual 'undefined'`), then
green. No production caller reaches the input today; the guard is the contract the comment already promised.

**F-3, recorded not implemented.** The catalog seam writes through `CC.store.set` directly, so `CC.writes` never
sees it and `CC.ui.toastWriteFault()` can never describe a catalog refusal. Comment at
`live_catalog_store.js:213-220`; §35.8 states the binding requirement this puts on #57's save action (route
through `persist`/record, or branch on `refused`, or it will toast success over an unproven write).

**Local counts, and only local.** `flutter analyze` → `No issues found!`; `flutter test` → `+276 All tests
passed!` (baseline `+274`); `node --test Tests/webos/` → `tests 205 / pass 205 / fail 0` (baseline `203`);
`bash Tests/live-foundation/run.sh` → `==> live foundation assertions: 798 (floor 798)`; `./scripts/typecheck.sh`
→ `typecheck OK (53 files)` (its pre-existing `LivePlaylistParser.swift:478` warnings are at the baseline head,
in a file this task did not touch); `node --check` clean on the two touched JS files. `flutter_app/assets/legal/`
was staged with `python3 scripts/stage_legal.py android` for the analyze run and deleted after; it is gitignored
and is in no commit.

**What is still NOT verified after this slice.** Everything the previous section listed, unchanged, plus: the
hosted trio has never seen `e311f7d..ledger` (predictions in §35.10: webOS `205`, Flutter `275 passed / 1
skipped`, Swift `798`, `typecheck OK (53 files)`), a real TV's `localStorage` coercion and quota remain untested
on hardware, and the F-2 guard is proven against the suite's storage double rather than against WebKit. **Next
action:** the PM verifies and pushes; given `cancel-in-progress: true`, one push of the whole `e311f7d..ledger`
range gives one hosted round that covers the closure ledger and both remediations. Verdict unchanged:
**DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #64) — `0c8a703` went hosted-green, the two acceptance follow-ups landed, and `af7180f` is the new hosted record

**Where the branch stands.** `ci/github-first-foundation` = `af7180f5cbfafcfda80c4f8200e9d690c8d30597` (re-read
from `git ls-remote`, not inferred), `main` = `6dfd925095b0090b623443f396388fd4d552db63` and untouched. Task #63
pushed `0c8a703` as one fast-forward and the hosted trio came back green with every §35.10 prediction matching
verbatim; task #64 then added `0b31e31` (the two follow-ups) and `af7180f` (the ledger) and pushed that range as
its single authorized push. One further commit, `24d4b74` (§36.8), is **local and unpushed** - the task's push
budget was spent on `af7180f` - so the branch is one commit ahead of the remote and the next action is to push
it with whatever slice follows. No tag, sign, notarize, publish, release or install was performed by either task.

**Hosted ledger at `af7180f`.** Quality `46232610870` **success** (6 jobs, all success: workflow lint, required
NOTICE files, version consistency, secret scan, repository hygiene, dependency vulnerability scan). CI
`46232610871` **success**: `macOS arm64 typecheck` `141251558803` → `typecheck OK (53 files)`, `==> live
foundation assertions: 798 (floor 798)`, `live foundation OK`; `Flutter analyze and tests` `141251558944` →
`No issues found! (ran in 16.1s)` and `🎉 276 tests passed, 1 skipped.` (the skip is
`platform_identity_test.dart`'s macOS-host case, which the Linux runner cannot take); `webOS static JS/JSON/service
validation` `141251558992` → `# tests 205 / # pass 205 / # fail 0 / # skipped 0`; `Version and canonical metadata`
`141251559011` success; `Live API verification` `141251559749` **still `completed/skipped`**. Build all platforms
`46232610925` **success** on all eight jobs: `macOS arm64 build` `141251559413` (22 steps, exactly 4 skipped: 11
Sign and notarize with Developer ID, 13 Remove temporary signing keychain, 15 Hosted UI smoke and snapshots, 16
Upload UI evidence), `webOS IPK` `141251559555`, `Android/TV universal APK + AAB` `141251559626` (same `276 tests
passed, 1 skipped`, plus `APK/AAB legal assertions passed: 14 files per package`), `windows / Dart analyze`
`141251559931`, `windows / Windows release build` `141251559946`, `windows / Windows installer install + smoke
test` `141253012859`, `windows / Windows runtime smoke test` `141253012895`, `windows / Windows compatibility
package (Skia)` `141253012908`. The standing installer proof survived this refactor, verbatim from the job log:
`Installed to: C:\Program Files\CCloud`, `Add/Remove Programs entry: name=[CCloud 2.0.0 (build 22)]
version=[2.0.0] location=[C:\Program Files\CCloud\]`, `Started ccloud.exe as PID 6944`, `OK: ccloud.exe started,
owns a visible window titled CCloud, and stayed alive.`, `OK: setup.exe installed CCloud and the installed binary
passed the launch smoke test.`; evidence artifact `windows-installer-smoke-evidence`, 634202 bytes, artifact id
`15298821948`.

**What task #64 actually changed, and why it is load-bearing.** Two acceptance follow-ups, no behaviour change:
`live_screen.dart`'s two `_credentialNote` comment blocks now speak of withheld **addresses** instead of channels
and quote no sentence at all (the retired «به این فهرست اضافه نشد» fragment now appears in zero production or test
files), kept line-count-neutral (9 added / 9 deleted) so every `live_screen.dart` line citation in §35 still
lands; and `live_channels_pane_test.dart` gained the missing witness for the `_error` gate on `_credentialNote`
at `live_screen.dart:373` - a seeded decodable document plus a failing reload, with model-layer premise
assertions so the `findsNothing` lines cannot pass vacuously. Falsification was the acceptance gate: mutating
`:373` to `_credentialNote = view.credentialNote;` reddened **only** the new case (`Expected: no matching
candidates`, `Actual: _TextWidgetFinder:<Found 1 widget with text "۱ نشانی … در این فهرست نیست">`,
`live_channels_pane_test.dart line 393`, `+12 -1: Some tests failed.`), and the revert is proven by blob equality
(`git hash-object` = `git rev-parse HEAD:…` = `b6062821309c7b6c3e2ba792b040c5ffef5f5d0a`) followed by green.
Plan §36 carries the whole record, §36.6 reconciles the `EXECUTION_LOG.md` 85-versus-+62 numstat question
(`git show --numstat 0c8a703` is 62; 85 is the four-commit ff range, 62 + `e311f7d`'s 23), and §36.5 maps the
pane-suite anchors that shifted +58.

**Worktree housekeeping.** `/private/tmp/ccloud-pm-toggle` (head `f034bc2`) and `/private/tmp/ccloud-acc-62`
(detached at `0c8a703`) were each proved to hold nothing unpushed - empty `git status --porcelain` and
`git merge-base --is-ancestor` true against `0b31e31` - and then removed with plain `git worktree remove`; neither
needed `--force`, so no untracked file was discarded, and about 238 MB of regenerable `flutter_app/build/` cache
went with them. `git worktree list` now shows exactly the primary checkout at `af7180f` and
`/private/tmp/ccloud-pm-webos-writes`, which holds the two unpushed ledger commits and therefore **fails this
section's own removal test** - `4815366` is not an ancestor of the pushed head - so it stays for the next task to
ff, push and remove. The branches `pm/toggle-default` and `pm/webos-write-guards`
were not deleted, and no other member's work was touched.

**Retracted mid-task (see §36.8).** A read-only D3/B1 probe against the manual-source-reload question ran against
a stale saved tool output and is withdrawn: `multiSourceEnabled` appears nowhere in the repository and in no
commit on any branch, `liveMultiSourceSaveFailure` does not exist, `flutter_app/lib` is `app.dart core main.dart
screens ui` (no `services/`, no `widgets/`, no `live_source_screen.dart`), `live_tv_client.dart` is 157 lines and
requests `/countries/<code>.json` with no query parameters, and `live_source_composer.dart` is 447 lines whose
real credential vocabulary is `LiveComposerIssueCode.secretRefusal = 'secretStorageUnavailable'` (`:64`, emitted
`:399-400`). **D3 therefore remains open with an unknown mechanism** and must be re-derived from those files
directly; nothing in the committed ledger was built on the withdrawn claims (a grep of `EXECUTION_LOG.md` and
every `docs/reports/*.md` for those identifiers returns zero).

**Still NOT VERIFIED, unchanged by this slice.** Any real device, TV or Mac run - CI cannot supply one, and the
Android emulator route is suspended by the GitHub-only mandate. The three skipped macOS steps are *skipped*, not
passed: no hosted UI smoke, no notarized or Developer ID-signed bundle, no production distribution. The subtitle
phases (embedded/external SRT/VTT/ASS, styling, RTL) and the source-prioritization, failover and diagnostics
surfaces of the multi-source mandate remain unimplemented product work, not verification debt. Production release
stays blocked on the standing legal/provenance/signing gates.

**Exact next action.** Push `24d4b74` (a ledger-only fast-forward, `af7180f..24d4b74`) together with the next
slice's commit so the retraction and whatever follows settle in one hosted round - `cancel-in-progress: true`
means one push per round. Then either take B1-S (the Swift/webOS composer-and-registry parity gap, the largest
documented divergence) or re-open D3 from the real tree with the corrected premise above; D3 needs an owner
decision about whether a hand-entered source that does not merge into an existing channel is the intended product
behaviour before any code changes. Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #66) — webOS grew its read-through: the Iranian live list now joins the stored catalog

**Where the branch stands at push time.** `ci/github-first-foundation` was `af7180f5cbfafcfda80c4f8200e9d690c8d30597`
when this task began (re-read with `git ls-remote`, `main` `6dfd925095b0090b623443f396388fd4d552db63`), and the
push carries `24d4b74` + `4815366` + `4fe717c` + `152513f` plus this task's ledger commit as one fast-forward. No
force, no amend, no rebase, no second push, no tag, sign, notarize, publish, release or install, no Android
emulator, and the owner's running app and authenticated session were not touched.

**What this slice is.** Backlog item #57, read path only: `webos_app/app/js/live_multi_source.js` (190 lines) is
the webOS mirror of `live_multi_source.dart`, registered at `index.html:36` and called from
`screens/live.js:95-104` inside the existing success branch. `read({ countryCode, enabled, channels, store,
composer })` returns `{ rows, stage, status, message, credentialRefusals, credentialNote }` with
`stage` ∈ `off | joined | degraded`, a sentence only when degraded, the caller's own array on every path that adds
nothing, and the stored bytes never written or cleared. Two fixed Persian lines reach one non-focusable
`<p class="about-note" id="live-note">` between the search bar and the grid; the catch clears both note fields so
an error view cannot wear a sentence about a list the viewer is not seeing. The flag `liveMultiSource` defaults to
`true` in `store.js:39` and is switchable from the existing `نمایش محتوا` section using the re-read-after-write
idiom. **No write path was added** - `git grep` for `.save(`/`hasStored(` under `app/js/screens` still exits 1.
Non-goals held: no import UI, no catalog save, no success toast for an uncalled save, no Swift wiring, no fixture
case added or edited, no CSS touched, F-3 still a recorded constraint, `live_catalog_store.js` /
`live_source_composer.js` / `util.js` / `Sources/**` / `flutter_app/**` untouched, `MIN_ASSERTIONS` still 798, no
LEDGER entry for `screens/live.js`.

**Falsification, not green.** Thirty-one mutations across six repository files plus one scratch-tree fixture copy,
each applied → suite run → `git restore` → `git hash-object` equal to `git rev-parse HEAD:<path>` → suite re-run
green; §37.4 holds the table with each row's reddened cases and first literal `AssertionError`. Highlights: inserting
`seam.clear()` reddens six cases, letting the wrapper re-raise a throwing read reddens two, rendering a zero refusal
count as a line reddens five, a single code point of drift in one sentence reddens the cross-port copy case, and
shortening the mirrored seam diagnostic reddens both of its pins. The gate was weakened twice - once entirely (`M1`)
and once by dropping only the Iran clause (`M28`) - and both reddened. The nine-case fixture guard was falsified at 8
and at 10 cases in a **scratch tree copy**, so the shared fixture in the repository was never written (it still holds
9 cases and porcelain stayed clean). `M19` and `M27` were additionally re-run against the committed
`language_ceiling.test.js`, which is the CI tripwire that must catch a host API and an unnamed module. Every one of
the new suite's 24 cases is named by at least one mutation, so none of them is decoration.

**LOCAL ONLY, and what the hosted round must print.** `node --test Tests/webos/live_multi_source.test.js` →
`ℹ tests 24 | ℹ pass 24 | ℹ fail 0`; `node --test Tests/webos/` →
`ℹ tests 229 | ℹ pass 229 | ℹ fail 0`; `node --check` over the 26 files of `webos_app/app/js` prints nothing.
Those are supplementary; GitHub-hosted runners are the record. Prediction with arithmetic: webOS
`# tests 205 → # tests 229 / # pass 229 / # fail 0 / # skipped 0` (197 static `test(` sites at `4fe717c`, minus the
one loop head at `live_source_composer.test.js:310`, plus the 9 fixture cases it runs = 205; this slice registers
24 more static non-loop sites), Flutter `🎉 276 tests passed, 1 skipped` and `No issues found!` unchanged, Swift
`==> live foundation assertions: 798 (floor 798)` unchanged, `typecheck OK (53 files)` unchanged, `node --check`
gaining one file with no printed count, `Live API verification` still `completed/skipped`, the macOS build job's 4
standing skipped steps, and the Windows installer job still installing and launching the built `setup.exe`. A
mismatch is a finding, reported verbatim; no code, test, floor or ledger line moves to hide one.

**NOT VERIFIED by this slice, stated rather than smoothed.** The screen glue is proven at source level, not on a
device: how the 68-, 93- and 114-code-point sentences wrap and how tall the note is at 1280×720, whether a
two-line note pushes the grid below the fold on a TV remote, focus traversal with the paragraph present, and
Chromium 68's handling of `hidden` on a `<p>` are all device-only and no screenshot, browser render or emulator run
backs them. The committed harness seals `document`/`localStorage`/`fetch`/`TextEncoder`
(`Tests/webos/store_writes.test.js:60-64`) and its DOM double is `documentElement` plus
`createElement → {classList}` (`:100-112`), which is why the proof is the source-text case that goes red when the
clearing line is deleted (`M20`-`M23`) instead of a bespoke render harness. Separately, the wrapper's
"composer answered with nothing over a non-empty list" guard has no committed input that reaches it - it is
reachable only through a future composer that filters, exactly as in Dart - and the case that labels it says so
instead of pretending to cover it.

**Consequences for the backlog and the next action.** Item #57's read side is now closed on webOS; its write side
- an import/save UI - remains open and is the only way a device can ever hold a stored catalog on this port, which
is why every read-path case in the suite seeds the seam directly. `live_source_composer.js:6`, `:42` and `:72` and
`live_source_composer.test.js:578` now carry stale call-site claims and citations (see §37.6); they sit in a
comment-only area this task was told not to edit, so a follow-up should reword them line-count-neutrally. The
exact next action is the single fast-forward push of `af7180f..<this head>`, then watch Quality, CI and Build to
terminal status and append the literal hosted lines to `EXECUTION_LOG.md`, plan §37 and this file as the next
ledger commit. Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #67) - the task #66 round is closed, and three of its own claims are corrected

`45ad3b2` reached the remote as one fast-forward push and its hosted round came back green: `Quality`
`46238003152`, `CI` `46238003150`, `Build all platforms` `46238003196`, all `completed/success` attempt 1, every
job terminal, and the webOS runner printing `# tests 229 / # pass 229 / # fail 0 / # cancelled 0 / # skipped 0` -
the literal figure §37.8 predicted from `221 − 1 + 9`. That evidence is written up once, in plan §37.10.3, with the
job ids and the printed lines: the Swift floor, the Flutter analyze/test counts, the Android `107.0MB` APK and
`79.2MB` AAB with `APK/AAB legal assertions passed: 14 files per package`, the macOS build's four standing skipped
steps 11/13/15/16, `Live API verification` `completed/skipped`, and the Windows installer proof block
(`Installed to:`, the `Add/Remove Programs entry:`, `Started ccloud.exe as PID 7384`, both `OK:` lines, artifact
`windows-installer-smoke-evidence` at `614599` bytes / id `15299889888`). **No push was made while that Build run
was in flight**, because `cancel-in-progress: true` on this branch would have cancelled it and destroyed the
installer and Android evidence for the head - the run was watched to terminal first, with no local build workload
standing in for it.

Three documentary defects in the pushed §37 are repaired here, and none of them was found by the slice that made
them:

- **`M31` was under-recorded (§37.10.1).** The table cell says one red; the mutation reddened two, because
  injecting `'secretStorageUnavailable'` into the count line also trips `A12`'s no-literal scan - the same lever
  `M6` uses, which means neither row uniquely proves the literal rule. What `M31` does prove alone is that the
  sentence the viewer reads stays the module's own fixed copy with no payload (`A8`). Fresh LOCAL transcript
  (`tests 24 | pass 22 | fail 2`, revert `b80698667e8c` EQUAL, re-run `24 | 24 | 0`), with `M30` beside it at
  `pass 23 | fail 1` as the control. The original row stays and points at the correction.
- **The webOS default-ON was attributed to the owner (§37.10.2) - and no such owner ruling about webOS
  exists.** The owner's 2026-11-29
  ruling (mission §3, "Multi-source toggle - Enabled by default") was implemented by §31 on **Flutter**; the
  2026-11-24 mandate defines scope, not defaults, and neither text names webOS. Reading `liveMultiSource: true` at
  `store.js:39` was the team leader's call in the task #66 brief, marked reversible there and committed as if it
  were a ruling. Six sites carried that claim - `store.js:36-38`,
  `Tests/webos/live_multi_source.test.js:710` and `:721`, plan §37.2 item 2, plan §37.4's `M24` quote, and the
  task #66 entry in `EXECUTION_LOG.md` where the claim originated - and all six are corrected. The test edits are
  *message strings only*: no
  condition, no regex, no case added or removed, so the suite is still 24 here and 229 hosted (both re-measured,
  LOCAL, `24 | 24 | 0` and `229 | 229 | 0`). Reversal stays one line - `store.js:39` → `false` - because `DEFAULTS`
  is the only reader and `reset()` restores from it. **The default now reads as a leader decision awaiting owner
  ratification, and the owner has not been asked.**
- **The head's hosted record is written back** (§37.10.3), including the statement that the delivered `+24`
  superseded the researcher's earlier `+12` estimate for this slice.

One method lesson, recorded because it cost a repair: falsification re-probes must not use `git restore` on a file
that already carries an uncommitted fix of its own. The first `M24` probe restored `store.js` from `HEAD` and
silently discarded the provenance comment repair; it was re-applied and verified (`:39` holds
`liveMultiSource: true`, 225 lines, matching `git show HEAD:…`), and the re-run used a backup copy with a sha1
comparison instead (`7e7785500ed4` EQUAL both directions, then `24 | 24 | 0`).

**Still NOT VERIFIED, unchanged by this entry:** webOS and Android TV device behaviour, the rendered note at
1280×720 and whether it pushes the grid below the fold, real `localStorage` quota, macOS signing, notarization and
UI smoke, and every release gate. Item #57's write side (an import/save UI) remains open, and the four stale
citations in `live_source_composer.js` / `live_source_composer.test.js` of §37.6 remain a comment-only follow-up.
Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #68) - the toggle got three witnesses, and the task #67 snapshot entry is corrected on two counts

Test-only, on `bfbaf4f`. Plan §38 carries the whole round; this section is the checkpoint, and the closure of the
hosted round belongs to the next commit, not to this one.

- **Correction to the entry above, line 78 (append-only: that committed text is untouched).** It counts the
  §37.10.2 provenance repair as "**five committed places** attributed the webOS default-ON to an owner ruling …
  only two assertion *messages* and two comments". Both counts are wrong. §37.10.2 itself enumerates **six** sites -
  `webos_app/app/js/store.js:36-38`, `Tests/webos/live_multi_source.test.js:710`,
  `Tests/webos/live_multi_source.test.js:721`, plan §37.2 item 2, plan §37.4's `M24` row, and the task #66 entry in
  `EXECUTION_LOG.md` - and the production-file part of that repair is **one comment block of three lines**
  (`store.js:36-38`), not two comments; the other two documentary edits were prose in the plan and in this log, not
  source comments. The same entry's "the suite is still 24 here and 229 hosted" was true at `45ad3b2` and is stale
  from this head on: `live_multi_source.test.js` is 24 → 25 cases and `Tests/webos/store_writes.test.js` is
  21 → 22, so the bundle is 231 static-equivalent (§38.1).
- **What was blind and is not any more.** Flutter's settings row had never been mounted by any committed test
  (`git grep -ln pumpWidget bfbaf4f -- flutter_app/test` → one file, and that file does not touch `SettingsScreen`),
  webOS checked the flag's *string* rather than the call that uses it, and nothing executed the persistence leg.
  W1 scrapes the `enabled:` initializer out of the single `CC.liveMultiSource.read(` call and requires it to equal
  `CC.settings.get('liveMultiSource') === true` at an offset inside that argument list; W2 makes
  `store.js:39` / `screens/settings.js:21` / `screens/live.js:97` one named key contract; W3 writes
  `set → raw bytes → relaunch → get` in both directions under the sealed `fakeStorage` double; F1 is
  `flutter_app/test/settings_screen_flag_test.dart` (2 cases, both tap directions). Item 5 also deleted a false
  claim from shipped source: `live_multi_source.js:3-4` cited `Sources/ViewModel/LiveViewModel.swift`, a path that
  has never existed; the header now names the real Dart sibling, the real Swift composer, and the fact that nothing
  calls it in the shipping app. Comment lines only, `A12` re-run green.
- **LOCAL evidence (not the record).** `node --test Tests/webos/` → `ℹ tests 231 | pass 231 | fail 0 | cancelled 0 |
  skipped 0`; per file `25 | 25 | 0` and `22 | 22 | 0`, `language_ceiling` `6 | 6 | 0`; `node --check` over 26
  webOS JS files → 0 failures; `flutter analyze` → `No issues found! (ran in 2.6s)`; `flutter test` →
  `00:06 +279: All tests passed!`. Ten mutations were applied and reverted, each with
  `git hash-object <path>` == `git rev-parse HEAD:<path>` printed (`0182cdd6…`, `7e778550…`, `1c8d63d8…`,
  `ed31c246…`) and a green re-run; the table with predicted-versus-observed reds is §38.8.
- **The prediction this round files rather than smooths.** The brief's committed literal says webOS
  `# tests 229 → 232`; its own delta table (`+0 / +1 / +1`) and the delivered suite both say `+2`, i.e. **231**
  (`223 − 1 + 9`). §38.1 carries the two figures side by side and names the disagreement before the push. Flutter's
  `276 → 278 tests passed, 1 skipped`, the Swift `==> live foundation assertions: 798 (floor 798)` /
  `typecheck OK (53 files)`, and the suite line `24 → 25` are predicted unchanged otherwise. Whatever the runner
  prints goes into §38.10 as a dated correction subsection - the prediction cells above stay as written.
- **One production finding, not silenced.** Mounting `SettingsScreen` needs a `Material` ancestor that only
  `ui/shell.dart:356/386` supplies, and with one the screen raises ten
  `ListTile background color or ink splashes may be invisible` framework exceptions - rows whose ink is not painted.
  The new test filters that single message narrowly and documents the defect; the UI fix is out of scope for a
  test-only brief and is filed as a follow-up in §38.11.
- **Boundaries held, and what remains NOT VERIFIED.** No production behaviour line moved; no fixture,
  `.github/**`, `Legal/**` or version file was touched; `flutter_app/assets/legal/` was never staged; nothing was
  built, packaged, signed, notarized, installed, rendered or opened on the owner's running app; `main` is
  untouched at `6dfd925095b0090b623443f396388fd4d552db63`; one fast-forward push, no tag or release. Device
  behaviour on webOS and Android TV, the rendered note at 1280×720, real `localStorage` quota, the new screen's
  layout on hardware, the ink-visibility defect itself, macOS signing and UI smoke, and every release gate stay
  **NOT VERIFIED**; W4/W5/W6 stay declined by ruling and Swift `composeLiveRows` stays unwired. Verdict unchanged:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #68 addendum) - the `809ea33` round settled hosted-green, and the webOS total was one below the brief

Checkpoint only; no line of production or test code moved in this section. It closes the promise the entry above
deferred ("the closure of the hosted round belongs to the next commit") and corrects one predicted literal.
`Quality` `46245216751`, `CI` `46245216673`, `Build all platforms` `46245216645` - all `completed/success`,
attempt 1, nineteen terminal jobs.

- **Hosted literals read from runner logs, not inferred.** webOS job `141290740096`: `# tests 231`,
  `# suites 0`, `# pass 231`, `# fail 0`, `# cancelled 0`, `# skipped 0`, with the two new cases named
  (`ok 138 - one settings key is shared by the default, the row that writes it and the screen that reads it`,
  `ok 221 - a stored multi-source off survives a relaunch and beats the default on`). Flutter job `141290739917`:
  `No issues found! (ran in 12.6s)` then `🎉 278 tests passed, 1 skipped.` - the predicted floor held, and the
  skipped case is `platform_identity_test.dart:40`'s `skip: !Platform.isMacOS`, which is why the same suite prints
  `+279` locally. The Swift live-foundation checks, which run inside job `141290740120` (the workflow's
  `macOS arm64 typecheck`): `typecheck OK (53 files)` and
  `==> live foundation assertions: 798 (floor 798)` - byte-identical to the pre-task record, so the comment-only
  repair cost the `798` floor nothing. `Live API verification` `141290741145` is `completed/skipped` as designed;
  the macOS build `141290740693` shows the same four skipped steps 11/13/15/16; Android job `141290740706` still
  produces the
  `107.0MB` APK and `79.2MB` AAB with `APK/AAB legal assertions passed: 14 files per package`; the Windows
  installer proof from job `141292330919` (`Installed to:`, the `Add/Remove Programs entry:`,
  `Started ccloud.exe as PID 1728`, both `OK:` lines, artifact `windows-installer-smoke-evidence` at `717255`
  bytes / id `15303996392`) is intact through the refactors. Full table in plan §38.10.1.
- **One prediction was wrong by one, and it is filed as a correction rather than an edit.** The brief's committed
  `# tests 229 → 232` is unreachable: with `+0 / +1 / +1` and two new cases the arithmetic is `223 − 1 + 9 = 231`.
  §38.1 printed both figures side by side before the push, §38.10.2 records the runner's literal, and the original
  cell is unchanged. `# suites 0` is a runner line no prediction slot existed for; it is recorded, not retrofitted.
  The `24 → 25` per-file figure is **not observable hosted** - the Actions log emits per-test `ok` lines and bundle
  totals, never per-file counts - so §38.10.2 proves the new case ran (`ok 138` exists) and leaves the direct
  measurement labelled LOCAL.
- **Push discipline, and why this addendum is a second push.** The round was one fast-forward push
  (`bfbaf4f..809ea33`), with `git ls-remote` read before and after; `main` stayed
  `6dfd925095b0090b623443f396388fd4d552db63`. Writing the ledger earlier would have meant a second push while
  `cancel-in-progress: true` still had live jobs, which destroys the very evidence being recorded. This commit
  therefore went out only after all three runs reported terminal success.
- **Still NOT VERIFIED after the green round.** Device behaviour on a real webOS TV and on Android TV, the rendered
  settings note at `1280×720`, real `localStorage` quota enforcement, the ink-visibility defect this round
  documented instead of fixing (`SettingsScreen` rows lose their ink under the `Material` ancestor the screen
  needs to mount at all), macOS signing / notarization / UI smoke, and every release gate. The webOS import/save
  write side (item #57) remains open, so W3's persistence leg has no UI path on the TV yet; W4/W5/W6 stay declined
  by ruling and Swift `composeLiveRows` stays unwired by instruction. Verdict unchanged:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #70) - the ink defect stopped being a finding and became a fix, and the filter that hid it is gone

Branch `ci/github-first-foundation`, delegated head `36da9573f2e04326108b201d3d38e5c82056c378`, `main`
`6dfd925095b0090b623443f396388fd4d552db63`, porcelain clean before the edit and holding exactly two modified paths
after it. This round is the repair of the item the entry above listed under «documented instead of fixing»:
`_Section` in `flutter_app/lib/screens/settings_screen.dart` is now the `Material` its rows paint on (`43 15`), and
`flutter_app/test/settings_screen_flag_test.dart` lost the `FlutterError.onError` filter that task #68 had installed to
get past the same reports (`13 30`). Nothing in the #68 slice was redone; its hosted record is this round's starting
state.

- **State of the code.** Two files, one private widget class, seven call sites, zero new test cases. No `.github/**`,
  `Legal/**`, version file or `Tests/fixtures/**` path moved; no Swift, JavaScript or C# file moved; the `798` floor and
  the `512 KiB` ceiling are untouched. The owner's running app was never launched, rebuilt or inspected.
- **Evidence for the fix, in the direction that matters.** With I1 reverted the filter-free file reddens
  `00:00 +0 -2: Some tests failed.` on `Multiple exceptions (10)` and `(15)` with twenty-five ink reports and the opaque
  `DecoratedBox` named in the dump; with I1 applied the same file prints `00:00 +2: All tests passed!` and no report at
  all. The widget-tree probe that established parity (radius `22.0`, ring `ff232736` width `1.0` solid
  `strokeAlign=-1.0`, `elevation=0.0` on both `Material` and `PhysicalShape`, padding `16/14/16/10`, `stretch`) ran in
  `/private/tmp/ccloud-t70-probe`, an isolated `--detach` worktree, and every mutation was reverted with a
  `git hash-object` equality proof before the tree was deleted.
- **LOCAL probes, not the record.** `flutter analyze` → `No issues found! (ran in 1.8s)`; `flutter test` →
  `00:06 +279: All tests passed!`; `node --test Tests/webos/` → `231 | 231 | 0`; `Scripts/typecheck.sh` →
  `typecheck OK (53 files)`. Two environment artifacts are recorded so a later round does not misread them: a
  fresh worktree prints `3 issues found` for the three `assets/legal/` directories that
  `Scripts/stage_legal.py` creates and git does not carry, and a macOS host runs the case the Linux runner skips
  (`test/platform_identity_test.dart:40`, `skip: !Platform.isMacOS`), which is the whole of the `279` versus
  `278 + 1` difference. Swift test count: not run locally, stated as a deviation.
- **Open items this round created or inherited.** The survey of the twelve remaining `context.palette.card` sites (plan
  §39.4) found three genuine same-class victims - `history_screen.dart:141`, `detail_screen.dart:686`,
  `detail_screen.dart:1083`, carrying `IconButton`s at `:191`, `:713`/`:719` and `:1135`/`:1142` - plus
  `settings_screen.dart:539` outside that list, and left all four unchanged for the leader to schedule. §39.5 reports
  that `AppPalette` is never registered as a `ThemeExtension`, so
  `context.palette` answers `AppPalette.dark` even in light mode, and that `AppFocusable`'s own focus ring is painted
  under the child it highlights (reasoned, not measured). §38.12 carries the corrections the acceptance round forced on
  §38, including the timing rule that a `completed` claim requires a terminal API read at the head's `head_sha`.
- **Hosted state.** Predictions for this head are committed in plan §39.1 before the push: `No issues found!`,
  `🎉 278 tests passed, 1 skipped.`, webOS `# tests 231 / # fail 0`, Swift `798 (floor 798)`,
  `typecheck OK (53 files)`, and an intact Windows installer proof. The actual lines are read from the API after the
  runs settle and go to the leader in this round's report; §39.8 is the dated slot they belong in, and filling it is a
  second push that needs authorization.
- **Still NOT VERIFIED.** Rendered pixels of the settings screen on any platform - no device, emulator or screenshot
  was taken, so «the ink is visible now» is a paint-order and framework-assertion conclusion, not visual acceptance;
  light-mode appearance as a whole, since every palette read resolves to the dark tokens; Android TV and webOS
  behaviour; macOS signing / notarization / UI smoke; the Swift floor for this head until the hosted job reports it;
  and every release gate. Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #72) - the §39.4 "four sites left to repair" was wrong, and the round that found it ships tests and ledger instead of a fourth widget edit

Plan §40 carries the argument; this is the checkpoint. Head at assignment `5ff6ceb`, one new test file
(`flutter_app/test/ink_and_focus_ring_contract_test.dart`), three documentation appends, **zero production diff**.

- **What changed about the ink item.** It is closed, not deferred. §39.4 listed four sites that "still carry the defect
  class"; all four host only `IconButton`s, and every `IconButton` splash paints on the button's own `Material`
  (`button_style_button.dart:555` inside `result`, `result` wrapped at `:599-614`). The remaining ink surface in `lib` is
  seven `ListTile`-family sites, five already inside the repaired `_Section` and two (`live_screen.dart:944`,
  `ui/shell.dart:462`) already hosted by their own bottom-sheet `Material`. There is nothing left to repair, so §39.7's
  first open item is withdrawn here.
- **What is genuinely open, and whose it is.** Two things, both owner decisions and neither implementable by a team
  member in this round: the `AppPalette` registration three-way (register `extensions:` / delete the light palette and go
  dark-only / keep and document) now that its severity is a **1.0190:1** text-on-card ratio via `AppAppearance.system`
  rather than a cosmetic mismatch; and the `AppFocusable` focus-ring question, which covers **21 of 47** call sites
  (16 same-radius, 5 square) and is still **reasoned from paint order, NOT pixel-measured**. A WCAG guard is deliberately
  absent from the new file - it would be RED at this head and the no-new-`skip:` rule forbids parking it, so it ships
  with the owner's answer.
- **What the new file is for.** B1 proves the oracle exists (a synthetic opaque box really produces the report, consumed
  via `tester.takeException()`), which is what keeps B2 from being vacuous - the SDK's assert can never fail
  (`list_tile.dart:1148`, `:1176-1177`), so the report stream is the only observable. B2 asserts the repaired settings
  screen raises nothing, with no `FlutterError.onError` filter and no suppression in the file at all. B3 pins the cause
  rather than the pixels: the ring's `AnimatedContainer` decoration must stay `color`-free, and exactly the audited
  21-site allow-list may cover it.
- **Falsification actually performed, not asserted.** Four named mutations, all in an isolated detached worktree: B1's box
  alpha `FF`→`00` (`+2 -1`); `git apply -R` of `df36d1b` on `settings_screen.dart` - un-doing the card repair - which made
  B2 fire with ten reports as `Multiple exceptions (10)` and B3 fire on the `:819`→`:791` shift; a `color:` added to the
  ring (B3 branch
  i); `feed_footer.dart:65` `alpha: 0.12`→opaque (B3 branch ii, `new: ui/feed_footer.dart:65 | gone:` empty). Each was
  reverted with `git restore <exact path>` and proved by `git hash-object` == `git rev-parse HEAD:<path>`
  (`b6ce48ef…`, `a2fc7ab6…`, `579c092f…`), then re-run to `00:00 +3: All tests passed!`.
- **Hosted evidence, and a gap in the record that this round fills.** §40.6 writes down the `5ff6ceb` round that was
  verified by API reads but never committed: runs `46251575239` / `46251575350` / `46251575246`, all attempt 1 and all
  success, with `typecheck OK (53 files)`, `==> live foundation assertions: 798 (floor 798)`,
  `No issues found! (ran in 15.6s)`, `🎉 278 tests passed, 1 skipped.`, webOS `# tests 231 / # pass 231 / # fail 0 /
  # cancelled 0 / # skipped 0`, the unchanged macOS skip set (steps 11/13/15/16), the Windows install-and-launch PID
  lines, and `APK/AAB legal assertions passed: 14 files per package`. Two transcription corrections came out of the
  re-read: the skipped Live API verification job is `141310756503`, and the Swift typecheck prints **two** pre-existing
  diagnostics (`LivePlaylistParser.swift:478:81` and `:478:95`), not the one §39.6 recorded.
- **Handoff state.** `ci/github-first-foundation` at the new head carries the test plus three ledger appends and nothing
  else. The pushed head's hosted literals are reported to the leader from terminal API reads and land in §40's slot only
  with the next authorized push (single-push, cancel-in-progress - the same constraint §39.7 and §39.8 hit). `main`
  (`6dfd925`) untouched. No signing, notarization, distribution, install or launch; the owner's running app untouched.
  Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #73) - the docs-only settle push: `258236d` is now a committed hosted record, and the typecheck census grows from two to twelve

- **Branch and HEAD at start.** `ci/github-first-foundation`; `git ls-remote` dev head, local `HEAD` and the delegated
  head all `258236d029afec0653d93485d05dd7bd05c51ba3`; `git status --porcelain` empty; `main` `6dfd925095b0090b623443f396388fd4d552db63`
  never checked out. So the recovery step found no drift to reconcile: #72's two commits (`87e6cd0`, `258236d`) are the
  chain tip and their hosted round had already settled green before this entry began.
- **Completed this round.** One deliverable, fully: plan §41 (`docs/reports/PENDING_WORK_COMPLETION_PLAN.md:3376-3510`)
  records the hosted literals for `258236d` **re-read from the API at that `head_sha`**, not transcribed from the brief or
  from the #72 report; plus one `EXECUTION_LOG.md` entry and this checkpoint. **No code, no test, no workflow, no version
  file changed** - `git diff --numstat` is additions-only with zero deletions on all three paths, and the only names in
  `git diff --name-only` are those three files.
- **Current task at the moment of writing.** None in flight: the push of this docs commit is the last action of the
  round, and its hosted round belongs to the next addendum (§41.10).
- **Remaining backlog, unchanged in kind from §40.10.** Blocked on the leader/owner, not on engineering: the `AppPalette`
  three-way choice (§40.4) and the ring-vs-fill question now measured at 21 of 47 sites (§40.3), which is the whole of the
  ink/ring area's remaining work. Then the approved product backlog that this round did not touch: multi-source source
  prioritisation, automatic resolution, verified-failure failover, retry/cooldown and diagnostics; the subtitle phases;
  B1-S / B1-J / B2-D / B2-S / B2-J; cross-platform contract compatibility; security, provenance, legal-notice and
  packaging gates. **No decision was made or implied here about any of them.**
- **CI, with the new numbers.** At `258236d`: runs `46258355318` (Quality), `46258355309` (CI), `46258355324`
  (Build all platforms), each `completed/success`, `attempt=1`; 6 Quality jobs and 5 CI jobs (Live API verification
  `141332095306` = `completed/skipped`, by condition) and 8 Build jobs all success. The five §40.10 predictions matched:
  `No issues found! (ran in 15.3s)`, `🎉 281 tests passed, 1 skipped.`, `==> live foundation assertions: 798 (floor 798)`,
  `typecheck OK (53 files)`, webOS `# tests 231 / # suites 0 / # pass 231 / # fail 0 / # cancelled 0 / # skipped 0`.
  Release identity stayed single-valued: Android `.aab`, macOS `.zip`, webOS `.ipk` and Windows `setup.exe` all at
  `2.0.0` build `22`, and the Windows install-and-launch proof chain survived this head intact.
- **Two findings a future round must not re-derive from a partial grep.** (1) The Swift typecheck phase is **twelve
  diagnostics across ten positions**, not the two §40.5 counted: eight `NSImage`/`Sendable` warnings in
  `Sources/App/Components.swift` (`12:17`, `52:70`, `52:78`, `54:13`, `54:20`, `54:40`, `67:27`, `67:32`) plus the
  `LivePlaylistParser.swift:478:81`/`:478:95` pair, each diagnostic printed as a header line and a caret line, and the
  parser pair again during `./build.sh` in the macOS build job. Same set at both heads, so pre-existing and out of scope -
  but it is the baseline any Swift-side cleanup round starts from, and the `Components.swift` family is the one that says
  "this is an error in the Swift 6 language mode". (2) The Live API verification job ids are `141310756503` at `5ff6ceb`
  and `141332095306` at `258236d`; `1413107556503` in the brief was a fourteen-digit typo and GitHub job ids here are
  thirteen.
- **Tests and analysis.** None run for this round, by mandate and by design: it is docs-only, and the GitHub-only rule
  forbids treating a local battery as the record. Everything above is hosted output.
- **Open review findings.** None against this commit's content beyond the two ledger corrections recorded here, which are
  additive. §41.7 keeps macOS signing/notarization and hosted UI smoke visibly blocked rather than quietly green.
- **Blockers.** Owner decision, unchanged: §40.4 and §40.3. Structural, unchanged: one push is one hosted round on this
  branch (`cancel-in-progress`), so a head can never carry its own literals; §41.10 states that instead of hiding it.
  External, unchanged: no licensed Iran-covering EPG source is verified, and no live third-party probe was made.
- **Exact next action.** Read the API at the new `head_sha` produced by this push until all three workflows are terminal
  (`gh api "repos/iR0ham/CCloud/actions/runs?head_sha=<new head>"`), confirm the five literals are unchanged because
  nothing executable moved, and write that into the next dated addendum (§42). Then the next *executable* slice waits on
  the owner's §40.4/§40.3 answer; independent unblocked work is B1-S/B1-J and the B2 parser-and-registry line, which does
  not touch the palette or the ring.
  Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #75) - the B-slice lands: a credential-carrying source drop is now observable on Swift, Dart and webOS, and nothing a user reads changed

- **State at this point.** Branch `ci/github-first-foundation`, working tree held the task #75 delta on top of
  `a3d5af3143e29b147d99b292f044aa6a9a673ee3`. Twelve implementation/test paths modified plus the three ledger files; no
  untracked artifacts. `main` `6dfd925095b0090b623443f396388fd4d552db63` never checked out or pushed; no tag, release, install,
  launch, sign, binary, or third-party probe; the owner's installed Mac app and authenticated session untouched.
- **What landed.** The composer's `streamSecretRef` branch, previously a silent `continue` on every port, now records one issue
  carrying the shared literal `credentialSourceExcluded` - `flutter_app/lib/core/live_source_composer.dart:396` (constant `:67`,
  message `:399`), `Sources/Core/LiveSourceComposer.swift:342` (`:63`, `:345`),
  `webos_app/app/js/live_source_composer.js:338` (`:82`, `:87`, export `:546`). The shared fixture grew its tenth case
  `sole-secret-ref-source` (`Tests/fixtures/live-composer/composer_cases.json:814`), built so the drop can only come from that
  one branch: the stored URL is a clean reserved `.example` placeholder that would otherwise compose a row. The four
  nine-case pins moved to ten, and one negative invariant per port now asserts the pair that matters - the exclusion is present
  **and** the refusal code is absent, so F-b's count-only Persian sentence, its digits and `faDigits` behavior are provably
  unmoved rather than argued unmoved. `MIN_ASSERTIONS` stays `798` by rule, not by oversight. Full record: §42.
- **Tests and analysis.** None run locally, by the GitHub-only mandate. The tree measurements behind the predictions are:
  Flutter static sites `274 → 276` with one loop site expanding to ten ⇒ predicted `🎉 284 tests passed, 1 skipped.`; webOS
  static `test(` sites `223 → 224` with one loop site expanding to ten ⇒ predicted `# tests 233 / # pass 233 / # fail 0`;
  Swift assertions **unknown until hosted**. Each method reproduces the previous head's observed figure exactly
  (`274−1+9=282` executed against the hosted `281 passed + 1 skipped`, `223−1+9=231`), which is why they are stated - but they
  are predictions, and the hosted run is the record.
- **Open review findings.** One, and it is a bookkeeping collision rather than a defect: this section took §42, which the
  entry above reserved for the `a3d5af3` hosted-literals settle. Append-only discipline means neither committed line was edited
  to renumber the reference; both settle records (the `a3d5af3` round and this round's head) are owed by the leader at the next
  free numbers, with the API re-read at each `head_sha`.
- **Blockers.** Owner decision, unchanged and untouched here: §40.4 `AppPalette` three-way, §40.3 ring-vs-fill, the Slice 2
  contrast guard, D3, every release gate. Structural, unchanged: `cancel-in-progress: true` makes one push exactly one hosted
  round, so a head can never carry its own literals. External, unchanged: no licensed Iran-covering EPG source is verified.
  NOT VERIFIED, restated and not narrowed: any rendered pixel, the light theme as experienced, Android TV on a box, webOS on a
  real TV, macOS Developer-ID signing/notarization and hosted UI smoke, EPG programme content.
- **Exact next action.** After this round's single push, poll
  `gh api "repos/iR0ham/CCloud/actions/runs?head_sha=<new head>"` until Quality, CI and Build all platforms are all terminal,
  then pull the literals from the hosted logs with `--allow-escape-sequences` plus an ANSI strip and write predicted-versus-
  observed into the next dated addendum. Independent unblocked work still available without an owner answer: B1-S/B1-J, the B2
  parser-and-registry line, and the A-slice Swift live-wiring or C-slice B4 name-fold that this brief explicitly excluded.
  Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

- **Post-push note for the same round (task #75, appended).** `5573ec41ef7fdedfe83a8cd6a452bec39f9bb9e1` is the pushed head for
  this slice - one fast-forward push, gated on `a3d5af3` being fully terminal first
  (`46261043056` Build all platforms, `46261042565` Quality, `46261042533` CI). Two things are now owed by whoever writes the
  next dated section, and neither is lost: (1) the hosted literals for `a3d5af3` (the §41.10 reservation) and for `5573ec4`
  itself, both read from the API at each `head_sha` once every workflow is terminal, never from a notification; and (2) one
  local, unpushed commit holding the last citation repair - `flutter_app/test/live_multi_source_test.dart:622`, `_rowFor`
  `357-359` → `359-361` - because a second push would cancel the in-flight round. §42.12 carries the corrected line ranges of
  every new site and that hold. Nothing in this paragraph is a runtime result.

- **Settle note for the same round (task #75, appended 2026-11-29).** Both owed records are now written from the API, each read
  only after all three workflows at that `head_sha` were terminal — §42.13 of `docs/reports/PENDING_WORK_COMPLETION_PLAN.md`
  carries the detail. Head `a3d5af3143e29b147d99b292f044aa6a9a673ee3`: `46261042533` CI, `46261042565` Quality,
  `46261043056` Build all platforms all `completed`/`success`, with `No issues found! (ran in 14.7s)`,
  `🎉 281 tests passed, 1 skipped.`, node `231/0/231/0/0/0`, `typecheck OK (53 files)` and
  `==> live foundation assertions: 798 (floor 798)` — that head sat exactly on the floor. Head `5573ec41ef7fdedfe83a8cd6a452bec39f9bb9e1`
  (this slice's pushed head): `46267543886` CI, `46267543895` Quality, `46267543972` Build all platforms all
  `completed`/`success`, eight green Build jobs, macOS steps 11/13/15/16 `skipped`, and literals `No issues found! (ran in
  13.6s)`, `🎉 284 tests passed, 1 skipped.`, node `# tests 233 / # suites 0 / # pass 233 / # fail 0 / # cancelled 0 /
  # skipped 0`, `==> live foundation assertions: 833 (floor 798)`, `typecheck OK (53 files)`. The Flutter and webOS figures
  matched the labelled predictions in §42.10 exactly; the Swift total was left uncomputed on purpose and printed 833
  (+35, all additive, with `MIN_ASSERTIONS=798` unchanged at `Tests/live-foundation/run.sh:78`).
- **One correction of my own bookkeeping:** §42.10 predicted "twelve modified paths"; the committed diff is **fifteen** (and its
  own enumeration sums to fourteen, because `flutter_app/test/live_multi_source_test.dart` was folded into "the four pins"
  without being named). Untracked additions were zero and no unintended file was touched, so the acceptance scope still holds —
  the count sentence was wrong, and it is recorded as wrong rather than smoothed.
- **State of the working tree after this slice:** `5573ec4` is pushed and hosted-green; the local commits holding the last
  citation repair plus these settle addenda are deliberately **unpushed**, because a second push restarts all three workflows
  for a docs-only head. Releasing them needs the leader's go-ahead and a quiet branch. Everything else owed to the owner is
  unchanged: A-slice Swift live-wiring, C-slice B4 name-fold, the `AppPalette` three-way (§40.4), ring-vs-fill (§40.3), the
  Slice 2 contrast guard, D3, and every release gate. NOT VERIFIED, unchanged: no local test, analyze, build, package, sign,
  install or launch was run; no device, emulator, screenshot or the owner's installed app was touched; no credential, host or
  source address is disclosed by this slice's code, tests or ledger.
  Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #76) - A-slice phase 1 lands on the Swift port: the wrapper exists, is compiled, and is proven by the shared harness - and nothing on the macOS screen changes

- **The owed item this closes, and the half it does not.** The bullet above lists "A-slice Swift live-wiring" as open work. It is
  now split rather than closed: the *wrapper* half landed as `Sources/Core/LiveMultiSource.swift` (155 lines) -
  `readLiveMultiSource(countryCode:enabled:built:state:)` → `{ rows, stage, credentialRefusals }`, mirroring the Dart gate
  (`:33`/`:168-170`), stage vocabulary (`:100-115`), read-through thresholds (`:192-202`, `:227-234`, `:236-241`) and refusal
  filter (`:249-251`) - while the *wiring* half stays owner-gated: the toggle arrives as a parameter instead of a `stores.dart`
  read, no key was added to `Sources/Core/Stores.swift`, and `Sources/UI/Live/LiveTVView.swift:85` is untouched, so no composed
  row can reach a screen at this head. Task #74's "the whole Swift multi-source stack is dead code" is narrowed to "the wrapper
  has no caller": three ports now have a wrapper file, two have one with a caller. §43.1, §43.2, §43.6.
- **Zero user-visible copy by design.** The view exposes an `Int` and a stage, not a sentence; Dart's four Persian strings
  (`:39-40`, `:59-60`, `:88-91`, `:151-152`) have no Swift counterpart because whether the macOS pane discloses withheld
  addresses at all is an unanswered owner question, and a slice promising no behaviour change cannot answer it.
- **Evidence the change is real without a runtime: 25 harness checks.** `Tests/live-foundation/main.swift` `154/0` adds the
  `A-slice phase 1` section plus a `wrapperCase(_:)` helper that reads shared fixture cases the way the existing sweep at
  `:2360-2509` does - no hand-built inputs, no fixture byte moved. Coverage maps to the brief's five falsifiability items, with
  each mapping naming the wrapper line that would go red if the behaviour were deleted, and with one positive control
  (`sensitive-merged-url` must count exactly `1`) so a filter that always returned zero cannot pass: §43.3.
- **Floor and compile list.** `Tests/live-foundation/run.sh` `11/3`: `LiveMultiSource.swift` added to the explicit file list
  (now `:100-113`) and `MIN_ASSERTIONS` raised `798` → `833` (now at `:85`) from the hosted line
  `==> live foundation assertions: 833 (floor 798)` - CI run `46267543886`, job `141360815001`, head `5573ec4` - quoted in the
  comment rather than computed from the diff. Older prose that cites `run.sh:78` or `run.sh:49-59` is dated evidence and stays as
  written; the shift is recorded in §43.4 instead.
- **App-target reach, read from the project definition.** No `.xcodeproj`, `.xcworkspace`, `Package.swift` or `.pbxproj` exists
  in this repository, `build.sh:25` and `scripts/typecheck.sh:9` enumerate sources with a `find` glob over `Sources/`, and no
  `warnings-as-errors` flag appears in any workflow or script - so the file is compiled into the app, and the tree's Swift count
  of **54** is what `typecheck OK (54 files)` must confirm at the new head (§43.5).
- **Round shape:** exactly one fast-forward push carrying `24c2022`, `cbd4ac6`, the A-slice commit and the §43 commit, then the
  terminal state read from the API at the new head - never from a notification, never while a run is `in_progress`.
  Labelled predictions for that read: `==> live foundation assertions: 858 (floor 833)`, `typecheck OK (54 files)`,
  `No issues found!` (analyze duration informational only - the same head yielded 10.8s, 13.6s and 16.5s across jobs, so it is
  never a pin), `🎉 284 tests passed, 1 skipped.`, node `# tests 233 / # suites 0 / # pass 233 / # fail 0 / # cancelled 0 /
  # skipped 0`. A failing workflow is reported by its first failing log line, with no corrective pushed in the same round.
- **NOT VERIFIED, unchanged:** no local `swiftc`, `swift build`, `xcodebuild`, `flutter test`, `flutter analyze`, `dart analyze`
  or `node --test` was run; nothing was built, packaged, signed, notarized, installed or launched; no device, emulator, screenshot
  or the owner's installed app was touched; `main` was not checked out or pushed. Still owed, unchanged from the list above except
  for the wrapper half now delivered: macOS live-wiring plus its persistence and disclosure rulings, C-slice B4 name-fold, the
  `AppPalette` three-way (§40.4), ring-vs-fill (§40.3), the Slice 2 contrast guard, D3, and every release gate.
  Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #79) - the `b5f4ef4` record is committed from the API, the webOS contract layer grows two cases, and the multi-source gap is re-diagnosed as a writer gap

- **Round closed before this entry, then one push after it.** `b5f4ef4` is fully terminal: Quality `46272763868`,
  CI `46272763870` and `Build all platforms` `46272763860` are all `completed/success`, with the build run's eight jobs
  individually `completed/success` (§44.2). The five literal families are quoted with run and job ids in §44.3 and matched
  every prediction, including the installer job `141378871422` that installs and launches the produced `setup.exe`. No
  green claim was made from a non-terminal status, and the push waited for that read.
- **What task #79 adds.** Two webOS contract cases and four ledger sections, nothing else: no production module, no
  fixture, no workflow, no Swift or Dart file, no macOS UI. R1 (`Tests/webos/live_multi_source.test.js:863-931`) makes the
  wrapper's statelessness a tested contract - five reads of one input from one device, changing the flag, then the flag
  back, then the stored bytes and then those bytes back, so `joined` → `off` → `joined` → `degraded` → `joined` all come
  from one boot, with the screen's own `enabled` operand scraped from `screens/live.js:95-99` so the case tracks the
  shipped call site rather than a copy of it.
  R2 (`Tests/webos/store_writes.test.js:544-590`) makes the settings broadcast a fact about storage: `get` and
  `CC.writes.last()` are read from inside the callback, which is the only place where a fire ordered before `persist`
  (`store.js:72`, `:82`) can be distinguished from the shipped order.
- **The correction that changes what is actually owed.** §37.5 and §38.11 assumed webOS had no settings-change subscriber
  and therefore warned about a stale toggle. Both halves are wrong: the mechanism exists (`onChange` at `store.js:85`,
  fired at `:72`/`:82`) with zero *settings* registrants, and staleness was never reachable because `nav.js:13`/`:17` and
  `app.js:43` clear and re-render the whole screen on every route entry while `live.js:97` re-reads the flag at call time.
  The gap is a **writer** gap: `CC.liveCatalogStore.save` has no production caller (`live_catalog_store.js:194`, exported
  `:252`; `hasStored` `:239`/`:254`; `KEY = 'liveCatalog'` at `:38` touched only inside the seam), so ON and OFF render
  byte-identical live screens today and will keep doing so until Import owns a write. That is §46, and it reorders the
  remaining work: the next valuable webOS slice is the write verdict, not a subscriber.
- **Review disposition, recorded not rewritten.** Task #77 came back **ACCEPT WITH NOTES**; §45 lists each note against
  the tree as re-measured today (`:818-819`/`:821` for the required-id list, `:547-571` for the mirror case, `:269`/`:278`
  for the export pin, B-slice aggregate `15` paths / `553` insertions / `41` deletions, tenth fixture case
  `sole-secret-ref-source`). Two of the reviewer's own counts were off by grouping (§42.9.5, §42.10's "four test files" =
  five) and are corrected in §45 rather than by editing §42, which stays as written. One requested repair was already
  landed at `24c2022` (`live_multi_source_test.dart:622` reads `_rowFor:359-361`), so no `flutter_app` edit was made.
  F-1 (webOS tests `streamSecretRef` for truthiness at `live_source_composer.js:338` while Swift `:342` and Dart `:396`
  test nil/null) stays open and unfixed, DEFERRED PENDING RESEARCH per §47; reachability NOT VERIFIED.
- **Prediction for the new head, labelled.** `# tests 235 / # suites 0 / # pass 235 / # fail 0 / # cancelled 0 /
  # skipped 0 / # todo 0` from the re-derived census `226 − 1 + 10`; `typecheck OK (54 files)`,
  `==> live foundation assertions: 858 (floor 833)`, `No issues found!` (duration informational, never a pin) and
  `🎉 284 tests passed, 1 skipped.` all unchanged because no compiled or analyzed line moved. The floor is deliberately
  **not** raised to `858` here: that is a separate decision with its own provenance comment, not an automatic ratchet.
- **NOT VERIFIED, unchanged:** no local `node --test`, `flutter test`, `flutter analyze`, `dart analyze`, `swift build`,
  `swiftc` or `xcodebuild`; nothing built, packaged, signed, notarized, installed or launched; only a `node --check`
  parser pass on the two edited suites, which proves nothing about their outcome; no device, emulator, screenshot or the
  owner's installed app; `main` untouched; no tag, release, or publication. Still owed: the webOS catalog **writer**
  (§46.4), the macOS call site plus its persistence and disclosure rulings, C-slice B4 name-fold, the `AppPalette`
  three-way (§40.4), ring-vs-fill (§40.3), the Slice 2 contrast guard, D3, F-1's predicate decision, and every release
  gate. Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #81) - F-1 is decided and fixed, the shared fixture carries eleven cases, and `21f5626` is settled in the same commit that lands the guard

- **State of the branch at this entry.** `ci/github-first-foundation` was `21f56268e12f9db9a340ce04e750f897224c0832`
  and `main` `6dfd925095b0090b623443f396388fd4d552db63`, both re-read with `git ls-remote` before and after the push;
  `main` is byte-untouched by this round. All three workflows at `21f5626` (`46276597533` build, `46276597462` CI,
  `46276597478` quality) were read from the API as terminal and successful before the round started, and their five
  literal families — including the Windows installer job `141390916133` that installs and launches the produced
  `setup.exe`, the standing macOS skip set at steps 11/13/15/16, and `Live API verification` `completed/skipped` — are
  committed verbatim in §48.9.
- **What the fix is.** `webos_app/app/js/live_source_composer.js:338` tests `streamSecretRef` for presence
  (`!== null && !== undefined`) instead of truthiness, which is the predicate
  `Sources/Core/LiveSourceComposer.swift:342` and `flutter_app/lib/core/live_source_composer.dart:396` already use and
  the one all three contract layers imply, since `""` is a present reference that withholds `streamUrl`
  (`playlist_contracts.js:490-495`). The divergence had cardinality one and remains **UNREACHABLE in the shipped app**
  (§46.4: no production caller of `CC.liveCatalogStore.save`, no import/export UI), so nothing a user can observe
  today changes on any port; the fix buys agreement before Phase C makes the field mean something.
- **What proves it.** The appended `Tests/fixtures/live-composer/composer_cases.json` case
  `empty-string-secret-ref` — case 10 with one field changed to `""` and case 10's `expect` copied verbatim. It is the
  only document in the fixture on which a truthy test and a presence test disagree, and because all three ports load
  this fixture the falsifier is shared rather than per-port. The guard edit and its comment stay inside the same
  physical line count, so the four committed `:338` citations and everything below (`:439`, `:522-538`, `:541`) still
  resolve; only the fixture grew, by pure append.
- **Numbers that moved, and one that deliberately did not.** Ten became eleven at seven sites (both webOS suites,
  `main.swift:2358`, the Dart suite, and the id list) and `Tests/live-foundation/run.sh:81` gained a dated clause in
  place. `MIN_ASSERTIONS=833` at `run.sh:85` is untouched: the floor moves only to a figure the runner actually
  printed. `typecheck OK (54 files)` is unchanged because no file entered or left the compile set, and the new webOS
  case rides an existing loop, so the static-declaration census is unaffected.
- **What §48/§49 add to the ledger besides the fix.** Two committed claims are corrected before new ones are written
  (§45.2's `sole-credential-url` line is `:304`, not `:303`; the export anchor is `:541`, and the same anchor appears
  as `:532` and `:546` in older prose) with a durable rule attached: re-derive every anchor from
  `git show <head>:<path>`. A stale comment at `Tests/live-foundation/main.swift:2517-2520` is repaired in prose only.
  Two gaps are registered open and unfixed: `primaryStream` stored-on-webOS-versus-derived-on-Swift-and-Dart
  (`live_source_composer.js:439`) and webOS's complete failure to consume the composed stream list at playback
  (`player.js` holds zero `.streams` reads) — the second being the larger asymmetry, both owned by the playback slice.
- **Remaining work after this round, unchanged in kind.** F-1 leaves the owed list; the playback gaps join it. Still
  open: the webOS catalog **writer** (§46.4), the macOS wrapper call site plus its persistence and disclosure rulings,
  C-slice B4 name-fold, the `AppPalette` three-way (§40.4), ring-versus-fill (§40.3), the Slice 2 contrast guard, D3,
  and every release gate. Nothing here closes a release blocker.
- **NOT VERIFIED, unchanged:** no local `node --test`, `flutter test`, `flutter analyze`, `dart analyze`, `swift build`,
  `swiftc` or `xcodebuild`; nothing built, packaged, signed, notarized, installed or launched; only a `node --check`
  parser pass on the edited production JS and the two edited webOS suites plus a JSON parse of the edited fixture, none
  of which says anything about behaviour; no
  device, emulator, screenshot or the owner's installed app; no access to the owner's authenticated session; `main`
  untouched; no tag, release or publication. Verdict unchanged:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## 2026-11-29 (full-stack engineer, task #85 P0) - state corrections: `72e4c1e` is settled evidence, the citation set is re-derived, and the webOS toggle default is now an owner ruling

- **Toggle status moved.** `ccloud.liveMultiSource` default ON on webOS is **ratified by the owner (2026-11-29)**. The
  `:1290-1292` entry above — "the team leader's call in the task #66 brief, marked reversible there and committed as if it
  were a ruling" — and `:1298-1299`'s "the default now reads as a leader decision awaiting owner ratification, and the
  owner has not been asked" stay as written history and are now closed rather than open. §50.3 quotes the ruling.
- **Old P6 closed as not-needed by the same ruling.** No LinkHealth-style health reordering is wanted on webOS: no new
  module, no new storage seam, and no new `language_ceiling.test.js` LEDGER row. The open item is removed from the owed
  list; `:1211`'s flag description is unaffected.
- **Which citations this section's own failover narrative got wrong, and what replaces them.** The macOS loop is
  `Sources/Player/PlaybackController.swift` (`attemptOrder = orderedAttempts()` `:201`, `orderedAttempts` `:212-221`,
  `canRotate` `:223`, `advanceAfterFailure` `:231-241`, `reloadTries < 2` `:248`, `finalFailureMessage()` `:262-271`,
  `scheduleDirectTimeout()` `:520-526`, `scheduleStallCheck()` `:815-823`), not `Sources/UI/Live/LiveTVView.swift:444`
  (a count chip, with a manual `contextMenu` picker at `:475-482`). The models file is `Sources/Core/LiveTVModels.swift`
  (`primaryStream` `:38-40`, `replacingStreams` `:47-54`, `CodingKeys` `:56-58`, the `urls` local at `:84`). The Dart loop
  is `flutter_app/lib/screens/player_screen.dart` (`_buildRotation` `:282-305`, `_nextSource` `:307-311`, `_recover`
  from `:315`, error listener `:242-252`, health timer `:115-117`, budget at `:51`), not
  `flutter_app/lib/core/playback.dart:161`. Full reasoning and the three precision notes where my own measurement is
  narrower than the review verdict — including that webOS carries 16 inert `automaticFailoverEnabled` hits rather than
  zero `failover` hits — are in §50.4/§50.5.
- **The `72e4c1e` round is terminal and its numbers are on record** (§50.2, webOS `141430670163`, Flutter
  `141430670180`, Dart analyze `141430670434`, macOS `141430669999`, Windows installer `141432329411`): `# tests 236`,
  `🎉 285 tests passed, 1 skipped.`, `typecheck OK (54 files)`, `==> live foundation assertions: 890 (floor 833)`. The
  floor is unchanged because a floor moves only to a figure the runner actually printed. `Live API verification`
  (`141430671624`) and the macOS
  sign/notarize, keychain-cleanup, UI-smoke and UI-evidence steps (build job `141430670265`, steps 11/13/15/16) are still
  `completed/skipped`, so every release blocker stands exactly where §48.9 left them.
- **NOT VERIFIED, unchanged and not narrowed by this section:** no device, emulator or screenshot; the owner's installed
  app and authenticated session untouched; `main` neither checked out nor pushed; nothing built, packaged, signed,
  notarized, installed or launched. P0 changes only these three ledgers. Verdict unchanged:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #85 P1 (2026-11-29) - webOS attempt-order helper landed, unconsumed, and deliberately not the other ports' rule

- **Landed.** `CC.liveSourceComposer.attemptOrderOf(streams, anchor)` in `webos_app/app/js/live_source_composer.js`
  (key `:548`, declaration `:578-603` reached by hoisting so the export literal at `:541` and the cited `:522-538`
  region stay intact; 549 → 604 lines, no line renumbered). Anchor first, then array order; distinct by exact string;
  empty cells dropped; unresolvable anchor ignored rather than honoured; degenerate input returns a safe list; fresh
  array out; length is the row's distinct count, so there is no cap constant. Plan §51.1-§51.2.
- **Cross-port status, stated as a decision and not an oversight:** this is **not** the Swift or Dart ordering.
  `PlaybackController.swift:212-221` and `player_screen.dart:282-305` reorder by preference plus `LinkHealth`, which
  webOS does not have and, per the owner's item 2 of 2026-11-29, is not wanted there. The ports now differ on purpose;
  closing that gap is nobody's owed item. Plan §51.3.
- **Test evidence shape:** new `Tests/webos/live_attempt_order.test.js`, eleven flat cases on the composer suite's
  sealed loader, predicted hosted census `# tests 236 → 247` with `# suites 0` unchanged, zero registration because
  `ci.yml:178` is directory-style. No twelfth shared-fixture case (leader's item 3), no LEDGER row, no new floor, no
  Swift source, no compile-list change. Plan §51.4.
- **Open and unchanged:** the helper has no call site — `grep -n streams` is 0 hits in `js/player.js` and
  `js/screens/live.js` — so §49.2's (a)/(b) playback gaps stay exactly as open; wiring is P2. Local work was reads plus
  `node --check` (syntax only), so this suite's runtime result is **NOT VERIFIED** until the hosted job prints it, and
  no device behavior of any kind is claimed from it.

## task #85 toggle (2026-11-29) - webOS default-on is ratified and now expressed at the read, `screens/live.js:97` = `!== false`

- **Landed:** one line at `webos_app/app/js/screens/live.js:97` (`=== true` → `!== false`) plus the four sites the
  expression genuinely pins in `Tests/webos/live_multi_source.test.js` (`:67-69`, `:1116`, `:759`, `:812`), two
  rationale messages in `Tests/webos/store_writes.test.js`, and a three-line refresh of the `store.js:36-38` comment.
  All in-place, no insertions, no renumbering. Plan §52.1.
- **Honest scope of the change:** `store.js:41` merges `DEFAULTS` and `:57` returns `settings[k]`, so an absent key
  already read `true` before this commit — **the flip does not enable anything on a fresh install**; it makes default-on
  a property of the read rather than of the merge, while a stored boolean `false` still wins. The only behavior delta is
  a stored non-boolean falsy value, which the app cannot write and which `store_writes.test.js:497` already pins as a
  boolean; that narrow window and its settings-row divergence are recorded, not tested. Plan §52.2-§52.3.
- **No census movement:** the statelessness case evaluates the scraped expression and stays green unchanged, no case
  was added or removed, so the predicted webOS `# tests 247` from §51.4 still covers this commit. Plan §52.4.
- **Cross-port status:** Dart already reads `?? true` (`flutter_app/lib/core/stores.dart:34`), and macOS has **no
  persisted toggle key at all** (`grep` for the key in `Sources/` is zero hits; `readLiveMultiSource` is called only
  from `Tests/live-foundation/main.swift`), so there is no Swift default to differ from and parity is claimed only
  against Dart. Neither port was touched. Plan §52.5.
- **Ledger hygiene:** the six passages quoting the old expression (`plan :2661, :2665, :4033, :4137`, this file
  `:1334`, `EXECUTION_LOG.md:2998`) stay byte-identical as their rounds' records; §52.6 is the dated supersession and
  also corrects a mis-attributed §26.4 D3 citation that the old test comment carried.

## task #85 settle (2026-11-29) - the pushed round prints `# tests 247` on the nose, one cap-case expectation of mine was wrong, and the fix is committed but deliberately unpushed

- **Hosted outcome at `149a0e2`:** `Quality` `46295084182` success, `Build all platforms` `46295084178` success on all
  eight jobs with the Windows installer proof intact (installed, then launched, visible window), `CI` `46295084212`
  **failure** from one webOS case. webOS `141447123283` printed `# tests 247`, `# suites 0`, `# pass 246`, `# fail 1`
  — §51.4's census line was exact, with zero registration work; the two misses are the same single case.
  Swift `141447123022` `typecheck OK (54 files)` / `==> live foundation assertions: 890 (floor 833)` and Flutter
  `141447123247` `🎉 285 tests passed, 1 skipped.` were byte-identical to §50.2, as they should be for a round that adds
  no Swift or Dart source. Floor `833` untouched, compile list untouched. Plan §53.2.
- **Root cause, and it is not the helper:** `not ok 79` at `Tests/webos/live_attempt_order.test.js:197:1`
  (`error: and so does the long tail behind it`, stack `:206:10`). The fixture appends six duplicate copies to thirty
  distinct addresses and I compared the tail against the *caller's* tail, which still contains them. The runner's own
  `actual` array — twenty-three entries in row order behind the anchor — plus the two assertions that passed before it
  (length thirty at `:203`, distinct-count at `:204`) are the evidence that the helper does what §51.2 promises.
  `live_source_composer.js` was not modified. Plan §53.3.
- **Correction and its honesty:** two partial slice comparisons became one whole-array equality
  (`assert.deepEqual(out, many.slice(0, 30), …)`), which pins every position instead of two ranges — strictly stronger,
  eleven `test(` sites before and after, no claim dropped, no skip. Line-neutral (316 lines before and after, case still
  at `:197`), and derived from the hosted log rather than a local re-run; local commands were reads plus `node --check`
  (**LOCAL, syntax only**). The patched case is **NOT VERIFIED** until a hosted round prints it.
- **Why the head is left RED:** the assignment authorises exactly one push and it is spent, so this commit is local.
  Next round: confirm `46295084182` / `46295084212` / `46295084178` are terminal, push once, expect every literal above
  unchanged except `# pass 247` / `# fail 0`. Plan §53.5.
- **Unchanged claims:** the toggle is green on all five of its pins (`ok 148/149/150/153/236`) with `channels: list`,
  the module list and the fixture guard intact; the helper still has no caller, so no device or playback statement is
  made; §49.2's (a)/(b) gaps and §52.3's settings-row divergence stay open. Verdict: **DEVELOPMENT BUILDS VERIFIED —
  RELEASE BLOCKED** (macOS build still skips signing, keychain cleanup, hosted UI smoke and UI evidence).




## task #94 §54 (2026-11-29) - the owner's subtitle mandate lands as recorded decisions S0–S8, with zero subtitle code

- **Scope of the change: prose only.** The owner ratified the subtitle scope on 2026-11-29 and the leader relayed it as
  S0–S8 plus two clarifications; it is written into plan §54 and this file in the same round it arrived. No parser,
  player, UI, contract, dependency or fixture was touched for the subtitle scope — the assignment's non-goals say the
  base is not built here, and that was honoured.
- **What is already in the tree, measured by reading.** No `EXT-X-MEDIA` handling exists on any port (zero hits across
  `webos_app/app/js`, `Sources`, `flutter_app/lib`); each parser records `#EXT-X-STREAM-INF` and skips the rest
  (`playlist_parser.js:850`, `LivePlaylistParser.swift:328`, `playlist_parser.dart:261`), and the HLS
  media-manifest refusal `if (!sawExtInf && sawStreamInf)` returns no channels with `unsupportedMediaManifest`
  (`playlist_parser.js:892-905`, Swift `:371`, Dart `:299`). S1 narrows that refusal; it does not delete it, and a
  subtitle address may never enter the stream lists, the primary-stream derivation, ordering, cap, count, display or
  selection.
- **Storage, disclosure and the one capability ledger.** S2 fixes `subtitleTracks`, `selectedSubtitleTrackId` and
  `subtitlesEnabled` as optional camelCase keys defaulted for old documents, joining the existing channel-preference
  record and settings registry — no new subsystem. S3 treats cue text as untrusted third-party content: never
  persisted, never logged, never markup, with withheld material disclosed as a count-only Persian sentence using
  Persian digits and never zero. S6's claims are bounded by `rendererCapability`, which already defaults to
  `'Not Yet Verified'` (`playlist_parser.js:1034`, `builtin_catalog_adapter.js:147`) — so no parallel subtitle flag.
  Clarification (a) is recorded with it: round-trip means a port-written document decodes on another port, not that a
  track id names one track everywhere, and an unresolvable selection degrades to default or disabled.
- **Not done, by decision.** S5's media-kit seam sits on a resolved `1.2.6` (`flutter_app/pubspec.lock`), which this
  round did not analyse or run; S7's picker is absent from `pubspec.yaml` and stays absent until a
  license/security/compatibility/hosted-CI review with a falsifiable contract exists. No external IPTV or third-party
  stream was probed, and nothing here is verified behaviour. Plan §54.

## task #94 P2 (2026-11-29) - `player.js` now walks its row's own address ladder instead of reloading one dead URL

- **The delta is three files and one behaviour.** `webos_app/app/js/player.js` 427 → 501 lines (numstat 92/18);
  `Tests/webos/live_player_failover.test.js` new, 899 lines, thirteen `test(` sites, no nesting, no skips;
  `Tests/webos/live_attempt_order.test.js` rewritten four lines for four because P2 makes its "0 hits" header claim
  false. `screens/live.js` and `live_source_composer.js` stay byte-identical, which is what keeps
  `live_multi_source.test.js:750`'s `channels: list` pin and the composer `:522-538` citation valid; `EXPECTED_FILES`
  is still 26, no LEDGER entry was added, and the only allowance used is the `Object.assign` that was already there.
- **Shape, as closed by the leader.** The player derives the queue itself from
  `CC.liveSourceComposer.attemptOrderOf(ch.streams, ch.primaryStream)`; the first entry is the address the screen
  already picked, errors advance one step and return, and only exhaustion reaches the §53-measured static overlay.
  Retry restarts at the anchor, `switchChannel` and `teardown` reset the queue, `hasAlt` is now remaining-queue length
  on a live row and the old source-list answer everywhere else, and the queue never joins `P.sources`.
- **Staleness was treated as the new risk.** A module generation counter wraps all eight media bindings, and the resume
  and quality-switch listeners armed inside a build carry a `P.currentSource === source` identity guard — retries are
  exactly what makes a stale callback reachable, and case 8 plus case 13 pin both directions (case 13 opens with a
  positive control so a guard that suppressed everything would be caught).
- **Stale prose this leaves behind, corrected in plan §55.4 rather than rewritten.** `live_source_composer.js:554-555`
  still claims `player.js` reads no `streams` and that the helper has no caller (both false now; the file is byte-locked
  this round, so it needs a line-neutral comment fix later — fifteen `file:line` references to it are still in use);
  plan `:4475-4476` and this file's `:1739`/`:1799` carry the same zero-hits statement; §51.3's second collapse site at
  `player.js:295` is now a fan-out site. Re-measured after the edits and still exact: `player.js:101`, `:203`, `:205`,
  `:229`, and every range in `docs/audits/MULTISOURCE_SUBTITLE_ARCHITECTURE_AUDIT.md:309-320`.
- **Two honest limits.** Failover is error-driven, so a hanging address cannot advance — no watchdog, because a
  timeout constant would be a new number with no ceiling allowance. A duplicate `error` within one build consumes one
  step and can never re-try a dead address; across builds the stale callback is dropped.
- **Prediction before the push, and what stays unverified.** Expect `# tests 260`, `# pass 260`, `# fail 0`,
  `# skipped 0` (236 static sites + 11 fixture iterations + 13 new), Swift `890 (floor 833)`,
  `typecheck OK (54 files)`, Flutter `285 tests passed, 1 skipped`, all unchanged elsewhere; no floor or pin moved.
  Local execution was `node --check` on the two JavaScript files only — **LOCAL, syntax only** — and the fake DOM is a
  tokenizer, not a browser, so a hosted RED may be the harness rather than the player. No TV, emulator or hardware
  pipeline is implicated in any claim here. Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #94 settle (2026-11-29) - the census arithmetic reproduced exactly, thirteen cases went RED on one harness TypeError, and the correction waits unpushed for the next round

- **Hosted outcome.** Quality `46301688755` success; CI `46301688734` failure with `1..260`, `# tests 260`,
  `# pass 247`, `# fail 13`, `# cancelled 0`, `# skipped 0`, `# todo 0`; Build `46301688762` failure. Dev head
  `09c26e5f0de4b16fc40d0e0823fbd3bfe3a10eb3`, `main` still `6dfd925095b0090b623443f396388fd4d552db63`. No second push,
  no amend, no squash of `f3759b6`.
- **Exact predictions.** The `# tests 260` count (236 static + 11 fixture iterations + 13 new) reproduced, with
  automatic directory-scanned registration. `# pass 247` is the entire pre-existing suite green, so P2 broke nothing
  already passing; `ok 79` confirms the §53 cap-case fix is real. `typecheck OK (54 files)`,
  `==> live foundation assertions: 890 (floor 833)`, `No issues found!`, `🎉 285 tests passed, 1 skipped.` all printed
  as predicted.
- **One defect, thirteen aborts.** Every RED is `TypeError: dom.createElement is not a function` at
  `live_player_failover.test.js:201` (`parseInto`) called from the `innerHTML` setter at `:248` through
  `player.js:27`’s overlay template. `makeElement`’s third parameter is the DOM wrapper (`:295` reads
  `dom.document.activeElement`), but the tokenizer used it as a document. Nothing reached an assertion.
- **Correction.** `:201` → `dom.document.createElement(...)`; numstat `1/1`, line-neutral, file still 899 lines and
  thirteen sites so §55 stays citable. `node --check` OK — **LOCAL, syntax only**. Committed above `09c26e5`, left
  unpushed because the round’s one push is spent and a second push under `cancel-in-progress` destroys the evidence.
- **Not to be read as green.** The thirteen assertion chains have never executed anywhere; what exists is a static
  re-audit of the queue sequences, the timer-ledger arithmetic (`[4000]` mid-pass, `[30]` after `close()`),
  `calls.load === 3`, the `seekOnce`-before-metadata listener order guarded by `P.currentSource === source` at
  `:110`/`:285`, the byte transcriptions of `player.js:304-310`, and `selectorParts` coverage. P2’s test evidence is
  RED-pending-rerun, and every device claim stays exactly as §54.8 states it: none.
- **Windows fell over upstream.** The release build stopped in the `media_kit` Windows video-libs plugin when the
  archive it downloads failed the plugin’s integrity check (“Unable to generate build files”). Six files changed in
  `149a0e2..09c26e5`, all webOS tests/runtime-plus-ledgers: no Dart, `pubspec`, CMake, workflow or dependency file, and
  the job was green at `149a0e2`, `72e4c1e`, `21f5626`. Three downstream windows jobs were skipped, so this head has no
  installer install-and-launch proof; re-run the failed job on the same SHA — no push needed.
- **Next round, predicted.** `# tests 260 / # pass 260 / # fail 0 / # skipped 0`, and the RED *shape* is the
  discriminator: a `TypeError` naming the test file means the seam, an assertion quoting `visibleDump` means the
  player. Swift/Flutter/Quality unchanged; the windows build needs its own re-run before it can be predicted.
  Verdict: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #104 (2026-11-30) - the free re-run restored the Windows installer proof on `09c26e5`, the harness line went out alone, and §C is bounded rather than closed

- **Branch / HEAD / remote.** Branch `ci/github-first-foundation`; HEAD before this push was
  `aea0d0f31799a9894ada1e672aecd120d342c072` on a clean worktree; last verified remote dev SHA before pushing was
  `09c26e5f0de4b16fc40d0e0823fbd3bfe3a10eb3`; `main`
  `6dfd925095b0090b623443f396388fd4d552db63`, byte-identical and never touched. Active round: task #104, closing the P2
  slice's acceptance evidence. Completed SHAs in the chain: `149a0e2` → `f3759b6` → `1353b47` → `09c26e5` → `aea0d0f` →
  this docs commit.
- **Run ids and terminal states.** Re-run of Build `46301688762` attempt 2 on the unchanged SHA: `completed / success`;
  jobs `141583529960`, `141583532201`, `141583570738`, `141583577806`, `141583590448`, `141585151127`, `141585151145`,
  `141585151183` all green. Previous round: Quality `46301688755` success, CI `46301688734` failure
  (`# tests 260`, `# pass 247`, `# fail 13`), Build `46301688762` attempt 1 failure. §56’s line that “this head has no
  installer install-and-launch proof” is superseded by the attempt-2 evidence above; it is left in place as the record
  of what was true when it was written.
- **Windows status.** The `media_kit` mpv-archive integrity failure occurred **once** and did not repeat on a re-run of
  the same SHA, so it is an upstream transient, not a regression: no `pubspec`, CMake, workflow or dependency file was
  changed. The installer was installed silently, registered in Add/Remove Programs as `CCloud 2.0.0 (build 22)`,
  launched, owned a visible window titled `CCloud`, stayed alive, and its legal files came back SHA-256 byte-equal (14
  compared). Root cause of the transient fetch failure is not established.
- **This push.** One push only, `09c26e5` → `aea0d0f` plus one docs-only commit. Total non-ledger content: one test
  line (`Tests/webos/live_player_failover.test.js:201`, numstat 1/1). No file under `webos_app/`, `Sources/`,
  `flutter_app/` or `.github/` moved. No floor, pin, `MIN_ASSERTIONS`, `LEDGER` or `EXPECTED_FILES` value was adjusted.
  Existing tests were not skipped, weakened or deleted; nothing was added to the case count, so the census stays 260.
- **Ledger corrections issued this round (append-only, §57.3).** §52.1’s `2/2` for `store_writes.test.js` → the commit
  prints `3 3`; §50.4(g)’s zero-hit `LinkHealth` grep → one hit at current head
  (`live_source_composer.js:557`, a comment), `attemptOrder` five, `deprioritiz` zero, and the same sentence’s
  zero-`streams`-in-`player.js` clause is stale from P2 too. One further comment line that P2 falsified
  (`live_source_composer.js:554-555`, “nothing calls this yet”) is queued for the next round because `webos_app/` is
  closed here.
- **§C outcome, stated as evidence and as boundary.** Cross-build and post-teardown stale callbacks cannot consume a
  ladder step — `liveMedia`’s captured `gen` versus `++GEN` in `open()` (`player.js:62`, `:495-501`) — and the executed
  cases named in §57.4 are the demonstration once the pushed head prints them green. **Not** reproduced or guarded:
  `switchChannel` (`player.js:289-296`) rebuilds the ladder in place on the same element and generation, so a late or
  duplicate `error` for the previous row’s address would cost one step of the new row. Whether webOS emits such an
  event is a device question — NOT VERIFIED.
- **Actual counts for the pushed head: none yet.** Nothing has been called green for it. Prediction before the push:
  webOS `# tests 260 / # suites 0 / # pass 260 / # fail 0 / # cancelled 0 / # skipped 0 / # todo 0`, Swift
  `typecheck OK (54 files)` + `==> live foundation assertions: 890 (floor 833)`, Flutter `No issues found!` +
  `🎉 285 tests passed, 1 skipped.`, Quality six green jobs, Build reported from what actually runs.
- **Ownership conflicts.** None. One writer for the round; no teammate touched `Tests/webos/`, `webos_app/` or the
  ledgers during it.
- **Unresolved owner decisions (decisions, not failures).** Internal Iran catalogue; macOS count-only disclosure
  string; `automaticFailoverEnabled` as an active user-facing behavior; external provider/source probing. All four stay
  untouched, plus the §54 subtitle items that are still later work.
- **Next exact action.** Read the pushed head’s Quality/CI/Build logs, take the real counts, then open §58 with the
  settle and — if the suite is green — decide whether the in-place-switch stale error needs a per-load guard (its
  smallest form is the identity check already at `player.js:110`) or goes on the device matrix instead.
- **Device flag.** No TV, emulator or hardware evidence exists for the ladder; the H713 checklist from §47 still covers
  none of P2. Verdict: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #104 settle (2026-11-30) - pushed head `a59f09e` is CI-RED on one harness assertion, and the fix is committed unpushed

- **Branch.** `ci/github-first-foundation`. **HEAD:** `a59f09ebcb7d2895f038eabb91f2b68208a0238b`
  (= docs commit `a59f09e` on top of `aea0d0f`). **Last verified remote SHA:** `a59f09e` for the dev branch,
  `6dfd925095b0090b623443f396388fd4d552db63` for `main`; re-read with `ls-remote` after the push and unchanged.
- **Active round.** Closed as **PARTIALLY GREEN, one RED in the test harness**, not left running. The round spent its
  one push and, per instruction, did not spend a second. Unpushed local work exists and is listed below.
- **Completed SHAs this round.** Pushed: `aea0d0f` (one harness line at `Tests/webos/live_player_failover.test.js:201`
  plus the §56 record) and `a59f09e` (§57 + the two dated corrections, docs only). Local, unpushed: the `2/2`
  `parseInto` text-capture fix at `:186`/`:190` bundled with the §58 records in all three ledgers.
- **Run ids and terminal states on `a59f09e`.** Quality `46339710656` success — `141588219735` repository hygiene,
  `141588219989` workflow lint, `141588220031` version consistency, `141588220060` dependency vulnerability scan,
  `141588220079` required NOTICE files, `141588220082` secret scan. Build `46339710679` success — eight jobs including
  `141589930864` Windows installer install + smoke test, `141589930844` runtime smoke, `141589930788` compatibility
  package, `141588220715` Dart analyze, `141588220707` android APK+AAB, `141588220683` webOS IPK, `141588220593`
  Windows release build, `141588220539` macOS arm64 build. CI `46339710530` **failure** — `141588219639` webOS
  validation failed; `141588219948` Flutter, `141588219990` macOS typecheck, `141588220108` metadata succeeded;
  `141588221035` Live API verification skipped (its normal state on a push). No job was pending when read.
- **Actual printed counts.** webOS `# tests 260`, `# suites 0`, `# pass 259`, `# fail 1`, `# cancelled 0`,
  `# skipped 0`, `# todo 0`. Swift `typecheck OK (54 files)`, `==> live foundation assertions: 890 (floor 833)`.
  Flutter `No issues found! (ran in 11.7s)`, `🎉 285 tests passed, 1 skipped.` The sole RED: `not ok 161 - a superseded
  build cannot drive the live row, and the current build still can` at `Tests/webos/live_player_failover.test.js:680`,
  aborting at `:711` with `'' !== '۰:۰۰'` — a fake-DOM tokenizer gap, not a player defect.
- **Windows.** Install-and-launch proof now on **both** `09c26e5` (re-run attempt 2, job `141585151127`) and `a59f09e`
  (job `141589930864`), sizes 26648045 / 26647551 bytes for build 22 — an observation, never a pin. §56's statement that
  the current head lacked this proof is superseded; it stays in place as written history.
- **Ownership conflicts.** None. One writer for the round; no teammate touched `Tests/webos/`, `webos_app/`, `Sources/`,
  `flutter_app/`, `.github/` or the ledgers during it.
- **Unresolved owner decisions (decisions, not failures).** Internal Iran catalogue; macOS count-only disclosure string;
  `automaticFailoverEnabled` as an active user-facing behavior; external provider/source probing. Plus the §54 subtitle
  items, which stay later work, and one queued cosmetic comment fix at `live_source_composer.js:554-555` that §57.3(c)
  records rather than changes.
- **Next exact action.** Push the committed `2/2` harness fix with its §59 record — one push, then read the webOS job:
  expect `# tests 260 / # pass 260 / # fail 0` with `ok 161` present. If `:711` still aborts, the tokenizer diagnosis is
  wrong and belongs back at phase 1, not a weakened assertion.
- **Device flag.** No TV, emulator or hardware run has ever exercised the ladder; `switchChannel`'s in-place rebuild
  leaves the cross-generation stale-error question open on real webOS. The H713 checklist from §47 still covers none of
  P2. Verdict: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #106 (2026-11-30) - the one pinned push closed P2 at `260 / 260 / 0` with a zero §58.5 delta, and Round C is a fully-local contract round

- **Branch, HEAD and verified remote.** `ci/github-first-foundation`. Exactly one push ran in this window:
  `a59f09e..a20c831703d12a43123fa5c7aa49d5fa59f5afc2`, and `git ls-remote origin` afterwards read
  `a20c831703d12a43123fa5c7aa49d5fa59f5afc2` for the dev branch plus `6dfd925095b0090b623443f396388fd4d552db63` for
  `main` — so the last verified remote SHA equals the pushed head, `main` never moved, and nothing newer than `a20c831`
  was sent. Nothing in `09c26e5..a20c831` was amended, rebased, reset, stashed or rewritten; the Code Reviewer held a
  read-only claim on that range while this round ran. Round C is committed in new commits after `a20c831` and is
  **UNPUSHED**, with §59.7's census prediction committed alongside it so the next hosted run is falsifiable.
- **Run ids and terminal states on `a20c831`.** CI `46342157200` completed/success — webOS validation `141596079400`,
  macOS typecheck `141596079576`, metadata `141596079617`, Flutter `141596079795`, Live API verification
  `141596081057` skipped. Quality `46342157159` completed/success — `141596079365` required NOTICE files,
  `141596079647` secret scan, `141596079668` version consistency, `141596079669` dependency vulnerability scan,
  `141596079685` workflow lint, `141596079717` repository hygiene. Build `46342157167` completed/success, 8/8 jobs,
  Windows installer install + smoke test `141597995112`. All three workflows terminal; no job pending when read.
- **Actual printed counts.** webOS `# tests 260`, `# suites 0`, `# pass 260`, `# fail 0`, `# cancelled 0`,
  `# skipped 0`, `# todo 0`, with `ok 161 - a superseded build cannot drive the live row, and the current build still
  can` green. Swift `typecheck OK (54 files)`, `==> live foundation assertions: 890 (floor 833)`. Flutter
  `No issues found! (ran in 12.3s)`, `🎉 285 tests passed, 1 skipped.` Windows installer printed
  `CCloud-Windows-2.0.0-22-setup.exe (26647286 bytes)`, the `Add/Remove Programs entry` line, `Window title: [CCloud]`,
  both `OK:` lines and `Legal files are SHA-256 byte-equal to the canonical repository copies (14 compared)`.
  **§58.5's six predictions matched with zero delta**, including the `# pass` / `# fail` split §57.6 had got wrong.
- **§C state.** Now executed-green rather than reasoned-about: `ok 161` passes the whole case, so `:711`'s
  untouched-duration claim, the detached overlay, `active()`, `device.orderCalls.length === 2`, `scheduled() ===
  [4000]` and `:720`'s current-build-still-arrives guard are hosted evidence. **Still open and recorded as a device
  question, not a passing claim:** whether a webOS element emits a stale media error when `src` is reassigned in place
  under one generation. NOT VERIFIED on any device or emulator; §47's H713 checklist covers none of P2.
- **Round C (local, unpushed) — scope and honest framing.** One explicit recognition branch inside the comment-skip of
  each parser (`Sources/Core/LivePlaylistParser.swift:344-346`, `webos_app/app/js/playlist_parser.js:864-866`,
  `flutter_app/lib/core/playlist_parser.dart:279-281`) counting only lines that spell `TYPE=SUBTITLES`, one
  document-level `subtitleRenditionCount` field that is not persisted, and a sixth shared fixture carrying four
  slash-free sentinel segments. Pinned: subtitle URIs never enter `streams`, `primaryStream`, `primaryStreamOf`, the
  playable source lists or the failover ladder; the accepted-`#EXTINF` behavior; and the master rejection in literal,
  `format`, shape, `channels.isEmpty`, `line: 1` and issue count `1`, including the fourth Swift pin at
  `Tests/live-foundation/main.swift:1140`, the webOS line pin and the Dart pins. **Repo-wide grep confirms the shared
  parser has zero production call sites on all three ports**, so this is a contract round with no user-visible effect:
  **no subtitle became reachable and no playback is claimed.** Untouched by instruction: legacy `parseM3u`,
  `unionRow`/`union` dedupe, `primaryStream` semantics, the §51.2 ladder rule; no new numeric constant was introduced.
- **Review findings carried into assertions.** NB-1 index anchor resolves against the caller's array (two holed-array
  cases), NB-7 seen-set is a null-prototype map (one `__proto__` case), NB-4 the composer export surface is pinned by
  seven keys in declaration order, and §57.3(c)'s false comment at `live_source_composer.js:554-555` now states the
  real `player.js:457` wiring. Audit corrections recorded rather than hidden: the brief's `Sources/LiveTV/...` path is
  `Sources/Core/`, my own `playlist_parser.js:779` numeric pin became a symbol anchor after my insertion shifted it,
  and `live_source_composer.js:88-93` carried a stale no-production-call-site claim for the composer.
- **Committed Round C census prediction (all three ports, before any push of it).** webOS `# tests 264 / # suites 0 /
  # pass 264 / # fail 0 / # cancelled 0 / # skipped 0 / # todo 0`; Swift `==> live foundation assertions: 922
  (floor 833)` with `typecheck OK (54 files)` unchanged; Flutter `🎉 288 tests passed, 1 skipped.` with
  `No issues found!`. Quality and Build expected green on this content; the installer byte count is an observation,
  never a pin. A differing printed figure is the finding — `MIN_ASSERTIONS`, `LEDGER` and `EXPECTED_FILES` stay put.
- **Verification ceiling.** No local test, build, analyze, package, sign or render workload ran; GitHub Actions is the
  only record. `node --check` on the four touched JS files is **LOCAL syntax checking only** and proves nothing about
  behavior. All other confidence came from reading code and logs; every fixture expectation was derived by hand-tracing
  the three parsers rather than by running them. **Local runtime NOT VERIFIED; device behavior NOT VERIFIED.**
- **Ownership conflicts.** None. One writer; no teammate touched `Tests/`, `Sources/`, `flutter_app/`, `webos_app/`,
  `.github/` or the ledgers during the window.
- **Unresolved owner decisions (decisions, not failures).** The four §A items — internal Iran catalogue sourcing, the
  macOS count-only disclosure string, `automaticFailoverEnabled` as an active user-facing behavior, external
  provider/source probing — plus the §54 playback/UI/association items that Round C deliberately does not attempt, and
  the webOS in-place-`src` question that needs the owner's device.
- **Next exact action.** With the leader's go-ahead, push the Round C commits once and read the three hosted jobs
  against §59.7: webOS `# tests 264 / # pass 264 / # fail 0`, Swift `922 (floor 833)` with `54 files`, Flutter
  `288 tests passed, 1 skipped`. If a number differs, keep the printed value and correct the arithmetic in a new
  commit. Then Round C2 (§F) can consume the count field, and only a device run closes §C's residual question.
  Verdict unchanged: **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #109 settle (2026-11-30) - pushed head `699f517` lands webOS 264 and Swift 922 exactly, and the sole RED is one Dart name that was never in that file's scope

- **Branch, HEAD, last verified remote.** `ci/github-first-foundation`. One push in this window:
  `a20c831..699f517f28032db8563592e76452c94f81ad8c97` = Round C's `e45f40b` + `e183b3a`, §59's `efcb997`, §60's
  docs-only `699f517`. `git ls-remote origin` after it read `699f517f28032db8563592e76452c94f81ad8c97` (dev) and
  `6dfd925095b0090b623443f396388fd4d552db63` (`main`, unmoved). Local HEAD `728633a` plus these settle sections are
  committed and **UNPUSHED** on purpose; `09c26e5..a20c831` and `efcb997` were never amended or rewritten.
- **Run ids and terminal states.** CI `46348601570` completed/**failure** — webOS `141616665293`, macOS typecheck
  `141616664839`, metadata `141616665158`, Flutter `141616665349` **failure**, Live API `141616666330` skipped.
  Quality `46348601583` completed/success — `141616664808` version consistency, `141616665092` required NOTICE files,
  `141616665131` workflow lint, `141616665154` repository hygiene, `141616665160` dependency vulnerability scan,
  `141616665173` secret scan. Build `46348601572` completed/**failure** — green `141616665549` macOS arm64 build,
  `141616665845` webOS IPK, `141616665737` Windows release build, `141618354195` Windows installer install + smoke test,
  `141618354207` compatibility package, `141618354208` runtime smoke; red `141616665721` windows / Dart analyze and
  `141616665760` android APK+AAB, both at `Analyze`. Nothing pending when read.
- **Actual printed counts against §59.7.** webOS `# tests 264`, `# suites 0`, `# pass 264`, `# fail 0`,
  `# cancelled 0`, `# skipped 0`, `# todo 0` — **zero delta**, with the four new cases green (`ok 85`, `ok 205`,
  `ok 206`, `ok 207`). Swift `typecheck OK (54 files)` and `==> live foundation assertions: 922 (floor 833)` — **zero
  delta on both**. Flutter: no census line, because `Analyze` failed and `Test` was skipped, so the predicted
  `🎉 288 tests passed, 1 skipped.` stays an open prediction. Windows installer printed
  `CCloud-Windows-2.0.0-22-setup.exe (26648266 bytes)`, the `Add/Remove Programs entry`, `Window title: [CCloud]`, both
  `OK:` lines and `Legal files are SHA-256 byte-equal to the canonical repository copies (14 compared)`.
- **The RED, owned.** One diagnostic in three places: `Undefined name 'LiveCatalogStateCodec'` at
  `flutter_app/test/playlist_parser_test.dart:335:23`, then `1 issue found.` The symbol exists in
  `live_catalog_codec.dart`; my §59 audit verified existence instead of **visibility** — this test file imports
  `live_contracts.dart` and therefore sees only the `LiveCatalogMigration` façade it already uses to encode. Fix
  committed as `728633a`: read through `LiveCatalogMigration.migrate(document)`, which forwards to the same decode,
  needs no import, weakens nothing, and is line-neutral so no ledger citation moves.
- **§60 now on the record.** The independent review of `09c26e5..a20c831` returned **no blocking finding**. §57.4's
  guard sentence is superseded by a dated addendum: applied `in onVideoError` it degenerates to self-comparison
  (`player.js:299` has no attempt token; `:98` already replaced `P.currentSource`), so the hole would have stayed open
  under a ledger that read as fixed; the only real shape is a per-attempt listener inside `loadMedia` attached before
  `load()` at `:104`, and **no such code is written now** because no deterministic test can show the defect and no
  device evidence exists. Two harness notes — `:711`'s zero discriminating power (its only writer `player.js:92` uses
  the build-local overlay from `:25`, while `:708`–`:710`/`:712`/`:714`/`:715`+`:718`/`:720` carry the case) and the
  fake DOM's `textContent` accumulation (`:186`/`:190` append; the setter at `:245-248` never resets it) — are recorded
  as **queued for Round D**, deliberately unapplied so the test file's `:NNN` pins stay valid. §C reads
  **development-accepted and device-open**, never closed.
- **Ownership conflicts.** None. One writer; no teammate touched `Tests/`, `Sources/`, `flutter_app/`, `webos_app/`,
  `.github/` or the ledgers during the window.
- **Unresolved owner decisions.** Internal Iran catalogue sourcing; the macOS count-only disclosure string;
  `automaticFailoverEnabled` as an active user-facing behavior; external provider/source probing. Plus the §54 items
  beyond Round C — playback, rendition/variant association, subtitle UI, the webOS capability gate — and the device
  question behind §C.
- **NOT VERIFIED.** Dart's three new Round C cases and the Flutter census (never executed on a runner); any ladder
  behavior on a real TV or emulator; the in-place `src` reassignment path, left unguarded by decision; the two §60
  harness notes as fixed behavior. GitHub Actions remains the only evidence; `node --check` on touched JS was
  **LOCAL syntax checking only**.
- **Next exact action.** Next round: one push of `699f517..` (`728633a` plus these sections), then read Flutter
  `Analyze` → `No issues found!` and `Test` → `🎉 288 tests passed, 1 skipped.`, confirming webOS `264` and Swift
  `922 (floor 833)` / `54 files` did not drift. A differing printed figure is the finding; floors never move to absorb
  it. Then Round D: the two harness notes with symbol anchors, and §F's Round C2 design checkpoint. Verdict:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #112 — one push round, Flutter restored, §62 settle (2026-11-30) — CLOSED GREEN on the hosted head, ledger commits held locally

- **Branch / HEAD / remote at handoff.** Branch `ci/github-first-foundation`. The round's single push moved remote dev
  from `699f517f28032db8563592e76452c94f81ad8c97` to `66e2649e02884d9ddef9f9ae8e3747dce6694aa2`
  (`699f517..66e2649` = `728633a` one-line Dart repair + `66e2649` §61 ledgers). `main`
  `6dfd925095b0090b623443f396388fd4d552db63`, untouched. Working-tree HEAD after this record is a **local, unpushed**
  commit holding §62; the round's push budget was already spent and no second push was made.
- **Terminal hosted status, read after confirming nothing was pending.** CI `46350931318` success; Quality
  `46350931360` success (six jobs); Build `46350931374` success (eight jobs, `141624044968`, `141624045211`,
  `141624045290`, `141624045370`, `141624045444`, `141625897455`, `141625897511`, `141625897703`). Full per-job ids and
  the predicted-vs-printed table are in §62.2 of `docs/reports/PENDING_WORK_COMPLETION_PLAN.md`.
- **Predictions versus printouts: all six deltas zero.** `No issues found!`, `🎉 288 tests passed, 1 skipped.`, webOS
  `264/0/264/0` with suites/cancelled/skipped/todo all `0`, Swift `typecheck OK (54 files)` and
  `==> live foundation assertions: 922 (floor 833)`, six Quality jobs green, eight Build jobs green with the installer
  proof lines. The arithmetic in §59.7 therefore closed on the second attempt with no correction commit needed, and no
  floor, `MIN_ASSERTIONS`, `EXPECTED_FILES` or ceiling `LEDGER` entry moved.
- **Newly hosted-executed.** Dart's three Round C cases (`a rendition-bearing document stays a channel list with its
  three rows`, `a counted rendition never becomes an address, a member or a source`, `a catalog encoded from the
  rendition parse holds no rendition reference`) now pass on a runner; Round C's non-carriage contract is hosted-evidenced
  on webOS, Swift and Dart. **Android artifacts exist again** for this head — artifact `release-Android-2.0.0-22`
  (id `15346382433`) with `CCloud-Android-2.0.0-22-internal-debug-signed.apk` and `.aab` — so the owner's Android phone
  and Android TV rows in the device matrix are installable. Internal debug-signed outputs only: no production signing,
  store upload, distribution label, or install performed by me.
- **Ownership conflicts: none.** One writer this round; no teammate touched `Tests/`, `Sources/`, `flutter_app/`,
  `webos_app/`, `.github/` or the ledgers. `docs/reports/DEVICE_VALIDATION_MATRIX.md` was **not** created (Test
  Engineer's deliverable, out of this round's scope).
- **Unresolved owner decisions (carried, not engineering failures).** Internal Iran playlist/catalogue inclusion; a
  macOS count-only disclosure message; `automaticFailoverEnabled` as an active user-facing behavior; authorization to
  probe external providers/sources. Preserved behavior on all four; no external probing performed.
- **NOT VERIFIED (carried forward in substance).** Every behavior on a real TV, phone, tablet or emulator — including
  the whole Android row this round only made installable; the in-place `switchChannel` stale-`error` question (no guard
  code written, §60.1); `rendererCapability` on any port; subtitle playback, rendition-to-variant association, subtitle
  UI and the webOS capability gate; the two §60.3/§60.4 harness notes, still **QUEUED for Round D, not applied**.
  GitHub Actions is the only record of execution; no local build, test, analyze, package, sign, render or lint workload
  ran this round — only Git reconciliation, diff arithmetic and read-only source inspection.
- **Next action.** One push of the §62 record commits in the next round, then Round D: apply §60.3 and §60.4 with symbol
  anchors, and write §F's Round C2 design checkpoint before any C2 code. Verdict unchanged:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**

## task #113 — docs-only push of `66e2649..ffe9615`, then the Round D harness slice applied locally (2026-11-30) — PUSH SETTLED GREEN, harness slice UNPUSHED

- **Branch / HEAD / remote at handoff.** Branch `ci/github-first-foundation`. Pushed range `66e2649..ffe9615`
  (`1c32bec`, `aefa8bf`, `8443c23`, `ffe9615`) — documentation only, four commits, no `Sources/`, `webos_app/`,
  `flutter_app/`, `Tests/`, `.github/`, manifest, workflow or dependency path. Remote dev
  `ffe9615351c245eff7016c4759b122bf1498d5c9`; `main` `6dfd925095b0090b623443f396388fd4d552db63`, never targeted. Local
  HEAD afterwards is **ahead by the unpushed** §63.1, §63.2 and harness-slice commits.
- **Completed SHAs and CI.** CI `46353525341`, Quality `46353525247`, Build `46353525329` — all `completed/success`,
  attempt 1. §63.1 carries the fifteen job ids actually read. **Predicted versus printed: zero delta on all six
  literals**, so §63.0's docs-only reasoning held; the new `DEVICE_VALIDATION_MATRIX.md` moved no gate, evidenced by the
  hygiene job's two empty `git ls-files | grep` predicates.
- **Actual test counts and failures (hosted, this head).** webOS `264` tests, `264` pass, `0` fail, `0` cancelled,
  `0` skipped, `0` suites, `0` todo. Flutter `288` passed and `1` skipped with `No issues found!`; the three Dart Round
  C rendition cases print as passes, so they are executed on every push rather than merely present. Swift
  `typecheck OK (54 files)` and `922` assertions against floor `833`. Windows installer proof lines reprinted, including
  the fourteen-file legal digest equality.
- **Artifacts for this head.** `release-Android-2.0.0-22` `15347636550`, `release-macOS-2.0.0-22` `15346864476`,
  `release-webOS-2.0.0-22` `15346299969`, `release-Windows-2.0.0-22` `15347054422`, `CCloud-windows-x64-setup`
  `15347810641`. Android stays internal debug-signed build output for device verification — no production signing, no
  store upload, no distribution label movement, no install performed by me.
- **Ownership conflicts: none.** `8443c23` is the project manager's authorship and was left byte-identical; the
  shared-checkout ledger appends stayed serialized (one writer this round).
- **Round D slice status.** §60.3 and §60.4 are **applied locally, unpushed**: `Tests/webos/live_player_failover.test.js`
  `4/4` changed lines with `wc -l` still `899`, so all `:NNN` citations hold. §60.4 makes the fake `innerHTML` setter
  reset `textContent`; §60.3 was rewritten against `#p-cur` because the duration slot is closure-local and therefore
  cannot discriminate the `liveMedia` guard, and the record states the rejected alternatives with their line costs.
- **Unresolved owner decisions (carried, not engineering failures).** Internal Iran playlist/catalogue inclusion; a
  macOS count-only disclosure message; `automaticFailoverEnabled` as an active user-facing behavior; authorization to
  probe external providers or sources. Nothing was decided on the owner's behalf and no probing occurred.
- **NOT VERIFIED (carried forward in substance).** All device behavior — every TV, phone, tablet and emulator row,
  including the Android row the artifacts merely make installable; the in-place `switchChannel` stale-`error` question,
  still with **no guard code written**; `rendererCapability` on any port; subtitle playback, rendition-to-variant
  association, subtitle UI and the webOS capability gate; and now the **edited webOS suite itself** — its green run and
  the claimed red-on-guard-removal behaviour are arguments from source until the next hosted push proves them.
  GitHub Actions remains the only record of execution; the only local checks were Git arithmetic, grep and
  `node --check` (LOCAL syntax checking).
- **Next action.** One push of the unpushed §63.1/§63.2 and harness commits, then read the webOS census against the
  prediction `264 / 264 / 0`; a differing printed value is the finding and never absorbed by moving a floor. Then Round
  D's persisted contract and §F's Round C2 design checkpoint. Verdict unchanged:
  **DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.**


## task #117 — one push round for `ffe9615..3289497`, §64 settled from terminal logs, review notes and both design checkpoints recorded (2026-11-30) — PUSHED RANGE GREEN, ALL SIX LITERALS AT ZERO DELTA, REMAINING LEDGERS LOCAL

- Pre-push reconciliation matched the brief exactly: dev `ffe9615351c245eff7016c4759b122bf1498d5c9`,
  `main` `6dfd925095b0090b623443f396388fd4d552db63` unmoved, porcelain clean, no other member's work in the checkout
  (`git status --porcelain` empty, per-file `git log -1` on staged paths), and zero pending or in-progress runs on the
  shared key. §64.0 was committed as `3289497` (`43/0`) before any hosted log for the new head was read.
- One push only: `ffe9615..3289497`. Post-push `ls-remote`: dev `3289497752481a6f768105473b918d8b57e84aa6`,
  `main` unchanged.
- Terminal states at that head: CI `46355837522`, Quality `46355837498`, Build `46355837487` — all
  `completed/success`, attempt 1, nineteen jobs total, no re-run needed.
- Predicted-vs-printed, all six deltas `0`: webOS `264/0/264/0/0/0/0`; Swift `typecheck OK (54 files)` and
  `==> live foundation assertions: 922 (floor 833)`; Flutter `No issues found!` and `🎉 288 tests passed, 1 skipped.`;
  Android artifact back (`release-Android-2.0.0-22` id `15348029541`); installer proof lines present. TAP stream:
  264 `# Subtest:` / 264 `ok` / 0 `not ok`; the §63.2 guard case prints `ok 162`, correcting §63.2's `ok 161` label
  (title is identity, index is not a pin).
- §64.1 records the executed evidence and its limit: green proves the assertions hold, not that they would fail without
  the `GEN` guard — the counterfactual stays an argument from source (`player.js:88`, `:90-93`, `:177-181`,
  `:495-501`). §64.2 carries NB-1/NB-2/NB-3 with every site re-read, including the correction that webOS does assert
  `primaryStream` at the composer seam while Swift and Dart assert it nowhere.
- §64.3 (`54945e5`, matrix `33/0` + plan `22/0`) adds the dated citation addendum to
  `docs/reports/DEVICE_VALIDATION_MATRIX.md`: four drifted sites corrected, nothing above the addendum edited, all 45
  grid cells still `Not tested`, no capability claim, no identifying text.
- §64.4/§64.5 (`f00b58b`, plan `130/0`) record the Round C2 §F design checkpoint and the Round D scoping note — no code.
  Two framing corrections are on the ledger: the byte ceiling returns before the master refusal on all three ports, so an
  oversize master reads `oversizedInput` rather than `unsupportedMediaManifest`; and the subtitle field is a source-record
  field, not a preference key, so it cannot move the count-only disclosure note (`refusalCount` filters one code).
- Append-only proof, deletion counts per commit: `3289497` `43/0`; `32c3527` `132/0`; `54945e5` `33/0` and `22/0`;
  `f00b58b` `130/0`; this entry's commit adds two record files. `EXECUTION_LOG.md` and `docs/reports/` show `0` deletions
  on every commit in the round.
- Not applied, queued: NB-3's shared-fixture one-liner (moves three hosted suites at once), the Swift
  decode-direction round-trip strengthening, all Round C2 parser/second-fetch code, all Round D field and disclosure
  code. `player.js` untouched; no `schemaVersion` change; no new webOS file; no `new URL`/`Blob`/`createObjectURL`/
  `TextEncoder`/`Date.now`; no external provider probing; no tag, release, signing, install or device operation; no
  `main` movement; no local build/test/analyze/package/render workload.
- NOT VERIFIED carried forward: every physical-device claim (macOS/AVPlayer, Android phone, Android TV D-pad, Windows
  libmpv, webOS H713) — all 45 matrix cells `Not tested`; subtitle playback on any port; the C2 stale-response and
  cancellation lifecycle; Round D cross-platform round-trip and migration behavior; and the guard-removal
  counterfactual for §C. §C stays development-accepted and device-open; §57.4's guard sentence stays superseded with no
  guard code written.
- Ownership conflicts: none observed. Unpushed local commits: `32c3527`, `54945e5`, `f00b58b`, plus this entry.
- Next action: one push of the local ledger range, confirm the same six literals repeat (nothing in that range is a
  suite input), then open Round D as two separate briefs — preferences first, source-record track list behind its own
  three-pin change.

```
STATE task#117 | branch ci/github-first-foundation | HEAD f00b58b(+ledger commit) | pushed 3289497 | main unmoved 6dfd925 | CI/Quality/Build 46355837522/46355837498/46355837487 all success | literals delta 0 x6 | unpushed 32c3527 54945e5 f00b58b | device NOT VERIFIED x45 cells
```


## task #119 — one push of `3289497..a6aed88` with three attribution qualifications and a line-neutral comment edit (2026-11-30) — PUSH SETTLED GREEN, SIX LITERALS AT ZERO DELTA, TWO LEDGER COMMITS LOCAL

- Pre-push gate, measured not inherited: dev `3289497…`, `main` `6dfd9250…` byte-identical, `git status --porcelain`
  empty, `total_count` `0` for `in_progress` and for `queued`. One push for the whole task; `cancel-in-progress` plus the
  workflow-keyed concurrency group (`ci.yml:39-41`, which omits `github.event_name`) makes a second push destroy this
  round's own evidence.
- HEAD after the push: `a6aed882818dd1d399551b50d06258c162002541`; re-read with `ls-remote` and matched against each
  run's `head_sha` rather than trusting `headRefOid`.
- Terminal states: CI `46358887657`, Quality `46358887702`, Build `46358887677` — all `completed/success`, attempt 1,
  nineteen jobs, ten artifacts. The predicted-vs-printed table in §65.1 shows **all six literals at delta 0**
  (webOS `264/0/264/0/0/0/0`, Swift `typecheck OK (54 files)` + `922 (floor 833)`, Flutter `No issues found!` +
  `🎉 288 tests passed, 1 skipped.`, Quality six green, Build eight green with the installer proof lines and the Android
  artifact restored as `15349009969`). Nothing was absorbed: no floor, `MIN_ASSERTIONS`, `EXPECTED_FILES`, ceiling
  `LEDGER` or fixture moved, and no assertion was weakened, skipped or deleted.
- New work this round was the Test Engineer's three qualifications, recorded in §65 with every site re-read by me:
  (1) the `#p-cur` half of `:711` is reached-as-RED only for the narrow un-guarded-`timeupdate` mutant, because full
  wrapper removal aborts the case at `:708` — so it extends coverage rather than certifying the case; (2) the
  `currentTime = 20` write at `:702` is load-bearing and is now self-documenting in the file via a `1/1` comment commit;
  (3) the `duration = 42` literal in `:721` is decorative on the live branch and stays, as a positive control.
- §65.0 (predictions) was committed **before** any hosted log for the new head was opened, and named its own falsifier:
  a census other than 264, or a suite other than 899 lines, would make the single comment line the cause and the printed
  value the finding. Neither happened. §65.1 also sharpens §64.0's census basis to `253 + 11 = 264`, pinned by
  `live_source_composer.test.js:296`.
- Completed SHAs this round: `554bf8b` (harness comment, `1/1`), `d24cace` (§65, `75/0`), `a6aed88` (§65.0, `55/0`) —
  pushed — then `adf9081` (§65.1, `71/0`) and `c2168c8` (§65.2, `36/0`) held locally, plus this entry's commit.
  Deletion count on `EXECUTION_LOG.md` and `docs/reports/` is `0` on every commit in the round.
- Carried forward: §C **development-accepted and device-open**; §57.4's guard sentence superseded with **no guard code
  written**; the counterfactual recorded as an **open method gap**, not a queued task (no runner has executed a guard-less
  product variant); NB-3's shared-fixture line and the Swift decode-direction round-trip strengthening queued; the two
  §64.4 parser defects restated as **contract** defects reachable only once the shared parser has a production call site,
  which it still lacks on all three ports.
- NOT VERIFIED, unchanged: all 45 device-matrix cells `Not tested`; real subtitle playback on no port;
  `rendererCapability`; Round D round-trip and migration behaviour; Round C2 stale/cancellation lifecycle; ASS/SSA;
  Persian/Arabic shaping; RTL and mixed RTL/LTR. Four owner decisions remain open (Iran catalogue, macOS disclosure copy,
  activating `automaticFailoverEnabled`, authorising external probing) and are owner decisions, not engineering failures.
- Boundaries honoured: no Round C2 code, no Round D code, nothing under `Tests/fixtures/`, no edit to `player.js` or
  under `webos_app/`, `Sources/`, `flutter_app/lib/`, `.github/`; no `schemaVersion` change, no new webOS file, no
  `new URL`/`Blob`/`createObjectURL`/`TextEncoder`/`Date.now`, no external probing, no tag/release/signing/install/device
  operation, no `main` movement. The only local check was `node --check` on the edited test file, disclosed as LOCAL
  syntax checking; GitHub Actions remains the only record of execution.
- Ownership conflicts: none. Porcelain empty before and after, and no other member's file entered the checkout.
- Next action: one push of the local ledger range (`a6aed88..`, §65.1 + §65.2 + these two records), re-read the same six
  literals, then open Round D as two separate briefs.

```
STATE task#119 | branch ci/github-first-foundation | HEAD c2168c8(+ledger commit) | pushed a6aed882818dd1d399551b50d06258c162002541 | main unmoved 6dfd925 | CI/Quality/Build 46358887657/46358887702/46358887677 all success | literals delta 0 x6 | unpushed adf9081 c2168c8 | device NOT VERIFIED x45 cells
```

## task #121 — one docs-only push of task #119's ledger tail, with §65.3 reconciling the leader's independent reconstruction (2026-12-01) — SIX TEST LITERALS AT DELTA 0, BUILD ANDROID LEG RED ON AN UPSTREAM ASSET FETCH

- Pre-push gate, measured not inherited: dev `a6aed882818dd1d399551b50d06258c162002541`, `main`
  `6dfd925095b0090b623443f396388fd4d552db63` byte-identical, `git status --porcelain` empty, `total_count` `0` for
  `in_progress` and for `queued`. One push for the whole task; `cancel-in-progress` plus the workflow-keyed concurrency
  group (`ci.yml:39-41`, which omits `github.event_name`) makes a second push destroy this round's own evidence.
- Pushed head: `2306f8347110bdeb7f86d8c3776f99b47322cdd0` (`a6aed88..2306f83`, five commits), re-read with `ls-remote`.
  The range is **three paths, all ledgers**: plan `258/0`, `EXECUTION_LOG.md` `44/0`, `OVERNIGHT_EXECUTION_STATE.md`
  `49/0`; `git diff -U0` ledger-deletion count `0` per commit; zero files under `webos_app/`, `Sources/`,
  `flutter_app/`, `Tests/`, `.github/`, `scripts/`. `main` did not move.
- §65.3 reconciliation, appended rather than written over: the leader's reconstruction matched §65.1 on the pushed
  range, `main`, all three run ids, the three job ids he named, both TAP titles, `player.js` byte-identity and the clean
  porcelain. His one error is the local state — HEAD `1d6a2ab…` with **three** unpushed commits, not `c2168c8` with two
  — and it came from my own `STATE` line, which cannot name the commit that carries it. §65.3 also states the general
  rule: a round's settle and standing records are always local when it reports, so an unpushed ledger tail is a property
  of pre-declare-then-read, not a delivery defect.
- Terminal states: CI `46563574248` and Quality `46563574142` `completed/success`, Build `46563574265`
  **`completed/failure`**, all attempt 1, nineteen jobs, **nine** artifacts. Predicted vs printed (§66.1): webOS
  `264/0/264/0/0/0/0` (264 `# Subtest:` lines, 264 `ok` rows, 0 `not ok`), Swift `typecheck OK (54 files)` +
  `922 (floor 833)`, Flutter `No issues found!` + `🎉 288 tests passed, 1 skipped.`, Quality six green, guard rows
  `ok 161`/`ok 162` by title — **five of six literals at delta 0**. Build printed **seven of eight** green.
- The Android leg `142356851894` failed in Gradle configuration of a third-party package, not in our code:
  `media_kit_libs_android_video-1.3.8/android/build.gradle:83` fetching upstream
  `media-kit/libmpv-android-video-build` `v1.1.7` → `default-arm64-v8a.jar`, HTTP **618** from GitHub's release-asset
  CDN inside the signed URL's own validity window. Range cannot have caused it (`pubspec.lock` and `flutter_app/android`
  byte-unchanged; pin `1.3.8` at both heads), and job `141649279030` at `a6aed88` downloaded the same four `v1.1.7`
  assets — including this jar — with zero `BUILD FAILED` on the same Flutter `3.47.8`, JDK `17.0.21`, NDK `r28c`.
  Consequences: `release-Android-2.0.0-22` is **absent** at this head, `a6aed88` is the last hosted-green Android head,
  and `2306f83` is **not release-eligible**. §66.0's "ten artifacts restored" prediction was wrong and §66.1 owns it.
- Windows evidence held in full: `Add/Remove Programs entry: name=[CCloud 2.0.0 (build 22)] version=[2.0.0]`,
  `Window title: [CCloud]`, `OK: ccloud.exe started, owns a visible window titled CCloud, and stayed alive.`,
  `OK: setup.exe installed CCloud and the installed binary passed the launch smoke test.`, `Legal files are SHA-256
  byte-equal to the canonical repository copies (14 compared)`. Installer bytes `26647312` (`26647658` at `a6aed88`,
  `26647614` at `3289497`) and the analyze `ran in 12.0s` are non-pins.
- No ratchet moved and no restraint was broken: no second push, no `gh run rerun`, no history rewrite, no
  `MIN_ASSERTIONS`, `EXPECTED_FILES`, ceiling `LEDGER`, assertion floor or fixture change, no assertion weakened, skipped
  or deleted.
- Carried forward, unchanged: §C **development-accepted and device-open**; §57.4's guard sentence superseded with **no
  guard code written**; the guard counterfactual an **open method gap**, not a queued task; NB-3's shared-fixture line
  and the Swift decode-direction round-trip strengthening queued; the two §64.4 parser defects restated as **contract**
  defects reachable only once the shared parser has a production call site, which it still lacks on all three ports.
- NOT VERIFIED, unchanged: all 45 device-matrix cells `Not tested`; real subtitle playback on no port;
  `rendererCapability`; Round D round-trip and migration behaviour; Round C2 stale/cancellation lifecycle; ASS/SSA;
  Persian/Arabic shaping; RTL and mixed RTL/LTR. Four owner decisions remain open (Iran catalogue, macOS disclosure copy,
  activating `automaticFailoverEnabled`, authorising external probing) and are owner decisions, not engineering failures.
- Boundaries honoured: no code of any kind — no `Sources/`, `webos_app/`, `flutter_app/`, `Tests/`, fixture, workflow,
  manifest, `pubspec` or CMake edit; `player.js` untouched; no `schemaVersion` change, no new file, no tag, release,
  signing, install or device operation; no external IPTV provider probing; nothing done in the owner's authenticated
  session or the installed Mac app; no local build, test, analyze, package or render workload — and none was needed,
  since no source file changed, so `node --check` was not even run. GitHub Actions remains the only record of execution.
- Ownership conflicts: none. Porcelain empty before and after, no other member's file entered the checkout, and no run
  was in flight when I pushed.
- Next action: one push of this round's tail (§66.1 + these two records), **treated primarily as the Android-leg retry**
  — a green leg there proves transience, a second consecutive RED promotes it to a dependency-availability slice needing
  `.github/` changes and owner authorisation — then open Round D as two separate briefs.

```
STATE task#121 | branch ci/github-first-foundation | pushed 2306f8347110bdeb7f86d8c3776f99b47322cdd0 | main unmoved 6dfd925 | CI 46563574248 success, Quality 46563574142 success, Build 46563574265 FAILURE (android 142356851894, upstream HTTP 618) | literals delta 0 x5, Build −1 job | artifacts 9, release-Android absent | unpushed after 2306f83: c409dd5 (§66.1) + this entry's commit, which cannot name itself | device NOT VERIFIED x45 cells
```


## task #123 — one ledger-only push (`2306f83..e1aa723`) as the Android-step retry: Android restored, Windows release build red on the same upstream asset-fetch class (2026-12-01) — FIVE LITERALS AT DELTA 0, ONE BUILD LEG RED

- Pre-push gate, measured not inherited: dev `2306f8347110bdeb7f86d8c3776f99b47322cdd0`, `main`
  `6dfd925095b0090b623443f396388fd4d552db63`, `git status --porcelain` empty, `total_count` `0` for `in_progress` and for
  `queued`. §66.2.0 committed before any hosted log for the new head, then exactly one push
  `2306f83..e1aa7233f4fb8b6e1316e3683216e42f34256422`, verified with `ls-remote`. No `gh run rerun`, no second push.
- The range is three paths, all ledgers: plan `190/0` (= `131` §66.1 + `59` §66.2.0), `EXECUTION_LOG.md` `54/0`,
  `OVERNIGHT_EXECUTION_STATE.md` `61/0`; per-commit ledger deletions `0` (`c409dd5`, `252f3c0`, `e1aa723`); zero files
  under `webos_app/`, `Sources/`, `flutter_app/`, `Tests/`, `.github/`, `scripts/`. The suite is still `899` lines.
- Numstat correction accepted against my own re-measurement: the #121 tail is **three** files including plan `131/0`,
  not the «`54/0` + `61/0`» my #121 answer emphasised (that was `252f3c0` alone). Recorded in §66.2 by append; the
  delivered answer is not rewritten.
- Hosted terminal states, attempt 1: CI `46566690341` `completed/success`, Quality `46566690397` `completed/success`,
  Build `46566690485` **`completed/failure`**. Five test-side literals at **delta 0**: webOS
  `264/0/264/0/0/0/0` (264 `# Subtest:`, 264 `ok`, 0 `not ok`), guard rows `ok 161`/`ok 162` by title, Swift
  `typecheck OK (54 files)` + `922 (floor 833)`, Flutter `No issues found!` + `🎉 288 tests passed, 1 skipped.`, Quality
  six green.
- **Android branch resolved green ⇒ transience proven.** Job `142367317730` downloaded the same four upstream
  `media-kit/libmpv-android-video-build` `v1.1.7` assets that failed at `2306f83` (including `default-arm64-v8a.jar`,
  HTTP 618) and printed the full proof set: `applicationId=com.ccloud.ccloud versionName=2.0.0 versionCode=22`,
  `ok: APK manifest contains android.software.leanback`, `ok: APK badging contains leanback-launchable-activity`,
  `ok: merged manifest contains @drawable/tv_banner`, `APK/AAB legal assertions passed: 14 files per package`.
  Artifact **`release-Android-2.0.0-22` id `15449361331`** restored (`126541434` bytes, non-pin).
- **Windows leg is now the red one, same failure class.** `142367317873` failed at
  `media_kit_libs_windows_video/windows/CMakeLists.txt:43` from `download_and_verify` (`:77`) with
  `mpv-dev-x86_64-20230924-git-652a1dd.7z` → `Integrity check failed, please try to re-build project again.` Three
  downstream legs (`142368092933`, `142368093251`, `142368094681`) are `completed/skipped`, not independent failures, so
  only three artifacts exist here and **no Windows artifact**. Last head with the complete Windows installer
  install-and-launch proof remains `2306f83`; last head with both Windows and Android proofs remains `a6aed88`.
- **Pre-declaration defect I own.** §66.2.0 tied the Build heading to the Android leg alone, so its pre-authorised
  `DEVELOPMENT BUILDS VERIFIED` heading did not apply and was not used. §66.2 also states that two consecutive red Build
  runs are **not** proof of non-transience — the same leg never failed twice, and Android recovered on its first retry.
- Carried forward, unchanged: §C **development-accepted and device-open**; §57.4 superseded with **no guard code
  written**; `player.js` byte-unchanged; the guard counterfactual an **open method gap**; NB-3 and the Swift
  decode-direction round-trip strengthening queued; the two §64.4 parser defects restated as **contract** defects with
  zero production call sites on all three ports.
- NOT VERIFIED, unchanged: all 45 device-matrix cells `Not tested` (the Android rows are installable-at-this-head again,
  which is not the same as installed); real subtitle playback on no port; `rendererCapability`; Round D round-trip and
  migration; Round C2 stale/cancellation lifecycle; ASS/SSA; Persian/Arabic shaping; RTL and mixed RTL/LTR.
- Owner decisions pending, recorded not acted on: the four standing ones (internal Iran catalogue, macOS count-only
  disclosure copy, activating `automaticFailoverEnabled`, authorising external source probing) **plus two opened by this
  round** — (1) vendoring/caching the `media_kit` `libmpv` assets instead of fetching them at build time, (2) a bounded
  retry on the Android/Windows legs in `.github/`. Both touch workflow files, so both are outside a docs-only round.
- Boundaries honoured: no code, test, fixture, workflow, manifest, `pubspec` or CMake edit; `main` unmoved; no tag,
  release, signing, install or device operation; no external provider probing; nothing in the owner's session or the
  installed app; no local build/test/analyze/package workload and no `node --check` (nothing to check — no source file
  changed). GitHub Actions remains the only record of execution.
- Ownership conflicts: none. Porcelain empty before and after; no other member's file entered the checkout; no run was
  in flight when I pushed.
- Next action: one push of this round's tail (`e1aa723..` — §66.2 `9c12007` plus these two records), which doubles as a
  free retry of the Windows leg on an unchanged tree; then Round D as two separate briefs.

```
STATE task#123 | branch ci/github-first-foundation | pushed e1aa7233f4fb8b6e1316e3683216e42f34256422 | main unmoved 6dfd925 | CI 46566690341 success, Quality 46566690397 success, Build 46566690485 FAILURE (windows 142367317873, upstream 7z integrity check; android 142367317730 RESTORED) | literals delta 0 x5 | artifacts 3 (Android 15449361331 restored, macOS, webOS; no Windows) | unpushed after e1aa723: 9c12007 (§66.2) + this entry's commit, which cannot name itself | device NOT VERIFIED x45 cells
```

## task #127 — task #126's evidence closed from terminal hosted logs only, with no push and no new code (2026-12-01) — TWO OF THREE CENSUS LITERALS EXACT, ONE DART CASE RED AND REPAIRED LOCALLY, LEDGER TAIL UNPUSHED

- **Run terminality, established first.** CI `46589995617` `completed/failure`, Build `46589995728`
  `completed/failure`, Quality `46589995654` `completed/success`, all at
  `head_sha = 51ddc6591ca03f6d4d43b2e9636688acd0a5131b`. No duration and no partial log was used as a proxy for a state.
  `git ls-remote`: dev `51ddc65`, `main` `6dfd925…` unmoved; porcelain empty before and after.
- **webOS and Swift repeated their pre-declared numbers exactly.** `# tests 273 / # suites 0 / # pass 273 / # fail 0 /
  # cancelled 0 / # skipped 0 / # todo 0` with 273 `# Subtest:` rows, 273 `ok` rows and zero `not ok`
  (job `142445207992`, lines 1550-1557), and `typecheck OK (54 files)` +
  `==> live foundation assertions: 971 (floor 833)` (job `142445207926`, lines 293 and 326). All seven new webOS guards
  printed `ok` by title — `ok 27`, `ok 28`, `ok 29`, `ok 120`, `ok 121`, `ok 122`, `ok 123` — and task #124's pair moved
  from `ok 115`/`ok 116` to `ok 118`/`ok 119` with identical titles, which §68.0 explicitly did not pin.
- **The one RED is a Dart test precondition, and it cost a Build leg.** `142445207564`:1462 prints
  `294 tests passed, 1 failed, 1 skipped.` against the declared `295 tests passed, 1 skipped`; the failing case is
  `association a merge carries the caption list, and the re-parented record still spells eighteen fields`, which threw
  `Invalid argument(s): ChannelIdentityError.unknownPreferredLogicalChannel` because its state used `_state(...)`'s empty
  `logicalIdByMemberId` default while `associateChannels` requires the preferred ID to be a key of that map
  (`channel_identity.dart:201`). The same line then failed Android step 12 `Test` (`build-android.yml:150`) in
  `142445208905`. No floor, pin or assertion was weakened; `2cc72a2` (`9/0`, test-only, unpushed) states the map, and the
  retest is **NOT VERIFIED** until the next round's push.
- **Android attribution corrected against my own assignment.** §68.0(b) allowed the upstream-availability class only on a
  matching signature; this signature is my test, so the round owns a code-side finding and the known class is
  **neither witnessed nor refuted** at this head, because the `media_kit`/`libmpv` fetch sits in the skipped steps 13-14.
  The class's witnesses remain `2306f83` HTTP 618 and the Windows `mpv-dev` `Integrity check failed`; `df78814`'s Android
  job `142394821828` stays `completed/success`. No re-run, no `.github/` edit, no vendoring, no retry policy — both
  mitigations are owner decisions and stay pending.
- **Artifacts actually printed at this head: nine on Build, zero on CI.** macOS `release-macOS-2.0.0-22` `15459345735`,
  webOS `release-webOS-2.0.0-22` `15457729072`, Windows `release-Windows-2.0.0-22` `15459042920`,
  `CCloud-windows-x64` `15459490881`, `CCloud-windows-x64-setup` `15459097856`, `CCloud-windows-x64-compat`
  `15458514916`, plus three evidence artifacts. **`release-Android-2.0.0-22` is absent**, so the last Android-installable
  head remains `df78814` at artifact `15452636870` (`126543631` bytes). The Windows installer install-and-launch proof
  survives with attribution — `OK: setup.exe installed CCloud and the installed binary passed the launch smoke test.` at
  `142447654928`:268 and the launch line at `:267`, `142447655169`:161, `142447655006`:460 — and the Skia
  compatibility-package leg is green again on a tree that changed.
- **Method gaps recorded, not papered over.** §68.1(f)'s falsifiability map is **INFERRED / STATIC**: no mutation witness
  was executed, because the GitHub-only mandate bans local workload replay. Two structural gaps it produced: Swift's
  re-parent carry cannot be deleted (`LiveTVChannelIdentity.swift:185-189` is a struct value copy) and the composer's
  Dart carrier `_retarget` (`live_source_composer.dart:314-337`, field at `:336`) has **no hosted guard at all**. A premise
  of the assignment was also wrong: `_unionRow`, `rowForChannel` and `unionRow` carry no caption field, since the row
  shape holds only stream URLs and display fields, so there is nothing there to guard. A hosted mutation-witness round is
  described as a queued proposal and was not implemented.
- **Interop unchanged.** `Tests/fixtures/**` has zero paths in `df78814..51ddc65`, so cross-port byte-level interop of
  `subtitleTracks` and of the preference pair stays **NOT VERIFIED**; the shared-fixture round is queued, unstarted.
- **Do-not-touch, re-verified read-only:** `Tests/fixtures/**` byte-frozen; `MIN_ASSERTIONS=833` at
  `Tests/live-foundation/run.sh:85`; `EXPECTED_FILES` at `Tests/webos/language_ceiling.test.js:197` with assertions at
  `:335`/`:340`, file in no range commit; `schemaVersion` still `1` (`live_catalog_codec.dart:40`,
  `live_contracts.dart:445`); `webos_app/app/js/player.js`, every UI, network, manifest and dependency file untouched;
  zero Persian copy added to any production path; no tag, release, signing, install or device operation; no external probe;
  no local build/test/analyze/package workload and no `node --check` this round.
- Carried forward, unchanged: §C **development-accepted and device-open**; §57.4 superseded with no guard code; the two
  §64.4 parser defects still unfixed contract defects with zero production call sites; `rendererCapability`, ASS/SSA,
  shaping and RTL all **NOT VERIFIED**; 45 device-matrix cells `Not tested`.
- **Next action.** One push of `51ddc65..` — `2cc72a2` plus §68.1 and these two records — preceded by its own pre-declared
  literals (`295 tests passed, 1 skipped`, `# tests 273`, `971 (floor 833)`, and the Android step returning with
  `release-Android-2.0.0-22` printed); then the shared-fixture interop round; then the parser round §54.4 still owes.

```
STATE task#127 | branch ci/github-first-foundation | no push (round's push spent on df78814..51ddc65) | remote dev 51ddc65, main unmoved 6dfd925 | CI 46589995617 FAILURE (flutter 142445207564, one Dart case), Quality 46589995654 success 6/6, Build 46589995728 FAILURE (android 142445208905 step 12 Test = same Dart defect, NOT upstream class; macOS/webOS/windows-release/installer/Skia/runtime all success) | literals: webOS 273 MATCH, Swift 971 + 54 files MATCH, flutter analyze MATCH, Flutter census 294+1+1 MISMATCH | artifacts 9, release-Android absent so last Android-installable head is df78814 (15452636870) | local unpushed: 2cc72a2 (9/0, test-only) + this round's three ledger appends | falsifiability INFERRED/STATIC, no mutation run | interop NOT VERIFIED, fixtures byte-frozen | device NOT VERIFIED x45 cells
```

## task #128 — one fast-forward push of `51ddc65..06b5818` carrying the Dart repair and §68.1, then the §69.1 hosted settle (2026-12-01) — ONE PUSH, FOUR OF FOUR §69.0 LITERALS MATCH, ANDROID INSTALLABLE HEAD NOW `06b5818`, SETTLE TAIL UNPUSHED

- **Gate and push, in that order.** Remote dev `51ddc6591ca03f6d4d43b2e9636688acd0a5131b`, `main`
  `6dfd925095b0090b623443f396388fd4d552db63`, porcelain empty, chain `06b5818 ← 2cc72a2 ← 51ddc65`, numstat log `59/0` /
  state `60/0` / plan `181/0` for `06b5818` and `channel_identity_test.dart 9/0` for `2cc72a2`, range = four paths with
  zero deletions. Then exactly one fast-forward push, no force, no rerun, no `workflow_dispatch`; post-push dev
  `06b58188a2406e2440fab034c098c5396c5d8d86`, `main` unmoved. The §69.0 pre-declaration was inside the pushed range
  (plan `:7619-7624`) before any runner started, which is why these four literals mean something.
- **Attribution is job-level.** CI `46593637433`, Quality `46593637456`, Build `46593637421` — all
  `completed/success` at `head_sha = 06b5818…`; 19 jobs (5 + 6 + 8) all terminal, 18 `success` and
  `Live API verification` `142457289428` `completed/skipped`. No number was quoted from an in-flight job and none from a
  run-level state used as a proxy for one.
- **Settled literals, with job and line.** Flutter `🎉 295 tests passed, 1 skipped.` at `142457287229`:1451 and again on
  the Android leg at `142457287979`:1713; base `294 + 1` against the previous head's
  `294 tests passed, 1 failed, 1 skipped.` at `142445207564`:1462 / `142445208905`:1694; webOS `1..273` and
  `# tests 273 / # suites 0 / # pass 273 / # fail 0 / # cancelled 0 / # skipped 0 / # todo 0` at `142457287165`:1550-1557
  (273 `# Subtest:`, 273 `ok`, 0 `not ok`); Swift `typecheck OK (54 files)` `142457287183`:293 and
  `==> live foundation assertions: 971 (floor 833)` at `:326`; Android artifact `release-Android-2.0.0-22` printed at
  `142457287979`:2253 with `Artifact ID 15461002150` at `:2301`. All four §69.0 predictions: **MATCH**. Guards are carried
  by title, never ordinal, in §69.1 — nine webOS caption-guard titles with their log lines and the Dart
  `association a merge carries the caption list, and the re-parented record still spells eighteen fields` green at
  `142457287229`:1189 / `142457287979`:1663.
- **New capability this round bought.** The eighteen-field Dart pin (`channel_identity_test.dart:687`, plus `:689` and
  `:691`) had never executed on a runner at `51ddc65` because the case threw first
  (`ChannelIdentityError.unknownPreferredLogicalChannel`, `142445207564`:1195). It now runs hosted on two legs, so the
  Dart writer's eighteen-key shape and the merge-carry of a non-empty caption list are runner-executed facts. Still no
  device claim.
- **Installable heads.** Android advances `df78814` (`15452636870`, `126543631` bytes, job `142394821828`) → `06b5818`
  (`15461002150`, `126534905` bytes, job `142457287979`); leanback, `@drawable/tv_banner`, badging and the 14-file legal
  assertion all printed (`:2201`, `:2211`, `:2216`, `:2218`), `versionName=2.0.0 versionCode=22` at `:2196`, and the
  annotation still says signing secrets are absent — internal/debug-signed, not a production release. Artifacts: Build
  `10`, CI `0`, Quality `0`. Windows installer proof intact: `OK: setup.exe installed CCloud and the installed binary
  passed the launch smoke test.` at `142459806168`:268 and the window-owns-title line at `:267`, `142459806209`:458,
  `142459806244`:161.
- **Open, deliberately unresolved.** (a) The upstream asset-access class: this head's fetch/build steps ran clean
  (`✓ Built … app-release.apk` :1877, `✓ Built … app-release.aab` :1938, zero failure signatures), which is one green
  pass on an unchanged dependency set — not a fix, not a refutation; retry policy stays an owner decision. (b) `_retarget`
  (`flutter_app/lib/core/live_source_composer.dart:314-337`, field at `:336`) is the composer's only caption carrier and
  still has **no hosted guard**, so deleting `:336` would leave the hosted suite green — the cheapest real coverage
  addition available to the next round.
- **Unchanged:** behavior identical in `51ddc65..HEAD` (only a test precondition changed); interop **NOT VERIFIED**,
  `Tests/fixtures/**` in no range commit; falsifiability **INFERRED/STATIC**, no mutation run; `MIN_ASSERTIONS=833`
  (`Tests/live-foundation/run.sh:85`), `EXPECTED_FILES` (`Tests/webos/language_ceiling.test.js:197`), `schemaVersion` `1`
  all unmoved; no `.github/`, no UI wiring, no persisted key, no Persian copy added; `rendererCapability`, ASS/SSA,
  shaping, RTL **NOT VERIFIED**; 45 device cells `Not tested`; §C development-accepted and device-open.
- **Next action.** Push this §69.1 tail with its own new pre-declaration in the same commit, then the shared-fixture
  interop round §54.4 owes, then the parser round.

```
STATE task#128 | branch ci/github-first-foundation | one push only, fast-forward 51ddc65..06b5818, remote dev now 06b58188a2406e2440fab034c098c5396c5d8d86, main unmoved 6dfd925 | CI 46593637433 success, Quality 46593637456 success, Build 46593637421 success, 19/19 jobs terminal (18 success, Live API verification 142457289428 skipped), head_sha attribution proven | §69.0 literals 4/4 MATCH: flutter 295 passed 1 skipped (142457287229:1451, 142457287979:1713) over base 294+1 (142445207564:1462 / 142445208905:1694), webOS 273/273/0 fail (142457287165:1550-1557), swift 971 floor 833 + typecheck 54 files (142457287183:326, :293), android restored release-Android-2.0.0-22 (142457287979:2253, artifact 15461002150, 126534905 bytes) | Android-installable head df78814 -> 06b5818 | artifacts Build 10 / CI 0 / Quality 0 | windows installer+launch proof intact (142459806168:267-268, 142459806209:458, 142459806244:161) | eighteen-field Dart pin now hosted-executed (channel_identity_test.dart:687/689/691, case green at 142457287229:1189 and 142457287979:1663) | open: _retarget live_source_composer.dart:336 carrier still has NO hosted guard; upstream asset class intermittent, one clean pass this head is not a fix | falsifiability INFERRED/STATIC, no mutation run | interop NOT VERIFIED, fixtures byte-frozen | device NOT VERIFIED x45 cells | local unpushed tail per §65.3: this §69.1 commit (three ledger appends, zero deletions)
```

## task #126 round §70 — §70.0 pre-declaration for one push of `06b5818..HEAD`: three reviewer guards, one shared caption-recipe vector fixture read by all three suites (2026-12-01) — EVERY LITERAL WRITTEN BEFORE ANY LOG FOR THE NEW HEAD EXISTS

- **One commit, one push, one settle tail.** `06b5818..HEAD` carries `3074f30` (§69.1, already committed as
  `63/0` + `52/0` + `125/0` = 240 insertions and zero deletions — not the `+235` this round's brief carried, and not
  re-committed, because that would be a rewrite) plus this round's commit. Fast-forward only, no force, no second push, no
  rerun, no `workflow_dispatch`: any further push to this branch cancels the in-flight runs and destroys the round's
  attribution. `main` must stay `6dfd925095b0090b623443f396388fd4d552db63`.
- **What changed, in five paths.** `Tests/live-foundation/main.swift 108/9` (nine deletions: eight comment lines and one
  tuple re-emitted with a trailing comma), `Tests/webos/channel_identity.test.js 54/0`,
  `flutter_app/test/live_contracts_test.dart 81/0`, `flutter_app/test/live_source_composer_test.dart 150/0`, and the new
  `Tests/fixtures/subtitle-tracks/recipe_vectors.json` at 74 lines. No `Sources/**`, no `flutter_app/lib/**`, no
  `webos_app/**`, no `.github/`, no `version.json`, no existing fixture byte.
- **§68.1's Flutter item is closed on evidence already transcribed in §69.1.** The eighteen-key pin
  (`channel_identity_test.dart:687`, `:689`, `:691`) ran hosted at `06b5818` on two legs, green at `142457287229`:1189 and
  `142457287979`:1663. A dated addendum at the end of §68.1 says so; the historical sentence was not edited.
- **G1 shipped as STATIC field-completeness, because the runtime drive is unreachable.** `_retarget`
  (`live_source_composer.dart:314`, caption field `:336`) and `_mergeState` (`:225`) are private, the public surface
  (`:90`, `:100`) returns `LiveTvChannel` rows that carry no caption field, and `builtin_catalog_adapter.dart:96-110`
  mints empty lists, so a `@visibleForTesting` seam (owner decision) is the only runtime route. The guard compares
  `_retarget`'s constructor argument names with the keys `LiveCatalogMigration.encode` emits, pins eighteen, pins
  `subtitleTracks` present, and pins every non-override value to `source.<name>`. Dart-only gap, by evidence:
  `live_source_composer.js:224` uses `shallowCopy(source)` and `LiveSourceComposer.swift:232` mutates two fields on a
  whole-record copy.
- **G2 closed a different gap than the brief named.** The field-swap guard already exists at `main.swift:721-725`; what no
  port held was a layout pin, so `:756-767` derives `sub:` + `StableKeyHash.hash("s-tracks\nfas\n…")`, refuses the
  separator-withdrawn spelling, and refuses a newline moved inside one value. Derived, never transcribed.
- **G3 restored the fifth refusal row** `[{"trackId":7}]` / `a caption id that is not a string`, which
  `Tests/webos/live_contracts.test.js:694-698` and `flutter_app/test/live_contracts_test.dart:242-248` already carried.
- **I-1 is inputs-only, three readers, one push.** Six inert vectors and five single-field rules, with
  `vectorCount`/`ruleCount` self-stated and also pinned as literals by every reader; each reader pre-exists the parse with
  an exists-check, asserts purity and the `sub:`-over-32-lowercase-hex shape, applies each rule, and prints its digest.
  **No expected digest exists anywhere in the repository**: the mandate forbids computing one locally, so a later round
  pins cross-port equality from the three runner logs.
- **§70.0 literals.** webOS `1..274` / `# tests 274` / `# suites 0` / `# pass 274` / `# fail 0` / `# cancelled 0` /
  `# skipped 0` / `# todo 0` (`273 + 1`). Swift `==> live foundation assertions: 1001 (floor 833)` from `971 + 1 + 3 + 26`
  (`must` and `fail` do not increment) and `typecheck OK (54 files)` on both macOS legs. Flutter
  `🎉 297 tests passed, 1 skipped.` (`295 + 1 + 1`) in the CI job and the Android leg, `No issues found!` on all three
  analyze legs. Six `caption recipe vector <id> -> sub:<32 hex>` lines per suite instance (Swift, webOS, Dart twice),
  format and presence only. Ten Build artifacts under the unchanged ten names (`version.json` = `2.0.0`/`22`), CI `0`,
  Quality `0`. No ordinal pinned: `ok 71` for the new webOS title and `+1` for later files is an expected pattern, guards
  carried by title. Any miss is owned as a MISMATCH in §70.1 with the printed value.
- **Unchanged after this push, deliberately.** interop **NOT VERIFIED** (inputs fixture, no port reads another's document;
  §54.4 interop round unstarted, parser round owed); falsifiability **INFERRED/STATIC**, no mutation workload;
  `MIN_ASSERTIONS=833`, `EXPECTED_FILES`, `schemaVersion` `1`, eighteen source fields, eleven composer cases all unmoved;
  `rendererCapability`, ASS/SSA, shaping, RTL **NOT VERIFIED**; 45 device cells `Not tested`; owner decisions:
  `@visibleForTesting` seam, macOS UI wiring, persisted keys, disclosure copy, `libmpv` vendoring, bounded retry.

```
STATE task#126-s70 | branch ci/github-first-foundation | round §70 opens with §69.1 already committed as 3074f30 (240/0, not +235) | one commit, one fast-forward push 06b5818..HEAD, main must stay 6dfd925 | five paths: main.swift 108/9, channel_identity.test.js 54/0, live_contracts_test.dart 81/0, live_source_composer_test.dart 150/0, Tests/fixtures/subtitle-tracks/recipe_vectors.json 74/0 new | §68.1 Flutter eighteen-key pin CLOSED (142457287229:1189, 142457287979:1663) | G1 STATIC field-completeness only, runtime drive needs a @visibleForTesting seam (owner), _retarget live_source_composer.dart:336 still has no runtime guard | G2 layout pin derived not transcribed, field-swap guard already existed at main.swift:721-725 | G3 fifth refusal row restored | I-1 six vectors five rules, three readers, digests PRINTED not pinned | §70.0 literals: webOS 274 (273+1), swift 1001 floor 833 (971+1+3+26) + typecheck 54 files, flutter 297 passed 1 skipped (295+1+1) + No issues found!, 6 print lines per suite instance, Build artifacts 10 / CI 0 / Quality 0 | falsifiability INFERRED/STATIC, no mutation run | interop NOT VERIFIED, no existing fixture byte changed | device NOT VERIFIED x45 cells | §70.1 settle will be the new unpushed tail per §65.3
```


## task #126 round §70 — §70.1 settle: the push landed, seven of ten §70.0 literals hit exactly, the recipe agreement is now runner-proven on three ports, and one test-side reader defect is the whole RED

- **One push, attributed at job level.** `06b5818..24c04de` shipped as one commit; `git ls-remote` after it gives dev =
  `24c04de12c587d1c62f4a0ec8fa26007f698dd35` and `main` = `6dfd925095b0090b623443f396388fd4d552db63`, unmoved. All three
  runs carry `head_sha=24c04de…`. CI `46604148642` failure (webOS `142492531229` and macOS typecheck `142492540880`
  green, Flutter `142492531520` red), Quality `46604148626` six of six green, Build `46604148719` seven of eight green
  with only `142492532688` red.
- **MATCHes.** webOS `# tests 274` / `# pass 274` / `# fail 0` / `# suites 0` / `# cancelled 0` / `# skipped 0` /
  `# todo 0` at `142492531229:1562`-`1568` with 274 subtest and 274 `ok` rows and no `not ok`. Swift
  `==> live foundation assertions: 1001 (floor 833)` at `142492540880:389` plus `assertions: 1001` at `:388`, so the
  `971 + 1 + 3 + 26` increment-site enumeration was exact. `typecheck OK (54 files)` at `142492540880:350` and
  `142492532716:593`. `No issues found!` at `142492531520:1118`, `142492532688:1336`, `142492532632:306`. Twenty-four
  vector lines, six per instance, four instances. CI `0` and Quality `0` artifacts. Windows install proof at
  `142495631740:268`.
- **MISMATCHes, owned.** (1) Flutter printed `296 tests passed, 1 failed, 1 skipped.` at `142492531520:1484` and
  `142492532688:1714`, not the predicted `297 tests passed, 1 skipped.` — the collection is still 298, so both new tests
  ran and one failed. (2) §70.0(e)'s "eighteen distinct digest strings" is my arithmetic error: six distinct
  `vector → digest` strings, **five** distinct values, because the fixture's `equal` rule is supposed to collapse two
  vectors. (3) Build carries **nine** artifacts, not ten; `release-Android-2.0.0-22` never uploaded because the Android
  leg went red — a mechanism §70.0(f) named and then failed to condition its own count on.
- **The RED is this round's own test code, and it failed closed.** `the re-parenting copy carries every persisted field,
  including the caption list` threw `Bad state: the copy list has a line this guard cannot read as a field pair:
  "hannelSourceRecord("` from `_retargetCarriedFields` (`test/live_source_composer_test.dart 573:7`, called at `:500`) on
  both legs: the helper sliced from `open + 1` (one char after the constructor's `C`) instead of after the argument-list
  parenthesis. No product path is in the range; the fix is one line and must keep the reader strict.
- **Cost of that RED.** G1 is undelivered — its carried-field comparison, eighteen-key assertion and codec round-trip
  never executed, so `_retarget` (`live_source_composer.dart:314-337`, field at `:336`) still has no hosted guard and the
  §69.1 coverage gap stays open; G1's status drops to "observed to fail closed on an unparseable line". The
  Android-installable head remains `06b5818`, and CI on `ci/github-first-foundation` is red until the repair push.
- **Gain of that push.** G2 and G3 ran hosted green, and cross-port recipe equality is now runner-observed: Swift, webOS
  and Dart (twice) printed identical strings — `sub:33d62033d9f8c49fe13b744966e30083` for both `absent-optionals` and
  `empty-spelling`, `sub:b8cc4d603d796c1c0f1b1de63bcde650` `language-only`,
  `sub:191f926e6f03680aec3355708db84f3e` `language-and-name`, `sub:5bb3315c13eeb838a3d8b8e66c1c47cc` `non-ascii-name`
  (the UTF-8 byte-hashing evidence), `sub:91b2d6a75fb3f3737a8604ed1289f5b7` `other-source`. Next round's phase-2 pin is
  transcription of these six lines from the runner record.
- **Order of operations now.** (1) one repair push for the Dart slice, re-predicting `297 tests passed, 1 skipped.` in
  both jobs and the ten-artifact Build inventory conditioned on a green Android leg; (2) I-1 phase 2, pin the six digests;
  (3) §54.4's parser round; (4) the owner's six decisions, including the `@visibleForTesting` seam.
- **Unchanged, deliberately.** `main` byte-identical; `MIN_ASSERTIONS=833`, `EXPECTED_FILES`, `schemaVersion` `1`,
  eighteen source fields, eleven composer cases unmoved (the eleven-case pin green at the drifted `main.swift:2825`);
  no pre-existing `Tests/fixtures/**` byte touched; interop **NOT VERIFIED**; falsifiability **INFERRED/STATIC**, no
  mutation workload; `rendererCapability`, ASS/SSA, shaping, RTL **NOT VERIFIED**; 45 device cells `Not tested`; local
  checks were syntax and arithmetic only and are disclosed as local.

```
STATE task#126-s70.1 | branch ci/github-first-foundation | pushed 06b5818..24c04de as one commit, dev now 24c04de12c587d1c62f4a0ec8fa26007f698dd35, main still 6dfd925 (byte-identical) | CI 46604148642 failure (Flutter job 142492531520 red, webOS 142492531229 + macOS typecheck 142492540880 green), Quality 46604148626 success 6/6, Build 46604148719 failure 7/8 (android 142492532688 red) | MATCHES: webOS 274 census exact (1562-1568), swift 1001 floor 833 exact (142492540880:388-389), typecheck 54 files x2, No issues found x3, 24 vector lines, CI/Quality artifacts 0/0, installer proof 142495631740:268 | MISMATCHES: flutter 296 passed 1 failed 1 skipped not 297/1 (142492531520:1484, 142492532688:1714); "eighteen distinct" is wrong, six strings five values; Build artifacts 9 not 10 (release-Android-2.0.0-22 absent, leg red) | RED cause: test-side slice from open+1 in _retargetCarriedFields, threw Bad state on "hannelSourceRecord(" (test:573 called at :500) — reader failed closed, no product path in range | G1 UNDELIVERED, _retarget:336 still no hosted guard, gap open | Android installable head STAYS 06b5818, CI red on dev | GAIN: cross-port recipe equality runner-proven, six digests transcribed for phase-2 pin, non-ascii row proves UTF-8 byte hashing | floors/pins/schemaVersion/cases unmoved, no existing fixture byte changed | interop NOT VERIFIED, falsifiability INFERRED/STATIC, device 45 cells Not tested | next: one repair push, then I-1 phase 2 pin, then §54.4 parser round | this settle is the new unpushed tail per §65.3
```


## task #127 round §71 — §71.0 pre-declaration for one push of `24c04de..HEAD`: the §70 Dart reader repair plus phase 2 of the caption-recipe pin on all three ports (2026-12-01) — EVERY LITERAL WRITTEN BEFORE ANY LOG FOR THE NEW HEAD EXISTS

- **One commit, one push, one settle tail.** The round starts at `249df8d`, which is §70.1's unpushed ledger tail
  (`git status --short --branch` = `ahead 1`), and the push must be a fast-forward of `24c04de..HEAD` so that both
  `249df8d` and this round's commit land together. Fast-forward only: no force, no second push, no rerun, no
  `workflow_dispatch` — any further push to this branch cancels the in-flight runs and destroys the attribution.
  `main` must stay `6dfd925095b0090b623443f396388fd4d552db63`.
- **Deliverable A — the reader, not the rule.** `flutter_app/test/live_source_composer_test.dart:568` sliced from
  `open + 1`, and `open` is the index of the `C` in `ChannelSourceRecord(`, so the first line the strict pair rule saw
  was `hannelSourceRecord(` and it threw. Repaired to `text.substring(open + 'ChannelSourceRecord('.length, close)`.
  Every `throw StateError` stays, the empty/comment skip stays, no value-shape rule is added, and no product file is in
  range. Static read of `live_source_composer.dart:314-337`: eighteen `key: value,` pairs plus three comment lines, and
  the eighteen names equal the codec's emitted key set (`live_catalog_codec.dart:252-274`) for `_captionedSource`.
- **Deliverable B — six transcribed pins.** `absent-optionals` and `empty-spelling` both
  `sub:33d62033d9f8c49fe13b744966e30083` (two pins, one value: the equality is the contract),
  `language-only sub:b8cc4d603d796c1c0f1b1de63bcde650`, `language-and-name sub:191f926e6f03680aec3355708db84f3e`,
  `non-ascii-name sub:5bb3315c13eeb838a3d8b8e66c1c47cc` (UTF-8-byte proof), `other-source sub:91b2d6a75fb3f3737a8604ed1289f5b7`.
  All transcribed from the §70 job logs; nothing computed locally. One assertion per vector inside the existing loops at
  `Tests/live-foundation/main.swift:852`, `Tests/webos/channel_identity.test.js:1859`,
  `flutter_app/test/live_contracts_test.dart:379`; an id missing from the table hits a sentinel and fails.
  `Tests/fixtures/subtitle-tracks/recipe_vectors.json` stays inputs-only and byte-unchanged; the print lines stay.
- **Measured before commit.** `main.swift` 36/7, `channel_identity.test.js` 27/4, `live_contracts_test.dart` 24/4,
  `live_source_composer_test.dart` 4/1. Sixteen deletions: fifteen comment lines phase 2 makes false, one the defective
  slice line. No assertion line, no product line deleted. Predicted range `24c04de..HEAD` = seven paths, sixteen
  deletions, all in code; ledgers append-only.
- **Predicted literals.** webOS `1..274`, `# tests 274`, `# pass 274`, `# fail 0`, `# suites 0`, `# cancelled 0`,
  `# skipped 0`, `# todo 0` (arithmetic `274 + 0`: no new top-level `test(`, and Node counts assertions inside a test).
  Swift `==> live foundation assertions: 1007 (floor 833)` + `assertions: 1007`, arithmetic `1001 + 6` counted as
  executed assertions (one `check` site × six iterations), falsifiable both ways because `check` increments before it
  evaluates and a mismatch aborts at a lower number; `typecheck OK (54 files)` ×2. Flutter
  `🎉 297 tests passed, 1 skipped.` ×2 (from §70.1's printed `296 passed, 1 failed, 1 skipped`) and `No issues found!` ×3.
  Twenty-four vector lines, six distinct `vector → digest` pairs over five distinct values, now behind assertions.
  Build artifacts as an iff: `release-Android-2.0.0-22` present iff the Android leg is green, plus the nine non-Android
  names, CI `0`, Quality `0`; the Android-installable head advances from `06b5818` iff that `Test` step passes.
- **Corrections carried, premises fixed, drift named.** Never write "eighteen distinct digests" (§70.0(e) counted lines,
  not strings) and never predict a flat artifact count over a possibly-red leg (§70.1: nine printed). The brief's pin homes
  (`Tests/webos/live_source_composer.test.js`, `flutter_app/test/live_source_composer_test.dart`) do not read the recipe
  fixture, so the pins reuse the §70 phase-1 loops at `channel_identity.test.js:1817` and `live_contracts_test.dart:323`;
  the composer test is the repair target only. `main.swift` later anchors move `+29` (`:2825`→`:2854`, `:826`→`:855`),
  `live_contracts_test.dart:321`→`:323`, `:362`→`:382`, `channel_identity.test.js:1815`→`:1817`, `:1838`→`:1861`.
- **Still open after this round.** I-2 catalog-document decode/re-encode/deep-equal and I-3 re-save survival are not in
  this round; the §54.4 parser round / TASK #107 wiring and Round C2 master support are not in this round; G1's *runtime*
  drive still needs the owner-level `@visibleForTesting` seam, so a green hosted leg proves the field list, not a live
  re-parent. `node --check` on the edited webOS suite is disclosed as LOCAL syntax checking; no build, test, analyze,
  format, mutation or render workload was run. `MIN_ASSERTIONS=833`, `EXPECTED_FILES`, `schemaVersion` `1`, eighteen
  source fields, eleven composer cases unmoved; `rendererCapability`, ASS/SSA, shaping, RTL **NOT VERIFIED**; 45 device
  cells `Not tested`; owner decisions: Iran catalogue, macOS disclosure copy, `automaticFailoverEnabled` behavior,
  external source probing, plus the §70 list.

```
STATE task#127-s71 | branch ci/github-first-foundation | starts at 249df8d (§70.1 unpushed tail), remote dev 24c04de, main 6dfd925 | one commit, one fast-forward push 24c04de..HEAD carrying 249df8d | deliverable A: live_source_composer_test.dart:568 slice origin open+1 → open + 'ChannelSourceRecord('.length, reader strictness untouched, four throw sites kept, no product path in range | deliverable B: six transcribed sub: pins inside existing loops at main.swift:852, channel_identity.test.js:1859, live_contracts_test.dart:379; fixture inputs-only and byte-unchanged; prints kept | measured 36/7, 27/4, 24/4, 4/1 (16 deletions, fifteen comments + one code line) | §71.0 literals: webOS 274 (274+0), swift 1007 floor 833 (1001+6 executed) + typecheck 54 files x2, flutter 297 passed 1 skipped (296+1 from §70.1's printed red) x2 + No issues found x3, 24 print lines = six pairs/five values, Build artifacts CONDITIONAL (release-Android-2.0.0-22 iff android green, nine non-Android, CI 0, Quality 0) | corrections carried: never "eighteen distinct", never a flat artifact count over a red leg | premises fixed: pins live in channel_identity.test.js and live_contracts_test.dart, not the composer-named files | drift: main.swift +29 above :769, live_contracts :321→:323 :362→:382, channel_identity :1815→:1817 :1838→:1861 | G1 runtime drive still needs @visibleForTesting (owner) | interop I-2/I-3, §54.4 parser round, Round C2 NOT in this round | falsifiability INFERRED/STATIC, no mutation run | device NOT VERIFIED x45 cells | §71.1 settle will be the new unpushed tail per §65.3
```


## task #127 round §71 — §71.1 settle: one fast-forward push of `24c04de..e6b69a7` landed, both Dart legs turned green on the repaired reader, webOS 274 / Swift 1007 / Flutter 297+1 hit exactly, the six caption pins passed on four runner instances, and the Windows release leg is the round's only red — upstream asset fetch, not this tree (2026-12-01)

- **Heads and shape.** Round commit `e6b69a776b1be007c9d4dfa2120d3c6d2ca14ded`, pushed alone as a fast-forward of
  `24c04de..e6b69a7` and carrying the `249df8d` §70.1 tail; `git ls-remote` after: dev `e6b69a7…`,
  `main` `6dfd925095b0090b623443f396388fd4d552db63` unmoved. Seven paths, 399/16: code 36/7 + 27/4 + 24/4 + 4/1,
  ledgers 201/0 + 54/0 + 53/0. §71.0 (e)'s path/deletion prediction held exactly, so append-only stands.
- **Runs (all `head_sha = e6b69a7`).** CI `46610537146` success — webOS `142514338047`, Swift `142514337596`,
  Flutter `142514338055`, Version `142514337890`, Live API verification `142514340264` skipped. Quality `46610537163`
  success 6/6. Build `46610537213` failure — Android `142514339147` **success**, webOS IPK `142514338749`,
  macOS `142514339089`, Windows Dart analyze `142514339061` green; Windows release `142514339157` **failure**;
  `142515453289` / `142515453399` / `142515453862` skipped.
- **MATCHES.** Reader test green on both Dart legs (`142514338055:1177`, `142514339147:1409`) — the §70 MISMATCH is closed;
  webOS `1..274`, `# tests 274`, `# pass 274`, `# fail 0` (`142514338047:1561`-`1565`) + 274 `ok` / 0 `not ok`;
  Swift `assertions: 1007` and `==> live foundation assertions: 1007 (floor 833)` (`142514337596:331`, `:332`) = 1001+6
  executed pins; `typecheck OK (54 files)` ×2 (`142514337596:293`, `142514339089:593`); `🎉 297 tests passed, 1 skipped.`
  ×2 (`142514338055:1467`, `142514339147:1699`), total 298 unchanged from §70's `296+1+1`; `No issues found!` ×3
  (`142514338055:1107`, `142514339147:1327`, `142514339061:297`); 24/24 pinned vector print lines
  (`142514338047:540`-`545`, `142514337596:321`-`326`, `142514338055:1270`-`1275`, `142514339147:1502`-`1507`);
  Android iff branch true → `release-Android-2.0.0-22` present, Android-installable head advances `06b5818` → `e6b69a7`;
  CI artifacts 0, Quality artifacts 0.
- **MISMATCHES (both in §71.0 (j)).** Three artifacts printed, not the predicted nine-plus-one:
  `release-Android-2.0.0-22` 126534943, `release-webOS-2.0.0-22` 1417211, `release-macOS-2.0.0-22` 23237552; the seven
  Windows-domain names are absent and the `OK: setup.exe installed CCloud …` proof did not print, because
  `142514339157:393`-`403` failed at `media_kit_libs_windows_video` `download_and_verify` on
  `mpv-dev-x86_64-20230924-git-652a1dd.7z` (`Integrity check failed`, `Unable to generate build files`) — §66.2/§68.1's
  upstream-availability class, no Windows path in this range. My error was structural: only Android was conditioned while §71.0
  (k) states the red-leg-removes-artifacts rule two paragraphs later, and the asset-fetch clause was aimed at Android but
  hit Windows. Incidental: macOS −3 bytes and webOS +19 bytes versus §70.1 with no `Sources/**`/`webos_app/**` change, so
  containers are not bit-reproducible — §66.2's byte-count rule is now measurement-backed.
- **G1 state.** Field guard **delivered and hosted-green**: the carried-field comparison and the eighteen-key assertion
  executed and passed on both Dart legs, replacing §70.1's "never executed" verdict. Still open: no **mutation** witness was
  run, and the **runtime** drive needs the owner-level `@visibleForTesting` seam; caption playback is absent on all three
  ports, so green G1 ≠ rendering a subtitle.
- **Still open after this round.** **I-2** catalog-document decode/re-encode/deep-equal and **I-3** re-save survival are NOT
  in this round and remain unstarted; the §54.4 parser round / TASK #107 wiring and Round C2 master support are out of
  scope; the Windows install-and-launch proof needs a bounded upstream retry (owner decision) before it can be tracked per
  head. `MIN_ASSERTIONS=833`, `EXPECTED_FILES`, `schemaVersion` `1`, eighteen source fields, eleven composer cases unmoved;
  no existing `Tests/fixtures/**` byte changed; `rendererCapability`, ASS/SSA, shaping, RTL **NOT VERIFIED**; 45 device
  cells `Not tested`; owner decisions unchanged (Iran catalogue, macOS disclosure copy, `automaticFailoverEnabled`,
  external source probing, `@visibleForTesting`, caption-menu wiring, persisted keys, `libmpv` vendoring, retry policy).
  Local work stayed `node --check` (LOCAL syntax checking), `git diff --check`, numstat, line census — no build, test,
  analyze, format, mutation or render workload.

```
STATE task#127-s71.1 | branch ci/github-first-foundation | pushed 24c04de..e6b69a7 as one commit (carrying 249df8d), dev now e6b69a776b1be007c9d4dfa2120d3c6d2ca14ded, main still 6dfd925 (byte-identical) | range shape 7 paths 399/16, ledgers 0 deletions | CI 46610537146 success (webOS 142514338047, swift 142514337596, flutter 142514338055, Live API skipped), Quality 46610537163 success 6/6, Build 46610537213 failure 5/8 (android 142514339147 GREEN, windows release 142514339157 RED, three dependents skipped) | MATCHES: reader test ✅ both Dart legs (8055:1177, 9147:1409) so the §70 red is closed; webOS 1..274 / 274 / 274 / 0 fail; swift 1007 = 1001+6 executed pins (7596:331-332); typecheck 54 files ×2; flutter 🎉 297 passed 1 skipped ×2 with total 298 unmoved; No issues found ×3; 24/24 pinned caption vector lines byte-equal; android iff true → release-Android-2.0.0-22 present, Android-installable head 06b5818 → e6b69a7; CI/Quality artifacts 0/0 | MISMATCHES: Build artifacts 3 not 9+1 (release-Windows-2.0.0-22, CCloud-windows-x64, -setup, -compat, windows-smoke-evidence, windows-smoke-compat-evidence, windows-installer-smoke-evidence all absent) and the setup.exe install proof never printed — cause is the known upstream mpv-dev `Integrity check failed` at 142514339157:393-403, not this range; the unconditional-nine shape and the Android-aimed asset clause were my structural errors | G1 field guard DELIVERED hosted-green, mutation witness still unwitnessed, runtime drive still needs @visibleForTesting (owner) | incidental: macOS −3 / webOS +19 bytes at identical inputs ⇒ artifacts not bit-reproducible | floors/pins/schemaVersion/cases unmoved, no fixture byte changed | I-2/I-3 interop, §54.4 parser round, Round C2 NOT VERIFIED / unstarted, falsifiability of the field guard DECLARED not witnessed, device 45 cells Not tested | next: §54.4 parser round, then I-2 catalog-document round-trip, then Windows retry policy as an owner decision | this settle is the new unpushed tail per §65.3
```

## task #130 round §72 — §72.0 pre-declaration for one push of `e6b69a7..HEAD`: one shared caption-bearing document closes I-2 and I-3 on all three ports, and the §71 review's three must-fix items land with it (2026-12-01) — EVERY LITERAL WRITTEN BEFORE ANY LOG FOR THE NEW HEAD EXISTS

- **Heads and shape.** Base is local HEAD `47d7aa2` (`ahead 1`), worked on top of rather than reset; remote dev
  `e6b69a776b1be007c9d4dfa2120d3c6d2ca14ded`, `main` `6dfd925095b0090b623443f396388fd4d552db63` unmoved. Measured range:
  eight paths — new `Tests/fixtures/migration/catalog-subtitles-v1.json` (427 lines) plus `Tests/live-foundation/main.swift`
  179/1, `Tests/webos/channel_identity.test.js` 17/1, `Tests/webos/live_catalog_store.test.js` 79/0,
  `Tests/webos/live_contracts.test.js` 135/0, `flutter_app/test/live_catalog_store_test.dart` 105/0,
  `flutter_app/test/live_contracts_test.dart` 185/2, `flutter_app/test/live_source_composer_test.dart` 40/0 — 740/4 on
  tracked paths, and the three ledger appends. **Zero product paths** (`Sources/**`, `flutter_app/lib/**`,
  `webos_app/app/**`, `flutter_app/pubspec.yaml`, `.github/**` all filtered empty). One push, `e6b69a7..HEAD`, carrying
  `47d7aa2`.
- **Must-fix 1 (dated addenda, historical lines untouched).** Build `46610537213` was **4 success / 1 failure / 3
  skipped**, not "five of eight" as `EXECUTION_LOG.md:4746`, plan `:8280` and this file's own fence above (`:2762`,
  "failure 5/8") each say — four successes `142514339147`/`142514338749`/`142514339089`/`142514339061`, one failure
  `142514339157`, three skipped dependents `142515453289`/`142515453399`/`142515453862`. And §71.1's verdict literal
  "THIRTEEN OF FIFTEEN LITERALS MATCH" (plan `:8383`, `EXECUTION_LOG.md:4790`) mis-counts its own table
  (plan `:8290`-`:8303`): **fourteen rows — eleven MATCH, one mixed (`:8303`, "MATCH as a rule, MISMATCH as aimed"), two
  MISMATCH (`:8300`, `:8302`)**.
- **Must-fix 2 (guard binding).** `live_source_composer_test.dart`'s copy-list reader now bounds
  `text.indexOf('ChannelSourceRecord(', signature)` by the next column-zero member (`_nextTopLevelMember`, `:611`) and
  `throw StateError`s when it is absent or out of range; the four existing refusals, the `colon <= 0` pair rule and the
  empty/`//` skip stay, and no value-shape rule was added. Product-file offsets measured: `_retarget` `:314`, constructor
  `:315`-`:337`, next member `:343`.
- **Must-fix 3 (pin deletion made loud, construction argument only).** Swift `main.swift:852` → closure-coupled check at
  `:860`-`:865` + new post-loop `check` at `:869`-`:871`; webOS `channel_identity.test.js:1859` → `pinRecipeVector` at
  `:1867` (helper `:1849`-`:1852`) + post-loop `assert.deepEqual` at `:1874`-`:1878`; Dart `live_contracts_test.dart:379`
  → `pinRecipeVector` at `:387` (helper `:364`-`:367`) + post-loop `expect`s at `:395`-`:398`. Deleting a pin deletes its
  record, so the comparison loses a member; Swift would still print `1036`, above the 833 floor, which is the proof that
  the count was never the guard. No mutation was run (mandate), and the residual limit is declared: the guard witnesses
  that the pin ran, not that its predicate is non-tautological.
- **Deliverables A/B/C/G.** One frozen v1 document, six source cases and six preference rows (full/sparse/empty-string/
  no-key/empty-list/secret-backed; both caption keys present/absent/null plus an orphan selection), self-declared counts
  in ignored top-level keys, placeholders only, all timestamps valid on all three ports so **B3** stays out. Each port:
  decode → re-encode → decode → parsed deep-equality, eighteen-field census on raw fixture bytes, descriptor-key census,
  resolver misses never answering index 0; then save through the real store seam → fresh store → load, tracks and both
  caption preferences surviving, plus one refusal case in the `saved`/`refused` vocabulary. No cross-port byte equality, no
  new digest pin. Swift `main.swift:3379`-`:3473` / `:3474`-`:3541`; webOS `live_contracts.test.js:1259`, `:1349`,
  `live_catalog_store.test.js:710`; Dart `live_contracts_test.dart:441`, `:561`, `live_catalog_store_test.dart:1016`-`:1017`.
  Item G is one comment (`main.swift:3389`-`:3394`): lone-surrogate/astral input is unspecified and untested, no four-byte
  vector, `recipe_vectors.json` untouched.
- **Predicted literals (the acceptance gate).** webOS `# tests 277` / `# pass 277` / `# fail 0` / `# skipped 0` /
  `# suites 0`, range `1..277`, 277 `# Subtest:`, 277 `ok`, 0 `not ok` (274 + 2 contracts + 1 store, must-fix 3 adds no
  top-level row). Swift `assertions: 1042` and `==> live foundation assertions: 1042 (floor 833)` = 1007 + 35 executed
  `check` calls (36 added lines − 1 replaced), floor unmoved. Flutter `🎉 300 tests passed, 1 skipped.` on both Dart legs
  (297 + 3 leaf tests; a `group` adds 0; the brief's `301` contradicts its own arithmetic and is reconciled here).
  `typecheck OK (54 files)` twice, `No issues found!` ×3, 24 caption-recipe print lines. Artifacts stated conditionally:
  Android lands iff its `Test` step passes, every other artifact only for a green leg, and if the Windows release leg falls
  again to the upstream `mpv-dev-x86_64-20230924-git-652a1dd.7z` `Integrity check failed` class
  (`media_kit_libs_windows_video/windows/CMakeLists.txt:43`) then the seven Windows names are absent **and the setup.exe
  install-and-launch proof will not print** — reported as that class, not rerun.
- **Reference drift (recorded, nothing edited).** `channel_identity.test.js`'s `identityMapping` is at **254** at HEAD and
  in this tree (`EXECUTION_LOG.md:1385` cites `:242`; the brief's `:248` was §68's `74b141a` figure); the
  `main.swift:2234` citation is on **line 8** of `webos_app/app/js/live_multi_source.js` (not `:10`) and its target sentence
  is now `main.swift:2745` (2730 at HEAD, +15 from this round); `run.sh:73`'s `main.swift:1833` is an unrelated `check` in
  both spellings — the scan-immutability pair sits at `:2351`/`:2353` (2336/2338 at HEAD). No gate parses prose line
  numbers, and no gate enumerates `Tests/fixtures/**` (re-checked: the only `readdirSync` calls are over product JS and
  `.js` files; `EXPECTED_FILES` and the `CEILING_SUITES` presence checks are untouched, and none of the five scraped
  anchor strings was introduced).
- **Local work and its boundary.** `node --check` ×3 suites, `JSON.parse` on the fixture, brace-count deltas equal to HEAD,
  `git diff --check` clean (after stripping a trailing blank line at EOF from two webOS files), numstat and line census —
  all disclosed as LOCAL syntax and arithmetic checking. No `dart analyze`, no test run, no build, no mutation. **Every
  behavioral claim above is NOT VERIFIED until the hosted logs exist.** Still open after this round: I-2/I-3 for a
  *port-written* document, §54.4 parser round / TASK #107 wiring, Round C2, B3, the astral vector, the Windows retry
  policy and the six owner-decision groups; `rendererCapability`, ASS/SSA, shaping, RTL NOT VERIFIED; device matrix
  unmoved.

```
STATE task#130-s72.0 | branch ci/github-first-foundation | base local HEAD 47d7aa2 (ahead 1), remote dev e6b69a7, main 6dfd925 unmoved | ONE push planned e6b69a7..HEAD, carrying 47d7aa2 | range 8 paths: new Tests/fixtures/migration/catalog-subtitles-v1.json 427 lines + main.swift 179/1, channel_identity.test.js 17/1, live_catalog_store.test.js 79/0, live_contracts.test.js 135/0, live_catalog_store_test.dart 105/0, live_contracts_test.dart 185/2, live_source_composer_test.dart 40/0 = 740/4 tracked, plus 3 ledger appends at their ends | ZERO product paths, ZERO .github paths | MUST-FIX 1: Build 46610537213 was 4 success (142514339147 android, 142514338749 webos, 142514339089 macos, 142514339061 win-dart-analyze) / 1 failure (142514339157 windows release) / 3 skipped (142515453289, 142515453399, 142515453862) — the "five of eight"/"5/8" headlines at EXECUTION_LOG.md:4746, plan:8280 and state:2762 are corrected, lists underneath were already right; plan:8383 + EXECUTION_LOG:4790 "THIRTEEN OF FIFTEEN" → table plan:8290-8303 is FOURTEEN rows: 11 MATCH, 1 mixed (:8303), 2 MISMATCH (:8300, :8302) | MUST-FIX 2: indexOf ChannelSourceRecord( bound to _retarget's own body via new _nextTopLevelMember (:611) + StateError when out of range, four existing refusals and colon<=0 pair rule intact, no value-shape rule added | MUST-FIX 3: pin record coupled to the assertion on all three ports (swift :860-:865 + new check :869-:871, webOS :1867 + deepEqual :1874-:1878, dart :387 + expects :395-:398); deleting a pin loses a member; swift would still print 1036 > floor 833 ⇒ count was never the guard; CONSTRUCTION ARGUMENT ONLY, no mutation run, residual limit = guard proves the pin ran, not that its predicate is non-tautological | I-2/I-3 hosts: swift main.swift:3379-:3473 (21 checks) + :3474-:3541 (13 checks), webOS live_contracts.test.js:1259/:1349 + live_catalog_store.test.js:710, dart live_contracts_test.dart:441/:561 + live_catalog_store_test.dart:1016-:1017 | fixture: 6 sources, 6 preferences, declared caseCount/preferenceCount/trackTotal/sourceKeyCounts/trackKeyCounts in ignored top-level keys, placeholders only, no slash-in-sentinel, all timestamps valid so B3 not entered, catalog-v1.json + recipe_vectors.json bytes untouched | PREDICTIONS: webOS # tests 277 / pass 277 / fail 0 / skipped 0 / suites 0 / 1..277 / 277 Subtest / 277 ok; swift assertions: 1042 = 1007+35 with floor 833 unmoved; flutter 🎉 300 passed 1 skipped (brief's 301 contradicts its own 297+3, reconciled here); typecheck OK (54 files) ×2; No issues found ×3; 24 recipe print lines | ARTIFACTS CONDITIONAL: android iff Test step green, others only for green legs, if windows release falls again to upstream mpv-dev integrity class (media_kit_libs_windows_video CMakeLists.txt:43) then 7 windows names absent AND the setup.exe install proof will not print — report as that class, do NOT rerun | DRIFT: identityMapping 254 (not 242/:248), live_multi_source.js citation on line 8 (not 10) targeting main.swift:2745 (2730 at HEAD, +15 this round), run.sh:73 → main.swift:1833 unrelated in both spellings (scan pair at :2351/:2353) | GATES RE-CHECKED: no fixture enumeration, EXPECTED_FILES + CEILING_SUITES intact, no scraped anchor string introduced, hygiene rejects only build outputs/binary extensions, provenance quotes nothing new | LOCAL WORK ONLY: node --check ×3, JSON.parse, brace-count deltas, git diff --check clean after stripping 2 EOF blank lines, numstat/census — NO dart analyze, NO test run, NO build, NO mutation ⇒ ALL BEHAVIOR NOT VERIFIED UNTIL HOSTED | STILL OPEN: port-written I-2/I-3, §54.4 parser round, TASK #107 wiring, Round C2, B3, astral vector, windows retry policy, six owner-decision groups, rendererCapability/ASS/SSA/shaping/RTL NOT VERIFIED, device matrix unmoved | next: push once, read terminal logs, write §72.1 as an unpushed local commit, never move a floor
```

## task #131 round §72 — §72.1 settle: all three runs are terminal, 26 of 27 §72.0 sub-claims hit exactly, the caption-recipe agreement is runner-proven on four instances, the F3 reader executes and prints its own row, and the Build leg is the same upstream asset fetch plus one zero-step macOS cancellation (2026-12-01) — EVIDENCE ONLY, NOTHING RE-IMPLEMENTED, TAIL UNPUSHED

- **What this section is.** The evidence half of §72, closed after the fact. Nothing was re-implemented, no test was
  added or edited, no floor moved, and §72.0's table was read but not touched. All three runs for
  `96cc1939f191b00ff1e57c759b5ae346afb118e6` reached terminal state before a single literal was written down.
- **Terminal.** Quality `46629443421` completed/success (six jobs, all success). CI `46629443678` completed/**success**.
  Build all platforms `46629443656` completed/**failure**: android `142579776593`, windows / Dart analyze `142579775917`,
  webos `142579776802` success; windows / Windows release build `142579776716` failure; macos / macOS arm64 build
  `142579776413` cancelled with `steps: []`; the three downstream windows jobs skipped.
- **Settle: 26 of 27 predicted sub-claims matched exactly.** webOS printed `# tests 277`, `# pass 277`, `# fail 0`,
  `# skipped 0`, `# suites 0`, `# cancelled 0`, `# todo 0`, `1..277`, 277 `# Subtest:`, 277 `ok`, 0 `not ok`. Swift
  printed `assertions: 1042` and `==> live foundation assertions: 1042 (floor 833)` then `live foundation OK`. Both Dart
  legs printed `🎉 300 tests passed, 1 skipped.` with 301 rows and the single `⏭️` being the unrelated
  `platform_identity_test.dart` macOS-host skip. `No issues found!` printed three times (13.4s / 16.4s / 14.9s).
  Twenty-four caption-recipe lines = six vectors × four instances, byte-identical across Swift, webOS and both Dart
  legs, six pairs over five values. The one miss: `typecheck OK (54 files)` printed **once** (job `142579774961`, step
  `Typecheck Swift sources`), because its only other call site is `build-macos.yml:108` inside the leg that executed zero
  steps. Root cause is the cancelled leg, not the count — the census is `find Sources -name '*.swift'`
  (`scripts/typecheck.sh:9`), to which this round added nothing.
- **F3 blind spot is provably closed.** The repaired bounded reader runs on a runner: job `142579775010`, step `Test`,
  printed row `✅ /home/runner/work/CCloud/CCloud/flutter_app/test/live_source_composer_test.dart: the re-parenting copy
  carries every persisted field, including the caption list` (same row on job `142579776593`) — that row calls
  `_retargetCarriedFields()` at `:500`, which computes the bound at `:555` through `_nextTopLevelMember` (`:611`) and
  would have thrown through one of six `StateError` refusals otherwise. Guards are identified by printed title, never by
  TAP ordinal.
- **Fixture read, not skipped, on all three ports.** webOS `ok 112`/`ok 139`/`ok 140`, Dart three `✅` rows on both legs,
  Swift `live foundation fixtures: /Users/runner/work/CCloud/CCloud/Tests/fixtures/migration` inside a harness reporting
  `live foundation OK` with the predicted 1042 — an absent document cannot pass any of these rows, so "hard fail, not
  silently skipped" is witnessed rather than argued.
- **Artifacts.** Build run carries **2**: `release-Android-2.0.0-22`, `release-webOS-2.0.0-22`. Absent, per leg status:
  the seven Windows-domain names **and** `release-macOS-2.0.0-22` (the macOS name was not enumerated in §72.0 (i) — that
  omission is owned here). CI `46629443678` and Quality `46629443421` carry **0** artifacts each, read as §72.0 (i)
  required. The `OK: setup.exe installed CCloud …` proof did not print at this head; its last witness stays `06b5818`.
- **Classification.** The Windows failure is the standing upstream-asset class, quoted from `142579776716`:
  `CMake Error at …media_kit_libs_windows_video/windows/CMakeLists.txt:43 (message):` / `Integrity check failed, please
  try to re-build project again.` for `mpv-dev-x86_64-20230924-git-652a1dd.7z`, same literal as `e6b69a7`'s job
  `142514339157`, green at `06b5818`. `git diff --name-only 06b5818 96cc193` = twelve paths, all test/fixture/ledger, zero
  product, zero pubspec, zero lockfile ⇒ infrastructure, not product; not rerun. The macOS leg's cause is **not printed
  anywhere** (API `details: null`), so no cause is named; the leg is simply not green.
- **Brief-vs-ledger divergence.** The round brief restated Swift as `1019` and Flutter as `301`; committed §72.0 predicts
  `1042` and `300`; the runners printed `1042` and `300`. §72.0 stands unedited.
- **Local work in this section's commit.** Log reading through `gh api` / `gh run view --log` plus `git diff --name-only`,
  `wc -l`, `git ls-remote`. No build, no test, no analyze, no mutation, no device, no install, nothing pushed. This tail
  is committed locally on `ci/github-first-foundation` and left **unpushed** so the next round keeps one push.
- **Still open, unchanged.** port-written I-2/I-3 interop, §54.4 / TASK #107 parser wiring, Round C2, B3, the astral
  vector, Windows retry policy, the six owner-decision groups, and every device row: subtitle playback,
  `rendererCapability`, ASS/SSA, shaping, RTL, timing, remote navigation — all NOT VERIFIED at this head.

```
STATE task#131-s72.1 | branch ci/github-first-foundation | head 96cc1939f191b00ff1e57c759b5ae346afb118e6 = local HEAD = remote dev, main 6dfd925 untouched, git ls-remote re-checked after settle | WORK: docs-only settle, ZERO test/product/.github paths, NO push, NO rerun, NO cancel | RUNS: Quality 46629443421 success (6/6 jobs), CI 46629443678 success (typecheck 142579774961, flutter 142579775010, webos 142579775202, version 142579774570, live-api 142579777967 skipped), Build 46629443656 FAILURE (android 142579776593 + win-dart 142579775917 + webos 142579776802 success, win-release 142579776716 failure, macos 142579776413 CANCELLED steps=[], 3 windows downstream skipped) | SETTLE 26 of 27 sub-claims MATCH, 5 of 6 prediction rows complete, 1 partial | PRINTED: webOS # tests 277 / pass 277 / fail 0 / skipped 0 / suites 0 / cancelled 0 / todo 0 / 1..277 / 277 Subtest / 277 ok / 0 not ok | swift assertions: 1042 + ==> 1042 (floor 833) + live foundation OK | flutter 🎉 300 tests passed, 1 skipped on BOTH legs, 301 rows, one ⏭️ = platform_identity macOS-host skip | No issues found ×3 (13.4/16.4/14.9s) | 24 recipe lines = 6 × 4 instances, identical digests across ports, six pairs five values (33d6…, b8cc…, 191f…, 5bb3…, 91b2…) | MISMATCH row 20: typecheck OK (54 files) printed ONCE (ci.yml:145) not twice, second printer build-macos.yml:108 sits in the zero-step cancelled leg; census = find Sources -name '*.swift' (typecheck.sh:9), no Sources path in e6b69a7..96cc193 ⇒ count claim itself uncontradicted, occurrence claim unverified | ARTIFACTS build run 2 (release-Android-2.0.0-22, release-webOS-2.0.0-22), CI run 0, Quality run 0; absent = 7 windows names + release-macOS-2.0.0-22 (macOS name not enumerated in §72.0 (i), owned gap); setup.exe install proof did not print, last witness 06b5818 | CLASSIFICATION win-release = upstream mpv-dev-x86_64-20230924-git-652a1dd.7z Integrity check failed (CMakeLists.txt:43, download_and_verify :77), same literal as e6b69a7 job 142514339157, green at 06b5818 run 46593637421 whose installer printed OK: setup.exe installed CCloud…; 06b5818..96cc193 = 12 paths all test/fixture/ledger, zero product/pubspec/lock ⇒ INFRASTRUCTURE not product; macos cancellation cause NOT PRINTED (details=null), no cause named | F3 CLOSED BY TITLE: job 142579775010 step Test + job 142579776593 print ✅ …live_source_composer_test.dart: the re-parenting copy carries every persisted field, including the caption list ⇒ reader runs at :500, bound at :555 via _nextTopLevelMember :611, six StateError refusals (:547/:557/:561/:563/:580/:582) silent | FIXTURE READ NOT SKIPPED: webOS ok 112/139/140, swift "live foundation fixtures: …/Tests/fixtures/migration", dart three ✅ rows both legs, zero skips in those sets | MUST-FIX 3 WITNESSED: ok 71 + dart row + six swift lines | BRIEF DIVERGENCE: brief restated swift 1019 / flutter 301, §72.0 says 1042 / 300, runners printed 1042 / 300 ⇒ §72.0 kept, unedited | VERDICT §72 CONTRACT HALF = HOSTED-VERIFIED at 96cc193; subtitle PLAYBACK/transport/rendererCapability/ASS-SSA/shaping/RTL/devices STILL NOT VERIFIED | SIX OWNER DECISIONS OPEN, nothing exercised | tail committed locally, UNPUSHED, rides the next round's single push
```

## task #133 round §73 — §73.0 pre-declaration for one push of `96cc193..HEAD`: the two §64.4 parser defects are fixed identically on all three ports, the composer seam and the Swift round trip become executed assertions, the astral vector is declined with evidence, and the §67/§68 pointer drift is corrected as a dated addendum (2026-12-01) — EVERY LITERAL WRITTEN BEFORE ANY LOG FOR THE NEW HEAD EXISTS

- **Heads and shape.** Remote dev `96cc1939f191b00ff1e57c759b5ae346afb118e6`, `main`
  `6dfd925095b0090b623443f396388fd4d552db63` unmoved, local HEAD `e71d088` (ahead 2). The §72.1 tail `ce2d1d3` + `e71d088`
  rides this round's single authorized push `96cc193..HEAD`. Measured range: eight paths, 540/55 — three product files
  (`Sources/Core/LivePlaylistParser.swift` 25/17, `webos_app/app/js/playlist_parser.js` 24/16,
  `flutter_app/lib/core/playlist_parser.dart` 29/19) and five suites (`Tests/live-foundation/main.swift` 137/2,
  `Tests/webos/playlist_parser.test.js` 60/0, `Tests/webos/live_source_composer.test.js` 107/1,
  `flutter_app/test/playlist_parser_test.dart` 69/0, `flutter_app/test/live_source_composer_test.dart` 89/0). Zero
  `Tests/fixtures/**` paths, zero new files, zero `.github/`, zero `pubspec`, zero player/screen/UI path.
- **Defect 1 (ordering).** All three ports now run the `#EXTM3U` header gate before the master-manifest refusal, so a
  headerless document that spells `#EXT-X-STREAM-INF` answers `invalid` with `malformedEntry` rather than
  `hlsMediaManifest`. The relocated block is byte-identical, so both shared message literals are unchanged. Safety was
  checked first: the real master fixture carries the header, and a repo-wide grep found no existing pin of a
  headerless STREAM-INF document on any port, so no expectation had to move for this half.
- **Defect 2 (issue preservation).** The refusal appends (`issues + [...]`, `issues.concat([...])`,
  `<CatalogIssue>[...issues, …]`), so a ceiling trip survives it; a clean master still collects nothing first and keeps
  exactly one issue. The only non-vacuous multi-issue master at this seam is the `MAX_LINES` document — three header
  lines plus ≈1.4 MB of filler, under the byte ceiling by design — pinned on all three ports as
  `[limitExceeded, unsupportedMediaManifest]` at lines `[200000, 1]` with `truncated` true and no channels. The
  count-only disclosure was re-read and is untouched: `refusalCount` / `credentialRefusals` select the secret-refusal
  code alone, gain no subtitle entry, and their note getter still renders nothing at zero.
- **NB-1, with one target declared inexpressible.** The shared rendition document goes through the real parser and
  registry into `compose()` on all three ports; its four sentinel path segments are asserted absent from the composed
  rows' own stream lists, with a positive row count and a closed-world set/subset comparison so the block cannot pass
  vacuously, and every state carries an enabled playlist record because a member whose playlist is absent or disabled
  contributes nothing. The **attempt order** is asserted only on webOS (`attemptOrderOf` at
  `live_source_composer.js:578`, exported `:548`, production-wired `js/player.js:457`): Swift's ordering is the private
  `PlaybackController.orderedAttempts()` (`Sources/Player/PlaybackController.swift:212`), outside the harness's compile
  set, and Dart has no attempt-order symbol in `flutter_app/lib` at all. A proxy assertion was not substituted.
- **NB-2.** `decoded(…).sources.count == 3` became
  `roundTrip.sources.map(\.streamUrl) == registry.sources.map(\.streamUrl)`, which is a fair claim because
  `LiveCatalogStateCodec.normalize` maps arrays in place and synthesized `Codable` keeps JSON array order; the count is
  implied, and the Dart seam already pinned the list form.
- **Astral: declined, with the evidence named.** No astral vector enters the shared fixture. Lone surrogates diverge —
  webOS emits CESU-8 three-byte form (`playlist_parser.js:124-126`), Dart's `utf8.encode` refuses them
  (`identity_hash.dart:34`), Swift hashes whatever its `String` holds ("defined Swift-side form, no defined contractual
  one", §71) — while well-formed astral scalars cost four bytes on all three, which is the case no one disputes. So a
  cross-port four-byte pin would freeze one port's byte model as the other two's bug, and the byte-model decision stays
  an owner call; `recipe_vectors.json` stays BMP-only. Each port now pins the invariant that does hold everywhere: the
  digest is a pure function of that port's own encoded bytes.
- **Predicted literals (the acceptance gate).** webOS `# tests 278` / `# pass 278` / `# fail 0` / `# skipped 0` /
  `# suites 0` / `# cancelled 0` / `# todo 0`, range `1..278`, 278 `# Subtest:`, 278 `ok`, 0 `not ok` (277 + the one new
  top-level composer row; the two parser blocks are in-case). Swift `assertions: 1075` and
  `==> live foundation assertions: 1075 (floor 833)` = 1042 + 33 **executed**: 28 added `check(` lines − 1 removed = 27
  sites, and two of them are four-iteration sentinel loops, so executed = sites + 6
  (6 astral + 5 headerless + 7 dirty + 1 − 1 + 9 + 6). Flutter `🎉 301 tests passed, 1 skipped.` on both Dart legs, 302
  rows per leg, one `⏭️` (the `platform_identity_test.dart` macOS-host skip), the new `group` adding 0. `typecheck OK
  (54 files)` **once** (no `Sources/` path added; the second printer `build-macos.yml:108` sits in a Build leg whose step
  count is not predicted). `No issues found!` ×3. 24 caption-recipe lines, six pairs over five values, digests identical
  to §72.1's printed set. Guards are identified by printed TITLE, never by TAP ordinal.
- **Artifacts, iff.** Android and webOS names land iff their own legs pass; `release-macOS-2.0.0-22` iff the Build macOS
  leg runs and succeeds; all seven Windows names **and** the `OK: setup.exe installed CCloud …` proof exist iff the
  upstream `mpv-dev-x86_64-20230924-git-652a1dd.7z` `Integrity check failed` class clears, which this range cannot do
  (no `pubspec`, no lockfile, no workflow) — so recurrence is the expectation and is reported as that class, not rerun.
  CI/Quality artifact counts are read, not predicted.
- **Dated addendum to §67/§68 (historical lines untouched).** `live_multi_source.js:8`'s `main.swift:2234` target sentence
  answers **2817** here (+583 total, **+72** from this round's insertions; 2745 at `96cc193`), and `run.sh:73`'s
  `main.swift:1833` scan-immutability block answers **2415** (+582 total, **+72** here, with the decoded-value and
  length claims at 2422 and 2424; 2343 at `96cc193`); `run.sh:81`'s `2511-2540` and `2360` shift by the same +72 and are
  re-resolved as **2583-2612** and **2432** by matching content at base+72. Second-order finding the drift conceals: the
  cited sentence is itself false at this head — the composer **is** called from production on all three ports
  (`Sources/Core/LiveMultiSource.swift:132`, `flutter_app/lib/core/live_multi_source.dart:206`,
  `webos_app/app/js/live_multi_source.js:161`), as is `main.swift:2817`'s own "S2 adds the call sites" wording. Neither
  header is rewritten: no gate parses prose, and one is in a file this round does not otherwise touch. Post-fix §64.4
  locations for the next round: gates at `playlist_parser.js:911` / `LivePlaylistParser.swift:394` /
  `playlist_parser.dart:325`, refusals at `:931` / `:415` / `:346`.
- **Local work and its boundary.** `node --check` on the three edited JavaScript files, disclosed as LOCAL syntax
  checking; numstat, `check(`/`test(` declaration counts, and the file:line re-reads quoted above. No `node --test`, no
  Swift compile, no `flutter test`, no `flutter analyze`, no build, render, package, sign, install, device, mutation or
  external probe — the Swift and Dart additions are un-typechecked locally by design. **Every behavioural claim above is
  NOT VERIFIED until the hosted logs for the new head exist.** Not entered by this round: the resolver-to-player wiring
  (the composed list is URL-only, so wiring it now wires an empty list), `subtitlesEnabled` /
  `selectedSubtitleTrackId` as user-facing behaviour, any player call site, any `store.save(` caller, and all six
  owner-decision groups.

```
STATE task#133-s73.0 | branch ci/github-first-foundation | base local HEAD e71d088 (ahead 2, docs tail ce2d1d3+e71d088 rides the push), remote dev 96cc1939f191b00ff1e57c759b5ae346afb118e6, main 6dfd925095b0090b623443f396388fd4d552db63 unmoved | ONE push planned 96cc193..HEAD | range 8 paths 540/55: product Sources/Core/LivePlaylistParser.swift 25/17 + webos_app/app/js/playlist_parser.js 24/16 + flutter_app/lib/core/playlist_parser.dart 29/19, tests main.swift 137/2 + Tests/webos/playlist_parser.test.js 60/0 + Tests/webos/live_source_composer.test.js 107/1 + flutter_app/test/playlist_parser_test.dart 69/0 + flutter_app/test/live_source_composer_test.dart 89/0, plus 3 ledger appends | ZERO fixture bytes moved, ZERO new files, ZERO .github, ZERO pubspec, ZERO player/UI path | DEFECT1: header gate now precedes the master refusal on all three ports (js:911/swift:394/dart:325 gates, js:931/swift:415/dart:346 refusals), relocated block byte-identical so both shared message literals unchanged; no pre-existing headerless-STREAM-INF pin anywhere | DEFECT2: refusal appends to collected issues; clean master still exactly one issue; the only non-vacuous multi-issue master is the MAX_LINES document (≈1.4 MB filler, under the byte ceiling) pinned as [limitExceeded, unsupportedMediaManifest] at lines [200000,1] + truncated + 0 channels; refusalCount/credentialRefusals filter secretRefusal only, gained no subtitle entry, zero still renders nothing | NB-1: real parser+registry through compose() on three ports, sentinels absent from composed stream lists, positive row counts + closed-world set/subset so nothing passes vacuously, enabled playlist record required (buildUnifiedChannels skips absent/disabled); ATTEMPT ORDER pinned on webOS ONLY (live_source_composer.js:578/:548, js/player.js:457) — Swift's is private PlaybackController.orderedAttempts() at Sources/Player/PlaybackController.swift:212 outside the harness compile set, Dart has no attemptOrder symbol in lib ⇒ recorded, no proxy | NB-2: count claim → list equality on decoded sources (normalize maps arrays in place, Codable preserves order), Dart already pinned this form | ASTRAL DECLINED: lone surrogates diverge (js playlist_parser.js:124-126 CESU-8, dart identity_hash.dart:34 throws, swift hashes its String's own form), well-formed astral = 4 bytes everywhere ⇒ cross-port pin would freeze one port's model as others' bug, recipe_vectors.json stays BMP-only, byte-model decision is an owner call; each port instead pins digest purity over its own bytes | PREDICTIONS: webOS # tests 278 / pass 278 / fail 0 / skipped 0 / suites 0 / cancelled 0 / todo 0 / 1..278 / 278 Subtest / 278 ok / 0 not ok; swift assertions 1075 = 1042 + 33 EXECUTED (28 added check lines − 1 removed = 27 sites, two are 4-iteration loops), floor 833 unmoved; flutter 🎉 301 passed 1 skipped both legs, 302 rows, one ⏭️ = platform_identity macOS skip, new group adds 0; typecheck OK (54 files) ONCE (no Sources path; build-macos.yml:108 leg step count unpredictable); No issues found ×3; 24 recipe lines, six pairs five values, digests identical to §72.1 | TITLES are the identity guard, ordinals never | ARTIFACTS IFF: android/webOS names iff their legs pass, release-macOS iff that leg runs, 7 windows names + setup.exe install proof iff the upstream mpv-dev-x86_64-20230924-git-652a1dd.7z Integrity check class clears — it cannot from this range, so recurrence is expected and will not be rerun | DRIFT ADDENDUM (nothing historical edited): live_multi_source.js:8 → main.swift:2817 (+583, +72 this round; 2745 at 96cc193), run.sh:73 → main.swift:2415 (+582, +72 here, decoded value 2422 and length 2424; 2343 at 96cc193), run.sh:81 re-resolved by content at base+72 → 2583-2612 and 2432; SECOND-ORDER: the cited sentence is false at this head — composeLiveRows/compose IS called in production at Sources/Core/LiveMultiSource.swift:132, flutter_app/lib/core/live_multi_source.dart:206, webos_app/app/js/live_multi_source.js:161 — headers not rewritten, no gate parses prose | LOCAL WORK ONLY: node --check ×3 (disclosed), numstat, declaration counts, file:line re-reads — NO node --test, NO swift compile, NO flutter test/analyze, NO build/mutation/device/probe ⇒ ALL behaviour NOT VERIFIED until hosted | NOT ENTERED: resolver→player wiring (composed rows are URL-only, so it would wire an empty list), subtitlesEnabled/selectedSubtitleTrackId as behaviour, any player call site, any store.save( caller, six owner-decision groups | next: live gate, push once, ls-remote the new head, wait JOB terminal states, read logs with ANSI strip, write §73.1 as an unpushed local commit, never move a floor
```

## task #133 round §73 — §73.1 settle: the push landed at `57b2453`, webOS and Swift hit all eleven pre-declared figures exactly, the artifact iff-clauses all held, and one lint info from this round's own Dart test made CI and two Build legs red before the Dart row could be judged at all (2026-12-01) — RED OWNED, FIX COMMITTED LOCALLY, NOT RE-PUSHED, TAIL UNPUSHED

- **What this section is.** The evidence half of §73, written after every run reached terminal JOB state. No
  assertion, floor, ceiling, fixture byte or pre-declared line in §73.0 was edited to chase a number; §73.0 stays as
  published. The one code line this section needed is `78897e39ed788f5729af57882dd90b7b87027537`, and it is a lint
  repair that leaves the test's document bytes identical.
- **Terminal.** CI `46650601258` completed/**failure** (Version `142653424330` success, Flutter analyze and tests
  `142653424679` failure, webOS validation `142653424745` success, macOS arm64 typecheck `142653424964` success, Live
  API verification `142653427679` skipped). Quality `46650601463` completed/**success**, 6/6. Build `46650601260`
  completed/**failure** (macos `142653425422` success — the first non-cancelled macOS leg in this ledger range — webos
  `142653425431` success, android `142653425099` failure, windows / Dart analyze `142653425551` failure, windows /
  release `142653425744` failure, three windows dependents skipped).
- **Settle: 3 of 6 prediction rows fully matched, 3 owned.** (1) webOS `1..278`, `# tests 278`, `# suites 0`,
  `# pass 278`, `# fail 0`, `# cancelled 0`, `# skipped 0`, `# todo 0`, 278 `# Subtest:`, 278 `ok`, 0 `not ok` — all
  MATCH at `142653424745:1581-1588`; the new row is present by title at `:1187`. (2) Swift `assertions: 1075` and
  `==> live foundation assertions: 1075 (floor 833)` then `live foundation OK` at `142653424964:338-340` — MATCH, and
  the +33-executed arithmetic printed as predicted. (3) `typecheck OK (54 files)` once in the CI job
  (`142653424964:293`) — MATCH for the per-job claim; across the head's runs it appears twice in total because the
  Build macOS leg ran and succeeded (`142653425422`), which §73.0 (j) refused to predict. (4) Dart analyzer
  `No issues found!` ×3 — **MISMATCH**: `1 issue found.` printed on all three legs
  (`142653424679:1112`, `142653425099:1350`, `142653425551:298`) for one **info**
  `prefer_interpolation_to_compose_strings` at `test/playlist_parser_test.dart:175:27`, a line this round added.
  (5) Flutter `🎉 301 tests passed, 1 skipped.` — **NOT VERIFIED**: `Analyze` precedes `Test` (CI step 7/8, android
  step 11/12), so both `Test` steps were skipped and the string never printed; §72.1's `300 … 1 skipped` remains the
  last witnessed figure. (6) 24 recipe lines — **MISMATCH in volume, MATCH in value**: 12 printed
  (`142653424745:540-545`, `142653424964:328-333`), the two Dart `Test` instances suppressed by row 4; the six
  digests are §72.1's set unchanged, six pairs over five values.
- **Artifacts (row (j) of §73.0, all iff-clauses satisfied).** Build run 2 artifacts: `release-webOS-2.0.0-22`
  (`15490236312`, 1,417,236 B) and `release-macOS-2.0.0-22` (`15489853371`, 23,237,593 B). `release-Android-2.0.0-22`
  absent because its leg is red ⇒ **Android-installable head stays `96cc193`**; all seven Windows-domain names absent
  and the `OK: setup.exe installed CCloud …` proof silent, because `142653425744:395-396` is the same upstream
  `mpv-dev-x86_64-20230924-git-652a1dd.7z` / `Integrity check failed` class §73.0 named as expected to recur. CI and
  Quality runs: 0 artifacts each, read after the fact as §73.0 said they would be.
- **Two durable gate facts this round discovered.** `flutter analyze` exits 1 on a single **info** even though no
  workflow passes `--fatal-infos`, because `flutter_app/analysis_options.yaml` pulls `package:flutter_lints/flutter.yaml`
  and that set carries `prefer_interpolation_to_compose_strings`; and on all three Dart legs `Analyze` runs before
  `Test`, so a style lint in a test file can cancel the Flutter test census, the Android APK identity assertions and
  the Android artifact in one line. §73.0 (l) treated infos as tolerated — that premise was wrong and is corrected
  here rather than in the historical lines.
- **Fix record.** `78897e3` = `flutter_app/test/playlist_parser_test.dart` 3/2 only: the filler block is bound to
  `fillerBlock` and the document is one interpolated literal, so no `' + '` string composition remains in either Dart
  test file. Header bytes (74) and filler lines (200,000) are unchanged, therefore so are
  `[limitExceeded, unsupportedMediaManifest]` and its lines `[200000, 1]`. No `Tests/fixtures/**` byte, no floor, no
  ceiling, no `EXPECTED_FILES`, no `schemaVersion`, no composer case, no assertion moved. NOT VERIFIED locally by
  mandate: no `flutter analyze`, no test, no build; no formatter gate exists in `.github/workflows` or `scripts/`.
- **Local work disclosed for the settle itself.** log reads with `gh run view --job … --log | sed 's/\x1b\[[0-9;]*m//g'`,
  `gh api …/actions/jobs/<id>` for step states, `gh api …/actions/runs/<id>/artifacts` for artifact ids and sizes,
  `git ls-remote`, `git show --numstat`, and per-ledger `grep -c '^-[^-]'` = 0. Nothing else ran; no watcher or temp
  file survives.
- **Verdict label for §73.** CONTRACT HALF = IMPLEMENTED, PUSHED, PARTIALLY HOSTED-VERIFIED. The two §64.4 parser
  defects, NB-1 (three ports; attempt order webOS-only, two targets recorded as inexpressible rather than proxied),
  NB-2 (list equality) and the astral declination with its three-way byte evidence are all committed code and tests,
  and webOS plus Swift prove the contract assertions execute green at `57b2453`. `57b2453` is **not** a green head:
  CI and two Build legs are red from this round's own lint info, owned above, repaired at `78897e3`, deliberately not
  re-pushed because the protocol allows exactly one push. User-visible behaviour is unchanged, and the six
  owner-decision groups — astral byte model, composer record shape that makes the resolver list non-empty, the
  user-visible halves, subtitle playback, Windows retry policy, device validation — remain open and NOT VERIFIED.

```
STATE task#133-s73.1 | branch ci/github-first-foundation | pushed 96cc193..57b2453 as ONE commit 57b245350c3772cd1074baff360d7cb5ef119feb (carrying ce2d1d3 + e71d088), verified by git ls-remote not a cached PR field, main still 6dfd925095b0090b623443f396388fd4d552db63 byte-identical | range 11 paths 914/55 of which 8 code/test paths 540/55 exactly as §73.0 (c), 3 ledgers 374/0, zero fixture bytes, zero new files, zero .github, zero pubspec, zero player/UI path | RUNS: CI 46650601258 FAILURE (flutter 142653424679 red step 7 Analyze + step 8 Test skipped; version 142653424330, webos 142653424745, typecheck 142653424964 success; live-api 142653427679 skipped), Quality 46650601463 success 6/6 (NOTICE/workflow-lint/version/hygiene/secret-scan/vulnerability), Build 46650601260 FAILURE (macos 142653425422 GREEN — first non-cancelled macOS leg in this range, webos 142653425431 GREEN, android 142653425099 red step 11 Analyze + 12-17 skipped, win-dart 142653425551 red step 6, win-release 142653425744 red, 3 windows dependents skipped) | MATCHES: webOS 1..278 / # tests 278 / suites 0 / pass 278 / fail 0 / cancelled 0 / skipped 0 / todo 0 / 278 Subtest / 278 ok / 0 not ok (142653424745:1581-1588) + new row present by TITLE (:1187, ordinal 200 not a pin); swift assertions: 1075 + ==> 1075 (floor 833) + live foundation OK (142653424964:338-340) = 1042 + 33 EXECUTED as predicted; typecheck OK (54 files) once per printing job (CI :293) and twice across the head because the second printer's leg finally ran; artifacts iff — release-webOS-2.0.0-22 15490236312 1417236 B, release-macOS-2.0.0-22 15489853371 23237593 B, 7 windows names absent + setup.exe proof silent for the upstream mpv-dev-x86_64-20230924-git-652a1dd.7z Integrity check class at 142653425744:395-396 as §73.0 (j) expected; CI 0 / Quality 0 artifacts; six caption digests unchanged (33d6…×2, b8cc…, 191f…, 5bb3…, 91b2…) | MISMATCHES (all mine): (a) No issues found ×3 → `1 issue found.` ×3 for ONE info prefer_interpolation_to_compose_strings at test/playlist_parser_test.dart:175:27 (142653424679:1110/1112, 142653425099:1348/1350, 142653425551:296/298) — flutter analyze exits 1 on an info with no --fatal-infos, and Analyze precedes Test on every Dart leg, so a style lint cancelled the Flutter census, the Android APK-identity assertions and the Android artifact; §73.0 (l)'s tolerance premise was wrong; (b) 🎉 301 tests passed 1 skipped never printed on either leg → that row is NOT VERIFIED not contradicted, §72.1's 300/1 is the last witness; (c) recipe print volume 12 not 24 — the 24 is 6 × 4 CI-typecheck/CI-webOS/CI-Flutter-Test/Build-android-Test instances, two of which were skipped, values unchanged | CONSEQUENCE: 57b2453 is NOT a green head, Android-installable head stays 96cc193 | FIX: 78897e39ed788f5729af57882dd90b7b87027537 (flutter_app/test/playlist_parser_test.dart 3/2, interpolation not '+', document bytes identical so the pinned pair and lines hold), UNPUSHED per the one-push rule, NOT VERIFIED because no local analyze/test/build is permitted — next round re-settles No issues found ×3, 🎉 301 passed 1 skipped ×2, 24 recipe lines | floors/pins unmoved: MIN_ASSERTIONS 833, EXPECTED_FILES, schemaVersion 1, composer cases 11, ceilings, fixture bytes, no assertion weakened/skipped/deleted; nothing historical edited; ledgers append-only (0 deleted lines per commit, proven with git show <sha> -- <ledger> | grep -c '^-[^-]') | UNCHANGED BOUNDARIES: no resolver→player wiring, no subtitlesEnabled/selectedSubtitleTrackId behaviour, no new playback call site, no UI/menu/focus, no production store.save( caller, no .github change, no external IPTV probe, no tag/release/sign/install/device work, owner's authenticated session untouched | NOT VERIFIED: subtitle playback/transport/rendererCapability/ASS-SSA/shaping/RTL, 45 device cells, the repaired Dart leg, the astral byte model | SIX OWNER DECISIONS OPEN | next: one push of 57b2453..HEAD carrying 78897e3 + this tail, pre-declare its literals, then the independent review of the pushed range | this settle is the new unpushed tail per §65.3
```

## task #135 round §74 — §73.1 addendum + three §72.1 corrections + §74.0's twenty-two pre-declared rows, then the test-only tail that makes two witnesses value-bearing and one argument executed; one push, no product path touched

- **Where the tail stands.** Remote dev `ci/github-first-foundation` = `57b245350c3772cd1074baff360d7cb5ef119feb`
  (accepted as a prerequisite and re-checked with `git ls-remote`, never a cached PR/head field), `main` =
  `6dfd925095b0090b623443f396388fd4d552db63`. Before this round's commits the local branch was ahead 2 (`78897e3`
  lint repair, `0700146` §73.1 tail); this round adds a docs tail (§73.1 addendum, §72.1 dated addenda, §74.0) and one
  test-only commit, and pushes the whole tail as **one** fast-forward in this turn. The pushed SHA and the `ls-remote`
  re-check are transcribed in §74.1 rather than guessed here, because a commit cannot print its own hash.
- **What the four edited files do, and what they do not do.** All four are test files; `git diff --numstat` for this
  round is `Tests/webos/channel_identity.test.js` 20/8, `flutter_app/test/channel_identity_test.dart` 12/0,
  `flutter_app/test/live_contracts_test.dart` 16/9, `flutter_app/test/live_source_composer_test.dart` 51/8 — 99 added,
  25 removed, **zero** product, fixture, workflow, harness or `run.sh` lines. Zero `test(` lines are added or deleted, so
  the webOS census stays 278 and the Dart census stays 301 passed + 1 skipped; no `check(` line moves, so the Swift
  census stays 1075; no digest, ceiling, `MIN_ASSERTIONS`, `EXPECTED_FILES`, `schemaVersion` or composer case count
  moves. The pin table's six values are untouched — the new guards compare the same values, they just now carry them.
- **Local checks actually performed.** `node --check Tests/webos/channel_identity.test.js` → exit 0 (**syntax parsing
  only**, disclosed, not a behavioural check); `git diff -U0` hunk inspection and a `' + '` / `+ '` scan across the four
  Dart files (only integer arithmetic at `live_source_composer_test.dart:722`); signature checks against
  `flutter_app/lib/core/live_contracts.dart:180` and `webos_app/app/js/playlist_contracts.js:243`; an indentation check
  confirming `live_source_composer.dart:336` is the pair with six leading spaces, which the deletion mutation anchors on.
  No `flutter analyze`, no `flutter test`, no `node --test`, no build, package, sign, install or device run — **every
  behavioural claim is NOT VERIFIED until a runner prints it**.
- **Two reviewer premises the artifact refutes, recorded rather than silently followed.** Reviewer item 3 named
  `Sources/Core/LiveTVContracts.swift:92-94`, which is `ChannelMember`'s provider fields; the recipe is `:189` and its
  layout is already pinned at `Tests/live-foundation/main.swift:756`-`:766` in three forms (equality, folded-key denial,
  impersonating-newline denial). The asymmetry was real but sat on webOS and Dart, which held only the equality — that is
  what this round closes. Reviewer item 4 said the `subtitleTracks` carrier had "no falsification lever";
  `live_source_composer_test.dart:592`-`:608` already contained two (set equality plus the per-pair value rule), but
  §72.1 argued them in prose instead of executing them, which is the substantive half of the objection and is what the new
  in-memory mutation block answers.
- **§74.0 is the acceptance checklist.** Twenty-two rows: `No issues found!` ×3 (the round's central claim, since one
  info cancelled three legs at the last head), `🎉 301 tests passed, 1 skipped.` ×2 with 302 row-shaped claims and the
  `platform_identity` skip unchanged, webOS eight count literals + three row-count claims + the two reworked titles
  staying `ok`, Swift `assertions: 1075` / `(floor 833)` / `live foundation OK`, `typecheck OK (54 files)` once in the CI
  job, six recipe digests unchanged with 24 lines iff both Dart `Test` steps run, `APK/AAB legal assertions passed: 14
  files per package` iff android runs, artifact presence by iff-clause with byte sizes transcribed never predicted, the
  windows release expected to stay red on the upstream `mpv-dev-x86_64-20230924-git-652a1dd.7z` integrity class, Quality
  six jobs success, the `Live API` job still skipped, version identity still `2.0.0-22`. Explicitly **not** predicted:
  `# duration_ms`, artifact sizes, step durations, ordinals beyond counts, macOS/android reservation timing.
- **Verdict label for §74.** PRE-DECLARED, COMMITTED, PUSHED, NOT YET SETTLED. The contract evidence at `57b2453`
  remains what §73.1 recorded: webOS and Swift green on every pre-declared figure, Dart red from this project's own lint
  gate. `57b2453` is not a green head, and the Android-installable head remains `96cc193` until row 21 resolves.
  User-visible behaviour is unchanged; subtitle playback, transport, renderer capability, the astral byte model, the
  composer record shape and the 45 device cells stay open and NOT VERIFIED.

```
STATE task#135-s74.0 | branch ci/github-first-foundation | base 57b245350c3772cd1074baff360d7cb5ef119feb (git ls-remote, not a cached PR field), main 6dfd925095b0090b623443f396388fd4d552db63 unmoved | local tail before push: 78897e3 (playlist_parser_test.dart 3/2 lint repair) + 0700146 (docs §73.1) + this docs tail + one test-only commit, pushed as ONE fast-forward this turn, pushed SHA transcribed in §74.1 | ROUND-74 DIFF: 4 test files 99/25 (webos 20/8, channel_identity_test.dart 12/0, live_contracts_test.dart 16/9, live_source_composer_test.dart 51/8), zero Sources / flutter_app-lib / webos_app / Tests-fixtures / .github / run.sh / pubspec lines, zero test( delta, zero check( delta, six recipe digests byte-identical, MIN_ASSERTIONS 833 / EXPECTED_FILES / schemaVersion 1 / cases 11 / ceilings unmoved | CHANGES: F2 pin witnesses now carry the compared digest inside the loop and compare recorded name+digest pairs after it (webos :1853-:1862, dart :360-:369 plus a value-bearing map guard); caption LAYOUT pinned on the two ports that lacked the two inequalities (webos :771-:772, dart :626-:637) while Swift already held all three at main.swift:756-:766 so no Swift file moved; the composer carrier guard converted from prose into an EXECUTED in-memory mutation witness (reader split :666-:681, two mutations :610-:643); lint scan clean; three §72.1 corrections and two reviewer premises as dated addenda | ANDROID VERDICT: 142653425099 is the LINT class, not the 2306f83 media_kit HTTP-618 family — zero matches for failed to download / http 618 / pub get failed / connection closed / SocketException, Got dependencies! at :1287 and :1343, the info at :1348 names test/playlist_parser_test.dart:175:27 prefer_interpolation_to_compose_strings, 1 issue found. at :1350, exit 1 at :1351; win-dart 142653425551:296/:298/:299 is the same single issue | WINDOWS RELEASE: 142653425744:393 CMake Error at …/media_kit_libs_windows_video/windows/CMakeLists.txt:43 (message), :395 the mpv-dev asset name, :396 Integrity check failed please try to re-build project again, :402 Unable to generate build files — upstream class, retry policy is an owner decision, unchanged by this diff | 73.1 ARITHMETIC OWNED: the settle table has 8 rows → 5 MATCH (1,2,3,4,8) / 2 MISMATCH (5,7) / 1 NOT VERIFIED (6); §73.0's prediction table has 6 rows → 3/2/1, which is the "three of six" the heading counted without naming its table | §64.4 EXECUTED EVIDENCE: webOS 142653424745:1252 ok 213 carries BOTH defect blocks (plus :1222 ok 207 UTF-8 ceiling, :1257 ok 214, :1262 ok 215); Swift via 142653424964:338-340 plus the census decomposition 1042 + 33 = 1075 (28 added check( − 1 removed, two of the additions inside four-iteration renditionSentinels loops); Dart NOT VERIFIED because neither Test step ran | TYPECHECK OCCURRENCES: twice across 57b2453 (CI 142653424964:293 and Build 142653425422:593), once per printing job, (54 files) unchanged, zero in the build-webos job | F1 CORRECTION: the cancelled macOS leg's cause IS printed — check-run annotations for 142579776413 give "The job was not acquired by Runner of type hosted even after multiple attempts" (failure) and "Due to capacity constraints, jobs targeting macOS arm64 runners may experience longer queue times." (notice), with runner_id 0, runner_name empty, NO details key present, steps [] and 15m00s queued — scheduling-side verdict strengthened, unchanged | F3: # duration_ms 1089.028862 dropped from the eleven-of-eleven list (never pre-declared, zero other ledger mentions, not a pin) → eleven pre-declared count/identity literals, eleven matched | F4: the reader has SEVEN StateError refusals (:547 :557 :561 :563 :580 :582 :595), the omitted :595 being the strict pair rule; current blob addresses :679 :689 :693 :695 :712 :714 :727 | LOCAL CHECKS: node --check on the edited webOS suite (syntax only, disclosed) and git diff hunk inspection; NO analyze/test/build/package/sign/install/device run — everything behavioural NOT VERIFIED | APPEND-ONLY: git diff --cached -U0 57b2453 -- <ledger> | grep -c '^-[^-]' = 0 for all three ledgers, DEVICE_VALIDATION_MATRIX.md has no diff, no historical line rewritten, per-commit proof by git show <sha> -- <ledger> | BOUNDARIES: no subtitlesEnabled/selectedSubtitleTrackId activation, no player call site, no UI/menu/focus, no production store.save( caller, no shared-parser→live wiring, no .github edit, no external probe, no tag/release/sign/install/device work, owner's session untouched | NOT VERIFIED: the pushed head until §74.1, subtitle playback/transport/rendererCapability/ASS-SSA/shaping/RTL, astral byte model, a non-empty composer re-parent, 45 device cells | SIX OWNER DECISIONS OPEN | next: read the three runs only when terminal, settle §74.0 row by row with its own printed total, leave §74.1 unpushed
```

## 2026-12-01 — round 75 (§74.1 settle of `1372813`, §75.0 pre-declaration, test-only hardening of the two round-74 files)

- **Where the mission stands now.** `1372813` is the first head of the mission whose **Build run is fully green — all eight
  jobs** — and whose Quality (`46661089906`, six jobs) and CI (`46661090109`, `Live API verification` skipped by
  configuration) runs are success. §74.1 settles its twenty-two pre-declared rows: **twenty MATCH, two MISMATCH, zero NOT
  VERIFIED**, and both mismatches are informative rather than cosmetic — row 15 was a census pattern of mine that matched
  only the webOS TAP printer (contract-neutral figure 6 per printing job, 24 for the head), and row 20 predicted a red
  Windows release leg that came back green on byte-identical inputs.
- **What the Windows result changes, honestly.** The `mpv-dev` integrity class observed at `57b2453` (`142653425744:393`,
  `:395`, `:396`, `:402`) did **not** recur at `1372813` (`142690508729:415` built `ccloud.exe`, `:438` staged
  `libmpv-2.dll` at 29,764,622 bytes, `:813` uploaded `release-Windows-2.0.0-22` at 61,077,195 bytes). Cache keys and
  dependency resolution are identical in both legs and the diff contains no workflow, pubspec or lockfile byte, so the
  remaining difference is confined to media_kit's `download_and_verify` of an upstream archive — transient availability,
  established by elimination, never printed as a cause. "Reproduces" is retired for this class, the vendoring/mitigation
  item is downgraded to OPTIONAL HARDENING, and the earlier "Android-installable head stays `96cc193`" is superseded by
  this head's green android leg and `release-Android-2.0.0-22` (126,534,797 bytes).
- **What round 75 shipped.** `616db9e` strengthens two test bodies the review flagged as its own round-74 work, adding no
  `test(` line and no Swift file: the webOS embedded-newline denial becomes a positive digest pin whose key is spelled out
  with the newline carried as data (`Tests/webos/channel_identity.test.js:774`-`:777`), and the Dart deletion witness
  becomes indentation-independent with shape asserted before length and an eighth explicit reader refusal
  (`flutter_app/test/live_source_composer_test.dart:618`-`:655`, `:738`-`:744`). The ledger tail adds §74.1 and §75.0. No
  product file, fixture byte, workflow, `run.sh`, floor, pin, digest, version field or tag moved;
  `DEVICE_VALIDATION_MATRIX.md` has a zero diff.
- **What is NOT VERIFIED after this round.** Everything about those two test files — they were only syntax-parsed locally,
  which is the entire extent of permitted local work. The webOS row title, the two Dart composer rows, the three censuses,
  and the Windows-domain legs all belong to round 76's reading of §75.0. Subtitle playback, transport behaviour,
  `rendererCapability`, ASS/SSA and shaping/RTL rendering, the astral byte model, a non-empty composer re-parent through a
  real store path, and the 45 device cells stay open.
- **Next round's job.** Read the three runs for the new head only when all are terminal, answer §75.0's 24 rows one by one
  with the printed line and job id (using §74.1(c)'s commands for the row-shape and assertion-script censuses and
  §74.1(a)'s corrected pattern for the recipe census), apply row 23's zero-delta rule as the test that this round changed
  only what it claims, and settle §75.0 in a dated addendum that rides the following push.

```
STATE task#135-s75 | branch ci/github-first-foundation | base 13728132120ec17b3e76f7c74a95c55598d3f074 verified by git ls-remote (never a cached PR field), main 6dfd925095b0090b623443f396388fd4d552db63 unmoved | local tail: 616db9e (two test files) + this docs tail, ONE fast-forward push this turn, pushed SHA transcribed in §75.1 | ROUND-75 DIFF: 2 test files 47/20 (webos channel_identity.test.js 12/7, live_source_composer_test.dart 35/13) + plan 204/0 + EXECUTION_LOG 94/0 + this file's tail, zero Sources / flutter_app-lib / webos_app / Tests-fixtures / .github / run.sh / pubspec lines, zero test( delta, zero check( delta, six recipe digests byte-identical, MIN_ASSERTIONS 833 / EXPECTED_FILES 54 / schemaVersion 1 / cases 11 / ceilings unmoved | CHANGES: F3 converts a non-falsifiable inequality into a positive layout pin with the newline carried as data (webos :774-:777) while keeping the folded-key denial and the collision refusal; F4 makes the executed deletion witness cut by trim-scan line location (:628) with the reader span from the newline scan (:738, :744), shape before length (:636 before :640, :647 before :651), and an eighth same-line refusal (:740) → 8 refusals in _carriedFieldsFrom, 9 throw StateError in the file (unrelated helper :288); §74.1 and §75.0 added as new sections | 74.0 SETTLE: 22 rows → 20 MATCH / 2 MISMATCH / 0 NOT VERIFIED, 20+2+0=22 stated against the source section's own count | MISMATCH 1 (row 15, F1): `# caption recipe vector ` is a webOS TAP artefact of the printer → anchored count 0 outside webOS (sum 6, not 24); corrected contract-neutral pattern `caption recipe vector [a-z-]+ -> sub:[0-9a-f]{32}$` gives 6 in 142690508119 + 6 in 142690507867 + 6 in 142690507258 + 6 in 142690510546 = 24; naive `caption recipe` = 8 webOS / 7 per Dart job / 6 Swift | MISMATCH 2 (row 20, F2): windows release GREEN at 1372813 on cache keys identical to the red leg 142653425744 → transient upstream availability by elimination, NOT printed as a cause and NOT a repair by this round; RETRACTED "printed again at this head exactly as predicted" (plan:8996-8998) and "Android-installable head stays 96cc193" (log:5210); vendoring downgraded to OPTIONAL HARDENING | CORRECTIONS: plan:8972 `:1347` → `:1346` for Analyzing flutter_app... (F5, a citation not a pin); §73.1 (h)(1) anchored 6 in 142653424964 is actually anchored 0 / naive 6 (F1's own precedent); windows-smoke-evidence is 268,824 bytes not the 268,844 quoted to me | GREEN FIGURES AT 1372813: Flutter 301 passed / 1 skipped in 142690507258:1467 and 142690510546:1712, webOS 278/278/0 at 142690507867:1581-:1588, Swift assertions 1075 floor 833 at 142690508119:338-:340, typecheck OK (54 files) twice (142690508119:293, 142690509058:593) with zero assertions/recipe lines in the macOS build leg, APK/AAB 14 files per package rendered once at 142690510546:2217 and echoed as source at :2175, version 2.0.0 build 22 in 142690508299:133, artifacts 15496146809/15495256416/15494975341/15495341054 plus the six other Windows-domain names (seven Windows-domain, ten in total), tags unchanged (6 refs, 4 names, 2 peeled), latest release still windows-1.0.8 | METHOD (F6): censuses published as commands (`^✅` 300, `^##\[group\]✅` 4, `^⏭` 1, `^❌` 0, substring `✅ /home/runner` 301, substring `✅` 304) against `gh run view --job … --log` piped through ANSI strip then `sed -E $'s/^[^\t]*\t[^\t]*\t[0-9T:.Z-]+ //'`, line counts preserved so job:line cites are reproducible | LOCAL CHECKS: node --check on the edited webOS suite, dart format --output=none on the edited Dart test (parse/report only, nothing written); NO analyze, test, build, package, sign, install, emulator, device or host fetch — both files' behaviour NOT VERIFIED | APPEND-ONLY: git diff -U0 1372813..HEAD -- <ledger> | grep -c '^-[^-]' = 0 for plan / EXECUTION_LOG / this file, plan numstat 204/0, log 94/0, DEVICE_VALIDATION_MATRIX.md zero diff and all 45 cells still Not tested, no historical line rewritten | BOUNDARIES: no subtitlesEnabled/selectedSubtitleTrackId activation, no player call site, no UI/menu/focus, no production store.save( caller, no shared-parser→live wiring, no .github edit, no external probe, no tag/release/sign/install/device work, owner's session untouched | PROTOCOL: one push, git ls-remote the new head, then STOP — no hosted log for the new head is read in round 75 and no run is polled | SIX OWNER DECISIONS OPEN | next: settle §75.0's 24 rows from terminal logs only, apply the zero-delta rule
```

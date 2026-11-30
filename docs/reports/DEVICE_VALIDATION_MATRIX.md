# CCloud — Device Validation Matrix (subtitles + live failover)

**Purpose:** an owner-executable checklist. Every row is filled by a human being in front of a real screen.
**Standing engineering verdict:** `DEVELOPMENT BUILDS VERIFIED — RELEASE BLOCKED.`
**Nothing in this document was observed on a device by the engineering team.** No team member operated the installed Mac app, an Android phone, an Android TV, the H713 projector, or the owner's logged-in session. Rows that the team could not physically observe are `Not tested`, and that is the expected value for essentially every subtitle row today.

---

## 0. Rules of evidence for this document

1. **Record the SHA you actually installed** next to every result. A device result recorded against the wrong commit is worthless.
2. A cell may move from `Not tested` to `Pass` **only** if you watched the behaviour happen. "The build is green" and "the code says it should" are not device evidence.
3. An absence of a visible signature is **not** a pass. If you looked and nothing happened, record `Not tested (no signature observed)`, not `Pass`.
4. **Never copy a stored address, host, query key, token, channel name or group-title into a result line, a screenshot caption, or a bug report.** If the app ever renders one of those where it should not, that fact is itself the finding — report "an address was rendered on screen at <screen>" and do not transcribe it.
5. **Use only your own authorised content.** Where a step needs a failing or captioned stream, supply it yourself. This document names no provider and no source.
6. Where an expectation rests on engine behaviour that this repository does not itself implement or prove, it is labelled `Not verified in code`. Do not treat such a line as a claim about a platform.
7. Any caption, subtitle, subtitle-file or cue-text row that you manage to make work today would be a **surprise**: see §2. Record it as an anomaly, not as a feature.

---

## 1. Code state this matrix is written against

`git ls-remote origin` was re-read at the time of writing, and the state has moved since this checklist was commissioned. Read this section again before you start on a device, and again before you record anything.

| Item | Value as read at the time of writing | How to re-check |
|---|---|---|
| Development branch | `ci/github-first-foundation` | `git ls-remote origin refs/heads/ci/github-first-foundation` |
| Development remote head | `699f517f28032db8563592e76452c94f81ad8c97` | same command |
| Head this brief was commissioned against | `a20c831703d12a43123fa5c7aa49d5fa59f5afc2` (still the last head whose CI is fully green) | `git log -1 --format=%H a20c831` |
| Round C commits | `e45f40b` (parser contract), `e183b3a` (ladder anchor + review findings) — **now pushed**, both are ancestors of `699f517`; records `efcb997`, `699f517` | `git merge-base --is-ancestor e45f40b 699f517 && echo pushed` |
| `main` | `6dfd925095b0090b623443f396388fd4d552db63`, byte-untouched | `git ls-remote origin refs/heads/main` |
| Release identity | `version.json` → `"version": "2.0.0"`, `"build": 22` (one canonical identity for every platform) | `cat version.json` |
| CI at `699f517` | run `46348601570` → **completed / failure**, one job: `Flutter analyze and tests` (`141616665349`). Hosted literal: `error • Undefined name 'LiveCatalogStateCodec'. … • test/playlist_parser_test.dart:335:23 • undefined_identifier`, then `1 issue found. (ran in 12.9s)`, `##[error]Process completed with exit code 1.` | `gh api repos/iR0ham/CCloud/actions/runs/46348601570/jobs` |
| Build at `699f517` | run `46348601572` — Quality `46348601583` success; **`windows / Dart analyze` (`141616665721`) and `android / Android/TV universal APK + AAB` (`141616665760`) failed on that same single analyzer error**; `macOS arm64 build`, `windows / Windows release build`, `windows / Windows installer install + smoke test`, `windows / Windows runtime smoke test`, `webos / webOS IPK` all success at the time of reading; the Skia leg was still running. **No Android APK or AAB artifact exists for `699f517`** (its build steps 13–17 were `skipped`). | `gh api repos/iR0ham/CCloud/actions/runs/46348601572/jobs` and `…/artifacts` |
| Round C hosted result | webOS `# tests 264`, `# suites 0`, `# pass 264`, `# fail 0`, `# cancelled 0`, `# skipped 0`, `# todo 0` (job `141616665293`); Swift `typecheck OK (54 files)` and `==> live foundation assertions: 922 (floor 833)` (job `141616664839`). Both matched the prediction in §59.7 of the plan. Flutter's predicted `🎉 288 tests passed, 1 skipped.` did **not** run, because analyze failed first. | job logs |

**Consequence for your testing:** the Android rows are currently unrunnable **not because of your time but because no Android artifact exists for the newest head**. Either install from the last green head (`a20c831`, artifacts `CCloud-Android-2.0.0-22-*.apk` / `.aab` inside `release-Android-2.0.0-22`, artifact id `15342339159`) and record `a20c831`, or wait for the Dart fix and rebuild. Whichever you pick, write the SHA in the results log.

**Round C changed nothing you can see.** It is a contract round: the three parsers gained an explicit recognition branch for `#EXT-X-MEDIA` lines spelling `TYPE=SUBTITLES` that **counts them and carries nothing from them**, and it is deliberately not persisted. No playlist a user can reach changed behaviour, and no subtitle became reachable (§59.6; independently re-verified in §2 below).

### 1.1 Dated update, added when this document was committed (appendendum — the table above is left as it was written)

The head named in §1 moved before this page could be committed, and the single Dart analyzer error that caused the `699f517` failure was repaired and pushed. State at commit time, each line re-read rather than inferred:

| Item | Value | How it was verified |
|---|---|---|
| Development remote head | `66e2649e02884d9ddef9f9ae8e3747dce6694aa2` | `git ls-remote origin refs/heads/ci/github-first-foundation` |
| `main` | `6dfd925095b0090b623443f396388fd4d552db63`, byte-untouched | same command |
| CI / Quality / Build at `66e2649` | runs `46350931318`, `46350931360`, `46350931374` — all `completed / success`, attempt 1 | `gh api repos/iR0ham/CCloud/actions/runs/<id>` |
| Flutter verdict, first time at a Round C head | `No issues found! (ran in 15.6s)` and `🎉 288 tests passed, 1 skipped.` (job `141624044365`) | hosted job log, ANSI stripped |
| The three Dart Round C tests | each printed as a pass: `a rendition-bearing document stays a channel list with its three rows`, `a counted rendition never becomes an address, a member or a source`, `a catalog encoded from the rendition parse holds no rendition reference` | same job log |
| Android artifact | `release-Android-2.0.0-22`, id `15346382433`, `126541475 bytes` | `gh api repos/iR0ham/CCloud/actions/runs/46350931374/artifacts` |
| macOS / webOS / Windows artifacts at the same head | `release-macOS-2.0.0-22` (`15346625731`), `release-webOS-2.0.0-22` (`15346098190`), `CCloud-windows-x64-setup` (`15346198144`) | same command |

**What this changes for you:** every statement in §1, §3.3 and §5.2 that reads "no Android artifact exists" or "install `a20c831` instead" applied to `699f517` and is **superseded from `66e2649` onward** — the Android phone and Android TV rows are installable again at that head. Round C is now hosted-green on all three ports, which is a statement about the repository, not about any device: nothing in §2 through §8 changed, the shared parser still has zero production call sites, and still no caption is reachable anywhere. Re-read the two commands at the top of §5 before you record anything, and write the 40-character head you actually installed.

---

## 2. Prerequisites that are false today

These are not warnings; they are the reason nine of the nine subtitle dimensions are unreachable right now.

| # | Prerequisite | Actual state at `699f517` | Evidence |
|---|---|---|---|
| P-1 | *"There is subtitle playback code on at least one port."* | **False. There is none on any port.** | Flutter: `_applyTracks` reads only `tracks.audio` (`flutter_app/lib/screens/player_screen.dart:256-268`); the only track call in the app is `_player.setAudioTrack` (`:2023`); repo-wide, `tracks.subtitle` and `setSubtitleTrack` appear **nowhere** in `flutter_app/lib`. Swift: `.legible` appears **nowhere** in `Sources`; the only media-selection group ever loaded is `.audible` (`Sources/Player/PlaybackController.swift:384`, selection read at `:395`). webOS: no track or caption code in `webos_app/app/js/player.js`; the only `subtitle` hits in the whole webOS bundle are layout sub-labels (`ui.js:28`, `ui.js:109`) plus the parser's recognition count. |
| P-2 | *"The shared playlist parser runs in the shipping apps, so a subtitle rendition would at least be parsed."* | **False. The parser entry point has zero production call sites on all three ports.** Only its URL helpers are imported by production code. | Dart `parsePlaylist` is defined at `flutter_app/lib/core/playlist_parser.dart:162` and reached only from inside its own file (`:395-396` `compute(_parsePlaylistOffIsolate…)`, `:405-407`); its registry consumer `registerParsedPlaylist` (`flutter_app/lib/core/source_registry.dart:40`) is imported by **nothing** in `flutter_app/lib`. Swift `LivePlaylistParser.parse` (`Sources/Core/LivePlaylistParser.swift:237`) has no production caller — production uses only `canonicalStreamURL` / `isSensitiveURL` / `protocolHint` (`Sources/Core/LiveSourceComposer.swift:292,351,352`, `Sources/Core/BuiltInLiveCatalogAdapter.swift:90,95,108`); the Mac live M3U entry point remains the legacy `LiveTVM3U.parse` at `Sources/Core/LiveTVM3UClient.swift:66`. webOS: `CC.playlistParser.parsePlaylist` appears only at its definition and export (`webos_app/app/js/playlist_parser.js:1069+`); the bundle's only reference to the module from another file is a comment (`webos_app/app/js/builtin_catalog_adapter.js:9`). Same conclusion recorded independently in §59.6. |
| P-3 | *"A subtitle file can be chosen."* | **False.** There is no picker on any port. `file_picker` / `file_selector` are absent from `flutter_app/pubspec.yaml`, and `NSOpenPanel` appears nowhere in `Sources`. §54.9 keeps the picker behind an unstarted license/security/CI review. | grep over `flutter_app/pubspec.yaml` and `Sources` |
| P-4 | *"Round C made a subtitle reachable."* | **False.** It counts the tag (`flutter_app/lib/core/playlist_parser.dart:113-121`, `:274-282`; `webos_app/app/js/playlist_parser.js:858-866`; `Sources/Core/LivePlaylistParser.swift:344-346`) and never reads, canonicalises or appends the rendition `URI`. The count is not persisted. | §59.6, plus the three parser files |
| P-5 | *"Per-platform subtitle capability has been measured."* | **False, and the ledger already says so.** The single capability field is `rendererCapability`, carried per source (`webos_app/app/js/channel_identity.js:192`), written as `Not Yet Verified` by default (`webos_app/app/js/playlist_parser.js:1053`, `webos_app/app/js/builtin_catalog_adapter.js:147`) and validated in the contract (`webos_app/app/js/playlist_contracts.js:348-350`, Swift `Sources/Core/LiveTVContracts.swift:66`, Dart `flutter_app/lib/core/live_catalog_codec.dart:511`). Raising it requires device evidence, and **no** device evidence exists. Do not create a second subtitle capability flag anywhere. §54.11(b) |
| P-6 | *"Android TV / macOS expose the multi-source toggle."* | **Half false.** The toggle exists in the Flutter app (`flutter_app/lib/screens/settings_screen.dart:233-241`) and in the webOS settings screen (`webos_app/app/js/screens/settings.js:21`, default `webos_app/app/js/store.js:39`), but the macOS app has **no** such UI: `LiveMultiSource.swift` is core-only and states at `:43-44` that it carries "**No user-visible string of any kind**", and no `Sources/UI` file calls it. | those files |

### 2.1 Which rows are blocked on engineering, and which are yours

| Dimension | Blocked on | Owner time today? |
|---|---|---|
| Track enumeration | Round E (playback wiring on each port) after Round D (persisted contract `subtitleTracks` / `selectedSubtitleTrackId` / `subtitlesEnabled`, §54.4) | **No** — nothing to enumerate |
| Embedded playback | Round E; on macOS also Round C2 (HLS master + rendition-group support is a player/network phase, §54.3/F) | **No** |
| External SRT/VTT loading | Round E + Round H (picker review, §54.9) | **No** |
| ASS/SSA | **Explicitly deferred by the owner's own scope decision S0** (§54.2), and admissible only where a renderer is proven | **No** |
| Persian shaping / Arabic shaping | Round E first; shaping itself is renderer-side, `Not verified in code` on every target | **No** |
| RTL and mixed RTL/LTR | Round E; advanced RTL polish is deferred by S0 (§54.2) | **No** |
| Timing / synchronisation | **Deferred by S0** (§54.2: timing offset) — a later round, not this base | **No** |
| Remote-control navigation | The *existing* controls are testable today (they are the harness for every later caption menu). The *subtitle* menu is Round E. | **Yes, as a baseline only** |
| H713 in-place stale `error` (§4) | Nothing. This one is **yours**: it cannot be settled by any test on the current architecture (§60.1, §60.3) | **Yes — this is the one open device question** |

---

## 3. The matrix

### 3.1 Summary grid (all 45 cells are `Not tested`)

| # | Dimension | macOS / AVPlayer | Android phone | Android TV (D-pad) | Windows / libmpv | webOS H713 |
|---|---|---|---|---|---|---|
| 1 | Track enumeration | Not tested | Not tested | Not tested | Not tested | Not tested |
| 2 | Embedded playback | Not tested | Not tested | Not tested | Not tested | Not tested |
| 3 | External SRT/VTT loading | Not tested | Not tested | Not tested | Not tested | Not tested |
| 4 | ASS/SSA | Not tested | Not tested | Not tested | Not tested | Not tested |
| 5 | Persian shaping | Not tested | Not tested | Not tested | Not tested | Not tested |
| 6 | Arabic shaping | Not tested | Not tested | Not tested | Not tested | Not tested |
| 7 | RTL and mixed RTL/LTR | Not tested | Not tested | Not tested | Not tested | Not tested |
| 8 | Timing / synchronisation | Not tested | Not tested | Not tested | Not tested | Not tested |
| 9 | Remote-control navigation | Not tested | Not tested | Not tested | Not tested | Not tested |

Cell values to use: `Not tested` · `Not tested (feature not built yet)` · `Not tested (blocked: no artifact)` · `Not tested (no signature observed)` · `Pass (observed)` · `Fail (observed)` · `Blocked — owner decision`.

### 3.2 macOS / AVPlayer (the Swift app in `Sources/`)

| Dimension | Result | Expected observation if the feature existed | Discriminator |
|---|---|---|---|
| 1 Track enumeration | Not tested | A subtitle list appears in the playback UI next to the existing audio choice, showing every legible option of the current asset. Today the app never loads a legible group (`PlaybackController.swift:384` loads `.audible` only), so the correct current observation is **no subtitle list at all**. | Pass = a list whose item count equals the asset's legible options, including one "off" state. Fail = a list appears but is empty, or lists audible options under a subtitle heading. |
| 2 Embedded playback | Not tested | Selecting an embedded caption draws it over the video, and it disappears when "off" is chosen. | Pass = captions appear only after selection. Fail = captions appear unprompted (that would mean an engine autoselection the app never asked for — `Not verified in code` in this repo) or never appear at all. |
| 3 External SRT/VTT | Not tested | A file chooser reaches a local `.srt`/`.vtt` and cues appear in sync. There is no chooser today (P-3). | Pass = cues render from a file the app did not ship. Fail = the picker is missing, or the file loads but nothing renders. |
| 4 ASS/SSA | Not tested (deferred by S0) | If attempted at all, ASS/SSA either renders with styling or is refused with an honest message — never silently rendered as garbage. | Fail = styled tags (`{\…}`) appear as literal text. |
| 5 Persian shaping | Not tested | Persian captions render joined right-to-left, letters connected, no isolated-form boxes. | Fail = per-letter isolated glyphs, or reversed order. |
| 6 Arabic shaping | Not tested | Same as Persian, with harakat placed above the correct letters. | Fail = diacritics detached or stacked. |
| 7 RTL / mixed | Not tested | A caption mixing Persian with a Latin word keeps both runs internally ordered; the caption block hugs the correct edge. | Fail = the Latin run reverses, or punctuation jumps to the wrong end. |
| 8 Timing / sync | Not tested | Caption appears within ~0.3 s of the audible line; no drift across 20 minutes. | Fail = constant offset the user cannot correct, or growing drift. |
| 9 Remote/keyboard navigation | Not tested | The existing window controls respond to keyboard shortcuts; later, a subtitle menu must be reachable without a mouse. | Pass = every on-screen control is reachable by keyboard today. This is a baseline, **not** a subtitle result. |

### 3.3 Android phone (Flutter, `flutter_app/`, media_kit `1.2.6` per `flutter_app/pubspec.lock`; constraint `^1.1.10` at `pubspec.yaml:19`)

| Dimension | Result | Expected observation | Discriminator |
|---|---|---|---|
| 1 Track enumeration | Not tested (blocked: no artifact for `699f517`; see §1.1 — install `66e2649` or later, or `a20c831`) | The sheet titled «انتخاب صدا» (`player_screen.dart:2007`) gains a sibling subtitle list fed by `tracks.subtitle`. Today `_applyTracks` (`:256-268`) filters to `tracks.audio` only, so the honest current observation is **no subtitle entry anywhere in the sheet**. | Pass = the subtitle list is non-empty exactly when the media has caption tracks (you must know the media). Fail = the list is always empty, or always shows a phantom "no" item. |
| 2 Embedded playback | Not tested | Selecting a track switches captions live, without a restart. | Pass = switching is immediate and survives seeking. Fail = the switch needs a reload, or `setSubtitleTrack` returns but nothing changes. |
| 3 External SRT/VTT | Not tested | Pick a local caption file; cues render. | Fail = no picker (expected today), or a picker that returns a path the engine then ignores. |
| 4 ASS/SSA | Not tested (deferred by S0) | Refused honestly if unsupported. | Fail = styled tags rendered literally. |
| 5 Persian shaping | Not tested | Joined Persian at phone size. | Fail = isolated glyphs (a font/shape problem, not a caption problem — record which). |
| 6 Arabic shaping | Not tested | Joined Arabic with diacritics. | Fail = detached harakat. |
| 7 RTL / mixed | Not tested | Mixed Persian/Latin lines read correctly; note this app is Persian-first, so a wrong result here may be a renderer issue rather than an app issue. | Fail = reversed Latin run or mirrored digits. |
| 8 Timing / sync | Not tested (deferred by S0) | Cues match speech; no user offset control exists yet. | Fail = offset the user cannot see or correct. |
| 9 Remote/touch navigation | Not tested | Touch targets reach the caption menu with one hand; the player's live-path error text is «منبع قابل پخشی برای این عنوان پیدا نشد» (`player_screen.dart:276`) when nothing is playable. | Pass = the menu is reachable and dismissable without dead ends. |

### 3.4 Android TV (D-pad / Bluetooth remote)

The TV launcher identity is real and hosted-proven (see §5.3): the manifest carries both `LAUNCHER` and `LEANBACK_LAUNCHER` (`flutter_app/android/app/src/main/AndroidManifest.xml:38-45`), and the player handles `arrowUp`/`arrowDown`/`arrowLeft`/`arrowRight`/`select`/`enter`/`mediaPlayPause` (`flutter_app/lib/screens/player_screen.dart:903-923`).

| Dimension | Result | Expected observation | Discriminator |
|---|---|---|---|
| 1 Track enumeration | Not tested | A subtitle row appears in the on-screen menu and is **focusable** — the highlight lands on it with the D-pad and never skips it. | Fail = reachable by mouse/touch emulation only, or focus jumps past it. |
| 2 Embedded playback | Not tested | Captions render at 10-foot size, readable from a sofa distance. | Fail = readable only after zooming; record the font size you saw. |
| 3 External SRT/VTT | Not tested | On TV a local-file path is the hard case: there is no picker and no file access story yet. Expect `Blocked`, not `Fail`. | Fail = a picker that opens but cannot be operated by D-pad. |
| 4 ASS/SSA | Not tested (deferred by S0) | Honest refusal. | Fail = literal tags on screen. |
| 5 Persian shaping | Not tested | Joined Persian at TV size. | Fail = isolated glyphs. |
| 6 Arabic shaping | Not tested | Joined Arabic at TV size. | Fail = detached diacritics. |
| 7 RTL / mixed | Not tested | RTL captions on an RTL UI. | Fail = a caption pinned to the wrong edge. |
| 8 Timing / sync | Not tested (deferred by S0) | Same as phone. | Fail = drift over 20 min. |
| 9 Remote navigation | Not tested | Enter/Back/DPad-centre behave; `mediaPlayPause` toggles; the back key never exits the app to the launcher mid-stream without confirmation. Record the exact remote model. | Pass = no key is dead and no key double-fires. This is the row that gates every future caption menu on TV. |

### 3.5 Windows / libmpv (Flutter, `media_kit_libs_windows_video`)

| Dimension | Result | Expected observation | Discriminator |
|---|---|---|---|
| 1 Track enumeration | Not tested | `mpv`'s `sub-track` list is surfaced; libmpv enumerates embedded subtitle streams of HLS sources only if the build's ffmpeg has the demuxer — `Not verified in code` in this repository. | Fail = Android result does not reproduce on Windows. That is a **finding, not a surprise**: §H requires Windows to be verified independently, never inferred from Android. |
| 2 Embedded playback | Not tested | Selecting a caption track renders it; the choice survives a seek and a quality rotation. | Fail = selection resets on rotation (the rotation code is the same `_buildRotation` used by the live path). |
| 3 External SRT/VTT | Not tested | A local caption file loads through a Windows file dialog. | Fail = a dialog that returns a path libmpv cannot open (UNC / non-ASCII paths are the case to watch). |
| 4 ASS/SSA | Not tested (deferred by S0, but libmpv is the one engine where ASS is native) | Styled ASS renders with fonts; if it renders as plain text, that is the signature of a missing libass path. | Fail = literal `{\an8}` tags. |
| 5 Persian shaping | Not tested | Joined Persian with the bundled font. | Fail = boxes/tofu = font problem, isolated glyphs = shaping problem — record which. |
| 6 Arabic shaping | Not tested | Same. | Same. |
| 7 RTL / mixed | Not tested | RTL caption alignment. | Fail = mirrored Latin run. |
| 8 Timing / sync | Not tested (deferred by S0) | Same. | Fail = drift. |
| 9 Keyboard navigation | Not tested | Same shortcut set as the phone build's key handler; plus fullscreen (`keyF`) and mute (`keyM`) already in `player_screen.dart:911-913`. | Pass = every control reachable by keyboard. |

### 3.6 webOS H713 (the JS app in `webos_app/`)

The owner's own S0 acceptance list (§54.8) is wider than the nine dimensions and **remains the acceptance line**: a video-embedded caption; a remote SRT/VTT with and without CORS; a local file; Persian plus Arabic RTL and diacritics; long-stream memory; multi-hour stability; power-on/resume; teardown; repeated channel switching. Every one of those is `Not tested`, and the caption ones are additionally `Blocked — feature not built` (P-1). Do not let a passing §4 result be read as closing any of them.

| Dimension | Result | Expected observation | Discriminator |
|---|---|---|---|
| 1 Track enumeration | Not tested (blocked: no code) | `player.js` never touches `textTracks`; the honest current observation is that no caption control exists. | — |
| 2 Embedded playback | Not tested | — | — |
| 3 External SRT/VTT (remote, CORS ±) | Not tested | — | — |
| 4 ASS/SSA | Not tested | — | — |
| 5/6 Persian + Arabic shaping and diacritics | Not tested | — | — |
| 7 RTL / mixed | Not tested | The UI is RTL today (the seek bar is deliberately inverted at `player.js:127-128`), so a wrong caption direction would be a renderer issue, not a UI issue. | — |
| 8 Timing / sync | Not tested (deferred by S0) | — | — |
| 9 Remote navigation | Not tested | Keys are handled globally (`webos_app/app/js/nav.js:104`: `LEFT 37 / UP 38 / RIGHT 39 / DOWN 40 / ENTER 13 / BACK 461 / ESC 27 / BACKSPACE 8`) with the player intercepting while active (`:107-109`). Pass = Back closes the menu, then the overlay, then the player, in that order, and never leaves a focused control invisible. | Fail = a key that does nothing, or Back that quits the app mid-stream. |
| **P2 in-place stale error** | **Not tested — see §4. This is the one row worth your time today.** | | |

---

## 4. H713 checklist — the one open P2 question (webOS failover)

### 4.1 The question, exactly

`webos_app/app/js/player.js` builds its player state **once per open**, stamping `gen: ++GEN` at `:62`. Every media listener is wrapped by `liveMedia` (`:495-501`), which drops a callback whose captured generation differs from `P.gen`. That is why a stale callback from a **previous player build** cannot touch the current row — thirteen deterministic cases in `Tests/webos/live_player_failover.test.js` now execute green on the runner (§59.3).

Channel switching does **not** create a new build:

* `switchChannel` (`:289-296`) keeps the same `P` and therefore the same `P.gen`, and hands the same element to `loadMedia`;
* `beginLadder` (`:467-471`) replaces `P.ladder` and resets `P.ladderPos` to `0` with **no generation bump**;
* `loadMedia` (`:96-115`) reassigns `P.video.src` on that same element (`:101`) and calls `P.video.load()` (`:104`);
* `onVideoError` (`:299-301`) checks only `if (!P) return;` and then `if (advanceAttempt()) return;`, i.e. it consumes a step of whatever ladder is currently installed.

So: **can a media `error` belonging to the old row's `src` arrive after the new row's ladder has been built, and silently consume one step of the new row's ladder — starting the new channel on its second address instead of its anchor?**

Twelve of the thirteen deterministic cases already pass, and the thirteenth (`ok 161`) is green at `260 / 260` on the runner; its `:711`–`:721` tail is now executed evidence (§59.3). **The in-place case is neither reproduced nor guarded**: no case fires a stale error through `switchChannel`, and a fake DOM cannot answer whether a real webOS video element emits a late stale error for a `src` reassigned on the same element. That is exactly why it is a device question and why §60.5 records this work as *development-accepted and device-open*.

### 4.2 What you need before you start

1. The H713 (or any real webOS target) with the install path you already use. Nothing here requires reconfiguring developer mode.
2. Your own playlist, with the multi-source list on. The switch is the row titled «فهرست چندمنبعی شبکه‌های زنده» in the app's settings screen (`webos_app/app/js/screens/settings.js:21`), default on (`webos_app/app/js/store.js:39`). Leave it on.
3. Two channels from a country list you are authorised to use: **channel A** that is currently failing or very slow to start, and **channel B** that starts reliably and fast. Do not write their names in your notes — refer to them as A and B.
4. A phone camera or the TV's own screen-recording feature if your model has one, so you can replay the timing afterwards.

### 4.3 Procedure

**Control run first (3 trials).** With A idle (not open), open the live player on some working channel, press the button labelled «شبکه‌ها» (`player.js:76`), pick **B** from the «انتخاب شبکه» list (`:252`). Record: seconds from selecting B to first picture, and whether any error card appears. Repeat 3 times. This establishes what a *clean* switch looks like on your unit.

**Test run (3 trials).** Open **A** and wait until it is demonstrably failing — either the spinner has been sitting for several seconds, or the card «پخش این منبع ممکن نشد» with the hint «ممکن است کدک پشتیبانی نشود یا منبع در دسترس نباشد.» is showing (`player.js:304-305`) with the buttons «تلاش دوباره» / «کیفیت دیگر» / «بازگشت» (`:307-309`). While A is still in that state, open «شبکه‌ها» and select **B** — and **start counting immediately**. Record the same two facts.

**Compare.** The signature of the defect is that B behaves as if one of its attempts had already been spent:

* B takes noticeably longer to reach picture in the test run than in the control run, or
* B fails on the first try with the error card **and the «کیفیت دیگر» button missing** even though B has more than one stored address. That button's presence is driven by `alternativesLeft() > 0` (`player.js:303`, `:308`, computed at `:489-493`), so its early disappearance is a visible trace of a ladder position that advanced without your consent; or
* B arrives at a picture that looks like a different (lower) rendition than the one the control run produced — its anchor was skipped.

If the test run matches the control run on all 3 trials, record: `Not tested (no signature observed in 3 trials) — in-place stale error remains NOT VERIFIED`. **Do not record a pass or "no defect".** The absence of a visible signature is not proof that the event never fires: the app prints nothing about the ladder (`P.ladder` lives only on `P`), and no address or step number is ever shown on screen.

### 4.4 Evidence to capture, and where the logs are

* Screen recording (or camera video of the screen) covering both runs, with the remote audible/visible.
* A table of trials: `run (control/test)`, `seconds to first picture`, `error card shown? (yes/no)`, `«کیفیت دیگر» button shown? (yes/no)`.
* **The app writes no console output at all** — verified: `grep -rn "console\.(log|warn|error)" webos_app/app/js` returns zero hits. So there is no in-app log to attach.
* The only system-level source would be the device's own log stream, and whether the webOS WebView reports a late media error there is `Not verified in code` from this repository's point of view. If you do not already have a device-log path set up, **do not set one up for this** — treat it as out of scope.
* **If this cannot be observed on your unit — no reliable failing channel, no way to time the switch, no recording — say so explicitly and record `Not tested (unobservable on this device)`.** That is a complete and honest answer, and §60.5's device-open status stays exactly where it is. Nobody will read an unanswered row as a pass.

### 4.5 If the event IS observed — what the fix may and may not be

* **May:** the shape already present in the same file at `player.js:108-112` — a per-attempt listener or token created **inside `loadMedia`**, closing over that attempt's own `source`, attached to the element **before** `P.video.load()` at `:104` so a synchronous error during `load()` is not missed, and self-removing the way `seekOnce` does at `:109`.
* **May not:** a `P.currentSource === …` comparison written inside `onVideoError`. §57.4 once recommended that; §60.1 supersedes it, because `onVideoError` is declared at `:299` with no parameter and `P.currentSource` has already been overwritten by the newest `loadMedia` at `:98` — the comparison is a self-comparison that is **always true**. Anyone implementing it literally would leave the `:289-296` hole wide open while the ledger read as if a guard existed.
* **Not yet at all:** the standing decision (§60.1) is to write **no such code** until either a device shows the event exists or a deterministic test can exhibit it. Today's green suite is not the evidence either way: `:711` was found to be a real but non-discriminating assertion (§60.3), and the harness cannot fire the event.
* Whatever lands must not move the two stated bounds in `player.js:443-446` (error-driven failover only; no watchdog timeout) or the `rendererCapability` ledger (P-5).

---

## 5. Per-target: what is hosted-proven, and what that proof is not

**What "hosted-proven" means in this section.** Every line below is a job-level fact read from GitHub Actions output for one specific commit — a job concluded `success`, or a log printed a literal. The method was `gh api repos/iR0ham/CCloud/actions/jobs/<id>/logs --allow-escape-sequences` with ANSI stripped. **None of it is an observation on a device.** No CI job here installs an app on your Mac, your phone, your TV, or the H713; no CI job ever looks at a caption; and except for the Windows legs, no CI job launches a built app at all. A green number in this section is a statement about the repository, not about your hardware.

Marker used below: **[read]** = this line was read from the hosted log during this task; **[ledger]** = quoted from `docs/reports/PENDING_WORK_COMPLETION_PLAN.md` without a fresh log read.

Because a repair push was in flight while §5–§8 were being written, every SHA-specific line below is **as of writing**. Re-check before you rely on any of it:

```
git ls-remote origin refs/heads/ci/github-first-foundation refs/heads/main
gh api "repos/iR0ham/CCloud/actions/runs?branch=ci/github-first-foundation&per_page=6" --jq '.workflow_runs[] | [.head_sha[0:7],.name,.id,.status,.conclusion] | @tsv'
```

As of writing: dev remote head `699f517f28032db8563592e76452c94f81ad8c97`, `main` `6dfd925095b0090b623443f396388fd4d552db63`, `version.json` = version `2.0.0` / build `22`. The Dart repair (`…Migration.migrate(document)` replacing the un-imported codec name at `flutter_app/test/playlist_parser_test.dart:335`) existed locally as two commits that were **not yet on the remote** at the time of reading, so no artifact set for the repaired head was visible; see §1.1 for what changed before this page was committed.

### 5.1 macOS (the Swift app in `Sources/`)

| Proven at job level | Evidence | What it does **not** prove |
|---|---|---|
| The Swift core compiles and the contract harness passes | CI job `141616664839` printed `typecheck OK (54 files)` and `==> live foundation assertions: 922 (floor 833)` **[read]** at `699f517`; `890 (floor 833)` **[read]** at `a20c831` (job `141596079576`) | Anything about a running app. The harness exercises types and encoding rules in a test executable, not AVPlayer. |
| A macOS product was built and archived | Build job `141616665549` `completed/success`; artifact `release-macOS-2.0.0-22`, id `15344988083`, 23,233,392 bytes **[read]** | That the archive opens, that a window appears, that a stream plays. **There is no macOS launch or smoke job in this pipeline at all** — the Windows legs have one, the macOS leg does not. |
| Version identity | `Version and canonical metadata` job `141616665158` `completed/success` **[read]** | That the copy installed on your Mac is any particular build. |

Device status today: **`Not tested`** for all nine dimensions, and also `Not tested` for the elementary question "does the current build launch on your Mac". Nothing about the Mac app has ever been observed by this team; your installed app has not been touched, rebuilt or replaced.

### 5.2 Android phone (Flutter, `flutter_app/`)

| Proven at job level | Evidence | What it does **not** prove |
|---|---|---|
| A green Android artifact set exists — **at the last fully green CI head** | `a20c831`: build job `141596079644` printed `ok: APK badging contains package: name='com.ccloud.ccloud' versionCode='22' versionName='2.0.0'`, `ok: merged manifest contains @drawable/tv_banner`, `ok: APK badging contains leanback-launchable-activity`, `APK/AAB legal assertions passed: 14 files per package`, `APK/AAB assertions passed.` **[read]**; bundle artifact `release-Android-2.0.0-22`, id `15342339159`, 126,541,959 bytes **[read]**, holding `CCloud-Android-2.0.0-22-*.apk` / `.aab` and `SHA256SUMS-Android.txt` | That the APK installs, launches, decodes HLS, or shows anything. The assertions read AGP's **merged manifest** and the package's legal files — build-time facts. |
| The Flutter suite is green — **at that head only** | `a20c831` CI job `141596079795`: `No issues found! (ran in 12.3s)` and `🎉 285 tests passed, 1 skipped.` **[read]**. The one skip is pre-existing and named in the log: `test/platform_identity_test.dart: this macOS host produces the macOS label through the real path (skipped)` **[read]** | Runtime behaviour on a handset. These are widget/unit tests on a Linux runner. |
| At `699f517` there is **no** Android artifact and **no** Flutter verdict | Build run `46348601572` `completed/failure` **[read]**; `android / Android/TV universal APK + AAB` job `141616665760` failed at step `11 Analyze`, and steps `Build universal release APK`, `Build release App Bundle`, `Assert APK identity…`, `Name and checksum…`, `Upload…` were all `skipped` **[read]**. CI `46348601570` failed the same way (`Flutter analyze and tests` `141616665349`: one `error • Undefined name 'LiveCatalogStateCodec'. … test/playlist_parser_test.dart:335:23`, `1 issue found.`, exit 1) **[read]** | — |

**Consequence for your rows:** every Android-phone row in §3 is `Not tested (blocked: no artifact)` **at the current head**, and becomes runnable at the repaired head once that head's Android artifacts exist. Until then, install from `a20c831` and write that SHA in the row — a phone result obtained on an older head must not be recorded against a newer one.

### 5.3 Android TV (D-pad / Bluetooth remote, same artifact set)

| Proven at job level | Evidence | What it does **not** prove |
|---|---|---|
| The package presents itself as a TV app | Same job `141596079644`: `leanback-launchable-activity` and `banner=` assertions, plus `android:windowSoftInputMode=` present **[read]**; the manifest declares both `LAUNCHER` and `LEANBACK_LAUNCHER` (`flutter_app/android/app/src/main/AndroidManifest.xml:38-45`) | That the H713-class TV, or any TV, shows the banner, launches the leanback activity, or keeps focus where a viewer expects it. |
| Key handling exists in code | `flutter_app/lib/screens/player_screen.dart:903-923` handles `arrowUp`/`arrowDown`/`arrowLeft`/`arrowRight`/`select`/`enter`/`mediaPlayPause` | That any of those keys behaves correctly on a real remote. Nothing on CI presses a key. |

Device status: all nine dimensions **`Not tested`**; the remote-control baseline row (§3.4 #9) is `Not tested` but **runnable today** on an `a20c831` build.

### 5.4 Windows (Flutter + libmpv)

| Proven at job level | Evidence | What it does **not** prove |
|---|---|---|
| **The installer installs and the installed binary runs and shows a window** | `a20c831` job `141597995112` and `699f517` job `141618354195`, both `completed/success`, each printing **[read]**: `Installer under test: … CCloud-Windows-2.0.0-22-setup.exe (… bytes)`, `Add/Remove Programs entry: name=[CCloud 2.0.0 (build 22)] version=[2.0.0] location=[C:\Program Files\CCloud\]`, `Window title: [CCloud]`, `OK: ccloud.exe started, owns a visible window titled CCloud, and stayed alive.`, `OK: setup.exe installed CCloud and the installed binary passed the launch smoke test.`, `Legal files are SHA-256 byte-equal to the canonical repository copies (14 compared)` | That a video plays, that a control responds, that a caption could ever appear. The smoke test asserts **a window title and process liveness**. |
| Other Windows legs | `699f517`: `windows / Windows release build` `141616665737`, `windows / Windows runtime smoke test` `141618354208`, `windows / Windows compatibility package (Skia)` `141618354207` — all `completed/success` **[read]**; artifacts `CCloud-windows-x64` (`15344758899`), `CCloud-windows-x64-setup` (`15344669227`), `CCloud-windows-x64-compat` (`15345582641`), `release-Windows-2.0.0-22` (`15344539757`), and three smoke-evidence bundles **[read]** | Same limit as above. |
| Sizes at build 22 are an observation, never a pin | Setup.exe measured `26647286` bytes at `a20c831` and `26648266` at `699f517` **[read]**; the ledger records `26648045` / `26647551` on two earlier heads **[ledger]** (§58.4, §59.4) | — |
| The Flutter leg at `699f517` | `windows / Dart analyze` job `141616665721` `completed/failure` **[read]** on the same single analyzer error | So at that head the Windows build is proven, but its Dart suite is **not run** — the last Flutter verdict is `a20c831`. |

Your Windows rows therefore start from a real, hosted-proven sentence — *the app installs, registers an Add/Remove Programs entry named `CCloud 2.0.0 (build 22)`, and owns a visible window titled `CCloud`* — while every one of the nine caption dimensions on Windows remains `Not tested`. Keeping those two statements side by side is the point of this section.

### 5.5 webOS H713 (`webos_app/`)

| Proven at job level | Evidence | What it does **not** prove |
|---|---|---|
| The webOS logic suite runs green | `699f517` CI job `141616665293`: `# tests 264`, `# suites 0`, `# pass 264`, `# fail 0`, `# cancelled 0`, `# skipped 0`, `# todo 0` **[read]**; `a20c831` job `141596079400`: `# tests 260 / # pass 260 / # fail 0 / # skipped 0` **[read]** | The thirteen ladder cases in `Tests/webos/live_player_failover.test.js` run against a **fake DOM**: they are strong evidence about `player.js` logic and no evidence at all about a real media element — which is precisely why §4 exists. |
| The IPK builds | `webos / webOS IPK` job `141616665845` `completed/success` **[read]**; artifact `release-webOS-2.0.0-22`, id `15345710356`, 1,416,661 bytes **[read]** | That the H713 installs it, plays a stream, or fires `error` at all. |
| Bundle sanity | CI job `webOS static JS/JSON/service validation` `141616665293` succeeded **[read]**; `rendererCapability` stays `Not Yet Verified` by default in the code (`webos_app/app/js/playlist_parser.js:1053`, `webos_app/app/js/builtin_catalog_adapter.js:147`) — unchanged by this document | Any renderer capability claim. |

---

## 6. How to record a result

### 6.1 Notation set (use exactly these; do not invent new values)

| Value | Use it when |
|---|---|
| `Not tested` | You have not run the step at all. Default everywhere. |
| `Not tested (feature not built yet)` | The behaviour does not exist in code (P-1…P-3, §2). Applies to all 45 caption cells today. |
| `Not tested (blocked: no artifact)` | A build of that head was never produced — the Android rows at `699f517` (§5.2). |
| `Not tested (blocked: owner decision)` | The row cannot be defined until you decide something (§7). |
| `Not tested (no signature observed)` | You ran the step, watched carefully, and saw nothing that distinguishes correct from broken. **This is not a pass.** |
| `Not tested (unobservable on this device)` | The step cannot be judged on that hardware/target at all, with a one-line reason (§4.4). |
| `Pass (observed)` | You watched the expected behaviour happen, at least 3 trials, and can describe what you saw. |
| `Fail (observed)` | You watched a deviation and can describe it without transcribing any address, name or cue text. |
| `Deferred (S0 boundary)` | The item is outside the ratified subtitle base — ASS/SSA, styling, timing offset, advanced RTL polish (§54.2 of the plan; §3 and §2.1). |

### 6.2 Where the results live

- This file (`docs/reports/DEVICE_VALIDATION_MATRIX.md`) is the **definition** of the matrix; it stays frozen. Its rows are never edited to hold an observation.
- Observations go in the dated block in §6.5, one block per session, appended **below** everything above, never merged into the tables. Status documents in this project are append-only: a later correction is a new dated line, not a rewrite of an old one.
- If a row later flips from `Fail` to `Pass`, add a new dated line stating the new SHA and what changed; leave the earlier `Fail` visible.

### 6.3 One rule about the SHA

Write the **full 40-character head SHA of the code you installed** on the same line as the result — never "current", never "latest", never just the version. Also record the artifact name, and for Android the `SHA256SUMS-Android.txt` value from the bundle. If you test an `a20c831` build because the newer head has no APK, the row reads `a20c831`, not `699f517`. A device result recorded against a head you did not install is worse than no result, because it will be trusted.

### 6.4 The three rules that keep this honest

1. **An unobserved signature is never a pass.** If nothing visibly differed, the value is `Not tested (no signature observed)`. This applies hardest to §4, where the app prints nothing about ladder position and no `console.*` call exists in the webOS bundle (`grep` over `webos_app/app/js` returns zero hits **[read]**), so silence is expected and proves nothing.
2. **A green CI row never upgrades a device cell.** §5 is allowed to change only your expectation of what you will see, nothing you record.
3. **Three trials, plus a control.** Any `Pass`/`Fail` on a timing-dependent row needs a comparison run (the §4.3 control), because a single observation of a slow or fast start is not evidence about a skipped attempt.

### 6.5 Per-session results block (copy this; leave blanks blank)

```
Date:                     Session start (UTC):
Dev remote head at start:                     (40 chars, from git ls-remote)
Head actually installed:                      (40 chars — the one that matters)
Artifact + checksum used:
Target:              macOS | Android phone | Android TV | Windows | webOS H713
App's own About shows version/build:          2.0.0 / 22 expected
Input device / remote model (TV rows):
Test content used:             "my own <kind>" only — no URL, host, token, station name, group title or cue text

 1 Track enumeration      result: Not tested              notes:
 2 Embedded playback      result: Not tested              notes:
 3 External SRT/VTT       result: Not tested              notes:
 4 ASS/SSA                result: Not tested              notes:
 5 Persian shaping        result: Not tested              notes:
 6 Arabic shaping         result: Not tested              notes:
 7 RTL / mixed RTL-LTR    result: Not tested              notes:
 8 Timing / sync          result: Not tested              notes:
 9 Remote navigation      result: Not tested              notes:

H713 in-place stale-error probe (webOS only, §4):
  control trials, s to first picture:  1)___ 2)___ 3)___   error card shown?   «کیفیت دیگر» shown?
  test trials,    s to first picture:  1)___ 2)___ 3)___   error card shown?   «کیفیت دیگر» shown?
  verdict: Not tested / Not tested (no signature observed) / Fail (observed)
  unobservable on this device?  yes / no — reason:
```

---

## 7. The owner decisions this matrix cannot answer

These four are **decisions pending, not test gaps and not engineering failures**. No device session in this document can settle any of them, and no row above should be re-labelled to imply one could.

### 7.1 Internal Iran playlist / catalogue sourcing
- **Now:** no new Iran catalogue or source is added by the team. The existing built-in live list stays as it is; the multi-source feature only unions playlists *you* stored (`flutter_app/lib/screens/settings_screen.dart:236-237`, `webos_app/app/js/screens/settings.js:21`).
- **A "yes" additionally requires from you:** the provenance you authorise (who publishes it, under what terms), whether it ships inside the app or is fetched, whether it is on by default, and who is responsible for its continued availability.
- **Blocked either way:** all nine caption rows; §4.

### 7.2 The macOS count-only disclosure string
- **Now:** the Mac side intentionally renders **nothing** — `Sources/Core/LiveMultiSource.swift:43-44` states the design carries "No user-visible string of any kind", and there is no disclosure literal in `Sources` **[read]**. The Flutter/webOS notes (`live_multi_source.dart:89-91`, `live_multi_source.js:60`) do exist; macOS is the deliberate exception.
- **A "yes" additionally requires from you:** approval of the exact Persian copy (it must not be invented by an engineer — the standing instruction is *do not invent final Persian disclosure copy*), the screen it belongs on, and whether it is dismissable or persistent. The content rules are already fixed by §54.5: count-only, Persian digits, cue text never named, zero never rendered.
- **Blocked either way:** nothing else in this matrix; only the macOS disclosure comparison, which stays `Not tested (blocked: owner decision)`.

### 7.3 `automaticFailoverEnabled` as active user-facing behaviour
- **Now:** the field is persisted on all three ports and defaults to true — `flutter_app/lib/core/live_contracts.dart:224`/`:292`/`:328` with `live_catalog_codec.dart:293-315`; `Sources/Core/LiveTVContracts.swift:265`/`:298`/`:316` with `LiveTVCatalogCodec.swift:294-295`; `webos_app/app/js/unified_catalog.js:173` with `playlist_contracts.js:409` — but **no settings screen reads it and no player consults it**. Failover is live behaviour regardless: the Mac advances after a recorded failure (`Sources/Player/PlaybackController.swift:230-242`, note template «منبع … از … در حال امتحان…» at `:239`), and webOS walks its own ladder (`webos_app/app/js/player.js:467-478`).
- **A "yes" additionally requires from you:** a definition of "off" (manual-only switching? per-row choice? a prompt after a failure?), which ports get the control, where it lives next to the existing quality/channel controls, and what happens to a stored `true` if the semantics change.
- **Blocked either way:** the ladder's correctness at each step boundary; §4's stale-`error` question, which is independent of this flag and worth your time now.

### 7.4 External provider / source network probing
- **Now:** not authorised, and nothing in this document asks for it. §54.9 also keeps raw credential-bearing URLs out of persistence, UI, logs, diagnostics and analytics.
- **A "yes" additionally requires from you:** which sources, from which network, how often, and what a probe result may be used for (health only? ordering?) — because a probe result that ever reaches a stored document collides with the unverified-until-evidence rule and with `rendererCapability` (§2 P-5).
- **Blocked either way:** any question of the form "is my stream dead or is the app wrong" that would need third-party traffic. You answer that yourself, with your own content (§4.2: channels A and B only).

---

## 8. The honest reachability verdict

Restating §2 in plain terms, because the distinction decides how you spend your evening: **every caption row in §3 is blocked by code that does not exist yet, not by code that exists and has not been tested.** A device cannot fail a feature that was never wired, and it cannot pass one either.

The evidence, in one breath:

- The Swift app never asks for caption data: `.legible` appears nowhere in `Sources`, and the only media-selection group ever loaded is `.audible` (`Sources/Player/PlaybackController.swift:384`, read at `:395`). There is no selection API to exercise.
- The Flutter app receives a track list from media_kit `1.2.6` (`flutter_app/pubspec.lock`; constraint `^1.1.10` at `flutter_app/pubspec.yaml:19`) and throws the caption half away: `_applyTracks` keeps only `tracks.audio` (`flutter_app/lib/screens/player_screen.dart:256-268`), the only track call anywhere is `setAudioTrack` (`:2023`), and the sheet is titled «انتخاب صدا» (`:2007`). `setSubtitleTrack` is never called.
- The webOS player has no track code at all — no `textTracks`, no caption control; the only `subtitle` words in that bundle are layout sub-labels.
- No port can pick a file: `file_picker` / `file_selector` are absent from `flutter_app/pubspec.yaml`, and `NSOpenPanel` appears nowhere in `Sources`.
- Even the recognition step is not reachable from a user's playlist: the shared parser entry point has zero production call sites on all three ports (`playlist_parser.dart:162` reached only inside its own file; `Sources/Core/LivePlaylistParser.swift:237` uncalled, the Mac live path being the legacy `LiveTVM3U.parse` at `Sources/Core/LiveTVM3UClient.swift:66`; webOS `parsePlaylist` only defined and exported at `playlist_parser.js:1069`), and Round C's new branch counts `#EXT-X-MEDIA` lines while carrying nothing from them, with the count deliberately unpersisted (§59.6).
- The single capability ledger is therefore still empty by definition: `rendererCapability` is `Not Yet Verified` on every source (`webos_app/app/js/playlist_parser.js:1053`, `webos_app/app/js/builtin_catalog_adapter.js:147`), and this document changes nothing about it.

So the only owner-time rows today are:

1. **§4 — the H713 in-place stale-`error` probe.** It is the one question in this whole matrix that a real device can settle and no test on the current architecture can: `switchChannel` (`webos_app/app/js/player.js:289-296`) reassigns `src` on one element under one generation, `beginLadder` (`:467-471`) resets the ladder without a generation bump, `onVideoError` (`:299-301`) only checks `!P`, and the fake-DOM suite already passes 264/264 without ever firing that event.
2. **The §3.x baseline remote-control / navigation rows.** The controls that exist are the harness every future caption menu must be reachable through, so a baseline now is directly reusable later.

One line worth adding for completeness, without expanding the verdict: several of the owner's own §54.8 webOS acceptance items — long-stream memory, multi-hour stability, power-on/resume, teardown, repeated channel switching — concern the player that *does* exist and are therefore runnable on the H713 today. They sit outside §J's nine dimensions, so they are not part of the grid above, but they cost you nothing extra while you are already in front of the set for §4.

Everything else in §3 should be re-visited after Round D (the persisted contract) and Round E (per-port playback) land — and a caption row should be attempted only when the corresponding port actually contains the code that §5 of the mission brief describes.

---

### Appendix A — citations for §5–§8

| Claim | Source |
|---|---|
| Only `.audible` ever loaded; no `.legible` on the Mac side | `Sources/Player/PlaybackController.swift:384`, `:395`; repo grep over `Sources` |
| Mac failover note templates | `Sources/Player/PlaybackController.swift:239`, `:250` |
| Mac multi-source core carries no user-visible string | `Sources/Core/LiveMultiSource.swift:43-44` |
| Mac live M3U entry is legacy | `Sources/Core/LiveTVM3UClient.swift:66` |
| Parser entry points with no production caller | `flutter_app/lib/core/playlist_parser.dart:162`, `:395-396`, `:405-407`; `flutter_app/lib/core/source_registry.dart:40`; `Sources/Core/LivePlaylistParser.swift:237`; `webos_app/app/js/playlist_parser.js:1069` |
| Flutter reads audio tracks only | `flutter_app/lib/screens/player_screen.dart:256-268`, `:470`, `:2007`, `:2023` |
| media_kit resolution | `flutter_app/pubspec.lock` (`1.2.6`), `flutter_app/pubspec.yaml:19` |
| webOS channel switch / ladder / error handler | `webos_app/app/js/player.js:289-296`, `:467-471`, `:299-301`, `:101-104`, `:107-113`, `:489-493`, `:495-501` |
| webOS capability defaults | `webos_app/app/js/playlist_parser.js:1053`, `webos_app/app/js/builtin_catalog_adapter.js:147` |
| Toggle rows and default | `flutter_app/lib/screens/settings_screen.dart:233-241`; `webos_app/app/js/screens/settings.js:21`; `webos_app/app/js/store.js:39` |
| `automaticFailoverEnabled` sites | `flutter_app/lib/core/live_contracts.dart:224`,`:292`,`:328`; `flutter_app/lib/core/live_catalog_codec.dart:293-315`; `Sources/Core/LiveTVContracts.swift:265`,`:298`,`:316`; `Sources/Core/LiveTVCatalogCodec.swift:294-295`; `webos_app/app/js/unified_catalog.js:173`; `webos_app/app/js/playlist_contracts.js:409` |
| Release identity | `version.json` |
| Prior records relied on | plan §54.2 (S0 scope/deferrals), §54.5 (count-only disclosure rules), §54.8 (owner's webOS acceptance list), §54.9 (picker/probing), §54.11(b) (single capability ledger), §59.6–§59.7 (Round C), §60.1 / §60.3 / §60.5 (superseded guard sentence, non-discriminating assertion, "development-accepted and device-open"), §62 (the pushed repair and its hosted result) |

### Appendix B — on-screen strings quoted in this document, byte-for-byte

| String | Where rendered | Source |
|---|---|---|
| «انتخاب صدا» | Flutter audio-track sheet heading — the seam a future caption list sits beside | `flutter_app/lib/screens/player_screen.dart:2007` |
| «منبع قابل پخشی برای این عنوان پیدا نشد» | Flutter player, nothing playable | `flutter_app/lib/screens/player_screen.dart:276` |
| «منبع … از … در حال امتحان…» / «در حال ازسرگیری پخش…» | macOS failover / in-place reload notes (Persian digits) | `Sources/Player/PlaybackController.swift:239`, `:250` |
| «پخش این منبع ممکن نشد» / «ممکن است کدک پشتیبانی نشود یا منبع در دسترس نباشد.» | webOS failure card | `webos_app/app/js/player.js:304-305` |
| «تلاش دوباره» / «کیفیت دیگر» / «بازگشت» | webOS failure-card buttons; «کیفیت دیگر» appears only while the ladder has steps left | `webos_app/app/js/player.js:307-309` (driver at `:303`) |
| «شبکه‌ها» / «انتخاب شبکه» / «گزینه‌ای موجود نیست» | webOS channel button and menu | `webos_app/app/js/player.js:76`, `:251-252` |
| «فهرست چندمنبعی شبکه‌های زنده» | multi-source settings row title, identical on Flutter and webOS | `flutter_app/lib/screens/settings_screen.dart:235`; `webos_app/app/js/screens/settings.js:21` |
| «زنده» | webOS live-badge text written by the duration listener | `webos_app/app/js/player.js:92` |
| «۰:۰۰» | webOS player template duration seed | `webos_app/app/js/player.js:42` |

No address, host, query key, token, channel name, group-title or cue-derived text appears anywhere in this document. No `rendererCapability`, `EXPECTED_FILES`, `MIN_ASSERTIONS`, ceiling `LEDGER` or floor value was raised, lowered or edited by this page.


---

## 9. Dated citation addendum (2026-11-30, added by the engineering side after independent review)

Nothing above this line was edited. The rows stay exactly as they were written, including the four citations corrected
here, because this page is a decision-and-evidence record: a later reader has to be able to see what was believed when it
was written. The originals were written against an earlier reading of the same files; the sites below are the ones that
hold at the head named at the end of this section, each re-read rather than copied.

| Cited above as | Actual site at this head | What sits at the wrong line |
|---|---|---|
| `flutter_app/lib/screens/player_screen.dart:2007` for «انتخاب صدا» (twice: §3.3 row 1, and §8) | `flutter_app/lib/screens/player_screen.dart:2006` | `:2007` is the `style: TextStyle(` argument line of the same `Text` widget |
| `Sources/Player/PlaybackController.swift:239` for the failover note template (§7.3, Appendix A, Appendix B) | `Sources/Player/PlaybackController.swift:238` | `:239` is the `: nil` continuation of the ternary; the `:250` reference alongside it is correct and unchanged |
| `webos_app/app/js/player.js:251-252` for «شبکه‌ها» / «انتخاب شبکه» / «گزینه‌ای موجود نیست» (Appendix B) | «انتخاب شبکه» is at `webos_app/app/js/player.js:253`; «گزینه‌ای موجود نیست» is at `:252`; «شبکه‌ها» at `:76` is correct | `:251` is a closing brace, so the quoted range covers only the empty-options toast and never reaches the menu title |
| `webos_app/app/js/playlist_parser.js:1069` for "`parsePlaylist` only defined and exported" (§2 P-2, §8, Appendix A) | definition `webos_app/app/js/playlist_parser.js:738`, exported key `:1091` | `:1069` is the `CC.playlistParser = {` export object itself, not the function |

**The conclusion those rows carry is untouched.** The shared parser still has **zero production call sites** on all three
ports — the correction moves the citation, not the finding, and `masterVariants` still appears nowhere in the repository.

**Historical rows superseded.** §1's "no Android APK or AAB artifact exists for `699f517`" and "install `a20c831` instead"
(and the same wording in §3.3 row 1, §5.2 and §6.3) are **historical rows about `699f517`**, superseded from `66e2649`
onward by §1.1. Concretely for scheduling: `ffe9615` was installable with `release-Android-2.0.0-22` id `15347636550`, and
the newest hosted-green head at the time of this addendum is `3289497` with `release-Android-2.0.0-22` id `15348029541`
(Android artifact set also holding `release-macOS-2.0.0-22` `15348537424`, `release-webOS-2.0.0-22` `15347977444`,
`release-Windows-2.0.0-22` `15347574296` and `CCloud-windows-x64-setup` `15347853449`). Either head gives you a real
APK/AAB; the 40-character head you actually installed is still what goes in the row, and a result obtained on one of them
must not be recorded against the other.

**What this section does not do.** Every one of the 45 cells in §3.1 stays `Not tested`. No capability claim, no
`rendererCapability` change, no device observation, and no identifying text — no address, host, query key, token, channel
name, group-title or cue-derived text — appears in this addendum.

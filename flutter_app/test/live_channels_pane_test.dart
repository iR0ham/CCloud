import 'dart:convert';
import 'dart:io';

import 'package:ccloud/core/downloads_store.dart';
import 'package:ccloud/core/live_catalog_store.dart';
import 'package:ccloud/core/live_contracts.dart';
import 'package:ccloud/core/live_multi_source.dart';
import 'package:ccloud/core/models.dart' show LiveTvChannel, LiveTvCountry;
import 'package:ccloud/core/stores.dart';
import 'package:ccloud/screens/live_screen.dart';
import 'package:ccloud/ui/theme.dart';
import 'package:ccloud/ui/widgets.dart' show ErrorView;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Task B4-3 slice S2-R: the repository's first `testWidgets`. Everything in `test/` before this file ran in the
// Dart VM against plain functions, which is why `docs/reports/PENDING_WORK_COMPLETION_PLAN.md` §26.5 could only
// say that the multi-source read-through is analyzer-verified as a *screen* behaviour. These tests mount the live
// channels pane and ask what a user would see.
//
// What is deliberately not re-tested here: what a join produces for a given document. That is `live_source_composer_test.dart`
// (pure function, shared fixture) and `live_multi_source_test.dart` (the wrapper's four verdicts). This file owns the
// one thing neither can see — whether the pane renders the disclosure sentence, and whether it renders it *when no
// list is on screen* — plus the fact that a composed row reaches the visible list rather than stopping in the model.
//
// Two seams make a network-free mount possible, and both are inert in production:
//
//  * `LiveChannelsScreen.channelsLoader` (`live_screen.dart`) replaces `LiveCatalog.instance.channels` for the test
//    only. The row list is test-owned so a pane test cannot depend on the IPTV upstream, on `BackendConfig`, or on
//    the playlist TTL caches — and the *error* half of case 3 needs a load that fails on demand, which no real
//    endpoint can be asked for deterministically.
//  * the flag itself moves through `AppSettings.setLiveMultiSource`, the call the settings row's `onChanged` is
//    wired to (`settings_screen.dart:240`), so the listener path `live_screen.dart:287-291` is exercised rather than
//    bypassed. That is a shared *mechanism*, not a test of the row: nothing in this file mounts `SettingsScreen`,
//    so a row that stopped calling the setter would stay green here. The row's own pin is
//    `test/settings_screen_flag_test.dart` (task #68, F1), which mounts the screen and taps the tile.
//
// The stored catalog is *not* injected: it is written through the real `LiveCatalogStore` under the real key, so the
// corrupt case is the real codec refusing real bytes, and `live_screen.dart:360`'s `LiveCatalogStore(services.prefs)`
// construction is the production one.
//
// Falsifiability, per case (each pin names the change that would redden it; the §31 cases below were *observed*
// RED at the pre-flip head and GREEN after it, and the earlier ones stay a documented mutation list because they
// were written against an already-passing implementation — recorded with the same list in plan §28.2):
//
//  * case 1 goes red if `absent` starts looking like a degradation to the user (a disclosure on an inert first-run
//    device), if the pane stops reading the flag at all, or if a read-through ever swaps the list for an error view;
//  * case 2 goes red if the corrupt verdict loses its disclosure, if a disclosure appears more than once, or if a
//    degradation starts hiding rows — it asserts the built rows are still on screen and the joined-only row is not;
//  * case 3 is the F-a regression and goes red if `_applyMultiSource` sets `_liveSourceNote` while `_error` is set,
//    i.e. the pane again tells the user "today's list is shown" while it is showing an error view;
//  * case 4 goes red if a composed row stops reaching the visible list (the join becoming model-only), and it is
//    what makes cases 1 and 2 non-vacuous: the same pane, the same loader, a document that changes the screen.
//
// Everything runs in the Dart VM against the plugin's in-memory store; no emulator, simulator, TV or device is
// involved, so layout on a real screen and real storage failure modes stay unverified, as recorded in `EXECUTION_LOG.md`.
const String _fixturePath = '../Tests/fixtures/live-composer/composer_cases.json';

Map<String, Object?> _object(Object? value) => value! as Map<String, Object?>;

List<Object?> _list(Object? value) => value! as List<Object?>;

List<String> _strings(Object? value) =>
    <String>[for (final Object? item in value! as List<Object?>) item! as String];

final Map<String, Object?> _fixture =
    jsonDecode(File(_fixturePath).readAsStringSync(encoding: utf8))
        as Map<String, Object?>;

Map<String, Object?> _case(String id) => _object(
  _list(_fixture['cases']).firstWhere(
    (Object? value) => _object(value)['id'] == id,
  ),
);

/// Today's built-in rows, from the same fixture group the composer and wrapper suites join.
List<LiveTvChannel> _builtRows() {
  final List<LiveTvChannel> out = <LiveTvChannel>[];
  for (final Object? rowJson in _list(_object(_fixture['rows'])['builtIn'])) {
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
  return out;
}

/// The document `test/live_multi_source_test.dart:205` proves changes the list, and the row it mints — read from the
/// fixture rather than hardcoded, so this file cannot drift into asserting a name the fixture no longer produces.
LiveCatalogState _storedState() =>
    LiveCatalogMigration.migrate(jsonEncode(_case('user-only-row')['document']));

String _mintedRowName() =>
    _object(_list(_object(_case('user-only-row')['document'])['members']).first)['displayName']!
        as String;

/// The name of the member whose only address the composer refuses (`sole-credential-url`), so the F-b
/// assertions below read the fixture rather than hardcoding a name twice.
String _withheldRowName() =>
    _object(_list(_object(_case('sole-credential-url')['document'])['members']).first)['displayName']!
        as String;

const LiveTvCountry _iran = LiveTvCountry(
  code: 'IR',
  englishName: 'Iran',
  channelCount: 3,
);

/// The pane's row source, with a switch that makes the *next* load fail.
class _PaneLoader {
  _PaneLoader(this.rows);

  final List<LiveTvChannel> rows;
  Object? failure;
  int calls = 0;

  Future<List<LiveTvChannel>> call({bool force = false}) async {
    calls += 1;
    final Object? error = failure;
    if (error != null) throw error;
    return rows;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;

  setUpAll(() async {
    // One `AppServices` for the file, because `AppServices.instance` is a `late final` static and a second
    // assignment would throw. Per-test isolation is done in `setUp` by mutating that same storage world, which is
    // also what makes the corrupt case a write of real bytes rather than a stand-in.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    AppServices.init(prefs, downloads: DownloadsStore.degraded());
  });

  setUp(() async {
    await prefs.remove(LiveCatalogStore.storageKey);
    await AppServices.instance.settings.setLiveMultiSource(false);
  });

  Future<void> mount(WidgetTester tester, _PaneLoader loader) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: LiveChannelsScreen(
          country: _iran,
          channelsLoader: loader.call,
        ),
      ),
    );
    // Two pumps, never `pumpAndSettle`: the first frame holds `LoadingView`'s indeterminate progress indicator,
    // whose repeating ticker means settle would run until the ten-minute timeout.
    await tester.pump();
    await tester.pump();
  }

  group('the live channels pane and ccloud.liveMultiSource', () {
    testWidgets('flag on with nothing stored keeps the built list and shows no disclosure',
        (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      await AppServices.instance.settings.setLiveMultiSource(true);
      await mount(tester, loader);

      expect(find.byType(ErrorView), findsNothing,
          reason: 'a read-through may never replace the list (D3)');
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget,
            reason: 'the user keeps every row they already had: ${row.name}');
      }
      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason: 'an inert first-run device is not a failure to report (§26.4)');
      expect(find.text(_mintedRowName()), findsNothing,
          reason: 'with no document there is nothing to join in');
      expect(loader.calls, 1, reason: 'mounting the pane loads once');
    });

    testWidgets('unreadable bytes fall back to the built list with one disclosure line',
        (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      await mount(tester, loader);
      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason: 'the flag is off, so nothing is disclosed');

      // Real bytes under the real key: the codec, not a stub, decides this document is unreadable.
      await prefs.setString(LiveCatalogStore.storageKey, '{oops');
      await AppServices.instance.settings.setLiveMultiSource(true);
      await tester.pump();

      expect(find.text(liveMultiSourceUnavailableMessage), findsOneWidget,
          reason: 'a catalog that could not take part is disclosed, once');
      expect(find.byType(ErrorView), findsNothing,
          reason: 'a disclosure costs a line of text, never the list');
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget);
      }
      expect(find.text(_mintedRowName()), findsNothing,
          reason: 'the fallback is the built list, not a partially joined one');
      expect(prefs.getString(LiveCatalogStore.storageKey), '{oops',
          reason: 'rule 2: an unreadable document is reported, not cleared');
    });

    testWidgets('F-a: a failing reload may not leave a disclosure on screen above an error view',
        (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      await mount(tester, loader);
      expect(find.byType(ErrorView), findsNothing);

      // The trigger, in the order the reviewer reproduced it: a good load fills `_built`, a later forced reload
      // fails and shows `ErrorView`, then the user flips the toggle.
      loader.failure = StateError('the stream ended mid-load');
      await tester.tap(find.byTooltip('دریافت دوبارهٔ فهرست شبکه‌ها'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(ErrorView), findsOneWidget,
          reason: 'the pane is showing an error, not a list');

      await prefs.setString(LiveCatalogStore.storageKey, '{oops');
      await AppServices.instance.settings.setLiveMultiSource(true);
      await tester.pump();

      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason:
              'no list is rendered, so "today\'s list is shown" would be an untrue sentence');
      expect(find.byType(ErrorView), findsOneWidget,
          reason: 'the fix suppresses a sentence, it does not re-render or reload anything');
      expect(loader.calls, 2, reason: 'toggling the flag costs no extra load');
    });

    testWidgets('a stored row the network list lacks appears in the visible list',
        (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      final LiveCatalogStoreOutcome seeded = await LiveCatalogStore(prefs)
          .save(_storedState());
      expect(seeded.status, LiveCatalogStoreStatus.saved,
          reason: 'the join below reads what a device would really have stored');

      await AppServices.instance.settings.setLiveMultiSource(true);
      await mount(tester, loader);

      expect(find.text(_mintedRowName()), findsOneWidget,
          reason: 'the composed row reaches the screen, not just the model');
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget,
            reason: 'joining adds a row, it never removes one the user had');
      }
      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason: 'a join that worked owes the user no apology');
    });
  });

  group('the persisted flag reaches the pane (the §28.5 wiring gap)', () {
    // §28.5 measured that hardcoding `enabled: true` at `live_screen.dart:358` fails zero of the suite's
    // tests, because every case until now flipped the flag *before* asking what the pane shows. These two
    // cases pin the wiring, not the default: the same pane, the same document, the only variable is the flag's
    // persisted value read through `AppSettings`. Neither asserts what the flag defaults to, which is why both
    // survived the §31 default flip untouched — the default is owned by the construction group at the end.
    testWidgets('with the flag off, a stored row stays out of the visible list', (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      final LiveCatalogStoreOutcome seeded = await LiveCatalogStore(prefs)
          .save(_storedState());
      expect(seeded.status, LiveCatalogStoreStatus.saved,
          reason: 'setup: the document a device would really have stored');

      // The setUp block set the flag false through the real setter, which is what a user's persisted
      // «خاموش» state reads back as on the next mount.
      await mount(tester, loader);
      expect(find.text(_mintedRowName()), findsNothing,
          reason: 'off is off: a stored document may not join while the user said no');
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget,
            reason: 'the built list is exactly what off shows');
      }

      await AppServices.instance.settings.setLiveMultiSource(true);
      await tester.pump();
      await tester.pump();
      expect(find.text(_mintedRowName()), findsOneWidget,
          reason: 'the same pane with the flag on: the screens differ, which makes the first half non-vacuous');
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget);
      }
    });

    testWidgets('with the flag off, unreadable bytes disclose nothing even before mount',
        (WidgetTester tester) async {
      // The gate's order matters, so the corrupt bytes are planted *before* the pane exists: if
      // `readLiveMultiSource` stopped checking the flag first (`live_multi_source.dart:149`), this mount would
      // read storage, see `corrupt`, and put the degraded sentence on a pane whose user never asked for the
      // feature — which is exactly what this case exists to redden.
      final _PaneLoader loader = _PaneLoader(_builtRows());
      await prefs.setString(LiveCatalogStore.storageKey, '{oops');

      await mount(tester, loader);

      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason: 'an off flag means the stored catalog is not even opened, corrupt or not');
      expect(find.byType(ErrorView), findsNothing);
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget);
      }
      expect(prefs.getString(LiveCatalogStore.storageKey), '{oops',
          reason: 'and an off read-through leaves the bytes exactly where they were');
    });
  });

  group('F-b: the withheld-address count reaches the pane', () {
    testWidgets('a sole credential-bearing channel is disclosed as a count only',
        (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      final LiveCatalogStoreOutcome seeded = await LiveCatalogStore(prefs).save(
        LiveCatalogMigration.migrate(
          jsonEncode(_case('sole-credential-url')['document']),
        ),
      );
      expect(seeded.status, LiveCatalogStoreStatus.saved,
          reason: 'setup: the codec keeps the member and the record; the refusal happens at compose time');

      await AppServices.instance.settings.setLiveMultiSource(true);
      await mount(tester, loader);

      expect(find.text(liveMultiSourceCredentialNote(1)), findsOneWidget,
          reason: 'the pane says how many stored addresses were withheld, in the fixed sentence, once — the '
              'sentence itself is frozen byte-for-byte in `live_multi_source_test.dart`, so this case pins that '
              'the wrapper\'s line reaches the screen rather than the words it uses');
      expect(find.textContaining('SECRETVALUE'), findsNothing,
          reason: 'the credential itself never reaches the screen');
      expect(find.textContaining('token'), findsNothing,
          reason: 'and neither does the query-key name');
      expect(find.text(_withheldRowName()), findsNothing,
          reason: 'the withheld channel is not on the pane under its own name either');
      for (final LiveTvChannel row in loader.rows) {
        expect(find.text(row.name), findsOneWidget,
            reason: 'the disclosure costs a line, never a built row');
      }
      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason: 'a join that worked is not a degradation, even when it withheld a channel');
      expect(find.byType(ErrorView), findsNothing);
    });

    testWidgets(
        'F-a gate for the count: a failing reload may not leave the withheld-address line above an error view',
        (WidgetTester tester) async {
      final _PaneLoader loader = _PaneLoader(_builtRows());
      await mount(tester, loader);
      expect(find.byType(ErrorView), findsNothing);

      // The trigger order is copied from the F-a case above rather than reinvented, because a case that
      // reaches the guard by a route the screen never takes would prove nothing: a good load fills `_built`,
      // a forced reload then fails so the pane is rendering `ErrorView`, and only after that does the flag
      // move. One deviation is deliberate — the F-a case plants corrupt bytes here, and this case plants a
      // document that *decodes*, because the thing under test is the count line, not the degradation line.
      loader.failure = StateError('the stream ended mid-load');
      await tester.tap(find.byTooltip('دریافت دوبارهٔ فهرست شبکه‌ها'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(ErrorView), findsOneWidget,
          reason: 'the pane is showing an error, not a list');

      final LiveCatalogStoreOutcome seeded = await LiveCatalogStore(prefs).save(
        LiveCatalogMigration.migrate(
          jsonEncode(_case('sole-credential-url')['document']),
        ),
      );
      expect(seeded.status, LiveCatalogStoreStatus.saved,
          reason:
              'setup: the document has to decode, or there is no count for the guard to withhold and the case is vacuous');

      // The premise, taken at the model layer so the screen assertion below cannot be vacuous: in this exact
      // state (`built` from the last good load, one credential-only address stored, flag on) the view really
      // does produce a count line. If this ever answers null, the assertion after it is decoration and this
      // case has to be rewritten rather than left green.
      final LiveMultiSourceView view = readLiveMultiSource(
        countryCode: _iran.code,
        enabled: true,
        built: loader.rows,
        store: LiveCatalogStore(prefs),
      );
      expect(view.credentialNote, isNotNull,
          reason: 'premise: the count line exists here, so only the `_error` gate can keep it off the pane');
      expect(view.message, isNull,
          reason: 'premise: the join worked, so the degradation line is not what this case is about');

      await AppServices.instance.settings.setLiveMultiSource(true);
      await tester.pump();

      expect(find.text(liveMultiSourceCredentialNote(1)), findsNothing,
          reason:
              'the withheld-address sentence names a list the user is not being shown, so it stays off screen while '
              '_error is set; dropping the `_error == null` guard on `_credentialNote` in `_applyMultiSource` reddens '
              'exactly this line (task #64 falsification, plan §36)');
      expect(find.text(liveMultiSourceUnavailableMessage), findsNothing,
          reason: 'and the degradation line stays off too: an error view is not a fallback list, so the pane claims neither');
      expect(find.byType(ErrorView), findsOneWidget,
          reason: 'the guard suppresses a sentence, it does not re-render or reload anything');
      expect(loader.calls, 2, reason: 'toggling the flag costs no extra load');
    });
  });

  // Kept last on purpose (along with the group after it): `SharedPreferences.setMockInitialValues` swaps the mock
  // storage world, and the widget groups above share one `prefs` instance captured in `setUpAll`. Nothing here
  // may run before them.
  group('the persisted key reaches AppSettings at construction', () {
    // The one leg of the flag's chain no pane case can reach: `AppServices.init` runs once per process, so the
    // widget tests exercise the setter, while this pair pins the constructor read (`stores.dart:34`) that a
    // real device performs at startup. The default became a decided value, so it gets its own case below; the
    // pane's read of that field is pinned by the wiring group above, and those two together cover the whole
    // startup chain without any case needing to re-initialise `AppServices`.
    test('a stored true is read back as true', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ccloud.liveMultiSource': true,
      });
      final SharedPreferences fresh = await SharedPreferences.getInstance();
      expect(AppSettings(fresh).liveMultiSource, isTrue,
          reason: 'the persisted value, not an in-memory leftover, decides the flag');
    });

    test('a stored false is read back as false', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ccloud.liveMultiSource': false,
      });
      final SharedPreferences fresh = await SharedPreferences.getInstance();
      expect(AppSettings(fresh).liveMultiSource, isFalse);
    });

    test('a device that never touched the setting reads the flag as on', () async {
      // The owner's ruling, pinned at the one line that implements it (`stores.dart:34`). The key is absent
      // until the user acts, so this fallback IS the default every fresh install gets. Reverting it to
      // `?? false` reddens this case and no other, which is what turns "on by default" from a comment into a
      // tested property.
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences fresh = await SharedPreferences.getInstance();
      expect(fresh.containsKey('ccloud.liveMultiSource'), isFalse,
          reason: 'a fresh device wrote nothing, so the fallback alone decides the behaviour');
      expect(AppSettings(fresh).liveMultiSource, isTrue,
          reason: 'multi-source is on by default and remains user-disableable');
    });

    test('reset() restores the flag to the shipped default and persists it', () async {
      // «بازنشانی تنظیمات» promises defaults. If `reset()` still wrote `false` after the flip, the app would
      // claim it restored defaults while leaving the user on a value the app never defaults to — and the next
      // launch would disagree with this one, because the setter persists.
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ccloud.liveMultiSource': false,
      });
      final SharedPreferences fresh = await SharedPreferences.getInstance();
      final AppSettings settings = AppSettings(fresh);
      expect(settings.liveMultiSource, isFalse, reason: 'the user did disable it');

      await settings.reset();

      expect(settings.liveMultiSource, isTrue,
          reason: 'restoring defaults means the shipped default, not the inverse of the user choice');
      expect(fresh.getBool('ccloud.liveMultiSource'), isTrue,
          reason: 'and the next launch must agree with this one');
    });
  });

  group('disabling the flag removes nothing', () {
    // Mission §3: "Disabling must not delete playlists, channels, sources or preferences." Snapshotting every
    // key rather than a chosen few means a future preference added to `AppSettings` is covered by this case
    // without editing it, and a toggle that started clearing data would have to clear one of these keys to
    // fail here.
    test('turning the flag off changes only the flag', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ccloud.liveMultiSource': true,
        'ccloud.appearance': 'light',
        'ccloud.favorites': <String>['{"id":"irib1"}'],
        'ccloud.history': <String>['{"id":"irib1","episodes":[]}'],
        LiveCatalogStore.storageKey: '{"schemaVersion":1,"playlists":[],"members":[]}',
      });
      final SharedPreferences fresh = await SharedPreferences.getInstance();
      final AppSettings settings = AppSettings(fresh);
      final Map<String, Object?> before = <String, Object?>{
        for (final String key in fresh.getKeys()) key: fresh.get(key),
      };
      expect(before.containsKey(LiveCatalogStore.storageKey), isTrue,
          reason: 'the device really does hold a stored catalog before the toggle');

      await settings.setLiveMultiSource(false);

      final Map<String, Object?> after = <String, Object?>{
        for (final String key in fresh.getKeys()) key: fresh.get(key),
      };
      expect(after.keys.toSet(), before.keys.toSet(),
          reason: 'no key disappears when the flag goes off');
      for (final String key in before.keys) {
        if (key == 'ccloud.liveMultiSource') continue;
        expect(after[key], before[key], reason: '$key survives the toggle untouched');
      }
      expect(after['ccloud.liveMultiSource'], isFalse,
          reason: 'the flag is the only thing that changed');

      await settings.setLiveMultiSource(true);
      final SharedPreferences relaunched = await SharedPreferences.getInstance();
      expect(AppSettings(relaunched).liveMultiSource, isTrue,
          reason: 're-enabling needs no re-import: the stored document is still there to join');
      expect(relaunched.getString(LiveCatalogStore.storageKey),
          before[LiveCatalogStore.storageKey],
          reason: 'and it is still the same bytes');
    });
  });
}

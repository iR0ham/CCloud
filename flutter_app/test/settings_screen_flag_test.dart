// Task #68 (F1): the second `testWidgets` file in this repository, and the first one that touches the settings
// screen. It exists because `docs/reports/PENDING_WORK_COMPLETION_PLAN.md` §37 could only claim the Flutter
// multi-source flag was observed at two of its three mutation points: `test/live_channels_pane_test.dart` reddens
// when the pane hardcodes the gate, and it reddens when the storage key is renamed, because that suite reads and
// writes real `SharedPreferences` bytes. The third mutation — severing the settings row from `AppSettings`, by
// dropping `onChanged` or by hardcoding `value` — was invisible: `git grep -ln pumpWidget bfbaf4f -- flutter_app/test`
// answered one file, the live pane, which never mounts `SettingsScreen`. So the row's wiring had no test, and a
// switch that renders and does nothing is exactly the failure a UI feature produces.
//
// These two cases mount the real screen and tap the real row. Nothing here substitutes the setter: the tap lands on
// the same `SwitchListTile` a viewer sees, so `onChanged` has to be the function that moves the flag, and after the
// tap the suite asks three different layers the same question — the in-memory `AppSettings`, the bytes under
// `ccloud.liveMultiSource`, and a freshly constructed `AppSettings(prefs)` that reads storage the way a relaunch
// does. All three are needed because each layer can be broken on its own: a row that only writes memory leaves the
// flag true after a restart, and a row that writes storage without notifying leaves the screen showing the old
// value until the next rebuild.
//
// The direction split is not decoration. The on-to-off case catches a row that stopped calling the setter at all
// (`onChanged: null`, or a handler that forgets the flag). The off-to-on case additionally catches the subtler
// severing, a hardcoded `value: true`: from a known-off start, that tile still shows on and still hands `false` to
// `onChanged`, so it is the only one of the two that can tell «the row reads the state» from «the row is stuck
// on». `setUp` therefore moves the flag through the real setter rather than writing the preference key directly —
// writing the key would test the constructor instead of the row, and the constructor is already pinned by the two
// default cases in `test/live_channels_pane_test.dart`.
//
// Why `SettingsScreen` mounts at all, stated because it is more machinery than a two-line assertion would need:
// the bug this file guards is a wiring bug inside that screen's build method, and no test of `AppSettings` can see
// it. `initState` calls `Catalogue.genres()`, whose request is refused by `flutter_test`'s network override before
// the retry pass can schedule its 350 ms delay, so the screen settles in two pumps and no timer outlives the case.
// `pumpAndSettle` is still avoided — the same rule `test/live_channels_pane_test.dart:157` records for the live
// pane, and a screen whose progress indicators are conditional is not a licence to depend on that.
//
// The `Scaffold` in the mount is not scaffolding for the test's convenience. `settings_screen.dart:148` builds a
// `Slider` whose ancestor chain is `ListView` / `Container` / `_Section`, so the screen needs a `Material` widget
// from whoever hosts it; mounting it bare throws «No Material widget found» on the first frame. Production always
// supplies one — `ui/shell.dart:356` and `ui/shell.dart:386` each put the tab body inside a `Scaffold` — so the
// harness reproduces the host rather than the bare screen, which is also the shape the row's own tap geometry has
// on a device.
//
// The price of that host is one narrow drain, spelled out below rather than left in a helper: with a `Material`
// ancestor present, `ListTile`'s own debug check reports «ListTile background color or ink splashes may be
// invisible» for every row inside a `_Section` card, because `settings_screen.dart` wraps those rows in a
// `Container` that has a background colour and the ink is painted on the `Scaffold`'s `Material` underneath it
// (`list_tile.dart:_findIntermediateWidget` stops at the first `Material` and reports the coloured widget it
// found before it). The report is about ripple painting, not about this flag, and it exists in the shipped app
// whenever the settings tab is opened in a debug build; fixing it is a production layout change this slice may not
// make. So the filter drops that one message by its exact text and forwards every other error to the binding —
// which means a Flutter that renames the message turns these cases red instead of quietly hiding something new,
// and the layout defect stays a reported finding rather than a silenced one.

import 'package:ccloud/core/downloads_store.dart';
import 'package:ccloud/core/stores.dart';
import 'package:ccloud/screens/settings_screen.dart';
import 'package:ccloud/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The row's title, the same literal `settings_screen.dart` paints. Matching on the text rather than an index is
/// what makes these cases survive an unrelated card being inserted above the live section.
const String _multiSourceTitle = 'فهرست چندمنبعی شبکه‌های زنده';

/// The storage key `AppSettings` reads at `stores.dart:34` — spelled out here on purpose. A rename on one side only
/// is one of the two mutations this file exists to catch, and an assertion that asked the production class for its
/// own constant could not see it.
const String _prefsKey = 'ccloud.liveMultiSource';

/// The exact summary `ListTile` reports when a coloured ancestor sits between it and the nearest `Material`; see
/// the header. Matched on text, not skipped wholesale, so no other framework error can pass through this filter.
const String _inkVisibilityReport =
    'ListTile background color or ink splashes may be invisible.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;

  setUpAll(() async {
    // One `AppServices` per file, as in the live-pane suite: `AppServices.instance` is a `late final` static, so a
    // second `init` would throw. Per-test isolation happens in `setUp`, which moves the flag on that same object.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    AppServices.init(prefs, downloads: DownloadsStore.degraded());
  });

  /// Mount the screen the way `ui/shell.dart` hosts it and bring the row on screen. `SettingsScreen` builds one
  /// lazily-rendering `ListView`, so the row is revealed through `ensureVisible` instead of assumed present: a
  /// `Finder` on an unbuilt child of a lazy list fails for the wrong reason, and a case that fails because of
  /// layout would read as a regression in the wiring.
  Future<void> mountWithRow(WidgetTester tester) async {
    // Installed here, inside the test body rather than in `setUp`: the binding puts its own error handler in place
    // when the test zone starts, and a value assigned from outside that zone is shadowed by it. `addTearDown`
    // hands the handler back, so nothing about this filter outlives the case that installed it.
    final void Function(FlutterErrorDetails details)? previousHandler = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception.toString().contains(_inkVisibilityReport)) return;
      previousHandler?.call(details);
    };
    addTearDown(() => FlutterError.onError = previousHandler);
    // A tall surface, because the live card sits well below the fold on the default 800x600 test window and
    // `tap()` aims at the tile's centre: after a scroll that leaves only the top of a tall `SwitchListTile` on
    // screen, that centre is still off-screen and the tap silently misses. Nothing about the row's behaviour
    // depends on the window height, so the harness gives the list room rather than fighting the scrollable.
    tester.view.physicalSize = const Size(1440, 2560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: SettingsScreen()),
      ),
    );
    await tester.pump();
    await tester.pump();
    final Finder row = find.widgetWithText(SwitchListTile, _multiSourceTitle);
    await tester.ensureVisible(row);
    await tester.pump();
    expect(row, findsOneWidget, reason: 'the multi-source row must be reachable and unique');
  }

  /// Drive one tap and let the asynchronous setter finish. `setLiveMultiSource` notifies before it awaits the
  /// write, so one pump rebuilds the screen and the preference is already committed by the time this returns.
  Future<void> tapRow(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(SwitchListTile, _multiSourceTitle));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('tapping the settings row off clears the flag, the stored bytes and a relaunched read',
      (WidgetTester tester) async {
    await AppServices.instance.settings.setLiveMultiSource(true);
    expect(prefs.getBool(_prefsKey), isTrue, reason: 'the case starts from a stored on');

    await mountWithRow(tester);
    expect(
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, _multiSourceTitle)).value,
      isTrue,
      reason: 'the row renders the stored on, so it reads AppSettings rather than a literal',
    );

    await tapRow(tester);

    expect(AppServices.instance.settings.liveMultiSource, isFalse);
    expect(prefs.getBool(_prefsKey), isFalse, reason: 'the tap has to reach storage, not just memory');
    expect(
      AppSettings(prefs).liveMultiSource,
      isFalse,
      reason: 'a relaunch reads the value the row wrote',
    );
    expect(
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, _multiSourceTitle)).value,
      isFalse,
      reason: 'the screen updates in the same session, without a rebuild from storage',
    );
  });

  testWidgets('tapping the settings row on sets the flag, the stored bytes and a relaunched read',
      (WidgetTester tester) async {
    // Known-off, against the §31 default-on: the constructor's default is `true`, so only the setter establishes
    // this start. From here the hardcoded-`value` mutation cannot produce an on result, which is what makes this
    // the case that distinguishes a live row from a decorative one.
    await AppServices.instance.settings.setLiveMultiSource(false);
    expect(prefs.getBool(_prefsKey), isFalse, reason: 'the case starts from a stored off');

    await mountWithRow(tester);
    expect(
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, _multiSourceTitle)).value,
      isFalse,
      reason: 'the row renders the stored off rather than the §31 default',
    );

    await tapRow(tester);

    expect(AppServices.instance.settings.liveMultiSource, isTrue);
    expect(prefs.getBool(_prefsKey), isTrue);
    expect(AppSettings(prefs).liveMultiSource, isTrue);
    expect(
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, _multiSourceTitle)).value,
      isTrue,
    );
  });
}

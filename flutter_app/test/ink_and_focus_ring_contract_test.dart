// Task #72: the ink and focus-ring contracts get assertions, and production gets nothing.
//
// Why this file exists at all is §39 of this repository's pending-work plan. Task #70 repaired one card
// (`settings_screen.dart:_Section`, now a `Material` whose `return` is at `settings_screen.dart:761`) and deleted the
// test-side `FlutterError.onError` filter that task #68 had installed to survive that card's reports. The repair is
// pinned by `test/settings_screen_flag_test.dart`, which now mounts the real screen with no suppression. What nothing
// pinned - and what §39.4 and §39.5 therefore recorded as *reasoning* rather than as evidence - is the two contracts
// this round was told to turn into tests without touching a line of `lib`:
//
//   1. the framework's own ink-visibility report still fires in this SDK, so a silent `SettingsScreen` means "there
//      is no intermediate fill" and not "the assert disappeared upstream";
//   2. the exact set of `AppFocusable` tiles whose child paints over the focus ring, which is a paint-order and
//      layout conclusion (`proxy_box.dart:2482` paints the decoration and `:2512` paints the child afterwards, and
//      `RenderProxyBox.performLayout` at `proxy_box.dart:116-119` hands the child the parent's full constraints, so
//      the child's own rounded fill lands on top of the ring's 2px band rather than inside it).
//
// The three cases below are the whole file, and they are deliberately different instruments. B1 is a synthetic
// *defective* tree: if the SDK's gate ever stops reporting, B1 goes red and B2's green stops meaning anything. B2 is
// the real screen, asserting the absence of a report. B3 renders nothing at all, so it can claim no pixel; it fails
// when the audited population changes, which is the only way a "reasoned from paint order, not measured" finding
// stays honest over time instead of rotting into an unsupported claim.
//
// Deliberately absent, because this round's brief forbade each and each would be a lie in its own way: no
// `FlutterError.onError` filter or other suppression (a filter here would make B2 unfalsifiable - the exact debt #70
// removed), no WCAG or contrast guard (the light-palette split of §39.5 is unrepaired and is the owner's decision to
// make, so such a guard would be red at this head and a `skip:` would only hide that), no golden or screenshot
// pipeline (no renderer runs in this environment and none is claimed), and no production edit.
//
// One mechanism note that sizes B1. The report is emitted with `FlutterError.reportError` (`list_tile.dart:1150`),
// never thrown into the test body, so the only way to see it is `tester.takeException()` (`widget_tester.dart:996` →
// `binding.dart:1633`), and that slot holds one exception: a second unacknowledged report is dumped and rethrown as
// "Multiple exceptions", which is precisely how §39.3 counted `25` reports across two cases. B1 therefore builds
// exactly one interactive tile - a `SwitchListTile` with a non-null `onChanged`, which is what satisfies the
// `onTap != null || onLongPress != null || hasOpaqueBackground` guard at `list_tile.dart:831-833` via
// `switch_list_tile.dart:663` - and consumes its report immediately.

import 'dart:io';

import 'package:ccloud/core/downloads_store.dart';
import 'package:ccloud/core/stores.dart';
import 'package:ccloud/screens/settings_screen.dart';
import 'package:ccloud/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The settings row's title, the same literal `settings_screen.dart` paints. B2 reuses the sibling suite's mount
/// recipe, and matching on text rather than on an index is what keeps the case alive when an unrelated card is
/// inserted above the live section.
const String _multiSourceTitle = 'فهرست چندمنبعی شبکه‌های زنده';

/// `AppFocusable` call sites, counted by walking `lib` for `AppFocusable(` and dropping the constructor
/// declaration (`ui/widgets.dart:14` is the only occurrence followed by `{`). The number is the denominator §40 of
/// the pending-work plan quotes; a new focusable tile changes it, and that has to be a deliberate act.
const int _focusableCallSites = 47;

/// Every `AppFocusable` call site whose *direct* child declares a fill that is opaque on at least one code path, so
/// the child paints over the ring instead of letting it through. `file:line` identities are an audit snapshot at this
/// head, which is why the failure reason separates "new" from "gone": an unrelated edit that shifts a line reads as
/// one added and one removed pair, not as a mystery. Ten of these are the pairs §39.5 named; the other eleven are
/// what this round's walk added, and each comment records the fill and whether the child carries the ring's own
/// radius (`same-radius`, so its fill path coincides with the ring's outer path) or no radius at all (`rect-child`,
/// which additionally covers the straight edges).
const List<String> _opaqueChildFills = <String>[
  'screens/browse_screen.dart:358', // rect-child | color: context.palette.card
  'screens/categories_screen.dart:124', // same-radius | color: context.palette.card
  'screens/detail_screen.dart:676', // same-radius | color: context.palette.card
  'screens/detail_screen.dart:786', // same-radius | color: isSelected ? AppColors.accent : context.palette.card
  'screens/detail_screen.dart:1075', // same-radius | color: context.palette.card
  'screens/history_screen.dart:134', // same-radius | color: context.palette.card
  'screens/home_screen.dart:374', // same-radius | color: context.palette.card
  'screens/home_screen.dart:447', // rect-child | color: palette.card
  'screens/home_screen.dart:466', // rect-child | color: palette.card
  'screens/live_screen.dart:569', // same-radius | color: selected ? AppColors.accent : (card.withValues(alpha: 0.4))
  'screens/live_screen.dart:625', // same-radius | color: context.palette.card
  'screens/live_screen.dart:774', // same-radius | color: context.palette.card
  'screens/player_screen.dart:1159', // same-radius | color: AppColors.accent
  'screens/player_screen.dart:1559', // rect-child | color: AppColors.accent
  'screens/search_screen.dart:186', // rect-child | color: context.palette.card
  'screens/search_screen.dart:416', // same-radius | color: context.palette.card
  'screens/settings_screen.dart:819', // same-radius | color: selected ? AppColors.accent : Colors.transparent
  'ui/media_filter_panel.dart:49', // same-radius | color: displayed.isActive ? AppColors.accent : palette.card
  'ui/media_filter_panel.dart:582', // same-radius | color: selected ? AppColors.accent : palette.card
  'ui/shell.dart:686', // same-radius | color: selected ? AppColors.accent : Colors.transparent
  'ui/widgets.dart:838', // same-radius | color: isSelected ? AppColors.accent : context.palette.card
];

/// One `name: value` argument of a Dart call, held as absolute offsets into the source so nested calls can be walked
/// without re-lexing. `name` is null for a positional argument.
class _Arg {
  const _Arg(this.name, this.valueStart, this.end);

  final String? name;
  final int valueStart;
  final int end;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ---------------------------------------------------------------------------------------------
  // B1 - positive control: the SDK's ink-visibility report still fires on a deliberately defective tree.
  // ---------------------------------------------------------------------------------------------
  testWidgets('an opaque box between a Material and an interactive ListTile draws the framework report',
      (WidgetTester tester) async {
    // This tree is *meant* to be wrong. It is the shape §39.2 describes as the shipped defect, rebuilt from
    // primitives so nothing from `lib` is involved: `Material` is the nearest ink surface, the `ColoredBox` between
    // it and the tile carries `0xFF14161F` (alpha 1.0, so past the `color.a > 0` threshold at
    // `list_tile.dart:1193`), and the tile is interactive through `onChanged`.
    await tester.pumpWidget(
      const MaterialApp(
        home: Material(
          child: Center(
            child: ColoredBox(
              // `ColoredBox` is the first arm of the SDK's own switch (`list_tile.dart:1188`), so this case pins
              // that arm. The `DecoratedBox`/`BoxDecoration` arm is the one the real cards used, and it is covered
              // instead by the B3 walk over `lib`, which reads that exact shape out of the sources.
              color: Color(0xFF14161F),
              child: _InkProbeTile(),
            ),
          ),
        ),
      ),
    );

    // The assertion is on the summary text rather than on a widget type because that text is what
    // `FlutterError.fromParts` assembles at `list_tile.dart:1153`, and it is what a reader of a red test needs to
    // recognise as the same report the repaired card no longer raises.
    final Object? report = tester.takeException();
    expect(report, isNotNull, reason: 'the synthetic defective tree must still be reported by the SDK');
    expect(report.toString(), contains('may be invisible'));
  });

  // ---------------------------------------------------------------------------------------------
  // B2 - negative control: the real settings screen, mounted as the sibling suite mounts it, silent.
  // ---------------------------------------------------------------------------------------------
  testWidgets('the settings screen raises no ink-visibility report for any of its rows', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    AppServices.init(prefs, downloads: DownloadsStore.degraded());
    await AppServices.instance.settings.setLiveMultiSource(true);

    // The tall surface is the sibling harness's answer to a real problem, and the scroll is the new part: the rows
    // inside the repaired `_Section` sit below the default 800x600 test window, and a row that never builds can
    // never report. `scrollUntilVisible` forces the lazy list to build down to the audited row, so the silence below
    // is a silence about built widgets.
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
    expect(find.byType(SwitchListTile), findsWidgets,
        reason: 'the screen must build its rows before their silence means anything');
    await tester.scrollUntilVisible(
      find.widgetWithText(SwitchListTile, _multiSourceTitle),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.widgetWithText(SwitchListTile, _multiSourceTitle), findsOneWidget);

    // No filter, no suppression, no `onError` hook: the point of the round that deleted #68's filter was that the
    // repaired card reports nothing, and this is that claim as an assertion rather than as a sentence in a log. If a
    // coloured container ever returns between a row and its `Material`, the pending report lands here.
    expect(tester.takeException(), isNull, reason: 'every row on this screen sits directly on its own Material');
  });

  // ---------------------------------------------------------------------------------------------
  // B3 - source audit: the ring stays fill-free, and the occluding population is exactly the audited set.
  // ---------------------------------------------------------------------------------------------
  test('AppFocusable paints no fill of its own and only the audited tiles cover their focus ring', () {
    final File widgets = File('lib/ui/widgets.dart');
    expect(widgets.existsSync(), isTrue,
        reason: 'the audit reads the real source tree relative to the package root, as test/playlist_parser_test.dart '
            'does for ../Tests/fixtures');
    final String src = widgets.readAsStringSync();
    final List<bool> code = _codeMask(src);

    // (i) The widget that *draws* the ring must not itself carry a fill. `_findIntermediateWidget`
    // (`list_tile.dart:1187-1192`) reads only a `ColoredBox` colour or a `BoxDecoration`/`ShapeDecoration` colour,
    // and a `Border.all` stroke sets neither - which is why the ring is not an ink-visibility trigger today. If a
    // `color:` is ever added there, two conclusions change at once: every `AppFocusable` wrapping a `ListTile`
    // (`live_screen.dart:944`, `ui/shell.dart:462`) starts reporting, and §39.5's ring finding acquires a second,
    // independent cause. Both belong in the ledger before in the app, so this asserts rather than assumes.
    final int classStart = src.indexOf('class _AppFocusableState extends State<AppFocusable> {');
    expect(classStart, greaterThan(-1), reason: '_AppFocusableState owns the ring being audited');
    final int nextClass = src.indexOf('\nclass ', classStart + 1);
    final int classEnd = nextClass < 0 ? src.length : nextClass;
    final List<int> animated =
        _findAll(src, 'AnimatedContainer(', code).where((int i) => i > classStart && i < classEnd).toList();
    expect(animated, hasLength(1), reason: 'the audit assumes one animated container in the focusable state');
    final Map<String, String> ringArgs = _namedArgs(src, code, animated.first + 'AnimatedContainer'.length);
    final Map<String, String> ringDecor = _nestedDecorArgs(src, code, ringArgs, 'decoration');
    expect(ringDecor.keys, containsAll(<String>['borderRadius', 'border']),
        reason: 'the ring is the 2px stroke §39.2 describes');
    expect(ringDecor.containsKey('color'), isFalse,
        reason: 'AppFocusable\'s own decoration must stay fill-free: a fill there hides ink under every tile it wraps');
    expect(ringArgs['child'], 'widget.child',
        reason: 'the audited child is the caller\'s widget, which is what paints over the stroke');

    // (ii) Walk every focusable tile in `lib` and collect the ones whose direct child paints an opaque fill.
    final List<String> found = <String>[];
    int callSites = 0;
    final List<File> files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .toList()
      ..sort((File a, File b) => a.path.compareTo(b.path));
    for (final File file in files) {
      final String fileSrc = file.readAsStringSync();
      final List<bool> fileCode = _codeMask(fileSrc);
      final String rel = file.path.substring('lib/'.length).replaceAll(r'\', '/');
      for (final int at in _findAll(fileSrc, 'AppFocusable(', fileCode)) {
        final int open = at + 'AppFocusable'.length;
        if (open + 1 >= fileSrc.length || fileSrc[open + 1] == '{') {
          continue; // the constructor declaration, not a call site
        }
        callSites++;
        final int close = _matchParen(fileSrc, fileCode, open);
        if (close < 0) {
          continue;
        }
        final Map<String, _Arg> outer = _argMap(fileSrc, fileCode, open, close);
        final _Arg? child = outer['child'];
        if (child == null) {
          continue;
        }
        final String fill = _childFill(fileSrc, fileCode, child);
        if (_opaqueOnSomePath(fill)) {
          found.add('$rel:${_lineOf(fileSrc, at)}');
        }
      }
    }

    expect(callSites, _focusableCallSites,
        reason: 'the audited population of AppFocusable tiles was $_focusableCallSites at this head, '
            'so a new or removed focusable tile is a change to §40 and not a detail');
    final Set<String> expected = _opaqueChildFills.toSet();
    final Set<String> actual = found.toSet();
    final List<String> added = actual.difference(expected).toList()..sort();
    final List<String> gone = expected.difference(actual).toList()..sort();
    expect(actual, expected,
        reason: 'a child that paints over its own focus ring is a §40 finding. new: ${added.join(', ')} | '
            'gone: ${gone.join(', ')}. This audit is reasoned from paint order and layout '
            '(proxy_box.dart:2482 then :2512, with the child laid out in the parent\'s full constraints at '
            'proxy_box.dart:116-119) and is never pixel-measured: no renderer, device or screenshot is involved, so '
            'an entry moving means the cause changed, not that a pixel was observed.');
  });
}

// ------------------------------------------------------------------------------------------------
// Source helpers for B3. They live here rather than in `lib` because they are test instruments, and they are
// string- and comment-aware because Dart source is full of parentheses inside Persian labels - a naive
// `indexOf(')')` walks straight into `'… (۷۲۰p)'` and reports the wrong nesting.
// ------------------------------------------------------------------------------------------------

/// `true` for characters that are code, `false` inside a string literal or a comment. Escaped quotes are skipped.
/// Triple-quoted and raw strings do not occur anywhere in `lib` (checked at this head), so a quote always ends a
/// single-line literal here; if one is ever introduced, the mask degrades by treating its brackets as text.
List<bool> _codeMask(String src) {
  final List<bool> code = List<bool>.filled(src.length, true);
  int i = 0;
  String state = 'code';
  while (i < src.length) {
    final String c = src[i];
    if (state == 'code') {
      if (c == '/' && i + 1 < src.length && src[i + 1] == '/') {
        state = 'line';
        code[i++] = false;
        code[i++] = false;
        continue;
      }
      if (c == '/' && i + 1 < src.length && src[i + 1] == '*') {
        state = 'block';
        code[i++] = false;
        code[i++] = false;
        continue;
      }
      if (c == "'" || c == '"') {
        state = c == "'" ? 'single' : 'double';
        code[i++] = false;
        continue;
      }
      i++;
      continue;
    }
    code[i] = false;
    if (state == 'line') {
      if (c == '\n') {
        state = 'code';
      }
      i++;
      continue;
    }
    if (state == 'block') {
      if (c == '*' && i + 1 < src.length && src[i + 1] == '/') {
        code[++i] = false;
        state = 'code';
      }
      i++;
      continue;
    }
    if (c == r'\') {
      if (i + 1 < src.length) {
        code[i + 1] = false;
      }
      i += 2;
      continue;
    }
    if ((state == 'single' && c == "'") || (state == 'double' && c == '"')) {
      state = 'code';
    }
    i++;
  }
  return code;
}

/// Every occurrence of [needle] that is code rather than text inside a string or comment.
List<int> _findAll(String src, String needle, List<bool> code) {
  final List<int> hits = <int>[];
  int at = src.indexOf(needle);
  while (at != -1) {
    if (code[at]) {
      hits.add(at);
    }
    at = src.indexOf(needle, at + 1);
  }
  return hits;
}

/// The `)` closing the `(` at [open], or -1. Brackets inside strings and comments are ignored.
int _matchParen(String src, List<bool> code, int open) {
  int depth = 0;
  for (int i = open; i < src.length; i++) {
    if (!code[i]) {
      continue;
    }
    if (src[i] == '(') {
      depth++;
    } else if (src[i] == ')') {
      depth--;
      if (depth == 0) {
        return i;
      }
    }
  }
  return -1;
}

final RegExp _labelPattern = RegExp(r'^\s*([A-Za-z_$][A-Za-z0-9_$]*)\s*:(?!=)');

/// The comma-separated arguments of the call whose `(` is at [open]. A named argument's `valueStart` is the first
/// character after its label; a positional argument starts where it starts.
List<_Arg> _topLevelArgs(String src, List<bool> code, int open, int close) {
  final List<_Arg> args = <_Arg>[];
  int depth = 0;
  int start = open + 1;
  for (int i = open + 1; i < close; i++) {
    if (!code[i]) {
      continue;
    }
    final String c = src[i];
    if (c == '(' || c == '[' || c == '{') {
      depth++;
    } else if (c == ')' || c == ']' || c == '}') {
      depth--;
    } else if (c == ',' && depth == 0) {
      final _Arg? arg = _argOf(src, start, i);
      if (arg != null) {
        args.add(arg);
      }
      start = i + 1;
    }
  }
  final _Arg? last = _argOf(src, start, close);
  if (last != null) {
    args.add(last);
  }
  return args;
}

_Arg? _argOf(String src, int start, int end) {
  if (end <= start) {
    return null;
  }
  final RegExpMatch? m = _labelPattern.firstMatch(src.substring(start, end));
  if (m == null) {
    return _Arg(null, start, end);
  }
  return _Arg(m.group(1), start + m.end, end);
}

Map<String, _Arg> _argMap(String src, List<bool> code, int open, int close) {
  final Map<String, _Arg> out = <String, _Arg>{};
  for (final _Arg a in _topLevelArgs(src, code, open, close)) {
    if (a.name != null) {
      out[a.name!] = a;
    }
  }
  return out;
}

String _norm(String s) => s.trim().split(RegExp(r'\s+')).join(' ');

/// The named arguments of the call starting at [open], as normalised text.
Map<String, String> _namedArgs(String src, List<bool> code, int open) {
  final int close = _matchParen(src, code, open);
  final Map<String, String> out = <String, String>{};
  if (close < 0) {
    return out;
  }
  final Map<String, _Arg> args = _argMap(src, code, open, close);
  args.forEach((String name, _Arg a) => out[name] = _norm(src.substring(a.valueStart, a.end)));
  return out;
}

/// The arguments of the `BoxDecoration`/`ShapeDecoration` written inside [holder] (the text of a `decoration:`
/// argument), located absolutely by re-finding [holder] is avoided: the caller passes the source and the span.
Map<String, String> _nestedDecorArgs(String src, List<bool> code, Map<String, String> args, String name) {
  final String holder = args[name] ?? '';
  final RegExpMatch? m = RegExp('(BoxDecoration|ShapeDecoration)\\s*\\(').firstMatch(holder);
  if (m == null) {
    return <String, String>{};
  }
  // `holder` is normalised text, so it is re-parsed on its own rather than mapped back into [src]. Its values are
  // palette tokens and radii, never Persian string literals, which is what makes re-lexing it as code safe here.
  final List<bool> holderCode = List<bool>.filled(holder.length, true);
  final int open = m.end - 1;
  final int close = _matchParen(holder, holderCode, open);
  if (close < 0) {
    return <String, String>{};
  }
  final Map<String, String> out = <String, String>{};
  for (final _Arg a in _topLevelArgs(holder, holderCode, open, close)) {
    if (a.name != null) {
      out[a.name!] = _norm(holder.substring(a.valueStart, a.end));
    }
  }
  return out;
}

/// A child widget's own fill: `color:` on the widget itself, or the `color:` of its `decoration:`. Empty when the
/// child carries no fill at all, which is the safe case §39.4 calls decorative.
String _childFill(String src, List<bool> code, _Arg child) {
  final int head = src.indexOf('(', child.valueStart);
  if (head < 0 || head > child.end || !code[head]) {
    return '';
  }
  final Map<String, String> args = _namedArgs(src, code, head);
  final Map<String, String> decor = _nestedDecorArgs(src, code, args, 'decoration');
  final String? fromDecor = decor['color'];
  if (fromDecor != null && fromDecor.isNotEmpty) {
    return fromDecor;
  }
  return args['color'] ?? '';
}

/// Opaque on at least one code path: a branch with no `Colors.transparent` and no alpha modifier. Conditional
/// branches are examined separately so `selected ? accent : transparent` counts as covering in its selected state,
/// and `withValues(alpha: 0.12)` tints never count - that is the distinction which keeps `live_screen.dart:985`'s
/// `_LiveChip` out of the list. A literal `Color(0x…)` whose alpha byte is not `FF` would read as opaque here; no
/// such literal sits at a direct-child position in `lib` at this head, and if one is added the walk reports it as a
/// new entry rather than hiding it.
bool _opaqueOnSomePath(String fill) {
  if (fill.isEmpty) {
    return false;
  }
  for (final String branch in _branches(fill)) {
    if (branch.contains('Colors.transparent') ||
        branch.contains('withValues(') ||
        branch.contains('withOpacity(')) {
      continue;
    }
    return true;
  }
  return false;
}

/// The value arms of a top-level `cond ? a : b`, or the expression itself when it is not conditional. The condition
/// is dropped on purpose: it is a predicate, never a colour.
List<String> _branches(String expr) {
  final List<String> out = <String>[];
  int depth = 0;
  int question = -1;
  for (int i = 0; i < expr.length; i++) {
    final String c = expr[i];
    if (c == '(' || c == '[' || c == '{') {
      depth++;
    } else if (c == ')' || c == ']' || c == '}') {
      depth--;
    } else if (c == '?' && depth == 0 && question < 0) {
      question = i;
    } else if (c == ':' && depth == 0 && question >= 0) {
      out.add(expr.substring(question + 1, i).trim());
      out.add(expr.substring(i + 1).trim());
      return out;
    }
  }
  return question < 0 ? <String>[expr.trim()] : <String>[expr.trim()];
}

int _lineOf(String src, int index) => '\n'.allMatches(src.substring(0, index)).length + 1;

/// The synthetic defective tile for B1. It is a `const` widget with a no-op `onChanged` because only the tile's
/// *shape* matters to the SDK's check: `switch_list_tile.dart:663` turns a non-null `onChanged` into a non-null
/// `onTap`, which is what the guard at `list_tile.dart:831-833` requires before it looks for a covering box.
class _InkProbeTile extends StatelessWidget {
  const _InkProbeTile();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: true,
      onChanged: (bool _) {},
      title: const Text('probe'),
    );
  }
}

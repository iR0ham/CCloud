import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_events.dart';
import '../core/live_catalog.dart';
import '../core/live_catalog_store.dart';
import '../core/live_multi_source.dart';
import '../core/models.dart';
import '../core/playback.dart';
import '../core/stores.dart';
import '../ui/nav.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'player_screen.dart';

class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  final TextEditingController _countrySearch = TextEditingController();
  List<LiveTvCountry> _countries = const [];
  LiveTvCountry? _selected;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    AppEvents.refreshTick.addListener(_onRefreshTick);
    _load();
  }

  @override
  void dispose() {
    AppEvents.refreshTick.removeListener(_onRefreshTick);
    _countrySearch.dispose();
    super.dispose();
  }

  /// The desktop refresh shortcut reloads the country list too, like
  /// `LiveTVView.swift` does on a refresh tick.
  void _onRefreshTick() {
    if (mounted) _load(force: true);
  }

  Future<void> _load({bool force = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final countries = await LiveCatalog.instance.countries(force: force);
      if (!mounted) return;
      setState(() {
        _countries = countries;
        _selected ??= countries.firstWhere(
          (country) => country.code == 'IR',
          orElse: () => countries.first,
        );
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  String get _countriesSubtitle {
    if (_countries.isEmpty) return 'شبکه‌های تلویزیونی زنده از سراسر جهان';
    final channels = _countries.fold<int>(
      0,
      (sum, country) => sum + country.channelCount,
    );
    return '${faDigits(_countries.length)} کشور • ${faDigits(channels)} شبکهٔ زنده';
  }

  List<LiveTvCountry> get _filteredCountries {
    final query = _countrySearch.text.trim();
    if (query.isEmpty) return _countries;
    return _countries
        .where(
          (country) =>
              country.persianName.contains(query) ||
              country.englishName.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;

    if (_loading) {
      return const LoadingView(message: 'در حال دریافت شبکه‌های زنده…');
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: () => _load(force: true));
    }

    if (!wide) {
      return SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'پخش زنده',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    _countriesSubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  TvSearchField(
                    controller: _countrySearch,
                    onChanged: (_) => setState(() {}),
                    hintText: 'جستجوی کشور…',
                    icon: Icons.public_rounded,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _filteredCountries.isEmpty
                  ? const EmptyView(
                      message: 'کشوری پیدا نشد',
                      icon: Icons.flag_outlined,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
                      children: [
                        for (final country in _filteredCountries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _CountryTile(
                              country: country,
                              onTap: () => Navigator.of(context).push(
                                appRoute(LiveChannelsScreen(country: country)),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      );
    }

    final selected = _selected;
    return SafeArea(
      bottom: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 260,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'پخش زنده',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        _countriesSubtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TvSearchField(
                        controller: _countrySearch,
                        onChanged: (_) => setState(() {}),
                        hintText: 'جستجوی کشور…',
                        icon: Icons.public_rounded,
                        iconSize: 18,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredCountries.isEmpty
                      ? const EmptyView(
                          message: 'کشوری پیدا نشد',
                          icon: Icons.flag_outlined,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 4, 10, 20),
                          itemCount: _filteredCountries.length,
                          itemBuilder: (context, index) {
                            final country = _filteredCountries[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: _CountryRow(
                                country: country,
                                selected: country.code == selected?.code,
                                onTap: () =>
                                    setState(() => _selected = country),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          VerticalDivider(width: 1, color: context.palette.stroke),
          Expanded(
            child: selected == null
                ? const EmptyView(message: 'کشوری انتخاب نشده است.')
                : _ChannelsPane(
                    key: ValueKey(selected.code),
                    country: selected,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChannelsPane extends StatefulWidget {
  const _ChannelsPane({
    super.key,
    required this.country,
    this.channelsLoader,
  });

  final LiveTvCountry country;

  /// Row source for this pane. Null is the production path, `LiveCatalog.instance.channels`;
  /// `LiveChannelsScreen` forwards its own [LiveChannelsScreen.channelsLoader] here so the pane
  /// can be mounted without a network in `test/live_channels_pane_test.dart`.
  final Future<List<LiveTvChannel>> Function({bool force})? channelsLoader;

  @override
  State<_ChannelsPane> createState() => _ChannelsPaneState();
}

class _ChannelsPaneState extends State<_ChannelsPane> {
  final TextEditingController _search = TextEditingController();

  /// Today's list, exactly as `LiveCatalog` merged it from the network sources. The
  /// multi-source read-through always starts from this field, never from `_channels`, so
  /// a second join cannot compound the first (plan §24.3 D3).
  List<LiveTvChannel> _built = const [];
  List<LiveTvChannel> _channels = const [];
  bool _loading = true;
  String? _error;

  /// Set only when the stored catalog could not be used, as the plain text of what the
  /// user is seeing instead. It never gates the list: `_channels` is rendered whether or
  /// not this is set, which is what D3's "no empty screen" rule means at this call site.
  /// `_applyMultiSource` withholds it while `_error` is set, because then no list is on screen
  /// for the sentence to describe.
  String? _liveSourceNote;

  /// The F-b line: how many stored addresses were withheld because each one carries a credential
  /// marker and its channel has no clean alternative. The unit is the address, not the channel, and
  /// the count is built by the view ([liveMultiSourceCredentialNote] via `LiveMultiSourceView`'s
  /// `credentialNote`), so this field holds a sentence with a number in it and nothing else — the
  /// pane never sees an address to leak. `_liveSourceNote`'s `_error` rule applies here too: the
  /// sentence describes the list on screen, and above an error view there is none (plan §36).
  String? _credentialNote;

  @override
  void initState() {
    super.initState();
    AppEvents.refreshTick.addListener(_onRefreshTick);
    AppServices.instance.settings.addListener(_onSettingsChanged);
    _load();
  }

  @override
  void dispose() {
    AppEvents.refreshTick.removeListener(_onRefreshTick);
    AppServices.instance.settings.removeListener(_onSettingsChanged);
    _search.dispose();
    super.dispose();
  }

  /// A refresh tick forces the same reload as the header button, dropping the
  /// merged Iran cache first (`LiveTVView.swift` refresh behaviour).
  void _onRefreshTick() {
    if (mounted) _load(force: true);
  }

  /// `ccloud.liveMultiSource` is a setting, so toggling it in the settings screen has to
  /// re-join the list that is already on screen rather than wait for a refresh. No network,
  /// no cache clear, and no work before the first load produced something to join; a load
  /// already in flight owns `_loading`, so this stays out of its way.
  void _onSettingsChanged() {
    if (mounted && !_loading && _built.isNotEmpty) _applyMultiSource();
  }

  Future<void> _load({bool force = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // The merged Iran list also reads the playlist TTL caches; a forced
      // reload has to drop those first or it would rebuild from stale data.
      if (force) LiveCatalog.instance.clearCache();
      final loader = widget.channelsLoader;
      final channels = loader == null
          ? await LiveCatalog.instance.channels(
              widget.country,
              force: force,
            )
          : await loader(force: force);
      if (!mounted) return;
      // D3 places the join here — after `_iranCache` is filled, outside it — so the cache
      // keeps holding the pure network list and a composed list can never be re-merged on
      // the next fetch.
      setState(() => _built = channels);
      _applyMultiSource();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
        _liveSourceNote = null;
        _credentialNote = null;
      });
    }
  }

  /// Renders whatever the read-through returns. `readLiveMultiSource` is fail-open by
  /// contract: the view's `rows` are always a list to show — today's list when the stored
  /// catalog is absent, unreadable or throwing — so no branch here may swap the pane for an
  /// error view, and the only extra thing a degradation costs is one line of text.
  void _applyMultiSource() {
    final AppServices services = AppServices.instance;
    final LiveMultiSourceView view = readLiveMultiSource(
      countryCode: widget.country.code,
      enabled: services.settings.liveMultiSource,
      built: _built,
      store: LiveCatalogStore(services.prefs),
    );
    setState(() {
      _channels = view.rows;
      // F-a: `_error` set means the pane is rendering an error view instead of a list, so the
      // disclosure's claim («فهرست پیش‌فرض نمایش داده می‌شود») would be untrue — there is no list on
      // screen to be the default one. The join itself still runs, because keeping `_channels` warm
      // is what the next successful retry renders; only the sentence is withheld. This is the whole
      // fix: no re-render path and no data path changes.
      _liveSourceNote = _error == null ? view.message : null;
      // F-b gets the same rule for the same reason: the count line says stored addresses were withheld
      // from the list the user is being shown, which is untrue when no list is rendered. The view
      // produces the count; this site only decides whether the pane may say it out loud (plan §36).
      _credentialNote = _error == null ? view.credentialNote : null;
      _loading = false;
    });
  }

  List<LiveTvChannel> get _filtered {
    final query = _search.text.trim();
    if (query.isEmpty) return _channels;
    return _channels
        .where(
          (channel) =>
              channel.name.toLowerCase().contains(query.toLowerCase()) ||
              channel.languageLabel.contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // The refresh button shares the header row; its 220 px search field would
    // leave no room for the country name on a small phone.
    final compact = MediaQuery.sizeOf(context).width < 480;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Text(widget.country.flag, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.country.persianName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${faDigits(_channels.length)} شبکهٔ زنده',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: compact ? 150 : 220,
                child: TvSearchField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  hintText: 'جستجوی شبکه…',
                  icon: Icons.search_rounded,
                  iconSize: 19,
                  style: Theme.of(context).textTheme.bodyMedium,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                tooltip: 'دریافت دوبارهٔ فهرست شبکه‌ها',
                onPressed: _loading ? null : () => _load(force: true),
                icon: const Icon(Icons.refresh_rounded),
                color: context.palette.textSecondary,
              ),
            ],
          ),
        ),
        if (_liveSourceNote != null || _credentialNote != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: context.palette.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  // At most two lines, each earned by its own condition: the degradation
                  // sentence (F-a) and the withheld-address count (F-b). They are stacked
                  // rather than merged because they describe different events — one says the
                  // catalog could not take part, the other says what a successful join kept
                  // out — and a merged sentence would have to be true for both at once.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_liveSourceNote != null)
                        Text(
                          _liveSourceNote!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.palette.textSecondary,
                          ),
                        ),
                      if (_credentialNote != null)
                        Text(
                          _credentialNote!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.palette.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _loading
              ? const LoadingView(message: 'در حال دریافت شبکه‌ها…')
              : _error != null
              ? ErrorView(message: _error!, onRetry: () => _load(force: true))
              : _filtered.isEmpty
              ? EmptyView(
                  message: _search.text.trim().isEmpty
                      ? 'شبکه‌ای برای این کشور پیدا نشد'
                      : 'شبکه‌ای پیدا نشد',
                  icon: Icons.tv_off_rounded,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    final channel = _filtered[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ChannelTile(
                        channel: channel,
                        countryName: widget.country.persianName,
                        autofocus: index == 0,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class LiveChannelsScreen extends StatelessWidget {
  const LiveChannelsScreen({
    super.key,
    required this.country,
    this.channelsLoader,
  });

  final LiveTvCountry country;

  /// Test seam for the repository's first widget tests (`test/live_channels_pane_test.dart`): the
  /// row source the pane reads. Left null everywhere in the app, which keeps the production path
  /// (`LiveCatalog.instance.channels`) and the network behaviour of every shipped screen untouched.
  @visibleForTesting
  final Future<List<LiveTvChannel>> Function({bool force})? channelsLoader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(country.persianName),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: AppFocusable(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: 999,
            focusScale: 1.08,
            child: const Icon(Icons.arrow_forward_rounded),
          ),
        ),
      ),
      body: _ChannelsPane(
        country: country,
        channelsLoader: channelsLoader,
      ),
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.country,
    required this.selected,
    required this.onTap,
  });

  final LiveTvCountry country;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppFocusable(
      onTap: onTap,
      borderRadius: 10,
      focusScale: 1.01,
      keepDirectionalWithinScrollable: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent
              : (context.palette.card.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(country.flag, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                country.persianName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? Colors.white
                      : context.palette.textSecondary,
                ),
              ),
            ),
            Text(
              faDigits(country.channelCount),
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 10.5,
                color: selected ? Colors.white70 : context.palette.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryTile extends StatelessWidget {
  const _CountryTile({required this.country, required this.onTap});

  final LiveTvCountry country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppFocusable(
      onTap: onTap,
      borderRadius: AppRadii.normal,
      focusScale: 1.01,
      keepDirectionalWithinScrollable: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(AppRadii.normal),
          border: Border.all(color: context.palette.stroke),
        ),
        child: Row(
          children: [
            Text(country.flag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.persianName,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    '${faDigits(country.channelCount)} شبکه',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              color: context.palette.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelMonogram extends StatelessWidget {
  const _ChannelMonogram({required this.name});

  final String name;

  static const _palette = [
    AppColors.accent,
    Color(0xFFE5484D),
    Color(0xFF30A46C),
    Color(0xFFF2A93B),
    Color(0xFF8E4EC6),
    Color(0xFF0091FF),
    Color(0xFFD6409E),
    Color(0xFF12A594),
  ];

  static const _genericWords = {
    'tv',
    'hd',
    'fhd',
    'uhd',
    'sd',
    'channel',
    'live',
    'شبکه',
    'تلویزیون',
    'پخش',
  };

  String get _letters {
    final raw = name.trim();
    final parts = raw.split(RegExp(r'[\s\-|·]+'));
    final meaningful = [
      for (final part in parts)
        if (part.trim().isNotEmpty &&
            !_genericWords.contains(part.trim().toLowerCase()))
          part.trim(),
    ];
    final String letters;
    if (meaningful.length >= 2) {
      letters = meaningful
          .take(2)
          .map((word) => String.fromCharCode(word.runes.first))
          .join();
    } else if (meaningful.length == 1) {
      letters = String.fromCharCodes(meaningful.first.runes.take(2));
    } else {
      letters = String.fromCharCodes(raw.runes.take(2));
    }
    return letters.isEmpty ? '•' : letters.toUpperCase();
  }

  Color get _tint {
    var hash = 5381;
    for (final unit in name.toLowerCase().codeUnits) {
      hash = ((hash << 5) + hash + unit) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final tint = _tint;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint.withValues(alpha: 0.95), tint.withValues(alpha: 0.52)],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Text(
        _letters,
        maxLines: 1,
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({
    required this.channel,
    required this.countryName,
    this.autofocus = false,
  });

  final LiveTvChannel channel;
  final String countryName;
  final bool autofocus;

  bool get _hasStream => channel.streams.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AppFocusable(
      autofocus: autofocus,
      onTap: () => _play(context, null),
      borderRadius: AppRadii.normal,
      focusScale: 1.01,
      keepDirectionalWithinScrollable: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(AppRadii.normal),
          border: Border.all(color: context.palette.stroke),
        ),
        child: Row(
          children: [
            _ChannelMonogram(name: channel.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    channel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: _chips(context),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.play_circle_outline_rounded,
              color: _hasStream
                  ? AppColors.accentBright
                  : context.palette.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  /// Chip order follows the macOS row: dead, geo-blocked, sources, language.
  List<Widget> _chips(BuildContext context) {
    final secondary = context.palette.textSecondary;
    return [
      ListenableBuilder(
        listenable: AppServices.instance.linkHealth,
        builder: (context, _) {
          final dead = AppServices.instance.linkHealth.areAllDeprioritised(
            channel.streams,
          );
          if (!dead) return const SizedBox.shrink();
          return const _LiveChip('قطع', AppColors.red);
        },
      ),
      if (channel.isGeoBlocked)
        const _LiveChip('محدود جغرافیایی', AppColors.gold),
      if (channel.streams.length > 1)
        _LiveChip(
          '${faDigits(channel.streams.length)} منبع',
          secondary,
          onTap: () => _openSources(context),
        ),
      if (channel.languages.isNotEmpty)
        _LiveChip(channel.languageLabel, secondary),
    ];
  }

  void _play(BuildContext context, String? stream) {
    if (!_hasStream) {
      _showLiveToast(context, 'برای این شبکه آدرسی ثبت نشده است');
      return;
    }
    Navigator.of(context).push(
      appRoute(
        PlayerScreen(
          args: PlayerArgs.forChannel(
            channel,
            countryName,
            streamOverride: stream,
          ),
        ),
      ),
    );
  }

  /// «N منبع» menu: play, every stream, and copy the primary link.
  Future<void> _openSources(BuildContext context) async {
    if (!_hasStream) {
      _showLiveToast(context, 'برای این شبکه آدرسی ثبت نشده است');
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final count = channel.streams.length;
        return SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text(
                    '${faDigits(count)} منبع',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _sheetRow(
                  sheetContext,
                  icon: Icons.play_arrow_rounded,
                  label: 'پخش زنده',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _play(context, null);
                  },
                ),
                for (var index = 0; index < count; index++)
                  _sheetRow(
                    sheetContext,
                    icon: Icons.playlist_play_rounded,
                    label: 'منبع ${faDigits(index + 1)}',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _play(context, channel.streams[index]);
                    },
                  ),
                _sheetRow(
                  sheetContext,
                  icon: Icons.copy_rounded,
                  label: 'کپی لینک',
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await Clipboard.setData(
                      ClipboardData(text: channel.primaryStream),
                    );
                    if (context.mounted) {
                      _showLiveToast(context, 'در کلیپ‌بورد کپی شد');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetRow(
    BuildContext sheetContext, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return AppFocusable(
      onTap: onTap,
      borderRadius: AppRadii.normal,
      focusScale: 1.01,
      child: ListTile(
        leading: Icon(icon, color: AppColors.accentBright),
        title: Text(label),
      ),
    );
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip(this.text, this.color, {this.onTap});

  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          if (onTap != null)
            Icon(Icons.arrow_drop_down_rounded, size: 15, color: color),
        ],
      ),
    );
    if (onTap == null) return chip;
    return AppFocusable(
      onTap: onTap!,
      borderRadius: 999,
      focusScale: 1.04,
      child: chip,
    );
  }
}

void _showLiveToast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(message)));
}

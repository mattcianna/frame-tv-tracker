import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/search/bloc/search_bloc.dart';
import 'package:frame/features/search/bloc/search_event.dart';
import 'package:frame/features/search/bloc/search_state.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shows_repository/shows_repository.dart';

/// {@template search_page}
/// Root discovery and search page providing [SearchBloc] to [SearchView].
/// {@endtemplate}
class SearchPage extends StatelessWidget {
  /// {@macro search_page}
  const new({
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.isKidsProfile = false,
    this.onShowTap,
    this.cardImageBuilder,
    super.key,
  });

  /// Preferred content language code (e.g. 'en-US', 'it-IT').
  final String preferredContentLocale;

  /// Streaming availability region (e.g. 'US', 'IT').
  final String watchRegion;

  /// Whether active household profile is a kids profile.
  final bool isKidsProfile;

  /// Callback executed when a show poster card is tapped.
  final ValueChanged<String>? onShowTap;

  /// Optional custom image builder for cards in hermetic tests.
  final WidgetBuilder? cardImageBuilder;

  @override
  Widget build(BuildContext context) {
    final existingBloc = context.readOrNull<SearchBloc>();
    if (existingBloc != null) {
      return SearchView(
        onShowTap: onShowTap ?? (seriesId) => context.push('/show/$seriesId'),
        cardImageBuilder: cardImageBuilder,
      );
    }

    return BlocProvider(
      create: (context) => SearchBloc(
        showsRepository: context.read<ShowsRepository>(),
        preferredContentLocale: preferredContentLocale,
        watchRegion: watchRegion,
        isKidsProfile: isKidsProfile,
      )..add(const SearchStarted()),
      child: SearchView(
        onShowTap: onShowTap ?? (seriesId) => context.push('/show/$seriesId'),
        cardImageBuilder: cardImageBuilder,
      ),
    );
  }
}

/// Extension helper to lookup a bloc/cubit safely if present.
extension on BuildContext {
  T? readOrNull<T>() {
    try {
      return read<T>();
    } on Object {
      return null;
    }
  }
}

/// {@template search_view}
/// Presentation view for TV & anime discovery feeds, debounced searches,
/// category chips, and adaptive infinite scroll poster grid.
/// {@endtemplate}
class SearchView extends StatefulWidget {
  /// {@macro search_view}
  const new({required this.onShowTap, this.cardImageBuilder, super.key});

  /// Callback executed when a show poster card is tapped.
  final ValueChanged<String> onShowTap;

  /// Optional custom image builder for cards in hermetic tests.
  final WidgetBuilder? cardImageBuilder;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late final SearchController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _searchController = SearchController();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<SearchBloc>().add(const SearchLoadMore());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  _SearchGridLayout _computeGridLayout(BuildContext context, double width) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final effectiveScale = textScale < 1.0 ? 1.0 : textScale;
    final scaledWidth = width / effectiveScale;
    final crossAxisCount =
        (scaledWidth < 320) || (width < 420 && effectiveScale >= 1.3)
        ? 1
        : (scaledWidth >= 560 ? 3 : 2);
    const spacing = 16.0;
    final totalSpacing = spacing * (crossAxisCount + 1);
    final cellWidth = (width - totalSpacing) / crossAxisCount;
    final metadataHeight =
        44.0 + ((effectiveScale >= 1.3 ? 96.0 : 72.0) * effectiveScale);
    final mainAxisExtent = (cellWidth * 1.5) + metadataHeight;

    return _SearchGridLayout(
      crossAxisCount: crossAxisCount,
      spacing: spacing,
      cellWidth: cellWidth,
      mainAxisExtent: mainAxisExtent,
    );
  }

  Widget _buildEmptyState(BuildContext context, SearchState state) {
    final l10n = context.l10n;
    final spacing = context.frameSpacing;

    if (state.isFailure) {
      final message = switch (state.errorKind) {
        SearchErrorKind.rateLimit => l10n.discoverRateLimitError,
        SearchErrorKind.network => l10n.discoverOfflineNotice,
        _ => l10n.authUnknownError,
      };

      return Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: spacing.allLg,
          child: FrameEmptyState(
            key: const Key('discover_error_state'),
            title: l10n.genericErrorTitle,
            description: message,
            fallbackIcon: Icons.wifi_off_rounded,
            actionLabel: l10n.retryAction,
            onActionPressed: () {
              context.read<SearchBloc>().add(const SearchRefreshed());
            },
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: spacing.allLg,
        child: FrameEmptyState(
          key: const Key('discover_empty_state'),
          title: l10n.discoverEmptyTitle,
          description: l10n.discoverEmptyDescription,
          imageAssetPath: 'assets/illustrations/empty_search.png',
          fallbackIcon: Icons.search_off_rounded,
        ),
      ),
    );
  }

  String? _resolveAirStatusLabel(AppLocalizations l10n, ShowSummary show) {
    if (show.status == null || show.status!.isEmpty) return null;
    if (show.isConcluded) return l10n.airStatusConcluded;
    if (show.isUnclear) return l10n.airStatusUnclear;
    if (show.isOngoing) return l10n.airStatusOngoing;
    return null;
  }

  FrameAirStatus? _resolveAirStatus(ShowSummary show) {
    if (show.status == null || show.status!.isEmpty) return null;
    if (show.isConcluded) return FrameAirStatus.concluded;
    if (show.isUnclear) return FrameAirStatus.unclear;
    if (show.isOngoing) return FrameAirStatus.ongoing;
    return null;
  }

  Widget _buildCategoryChips(BuildContext context, SearchState state) {
    final spacing = context.frameSpacing;
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final frameColors = context.frameColors;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.symmetric(horizontal: spacing.md),
      child: Row(
        children: [
          if (!state.isSearching) ...[
            _CategoryChip(
              key: const Key('discover_category_trending'),
              label: 'Trending',
              icon: Icons.trending_up_rounded,
              isSelected: state.category == DiscoverCategory.trending,
              onSelected: (_) => context.read<SearchBloc>().add(
                const SearchCategoryChanged(DiscoverCategory.trending),
              ),
            ),
            SizedBox(width: spacing.xs),
            _CategoryChip(
              key: const Key('discover_category_popular'),
              label: 'Popular',
              icon: Icons.whatshot_rounded,
              isSelected: state.category == DiscoverCategory.popular,
              onSelected: (_) => context.read<SearchBloc>().add(
                const SearchCategoryChanged(DiscoverCategory.popular),
              ),
            ),
            SizedBox(width: spacing.xs),
            _CategoryChip(
              key: const Key('discover_category_on_the_air'),
              label: 'On the Air',
              icon: Icons.live_tv_rounded,
              isSelected: state.category == DiscoverCategory.onTheAir,
              onSelected: (_) => context.read<SearchBloc>().add(
                const SearchCategoryChanged(DiscoverCategory.onTheAir),
              ),
            ),
            SizedBox(width: spacing.xs),
            _CategoryChip(
              key: const Key('discover_category_anime'),
              label: 'Anime',
              icon: Icons.auto_awesome_rounded,
              isSelected: state.category == DiscoverCategory.anime,
              onSelected: (_) => context.read<SearchBloc>().add(
                const SearchCategoryChanged(DiscoverCategory.anime),
              ),
            ),
            SizedBox(width: spacing.xs),
          ],
          FilterChip(
            key: const Key('discover_anime_only_chip'),
            selected: state.animeOnly,
            avatar: Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: state.animeOnly
                  ? frameColors.onAnimeAccent
                  : frameColors.animeAccent,
            ),
            label: Text(l10n.animeBadgeLabel),
            selectedColor: frameColors.animeAccent,
            labelStyle: TextStyle(
              color: state.animeOnly
                  ? frameColors.onAnimeAccent
                  : colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
            onSelected: (selected) {
              context.read<SearchBloc>().add(
                SearchAnimeOnlyChanged(animeOnly: selected),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.frameSpacing;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: spacing.horizontalMd.add(
                EdgeInsetsDirectional.only(top: spacing.md, bottom: spacing.xs),
              ),
              child: Semantics(
                label: l10n.discoverSearchHint,
                child: SearchBar(
                  key: const Key('discover_search_bar'),
                  controller: _searchController,
                  hintText: l10n.discoverSearchHint,
                  leading: const Icon(Icons.search_rounded),
                  trailing: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        key: const Key('discover_search_clear_button'),
                        tooltip: l10n.clearSearchTooltip,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<SearchBloc>().add(
                            const SearchQueryChanged(''),
                          );
                          setState(() {});
                        },
                      ),
                  ],
                  onChanged: (value) {
                    context.read<SearchBloc>().add(SearchQueryChanged(value));
                    setState(() {});
                  },
                  onSubmitted: (value) {
                    context.read<SearchBloc>().add(SearchQueryChanged(value));
                  },
                ),
              ),
            ),
            BlocBuilder<SearchBloc, SearchState>(builder: _buildCategoryChips),
            SizedBox(height: spacing.sm),
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state.isLoading && state.results.isEmpty) {
                    return Center(
                      child: Semantics(
                        liveRegion: true,
                        label: l10n.loadingLabel,
                        child: CircularProgressIndicator.adaptive(
                          key: const Key('discover_loading_indicator'),
                          semanticsLabel: l10n.loadingLabel,
                        ),
                      ),
                    );
                  }

                  if (state.results.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        final bloc = context.read<SearchBloc>()
                          ..add(const SearchRefreshed());
                        await bloc.stream.firstWhere(
                          (s) => s.status != SearchStatus.loading,
                        );
                      },
                      child: _buildEmptyState(context, state),
                    );
                  }

                  final header = state.isSearching
                      ? l10n.discoverResultsHeader
                      : switch (state.category) {
                          DiscoverCategory.trending => 'Trending Shows',
                          DiscoverCategory.popular =>
                            l10n.discoverPopularHeader,
                          DiscoverCategory.onTheAir => 'On the Air',
                          DiscoverCategory.anime => 'Anime Series',
                        };

                  return RefreshIndicator(
                    onRefresh: () async {
                      final bloc = context.read<SearchBloc>()
                        ..add(const SearchRefreshed());
                      await bloc.stream.firstWhere(
                        (s) => s.status != SearchStatus.loading,
                      );
                    },
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final gridLayout = _computeGridLayout(
                          context,
                          constraints.maxWidth,
                        );

                        return CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsetsDirectional.only(
                                start: gridLayout.spacing,
                                end: gridLayout.spacing,
                                bottom: spacing.sm,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    header,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: context.colorScheme.onSurface,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: gridLayout.spacing,
                              ),
                              sliver: SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: gridLayout.crossAxisCount,
                                      mainAxisSpacing: gridLayout.spacing,
                                      crossAxisSpacing: gridLayout.spacing,
                                      mainAxisExtent: gridLayout.mainAxisExtent,
                                    ),
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final show = state.results[index];
                                  final posterUrl = TmdbImageResolver.posterUrl(
                                    show.posterPath,
                                    size: TmdbPosterSize.w342,
                                  );

                                  return FrameShowCard(
                                    key: Key('show_card_${show.id}'),
                                    title: show.title,
                                    imageUrl: posterUrl,
                                    subtitle: show.firstAirDate,
                                    isAnime: show.isAnime,
                                    animeBadgeLabel: l10n.animeBadgeLabel,
                                    airStatus: _resolveAirStatus(show),
                                    airStatusLabel: _resolveAirStatusLabel(
                                      l10n,
                                      show,
                                    ),
                                    isConcluded: show.isConcluded,
                                    width: gridLayout.cellWidth,
                                    onTap: () =>
                                        widget.onShowTap(show.seriesId),
                                    imageBuilder: widget.cardImageBuilder,
                                  );
                                }, childCount: state.results.length),
                              ),
                            ),
                            if (state.isLoadingMore)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: spacing.allMd,
                                  child: Center(
                                    child: Semantics(
                                      liveRegion: true,
                                      label: l10n.loadingLabel,
                                      child: CircularProgressIndicator.adaptive(
                                        key: const Key(
                                          'discover_loading_more_indicator',
                                        ),
                                        semanticsLabel: l10n.loadingLabel,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            SliverPadding(
                              padding: EdgeInsetsDirectional.only(
                                bottom: spacing.lg,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: isSelected,
      avatar: Icon(icon, size: 16),
      label: Text(label),
      onSelected: onSelected,
    );
  }
}

class _SearchGridLayout {
  const new({
    required this.crossAxisCount,
    required this.spacing,
    required this.cellWidth,
    required this.mainAxisExtent,
  });

  final int crossAxisCount;
  final double spacing;
  final double cellWidth;
  final double mainAxisExtent;
}

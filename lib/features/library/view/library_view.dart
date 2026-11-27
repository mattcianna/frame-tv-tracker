import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/library/bloc/library_bloc.dart';
import 'package:frame/features/library/models/library_helpers.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:intl/intl.dart';
import 'package:library_repository/library_repository.dart';

/// Presentation component displaying the user's personal TV & Anime library.
class LibraryView extends StatefulWidget {
  /// Creates a [LibraryView].
  const new({
    required this.uid,
    required this.profileId,
    this.profiles = const [],
    this.activeProfile,
    this.onProfileSelected,
    this.onManageProfilesTap,
    this.onShowTap,
    this.onDiscoverTap,
    super.key,
  });

  /// User UID.
  final String uid;

  /// Active profile ID.
  final String profileId;

  /// Optional injected household profiles list.
  final List<HouseholdProfile> profiles;

  /// Optional injected active household profile.
  final HouseholdProfile? activeProfile;

  /// Callback when a different profile is selected.
  final ValueChanged<String>? onProfileSelected;

  /// Callback when user taps Manage Profiles.
  final VoidCallback? onManageProfilesTap;

  /// Callback when a show card is tapped.
  final ValueChanged<String>? onShowTap;

  /// Callback when discover action is tapped from empty state.
  final VoidCallback? onDiscoverTap;

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryGridLayout {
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

class _LibraryViewState extends State<LibraryView> {
  late final TextEditingController _searchController;
  bool _isCompletedExpanded = true;
  bool _isOnHoldDroppedExpanded = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  _LibraryGridLayout _computeGridLayout(
    BuildContext context,
    double width, {
    bool hasQuickAction = false,
  }) {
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
        56.0 + ((effectiveScale >= 1.3 ? 116.0 : 88.0) * effectiveScale);
    final quickActionHeight = hasQuickAction
        ? (28.0 + (64.0 * effectiveScale))
        : 0.0;
    final mainAxisExtent =
        (cellWidth * 1.5) + metadataHeight + quickActionHeight;

    return _LibraryGridLayout(
      crossAxisCount: crossAxisCount,
      spacing: spacing,
      cellWidth: cellWidth,
      mainAxisExtent: mainAxisExtent,
    );
  }

  Future<void> _handleRefresh(BuildContext context) async {
    final bloc = context.read<LibraryBloc>()
      ..add(const LibraryRefreshRequested());
    await bloc.stream.firstWhere((state) => !state.isRefreshing);
  }

  void _openProfileSwitcher(BuildContext context, LibraryState state) {
    final l10n = context.l10n;
    final effectiveProfiles = state.householdProfiles.isNotEmpty
        ? state.householdProfiles
        : widget.profiles;

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (bottomSheetContext) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.switchProfileTitle,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (effectiveProfiles.isEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Text(
                        l10n.profilesTitle,
                        style: context.textTheme.bodyMedium,
                      ),
                    )
                  else
                    ...effectiveProfiles.map((profile) {
                      final isCurrent = profile.profileId == state.profileId;
                      final avatarColor = parseProfileAvatarColor(
                        profile.avatarColor,
                      );

                      return InkWell(
                        onTap: () {
                          Navigator.of(bottomSheetContext).pop();
                          context.read<LibraryBloc>().add(
                            LibraryProfileSelected(profile.profileId),
                          );
                          widget.onProfileSelected?.call(profile.profileId);
                        },
                        borderRadius: BorderRadiusDirectional.circular(12)
                            .resolve(Directionality.of(context)),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              FrameProfileAvatar(
                                name: profile.name,
                                avatarColor: avatarColor,
                                avatarIconKey: profile.avatarIcon,
                                isKids: profile.isKids,
                                isSelected: isCurrent,
                                size: 40,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      profile.name,
                                      style: context.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: isCurrent
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                    ),
                                    if (profile.isKids) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Kids',
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: context
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isCurrent)
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: context.frameColors.watching,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const Key('library_manage_profiles_button'),
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l10n.manageProfilesButton),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(kFrameMinTouchTarget),
                    ),
                    onPressed: () {
                      Navigator.of(bottomSheetContext).pop();
                      widget.onManageProfilesTap?.call();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<LibraryBloc, LibraryState>(
      listenWhen: (previous, current) =>
          previous.quickMarkFeedback != current.quickMarkFeedback &&
          current.quickMarkFeedback != null,
      listener: (context, state) {
        final feedback = state.quickMarkFeedback;
        if (feedback == null) return;

        final message = feedback.isError
            ? l10n.genericErrorTitle
            : l10n.homeQuickMarkWatchedSuccess(
                feedback.seriesTitle,
                feedback.episodeKey,
              );

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));

        if (Theme.of(context).platform == TargetPlatform.iOS ||
            Theme.of(context).platform == TargetPlatform.macOS) {
          unawaited(
            SemanticsService.sendAnnouncement(
              View.of(context),
              message,
              Directionality.of(context),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: 64,
          leading: BlocBuilder<LibraryBloc, LibraryState>(
            builder: (context, state) {
              final active = state.activeProfile ?? widget.activeProfile;
              final name = active?.name ?? 'Profile';
              final avatarColor = active != null
                  ? parseProfileAvatarColor(active.avatarColor)
                  : context.frameColors.watching;
              final iconKey = active?.avatarIcon;
              final isKids = active?.isKids ?? false;

              return Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: FrameProfileAvatar(
                    key: const Key('library_profile_switcher_pill'),
                    name: name,
                    avatarColor: avatarColor,
                    avatarIconKey: iconKey,
                    isKids: isKids,
                    isSelected: true,
                    size: 36,
                    semanticsLabel: l10n.profileAvatarSemantics(name),
                    onTap: () => _openProfileSwitcher(context, state),
                  ),
                ),
              );
            },
          ),
          title: Text(l10n.libraryTitle),
          actions: [
            IconButton(
              key: const Key('library_refresh_button'),
              icon: const Icon(Icons.refresh_rounded),
              tooltip: l10n.refreshTooltip,
              onPressed: () => unawaited(_handleRefresh(context)),
            ),
          ],
        ),
        body: Column(
          children: [
            // Search filter bar
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
              child: TextField(
                key: const Key('library_search_field'),
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: l10n.librarySearchHint,
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  hintText: l10n.librarySearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        tooltip: l10n.clearSearchTooltip,
                        onPressed: () {
                          _searchController.clear();
                          context.read<LibraryBloc>().add(
                            const LibrarySearchQueryChanged(''),
                          );
                        },
                      );
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadiusDirectional.circular(12)
                        .resolve(Directionality.of(context)),
                  ),
                ),
                onChanged: (value) {
                  context.read<LibraryBloc>().add(
                    LibrarySearchQueryChanged(value),
                  );
                },
              ),
            ),

            // Media type filter chips (All, TV Series, Anime)
            BlocBuilder<LibraryBloc, LibraryState>(
              buildWhen: (previous, current) =>
                  previous.mediaTypeFilter != current.mediaTypeFilter,
              builder: (context, state) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                  ),
                  child: Row(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: kFrameMinTouchTarget,
                          minHeight: kFrameMinTouchTarget,
                        ),
                        child: FilterChip(
                          key: const Key('library_media_filter_all'),
                          selected:
                              state.mediaTypeFilter ==
                              LibraryMediaTypeFilter.all,
                          label: Text(l10n.statusAll),
                          onSelected: (_) {
                            context.read<LibraryBloc>().add(
                              const LibraryMediaTypeFilterChanged(
                                LibraryMediaTypeFilter.all,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        key: const Key('library_media_filter_tv'),
                        selected:
                            state.mediaTypeFilter == LibraryMediaTypeFilter.tv,
                        label: const Text('TV Series'),
                        onSelected: (_) {
                          context.read<LibraryBloc>().add(
                            const LibraryMediaTypeFilterChanged(
                              LibraryMediaTypeFilter.tv,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        key: const Key('library_media_filter_anime'),
                        selected:
                            state.mediaTypeFilter ==
                            LibraryMediaTypeFilter.anime,
                        label: Text(l10n.animeBadgeLabel),
                        onSelected: (_) {
                          context.read<LibraryBloc>().add(
                            const LibraryMediaTypeFilterChanged(
                              LibraryMediaTypeFilter.anime,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 6),

            // Status filter chips (All + 5 WatchStatus chips)
            BlocBuilder<LibraryBloc, LibraryState>(
              buildWhen: (previous, current) =>
                  previous.selectedStatus != current.selectedStatus,
              builder: (context, state) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                  ),
                  child: Row(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kFrameMinTouchTarget,
                          minWidth: kFrameMinTouchTarget,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.center,
                          child: FilterChip(
                            key: const Key('library_filter_all'),
                            selected: state.selectedStatus == null,
                            label: Text(l10n.statusAll),
                            onSelected: (_) {
                              context.read<LibraryBloc>().add(
                                const LibraryStatusFilterChanged(null),
                              );
                            },
                          ),
                        ),
                      ),
                      for (final status in WatchStatus.values) ...[
                        const SizedBox(width: 8),
                        FrameStatusChip(
                          key: Key('library_filter_${status.name}'),
                          status: status.toFrameWatchStatus(),
                          label: localizedWatchStatus(l10n, status),
                          semanticsLabel: l10n.statusChipSemantics(
                            localizedWatchStatus(l10n, status),
                          ),
                          isSelected: state.selectedStatus == status,
                          onTap: () {
                            final newStatus = state.selectedStatus == status
                                ? null
                                : status;
                            context.read<LibraryBloc>().add(
                              LibraryStatusFilterChanged(newStatus),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),

            // Main scrollable area
            Expanded(
              child: BlocBuilder<LibraryBloc, LibraryState>(
                builder: (context, state) {
                  if (state.status == LibraryStatus.loading &&
                      state.allEntries.isEmpty) {
                    return Center(
                      child: Semantics(
                        liveRegion: true,
                        label: l10n.loadingLabel,
                        child: const CircularProgressIndicator.adaptive(),
                      ),
                    );
                  }

                  if (state.status == LibraryStatus.failure &&
                      state.allEntries.isEmpty) {
                    return FrameEmptyState(
                      title: l10n.genericErrorTitle,
                      description: state.errorMessage ?? '',
                      actionLabel: l10n.retryAction,
                      onActionPressed: () {
                        context.read<LibraryBloc>().add(
                          LibraryStarted(
                            uid: widget.uid,
                            profileId: widget.profileId,
                          ),
                        );
                      },
                    );
                  }

                  if (state.isLibraryEmpty) {
                    return FrameEmptyState(
                      imageAssetPath: 'assets/illustrations/empty_library.png',
                      title: l10n.libraryEmptyTitle,
                      description: l10n.libraryEmptyDescription,
                      actionLabel: l10n.libraryEmptyAction,
                      onActionPressed: widget.onDiscoverTap,
                    );
                  }

                  if (state.isHomeSectionsView) {
                    final countdown = state.countdownEntries;
                    final toWatch = state.toWatchEntries;
                    final caughtUp = state.caughtUpEntries;
                    final completed = state.completedEntries;
                    final onHoldDropped = state.onHoldDroppedEntries;

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final toWatchLayout = _computeGridLayout(
                          context,
                          constraints.maxWidth,
                          hasQuickAction: toWatch.isNotEmpty,
                        );
                        final baseLayout = _computeGridLayout(
                          context,
                          constraints.maxWidth,
                        );

                        return RefreshIndicator.adaptive(
                          onRefresh: () => _handleRefresh(context),
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              // 0. Countdown Section (airs soonest)
                              if (countdown.isNotEmpty) ...[
                                SliverToBoxAdapter(
                                  child: _buildSectionHeader(
                                    context,
                                    headerKey: const Key(
                                      'home_section_countdown',
                                    ),
                                    title: l10n.homeSectionCountdown,
                                    count: countdown.length,
                                  ),
                                ),
                                SliverToBoxAdapter(
                                  child: _buildCountdownSection(
                                    context,
                                    entries: countdown,
                                  ),
                                ),
                              ],

                              // 1. To Watch Section
                              SliverToBoxAdapter(
                                child: _buildSectionHeader(
                                  context,
                                  headerKey: const Key('home_section_to_watch'),
                                  title: l10n.homeSectionWatching,
                                  count: toWatch.length,
                                ),
                              ),
                              if (toWatch.isEmpty)
                                SliverToBoxAdapter(
                                  child: _buildUpToDateBanner(context),
                                )
                              else
                                _buildToWatchSliverGrid(
                                  context,
                                  entries: toWatch,
                                  layout: toWatchLayout,
                                  markingIds: state.markingWatchedSeriesIds,
                                ),

                              // 2. Caught Up Section
                              if (caughtUp.isNotEmpty) ...[
                                SliverToBoxAdapter(
                                  child: _buildSectionHeader(
                                    context,
                                    headerKey: const Key(
                                      'home_section_caught_up',
                                    ),
                                    title: l10n.homeSectionCaughtUp,
                                    count: caughtUp.length,
                                  ),
                                ),
                                _buildCaughtUpSliverGrid(
                                  context,
                                  entries: caughtUp,
                                  layout: baseLayout,
                                ),
                              ],

                              // 3. Completed Section (collapsible)
                              if (completed.isNotEmpty) ...[
                                SliverToBoxAdapter(
                                  child: _buildCollapsibleSectionHeader(
                                    context,
                                    headerKey: const Key(
                                      'home_section_completed',
                                    ),
                                    title: l10n.homeSectionCompleted,
                                    count: completed.length,
                                    isExpanded: _isCompletedExpanded,
                                    onToggle: () {
                                      setState(() {
                                        _isCompletedExpanded =
                                            !_isCompletedExpanded;
                                      });
                                    },
                                  ),
                                ),
                                if (_isCompletedExpanded)
                                  _buildFilteredSliverGrid(
                                    context,
                                    entries: completed,
                                    layout: baseLayout,
                                  ),
                              ],

                              // 4. On Hold / Dropped Section (collapsible)
                              if (onHoldDropped.isNotEmpty) ...[
                                SliverToBoxAdapter(
                                  child: _buildCollapsibleSectionHeader(
                                    context,
                                    headerKey: const Key(
                                      'home_section_on_hold_dropped',
                                    ),
                                    title: l10n.homeSectionOnHoldDropped,
                                    count: onHoldDropped.length,
                                    isExpanded: _isOnHoldDroppedExpanded,
                                    onToggle: () {
                                      setState(() {
                                        _isOnHoldDroppedExpanded =
                                            !_isOnHoldDroppedExpanded;
                                      });
                                    },
                                  ),
                                ),
                                if (_isOnHoldDroppedExpanded)
                                  _buildFilteredSliverGrid(
                                    context,
                                    entries: onHoldDropped,
                                    layout: baseLayout,
                                  ),
                              ],

                              const SliverToBoxAdapter(
                                child: SizedBox(height: 32),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }

                  // Filtered View
                  if (state.isFilterEmpty) {
                    return FrameEmptyState(
                      title: l10n.libraryFilterEmptyTitle,
                      description: l10n.libraryFilterEmptyDescription,
                      actionLabel: l10n.libraryClearFilters,
                      onActionPressed: () {
                        _searchController.clear();
                        context.read<LibraryBloc>()
                          ..add(const LibrarySearchQueryChanged(''))
                          ..add(const LibraryStatusFilterChanged(null))
                          ..add(
                            const LibraryMediaTypeFilterChanged(
                              LibraryMediaTypeFilter.all,
                            ),
                          );
                      },
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final layout = _computeGridLayout(
                        context,
                        constraints.maxWidth,
                      );
                      return RefreshIndicator.adaptive(
                        onRefresh: () => _handleRefresh(context),
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            _buildFilteredSliverGrid(
                              context,
                              entries: state.filteredEntries,
                              layout: layout,
                            ),
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 32),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _formatAirDateCalendar(BuildContext context, String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return null;
    final parsed = DateTime.tryParse(rawDate.trim());
    if (parsed == null) return null;
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat.yMMMd(locale).format(parsed.toLocal());
    } on Object catch (_) {
      final y = parsed.year;
      final m = parsed.month.toString().padLeft(2, '0');
      final d = parsed.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }
  }

  Widget _buildCountdownSection(
    BuildContext context, {
    required List<LibraryEntry> entries,
  }) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            () {
              final entry = entries[i];
              final airDate = entry.nextAirDate!;
              final countdownInfo = formatCountdownDisplay(l10n, airDate);
              final targetLabel = formatAirTargetLabel(
                l10n,
                entry.nextAirLabel,
              );
              final posterUrl = resolvePosterUrl(entry.posterPath);
              final formattedDate = _formatAirDateCalendar(context, airDate);
              final semanticParts = <String>[
                entry.title,
                if (entry.isAnime) l10n.animeBadgeLabel,
                if (targetLabel != null && targetLabel.isNotEmpty) targetLabel,
                countdownInfo.label,
                if (formattedDate != null && formattedDate.isNotEmpty)
                  formattedDate,
              ];

              return FrameCountdownCard(
                key: Key('countdown_card_${entry.seriesId}'),
                title: entry.title,
                countdownLabel: countdownInfo.label,
                isToday: countdownInfo.isToday,
                episodeOrSeasonLabel: targetLabel,
                formattedDateLabel: formattedDate,
                imageUrl: posterUrl,
                isAnime: entry.isAnime,
                animeBadgeLabel: l10n.animeBadgeLabel,
                semanticsLabel: semanticParts.join(', '),
                onTap: () => widget.onShowTap?.call(entry.seriesId),
              );
            }(),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required Key headerKey,
    required String title,
    required int count,
  }) {
    return Semantics(
      header: true,
      child: Padding(
        key: headerKey,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 8),
        child: Row(
          children: [
            Flexible(
              child: Text(
                title,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadiusDirectional.circular(12)
                    .resolve(Directionality.of(context)),
              ),
              child: Text(
                '$count',
                style: context.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleSectionHeader(
    BuildContext context, {
    required Key headerKey,
    required String title,
    required int count,
    required bool isExpanded,
    required VoidCallback onToggle,
  }) {
    return Semantics(
      header: true,
      button: true,
      expanded: isExpanded,
      child: InkWell(
        key: headerKey,
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadiusDirectional.circular(12)
                            .resolve(Directionality.of(context)),
                      ),
                      child: Text(
                        '$count',
                        style: context.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpToDateBanner(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainer,
          borderRadius: BorderRadiusDirectional.circular(12)
              .resolve(Directionality.of(context)),
          border: Border.all(color: context.frameColors.cinemaBorder),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: context.frameColors.completed,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeUpToDateTitle,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    l10n.homeUpToDateDescription,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToWatchSliverGrid(
    BuildContext context, {
    required List<LibraryEntry> entries,
    required _LibraryGridLayout layout,
    required Set<String> markingIds,
  }) {
    final l10n = context.l10n;

    return SliverPadding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: layout.spacing),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: layout.crossAxisCount,
          crossAxisSpacing: layout.spacing,
          mainAxisSpacing: layout.spacing,
          mainAxisExtent: layout.mainAxisExtent,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final entry = entries[index];
          final nextEpKey = calculateNextEpisodeKey(entry);
          final unwatched = calculateUnwatchedCount(entry);
          final progress = calculateProgressFraction(entry);
          final isMarking = markingIds.contains(entry.seriesId);

          final quickActionButton = ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kFrameMinTouchTarget),
            child: FilledButton.tonalIcon(
              key: Key('quick_watch_button_${entry.seriesId}'),
              onPressed: isMarking
                  ? null
                  : () {
                      context.read<LibraryBloc>().add(
                        LibraryQuickMarkNextWatchedRequested(entry),
                      );
                    },
              icon: isMarking
                  ? Semantics(
                      liveRegion: true,
                      label: l10n.loadingLabel,
                      child: const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  : const Icon(Icons.play_circle_outline_rounded, size: 18),
              label: Text(
                l10n.homeQuickMarkWatchedLabel(nextEpKey),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );

          return FrameShowCard(
            key: Key('show_card_${entry.seriesId}'),
            title: entry.title,
            imageUrl: resolvePosterUrl(entry.posterPath),
            subtitle: entry.latestKnownEpisodeName ?? entry.originalTitle,
            isAnime: entry.isAnime,
            animeBadgeLabel: l10n.animeBadgeLabel,
            airStatus: _resolveAirStatus(entry),
            airStatusLabel: _resolveAirStatusLabel(l10n, entry),
            isConcluded: entry.isSeriesConcluded,
            unwatchedCount: unwatched,
            progress: progress,
            width: layout.cellWidth,
            onTap: () => widget.onShowTap?.call(entry.seriesId),
            footerAction: quickActionButton,
          );
        }, childCount: entries.length),
      ),
    );
  }

  Widget _buildCaughtUpSliverGrid(
    BuildContext context, {
    required List<LibraryEntry> entries,
    required _LibraryGridLayout layout,
  }) {
    final l10n = context.l10n;

    return SliverPadding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: layout.spacing),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: layout.crossAxisCount,
          crossAxisSpacing: layout.spacing,
          mainAxisSpacing: layout.spacing,
          mainAxisExtent: layout.mainAxisExtent,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final entry = entries[index];
          return FrameShowCard(
            key: Key('caught_up_card_${entry.seriesId}'),
            title: entry.title,
            imageUrl: resolvePosterUrl(entry.posterPath),
            subtitle: entry.originalTitle,
            isAnime: entry.isAnime,
            animeBadgeLabel: l10n.animeBadgeLabel,
            airStatus: _resolveAirStatus(entry),
            airStatusLabel: _resolveAirStatusLabel(l10n, entry),
            isConcluded: entry.isSeriesConcluded,
            progress: 1,
            width: layout.cellWidth,
            onTap: () => widget.onShowTap?.call(entry.seriesId),
          );
        }, childCount: entries.length),
      ),
    );
  }

  Widget _buildFilteredSliverGrid(
    BuildContext context, {
    required List<LibraryEntry> entries,
    required _LibraryGridLayout layout,
  }) {
    final l10n = context.l10n;

    return SliverPadding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: layout.spacing),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: layout.crossAxisCount,
          crossAxisSpacing: layout.spacing,
          mainAxisSpacing: layout.spacing,
          mainAxisExtent: layout.mainAxisExtent,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final entry = entries[index];
          final unwatched = calculateUnwatchedCount(entry);
          final progress = calculateProgressFraction(entry);

          return FrameShowCard(
            key: Key('library_card_${entry.seriesId}'),
            title: entry.title,
            imageUrl: resolvePosterUrl(entry.posterPath),
            subtitle: entry.originalTitle,
            isAnime: entry.isAnime,
            animeBadgeLabel: l10n.animeBadgeLabel,
            airStatus: _resolveAirStatus(entry),
            airStatusLabel: _resolveAirStatusLabel(l10n, entry),
            isConcluded: entry.isSeriesConcluded,
            statusChip: FrameStatusChip(
              status: entry.status.toFrameWatchStatus(),
              label: localizedWatchStatus(l10n, entry.status),
            ),
            unwatchedCount: unwatched,
            progress: progress,
            width: layout.cellWidth,
            onTap: () => widget.onShowTap?.call(entry.seriesId),
          );
        }, childCount: entries.length),
      ),
    );
  }

  String? _resolveAirStatusLabel(AppLocalizations l10n, LibraryEntry entry) {
    if (entry.seriesStatus == null || entry.seriesStatus!.isEmpty) return null;
    if (entry.isSeriesConcluded) return l10n.airStatusConcluded;
    if (entry.isSeriesUnclear) return l10n.airStatusUnclear;
    if (entry.isSeriesOngoing) return l10n.airStatusOngoing;
    return null;
  }

  FrameAirStatus? _resolveAirStatus(LibraryEntry entry) {
    if (entry.seriesStatus == null || entry.seriesStatus!.isEmpty) return null;
    if (entry.isSeriesConcluded) return FrameAirStatus.concluded;
    if (entry.isSeriesUnclear) return FrameAirStatus.unclear;
    if (entry.isSeriesOngoing) return FrameAirStatus.ongoing;
    return null;
  }
}

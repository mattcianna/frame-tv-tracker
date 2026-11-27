import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/library/models/library_helpers.dart';
import 'package:frame/features/show_progress/bloc/show_detail_bloc.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';
import 'package:url_launcher/url_launcher.dart';

/// Presentation component displaying TV / Anime details, seasons,
/// episodes, and progress tracking controls.
class ShowDetailView extends StatelessWidget {
  /// Creates a [ShowDetailView].
  const new({this.highlightEpisode, this.onBackFallback, super.key});

  /// Optional episode key to visually emphasize or scroll to.
  final String? highlightEpisode;

  /// Callback when back button is pressed if navigator cannot pop.
  final VoidCallback? onBackFallback;

  Future<void> _launchTrailer(BuildContext context, String videoKey) async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=$videoKey');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.trailerUnavailable)),
          );
        }
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.trailerUnavailable)),
        );
      }
    }
  }

  void _openStatusPicker(BuildContext context, ShowDetailState state) {
    final l10n = context.l10n;
    final currentStatus = state.watchStatus;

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
                    l10n.changeStatus,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...WatchStatus.values.map((status) {
                    final isSelected = currentStatus == status;
                    final show = state.show;
                    final isConcluded = show?.isConcluded ?? false;
                    final isOngoing = show?.isOngoing ?? false;
                    final isAllAiredWatched =
                        state.airedRegularEpisodes.isNotEmpty &&
                        state.airedRegularEpisodes.every(
                          (e) => state.watchedEpisodes.contains(e.episodeKey),
                        );

                    var isEnabled = true;
                    String? hintText;

                    if (status == WatchStatus.completed && isOngoing) {
                      isEnabled = false;
                      hintText = l10n.statusCompletedConcludedOnlyHint;
                    } else if (status == WatchStatus.watching &&
                        isConcluded &&
                        isAllAiredWatched) {
                      isEnabled = false;
                      hintText = l10n.statusWatchingAutoCompletedHint;
                    }

                    return ListTile(
                      enabled: isEnabled,
                      leading: FrameStatusChip(
                        status: status.toFrameWatchStatus(),
                        label: localizedWatchStatus(l10n, status),
                        isSelected: isSelected,
                      ),
                      subtitle: hintText != null
                          ? Text(
                              hintText,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            )
                          : null,
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: context.frameColors.watching,
                            )
                          : null,
                      onTap: isEnabled
                          ? () {
                              Navigator.of(bottomSheetContext).pop();
                              context.read<ShowDetailBloc>().add(
                                ShowDetailStatusChanged(status),
                              );
                            }
                          : null,
                    );
                  }),
                  if (state.isInLibrary) ...[
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: context.colorScheme.error,
                      ),
                      title: Text(
                        l10n.removeFromLibrary,
                        style: TextStyle(color: context.colorScheme.error),
                      ),
                      onTap: () {
                        Navigator.of(bottomSheetContext).pop();
                        _showRemoveConfirmationDialog(context);
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(bottomSheetContext).pop(),
                    child: Text(l10n.cancelAction),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showRemoveConfirmationDialog(BuildContext context) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(l10n.removeFromLibraryConfirmTitle),
            content: Text(l10n.removeFromLibraryConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancelAction),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: context.colorScheme.error,
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.read<ShowDetailBloc>().add(
                    const ShowDetailRemovedFromLibrary(),
                  );
                },
                child: Text(l10n.removeAction),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<ShowDetailBloc, ShowDetailState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        if (state.errorMessage != null) {
          final message = state.errorMessage == 'NO_AIRED_EPISODES'
              ? l10n.noAiredEpisodesNotice
              : state.errorMessage!;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: l10n.closeAction,
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  onBackFallback?.call();
                }
              },
            ),
            title: Text(
              state.show?.title ?? l10n.seriesDetailTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                key: const Key('show_detail_refresh_button'),
                icon: const Icon(Icons.refresh_rounded),
                tooltip: l10n.refreshTooltip,
                onPressed: () {
                  context.read<ShowDetailBloc>().add(
                    const ShowDetailRefreshed(),
                  );
                },
              ),
            ],
          ),
          body: _buildBody(context, state),
          bottomSheet: state.pendingBulkEpisode != null
              ? FrameBulkWatchSheet(
                  targetEpisodeKey: state.pendingBulkEpisode!.displayEpisodeKey,
                  affectedCount: state.pendingBulkEpisodeKeys.length,
                  titleText: l10n.bulkWatchSheetTitle,
                  messageText: l10n.bulkWatchSheetMessage(
                    state.pendingBulkEpisode!.displayEpisodeKey,
                    state.pendingBulkEpisodeKeys.length,
                  ),
                  confirmButtonText: l10n.bulkWatchSheetConfirm(
                    state.pendingBulkEpisodeKeys.length,
                  ),
                  cancelButtonText: l10n.cancelAction,
                  isLoading: state.isBulkActionLoading,
                  onConfirm: () {
                    context.read<ShowDetailBloc>().add(
                      const ShowDetailBulkPreviousConfirmed(),
                    );
                  },
                  onCancel: () {
                    context.read<ShowDetailBloc>().add(
                      const ShowDetailBulkPreviousDismissed(),
                    );
                  },
                )
              : null,
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ShowDetailState state) {
    final l10n = context.l10n;

    if (state.status == ShowDetailStatus.loading && state.show == null) {
      return Center(
        child: Semantics(
          liveRegion: true,
          label: l10n.loadingLabel,
          child: const CircularProgressIndicator.adaptive(),
        ),
      );
    }

    if (state.status == ShowDetailStatus.failure && state.show == null) {
      return FrameEmptyState(
        title: l10n.genericErrorTitle,
        description: state.errorMessage ?? '',
        actionLabel: l10n.retryAction,
        onActionPressed: () {
          context.read<ShowDetailBloc>().add(
            ShowDetailStarted(
              seriesId: state.seriesId,
              uid: state.uid,
              profileId: state.profileId,
              preferredContentLocale: state.preferredContentLocale,
              watchRegion: state.watchRegion,
            ),
          );
        },
      );
    }

    final show = state.show;
    if (show == null) return const SizedBox.shrink();

    final trailerKey = show.trailers.isNotEmpty
        ? show.trailers.first.key
        : null;

    // Status chip or Add to Library button
    final Widget statusWidget;
    if (state.isInLibrary && state.watchStatus != null) {
      statusWidget = FrameStatusChip(
        key: const Key('show_status_chip'),
        status: state.watchStatus!.toFrameWatchStatus(),
        label: localizedWatchStatus(l10n, state.watchStatus!),
        onTap: () => _openStatusPicker(context, state),
      );
    } else {
      statusWidget = ActionChip(
        key: const Key('add_to_library_chip'),
        avatar: const Icon(Icons.add_rounded, size: 18),
        label: Text(l10n.addToLibrary),
        onPressed: () {
          context.read<ShowDetailBloc>().add(const ShowDetailAddedToLibrary());
        },
      );
    }

    // Watch providers for region
    final providers =
        show.watchProviders?.flatrate ??
        show.watchProvidersByCountry[state.watchRegion]?.flatrate ??
        const [];
    final providerWidgets = providers.take(4).map((provider) {
      final logoUrl = TmdbImageResolver.logoUrl(
        provider.logoPath,
        size: TmdbLogoSize.w92,
      );
      return Tooltip(
        message: provider.providerName,
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsetsDirectional.only(end: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadiusDirectional.circular(6)
                .resolve(Directionality.of(context)),
            border: Border.all(color: context.frameColors.cinemaBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadiusDirectional.circular(6)
                .resolve(Directionality.of(context)),
            child: logoUrl != null
                ? Image.network(
                    logoUrl,
                    headers: kFrameUserAgentHeaders,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (ctx, err, stack) => ColoredBox(
                      color: context.colorScheme.surfaceContainerHigh,
                      child: const Icon(Icons.tv_rounded, size: 16),
                    ),
                  )
                : ColoredBox(
                    color: context.colorScheme.surfaceContainer,
                    child: const Icon(Icons.tv_rounded, size: 16),
                  ),
          ),
        ),
      );
    }).toList();

    // Next airing episode countdown chip
    Widget? airingChip;
    if (show.nextAiringEpisode != null) {
      final difference = show.nextAiringEpisode!.airingAtDateTime.difference(
        DateTime.now(),
      );
      if (!difference.isNegative) {
        final days = difference.inDays;
        final hours = difference.inHours % 24;
        airingChip = Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: context.frameColors.animeAccent.withValues(alpha: 0.15),
            borderRadius: BorderRadiusDirectional.circular(8)
                .resolve(Directionality.of(context)),
            border: Border.all(
              color: context.frameColors.animeAccent.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            l10n.nextEpisodeCountdown(
              '${show.nextAiringEpisode!.episode}',
              days,
              hours,
            ),
            style: context.textTheme.labelSmall?.copyWith(
              color: context.isDarkMode
                  ? context.frameColors.animeAccent
                  : const Color(0xFF9D174D),
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    // Air status indicator chip
    Widget? airStatusChip;
    if (show.status != null && show.status!.isNotEmpty) {
      final String? airStatusText;
      final Color bgColor;
      final Color textColor;
      final Border? chipBorder;

      if (show.isConcluded) {
        airStatusText = l10n.airStatusConcluded;
        bgColor = context.colorScheme.surfaceContainerHighest;
        textColor = context.colorScheme.onSurfaceVariant;
        chipBorder = Border.all(color: context.colorScheme.outlineVariant);
      } else if (show.isUnclear) {
        airStatusText = l10n.airStatusUnclear;
        bgColor = context.colorScheme.surfaceContainerHighest;
        textColor = context.colorScheme.onSurfaceVariant;
        chipBorder = Border.all(
          color: context.colorScheme.outlineVariant,
          width: 0.75,
        );
      } else if (show.isOngoing) {
        airStatusText = l10n.airStatusOngoing;
        bgColor = context.frameColors.watching.withValues(alpha: 0.15);
        textColor = context.isDarkMode
            ? context.frameColors.watching
            : const Color(0xFF92400E);
        chipBorder = Border.all(
          color: context.frameColors.watching.withValues(alpha: 0.4),
        );
      } else {
        airStatusText = null;
        bgColor = Colors.transparent;
        textColor = Colors.transparent;
        chipBorder = null;
      }

      if (airStatusText != null) {
        airStatusChip = Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadiusDirectional.circular(8)
                .resolve(Directionality.of(context)),
            border: chipBorder,
          ),
          child: Text(
            airStatusText,
            style: context.textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    // Next unwatched episode for Continue CTA
    final nextUnwatched = state.nextUnwatchedEpisode;
    final continueLabel = nextUnwatched != null
        ? l10n.continueEpisodeLabel(nextUnwatched.displayEpisodeKey)
        : null;

    final posterUrl = TmdbImageResolver.posterUrl(
      show.posterPath,
      size: TmdbPosterSize.w342,
    );

    final attributionParts = <String>[];
    if (show.studios.isNotEmpty) {
      attributionParts.add(show.studios.first);
    } else if (show.originCountry.isNotEmpty) {
      attributionParts.add(show.originCountry.join(', '));
    }
    if (show.numberOfEpisodes > 0) {
      attributionParts.add('${show.numberOfEpisodes} Ep.');
    }
    if (show.meanScore != null && show.meanScore! > 0) {
      attributionParts.add('${show.meanScore}% score');
    }

    final firstUnwatchedSeason = state.firstUnwatchedSeasonNumber;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Header
        SliverToBoxAdapter(
          child: FrameProgressHeader(
            watchedEpisodes: state.watchedRegularEpisodesCount,
            totalEpisodes: state.totalAiredEpisodesCount,
            title: show.title,
            originalTitle:
                show.nativeTitle ?? show.romajiTitle ?? show.originalTitle,
            attribution: attributionParts.isNotEmpty
                ? attributionParts.join(' • ')
                : null,
            posterImageUrl: posterUrl,
            statusChip: statusWidget,
            airStatusChip: airStatusChip,
            watchProviders: providerWidgets.isNotEmpty ? providerWidgets : null,
            onTrailerPressed: trailerKey != null
                ? () => unawaited(_launchTrailer(context, trailerKey))
                : null,
            airingCountdownChip: airingChip,
            continueEpisodeLabel: continueLabel,
            onContinuePressed: nextUnwatched != null
                ? () {
                    context.read<ShowDetailBloc>().add(
                      ShowDetailEpisodeToggled(
                        episode: nextUnwatched,
                        isWatched: true,
                      ),
                    );
                  }
                : null,
            progressFractionLabel:
                '${state.watchedRegularEpisodesCount} / ${state.totalAiredEpisodesCount} • ${state.progressPercentage}%',
          ),
        ),

        // Seasons & Episodes headline
        SliverToBoxAdapter(
          child: Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
              child: Text(
                l10n.seasonsAndEpisodesTitle,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        // Seasons Accordion List
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final season = state.seasons[index];
            final seasonEpisodes = season.episodes;
            final airedInSeason = seasonEpisodes
                .where(state.isEpisodeAired)
                .toList();
            final upcomingInSeason =
                seasonEpisodes.length - airedInSeason.length;
            final watchedInSeason = seasonEpisodes
                .where((e) => state.watchedEpisodes.contains(e.episodeKey))
                .length;
            final isAllWatched =
                airedInSeason.isNotEmpty &&
                airedInSeason.every(
                  (e) => state.watchedEpisodes.contains(e.episodeKey),
                );

            final seasonTitle = season.seasonNumber == 0
                ? l10n.specialsLabel
                : l10n.seasonLabel('${season.seasonNumber}');

            final isInitiallyExpanded =
                season.seasonNumber == firstUnwatchedSeason;

            final progressSummary = upcomingInSeason > 0
                ? l10n.seasonProgressAiredSummary(
                    watchedInSeason,
                    airedInSeason.length,
                    upcomingInSeason,
                  )
                : l10n.seasonProgressSummary(
                    watchedInSeason,
                    seasonEpisodes.length,
                  );

            return FrameSeasonTile(
              key: Key('season_tile_${season.seasonNumber}'),
              seasonTitle: seasonTitle,
              progressSummary: progressSummary,
              isAllWatched: isAllWatched,
              initiallyExpanded: isInitiallyExpanded,
              onMarkSeasonWatched: () {
                context.read<ShowDetailBloc>().add(
                  ShowDetailSeasonMarkedWatched(
                    season: season,
                    isWatched: !isAllWatched,
                  ),
                );
              },
              children: seasonEpisodes.map((episode) {
                final isEpWatched = state.watchedEpisodes.contains(
                  episode.episodeKey,
                );
                final isUpcoming = !state.isEpisodeAired(episode);
                final isHighlighted =
                    highlightEpisode == episode.episodeKey ||
                    highlightEpisode == episode.displayEpisodeKey;

                return Container(
                  key: Key('episode_row_${episode.episodeKey}'),
                  color: isHighlighted
                      ? context.colorScheme.primary.withValues(alpha: 0.1)
                      : null,
                  child: FrameEpisodeRow(
                    episodeKey: episode.displayEpisodeKey,
                    episodeNumber:
                        episode.displayEpisodeNumber ?? episode.episodeNumber,
                    absoluteEpisodeNumber: episode.absoluteEpisodeNumber,
                    title: episode.name,
                    airDate: episode.airDate,
                    runtime: episode.runtimeMinutes != null
                        ? '${episode.runtimeMinutes}m'
                        : null,
                    isWatched: isEpWatched,
                    isUpcoming: isUpcoming,
                    upcomingBadgeLabel: l10n.episodeUpcomingBadge,
                    onToggleWatched: () {
                      context.read<ShowDetailBloc>().add(
                        ShowDetailEpisodeToggled(
                          episode: episode,
                          isWatched: !isEpWatched,
                        ),
                      );
                    },
                    onMarkPreviousWatched: () {
                      context.read<ShowDetailBloc>().add(
                        ShowDetailBulkPreviousRequested(episode),
                      );
                    },
                    tapHint: l10n.episodeRowTapHint,
                    longPressHint: l10n.episodeRowLongPressHint,
                  ),
                );
              }).toList(),
            );
          }, childCount: state.seasons.length),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 64)),
      ],
    );
  }
}

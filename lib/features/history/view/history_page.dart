import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/history/bloc/history_cubit.dart';
import 'package:frame/features/history/bloc/history_state.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:library_repository/library_repository.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Page displaying a chronological timeline of user TV and anime watch history
/// events.
class HistoryPage extends StatelessWidget {
  /// Creates a [HistoryPage].
  const new({
    required this.uid,
    required this.profileId,
    this.onShowTap,
    super.key,
  });

  /// The user ID whose watch history is displayed.
  final String uid;

  /// The household profile ID whose watch history is displayed.
  final String profileId;

  /// Callback executed when a series item is tapped in the history feed.
  final ValueChanged<String>? onShowTap;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HistoryCubit(
        libraryRepository: context.read<LibraryRepository>(),
        uid: uid,
        profileId: profileId,
      ),
      child: HistoryView(onShowTap: onShowTap),
    );
  }
}

/// View rendering the watch history timeline, empty state, or loading
/// indicator.
class HistoryView extends StatelessWidget {
  /// Creates a [HistoryView].
  const new({this.onShowTap, super.key});

  /// Optional callback executed when a series item is tapped.
  final ValueChanged<String>? onShowTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.frameSpacing;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          switch (state.status) {
            case HistoryStatus.initial:
            case HistoryStatus.loading:
              return Center(
                child: Semantics(
                  liveRegion: true,
                  label: l10n.loadingLabel,
                  child: const CircularProgressIndicator.adaptive(),
                ),
              );
            case HistoryStatus.failure:
              return Center(
                child: FrameEmptyState(
                  title: l10n.genericErrorTitle,
                  description: state.errorMessage ?? '',
                  fallbackIcon: Icons.error_outline_rounded,
                  actionLabel: l10n.retryAction,
                  onActionPressed: () => context.read<HistoryCubit>().refresh(),
                ),
              );
            case HistoryStatus.loaded:
              if (state.events.isEmpty) {
                return Center(
                  child: FrameEmptyState(
                    title: l10n.historyEmptyTitle,
                    description: l10n.historyEmptyDescription,
                    fallbackIcon: Icons.history_rounded,
                  ),
                );
              }

              return ListView.separated(
                padding: EdgeInsetsDirectional.only(
                  start: spacing.md,
                  end: spacing.md,
                  top: spacing.sm,
                  bottom: spacing.xlg,
                ),
                itemCount: state.events.length,
                separatorBuilder: (context, index) =>
                    SizedBox(height: spacing.sm),
                itemBuilder: (context, index) {
                  final event = state.events[index];
                  return _HistoryEventCard(
                    event: event,
                    onTap: () {
                      if (onShowTap != null) {
                        onShowTap!(event.seriesId);
                      } else {
                        unawaited(context.push('/show/${event.seriesId}'));
                      }
                    },
                  );
                },
              );
          }
        },
      ),
    );
  }
}

class _HistoryEventCard extends StatelessWidget {
  const new({required this.event, required this.onTap});

  final WatchHistoryEvent event;
  final VoidCallback onTap;

  String _formatActionDescription(BuildContext context) {
    final l10n = context.l10n;
    switch (event.actionType) {
      case WatchHistoryActionType.episodeWatched:
        final episodeKey = event.episodeKeys.isNotEmpty
            ? event.episodeKeys.first
            : '';
        return l10n.historyActionEpisodeWatched(episodeKey, event.seriesTitle);
      case WatchHistoryActionType.seasonWatched:
        final season = event.seasonNumber ?? '1';
        return l10n.historyActionSeasonWatched(
          season,
          event.seriesTitle,
          event.episodesCount,
        );
      case WatchHistoryActionType.bulkPreviousWatched:
        return l10n.historyActionBulkWatched(
          event.episodesCount,
          event.seriesTitle,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;
    final l10n = context.l10n;
    final actionDescription = _formatActionDescription(context);
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final formattedDate = DateFormat.yMMMd(localeTag)
        .add_jm()
        .format(event.timestamp.toLocal());
    final animeTag = event.isAnime ? '${l10n.animeBadgeLabel}, ' : '';
    final semanticsLabel =
        '${event.seriesTitle}, $animeTag$actionDescription, $formattedDate';

    final posterUrl = TmdbImageResolver.posterUrl(
      event.posterPath,
      size: TmdbPosterSize.w185,
    );

    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsetsDirectional.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.circular(12)
              .resolve(Directionality.of(context)),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kFrameMinTouchTarget),
            child: Padding(
              padding: EdgeInsetsDirectional.all(spacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HistoryPosterThumbnail(posterUrl: posterUrl),
                  SizedBox(width: spacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            if (event.isAnime) ...[
                              Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: frameColors.animeAccent,
                                  borderRadius:
                                      BorderRadiusDirectional.circular(4)
                                          .resolve(Directionality.of(context)),
                                ),
                                child: Text(
                                  l10n.animeBadgeLabel,
                                  style: TextStyle(
                                    color: frameColors.onAnimeAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              SizedBox(width: spacing.xs),
                            ],
                            Expanded(
                              child: Text(
                                event.seriesTitle,
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing.xxs),
                        Text(
                          actionDescription,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: spacing.xxs),
                        Text(
                          formattedDate,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryPosterThumbnail extends StatelessWidget {
  const new({this.posterUrl});

  final String? posterUrl;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadiusDirectional.circular(8)
        .resolve(Directionality.of(context));

    if (posterUrl != null && posterUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          posterUrl!,
          width: 56,
          height: 84,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) =>
              _HistoryPosterFallback(borderRadius: borderRadius),
        ),
      );
    }

    return _HistoryPosterFallback(borderRadius: borderRadius);
  }
}

class _HistoryPosterFallback extends StatelessWidget {
  const new({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Container(
      width: 56,
      height: 84,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: borderRadius,
      ),
      child: Center(
        child: Icon(Icons.tv_rounded, color: colors.onSurfaceVariant, size: 28),
      ),
    );
  }
}

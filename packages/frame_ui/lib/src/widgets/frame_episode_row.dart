import 'package:flutter/material.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/extensions/build_context_extensions.dart';

/// Single episode list row with watched toggle, external TMDB/Watch link, and
/// bulk watch support.
///
/// Implements WCAG 2.2 AA >=48dp touch targets on all interactive controls
/// and reflows dynamically without clipping under 200% font scaling.
class FrameEpisodeRow extends StatelessWidget {
  /// Creates an instance of this widget.
  const new({
    required this.episodeKey,
    required this.onToggleWatched,
    this.episodeNumber,
    this.absoluteEpisodeNumber,
    this.title,
    this.airDate,
    this.runtime,
    this.isWatched = false,
    this.isUpcoming = false,
    this.upcomingBadgeLabel,
    this.onOpenExternal,
    this.onMarkPreviousWatched,
    this.externalIndicator = 'TMDB',
    this.markPreviousWatchedTooltip = 'Mark previous episodes as watched',
    this.openExternalTooltip = 'Open episode details on TMDB',
    this.markWatchedTooltip,
    this.markUnwatchedTooltip,
    this.toggleSemanticsLabel,
    this.openExternalSemanticsLabel,
    this.markPreviousWatchedSemanticsLabel,
    this.tapHint,
    this.longPressHint,
    super.key,
  });

  /// The canonical episode identifier (e.g. 'S1E5' or 'S0E2').
  final String episodeKey;

  /// Optional relative episode number (e.g. 5).
  final int? episodeNumber;

  /// Optional absolute episode number for anime (e.g. #142).
  final int? absoluteEpisodeNumber;

  /// Optional episode title (e.g. 'Ozymandias').
  final String? title;

  /// Optional formatted air date (e.g. 'Sep 15, 2013' or '2 days ago').
  final String? airDate;

  /// Optional episode duration (e.g. '47m').
  final String? runtime;

  /// Whether this episode has been marked as watched.
  final bool isWatched;

  /// Whether this episode is upcoming / unaired.
  final bool isUpcoming;

  /// Localized text for the upcoming badge pill (defaults to 'Unaired').
  final String? upcomingBadgeLabel;

  /// Callback executed when the watched state is toggled.
  final VoidCallback onToggleWatched;

  /// Callback executed to open external episode details (e.g. TMDB or stream).
  final VoidCallback? onOpenExternal;

  /// Callback executed to trigger bulk catch-up up to this episode.
  final VoidCallback? onMarkPreviousWatched;

  /// External service indicator text (defaults to 'TMDB').
  final String? externalIndicator;

  /// Tooltip message for the "Mark Previous as Watched" action.
  final String markPreviousWatchedTooltip;

  /// Tooltip message for the external link action.
  final String openExternalTooltip;

  /// Optional tooltip when marking episode as watched.
  final String? markWatchedTooltip;

  /// Optional tooltip when marking episode as unwatched.
  final String? markUnwatchedTooltip;

  /// Optional accessibility semantics label override for the toggle action.
  final String? toggleSemanticsLabel;

  /// Optional accessibility semantics label override for the external action.
  final String? openExternalSemanticsLabel;

  /// Optional accessibility semantics label override for mark previous action.
  final String? markPreviousWatchedSemanticsLabel;

  /// Optional accessibility hint for tapping the episode row.
  final String? tapHint;

  /// Optional accessibility hint for long-pressing the episode row.
  final String? longPressHint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;

    final metadataItems = <String>[
      if (absoluteEpisodeNumber != null) '#$absoluteEpisodeNumber',
      if (runtime != null && runtime!.isNotEmpty) runtime!,
      if (airDate != null && airDate!.isNotEmpty) airDate!,
      if (externalIndicator != null && externalIndicator!.isNotEmpty)
        externalIndicator!,
    ];

    final hasMetadata = metadataItems.isNotEmpty;
    final defaultToggleTooltip = isWatched
        ? (markUnwatchedTooltip ?? 'Mark episode unwatched')
        : (markWatchedTooltip ?? 'Mark episode watched');
    final effectiveToggleTooltip = toggleSemanticsLabel ?? defaultToggleTooltip;
    final effectiveOpenTooltip =
        openExternalSemanticsLabel ?? openExternalTooltip;
    final effectiveMarkPreviousTooltip =
        markPreviousWatchedSemanticsLabel ?? markPreviousWatchedTooltip;

    final toggleButton = IconButton(
      constraints: const BoxConstraints(
        minWidth: kFrameMinTouchTarget,
        minHeight: kFrameMinTouchTarget,
      ),
      icon: Icon(
        isWatched
            ? Icons.check_box_rounded
            : Icons.check_box_outline_blank_rounded,
        color: isWatched ? frameColors.watching : colors.onSurfaceVariant,
      ),
      onPressed: onToggleWatched,
      tooltip: effectiveToggleTooltip,
    );

    final openExternalButton = onOpenExternal != null
        ? IconButton(
            constraints: const BoxConstraints(
              minWidth: kFrameMinTouchTarget,
              minHeight: kFrameMinTouchTarget,
            ),
            icon: Icon(
              Icons.open_in_new_rounded,
              size: 20,
              color: colors.tertiary,
            ),
            tooltip: effectiveOpenTooltip,
            onPressed: onOpenExternal,
          )
        : null;

    final markPreviousButton = onMarkPreviousWatched != null
        ? IconButton(
            constraints: const BoxConstraints(
              minWidth: kFrameMinTouchTarget,
              minHeight: kFrameMinTouchTarget,
            ),
            icon: Icon(
              Icons.playlist_add_check_rounded,
              size: 22,
              color: colors.onSurfaceVariant,
            ),
            tooltip: effectiveMarkPreviousTooltip,
            onPressed: onMarkPreviousWatched,
          )
        : null;

    final formattedTitle = title != null && title!.isNotEmpty
        ? '$episodeKey — $title'
        : 'Episode $episodeKey';

    final upcomingBadge = isUpcoming
        ? Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 6,
              vertical: 1,
            ),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadiusDirectional.circular(4)
                  .resolve(Directionality.of(context)),
              border: Border.all(color: colors.outlineVariant, width: 0.5),
            ),
            child: Text(
              upcomingBadgeLabel ?? 'Unaired',
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.onSecondaryContainer,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          )
        : null;

    final titleWidget = Text(
      formattedTitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.textTheme.bodyMedium?.copyWith(
        fontWeight: isWatched || isUpcoming
            ? FontWeight.normal
            : FontWeight.w600,
        color: isWatched || isUpcoming
            ? colors.onSurfaceVariant
            : colors.onSurface,
      ),
    );

    Widget? metadataWidget;
    if (hasMetadata || isUpcoming) {
      metadataWidget = Wrap(
        spacing: 6,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ?upcomingBadge,
          if (hasMetadata)
            Text(
              metadataItems.join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      );
    }

    return Semantics(
      onTapHint: tapHint,
      onLongPressHint: longPressHint,
      child: InkWell(
        onLongPress: onMarkPreviousWatched,
        onTap: onToggleWatched,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isWatched
                ? colors.surfaceContainer.withValues(alpha: 0.5)
                : isUpcoming
                ? colors.surfaceContainerLowest.withValues(alpha: 0.4)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(color: colors.outlineVariant, width: 0.5),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScaler = MediaQuery.textScalerOf(context);
              final isStacked =
                  constraints.maxWidth < 280 || textScaler.scale(1) >= 1.5;

              if (isStacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    titleWidget,
                    if (metadataWidget != null) ...[
                      const SizedBox(height: 4),
                      metadataWidget,
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        toggleButton,
                        ?openExternalButton,
                        ?markPreviousButton,
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  toggleButton,
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        titleWidget,
                        if (metadataWidget != null) ...[
                          const SizedBox(height: 2),
                          metadataWidget,
                        ],
                      ],
                    ),
                  ),
                  ?openExternalButton,
                  ?markPreviousButton,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

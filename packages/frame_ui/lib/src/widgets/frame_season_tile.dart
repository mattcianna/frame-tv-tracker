import 'package:flutter/material.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/extensions/build_context_extensions.dart';

/// Accordion tile grouping TV / Anime episodes by Season or Specials/OVAs.
///
/// Features collapsible list disclosure, season completion summary,
/// and a dedicated >=48dp action button to mark the entire season
/// as watched/unwatched.
class FrameSeasonTile extends StatelessWidget {
  /// Creates an instance of this widget.
  const new({
    required this.seasonTitle,
    required this.progressSummary,
    required this.isAllWatched,
    required this.onMarkSeasonWatched,
    required this.children,
    this.initiallyExpanded = false,
    this.markSeasonWatchedTooltip = 'Mark season as watched',
    this.markSeasonUnwatchedTooltip = 'Mark season as unwatched',
    this.markSeasonSemanticsLabel,
    super.key,
  });

  /// The season headline (e.g. 'Season 1', 'Specials / OVAs').
  final String seasonTitle;

  /// Progress subtitle (e.g. '10/10 episodes watched' or '2 remaining').
  final String progressSummary;

  /// Whether all episodes in this season are currently marked watched.
  final bool isAllWatched;

  /// Callback executed when the season completion button is tapped.
  final VoidCallback onMarkSeasonWatched;

  /// Child episode row widgets contained in this season.
  final List<Widget> children;

  /// Whether the accordion is initially open.
  final bool initiallyExpanded;

  /// Tooltip message when the season has unwatched episodes.
  final String markSeasonWatchedTooltip;

  /// Tooltip message when the entire season is already watched.
  final String markSeasonUnwatchedTooltip;

  /// Optional accessibility semantics label override for the season action.
  final String? markSeasonSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final tooltipText = isAllWatched
        ? markSeasonUnwatchedTooltip
        : markSeasonWatchedTooltip;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsetsDirectional.only(bottom: 8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadiusDirectional.circular(12)
              .resolve(Directionality.of(context)),
          border: Border.all(color: frameColors.cinemaBorder),
        ),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            seasonTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            progressSummary,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          trailing: IconButton(
            constraints: const BoxConstraints(
              minWidth: kFrameMinTouchTarget,
              minHeight: kFrameMinTouchTarget,
            ),
            icon: Icon(
              isAllWatched
                  ? Icons.check_circle_rounded
                  : Icons.check_circle_outline_rounded,
              color: isAllWatched
                  ? frameColors.completed
                  : colors.onSurfaceVariant,
            ),
            tooltip: markSeasonSemanticsLabel ?? '$tooltipText: $seasonTitle',
            onPressed: onMarkSeasonWatched,
          ),
          children: children,
        ),
      ),
    );
  }
}

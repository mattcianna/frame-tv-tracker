import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/extensions/build_context_extensions.dart';

/// Compact horizontal countdown card for upcoming TV & Anime episodes.
///
/// Features poster thumbnail, title, season/episode and date attribution,
/// and a prominent high-contrast countdown pill badge.
class FrameCountdownCard extends StatelessWidget {
  /// Creates an instance of this widget.
  const new({
    required this.title,
    required this.countdownLabel,
    required this.onTap,
    this.imageUrl,
    this.episodeOrSeasonLabel,
    this.formattedDateLabel,
    this.isAnime = false,
    this.animeBadgeLabel = 'ANIME',
    this.isToday = false,
    this.width = 260.0,
    this.imageBuilder,
    this.semanticsLabel,
    super.key,
  });

  /// Series headline title.
  final String title;

  /// Human-readable countdown label (e.g. "Today", "Tomorrow", "In 5d").
  final String countdownLabel;

  /// Callback executed when the card is tapped.
  final VoidCallback onTap;

  /// Remote URL of the 2:3 poster art.
  final String? imageUrl;

  /// Optional episode or season identifier (e.g. "S2E5" or "Season 2").
  final String? episodeOrSeasonLabel;

  /// Optional formatted calendar release date (e.g. "Dec 3, 2026").
  final String? formattedDateLabel;

  /// Whether this entry represents an anime series.
  final bool isAnime;

  /// Localized text displayed inside the anime badge pill.
  final String animeBadgeLabel;

  /// Whether the episode airs today.
  ///
  /// When true, highlights the countdown badge with primary Electric Amber.
  final bool isToday;

  /// Fixed width of the card. Defaults to 260.0.
  final double width;

  /// Optional custom image builder, primarily used for hermetic testing.
  final WidgetBuilder? imageBuilder;

  /// Optional custom accessibility semantics label override.
  final String? semanticsLabel;

  Widget _buildPosterThumbnail(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;

    final Widget imageWidget;
    if (imageBuilder != null) {
      imageWidget = imageBuilder!(context);
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      imageWidget = CachedNetworkImage(
        imageUrl: imageUrl!,
        httpHeaders: kFrameUserAgentHeaders,
        fit: BoxFit.cover,
        placeholder: (ctx, url) => ColoredBox(
          color: colors.surfaceContainer,
          child: const Center(
            child: ExcludeSemantics(
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (ctx, url, err) => ColoredBox(
          color: colors.surfaceContainerHigh,
          child: ExcludeSemantics(
            child: Icon(
              Icons.broken_image_rounded,
              color: colors.onSurfaceVariant,
              size: 24,
            ),
          ),
        ),
      );
    } else {
      imageWidget = ColoredBox(
        color: colors.surfaceContainer,
        child: Center(
          child: ExcludeSemantics(
            child: Icon(
              Icons.tv_rounded,
              size: 28,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 56,
      height: 84,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadiusDirectional.circular(8)
                .resolve(Directionality.of(context)),
            child: imageWidget,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadiusDirectional.circular(8)
                    .resolve(Directionality.of(context)),
                border: Border.all(color: frameColors.cinemaBorder),
              ),
            ),
          ),
          if (isAnime)
            PositionedDirectional(
              top: spacing.xxs,
              start: spacing.xxs,
              end: spacing.xxs,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 4,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: frameColors.animeAccent,
                      borderRadius: BorderRadiusDirectional.circular(4)
                          .resolve(Directionality.of(context)),
                    ),
                    child: Text(
                      animeBadgeLabel,
                      maxLines: 1,
                      style: TextStyle(
                        color: frameColors.onAnimeAccent,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final effectiveWidth = textScale > 1.2
        ? (width + (textScale - 1.0) * 80).clamp(width, 340.0)
        : width;
    final detailMaxLines = textScale >= 1.3 ? 2 : 1;

    final String effectiveSemanticsLabel;
    if (semanticsLabel != null && semanticsLabel!.isNotEmpty) {
      effectiveSemanticsLabel = semanticsLabel!;
    } else {
      final buffer = StringBuffer(title);
      if (isAnime && animeBadgeLabel.isNotEmpty) {
        buffer.write(', $animeBadgeLabel');
      }
      if (episodeOrSeasonLabel != null && episodeOrSeasonLabel!.isNotEmpty) {
        buffer.write(', $episodeOrSeasonLabel');
      }
      if (formattedDateLabel != null && formattedDateLabel!.isNotEmpty) {
        buffer.write(', $formattedDateLabel');
      }
      buffer.write(', $countdownLabel');
      effectiveSemanticsLabel = buffer.toString();
    }

    final metadataPieces = <String>[
      if (episodeOrSeasonLabel != null && episodeOrSeasonLabel!.isNotEmpty)
        episodeOrSeasonLabel!,
      if (formattedDateLabel != null && formattedDateLabel!.isNotEmpty)
        formattedDateLabel!,
    ];

    final badgeBg = isToday ? colors.primary : colors.tertiaryContainer;
    final badgeFg = isToday ? colors.onPrimary : colors.onTertiaryContainer;

    return Semantics(
      container: true,
      button: true,
      label: effectiveSemanticsLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadiusDirectional.circular(12)
            .resolve(Directionality.of(context)),
        child: ExcludeSemantics(
          child: Container(
            width: effectiveWidth,
            constraints: const BoxConstraints(minHeight: kFrameMinTouchTarget),
            padding: spacing.allSm,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadiusDirectional.circular(12)
                  .resolve(Directionality.of(context)),
              border: Border.all(color: frameColors.cinemaBorder),
            ),
            child: Row(
              children: [
                _buildPosterThumbnail(context),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      if (metadataPieces.isNotEmpty) ...[
                        SizedBox(height: spacing.xxs),
                        Text(
                          metadataPieces.join(' • '),
                          maxLines: detailMaxLines,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      SizedBox(height: spacing.xs),
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadiusDirectional.circular(6)
                              .resolve(Directionality.of(context)),
                        ),
                        child: Text(
                          countdownLabel,
                          maxLines: detailMaxLines,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: badgeFg,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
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
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/extensions/build_context_extensions.dart';
import 'package:frame_ui/src/widgets/frame_status_chip.dart';

/// Progress summary banner for TV & Anime show detail views.
///
/// Features poster thumbnail, title, optional original title (Japanese kanji),
/// network/attribution, status chip, watch provider chips, trailer action,
/// optional AniList airing countdown, watched progress bar, and
/// 'Continue' button.
class FrameProgressHeader extends StatelessWidget {
  /// Creates an instance of this widget.
  const new({
    required this.watchedEpisodes,
    required this.totalEpisodes,
    this.title,
    this.originalTitle,
    this.attribution,
    this.posterImageUrl,
    this.posterImage,
    this.statusChip,
    this.airStatusChip,
    this.watchProviders,
    this.trailerAction,
    this.onTrailerPressed,
    this.trailerTooltip = 'Watch YouTube trailer',
    this.airingCountdownChip,
    this.continueEpisodeLabel,
    this.onContinuePressed,
    this.progressFractionLabel,
    this.progressSummaryText,
    this.progressSemanticsLabel,
    this.posterSemanticsLabel,
    super.key,
  });

  /// Count of episodes marked as watched.
  final int watchedEpisodes;

  /// Total count of known aired episodes.
  final int totalEpisodes;

  /// Primary title displayed in the header.
  final String? title;

  /// Optional original title (e.g. Japanese kanji / romaji or native language).
  final String? originalTitle;

  /// Optional attribution text (e.g. "HBO • 2022" or "MAPPA • 24 Episodes").
  final String? attribution;

  /// Remote poster thumbnail URL.
  final String? posterImageUrl;

  /// Custom poster widget (overrides [posterImageUrl]).
  final Widget? posterImage;

  /// Optional status chip widget (e.g. [FrameStatusChip]).
  final Widget? statusChip;

  /// Optional airing status chip widget (e.g. displaying Ongoing or Concluded).
  final Widget? airStatusChip;

  /// Optional list of watch provider logos/chips (e.g. Netflix, Crunchyroll).
  final List<Widget>? watchProviders;

  /// Optional custom trailer action widget.
  final Widget? trailerAction;

  /// Callback executed when the trailer button is tapped.
  final VoidCallback? onTrailerPressed;

  /// Tooltip message for the trailer action button.
  final String trailerTooltip;

  /// Optional AniList airing countdown chip (e.g. "Ep. 5 airs in 2 days").
  final Widget? airingCountdownChip;

  /// Action button label (e.g. 'Continue S1E5').
  final String? continueEpisodeLabel;

  /// Callback executed when the continue watching button is tapped.
  final VoidCallback? onContinuePressed;

  /// Custom formatted fraction string (e.g. 'Ep. 8 / 12 • 67%').
  final String? progressFractionLabel;

  /// Optional progress summary text override.
  final String? progressSummaryText;

  /// Optional live region accessibility semantics label for progress.
  final String? progressSemanticsLabel;

  /// Optional accessibility semantics label for the poster thumbnail.
  final String? posterSemanticsLabel;

  Widget _buildPosterThumbnail(BuildContext context) {
    final Widget posterChild;
    if (posterImage != null) {
      posterChild = posterImage!;
    } else {
      final colors = context.colorScheme;
      final frameColors = context.frameColors;

      posterChild = Container(
        width: 60,
        height: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadiusDirectional.circular(8)
              .resolve(Directionality.of(context)),
          border: Border.all(color: frameColors.cinemaBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadiusDirectional.circular(8)
              .resolve(Directionality.of(context)),
          child: posterImageUrl != null && posterImageUrl!.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: posterImageUrl!,
                  httpHeaders: kFrameUserAgentHeaders,
                  fit: BoxFit.cover,
                  placeholder: (ctx, url) => ColoredBox(
                    color: colors.surfaceContainer,
                    child: const Center(
                      child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (ctx, url, err) => ColoredBox(
                    color: colors.surfaceContainerHigh,
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: colors.onSurfaceVariant,
                      size: 24,
                    ),
                  ),
                )
              : ColoredBox(
                  color: colors.surfaceContainer,
                  child: Icon(
                    Icons.tv_rounded,
                    color: colors.onSurfaceVariant,
                    size: 24,
                  ),
                ),
        ),
      );
    }

    if (posterSemanticsLabel != null && posterSemanticsLabel!.isNotEmpty) {
      return Semantics(
        image: true,
        label: posterSemanticsLabel,
        excludeSemantics: true,
        child: posterChild,
      );
    }

    return ExcludeSemantics(child: posterChild);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;

    final progress = totalEpisodes > 0
        ? (watchedEpisodes / totalEpisodes).clamp(0.0, 1.0)
        : 0.0;
    final percentage = (progress * 100).toInt();

    final isLight = Theme.of(context).brightness == Brightness.light;
    final percentageColor = isLight
        ? colors.onPrimaryContainer
        : frameColors.watching;

    final hasMetadataHeader =
        title != null ||
        originalTitle != null ||
        attribution != null ||
        posterImage != null ||
        posterImageUrl != null ||
        statusChip != null ||
        airStatusChip != null ||
        airingCountdownChip != null ||
        (watchProviders != null && watchProviders!.isNotEmpty) ||
        trailerAction != null ||
        onTrailerPressed != null;

    final trailerButton =
        trailerAction ??
        (onTrailerPressed != null
            ? IconButton.filledTonal(
                tooltip: trailerTooltip,
                onPressed: onTrailerPressed,
                icon: const Icon(Icons.play_circle_fill_rounded, size: 22),
              )
            : null);

    return Container(
      padding: spacing.allMd,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadiusDirectional.circular(16)
            .resolve(Directionality.of(context)),
        border: Border.all(color: frameColors.cinemaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasMetadataHeader) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPosterThumbnail(context),
                SizedBox(width: spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (title != null && title!.isNotEmpty)
                                  Text(
                                    title!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                if (originalTitle != null &&
                                    originalTitle!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    originalTitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                          fontStyle: FontStyle.italic,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (trailerButton != null) ...[
                            const SizedBox(width: 8),
                            trailerButton,
                          ],
                        ],
                      ),
                      if (attribution != null && attribution!.isNotEmpty) ...[
                        SizedBox(height: spacing.xxs),
                        Text(
                          attribution!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (statusChip != null ||
                          airStatusChip != null ||
                          airingCountdownChip != null) ...[
                        SizedBox(height: spacing.xs),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ?statusChip,
                            ?airStatusChip,
                            ?airingCountdownChip,
                          ],
                        ),
                      ],
                      if (watchProviders != null &&
                          watchProviders!.isNotEmpty) ...[
                        SizedBox(height: spacing.xs),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: watchProviders!,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.md),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  progressFractionLabel ??
                      progressSummaryText ??
                      'Ep. $watchedEpisodes of $totalEpisodes',
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percentage%',
                style: context.textTheme.titleMedium?.copyWith(
                  color: percentageColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.xs),
          Semantics(
            liveRegion: true,
            label:
                progressSemanticsLabel ??
                '$percentage% complete, $watchedEpisodes of $totalEpisodes '
                    'episodes watched',
            child: ClipRRect(
              borderRadius: BorderRadiusDirectional.circular(6)
                  .resolve(Directionality.of(context)),
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    frameColors.watching,
                  ),
                ),
              ),
            ),
          ),
          if (onContinuePressed != null &&
              continueEpisodeLabel != null &&
              continueEpisodeLabel!.isNotEmpty) ...[
            SizedBox(height: spacing.md),
            FilledButton.icon(
              onPressed: onContinuePressed,
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: Text(continueEpisodeLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

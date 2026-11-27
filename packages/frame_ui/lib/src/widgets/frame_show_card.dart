import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/extensions/build_context_extensions.dart';
import 'package:frame_ui/src/widgets/frame_status_chip.dart';

/// Airing status of a TV or Anime series.
enum FrameAirStatus {
  /// The series is ongoing / currently releasing or renewed.
  ongoing,

  /// The series production status is unclear or pending renewal announcement.
  unclear,

  /// The series has ended or been canceled.
  concluded,
}

/// TV & Anime grid card with poster art, title, anime badge, status,
/// unwatched episode badge, and optional 1-tap watch action.
///
/// Complies with WCAG 2.2 AA interactive hit target sizing and
/// includes rich accessibility semantics.
class FrameShowCard extends StatelessWidget {
  /// Creates an instance of this widget.
  const new({
    required this.title,
    required this.onTap,
    this.imageUrl,
    this.subtitle,
    this.isAnime = false,
    this.animeBadgeLabel = 'ANIME',
    this.statusChip,
    this.airStatusLabel,
    this.isConcluded,
    this.airStatus,
    this.unwatchedCount = 0,
    this.progress,
    this.width = 160.0,
    this.imageBuilder,
    this.semanticsLabel,
    this.footerAction,
    super.key,
  });

  /// The title of the series.
  final String title;

  /// Callback executed when the card poster is pressed.
  final VoidCallback onTap;

  /// Remote URL of the 2:3 poster art.
  final String? imageUrl;

  /// Optional subtitle or attribution text (e.g. original title or network).
  final String? subtitle;

  /// Whether this entry represents an anime series.
  ///
  /// When true, renders a distinctive anime accent pill badge.
  final bool isAnime;

  /// Localized text displayed inside the anime badge pill.
  final String animeBadgeLabel;

  /// Optional status chip widget (such as [FrameStatusChip]).
  final Widget? statusChip;

  /// Optional airing status label (e.g. 'Ongoing' or 'Concluded').
  final String? airStatusLabel;

  /// Whether the series has concluded (ended or canceled).
  ///
  /// Used to select the color token for [airStatusLabel].
  final bool? isConcluded;

  /// Optional airing status category.
  final FrameAirStatus? airStatus;

  /// Number of unwatched episodes to display in the alert badge.
  final int unwatchedCount;

  /// Optional watching progression value from 0.0 to 1.0.
  final double? progress;

  /// Fixed width of the card. Defaults to 160.0.
  final double width;

  /// Optional custom image builder, primarily used for hermetic testing.
  final WidgetBuilder? imageBuilder;

  /// Optional custom semantics label override.
  final String? semanticsLabel;

  /// Optional action widget rendered below the card tap region
  /// (e.g. 1-tap 'Watch S1E5' button).
  ///
  /// Placed outside the card's [Semantics] and [InkWell] so assistive
  /// technologies expose the card and action as separate interactive controls.
  final Widget? footerAction;

  Widget _buildPosterImage(BuildContext context) {
    final colors = context.colorScheme;

    if (imageBuilder != null) {
      return imageBuilder!(context);
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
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
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: ExcludeSemantics(
          child: Icon(
            Icons.tv_rounded,
            size: 40,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;
    final textScaler = MediaQuery.textScalerOf(context);
    final subtitleMaxLines = textScaler.scale(1) > 1.5 ? 2 : 1;

    final resolvedAirStatus =
        airStatus ??
        (isConcluded == true
            ? FrameAirStatus.concluded
            : (isConcluded == false ? FrameAirStatus.ongoing : null));

    Widget? airStatusBadge;
    if (airStatusLabel != null && airStatusLabel!.isNotEmpty) {
      final Color badgeBg;
      final Color badgeFg;
      final BoxBorder? badgeBorder;

      switch (resolvedAirStatus) {
        case FrameAirStatus.ongoing:
        case null:
          badgeBg = colors.tertiaryContainer;
          badgeFg = colors.tertiary;
          badgeBorder = null;
        case FrameAirStatus.concluded:
          badgeBg = colors.secondaryContainer;
          badgeFg = colors.onSecondaryContainer;
          badgeBorder = null;
        case FrameAirStatus.unclear:
          badgeBg = colors.surfaceContainerHighest;
          badgeFg = colors.onSurfaceVariant;
          badgeBorder = Border.all(color: colors.outlineVariant, width: 0.75);
      }

      airStatusBadge = Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 6,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadiusDirectional.circular(4)
              .resolve(Directionality.of(context)),
          border: badgeBorder,
        ),
        child: Text(
          airStatusLabel!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelSmall?.copyWith(
            color: badgeFg,
            fontWeight: FontWeight.w600,
            fontSize: 10,
          ),
        ),
      );
    }

    final String effectiveSemanticsLabel;
    if (semanticsLabel != null && semanticsLabel!.isNotEmpty) {
      effectiveSemanticsLabel = semanticsLabel!;
    } else {
      final buffer = StringBuffer(title);
      if (isAnime) {
        buffer.write(', Anime');
      }
      if (subtitle != null && subtitle!.isNotEmpty) {
        buffer.write(', $subtitle');
      }
      if (airStatusLabel != null && airStatusLabel!.isNotEmpty) {
        buffer.write(', $airStatusLabel');
      }
      if (unwatchedCount > 0) {
        buffer.write(', $unwatchedCount unwatched episodes');
      }
      if (progress != null) {
        final percent = (progress!.clamp(0.0, 1.0) * 100).toInt();
        buffer.write(', $percent% watched');
      }
      effectiveSemanticsLabel = buffer.toString();
    }

    final cardTapTarget = Semantics(
      container: true,
      button: true,
      label: effectiveSemanticsLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadiusDirectional.circular(12)
            .resolve(Directionality.of(context)),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 2 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadiusDirectional.circular(12)
                          .resolve(Directionality.of(context)),
                      child: _buildPosterImage(context),
                    ),
                    // Cinema Slate Outer Border
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadiusDirectional.circular(12)
                              .resolve(Directionality.of(context)),
                          border: Border.all(color: frameColors.cinemaBorder),
                        ),
                      ),
                    ),
                    // Anime Accent Badge (Top-Start corner)
                    if (isAnime)
                      PositionedDirectional(
                        top: spacing.xs,
                        start: spacing.xs,
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: frameColors.animeAccent,
                            borderRadius: BorderRadiusDirectional.circular(6)
                                .resolve(Directionality.of(context)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Text(
                            animeBadgeLabel,
                            style: TextStyle(
                              color: frameColors.onAnimeAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    // Unwatched Episodes Badge (Top-End corner)
                    if (unwatchedCount > 0)
                      PositionedDirectional(
                        top: spacing.xs,
                        end: spacing.xs,
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: frameColors.unwatchedBadge,
                            borderRadius: BorderRadiusDirectional.circular(16)
                                .resolve(Directionality.of(context)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '+$unwatchedCount',
                            style: TextStyle(
                              color: frameColors.onUnwatchedBadge,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    // Progress Track at bottom of poster
                    if (progress != null && progress! > 0)
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        bottom: 0,
                        child: ClipRRect(
                          borderRadius: const BorderRadiusDirectional.vertical(
                            bottom: Radius.circular(12),
                          ).resolve(Directionality.of(context)),
                          child: LinearProgressIndicator(
                            value: progress!.clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.35,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              frameColors.watching,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: spacing.xs),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                SizedBox(height: spacing.xxs),
                Text(
                  subtitle!,
                  maxLines: subtitleMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              if (statusChip != null || airStatusBadge != null) ...[
                SizedBox(height: spacing.xs),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [?statusChip, ?airStatusBadge],
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (footerAction == null) {
      return SizedBox(width: width, child: cardTapTarget);
    }

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          cardTapTarget,
          SizedBox(height: spacing.xs),
          footerAction!,
        ],
      ),
    );
  }
}

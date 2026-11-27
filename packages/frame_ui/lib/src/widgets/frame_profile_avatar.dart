import 'package:flutter/material.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/extensions/build_context_extensions.dart';

/// Household profile switcher pill or avatar widget.
///
/// Supports customizable avatar color, icon, optional kids badge,
/// selected highlight ring, and full accessible touch target sizing.
class FrameProfileAvatar extends StatelessWidget {
  /// Creates an instance of this widget.
  const new({
    required this.name,
    this.avatarColor,
    this.avatarIcon,
    this.avatarIconKey,
    this.isKids = false,
    this.isSelected = false,
    this.onTap,
    this.size = 48.0,
    this.showLabel = false,
    this.kidsBadgeLabel = 'KIDS',
    this.semanticsLabel,
    super.key,
  });

  /// Name of the household profile (e.g. 'Matteo' or 'Kids').
  final String name;

  /// Custom avatar background color. Defaults to amber primary.
  final Color? avatarColor;

  /// Explicit [IconData] for the avatar.
  final IconData? avatarIcon;

  /// Standard avatar icon key string from Firestore schema
  /// ('movie', 'tv', 'anime', 'star', 'bolt', 'face').
  final String? avatarIconKey;

  /// Whether this is a kids profile.
  ///
  /// When true, renders a playful kids badge.
  final bool isKids;

  /// Whether this profile is currently active/selected.
  final bool isSelected;

  /// Optional tap callback to switch to this profile.
  final VoidCallback? onTap;

  /// Avatar circle diameter (in dp). Defaults to 48.0.
  final double size;

  /// Whether to render in pill/card mode with profile name beside the avatar.
  final bool showLabel;

  /// Localized text displayed inside the kids badge pill.
  final String kidsBadgeLabel;

  /// Optional accessibility semantics label override.
  final String? semanticsLabel;

  /// Resolves an [IconData] from a serialized icon key string.
  static IconData resolveIcon(String? iconKey) {
    switch (iconKey?.toLowerCase()) {
      case 'movie':
        return Icons.movie_rounded;
      case 'tv':
        return Icons.tv_rounded;
      case 'anime':
        return Icons.auto_awesome_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'face':
        return Icons.face_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final frameColors = context.frameColors;
    final spacing = context.frameSpacing;

    final effectiveColor = avatarColor ?? frameColors.watching;
    final effectiveIcon = avatarIcon ?? resolveIcon(avatarIconKey);
    final iconForeground =
        ThemeData.estimateBrightnessForColor(effectiveColor) == Brightness.light
        ? const Color(0xFF10131A)
        : Colors.white;

    final String effectiveSemanticsLabel;
    if (semanticsLabel != null && semanticsLabel!.isNotEmpty) {
      effectiveSemanticsLabel = semanticsLabel!;
    } else {
      final buffer = StringBuffer(name);
      if (isKids) buffer.write(', Kids profile');
      if (isSelected) buffer.write(', active profile');
      effectiveSemanticsLabel = buffer.toString();
    }

    final avatarCircle = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: effectiveColor,
            shape: BoxShape.circle,
            border: isSelected
                ? Border.all(color: colors.primary, width: 3)
                : Border.all(color: colors.surface, width: 1.5),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.35),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Center(
            child: Icon(
              effectiveIcon,
              size: size * 0.52,
              color: iconForeground,
            ),
          ),
        ),
        if (isKids && !showLabel)
          PositionedDirectional(
            bottom: -2,
            end: -2,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 4,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: frameColors.animeAccent,
                borderRadius: BorderRadiusDirectional.circular(6)
                    .resolve(Directionality.of(context)),
                border: Border.all(color: colors.surface, width: 1.5),
              ),
              child: Text(
                kidsBadgeLabel,
                style: TextStyle(
                  color: frameColors.onAnimeAccent,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
      ],
    );

    final Widget content;
    if (showLabel) {
      content = Container(
        constraints: BoxConstraints(
          minHeight: size < kFrameMinTouchTarget ? kFrameMinTouchTarget : size,
        ),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primaryContainer.withValues(alpha: 0.4)
              : Colors.transparent,
          borderRadius: BorderRadiusDirectional.circular(size / 2)
              .resolve(Directionality.of(context)),
          border: isSelected
              ? Border.all(color: colors.primary, width: 1.5)
              : Border.all(color: colors.outlineVariant, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            avatarCircle,
            SizedBox(width: spacing.xs),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                  if (isKids) ...[
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: frameColors.animeAccent,
                        borderRadius: BorderRadiusDirectional.circular(4)
                            .resolve(Directionality.of(context)),
                      ),
                      child: Text(
                        kidsBadgeLabel,
                        style: TextStyle(
                          color: frameColors.onAnimeAccent,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      );
    } else {
      content = ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: kFrameMinTouchTarget,
          minWidth: kFrameMinTouchTarget,
        ),
        child: Center(child: avatarCircle),
      );
    }

    if (onTap == null) {
      return Semantics(
        container: true,
        label: effectiveSemanticsLabel,
        child: ExcludeSemantics(child: content),
      );
    }

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: effectiveSemanticsLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadiusDirectional.circular(size / 2)
            .resolve(Directionality.of(context)),
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}

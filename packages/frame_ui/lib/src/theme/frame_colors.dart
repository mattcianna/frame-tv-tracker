import 'package:flutter/material.dart';

/// Semantic color tokens specific to Frame TV & Anime tracking domains.
///
/// Implements [ThemeExtension] so custom design tokens can be queried
/// via `Theme.of(context).extension<FrameColors>()`.
@immutable
class FrameColors extends ThemeExtension<FrameColors> {
  /// Creates an instance of this theme extension.
  const new({
    required this.watching,
    required this.onWatching,
    required this.planToWatch,
    required this.onPlanToWatch,
    required this.completed,
    required this.onCompleted,
    required this.onHold,
    required this.onOnHold,
    required this.dropped,
    required this.onDropped,
    required this.animeAccent,
    required this.onAnimeAccent,
    required this.unwatchedBadge,
    required this.onUnwatchedBadge,
    required this.cinemaBorder,
  });

  /// Status: Watching ('Watching') - Electric Amber.
  final Color watching;

  /// Foreground color on [watching] surfaces.
  final Color onWatching;

  /// Status: Plan to Watch ('Plan to Watch') - Purple / Indigo.
  final Color planToWatch;

  /// Foreground color on [planToWatch] surfaces.
  final Color onPlanToWatch;

  /// Status: Completed ('Completed') - Emerald Green.
  final Color completed;

  /// Foreground color on [completed] surfaces.
  final Color onCompleted;

  /// Status: On Hold ('On Hold') - Ochre / Warm Gold.
  final Color onHold;

  /// Foreground color on [onHold] surfaces.
  final Color onOnHold;

  /// Status: Dropped ('Dropped') - Muted Slate.
  final Color dropped;

  /// Foreground color on [dropped] surfaces.
  final Color onDropped;

  /// Anime Accent Badge color.
  ///
  /// Hot Pink (#DB2777 light, #F472B6 dark) distinguishing Japanese anime.
  final Color animeAccent;

  /// Foreground text color on [animeAccent].
  final Color onAnimeAccent;

  /// Unwatched episodes alert pill badge background.
  final Color unwatchedBadge;

  /// Foreground text color on [unwatchedBadge].
  final Color onUnwatchedBadge;

  /// Cinema Slate high-contrast poster and card border.
  final Color cinemaBorder;

  /// Light mode ("Daylight Ticket Cream") preset.
  static const light = FrameColors(
    watching: Color(0xFFB45309),
    onWatching: Color(0xFFFFFFFF),
    planToWatch: Color(0xFF6D28D9),
    onPlanToWatch: Color(0xFFFFFFFF),
    completed: Color(0xFF047857),
    onCompleted: Color(0xFFFFFFFF),
    onHold: Color(0xFF92400E),
    onOnHold: Color(0xFFFFFFFF),
    dropped: Color(0xFF475569),
    onDropped: Color(0xFFFFFFFF),
    animeAccent: Color(0xFFDB2777),
    onAnimeAccent: Color(0xFFFFFFFF),
    unwatchedBadge: Color(0xFFB45309),
    onUnwatchedBadge: Color(0xFFFFFFFF),
    cinemaBorder: Color(0xFFD6CEBE),
  );

  /// Dark mode ("Theater OLED") preset.
  static const dark = FrameColors(
    watching: Color(0xFFFBBF24),
    onWatching: Color(0xFF271500),
    planToWatch: Color(0xFFC4B5FD),
    onPlanToWatch: Color(0xFF2E1065),
    completed: Color(0xFF34D399),
    onCompleted: Color(0xFF064E3B),
    onHold: Color(0xFFFCD34D),
    onOnHold: Color(0xFF451A03),
    dropped: Color(0xFF94A3B8),
    onDropped: Color(0xFF0F172A),
    animeAccent: Color(0xFFF472B6),
    onAnimeAccent: Color(0xFF4A0426),
    unwatchedBadge: Color(0xFFFBBF24),
    onUnwatchedBadge: Color(0xFF271500),
    cinemaBorder: Color(0xFF2A3244),
  );

  @override
  FrameColors copyWith({
    Color? watching,
    Color? onWatching,
    Color? planToWatch,
    Color? onPlanToWatch,
    Color? completed,
    Color? onCompleted,
    Color? onHold,
    Color? onOnHold,
    Color? dropped,
    Color? onDropped,
    Color? animeAccent,
    Color? onAnimeAccent,
    Color? unwatchedBadge,
    Color? onUnwatchedBadge,
    Color? cinemaBorder,
  }) {
    return FrameColors(
      watching: watching ?? this.watching,
      onWatching: onWatching ?? this.onWatching,
      planToWatch: planToWatch ?? this.planToWatch,
      onPlanToWatch: onPlanToWatch ?? this.onPlanToWatch,
      completed: completed ?? this.completed,
      onCompleted: onCompleted ?? this.onCompleted,
      onHold: onHold ?? this.onHold,
      onOnHold: onOnHold ?? this.onOnHold,
      dropped: dropped ?? this.dropped,
      onDropped: onDropped ?? this.onDropped,
      animeAccent: animeAccent ?? this.animeAccent,
      onAnimeAccent: onAnimeAccent ?? this.onAnimeAccent,
      unwatchedBadge: unwatchedBadge ?? this.unwatchedBadge,
      onUnwatchedBadge: onUnwatchedBadge ?? this.onUnwatchedBadge,
      cinemaBorder: cinemaBorder ?? this.cinemaBorder,
    );
  }

  @override
  FrameColors lerp(ThemeExtension<FrameColors>? other, double t) {
    if (other is! FrameColors) return this;
    return FrameColors(
      watching: Color.lerp(watching, other.watching, t) ?? watching,
      onWatching: Color.lerp(onWatching, other.onWatching, t) ?? onWatching,
      planToWatch: Color.lerp(planToWatch, other.planToWatch, t) ?? planToWatch,
      onPlanToWatch:
          Color.lerp(onPlanToWatch, other.onPlanToWatch, t) ?? onPlanToWatch,
      completed: Color.lerp(completed, other.completed, t) ?? completed,
      onCompleted: Color.lerp(onCompleted, other.onCompleted, t) ?? onCompleted,
      onHold: Color.lerp(onHold, other.onHold, t) ?? onHold,
      onOnHold: Color.lerp(onOnHold, other.onOnHold, t) ?? onOnHold,
      dropped: Color.lerp(dropped, other.dropped, t) ?? dropped,
      onDropped: Color.lerp(onDropped, other.onDropped, t) ?? onDropped,
      animeAccent: Color.lerp(animeAccent, other.animeAccent, t) ?? animeAccent,
      onAnimeAccent:
          Color.lerp(onAnimeAccent, other.onAnimeAccent, t) ?? onAnimeAccent,
      unwatchedBadge:
          Color.lerp(unwatchedBadge, other.unwatchedBadge, t) ?? unwatchedBadge,
      onUnwatchedBadge:
          Color.lerp(onUnwatchedBadge, other.onUnwatchedBadge, t) ??
          onUnwatchedBadge,
      cinemaBorder:
          Color.lerp(cinemaBorder, other.cinemaBorder, t) ?? cinemaBorder,
    );
  }
}

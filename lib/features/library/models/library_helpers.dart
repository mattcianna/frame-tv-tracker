import 'package:flutter/material.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';

/// Media type filter options for the library view.
enum LibraryMediaTypeFilter {
  /// All media types (TV Series & Anime).
  all,

  /// Live-action and western TV series only.
  tv,

  /// Japanese anime series only.
  anime,
}

/// Resolves a full TMDB poster URL for a given relative path.
String? resolvePosterUrl(
  String? posterPath, {
  TmdbPosterSize size = TmdbPosterSize.w342,
}) {
  if (posterPath == null || posterPath.trim().isEmpty) return null;
  return TmdbImageResolver.posterUrl(posterPath, size: size);
}

/// Returns whether [episodeKey] belongs to a regular season
/// (excluding Season 0 Specials/OVAs such as `'S0E1'`).
bool isRegularEpisodeKey(String episodeKey) {
  final match = RegExp(r'^S(\d+)E\d+$').firstMatch(episodeKey.trim());
  if (match == null) return true;
  return (int.tryParse(match.group(1)!) ?? 0) > 0;
}

/// Counts watched episodes in regular seasons, excluding Season 0 Specials.
int countWatchedRegularEpisodes(Iterable<String> watchedEpisodes) =>
    watchedEpisodes.where(isRegularEpisodeKey).length;

/// Calculates the unwatched episode count for a [LibraryEntry].
/// Determines whether a regular [episode] (`seasonNumber > 0`) has already
/// aired, refining date-only TMDB schedules using AniList's exact Unix
/// airing timestamp when available for single-season anime.
bool isRegularEpisodeAired({
  required EpisodeItem episode,
  required ShowDetail? show,
  int regularSeasonsCount = 1,
  DateTime? clock,
}) {
  final nowUtc = (clock ?? DateTime.now()).toUtc();
  final treatAsAiredIfMissingDate = show?.isConcluded ?? false;
  final nextEp = show?.nextAiringEpisode;

  if (show != null &&
      show.isAnime &&
      regularSeasonsCount == 1 &&
      episode.seasonNumber == 1 &&
      nextEp != null &&
      nextEp.airingAtDateTime.isAfter(nowUtc)) {
    if (episode.episodeNumber < nextEp.episode) return true;
    if (episode.episodeNumber >= nextEp.episode) return false;
  }

  return episode.isAired(
    referenceDate: nowUtc,
    treatAsAiredIfMissingDate: treatAsAiredIfMissingDate,
  );
}

/// Resolves canonical aired regular-episode count and latest aired episode
/// from [seasons] when available, falling back to [show] summary metadata
/// while preserving `0` for unaired shows that only have `nextEpisodeToAir`.
({int totalAired, EpisodeItem? latestAiredEpisode})
resolveAiredRegularProgress({
  required ShowDetail show,
  List<SeasonDetail> seasons = const [],
  DateTime? clock,
}) {
  if (seasons.isNotEmpty) {
    final regularSeasons = seasons.where((s) => s.seasonNumber > 0).toList()
      ..sort((a, b) => a.seasonNumber.compareTo(b.seasonNumber));
    final regularSeasonsCount = regularSeasons.length;
    final aired = regularSeasons
        .expand((s) => s.episodes)
        .where(
          (e) => isRegularEpisodeAired(
            episode: e,
            show: show,
            regularSeasonsCount: regularSeasonsCount,
            clock: clock,
          ),
        )
        .toList();
    return (
      totalAired: aired.length,
      latestAiredEpisode: aired.isNotEmpty ? aired.last : null,
    );
  }
  if (show.lastEpisodeToAir == null && show.nextEpisodeToAir != null) {
    return (totalAired: 0, latestAiredEpisode: null);
  }
  return (
    totalAired: show.numberOfEpisodes,
    latestAiredEpisode: show.lastEpisodeToAir,
  );
}

/// Computes remaining unwatched aired episodes for a library entry.
int calculateUnwatchedCount(LibraryEntry entry) {
  if (entry.status == WatchStatus.completed ||
      entry.status == WatchStatus.dropped ||
      entry.status == WatchStatus.onHold) {
    return 0;
  }

  final watchedRegularCount = countWatchedRegularEpisodes(
    entry.watchedEpisodes,
  );

  if (entry.totalAiredEpisodes != null) {
    if (entry.totalAiredEpisodes! <= 0) return 0;
    final diff = entry.totalAiredEpisodes! - watchedRegularCount;
    return diff > 0 ? diff : 0;
  }

  if (entry.latestKnownEpisodeKey != null &&
      !entry.watchedEpisodes.contains(entry.latestKnownEpisodeKey)) {
    final match = RegExp(r'S(\d+)E(\d+)')
        .firstMatch(entry.latestKnownEpisodeKey!);
    if (match != null) {
      final latestEp = int.tryParse(match.group(2)!);
      final lastEp = entry.lastWatchedEpisodeNumber;
      if (latestEp != null && lastEp != null) {
        final diff = latestEp - lastEp;
        if (diff > 0) return diff;
      }
    }
    return 1;
  }

  if (entry.status == WatchStatus.planToWatch) {
    return entry.totalAiredEpisodes ?? 1;
  }

  return 0;
}

/// Calculates the next episode key to watch for 1-tap quick actions.
///
/// If episodes have been watched, increments the episode number in the same
/// season, otherwise defaults to `'S1E1'`.
String calculateNextEpisodeKey(LibraryEntry entry) {
  if (entry.lastWatchedSeasonNumber != null &&
      entry.lastWatchedEpisodeNumber != null) {
    final season = entry.lastWatchedSeasonNumber!;
    final nextEp = entry.lastWatchedEpisodeNumber! + 1;
    return 'S${season}E$nextEp';
  }

  if (entry.lastWatchedEpisode != null) {
    final match = RegExp(r'S(\d+)E(\d+)').firstMatch(entry.lastWatchedEpisode!);
    if (match != null) {
      final season = int.tryParse(match.group(1)!) ?? 1;
      final nextEp = (int.tryParse(match.group(2)!) ?? 0) + 1;
      return 'S${season}E$nextEp';
    }
  }

  return 'S1E1';
}

/// Parses season and episode numbers from an episode key (e.g. `'S1E5'`).
(int season, int episode) parseEpisodeKey(String episodeKey) {
  final match = RegExp(r'S(\d+)E(\d+)').firstMatch(episodeKey);
  if (match != null) {
    final s = int.tryParse(match.group(1)!) ?? 1;
    final e = int.tryParse(match.group(2)!) ?? 1;
    return (s, e);
  }
  return (1, 1);
}

/// Calculates watching progress fraction from 0.0 to 1.0.
double? calculateProgressFraction(LibraryEntry entry) {
  if (entry.totalAiredEpisodes != null && entry.totalAiredEpisodes! > 0) {
    final watchedRegularCount = countWatchedRegularEpisodes(
      entry.watchedEpisodes,
    );
    return (watchedRegularCount / entry.totalAiredEpisodes!).clamp(0.0, 1.0);
  }
  return null;
}

/// Extension mapping domain [WatchStatus] to UI [FrameWatchStatus].
extension WatchStatusToFrameWatchStatus on WatchStatus {
  /// Converts [WatchStatus] to UI-compatible [FrameWatchStatus].
  FrameWatchStatus toFrameWatchStatus() {
    switch (this) {
      case WatchStatus.watching:
        return FrameWatchStatus.watching;
      case WatchStatus.planToWatch:
        return FrameWatchStatus.planToWatch;
      case WatchStatus.completed:
        return FrameWatchStatus.completed;
      case WatchStatus.onHold:
        return FrameWatchStatus.onHold;
      case WatchStatus.dropped:
        return FrameWatchStatus.dropped;
    }
  }
}

/// Resolves localized display text for a [WatchStatus].
String localizedWatchStatus(AppLocalizations l10n, WatchStatus status) {
  switch (status) {
    case WatchStatus.watching:
      return l10n.statusWatching;
    case WatchStatus.planToWatch:
      return l10n.statusPlanToWatch;
    case WatchStatus.completed:
      return l10n.statusCompleted;
    case WatchStatus.onHold:
      return l10n.statusOnHold;
    case WatchStatus.dropped:
      return l10n.statusDropped;
  }
}

/// Parses a hex color string (e.g. `'#B45309'`) to a Flutter [Color].
Color parseProfileAvatarColor(String hexString) {
  final cleanHex = hexString.replaceFirst('#', '');
  if (cleanHex.length == 6) {
    return Color(int.parse('0xFF$cleanHex'));
  } else if (cleanHex.length == 8) {
    return Color(int.parse('0x$cleanHex'));
  }
  return const Color(0xFFB45309);
}

/// Resolves upcoming air date and target label for a [ShowDetail].
///
/// Priority 1: AniList exact timestamp for anime if in the future.
/// Priority 2: TMDB nextEpisodeToAir with seasonNumber > 0 if >= today.
/// Priority 3: Earliest future regular SeasonSummary with seasonNumber > 0
/// (strictly excluding Season 0 Specials).
/// Fallback: (nextAirDate: null, nextAirLabel: null).
({String? nextAirDate, String? nextAirLabel}) resolveNextUpcomingAirInfo(
  ShowDetail show, {
  DateTime? clock,
}) {
  final now = clock ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  // Priority 1: AniList exact timestamp for anime if in future.
  if (show.isAnime && show.nextAiringEpisode != null) {
    final airingAt = show.nextAiringEpisode!.airingAtDateTime;
    if (airingAt.isAfter(now)) {
      final epNum = show.nextAiringEpisode!.episode;
      final label =
          (show.nextEpisodeToAir != null &&
              show.nextEpisodeToAir!.episodeNumber == epNum)
          ? show.nextEpisodeToAir!.episodeKey
          : 'Ep. $epNum';
      return (
        nextAirDate: airingAt.toUtc().toIso8601String(),
        nextAirLabel: label,
      );
    }
  }

  // Priority 2: TMDB nextEpisodeToAir with seasonNumber > 0 if >= today.
  final nextEp = show.nextEpisodeToAir;
  if (nextEp != null && nextEp.seasonNumber > 0 && nextEp.airDate != null) {
    final parsed = DateTime.tryParse(nextEp.airDate!);
    if (parsed != null) {
      final epDay = DateTime(parsed.year, parsed.month, parsed.day);
      if (!epDay.isBefore(today)) {
        return (nextAirDate: nextEp.airDate, nextAirLabel: nextEp.episodeKey);
      }
    }
  }

  // Priority 3: Earliest future regular SeasonSummary with seasonNumber > 0,
  // strictly excluding Season 0 Specials.
  SeasonSummary? earliestSeason;
  DateTime? earliestSeasonDate;
  for (final season in show.seasons) {
    if (season.seasonNumber <= 0 || season.airDate == null) continue;
    final parsed = DateTime.tryParse(season.airDate!);
    if (parsed == null) continue;
    final seasonDay = DateTime(parsed.year, parsed.month, parsed.day);
    if (!seasonDay.isBefore(today)) {
      if (earliestSeasonDate == null ||
          seasonDay.isBefore(earliestSeasonDate)) {
        earliestSeasonDate = seasonDay;
        earliestSeason = season;
      }
    }
  }

  if (earliestSeason != null) {
    return (
      nextAirDate: earliestSeason.airDate,
      nextAirLabel: 'S${earliestSeason.seasonNumber}',
    );
  }

  return (nextAirDate: null, nextAirLabel: null);
}

/// Parses an upcoming air date string (ISO-8601 or YYYY-MM-DD).
///
/// Returns null if [rawDate] is null, empty, unparseable, or in the past
/// relative to [clock] (or now).
DateTime? parseUpcomingAirDate(String? rawDate, {DateTime? clock}) {
  if (rawDate == null || rawDate.trim().isEmpty) return null;
  final now = clock ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  try {
    final parsed = DateTime.parse(rawDate.trim());
    final isDateOnly = !rawDate.contains('T') && !rawDate.contains(' ');
    if (isDateOnly) {
      final targetDay = DateTime(parsed.year, parsed.month, parsed.day);
      if (targetDay.isBefore(today)) return null;
      return targetDay;
    } else {
      if (parsed.toUtc().isBefore(now.toUtc())) return null;
      return parsed;
    }
  } on FormatException {
    return null;
  }
}

/// Formats an upcoming air date into a human-readable countdown string.
///
/// Handles ISO timestamps with hours/minutes and date-only strings.
({String label, bool isToday}) formatCountdownDisplay(
  AppLocalizations l10n,
  String rawDate, {
  DateTime? clock,
}) {
  final now = clock ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final parsed = DateTime.tryParse(rawDate.trim());
  if (parsed == null) {
    return (label: l10n.countdownToday, isToday: true);
  }

  final isDateOnly = !rawDate.contains('T') && !rawDate.contains(' ');
  if (isDateOnly) {
    final targetDay = DateTime(parsed.year, parsed.month, parsed.day);
    final diffDays = targetDay.difference(today).inDays;
    if (diffDays <= 0) {
      return (label: l10n.countdownToday, isToday: true);
    } else if (diffDays == 1) {
      return (label: l10n.countdownTomorrow, isToday: false);
    } else {
      return (label: l10n.countdownInDays(diffDays), isToday: false);
    }
  } else {
    final diff = parsed.toUtc().difference(now.toUtc());
    final localParsed = parsed.toLocal();
    final localNow = now.toLocal();
    final isSameCalendarDay =
        localParsed.year == localNow.year &&
        localParsed.month == localNow.month &&
        localParsed.day == localNow.day;

    if (diff.inDays >= 1) {
      final days = diff.inDays;
      final hours = diff.inHours % 24;
      return (label: l10n.countdownInDaysHours(days, hours), isToday: false);
    } else if (diff.inHours > 0 || diff.inMinutes > 0) {
      final hours = diff.inHours;
      final minutes = diff.inMinutes % 60;
      return (
        label: l10n.countdownInHoursMinutes(hours, minutes),
        isToday: isSameCalendarDay || diff.inHours < 24,
      );
    } else {
      return (label: l10n.countdownToday, isToday: true);
    }
  }
}

/// Formats a target air label for display.
///
/// Maps `^S(\d+)$` to localized season label, otherwise returns label as is.
String? formatAirTargetLabel(AppLocalizations l10n, String? nextAirLabel) {
  if (nextAirLabel == null || nextAirLabel.trim().isEmpty) return null;
  final match = RegExp(r'^S(\d+)$').firstMatch(nextAirLabel.trim());
  if (match != null) {
    return l10n.countdownSeasonLabel(match.group(1)!);
  }
  return nextAirLabel;
}

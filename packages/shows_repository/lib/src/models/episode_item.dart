import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Domain representation of a single TV episode.
class EpisodeItem extends Equatable {
  /// Creates an [EpisodeItem].
  const new({
    required this.seriesId,
    required this.seasonNumber,
    required this.episodeNumber,
    required this.name,
    this.id,
    this.overview = '',
    this.airDate,
    this.stillPath,
    this.runtimeMinutes,
    this.voteAverage,
    this.voteCount,
    this.episodeType,
    this.displaySeasonNumber,
    this.displayEpisodeNumber,
  });

  /// Creates an [EpisodeItem] from a [TmdbEpisode].
  factory fromTmdb(
    String seriesId,
    TmdbEpisode episode, {
    int? displaySeasonNumber,
    int? displayEpisodeNumber,
  }) {
    return EpisodeItem(
      seriesId: seriesId,
      id: episode.id,
      seasonNumber: episode.seasonNumber,
      episodeNumber: episode.episodeNumber,
      name: episode.name,
      overview: episode.overview,
      airDate: episode.airDate,
      stillPath: episode.stillPath,
      runtimeMinutes: episode.runtime,
      voteAverage: episode.voteAverage,
      voteCount: episode.voteCount,
      episodeType: episode.episodeType,
      displaySeasonNumber: displaySeasonNumber,
      displayEpisodeNumber: displayEpisodeNumber,
    );
  }

  /// Deserializes an [EpisodeItem] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return EpisodeItem(
      seriesId: json['series_id'] as String? ?? '',
      id: (json['id'] as num?)?.toInt(),
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      episodeNumber: (json['episode_number'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      airDate: json['air_date'] as String?,
      stillPath: json['still_path'] as String?,
      runtimeMinutes: (json['runtime_minutes'] as num?)?.toInt(),
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      episodeType: json['episode_type'] as String?,
      displaySeasonNumber: (json['display_season_number'] as num?)?.toInt(),
      displayEpisodeNumber: (json['display_episode_number'] as num?)?.toInt(),
    );
  }

  /// Parent TMDB TV series ID.
  final String seriesId;

  /// TMDB episode ID.
  final int? id;

  /// Season number (0 for specials, 1, 2, ...).
  final int seasonNumber;

  /// Episode number within season.
  final int episodeNumber;

  /// Episode title.
  final String name;

  /// Episode synopsis.
  final String overview;

  /// First broadcast date (YYYY-MM-DD).
  final String? airDate;

  /// Episode thumbnail still path.
  final String? stillPath;

  /// Runtime in minutes.
  final int? runtimeMinutes;

  /// Vote average rating.
  final double? voteAverage;

  /// Total vote count.
  final int? voteCount;

  /// Episode type (e.g. "standard", "finale").
  final String? episodeType;

  /// Optional grouped display season number (e.g. from TMDB Episode Groups).
  final int? displaySeasonNumber;

  /// Optional grouped display episode number within [displaySeasonNumber].
  final int? displayEpisodeNumber;

  /// Canonical episode key formatted as `'S<seasonNumber>E<episodeNumber>'`
  /// (e.g. `'S1E1'`, `'S0E2'`).
  String get episodeKey => 'S${seasonNumber}E$episodeNumber';

  /// User-facing episode key (uses [displaySeasonNumber] and
  /// [displayEpisodeNumber] when split via TMDB Episode Groups).
  String get displayEpisodeKey =>
      (displaySeasonNumber != null && displayEpisodeNumber != null)
      ? 'S${displaySeasonNumber}E$displayEpisodeNumber'
      : episodeKey;

  /// Canonical absolute TMDB episode number when shown inside a split season
  /// whose relative episode number differs from [episodeNumber].
  int? get absoluteEpisodeNumber =>
      (displayEpisodeNumber != null && displayEpisodeNumber != episodeNumber)
      ? episodeNumber
      : null;

  /// Determines whether this episode has already aired compared to
  /// [referenceDate] (defaults to current UTC date).
  ///
  /// Comparison ignores time components and evaluates calendar dates.
  /// If [airDate] is null or unparseable, returns [treatAsAiredIfMissingDate].
  bool isAired({
    DateTime? referenceDate,
    bool treatAsAiredIfMissingDate = false,
  }) {
    final rawDate = airDate;
    if (rawDate == null || rawDate.trim().isEmpty) {
      return treatAsAiredIfMissingDate;
    }
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return treatAsAiredIfMissingDate;

    final ref = referenceDate ?? DateTime.now().toUtc();
    final refDate = DateTime.utc(ref.year, ref.month, ref.day);
    final parsedDate = DateTime.utc(parsed.year, parsed.month, parsed.day);

    return parsedDate.isBefore(refDate) ||
        (parsedDate.year == refDate.year &&
            parsedDate.month == refDate.month &&
            parsedDate.day == refDate.day);
  }

  /// Whether this episode has aired as of right now.
  bool get isAiredNow => isAired();

  /// Whether this episode is scheduled to air in the future.
  ///
  /// Episodes with missing or invalid air dates return false.
  bool get isUpcoming {
    final rawDate = airDate;
    if (rawDate == null || rawDate.trim().isEmpty) return false;
    return !isAired();
  }

  /// Creates a copy of this [EpisodeItem] with updated fields.
  EpisodeItem copyWith({
    String? seriesId,
    int? id,
    int? seasonNumber,
    int? episodeNumber,
    String? name,
    String? overview,
    String? airDate,
    String? stillPath,
    int? runtimeMinutes,
    double? voteAverage,
    int? voteCount,
    String? episodeType,
    int? displaySeasonNumber,
    int? displayEpisodeNumber,
  }) {
    return EpisodeItem(
      seriesId: seriesId ?? this.seriesId,
      id: id ?? this.id,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      name: name ?? this.name,
      overview: overview ?? this.overview,
      airDate: airDate ?? this.airDate,
      stillPath: stillPath ?? this.stillPath,
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      episodeType: episodeType ?? this.episodeType,
      displaySeasonNumber: displaySeasonNumber ?? this.displaySeasonNumber,
      displayEpisodeNumber: displayEpisodeNumber ?? this.displayEpisodeNumber,
    );
  }

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'series_id': seriesId,
    'id': id,
    'season_number': seasonNumber,
    'episode_number': episodeNumber,
    'name': name,
    'overview': overview,
    'air_date': airDate,
    'still_path': stillPath,
    'runtime_minutes': runtimeMinutes,
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'episode_type': episodeType,
    'display_season_number': displaySeasonNumber,
    'display_episode_number': displayEpisodeNumber,
  };

  @override
  List<Object?> get props => [
    seriesId,
    id,
    seasonNumber,
    episodeNumber,
    name,
    overview,
    airDate,
    stillPath,
    runtimeMinutes,
    voteAverage,
    voteCount,
    episodeType,
    displaySeasonNumber,
    displayEpisodeNumber,
  ];
}

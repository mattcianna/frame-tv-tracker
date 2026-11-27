import 'package:equatable/equatable.dart';

/// Represents a single TV episode in TMDB.
class TmdbEpisode extends Equatable {
  /// Creates a [TmdbEpisode].
  const new({
    required this.episodeNumber,
    required this.seasonNumber,
    required this.name,
    this.id,
    this.overview = '',
    this.airDate,
    this.stillPath,
    this.runtime,
    this.voteAverage,
    this.voteCount,
    this.episodeType,
  });

  /// Deserializes a [TmdbEpisode] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbEpisode(
      id: (json['id'] as num?)?.toInt(),
      episodeNumber: (json['episode_number'] as num?)?.toInt() ?? 0,
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      airDate: json['air_date'] as String?,
      stillPath: json['still_path'] as String?,
      runtime: (json['runtime'] as num?)?.toInt(),
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      episodeType: json['episode_type'] as String?,
    );
  }

  /// TMDB episode ID.
  final int? id;

  /// Episode number within its season (e.g. 1, 2, ...).
  final int episodeNumber;

  /// Season number (0 for specials, 1, 2, ...).
  final int seasonNumber;

  /// Episode title.
  final String name;

  /// Episode overview / synopsis.
  final String overview;

  /// Air date formatted as YYYY-MM-DD.
  final String? airDate;

  /// Image path for the episode thumbnail/still.
  final String? stillPath;

  /// Episode duration in minutes.
  final int? runtime;

  /// Average vote rating (0.0 - 10.0).
  final double? voteAverage;

  /// Total vote count.
  final int? voteCount;

  /// Type of episode (e.g. "standard", "mid_season", "finale").
  final String? episodeType;

  /// Canonical episode key formatted as `'S<seasonNumber>E<episodeNumber>'`
  /// (e.g. `'S1E1'`, `'S0E2'`).
  String get episodeKey => 'S${seasonNumber}E$episodeNumber';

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

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'episode_number': episodeNumber,
    'season_number': seasonNumber,
    'name': name,
    'overview': overview,
    'air_date': airDate,
    'still_path': stillPath,
    'runtime': runtime,
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'episode_type': episodeType,
  };

  @override
  List<Object?> get props => [
    id,
    episodeNumber,
    seasonNumber,
    name,
    overview,
    airDate,
    stillPath,
    runtime,
    voteAverage,
    voteCount,
    episodeType,
  ];
}

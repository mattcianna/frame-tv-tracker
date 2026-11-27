import 'package:equatable/equatable.dart';

/// Represents a summary of a TV season within show details.
class TmdbSeasonSummary extends Equatable {
  /// Creates a [TmdbSeasonSummary].
  const new({
    required this.id,
    required this.seasonNumber,
    required this.name,
    this.episodeCount = 0,
    this.airDate,
    this.posterPath,
    this.overview,
    this.voteAverage,
  });

  /// Deserializes a [TmdbSeasonSummary] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbSeasonSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
      airDate: json['air_date'] as String?,
      posterPath: json['poster_path'] as String?,
      overview: json['overview'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
    );
  }

  /// TMDB season ID.
  final int id;

  /// Season number (0 for specials, 1, 2, ...).
  final int seasonNumber;

  /// Season name (e.g. "Season 1", "Specials").
  final String name;

  /// Number of episodes in this season.
  final int episodeCount;

  /// Air date of the first episode.
  final String? airDate;

  /// Season poster image path.
  final String? posterPath;

  /// Season overview / synopsis.
  final String? overview;

  /// Average vote rating for this season.
  final double? voteAverage;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'season_number': seasonNumber,
    'name': name,
    'episode_count': episodeCount,
    'air_date': airDate,
    'poster_path': posterPath,
    'overview': overview,
    'vote_average': voteAverage,
  };

  @override
  List<Object?> get props => [
    id,
    seasonNumber,
    name,
    episodeCount,
    airDate,
    posterPath,
    overview,
    voteAverage,
  ];
}

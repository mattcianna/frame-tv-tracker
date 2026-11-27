import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Summary of a TV season as included in show details.
class SeasonSummary extends Equatable {
  /// Creates a [SeasonSummary].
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

  /// Creates a [SeasonSummary] from a [TmdbSeasonSummary].
  factory fromTmdb(TmdbSeasonSummary tmdb) {
    return SeasonSummary(
      id: tmdb.id,
      seasonNumber: tmdb.seasonNumber,
      name: tmdb.name,
      episodeCount: tmdb.episodeCount,
      airDate: tmdb.airDate,
      posterPath: tmdb.posterPath,
      overview: tmdb.overview,
      voteAverage: tmdb.voteAverage,
    );
  }

  /// Deserializes a [SeasonSummary] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return SeasonSummary(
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

  /// Season title or name.
  final String name;

  /// Number of episodes in this season.
  final int episodeCount;

  /// First broadcast date (YYYY-MM-DD).
  final String? airDate;

  /// Season poster image path.
  final String? posterPath;

  /// Season overview.
  final String? overview;

  /// Vote average rating.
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

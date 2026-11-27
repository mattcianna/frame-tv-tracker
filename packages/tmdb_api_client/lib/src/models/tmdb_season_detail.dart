import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/src/models/tmdb_episode.dart';

/// Detailed information about a TV season including its full episode list.
class TmdbSeasonDetail extends Equatable {
  /// Creates a [TmdbSeasonDetail].
  const new({
    required this.id,
    required this.seasonNumber,
    required this.name,
    this.overview = '',
    this.airDate,
    this.posterPath,
    this.episodes = const [],
    this.voteAverage,
  });

  /// Deserializes a [TmdbSeasonDetail] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawEpisodes = json['episodes'];
    final episodes = rawEpisodes is List
        ? rawEpisodes
              .whereType<Map<String, dynamic>>()
              .map(TmdbEpisode.fromJson)
              .toList()
        : <TmdbEpisode>[];

    return TmdbSeasonDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      airDate: json['air_date'] as String?,
      posterPath: json['poster_path'] as String?,
      episodes: episodes,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
    );
  }

  /// TMDB season ID.
  final int id;

  /// Season number (0 for specials, 1, 2, ...).
  final int seasonNumber;

  /// Season name.
  final String name;

  /// Season overview.
  final String overview;

  /// Air date formatted as YYYY-MM-DD.
  final String? airDate;

  /// Season poster image path.
  final String? posterPath;

  /// Full list of episodes in this season.
  final List<TmdbEpisode> episodes;

  /// Average vote rating.
  final double? voteAverage;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'season_number': seasonNumber,
    'name': name,
    'overview': overview,
    'air_date': airDate,
    'poster_path': posterPath,
    'episodes': episodes.map((e) => e.toJson()).toList(),
    'vote_average': voteAverage,
  };

  @override
  List<Object?> get props => [
    id,
    seasonNumber,
    name,
    overview,
    airDate,
    posterPath,
    episodes,
    voteAverage,
  ];
}

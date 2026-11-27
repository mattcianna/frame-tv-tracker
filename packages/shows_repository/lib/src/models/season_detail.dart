import 'package:equatable/equatable.dart';
import 'package:shows_repository/src/models/episode_item.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Detailed information about a TV season including its full sorted episodes.
class SeasonDetail extends Equatable {
  /// Creates a [SeasonDetail].
  const new({
    required this.id,
    required this.seriesId,
    required this.seasonNumber,
    required this.name,
    this.overview = '',
    this.airDate,
    this.posterPath,
    this.episodes = const [],
    this.voteAverage,
  });

  /// Creates a [SeasonDetail] from a [TmdbSeasonDetail].
  factory fromTmdb(String seriesId, TmdbSeasonDetail tmdb) {
    final sortedEpisodes =
        tmdb.episodes.map((e) => EpisodeItem.fromTmdb(seriesId, e)).toList()
          ..sort(
            (a, b) => EpisodeComparator.compare(a.episodeKey, b.episodeKey),
          );

    return SeasonDetail(
      id: tmdb.id,
      seriesId: seriesId,
      seasonNumber: tmdb.seasonNumber,
      name: tmdb.name,
      overview: tmdb.overview,
      airDate: tmdb.airDate,
      posterPath: tmdb.posterPath,
      episodes: sortedEpisodes,
      voteAverage: tmdb.voteAverage,
    );
  }

  /// Deserializes a [SeasonDetail] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final seriesId = json['series_id'] as String? ?? '';
    final rawEpisodes = json['episodes'];
    final episodes = rawEpisodes is List
        ? (rawEpisodes
              .whereType<Map<String, dynamic>>()
              .map(EpisodeItem.fromJson)
              .toList()
            ..sort(
              (a, b) => EpisodeComparator.compare(a.episodeKey, b.episodeKey),
            ))
        : <EpisodeItem>[];

    return SeasonDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      seriesId: seriesId,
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

  /// Parent TV series ID.
  final String seriesId;

  /// Season number (0 for specials, 1, 2, ...).
  final int seasonNumber;

  /// Season name.
  final String name;

  /// Season synopsis.
  final String overview;

  /// Air date (YYYY-MM-DD).
  final String? airDate;

  /// Season poster image path.
  final String? posterPath;

  /// Episodes in this season, sorted by canonical episode key.
  final List<EpisodeItem> episodes;

  /// Vote average rating.
  final double? voteAverage;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'series_id': seriesId,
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
    seriesId,
    seasonNumber,
    name,
    overview,
    airDate,
    posterPath,
    episodes,
    voteAverage,
  ];
}

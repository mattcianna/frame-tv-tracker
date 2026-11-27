import 'package:equatable/equatable.dart';

/// Lightweight summary of a TV show (returned in searches, trending, discover).
class TmdbShowSummary extends Equatable {
  /// Creates a [TmdbShowSummary].
  const new({
    required this.id,
    required this.name,
    this.originalName,
    this.overview = '',
    this.posterPath,
    this.backdropPath,
    this.firstAirDate,
    this.genreIds = const [],
    this.originCountry = const [],
    this.originalLanguage,
    this.popularity,
    this.voteAverage,
    this.voteCount,
    this.status,
  });

  /// Deserializes a [TmdbShowSummary] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawGenreIds = json['genre_ids'];
    final genreIds = rawGenreIds is List
        ? rawGenreIds.whereType<num>().map((e) => e.toInt()).toList()
        : <int>[];

    final rawOriginCountry = json['origin_country'];
    final originCountry = rawOriginCountry is List
        ? rawOriginCountry.whereType<String>().toList()
        : <String>[];

    return TmdbShowSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      originalName: json['original_name'] as String?,
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      genreIds: genreIds,
      originCountry: originCountry,
      originalLanguage: json['original_language'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble(),
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      status: json['status'] as String?,
    );
  }

  /// TMDB TV show ID.
  final int id;

  /// Localized or primary title.
  final String name;

  /// Original language title.
  final String? originalName;

  /// Synopsis/overview.
  final String overview;

  /// Poster image path.
  final String? posterPath;

  /// Backdrop image path.
  final String? backdropPath;

  /// First broadcast date (YYYY-MM-DD).
  final String? firstAirDate;

  /// List of TMDB genre IDs.
  final List<int> genreIds;

  /// Origin countries (e.g. ['US'], ['JP']).
  final List<String> originCountry;

  /// ISO 639-1 language code (e.g. 'en', 'ja').
  final String? originalLanguage;

  /// Popularity score.
  final double? popularity;

  /// Average vote rating (0.0 - 10.0).
  final double? voteAverage;

  /// Total vote count.
  final int? voteCount;

  /// Production status (e.g. "Returning Series", "Ended", "Canceled").
  final String? status;

  /// Whether the series airing status is unclear.
  bool get isUnclear => status == 'Unclear';

  /// Whether the series has reached conclusion (Ended or Canceled).
  bool get isConcluded => status == 'Ended' || status == 'Canceled';

  /// Whether the series is actively ongoing or returning.
  bool get isOngoing =>
      status == 'Returning Series' ||
      status == 'In Production' ||
      status == 'Planned' ||
      status == 'Pilot';

  /// Whether this title qualifies as anime per canonical contract:
  /// Genre 16 (Animation) AND
  /// (originCountry contains 'JP' OR originalLanguage == 'ja').
  bool get isAnime =>
      genreIds.contains(16) &&
      (originCountry.contains('JP') || originalLanguage == 'ja');

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'original_name': originalName,
    'overview': overview,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'first_air_date': firstAirDate,
    'genre_ids': genreIds,
    'origin_country': originCountry,
    'original_language': originalLanguage,
    'popularity': popularity,
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'status': status,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    originalName,
    overview,
    posterPath,
    backdropPath,
    firstAirDate,
    genreIds,
    originCountry,
    originalLanguage,
    popularity,
    voteAverage,
    voteCount,
    status,
  ];
}

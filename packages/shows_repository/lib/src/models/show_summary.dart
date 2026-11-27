import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Summary representation of a TV show in search, trending, or discover feeds.
class ShowSummary extends Equatable {
  /// Creates a [ShowSummary].
  const new({
    required this.id,
    required this.title,
    this.originalTitle,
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
    this.isAnime = false,
  });

  /// Creates a [ShowSummary] from a [TmdbShowSummary].
  factory fromTmdb(TmdbShowSummary tmdb) {
    return ShowSummary(
      id: tmdb.id,
      title: tmdb.name,
      originalTitle: tmdb.originalName,
      overview: tmdb.overview,
      posterPath: tmdb.posterPath,
      backdropPath: tmdb.backdropPath,
      firstAirDate: tmdb.firstAirDate,
      genreIds: tmdb.genreIds,
      originCountry: tmdb.originCountry,
      originalLanguage: tmdb.originalLanguage,
      popularity: tmdb.popularity,
      voteAverage: tmdb.voteAverage,
      voteCount: tmdb.voteCount,
      status: tmdb.status,
      isAnime: tmdb.isAnime,
    );
  }

  /// Deserializes a [ShowSummary] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawGenreIds = json['genre_ids'];
    final genreIds = rawGenreIds is List
        ? rawGenreIds.whereType<num>().map((e) => e.toInt()).toList()
        : <int>[];

    final rawOriginCountry = json['origin_country'];
    final originCountry = rawOriginCountry is List
        ? rawOriginCountry.whereType<String>().toList()
        : <String>[];

    final isAnimeExplicit = json['is_anime'] as bool?;
    final isAnimeComputed =
        genreIds.contains(16) &&
        (originCountry.contains('JP') ||
            (json['original_language'] as String?) == 'ja');

    return ShowSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? json['name'] as String? ?? '',
      originalTitle:
          json['original_title'] as String? ?? json['original_name'] as String?,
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
      isAnime: isAnimeExplicit ?? isAnimeComputed,
    );
  }

  /// TMDB TV show ID.
  final int id;

  /// String series identifier matching Firestore document key format.
  String get seriesId => '$id';

  /// Primary localized or romanized show title.
  final String title;

  /// Original native title.
  final String? originalTitle;

  /// Synopsis or overview.
  final String overview;

  /// TMDB poster image path.
  final String? posterPath;

  /// TMDB backdrop image path.
  final String? backdropPath;

  /// First broadcast date (YYYY-MM-DD).
  final String? firstAirDate;

  /// TMDB genre IDs.
  final List<int> genreIds;

  /// Country origin codes (e.g. ['US'], ['JP']).
  final List<String> originCountry;

  /// ISO 639-1 language code (e.g. 'en', 'ja').
  final String? originalLanguage;

  /// TMDB popularity score.
  final double? popularity;

  /// Average vote score (0.0 - 10.0).
  final double? voteAverage;

  /// Vote count.
  final int? voteCount;

  /// Production broadcast status
  /// (e.g. "Returning Series", "Ended", "Canceled").
  final String? status;

  /// Whether this title qualifies as anime.
  final bool isAnime;

  /// Whether the series has reached conclusion (Ended or Canceled).
  bool get isConcluded => status == 'Ended' || status == 'Canceled';

  /// Whether the series status is to be determined or unclear.
  bool get isUnclear => status == 'Unclear';

  /// Whether the series is actively ongoing or returning.
  bool get isOngoing =>
      status == 'Returning Series' ||
      status == 'In Production' ||
      status == 'Planned' ||
      status == 'Pilot';

  /// Creates a copy of this [ShowSummary] with given fields replaced.
  ShowSummary copyWith({
    int? id,
    String? title,
    String? originalTitle,
    String? overview,
    String? posterPath,
    String? backdropPath,
    String? firstAirDate,
    List<int>? genreIds,
    List<String>? originCountry,
    String? originalLanguage,
    double? popularity,
    double? voteAverage,
    int? voteCount,
    String? status,
    bool? isAnime,
  }) {
    return ShowSummary(
      id: id ?? this.id,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      overview: overview ?? this.overview,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      firstAirDate: firstAirDate ?? this.firstAirDate,
      genreIds: genreIds ?? this.genreIds,
      originCountry: originCountry ?? this.originCountry,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      popularity: popularity ?? this.popularity,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      status: status ?? this.status,
      isAnime: isAnime ?? this.isAnime,
    );
  }

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'series_id': seriesId,
    'title': title,
    'original_title': originalTitle,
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
    'is_anime': isAnime,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    originalTitle,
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
    isAnime,
  ];
}

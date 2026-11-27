import 'package:anime_api_client/anime_api_client.dart';
import 'package:equatable/equatable.dart';
import 'package:shows_repository/src/models/episode_item.dart';
import 'package:shows_repository/src/models/season_summary.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Unified domain model for a TV show merging TMDB details with
/// optional AniList/Jikan enrichments.
class ShowDetail extends Equatable {
  /// Creates a [ShowDetail].
  const new({
    required this.id,
    required this.title,
    this.originalTitle,
    this.overview = '',
    this.posterPath,
    this.backdropPath,
    this.firstAirDate,
    this.lastAirDate,
    this.status,
    this.tagline,
    this.genres = const [],
    this.originCountry = const [],
    this.originalLanguage,
    this.numberOfEpisodes = 0,
    this.numberOfSeasons = 0,
    this.seasons = const [],
    this.lastEpisodeToAir,
    this.nextEpisodeToAir,
    this.watchRegion,
    this.watchProviders,
    this.watchProvidersByCountry = const {},
    this.trailers = const [],
    this.isAnime = false,
    this.voteAverage,
    this.voteCount,
    this.contentRatings = const {},
    this.anilistId,
    this.malId,
    this.romajiTitle,
    this.nativeTitle,
    this.animeFormat,
    this.nextAiringEpisode,
    this.meanScore,
    this.studios = const [],
    this.sequels = const [],
    this.seasonsEpisodeGroupId,
    this.seasonsSplitChecked = false,
    this.type,
    this.inProduction = false,
    this.statusDiscriminationChecked = false,
    this.statusDiscriminationVersion = currentStatusVersion,
  });

  /// Creates a [ShowDetail] from a [TmdbShowDetail], optional [watchRegion],
  /// and optional [AnimeMetadata].
  factory fromTmdb(
    TmdbShowDetail tmdb, {
    String? watchRegion,
    AnimeMetadata? animeMetadata,
    String? overrideStatus,
    bool statusDiscriminationChecked = false,
  }) {
    final regionKey = watchRegion?.toUpperCase();
    final providers = regionKey != null
        ? tmdb.watchProvidersByCountry[regionKey]
        : null;

    final seriesId = '${tmdb.id}';
    final lastEp = tmdb.lastEpisodeToAir != null
        ? EpisodeItem.fromTmdb(seriesId, tmdb.lastEpisodeToAir!)
        : null;
    final nextEp = tmdb.nextEpisodeToAir != null
        ? EpisodeItem.fromTmdb(seriesId, tmdb.nextEpisodeToAir!)
        : null;

    final seasons = tmdb.seasons.map(SeasonSummary.fromTmdb).toList();

    return ShowDetail(
      id: tmdb.id,
      title: tmdb.name,
      originalTitle: tmdb.originalName,
      overview: tmdb.overview,
      posterPath: tmdb.posterPath,
      backdropPath: tmdb.backdropPath,
      firstAirDate: tmdb.firstAirDate,
      lastAirDate: tmdb.lastAirDate,
      status: overrideStatus ?? tmdb.status,
      type: tmdb.type,
      inProduction: tmdb.inProduction,
      statusDiscriminationChecked: statusDiscriminationChecked,
      tagline: tmdb.tagline,
      genres: tmdb.genres,
      originCountry: tmdb.originCountry,
      originalLanguage: tmdb.originalLanguage,
      numberOfEpisodes: tmdb.numberOfEpisodes,
      numberOfSeasons: tmdb.numberOfSeasons,
      seasons: seasons,
      lastEpisodeToAir: lastEp,
      nextEpisodeToAir: nextEp,
      watchRegion: watchRegion,
      watchProviders: providers,
      watchProvidersByCountry: tmdb.watchProvidersByCountry,
      trailers: tmdb.videos,
      isAnime: tmdb.isAnime,
      voteAverage: tmdb.voteAverage,
      voteCount: tmdb.voteCount,
      contentRatings: tmdb.contentRatings,
      anilistId: animeMetadata?.anilistId,
      malId: animeMetadata?.malId,
      romajiTitle: animeMetadata?.romajiTitle,
      nativeTitle: animeMetadata?.nativeTitle,
      animeFormat: animeMetadata?.format,
      nextAiringEpisode: animeMetadata?.nextAiringEpisode,
      meanScore: animeMetadata?.meanScore,
      studios: animeMetadata?.studios ?? const [],
      sequels: animeMetadata?.sequels ?? const [],
    );
  }

  /// Deserializes a [ShowDetail] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? rawGenres
              .whereType<Map<String, dynamic>>()
              .map(TmdbGenre.fromJson)
              .toList()
        : <TmdbGenre>[];

    final rawOriginCountry = json['origin_country'];
    final originCountry = rawOriginCountry is List
        ? rawOriginCountry.whereType<String>().toList()
        : <String>[];

    final rawSeasons = json['seasons'];
    final seasons = rawSeasons is List
        ? rawSeasons
              .whereType<Map<String, dynamic>>()
              .map(SeasonSummary.fromJson)
              .toList()
        : <SeasonSummary>[];

    final rawLastEp = json['last_episode_to_air'];
    final lastEpisodeToAir = rawLastEp is Map<String, dynamic>
        ? EpisodeItem.fromJson(rawLastEp)
        : null;

    final rawNextEp = json['next_episode_to_air'];
    final nextEpisodeToAir = rawNextEp is Map<String, dynamic>
        ? EpisodeItem.fromJson(rawNextEp)
        : null;

    final rawProvidersByCountry = json['watch_providers_by_country'];
    final watchProvidersByCountry = <String, TmdbCountryWatchProviders>{};
    if (rawProvidersByCountry is Map<String, dynamic>) {
      for (final entry in rawProvidersByCountry.entries) {
        if (entry.value is Map<String, dynamic>) {
          watchProvidersByCountry[entry.key] =
              TmdbCountryWatchProviders.fromJson(
                entry.value as Map<String, dynamic>,
              );
        }
      }
    }

    final rawProviders = json['watch_providers'];
    final watchProviders = rawProviders is Map<String, dynamic>
        ? TmdbCountryWatchProviders.fromJson(rawProviders)
        : null;

    final rawTrailers = json['trailers'];
    final trailers = rawTrailers is List
        ? rawTrailers
              .whereType<Map<String, dynamic>>()
              .map(TmdbVideo.fromJson)
              .toList()
        : <TmdbVideo>[];

    final rawRatings = json['content_ratings'];
    final contentRatings = rawRatings is Map<String, dynamic>
        ? Map<String, String>.from(rawRatings)
        : <String, String>{};

    final rawNextAiring = json['next_airing_episode'];
    final nextAiringEpisode = rawNextAiring is Map<String, dynamic>
        ? AnimeNextAiringEpisode.fromJson(rawNextAiring)
        : null;

    final rawStudios = json['studios'];
    final studios = rawStudios is List
        ? rawStudios.whereType<String>().toList()
        : <String>[];

    final rawSequels = json['sequels'];
    final sequels = rawSequels is List
        ? rawSequels
              .whereType<Map<String, dynamic>>()
              .map(AnimeSequel.fromJson)
              .toList()
        : <AnimeSequel>[];

    return ShowDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? json['name'] as String? ?? '',
      originalTitle:
          json['original_title'] as String? ?? json['original_name'] as String?,
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      lastAirDate: json['last_air_date'] as String?,
      status: json['status'] as String?,
      tagline: json['tagline'] as String?,
      genres: genres,
      originCountry: originCountry,
      originalLanguage: json['original_language'] as String?,
      numberOfEpisodes: (json['number_of_episodes'] as num?)?.toInt() ?? 0,
      numberOfSeasons: (json['number_of_seasons'] as num?)?.toInt() ?? 0,
      seasons: seasons,
      lastEpisodeToAir: lastEpisodeToAir,
      nextEpisodeToAir: nextEpisodeToAir,
      watchRegion: json['watch_region'] as String?,
      watchProviders: watchProviders,
      watchProvidersByCountry: watchProvidersByCountry,
      trailers: trailers,
      isAnime: json['is_anime'] as bool? ?? false,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      contentRatings: contentRatings,
      anilistId: (json['anilist_id'] as num?)?.toInt(),
      malId: (json['mal_id'] as num?)?.toInt(),
      romajiTitle: json['romaji_title'] as String?,
      nativeTitle: json['native_title'] as String?,
      animeFormat: json['anime_format'] as String?,
      nextAiringEpisode: nextAiringEpisode,
      meanScore: (json['mean_score'] as num?)?.toInt(),
      studios: studios,
      sequels: sequels,
      seasonsEpisodeGroupId: json['seasons_episode_group_id'] as String?,
      seasonsSplitChecked: json['seasons_split_checked'] as bool? ?? false,
      type: json['type'] as String?,
      inProduction: json['in_production'] as bool? ?? false,
      statusDiscriminationChecked:
          json['status_discrimination_checked'] as bool? ?? false,
      statusDiscriminationVersion:
          (json['status_discrimination_version'] as num?)?.toInt() ?? 0,
    );
  }

  /// TMDB TV series ID.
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

  /// Last broadcast date (YYYY-MM-DD).
  final String? lastAirDate;

  /// Broadcast status (e.g. "Returning Series", "Ended", "Canceled").
  final String? status;

  /// Tagline.
  final String? tagline;

  /// List of show genres.
  final List<TmdbGenre> genres;

  /// Country origin codes (e.g. ['US'], ['JP']).
  final List<String> originCountry;

  /// ISO 639-1 language code (e.g. 'en', 'ja').
  final String? originalLanguage;

  /// Total number of aired episodes across all seasons.
  final int numberOfEpisodes;

  /// Total number of seasons.
  final int numberOfSeasons;

  /// Season summaries.
  final List<SeasonSummary> seasons;

  /// Most recently aired episode if available.
  final EpisodeItem? lastEpisodeToAir;

  /// Next scheduled episode if available.
  final EpisodeItem? nextEpisodeToAir;

  /// Target watch provider region code (e.g. 'US', 'IT') if requested.
  final String? watchRegion;

  /// Watch providers for [watchRegion] if available.
  final TmdbCountryWatchProviders? watchProviders;

  /// All watch providers indexed by country code (ISO 3166-1 alpha-2).
  final Map<String, TmdbCountryWatchProviders> watchProvidersByCountry;

  /// Video clips and trailers.
  final List<TmdbVideo> trailers;

  /// Whether this title qualifies as anime.
  final bool isAnime;

  /// Average vote rating (0.0 - 10.0).
  final double? voteAverage;

  /// Total vote count.
  final int? voteCount;

  /// Content rating certificates by country (e.g. {'US': 'TV-MA'}).
  final Map<String, String> contentRatings;

  // ---------------------------------------------------------------------------
  // Anime enrichment fields (AniList GraphQL / Jikan v4)
  // ---------------------------------------------------------------------------

  /// AniList media ID.
  final int? anilistId;

  /// MyAnimeList anime ID.
  final int? malId;

  /// Romaji romanized title from AniList/MAL.
  final String? romajiTitle;

  /// Native Japanese title (kanji/kana).
  final String? nativeTitle;

  /// Anime release format (e.g. "TV", "MOVIE", "OVA", "ONA", "SPECIAL").
  final String? animeFormat;

  /// Next episode release schedule if currently airing.
  final AnimeNextAiringEpisode? nextAiringEpisode;

  /// Community mean score (0 to 100).
  final int? meanScore;

  /// Producing animation studios.
  final List<String> studios;

  /// Direct sequel anime entries.
  final List<AnimeSequel> sequels;

  /// Selected TMDB Type-6 Episode Group ID when a collapsed single-season anime
  /// is split into broadcast seasons.
  final String? seasonsEpisodeGroupId;

  /// Whether Episode Group season-split detection has already been evaluated.
  final bool seasonsSplitChecked;

  /// Show type (e.g. "Scripted", "Miniseries", "Documentary").
  final String? type;

  /// Whether the show is currently in production.
  final bool inProduction;

  /// Whether 3-state status discrimination has been verified for this entry.
  final bool statusDiscriminationChecked;

  /// Cache schema version for [statusDiscriminationChecked].
  static const int currentStatusVersion = 2;

  /// Cache schema version for [statusDiscriminationChecked].
  final int statusDiscriminationVersion;

  /// Whether the series broadcast status is unclear / to be determined.
  bool get isUnclear => status == 'Unclear';

  /// Whether the series has reached conclusion (Ended or Canceled).
  bool get isConcluded => status == 'Ended' || status == 'Canceled';

  /// Whether the series is actively ongoing or returning.
  bool get isOngoing =>
      status == 'Returning Series' ||
      status == 'In Production' ||
      status == 'Planned' ||
      status == 'Pilot' ||
      inProduction;

  /// Convenience getter for YouTube trailer keys.
  List<String> get youtubeTrailerKeys => trailers
      .where((v) => v.site.toLowerCase() == 'youtube' && v.key.isNotEmpty)
      .map((v) => v.key)
      .toList();

  /// Creates a copy of this [ShowDetail] with updated watch region.
  ShowDetail copyWithWatchRegion(String region) {
    final regionKey = region.toUpperCase();
    final providers = watchProvidersByCountry[regionKey];
    return copyWith(watchRegion: region, watchProviders: providers);
  }

  /// Creates a copy of this [ShowDetail] with given fields replaced.
  ShowDetail copyWith({
    int? id,
    String? title,
    String? originalTitle,
    String? overview,
    String? posterPath,
    String? backdropPath,
    String? firstAirDate,
    String? lastAirDate,
    String? status,
    String? tagline,
    List<TmdbGenre>? genres,
    List<String>? originCountry,
    String? originalLanguage,
    int? numberOfEpisodes,
    int? numberOfSeasons,
    List<SeasonSummary>? seasons,
    EpisodeItem? lastEpisodeToAir,
    EpisodeItem? nextEpisodeToAir,
    String? watchRegion,
    TmdbCountryWatchProviders? watchProviders,
    Map<String, TmdbCountryWatchProviders>? watchProvidersByCountry,
    List<TmdbVideo>? trailers,
    bool? isAnime,
    double? voteAverage,
    int? voteCount,
    Map<String, String>? contentRatings,
    int? anilistId,
    int? malId,
    String? romajiTitle,
    String? nativeTitle,
    String? animeFormat,
    AnimeNextAiringEpisode? nextAiringEpisode,
    int? meanScore,
    List<String>? studios,
    List<AnimeSequel>? sequels,
    String? seasonsEpisodeGroupId,
    bool? seasonsSplitChecked,
    String? type,
    bool? inProduction,
    bool? statusDiscriminationChecked,
    int? statusDiscriminationVersion,
  }) {
    return ShowDetail(
      id: id ?? this.id,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      overview: overview ?? this.overview,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      firstAirDate: firstAirDate ?? this.firstAirDate,
      lastAirDate: lastAirDate ?? this.lastAirDate,
      status: status ?? this.status,
      tagline: tagline ?? this.tagline,
      genres: genres ?? this.genres,
      originCountry: originCountry ?? this.originCountry,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      numberOfEpisodes: numberOfEpisodes ?? this.numberOfEpisodes,
      numberOfSeasons: numberOfSeasons ?? this.numberOfSeasons,
      seasons: seasons ?? this.seasons,
      lastEpisodeToAir: lastEpisodeToAir ?? this.lastEpisodeToAir,
      nextEpisodeToAir: nextEpisodeToAir ?? this.nextEpisodeToAir,
      watchRegion: watchRegion ?? this.watchRegion,
      watchProviders: watchProviders ?? this.watchProviders,
      watchProvidersByCountry:
          watchProvidersByCountry ?? this.watchProvidersByCountry,
      trailers: trailers ?? this.trailers,
      isAnime: isAnime ?? this.isAnime,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      contentRatings: contentRatings ?? this.contentRatings,
      anilistId: anilistId ?? this.anilistId,
      malId: malId ?? this.malId,
      romajiTitle: romajiTitle ?? this.romajiTitle,
      nativeTitle: nativeTitle ?? this.nativeTitle,
      animeFormat: animeFormat ?? this.animeFormat,
      nextAiringEpisode: nextAiringEpisode ?? this.nextAiringEpisode,
      meanScore: meanScore ?? this.meanScore,
      studios: studios ?? this.studios,
      sequels: sequels ?? this.sequels,
      seasonsEpisodeGroupId:
          seasonsEpisodeGroupId ?? this.seasonsEpisodeGroupId,
      seasonsSplitChecked: seasonsSplitChecked ?? this.seasonsSplitChecked,
      type: type ?? this.type,
      inProduction: inProduction ?? this.inProduction,
      statusDiscriminationChecked:
          statusDiscriminationChecked ?? this.statusDiscriminationChecked,
      statusDiscriminationVersion:
          statusDiscriminationVersion ?? this.statusDiscriminationVersion,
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
    'last_air_date': lastAirDate,
    'status': status,
    'tagline': tagline,
    'genres': genres.map((g) => g.toJson()).toList(),
    'origin_country': originCountry,
    'original_language': originalLanguage,
    'number_of_episodes': numberOfEpisodes,
    'number_of_seasons': numberOfSeasons,
    'seasons': seasons.map((s) => s.toJson()).toList(),
    'last_episode_to_air': lastEpisodeToAir?.toJson(),
    'next_episode_to_air': nextEpisodeToAir?.toJson(),
    'watch_region': watchRegion,
    'watch_providers': watchProviders?.toJson(),
    'watch_providers_by_country': {
      for (final entry in watchProvidersByCountry.entries)
        entry.key: entry.value.toJson(),
    },
    'trailers': trailers.map((v) => v.toJson()).toList(),
    'is_anime': isAnime,
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'content_ratings': contentRatings,
    'anilist_id': anilistId,
    'mal_id': malId,
    'romaji_title': romajiTitle,
    'native_title': nativeTitle,
    'anime_format': animeFormat,
    'next_airing_episode': nextAiringEpisode?.toJson(),
    'mean_score': meanScore,
    'studios': studios,
    'sequels': sequels.map((s) => s.toJson()).toList(),
    'seasons_episode_group_id': seasonsEpisodeGroupId,
    'seasons_split_checked': seasonsSplitChecked,
    'type': type,
    'in_production': inProduction,
    'status_discrimination_checked': statusDiscriminationChecked,
    'status_discrimination_version': statusDiscriminationVersion,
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
    lastAirDate,
    status,
    tagline,
    genres,
    originCountry,
    originalLanguage,
    numberOfEpisodes,
    numberOfSeasons,
    seasons,
    lastEpisodeToAir,
    nextEpisodeToAir,
    watchRegion,
    watchProviders,
    watchProvidersByCountry,
    trailers,
    isAnime,
    voteAverage,
    voteCount,
    contentRatings,
    anilistId,
    malId,
    romajiTitle,
    nativeTitle,
    animeFormat,
    nextAiringEpisode,
    meanScore,
    studios,
    sequels,
    seasonsEpisodeGroupId,
    seasonsSplitChecked,
    type,
    inProduction,
    statusDiscriminationChecked,
    statusDiscriminationVersion,
  ];
}

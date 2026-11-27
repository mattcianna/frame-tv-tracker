import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/src/models/tmdb_creator.dart';
import 'package:tmdb_api_client/src/models/tmdb_episode.dart';
import 'package:tmdb_api_client/src/models/tmdb_episode_group.dart';
import 'package:tmdb_api_client/src/models/tmdb_external_ids.dart';
import 'package:tmdb_api_client/src/models/tmdb_genre.dart';
import 'package:tmdb_api_client/src/models/tmdb_network.dart';
import 'package:tmdb_api_client/src/models/tmdb_season_summary.dart';
import 'package:tmdb_api_client/src/models/tmdb_video.dart';
import 'package:tmdb_api_client/src/models/tmdb_watch_provider.dart';

/// Complete details of a TV show with seasons, external IDs, watch providers,
/// and video trailers.
class TmdbShowDetail extends Equatable {
  /// Creates a [TmdbShowDetail].
  const new({
    required this.id,
    required this.name,
    this.originalName,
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
    this.networks = const [],
    this.createdBy = const [],
    this.numberOfEpisodes = 0,
    this.numberOfSeasons = 0,
    this.seasons = const [],
    this.lastEpisodeToAir,
    this.nextEpisodeToAir,
    this.externalIds,
    this.watchProvidersByCountry = const {},
    this.videos = const [],
    this.voteAverage,
    this.voteCount,
    this.contentRatings = const {},
    this.episodeGroups = const [],
    this.type,
    this.inProduction = false,
  });

  /// Deserializes a [TmdbShowDetail] from JSON map.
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

    final rawNetworks = json['networks'];
    final networks = rawNetworks is List
        ? rawNetworks
              .whereType<Map<String, dynamic>>()
              .map(TmdbNetwork.fromJson)
              .toList()
        : <TmdbNetwork>[];

    final rawCreatedBy = json['created_by'];
    final createdBy = rawCreatedBy is List
        ? rawCreatedBy
              .whereType<Map<String, dynamic>>()
              .map(TmdbCreator.fromJson)
              .toList()
        : <TmdbCreator>[];

    final rawSeasons = json['seasons'];
    final seasons = rawSeasons is List
        ? rawSeasons
              .whereType<Map<String, dynamic>>()
              .map(TmdbSeasonSummary.fromJson)
              .toList()
        : <TmdbSeasonSummary>[];

    final rawLastEp = json['last_episode_to_air'];
    final lastEpisodeToAir = rawLastEp is Map<String, dynamic>
        ? TmdbEpisode.fromJson(rawLastEp)
        : null;

    final rawNextEp = json['next_episode_to_air'];
    final nextEpisodeToAir = rawNextEp is Map<String, dynamic>
        ? TmdbEpisode.fromJson(rawNextEp)
        : null;

    final rawExternalIds = json['external_ids'];
    final externalIds = rawExternalIds is Map<String, dynamic>
        ? TmdbExternalIds.fromJson(rawExternalIds)
        : null;

    // Watch providers might be under 'watch/providers' or 'watch_providers'
    final rawProviders = json['watch/providers'] ?? json['watch_providers'];
    final providersResults = rawProviders is Map<String, dynamic>
        ? rawProviders['results']
        : null;
    final watchProvidersByCountry = <String, TmdbCountryWatchProviders>{};
    if (providersResults is Map<String, dynamic>) {
      for (final entry in providersResults.entries) {
        if (entry.value is Map<String, dynamic>) {
          watchProvidersByCountry[entry.key] =
              TmdbCountryWatchProviders.fromJson(
                entry.value as Map<String, dynamic>,
              );
        }
      }
    }

    // Videos might be under 'videos' -> 'results' or 'videos'
    final rawVideos = json['videos'];
    final rawVideosList = rawVideos is Map<String, dynamic>
        ? rawVideos['results']
        : rawVideos is List
        ? rawVideos
        : null;
    final videos = rawVideosList is List
        ? rawVideosList
              .whereType<Map<String, dynamic>>()
              .map(TmdbVideo.fromJson)
              .toList()
        : <TmdbVideo>[];

    // Content ratings under 'content_ratings' -> 'results'
    final rawRatings = json['content_ratings'];
    final rawRatingsList = rawRatings is Map<String, dynamic>
        ? rawRatings['results']
        : null;
    final contentRatings = <String, String>{};
    if (rawRatingsList is List) {
      for (final item in rawRatingsList) {
        if (item is Map<String, dynamic>) {
          final country = item['iso_3166_1'] as String?;
          final rating = item['rating'] as String?;
          if (country != null && rating != null && rating.isNotEmpty) {
            contentRatings[country] = rating;
          }
        }
      }
    }

    final rawEpisodeGroups = json['episode_groups'];
    final rawEpisodeGroupsList = rawEpisodeGroups is Map<String, dynamic>
        ? rawEpisodeGroups['results']
        : rawEpisodeGroups is List
        ? rawEpisodeGroups
        : null;
    final episodeGroups = rawEpisodeGroupsList is List
        ? rawEpisodeGroupsList
              .whereType<Map<String, dynamic>>()
              .map(TmdbEpisodeGroupSummary.fromJson)
              .toList()
        : <TmdbEpisodeGroupSummary>[];

    return TmdbShowDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      originalName: json['original_name'] as String?,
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
      networks: networks,
      createdBy: createdBy,
      numberOfEpisodes: (json['number_of_episodes'] as num?)?.toInt() ?? 0,
      numberOfSeasons: (json['number_of_seasons'] as num?)?.toInt() ?? 0,
      seasons: seasons,
      lastEpisodeToAir: lastEpisodeToAir,
      nextEpisodeToAir: nextEpisodeToAir,
      externalIds: externalIds,
      watchProvidersByCountry: watchProvidersByCountry,
      videos: videos,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      contentRatings: contentRatings,
      episodeGroups: episodeGroups,
      type: json['type'] as String?,
      inProduction: json['in_production'] as bool? ?? false,
    );
  }

  /// TMDB TV show ID.
  final int id;

  /// Show title.
  final String name;

  /// Original show title.
  final String? originalName;

  /// Show synopsis/overview.
  final String overview;

  /// Poster image path.
  final String? posterPath;

  /// Backdrop image path.
  final String? backdropPath;

  /// First broadcast date.
  final String? firstAirDate;

  /// Last broadcast date.
  final String? lastAirDate;

  /// Production status (e.g. "Returning Series", "Ended", "Canceled").
  final String? status;

  /// Tagline.
  final String? tagline;

  /// Genres.
  final List<TmdbGenre> genres;

  /// Origin countries.
  final List<String> originCountry;

  /// Original language code.
  final String? originalLanguage;

  /// TV networks.
  final List<TmdbNetwork> networks;

  /// Show creators.
  final List<TmdbCreator> createdBy;

  /// Total number of aired episodes.
  final int numberOfEpisodes;

  /// Total number of seasons.
  final int numberOfSeasons;

  /// Season summaries.
  final List<TmdbSeasonSummary> seasons;

  /// Most recently aired episode.
  final TmdbEpisode? lastEpisodeToAir;

  /// Next scheduled episode.
  final TmdbEpisode? nextEpisodeToAir;

  /// External IDs (IMDb, TVDb, etc.).
  final TmdbExternalIds? externalIds;

  /// Watch providers keyed by ISO 3166-1 country code (e.g. 'US', 'IT').
  final Map<String, TmdbCountryWatchProviders> watchProvidersByCountry;

  /// Attached video trailers and clips.
  final List<TmdbVideo> videos;

  /// Average vote rating.
  final double? voteAverage;

  /// Total vote count.
  final int? voteCount;

  /// Content age ratings keyed by country code.
  final Map<String, String> contentRatings;

  /// Available alternative episode group orderings.
  final List<TmdbEpisodeGroupSummary> episodeGroups;

  /// Show type (e.g. "Scripted", "Miniseries", "Documentary").
  final String? type;

  /// Whether the show is currently in production.
  final bool inProduction;

  /// Whether this show qualifies as anime:
  /// Genre 16 (Animation) AND
  /// (originCountry contains 'JP' OR originalLanguage == 'ja').
  bool get isAnime =>
      genres.any((g) => g.id == 16) &&
      (originCountry.contains('JP') || originalLanguage == 'ja');

  /// Air date (YYYY-MM-DD) of the next scheduled episode to air, if any.
  String? get nextAirDate => nextEpisodeToAir?.airDate;

  /// Whether the series airing status is unclear.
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

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'original_name': originalName,
    'overview': overview,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'first_air_date': firstAirDate,
    'last_air_date': lastAirDate,
    'status': status,
    'tagline': tagline,
    'genres': genres.map((e) => e.toJson()).toList(),
    'origin_country': originCountry,
    'original_language': originalLanguage,
    'networks': networks.map((e) => e.toJson()).toList(),
    'created_by': createdBy.map((e) => e.toJson()).toList(),
    'number_of_episodes': numberOfEpisodes,
    'number_of_seasons': numberOfSeasons,
    'seasons': seasons.map((e) => e.toJson()).toList(),
    'last_episode_to_air': lastEpisodeToAir?.toJson(),
    'next_episode_to_air': nextEpisodeToAir?.toJson(),
    'external_ids': externalIds?.toJson(),
    'watch/providers': {
      'results': watchProvidersByCountry.map((k, v) => MapEntry(k, v.toJson())),
    },
    'videos': {'results': videos.map((e) => e.toJson()).toList()},
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'episode_groups': {
      'results': episodeGroups.map((e) => e.toJson()).toList(),
    },
    'type': type,
    'in_production': inProduction,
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
    lastAirDate,
    status,
    tagline,
    genres,
    originCountry,
    originalLanguage,
    networks,
    createdBy,
    numberOfEpisodes,
    numberOfSeasons,
    seasons,
    lastEpisodeToAir,
    nextEpisodeToAir,
    externalIds,
    watchProvidersByCountry,
    videos,
    voteAverage,
    voteCount,
    contentRatings,
    episodeGroups,
    type,
    inProduction,
  ];
}

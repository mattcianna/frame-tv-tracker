/// Pure-Dart shows repository providing unified TV & Anime models,
/// TMDB querying, AniList enrichment, and SQLite SWR caching.
library;

export 'package:anime_api_client/anime_api_client.dart'
    show AnimeMetadata, AnimeNextAiringEpisode, AnimeSequel;
export 'package:frame_cache_client/frame_cache_client.dart'
    show CacheEntry, SavedAccountRecord;
export 'package:tmdb_api_client/tmdb_api_client.dart'
    show
        EpisodeComparator,
        TmdbBackdropSize,
        TmdbCountryWatchProviders,
        TmdbGenre,
        TmdbImageResolver,
        TmdbLogoSize,
        TmdbPosterSize,
        TmdbStillSize,
        TmdbVideo,
        TmdbWatchProvider;

export 'src/exceptions/shows_repository_exception.dart';
export 'src/models/episode_item.dart';
export 'src/models/season_detail.dart';
export 'src/models/season_summary.dart';
export 'src/models/show_detail.dart';
export 'src/models/show_summary.dart';
export 'src/models/shows_page.dart';
export 'src/shows_repository.dart';

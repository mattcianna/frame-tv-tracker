import 'dart:convert';
import 'dart:io';

import 'package:anime_api_client/anime_api_client.dart';
import 'package:frame_cache_client/frame_cache_client.dart';
import 'package:shows_repository/src/exceptions/shows_repository_exception.dart';
import 'package:shows_repository/src/models/episode_item.dart';
import 'package:shows_repository/src/models/season_detail.dart';
import 'package:shows_repository/src/models/season_summary.dart';
import 'package:shows_repository/src/models/show_detail.dart';
import 'package:shows_repository/src/models/shows_page.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Pure-Dart repository combining [TmdbApiClient], [AnimeApiClient], and
/// [FrameCacheClient] with a Stale-While-Revalidate (SWR) caching strategy.
class ShowsRepository {
  /// Creates a [ShowsRepository].
  new({
    required this.tmdbApiClient,
    required this.animeApiClient,
    required this.cacheClient,
    Future<String?> Function(String imdbId)? tvmazeStatusLookup,
    DateTime Function()? clock,
  }) : _tvmazeStatusLookup = tvmazeStatusLookup ?? _defaultTvmazeStatusLookup,
       _clock = clock ?? _defaultClock;

  /// TMDB v3/v4 REST client.
  final TmdbApiClient tmdbApiClient;

  /// AniList GraphQL & Jikan v4 anime metadata client.
  final AnimeApiClient animeApiClient;

  /// Drift SQLite caching client.
  final FrameCacheClient cacheClient;

  final Future<String?> Function(String imdbId) _tvmazeStatusLookup;
  final DateTime Function() _clock;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  static Future<String?> _defaultTvmazeStatusLookup(String imdbId) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final uri = Uri.parse('https://api.tvmaze.com/lookup/shows?imdb=$imdbId');
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 4));
      final response = await request.close().timeout(
        const Duration(seconds: 4),
      );
      if (response.statusCode == 200) {
        final body = await response
            .transform(utf8.decoder)
            .join()
            .timeout(const Duration(seconds: 4));
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          return decoded['status'] as String?;
        }
      }
      return null;
    } on Object catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }

  // ===========================================================================
  // Search & Discovery Feeds
  // ===========================================================================

  /// Searches TV shows matching [query] with optional pagination [page],
  /// [language], and anime filtering [animeOnly].
  Future<ShowsPage> searchShows(
    String query, {
    int page = 1,
    String? language,
    bool animeOnly = false,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const ShowsPage(
        page: 1,
        shows: [],
        totalPages: 0,
        totalResults: 0,
      );
    }

    try {
      final paginated = await tmdbApiClient.searchTv(
        trimmed,
        page: page,
        language: language,
      );

      final fullPage = ShowsPage.fromTmdb(paginated);
      final rawShows = animeOnly
          ? fullPage.shows.where((s) => s.isAnime).toList()
          : fullPage.shows;

      final filteredPage = ShowsPage(
        page: fullPage.page,
        shows: rawShows,
        totalPages: fullPage.totalPages,
        totalResults: animeOnly ? rawShows.length : fullPage.totalResults,
      );

      return await _enrichCachedStatuses(filteredPage, language);
    } catch (error, stackTrace) {
      throw _mapException(error, stackTrace);
    }
  }

  /// Retrieves trending TV shows for the current week.
  Future<ShowsPage> getTrendingShows({int page = 1, String? language}) async {
    try {
      final paginated = await tmdbApiClient.getTrendingTv(
        page: page,
        language: language,
      );
      final pageResult = ShowsPage.fromTmdb(paginated);
      return await _enrichCachedStatuses(pageResult, language);
    } catch (error, stackTrace) {
      throw _mapException(error, stackTrace);
    }
  }

  /// Retrieves popular TV shows.
  Future<ShowsPage> getPopularShows({int page = 1, String? language}) async {
    try {
      final paginated = await tmdbApiClient.getPopularTv(
        page: page,
        language: language,
      );
      final pageResult = ShowsPage.fromTmdb(paginated);
      return await _enrichCachedStatuses(pageResult, language);
    } catch (error, stackTrace) {
      throw _mapException(error, stackTrace);
    }
  }

  /// Retrieves TV shows that are currently on the air.
  Future<ShowsPage> getOnTheAirShows({int page = 1, String? language}) async {
    try {
      final paginated = await tmdbApiClient.getOnTheAirTv(
        page: page,
        language: language,
      );
      final pageResult = ShowsPage.fromTmdb(paginated);
      return await _enrichCachedStatuses(pageResult, language);
    } catch (error, stackTrace) {
      throw _mapException(error, stackTrace);
    }
  }

  /// Discovers anime television series (Genre 16 & Japanese origin).
  Future<ShowsPage> discoverAnime({int page = 1, String? language}) async {
    try {
      final paginated = await tmdbApiClient.discoverAnime(
        page: page,
        language: language,
      );
      final pageResult = ShowsPage.fromTmdb(paginated);
      return await _enrichCachedStatuses(pageResult, language);
    } catch (error, stackTrace) {
      throw _mapException(error, stackTrace);
    }
  }

  // ===========================================================================
  // Show Details & Anime Enrichment (SWR 24h TTL)
  // ===========================================================================

  /// Retrieves unified [ShowDetail] for [seriesId].
  ///
  /// Implements Stale-While-Revalidate (SWR):
  /// - If [forceRefresh] is `false` and a fresh (unexpired) entry exists in
  ///   [FrameCacheClient], returns the cached domain [ShowDetail] immediately.
  /// - Otherwise, fetches latest metadata from [TmdbApiClient.getTvDetails].
  /// - If the show qualifies as anime ([TmdbShowDetail.isAnime]), enriches with
  ///   AniList/Jikan metadata from [AnimeApiClient], respecting 24h caching in
  ///   [FrameCacheClient.getAnimeEnrichment].
  /// - Writes through to [FrameCacheClient.upsertShow].
  /// - If network fails, falls back to stale cache entry if available.
  Future<ShowDetail> getShowDetail(
    String seriesId, {
    String? language,
    String? watchRegion,
    bool forceRefresh = false,
  }) async {
    var effectiveForceRefresh = forceRefresh;
    if (!forceRefresh) {
      CacheEntry<String>? cached;
      try {
        cached = await cacheClient.getShow(seriesId, locale: language);
      } on Object catch (_) {
        // Fall through to network on cache read errors.
      }
      if (cached != null && !cached.isExpired) {
        var detail = _deserializeShowDetail(cached.payloadJson);
        final needsSplitCheck =
            detail.isAnime &&
            detail.seasons.where((s) => s.seasonNumber > 0).length <= 1 &&
            !detail.seasonsSplitChecked;
        final needsStatusCheck =
            !detail.statusDiscriminationChecked ||
            detail.statusDiscriminationVersion <
                ShowDetail.currentStatusVersion;
        final now = _clock();
        final hasScheduleElapsed =
            (detail.nextAiringEpisode != null &&
                !detail.nextAiringEpisode!.airingAtDateTime.isAfter(now)) ||
            (detail.nextEpisodeToAir != null &&
                detail.nextEpisodeToAir!.isAired(referenceDate: now));
        if (!needsSplitCheck && !needsStatusCheck && !hasScheduleElapsed) {
          if (watchRegion != null && detail.watchRegion != watchRegion) {
            detail = detail.copyWithWatchRegion(watchRegion);
          }
          return detail;
        }
        effectiveForceRefresh =
            forceRefresh || hasScheduleElapsed || needsStatusCheck;
      }
    }

    final intId = int.tryParse(seriesId);
    if (intId == null) {
      throw ShowsValidationException('Invalid seriesId: $seriesId');
    }

    try {
      final tmdbDetail = await tmdbApiClient.getTvDetails(
        intId,
        language: language,
      );

      AnimeMetadata? animeMetadata;
      if (tmdbDetail.isAnime) {
        animeMetadata = await _resolveAnimeEnrichment(
          seriesId: seriesId,
          title: tmdbDetail.name,
          originalTitle: tmdbDetail.originalName,
          firstAirDate: tmdbDetail.firstAirDate,
          forceRefresh: effectiveForceRefresh,
        );
      }

      final resolvedStatus = await _resolveShowStatus(
        tmdbDetail,
        animeMetadata,
      );

      var showDetail = ShowDetail.fromTmdb(
        tmdbDetail,
        watchRegion: watchRegion,
        animeMetadata: animeMetadata,
        overrideStatus: resolvedStatus,
        statusDiscriminationChecked: true,
      ).copyWith(seasonsSplitChecked: true);

      final splitGroup = _selectSeasonSplitGroup(tmdbDetail);
      if (splitGroup != null) {
        try {
          final grouped = await _fetchAndCacheGroupedSeasons(
            seriesId: seriesId,
            groupId: splitGroup.id,
            language: language,
            expectedRegularEpisodes: tmdbDetail.numberOfEpisodes,
          );
          if (grouped != null) {
            final specials = showDetail.seasons
                .where((s) => s.seasonNumber == 0)
                .toList();
            showDetail = showDetail.copyWith(
              seasons: [...specials, ...grouped.summaries],
              numberOfSeasons: grouped.summaries.length,
              seasonsEpisodeGroupId: splitGroup.id,
              seasonsSplitChecked: true,
            );
          }
        } on Object catch (_) {
          // Degrade gracefully to standard TMDB seasons on group fetch error.
        }
      }

      try {
        await cacheClient.upsertShow(
          seriesId,
          jsonEncode(showDetail.toJson()),
          locale: language ?? 'en',
        );
      } on Object catch (_) {
        // Non-fatal cache write failure.
      }

      return showDetail;
    } catch (error, stackTrace) {
      CacheEntry<String>? fallback;
      try {
        fallback = await cacheClient.getShow(seriesId, locale: language);
      } on Object catch (_) {
        // Ignore cache fallback read errors.
      }

      if (fallback != null) {
        var detail = _deserializeShowDetail(fallback.payloadJson);
        if (watchRegion != null && detail.watchRegion != watchRegion) {
          detail = detail.copyWithWatchRegion(watchRegion);
        }
        return detail;
      }

      throw _mapException(error, stackTrace);
    }
  }

  Future<AnimeMetadata?> _resolveAnimeEnrichment({
    required String seriesId,
    required String title,
    String? originalTitle,
    String? firstAirDate,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      try {
        final cached = await cacheClient.getAnimeEnrichment(seriesId);
        if (cached != null && !cached.isExpired) {
          final decoded = jsonDecode(cached.payloadJson);
          if (decoded is Map<String, dynamic>) {
            final metadata = AnimeMetadata.fromJson(decoded);
            final nextEp = metadata.nextAiringEpisode;
            final hasElapsed =
                nextEp != null && !nextEp.airingAtDateTime.isAfter(_clock());
            if (!hasElapsed) {
              return metadata;
            }
          }
        }
      } on Object catch (_) {
        // Fall through to remote enrichment.
      }
    }

    try {
      final firstAirYear = firstAirDate != null && firstAirDate.length >= 4
          ? int.tryParse(firstAirDate.substring(0, 4))
          : null;

      final enriched = await animeApiClient.enrichAnime(
        title: title,
        originalTitle: originalTitle,
        firstAirYear: firstAirYear,
      );

      if (enriched != null) {
        try {
          await cacheClient.upsertAnimeEnrichment(
            seriesId,
            jsonEncode(enriched.toJson()),
          );
        } on Object catch (_) {
          // Non-fatal cache write failure.
        }
      }
      return enriched;
    } on Object catch (_) {
      // Graceful fallback to stale enrichment if present.
      try {
        final fallback = await cacheClient.getAnimeEnrichment(seriesId);
        if (fallback != null) {
          final decoded = jsonDecode(fallback.payloadJson);
          if (decoded is Map<String, dynamic>) {
            return AnimeMetadata.fromJson(decoded);
          }
        }
      } on Object catch (_) {
        // Ignore fallback errors.
      }
      return null;
    }
  }

  // ===========================================================================
  // Season Details (SWR 30m TTL)
  // ===========================================================================

  /// Retrieves [SeasonDetail] with sorted episodes for [seriesId] and
  /// [seasonNumber].
  ///
  /// Implements Stale-While-Revalidate (SWR):
  /// - If [forceRefresh] is `false` and a fresh (30m TTL) entry exists in
  ///   [FrameCacheClient], returns the cached [SeasonDetail] immediately.
  /// - Otherwise, fetches latest season details from [TmdbApiClient].
  /// - Sorts episodes deterministically by canonical episode key
  ///   (`'S${seasonNumber}E$episodeNumber'`).
  /// - Writes through to [FrameCacheClient.upsertSeason].
  /// - Falls back to stale cache entry on network failure.
  Future<SeasonDetail> getSeasonDetail(
    String seriesId,
    int seasonNumber, {
    String? language,
    bool forceRefresh = false,
  }) async {
    final effectiveLocale = language ?? 'en';
    if (!forceRefresh) {
      CacheEntry<String>? cached;
      try {
        cached = await cacheClient.getSeason(
          seriesId,
          seasonNumber,
          locale: effectiveLocale,
        );
      } on Object catch (_) {
        // Fall through to network on cache read failure.
      }
      if (cached != null && !cached.isExpired) {
        return _deserializeSeasonDetail(cached.payloadJson);
      }
    }

    final intId = int.tryParse(seriesId);
    if (intId == null) {
      throw ShowsValidationException('Invalid seriesId: $seriesId');
    }

    try {
      if (seasonNumber > 0) {
        final groupId = await _resolveCachedSeasonGroupId(
          seriesId,
          language: language,
        );
        if (groupId != null) {
          final grouped = await _fetchAndCacheGroupedSeasons(
            seriesId: seriesId,
            groupId: groupId,
            language: language,
          );
          if (grouped != null) {
            for (final s in grouped.details) {
              if (s.seasonNumber == seasonNumber) return s;
            }
          }
        }
      }

      final tmdbSeason = await tmdbApiClient.getSeasonDetails(
        intId,
        seasonNumber,
        language: language,
      );

      final seasonDetail = SeasonDetail.fromTmdb(seriesId, tmdbSeason);

      try {
        await cacheClient.upsertSeason(
          seriesId,
          seasonNumber,
          jsonEncode(seasonDetail.toJson()),
          locale: effectiveLocale,
        );
      } on Object catch (_) {
        // Non-fatal cache write failure.
      }

      return seasonDetail;
    } catch (error, stackTrace) {
      CacheEntry<String>? fallback;
      try {
        fallback = await cacheClient.getSeason(
          seriesId,
          seasonNumber,
          locale: effectiveLocale,
        );
      } on Object catch (_) {
        // Ignore fallback read failure.
      }

      if (fallback != null) {
        return _deserializeSeasonDetail(fallback.payloadJson);
      }

      throw _mapException(error, stackTrace);
    }
  }

  /// Concurrently fetches multiple seasons for [seriesId] identified by
  /// [seasonNumbers].
  ///
  /// Seasons are naturally sorted by [SeasonDetail.seasonNumber] and each
  /// season contains episodes sorted by canonical episode key.
  Future<List<SeasonDetail>> getMultipleSeasons(
    String seriesId,
    List<int> seasonNumbers, {
    String? language,
    bool forceRefresh = false,
  }) async {
    if (seasonNumbers.isEmpty) return const [];

    try {
      var regularForceRefresh = forceRefresh;
      if (forceRefresh && seasonNumbers.any((s) => s > 0)) {
        final groupId = await _resolveCachedSeasonGroupId(
          seriesId,
          language: language,
        );
        if (groupId != null) {
          final grouped = await _fetchAndCacheGroupedSeasons(
            seriesId: seriesId,
            groupId: groupId,
            language: language,
          );
          if (grouped != null) {
            regularForceRefresh = false;
          }
        }
      }

      final seasons = await Future.wait(
        seasonNumbers.map(
          (seasonNumber) => getSeasonDetail(
            seriesId,
            seasonNumber,
            language: language,
            forceRefresh: seasonNumber == 0
                ? forceRefresh
                : regularForceRefresh,
          ),
        ),
      );

      return seasons..sort((a, b) => a.seasonNumber.compareTo(b.seasonNumber));
    } catch (error, stackTrace) {
      throw _mapException(error, stackTrace);
    }
  }

  TmdbEpisodeGroupSummary? _selectSeasonSplitGroup(TmdbShowDetail tmdb) {
    if (!tmdb.isAnime) return null;
    final regularSeasonsCount = tmdb.seasons
        .where((s) => s.seasonNumber > 0)
        .length;
    if (regularSeasonsCount > 1) return null;

    final candidates = tmdb.episodeGroups
        .where(
          (g) =>
              g.type == TmdbEpisodeGroupSummary.tvType &&
              g.groupCount > 1 &&
              g.episodeCount > 0 &&
              g.id.isNotEmpty,
        )
        .toList();
    if (candidates.isEmpty) return null;

    for (final g in candidates) {
      if (g.name.trim().toLowerCase() == 'seasons') return g;
    }
    candidates.sort((a, b) => b.episodeCount.compareTo(a.episodeCount));
    return candidates.first;
  }

  Future<String?> _resolveCachedSeasonGroupId(
    String seriesId, {
    String? language,
  }) async {
    try {
      final cached = await cacheClient.getShow(seriesId, locale: language);
      if (cached == null) return null;
      final detail = _deserializeShowDetail(cached.payloadJson);
      final groupId = detail.seasonsEpisodeGroupId;
      return (groupId != null && groupId.isNotEmpty) ? groupId : null;
    } on Object catch (_) {
      return null;
    }
  }

  Future<({List<SeasonSummary> summaries, List<SeasonDetail> details})?>
  _fetchAndCacheGroupedSeasons({
    required String seriesId,
    required String groupId,
    String? language,
    int expectedRegularEpisodes = 0,
  }) async {
    final egDetail = await tmdbApiClient.getEpisodeGroupDetails(
      groupId,
      language: language,
    );

    final regularGroups =
        egDetail.groups
            .where((g) => g.order > 0 && g.episodes.isNotEmpty)
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    if (regularGroups.length <= 1) return null;

    final totalGrouped = regularGroups.fold<int>(
      0,
      (sum, g) => sum + g.episodes.length,
    );
    if (expectedRegularEpisodes > 0 &&
        totalGrouped < (expectedRegularEpisodes * 0.8).floor()) {
      return null;
    }

    final effectiveLocale = language ?? 'en';
    final summaries = <SeasonSummary>[];
    final details = <SeasonDetail>[];

    for (var i = 0; i < regularGroups.length; i++) {
      final group = regularGroups[i];
      final seasonNum = i + 1;
      final sortedTmdbEps = [...group.episodes]
        ..sort((a, b) => EpisodeComparator.compare(a.episodeKey, b.episodeKey));

      final items = <EpisodeItem>[
        for (var epIdx = 0; epIdx < sortedTmdbEps.length; epIdx++)
          EpisodeItem.fromTmdb(
            seriesId,
            sortedTmdbEps[epIdx],
            displaySeasonNumber: seasonNum,
            displayEpisodeNumber: epIdx + 1,
          ),
      ];

      String? firstAirDate;
      for (final item in items) {
        if (item.airDate != null && item.airDate!.isNotEmpty) {
          firstAirDate = item.airDate;
          break;
        }
      }

      final detail = SeasonDetail(
        id: seasonNum,
        seriesId: seriesId,
        seasonNumber: seasonNum,
        name: group.name,
        airDate: firstAirDate,
        episodes: items,
      );
      details.add(detail);

      summaries.add(
        SeasonSummary(
          id: seasonNum,
          seasonNumber: seasonNum,
          name: group.name,
          episodeCount: items.length,
          airDate: firstAirDate,
        ),
      );

      try {
        await cacheClient.upsertSeason(
          seriesId,
          seasonNum,
          jsonEncode(detail.toJson()),
          locale: effectiveLocale,
        );
      } on Object catch (_) {
        // Non-fatal cache write failure.
      }
    }

    return (summaries: summaries, details: details);
  }

  // ===========================================================================
  // Show Status Resolution
  // ===========================================================================

  /// Resolves the production broadcast status (e.g. 'Returning Series',
  /// 'Ended', 'Canceled') for a list of [seriesIds].
  ///
  /// First checks the local cache via [FrameCacheClient.getShow] for each show.
  /// For uncached shows, fetches full details via [getShowDetail] with a
  /// bounded concurrency limit of 4, catching individual errors so partial
  /// results are still returned.
  Future<Map<String, String>> resolveShowStatuses(
    List<String> seriesIds, {
    String? language,
  }) async {
    if (seriesIds.isEmpty) return const {};

    final statuses = <String, String>{};
    final uncachedIds = <String>[];

    for (final id in seriesIds) {
      try {
        final cached = await cacheClient.getShow(id, locale: language);
        if (cached != null) {
          final decoded = jsonDecode(cached.payloadJson);
          if (decoded is Map<String, dynamic>) {
            final isChecked =
                decoded['status_discrimination_checked'] as bool? ?? false;
            final status = decoded['status'] as String?;
            if (isChecked && status != null && status.isNotEmpty) {
              statuses[id] = status;
              continue;
            }
          }
        }
      } on Object catch (_) {
        // Ignore cache read failures.
      }
      uncachedIds.add(id);
    }

    if (uncachedIds.isEmpty) return statuses;

    const concurrency = 4;
    for (var i = 0; i < uncachedIds.length; i += concurrency) {
      final chunk = uncachedIds.skip(i).take(concurrency);
      await Future.wait(
        chunk.map((id) async {
          try {
            final detail = await getShowDetail(id, language: language);
            if (detail.status != null && detail.status!.isNotEmpty) {
              statuses[id] = detail.status!;
            }
          } on Object catch (_) {
            // Silently ignore individual failure to allow partial successes.
          }
        }),
      );
    }

    return statuses;
  }

  Future<String> _resolveShowStatus(
    TmdbShowDetail tmdbDetail,
    AnimeMetadata? animeMetadata,
  ) async {
    final tmdbStatus = tmdbDetail.status;
    final isExplicitActive =
        tmdbStatus == 'Returning Series' ||
        tmdbStatus == 'In Production' ||
        tmdbStatus == 'Planned' ||
        tmdbStatus == 'Pilot';
    if (isExplicitActive) {
      return tmdbStatus!;
    }
    if (tmdbDetail.inProduction) {
      return 'Returning Series';
    }

    if (tmdbStatus == 'Canceled') {
      return 'Canceled';
    }

    if (tmdbDetail.isAnime &&
        (animeMetadata?.hasActiveOrUpcomingTvSequel ?? false)) {
      return 'Returning Series';
    }

    if (tmdbDetail.type?.toLowerCase() == 'miniseries') {
      return 'Ended';
    }

    final imdbId = tmdbDetail.externalIds?.imdbId;
    if (imdbId != null && imdbId.trim().isNotEmpty) {
      final tvmazeStatus = await _tvmazeStatusLookup(imdbId.trim());
      if (tvmazeStatus != null) {
        switch (tvmazeStatus) {
          case 'Ended':
            return 'Ended';
          case 'Running':
            return 'Returning Series';
          case 'To Be Determined':
            return 'Unclear';
        }
      }
    }

    if (tmdbDetail.isAnime &&
        (animeMetadata?.hasOngoingSourceMaterial ?? false)) {
      return 'Unclear';
    }

    final lastAirDate = tmdbDetail.lastAirDate;
    if (lastAirDate != null && lastAirDate.isNotEmpty) {
      final parsed = DateTime.tryParse(lastAirDate);
      if (parsed != null) {
        final nowUtc = _clock().toUtc();
        final parsedUtc = parsed.toUtc();
        final diffInDays = nowUtc.difference(parsedUtc).inDays;
        if (diffInDays <= 548) {
          return 'Unclear';
        }
      }
    }

    return 'Ended';
  }

  Future<ShowsPage> _enrichCachedStatuses(
    ShowsPage page,
    String? language,
  ) async {
    if (page.shows.isEmpty) return page;

    final enrichedShows = await Future.wait(
      page.shows.map((show) async {
        if (show.status != null && show.status!.isNotEmpty) {
          return show;
        }
        try {
          final cached = await cacheClient.getShow(
            show.seriesId,
            locale: language,
          );
          if (cached != null) {
            final decoded = jsonDecode(cached.payloadJson);
            if (decoded is Map<String, dynamic>) {
              final status = decoded['status'] as String?;
              if (status != null && status.isNotEmpty) {
                return show.copyWith(status: status);
              }
            }
          }
        } on Object catch (_) {
          // Ignore cache read failures.
        }
        return show;
      }),
    );

    return ShowsPage(
      page: page.page,
      shows: enrichedShows,
      totalPages: page.totalPages,
      totalResults: page.totalResults,
    );
  }

  // ===========================================================================
  // Cache Management & Account Passthroughs
  // ===========================================================================

  /// Invalidates the local SQLite cached show metadata for [seriesId].
  Future<int> invalidateShow(String seriesId) =>
      cacheClient.invalidateShow(seriesId);

  /// Invalidates a specific cached season for [seriesId] and [seasonNumber].
  Future<int> invalidateSeason(String seriesId, int seasonNumber) =>
      cacheClient.invalidateSeason(seriesId, seasonNumber);

  /// Invalidates all cached seasons for [seriesId].
  Future<int> invalidateSeasonsForShow(String seriesId) =>
      cacheClient.invalidateSeasonsForShow(seriesId);

  /// Invalidates cached anime enrichment for [seriesId].
  Future<int> invalidateAnimeEnrichment(String seriesId) =>
      cacheClient.invalidateAnimeEnrichment(seriesId);

  /// Clears all cached show, season, and anime entries.
  Future<void> clearCache() => cacheClient.clearCache();

  /// Retrieves saved accounts for multi-account switching.
  Future<List<SavedAccountRecord>> getSavedAccounts() =>
      cacheClient.getSavedAccounts();

  /// Retrieves a specific saved account by [uid].
  Future<SavedAccountRecord?> getSavedAccount(String uid) =>
      cacheClient.getSavedAccount(uid);

  /// Upserts a saved account record.
  Future<void> upsertSavedAccount(SavedAccountRecord account) =>
      cacheClient.upsertSavedAccount(account);

  /// Removes a saved account record by [uid].
  Future<int> removeSavedAccount(String uid) =>
      cacheClient.removeSavedAccount(uid);

  // ===========================================================================
  // Private Helpers & Exception Mapping
  // ===========================================================================

  static ShowDetail _deserializeShowDetail(String payloadJson) {
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is! Map<String, dynamic>) {
        throw const ShowsParseException(
          'Cached show payload is not a JSON Map',
        );
      }
      return ShowDetail.fromJson(decoded);
    } on FormatException catch (e) {
      throw ShowsParseException(
        'Invalid JSON in cached show payload: ${e.message}',
        cause: e,
      );
    }
  }

  static SeasonDetail _deserializeSeasonDetail(String payloadJson) {
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is! Map<String, dynamic>) {
        throw const ShowsParseException(
          'Cached season payload is not a JSON Map',
        );
      }
      return SeasonDetail.fromJson(decoded);
    } on FormatException catch (e) {
      throw ShowsParseException(
        'Invalid JSON in cached season payload: ${e.message}',
        cause: e,
      );
    }
  }

  ShowsRepositoryException _mapException(Object error, StackTrace stackTrace) {
    if (error is ShowsRepositoryException) {
      return error;
    }

    if (error is TmdbApiException) {
      final code = error.statusCode;
      if (code == 404) {
        return ShowsNotFoundException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }
      if (code == 429) {
        return ShowsRateLimitException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }
      if (code == 400 || code == 422) {
        return ShowsValidationException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }
      if (code != null && code >= 500) {
        return ShowsServerException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }

      final msg = error.message.toLowerCase();
      if (msg.contains('network') ||
          msg.contains('timeout') ||
          msg.contains('connection')) {
        return ShowsNetworkException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }

      return ShowsUnknownException(
        error.message,
        cause: error,
        statusCode: code,
      );
    }

    if (error is AnimeApiException) {
      final code = error.statusCode;
      if (code == 404) {
        return ShowsNotFoundException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }
      if (code == 429) {
        return ShowsRateLimitException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }
      if (code != null && code >= 500) {
        return ShowsServerException(
          error.message,
          cause: error,
          statusCode: code,
        );
      }
      return ShowsUnknownException(
        error.message,
        cause: error,
        statusCode: code,
      );
    }

    if (error is FormatException) {
      return ShowsParseException(
        'Malformed data format: ${error.message}',
        cause: error,
      );
    }

    return ShowsUnknownException(error.toString(), cause: error);
  }
}

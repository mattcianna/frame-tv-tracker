import 'dart:convert';

import 'package:anime_api_client/anime_api_client.dart';
import 'package:frame_cache_client/frame_cache_client.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

class _MockTmdbApiClient extends Mock implements TmdbApiClient;

class _MockAnimeApiClient extends Mock implements AnimeApiClient;

class _MockFrameCacheClient extends Mock implements FrameCacheClient;

void main() {
  group('ShowsRepository', () {
    late TmdbApiClient tmdbApiClient;
    late AnimeApiClient animeApiClient;
    late FrameCacheClient cacheClient;
    late ShowsRepository repository;

    const testAnimeSummary = TmdbShowSummary(
      id: 85937,
      name: 'Demon Slayer',
      originalName: '鬼滅の刃',
      genreIds: [16],
      originCountry: ['JP'],
      originalLanguage: 'ja',
      status: 'Returning Series',
    );

    const testTvSummary = TmdbShowSummary(
      id: 1396,
      name: 'Breaking Bad',
      originalName: 'Breaking Bad',
      genreIds: [18],
      originCountry: ['US'],
      originalLanguage: 'en',
      status: 'Ended',
    );

    const testShowDetailTmdb = TmdbShowDetail(
      id: 1396,
      name: 'Breaking Bad',
      originalName: 'Breaking Bad',
      genres: [TmdbGenre(id: 18, name: 'Drama')],
      originCountry: ['US'],
      originalLanguage: 'en',
      numberOfEpisodes: 62,
      numberOfSeasons: 5,
      status: 'Ended',
      watchProvidersByCountry: {
        'US': TmdbCountryWatchProviders(
          flatrate: [TmdbWatchProvider(providerId: 8, providerName: 'Netflix')],
        ),
      },
    );

    const testAnimeDetailTmdb = TmdbShowDetail(
      id: 85937,
      name: 'Demon Slayer',
      originalName: '鬼滅の刃',
      firstAirDate: '2019-04-06',
      genres: [TmdbGenre(id: 16, name: 'Animation')],
      originCountry: ['JP'],
      originalLanguage: 'ja',
      numberOfEpisodes: 26,
      numberOfSeasons: 1,
      status: 'Returning Series',
    );

    const testAnimeMetadata = AnimeMetadata(
      anilistId: 101922,
      malId: 38000,
      romajiTitle: 'Kimetsu no Yaiba',
      nativeTitle: '鬼滅の刃',
      format: 'TV',
      meanScore: 85,
      studios: ['ufotable'],
    );

    const testSeasonDetailTmdb = TmdbSeasonDetail(
      id: 100,
      seasonNumber: 1,
      name: 'Season 1',
      episodes: [
        TmdbEpisode(
          id: 2,
          episodeNumber: 2,
          seasonNumber: 1,
          name: "Cat's in the Bag...",
        ),
        TmdbEpisode(id: 1, episodeNumber: 1, seasonNumber: 1, name: 'Pilot'),
      ],
    );

    setUp(() {
      tmdbApiClient = _MockTmdbApiClient();
      animeApiClient = _MockAnimeApiClient();
      cacheClient = _MockFrameCacheClient();
      when(
        () => cacheClient.getShow(
          any<String>(),
          locale: any<String?>(named: 'locale'),
        ),
      ).thenAnswer((_) async => null);
      repository = ShowsRepository(
        tmdbApiClient: tmdbApiClient,
        animeApiClient: animeApiClient,
        cacheClient: cacheClient,
      );
    });

    group('searchShows', () {
      test(
        'returns empty ShowsPage without calling API for empty query',
        () async {
          final result = await repository.searchShows('   ');
          expect(result.shows, isEmpty);
          expect(result.page, 1);
          expect(result.totalPages, 0);
          verifyZeroInteractions(tmdbApiClient);
        },
      );

      test('returns all matching shows when animeOnly is false', () async {
        when(
          () => tmdbApiClient.searchTv(
            'breaking',
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 1,
            totalResults: 2,
            results: [testTvSummary, testAnimeSummary],
          ),
        );

        final result = await repository.searchShows('breaking');
        expect(result.shows.length, 2);
        expect(result.shows[0].title, 'Breaking Bad');
        expect(result.shows[1].title, 'Demon Slayer');
      });

      test('filters anime shows when animeOnly is true', () async {
        when(
          () => tmdbApiClient.searchTv(
            'demon',
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 1,
            totalResults: 2,
            results: [testTvSummary, testAnimeSummary],
          ),
        );

        final result = await repository.searchShows('demon', animeOnly: true);
        expect(result.shows.length, 1);
        expect(result.shows.first.title, 'Demon Slayer');
        expect(result.shows.first.isAnime, isTrue);
      });

      test('maps TmdbApiException to ShowsRepositoryException', () async {
        when(
          () => tmdbApiClient.searchTv(
            'error',
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenThrow(
          const TmdbApiException(message: 'Rate limit', statusCode: 429),
        );

        expect(
          () => repository.searchShows('error'),
          throwsA(isA<ShowsRateLimitException>()),
        );
      });
    });

    group('getTrendingShows', () {
      test('returns trending shows successfully', () async {
        when(
          () => tmdbApiClient.getTrendingTv(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 3,
            totalResults: 60,
            results: [testTvSummary],
          ),
        );

        final result = await repository.getTrendingShows();
        expect(result.shows.length, 1);
        expect(result.shows.first.title, 'Breaking Bad');
      });

      test('maps 500 server errors to ShowsServerException', () async {
        when(
          () => tmdbApiClient.getTrendingTv(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenThrow(
          const TmdbApiException(message: 'Internal error', statusCode: 500),
        );

        expect(
          () => repository.getTrendingShows(),
          throwsA(isA<ShowsServerException>()),
        );
      });
    });

    group('getPopularShows', () {
      test('returns popular shows successfully', () async {
        when(
          () => tmdbApiClient.getPopularTv(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 2,
            totalResults: 40,
            results: [testTvSummary],
          ),
        );

        final result = await repository.getPopularShows();
        expect(result.shows.length, 1);
      });

      test('enriches show status from cache if cached in SQLite', () async {
        const cachedShow = ShowDetail(
          id: 1396,
          title: 'Breaking Bad',
          status: 'Ended',
        );
        when(
          () => cacheClient.getShow(
            '1396',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(cachedShow.toJson()),
            cachedAt: DateTime.now().toUtc(),
            isExpired: false,
            data: jsonEncode(cachedShow.toJson()),
          ),
        );

        const unpopulated = TmdbShowSummary(id: 1396, name: 'Breaking Bad');

        when(
          () => tmdbApiClient.getPopularTv(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 1,
            totalResults: 1,
            results: [unpopulated],
          ),
        );

        final result = await repository.getPopularShows();
        expect(result.shows.first.status, 'Ended');
        expect(result.shows.first.isConcluded, isTrue);
      });

      test('maps network connection errors to ShowsNetworkException', () async {
        when(
          () => tmdbApiClient.getPopularTv(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenThrow(const TmdbApiException(message: 'Connection timeout'));

        expect(
          () => repository.getPopularShows(),
          throwsA(isA<ShowsNetworkException>()),
        );
      });
    });

    group('getOnTheAirShows', () {
      test('returns on the air shows successfully', () async {
        when(
          () => tmdbApiClient.getOnTheAirTv(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 1,
            totalResults: 10,
            results: [testAnimeSummary],
          ),
        );

        final result = await repository.getOnTheAirShows();
        expect(result.shows.length, 1);
      });
    });

    group('discoverAnime', () {
      test('returns anime shows successfully', () async {
        when(
          () => tmdbApiClient.discoverAnime(
            page: any<int>(named: 'page'),
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbPaginatedShows(
            page: 1,
            totalPages: 1,
            totalResults: 5,
            results: [testAnimeSummary],
          ),
        );

        final result = await repository.discoverAnime();
        expect(result.shows.length, 1);
        expect(result.shows.first.isAnime, isTrue);
      });
    });

    group('getShowDetail', () {
      test(
        'throws ShowsValidationException when seriesId is invalid',
        () async {
          expect(
            () => repository.getShowDetail('invalid_id'),
            throwsA(isA<ShowsValidationException>()),
          );
          verifyZeroInteractions(tmdbApiClient);
        },
      );

      test(
        'returns fresh cached ShowDetail without calling TMDB or AniList',
        () async {
          final cachedDetail = ShowDetail.fromTmdb(
            testShowDetailTmdb,
            statusDiscriminationChecked: true,
          );
          when(
            () => cacheClient.getShow(
              '1396',
              locale: any<String?>(named: 'locale'),
            ),
          ).thenAnswer(
            (_) async => CacheEntry<String>(
              payloadJson: jsonEncode(cachedDetail.toJson()),
              cachedAt: DateTime.now().toUtc(),
              isExpired: false,
              data: jsonEncode(cachedDetail.toJson()),
            ),
          );

          final result = await repository.getShowDetail('1396');
          expect(result.title, 'Breaking Bad');
          verifyZeroInteractions(tmdbApiClient);
          verifyZeroInteractions(animeApiClient);
        },
      );

      test(
        'updates watchProviders when requested region differs in cache hit',
        () async {
          final cachedDetail = ShowDetail.fromTmdb(
            testShowDetailTmdb,
            statusDiscriminationChecked: true,
          );
          when(
            () => cacheClient.getShow(
              '1396',
              locale: any<String?>(named: 'locale'),
            ),
          ).thenAnswer(
            (_) async => CacheEntry<String>(
              payloadJson: jsonEncode(cachedDetail.toJson()),
              cachedAt: DateTime.now().toUtc(),
              isExpired: false,
              data: jsonEncode(cachedDetail.toJson()),
            ),
          );

          final result = await repository.getShowDetail(
            '1396',
            watchRegion: 'US',
          );
          expect(result.watchRegion, 'US');
          expect(result.watchProviders?.flatrate.first.providerName, 'Netflix');
        },
      );

      test(
        'fetches from TMDB, writes to cache, and skips AniList for non-anime',
        () async {
          when(
            () => cacheClient.getShow(
              '1396',
              locale: any<String?>(named: 'locale'),
            ),
          ).thenAnswer((_) async => null);

          when(
            () => tmdbApiClient.getTvDetails(
              1396,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => testShowDetailTmdb);

          when(
            () => cacheClient.upsertShow(
              '1396',
              any<String>(),
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer((_) async {});

          final result = await repository.getShowDetail('1396');
          expect(result.title, 'Breaking Bad');
          expect(result.isAnime, isFalse);
          verify(() => tmdbApiClient.getTvDetails(1396)).called(1);
          verifyNever(
            () =>
                animeApiClient.enrichAnime(title: any<String>(named: 'title')),
          );
          verify(
            () => cacheClient.upsertShow(
              '1396',
              any<String>(),
              locale: any<String>(named: 'locale'),
            ),
          ).called(1);
        },
      );

      test('enriches with AniList and writes both caches for anime', () async {
        when(
          () => cacheClient.getShow(
            '85937',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer((_) async => null);

        when(() => cacheClient.getAnimeEnrichment('85937'))
            .thenAnswer((_) async => null);

        when(
          () => tmdbApiClient.getTvDetails(
            85937,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => testAnimeDetailTmdb);

        when(
          () => animeApiClient.enrichAnime(
            title: 'Demon Slayer',
            originalTitle: '鬼滅の刃',
            firstAirYear: 2019,
          ),
        ).thenAnswer((_) async => testAnimeMetadata);

        when(() => cacheClient.upsertAnimeEnrichment('85937', any<String>()))
            .thenAnswer((_) async {});

        when(
          () => cacheClient.upsertShow(
            '85937',
            any<String>(),
            locale: any<String>(named: 'locale'),
          ),
        ).thenAnswer((_) async {});

        final result = await repository.getShowDetail('85937');
        expect(result.title, 'Demon Slayer');
        expect(result.isAnime, isTrue);
        expect(result.anilistId, 101922);
        expect(result.romajiTitle, 'Kimetsu no Yaiba');
        expect(result.studios, ['ufotable']);

        verify(
          () => animeApiClient.enrichAnime(
            title: 'Demon Slayer',
            originalTitle: '鬼滅の刃',
            firstAirYear: 2019,
          ),
        ).called(1);
        verify(() => cacheClient.upsertAnimeEnrichment('85937', any<String>()))
            .called(1);
      });

      test(
        'uses cached 24h anime enrichment without calling AniList when fresh',
        () async {
          when(
            () => cacheClient.getShow(
              '85937',
              locale: any<String?>(named: 'locale'),
            ),
          ).thenAnswer((_) async => null);

          when(() => cacheClient.getAnimeEnrichment('85937')).thenAnswer(
            (_) async => CacheEntry<String>(
              payloadJson: jsonEncode(testAnimeMetadata.toJson()),
              cachedAt: DateTime.now().toUtc(),
              isExpired: false,
              data: jsonEncode(testAnimeMetadata.toJson()),
            ),
          );

          when(
            () => tmdbApiClient.getTvDetails(
              85937,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => testAnimeDetailTmdb);

          when(
            () => cacheClient.upsertShow(
              '85937',
              any<String>(),
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer((_) async {});

          final result = await repository.getShowDetail('85937');
          expect(result.anilistId, 101922);
          verifyNever(
            () => animeApiClient.enrichAnime(
              title: any<String>(named: 'title'),
              originalTitle: any<String?>(named: 'originalTitle'),
              firstAirYear: any<int?>(named: 'firstAirYear'),
            ),
          );
        },
      );

      test('degrades gracefully when AniList enrichment throws', () async {
        when(
          () => cacheClient.getShow(
            '85937',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer((_) async => null);

        when(() => cacheClient.getAnimeEnrichment('85937'))
            .thenAnswer((_) async => null);

        when(
          () => tmdbApiClient.getTvDetails(
            85937,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => testAnimeDetailTmdb);

        when(
          () => animeApiClient.enrichAnime(
            title: any<String>(named: 'title'),
            originalTitle: any<String?>(named: 'originalTitle'),
            firstAirYear: any<int?>(named: 'firstAirYear'),
          ),
        ).thenThrow(const AnimeApiException(message: 'AniList 500'));

        when(
          () => cacheClient.upsertShow(
            '85937',
            any<String>(),
            locale: any<String>(named: 'locale'),
          ),
        ).thenAnswer((_) async {});

        final result = await repository.getShowDetail('85937');
        expect(result.title, 'Demon Slayer');
        expect(result.isAnime, isTrue);
        expect(result.anilistId, isNull);
      });

      test(
        'falls back to stale cache entry when network fails (SWR fallback)',
        () async {
          final cachedDetail = ShowDetail.fromTmdb(testShowDetailTmdb);
          when(
            () => cacheClient.getShow(
              '1396',
              locale: any<String?>(named: 'locale'),
            ),
          ).thenAnswer(
            (_) async => CacheEntry<String>(
              payloadJson: jsonEncode(cachedDetail.toJson()),
              cachedAt: DateTime.now().toUtc().subtract(
                const Duration(days: 2),
              ),
              isExpired: true,
              data: jsonEncode(cachedDetail.toJson()),
            ),
          );

          when(
            () => tmdbApiClient.getTvDetails(
              1396,
              language: any<String?>(named: 'language'),
            ),
          ).thenThrow(
            const TmdbApiException(message: 'Network offline', statusCode: 0),
          );

          final result = await repository.getShowDetail('1396');
          expect(result.title, 'Breaking Bad');
        },
      );

      test(
        'throws ShowsNotFoundException when network fails and no cache exists',
        () async {
          when(
            () => cacheClient.getShow(
              '9999',
              locale: any<String?>(named: 'locale'),
            ),
          ).thenAnswer((_) async => null);

          when(
            () => tmdbApiClient.getTvDetails(
              9999,
              language: any<String?>(named: 'language'),
            ),
          ).thenThrow(
            const TmdbApiException(message: 'Not found', statusCode: 404),
          );

          expect(
            () => repository.getShowDetail('9999'),
            throwsA(isA<ShowsNotFoundException>()),
          );
        },
      );
    });

    group('resolveShowStatuses', () {
      test('returns empty map for empty list', () async {
        final result = await repository.resolveShowStatuses([]);
        expect(result, isEmpty);
      });

      test('resolves from cache hit without network call', () async {
        const cachedShow = ShowDetail(
          id: 1396,
          title: 'Breaking Bad',
          status: 'Ended',
          statusDiscriminationChecked: true,
        );
        when(
          () => cacheClient.getShow(
            '1396',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(cachedShow.toJson()),
            cachedAt: DateTime.now().toUtc(),
            isExpired: false,
            data: jsonEncode(cachedShow.toJson()),
          ),
        );

        final result = await repository.resolveShowStatuses(['1396']);
        expect(result, {'1396': 'Ended'});
        verifyZeroInteractions(tmdbApiClient);
      });

      test('fetches uncached show via getShowDetail and caches it', () async {
        when(
          () => cacheClient.getShow(
            '1396',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer((_) async => null);

        when(
          () => tmdbApiClient.getTvDetails(
            1396,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => testShowDetailTmdb);

        when(
          () => cacheClient.upsertShow(
            '1396',
            any<String>(),
            locale: any<String>(named: 'locale'),
          ),
        ).thenAnswer((_) async {});

        final result = await repository.resolveShowStatuses(['1396']);
        expect(result, {'1396': 'Ended'});
      });

      test('handles individual show fetch errors gracefully', () async {
        when(
          () => cacheClient.getShow(
            '9999',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer((_) async => null);

        when(
          () => tmdbApiClient.getTvDetails(
            9999,
            language: any<String?>(named: 'language'),
          ),
        ).thenThrow(
          const TmdbApiException(message: 'Not found', statusCode: 404),
        );

        final result = await repository.resolveShowStatuses(['9999']);
        expect(result, isEmpty);
      });
    });

    group('getSeasonDetail', () {
      test(
        'throws ShowsValidationException when seriesId is invalid',
        () async {
          expect(
            () => repository.getSeasonDetail('bad_id', 1),
            throwsA(isA<ShowsValidationException>()),
          );
        },
      );

      test(
        'returns fresh cached SeasonDetail without calling TMDB (SWR hit)',
        () async {
          final cachedSeason = SeasonDetail.fromTmdb(
            '1396',
            testSeasonDetailTmdb,
          );
          when(
            () => cacheClient.getSeason(
              '1396',
              1,
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer(
            (_) async => CacheEntry<String>(
              payloadJson: jsonEncode(cachedSeason.toJson()),
              cachedAt: DateTime.now().toUtc(),
              isExpired: false,
              data: jsonEncode(cachedSeason.toJson()),
            ),
          );

          final result = await repository.getSeasonDetail('1396', 1);
          expect(result.seasonNumber, 1);
          expect(result.episodes.length, 2);
          verifyZeroInteractions(tmdbApiClient);
        },
      );

      test(
        'fetches from TMDB, naturally sorts episodes, and writes cache',
        () async {
          when(
            () => cacheClient.getSeason(
              '1396',
              1,
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer((_) async => null);

          when(
            () => tmdbApiClient.getSeasonDetails(
              1396,
              1,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => testSeasonDetailTmdb);

          when(
            () => cacheClient.upsertSeason(
              '1396',
              1,
              any<String>(),
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer((_) async {});

          final result = await repository.getSeasonDetail('1396', 1);
          expect(result.seasonNumber, 1);
          expect(result.episodes[0].episodeKey, 'S1E1');
          expect(result.episodes[1].episodeKey, 'S1E2');

          verify(
            () => cacheClient.upsertSeason(
              '1396',
              1,
              any<String>(),
              locale: any<String>(named: 'locale'),
            ),
          ).called(1);
        },
      );

      test(
        'falls back to stale season cache when TMDB network fails',
        () async {
          final cachedSeason = SeasonDetail.fromTmdb(
            '1396',
            testSeasonDetailTmdb,
          );
          when(
            () => cacheClient.getSeason(
              '1396',
              1,
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer(
            (_) async => CacheEntry<String>(
              payloadJson: jsonEncode(cachedSeason.toJson()),
              cachedAt: DateTime.now().toUtc().subtract(
                const Duration(hours: 1),
              ),
              isExpired: true,
              data: jsonEncode(cachedSeason.toJson()),
            ),
          );

          when(
            () => tmdbApiClient.getSeasonDetails(
              1396,
              1,
              language: any<String?>(named: 'language'),
            ),
          ).thenThrow(
            const TmdbApiException(message: 'Connection reset', statusCode: 0),
          );

          final result = await repository.getSeasonDetail('1396', 1);
          expect(result.seasonNumber, 1);
          expect(result.episodes.length, 2);
        },
      );
    });

    group('getMultipleSeasons', () {
      test('returns empty list when seasonNumbers is empty', () async {
        final result = await repository.getMultipleSeasons('1396', []);
        expect(result, isEmpty);
      });

      test(
        'fetches all seasons and sorts them naturally by seasonNumber',
        () async {
          when(
            () => cacheClient.getSeason(
              '1396',
              any<int>(),
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer((_) async => null);

          when(
            () => tmdbApiClient.getSeasonDetails(
              1396,
              2,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer(
            (_) async => const TmdbSeasonDetail(
              id: 102,
              seasonNumber: 2,
              name: 'Season 2',
            ),
          );

          when(
            () => tmdbApiClient.getSeasonDetails(
              1396,
              1,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer(
            (_) async => const TmdbSeasonDetail(
              id: 101,
              seasonNumber: 1,
              name: 'Season 1',
            ),
          );

          when(
            () => cacheClient.upsertSeason(
              '1396',
              any<int>(),
              any<String>(),
              locale: any<String>(named: 'locale'),
            ),
          ).thenAnswer((_) async {});

          final result = await repository.getMultipleSeasons('1396', [2, 1]);
          expect(result.length, 2);
          expect(result[0].seasonNumber, 1);
          expect(result[1].seasonNumber, 2);
        },
      );
    });

    group('cache and account passthroughs', () {
      test('invalidateShow delegates to cacheClient', () async {
        when(() => cacheClient.invalidateShow('1396'))
            .thenAnswer((_) async => 1);
        final count = await repository.invalidateShow('1396');
        expect(count, 1);
        verify(() => cacheClient.invalidateShow('1396')).called(1);
      });

      test('invalidateSeason delegates to cacheClient', () async {
        when(() => cacheClient.invalidateSeason('1396', 1))
            .thenAnswer((_) async => 1);
        final count = await repository.invalidateSeason('1396', 1);
        expect(count, 1);
        verify(() => cacheClient.invalidateSeason('1396', 1)).called(1);
      });

      test('invalidateSeasonsForShow delegates to cacheClient', () async {
        when(() => cacheClient.invalidateSeasonsForShow('1396'))
            .thenAnswer((_) async => 5);
        final count = await repository.invalidateSeasonsForShow('1396');
        expect(count, 5);
        verify(() => cacheClient.invalidateSeasonsForShow('1396')).called(1);
      });

      test('invalidateAnimeEnrichment delegates to cacheClient', () async {
        when(() => cacheClient.invalidateAnimeEnrichment('85937'))
            .thenAnswer((_) async => 1);
        final count = await repository.invalidateAnimeEnrichment('85937');
        expect(count, 1);
        verify(() => cacheClient.invalidateAnimeEnrichment('85937')).called(1);
      });

      test('clearCache delegates to cacheClient', () async {
        when(() => cacheClient.clearCache()).thenAnswer((_) async {});
        await repository.clearCache();
        verify(() => cacheClient.clearCache()).called(1);
      });

      test('getSavedAccounts delegates to cacheClient', () async {
        final record = SavedAccountRecord(
          uid: 'user-1',
          email: 'test@example.com',
          displayName: 'Test User',
          providerId: 'google.com',
          lastSignedInAt: DateTime.now().toUtc(),
        );
        when(() => cacheClient.getSavedAccounts())
            .thenAnswer((_) async => [record]);

        final accounts = await repository.getSavedAccounts();
        expect(accounts.length, 1);
        expect(accounts.first.uid, 'user-1');
        verify(() => cacheClient.getSavedAccounts()).called(1);
      });

      test('getSavedAccount delegates to cacheClient', () async {
        when(() => cacheClient.getSavedAccount('u1'))
            .thenAnswer((_) async => null);
        final account = await repository.getSavedAccount('u1');
        expect(account, isNull);
        verify(() => cacheClient.getSavedAccount('u1')).called(1);
      });

      test('upsertSavedAccount delegates to cacheClient', () async {
        final record = SavedAccountRecord(
          uid: 'u2',
          email: 'u2@example.com',
          displayName: 'U2',
          providerId: 'apple.com',
          lastSignedInAt: DateTime.now().toUtc(),
        );
        when(() => cacheClient.upsertSavedAccount(record))
            .thenAnswer((_) async {});

        await repository.upsertSavedAccount(record);
        verify(() => cacheClient.upsertSavedAccount(record)).called(1);
      });

      test('removeSavedAccount delegates to cacheClient', () async {
        when(() => cacheClient.removeSavedAccount('u1'))
            .thenAnswer((_) async => 1);
        final count = await repository.removeSavedAccount('u1');
        expect(count, 1);
        verify(() => cacheClient.removeSavedAccount('u1')).called(1);
      });
    });

    group('anime Season-1 collapse splitting via TMDB episode_groups', () {
      const collapsedAnimeTmdb = TmdbShowDetail(
        id: 96316,
        name: 'Rent-a-Girlfriend',
        originalName: '彼女、お借りします',
        genres: [TmdbGenre(id: 16, name: 'Animation')],
        originCountry: ['JP'],
        originalLanguage: 'ja',
        status: 'Returning Series',
        numberOfEpisodes: 4,
        numberOfSeasons: 1,
        seasons: [
          TmdbSeasonSummary(
            id: 100,
            seasonNumber: 0,
            name: 'Specials',
            episodeCount: 1,
          ),
          TmdbSeasonSummary(
            id: 101,
            seasonNumber: 1,
            name: 'Season 1',
            episodeCount: 4,
            airDate: '2020-07-11',
          ),
        ],
        episodeGroups: [
          TmdbEpisodeGroupSummary(
            id: 'eg-seasons',
            name: 'Seasons',
            type: 6,
            groupCount: 2,
            episodeCount: 4,
          ),
        ],
      );

      const groupedDetail = TmdbEpisodeGroupDetail(
        id: 'eg-seasons',
        name: 'Seasons',
        type: 6,
        groupCount: 2,
        episodeCount: 4,
        groups: [
          TmdbEpisodeGroupSeason(
            id: 'grp-0',
            name: 'Specials',
            order: 0,
            episodes: [
              TmdbEpisode(
                id: 900,
                seasonNumber: 0,
                episodeNumber: 1,
                name: 'Extra',
                airDate: '2020-06-13',
              ),
            ],
          ),
          TmdbEpisodeGroupSeason(
            id: 'grp-1',
            name: 'Season 1',
            order: 1,
            episodes: [
              TmdbEpisode(
                id: 1,
                seasonNumber: 1,
                episodeNumber: 1,
                name: 'Ep 1',
                airDate: '2020-07-11',
              ),
              TmdbEpisode(
                id: 2,
                seasonNumber: 1,
                episodeNumber: 2,
                name: 'Ep 2',
                airDate: '2020-07-18',
              ),
            ],
          ),
          TmdbEpisodeGroupSeason(
            id: 'grp-2',
            name: 'Season 2',
            order: 2,
            episodes: [
              TmdbEpisode(
                id: 3,
                seasonNumber: 1,
                episodeNumber: 3,
                name: 'Ep 3 (S2E1)',
                airDate: '2022-07-02',
              ),
              TmdbEpisode(
                id: 4,
                seasonNumber: 1,
                episodeNumber: 4,
                name: 'Ep 4 (S2E2)',
                airDate: '2022-07-09',
              ),
            ],
          ),
        ],
      );

      test(
        'splits single-season anime into broadcast seasons and caches them',
        () async {
          when(() => cacheClient.getShow('96316', locale: any(named: 'locale')))
              .thenAnswer((_) async => null);
          when(() => cacheClient.getAnimeEnrichment('96316'))
              .thenAnswer((_) async => null);
          when(
            () => animeApiClient.enrichAnime(
              title: any(named: 'title'),
              originalTitle: any(named: 'originalTitle'),
              firstAirYear: any(named: 'firstAirYear'),
            ),
          ).thenAnswer((_) async => null);
          when(
            () => tmdbApiClient.getTvDetails(
              96316,
              language: any(named: 'language'),
            ),
          ).thenAnswer((_) async => collapsedAnimeTmdb);
          when(
            () => tmdbApiClient.getEpisodeGroupDetails(
              'eg-seasons',
              language: any(named: 'language'),
            ),
          ).thenAnswer((_) async => groupedDetail);
          when(
            () => cacheClient.upsertShow(
              any(),
              any(),
              locale: any(named: 'locale'),
            ),
          ).thenAnswer((_) async {});
          when(
            () => cacheClient.upsertSeason(
              any(),
              any(),
              any(),
              locale: any(named: 'locale'),
            ),
          ).thenAnswer((_) async {});

          final detail = await repository.getShowDetail(
            '96316',
            language: 'en',
          );

          expect(detail.numberOfSeasons, 2);
          expect(detail.seasonsEpisodeGroupId, 'eg-seasons');
          expect(detail.seasonsSplitChecked, isTrue);
          expect(detail.seasons.map((s) => s.seasonNumber), [0, 1, 2]);
          expect(detail.seasons[1].episodeCount, 2);
          expect(detail.seasons[2].episodeCount, 2);

          verify(
            () => cacheClient.upsertSeason(
              '96316',
              2,
              any(
                that: allOf(
                  contains('"episode_number":3'),
                  contains('"display_season_number":2'),
                  contains('"display_episode_number":1'),
                ),
              ),
            ),
          ).called(1);

          const epItem = EpisodeItem(
            seriesId: '96316',
            seasonNumber: 1,
            episodeNumber: 3,
            name: 'Ep 3 (S2E1)',
            displaySeasonNumber: 2,
            displayEpisodeNumber: 1,
          );
          expect(epItem.episodeKey, 'S1E3');
          expect(epItem.displayEpisodeKey, 'S2E1');
          expect(epItem.absoluteEpisodeNumber, 3);
        },
      );

      test(
        'refreshes stale pre-upgrade cached single-season anime once',
        () async {
          final legacyDetail = ShowDetail.fromTmdb(collapsedAnimeTmdb);
          expect(legacyDetail.seasonsSplitChecked, isFalse);

          when(() => cacheClient.getShow('96316', locale: any(named: 'locale')))
              .thenAnswer(
                (_) async => CacheEntry<String>(
                  payloadJson: jsonEncode(legacyDetail.toJson()),
                  cachedAt: DateTime.now().toUtc(),
                  isExpired: false,
                ),
              );
          when(() => cacheClient.getAnimeEnrichment('96316'))
              .thenAnswer((_) async => null);
          when(
            () => animeApiClient.enrichAnime(
              title: any(named: 'title'),
              originalTitle: any(named: 'originalTitle'),
              firstAirYear: any(named: 'firstAirYear'),
            ),
          ).thenAnswer((_) async => null);
          when(
            () => tmdbApiClient.getTvDetails(
              96316,
              language: any(named: 'language'),
            ),
          ).thenAnswer((_) async => collapsedAnimeTmdb);
          when(
            () => tmdbApiClient.getEpisodeGroupDetails(
              'eg-seasons',
              language: any(named: 'language'),
            ),
          ).thenAnswer((_) async => groupedDetail);
          when(
            () => cacheClient.upsertShow(
              any(),
              any(),
              locale: any(named: 'locale'),
            ),
          ).thenAnswer((_) async {});
          when(
            () => cacheClient.upsertSeason(
              any(),
              any(),
              any(),
              locale: any(named: 'locale'),
            ),
          ).thenAnswer((_) async {});

          final refreshed = await repository.getShowDetail(
            '96316',
            language: 'en',
          );
          expect(refreshed.numberOfSeasons, 2);
          expect(refreshed.seasonsSplitChecked, isTrue);
        },
      );
    });

    group('3-state broadcast status discrimination', () {
      final fixedClock = DateTime.utc(2026, 11, 26, 12);

      test(
        'TMDB Returning Series or inProduction resolves to Ongoing',
        () async {
          const returningTmdb = TmdbShowDetail(
            id: 101,
            name: 'Returning Show',
            status: 'Returning Series',
          );
          when(
            () => tmdbApiClient.getTvDetails(
              101,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => returningTmdb);

          final detail = await repository.getShowDetail('101');
          expect(detail.status, 'Returning Series');
          expect(detail.isOngoing, isTrue);
          expect(detail.isConcluded, isFalse);
          expect(detail.isUnclear, isFalse);
          expect(detail.statusDiscriminationChecked, isTrue);

          const inProdTmdb = TmdbShowDetail(
            id: 102,
            name: 'In Production Show',
            status: 'Ended',
            inProduction: true,
          );
          when(
            () => tmdbApiClient.getTvDetails(
              102,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => inProdTmdb);

          final inProdDetail = await repository.getShowDetail('102');
          expect(inProdDetail.status, 'Returning Series');
          expect(inProdDetail.isOngoing, isTrue);
        },
      );

      test('TMDB Canceled resolves to Concluded', () async {
        const canceledTmdb = TmdbShowDetail(
          id: 103,
          name: 'Canceled Show',
          status: 'Canceled',
        );
        when(
          () => tmdbApiClient.getTvDetails(
            103,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => canceledTmdb);

        final detail = await repository.getShowDetail('103');
        expect(detail.status, 'Canceled');
        expect(detail.isConcluded, isTrue);
        expect(detail.isOngoing, isFalse);
        expect(detail.isUnclear, isFalse);
        expect(detail.statusDiscriminationChecked, isTrue);
      });

      test('Anime with AniList hasActiveOrUpcomingTvSequel: true '
          'overrides TMDB Ended', () async {
        const spyFamilyTmdb = TmdbShowDetail(
          id: 104,
          name: 'SPY x FAMILY',
          status: 'Ended',
          genres: [TmdbGenre(id: 16, name: 'Animation')],
          originCountry: ['JP'],
          originalLanguage: 'ja',
        );
        when(
          () => tmdbApiClient.getTvDetails(
            104,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => spyFamilyTmdb);
        when(
          () => animeApiClient.enrichAnime(
            title: any<String>(named: 'title'),
            originalTitle: any<String?>(named: 'originalTitle'),
            firstAirYear: any<int?>(named: 'firstAirYear'),
          ),
        ).thenAnswer(
          (_) async => const AnimeMetadata(
            anilistId: 140960,
            hasActiveOrUpcomingTvSequel: true,
          ),
        );

        final detail = await repository.getShowDetail('104');
        expect(detail.status, 'Returning Series');
        expect(detail.isOngoing, isTrue);
        expect(detail.isConcluded, isFalse);
        expect(detail.isUnclear, isFalse);
      });

      test('Miniseries (type: Miniseries) with TVMaze To Be Determined '
          'resolves to Ended', () async {
        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          tvmazeStatusLookup: (_) async => 'To Be Determined',
          clock: () => fixedClock,
        );

        const visionQuestTmdb = TmdbShowDetail(
          id: 105,
          name: 'VisionQuest',
          status: 'Ended',
          type: 'Miniseries',
          externalIds: TmdbExternalIds(imdbId: 'tt9999999'),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            105,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => visionQuestTmdb);

        final detail = await customRepo.getShowDetail('105');
        expect(detail.status, 'Ended');
        expect(detail.isConcluded, isTrue);
        expect(detail.isUnclear, isFalse);
      });

      test(
        'TVMaze To Be Determined on scripted TV resolves to Unclear',
        () async {
          final customRepo = ShowsRepository(
            tmdbApiClient: tmdbApiClient,
            animeApiClient: animeApiClient,
            cacheClient: cacheClient,
            tvmazeStatusLookup: (_) async => 'To Be Determined',
            clock: () => fixedClock,
          );

          const scriptedTmdb = TmdbShowDetail(
            id: 106,
            name: 'Scripted TBD',
            status: 'Ended',
            type: 'Scripted',
            externalIds: TmdbExternalIds(imdbId: 'tt1111111'),
          );
          when(
            () => tmdbApiClient.getTvDetails(
              106,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => scriptedTmdb);

          final detail = await customRepo.getShowDetail('106');
          expect(detail.status, 'Unclear');
          expect(detail.isUnclear, isTrue);
          expect(detail.isConcluded, isFalse);
          expect(detail.isOngoing, isFalse);
        },
      );

      test('TVMaze Ended resolves to Ended', () async {
        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          tvmazeStatusLookup: (_) async => 'Ended',
          clock: () => fixedClock,
        );

        const scriptedTmdb = TmdbShowDetail(
          id: 107,
          name: 'Scripted Ended',
          status: 'Ended',
          type: 'Scripted',
          externalIds: TmdbExternalIds(imdbId: 'tt2222222'),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            107,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => scriptedTmdb);

        final detail = await customRepo.getShowDetail('107');
        expect(detail.status, 'Ended');
        expect(detail.isConcluded, isTrue);
      });

      test('TVMaze Running resolves to Returning Series', () async {
        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          tvmazeStatusLookup: (_) async => 'Running',
          clock: () => fixedClock,
        );

        const scriptedTmdb = TmdbShowDetail(
          id: 108,
          name: 'Scripted Running',
          status: 'Ended',
          type: 'Scripted',
          externalIds: TmdbExternalIds(imdbId: 'tt3333333'),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            108,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => scriptedTmdb);

        final detail = await customRepo.getShowDetail('108');
        expect(detail.status, 'Returning Series');
        expect(detail.isOngoing, isTrue);
      });

      test('TVMaze unavailable + anime hasOngoingSourceMaterial: true '
          'resolves to Unclear', () async {
        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          tvmazeStatusLookup: (_) async => null,
          clock: () => fixedClock,
        );

        const dressUpTmdb = TmdbShowDetail(
          id: 109,
          name: 'My Dress-Up Darling',
          status: 'Ended',
          genres: [TmdbGenre(id: 16, name: 'Animation')],
          originCountry: ['JP'],
          originalLanguage: 'ja',
          externalIds: TmdbExternalIds(imdbId: 'tt4444444'),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            109,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => dressUpTmdb);
        when(
          () => animeApiClient.enrichAnime(
            title: any<String>(named: 'title'),
            originalTitle: any<String?>(named: 'originalTitle'),
            firstAirYear: any<int?>(named: 'firstAirYear'),
          ),
        ).thenAnswer(
          (_) async => const AnimeMetadata(
            anilistId: 132405,
            hasOngoingSourceMaterial: true,
          ),
        );

        final detail = await customRepo.getShowDetail('109');
        expect(detail.status, 'Unclear');
        expect(detail.isUnclear, isTrue);
        expect(detail.isConcluded, isFalse);
      });

      test('TVMaze unavailable + recent lastAirDate (<= 548 days) '
          'resolves to Unclear', () async {
        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          tvmazeStatusLookup: (_) async => null,
          clock: () => fixedClock,
        );

        const recentTmdb = TmdbShowDetail(
          id: 110,
          name: 'Recent Series',
          status: 'Ended',
          lastAirDate: '2026-06-01',
          externalIds: TmdbExternalIds(imdbId: 'tt5555555'),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            110,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => recentTmdb);

        final detail = await customRepo.getShowDetail('110');
        expect(detail.status, 'Unclear');
        expect(detail.isUnclear, isTrue);
      });

      test(
        'TVMaze unavailable + old lastAirDate (> 548 days) resolves to Ended',
        () async {
          final customRepo = ShowsRepository(
            tmdbApiClient: tmdbApiClient,
            animeApiClient: animeApiClient,
            cacheClient: cacheClient,
            tvmazeStatusLookup: (_) async => null,
            clock: () => fixedClock,
          );

          const oldTmdb = TmdbShowDetail(
            id: 111,
            name: 'Old Series',
            status: 'Ended',
            lastAirDate: '2023-01-01',
            externalIds: TmdbExternalIds(imdbId: 'tt6666666'),
          );
          when(
            () => tmdbApiClient.getTvDetails(
              111,
              language: any<String?>(named: 'language'),
            ),
          ).thenAnswer((_) async => oldTmdb);

          final detail = await customRepo.getShowDetail('111');
          expect(detail.status, 'Ended');
          expect(detail.isConcluded, isTrue);
        },
      );

      test('stale cached ShowDetail with statusDiscriminationChecked == false '
          'refreshes once cleanly', () async {
        final preUpgradeCachedShow = ShowDetail.fromJson(const {
          'id': 112,
          'title': 'Pre-upgrade Show',
          'status': 'Ended',
        });
        when(
          () =>
              cacheClient.getShow('112', locale: any<String?>(named: 'locale')),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(preUpgradeCachedShow.toJson()),
            cachedAt: DateTime.now().toUtc(),
            isExpired: false,
            data: jsonEncode(preUpgradeCachedShow.toJson()),
          ),
        );

        const updatedTmdb = TmdbShowDetail(
          id: 112,
          name: 'Pre-upgrade Show',
          status: 'Returning Series',
        );
        when(
          () => tmdbApiClient.getTvDetails(
            112,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => updatedTmdb);

        final refreshed = await repository.getShowDetail('112');
        expect(refreshed.status, 'Returning Series');
        expect(refreshed.statusDiscriminationChecked, isTrue);
        verify(() => tmdbApiClient.getTvDetails(112)).called(1);
      });

      test('resolveShowStatuses revalidates when cached '
          'status_discrimination_checked is false', () async {
        final unvalidatedCachedShow = ShowDetail.fromJson(const {
          'id': 113,
          'title': 'Unvalidated Show',
          'status': 'Ended',
        });
        when(
          () =>
              cacheClient.getShow('113', locale: any<String?>(named: 'locale')),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(unvalidatedCachedShow.toJson()),
            cachedAt: DateTime.now().toUtc(),
            isExpired: false,
            data: jsonEncode(unvalidatedCachedShow.toJson()),
          ),
        );

        const validatedTmdb = TmdbShowDetail(
          id: 113,
          name: 'Unvalidated Show',
          status: 'Returning Series',
        );
        when(
          () => tmdbApiClient.getTvDetails(
            113,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer((_) async => validatedTmdb);

        final statuses = await repository.resolveShowStatuses(['113']);
        expect(statuses, {'113': 'Returning Series'});
        verify(() => tmdbApiClient.getTvDetails(113)).called(1);
      });

      test('bypasses 24h ShowDetail and AnimeMetadata cache when '
          'nextAiringEpisode has elapsed', () async {
        final fixedNow = DateTime.utc(2026, 11, 27, 20);
        final elapsedAiringAt =
            DateTime.utc(2026, 11, 27, 12).millisecondsSinceEpoch ~/ 1000;
        final nextWeekAiringAt =
            DateTime.utc(2026, 12, 4, 12).millisecondsSinceEpoch ~/ 1000;

        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          clock: () => fixedNow,
        );

        final cachedShow = ShowDetail(
          id: 328010,
          title: "Devils' Crest",
          isAnime: true,
          status: 'Returning Series',
          inProduction: true,
          statusDiscriminationChecked: true,
          seasonsSplitChecked: true,
          seasons: const [
            SeasonSummary(
              id: 1,
              seasonNumber: 1,
              name: 'Season 1',
              episodeCount: 12,
            ),
          ],
          nextAiringEpisode: AnimeNextAiringEpisode(
            episode: 5,
            airingAtEpoch: elapsedAiringAt,
          ),
        );
        when(
          () => cacheClient.getShow(
            '328010',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(cachedShow.toJson()),
            cachedAt: fixedNow.subtract(const Duration(hours: 12)),
            isExpired: false,
            data: jsonEncode(cachedShow.toJson()),
          ),
        );

        final staleAnimeMeta = AnimeMetadata(
          anilistId: 199000,
          nextAiringEpisode: AnimeNextAiringEpisode(
            episode: 5,
            airingAtEpoch: elapsedAiringAt,
          ),
        );
        when(() => cacheClient.getAnimeEnrichment('328010')).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(staleAnimeMeta.toJson()),
            cachedAt: fixedNow.subtract(const Duration(hours: 12)),
            isExpired: false,
            data: jsonEncode(staleAnimeMeta.toJson()),
          ),
        );

        when(
          () => tmdbApiClient.getTvDetails(
            328010,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbShowDetail(
            id: 328010,
            name: "Devils' Crest",
            genres: [TmdbGenre(id: 16, name: 'Animation')],
            originCountry: ['JP'],
            originalLanguage: 'ja',
            status: 'Returning Series',
            inProduction: true,
            numberOfEpisodes: 4,
            numberOfSeasons: 1,
            seasons: [
              TmdbSeasonSummary(
                id: 1,
                seasonNumber: 1,
                name: 'Season 1',
                episodeCount: 12,
              ),
            ],
          ),
        );
        when(
          () => animeApiClient.enrichAnime(
            title: any(named: 'title'),
            originalTitle: any(named: 'originalTitle'),
            firstAirYear: any(named: 'firstAirYear'),
          ),
        ).thenAnswer(
          (_) async => AnimeMetadata(
            anilistId: 199000,
            nextAiringEpisode: AnimeNextAiringEpisode(
              episode: 6,
              airingAtEpoch: nextWeekAiringAt,
            ),
          ),
        );

        final refreshed = await customRepo.getShowDetail('328010');
        expect(refreshed.nextAiringEpisode?.episode, 6);
        verify(() => tmdbApiClient.getTvDetails(328010)).called(1);
        verify(
          () => animeApiClient.enrichAnime(
            title: any(named: 'title'),
            originalTitle: any(named: 'originalTitle'),
            firstAirYear: any(named: 'firstAirYear'),
          ),
        ).called(1);
      });

      test('bypasses 24h ShowDetail cache when nextEpisodeToAir date '
          'has arrived', () async {
        final fixedNow = DateTime.utc(2026, 11, 27, 20);
        final customRepo = ShowsRepository(
          tmdbApiClient: tmdbApiClient,
          animeApiClient: animeApiClient,
          cacheClient: cacheClient,
          clock: () => fixedNow,
        );

        const cachedShow = ShowDetail(
          id: 103540,
          title: 'Percy Jackson',
          status: 'Returning Series',
          inProduction: true,
          statusDiscriminationChecked: true,
          nextEpisodeToAir: EpisodeItem(
            id: 901,
            seriesId: '103540',
            episodeNumber: 3,
            seasonNumber: 3,
            name: 'Ep 3',
            airDate: '2026-11-27',
          ),
        );
        when(
          () => cacheClient.getShow(
            '103540',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(cachedShow.toJson()),
            cachedAt: fixedNow.subtract(const Duration(hours: 6)),
            isExpired: false,
            data: jsonEncode(cachedShow.toJson()),
          ),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            103540,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbShowDetail(
            id: 103540,
            name: 'Percy Jackson',
            status: 'Returning Series',
            inProduction: true,
            nextEpisodeToAir: TmdbEpisode(
              id: 902,
              episodeNumber: 4,
              seasonNumber: 3,
              name: 'Ep 4',
              airDate: '2026-12-04',
            ),
          ),
        );

        final refreshed = await customRepo.getShowDetail('103540');
        expect(refreshed.nextEpisodeToAir?.episodeNumber, 4);
        verify(() => tmdbApiClient.getTvDetails(103540)).called(1);
      });

      test('bypasses cached ShowDetail when statusDiscriminationVersion '
          'is below currentStatusVersion', () async {
        final legacyPayload = const ShowDetail(
          id: 120089,
          title: 'SPY x FAMILY',
          status: 'Unclear',
          statusDiscriminationChecked: true,
        ).toJson()..remove('status_discrimination_version');

        when(
          () => cacheClient.getShow(
            '120089',
            locale: any<String?>(named: 'locale'),
          ),
        ).thenAnswer(
          (_) async => CacheEntry<String>(
            payloadJson: jsonEncode(legacyPayload),
            cachedAt: DateTime.now().toUtc(),
            isExpired: false,
            data: jsonEncode(legacyPayload),
          ),
        );
        when(
          () => tmdbApiClient.getTvDetails(
            120089,
            language: any<String?>(named: 'language'),
          ),
        ).thenAnswer(
          (_) async => const TmdbShowDetail(
            id: 120089,
            name: 'SPY x FAMILY',
            status: 'Returning Series',
            inProduction: true,
          ),
        );

        final refreshed = await repository.getShowDetail('120089');
        expect(refreshed.status, 'Returning Series');
        expect(
          refreshed.statusDiscriminationVersion,
          ShowDetail.currentStatusVersion,
        );
        verify(() => tmdbApiClient.getTvDetails(120089)).called(1);
      });
    });
  });
}

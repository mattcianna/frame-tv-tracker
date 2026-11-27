import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

class MockDio extends Mock implements Dio;

void main() {
  late MockDio mockDio;
  late TmdbApiClient client;

  setUp(() {
    mockDio = MockDio();
    client = TmdbApiClient(dio: mockDio);
  });

  group('TmdbApiClient', () {
    test(
      'searchTv sends correct query parameters and parses results',
      () async {
        when(
          () => mockDio.get<dynamic>(
            '/search/tv',
            queryParameters: {'query': 'Breaking Bad', 'page': 1},
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/search/tv'),
            statusCode: 200,
            data: {
              'page': 1,
              'total_pages': 1,
              'total_results': 1,
              'results': [
                {
                  'id': 1396,
                  'name': 'Breaking Bad',
                  'overview': 'Walter White chemistry...',
                  'genre_ids': [18, 80],
                  'origin_country': ['US'],
                },
              ],
            },
          ),
        );

        final result = await client.searchTv('Breaking Bad');
        expect(result.results.length, equals(1));
        expect(result.results.first.name, equals('Breaking Bad'));
      },
    );

    test('getTrendingTv requests correct path with timeWindow', () async {
      when(
        () => mockDio.get<dynamic>(
          '/trending/tv/week',
          queryParameters: {'page': 2, 'language': 'it'},
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/trending/tv/week'),
          statusCode: 200,
          data: {
            'page': 2,
            'total_pages': 5,
            'total_results': 100,
            'results': <dynamic>[],
          },
        ),
      );

      final result = await client.getTrendingTv(
        timeWindow: 'week',
        page: 2,
        language: 'it',
      );
      expect(result.page, equals(2));
      expect(result.totalPages, equals(5));
    });

    test('getPopularTv requests /tv/popular', () async {
      when(
        () => mockDio.get<dynamic>('/tv/popular', queryParameters: {'page': 1}),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/tv/popular'),
          statusCode: 200,
          data: {
            'page': 1,
            'total_pages': 1,
            'total_results': 0,
            'results': <dynamic>[],
          },
        ),
      );

      final result = await client.getPopularTv();
      expect(result.results, isEmpty);
    });

    test('getOnTheAirTv requests /tv/on_the_air', () async {
      when(
        () => mockDio.get<dynamic>(
          '/tv/on_the_air',
          queryParameters: {'page': 1},
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/tv/on_the_air'),
          statusCode: 200,
          data: {
            'page': 1,
            'total_pages': 1,
            'total_results': 0,
            'results': <dynamic>[],
          },
        ),
      );

      final result = await client.getOnTheAirTv();
      expect(result.results, isEmpty);
    });

    test('discoverAnime sets genre 16 and origin country JP', () async {
      when(
        () => mockDio.get<dynamic>(
          '/discover/tv',
          queryParameters: {
            'page': 1,
            'with_genres': '16',
            'with_origin_country': 'JP',
            'sort_by': 'popularity.desc',
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/discover/tv'),
          statusCode: 200,
          data: {
            'page': 1,
            'total_pages': 1,
            'total_results': 1,
            'results': [
              {
                'id': 209867,
                'name': 'Frieren',
                'genre_ids': [16],
                'origin_country': ['JP'],
              },
            ],
          },
        ),
      );

      final result = await client.discoverAnime();
      expect(result.results.first.isAnime, isTrue);
    });

    test('discoverTv sends custom filters', () async {
      when(
        () => mockDio.get<dynamic>(
          '/discover/tv',
          queryParameters: {
            'page': 3,
            'with_genres': '18',
            'with_origin_country': 'KR',
            'sort_by': 'vote_average.desc',
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/discover/tv'),
          statusCode: 200,
          data: {
            'page': 3,
            'total_pages': 10,
            'total_results': 200,
            'results': <dynamic>[],
          },
        ),
      );

      final result = await client.discoverTv(
        page: 3,
        withGenres: '18',
        withOriginCountry: 'KR',
        sortBy: 'vote_average.desc',
      );
      expect(result.page, equals(3));
    });

    test('getTvDetails requests append_to_response', () async {
      when(
        () => mockDio.get<dynamic>(
          '/tv/1396',
          queryParameters: {
            'append_to_response':
                'external_ids,watch/providers,videos,content_ratings,'
                'episode_groups',
            'language': 'en-US',
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/tv/1396'),
          statusCode: 200,
          data: {
            'id': 1396,
            'name': 'Breaking Bad',
            'overview': 'Walter White chemistry...',
            'genres': [
              {'id': 18, 'name': 'Drama'},
            ],
            'origin_country': ['US'],
            'number_of_episodes': 62,
            'number_of_seasons': 5,
            'seasons': <dynamic>[],
            'episode_groups': {
              'results': [
                {
                  'id': 'grp-1',
                  'name': 'Seasons',
                  'type': 6,
                  'group_count': 2,
                  'episode_count': 24,
                },
              ],
            },
          },
        ),
      );

      final detail = await client.getTvDetails(1396, language: 'en-US');
      expect(detail.id, equals(1396));
      expect(detail.numberOfEpisodes, equals(62));
      expect(detail.episodeGroups, hasLength(1));
      expect(detail.episodeGroups.first.type, equals(6));
    });

    test('getEpisodeGroupDetails requests /tv/episode_group/{id}', () async {
      when(
        () => mockDio.get<dynamic>(
          '/tv/episode_group/grp-1',
          queryParameters: {'language': 'en-US'},
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/tv/episode_group/grp-1'),
          statusCode: 200,
          data: {
            'id': 'grp-1',
            'name': 'Seasons',
            'type': 6,
            'group_count': 2,
            'episode_count': 2,
            'groups': [
              {
                'id': 's1',
                'name': 'Season 1',
                'order': 1,
                'locked': true,
                'episodes': [
                  {
                    'id': 101,
                    'name': 'Ep 1',
                    'season_number': 1,
                    'episode_number': 1,
                    'air_date': '2020-07-11',
                  },
                ],
              },
              {
                'id': 's2',
                'name': 'Season 2',
                'order': 2,
                'locked': true,
                'episodes': [
                  {
                    'id': 102,
                    'name': 'Ep 13',
                    'season_number': 1,
                    'episode_number': 13,
                    'air_date': '2022-07-02',
                  },
                ],
              },
            ],
          },
        ),
      );

      final eg = await client.getEpisodeGroupDetails(
        'grp-1',
        language: 'en-US',
      );
      expect(eg.id, equals('grp-1'));
      expect(eg.groups, hasLength(2));
      expect(eg.groups[1].episodes.first.episodeKey, equals('S1E13'));
    });

    test(
      'getSeasonDetails requests /tv/{seriesId}/season/{seasonNumber}',
      () async {
        when(
          () => mockDio.get<dynamic>(
            '/tv/1396/season/1',
            queryParameters: {'language': 'it'},
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/tv/1396/season/1'),
            statusCode: 200,
            data: {
              'id': 10,
              'season_number': 1,
              'name': 'Stagione 1',
              'episodes': <dynamic>[],
            },
          ),
        );

        final season = await client.getSeasonDetails(1396, 1, language: 'it');
        expect(season.seasonNumber, equals(1));
      },
    );

    test(
      'wraps DioException in TmdbApiException with status message',
      () async {
        when(
          () => mockDio.get<dynamic>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/tv/99999999'),
            response: Response(
              requestOptions: RequestOptions(path: '/tv/99999999'),
              statusCode: 404,
              data: {
                'status_code': 34,
                'status_message':
                    'The resource you requested could not be found.',
              },
            ),
          ),
        );

        expect(
          () => client.getTvDetails(99999999),
          throwsA(
            isA<TmdbApiException>()
                .having((e) => e.statusCode, 'statusCode', 404)
                .having(
                  (e) => e.message,
                  'message',
                  'The resource you requested could not be found.',
                ),
          ),
        );
      },
    );
  });
}

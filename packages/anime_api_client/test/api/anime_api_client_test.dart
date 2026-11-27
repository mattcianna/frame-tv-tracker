import 'package:anime_api_client/anime_api_client.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockDio extends Mock implements Dio;

void main() {
  late MockDio mockAniListDio;
  late MockDio mockJikanDio;
  late AnimeApiClient client;

  setUp(() {
    mockAniListDio = MockDio();
    mockJikanDio = MockDio();
    client = AnimeApiClient(anilistDio: mockAniListDio, jikanDio: mockJikanDio);
  });

  group('AnimeApiClient', () {
    test('enriches anime from AniList when query succeeds', () async {
      when(() => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')))
          .thenAnswer(
            (_) async => Response(
              requestOptions: RequestOptions(path: '/'),
              statusCode: 200,
              data: {
                'data': {
                  'Media': {
                    'id': 154587,
                    'idMal': 52991,
                    'title': {
                      'romaji': 'Sousou no Frieren',
                      'english': "Frieren: Beyond Journey's End",
                      'native': '葬送のフリーレン',
                    },
                    'format': 'TV',
                    'status': 'FINISHED',
                    'episodes': 28,
                    'meanScore': 91,
                    'studios': {
                      'nodes': [
                        {'name': 'Madhouse'},
                      ],
                    },
                    'nextAiringEpisode': null,
                    'relations': {
                      'edges': [
                        {
                          'relationType': 'SEQUEL',
                          'node': {
                            'id': 182604,
                            'title': {
                              'romaji': 'Sousou no Frieren 2nd Season',
                              'english': 'Frieren Season 2',
                            },
                            'format': 'TV',
                            'status': 'NOT_YET_RELEASED',
                          },
                        },
                      ],
                    },
                  },
                },
              },
            ),
          );

      final metadata = await client.enrichAnime(
        title: "Frieren: Beyond Journey's End",
      );

      expect(metadata, isNotNull);
      expect(metadata?.anilistId, equals(154587));
      expect(metadata?.malId, equals(52991));
      expect(metadata?.meanScore, equals(91));
      expect(metadata?.studios, equals(['Madhouse']));
      expect(metadata?.sequelIds, equals([182604]));
      expect(metadata?.sequels.first.status, equals('NOT_YET_RELEASED'));
      verify(
        () => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')),
      ).called(1);
      verifyNever(
        () => mockJikanDio.get<dynamic>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      );
    });

    test('detects recursive upcoming TV sequel across multi-season chain and '
        'ongoing manga adaptation', () async {
      when(
        () => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: 200,
          data: {
            'data': {
              'Media': {
                'id': 100,
                'title': {'romaji': 'Spy x Family'},
                'format': 'TV',
                'status': 'FINISHED',
                'relations': {
                  'edges': [
                    {
                      'relationType': 'ADAPTATION',
                      'node': {
                        'id': 500,
                        'format': 'MANGA',
                        'status': 'RELEASING',
                      },
                    },
                    {
                      'relationType': 'SEQUEL',
                      'node': {
                        'id': 101,
                        'title': {'romaji': 'Spy x Family Cour 2'},
                        'format': 'TV',
                        'status': 'FINISHED',
                        'relations': {
                          'edges': [
                            {
                              'relationType': 'SEQUEL',
                              'node': {
                                'id': 102,
                                'title': {'romaji': 'Spy x Family Season 2'},
                                'format': 'TV',
                                'status': 'FINISHED',
                                'relations': {
                                  'edges': [
                                    {
                                      'relationType': 'SEQUEL',
                                      'node': {
                                        'id': 103,
                                        'title': {
                                          'romaji': 'Spy x Family Season 3',
                                        },
                                        'format': 'TV',
                                        'status': 'NOT_YET_RELEASED',
                                      },
                                    },
                                  ],
                                },
                              },
                            },
                          ],
                        },
                      },
                    },
                  ],
                },
              },
            },
          },
        ),
      );

      final metadata = await client.enrichAnime(title: 'Spy x Family');
      expect(metadata, isNotNull);
      expect(metadata?.hasActiveOrUpcomingTvSequel, isTrue);
      expect(metadata?.hasOngoingSourceMaterial, isTrue);
    });

    test(
      'falls back to originalTitle on AniList if primary title returns null',
      () async {
        var callCount = 0;
        when(
          () => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')),
        ).thenAnswer((invocation) async {
          callCount++;
          if (callCount == 1) {
            return Response(
              requestOptions: RequestOptions(path: '/'),
              statusCode: 200,
              data: {
                'data': {'Media': null},
              },
            );
          }
          return Response(
            requestOptions: RequestOptions(path: '/'),
            statusCode: 200,
            data: {
              'data': {
                'Media': {
                  'id': 1429,
                  'idMal': 16498,
                  'title': {
                    'romaji': 'Shingeki no Kyojin',
                    'english': 'Attack on Titan',
                  },
                  'format': 'TV',
                  'episodes': 25,
                },
              },
            },
          );
        });

        final metadata = await client.enrichAnime(
          title: 'Attack on Titan',
          originalTitle: 'Shingeki no Kyojin',
        );

        expect(metadata, isNotNull);
        expect(metadata?.anilistId, equals(1429));
        expect(callCount, equals(2));
      },
    );

    test(
      'falls back to Jikan v4 when AniList throws DioException (rate limit)',
      () async {
        when(
          () => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            response: Response(
              requestOptions: RequestOptions(path: '/'),
              statusCode: 429,
            ),
          ),
        );

        when(
          () => mockJikanDio.get<dynamic>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/anime'),
            statusCode: 200,
            data: {
              'data': [
                {
                  'mal_id': 240411,
                  'title': 'Dandadan',
                  'title_english': 'DAN DA DAN',
                  'title_japanese': 'ダンダダン',
                  'type': 'TV',
                  'status': 'Currently Airing',
                  'episodes': 12,
                  'score': 8.65,
                  'studios': [
                    {'mal_id': 1894, 'name': 'Science SARU'},
                  ],
                },
              ],
            },
          ),
        );

        final metadata = await client.enrichAnime(title: 'DAN DA DAN');

        expect(metadata, isNotNull);
        expect(metadata?.anilistId, isNull);
        expect(metadata?.malId, equals(240411));
        expect(metadata?.romajiTitle, equals('Dandadan'));
        expect(metadata?.englishTitle, equals('DAN DA DAN'));
        expect(metadata?.meanScore, equals(87));
        expect(metadata?.studios, equals(['Science SARU']));
        verify(
          () => mockJikanDio.get<dynamic>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).called(1);
      },
    );

    test('returns null when both AniList and Jikan fail', () async {
      when(() => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')))
          .thenThrow(DioException(requestOptions: RequestOptions(path: '/')));

      when(
        () => mockJikanDio.get<dynamic>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions(path: '/')));

      final metadata = await client.enrichAnime(title: 'NonExistentShow');
      expect(metadata, isNull);
    });

    test(
      'follows truncated depth-2 AniList sequel leaf to detect upcoming season',
      () async {
        when(
          () => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')),
        ).thenAnswer((invocation) async {
          final payload =
              invocation.namedArguments[#data] as Map<String, dynamic>?;
          final variables = payload?['variables'] as Map<String, dynamic>?;
          if (variables?['id'] == 158927) {
            return Response<dynamic>(
              requestOptions: RequestOptions(path: '/'),
              data: {
                'data': {
                  'Media': {
                    'id': 158927,
                    'relations': {
                      'edges': [
                        {
                          'relationType': 'SEQUEL',
                          'node': {
                            'id': 177937,
                            'format': 'TV',
                            'status': 'FINISHED',
                            'relations': {
                              'edges': [
                                {
                                  'relationType': 'SEQUEL',
                                  'node': {
                                    'id': 219714,
                                    'format': 'TV',
                                    'status': 'NOT_YET_RELEASED',
                                  },
                                },
                              ],
                            },
                          },
                        },
                      ],
                    },
                  },
                },
              },
            );
          }
          return Response<dynamic>(
            requestOptions: RequestOptions(path: '/'),
            data: {
              'data': {
                'Media': {
                  'id': 140960,
                  'idMal': 50265,
                  'title': {
                    'romaji': 'SPY x FAMILY',
                    'native': 'SPY×FAMILY',
                    'english': 'SPY x FAMILY',
                  },
                  'format': 'TV',
                  'status': 'FINISHED',
                  'episodes': 12,
                  'meanScore': 84,
                  'studios': {'nodes': <Map<String, dynamic>>[]},
                  'relations': {
                    'edges': [
                      {
                        'relationType': 'SEQUEL',
                        'node': {
                          'id': 142838,
                          'format': 'TV',
                          'status': 'FINISHED',
                          'relations': {
                            'edges': [
                              {
                                'relationType': 'SEQUEL',
                                'node': {
                                  'id': 158927,
                                  'format': 'TV',
                                  'status': 'FINISHED',
                                  'relations': {'edges': <dynamic>[]},
                                },
                              },
                            ],
                          },
                        },
                      },
                    ],
                  },
                },
              },
            },
          );
        });

        final metadata = await client.enrichAnime(title: 'SPY x FAMILY');

        expect(metadata, isNotNull);
        expect(metadata?.hasActiveOrUpcomingTvSequel, isTrue);
        verify(
          () => mockAniListDio.post<dynamic>(any(), data: any(named: 'data')),
        ).called(2);
      },
    );
  });
}

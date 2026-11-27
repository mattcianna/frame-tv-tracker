import 'package:anime_api_client/src/exceptions/anime_api_exception.dart';
import 'package:anime_api_client/src/models/anime_metadata.dart';
import 'package:anime_api_client/src/models/anime_next_airing_episode.dart';
import 'package:anime_api_client/src/models/anime_sequel.dart';
import 'package:dio/dio.dart';

/// Pure-Dart client querying AniList GraphQL with Jikan v4 fallback
/// for rich anime metadata enrichment.
class AnimeApiClient {
  /// Creates an [AnimeApiClient].
  ///
  /// Pass optional custom [anilistDio] or [jikanDio] instances for testing.
  new({
    Dio? anilistDio,
    Dio? jikanDio,
    this._anilistEndpoint = defaultAniListEndpoint,
    this._jikanEndpoint = defaultJikanEndpoint,
  }) : _anilistDio =
           anilistDio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 10),
               headers: {'Content-Type': 'application/json'},
             ),
           ),
       _jikanDio =
           jikanDio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 10),
             ),
           );

  /// Default AniList GraphQL endpoint.
  static const String defaultAniListEndpoint = 'https://graphql.anilist.co';

  /// Default Jikan v4 REST API base URL.
  static const String defaultJikanEndpoint = 'https://api.jikan.moe/v4';

  final String _anilistEndpoint;
  final String _jikanEndpoint;
  final Dio _anilistDio;
  final Dio _jikanDio;

  static const String _aniListQuery = r'''
query ($search: String, $seasonYear: Int) {
  Media(search: $search, seasonYear: $seasonYear, type: ANIME) {
    id
    idMal
    title {
      romaji
      english
      native
    }
    format
    status
    episodes
    meanScore
    studios(isMain: true) {
      nodes {
        name
      }
    }
    nextAiringEpisode {
      episode
      airingAt
    }
    relations {
      edges {
        relationType
        node {
          id
          title {
            romaji
            english
            native
          }
          format
          status
          relations {
            edges {
              relationType
              node {
                id
                title {
                  romaji
                  english
                  native
                }
                format
                status
                relations {
                  edges {
                    relationType
                    node {
                      id
                      title {
                        romaji
                        english
                        native
                      }
                      format
                      status
                      relations {
                        edges {
                          relationType
                          node {
                            id
                            title {
                              romaji
                              english
                              native
                            }
                            format
                            status
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
''';

  /// Enriches anime title with metadata from AniList GraphQL or Jikan v4.
  ///
  /// Queries AniList first using [title], falling back to [originalTitle]
  /// if provided. If AniList fails or is rate-limited, falls back to Jikan v4.
  Future<AnimeMetadata?> enrichAnime({
    required String title,
    String? originalTitle,
    int? firstAirYear,
  }) async {
    // 1. Attempt AniList GraphQL
    try {
      final anilistResult = await _queryAniList(
        search: title,
        seasonYear: firstAirYear,
      );
      if (anilistResult != null) return anilistResult;

      if (originalTitle != null &&
          originalTitle.isNotEmpty &&
          originalTitle != title) {
        final fallbackTitleResult = await _queryAniList(
          search: originalTitle,
          seasonYear: firstAirYear,
        );
        if (fallbackTitleResult != null) return fallbackTitleResult;
      }
    } on Exception catch (_) {
      // Fall through to Jikan on any AniList error
    }

    // 2. Fallback to Jikan v4 REST API
    try {
      final jikanResult = await _queryJikan(title);
      if (jikanResult != null) return jikanResult;

      if (originalTitle != null &&
          originalTitle.isNotEmpty &&
          originalTitle != title) {
        final jikanFallbackResult = await _queryJikan(originalTitle);
        if (jikanFallbackResult != null) return jikanFallbackResult;
      }
    } on Exception catch (_) {
      // Both providers exhausted
    }

    return null;
  }

  Future<AnimeMetadata?> _queryAniList({
    required String search,
    int? seasonYear,
  }) async {
    try {
      final response = await _anilistDio.post<dynamic>(
        _anilistEndpoint,
        data: {
          'query': _aniListQuery,
          'variables': {'search': search, 'seasonYear': ?seasonYear},
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) return null;

      final dataMap = data['data'];
      if (dataMap is! Map<String, dynamic>) return null;

      final media = dataMap['Media'];
      if (media is! Map<String, dynamic>) return null;

      return _parseAniListMedia(media);
    } on DioException catch (e) {
      throw AnimeApiException(
        message: 'AniList GraphQL query error: ${e.message}',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }

  AnimeMetadata _parseAniListMedia(Map<String, dynamic> media) {
    final titleMap = media['title'] as Map<String, dynamic>?;
    final romaji = titleMap?['romaji'] as String?;
    final english = titleMap?['english'] as String?;
    final native = titleMap?['native'] as String?;

    final rawStudiosMap = media['studios'];
    final rawStudios = rawStudiosMap is Map<String, dynamic>
        ? rawStudiosMap['nodes']
        : null;
    final studios = rawStudios is List
        ? rawStudios
              .whereType<Map<String, dynamic>>()
              .map((s) => s['name'] as String?)
              .whereType<String>()
              .toList()
        : <String>[];

    final rawNext = media['nextAiringEpisode'];
    final nextAiringEpisode = rawNext is Map<String, dynamic>
        ? AnimeNextAiringEpisode(
            episode: (rawNext['episode'] as num?)?.toInt() ?? 0,
            airingAtEpoch: (rawNext['airingAt'] as num?)?.toInt() ?? 0,
          )
        : null;

    final rawRelationsMap = media['relations'];
    final rawRelations = rawRelationsMap is Map<String, dynamic>
        ? rawRelationsMap['edges'] as List<dynamic>?
        : null;
    final sequels = <AnimeSequel>[];
    if (rawRelations is List) {
      for (final edge in rawRelations) {
        if (edge is Map<String, dynamic> && edge['relationType'] == 'SEQUEL') {
          final node = edge['node'];
          if (node is Map<String, dynamic>) {
            final nodeTitle = node['title'] as Map<String, dynamic>?;
            final sequelTitle =
                nodeTitle?['romaji'] as String? ??
                nodeTitle?['english'] as String? ??
                nodeTitle?['native'] as String? ??
                '';
            sequels.add(
              AnimeSequel(
                title: sequelTitle,
                anilistId: (node['id'] as num?)?.toInt(),
                format: node['format'] as String?,
                status: node['status'] as String?,
              ),
            );
          }
        }
      }
    }

    final hasActiveOrUpcomingTvSequel = _hasActiveOrUpcomingTvSequel(media);
    final hasOngoingSourceMaterial = _hasOngoingSourceMaterial(rawRelations);

    return AnimeMetadata(
      anilistId: (media['id'] as num?)?.toInt(),
      malId: (media['idMal'] as num?)?.toInt(),
      romajiTitle: romaji,
      nativeTitle: native,
      englishTitle: english,
      format: media['format'] as String?,
      status: media['status'] as String?,
      episodes: (media['episodes'] as num?)?.toInt(),
      meanScore: (media['meanScore'] as num?)?.toInt(),
      studios: studios,
      nextAiringEpisode: nextAiringEpisode,
      sequels: sequels,
      hasActiveOrUpcomingTvSequel: hasActiveOrUpcomingTvSequel,
      hasOngoingSourceMaterial: hasOngoingSourceMaterial,
    );
  }

  bool _hasActiveOrUpcomingTvSequel(Map<String, dynamic> rootMedia) {
    final visited = <int>{};
    final rootId = (rootMedia['id'] as num?)?.toInt();
    if (rootId != null) visited.add(rootId);

    bool walk(Map<String, dynamic> current) {
      final relationsMap = current['relations'];
      final edges = relationsMap is Map<String, dynamic>
          ? relationsMap['edges']
          : null;
      if (edges is! List) return false;

      for (final edge in edges) {
        if (edge is Map<String, dynamic> && edge['relationType'] == 'SEQUEL') {
          final node = edge['node'];
          if (node is Map<String, dynamic>) {
            final nodeId = (node['id'] as num?)?.toInt();
            if (nodeId != null && visited.contains(nodeId)) {
              continue;
            }
            if (nodeId != null) {
              visited.add(nodeId);
            }

            final format = node['format'] as String?;
            final status = node['status'] as String?;
            final isTvOrOna =
                format == null || format == 'TV' || format == 'ONA';
            final isActiveOrUpcoming =
                status == 'RELEASING' || status == 'NOT_YET_RELEASED';

            if (isTvOrOna && isActiveOrUpcoming) {
              return true;
            }

            if (walk(node)) {
              return true;
            }
          }
        }
      }
      return false;
    }

    return walk(rootMedia);
  }

  bool _hasOngoingSourceMaterial(List<dynamic>? rawRelations) {
    if (rawRelations == null) return false;
    for (final edge in rawRelations) {
      if (edge is Map<String, dynamic> &&
          edge['relationType'] == 'ADAPTATION') {
        final node = edge['node'];
        if (node is Map<String, dynamic>) {
          final format = node['format'] as String?;
          final status = node['status'] as String?;
          final isSource =
              format == 'MANGA' || format == 'NOVEL' || format == null;
          if (isSource && status == 'RELEASING') {
            return true;
          }
        }
      }
    }
    return false;
  }

  Future<AnimeMetadata?> _queryJikan(String search) async {
    try {
      final response = await _jikanDio.get<dynamic>(
        '$_jikanEndpoint/anime',
        queryParameters: {'q': search, 'limit': 1},
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) return null;

      final results = data['data'];
      if (results is! List || results.isEmpty) return null;

      final first = results.first;
      if (first is! Map<String, dynamic>) return null;

      return _parseJikanMedia(first);
    } on DioException catch (e) {
      throw AnimeApiException(
        message: 'Jikan v4 query error: ${e.message}',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }

  AnimeMetadata _parseJikanMedia(Map<String, dynamic> item) {
    final rawStudios = item['studios'];
    final studios = rawStudios is List
        ? rawStudios
              .whereType<Map<String, dynamic>>()
              .map((s) => s['name'] as String?)
              .whereType<String>()
              .toList()
        : <String>[];

    final score = (item['score'] as num?)?.toDouble();
    final meanScore = score != null ? (score * 10).round() : null;

    return AnimeMetadata(
      malId: (item['mal_id'] as num?)?.toInt(),
      romajiTitle: item['title'] as String?,
      englishTitle: item['title_english'] as String?,
      nativeTitle: item['title_japanese'] as String?,
      format: item['type'] as String?,
      status: item['status'] as String?,
      episodes: (item['episodes'] as num?)?.toInt(),
      meanScore: meanScore,
      studios: studios,
    );
  }
}

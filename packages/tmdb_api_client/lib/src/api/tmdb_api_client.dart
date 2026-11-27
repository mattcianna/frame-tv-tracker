import 'package:dio/dio.dart';
import 'package:tmdb_api_client/src/exceptions/tmdb_api_exception.dart';
import 'package:tmdb_api_client/src/interceptors/tmdb_auth_interceptor.dart';
import 'package:tmdb_api_client/src/interceptors/tmdb_rate_limit_interceptor.dart';
import 'package:tmdb_api_client/src/models/tmdb_episode_group.dart';
import 'package:tmdb_api_client/src/models/tmdb_paginated_shows.dart';
import 'package:tmdb_api_client/src/models/tmdb_season_detail.dart';
import 'package:tmdb_api_client/src/models/tmdb_show_detail.dart';

/// Pure-Dart client for the TMDB (The Movie Database) v3/v4 REST API.
class TmdbApiClient {
  /// Creates a [TmdbApiClient].
  ///
  /// Provide [readAccessToken] for bearer authentication.
  /// Pass an optional custom [dio] instance for testing or customization.
  new({String readAccessToken = '', String baseUrl = defaultBaseUrl, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ),
          ) {
    if (dio == null) {
      _dio.interceptors.addAll([
        TmdbAuthInterceptor(readAccessToken: readAccessToken),
        TmdbRateLimitInterceptor(),
      ]);
    }
  }

  /// Default TMDB v3 API base URL.
  static const String defaultBaseUrl = 'https://api.themoviedb.org/3';

  final Dio _dio;

  /// Searches TV shows matching [query].
  Future<TmdbPaginatedShows> searchTv(
    String query, {
    int page = 1,
    String? language,
  }) {
    return _get<TmdbPaginatedShows>(
      '/search/tv',
      queryParameters: {'query': query, 'page': page, 'language': ?language},
      parser: TmdbPaginatedShows.fromJson,
    );
  }

  /// Gets trending TV shows for [timeWindow] ('day' or 'week').
  Future<TmdbPaginatedShows> getTrendingTv({
    String timeWindow = 'day',
    int page = 1,
    String? language,
  }) {
    return _get<TmdbPaginatedShows>(
      '/trending/tv/$timeWindow',
      queryParameters: {'page': page, 'language': ?language},
      parser: TmdbPaginatedShows.fromJson,
    );
  }

  /// Gets popular TV shows.
  Future<TmdbPaginatedShows> getPopularTv({int page = 1, String? language}) {
    return _get<TmdbPaginatedShows>(
      '/tv/popular',
      queryParameters: {'page': page, 'language': ?language},
      parser: TmdbPaginatedShows.fromJson,
    );
  }

  /// Gets TV shows that are currently on the air.
  Future<TmdbPaginatedShows> getOnTheAirTv({int page = 1, String? language}) {
    return _get<TmdbPaginatedShows>(
      '/tv/on_the_air',
      queryParameters: {'page': page, 'language': ?language},
      parser: TmdbPaginatedShows.fromJson,
    );
  }

  /// Discovers Japanese animation (anime) TV series.
  Future<TmdbPaginatedShows> discoverAnime({
    int page = 1,
    String? language,
    String? sortBy,
  }) {
    return discoverTv(
      page: page,
      language: language,
      withGenres: '16',
      withOriginCountry: 'JP',
      sortBy: sortBy ?? 'popularity.desc',
    );
  }

  /// Discovers TV shows filtered by parameters.
  Future<TmdbPaginatedShows> discoverTv({
    int page = 1,
    String? language,
    String? withGenres,
    String? withOriginCountry,
    String? sortBy,
  }) {
    return _get<TmdbPaginatedShows>(
      '/discover/tv',
      queryParameters: {
        'page': page,
        'language': ?language,
        'with_genres': ?withGenres,
        'with_origin_country': ?withOriginCountry,
        'sort_by': ?sortBy,
      },
      parser: TmdbPaginatedShows.fromJson,
    );
  }

  /// Gets comprehensive TV show details including external IDs,
  /// watch providers, videos, content ratings, and episode groups.
  Future<TmdbShowDetail> getTvDetails(
    int seriesId, {
    String? language,
    String? includeImageLanguage,
  }) {
    return _get<TmdbShowDetail>(
      '/tv/$seriesId',
      queryParameters: {
        'append_to_response': 'external_ids,watch/providers,videos,content_ratings,episode_groups',
        'language': ?language,
        'include_image_language': ?includeImageLanguage,
      },
      parser: TmdbShowDetail.fromJson,
    );
  }

  /// Gets an alternative TMDB episode group ordering (e.g. TV seasons split
  /// for continuous-numbered anime).
  Future<TmdbEpisodeGroupDetail> getEpisodeGroupDetails(
    String groupId, {
    String? language,
  }) {
    return _get<TmdbEpisodeGroupDetail>(
      '/tv/episode_group/$groupId',
      queryParameters: {'language': ?language},
      parser: TmdbEpisodeGroupDetail.fromJson,
    );
  }

  /// Gets detailed episode information for a specific TV season.
  Future<TmdbSeasonDetail> getSeasonDetails(
    int seriesId,
    int seasonNumber, {
    String? language,
  }) {
    return _get<TmdbSeasonDetail>(
      '/tv/$seriesId/season/$seasonNumber',
      queryParameters: {'language': ?language},
      parser: TmdbSeasonDetail.fromJson,
    );
  }

  Future<T> _get<T>(
    String path, {
    required T Function(Map<String, dynamic> json) parser,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw TmdbApiException(
          message: 'Invalid response format from TMDB API at $path',
          statusCode: response.statusCode,
        );
      }

      return parser(data);
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      throw TmdbApiException(
        message: message,
        statusCode: e.response?.statusCode,
        error: e,
      );
    } catch (e) {
      if (e is TmdbApiException) rethrow;
      throw TmdbApiException(
        message: 'Failed to process TMDB request to $path: $e',
        error: e,
      );
    }
  }

  String _extractErrorMessage(DioException error) {
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      final statusMessage = responseData['status_message'];
      if (statusMessage is String && statusMessage.isNotEmpty) {
        return statusMessage;
      }
    }
    return error.message ?? 'Unknown TMDB API network error';
  }
}

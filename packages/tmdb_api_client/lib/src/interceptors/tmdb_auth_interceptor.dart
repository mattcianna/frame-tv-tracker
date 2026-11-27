import 'package:dio/dio.dart';

/// Interceptor that attaches the Bearer token to the Authorization header
/// for all requests made to TMDB API.
class TmdbAuthInterceptor extends Interceptor {
  /// Creates a [TmdbAuthInterceptor] with the provided [readAccessToken].
  const new({required this.readAccessToken});

  /// TMDB v3/v4 Bearer read access token.
  final String readAccessToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (readAccessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $readAccessToken';
    }
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }
}

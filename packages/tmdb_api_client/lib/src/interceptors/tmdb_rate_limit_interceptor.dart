import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

/// Function signature for delaying execution by a given [Duration].
typedef DelayFunction = Future<void> Function(Duration duration);

/// Function signature for providing the current [DateTime].
typedef ClockFunction = DateTime Function();

/// Token-bucket Dio interceptor that throttles outgoing TMDB
/// requests to <= 35 requests per 10 seconds (~3.5 req/s) and transparently
/// handles HTTP 429 responses using bounded retries and Retry-After parsing.
class TmdbRateLimitInterceptor extends QueuedInterceptor {
  /// Creates a [TmdbRateLimitInterceptor].
  ///
  /// [maxBurst] specifies maximum token capacity (default 35).
  /// [windowDuration] specifies the period for tokens refill (default 10s).
  /// [maxRetries] specifies the maximum 429 retry attempts (default 3).
  new({
    this.maxBurst = 35,
    this.windowDuration = const Duration(seconds: 10),
    this.maxRetries = 3,
    this.retryClient,
    DelayFunction? delayFn,
    ClockFunction? nowFn,
    Random? random,
  }) : _tokenIntervalUs = windowDuration.inMicroseconds ~/ maxBurst,
       _delayFn = delayFn ?? Future<void>.delayed,
       _nowFn = nowFn ?? DateTime.now,
       _random = random ?? Random() {
    _availableTokens = maxBurst.toDouble();
    _lastRefill = _nowFn();
  }

  /// Maximum burst capacity in tokens (<= 35).
  final int maxBurst;

  /// Duration window for maxBurst tokens (10 seconds).
  final Duration windowDuration;

  /// Maximum retry attempts for HTTP 429 Too Many Requests responses.
  final int maxRetries;

  final int _tokenIntervalUs;

  /// Optional client used to execute 429 retry requests.
  final Dio? retryClient;
  final DelayFunction _delayFn;
  final ClockFunction _nowFn;
  final Random _random;

  late double _availableTokens;
  late DateTime _lastRefill;

  void _refillTokens() {
    final now = _nowFn();
    final elapsedUs = now.difference(_lastRefill).inMicroseconds;
    if (elapsedUs <= 0) return;

    final tokensToAdd = elapsedUs / _tokenIntervalUs;
    if (tokensToAdd > 0) {
      _availableTokens = min(
        maxBurst.toDouble(),
        _availableTokens + tokensToAdd,
      );
      _lastRefill = now;
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    while (true) {
      _refillTokens();
      if (_availableTokens >= 1.0) {
        _availableTokens -= 1.0;
        return handler.next(options);
      }

      final waitUs = max(1000, _tokenIntervalUs);
      await _delayFn(Duration(microseconds: waitUs));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 429) {
      final currentRetries =
          (err.requestOptions.extra['_retryCount'] as int?) ?? 0;

      if (currentRetries < maxRetries) {
        final retryDelay = _resolveRetryDelay(err.response, currentRetries);
        await _delayFn(retryDelay);

        final client = retryClient ?? Dio();
        final options = err.requestOptions;
        options.extra['_retryCount'] = currentRetries + 1;

        try {
          final response = await client.request<dynamic>(
            options.path,
            data: options.data,
            queryParameters: options.queryParameters,
            options: Options(
              method: options.method,
              headers: options.headers,
              extra: options.extra,
              responseType: options.responseType,
              contentType: options.contentType,
            ),
          );
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      }
    }

    return handler.next(err);
  }

  Duration _resolveRetryDelay(Response<dynamic>? response, int attempt) {
    final retryAfterHeader = response?.headers.value('retry-after');
    if (retryAfterHeader != null) {
      final seconds = int.tryParse(retryAfterHeader);
      if (seconds != null && seconds > 0) {
        return Duration(seconds: seconds);
      }
    }

    // Exponential backoff: base 500ms * 2^attempt + jitter
    final baseMs = 500 * (1 << attempt);
    final jitterMs = _random.nextInt(250);
    return Duration(milliseconds: baseMs + jitterMs);
  }
}

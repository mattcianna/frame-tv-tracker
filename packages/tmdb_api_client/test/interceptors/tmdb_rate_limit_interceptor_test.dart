import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

class MockDio extends Mock implements Dio;

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler;

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler;

class FakeRequestOptions extends Fake implements RequestOptions;

class FakeResponse extends Fake implements Response<dynamic>;

class FakeDioException extends Fake implements DioException;

void main() {
  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
    registerFallbackValue(FakeResponse());
    registerFallbackValue(FakeDioException());
  });

  group('TmdbRateLimitInterceptor', () {
    test('allows requests immediately when tokens are available', () async {
      final interceptor = TmdbRateLimitInterceptor(
        maxBurst: 5,
        windowDuration: const Duration(seconds: 1),
      );

      final options = RequestOptions(path: '/test');
      final handler = MockRequestInterceptorHandler();
      when(() => handler.next(any())).thenReturn(null);

      await interceptor.onRequest(options, handler);

      verify(() => handler.next(options)).called(1);
    });

    test(
      'throttles when tokens are exhausted and delays until refill',
      () async {
        var simulatedTime = DateTime(2026);
        var delayedDuration = Duration.zero;

        final interceptor = TmdbRateLimitInterceptor(
          maxBurst: 1,
          windowDuration: const Duration(seconds: 1),
          nowFn: () => simulatedTime,
          delayFn: (d) async {
            delayedDuration += d;
            simulatedTime = simulatedTime.add(d);
          },
        );

        final handler1 = MockRequestInterceptorHandler();
        when(() => handler1.next(any())).thenReturn(null);

        // First request consumes the single token
        await interceptor.onRequest(RequestOptions(path: '/1'), handler1);

        // Second request must delay to refill
        final handler2 = MockRequestInterceptorHandler();
        when(() => handler2.next(any())).thenReturn(null);

        await interceptor.onRequest(RequestOptions(path: '/2'), handler2);

        verify(() => handler2.next(any())).called(1);
        expect(delayedDuration.inMilliseconds, greaterThanOrEqualTo(1000));
      },
    );

    test('retries on HTTP 429 using Retry-After header', () async {
      final mockRetryClient = MockDio();
      var delayedDuration = Duration.zero;

      final interceptor = TmdbRateLimitInterceptor(
        maxRetries: 2,
        retryClient: mockRetryClient,
        delayFn: (d) async {
          delayedDuration += d;
        },
      );

      final requestOptions = RequestOptions(path: '/test-retry');
      final response429 = Response<dynamic>(
        requestOptions: requestOptions,
        statusCode: 429,
        headers: Headers.fromMap({
          'retry-after': ['3'],
        }),
      );

      final dioError = DioException(
        requestOptions: requestOptions,
        response: response429,
      );

      final successResponse = Response<dynamic>(
        requestOptions: requestOptions,
        statusCode: 200,
        data: {'success': true},
      );

      when(
        () => mockRetryClient.request<dynamic>(
          any(),
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => successResponse);

      final handler = MockErrorInterceptorHandler();
      when(() => handler.resolve(any())).thenReturn(null);

      await interceptor.onError(dioError, handler);

      final captured = verify(() => handler.resolve(captureAny())).captured;
      expect(captured.length, equals(1));
      final resolvedResponse = captured.first as Response<dynamic>;
      expect(resolvedResponse.statusCode, equals(200));
      expect(delayedDuration, equals(const Duration(seconds: 3)));
    });

    test('propagates error when max retries exceeded', () async {
      final interceptor = TmdbRateLimitInterceptor(
        maxRetries: 1,
        delayFn: (_) async {},
      );

      final requestOptions = RequestOptions(
        path: '/test-max',
        extra: {'_retryCount': 1},
      );
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 429,
        ),
      );

      final handler = MockErrorInterceptorHandler();
      when(() => handler.next(any())).thenReturn(null);

      await interceptor.onError(dioError, handler);

      verify(() => handler.next(dioError)).called(1);
    });
  });
}

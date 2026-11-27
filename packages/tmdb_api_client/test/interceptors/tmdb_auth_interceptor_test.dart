import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler;

class FakeRequestOptions extends Fake implements RequestOptions;

void main() {
  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
  });

  group('TmdbAuthInterceptor', () {
    test('adds Bearer token and Accept header when token is provided', () {
      const interceptor = TmdbAuthInterceptor(readAccessToken: 'test-token');
      final options = RequestOptions(path: '/test');
      final handler = MockRequestInterceptorHandler();
      when(() => handler.next(any())).thenReturn(null);

      interceptor.onRequest(options, handler);

      verify(() => handler.next(options)).called(1);
      expect(options.headers['Authorization'], equals('Bearer test-token'));
      expect(options.headers['Accept'], equals('application/json'));
    });

    test('does not add Authorization header when token is empty', () {
      const interceptor = TmdbAuthInterceptor(readAccessToken: '');
      final options = RequestOptions(path: '/test');
      final handler = MockRequestInterceptorHandler();
      when(() => handler.next(any())).thenReturn(null);

      interceptor.onRequest(options, handler);

      verify(() => handler.next(options)).called(1);
      expect(options.headers.containsKey('Authorization'), isFalse);
      expect(options.headers['Accept'], equals('application/json'));
    });
  });
}

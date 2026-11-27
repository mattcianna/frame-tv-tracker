import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';

void main() {
  group('ShowsRepositoryException', () {
    test('ShowsNotFoundException has statusCode 404 and props', () {
      const exception = ShowsNotFoundException('Not found');
      expect(exception.statusCode, 404);
      expect(exception.message, 'Not found');
      expect(exception.props, ['Not found', null, 404]);
      expect(exception.toString(), contains('ShowsNotFoundException'));
    });

    test('ShowsNetworkException holds cause and statusCode', () {
      final cause = Exception('Socket error');
      final exception = ShowsNetworkException(
        'Connection failed',
        cause: cause,
      );
      expect(exception.message, 'Connection failed');
      expect(exception.cause, cause);
      expect(exception.props, ['Connection failed', cause, null]);
    });

    test('ShowsRateLimitException holds retryAfterHeader', () {
      const exception = ShowsRateLimitException(
        'Rate limit exceeded',
        retryAfterHeader: '30',
      );
      expect(exception.statusCode, 429);
      expect(exception.retryAfterHeader, '30');
      expect(exception.props, ['Rate limit exceeded', null, 429, '30']);
    });

    test('ShowsValidationException has statusCode 400', () {
      const exception = ShowsValidationException('Invalid id');
      expect(exception.statusCode, 400);
      expect(exception.message, 'Invalid id');
    });

    test('ShowsServerException has statusCode 500', () {
      const exception = ShowsServerException('Internal error');
      expect(exception.statusCode, 500);
    });

    test('ShowsParseException holds message and cause', () {
      const exception = ShowsParseException('Malformed json');
      expect(exception.message, 'Malformed json');
    });

    test('ShowsUnknownException holds message and cause', () {
      const exception = ShowsUnknownException('Unknown error');
      expect(exception.message, 'Unknown error');
    });
  });
}

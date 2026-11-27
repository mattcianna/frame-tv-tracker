import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('TmdbImageResolver', () {
    test('resolves posterUrl with default and custom sizes', () {
      expect(
        TmdbImageResolver.posterUrl('/poster.jpg'),
        equals('https://image.tmdb.org/t/p/w500/poster.jpg'),
      );
      expect(
        TmdbImageResolver.posterUrl('poster.jpg', size: TmdbPosterSize.w185),
        equals('https://image.tmdb.org/t/p/w185/poster.jpg'),
      );
      expect(TmdbImageResolver.posterUrl(null), isNull);
      expect(TmdbImageResolver.posterUrl('   '), isNull);
    });

    test('resolves backdropUrl with default and custom sizes', () {
      expect(
        TmdbImageResolver.backdropUrl('/backdrop.jpg'),
        equals('https://image.tmdb.org/t/p/w780/backdrop.jpg'),
      );
      expect(
        TmdbImageResolver.backdropUrl(
          '/backdrop.jpg',
          size: TmdbBackdropSize.w1280,
        ),
        equals('https://image.tmdb.org/t/p/w1280/backdrop.jpg'),
      );
      expect(TmdbImageResolver.backdropUrl(null), isNull);
    });

    test('resolves stillUrl with default and custom sizes', () {
      expect(
        TmdbImageResolver.stillUrl('/still.jpg'),
        equals('https://image.tmdb.org/t/p/w300/still.jpg'),
      );
      expect(
        TmdbImageResolver.stillUrl('/still.jpg', size: TmdbStillSize.original),
        equals('https://image.tmdb.org/t/p/original/still.jpg'),
      );
      expect(TmdbImageResolver.stillUrl(''), isNull);
    });

    test('resolves logoUrl with default and custom sizes', () {
      expect(
        TmdbImageResolver.logoUrl('/logo.png'),
        equals('https://image.tmdb.org/t/p/w300/logo.png'),
      );
      expect(
        TmdbImageResolver.logoUrl('/logo.png', size: TmdbLogoSize.w45),
        equals('https://image.tmdb.org/t/p/w45/logo.png'),
      );
    });

    test('resolves originalUrl', () {
      expect(
        TmdbImageResolver.originalUrl('/raw.png'),
        equals('https://image.tmdb.org/t/p/original/raw.png'),
      );
      expect(TmdbImageResolver.originalUrl(null), isNull);
    });
  });
}

import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('ShowsPage', () {
    const paginated = TmdbPaginatedShows(
      page: 1,
      totalPages: 5,
      totalResults: 100,
      results: [
        TmdbShowSummary(id: 1, name: 'Show 1'),
        TmdbShowSummary(id: 2, name: 'Show 2'),
      ],
    );

    test('fromTmdb correctly maps page results', () {
      final page = ShowsPage.fromTmdb(paginated);
      expect(page.page, 1);
      expect(page.totalPages, 5);
      expect(page.totalResults, 100);
      expect(page.shows.length, 2);
      expect(page.shows[0].title, 'Show 1');
      expect(page.hasNextPage, isTrue);
    });

    test('toJson and fromJson serialize and deserialize symmetrically', () {
      final original = ShowsPage.fromTmdb(paginated);
      final json = original.toJson();
      final deserialized = ShowsPage.fromJson(json);

      expect(deserialized, equals(original));
      expect(deserialized.hasNextPage, isTrue);
    });

    test('supports value equality', () {
      final a = ShowsPage.fromTmdb(paginated);
      final b = ShowsPage.fromTmdb(paginated);
      expect(a, equals(b));
      expect(a.props, equals(b.props));
    });
  });
}

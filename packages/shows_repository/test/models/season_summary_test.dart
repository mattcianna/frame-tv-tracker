import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('SeasonSummary', () {
    const tmdbSeasonSummary = TmdbSeasonSummary(
      id: 201,
      seasonNumber: 1,
      name: 'Season 1',
      episodeCount: 10,
      airDate: '2020-01-01',
      posterPath: '/season1.jpg',
      overview: 'First season overview',
      voteAverage: 8.2,
    );

    test('fromTmdb correctly maps fields', () {
      final summary = SeasonSummary.fromTmdb(tmdbSeasonSummary);
      expect(summary.id, 201);
      expect(summary.seasonNumber, 1);
      expect(summary.name, 'Season 1');
      expect(summary.episodeCount, 10);
      expect(summary.airDate, '2020-01-01');
      expect(summary.posterPath, '/season1.jpg');
      expect(summary.overview, 'First season overview');
      expect(summary.voteAverage, 8.2);
    });

    test('toJson and fromJson serialize and deserialize symmetrically', () {
      final original = SeasonSummary.fromTmdb(tmdbSeasonSummary);
      final json = original.toJson();
      final deserialized = SeasonSummary.fromJson(json);
      expect(deserialized, equals(original));
    });

    test('supports value equality', () {
      final a = SeasonSummary.fromTmdb(tmdbSeasonSummary);
      final b = SeasonSummary.fromTmdb(tmdbSeasonSummary);
      expect(a, equals(b));
      expect(a.props, equals(b.props));
    });
  });
}

import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('SeasonDetail', () {
    const tmdbSeasonDetail = TmdbSeasonDetail(
      id: 301,
      seasonNumber: 1,
      name: 'Season 1',
      overview: 'Full season overview',
      airDate: '2021-04-01',
      posterPath: '/season_poster.jpg',
      voteAverage: 8.7,
      episodes: [
        TmdbEpisode(
          id: 12,
          episodeNumber: 2,
          seasonNumber: 1,
          name: 'Episode 2',
        ),
        TmdbEpisode(
          id: 11,
          episodeNumber: 1,
          seasonNumber: 1,
          name: 'Episode 1',
        ),
        TmdbEpisode(
          id: 20,
          episodeNumber: 10,
          seasonNumber: 1,
          name: 'Episode 10',
        ),
      ],
    );

    test('fromTmdb maps fields and sorts episodes naturally', () {
      final detail = SeasonDetail.fromTmdb('100', tmdbSeasonDetail);
      expect(detail.id, 301);
      expect(detail.seriesId, '100');
      expect(detail.seasonNumber, 1);
      expect(detail.name, 'Season 1');
      expect(detail.overview, 'Full season overview');
      expect(detail.airDate, '2021-04-01');
      expect(detail.posterPath, '/season_poster.jpg');
      expect(detail.voteAverage, 8.7);
      expect(detail.episodes.length, 3);
      // Natural sort: S1E1, S1E2, S1E10
      expect(detail.episodes[0].episodeKey, 'S1E1');
      expect(detail.episodes[1].episodeKey, 'S1E2');
      expect(detail.episodes[2].episodeKey, 'S1E10');
    });

    test('toJson and fromJson serialize and deserialize symmetrically', () {
      final original = SeasonDetail.fromTmdb('100', tmdbSeasonDetail);
      final json = original.toJson();
      final deserialized = SeasonDetail.fromJson(json);
      expect(deserialized, equals(original));
      expect(deserialized.episodes[0].episodeKey, 'S1E1');
      expect(deserialized.episodes[2].episodeKey, 'S1E10');
    });

    test('supports value equality', () {
      final a = SeasonDetail.fromTmdb('100', tmdbSeasonDetail);
      final b = SeasonDetail.fromTmdb('100', tmdbSeasonDetail);
      expect(a, equals(b));
      expect(a.props, equals(b.props));
    });
  });
}

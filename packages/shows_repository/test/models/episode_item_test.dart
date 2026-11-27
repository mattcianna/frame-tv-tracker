import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('EpisodeItem', () {
    const tmdbEpisode = TmdbEpisode(
      id: 101,
      episodeNumber: 1,
      seasonNumber: 2,
      name: 'Pilot 2',
      overview: 'Episode overview',
      airDate: '2023-01-01',
      stillPath: '/still.jpg',
      runtime: 45,
      voteAverage: 8.5,
      voteCount: 120,
      episodeType: 'standard',
    );

    test('fromTmdb correctly maps all fields and formats episodeKey', () {
      final item = EpisodeItem.fromTmdb('1396', tmdbEpisode);
      expect(item.seriesId, '1396');
      expect(item.id, 101);
      expect(item.seasonNumber, 2);
      expect(item.episodeNumber, 1);
      expect(item.name, 'Pilot 2');
      expect(item.overview, 'Episode overview');
      expect(item.airDate, '2023-01-01');
      expect(item.stillPath, '/still.jpg');
      expect(item.runtimeMinutes, 45);
      expect(item.voteAverage, 8.5);
      expect(item.voteCount, 120);
      expect(item.episodeType, 'standard');
      expect(item.episodeKey, 'S2E1');
    });

    test('isAired and isUpcoming determine broadcast status accurately', () {
      final ref = DateTime.utc(2025, 6, 15);

      final past = EpisodeItem.fromTmdb(
        '1',
        const TmdbEpisode(
          episodeNumber: 1,
          seasonNumber: 1,
          name: 'Past',
          airDate: '2025-06-14',
        ),
      );
      expect(past.isAired(referenceDate: ref), isTrue);
      expect(past.isUpcoming, isFalse);

      final sameDay = EpisodeItem.fromTmdb(
        '1',
        const TmdbEpisode(
          episodeNumber: 2,
          seasonNumber: 1,
          name: 'Same day',
          airDate: '2025-06-15',
        ),
      );
      expect(sameDay.isAired(referenceDate: ref), isTrue);

      final future = EpisodeItem.fromTmdb(
        '1',
        const TmdbEpisode(
          episodeNumber: 3,
          seasonNumber: 1,
          name: 'Future',
          airDate: '2025-06-16',
        ),
      );
      expect(future.isAired(referenceDate: ref), isFalse);

      final missing = EpisodeItem.fromTmdb(
        '1',
        const TmdbEpisode(episodeNumber: 4, seasonNumber: 1, name: 'TBD'),
      );
      expect(missing.isAired(referenceDate: ref), isFalse);
      expect(
        missing.isAired(referenceDate: ref, treatAsAiredIfMissingDate: true),
        isTrue,
      );
      expect(missing.isUpcoming, isFalse);

      expect(past.isAiredNow, isTrue);
    });

    test('toJson and fromJson serialize and deserialize symmetrically', () {
      final original = EpisodeItem.fromTmdb('1396', tmdbEpisode);
      final json = original.toJson();
      final deserialized = EpisodeItem.fromJson(json);
      expect(deserialized, equals(original));
      expect(deserialized.episodeKey, 'S2E1');
    });

    test('supports value equality', () {
      final a = EpisodeItem.fromTmdb('1396', tmdbEpisode);
      final b = EpisodeItem.fromTmdb('1396', tmdbEpisode);
      expect(a, equals(b));
      expect(a.props, equals(b.props));
    });
  });
}

import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('ShowSummary', () {
    const animeSummary = TmdbShowSummary(
      id: 85937,
      name: 'Demon Slayer: Kimetsu no Yaiba',
      originalName: '鬼滅の刃',
      overview: 'It is the Taisho Period in Japan.',
      posterPath: '/demon_slayer.jpg',
      backdropPath: '/demon_slayer_bg.jpg',
      firstAirDate: '2019-04-06',
      genreIds: [16, 10759, 10765],
      originCountry: ['JP'],
      originalLanguage: 'ja',
      popularity: 150.5,
      voteAverage: 8.7,
      voteCount: 6000,
      status: 'Returning Series',
    );

    const nonAnimeSummary = TmdbShowSummary(
      id: 1396,
      name: 'Breaking Bad',
      originalName: 'Breaking Bad',
      overview: 'A chemistry teacher diagnosed with terminal lung cancer.',
      posterPath: '/bb.jpg',
      firstAirDate: '2008-01-20',
      genreIds: [18, 80],
      originCountry: ['US'],
      originalLanguage: 'en',
      status: 'Ended',
    );

    test('fromTmdb correctly identifies anime via canonical contract', () {
      final anime = ShowSummary.fromTmdb(animeSummary);
      expect(anime.isAnime, isTrue);
      expect(anime.seriesId, '85937');
      expect(anime.title, 'Demon Slayer: Kimetsu no Yaiba');
      expect(anime.originalTitle, '鬼滅の刃');
      expect(anime.status, 'Returning Series');

      final regular = ShowSummary.fromTmdb(nonAnimeSummary);
      expect(regular.isAnime, isFalse);
      expect(regular.seriesId, '1396');
      expect(regular.status, 'Ended');
    });

    test('isConcluded and isOngoing reflect production status', () {
      const ended = ShowSummary(id: 1, title: 'Ended Show', status: 'Ended');
      expect(ended.isConcluded, isTrue);
      expect(ended.isOngoing, isFalse);

      const canceled = ShowSummary(
        id: 2,
        title: 'Canceled Show',
        status: 'Canceled',
      );
      expect(canceled.isConcluded, isTrue);
      expect(canceled.isOngoing, isFalse);

      const returning = ShowSummary(
        id: 3,
        title: 'Returning',
        status: 'Returning Series',
      );
      expect(returning.isConcluded, isFalse);
      expect(returning.isOngoing, isTrue);

      const inProd = ShowSummary(
        id: 4,
        title: 'In Prod',
        status: 'In Production',
      );
      expect(inProd.isOngoing, isTrue);

      const planned = ShowSummary(id: 5, title: 'Planned', status: 'Planned');
      expect(planned.isOngoing, isTrue);

      const pilot = ShowSummary(id: 6, title: 'Pilot', status: 'Pilot');
      expect(pilot.isOngoing, isTrue);

      const unknown = ShowSummary(id: 7, title: 'Unknown', status: 'Other');
      expect(unknown.isConcluded, isFalse);
      expect(unknown.isOngoing, isFalse);
      expect(unknown.isUnclear, isFalse);

      const unclear = ShowSummary(id: 8, title: 'Unclear', status: 'Unclear');
      expect(unclear.isUnclear, isTrue);
      expect(unclear.isConcluded, isFalse);
      expect(unclear.isOngoing, isFalse);
    });

    test('copyWith updates specified fields', () {
      final original = ShowSummary.fromTmdb(nonAnimeSummary);
      final updated = original.copyWith(status: 'Returning Series');
      expect(updated.status, 'Returning Series');
      expect(updated.title, original.title);
      expect(updated.id, original.id);
    });

    test('toJson and fromJson serialize and deserialize symmetrically', () {
      final original = ShowSummary.fromTmdb(animeSummary);
      final json = original.toJson();
      final deserialized = ShowSummary.fromJson(json);
      expect(deserialized, equals(original));
      expect(deserialized.isAnime, isTrue);
      expect(deserialized.status, 'Returning Series');
    });

    test('supports value equality', () {
      final a = ShowSummary.fromTmdb(animeSummary);
      final b = ShowSummary.fromTmdb(animeSummary);
      expect(a, equals(b));
      expect(a.props, equals(b.props));
    });
  });
}

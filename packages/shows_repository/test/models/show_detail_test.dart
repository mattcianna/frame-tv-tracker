import 'package:shows_repository/shows_repository.dart';
import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('ShowDetail', () {
    const tmdbShow = TmdbShowDetail(
      id: 85937,
      name: 'Demon Slayer',
      originalName: '鬼滅の刃',
      overview: 'Demon Slayer overview',
      posterPath: '/ds_poster.jpg',
      backdropPath: '/ds_backdrop.jpg',
      firstAirDate: '2019-04-06',
      lastAirDate: '2023-06-18',
      status: 'Returning Series',
      tagline: 'Set your heart ablaze',
      genres: [
        TmdbGenre(id: 16, name: 'Animation'),
        TmdbGenre(id: 10759, name: 'Action & Adventure'),
      ],
      originCountry: ['JP'],
      originalLanguage: 'ja',
      numberOfEpisodes: 55,
      numberOfSeasons: 4,
      seasons: [
        TmdbSeasonSummary(
          id: 1001,
          seasonNumber: 1,
          name: 'Tanjiro Kamado, Unwavering Resolve Arc',
          episodeCount: 26,
        ),
      ],
      lastEpisodeToAir: TmdbEpisode(
        id: 999,
        episodeNumber: 11,
        seasonNumber: 3,
        name: 'A Connected Bond: Daybreak and First Light',
      ),
      watchProvidersByCountry: {
        'US': TmdbCountryWatchProviders(
          flatrate: [
            TmdbWatchProvider(
              providerId: 283,
              providerName: 'Crunchyroll',
              logoPath: '/cr.png',
            ),
          ],
        ),
        'IT': TmdbCountryWatchProviders(
          flatrate: [
            TmdbWatchProvider(
              providerId: 119,
              providerName: 'Prime Video',
              logoPath: '/prime.png',
            ),
          ],
        ),
      },
      videos: [
        TmdbVideo(
          id: 'v1',
          key: 'dQw4w9WgXcQ',
          name: 'Official Trailer',
          site: 'YouTube',
          type: 'Trailer',
          official: true,
        ),
      ],
      voteAverage: 8.7,
      voteCount: 5900,
    );

    const animeMetadata = AnimeMetadata(
      anilistId: 101922,
      malId: 38000,
      romajiTitle: 'Kimetsu no Yaiba',
      nativeTitle: '鬼滅の刃',
      format: 'TV',
      meanScore: 85,
      studios: ['ufotable'],
      nextAiringEpisode: AnimeNextAiringEpisode(
        episode: 12,
        airingAtEpoch: 1720000000,
      ),
      sequels: [
        AnimeSequel(
          anilistId: 112151,
          title: 'Demon Slayer: Mugen Train Arc',
          format: 'TV',
        ),
      ],
    );

    test('fromTmdb merges TMDB detail and AniList enrichments', () {
      final detail = ShowDetail.fromTmdb(
        tmdbShow,
        watchRegion: 'US',
        animeMetadata: animeMetadata,
      );

      expect(detail.id, 85937);
      expect(detail.seriesId, '85937');
      expect(detail.title, 'Demon Slayer');
      expect(detail.isAnime, isTrue);
      expect(detail.watchRegion, 'US');
      expect(detail.watchProviders?.flatrate.first.providerName, 'Crunchyroll');
      expect(detail.youtubeTrailerKeys, ['dQw4w9WgXcQ']);
      expect(detail.lastEpisodeToAir?.episodeKey, 'S3E11');
      expect(detail.isOngoing, isTrue);
      expect(detail.isConcluded, isFalse);

      // Anime enrichments
      expect(detail.anilistId, 101922);
      expect(detail.malId, 38000);
      expect(detail.romajiTitle, 'Kimetsu no Yaiba');
      expect(detail.nativeTitle, '鬼滅の刃');
      expect(detail.animeFormat, 'TV');
      expect(detail.meanScore, 85);
      expect(detail.studios, ['ufotable']);
      expect(detail.nextAiringEpisode?.episode, 12);
      expect(detail.sequels.first.anilistId, 112151);
    });

    test('isConcluded, isOngoing, and isUnclear reflect broadcast status', () {
      const ended = ShowDetail(id: 1, title: 'Ended', status: 'Ended');
      expect(ended.isConcluded, isTrue);
      expect(ended.isOngoing, isFalse);
      expect(ended.isUnclear, isFalse);

      const canceled = ShowDetail(id: 2, title: 'Canceled', status: 'Canceled');
      expect(canceled.isConcluded, isTrue);
      expect(canceled.isOngoing, isFalse);
      expect(canceled.isUnclear, isFalse);

      const returning = ShowDetail(
        id: 3,
        title: 'Returning',
        status: 'Returning Series',
      );
      expect(returning.isConcluded, isFalse);
      expect(returning.isOngoing, isTrue);
      expect(returning.isUnclear, isFalse);

      const inProd = ShowDetail(
        id: 4,
        title: 'In Production',
        status: 'Unknown',
        inProduction: true,
      );
      expect(inProd.isOngoing, isTrue);
      expect(inProd.isConcluded, isFalse);
      expect(inProd.isUnclear, isFalse);

      const unclear = ShowDetail(id: 5, title: 'TBD Show', status: 'Unclear');
      expect(unclear.isUnclear, isTrue);
      expect(unclear.isConcluded, isFalse);
      expect(unclear.isOngoing, isFalse);
    });

    test('supports type and status discrimination fields', () {
      const detail = ShowDetail(
        id: 10,
        title: 'Limited Series',
        type: 'Miniseries',
        inProduction: true,
        statusDiscriminationChecked: true,
      );
      expect(detail.type, 'Miniseries');
      expect(detail.inProduction, isTrue);
      expect(detail.statusDiscriminationChecked, isTrue);

      final copy = detail.copyWith(inProduction: false);
      expect(copy.inProduction, isFalse);
      expect(copy.type, 'Miniseries');
      expect(copy.statusDiscriminationChecked, isTrue);

      final json = detail.toJson();
      expect(json['type'], 'Miniseries');
      expect(json['in_production'], isTrue);
      expect(json['status_discrimination_checked'], isTrue);

      final fromJson = ShowDetail.fromJson(json);
      expect(fromJson.type, 'Miniseries');
      expect(fromJson.inProduction, isTrue);
      expect(fromJson.statusDiscriminationChecked, isTrue);
    });

    test('copyWithWatchRegion updates target region and providers', () {
      final detail = ShowDetail.fromTmdb(
        tmdbShow,
        watchRegion: 'US',
        animeMetadata: animeMetadata,
      );

      final itDetail = detail.copyWithWatchRegion('IT');
      expect(itDetail.watchRegion, 'IT');
      expect(
        itDetail.watchProviders?.flatrate.first.providerName,
        'Prime Video',
      );
    });

    test('toJson and fromJson serialize and deserialize symmetrically', () {
      final original = ShowDetail.fromTmdb(
        tmdbShow,
        watchRegion: 'US',
        animeMetadata: animeMetadata,
      );
      final json = original.toJson();
      final deserialized = ShowDetail.fromJson(json);

      expect(deserialized, equals(original));
      expect(deserialized.anilistId, 101922);
      expect(deserialized.studios, ['ufotable']);
      expect(deserialized.youtubeTrailerKeys, ['dQw4w9WgXcQ']);
    });

    test('supports value equality', () {
      final a = ShowDetail.fromTmdb(
        tmdbShow,
        watchRegion: 'US',
        animeMetadata: animeMetadata,
      );
      final b = ShowDetail.fromTmdb(
        tmdbShow,
        watchRegion: 'US',
        animeMetadata: animeMetadata,
      );
      expect(a, equals(b));
      expect(a.props, equals(b.props));
    });
  });
}

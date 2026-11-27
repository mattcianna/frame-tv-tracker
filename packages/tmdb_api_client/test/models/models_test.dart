import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('TmdbShowSummary & isAnime getter', () {
    test('isAnime is true when genre 16 and originCountry contains JP', () {
      const anime = TmdbShowSummary(
        id: 209867,
        name: "Frieren: Beyond Journey's End",
        genreIds: [16, 10759, 10765],
        originCountry: ['JP'],
        originalLanguage: 'ja',
      );
      expect(anime.isAnime, isTrue);
    });

    test('isAnime is true when genre 16 and originalLanguage is ja', () {
      const anime = TmdbShowSummary(
        id: 209867,
        name: 'Anime',
        genreIds: [16],
        originalLanguage: 'ja',
      );
      expect(anime.isAnime, isTrue);
    });

    test('isAnime is false when animation but not Japanese', () {
      const westernAnim = TmdbShowSummary(
        id: 94605,
        name: 'Arcane',
        genreIds: [16, 10765],
        originCountry: ['US'],
        originalLanguage: 'en',
      );
      expect(westernAnim.isAnime, isFalse);
    });

    test('isAnime is false when Japanese but not animation', () {
      const liveAction = TmdbShowSummary(
        id: 12345,
        name: 'Alice in Borderland',
        genreIds: [18, 10759],
        originCountry: ['JP'],
        originalLanguage: 'ja',
      );
      expect(liveAction.isAnime, isFalse);
    });

    test('round-trip serialization works', () {
      final json = {
        'id': 1396,
        'name': 'Breaking Bad',
        'original_name': 'Breaking Bad',
        'overview': 'A high school chemistry teacher...',
        'poster_path': '/ztkUQFLlC19CCMYHW9o1zWhJRNq.jpg',
        'backdrop_path': '/tsRy63Mu5cu8etL1X7ZLyf7UP1M.jpg',
        'first_air_date': '2008-01-20',
        'genre_ids': [18, 80],
        'origin_country': ['US'],
        'original_language': 'en',
        'popularity': 150.5,
        'vote_average': 8.9,
        'vote_count': 14000,
        'status': 'Ended',
      };

      final summary = TmdbShowSummary.fromJson(json);
      expect(summary.id, equals(1396));
      expect(summary.name, equals('Breaking Bad'));
      expect(summary.isAnime, isFalse);
      expect(summary.status, equals('Ended'));
      expect(summary.isConcluded, isTrue);
      expect(summary.isOngoing, isFalse);
      expect(summary.toJson(), equals(json));
    });

    test('isConcluded and isOngoing reflect status values correctly', () {
      const ended = TmdbShowSummary(id: 1, name: 'Show', status: 'Ended');
      expect(ended.isConcluded, isTrue);
      expect(ended.isOngoing, isFalse);

      const canceled = TmdbShowSummary(id: 2, name: 'Show', status: 'Canceled');
      expect(canceled.isConcluded, isTrue);
      expect(canceled.isOngoing, isFalse);

      const returning = TmdbShowSummary(
        id: 3,
        name: 'Show',
        status: 'Returning Series',
      );
      expect(returning.isConcluded, isFalse);
      expect(returning.isOngoing, isTrue);

      const inProd = TmdbShowSummary(
        id: 4,
        name: 'Show',
        status: 'In Production',
      );
      expect(inProd.isOngoing, isTrue);

      const planned = TmdbShowSummary(id: 5, name: 'Show', status: 'Planned');
      expect(planned.isOngoing, isTrue);

      const pilot = TmdbShowSummary(id: 6, name: 'Show', status: 'Pilot');
      expect(pilot.isOngoing, isTrue);

      const unknown = TmdbShowSummary(id: 7, name: 'Show');
      expect(unknown.isConcluded, isFalse);
      expect(unknown.isOngoing, isFalse);
      expect(unknown.isUnclear, isFalse);

      const unclearShow = TmdbShowSummary(
        id: 8,
        name: 'Unclear Show',
        status: 'Unclear',
      );
      expect(unclearShow.isUnclear, isTrue);
      expect(unclearShow.isConcluded, isFalse);
      expect(unclearShow.isOngoing, isFalse);
    });
  });

  group('TmdbShowDetail', () {
    test('parses full show detail with appended responses correctly', () {
      final json = {
        'id': 95396,
        'name': 'Severance',
        'original_name': 'Severance',
        'overview': 'Mark leads a team of office workers...',
        'poster_path': '/severance_poster.jpg',
        'backdrop_path': '/severance_backdrop.jpg',
        'first_air_date': '2022-02-17',
        'last_air_date': '2022-04-08',
        'status': 'Returning Series',
        'tagline': 'Please do not adjust your screen.',
        'genres': [
          {'id': 18, 'name': 'Drama'},
          {'id': 9648, 'name': 'Mystery'},
        ],
        'origin_country': ['US'],
        'original_language': 'en',
        'networks': [
          {
            'id': 2552,
            'name': 'Apple TV+',
            'logo_path': '/apple.png',
            'origin_country': 'US',
          },
        ],
        'created_by': [
          {
            'id': 123,
            'name': 'Dan Erickson',
            'credit_id': 'c1',
            'profile_path': '/dan.jpg',
            'gender': 2,
          },
        ],
        'number_of_episodes': 9,
        'number_of_seasons': 1,
        'seasons': [
          {
            'id': 100,
            'season_number': 1,
            'name': 'Season 1',
            'episode_count': 9,
            'air_date': '2022-02-17',
            'poster_path': '/s1.jpg',
            'overview': 'Season 1 overview',
            'vote_average': 8.6,
          },
        ],
        'last_episode_to_air': {
          'id': 200,
          'episode_number': 9,
          'season_number': 1,
          'name': 'The We We Are',
          'overview': 'Finale overview',
          'air_date': '2022-04-08',
          'still_path': '/still.jpg',
          'runtime': 40,
          'vote_average': 9.5,
          'vote_count': 500,
          'episode_type': 'finale',
        },
        'next_episode_to_air': null,
        'external_ids': {
          'id': 95396,
          'imdb_id': 'tt11280740',
          'tvdb_id': 371980,
          'wikidata_id': 'Q101090303',
        },
        'watch/providers': {
          'results': {
            'US': {
              'link': 'https://justwatch.com/us/severance',
              'flatrate': [
                {
                  'provider_id': 350,
                  'provider_name': 'Apple TV Plus',
                  'logo_path': '/apple_logo.jpg',
                  'display_priority': 1,
                },
              ],
              'rent': <Map<String, dynamic>>[],
              'buy': <Map<String, dynamic>>[],
              'free': <Map<String, dynamic>>[],
              'ads': <Map<String, dynamic>>[],
            },
          },
        },
        'videos': {
          'results': [
            {
              'id': 'v1',
              'key': 'xEQP4VVuyrY',
              'name': 'Official Trailer',
              'site': 'YouTube',
              'type': 'Trailer',
              'official': true,
              'size': 1080,
              'published_at': '2022-01-18T14:00:00.000Z',
            },
          ],
        },
        'content_ratings': {
          'results': [
            {'iso_3166_1': 'US', 'rating': 'TV-MA'},
          ],
        },
        'vote_average': 8.4,
        'vote_count': 1200,
      };

      final detail = TmdbShowDetail.fromJson(json);
      expect(detail.id, equals(95396));
      expect(detail.name, equals('Severance'));
      expect(detail.isAnime, isFalse);
      expect(detail.seasons.length, equals(1));
      expect(detail.lastEpisodeToAir?.episodeKey, equals('S1E9'));
      expect(detail.externalIds?.imdbId, equals('tt11280740'));
      expect(
        detail.watchProvidersByCountry['US']?.flatrate.first.providerName,
        equals('Apple TV Plus'),
      );
      expect(
        detail.videos.first.youtubeUrl,
        equals('https://www.youtube.com/watch?v=xEQP4VVuyrY'),
      );
      expect(detail.contentRatings['US'], equals('TV-MA'));
    });

    test('isAnime is true for anime detail', () {
      const anime = TmdbShowDetail(
        id: 209867,
        name: 'Frieren',
        genres: [TmdbGenre(id: 16, name: 'Animation')],
        originCountry: ['JP'],
      );
      expect(anime.isAnime, isTrue);
    });

    test('isConcluded and isOngoing reflect status on detail', () {
      const ended = TmdbShowDetail(id: 1, name: 'Show', status: 'Ended');
      expect(ended.isConcluded, isTrue);
      expect(ended.isOngoing, isFalse);

      const returning = TmdbShowDetail(
        id: 2,
        name: 'Show',
        status: 'Returning Series',
      );
      expect(returning.isConcluded, isFalse);
      expect(returning.isOngoing, isTrue);

      const noStatus = TmdbShowDetail(id: 3, name: 'Show');
      expect(noStatus.isConcluded, isFalse);
      expect(noStatus.isOngoing, isFalse);
      expect(noStatus.isUnclear, isFalse);

      const unclearDetail = TmdbShowDetail(
        id: 4,
        name: 'Unclear Detail',
        status: 'Unclear',
      );
      expect(unclearDetail.isUnclear, isTrue);
      expect(unclearDetail.isConcluded, isFalse);
      expect(unclearDetail.isOngoing, isFalse);

      const inProductionDetail = TmdbShowDetail(
        id: 5,
        name: 'In Production Detail',
        inProduction: true,
      );
      expect(inProductionDetail.isOngoing, isTrue);

      const withNextAir = TmdbShowDetail(
        id: 6,
        name: 'Show with next air',
        nextEpisodeToAir: TmdbEpisode(
          episodeNumber: 1,
          seasonNumber: 2,
          name: 'S2E1',
          airDate: '2026-12-01',
        ),
      );
      expect(withNextAir.nextAirDate, equals('2026-12-01'));
    });
  });

  group('TmdbEpisode', () {
    test('computes episodeKey format S<season>E<episode>', () {
      const ep1 = TmdbEpisode(episodeNumber: 1, seasonNumber: 1, name: 'Pilot');
      expect(ep1.episodeKey, equals('S1E1'));

      const epSpecial = TmdbEpisode(
        episodeNumber: 2,
        seasonNumber: 0,
        name: 'OVA 1',
      );
      expect(epSpecial.episodeKey, equals('S0E2'));
    });

    test('isAired correctly detects past, today, future, and null dates', () {
      final reference = DateTime.utc(2026, 6, 15, 14, 30);

      const pastEp = TmdbEpisode(
        episodeNumber: 1,
        seasonNumber: 1,
        name: 'Past',
        airDate: '2026-06-14',
      );
      expect(pastEp.isAired(referenceDate: reference), isTrue);
      expect(pastEp.isUpcoming, isFalse);

      const todayEp = TmdbEpisode(
        episodeNumber: 2,
        seasonNumber: 1,
        name: 'Today',
        airDate: '2026-06-15',
      );
      expect(todayEp.isAired(referenceDate: reference), isTrue);

      const futureEp = TmdbEpisode(
        episodeNumber: 3,
        seasonNumber: 1,
        name: 'Future',
        airDate: '2026-06-16',
      );
      expect(futureEp.isAired(referenceDate: reference), isFalse);
      expect(futureEp.isAired(referenceDate: reference), isFalse);

      const nullEp = TmdbEpisode(
        episodeNumber: 4,
        seasonNumber: 1,
        name: 'TBD',
      );
      expect(nullEp.isAired(referenceDate: reference), isFalse);
      expect(
        nullEp.isAired(
          referenceDate: reference,
          treatAsAiredIfMissingDate: true,
        ),
        isTrue,
      );
      expect(nullEp.isUpcoming, isFalse);

      const invalidDateEp = TmdbEpisode(
        episodeNumber: 5,
        seasonNumber: 1,
        name: 'Invalid',
        airDate: 'not-a-date',
      );
      expect(invalidDateEp.isAired(referenceDate: reference), isFalse);
      expect(
        invalidDateEp.isAired(
          referenceDate: reference,
          treatAsAiredIfMissingDate: true,
        ),
        isTrue,
      );
    });
  });

  group('TmdbSeasonDetail', () {
    test('parses episodes properly', () {
      final json = {
        'id': 10,
        'season_number': 1,
        'name': 'Season 1',
        'overview': 'Season 1 overview',
        'episodes': [
          {
            'episode_number': 1,
            'season_number': 1,
            'name': 'Episode 1',
            'overview': 'Ep 1 desc',
          },
          {
            'episode_number': 2,
            'season_number': 1,
            'name': 'Episode 2',
            'overview': 'Ep 2 desc',
          },
        ],
      };

      final season = TmdbSeasonDetail.fromJson(json);
      expect(season.seasonNumber, equals(1));
      expect(season.episodes.length, equals(2));
      expect(season.episodes[0].episodeKey, equals('S1E1'));
      expect(season.episodes[1].episodeKey, equals('S1E2'));
    });
  });

  group('TmdbPaginatedShows', () {
    test('parses paginated response', () {
      final json = {
        'page': 2,
        'total_pages': 10,
        'total_results': 200,
        'results': [
          {'id': 1, 'name': 'Show 1', 'overview': 'Overview 1'},
        ],
      };

      final page = TmdbPaginatedShows.fromJson(json);
      expect(page.page, equals(2));
      expect(page.totalPages, equals(10));
      expect(page.totalResults, equals(200));
      expect(page.results.length, equals(1));
      expect(page.results.first.name, equals('Show 1'));
    });
  });
}

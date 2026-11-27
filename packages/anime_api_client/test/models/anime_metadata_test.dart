import 'package:anime_api_client/anime_api_client.dart';
import 'package:test/test.dart';

void main() {
  group('AnimeMetadata', () {
    test('parses from and converts to JSON correctly', () {
      final json = {
        'anilist_id': 154587,
        'mal_id': 52991,
        'romaji_title': 'Sousou no Frieren',
        'native_title': '葬送のフリーレン',
        'english_title': "Frieren: Beyond Journey's End",
        'format': 'TV',
        'status': 'FINISHED',
        'episodes': 28,
        'mean_score': 91,
        'studios': ['Madhouse'],
        'next_airing_episode': {'episode': 29, 'airing_at_epoch': 1735689600},
        'sequels': [
          {
            'title': 'Sousou no Frieren 2nd Season',
            'anilist_id': 182604,
            'format': 'TV',
            'status': 'RELEASING',
          },
        ],
        'has_active_or_upcoming_tv_sequel': true,
        'has_ongoing_source_material': true,
      };

      final metadata = AnimeMetadata.fromJson(json);
      expect(metadata.anilistId, equals(154587));
      expect(metadata.malId, equals(52991));
      expect(metadata.romajiTitle, equals('Sousou no Frieren'));
      expect(metadata.englishTitle, equals("Frieren: Beyond Journey's End"));
      expect(metadata.studios, equals(['Madhouse']));
      expect(metadata.nextAiringEpisode?.episode, equals(29));
      expect(
        metadata.nextAiringEpisode?.airingAtDateTime,
        equals(DateTime.utc(2025)),
      );
      expect(metadata.sequels.length, equals(1));
      expect(metadata.sequelIds, equals([182604]));
      expect(metadata.hasActiveOrUpcomingTvSequel, isTrue);
      expect(metadata.hasOngoingSourceMaterial, isTrue);

      expect(metadata.toJson(), equals(json));
    });

    test('deserializes camelCase boolean flags', () {
      final json = {
        'hasActiveOrUpcomingTvSequel': true,
        'hasOngoingSourceMaterial': true,
      };
      final metadata = AnimeMetadata.fromJson(json);
      expect(metadata.hasActiveOrUpcomingTvSequel, isTrue);
      expect(metadata.hasOngoingSourceMaterial, isTrue);
    });
  });

  group('AnimeNextAiringEpisode', () {
    test('computes UTC DateTime from epoch seconds', () {
      const airing = AnimeNextAiringEpisode(
        episode: 12,
        airingAtEpoch: 1700000000,
      );
      expect(
        airing.airingAtDateTime,
        equals(DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true)),
      );
    });
  });

  group('AnimeSequel', () {
    test('deserializes sequel information', () {
      final sequel = AnimeSequel.fromJson(const {
        'title': 'Season 2',
        'anilist_id': 999,
        'format': 'TV',
        'status': 'NOT_YET_RELEASED',
      });
      expect(sequel.title, equals('Season 2'));
      expect(sequel.anilistId, equals(999));
      expect(sequel.format, equals('TV'));
      expect(sequel.status, equals('NOT_YET_RELEASED'));
      expect(sequel.toJson()['status'], equals('NOT_YET_RELEASED'));
    });
  });
}

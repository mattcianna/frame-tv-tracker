import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';

void main() {
  group('WatchHistoryEvent', () {
    final now = DateTime.utc(2026, 11, 25, 12);
    final event = WatchHistoryEvent(
      eventId: 'evt-1',
      uid: 'uid-1',
      profileId: 'prof-1',
      seriesId: '1396',
      seriesTitle: 'Breaking Bad',
      posterPath: '/bb.jpg',
      actionType: WatchHistoryActionType.episodeWatched,
      episodeKeys: const ['S1E1'],
      seasonNumber: '1',
      episodesCount: 1,
      timestamp: now,
    );

    test('supports value equality', () {
      final event2 = WatchHistoryEvent(
        eventId: 'evt-1',
        uid: 'uid-1',
        profileId: 'prof-1',
        seriesId: '1396',
        seriesTitle: 'Breaking Bad',
        posterPath: '/bb.jpg',
        actionType: WatchHistoryActionType.episodeWatched,
        episodeKeys: const ['S1E1'],
        seasonNumber: '1',
        episodesCount: 1,
        timestamp: now,
      );
      expect(event, equals(event2));
    });

    test('fromRecord and toRecord round-trip', () {
      final record = event.toRecord();
      expect(record.eventId, equals('evt-1'));
      expect(record.actionType, equals('episode_watched'));

      final converted = WatchHistoryEvent.fromRecord(record);
      expect(converted, equals(event));
    });

    test('copyWith updates fields properly', () {
      final updated = event.copyWith(
        actionType: WatchHistoryActionType.seasonWatched,
        episodesCount: 7,
      );
      expect(updated.actionType, equals(WatchHistoryActionType.seasonWatched));
      expect(updated.episodesCount, equals(7));
      expect(updated.eventId, equals(event.eventId));
    });
  });
}
